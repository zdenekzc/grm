// main.rs — cursive-view: TUI IDE nad generovaným Rust parserem (cmm.g),
// postavené na knihovně cursive (crossterm backend). Obdoba textového
// rust-view (lang/rust/view): panely Classes / AST (vlevo), editor nebo
// Parser output (uprostřed), Properties (vpravo), stavový řádek dole.
//
// Ovládání: Ctrl-P paleta, Ctrl-O otevřít, Ctrl-R parsovat, Ctrl-S uložit,
// Ctrl-T další záložka, Ctrl-W zavřít, F1 nápověda, Ctrl-Q konec,
// Tab přepíná fokus, 1/2 ve stromu Classes / AST.

#![allow(warnings)]

mod cmm_parser;
mod editor;
mod lexer;
mod model;
mod props;
mod theme;
mod tree;
mod view_introspect;

use cursive::event::{Event, Key};
use cursive::menu;
use cursive::traits::{Nameable, Resizable, Scrollable};
use cursive::views::{
    Dialog, DummyView, EditView, HideableView, LinearLayout, ResizedView, SelectView,
};
use cursive::{Cursive, CursiveExt};

use model::{LeftTab, Shared, SharedRef};
use theme::{build_theme, look, LOOK_TVISION};

// ---------------------------------------------------------------------------
// příkazy palety

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Cmd {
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

pub fn cmd_key(c : Cmd) -> &'static str {
    match c {
        Cmd::Palette => "Ctrl-P",
        Cmd::Open => "Ctrl-O",
        Cmd::Parse => "Ctrl-R",
        Cmd::Save => "Ctrl-S",
        Cmd::ShowAst => "Ctrl-A",
        Cmd::ShowClasses => "Ctrl-C",
        Cmd::ToggleProps => "Ctrl-P",
        Cmd::NextTab => "Ctrl-T",
        Cmd::CloseTab => "Ctrl-W",
        Cmd::GotoLine => "Ctrl-P",
        Cmd::Help => "F1",
        Cmd::Quit => "Ctrl-Q",
    }
}

// ---------------------------------------------------------------------------
// akce nad sdíleným stavem

fn do_parse(siv: &mut Cursive, shared: &SharedRef) {
    shared.borrow_mut().do_parse();
}

fn save_current(siv: &mut Cursive, shared: &SharedRef) {
    shared.borrow_mut().save_current();
}

fn next_tab(_siv: &mut Cursive, shared: &SharedRef) {
    shared.borrow_mut().next_tab();
}

fn close_tab(_siv: &mut Cursive, shared: &SharedRef) {
    shared.borrow_mut().close_tab();
}

fn show_left(siv: &mut Cursive, shared: &SharedRef, kind: LeftTab) {
    {
        let mut s = shared.borrow_mut();
        s.left = kind;
        s.update_props(if kind == LeftTab::Ast { model::TreeKind::Ast }
                       else { model::TreeKind::Classes });
    }
    let _ = siv.focus_name("tree");
}

fn toggle_props(siv: &mut Cursive, shared: &SharedRef) {
    let show = {
        let mut s = shared.borrow_mut();
        s.show_props = !s.show_props;
        s.show_props
    };
    // panel Properties schovej/ukaž (HideableView zmizí z layoutu)
    let _ = siv.call_on_name("props_wrap", move |v: &mut HideableView<ResizedView<props::PropsView>>| {
        if show {
            v.unhide();
        } else {
            v.hide();
        }
    });
    let _ = siv.focus_name("tabs");
}

// ---------------------------------------------------------------------------
// dialogy

fn open_dialog(siv: &mut Cursive, shared: &SharedRef) {
    let shared2 = shared.clone();
    let edit = EditView::new()
        .content("tests/parsers/")
        .on_submit(move |siv, text| {
            shared2.borrow_mut().open_path(text);
            siv.pop_layer();
        });
    siv.add_layer(Dialog::around(edit.fixed_width(50))
        .title("Open file (relative to project root)"));
}

fn goto_dialog(siv: &mut Cursive, shared: &SharedRef) {
    let shared2 = shared.clone();
    let edit = EditView::new()
        .on_submit(move |siv, text| {
            let line = text.trim().parse::<i32>().unwrap_or(0);
            shared2.borrow_mut().jump_to_line(line);
            siv.pop_layer();
        });
    siv.add_layer(Dialog::around(edit.fixed_width(20)).title("Go to line"));
}

fn help_dialog(siv: &mut Cursive) {
    let mut text = String::new();
    text.push_str("cursive-view — TUI IDE over the generated C-- parser\n\n");
    for c in CMDS.iter() {
        text.push_str(&format!("  {:<12} {}\n", cmd_key(*c), cmd_name(*c)));
    }
    text.push_str("\n  Tab          focus editor → tree → properties\n");
    text.push_str("  arrows, PgUp/PgDn  cursor / selection\n");
    text.push_str("  Enter (tree) jump to src_line of the node\n");
    text.push_str("  Space (tree) expand / collapse\n");
    text.push_str("  F10          open the menubar (File View Run Help)\n");
    text.push_str("\n  Mouse: tree items, AST/Classes headers, tab titles and\n");
    text.push_str("  the status bar hints are clickable; wheel scrolls the tree.\n");
    text.push_str("  arrows, PgUp/PgDn  cursor / selection\n");
    text.push_str("  Enter (tree) jump to src_line of the node\n");
    text.push_str("  Space (tree) expand / collapse\n");
    siv.add_layer(Dialog::info(text).title("Help"));
}

fn palette_dialog(siv: &mut Cursive, shared: &SharedRef) {
    let mut select : SelectView<Cmd> = SelectView::new();
    for c in CMDS.iter() {
        select.add_item(format!("{:<12} {}", cmd_key(*c), cmd_name(*c)), *c);
    }
    let shared2 = shared.clone();
    select.set_on_submit(move |siv, cmd| {
        siv.pop_layer();
        run_cmd(siv, &shared2, *cmd);
    });
    siv.add_layer(Dialog::around(select.scrollable().fixed_size((42, 8)))
        .title("Command palette"));
}

pub fn run_cmd(siv: &mut Cursive, shared: &SharedRef, cmd: Cmd) {
    match cmd {
        Cmd::Palette => palette_dialog(siv, shared),
        Cmd::Open => open_dialog(siv, shared),
        Cmd::Parse => do_parse(siv, shared),
        Cmd::Save => save_current(siv, shared),
        Cmd::ShowAst => show_left(siv, shared, LeftTab::Ast),
        Cmd::ShowClasses => show_left(siv, shared, LeftTab::Classes),
        Cmd::ToggleProps => toggle_props(siv, shared),
        Cmd::NextTab => next_tab(siv, shared),
        Cmd::CloseTab => close_tab(siv, shared),
        Cmd::GotoLine => goto_dialog(siv, shared),
        Cmd::Help => help_dialog(siv),
        Cmd::Quit => siv.quit(),
    }
}

// ---------------------------------------------------------------------------
// layout + main

fn main() {
    use std::io::IsTerminal;
    if !std::io::stdin().is_terminal() {
        eprintln!("cursive-view: needs an interactive terminal");
        std::process::exit(1);
    }

    model::install_panic_hook();
    let root = model::project_root();
    let shared = SharedRef::new(Shared::new(root.clone()));

    let mut parse_now = false;
    let mut no_default = false;
    let mut opened = false;
    for arg in std::env::args().skip(1) {
        match arg.as_str() {
            "--parse" => parse_now = true,
            "--no-default" => no_default = true,
            // TVision vzhled (výchozí je One Dark / Zed)
            "--tv" => theme::set_look(LOOK_TVISION),
            _ => {
                shared.borrow_mut().open_path(&arg);
                opened = true;
            }
        }
    }
    if !opened && !no_default {
        shared.borrow_mut().open_path("tests/parsers/cmm_demo.cc");
    }
    if shared.borrow().tabs.is_empty() {
        shared.borrow_mut().new_scratch();
    }
    if parse_now {
        shared.borrow_mut().do_parse();
    }

    let mut siv = Cursive::new();
    siv.set_theme(build_theme());
    siv.set_user_data(shared.clone());

    // panely
    let tree_view = tree::TreeView::new(shared.clone()).with_name("tree");
    let tabs_view = editor::TabsView::new(shared.clone()).with_name("tabs");
    let props_view = props::PropsView::new(shared.clone()).with_name("props");
    let status_view = props::StatusView::new(shared.clone());

    let mut columns = LinearLayout::horizontal();
    columns.add_child(tree_view.fixed_width(34));
    // mezery mezi okny: prosvítá desktop (bg_desktop)
    columns.add_child(DummyView.fixed_width(1));
    columns.add_child(tabs_view);
    columns.add_child(DummyView.fixed_width(1));
    columns.add_child(
        HideableView::new(props_view.fixed_width(40)).with_name("props_wrap"),
    );

    let root_layout = LinearLayout::vertical()
        .child(columns)
        .child(status_view);

    siv.add_fullscreen_layer(root_layout);
    let _ = siv.focus_name("tabs");

    shared.borrow_mut().info("ready".to_string());

    // TV menubar nahoře (File / View / Run / Help)
    {
        let s1 = shared.clone();
        let s2 = shared.clone();
        siv.menubar()
            .add_subtree("File", menu::Tree::new()
                .leaf("Open…        Ctrl-O", move |siv| open_dialog(siv, &s1))
                .leaf("Save         Ctrl-S", move |siv| save_current(siv, &s2))
                .delimiter()
                .leaf("Quit         Ctrl-Q", |siv| siv.quit()));
        let s3 = shared.clone();
        let s4 = shared.clone();
        let s5 = shared.clone();
        let s6 = shared.clone();
        let s10 = shared.clone();
        siv.menubar()
            .add_subtree("View", menu::Tree::new()
                .leaf("AST     Ctrl-A", move |siv| show_left(siv, &s3, LeftTab::Ast))
                .leaf("Classes Ctrl-C", move |siv| show_left(siv, &s4, LeftTab::Classes))
                .delimiter()
                .leaf("Toggle Properties", move |siv| toggle_props(siv, &s5))
                .leaf("Next Tab     Ctrl-T", move |siv| next_tab(siv, &s6))
                .leaf("Close Tab    Ctrl-W", move |siv| close_tab(siv, &s10)));
        let s7 = shared.clone();
        siv.menubar()
            .add_subtree("Run", menu::Tree::new()
                .leaf("Parse C--    Ctrl-R", move |siv| do_parse(siv, &s7)));
        let s8 = shared.clone();
        let s9 = shared.clone();
        siv.menubar()
            .add_subtree("Help", menu::Tree::new()
                .leaf("Help         F1", move |siv| help_dialog(siv))
                .leaf("Command palette Ctrl-P", move |siv| palette_dialog(siv, &s9)));
    }
    siv.set_autohide_menu(false);

    // klávesy
    // F10 otevře menubar (jako v Turbo Vision)
    siv.add_global_callback(Event::Key(Key::F10), |siv| siv.select_menubar());
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('p'), move |siv| palette_dialog(siv, &s));
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('o'), move |siv| open_dialog(siv, &s));
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('r'), move |siv| do_parse(siv, &s));
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('s'), move |siv| save_current(siv, &s));
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('t'), move |siv| next_tab(siv, &s));
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('w'), move |siv| close_tab(siv, &s));
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('q'), move |siv| siv.quit());
    let s = shared.clone();
    siv.add_global_callback(Event::Key(Key::F1), move |siv| help_dialog(siv));

    // Ctrl-A / Ctrl-C: AST / Classes v levém panelu (nezáleží na fokusu)
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('a'), move |siv| {
        show_left(siv, &s, LeftTab::Ast)
    });
    let s = shared.clone();
    siv.add_global_callback(Event::CtrlChar('c'), move |siv| {
        show_left(siv, &s, LeftTab::Classes)
    });

    // Tab přepíná fokus uvnitř views (editor → tree → props → editor)

    siv.run_crossterm().unwrap();
}
