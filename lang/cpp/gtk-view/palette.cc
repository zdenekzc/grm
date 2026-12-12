
/* palette.cc */

#include "palette.h"
#include <string.h> // strlen

#if GTK_CHECK_VERSION (2,0,0)
   #define GTK2
#endif

#if GTK_CHECK_VERSION (3,0,0)
   #define GTK3      // gint len = strlen (txt);
#endif

#ifndef GTK4
const guint INFO_STRING = 0;
const guint INFO_OBJECT = 1;

const int target_count = 1;
const GtkTargetEntry target_table [target_count] =
      { // { (gchar *) "STRING",     0, INFO_STRING },
        // { (gchar *) "text/plain", 0, INFO_STRING },
        { (gchar *) "application/x-object", GTK_TARGET_SAME_APP, INFO_OBJECT } };
#endif

inline char * conv_empty (string s)
// convert empty string to ""
{
   if (s == "")
      return g_strdup ("");
   else
      return g_strdup (s.c_str ());
}

inline char * conv_null (string s)
// convert empty string to NULL
{
   if (s == "")
      return NULL;
   else
      return g_strdup (s.c_str ());
}

#ifdef GTK2
GtkWidget * load_icon (string fileName)
{
   GtkWidget * result = NULL;
   if (fileName != "")
   {
      // GError * error = NULL; // NULL is important
      // GdkPixbuf * pixbuf = gdk_pixbuf_new_from_file (conv_empty (fileName), & error);
      GdkPixbuf * pixbuf = gdk_pixbuf_new_from_file (conv_empty (fileName), NULL);
      if (pixbuf != NULL)
          result = gtk_image_new_from_pixbuf (pixbuf);

   }
   return result;
}

#else

static GtkWidget * GlobForm = NULL;
static GdkWindow * GlobWin = NULL;

GtkWidget * load_icon (string fileName)
{
   GtkWidget * result = NULL;

   if (GlobForm == NULL)
   {
      GlobForm = gtk_window_new (GTK_WINDOW_POPUP);
      gtk_widget_realize (GlobForm);
      GlobWin = GlobForm->window;
   }

   if (fileName != "")
   {
      if (GlobWin == NULL)
          g_message ("GlobalWin is NULL");

      #if 0
      /* XPM data of Open-File icon */
      static const char * xpm_data[] = {
      "16 16 3 1",
      "       c None",
      ".      c #000000000000",
      "X      c #FFFFFFFFFFFF",
      "                ",
      "   ......       ",
      "   .XXX.X.      ",
      "   .XXX.XX.     ",
      "   .XXX.XXX.    ",
      "   .XXX.....    ",
      "   .XXXXXXX.    ",
      "   .XXXXXXX.    ",
      "   .XXXXXXX.    ",
      "   .XXXXXXX.    ",
      "   .XXXXXXX.    ",
      "   .XXXXXXX.    ",
      "   .XXXXXXX.    ",
      "   .........    ",
      "                ",
      "                "};

      GdkBitmap * mask = NULL;
      GdkPixmap * pixmap = gdk_pixmap_create_from_xpm_d
                              (GlobWin, /* GdkDrawable */
                               NULL,
                               NULL, /* transparent_color */
                               ( gchar * * ) xpm_data);
      #endif

      GdkBitmap * mask = NULL;
      GdkPixmap * pixmap = gdk_pixmap_create_from_xpm
                              (GlobWin, /* GdkDrawable */
                               NULL,
                               NULL, /* transparent_color */
                               conv_empty (fileName));

                              if (pixmap == NULL)
          g_message ("pixmap is NULL, fileName=%s", conv_empty (fileName));

      if (pixmap != NULL)
         // allocate new GtkPixmap object
         result = gtk_pixmap_new (pixmap, mask);
   }
   return result;
}
#endif

#ifdef GTK2
GdkPixbuf * load_pixbuf (string fileName)
{
   GdkPixbuf * result = NULL;
   if (fileName != "")
   {
      // GError * error = NULL;
      result = gdk_pixbuf_new_from_file (conv_empty (fileName), NULL);
   }
   return result;
}
#endif

/******************************** PALETTE *********************************/

Palette::Palette ()
{
   handle = gtk_notebook_new ();
}

void Palette::addPage (PalettePage * page)
{
   gtk_notebook_append_page (GTK_NOTEBOOK (handle), page->toolbar, page->lab);
}

/****************************** PALETTE PAGE ******************************/

PalettePage::PalettePage ()
{
   // label
   lab = gtk_label_new ("");
   gtk_widget_show (lab);

   // toolbar
   #ifdef GTK4
      toolbar = gtk_box_new (GTK_ORIENTATION_HORIZONTAL, 0);
   #else
      #ifdef GTK2
         toolbar = gtk_toolbar_new ();
      #else
         toolbar = gtk_toolbar_new (GTK_ORIENTATION_HORIZONTAL, GTK_TOOLBAR_BOTH);
         gtk_toolbar_set_tooltips (GTK_TOOLBAR (toolbar), true);
      #endif
   #endif
}

void PalettePage::setText (string s)
{
   gtk_label_set_text (GTK_LABEL (lab), conv_empty (s));
}

void PalettePage::addItem (PaletteItem * item)
{
   item->setup (toolbar);
}

/****************************** PALETTE ITEM ******************************/

#ifndef GTK4

void onDragDataGet (GtkWidget * widget,
                    GdkDragContext * context,
                    GtkSelectionData * sel_data,
                    guint info,
                    guint time,
                    gpointer user_data)
{
   g_message ("onDragDataGet");
   if (info == INFO_STRING)
   {
      const gchar * txt = (const gchar *) user_data;
      g_message ("onDragDataGet string=%s", txt);
      #ifdef GTK2
         gtk_selection_data_set_text (sel_data, txt, -1);
      #else
         gint len = strlen (txt);
         gtk_selection_data_set
            (sel_data,
             GDK_SELECTION_TYPE_STRING,
             8,
             ( const guchar * ) txt, // send address of 'ptr' variable
             len);  // size of 'ptr' variable
      #endif
   }
   if (info == INFO_OBJECT)
   {
      const gchar * txt = (const gchar *) user_data;
      g_message ("onDragDataGet object=%s", txt);
      #ifdef GTK2
         gtk_selection_data_set_text (sel_data, txt, -1);
      #else
         gint len = strlen (txt);
         gtk_selection_data_set
            (sel_data,
             GDK_SELECTION_TYPE_STRING,
             8,
             ( const guchar * ) txt, // send address of 'ptr' variable
             len);  // size of 'ptr' variable
      #endif
   }
}
#endif

PaletteItem::PaletteItem() :
   button (NULL)
{
}

void PaletteItem::setup (GtkWidget * toolbar)
{
   #ifndef GTK4
       #ifdef NEW_PALETTE
          button = gtk_tool_button_new (load_icon (icon), conv_empty (text));

          gtk_toolbar_insert (GTK_TOOLBAR (toolbar),
                              button,
                              -1); // -1 ... add last
       #else
          button = gtk_toolbar_append_item
                      (GTK_TOOLBAR (toolbar),
                       conv_empty (text),
                       conv_null (tooltip),
                       NULL, // private tool tip
                       load_icon (icon),
                       NULL, // calback
                       NULL // user data
                       );
       #endif

       /* drag source */

       gtk_drag_source_set
          (GTK_WIDGET (button),
           GDK_BUTTON1_MASK, // start_button_mask
           target_table, target_count,
           GdkDragAction (GDK_ACTION_COPY | GDK_ACTION_MOVE | GDK_ACTION_LINK)); // source_action

       #ifdef GTK2
          // gtk_drag_source_set_icon_pixbuf (GTK_WIDGET (button), load_pixbuf (icon));
       #endif


       #ifdef GTK2
          g_signal_connect
             (G_OBJECT (button), "drag_data_get",
              G_CALLBACK (onDragDataGet), conv_empty (text));
       #else
          gtk_signal_connect
             (GTK_OBJECT (button), "drag_data_get",
              GTK_SIGNAL_FUNC (onDragDataGet), conv_empty (text));
       #endif
   #endif
}

/**************************************************************************/

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
