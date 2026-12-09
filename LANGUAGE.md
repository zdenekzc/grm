# The C-- language accepted by the cmm compiler

Status: 2026-12-06

This document describes the language accepted by the C-- compiler in this
repository: the grammar `cmm-example/cmm.g`, the hand-written semantic layer
`cmm-example/cmm_comp.py` / `cmm-example/cmm_product.py`, and the `.t` extensions implemented
on top of the generated parser. It is a subset of C++ with a few
grm-specific additions.

It is **not** a description of full C++ and it is narrower than the C--
grammar used by `/abc/cecko/cmm` (see `COMPARE_CMM.g` for the differences).

Parts of the compiler:

| file | role |
|---|---|
| `cmm-example/cmm.g` | grammar (grm format); generates `cmm_parser.py` and `cmm_product.py` |
| `cmm-example/cmm_comp.py` | semantic analysis, scopes, lowering, `.t` DSL extensions |
| `cmm-example/cmm_product.py` | text output of the parsed program |
| `cmm-example/c2cpp.py`, `cmm-example/c2py.py` | translation to C++ / Python |
| `cmm-example/cmm_generate.py` | x86-64 machine code (iced-x86, executed via `ctypes`) |
| `cmm-example/cmm_llvm.py` | LLVM IR (llvmlite, MCJIT) |
| `cmm-example/cmm_run.py` | front end: parse a source, write `_output.cpp` and `_output.py` |
| `cmm-example/include/` | stub headers for `#include` |

Input files are ordinary text files, usually `.t` or `.cc`; the extension does
not change the language. A program is a sequence of declarations.

```c++
class Point
{
public:
   int x = 0;
   int y = 0;

   Point () { }
   Point (int px, int py) : x (px), y (py) { }

   int sum () const { return x + y; }
};

int add (int a, int b) { return a + b; }

int main ()
{
   Point p (2, 3);
   Point q;
   int total = add (p.sum (), q.sum ());
   if (total > 0)
   {
      total = total + 1;
   }
   for (int i = 0; i < 3; i ++)
   {
      total = total + i;
   }
   return total;
}
```

## 1. Lexical structure

### 1.1 Comments

- `//` line comments.
- `/* ... */` block comments (do not nest).

### 1.2 Identifiers and keywords

Identifiers are letters, digits and `_`, not starting with a digit.

The following 60 words are reserved:

```
bool break case catch char class const const_cast continue default delete do
double dynamic_cast else enum explicit extern float for friend goto if inline
int long mutable namespace new operator override private protected public
register reinterpret_cast return short signed sizeof static static_cast
stencil struct switch template this throw try typedef typeid typename union
unsigned using virtual void volatile wchar_t while
```

`true`, `false`, `nullptr` and `auto` are **not** keywords; they are ordinary
identifiers (whether they mean anything is decided by the semantic layer).
`stencil` is a grm-specific keyword (section 8.1).

### 1.3 Literals

- Integer: decimal, octal (`0...`), hexadecimal (`0x...`).
- Integer suffixes: one optional `l`/`L`, then optional `u`/`U`, then optional
  `l`/`L`. So `1L`, `1U`, `1UL`, `1LU`, `1LL` are accepted, but the common
  C++11 forms `1ULL` and `1LLU` are **not** accepted by the lexer
  (`code/lexer.py:511`).
- Real: digits with `.`, optional exponent `e`/`E` with sign, optional suffix
  `f`/`F`. Examples: `1.5`, `.5`, `1.5e-3`, `2.0f`.
- Character literal: `'...'` with C-style escapes (`\n`, `\t`, `\x41`,
  octal, ...). No length check.
- String literal: `"..."` with the same escapes. Adjacent string literals are
  concatenated (also across newlines).

### 1.4 Punctuation and operators

```
( ) [ ] { }  . -> ::  ! ~  ++ --  .* ->*
* / %  + -  << >>  < > <= >=  == !=  & ^ |
&& ||  = *= /= %= += -= <<= >>= &= ^= |=
? , : ; ...
[[ ]]
```

`[[` and `]]` are attribute delimiters (section 7.10).

### 1.5 Preprocessing

The lexer contains a C preprocessor. Supported directives:

- `#include "file"`, `#include <file>`, `#include_next`
- `#define` (object-like and function-like macros, `...` variadic macros,
  `##`), `#undef`
- `#if`, `#ifdef`, `#ifndef`, `#elif`, `#else`, `#endif`
- `#warning`, `#error`
- `#pragma` (plus a few grm-specific pragmas such as `include_dir`,
  `ignore_macro`, `tolerate_missing_include`)

`#include` searches the compiler include path; `cmm-example/cmm_run.py` adds the
`cmm-example/include` directory with stub headers:

```
assert.h  iostream  stdio.h  stdlib.h  time.h
```

Includes of files not found there are an error; there is no full C++ or Qt
header set. The command line of `cmm_run.py` offers only `-o`; include
directories and defines are normally configured through the compiler API
(`addInclDir`).

## 2. Types

### 2.1 Built-in type specifiers

```
[ "signed" | "unsigned" ]
( "short"
| "long" [ "long" | "double" ]
| "bool" | "char" | "wchar_t" | "int" | "float" | "double" | "void" )
```

Accepted examples: `int`, `unsigned int`, `signed char`, `unsigned long`,
`long long`, `long double`, `unsigned long long`, `bool`, `wchar_t`.

Not accepted (unlike C++/cecko):

- bare `signed` / `unsigned` (`signed x;` must be written `signed int x;`),
- `short int`, `long int`, `long long int` (the trailing `int` is not
  consumed), `long unsigned`, `short unsigned`, ...

### 2.2 Other type forms

- Qualified names: `a::b`, `::a::b`, template names `a<b, c>`, destructor
  names `~T`.
- `typename qualified_name`.
- `const` and `volatile` before a type (`const int`, `volatile char *`).
- Pointers `*`, references `&` (single `&` only; `&&` is **not** accepted),
  arrays `[N]` (`N` optional), function types, parenthesized declarators
  (function pointers: `int (*f) (int)`).
- User-defined type names: any identifier (statically checked later).
- Declaration specifiers: `inline`, `virtual`, `explicit`, `mutable`,
  `static`, `register`, optionally followed by `~`. Several specifiers may be
  combined because type specifiers recurse into declaration specifiers
  (`static const int`, `inline virtual void f ()`).
- No `constexpr`, `auto`, rvalue references, member pointers (`T::*`),
  `noexcept`.

### 2.3 Declarators

```
pointer_declarator      * cv? declarator
reference_declarator    & cv? declarator
array_declarator        [ expr? ]
function_declarator     ( params ) const? override? throw(types)?
nested_declarator       ( declarator )
basic_declarator        qualified_name
```

`cv?` is an optional sequence of `const` / `volatile`.

Function declarators accept exactly one `const`, one `override`, and an
optional old-style exception specification `throw (T1, T2)`. They do **not**
accept `noexcept`, ref-qualifiers (`const &`, `&&`) or a second `override`.

### 2.4 Operator names

A name in a declaration may be an operator:

```
operator +  -  *  /  %  ^  &  |  ~  !  =  <  >  +=  -=  *=  /=  %=
         ^=  &=  |=  <<  >>  >>=  <<=  ==  !=  <=  >=  &&  ||  ++  --
         ,  ->*  ->  ()  []  new  new[]  delete  delete[]
operator type-specifiers          // conversion operator, e.g. operator int ()
```

Examples: `bool operator == (const V & o) { ... }`, `int operator [] (int i)
{ ... }`, `operator int () { ... }`.

Conversion operators do not take pointer specifiers (`operator int *` is not
accepted) because `ptr_specifier_list` is empty in this grammar.

The grammar accepts all of these names, but the current Python semantic layer
only handles conversion operators; a named operator declaration or definition
(`bool operator == (...)`, `int operator [] (...)`, ...) currently fails with
an internal error in `get_short_name` (`cmm_comp.py:936`), so named operator
overloading is not usable yet.

## 3. Expressions

Precedence from lowest to highest:

| level | operators / forms |
|---|---|
| comma | `expr , expr` (left-associative; loop) |
| assignment | `= += -= *= /= %= <<= >>= &= ^= \|=` and `?:` |
| logical or | `\|\|` |
| logical and | `&&` |
| bit or | `\|` |
| bit xor | `^` |
| bit and | `&` |
| equality | `== !=` |
| relational | `< > <= >=` |
| shift | `<< >>` |
| additive | `+ -` (plus optional custom operator, section 8.3) |
| multiplicative | `* / %` (plus optional custom operator) |
| pointer-to-member | `.* ->*` |
| cast | juxtaposition, see below |
| unary | `++ -- * & + - ~ ! sizeof new delete throw` |
| postfix | `[] () . -> ++ --` |
| primary | names, literals, `this`, lambdas, `( expr )` |

### 3.1 Primary expressions

- qualified names (`x`, `a::b`, `::x`, `A<int>::value`, `~T`),
- integer / real / character / string literals,
- `this`,
- lambda: `[ ] compound-stat` or `[ & ] compound-stat` — **no parameter
  list**, no named captures; body is a compound statement,
- parenthesized expression `( expr )`.

Type specifiers, `typename` names, `const`/`volatile` specifiers and
declaration specifiers may also start a postfix expression; this is how
function-style casts (`int (x)`) and `T (args)` temporaries are handled.

### 3.2 Postfix

`a[i]`, `f(args)`, `a.b`, `p->b`, `x++`, `x--`.
Field names may be simple names or template names; qualified field access
(`p->Base::f ()`) is **not** accepted.

### 3.3 Unary and casts

`++x`, `--x`, `*p`, `&x`, `+x`, `-x`, `~x`, `!x`, `sizeof x` / `sizeof (T)`.

Casts:

- modern: `dynamic_cast<T>(e)`, `static_cast<T>(e)`, `const_cast<T>(e)`,
  `reinterpret_cast<T>(e)`,
- function-style: `T (e)` (including built-in types: `int (x)`),
- C-style: `(T) e` — the parenthesized item is parsed as an expression with a
  type flag, so **`(int *) p` is not accepted** (pointer specifiers inside
  the parentheses are not supported). Use the modern casts instead.

`typeid (expr)` is available.

### 3.4 new / delete

```
new type-id                  new int, new C (1, 2), new int [3]
new ( type-id ) ( args? )
delete expr                  delete [] expr
```

Placement `new` is not supported. Pointer specifiers in `new type-id` are
empty in the grammar, so `new int *` is not accepted.

### 3.5 Assignment and conditional — important deviation

The grammar parses the left operand as a logical-or expression, the middle of
`?:` as an assignment expression, and the **right operand as a logical-or
expression** (not as an assignment expression; `cmm-example/cmm.g:676`):

```
logical_or_expr ( op assignment-expression | '?' assignment-expr ':' logical_or_expr )?
```

Consequences:

- `a ? b : c` is accepted.
- `x = a ? b : c;` is **not** accepted (`Unexpected token ?`); write
  `x = (a ? b : c);`.
- Nested conditionals in the else branch (`a ? b : c ? d : e`) are not
  accepted.
- Chained assignment is not an expression: `f (a = b = c)` and
  `a += b += c` fail. `a = (b = c)` works. At statement level
  `a = b = c;` happens to parse only because it is read as a declaration of
  `a` with an empty declarator and initializer `b = c`.

### 3.6 Other expression forms

- `throw` with an optional assignment-expression.
- `SIGNAL(...)` / `SLOT(...)` — see section 8.2.

## 4. Statements

A statement is one of:

- empty: `;`
- compound: `{ statement* }`
- expression statement or declaration: a statement starting with an
  expression is disambiguated by semantic predicates into
  - an expression statement `expr ;`,
  - an expression followed by a compound statement `expr { ... }`
    (grm extension; used for `with (x) { ... }` and Qt signal handlers),
  - a constructor declaration (`T (...) ...`),
  - a declaration (`T name ...;`);
- `if (condition) statement [else statement]`
- `while (condition) statement`
- `do statement while (expr) ;`
- `for ( [condition] ( ':' expr | ';' [expr] ';' [expr] ) ) statement`
  — traditional and range-based;
- `switch (condition) statement`, `case expr : statement`,
  `default : statement`;
- `break ;`, `continue ;`, `return [expr] ;`, `goto identifier ;`
  (**labels cannot be declared** — `label_stat` is absent from the grammar,
  so `goto` has no usable targets);
- `try compound-statement handler+`,
  `catch (type declarator) compound-statement` or `catch (...) compound-statement`.

`condition` is either an expression or a declaration:

```
if (int x = f ()) ...
while (Shape * s = pick (...)) ...
switch (int q = n + 2) ...
```

As an extension of this compiler, a condition declaration may also contain a
comma-separated list of declarators (`if (int a, b)`), which C++ does not
allow.

There are no labels and no `with` statement at the grammar level; `with (x) {
... }` is parsed as the extension "expression followed by a block" and is
given meaning only by the semantic layer.

## 5. Declarations

### 5.1 Simple declarations

```
type-specifiers declarator [= initializer] [attrs]
   (, declarator [= initializer] [attrs])*
   ( compound-statement | ; )
```

The trailing `{ ... }` makes it a function definition. Initializers are

```
= assignment-expression
= { initializer-item (, initializer-item)* }      // no trailing comma
```

There is no brace initialization without `=` (`T x {1};` is not accepted),
and no `= default` / `= delete` (both `default` and `delete` are keywords and
the initializer rule only accepts an expression or a braced list).

### 5.2 Constructor declarations

```
C ( params ) [ : member ( args ) (, member ( args ))* ] ( compound-statement | ; )
~C ( params ) ...
```

Member initializers must use parentheses; brace form (`: m {1, 2}`) and
template arguments on a base initializer are not accepted. `= default`,
`= delete` and `= 0` are not accepted on constructors/destructors. (On a
plain virtual method, `= 0` is parsed accidentally as an initializer
expression.)

### 5.3 Parameters

```
parameter := assignment-expression ( plain-parameter | value-parameter )
           | "..."
plain-parameter := type-expression declarator [initializer] [attrs]
```

Because the parameter starts as an expression, a parameter type must be known
to the semantic layer. In particular, in a function template the type
parameter has to be written explicitly:

```c++
template <typename T> void f (typename T a) { }   // accepted
template <typename T> void f (T a) { }            // rejected by this compiler
```

Parameter packs (`Args ... args`) are not accepted, although `...` as the
whole parameter (C varargs) is.

If the leading expression is not a type, the parameter is accepted as a
*value parameter* (`void f (1) { }`, `void f (x) { }`) and stored as an
expression. This is nonstandard, but it is how template arguments such as
`A<int>` or `A<1>` are represented.

### 5.4 typedef, enum, class, namespace

**typedef**

```
typedef type-specifiers simple-declarator ;
```

`typedef struct { ... } X;` and `typedef enum { ... } Y;` are not accepted
(the class/enum needs its name).

**enum**

```
enum Name [ { enumerator (, enumerator)* } ] ;
enumerator := name [= const-expr]
```

The name is required, the body is optional, the semicolon is required, and
there is no trailing comma. `enum class`, `enum struct`, underlying types
(`enum E : int`) and anonymous enums are not accepted.

**class / struct / union**

```
(class | struct | union) Name attrs? [ : base (, base)* ] [ { members } ] ;
base := [virtual] [private|protected|public] qualified-name
```

The name and the semicolon are required; a declaration without a body
(`class C;`) is a forward declaration. Members are:

- access labels `private:`, `protected:`, `public:`,
- simple declarations, constructor declarations, function definitions,
- nested classes/enums, `typedef`, `friend`, `using`, `template`, `stencil`,
- and also compound/if/while/for statements (the member rule mirrors the
  statement rule — used by the `.t` dialect).

Class template parameters may not be written after the class name
(`class X<T>`) nor may the class name be omitted; use `template <...> class X
{ ... };`.

**namespace**

```
namespace Name attrs? { declarations }
```

No anonymous namespaces, no `namespace A::B`, no `inline namespace`.

**using**

```
using [namespace] qualified-name ;
```

No alias form (`using X = T;` is not accepted).

**extern**

```
extern [string-literal] ( { declarations } | declaration )
```

**friend**

```
friend declaration
```

### 5.5 Templates

```
template [ < template-parameters > ] declaration

template-parameter :=
      [template < template-parameters >] (class | typename) [name]
    | type-specifiers declarator [= shift-expr]

template-arguments := < parameter-declaration (, parameter-declaration)* >
```

Class templates and function templates (declarations) are supported. Not
supported: variadic template parameters (`typename ... Args`), default type
arguments (`typename U = T`), and — as noted above — plain `T` as a parameter
type inside a function template.

### 5.6 Attributes

Attributes have the form

```
[[ expression (, expression)* ]]
```

and are allowed after a declarator (and after the initializer) of a variable
or parameter, and on class and namespace declarations. They are
**not** standard C++ attributes: the semantic layer recognizes the
grm-specific names

- `compile_time`,
- `python` (compile-time code written in Python),
- `field`,
- `context`

and reports `Unknown attribute` for anything else.

## 6. The semantic layer

`cmm_comp.py` builds scopes, resolves names, checks types, and lowers classes
to a C-like form (methods with an explicit `this` parameter, constructors,
destructors, copy handling, etc.). It also defines the semantic predicates
used by the grammar (`is_expression`, `is_constructor`, `is_signal_slot`,
`is_mul`, `is_add`, ...). This document describes the accepted syntax; the
semantic checks and the generated code are documented in `docs/cmm_comp.md`.

Known semantic asymmetry: the compiler registers template type parameters as
types for `stencil` (section 8.1) but not for `template`, which is why
`template <typename T> void f (T a)` fails while
`template <typename T> class Box { T value; };` works.

## 7. Translation targets

`cmm-example/cmm_run.py` parses the source and writes `<name>_output.cpp` and
`<name>_output.py`. The other front ends use the same parser and compiler:

- `c2cpp.py` — C++ output (Qt-aware),
- `c2py.py` — Python output,
- `cmm_generate.py` — x86-64 machine code emitted directly (iced-x86,
  executed through `ctypes`; `cmm-example/cmm_iced.py` runs it),
- `cmm_llvm.py` — LLVM IR through llvmlite, JIT via MCJIT.

These are implementation targets, not part of the language definition.

## 8. grm-specific additions

These constructs are not in the C-- grammar used by other compilers (for
example `/abc/cecko/cmm`).

### 8.1 stencil

A named template with textual instantiation and name mangling
(`cmm-example/cmm.g:1544`, hooks in `cmm_comp.py:3388`):

```c++
stencil access <typename T>
{
   T value;
   void set (T v) { value = v; }
   T get () { return value; }
}

access <int> numeric;     // creates numeric_value, numeric_set, numeric_get
```

- the name after `stencil` is mandatory,
- the body is a sequence of declarations in a scope that shares the type
  parameters,
- no semicolon after the closing `}`,
- members of an instance are renamed to `<instance>_<member>`; references
  between members are rewritten textually during instantiation.

### 8.2 SIGNAL / SLOT

The grammar has a dedicated expression rule for the Qt macros
(`cmm-example/cmm.g:407`), so type arguments are accepted:

```c++
connect (this, SIGNAL (clicked ()), this, SLOT (setValue (int)));
```

Form: `SIGNAL|SLOT ( identifier [ ( parameter-declarations ) ] )`.
`is_signal_slot` checks the text of the identifier
(`cmm_comp.py:2424`), so this only works for the literal names `SIGNAL` and
`SLOT`.

### 8.3 Custom binary operators

At multiplicative and additive precedence the grammar accepts

```
expr identifier expr
```

and stores the identifier in `custom_mul` / `custom_add`. The base compiler
predicates `is_mul` / `is_add` return `False`, so the construct is only
available when a subclass overrides them; it is an extension point for DSL
compilers, not part of C-- as used here.

### 8.4 The `.t` dialect

`CmmExtCompiler` (`cmm_comp.py:2499`) extends the parser for the `.t` files
used by the IDE and examples:

- **widget construction**: inside a class, a member declaration followed by a
  block is interpreted as object construction, and statements in the block as
  property settings and signal handlers:

  ```c++
  QPushButton * button
  {
     text = "Abc";
     clicked () { text = "Click"; }
  }
  ```

  This uses the grammar extension "expression followed by a compound
  statement" (section 4), and property names are resolved by the Qt
  semantic layer.
- **extension statements**: `Name { key = value; ... }` for extension
  classes registered by an extension module (loaded by `cmm_run.py` from
  `cmm_set.py`, `cmm_llvm.py`, `cmm_generate.py`).
- **compile-time blocks**: `code { declarations }`, optionally preceded by
  `into expr` and `store expr`; `run { declarations }`.
- **special field projections** in expressions: `.str`, `.var`, `.display`,
  `.store`, `.read`, `.write` (mapped to Qt properties by the semantic
  layer).

## 9. Summary of known limitations

Compared to full C++ (and to the grammar in `/abc/cecko/cmm`):

- no `enum class` / `enum struct`, enum underlying type, anonymous enum,
  trailing comma in enums;
- no `constexpr`, no `noexcept`, no `&&` references, no ref-qualified
  methods, no member pointers (`T::*`);
- no parameter packs or variadic template parameters, no default type
  arguments;
- no `= default` / `= delete` / `= 0` on constructors and destructors;
- no brace initialization of variables or members (`T x {1};`, `: m {1}`),
  no brace call `T{1, 2}`;
- no `using X = T;`, no `typedef struct { ... } X;`;
- no bit-fields (`int x : 3;`);
- no C-style cast with pointer specifiers (`(int *) p`), no pointer
  specifiers in `new`;
- no labels (so `goto` is unusable), no `with` statement;
- no qualified field access `p->Base::f ()`, no explicit operator calls
  `a.operator== (b)`;
- named operator functions `operator +`, `operator []`, ... are parsed by the
  grammar but currently crash the semantic layer (conversion operators
  `operator T ()` work);
- no `return { a, b };`;
- conditional and assignment are not right-associative: `x = c ? a : b`,
  `a ? b : c ? d : e`, `f (a = b = c)` do not parse without parentheses;
- reduced built-in type spellings: no bare `signed`/`unsigned`, no
  `short int`, `long int`, `long long int`;
- integer suffix `ULL` / `LLU` is not recognized by the lexer;
- `template <typename T> void f (T a)` needs `typename T a`;
- only the small stub header set in `cmm-example/include` is available for
  `#include`.
