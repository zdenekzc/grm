# rust-view — textové IDE nad generovaným Rust parserem

Obdoba `lang/vala/view` a `lang/cpp/fltk-view`, ale v terminálu: tmavé
panely, levá stromová část (Classes / AST), zdroj nebo Parser output
uprostřed, Properties vpravo a stavový řádek. Vzhled se drží palety
editoru Zed (One Dark: `#282c34`, akcent `#61afef`).

Nic externího se nepotřebuje — jen `rustc` (edition 2021) a `python3`
pro Parser output. Terminál se přepíná do raw režimu přes `stty`,
kreslí se ANSI truecolor sekvencemi, klávesy i myš (SGR mouse) čte
`poll(2)`/`read(2)`.

## Vzhled

Výchozí paleta je One Dark / Zed, stejná jako u cursive-view; vzhled
**Turbo Vision** s barvami Midnight Commandera v Tango terminálu
(panelová modř `#3465a4`, desktop `#204a87`, teal výběr `#06989a`
s černým textem, světle šedé oddělovače, žlutá klíčová slova, teal
stavový řádek) se zapne `../../_build/rust-view/rust-view.bin --tv`
(viz `lang/rust/cursive-view`, oba nástroje sdílejí stejné palety).

## Build a spuštění

```sh
cd lang/rust/view
make                 # vygeneruje parser + view_introspect.rs, přeloží
../../_build/rust-view/rust-view.bin      # otevře tests/parsers/cmm_demo.cc
../../_build/rust-view/rust-view.bin --parse tests/parsers/cmm_demo.cc
sh run-example.sh tests/examples/dama.cc --parse
```

`make` volá `translate-cmm.sh`:

- `grm/cparser.py cmm-example/cmm.g --rust` → `cmm_parser.rs`,
- `../textio.rs` → `lexer.rs`,
- `gen-view.py` → `view_introspect.rs`.

Vygenerované zdroje i binárka jsou v `.gitignore` (`make clean` je smaže).
Binárka je v `../../_build/rust-view/`, generované zdroje zůstávají zde.

## Ovládání

| klávesa | akce |
| --- | --- |
| `Ctrl-P` | paleta příkazů (Open, Parse, Save, Go to Line, …) |
| `Ctrl-O` | otevřít soubor (cesta vůči kořeni projektu) |
| `Ctrl-R` / `F5` | parsovat aktuální zdroj (AST + Parser output) |
| `Ctrl-S` | uložit |
| `Ctrl-T` / `Alt-1..9` | další záložka / výběr záložky |
| `Ctrl-W` | zavřít záložku |
| `F1` / `?` | nápověda |
| `Tab` / `Shift-Tab` | fokus editor → strom → properties |
| `^A` / `^C` | AST / Classes (kdekoli, nemusí být fokus ve stromu) |
| klik myší | strom: výběr položky (Properties), kolečko posun; hlavičky CLASSES/AST, záložky v tab baru i hints na stavovém řádku jsou klikatelné |
| `↑ ↓ ← →`, `PgUp/PgDn`, `Home/End` | pohyb kurzoru / výběru |
| `Enter` | ve stromu skok na `src_line` uzlu |
| `Space` | ve stromu rozbalit/sbalit |
| `Ctrl-Q` | konec |

Editor je jednoduchý (vkládání, mazání, Enter, uložení), zdroj se
zvýrazňuje pro C-- a Pascal. Strom AST se staví z `type_tag` a
`subitems ()` vygenerovaných v `view_introspect.rs` (Rust backend
skládá struktury do jednoho záznamu, takže nemá valovské metody
`type_name/subitems/properties`); Properties používají `properties ()`
ze stejného souboru.

## Parser output

In-process parse používá generovaný Rust parser, který má sémantické
predikáty (`is_expression`, …) jen jako stuby — u složitějších příkladů
je strom degradovaný (stejně jako ve vala-view). Záložka **Parser
output** proto spouští `python3 product.py <zdroj>`, tedy skutečný
překladač `cmm-example/cmm_comp.py` s reálnými predikáty a produkt
`cmm-example/cmm_product.py`.

Řádky začínající `#` (`#include`, `#define`) se pro in-process parser
nahradí prázdnými řádky, aby čísla řádků ve stromu odpovídala zdroji.
