#ifndef VIEW_H
#define VIEW_H

#include <qmainwindow.h>

#include <qtabwidget.h>
#include <qsplitter.h>

#include "edit.h"
#include "tree.h"
// #include "property.h"

#include <qmap.h>

#include <qlistview.h>
#include <qtextbrowser.h>

#include <qtable.h>

#include <string>
#include <vector>

// typedef QListView Tree;
// typedef QTextEdit Edit;
typedef QTable PropertyTable;

/* ---------------------------------------------------------------------- */

class CmmBasic;
class CmmStat;
class CmmDeclarator;
class ClassWalker;
class NameWalker;

class Window : public QMainWindow
{
    Q_OBJECT

public:
    Window (QWidget * parent = NULL);
    ~ Window ();

private :
    QPopupMenu * fileMenu;
    QPopupMenu * viewMenu;
    QPopupMenu * runMenu;

    Tree * tree;          // AST
    Tree * class_tree;    // tridy a deklarace
    QSplitter * tree_split;   // dva stromy pod sebou
    PropertyTable * prop;

    QTabWidget * tabs;
    QTextBrowser * empty_edit;

    QSplitter * vsplitter;
    QSplitter * hsplitter;

    QMap < QString, Edit * > sourceEditors;

public:
    QTextView * info;

private:
    std::vector<CmmBasic *> ast_nodes;
    bool parse_ok;
    QString parse_error;
    QString output_text;

    void readFile (Edit * edit, QString fileName);

    Edit * getEditor ();
    QString getEditorFileName (Edit * edit);
    QString getCurrentFileName ();
    QString getCurrentText ();

    void fillProperties (CmmBasic * node);
    void jumpToNode (CmmBasic * node);
    void showStatus (const QString & msg);

    // strom trid: tridy, jejich clenove a metody (jako fltk-view)
    QListViewItem * addClassItem (QListViewItem * parent,
                                  const std::string & label, CmmBasic * node);
    void walkClasses (CmmBasic * node, QListViewItem * parent, int depth);
    void classItem (QListViewItem * parent, CmmStat * stat, int depth);
    std::string declaratorName (CmmDeclarator * declarator);

    friend class ClassWalker;
    friend class NameWalker;

    QPopupMenu * addTopMenu (QString title);
    void addMenuItem (QPopupMenu * menu, QString title, QObject * obj, const char * slot, const char * shortcut = NULL);
    void addView (QString title, QWidget * widget);

public:
    Edit * openEditor (QString fileName);
    void openSource (QString fileName);
    void loadUI (QString fileName);
    void removeEmptyEditor ();

    int astCount () const { return (int) ast_nodes.size (); }
    bool parseSuccess () const { return parse_ok; }
    QString outputText () const { return output_text; }
    QString errorText () const { return parse_error; }

public slots:
    void openFile ();
    void parseSource ();
    void treeSelectionChanged (QListViewItem * item);
    void quit ();


    void runTKit ();

    void runCompiler ();
    void runDebugger ();
    void runPython ();
    void runShell ();
};

/* ---------------------------------------------------------------------- */

#endif // VIEW_H
