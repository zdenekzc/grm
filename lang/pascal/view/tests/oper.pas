{ oper.pas - operands of operators (passem.pas, exprevl BinaryEval, UnaryEval):
  pastest -s tests/oper.pas => tests/oper.txt; the marked lines are errors }
program oper;

type
  TColor = (Red, Green, Blue);
  TColors = set of TColor;
  TShape = class
  end;
  TCircle = class (TShape)
  end;
  TOther = class
  end;
  TPoint = record
    x, y: integer;
  end;

var
  i, j: integer;
  r: real;
  t: string;
  ch: char;
  b: boolean;
  col: TColor;
  cs: TColors;
  pc: PChar;
  ptr: pointer;
  pi: ^integer;
  s: TShape;
  c: TCircle;
  o: TOther;
  p, q: TPoint;
  v: variant;

begin
  { correct }
  i := i + j * 2 - i div j mod 3;
  r := i / j + r * 2.5 - i;
  t := t + ch + 'abc';
  b := (i < j) and (r >= i) or not b;
  i := i and $ff or j xor 1 shl 2;
  b := (col = Red) and (col < Blue) and (col in cs);
  cs := cs + [Green] - [Red] * cs;
  b := (cs = []) and (cs <= [Red, Green]);
  b := (s = c) and (s <> nil) and (ptr = s);
  b := (s is TCircle) and (t = ch) and (t < 'x');
  c := s as TCircle;
  pc := pc + 1;
  i := pi - pi;
  v := v + i;
  i := -i;
  r := +r;

  { errors }
  i := i + b;          { error: integer + boolean }
  r := t * 2;          { error: string * integer }
  i := r div 2;        { error: real div integer }
  b := b and i;        { error: boolean and integer }
  b := col = 1;        { error: enum = integer }
  b := i in cs;        { error: integer in set of TColor }
  b := p = q;          { error: records cannot be compared }
  b := s = o;          { error: unrelated classes }
  b := o is TCircle;   { error: unrelated classes }
  b := cs < cs;        { error: set < set }
  b := not t;          { error: not string }
  i := -b;             { error: - boolean }
  t := t + i;          { error: string + integer }
end.
