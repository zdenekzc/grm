#!/usr/bin/env python3
"""
test_compile_cecko_gram.py — zkusí přeložit parser generator gram z /abc/cecko
naším překladačem C-- a případně s ním zpracovat gramatiky cmm.g a pas.g.

Postup (obdoba cecko/gram/Makefile a gram/tests/run.sh):

  1. zkopíruje z /abc/cecko adresář gram do _build/cecko/gram a gramatiky
     cmm/cmm.g a pas/pas.g do _build/cecko/cmm/ a _build/cecko/pas/
     (tests/run.sh očekává ../../cmm/cmm.g a ../../pas/pas.g vedle gram),
  2. přeloží naším překladačem C-- (cmm_parser + cmm_comp, výstup C++ přes
     c2cpp) zdrojové soubory gramu (gram_gpp_OBJECTS z gram/Makefile:
     conv, str, inf, textio, envio, description, gram_code, gram_data,
     gram_lexer, gram_parser, gram_scan, gram_decl, grammar, parsing,
     product, properties, gram_main),
  3. objekty slinkuje g++ => _build/cecko/gram.bin,
  4. pokud se generátor slinkuje, zpracuje s ním gramatiky cmm.g a pas.g —
     sh tests/run.sh <náš gram.bin>: výstupy se porovnají s referenčním
     gram-gpp.bin přeloženým g++ (make -C gram gram-gpp.bin); nelze-li
     referenci sestavit, jen se spustí náš generátor a kontroluje se
     návratový kod a vzniklé soubory.

Hlavičky: gram je kompilovaný g++ i cparserem; systémové hlavičky fourneme
náhradní (generují se do _work/compat; základ je sada z test_compile_cmini,
doplňky viz níže). Exotické includes v inf.cc (<bfd.h>, <stacktrace>, ...)
jsou pod #ifdef USE_* a nedefinují se. Chybí-li hlavička, include se
přeskočí (tolerate_missing_include).

Známé omezení našeho překladače obcházené v náhradních hlavičkách
(vlastní hlavičky cecka/gramu se měnit nedají):
  - parametr typu ukazatel na funkci `int (* f) (const void *, ...)` náš
    parsuje jako volání -> v hlavičkách se deklaruje přes typedef,
  - samotné `unsigned` (srand, sleep) -> `unsigned int`,
  - `struct tm` (elaborovaný tag) -> `class tm;`.

Výstupy: _build/cecko/_work/<jméno>.cpp a obj/, binárka _build/cecko/gram.bin,
výstupy generátoru v _build/cecko/_work/gram-{cmm,pas}/.
Návratový kód: 0 = vše dobré, 1 = chyba, 2 = zdroje /abc/cecko neexistují.

Spuštění:

    python3 tests/test_compile_cecko_gram.py [-v] [--src /abc/cecko]
"""

from __future__ import print_function

import os, sys, shutil, argparse, subprocess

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

sys.path.insert (0, HERE)
import test_compile_cmini   # jen kvůli sadě náhradních hlaviček

# ---------------------------------------------------------------------------

SRC   = "/abc/cecko"
BUILD = os.path.join (ROOT, "_build", "cecko")   # kopie zdrojů
WORK  = os.path.join (BUILD, "_work")            # vygenerované C++ a objekty
TRANS = os.path.join (WORK, "translate")
OBJ   = os.path.join (WORK, "obj")
COMPAT = os.path.join (WORK, "compat")           # náhradní hlavičky
GRAM_TESTS = os.path.join (WORK, "gram-tests")   # výstupy generátoru

COPY_DIRS  = ["gram"]
COPY_FILES = [("cmm", "cmm.g"), ("pas", "pas.g")]

# gram_gpp_OBJECTS z gram/Makefile
GRAM_SOURCES = [
   "gram/conv.cc",
   "gram/str.cc",
   "gram/inf.cc",
   "gram/textio.cc",
   "gram/envio.cc",
   "gram/description.cc",
   "gram/gram_code.cc",
   "gram/gram_data.cc",
   "gram/gram_lexer.cc",
   "gram/gram_parser.cc",
   "gram/gram_scan.cc",
   "gram/gram_decl.cc",
   "gram/grammar.cc",
   "gram/parsing.cc",
   "gram/product.cc",
   "gram/properties.cc",
   "gram/gram_main.cc",
]

DEFINES = [
   ("__cplusplus", "201103L"),
   ("__CMM__",     "1"),
]

INCLUDE_DIRS = [
   "compat",        # náhradní systémové hlavičky (naše)
   "gram",          # vlastní hlavičky gramu (str.h, textio.h, ...)
]

CXX  = os.environ.get ("CXX", "g++")
CC   = os.environ.get ("CC", "gcc")
MAKE = os.environ.get ("MAKE", "make")
CXXFLAGS = ["-std=c++17", "-w", "-fpermissive"]

# ---------------------------------------------------------------------------
# Náhradní hlavičky: základ ze test_compile_cmini + opravy konstrukcí,
# které náš překladač neumí (viz docstring). Vrací dict jmeno -> obsah.

def compat_headers () :
   base = test_compile_cmini.COMPAT_BASE
   old = """void qsort (void * base, unsigned long n, unsigned long size,
            int (* compar) (const void *, const void *));
void * bsearch (const void * key, const void * base, unsigned long n,
                unsigned long size, int (* compar) (const void *, const void *));"""
   new = """typedef int (* cmm_compar_fn) (const void * a, const void * b);
void qsort (void * base, unsigned long n, unsigned long size, cmm_compar_fn compar);
void * bsearch (const void * key, const void * base, unsigned long n,
                unsigned long size, cmm_compar_fn compar);"""
   if old in base :
      base = base.replace (old, new)
   base = base.replace ("int atexit (void (* f) (void));",
                        "typedef void (* cmm_atexit_fn) (void);\nint atexit (cmm_atexit_fn f);")
   base = base.replace ("void srand (unsigned seed);", "void srand (unsigned int seed);")
   base = base.replace ("unsigned sleep (unsigned seconds);",
                        "unsigned int sleep (unsigned int seconds);")
   base = base.replace ("struct tm;\nstruct tm * localtime (const time_t * t);",
                        "class tm;\ntm * localtime (const time_t * t);")
   headers = dict (test_compile_cmini.COMPAT_HEADERS)
   headers ["cmm_compat.h"] = base
   headers ["malloc.h"] = '#include "cmm_compat.h"\n'
   headers ["climits"] = '#include "cmm_compat.h"\n'
   headers ["csetjmp"] = '#include "cmm_compat.h"\n'
   headers ["linux/limits.h"] = ('#include "../cmm_compat.h"\n'
                                 '#define PATH_MAX 4096\n#define NAME_MAX 255\n')
   return headers

def write_compat_headers () :
   os.makedirs (COMPAT, exist_ok = True)
   for name, text in compat_headers ().items () :
      path = os.path.join (COMPAT, name)
      os.makedirs (os.path.dirname (path), exist_ok = True)
      with open (path, "w") as f :
         f.write (text)
   print ("COMPAT náhradní hlavičky v %s" % COMPAT)

# ---------------------------------------------------------------------------

def run (cmd, cwd = None, verbose = False) :
   result = subprocess.run (cmd, cwd = cwd, capture_output = True, text = True)
   if verbose or result.returncode != 0 :
      text = (result.stdout + result.stderr).strip ()
      if text :
         print ("         " + text.replace ("\n", "\n         ") [:2000])
   return result

def first_error (exc) :
   text = str (exc)
   lines = [line for line in text.splitlines () if line.strip ()]
   return lines [-1] if lines else repr (exc)

# ---------------------------------------------------------------------------

def copy_sources () :
   """Zkopíruje gram a gramatiky cmm.g, pas.g do _build/cecko."""
   if not os.path.isdir (SRC) :
      print ("SKIP   zdroje nenalezeny:", SRC)
      return False
   if os.path.isdir (BUILD) :
      shutil.rmtree (BUILD)
   for d in COPY_DIRS :
      shutil.copytree (os.path.join (SRC, d), os.path.join (BUILD, d))
   for sub, name in COPY_FILES :
      src = os.path.join (SRC, sub, name)
      dst = os.path.join (BUILD, sub, name)
      os.makedirs (os.path.dirname (dst), exist_ok = True)
      shutil.copyfile (src, dst)
   for d in (TRANS, OBJ, GRAM_TESTS) :
      os.makedirs (d, exist_ok = True)
   print ("COPY   %s -> %s (gram, cmm/cmm.g, pas/pas.g)" % (SRC, BUILD))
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
      if d == "compat" :
         compiler.addInclDir (COMPAT)
      else :
         compiler.addInclDir (os.path.join (BUILD, d))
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

def translate_all (verbose) :
   failures = [ ]
   ok = 0
   for rel in GRAM_SOURCES :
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
   """Objekty => _build/cecko/gram.bin; vrací None při selhání."""
   objs = [ ]
   for rel in GRAM_SOURCES :
      name = os.path.splitext (os.path.basename (rel)) [0]
      cpp = os.path.join (TRANS, name + ".cpp")
      if not os.path.isfile (cpp) :
         continue
      o = os.path.join (OBJ, name + ".o")
      r = run ([CXX] + CXXFLAGS + ["-c", cpp, "-o", o], verbose = verbose)
      if r.returncode != 0 :
         print ("FAIL   g++ %s" % name)
         return None
      objs.append (o)
   print ("OK     g++ objekty (%d)" % len (objs))

   exe = os.path.join (BUILD, "gram.bin")
   r = run ([CXX, "-g"] + objs + ["-o", exe], verbose = verbose)
   if r.returncode != 0 :
      print ("FAIL   link gram.bin")
      return None
   print ("OK     %s" % exe)
   return exe

# ---------------------------------------------------------------------------

def grammar_dir (name) :
   return os.path.join (BUILD, name)

def gen_direct (exe, name, verbose) :
   """Spustí generátor na jednu gramatiku; vrací (rc, počet souborů)."""
   out = os.path.join (GRAM_TESTS, name)
   if os.path.isdir (out) :
      shutil.rmtree (out)
   os.makedirs (out)
   cmd = [exe, "input_dir=" + grammar_dir (name), "output_dir=.", name + ".g"]
   r = run (cmd, cwd = out, verbose = verbose)
   files = len (os.listdir (out))
   return r.returncode, files

def test_grammars (exe, verbose) :
   """Fáze 4: cmm.g a pas.g přes tests/run.sh (s referencí) nebo přímo."""
   ref = os.path.join (BUILD, "gram", "gram-gpp.bin")
   have_ref = os.path.isfile (ref)
   if not have_ref :
      r = run ([MAKE, "-s", "-C", "gram", "gram-gpp.bin"], cwd = BUILD,
               verbose = verbose)
      have_ref = r.returncode == 0 and os.path.isfile (ref)
   if have_ref :
      print ("OK    referencni gram-gpp.bin (g++)")
      env = dict (os.environ)
      env ["GRAM_OUTPUT"] = GRAM_TESTS
      r = subprocess.run (["sh", "tests/run.sh", exe], cwd = os.path.join (BUILD, "gram"),
                          capture_output = True, text = True, env = env)
      print (r.stdout.strip ())
      if r.stderr.strip () :
         print (r.stderr.strip () [:2000])
      return r.returncode
   else :
      print ("      referencni gram-gpp.bin nelze sestavit — jen přímé spuštění")
      fail = 0
      for name in ("cmm", "pas") :
         rc, files = gen_direct (exe, name, verbose)
         if rc == 0 and files > 0 :
            print ("ok    %s.g (%d souborů, bez porovnání s referencí)" % (name, files))
         else :
            print ("FAIL  %s.g (rc=%d)" % (name, rc))
            fail = 1
      return fail

# ---------------------------------------------------------------------------

def main () :
   global SRC
   parser = argparse.ArgumentParser (
      description = "Přeloží parser generator gram (cecko) naším překladačem C-- "
                    "a případně s ním zpracuje cmm.g a pas.g.")
   parser.add_argument ("--src", default = SRC, help = "zdrojový adresář cecko")
   parser.add_argument ("-v", "--verbose", action = "store_true",
                        help = "podrobnější výpis")
   opts = parser.parse_args ()
   SRC = opts.src

   if not copy_sources () :
      return 2
   write_compat_headers ()

   failures = translate_all (opts.verbose)
   exe = None
   if not failures :
      exe = build_binary (opts.verbose)

   if exe is None :
      if failures :
         print ("=== generátor nelze sestavit — viz první chyby výše; "
                "fáze s gramatikami se přeskočí")
      return 1

   return test_grammars (exe, opts.verbose)

if __name__ == "__main__" :
   sys.exit (main ())
