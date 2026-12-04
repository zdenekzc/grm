// props.rs — Properties panel (vpravo) a stavový řádek (dole).
//
// Properties čtou Shared.prop_title / prop_rows (naplní TreeView při
// pohybu ve stromu); hodnoty se barví podle typu (null / bool / číslo).
// StatusView ukazuje status z Shared.info().

#![allow(warnings)]

use std::sync::atomic::{AtomicUsize, Ordering};

use cursive::direction::Direction;
use cursive::event::{Event, EventResult, Key};
use cursive::vec::Vec2;
use cursive::view::{CannotFocus, View};
use cursive::{Printer, Rect};

use crate::model::{Focus, SharedRef};
use crate::theme::{on_panel, value_style, FG, FG_DIM, FG_MUTED};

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
        if w == 0 || h == 0 {
            return;
        }
        printer.with_color(on_panel(FG), |p| {
            for y in 0..h {
                p.print_hline((0, y), w, " ");
            }
        });
        printer.with_color(on_panel(crate::theme::ACCENT), |p| {
            p.print((1, 0), "Properties");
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
            .min(w.saturating_sub(8));
        let vis = h.saturating_sub(1);
        let max_first = rows.len().saturating_sub(vis.min(rows.len()));
        let first = self.get_scroll().min(max_first);

        for (row, inx) in (first..rows.len()).take(vis).enumerate() {
            let (name, value) = &rows[inx];
            let y = row + 1;
            let name_txt : String = name.chars().take(name_w).collect();
            printer.with_color(on_panel(crate::theme::ACCENT), |p| {
                p.print((1, y), &name_txt);
            });
            let vx = (name_w + 3).min(w.saturating_sub(2));
            let vavail = w.saturating_sub(vx + 1);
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
        Rect::from_size((0, 0), (1, 1))
    }
}

// ---------------------------------------------------------------------------
// StatusView — stavový řádek dole

pub struct StatusView {
    shared: SharedRef,
}

impl StatusView {
    pub fn new(shared: SharedRef) -> StatusView {
        StatusView { shared }
    }
}

impl View for StatusView {
    fn draw(&self, printer: &Printer) {
        let w = printer.size.x;
        let h = printer.size.y;
        if w == 0 {
            return;
        }
        printer.with_color(on_panel(FG), |p| {
            for y in 0..h {
                p.print_hline((0, y), w, " ");
            }
        });
        let shared = self.shared.borrow();
        // vlevo status, vpravo jméno souboru
        let status = shared.status.clone();
        let tab = shared.current();
        let right = match &tab.path {
            Some(p) => p.display().to_string(),
            None => tab.title.clone(),
        };

        printer.with_color(on_panel(crate::theme::GREEN), |p| {
            p.print((1, 0), &status);
        });
        let rx = w.saturating_sub(right.chars().count() + 1);
        if rx > status.chars().count() + 3 {
            printer.with_color(on_panel(FG_MUTED), |p| {
                p.print((rx, 0), &right);
            });
        }
    }

    fn required_size(&mut self, _constraint: Vec2) -> Vec2 {
        Vec2::new(1, 1)
    }

    fn take_focus(&mut self, _direction: Direction) -> Result<EventResult, CannotFocus> {
        Err(CannotFocus)
    }
}
