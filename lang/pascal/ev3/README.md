# ev3 — Pascal pro Lego EV3 (parser, bytecode, p2c)

Převzato z gibbonu (`/abc/gibbon/view/ev3/`): gramatika `ev3pas.g`
(Pascal dialekt s EV3 builtin voláními — `OUTPUT_POWER`, `OUTPUT_START`,
`UI_WRITE`, `TIMER_WAIT`, …), kompilátor `ev3pas_comp.py` (sémantika
`Compiler` + bytecode generátor `Instructions`) a převodník do C++
`ev3p2c.py`; dále bytecodes knihovny (`bytecodes*.py`, `encode.py`,
`cmdlib.py`) — čísla opcode a instrukční sada EV3 VM
(github.com/mindboards/ev3sources).

## Použití

```sh
cd lang/pascal/ev3
make          # vygeneruje ev3pas_parser.py + ev3pas_product.py
make run      # příklad -> ../../_build/pascal-ev3/{example_instr.txt,example.rbf,example_p2c.cpp}
make view     # PyQt IDE view/view-ev3.py (F5 = compile otevřeného .pas)
python3 run_ev3.py <source.pas>
```

`example.rbf` začíná hlavičkou `LEGO` — přenositelné na brick
(`/abc/gibbon/view/ev3/ev3-bluetooth.py` a `ev3-pyusb.py` zůstaly v
gibbonu, upload tady není integrovaný).

## View

`view/view-ev3.py` — PyQt IDE postavené na sdíleném frameworku
`view/view.py` (`ViewWindow`: taby editoru, Project/Classes/Tree vlevo,
Info panel dole), předloha je gibbon Qt view `/abc/gibbon/view/ev3/`:

![gibbon ev3 view](../../docs/pictures/ev3.png)

Menu **EV3 → Compile EV3 Pascal (F5)** přeloží otevřený `.pas` in-process
(týž mechanismus jako `run_ev3.py`): instrukční listing, `.rbf` a C++
produkt `ev3p2c` vzniknou v `../../_build/pascal-ev3/`, listing a `.cpp` se otevřou v
editoru, Classes/Tree dostanou symbolové tabulky (`example → step, a,
b, c, timer` jako v gibbonu). Dále nabídka Examples (example.pas,
`ev3pas.g` pro &Grammar menu, hotový listing).

Rozdíl proti gibbonu: listing vzniká fallbackem bez editor `sections` —
hlavičky (`header:`, `offset to instruction:`, …), které gibbon
přepisoval na goto pozicích v editoru, skládá `assemble_listing` na svá
místa; operand skokových instrukcí zůstává v před-patch variantě.

## Adaptace (rozdíly proti gibbon originálům)

- `ev3pas_comp.py`:
  - enumové konstanty jsou v generovaném parseru modulové konstanty,
    ne atributy instancí (`expr.MulExp` → `MulExp`, 26×),
  - `Instructions` používá gibbon editor `sections` (QTextCursor) pro
    úpravy instruction listingu — standalone fallback: listing jde jen
    do souboru, bajty `self.program` se skládají stejně.
- `ev3p2c.py`: totéž pro enum konstanty (22×).
- Nezkopírováno (IDE/upload infra z gibbonu): `ev3_plugin.py`
  (Qt plugin), `ev3-bluetooth.py`, `ev3-pyusb.py`, `99-ev3.rules`,
  `rfcomm.conf`, předkompilované `hello*.lms`/`hello*.rbf`.

Runtime generovaného parseru se nekopíruje — `run_ev3.py` přidá `code/`
(lexer.py, input.py, output.py) do `sys.path`. Vygenerované
`ev3pas_parser.py`/`ev3pas_product.py` jsou v `.gitignore`.
