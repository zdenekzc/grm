#!/bin/sh
# run-example.sh - spusti vala-view s testovacim zdrojakem
#
#   sh run-example.sh              postavi binarku (je-li treba) a spusti
#                                  GUI; tests/examples/btree.cc otevira
#                                  aplikace sama jako vychozi zalozku
#   sh run-example.sh --parse      navic hned parsuje (Parser output, stromy)
#   sh run-example.sh <soubor>...  otevre dalsi soubory (relativni cesty
#                                  jsou vuci korenu projektu)

cd "$(dirname "$0")" || exit 1

if [ ! -x vala-view.bin ] ; then
   make || exit 1
fi

exec ./vala-view.bin "$@"
