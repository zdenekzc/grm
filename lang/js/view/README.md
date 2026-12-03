# js-view — EasyUI IDE v prohlížeči nad generovaným JS parserem

Textové… spíš klikací IDE pro C-- (gramatika `cmm.g`), obdoba
`lang/vala/view` (GTK) a `lang/rust/view` (terminál). Běží čistě v
prohlížeči: parser i produkt jsou vygenerované JS soubory, GUI je
[EasyUI](https://www.jeasyui.com/) + [ACE editor](https://ace.c9.io/)
(obě knihovny z CDN).

## Build a spuštění

```sh
cd lang/js/view
make            # vygeneruje cmm_parser.js + cmm_product.js (z cmm.g),
                # zkopíruje textio.js -> lexer.js a demo zdroj demo.cc
make run        # python3 jsview.py -p 1234 (HTTP server)
```

Pak otevřít v prohlížeči **http://localhost:1234/jsview.html**.

Potřebné: `python3` (server + Parser output), prohlížeč s přístupem na
CDN (EasyUI + ACE). Samotný parser běží v prohlížeči bez serveru
(server jen servuje soubory a dělá Parser output s reálnými predikáty).

## Panely a ovládání

| Panel | Obsah |
|---|---|
| nástrojová lišta | **Parse C--**, Open… (lokální soubor), Reload demo |
| Tree (vlevo) | dvě karty: **Classes** (třídy a jejich členy) a **AST** (celý strom); dvojklik skočí v editoru na `src_line` uzlu |
| Editor (uprostřed) | ACE se zvýrazněním C--; druhá karta **Parser output** |
| Properties (vpravo) | pole vybraného uzlu (skaláry, délky seznamů, typy poduzlů) |
| Info (dole) | log zpráv (loaded/parsed/parse error) |

Klávesy: **F5** nebo **Ctrl-Enter** = parse (F5 jinak reloaduje stránku).

## Co se při parse stane

1. Text z editoru se očistí o `#include`/`#define` řádky (parser nemá
   preprocesor; čísla řádků se zachovají pro skoky ze stromů).
2. Parse in-process: `new Parser ().openString (text)`, `nextToken ()`,
   `parse_declaration_list ()` — vygenerovaný parser se stuby
   predikátů (jako v rust-view). Výjimka → info panel.
3. Stromy Classes/AST a Properties se postaví dynamicky z objektů AST
   (`constructor.name` jako název typu, pole objektů/pole seznamů jako
   potomci; třídy mají `simp_name`+`members`).
4. **Parser output**: `POST /parse` na `jsview.py`, který pustí
   `product.py` (cmm_comp s reálnými predikáty `is_expression`, …)
   — stejná cesta jako v `lang/rust/view`.

## Soubory

| soubor | co je |
|---|---|
| `jsview.html` | celá aplikace (EasyUI layout + inline JS) |
| `jsview.py` | HTTP server: statické soubory + `POST /parse` |
| `product.py` | Parser output se skutečnými predikáty (kopie cesty z `lang/rust/view`) |
| `translate-cmm.sh` | vygeneruje `cmm_parser.js`/`cmm_product.js` z `cmm.g`, `textio.js` → `lexer.js` |
| `makefile` | `make` / `make run` / `make clean` |
| `lexer.js` | kopie `lang/js/textio.js` (runtime) |
| `demo.cc` | kopie `tests/parsers/cmm_demo.cc` (make) |

`cmm_parser.js`, `cmm_product.js`, `lexer.js` a `demo.cc` jsou
generované/kopírované — `make clean` je smaže.
