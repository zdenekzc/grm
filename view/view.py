#!/usr/bin/env python

import sys, os, importlib, subprocess, shutil

from PyQt5.QtCore import *
from PyQt5.QtGui import *
from PyQt5.QtWidgets import *

from util import *

# work_dir = os.getcwd ()
work_dir = os.path.abspath (sys.path [0])
# The application lives in view/, the shared modules one level up.
module_dirs = [ os.path.join ("..", "code"),
                os.path.join ("..", "grm"),
                os.path.join ("..", "cmm-example") ]

for local_dir in module_dirs :
    sys.path.insert (1, os.path.join (work_dir, local_dir)) # Debian 10, Python 2

from input import fileNameToIndex

from edit import Editor, FindBox, Bookmark
from grep import GrepDialog
# from tools import middleMenuItems, MenuItem
from tree import Tree, TreeItem, branchContinue, pythonOutlineInto
from window import MainWindow

# --------------------------------------------------------------------------

def _shell_quote (s) :
   "Single-quote a string for /bin/sh (paths may contain spaces)."
   return "'" + s.replace ("'", "'\\''") + "'"

# --------------------------------------------------------------------------

class ViewWindow (MainWindow):

   def __init__ (self, parent) :
       super (ViewWindow, self).__init__ (parent)

       # Menu commands run from the project root: the example paths in
       # tools.ini are relative to it, even when the IDE is started from
       # view/ (path on sys.path [0] is the view/ directory itself).
       self.info.work_dir = os.path.dirname (os.path.abspath (sys.path [0]))

       self.grep_dialog = GrepDialog (self)

       # compiler scope shown in the Classes / Tree tabs (set by
       # displayCompilerData after a compilation)
       self.compiler_data = None

       # env.py (CodePlugin) interface state
       self.current_mod = None    # extra plugin parameter
       self.project_files = { }   # fileName -> project tree node
       self.currentProject = None
       self.last_python = ""
       self.last_cpp = ""
       self.last_scope = None

       # resizeMainWindow (self)

       # project menu

       self.runMenu = self.addTopMenu ("&Project")
       # self.runMenu.aboutToShow.connect (lambda: menuItemsByExtension (self, self.runMenu))
       menu = self.runMenu

       act = QAction ("Configure", self)
       act.setIcon (findIcon ("run-build-configure"))
       act.triggered.connect (self.configure)
       menu.addAction (act)

       act = QAction ("&Build", self)
       act.setIcon (findIcon ("run-build"))
       act.triggered.connect (self.build)
       menu.addAction (act)

       act = QAction ("&Make", self)
       # act.setShortcut ("F7")
       act.triggered.connect (self.make)
       menu.addAction (act)

       act = QAction ("&Run", self)
       # act.setShortcut ("F8")
       act.setIcon (findIcon ("system-run"))
       act.triggered.connect (self.run)
       menu.addAction (act)

       act = QAction ("&Debug", self)
       # act.setShortcut ("F9")
       act.setIcon (findIcon ("debug-step-into"))
       act.triggered.connect (self.debug)
       menu.addAction (act)

       act = QAction ("Install", self)
       act.setIcon (findIcon ("run-build-install"))
       act.triggered.connect (self.install)
       menu.addAction (act)

       act = QAction ("Clean", self)
       act.setIcon (findIcon ("run-build-clean"))
       act.triggered.connect (self.clean)
       menu.addAction (act)

       # act = QAction ("Run C++", self)
       # act.setIcon (findIcon ("text-x-c++src"))
       # act.setShortcut ("F8")
       # act.triggered.connect (self.run_cpp)
       # menu.addAction (act)

       # act = QAction ("Debug C++", self)
       # act.setIcon (findIcon ("kbugbuster"))
       # act.triggered.connect (self.debug_cpp)
       # menu.addAction (act)

       menu.addSeparator ()

       act = QAction ("Run &T File", self)
       act.setIcon (findIcon ("text-x-script"))
       act.setShortcut ("F9")
       act.triggered.connect (self.run_t_file)
       menu.addAction (act)

       act = QAction ("Run C-- File using Cmm &Generate (iced-x86)", self)
       act.setIcon (findIcon ("text-x-c++src"))
       act.setShortcut ("F10")
       act.triggered.connect (lambda checked = False :
                              self.run_cpp_file_cmm ("--iced"))
       menu.addAction (act)

       act = QAction ("Run C-- File using Cmm &LLVM IR", self)
       act.setIcon (findIcon ("text-x-c++src"))
       act.setShortcut ("F11")
       act.triggered.connect (lambda checked = False :
                              self.run_cpp_file_cmm ("--llvm"))
       menu.addAction (act)

       menu.addSeparator ()

       act = QAction ("Run &Python File", self)
       act.setIcon (findIcon ("text-x-python"))
       act.setShortcut ("Shift+F7")
       act.triggered.connect (self.run_python_file)
       menu.addAction (act)

       act = QAction ("Run C++ File using &GCC", self)
       act.setIcon (findIcon ("text-x-c++src"))
       act.setShortcut ("Shift+F8")
       act.triggered.connect (self.run_cpp_file)
       menu.addAction (act)

       act = QAction ("Debug C++ File using &GDB", self)
       act.setIcon (findIcon ("debug-step-into"))
       act.setShortcut ("Shift+F9")
       act.triggered.connect (self.debug_cpp_gdb)
       menu.addAction (act)

       menu.addSeparator ()

       act = QAction ("&Grep", self)
       act.setShortcut ("F2")
       act.setIcon (findIcon ("system-search"))
       act.triggered.connect (self.findInFiles)
       menu.addAction (act)

       act = QAction ("&Stop", self)
       act.setShortcut ("Ctrl+Esc")
       act.setIcon (findIcon ("process-stop"))
       act.triggered.connect (self.info.stop)
       menu.addAction (act)

       # window and tabs menu

       self.additionalMenuItems ()

       # (Container and Kubernetes submenus of the Tools menu removed —
       # their tools/container-tools and tools/kube-tools scripts are
       # not part of this repository.)

       # Code-tooling plugin (top-level &Grammar menu). The cmm_plugin
       # (former &C-- menu, C-- Compile/Run) was removed - its work is
       # covered by Run T File and the Run C-- File items above.
       # Imports are lazy so a missing dependency in grm doesn't
       # crash the whole editor — the menu is just absent.
       try :
          from gram_plugin import installGrammarPlugin
          installGrammarPlugin (self)
       except Exception as e :
          print ("gram_plugin not loaded:", e)

       # &Examples menu populated from tools.ini (t-examples, C-- examples, set).
       try :
          from tools_ini import installExamplesMenu
          installExamplesMenu (self)
       except Exception as e :
          print ("tools.ini menu not loaded:", e)

       # tools menu — placed after &Examples

       self.toolsMenu = self.addTopMenu ("&Tools")

       for title, script in [
           ("Test &Generate (iced-x86)", "test_generate.py"),
           ("Test LLVM &IR",             "test_llvm.py"),
           ("Test &T examples",          "test_t_examples.py"),
           ("Test &Set Examples",        "test_set.py"),
       ] :
           act = QAction (title, self)
           act.setIcon (findIcon ("system-run"))
           act.triggered.connect (lambda checked = False, s = script :
                                  self.run_test_suite (s))
           self.toolsMenu.addAction (act)

       self.toolsMenu.addSeparator ()

       # help menu

       self.helpMenu = self.addTopMenu ("&Help")

       # menus Window, Tabs, Jump (created earlier in window.py) move after
       # &Tools: insert them before &Help -> ... Project, Examples, Tools,
       # Window, Tabs, Jump, Help
       menuBar = self.menuBar ()
       menuBar.insertAction (self.helpMenu.menuAction (), self.windowMenu.menuAction ())
       menuBar.insertAction (self.helpMenu.menuAction (), self.tabsMenu.menuAction ())
       menuBar.insertAction (self.helpMenu.menuAction (), self.jumpMenu.menuAction ())

       for title, url in [
           ("&Python Documentation",  "https://docs.python.org/3/"),
           ("&Qt Documentation",      "https://doc.qt.io/qt-5/"),
           ("Py&Qt5 Documentation",   "https://www.riverbankcomputing.com/static/Docs/PyQt5/"),
       ] :
           act = QAction (title, self)
           act.setIcon (findIcon ("help-browser"))
           act.triggered.connect (lambda checked = False, u = url, t = title : self.openHelpUrl (u, t))
           self.helpMenu.addAction (act)

       self.helpMenu.addSeparator ()

       act = QAction ("&About", self)
       act.triggered.connect (self.showAbout)
       self.helpMenu.addAction (act)

       # status bar

       exe = sys.executable
       if sys.dont_write_bytecode :
          exe = exe + " -B"
       ver = sys.version_info
       inf = str (ver[0]) + "." + str (ver[1]) + "." + str (ver[2])
       self.showStatus (exe + ", Python " + inf + ", Qt " + qVersion ())

   # Project menu

   def configure (self) :
       self.runCommand ("./configure")

   def build (self) :
       self.runCommand ("make")

   def run (self) :
       self.runCommand ("make run")

   def debug (self) :
       self.runCommand ("make debug")

   def clean (self) :
       self.runCommand ("make clean")

   def install (self) :
       self.runCommand ("make install")

   def findInFiles (self) :
       self.showTab (self.grep)
       self.grep_dialog.openDialog (self.getEditor ())

   def runCommand (self, cmd) :
       "Run a shell command; stdout/stderr are streamed into the bottom panel."
       self.info.clearOutput ()
       print ("RUN:", cmd)
       self.info.runCommandString (cmd)

   def make (self) :
       self.runCommand ("make")

   def run_python_file (self) :
       editor = self.getEditor ()
       if editor != None :
          self.checkModifiedOnDisk (editor)
          exe = sys.executable + " -u"   # unbuffered, so output appears immediately
          self.runCommand (exe + " " + editor.getFileName ())

   def outputBinary (self, fileName) :
       "Map src 'foo/bar.cc' -> '_output/bar.bin' (.exe on Windows)."
       base = os.path.splitext (os.path.basename (fileName)) [0]
       ext  = ".exe" if os.name == "nt" else ".bin"
       return "_output/" + base + ext

   def run_cpp_file (self) :
       "Compile current C/C++ file with gcc/g++ and run the result."
       editor = self.getEditor ()
       if editor != None :
          self.checkModifiedOnDisk (editor)
          fileName = editor.getFileName ()
          compiler = "g++" if fileName.endswith ((".cc", ".cpp", ".cxx")) else "gcc"
          options  = readEmbeddedOptions (fileName, compiler = compiler)   # `// compile : ...` (-G, -P)
          binary   = self.outputBinary (fileName)
          self.runCommand (compiler + " " + options + " " + fileName + " -o " + binary + " && " + binary)

   def runTerminal (self, cmd) :
       """Run a command in a new terminal window (detached from the IDE).

       The Info panel at the bottom is not suitable for an interactive
       session (gdb), so the command gets its own terminal. The first
       available emulator wins; mate-terminal -e takes the whole
       command line as a single argument, konsole/gnome-terminal/xterm
       take it as further argv."""
       terminals = (
          ("mate-terminal",  ["-e", "bash -c " + _shell_quote (cmd)]),
          ("konsole",        ["-e", "bash", "-c", cmd]),
          ("gnome-terminal", ["--", "bash", "-c", cmd]),
          ("xterm",          ["-e", "bash", "-c", cmd]),
       )
       for name, args in terminals :
           if shutil.which (name) != None :
              subprocess.Popen ([name] + args, start_new_session = True)
              print ("TERMINAL:", name, cmd)
              return
       print ("no terminal emulator found (mate-terminal, konsole, gnome-terminal, xterm)")

   def debug_cpp_gdb (self) :
       """Debug the current C/C++ file with gdb in a new terminal window.

       The file is compiled with -g -O0 first; compilation and gdb run
       both inside the new terminal (`compile && gdb`), so compiler
       errors are visible there and gdb starts only after a successful
       build."""
       editor = self.getEditor ()
       if editor != None :
          self.checkModifiedOnDisk (editor)
          fileName = editor.getFileName ()
          compiler = "g++" if fileName.endswith ((".cc", ".cpp", ".cxx")) else "gcc"
          options  = readEmbeddedOptions (fileName, compiler = compiler)   # `// compile : ...` (-G, -P)
          binary   = self.outputBinary (fileName)
          self.runTerminal ("mkdir -p " + os.path.dirname (binary) + " && " +
                            compiler + " -g -O0 " + options + " " +
                            fileName + " -o " + binary +
                            " && gdb " + binary)

   def run_cpp_file_cmm (self, backend) :
       """Compile + run the current file with the C-- compiler.

       backend is "--iced" (native code into RWX memory via iced-x86,
       the default of cmm_iced.py) or "--llvm" (LLVM IR through
       llvmlite MCJIT). cmm-example/cmm_iced.py resolves its own paths from
       its script directory, so the working directory does not
       matter."""
       if backend not in ("--iced", "--llvm") :
          raise ValueError (backend)
       editor = self.getEditor ()
       if editor != None :
          self.checkModifiedOnDisk (editor)
          root = os.path.dirname (os.path.abspath (sys.path [0]))
          iced = os.path.join (root, "cmm-example", "cmm_iced.py")
          fileName = os.path.abspath (editor.getFileName ())
          llvm_args = "--llvm " if backend == "--llvm" else ""
          self.runCommand (sys.executable + " " + _shell_quote (iced) + " " +
                           llvm_args + _shell_quote (fileName))

   def run_t_file (self) :
       """Convert the current .t source to .cpp and .py under _output/,
       show both in the editor and run the generated .py.

       The conversion is cmm-example/cmm_compile.py (wraps cmm_run.py so the
       files land in _output/<source dir>/ and the .t stays clean); it
       runs synchronously so the generated files exist before we load
       them."""
       editor = self.getEditor ()
       if editor == None :
          return
       fileName = editor.getFileName ()
       if not fileName.lower ().endswith (".t") :
          print ("not a .t file:", fileName)
          return
       self.checkModifiedOnDisk (editor)

       src = os.path.abspath (fileName)
       # generated names: <stem>_output.py / <stem>_output.cpp
       # (one extension, like gibbon: component_output.py)
       out_base = os.path.splitext (os.path.basename (src)) [0] + "_output"
       out_dir = os.path.join (os.path.dirname (os.path.abspath (sys.path [0])),
                               "_output", os.path.basename (os.path.dirname (src)))
       cpp_path = os.path.join (out_dir, out_base + ".cpp")
       py_path  = os.path.join (out_dir, out_base + ".py")

       root = os.path.dirname (os.path.abspath (sys.path [0]))
       compile_script = os.path.join (root, "cmm-example", "cmm_compile.py")
       proc = subprocess.run ([sys.executable, compile_script, src],
                              capture_output = True, text = True)
       sys.stdout.write (proc.stdout)
       sys.stdout.write (proc.stderr)
       if proc.returncode != 0 :
          print ("cmm compile failed — see the output above")
          return

       # The generated .cpp #includes "precompiled.h" (c2cpp.precompiled_header)
       # and carries its options in a trailing `// compile:` comment
       # (c2cpp: -P Qt5Widgets -lstdc++ -fPIC). Keep a copy of
       # precompiled.h next to the generated file, so the quoted
       # #include finds it when Project / Run C++ File using GCC or
       # Debug C++ File using GDB compiles the .cpp (readEmbeddedOptions
       # reads the trailing comment).
       precompiled = os.path.join (out_dir, "precompiled.h")
       if not os.path.isfile (precompiled) :
          source = os.path.join (root, "grm", "precompiled.h")
          if os.path.isfile (source) :
             shutil.copyfile (source, precompiled)
          else :
             with open (precompiled, "w") as f :
                f.write ("#include <QtCore>\n#include <QtGui>\n"
                         "#include <QtWidgets>\n")

       # Show both generated files (the .py ends up as the current tab),
       # then run the .py unbuffered so its output streams into Info.
       self.loadFile (cpp_path)
       self.loadFile (py_path)

       # Project tree: the .t source as the project root, generated files
       # joined (gibbon: env.to_python/to_cpp call win.joinProject ())
       self.ensureProject (src)
       self.joinProject (cpp_path)
       self.joinProject (py_path)

       # Tree tab: class/def outline of the generated parser (.py)
       editor = self.getEditor ()
       if editor != None and editor.getFileName () == py_path :
          self.displayPythonCode (editor)
          # Classes tab: identifier outline of the generated code
          # (gibbon fills it from compiler data; the generated .py has
          # the same classes and functions)
          self.classes.clear ()
          pythonOutlineInto (self.classes, py_path, str (editor.toPlainText ()))

       self.runCommand (sys.executable + " -u " + _shell_quote (py_path))

   def ensureProject (self, fileName) :
       """Project root node without a full project open (initProject
       would unload modules and clear the Info panel)."""
       if self.currentProject == None :
          node = TreeItem (self.project, os.path.basename (fileName))
          node.setToolTip (0, fileName)
          node.setIcon (0, findIcon ("folder"))
          node.src_file = fileNameToIndex (fileName)
          self.currentProject = node
       return self.currentProject

   def run_test_suite (self, script) :
       "Run one of the tests/ suites; output streams into the Info panel."
       path = os.path.join (os.path.dirname (os.path.abspath (sys.path [0])),
                            "tests", script)
       self.runCommand (sys.executable + " " + path)

   # Properties

   def showProperties (self, data) :
       self.prop.showProperties (data)
       self.showTab (self.prop)

   # Classes, Tree and Navigator display (filled after compilation)

   def showClasses (self, data, activate = False) :
       "Fill the Classes tab with the identifier scope (global_scope)."
       from code_tree import IdentifierTree
       self.classes.clear ()
       IdentifierTree (self.classes, data)
       if activate :
          self.showTab (self.classes)

   def displayPythonCode (self, editor) :
       "Add a Python class/def tree of the editor's file to the Tree tab."
       from code_tree import PythonTree
       fileName = editor.getFileName ()
       node = TreeItem (self.tree, "Python code " + os.path.basename (fileName))
       node.src_file = fileNameToIndex (fileName)
       node.addIcon ("code")
       node.continue_func = lambda : PythonTree (node, editor)
       branchContinue (node)

   def displayCompilerData (self, editor, data) :
       "Add a compiler-data (identifier scope) tree to the Tree tab."
       from code_tree import CompilerTree
       self.compiler_data = data
       editor.compiler_data = data
       fileName = editor.getFileName ()
       node = TreeItem (self.tree, "compiler data " + os.path.basename (fileName))
       node.src_file = fileNameToIndex (fileName)
       CompilerTree (node, data)

   def addNavigatorData (self, editor, data) :
       "Remember compiler scope for the Navigator / lookup consumers."
       editor.navigator_data = data

   # Project lifecycle for env.py (CodePlugin) — ports of the
   # simple-view / gibbon window interface, reduced to this IDE.

   def unloadModules (self) :
       "Forget project modules so they reload fresh on the next build."
       importlib.invalidate_caches ()
       names = [ "cmm_plugin", "cmm_set", "cmm_comp", "cmm_parser",
                 "cmm_product", "cmm_generate", "cmm_llvm",
                 "cmm_run", "cmm_compile", "c2cpp", "c2py" ]
       for name in names :
          if name in sys.modules :
             # print ("FORGET", name)
             del sys.modules [name]

   def initProject (self, prj) :
       "Open a new project: reset trees, output panel and loaded modules."
       self.unloadModules ()
       self.info.resetCleaning ()
       self.info.clearOutput ()
       self.classes.clear ()
       self.tree.clear ()
       self.project_files = { }
       if isinstance (prj, str) :
          fileName = prj
       else :
          fileName = prj.getFileName ()
       node = TreeItem (self.project, os.path.basename (fileName))
       node.setToolTip (0, fileName)
       node.setIcon (0, findIcon ("folder"))
       node.src_file = fileNameToIndex (fileName)
       self.currentProject = node
       return node

   def joinProject (self, param) :
       "Add an editor or file to the current project branch."
       if isinstance (param, str) :
          fileName = param
          edit = None
       else :
          edit = param
          fileName = edit.getFileName ()
       if fileName in self.project_files :
          node = self.project_files [fileName]
       else :
          node = TreeItem (self.currentProject, os.path.basename (fileName))
          self.project_files [fileName] = node
          node.setToolTip (0, fileName)
          node.setIcon (0, findIcon ("document-open"))
          node.src_file = fileNameToIndex (fileName)
          if edit != None :
             node.obj = edit
       return node

   def inputFile (self, fileName) :
       "Editor for an existing file; IOError when it cannot be opened."
       edit = self.refreshFile (fileName)
       if edit == None :
          raise IOError ("File not found: " + fileName)
       return edit

   def rebuildFile (self, source, target) :
       "True when target is missing or older than source."
       return not os.path.isfile (target) or \
              os.path.getmtime (source) > os.path.getmtime (target)

   def createDir (self, fileName) :
       dirName = os.path.dirname (fileName)
       if not os.path.isdir (dirName) :
          os.makedirs (dirName)

   def outputFileName (self, fileName, extension = "") :
       "Target under _output/ in the project root (work_dir of the Info panel)."
       root = self.info.work_dir if self.info.work_dir != "" else os.getcwd ()
       fileName = os.path.join (root, "_output", os.path.basename (fileName))
       if extension != "" :
          fileName, ext = os.path.splitext (fileName)
          if fileName.find ('-') >= 0 and extension.startswith ('_') :
             extension = extension.replace ('_', '-')
          fileName = fileName + extension
       fileName = os.path.abspath (fileName)
       self.createDir (fileName)
       return fileName

   def loadModule (self, fileName) :
       "Import a module by file path; reload on repeated use."
       fileName = os.path.abspath (fileName)
       dirName = os.path.dirname (fileName)
       if dirName not in sys.path :
          sys.path.insert (1, dirName)
       name = os.path.splitext (os.path.basename (fileName)) [0]
       if name in sys.modules :
          if not opts.no_reload :
             print ("RELOAD", name)
             module = importlib.reload (sys.modules [name])
          else :
             module = sys.modules [name]
       else :
          print ("LOAD", name)
          module = importlib.import_module (name)
       return module

   def runPython (self, fileName) :
       "Run a generated Python file, output into the Info panel."
       self.runCommand (sys.executable + " -u " + _shell_quote (fileName))

   def displayGrammarData (self, editor, grammar, module = None) :
       "Add a grammar-rules tree of the editor's grammar to the Tree tab."
       from code_tree import GrammarTree
       editor.grammar_data = grammar
       fileName = editor.getFileName ()
       fileInx = fileNameToIndex (fileName)
       node = TreeItem (self.tree, "grammar " + os.path.basename (fileName))
       node.src_file = fileInx
       node.obj = grammar
       GrammarTree (node, grammar, fileInx, module)
       return node

   def showVariable (self, text, data) :
       "No Variables tab in this reduced IDE — keep the reference only."
       if not hasattr (self, "variables") :
          self.variables = { }
       self.variables [text] = data

   # Help menu

   def openHelpUrl (self, url, title) :
       "Open url in a reusable Help tab inside firstTabWidget (uses WebEngine)."
       try :
          from PyQt5.QtWebEngineWidgets import QWebEngineView
       except ImportError as e :
          print ("PyQt5 WebEngine not available:", e)
          print ("Install: dnf install python3-pyqt5-webengine"
                 "  or  apt install python3-pyqt5.qtwebengine")
          return
       view = getattr (self, "_help_view", None)
       if view is None :
          view = QWebEngineView (self)
          self._help_view = view
          inx = self.firstTabWidget.addTab (view, "Help")
       else :
          inx = self.firstTabWidget.indexOf (view)
          if inx < 0 :
             inx = self.firstTabWidget.addTab (view, "Help")
       self.firstTabWidget.setTabText    (inx, "Help: " + title.replace ("&", ""))
       self.firstTabWidget.setTabToolTip (inx, url)
       view.load (QUrl (url))
       self.firstTabWidget.setCurrentIndex (inx)

   def showAbout (self) :
       msg = ("10-edit — minimal PyQt5 editor\n\n"
              "Python " + sys.version.split () [0] + ", Qt " + qVersion () + "\n"
              "Project menu: gcc build, run and debug")
       QMessageBox.about (self, "About 10-edit", msg)

# --------------------------------------------------------------------------

# Compiled artifacts (g++/JIT inputs, generated parsers, .bin outputs)
# all land in <project root>/_output/ (NOT view/_output - sys.path [0] is
# the view/ directory, the project root is one level up). Created at
# startup so Project menu actions can write into it without checking.
# The .bin extension on Linux executables makes `rm _output/*.bin` a
# clean rule for makefiles.
output_dir = os.path.join (os.path.dirname (work_dir), "_output")
os.makedirs (output_dir, exist_ok = True)

# Print the full call stack on uncaught exceptions, keep the editor running.
# print_traceback (from util) walks back through caller frames so we see WHICH
# function was running when the error occurred, not just the failure point.
def excepthook (exc_type, exc_value, exc_tb) :
    print_traceback (exc_type, exc_value, exc_tb)

sys.excepthook = excepthook

app = None
win = None

def main () :
    global app, win

    app = QApplication (sys.argv)

    app.setStyleSheet ("QTabBar::tab:selected {color: blue }"
                       "QWidget {font-size: 12pt}"
                       "Editor {font-family: \"Luxi Mono\" ; font-size: 14pt}"
                       # "QToolTip { color: #000; background-color: yellow; border 1px solid}"
                       )

    win = ViewWindow (None)
    win.show ()

    # Redirect stdout/stderr into the bottom Info panel (also keeps
    # original stream).
    if not opts.no_redirect :
       win.info.redirectOutput ()

    "open files (absolute: startup files work from any directory)"
    project_root = os.path.dirname (work_dir)   # view/ is one level below the root
    win.loadFile (os.path.join (project_root, "tests", "examples", "jezdec.cc"))
    win.loadFile (os.path.join (project_root, "tests", "t-examples", "component.t"))

    app.exec_ ()

    if not opts.no_redirect :
       win.info.stopRedirect ()

if __name__ == "__main__" :
   main ()

# --------------------------------------------------------------------------

# kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
