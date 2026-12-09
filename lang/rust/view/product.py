#!/usr/bin/env python3
# product.py - obsah AST jako text pro Parser output v rust-view.
#
# Zdroj prelozi cmm parserem s REALNYMI predikaty
# (cmm-example/cmm_comp.py: CmmCustomCompiler - is_expression, ...) a vysledek
# vypise produktem cmm-example/cmm_product.py (cproduct) - temer zdrojovy text.
# To je stejna cesta jako v lang/vala/view/product.py; in-process parse
# v rust-view pouziva generovany Rust parser se stuby predikatu.

import os, sys

work_dir = os.path.abspath (sys.path [0])                  # lang/rust/view
root = os.path.dirname (os.path.dirname (os.path.dirname (work_dir)))

sys.path.insert (1, os.path.join (root, "view"))   # util
sys.path.insert (2, os.path.join (root, "code"))
sys.path.insert (3, os.path.join (root, "grm"))
sys.path.insert (4, os.path.join (root, "cmm-example"))

import io, contextlib

# cmm_llvm / cmm_generate pri importu pisou "missing llvmlite" na stdout;
# v Parser output tabu je nechceme
_discard = io.StringIO ()
with contextlib.redirect_stdout (_discard) :
   import cmm_comp, cmm_product, cmm_set, cmm_llvm, cmm_generate
   import util   # PyQt5: foreign Qt tridy pro kompilator (QVariant, ...)

foreign_modules = [ ]
for m in sys.modules :
   if m.startswith ("PyQt") or m.startswith ("PySide") :
      foreign_modules.append (sys.modules [m])

if len (sys.argv) != 2 :
   sys.exit ("usage: product.py <source.cc>")

compiler = cmm_comp.CmmCustomCompiler ()
compiler.foreign_modules = foreign_modules
compiler.extension_modules = [ sys.modules ["cmm_set"],
                               sys.modules ["cmm_llvm"],
                               sys.modules ["cmm_generate"] ]
# stub hlavicky (stdio.h, ...) pro #include v C-- zdrojacich
compiler.addInclDir (os.path.join (root, "cmm-example", "include"))
compiler.openFile (sys.argv [1])
compiler.compile_program ()
compiler.close ()

product = cmm_product.Product ()
product.openString ()   # vystup do retezce (Output.openString/closeString)
product.send_declaration_list (compiler.global_scope)
print (product.closeString (), end = "")
