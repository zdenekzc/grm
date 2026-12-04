#!/usr/bin/env python3
"""
run_p2c.py — převede Pascal zdroj na C převodníkem p2c.

Použití: python3 run_p2c.py <source.pas>
(nebo: python3 p2c.py <source.pas> — obě varianty jsou ekvivalentní)

Parser (pas_parser.py, generovaný gen_parser.py) čte Pascal, P2C z
p2c.py ho posílá jako C text na stdout.
"""

import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
# runtime generovaného parseru (Lexer, Input, Output)
sys.path.insert(0, os.path.join(ROOT, "code"))
sys.path.insert(0, HERE)

from pas_parser import *
from p2c import P2C


def main() :
    if len(sys.argv) < 2 :
        sys.exit("usage: run_p2c.py <source.pas>")
    parser = Parser()
    parser.pascal = True
    parser.openFile(sys.argv[1])
    result = parser.parse_module_decl()

    product = P2C()
    product.openString()
    product.send_module_decl(result)
    sys.stdout.write(product.closeString())
    return 0


if __name__ == "__main__" :
    sys.exit(main())
