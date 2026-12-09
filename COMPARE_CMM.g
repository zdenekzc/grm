# Srovnání jazyka C--: /abc/grm/cmm vs. /abc/cecko/cmm

Datum: 2026-12-06

Porovnání gramatik a ověření chování našeho překladače na malých vzorcích
i na testech z cecka. Tvrzení o syntaxi jsou ověřená spuštěním
`python3 cmm-example/cmm_run.py` nad testovacími vstupy.

## 1. Co přesně proti sobě stojí

| soubor | řádků | co to je |
|---|---:|---|
| `cmm-example/cmm.g` | 1650 | naše gramatika C-- pro grm, cíl Python (`cmm_parser.py`, `cmm_product.py`) |
| `/abc/compare/cmm-grm-py/cmm.g` | 1650 | **bajtově shodná** s naší (odtud se synchronizuje) |
| `/abc/grm/cmm/cmm_comp.py` | – | ruční sémantika a rozšíření parseru (`.t` DSL, Qt, stencil) |
| `/abc/cecko/cmm/cmm.g` | 2286 | plná C-- gramatika pro generátor `gram`, cíl C++ (`comp.cc`, `cmm-classes.cc`, …) |
| `/abc/compare/cmm-gram/cmm.g` | 2171 | „starý gram“ – jazykově shodný s ceckem |
| `/abc/compare/cmm-grm/cmm.g` | 2179 | **plný grm port** – jazykově shodný s ceckem |

Klíčové zjištění: porovnání množin pravidel, literálů i normalizovaných těl
pravidel ukázalo, že `/abc/compare/cmm-grm/cmm.g` a `/abc/cecko/cmm/cmm.g`
mají **stejnou množinu pravidel a stejné terminály** (jediný rozdíl je pořadí
alternativ v `entry_declarator` a primitivní pravidla
`number`/`string_literal`/`character_literal`/`real_number`). Naproti tomu
naše `cmm-example/cmm.g` je jiný, starší/okleštěný port se změněným modelem AST
(`CmmExpr`/`CmmStat`/`CmmDecl` místo `CmmItem`/`CmmType`/`CmmDecl`)
a s vlastními přírůstky (`stencil`, `SIGNAL`/`SLOT`).

Takže: **cecko zvládá prakticky nadmnožinu jazyka našeho cmm**. Plná
gramatika v grm formátu už v repu je (`/abc/compare/cmm-grm/cmm.g`),
náš Python cíl ale používá její zúženou variantu.

## 2. Společné jádro (obojí umí)

Třídy/struktury/unie, dědění a access sekce, metody, konstruktory/destruktory,
inicializační seznamy konstruktoru, přetížené operátory, šablony tříd i funkcí
(deklarace), namespaces, `using namespace`, `typedef`, `enum`, `friend`,
`extern "C"`, atributy za deklarátorem, ukazatele/reference/pole/deklarátory
funkcí, všechny binární úrovně výrazů, lambda, `new`/`delete`, moderní
i funkční casty, `typeid`, `sizeof`, `throw`/`try`/`catch`, exception
specifikace, `if`/`while`/`do`/`for` včetně range-for, `switch`/`case`/`default`,
`break`/`continue`/`return`/`goto`, deklarace v podmínce, více deklarátorů
(`int a, b;`), inicializační seznamy, preprocesor (`#include` se stub
hlavičkami, `#define`, `#if`).

Společných je ~135 jmen pravidel; klasické C-- z `tests/examples` a většina
konstrukcí z cecko testů typu `overload.c`, `operators.c`, `exceptions.c`,
`conddecl.c` jádro používají.

## 3. Co umí cecko a náš cmm ne

U každé položky je pravidlo v cecku (`/abc/cecko/cmm/cmm.g`) a ověření
na naší gramatice.

### 3.1 Deklarace a typy (C++11)

| konstrukce | cecko | náš cmm |
|---|---|---|
| `enum class`/`enum struct`, podkladový typ `enum E : int`, anonymní enum, čárka za poslední položkou | `cmm.g:1967` | ✗ (`Identifier expected, tokenText=class`; `: int` i anonymní enum nejde) |
| `constexpr` | `cmm.g:1472` | ✗ |
| `using X = T;` | `cmm.g:1919` | ✗ |
| `typedef struct { … } X;`, `typedef enum { … } Y;` | `cmm.g:1942`, `1951` | ✗ |
| `class X<T> { … }`, nepovinné jméno třídy/enumu, nepovinný `;` | `cmm.g:2009` | ✗ (jméno povinné, šablonové parametry až přes `template<…>`) |
| bitová pole `int x : 3;` | `cmm.g:1771` | ✗ (`Unexpected token, tokenText=:`) |
| rvalue reference `T &&` | `cmm.g:1564` | ✗ |
| ref-kvalifikované metody `f() const &`, `noexcept`, dvojí `override` | `cmm.g:1604` | ✗ |
| ukazatele na metody `int (T::*MF)(int)` (`::*`) | `cmm.g:1580` | ✗ (`Unexpected token, tokenText=*`) |
| packy `Args ... args`, variadické šablony `typename ... Args`, výchozí typový argument `typename U = T` | `cmm.g:1695`, `2205` | ✗ |
| `C() = default`, `C() = delete`, `virtual ~C() = 0` na ctor/dtor | `cmm.g:1810`, `1719` | ✗ (u běžné metody `= 0` projde jako inicializátor, u ctor/dtor ne) |
| členský inicializátor se složenými závorkami `: m {a,b}` a šablonové argumenty báze | `cmm.g:2104` | ✗ |
| brace-init call `T{a,b}` | `cmm.g:984` | ✗ |
| Céčkový cast s ukazatelem `(int *) p` | `cmm.g:934` | ✗ (`) expected, tokenText=*`) |
| `new int *` (pointer specifier v `new`) | `cmm.g:1673` | ✗ (`ptr_specifier_list` je u nás prázdné, `cmm-example/cmm.g:1042`) |
| konverzní operátor `operator T *` | `cmm.g:1544`+ | ✗ |
| `return {a,b};` (hlavičky/import) | `cmm.g:1388` | ✗ |

### 3.2 Příkazy a jména

| konstrukce | cecko | náš cmm |
|---|---|---|
| návěští `again:` (`label_stat`) | `cmm.g:1421` | ✗ (`goto` sice projde, ale cíl deklarovat nelze) |
| `with (x) { … }` jako skutečný příkaz | `cmm.g:1425` | „náhodou“: náš `simple_stat` bere za výrazem blok, takže se to rozparsuje jako volání `with(x)` + blok, ale bez sémantiky `with` |
| kvalifikovaný přístup `p->Base::f()`, `o.operator==(x)` (`field_scoped_name`) | `cmm.g:853` | ✗ (`) expected, tokenText=::`) |
| `versatile_expr` v seznamu argumentů (příkazy/deklarace jako argument – pro hlavičky a makra) | `cmm.g:1433` | ✗ |

### 3.3 Výrazy – regrese, ne jen chybějící featury

**Pravá asociativita přiřazení a ternáru.**
Cecko: `right:assignment_expr` (`cmm.g:1246`). Náš cmm:
`right:logical_or_expr` (`cmm-example/cmm.g:676`, řádek s `right:` je 693).
Důsledky ověřené na naší gramatice:

- `x = a ? b : c;` **selže** (`Unexpected token, tokenText=?`), zatímco
  `int x = a ? b : c;` projde (inicializátor jde jinou cestou),
- vnořený ternár `a ? b : c ? d : e` selže,
- `f (a = b = c)` selže (jen `a = (b = c)` projde),
- `a = b = c;` v příkazu projde jen „omylem“ jako deklarace s prázdným
  deklarátorem a inicializátorem `b = c`.

Tohle je přesně důvod, proč u nás selže i reálný cecko test `enumqual.c:11`
(`kind == Square ? 4 : kind == Triangle ? 3 : 0`).

### 3.4 Lexikální úroveň

- Náš lexer (`code/lexer.py:518`) zvládá suffixy `l/L` a `u/U` jen v pořadí
  `L? U? L?`; **`1ULL`/`1LLU` selže** (`Unexpected token, tokenText=L/U`).
  Cecko je používá běžně (`tests-cmm/intwidth.c`,
  `tests/examples/cmmfeat.cc:113`).
- Typové výrazy: náš `type_specifier` (`cmm-example/cmm.g:905`) neumí samotné
  `signed`/`unsigned` ani `short int`, `long int`, `long long int`,
  `long unsigned` atd. Cecko má bohatší `simple_type` (`cmm.g:1494`)
  a test `unsigned.c` staví právě na `unsigned`/`signed` bez `int`.

### 3.5 Sémantická registrace šablonových parametrů

- Cecko v `comp.cc:2555` a `2591` označí `T` ze `template <class T>` za typ;
  proto funguje `template <typename T> void f (T a)`.
- Náš cmm to dělá jen pro `stencil` (`cmm_comp.py:3388`), ne pro `template`;
  `template <typename T> void f (T a)` u nás selže na `a`
  (obchází se zápisem `typename T a`).

## 4. Co umí náš cmm navíc

- **`stencil`** – pojmenovaná šablona s textovým manglingem a vlastní
  instanciací (`cmm-example/cmm.g:1544`, hooky `on_stencil_params`/
  `on_stencil_declaration` v `cmm_comp.py:3388`). V cecku nic takového není;
  v našich příkladech se ale nepoužívá.
- **`SIGNAL`/`SLOT`** – zvláštní pravidlo `signal_slot_expr`
  (`cmm-example/cmm.g:407`, predikát `is_signal_slot` v `cmm_comp.py:2424`), které
  rozparsuje i `SLOT(setValue(int))` s typem v argumentu. Cecko to nepotřebuje,
  protože Qt makra expanduje preprocesor z reálných hlaviček; sekce
  `Q_SIGNALS`/`Q_SLOTS` řeší `import.cc`.
- **Hooky na vlastní binární operátory** `custom_mul`/`custom_add`
  (`cmm-example/cmm.g:582`, `593`; `is_mul`/`is_add` v `cmm_comp.py` vrací `False`)
  – příprava na DSL operátory, cecko nic.
- **`.t` DSL nad C--** – `CmmExtCompiler` (`cmm_comp.py:2499+`) přidává
  `extension Class`, bloky `code`/`run`/`store`/`into`, vlastnosti widgetů,
  `pyqtSignal` apod. Cecko nic takového nemá.
- Jiný model parametrů (`value_parameter`/`parameter_item`) a čárkový seznam
  deklarátorů v podmínce (`if (int a, b)`), což reference nemá.

## 5. Praktický dopad

Když náš kompilátor pustím na cecko testy, selže na gramatice přesně podle
výše uvedeného:

```
enumqual.c:11   ; expected, tokenText=?             (vnořený ternár)
cpp11.c:11      Identifier expected, tokenText=class (enum class)
unsigned.c:5    Unexpected token, tokenText=half     (samotné unsigned v parametru)
memberptr.c:17  Unexpected token, tokenText=*        (T::*)
qualcall.c:11   ) expected, tokenText=::             (p->Base::f)
```

(`convop.c` u nás navíc spadne už na chybějící stub `string.h` – v
`cmm-example/include` jsou jen `assert.h`, `iostream`, `stdio.h`, `stdlib.h`,
`time.h`; to je ale otázka stubů, ne gramatiky.)

## 6. Co s tím

Rozdíl není jen v textu gramatiky – náš Python cíl má jiný AST a sémantiku
(`CmmExpr`/`CmmStat` vs. cecko `CmmItem`/`CmmType`), takže převzetí pravidel
z `/abc/compare/cmm-grm/cmm.g` není kopírování souboru; je potřeba doplnit
i `cmm_comp.py`, `cmm_product.py` a backendy.

Podle nákladů:

1. **Levné a užitečné hned (jen gramatika/lexer):** opravit
   `right:logical_or_expr` → `right:assignment_expr` (`cmm-example/cmm.g:693`),
   doplnit `ULL/LLU` do `numericSuffix`, rozšířit `type_specifier` na plný
   `simple_type`, naplnit `ptr_specifier_list` (`cmm.g:1042`) kvůli
   `(int *)p`, `new int*` a `operator T*`.
2. **Střední (gramatika + sémantika):** `enum class`/podkladový typ,
   `constexpr`, `using X = T`, `typedef struct/enum`, `&&`, `noexcept`,
   packy, `= default/delete`, labels, `with`, `field_scoped_name`.
3. **Větší:** brace-init call a členské inicializátory, `versatile_expr`,
   plná registrace šablonových parametrů.

Referencí pro „co je správně“ může být přímo `/abc/compare/cmm-grm/cmm.g`
(jazykově totožný s ceckem) a chování cecka `comp.cc`; naše `cmm-example/cmm.g`
je vůči němu zúžená varianta, ne novější jazyk.
