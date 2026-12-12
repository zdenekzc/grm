#ifndef __PROG_EDIT__
#define __PROG_EDIT__

#include <gtk/gtk.h>

// #ifdef NEW_TOOLS
   #if GTK_CHECK_VERSION (2,0,0)
      #define NEW_EDIT
   #endif
// #endif

#include <string>
using std::string;

class Edit
{
   public:
      GtkWidget * handle;

   public:
      Edit ();
      void setText (string text);
      string getText ();
};

#endif /* __PROG_EDIT__ */

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
