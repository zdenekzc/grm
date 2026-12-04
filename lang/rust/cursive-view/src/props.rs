// props.rs — Properties (TV okno vpravo) a stavový řádek (dole).
//
// Properties čtou Shared.prop_title / prop_rows (naplní TreeView při
// pohybu ve stromu); hodnoty se barví podle typu (null / bool / číslo).
// StatusView je TV stavový řádek: šedý pruh s černým textem a červenými
// klávesami, vpravo jméno souboru.

#![allow(warnings)]

use std::sync::atomic::{AtomicUsize, Ordering};
use std::sync::Mutex;

use cursive::direction::Direction;
use cursive::event::{Event, EventResult, Key, MouseButton, MouseEvent};
use cursive::vec::Vec2;
use cursive::view::{CannotFocus, View};
use cursive::{Printer, Rect};

use crate::model::{Focus, SharedRef};
use crate::theme::{frame_style, look, on_panel, title_style, value_style};

pub struct PropsView {
    shared: SharedRef,
    scroll: AtomicUsize,
}

impl PropsView {
    pub fn new(shared: SharedRef) -> PropsView {
        PropsView { shared, scroll: AtomicUsize::new(0) }
    }

    fn get_scroll(&self) -> usize {
        self.scroll.load(Ordering::Relaxed)
    }

    fn set_scroll(&self, v: usize) {
        self.scroll.store(v, Ordering::Relaxed);
    }
}

impl View for PropsView {
    fn draw(&self, printer: &Printer) {
        let w = printer.size.x;
        let h = printer.size.y;
        if w < 6 || h < 3 {
            return;
        }
        let iw = w - 2;
        let ih = h - 2;
        if iw == 0 || ih == 0 {
            return;
        }
        let focused = self.shared.borrow().focus == Focus::Props;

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
        // titulek v horní liště
        printer.with_color(title_style(focused), |p| {
            p.print((2, 0), " Properties ");
        });

        let shared = self.shared.borrow();
        let rows = &shared.prop_rows;
        if rows.is_empty() {
            return;
        }

        // šířka sloupce jmen
        let name_w = rows.iter()
            .map(|(n, _)| n.chars().count())
            .max().unwrap_or(0)
            .min(iw.saturating_sub(6));
        let max_first = rows.len().saturating_sub(ih.min(rows.len()));
        let first = self.get_scroll().min(max_first);

        for (row, inx) in (first..rows.len()).take(ih).enumerate() {
            let (name, value) = &rows[inx];
            let y = row + 1;
            let name_txt : String = name.chars().take(name_w).collect();
            printer.with_color(on_panel(look().accent), |p| {
                p.print((2, y), &name_txt);
            });
            let vx = (name_w + 4).min(w.saturating_sub(3));
            let vavail = w.saturating_sub(1).saturating_sub(vx + 1);
            let value_txt : String = value.chars().take(vavail).collect();
            printer.with_color(value_style(value), |p| {
                p.print((vx, y), &value_txt);
            });
        }
    }

    fn on_event(&mut self, event: Event) -> EventResult {
        let count = self.shared.borrow().prop_rows.len();
        if count == 0 {
            return EventResult::Ignored;
        }
        let page = 15;
        match event {
            Event::Key(Key::Up) => {
                self.set_scroll(self.get_scroll().saturating_sub(1));
                EventResult::Consumed(None)
            }
            Event::Key(Key::Down) => {
                self.set_scroll((self.get_scroll() + 1).min(count.saturating_sub(1)));
                EventResult::Consumed(None)
            }
            Event::Key(Key::PageUp) => {
                self.set_scroll(self.get_scroll().saturating_sub(page));
                EventResult::Consumed(None)
            }
            Event::Key(Key::PageDown) => {
                self.set_scroll((self.get_scroll() + page).min(count.saturating_sub(1)));
                EventResult::Consumed(None)
            }
            Event::Key(Key::Home) => {
                self.set_scroll(0);
                EventResult::Consumed(None)
            }
            Event::Key(Key::End) => {
                self.set_scroll(count.saturating_sub(1));
                EventResult::Consumed(None)
            }
            Event::Key(Key::Tab) => {
                EventResult::Consumed(Some(cursive::event::Callback::from_fn(
                    |siv| { let _ = siv.focus_name("tabs"); },
                )))
            }
            _ => EventResult::Ignored,
        }
    }

    fn required_size(&mut self, _constraint: Vec2) -> Vec2 {
        Vec2::new(28, 10)
    }

    fn take_focus(&mut self, _direction: Direction) -> Result<EventResult, CannotFocus> {
        self.shared.borrow_mut().focus = Focus::Props;
        Ok(EventResult::Consumed(None))
    }

    fn important_area(&self, _size: Vec2) -> Rect {
        Rect::from_size((1, 1), (1, 1))
    }
}

// ---------------------------------------------------------------------------
// StatusView — TV stavový řádek dole: šedý pruh, černý text, červené
// klávesy, vpravo jméno souboru. Hints jsou klikatelné (spustí příkaz).

pub struct StatusView {
    shared: SharedRef,
    /// pozice hints z posledního vykreslení (start_x, délka, příkaz)
    hint_rects: Mutex<Vec<(usize, usize, crate::Cmd)>>,
}

impl StatusView {
    pub fn new(shared: SharedRef) -> StatusView {
        StatusView { shared, hint_rects: Mutex::new(Vec::new()) }
    }
}

/// jedna položka stavového řádku: klávesa + popis + příkaz
struct StatusHint {
    key: &'static str,
    label: &'static str,
    cmd: crate::Cmd,
}

impl View for StatusView {
    fn draw(&self, printer: &Printer) {
        let w = printer.size.x;
        let h = printer.size.y;
        if w == 0 || h == 0 {
            return;
        }
        let l = look();
        // šedý pruh
        printer.with_color(
            cursive::theme::ColorStyle::new(l.status_fg, l.status_bg),
            |p| {
                for y in 0..h {
                    p.print_hline((0, y), w, " ");
                }
            },
        );

        let shared = self.shared.borrow();
        // vlevo hinty, vpravo status zprávu a jméno souboru
        let hints = [
            StatusHint { key: "Ctrl-O", label: "Open", cmd: crate::Cmd::Open },
            StatusHint { key: "Ctrl-R", label: "Parse", cmd: crate::Cmd::Parse },
            StatusHint { key: "Ctrl-S", label: "Save", cmd: crate::Cmd::Save },
            StatusHint { key: "Ctrl-A", label: "AST", cmd: crate::Cmd::ShowAst },
            StatusHint { key: "Ctrl-C", label: "Classes", cmd: crate::Cmd::ShowClasses },
            StatusHint { key: "Ctrl-P", label: "Palette", cmd: crate::Cmd::Palette },
            StatusHint { key: "F1", label: "Help", cmd: crate::Cmd::Help },
            StatusHint { key: "Ctrl-Q", label: "Quit", cmd: crate::Cmd::Quit },
        ];
        let mut x = 1usize;
        {
            let mut rects = self.hint_rects.lock().unwrap();
            rects.clear();
        }
        for hint in hints.iter() {
            let klen = hint.key.chars().count();
            let llen = hint.label.chars().count();
            if x + klen + llen + 4 >= w {
                break;
            }
            let xx = x;
            printer.with_color(
                cursive::theme::ColorStyle::new(l.status_key, l.status_bg),
                |p| {
                    p.print((xx, 0), hint.key);
                },
            );
            let xx = x + klen + 1;
            printer.with_color(
                cursive::theme::ColorStyle::new(l.status_fg, l.status_bg),
                |p| {
                    p.print((xx, 0), hint.label);
                },
            );
            // oddělovač
            let xx = x + klen + 1 + llen + 1;
            printer.with_color(
                cursive::theme::ColorStyle::new(l.status_fg, l.status_bg),
                |p| {
                    p.print((xx, 0), "│");
                },
            );
            // celý hint je klikatelný (spustí příkaz)
            self.hint_rects.lock().unwrap().push((x, klen + llen, hint.cmd));
            x += klen + llen + 4;
        }

        // vpravo: status zpráva (ořezaná) + jméno souboru
        let status = shared.status.clone();
        let tab = shared.current();
        let path_txt = match &tab.path {
            Some(p) => p.display().to_string(),
            None => tab.title.clone(),
        };
        let rx = w.saturating_sub(path_txt.chars().count() + 1);
        if rx > x + 1 {
            printer.with_color(
                cursive::theme::ColorStyle::new(l.status_fg, l.status_bg),
                |p| {
                    p.print((rx, 0), &path_txt);
                },
            );
        }
        if !status.is_empty() && rx > x + 3 {
            // zpráva těsně vlevo od jména souboru, ořezaná na dostupné místo
            let avail = rx.saturating_sub(x + 3);
            let status_txt : String = status.chars().take(avail).collect();
            let sx = rx.saturating_sub(status_txt.chars().count() + 2);
            printer.with_color(
                cursive::theme::ColorStyle::new(l.status_key, l.status_bg),
                |p| {
                    p.print((sx, 0), &status_txt);
                },
            );
        }
    }

    fn on_event(&mut self, event: Event) -> EventResult {
        // klik na hint spustí příkaz (přes callback s přístupem ke Cursive)
        if let Event::Mouse {
            event: MouseEvent::Press(MouseButton::Left),
            position,
            offset,
        } = event
        {
            let x = position.x.saturating_sub(offset.x);
            let hit = self.hint_rects.lock().unwrap().iter().find_map(
                |(sx, len, cmd)| ((*sx..sx + *len).contains(&x)).then_some(*cmd),
            );
            if let Some(cmd) = hit {
                let shared = self.shared.clone();
                return EventResult::Consumed(Some(cursive::event::Callback::from_fn(
                    move |siv| crate::run_cmd(siv, &shared, cmd),
                )));
            }
        }
        EventResult::Ignored
    }

    fn required_size(&mut self, _constraint: Vec2) -> Vec2 {
        Vec2::new(1, 1)
    }

    fn take_focus(&mut self, _direction: Direction) -> Result<EventResult, CannotFocus> {
        // focusable kvůli klikům na hints (cursive doručuje mouse press
        // jen focusable views); do Tab cyklu panelů se nedostane — každý
        // panel si Tab obsluhuje sám a ukazuje na další panel
        Ok(EventResult::Consumed(None))
    }
}
