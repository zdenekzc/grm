
/* drag-drop.cc */

/***************************** DRAG and DROP ******************************/

const guint INFO_OBJECT = 1;

const int target_count = 1;
static const GtkTargetEntry target_table [target_count] =
   { { (gchar *) "application/x-object", GTK_TARGET_SAME_APP, INFO_OBJECT } };

/* ---------------------------------------------------------------------- */

void DragDataGet_set (GtkSelectionData * sel_data, void * ptr)
{
   /* send pointer */
   if (ptr != NULL)
      gtk_selection_data_set
         (sel_data,
          gtk_selection_data_get_target (sel_data),
          32,
          static_cast <guchar *> (static_cast <void *> (& ptr)), // send address of 'ptr' variable
          sizeof (ptr));  // size of 'ptr' variable
}

void DragDataGet_callback (GtkWidget * widget,
                           GdkDragContext * context,
                           GtkSelectionData * sel_data,
                           guint info,
                           guint time,
                           SimBase * obj)
{
   assert (GTK_IS_WIDGET (widget));

   if (info == INFO_OBJECT)
   {
      assert (obj != NULL);
      assert (obj->GetDragWidget () == widget);

      DragDataGet_set (sel_data, obj->DragDataGet ());
   }
}

/* ---------------------------------------------------------------------- */

void DragDataDelete_callback (GtkWidget * widget,
                              GdkDragContext * context,
                              SimBase * obj)
{
   assert (GTK_IS_WIDGET (widget));
   assert (obj != NULL);
   assert (obj->GetDragWidget () == widget);
   obj->DragDataDelete ();
}

/* ---------------------------------------------------------------------- */

void DragBegin_callback (GtkWidget * widget,
                         GdkDragContext * context,
                         SimBase * obj)
{
   assert (GTK_IS_WIDGET (widget));
   assert (obj != NULL);
   assert (widget == obj->GetDragWidget ());

   #ifndef GTK3
   SimImage * image = obj->GetDragImage ();
   if (image != NULL)
   {
      gtk_drag_set_icon_pixmap
         (context,
          gtk_widget_get_colormap (widget), // colormap
          image->getGdkPixmap (), // pixmap
          image->getGdkMask (), // mask
          0,  // hot_x // !? -8
          0); // hot_y
   }
   #endif
}

/* ---------------------------------------------------------------------- */

void DragDataReceived_callback (GtkWidget * widget,
                                GdkDragContext * context,
                                gint x,
                                gint y,
                                GtkSelectionData * sel_data,
                                guint info,
                                guint time,
                                SimBase * obj)
{
   assert (GTK_IS_WIDGET (widget));
   assert (obj != NULL);
   assert (obj->GetDragWidget () == widget);

   if (info == INFO_OBJECT &&
       gtk_selection_data_get_length (sel_data) == sizeof (void *) &&
       gtk_selection_data_get_format (sel_data) == 32)
   {
      // void * ptr = * reinterpret_cast <void **> (gtk_selection_data_get_data (sel_data));
      void * ptr = * (void **) (gtk_selection_data_get_data (sel_data));

      TDropAction action = action_unknown;
      switch (gdk_drag_context_get_suggested_action (context))
      {
         case GDK_ACTION_COPY: action = action_copy; break;
         case GDK_ACTION_MOVE: action = action_move; break;
         case GDK_ACTION_LINK: action = action_link; break;
         default: ; // !?
      }

      bool success = true;
      bool delete_data = (gdk_drag_context_get_suggested_action (context) == GDK_ACTION_MOVE);

      obj->DragDataReceived (x, y, ptr, action, success, delete_data);

      if (! success) delete_data = FALSE;
      gtk_drag_finish (context, success, delete_data, time);
   }
   else
   {
      gtk_drag_finish (context,
                       false, // success == false
                       false, // delete data == false
                       time);
   }
}

/* ---------------------------------------------------------------------- */

void SimBase::SetupDragSource (GdkModifierType start_button_mask,
                               GdkDragAction actions)
{
   /* drag source */

   GtkWidget * handle = GetDragWidget ();
   assert (handle != NULL);

   gtk_drag_source_set
     (GTK_WIDGET (handle),
      start_button_mask /* GDK_BUTTON1_MASK */,
      & target_table[0], target_count,
      actions /* GDK_ACTION_COPY | GDK_ACTION_MOVE | GDK_ACTION_LINK */ );

   gtk_signal_connect
     (GTK_OBJECT (handle),
      "drag_data_get",
      GTK_SIGNAL_FUNC (& DragDataGet_callback),
      this);

   gtk_signal_connect
     (GTK_OBJECT (handle),
      "drag_data_delete",
      GTK_SIGNAL_FUNC (& DragDataDelete_callback),
      this);

   gtk_signal_connect (GTK_OBJECT (handle),
      "drag_begin",
      GTK_SIGNAL_FUNC (& DragBegin_callback),
      this);
}

void SimBase::SetupDragDestination (GdkDragAction actions)
{
   /* drag destination */

   GtkWidget * handle = GetDragWidget ();
   assert (handle != NULL);

   gtk_drag_dest_set
     (GTK_WIDGET (handle),
      GTK_DEST_DEFAULT_ALL,
      & target_table[0], target_count,
      actions /* GDK_ACTION_MOVE */ );

   gtk_signal_connect
     (GTK_OBJECT (handle),
      "drag_data_received",
      GTK_SIGNAL_FUNC (& DragDataReceived_callback),
      this);
}

