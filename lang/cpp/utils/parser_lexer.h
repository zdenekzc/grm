/* parser_lexer.h - Lexer for cparser.py --cpp generated parsers.

   EnvInput (envio.h) provides the token stream: tokenKind/tokenTxt/tokenVal/
   tokenSym, virtual translate (), mark ()/rewind (), getTokenFileInx/Line/Col ().
   The generated parser keeps its grammar symbol in `token' (set by translate),
   so tokens must be read through RewindInput::retrieve (): that keeps the
   queue used by mark ()/rewind () and re-runs translate () on replay.
   readIdent () in TextInput tests the old InputSymbol `symbol', so the
   read* methods used by the generated parser are overridden here. */

#ifndef PARSER_LEXER_H
#define PARSER_LEXER_H

#include "envio.h"

/* pas.g does not declare its structure base class; build with
   -DPARSER_BASIC_STUB to add it (cmm.g declares CmmBasic itself). */
#ifdef PARSER_BASIC_STUB
class CmmBasic
{
   public:
      int src_file;
      int src_line;
      int src_col;
};
#endif

/* Interfaces of the generated parser's tree introspection (cparser.py:
   properties ()/subitems () in every node). Implementations are optional -
   the parser only declares the overrides. CmmBasic is defined either by
   the grammar (cmm.g) or by the PARSER_BASIC_STUB below. */
class CmmBasic;

class TreeIfc
{
   public:
      virtual void add (string name, CmmBasic * value) = 0;
      virtual ~ TreeIfc () { }
};

class PropertyIfc
{
   public:
      virtual void add_int (string name, int value) = 0;
      virtual void add_long_long (string name, long long value) = 0;
      virtual void add_unsigned_short (string name, unsigned short value) = 0;
      virtual void add_unsigned_char (string name, unsigned char value) = 0;
      virtual void add_bool (string name, bool value) = 0;
      virtual void add_string (string name, string value) = 0;
      virtual void add_pointer (string name, CmmBasic * value) = 0;
      virtual void add_unknown (string name) = 0;
      virtual ~ PropertyIfc () { }
};

class ParserLexer : public EnvInput
{
   public:
      ParserLexer () { }
      virtual ~ ParserLexer () { }

      /* queued nextToken: unlike TextInput::nextToken (), retrieve () keeps
         the mark/rewind queue and re-runs translate () from the queue */
      void nextToken () { retrieve (); }

      string readIdent (string msg = "Identifier expected")
      {
         string result;
         if (tokenKind != nameToken)
            error (msg);
         result = tokenTxt;
         nextToken ();
         return result;
      }

      string readNumber ()
      {
         string result;
         if (tokenKind != numberToken)
            error ("Number expected");
         result = tokenTxt;
         nextToken ();
         return result;
      }

      string readReal ()
      {
         string result;
         if (tokenKind != realToken)
            error ("Real number expected");
         result = tokenTxt;
         nextToken ();
         return result;
      }

      string readQuotedString ()
      {
         string result;
         if (tokenKind != stringToken)
            error ("String expected");
         result = tokenTxt; // with quotes
         nextToken ();
         return result;
      }

      string readQuotedCharAsString ()
      {
         string result;
         if (tokenKind != charToken)
            error ("Character constant expected");
         result = tokenTxt; // with quotes
         nextToken ();
         return result;
      }
};

#endif /* PARSER_LEXER_H */
