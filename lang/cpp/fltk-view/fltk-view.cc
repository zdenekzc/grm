/* fltk-view.cc — malé IDE pro generovaný C++ parser (gramatika cmm.g).

   Obdoba vala-view (lang/vala/view) ve FLTK:
     - File > Open .cc: zdrojový soubor do záložky (slovník otevřených
       souborů — znovuotevření přepne na existující záložku),
     - File > Parse C--: parser z cmm.g postaví AST; stromy Classes a
       AST vlevo (generované subitems ()/type_name ()), tabulka
       Properties vpravo (generované properties (PropertyIfc *)),
       Parser output je text AST z produktu s reálnými predikáty
       (python3 lang/vala/view/product.py),
     - klik do stromu: properties + skok na řádek uzlu ve zdroji
       (zvýraznění přes select v text bufferu),
     - run-example.sh: očištěný ukázkový zdroj (bez #include řádků).

   Build: make (translate-cmm.sh vygeneruje parser a produkt; potřebuje
   fltk-devel — fltk-config). */

#include <FL/Fl.H>
#include <FL/Fl_Double_Window.H>
#include <FL/Fl_Menu_Bar.H>
#include <FL/Fl_Tabs.H>
#include <FL/Fl_Group.H>
#include <FL/Fl_Tile.H>
#include <FL/Fl_Tree.H>
#include <FL/Fl_Table.H>
#include <FL/Fl_Text_Buffer.H>
#include <FL/Fl_Text_Editor.H>
#include <FL/Fl_File_Chooser.H>
#include <FL/fl_ask.H>
#include <FL/fl_draw.H>

#include <unistd.h>
#include <cstring>
#include <cstdio>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <map>

#include "parser_lexer.h"   // TreeIfc, PropertyIfc, ParserLexer (EnvInput)
#include "cmm_parser.h"     // Parser + tridy Cmm*
#include "cmm_product.h"    // Product (TextOutput)
#include "inf.h"            // error_jump: chyby bez vyjimek (setjmp/longjmp)

/* ---------------------------------------------------------------------- */

static std::string project_root () {
   // binarka je v <root>/lang/_build/cpp-fltk-view: 4x dirname od souboru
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

static std::string base_name (const std::string & path) {
   size_t pos = path.find_last_of ('/');
   return pos == std::string::npos ? path : path.substr (pos + 1);
}

/* ---------------------------------------------------------------------- */
/* tabulka properties (Fl_Table: dva sloupce jmeno/hodnota)                */

class PropertyTable : public Fl_Table {
   std::vector<std::string> names;
   std::vector<std::string> values;
public:
   PropertyTable (int x, int y, int w, int h) : Fl_Table (x, y, w, h) {
      col_header (true);
      row_header (false);
      col_resize (true);
      row_resize (false);
      cols (2);
      col_width (0, 130);
      col_width (1, 240);
      row_height_all (16);
      when (FL_WHEN_NEVER);
      end ();
   }

   void clear_rows () {
      names.clear ();
      values.clear ();
      rows (0);
      redraw ();
   }

   void add_row (const std::string & name, const std::string & value) {
      names.push_back (name);
      values.push_back (value);
      rows ((int) names.size ());
      redraw ();
   }

   void draw_cell (TableContext ctx, int r, int c, int x, int y, int w, int h) {
      switch (ctx) {
         case CONTEXT_STARTPAGE:
            fl_font (FL_HELVETICA, 12);
            break;
         case CONTEXT_COL_HEADER:
            fl_push_clip (x, y, w, h);
            fl_draw_box (FL_THIN_UP_BOX, x, y, w, h, col_header_color ());
            fl_color (FL_BLACK);
            fl_draw (c == 0 ? "Property" : "Value", x + 4, y, w, h,
                     FL_ALIGN_LEFT);
            fl_pop_clip ();
            break;
         case CONTEXT_CELL:
            fl_push_clip (x, y, w, h);
            fl_color (FL_WHITE);
            fl_rectf (x, y, w, h);
            fl_color (FL_BLACK);
            fl_draw ((c == 0 ? names : values) [r].c_str (), x + 4, y, w, h,
                     FL_ALIGN_LEFT);
            fl_pop_clip ();
            break;
         default:
            break;
      }
   }
};

/* sbirac PropertyIfc: plni tabulku z generovanych properties () metod */
class PropertyFiller : public PropertyIfc {
   PropertyTable * table;
public:
   PropertyFiller (PropertyTable * t) : table (t) { }

   void add_int (string name, int value) override {
      table->add_row (name, std::to_string (value));
   }
   void add_long_long (string name, long long value) override {
      table->add_row (name, std::to_string (value));
   }
   void add_unsigned_short (string name, unsigned short value) override {
      table->add_row (name, std::to_string (value));
   }
   void add_unsigned_char (string name, unsigned char value) override {
      table->add_row (name, std::to_string (value));
   }
   void add_bool (string name, bool value) override {
      table->add_row (name, value ? "true" : "false");
   }
   void add_string (string name, string value) override {
      table->add_row (name, value);
   }
   void add_pointer (string name, CmmBasic * value) override {
      table->add_row (name, value != nullptr ? value->type_name () : "null");
   }
   void add_unknown (string name) override {
      table->add_row (name, "?");
   }
};

/* ---------------------------------------------------------------------- */
/* sbirac TreeIfc: stavi Fl_Tree z generovanych subitems () metod          */


class TreeFiller : public TreeIfc {
   Fl_Tree * tree;
   Fl_Tree_Item * parent_item;             // rodic (primo, bez cest)
   std::vector<CmmBasic *> * nodes;
   int depth;
public:
   TreeFiller (Fl_Tree * t, Fl_Tree_Item * p,
               std::vector<CmmBasic *> * n, int d)
      : tree (t), parent_item (p), nodes (n), depth (d) { }

   void add (string name, CmmBasic * value) override {
      if (value == nullptr || depth > 12)
         return;   // pojistka proti zacykleni
      std::string label = name + ": " + value->type_name ();
      Fl_Tree_Item * item = parent_item->add (tree->prefs (), label.c_str ());
      nodes->push_back (value);
      printf ("TREE: add '%s' -> item=%p\n", label.c_str (), (void *) item);
      if (item != nullptr)
         item->user_data ((void *) (intptr_t) (nodes->size () - 1));
      TreeFiller filler (tree, item, nodes, depth + 1);
      value->subitems (&filler);
   }
};

/* ---------------------------------------------------------------------- */

class FltkView : public Fl_Double_Window {
   Fl_Menu_Bar * menu = nullptr;
   Fl_Tree * class_tree = nullptr;
   Fl_Tree * ast_tree = nullptr;
   Fl_Tabs * src_tabs = nullptr;
   PropertyTable * prop_table = nullptr;
   Fl_Text_Editor * output_editor = nullptr;

   std::map<std::string, Fl_Text_Editor *> open_files;   // cesta -> editor
   std::vector<CmmBasic *> ast_nodes;                    // uzel -> index
   std::vector<CmmBasic *> class_nodes;
   Fl_Text_Editor * parse_editor = nullptr;              // parsovany zdroj
   std::string parse_path;

   void build_trees (int x, int y, int w, int h) {
      Fl_Tabs * tabs = new Fl_Tabs (x, y, w, h);
      tabs->resizable (tabs);

      Fl_Group * class_page = new Fl_Group (x, y + 25, w, h - 25, "Classes");
      class_tree = new Fl_Tree (x + 2, y + 27, w - 4, h - 31);
      class_tree->callback (tree_cb, (void *) this);
      class_tree->item_labelfont (FL_COURIER);
      class_tree->showroot (false);   // bez nadbytecneho korene ROOT
      class_page->resizable (class_tree);
      class_page->end ();

      Fl_Group * ast_page = new Fl_Group (x, y + 25, w, h - 25, "AST");
      ast_tree = new Fl_Tree (x + 2, y + 27, w - 4, h - 31);
      ast_tree->callback (tree_cb, (void *) this);
      ast_tree->item_labelfont (FL_COURIER);
      ast_tree->showroot (false);
      ast_page->resizable (ast_tree);
      ast_page->end ();

      tabs->end ();
   }

public:
   FltkView (int w, int h) : Fl_Double_Window (w, h, "FLTK View (cmm)") {
      begin ();

      menu = new Fl_Menu_Bar (0, 0, w, 25);
      menu->add ("&File/&Open .cc", 0, cb_open, (void *) this);
      menu->add ("&File/&Parse C--", FL_CTRL + 'p', cb_parse, (void *) this);
      menu->add ("&File/&Quit", FL_CTRL + 'q', cb_quit, (void *) this);

      Fl_Tile * tile = new Fl_Tile (0, 25, w, h - 25);
      tile->begin ();

      build_trees (0, 25, 300, h - 25);

      Fl_Tile * right = new Fl_Tile (300, 25, w - 300, h - 25);
      right->begin ();

      int middle = w - 300 - 400;
      src_tabs = new Fl_Tabs (300, 25, middle, h - 25);
      src_tabs->resizable (src_tabs);
      /* Parser output jako stranka zdrojovych zalozek */
      Fl_Group * out_page = new Fl_Group (src_tabs->x (), src_tabs->y () + 25,
                                          src_tabs->w (), src_tabs->h () - 25,
                                          "Parser output");
      output_editor = new Fl_Text_Editor (src_tabs->x () + 2,
          src_tabs->y () + 27, src_tabs->w () - 4, src_tabs->h () - 31);
      output_editor->buffer (new Fl_Text_Buffer ());
      output_editor->textfont (FL_COURIER);
      output_editor->wrap_mode (Fl_Text_Display::WRAP_NONE, 0);
      out_page->resizable (output_editor);
      out_page->end ();
      src_tabs->add (out_page);
      src_tabs->end ();

      prop_table = new PropertyTable (300 + middle, 25, 400, h - 25);

      right->end ();
      tile->end ();

      resizable (tile);
      end ();
   }

   /* ---------------------------------------------------------------- */
   /* otevreni souboru (slovník otevrenych souboru)                     */

   Fl_Text_Editor * open_path (const std::string & file_name) {
      std::string path = file_name;
      if (! path.empty () && path [0] != '/')
         path = project_root () + "/" + path;

      auto found = open_files.find (path);
      if (found != open_files.end ()) {
         src_tabs->value ((Fl_Group *) found->second->parent ());
         return found->second;   // jiz otevreno: prepnout na zalozku
      }

      std::ifstream input (path);
      if (! input) {
         fl_alert ("Cannot open file:\n%s", path.c_str ());
         return nullptr;
      }
      std::ostringstream text;
      text << input.rdbuf ();

      int sw = src_tabs->w (), sh = src_tabs->h ();

      Fl_Group * page = new Fl_Group (src_tabs->x (), src_tabs->y () + 25,
                                      sw, sh - 25);
      page->copy_label (base_name (path).c_str ());   // vlastni kopie labelu
      auto buffer = new Fl_Text_Buffer ();
      buffer->text (text.str ().c_str ());
      auto editor = new Fl_Text_Editor (src_tabs->x () + 2,
                                        src_tabs->y () + 27, sw - 4, sh - 31);
      editor->buffer (buffer);
      editor->textfont (FL_COURIER);
      editor->wrap_mode (Fl_Text_Display::WRAP_NONE, 0);
      page->resizable (editor);
      page->end ();
      src_tabs->add (page);
      src_tabs->value (page);

      open_files [path] = editor;
      editor->user_data ((void *) new std::string (path));
      return editor;
   }

   Fl_Text_Editor * current_editor () {
      auto page = (Fl_Group *) src_tabs->value ();
      for (int i = 0 ; i < page->children () ; i++) {
         auto editor = dynamic_cast<Fl_Text_Editor *> (page->child (i));
         if (editor != nullptr)
            return editor;
      }
      return nullptr;
   }

   std::string current_path (Fl_Text_Editor * editor) {
      auto data = (std::string *) editor->user_data ();
      return data != nullptr ? *data : std::string ();
   }

   /* ---------------------------------------------------------------- */
   /* Parse C--                                                        */

   void on_parse () {
      auto editor = current_editor ();
      if (editor == nullptr)
         return;
      parse_editor = editor;
      parse_path = current_path (editor);

      /* stromy z C++ AST (generovane subitems ()/type_name ()). Chyby
         parseru/lexeru bez vyjimek: setjmp v tomto ramci, longjmp
         z raise_error (jinak by runtime zavolal exit (1)). */
      CmmStatSect * tree = nullptr;
      std::string parse_error;
      error_jump_ready = true;
      if (setjmp (error_jump) == 0) {
         Parser p;
         p.open (parse_path.c_str ());
         p.nextToken ();
         tree = p.parse_declaration_list ();
      } else {
         /* last_error_* obsahuje popis; zprava uz byla vypsana */
         parse_error = "parse error: " + last_error_msg + " (" +
                       last_error_file_name + ":" +
                       std::to_string (last_error_line) + ":" +
                       std::to_string (last_error_column) + ")";
      }
      error_jump_ready = false;
      if (! parse_error.empty ()) {
         /* parse selzal: stromy zustanou prazdne, chybu videt v Parser
            output (holý parser má jen stuby predikatu - plne priklady
            jako btree.cc zvlada jen cmm_comp.CmmCustomCompiler) */
         output_editor->buffer ()->append (
            (std::string ("--- ") + parse_error + "\n").c_str ());
      }
      /* clear () smaze i korenovy prvek Fl_Tree (root () pak vraci nil):
         mazeme jen deti korene */
      class_tree->root ()->clear_children ();
      ast_tree->root ()->clear_children ();
      ast_nodes.clear ();
      class_nodes.clear ();
      printf ("PARSE: tree=%p type=%s\n", (void *) tree,
              tree != nullptr ? tree->type_name ().c_str () : "(null)");
      if (tree != nullptr) {
         std::string root_label = "root: " + std::string (tree->type_name ());
         Fl_Tree_Item * item = ast_tree->root ()->add (ast_tree->prefs (),
                                                       root_label.c_str ());
         ast_nodes.push_back (tree);
         printf ("TREE: ast root '%s' -> item=%p\n", root_label.c_str (),
                 (void *) item);
         if (item != nullptr)
            item->user_data ((void *) (intptr_t) (ast_nodes.size () - 1));
         TreeFiller filler (ast_tree, item, &ast_nodes, 1);
         tree->subitems (&filler);
         printf ("TREE: ast items=%d\n", (int) ast_nodes.size ());
         ast_tree->redraw ();
         walk_classes (tree, nullptr, 0);
         printf ("TREE: class items=%d\n", (int) class_nodes.size ());
         {  // dump skutecneho obsahu stromu
            int seq = 0;
            for (Fl_Tree_Item * it = class_tree->first () ; it != nullptr ;
                 it = class_tree->next (it)) {
               printf ("CLASSROW %d: '%s' children=%d\n", seq++,
                       it->label () ? it->label () : "(null)",
                       it->children ());
            }
         }
         class_tree->redraw ();
         fill_properties (tree);   // properties korene
      }

      /* Parser output: produkt s reálnymi predikaty (python) */
      std::string cmd = "python3 '" + project_root () +
         "/lang/vala/view/product.py' '" + parse_path + "' 2>&1";
      FILE * pipe = popen (cmd.c_str (), "r");
      std::ostringstream out;
      if (pipe != nullptr) {
         char buf [4096];
         size_t len;
         while ((len = fread (buf, 1, sizeof (buf), pipe)) > 0)
            out.write (buf, (std::streamsize) len);
         pclose (pipe);
      }
      output_editor->buffer ()->text (out.str ().c_str ());
      src_tabs->value ((Fl_Group *) output_editor->parent ());
   }

   /* strom trid: CmmClassDecl, jeho polozky a metody */
   Fl_Tree_Item * class_parent (Fl_Tree_Item * parent) {
      return parent != nullptr ? parent : class_tree->root ();
   }

   void walk_classes (CmmBasic * node, Fl_Tree_Item * parent, int depth) {
      if (node == nullptr || depth > 12)
         return;
      if (dynamic_cast<CmmClassDecl *> (node) != nullptr) {
         auto cls = (CmmClassDecl *) node;
         std::string name = "?";
         auto simple = dynamic_cast<CmmSimpleName *> (cls->simp_name);
         if (simple != nullptr)
            name = simple->id;
         Fl_Tree_Item * item = add_class_item (parent, "class " + name, node);
         if (cls->members != nullptr) {
            size_t count = cls->members->items.size ();
            for (size_t i = 0 ; i < count ; i++)
               class_item (item, cls->members->items [i], depth + 1);
         }
         return;   // clenove prochazeni vyse
      }
      /* obecny uzel: deti pres generovane subitems () */
      SubWalker walker (this, parent, depth);
      node->subitems (&walker);
   }

   class SubWalker : public TreeIfc {
      FltkView * view;
      Fl_Tree_Item * parent;
      int depth;
   public:
      SubWalker (FltkView * v, Fl_Tree_Item * p, int d)
         : view (v), parent (p), depth (d) { }
      void add (string name, CmmBasic * value) override {
         if (value != nullptr)
            view->walk_classes (value, parent, depth + 1);
      }
   };

   /* polozky stromu trid: primo pod rodice (cesty ve Fl_Tree koliduji
      u duplicitnich jmen a po prejmenovani) */
   Fl_Tree_Item * add_class_item (Fl_Tree_Item * parent, const std::string & label,
                                  CmmBasic * node) {
      Fl_Tree_Item * item = class_parent (parent)->add (class_tree->prefs (),
                                                        label.c_str ());
      printf ("CLASSTREE: add '%s' -> item=%p\n", label.c_str (),
              (void *) item);
      class_nodes.push_back (node);
      if (item != nullptr)
         item->user_data ((void *) (intptr_t) (class_nodes.size () - 1));
      return item;
   }

   void class_item (Fl_Tree_Item * parent, CmmStat * stat, int depth) {
      if (dynamic_cast<CmmClassDecl *> (stat) != nullptr) {
         walk_classes (stat, parent, depth);   // vnorena trida
         return;
      }
      auto decl = dynamic_cast<CmmSimpleDecl *> (stat);
      if (decl == nullptr)
         return;
      bool is_method = decl->body != nullptr;
      /* items je Sequence < CmmSimpleItem * > (ne pointer) */
      for (int i = 0 ; i < decl->items.size () ; i++) {
         auto item = decl->items.get (i);
         if (item == nullptr || item->declarator == nullptr)
            continue;
         std::string name = declarator_name (item->declarator);
         if (name.empty ())
            continue;
         std::string label = name + (is_method ? " ()" : "");
         Fl_Tree_Item * branch = class_parent (parent)->add (class_tree->prefs (),
                                                             label.c_str ());
         printf ("CLASSTREE: add '%s' -> item=%p\n", label.c_str (),
                 (void *) branch);
         class_nodes.push_back (stat);
         if (branch != nullptr)
            branch->user_data ((void *) (intptr_t) (class_nodes.size () - 1));
      }
   }

   std::string declarator_name (CmmDeclarator * d) {
      if (auto basic = dynamic_cast<CmmBasicDeclarator *> (d)) {
         auto simple = dynamic_cast<CmmSimpleName *> (basic->qual_name);
         return simple != nullptr ? simple->id : std::string ();
      }
      /* pointer/funkce/pole/nested: pres subitems k vnitrnimu deklaratoru */
      std::string result;
      class NameWalker : public TreeIfc {
         FltkView * view;
         std::string * result;
      public:
         NameWalker (FltkView * v, std::string * r)
            : view (v), result (r) { }
         void add (string name, CmmBasic * value) override {
            if (* result != "" || value == nullptr)
               return;
            if (auto inner = dynamic_cast<CmmDeclarator *> (value)) {
               std::string sub = view->declarator_name (inner);
               if (! sub.empty ())
                  * result = sub;
            }
         }
      } walker (this, & result);
      d->subitems (& walker);
      return result;
   }

   void fill_properties (CmmBasic * node) {
      prop_table->clear_rows ();
      node->properties (new PropertyFiller (prop_table));
   }

   /* klik do stromu: properties + skok na radek uzlu ve zdroji
      (CmmBasic.src_line je jednobazovy; src_file > 0 jsou include
      soubory - ty se oteviraji, az budou includes podporovany) */
   static void tree_cb (Fl_Widget * w, void * data) {
      Fl_Tree * tree = (Fl_Tree *) w;
      if (tree->callback_reason () != FL_TREE_REASON_SELECTED)
         return;
      Fl_Tree_Item * item = tree->callback_item ();
      if (item == nullptr)
         return;
      auto win = (FltkView *) data;
      intptr_t inx = (intptr_t) item->user_data ();
      CmmBasic * node = nullptr;
      if (tree == win->ast_tree && inx >= 0 &&
          (size_t) inx < win->ast_nodes.size ())
         node = win->ast_nodes [inx];
      if (tree == win->class_tree && inx >= 0 &&
          (size_t) inx < win->class_nodes.size ())
         node = win->class_nodes [inx];
      if (node == nullptr)
         return;
      win->fill_properties (node);
      win->jump_to_node (node);
   }

   void jump_to_node (CmmBasic * node) {
      /* src_file je index vstupu lexeru (prvni soubor ma 1, ne 0);
         view parsuje jediny soubor, takze se pouzije vzdy parse_editor
         (include soubory az budou podporovany) */
      if (node->src_line <= 0)
         return;
      if (parse_editor == nullptr)
         return;
      /* nejdriv zalozku se zdrojem, pak selekce radku a fokus - FLTK
         kresli selekci jen ve fokusovanem Fl_Text_Display */
      src_tabs->value ((Fl_Group *) parse_editor->parent ());
      auto buffer = parse_editor->buffer ();
      int pos = buffer->skip_lines (0, node->src_line - 1);
      int end = buffer->line_end (pos);
      parse_editor->insert_position (pos);
      buffer->select (pos, end);      // zvyrazneni radku
      parse_editor->show_insert_position ();
      parse_editor->take_focus ();
   }

   /* ---------------------------------------------------------------- */
   /* callbacks                                                        */

   static void cb_open (Fl_Widget *, void * data) {
      auto win = (FltkView *) data;
      const char * path = fl_file_chooser ("Open a .cc file", "*.cc", "");
      if (path != nullptr)
         win->open_path (path);
   }

   static void cb_parse (Fl_Widget *, void * data) {
      ((FltkView *) data)->on_parse ();
   }

   static void cb_quit (Fl_Widget *, void * data) {
      ((FltkView *) data)->hide ();
   }
};

/* ---------------------------------------------------------------------- */

int main (int argc, char * argv []) {
   bool parse = false;
   bool no_default = false;
   bool opened = false;
   const char * open_file = nullptr;

   for (int i = 1 ; i < argc ; i++) {
      if (std::strcmp (argv [i], "--parse") == 0)
         parse = true;
      else if (std::strcmp (argv [i], "--no-default") == 0)
         no_default = true;
      else {
         open_file = argv [i];
         opened = true;
      }
   }

   FltkView win (1400, 900);
   win.show ();   // argumenty parujeme sami (FLTK by --no-default ukoncil)

   /* vychozi priklad, neni-li potacen (--no-default) */
   if (! opened && ! no_default)
      win.open_path ("tests/parsers/cmm_demo.cc");
   if (open_file != nullptr)
      win.open_path (open_file);
   if (parse)
      win.on_parse ();   // Parser output + stromy hned

   return Fl::run ();
}

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
