{ calls.pas - arguments of calls and overloaded procedures (passem.pas, exprevl SubroutineCall,
  InvokeCall, CompatiblePar): pastest -s tests/calls.pas => tests/calls.txt; the marked lines
  are errors }
program calls;

type
  TShape = class
    constructor Create (n: string);
    procedure Move (dx, dy: integer);
    procedure Move (d: real);
  end;
  TCircle = class (TShape)
  end;
  TOther = class
  end;
  TProc = procedure (x: integer);

procedure Show (x: integer); forward;
procedure Show (s: string); forward;
function Twice (x: integer): integer; forward;
function Twice (x: real): real; forward;

procedure Show (x: integer);
begin
end;

procedure Show (s: string);
begin
end;

function Twice (x: integer): integer;
begin
  result := 2 * x;
end;

function Twice (x: real): real;
begin
  result := 2 * x;
end;

procedure Swap (var a, b: integer);
var
  t: integer;
begin
  t := a;
  a := b;
  b := t;
end;

procedure Opt (a: integer; b: integer = 1);
begin
end;

procedure Draw (s: TShape);
begin
end;

procedure Fill (var s: TShape);
begin
end;

procedure Untyped (var buf);
begin
end;

procedure Each (p: TProc);
begin
end;

constructor TShape.Create (n: string);
begin
end;

procedure TShape.Move (dx, dy: integer);
begin
end;

procedure TShape.Move (d: real);
begin
end;

var
  i, j: integer;
  r: real;
  t: string;
  b: boolean;
  s: TShape;
  c: TCircle;
  o: TOther;
  pr: TProc;

begin
  { correct }
  Show (1);
  Show ('text');
  i := Twice (2);
  r := Twice (2.5);
  Swap (i, j);
  Opt (1);
  Opt (1, 2);
  Draw (c);
  Fill (s);
  Untyped (i);
  Each (Show);
  Each (pr);
  pr (3);
  s := TShape.Create ('a');
  s.Move (1, 2);
  s.Move (1.5);
  i := integer (b);

  { errors }
  Show (b);            { error: no overloaded version for boolean }
  i := Twice (2.5);    { error: real result to integer }
  Swap (i, r);         { error: var parameter real for integer }
  Swap (i);            { error: not enough parameters }
  Opt (1, 2, 3);       { error: too many parameters }
  Draw (o);            { error: TOther for TShape }
  s.Move ('x');        { error: no overloaded version of Move }
  pr ('x');            { error: string for integer }
  Opt;                 { error: not enough parameters }
  i := integer (1, 2); { error: typecast with two arguments }
  i (1);               { error: variable is not a procedure }
  Opt (i:3);           { error: ":" outside write }
end.
