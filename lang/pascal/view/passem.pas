{ passem.pas - semantics for the Pascal parser generated from lang/pas.g: symbol tables, name
  resolution, types of expressions (replaces the Python lang/pascal/sem/pas_comp.py).

  As in the old converter (/abc/sim-conv/pro: declevl, typeevl, statevl, exprevl), the
  semantics runs as separate passes over the parsed tree, not as parser hooks:

     declarations   modules, constants, types (enum constants, records and classes with their own
                    scopes, parent class scope for inherited members, forward classes), variables,
                    procedures with parameters, result and local declarations, method
                    implementations TFoo.Bar in the class scope (self), forward / interface
                    procedures joined with their implementation
     names          every TIdentExpr, TDirectiveExpr (write, read) and type name (TAliasType) gets
                    its symbol (refs), declarations their symbol (defs); names that are not found
                    are collected in unresolved (inside "with" separately)
     types          (typeevl, exprevl) semantic types TSemType with tags as in the converter
                    (IntegerTyp, StringTyp, RecordTyp, ClassTyp ...), computed lazily from the type
                    nodes of the tree; the type of every expression (exprTypes): literals, operators,
                    indexes, calls (functions, type casts, standard functions), ^, fields a.b of
                    records, classes and units (refs of TFieldExpr), with (scopes of records and
                    classes); assignments are checked as in AssignmentCompatible of exprevl
                    (ordinal types, strings and PChar, untyped pointers, sets, classes and
                    their interfaces, class of, procedure types, variant) and the operands of
                    operators as in BinaryEval and UnaryEval - mismatches
     calls          overloaded procedures and methods (chain of symbols of the same name),
                    the first version the arguments fit, arguments for value, const, var and
                    untyped parameters, default values, procedure variables, type casts
                    (SubroutineCall, InvokeCall, CompatiblePar of exprevl)
     statements     (statevl) boolean conditions, ordinal case selector and its labels, ordinal
                    for variable and its bounds, with over records and classes, raise and on
                    with classes, left side of assignments, call statements
     declarations   (declevl, typeevl) redeclared names, forward classes, method implementations
                    of unknown classes and methods, headings of implementations, functions
                    without result type, forward declarations not solved, type identifiers,
                    parent classes and interfaces, properties (read / write in the class scope,
                    default array property, property without type from the parent class)
     standard       arguments of ord, pred, succ, low, high, length, copy, inc, dec, include,
                    exclude, new, dispose, setlength, val, str, read, write ... (exprevl OrdEval,
                    IncDecEval, NewDisposeEval, FileProc ...)

  Used units: <searchDir><name>.pas is parsed and the declarations of its interface (with its
  own used units) are visible in the module. Standard identifiers (unit System) as in std.pas of
  the converter. }

unit PasSem;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Generics.Collections, LexerUnit, Pas_Parser;

type
  TSymbolKind = (ModuleSym, TypeSym, ConstSym, EnumConstSym, VarSym, ParamSym, FieldSym,
                 PropertySym, ProcSym, FuncSym, MethodSym, ResultSym, SelfSym, LabelSym,
                 StdTypeSym, StdConstSym, StdProcSym, StdFuncSym);

  TScope = class;
  TSymbol = class;
  TSymbolKindSet = set of TSymbolKind;

  TTypeTag = (UnknownTyp, VoidTyp, BooleanTyp, CharTyp, IntegerTyp, RealTyp, StringTyp, EnumTyp,
              SubrangeTyp, SetTyp, ArrayTyp, RecordTyp, ClassTyp, ClassOfTyp, InterfaceTyp,
              PointerTyp, NilTyp, ProcTyp, FileTyp, TextTyp, VariantTyp, TypeTyp);

  { TSemType - semantic type (tab.pas of the converter: TType with tag) }

  TSemType = class
  public
    tag: TTypeTag;
    name: string;        // named type
    elem: TSemType;      // array, set, pointer, file, class of, subrange base, TypeTyp (type name used as a value)
    index: TSemType;     // array index
    scope: TScope;       // record, class, interface: members
    parent: TSemType;    // class: parent class
    answer: TSemType;    // procedure type: result
    dynamic: boolean;    // dynamic array
    ifcs: array of TSemType;   // class, interface: implemented / inherited interfaces
    params: TParamSect;  // procedure type: parameters (tree)
    ofObject: boolean;   // procedure type: method pointer (of object)
    untyped: boolean;    // pointer: untyped (Pointer, @x with $T-)
    function describe: string;
    function base: TSemType;          // subrange => its base type
  end;

  { TSymbol - declared name }

  TSymbol = class
  public
    name: string;
    qual: string;         // qualified name (module.proc.name)
    kind: TSymbolKind;
    decl: CmmBasic;       // declaration in the tree (nil: standard identifier)
    typ: TType;           // declared type (tree) or nil
    context: TScope;      // scope with this symbol
    scope: TScope;        // own scope: module, record, class, procedure
    impl: TProcDecl;      // procedure / method with a separate implementation
    stype: TSemType;      // semantic type (typeOfSym)
    link: TSymbol;        // self: symbol of the class
    overload: TSymbol;    // next overloaded procedure / method of the same name and scope
    function kindName: string;
    function describe: string;
  end;

  { TScope - names of a module, record, class or procedure }

  TScope = class
  public
    owner: TSymbol;
    up: TScope;           // class: scope of the parent class (inherited members)
    names: TStringList;   // sorted, case-insensitive, objects = TSymbol
    list: TList;          // in declaration order
    constructor Create (aOwner: TSymbol);
    destructor Destroy; override;
    procedure add (sym: TSymbol);
    function findOwn (const aName: string): TSymbol;
    function find (const aName: string): TSymbol;   // own and inherited
  end;

  TSymbolMap = specialize TDictionary<CmmBasic, TSymbol>;
  TScopeMap = specialize TDictionary<CmmBasic, TScope>;
  TTypeMap = specialize TDictionary<CmmBasic, TSemType>;

  TUnresolved = record
    node: CmmBasic;
    name: string;
    inWith: boolean;
  end;

  { TSemantics }

  TSemantics = class
  private
    allSymbols: TList;
    allScopes: TList;
    display: array of TScope;
    withDepth: integer;
    procScopes: TScopeMap;     // procedure (implementation) -> its scope
    procClass: TScopeMap;      // method implementation -> scope of the class
    typeScopes: TScopeMap;     // record, class, interface type node -> scope of its members
    typeNodes: TTypeMap;       // type node -> semantic type
    allTypes: TList;
    stdTypes: TStringList;     // standard type name -> TSemType
    loading: integer;          // > 0: interface of a used unit (names not found are not reported)
    forwards: TList;           // forward classes and procedures of the module (checked at the end)
    intfDepth: integer;        // > 0: declarations of an interface type
    unknownType, voidType, boolType, charType, intType, realType, strType, nilType, ptrType,
    textType, variantType, objectType: TSemType;
    objectCreate: TSymbol;     // TObject.Create
    function newType (aTag: TTypeTag; const aName: string): TSemType;
    procedure declareStdTypes;
    function stdMember (const aName: string; aType: TSemType): TSymbol;
    function typeOfName (t: TAliasType): TSymbol;
    function valueType (sym: TSymbol): TSemType;
    function binaryType (fce: TExprKind; l, r: TSemType): TSemType;
    function stdFuncType (const aName: string; call: TCallExpr): TSemType;
    function callType (call: TCallExpr): TSemType;
    function indexType (e: TIndexExpr): TSemType;
    function fieldType (e: TFieldExpr): TSemType;
    procedure checkAssign (node: CmmBasic; l, r: TSemType; right: TExpr);
    procedure addMismatch (node: CmmBasic; const msg: string);
    function checkBinary (e: TExpr; fce: TExprKind; l, r: TSemType): boolean;
    function checkUnary (e: TExpr; const op: string; t: TSemType): boolean;
    function top: TScope;
    procedure push (s: TScope);
    procedure pop;
    function newScope (owner: TSymbol): TScope;
    function newSymbol (const aName: string; aKind: TSymbolKind): TSymbol;
    function declare (node: CmmBasic; const aName: string; aKind: TSymbolKind; aTyp: TType): TSymbol;
    procedure std (const aName: string; aKind: TSymbolKind);
    procedure declareStd;
    procedure declGroup (group: TDeclGroup);
    procedure declSect (sect: TDeclSect);
    procedure declType (decl: TTypeDecl);
    procedure declTypeBody (sym: TSymbol; t: TType);
    procedure declMembers (comps: TComponetsSect);
    procedure declParams (params: TParamSect);
    procedure declProc (proc: TProcDecl; inClass: boolean);
    procedure compareHead (decl, impl: TProcDecl);
    procedure resolveProc (proc: TProcDecl);
    function loadUnit (const aName: string): TSymbol;
    procedure pushImports (imports: TImportSect);
    procedure checkForwards;
    procedure declProperty (decl: TPropertyDecl);
  public
    searchDir: string;       // directory of the module: used units <name>.pas
    units: TStringList;      // loaded units (objects = module symbol, nil = not found)
    std_scope: TScope;
    module: TSymbol;
    defs: TSymbolMap;        // declaration -> symbol
    refs: TSymbolMap;        // name in an expression or a type -> symbol
    unresolved: array of TUnresolved;
    exprTypes: TTypeMap;     // expression -> type
    mismatches: array of TUnresolved;   // name = message
    constructor Create;
    destructor Destroy; override;
    function lookup (const aName: string): TSymbol;
    procedure resolveName (node: CmmBasic; const aName: string);
    procedure resolveNode (node: CmmBasic);
    procedure checkBareCall (st: TCallStat);
    procedure checkProperties (comps: TComponetsSect; scope: TScope);
    procedure checkCond (node: CmmBasic; e: TExpr; const what: string);
    procedure checkStat (node: CmmBasic);
    procedure analyze (m: TModule);
    function symbolOf (node: CmmBasic): TSymbol;   // declaration or reference
    function typeOf (t: TType): TSemType;
    procedure addIfcs (t: TSemType; list: TInterfaceSect);
    function typeOfSym (sym: TSymbol): TSemType;
    function exprType (e: TExpr): TSemType;
    function compatible (l, r: TSemType): boolean;
    function compatibleProc (l, r: TSemType): boolean;
    function argCompatible (item: TParamItem; e: TExpr): boolean;
    function testArgs (params: TParamSect; list: TArgSect; var msg: string): boolean;
    function checkCall (node: CmmBasic; func: TExpr; list: TArgSect; f: TSemType; sym: TSymbol): TSemType;
    function checkStd (const aName: string; list: TArgSect): string;
    function typeOfNode (node: CmmBasic): TSemType;   // expression or type node, nil
  end;

function directiveName (e: TDirectiveExpr): string;

implementation

type
  { walker over the generated subitems }
  TResolveWalker = class (TreeIfc)
  public
    sem: TSemantics;
    procedure add (name: string; value: CmmBasic); override;
  end;

procedure TResolveWalker.add (name: string; value: CmmBasic);
begin
  sem.resolveNode (value);
end;

procedure walk (sem: TSemantics; node: CmmBasic);
var
  w: TResolveWalker;
begin
  if node = nil then exit;
  w := TResolveWalker.Create;
  try
    w.sem := sem;
    node.subitems (w);
  finally
    w.Free;
  end;
end;

function directiveName (e: TDirectiveExpr): string;
begin
  case e.directive of
    ReadDirective:    result := 'read';
    WriteDirective:   result := 'write';
    DefaultDirective: result := 'default';
  else
    result := '';
  end;
end;

function procName (proc: TProcDecl): string;
begin
  result := '';
  if proc.proc_name = nil then exit;
  if Length (proc.proc_name.items) = 0 then result := proc.proc_name.id
  else result := proc.proc_name.items [High (proc.proc_name.items)].id;
end;

function moduleName (m: TModule): string;
begin
  if m is TUnitModule then result := TUnitModule (m).name
  else if m is TProgramModule then result := TProgramModule (m).name
  else if m is TLibraryModule then result := TLibraryModule (m).name
  else result := '';
end;

{ TSymbol }

function TSymbol.kindName: string;
const
  names: array [TSymbolKind] of string = ('module', 'type', 'const', 'enum const', 'var', 'param',
    'field', 'property', 'procedure', 'function', 'method', 'result', 'self', 'label',
    'standard type', 'standard const', 'standard procedure', 'standard function');
begin
  result := names [kind];
end;

function TSymbol.describe: string;
begin
  result := kindName + ' ' + qual;
end;

{ TSemType }

function TSemType.base: TSemType;
begin
  result := self;
  if (tag = SubrangeTyp) and (elem <> nil) then result := elem;
end;

function TSemType.describe: string;
const
  tags: array [TTypeTag] of string = ('?', 'void', 'boolean', 'char', 'integer', 'real', 'string',
    'enum', 'subrange', 'set', 'array', 'record', 'class', 'class of', 'interface', 'pointer', 'nil',
    'procedure', 'file', 'text', 'variant', 'type');
begin
  if name <> '' then
  begin
    result := name;
    if tag = TypeTyp then result := 'type ' + name;
    exit;
  end;
  result := tags [tag];
  case tag of
    ArrayTyp:    if elem <> nil then result := 'array of ' + elem.describe;
    SetTyp:      if elem <> nil then result := 'set of ' + elem.describe;
    PointerTyp:  if elem <> nil then result := '^' + elem.describe;
    ClassOfTyp:  if elem <> nil then result := 'class of ' + elem.describe;
    SubrangeTyp: if elem <> nil then result := 'subrange of ' + elem.describe;
    TypeTyp:     if elem <> nil then result := 'type ' + elem.describe;
    ProcTyp:     if answer <> nil then result := 'function: ' + answer.describe;
  end;
end;

{ TScope }

constructor TScope.Create (aOwner: TSymbol);
begin
  inherited Create;
  owner := aOwner;
  names := TStringList.Create;
  names.Sorted := true;
  names.CaseSensitive := false;
  names.Duplicates := dupIgnore;
  list := TList.Create;
end;

destructor TScope.Destroy;
begin
  names.Free;
  list.Free;
  inherited Destroy;
end;

procedure TScope.add (sym: TSymbol);
begin
  if names.IndexOf (sym.name) < 0 then names.AddObject (sym.name, sym);
  list.Add (sym);
end;

function TScope.findOwn (const aName: string): TSymbol;
var
  i: integer;
begin
  i := names.IndexOf (aName);
  if i >= 0 then result := TSymbol (names.Objects [i])
  else result := nil;
end;

function TScope.find (const aName: string): TSymbol;
var
  s: TScope;
  guard: integer;
begin
  result := nil;
  s := self;
  guard := 0;
  while (s <> nil) and (result = nil) and (guard < 100) do
  begin
    result := s.findOwn (aName);
    s := s.up;
    Inc (guard);
  end;
end;

{ TSemantics }

constructor TSemantics.Create;
begin
  inherited Create;
  allSymbols := TList.Create;
  allScopes := TList.Create;
  defs := TSymbolMap.Create;
  refs := TSymbolMap.Create;
  procScopes := TScopeMap.Create;
  procClass := TScopeMap.Create;
  typeScopes := TScopeMap.Create;
  typeNodes := TTypeMap.Create;
  exprTypes := TTypeMap.Create;
  allTypes := TList.Create;
  stdTypes := TStringList.Create;
  stdTypes.Sorted := true;
  stdTypes.CaseSensitive := false;
  forwards := TList.Create;
  units := TStringList.Create;
  units.Sorted := true;
  units.CaseSensitive := false;
  std_scope := newScope (nil);
  declareStdTypes;
  declareStd;
end;

destructor TSemantics.Destroy;
var
  i: integer;
begin
  for i := 0 to allSymbols.Count - 1 do TSymbol (allSymbols [i]).Free;
  for i := 0 to allScopes.Count - 1 do TScope (allScopes [i]).Free;
  for i := 0 to allTypes.Count - 1 do TSemType (allTypes [i]).Free;
  allTypes.Free;
  stdTypes.Free;
  typeScopes.Free;
  typeNodes.Free;
  exprTypes.Free;
  allSymbols.Free;
  allScopes.Free;
  defs.Free;
  refs.Free;
  procScopes.Free;
  procClass.Free;
  units.Free;
  forwards.Free;
  inherited Destroy;
end;

function TSemantics.top: TScope;
begin
  result := display [High (display)];
end;

procedure TSemantics.push (s: TScope);
begin
  SetLength (display, Length (display) + 1);
  display [High (display)] := s;
end;

procedure TSemantics.pop;
begin
  SetLength (display, Length (display) - 1);
end;

function TSemantics.newScope (owner: TSymbol): TScope;
begin
  result := TScope.Create (owner);
  allScopes.Add (result);
end;

function TSemantics.newSymbol (const aName: string; aKind: TSymbolKind): TSymbol;
begin
  result := TSymbol.Create;
  result.name := aName;
  result.qual := aName;
  result.kind := aKind;
  allSymbols.Add (result);
end;

{ new symbol in the top scope, qualified name from the scope owner }
function TSemantics.declare (node: CmmBasic; const aName: string; aKind: TSymbolKind; aTyp: TType): TSymbol;
var
  s: TScope;
  old: TSymbol;
begin
  s := top;
  // typeevl Redeclared: the same name twice in a scope (overloaded procedures are allowed)
  if (node <> nil) and (loading = 0) then
  begin
    old := s.findOwn (aName);
    if (old <> nil) and (old.decl <> nil) and
       not ((aKind in [ProcSym, FuncSym, MethodSym]) and (old.kind in [ProcSym, FuncSym, MethodSym])) then
      addMismatch (node, 'identifier redeclared: ' + aName);
  end;
  result := newSymbol (aName, aKind);
  result.decl := node;
  result.typ := aTyp;
  result.context := s;
  if (s.owner <> nil) and (s.owner.qual <> '') then result.qual := s.owner.qual + '.' + aName;
  s.add (result);
  if node <> nil then defs.AddOrSetValue (node, result);
end;

function TSemantics.newType (aTag: TTypeTag; const aName: string): TSemType;
begin
  result := TSemType.Create;
  result.tag := aTag;
  result.name := aName;
  allTypes.Add (result);
end;

{ standard types (std.pas of the converter: BooleanStd, IntegerStd, StringStd ...) }
procedure TSemantics.declareStdTypes;
const
  ints: array [0..11] of string = ('integer', 'longint', 'shortint', 'smallint', 'int64', 'byte',
    'word', 'longword', 'cardinal', 'qword', 'sizeint', 'ptrint');
  reals: array [0..5] of string = ('real', 'single', 'double', 'extended', 'comp', 'currency');
  bools: array [0..3] of string = ('boolean', 'bytebool', 'wordbool', 'longbool');
  chars: array [0..2] of string = ('char', 'widechar', 'ansichar');
  strs: array [0..4] of string = ('string', 'shortstring', 'ansistring', 'widestring', 'unicodestring');
var
  i: integer;
  t: TSemType;
begin
  unknownType := newType (UnknownTyp, '');
  voidType := newType (VoidTyp, '');
  nilType := newType (NilTyp, 'nil');
  boolType := newType (BooleanTyp, 'boolean');
  charType := newType (CharTyp, 'char');
  intType := newType (IntegerTyp, 'integer');
  realType := newType (RealTyp, 'real');
  strType := newType (StringTyp, 'string');
  textType := newType (TextTyp, 'text');
  variantType := newType (VariantTyp, 'variant');
  ptrType := newType (PointerTyp, 'pointer');
  ptrType.untyped := true;
  objectType := newType (ClassTyp, 'tobject');
  for i := 0 to High (ints) do
    if i = 0 then stdTypes.AddObject (ints [i], intType)
    else stdTypes.AddObject (ints [i], newType (IntegerTyp, ints [i]));
  for i := 0 to High (reals) do
    if i = 0 then stdTypes.AddObject (reals [i], realType)
    else stdTypes.AddObject (reals [i], newType (RealTyp, reals [i]));
  for i := 0 to High (bools) do
    if i = 0 then stdTypes.AddObject (bools [i], boolType)
    else stdTypes.AddObject (bools [i], newType (BooleanTyp, bools [i]));
  for i := 0 to High (chars) do
    if i = 0 then stdTypes.AddObject (chars [i], charType)
    else stdTypes.AddObject (chars [i], newType (CharTyp, chars [i]));
  for i := 0 to High (strs) do
    if i = 0 then stdTypes.AddObject (strs [i], strType)
    else stdTypes.AddObject (strs [i], newType (StringTyp, strs [i]));
  t := newType (PointerTyp, 'pchar');
  t.elem := charType;
  stdTypes.AddObject ('pchar', t);
  stdTypes.AddObject ('pointer', ptrType);
  stdTypes.AddObject ('text', textType);
  stdTypes.AddObject ('variant', variantType);
  stdTypes.AddObject ('tobject', objectType);
  t := newType (ClassOfTyp, 'tclass');
  t.elem := objectType;
  stdTypes.AddObject ('tclass', t);

  // members of TObject (the parent of classes without a parent)
  objectType.scope := newScope (nil);
  objectCreate := stdMember ('create', nil);
  stdMember ('destroy', voidType);
  stdMember ('free', voidType);
  stdMember ('classname', strType);
  stdMember ('classtype', t);
  stdMember ('inheritsfrom', boolType);
  stdMember ('tostring', strType);
  stdMember ('equals', boolType);
end;

function TSemantics.stdMember (const aName: string; aType: TSemType): TSymbol;
begin
  result := newSymbol (aName, MethodSym);
  result.qual := 'tobject.' + aName;
  result.stype := aType;
  result.context := objectType.scope;
  objectType.scope.add (result);
end;

procedure TSemantics.std (const aName: string; aKind: TSymbolKind);
var
  sym: TSymbol;
begin
  sym := newSymbol (aName, aKind);
  sym.context := std_scope;
  std_scope.add (sym);
end;

{ unit System (std.pas of the converter, Free Pascal) }
procedure TSemantics.declareStd;
const
  types: array [0..30] of string = ('boolean', 'bytebool', 'wordbool', 'longbool', 'char',
    'widechar', 'ansichar', 'shortint', 'smallint', 'integer', 'longint', 'int64', 'byte', 'word',
    'longword', 'cardinal', 'qword', 'real', 'single', 'double', 'extended', 'comp', 'currency',
    'shortstring', 'ansistring', 'widestring', 'unicodestring', 'pchar', 'pointer', 'text',
    'variant');
  consts: array [0..3] of string = ('true', 'false', 'maxint', 'maxlongint');
  procs: array [0..27] of string = ('write', 'writeln', 'read', 'readln', 'inc', 'dec', 'include',
    'exclude', 'new', 'dispose', 'getmem', 'freemem', 'fillchar', 'move', 'setlength', 'val', 'str',
    'insert', 'delete', 'assign', 'reset', 'rewrite', 'append', 'close', 'halt', 'exit', 'assert',
    'randomize');
  funcs: array [0..35] of string = ('addr', 'ptr', 'ord', 'chr', 'pred', 'succ', 'low', 'high', 'sizeof', 'length',
    'assigned', 'copy', 'pos', 'concat', 'abs', 'sqr', 'sqrt', 'odd', 'round', 'trunc', 'frac',
    'int', 'exp', 'ln', 'sin', 'cos', 'arctan', 'pi', 'upcase', 'random', 'paramcount', 'paramstr',
    'eof', 'eoln', 'break', 'continue');
var
  i: integer;
begin
  for i := 0 to High (types) do std (types [i], StdTypeSym);
  std ('sizeint', StdTypeSym);
  std ('ptrint', StdTypeSym);
  for i := 0 to High (consts) do std (consts [i], StdConstSym);
  for i := 0 to High (procs) do std (procs [i], StdProcSym);
  for i := 0 to High (funcs) do std (funcs [i], StdFuncSym);
  std ('tobject', StdTypeSym);
  std ('tclass', StdTypeSym);
end;

function TSemantics.lookup (const aName: string): TSymbol;
var
  i: integer;
begin
  result := nil;
  for i := High (display) downto 0 do
  begin
    result := display [i].find (aName);
    if result <> nil then exit;
  end;
end;

{ ---- declarations ---- }

procedure TSemantics.declGroup (group: TDeclGroup);
var
  i: integer;
begin
  if group = nil then exit;
  for i := 0 to High (group.items) do
    declSect (group.items [i]);
end;

procedure TSemantics.declSect (sect: TDeclSect);
var
  i, k: integer;
  vd: TVarDecl;
  fd: TFieldDecl;
  ld: TLabelDecl;
  lname: string;
begin
  if sect = nil then exit;
  if sect is TConstSect then
    for i := 0 to High (TConstSect (sect).items) do
      declare (TConstSect (sect).items [i], TConstSect (sect).items [i].name, ConstSym, TConstSect (sect).items [i].typ)
  else if sect is TTypeSect then
    for i := 0 to High (TTypeSect (sect).items) do
      declType (TTypeSect (sect).items [i])
  else if sect is TVarSect then
    for i := 0 to High (TVarSect (sect).items) do
    begin
      vd := TVarSect (sect).items [i];
      for k := 0 to High (vd.items) do
        declare (vd.items [k], vd.items [k].name, VarSym, vd.typ);
      declTypeBody (nil, vd.typ);   // anonymous enumeration: constants
    end
  else if sect is TLabelSect then
    for i := 0 to High (TLabelSect (sect).items) do
    begin
      ld := TLabelSect (sect).items [i];
      if ld.name = nil then continue;
      if ld.name.id <> '' then lname := ld.name.id else lname := ld.name.num;
      declare (ld, lname, LabelSym, nil);
    end
  else if sect is TFieldDecl then
  begin
    fd := TFieldDecl (sect);
    for k := 0 to High (fd.items) do
      declare (fd.items [k], fd.items [k].name, FieldSym, fd.typ);
  end
  else if sect is TPropertyDecl then
    declProperty (TPropertyDecl (sect))
  else if sect is TProcDecl then
    declProc (TProcDecl (sect), false);
end;

{ property (typeevl PropertyEval): without a type - from the parent class; default array property }
procedure TSemantics.declProperty (decl: TPropertyDecl);
var
  sym, base: TSymbol;
  i: integer;
begin
  sym := declare (decl, decl.name, PropertySym, decl.typ);
  if decl.typ = nil then
  begin
    base := nil;
    if top.up <> nil then base := top.up.find (decl.name);
    if (base <> nil) and (base.kind = PropertySym) then
      sym.typ := base.typ
    else if loading = 0 then
      addMismatch (decl, 'property does not exist in base class: ' + decl.name);
  end;
  if decl.a_def_array and (loading = 0) then
  begin
    if (decl.param_list = nil) or (Length (decl.param_list.items) = 0) then
      addMismatch (decl, 'default property without parameters: ' + decl.name);
    for i := 0 to top.list.Count - 1 do
      if (TSymbol (top.list [i]) <> sym) and (TSymbol (top.list [i]).kind = PropertySym) and
         (TSymbol (top.list [i]).decl is TPropertyDecl) and TPropertyDecl (TSymbol (top.list [i]).decl).a_def_array then
      begin
        addMismatch (decl, 'default property already defined: ' + decl.name);
        break;
      end;
  end;
end;

{ "TX = class;" (not "TX = class (TBase);" - a class without new members) }
function isForwardClass (t: TType): boolean;
begin
  result := (t is TClassType) and not TClassType (t).with_body and (TClassType (t).parent = nil) and
            (TClassType (t).ifc_list = nil);
end;

procedure TSemantics.declType (decl: TTypeDecl);
var
  sym, old: TSymbol;
begin
  // forward class "TX = class;" then the full declaration: one symbol
  old := top.findOwn (decl.name);
  if (old <> nil) and (old.kind = TypeSym) and isForwardClass (old.typ) then
  begin
    if isForwardClass (decl.typ) and (loading = 0) then
      addMismatch (decl, 'two forward class declarations: ' + decl.name);
    sym := old;
    sym.decl := decl;
    sym.typ := decl.typ;
    defs.AddOrSetValue (decl, sym);
  end
  else
  begin
    sym := declare (decl, decl.name, TypeSym, decl.typ);
    if isForwardClass (decl.typ) and (loading = 0) then
      forwards.Add (sym);
  end;
  declTypeBody (sym, decl.typ);
end;

{ inner declarations of a type: enum constants, record fields, class members }
procedure TSemantics.declTypeBody (sym: TSymbol; t: TType);
var
  i: integer;
  e: TEnumType;
  rec: TRecordType;
  cls: TClassType;
  parent: TSymbol;
  scope: TScope;
begin
  if t = nil then exit;
  if t is TEnumType then
  begin
    e := TEnumType (t);
    if e.elements <> nil then
      for i := 0 to High (e.elements.items) do
        declare (e.elements.items [i], e.elements.items [i].name, EnumConstSym, t);
  end
  else if t is TRecordType then
  begin
    rec := TRecordType (t);
    scope := newScope (sym);
    if sym <> nil then sym.scope := scope;
    typeScopes.AddOrSetValue (t, scope);
    push (scope);
    if rec.fields <> nil then
      for i := 0 to High (rec.fields.items) do
        declSect (rec.fields.items [i]);
    pop;
  end
  else if t is TClassType then
  begin
    cls := TClassType (t);
    if not cls.with_body then exit;   // forward declaration
    scope := newScope (sym);
    if sym <> nil then sym.scope := scope;
    typeScopes.AddOrSetValue (t, scope);
    if (cls.parent is TAliasType) and (TAliasType (cls.parent).alias_name <> nil) then
    begin
      parent := lookup (TAliasType (cls.parent).alias_name.id);
      if (parent <> nil) and (parent.scope <> nil) and (parent <> sym) then
        scope.up := parent.scope;
    end;
    push (scope);
    declMembers (cls.components);
    pop;
  end
  else if t is TInterfaceType then
  begin
    scope := newScope (sym);
    if sym <> nil then sym.scope := scope;
    typeScopes.AddOrSetValue (t, scope);
    push (scope);
    Inc (intfDepth);   // methods without implementation
    declMembers (TInterfaceType (t).components);
    Dec (intfDepth);
    pop;
  end;
end;

procedure TSemantics.declMembers (comps: TComponetsSect);
var
  i, k: integer;
  g: TDeclGroup;
begin
  if comps = nil then exit;
  for i := 0 to High (comps.items) do
  begin
    g := comps.items [i].members;
    if g = nil then continue;
    for k := 0 to High (g.items) do
      if g.items [k] is TProcDecl then
        declProc (TProcDecl (g.items [k]), true)
      else
        declSect (g.items [k]);
  end;
end;

procedure TSemantics.declParams (params: TParamSect);
var
  i, k: integer;
  item: TParamItem;
begin
  if params = nil then exit;
  for i := 0 to High (params.items) do
  begin
    item := params.items [i];
    for k := 0 to High (item.items) do
      declare (item.items [k], item.items [k].name, ParamSym, item.typ);
  end;
end;

{ text of a parameter type for comparing declarations: type name, string, file }
function typeText (t: TType): string;
var
  i: integer;
begin
  result := '';
  if t = nil then exit;
  if (t is TAliasType) and (TAliasType (t).alias_name <> nil) then
  begin
    result := LowerCase (TAliasType (t).alias_name.id);
    for i := 0 to High (TAliasType (t).alias_name.items) do
      result := result + '.' + LowerCase (TAliasType (t).alias_name.items [i].id);
  end
  else if t is TStringType then result := 'string'
  else if t is TFileType then result := 'file'
  else result := t.ClassName;
end;

{ signature of parameters: modes and types }
function paramSig (p: TParamSect): string;
var
  i, k: integer;
begin
  result := '';
  if p = nil then exit;
  for i := 0 to High (p.items) do
    for k := 0 to High (p.items [i].items) do
      result := result + IntToStr (ord (p.items [i].mode)) + ':' + typeText (p.items [i].typ) + ';';
end;

{ declevl CompareHead: the implementation repeats the heading of the declaration (parameters may be
  omitted) }
procedure TSemantics.compareHead (decl, impl: TProcDecl);
var
  differs: boolean;
begin
  if (loading > 0) or (decl = impl) then exit;
  differs := false;
  if (decl.style in [ProcedureStyle, FunctionStyle]) and (impl.style in [ProcedureStyle, FunctionStyle]) and
     (decl.style <> impl.style) then differs := true;
  if (paramSig (impl.param_list) <> '') and (paramSig (impl.param_list) <> paramSig (decl.param_list)) then
    differs := true;
  if (impl.answer <> nil) and (decl.answer <> nil) and (typeText (impl.answer) <> typeText (decl.answer)) then
    differs := true;
  if differs then
    addMismatch (impl, 'declaration of ' + procName (impl) + ' differs from previous declaration');
end;

{ declaration (without an implementation) for the implementation proc: among overloads by
  the parameters; an implementation without parameters belongs to a single declaration }
function matchDecl (first: TSymbol; proc: TProcDecl; kinds: TSymbolKindSet): TSymbol;
var
  c: TSymbol;
  sig: string;
begin
  result := nil;
  sig := paramSig (proc.param_list);
  c := first;
  while c <> nil do
  begin
    if (c.kind in kinds) and (c.decl is TProcDecl) and (c.decl <> proc) and (c.impl = nil) and
       (TProcDecl (c.decl).body = nil) then
      if (first.overload = nil) or (sig = '') or (paramSig (TProcDecl (c.decl).param_list) = sig) then
      begin
        result := c;
        exit;
      end;
    c := c.overload;
  end;
end;

{ procedure, function or method; inClass - declaration inside a class }
procedure TSemantics.declProc (proc: TProcDecl; inClass: boolean);
var
  sym, cls, old: TSymbol;
  name: string;
  scope: TScope;
  kind: TSymbolKind;
  params: TParamSect;
begin
  name := procName (proc);
  if name = '' then exit;
  if inClass then kind := MethodSym
  else if proc.answer <> nil then kind := FuncSym
  else kind := ProcSym;

  cls := nil;
  sym := nil;
  if (proc.proc_name <> nil) and (Length (proc.proc_name.items) > 0) then
  begin
    // method implementation TFoo.Bar: declared in the class (overloads: by the parameters)
    cls := lookup (proc.proc_name.id);
    if (cls <> nil) and (cls.scope <> nil) then
      sym := matchDecl (cls.scope.findOwn (name), proc, [MethodSym]);
    if (loading = 0) and (sym = nil) then
      // declevl SearchClass, SubrDeclEval
      if (cls = nil) or (cls.kind <> TypeSym) or not (cls.typ is TClassType) then
        addMismatch (proc, 'class type expected: ' + proc.proc_name.id)
      else if (cls.scope <> nil) and (cls.scope.findOwn (name) = nil) then
        addMismatch (proc, 'undeclared method: ' + proc.proc_name.id + '.' + name)
      else
        addMismatch (proc, 'method ' + proc.proc_name.id + '.' + name + ' differs from its declaration');
    if sym = nil then
      sym := declare (proc, proc.proc_name.id + '.' + name, MethodSym, proc.answer)
    else
    begin
      sym.impl := proc;
      defs.AddOrSetValue (proc, sym);
      compareHead (TProcDecl (sym.decl), proc);
    end;
  end
  else
  begin
    // forward or interface declaration followed by the implementation: one symbol
    old := top.findOwn (name);
    sym := nil;
    if not inClass and (proc.body <> nil) then sym := matchDecl (old, proc, [ProcSym, FuncSym]);
    if sym <> nil then
    begin
      sym.impl := proc;
      defs.AddOrSetValue (proc, sym);
      compareHead (TProcDecl (sym.decl), proc);
    end
    else
    begin
      sym := declare (proc, name, kind, proc.answer);
      if (loading = 0) and (intfDepth = 0) and (proc.a_forward or inClass or (proc.body = nil) and not proc.a_external) then
        forwards.Add (sym);
      // overloaded procedure or method: chain of the symbols of the same name
      if (old <> nil) and (old.kind in [ProcSym, FuncSym, MethodSym]) and (old <> sym) then
      begin
        while old.overload <> nil do old := old.overload;
        old.overload := sym;
      end;
    end;
  end;

  // declevl SubrBody: function without result type
  if (loading = 0) and (proc.style = FunctionStyle) and (proc.answer = nil) and
     not ((sym.decl is TProcDecl) and (TProcDecl (sym.decl).answer <> nil)) then
    addMismatch (proc, 'function without result type: ' + name);

  // own scope: parameters (from the declaration, if the implementation omits them), result,
  // local declarations
  scope := newScope (sym);
  if sym.scope = nil then sym.scope := scope;
  procScopes.AddOrSetValue (proc, scope);
  if (cls <> nil) and (cls.scope <> nil) then procClass.AddOrSetValue (proc, cls.scope);
  push (scope);
  params := proc.param_list;
  if ((params = nil) or (Length (params.items) = 0)) and (sym.decl is TProcDecl) and (sym.decl <> proc) then
    params := TProcDecl (sym.decl).param_list;
  declParams (params);
  if proc.answer <> nil then
    declare (nil, 'result', ResultSym, proc.answer)
  else if (sym.decl is TProcDecl) and (TProcDecl (sym.decl).answer <> nil) then
    declare (nil, 'result', ResultSym, TProcDecl (sym.decl).answer);
  if cls <> nil then declare (nil, 'self', SelfSym, nil).link := cls;
  declGroup (proc.local);
  pop;
end;

{ ---- names ---- }

procedure TSemantics.resolveName (node: CmmBasic; const aName: string);
var
  sym: TSymbol;
  n: integer;
begin
  if aName = '' then exit;
  sym := lookup (aName);
  if sym <> nil then
    refs.AddOrSetValue (node, sym)
  else if loading = 0 then
  begin
    n := Length (unresolved);
    SetLength (unresolved, n + 1);
    unresolved [n].node := node;
    unresolved [n].name := aName;
    unresolved [n].inWith := withDepth > 0;
  end;
end;

procedure TSemantics.resolveProc (proc: TProcDecl);
var
  scope, clsScope: TScope;
  pushed: integer;
begin
  pushed := 0;
  if procClass.TryGetValue (proc, clsScope) then
  begin
    push (clsScope);
    Inc (pushed);
  end;
  if procScopes.TryGetValue (proc, scope) then
  begin
    push (scope);
    Inc (pushed);
  end;
  resolveNode (proc.param_list);
  resolveNode (proc.answer);
  resolveNode (proc.local);
  resolveNode (proc.body);
  while pushed > 0 do
  begin
    pop;
    Dec (pushed);
  end;
end;

procedure TSemantics.resolveNode (node: CmmBasic);
var
  w: TWithStat;
  on_item: TOnItem;
  scope: TScope;
  i, n, pushed: integer;
  t: TSemType;
begin
  if node = nil then exit;
  if node is TProcDecl then
    resolveProc (TProcDecl (node))
  else if node is TIdentExpr then
  begin
    resolveName (node, TIdentExpr (node).name);
    exprType (TExpr (node));
  end
  else if node is TDirectiveExpr then
  begin
    resolveName (node, directiveName (TDirectiveExpr (node)));
    exprType (TExpr (node));
  end
  else if node is TAliasType then
  begin
    if TAliasType (node).alias_name <> nil then
      resolveName (node, TAliasType (node).alias_name.id);
    typeOf (TType (node));   // type identifier expected
  end
  else if node is TFieldExpr then
  begin
    resolveNode (TFieldExpr (node).param);
    exprType (TExpr (node));   // the field name by the type of the expression (fieldType)
  end
  else if ((node is TClassType) or (node is TInterfaceType) or (node is TRecordType)) and
          typeScopes.TryGetValue (node, scope) then
  begin
    // members: names of property read / write in the scope of the class
    push (scope);
    walk (self, node);
    pop;
    typeOf (TType (node));   // parent class, interfaces
    if node is TClassType then checkProperties (TClassType (node).components, scope);
  end
  else if node is TEnumType then
    // declarations only
  else if node is TWithStat then
  begin
    // with r, obj do ... : scopes of the record and class types
    w := TWithStat (node);
    resolveNode (w.with_list);
    pushed := 0;
    if w.with_list <> nil then
      for i := 0 to High (w.with_list.items) do
      begin
        t := exprType (w.with_list.items [i].expr);
        if (t.tag = PointerTyp) and (t.elem <> nil) then t := t.elem;   // with p^ ... ; p: extended syntax
        if not (t.base.tag in [UnknownTyp, RecordTyp, ClassTyp, InterfaceTyp]) and (loading = 0) then
          addMismatch (w.with_list.items [i], 'record, object or class type required in with: ' + t.describe);
        if t.scope <> nil then
        begin
          push (t.scope);
          Inc (pushed);
        end;
      end;
    Inc (withDepth);
    resolveNode (w.body_stat);
    Dec (withDepth);
    while pushed > 0 do
    begin
      pop;
      Dec (pushed);
    end;
  end
  else if node is TOnItem then
  begin
    // on E: Exception do ...  - E is a variable of the handler
    on_item := TOnItem (node);
    resolveNode (on_item.on_type);
    t := typeOf (on_item.on_type).base;
    if (on_item.on_type <> nil) and not (t.tag in [UnknownTyp, ClassTyp]) and (loading = 0) then
      addMismatch (on_item, 'class type expected in on: ' + t.describe);
    scope := newScope (nil);
    push (scope);
    if on_item.on_ident <> '' then declare (on_item, on_item.on_ident, VarSym, on_item.on_type);
    resolveNode (on_item.body_stat);
    pop;
  end
  else if (node is TSuperExpr) or (node is TLabelIdent) then
    // inherited name: a method of the parent class; labels
  else
  begin
    walk (self, node);
    if node is TExpr then
      exprType (TExpr (node))
    else if node is TAssignStat then
    begin
      n := Length (mismatches);
      checkStat (node);   // left side
      if n = Length (mismatches) then
        checkAssign (node, exprType (TAssignStat (node).left_expr), exprType (TAssignStat (node).right_expr),
                     TAssignStat (node).right_expr);
    end
    else if node is TCallStat then
      checkBareCall (TCallStat (node))
    else
      checkStat (node);
  end;
end;

{ property read / write: a field or a method of the class (typeevl ModifyAccess) }
procedure TSemantics.checkProperties (comps: TComponetsSect; scope: TScope);
var
  i, k: integer;
  g: TDeclGroup;
  pd: TPropertyDecl;

  procedure check (e: TExpr);
  var
    sym: TSymbol;
  begin
    if e = nil then exit;
    if not ((e is TIdentExpr) or (e is TFieldExpr)) then
    begin
      addMismatch (e, 'invalid property read / write');
      exit;
    end;
    sym := nil;
    refs.TryGetValue (e, sym);
    if (sym <> nil) and not (sym.kind in [FieldSym, MethodSym, VarSym, PropertySym]) then
      addMismatch (e, 'invalid property read / write: ' + sym.name);
  end;

begin
  if (comps = nil) or (loading > 0) then exit;
  for i := 0 to High (comps.items) do
  begin
    g := comps.items [i].members;
    if g = nil then continue;
    for k := 0 to High (g.items) do
      if g.items [k] is TPropertyDecl then
      begin
        pd := TPropertyDecl (g.items [k]);
        check (pd.a_read);
        check (pd.a_write);
      end;
  end;
end;

{ call statement without parentheses: "Foo;", "obj.Bar;" - procedure without arguments }
procedure TSemantics.checkBareCall (st: TCallStat);
var
  sym: TSymbol;
  e: TExpr;
  msg: string;
begin
  e := st.call_expr;
  if loading > 0 then exit;
  if (e is TCallExpr) or (e is TSuperExpr) or (e = nil) then exit;
  if not ((e is TIdentExpr) or (e is TFieldExpr) or (e is TDirectiveExpr)) then
  begin
    // statevl CallEval: "x + 1;", "5;"
    if not (e is TDerefExpr) and not (e is TIndexExpr) then addMismatch (st, 'procedure call expected');
    exit;
  end;
  sym := nil;
  refs.TryGetValue (e, sym);
  if sym = nil then exit;
  if sym.kind = StdProcSym then
  begin
    msg := checkStd (sym.name, nil);
    if msg <> '' then addMismatch (st, msg + ' (' + sym.name + ')');
  end
  else if (sym.kind in [ProcSym, FuncSym, MethodSym]) and (sym.decl is TProcDecl) then
    checkCall (st, e, nil, exprType (e), sym)
  else if (sym.kind in [VarSym, ParamSym, FieldSym, ConstSym, EnumConstSym, TypeSym, StdTypeSym,
                        StdConstSym, ResultSym, ModuleSym, LabelSym]) and
          not (exprType (e).base.tag in [UnknownTyp, ProcTyp, VariantTyp]) then
    addMismatch (st, 'procedure call expected: ' + sym.name);
end;

procedure TSemantics.checkCond (node: CmmBasic; e: TExpr; const what: string);
var
  t: TSemType;
begin
  if e = nil then exit;
  t := exprType (e).base;
  if not (t.tag in [UnknownTyp, BooleanTyp, VariantTyp]) then
    addMismatch (node, 'boolean expression expected in ' + what + ': ' + t.describe);
end;

{ statements (statevl: IfEval, WhileEval, RepeatEval, CaseEval, ForEval, RaiseEval, AssignEval) }
procedure TSemantics.checkStat (node: CmmBasic);
const
  ordinal = [UnknownTyp, BooleanTyp, CharTyp, EnumTyp, IntegerTyp];
var
  t, l: TSemType;
  cs: TCaseStat;
  fs: TForStat;
  i, k: integer;
  item: TElemItem;
  sym: TSymbol;
  e: TExpr;
begin
  if loading > 0 then exit;
  if node is TIfStat then
    checkCond (node, TIfStat (node).cond_expr, 'if')
  else if node is TWhileStat then
    checkCond (node, TWhileStat (node).cond_expr, 'while')
  else if node is TRepeatStat then
    checkCond (node, TRepeatStat (node).until_expr, 'until')
  else if node is TCaseStat then
  begin
    // selector: ordinal (or string, Free Pascal); labels assignable to the selector
    cs := TCaseStat (node);
    t := exprType (cs.case_expr).base;
    if not (t.tag in ordinal + [StringTyp, VariantTyp]) then
      addMismatch (node, 'ordinal expression expected in case: ' + t.describe)
    else if cs.case_list <> nil then
      for i := 0 to High (cs.case_list.items) do
        if cs.case_list.items [i].sel_list <> nil then
          for k := 0 to High (cs.case_list.items [i].sel_list.items) do
          begin
            item := cs.case_list.items [i].sel_list.items [k];
            l := exprType (item.low);
            if not compatible (t, l) then
              addMismatch (item, 'case label ' + l.describe + ' for selector ' + t.describe)
            else if (item.high <> nil) and not compatible (t, exprType (item.high)) then
              addMismatch (item, 'case label ' + exprType (item.high).describe + ' for selector ' + t.describe);
          end;
  end
  else if node is TForStat then
  begin
    // control variable: ordinal; bounds assignable to it
    fs := TForStat (node);
    t := exprType (fs.var_expr);
    if not (t.base.tag in ordinal) then
      addMismatch (node, 'ordinal control variable expected in for: ' + t.describe)
    else
    begin
      l := exprType (fs.from_expr);
      if not compatible (t, l) then addMismatch (node, 'for: cannot assign ' + l.describe + ' to ' + t.describe);
      l := exprType (fs.to_expr);
      if not compatible (t, l) then addMismatch (node, 'for: cannot assign ' + l.describe + ' to ' + t.describe);
    end;
  end
  else if node is TRaiseStat then
  begin
    t := exprType (TRaiseStat (node).raise_expr).base;
    if (TRaiseStat (node).raise_expr <> nil) and not (t.tag in [UnknownTyp, ClassTyp]) then
      addMismatch (node, 'class expected in raise: ' + t.describe);
  end
  else if node is TAssignStat then
  begin
    // left side: not a constant, type, procedure or literal
    e := TAssignStat (node).left_expr;
    sym := nil;
    if (e is TIdentExpr) or (e is TFieldExpr) then refs.TryGetValue (e, sym);
    if (sym <> nil) and (sym.kind in [ConstSym, EnumConstSym, TypeSym, StdTypeSym, StdConstSym,
                                      ProcSym, StdProcSym, StdFuncSym, ModuleSym, LabelSym]) then
      addMismatch (node, 'cannot assign to ' + sym.kindName + ' ' + sym.name)
    else if (e is TIntValueExpr) or (e is TFltValueExpr) or (e is TStrValueExpr) or (e is TNilExpr) or
            (e is TTermExpr) or (e is TSimpleExpr) or (e is TCompleteExpr) then
      addMismatch (node, 'variable expected on the left side');
  end;
end;

{ unit from uses: <searchDir><name>.pas, declarations of its interface (with its own used
  units); nil - not found (Free Pascal units SysUtils, Classes ...) }
function TSemantics.loadUnit (const aName: string): TSymbol;
var
  i: integer;
  fileName: string;
  p: Parser;
  tree: TModule;
  saved: array of TScope;
begin
  result := nil;
  i := units.IndexOf (aName);
  if i >= 0 then
  begin
    result := TSymbol (units.Objects [i]);
    exit;
  end;
  units.AddObject (aName, nil);   // also against cycles
  fileName := searchDir + LowerCase (aName) + '.pas';
  if not FileExists (fileName) then fileName := searchDir + aName + '.pas';
  if not FileExists (fileName) then exit;
  tree := nil;
  p := Parser.Create;
  try
    try
      p.openFile (fileName);
      p.nextToken;
      tree := p.parse_module_decl;
    except
      tree := nil;
    end;
  finally
    p.Free;
  end;
  if not (tree is TUnitModule) then exit;

  result := newSymbol (aName, ModuleSym);
  result.decl := tree;
  result.scope := newScope (result);
  units.Objects [units.IndexOf (aName)] := result;

  // declarations of the interface: display std, its used units, the unit
  saved := Copy (display);
  SetLength (display, 0);
  push (std_scope);
  pushImports (TUnitModule (tree).intf_imports);
  push (result.scope);
  Inc (loading);
  declGroup (TUnitModule (tree).intf_decl);
  resolveNode (TUnitModule (tree).intf_decl);   // type names of the interface (types of its symbols)
  Dec (loading);
  display := saved;
end;

procedure TSemantics.pushImports (imports: TImportSect);
var
  i: integer;
  u: TSymbol;
begin
  if imports = nil then exit;
  for i := 0 to High (imports.items) do
  begin
    u := loadUnit (imports.items [i].name);
    if u <> nil then
    begin
      defs.AddOrSetValue (imports.items [i], u);
      push (u.scope);
    end;
  end;
end;

procedure TSemantics.analyze (m: TModule);
var
  name: string;
begin
  if m = nil then exit;
  SetLength (display, 0);
  push (std_scope);
  if m is TUnitModule then
  begin
    pushImports (TUnitModule (m).intf_imports);
    pushImports (TUnitModule (m).impl_imports);
  end
  else if m is TProgramModule then
    pushImports (TProgramModule (m).impl_imports)
  else if m is TLibraryModule then
    pushImports (TLibraryModule (m).impl_imports);
  name := moduleName (m);
  module := newSymbol (name, ModuleSym);
  module.decl := m;
  module.scope := newScope (module);
  defs.AddOrSetValue (m, module);
  push (module.scope);

  // declarations
  if m is TUnitModule then
  begin
    declGroup (TUnitModule (m).intf_decl);
    declGroup (TUnitModule (m).impl_decl);
  end
  else if m is TProgramModule then
    declGroup (TProgramModule (m).impl_decl)
  else if m is TLibraryModule then
    declGroup (TLibraryModule (m).impl_decl);

  // names
  if m is TUnitModule then
  begin
    resolveNode (TUnitModule (m).intf_decl);
    resolveNode (TUnitModule (m).impl_decl);
    resolveNode (TUnitModule (m).init);
    resolveNode (TUnitModule (m).finish);
  end
  else if m is TProgramModule then
  begin
    resolveNode (TProgramModule (m).impl_decl);
    resolveNode (TProgramModule (m).init);
  end
  else if m is TLibraryModule then
  begin
    resolveNode (TLibraryModule (m).impl_decl);
    resolveNode (TLibraryModule (m).init);
  end;
  SetLength (display, 0);
  checkForwards;
end;

{ forward classes completed, forward procedures and methods implemented (typeevl ClsEval_Forward;
  Free Pascal: forward declaration not solved) }
procedure TSemantics.checkForwards;
var
  i: integer;
  sym: TSymbol;
  proc: TProcDecl;
begin
  for i := 0 to forwards.Count - 1 do
  begin
    sym := TSymbol (forwards [i]);
    if sym.kind = TypeSym then
    begin
      if isForwardClass (sym.typ) then
        addMismatch (sym.decl, 'incomplete class declaration: ' + sym.name);
    end
    else if (sym.decl is TProcDecl) and (sym.impl = nil) then
    begin
      proc := TProcDecl (sym.decl);
      if not (proc.a_abstract or proc.a_external or proc.external_spec) and (proc.body = nil) then
        addMismatch (proc, 'forward declaration not solved: ' + sym.qual);
    end;
  end;
end;

{ ==== types (typeevl, exprevl) ==== }

{ symbol of a type name (TAliasType): resolved in the pass of names, Unit.Type }
function TSemantics.typeOfName (t: TAliasType): TSymbol;
var
  qn: TQualName;
  i: integer;
begin
  result := nil;
  if not refs.TryGetValue (t, result) then
    if t.alias_name <> nil then result := lookup (t.alias_name.id);
  qn := t.alias_name;
  if (result <> nil) and (result.kind = ModuleSym) and (qn <> nil) then
    for i := 0 to High (qn.items) do
      if (result <> nil) and (result.scope <> nil) then
        result := result.scope.findOwn (qn.items [i].id);
end;

function TSemantics.typeOf (t: TType): TSemType;
var
  sym: TSymbol;
  arr: TArrayType;
  inner, outer: TSemType;
  i, k: integer;
  scope: TScope;
begin
  result := unknownType;
  if t = nil then exit;
  if typeNodes.TryGetValue (t, result) then exit;
  result := unknownType;
  if t is TAliasType then
  begin
    sym := typeOfName (TAliasType (t));
    if sym <> nil then
      if sym.kind in [TypeSym, StdTypeSym] then result := typeOfSym (sym)
      else if (loading = 0) and (sym.kind <> ModuleSym) then
        addMismatch (t, 'type identifier expected: ' + sym.name);
    typeNodes.AddOrSetValue (t, result);
    exit;
  end;
  if t is TStringType then result := strType
  else if t is TFileType then
  begin
    result := newType (FileTyp, '');
    typeNodes.AddOrSetValue (t, result);
    result.elem := typeOf (TFileType (t).elem);
  end
  else if t is TEnumType then result := newType (EnumTyp, '')
  else if t is TSubrangeType then
  begin
    result := newType (SubrangeTyp, '');
    typeNodes.AddOrSetValue (t, result);
    result.elem := exprType (TSubrangeType (t).low).base;
  end
  else if t is TArrayType then
  begin
    // array [a, b] of T = array [a] of array [b] of T
    arr := TArrayType (t);
    outer := newType (ArrayTyp, '');
    typeNodes.AddOrSetValue (t, outer);
    result := outer;
    if (arr.index_list = nil) or (Length (arr.index_list.items) = 0) then
    begin
      outer.dynamic := true;
      outer.elem := typeOf (arr.elem);
    end
    else
    begin
      inner := outer;
      k := High (arr.index_list.items);
      for i := 0 to k do
      begin
        inner.index := typeOf (arr.index_list.items [i].index);
        if i < k then
        begin
          inner.elem := newType (ArrayTyp, '');
          inner := inner.elem;
        end
        else
          inner.elem := typeOf (arr.elem);
      end;
    end;
    exit;
  end
  else if t is TRecordType then
  begin
    result := newType (RecordTyp, '');
    if typeScopes.TryGetValue (t, scope) then result.scope := scope;
  end
  else if t is TClassType then
  begin
    result := newType (ClassTyp, '');
    typeNodes.AddOrSetValue (t, result);
    if typeScopes.TryGetValue (t, scope) then result.scope := scope;
    if TClassType (t).parent <> nil then result.parent := typeOf (TClassType (t).parent)
    else if result <> objectType then result.parent := objectType;
    addIfcs (result, TClassType (t).ifc_list);
    // typeevl ToClass, ToInterface
    if (loading = 0) and (result.parent <> nil) and not (result.parent.tag in [UnknownTyp, ClassTyp, InterfaceTyp]) then
      addMismatch (t, 'class type required: ' + result.parent.describe);
    for i := 0 to High (result.ifcs) do
      if (loading = 0) and not (result.ifcs [i].tag in [UnknownTyp, InterfaceTyp]) then
        addMismatch (t, 'interface type required: ' + result.ifcs [i].describe);
    exit;
  end
  else if t is TInterfaceType then
  begin
    result := newType (InterfaceTyp, '');
    typeNodes.AddOrSetValue (t, result);
    if typeScopes.TryGetValue (t, scope) then result.scope := scope;
    addIfcs (result, TInterfaceType (t).ifc_list);
    exit;
  end
  else if t is TPointerType then
  begin
    result := newType (PointerTyp, '');
    typeNodes.AddOrSetValue (t, result);   // before the element: ^TNode in TNode
    result.elem := typeOf (TPointerType (t).elem);
    exit;
  end
  else if t is TSetType then
  begin
    result := newType (SetTyp, '');
    typeNodes.AddOrSetValue (t, result);
    result.elem := typeOf (TSetType (t).elem);
    exit;
  end
  else if t is TClassOfType then
  begin
    result := newType (ClassOfTyp, '');
    typeNodes.AddOrSetValue (t, result);
    result.elem := typeOf (TClassOfType (t).elem);
    exit;
  end
  else if t is TProcType then
  begin
    result := newType (ProcTyp, '');
    typeNodes.AddOrSetValue (t, result);
    if TProcType (t).answer <> nil then result.answer := typeOf (TProcType (t).answer);
    result.params := TProcType (t).param_list;
    result.ofObject := TProcType (t).of_object;
    exit;
  end;
  typeNodes.AddOrSetValue (t, result);
end;

function TSemantics.typeOfSym (sym: TSymbol): TSemType;
var
  i: integer;
  t: TSemType;
begin
  result := unknownType;
  if sym = nil then exit;
  if sym.stype <> nil then
  begin
    result := sym.stype;
    exit;
  end;
  sym.stype := unknownType;   // recursion (constant defined by itself ...)
  case sym.kind of
    TypeSym:
      begin
        t := typeOf (sym.typ);
        if (t.name = '') and (t.tag <> UnknownTyp) and (t <> strType) then t.name := sym.name;
        result := t;
      end;
    StdTypeSym:
      begin
        i := stdTypes.IndexOf (sym.name);
        if i >= 0 then result := TSemType (stdTypes.Objects [i]);
      end;
    ConstSym:
      if sym.typ <> nil then result := typeOf (sym.typ)
      else if sym.decl is TConstDecl then result := exprType (TConstDecl (sym.decl).val);
    StdConstSym:
      if (sym.name = 'true') or (sym.name = 'false') then result := boolType
      else result := intType;
    EnumConstSym, VarSym, ParamSym, FieldSym, PropertySym, ResultSym:
      result := typeOf (sym.typ);
    FuncSym, MethodSym:
      if sym.typ <> nil then result := typeOf (sym.typ)
      else result := voidType;
    ProcSym, StdProcSym:
      result := voidType;
    SelfSym:
      result := typeOfSym (sym.link);
  end;
  sym.stype := result;
end;

{ type of a name used as a value: a type name is TypeTyp (cast, TFoo.Create) }
function TSemantics.valueType (sym: TSymbol): TSemType;
var
  t: TSemType;
begin
  result := unknownType;
  if sym = nil then exit;
  if sym.kind in [TypeSym, StdTypeSym] then
  begin
    t := typeOfSym (sym);
    result := newType (TypeTyp, '');
    result.elem := t;
  end
  else if sym.kind in [ModuleSym, StdFuncSym, LabelSym] then
    result := unknownType
  else
    result := typeOfSym (sym);
end;

function isNumber (t: TSemType): boolean;
begin
  result := t.base.tag in [IntegerTyp, RealTyp];
end;

function TSemantics.binaryType (fce: TExprKind; l, r: TSemType): TSemType;
var
  lt, rt: TTypeTag;
begin
  l := l.base;
  r := r.base;
  lt := l.tag;
  rt := r.tag;
  result := unknownType;
  case fce of
    EqExp, NeExp, LtExp, GtExp, LeExp, GeExp, InExp, IsExp:
      result := boolType;
    AsExp:
      if (rt = TypeTyp) and (r.elem <> nil) then result := r.elem;
    RDivExp:
      result := realType;
    DivExp, ModExp, ShlExp, ShrExp:
      result := intType;
    AndExp, OrExp, XorExp:
      if lt = BooleanTyp then result := boolType
      else if lt = IntegerTyp then result := intType
      else if lt = UnknownTyp then result := unknownType
      else result := boolType;
    AddExp, SubExp, MulExp:
      if (lt = UnknownTyp) or (rt = UnknownTyp) then result := unknownType
      else if (fce = AddExp) and ((lt in [StringTyp, CharTyp]) or (rt in [StringTyp, CharTyp])) then
        result := strType
      else if lt = SetTyp then result := l
      else if rt = SetTyp then result := r
      else if (lt = RealTyp) or (rt = RealTyp) then result := realType
      else if (lt = PointerTyp) and (rt = PointerTyp) then result := intType
      else if lt = PointerTyp then result := l
      else if (lt = IntegerTyp) and (rt = IntegerTyp) then
      begin
        if l.name = r.name then result := l else result := intType;
      end
      else if lt = VariantTyp then result := variantType
      else result := intType;
  end;
end;

{ standard functions (exprevl: OrdEval, PredSuccEval, LowHighEval, LengthEval ...) }
function TSemantics.stdFuncType (const aName: string; call: TCallExpr): TSemType;
var
  arg: TSemType;
begin
  arg := unknownType;
  if (call <> nil) and (call.list <> nil) and (Length (call.list.items) > 0) then
    arg := exprType (call.list.items [0].value);
  if (aName = 'ord') or (aName = 'sizeof') or (aName = 'length') or (aName = 'pos') or
     (aName = 'round') or (aName = 'trunc') or (aName = 'paramcount') then
    result := intType
  else if (aName = 'chr') or (aName = 'upcase') then
    result := charType
  else if (aName = 'pred') or (aName = 'succ') or (aName = 'abs') or (aName = 'sqr') then
    result := arg
  else if (aName = 'low') or (aName = 'high') then
  begin
    if arg.tag = TypeTyp then arg := arg.elem;
    if arg = nil then arg := unknownType;
    if arg.tag = ArrayTyp then
    begin
      if arg.dynamic or (arg.index = nil) then result := intType else result := arg.index.base;
    end
    else if arg.tag = StringTyp then result := intType
    else result := arg;
  end
  else if (aName = 'sqrt') or (aName = 'sin') or (aName = 'cos') or (aName = 'exp') or
          (aName = 'ln') or (aName = 'arctan') or (aName = 'frac') or (aName = 'int') or
          (aName = 'pi') then
    result := realType
  else if (aName = 'copy') and (arg.base.tag = ArrayTyp) then
    result := arg                 // copy of a dynamic array (CopyEval)
  else if (aName = 'copy') or (aName = 'concat') or (aName = 'paramstr') then
    result := strType
  else if (aName = 'assigned') or (aName = 'odd') or (aName = 'eof') or (aName = 'eoln') then
    result := boolType
  else if (aName = 'addr') or (aName = 'ptr') then
    result := ptrType
  else if aName = 'random' then
  begin
    if arg.tag = UnknownTyp then result := realType else result := intType;
  end
  else
    result := voidType;   // break, continue
end;

function TSemantics.callType (call: TCallExpr): TSemType;
var
  sym: TSymbol;
  f: TSemType;
  n: integer;
  msg: string;
begin
  result := unknownType;
  f := exprType (call.func);
  sym := nil;
  refs.TryGetValue (call.func, sym);
  n := 0;
  if call.list <> nil then n := Length (call.list.items);
  if sym <> nil then
  begin
    if sym.kind in [StdFuncSym, StdProcSym] then
    begin
      if sym.kind = StdFuncSym then result := stdFuncType (sym.name, call) else result := voidType;
      if loading = 0 then
      begin
        msg := checkStd (sym.name, call.list);
        if msg <> '' then addMismatch (call, msg + ' (' + sym.name + ')');
      end;
    end
    else if sym.kind in [TypeSym, StdTypeSym] then
    begin
      result := typeOfSym (sym);    // type cast T (x)
      if (n <> 1) and (loading = 0) then addMismatch (call, 'typecast requires one parameter');
    end
    else if (sym.kind in [ProcSym, FuncSym, MethodSym]) and (sym.decl is TProcDecl) then
      result := checkCall (call, call.func, call.list, f, sym)
    else if f.tag = ProcTyp then
    begin
      result := f.answer;           // procedure variable
      if (f.params <> nil) and (loading = 0) and not testArgs (f.params, call.list, msg) then
        addMismatch (call, msg);
    end
    else if (sym.kind in [VarSym, ParamSym, FieldSym, ConstSym, EnumConstSym]) and
            not (f.base.tag in [UnknownTyp, VariantTyp, PointerTyp]) then
    begin
      if loading = 0 then addMismatch (call, 'procedure, function or typecast expected: ' + sym.name);
    end
    else
      result := f;                 // function: its result
  end
  else if f.tag = TypeTyp then
    result := f.elem
  else if f.tag = ProcTyp then
    result := f.answer
  else
    result := f;
  if result = nil then result := unknownType;
end;

function TSemantics.indexType (e: TIndexExpr): TSemType;
var
  t: TSemType;
  i, n: integer;
  prop: TSymbol;
  k: integer;
begin
  t := exprType (e.left);
  n := 1;
  if e.list <> nil then n := Length (e.list.items);
  for i := 1 to n do
  begin
    t := t.base;
    if t.tag = ArrayTyp then t := t.elem
    else if t.tag = StringTyp then t := charType
    else if (t.tag = PointerTyp) and (t.elem <> nil) then t := t.elem
    else if (t.tag in [ClassTyp, InterfaceTyp]) and (t.scope <> nil) then
    begin
      // default array property: property Items [i: integer]: T ... ; default;
      prop := nil;
      for k := 0 to t.scope.list.Count - 1 do
        if (TSymbol (t.scope.list [k]).kind = PropertySym) and
           (TSymbol (t.scope.list [k]).decl is TPropertyDecl) and
           TPropertyDecl (TSymbol (t.scope.list [k]).decl).a_def_array then
          prop := TSymbol (t.scope.list [k]);
      if prop <> nil then t := typeOfSym (prop) else t := unknownType;
      break;
    end
    else if t.tag = VariantTyp then t := variantType
    else t := unknownType;
    if t = nil then t := unknownType;
  end;
  result := t;
end;

{ a.b: field, method or property of a record, class or interface; name in a unit }
function TSemantics.fieldType (e: TFieldExpr): TSemType;
var
  t, recv: TSemType;   // recv: type of the object (constructor result)
  owner, sym: TSymbol;
  n: integer;
begin
  result := unknownType;
  sym := nil;
  owner := nil;
  t := nil;
  recv := nil;
  refs.TryGetValue (e.param, owner);
  if (owner <> nil) and (owner.kind = ModuleSym) then
  begin
    if owner.scope <> nil then sym := owner.scope.findOwn (e.name);
  end
  else
  begin
    t := exprType (e.param);
    if (t.tag = TypeTyp) and (t.elem <> nil) then t := t.elem;           // TFoo.Create
    if (t.tag = ClassOfTyp) and (t.elem <> nil) then t := t.elem;
    if (t.tag = PointerTyp) and (t.elem <> nil) then t := t.elem;        // p.x: extended syntax
    if t.tag = UnknownTyp then exit;
    recv := t;
    if t.scope <> nil then sym := t.scope.find (e.name);
    if (sym = nil) and (t.tag = ClassTyp) and (t.scope <> nil) then
    begin
      // the method may be from a parent class of another unit: try the parent types
      while (sym = nil) and (t.parent <> nil) and (t.parent <> t) do
      begin
        t := t.parent;
        if t.scope <> nil then sym := t.scope.find (e.name);
      end;
    end;
  end;
  if sym <> nil then
  begin
    refs.AddOrSetValue (e, sym);
    result := valueType (sym);
    // constructor TFoo.Create (also inherited): an object of the class it is called for
    if (sym = objectCreate) or ((sym.kind = MethodSym) and (sym.decl is TProcDecl) and
       (TProcDecl (sym.decl).style = ConstructorStyle)) then
      if (recv <> nil) and (recv.tag = ClassTyp) then result := recv else result := unknownType;
  end
  else if loading = 0 then
  begin
    n := Length (unresolved);
    SetLength (unresolved, n + 1);
    unresolved [n].node := e;
    unresolved [n].name := '.' + e.name;
    unresolved [n].inWith := false;
  end;
end;

function TSemantics.exprType (e: TExpr): TSemType;
var
  sym: TSymbol;
  t, lt, rt: TSemType;
  s: string;
begin
  result := unknownType;
  if e = nil then exit;
  if exprTypes.TryGetValue (e, result) then exit;
  result := unknownType;
  if e is TIntValueExpr then result := intType
  else if e is TFltValueExpr then result := realType
  else if e is TStrValueExpr then
  begin
    s := TStrValueExpr (e).value;
    if (Length (s) > 0) and (s [1] = '#') then result := charType
    else if (Length (s) = 3) or (s = '''''''''') then result := charType   // 'a', ''''
    else result := strType;
  end
  else if e is TCtrlCharExpr then result := charType
  else if e is TNilExpr then result := nilType
  else if (e is TIdentExpr) or (e is TDirectiveExpr) then
  begin
    sym := nil;
    refs.TryGetValue (e, sym);
    result := valueType (sym);
  end
  else if e is TStructExpr then
  begin
    if (TStructExpr (e).value <> nil) and (Length (TStructExpr (e).items) = 0) then
      result := exprType (TStructExpr (e).value);
  end
  else if e is TNotExpr then
  begin
    t := exprType (TNotExpr (e).param).base;
    if not checkUnary (e, 'not', t) then result := unknownType
    else if t.tag = IntegerTyp then result := intType
    else if t.tag = VariantTyp then result := variantType
    else result := boolType;
  end
  else if e is TPlusExpr then
  begin
    result := exprType (TPlusExpr (e).param);
    if not checkUnary (e, '+', result) then result := unknownType;
  end
  else if e is TMinusExpr then
  begin
    result := exprType (TMinusExpr (e).param);
    if not checkUnary (e, '-', result) then result := unknownType;
  end
  else if e is TAdrExpr then
  begin
    result := newType (PointerTyp, '');
    result.elem := exprType (TAdrExpr (e).param);
    result.untyped := true;   // @x is an untyped pointer ($T-, Free Pascal default)
  end
  else if e is TSetExpr then
  begin
    result := newType (SetTyp, '');
    if (TSetExpr (e).list <> nil) and (Length (TSetExpr (e).list.items) > 0) then
      result.elem := exprType (TSetExpr (e).list.items [0].low).base;
  end
  else if e is TStringExpr then result := strType
  else if e is TIndexExpr then result := indexType (TIndexExpr (e))
  else if e is TCallExpr then result := callType (TCallExpr (e))
  else if e is TDerefExpr then
  begin
    t := exprType (TDerefExpr (e).param);
    if (t.tag = PointerTyp) and (t.elem <> nil) then result := t.elem;
  end
  else if e is TFieldExpr then result := fieldType (TFieldExpr (e))
  else if e is TTermExpr then
  begin
    lt := exprType (TTermExpr (e).left);
    rt := exprType (TTermExpr (e).right);
    if checkBinary (e, e.fce, lt, rt) then result := binaryType (e.fce, lt, rt);
  end
  else if e is TSimpleExpr then
  begin
    lt := exprType (TSimpleExpr (e).left);
    rt := exprType (TSimpleExpr (e).right);
    if checkBinary (e, e.fce, lt, rt) then result := binaryType (e.fce, lt, rt);
  end
  else if e is TCompleteExpr then
  begin
    lt := exprType (TCompleteExpr (e).left);
    rt := exprType (TCompleteExpr (e).right);
    if checkBinary (e, e.fce, lt, rt) then result := binaryType (e.fce, lt, rt);
  end;
  if result = nil then result := unknownType;
  exprTypes.AddOrSetValue (e, result);
end;

procedure TSemantics.addIfcs (t: TSemType; list: TInterfaceSect);
var
  i: integer;
begin
  if list = nil then exit;
  SetLength (t.ifcs, Length (list.items));
  for i := 0 to High (list.items) do
    t.ifcs [i] := typeOf (list.items [i].ifc);
end;

function sameName (a, b: TSemType): boolean;
begin
  result := (a.name <> '') and SameText (a.name, b.name);
end;

{ t is derived from base: parent classes and implemented interfaces (exprevl IsDerivedFrom) }
function derivedFrom (t, base: TSemType; depth: integer = 0): boolean;
var
  guard, i: integer;
begin
  result := false;
  guard := 0;
  if depth > 20 then exit;
  while (t <> nil) and (guard < 100) do
  begin
    if (t = base) or sameName (t, base) then
    begin
      result := true;
      exit;
    end;
    for i := 0 to High (t.ifcs) do
      if (t.ifcs [i] <> nil) and derivedFrom (t.ifcs [i], base, depth + 1) then
      begin
        result := true;
        exit;
      end;
    t := t.parent;
    Inc (guard);
  end;
end;

function isCharTyp (t: TSemType): boolean;
begin
  result := (t <> nil) and (t.base.tag = CharTyp);
end;

function isPChar (t: TSemType): boolean;
begin
  result := (t.tag = PointerTyp) and isCharTyp (t.elem);
end;

function isCharArray (t: TSemType): boolean;
begin
  result := (t.tag = ArrayTyp) and isCharTyp (t.elem);
end;

function isWide (t: TSemType): boolean;
begin
  result := SameText (t.name, 'widechar');
end;

{ ordinal types (exprevl CompatibleOrd) }
function compatibleOrd (l, r: TSemType): boolean;
begin
  l := l.base;
  r := r.base;
  case l.tag of
    BooleanTyp: result := r.tag = BooleanTyp;
    CharTyp:    result := r.tag = CharTyp;
    EnumTyp:    result := (l = r) or sameName (l, r);
    IntegerTyp: result := r.tag = IntegerTyp;
  else
    result := (l.tag = UnknownTyp) or (r.tag = UnknownTyp);
  end;
end;

{ same type for pointer elements, parameters (exprevl EqualTypes, structural for unnamed types) }
function sameType (a, b: TSemType; depth: integer = 0): boolean;
begin
  result := true;
  if (a = nil) or (b = nil) then exit;
  a := a.base;
  b := b.base;
  if (a = b) or (a.tag = UnknownTyp) or (b.tag = UnknownTyp) then exit;
  result := false;
  if (a.tag <> b.tag) or (depth > 10) then exit;
  case a.tag of
    BooleanTyp, CharTyp, IntegerTyp, RealTyp, StringTyp, VariantTyp, TextTyp:
      result := true;
    EnumTyp, RecordTyp, ClassTyp, InterfaceTyp:
      result := sameName (a, b);
    PointerTyp, SetTyp, ArrayTyp, FileTyp, ClassOfTyp:
      result := a.untyped or b.untyped or sameType (a.elem, b.elem, depth + 1);
    ProcTyp:
      result := sameType (a.answer, b.answer, depth + 1);
  end;
end;

{ pointers (exprevl CompatiblePtr) }
function compatiblePtr (l, r: TSemType): boolean;
begin
  result := false;
  if (l.tag <> PointerTyp) or (r.tag <> PointerTyp) then exit;
  result := l.untyped or r.untyped or (l = r) or sameType (l.elem, r.elem) or
            (isPChar (l) and (r.elem <> nil) and isCharArray (r.elem.base));   // PChar := @buf
end;

{ procedure types (exprevl CompatibleSubr): result, number and modes of parameters }
function paramCount (p: TParamSect): integer;
var
  i: integer;
begin
  result := 0;
  if p <> nil then
    for i := 0 to High (p.items) do Inc (result, Length (p.items [i].items));
end;

function TSemantics.compatibleProc (l, r: TSemType): boolean;
var
  i, k: integer;
  lp, rp: TParamItem;
  lk, rk: integer;
begin
  result := (l.answer = nil) = (r.answer = nil);
  if result and (l.answer <> nil) then result := sameType (l.answer, r.answer);
  if not result then exit;
  if (l.params = nil) or (r.params = nil) then exit;   // unknown: no check
  result := paramCount (l.params) = paramCount (r.params);
  if not result then exit;
  // parameters pairwise: modes and types
  i := 0; k := 0; lk := 0; rk := 0;
  while result and (i <= High (l.params.items)) and (k <= High (r.params.items)) do
  begin
    lp := l.params.items [i];
    rp := r.params.items [k];
    if lp.mode <> rp.mode then result := false
    else if (lp.typ <> nil) and (rp.typ <> nil) and not sameType (typeOf (lp.typ), typeOf (rp.typ)) then
      result := false;
    Inc (lk);
    Inc (rk);
    if lk >= Length (lp.items) then begin Inc (i); lk := 0; end;
    if rk >= Length (rp.items) then begin Inc (k); rk := 0; end;
  end;
end;

{ assignment l := r (exprevl AssignmentCompatible) }
function TSemantics.compatible (l, r: TSemType): boolean;
begin
  l := l.base;
  r := r.base;
  result := true;
  if (l.tag = UnknownTyp) or (r.tag = UnknownTyp) then exit;
  result := false;

  // unassignable types
  if l.tag in [VoidTyp, TypeTyp, NilTyp, FileTyp, TextTyp] then exit;
  if r.tag in [VoidTyp, FileTyp, TextTyp] then exit;
  if (r.tag = TypeTyp) and (l.tag <> ClassOfTyp) then exit;

  // identical types
  result := true;
  if l = r then exit;

  // variant
  if l.tag = VariantTyp then
  begin
    result := r.tag in [BooleanTyp, IntegerTyp, RealTyp, CharTyp, StringTyp, EnumTyp, VariantTyp, InterfaceTyp];
    exit;
  end;
  if r.tag = VariantTyp then
  begin
    result := l.tag in [BooleanTyp, IntegerTyp, RealTyp, CharTyp, StringTyp, EnumTyp, InterfaceTyp];
    exit;
  end;

  // untyped pointer
  if (l.tag = PointerTyp) and l.untyped and
     (r.tag in [PointerTyp, NilTyp, ClassTyp, InterfaceTyp, ClassOfTyp, ProcTyp, ArrayTyp]) then exit;
  if (r.tag = PointerTyp) and r.untyped and
     (l.tag in [PointerTyp, ClassTyp, InterfaceTyp, ClassOfTyp, ProcTyp]) then exit;
  if (l.tag = ArrayTyp) and l.dynamic and (r.tag = PointerTyp) and r.untyped then exit;

  case l.tag of
    StringTyp:
      result := (r.tag in [StringTyp, CharTyp]) or isCharArray (r) or isPChar (r);
    PointerTyp:
      if r.tag = NilTyp then result := true
      else if isPChar (l) then
        result := (r.tag in [StringTyp, CharTyp]) or isCharArray (r) or compatiblePtr (l, r)
      else
        result := compatiblePtr (l, r);
    CharTyp:
      result := (r.tag = CharTyp) and (isWide (l) or not isWide (r));
    BooleanTyp, EnumTyp, IntegerTyp:
      result := compatibleOrd (l, r);
    RealTyp:
      result := r.tag in [IntegerTyp, RealTyp];
    ArrayTyp:
      if l.dynamic then result := (r.tag = NilTyp) or ((r.tag = ArrayTyp) and sameType (l.elem, r.elem))
      else if isCharArray (l) then result := r.tag in [StringTyp, CharTyp]   // array of char := 'text'
      else result := (r.tag = ArrayTyp) and (l.name = '') and (r.name = '') and sameType (l, r);
    SetTyp:
      result := (r.tag = SetTyp) and ((l.elem = nil) or (r.elem = nil) or compatibleOrd (l.elem, r.elem));
    ProcTyp:
      result := (r.tag = NilTyp) or ((r.tag = ProcTyp) and compatibleProc (l, r));
    ClassTyp, InterfaceTyp:
      result := (r.tag = NilTyp) or ((r.tag in [ClassTyp, InterfaceTyp]) and derivedFrom (r, l));
    ClassOfTyp:
      if r.tag = NilTyp then result := true
      else if (r.tag in [ClassOfTyp, TypeTyp]) and (r.elem <> nil) and (l.elem <> nil) then
        result := derivedFrom (r.elem.base, l.elem.base)
      else
        result := r.tag in [ClassOfTyp, TypeTyp];
    RecordTyp:
      result := (r.tag = RecordTyp) and sameName (l, r);
  else
    result := false;
  end;
end;

procedure TSemantics.addMismatch (node: CmmBasic; const msg: string);
var
  n: integer;
begin
  n := Length (mismatches);
  SetLength (mismatches, n + 1);
  mismatches [n].node := node;
  mismatches [n].name := msg;
  mismatches [n].inWith := withDepth > 0;
end;

procedure TSemantics.checkAssign (node: CmmBasic; l, r: TSemType; right: TExpr);
var
  sym: TSymbol;
begin
  if loading > 0 then exit;
  if compatible (l, r) then exit;
  // procedure variable := procedure name
  sym := nil;
  if right <> nil then refs.TryGetValue (right, sym);
  if (l.base.tag = ProcTyp) and (sym <> nil) and (sym.kind in [ProcSym, FuncSym, MethodSym]) then exit;
  addMismatch (node, 'cannot assign ' + r.describe + ' to ' + l.describe);
end;

function opName (fce: TExprKind): string;
begin
  case fce of
    MulExp: result := '*';     RDivExp: result := '/';    DivExp: result := 'div';
    ModExp: result := 'mod';   ShlExp: result := 'shl';   ShrExp: result := 'shr';
    AndExp: result := 'and';   AsExp: result := 'as';     AddExp: result := '+';
    SubExp: result := '-';     OrExp: result := 'or';     XorExp: result := 'xor';
    EqExp: result := '=';      NeExp: result := '<>';     LtExp: result := '<';
    GtExp: result := '>';      LeExp: result := '<=';     GeExp: result := '>=';
    InExp: result := 'in';     IsExp: result := 'is';
  else
    result := '?';
  end;
end;

{ string operand (exprevl ResolveStr): string, char, array of char, PChar }
function isStrLike (t: TSemType): boolean;
begin
  result := (t.tag in [StringTyp, CharTyp]) or isCharArray (t) or isPChar (t);
end;

function isLikePointer (t: TSemType): boolean;
begin
  result := t.tag in [PointerTyp, NilTyp, ClassTyp, InterfaceTyp, ClassOfTyp, ProcTyp];
end;

{ classes, interfaces: one derived from the other (exprevl CompatibleCls) }
function compatibleCls (l, r: TSemType): boolean;
begin
  result := derivedFrom (l, r) or derivedFrom (r, l);
end;

{ operands of a binary operator (exprevl BinaryEval: AddEval, RelEval, InEval, IsEval ...) }
function TSemantics.checkBinary (e: TExpr; fce: TExprKind; l, r: TSemType): boolean;
const
  arit = [IntegerTyp, RealTyp];
  vars = [BooleanTyp, IntegerTyp, RealTyp, CharTyp, StringTyp, EnumTyp, VariantTyp];
var
  ok, eq: boolean;
  c: TSemType;
begin
  result := true;
  if loading > 0 then exit;
  l := l.base;
  r := r.base;
  if (l.tag = UnknownTyp) or (r.tag = UnknownTyp) then exit;
  ok := true;
  eq := fce in [EqExp, NeExp];
  if (l.tag = VariantTyp) or (r.tag = VariantTyp) then
  begin
    ok := ((l.tag in vars) or isStrLike (l)) and ((r.tag in vars) or isStrLike (r)) and
          not (fce in [InExp, IsExp, AsExp]);
  end
  else
    case fce of
      AddExp:
        if (l.tag = PointerTyp) and (r.tag = IntegerTyp) or (l.tag = IntegerTyp) and (r.tag = PointerTyp) then
          ok := true                                     // pointer arithmetic
        else if (l.tag in arit) or (r.tag in arit) then
          ok := (l.tag in arit) and (r.tag in arit)
        else if l.tag = SetTyp then
          ok := (r.tag = SetTyp) and ((l.elem = nil) or (r.elem = nil) or compatibleOrd (l.elem, r.elem))
        else
          ok := isStrLike (l) and isStrLike (r) and not ((l.tag = PointerTyp) and (r.tag = PointerTyp));
      SubExp:
        case l.tag of
          IntegerTyp, RealTyp: ok := r.tag in arit;
          PointerTyp:          ok := r.tag in [IntegerTyp, PointerTyp];
          SetTyp:              ok := (r.tag = SetTyp) and ((l.elem = nil) or (r.elem = nil) or compatibleOrd (l.elem, r.elem));
        else
          ok := false;
        end;
      MulExp:
        case l.tag of
          IntegerTyp, RealTyp: ok := r.tag in arit;
          SetTyp:              ok := (r.tag = SetTyp) and ((l.elem = nil) or (r.elem = nil) or compatibleOrd (l.elem, r.elem));
        else
          ok := false;
        end;
      RDivExp:
        ok := (l.tag in arit) and (r.tag in arit);
      DivExp, ModExp, ShlExp, ShrExp:
        ok := (l.tag = IntegerTyp) and (r.tag = IntegerTyp);
      AndExp, OrExp, XorExp:
        ok := (l.tag in [BooleanTyp, IntegerTyp]) and (r.tag = l.tag);
      EqExp, NeExp, LtExp, GtExp, LeExp, GeExp:
        if eq and (isLikePointer (l) and (r.tag = NilTyp) or (l.tag = NilTyp) and isLikePointer (r)) then
          ok := true
        else if eq and ((l.tag = PointerTyp) and l.untyped and isLikePointer (r) or
                        (r.tag = PointerTyp) and r.untyped and isLikePointer (l)) then
          ok := true
        else if (l.tag = PointerTyp) and (r.tag = PointerTyp) then
          ok := isPChar (l) and isPChar (r) or eq and compatiblePtr (l, r)
        else if isStrLike (l) and isStrLike (r) then
          ok := true
        else
          case l.tag of
            BooleanTyp, EnumTyp, CharTyp: ok := compatibleOrd (l, r);
            IntegerTyp, RealTyp:          ok := r.tag in arit;
            RecordTyp:                    ok := false;   // records cannot be compared
            ClassTyp, InterfaceTyp:       ok := eq and (r.tag in [ClassTyp, InterfaceTyp]) and compatibleCls (l, r);
            SetTyp:                       ok := (fce in [EqExp, NeExp, LeExp, GeExp]) and (r.tag = SetTyp) and
                                                ((l.elem = nil) or (r.elem = nil) or compatibleOrd (l.elem, r.elem));
            ClassOfTyp:                   ok := eq and (r.tag in [ClassOfTyp, TypeTyp]);
            ProcTyp:                      ok := eq and (r.tag in [ProcTyp, PointerTyp]);
          else
            ok := false;
          end;
      InExp:
        ok := (r.tag = SetTyp) and ((r.elem = nil) or compatibleOrd (l, r.elem));
      IsExp:
        begin
          c := nil;
          if (r.tag in [TypeTyp, ClassOfTyp]) and (r.elem <> nil) then c := r.elem.base;
          ok := (l.tag in [ClassTyp, InterfaceTyp]) and (c <> nil) and
                ((c.tag = UnknownTyp) or (c.tag in [ClassTyp, InterfaceTyp]) and
                 ((c.tag = InterfaceTyp) or (l.tag = InterfaceTyp) or compatibleCls (l, c)));
        end;
      AsExp:
        begin
          c := nil;
          if (r.tag = TypeTyp) and (r.elem <> nil) then c := r.elem.base;
          ok := (l.tag in [ClassTyp, InterfaceTyp]) and (c <> nil) and
                ((c.tag = UnknownTyp) or (c.tag = InterfaceTyp) or
                 (c.tag = ClassTyp) and ((l.tag = InterfaceTyp) or compatibleCls (l, c)));
        end;
    end;
  if not ok then
    addMismatch (e, 'invalid operands: ' + l.describe + ' ' + opName (fce) + ' ' + r.describe);
  result := ok;
end;

{ operand of not, unary + and - (exprevl NotEval, SignEval) }
function TSemantics.checkUnary (e: TExpr; const op: string; t: TSemType): boolean;
var
  ok: boolean;
begin
  result := true;
  if loading > 0 then exit;
  t := t.base;
  if t.tag = UnknownTyp then exit;
  if op = 'not' then ok := t.tag in [BooleanTyp, IntegerTyp, VariantTyp]
  else ok := t.tag in [IntegerTyp, RealTyp, VariantTyp];
  if not ok then
    addMismatch (e, 'invalid operand: ' + op + ' ' + t.describe);
  result := ok;
end;

{ argument e for the parameter item (exprevl CompatiblePar) }
function TSemantics.argCompatible (item: TParamItem; e: TExpr): boolean;
var
  l, r: TSemType;
  sym: TSymbol;
begin
  r := exprType (e);
  result := true;
  if item.typ = nil then
  begin
    // untyped var / const parameter
    result := not (r.base.tag in [VoidTyp, TypeTyp]);
    exit;
  end;
  l := typeOf (item.typ);
  // procedure parameter <- procedure name
  sym := nil;
  refs.TryGetValue (e, sym);
  if (l.base.tag = ProcTyp) and (sym <> nil) and (sym.kind in [ProcSym, FuncSym, MethodSym]) then exit;
  if item.mode in [ValueParam, ConstParam] then
    result := compatible (l, r)
  else
  begin
    // var, out: the same type, a derived class, any pointer for Pointer
    l := l.base;
    r := r.base;
    if (l.tag = UnknownTyp) or (r.tag = UnknownTyp) or (l = r) then exit;
    if l.tag in [ClassTyp, InterfaceTyp] then
      result := (r.tag in [ClassTyp, InterfaceTyp]) and derivedFrom (r, l)
    else if (l.tag = PointerTyp) and l.untyped then
      result := r.tag = PointerTyp
    else
      result := not (r.tag in [VoidTyp, TypeTyp, NilTyp]) and sameType (l, r);
  end;
end;

{ arguments for the parameters (exprevl CompatibleParams); msg - the first problem }
function TSemantics.testArgs (params: TParamSect; list: TArgSect; var msg: string): boolean;
var
  i, k, n, a: integer;
  item: TParamItem;
  arg: TArgItem;
begin
  result := true;
  msg := '';
  n := 0;
  if list <> nil then n := Length (list.items);
  a := 0;
  if params <> nil then
    for i := 0 to High (params.items) do
    begin
      item := params.items [i];
      for k := 0 to High (item.items) do
      begin
        if a >= n then
        begin
          if item.ini = nil then
          begin
            msg := 'not enough actual parameters';
            result := false;
          end;
          exit;
        end;
        arg := list.items [a];
        if (arg.width <> nil) or (arg.digits <> nil) then
        begin
          msg := 'unexpected ":" in parameter ' + IntToStr (a + 1);
          result := false;
          exit;
        end;
        if not argCompatible (item, arg.value) then
        begin
          msg := 'incompatible parameter ' + IntToStr (a + 1) + ': ' + item.items [k].name + ': ' +
                 typeOf (item.typ).describe + ' <- ' + exprType (arg.value).describe;
          result := false;
          exit;
        end;
        Inc (a);
      end;
    end;
  if a < n then
  begin
    msg := 'too many actual parameters';
    result := false;
  end;
end;

{ call of a procedure, function or method sym (and its overloads): the first one the arguments
  fit (exprevl SubroutineCall, InvokeCall); func gets the chosen symbol; f - type of func }
function TSemantics.checkCall (node: CmmBasic; func: TExpr; list: TArgSect; f: TSemType; sym: TSymbol): TSemType;
var
  c: TSymbol;
  count: integer;
  msg, firstMsg: string;
begin
  result := unknownType;
  count := 0;
  firstMsg := '';
  c := sym;
  while c <> nil do
  begin
    if c.decl is TProcDecl then
    begin
      Inc (count);
      if testArgs (TProcDecl (c.decl).param_list, list, msg) then
      begin
        if c <> sym then refs.AddOrSetValue (func, c);
        if TProcDecl (c.decl).style = ConstructorStyle then result := f   // the class it is called for
        else result := typeOfSym (c);
        exit;
      end;
      if count = 1 then firstMsg := msg;
    end;
    c := c.overload;
  end;
  if loading > 0 then exit;
  if count > 1 then
    addMismatch (node, 'no overloaded version of ' + sym.name + ' can be called with these arguments')
  else if count = 1 then
    addMismatch (node, firstMsg + ' (' + sym.name + ')');
end;

{ arguments of standard procedures and functions (exprevl: OrdEval, PredSuccEval, LowHighEval,
  LengthEval, CopyEval, IncDecEval, IncludeExcludeEval, NewDisposeEval, SetLengthEval, ValEval,
  StrEval, FileProc); '' - correct }
function TSemantics.checkStd (const aName: string; list: TArgSect): string;
const
  NotEnough = 'not enough actual parameters';
  TooMany   = 'too many actual parameters';
  BadFormat = 'unexpected ":"';
  BadArg    = 'incompatible argument type';
  ordinal   = [UnknownTyp, BooleanTyp, CharTyp, EnumTyp, IntegerTyp, VariantTyp];
var
  n, i, first: integer;
  name: string;
  t, ft: TSemType;

  function arg (k: integer): TSemType;
  begin
    result := exprType (list.items [k].value).base;
  end;

  function plain (k: integer): boolean;   // without ":" width and digits
  begin
    result := (list.items [k].width = nil) and (list.items [k].digits = nil);
  end;

  function isInt (k: integer): boolean;
  begin
    result := arg (k).tag in [UnknownTyp, IntegerTyp, VariantTyp];
  end;

  function isIo (t: TSemType): boolean;    // read, write: ordinal, real, strings
  begin
    result := (t.tag in ordinal + [RealTyp, StringTyp]) or isStrLike (t);
  end;

  { count of arguments in lo..hi, no ":" }
  function count (lo, hi: integer): string;
  var
    k: integer;
  begin
    result := '';
    if n < lo then result := NotEnough
    else if n > hi then result := TooMany
    else
      for k := 0 to n - 1 do
        if not plain (k) then result := BadFormat;
  end;

begin
  result := '';
  n := 0;
  if list <> nil then n := Length (list.items);
  name := LowerCase (aName);
  if (name = 'ord') or (name = 'pred') or (name = 'succ') then
  begin
    result := count (1, 1);
    if (result = '') and not (arg (0).tag in ordinal) then result := 'ordinal argument required';
  end
  else if (name = 'chr') or (name = 'odd') then
  begin
    result := count (1, 1);
    if (result = '') and not isInt (0) then result := BadArg;
  end
  else if (name = 'abs') or (name = 'sqr') then
  begin
    result := count (1, 1);
    if (result = '') and not (arg (0).tag in [UnknownTyp, IntegerTyp, RealTyp, VariantTyp]) then result := BadArg;
  end
  else if (name = 'low') or (name = 'high') then
  begin
    result := count (1, 1);
    if result = '' then
    begin
      t := arg (0);
      if (t.tag = TypeTyp) and (t.elem <> nil) then t := t.elem.base;
      if not ((t.tag in ordinal + [StringTyp, ArrayTyp]) or (t.tag = TypeTyp)) then result := BadArg;
    end;
  end
  else if (name = 'sizeof') or (name = 'assigned') then
    result := count (1, 1)
  else if name = 'length' then
  begin
    result := count (1, 1);
    if (result = '') and not ((arg (0).tag in [UnknownTyp, ArrayTyp, VariantTyp]) or isStrLike (arg (0))) then
      result := BadArg;
  end
  else if name = 'copy' then
  begin
    result := count (1, 3);
    if result = '' then
    begin
      t := arg (0);
      if not ((t.tag in [UnknownTyp, VariantTyp]) or isStrLike (t) or (t.tag = ArrayTyp) and t.dynamic) then
        result := BadArg;
      for i := 1 to n - 1 do
        if (result = '') and not isInt (i) then result := BadArg;
    end;
  end
  else if (name = 'inc') or (name = 'dec') then
  begin
    result := count (1, 2);
    if (result = '') and not (arg (0).tag in ordinal + [PointerTyp]) then result := BadArg;
    if (result = '') and (n = 2) and not isInt (1) then result := BadArg;
  end
  else if (name = 'include') or (name = 'exclude') then
  begin
    result := count (2, 2);
    if result = '' then
    begin
      t := arg (0);
      if t.tag = UnknownTyp then
      else if t.tag <> SetTyp then result := BadArg
      else if (t.elem <> nil) and not compatibleOrd (arg (1), t.elem) then result := BadArg;
    end;
  end
  else if (name = 'new') or (name = 'dispose') then
  begin
    // new (p), dispose (p); new (p, Init); p := new (PType)
    result := count (1, 2);
    if result = '' then
    begin
      t := arg (0);
      if (t.tag = TypeTyp) and (t.elem <> nil) then t := t.elem.base;
      if not ((t.tag = UnknownTyp) or (t.tag = PointerTyp) and not t.untyped) then result := BadArg;
    end;
  end
  else if name = 'setlength' then
  begin
    result := count (2, 10);
    if result = '' then
    begin
      t := arg (0);
      if not ((t.tag in [UnknownTyp, StringTyp]) or (t.tag = ArrayTyp) and t.dynamic) then result := BadArg;
      for i := 1 to n - 1 do
        if (result = '') and not isInt (i) then result := BadArg;
    end;
  end
  else if name = 'val' then
  begin
    result := count (3, 3);
    if (result = '') and not ((arg (0).tag in [UnknownTyp, VariantTyp]) or isStrLike (arg (0))) then result := BadArg;
    if (result = '') and not isIo (arg (1)) then result := BadArg;
    if (result = '') and not isInt (2) then result := BadArg;
  end
  else if name = 'str' then
  begin
    if n < 2 then result := NotEnough
    else if n > 2 then result := TooMany
    else if not isIo (arg (0)) or not (arg (1).tag in [UnknownTyp, StringTyp, VariantTyp]) and not isCharArray (arg (1)) then
      result := BadArg
    else if not plain (1) then result := BadFormat;
  end
  else if (name = 'write') or (name = 'writeln') or (name = 'read') or (name = 'readln') then
  begin
    // the first argument may be a file (FileProc)
    first := 0;
    ft := nil;
    if n > 0 then
    begin
      t := arg (0);
      if t.tag in [FileTyp, TextTyp] then
      begin
        ft := t;
        first := 1;
      end;
    end;
    if (n = first) and ((name = 'write') or (name = 'read')) then result := NotEnough;
    if (ft <> nil) and (ft.tag = FileTyp) then
    begin
      // typed file: values of its element type, no readln / writeln
      if (name = 'readln') or (name = 'writeln') then result := BadArg
      else if ft.elem = nil then result := 'cannot use read or write for untyped file'
      else
        for i := first to n - 1 do
          if (result = '') and not compatible (ft.elem, arg (i)) then result := BadArg;
      exit;
    end;
    for i := first to n - 1 do
      if result = '' then
      begin
        if not isIo (arg (i)) then result := BadArg
        else if (name = 'read') or (name = 'readln') then
        begin
          if not plain (i) then result := BadFormat;
        end
        else if (list.items [i].width <> nil) and not (exprType (list.items [i].width).base.tag in [UnknownTyp, IntegerTyp]) or
                (list.items [i].digits <> nil) and not (exprType (list.items [i].digits).base.tag in [UnknownTyp, IntegerTyp]) then
          result := BadArg;
      end;
  end;
end;

function TSemantics.typeOfNode (node: CmmBasic): TSemType;
begin
  result := nil;
  if node = nil then exit;
  if not exprTypes.TryGetValue (node, result) then
    if not typeNodes.TryGetValue (node, result) then
      result := nil;
end;

function TSemantics.symbolOf (node: CmmBasic): TSymbol;
begin
  if not refs.TryGetValue (node, result) then
    if not defs.TryGetValue (node, result) then
      result := nil;
end;

end.
