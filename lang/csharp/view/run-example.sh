#!/bin/sh
# Run sharp-view with an example C-- source.
#
#   sh run-example.sh
#   sh run-example.sh tests/parsers/cmm_demo.cc --parse
#
# Preprocessor lines are removed for the plain C# parser (its predicates
# are stubs). Parser output uses product.py with the real C-- compiler.
set -e
cd "$(dirname "$0")"
OUT=../../_build/csharp-view
[ -f "$OUT/sharp-view.exe" ] || make

example="tests/parsers/cmm_demo.cc"
args=""
for a in "$@"; do
   case "$a" in
      --parse) args="$args --parse" ;;
      -*)      args="$args $a" ;;
      *)       example="$a" ;;
   esac
done

src="$example"
[ -f "$example" ] || example="../../../$example"
if [ -f "$example" ]; then
   src="/tmp/sharp-view-$(basename "$example")"
   grep -v '^[[:space:]]*#' "$example" > "$src"
fi

exec mono "$OUT/sharp-view.exe" --no-default "$src" $args
