// rust_view.rs — rust-view: textové IDE nad generovaným Rust parserem
// (gramatika cmm.g), obdoba lang/vala/view a lang/cpp/fltk-view.
//
// Bez externích knihoven: terminál v raw režimu přes `stty`, kreslení
// ANSI truecolor sekvencemi, klávesy čtené přes poll(2)/read(2).
//
// Panely: Classes / AST (vlevo), zdroj nebo Parser output (uprostřed),
// Properties (vpravo).  Parse C-- běží in-process generovaným parserem
// (stuby predikátů — strom je u složitých příkladů degradovaný); Parser
// output dělá python3 product.py se skutečnými predikáty (cmm_comp).
//
// Ovládání: Ctrl-P paleta příkazů, Ctrl-O otevřít, Ctrl-R parsovat,
// Ctrl-S uložit, Ctrl-T další záložka, Ctrl-W zavřít, F1 nápověda,
// Ctrl-Q konec.  Tab přepíná fokus, Enter ve stromu skočí na řádek.

#![allow(warnings, unused)]

mod lexer;
mod cmm_parser;
mod view_introspect;

use std::collections::HashSet;
use std::fs;
use std::os::raw::{c_int, c_ulong, c_void};
use std::panic::{self, AssertUnwindSafe};
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::Mutex;
use std::time::{Duration, Instant};

use cmm_parser::{CmmBasic, Parser};
use view_introspect::*;

// ---------------------------------------------------------------------------
// barvy (One Dark / Zed-like)

type Rgb = (u8, u8, u8);

// dva vzhledy (stejné palety jako cursive-view): Zed (výchozí) a
// TVision (--tv) — klasická paleta Turbo Vision / Borland IDE
pub struct Look {
    pub bg: Rgb,
    pub bg_panel: Rgb,
    pub bg_top: Rgb,
    pub bg_sel: Rgb,
    pub bg_line: Rgb,
    pub bg_cursor: Rgb,
    pub border: Rgb,
    pub fg: Rgb,
    pub fg_dim: Rgb,
    pub fg_muted: Rgb,
    pub accent: Rgb,
    pub green: Rgb,
    pub orange: Rgb,
    pub purple: Rgb,
    pub cyan: Rgb,
    pub red: Rgb,
    pub yellow: Rgb,
    pub status_bg: Rgb,
    pub status_fg: Rgb,
    pub status_key: Rgb,
    pub icon_func: &'static str,
    pub syn: [Rgb; 10],
}

const fn zed_look() -> Look {
    Look {
        bg: (0x28, 0x2c, 0x34),
        bg_panel: (0x21, 0x25, 0x2b),
        bg_top: (0x1b, 0x1e, 0x24),
        bg_sel: (0x3e, 0x44, 0x51),
        bg_line: (0x2c, 0x31, 0x3a),
        bg_cursor: (0x52, 0x8b, 0xff),
        border: (0x18, 0x1a, 0x1f),
        fg: (0xab, 0xb2, 0xbf),
        fg_dim: (0x5c, 0x63, 0x70),
        fg_muted: (0x7f, 0x84, 0x8e),
        accent: (0x61, 0xaf, 0xef),
        green: (0x98, 0xc3, 0x79),
        orange: (0xd1, 0x9a, 0x66),
        purple: (0xc6, 0x78, 0xdd),
        cyan: (0x56, 0xb6, 0xc2),
        red: (0xe0, 0x6c, 0x75),
        yellow: (0xe5, 0xc0, 0x7b),
        status_bg: (0x21, 0x25, 0x2b),
        status_fg: (0x98, 0xc3, 0x79),
        status_key: (0x98, 0xc3, 0x79),
        icon_func: "•",
        syn: [
            (0xab, 0xb2, 0xbf), // Text
            (0x5c, 0x63, 0x70), // Comment
            (0xc6, 0x78, 0xdd), // Keyword
            (0xe5, 0xc0, 0x7b), // Type
            (0x98, 0xc3, 0x79), // Str
            (0xd1, 0x9a, 0x66), // Num
            (0x56, 0xb6, 0xc2), // Preproc
            (0x61, 0xaf, 0xef), // Func
            (0x56, 0xb6, 0xc2), // Op
            (0x7f, 0x84, 0x8e), // Punct
        ],
    }
}

const fn tvision_look() -> Look {
    // barvy Midnight Commandera v Tango terminálu (stejné jako cursive-view):
    // panelová modř #3465a4, desktop #204a87, teal lišty/výběr #06989a,
    // černý text na výběru #2e3436, světle šedé rámečky #d3d7cf
    Look {
        bg: (0x34, 0x65, 0xa4),
        bg_panel: (0x34, 0x65, 0xa4),
        bg_top: (0x20, 0x4a, 0x87),
        bg_sel: (0x06, 0x98, 0x9a),
        bg_line: (0x4a, 0x76, 0xa8),
        bg_cursor: (0x72, 0x9f, 0xcf),
        border: (0xd3, 0xd7, 0xcf),
        fg: (0xd3, 0xd7, 0xcf),
        fg_dim: (0xa8, 0xb2, 0xc0),
        fg_muted: (0xa8, 0xb2, 0xc0),
        accent: (0x72, 0x9f, 0xcf),
        green: (0x8a, 0xe2, 0x34),
        orange: (0xf5, 0x79, 0x00),
        purple: (0xad, 0x7f, 0xa8),
        cyan: (0x06, 0x98, 0x9a),
        red: (0xef, 0x29, 0x29),
        yellow: (0xfc, 0xe9, 0x4f),
        status_bg: (0x06, 0x98, 0x9a),
        status_fg: (0x2e, 0x34, 0x36),
        status_key: (0x20, 0x4a, 0x87),
        icon_func: "•",
        syn: [
            (0xd3, 0xd7, 0xcf), // Text
            (0xa8, 0xb2, 0xc0), // Comment
            (0xfc, 0xe9, 0x4f), // Keyword
            (0x72, 0x9f, 0xcf), // Type
            (0x8a, 0xe2, 0x34), // Str
            (0xf5, 0x79, 0x00), // Num
            (0xad, 0x7f, 0xa8), // Preproc
            (0xe9, 0xb9, 0x6e), // Func
            (0x72, 0x9f, 0xcf), // Op
            (0xa8, 0xb2, 0xc0), // Punct
        ],
    }
}

static LOOKS : [Look; 2] = [zed_look(), tvision_look()];
static LOOK_INX : AtomicUsize = AtomicUsize::new(0);
const LOOK_ZED : usize = 0;
const LOOK_TV : usize = 1;

fn set_look(inx: usize) {
    LOOK_INX.store(inx.min(LOOKS.len() - 1), Ordering::Relaxed);
}

fn look() -> &'static Look {
    &LOOKS[LOOK_INX.load(Ordering::Relaxed).min(LOOKS.len() - 1)]
}

fn bg() -> Rgb { look().bg }
fn bg_panel() -> Rgb { look().bg_panel }
fn bg_top() -> Rgb { look().bg_top }
fn bg_sel() -> Rgb { look().bg_sel }
fn bg_line() -> Rgb { look().bg_line }
fn bg_cursor() -> Rgb { look().bg_cursor }
fn border() -> Rgb { look().border }
fn fg() -> Rgb { look().fg }
fn fg_dim() -> Rgb { look().fg_dim }
fn fg_muted() -> Rgb { look().fg_muted }
fn accent() -> Rgb { look().accent }
fn green() -> Rgb { look().green }
fn orange() -> Rgb { look().orange }
fn purple() -> Rgb { look().purple }
fn cyan() -> Rgb { look().cyan }
fn red() -> Rgb { look().red }
fn yellow() -> Rgb { look().yellow }
fn sel_fg() -> Rgb { if LOOK_INX.load(Ordering::Relaxed) == LOOK_TV { (0x2e, 0x34, 0x36) } else { look().fg } }

#[derive(Clone, Copy, PartialEq)]
struct Sty {
    fg: Rgb,
    bg: Rgb,
    bold: bool,
    italic: bool,
}

impl Sty {
    const fn new(fg: Rgb, bg: Rgb) -> Sty {
        Sty { fg, bg, bold: false, italic: false }
    }
    fn bold(mut self) -> Sty { self.bold = true; self }
    fn italic(mut self) -> Sty { self.italic = true; self }
    fn fg(mut self, fg: Rgb) -> Sty { self.fg = fg; self }
}

fn on(fg: Rgb) -> Sty { Sty::new(fg, bg()) }
fn on_panel(fg: Rgb) -> Sty { Sty::new(fg, bg_panel()) }

// ---------------------------------------------------------------------------
// nízkoúrovňový terminál

#[repr(C)]
struct PollFd {
    fd: c_int,
    events: i16,
    revents: i16,
}

extern "C" {
    fn poll(fds: *mut PollFd, nfds: c_ulong, timeout: c_int) -> c_int;
    fn read(fd: c_int, buf: *mut c_void, count: usize) -> isize;
    fn write(fd: c_int, buf: *const c_void, count: usize) -> isize;
}

const POLLIN: i16 = 1;

fn tty_write(text: &str) {
    let mut bytes = text.as_bytes();
    while !bytes.is_empty() {
        let n = unsafe { write(1, bytes.as_ptr() as *const c_void, bytes.len()) };
        if n <= 0 {
            break;
        }
        bytes = &bytes[n as usize..];
    }
}

fn poll_in(ms: i32) -> bool {
    let mut p = PollFd { fd: 0, events: POLLIN, revents: 0 };
    let n = unsafe { poll(&mut p, 1, ms) };
    n > 0 && (p.revents & POLLIN) != 0
}

fn read_byte() -> Option<u8> {
    let mut b : u8 = 0;
    loop {
        let n = unsafe { read(0, &mut b as *mut u8 as *mut c_void, 1) };
        if n == 1 {
            return Some(b);
        }
        if n == 0 {
            return None;
        }
        // EINTR: čekej znovu
        if !poll_in(-1) {
            return None;
        }
    }
}

struct RawTerm {
    saved: String,
}

impl RawTerm {
    fn new() -> RawTerm {
        let saved = Command::new("stty")
            .arg("-g")
            .stdin(Stdio::inherit())
            .output()
            .ok()
            .and_then(|o| String::from_utf8(o.stdout).ok())
            .map(|s| s.trim().to_string())
            .unwrap_or_default();
        let _ = Command::new("stty").args(["raw", "-echo"]).status();
        tty_write("\x1b[?1049h\x1b[?25l\x1b[?1006h\x1b[?1000h\x1b[2J\x1b[H");
        RawTerm { saved }
    }
}

impl Drop for RawTerm {
    fn drop(&mut self) {
        tty_write("\x1b[?1000l\x1b[?1006l\x1b[?25h\x1b[?1049l\x1b[0m");
        if !self.saved.is_empty() {
            let mut cmd = Command::new("stty");
            for part in self.saved.split_whitespace() {
                cmd.arg(part);
            }
            let _ = cmd.status();
        }
    }
}

fn term_size() -> (usize, usize) {
    if let Ok(o) = Command::new("stty").arg("size").stdin(Stdio::inherit()).output() {
        let text = String::from_utf8_lossy(&o.stdout);
        let mut it = text.split_whitespace();
        if let (Some(r), Some(c)) = (it.next(), it.next()) {
            if let (Ok(rows), Ok(cols)) = (r.parse::<usize>(), c.parse::<usize>()) {
                if rows > 0 && cols > 0 {
                    return (cols, rows);
                }
            }
        }
    }
    let cols = std::env::var("COLUMNS").ok().and_then(|s| s.parse().ok()).unwrap_or(80);
    let rows = std::env::var("LINES").ok().and_then(|s| s.parse().ok()).unwrap_or(24);
    (cols, rows)
}

// ---------------------------------------------------------------------------
// klávesy

#[derive(Clone, Copy, PartialEq)]
enum Key {
    Char(char),
    Ctrl(char),
    Alt(char),
    Up,
    Down,
    Left,
    Right,
    Home,
    End,
    PgUp,
    PgDn,
    Del,
    Enter,
    Tab,
    BackTab,
    Esc,
    F(u8),
    Mouse { btn: u8, x: usize, y: usize, release: bool },
    Unknown,
}

fn read_key() -> Key {
    let b = match read_byte() {
        Some(b) => b,
        None => return Key::Unknown,
    };

    if b == 27 {
        // ESC: samostatný, nebo začátek sekvence
        if !poll_in(15) {
            return Key::Esc;
        }
        let b2 = match read_byte() {
            Some(b) => b,
            None => return Key::Esc,
        };
        if b2 == b'[' {
            let mut seq = Vec::new();
            loop {
                if !poll_in(15) {
                    break;
                }
                let c = match read_byte() {
                    Some(c) => c,
                    None => break,
                };
                seq.push(c);
                if (0x40..=0x7e).contains(&c) {
                    break;
                }
            }
            return parse_csi(&seq).unwrap_or(Key::Unknown);
        }
        if b2 == b'O' {
            if let Some(c) = read_byte() {
                return match c {
                    b'P' => Key::F(1),
                    b'Q' => Key::F(2),
                    b'R' => Key::F(3),
                    b'S' => Key::F(4),
                    _ => Key::Unknown,
                };
            }
            return Key::Unknown;
        }
        if b2.is_ascii_graphic() {
            return Key::Alt(b2 as char);
        }
        return Key::Unknown;
    }

    match b {
        0 => Key::Unknown,
        // Tab/Enter/Backspace mají přednost před rozsahem Ctrl-A..Ctrl-Z
        8 => Key::Ctrl('H'),
        9 => Key::Tab,
        10 | 13 => Key::Enter,
        127 => Key::Ctrl('H'),
        1..=26 => Key::Ctrl((b - 1 + b'A') as char),
        _ => {
            if b < 0x80 {
                return Key::Char(b as char);
            }
            // UTF-8
            let len = if b & 0xE0 == 0xC0 { 2 }
                      else if b & 0xF0 == 0xE0 { 3 }
                      else if b & 0xF8 == 0xF0 { 4 }
                      else { return Key::Unknown };
            let mut bytes = vec![b];
            for _ in 1..len {
                if !poll_in(15) {
                    break;
                }
                match read_byte() {
                    Some(c) => bytes.push(c),
                    None => break,
                }
            }
            match std::str::from_utf8(&bytes) {
                Ok(s) => match s.chars().next() {
                    Some(c) => Key::Char(c),
                    None => Key::Unknown,
                },
                Err(_) => Key::Unknown,
            }
        }
    }
}

fn parse_csi(seq: &[u8]) -> Option<Key> {
    // SGR myš: ESC [ < b ; x ; y M/m  (x, y od 1; b: 0 levé, 64/69 kolečko)
    if seq.first() == Some(&b'<') {
        let text = String::from_utf8_lossy(seq);
        let text = &text[1..text.len() - 1];
        let release = seq.last() == Some(&b'm');
        let mut it = text.split(';');
        let btn = it.next()?.parse::<u16>().ok()?;
        let x = it.next()?.parse::<usize>().ok()?.saturating_sub(1);
        let y = it.next()?.parse::<usize>().ok()?.saturating_sub(1);
        if btn & 32 != 0 {
            return None;   // motion eventy ignorujeme
        }
        return Some(Key::Mouse {
            btn: (btn & 0xff) as u8, x, y, release,
        });
    }
    let last = *seq.last()?;
    match last {
        b'A' => Some(Key::Up),
        b'B' => Some(Key::Down),
        b'C' => Some(Key::Right),
        b'D' => Some(Key::Left),
        b'H' => Some(Key::Home),
        b'F' => Some(Key::End),
        b'Z' => Some(Key::BackTab),
        b'~' => {
            let text = String::from_utf8_lossy(seq);
            let num : u32 = text
                .trim_end_matches('~')
                .split(';')
                .next()
                .unwrap_or("")
                .parse()
                .unwrap_or(0);
            match num {
                1 | 7 => Some(Key::Home),
                2 => None,
                3 => Some(Key::Del),
                4 | 8 => Some(Key::End),
                5 => Some(Key::PgUp),
                6 => Some(Key::PgDn),
                11 => Some(Key::F(1)),
                12 => Some(Key::F(2)),
                13 => Some(Key::F(3)),
                14 => Some(Key::F(4)),
                15 => Some(Key::F(5)),
                17 => Some(Key::F(6)),
                18 => Some(Key::F(7)),
                _ => None,
            }
        }
        _ => None,
    }
}

// ---------------------------------------------------------------------------
// syntax highlighting

#[derive(Clone, Copy, PartialEq, Eq)]
enum Syn {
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
enum Syntax {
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

fn syntax_for_path(path: &Path) -> Syntax {
    match path.extension().and_then(|e| e.to_str()).unwrap_or("") {
        "pas" | "dpr" | "pp" => Syntax::Pascal,
        "cc" | "cpp" | "cxx" | "c" | "h" | "hpp" | "hh" => Syntax::Cmm,
        _ => Syntax::Text,
    }
}

fn highlight_lines(lines: &[Vec<char>], syntax: Syntax) -> Vec<Vec<Syn>> {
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
// záložka / editor

struct Tab {
    title: String,
    path: Option<PathBuf>,
    lines: Vec<Vec<char>>,
    hl: Vec<Vec<Syn>>,
    cursor_line: usize,
    cursor_col: usize,
    scroll: usize,
    hscroll: usize,
    modified: bool,
    readonly: bool,
    is_output: bool,
    syntax: Syntax,
}

fn split_lines(text: &str) -> Vec<Vec<char>> {
    text.split('\n').map(|line| line.chars().collect()).collect()
}

impl Tab {
    fn new(title: String, path: Option<PathBuf>, text: &str, readonly: bool,
           is_output: bool, syntax: Syntax) -> Tab {
        let lines = split_lines(text);
        let hl = highlight_lines(&lines, syntax);
        Tab {
            title, path, lines, hl, cursor_line: 0, cursor_col: 0,
            scroll: 0, hscroll: 0, modified: false, readonly, is_output,
            syntax,
        }
    }

    fn text(&self) -> String {
        let mut out = String::new();
        for (i, line) in self.lines.iter().enumerate() {
            if i > 0 {
                out.push('\n');
            }
            out.extend(line.iter());
        }
        out
    }

    fn line_len(&self, line: usize) -> usize {
        self.lines.get(line).map(|l| l.len()).unwrap_or(0)
    }

    fn set_text(&mut self, text: &str) {
        self.lines = split_lines(text);
        self.hl = highlight_lines(&self.lines, self.syntax);
        self.cursor_line = 0;
        self.cursor_col = 0;
        self.scroll = 0;
        self.hscroll = 0;
        self.modified = false;
    }

    fn rehighlight(&mut self) {
        self.hl = highlight_lines(&self.lines, self.syntax);
    }

    fn clamp_cursor(&mut self) {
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

    fn insert_char(&mut self, c: char) {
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

    fn insert_newline(&mut self) {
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

    fn backspace(&mut self) {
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

    fn delete(&mut self) {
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

    fn move_left(&mut self) {
        if self.cursor_col > 0 {
            self.cursor_col -= 1;
        } else if self.cursor_line > 0 {
            self.cursor_line -= 1;
            self.cursor_col = self.line_len(self.cursor_line);
        }
    }

    fn move_right(&mut self) {
        let len = self.line_len(self.cursor_line);
        if self.cursor_col < len {
            self.cursor_col += 1;
        } else if self.cursor_line + 1 < self.lines.len() {
            self.cursor_line += 1;
            self.cursor_col = 0;
        }
    }

    fn move_up(&mut self) {
        if self.cursor_line > 0 {
            self.cursor_line -= 1;
            let len = self.line_len(self.cursor_line);
            self.cursor_col = self.cursor_col.min(len);
        }
    }

    fn move_down(&mut self) {
        if self.cursor_line + 1 < self.lines.len() {
            self.cursor_line += 1;
            let len = self.line_len(self.cursor_line);
            self.cursor_col = self.cursor_col.min(len);
        }
    }

    fn save(&mut self) -> Result<(), String> {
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
// stromy

#[derive(Clone, Copy, PartialEq, Eq)]
enum Icon {
    Root,
    Class,
    Func,
    Dot,
}

struct Row {
    path: Vec<usize>,
    depth: usize,
    label: String,
    has_children: bool,
    expanded: bool,
    line: i32,
    icon: Icon,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum TreeKind {
    Ast,
    Classes,
}

struct Tree {
    rows: Vec<Row>,
    selected: usize,
    scroll: usize,
    expanded: HashSet<Vec<usize>>,
    kind: TreeKind,
}

impl Tree {
    fn new(kind: TreeKind) -> Tree {
        Tree { rows: Vec::new(), selected: 0, scroll: 0,
               expanded: HashSet::new(), kind }
    }

    fn clear(&mut self) {
        self.rows.clear();
        self.selected = 0;
        self.scroll = 0;
    }
}

fn node_at<'a>(root: &'a CmmBasic, path: &[usize]) -> Option<&'a CmmBasic> {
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

fn count_nodes(node: &CmmBasic, depth: usize) -> usize {
    if depth > 40 {
        return 1;
    }
    1 + subitems(node)
        .into_iter()
        .map(|(_, child)| count_nodes(child, depth + 1))
        .sum::<usize>()
}

// ---------------------------------------------------------------------------
// canvas

#[derive(Clone, Copy)]
struct Cell {
    ch: char,
    st: Sty,
}

struct Canvas {
    w: usize,
    h: usize,
    cells: Vec<Cell>,
}

impl Canvas {
    fn new(w: usize, h: usize, base: Sty) -> Canvas {
        Canvas { w, h, cells: vec![Cell { ch: ' ', st: base }; w * h] }
    }

    fn put(&mut self, x: usize, y: usize, text: &str, st: Sty) {
        if y >= self.h {
            return;
        }
        let mut cx = x;
        for ch in text.chars() {
            if ch == '\n' {
                break;
            }
            if cx >= self.w {
                break;
            }
            self.cells[y * self.w + cx] = Cell { ch, st };
            cx += 1;
        }
    }

    fn put_fit(&mut self, x: usize, y: usize, width: usize, text: &str, st: Sty) {
        let clipped : String = text.chars().take(width).collect();
        self.put(x, y, &clipped, st);
    }

    fn fill(&mut self, x: usize, y: usize, w: usize, h: usize, st: Sty) {
        for yy in y..(y + h).min(self.h) {
            for xx in x..(x + w).min(self.w) {
                self.cells[yy * self.w + xx] = Cell { ch: ' ', st };
            }
        }
    }

    fn vline(&mut self, x: usize, y: usize, h: usize, st: Sty) {
        if x >= self.w {
            return;
        }
        for yy in y..(y + h).min(self.h) {
            self.cells[yy * self.w + x] = Cell { ch: '│', st };
        }
    }

    fn hline(&mut self, x: usize, y: usize, w: usize, st: Sty) {
        if y >= self.h {
            return;
        }
        for xx in x..(x + w).min(self.w) {
            self.cells[y * self.w + xx] = Cell { ch: '─', st };
        }
    }

    fn round_box(&mut self, x: usize, y: usize, w: usize, h: usize, st: Sty) {
        if w < 2 || h < 2 {
            return;
        }
        self.fill(x, y, w, h, st);
        self.put(x, y, "╭", st);
        self.put(x + w - 1, y, "╮", st);
        self.put(x, y + h - 1, "╰", st);
        self.put(x + w - 1, y + h - 1, "╯", st);
        self.hline(x + 1, y, w.saturating_sub(2), st);
        self.hline(x + 1, y + h - 1, w.saturating_sub(2), st);
        self.vline(x, y + 1, h.saturating_sub(2), st);
        self.vline(x + w - 1, y + 1, h.saturating_sub(2), st);
    }

    fn render(&self) -> String {
        let mut out = String::with_capacity(self.w * self.h * 4);
        let mut current : Option<Sty> = None;
        for y in 0..self.h {
            out.push_str(&format!("\x1b[{};1H", y + 1));
            for x in 0..self.w {
                let cell = self.cells[y * self.w + x];
                if current != Some(cell.st) {
                    out.push_str("\x1b[0m");
                    out.push_str(&ansi(cell.st));
                    current = Some(cell.st);
                }
                out.push(cell.ch);
            }
            out.push_str("\x1b[0m\x1b[K");
            current = None;
        }
        out
    }
}

fn ansi(st: Sty) -> String {
    let mut s = format!(
        "\x1b[38;2;{};{};{}m\x1b[48;2;{};{};{}m",
        st.fg.0, st.fg.1, st.fg.2, st.bg.0, st.bg.1, st.bg.2
    );
    if st.bold {
        s.push_str("\x1b[1m");
    }
    if st.italic {
        s.push_str("\x1b[3m");
    }
    s
}

// ---------------------------------------------------------------------------
// aplikace

#[derive(Clone, Copy, PartialEq, Eq)]
enum Focus {
    Editor,
    Tree,
    Props,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum LeftTab {
    Classes,
    Ast,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Cmd {
    Palette,
    Open,
    Parse,
    Save,
    ShowAst,
    ShowClasses,
    ToggleProps,
    NextTab,
    CloseTab,
    GotoLine,
    Help,
    Quit,
}

const CMDS : &[Cmd] = &[
    Cmd::Open, Cmd::Parse, Cmd::Save, Cmd::ShowAst, Cmd::ShowClasses,
    Cmd::ToggleProps, Cmd::NextTab, Cmd::CloseTab, Cmd::GotoLine,
    Cmd::Help, Cmd::Quit,
];

fn cmd_name(c : Cmd) -> &'static str {
    match c {
        Cmd::Palette => "Command Palette",
        Cmd::Open => "Open File…",
        Cmd::Parse => "Parse C--",
        Cmd::Save => "Save",
        Cmd::ShowAst => "Show AST",
        Cmd::ShowClasses => "Show Classes",
        Cmd::ToggleProps => "Toggle Properties",
        Cmd::NextTab => "Next Tab",
        Cmd::CloseTab => "Close Tab",
        Cmd::GotoLine => "Go to Line…",
        Cmd::Help => "Help",
        Cmd::Quit => "Quit",
    }
}

fn cmd_key(c : Cmd) -> &'static str {
    match c {
        Cmd::Palette => "^P",
        Cmd::Open => "^O",
        Cmd::Parse => "^R",
        Cmd::Save => "^S",
        Cmd::ShowAst => "^A",
        Cmd::ShowClasses => "^C",
        Cmd::ToggleProps => "",
        Cmd::NextTab => "^T",
        Cmd::CloseTab => "^W",
        Cmd::GotoLine => "",
        Cmd::Help => "F1",
        Cmd::Quit => "^Q",
    }
}

fn filter_cmds(query: &str) -> Vec<Cmd> {
    let q = query.to_lowercase();
    CMDS.iter()
        .copied()
        .filter(|c| q.is_empty() || cmd_name(*c).to_lowercase().contains(&q))
        .collect()
}

struct Palette {
    input: String,
    selected: usize,
}

#[derive(Clone, Copy)]
enum PromptAction {
    Open,
    Goto,
}

struct Prompt {
    label: String,
    input: String,
    action: PromptAction,
}

enum Overlay {
    None,
    Palette(Palette),
    Prompt(Prompt),
    Help,
}

struct App {
    root: String,
    tabs: Vec<Tab>,
    current: usize,
    focus: Focus,
    left: LeftTab,
    ast: Tree,
    classes: Tree,
    parsed_root: Option<CmmBasic>,
    parsed_tab: Option<usize>,
    prop_title: String,
    prop_rows: Vec<(String, String)>,
    prop_scroll: usize,
    overlay: Overlay,
    message: Option<(String, Instant)>,
    show_props: bool,
    quit: bool,
    // klikací zóny z posledního vykreslení: (od, do, ...)
    tab_rects: Vec<(usize, usize, usize)>,      // záložky v tab baru
    hint_rects: Vec<(usize, usize, Cmd)>,       // hints na stavovém řádku
}

impl App {
    fn new(root: String) -> App {
        App {
            root,
            tabs: Vec::new(),
            current: 0,
            focus: Focus::Editor,
            left: LeftTab::Ast,
            ast: Tree::new(TreeKind::Ast),
            classes: Tree::new(TreeKind::Classes),
            parsed_root: None,
            parsed_tab: None,
            prop_title: String::new(),
            prop_rows: Vec::new(),
            prop_scroll: 0,
            overlay: Overlay::None,
            message: None,
            show_props: true,
            quit: false,
            tab_rects: Vec::new(),
            hint_rects: Vec::new(),
        }
    }

    fn info(&mut self, text: String) {
        self.message = Some((text, Instant::now()));
    }

    fn current(&self) -> &Tab {
        &self.tabs[self.current]
    }

    fn current_mut(&mut self) -> &mut Tab {
        &mut self.tabs[self.current]
    }

    fn resolve_path(&self, input: &str) -> PathBuf {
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

    fn open_path(&mut self, input: &str) {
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
        self.focus = Focus::Editor;
    }

    fn new_scratch(&mut self) {
        let text = "// rust-view — Ctrl-O otevře zdroj, Ctrl-R parsuje.\n";
        let tab = Tab::new("untitled".to_string(), None, text, false, false, Syntax::Cmm);
        self.tabs.push(tab);
        self.current = self.tabs.len() - 1;
    }

    fn save_current(&mut self) {
        let result = self.current_mut().save();
        match result {
            Ok(()) => self.info("saved".to_string()),
            Err(e) => self.info(e),
        }
    }

    fn next_tab(&mut self) {
        if self.tabs.len() > 1 {
            self.current = (self.current + 1) % self.tabs.len();
        }
    }

    fn select_tab(&mut self, inx: usize) {
        if inx < self.tabs.len() {
            self.current = inx;
        }
    }

    fn close_tab(&mut self) {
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

    fn set_output(&mut self, text: String) {
        if let Some(inx) = self.tabs.iter().position(|t| t.is_output) {
            self.tabs[inx].set_text(&text);
            self.tabs[inx].scroll = 0;
            self.current = inx;
        } else {
            let tab = Tab::new("Parser output".to_string(), None, &text, true,
                               true, Syntax::Text);
            self.tabs.push(tab);
            self.current = self.tabs.len() - 1;
        }
        self.focus = Focus::Editor;
    }

    fn rebuild_trees(&mut self) {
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
        self.ast.scroll = 0;
        self.classes.selected = 0;
        self.classes.scroll = 0;
        self.update_props(TreeKind::Ast);
    }

    fn update_props(&mut self, kind: TreeKind) {
        let (path, title) = {
            let tree = match kind {
                TreeKind::Ast => &self.ast,
                TreeKind::Classes => &self.classes,
            };
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                (None, String::new())
            } else {
                (Some(tree.rows[tree.selected].path.clone()),
                 tree.rows[tree.selected].label.clone())
            }
        };
        let path = match path {
            Some(p) => p,
            None => {
                self.prop_title.clear();
                self.prop_rows.clear();
                return;
            }
        };
        let mut title_out = title;
        let mut rows = Vec::new();
        if let Some(root) = &self.parsed_root {
            if let Some(node) = node_at(root, &path) {
                title_out = type_name(node.type_tag).to_string();
                rows = properties(node);
            }
        }
        self.prop_title = title_out;
        self.prop_rows = rows;
        self.prop_scroll = 0;
    }

    fn jump_to_line(&mut self, line: i32) {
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

    fn do_parse(&mut self) {
        let source_inx = if self.current().readonly {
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

        let result = parse_source(&prepared);
        match result {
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

    fn run_cmd(&mut self, cmd: Cmd) {
        match cmd {
            Cmd::Palette => {
                self.overlay = Overlay::Palette(Palette {
                    input: String::new(),
                    selected: 0,
                });
            }
            Cmd::Open => {
                self.overlay = Overlay::Prompt(Prompt {
                    label: "Open file (relative to project root)".to_string(),
                    input: "tests/parsers/".to_string(),
                    action: PromptAction::Open,
                });
            }
            Cmd::Parse => self.do_parse(),
            Cmd::Save => self.save_current(),
            Cmd::ShowAst => {
                self.left = LeftTab::Ast;
                self.focus = Focus::Tree;
                self.update_props(TreeKind::Ast);
            }
            Cmd::ShowClasses => {
                self.left = LeftTab::Classes;
                self.focus = Focus::Tree;
                self.update_props(TreeKind::Classes);
            }
            Cmd::ToggleProps => {
                self.show_props = !self.show_props;
                if !self.show_props && self.focus == Focus::Props {
                    self.focus = Focus::Editor;
                }
            }
            Cmd::NextTab => self.next_tab(),
            Cmd::CloseTab => self.close_tab(),
            Cmd::GotoLine => {
                self.overlay = Overlay::Prompt(Prompt {
                    label: "Go to line".to_string(),
                    input: String::new(),
                    action: PromptAction::Goto,
                });
            }
            Cmd::Help => self.overlay = Overlay::Help,
            Cmd::Quit => self.quit = true,
        }
    }

    fn next_focus(&mut self, back: bool) {
        let has_props = self.show_props;
        let order = if has_props {
            vec![Focus::Editor, Focus::Tree, Focus::Props]
        } else {
            vec![Focus::Editor, Focus::Tree]
        };
        let pos = order.iter().position(|f| *f == self.focus).unwrap_or(0);
        let next = if back {
            (pos + order.len() - 1) % order.len()
        } else {
            (pos + 1) % order.len()
        };
        self.focus = order[next];
        if self.focus == Focus::Tree {
            self.update_props(self.left_kind());
        }
    }

    fn left_kind(&self) -> TreeKind {
        match self.left {
            LeftTab::Ast => TreeKind::Ast,
            LeftTab::Classes => TreeKind::Classes,
        }
    }

    fn tree(&self) -> &Tree {
        match self.left {
            LeftTab::Ast => &self.ast,
            LeftTab::Classes => &self.classes,
        }
    }

    fn tree_mut(&mut self) -> &mut Tree {
        match self.left {
            LeftTab::Ast => &mut self.ast,
            LeftTab::Classes => &mut self.classes,
        }
    }

    fn toggle_row(&mut self) {
        let kind = self.left_kind();
        let (path, has_children, expanded) = {
            let tree = self.tree();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.path.clone(), row.has_children, row.expanded)
        };
        if !has_children {
            return;
        }
        let expanded_new = !expanded;
        {
            let tree = self.tree_mut();
            if expanded_new {
                tree.expanded.insert(path);
            } else {
                tree.expanded.remove(&path);
            }
        }
        if let Some(root) = &self.parsed_root {
            match kind {
                TreeKind::Ast => rebuild_ast(&mut self.ast, root),
                TreeKind::Classes => rebuild_classes(&mut self.classes, root),
            }
        }
        self.update_props(kind);
    }

    fn tree_up(&mut self) {
        let tree = self.tree_mut();
        if tree.selected > 0 {
            tree.selected -= 1;
        }
        self.update_props(self.left_kind());
    }

    fn tree_down(&mut self) {
        let tree = self.tree_mut();
        if tree.selected + 1 < tree.rows.len() {
            tree.selected += 1;
        }
        self.update_props(self.left_kind());
    }

    fn tree_left(&mut self) {
        let kind = self.left_kind();
        let (path, expanded) = {
            let tree = self.tree();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.path.clone(), row.expanded)
        };
        if expanded && path.len() > 0 {
            self.tree_mut().expanded.remove(&path);
            if let Some(root) = &self.parsed_root {
                match kind {
                    TreeKind::Ast => rebuild_ast(&mut self.ast, root),
                    TreeKind::Classes => rebuild_classes(&mut self.classes, root),
                }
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
        self.update_props(kind);
    }

    fn tree_right(&mut self) {
        let kind = self.left_kind();
        let (path, has_children, expanded) = {
            let tree = self.tree();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.path.clone(), row.has_children, row.expanded)
        };
        if has_children && !expanded {
            self.tree_mut().expanded.insert(path);
            if let Some(root) = &self.parsed_root {
                match kind {
                    TreeKind::Ast => rebuild_ast(&mut self.ast, root),
                    TreeKind::Classes => rebuild_classes(&mut self.classes, root),
                }
            }
            self.update_props(kind);
        } else {
            self.tree_down();
        }
    }

    fn tree_activate(&mut self) {
        let (line, has_children) = {
            let tree = self.tree();
            if tree.rows.is_empty() || tree.selected >= tree.rows.len() {
                return;
            }
            let row = &tree.rows[tree.selected];
            (row.line, row.has_children)
        };
        if line > 0 {
            self.jump_to_line(line);
        } else if has_children {
            self.toggle_row();
        }
    }

    fn handle_overlay(&mut self, overlay: Overlay, key: Key) {
        match overlay {
            Overlay::None => {}
            Overlay::Help => {
                match key {
                    Key::Esc | Key::Enter | Key::F(1) => {}
                    Key::Char('q') => {}
                    _ => { self.overlay = Overlay::Help; }
                }
            }
            Overlay::Palette(mut p) => {
                match key {
                    Key::Esc => {}
                    Key::Ctrl('P') => {}
                    Key::Enter => {
                        let items = filter_cmds(&p.input);
                        if !items.is_empty() {
                            let inx = p.selected.min(items.len() - 1);
                            let cmd = items[inx];
                            self.run_cmd(cmd);
                        }
                    }
                    Key::Up => {
                        if p.selected > 0 {
                            p.selected -= 1;
                        }
                        self.overlay = Overlay::Palette(p);
                    }
                    Key::Down => {
                        let items = filter_cmds(&p.input);
                        if p.selected + 1 < items.len() {
                            p.selected += 1;
                        }
                        self.overlay = Overlay::Palette(p);
                    }
                    Key::Ctrl('H') => {
                        p.input.pop();
                        p.selected = 0;
                        self.overlay = Overlay::Palette(p);
                    }
                    Key::Char(c) => {
                        p.input.push(c);
                        p.selected = 0;
                        self.overlay = Overlay::Palette(p);
                    }
                    _ => {
                        self.overlay = Overlay::Palette(p);
                    }
                }
            }
            Overlay::Prompt(mut p) => {
                match key {
                    Key::Esc => {}
                    Key::Ctrl('H') => {
                        p.input.pop();
                        self.overlay = Overlay::Prompt(p);
                    }
                    Key::Enter => {
                        let input = p.input.trim().to_string();
                        match p.action {
                            PromptAction::Open => self.open_path(&input),
                            PromptAction::Goto => {
                                if let Ok(n) = input.parse::<i32>() {
                                    self.jump_to_line(n);
                                }
                            }
                        }
                    }
                    Key::Char(c) => {
                        p.input.push(c);
                        self.overlay = Overlay::Prompt(p);
                    }
                    _ => {
                        self.overlay = Overlay::Prompt(p);
                    }
                }
            }
        }
    }

    fn handle_mouse(&mut self, btn: u8, x: usize, y: usize, release: bool) {
        if release || !matches!(self.overlay, Overlay::None) {
            return;
        }
        let (w, h) = term_size();
        if w < 30 || h < 8 {
            return;
        }
        let (left_w, right_w, _center_w, _body_h) = layout(w, h, self.show_props);
        let status_y = h - 1;
        let body_y = 3;

        // kolečko: posun výběru ve stromu (64 nahoru, 65 dolů)
        if btn == 64 || btn == 65 {
            for _ in 0..3 {
                if btn == 64 {
                    self.tree_up();
                } else {
                    self.tree_down();
                }
            }
            return;
        }

        // tab bar (řádek 1): klik na název záložky ji přepne
        if y == 1 {
            for (x0, x1, inx) in self.tab_rects.clone() {
                if x >= x0 && x < x1 {
                    self.select_tab(inx);
                    return;
                }
            }
            return;
        }
        // hlavičky panelů (řádek 2): CLASSES / AST přepnou panel,
        // klik do hlavičky editoru/properties nastaví fokus
        if y == 2 {
            if x >= 1 && x < 10 {
                self.left = LeftTab::Classes;
                self.update_props(TreeKind::Classes);
                return;
            }
            if x >= 11 && x < 16 {
                self.left = LeftTab::Ast;
                self.update_props(TreeKind::Ast);
                return;
            }
            if right_w > 0 && x >= w.saturating_sub(right_w) {
                self.focus = Focus::Props;
                return;
            }
            if x >= left_w + 1 {
                self.focus = Focus::Editor;
            }
            return;
        }
        // tělo stromu: klik vybere položku (=> Properties)
        if y >= body_y && y < status_y && x < left_w {
            let tree = self.tree();
            if !tree.rows.is_empty() {
                let inx = tree.scroll + (y - body_y);
                if inx < tree.rows.len() {
                    self.tree_mut().selected = inx;
                    let kind = self.left_kind();
                    self.update_props(kind);
                }
            }
            return;
        }
        // stavový řádek: klik na hint spustí příkaz
        if y == status_y {
            for (x0, x1, cmd) in self.hint_rects.clone() {
                if x >= x0 && x < x1 {
                    self.run_cmd(cmd);
                    return;
                }
            }
        }
    }

    fn handle_key(&mut self, key: Key) {
        // globální klávesy
        match key {
            Key::Ctrl('Q') => { self.quit = true; return; }
            Key::Ctrl('A') => {
                self.left = LeftTab::Ast;
                self.update_props(TreeKind::Ast);
                return;
            }
            Key::Ctrl('C') => {
                self.left = LeftTab::Classes;
                self.update_props(TreeKind::Classes);
                return;
            }
            Key::F(1) => { self.overlay = Overlay::Help; return; }
            Key::F(5) => { self.do_parse(); return; }
            Key::Ctrl('P') => {
                match &self.overlay {
                    Overlay::Palette(_) => self.overlay = Overlay::None,
                    _ => self.overlay = Overlay::Palette(Palette { input: String::new(), selected: 0 }),
                }
                return;
            }
            Key::Ctrl('O') => {
                self.overlay = Overlay::Prompt(Prompt {
                    label: "Open file (relative to project root)".to_string(),
                    input: "tests/parsers/".to_string(),
                    action: PromptAction::Open,
                });
                return;
            }
            Key::Ctrl('R') => { self.do_parse(); return; }
            Key::Ctrl('S') => { self.save_current(); return; }
            Key::Ctrl('T') => { self.next_tab(); return; }
            Key::Ctrl('W') => { self.close_tab(); return; }
            Key::Alt(c) if c.is_ascii_digit() => {
                let n = c.to_digit(10).unwrap_or(0) as usize;
                if n >= 1 && n <= 9 {
                    self.select_tab(n - 1);
                }
                return;
            }
            _ => {}
        }

        if !matches!(self.overlay, Overlay::None) {
            let overlay = std::mem::replace(&mut self.overlay, Overlay::None);
            self.handle_overlay(overlay, key);
            return;
        }

        match key {
            Key::Tab => { self.next_focus(false); return; }
            Key::BackTab => { self.next_focus(true); return; }
            _ => {}
        }

        match self.focus {
            Focus::Editor => self.handle_editor_key(key),
            Focus::Tree => self.handle_tree_key(key),
            Focus::Props => self.handle_props_key(key),
        }
    }

    fn handle_editor_key(&mut self, key: Key) {
        match key {
            Key::Char(c) => self.current_mut().insert_char(c),
            Key::Enter => self.current_mut().insert_newline(),
            Key::Ctrl('H') => self.current_mut().backspace(),
            Key::Del => self.current_mut().delete(),
            Key::Up => self.current_mut().move_up(),
            Key::Down => self.current_mut().move_down(),
            Key::Left => self.current_mut().move_left(),
            Key::Right => self.current_mut().move_right(),
            Key::Home => { self.current_mut().cursor_col = 0; }
            Key::End => {
                let len = {
                    let tab = self.current();
                    tab.line_len(tab.cursor_line)
                };
                self.current_mut().cursor_col = len;
            }
            Key::PgUp => {
                let tab = self.current_mut();
                let step = 10;
                tab.cursor_line = tab.cursor_line.saturating_sub(step);
                tab.clamp_cursor();
            }
            Key::PgDn => {
                let max_line = {
                    let tab = self.current();
                    tab.lines.len().saturating_sub(1)
                };
                let tab = self.current_mut();
                tab.cursor_line = (tab.cursor_line + 10).min(max_line);
                tab.clamp_cursor();
            }
            _ => {}
        }
    }

    fn handle_tree_key(&mut self, key: Key) {
        match key {
            Key::Up => self.tree_up(),
            Key::Down => self.tree_down(),
            Key::Left => self.tree_left(),
            Key::Right => self.tree_right(),
            Key::Home => {
                self.tree_mut().selected = 0;
                self.update_props(self.left_kind());
            }
            Key::End => {
                let last = self.tree().rows.len().saturating_sub(1);
                self.tree_mut().selected = last;
                self.update_props(self.left_kind());
            }
            Key::PgUp => {
                let tree = self.tree_mut();
                tree.selected = tree.selected.saturating_sub(10);
                self.update_props(self.left_kind());
            }
            Key::PgDn => {
                let max = self.tree().rows.len().saturating_sub(1);
                let tree = self.tree_mut();
                tree.selected = (tree.selected + 10).min(max);
                self.update_props(self.left_kind());
            }
            Key::Char(' ') => self.toggle_row(),
            Key::Enter => self.tree_activate(),
            Key::Char('?') => self.overlay = Overlay::Help,
            _ => {}
        }
    }

    fn handle_props_key(&mut self, key: Key) {
        match key {
            Key::Up => { self.prop_scroll = self.prop_scroll.saturating_sub(1); }
            Key::Down => {
                if self.prop_scroll + 1 < self.prop_rows.len() {
                    self.prop_scroll += 1;
                }
            }
            Key::PgUp => { self.prop_scroll = self.prop_scroll.saturating_sub(10); }
            Key::PgDn => {
                if self.prop_rows.len() > 0 {
                    self.prop_scroll = (self.prop_scroll + 10)
                        .min(self.prop_rows.len() - 1);
                }
            }
            _ => {}
        }
    }

    fn ensure_visible(&mut self, w: usize, h: usize) {
        if self.tabs.is_empty() {
            return;
        }
        let (_left_w, _right_w, center_w, body_h) = layout(w, h, self.show_props);
        if body_h == 0 {
            return;
        }
        {
            let tab = self.current_mut();
            if tab.cursor_line < tab.scroll {
                tab.scroll = tab.cursor_line;
            } else if tab.cursor_line >= tab.scroll + body_h {
                tab.scroll = tab.cursor_line + 1 - body_h;
            }

            // horizontální scroll podle kurzoru
            if !tab.readonly {
                let digits = tab.lines.len().to_string().len().max(2);
                let gutter = digits + 2;
                let text_w = center_w.saturating_sub(gutter + 1);
                if text_w > 0 {
                    let mut disp = 0;
                    let line = &tab.lines[tab.cursor_line];
                    for (i, ch) in line.iter().enumerate() {
                        if i >= tab.cursor_col {
                            break;
                        }
                        disp += if *ch == '\t' { 4 - (disp % 4) } else { 1 };
                    }
                    if disp < tab.hscroll {
                        tab.hscroll = disp;
                    } else if disp >= tab.hscroll + text_w {
                        tab.hscroll = disp + 1 - text_w;
                    }
                }
            }
        }
        {
            let tree = self.tree_mut();
            if tree.selected < tree.scroll {
                tree.scroll = tree.selected;
            } else if tree.selected >= tree.scroll + body_h {
                tree.scroll = tree.selected + 1 - body_h;
            }
        }
    }

    fn draw(&mut self, w: usize, h: usize) {
        if w < 30 || h < 8 {
            tty_write("\x1b[H\x1b[2Jrust-view: terminal too small");
            return;
        }
        if self.tabs.is_empty() {
            self.new_scratch();
        }
        self.ensure_visible(w, h);

        let mut c = Canvas::new(w, h, on(bg()));
        let (left_w, right_w, center_w, body_h) = layout(w, h, self.show_props);
        let status_y = h - 1;
        let body_y = 3;

        // top bar
        c.fill(0, 0, w, 1, Sty::new(fg(), bg_top()));
        c.put(0, 0, " rust-view", Sty::new(accent(), bg_top()).bold());
        let title = {
            let tab = self.current();
            match &tab.path {
                Some(p) => p.strip_prefix(&self.root)
                    .map(|r| r.display().to_string())
                    .unwrap_or_else(|_| p.display().to_string()),
                None => tab.title.clone(),
            }
        };
        c.put(11, 0, "›", on(bg_top()).fg(fg_dim()));
        c.put_fit(13, 0, w.saturating_sub(30), &title, on(bg_top()).fg(fg_muted()));
        c.put(w.saturating_sub(18), 0, "C--  ·  cmm.g", on(bg_top()).fg(fg_dim()));

        // tab bar
        self.tab_rects.clear();
        c.fill(0, 1, w, 1, Sty::new(fg_dim(), bg_top()));
        let mut x = 1;
        for (inx, tab) in self.tabs.iter().enumerate() {
            if x >= w {
                break;
            }
            let active = inx == self.current;
            let dot = if tab.modified { " ●" } else { "" };
            let label = format!(" {}{} ", tab.title, dot);
            let st = if active {
                Sty::new(fg(), bg()).bold()
            } else {
                Sty::new(fg_dim(), bg_top())
            };
            c.put_fit(x, 1, w.saturating_sub(x), &label, st);
            self.tab_rects.push((x, x + label.chars().count(), inx));
            x += label.chars().count() + 1;
        }

        // panely
        c.fill(0, 2, left_w, status_y - 2, on_panel(bg_panel()));
        if right_w > 0 {
            let rx = w - right_w;
            c.fill(rx, 2, right_w, status_y - 2, on_panel(bg_panel()));
            c.fill(rx - 1, 2, 1, status_y - 2, Sty::new(border(), border()));
        }
        let cx = left_w + 1;
        c.fill(cx, 2, center_w, status_y - 2, on(bg()));
        c.fill(left_w, 2, 1, status_y - 2, Sty::new(border(), border()));

        // levý panel: přepínač Classes/AST
        let classes_active = self.left == LeftTab::Classes;
        let ast_active = self.left == LeftTab::Ast;
        let focus_tree = self.focus == Focus::Tree;
        let tab_st = |active: bool| {
            if active {
                on_panel(accent()).bold()
            } else {
                on_panel(fg_dim())
            }
        };
        c.put(1, 2, " CLASSES ", tab_st(classes_active));
        c.put(11, 2, " AST ", tab_st(ast_active));
        if focus_tree {
            c.put(0, 2, "▍", on_panel(accent()));
        }

        // pravý panel header
        if right_w > 0 {
            let rx = w - right_w;
            c.put(rx + 1, 2, "PROPERTIES", on_panel(if self.focus == Focus::Props { accent() } else { fg_dim() }));
            if !self.prop_title.is_empty() {
                let avail = right_w.saturating_sub(13);
                c.put_fit(rx + 13, 2, avail, &self.prop_title, on_panel(fg_muted()));
            }
            if self.focus == Focus::Props {
                c.put(rx, 2, "▍", on_panel(accent()));
            }
        }

        // editor header
        {
            let tab = self.current();
            let st = on(if self.focus == Focus::Editor { accent() } else { fg_muted() });
            if self.focus == Focus::Editor {
                c.put(cx, 2, "▍", on(accent()));
            }
            let label = if tab.readonly {
                format!("{}  (read-only)", tab.title)
            } else {
                tab.title.clone()
            };
            c.put_fit(cx + 2, 2, center_w.saturating_sub(2), &label, st);
            let right = match tab.syntax {
                Syntax::Cmm => "C--",
                Syntax::Pascal => "Pascal",
                Syntax::Text => "text",
            };
            c.put_fit(cx + center_w.saturating_sub(right.len() + 1), 2, right.len(), right,
                      on(fg_dim()));
        }

        // tělo editoru
        self.draw_editor(&mut c, cx, body_y, center_w, body_h);
        // levý strom
        self.draw_tree(&mut c, 0, body_y, left_w, body_h);
        // properties
        if right_w > 0 {
            let rx = w - right_w;
            self.draw_props(&mut c, rx, body_y, right_w, body_h);
        }

        // status bar: focus, klikatelné hints (jako TV), zpráva, pozice
        let l = look();
        let st_bg = if LOOK_INX.load(Ordering::Relaxed) == LOOK_TV {
            l.status_bg
        } else {
            bg_top()
        };
        c.fill(0, status_y, w, 1, Sty::new(l.status_fg, st_bg));
        self.hint_rects.clear();
        let focus_name = match self.focus {
            Focus::Editor => " EDIT ",
            Focus::Tree => " TREE ",
            Focus::Props => " PROPS",
        };
        c.put(0, status_y, focus_name,
              Sty::new(if LOOK_INX.load(Ordering::Relaxed) == LOOK_TV {
                  l.status_key
              } else {
                  accent()
              }, st_bg).bold());
        let hints : &[(&str, &str, Cmd)] = &[
            ("^O", "Open", Cmd::Open),
            ("^R", "Parse", Cmd::Parse),
            ("^S", "Save", Cmd::Save),
            ("^A", "AST", Cmd::ShowAst),
            ("^C", "Classes", Cmd::ShowClasses),
            ("^P", "Palette", Cmd::Palette),
            ("F1", "Help", Cmd::Help),
            ("^Q", "Quit", Cmd::Quit),
        ];
        let mut sx = 8;
        for (key, label, cmd) in hints.iter() {
            let klen = key.chars().count();
            let llen = label.chars().count();
            if sx + klen + llen + 4 >= w {
                break;
            }
            c.put(sx, status_y, key,
                  Sty::new(l.status_key, st_bg).bold());
            c.put(sx + klen + 1, status_y, label,
                  Sty::new(l.status_fg, st_bg));
            c.put(sx + klen + llen + 2, status_y, "│",
                  Sty::new(l.status_fg, st_bg));
            self.hint_rects.push((sx, sx + klen + 1 + llen, *cmd));
            sx += klen + llen + 4;
        }
        if let Some((msg, when)) = &self.message {
            if when.elapsed() < Duration::from_secs(6) {
                let color = if msg.contains("error") || msg.contains("cannot") {
                    l.red
                } else {
                    l.green
                };
                let avail = w.saturating_sub(sx + 26);
                if avail > 3 {
                    c.put_fit(sx, status_y, avail, msg, Sty::new(color, st_bg));
                }
            }
        }
        if self.current().readonly {
            let right = "Parser output";
            c.put(w.saturating_sub(right.len() + 1), status_y, right,
                  Sty::new(l.status_fg, st_bg));
        } else {
            let tab = self.current();
            let pos = format!("Ln {}, Col {} ",
                              tab.cursor_line + 1, tab.cursor_col + 1);
            c.put(w.saturating_sub(pos.len() + 1), status_y, &pos,
                  Sty::new(l.status_fg, st_bg));
        }

        // overlaye
        match &self.overlay {
            Overlay::None => {}
            Overlay::Palette(p) => self.draw_palette(&mut c, w, h, p),
            Overlay::Prompt(p) => self.draw_prompt(&mut c, w, h, p),
            Overlay::Help => self.draw_help(&mut c, w, h),
        }

        tty_write(&c.render());
    }

    fn draw_editor(&self, c: &mut Canvas, x: usize, y: usize, w: usize, h: usize) {
        if h == 0 || w < 4 {
            return;
        }
        let tab = self.current();
        let total = tab.lines.len();
        let digits = total.to_string().len().max(2);
        let gutter = digits + 2;
        if w <= gutter + 2 {
            return;
        }
        let text_w = w - gutter - 1;
        let top = tab.scroll.min(total.saturating_sub(1));
        let current_line = tab.cursor_line;

        for row in 0..h {
            let line_inx = top + row;
            if line_inx >= total {
                break;
            }
            let yy = y + row;
            let is_current = line_inx == current_line && !tab.readonly;
            let base_bg = if is_current { bg_line() } else { bg() };
            c.fill(x, yy, w, 1, on(base_bg));

            let num_st = if is_current {
                Sty::new(accent(), base_bg).bold()
            } else {
                Sty::new(fg_dim(), base_bg)
            };
            let num = format!("{:>width$}", line_inx + 1, width = digits);
            c.put(x + 1, yy, &num, num_st);
            c.put(x + gutter, yy, "│", Sty::new(border(), base_bg));

            let line = &tab.lines[line_inx];
            let hl = tab.hl.get(line_inx);

            // rozvinutí tabů na 4 znaky
            let mut cells : Vec<(char, Syn)> = Vec::with_capacity(line.len());
            for (i, ch) in line.iter().enumerate() {
                let s = hl.and_then(|v| v.get(i)).copied().unwrap_or(Syn::Text);
                if *ch == '\t' {
                    let stop = 4 - (cells.len() % 4);
                    for _ in 0..stop {
                        cells.push((' ', s));
                    }
                } else {
                    cells.push((*ch, s));
                }
            }

            let cursor_disp = if is_current {
                let mut disp = 0;
                for (i, ch) in line.iter().enumerate() {
                    if i >= tab.cursor_col {
                        break;
                    }
                    disp += if *ch == '\t' { 4 - (disp % 4) } else { 1 };
                }
                Some(disp)
            } else {
                None
            };

            let hs = tab.hscroll;
            for col in 0..text_w {
                let inx = hs + col;
                let xx = x + gutter + 1 + col;
                if let Some((ch, syn)) = cells.get(inx) {
                    let mut st = Sty::new(syn_color(*syn), base_bg);
                    if *syn == Syn::Comment {
                        st = st.italic();
                    }
                    if Some(inx) == cursor_disp && self.focus == Focus::Editor {
                        st = Sty::new(bg(), bg_cursor()).bold();
                    }
                    c.put(xx, yy, &ch.to_string(), st);
                } else if Some(inx) == cursor_disp && self.focus == Focus::Editor {
                    c.put(xx, yy, " ", Sty::new(bg(), bg_cursor()));
                }
            }

            // kurzor na konci řádku
            if let Some(cd) = cursor_disp {
                if cd >= hs + text_w && self.focus == Focus::Editor {
                    // nic — horizontální scroll se má posunout v ensure_visible
                }
            }
        }
    }

    fn draw_tree(&self, c: &mut Canvas, x: usize, y: usize, w: usize, h: usize) {
        if h == 0 {
            return;
        }
        let tree = self.tree();
        if tree.rows.is_empty() {
            c.put_fit(x + 2, y + 1, w.saturating_sub(3), "Ctrl-R: parse", on_panel(fg_dim()));
            return;
        }
        let focused = self.focus == Focus::Tree;
        let top = tree.scroll.min(tree.rows.len().saturating_sub(1));
        for row in 0..h {
            let inx = top + row;
            if inx >= tree.rows.len() {
                break;
            }
            let item = &tree.rows[inx];
            let yy = y + row;
            let selected = inx == tree.selected;
            let bg = if selected { bg_sel() } else { bg_panel() };
            let row_fg = if selected { sel_fg() } else { fg() };
            c.fill(x, yy, w, 1, Sty::new(row_fg, bg));
            let indent = item.depth * 2;
            let mut xx = x + 2 + indent.min(w.saturating_sub(6));
            if selected && focused {
                c.put(x, yy, "▍", Sty::new(accent(), bg));
            }
            if item.has_children {
                let glyph = if item.expanded { "▾" } else { "▸" };
                c.put(xx, yy, glyph, Sty::new(fg_muted(), bg));
            } else {
                c.put(xx, yy, " ", Sty::new(fg_dim(), bg));
            }
            xx += 2;
            let (glyph, color) = match item.icon {
                Icon::Root => ("◈", accent()),
                Icon::Class => ("•", fg_dim()),
                Icon::Func => (look().icon_func, accent()),
                Icon::Dot => ("·", fg_dim()),
            };
            c.put(xx, yy, glyph, Sty::new(color, bg));
            xx += 2;
            let label_st = if selected {
                Sty::new(row_fg, bg).bold()
            } else {
                Sty::new(row_fg, bg)
            };
            let avail = w.saturating_sub(xx - x + 1);
            c.put_fit(xx, yy, avail, &item.label, label_st);
        }
    }

    fn draw_props(&self, c: &mut Canvas, x: usize, y: usize, w: usize, h: usize) {
        if h == 0 || w < 8 {
            return;
        }
        if self.prop_rows.is_empty() {
            c.put_fit(x + 2, y, w.saturating_sub(3), "no node selected",
                      on_panel(fg_dim()));
            return;
        }
        let key_w = (w * 45 / 100).max(10).min(w.saturating_sub(5));
        let top = self.prop_scroll.min(self.prop_rows.len().saturating_sub(1));
        for row in 0..h {
            let inx = top + row;
            if inx >= self.prop_rows.len() {
                break;
            }
            let (key, value) = &self.prop_rows[inx];
            let yy = y + row;
            c.fill(x, yy, w, 1, on_panel(bg_panel()));
            c.put_fit(x + 1, yy, key_w, key, on_panel(fg_muted()));
            let vst = value_style(value);
            c.put_fit(x + 2 + key_w, yy, w.saturating_sub(key_w + 3), value, vst);
        }
    }

    fn draw_palette(&self, c: &mut Canvas, w: usize, h: usize, p: &Palette) {
        let items = filter_cmds(&p.input);
        let bw = (w.saturating_sub(8)).min(74).max(30).min(w.saturating_sub(2));
        let bh = (items.len().min(10) + 5).min(h.saturating_sub(2));
        let bx = (w - bw) / 2;
        let by = (h - bh) / 2;
        let box_st = Sty::new(fg_muted(), bg_top());
        c.round_box(bx, by, bw, bh, box_st);
        c.fill(bx + 1, by + 1, bw - 2, bh - 2, Sty::new(fg(), bg_top()));
        c.put(bx + 2, by, " Command Palette ", Sty::new(accent(), bg_top()).bold());
        c.put(bx + 2, by + 1, ">", Sty::new(accent(), bg_top()).bold());
        c.put_fit(bx + 4, by + 1, bw - 6, &p.input, Sty::new(fg(), bg_top()));
        let cur_x = bx + 4 + p.input.chars().count();
        if cur_x < bx + bw - 1 {
            c.put(cur_x, by + 1, " ", Sty::new(bg(), bg_cursor()));
        }
        c.hline(bx + 1, by + 2, bw - 2, Sty::new(border(), bg_top()));

        let selected = p.selected.min(items.len().saturating_sub(1));
        for (inx, cmd) in items.iter().take(10).enumerate() {
            let yy = by + 3 + inx;
            if yy >= by + bh - 2 {
                break;
            }
            let sel = inx == selected;
            let bg = if sel { bg_sel() } else { bg_top() };
            c.fill(bx + 1, yy, bw - 2, 1, Sty::new(fg(), bg));
            if sel {
                c.put(bx + 1, yy, "▍", Sty::new(accent(), bg));
            }
            c.put_fit(bx + 3, yy, bw - 14, cmd_name(*cmd),
                      Sty::new(if sel { fg() } else { fg_muted() }, bg));
            let key = cmd_key(*cmd);
            if !key.is_empty() {
                c.put(bx + bw - 3 - key.len(), yy, key, Sty::new(fg_dim(), bg));
            }
        }
        let foot = "↑↓ select · Enter run · Esc close";
        c.put_fit(bx + 2, by + bh - 2, bw - 4, foot, Sty::new(fg_dim(), bg_top()));
    }

    fn draw_prompt(&self, c: &mut Canvas, w: usize, h: usize, p: &Prompt) {
        let bw = (w.saturating_sub(8)).min(72).max(30).min(w.saturating_sub(2));
        let bh = 5.min(h.saturating_sub(2));
        let bx = (w - bw) / 2;
        let by = (h - bh) / 2;
        c.round_box(bx, by, bw, bh, Sty::new(fg_muted(), bg_top()));
        c.fill(bx + 1, by + 1, bw - 2, bh - 2, Sty::new(fg(), bg_top()));
        c.put_fit(bx + 2, by + 1, bw - 4, &p.label, Sty::new(accent(), bg_top()).bold());
        c.put(bx + 2, by + 2, ">", Sty::new(accent(), bg_top()).bold());
        c.put_fit(bx + 4, by + 2, bw - 6, &p.input, Sty::new(fg(), bg_top()));
        let cur_x = bx + 4 + p.input.chars().count();
        if cur_x < bx + bw - 1 {
            c.put(cur_x, by + 2, " ", Sty::new(bg(), bg_cursor()));
        }
        c.put_fit(bx + 2, by + 3, bw - 4, "Enter confirm · Esc cancel",
                  Sty::new(fg_dim(), bg_top()));
    }

    fn draw_help(&self, c: &mut Canvas, w: usize, h: usize) {
        let bw = (w.saturating_sub(8)).min(76).max(40).min(w.saturating_sub(2));
        let bh = 22.min(h.saturating_sub(2));
        let bx = (w - bw) / 2;
        let by = (h - bh) / 2;
        c.round_box(bx, by, bw, bh, Sty::new(fg_muted(), bg_top()));
        c.fill(bx + 1, by + 1, bw - 2, bh - 2, Sty::new(fg(), bg_top()));
        c.put(bx + 2, by, " rust-view — help ", Sty::new(accent(), bg_top()).bold());
        let lines : &[(&str, &str)] = &[
            ("^P", "command palette"),
            ("^O", "open file"),
            ("^R / F5", "parse C-- (AST + Parser output)"),
            ("^S", "save current file"),
            ("^T / Alt-1..9", "next tab / select tab"),
            ("^W", "close tab"),
            ("^Q / ^C", "quit"),
            ("F1 / ?", "this help"),
            ("Tab / Shift-Tab", "focus editor / tree / properties"),
            ("↑ ↓ ← →", "move cursor or tree selection"),
            ("Enter", "tree: jump to source line"),
            ("Space", "tree: expand/collapse"),
            ("^A / ^C", "AST / Classes (anywhere)"),
            ("mouse", "click tree, headers, tabs, status bar"),
            ("PgUp / PgDn", "page editor or properties"),
            ("Home / End", "line start / end"),
        ];
        let mut yy = by + 2;
        for (key, text) in lines {
            if yy >= by + bh - 2 {
                break;
            }
            c.put_fit(bx + 3, yy, 18, key, Sty::new(accent(), bg_top()).bold());
            c.put_fit(bx + 21, yy, bw.saturating_sub(23), text, Sty::new(fg_muted(), bg_top()));
            yy += 1;
        }
        c.put_fit(bx + 2, by + bh - 2, bw - 4, "Esc / Enter close",
                  Sty::new(fg_dim(), bg_top()));
    }
}

fn layout(w: usize, h: usize, show_props: bool) -> (usize, usize, usize, usize) {
    let body_h = h.saturating_sub(4);   // top/tabs/header/status
    let mut left_w = if w >= 100 {
        (w * 3 / 10).max(28).min(44)
    } else {
        (w / 4).max(20).min(26)
    };
    let mut right_w = if show_props && w >= 96 {
        (w / 4).max(22).min(36)
    } else {
        0
    };
    let mut sep = 1 + if right_w > 0 { 1 } else { 0 };
    if w.saturating_sub(left_w + right_w + sep) < 20 {
        right_w = 0;
        sep = 1;
    }
    if w.saturating_sub(left_w + right_w + sep) < 20 {
        left_w = 18.min(w / 3);
    }
    let center_w = w.saturating_sub(left_w + right_w + sep);
    (left_w, right_w, center_w, body_h)
}

fn syn_color(s : Syn) -> Rgb {
    match s {
        Syn::Text => fg(),
        Syn::Comment => fg_dim(),
        Syn::Keyword => purple(),
        Syn::Type => yellow(),
        Syn::Str => green(),
        Syn::Num => orange(),
        Syn::Preproc => cyan(),
        Syn::Func => accent(),
        Syn::Op => cyan(),
        Syn::Punct => fg_muted(),
    }
}

fn value_style(value: &str) -> Sty {
    let color = if value == "null" {
        fg_dim()
    } else if value == "true" || value == "false" {
        purple()
    } else if value.chars().all(|c| c.is_ascii_digit() || c == '-') && !value.is_empty() {
        orange()
    } else {
        fg()
    };
    on_panel(color)
}

// ---------------------------------------------------------------------------
// parser + produkt

static PANIC_MSG : Mutex<Option<String>> = Mutex::new(None);

fn install_panic_hook() {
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

fn prepare_for_parse(text: &str) -> String {
    // #include/#define řádky nahraď prázdnými (parser nemá preprocesor),
    // ale zachovej čísla řádků pro skoky z AST
    text.split('\n')
        .map(|line| if line.trim_start().starts_with('#') { "" } else { line })
        .collect::<Vec<_>>()
        .join("\n")
}

fn parse_source(text: &str) -> Result<CmmBasic, String> {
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

fn run_product(root: &str, text: &str) -> String {
    let tmp = std::env::temp_dir().join(format!("rust-view-{}.cc", std::process::id()));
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

// ---------------------------------------------------------------------------
// main

fn project_root() -> String {
    if let Ok(exe) = fs::read_link("/proc/self/exe") {
        // <root>/lang/_build/rust-view/rust-view.bin
        let mut dir = exe;
        for _ in 0..4 {
            if let Some(parent) = dir.parent() {
                dir = parent.to_path_buf();
            }
        }
        return dir.to_string_lossy().to_string();
    }
    ".".to_string()
}

fn main() {
    use std::io::IsTerminal;
    if !std::io::stdin().is_terminal() {
        eprintln!("rust-view: needs an interactive terminal");
        std::process::exit(1);
    }

    install_panic_hook();
    let root = project_root();
    let mut app = App::new(root.clone());

    let mut parse_now = false;
    let mut no_default = false;
    let mut opened = false;
    for arg in std::env::args().skip(1) {
        match arg.as_str() {
            "--parse" => parse_now = true,
            "--no-default" => no_default = true,
            // TVision vzhled (výchozí je One Dark / Zed)
            "--tv" => set_look(LOOK_TV),
            _ => {
                app.open_path(&arg);
                opened = true;
            }
        }
    }

    if !opened && !no_default {
        app.open_path("tests/parsers/cmm_demo.cc");
    }
    if app.tabs.is_empty() {
        app.new_scratch();
    }

    let term = RawTerm::new();

    if parse_now {
        app.do_parse();
    }

    loop {
        let (w, h) = term_size();
        app.draw(w, h);
        if app.quit {
            break;
        }
        let key = read_key();
        match key {
            Key::Mouse { btn, x, y, release } => app.handle_mouse(btn, x, y, release),
            _ => app.handle_key(key),
        }
    }

    drop(term);
}
