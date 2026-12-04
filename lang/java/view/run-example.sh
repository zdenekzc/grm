#!/bin/sh
# Run java-view with an example C-- source.
#
#   sh run-example.sh
#   sh run-example.sh tests/parsers/cmm_demo.cc --parse
#
# Preprocessor lines are removed for the plain Java parser (its predicates
# are stubs). Parser output uses product.py with the real C-- compiler.
set -e
cd "$(dirname "$0")"
OUT=../../_build/java-view
[ -f "$OUT/jview/MainWindow.class" ] || make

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
   src="/tmp/java-view-$(basename "$example")"
   grep -v '^[[:space:]]*#' "$example" > "$src"
fi

exec java -cp "$OUT" jview.MainWindow --no-default "$src" $args
