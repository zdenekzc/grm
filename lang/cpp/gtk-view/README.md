# gtk-view — C++ GTK3 IDE nad generovaným parserem

Obdoba [`fltk-view`](../fltk-view/), ale v GTK3. Vzniklo z původní GTK
1/2/3/4 ukázky (paleta, toolbox, strom, editor, properties); parser je
zapojený stejně jako v ostatních views.

## Co je zapojené

- `translate-cmm.sh` — vygeneruje `cmm_parser.{h,cpp}` a
  `cmm_product.{h,cpp}` z `cmm-example/cmm.g` (`cparser.py`,
  `cproduct.py`, stejné nastavení jako `tests/test_parser_in.py --lang cpp`).
- Runtime se nelinkuje odsud: makefile bere `lang/cpp/utils`
  (`textio`, `envio`, `str`, `conv`, `inf`), `parser_lexer.h` z něj
  definuje `TreeIfc`/`PropertyIfc` a `ParserLexer`.
- `File > Open .cc` — soubor do editoru (GtkSourceView se zvýrazněním
  syntaxe „c“; bez GtkSourceView obyčejný GtkTextView).
- `File > Parse C--` — text z editoru (`openString`) projde generovaným
  parserem; chyby jdou přes `error_jump` (`inf.h`), ne výjimky.
- Vlevo jsou dva stromy v záložkách **Classes** (třídy, jejich členové
  a metody) a **AST** (`subitems ()`), vlastnosti vybraného
  uzlu do tabulky vpravo (`properties ()`), klik na uzel skočí na řádek
  ve zdroji.
- `Parser output` — produkt s reálnými predikáty
  (`lang/vala/view/product.py`, jako fltk-view); když zdroj není
  z disku, použije se generovaný `Product` (`TextOutput::toString`).

## Build

Potřebuje `gtk3-devel` (nebo `gtk2-devel`/`gtk+-devel`/`gtk4-devel`),
`gobject-introspection-devel`, `g++` a volitelně `gtksourceview3-devel`
(2 pro GTK2).

```sh
cd lang/cpp/gtk-view
make                 # GTK3 + GtkSourceView 3
make GTK=2           # varianta GTK2 + GtkSourceView 2
make GTK=1           # varianta GTK1 (gtk+ 1.2, bez GtkSourceView)
make GTK=4           # varianta GTK4 (GtkFileDialog, bez GtkSourceView 5)
make SOURCE_VIEW=0   # bez zvýrazňování syntaxe (obyčejný GtkTextView)
make run
```

Každá varianta má vlastní binárku `lang/_build/cpp-gtk-view/gtk-view-gtkN.bin`,
takže přepnutí `GTK=` nevyžaduje nový překlad.

Ukázkové spuštění (default `tests/parsers/cmm_demo.cc`, hned parsuje;
`#include` řádky se odstraní do /tmp kopie):

```sh
sh run-example.sh            # GTK3
sh run-example-gtk1.sh       # zkratky pro GTK1/2/3/4
sh run-example-gtk4.sh tests/examples/dama.cc
```

GTK4: `GtkFileDialog` (asynchronní) místo `gtk_dialog_run`, `g_application_quit`
místo `gtk_main_quit`, menu je jen v GTK1/2/3 (GTK4 okno se otevírá přes
`gtk_window_present`); GtkSourceView pro GTK4 (verze 5) v systému není.

GTK1 používá `GtkText` (žádný `GtkTextView`), `GtkCTree` se signálem
`tree_select_row`, `GtkFileSelection` a `gtk_notebook_set_page`; GtkSourceView
pro GTK1 neexistuje, takže editor je bez zvýraznění. Paleta je v GTK1 bez
ikon (původní cesty `/abc/icons/glade1` neexistují; `-DGTK1_ICONS` je zapne).

## Ověření bez klikání

```sh
./lang/_build/cpp-gtk-view/gtk-view-gtk3.bin --batch tests/parsers/cmm_min.cc
# PARSE: ok nodes=76
# ... text produktu ...

sh run-example.sh --batch     # totéž přes skript (default cmm_demo.cc)
```

Stejně fungují binárky `gtk-view-gtk1.bin` … `gtk-view-gtk4.bin`.

`--batch` = otevři soubor, naparsuj, vypiš počet uzlů, produkt (nebo
chybu) na stdout a skonči s 0/1. `--parse SOUBOR` totéž, ale okno
zůstane otevřené.

Omezení: holý generovaný parser má semantické predikáty jen jako stuby
(`is_expression`, …), takže plné programy se příkazy (např.
`tests/parsers/cmm_quicksort.cc`) skončí chybou — stejně jako
u fltk-view; `Parser output` přes `cmm_comp` je zvládá.

## Původní ukázka

`palette.cc`, `toolbox.cc` (GObject introspekce), `example.ui` a
`build-gtk-1.sh` jsou z původního GTK vzoru; pro parser view nejsou
potřeba, ale zůstaly, aby šel vzor dál používat.
