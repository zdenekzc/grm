# lang/js — stav backendu JavaScript

Stav k 2026-12-04. Cílem je stejný výstup jako u ostatních backendů:
`grm/cparser.py --js` + `grm/cproduct.py --js` vygenerují parser a
produkt, které se v prohlížeči (nebo nodem) spustí a na příkladech dají
stejný text jako Vala (referenční C-like backend).

## Co je hotové

- `textio.js` — JavaScriptový runtime (port `lang/vala/textio.vala`):
  `Lexer` s `nextToken`, `readIdent`/`readNumber`/`readReal`/
  `readQuoted*`, `mark`/`rewind`, `getTokenFileInx/Line/Col`,
  `tokenKind`/`tokenTxt`/`tokenVal` (druhy tokenů jako instance pole
  `this.nameToken`, …, protože generovaný `translate ()` je tak čte);
  `Output` s `send`, `toString`, `style_*`. `error ()` háže výjimku
  (jako v Pythonu) — view ji chytá a vypíše do info panelu.
- generátor (JS větve v `grm/cparser.py`, `grm/cproduct.py`,
  `code/code_output.py`), opravené chyby:
  - `string_length`/`vector_size` v JS dávají `.length` (property, ne
    metodu), `push_back` je `push`,
  - konstruktory odvozených tříd volají `super ()` (jinak
    `this.x = …` v odvozené třídě vyhodí ReferenceError),
  - `testSymbols`: `token / 8` je v JS dělení s plovoucí čárkou —
    index bytu a bitu se počítají bitovými operacemi (`>> 3`, `& 7`),
  - volání metod predikátů (`is_value_parameter`, `mark`) mají
    explicitní `this.`, stejně odkazy na `token`/`tokenTxt` v
    syntaktických predikátech (`test_N`),
  - enum pole mají v konstruktorech výchozí hodnotu `0` (JS enumy jsou
    globální celá čísla, ne volatelné),
  - `<artificial>` pravidlo v produktu nepřetypovává (C-style cast
    `(Typ *) param` v JS není).
- `cmm.g`: vygenerovaný parser i produkt projdou `node --check` a dávají
  stejný výstup jako vala balíček na `cmm_demo.cc` i `cmm_min.cc`.
- `pas.g`: parser i produkt se spustí a dávají stejný text jako
  `tests/parsers/*.expected` (`pas_decl`, `pas_program`, `pas_vars`);
  bázová třída `CmmBasic` se doplňuje stubem (pas.g ji nedeklaruje).
- `tests/test_parser_in_js.py` — js balíček v `_output/parser_in_js/`
  (parser + produkt + `textio.js` + node runner `<name>_main.js` +
  `data/` + `run.sh`); pro `pas.g` i `cmm.g` dává 5/5 (u cmm se
  vynechává `cmm_quicksort` — potřebuje reálné predikáty, stejně jako
  u python/csharp/java/cpp/rust; `error ()` v JS hází výjimku).
- `view/` — **js-view**, EasyUI IDE v prohlížeči (obdoba
  `lang/vala/view` a `lang/rust/view`): panely Classes / AST (easyui
  tabs + tree), editor ACE se zvýrazněním C--, Properties
  (easyui-propertygrid), Parser output přes `POST /parse` →
  `product.py` (cmm_comp se skutečnými predikáty), info log. Parse
  běží in-process vygenerovaným JS parserem; introspekce stromů je
  dynamická (`constructor.name`, vlastní pole objektů — žádný
  generovaný introspekční soubor není potřeba). Build: `cd lang/js/view
  && make run`; ovládání a detaily jsou v `view/README.md`.

## Co zbývá

- `cmm_quicksort.cc` zůstává jen pro Valu (degradovaný parse); holý
  JS parser na příkazy nemá reálné sémantické predikáty a `error ()`
  v JS (jako v Pythonu) hází výjimku.
- EasyUI a ACE se berou z CDN — offline prostředí by vyžadovalo
  lokální kopii knihoven.

## Reprodukce

Nejjednodušší je balíček z testů (potřebuje `node` v `PATH`):

```sh
python3 tests/test_parser_in_js.py
sh _output/parser_in_js/run.sh
```

Ručně pro `cmm.g`:

```sh
python3 grm/cparser.py cmm-example/cmm.g --js --class Parser --code /tmp/cmm_parser.js
python3 grm/cproduct.py cmm-example/cmm.g --js --parser cmm_parser --code /tmp/cmm_product.js
node --check /tmp/cmm_parser.js
```

EasyUI IDE v prohlížeči:

```sh
cd lang/js/view
make run          # python3 jsview.py -p 1234
# otevřít http://localhost:1234/jsview.html, F5 / Ctrl-Enter = parse
```
