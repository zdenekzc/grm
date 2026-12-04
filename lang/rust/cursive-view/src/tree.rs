// tree.rs — TreeView: levý panel se stromem Classes / AST.
//
// Řádky čte přímo ze Shared (Tree.rows, stavěné v model.rs po parse).
// Klávesy: ↑/↓ výběr (aktualizuje Properties), ← sbalí / na rodiče,
// → rozbalí, mezerník přepne rozbalení, Enter skočí na src_line uzlu,
// 1/2 přepnou panel Classes / AST (jako v rust-view).

#![allow(warnings)]

use cursive::direction::Direction;
use cursive::event::{Event, EventResult, Key};
use cursive::vec::Vec2;
use cursive::view::{CannotFocus, View};
use cursive::{Printer, Rect};

use crate::model::{Focus, Icon, LeftTab, SharedRef, TreeKind};
use crate::theme::{on, on_panel, BG_PANEL, FG, FG_DIM, FG_MUTED};

pub struct TreeView {
    shared: SharedRef,
}

impl TreeView {
    pub fn new(shared: SharedRef) -> TreeView {
        TreeView { shared }
    }
}

impl View for TreeView {
    fn draw(&self, printer: &Printer) {
        let w = printer.size.x;
        let h = printer.size.y;
        if w == 0 || h == 0 {
            return;
        }
        // pozadí panelu
        printer.with_color(on_panel(FG), |p| {
            for y in 0..h {
                p.print_hline((0, y), w, " ");
            }
        });

        let shared = self.shared.borrow();
        let tree = match shared.left {
            LeftTab::Ast => &shared.ast,
            LeftTab::Classes => &shared.classes,
        };

        // titulek panelu
        let title = match shared.left {
            LeftTab::Ast => "AST",
            LeftTab::Classes => "Classes",
        };
        printer.with_color(on_panel(crate::theme::ACCENT), |p| {
            p.print((1, 0), title);
        });

        let vis = h.saturating_sub(1);
        if vis == 0 {
            return;
        }
        let rows = &tree.rows;
        if rows.is_empty() {
            printer.with_color(on_panel(FG_DIM), |p| {
                p.print((1, 1), "no parse — Ctrl-R");
            });
            return;
        }
        // jednoduché okno kolem výběru
        let sel = tree.selected.min(rows.len() - 1);
        let first = sel.saturating_sub(vis / 2);

        for (row, inx) in (first..rows.len()).take(vis).enumerate() {
            let r = &rows[inx];
            let y = row + 1;
            let selected = inx == sel;

            if selected {
                printer.with_color(
                    cursive::theme::ColorStyle::new(crate::theme::WHITE, crate::theme::BG_SEL),
                    |p| {
                        p.print_hline((0, y), w, " ");
                    },
                );
            }

            let mut x = 1usize;
            // odsazení
            for _ in 0..r.depth {
                if x + 2 >= w {
                    break;
                }
                printer.with_color(on_panel(FG_MUTED), |p| {
                    p.print((x, y), "  ");
                });
                x += 2;
            }
            // značka rozbalení
            let mark = if !r.has_children { " " }
                       else if r.expanded { "▾" } else { "▸" };
            printer.with_color(on_panel(FG_MUTED), |p| {
                p.print((x, y), mark);
            });
            x += 1;
            // ikona
            let (icon, icon_style) = match r.icon {
                Icon::Root => ("◆", on_panel(crate::theme::ACCENT)),
                Icon::Class => ("C", on_panel(crate::theme::YELLOW)),
                Icon::Func => ("ƒ", on_panel(crate::theme::ACCENT)),
                Icon::Dot => ("•", on_panel(FG_MUTED)),
            };
            printer.with_color(icon_style, |p| {
                p.print((x, y), icon);
            });
            x += 1;
            // text
            let label_style = if selected {
                cursive::theme::ColorStyle::new(crate::theme::WHITE, crate::theme::BG_SEL)
            } else {
                on_panel(FG)
            };
            let avail = w.saturating_sub(x + 1);
            let text = if r.label.chars().count() > avail {
                let mut s : String = r.label.chars().take(avail.saturating_sub(1)).collect();
                s.push('…');
                s
            } else {
                r.label.clone()
            };
            printer.with_color(label_style, |p| {
                p.print((x, y), &text);
            });
            // číslo řádku vpravo
            if r.line > 0 {
                let line_txt = format!("{}", r.line);
                let lx = w.saturating_sub(line_txt.chars().count() + 1);
                printer.with_color(on_panel(FG_MUTED), |p| {
                    p.print((lx, y), &line_txt);
                });
            }
        }
    }

    fn on_event(&mut self, event: Event) -> EventResult {
        let mut shared = self.shared.borrow_mut();
        if shared.rows_empty() {
            return EventResult::Ignored;
        }
        let n = shared.rows_len();
        let mut refresh_props = false;

        match event {
            Event::Key(Key::Up) => {
                shared.tree_up();
                refresh_props = true;
            }
            Event::Key(Key::Down) => {
                shared.tree_down();
                refresh_props = true;
            }
            Event::Key(Key::PageUp) => {
                shared.tree_page_up(10);
                refresh_props = true;
            }
            Event::Key(Key::PageDown) => {
                shared.tree_page_down(10);
                refresh_props = true;
            }
            Event::Key(Key::Home) => {
                shared.tree_home();
                refresh_props = true;
            }
            Event::Key(Key::End) => {
                shared.tree_end();
                refresh_props = true;
            }
            Event::Key(Key::Right) => {
                shared.tree_expand();
            }
            Event::Key(Key::Left) => {
                shared.tree_collapse_or_parent();
                refresh_props = true;
            }
            Event::Char(' ') => {
                shared.tree_toggle();
            }
            Event::Key(Key::Enter) => {
                shared.tree_jump();
            }
            Event::Char('1') => {
                shared.left = LeftTab::Classes;
                shared.update_props(TreeKind::Classes);
            }
            Event::Char('2') => {
                shared.left = LeftTab::Ast;
                shared.update_props(TreeKind::Ast);
            }
            Event::Key(Key::Tab) => {
                drop(shared);
                return EventResult::Consumed(Some(cursive::event::Callback::from_fn(
                    |siv| { let _ = siv.focus_name("props"); },
                )));
            }
            _ => return EventResult::Ignored,
        }
        if refresh_props {
            let kind = shared.current_tree_kind();
            shared.update_props(kind);
        }
        EventResult::Consumed(None)
    }

    fn required_size(&mut self, _constraint: Vec2) -> Vec2 {
        Vec2::new(24, 10)
    }

    fn take_focus(&mut self, _direction: Direction) -> Result<EventResult, CannotFocus> {
        self.shared.borrow_mut().focus = Focus::Tree;
        Ok(EventResult::Consumed(None))
    }

    fn important_area(&self, _size: Vec2) -> Rect {
        Rect::from_size((0, 0), (1, 1))
    }
}
