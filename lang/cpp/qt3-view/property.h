#ifndef PROPERTY_H
#define PROPERTY_H

#include <qtable.h>
// #include <QStyledItemDelegate>
// #include <QGraphicsItem>

#include <qlabel.h>
#include <qcombobox.h>
#include <qspinbox.h>
#include <qcheckbox.h>
#include <qtoolbutton.h>
#include <qpushbutton.h>

// #include <qdoublespinbox.h>


// #include "win.h"

typedef QTable QTableWidget;
typedef QTableItem QTableWidgetItem;

class PropertyTable : public QTableWidget
{
// Q_OBJECT
private:
    QTableWidgetItem * addTableLine (QString name, QString value);
    // void storeProperty (QGraphicsItem * item, QString name, QVariant value);

    void addBool (QString name, bool value);
    void addInt (QString name, int value);
    void addDouble (QString name, double value);
    void addString (QString name, QString value);
    void addColor (QString name, QColor value);
    void addFont (QString name, QFont value);
    void addList (QString name, QStringList value);

public:
    PropertyTable (QWidget * parent = nullptr);
    // void displayProperties (QGraphicsItem * item);

public slots:
    // void onItemChanged (QTableWidgetItem * item);

private:
    // Win * win;
    // QGraphicsItem * graphics_item;

public:
    // void setWin (Win * p_win) { win = p_win; }
};

class CustomEditor : public QWidget
{
public:
      bool enable_checkbox;
      bool enable_list;
      bool enable_text;
      bool enable_numeric;
      bool enable_real;
      bool enable_dialog;

      QStringList list_values;

      QCheckBox * check_box;
      QLineEdit * line_edit;
      QSpinBox * numeric_edit;
      // QDoubleSpinBox * real_edit;
      QComboBox * combo_box;
      QPushButton * button;

      QTableWidgetItem * cell;

      void onDialogClick ();

      CustomEditor (QWidget * parent) :
            QWidget (parent),
            enable_checkbox (false),
            enable_list (false),
            enable_text (false),
            enable_numeric (false),
            enable_real (false),
            enable_dialog (false),

            check_box (nullptr),
            line_edit (nullptr),
            numeric_edit (nullptr),
            // real_edit (nullptr),
            combo_box (nullptr),
            button (nullptr),

            cell (nullptr)
      { }
};

#if 0
class CustomDelegate : public
   #if QT_VERSION >= 0x040400
       QStyledItemDelegate
   #else
       QItemDelegate
   #endif
{
   public:
      virtual QWidget * createEditor
         (QWidget * parent,
          const QStyleOptionViewItem & option,
          const QModelIndex & index) const override;

      virtual void setEditorData
         (QWidget * param_editor,
          const QModelIndex & index) const override;

      virtual void setModelData
         (QWidget * param_editor,
          QAbstractItemModel * model,
          const QModelIndex & index) const override;

    /*
    virtual void updateEditorGeometry
       (QWidget * param_editor,
        const QStyleOptionViewItem & option,
        const QModelIndex &index) const override;

    virtual QSize sizeHint
       (const QStyleOptionViewItem & option,
        const QModelIndex & index) const override;
    */

    PropertyTable * table;
    CustomDelegate ( PropertyTable * p_table) : table (p_table) { }
};
#endif

#endif // PROPERTY_H
