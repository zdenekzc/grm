#ifndef __PROG_TREE__
#define __PROG_TREE__

#include <gtk/gtk.h>

#if GTK_CHECK_VERSION (3,0,0)
   #define NEW_TREE
#elif GTK_CHECK_VERSION (2,0,0)
   #ifdef NEW_TOOLS
      #define NEW_TREE
   #endif
#endif

#include <string>
using std::string;

class TreeView;
class TreeItem;

class TreeView
{
   public:
      GtkWidget * handle;

   private:
      #ifdef NEW_TREE
         GtkTreeStore * store;
         GtkCellRenderer * renderer;
         GtkTreeViewColumn * column;
      #endif
      int * nic;

   public:
      TreeView ();
      void add (TreeItem * item);
      void clear ();
      void expandAll ();
};

class TreeItem
{
   public:
      #ifndef NEW_TREE
         GtkWidget * tree;
         GtkCTreeNode * node;
      #endif
      #ifdef NEW_TREE
         GtkTreeStore * store;
         GtkTreeIter iter;
      #endif

   public:
      string text;
      void * data;   // odkaz na uzel (CmmBasic *) pro klik do stromu

   public:
      #ifndef NEW_TREE
         void setup (GtkWidget * tree_param, GtkCTreeNode * above);
      #endif
      #ifdef NEW_TREE
         void setup (GtkTreeStore * store_param, GtkTreeIter * above);
      #endif

   public:
      TreeItem ();
      void setText (string s);
      void setData (void * d);
      void add (TreeItem * item);

      friend class TreeView;
};

#endif /* __PROG_TREE__ */

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
