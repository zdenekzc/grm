# cursive-view — TUI IDE nad generovaným Rust parserem (knihovna cursive)

Stejná funkce jako textový `lang/rust/view` (rust-view), ale postavená na
knihovně [cursive](https://crates.io/crates) 0.21 s crossterm backendem
(čistě Rust, nepotřebuje ncurses-devel). Panely: Classes / AST vlevo,
editor se zvýrazňováním C--/Pascal nebo Parser output uprostřed,
Properties vpravo, stavový řádek dole. Vzhled je paleta One Dark / Zed,
stejná jako v rust-view.

## Build a spuštění

```sh
cd lang/rust/cursive-view
make                 # vygeneruje parser + introspekci, cargo build --release
./target/release/cursive-view          # otevře tests/parsers/cmm_demo.cc
./target/release/cursive-view --parse tests/parsers/cmm_demo.cc
sh run-example.sh tests/examples/dama.cc --parse
```

`make` volá `translate-cmm.sh` (stejné generátory jako rust-view):

- `grm/cparser.py cmm/cmm.g --rust` → `src/cmm_parser.rs`,
- `../textio.rs` → `src/lexer.rs`,
- `../view/gen-view.py` → `src/view_introspect.rs` (introspekce
  `type_name`/`subitems`/`properties` je sdílená s textovým rust-view).

První `cargo build` stáhne cursive + crossterm + dependencies z crates.io.
`Cargo.lock` je commitnutý (reprodukovatelný build); vygenerované zdroje a
`target/` jsou v `.gitignore` (`make clean` smaže `target/` i generované
zdroje).

## Ovládání

| klávesa | akce |
| --- | --- |
| `Ctrl-P` | paleta příkazů (Open, Parse, Save, Go to Line, …) |
| `Ctrl-O` | otevřít soubor (cesta vůči kořeni projektu) |
| `Ctrl-R` | parsovat aktuální zdroj (AST + Parser output) |
| `Ctrl-S` | uložit |
| `Ctrl-T` / `Ctrl-W` | další záložka / zavřít záložku |
| `F1` | nápověda |
| `Tab` | fokus editor → strom → properties → editor |
| `1` / `2` | ve stromu přepne Classes / AST |
| `↑ ↓`, `PgUp/PgDn`, `Home/End` | pohyb kurzoru / výběru |
| `Enter` | ve stromu skok na `src_line` uzlu |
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
  `Printer::with_color` a terminálový kurzor staví přes `important_area`.

## Parser output

Stejně jako v rust-view: in-process parse používá generovaný Rust parser
se stuby predikátů (strom je u složitějších příkladů degradovaný),
záložka **Parser output** spouští `python3 ../view/product.py <zdroj>`
— skutečný překladač `cmm/cmm_comp.py` s reálnými predikáty.
