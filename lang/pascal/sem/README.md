# sem — sémantika pro pas.g (symbolové tabulky)

Převzato z gibbonu (`/abc/gibbon/view/pas/pas_comp.py`) — **funguje
s naším `../../pas.g` beze změn**: `Compiler` je subclass generovaného
parseru a při parse volá (přes `<execute ...>` direktivy v gramatice)
`open_module`, `enter`, `openScope`/`closeScope`, `lookup` … — staví
symbolové tabulky (`global_scope: TModule` s `item_dict`/`item_list`,
kvalifikovaná jména přes `setupName`).

Původní gibbon implementace (`/abc/gibbon/other/pascal/comp/*.t`) je
stejná sémantika psaná v Pascalu — jen jako reference, ne přímo použitelná.

## Použití

```sh
cd lang/pascal/sem
make          # vygeneruje pas_parser.py z lang/pas.g
make run      # analyzuje ../p2c/examples/idedemo.pas
python3 run_sem.py <source.pas>
```
