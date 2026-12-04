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

## Mezery v gramatice pas.g

Zdroje `/abc/gibbon/other/conv/pro` zatim neprojdou (stejne jako parser v Pythonu):
volani `f ()`, `else` v `case`, `^M`, `{$IFDEF}`, `TType = class;`, `with p^ do`,
typovane konstanty zaznamu, prazdna mnozina `[]`.
