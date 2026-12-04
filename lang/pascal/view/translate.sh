#!/bin/sh
# translate.sh - vygeneruje Pascal parser a produkt z lang/pas.g pomoci grm/
# (spousteno z adresare lang/pascal/view; lexer a Output: lexerunit.pas)
GRM=$(cd ../../../grm && pwd) || exit 1
G=$(cd ../.. && pwd)/pas.g
python3 "$GRM/cparser.py"  "$G" --pascal --code pas_parser.pas --ns Pas_Parser || exit 1
python3 "$GRM/cproduct.py" "$G" --pascal --code pas_product.pas --ns Pas_Product --parser Pas_Parser || exit 1
