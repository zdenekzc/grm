program PasView;

{ Pascal View - IDE for the Pascal parser generated from lang/pas.g (mainwindow.pas)
     PasView [file.pas]      the file is opened and parsed }

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, MainWindow, LexerUnit, Pas_Parser, Pas_Product;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  if ParamCount > 0 then
  begin
    MainForm.OpenFile (ParamStr (1));
    MainForm.ParseEditor (MainForm.CurrentEditor);
  end;
  Application.Run;
end.
