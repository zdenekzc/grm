
/* edit.cc */

#include "edit.h"

#if QT_VERSION >= 0x03000
   #include <qsyntaxhighlighter.h>
#endif

#include <qmenubar.h>
#include <qscrollbar.h>
#include <qtooltip.h>
#include <qlineedit.h>

#include <qfiledialog.h>
#include <qtextstream.h>

#include <qregexp.h>

#include <qlayout.h>
#include <qbutton.h>
#include <qcheckbox.h>
#include <qlistbox.h>
#include <qtoolbutton.h>
#include <qlayout.h>

/* ---------------------------------------------------------------------- */

/* ---------------------------------------------------------------------- */

Edit::Edit (QWidget * parent) :
#if QT_VERSION < 0x03000
   QMultiLineEdit (parent)
#elif QT_VERSION < 0x03000
   QTextView (parent)
#else
   QTextEdit (parent)
#endif
{
   setMouseTracking (true);

   #if 0
   Highlighter * highlighter = new Highlighter (document ());
   #endif

   setText ("// File > Open .cc, then File > Parse C--\n");

   // init ();
   // init2 ();
}

/* ---------------------------------------------------------------------- */

void Edit::select (int line, int column, int endLine, int endColumn)
{
   if (line > 0)
   {
       #if QT_VERSION < 0x020000
       // Qt1: QMultiLineEdit - pozice v textu, mark = rozsireni selekce
       int last = (endLine >= line) ? endLine : line;
       setCursorPosition (line - 1, column, FALSE);
       if (endLine >= line && endColumn > 0)
          setCursorPosition (endLine - 1, endColumn, TRUE);
       else
          setCursorPosition (last - 1, lineLength (last - 1), TRUE);
       setFocus ();
       #elif QT_VERSION >= 0x030000

       moveCursor (QTextEdit::MoveHome, false);
       for (int i = 1; i < line-1; i ++)
           moveCursor (QTextEdit::MoveDown, false);

       for (int i = 1; i < column-1; i ++)
           moveCursor (QTextEdit::MoveForward, false);

       if (endLine >= line) // select text area
       {
          for (int i = line; i < endLine; i ++)
              moveCursor (QTextEdit::MoveDown, true);

          if (endColumn > 0)
          {
             if (endLine == line)
             {
                for (int i = column; i < endColumn; i ++)
                    moveCursor (QTextEdit::MoveForward, true);
             }
             else if (endLine > line)
             {
                moveCursor (QTextEdit::MoveLineStart, true);
                for (int i = 1; i <= endColumn; i ++)
                    moveCursor (QTextEdit::MoveForward, true);
             }
          }
          else
          {
              // no endColumn, select to the end of line
              moveCursor (QTextEdit::MoveLineEnd, true);
          }
       }

       this->ensureCursorVisible ();
       #endif
   }
}

/* ---------------------------------------------------------------------- */

void Edit::init2 ()
{
    findBox = NULL;
    lineBox = NULL;
    origFileName = "";
    origTimeStamp = 0;
    origText = "";
    closeWithoutQuestion = false;
    // setEditFont (this);
}


bool Edit::isModified ()
{
    QString txt = text ();
    return txt != origText;
}

void Edit::openFile ()
{
    QString fileName = QFileDialog::getOpenFileName ("Open File");
    // if (fileName != "")
    //     readFile (fileName);
}

void Edit::saveFile ()
{
    // writeFile (origFileName);
}

void Edit::saveFileAs ()
{
    QString fileName = QFileDialog::getSaveFileName ("Save File As", origFileName);
    // if (fileName != "")
    //     writeFile (fileName);
}

/* ---------------------------------------------------------------------- */

#if 0
FindBox::FindBox (QWidget * parent) :
   QWidget (parent)
{
    edit = NULL;

    hbox = new QHBoxLayout (this);

    closeButton = new QToolButton (hbox);
    connect (closeButton, SIGNAL (clicked ()), this, SLOT (hide ()));

    label = new QLabel (hbox);
    label->setText ("Find:");

    line = new QComboBox (hbox);
    line->setEditable (true);

    clearButton = new QToolButton (hbox);
    connect (clearButton, SIGNAL (clicked ()), line, SLOT (clearEditText ()));

    wholeWords = new QCheckBox (hbox);
    wholeWords->setText ("Whole &words");

    matchCase = new QCheckBox (hbox);
    matchCase->setText ("Match &case");

    nextButton = new QPushButton (hbox);
    nextButton->setText ("&Next");
    connect (nextButton, SIGNAL (clicked ()), this, SLOT (findNext));

    prevButton = new QPushButton (hbox);
    prevButton->setText ("&Prev");
    connect (prevButton, SIGNAL (clicked ()), this , SLOT (findPrev));

    connect (line->lineEdit(), SIGNAL (returnPressed ()), this, SLOT (returnPressed));
}

void FindBox::returnPressed ()
{
    findNext ();
}

void FindBox::open ()
{
    show ();
    line->setFocus ();
    line->lineEdit ()->selectAll ();
}

void FindBox::findNext ()
{
    findStep (false);
}

void FindBox::findPrev ()
{
    findStep (true);
}

void FindBox::findStep (bool back)
{
    #if QT_VERSION >= 0x030000
    QString text = line->currentText ();
    if (text != "")
    {
        if (line->listBox()->findItem (text, ExactMatch) == NULL)
            line->insertItem (text);

        bool opt_case = matchCase->isChecked ();
        bool opt_words = wholeWords->isChecked ();

        bool ok = edit->find (text, opt_case, opt_words, ! back);
        if (!ok)
        {
        }
    }
    #endif
}
#endif

/* ---------------------------------------------------------------------- */

#if 0
GoToLineBox::GoToLineBox (QWidget * parent) :
   QWidget (parent)
{
    edit = NULL;

    horiz_layout = new QHBoxLayout;
    setLayout (horiz_layout);

    closeButton = new QToolButton;
    #if QT_VERSION >= 0x040600
    closeButton->setIcon (QIcon::fromTheme ("dialog-close"));
    #endif
    closeButton->setShortcut (QKeySequence ("Esc"));
    connect (closeButton, SIGNAL (clicked ()), this, SLOT (hide));
    horiz_layout->addWidget (closeButton);

    label = new QLabel;
    label->setText ("Go to line:");
    horiz_layout->addWidget (label);

    line = new QSpinBox;
    horiz_layout->addWidget (line);

    button = new QPushButton;
    button->setText ("Go");
    horiz_layout->addWidget (button);

    horiz_layout->addStretch ();
    connect (line, SIGNAL (editingFinished ()), this, SLOT (editingFinished));
}

void GoToLineBox::open ()
{
    QTextCursor cursor = edit->textCursor ();
    QTextDocument * document = edit->document ();
    line->setMinimum (1);
    line->setMaximum (document->blockCount ());
    line->setValue (cursor.blockNumber () + 1);
    line->setFocus ();
    line->selectAll ();
    show ();
}

void GoToLineBox::editingFinished ()
{
    edit->selectLine (line->value ());
}
#endif

/* ---------------------------------------------------------------------- */

// #include "edit.moc"
