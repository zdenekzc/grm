#!/usr/bin/env python3
"""
gen_parser.py — vygeneruje oberon_parser.py pro o2c a oberon_comp.

Parser generovaný grm (toparser.ToParser) z oberon.g; runtime
code/lexer.py, code/input.py a code/output.py se nekopíruje — run_o2c.py
a run_comp.py přidají code/ do sys.path z kořene projektu.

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
    grammar.openFile(os.path.join(HERE, "oberon.g"))
    grammar.parseRules()
    grammar.close()

    tp = toparser.ToParser()
    tp.open(os.path.join(HERE, "oberon_parser.py"))
    tp.parserFromGrammar(grammar, "Parser")
    tp.close()
    print("oberon_parser.py generated")
    return 0


if __name__ == "__main__" :
    sys.exit(main())
