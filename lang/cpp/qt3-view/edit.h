
/* edit.h */

#ifndef EDIT_H
#define EDIT_H

#if QT_VERSION < 0x030000
   #include <qtextview.h>
#else
   #include <qtextedit.h>
#endif
#include <qaction.h>

#include <qlayout.h>
#include <qlabel.h>
#include <qcombobox.h>
#include <qspinbox.h>
#include <qcheckbox.h>
#include <qtoolbutton.h>
#include <qpushbutton.h>

#include <qmenubar.h>
#include <qhbox.h>

class FindBox;
class GoToLineBox;

class Edit : public
#if QT_VERSION < 0x03000
    QTextView
#else
    QTextEdit
#endif
{
   // Q_OBJECT

   public:
      explicit Edit (QWidget * parent);

   public:
      void select (int line, int column = 0, int endLine = 0, int endColumn = 0);
      // jmeno souboru v zalozce (QTextEdit ma vlastni setProperty, dynamicke
      // property "fileName" v Qt3 nefunguji)
      void setFileName (const QString & name) { origFileName = name; }
      QString fileName () const { return origFileName; }

   protected:
      // void keyPressEvent (QKeyEvent *e);
      // void focusInEvent (QFocusEvent *e);


   private slots:
      // void insertCompletion (const QString &completion);

   private:
      // QCompleter * completer;

   private:
      // void setCompleter (QCompleter * c);
      // QString textUnderCursor() const;

   private:

      #if 0
      QString getFileName ();
      QString getCommentMark ();
      QString linesInSelection ();
      void comment ();
      void uncomment ();
      void indent ();
      void unindent ();
      #endif

      // void keyPressEvent2 (QKeyEvent * e);

   private:
      bool closeWithoutQuestion;

      FindBox * findBox;
      GoToLineBox * lineBox;
      QString origFileName;
      int origTimeStamp;
      QString origText;

      #if 0
      void init ();
      void showStatus (QString text);
      // void onCursorPositionChanged ();
      // void selectLineByPosition (int pos);
      void select2 (int start_line, int start_col, int stop_line, int stop_col);
      bool event (QEvent * e) override;
      void mouseMoveEvent (QMouseEvent * e) override;
      void mousePressEvent (QMouseEvent * e) override;
      void jumpToObject (QObject * obj);
      void * findGlobalData ();
      void * findIdentifier (QString qual_name);
      QString findContext (QTextCursor cursor);
      // void displayProperty (QMenu * menu, QTextCharFormat format, QString title, int property);
      void contextMenuEvent (QContextMenuEvent * e) override;
      QStringList getCompletionList ();
      QString getCursorInfo ();
      void showMemo (QString name="");
      void showReferences (QString name="");
      void gotoNextFunction ();
      void gotoPrevFunction ();
      void gotoBegin ();
      void gotoEnd ();
      void gotoPageUp ();
      void gotoPageDown ();
      void scrollUp ();
      void scrollDown ();
      void scrollLeft ();
      void scrollRight ();
      void enlargeFont ();
      void shrinkFont ();
      void moveLines (bool up);
      void moveLinesUp ();
      void moveLinesDown ();
      #endif

   public:
      void selectLine (int line);

   private:
      void init2 ();
      void findText ();
      void findNext ();
      void findPrev ();
      void replaceText ();
      void findSelected ();
      void findIncremental ();
      void goToLine ();
      QString getFileName ();
      void simpleReadFile (QString fileName);
      QString readFileData (QString fileName);
      void readFile (QString fileName);
      void writeFile (QString fileName);
      bool isModified ();
      bool isModifiedOnDisk ();
      void openFile ();
      void saveFile ();
      void saveFileAs ();
};

class FindBox: public QWidget
{
   // Q_OBJECT

   private:
      // QHBoxLayout * horiz_layout;
      QHBox * hbox;
      QToolButton * closeButton;
      QLabel * label;
      QToolButton * clearButton;
      QCheckBox * wholeWords;
      QCheckBox * matchCase;
      QPushButton * nextButton;
      QPushButton * prevButton;

   private:
      bool small;
      QColor red;
      QColor green;
      int start;

   public:
      QComboBox * line;
      Edit * edit;

   public slots:
      void returnPressed ();
      void findNext ();
      void findPrev ();

   public:
      FindBox (QWidget * parent = NULL);
      void open ();

      // void resizeEvent (QResizeEvent * e) override;
      void findStep (bool back);
};

class GoToLineBox: public QWidget
{
   // Q_OBJECT

   private:
      QHBoxLayout * horiz_layout;
      QToolButton * closeButton;
      QLabel * label;
      QSpinBox * line;
      QPushButton * button;

   public:
      Edit * edit;

   public slots:
      void editingFinished ();

   public:
      GoToLineBox (QWidget * parent = NULL);
      void open ();
};

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all

#endif // EDIT_H
