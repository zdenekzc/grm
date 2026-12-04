using System;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

namespace SharpView
{
   /* Small WinForms IDE for the C# parser generated from cmm.g.
    *
    * C# AST nodes do not have the generated subitems()/properties()
    * methods used by vala-view and fltk-view. Their public fields carry
    * the same information, so the two trees and the property table are
    * built by reflection.
    */
   public class MainWindow : Form
   {
      private sealed class SourceDocument
      {
         public string FileName;
         public TextBox Editor;
         public TabPage Page;
      }

      private readonly Dictionary<string, SourceDocument> openFiles =
         new Dictionary<string, SourceDocument> (StringComparer.Ordinal);
      private readonly TabControl sourceTabs = new TabControl ();
      private readonly TreeView classTree = new TreeView ();
      private readonly TreeView astTree = new TreeView ();
      private readonly DataGridView propertyTable = new DataGridView ();
      private readonly TextBox outputEditor = NewEditor (true);
      private readonly ToolStripStatusLabel statusLabel =
         new ToolStripStatusLabel ();
      private TabPage outputPage;
      private SourceDocument parsedDocument;

      public MainWindow (string [] args)
      {
         Text = "Sharp View (cmm)";
         Width = 1280;
         Height = 800;
         StartPosition = FormStartPosition.CenterScreen;

         BuildLayout (BuildMenu ());
         LoadArguments (args);
      }

      private MenuStrip BuildMenu ()
      {
         var menu = new MenuStrip ();
         var file = new ToolStripMenuItem ("&File");
         file.DropDownItems.Add (new ToolStripMenuItem (
            "&Open .cc", null, delegate { OpenFile (); }, Keys.Control | Keys.O));
         file.DropDownItems.Add (new ToolStripMenuItem (
            "&Save", null, delegate { SaveFile (); }, Keys.Control | Keys.S));
         file.DropDownItems.Add (new ToolStripSeparator ());
         file.DropDownItems.Add (new ToolStripMenuItem (
            "&Parse C--", null, delegate { ParseCurrent (); }, Keys.Control | Keys.P));
         file.DropDownItems.Add (new ToolStripMenuItem (
            "Parse C-- (F5)", null, delegate { ParseCurrent (); }, Keys.F5));
         file.DropDownItems.Add (new ToolStripSeparator ());
         file.DropDownItems.Add (new ToolStripMenuItem (
            "&Quit", null, delegate { Close (); }, Keys.Control | Keys.Q));
         menu.Items.Add (file);
         MainMenuStrip = menu;
         return menu;
      }

      private void BuildLayout (MenuStrip menu)
      {
         sourceTabs.Dock = DockStyle.Fill;

         classTree.Dock = DockStyle.Fill;
         classTree.HideSelection = false;
         astTree.Dock = DockStyle.Fill;
         astTree.HideSelection = false;
         classTree.AfterSelect += TreeAfterSelect;
         astTree.AfterSelect += TreeAfterSelect;
         classTree.NodeMouseDoubleClick += TreeNodeDoubleClick;
         astTree.NodeMouseDoubleClick += TreeNodeDoubleClick;

         var classPage = new TabPage ("Classes");
         classPage.Controls.Add (classTree);
         var astPage = new TabPage ("AST");
         astPage.Controls.Add (astTree);
         var treeTabs = new TabControl ();
         treeTabs.Dock = DockStyle.Fill;
         treeTabs.TabPages.Add (classPage);
         treeTabs.TabPages.Add (astPage);

         propertyTable.Dock = DockStyle.Fill;
         propertyTable.ReadOnly = true;
         propertyTable.AllowUserToAddRows = false;
         propertyTable.AllowUserToDeleteRows = false;
         propertyTable.AllowUserToResizeRows = false;
         propertyTable.RowHeadersVisible = false;
         propertyTable.AutoSizeRowsMode = DataGridViewAutoSizeRowsMode.None;
         propertyTable.Columns.Add ("name", "Property");
         propertyTable.Columns.Add ("value", "Value");
         propertyTable.Columns [0].Width = 130;
         propertyTable.Columns [1].AutoSizeMode =
            DataGridViewAutoSizeColumnMode.Fill;

         outputPage = new TabPage ("Parser output");
         outputPage.Controls.Add (outputEditor);
         sourceTabs.TabPages.Add (outputPage);

         var rightSplit = new SplitContainer ();
         rightSplit.Dock = DockStyle.Fill;
         rightSplit.Orientation = Orientation.Vertical;
         rightSplit.Panel1.Controls.Add (sourceTabs);
         rightSplit.Panel2.Controls.Add (propertyTable);

         var outerSplit = new SplitContainer ();
         outerSplit.Dock = DockStyle.Fill;
         outerSplit.Orientation = Orientation.Vertical;
         outerSplit.Panel1.Controls.Add (treeTabs);
         outerSplit.Panel2.Controls.Add (rightSplit);

         /* Nested WinForms splitters need their final parent size. Setting
          * their distances during construction can squeeze the editors into
          * a narrow strip, especially with a small left panel. */
         Shown += delegate {
            outerSplit.SplitterDistance = 160;
            rightSplit.SplitterDistance = Math.Max (200,
               rightSplit.Width - 300);
         };

         var status = new StatusStrip ();
         status.Items.Add (statusLabel);
         Controls.Add (outerSplit);
         Controls.Add (status);
         Controls.Add (menu);
      }

      private static TextBox NewEditor (bool readOnly)
      {
         return new TextBox {
            Multiline = true,
            ReadOnly = readOnly,
            AcceptsTab = true,
            AcceptsReturn = true,
            WordWrap = false,
            ScrollBars = ScrollBars.Both,
            Dock = DockStyle.Fill,
            Font = new Font (FontFamily.GenericMonospace, 10.0f)
         };
      }

      /* ---------------------------------------------------------------- */
      /* Project files and source tabs                                     */

      private static string ProjectRoot ()
      {
         string path = Assembly.GetExecutingAssembly ().Location;
         for (int i = 0; i < 4; i++)
            path = Path.GetDirectoryName (path);
         return path;
      }

      private string AbsolutePath (string fileName)
      {
         if (!Path.IsPathRooted (fileName))
            fileName = Path.Combine (ProjectRoot (), fileName);
         return Path.GetFullPath (fileName);
      }

      private void OpenFile ()
      {
         using (var dialog = new OpenFileDialog ()) {
            dialog.Title = "Open a .cc file";
            dialog.Filter = "C-- sources (*.cc)|*.cc|All files (*.*)|*.*";
            if (dialog.ShowDialog (this) == DialogResult.OK)
               OpenPath (dialog.FileName);
         }
      }

      private SourceDocument OpenPath (string fileName)
      {
         string path = AbsolutePath (fileName);
         SourceDocument found;
         if (openFiles.TryGetValue (path, out found)) {
            sourceTabs.SelectedTab = found.Page;
            return found;
         }

         try {
            var editor = NewEditor (false);
            editor.Text = File.ReadAllText (path);
            var page = new TabPage (Path.GetFileName (path));
            page.Controls.Add (editor);
            var document = new SourceDocument {
               FileName = path, Editor = editor, Page = page
            };
            page.Tag = document;
            sourceTabs.TabPages.Add (page);
            sourceTabs.SelectedTab = page;
            openFiles.Add (path, document);
            statusLabel.Text = path;
            return document;
         } catch (Exception e) {
            MessageBox.Show (this, e.Message, "Cannot open file",
               MessageBoxButtons.OK, MessageBoxIcon.Error);
            return null;
         }
      }

      private SourceDocument CurrentDocument ()
      {
         return sourceTabs.SelectedTab == null ?
            null : sourceTabs.SelectedTab.Tag as SourceDocument;
      }

      private void SaveFile ()
      {
         var document = CurrentDocument ();
         if (document == null)
            return;
         try {
            File.WriteAllText (document.FileName, document.Editor.Text);
            statusLabel.Text = "Saved " + document.FileName;
         } catch (Exception e) {
            MessageBox.Show (this, e.Message, "Cannot save file",
               MessageBoxButtons.OK, MessageBoxIcon.Error);
         }
      }

      private void LoadArguments (string [] args)
      {
         bool parse = false;
         bool noDefault = false;
         bool opened = false;
         foreach (string arg in args) {
            if (arg == "--parse")
               parse = true;
            else if (arg == "--no-default")
               noDefault = true;
            else {
               opened |= OpenPath (arg) != null;
            }
         }
         if (!opened && !noDefault)
            OpenPath ("tests/parsers/cmm_demo.cc");
         if (parse)
            ParseCurrent ();
      }

      /* ---------------------------------------------------------------- */
      /* Parser and product                                                */

      public void ParseCurrent ()
      {
         var document = CurrentDocument ();
         if (document == null) {
            ShowOutput ("<no source open>");
            return;
         }

         Cursor oldCursor = Cursor;
         Cursor = Cursors.WaitCursor;
         parsedDocument = document;
         classTree.Nodes.Clear ();
         astTree.Nodes.Clear ();
         propertyTable.Rows.Clear ();

         CmmStatSect tree = null;
         string parseError = "";
         try {
            var parser = new Parser ();
            parser.openString (document.Editor.Text);
            parser.nextToken ();
            tree = parser.parse_declaration_list ();
         } catch (Exception e) {
            parseError = e.Message;
         }

         if (tree != null) {
            var root = new TreeNode (tree.GetType ().Name) { Tag = tree };
            astTree.Nodes.Add (root);
            AddAstChildren (root, tree, 0, new HashSet<CmmBasic> ());
            root.Expand ();
            WalkForClasses (tree, null, 0, new HashSet<CmmBasic> ());
            classTree.ExpandAll ();
            astTree.SelectedNode = root;
            FillProperties (tree);
         }

         string localProduct = "";
         if (tree != null) {
            try {
               var product = new Product ();
               product.send_declaration_list (tree);
               localProduct = product.toString ();
            } catch (Exception e) {
               localProduct = "C# product error: " + e.Message;
            }
         }

         /* The Python compiler has the real grammar predicates. The plain
          * generated C# parser has predicate stubs and can therefore build
          * only a degraded tree for complex examples. */
         string externalError;
         string output = RunPythonProduct (document.FileName, out externalError);
         if (output.Length == 0) {
            output = localProduct;
            if (externalError.Length > 0)
               output = externalError + Environment.NewLine + output;
         }
         if (output.Length == 0)
            output = "<no parser output>";
         if (parseError.Length > 0)
            output = "C# parser: " + parseError + Environment.NewLine +
                     "---" + Environment.NewLine + output;

         ShowOutput (output);
         statusLabel.Text = tree != null ? "Parsed " + document.FileName :
                                           "Parse error: " + parseError;
         Cursor = oldCursor;
      }

      private static string QuoteArgument (string value)
      {
         return "\"" + value.Replace ("\"", "\\\"") + "\"";
      }

      private static string RunPythonProduct (string source, out string error)
      {
         error = "";
         try {
            string script = Path.Combine (ProjectRoot (),
               "lang/vala/view/product.py");
            var start = new ProcessStartInfo ("python3",
               QuoteArgument (script) + " " + QuoteArgument (source));
            start.WorkingDirectory = ProjectRoot ();
            start.UseShellExecute = false;
            start.CreateNoWindow = true;
            start.RedirectStandardOutput = true;
            start.RedirectStandardError = true;
            using (var process = Process.Start (start)) {
               string stdout = process.StandardOutput.ReadToEnd ();
               string stderr = process.StandardError.ReadToEnd ();
               process.WaitForExit ();
               if (process.ExitCode == 0)
                  return stdout;
               error = stderr.Length > 0 ? stderr : stdout;
               return "";
            }
         } catch (Exception e) {
            error = "Cannot run product.py: " + e.Message;
            return "";
         }
      }

      private void ShowOutput (string text)
      {
         outputEditor.Text = text;
         sourceTabs.SelectedTab = outputPage;
         outputEditor.SelectionStart = 0;
         outputEditor.SelectionLength = 0;
         outputEditor.ScrollToCaret ();
      }

      /* ---------------------------------------------------------------- */
      /* Generic AST reflection                                            */

      private static IEnumerable<FieldInfo> NodeFields (CmmBasic node)
      {
         /* DeclaredOnly prevents fields inherited from CmmBasic and other
          * AST bases from being returned twice. */
         for (Type type = node.GetType (); type != typeof (object);
              type = type.BaseType) {
            foreach (FieldInfo field in type.GetFields (
               BindingFlags.Instance | BindingFlags.Public |
               BindingFlags.DeclaredOnly))
               yield return field;
         }
      }

      private static IEnumerable<KeyValuePair<string, CmmBasic>>
         ChildNodes (CmmBasic node)
      {
         foreach (FieldInfo field in NodeFields (node)) {
            object value = field.GetValue (node);
            var child = value as CmmBasic;
            if (child != null) {
               yield return new KeyValuePair<string, CmmBasic> (
                  field.Name, child);
               continue;
            }
            if (value == null || value is string)
               continue;
            var sequence = value as IEnumerable;
            if (sequence == null)
               continue;
            int index = 0;
            foreach (object item in sequence) {
               var sequenceChild = item as CmmBasic;
               if (sequenceChild != null)
                  yield return new KeyValuePair<string, CmmBasic> (
                     field.Name + "[" + index + "]", sequenceChild);
               index++;
            }
         }
      }

      private static void AddAstChildren (TreeNode parent, CmmBasic node,
         int depth, HashSet<CmmBasic> ancestors)
      {
         if (depth > 30 || ancestors.Contains (node))
            return;
         ancestors.Add (node);
         foreach (var entry in ChildNodes (node)) {
            var child = new TreeNode (entry.Key + ": " +
               entry.Value.GetType ().Name) { Tag = entry.Value };
            parent.Nodes.Add (child);
            AddAstChildren (child, entry.Value, depth + 1, ancestors);
         }
         ancestors.Remove (node);
      }

      /* ---------------------------------------------------------------- */
      /* Classes tree                                                      */

      private void WalkForClasses (CmmBasic node, TreeNode parent, int depth,
         HashSet<CmmBasic> ancestors)
      {
         if (depth > 30 || ancestors.Contains (node))
            return;
         ancestors.Add (node);

         var cls = node as CmmClassDecl;
         if (cls != null) {
            string name = "?";
            var simpleName = cls.simp_name as CmmSimpleName;
            if (simpleName != null)
               name = simpleName.id;
            var classNode = AddClassNode (parent, "class " + name, cls);
            if (cls.members != null)
               foreach (CmmStat stat in cls.members.items)
                  AddClassItem (classNode, stat, depth + 1, ancestors);
            ancestors.Remove (node);
            return;
         }

         foreach (var entry in ChildNodes (node))
            WalkForClasses (entry.Value, parent, depth + 1, ancestors);
         ancestors.Remove (node);
      }

      private TreeNode AddClassNode (TreeNode parent, string label,
         CmmBasic value)
      {
         var treeNode = new TreeNode (label) { Tag = value };
         if (parent == null)
            classTree.Nodes.Add (treeNode);
         else
            parent.Nodes.Add (treeNode);
         return treeNode;
      }

      private void AddClassItem (TreeNode parent, CmmStat stat, int depth,
         HashSet<CmmBasic> ancestors)
      {
         if (stat is CmmClassDecl) {
            WalkForClasses (stat, parent, depth, ancestors);
            return;
         }
         var declaration = stat as CmmSimpleDecl;
         if (declaration == null)
            return;
         foreach (CmmSimpleItem item in declaration.items) {
            if (item == null || item.declarator == null)
               continue;
            string name = DeclaratorName (item.declarator);
            if (name.Length == 0)
               continue;
            AddClassNode (parent,
               name + (declaration.body != null ? " ()" : ""), declaration);
         }
      }

      private static string DeclaratorName (CmmDeclarator declarator)
      {
         var basic = declarator as CmmBasicDeclarator;
         if (basic != null) {
            var name = basic.qual_name as CmmSimpleName;
            return name == null ? "" : name.id;
         }
         foreach (var entry in ChildNodes (declarator)) {
            var inner = entry.Value as CmmDeclarator;
            if (inner != null) {
               string name = DeclaratorName (inner);
               if (name.Length > 0)
                  return name;
            }
         }
         return "";
      }

      /* ---------------------------------------------------------------- */
      /* Properties and source navigation                                  */

      private void TreeAfterSelect (object sender, TreeViewEventArgs e)
      {
         var node = e.Node.Tag as CmmBasic;
         if (node != null)
            FillProperties (node);
      }

      private string ValueText (object value)
      {
         if (value == null)
            return "null";
         var child = value as CmmBasic;
         if (child != null)
            return child.GetType ().Name;
         if (value is string)
            return (string) value;
         var collection = value as ICollection;
         if (collection != null)
            return value.GetType ().Name + "[" + collection.Count + "]";
         return value.ToString ();
      }

      private void FillProperties (CmmBasic node)
      {
         propertyTable.Rows.Clear ();
         foreach (FieldInfo field in NodeFields (node))
            propertyTable.Rows.Add (field.Name,
               ValueText (field.GetValue (node)));
      }

      private void TreeNodeDoubleClick (object sender,
         TreeNodeMouseClickEventArgs e)
      {
         var node = e.Node.Tag as CmmBasic;
         if (node != null)
            JumpToNode (node);
      }

      private void JumpToNode (CmmBasic node)
      {
         if (parsedDocument == null || node.src_line <= 0)
            return;
         sourceTabs.SelectedTab = parsedDocument.Page;
         TextBox editor = parsedDocument.Editor;
         int start = editor.GetFirstCharIndexFromLine (node.src_line - 1);
         if (start < 0)
            start = editor.TextLength;
         int end = editor.Text.IndexOf ('\n', start);
         if (end < 0)
            end = editor.TextLength;
         editor.Focus ();
         editor.SelectionStart = start;
         editor.SelectionLength = end - start;
         editor.ScrollToCaret ();
      }
   }
}
