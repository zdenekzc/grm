#!/usr/bin/env python
"""
view-ev3.py — PyQt IDE pro EV3 Pascal, postavená na sdíleném frameworku
view/view.py (taby editoru, Project/Classes/Tree vlevo, Info panel dole).

Menu E&V3:

    Compile EV3 Pascal (F5)  přeloží otevřený .pas in-process přes
                             ev3pas_comp (parser + sémantika), Instructions
                             (instrukční listing + .rbf bajty) a ev3p2c
                             (C++ produkt); výstupy do lang/_build/pascal-ev3/,
                             a .cpp se otevřou v editoru, Classes/Tree
                             dostanou symbolové tabulky (step, a, b, c, timer)
    Examples                 examples/example.pas

Spuštění (make view):  python3 view/view-ev3.py

Předloha je gibbon Qt view (/abc/gibbon/view/ev3/view.py, snímek
docs/pictures/ev3.png); tady se listing skládá stejně, jen bez editor
sections (fallback) — hlavičky skládá assemble_listing () na svá místa.
"""

import sys, os, re, io
from contextlib import redirect_stdout

# view-ev3.py lives in lang/pascal/ev3/view/, the shared IDE modules in
# <root>/view, the compiler runtime in <root>/code and the grammar plugin
# in <root>/grm; the EV3 compiler modules (ev3pas_comp, ev3p2c) one level up.
here = os.path.dirname (os.path.abspath (__file__))
ev3_dir = os.path.dirname (here)
root = os.path.abspath (os.path.join (ev3_dir, "..", "..", ".."))
for local_dir in [ os.path.join (root, "view"),
                   os.path.join (root, "code"),
                   os.path.join (root, "grm"),
                   ev3_dir ] :
    if local_dir not in sys.path :
       sys.path.insert (1, local_dir)

from PyQt5.QtCore import *
from PyQt5.QtGui import *
from PyQt5.QtWidgets import *

from util import findIcon, opts
from view import ViewWindow

# --------------------------------------------------------------------------

def assemble_listing (listing, proc_names) :
    """Standalone fallback: Instructions píše hlavičky (put_bytes na
    goto pozice) bez editoru sections sekvenčně na konec listingu.
    Tady je složí na svá místa jako v gibbon view:

      - hlavička programu (header:, program size:, …) nahoru,
      - hlavičky objektů (offset to instruction:, …, parameters:) za
        řádky "proc <name>" (rezervované prázdné řádky pod nimi se
        seberou, poslední putEol nechá jeden prázdný řádek),
      - byte dump programu zůstává na konci,
      - stray bajty z patchů skoků (v gibbonu put v místě instrukce)
        se zahodí.
    """
    lines = listing.split ("\n")
    while lines and lines [-1].strip () == "" :  # split artefakt za EOL
        lines.pop ()
    labels = ("header:", "program size:", "bytecode version:",
              "number of objects:", "global bytes:",
              "offset to instruction:", "object id / trigger count:",
              "local bytes:", "parameters:")
    end = len (lines)
    while end > 0 and (lines [end - 1].startswith (labels) or
                       " | " in lines [end - 1]) :
        end = end - 1
    tail, body = lines [end:], lines [:end]

    # stray patch bytey na konci těla (hexa bytey bez offsetu a mnemonicu)
    while body and re.match (r"^[\s0-9a-f]*$", body [-1]) :
        body.pop ()

    module_labels = ("header:", "program size:", "bytecode version:",
                     "number of objects:", "global bytes:")
    head = [l for l in tail if l.startswith (module_labels)]
    proc_tail = [l for l in tail if l.startswith (labels)]
    proc_tail = [l for l in proc_tail if not l.startswith (module_labels)]
    dump = [l for l in tail if " | " in l]

    # main má 3 řádky hlavičky, každá procedura 4 (s parameters:)
    main_head = proc_tail [:3]
    rest = proc_tail [3:]
    group = { "main" : main_head }
    for k in range (len (proc_names)) :
        group [proc_names [k]] = rest [4*k : 4*k + 4]

    # 5 rezervovaných prázdných řádků → hlavička programu
    start = 0
    while start < len (body) and body [start].strip () == "" :
        start = start + 1
    out = head + [""] + body [start:]

    result = [ ]
    k = 0
    while k < len (out) :
        line = out [k]
        result.append (line)
        if line.startswith ("proc ") :
            result.extend (group.get (line [5:].strip (), [ ]))
            k = k + 1
            blanks = 0
            while k < len (out) and out [k].strip () == "" :
                blanks = blanks + 1
                k = k + 1
            if blanks > 0 :            # putEol za poslední hlavičkou
                result.append ("")
            continue
        k = k + 1

    if dump :
        result.extend ([""] + dump)
    return "\n".join (result)

# --------------------------------------------------------------------------

class Ev3Window (ViewWindow) :

   def __init__ (self, parent) :
       super (Ev3Window, self).__init__ (parent)

       # Info panel (Project → make) pracuje z adresáře lang/pascal/ev3
       self.info.work_dir = ev3_dir

       # EV3 menu — mezi &Examples a &Tools (jako v gibbon view.py)
       ev3Menu = self.addTopMenu ("E&V3")
       self.menuBar ().insertAction (self.toolsMenu.menuAction (),
                                     ev3Menu.menuAction ())

       act = QAction ("&Compile EV3 Pascal", self)
       act.setShortcut ("F5")
       act.setIcon (findIcon ("run-build"))
       act.triggered.connect (self.compile_ev3)
       ev3Menu.addAction (act)

       ev3Menu.addSeparator ()

       examplesMenu = ev3Menu.addMenu ("&Examples")
       for title, rel in [
            ("Example (Step procedure, .rbf)", "examples/example.pas"),
            ("EV3 grammar (ev3pas.g)",         "ev3pas.g"),
            ("Instruction listing (example)",  "../../_build/pascal-ev3/example_instr.txt"),
       ] :
           act = QAction (title, self)
           act.triggered.connect (lambda checked = False, f = rel :
                                   self.loadEv3File (f))
           examplesMenu.addAction (act)

   def loadEv3File (self, rel) :
       "Open an EV3 example/grammar file relative to lang/pascal/ev3."
       fileName = os.path.join (ev3_dir, rel)
       self.loadFile (fileName)
       self.ensureProject (fileName)

   def outputFileName (self, fileName, extension = "") :
      """Compiler outputs share lang/_build/pascal-ev3 (not source dirs)."""
      fileName = os.path.basename (fileName)
      if extension != "" :
         fileName, ext = os.path.splitext (fileName)
         if fileName.find ('-') >= 0 and extension.startswith ('_') :
            extension = extension.replace ('_', '-')
         fileName = fileName + extension
      fileName = os.path.abspath (os.path.join (ev3_dir, "..", "_build",
                                                "pascal-ev3", fileName))
      self.createDir (fileName)
      return fileName

   # -----------------------------------------------------------------------

   def compile_ev3 (self) :
       """Compile the current .pas file: instruction listing, .rbf bytes
       and the ev3p2c C++ product land in lang/_build/pascal-ev3/,
       .cpp open in editor tabs, symbol tables go to Classes/Tree."""
       editor = self.getEditor ()
       if editor == None :
          print ("no editor")
          return
       fileName = editor.getFileName ()
       if fileName == "" or not fileName.lower ().endswith (".pas") :
          print ("not a .pas file:", fileName)
          return

       try :
          # cmdlib při importu tiskne "import usb failed" — do Info panelu
          # ho nenecháme
          with redirect_stdout (io.StringIO ()) :
             from lexer import LexerException
             from ev3pas_comp import Compiler, Instructions
             from ev3p2c import P2C
       except ImportError as e :
          print ("ev3 compiler not loaded:", e)
          print ("run make first — it generates ev3pas_parser.py from ev3pas.g")
          return

       self.checkModifiedOnDisk (editor)
       source = str (editor.toPlainText ())
       base = os.path.splitext (os.path.basename (fileName)) [0]

       instr_path = self.outputFileName (fileName, "_instr.txt")
       rbf_path   = self.outputFileName (fileName, ".rbf")
       cpp_path   = self.outputFileName (fileName, "_p2c.cpp")

       self.info.clearOutput ()
       print ("RUN: compile " + base + ".pas (ev3pas_comp)")

       try :
           compiler = Compiler ()
           compiler.pascal = True
           compiler.openString (source)
           result = compiler.parse_module_decl ()
           print ("parser O.K.")

           # instruction listing + .rbf bajty
           # (code_module_decl echoje byte dump na stdout — potlač,
           #  listing ho má v sobě)
           instr = Instructions ()
           instr.openString ()
           with redirect_stdout (io.StringIO ()) :
              instr.code_module_decl (result)
           listing = assemble_listing (instr.closeString (),
                    [getattr (obj, "item_name", getattr (obj, "name", ""))
                     for obj in instr.objects])
           prog = getattr (instr, "program", None)
           rbf = len (prog) if prog else 0
           with open (instr_path, "w") as f :
               f.write (listing)
           if prog :
              with open (rbf_path, "wb") as f :
                  f.write (bytes (prog))
           print ("instructions O.K. — " + os.path.basename (rbf_path) +
                  " (%d bytes)" % rbf)

           # C++ produkt (ev3p2c, jako v gibbon pluginu)
           product = P2C ()
           product.openString ()
           product.send_module_decl (result)
           cpp = product.closeString ()
           with open (cpp_path, "w") as f :
               f.write (cpp)
           print ("p2c O.K.")
       except (LexerException, IOError) as e :
           print (str (e))
           return
       except Exception as e :
           print ("error: " + str (e))
           return

       # zobraz generované soubory (listing poslední = aktuální tab)
       self.loadFile (cpp_path, reloadFile = True)
       self.loadFile (instr_path, reloadFile = True)

       # projektový strom: zdroj jako root, generované soubory připojené
       self.ensureProject (fileName)
       self.joinProject (instr_path)
       self.joinProject (cpp_path)

       # Classes: identifikátory (step, a, b, c, timer), Tree: compiler data
       self.showClasses (compiler.global_scope)
       self.displayCompilerData (editor, compiler.global_scope)
       self.addNavigatorData (editor, compiler.global_scope)

# --------------------------------------------------------------------------

app = None
win = None

def main () :
    global app, win

    app = QApplication (sys.argv)

    app.setStyleSheet ("QTabBar::tab:selected {color: blue }"
                       "QWidget {font-size: 12pt}"
                       "Editor {font-family: \"Luxi Mono\" ; font-size: 14pt}"
                       )

    win = Ev3Window (None)
    win.show ()

    # Redirect stdout/stderr into the bottom Info panel (also keeps
    # original stream).
    if not opts.no_redirect :
       win.info.redirectOutput ()

    win.loadFile (os.path.join (ev3_dir, "examples", "example.pas"))

    app.exec_ ()

    if not opts.no_redirect :
       win.info.stopRedirect ()

if __name__ == "__main__" :
   main ()

# --------------------------------------------------------------------------

# kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
