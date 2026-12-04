{ pastest.pas - command line test of the Pascal parser and product generated from lang/pas.g
  (grm/cparser.py --pascal, cproduct.py --pascal; lexer lexerunit.pas):

     pastest file.pas ...        parse each file, print "OK file" or the error
     pastest -p file.pas         parse and print the source again (product) }

program pastest;

{$mode objfpc}{$H+}

uses
  SysUtils, LexerUnit, Pas_Parser, Pas_Product;

var
  i: integer;
  print, bad: boolean;
  p: Parser;
  tree: TModule;
  out: Product;

begin
  print := false;
  bad := false;
  for i := 1 to ParamCount do
    if ParamStr (i) = '-p' then
      print := true
    else
    begin
      p := Parser.Create;
      try
        try
          p.openFile (ParamStr (i));
          p.nextToken;
          tree := p.parse_module_decl;
          if print then
          begin
            out := Product.Create;
            out.send_module_decl (tree);
            writeln (out.toString);
            out.Free;
          end
          else
            writeln ('OK ', ParamStr (i));
        except
          on e: Exception do
          begin
            writeln (ParamStr (i), ':', e.Message);
            if print then DumpExceptionBackTrace (System.StdOut);
            bad := true;
          end;
        end;
      finally
        p.Free;
      end;
    end;
  if bad then Halt (1);
end.
