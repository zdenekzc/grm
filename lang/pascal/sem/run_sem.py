#!/usr/bin/env python3
"""
run_sem.py — sémantická analýza Pascal zdroje nad pas.g.

Compiler (pas_comp.py, subclass generovaného Parser) staví při parse
symbolové tabulky: global_scope (TModule) se slovníkem a seznamem
deklarovaných jmen, zanořování přes display/openScope/closeScope a
lookup (). Výstupem je přehled deklarovaných jmen na úrovni modulu.

Použití: python3 run_sem.py <source.pas>
"""

import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
# runtime generovaného parseru (Lexer, Input, Output)
sys.path.insert(0, os.path.join(ROOT, "code"))
sys.path.insert(0, HERE)

from pas_parser import *
from pas_comp import Compiler


def dump(scope, depth = 0) :
    for item in scope.item_list :
        kind = type(item).__name__
        qual = getattr(item, "item_qual", "")
        print("%s%s  %s  %s" % ("  " * depth, kind, qual or item.item_name,
                                getattr(item, "item_type", "") or ""))
        if getattr(item, "item_list", None) :
            dump(item, depth + 1)


def main() :
    if len(sys.argv) < 2 :
        sys.exit("usage: run_sem.py <source.pas>")
    compiler = Compiler()
    compiler.pascal = True
    compiler.openFile(sys.argv[1])
    compiler.parse_module_decl()

    scope = compiler.global_scope
    print("declared names: %d" % len(scope.item_list))
    dump(scope)
    return 0


if __name__ == "__main__" :
    sys.exit(main())
