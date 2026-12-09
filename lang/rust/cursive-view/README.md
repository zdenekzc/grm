# cursive-view — TUI IDE nad generovaným Rust parserem (knihovna cursive)

Stejná funkce jako textový `lang/rust/view` (rust-view), ale postavená na
knihovně [cursive](https://crates.io/crates) 0.21 s crossterm backendem
(čistě Rust, nepotřebuje ncurses-devel). Panely: Classes / AST vlevo,
editor se zvýrazňováním C--/Pascal nebo Parser output uprostřed,
Properties vpravo, stavový řádek dole.

## Vzhled

Výchozí je **Zed** (One Dark, jako textový rust-view); nový vzhled
**TVision** — klasická paleta Turbo Vision / Borland IDE
(inspirace viz [článek o cursive](https://cafbit.com/post/cursive_writing_terminal_applications_in_rust/),
sám článek se stylem nezabývá):

- barvy jako **Midnight Commander v Tango terminálu**: panelová modř
  `#3465a4`, desktop `#204a87`, teal lišty a výběr `#06989a` s černým
  textem, rámečky světle šedé `#d3d7cf`; stromové ikony jsou jednotně
  puntíky (třída/funkce/ostatní se liší jen barvou),
- titulek aktivního okna žlutý (`#fce94f`), rámy se podle fokusu
  zesvětlí na bílou,
- teal stavový řádek s tmavě modrými klávesami,
- zvýrazňování syntaxe v Tango barvách (klíčová slova žlutě, typy
  světle sky, řetězce zeleně, čísla oranžově, preprocesor purpurově,
  komentáře šedě, …),
- menu nahoře (`File View Run Help`, otevře se **F10** nebo kliknutím),
- stíny pod dialogy (`theme.shadow`).

Přepnutí: `cursive-view --tv`.

Barvy jsou v `src/theme.rs` ve struktuře `Look` (dvě instance, přepíná
`set_look ()`); views kreslí přes přístupové funkce (`on ()`,
`frame_style ()`, `syn_style ()`, …), takže vzhled nezávisí na kódu views.

## Build a spuštění

```sh
cd lang/rust/cursive-view
make                 # vygeneruje parser + introspekci, cargo build --release
../../_build/rust-cursive-view/release/cursive-view          # otevře tests/parsers/cmm_demo.cc
../../_build/rust-cursive-view/release/cursive-view --parse tests/parsers/cmm_demo.cc
sh run-example.sh tests/examples/dama.cc --parse
```

`make` volá `translate-cmm.sh` (stejné generátory jako rust-view):

- `grm/cparser.py cmm-example/cmm.g --rust` → `src/cmm_parser.rs`,
- `../textio.rs` → `src/lexer.rs`,
- `../view/gen-view.py` → `src/view_introspect.rs` (introspekce
  `type_name`/`subitems`/`properties` je sdílená s textovým rust-view).

První `cargo build` stáhne cursive + crossterm + dependencies z crates.io.
`Cargo.lock` je commitnutý (reprodukovatelný build); vygenerované zdroje a
Cargo výstupy jsou v `.gitignore`. Cargo používá
`../../_build/rust-cursive-view/` místo lokálního `target/`.

## Ovládání

| klávesa | akce |
| --- | --- |
| `F10` | otevřít menubar (File / View / Run / Help) |
| `Ctrl-A` / `Ctrl-C` | AST / Classes v levém panelu (nezáleží na fokusu) |
| `Ctrl-P` | paleta příkazů (Open, Parse, Save, Go to Line, …) |
| `Ctrl-O` | otevřít soubor (cesta vůči kořeni projektu) |
| `Ctrl-R` | parsovat aktuální zdroj (AST + Parser output) |
| `Ctrl-S` | uložit |
| `Ctrl-T` / `Ctrl-W` | další záložka / zavřít záložku |
| `F1` | nápověda |
| `Tab` | fokus editor → strom → properties → editor |
| `↑ ↓`, `PgUp/PgDn`, `Home/End` | pohyb kurzoru / výběru |
| `Enter` | ve stromu skok na `src_line` uzlu |
| klik myší | ve stromu vybere položku (zobrazí Properties), kolečko posouvá; hlavičky AST/Classes, názvy záložek v rámu okna i hints na stavovém řádku jsou klikatelné (spustí příkaz) |
| `Space` | ve stromu rozbalit/sbalit |
| `← →` | ve stromu sbalit (na rodiče) / rozbalit |
| `Ctrl-Q` | konec |

## Rozdíl vůči textovému rust-view

- Panel Properties se přepíná `Ctrl-P → Toggle Properties` — panel
  opravdu zmizí z layoutu (`HideableView`), fokus ho pak přeskočí.
- Focus cyklení dělá cursive sám: každý panel po Tab vrátí callback,
  který přesune fokus na další panel (`EventResult::Consumed(Some(...))`).
- Stav aplikace je jeden `Shared` v `Arc<Mutex<>>` (cursive vyžaduje
  Send+Sync views); všechny panely si ho čtou/zapisují při kreslení,
  takže není potřeba nic synchronizovat přes callbacky.
- Editor je vlastní `View` (`EditorView`), protože cursive nemá více-
  řádkový editor; kreslí runs stejné syntaxe jedním stylem přes
  `Printer::with_color`. Kurzor je **blokový** — znak pod kurzorem se
  kreslí invertovaně (cursive 0.4 neovládá pohyb terminálového kurzoru,
  stejně jako vlastní TextArea).

## Parser output

Stejně jako v rust-view: in-process parse používá generovaný Rust parser
se stuby predikátů (strom je u složitějších příkladů degradovaný),
záložka **Parser output** spouští `python3 ../view/product.py <zdroj>`
— skutečný překladač `cmm-example/cmm_comp.py` s reálnými predikáty.
