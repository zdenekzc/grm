#!/usr/bin/env python3
"""
gen_parser.py — vygeneruje ev3pas_parser.py a ev3pas_product.py.

Parser i produkt generované grm (toparser/toproduct) z ev3pas.g
(Pascal dialekt pro Lego EV3 — OUTPUT_*, UI_*, TIMER_* builtin volání).
Runtime code/lexer.py, code/input.py, code/output.py se nekopíruje —
run_ev3.py přidá code/ do sys.path z kořene projektu.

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
import toparser, toproduct


def main() :
    grammar = Grammar()
    grammar.openFile(os.path.join(HERE, "ev3pas.g"))
    grammar.parseRules()
    grammar.close()

    tp = toparser.ToParser()
    tp.open(os.path.join(HERE, "ev3pas_parser.py"))
    tp.parserFromGrammar(grammar, "Parser")
    tp.close()

    tp = toproduct.ToProduct()
    tp.open(os.path.join(HERE, "ev3pas_product.py"))
    tp.productFromGrammar(grammar, "ev3pas_parser")
    tp.close()
    print("ev3pas_parser.py + ev3pas_product.py generated")
    return 0


if __name__ == "__main__" :
    sys.exit(main())
