#!/usr/bin/env python3
"""
gen_parser.py — vygeneruje pas_parser.py pro převodník p2c.

Grammar je kombinace dvou souborů: základ je lang/pas.g (Pascal gramatika
grm) a pas2c.g, který combine režimem (grammar.combineRules () po
přepnutí vstupu) přepíše shodná pravidla na C-like dialekt p2c
(namespace/unit s {}, int main, null_ptr, !, &, case-sekce, ...).
Pravidla, která pas2c.g nedefinuje (factor, expr, cond_expr, ...),
zůstávají z pas.g.

Vygenerovaný parser (toparser.ToParser) používá runtime code/lexer.py,
code/input.py a code/output.py — ty se nepíšou vedle, run_p2c.py je
přidá do sys.path z kořene projektu.

Použití: python3 gen_parser.py [--combine]

Bez --combine vznikne parser z lang/pas.g — čte běžný Pascal (unit,
program, library) a to je režim, ve kterém p2c převádí reálné zdroje
(ide demo i tests/parsers/*.pas).

S --combine se navíc pas2c.g combine režimem přepíše shodná pravidla
na C-like dialekt p2c (unit jako "namespace" se {}, "int main" tělo,
null_ptr/!/&) — takový vstup ale přestane být běžný Pascal; pas2c.g
proto navíc v naší kopii nepřepisuje const_sect/type_sect/var_sect
(hvězdičková těla by rozbila dispatch podmínky v select intf_decl/decl).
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
    combine = "--combine" in sys.argv[1:]
    grammar = Grammar()
    grammar.openFile(os.path.join(ROOT, "lang", "pas.g"))
    grammar.parseRules()
    if combine :
        # přepni vstup na pas2c.g; combine režim přepíše shodná pravidla
        # — co pas2c.g nedefinuje, zůstává z pas.g
        grammar.openFile(os.path.join(HERE, "pas2c.g"))
        grammar.combineRules()
    grammar.close()

    tp = toparser.ToParser()
    tp.open(os.path.join(HERE, "pas_parser.py"))
    tp.parserFromGrammar(grammar, "Parser")
    tp.close()
    print("pas_parser.py generated")
    return 0


if __name__ == "__main__" :
    sys.exit(main())
