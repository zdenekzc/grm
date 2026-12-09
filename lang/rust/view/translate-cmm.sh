#!/bin/sh
# Vygeneruje Rust parser z cmm-example/cmm.g, runtime (textio.rs -> lexer.rs)
# a introspekci pro stromy (gen-view.py -> view_introspect.rs).
# Spouští se z makefile; lze i ručně odsud.
set -e

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../.." && pwd)

python3 "$ROOT/grm/cparser.py" "$ROOT/cmm-example/cmm.g" --rust --class Parser \
        --code "$HERE/cmm_parser.rs"
cp "$HERE/../textio.rs" "$HERE/lexer.rs"
python3 "$HERE/gen-view.py" -o "$HERE/view_introspect.rs"
