
/* view.cc */

#include "view.h"

#include <qapplication.h>
#include <qfiledialog.h>
#include <qfileinfo.h>
#include <qmessagebox.h>

#include <qmenubar.h>
#include <qpopupmenu.h>
// #include <qaction.h>
#include <qstatusbar.h>
// #include <qtabwidget.h>
#include <qlabel.h>
#include <qheader.h>

#include <qobject.h>
// #include <qvariant.h>
#include <qglobal.h>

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
/* sbirac PropertyIfc: plni QListView (sloupce Name/Value)                 */

class PropertyFiller : public PropertyIfc
{
   QListView * view;

   void row (const std::string & name, const std::string & value) {
      QListViewItem * item = new QListViewItem (view);
      item->setText (0, name.c_str ());
      item->setText (1, value.c_str ());
   }

public:
   PropertyFiller (QListView * v) : view (v) { }

   void add_int (string name, int value) override
      { row (name, std::to_string (value)); }
   void add_long_long (string name, long long value) override
      { row (name, std::to_string (value)); }
   void add_unsigned_short (string name, unsigned short value) override
      { row (name, std::to_string (value)); }
   void add_unsigned_char (string name, unsigned char value) override
      { row (name, std::to_string (value)); }
   void add_bool (string name, bool value) override
      { row (name, value ? "true" : "false"); }
   void add_string (string name, string value) override
      { row (name, value); }
   void add_pointer (string name, CmmBasic * value) override
      { row (name, value != nullptr ? value->type_name () : "null"); }
   void add_unknown (string name) override
      { row (name, "?"); }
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
   // Qt1: popup menu nesmi mit rodice (okno si ho prevezme pres menuBar)
   QPopupMenu * menu = new QPopupMenu (NULL);
   menuBar ()->insertItem (title.data (), menu);
   return menu;
}

void Window::addMenuItem (QPopupMenu * menu, QString title, QObject * obj, const char * slot, const char * shortcut)
{
   (void) shortcut;
   menu->insertItem (title.data (), obj, slot /* , QKeySequence (shortcut) */);
}

void Window::addView (QString title, QWidget * widget)
{
    (void) title;
    (void) widget;
    // tabs->addTab (widget, title);
    // tabs->setCurrentPage (tabs->count () - 1);
}

void Window::showStatus (const char * msg)
{
   statusBar ()->message (msg);
}

/* ---------------------------------------------------------------------- */

Window::Window (QWidget * parent) :
   QMainWindow (parent),
   parse_ok (false)
{
   /* File Menu */

   fileMenu = addTopMenu ("&File");
   addMenuItem (fileMenu, "&Open ...", this, SLOT (openFile ()));
   addMenuItem (fileMenu, "&Parse C--", this, SLOT (parseSource ()));
   addMenuItem (fileMenu, "&Quit", this, SLOT (quit ()));

   viewMenu = addTopMenu ("&View");
   runMenu = addTopMenu ("&Run");

   /* Main Window */

   vsplitter = new QSplitter (this);
   vsplitter->setOrientation (QSplitter::Vertical);

   hsplitter = new QSplitter (vsplitter);
   tree_split = new QSplitter (hsplitter);
   tree_split->setOrientation (QSplitter::Vertical);   // Qt1 nema Qt::Vertical
   class_tree = new Tree (tree_split);
   tree = new Tree (tree_split);
   // Qt QListView defaultne sorti sloupec 0 (abecedne); Unsorted v Qt1
   // znamena vlozeni na zacatek (poradi by se otocilo), takze nechavame sortit

   hsplitter2 = new QSplitter (hsplitter);
   edit = new Edit (hsplitter2);
   prop = new QListView (hsplitter2);

   info = new QMultiLineEdit (vsplitter);
   info->setReadOnly (true);

   vsplitter->setResizeMode (hsplitter, QSplitter::Stretch);
   setCentralWidget (vsplitter);

   class_tree->addColumn ("Classes");
   connect (class_tree, SIGNAL(selectionChanged(QListViewItem*)),
            this, SLOT(treeSelectionChanged(QListViewItem*)));

   tree->addColumn ("AST");
   connect (tree, SIGNAL(selectionChanged(QListViewItem*)),
            this, SLOT(treeSelectionChanged(QListViewItem*)));

   prop->addColumn ("Name");
   prop->addColumn ("Value");

   showStatus ("File > Open .cc, then File > Parse C--");
}

Window::~Window()
{
}

/* ---------------------------------------------------------------------- */
/* otevreni souboru                                                       */

void Window::readFile (Edit * edit, QString fileName)
{
   std::ifstream input (fileName.data ());
   if (! input)
   {
      QMessageBox::warning (NULL, "Open File Error",
                            "Cannot read file: " + fileName);
      return;
   }
   std::ostringstream text;
   text << input.rdbuf ();
   edit->setText (text.str ().c_str ());
}

void Window::openSource (const QString & fileName)
{
   readFile (edit, fileName);
   currentPath = fileName;
   setCaption (fileName.data ());
   showStatus ("opened");
}

void Window::openFile ()
{
   // Qt1 QDir::setNameFilter zna jen jednu wildcard masku (ne seznam),
   // "*.cc *.cpp" by nezobrazilo nic - C-- zdroje jsou .cc
   QString fileName = QFileDialog::getOpenFileName (0, "*.cc");
   if (fileName.length () > 0)
      openSource (fileName);
}

Edit * Window::openEditor (QString fileName)
{
   openSource (fileName);
   return edit;
}

Edit * Window::getEditor ()
{
    return edit;
}

QString Window::getEditorFileName (Edit * edit)
{
    (void) edit;
    return currentPath;
}

QString Window::getCurrentFileName ()
{
   return currentPath;
}

QString Window::getCurrentText ()
{
   return edit != NULL ? edit->text () : QString ("");
}

/* ---------------------------------------------------------------------- */
/* Parse C--                                                              */

void Window::parseSource ()
{
   parse_ok = false;
   parse_error = "";
   output_text = "";

   tree->clear ();
   prop->clear ();
   ast_nodes.clear ();

   QString source = edit->text ();
   std::string text = source.data ();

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
      parse_error = QString (msg.str ().c_str ());
   }
   error_jump_ready = false;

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
      std::string out;
      if (currentPath.length () > 0)
      {
         std::string cmd = "python3 '/abc/grm/lang/vala/view/product.py' '"
            + std::string (currentPath.data ()) + "' 2>&1";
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
      output_text = QString (out.c_str ());
   }

   info->setText (output_text.data ());

   if (parse_error.length () > 0)
      showStatus (parse_error.data ());
   else
   {
      std::ostringstream msg;
      msg << "parsed " << (int) ast_nodes.size () << " nodes";
      showStatus (msg.str ().c_str ());
   }
}

/* ---------------------------------------------------------------------- */

void Window::fillProperties (CmmBasic * node)
{
   prop->clear ();
   if (node == nullptr)
      return;
   PropertyFiller filler (prop);
   node->properties (& filler);
}

void Window::jumpToNode (CmmBasic * node)
{
   if (node == nullptr || node->src_line <= 0 || edit == NULL)
      return;
   edit->select (node->src_line);
   edit->setFocus ();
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

/* ---------------------------------------------------------------------- */

void Window::quit ()
{
   close ();
}

void Window::runCompiler () { }
void Window::runDebugger () { }
void Window::runPython () { }
void Window::runShell () { }

/* ---------------------------------------------------------------------- */

extern "C" int main (int argc, char * argv [])
{
    QApplication a (argc, argv);
    // Qt1 sám po zavření posledního okna nekončí (signál lastWindowClosed
    // jen oznámí); bez tohoto spojení proces zůstane běžet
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
    if (parse)
       w.parseSource ();

    if (batch)
    {
       printf ("PARSE: %s nodes=%d\n",
               w.parseSuccess () ? "ok" : "error", w.astCount ());
       if (! w.parseSuccess ())
          printf ("ERROR: %s\n", w.errorText ().data ());
       printf ("%s", w.outputText ().data ());
       return w.parseSuccess () ? 0 : 1;
    }

    w.resize (1000, 700);
    w.show ();

    return a.exec ();
}

#include "view.moc"

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
