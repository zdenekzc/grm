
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

/* ---------------------------------------------------------------------- */

#if 0
class Highlighter : public QSyntaxHighlighter
{
   // Q_OBJECT

   public:
      Highlighter (QTextEdit *parent = 0);

   protected:
      int highlightParagraph (const QString & text, int endStateOfLastPara) override;
      void highlightBlock2 (const QString & text);

   private:
      struct HighlightingRule
      {
         QRegExp pattern;
         // QTextCharFormat format;
      };
      QVector<HighlightingRule> highlightingRules;

      QRegExp commentStartExpression;
      QRegExp commentEndExpression;

      /*
      QTextCharFormat keywordFormat;
      QTextCharFormat classFormat;
      QTextCharFormat singleLineCommentFormat;
      QTextCharFormat multiLineCommentFormat;
      QTextCharFormat quotationFormat;
      QTextCharFormat functionFormat;
      */
};

Highlighter::Highlighter (QTextEdit *parent)
      : QSyntaxHighlighter (parent)
{
   HighlightingRule rule;

   keywordFormat.setForeground (Qt::blue);
   keywordFormat.setFontWeight (QFont::Bold);

   QStringList keywordPatterns;
   keywordPatterns << "char" << "class" << "const"
   << "double" << "enum" << "explicit"
   << "friend" << "inline" << "int"
   << "long" << "namespace" << "operator"
   << "private" << "protected" << "public"
   << "short" << "signals" << "signed"
   << "slots" << "static" << "struct"
   << "template" << "typedef" << "typename"
   << "union" << "unsigned" << "virtual"
   << "void" << "volatile"
   << "function" << "for";

   foreach (const QString &pattern, keywordPatterns)
   {
      rule.pattern = QRegExp ("\\b" + pattern + "\\b");
      rule.format = keywordFormat;
      highlightingRules.append (rule);
   }

   classFormat.setFontWeight (QFont::Bold);
   classFormat.setForeground (QColor ("darkorange"));
   rule.pattern = QRegExp ("\\bQ[A-Za-z]+\\b");
   rule.format = classFormat;
   highlightingRules.append (rule);

   singleLineCommentFormat.setForeground (Qt::red);
   rule.pattern = QRegExp ("//[^\n]*");
   rule.format = singleLineCommentFormat;
   highlightingRules.append (rule);

   multiLineCommentFormat.setForeground (Qt::red);

   quotationFormat.setForeground (Qt::darkGreen);
   rule.pattern = QRegExp ("\".*\"");
   rule.format = quotationFormat;
   highlightingRules.append (rule);

   functionFormat.setFontItalic (true);
   functionFormat.setForeground (QColor ("coral"));
   rule.pattern = QRegExp ("\\b[A-Za-z0-9_]+(?=\\()");
   rule.format = functionFormat;
   highlightingRules.append (rule);

   commentStartExpression = QRegExp ("/\\*");
   commentEndExpression = QRegExp ("\\*/");
}

void Highlighter::highlightBlock (const QString &text)
{
   foreach (const HighlightingRule &rule, highlightingRules)
   {
      QRegExp expression (rule.pattern);
      int index = expression.indexIn (text);
      while (index >= 0)
      {
         int length = expression.matchedLength ();
         setFormat (index, length, rule.format);
         index = expression.indexIn (text, index + length);
      }
   }
   setCurrentBlockState (0);

   int startIndex = 0;
   if (previousBlockState () != 1)
      startIndex = commentStartExpression.indexIn (text);

   while (startIndex >= 0)
   {
      int endIndex = commentEndExpression.indexIn (text, startIndex);
      int commentLength;
      if (endIndex == -1)
      {
         setCurrentBlockState (1);
         commentLength = text.length () - startIndex;
      }
      else
      {
         commentLength = endIndex - startIndex
                         + commentEndExpression.matchedLength ();
      }
      setFormat (startIndex, commentLength, multiLineCommentFormat);
      startIndex = commentStartExpression.indexIn (text, startIndex + commentLength);
   }
}
#endif

/* ---------------------------------------------------------------------- */

Edit::Edit (QWidget * parent) :
#if QT_VERSION < 0x030000
   QMultiLineEdit (parent)
#else
   QTextEdit (parent)
#endif
{
   setMouseTracking (true);

   #if 0
   Highlighter * highlighter = new Highlighter (document ());
   #endif

   setText (QString ("// File > Open .cc, then File > Parse C--\n"));

   // init ();
   // init2 ();
}

/* ---------------------------------------------------------------------- */

void Edit::select (int line, int column, int endLine, int endColumn)
{
   if (line > 0)
   {
       #if QT_VERSION < 0x030000
       // Qt2: QMultiLineEdit - pozice v textu, mark = rozsireni selekce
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

#if 0
QString Edit::getFileName ()
{
    return "";
}

QString Edit::getCommentMark ()
{
    (name, ext) = os.path.splitext (getFileName ());
    mark = "";
    if (ext in [".py", ".sh"])
        mark = "#";
    else
        mark = "//";
    return mark;
}

QString Edit::linesInSelection ()
{
    cursor = textCursor ();
    cursor.beginEditBlock ();
    if (cursor.hasSelection ())
    {
        start = cursor.selectionStart ();
        stop = cursor.selectionEnd ();
        cursor.setPosition (stop);
        stop_line = cursor.blockNumber ();
        cursor.setPosition (start);
        start_line = cursor.blockNumber ();
        for (n in range (stop_line - start_line + 1))
        {
            cursor.movePosition (QTextCursor::StartOfLine);
            yield cursor;
            cursor.movePosition (QTextCursor::NextBlock);
        }
    }
    else
    {
        cursor.movePosition (QTextCursor::StartOfLine);
        yield cursor;
    }
    cursor.endEditBlock ();
}

void Edit::comment ()
{
    QString mark = getCommentMark () + " ";
    for (cursor in linesInSelection ())
        cursor.insertText (mark);
}

void Edit::uncomment ()
{
    mark = getCommentMark ();
    for (cursor in linesInSelection ())
    {
        line = cursor.block ().text ();
        inx = 0;
        cnt = len (line);
        while (inx < cnt && line[inx] <= ' ')
        {
            cursor.movePosition (QTextCursor::NextCharacter);
            inx = inx + 1;
        }
        m = len (mark);
        if (inx + m <= cnt && line[inx:inx + m] == mark)
        {
            for (i in range (m))
                cursor.deleteChar ();
            inx = inx + m;
            if (inx < cnt && line[inx] == ' ')
                cursor.deleteChar ();
        }
    }
}

void Edit::indent ()
{
    delta = 1;
    for (cursor in linesInSelection ())
        cursor.insertText (" " * delta);
}

void Edit::unindent ()
{
    delta = 1;
    for (cursor in linesInSelection ())
    {
        line = cursor.block ().text ();
        if (line.startsWith ('\t'))
        {
            cursor.deleteChar ();
            cursor.insertText (" " * delta - 1);
        }
        else
            for (char in line[:delta])
            {
                if (char != ' ')
                    break;
                cursor.deleteChar ();
            }
    }
}
#endif

/* ---------------------------------------------------------------------- */

#if 0
void Edit::init ()
{
    // setLineWrapMode (QPlainTextEdit::NoWrap);
    setMouseTracking (true);
    // highlighter = Highlighter (document ());
    // lastCursor = NULL;
    // lastUnderline = 0;
    // lastUnderlineColor = 0;
}

void Edit::showStatus (QString text)
{
    // if (win != NULL)
    //     win.showStatus (text);
}

void Edit::onCursorPositionChanged ()
{
    QTextCursor cursor = textCursor ();
    int line = cursor.blockNumber () + 1;
    int column = cursor.columnNumber () + 1;
    showStatus ("Line: " + QString::number (line) + " Col: " + QString::number (column));
}

void Edit::selectLine (int line)
{
    QTextCursor cursor = textCursor ();
    cursor.movePosition (QTextCursor::Start);
    cursor.movePosition (QTextCursor::NextBlock, QTextCursor::MoveAnchor, line - 1);
    cursor.movePosition (QTextCursor::EndOfLine, QTextCursor::KeepAnchor);
    setTextCursor (cursor);
    ensureCursorVisible ();
}

void Edit::selectLineByPosition (int pos)
{
    QTextCursor cursor = textCursor ();
    cursor.setPosition (pos);
    cursor.movePosition (QTextCursor::StartOfLine);
    cursor.movePosition (QTextCursor::EndOfLine, QTextCursor::KeepAnchor);
    setTextCursor (cursor);
    ensureCursorVisible ();
}

void Edit::select2 (int start_line, int start_col, int stop_line, int stop_col)
{
    QTextCursor cursor = textCursor ();
    cursor.movePosition (QTextCursor::Start);
    cursor.movePosition (QTextCursor::NextBlock, QTextCursor::MoveAnchor, start_line - 1);
    cursor.movePosition (QTextCursor::NextCharacter, QTextCursor::MoveAnchor, start_col - 1);
    if (start_line == stop_line)
        cursor.movePosition (QTextCursor::NextCharacter, QTextCursor::KeepAnchor, stop_col - start_col + 1);
    else
    {
        cursor.movePosition (QTextCursor::NextBlock, QTextCursor::KeepAnchor, stop_line - start_line);
        cursor.movePosition (QTextCursor::StartOfLine, QTextCursor::KeepAnchor);
        cursor.movePosition (QTextCursor::NextCharacter, QTextCursor::KeepAnchor, stop_col);
    }
    setTextCursor (cursor);
}
#endif


#if 0
void Edit::mousePressEvent (QMouseEvent * e)
{
    int mask = Qt::ShiftButton | Qt::ControlButton | Qt::AltButton | Qt::MetaButton;
    int mod = e->state () & mask;
    // Ctrl Mouse : show properties
    if (mod == Qt::ControlButton)
    {
        QTextCursor cursor = cursorForPosition (e->pos ());
        cursor.select (QTextCursor::WordUnderCursor);
        QTextCharFormat fmt = cursor.charFormat ();
        if (fmt.hasProperty (infoProperty))
        {
            QString name = fmt.stringProperty (infoProperty);
            // QString obj = findIdentifier (name);
            // if (obj != NULL)
            //    win.showProperties (obj);
        }
    }
    // Ctrl Shift Mouse : find compiler data
    if (mod == Qt::ControlButton | Qt::ShiftButton)
    {
        QTextCursor cursor = cursorForPosition (e->pos ());
        int line = cursor.blockNumber () + 1;
        int column = cursor.columnNumber () + 1;
        // win.findCompilerData (this, line, column);
    }
    QTextEdit::mousePressEvent (e);
}
#endif


#if 0
void Edit::contextMenuEvent (QContextMenuEvent * e)
{
    QMenu * menu = createStandardContextMenu ();
    QTextCursor cursor = cursorForPosition (e->pos ());
    cursor.select (QTextCursor::WordUnderCursor);
    // if (win != NULL)
    {
        menu->addSeparator ();
        QTextCharFormat fmt = cursor.charFormat ();
        if (fmt.hasProperty (infoProperty))
        {
            QString name = fmt.stringProperty (infoProperty);
            QAction * act = menu->addAction ("Show Memo");
            // act->triggered.connect (lambda param, this=this, name=name: showMemo (name));
            act = menu->addAction ("Show References");
            // act->triggered.connect (lambda param, this=this, name=name: showReferences (name));
            void * obj = findIdentifier (name);
            if (obj != NULL)
            {
                act = menu->addAction ("Show Properties");
                // act->triggered.connect (lambda param, this=this, obj=obj: win.showProperties (obj));
                act = menu->addAction ("Jump to object");
                // act->triggered.connect (lambda param, this=this, obj=obj: jumpToObject (obj));
            }
        }
        /*
        if (getattr (this, "compiler_data", NULL) != NULL)
        {
            act = menu->addAction ("Find Compiler Data");
            edit = this;
            line = cursor.blockNumber () + 1;
            column = columnNumber (cursor) + 1;
            act->triggered.connect (lambda param, this=this, line=line, column=column: win.findCompilerData (this, line, column));
        }
        */
    }
    menu->addSeparator ();
    cursor = textCursor ();
    QString text = "line: " + QString::number (cursor.blockNumber () + 1);
    text = text + ", column: " + QString::number (cursor.columnNumber () + 1);
    menu->addAction (text);
    menu->addAction ("selected text: " + cursor.selectedText ());
    menu->addAction ("context: " + findContext (cursor));
    QTextCharFormat fmt = cursor.charFormat ();
    #if QT_VERSION >= 0x040300
    displayProperty (menu, fmt, "tooltip", QTextFormat::TextToolTip);
    #endif
    displayProperty (menu, fmt, "info", infoProperty);
    displayProperty (menu, fmt, "defn", defnProperty);
    displayProperty (menu, fmt, "open", openProperty);
    displayProperty (menu, fmt, "close", closeProperty);
    displayProperty (menu, fmt, "outline", outlineProperty);
    menu->exec (e->globalPos ());
}


void Edit::enlargeFont ()
{
    QFont font = document ()->defaultFont ();
    if (font.pixelSize () > 0)
        font.setPixelSize (font.pixelSize () + 1);
    else
        font.setPointSize (font.pointSize () + 1);
    document ()->setDefaultFont (font);
}

void Edit::shrinkFont ()
{
    QFont font = document ()->defaultFont ();
    if (font.pixelSize () > 0)
    {
        if (font.pixelSize () > 8)
            font.setPixelSize (font.pixelSize () - 1);
    }
    else if (font.pointSize () > 8)
    {
        font.setPointSize (font.pointSize () - 1);
    }
    document ()->setDefaultFont (font);
}



void Edit::moveLines (bool up)
{
    QTextCursor cursor = textCursor ();
    cursor.beginEditBlock ();
    if (!cursor.hasSelection ())
    {
        cursor.movePosition (QTextCursor::StartOfBlock);
        cursor.movePosition (QTextCursor::NextBlock, QTextCursor::KeepAnchor);
    }
    setTextCursor (cursor);
    cut ();
    setTextCursor (cursor);
    cursor = textCursor ();
    if (up)
        cursor.movePosition (QTextCursor::PreviousBlock);
    else
        cursor.movePosition (QTextCursor::NextBlock);
    setTextCursor (cursor);
    paste ();
    cursor.movePosition (QTextCursor::PreviousBlock);
    setTextCursor (cursor);
    cursor.endEditBlock ();
}

void Edit::moveLinesUp ()
{
    moveLines (true);
}

void Edit::moveLinesDown ()
{
    moveLines (false);
}

#endif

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

void Edit::findText ()
{
    if (lineBox != NULL)
    {
        lineBox->hide ();
    }
    if (findBox != NULL)
    {
        findBox->edit = this;
        findBox->open ();
    }
}

void Edit::findNext ()
{
    if (findBox != NULL)
    {
        findBox->edit = this;
        findBox->findNext ();
    }
}

void Edit::findPrev ()
{
    if (findBox != NULL)
    {
        findBox->edit = this;
        findBox->findPrev ();
    }
}

void Edit::replaceText ()
{
    if (lineBox != NULL)
    {
        lineBox->hide ();
    }
    if (findBox != NULL)
    {
        findBox->edit = this;
        findBox->open ();
    }
}

void Edit::findSelected ()
{
    findText ();
    // Qt2 QMultiLineEdit nema selectedText () (mela ho QTextView)
    #if QT_VERSION >= 0x030000
    if (findBox != NULL)
        findBox->line->lineEdit ()->setText (selectedText ());
    #endif
}

void Edit::goToLine ()
{
    if (findBox != NULL)
    {
        findBox->hide ();
    }
    #if 0
    if (lineBox)
    {
        lineBox->edit = this;
        lineBox->open ();
    }
    #endif
}

QString Edit::getFileName ()
{
    return origFileName;
}

#if 0
void Edit::simpleReadFile (QString fileName)
{
    f = open (fileName);
    QString text = f.read ();
    setPlainText (text);
}

QString Edit::readFileData (QString  fileName)
{
    QFile f (fileName);
    if (!f.open (QIODevice::ReadOnly))
       throw IOError (f.errorString ());
    QTextStream stream (&f);
    stream.setCodec ("UTF-8");
    QString text = stream.readAll ();
    f.close ();
    return text;
}

void Edit::readFile (QString fileName)
{
    QString origFileName = os.path.abspath (fileName);
    origTimeStamp = os.path.getmtime (fileName);
    try
    {
        QString text = readFileData (fileName);
        if (text.length () > 64 * 1024)
            highlighter.enabled = false;
        QString origText = text;
        setPlainText (text);
        document ().setModified (false);
        QFileInfo fi (fileName);
        setWindowTitle (fi.fileName ());
    }
    catch (IOError e)
    {
        QMessageBox::warning (this, "Read File Error", "Cannot open file %s: %s" % (fileName, e));
    }
    catch (OSError e)
    {
        QMessageBox::warning (this, "Read File Error", "Cannot open file %s: %s" % (fileName, e));
    }
}

void Edit::writeFile (QString fileName)
{
    QString origFileName = os.path.abspath (fileName);
    QString text = toPlainText ();
    fh = NULL;
    try
    {
        try
        {
            fh = QFile (fileName);
            if (!fh.open (QIODevice.WriteOnly))
                raise IOError (unicode (fh.errorString ()))
            stream = QTextStream (fh);
            stream.setCodec ("UTF-8");
            stream << text;
            document ().setModified (false);
            QString origText = text;
        }
        catch (IOError e)
        {
            QMessageBox::warning (this, "Write File Error", "Failed to save %s: %s" % (fileName, e));
        }
        catch (OSError e)
        {
            QMessageBox::warning (this, "Write File Error", "Failed to save %s: %s" % (fileName, e));
        }
    }
    finally
    {
        if (fh is not NULL)
            fh.close ();
    }
    origTimeStamp = os.path.getmtime (fileName);
}
#endif

bool Edit::isModified ()
{
    QString txt = text ();
    return txt != origText;
}

#if 0
bool Edit::isModifiedOnDisk ()
{
    bool result = false;
    if (os.path.getmtime (origFileName) > origTimeStamp)
    {
        // time stamp changed
        QString text = readFileData (origFileName);
        if (text != toPlainText ())
        {
            // text changed
            result = true;
        }
    }
    return result;
}
#endif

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

FindBox::FindBox (QWidget * parent) :
   QWidget (parent)
{
    edit = NULL;

    hbox = new QHBox (this);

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
