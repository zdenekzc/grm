
/* tree.cc */

#include "tree.h"

#if GTK_CHECK_VERSION (2,0,0)
   #define GTK2
#endif

#if GTK_CHECK_VERSION (4,0,0)
   #define GTK4
#endif

inline char * conv_empty (string s)
{
   if (s == "")
      return g_strdup ("");
   else
      return g_strdup (s.c_str ());
}

#ifndef GTK4
const guint INFO_STRING = 0;
const guint INFO_OBJECT = 1;

const int target_count = 1;
const GtkTargetEntry target_table [target_count] =
      { { (gchar *) "application/x-object", GTK_TARGET_SAME_APP, INFO_OBJECT } };
#endif

/******************************* GTK 1 TREE *******************************/

#ifndef NEW_TREE

void onDragDataReceived (GtkWidget * widget,
                         GdkDragContext * context,
                         int x,
                         int y,
                         GtkSelectionData * seldata,
                         guint info,
                         guint time,
                         gpointer userdata)
{
   g_message ("on received info=%d", info);

   gchar * text = reinterpret_cast < gchar * > (seldata->data);
   g_message ("received %s", text);

   gint row;
   gint column;

   int status = gtk_clist_get_selection_info
                (GTK_CLIST (widget), x, y, & row, & column);

   if (status != 0)
   {
      TreeItem * item = new TreeItem;
      item->setText (text);

      void * item_data = gtk_clist_get_row_data (GTK_CLIST (widget), row);
      TreeItem * above = static_cast < TreeItem * > (item_data);
      if (above == NULL)
         item->setup (widget, NULL); // !?
      else
         item->setup (widget, above->node);
   }
}

TreeView::TreeView ()
{
   handle = gtk_ctree_new (1, 0);
   gtk_widget_show (GTK_WIDGET (handle));

   gtk_clist_set_selection_mode (GTK_CLIST (handle), GTK_SELECTION_BROWSE);
   // browse mode - (blue) selection immediately follows focus (dotted rectangle)

   GTK_CLIST (handle)->flags |= GTK_CLIST_DRAW_DRAG_RECT | GTK_CLIST_DRAW_DRAG_LINE;

   // drag and drop

   gtk_drag_dest_set
       (handle,
        GTK_DEST_DEFAULT_ALL,
        target_table, target_count,
        GdkDragAction (GDK_ACTION_COPY | GDK_ACTION_MOVE | GDK_ACTION_LINK));

   #ifdef GTK2
      g_signal_connect (G_OBJECT (handle), "drag_data_received",
                        G_CALLBACK (onDragDataReceived), NULL);
   #else
      gtk_signal_connect (GTK_OBJECT (handle), "drag_data_received",
                          GtkSignalFunc (onDragDataReceived), NULL);
   #endif
}

void TreeView::add (TreeItem * item)
{
   item->setup (handle, NULL);
}

void TreeView::clear ()
{
   gtk_clist_clear (GTK_CLIST (handle));
}

void TreeView::expandAll ()
{
   gtk_ctree_expand_recursive (GTK_CTREE (handle), NULL);
}

void TreeItem::add (TreeItem * item)
{
    item->setup (tree, node);
}

void TreeItem::setup (GtkWidget * tree_param, GtkCTreeNode * above)
{
   tree = tree_param;

   char * text_array [1];
   text_array [0] = conv_empty (text);

   node = gtk_ctree_insert_node
     (GTK_CTREE (tree), // ctree
      above, // parent
      NULL, // sibling
      text_array, // array of texts
      0, // spacing between image and text
      NULL, // pixmap
      NULL, // mask_closed
      NULL, // pixmap_opened
      NULL, // mask_opened
      false, // is_leaf
      false); // expanded

   gtk_ctree_node_set_row_data (GTK_CTREE (tree), node, this);
}

TreeItem::TreeItem () :
   tree (NULL),
   node (NULL),
   data (NULL)
{
}

void TreeItem::setText (string s)
{
    text = s;
}

void TreeItem::setData (void * d)
{
    data = d;   // GTK1: klik do stromu neni zapojen, staci odkaz v polozce
}

#endif

/******************************* GTK 2 TREE *******************************/

#ifdef NEW_TREE

const int TEXT_FIELD = 0;
const int DATA_FIELD = 1;

#ifndef GTK4
void onDragDataReceived (GtkWidget * widget,
                         GdkDragContext * context,
                         int x,
                         int y,
                         GtkSelectionData * sel_data,
                         guint info,
                         guint time,
                         gpointer user_data)
{
   g_message ("on received %d", info);
   GtkTreeStore * store = GTK_TREE_STORE (user_data);

   GtkTreeIter iter;
   gtk_tree_store_append (store, &iter, NULL);

   guchar * text = gtk_selection_data_get_text (sel_data);

   g_message ("received %c", text);
   gtk_tree_store_set (store, & iter,
                       TEXT_FIELD, text,
                       DATA_FIELD, NULL,
                       -1); // end of list


}
#endif

TreeView::TreeView ()
{
   store = gtk_tree_store_new (2, G_TYPE_STRING, G_TYPE_POINTER);

   handle = gtk_tree_view_new_with_model (GTK_TREE_MODEL (store));

   renderer = gtk_cell_renderer_text_new ();

   column = gtk_tree_view_column_new_with_attributes ("", // title
                                                      renderer,
                                                      "text", TEXT_FIELD, // attribute and storage field
                                                      NULL); // endl of attribute list

   gtk_tree_view_append_column (GTK_TREE_VIEW (handle), column);

   GtkTreeSelection * selection = gtk_tree_view_get_selection (GTK_TREE_VIEW(handle));
   gtk_tree_selection_set_mode (selection, GTK_SELECTION_SINGLE);

   #ifndef GTK4
   // alternating row colors
   gtk_tree_view_set_rules_hint (GTK_TREE_VIEW (handle), true);
   #endif

   // drag and drop
   // gtk_tree_view_set_reorderable(GTK_TREE_VIEW (handle), true);

   // GdkDragAction actions =
   //    GdkDragAction (GDK_ACTION_COPY | GDK_ACTION_MOVE | GDK_ACTION_LINK);

   #ifndef GTK4
   gtk_tree_view_enable_model_drag_dest
       (GTK_TREE_VIEW (handle),
        target_table, target_count,
        GDK_ACTION_COPY);

   g_signal_connect (handle, "drag_data_received",
                     G_CALLBACK (onDragDataReceived), store);
   #endif
}

void TreeView::add (TreeItem * item)
{
   item->setup (store, NULL);
}

void TreeView::clear ()
{
   gtk_tree_store_clear (store);
}

void TreeView::expandAll ()
{
   gtk_tree_view_expand_all (GTK_TREE_VIEW (handle));
}

void TreeItem::add (TreeItem * item)
{
    item->setup (store, & iter);
}

void TreeItem::setup (GtkTreeStore * store_param, GtkTreeIter * above)
{
    store = store_param;

    gtk_tree_store_append (store, & iter, above);
    /* above == NULL, acquire a top-level iterator */

    gtk_tree_store_set (store, & iter,
                        TEXT_FIELD, conv_empty (text),
                        DATA_FIELD, data,
                        -1); // end of list
}

TreeItem::TreeItem () :
   store (NULL),
   data (NULL)
{
}

void TreeItem::setText (string s)
{
    text = s;
}

void TreeItem::setData (void * d)
{
    data = d;
    if (store != NULL)
       gtk_tree_store_set (store, & iter, DATA_FIELD, d, -1);
}

#endif

/**************************************************************************/

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
