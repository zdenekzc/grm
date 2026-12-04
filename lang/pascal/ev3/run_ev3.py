#!/usr/bin/env python3
"""
run_ev3.py — přeloží EV3 Pascal zdroj na instrukční listing a .rbf.

Použití: python3 run_ev3.py <source.pas>

Výstupy (v aktuálním adresáři; make run přepne do lang/_build/pascal-ev3/):
  <base>_instr.txt  instruction listing (opcodes EV3 VM)
  <base>.rbf        bajty programu pro Lego EV3 (header "LEGO")
  <base>_p2c.cpp    C++ verze přes ev3p2c.py (jako v gibbon pluginu)

Compiler (ev3pas_comp.py) parsuje a staví symbolové tabulky, Instructions
(ve stejném souboru) generuje bytecode — self.program je kompletní .rbf
obsah. V gibbonu sections (QTextCursor) dodávalo editační prostředí; bez
něj listing jde jen do souboru a bajty se skládají stejně (fallback v
ev3pas_comp.py).
"""

import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "code"))
sys.path.insert(0, HERE)

from ev3pas_parser import *
from ev3pas_comp import Compiler, Instructions
from ev3p2c import P2C


def main() :
    if len(sys.argv) < 2 :
        sys.exit("usage: run_ev3.py <source.pas>")
    source = sys.argv[1]
    base = os.path.splitext(os.path.basename(source))[0]

    compiler = Compiler()
    compiler.pascal = True
    compiler.openFile(source)
    result = compiler.parse_module_decl()
    print("parsed OK")

    # instruction listing
    instr_name = base + "_instr.txt"
    instr = Instructions()
    instr.openFile(instr_name)
    instr.code_module_decl(result)
    instr.close()
    print("%s written" % instr_name)

    # .rbf bajty
    prog = getattr(instr, "program", None)
    if prog :
        rbf_name = base + ".rbf"
        with open(rbf_name, "wb") as f :
            f.write(bytes(prog))
        print("%s written (%d bytes)" % (rbf_name, len(prog)))

    # C++ verze (ev3p2c)
    cpp_name = base + "_p2c.cpp"
    product = P2C()
    product.openFile(cpp_name)
    product.send_module_decl(result)
    product.close()
    print("%s written" % cpp_name)
    return 0


if __name__ == "__main__" :
    sys.exit(main())
