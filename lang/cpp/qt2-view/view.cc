
/* view.cc */

#include "view.h"

#include <qapplication.h>
#include <qfiledialog.h>
#include <qfileinfo.h>
#include <qmessagebox.h>

#include <qmenubar.h>
#include <qpopupmenu.h>
#include <qaction.h>
#include <qstatusbar.h>
#include <qtabwidget.h>
#include <qlabel.h>

#include <qobject.h>
#include <qvariant.h>
#include <qglobal.h>

#if QT_VERSION >= 0x03000
   #include <qprocess.h>
#endif

#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

#include "cmm_parser.h"    // Parser + tridy Cmm* (generovane z cmm.g)
#include "cmm_product.h"   // Product (TextOutput) - vystup bez souboru
#include "inf.h"           // error_jump: chyby parseru bez vyjimek

#include <iostream>
using namespace std;
// USE_NAMESPACE

/* ---------------------------------------------------------------------- */
/* sbirac PropertyIfc: plni QTable (sloupce Name/Value)                    */

class PropertyFiller : public PropertyIfc
{
   QTable * table;
   int row;

   void addRow (const std::string & name, const std::string & value) {
      table->setNumRows (row + 1);
      table->setText (row, 0, QString::fromLatin1 (name.c_str ()));
      table->setText (row, 1, QString::fromLatin1 (value.c_str ()));
      row ++;
   }

public:
   PropertyFiller (QTable * t) : table (t), row (0) { }

   void add_int (string name, int value) override
      { addRow (name, std::to_string (value)); }
   void add_long_long (string name, long long value) override
      { addRow (name, std::to_string (value)); }
   void add_unsigned_short (string name, unsigned short value) override
      { addRow (name, std::to_string (value)); }
   void add_unsigned_char (string name, unsigned char value) override
      { addRow (name, std::to_string (value)); }
   void add_bool (string name, bool value) override
      { addRow (name, value ? "true" : "false"); }
   void add_string (string name, string value) override
      { addRow (name, value); }
   void add_pointer (string name, CmmBasic * value) override
      { addRow (name, value != nullptr ? value->type_name () : "null"); }
   void add_unknown (string name) override
      { addRow (name, "?"); }
};

/* ---------------------------------------------------------------------- */
/* polozka stromu s odkazem na uzel AST                                   */

class AstItem : public QListViewItem
{
public:
   CmmBasic * node;

   AstItem (QListView * parent, const char * text, CmmBasic * n)
      : QListViewItem (parent, text), node (n) { }
   AstItem (QListViewItem * parent, const char * text, CmmBasic * n)
      : QListViewItem (parent, text), node (n) { }
};

/* sbirac TreeIfc: stavi strom AST z generovanych subitems ()              */

class TreeFiller : public TreeIfc
{
   std::vector<CmmBasic *> * nodes;
   QListViewItem * parent;
   int depth;

public:
   TreeFiller (std::vector<CmmBasic *> * n, QListViewItem * p, int d)
      : nodes (n), parent (p), depth (d) { }

   void add (string name, CmmBasic * value) override {
      if (value == nullptr || depth > 12)
         return;   // pojistka proti zacykleni
      std::string label = name + ": " + value->type_name ();
      AstItem * item = new AstItem (parent, label.c_str (), value);
      item->setOpen (true);
      nodes->push_back (value);
      TreeFiller filler (nodes, item, depth + 1);
      value->subitems (& filler);
   }
};

/* ---------------------------------------------------------------------- */
/* hledani trid v obecnem uzlu (jako fltk-view SubWalker)                  */

class ClassWalker : public TreeIfc
{
   Window * win;
   QListViewItem * parent;
   int depth;

public:
   ClassWalker (Window * w, QListViewItem * p, int d)
      : win (w), parent (p), depth (d) { }

   void add (string name, CmmBasic * value) override {
      (void) name;
      win->walkClasses (value, parent, depth + 1);
   }
};

/* jmeno deklaratoru pres subitems (pointer/funkce/pole/vnoreny)          */

class NameWalker : public TreeIfc
{
   Window * win;
   std::string * result;

public:
   NameWalker (Window * w, std::string * r) : win (w), result (r) { }

   void add (string name, CmmBasic * value) override {
      (void) name;
      if (! result->empty () || value == nullptr)
         return;
      if (CmmDeclarator * inner = dynamic_cast<CmmDeclarator *> (value)) {
         std::string sub = win->declaratorName (inner);
         if (! sub.empty ())
            * result = sub;
      }
   }
};

/* ---------------------------------------------------------------------- */

QPopupMenu * Window::addTopMenu (QString title)
{
   // Qt2: popup menu nesmi mit rodice (okno si ho prevezme pres menuBar)
   QPopupMenu * menu = new QPopupMenu (NULL);
   menuBar ()->insertItem (title, menu);
   return menu;
}

void Window::addMenuItem (QPopupMenu * menu, QString title, QObject * obj, const char * slot, const char * shortcut)
{
   menu->insertItem (title, obj, slot /* , QKeySequence (shortcut) */);
}

void Window::addView (QString title, QWidget * widget)
{
    tabs->addTab (widget, title);
    // tabs->setCurrentPage (tabs->count () - 1);
}

/* ---------------------------------------------------------------------- */

Window::Window (QWidget * parent) :
   QMainWindow (parent)
{
   /* File Menu */

   fileMenu = addTopMenu ("&File");
   addMenuItem (fileMenu, "&Open ...", this, SLOT(openFile ()), "Ctrl+O");
   addMenuItem (fileMenu, "&Parse C--", this, SLOT(parseSource ()));
   addMenuItem (fileMenu, "&Quit", this, SLOT(quit ()), "Ctrl+Q");

   /* View Menu */

   viewMenu = addTopMenu ("&View");

   /* Run Menu */

   runMenu = addTopMenu ("&Run");

   addMenuItem (runMenu, "&Compiler", this, SLOT (runCompiler ()));
   addMenuItem (runMenu, "&Python", this, SLOT (runPython ()));
   addMenuItem (runMenu, "&Shell", this, SLOT (runShell ()));

   /* Main Window */

   vsplitter = new QSplitter (this);
   vsplitter->setOrientation (Qt::Vertical);

   hsplitter = new QSplitter (vsplitter);

   tree_split = new QSplitter (hsplitter);
   tree_split->setOrientation (Qt::Vertical);
   class_tree = new Tree (tree_split);
   tree = new Tree (tree_split);
   class_tree->header()->hide ();
   tree->header()->hide ();

   tabs = new QTabWidget (hsplitter);

   prop = new PropertyTable (hsplitter);

   empty_edit = new QTextBrowser (this);
   tabs->addTab (empty_edit, "");

   info = new QTextBrowser (vsplitter);
   info->setTextFormat (Qt::PlainText);

   setCentralWidget (vsplitter);

   setMinimumSize (640, 480);
   statusBar()->addWidget (new QLabel (QString ("Qt ") + qVersion(), statusBar()));

   class_tree->addColumn ("Classes");
   connect (class_tree, SIGNAL(selectionChanged(QListViewItem*)),
            this, SLOT(treeSelectionChanged(QListViewItem*)));

   tree->addColumn ("AST");
   connect (tree, SIGNAL(selectionChanged(QListViewItem*)),
            this, SLOT(treeSelectionChanged(QListViewItem*)));

   prop->setNumCols (2);
   prop->setNumRows (0);
   prop->horizontalHeader()->setLabel (0, "Name");
   prop->horizontalHeader()->setLabel (1, "Value");
   prop->setColumnStretchable (1, true);

}

Window::~Window()
{
}

void Window::removeEmptyEditor ()
{
   tabs->removePage (empty_edit);
}

/* ---------------------------------------------------------------------- */

void Window::readFile (Edit * edit, QString fileName)
{
   QFile f (fileName);
   if (f.open (IO_ReadOnly))
   {
      QByteArray code = f.readAll ();
      edit->setText (code);
   }
   else
   {
      QMessageBox::warning (NULL, "Open File Error", "Cannot read file: " + fileName);
   }
}

Edit * Window::openEditor (QString fileName)
{
   Edit * edit = NULL;
   QFileInfo fi (fileName);
   fileName = fi.absFilePath();
   if (sourceEditors.contains (fileName))
   {
      edit = sourceEditors [fileName];
   }
   else
   {
      edit = new Edit (this);
      // edit->setToolTip (fileName);
      edit->setProperty ("fileName", fileName);
      tabs->addTab (edit, fi.fileName ());
      sourceEditors [fileName] = edit;
      readFile (edit, fileName);
   }
   tabs->showPage (edit);
   return edit;
}

void Window::openSource (QString fileName)
{
   Edit * edit = openEditor (fileName);
   if (edit != NULL) {
      setCaption (fileName);
      showStatus ("opened");
   }
}

void Window::openFile ()
{
   QString fileName = QFileDialog::getOpenFileName
      (QString::null, "*.cc *.cpp *.h", this);
   if (fileName != "")
      openSource (fileName);
}

Edit * Window::getEditor ()
{
   Edit * edit = dynamic_cast < Edit * > (tabs->currentPage ());
   return edit;
}

QString Window::getEditorFileName (Edit * edit)
{
   QString result = "";
   if (edit != NULL)
      result = edit->property ("fileName").toString ();
   return result;
}

QString Window::getCurrentFileName ()
{
   Edit * edit = getEditor ();
   return getEditorFileName (edit);
}

QString Window::getCurrentText ()
{
   QString result = "";
   Edit * edit = getEditor ();
   if (edit != NULL)
      result = edit->text ();
   return result;
}

/* ---------------------------------------------------------------------- */
/* Parse C--                                                              */

void Window::showStatus (const QString & msg)
{
   statusBar ()->message (msg);
}

void Window::fillProperties (CmmBasic * node)
{
   prop->setNumRows (0);
   if (node == nullptr)
      return;
   PropertyFiller filler (prop);
   node->properties (& filler);
}

void Window::jumpToNode (CmmBasic * node)
{
   Edit * editor = getEditor ();
   if (node == nullptr || node->src_line <= 0 || editor == NULL)
      return;
   editor->select (node->src_line);
   editor->setFocus ();
}

/* ---------------------------------------------------------------------- */
/* strom trid: tridy, jejich clenove a metody (jako fltk-view)             */

QListViewItem * Window::addClassItem (QListViewItem * parent,
                                      const std::string & label, CmmBasic * node)
{
   AstItem * item = parent != NULL
      ? new AstItem (parent, label.c_str (), node)
      : new AstItem (class_tree, label.c_str (), node);
   item->setOpen (true);
   return item;
}

std::string Window::declaratorName (CmmDeclarator * declarator)
{
   if (declarator == nullptr)
      return "";
   if (CmmBasicDeclarator * basic =
          dynamic_cast<CmmBasicDeclarator *> (declarator)) {
      CmmSimpleName * simple = dynamic_cast<CmmSimpleName *> (basic->qual_name);
      return simple != nullptr ? simple->id : std::string ();
   }
   std::string result;
   NameWalker walker (this, & result);
   declarator->subitems (& walker);
   return result;
}

void Window::classItem (QListViewItem * parent, CmmStat * stat, int depth)
{
   if (stat == nullptr || depth > 12)
      return;
   if (dynamic_cast<CmmClassDecl *> (stat) != nullptr) {
      walkClasses (stat, parent, depth);   // vnorena trida
      return;
   }
   CmmSimpleDecl * decl = dynamic_cast<CmmSimpleDecl *> (stat);
   if (decl == nullptr)
      return;
   bool is_method = decl->body != nullptr;
   int count = decl->items.size ();
   for (int i = 0 ; i < count ; i++) {
      CmmSimpleItem * item = decl->items.get (i);
      if (item == nullptr || item->declarator == nullptr)
         continue;
      std::string name = declaratorName (item->declarator);
      if (name.empty ())
         continue;
      addClassItem (parent, name + (is_method ? " ()" : ""), stat);
   }
}

void Window::walkClasses (CmmBasic * node, QListViewItem * parent, int depth)
{
   if (node == nullptr || depth > 12)
      return;
   CmmClassDecl * cls = dynamic_cast<CmmClassDecl *> (node);
   if (cls != nullptr) {
      std::string name = "?";
      if (cls->simp_name != nullptr)
         name = cls->simp_name->id;
      QListViewItem * item = addClassItem (parent, "class " + name, node);
      if (cls->members != nullptr) {
         int count = cls->members->items.size ();
         for (int i = 0 ; i < count ; i++)
            classItem (item, cls->members->items [i], depth + 1);
      }
      return;
   }
   ClassWalker walker (this, parent, depth);
   node->subitems (& walker);
}

void Window::treeSelectionChanged (QListViewItem * item)
{
   if (item == nullptr)
      return;
   AstItem * ast_item = static_cast<AstItem *> (item);
   if (ast_item->node == nullptr)
      return;
   fillProperties (ast_item->node);
   jumpToNode (ast_item->node);
}

void Window::parseSource ()
{
   parse_ok = false;
   parse_error = "";
   output_text = "";

   tree->clear ();
   prop->setNumRows (0);
   ast_nodes.clear ();

   Edit * editor = getEditor ();
   if (editor == NULL)
   {
      showStatus ("no editor");
      return;
   }

   QString source = editor->text ();
   std::string text = source.latin1 ();

   /* parser/lexer hlasi chyby pres longjmp (inf.h), ne vyjimkami */
   CmmStatSect * ast = nullptr;
   error_jump_ready = true;
   if (setjmp (error_jump) == 0)
   {
      Parser p;
      p.openString (text);
      p.nextToken ();
      ast = p.parse_declaration_list ();
      parse_ok = true;
   }
   else
   {
      std::ostringstream msg;
      msg << "parse error: " << last_error_msg << " ("
          << last_error_file_name << ":" << last_error_line << ":"
          << last_error_column << ")";
      parse_error = QString::fromLatin1 (msg.str ().c_str ());
   }
   error_jump_ready = false;

   std::string out;
   if (ast != nullptr)
   {
      std::string label = "root: " + ast->type_name ();
      AstItem * root = new AstItem (tree, label.c_str (), ast);
      root->setOpen (true);
      ast_nodes.push_back (ast);
      TreeFiller filler (& ast_nodes, root, 1);
      ast->subitems (& filler);
      fillProperties (ast);

      /* druhy strom: tridy a deklarace */
      class_tree->clear ();
      walkClasses (ast, NULL, 0);

      /* produkt: soubor pres cmm_comp (realne predikaty, jako fltk-view),
         jinak generovany produkt se stuby */
      QString fileName = getEditorFileName (editor);
      if (fileName.length () > 0)
      {
         std::string cmd = "python3 '/abc/grm/lang/vala/view/product.py' '"
            + std::string (fileName.latin1 ()) + "' 2>&1";
         FILE * pipe = popen (cmd.c_str (), "r");
         if (pipe != nullptr)
         {
            char buf [4096];
            size_t len;
            while ((len = fread (buf, 1, sizeof (buf), pipe)) > 0)
               out.append (buf, len);
            pclose (pipe);
         }
      }
      if (out.empty ())
      {
         Product prod;
         prod.send_declaration_list (ast);
         out = prod.toString ();
      }
   }

   output_text = QString::fromLatin1 (out.c_str ());
   info->setText (output_text);

   if (parse_error.length () > 0)
      showStatus (parse_error);
   else
   {
      std::ostringstream msg;
      msg << "parsed " << (int) ast_nodes.size () << " nodes";
      showStatus (QString::fromLatin1 (msg.str ().c_str ()));
   }
}

#if 0
void selectLine (Edit * edit, int line, int column = 0)
{
   if (edit != NULL && line > 0)
   {
       QTextCursor cursor = edit->textCursor ();

       cursor.movePosition (QTextCursor::Start);
       cursor.movePosition (QTextCursor::QTextCursor::Down, QTextCursor::MoveAnchor, line-1);

       if (column > 0)
       {
          cursor.movePosition (QTextCursor::QTextCursor::Right, QTextCursor::MoveAnchor, column-1);

          // select to the end of line
          cursor.movePosition (QTextCursor::QTextCursor::EndOfLine, QTextCursor::KeepAnchor);
       }
       else
       {
          // select line
          cursor.movePosition (QTextCursor::QTextCursor::Down, QTextCursor::KeepAnchor, 1);
       }

       edit->setTextCursor (cursor);
       edit->ensureCursorVisible ();
   }
}
#endif

/* ---------------------------------------------------------------------- */

#ifdef USE_TKIT

void CmmLexer::storeLocation (CmmBasic * loc)
{
   loc->src_file = getTokenFileInx ();
   loc->src_line = getTokenLine ();
   loc->src_column  = getTokenCol ();
}

void display_declarations (QTreeWidgetItem * target, CmmStatSect * decl_list);

inline QString str (string s) { return QString::fromStdString (s); }
inline QString num (int n) { return QString::number (n); }

string get_name (CmmName * name)
{
    string result = "";
    if (name->kind == simpleName)
    {
        CmmSimpleName * simple = name->conv_CmmSimpleName ();
        result = simple->id;
    }
    else
    {
        result = "???";
    }
    return result;
}

string get_declarator_name (CmmDeclarator * decl)
{
    string result = "";
    if (decl->kind == basicDeclarator)
    {
        CmmBasicDeclarator * basic = decl->conv_CmmBasicDeclarator ();
        result = get_name (basic->qual_name);
    }
    else
    {
        result = "???";
    }
    return result;
}

void display_simple_item (QTreeWidgetItem * target, CmmSimpleDecl * simple, CmmSimpleItem * item)
{
   string name = get_declarator_name (item->declarator);
   TreeNode * node = new TreeNode (target, str (name));
}

void display_declaration (QTreeWidgetItem * target, CmmStat * decl)
{
   // new TreeNode (target, "declaration");
   if (CmmNamespaceDecl * ns = decl->conv_CmmNamespaceDecl ())
   {
      TreeNode * node = new TreeNode (target, str (ns->simp_name->id));
      if (ns->members != NULL)
         display_declarations (node, ns->members);
   }
   else if (CmmClassDecl * cls = decl->conv_CmmClassDecl ())
   {
      TreeNode * node = new TreeNode (target, str (cls->simp_name->id));
      if (cls->members != NULL)
         display_declarations (node, cls->members);
   }
   else if (CmmEnumDecl * type = decl->conv_CmmEnumDecl ())
   {
      TreeNode * node = new TreeNode (target, str (type->simp_name->id));
      if (type->enum_items != NULL)
      {
         for (CmmEnumItem * item = type->enum_items->first; item != NULL; item = item->next)
             new TreeNode (node, str (item->simp_name->id));
      }
   }
   else if (CmmSimpleDecl * simple = decl->conv_CmmSimpleDecl ())
   {
      for (CmmSimpleItem * item = simple->first; item != NULL; item = item->next)
          display_simple_item (target, simple, item);
   }
}

void display_declarations (QTreeWidgetItem * target, CmmStatSect * decl_list)
{
   for (CmmStat * decl = decl_list->first; decl != NULL; decl = decl->next)
      display_declaration (target, decl);
}

void Window::runTKit ()
{
   Edit * edit = getEditor ();
   if (edit != NULL)
   {
      string fileName = getEditorFileName (edit).toStdString ();
      info->append ("run TKit " + str (fileName));
      cout << "cout (tkit)" << endl;
      cerr << "cerr (tkit)" << endl;

      try
      {
         CmmParser parser;
         parser.open (fileName);

         parser.nextToken ();
         // parser.parse_declaration ();
         CmmStatSect * decl_list = parser.parse_declaration_list ();

         while (! parser.isEof ())
         {
            info->append ("token " + str (parser.tokenTxt) );
            parser.nextToken ();
         }

         parser.close ();

         display_declarations (tree->invisibleRootItem (), decl_list);
         tree->expandAll ();
      }
      catch (IOException & e)
      {
          info->append (str (e.filename) + ":" + num (e.line) + ":" + num (e.column) + ": error: " + str (e.msg));
          selectLine (edit, e.line);
      }
   }
}
#endif


/* ---------------------------------------------------------------------- */

void Window::runCompiler ()
{
   #if QT_VERSION >= 0x030000
   QString fileName = getCurrentFileName ();
   if (fileName != "")
   {
      QProcess proc (this);
      proc.addArgument ("clang");
      proc.addArgument (fileName);
      proc.addArgument ("-o");
      proc.addArgument (fileName + ".bin");
      proc.start ();

      QProcess run (this);
      run.addArgument (fileName + ".bin");
      run.start ();
   }
   #endif
}

void Window::runPython ()
{
   #if QT_VERSION >= 0x030000
   QString fileName = getCurrentFileName ();
   if (fileName != "")
   {
      QProcess proc (this);
      proc.addArgument ("python");
      proc.addArgument (fileName);
      proc.start ();
   }
   #endif
}

void Window::runShell ()
{
   #if QT_VERSION >= 0x030000
   QString fileName = getCurrentFileName ();
   if (fileName != "")
   {
      QProcess proc (this);
      proc.addArgument ("bash");
      proc.addArgument (fileName);
      proc.start ();
   }
   #endif
}

/* ---------------------------------------------------------------------- */

void Window::runDebugger ()
{
}

#ifndef USE_TKIT
void Window::runTKit ()
{
}
#endif

void Window::quit ()
{
   close ();
}

/* ---------------------------------------------------------------------- */

#include <unistd.h> // close, dup

extern "C" int main (int argc, char * argv [])
{
    // set_error_handlers ();

    QApplication a (argc, argv);
    // Qt2 sám po zavření posledního okna nekončí (signál lastWindowClosed
    // se jen oznámí); bez tohoto spojení proces zůstane běžet
    QObject::connect (& a, SIGNAL(lastWindowClosed()), & a, SLOT(quit()));

    bool parse = false;
    bool batch = false;
    const char * open_file = NULL;

    for (int i = 1 ; i < argc ; i++)
    {
       if (std::strcmp (argv [i], "--parse") == 0)
          parse = true;
       else if (std::strcmp (argv [i], "--batch") == 0)
       {
          parse = true;
          batch = true;
       }
       else if (argv [i][0] != '-')
          open_file = argv [i];
    }

    Window w;

    if (open_file != NULL)
       w.openSource (QString (open_file));
    else if (! batch && QFile::exists ("input/sample.cc"))
       w.openSource ("input/sample.cc");

    if (! batch && open_file != NULL)
       w.removeEmptyEditor ();

    if (parse)
       w.parseSource ();

    if (batch)
    {
       printf ("PARSE: %s nodes=%d\n",
               w.parseSuccess () ? "ok" : "error", w.astCount ());
       if (! w.parseSuccess ())
          printf ("ERROR: %s\n", w.errorText ().latin1 ());
       printf ("%s", w.outputText ().latin1 ());
       return w.parseSuccess () ? 0 : 1;
    }

    #ifdef USE_TKIT
       w.runTKit ();
    #endif

    w.show ();
    return a.exec ();
}

#include "view.moc"
