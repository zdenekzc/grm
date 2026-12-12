#!/bin/sh
# run-example.sh - spusti qt1-view s ukazkovym zdrojakem
#
#   sh run-example.sh [--no-parse] [soubor]
#
#   --no-parse  jen otevrit, neparsovat (default se hned parsuje)
#   soubor      vychozi tests/parsers/cmm_demo.cc
#
# Radky zacinajici '#' (#include, #define) se odstrani do docasne kopie:
# holy parser (stromy) je neumi; Parser output (product.py) je zvladne.

cd "$(dirname "$0")" || exit 1

OUT=../../_build/cpp-qt1-view
BIN=$OUT/qt1-view.bin
if [ ! -x "$BIN" ] ; then
   make || exit 1
fi

example="tests/parsers/cmm_demo.cc"
extra=""
parse=1

while [ $# -gt 0 ] ; do
   case "$1" in
      --no-parse) parse=0; shift ;;
      -*)         extra="$extra $1"; shift ;;
      *)          example="$1"; shift ;;
   esac
done

root=$(cd ../../.. && pwd)
if [ ! -f "$example" ] ; then
   example="$root/$example"
fi

src="$example"
if [ -f "$example" ] ; then
   src="/tmp/run-example-$(basename "$example")"
   grep -v '^[[:space:]]*#' "$example" > "$src"
fi

args=""
[ "$parse" = 1 ] && args="--parse"

exec "$BIN" $args $extra "$src"
