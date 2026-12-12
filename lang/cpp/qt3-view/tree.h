#ifndef TREE_H
#define TREE_H

#include <qlistview.h>
// #include <qlistviewitem.h>
// #include <QGraphicsItem>

typedef QListView QTreeWidget;
typedef QListViewItem QTreeWidgetItem;

/* ---------------------------------------------------------------------- */

class Tree : public QTreeWidget
{
    Q_OBJECT

public:
    Tree (QWidget * parent = nullptr);
};

/* ---------------------------------------------------------------------- */

class TreeNode : public QListViewItem
{
public:
    int src_file;
    int src_line;
    int src_col;

    QObject * src_obj;
    // QGraphicsItem * src_gra;

public:
    TreeNode (QTreeWidget * parent = nullptr, QString text = "");
    TreeNode (QTreeWidgetItem * parent = nullptr, QString text = "");
};

/* ---------------------------------------------------------------------- */

#endif // TREE_H
