#!/bin/sh
# run-example.sh - spusti vala-view a otevre testovaci zdrojak
#
#   sh run-example.sh              otevre tests/examples/btree.cc
#   sh run-example.sh --parse      navic hned parsuje (Parser output, stromy)
#   sh run-example.sh <soubor>...  otevre dalsi zadane soubory
#
# Binarku pri potrebe sestavi (make).

cd "$(dirname "$0")" || exit 1

if [ ! -x vala-view.bin ] ; then
   make || exit 1
fi

exec ./vala-view.bin ../../../tests/examples/btree.cc "$@"
