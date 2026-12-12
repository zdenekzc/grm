#ifndef TREE_H
#define TREE_H

#include <qlistview.h>

/* ---------------------------------------------------------------------- */

class Tree : public QListView
{
    // Q_OBJECT

public:
    Tree (QWidget * parent = nullptr) : QListView (parent) { }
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
    // TreeNode (QListView * parent = nullptr, QString text = "");
    // TreeNode (QListViewItem * parent = nullptr, QString text = "");
};

/* ---------------------------------------------------------------------- */

#endif // TREE_H
