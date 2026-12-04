#!/usr/bin/env python3
"""
run_o2c.py — převede Oberon zdroj na C převodníkem o2c.

Použití: python3 run_o2c.py <source.mod>

Parser (oberon_parser.py, generovaný gen_parser.py) čte Oberon modul,
produkt O2C z o2c.py ho posílá jako C text na stdout.
"""

import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "code"))
sys.path.insert(0, HERE)

from oberon_parser import *
from o2c import O2C


def main() :
    if len(sys.argv) < 2 :
        sys.exit("usage: run_o2c.py <source.mod>")
    parser = Parser()
    parser.openFile(sys.argv[1])
    result = parser.parse_module_decl()

    product = O2C()
    product.openString()
    product.send_module_decl(result)
    sys.stdout.write(product.closeString())
    return 0


if __name__ == "__main__" :
    sys.exit(main())
