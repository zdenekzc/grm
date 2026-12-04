#!/bin/sh
# Přeloží zdroje vygenerované translate.sh. Binárka a pomocné výstupy jsou
# v lang/_build/rust-parser: ./compile.sh a potom např.
#    ../_build/rust-parser/cmm_test.bin ../../tests/parsers/cmm_min.cc
set -e

HERE=$(cd "$(dirname "$0")" && pwd)
OUT="$HERE/../_build/rust-parser"
mkdir -p "$OUT"

rustc --edition 2021 -A warnings "$HERE/cmm_main.rs" -o "$OUT/cmm_test.bin"
