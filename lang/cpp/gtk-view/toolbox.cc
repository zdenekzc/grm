
/* toolbox.cc */

#include "toolbox.h"

#ifdef NEW_TOOLBOX
   #include "girepository.h"
#endif

#include <string.h> // strlen

#if GTK_CHECK_VERSION (2,0,0)
   #define GTK2
#endif

#if GTK_CHECK_VERSION (4,0,0)
   #define GTK4
#endif

void scan_repository (Toolbox * toolbox);

inline char * conv_empty (string s)
{
   if (s == "")
      return g_strdup ("");
   else
      return g_strdup (s.c_str ());
}

#ifndef GTK4
const guint INFO_OBJECT = 1;

const int target_count = 1;
const GtkTargetEntry target_table [target_count] =
      { { (gchar *) "application/x-object", GTK_TARGET_SAME_APP, INFO_OBJECT } };
#endif

/****************************** GTK 1 TOOLBOX *****************************/

#ifndef NEW_TOOLBOX

static void onDragDataGet (GtkWidget * widget,
                           GdkDragContext * context,
                           GtkSelectionData * sel_data,
                           guint info,
                           guint time,
                           gpointer user_data)
{
   g_message ("onDragDataGet");
   if (info == INFO_OBJECT)
   {
       g_message ("onDragDataGet info=object");
       GList * selection = GTK_CLIST (widget) -> selection;
       if (selection != NULL)
       {
          GtkCTreeNode * node = static_cast <GtkCTreeNode *> (selection->data);
          gchar * txt = static_cast <gchar *> (gtk_ctree_node_get_row_data (GTK_CTREE (widget), node));
          if (txt != NULL)
          {
             g_message ("onDragDataGet text=%s", txt);
             gint len = strlen (txt);
             gtk_selection_data_set
                (sel_data,
                 GDK_SELECTION_TYPE_STRING,
                 8,
                 (const guchar*) txt, // send address of 'ptr' variable
                 len);  // size of 'ptr' variable
          }
      }
   }
}

Toolbox::Toolbox ()
{
   handle = gtk_ctree_new (1, 0);
   // gtk_widget_show (GTK_WIDGET (handle));

   gtk_clist_set_selection_mode (GTK_CLIST (handle), GTK_SELECTION_BROWSE);
   // browse mode - (blue) selection immediately follows focus (dotted rectangle)

   GTK_CLIST (handle)->flags |= GTK_CLIST_DRAW_DRAG_RECT | GTK_CLIST_DRAW_DRAG_LINE;

   current = NULL;

   /* drag source */

   const GdkModifierType start_button_mask = GDK_BUTTON1_MASK;

   const GdkDragAction source_actions =
            GdkDragAction (GDK_ACTION_COPY | GDK_ACTION_MOVE | GDK_ACTION_LINK);

   gtk_drag_source_set
      (handle,
       start_button_mask,
       target_table, target_count,
       source_actions);

   gtk_signal_connect
      (GTK_OBJECT (handle), "drag_data_get",
       GTK_SIGNAL_FUNC (onDragDataGet), NULL);
}

void Toolbox::open (string txt, bool leaf)
{
   char * text_array [1];
   text_array [0] = conv_empty (txt);

   GtkCTreeNode * node = gtk_ctree_insert_node
     (GTK_CTREE (handle), // ctree
      current, // parent
      NULL, // sibling
      text_array, // array of texts
      0, // spacing between image and text
      NULL, // pixmap
      NULL, // mask_closed
      NULL, // pixmap_opened
      NULL, // mask_opened
      leaf, // is_leaf
      false); // expanded

   current = node;

   gchar * data = g_strdup (text_array [0]); // g_free !?
   gtk_ctree_node_set_row_data (GTK_CTREE (handle), node, data);
}

void Toolbox::close ()
{
    current = GTK_CTREE_ROW (current)->parent;
}

void Toolbox::add (string txt)
{
   open (txt, true);
   close ();
}

void Toolbox::Component (GtkType type)
{
   string name = gtk_type_name (type);
   add (name);
}

#ifndef GTK2
   #define Component1(type) Component (type)
   #define Component2(type)
#else
   #define Component1(type)
   #define Component2(type) Component (type)
#endif

void Toolbox::introspection ()
{
   Component (gtk_widget_get_type ());
   Component (gtk_container_get_type ());
   Component (gtk_bin_get_type ());

   Component (gtk_box_get_type ());
   Component (gtk_button_box_get_type ());
   Component (gtk_paned_get_type ());
   Component (gtk_separator_get_type ());

   Component2 (gtk_ruler_get_type ());
   Component (gtk_scale_get_type ());
   Component (gtk_scrollbar_get_type ());
   Component1 (gtk_progress_get_type ());

   Component2 (gtk_item_get_type ());
   Component (gtk_menu_shell_get_type ());
   Component1 (gtk_editable_get_type ());

   Component (gtk_misc_get_type ());
   Component1 (gtk_tips_query_get_type ());
   Component2 (gtk_list_item_get_type ());
   Component1 (gtk_tree_item_get_type ());

   /* ... Glade ....  */

   Component (gtk_window_get_type ());
   Component (gtk_menu_bar_get_type ());
   Component (gtk_toolbar_get_type ());
   Component (gtk_handle_box_get_type ());

   Component (gtk_label_get_type ());
   Component (gtk_entry_get_type ());
   Component2 (gtk_combo_get_type ());
   Component1 (gtk_text_get_type ());
   Component2 (gtk_text_view_get_type ());

   Component (gtk_button_get_type ());
   Component (gtk_toggle_button_get_type ());
   Component (gtk_check_button_get_type ());
   Component (gtk_radio_button_get_type ());

   Component1 (gtk_list_get_type ());
   Component1 (gtk_tree_get_type ());
   Component1 (gtk_clist_get_type ());
   Component1 (gtk_ctree_get_type ());

   Component2 (gtk_option_menu_get_type ());
   Component (gtk_spin_button_get_type ());
   Component1 (gtk_progress_bar_get_type ());
   Component (gtk_statusbar_get_type ());
   Component2 (gtk_tree_view_get_type ());

   Component (gtk_hseparator_get_type ());
   Component (gtk_vseparator_get_type ());
   Component1 (gtk_pixmap_get_type ());
   Component2 (gtk_image_get_type ());
   Component (gtk_drawing_area_get_type ());

   Component (gtk_dialog_get_type ());
   Component2 (gtk_file_selection_get_type ());
   Component (gtk_color_selection_dialog_get_type ());
   Component (gtk_font_selection_dialog_get_type ());

   Component (gtk_hbox_get_type ());
   Component (gtk_vbox_get_type ());
   Component (gtk_table_get_type ());
   Component (gtk_fixed_get_type ());

   Component (gtk_hbutton_box_get_type ());
   Component (gtk_vbutton_box_get_type ());
   Component (gtk_hpaned_get_type ());
   Component (gtk_vpaned_get_type ());

   Component (gtk_notebook_get_type ());
   Component (gtk_frame_get_type ());
   Component (gtk_scrolled_window_get_type ());
   Component (gtk_viewport_get_type ());

   /* .... menu .... */

   Component (gtk_menu_item_get_type ());
   Component (gtk_check_menu_item_get_type ());
   Component (gtk_radio_menu_item_get_type ());
   Component (gtk_tearoff_menu_item_get_type ());
}

#endif

/****************************** GTK 2 TOOLBOX *****************************/

#ifdef NEW_TOOLBOX

const int TEXT_FIELD = 0;
const int DATA_FIELD = 1;

Toolbox::Toolbox ()
{
   store = gtk_tree_store_new (2, G_TYPE_STRING, G_TYPE_POINTER);
   // store = gtk_tree_store_new (1, G_TYPE_STRING);

   handle = gtk_tree_view_new_with_model (GTK_TREE_MODEL (store));

   renderer = gtk_cell_renderer_text_new ();

   column = gtk_tree_view_column_new_with_attributes ("Type", // title
                                                      renderer,
                                                      "text", TEXT_FIELD, // attribute and storage field
                                                      NULL); // endl of attribute list

   gtk_tree_view_append_column (GTK_TREE_VIEW (handle), column);

   stack.clear ();
}

void Toolbox::open (string txt, bool leaf)
{
    GtkTreeIter iter;
    if (stack.empty ())
       gtk_tree_store_append (store, & iter, NULL);  /* current == NULL, acquire a top-level iterator */
    else
       gtk_tree_store_append (store, & iter, & stack.back ());
    stack.push_back (iter);

    gtk_tree_store_set (store, & stack.back (),
                        TEXT_FIELD, txt.c_str (),
                        DATA_FIELD, NULL,
                        -1); // end of list
}

void Toolbox::close ()
{
    stack.pop_back ();
}

void Toolbox::add (string txt)
{
   open (txt, true);
   close ();
}

void Toolbox::introspection ()
{
   scan_repository (this);
}

/************************* GOBJECT INTROSPECTION *************************/

// see http://live.gnome.org/GObjectIntrospection/GObjectConsume

string scan_type (GITypeInfo * obj)
{
   string result = "";

   GITypeTag tag = g_type_info_get_tag (obj);
   result = g_type_tag_to_string (tag);
   if (tag == GI_TYPE_TAG_INTERFACE)
   {
        GIBaseInfo * ifc = g_type_info_get_interface (obj);
        // if (ifc != NULL)
        GIInfoType kind = g_base_info_get_type (ifc);
        // if (kind == GI_INFO_TYPE_OBJECT)
           result = g_base_info_get_name (ifc);
   }

   if (g_type_info_is_pointer (obj))
      result = result + " *";

   return result;
}

void scan_function (Toolbox * toolbox, GICallableInfo * func_obj)
{
   string name = g_base_info_get_name (func_obj);
   string type = scan_type (g_callable_info_get_return_type (func_obj));
   toolbox->open ("function " + name + " : " + type);

   int cnt = g_callable_info_get_n_args (func_obj);
   for (int inx = 0; inx < cnt; inx++)
   {
      GIArgInfo * arg = g_callable_info_get_arg (func_obj, inx);
      string param_name = g_base_info_get_name (arg);
      string type = scan_type (g_arg_info_get_type (arg));
      toolbox->add ("parameter " + name + " : " + type);
   }

   toolbox->close ();
}

void scan_enum (Toolbox * toolbox, GIEnumInfo * enum_obj)
{
   string name = g_base_info_get_name (enum_obj);
   toolbox->open ("enum " + name);

   int cnt = g_enum_info_get_n_values (enum_obj);
   for (int inx = 0; inx < cnt; inx++)
   {
       GIValueInfo * obj = g_enum_info_get_value (enum_obj, inx);
       string item_name = g_base_info_get_name (obj);
       toolbox->add (item_name);
   }

   toolbox->close ();
}

void scan_class (Toolbox * toolbox, GIObjectInfo * class_obj)
{
   string name = g_base_info_get_name (class_obj);
   toolbox->open ("class " + name);

   int cnt = g_object_info_get_n_fields (class_obj);
   for (int inx = 0; inx < cnt; inx++)
   {
       GIFieldInfo * obj = g_object_info_get_field (class_obj, inx);
       string name = g_base_info_get_name (obj);
       string type = scan_type (g_field_info_get_type (obj));
       toolbox->add ("field " + name + " : " + type);
   }

   cnt = g_object_info_get_n_properties (class_obj);
   for (int inx = 0; inx < cnt; inx++)
   {
       GIPropertyInfo * obj = g_object_info_get_property (class_obj, inx);
       string name = g_base_info_get_name (obj);
       string type = scan_type (g_property_info_get_type (obj));
       toolbox->add ("property " + name + " : " + type);
   }

   cnt = g_object_info_get_n_signals (class_obj);
   for (int inx = 0; inx < cnt; inx++)
   {
       GISignalInfo * obj = g_object_info_get_signal (class_obj, inx);
       scan_function (toolbox, obj);
   }

   cnt = g_object_info_get_n_methods (class_obj);
   for (int inx = 0; inx < cnt; inx++)
   {
       GIFunctionInfo * obj = g_object_info_get_method (class_obj, inx);
       scan_function (toolbox, obj);
   }

   toolbox->close ();
}

void scan_repository (Toolbox * toolbox)
{
   #if GLIB_CHECK_VERSION (2,36,0)
   #else
      g_type_init ();
   #endif
   GIRepository * repository = g_irepository_get_default ();

   /*
   g_irepository_require (repository, "Atk", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "Glib", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "GModule", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "GObject", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "Gdk", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "GdkPixbuf", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "Gio", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "Pango", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "cairo", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "xlib", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   g_irepository_require (repository, "Gtk", NULL, G_IREPOSITORY_LOAD_FLAG_LAZY, NULL);
   */

   GIRepositoryLoadFlags flags = GIRepositoryLoadFlags (0);
   g_irepository_require (repository, "Gtk", NULL, flags, NULL);

   gchar * * list = g_irepository_get_dependencies (repository, "Gtk");
   while (*list != NULL)
   {
       string id = *list;
       toolbox->add ("depends on " + id);
       g_irepository_require (repository, *list, NULL, flags, NULL);
       list ++;
   }

   int cnt = g_irepository_get_n_infos (repository, "Gtk");
   for (int inx = 0; inx < cnt; inx++)
   {
      GIBaseInfo * obj = g_irepository_get_info (repository, "Gtk", inx);

      GIInfoType kind = g_base_info_get_type (obj);
      string name = g_base_info_get_name (obj);
      if (kind == GI_INFO_TYPE_OBJECT)
      {
         scan_class (toolbox, static_cast < GIObjectInfo * > (obj));
      }
      else if (kind == GI_INFO_TYPE_ENUM)
      {
         scan_enum (toolbox, static_cast < GIEnumInfo * > (obj));
      }

      g_base_info_unref (obj);
   }
}

#endif

/**************************************************************************/

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
