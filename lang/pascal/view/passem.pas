{ passem.pas - semantics for the Pascal parser generated from lang/pas.g (step 1: symbol tables
  and name resolution; replaces the Python lang/pascal/sem/pas_comp.py).

  As in the old converter (/abc/gibbon/other/conv/pro: declevl, typeevl, statevl, exprevl), the
  semantics runs as separate passes over the parsed tree, not as parser hooks:

     declarations   modules, constants, types (enum constants, records and classes with their own
                    scopes, parent class scope for inherited members, forward classes), variables,
                    procedures with parameters, result and local declarations, method
                    implementations TFoo.Bar in the class scope (self), forward / interface
                    procedures joined with their implementation
     names          every TIdentExpr, TDirectiveExpr (write, read) and type name (TAliasType) gets
                    its symbol (refs), declarations their symbol (defs); names that are not found
                    are collected in unresolved (inside "with" separately - record fields need the
                    types of expressions, next step)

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
    procedure resolveProc (proc: TProcDecl);
    function loadUnit (const aName: string): TSymbol;
    procedure pushImports (imports: TImportSect);
  public
    searchDir: string;       // directory of the module: used units <name>.pas
    units: TStringList;      // loaded units (objects = module symbol, nil = not found)
    std_scope: TScope;
    module: TSymbol;
    defs: TSymbolMap;        // declaration -> symbol
    refs: TSymbolMap;        // name in an expression or a type -> symbol
    unresolved: array of TUnresolved;
    constructor Create;
    destructor Destroy; override;
    function lookup (const aName: string): TSymbol;
    procedure resolveName (node: CmmBasic; const aName: string);
    procedure resolveNode (node: CmmBasic);
    procedure analyze (m: TModule);
    function symbolOf (node: CmmBasic): TSymbol;   // declaration or reference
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
  units := TStringList.Create;
  units.Sorted := true;
  units.CaseSensitive := false;
  std_scope := newScope (nil);
  declareStd;
end;

destructor TSemantics.Destroy;
var
  i: integer;
begin
  for i := 0 to allSymbols.Count - 1 do TSymbol (allSymbols [i]).Free;
  for i := 0 to allScopes.Count - 1 do TScope (allScopes [i]).Free;
  allSymbols.Free;
  allScopes.Free;
  defs.Free;
  refs.Free;
  procScopes.Free;
  procClass.Free;
  units.Free;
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
begin
  result := newSymbol (aName, aKind);
  result.decl := node;
  result.typ := aTyp;
  s := top;
  result.context := s;
  if (s.owner <> nil) and (s.owner.qual <> '') then result.qual := s.owner.qual + '.' + aName;
  s.add (result);
  if node <> nil then defs.AddOrSetValue (node, result);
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
    declare (sect, TPropertyDecl (sect).name, PropertySym, TPropertyDecl (sect).typ)
  else if sect is TProcDecl then
    declProc (TProcDecl (sect), false);
end;

procedure TSemantics.declType (decl: TTypeDecl);
var
  sym, old: TSymbol;
begin
  // forward class "TX = class;" then the full declaration: one symbol
  old := top.findOwn (decl.name);
  if (old <> nil) and (old.kind = TypeSym) and (old.typ is TClassType) and
     not TClassType (old.typ).with_body then
  begin
    sym := old;
    sym.decl := decl;
    sym.typ := decl.typ;
    defs.AddOrSetValue (decl, sym);
  end
  else
    sym := declare (decl, decl.name, TypeSym, decl.typ);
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
begin
  if t = nil then exit;
  if t is TEnumType then
  begin
    e := TEnumType (t);
    if e.elements <> nil then
      for i := 0 to High (e.elements.items) do
        declare (e.elements.items [i], e.elements.items [i].name, EnumConstSym, t);
  end
  else if (t is TRecordType) and (sym <> nil) then
  begin
    rec := TRecordType (t);
    sym.scope := newScope (sym);
    push (sym.scope);
    if rec.fields <> nil then
      for i := 0 to High (rec.fields.items) do
        declSect (rec.fields.items [i]);
    pop;
  end
  else if (t is TClassType) and (sym <> nil) then
  begin
    cls := TClassType (t);
    if not cls.with_body then exit;   // forward declaration
    sym.scope := newScope (sym);
    if (cls.parent is TAliasType) and (TAliasType (cls.parent).alias_name <> nil) then
    begin
      parent := lookup (TAliasType (cls.parent).alias_name.id);
      if (parent <> nil) and (parent.scope <> nil) and (parent <> sym) then
        sym.scope.up := parent.scope;
    end;
    push (sym.scope);
    declMembers (cls.components);
    pop;
  end
  else if (t is TInterfaceType) and (sym <> nil) then
  begin
    sym.scope := newScope (sym);
    push (sym.scope);
    declMembers (TInterfaceType (t).components);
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
    // method implementation TFoo.Bar: declared in the class
    cls := lookup (proc.proc_name.id);
    if (cls <> nil) and (cls.scope <> nil) then
      sym := cls.scope.findOwn (name);
    if sym = nil then
      sym := declare (proc, proc.proc_name.id + '.' + name, MethodSym, proc.answer)
    else
    begin
      sym.impl := proc;
      defs.AddOrSetValue (proc, sym);
    end;
  end
  else
  begin
    // forward or interface declaration followed by the implementation: one symbol
    old := top.findOwn (name);
    if (old <> nil) and (old.kind in [ProcSym, FuncSym]) and (old.decl is TProcDecl) and
       (old.impl = nil) and (TProcDecl (old.decl).body = nil) then
    begin
      sym := old;
      sym.impl := proc;
      defs.AddOrSetValue (proc, sym);
    end
    else
      sym := declare (proc, name, kind, proc.answer);
  end;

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
  if (proc.answer <> nil) or ((sym.decl is TProcDecl) and (TProcDecl (sym.decl).answer <> nil)) then
    declare (nil, 'result', ResultSym, proc.answer);
  if cls <> nil then declare (nil, 'self', SelfSym, nil);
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
  else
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
begin
  if node = nil then exit;
  if node is TProcDecl then
    resolveProc (TProcDecl (node))
  else if node is TIdentExpr then
    resolveName (node, TIdentExpr (node).name)
  else if node is TDirectiveExpr then
    resolveName (node, directiveName (TDirectiveExpr (node)))
  else if node is TAliasType then
  begin
    if TAliasType (node).alias_name <> nil then
      resolveName (node, TAliasType (node).alias_name.id);
  end
  else if node is TFieldExpr then
    resolveNode (TFieldExpr (node).param)    // field name: needs the type of the expression
  else if node is TEnumType then
    // declarations only
  else if node is TWithStat then
  begin
    w := TWithStat (node);
    resolveNode (w.with_list);
    Inc (withDepth);
    resolveNode (w.body_stat);
    Dec (withDepth);
  end
  else if node is TOnItem then
  begin
    // on E: Exception do ...  - E is a variable of the handler
    on_item := TOnItem (node);
    resolveNode (on_item.on_type);
    scope := newScope (nil);
    push (scope);
    if on_item.on_ident <> '' then declare (on_item, on_item.on_ident, VarSym, on_item.on_type);
    resolveNode (on_item.body_stat);
    pop;
  end
  else if (node is TSuperExpr) or (node is TLabelIdent) then
    // inherited name: a method of the parent class; labels
  else
    walk (self, node);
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
  declGroup (TUnitModule (tree).intf_decl);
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
end;

function TSemantics.symbolOf (node: CmmBasic): TSymbol;
begin
  if not refs.TryGetValue (node, result) then
    if not defs.TryGetValue (node, result) then
      result := nil;
end;

end.
