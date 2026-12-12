#ifndef __PROG_PALETTE__
#define __PROG_PALETTE__

#include <gtk/gtk.h>

#if GTK_CHECK_VERSION (4,0,0)
   #define GTK4
#elif GTK_CHECK_VERSION (3,0,0)
   #define NEW_PALETTE
#elif GTK_CHECK_VERSION (2,0,0)
   #ifdef NEW_TOOLS
     #define NEW_PALETTE
   #endif
#endif

#include <string>
using std::string;

class Palette;
class PalettePage;
class PaletteItem;

class Palette
{
   public:
      GtkWidget * handle;

   public:
      Palette ();
      void addPage (PalettePage * page);
};

class PalettePage
{
   public:
      GtkWidget * lab;
      GtkWidget * toolbar;

   public:
      PalettePage ();
      void addItem (PaletteItem * item);
      void setText (string s);
};

class PaletteItem
{
   private:
      #ifdef GTK4
         GtkWidget * button;
      #elif defined (NEW_PALETTE)
         GtkToolItem * button;
      #else
         GtkWidget * button;
      #endif

   public:
      string text;
      string tooltip;
      string icon;

   public:
      void setup (GtkWidget * toolbar);

   public:
      PaletteItem ();
      void setText (string s) { text = s; }
      void setTooltip (string s) { tooltip = s; }
      void setIcon (string s) { icon = s; }
};

#endif /* __PROG_PALETTE__ */

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
