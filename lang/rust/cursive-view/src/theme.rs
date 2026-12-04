// theme.rs — dva vzhledy cursive-view:
//
// - TVision (výchozí): klasická paleta Turbo Vision / Borland IDE —
//   modrá plocha, dvojité cyan rámy oken, žlutý titulek aktivního okna,
//   šedý stavový řádek s červenými klávesami, stíny dialogů.
// - Zed: původní One Dark / Zed paleta textového rust-view (volí --zed).
//
// Barvy si drží Look struktura; views volají přístupové funkce (on (),
// on_panel (), syn_style (), …), takže vzhled se dá přepnout za běhu.

use std::sync::atomic::{AtomicUsize, Ordering};

use cursive::style::Style;
use cursive::theme::{Color, ColorStyle, PaletteColor, PaletteStyle, Theme};

use crate::model::Syn;

pub const fn rgb(hex: u32) -> Color {
    Color::Rgb((hex >> 16) as u8, (hex >> 8) as u8, (hex & 0xff) as u8)
}

// CGA barvy (autentická TV paleta)
pub const CGA_BLUE      : Color = rgb(0x0000aa);
pub const CGA_BLUE_DEEP : Color = rgb(0x000055);
pub const CGA_BLUE_LINE : Color = rgb(0x0000cc);
pub const CGA_CYAN      : Color = rgb(0x00aaaa);
pub const CGA_LCYAN     : Color = rgb(0x55ffff);
pub const CGA_LGRAY     : Color = rgb(0xaaaaaa);
pub const CGA_DGRAY     : Color = rgb(0x555555);
pub const CGA_LGREEN    : Color = rgb(0x55ff55);
pub const CGA_LRED      : Color = rgb(0xff5555);
pub const CGA_LMAGENTA  : Color = rgb(0xff55ff);
pub const CGA_YELLOW    : Color = rgb(0xffff55);
pub const CGA_WHITE     : Color = rgb(0xffffff);
pub const CGA_BLACK     : Color = rgb(0x000000);

/// jeden vzhled — sada barev, kterou čtou views při kreslení
pub struct Look {
    // pozadí: obsah editoru, desktop (mezery mezi okny), panely
    pub bg: Color,
    pub bg_desktop: Color,
    pub bg_panel: Color,
    // výběr ve stromu
    pub bg_sel: Color,
    pub sel_fg: Color,
    // aktuální řádek editoru
    pub bg_line: Color,
    // text
    pub fg: Color,
    pub fg_dim: Color,
    pub fg_muted: Color,
    // akcentní barvy (titulky panelů, status ok, varování, chyba)
    pub accent: Color,
    pub ok: Color,
    pub warn: Color,
    pub error: Color,
    // stavový řádek
    pub status_bg: Color,
    pub status_fg: Color,
    pub status_key: Color,
    // rámy oken a titulky (aktivní / neaktivní)
    pub frame: Color,
    pub frame_focus: Color,
    pub title: Color,
    pub title_focus: Color,
    // stín pod okny
    pub shadow: Color,
    // ikona funkce ve stromu (TV ƒ, Zed jednoduchý puntík)
    pub icon_func: &'static str,
    // zvýrazňování syntaxe v pořadí Syn::Text..Syn::Punct
    pub syn: [Color; 10],
}

const fn zed_look() -> Look {
    Look {
        bg: rgb(0x282c34),
        bg_desktop: rgb(0x282c34),
        bg_panel: rgb(0x21252b),
        bg_sel: rgb(0x3e4451),
        sel_fg: rgb(0xffffff),
        bg_line: rgb(0x2c313a),
        fg: rgb(0xabb2bf),
        fg_dim: rgb(0x5c6370),
        fg_muted: rgb(0x7f848e),
        accent: rgb(0x61afef),
        ok: rgb(0x98c379),
        warn: rgb(0xe5c07b),
        error: rgb(0xe06c75),
        status_bg: rgb(0x21252b),
        status_fg: rgb(0x98c379),
        status_key: rgb(0x98c379),
        frame: rgb(0x3e4451),
        frame_focus: rgb(0x61afef),
        title: rgb(0xabb2bf),
        title_focus: rgb(0x61afef),
        shadow: rgb(0x181a1f),
        icon_func: "•",
        syn: [
            rgb(0xabb2bf), // Text
            rgb(0x5c6370), // Comment
            rgb(0xc678dd), // Keyword
            rgb(0xe5c07b), // Type
            rgb(0x98c379), // Str
            rgb(0xd19a66), // Num
            rgb(0x56b6c2), // Preproc
            rgb(0x61afef), // Func
            rgb(0x56b6c2), // Op
            rgb(0x7f848e), // Punct
        ],
    }
}

const fn tvision_look() -> Look {
    // barvy Midnight Commandera v Tango terminálu (vzorkováno z MATE
    // Terminalu): panelová modř = Tango Sky Blue 3 (#3465a4), tmavší
    // desktop = Sky Blue 4 (#204a87), teal lišty a výběr = cyan (#06989a),
    // černý text na výběru (#2e3436), světle šedé rámečky (#d3d7cf), žlutá
    // Butter (#fce94f)
    Look {
        bg: rgb(0x3465a4),
        bg_desktop: rgb(0x204a87),
        bg_panel: rgb(0x3465a4),
        bg_sel: rgb(0x06989a),
        sel_fg: rgb(0x2e3436),
        bg_line: rgb(0x4a76a8),
        fg: rgb(0xd3d7cf),
        fg_dim: rgb(0xa8b2c0),
        fg_muted: rgb(0xa8b2c0),
        accent: rgb(0x729fcf),
        ok: rgb(0x8ae234),
        warn: rgb(0xfce94f),
        error: rgb(0xef2929),
        status_bg: rgb(0x06989a),
        status_fg: rgb(0x2e3436),
        status_key: rgb(0x204a87),
        frame: rgb(0xd3d7cf),
        frame_focus: rgb(0xffffff),
        title: rgb(0xd3d7cf),
        title_focus: rgb(0xfce94f),
        shadow: rgb(0x555753),
        icon_func: "ƒ",
        syn: [
            rgb(0xd3d7cf), // Text
            rgb(0xa8b2c0), // Comment
            rgb(0xfce94f), // Keyword
            rgb(0x729fcf), // Type
            rgb(0x8ae234), // Str
            rgb(0xf57900), // Num
            rgb(0xad7fa8), // Preproc
            rgb(0xe9b96e), // Func
            rgb(0x729fcf), // Op
            rgb(0xa8b2c0), // Punct
        ],
    }
}

static LOOKS : [Look; 2] = [tvision_look(), zed_look()];
static LOOK_INX : AtomicUsize = AtomicUsize::new(LOOK_ZED);

pub const LOOK_TVISION : usize = 0;
pub const LOOK_ZED : usize = 1;

pub fn set_look(inx: usize) {
    LOOK_INX.store(inx.min(LOOKS.len() - 1), Ordering::Relaxed);
}

pub fn look() -> &'static Look {
    &LOOKS[LOOK_INX.load(Ordering::Relaxed).min(LOOKS.len() - 1)]
}

// ---------------------------------------------------------------------------
// styly pro views

/// fg na pozadí editoru
pub fn on(fg: Color) -> ColorStyle {
    ColorStyle::new(fg, look().bg)
}

/// fg na pozadí panelů
pub fn on_panel(fg: Color) -> ColorStyle {
    ColorStyle::new(fg, look().bg_panel)
}

/// rámy oken (aktivní okno světlejší)
pub fn frame_style(focused: bool) -> ColorStyle {
    let l = look();
    ColorStyle::new(if focused { l.frame_focus } else { l.frame }, l.bg_desktop)
}

/// titulek okna v rámu
pub fn title_style(focused: bool) -> ColorStyle {
    let l = look();
    ColorStyle::new(if focused { l.title_focus } else { l.title }, l.bg_panel)
}

/// výběr ve stromu
pub fn sel_style() -> ColorStyle {
    let l = look();
    ColorStyle::new(l.sel_fg, l.bg_sel)
}

/// styl zvýrazňování syntaxe
pub fn syn_style(s: Syn) -> ColorStyle {
    on(look().syn[s as usize])
}

/// styl hodnoty v Properties (null / bool / číslo / ostatní)
pub fn value_style(value: &str) -> ColorStyle {
    let l = look();
    if value == "null" {
        on_panel(l.fg_dim)
    } else if value == "true" || value == "false" {
        on_panel(l.accent)
    } else if !value.is_empty()
        && value.chars().all(|c| c.is_ascii_digit() || c == '-') {
        on_panel(l.warn)
    } else {
        on_panel(l.fg)
    }
}

// ---------------------------------------------------------------------------
// cursive theme (dialogy, menubar, ostatní views)

pub fn build_theme() -> Theme {
    let l = look();
    let mut theme = Theme::default();

    theme.palette[PaletteColor::Background] = l.bg_desktop;
    theme.palette[PaletteColor::Shadow] = l.shadow;
    theme.palette[PaletteColor::View] = l.bg;
    theme.palette[PaletteColor::Primary] = l.fg;
    theme.palette[PaletteColor::Secondary] = l.fg_dim;
    theme.palette[PaletteColor::Tertiary] = l.accent;
    theme.palette[PaletteColor::Highlight] = l.bg_sel;
    theme.palette[PaletteColor::HighlightText] = l.sel_fg;

    let set_style = |theme: &mut Theme, style: PaletteStyle, s: ColorStyle| {
        theme.palette[style] = Style::from(s);
    };
    set_style(&mut theme, PaletteStyle::View, ColorStyle::new(l.fg, l.bg));
    set_style(&mut theme, PaletteStyle::Background,
              ColorStyle::new(l.fg, l.bg_desktop));
    set_style(&mut theme, PaletteStyle::Primary, ColorStyle::new(l.fg, l.bg));
    set_style(&mut theme, PaletteStyle::Secondary, ColorStyle::new(l.fg_dim, l.bg));
    set_style(&mut theme, PaletteStyle::Tertiary, ColorStyle::new(l.accent, l.bg));
    set_style(&mut theme, PaletteStyle::TitlePrimary,
              ColorStyle::new(l.title_focus, l.bg));
    set_style(&mut theme, PaletteStyle::TitleSecondary,
              ColorStyle::new(l.ok, l.bg));
    set_style(&mut theme, PaletteStyle::Highlight, sel_style());
    set_style(&mut theme, PaletteStyle::HighlightInactive,
              ColorStyle::new(l.fg_dim, l.bg_line));
    set_style(&mut theme, PaletteStyle::EditableText, ColorStyle::new(l.fg, l.bg));
    set_style(&mut theme, PaletteStyle::EditableTextCursor,
              ColorStyle::new(l.bg, l.accent));
    set_style(&mut theme, PaletteStyle::EditableTextInactive,
              ColorStyle::new(l.fg_dim, l.bg));

    // stíny pod dialogy — typický TV vzhled
    theme.shadow = true;
    theme
}
