#!/usr/bin/env python3
"""
run_comp.py — sémantická analýza Oberon zdroje nad oberon.g.

Compiler (oberon_comp.py, subclass generovaného Parser) staví při parse
symbolové tabulky (global_scope, display, lookup) přes <execute ...>
direktivy v oberon.g (on_module, on_proc, on_const, ...). Výstupem je
přehled deklarovaných kvalifikovaných jmen.

Použití: python3 run_comp.py <source.mod>
"""

import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "code"))
sys.path.insert(0, HERE)

from oberon_parser import *
from oberon_comp import Compiler


def dump(scope, depth = 0) :
    for item in scope.item_list :
        print("%s%s  %s" % ("  " * depth, type(item).__name__,
                            getattr(item, "item_qual", "") or item.item_name))
        if getattr(item, "item_list", None) :
            dump(item, depth + 1)


def main() :
    if len(sys.argv) < 2 :
        sys.exit("usage: run_comp.py <source.mod>")
    compiler = Compiler()
    compiler.openFile(sys.argv[1])
    compiler.parse_module_decl()

    scope = compiler.global_scope
    print("declared names: %d" % len(scope.item_list))
    dump(scope)
    return 0


if __name__ == "__main__" :
    sys.exit(main())
