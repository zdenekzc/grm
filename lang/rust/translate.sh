#!/bin/sh
# Vygeneruje Rust parser a produkt z cmm-example/cmm.g, zkopíruje runtime
# (textio.rs -> lexer.rs) a napíše crate root. Zdroje zůstávají v tomto
# adresáři; spustitelný soubor vytváří compile.sh v lang/_build.
set -e

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
G="$ROOT/cmm-example/cmm.g"

python3 "$ROOT/grm/cparser.py" "$G" --rust --class Parser \
        --code "$HERE/cmm_parser.rs"
python3 "$ROOT/grm/cproduct.py" "$G" --rust --class Product --super Output \
        --parser cmm_parser --code "$HERE/cmm_product.rs"
cp "$HERE/textio.rs" "$HERE/lexer.rs"

cat > "$HERE/cmm_main.rs" <<'EOF'
#![allow(warnings, unused)]

mod lexer;
mod cmm_parser;
mod cmm_product;

use cmm_parser::Parser;
use cmm_product::Product;

fn main ()
{
   let args : Vec <String> = std::env::args ().collect ();
   let mut p = Parser::new ();
   p.openFile (& args [1]);
   p.nextToken ();
   let tree = p.parse_declaration_list ();
   let mut prod = Product::new ();
   prod.send_declaration_list (& tree);
   print! ("{}", prod.toString ());
}
EOF
