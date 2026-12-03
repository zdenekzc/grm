#!/bin/sh
# Přeloží výstup translate.sh (build/cmm_main.rs + moduly) na
# build/cmm_test.bin. Spuštění: ./compile.sh a potom např.
#    ./build/cmm_test.bin ../../tests/parsers/cmm_min.cc
set -e

HERE=$(cd "$(dirname "$0")" && pwd)
OUT="$HERE/build"

rustc --edition 2021 -A warnings "$OUT/cmm_main.rs" -o "$OUT/cmm_test.bin"
