# lang — lexery a malá IDE pro jazykové backendy grm

Soubory v tomto adresáři nejsou součástí buildu boefu. Slouží jako
**běhové lexery** a **ukázky malých IDE** pro parsery, které generuje
`grm/` do jiných jazyků než C++. Zdroj je `/abc/gibbon` (a dva soubory
z `/abc/grm/lang`, viz tabulka); nic se needituje, jen se odsud kopíruje
do projektu, který daný jazyk používá.

## Co generovaný parser od lexeru čeká

Parser z `cparser.py` (C-like backendy) volá:

```
nextToken ()                       // načti další token
token                              // symbol gramatiky (enum)
tokenKind                          // druh tokenu: nameToken, numberToken,
                                   // realToken, charToken, stringToken,
                                   // separatorToken, eofToken
tokenTxt                           // původní text tokenu (s uvozovkami)
processSeparator ()                // po separatoru (víceznakové operátory)
readIdent (), readNumber (), readReal (),
readQuotedCharAsString (), readQuotedString ()
mark () / rewind (pos)             // predikáty (test_*)
testSymbols (table)                // rozhodovací množiny
getTokenFileInx/Line/Col (), error (), stop ()
```

Pascal generuje `cparser.py --pascal` / `cproduct.py --pascal`, runtime
(lexér a `Output`) je `pascal/view/lexerunit.pas`; dřívější `pparser.py`
/ `pproduct.py` byly odstraněny. Pozor: `pascal/textio.pas` je
datové I/O (`TToken`/`GetToken`/`IdentTxt`), ne zdrojový lexér; originál
lexéru (gibbon `lex0.pas`) zůstává v `/abc/gibbon/other/pascal/pas/`,
kopie z `lang/pascal/` byla odstraněna.

## Build výstupy

Binárky, objektové soubory, `.class`, Cargo targety a dočasné výstupy mají
společný domov v **`lang/_build/<projekt>/`**. Generované parsery a produkty
zůstávají mezi zdroji jednotlivých backendů, aby byly snadno vidět.
Vlastní `make clean` v adresáři projektu i kořenový `make clean` (vygenerovaný
skriptem `grm-makefiles.py`) odstraní tyto výstupy.

## Inventář

| cesta | zdroj | co to je | stav |
|---|---|---|---|
| `cpp/fltk-view/` | gibbon `other/kit/fltk-view/` | jedno-souborové mini IDE (editor, strom, menu) nad FLTK | build: `make` (fltk-devel 1.3.11; `pkg-config fltk` nic nenajde, správný test je `fltk-config`) |
| `cpp/utils/` | **cstencils `utils/`** (shodné s `/abc/boef/utils` a `/abc/cecko/gram`) + `parser_lexer.h`, `ioexception.h` | současné C++ API: `TextInput`/`RewindInput`, `EnvInput : TextInput`, `EnvOutput`, `TextOutput`; `tokenKind`/`tokenTxt`/`tokenVal`/`tokenSym`, `nextToken`, `translate`, `mark`/`rewind`, `readIdent`, `readQuoted*`, `toString`, `send`, `putChar`, `putString`, `style_*`; `parser_lexer.h` je adaptér pro generovaný parser (queued `nextToken`, `readIdent` z `tokenKind`, volitelný stub `CmmBasic` přes `-DPARSER_BASIC_STUB`) | **přímo použitelné** pro `cparser --cpp` (`--lexer parser_lexer.h --lexer-class ParserLexer --mark-type "InputItem *"`); `tests/test_parser_in_cpp.py`; `textio.cc` má opravy pro replay (`pick` volá `translate`, `rewind` použije `pick`, `retrieve` je protected), `cparser.py` vypisuje přesné texty víceznakových separatorů kvůli replayi |
| `csharp/lexer.cs` | gibbon `other/learn/pw-builder/Builder/Lexer.cs` | kompletní C# lexer (ident, čísla, reálná čísla, znaky, řetězce, komentáře), starší API `token`/`tokenText`/`readIdentifier` | nutná adaptace na `tokenTxt`/`tokenKind`/`readIdent`/`processSeparator` |
| `csharp/textio.cs` | **`/abc/grm/lang/csharp/`** (nový port `textio.vala`) | současné API pro `cparser.py --csharp`: `tokenKind`/`tokenTxt`, `nextToken`, `translate`, `mark`/`rewind`, `readIdent`, `readQuotedString`, `readQuotedCharAsString`, `Output` | **přímo použitelné**; `tests/test_parser_in_csharp.py` |
| `csharp/view/` | gibbon `other/mix/csharp-view/`, přepracováno | WinForms mini IDE **SharpView** nad parserem z `cmm.g`: záložky zdrojů, stromy Classes/AST a Properties přes reflexi veřejných polí AST, skoky na řádek, Parser output přes `product.py` (reálné predikáty) | `cd lang/csharp/view && make`; `make run` nebo `sh run-example.sh --parse`; vyžaduje `mcs`/`mono` a X; `xbuild SharpView.csproj` také projde |
| `java/lexer.java` | gibbon `other/learn/java-gitlab/.../Lexer.java` | minimální Java lexer (ident, číslo, separator) | jen demonstrace, neplnohodnotný lexer pro C-- |
| `java/textio.java` | **`/abc/grm/lang/java/`** (nový port `textio.vala`/`textio.cs`) | současné API pro `cparser.py --java`: `Lexer` + `Output` v package `parserin`, `tokenKind`/`tokenTxt`, `nextToken`, `translate`, `mark`/`rewind`, `readIdent`, `readQuoted*` | **přímo použitelné**; `tests/test_parser_in_java.py` |
| `java/java-parser/` | **`/abc/java-parser/`** | ručně psaný parser **jazyka Java** (`package cacao.src`; `ClassDef`, `PackageDef`, `Decl`, `Expr`, `Stat`), kompletnější scanner v `Lex.java` (`sy`/`val`/`nextSymbol`) | kostra pro Javu (ne C--): `readChar ()` je prázdné, `buf` se nevytváří, `error ()` je no-op; reference pro scanner, runtime je `java/textio.java` |
| `java/view/` | gibbon `other/mix/java-view/`, přepracováno | Swing mini IDE **JavaView** nad parserem z `cmm.g`: záložky zdrojů, stromy Classes/AST a Properties přes reflexi veřejných polí AST, skoky na řádek, Parser output přes `product.py` (reálné predikáty) | `cd lang/java/view && make`; `make run` nebo `sh run-example.sh --parse`; projde i `ant`; vyžaduje JDK a X |
| `js/textio.js` | **`/abc/grm/lang/js/`** (nový port `textio.vala`) | současné API pro `cparser.py --js`: `Lexer` + `Output`, `tokenKind`/`tokenTxt`, `nextToken`, `translate`, `mark`/`rewind`, `readIdent`, `readQuoted*` | **přímo použitelné**; `tests/test_parser_in_js.py` |
| `js/view/` | gibbon `other/mix/js/jsview.html,jsview.py`, přepsáno | prohlížečové mini IDE (EasyUI + ACE editor + stromy Classes/AST + Properties) nad generovaným JS parserem; Parser output přes `product.py` (reálné predikáty) | `cd lang/js/view && make run`, otevřít `http://localhost:1234/jsview.html`; EasyUI/ACE z CDN |
| `pascal/textio.pas` | gibbon `other/mix/pas-parser/` | datové I/O (`TToken`, `GetToken`, `IdentTxt`/`NumberTxt`/`StringTxt`), **ne** zdrojový lexér: nemá `NextToken`/`Mark`/`Rewind` | zdrojový lexér pro generované parsery je `pascal/view/lexerunit.pas`; originál `lex0.pas` je v gibbonu `other/pascal/pas/` |
| `pascal/binio.pas` | **`/abc/grm/lang/pascal/`** (ne gibbon) | binární I/O, na kterém `textio.pas` stojí | gibbon verze nešla přeložit (`adr^` nad `Pointer`, `PChar` u ShortString); tato FPC verze projde |
| `pascal/p2c/` | **gibbon `view/pas/p2c.py` + `pas2c.g`**, adaptováno | převodník Pascal → C: parser generovaný z `lang/pas.g` (toparser), produkt `P2C` nad `code/output.py`; `make run` převede `examples/idedemo.pas` | funkční; `make dialect` zkombinuje i pas2c.g (C-like dialekt, experimentální — `{}` těla kolidují s Pascal komentáři v lexeru); detaily v `pascal/README.md` |
| `pascal/oberon/` | **gibbon `view/pas/`**: `oberon.g`, `o2c.py`, `oberon_comp.py` | Oberon → C (o2c) a sémantika (Compiler s IDE stuby); `make run` / `make comp` nad `examples/hello.mod` | funkční; dialekt oberon.g: `;`-oddělované příkazy, `RETURN` jako klauzule procedury; adaptace popsány v `oberon/README.md` |
| `pascal/ev3/` | **gibbon `view/ev3/`**: `ev3pas.g`, `ev3pas_comp.py` (Compiler + Instructions), `ev3p2c.py`, bytecodes knihovny | Pascal pro Lego EV3: `make run` přeloží `examples/example.pas` na instruction listing, `example.rbf` (hlavička LEGO, 118 B) a `_p2c.cpp` | funkční; editorové `sections` nahrazeny fallbackem; upload na brick není integrovaný (zůstalo v gibbonu) |
| `pascal/view/` | gibbon `other/mix/pascal-view/`, prepracovano 2026-12-04 | Lazarus mini IDE **PasView** nad parserem z `lang/pas.g` (`cparser.py --pascal`): strom AST, vlastnosti, symboly; sémantika `passem.pas` (tabulky symbolů, navázání jmen, jednotky z `uses`) - nahrazuje bývalé `pascal/sem` (Python `pas_comp.py`); sémantika podle starého převodníku `/abc/gibbon/other/conv/pro` | `make test` (pastest), `make view`; `lexerunit.pas` je skutečný lexer pro Pascal; detaily v `pascal/view/README.md` |
| `rust/textio.rs` | **`/abc/grm/lang/rust/`** (nový port `textio.vala`) | současné API pro `cparser.py --rust`: `Lexer` + `Output`, `tokenKind`/`tokenTxt`, `nextToken`, `translate`, `mark`/`rewind`, `readIdent`, `readQuoted*` | **přímo použitelné**; `tests/test_parser_in_rust.py`; `lang/rust/view` je nad ním postavené terminálové IDE (gibbon kostra `lexer.rs`/`example*.rs` byla odstraněna) |
| `vala/lexer.vala` | gibbon `other/mix/vala-view/` | Vala lexer, starší API (`tokenKind` jako int, `tokenText`, `readIdentifier`) | nutná adaptace na `tokenTxt`/`TokenKind`/`translate` |
| `vala/textio.vala` | **`/abc/grm/lang/vala/`** (ne gibbon) | současný Vala lexer: `TokenKind`, `tokenTxt`, `translate`, `mark`/`rewind` | **přímo použitelné** s `cparser.py --vala` |
| `vala/view/` | gibbon `other/mix/vala-view/`, upraveno | GTK3 mini IDE; původní `Gtk.SourceView` nahrazen `Gtk.TextView` (gtksourceview3 tady není), přidána akce **Parse Pascal** | `make` vygeneruje `pas_parser.vala`/`pas_product.vala` z `lang/pas.g` a přeloží; `make run` spustí GUI |
| `pas.g` | gibbon `view/pas/pas.g` | ukázková gramatika Pascal (menší než `/abc/grm/tests/grammar/pas.g`) | pro rychlé vyzkoušení všech backendů |

`python/` se nekopíruje — kompletní PyQt5 view už je přímo v `/abc/grm/view/`.

## Současné (kompatibilní) runtimes

| jazyk | runtime | poznámka |
|---|---|---|
| C++ | `lang/cpp/utils/textio.h` + `envio.h` (`TextInput`/`EnvInput`) + `parser_lexer.h` | aktuální API (shodné s `/abc/boef/utils` a `/abc/cecko/gram`, až na opravy replaye v `textio.cc`); adaptér pro generovaný parser; `tests/test_parser_in_cpp.py`; `lang/cpp/fltk-view` je nad ním postavené FLTK mini IDE |
| Python | `code/lexer.py` | aktuální API; `tests/test_parser_in_python.py` |
| Vala | `lang/vala/textio.vala` | z `/abc/grm/lang/vala`, aktuální API; `lang/vala/view` je nad ním postavené mini IDE s akcí Parse Pascal |
| C# | `lang/csharp/textio.cs` | nový port `textio.vala` do C#, aktuální API; `tests/test_parser_in_csharp.py` (mcs/mono) |
| Java | `lang/java/textio.java` | nový port `textio.vala` do Javy (package `parserin`), aktuální API; `tests/test_parser_in_java.py` (javac/java) |
| Rust | `lang/rust/textio.rs` | nový port `textio.vala` do Rustu, aktuální API; `tests/test_parser_in_rust.py` (rustc); `lang/rust/view` je nad ním postavené terminálové IDE |
| JS | `lang/js/textio.js` | nový port `textio.vala` do JavaScriptu, aktuální API; `tests/test_parser_in_js.py` (node); `lang/js/view` je nad ním postavené EasyUI IDE v prohlížeči |
| Pascal | `lang/pascal/view/lexerunit.pas` | nový lexer pro `cparser.py --pascal` (2026-12-04): `Lexer` + `Output`, `tokenKind`/`tokenTxt`, `nextToken`, `translate`, `mark`/`rewind`, `readIdent`, `readQuoted*`, `{$IFDEF}`; `lang/pascal/view` (pastest, PasView) |

Původní gibbon lexery pro JS a Rust (`token`/`tokenText`,
`readIdentifier`) byly nahrazené novými porty `textio.vala`
(`lang/js/textio.js`, `lang/rust/textio.rs`). `java/java-parser/`
(z `/abc/java-parser`) je kostra parseru jazyka Java; jako reference
scanneru zůstává, runtime pro C-- je `java/textio.java`. Projekty
`java/view` a `csharp/view` jsou použitelné jako malá IDE samy o sobě.
C# i Java varianta mají generovaný parser z `cmm.g` zapojený v
**Parse C--** a používají `lang/vala/view/product.py` pro plný výstup.

## Vala: parser + view

Ověřeno, že generovaný Vala parser z `lang/pas.g` funguje s `vala/textio.vala`:

```sh
cd lang/vala/view
make                     # vygeneruje parser/product a přeloží view
timeout 3 ../../_build/vala-view/vala-view.bin  # rc=124 => GUI běží (Gtk.main)
```

`Parse Pascal` v menu vezme text z editoru, zavolá `Parser.openString /
nextToken / parse_module_decl` a výsledek produktu vypíše na kartu
`Parser output`. Pro `program Demo; begin end.` je výstup
`programDemo;beginend.` (stejný jako `pas_program.expected`).

## C#: parser + view

```sh
cd lang/csharp/view
make
./run-example.sh --parse
```

Vygenerovaný C# parser s runtime `csharp/textio.cs` ověřuje také
`python3 tests/test_parser_in_csharp.py` (5/5 ukázek). Ve view naparsováný
AST se zobrazí přes reflexi, protože C# AST nemá generované introspekční
metody `subitems()` a `properties()` jako Vala/C++. Pro plný Parser output
se používá společný `lang/vala/view/product.py` s reálnými predikáty;
při jeho nedostupnosti slouží lokální C# produkt jako záloha.

## Java: parser + view

```sh
cd lang/java/view
make
./run-example.sh --parse
```

Vygenerovaný Java parser s runtime `java/textio.java` ověřuje také
`python3 tests/test_parser_in_java.py` (5/5 ukázek). Swing view používá
stejnou reflexi AST jako C# varianta a společný `product.py` pro Parser
output. Souběžně funguje `ant compile` a `ant run`.

## Ověření při kopírování (2026-11-27)

```
cd lang/java/view && make                                     # rc=0 (JDK)
cd lang/java/view && ant compile                              # rc=0
cd lang/csharp/view && make                                   # rc=0 (mcs/mono)
cd lang/csharp/view && xbuild SharpView.csproj                # rc=0
valac -C lang/vala/textio.vala                                 # rc=0 (2 warningy)
cd lang/pascal && fpc -Fu. -Mdelphiunicode textio.pas          # rc=0 (27 warningů)
fpc -Fu. -Mdelphiunicode pas_parser.pas                        # pparser: nil u string pole
cd lang/cpp/fltk-view && make                                  # rc=0 (fltk-view.bin)
cd lang/vala/view && make && timeout 3 ../../_build/vala-view/vala-view.bin         # rc=0 / 124 (GUI běží)
node --check lang/js/textio.js                                  # rc=0
cd lang/js/view && make && python3 jsview.py -p 1234 &          # EasyUI IDE v prohlížeči
pkg-config --modversion gtksourceview-3.0                      # chybí
```
