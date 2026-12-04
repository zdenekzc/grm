# oberon — Oberon parser, o2c (Oberon → C) a sémantika

Převzato z gibbonu (`/abc/gibbon/view/pas/`: `oberon.g`, `o2c.py`,
`oberon_comp.py`) a adaptováno na grm generátory — stejný vzorec jako
`../p2c/` (Pascal → C).

## Použití

```sh
cd lang/pascal/oberon
make          # vygeneruje oberon_parser.py
make run      # examples/hello.mod -> C na stdout
make comp     # symbolové tabulky examples/hello.mod
python3 run_o2c.py <source.mod>
python3 run_comp.py <source.mod>
```

## Adaptace (rozdíly proti gibbon originálům)

- `o2c.py`:
  - enumové konstanty jsou v generovaném parseru globální, ne atributy
    instancí (`param.MulExp` → `MulExp`),
  - `send_module_decl` čte jednoduchý modul oberon.g (`imports` +
    `decl` + `init`), původní varianta počítala s intf/impl rozdělením
    jako pas2c.g,
  - `send_const_decl` typ const defenzivně (`getattr`), `send_var_decl`
    a importy posílají `TDefinesName`/`TQualName` přes nový helper
    `send_defined ()`,
  - doplněna chybějící `send_proc_decl` (TProcDecl: proc_name,
    param_list, decl, body, answer_value) s `return` uvnitř `{}`,
  - `send_param_item` posílá typ přímo jako `qualified_name`
    (oberon.g nemá param_type select),
  - `main` přes `argv` s výstupem `openString`/`closeString`.
- `oberon_comp.py`:
  - import `pas_parser` → `oberon_parser`,
  - `.name` položek je v oberon.g `defined_name` (TDefinesName), ne
    string — helper `nameOf ()`,
  - `on_proc` zjednodušeno na `nameOf (proc_name)` (původní kód čekal
    TQualName s `items`),
  - stuby IDE služeb gibbonu (`markDefn`, `markOutline`, `openRegion`,
    `openCompletion`, `setInk`, `addToolTip`, …) — v gibbonu je
    dodávalo editační prostředí.
- Dialekt oberon.g (podle originálu): `;` není za hlavičce procedury,
  příkazy se oddělují `;` (neukončují), `RETURN` je klauzule procedury
  před `END`, konstanty a proměnné `;` ukončené jsou.

Runtime generovaného parseru se nekopíruje — run skripty přidají
`code/` (lexer.py, input.py, output.py) do `sys.path`. Vygenerovaný
`oberon_parser.py` je v `.gitignore`.
