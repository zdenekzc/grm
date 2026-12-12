
/* prop.cc */

#include "prop.h"

inline char * conv_empty (string s)
{
   if (s == "")
      return g_strdup ("");
   else
      return g_strdup (s.c_str ());
}

/************************** GTK 1 PROPERTY TABLE **************************/

#ifndef NEW_PROP

PropertyView::PropertyView ()
{
   const int lines = 10; // !?
   handle = gtk_table_new (lines, 2, false);

   gtk_widget_show (GTK_WIDGET (handle)); // !?
   gtk_container_set_border_width (GTK_CONTAINER (handle), 4); // !?

   // titles

   GtkWidget * title1 = gtk_label_new ("");
   GtkWidget * title2 = gtk_label_new ("");
   gtk_widget_set_usize (title1, 80, 1); // set min. width  // !?
   gtk_widget_set_usize (title2, 40, 1); // !?
   gtk_widget_show (title1);
   gtk_widget_show (title2);

   gtk_table_attach (GTK_TABLE (handle),
      title1,
      0,  // left_attach
      1,  // right_attach
      0,  // top_attach
      1,  // bottom_attach
      GtkAttachOptions (0), // xoptions
      GtkAttachOptions (0), // yoptions
      0,  // xpadding
      0); // ypadding

   gtk_table_attach (GTK_TABLE (handle),
      title2,
      1,  // left_attach
      2,  // right_attach
      0,  // top_attach
      1,  // bottom_attach
      GtkAttachOptions (0), // xoptions
      GtkAttachOptions (0), // yoptions
      0,  // xpadding
      0); // ypadding}
}

void PropertyView::clear ()
{
   // GTK1: tabulka ma pevny pocet radku, jednotlive polozky se nedaji smazat
}

void PropertyView::setSimple (bool simple)
{
   // GTK1: combo/entry slouzi i pro pouhe zobrazeni, neni co zjednodusovat
   (void) simple;
}

/************************** GTK 1 PROPERTY ITEM ***************************/

void PropertyItem::setup (PropertyView * view, int line)
{
   // label
   lab = gtk_button_new_with_label (conv_empty (name));
   gtk_button_set_relief (GTK_BUTTON (lab), GTK_RELIEF_HALF);
   GTK_WIDGET_UNSET_FLAGS (lab, GTK_CAN_FOCUS);
   gtk_widget_show (lab);

   // tooltip
   // if (tooltip != "")
   //    gtk_tooltips_set_tip (table->tooltips, lab, conv_empty (tooltip), NULL);

   // combo box
   combo = gtk_combo_new ();
   gtk_combo_set_use_arrows (GTK_COMBO (combo), 1);
   gtk_widget_show (combo);

   // entry
   entry = GTK_COMBO (combo)->entry;

   // list
   list = GTK_COMBO (combo)->list;

   // Activate_connect ();
   // if (AutoUpdate ())
   //    Changed_connect ();
   // FocusInEvent_connect ();
   // FocusOutEvent_connect ();

   // combo box
   setupListbox ();
   // SelectionChanged_connect ();

   // set text - after listbox setup
   gtk_entry_set_text (GTK_ENTRY (entry), conv_empty (value));

   if (color_dialog || file_dialog)
      dialog = true;

   // add dialog button
   if (dialog)
   {
      btn = gtk_button_new_with_label ("...");
      GTK_WIDGET_UNSET_FLAGS (btn, GTK_CAN_FOCUS);

      gtk_box_pack_end (GTK_BOX (combo),
         btn,
         false, // expand
         false, // fill
         0); // padding

      // Clicked_connect ();
      gtk_widget_show (btn);
   }

   gtk_table_attach (GTK_TABLE (view->handle),
      lab,
      0,  // left_attach
      1,  // right_attach
      line + 1,  // top_attach
      line + 2,  // bottom_attach
      GTK_FILL,  // xoptions
      GtkAttachOptions (0),  // yoptions
      0,  // xpadding
      0); // ypadding

   gtk_table_attach (GTK_TABLE (view->handle),
      combo,
      1,  // left_attach
      2,  // right_attach
      line + 1,  // top_attach
      line + 2,  // bottom_attach
      GtkAttachOptions (GTK_FILL | GTK_EXPAND),  // xoptions
      GtkAttachOptions (0),  // yoptions
      0,  // xpadding
      0); // ypadding
}

void PropertyItem::setupListbox ()
{
   if (! value_list.empty ())
   {
      gtk_list_clear_items (GTK_LIST (list), 0, - 1);
      int cnt = value_list.size ();
      for (int inx = 0; inx <= cnt - 1; inx ++)
      {
         string val = value_list [inx];
         GtkWidget * item = gtk_list_item_new_with_label (conv_empty (val));
         gtk_object_set_data (GTK_OBJECT (item), "item_index", gpointer (inx));

         gtk_widget_show (item);
         gtk_container_add (GTK_CONTAINER (list), item);
      }

      gtk_entry_set_editable (GTK_ENTRY (entry), false);
   }
   else
   {
      gtk_combo_disable_activate (GTK_COMBO (combo)); // otherwise Enter => empty list box
      gtk_widget_hide (GTK_COMBO (combo)->button);
   }
}

#endif

/************************** GTK 2 PROPERTY TABLE **************************/

#ifdef NEW_PROP

#if GTK_CHECK_VERSION (3,0,0)
   #define GTK3
#endif

#if GTK_CHECK_VERSION (4,0,0)
   #define GTK4
#endif

#ifndef GTK4
   #include "color-renderer.cc"
   #include "button-renderer.cc"
#endif

const int NAME_FIELD = 0;
const int VALUE_FIELD = 1;
const int CHECK_FIELD = 2;

PropertyView::PropertyView ()
{
   store = gtk_tree_store_new (3, G_TYPE_STRING, G_TYPE_STRING, G_TYPE_BOOLEAN);

   handle = gtk_tree_view_new_with_model (GTK_TREE_MODEL (store));

   /* name column */

   name_renderer = gtk_cell_renderer_text_new ();

   name_column = gtk_tree_view_column_new_with_attributes
                    ("Name", // title
                     name_renderer,
                     "text", NAME_FIELD, // attribute and storage field
                     NULL); // endl of attribute list

   gtk_tree_view_append_column (GTK_TREE_VIEW (handle), name_column);

   /* value column */

   value_renderer = gtk_cell_renderer_text_new ();

   value_column = gtk_tree_view_column_new_with_attributes
                     ("Value", // title
                      value_renderer,
                      "text", VALUE_FIELD, // attribute and storage field
                      NULL); // end of attribute list

   /* color */

   #ifndef GTK4
   GtkCellRenderer * color_renderer = ext_color_new ();
   gtk_tree_view_column_pack_start (value_column, color_renderer, false);

   GdkColor c;
   c.pixel = 0;
   c.red = 0;
   c.green = 0;
   c.blue = 255 << 8;
   ext_color_set_color (EXT_COLOR (color_renderer), & c);
   #endif

   /* check box */

   GtkCellRenderer * toggle_renderer = gtk_cell_renderer_toggle_new ();

   gtk_tree_view_column_pack_start (value_column, toggle_renderer, true);

   gtk_tree_view_column_set_attributes
                      (value_column,
                       toggle_renderer,
                      "active", CHECK_FIELD, // attribute and storage field
                       NULL); // endl of attribute list

   /* combo box */

   GtkCellRenderer * combo_renderer = gtk_cell_renderer_combo_new ();
   gtk_tree_view_column_pack_start (value_column, combo_renderer, true);


   gtk_tree_view_column_set_attributes
                      (value_column,
                       combo_renderer,
                      "text", VALUE_FIELD, // attribute and storage field
                       NULL); // endl of attribute list

   /* button */


   #ifndef GTK4
   GtkCellRenderer * button_renderer = ext_button_new ();
   gtk_tree_view_column_pack_start (value_column, button_renderer, false);
   #endif

   gtk_tree_view_append_column (GTK_TREE_VIEW (handle), value_column);
   gtk_tree_view_column_set_resizable (name_column, true);
   #ifndef GTK4
   gtk_tree_view_set_rules_hint (GTK_TREE_VIEW (handle), true); // !? alternating row colors
   #endif
   gtk_tree_view_set_enable_search (GTK_TREE_VIEW (handle), false); // important
}

void PropertyView::clear ()
{
   gtk_tree_store_clear (store);
}

void PropertyView::setSimple (bool simple)
{
   // AST properties jsou jen ke cteni: Value sloupec bez checkboxu,
   // comba a tlacitka - jeden textovy renderer (jinak se hodnota
   // zobrazuje dvakrat a u kazdeho radku je zaskrtavatko)
   if (! simple)
      return;
   gtk_cell_layout_clear (GTK_CELL_LAYOUT (value_column));
   GtkCellRenderer * text_renderer = gtk_cell_renderer_text_new ();
   gtk_tree_view_column_pack_start (value_column, text_renderer, true);
   gtk_tree_view_column_set_attributes
      (value_column, text_renderer,
       "text", VALUE_FIELD,   // attribute and storage field
       NULL);                 // end of attribute list
}

/************************** GTK 2 PROPERTY ITEM ***************************/

void PropertyItem::setup (PropertyView * view, int line)
{
    GtkTreeIter iter;

    gtk_tree_store_append (view->store, & iter, NULL);  /* NULL ... top level */

    gtk_tree_store_set (view->store, & iter,
                        NAME_FIELD, name.c_str (),
                        VALUE_FIELD, value.c_str (),
                        CHECK_FIELD, true,
                        -1); // end of list
}

#endif

/***************************** GTK PROPERTIES *****************************/

void PropertyView::example ()
{
   PropertyItem * item = new PropertyItem;
   item->name = "abc";
   item->tooltip = "tooltip";
   item->value = "something";
   item->color_dialog = true;
   item->setup (this, 1);

   item = new PropertyItem;
   item->name = "def";
   item->tooltip = "tooltip";
   item->value = "another";
   item->value_list.push_back ("first");
   item->value_list.push_back ("second");
   item->value_list.push_back ("third");
   item->setup (this, 2);
}

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
