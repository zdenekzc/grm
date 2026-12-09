#!/usr/bin/env python3
"""
test_compile_boef.py — zkusí přeložit cmm z /abc/boef naším překladačem C--
a případně s ním přeložit a spustit příklady.

Postup (obdoba cmm/cmm-self.sh z boef, varianta pasm):

  1. zkopíruje z /abc/boef (přepínač --src) adresáře asm, cmm, cminirt, utils
     a tests/examples do _build/boef/,
  2. přeloží naším překladačem C-- (cmm_parser + cmm_comp, výstup C++ přes
     c2cpp) zdroje překladače cmm v pasm variantě (generátor instr-asm.cc +
     instr-pasm.cc nad asm/asmlist; bez llvm-ir.cc — LLVM knihovny — a bez
     cminirt-host.cc, který jako v cmm-self.sh překládá gcc) a zdroje utils
     (conv, str, inf, textio, envio — taky je cmm-self.sh překládá cmm samým),
  3. objekty slinkuje s libpasm.a (make, gcc), cminirt.c a cminirt-host.cc
     (gcc, jak v cmm-self.sh) => _build/boef/cmm.bin; vedle něj symlink
     include -> cmm/include (hlavičky C--, které si překladač hledá sám),
  4. pokud se překladač slinkuje, přeloží a spustí příklady z
     tests/examples: cmm.bin --pasm x.asm p.cc => x.o, gcc -no-pie s cminirt,
     běh; výstup se porovná se vzorem tests/examples/expected/p.txt (není-li
     vzor, musí poslední řádek být "O.K." — quicksort/heapsort s náhodnými
     daty).

Hlavičky: systémové C-- hlavičky jsou v boef/cmm/include (stdio.h, ffi.h,
dlfcn.h, ... psané pro C--). Chybí-li některá hlavička (<iostream>, <vector>,
<functional> — C++ standardní knihovna, kterou cmm/include nemá), je include
přeskočen (tolerate_missing_include). Makra: __cplusplus, __CPARSER__,
__CMM__ (definuje je i boef/cmm.bin), PYTHON_GRM, GRAM_COMPAT (Makefile).

Výstupy: _build/boef/_work/<jméno>.cpp a obj/, binárka _build/boef/cmm.bin,
výstupy příkladů v _output/boef/.
Návratový kód: 0 = vše dobré, 1 = chyba (překlad/slinkování/příklady),
2 = zdroje /abc/boef neexistují.

Spuštění:

    python3 tests/test_compile_boef.py [-v] [--src /abc/boef]
"""

from __future__ import print_function

import os, sys, shutil, argparse, subprocess, filecmp

# ---------------------------------------------------------------------------
# Cesty: testovací soubor leží v tests/, k modulům musíme nahoru.
# grm/ musí být v sys.path PŘED code_base — repo modul, ne stdlib `code`
# (stejné pořadí jako v cmm-example/cmm_run.py).

HERE = os.path.dirname (os.path.abspath (__file__))
ROOT = os.path.abspath (os.path.join (HERE, ".."))
for sub in ["", "grm", "code", "view", "cmm-example"] :
   path = os.path.join (ROOT, sub) if sub else ROOT
   if path not in sys.path :
      sys.path.insert (0, path)

import util   # PyQt5: foreign Qt třídy pro kompilátor (QVariant, ...)
import cmm_comp, c2cpp

# ---------------------------------------------------------------------------

SRC   = "/abc/boef"
BUILD = os.path.join (ROOT, "_build", "boef")    # kopie zdrojů
WORK  = os.path.join (BUILD, "_work")            # vygenerované C++ a objekty
TRANS = os.path.join (WORK, "translate")
OBJ   = os.path.join (WORK, "obj")
EXDIR = os.path.join (WORK, "examples")          # příklady (fáze 4)
OUT   = os.path.join (ROOT, "_output", "boef")   # výstupy pro uživatele

COPY_DIRS = ["asm", "cmm", "cminirt", "utils", os.path.join ("tests", "examples")]

# zdroje překladače: cmm-self.sh SRC = utils + cmm_OBJECTS bez llvm-ir.cc
# a bez cminirt-host.cc (ten překládá gcc)
UTILS_SOURCES = [
   "utils/conv.cc",
   "utils/str.cc",
   "utils/inf.cc",
   "utils/textio.cc",
   "utils/envio.cc",
]

CMM_SOURCES = [
   "cmm/cmm_parser.cpp",
   "cmm/cmm_product.cpp",
   "cmm/cmm_lexer.cpp",
   "cmm/cmm_data.cpp",
   "cmm/cmm_decl.cc",
   "cmm/comp.cc",
   "cmm/cmm-classes.cc",
   "cmm/c2cpp.cc",
   "cmm/c2c.cc",
   "cmm/c2c-cpp.cc",
   "cmm/c2py.cc",
   "cmm/cpp-common.cc",
   "cmm/instr-asm.cc",
   "cmm/instr-pasm.cc",
   "cmm/basic.cc",
   "cmm/dump.cc",
   "cmm/cmm_main.cc",
]

DEFINES = [
   ("__cplusplus", "201103L"),
   ("__CPARSER__", "1"),
   ("__CMM__",     "1"),
   ("PYTHON_GRM",  "1"),
   ("GRAM_COMPAT", "1"),
]

INCLUDE_DIRS = [
   os.path.join ("cmm", "include"),   # systémové hlavičky C-- (vedle cmm.bin)
   "cmm",
   "utils",
   "cminirt",
   "asm",
]

CXX   = os.environ.get ("CXX", "g++")
CC    = os.environ.get ("CC", "gcc")
MAKE  = os.environ.get ("MAKE", "make")
CXXFLAGS = ["-std=c++17", "-w", "-fpermissive"]

# ---------------------------------------------------------------------------

def run (cmd, cwd = None, verbose = False) :
   result = subprocess.run (cmd, cwd = cwd, capture_output = True, text = True)
   if verbose or result.returncode != 0 :
      text = (result.stdout + result.stderr).strip ()
      if text :
         print ("         " + text.replace ("\n", "\n         ") [:2000])
   return result

def first_error (exc) :
   """První užitečná řádka výjimky (LexerException nese soubor:řádek)."""
   text = str (exc)
   lines = [line for line in text.splitlines () if line.strip ()]
   return lines [-1] if lines else repr (exc)

# ---------------------------------------------------------------------------

def copy_sources () :
   """Smaže _build/boef a zkopíruje tam asm, cmm, cminirt, utils, tests/examples."""
   if not os.path.isdir (SRC) :
      print ("SKIP   zdroje nenalezeny:", SRC)
      return False
   if os.path.isdir (BUILD) :
      shutil.rmtree (BUILD)
   for d in COPY_DIRS :
      shutil.copytree (os.path.join (SRC, d), os.path.join (BUILD, d))
   for d in (TRANS, OBJ, EXDIR, OUT) :
      os.makedirs (d, exist_ok = True)
   print ("COPY   %s -> %s" % (SRC, BUILD))
   return True

def translate_one (rel, verbose = False) :
   """Přeloží jeden zdrojový soubor naším překladačem, zapíše C++ do _work."""
   src = os.path.join (BUILD, rel)
   name = os.path.splitext (os.path.basename (rel)) [0]
   dst = os.path.join (TRANS, name + ".cpp")

   compiler = cmm_comp.CmmCustomCompiler ()
   compiler.foreign_modules = [sys.modules [m] for m in sys.modules
      if m.startswith ("PyQt") or m.startswith ("PySide")]
   compiler.extension_modules = [ ]   # bez .t rozšíření (čisté C--)
   for d in INCLUDE_DIRS :
      compiler.addInclDir (os.path.join (BUILD, d))
   # chybí-li systémová hlavička (<iostream>, <vector>, ... nemá je
   # cmm/include), include se přeskočí s varováním
   compiler.tolerate_missing_include = True
   for macro, value in DEFINES :
      compiler.addMacro (macro, value)

   compiler.openFile (src)
   try :
      compiler.compile_program ()
   finally :
      compiler.close ()

   generator = c2cpp.ToCpp ()
   generator.compiler = compiler
   generator.open (dst)
   generator.send_program (compiler.global_scope)
   generator.close ()

   if verbose :
      print ("         %s -> %s (%d bytes)" %
             (rel, dst, os.path.getsize (dst)))

# ---------------------------------------------------------------------------

def translate_all (verbose) :
   """Přeloží všechny zdroje; vrátí seznam (rel, chyba) selhavších."""
   failures = [ ]
   ok = 0
   for rel in UTILS_SOURCES + CMM_SOURCES :
      try :
         translate_one (rel, verbose = verbose)
         ok = ok + 1
         print ("OK     %s" % rel)
      except Exception as exc :
         message = first_error (exc)
         failures.append ((rel, message))
         print ("FAIL   %s" % rel)
         print ("         %s" % message)
         if verbose :
            import traceback
            traceback.print_exc ()
   print ()
   print ("=== přeloženo %d/%d souborů naším překladačem, C++ v %s" %
          (ok, ok + len (failures), TRANS))
   return failures

def build_binary (verbose) :
   """Objekty => _build/boef/cmm.bin; vrací None při selhání, jinak cestu."""
   # 1. knihovna pasm (gcc, jako v Makefile)
   r = run ([MAKE, "-s", "-C", "asm", "libpasm.a"], cwd = BUILD, verbose = verbose)
   if r.returncode != 0 :
      print ("FAIL   make libpasm.a")
      return None
   print ("OK     asm/libpasm.a")

   # 2. vygenerované C++ => objekty (g++)
   objs = [ ]
   for rel in UTILS_SOURCES + CMM_SOURCES :
      name = os.path.splitext (os.path.basename (rel)) [0]
      cpp = os.path.join (TRANS, name + ".cpp")
      if not os.path.isfile (cpp) :
         continue   # nepřeloženo — build stejně nepůjde
      o = os.path.join (OBJ, name + ".o")
      r = run ([CXX] + CXXFLAGS + ["-c", cpp, "-o", o], verbose = verbose)
      if r.returncode != 0 :
         print ("FAIL   g++ %s" % name)
         return None
      objs.append (o)
   print ("OK     g++ objekty (%d)" % len (objs))

   # 3. cminirt-host.cc a cminirt.c překládá gcc (jako v cmm-self.sh)
   host = os.path.join (OBJ, "cminirt-host.o")
   r = run ([CC, "-std=gnu11", "-w", "-x", "c",
             "-I", os.path.join (BUILD, "cmm"),
             "-I", os.path.join (BUILD, "cminirt"),
             "-I", os.path.join (BUILD, "asm"),
             "-c", os.path.join (BUILD, "cmm", "cminirt-host.cc"), "-o", host],
            verbose = verbose)
   if r.returncode != 0 :
      print ("FAIL   gcc cminirt-host.cc")
      return None
   rt = os.path.join (OBJ, "cminirt.o")
   r = run ([CC, "-std=gnu11", "-w",
             "-I", os.path.join (BUILD, "cminirt"),
             "-c", os.path.join (BUILD, "cminirt", "cminirt.c"), "-o", rt],
            verbose = verbose)
   if r.returncode != 0 :
      print ("FAIL   gcc cminirt.c")
      return None
   print ("OK     gcc cminirt-host.o, cminirt.o")

   # 4. link: cmm.bin + symlink include (hlavičky vedle binárky)
   exe = os.path.join (BUILD, "cmm.bin")
   r = run ([CXX, "-g"] + objs + [host, rt,
             os.path.join (BUILD, "asm", "libpasm.a"),
             "-lffi", "-ldl", "-lm", "-rdynamic", "-o", exe],
            verbose = verbose)
   if r.returncode != 0 :
      print ("FAIL   link cmm.bin")
      return None
   link = os.path.join (BUILD, "include")
   if not os.path.islink (link) :
      os.symlink (os.path.join ("cmm", "include"), link)
   print ("OK     %s (+ include -> cmm/include)" % exe)
   return exe

# ---------------------------------------------------------------------------

def example_list () :
   """Příklady tests/examples/*.cc (adresář multi se vynechá)."""
   ex = os.path.join (BUILD, "tests", "examples")
   return sorted (f [:-3] for f in os.listdir (ex) if f.endswith (".cc"))

def run_examples (exe, verbose) :
   """Přeloží a spustí příklady s vytvořeným překladačem; porovná se vzorem."""
   ex = os.path.join (BUILD, "tests", "examples")
   exp = os.path.join (ex, "expected")
   rt = os.path.join (OBJ, "cminirt.o")
   ok, fail = 0, 0
   for name in example_list () :
      base = os.path.join (EXDIR, name)
      asm = base + ".asm"
      r = run ([exe, "--pasm", asm, os.path.join (ex, name + ".cc")],
               verbose = verbose)
      obj = base + ".o"
      if r.returncode != 0 or not os.path.isfile (obj) :
         fail = fail + 1
         print ("FAIL   %s (cmm.bin --pasm)" % name)
         with open (os.path.join (OUT, name + ".cmm.log"), "w") as f :
            f.write (r.stdout + r.stderr)
         continue
      bin = base + ".bin"
      r = run ([CC, "-no-pie", obj, rt, "-o", bin, "-lm"], verbose = verbose)
      if r.returncode != 0 :
         fail = fail + 1
         print ("FAIL   %s (gcc link)" % name)
         with open (os.path.join (OUT, name + ".gcc.log"), "w") as f :
            f.write (r.stdout + r.stderr)
         continue
      try :
         r = subprocess.run ([ "./" + name + ".bin" ], cwd = EXDIR,
                             capture_output = True, text = True, timeout = 30)
         output = r.stdout + r.stderr
      except subprocess.TimeoutExpired as t :
         output = (t.stdout or "") + (t.stderr or "")
      lines = [l for l in output.splitlines ()
               if not l.startswith ("main returned")]
      out_file = os.path.join (OUT, name + ".out.txt")
      with open (out_file, "w") as f :
         f.write (output)
      expected = os.path.join (exp, name + ".txt")
      if os.path.isfile (expected) :
         same = filecmp.cmp (out_file, expected, shallow = False)
      else :
         same = bool (lines) and lines [-1].strip () == "O.K."
      if same :
         ok = ok + 1
         print ("OK     %s (příklad)" % name)
      else :
         fail = fail + 1
         print ("FAIL   %s (výstup se liší od vzoru)" % name)
         if verbose :
            print ("         výstup: %s" % " | ".join (lines [-3 :]))
   print ()
   print ("=== příklady: %d OK, %d FAIL (výstupy v %s)" % (ok, fail, OUT))
   return fail

# ---------------------------------------------------------------------------

def main () :
   global SRC
   parser = argparse.ArgumentParser (
      description = "Přeloží cmm z boef (pasm varianta) naším překladačem C-- "
                    "a případně s ním přeloží a spustí příklady.")
   parser.add_argument ("--src", default = SRC, help = "zdrojový adresář boef")
   parser.add_argument ("-v", "--verbose", action = "store_true",
                        help = "podrobnější výpis (i chyby nízkoúrovňových kroků)")
   opts = parser.parse_args ()
   SRC = opts.src

   if not copy_sources () :
      return 2

   failures = translate_all (opts.verbose)
   exe = None
   if not failures :
      exe = build_binary (opts.verbose)

   if exe is None :
      if failures :
         print ("=== překladač nelze sestavit — viz první chyby výše; "
                "fáze slinkování a příkladů se přeskočí")
      return 1

   bad = run_examples (exe, opts.verbose)
   return 1 if bad else 0

if __name__ == "__main__" :
   sys.exit (main ())
