#!/bin/sh
# run-example.sh - spusti vala-view s ukazkovym zdrojakem
#
#   sh run-example.sh                      ukazkovy zdroj (tests/parsers/cmm_demo.cc)
#   sh run-example.sh tests/examples/dama.cc [--parse]
#   sh run-example.sh --parse              hned parsuje (Parser output, stromy)
#
# Radky zacinajici '#' (#include ...) se odstrani: holý parser (stromy
# Classes/AST) je neumi; Parser output (product.py) #include zvlada,
# preklad probehne i s nimi - vypis proto obsahuje i deklarace ze
# stubu (stdio.h, ...).

cd "$(dirname "$0")" || exit 1

OUT=../../_build/vala-view
if [ ! -x "$OUT/vala-view.bin" ] ; then
   make || exit 1
fi

example="tests/parsers/cmm_demo.cc"
args=""
for a in "$@" ; do
   case "$a" in
      --parse) args="$args --parse" ;;
      -*)      args="$args $a" ;;
      *)       example="$a" ;;
   esac
done

# odstraneni radku s '#' (#include, #define) do docasne kopie
src="$example"
if [ ! -f "$example" ] ; then
   example="$(dirname "$0")/../../../$example"
fi
if [ -f "$example" ] ; then
   src="/tmp/run-example-$(basename "$example")"
   grep -v '^[[:space:]]*#' "$example" > "$src"
fi

exec "$OUT/vala-view.bin" --no-default "$src" $args
