
/* color-renderer.cc */

/* from gtk+-2.8.4/gtk/gtkcellrenderer... */

/* ---------------------------------------------------------------------- */

#define EXT_COLOR_TYPE       (ext_color_get_type ())
#define EXT_COLOR(obj)       (G_TYPE_CHECK_INSTANCE_CAST ((obj), EXT_COLOR_TYPE, ExtColor))
#define EXT_COLOR_CLASS(cls) (G_TYPE_CHECK_CLASS_CAST ((cls), EXT_COLOR, ExtColorClass))
#define IS_EXT_COLOR(obj)    (G_TYPE_CHECK_INSTANCE_TYPE ((obj), EXT_COLOR_TYPE))

typedef struct _ExtColor      ExtColor;
typedef struct _ExtColorClass ExtColorClass;

struct _ExtColor
{
   GtkCellRenderer parent;

   /*< private >*/
   GdkColor color;
};

struct _ExtColorClass
{
   GtkCellRendererClass parent_class;

   void (* toggled) (GtkCellRendererToggle * cell_renderer_toggle,
                     const gchar           * path);
};

GType             ext_color_get_type ();
GtkCellRenderer * ext_color_new      ();

/* ---------------------------------------------------------------------- */

enum ExtColorProperty
{
   PROP_COLOR = 1
};

enum ExtColorSignal
{
  EXT_COLOR_TOGGLED,
  EXT_COLOR_LAST_SIGNAL
};

static guint ext_color_signals [EXT_COLOR_LAST_SIGNAL] = { 0 };

/* ---------------------------------------------------------------------- */

#ifdef GTK3
   typedef const GdkRectangle Rectangle;
   typedef cairo_t Context;
#else
   typedef GdkRectangle Rectangle;
   typedef GdkDrawable Context;
#endif

/* ---------------------------------------------------------------------- */

void ext_color_init       (ExtColor      * cell);
void ext_color_class_init (ExtColorClass * cls);

void ext_color_get_property (GObject     * object,
                             guint         param_id,
                             GValue      * value,
                             GParamSpec  * pspec);

void ext_color_set_property (GObject      * object,
                             guint          param_id,
                             const GValue * value,
                             GParamSpec   * pspec);

void ext_color_set_color (ExtColor * obj,
                          GdkColor * param);

void ext_color_get_size (GtkCellRenderer * cell,
                         GtkWidget       * widget,
                         Rectangle       * cell_area,
                         gint            * x_offset,
                         gint            * y_offset,
                         gint            * width,
                         gint            * height);

void ext_color_render (GtkCellRenderer      * cell,
                       Context              * context,
                       GtkWidget            * widget,
                       Rectangle            * background_area,
                       Rectangle            * cell_area,
                       #ifndef GTK3
                       Rectangle            * expose_area,
                       #endif
                       GtkCellRendererState   flags);

gint ext_color_activate (GtkCellRenderer      * cell,
                         GdkEvent             * event,
                         GtkWidget            * widget,
                         const gchar          * path,
                         Rectangle            * background_area,
                         Rectangle            * cell_area,
                         GtkCellRendererState   flags);

GtkCellEditable * ext_color_start_editing (GtkCellRenderer      * cell,
                                           GdkEvent             * event,
                                           GtkWidget            * widget,
                                           const gchar          * path,
                                           GdkRectangle         * background_area,
                                           GdkRectangle         * cell_area,
                                           GtkCellRendererState   flags);

/* ---------------------------------------------------------------------- */

GType ext_color_get_type (void)
{
   static GType ext_color_type = 0;

   if (! ext_color_type)
   {
      static const GTypeInfo ext_color_info =
      {
         sizeof (ExtColorClass),
         NULL, // base_init
         NULL, // base_finalize
         (GClassInitFunc) ext_color_class_init,
         NULL, // class_finalize
         NULL, // class_data
         sizeof (ExtColor),
         0, // n_preallocs
         (GInstanceInitFunc) ext_color_init,
      };

      ext_color_type = g_type_register_static
         (GTK_TYPE_CELL_RENDERER,
          "ExtColor",
          & ext_color_info,
          GTypeFlags (0));
   }

   return ext_color_type;
}

/* ---------------------------------------------------------------------- */

void ext_color_class_init (ExtColorClass * cls)
{
   GObjectClass * object_class = G_OBJECT_CLASS (cls);
   GtkCellRendererClass * cell_class = GTK_CELL_RENDERER_CLASS (cls);

   object_class->get_property = ext_color_get_property;
   object_class->set_property = ext_color_set_property;

   cell_class->get_size = ext_color_get_size;
   cell_class->render = ext_color_render;
   cell_class->activate = ext_color_activate;

   g_object_class_install_property
      (object_class,
       PROP_COLOR,
       g_param_spec_boxed
          ("color",
           "Color",
           "Color as a GdkColor",
           GDK_TYPE_COLOR,
           GParamFlags (G_PARAM_READABLE | G_PARAM_WRITABLE)));

   ext_color_signals [EXT_COLOR_TOGGLED] =
      g_signal_new
         ("toggled",
          G_OBJECT_CLASS_TYPE (object_class),
          G_SIGNAL_RUN_LAST,
          G_STRUCT_OFFSET (ExtColorClass, toggled),
          NULL, NULL,
          g_cclosure_marshal_VOID__STRING,
          G_TYPE_NONE, 1,
          G_TYPE_STRING);
}

/* ---------------------------------------------------------------------- */

void ext_color_init (ExtColor * obj)
{
   obj->color.pixel = 0;
   obj->color.red = 255 << 8;
   obj->color.green = 255 << 8;
   obj->color.blue = 255 << 8;
}

/* ---------------------------------------------------------------------- */

GtkCellRenderer * ext_color_new ()
{
  ExtColor * obj = EXT_COLOR (g_object_new (EXT_COLOR_TYPE, NULL));

  GtkCellRenderer * cell = GTK_CELL_RENDERER (obj);
  #ifndef GTK3
  cell->mode = GTK_CELL_RENDERER_MODE_ACTIVATABLE;
  #endif

  return cell;
}

/* ---------------------------------------------------------------------- */

void ext_color_get_property (GObject     * object,
                             guint         param_id,
                             GValue      * value,
                             GParamSpec  * pspec)
{
   ExtColor * obj = EXT_COLOR (object);

   switch (param_id)
   {
      case PROP_COLOR:
         {
            GdkColor color;

            color.pixel = 0; // !?
            color.red   = obj->color.red;
            color.green = obj->color.green;
            color.blue  = obj->color.blue;

            g_value_set_boxed (value, &color);
         }
         break;
   }
}

void ext_color_set_property (GObject      * object,
                             guint          param_id,
                             const GValue * value,
                             GParamSpec   * pspec)
{
   ExtColor * obj = EXT_COLOR (object);

   switch (param_id)
   {
      case PROP_COLOR:
         ext_color_set_color (obj, static_cast <GdkColor * > (g_value_get_boxed (value)));
         break;
   }
}

void ext_color_set_color (ExtColor * obj,
                          GdkColor * param)
{
   g_return_if_fail (IS_EXT_COLOR (obj));

   obj->color.pixel = 0; // !?
   obj->color.red   = param->red;
   obj->color.green = param->green;
   obj->color.blue  = param->blue;

   g_object_notify (G_OBJECT (obj), "color");
}

/* ---------------------------------------------------------------------- */

void ext_color_get_size (GtkCellRenderer * cell,
                         GtkWidget       * widget,
                         Rectangle    * cell_area,
                         gint            * x_offset,
                         gint            * y_offset,
                         gint            * width,
                         gint            * height)
{
   const gint color_area_width = 24;
   const gint color_area_height = 16;

   gint xpad, ypad;
   gtk_cell_renderer_get_padding (cell, & xpad, & ypad);

   gfloat xalign, yalign;
   gtk_cell_renderer_get_alignment (cell, & xalign, & yalign);

   gint fixed_width, fixed_height;
   gtk_cell_renderer_get_fixed_size (cell, & fixed_width, & fixed_height);

   gint calc_width = xpad * 2 + color_area_width;
   gint calc_height = ypad * 2 + color_area_height;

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

void ext_color_render (GtkCellRenderer      * cell,
                       Context              * context,
                       GtkWidget            * widget,
                       Rectangle            * background_area,
                       Rectangle            * cell_area,
                       #ifndef GTK3
                       Rectangle            * expose_area,
                       #endif
                       GtkCellRendererState   flags)
{
   ExtColor * obj = EXT_COLOR (cell);

   gint xpad, ypad;
   gtk_cell_renderer_get_padding (cell, & xpad, & ypad);

   GdkRectangle pix_rect;

   ext_color_get_size (cell, widget, cell_area,
                       & pix_rect.x,
                       & pix_rect.y,
                       & pix_rect.width,
                       & pix_rect.height);

   pix_rect.x += cell_area->x;
   pix_rect.y += cell_area->y;
   pix_rect.width  -= xpad * 2;
   pix_rect.height -= ypad * 2;

   GdkRectangle draw_rect;

   #ifndef GTK3
   if (gdk_rectangle_intersect (cell_area, & pix_rect, & draw_rect) &&
       gdk_rectangle_intersect (expose_area, & draw_rect, & draw_rect))
   {
      GdkColor border;
      border = widget->style->bg [GTK_STATE_NORMAL];
      // border = widget->style->light [GTK_STATE_NORMAL];

      GdkGC * gc = gdk_gc_new (context);

      gdk_gc_set_rgb_fg_color (gc, & border);
      gdk_draw_rectangle (context, // drawable
                          gc, // gc
                          false, // filled
                          draw_rect.x,
                          draw_rect.y,
                          draw_rect.width,
                          draw_rect.height);

      gdk_gc_set_rgb_fg_color (gc, & obj->color); // foreground color is used as fill color
      gdk_draw_rectangle (context, // drawable
                          gc, // gc
                          true, // filled
                          draw_rect.x+1,
                          draw_rect.y+1,
                          draw_rect.width-1,
                          draw_rect.height-1);

      g_object_unref (gc);
   }
   #endif
}

/* ---------------------------------------------------------------------- */

gint ext_color_activate (GtkCellRenderer      * cell,
                         GdkEvent             * event,
                         GtkWidget            * widget,
                         const gchar          * path,
                         Rectangle            * background_area,
                         Rectangle            * cell_area,
                         GtkCellRendererState   flags)
{
   g_signal_emit (cell, ext_color_signals [EXT_COLOR_TOGGLED], 0, path);

   return FALSE;
}

/* ---------------------------------------------------------------------- */

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
