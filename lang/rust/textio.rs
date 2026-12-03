// textio.rs — Rust port of the textio lexer API (textio.vala / textio.cs).
//
// The generated Rust parsers (grm/cparser.py --rust) are a module of the
// crate; the crate root declares the scanner as `mod lexer;` and the
// generated parser does `use crate::lexer::*;`.  The parser keeps the
// grammar symbol itself (`token`: CmmSymbol), the scanner keeps
//
//   tokenKind  TokenKind enum value (nameToken, numberToken, ...)
//   tokenTxt   original token text — string/char literals WITH quotes
//   tokenVal   literal value — without quotes, escapes decoded
//   tokenSym   the separator character
//   inpCh      the current input character (lookahead)
//
// The parser forwards mark () / rewind (pos) to the scanner and re-runs
// translate () after every nextToken () / rewind (), so the grammar
// symbol is always derived from the freshly read token (the same replay
// contract as the C++ InputItem queue and textio.vala).

#![allow(warnings, unused)]
#![allow(non_snake_case)]
#![allow(non_camel_case_types)]
#![allow(non_upper_case_globals)]

use std::fs;

// ---------------------------------------------------------------------------

#[derive(Eq, PartialEq, Clone, Copy, Debug)]
pub enum TokenKind
{
   startToken,      // formal first token

   nameToken,       // identifier or keyword
   numberToken,     // number
   realToken,       // real number
   charToken,       // character in single quotes
   stringToken,     // string in double quotes
   separatorToken,  // single character separator

   spaceToken,      // white space
   commentToken,    // comment
   lineContToken,   // back-slash as line continuation mark
   eolToken,        // end of line

   textLineToken,   // text lines started with apostrophe

   unusedDirectiveToken,    // section skipped by preprocessor
   includeDirectiveToken,   // include directive
   processedDirectiveToken, // already processed directive

   stopToken,       // formal last token
   finalToken,      // end of macro expansion
   eofToken,        // end of file
}

// ---------------------------------------------------------------------------

// scanner state snapshot for mark () / rewind ()
struct State
{
   ofs : usize,
   line : i32,
   col : i32,
   ch : char,
}

pub struct Lexer
{
   source : Vec<char>,       // source code (characters, not bytes)
   sourceLen : usize,

   fileInx : i32,           // file index
   lineNum : i32,           // line number (from 1)
   colNum : i32,            // column number (from 1)
   byteOfs : usize,         // character offset (from 0)

   pub inpCh : char,        // current input character
   slash : bool,

   pub tokenKind : TokenKind,
   pub tokenTxt : String,   // original token text
   pub tokenVal : String,   // literal value
   pub tokenSym : char,     // separator character

   pub tokenLine : i32,     // token start line
   pub tokenCol : i32,      // token start column

   // scanner position at the start of the current token — mark () /
   // rewind () replay the token from here, so nextToken () re-runs the
   // scanner and the parser's `token' is re-derived, not restored from a
   // stale value (the same trick as prev* in textio.vala)
   prevOfs : usize,
   prevLine : i32,
   prevCol : i32,
   prevCh : char,

   marks : Vec <State>,
}

const NUL : char = '\0';
const CR : char = '\r';
const LF : char = '\n';
const QUOTE1 : char = '\'';
const QUOTE2 : char = '\"';
const BACKSLASH : char = '\\';

impl Lexer
{
   pub fn new () -> Lexer
   {
      Lexer
      {
         source : Vec::new (),
         sourceLen : 0,
         fileInx : 0,
         lineNum : 1,
         colNum : 1,
         byteOfs : 0,
         inpCh : NUL,
         slash : false,
         tokenKind : TokenKind::eofToken,
         tokenTxt : String::new (),
         tokenVal : String::new (),
         tokenSym : NUL,
         tokenLine : 1,
         tokenCol : 1,
         prevOfs : 0,
         prevLine : 1,
         prevCol : 1,
         prevCh : NUL,
         marks : Vec::new (),
      }
   }

   // --- input ---------------------------------------------------------

   pub fn openString (& mut self, text : & str)
   {
      self.source = text.chars ().collect ();
      self.sourceLen = self.source.len ();
      self.fileInx = 0;
      self.lineNum = 1;
      self.colNum = 1;
      self.byteOfs = 0;
      self.marks.clear ();
      self.nextCh ();
   }

   pub fn openFile (& mut self, path : & str)
   {
      match fs::read_to_string (path)
      {
         Ok (content) => self.openString (& content),
         Err (_) => self.error (& format! ("Cannot open file: {}", path)),
      }
   }

   // --- error ---------------------------------------------------------

   pub fn error (& self, msg : & str) -> !
   {
      panic! ("{}:{}: error: {}", self.tokenLine, self.tokenCol, msg);
   }

   // --- token position -------------------------------------------------

   pub fn getTokenFileInx (& self) -> i32 { self.fileInx }
   pub fn getTokenLine (& self) -> i32 { self.tokenLine }
   pub fn getTokenCol (& self) -> i32 { self.tokenCol }

   // --- mark / rewind ---------------------------------------------------

   pub fn mark (& mut self) -> i32
   {
      self.marks.push (State
      {
         ofs : self.prevOfs,
         line : self.prevLine,
         col : self.prevCol,
         ch : self.prevCh,
      });
      (self.marks.len () - 1) as i32
   }

   pub fn rewind (& mut self, pos : i32)
   {
      let s = & self.marks [pos as usize];
      self.byteOfs = s.ofs;
      self.lineNum = s.line;
      self.colNum = s.col;
      self.inpCh = s.ch;

      // re-lex the token: the parser wrapper re-runs translate () after
      // this call, so the grammar symbol is re-derived as well
      self.nextToken ();
   }

   // --- basic character input -------------------------------------------

   pub fn nextCh (& mut self)
   {
      if self.byteOfs < self.sourceLen
      {
         self.inpCh = self.source [self.byteOfs];
         self.byteOfs += 1;

         if self.inpCh == LF
         {
            self.lineNum += 1;
            self.colNum = 0;
         }
         else if self.inpCh != CR
         {
            self.colNum += 1;
         }
      }
      else
      {
         self.inpCh = NUL;
      }
   }

   fn putTxt (& mut self, c : char)
   {
      self.tokenTxt.push (c);
   }

   fn putVal (& mut self, c : char)
   {
      self.tokenVal.push (c);
   }

   fn storeChar (& mut self)
   {
      self.putTxt (self.inpCh);
      self.putVal (self.inpCh);
      self.nextCh ();
   }

   // raw escape sequence into tokenTxt (backslash + char),
   // decoded value into tokenVal
   fn storeEscape (& mut self)
   {
      self.putTxt (BACKSLASH);
      self.nextCh (); // skip backslash, inpCh = escape character

      let e = self.inpCh;
      self.putTxt (e);
      match e
      {
         '0' => self.putVal ('\0'),
         'b' => self.putVal ('\u{8}'),
         'f' => self.putVal ('\u{c}'),
         'n' => self.putVal ('\n'),
         'r' => self.putVal ('\r'),
         't' => self.putVal ('\t'),
         'v' => self.putVal ('\u{b}'),
         _   => self.putVal (e), // quotes, backslash, unknown
      }
      self.nextCh ();
   }

   // --- white space and comments ----------------------------------------

   fn space (& mut self)
   {
      self.slash = false;
      let mut stop = false;

      while ! stop
      {
         // space, horizontal tab, form feed, end of line
         if self.inpCh == ' ' || self.inpCh == '\t' || self.inpCh == '\u{c}' ||
            self.inpCh == CR || self.inpCh == LF
         {
            self.nextCh ();
         }
         else if self.inpCh != '/'
         {
            stop = true;
         }
         else
         {
            self.nextCh (); // skip '/'

            if self.inpCh == '/'
            {
               // single line comment
               while self.inpCh != CR && self.inpCh != LF && self.inpCh != NUL
               {
                  self.nextCh ();
               }
            }
            else if self.inpCh == '*'
            {
               // multi line comment
               self.nextCh (); // skip '*'

               let mut closed = false;
               while ! closed
               {
                  if self.inpCh == NUL
                  {
                     self.error ("Unterminated comment");
                  }
                  else if self.inpCh == '*'
                  {
                     self.nextCh (); // skip '*'
                     if self.inpCh == '/'
                     {
                        self.nextCh (); // skip '/'
                        closed = true;
                     }
                  }
                  else
                  {
                     self.nextCh ();
                  }
               }
            }
            else
            {
               // slash as separator
               self.slash = true;
               stop = true;
            }
         }
      }
   }

   // --- numbers -----------------------------------------------------------

   fn numeric (& mut self)
   {
      self.tokenKind = TokenKind::numberToken;
      let mut hex = false;

      if self.inpCh == '0'
      {
         self.storeChar (); // store zero

         if self.inpCh == 'x' || self.inpCh == 'X'
         {
            // hexadecimal
            self.storeChar (); // store letter

            let mut cnt = 0;
            while self.inpCh.is_ascii_hexdigit ()
            {
               cnt += 1;
               self.storeChar ();
            }

            if cnt == 0
            {
               self.error ("Hexadecimal digit expected");
            }
            hex = true;
         }
         else
         {
            // octal, zero or float
            while self.inpCh >= '0' && self.inpCh <= '9'
            {
               self.storeChar ();
            }
         }
      }
      else
      {
         // decimal or float
         while self.inpCh >= '0' && self.inpCh <= '9'
         {
            self.storeChar ();
         }
      }

      // long suffix
      if self.inpCh == 'l' || self.inpCh == 'L'
      {
         self.storeChar ();
      }
      else if ! hex
      {
         self.optDecimalPart ();
      }
   }

   fn optDecimalPart (& mut self)
   {
      // decimal part
      if self.inpCh == '.'
      {
         self.tokenKind = TokenKind::realToken;
         self.storeChar (); // store decimal point

         while self.inpCh >= '0' && self.inpCh <= '9'
         {
            self.storeChar ();
         }
      }

      self.optExponentPart ();
   }

   fn optExponentPart (& mut self)
   {
      // exponent
      if self.inpCh == 'e' || self.inpCh == 'E'
      {
         self.tokenKind = TokenKind::realToken;
         self.storeChar (); // store letter

         if self.inpCh == '+' || self.inpCh == '-'
         {
            self.storeChar ();
         }

         if self.inpCh < '0' || self.inpCh > '9'
         {
            self.error ("Digit expected");
         }

         while self.inpCh >= '0' && self.inpCh <= '9'
         {
            self.storeChar ();
         }
      }

      // float suffix
      if self.inpCh == 'f' || self.inpCh == 'F' || self.inpCh == 'd' || self.inpCh == 'D'
      {
         self.tokenKind = TokenKind::realToken;
         self.storeChar ();
      }
   }

   // --- the main scanner ---------------------------------------------------

   pub fn nextToken (& mut self)
   {
      self.tokenTxt = String::new ();
      self.tokenVal = String::new ();
      self.tokenKind = TokenKind::eofToken;
      self.tokenSym = NUL;

      // skip white space and comments
      self.space ();

      // remember the scanner position at the token start (for rewind)
      self.prevOfs = self.byteOfs;
      self.prevLine = self.lineNum;
      self.prevCol = self.colNum;
      self.prevCh = self.inpCh;

      self.tokenLine = self.lineNum;
      self.tokenCol = self.colNum;

      if self.slash
      {
         // slash as separator
         self.tokenKind = TokenKind::separatorToken;
         self.tokenSym = '/';
         self.tokenTxt = "/".to_string ();
         self.tokenVal = "/".to_string ();
      }
      else if self.inpCh == NUL
      {
         // end of file
         self.tokenKind = TokenKind::eofToken;
      }
      else if self.inpCh.is_alphabetic () || self.inpCh == '_'
      {
         // identifier or keyword
         while self.inpCh.is_alphanumeric () || self.inpCh == '_'
         {
            self.storeChar ();
         }
         self.tokenKind = TokenKind::nameToken;
      }
      else if self.inpCh >= '0' && self.inpCh <= '9'
      {
         // number
         self.numeric ();
      }
      else if self.inpCh == QUOTE2
      {
         // string literal — tokenTxt with quotes, tokenVal decoded
         self.putTxt (QUOTE2);
         self.nextCh (); // skip opening quote

         while self.inpCh != QUOTE2
         {
            if self.inpCh == CR || self.inpCh == LF
            {
               self.error ("String exceeds line");
            }
            else if self.inpCh == NUL
            {
               self.error ("Unexpected end of file in string");
            }
            else if self.inpCh == BACKSLASH
            {
               self.storeEscape ();
            }
            else
            {
               self.storeChar ();
            }
         }

         self.nextCh (); // skip closing quote
         self.putTxt (QUOTE2);
         self.tokenKind = TokenKind::stringToken;
      }
      else if self.inpCh == QUOTE1
      {
         // character literal — tokenTxt with quotes, tokenVal decoded
         self.putTxt (QUOTE1);
         self.nextCh (); // skip opening quote

         if self.inpCh == QUOTE1 || self.inpCh == CR || self.inpCh == LF || self.inpCh == NUL
         {
            self.error ("Bad character constant");
         }
         else if self.inpCh == BACKSLASH
         {
            self.storeEscape ();
         }
         else
         {
            self.storeChar (); // store character
         }

         if self.inpCh != QUOTE1
         {
            self.error ("Unterminated character constant");
         }
         self.nextCh (); // skip closing quote
         self.putTxt (QUOTE1);
         self.tokenKind = TokenKind::charToken;
      }
      else
      {
         // single character separator
         self.tokenKind = TokenKind::separatorToken;
         self.tokenSym = self.inpCh;
         self.storeChar ();
      }
   }

   // --- literal reading (the textio contract) ------------------------------

   pub fn readIdent (& mut self) -> String
   {
      if self.tokenKind != TokenKind::nameToken
      {
         self.error ("Identifier expected");
      }
      let result = self.tokenTxt.clone ();
      self.nextToken ();
      result
   }

   pub fn readNumber (& mut self) -> String
   {
      if self.tokenKind != TokenKind::numberToken
      {
         self.error ("Number expected");
      }
      let result = self.tokenTxt.clone ();
      self.nextToken ();
      result
   }

   pub fn readReal (& mut self) -> String
   {
      if self.tokenKind != TokenKind::realToken
      {
         self.error ("Real number expected");
      }
      let result = self.tokenTxt.clone ();
      self.nextToken ();
      result
   }

   pub fn readString (& mut self) -> String
   {
      if self.tokenKind != TokenKind::stringToken
      {
         self.error ("String expected");
      }
      let result = self.tokenVal.clone (); // without quotes
      self.nextToken ();
      result
   }

   pub fn readCharAsString (& mut self) -> String
   {
      if self.tokenKind != TokenKind::charToken
      {
         self.error ("Character constant expected");
      }
      let result = self.tokenVal.clone (); // without quotes
      self.nextToken ();
      result
   }

   pub fn readQuotedString (& mut self) -> String
   {
      if self.tokenKind != TokenKind::stringToken
      {
         self.error ("String expected");
      }
      let result = self.tokenTxt.clone (); // with quotes
      self.nextToken ();
      result
   }

   pub fn readQuotedCharAsString (& mut self) -> String
   {
      if self.tokenKind != TokenKind::charToken
      {
         self.error ("Character constant expected");
      }
      let result = self.tokenTxt.clone (); // with quotes
      self.nextToken ();
      result
   }
}

// ---------------------------------------------------------------------------

pub struct Output
{
   buffer : String,
}

impl Output
{
   pub fn new () -> Output
   {
      Output { buffer : String::new () }
   }

   pub fn toString (& self) -> String
   {
      self.buffer.clone ()
   }

   pub fn clear (& mut self)
   {
      self.buffer.clear ();
   }

   pub fn error (& self, msg : & str) -> !
   {
      panic! ("{}", msg);
   }

   pub fn send (& mut self, s : & str)
   {
      self.buffer.push_str (s);
   }

   pub fn putChar (& mut self, s : & str)
   {
      self.buffer.push_str (s);
   }

   pub fn putString (& mut self, s : & str)
   {
      self.buffer.push_str (s);
   }

   pub fn style_indent (& mut self) { }
   pub fn style_unindent (& mut self) { }
   pub fn style_no_space (& mut self) { }
   pub fn style_new_line (& mut self) { }
   pub fn style_empty_line (& mut self) { }
}

// kate: indent-width 1; show-tabs true; replace-tabs true; remove-trailing-spaces all
