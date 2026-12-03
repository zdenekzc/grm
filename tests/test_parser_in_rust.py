#!/usr/bin/env python3
"""
test_parser_in_rust.py — rust balíček (wrapper nad tests/test_parser_in.py)

Vytvoří _output/parser_in_rust/: vygenerované parsery a products
(cparser/cproduct s rust = True) pro pas.g i cmm.g, runtime
lang/rust/textio.rs (v balíčku lexer.rs), crate root <name>_main.rs,
testovací data a run.sh, který vše přeloží rustcem a spustí. Pro cmm
se vynechává jen cmm_quicksort (příkazy potřebují reálné predikáty —
viz NOTE_QUICKSORT v tests/test_parser_in.py).
"""

import os, sys

sys.path.insert (0, os.path.dirname (os.path.abspath (__file__)))

import test_parser_in

if __name__ == "__main__" :
   sys.exit (test_parser_in.main (["--lang", "rust"] + sys.argv [1 :]))
