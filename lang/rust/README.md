# lang/rust — stav backendu Rust

Stav k 2026-12-03. Cílem je stejný výstup jako u ostatních backendů:
`grm/cparser.py --rust` + `grm/cproduct.py --rust` vygenerují parser a
produkt, které se přeloží `rustc` a na příkladech dají stejný text jako
Vala (referenční C-like backend).

## Co je hotové

- `textio.rs` — rustový runtime (port `lang/vala/textio.vala`): `TokenKind`,
  `Lexer` s `nextToken`, `readIdent`/`readNumber`/`readReal`/
  `readQuoted*`, `mark`/`rewind`, `getTokenLine`/`Col`/`FileInx`;
  `Output` s `send`, `toString`, `style_*`. Pole a metody mají stejná
  jména jako v generovaném kódu (camelCase).
- generátor (Rust větve v `code/code_output.py`, `grm/cparser.py`,
  `grm/cproduct.py`):
  - struktury bez dědičnosti: všechny podtypy se složí do bázového
    záznamu (`CmmBasic`, v `pas.g` `TBasic`), duplicitní pole dostanou jméno
    `pole_from_<typ>`; `fieldItem` je proto resolvuje přes deklarující
    typ pravidla, ne přes substituovaný základ,
  - ukazatele `Option<Box<Základ>>`, seznamy `Vec<Box<Základ>>`,
  - `mark`/`rewind`/`nextToken`/`readX` jsou na parseru a po přečtení
    tokenu vždy znovu spustí `translate ()` (parser nedědí lexer),
  - produkt bere záznam jako `&Základ`, vrací `&`, seznam indexuje
    `(inx) as usize`, `int` je `i32`,
  - modifikující pravidla (`<modify ...>`) se v Rustu přiřazují zpět:
    `result = self.parse_x (result);`,
  - prázdné enumy dostanou v Rustu (stejně jako ve Vale) hodnotu `none`,
  - `pub` na strukturách, polích, enumech a metodách; parser i produkt
    jsou moduly crate (`use crate::lexer::*;`, volitelně
    `use crate::CmmBasic;` pro gramatiky bez bázové struktury),
  - `<select>` bez vlastních gramatických tagů (`kind=...`, např. celý
    `pas.g`): složený záznam má skryté pole `type_tag : i32`, parser do
    něj u každého `<new>` uloží id typu (pořadí v `struct_list`) a produkt
    podle něj vybírá větev (`param.type_tag == <id>`). Dřív vracel
    `paramIsType` pro Rust `true`, takže se vždy vybrala první alternativa,
  - alternativa `<select>` stejného typu jako select se řadí až na konec
    (chová se jako `else`), takže např. `simple_stat` / `reference`
    nepřebijí konkrétnější větve; oprava je v `cproduct.codeSelect`
    a platí pro všechny backendy,
  - u `<new ...>` uvnitř alternativy se `result = result0.clone ()` dělá
    až po naplnění polí; dřívější klonování drželo prázdný záznam
    (projevilo se na výrazech `x*2+3` v `pas.g`).
- `cmm.g`: vygenerovaný parser i produkt se přeloží `rustc`
  (`--edition 2021`) a výstup je shodný s dřívějším referenčním během
  na `tests/parsers/cmm_min.cc` i `tests/parsers/cmm_demo.cc`.
- `pas.g`: parser i produkt se přeloží a dávají stejný text jako
  `tests/parsers/*.expected` (`pas_decl`, `pas_program`, `pas_vars`).
- `tests/test_parser_in_rust.py` — rustový balíček v `_output/parser_in_rust/`
  (parser + produkt + `lexer.rs` + crate root + `data/` + `run.sh`);
  pro `pas.g` i `cmm.g` dává 5/5 (u cmm se vynechává `cmm_quicksort` —
  potřebuje reálné predikáty, stejně jako u csharp/java/cpp).
- `translate.sh` a `makefile` vygenerují `cmm_parser.rs`, `cmm_product.rs`,
  `lexer.rs` a `cmm_main.rs` přímo v tomto adresáři; `compile.sh` vytvoří
  binárku v `../_build/rust-parser/cmm_test.bin`.
- `view/` — **rust-view**, textové IDE v terminálu (obdoba `lang/vala/view`
  a `lang/cpp/fltk-view`): panely Classes / AST / Properties, editor se
  zvýrazňováním C--, Parser output přes `product.py`, paleta příkazů a
  vzhled v paletě Zed (`--tv` přepne na Turbo Vision). Myš: klik do
  stromu, na hlavičky CLASSES/AST, záložky i stavový řádek; `^A`/`^C`
  přepíná AST/Classes kdekoli. Build: `cd lang/rust/view && make`;
  ovládání a detaily jsou v `view/README.md`.
- `cursive-view/` — totéž jako `view/`, ale postavené na knihovně
  **cursive** (crossterm backend, žádné nativní ncurses): panely
  Classes / AST / Properties, editor jako vlastní `View`, Properties se
  dá schovat (`Ctrl-P → Toggle`, `HideableView`), stav v `Arc<Mutex>`,
  protože cursive vyžaduje Send+Sync views. Vzhled je ve stylu
  **Turbo Vision** (modrá plocha, dvojité cyan rámy, žluté titulky,
  šedý stavový řádek, F10 menubar, stíny dialogů) — přepíná se
  `--tv`, výchozí je Zed paleta; blokový kurzor v editoru, klik myší
  ve stromu i na hlavičky záložek a `Ctrl-A`/`Ctrl-C` pro AST/Classes.
  Build: `cd
  lang/rust/cursive-view && make` (první build stáhne crate z crates.io);
  ovládání je v `cursive-view/README.md`.
- Rust enumy mají navíc `Debug` (potřebuje je `properties ()` ve
  `view_introspect.rs`).

## Co zbývá

- `cmm_quicksort.cc` zůstává jen pro Valu (degradovaný parse); holý
  rustový parser na příkazy nemá reálné sémantické predikáty.
- volitelná grafická GUI (GTK/FLTK) — textový `view/` pokrývá stejnou
  funkcionalitu v terminálu.

## Reprodukce

Nejjednodušší je balíček z testů (potřebuje `rustc` v `PATH`):

```sh
python3 tests/test_parser_in_rust.py
sh _output/parser_in_rust/run.sh
```

Ručně pro `cmm.g`:

```sh
sh lang/rust/translate.sh
sh lang/rust/compile.sh
./lang/_build/rust-parser/cmm_test.bin tests/parsers/cmm_min.cc
```

Textové IDE:

```sh
cd lang/rust/view
make
../../_build/rust-view/rust-view.bin --parse ../../../tests/parsers/cmm_demo.cc
# nebo: sh run-example.sh tests/parsers/cmm_demo.cc --parse
```

Cursive IDE (totéž na knihovně cursive):

```sh
cd lang/rust/cursive-view
make
../../_build/rust-cursive-view/release/cursive-view --parse ../../../tests/parsers/cmm_demo.cc
# nebo: sh run-example.sh tests/parsers/cmm_demo.cc --parse
```

Pro `pas.g` (start `module_decl`) je třeba do crate rootu přidat stub
bázové třídy — v balíčku ho generuje `tests/test_parser_in.py`
(`RUST_BASIC_STUB`), protože `pas.g` bázovou strukturu nedeklaruje:

```rust
#[derive(Clone, PartialEq)]
pub struct CmmBasic
{
   pub src_file : i32,
   pub src_line : i32,
   pub src_col : i32,
}
impl CmmBasic
{
   pub fn new () -> CmmBasic { CmmBasic { src_file : 0, src_line : 0, src_col : 0 } }
}
```
