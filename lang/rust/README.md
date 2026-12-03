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
    záznamu (`CmmBasic`), duplicitní pole dostanou jméno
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
    `use crate::CmmBasic;` pro gramatiky bez bázové struktury).
- `cmm.g`: vygenerovaný parser i produkt se přeloží `rustc 1.98`
  (`--edition 2021`) a výstup je **shodný s Valou** na
  `tests/parsers/cmm_min.cc` i `tests/parsers/cmm_demo.cc`
  (porovnáno `diff` proti `_output/parser_in_vala/data/`).

## Co zbývá

- `pas.g`: parser i produkt se přeloží, ale produkt spadne na
  `Option::unwrap()` v `send_unit_decl` — `module_decl <select TModule>`
  nemá na variantách tagy, takže `paramIsType` vrací pro Rust `true` a
  vybere první alternativu. Řešení: doplnit do gramatiky tag
  (`kind=...`) nebo v Rustu selectovat podle skutečného typu (u
  nesložených gramatik lze porovnat `kind`, ale `TModule` tag chybí).
- integrace do `tests/test_parser_in.py` (LANGS["rust"], generátor,
  main šablona, build `rustc`, runtime `lang/rust/textio.rs` →
  `lexer.rs`, `BASIC_STUB` pro `pas.g`).
- `translate.sh` a `compile.sh` v tomto adresáři míří na staré cesty
  (`view/grm`, `view/mini`) a nepoužívají `textio.rs` — aktualizovat.
- volitelná Rust GUI (obdoba `lang/vala/view` a `lang/cpp/fltk-view`)
  zatím neexistuje.

## Reprodukce (cmm.g)

```sh
mkdir -p /tmp/rust && cd /abc/grm
python3 grm/cparser.py  cmm/cmm.g --rust --class Parser --code /tmp/rust/cmm_parser.rs
python3 grm/cproduct.py cmm/cmm.g --rust --class Product --super Output \
        --parser cmm_parser --code /tmp/rust/cmm_product.rs
cp lang/rust/textio.rs /tmp/rust/lexer.rs
```

`main.rs` (korena crate):

```rust
mod lexer;
mod cmm_parser;
mod cmm_product;

use cmm_parser::Parser;
use cmm_product::Product;

fn main () {
   let args : Vec <String> = std::env::args ().collect ();
   let mut p = Parser::new ();
   p.openFile (& args [1]);
   p.nextToken ();
   let tree = p.parse_declaration_list ();
   let mut prod = Product::new ();
   prod.send_declaration_list (& tree);
   print! ("{}", prod.toString ());
}
```

```sh
cd /tmp/rust && rustc --edition 2021 main.rs -o test.bin
./test.bin /abc/grm/tests/parsers/cmm_min.cc
```

Pro `pas.g` (start `module_decl`) je třeba do crate rootu přidat stub
bázové třídy jako ve Vala balíčku:

```rust
#[derive(Clone, PartialEq)]
pub struct CmmBasic {
   pub src_file : i32,
   pub src_line : i32,
   pub src_col : i32,
}
impl CmmBasic {
   pub fn new () -> CmmBasic { CmmBasic { src_file : 0, src_line : 0, src_col : 0 } }
}
```
