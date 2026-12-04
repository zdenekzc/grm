// editor.rs — záložky a editor zdroje jako cursive View.
//
// Editor čte/zapisuje Tab aktivní záložky přes Shared; kreslí řádky se
// zvýrazňováním (runs stejné Syn tiskne jedním stylem), čísla řádků v
// záhlaví a stará se o scroll i kurzor. TabsView kreslí TV okno s rámem
// a názvy záložek v horní liště, obsah deleguje na EditorView.

#![allow(warnings)]

use std::sync::Mutex;

use cursive::direction::Direction;
use cursive::event::{Event, EventResult, Key, MouseButton, MouseEvent};
use cursive::vec::Vec2;
use cursive::view::{CannotFocus, View};
use cursive::{Printer, Rect};

use crate::model::{Focus, SharedRef, Syn};
use crate::theme::{frame_style, look, on, on_panel, syn_style, title_style};

const GUTTER : usize = 5;

// ---------------------------------------------------------------------------
// EditorView — obsah aktivní záložky (čte Shared, kreslí aktuální Tab)

pub struct EditorView {
    shared: SharedRef,
}

impl EditorView {
    pub fn new(shared: SharedRef) -> EditorView {
        EditorView { shared }
    }

    fn with_tab<R>(&self, f: impl FnOnce(&mut crate::model::Tab) -> R) -> R {
        let mut shared = self.shared.borrow_mut();
        f(shared.current_mut())
    }

    /// pozice kurzoru v koordinátech tohoto view (pro important_area)
    fn cursor_pos(&self, size: Vec2) -> Vec2 {
        let shared = self.shared.borrow();
        let t = shared.current();
        let vis = size.y.saturating_sub(1);
        let row = if t.cursor_line >= t.scroll && t.cursor_line < t.scroll + vis {
            t.cursor_line - t.scroll
        } else {
            0
        };
        let col = t.cursor_col.saturating_sub(t.hscroll);
        Vec2::new(
            GUTTER + col.min(size.x.saturating_sub(GUTTER + 1)),
            row,
        )
    }
}

impl View for EditorView {
    fn draw(&self, printer: &Printer) {
        let w = printer.size.x;
        let h = printer.size.y;
        if h == 0 || w == 0 {
            return;
        }
        let body_w = w.saturating_sub(GUTTER);
        let mut shared = self.shared.borrow_mut();
        let t = shared.current_mut();

        // udržuj kurzor viditelný (jako ensure_visible v rust-view)
        if t.cursor_line < t.scroll {
            t.scroll = t.cursor_line;
        }
        let vis = h.saturating_sub(1);
        if vis > 0 && t.cursor_line >= t.scroll + vis {
            t.scroll = t.cursor_line + 1 - vis;
        }
        if t.cursor_col < t.hscroll {
            t.hscroll = t.cursor_col.saturating_sub(4);
        }
        if body_w > 8 && t.cursor_col >= t.hscroll + body_w - 4 {
            t.hscroll = t.cursor_col + 4 + 1 - body_w;
        }

        // pozadí
        printer.with_color(on(look().fg), |p| {
            for y in 0..h {
                p.print_hline((0, y), w, " ");
            }
        });

        for row in 0..h {
            let line_inx = t.scroll + row;
            if line_inx >= t.lines.len() {
                break;
            }
            // číslo řádku
            let num = format!("{:>4} ", line_inx + 1);
            printer.with_color(on(look().fg_muted), |p| {
                p.print((0, row), &num);
            });
            // aktuální řádek: jemné podbarvení (pod text)
            let is_cursor_line = line_inx == t.cursor_line;
            if is_cursor_line && body_w > 0 {
                printer.with_color(
                    cursive::theme::ColorStyle::new(look().fg, look().bg_line),
                    |p| {
                        p.print_hline((GUTTER, row), body_w, " ");
                    },
                );
            }

            // text se zvýrazněním — runs stejné Syn tiskne najednou
            let line = &t.lines[line_inx];
            let hl = t.hl.get(line_inx);
            let mut x = 0usize;
            let mut run = String::new();
            let mut run_syn = Syn::Text;
            for (i, ch) in line.iter().enumerate().skip(t.hscroll) {
                let s = hl.and_then(|hh| hh.get(i).copied()).unwrap_or(Syn::Text);
                if !run.is_empty() && s != run_syn {
                    let style = syn_style(run_syn);
                    let px = x;
                    let text = run.clone();
                    printer.with_color(style, |p| {
                        p.print((GUTTER + px, row), &text);
                    });
                    x += run.chars().count();
                    run.clear();
                }
                if run.is_empty() {
                    run_syn = s;
                }
                run.push(*ch);
            }
            if !run.is_empty() {
                let style = syn_style(run_syn);
                let px = x;
                let text = run.clone();
                printer.with_color(style, |p| {
                    p.print((GUTTER + px, row), &text);
                });
            }

            // blokový kurzor: znak pod kurzorem invertovaně (cursive
            // sam o terminálový kurzor nestará, TextArea taky kreslí
            // vlastní blok)
            if is_cursor_line && body_w > 0 {
                let col = t.cursor_col.saturating_sub(t.hscroll);
                if col < body_w {
                    let cell = t.lines[line_inx]
                        .get(t.cursor_col)
                        .copied()
                        .unwrap_or(' ');
                    let cell = cell.to_string();
                    printer.with_color(
                        cursive::theme::ColorStyle::new(look().bg, look().accent),
                        |p| {
                            p.print((GUTTER + col, row), &cell);
                        },
                    );
                }
            }
        }
        let status = format!(
            "Ln {}, Col {}{}{}",
            t.cursor_line + 1,
            t.cursor_col + 1,
            if t.modified { " *" } else { "" },
            if t.readonly { " (read-only)" } else { "" },
        );
        let sx = w.saturating_sub(status.chars().count() + 1);
        printer.with_color(on(look().fg_muted), |p| {
            p.print((sx, h - 1), &status);
        });
    }

    fn on_event(&mut self, event: Event) -> EventResult {
        let page = 10;
        let handled = match event {
            Event::Char(c) => {
                self.with_tab(|t| t.insert_char(c));
                true
            }
            Event::Key(Key::Enter) => {
                self.with_tab(|t| t.insert_newline());
                true
            }
            Event::Key(Key::Backspace) => {
                self.with_tab(|t| t.backspace());
                true
            }
            Event::Key(Key::Del) => {
                self.with_tab(|t| t.delete());
                true
            }
            Event::Key(Key::Left) => {
                self.with_tab(|t| t.move_left());
                true
            }
            Event::Key(Key::Right) => {
                self.with_tab(|t| t.move_right());
                true
            }
            Event::Key(Key::Up) => {
                self.with_tab(|t| t.move_up());
                true
            }
            Event::Key(Key::Down) => {
                self.with_tab(|t| t.move_down());
                true
            }
            Event::Key(Key::Home) => {
                self.with_tab(|t| { t.cursor_col = 0; });
                true
            }
            Event::Key(Key::End) => {
                self.with_tab(|t| {
                    let line = t.cursor_line;
                    t.cursor_col = t.line_len(line);
                });
                true
            }
            Event::Key(Key::PageUp) => {
                self.with_tab(move |t| t.page_up(page));
                true
            }
            Event::Key(Key::PageDown) => {
                self.with_tab(move |t| t.page_down(page));
                true
            }
            Event::Key(Key::Tab) => {
                // Tab přepne fokus na levý strom (jako v rust-view)
                return EventResult::Consumed(Some(cursive::event::Callback::from_fn(
                    |siv| { let _ = siv.focus_name("tree"); },
                )));
            }
            _ => false,
        };
        if handled {
            EventResult::Consumed(None)
        } else {
            EventResult::Ignored
        }
    }

    fn required_size(&mut self, constraint: Vec2) -> Vec2 {
        // střed layoutu — chceme veškeré zbývající místo (LinearLayout
        // rozděluje přebytek podle ideálních velikostí)
        Vec2::new(constraint.x.max(40), constraint.y.max(10))
    }

    fn take_focus(&mut self, _direction: Direction) -> Result<EventResult, CannotFocus> {
        self.shared.borrow_mut().focus = Focus::Editor;
        Ok(EventResult::Consumed(None))
    }

    fn important_area(&self, size: Vec2) -> Rect {
        Rect::from_size(self.cursor_pos(size), (1, 1))
    }
}

// ---------------------------------------------------------------------------
// TabsView — TV okno uprostřed: dvojitý rám, názvy záložek v horní liště,
// obsah (EditorView) uvnitř rámu.

pub struct TabsView {
    editor: EditorView,
    shared: SharedRef,
    /// pozice názvů záložek v horní liště z posledního vykreslení
    /// (start_x, délka, index záložky) — pro klik myší
    tab_rects: Mutex<Vec<(usize, usize, usize)>>,
}

impl TabsView {
    pub fn new(shared: SharedRef) -> TabsView {
        let editor = EditorView::new(shared.clone());
        TabsView { editor, shared, tab_rects: Mutex::new(Vec::new()) }
    }
}

impl View for TabsView {
    fn draw(&self, printer: &Printer) {
        let w = printer.size.x;
        let h = printer.size.y;
        if w < 6 || h < 3 {
            return;
        }
        let focused = self.shared.borrow().focus == Focus::Editor;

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

        // názvy záložek v horní liště (aktivní zvýrazněna, klikatelné)
        {
            let shared = self.shared.borrow();
            let mut x = 3usize;
            let mut rects = self.tab_rects.lock().unwrap();
            rects.clear();
            for (i, tab) in shared.tabs.iter().enumerate() {
                let title = if tab.modified {
                    format!(" {}{} * ", i + 1, tab.title)
                } else {
                    format!(" {}{} ", i + 1, tab.title)
                };
                let len = title.chars().count();
                if x + len >= w.saturating_sub(2) {
                    break;
                }
                let active = i == shared.current;
                let style = if active {
                    title_style(focused)
                } else {
                    on_panel(look().fg_dim)
                };
                let xx = x;
                printer.with_color(style, |p| {
                    p.print((xx, 0), &title);
                });
                rects.push((x, len, i));
                x += len + 1;
            }
        }

        // obsah uvnitř rámu
        let inner = printer.cropped((w - 2, h - 2)).offset((1, 1));
        self.editor.draw(&inner);
    }

    fn on_event(&mut self, event: Event) -> EventResult {
        // klik do horní lišty přepne záložku
        if let Event::Mouse {
            event: MouseEvent::Press(MouseButton::Left),
            position,
            offset,
        } = event
        {
            let y = position.y.saturating_sub(offset.y);
            let x = position.x.saturating_sub(offset.x);
            if y == 0 {
                let hit = self.tab_rects.lock().unwrap().iter().find_map(
                    |(sx, len, inx)| {
                        (*sx..sx + *len).contains(&x).then_some(*inx)
                    },
                );
                if let Some(inx) = hit {
                    self.shared.borrow_mut().current = inx;
                    return EventResult::Consumed(None);
                }
            }
            return EventResult::Ignored;
        }
        self.editor.on_event(event)
    }

    fn required_size(&mut self, constraint: Vec2) -> Vec2 {
        self.editor.required_size(constraint)
    }

    fn take_focus(&mut self, direction: Direction) -> Result<EventResult, CannotFocus> {
        self.editor.take_focus(direction)
    }

    fn important_area(&self, size: Vec2) -> Rect {
        // kurzor je uvnitř rámu — posuň o (1,1)
        self.editor.important_area(Vec2::new(
            size.x.saturating_sub(2),
            size.y.saturating_sub(2),
        )) + (1, 1)
    }
}
