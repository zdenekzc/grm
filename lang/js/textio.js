/* textio.js — JavaScript port of the textio lexer API
   (lang/vala/textio.vala, gibbon/src/utils/textio.*).

   The generated JavaScript parsers (grm/cparser.py --js) subclass Lexer:

       var p = new Parser ();     // Parser extends Lexer
       p.openString (source);
       p.nextToken ();             // lexical scan + translate ()
       var tree = p.parse_program ();   // <start rule>

   Token fields (the same meaning as in the Vala/C++ textio):
     tokenKind  TokenKind value (this.nameToken, this.numberToken, ...)
     tokenTxt   original token text — string/char literals WITH quotes
                and raw escape sequences
     tokenVal   literal value — without quotes, escapes decoded
     tokenSym   the separator character
     inpCh      the current input character (lookahead for long separators)

   Literals (the same contract as the Vala/C++ textio):
     readIdent ()                 tokenTxt, advanced (nameToken)
     readNumber () / readReal ()  tokenTxt, advanced
     readQuotedCharAsString ()    tokenTxt with quotes, advanced
     readQuotedString ()          tokenTxt with quotes, advanced

   mark () / rewind (pos) snapshot the full scanner state, so the
   generated predicates (test_N) can backtrack over already read tokens.
*/

/* TokenKind values — the generated parser's translate () compares
   this.tokenKind with these instance fields (this.nameToken, ...). */

var startToken = 0;
var nameToken = 1;
var numberToken = 2;
var realToken = 3;
var charToken = 4;
var stringToken = 5;
var separatorToken = 6;
var spaceToken = 7;
var commentToken = 8;
var lineContToken = 9;
var eolToken = 10;
var textLineToken = 11;
var unusedDirectiveToken = 12;
var includeDirectiveToken = 13;
var processedDirectiveToken = 14;
var stopToken = 15;
var finalToken = 16;
var eofToken = 17;

class Lexer
{
   constructor ()
   {
      this.source = "";
      this.sourceLen = 0;

      this.fileInx = 0;   // file index
      this.lineNum = 1;   // line number (from 1)
      this.colNum = 1;    // column number (from 1)
      this.byteOfs = 0;   // character offset (from 0)

      this.inpCh = '\0';  // current input character
      this.slash = false;

      this.tokenKind = eofToken;
      this.tokenTxt = "";   // original token text
      this.tokenVal = "";   // literal value
      this.tokenSym = '\0'; // separator character

      this.tokenLine = 1;   // token start line
      this.tokenCol = 1;    // token start column

      /* scanner position at the start of the current token — mark () /
         rewind () replay the token from here, so nextToken () re-runs
         translate () and the parser's `token' is re-derived, not restored
         from a stale value */

      this.prevOfs = 0;
      this.prevLine = 1;
      this.prevCol = 1;
      this.prevCh = '\0';

      /* token kind names for the generated translate () */

      this.startToken = startToken;
      this.nameToken = nameToken;
      this.numberToken = numberToken;
      this.realToken = realToken;
      this.charToken = charToken;
      this.stringToken = stringToken;
      this.separatorToken = separatorToken;
      this.spaceToken = spaceToken;
      this.commentToken = commentToken;
      this.lineContToken = lineContToken;
      this.eolToken = eolToken;
      this.textLineToken = textLineToken;
      this.unusedDirectiveToken = unusedDirectiveToken;
      this.includeDirectiveToken = includeDirectiveToken;
      this.processedDirectiveToken = processedDirectiveToken;
      this.stopToken = stopToken;
      this.finalToken = finalToken;
      this.eofToken = eofToken;

      this.marks = [];
   }

   /* --- input --------------------------------------------------------- */

   openString (text)
   {
      this.source = text;
      this.sourceLen = text.length;
      this.fileInx = 0;
      this.lineNum = 1;
      this.colNum = 1;
      this.byteOfs = 0;
      this.nextCh ();
   }

   openFile (path)
   {
      /* browser: synchronous XHR (the view is served over http); node:
         the caller reads the file and uses openString instead */
      var request = new XMLHttpRequest ();
      request.open ("GET", path, false);
      request.send (null);
      if (request.status != 200 && request.status != 0)
         this.error ("Cannot open file: " + path);
      this.openString (request.responseText);
   }

   /* --- error ---------------------------------------------------------- */

   error (msg)
   {
      throw new Error (this.tokenLine + ":" + this.tokenCol +
                       ": error: " + msg);
   }

   /* --- token position -------------------------------------------------- */

   getTokenFileInx () { return this.fileInx; }
   getTokenLine ()    { return this.tokenLine; }
   getTokenCol ()     { return this.tokenCol; }

   /* --- mark / rewind ---------------------------------------------------- */

   mark ()
   {
      this.marks.push ({ ofs : this.prevOfs, line : this.prevLine,
                         col : this.prevCol, ch : this.prevCh });
      return this.marks.length - 1;
   }

   rewind (pos)
   {
      var s = this.marks [pos];
      this.byteOfs = s.ofs;
      this.lineNum = s.line;
      this.colNum = s.col;
      this.inpCh = s.ch;

      /* re-lex the token: the full nextToken () pipeline runs again,
         including translate (), so the grammar symbol (`token' in the
         generated parser) is re-derived instead of staying stale after
         a failed trial parse */

      this.nextToken ();
   }

   /* --- basic character input -------------------------------------------- */

   nextCh ()
   {
      if (this.byteOfs < this.sourceLen)
      {
         this.inpCh = this.source [this.byteOfs];
         this.byteOfs++;

         if (this.inpCh == '\n')
         {
            this.lineNum++;
            this.colNum = 0;
         }
         else if (this.inpCh != '\r')
         {
            this.colNum++;
         }
      }
      else
      {
         this.inpCh = '\0';
      }
   }

   putTxt (c)
   {
      this.tokenTxt = this.tokenTxt + c;
   }

   putVal (c)
   {
      this.tokenVal = this.tokenVal + c;
   }

   storeChar ()
   {
      this.putTxt (this.inpCh);
      this.putVal (this.inpCh);
      this.nextCh ();
   }

   /* raw escape sequence into tokenTxt (backslash + char),
      decoded value into tokenVal */

   storeEscape ()
   {
      this.putTxt ('\\');
      this.nextCh (); // skip backslash, inpCh = escape character

      var e = this.inpCh;
      this.putTxt (e);
      switch (e)
      {
         case '0': this.putVal ('\0'); break;
         case 'b': this.putVal ('\b'); break;
         case 'f': this.putVal ('\f'); break;
         case 'n': this.putVal ('\n'); break;
         case 'r': this.putVal ('\r'); break;
         case 't': this.putVal ('\t'); break;
         case 'v': this.putVal ('\v'); break;
         default:  this.putVal (e);    break; // quotes, backslash, unknown
      }
      this.nextCh ();
   }

   /* --- white space and comments ------------------------------------------ */

   space ()
   {
      this.slash = false;
      var stop = false;

      while (!stop)
      {
         /* space, horizontal tab, form feed, end of line */
         if (this.inpCh == ' ' || this.inpCh == '\t' || this.inpCh == '\f' ||
             this.inpCh == '\r' || this.inpCh == '\n')
         {
            this.nextCh ();
         }
         else if (this.inpCh != '/')
         {
            stop = true;
         }
         else
         {
            this.nextCh (); // skip '/'

            if (this.inpCh == '/')
            {
               /* single line comment */
               while (this.inpCh != '\r' && this.inpCh != '\n' &&
                      this.inpCh != '\0')
               {
                  this.nextCh ();
               }
            }
            else if (this.inpCh == '*')
            {
               /* multi line comment */
               this.nextCh (); // skip '*'

               var closed = false;
               while (!closed)
               {
                  if (this.inpCh == '\0')
                     this.error ("Unterminated comment");
                  else if (this.inpCh == '*')
                  {
                     this.nextCh (); // skip '*'
                     if (this.inpCh == '/')
                     {
                        this.nextCh (); // skip '/'
                        closed = true;
                     }
                  }
                  else
                     this.nextCh ();
               }
            }
            else
            {
               /* slash as separator */
               this.slash = true;
               stop = true;
            }
         }
      }
   }

   /* --- numbers ------------------------------------------------------------ */

   numeric ()
   {
      this.tokenKind = numberToken;
      var hex = false;

      if (this.inpCh == '0')
      {
         this.storeChar (); // store zero

         if (this.inpCh == 'x' || this.inpCh == 'X')
         {
            /* hexadecimal */
            this.storeChar (); // store letter

            var cnt = 0;
            while (this.isHexDigit (this.inpCh))
            {
               cnt++;
               this.storeChar ();
            }

            if (cnt == 0)
               this.error ("Hexadecimal digit expected");
            hex = true;
         }
         else
         {
            /* octal, zero or float */
            while (this.inpCh >= '0' && this.inpCh <= '9')
               this.storeChar ();
         }
      }
      else
      {
         /* decimal or float */
         while (this.inpCh >= '0' && this.inpCh <= '9')
            this.storeChar ();
      }

      /* long suffix */
      if (this.inpCh == 'l' || this.inpCh == 'L')
         this.storeChar ();
      /* optional decimal part */
      else if (!hex)
         this.optDecimalPart ();
   }

   optDecimalPart ()
   {
      /* decimal part */
      if (this.inpCh == '.')
      {
         this.tokenKind = realToken;
         this.storeChar (); /* store decimal point */

         while (this.inpCh >= '0' && this.inpCh <= '9')
            this.storeChar ();
      }

      this.optExponentPart ();
   }

   optExponentPart ()
   {
      /* exponent */
      if (this.inpCh == 'e' || this.inpCh == 'E')
      {
         this.tokenKind = realToken;
         this.storeChar (); // store letter

         if (this.inpCh == '+' || this.inpCh == '-')
            this.storeChar ();

         if (this.inpCh < '0' || this.inpCh > '9')
            this.error ("Digit expected");

         while (this.inpCh >= '0' && this.inpCh <= '9')
            this.storeChar ();
      }

      /* float suffix */
      if (this.inpCh == 'f' || this.inpCh == 'F' ||
          this.inpCh == 'd' || this.inpCh == 'D')
      {
         this.tokenKind = realToken;
         this.storeChar ();
      }
   }

   isLetter (c)
   {
      return c >= 'A' && c <= 'Z' || c >= 'a' && c <= 'z' || c == '_';
   }

   isDigit (c)
   {
      return c >= '0' && c <= '9';
   }

   isHexDigit (c)
   {
      return c >= 'A' && c <= 'F' || c >= 'a' && c <= 'f' ||
             c >= '0' && c <= '9';
   }

   /* --- the main scanner ---------------------------------------------------- */

   translate ()
   {
      // translated by the generated parser (tokenKind -> grammar symbol)
   }

   nextToken ()
   {
      this.tokenTxt = "";
      this.tokenVal = "";
      this.tokenKind = eofToken;

      /* skip white space and comments */
      this.space ();

      /* remember the scanner position at the token start (for rewind) */
      this.prevOfs = this.byteOfs;
      this.prevLine = this.lineNum;
      this.prevCol = this.colNum;
      this.prevCh = this.inpCh;

      this.tokenLine = this.lineNum;
      this.tokenCol = this.colNum;

      if (this.slash)
      {
         /* slash as separator */
         this.tokenKind = separatorToken;
         this.tokenSym = '/';
         this.tokenTxt = "/";
         this.tokenVal = "/";
      }
      else if (this.inpCh == '\0')
      {
         /* end of file */
         this.tokenKind = eofToken;
      }
      else if (this.isLetter (this.inpCh))
      {
         /* identifier or keyword */
         while (this.isLetter (this.inpCh) || this.isDigit (this.inpCh))
            this.storeChar ();
         this.tokenKind = nameToken;
      }
      else if (this.inpCh >= '0' && this.inpCh <= '9')
      {
         /* number */
         this.numeric ();
      }
      else if (this.inpCh == '"')
      {
         /* string literal — tokenTxt with quotes, tokenVal decoded */
         this.putTxt ('"');
         this.nextCh (); // skip opening quote

         while (this.inpCh != '"')
         {
            if (this.inpCh == '\r' || this.inpCh == '\n')
               this.error ("String exceeds line");
            else if (this.inpCh == '\0')
               this.error ("Unexpected end of file in string");
            else if (this.inpCh == '\\')
               this.storeEscape ();
            else
               this.storeChar ();
         }

         this.nextCh (); // skip closing quote
         this.putTxt ('"');
         this.tokenKind = stringToken;
      }
      else if (this.inpCh == '\'')
      {
         /* character literal — tokenTxt with quotes, tokenVal decoded */
         this.putTxt ('\'');
         this.nextCh (); // skip opening quote

         if (this.inpCh == '\'' || this.inpCh == '\r' ||
             this.inpCh == '\n' || this.inpCh == '\0')
            this.error ("Bad character constant");
         else if (this.inpCh == '\\')
            this.storeEscape ();
         else
            this.storeChar (); // store character

         if (this.inpCh != '\'')
            this.error ("Unterminated character constant");
         this.nextCh (); // skip closing quote
         this.putTxt ('\'');
         this.tokenKind = charToken;
      }
      else
      {
         /* single character separator */
         this.tokenKind = separatorToken;
         this.tokenSym = this.inpCh;
         this.storeChar ();
      }

      this.translate ();
   }

   /* --- literal reading (the textio contract) -------------------------------- */

   readIdent (msg)
   {
      if (msg === undefined)
         msg = "Identifier expected";
      var result;
      if (this.tokenKind != nameToken)
         this.error (msg);
      result = this.tokenTxt;
      this.nextToken ();
      return result;
   }

   readNumber ()
   {
      var result;
      if (this.tokenKind != numberToken)
         this.error ("Number expected");
      result = this.tokenTxt;
      this.nextToken ();
      return result;
   }

   readReal ()
   {
      var result;
      if (this.tokenKind != realToken)
         this.error ("Real number expected");
      result = this.tokenTxt;
      this.nextToken ();
      return result;
   }

   readString ()
   {
      var result;
      if (this.tokenKind != stringToken)
         this.error ("String expected");
      result = this.tokenVal; // without quotes
      this.nextToken ();
      return result;
   }

   readCharAsString ()
   {
      var result;
      if (this.tokenKind != charToken)
         this.error ("Character constant expected");
      result = this.tokenVal; // without quotes
      this.nextToken ();
      return result;
   }

   readQuotedString ()
   {
      var result;
      if (this.tokenKind != stringToken)
         this.error ("String expected");
      result = this.tokenTxt; // with quotes
      this.nextToken ();
      return result;
   }

   readQuotedCharAsString ()
   {
      var result;
      if (this.tokenKind != charToken)
         this.error ("Character constant expected");
      result = this.tokenTxt; // with quotes
      this.nextToken ();
      return result;
   }
}

/* ------------------------------------------------------------------------- */

class Output
{
   constructor ()
   {
      this.buffer = "";
   }

   toString ()
   {
      return this.buffer;
   }

   clear ()
   {
      this.buffer = "";
   }

   error (msg)
   {
      throw new Error (msg);
   }

   send (s)
   {
      this.buffer = this.buffer + s;
   }

   putChar (s)
   {
      this.buffer = this.buffer + s;
   }

   putString (s)
   {
      this.buffer = this.buffer + s;
   }

   style_indent ()      { }
   style_unindent ()    { }
   style_no_space ()    { }
   style_new_line ()    { }
   style_empty_line ()  { }
}

/* kate: indent-width 3; show-tabs true; replace-tabs true; remove-trailing-spaces all */
