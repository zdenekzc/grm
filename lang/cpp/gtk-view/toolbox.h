#ifndef __PROG_TOOLBOX__
#define __PROG_TOOLBOX__

#include <gtk/gtk.h>

#if GTK_CHECK_VERSION (3,0,0)
   #define NEW_TOOLBOX
#elif GTK_CHECK_VERSION (2,0,0)
   #ifdef NEW_TOOLS
      #define NEW_TOOLBOX
   #endif
#endif

#include <string>
using std::string;

#ifdef NEW_TOOLBOX
   #include <vector>
   using std::vector;
#endif

class Toolbox
{
   private:
      #ifdef NEW_TOOLBOX
         GtkTreeStore * store;
         GtkCellRenderer * renderer;
         GtkTreeViewColumn * column;
         vector < GtkTreeIter > stack;
      #else
         GtkCTreeNode * current;
         void Component (GtkType type);
      #endif
   public:
      GtkWidget * handle;
      Toolbox ();

      void open (string txt, bool leaf = false);
      void add (string txt);
      void close ();

      void introspection ();
};

#endif /* __PROG_TOOLBOX__ */

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
