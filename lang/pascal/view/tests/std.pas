{ std.pas - arguments of standard procedures and functions (passem.pas, exprevl OrdEval,
  IncDecEval, NewDisposeEval, FileProc ...): pastest -s tests/std.pas => tests/std.txt;
  the marked lines are errors }
program std;

type
  TColor = (Red, Green, Blue);
  TColors = set of TColor;
  PInt = ^integer;
  TInts = array of integer;
  TFixed = array [1..5] of integer;

var
  i: integer;
  r: real;
  t: string;
  ch: char;
  b: boolean;
  col: TColor;
  cs: TColors;
  p: PInt;
  ptr: pointer;
  da: TInts;
  fa: TFixed;
  f: text;
  fi: file of integer;

begin
  { correct }
  i := ord (col) + ord (ch) + ord (b);
  col := succ (Red);
  ch := pred (ch);
  i := low (fa) + high (da) + high (t);
  col := high (TColor);
  i := length (t) + length (da) + sizeof (r);
  t := copy (t, 1, 2);
  da := copy (da, 0, 1);
  inc (i);
  dec (i, 2);
  inc (col);
  inc (p);
  include (cs, Red);
  exclude (cs, Blue);
  new (p);
  dispose (p);
  setlength (t, 10);
  setlength (da, 5);
  val (t, i, i);
  str (r:8:2, t);
  writeln ('x = ', i:5, r:8:2, ch, b);
  writeln;
  write (f, t);
  readln (f, i, t);
  write (fi, i);
  b := assigned (p) and odd (i);
  ch := chr (65);
  r := abs (r) + sqr (i);

  { errors }
  i := ord (r);              { error: ordinal argument required }
  r := succ (r);             { error: ordinal argument required }
  i := ord (1, 2);           { error: too many }
  i := length (i);           { error: integer length }
  t := copy (i, 1, 2);       { error: copy of integer }
  inc (r);                   { error: inc real }
  inc (i, 'x');              { error: increment char }
  include (cs, 1);           { error: integer into set of TColor }
  include (i, Red);          { error: include into integer }
  new (ptr);                 { error: new untyped pointer }
  new (i);                   { error: new integer }
  setlength (fa, 3);         { error: setlength of a fixed array }
  setlength (t);             { error: not enough }
  val (i, i, i);             { error: val of integer }
  str (t, i);                { error: str into integer }
  writeln (da);              { error: write array }
  write;                     { error: not enough }
  writeln (fi, i);           { error: writeln to a typed file }
  write (fi, t);             { error: string into file of integer }
  ch := chr ('a');           { error: chr of char }
  inc;                       { error: not enough }
end.
