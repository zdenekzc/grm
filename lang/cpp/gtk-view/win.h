#ifndef __PROG_WIN__
#define __PROG_WIN__

#include <gtk/gtk.h>

#include <string>
#include <vector>

#include "palette.h"
#include "toolbox.h"
#include "tree.h"
#include "edit.h"
#include "prop.h"

class CmmBasic;
class CmmStat;
class CmmDeclarator;
class ClassWalker;
class NameWalker;

class Window
{
   private:
      GtkWidget * handle;

      Palette * palette;
      Toolbox * toolbox;
      TreeView * tree;          // AST
      TreeView * class_tree;    // tridy a deklarace
      GtkWidget * tree_tabs;    // notebook Classes / AST
      GtkWidget * notebook;
      Edit * edit;
      PropertyView * prop;

      GtkWidget * statusbar;

      // -- parser (cmm.g): zdroj, AST strom, properties, Parser output --
      GtkWidget * source_page;      // stranka notebooku se zdrojem
      GtkWidget * output_page;      // stranka "Parser output"
      GtkWidget * output_view;      // GtkTextView s vystupem produktu
      GtkWidget * main_paned;       // GTK4: AST | (notebook | properties)
      GtkWidget * right_paned;      // GTK4: notebook | properties
      std::string source_path;      // aktualne otevreny soubor
      std::string output_text;      // text produktu (Parser output)
      std::string parse_error;      // chyba parseru/lexeru ("" = ok)
      bool parse_ok;

      void fillProperties (CmmBasic * node);
      void fillTree (CmmBasic * tree);
      void jumpToNode (CmmBasic * node);
      void showStatus (const std::string & msg);

      // strom trid: tridy, jejich clenove a metody (jako fltk-view)
      TreeItem * addClassItem (TreeItem * parent, const std::string & label,
                               CmmBasic * node);
      void walkClasses (CmmBasic * node, TreeItem * parent, int depth);
      void classItem (TreeItem * parent, CmmStat * stat, int depth);
      std::string declaratorName (CmmDeclarator * declarator);

      friend class ClassWalker;
      friend class NameWalker;

   public:
      Window ();
      void loadUI (string fileName);

      GtkWidget * windowHandle () const { return handle; }

      void openFile (const std::string & path);
      void openDialog ();
      void parseSource ();
      void layoutPanes ();   // GTK4: rozmery paned podle sirky okna

      int astCount () const { return ast_nodes.size (); }
      bool parseSuccess () const { return parse_ok; }
      const std::string & outputText () const { return output_text; }
      const std::string & errorText () const { return parse_error; }

   private:
      std::vector<CmmBasic *> ast_nodes;   // poradi polozek stromu -> uzel

      static void cb_open (GtkWidget * widget, gpointer data);
      static void cb_parse (GtkWidget * widget, gpointer data);
      static void cb_quit (GtkWidget * widget, gpointer data);
   #if GTK_CHECK_VERSION (2,0,0)
      static void cb_tree_activated (GtkTreeView * view, GtkTreePath * path,
                                     GtkTreeViewColumn * column, gpointer data);
   #else
      // GTK1: GtkCTree signal "tree_select_row"
      static void cb_tree_activated (GtkCTree * ctree, GtkCTreeNode * node,
                                     gint column, gpointer data);
   #endif
};

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all

#endif /* __PROG_WIN__ */
