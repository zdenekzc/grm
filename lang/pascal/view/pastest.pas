{ pastest.pas - command line test of the Pascal parser and product generated from lang/pas.g
  (grm/cparser.py --pascal, cproduct.py --pascal; lexer lexerunit.pas):

     pastest file.pas ...        parse each file, print "OK file" or the error
     pastest -p file.pas         parse and print the source again (product)
     pastest -s file.pas         parse, semantics (passem.pas): numbers of symbols, names
                                 not found (other units, inside "with"), expressions and
                                 their types, type mismatches of assignments
     pastest -u file.pas         as -s, and the expressions of unknown type }

program pastest;

{$mode objfpc}{$H+}

uses
  SysUtils, Generics.Collections, LexerUnit, Pas_Parser, Pas_Product, PasSem;

var
  i: integer;
  print, sem, bad, listUnknown: boolean;
  s: TSemantics;
  k, inWith, unknown: integer;
  pair: specialize TPair<CmmBasic, TSemType>;
  p: Parser;
  tree: TModule;
  out: Product;

begin
  print := false;
  sem := false;
  listUnknown := false;
  bad := false;
  for i := 1 to ParamCount do
    if ParamStr (i) = '-p' then
      print := true
    else if ParamStr (i) = '-s' then
      sem := true
    else if ParamStr (i) = '-u' then
    begin
      sem := true;
      listUnknown := true;
    end
    else
    begin
      p := Parser.Create;
      try
        try
          p.openFile (ParamStr (i));
          p.nextToken;
          tree := p.parse_module_decl;
          if sem then
          begin
            s := TSemantics.Create;
            s.searchDir := ExtractFilePath (ParamStr (i));
            s.analyze (tree);
            inWith := 0;
            for k := 0 to High (s.unresolved) do
              if s.unresolved [k].inWith then Inc (inWith)
              else writeln ('  not found: ', s.unresolved [k].name, ' (line ', s.unresolved [k].node.src_line, ')');
            unknown := 0;
            for pair in s.exprTypes do
              if pair.Value.tag = UnknownTyp then
              begin
                Inc (unknown);
                if listUnknown then
                  writeln ('  unknown type: ', pair.Key.type_name, ' (line ', pair.Key.src_line, ')');
              end;
            for k := 0 to High (s.mismatches) do
              writeln ('  type: ', s.mismatches [k].name, ' (line ', s.mismatches [k].node.src_line, ')');
            writeln ('SEM ', ParamStr (i), ': ', s.defs.Count, ' declarations, ', s.refs.Count, ' names, ',
                     Length (s.unresolved) - inWith, ' not found, ', inWith, ' in with, ',
                     s.exprTypes.Count, ' expressions, ', unknown, ' of unknown type, ',
                     Length (s.mismatches), ' type mismatches');
            s.Free;
          end
          else if print then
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
