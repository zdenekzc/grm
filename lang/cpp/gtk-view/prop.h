#ifndef __PROG_PROP__
#define __PROG_PROP__

#include <gtk/gtk.h>

#if GTK_CHECK_VERSION (3,0,0)
  #define NEW_PROP
#elif GTK_CHECK_VERSION (2,0,0)
  #ifdef NEW_TOOLS
    #define NEW_PROP
  #endif
#endif

#include <string>
using std::string;

#include <vector>
using std::vector;

typedef vector <string> StringList;

class PropertyView;
class PropertyItem;

class PropertyView
{
   private:
      #ifdef NEW_PROP
         GtkTreeStore * store;
         GtkCellRenderer * name_renderer;
         GtkTreeViewColumn * name_column;
         GtkCellRenderer * value_renderer;
         GtkTreeViewColumn * value_column;
      #else
         GtkCTreeNode * current;
      #endif
   public:
      GtkWidget * handle;
      PropertyView ();
      void example ();
      void clear ();
      void setSimple (bool simple = true);   // jen text Name/Value
      friend class PropertyItem;
};

class PropertyItem
{
   private:
      GtkWidget * lab;
      GtkWidget * combo;
      GtkWidget * entry;
      GtkWidget * list;
      GtkWidget * btn;

   public:
      string name;
      string value;
      string tooltip;

      StringList value_list;

      bool dialog;
      bool color_dialog;
      bool file_dialog;

   private:
      #ifndef NEW_PROP
         void setupListbox ();
      #endif

   public:
      PropertyItem () :
         lab (NULL), combo (NULL), entry (NULL), list (NULL), btn (NULL),
         dialog (FALSE), color_dialog (FALSE), file_dialog (FALSE)
         { }

      void setup (PropertyView * view, int line);
};

#endif /* __PROG_PROP__ */

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
