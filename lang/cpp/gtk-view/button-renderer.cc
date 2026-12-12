
/* button-renderer.cc */

/* from gtk+-2.8.4/gtk/gtkcellrenderer... */

/* ---------------------------------------------------------------------- */

#define EXT_BUTTON_TYPE       (ext_button_get_type ())
#define EXT_BUTTON(obj)       (G_TYPE_CHECK_INSTANCE_CAST ((obj), EXT_BUTTON_TYPE, ExtButton))
#define EXT_BUTTON_CLASS(cls) (G_TYPE_CHECK_CLASS_CAST ((cls), EXT_BUTTON, ExtButtonClass))
#define IS_EXT_BUTTON(obj)    (G_TYPE_CHECK_INSTANCE_TYPE ((obj), EXT_BUTTON_TYPE))

class ExtButton
{
   public:
      GtkCellRenderer parent;

      /*< private >*/
      GtkStateType state;
      GtkShadowType shadow;
};

class ExtButtonClass
{
   public:
      GtkCellRendererClass parent_class;

      void (* toggled) (GtkCellRendererToggle * cell_renderer_toggle,
                        const gchar           * path);
};

GType             ext_button_get_type ();
GtkCellRenderer * ext_button_new      ();

/* ---------------------------------------------------------------------- */

enum ExtButtonSignal
{
  EXT_BUTTON_TOGGLED,
  EXT_BUTTON_LAST_SIGNAL
};

static guint ext_button_signals [EXT_BUTTON_LAST_SIGNAL] = { 0 };

/* ---------------------------------------------------------------------- */

#ifdef GTK3
   typedef const GdkRectangle Rectangle;
   typedef cairo_t Context;
#else
   typedef GdkRectangle Rectangle;
   typedef GdkDrawable Context;
#endif

/* ---------------------------------------------------------------------- */

void ext_button_init       (ExtButton      * cell);
void ext_button_class_init (ExtButtonClass * cls);

void ext_button_get_property (GObject     * object,
                              guint         param_id,
                              GValue      * value,
                              GParamSpec  * pspec);

void ext_button_set_property (GObject      * object,
                              guint          param_id,
                              const GValue * value,
                              GParamSpec   * pspec);

void ext_button_set_text (ExtButton * obj,
                          const gchar * text);

void ext_button_get_size (GtkCellRenderer * cell,
                          GtkWidget       * widget,
                          Rectangle       * cell_area,
                          gint            * x_offset,
                          gint            * y_offset,
                          gint            * width,
                          gint            * height);

void ext_button_render (GtkCellRenderer      * cell,
                        Context              * context,
                        GtkWidget            * widget,
                        Rectangle            * background_area,
                        Rectangle            * cell_area,
                        #ifndef GTK3
                        Rectangle            * expose_area,
                        #endif
                        GtkCellRendererState   flags);

gint ext_button_activate (GtkCellRenderer      * cell,
                          GdkEvent             * event,
                          GtkWidget            * widget,
                          const gchar          * path,
                          Rectangle            * background_area,
                          Rectangle            * cell_area,
                          GtkCellRendererState   flags);

/* ---------------------------------------------------------------------- */

GType ext_button_get_type (void)
{
   static GType ext_button_type = 0;

   if (! ext_button_type)
   {
      static const GTypeInfo ext_button_info =
      {
         sizeof (ExtButtonClass),
         NULL, // base_init
         NULL, // base_finalize
         (GClassInitFunc) ext_button_class_init,
         NULL, // class_finalize
         NULL, // class_data
         sizeof (ExtButton),
         0, // n_preallocs
         (GInstanceInitFunc) ext_button_init,
      };

      ext_button_type = g_type_register_static
         (GTK_TYPE_CELL_RENDERER,
          "ExtButton",
          & ext_button_info,
          GTypeFlags (0));
   }

   return ext_button_type;
}

/* ---------------------------------------------------------------------- */

void ext_button_class_init (ExtButtonClass * cls)
{
   GObjectClass * object_class = G_OBJECT_CLASS (cls);
   GtkCellRendererClass * cell_class = GTK_CELL_RENDERER_CLASS (cls);

   cell_class->get_size = ext_button_get_size;
   cell_class->render = ext_button_render;
   cell_class->activate = ext_button_activate;

   #if 0
   g_object_class_install_property
      (object_class,
       PROP_TEXT,
       g_param_spec_string
          ("text",
           "Text",
           "Text on the button",
           NULL,
           GParamFlags (G_PARAM_READABLE | G_PARAM_WRITABLE)));
   #endif

   ext_button_signals [EXT_BUTTON_TOGGLED] =
      g_signal_new
         ("toggled",
          G_OBJECT_CLASS_TYPE (object_class),
          G_SIGNAL_RUN_LAST,
          G_STRUCT_OFFSET (ExtButtonClass, toggled),
          NULL, NULL,
          g_cclosure_marshal_VOID__STRING,
          G_TYPE_NONE, 1,
          G_TYPE_STRING);
}

/* ---------------------------------------------------------------------- */

void ext_button_init (ExtButton * obj)
{
   obj->state = GTK_STATE_NORMAL;
   obj->shadow = GTK_SHADOW_OUT;
}

/* ---------------------------------------------------------------------- */

GtkCellRenderer * ext_button_new ()
{
  ExtButton * obj = EXT_BUTTON (g_object_new (EXT_BUTTON_TYPE, NULL));

  GtkCellRenderer * cell = GTK_CELL_RENDERER (obj);
  #ifndef GTK3
  cell->mode = GTK_CELL_RENDERER_MODE_ACTIVATABLE;
  #endif

  return cell;
}

/* ---------------------------------------------------------------------- */

void ext_button_get_size (GtkCellRenderer * cell,
                          GtkWidget       * widget,
                          Rectangle       * cell_area,
                          gint            * x_offset,
                          gint            * y_offset,
                          gint            * width,
                          gint            * height)
{
   const gint area_width = 24;
   const gint area_height = 16;

   gint xpad, ypad;
   gtk_cell_renderer_get_padding (cell, & xpad, & ypad);

   gfloat xalign, yalign;
   gtk_cell_renderer_get_alignment (cell, & xalign, & yalign);

   gint fixed_width, fixed_height;
   gtk_cell_renderer_get_fixed_size (cell, & fixed_width, & fixed_height);

   gint calc_width = xpad * 2 + area_width;
   gint calc_height = ypad * 2 + area_height;

   if (width != NULL)
      *width = calc_width;

   if (height != NULL)
     *height = calc_height;

   if (cell_area != NULL)
   {
      if (x_offset != NULL)
      {
         gint x_ofs = (gint) (xalign * (fixed_width - calc_width));
         *x_offset = MAX (x_ofs, 0);
      }
      if (y_offset != NULL)
      {
         gint y_ofs = (gint) (yalign * (fixed_height - calc_height));
         *y_offset = MAX (y_ofs, 0);
      }
   }
}

/* ---------------------------------------------------------------------- */

void ext_button_render (GtkCellRenderer      * cell,
                        Context              * context,
                        GtkWidget            * widget,
                        Rectangle            * background_area,
                        Rectangle            * cell_area,
                        #ifndef GTK3
                        Rectangle            * expose_area,
                        #endif
                        GtkCellRendererState   flags)
{
   ExtButton * obj = EXT_BUTTON (cell);

   gint width, height;
   gint x_offset, y_offset;

   ext_button_get_size (cell, widget, cell_area,
                        & x_offset, & y_offset,
                        & width, & height);

   gint xpad, ypad;
   gtk_cell_renderer_get_padding (cell, & xpad, & ypad);

   width = width - xpad*2;
   height = height - ypad*2;

   if (width <= 0 || height <= 0)
      return;

   GtkStateType state = obj->state;
   GtkShadowType shadow = obj->shadow;

   #ifdef GTK3
      cairo_save (context);
   #endif

   gtk_paint_box (gtk_widget_get_style (widget), // style
                  context,
                  state,  // a state
                  shadow, // the type of shadow to draw
                  #ifndef GTK3
                  expose_area, // clip rectangle
                  #endif
                  widget, // the widget
                  "", // a style detail
                  cell_area->x + x_offset + xpad, // x origin of the box
                  cell_area->y + y_offset + ypad, // y origin of the box
                  width - 1, // the width of the box
                  height - 1); // the height of the box

   #ifdef GTK3
      cairo_restore (context);
   #endif

   // !?
   obj->state = GTK_STATE_NORMAL;
   obj->shadow = GTK_SHADOW_OUT;
}

/* ---------------------------------------------------------------------- */

gint ext_button_activate (GtkCellRenderer      * cell,
                          GdkEvent             * event,
                          GtkWidget            * widget,
                          const gchar          * path,
                          Rectangle            * background_area,
                          Rectangle            * cell_area,
                          GtkCellRendererState   flags)
{
   g_signal_emit (cell, ext_button_signals [EXT_BUTTON_TOGGLED], 0, path);
   return TRUE;
}

/* ---------------------------------------------------------------------- */

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
