#!/bin/sh
# run-example.sh - spusti cursive-view s ukazkovym zdrojakem
#
#   sh run-example.sh
#       tests/parsers/cmm_demo.cc, hned po startu parsuje
#   sh run-example.sh tests/parsers/cmm_min.cc
#   sh run-example.sh tests/examples/dama.cc --parse
#
# Cesty se hledaji vuci koreni projektu; #include radky se pro
# in-process parser nahrazuji prazdnymi (cisla radku zustavaji).

cd "$(dirname "$0")" || exit 1

OUT=../../_build/rust-cursive-view
if [ ! -x "$OUT/release/cursive-view" ] ; then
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

exec "$OUT/release/cursive-view" --no-default $args "$example"
