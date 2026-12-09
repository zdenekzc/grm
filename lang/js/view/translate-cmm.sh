#!/bin/sh
# Vygeneruje JS parser z cmm-example/cmm.g a produkt; runtime (textio.js ->
# lexer.rs obdoba: textio.js -> lexer.js) zkopíruje vedle nich.
# Spouští se z makefile; lze i ručně odsud.

set -e

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../.." && pwd)

python3 "$ROOT/grm/cparser.py" "$ROOT/cmm-example/cmm.g" --js --class Parser \
        --code "$HERE/cmm_parser.js"
python3 "$ROOT/grm/cproduct.py" "$ROOT/cmm-example/cmm.g" --js --parser cmm_parser \
        --code "$HERE/cmm_product.js"
cp "$HERE/../textio.js" "$HERE/lexer.js"
