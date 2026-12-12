#!/bin/sh
# Vygeneruje Rust parser z cmm-example/cmm.g, runtime (textio.rs -> lexer.rs)
# a introspekci pro stromy (gen-view.py -> view_introspect.rs) do src/.
# Obal kolem stejných generátorů, jaké volá ../view/translate-cmm.sh,
# jen výstup píše sem (cargo projekt).
set -e

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../.." && pwd)

python3 "$ROOT/grm/cparser.py" "$ROOT/cmm-example/cmm.g" --rust --class Parser \
        --code "$HERE/src/cmm_parser.rs"
cp "$HERE/../textio.rs" "$HERE/src/lexer.rs"
python3 "$HERE/../view/gen-view.py" -o "$HERE/src/view_introspect.rs"
