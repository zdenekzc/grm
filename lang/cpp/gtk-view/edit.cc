
/* edit.cc */

#include "edit.h"

#if GTK_CHECK_VERSION (2,0,0)
   #define GTK2
#endif

#if GTK_CHECK_VERSION (4,0,0)
   #define GTK4
#endif

#ifdef NEW_EDIT
   #ifdef SOURCE_VIEW
      #ifdef GTK4
         #include <gtksourceview/gtksource.h>
      #else
         #include <gtksourceview/gtksourceview.h>
         #include <gtksourceview/gtksourcebuffer.h>
         #include <gtksourceview/gtksourcecompletion.h>
         #include <gtksourceview/gtksourcelanguagemanager.h>
         #include <gtksourceview/completion-providers/words/gtksourcecompletionwords.h>
      #endif
   #endif
#endif


inline char * conv_empty (string s)
{
   if (s == "")
      return g_strdup ("");
   else
      return g_strdup (s.c_str ());
}

/********************************** EDIT **********************************/

Edit::Edit ()
{
   #ifdef NEW_EDIT
      #ifndef SOURCE_VIEW
         handle = gtk_text_view_new ();
      #endif

      #ifdef SOURCE_VIEW
         handle = gtk_source_view_new ();

         // source view languages : "c", "python", "pascal", "sh"
         GtkSourceLanguageManager * lm = gtk_source_language_manager_new ();
         GtkSourceLanguage * lang = gtk_source_language_manager_get_language (lm, "c");
         GtkTextBuffer * buffer = gtk_text_view_get_buffer (GTK_TEXT_VIEW (handle));
         gtk_source_buffer_set_language (GTK_SOURCE_BUFFER (buffer), lang);

         GtkSourceCompletionWords * words = gtk_source_completion_words_new ("words", NULL);
         gtk_source_completion_words_register (words, buffer);
         GtkSourceCompletion * comp = gtk_source_view_get_completion (GTK_SOURCE_VIEW (handle));
         gtk_source_completion_add_provider (comp, GTK_SOURCE_COMPLETION_PROVIDER (words), NULL);

         string keyword = "abeceda klicova slova";
         GtkSourceBuffer * keywords_buffer = gtk_source_buffer_new (NULL);
         gtk_text_buffer_set_text (GTK_TEXT_BUFFER (keywords_buffer), conv_empty (keyword), keyword.length ());
         GtkSourceCompletionWords * keywords_completion = gtk_source_completion_words_new ("keywords", NULL);
         gtk_source_completion_words_register (keywords_completion, GTK_TEXT_BUFFER (keywords_buffer));
         gtk_source_completion_add_provider (comp, GTK_SOURCE_COMPLETION_PROVIDER (keywords_completion), NULL);
      #endif
   #else
      handle = gtk_text_new (NULL, NULL);
   #endif
}

void Edit::setText (string text)
{
   #ifdef NEW_EDIT
      GtkTextBuffer * buffer = gtk_text_view_get_buffer (GTK_TEXT_VIEW (handle));
      gtk_text_buffer_set_text (buffer, conv_empty (text), text.length ());
   #else
      gtk_editable_delete_text (GTK_EDITABLE (handle), 0, - 1);
      gtk_text_insert (GTK_TEXT (handle),
         NULL,  /* font */
         NULL,  /* foreground color */
         NULL,  /* background color */
         conv_empty (text),
         text.length ());
   #endif
}

string Edit::getText ()
{
   #ifdef NEW_EDIT
      GtkTextBuffer * buffer = gtk_text_view_get_buffer (GTK_TEXT_VIEW (handle));
      GtkTextIter start;
      GtkTextIter end;
      gtk_text_buffer_get_bounds (buffer, & start, & end);
      gchar * text = gtk_text_buffer_get_text (buffer, & start, & end, false);
      string result = text != NULL ? string (text) : string ();
      g_free (text);
      return result;
   #else
      gchar * text = gtk_editable_get_chars (GTK_EDITABLE (handle), 0, - 1);
      string result = text != NULL ? string (text) : string ();
      g_free (text);
      return result;
   #endif
}

/**************************************************************************/

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
