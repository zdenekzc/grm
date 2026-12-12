
/* win.cc */

#include "win.h"

#include <unistd.h>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

#include "cmm_parser.h"    // Parser + tridy Cmm* (generovane z cmm.g)
#include "cmm_product.h"   // Product (TextOutput) - vystup bez souboru
#include "inf.h"           // error_jump: chyby parseru bez vyjimek

#if GTK_CHECK_VERSION (2,0,0)
   #define GTK2
#endif

#if GTK_CHECK_VERSION (3,0,0)
   #define GTK3
#endif

#if GTK_CHECK_VERSION (4,0,0)
   #define GTK4
#endif

// GTK1 nema G_CALLBACK (glib 1.2); connect () ho pouziva pro GTK2/3
#ifndef G_CALLBACK
   #define G_CALLBACK(f) ((GtkSignalFunc) (f))
#endif

/* prepnuti stranky notebooku: GTK1 ma gtk_notebook_set_page */
static void show_page (GtkWidget * notebook, GtkWidget * page)
{
   #ifdef GTK2
      gtk_notebook_set_current_page (GTK_NOTEBOOK (notebook),
         gtk_notebook_page_num (GTK_NOTEBOOK (notebook), page));
   #else
      gtk_notebook_set_page (GTK_NOTEBOOK (notebook),
         gtk_notebook_page_num (GTK_NOTEBOOK (notebook), page));
   #endif
}

inline char * conv_empty (string s)
{
   if (s == "")
      return g_strdup ("");
   else
      return g_strdup (s.c_str ());
}

/* binarka je v <root>/lang/_build/cpp-gtk-view: 4x dirname od souboru */
static std::string project_root ()
{
   char buf [4096];
   ssize_t len = readlink ("/proc/self/exe", buf, sizeof (buf) - 1);
   if (len <= 0)
      return ".";
   buf [len] = '\0';
   std::string path = buf;
   for (int i = 0 ; i < 4 ; i++) {
      size_t pos = path.find_last_of ('/');
      if (pos == std::string::npos)
         return ".";
      path = path.substr (0, pos);
   }
   return path;
}

static std::string base_name (const std::string & path)
{
   size_t pos = path.find_last_of ('/');
   return pos == std::string::npos ? path : path.substr (pos + 1);
}

static bool read_file (const std::string & path, std::string & text)
{
   std::ifstream input (path.c_str (), std::ios::binary);
   if (! input)
      return false;
   std::ostringstream buf;
   buf << input.rdbuf ();
   text = buf.str ();
   return true;
}

/* ---------------------------------------------------------------------- */
/* sbirac PropertyIfc: plni PropertyView z generovanych properties ()      */

class PropertyFiller : public PropertyIfc
{
   PropertyView * view;
   int line;

   void row (const std::string & name, const std::string & value) {
      PropertyItem * item = new PropertyItem;
      item->name = name;
      item->value = value;
      item->setup (view, line ++);
   }

public:
   PropertyFiller (PropertyView * v) : view (v), line (1) { }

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
/* sbirac TreeIfc: stavi strom AST z generovanych subitems ()              */

class TreeFiller : public TreeIfc
{
   std::vector<CmmBasic *> * nodes;
   TreeItem * parent;
   int depth;

public:
   TreeFiller (std::vector<CmmBasic *> * n, TreeItem * p, int d)
      : nodes (n), parent (p), depth (d) { }

   void add (string name, CmmBasic * value) override {
      if (value == nullptr || depth > 12)
         return;   // pojistka proti zacykleni
      std::string label = name + ": " + value->type_name ();
      TreeItem * item = new TreeItem;
      item->setText (label);
      item->setData (value);
      nodes->push_back (value);
      parent->add (item);
      TreeFiller filler (nodes, item, depth + 1);
      value->subitems (&filler);
   }
};

/* ---------------------------------------------------------------------- */

#ifndef GTK4
void menu_bar_add (GtkWidget * mainMenu, GtkWidget * menuItem)
{
   #ifdef GTK2
      // GTK2 i GTK3: menu bar i menu jsou GtkMenuShell
      gtk_menu_shell_append (GTK_MENU_SHELL (mainMenu), menuItem);
   #else
      gtk_menu_bar_append (GTK_MENU_BAR (mainMenu), menuItem);
   #endif
}

void menu_add (GtkWidget * mainMenu, GtkWidget * menuItem)
{
   #ifdef GTK2
      gtk_menu_shell_append (GTK_MENU_SHELL (mainMenu), menuItem);
   #else
      gtk_menu_append (GTK_MENU (mainMenu), menuItem);
   #endif
}
#endif

#ifdef GTK3
void connect (GtkWidget * widget,
              const gchar * name,
              GCallback func,
              gpointer data)
{
   g_signal_connect (G_OBJECT (widget), name, func, data);
}
#elif defined (GTK2)
void connect (GtkWidget * widget,
              const gchar * name,
              GCallback func,
              gpointer data)
{
   gtk_signal_connect (GTK_OBJECT (widget), name, func, data);
}
#else
void connect (GtkWidget * widget,
              const gchar * name,
              GtkSignalFunc func,
              gpointer data)
{
   gtk_signal_connect (GTK_OBJECT (widget), name, func, data);
}
#endif

/********************************* BUILDER ********************************/

void Window::loadUI (string fileName)
{
    #ifdef GTK2
       TreeItem * branch = new TreeItem;
       branch->setText (fileName);
       tree->add (branch);

       GtkBuilder * builder = gtk_builder_new ();
       gtk_builder_add_from_file (builder, conv_empty (fileName), NULL);
       GSList * iter = gtk_builder_get_objects (builder);
       // GSList * iter = list;
       while (iter != NULL)
       {
          char * name = static_cast <char *> (iter->data);
          TreeItem * item = new TreeItem;
          g_message ("field %s", name);
          item->setText ("name " + string (name));
          branch->add (item);
          iter = g_slist_next (iter);
       }

       GObject * obj = gtk_builder_get_object (builder, "dialog1");
       #ifdef GTK4
          gtk_widget_show (GTK_WIDGET (obj));
       #else
          gtk_widget_show_all (GTK_WIDGET (obj));
       #endif
       // g_slist_free(list);
    #endif
}

/********************************* WINDOW *********************************/

#ifdef GTK4
   GtkApplication *app;

   static void on_window_destroy (GtkWidget * widget, gpointer data)
   {
      (void) widget;
      (void) data;
      if (app != NULL)
         g_application_quit (G_APPLICATION (app));
   }
#endif

Window::Window () :
   handle (nullptr),
   palette (nullptr),
   toolbox (nullptr),
   tree (nullptr),
   notebook (nullptr),
   edit (nullptr),
   prop (nullptr),
   statusbar (nullptr),
   source_page (nullptr),
   output_page (nullptr),
   output_view (nullptr),
   parse_ok (false)
{
   #ifdef GTK4
      handle = gtk_application_window_new (app);
      gtk_window_set_default_size (GTK_WINDOW (handle), 1400, 900);
      connect (handle, "destroy", G_CALLBACK (on_window_destroy), NULL);
      GtkWidget * vbox = gtk_box_new (GTK_ORIENTATION_VERTICAL, 0);
      gtk_window_set_child (GTK_WINDOW (handle), vbox);
   #else
      handle = gtk_window_new (GTK_WINDOW_TOPLEVEL);
      gtk_window_set_default_size (GTK_WINDOW (handle), 1400, 900);
      connect (handle, "destroy", gtk_main_quit, NULL);
      GtkWidget * vbox = gtk_vbox_new (false, 0);
      gtk_container_add (GTK_CONTAINER (handle), vbox);
   #endif

   /* menu */

   #ifndef GTK4
      GtkWidget * mainMenu = gtk_menu_bar_new ();
      gtk_box_pack_start (GTK_BOX (vbox), mainMenu, FALSE, FALSE, 0);

      GtkWidget * fileItem = gtk_menu_item_new_with_label ("File");
      menu_bar_add (mainMenu, fileItem);

      GtkWidget * fileMenu = gtk_menu_new ();
      gtk_menu_item_set_submenu (GTK_MENU_ITEM (fileItem), fileMenu);

      GtkWidget * openItem = gtk_menu_item_new_with_label ("Open .cc");
      menu_add (fileMenu, openItem);
      connect (openItem, "activate", G_CALLBACK (cb_open), this);

      GtkWidget * parseItem = gtk_menu_item_new_with_label ("Parse C--");
      menu_add (fileMenu, parseItem);
      connect (parseItem, "activate", G_CALLBACK (cb_parse), this);

      GtkWidget * quitItem = gtk_menu_item_new_with_label ("Quit");
      menu_add (fileMenu, quitItem);
      connect (quitItem, "activate", gtk_main_quit, NULL);
   #endif

   /* palette */

   palette = new Palette;
   #ifdef GTK4
      gtk_box_append (GTK_BOX (vbox), palette->handle);
   #else
      gtk_box_pack_start (GTK_BOX (vbox), palette->handle, FALSE, FALSE, 0);
   #endif

   PalettePage * page = new PalettePage;
   page->setText ("components");
   palette->addPage (page);

   #ifdef GTK4
      gtk_widget_show (handle);
   #else
      gtk_widget_show_all (handle); // load_icon, GTK 1, !?
   #endif
   PaletteItem * item = new PaletteItem;
   item->setText ("button");
   item->setTooltip ("GtkButton");
   #ifdef GTK2
      item->setIcon ("/usr/share/glade/pixmaps/hicolor/22x22/actions/widget-gtk-button.png");
   #elif defined (GTK1_ICONS)
      item->setIcon ("/abc/icons/glade1/button.xpm");
   #endif
   page->addItem (item);

   item = new PaletteItem;
   item->setText ("entry");
   item->setTooltip ("GtkEntry");
   #ifdef GTK2
      item->setIcon ("/usr/share/glade/pixmaps/hicolor/22x22/actions/widget-gtk-entry.png");
   #elif defined (GTK1_ICONS)
      item->setIcon ("/abc/icons/glade1/entry.xpm");
   #endif
   page->addItem (item);

   item = new PaletteItem;
   item->setText ("tree");
   item->setTooltip ("GtkTreeView");
   #ifdef GTK2
      item->setIcon ("/usr/share/glade/pixmaps/hicolor/22x22/actions/widget-gtk-treeview.png");
   #elif defined (GTK1_ICONS)
      item->setIcon ("/abc/icons/glade1/ctree.xpm");
   #endif
   page->addItem (item);

   PalettePage * colorPage = new PalettePage;
   colorPage->setText ("colors");
   palette->addPage (colorPage);

   /* hbox */

   #ifdef GTK4
      GtkWidget * hpaned1 = gtk_paned_new (GTK_ORIENTATION_HORIZONTAL);
      gtk_box_append (GTK_BOX (vbox), hpaned1);
   #else
      GtkWidget * hpaned1 = gtk_hpaned_new ();
      gtk_container_add (GTK_CONTAINER (vbox), hpaned1);
   #endif

   /* toolbox */

   toolbox = new Toolbox;
   toolbox->introspection ();

   #ifdef GTK4
      GtkWidget * scroll = gtk_scrolled_window_new ();
      gtk_scrolled_window_set_policy (GTK_SCROLLED_WINDOW (scroll), GTK_POLICY_AUTOMATIC, GTK_POLICY_AUTOMATIC);
      gtk_scrolled_window_set_child (GTK_SCROLLED_WINDOW (scroll), toolbox->handle);
      gtk_paned_set_start_child (GTK_PANED (hpaned1), scroll);
   #else
      GtkWidget * scroll = gtk_scrolled_window_new (NULL, NULL);
      gtk_scrolled_window_set_policy (GTK_SCROLLED_WINDOW (scroll), GTK_POLICY_AUTOMATIC, GTK_POLICY_AUTOMATIC);
      gtk_scrolled_window_add_with_viewport (GTK_SCROLLED_WINDOW (scroll), toolbox->handle);
      gtk_container_add (GTK_CONTAINER (hpaned1), scroll);
   #endif

   /* tree (AST) */

   #ifdef GTK4
       GtkWidget * hpaned2 = gtk_paned_new (GTK_ORIENTATION_HORIZONTAL);
       gtk_paned_set_end_child (GTK_PANED (hpaned1), hpaned2);
   #else
       GtkWidget * hpaned2 = gtk_hpaned_new ();
       gtk_container_add (GTK_CONTAINER (hpaned1), hpaned2);
   #endif

   tree = new TreeView;
   #ifdef GTK2
      connect (tree->handle, "row-activated", G_CALLBACK (cb_tree_activated), this);
   #else
      gtk_signal_connect (GTK_OBJECT (tree->handle), "tree_select_row",
                          GTK_SIGNAL_FUNC (cb_tree_activated), this);
   #endif

   #ifdef GTK4
      GtkWidget * scroll2 = gtk_scrolled_window_new ();
      gtk_scrolled_window_set_policy (GTK_SCROLLED_WINDOW (scroll2), GTK_POLICY_AUTOMATIC, GTK_POLICY_AUTOMATIC);
      gtk_scrolled_window_set_child (GTK_SCROLLED_WINDOW (scroll2), tree->handle);
      gtk_paned_set_start_child (GTK_PANED (hpaned2), scroll2);
   #else
      GtkWidget * scroll2 = gtk_scrolled_window_new (NULL, NULL);
      gtk_scrolled_window_set_policy (GTK_SCROLLED_WINDOW (scroll2), GTK_POLICY_AUTOMATIC, GTK_POLICY_AUTOMATIC);
      gtk_scrolled_window_add_with_viewport (GTK_SCROLLED_WINDOW (scroll2), tree->handle);
      gtk_container_add (GTK_CONTAINER (hpaned2), scroll2);
   #endif

   /* notebook: Source + Parser output */

   #ifdef GTK4
      GtkWidget * hpaned3 = gtk_paned_new (GTK_ORIENTATION_HORIZONTAL);
      gtk_paned_set_end_child (GTK_PANED (hpaned2), hpaned3);
   #else
      GtkWidget * hpaned3 = gtk_hpaned_new ();
      gtk_container_add (GTK_CONTAINER (hpaned2), hpaned3);
   #endif

   notebook = gtk_notebook_new ();
   #ifdef GTK4
      gtk_paned_set_start_child (GTK_PANED (hpaned3), notebook);
   #else
      gtk_container_add (GTK_CONTAINER (hpaned3), notebook);
   #endif

   /* source */

   edit = new Edit;
   edit->setText ("// File > Open .cc, then File > Parse C--\n");

   #ifdef GTK4
      source_page = gtk_scrolled_window_new ();
      gtk_scrolled_window_set_child (GTK_SCROLLED_WINDOW (source_page), edit->handle);
   #else
      source_page = gtk_scrolled_window_new (NULL, NULL);
      gtk_scrolled_window_set_policy (GTK_SCROLLED_WINDOW (source_page), GTK_POLICY_AUTOMATIC, GTK_POLICY_AUTOMATIC);
      gtk_container_add (GTK_CONTAINER (source_page), edit->handle);
      #ifndef GTK2
         // GTK1: GtkText scroluje pres adjustmenty scrolled window
         gtk_text_set_adjustments (GTK_TEXT (edit->handle),
            gtk_scrolled_window_get_hadjustment (GTK_SCROLLED_WINDOW (source_page)),
            gtk_scrolled_window_get_vadjustment (GTK_SCROLLED_WINDOW (source_page)));
      #endif
   #endif
   gtk_notebook_append_page (GTK_NOTEBOOK (notebook), source_page,
                             gtk_label_new ("Source"));

   /* Parser output */

   #ifdef GTK2
      output_view = gtk_text_view_new ();
      gtk_text_view_set_editable (GTK_TEXT_VIEW (output_view), false);
      gtk_text_view_set_wrap_mode (GTK_TEXT_VIEW (output_view), GTK_WRAP_NONE);
   #else
      // GTK1: obycejny GtkText (GtkTextView neexistuje)
      output_view = gtk_text_new (NULL, NULL);
      gtk_text_set_editable (GTK_TEXT (output_view), false);
   #endif

   #ifdef GTK4
      output_page = gtk_scrolled_window_new ();
      gtk_scrolled_window_set_child (GTK_SCROLLED_WINDOW (output_page), output_view);
   #else
      output_page = gtk_scrolled_window_new (NULL, NULL);
      gtk_scrolled_window_set_policy (GTK_SCROLLED_WINDOW (output_page), GTK_POLICY_AUTOMATIC, GTK_POLICY_AUTOMATIC);
      gtk_container_add (GTK_CONTAINER (output_page), output_view);
      #ifndef GTK2
         gtk_text_set_adjustments (GTK_TEXT (output_view),
            gtk_scrolled_window_get_hadjustment (GTK_SCROLLED_WINDOW (output_page)),
            gtk_scrolled_window_get_vadjustment (GTK_SCROLLED_WINDOW (output_page)));
      #endif
   #endif
   gtk_notebook_append_page (GTK_NOTEBOOK (notebook), output_page,
                             gtk_label_new ("Parser output"));

   /* properties */

   #ifdef GTK4
      GtkWidget * hpaned4 = gtk_paned_new (GTK_ORIENTATION_HORIZONTAL);
      gtk_paned_set_end_child (GTK_PANED (hpaned3), hpaned4);
   #else
      GtkWidget * hpaned4 = gtk_hpaned_new ();
      gtk_container_add (GTK_CONTAINER (hpaned3), hpaned4);
   #endif

   #ifdef GTK4
      gtk_paned_set_position (GTK_PANED (hpaned1), 50);
      gtk_paned_set_position (GTK_PANED (hpaned2), 50);
      gtk_paned_set_position (GTK_PANED (hpaned3), 50);
      gtk_paned_set_position (GTK_PANED (hpaned4), 50);
   #else
      gtk_paned_set_position (GTK_PANED (hpaned1), 250);
      gtk_paned_set_position (GTK_PANED (hpaned2), 500);
      gtk_paned_set_position (GTK_PANED (hpaned3), 900);
      gtk_paned_set_position (GTK_PANED (hpaned4), 1150);
   #endif

   prop = new PropertyView;
   #ifdef GTK4
      gtk_paned_set_end_child (GTK_PANED (hpaned4), prop->handle);
   #else
      gtk_container_add (GTK_CONTAINER (hpaned4), prop->handle);
   #endif

   /* statusbar */

   statusbar = gtk_statusbar_new ();
   gtk_statusbar_push (GTK_STATUSBAR (statusbar), 1, "O.K.");
   #ifdef GTK4
      gtk_box_append (GTK_BOX (vbox), statusbar);
   #else
      gtk_box_pack_start (GTK_BOX (vbox), statusbar, FALSE, FALSE, 0);
   #endif

   #ifdef GTK4
      gtk_widget_show (handle);
   #else
      gtk_widget_show_all (handle);
   #endif
}

void Window::showStatus (const std::string & msg)
{
   gtk_statusbar_push (GTK_STATUSBAR (statusbar), 1, msg.c_str ());
}

/* ---------------------------------------------------------------------- */
/* otevreni souboru                                                       */

void Window::openFile (const std::string & path)
{
   std::string text;
   if (! read_file (path, text)) {
      showStatus ("Cannot open file: " + path);
      return;
   }
   edit->setText (text);
   source_path = path;
   gtk_notebook_set_tab_label_text (GTK_NOTEBOOK (notebook), source_page,
                                    base_name (path).c_str ());
   show_page (notebook, source_page);
   showStatus ("opened " + path);
}

/* ---------------------------------------------------------------------- */
/* Parse C--                                                              */

void Window::parseSource ()
{
   parse_ok = false;
   parse_error.clear ();
   output_text.clear ();

   tree->clear ();
   prop->clear ();
   ast_nodes.clear ();

   /* parser/lexer hlasi chyby pres longjmp (inf.h), ne vyjimkami;
      zdroj se bere z editoru (openString), takze jde parsovat i neulozeny text */
   CmmStatSect * ast = nullptr;
   error_jump_ready = true;
   if (setjmp (error_jump) == 0) {
      Parser p;
      p.openString (edit->getText ());
      p.nextToken ();
      ast = p.parse_declaration_list ();
      parse_ok = true;
   } else {
      parse_error = "parse error: " + last_error_msg + " (" +
                    last_error_file_name + ":" +
                    std::to_string (last_error_line) + ":" +
                    std::to_string (last_error_column) + ")";
   }
   error_jump_ready = false;

   if (ast != nullptr) {
      std::string label = "root: " + ast->type_name ();
      TreeItem * root = new TreeItem;
      root->setText (label);
      root->setData (ast);
      tree->add (root);
      ast_nodes.push_back (ast);
      TreeFiller filler (& ast_nodes, root, 1);
      ast->subitems (& filler);
      fillProperties (ast);

      /* produkt: soubor pres cmm_comp (realne predikaty, jako fltk-view),
         jinak generovany produkt se stuby */
      if (! source_path.empty ()) {
         std::string cmd = "python3 '" + project_root () +
            "/lang/vala/view/product.py' '" + source_path + "' 2>&1";
         FILE * pipe = popen (cmd.c_str (), "r");
         if (pipe != nullptr) {
            char buf [4096];
            size_t len;
            while ((len = fread (buf, 1, sizeof (buf), pipe)) > 0)
               output_text.append (buf, len);
            pclose (pipe);
         }
      }
      if (output_text.empty ()) {
         Product prod;
         prod.send_declaration_list (ast);
         output_text = prod.toString ();
      }
   }

   #ifdef GTK2
      GtkTextBuffer * buf = gtk_text_view_get_buffer (GTK_TEXT_VIEW (output_view));
      gtk_text_buffer_set_text (buf, output_text.c_str (), -1);
   #else
      gtk_editable_delete_text (GTK_EDITABLE (output_view), 0, -1);
      gtk_text_insert (GTK_TEXT (output_view), NULL, NULL, NULL,
                       output_text.c_str (), -1);
   #endif
   show_page (notebook, output_page);

   if (! parse_error.empty ())
      showStatus (parse_error);
   else
      showStatus ("parsed " + std::to_string (ast_nodes.size ()) + " nodes");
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

void Window::fillTree (CmmBasic * tree_node)
{
   (void) tree_node;   // strom se stavi v parseSource (koren + TreeFiller)
}

void Window::jumpToNode (CmmBasic * node)
{
   if (node == nullptr || node->src_line <= 0)
      return;
   #ifdef GTK2
      GtkTextBuffer * buf = gtk_text_view_get_buffer (GTK_TEXT_VIEW (edit->handle));
      GtkTextIter start;
      GtkTextIter end;
      gtk_text_buffer_get_iter_at_line (buf, & start, node->src_line - 1);
      end = start;
      if (! gtk_text_iter_ends_line (& end))
         gtk_text_iter_forward_to_line_end (& end);
      gtk_text_buffer_select_range (buf, & start, & end);
      show_page (notebook, source_page);
      gtk_widget_grab_focus (edit->handle);
      GtkTextMark * mark = gtk_text_buffer_create_mark (buf, NULL, & start, TRUE);
      gtk_text_view_scroll_mark_onscreen (GTK_TEXT_VIEW (edit->handle), mark);
   #else
      // GTK1: GtkText je GtkEditable - pozice v textu, ne iteratory
      std::string text = edit->getText ();
      int pos = 0;
      for (int i = 1 ; i < node->src_line && pos < (int) text.size () ; i++) {
         size_t p = text.find ('\n', pos);
         if (p == std::string::npos) {
            pos = (int) text.size ();
            break;
         }
         pos = (int) p + 1;
      }
      int end = pos;
      while (end < (int) text.size () && text [end] != '\n')
         end ++;
      gtk_editable_set_position (GTK_EDITABLE (edit->handle), pos);
      gtk_editable_select_region (GTK_EDITABLE (edit->handle), pos, end);
      show_page (notebook, source_page);
      gtk_widget_grab_focus (edit->handle);
      // svisly posun na radek (GtkAdjustment nema iteratory)
      GtkAdjustment * vadj = gtk_scrolled_window_get_vadjustment
         (GTK_SCROLLED_WINDOW (source_page));
      int lines = 1;
      for (size_t i = 0 ; i < text.size () ; i++)
         if (text [i] == '\n')
            lines ++;
      double range = vadj->upper - vadj->page_size;
      if (range > 0)
         gtk_adjustment_set_value (vadj, range * (node->src_line - 1) / lines);
   #endif
}

/* ---------------------------------------------------------------------- */
/* callbacks                                                              */

#ifndef GTK2
/* GTK1: GtkFileSelection, signaly ok_button/cancel_button */
static void fs_ok (GtkWidget * widget, gpointer data)
{
   (void) widget;
   GtkWidget * fs = (GtkWidget *) data;
   Window * win = (Window *) gtk_object_get_data (GTK_OBJECT (fs), "window");
   char * name = gtk_file_selection_get_filename (GTK_FILE_SELECTION (fs));
   if (win != nullptr && name != nullptr)
      win->openFile (name);
   gtk_widget_destroy (fs);
}

static void fs_cancel (GtkWidget * widget, gpointer data)
{
   (void) widget;
   gtk_widget_destroy ((GtkWidget *) data);
}
#endif

#ifdef GTK4
/* GTK4: GtkFileDialog je asynchronni, GtkFileChooserDialog neexistuje */
static void on_file_opened (GObject * source, GAsyncResult * result, gpointer data)
{
   GtkFileDialog * dialog = GTK_FILE_DIALOG (source);
   GError * error = NULL;
   GFile * file = gtk_file_dialog_open_finish (dialog, result, & error);
   if (file != NULL) {
      char * path = g_file_get_path (file);
      if (path != NULL) {
         ((Window *) data)->openFile (path);
         g_free (path);
      }
      g_object_unref (file);
   }
   if (error != NULL)
      g_error_free (error);
}
#endif

void Window::cb_open (GtkWidget * widget, gpointer data)
{
   (void) widget;
   Window * win = (Window *) data;

#ifdef GTK4
   GtkFileDialog * dialog = gtk_file_dialog_new ();
   gtk_file_dialog_set_title (dialog, "Open a .cc file");

   GtkFileFilter * filter = gtk_file_filter_new ();
   gtk_file_filter_set_name (filter, "C-- sources (*.cc, *.cpp, *.h)");
   gtk_file_filter_add_pattern (filter, "*.cc");
   gtk_file_filter_add_pattern (filter, "*.cpp");
   gtk_file_filter_add_pattern (filter, "*.h");

   GListStore * filters = g_list_store_new (GTK_TYPE_FILE_FILTER);
   g_list_store_append (filters, filter);
   gtk_file_dialog_set_filters (dialog, G_LIST_MODEL (filters));
   g_object_unref (filters);

   gtk_file_dialog_open (dialog, GTK_WINDOW (win->handle), NULL,
                         on_file_opened, win);
   g_object_unref (dialog);
#elif defined (GTK2)
   GtkWidget * dialog = gtk_file_chooser_dialog_new ("Open a .cc file",
      GTK_WINDOW (win->handle), GTK_FILE_CHOOSER_ACTION_OPEN,
      "_Cancel", GTK_RESPONSE_CANCEL,
      "_Open", GTK_RESPONSE_ACCEPT, NULL);

   GtkFileFilter * filter = gtk_file_filter_new ();
   gtk_file_filter_set_name (filter, "C-- sources (*.cc, *.cpp, *.h)");
   gtk_file_filter_add_pattern (filter, "*.cc");
   gtk_file_filter_add_pattern (filter, "*.cpp");
   gtk_file_filter_add_pattern (filter, "*.h");
   gtk_file_chooser_add_filter (GTK_FILE_CHOOSER (dialog), filter);

   if (gtk_dialog_run (GTK_DIALOG (dialog)) == GTK_RESPONSE_ACCEPT) {
      char * path = gtk_file_chooser_get_filename (GTK_FILE_CHOOSER (dialog));
      if (path != nullptr) {
         win->openFile (path);
         g_free (path);
      }
   }
   gtk_widget_destroy (dialog);
#else
   GtkWidget * fs = gtk_file_selection_new ("Open a .cc file");
   gtk_object_set_data (GTK_OBJECT (fs), "window", win);
   gtk_signal_connect (GTK_OBJECT (GTK_FILE_SELECTION (fs)->ok_button),
                       "clicked", GTK_SIGNAL_FUNC (fs_ok), fs);
   gtk_signal_connect (GTK_OBJECT (GTK_FILE_SELECTION (fs)->cancel_button),
                       "clicked", GTK_SIGNAL_FUNC (fs_cancel), fs);
   gtk_window_set_modal (GTK_WINDOW (fs), TRUE);
   gtk_widget_show (fs);
#endif
}

void Window::cb_parse (GtkWidget * widget, gpointer data)
{
   (void) widget;
   ((Window *) data)->parseSource ();
}

void Window::cb_quit (GtkWidget * widget, gpointer data)
{
   (void) widget;
   (void) data;
#ifdef GTK4
   if (app != NULL)
      g_application_quit (G_APPLICATION (app));
#else
   gtk_main_quit ();
#endif
}

#ifdef GTK2
void Window::cb_tree_activated (GtkTreeView * view, GtkTreePath * path,
                                GtkTreeViewColumn * column, gpointer data)
{
   (void) column;
   Window * win = (Window *) data;
   GtkTreeModel * model = gtk_tree_view_get_model (view);
   GtkTreeIter iter;
   if (! gtk_tree_model_get_iter (model, & iter, path))
      return;
   gpointer node = nullptr;
   gtk_tree_model_get (model, & iter, 1 /* DATA_FIELD */, & node, -1);
   if (node == nullptr)
      return;
   CmmBasic * basic = (CmmBasic *) node;
   win->fillProperties (basic);
   win->jumpToNode (basic);
}
#else
void Window::cb_tree_activated (GtkCTree * ctree, GtkCTreeNode * node,
                                gint column, gpointer data)
{
   (void) column;
   Window * win = (Window *) data;
   TreeItem * item = (TreeItem *) gtk_ctree_node_get_row_data
      (GTK_CTREE (ctree), node);
   if (item == nullptr || item->data == nullptr)
      return;
   CmmBasic * basic = (CmmBasic *) item->data;
   win->fillProperties (basic);
   win->jumpToNode (basic);
}
#endif

#ifdef GTK4
static bool start_parse = false;
static bool start_batch = false;
static const char * start_file = NULL;
static int start_status = 0;

void activate (GtkApplication* application, gpointer user_data)
{
   (void) user_data;
   Window * win = new Window ();

   if (start_file != NULL)
      win->openFile (start_file);
   if (start_parse)
      win->parseSource ();

   if (start_batch) {
      printf ("PARSE: %s nodes=%d\n",
              win->parseSuccess () ? "ok" : "error", win->astCount ());
      if (! win->parseSuccess ())
         printf ("ERROR: %s\n", win->errorText ().c_str ());
      printf ("%s", win->outputText ().c_str ());
      start_status = win->parseSuccess () ? 0 : 1;
      g_application_quit (G_APPLICATION (application));
      return;
   }

   gtk_window_present (GTK_WINDOW (win->windowHandle ()));
}
#endif

extern "C" int main (int argc, char * argv [])
{
   #ifdef GTK4
      gtk_init ();
   #else
      gtk_init (& argc, & argv);
   #endif

   bool parse = false;
   bool batch = false;
   const char * open_file = nullptr;

   for (int i = 1 ; i < argc ; i++) {
      if (std::strcmp (argv [i], "--parse") == 0)
         parse = true;
      else if (std::strcmp (argv [i], "--batch") == 0) {
         parse = true;
         batch = true;
      }
      else
         open_file = argv [i];
   }

   #ifdef GTK4
      start_parse = parse;
      start_batch = batch;
      start_file = open_file;
      app = gtk_application_new ("org.gtk.example", G_APPLICATION_FLAGS_NONE);
      g_signal_connect (app, "activate", G_CALLBACK (activate), NULL);
      /* GApplication odmita nezname volby (--batch, --parse) i soubor;
         argumenty jsme uz rozebrali sami, predame jen jmeno programu */
      char * app_argv [2];
      app_argv [0] = argv [0];
      app_argv [1] = NULL;
      g_application_run (G_APPLICATION (app), 1, app_argv);
      g_object_unref (app);
      return start_status;
   #else
      Window * win = new Window ();

      if (open_file != nullptr)
         win->openFile (open_file);
      if (parse)
         win->parseSource ();

      if (batch) {
         printf ("PARSE: %s nodes=%d\n",
                 win->parseSuccess () ? "ok" : "error", win->astCount ());
         if (! win->parseSuccess ())
            printf ("ERROR: %s\n", win->errorText ().c_str ());
         printf ("%s", win->outputText ().c_str ());
         return win->parseSuccess () ? 0 : 1;
      }

      gtk_main ();
      return 0;
   #endif
}

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
