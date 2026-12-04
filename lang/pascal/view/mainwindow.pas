{ mainwindow.pas - Pascal View: small IDE for the Pascal parser generated from lang/pas.g
  (grm cparser.py --pascal, pas_parser.pas; lexer lexerunit.pas), like lang/vala/view.

  Compile > Parse (F9): the source of the current editor page is parsed, the AST is shown
  in the tree on the left (generated subitems), the properties of the selected node on the
  right (generated properties); selecting a node moves the editor caret to its position.
  A syntax error is written to the info panel and the caret moves to it. }

unit MainWindow;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Menus, Grids, SynHighlighterPas, SynEdit,
  LexerUnit, Pas_Parser;

type

  { TMainForm }

  TMainForm = class(TForm)
    MainMenu: TMainMenu;
    FileMenu: TMenuItem;
    EditMenu: TMenuItem;
    CompileMenu: TMenuItem;
    Info: TMemo;
    ParseMenuItem: TMenuItem;
    MenuSeparator: TMenuItem;
    OpenMenuItem: TMenuItem;
    CentralPanel: TPanel;
    Edit: TSynEdit;
    PascalSyntax: TSynPasSyn;
    HorizontalSplitter: TSplitter;
    TabControl: TPageControl;
    SaveMenuItem: TMenuItem;
    QuitMenuItem: TMenuItem;
    OpenDialog: TOpenDialog;
    SaveDialog: TSaveDialog;
    LeftSplitter: TSplitter;
    RightSplitter: TSplitter;
    StatusBar: TStatusBar;
    EditPage: TTabSheet;
    PropertyGrid: TStringGrid;
    TreeView: TTreeView;

    procedure OpenMenuItemClick(Sender: TObject);
    procedure QuitMenuItemClick(Sender: TObject);
    procedure ParseMenuItemClick(Sender: TObject);
    procedure SaveMenuItemClick(Sender: TObject);
    procedure TreeViewSelectionChanged(Sender: TObject);

  private
    parsedEditor: TSynEdit;      // editor of the shown tree
    procedure AddPage (title: string; control: TControl);
    procedure AddNode (up: TTreeNode; role: string; node: CmmBasic; depth: integer);
  public
    function CurrentEditor: TSynEdit;
    procedure OpenFile (fileName: string);
    function ParseEditor (editor: TSynEdit): boolean;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

type
  { subitems of a node (TreeIfc) }
  TSubItems = class (TreeIfc)
  public
    names: array of string;
    nodes: array of CmmBasic;
    procedure add (name: string; value: CmmBasic); override;
  end;

  { properties of a node into the grid (PropertyIfc) }
  TPropFiller = class (PropertyIfc)
  public
    grid: TStringGrid;
    procedure row (name, value: string);
    procedure add_int (name: string; value: int64); override;
    procedure add_bool (name: string; value: boolean); override;
    procedure add_string (name: string; value: string); override;
    procedure add_pointer (name: string; value: CmmBasic); override;
    procedure add_unknown (name: string); override;
  end;

procedure TSubItems.add (name: string; value: CmmBasic);
var
  n: integer;
begin
  n := Length (nodes);
  SetLength (names, n + 1);
  SetLength (nodes, n + 1);
  names [n] := name;
  nodes [n] := value;
end;

procedure TPropFiller.row (name, value: string);
var
  r: integer;
begin
  r := grid.RowCount;
  grid.RowCount := r + 1;
  grid.Cells [0, r] := name;
  grid.Cells [1, r] := value;
end;

procedure TPropFiller.add_int (name: string; value: int64);
begin
  row (name, IntToStr (value));
end;

procedure TPropFiller.add_bool (name: string; value: boolean);
begin
  row (name, BoolToStr (value, 'true', 'false'));
end;

procedure TPropFiller.add_string (name: string; value: string);
begin
  row (name, value);
end;

procedure TPropFiller.add_pointer (name: string; value: CmmBasic);
begin
  if value <> nil then row (name, value.type_name)
  else row (name, 'nil');
end;

procedure TPropFiller.add_unknown (name: string);
begin
  row (name, '?');
end;

{ TMainForm }

procedure TMainForm.AddPage (title: string; control: TControl);
var
  page: TTabSheet;
begin
  page := TabControl.AddTabSheet;
  page.Caption := title;
  page.InsertControl (control);
  control.Align := alClient;
  TabControl.ActivePage := page;
end;

function TMainForm.CurrentEditor: TSynEdit;
var
  page: TTabSheet;
  i: integer;
begin
  result := nil;
  page := TabControl.ActivePage;
  if page <> nil then
    for i := 0 to page.ControlCount - 1 do
      if page.Controls [i] is TSynEdit then
        result := TSynEdit (page.Controls [i]);
end;

procedure TMainForm.OpenFile (fileName: string);
var
  editor: TSynEdit;
begin
  editor := TSynEdit.Create (self);
  editor.Highlighter := PascalSyntax;
  editor.Lines.LoadFromFile (fileName);
  AddPage (ExtractFileName (fileName), editor);
  editor.Hint := fileName;
end;

procedure TMainForm.OpenMenuItemClick (Sender: TObject);
begin
  if OpenDialog.Execute then
  begin
    OpenFile (OpenDialog.FileName);
    ParseEditor (CurrentEditor);
  end;
end;

procedure TMainForm.SaveMenuItemClick (Sender: TObject);
var
  editor: TSynEdit;
begin
  editor := CurrentEditor;
  if (editor <> nil) and SaveDialog.Execute then
    editor.Lines.SaveToFile (SaveDialog.FileName);
end;

procedure TMainForm.QuitMenuItemClick (Sender: TObject);
begin
  Close;
end;

{ tree: node text = role and type, Data = node }
procedure TMainForm.AddNode (up: TTreeNode; role: string; node: CmmBasic; depth: integer);
var
  item: TTreeNode;
  sub: TSubItems;
  i: integer;
  label_text: string;
begin
  label_text := node.type_name;
  if role <> '' then label_text := role + ': ' + label_text;
  item := TreeView.Items.AddChildObject (up, label_text, node);
  if depth > 200 then exit;   // protection against cycles
  sub := TSubItems.Create;
  try
    node.subitems (sub);
    for i := 0 to High (sub.nodes) do
      AddNode (item, sub.names [i], sub.nodes [i], depth + 1);
  finally
    sub.Free;
  end;
end;

function TMainForm.ParseEditor (editor: TSynEdit): boolean;
var
  p: Parser;
  tree: TModule;
begin
  result := false;
  if editor = nil then exit;
  TreeView.Items.Clear;
  PropertyGrid.RowCount := 1;
  parsedEditor := editor;
  p := Parser.Create;
  try
    try
      p.openString (editor.Lines.Text);
      p.nextToken;
      tree := p.parse_module_decl;
      TreeView.Items.BeginUpdate;
      AddNode (nil, '', tree, 0);
      TreeView.Items.EndUpdate;
      if TreeView.Items.Count > 0 then TreeView.Items [0].Expand (false);
      Info.Append ('parsed ' + editor.Hint);
      result := true;
    except
      on e: ELexerError do
      begin
        Info.Append (editor.Hint + ':' + e.Message);
        editor.CaretXY := Point (e.col, e.line);
        editor.SetFocus;
      end;
      on e: Exception do
        Info.Append (editor.Hint + ': ' + e.Message);
    end;
  finally
    p.Free;
  end;
end;

procedure TMainForm.ParseMenuItemClick (Sender: TObject);
begin
  ParseEditor (CurrentEditor);
end;

procedure TMainForm.TreeViewSelectionChanged (Sender: TObject);
var
  node: CmmBasic;
  fill: TPropFiller;
begin
  PropertyGrid.RowCount := 1;
  if TreeView.Selected = nil then exit;
  node := CmmBasic (TreeView.Selected.Data);
  if node = nil then exit;
  fill := TPropFiller.Create;
  try
    fill.grid := PropertyGrid;
    fill.row ('type', node.type_name);
    node.properties (fill);
  finally
    fill.Free;
  end;
  if (parsedEditor <> nil) and (node.src_line > 0) then
  begin
    parsedEditor.CaretXY := Point (node.src_col, node.src_line);
    StatusBar.SimpleText := 'Line ' + IntToStr (node.src_line) + ', Col ' + IntToStr (node.src_col);
  end;
end;

end.
