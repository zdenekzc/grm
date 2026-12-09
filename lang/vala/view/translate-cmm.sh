#!/bin/sh
# vygeneruje Vala parser a produkt z cmm.g (spousteno z lang/vala/view);
# vala: parser se pise do --code, produkt zvlast
GRM=$(cd ../../../grm && pwd) || exit 1
G=$(cd ../../../cmm-example && pwd)/cmm.g
python3 "$GRM/cparser.py"  "$G" --vala --class Parser --code cmm_parser.vala || exit 1
python3 "$GRM/cproduct.py" "$G" --vala --class Product --super Output \
        --parser cmm_parser --code cmm_product.vala || exit 1
