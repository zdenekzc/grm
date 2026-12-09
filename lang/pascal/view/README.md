# view — Pascal parser z `pas.g` ve Free Pascalu (a IDE v Lazarusu)

Obdoba `lang/vala/view`, `lang/cpp/fltk-view`, … pro Pascal: parser a produkt
vygenerované z `../../pas.g` generátory grm s volbou `--pascal`, lexer
v `lexerunit.pas`. Cíl: IDE v Lazarusu (`PasView.lpi`, `mainwindow.pas`) se
sémantikou převzatou ze starého převodníku `/abc/sim-conv/pro`
(`declevl`, `statevl`, `exprevl`, `typeevl`, `std` - jejich strom má stejná jména
tříd a položek jako `pas.g`).

```sh
make view     # IDE PasView (lazbuild): ../../_build/pascal-view/PasView [soubor.pas]
make          # translate.sh (pas_parser.pas, pas_product.pas) + pastest (fpc)
make test     # pastest na ../p2c/examples/*.pas, vypis produktu
../../_build/pascal-view/pastest soubor.pas ...     # parse: "OK soubor" nebo chyba
../../_build/pascal-view/pastest -p soubor.pas      # parse a vypis zdroje produktem
../../_build/pascal-view/pastest -s soubor.pas      # parse a semantika: pocty, nenalezena jmena, typy, nesoulady prirazeni
../../_build/pascal-view/pastest -u soubor.pas      # jako -s a navic vyrazy neznameho typu
make test-conv               # zdroje stareho prevodniku: parse, produkt, znovu parse, semantika
```

## Soubory

| soubor | |
| --- | --- |
| `lexerunit.pas` | `Lexer` (komentare `{ }`, `(* *)`, `//`, retezce `'...'` s `''`, `#13`, `$FF`, `1..5`; identifikatory malymi pismeny jako `code/lexer.py`), `mark` / `rewind`, `Output` pro produkty |
| `translate.sh` | `grm/cparser.py --pascal`, `grm/cproduct.py --pascal` (vystup se negeneruje do gitu) |
| `pastest.pas` | test z prikazove radky |
| `passem.pas` | semantika (nahrazuje byvale `lang/pascal/sem` v Pythonu): `TSymbol`, `TScope`, `TSemantics` - pruchody po parsovani jako ve starem prevodniku: deklarace (konstanty, typy, vyctove konstanty, zaznamy a tridy s vlastnim rozsahem, rodic tridy, dopredne tridy, promenne, procedury s parametry, `result`, `self`, implementace `TFoo.Bar`, forward a interface + implementace), navazani jmen (`TIdentExpr`, `TDirectiveExpr`, jmena typu), jednotky z `uses` (`<adresar>/<jmeno>.pas`, deklarace interface), standardni identifikatory (`std.pas`, `TObject` s `Create`, `Free` ...). Typy (`typeevl`, `exprevl`): `TSemType` se znackami jako v prevodniku (`IntegerTyp`, `StringTyp`, `RecordTyp`, `ClassTyp` ...), typ kazdeho vyrazu (literaly, operatory, indexy, volani funkci, pretypovani a standardni funkce, `^`, pole `a.b` zaznamu, trid a jednotek, konstruktor vraci tridu, na ktere je volan), `with` otevre rozsahy zaznamu a trid, kontrola prirazeni podle `AssignmentCompatible` z `exprevl` (ordinalni typy, `char`/`widechar`, retezce a `PChar`, netypovy `Pointer` a `@x`, mnoziny vcetne `[]`, tridy a jimi implementovana rozhrani, `class of`, proceduralni typy - vysledek a parametry, `variant`, `text`). Operandy operatoru podle `BinaryEval` a `UnaryEval` z `exprevl` (aritmetika, `div`/`mod`/`shl`/`shr`, `and`/`or`/`xor` nad `boolean` nebo celymi cisly, spojovani retezcu, ukazatelova aritmetika, mnozinove operace, porovnani - zaznamy nelze porovnavat, tridy jen pribuzne, mnoziny jen `=`, `<>`, `<=`, `>=` - `in`, `is`, `as`, `not`, unarni `+` a `-`). Volani podle `SubroutineCall`, `InvokeCall` a `CompatiblePar` z `exprevl`: pretizene procedury a metody (retez symbolu stejneho jmena, implementace a `forward` / interface deklarace se pároji podle parametru), vyber prvni verze, ktere argumenty odpovidaji (i jejiho typu vysledku), kontrola poctu argumentu, vychozich hodnot, hodnotovych a `const` parametru (prirazeni), `var` / `out` parametru (stejny typ, odvozena trida, libovolny ukazatel pro `Pointer`, netypove parametry), proceduralnich promennych, pretypovani s jednim argumentem, volani bez zavorek (`Foo;`). Prikazy podle `statevl`: podminky `if`, `while`, `until` typu `boolean`, selektor `case` ordinalni (nebo retezec) a navesti prirazitelna k selektoru, ridici promenna `for` ordinalni a meze prirazitelne k ni, `with` jen nad zaznamem, tridou a rozhranim, `raise` a `on` s tridou, leva strana prirazeni neni konstanta, typ ani procedura, volaci prikaz je volani. Deklarace podle `declevl` a `typeevl`: opakovana deklarace jmena v rozsahu (krome pretizenych procedur), dvakrat dopredna a nedokoncena trida (`TX = class;`, ne `TX = class (TBase);`), implementace metody neexistujici tridy nebo metody, hlavicka implementace odlisna od deklarace, funkce bez typu vysledku, nevyresene `forward` procedury a metody bez implementace (krome `abstract`, `external` a metod rozhrani), jmeno typu, ktere neni typ, rodic, ktery neni trida, a predek v seznamu rozhrani, ktery neni rozhrani, vlastnosti (bez typu jen z predka, `read` / `write` jen pole nebo metoda - jmena se hledaji v rozsahu tridy, `default` jen s parametry a jen jednou). Standardni procedury a funkce podle `exprevl` (`OrdEval`, `PredSuccEval`, `LowHighEval`, `LengthEval`, `CopyEval`, `IncDecEval`, `IncludeExcludeEval`, `NewDisposeEval`, `SetLengthEval`, `ValEval`, `StrEval`, `FileProc`): pocet a druh argumentu `ord`, `pred`, `succ`, `chr`, `odd`, `abs`, `sqr`, `low`, `high`, `length`, `copy`, `inc`, `dec`, `include`, `exclude`, `new`, `dispose`, `setlength`, `val`, `str`, `read`, `readln`, `write`, `writeln` (textovy a typovy soubor, `:` sirka a desetinna mista); tam, kde je Free Pascal volnejsi nez prevodnik, je volnejsi i kontrola (`SetLength` s vice rozmery, `New (PType)`, `Copy` s jednim az tremi argumenty). Testy `tests/sem.pas`, `tests/compat.pas`, `tests/oper.pas`, `tests/calls.pas`, `tests/stat.pas`, `tests/decl.pas`, `tests/std.pas` (`make test`); `make test-conv` na zdrojich prevodniku nehlasi zadny nesoulad. Zdroje prevodniku (22 000 radku): nenalezena jen jmena z SysUtils, zadny nesoulad. |
| `PasView.lpi`, `PasView.lpr`, `mainwindow.pas`, `mainwindow.lfm` | IDE: editory (SynEdit) v zalozkach, Compile > Parse (F9) - strom AST vlevo (vygenerovane `subitems`) a pod nim symboly modulu, vlastnosti vybraneho uzlu vpravo (`properties`, typ vyrazu, symbol, jeho typ a misto deklarace), kurzor na misto uzlu; chyba, nenalezena jmena a nesoulady typu do okna dole. Drive PascalScript (Run), ten je pryc. |

Pascalovy vystup generatoru (2026-12-04) se drive neprekladal: `end` / `;` pred `else`
(`code_output.py` `pascal_fixup`), `exit (value)` misto `result :=` v predikatech,
zavorky kolem porovnani (`and`, `or` vazou silneji), `copy` a `length`, `ord (token)`,
`nil` pro prazdne pole, parametr `item` u pravidel `modify` (ne `result`),
`translate; override;`, `uses LexerUnit` v produktu. Pro stromy navic jako u Valy
`TreeIfc`, `PropertyIfc` a u kazde tridy `properties`, `subitems`, `type_name`
(`auxMethodsPascal`; vycty pres `GetEnumName`).

## Gramatika pas.g (doplneno 2026-12-04)

Aby prosly zdroje stareho prevodniku (`/abc/sim-conv/pro`, `list`, `cpp` - 26 souboru,
asi 24 000 radku; parse, vypis produktem a znovu parse):
volani `f ()`, `;` pred `else` / `end` v `case` a `on`, `^M` (`TCtrlCharExpr`), `TX = class;`
(trida bez tela, `with_body`), `with e as T do` (`with_item` je vyraz), `class of T` v deklaraci typu (predikat pred `class_type`), vlastnost nasledovana dalsi deklaraci (`; default` jen s predikatem), konstanta zaznamu
`(a: 1; b: 2)` (`struct_sect`, `struct_item` mel typ `TStructSect`), prazdna mnozina `[]`,
`inherited;` bez jmena, direktivy `read`, `write`, `default` jako jmena ve vyrazech
(`write (x)` - `TDirectiveExpr`, klicova slova jsou jen kvuli `property`).
Lexer: `{$IFDEF}`, `{$IFNDEF}`, `{$ELSE}`, `{$ENDIF}`, `{$DEFINE}`, `{$UNDEF}` (`FPC` predefinovano).

Produkt (`cproduct.py --pascal`): smycka `( ';' ( <add> x )? )*` (podminka `inx < cnt`);
vyber podle znacky i podle tridy (`TStructExpr` bez znacky ma vychozi hodnotu `fce` =
`IdentExp` - `(x as T).y` padalo; v ostatnich jazycich tato chyba zustava).
