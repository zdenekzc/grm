{ compat.pas - assignment compatibility (passem.pas, exprevl AssignmentCompatible):
  pastest -s tests/compat.pas => tests/compat.txt; the marked lines are errors }
program compat;

type
  TColor = (Red, Green, Blue);
  TColors = set of TColor;
  TPoint = record
    x, y: integer;
  end;
  PPoint = ^TPoint;
  IShape = interface
    function Area: real;
  end;
  TShape = class (TObject, IShape)
    function Area: real;
  end;
  TCircle = class (TShape)
  end;
  TOther = class
  end;
  TShapeClass = class of TShape;
  TProc = procedure (x: integer);
  TFunc = function (a: integer): integer;
  TProc2 = procedure (x: integer);

function TShape.Area: real;
begin
  result := 0;
end;

var
  i: integer;
  r: real;
  t: string;
  ch: char;
  wc: widechar;
  b: boolean;
  col: TColor;
  cs: TColors;
  pt: TPoint;
  pp: PPoint;
  pi: ^integer;
  pc: PChar;
  ptr: pointer;
  s: TShape;
  c: TCircle;
  o: TOther;
  intf: IShape;
  sc: TShapeClass;
  pr: TProc;
  pr2: TProc2;
  f: TFunc;
  v: variant;
  da: array of integer;
  f1, f2: text;

begin
  { compatible }
  r := i;
  t := ch;
  wc := ch;
  cs := [];
  cs := [Red, Blue];
  pi := @i;
  pi := nil;
  ptr := s;
  ptr := pp;
  pc := 'abc';
  intf := s;
  intf := c;
  sc := TCircle;
  sc := nil;
  pr := nil;
  pr := pr2;
  v := i;
  t := v;
  da := nil;
  s := c;

  { errors }
  i := r;              { error: real to integer }
  ch := wc;            { error: widechar to char }
  col := 1;            { error: integer to enum }
  i := col;            { error: enum to integer }
  cs := [1, 2];        { error: set of integer to set of TColor }
  pi := pp;            { error: ^TPoint to ^integer }
  intf := o;           { error: TOther does not implement IShape }
  sc := TOther;        { error: TOther is not derived from TShape }
  pr := f;             { error: function to procedure }
  v := s;              { error: class to variant }
  f1 := f2;            { error: text }
  i := TShape;         { error: type name }
end.
