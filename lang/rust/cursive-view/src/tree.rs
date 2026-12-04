// tree.rs — TreeView: TV okno vlevo se stromem Classes / AST.
//
// Řádky čte přímo ze Shared (Tree.rows, stavěné v model.rs po parse).
// Okno má dvojitý rám a titulek podle aktivního panelu (aktivní okno
// světlejší rám, žlutý titulek — jako v Turbo Vision). Klávesy: ↑/↓
// výběr (aktualizuje Properties), ← sbalí / na rodiče, → rozbalí,
// mezerník přepne rozbalení, Enter skočí na src_line uzlu, 1/2 přepnou
// panel Classes / AST (jako v rust-view).

#![allow(warnings)]

use cursive::direction::Direction;
use std::sync::atomic::{AtomicUsize, Ordering};

use cursive::event::{Event, EventResult, Key, MouseButton, MouseEvent};
use cursive::vec::Vec2;
use cursive::view::{CannotFocus, View};
use cursive::{Printer, Rect};

use crate::model::{Focus, Icon, LeftTab, SharedRef, TreeKind};
use crate::theme::{frame_style, look, on_panel, sel_style, title_style};

pub struct TreeView {
    shared: SharedRef,
    /// první řádek okna z posledního vykreslení (pro klik myší)
    first: AtomicUsize,
}

impl TreeView {
    pub fn new(shared: SharedRef) -> TreeView {
        TreeView { shared, first: AtomicUsize::new(0) }
    }
}

impl View for TreeView {
    fn draw(&self, printer: &Printer) {
        let w = printer.size.x;
        let h = printer.size.y;
        if w < 6 || h < 3 {
            return;
        }
        let iw = w - 2;         // šířka obsahu
        let ih = h - 2;         // výška obsahu
        if iw == 0 || ih == 0 {
            return;
        }
        let focused = self.shared.borrow().focus == Focus::Tree;

        // pozadí okna
        printer.with_color(on_panel(look().fg), |p| {
            for y in 0..h {
                p.print_hline((0, y), w, " ");
            }
        });
        // dvojitý rám (Turbo Vision)
        printer.with_color(frame_style(focused), |p| {
            p.print((0, 0), "╔");
            p.print_hline((1, 0), w - 2, "═");
            p.print((w - 1, 0), "╗");
            for y in 1..h - 1 {
                p.print((0, y), "║");
                p.print((w - 1, y), "║");
            }
            p.print((0, h - 1), "╚");
            p.print_hline((1, h - 1), w - 2, "═");
            p.print((w - 1, h - 1), "╝");
        });

        let shared = self.shared.borrow();
        let tree = match shared.left {
            LeftTab::Ast => &shared.ast,
            LeftTab::Classes => &shared.classes,
        };

        // hlavičky AST / Classes v horní liště — klikatelné jako záložky
        {
            let (ast_style, cls_style) = match shared.left {
                LeftTab::Ast => (title_style(focused), on_panel(look().fg_dim)),
                LeftTab::Classes => (on_panel(look().fg_dim), title_style(focused)),
            };
            printer.with_color(ast_style, |p| {
                p.print((2, 0), " AST ");
            });
            printer.with_color(frame_style(focused), |p| {
                p.print((7, 0), "│");
            });
            printer.with_color(cls_style, |p| {
                p.print((8, 0), " Classes ");
            });
        }

        let rows = &tree.rows;
        if rows.is_empty() {
            printer.with_color(on_panel(look().fg_dim), |p| {
                p.print((2, 1), "no parse — Ctrl-R");
            });
            return;
        }
        // jednoduché okno kolem výběru
        let sel = tree.selected.min(rows.len() - 1);
        let first = sel.saturating_sub(ih / 2);
        self.first.store(first, Ordering::Relaxed);

        for (row, inx) in (first..rows.len()).take(ih).enumerate() {
            let r = &rows[inx];
            let y = row + 1;
            let selected = inx == sel;

            if selected {
                printer.with_color(sel_style(), |p| {
                    p.print_hline((1, y), iw, " ");
                });
            }

            let mut x = 2usize;
            // odsazení
            for _ in 0..r.depth {
                if x + 2 >= w - 1 {
                    break;
                }
                printer.with_color(on_panel(look().fg_dim), |p| {
                    p.print((x, y), "  ");
                });
                x += 2;
            }
            // značka rozbalení
            let mark = if !r.has_children { " " }
                       else if r.expanded { "▼" } else { "►" };
            printer.with_color(on_panel(look().fg_dim), |p| {
                p.print((x, y), mark);
            });
            x += 1;
            // ikona
            let (icon, icon_style) = match r.icon {
                Icon::Root => ("◆", on_panel(look().accent)),
                Icon::Class => ("•", on_panel(look().fg_dim)),
                Icon::Func => (look().icon_func, on_panel(look().accent)),
                Icon::Dot => ("•", on_panel(look().fg_dim)),
            };
            printer.with_color(icon_style, |p| {
                p.print((x, y), icon);
            });
            x += 1;
            // text
            let label_style = if selected { sel_style() }
                              else { on_panel(look().fg) };
            let avail = w.saturating_sub(1).saturating_sub(x + 1);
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
                let lx = w.saturating_sub(line_txt.chars().count() + 2);
                printer.with_color(on_panel(look().fg_dim), |p| {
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
            Event::Mouse {
                event: MouseEvent::Press(MouseButton::Left),
                position,
                offset,
            } => {
                // klik: řádek 0 = hlavičky AST / Classes (přepnou panel),
                // ostatní řádky vyberou položku (=> Properties)
                let x = position.x.saturating_sub(offset.x);
                let y = position.y.saturating_sub(offset.y);
                if y == 0 {
                    if (2..7).contains(&x) {
                        shared.set_left(TreeKind::Ast);
                    } else if (8..17).contains(&x) {
                        shared.set_left(TreeKind::Classes);
                    }
                } else {
                    let inx = self.first.load(Ordering::Relaxed) + y - 1;
                    if inx < n {
                        shared.tree_select(inx);
                        refresh_props = true;
                    }
                }
            }
            Event::Mouse {
                event: MouseEvent::WheelUp,
                ..
            } => {
                shared.tree_page_up(3);
                refresh_props = true;
            }
            Event::Mouse {
                event: MouseEvent::WheelDown,
                ..
            } => {
                shared.tree_page_down(3);
                refresh_props = true;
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
        Rect::from_size((1, 1), (1, 1))
    }
}
