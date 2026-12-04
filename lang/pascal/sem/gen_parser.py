#!/usr/bin/env python3
"""
gen_parser.py — vygeneruje pas_parser.py pro sémantiku pas.g (sem/).

Parser generovaný přímo z lang/pas.g (bez pas2c.g přepisů) — stejný
postup jako p2c/gen_parser.py, jen bez kombinování. Runtime generovaného
parseru se nekopíruje, run_sem.py přidá code/ do sys.path.

Použití: python3 gen_parser.py
"""

import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
for sub in ["grm", "code"]:
    path = os.path.join(ROOT, sub)
    if path not in sys.path:
        sys.path.insert(0, path)

from grammar import Grammar
import toparser


def main() :
    grammar = Grammar()
    grammar.openFile(os.path.join(ROOT, "lang", "pas.g"))
    grammar.parseRules()
    grammar.close()

    tp = toparser.ToParser()
    tp.open(os.path.join(HERE, "pas_parser.py"))
    tp.parserFromGrammar(grammar, "Parser")
    tp.close()
    print("pas_parser.py generated")
    return 0


if __name__ == "__main__" :
    sys.exit(main())
