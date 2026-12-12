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
- AST se staví do stromu vlevo (`subitems ()`), vlastnosti vybraného
  uzlu do tabulky vpravo (`properties ()`), klik na uzel skočí na řádek
  ve zdroji.
- `Parser output` — produkt s reálnými predikáty
  (`lang/vala/view/product.py`, jako fltk-view); když zdroj není
  z disku, použije se generovaný `Product` (`TextOutput::toString`).

## Build

Potřebuje `gtk3-devel`, `gobject-introspection-devel`, `g++` a volitelně
`gtksourceview3-devel`.

```sh
cd lang/cpp/gtk-view
make                 # GTK3 + GtkSourceView 3, do lang/_build/cpp-gtk-view
make GTK=2           # varianta GTK2 + GtkSourceView 2
make GTK=1           # varianta GTK1 (gtk+ 1.2, bez GtkSourceView)
make SOURCE_VIEW=0   # bez zvýrazňování syntaxe (obyčejný GtkTextView)
make run
```

Původní ukázka měla větve GTK1/2/3/4; tato verze staví GTK1, GTK2 nebo
GTK3. GTK4 by potřeboval jiný souborový dialog (`GtkFileDialog` místo
`gtk_dialog_run`) a menu (`GtkPopoverMenuBar`), takže zatím není
v makefile; GtkSourceView pro GTK4 (verze 5) v systému není.

GTK1 používá `GtkText` (žádný `GtkTextView`), `GtkCTree` se signálem
`tree_select_row`, `GtkFileSelection` a `gtk_notebook_set_page`; GtkSourceView
pro GTK1 neexistuje, takže editor je bez zvýraznění. Paleta je v GTK1 bez
ikon (původní cesty `/abc/icons/glade1` neexistují; `-DGTK1_ICONS` je zapne).

## Ověření bez klikání

```sh
./lang/_build/cpp-gtk-view/gtk-view.bin --batch tests/parsers/cmm_min.cc
# PARSE: ok nodes=76
# ... text produktu ...
```

Stejně funguje binárka z `make GTK=1` i `make GTK=2` (vždy je v
`lang/_build/cpp-gtk-view/gtk-view.bin`; po přepnutí varianty použijte
`make -B GTK=N`).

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
