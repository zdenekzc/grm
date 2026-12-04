// theme.rs — One Dark / Zed paleta (stejné barvy jako textový rust-view).
//
// cursive 0.21 (cursive-core 0.4) nemá pojmenované vlastní styly, takže
// syntaxe se barví přímo Rgb barvami; paletu nastavím jen pro standardní
// role (view, primary, …), aby dialogy a ostatní views ladily.

use cursive::theme::{Color, ColorStyle, PaletteStyle, Theme};
use cursive::style::Style;

use crate::model::Syn;

pub const fn rgb(hex: u32) -> Color {
    Color::Rgb((hex >> 16) as u8, (hex >> 8) as u8, (hex & 0xff) as u8)
}

pub const BG        : Color = rgb(0x282c34);
pub const BG_PANEL  : Color = rgb(0x21252b);
pub const BG_SEL    : Color = rgb(0x3e4451);
pub const BG_LINE   : Color = rgb(0x2c313a);
pub const FG        : Color = rgb(0xabb2bf);
pub const FG_DIM    : Color = rgb(0x5c6370);
pub const FG_MUTED  : Color = rgb(0x7f848e);
pub const ACCENT    : Color = rgb(0x61afef);
pub const GREEN     : Color = rgb(0x98c379);
pub const ORANGE    : Color = rgb(0xd19a66);
pub const PURPLE    : Color = rgb(0xc678dd);
pub const CYAN      : Color = rgb(0x56b6c2);
pub const RED       : Color = rgb(0xe06c75);
pub const YELLOW    : Color = rgb(0xe5c07b);
pub const WHITE     : Color = rgb(0xffffff);

/// fg na pozadí editoru
pub fn on(fg: Color) -> ColorStyle {
    ColorStyle::new(fg, BG)
}

/// fg na pozadí panelů (tree, properties, tab header, status)
pub fn on_panel(fg: Color) -> ColorStyle {
    ColorStyle::new(fg, BG_PANEL)
}

/// styl zvýrazňování syntaxe
pub fn syn_style(s: Syn) -> ColorStyle {
    match s {
        Syn::Text => on(FG),
        Syn::Comment => on(FG_DIM),
        Syn::Keyword => on(PURPLE),
        Syn::Type => on(YELLOW),
        Syn::Str => on(GREEN),
        Syn::Num => on(ORANGE),
        Syn::Preproc => on(CYAN),
        Syn::Func => on(ACCENT),
        Syn::Op => on(CYAN),
        Syn::Punct => on(FG_MUTED),
    }
}

/// styl hodnoty v Properties (null / bool / číslo / ostatní)
pub fn value_style(value: &str) -> ColorStyle {
    if value == "null" {
        on_panel(FG_DIM)
    } else if value == "true" || value == "false" {
        on_panel(PURPLE)
    } else if !value.is_empty()
        && value.chars().all(|c| c.is_ascii_digit() || c == '-') {
        on_panel(ORANGE)
    } else {
        on_panel(FG)
    }
}

pub fn zed_theme() -> Theme {
    let mut theme = Theme::default();

    // barvy (PaletteColor) — primární text a pozadí
    theme.palette[cursive::theme::PaletteColor::Background] = BG;
    theme.palette[cursive::theme::PaletteColor::Shadow] = rgb(0x181a1f);
    theme.palette[cursive::theme::PaletteColor::View] = BG;
    theme.palette[cursive::theme::PaletteColor::Primary] = FG;
    theme.palette[cursive::theme::PaletteColor::Secondary] = FG_DIM;
    theme.palette[cursive::theme::PaletteColor::Tertiary] = ACCENT;
    theme.palette[cursive::theme::PaletteColor::Highlight] = BG_SEL;
    theme.palette[cursive::theme::PaletteColor::HighlightText] = WHITE;

    // styly (PaletteStyle) — aby text nebyl kontrastně obrácený
    let set_style = |theme: &mut Theme, style: PaletteStyle, s: ColorStyle| {
        theme.palette[style] = Style::from(s);
    };
    set_style(&mut theme, PaletteStyle::View, ColorStyle::new(FG, BG));
    set_style(&mut theme, PaletteStyle::Background, ColorStyle::new(FG, BG));
    set_style(&mut theme, PaletteStyle::Primary, ColorStyle::new(FG, BG));
    set_style(&mut theme, PaletteStyle::Secondary, ColorStyle::new(FG_DIM, BG));
    set_style(&mut theme, PaletteStyle::Tertiary, ColorStyle::new(ACCENT, BG));
    set_style(&mut theme, PaletteStyle::TitlePrimary, ColorStyle::new(ACCENT, BG));
    set_style(&mut theme, PaletteStyle::TitleSecondary, ColorStyle::new(GREEN, BG));
    set_style(&mut theme, PaletteStyle::Highlight, ColorStyle::new(WHITE, BG_SEL));
    set_style(&mut theme, PaletteStyle::HighlightInactive, ColorStyle::new(FG, BG_LINE));
    set_style(&mut theme, PaletteStyle::EditableText, ColorStyle::new(FG, BG));
    set_style(&mut theme, PaletteStyle::EditableTextCursor, ColorStyle::new(BG, ACCENT));
    set_style(&mut theme, PaletteStyle::EditableTextInactive, ColorStyle::new(FG_DIM, BG));

    theme.shadow = false;
    theme
}
