#!/bin/sh
# Generate the Java parser and product from cmm.g. Run from lang/java/view.
set -e
cd "$(dirname "$0")"
GRM=$(cd ../../../grm && pwd)
G=$(cd ../../../cmm-example && pwd)/cmm.g
python3 "$GRM/cparser.py" "$G" --java --ns jview \
        --class Parser --code src/jview/cmm_parser.java
python3 "$GRM/cproduct.py" "$G" --java --ns jview \
        --class Product --super Output --parser cmm_parser \
        --code src/jview/cmm_product.java
sed 's/^package parserin;/package jview;/' ../textio.java > src/jview/textio.java
