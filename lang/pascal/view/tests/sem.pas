{ sem.pas - test of the semantics (passem.pas): pastest -s tests/sem.pas => tests/sem.txt
  types of expressions, fields, with, classes, constructors; the marked lines are errors }
program sem;

type
  TColor = (Red, Green, Blue);
  TPoint = record
    x, y: integer;
  end;
  PPoint = ^TPoint;
  TShape = class
    name: string;
    origin: TPoint;
    constructor Create (n: string);
    function Area: real; virtual;
  end;
  TCircle = class (TShape)
    radius: real;
    function Area: real; override;
  end;
  TOther = class
  end;
  TNumbers = array [1..10] of integer;
  TColors = set of TColor;

constructor TShape.Create (n: string);
begin
  name := n;
  origin.x := 0;
end;

function TShape.Area: real;
begin
  result := 0;
end;

function TCircle.Area: real;
begin
  result := 3.14 * radius * radius;
end;

var
  p: TPoint;
  pp: PPoint;
  s: TShape;
  c: TCircle;
  o: TOther;
  a: TNumbers;
  cs: TColors;
  col: TColor;
  i: integer;
  r: real;
  t: string;
  ch: char;
  b: boolean;

begin
  p.x := 1;
  new (pp);
  pp^.y := p.x + 2;
  with p do
    y := x * 2;
  c := TCircle.Create ('circle');
  s := c;
  r := s.Area + c.radius;
  i := length (s.name) + ord (col) + a [3];
  t := s.name + ch + 'x';
  cs := [Red, Blue];
  b := (Green in cs) and (i > 0);
  col := succ (Red);
  r := i / 2;
  i := i div 2;
  t := s.name;

  i := t;              { error: string to integer }
  ch := t;             { error: string to char }
  c := s;              { error: TShape to TCircle }
  o := c;              { error: TCircle to TOther }
  p := pp;             { error: pointer to record }
  b := i;              { error: integer to boolean }
  unknown := 1;        { error: not found }
  i := p.z;            { error: no field z }
end.
