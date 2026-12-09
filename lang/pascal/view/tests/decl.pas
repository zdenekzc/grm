{ decl.pas - declarations (passem.pas, declevl, typeevl): pastest -s tests/decl.pas
  => tests/decl.txt; the marked lines are errors }
program decl;

type
  TBase = class
    FValue: integer;
    function GetValue: integer;
    property Value: integer read FValue write FValue;
    property Items [i: integer]: integer read GetValue; default;
  end;
  TDerived = class (TBase)
    property Value;
    procedure Run;
  end;
  EShort = class (TBase);
  TFwd = class;
  TFwd = class
  end;
  IIntf = interface
    procedure Act;
  end;

  TBad = class (integer)           { error: class type required }
    F: integer;
    property Missing;              { error: property does not exist in base class }
    property Wrong: integer read 1;{ error: invalid property read / write }
    property Def: integer read F; default;       { error: default property without parameters }
    procedure Lost;                { error: forward declaration not solved }
  end;
  TBad2 = class (TBase, TDerived)  { error: interface type required }
  end;
  TLater = class;                  { error: incomplete class declaration }
  TTwice = class;
  TTwice = class;                  { error: two forward class declarations }
  TTwice = class
  end;

var
  x: integer;
  x: real;                         { error: identifier redeclared }
  v: x;                            { error: type identifier expected }

function TBase.GetValue: integer;
begin
  result := FValue;
end;

procedure TDerived.Run;
begin
end;

procedure TDerived.Stop;           { error: undeclared method }
begin
end;

procedure TNothing.Go;             { error: class type expected }
begin
end;

function TDerived.Run: integer;    { error: differs from the declaration }
begin
end;

procedure Ahead (a: integer); forward;

procedure Ahead (a: string);       { error: differs from previous declaration }
begin
end;

procedure Never; forward;          { error: forward declaration not solved }

function NoResult;                 { error: function without result type }
begin
end;

begin
end.
