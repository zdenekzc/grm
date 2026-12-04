package jview;

import java.awt.BorderLayout;
import java.awt.Cursor;
import java.awt.Font;
import java.awt.event.ActionEvent;
import java.awt.event.InputEvent;
import java.awt.event.KeyEvent;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.io.File;
import java.io.IOException;
import java.lang.reflect.Field;
import java.net.URISyntaxException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import javax.swing.JComponent;
import javax.swing.JFileChooser;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JMenu;
import javax.swing.JMenuBar;
import javax.swing.JMenuItem;
import javax.swing.JOptionPane;
import javax.swing.JScrollPane;
import javax.swing.JSplitPane;
import javax.swing.JTabbedPane;
import javax.swing.JTable;
import javax.swing.JTextArea;
import javax.swing.JTree;
import javax.swing.KeyStroke;
import javax.swing.SwingUtilities;
import javax.swing.table.DefaultTableModel;
import javax.swing.tree.DefaultMutableTreeNode;
import javax.swing.tree.DefaultTreeModel;
import javax.swing.tree.TreePath;

/* Swing IDE for the Java parser generated from cmm.g.
 *
 * The generated Java AST has public fields rather than subitems() and
 * properties() hooks. Reflection supplies the same trees and property
 * table as vala-view, fltk-view and csharp-view.
 */
public class MainWindow extends JFrame
{
   private static final long serialVersionUID = 1L;

   private static class SourceDocument
   {
      final File file;
      final JTextArea editor;
      final JScrollPane page;

      SourceDocument (File file, JTextArea editor, JScrollPane page)
      {
         this.file = file;
         this.editor = editor;
         this.page = page;
         this.page.setName (file.getName ());
      }
   }

   private static class NodeItem
   {
      final CmmBasic node;
      final String label;

      NodeItem (String label, CmmBasic node)
      {
         this.node = node;
         this.label = label;
      }

      public String toString () { return label; }
   }

   private static class ChildEntry
   {
      final String name;
      final CmmBasic node;

      ChildEntry (String name, CmmBasic node)
      {
         this.name = name;
         this.node = node;
      }
   }

   private static class ProductResult
   {
      String output = "";
      String error = "";
      boolean success = false;
   }

   private final Map<String, SourceDocument> openFiles =
      new LinkedHashMap<String, SourceDocument> ();
   private final JTabbedPane sourceTabs = new JTabbedPane ();
   private final JTree classTree = new JTree (
      new DefaultTreeModel (new DefaultMutableTreeNode ("Classes")));
   private final JTree astTree = new JTree (
      new DefaultTreeModel (new DefaultMutableTreeNode ("AST")));
   private final DefaultTableModel propertyModel =
      new DefaultTableModel (new String [] { "Property", "Value" }, 0)
      {
         private static final long serialVersionUID = 1L;
         public boolean isCellEditable (int row, int column) { return false; }
      };
   private final JTable propertyTable = new JTable (propertyModel);
   private final JTextArea outputEditor = newEditor (true);
   private final JScrollPane outputPage = new JScrollPane (outputEditor);
   private final JLabel statusLabel = new JLabel (" ");
   private SourceDocument parsedDocument;

   public MainWindow (String [] args)
   {
      super ("Java View (cmm)");
      setDefaultCloseOperation (JFrame.EXIT_ON_CLOSE);
      setSize (1280, 800);
      setLocationRelativeTo (null);

      buildLayout (buildMenu ());
      loadArguments (args);
   }

   private JMenuBar buildMenu ()
   {
      JMenuBar menuBar = new JMenuBar ();
      JMenu fileMenu = new JMenu ("File");
      fileMenu.setMnemonic (KeyEvent.VK_F);

      fileMenu.add (menuItem ("Open .cc", KeyEvent.VK_O,
         new Runnable () { public void run () { openFile (); } }));
      fileMenu.add (menuItem ("Save", KeyEvent.VK_S,
         new Runnable () { public void run () { saveFile (); } }));
      fileMenu.addSeparator ();
      fileMenu.add (menuItem ("Parse C--", KeyEvent.VK_P,
         new Runnable () { public void run () { parseCurrent (); } }));
      fileMenu.addSeparator ();
      fileMenu.add (menuItem ("Quit", KeyEvent.VK_Q,
         new Runnable () { public void run () { dispose (); } }));
      menuBar.add (fileMenu);
      return menuBar;
   }

   private JMenuItem menuItem (String text, int key, final Runnable action)
   {
      JMenuItem item = new JMenuItem (text);
      item.setAccelerator (KeyStroke.getKeyStroke (key,
         InputEvent.CTRL_DOWN_MASK));
      item.addActionListener (e -> action.run ());
      return item;
   }

   private void buildLayout (JMenuBar menuBar)
   {
      setJMenuBar (menuBar);

      classTree.setRootVisible (false);
      classTree.setShowsRootHandles (true);
      astTree.setRootVisible (true);
      for (JTree tree : new JTree [] { classTree, astTree }) {
         tree.addTreeSelectionListener (e -> treeSelection (tree));
         tree.addMouseListener (new MouseAdapter ()
         {
            public void mouseClicked (MouseEvent e)
            {
               if (e.getClickCount () == 2)
                  treeDoubleClick (tree, e);
            }
         });
      }

      JTabbedPane treeTabs = new JTabbedPane ();
      treeTabs.addTab ("Classes", new JScrollPane (classTree));
      treeTabs.addTab ("AST", new JScrollPane (astTree));

      outputPage.setName ("Parser output");
      sourceTabs.addTab ("Parser output", outputPage);

      propertyTable.setAutoResizeMode (JTable.AUTO_RESIZE_LAST_COLUMN);
      propertyTable.getColumnModel ().getColumn (0).setPreferredWidth (130);
      propertyTable.getColumnModel ().getColumn (1).setPreferredWidth (170);

      JSplitPane rightSplit = new JSplitPane (JSplitPane.HORIZONTAL_SPLIT,
         sourceTabs, new JScrollPane (propertyTable));
      rightSplit.setResizeWeight (1.0);
      rightSplit.setContinuousLayout (true);
      JSplitPane outerSplit = new JSplitPane (JSplitPane.HORIZONTAL_SPLIT,
         treeTabs, rightSplit);
      outerSplit.setResizeWeight (0.0);
      outerSplit.setContinuousLayout (true);

      add (outerSplit, BorderLayout.CENTER);
      add (statusLabel, BorderLayout.SOUTH);

      SwingUtilities.invokeLater (() -> {
         outerSplit.setDividerLocation (160);
         rightSplit.setDividerLocation (Math.max (200,
            rightSplit.getWidth () - 300));
      });

      getRootPane ().getInputMap (JComponent.WHEN_IN_FOCUSED_WINDOW).put (
         KeyStroke.getKeyStroke (KeyEvent.VK_F5, 0), "parse-cmm");
      getRootPane ().getActionMap ().put ("parse-cmm",
         new javax.swing.AbstractAction ()
         {
            private static final long serialVersionUID = 1L;
            public void actionPerformed (ActionEvent e) { parseCurrent (); }
         });
   }

   private static JTextArea newEditor (boolean readOnly)
   {
      JTextArea editor = new JTextArea ();
      editor.setEditable (!readOnly);
      editor.setFont (new Font (Font.MONOSPACED, Font.PLAIN, 14));
      editor.setLineWrap (false);
      editor.setTabSize (4);
      return editor;
   }

   /* ---------------------------------------------------------------- */
   /* Project files and source tabs                                     */

   private static File projectRoot ()
   {
      try {
         File codeDir = new File (MainWindow.class.getProtectionDomain ()
            .getCodeSource ().getLocation ().toURI ()).getCanonicalFile ();
         File viewDir = codeDir.getName ().equals (".build") ?
            codeDir.getParentFile () : codeDir;
         return viewDir.getParentFile ().getParentFile ().getParentFile ();
      } catch (URISyntaxException | IOException e) {
         return new File (System.getProperty ("user.dir"));
      }
   }

   private File absoluteFile (String fileName)
   {
      File file = new File (fileName);
      if (!file.isAbsolute ())
         file = new File (projectRoot (), fileName);
      return file.getAbsoluteFile ();
   }

   private void openFile ()
   {
      JFileChooser chooser = new JFileChooser (projectRoot ());
      chooser.setDialogTitle ("Open a .cc file");
      if (chooser.showOpenDialog (this) == JFileChooser.APPROVE_OPTION)
         openPath (chooser.getSelectedFile ().getPath ());
   }

   private SourceDocument openPath (String fileName)
   {
      String key = absoluteFile (fileName).getPath ();
      SourceDocument found = openFiles.get (key);
      if (found != null) {
         sourceTabs.setSelectedComponent (found.page);
         return found;
      }

      try {
         File file = new File (key);
         String text = new String (Files.readAllBytes (file.toPath ()),
            StandardCharsets.UTF_8);
         JTextArea editor = newEditor (false);
         editor.setText (text);
         editor.setCaretPosition (0);
         JScrollPane page = new JScrollPane (editor);
         SourceDocument document = new SourceDocument (file, editor, page);
         sourceTabs.addTab (file.getName (), page);
         sourceTabs.setToolTipTextAt (sourceTabs.indexOfComponent (page), key);
         sourceTabs.setSelectedComponent (page);
         openFiles.put (key, document);
         statusLabel.setText (key);
         return document;
      } catch (IOException e) {
         showError ("Cannot open file", e);
         return null;
      }
   }

   private SourceDocument currentDocument ()
   {
      for (SourceDocument document : openFiles.values ())
         if (sourceTabs.getSelectedComponent () == document.page)
            return document;
      return null;
   }

   private void saveFile ()
   {
      SourceDocument document = currentDocument ();
      if (document == null)
         return;
      try {
         Files.write (document.file.toPath (),
            document.editor.getText ().getBytes (StandardCharsets.UTF_8));
         statusLabel.setText ("Saved " + document.file.getPath ());
      } catch (IOException e) {
         showError ("Cannot save file", e);
      }
   }

   private void loadArguments (String [] args)
   {
      boolean parse = false;
      boolean noDefault = false;
      boolean opened = false;
      for (String arg : args) {
         if (arg.equals ("--parse"))
            parse = true;
         else if (arg.equals ("--no-default"))
            noDefault = true;
         else
            opened |= openPath (arg) != null;
      }
      if (!opened && !noDefault)
         openPath ("tests/parsers/cmm_demo.cc");
      if (parse)
         parseCurrent ();
   }

   /* ---------------------------------------------------------------- */
   /* Parser and product                                                */

   public void parseCurrent ()
   {
      SourceDocument document = currentDocument ();
      if (document == null) {
         showOutput ("<no source open>");
         return;
      }

      Cursor oldCursor = getCursor ();
      setCursor (Cursor.getPredefinedCursor (Cursor.WAIT_CURSOR));
      try {
         parsedDocument = document;
         classTree.setModel (new DefaultTreeModel (
            new DefaultMutableTreeNode ("Classes")));
         astTree.setModel (new DefaultTreeModel (
            new DefaultMutableTreeNode ("AST")));
         propertyModel.setRowCount (0);

         CmmStatSect tree = null;
         String parseError = "";
         try {
            Parser parser = new Parser ();
            parser.openString (document.editor.getText ());
            parser.nextToken ();
            tree = parser.parse_declaration_list ();
         } catch (Exception e) {
            parseError = e.getMessage () == null ? e.toString () : e.getMessage ();
         }

         if (tree != null) {
            DefaultMutableTreeNode root = new DefaultMutableTreeNode (
               new NodeItem (tree.getClass ().getSimpleName (), tree));
            addAstChildren (root, tree, 0, newAncestorSet ());
            DefaultTreeModel astModel = new DefaultTreeModel (root);
            astTree.setModel (astModel);
            astTree.expandPath (new TreePath (root));

            DefaultMutableTreeNode classRoot =
               new DefaultMutableTreeNode ("Classes");
            walkForClasses (tree, classRoot, 0, newAncestorSet ());
            DefaultTreeModel classModel = new DefaultTreeModel (classRoot);
            classTree.setModel (classModel);
            expandAll (classTree);
            astTree.setSelectionPath (new TreePath (root));
            fillProperties (tree);
         }

         String localProduct = "";
         if (tree != null) {
            try {
               Product product = new Product ();
               product.send_declaration_list (tree);
               localProduct = product.toString ();
            } catch (Exception e) {
               localProduct = "Java product error: " + e;
            }
         }

         /* product.py supplies real compiler predicates; the generated
          * Java parser alone has predicate stubs for complex examples. */
         ProductResult external = runPythonProduct (document.file);
         String output = external.success && external.output.length () > 0 ?
            external.output : localProduct;
         if (!external.success && external.error.length () > 0) {
            if (output.length () > 0)
               output = external.error + System.lineSeparator () + output;
            else
               output = external.error;
         }
         if (output.length () == 0)
            output = "<no parser output>";
         if (parseError.length () > 0)
            output = "Java parser: " + parseError + System.lineSeparator () +
                     "---" + System.lineSeparator () + output;

         showOutput (output);
         statusLabel.setText (tree != null ? "Parsed " + document.file :
                                            "Parse error: " + parseError);
      } finally {
         setCursor (oldCursor);
      }
   }

   private ProductResult runPythonProduct (File source)
   {
      ProductResult result = new ProductResult ();
      try {
         File script = new File (projectRoot (), "lang/vala/view/product.py");
         Process process = new ProcessBuilder ("python3",
            script.getPath (), source.getPath ())
            .directory (projectRoot ())
            .redirectErrorStream (true).start ();
         result.output = new String (process.getInputStream ().readAllBytes (),
            StandardCharsets.UTF_8);
         int status = process.waitFor ();
         result.success = status == 0;
         if (!result.success)
            result.error = result.output;
      } catch (IOException | InterruptedException e) {
         if (e instanceof InterruptedException)
            Thread.currentThread ().interrupt ();
         result.error = "Cannot run product.py: " + e;
      }
      return result;
   }

   private void showOutput (String text)
   {
      outputEditor.setText (text);
      outputEditor.setCaretPosition (0);
      sourceTabs.setSelectedComponent (outputPage);
   }

   private void showError (String title, Exception e)
   {
      JOptionPane.showMessageDialog (this, e.getMessage (), title,
         JOptionPane.ERROR_MESSAGE);
   }

   /* ---------------------------------------------------------------- */
   /* Generic AST reflection                                            */

   private static List<Field> nodeFields (CmmBasic node)
   {
      List<Field> result = new ArrayList<Field> ();
      for (Class<?> type = node.getClass (); type != Object.class;
           type = type.getSuperclass ()) {
         for (Field field : type.getDeclaredFields ())
            if (java.lang.reflect.Modifier.isPublic (field.getModifiers ()))
               result.add (field);
      }
      return result;
   }

   private static List<ChildEntry> childNodes (CmmBasic node)
   {
      List<ChildEntry> result = new ArrayList<ChildEntry> ();
      try {
         for (Field field : nodeFields (node)) {
            Object value = field.get (node);
            if (value instanceof CmmBasic) {
               result.add (new ChildEntry (field.getName (), (CmmBasic) value));
            } else if (value instanceof Iterable<?>) {
               int index = 0;
               for (Object item : (Iterable<?>) value) {
                  if (item instanceof CmmBasic) {
                     result.add (new ChildEntry (field.getName () + "[" + index +
                        "]", (CmmBasic) item));
                  }
                  index++;
               }
            }
         }
      } catch (IllegalAccessException e) {
         throw new IllegalStateException (e);
      }
      return result;
   }

   private static Set<CmmBasic> newAncestorSet ()
   {
      return Collections.newSetFromMap (
         new IdentityHashMap<CmmBasic, Boolean> ());
   }

   private static void addAstChildren (DefaultMutableTreeNode parent,
      CmmBasic node, int depth, Set<CmmBasic> ancestors)
   {
      if (depth > 30 || ancestors.contains (node))
         return;
      ancestors.add (node);
      for (ChildEntry entry : childNodes (node)) {
         DefaultMutableTreeNode child = new DefaultMutableTreeNode (
            new NodeItem (entry.name + ": " +
               entry.node.getClass ().getSimpleName (), entry.node));
         parent.add (child);
         addAstChildren (child, entry.node, depth + 1, ancestors);
      }
      ancestors.remove (node);
   }

   /* ---------------------------------------------------------------- */
   /* Classes tree                                                      */

   private static void walkForClasses (CmmBasic node,
      DefaultMutableTreeNode parent, int depth, Set<CmmBasic> ancestors)
   {
      if (depth > 30 || ancestors.contains (node))
         return;
      ancestors.add (node);

      if (node instanceof CmmClassDecl) {
         CmmClassDecl cls = (CmmClassDecl) node;
         String name = cls.simp_name == null ? "?" : cls.simp_name.id;
         DefaultMutableTreeNode classNode = new DefaultMutableTreeNode (
            new NodeItem ("class " + name, cls));
         parent.add (classNode);
         if (cls.members != null)
            for (CmmStat stat : cls.members.items)
               addClassItem (classNode, stat, depth + 1, ancestors);
         ancestors.remove (node);
         return;
      }

      for (ChildEntry entry : childNodes (node))
         walkForClasses (entry.node, parent, depth + 1, ancestors);
      ancestors.remove (node);
   }

   private static void addClassItem (DefaultMutableTreeNode parent,
      CmmStat stat, int depth, Set<CmmBasic> ancestors)
   {
      if (stat instanceof CmmClassDecl) {
         walkForClasses (stat, parent, depth, ancestors);
         return;
      }
      if (!(stat instanceof CmmSimpleDecl))
         return;
      CmmSimpleDecl declaration = (CmmSimpleDecl) stat;
      for (CmmSimpleItem item : declaration.items) {
         if (item == null || item.declarator == null)
            continue;
         String name = declaratorName (item.declarator);
         if (name.length () == 0)
            continue;
         DefaultMutableTreeNode child = new DefaultMutableTreeNode (
            new NodeItem (name + (declaration.body != null ? " ()" : ""),
               declaration));
         parent.add (child);
      }
   }

   private static String declaratorName (CmmDeclarator declarator)
   {
      if (declarator instanceof CmmBasicDeclarator) {
         CmmBasicDeclarator basic = (CmmBasicDeclarator) declarator;
         return basic.qual_name instanceof CmmSimpleName ?
            ((CmmSimpleName) basic.qual_name).id : "";
      }
      for (ChildEntry entry : childNodes (declarator)) {
         if (entry.node instanceof CmmDeclarator) {
            String result = declaratorName ((CmmDeclarator) entry.node);
            if (result.length () > 0)
               return result;
         }
      }
      return "";
   }

   /* ---------------------------------------------------------------- */
   /* Properties and source navigation                                  */

   private static NodeItem selectedNode (JTree tree)
   {
      TreePath path = tree.getSelectionPath ();
      if (path == null)
         return null;
      Object value = ((DefaultMutableTreeNode) path.getLastPathComponent ())
         .getUserObject ();
      return value instanceof NodeItem ? (NodeItem) value : null;
   }

   private void treeSelection (JTree tree)
   {
      NodeItem item = selectedNode (tree);
      if (item != null)
         fillProperties (item.node);
   }

   private static String valueText (Object value)
   {
      if (value == null)
         return "null";
      if (value instanceof CmmBasic)
         return value.getClass ().getSimpleName ();
      if (value instanceof Collection<?>)
         return value.getClass ().getSimpleName () + "[" +
            ((Collection<?>) value).size () + "]";
      return value.toString ();
   }

   private void fillProperties (CmmBasic node)
   {
      propertyModel.setRowCount (0);
      try {
         for (Field field : nodeFields (node))
            propertyModel.addRow (new Object [] {
               field.getName (), valueText (field.get (node)) });
      } catch (IllegalAccessException e) {
         throw new IllegalStateException (e);
      }
   }

   private void treeDoubleClick (JTree tree, MouseEvent event)
   {
      TreePath path = tree.getPathForLocation (event.getX (), event.getY ());
      if (path == null)
         return;
      tree.setSelectionPath (path);
      NodeItem item = selectedNode (tree);
      if (item != null)
         jumpToNode (item.node);
   }

   private void jumpToNode (CmmBasic node)
   {
      if (parsedDocument == null || node.src_line <= 0)
         return;
      JTextArea editor = parsedDocument.editor;
      try {
         int start = editor.getLineStartOffset (node.src_line - 1);
         int end = editor.getLineEndOffset (node.src_line - 1);
         sourceTabs.setSelectedComponent (parsedDocument.page);
         editor.requestFocusInWindow ();
         editor.select (start, end);
         editor.scrollRectToVisible (editor.modelToView2D (start).getBounds ());
      } catch (javax.swing.text.BadLocationException ignored) {
         // A node outside the edited text has no source selection.
      }
   }

   private static void expandAll (JTree tree)
   {
      for (int row = 0; row < tree.getRowCount (); row++)
         tree.expandRow (row);
   }

   public static void main (final String [] args)
   {
      SwingUtilities.invokeLater (() -> new MainWindow (args).setVisible (true));
   }
}
