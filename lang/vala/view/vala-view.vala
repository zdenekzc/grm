/* vala-view.vala — malé IDE pro generovaný Vala parser (gramatika cmm.g).

   Původní gibbon vala-view používal Gtk.SourceView (gtksourceview3),
   který v tomto prostředí není; zde je zjednodušený port na Gtk.TextView.

   Funkce:
     - File > Open: .cc zdroj do nové záložky (vice souboru vedle sebe),
     - Parse C--: aktuální zdroj předá vygenerovanému Parser/Product
       z cmm.g; výstup produktu (cproduct) se vypíše do záložky
       "Parser output",
     - strom tříd (Classes) a strom AST (Tree) vlevo.

   Stromy staví na introspekci vygenerovaných tříd: každý uzel má
   type_name () a subitems (TreeIfc) (cparser.py --vala, old_aux).

   Build: sh translate.sh && make (viz makefile). */

using Gtk;

/* jeden poduzel v subitems (TreeIfc) */
private class Entry {
    public string name;
    public CmmBasic node;
    public Entry (string n, CmmBasic b) { name = n; node = b; }
}

/* sbér poduzlu pres vygenerovane subitems () */
private class SubItems : GLib.Object, TreeIfc {
    public Entry [] entries = new Entry [0];
    public void add (string name, CmmBasic value) {
        entries += new Entry (name, value);
    }
}

/* sbirac PropertyIfc: naplni tabulku properties z vygenerovanych
   properties () metod uzlu */
private class PropertyFiller : GLib.Object, PropertyIfc {
    Gtk.ListStore store;
    public PropertyFiller (Gtk.ListStore s) { store = s; }

    void append (string name, string value) {
        TreeIter iter;
        store.append (out iter);
        store.set (iter, 0, name, 1, value, -1);
    }

    public void add_int (string name, int value) { append (name, value.to_string ()); }
    public void add_long_long (string name, int64 value) { append (name, value.to_string ()); }
    public void add_unsigned_short (string name, ushort value) { append (name, value.to_string ()); }
    public void add_unsigned_char (string name, uchar value) { append (name, value.to_string ()); }
    public void add_bool (string name, bool value) { append (name, value ? "true" : "false"); }
    public void add_string (string name, string value) { append (name, value); }
    public void add_pointer (string name, CmmBasic value) {
        append (name, value != null ? value.type_name () : "null");
    }
    public void add_unknown (string name) { append (name, "?"); }
}

public class ValaView : Gtk.Window
{
    private Gtk.Notebook notebook;          // vpravo: zdroje + Parser output
    private Gtk.Notebook tree_book;         // vlevo: Classes / AST
    private Gtk.TreeView ast_tree;          // vlevo dole: strom AST
    private Gtk.TreeStore ast_store;
    private CmmBasic [] ast_nodes;          // index -> uzel (properties)
    private CmmBasic [] class_nodes;        // index -> uzel (properties trid)
    private Gtk.TreeView prop_view;         // vpravo: tabulka properties
    private Gtk.ListStore prop_store;
    private Gtk.Label prop_title;
    private Gtk.TextView parse_source_view;  // zdroj, ktery se parsuje (skok na radek)
    private GLib.HashTable<string, Gtk.Widget> open_files;
       // slovnik otevrenych souboru: absolutni cesta -> stranka notebooku
    private bool tree_fill = false;          // pri plneni stromu neskakat
    private Gtk.TreeView class_tree;        // vlevo nahore: strom trid
    private Gtk.TreeStore class_store;
    private int output_page = -1;
    private Gtk.TextView output_view;

    public ValaView () {}

    construct {
        title = "Vala View (cmm)";
        set_default_size (1100, 700);
        window_position = Gtk.WindowPosition.CENTER;

        /* Menu */
        var menu_bar = new Gtk.MenuBar ();
        var item_file = new Gtk.MenuItem.with_label ("File");
        menu_bar.add (item_file);
        var file_menu = new Gtk.Menu ();
        item_file.set_submenu (file_menu);

        var item_open = new Gtk.MenuItem.with_label ("Open .cc");
        file_menu.add (item_open);
        var item_parse = new Gtk.MenuItem.with_label ("Parse C--");
        file_menu.add (item_parse);
        var item_quit = new Gtk.MenuItem.with_label ("Quit");
        file_menu.add (item_quit);

        /* stromy vlevo */
        /* sloupec 1 = radek ve zdroji (skok), 2 = index uzlu (properties) */
        class_store = new TreeStore (3, typeof (string), typeof (int), typeof (int));
        class_tree = new TreeView.with_model (class_store);
        class_tree.insert_column_with_attributes (-1, "Classes",
            new CellRendererText (), "text", 0, null);

        /* sloupec 1 = index uzlu v ast_nodes (properties po vyberu) */
        ast_store = new TreeStore (2, typeof (string), typeof (int));
        ast_tree = new TreeView.with_model (ast_store);
        ast_tree.insert_column_with_attributes (-1, "AST",
            new CellRendererText (), "text", 0, null);
        ast_tree.get_selection ().changed.connect (on_ast_selected);
        ast_tree.row_activated.connect (on_ast_activated);   // skok az na dvojklik
        class_tree.row_activated.connect (on_class_activated);
        class_tree.get_selection ().changed.connect (on_class_selected);

        var class_scroll = new Gtk.ScrolledWindow (null, null);
        class_scroll.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
        class_scroll.add (class_tree);
        class_scroll.vexpand = true;

        var ast_scroll = new Gtk.ScrolledWindow (null, null);
        ast_scroll.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
        ast_scroll.add (ast_tree);
        ast_scroll.vexpand = true;

        tree_book = new Gtk.Notebook ();
        tree_book.hexpand = true;
        tree_book.vexpand = true;
        tree_book.append_page (class_scroll, new Label ("Classes"));
        tree_book.append_page (ast_scroll, new Label ("AST"));

        /* záložky zdroju + vystup vpravo */
        notebook = new Notebook ();
        notebook.hexpand = true;
        notebook.vexpand = true;

        /* tabulka properties nejvice vpravo (vybrany uzel AST) */
        prop_store = new Gtk.ListStore (2, typeof (string), typeof (string));
        prop_view = new Gtk.TreeView.with_model (prop_store);
        prop_view.insert_column_with_attributes (-1, "Property",
            new CellRendererText (), "text", 0, null);
        prop_view.insert_column_with_attributes (-1, "Value",
            new CellRendererText (), "text", 1, null);
        prop_title = new Gtk.Label ("");
        prop_title.xalign = 0.0f;
        var prop_scroll = new Gtk.ScrolledWindow (null, null);
        prop_scroll.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
        prop_scroll.add (prop_view);
        prop_scroll.hexpand = true;
        prop_scroll.vexpand = true;
        var prop_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
        prop_box.pack_start (prop_title, false, false, 2);
        prop_box.pack_start (prop_scroll, true, true, 0);

        var right_paned = new Paned (Gtk.Orientation.HORIZONTAL);
        right_paned.hexpand = true;
        right_paned.vexpand = true;
        right_paned.add1 (notebook);
        right_paned.add2 (prop_box);
        right_paned.position = 640;

        var paned = new Paned (Gtk.Orientation.HORIZONTAL);
        paned.hexpand = true;
        paned.vexpand = true;
        paned.add1 (tree_book);
        paned.add2 (right_paned);
        paned.position = 300;

        var vbox = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
        vbox.pack_start (menu_bar, false, false, 0);
        vbox.pack_start (paned, true, true, 0);
        this.add (vbox);

        item_open.activate.connect (on_open);
        item_parse.activate.connect (on_parse);
        item_quit.activate.connect (Gtk.main_quit);
        destroy.connect (Gtk.main_quit);

        open_files = new GLib.HashTable<string, Gtk.Widget> (str_hash, str_equal);
    }

    /* ---------------------------------------------------------------- */
    /* zdrojove soubory v zalozkach                                     */

    /* koren projektu: binarka je v <root>/lang/_build/vala-view (4x dirname
       od souboru binarky) */
    private string project_root () {
        var exe = GLib.FileUtils.read_link ("/proc/self/exe");
        if (exe == null)
            return ".";
        return GLib.Path.get_dirname (GLib.Path.get_dirname (
               GLib.Path.get_dirname (GLib.Path.get_dirname (exe))));
    }

    private Gtk.TextView open_path (string file_name) {
        /* relativni cesty jsou vuci korenu projektu (zadne ../ na zacatku) */
        string path = file_name;
        if (!GLib.Path.is_absolute (path))
            path = GLib.Path.build_filename (project_root (), file_name);

        /* jiz otevreny soubor: prepnout na jeho zalozku */
        var existing = open_files.lookup (path);
        if (existing != null) {
            notebook.set_current_page (notebook.page_num (existing));
            var scroll0 = existing as Gtk.Bin;
            return (scroll0 != null ? scroll0.get_child () : existing)
                   as Gtk.TextView;
        }

        string text = "";
        try {
            uint8[] contents;
            string etag;
            var file = File.new_for_path (path);
            file.load_contents (null, out contents, out etag);
            text = (string) contents;
        } catch (Error e) {
            stdout.printf ("Error: %s\n", e.message);
            return null;
        }

        var view = new Gtk.TextView ();
        view.set_wrap_mode (Gtk.WrapMode.NONE);
        view.monospace = true;
        view.buffer.text = text;
        var scroll = new Gtk.ScrolledWindow (null, null);
        scroll.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
        scroll.add (view);
        scroll.hexpand = true;
        scroll.vexpand = true;

        string title = GLib.Path.get_basename (path);
        notebook.append_page (scroll, new Label (title));
        notebook.set_tab_reorderable (scroll, true);
        notebook.show_all ();
        notebook.set_current_page (notebook.page_num (scroll));
        view.set_data<string> ("path", path);   // cesta pro product.py
        open_files.insert (path, scroll);
        return view;
    }

    private void on_open () {
        var chooser = new Gtk.FileChooserDialog (
            "Open a .cc file", this, Gtk.FileChooserAction.OPEN,
            "_Cancel", Gtk.ResponseType.CANCEL,
            "_Open", Gtk.ResponseType.ACCEPT);
        if (chooser.run () == Gtk.ResponseType.ACCEPT) {
            var file = chooser.get_file ();
            if (file != null)
                open_path (file.get_path ());
        }
        chooser.close ();
    }

    private Gtk.TextView current_view () {
        var widget = notebook.get_nth_page (notebook.get_current_page ());
        var scroll = widget as Gtk.Bin;
        return (scroll != null ? scroll.get_child () : widget) as Gtk.TextView;
    }

    private string current_text () {
        var view = current_view ();
        if (view == null)
            return "";
        return view.buffer.text;
    }

    /* ---------------------------------------------------------------- */
    /* Parse C--: parser + product nad aktualnim zdrojem                */

    private void on_parse () {
        string text = current_text ();
        if (text == "") {
            show_output ("<no source open>");
            return;
        }

        /* Parser output: cproduct pres python - parser s realnymi
           predikaty (cmm_comp.CmmCustomCompiler) a produkt
           cmm_product.Product; zvladne plne priklady (btree.cc) */
        string output = "";
        var view = current_view ();
        string? src = view != null ? view.get_data<string> ("path") : null;
        try {
            var script = GLib.Path.build_filename (project_root (),
                "lang", "vala", "view", "product.py");
            var argv = new string [] { "python3", script,
                src != null ? src : "-" };
            string stdout_buf, stderr_buf;
            GLib.Process.spawn_sync (null, argv, null,
                GLib.SpawnFlags.SEARCH_PATH, null,
                out stdout_buf, out stderr_buf, null);
            output = stdout_buf;
            if (output == "")
                output = stderr_buf;
        } catch (Error e) {
            output = e.message;
        }
        show_output (output);

        /* stromy: vala parse in-process (stuby predikatu - u slozitych
           prikladu jen degradovany strom) */
        CmmStatSect tree = null;
        try {
            var parser = new Parser ();
            parser.openString (text);
            parser.nextToken ();
            tree = parser.parse_declaration_list ();
        } catch (Error e) {
            tree = null;
        }
        if (tree != null) {
            parse_source_view = view;   // skoky z AST stromu
            tree_fill = true;
            class_store.clear ();
            ast_store.clear ();
            ast_nodes = new CmmBasic [0];
            class_nodes = new CmmBasic [0];
            TreeIter root;
            ast_store.append (out root, null);
            ast_store.set (root, 0, tree.type_name (), -1);
            ast_nodes += tree;
            ast_store.set (root, 1, ast_nodes.length - 1, -1);
            fill_ast (root, tree, 0);
            walk_for_classes (null, tree, 0);
            class_tree.expand_all ();
            ast_tree.expand_all ();
            tree_fill = false;
            fill_properties (tree);   // properties korene
        }
    }

    private void show_output (string text) {
        if (output_page < 0 || notebook.get_nth_page (output_page) == null) {
            output_view = new Gtk.TextView ();
            output_view.editable = false;
            output_view.monospace = true;
            var scroll = new Gtk.ScrolledWindow (null, null);
            scroll.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
            scroll.add (output_view);
            output_page = notebook.append_page (scroll, new Label ("Parser output"));
            notebook.show_all ();
        }
        output_view.buffer.text = text;
        notebook.set_current_page (output_page);
    }

    /* ---------------------------------------------------------------- */
    /* strom AST: rekurzni prochazka pres subitems ()                   */

    private void fill_ast (TreeIter parent, CmmBasic node, int depth) {
        if (depth > 12)
            return;   // pojistka proti zacykleni (tree_fill zde nekontrolujeme -
                      // prave se strom plni; guard je jen pro obsluhy vyberu)
        var sub = new SubItems ();
        node.subitems (sub);
        foreach (var e in sub.entries) {
            TreeIter iter;
            ast_nodes += e.node;
            ast_store.append (out iter, parent);
            ast_store.set (iter, 0, e.name + ": " + e.node.type_name (), -1);
            ast_store.set (iter, 1, ast_nodes.length - 1, -1);
            fill_ast (iter, e.node, depth + 1);
        }
    }

    /* ---------------------------------------------------------------- */
    /* properties vybraneho uzlu (generovane properties () metody)      */

    private void on_ast_selected () {
        if (tree_fill)
            return;
        Gtk.TreeModel model;
        Gtk.TreeIter iter;
        if (! ast_tree.get_selection ().get_selected (out model, out iter))
            return;
        int inx;
        model.get (iter, 1, out inx);
        if (inx < 0 || inx >= ast_nodes.length)
            return;
        var node = ast_nodes [inx];
        prop_title.label = node.type_name ();
        prop_store.clear ();
        node.properties (new PropertyFiller (prop_store));
        /* skok na radek az pri aktivaci (dvojklik/Enter) - vyberem se jen
           plni properties, jinak by rozklikavani vetvi uzivatele odsouvalo
           na zalozku se zdrojem */
    }

    private void on_class_selected () {
        if (tree_fill)
            return;
        Gtk.TreeModel model;
        Gtk.TreeIter iter;
        if (! class_tree.get_selection ().get_selected (out model, out iter))
            return;
        int inx;
        model.get (iter, 2, out inx);
        if (inx < 0 || inx >= class_nodes.length)
            return;
        fill_properties (class_nodes [inx]);   // prekresli property tabulku
    }

    private void on_class_activated (Gtk.TreePath path, Gtk.TreeViewColumn column) {
        if (tree_fill)
            return;
        Gtk.TreeIter iter;
        if (! class_store.get_iter (out iter, path))
            return;
        int line;
        class_store.get (iter, 1, out line);
        jump_to_line (parse_source_view, line);
    }

    private void on_ast_activated (Gtk.TreePath path, Gtk.TreeViewColumn column) {
        if (tree_fill)
            return;
        Gtk.TreeIter iter;
        if (! ast_store.get_iter (out iter, path))
            return;
        int inx;
        ast_store.get (iter, 1, out inx);
        if (inx < 0 || inx >= ast_nodes.length)
            return;
        jump_to_node (ast_nodes [inx]);
    }

    /* skok do zdrojoveho textu: zvyrazni radek a presune na nej kurzor */
    private void jump_to_line (Gtk.TextView view, int line) {
        if (view == null || line <= 0)
            return;
        var scroll = view.get_parent () as Gtk.Widget;
        if (scroll != null) {
            int page = notebook.page_num (scroll);
            if (page >= 0)
                notebook.set_current_page (page);
        }

        /* zvyrazneni: text tag s pozadim pres celou vysku radku
           (tag je soucasti bufferu, vytvori se jednou na soubor) */
        var tag = view.buffer.get_tag_table ().lookup ("jump");
        if (tag == null)
            tag = view.buffer.create_tag ("jump",
                "background", "#fff3b0", "background-full-height", true);
        Gtk.TextIter all0, all1;
        view.buffer.get_bounds (out all0, out all1);
        view.buffer.remove_tag (tag, all0, all1);   // stare zvyrazneni pryc

        Gtk.TextIter start, end;
        view.buffer.get_iter_at_line (out start, line - 1);
        end = start;
        end.forward_to_line_end ();
        view.buffer.apply_tag (tag, start, end);
        view.buffer.place_cursor (start);
        view.scroll_to_iter (start, 0.0, true, 0.0, 0.1);
    }

    /* dvojklik v AST stromu: skok na radek uzlu v parsovanem zdroji
       (CmmBasic.src_line je jednobazovy; src_file > 0 jsou include
       soubory - ty se oteviraji, az budou includes podporovany) */
    private void jump_to_node (CmmBasic node) {
        if (node.src_file != 0 || node.src_line <= 0)
            return;
        jump_to_line (parse_source_view, node.src_line);
    }

    private void fill_properties (CmmBasic node) {
        prop_title.label = node.type_name ();
        prop_store.clear ();
        node.properties (new PropertyFiller (prop_store));
    }

    /* ---------------------------------------------------------------- */
    /* strom trid: CmmClassDecl, jeho polozky a metody                  */

    private void walk_for_classes (TreeIter? parent, CmmBasic node, int depth) {
        if (depth > 12)
            return;
        if (node is CmmClassDecl) {
            var cls = (CmmClassDecl) node;
            string name = "?";
            if (cls.simp_name != null && cls.simp_name is CmmSimpleName)
                name = ((CmmSimpleName) cls.simp_name).id;
            TreeIter iter;
            class_store.append (out iter, parent);
            class_nodes += node;
            class_store.set (iter, 0, "class " + name, -1);
            class_store.set (iter, 1, node.src_line, -1);
            class_store.set (iter, 2, class_nodes.length - 1, -1);
            if (cls.members != null && cls.members.items != null)
                foreach (var stat in cls.members.items)
                    class_item (iter, stat, depth + 1);
            return;   // clenove prochazeni vyse
        }
        var sub = new SubItems ();
        node.subitems (sub);
        foreach (var e in sub.entries)
            walk_for_classes (parent, e.node, depth + 1);
    }

    private void class_item (TreeIter parent, CmmStat stat, int depth) {
        if (stat is CmmClassDecl) {
            walk_for_classes (parent, stat, depth);   // vnorena trida
            return;
        }
        if (stat is CmmSimpleDecl) {
            var decl = (CmmSimpleDecl) stat;
            if (decl.items == null)
                return;
            foreach (var item in decl.items) {
                if (item.declarator == null)
                    continue;
                string name = declarator_name (item.declarator);
                if (name == "")
                    continue;
                TreeIter iter;
                class_store.append (out iter, parent);
                class_nodes += stat;
                class_store.set (iter, 0,
                    name + (decl.body != null ? " ()" : ""), -1);
                class_store.set (iter, 1, stat.src_line, -1);
                class_store.set (iter, 2, class_nodes.length - 1, -1);
            }
        }
    }

    /* jmeno deklaratoru: BasicDeclarator ho ma primo, dalsi varianty
       (pointer, pole, funkce, nested) pres inner_declarator */
    private string declarator_name (CmmDeclarator d) {
        if (d is CmmBasicDeclarator) {
            var q = ((CmmBasicDeclarator) d).qual_name;
            if (q != null && q is CmmSimpleName)
                return ((CmmSimpleName) q).id;
            return "";
        }
        var sub = new SubItems ();
        d.subitems (sub);
        foreach (var e in sub.entries)
            if (e.node is CmmDeclarator) {
                var s = declarator_name ((CmmDeclarator) e.node);
                if (s != "")
                    return s;
            }
        return "";
    }

    public static int main (string[] args) {
        Gtk.init (ref args);
        var win = new ValaView ();
        var parse = false;
        var no_default = false;
        var opened = false;
        for (int i = 1; i < args.length; i++) {
            if (args [i] == "--parse")
                parse = true;
            else if (args [i] == "--no-default")
                no_default = true;
            else {
                win.open_path (args [i]);
                opened = true;
            }
        }
        win.show_all ();
        if (! opened && ! no_default)
            win.open_path ("tests/parsers/cmm_demo.cc");   // vychozi demo (bez chyb)
        if (parse)
            win.on_parse ();   // otevre Parser output a stromy hned
        Gtk.main ();
        return 0;
    }
}

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
