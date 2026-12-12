# qt2-view — C++ Qt 2.2.2 IDE nad generovaným parserem

Obdoba [`qt1-view`](../qt1-view/), [`gtk-view`](../gtk-view/) a
[`fltk-view`](../fltk-view/), ale v Qt 2.2.2 (Qt 2.2.2 není v systému —
strom se bere z `/big/build-qt/_library/qt-2.2.2`, `make QDIR=...` ho přepne).

## Co je zapojené

- `translate-cmm.sh` — vygeneruje `cmm_parser.{h,cpp}` a
  `cmm_product.{h,cpp}` z `cmm-example/cmm.g` (stejné nastavení jako
  `tests/test_parser_in.py --lang cpp`).
- Runtime se nelinkuje odsud: makefile bere `lang/cpp/utils`; `parser_lexer.h`
  odtud definuje `TreeIfc`/`PropertyIfc` a `ParserLexer`.
- `File > Open ...` — soubor do nové záložky (`QTabWidget`, `QMultiLineEdit`).
- `File > Parse C--` — text aktuální záložky (`openString`) projde generovaným
  parserem; chyby přes `error_jump` (`inf.h`), ne výjimky.
- Vlevo dva stromy pod sebou: **Classes** (třídy, členové, metody) a **AST**
  (`subitems ()`); vlastnosti vybraného uzlu vpravo
  (`properties ()`, `QTable`), klik na uzel (`selectionChanged`) skočí na
  řádek (`Edit::select`); `QTextView` vespod je `Parser output`
  (`Qt::PlainText`).
- Produkt s reálnými predikáty přes `lang/vala/view/product.py`; když zdroj
  není z disku, použije se generovaný `Product` (`TextOutput::toString`).

## Build

```sh
cd lang/cpp/qt2-view
make                 # binárka do lang/_build/cpp-qt2-view
make run

sh run-example.sh              # tests/parsers/cmm_demo.cc, hned parsuje
sh run-example.sh tests/examples/dama.cc
sh run-example.sh --batch      # bez GUI: počet uzlů + produkt na stdout
```

Skript odstraní `#include`/`#define` řádky do /tmp kopie (holý parser je
neumí).

`view.h` má `Q_OBJECT`, makefile spouští `moc` z Qt 2.2.2. Qt 2.2.2 `moc`
hlavičky neprochází include cestami, třída se parsuje přímo.

## Ověření bez klikání

```sh
./lang/_build/cpp-qt2-view/qt2-view.bin --batch tests/parsers/cmm_min.cc
# PARSE: ok nodes=76
# ... text produktu ...
```

`--batch` = otevři soubor, naparsuj, vypiš počet uzlů a produkt (nebo chybu)
na stdout a skonči s 0/1. `--parse SOUBOR` totéž, ale okno zůstane otevřené.

Omezení: holý generovaný parser má semantické predikáty jen jako stuby
(`is_expression`, …), takže plné programy se příkazy (např.
`tests/parsers/cmm_quicksort.cc`) skončí chybou — stejně jako u ostatních
views; `Parser output` přes `cmm_comp` je zvládá.

Poznámky k Qt2: `QMultiLineEdit` nemá `selectedText ()` (měl ho `QTextView`),
takže hledání označeného textu je pod `#if QT_VERSION >= 0x030000`;
`QPopupMenu` se vytváří bez rodiče.
