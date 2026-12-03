#!/bin/sh
# Vygeneruje Rust parser a produkt z cmm/cmm.g, zkopíruje runtime
# (textio.rs -> lexer.rs) a napíše crate root cmm_main.rs.
# Lze spustit odsud i odjinud; výstupy vznikají v lang/rust/build/.
set -e

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
OUT="$HERE/build"
G="$ROOT/cmm/cmm.g"

mkdir -p "$OUT"

python3 "$ROOT/grm/cparser.py"  "$G" --rust --class Parser \
        --code "$OUT/cmm_parser.rs"
python3 "$ROOT/grm/cproduct.py" "$G" --rust --class Product --super Output \
        --parser cmm_parser --code "$OUT/cmm_product.rs"
cp "$HERE/textio.rs" "$OUT/lexer.rs"

cat > "$OUT/cmm_main.rs" <<'EOF'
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
