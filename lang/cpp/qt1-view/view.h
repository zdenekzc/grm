#ifndef VIEW_H
#define VIEW_H

#include <qmainwindow.h>

// #include <qtabwidget.h>
#include <qsplitter.h>

#include "edit.h"
#include "tree.h"
// #include "property.h"

// #include <qmap.h>

#include <qlistview.h>
// #include <qtextbrowser.h>

#include <qtableview.h>

#include <vector>

/* ---------------------------------------------------------------------- */

class CmmBasic;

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

    Tree * tree;
    QListView * prop;

    // QTabWidget * tabs;
    Edit * edit;

    QSplitter * vsplitter;
    QSplitter * hsplitter;
    QSplitter * hsplitter2;

    // QMap < QString, Edit * > sourceEditors;

public:
    QMultiLineEdit * info;

private:
    QString currentPath;   // soubor v editoru ("" = neulozeny text)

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
    void showStatus (const char * msg);

    QPopupMenu * addTopMenu (QString title);
    void addMenuItem (QPopupMenu * menu, QString title, QObject * obj, const char * slot, const char * shortcut = NULL);
    void addView (QString title, QWidget * widget);

public:
    Edit * openEditor (QString fileName);

public:
    void openSource (const QString & fileName);

    int astCount () const { return (int) ast_nodes.size (); }
    bool parseSuccess () const { return parse_ok; }
    QString outputText () const { return output_text; }
    QString errorText () const { return parse_error; }

public slots:
    void openFile ();
    void parseSource ();
    void treeSelectionChanged (QListViewItem * item);
    void quit ();
    void runCompiler ();
    void runDebugger ();
    void runPython ();
    void runShell ();
};

/* ---------------------------------------------------------------------- */

#endif // VIEW_H
