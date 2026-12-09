#!/bin/sh
# Generate the C# parser and product from cmm.g. Run from lang/csharp/view.
set -e
cd "$(dirname "$0")"
GRM=$(cd ../../../grm && pwd)
G=$(cd ../../../cmm-example && pwd)/cmm.g
python3 "$GRM/cparser.py" "$G" --csharp --ns SharpView \
        --class Parser --code cmm_parser.cs
python3 "$GRM/cproduct.py" "$G" --csharp --ns SharpView \
        --class Product --super Output --parser cmm_parser --code cmm_product.cs
