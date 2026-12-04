#!/usr/bin/env python3
"""
test_parser_in_js.py — js balíček (wrapper nad tests/test_parser_in.py)

Vytvoří _output/parser_in_js/: vygenerované parsery a products
(cparser/cproduct s js = True) pro pas.g i cmm.g, runtime
lang/js/textio.js, node runner <name>_main.js, testovací data
a run.sh, který vše spustí nodem. Pro cmm se vynechává jen
cmm_quicksort (příkazy potřebují reálné predikáty — viz
NOTE_QUICKSORT v tests/test_parser_in.py).
"""

import os, sys

sys.path.insert (0, os.path.dirname (os.path.abspath (__file__)))

import test_parser_in

if __name__ == "__main__" :
   sys.exit (test_parser_in.main (["--lang", "js"] + sys.argv [1 :]))
