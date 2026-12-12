#!/bin/sh
# run-example.sh - spusti gtk-view s ukazkovym zdrojakem
#
#   sh run-example.sh [--gtk N] [--no-parse] [soubor]
#
#   --gtk N     varianta 1/2/3/4 (default 3; binarka gtk-view-gtkN.bin)
#   --no-parse  jen otevrit, neparsovat (default se hned parsuje)
#   soubor      vychozi tests/parsers/cmm_demo.cc
#
# Radky zacinajici '#' (#include, #define) se odstrani do docasne kopie:
# holy parser (stromy) je neumi; Parser output (product.py) je zvladne.
#
# Varianty: run-example-gtk1.sh ... run-example-gtk4.sh jsou zkratky.

cd "$(dirname "$0")" || exit 1

gtk=3
example="tests/parsers/cmm_demo.cc"
extra=""
parse=1

while [ $# -gt 0 ] ; do
   case "$1" in
      --gtk)      gtk="$2"; shift 2 ;;
      --no-parse) parse=0; shift ;;
      -*)         extra="$extra $1"; shift ;;
      *)          example="$1"; shift ;;
   esac
done

OUT=../../_build/cpp-gtk-view
BIN=$OUT/gtk-view-gtk$gtk.bin
if [ ! -x "$BIN" ] ; then
   make GTK=$gtk || exit 1
fi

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
