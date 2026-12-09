{ stat.pas - statements (passem.pas, statevl): pastest -s tests/stat.pas => tests/stat.txt;
  the marked lines are errors }
program stat;

const
  Max = 10;

type
  TColor = (Red, Green, Blue);
  TPoint = record
    x, y: integer;
  end;
  PPoint = ^TPoint;
  EError = class
  end;

procedure Proc;
begin
end;

var
  i: integer;
  r: real;
  t: string;
  ch: char;
  b: boolean;
  col: TColor;
  p: TPoint;
  pp: PPoint;
  e: EError;

begin
  { correct }
  if b and (i > 0) then i := 1 else i := 2;
  while i < Max do Inc (i);
  repeat Dec (i) until i = 0;
  case i of
    1, 2: i := 3;
    4..6: i := 7;
  end;
  case col of
    Red: i := 1;
    Green..Blue: i := 2;
  end;
  case t of
    'a': i := 1;
  end;
  for i := 1 to Max do r := r + i;
  for col := Red to Blue do ;
  for ch := 'a' to 'z' do ;
  with p do x := 1;
  with pp^ do y := 2;
  raise e;
  try
    Proc;
  except
    on x: EError do Proc;
  end;
  Proc;

  { errors }
  if i then Proc;          { error: integer condition }
  while t do Proc;         { error: string condition }
  repeat until r;          { error: real condition }
  case r of                { error: real selector }
    1: Proc;
  end;
  case col of
    1: Proc;               { error: integer label for TColor }
  end;
  for r := 1 to 2 do ;     { error: real control variable }
  for i := 1 to 'z' do ;   { error: char bound for integer }
  with i do Proc;          { error: with integer }
  raise i;                 { error: raise integer }
  try
    Proc;
  except
    on x: integer do Proc; { error: on integer }
  end;
  Max := 5;                { error: assignment to a constant }
  Red := Green;            { error: assignment to an enum constant }
  Proc := 1;               { error: assignment to a procedure }
  i;                       { error: not a procedure call }
  i + 1;                   { error: not a procedure call }
end.
