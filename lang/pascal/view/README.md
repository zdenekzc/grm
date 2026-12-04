# view — Pascal parser z `pas.g` ve Free Pascalu (a IDE v Lazarusu)

Obdoba `lang/vala/view`, `lang/cpp/fltk-view`, … pro Pascal: parser a produkt
vygenerované z `../../pas.g` generátory grm s volbou `--pascal`, lexer
v `lexerunit.pas`. Cíl: IDE v Lazarusu (`PasView.lpi`, `mainwindow.pas`) se
sémantikou převzatou ze starého převodníku `/abc/gibbon/other/conv/pro`
(`declevl`, `statevl`, `exprevl`, `typeevl`, `std` - jejich strom má stejná jména
tříd a položek jako `pas.g`).

```sh
make view     # IDE PasView (lazbuild): ./PasView [soubor.pas]
make          # translate.sh (pas_parser.pas, pas_product.pas) + pastest (fpc)
make test     # pastest na ../p2c/examples/*.pas, vypis produktu
./pastest soubor.pas ...     # parse: "OK soubor" nebo chyba
./pastest -p soubor.pas      # parse a vypis zdroje produktem
```

## Soubory

| soubor | |
| --- | --- |
| `lexerunit.pas` | `Lexer` (komentare `{ }`, `(* *)`, `//`, retezce `'...'` s `''`, `#13`, `$FF`, `1..5`; identifikatory malymi pismeny jako `code/lexer.py`), `mark` / `rewind`, `Output` pro produkty |
| `translate.sh` | `grm/cparser.py --pascal`, `grm/cproduct.py --pascal` (vystup se negeneruje do gitu) |
| `pastest.pas` | test z prikazove radky |
| `PasView.lpi`, `PasView.lpr`, `mainwindow.pas`, `mainwindow.lfm` | IDE: editory (SynEdit) v zalozkach, Compile > Parse (F9) - strom AST vlevo (vygenerovane `subitems`), vlastnosti vybraneho uzlu vpravo (`properties`), kurzor na misto uzlu; chyba do okna dole a kurzor na ni. Drive PascalScript (Run), ten je pryc. |

Pascalovy vystup generatoru (2026-12-04) se drive neprekladal: `end` / `;` pred `else`
(`code_output.py` `pascal_fixup`), `exit (value)` misto `result :=` v predikatech,
zavorky kolem porovnani (`and`, `or` vazou silneji), `copy` a `length`, `ord (token)`,
`nil` pro prazdne pole, parametr `item` u pravidel `modify` (ne `result`),
`translate; override;`, `uses LexerUnit` v produktu. Pro stromy navic jako u Valy
`TreeIfc`, `PropertyIfc` a u kazde tridy `properties`, `subitems`, `type_name`
(`auxMethodsPascal`; vycty pres `GetEnumName`).

## Gramatika pas.g (doplneno 2026-12-04)

Aby prosly zdroje stareho prevodniku (`/abc/gibbon/other/conv/pro`, `list`, `cpp` - 26 souboru,
asi 24 000 radku; parse, vypis produktem a znovu parse):
volani `f ()`, `;` pred `else` / `end` v `case` a `on`, `^M` (`TCtrlCharExpr`), `TX = class;`
(trida bez tela, `with_body`), `with e as T do` (`with_item` je vyraz), konstanta zaznamu
`(a: 1; b: 2)` (`struct_sect`, `struct_item` mel typ `TStructSect`), prazdna mnozina `[]`,
`inherited;` bez jmena, direktivy `read`, `write`, `default` jako jmena ve vyrazech
(`write (x)` - `TDirectiveExpr`, klicova slova jsou jen kvuli `property`).
Lexer: `{$IFDEF}`, `{$IFNDEF}`, `{$ELSE}`, `{$ENDIF}`, `{$DEFINE}`, `{$UNDEF}` (`FPC` predefinovano).

Produkt (`cproduct.py --pascal`): smycka `( ';' ( <add> x )? )*` (podminka `inx < cnt`);
vyber podle znacky i podle tridy (`TStructExpr` bez znacky ma vychozi hodnotu `fce` =
`IdentExp` - `(x as T).y` padalo; v ostatnich jazycich tato chyba zustava).
