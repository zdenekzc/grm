// model.rs — aplikační logika cursive-view, přenesená z textového
// rust-view (lang/rust/view/rust_view.rs): záložky s editorem a
// zvýrazňováním, stavba stromů Classes/AST z vygenerované introspekce,
// in-process parse generovaným parserem a Parser output přes python3.
//
// Tady není nic z cursive — UI je v editor.rs / tree.rs / props.rs /
// main.rs; všechny pohledy si čtou společný stav přes Rc<RefCell<Shared>>.

#![allow(warnings)]

use std::collections::HashSet;
use std::fs;
use std::panic::{self, AssertUnwindSafe};
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::{Arc, Mutex, MutexGuard};

use crate::cmm_parser::{CmmBasic, Parser};
use crate::view_introspect::*;

// ---------------------------------------------------------------------------
// syntax highlighting (přeneseno z rust_view.rs)

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Syn {
    Text,
    Comment,
    Keyword,
    Type,
    Str,
    Num,
    Preproc,
    Func,
    Op,
    Punct,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Syntax {
    Cmm,
    Pascal,
    Text,
}

const CMM_KEYWORDS : &[&str] = &[
    "alignas", "alignof", "auto", "bool", "break", "case", "catch", "char",
    "class", "const", "constexpr", "continue", "decltype", "default", "delete",
    "do", "double", "else", "enum", "explicit", "extern", "false", "final",
    "float", "for", "friend", "goto", "if", "inline", "int", "long",
    "mutable", "namespace", "new", "noexcept", "nullptr", "operator",
    "override", "private", "protected", "public", "register", "return",
    "short", "signed", "sizeof", "static", "struct", "switch", "template",
    "this", "throw", "true", "try", "typedef", "typename", "union",
    "unsigned", "using", "virtual", "void", "volatile", "wchar_t", "while",
    "NULL", "AND", "OR", "NOT",
];

const CMM_TYPES : &[&str] = &[
    "bool", "char", "double", "float", "int", "long", "short", "signed",
    "unsigned", "void", "wchar_t", "auto",
];

const PASCAL_KEYWORDS : &[&str] = &[
    "and", "array", "as", "asm", "begin", "case", "class", "const",
    "constructor", "destructor", "div", "do", "downto", "else", "end",
    "except", "file", "finally", "for", "function", "goto", "if",
    "implementation", "in", "inherited", "initialization", "interface",
    "is", "label", "library", "mod", "nil", "not", "object", "of", "or",
    "packed", "procedure", "program", "property", "raise", "record",
    "repeat", "set", "shl", "shr", "string", "then", "to", "try", "type",
    "unit", "until", "uses", "var", "while", "with", "xor",
];

fn word_in(word: &str, list: &[&str]) -> bool {
    list.iter().any(|w| *w == word)
}

pub fn syntax_for_path(path: &Path) -> Syntax {
    match path.extension().and_then(|e| e.to_str()).unwrap_or("") {
        "pas" | "dpr" | "pp" => Syntax::Pascal,
        "cc" | "cpp" | "cxx" | "c" | "h" | "hpp" | "hh" => Syntax::Cmm,
        _ => Syntax::Text,
    }
}

pub fn highlight_lines(lines: &[Vec<char>], syntax: Syntax) -> Vec<Vec<Syn>> {
    let mut result = Vec::with_capacity(lines.len());
    let mut in_block = false;

    for line in lines {
        let mut syn = vec![Syn::Text; line.len()];
        if syntax == Syntax::Text {
            result.push(syn);
            continue;
        }

        let raw : String = line.iter().collect();
        let first = raw.trim_start();
        if !in_block && first.starts_with('#') {
            for s in syn.iter_mut() {
                *s = Syn::Preproc;
            }
            result.push(syn);
            continue;
        }

        let mut i = 0;
        while i < line.len() {
            if in_block {
                let mut j = i;
                while j < line.len() {
                    if j + 1 < line.len() && line[j] == '*' && line[j + 1] == '/' {
                        j += 2;
                        in_block = false;
                        break;
                    }
                    j += 1;
                }
                for s in syn[i..j].iter_mut() {
                    *s = Syn::Comment;
                }
                i = j;
                continue;
            }

            let ch = line[i];
            if ch == '/' && i + 1 < line.len() && line[i + 1] == '/' {
                for s in syn[i..].iter_mut() {
                    *s = Syn::Comment;
                }
                break;
            }
            if ch == '/' && i + 1 < line.len() && line[i + 1] == '*' {
                in_block = true;
                let mut j = i + 2;
                while j < line.len() {
                    if j + 1 < line.len() && line[j] == '*' && line[j + 1] == '/' {
                        j += 2;
                        in_block = false;
                        break;
                    }
                    j += 1;
                }
                for s in syn[i..j].iter_mut() {
                    *s = Syn::Comment;
                }
                i = j;
                continue;
            }
            if ch == '"' || ch == '\'' {
                let quote = ch;
                let mut j = i + 1;
                while j < line.len() {
                    if line[j] == '\\' {
                        j += 2;
                        continue;
                    }
                    if line[j] == quote {
                        j += 1;
                        break;
                    }
                    j += 1;
                }
                let j = j.min(line.len());
                for s in syn[i..j].iter_mut() {
                    *s = Syn::Str;
                }
                i = j;
                continue;
            }
            if ch.is_ascii_digit() {
                let mut j = i;
                while j < line.len()
                    && (line[j].is_ascii_alphanumeric() || line[j] == '.' || line[j] == '_') {
                    j += 1;
                }
                for s in syn[i..j].iter_mut() {
                    *s = Syn::Num;
                }
                i = j;
                continue;
            }
            if ch.is_alphabetic() || ch == '_' {
                let mut j = i;
                while j < line.len() && (line[j].is_alphanumeric() || line[j] == '_') {
                    j += 1;
                }
                let word : String = line[i..j].iter().collect();
                let kind = if syntax == Syntax::Cmm && word_in(&word, CMM_TYPES) {
                    Syn::Type
                } else if (syntax == Syntax::Cmm && word_in(&word, CMM_KEYWORDS)) ||
                          (syntax == Syntax::Pascal && word_in(&word, PASCAL_KEYWORDS)) {
                    Syn::Keyword
                } else if word.chars().next().map(|c| c.is_uppercase()).unwrap_or(false) {
                    Syn::Type
                } else {
                    let mut k = j;
                    while k < line.len() && line[k] == ' ' {
                        k += 1;
                    }
                    if k < line.len() && line[k] == '(' {
                        Syn::Func
                    } else {
                        Syn::Text
                    }
                };
                for s in syn[i..j].iter_mut() {
                    *s = kind;
                }
                i = j;
                continue;
            }
            if "=+-*/%<>!&|^~?:;,.()[]{}".contains(ch) {
                syn[i] = if "()[]{};,".contains(ch) { Syn::Punct } else { Syn::Op };
            }
            i += 1;
        }
        result.push(syn);
    }
    result
}

// ---------------------------------------------------------------------------
// záložka / editor (přeneseno z rust_view.rs)

pub struct Tab {
    pub title: String,
    pub path: Option<PathBuf>,
    pub lines: Vec<Vec<char>>,
    pub hl: Vec<Vec<Syn>>,
    pub cursor_line: usize,
    pub cursor_col: usize,
    pub scroll: usize,
    pub hscroll: usize,
    pub modified: bool,
    pub readonly: bool,
    pub is_output: bool,
    pub syntax: Syntax,
}

pub fn split_lines(text: &str) -> Vec<Vec<char>> {
    text.split('\n').map(|line| line.chars().collect()).collect()
}

impl Tab {
    pub fn new(title: String, path: Option<PathBuf>, text: &str, readonly: bool,
               is_output: bool, syntax: Syntax) -> Tab {
        let lines = split_lines(text);
        let hl = highlight_lines(&lines, syntax);
        Tab {
            title, path, lines, hl, cursor_line: 0, cursor_col: 0,
            scroll: 0, hscroll: 0, modified: false, readonly, is_output,
            syntax,
        }
    }

    pub fn text(&self) -> String {
        let mut out = String::new();
        for (i, line) in self.lines.iter().enumerate() {
            if i > 0 {
                out.push('\n');
            }
            out.extend(line.iter());
        }
        out
    }

    pub fn line_len(&self, line: usize) -> usize {
        self.lines.get(line).map(|l| l.len()).unwrap_or(0)
    }

    pub fn set_text(&mut self, text: &str) {
        self.lines = split_lines(text);
        self.hl = highlight_lines(&self.lines, self.syntax);
        self.cursor_line = 0;
        self.cursor_col = 0;
        self.scroll = 0;
        self.hscroll = 0;
        self.modified = false;
    }

    pub fn rehighlight(&mut self) {
        self.hl = highlight_lines(&self.lines, self.syntax);
    }

    pub fn clamp_cursor(&mut self) {
        if self.lines.is_empty() {
            self.lines.push(Vec::new());
        }
        if self.cursor_line >= self.lines.len() {
            self.cursor_line = self.lines.len() - 1;
        }
        let len = self.lines[self.cursor_line].len();
        if self.cursor_col > len {
            self.cursor_col = len;
        }
    }

    pub fn insert_char(&mut self, c: char) {
        if self.readonly || c.is_control() {
            return;
        }
        self.clamp_cursor();
        let line = &mut self.lines[self.cursor_line];
        let col = self.cursor_col.min(line.len());
        line.insert(col, c);
        self.cursor_col = col + 1;
        self.modified = true;
        self.rehighlight();
    }

    pub fn insert_newline(&mut self) {
        if self.readonly {
            return;
        }
        self.clamp_cursor();
        let tail = self.lines[self.cursor_line].split_off(self.cursor_col);
        self.lines.insert(self.cursor_line + 1, tail);
        self.cursor_line += 1;
        self.cursor_col = 0;
        self.modified = true;
        self.rehighlight();
    }

    pub fn backspace(&mut self) {
        if self.readonly {
            return;
        }
        self.clamp_cursor();
        if self.cursor_col > 0 {
            self.lines[self.cursor_line].remove(self.cursor_col - 1);
            self.cursor_col -= 1;
        } else if self.cursor_line > 0 {
            let line = self.lines.remove(self.cursor_line);
            self.cursor_line -= 1;
            self.cursor_col = self.lines[self.cursor_line].len();
            self.lines[self.cursor_line].extend(line);
        }
        self.modified = true;
        self.rehighlight();
    }

    pub fn delete(&mut self) {
        if self.readonly {
            return;
        }
        self.clamp_cursor();
        let len = self.line_len(self.cursor_line);
        if self.cursor_col < len {
            self.lines[self.cursor_line].remove(self.cursor_col);
        } else if self.cursor_line + 1 < self.lines.len() {
            let line = self.lines.remove(self.cursor_line + 1);
            self.lines[self.cursor_line].extend(line);
        }
        self.modified = true;
        self.rehighlight();
    }

    pub fn move_left(&mut self) {
        if self.cursor_col > 0 {
            self.cursor_col -= 1;
        } else if self.cursor_line > 0 {
            self.cursor_line -= 1;
            self.cursor_col = self.line_len(self.cursor_line);
        }
    }

    pub fn move_right(&mut self) {
        let len = self.line_len(self.cursor_line);
        if self.cursor_col < len {
            self.cursor_col += 1;
        } else if self.cursor_line + 1 < self.lines.len() {
            self.cursor_line += 1;
            self.cursor_col = 0;
        }
    }

    pub fn move_up(&mut self) {
        if self.cursor_line > 0 {
            self.cursor_line -= 1;
            let len = self.line_len(self.cursor_line);
            self.cursor_col = self.cursor_col.min(len);
        }
    }

    pub fn move_down(&mut self) {
        if self.cursor_line + 1 < self.lines.len() {
            self.cursor_line += 1;
            let len = self.line_len(self.cursor_line);
            self.cursor_col = self.cursor_col.min(len);
        }
    }

    pub fn page_up(&mut self, page: usize) {
        self.cursor_line = self.cursor_line.saturating_sub(page.saturating_sub(1));
        self.clamp_cursor();
        let len = self.line_len(self.cursor_line);
        self.cursor_col = self.cursor_col.min(len);
    }

    pub fn page_down(&mut self, page: usize) {
        self.cursor_line = (self.cursor_line + page.saturating_sub(1))
            .min(self.lines.len().saturating_sub(1));
        self.clamp_cursor();
        let len = self.line_len(self.cursor_line);
        self.cursor_col = self.cursor_col.min(len);
    }

    pub fn save(&mut self) -> Result<(), String> {
        if self.readonly {
            return Err("read-only tab".to_string());
        }
        let path = match &self.path {
            Some(p) => p.clone(),
            None => return Err("no file name (open a file first)".to_string()),
        };
        fs::write(&path, self.text()).map_err(|e| format!("{}: {}", path.display(), e))?;
        self.modified = false;
        Ok(())
    }
}

// ---------------------------------------------------------------------------
// stromy Classes / AST (přeneseno z rust_view.rs)

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Icon {
    Root,
    Class,
    Func,
    Dot,
}

pub struct Row {
    pub path: Vec<usize>,
    pub depth: usize,
    pub label: String,
    pub has_children: bool,
    pub expanded: bool,
    pub line: i32,
    pub icon: Icon,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum TreeKind {
    Ast,
    Classes,
}

pub struct Tree {
    pub rows: Vec<Row>,
    pub selected: usize,
    pub expanded: HashSet<Vec<usize>>,
    pub kind: TreeKind,
}

impl Tree {
    pub fn new(kind: TreeKind) -> Tree {
        Tree { rows: Vec::new(), selected: 0, expanded: HashSet::new(), kind }
    }

    pub fn clear(&mut self) {
        self.rows.clear();
        self.selected = 0;
    }
}

pub fn node_at<'a>(root: &'a CmmBasic, path: &[usize]) -> Option<&'a CmmBasic> {
    let mut node = root;
    for &inx in path {
        let subs = subitems(node);
        node = &*subs.get(inx)?.1;
    }
    Some(node)
}

fn icon_for(node: &CmmBasic, label: &str) -> Icon {
    if type_has(node, "CmmClassDecl") {
        Icon::Class
    } else if label.ends_with(" ()") {
        Icon::Func
    } else {
        Icon::Dot
    }
}

fn push_ast_rows(node: &CmmBasic, path: &[usize], label: String, depth: usize,
                 expanded: &HashSet<Vec<usize>>, rows: &mut Vec<Row>) {
    if rows.len() > 30000 {
        return;
    }
    let subs = subitems(node);
    let has_children = !subs.is_empty();
    let is_expanded = depth == 0 || expanded.contains(path);
    rows.push(Row {
        path: path.to_vec(),
        depth,
        label: label.clone(),
        has_children,
        expanded: is_expanded,
        line: node.src_line,
        icon: icon_for(node, &label),
    });
    if !is_expanded || depth >= 40 {
        return;
    }
    for (inx, (name, child)) in subs.into_iter().enumerate() {
        let mut child_path = path.to_vec();
        child_path.push(inx);
        let child_label = format!("{}: {}", name, type_name(child.type_tag));
        push_ast_rows(child, &child_path, child_label, depth + 1, expanded, rows);
    }
}

fn class_name(node: &CmmBasic) -> String {
    field(node, "simp_name")
        .and_then(id_string)
        .unwrap_or_else(|| "?".to_string())
}

fn push_class_rows(node: &CmmBasic, path: &[usize], depth: usize,
                   expanded: &HashSet<Vec<usize>>, rows: &mut Vec<Row>) {
    if rows.len() > 30000 {
        return;
    }
    let members = class_member_nodes(node);
    let is_expanded = expanded.contains(path);
    rows.push(Row {
        path: path.to_vec(),
        depth,
        label: format!("class {}", class_name(node)),
        has_children: !members.is_empty(),
        expanded: is_expanded,
        line: node.src_line,
        icon: Icon::Class,
    });
    if !is_expanded {
        return;
    }

    let subs = subitems(node);
    let members_inx = match subs.iter().position(|(n, _)| *n == "members") {
        Some(i) => i,
        None => return,
    };
    let members_node = subs[members_inx].1;
    let mut members_path = path.to_vec();
    members_path.push(members_inx);

    for (inx, (label, item)) in subitems(members_node).into_iter().enumerate() {
        if label != "item" {
            continue;
        }
        let mut item_path = members_path.clone();
        item_path.push(inx);

        if type_has(item, "CmmClassDecl") {
            push_class_rows(item, &item_path, depth + 1, expanded, rows);
            continue;
        }
        if !type_has(item, "CmmSimpleDecl") {
            continue;
        }
        let body = has_body(item);
        for (dinx, (dlabel, decl_item)) in subitems(item).into_iter().enumerate() {
            if dlabel != "item" {
                continue;
            }
            let mut decl_path = item_path.clone();
            decl_path.push(dinx);
            let subs2 = subitems(decl_item);
            let dec_inx = match subs2.iter().position(|(n, _)| *n == "declarator") {
                Some(i) => i,
                None => continue,
            };
            let decl_node = subs2[dec_inx].1;
            if let Some(name) = declarator_name(decl_node) {
                let mut decl_node_path = decl_path.clone();
                decl_node_path.push(dec_inx);
                let label = if body { format!("{} ()", name) } else { name };
                rows.push(Row {
                    path: decl_node_path,
                    depth: depth + 2,
                    label,
                    has_children: false,
                    expanded: false,
                    line: item.src_line,
                    icon: if body { Icon::Func } else { Icon::Dot },
                });
            }
        }
    }
}

fn collect_class_paths(node: &CmmBasic, path: &[usize], depth: usize,
                       out: &mut HashSet<Vec<usize>>) {
    if depth > 40 {
        return;
    }
    if type_has(node, "CmmClassDecl") {
        out.insert(path.to_vec());
    }
    for (inx, (_, child)) in subitems(node).into_iter().enumerate() {
        let mut child_path = path.to_vec();
        child_path.push(inx);
        collect_class_paths(child, &child_path, depth + 1, out);
    }
}

fn default_ast_expanded(root: &CmmBasic) -> HashSet<Vec<usize>> {
    let mut set = HashSet::new();
    set.insert(Vec::new());
    for inx in 0..subitems(root).len() {
        set.insert(vec![inx]);
    }
    set
}

fn default_class_expanded(root: &CmmBasic) -> HashSet<Vec<usize>> {
    let mut set = HashSet::new();
    collect_class_paths(root, &[], 0, &mut set);
    set
}

fn rebuild_ast(tree: &mut Tree, root: &CmmBasic) {
    let expanded = tree.expanded.clone();
    let mut rows = Vec::new();
    push_ast_rows(root, &[], type_name(root.type_tag).to_string(), 0,
                  &expanded, &mut rows);
    tree.rows = rows;
    if tree.selected >= tree.rows.len() {
        tree.selected = tree.rows.len().saturating_sub(1);
    }
}

fn rebuild_classes(tree: &mut Tree, root: &CmmBasic) {
    let expanded = tree.expanded.clone();
    let mut rows = Vec::new();
    // kořen není třída: projdi AST a sbírej CmmClassDecl
    fn walk(node: &CmmBasic, path: &[usize], depth: usize,
            expanded: &HashSet<Vec<usize>>, rows: &mut Vec<Row>) {
        if depth > 40 || rows.len() > 30000 {
            return;
        }
        if type_has(node, "CmmClassDecl") {
            push_class_rows(node, path, 0, expanded, rows);
            return;
        }
        for (inx, (_, child)) in subitems(node).into_iter().enumerate() {
            let mut child_path = path.to_vec();
            child_path.push(inx);
            walk(child, &child_path, depth + 1, expanded, rows);
        }
    }
    walk(root, &[], 0, &expanded, &mut rows);
    tree.rows = rows;
    if tree.selected >= tree.rows.len() {
        tree.selected = tree.rows.len().saturating_sub(1);
    }
}

pub fn count_nodes(node: &CmmBasic, depth: usize) -> usize {
    if depth > 40 {
        return 1;
    }
    1 + subitems(node)
        .into_iter()
        .map(|(_, child)| count_nodes(child, depth + 1))
        .sum::<usize>()
}

/// přestavba stromu AST po rozbalení/sbalení uzlu (TreeView)
pub fn rebuild_ast_pub(shared: &mut Shared) {
    let root = match &shared.parsed_root {
        Some(r) => r.clone(),
        None => return,
    };
    rebuild_ast(&mut shared.ast, &root);
}

/// přestavba stromu Classes po rozbalení/sbalení uzlu (TreeView)
pub fn rebuild_classes_pub(shared: &mut Shared) {
    let root = match &shared.parsed_root {
        Some(r) => r.clone(),
        None => return,
    };
    rebuild_classes(&mut shared.classes, &root);
}

impl Shared {
    pub fn current_tree_kind(&self) -> TreeKind {
        match self.left {
            LeftTab::Ast => TreeKind::Ast,
            LeftTab::Classes => TreeKind::Classes,
        }
    }

    fn tree_mut(&mut self) -> &mut Tree {
        match self.left {
            LeftTab::Ast => &mut self.ast,
            LeftTab::Classes => &mut self.classes,
        }
    }

    fn tree_ref(&self) -> &Tree {
        match self.left {
            LeftTab::Ast => &self.ast,
            LeftTab::Classes => &self.classes,
        }
    }

    pub fn rows_empty(&self) -> bool {
        self.tree_ref().rows.is_empty()
    }

    pub fn rows_len(&self) -> usize {
        self.tree_ref().rows.len()
    }

    pub fn set_left(&mut self, kind: TreeKind) {
        self.left = match kind {
            TreeKind::Ast => LeftTab::Ast,
            TreeKind::Classes => LeftTab::Classes,
        };
        self.update_props(kind);
    }

    pub fn tree_select(&mut self, inx: usize) {
        let tree = self.tree_mut();
        if inx < tree.rows.len() {
            tree.selected = inx;
        }
    }

    pub fn tree_up(&mut self) {
        let tree = self.tree_mut();
        if tree.selected > 0 {
            tree.selected -= 1;
        }
    }

    pub fn tree_down(&mut self) {
        let tree = self.tree_mut();
        if tree.selected + 1 < tree.rows.len() {
            tree.selected += 1;
        }
    }

    pub fn tree_page_up(&mut self, page: usize) {
        let tree = self.tree_mut();
        tree.selected = tree.selected.saturating_sub(page);
    }

    pub fn tree_page_down(&mut self, page: usize) {
        let tree = self.tree_mut();
        tree.selected = (tree.selected + page).min(tree.rows.len().saturating_sub(1));
    }

    pub fn tree_home(&mut self) {
        self.tree_mut().selected = 0;
    }

    pub fn tree_end(&mut self) {
        let tree = self.tree_mut();
        tree.selected = tree.rows.len().saturating_sub(1);
    }

    pub fn tree_toggle(&mut self) {
        // mezerník: rozbal/sbal vybraný uzel
        let (path, has_children, expanded) = {
            let tree = self.tree_ref();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.path.clone(), row.has_children, row.expanded)
        };
        if !has_children {
            return;
        }
        {
            let tree = self.tree_mut();
            if expanded {
                tree.expanded.remove(&path);
            } else {
                tree.expanded.insert(path);
            }
        }
        let kind = self.current_tree_kind();
        match kind {
            TreeKind::Ast => rebuild_ast_pub(self),
            TreeKind::Classes => rebuild_classes_pub(self),
        }
        self.update_props(kind);
    }

    pub fn tree_expand(&mut self) {
        // →: rozbal, jinak dolů
        let (path, has_children, expanded) = {
            let tree = self.tree_ref();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.path.clone(), row.has_children, row.expanded)
        };
        if has_children && !expanded {
            self.tree_mut().expanded.insert(path);
            let kind = self.current_tree_kind();
            match kind {
                TreeKind::Ast => rebuild_ast_pub(self),
                TreeKind::Classes => rebuild_classes_pub(self),
            }
            self.update_props(kind);
        } else {
            self.tree_down();
            self.update_props(self.current_tree_kind());
        }
    }

    pub fn tree_collapse_or_parent(&mut self) {
        // ←: sbal, jinak skoč na rodiče
        let (path, expanded) = {
            let tree = self.tree_ref();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.path.clone(), row.expanded)
        };
        if expanded && !path.is_empty() {
            self.tree_mut().expanded.remove(&path);
            let kind = self.current_tree_kind();
            match kind {
                TreeKind::Ast => rebuild_ast_pub(self),
                TreeKind::Classes => rebuild_classes_pub(self),
            }
            self.update_props(kind);
            return;
        }
        if path.is_empty() {
            return;
        }
        let parent = &path[..path.len() - 1];
        let tree = self.tree_mut();
        if let Some(inx) = tree.rows.iter().position(|r| r.path == parent) {
            tree.selected = inx;
        }
        self.update_props(self.current_tree_kind());
    }

    pub fn tree_jump(&mut self) {
        // Enter: skoč na src_line; uzly bez řádku rozbal
        let (line, has_children) = {
            let tree = self.tree_ref();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.line, row.has_children)
        };
        if line > 0 {
            self.jump_to_line(line);
        } else if has_children {
            self.tree_toggle();
        }
    }
}

// ---------------------------------------------------------------------------
// parser + produkt (přeneseno z rust_view.rs)

static PANIC_MSG : Mutex<Option<String>> = Mutex::new(None);

pub fn install_panic_hook() {
    panic::set_hook(Box::new(|info| {
        let msg = if let Some(s) = info.payload().downcast_ref::<&str>() {
            s.to_string()
        } else if let Some(s) = info.payload().downcast_ref::<String>() {
            s.clone()
        } else {
            "parse error".to_string()
        };
        if let Ok(mut slot) = PANIC_MSG.lock() {
            *slot = Some(msg);
        }
    }));
}

fn take_panic() -> String {
    PANIC_MSG.lock()
        .ok()
        .and_then(|mut slot| slot.take())
        .unwrap_or_else(|| "parse error".to_string())
}

pub fn prepare_for_parse(text: &str) -> String {
    // #include/#define řádky nahraď prázdnými (parser nemá preprocesor),
    // ale zachovej čísla řádků pro skoky z AST
    text.split('\n')
        .map(|line| if line.trim_start().starts_with('#') { "" } else { line })
        .collect::<Vec<_>>()
        .join("\n")
}

pub fn parse_source(text: &str) -> Result<CmmBasic, String> {
    let result = panic::catch_unwind(AssertUnwindSafe(|| {
        let mut parser = Parser::new();
        parser.openString(text);
        parser.nextToken();
        parser.parse_declaration_list()
    }));
    match result {
        Ok(tree) => Ok(tree),
        Err(_) => Err(take_panic()),
    }
}

pub fn run_product(root: &str, text: &str) -> String {
    let tmp = std::env::temp_dir().join(format!("cursive-view-{}.cc", std::process::id()));
    if let Err(e) = fs::write(&tmp, text) {
        return format!("cannot write temp source: {}", e);
    }
    let script = Path::new(root).join("lang").join("rust").join("view").join("product.py");
    let output = Command::new("python3")
        .arg(&script)
        .arg(&tmp)
        .current_dir(root)
        .output();
    let _ = fs::remove_file(&tmp);
    match output {
        Ok(o) => {
            let mut text = String::from_utf8_lossy(&o.stdout).to_string();
            if text.is_empty() {
                text = String::from_utf8_lossy(&o.stderr).to_string();
            }
            text
        }
        Err(e) => format!("python3 failed: {}", e),
    }
}

pub fn project_root() -> String {
    // binárka je <root>/lang/_build/rust-cursive-view/{debug,release}/...
    // — choď nahoru, dokud nenajdeš kořen projektu (PROJECT.md)
    if let Ok(exe) = fs::read_link("/proc/self/exe").or_else(|_| std::env::current_exe()) {
        let mut dir = exe.parent().map(|p| p.to_path_buf()).unwrap_or_default();
        for _ in 0..8 {
            if dir.join("PROJECT.md").exists() {
                return dir.to_string_lossy().to_string();
            }
            match dir.parent() {
                Some(p) => dir = p.to_path_buf(),
                None => break,
            }
        }
    }
    ".".to_string()
}

// ---------------------------------------------------------------------------
// společný stav UI

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum LeftTab {
    Classes,
    Ast,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Focus {
    Editor,
    Tree,
    Props,
}

pub struct Shared {
    pub root: String,
    pub tabs: Vec<Tab>,
    pub current: usize,
    pub left: LeftTab,
    pub focus: Focus,
    pub ast: Tree,
    pub classes: Tree,
    pub parsed_root: Option<CmmBasic>,
    pub parsed_tab: Option<usize>,
    pub prop_title: String,
    pub prop_rows: Vec<(String, String)>,
    pub show_props: bool,
    pub status: String,
}

impl Shared {
    pub fn new(root: String) -> Shared {
        Shared {
            root,
            tabs: Vec::new(),
            current: 0,
            left: LeftTab::Ast,
            focus: Focus::Editor,
            ast: Tree::new(TreeKind::Ast),
            classes: Tree::new(TreeKind::Classes),
            parsed_root: None,
            parsed_tab: None,
            prop_title: String::new(),
            prop_rows: Vec::new(),
            show_props: true,
            status: String::new(),
        }
    }

    pub fn info(&mut self, text: String) {
        self.status = text;
    }

    pub fn current(&self) -> &Tab {
        &self.tabs[self.current]
    }

    pub fn current_mut(&mut self) -> &mut Tab {
        &mut self.tabs[self.current]
    }

    pub fn resolve_path(&self, input: &str) -> PathBuf {
        let p = PathBuf::from(input);
        if p.is_absolute() {
            return p;
        }
        let in_root = Path::new(&self.root).join(&p);
        if in_root.exists() {
            return in_root;
        }
        if p.exists() {
            return p;
        }
        in_root
    }

    pub fn open_path(&mut self, input: &str) {
        if input.trim().is_empty() {
            return;
        }
        let path = self.resolve_path(input.trim());
        if let Some(inx) = self.tabs.iter().position(|t| t.path.as_ref() == Some(&path)) {
            self.current = inx;
            return;
        }
        let text = match fs::read_to_string(&path) {
            Ok(t) => t,
            Err(e) => {
                self.info(format!("cannot open {}: {}", path.display(), e));
                return;
            }
        };
        let title = path.file_name()
            .and_then(|n| n.to_str())
            .unwrap_or("untitled")
            .to_string();
        let syntax = syntax_for_path(&path);
        let tab = Tab::new(title, Some(path), &text, false, false, syntax);
        self.tabs.push(tab);
        self.current = self.tabs.len() - 1;
    }

    pub fn new_scratch(&mut self) {
        let text = "// cursive-view — Ctrl-O otevře zdroj, Ctrl-R parsuje.\n";
        let tab = Tab::new("untitled".to_string(), None, text, false, false, Syntax::Cmm);
        self.tabs.push(tab);
        self.current = self.tabs.len() - 1;
    }

    pub fn save_current(&mut self) {
        let result = self.current_mut().save();
        match result {
            Ok(()) => self.info("saved".to_string()),
            Err(e) => self.info(e),
        }
    }

    pub fn next_tab(&mut self) {
        if self.tabs.len() > 1 {
            self.current = (self.current + 1) % self.tabs.len();
        }
    }

    pub fn close_tab(&mut self) {
        if self.tabs.len() <= 1 {
            self.tabs.clear();
            self.new_scratch();
            self.parsed_root = None;
            self.parsed_tab = None;
            self.ast.clear();
            self.classes.clear();
            self.prop_rows.clear();
            return;
        }
        let closed = self.current;
        self.tabs.remove(closed);
        if let Some(inx) = self.parsed_tab {
            if inx == closed {
                self.parsed_root = None;
                self.parsed_tab = None;
                self.ast.clear();
                self.classes.clear();
                self.prop_rows.clear();
            } else if inx > closed {
                self.parsed_tab = Some(inx - 1);
            }
        }
        if self.current >= self.tabs.len() {
            self.current = self.tabs.len() - 1;
        }
    }

    pub fn set_output(&mut self, text: String) {
        let mut found = false;
        for t in self.tabs.iter_mut() {
            if t.is_output {
                t.set_text(&text);
                found = true;
            }
        }
        if !found {
            let tab = Tab::new("Parser output".to_string(), None, &text, true,
                               true, Syntax::Text);
            self.tabs.push(tab);
        }
        for (i, t) in self.tabs.iter().enumerate() {
            if t.is_output {
                self.current = i;
                break;
            }
        }
    }

    pub fn rebuild_trees(&mut self) {
        let root = match &self.parsed_root {
            Some(r) => r,
            None => return,
        };
        let ast_expanded = default_ast_expanded(root);
        let class_expanded = default_class_expanded(root);
        self.ast.expanded = ast_expanded;
        self.classes.expanded = class_expanded;
        rebuild_ast(&mut self.ast, root);
        rebuild_classes(&mut self.classes, root);
        self.ast.selected = 0;
        self.classes.selected = 0;
        self.update_props(self.current_tree_kind());
    }

    pub fn update_props(&mut self, kind: TreeKind) {
        let tree = match kind {
            TreeKind::Ast => &self.ast,
            TreeKind::Classes => &self.classes,
        };
        if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
            self.prop_title.clear();
            self.prop_rows.clear();
            return;
        }
        let path = tree.rows[tree.selected].path.clone();
        let mut title_out = tree.rows[tree.selected].label.clone();
        let mut rows = Vec::new();
        if let Some(root) = &self.parsed_root {
            if let Some(node) = node_at(root, &path) {
                title_out = type_name(node.type_tag).to_string();
                rows = properties(node);
            }
        }
        self.prop_title = title_out;
        self.prop_rows = rows;
    }

    pub fn jump_to_line(&mut self, line: i32) {
        if line <= 0 {
            return;
        }
        let target = self.parsed_tab.unwrap_or(self.current);
        if target >= self.tabs.len() {
            return;
        }
        self.current = target;
        self.focus = Focus::Editor;
        let tab = self.current_mut();
        tab.cursor_line = (line as usize).saturating_sub(1);
        tab.cursor_line = tab.cursor_line.min(tab.lines.len().saturating_sub(1));
        tab.cursor_col = 0;
        tab.scroll = tab.cursor_line.saturating_sub(3);
        self.info(format!("line {}", line));
    }

    pub fn do_parse(&mut self) {
        let cur_readonly = self.current().readonly;
        let source_inx = if cur_readonly {
            self.parsed_tab
        } else {
            Some(self.current)
        };
        let source_inx = match source_inx {
            Some(i) if i < self.tabs.len() => i,
            _ => {
                self.info("no source tab to parse".to_string());
                return;
            }
        };
        let text = self.tabs[source_inx].text();
        let prepared = prepare_for_parse(&text);

        match parse_source(&prepared) {
            Ok(tree) => {
                let count = count_nodes(&tree, 0);
                self.parsed_root = Some(tree);
                self.parsed_tab = Some(source_inx);
                self.rebuild_trees();
                self.info(format!("parsed {} nodes", count));
            }
            Err(e) => {
                self.parsed_root = None;
                self.parsed_tab = None;
                self.ast.clear();
                self.classes.clear();
                self.prop_rows.clear();
                self.info(format!("parse error: {}", e));
            }
        }

        let output = run_product(&self.root, &text);
        self.set_output(output);
    }
}

pub type SharedRef = RcShared;

/// sdílený stav pro cursive views: View musejí být Send+Sync, takže
/// Rc<RefCell<>> neprojde — Arc<Mutex<>> s rozhraním borrow/borrow_mut
/// stejným jako RefCell, aby zůstal původní styl volání.
#[derive(Clone)]
pub struct RcShared(Arc<Mutex<Shared>>);

impl RcShared {
    pub fn new(shared: Shared) -> RcShared {
        RcShared(Arc::new(Mutex::new(shared)))
    }

    pub fn borrow(&self) -> MutexGuard<'_, Shared> {
        self.0.lock().unwrap()
    }

    pub fn borrow_mut(&self) -> MutexGuard<'_, Shared> {
        self.0.lock().unwrap()
    }
}
