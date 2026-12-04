# p2c — jednoduchý převodník Pascal -> C

Převzat z gibbonu (`/abc/gibbon/view/pas/p2c.py` + `pas2c.g`), adaptován
na grm generátory. Parser čte Pascal (kombinovaná gramatika
`../../pas.g` + `pas2c.g` — combine režim přepíše shodná pravidla na
C-like dialekt p2c: `namespace`/unit s `{}`, `int main`, `null_ptr`,
`!`, `&`, …), produkt `P2C` (subclass `Output` z `code/output.py`)
vygeneruje C text.

## Použití

```sh
cd lang/pascal/p2c
make          # vygeneruje pas_parser.py
make run      # examples/idedemo.pas -> C na stdout
python3 run_p2c.py examples/testio.pas
python3 p2c.py examples/idedemo.pas   # totéž, p2c.py má i vlastní main
```

## Režimy parseru

- **výchozí** (`make`): parser z `../../pas.g` — čte běžný Pascal
  (unit/program/library) a v tomto režimu p2c převádí reálné zdroje
  (examples/, tests/parsers/*.pas). Takto běžel i v gibbonu — pas2c.g
  totiž neumí standardní jednotky parsrovat.
- **`make dialect`** (`gen_parser.py --combine`): navíc pas2c.g
  combine režimem přepíše shodná pravidla na C-like dialekt (unit jako
  `namespace` se `{}` tělem, `int main`, `null_ptr`, `!`, `&`). Pozor:
  `{}` těla kolidují s Pascal komentáři `{ ... }` v code/lexer.py, takže
  dialekt je jen experimentální; v naší kopii pas2c.g navíc nepřepisuje
  const_sect/type_sect/var_sect (hvězdičková těla by rozbila dispatch
  podmínky v select intf_decl/decl — toparser pak generuje rozbitý
  if/elif řetězec).

## Soubory

| soubor | původ | poznámka |
| --- | --- | --- |
| `pas2c.g` | gibbon `view/pas/pas2c.g` | adaptováno na grm formát: `<newline>` → `<new_line>`, překlep `<new_line}` → `<new_line>`, doplněné `;` za tělem `var_sect` a za závorkou skupiny v `proc_decl` |
| `p2c.py` | gibbon `view/pas/p2c.py` | enumové konstanty jsou v generovaném parseru globální (`from pas_parser import *`), ne atributy instancí — `param.ConstructorStyle` → `ConstructorStyle` (43×); `main` přes `argv` s výstupem `openString`/`closeString` |
| `gen_parser.py` | nový | vygeneruje `pas_parser.py` přes `grm/toparser.py`; bez `--combine` z `../../pas.g`, s `--combine` navíc přepisy z pas2c.g |
| `run_p2c.py` | nový | driver: `Parser.parse_module_decl ()` → `P2C.send_module_decl ()`, výstup na stdout |
| `examples/` | gibbon `view/pas/examples/` | `idedemo.pas`, `testio.pas` |

Vygenerované `pas_parser.py` a dočasné `pas2c_full.g` jsou v
`.gitignore` (`make clean` je smaže). Runtime generovaného parseru se
nekopíruje — `run_p2c.py` přidá `code/` (lexer.py, input.py,
output.py) do `sys.path`.
