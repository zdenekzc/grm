public enum CmmSymbol
{
   NONE,
   IDENT,
   NUMBER,
   REAL_NUMBER,
   CHAR_LITERAL,
   STRING_LITERAL,
   separator,
   end_of_line,
   LOG_NOT,
   UNEQUAL,
   MOD,
   MOD_ASSIGN,
   BIT_AND,
   LOG_AND,
   BIT_AND_ASSIGN,
   LPAREN,
   RPAREN,
   STAR,
   MUL_ASSIGN,
   PLUS,
   INC,
   PLUS_ASSIGN,
   COMMA,
   MINUS,
   DEC,
   MINUS_ASSIGN,
   ARROW,
   ARROW_STAR,
   DOT,
   DOT_STAR,
   DOTS,
   SLASH,
   DIV_ASSIGN,
   COLON,
   SCOPE,
   SEMICOLON,
   LESS,
   SHL,
   SHL_ASSIGN,
   LESS_OR_EQUAL,
   ASSIGN,
   EQUAL,
   GREATER,
   GREATER_OR_EQUAL,
   SHR,
   SHR_ASSIGN,
   QUESTION,
   LBRACKET,
   LITERAL_1,
   RBRACKET,
   LITERAL_2,
   BIT_XOR,
   BIT_XOR_ASSIGN,
   LBRACE,
   BIT_OR,
   BIT_OR_ASSIGN,
   LOG_OR,
   RBRACE,
   BIT_NOT,
   KEYWORD_bool,
   KEYWORD_break,
   KEYWORD_case,
   KEYWORD_catch,
   KEYWORD_char,
   KEYWORD_class,
   KEYWORD_const,
   KEYWORD_const_cast,
   KEYWORD_continue,
   KEYWORD_default,
   KEYWORD_delete,
   KEYWORD_do,
   KEYWORD_double,
   KEYWORD_dynamic_cast,
   KEYWORD_else,
   KEYWORD_enum,
   KEYWORD_explicit,
   KEYWORD_extern,
   KEYWORD_float,
   KEYWORD_for,
   KEYWORD_friend,
   KEYWORD_goto,
   KEYWORD_if,
   KEYWORD_inline,
   KEYWORD_int,
   KEYWORD_long,
   KEYWORD_mutable,
   KEYWORD_namespace,
   KEYWORD_new,
   KEYWORD_operator,
   KEYWORD_override,
   KEYWORD_private,
   KEYWORD_protected,
   KEYWORD_public,
   KEYWORD_register,
   KEYWORD_reinterpret_cast,
   KEYWORD_return,
   KEYWORD_short,
   KEYWORD_signed,
   KEYWORD_sizeof,
   KEYWORD_static,
   KEYWORD_static_cast,
   KEYWORD_stencil,
   KEYWORD_struct,
   KEYWORD_switch,
   KEYWORD_template,
   KEYWORD_this,
   KEYWORD_throw,
   KEYWORD_try,
   KEYWORD_typedef,
   KEYWORD_typeid,
   KEYWORD_typename,
   KEYWORD_union,
   KEYWORD_unsigned,
   KEYWORD_using,
   KEYWORD_virtual,
   KEYWORD_void,
   KEYWORD_volatile,
   KEYWORD_wchar_t,
   KEYWORD_while
}

public enum CmmKind
{
   simpleName,
   globalName,
   destructorName,
   compoundName,
   templateName,
   specialName,
   incExpr,
   decExpr,
   derefExpr,
   addrExpr,
   plusExpr,
   minusExpr,
   bitNotExpr,
   logNotExpr,
   sizeofExpr,
   newExpr,
   deleteExpr,
   throwExpr,
   castExpr,
   dotMemberExpr,
   arrowMemberExpr,
   mulExpr,
   divExpr,
   modExpr,
   customMulExpr,
   addExpr,
   subExpr,
   customAddExpr,
   shlExpr,
   shrExpr,
   ltExpr,
   gtExpr,
   leExpr,
   geExpr,
   eqExpr,
   neExpr,
   bitAndExpr,
   bitXorExpr,
   bitOrExpr,
   logAndExpr,
   logOrExpr,
   assignExpr,
   addAssignExpr,
   subAssignExpr,
   mulAssignExpr,
   divAssignExpr,
   modAssignExpr,
   shlAssignExpr,
   shrAssignExpr,
   andAssignExpr,
   xorAssignExpr,
   orAssignExpr,
   condExpr,
   commaExpr,
   intValue,
   realValue,
   charValue,
   stringValue,
   thisExpr,
   lambdaExpr,
   subexprExpr,
   signalSlotExpr,
   modernCastExpr,
   typeIdExpr,
   indexExpr,
   callExpr,
   fieldExpr,
   ptrFieldExpr,
   postIncExpr,
   postDecExpr,
   declSpec,
   constSpec,
   volatileSpec,
   typeSpec,
   typeName,
   simpleItem,
   simpleDecl,
   namespaceDecl,
   usingDecl,
   externDecl,
   typedefDecl,
   friendDecl,
   enumDecl,
   classDecl,
   visibilityDecl,
   templateDecl,
   stencilDecl,
   extensionStat,
   emptyStat,
   compoundStat,
   ifStat,
   whileStat,
   doStat,
   forStat,
   switchStat,
   caseStat,
   defaultStat,
   breakStat,
   continueStat,
   returnStat,
   gotoStat,
   simpleStat,
   dotsParam,
   tryStat
}

public string toCmmKind (CmmKind value)
{
   switch (value)
   {
      case simpleName: return "simpleName";
      case globalName: return "globalName";
      case destructorName: return "destructorName";
      case compoundName: return "compoundName";
      case templateName: return "templateName";
      case specialName: return "specialName";
      case incExpr: return "incExpr";
      case decExpr: return "decExpr";
      case derefExpr: return "derefExpr";
      case addrExpr: return "addrExpr";
      case plusExpr: return "plusExpr";
      case minusExpr: return "minusExpr";
      case bitNotExpr: return "bitNotExpr";
      case logNotExpr: return "logNotExpr";
      case sizeofExpr: return "sizeofExpr";
      case newExpr: return "newExpr";
      case deleteExpr: return "deleteExpr";
      case throwExpr: return "throwExpr";
      case castExpr: return "castExpr";
      case dotMemberExpr: return "dotMemberExpr";
      case arrowMemberExpr: return "arrowMemberExpr";
      case mulExpr: return "mulExpr";
      case divExpr: return "divExpr";
      case modExpr: return "modExpr";
      case customMulExpr: return "customMulExpr";
      case addExpr: return "addExpr";
      case subExpr: return "subExpr";
      case customAddExpr: return "customAddExpr";
      case shlExpr: return "shlExpr";
      case shrExpr: return "shrExpr";
      case ltExpr: return "ltExpr";
      case gtExpr: return "gtExpr";
      case leExpr: return "leExpr";
      case geExpr: return "geExpr";
      case eqExpr: return "eqExpr";
      case neExpr: return "neExpr";
      case bitAndExpr: return "bitAndExpr";
      case bitXorExpr: return "bitXorExpr";
      case bitOrExpr: return "bitOrExpr";
      case logAndExpr: return "logAndExpr";
      case logOrExpr: return "logOrExpr";
      case assignExpr: return "assignExpr";
      case addAssignExpr: return "addAssignExpr";
      case subAssignExpr: return "subAssignExpr";
      case mulAssignExpr: return "mulAssignExpr";
      case divAssignExpr: return "divAssignExpr";
      case modAssignExpr: return "modAssignExpr";
      case shlAssignExpr: return "shlAssignExpr";
      case shrAssignExpr: return "shrAssignExpr";
      case andAssignExpr: return "andAssignExpr";
      case xorAssignExpr: return "xorAssignExpr";
      case orAssignExpr: return "orAssignExpr";
      case condExpr: return "condExpr";
      case commaExpr: return "commaExpr";
      case intValue: return "intValue";
      case realValue: return "realValue";
      case charValue: return "charValue";
      case stringValue: return "stringValue";
      case thisExpr: return "thisExpr";
      case lambdaExpr: return "lambdaExpr";
      case subexprExpr: return "subexprExpr";
      case signalSlotExpr: return "signalSlotExpr";
      case modernCastExpr: return "modernCastExpr";
      case typeIdExpr: return "typeIdExpr";
      case indexExpr: return "indexExpr";
      case callExpr: return "callExpr";
      case fieldExpr: return "fieldExpr";
      case ptrFieldExpr: return "ptrFieldExpr";
      case postIncExpr: return "postIncExpr";
      case postDecExpr: return "postDecExpr";
      case declSpec: return "declSpec";
      case constSpec: return "constSpec";
      case volatileSpec: return "volatileSpec";
      case typeSpec: return "typeSpec";
      case typeName: return "typeName";
      case simpleItem: return "simpleItem";
      case simpleDecl: return "simpleDecl";
      case namespaceDecl: return "namespaceDecl";
      case usingDecl: return "usingDecl";
      case externDecl: return "externDecl";
      case typedefDecl: return "typedefDecl";
      case friendDecl: return "friendDecl";
      case enumDecl: return "enumDecl";
      case classDecl: return "classDecl";
      case visibilityDecl: return "visibilityDecl";
      case templateDecl: return "templateDecl";
      case stencilDecl: return "stencilDecl";
      case extensionStat: return "extensionStat";
      case emptyStat: return "emptyStat";
      case compoundStat: return "compoundStat";
      case ifStat: return "ifStat";
      case whileStat: return "whileStat";
      case doStat: return "doStat";
      case forStat: return "forStat";
      case switchStat: return "switchStat";
      case caseStat: return "caseStat";
      case defaultStat: return "defaultStat";
      case breakStat: return "breakStat";
      case continueStat: return "continueStat";
      case returnStat: return "returnStat";
      case gotoStat: return "gotoStat";
      case simpleStat: return "simpleStat";
      case dotsParam: return "dotsParam";
      case tryStat: return "tryStat";
      default: return "";
   }
}

public enum CmmDeclaratorKind
{
   pointerDeclarator,
   referenceDeclarator,
   basicDeclarator,
   emptyDeclarator,
   nestedDeclarator,
   arrayDeclarator,
   functionDeclarator
}

public string toCmmDeclaratorKind (CmmDeclaratorKind value)
{
   switch (value)
   {
      case pointerDeclarator: return "pointerDeclarator";
      case referenceDeclarator: return "referenceDeclarator";
      case basicDeclarator: return "basicDeclarator";
      case emptyDeclarator: return "emptyDeclarator";
      case nestedDeclarator: return "nestedDeclarator";
      case arrayDeclarator: return "arrayDeclarator";
      case functionDeclarator: return "functionDeclarator";
      default: return "";
   }
}

public enum CmmPtrKind
{
   none
}

public string toCmmPtrKind (CmmPtrKind value)
{
   switch (value)
   {
      default: return "";
   }
}

public enum CmmContKind
{
   none
}

public string toCmmContKind (CmmContKind value)
{
   switch (value)
   {
      default: return "";
   }
}

public enum CmmTemplateParamKind
{
   templateParam,
   templateTypeParam,
   templateCommonParam
}

public string toCmmTemplateParamKind (CmmTemplateParamKind value)
{
   switch (value)
   {
      case templateParam: return "templateParam";
      case templateTypeParam: return "templateTypeParam";
      case templateCommonParam: return "templateCommonParam";
      default: return "";
   }
}

public enum CmmModernCastExprCast_kind
{
   dynamicCast,
   staticCast,
   constCast,
   reinterpreterCast
}

public string toCmmModernCastExprCast_kind (CmmModernCastExprCast_kind value)
{
   switch (value)
   {
      case dynamicCast: return "dynamicCast";
      case staticCast: return "staticCast";
      case constCast: return "constCast";
      case reinterpreterCast: return "reinterpreterCast";
      default: return "";
   }
}

public enum CmmClassDeclStyle
{
   classStyle,
   structStyle,
   unionStyle
}

public string toCmmClassDeclStyle (CmmClassDeclStyle value)
{
   switch (value)
   {
      case classStyle: return "classStyle";
      case structStyle: return "structStyle";
      case unionStyle: return "unionStyle";
      default: return "";
   }
}

public enum CmmMemberVisibilityAccess
{
   privateAccess,
   protectedAccess,
   publicAccess
}

public string toCmmMemberVisibilityAccess (CmmMemberVisibilityAccess value)
{
   switch (value)
   {
      case privateAccess: return "privateAccess";
      case protectedAccess: return "protectedAccess";
      case publicAccess: return "publicAccess";
      default: return "";
   }
}

public enum CmmBaseItemAccess
{
   privateBase,
   protectedBase,
   publicBase,
   unknownBase
}

public string toCmmBaseItemAccess (CmmBaseItemAccess value)
{
   switch (value)
   {
      case privateBase: return "privateBase";
      case protectedBase: return "protectedBase";
      case publicBase: return "publicBase";
      case unknownBase: return "unknownBase";
      default: return "";
   }
}

public interface TreeIfc
{
   public abstract void add (string name, CmmBasic value);
}

public interface PropertyIfc
{
   public abstract void add_int (string name, int value);
   public abstract void add_long_long (string name, int64 value);
   public abstract void add_unsigned_short (string name, ushort value);
   public abstract void add_unsigned_char (string name, uchar value);
   public abstract void add_bool (string name, bool value);
   public abstract void add_string (string name, string value);
   public abstract void add_pointer (string name, CmmBasic value);
   public abstract void add_unknown (string name);
}

public class Parser : Lexer
{
   public CmmSymbol token;
   private uchar [] set_0 = {62, 128, 0, 0, 4, 128, 0, 0, 0, 0, 0, 1, 0, 2, 0};
   // set_0 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ( :: [ operator this

   private uchar [] set_1 = {0, 0, 0, 0, 0, 0, 0, 0, 4, 1, 0, 64, 16, 0, 0};
   // set_1 :  const_cast dynamic_cast reinterpret_cast static_cast

   private uchar [] set_2 = {0, 0, 0, 0, 0, 0, 0, 136, 128, 32, 24, 0, 3, 0, 41};
   // set_2 :  bool char double float int long short signed unsigned void wchar_t

   private uchar [] set_3 = {0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 36, 32, 8, 0, 4};
   // set_3 :  explicit inline mutable register static virtual

   private uchar [] set_4 = {0, 128, 16, 21, 0, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0};
   // set_4 :  ( ++ -- -> . [

   private uchar [] set_5 = {62, 145, 154, 1, 4, 128, 0, 140, 166, 41, 188, 97, 31, 102, 61};
   // set_5 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ! & ( * + ++ - -- :: [ ~ bool char const const_cast delete double dynamic_cast explicit float inline int long mutable new operator register reinterpret_cast short signed sizeof static static_cast this throw typeid typename unsigned virtual void volatile wchar_t

   private uchar [] set_6 = {62, 128, 0, 0, 4, 128, 0, 136, 134, 41, 60, 97, 27, 98, 61};
   // set_6 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ( :: [ bool char const const_cast double dynamic_cast explicit float inline int long mutable operator register reinterpret_cast short signed static static_cast this typeid typename unsigned virtual void volatile wchar_t

   private uchar [] set_7 = {2, 0, 0, 0, 4, 0, 0, 136, 130, 40, 60, 33, 11, 64, 61};
   // set_7 :  IDENT :: bool char const double explicit float inline int long mutable operator register short signed static typename unsigned virtual void volatile wchar_t

   private uchar [] set_8 = {2, 4, 2, 128, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0};
   // set_8 :  IDENT % * /

   private uchar [] set_9 = {0, 0, 0, 0, 144, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0};
   // set_9 :  < <= > >=

   private uchar [] set_10 = {0, 72, 36, 2, 65, 97, 144, 0, 0, 0, 0, 0, 0, 0, 0};
   // set_10 :  %= &= *= += -= /= <<= = >>= ? ^= |=

   private uchar [] set_11 = {62, 145, 154, 1, 12, 128, 32, 188, 254, 105, 191, 225, 159, 110, 125};
   // set_11 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ! & ( * + ++ - -- :: ; [ { ~ bool break case char const const_cast continue default delete do double dynamic_cast explicit float for goto if inline int long mutable new operator register reinterpret_cast return short signed sizeof static static_cast switch this throw try typeid typename unsigned virtual void volatile wchar_t while

   private uchar [] set_12 = {2, 144, 66, 0, 12, 129, 33, 0, 0, 0, 0, 1, 0, 0, 0};
   // set_12 :  IDENT & ( * , :: ; = [ [[ { operator

   private uchar [] set_13 = {2, 128, 0, 0, 4, 128, 0, 0, 0, 0, 0, 1, 0, 0, 0};
   // set_13 :  IDENT ( :: [ operator

   private uchar [] set_14 = {62, 145, 154, 65, 4, 128, 0, 140, 166, 41, 188, 97, 31, 102, 61};
   // set_14 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ! & ( * + ++ - -- ... :: [ ~ bool char const const_cast delete double dynamic_cast explicit float inline int long mutable new operator register reinterpret_cast short signed sizeof static static_cast this throw typeid typename unsigned virtual void volatile wchar_t

   private uchar [] set_15 = {2, 144, 2, 0, 4, 129, 1, 0, 0, 0, 0, 1, 0, 0, 0};
   // set_15 :  IDENT & ( * :: = [ [[ operator

   private uchar [] set_16 = {62, 145, 154, 1, 4, 128, 32, 140, 166, 41, 188, 97, 31, 102, 61};
   // set_16 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ! & ( * + ++ - -- :: [ { ~ bool char const const_cast delete double dynamic_cast explicit float inline int long mutable new operator register reinterpret_cast short signed sizeof static static_cast this throw typeid typename unsigned virtual void volatile wchar_t

   private uchar [] set_17 = {2, 144, 66, 0, 4, 129, 1, 0, 0, 0, 0, 1, 0, 0, 0};
   // set_17 :  IDENT & ( * , :: = [ [[ operator

   private uchar [] set_18 = {62, 145, 154, 1, 12, 128, 32, 140, 231, 253, 254, 97, 255, 247, 127};
   // set_18 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ! & ( * + ++ - -- :: ; [ { ~ bool char class const const_cast delete do double dynamic_cast enum explicit extern float for friend if inline int long mutable namespace new operator register reinterpret_cast short signed sizeof static static_cast stencil struct switch template this throw typedef typeid typename union unsigned using virtual void volatile wchar_t while

   private uchar [] set_19 = {62, 145, 154, 1, 12, 128, 32, 140, 167, 237, 190, 125, 127, 247, 127};
   // set_19 :  IDENT NUMBER REAL_NUMBER CHAR_LITERAL STRING_LITERAL ! & ( * + ++ - -- :: ; [ { ~ bool char class const const_cast delete double dynamic_cast enum explicit float for friend if inline int long mutable new operator private protected public register reinterpret_cast short signed sizeof static static_cast stencil struct template this throw typedef typeid typename union unsigned using virtual void volatile wchar_t while

   private uchar [] set_20 = {2, 0, 0, 0, 4, 0, 0, 136, 131, 40, 60, 33, 11, 65, 61};
   // set_20 :  IDENT :: bool char class const double explicit float inline int long mutable operator register short signed static template typename unsigned virtual void volatile wchar_t


   public CmmSimpleName parse_simple_name ()
   {

         CmmSimpleName result = new CmmSimpleName ();
         result.kind = simpleName;
         storeLocation (result);
         result.id = readIdent ();
         return result;
   }

   public CmmName parse_global_variant ()
   {

         CmmName result = null;
         if (isSymbol (IDENT))
         {
            result = parse_simple_name ();
         }
         else if (isSymbol (KEYWORD_operator))
         {
            result = parse_special_function ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmGlobalName parse_global_name ()
   {

         CmmGlobalName result = new CmmGlobalName ();
         result.kind = globalName;
         storeLocation (result);
         checkSymbol (SCOPE);
         result.inner_name = parse_global_variant ();
         return result;
   }

   public CmmName parse_base_variant ()
   {

         CmmName result = null;
         if (isSymbol (SCOPE))
         {
            result = parse_global_name ();
         }
         else if (isSymbol (IDENT))
         {
            result = parse_simple_name ();
         }
         else if (isSymbol (KEYWORD_operator))
         {
            result = parse_special_function ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmName parse_base_name ()
   {

         CmmName result = null;
         result = parse_base_variant ();
         on_base_name (result);
         return result;
   }

   public CmmDestructorName parse_destructor_name ()
   {

         CmmDestructorName result = new CmmDestructorName ();
         result.kind = destructorName;
         storeLocation (result);
         checkSymbol (BIT_NOT);
         result.inner_name = parse_simple_name ();
         return result;
   }

   public CmmName parse_cont_variant ()
   {

         CmmName result = null;
         if (isSymbol (IDENT))
         {
            result = parse_simple_name ();
         }
         else if (isSymbol (KEYWORD_operator))
         {
            result = parse_special_function ();
         }
         else if (isSymbol (BIT_NOT))
         {
            result = parse_destructor_name ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmCompoundName parse_cont_name (CmmName store)
   {

         CmmCompoundName result = new CmmCompoundName ();
         result.kind = compoundName;
         storeLocation (result);
         result.left = store;
         checkSymbol (SCOPE);
         result.right = parse_cont_variant ();
         on_cont_name (result);
         return result;
   }

   public CmmTemplateName parse_template_name (CmmName store)
   {

         CmmTemplateName result = new CmmTemplateName ();
         result.kind = templateName;
         storeLocation (result);
         result.left = store;
         result.template_args = parse_template_arg_list ();
         on_template_name (result);
         return result;
   }

   public CmmName parse_field_name ()
   {

         CmmName result = null;
         result = parse_simple_name ();
         while (isSymbol (LESS) && is_template_name (result))
         {
            result = parse_template_name (result);
            on_base_name (result);
         }
         return result;
   }

   public CmmName parse_qualified_name ()
   {

         CmmName result = null;
         result = parse_base_name ();
         while (isSymbol (SCOPE) || isSymbol (LESS) && is_template_name (result))
         {
            if (isSymbol (SCOPE))
            {
               result = parse_cont_name (result);
               on_base_name (result);
            }
            else if (isSymbol (LESS) && is_template_name (result))
            {
               result = parse_template_name (result);
               on_base_name (result);
            }
            else {
               stop ("Unexpected token");
            }
         }
         return result;
   }

   public CmmName parse_new_qualified_name ()
   {

         CmmName result = null;
         result = parse_base_variant ();
         while (isSymbol (SCOPE) || isSymbol (LESS) && is_template_name (result))
         {
            if (isSymbol (SCOPE))
            {
               on_base_name (result);
               result = parse_cont_name (result);
            }
            else if (isSymbol (LESS) && is_template_name (result))
            {
               on_base_name (result);
               result = parse_template_name (result);
            }
            else {
               stop ("Unexpected token");
            }
         }
         return result;
   }

   public CmmExpr parse_primary_expr ()
   {

         CmmExpr result = null;
         if (isSymbol (IDENT) || isSymbol (SCOPE) || isSymbol (KEYWORD_operator))
         {
            result = parse_ident_expr ();
         }
         else if (isSymbol (NUMBER))
         {
            result = parse_int_value ();
         }
         else if (isSymbol (REAL_NUMBER))
         {
            result = parse_real_value ();
         }
         else if (isSymbol (CHAR_LITERAL))
         {
            result = parse_char_value ();
         }
         else if (isSymbol (STRING_LITERAL))
         {
            result = parse_string_value ();
         }
         else if (isSymbol (KEYWORD_this))
         {
            result = parse_this_expr ();
         }
         else if (isSymbol (LBRACKET))
         {
            result = parse_lambda_expr ();
         }
         else if (isSymbol (LPAREN))
         {
            result = parse_subexpr_expr ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmName parse_ident_expr ()
   {

         CmmName result = null;
         result = parse_qualified_name ();
         on_ident_expr (result);
         return result;
   }

   public CmmIntValue parse_int_value ()
   {

         CmmIntValue result = new CmmIntValue ();
         result.kind = intValue;
         storeLocation (result);
         result.value = readNumber ();
         on_int_value (result);
         return result;
   }

   public CmmRealValue parse_real_value ()
   {

         CmmRealValue result = new CmmRealValue ();
         result.kind = realValue;
         storeLocation (result);
         result.value = readReal ();
         on_real_value (result);
         return result;
   }

   public CmmCharValue parse_char_value ()
   {

         CmmCharValue result = new CmmCharValue ();
         result.kind = charValue;
         storeLocation (result);
         result.value = readQuotedCharAsString ();
         on_char_value (result);
         return result;
   }

   public CmmStringValue parse_string_value ()
   {

         CmmStringValue result = new CmmStringValue ();
         result.kind = stringValue;
         storeLocation (result);
         result.value = readQuotedString ();
         while (isSymbol (STRING_LITERAL))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_string_value_cont ());
         }
         on_string_value (result);
         return result;
   }

   public CmmStringCont parse_string_value_cont ()
   {

         CmmStringCont result = new CmmStringCont ();
         storeLocation (result);
         result.value = readQuotedString ();
         return result;
   }

   public CmmThisExpr parse_this_expr ()
   {

         CmmThisExpr result = new CmmThisExpr ();
         result.kind = thisExpr;
         storeLocation (result);
         checkSymbol (KEYWORD_this);
         on_this_expr (result);
         return result;
   }

   public CmmLambdaExpr parse_lambda_expr ()
   {

         CmmLambdaExpr result = new CmmLambdaExpr ();
         result.kind = lambdaExpr;
         storeLocation (result);
         checkSymbol (LBRACKET);
         if (isSymbol (BIT_AND))
         {
            checkSymbol (BIT_AND);
            result.by_reference = true;
         }
         checkSymbol (RBRACKET);
         result.body = parse_compound_stat ();
         return result;
   }

   public CmmSubexprExpr parse_subexpr_expr ()
   {

         CmmSubexprExpr result = new CmmSubexprExpr ();
         result.kind = subexprExpr;
         storeLocation (result);
         checkSymbol (LPAREN);
         result.param = parse_expr ();
         checkSymbol (RPAREN);
         on_subexpr_expr (result);
         return result;
   }

   public CmmExpr parse_postfix_start ()
   {

         CmmExpr result = null;
         if (isSymbol (IDENT) && is_signal_slot ())
         {
            result = parse_signal_slot_expr ();
         }
         else if (testSymbols (set_0))
         {
            result = parse_primary_expr ();
         }
         else if (testSymbols (set_1))
         {
            result = parse_modern_cast_expr ();
         }
         else if (isSymbol (KEYWORD_typeid))
         {
            result = parse_typeid_expr ();
         }
         else if (isSymbol (KEYWORD_typename))
         {
            result = parse_type_name ();
         }
         else if (testSymbols (set_2))
         {
            result = parse_type_specifier ();
         }
         else if (isSymbol (KEYWORD_const))
         {
            result = parse_const_specifier ();
         }
         else if (isSymbol (KEYWORD_volatile))
         {
            result = parse_volatile_specifier ();
         }
         else if (testSymbols (set_3))
         {
            result = parse_decl_specifier ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmSignalSlotExpr parse_signal_slot_expr ()
   {

         CmmSignalSlotExpr result = new CmmSignalSlotExpr ();
         result.kind = signalSlotExpr;
         storeLocation (result);
         result.macro_name = readIdent ();
         checkSymbol (LPAREN);
         result.func_name = readIdent ();
         if (isSymbol (LPAREN))
         {
            checkSymbol (LPAREN);
            result.parameters = parse_parameter_declaration_list ();
            checkSymbol (RPAREN);
         }
         checkSymbol (RPAREN);
         return result;
   }

   public CmmModernCastExpr parse_modern_cast_expr ()
   {

         CmmModernCastExpr result = new CmmModernCastExpr ();
         result.kind = modernCastExpr;
         storeLocation (result);
         if (isSymbol (KEYWORD_dynamic_cast))
         {
            checkSymbol (KEYWORD_dynamic_cast);
            result.cast_kind = dynamicCast;
         }
         else if (isSymbol (KEYWORD_static_cast))
         {
            checkSymbol (KEYWORD_static_cast);
            result.cast_kind = staticCast;
         }
         else if (isSymbol (KEYWORD_const_cast))
         {
            checkSymbol (KEYWORD_const_cast);
            result.cast_kind = constCast;
         }
         else if (isSymbol (KEYWORD_reinterpret_cast))
         {
            checkSymbol (KEYWORD_reinterpret_cast);
            result.cast_kind = reinterpreterCast;
         }
         else {
            stop ("Unexpected token");
         }
         checkSymbol (LESS);
         result.type = parse_type_id ();
         checkSymbol (GREATER);
         checkSymbol (LPAREN);
         result.param = parse_expr ();
         checkSymbol (RPAREN);
         on_modern_cast_expr (result);
         return result;
   }

   public CmmTypeIdExpr parse_typeid_expr ()
   {

         CmmTypeIdExpr result = new CmmTypeIdExpr ();
         result.kind = typeIdExpr;
         storeLocation (result);
         checkSymbol (KEYWORD_typeid);
         checkSymbol (LPAREN);
         result.value = parse_expr ();
         checkSymbol (RPAREN);
         on_typeid_expr (result);
         return result;
   }

   public CmmExpr parse_postfix_expr ()
   {

         CmmExpr result = null;
         result = parse_postfix_start ();
         if (is_postfix_expression (result))
         {
            while (isSymbol (LBRACKET) || isSymbol (LPAREN) || isSymbol (DOT) || isSymbol (ARROW) || isSymbol (INC) || isSymbol (DEC))
            {
               if (isSymbol (LBRACKET))
               {
                  result = parse_index_expr (result);
               }
               else if (isSymbol (LPAREN))
               {
                  result = parse_call_expr (result);
               }
               else if (isSymbol (DOT))
               {
                  result = parse_field_expr (result);
               }
               else if (isSymbol (ARROW))
               {
                  result = parse_ptr_field_expr (result);
               }
               else if (isSymbol (INC))
               {
                  result = parse_post_inc_expr (result);
               }
               else if (isSymbol (DEC))
               {
                  result = parse_post_dec_expr (result);
               }
               else {
                  stop ("Unexpected token");
               }
            }
         }
         return result;
   }

   public CmmIndexExpr parse_index_expr (CmmExpr store)
   {

         CmmIndexExpr result = new CmmIndexExpr ();
         result.kind = indexExpr;
         storeLocation (result);
         result.left = store;
         checkSymbol (LBRACKET);
         result.param = parse_expr ();
         checkSymbol (RBRACKET);
         on_index_expr (result);
         return result;
   }

   public CmmCallExpr parse_call_expr (CmmExpr store)
   {

         CmmCallExpr result = new CmmCallExpr ();
         result.kind = callExpr;
         storeLocation (result);
         result.left = store;
         checkSymbol (LPAREN);
         result.param_list = parse_expr_list ();
         checkSymbol (RPAREN);
         on_call_expr (result);
         return result;
   }

   public CmmFieldExpr parse_field_expr (CmmExpr store)
   {

         CmmFieldExpr result = new CmmFieldExpr ();
         result.kind = fieldExpr;
         storeLocation (result);
         result.left = store;
         checkSymbol (DOT);
         result.field_name = parse_field_name ();
         on_field_expr (result);
         return result;
   }

   public CmmPtrFieldExpr parse_ptr_field_expr (CmmExpr store)
   {

         CmmPtrFieldExpr result = new CmmPtrFieldExpr ();
         result.kind = ptrFieldExpr;
         storeLocation (result);
         result.left = store;
         checkSymbol (ARROW);
         result.field_name = parse_field_name ();
         on_ptr_field_expr (result);
         return result;
   }

   public CmmPostIncExpr parse_post_inc_expr (CmmExpr store)
   {

         CmmPostIncExpr result = new CmmPostIncExpr ();
         result.kind = postIncExpr;
         storeLocation (result);
         result.left = store;
         checkSymbol (INC);
         on_post_inc_expr (result);
         return result;
   }

   public CmmPostDecExpr parse_post_dec_expr (CmmExpr store)
   {

         CmmPostDecExpr result = new CmmPostDecExpr ();
         result.kind = postDecExpr;
         storeLocation (result);
         result.left = store;
         checkSymbol (DEC);
         on_post_dec_expr (result);
         return result;
   }

   public CmmExprList parse_expr_list ()
   {

         CmmExprList result = new CmmExprList ();
         storeLocation (result);
         if (testSymbols (set_5))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_assignment_expr ());
            while (isSymbol (COMMA))
            {
               checkSymbol (COMMA);
               result.items.resize (result.items.length + 1);
               result.items [result.items.length - 1] = (parse_assignment_expr ());
            }
         }
         return result;
   }

   public CmmExpr parse_unary_expr ()
   {

         CmmExpr result = null;
         if (testSymbols (set_6))
         {
            result = parse_postfix_expr ();
         }
         else if (isSymbol (INC))
         {
            result = parse_inc_expr ();
         }
         else if (isSymbol (DEC))
         {
            result = parse_dec_expr ();
         }
         else if (isSymbol (STAR))
         {
            result = parse_deref_expr ();
         }
         else if (isSymbol (BIT_AND))
         {
            result = parse_addr_expr ();
         }
         else if (isSymbol (PLUS))
         {
            result = parse_plus_expr ();
         }
         else if (isSymbol (MINUS))
         {
            result = parse_minus_expr ();
         }
         else if (isSymbol (BIT_NOT))
         {
            result = parse_bit_not_expr ();
         }
         else if (isSymbol (LOG_NOT))
         {
            result = parse_log_not_expr ();
         }
         else if (isSymbol (KEYWORD_sizeof))
         {
            result = parse_sizeof_expr ();
         }
         else if (isSymbol (KEYWORD_new))
         {
            result = parse_allocation_expr ();
         }
         else if (isSymbol (KEYWORD_delete))
         {
            result = parse_deallocation_expr ();
         }
         else if (isSymbol (KEYWORD_throw))
         {
            result = parse_throw_expr ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmIncExpr parse_inc_expr ()
   {

         CmmIncExpr result = new CmmIncExpr ();
         result.kind = incExpr;
         storeLocation (result);
         checkSymbol (INC);
         result.param = parse_cast_expr ();
         on_inc_expr (result);
         return result;
   }

   public CmmDecExpr parse_dec_expr ()
   {

         CmmDecExpr result = new CmmDecExpr ();
         result.kind = decExpr;
         storeLocation (result);
         checkSymbol (DEC);
         result.param = parse_cast_expr ();
         on_dec_expr (result);
         return result;
   }

   public CmmDerefExpr parse_deref_expr ()
   {

         CmmDerefExpr result = new CmmDerefExpr ();
         result.kind = derefExpr;
         storeLocation (result);
         checkSymbol (STAR);
         result.param = parse_cast_expr ();
         on_deref_expr (result);
         return result;
   }

   public CmmAddrExpr parse_addr_expr ()
   {

         CmmAddrExpr result = new CmmAddrExpr ();
         result.kind = addrExpr;
         storeLocation (result);
         checkSymbol (BIT_AND);
         result.param = parse_cast_expr ();
         on_addr_expr (result);
         return result;
   }

   public CmmPlusExpr parse_plus_expr ()
   {

         CmmPlusExpr result = new CmmPlusExpr ();
         result.kind = plusExpr;
         storeLocation (result);
         checkSymbol (PLUS);
         result.param = parse_cast_expr ();
         on_plus_expr (result);
         return result;
   }

   public CmmMinusExpr parse_minus_expr ()
   {

         CmmMinusExpr result = new CmmMinusExpr ();
         result.kind = minusExpr;
         storeLocation (result);
         checkSymbol (MINUS);
         result.param = parse_cast_expr ();
         on_minus_expr (result);
         return result;
   }

   public CmmBitNotExpr parse_bit_not_expr ()
   {

         CmmBitNotExpr result = new CmmBitNotExpr ();
         result.kind = bitNotExpr;
         storeLocation (result);
         checkSymbol (BIT_NOT);
         on_middle_bit_not_expr (result);
         result.param = parse_cast_expr ();
         on_bit_not_expr (result);
         return result;
   }

   public CmmLogNotExpr parse_log_not_expr ()
   {

         CmmLogNotExpr result = new CmmLogNotExpr ();
         result.kind = logNotExpr;
         storeLocation (result);
         checkSymbol (LOG_NOT);
         result.param = parse_cast_expr ();
         on_log_not_expr (result);
         return result;
   }

   public CmmSizeofExpr parse_sizeof_expr ()
   {

         CmmSizeofExpr result = new CmmSizeofExpr ();
         result.kind = sizeofExpr;
         storeLocation (result);
         checkSymbol (KEYWORD_sizeof);
         result.value = parse_unary_expr ();
         on_sizeof_expr (result);
         return result;
   }

   public CmmNewExpr parse_allocation_expr ()
   {

         CmmNewExpr result = new CmmNewExpr ();
         result.kind = newExpr;
         storeLocation (result);
         checkSymbol (KEYWORD_new);
         if (testSymbols (set_7))
         {
            result.type1 = parse_new_type_id ();
         }
         else if (isSymbol (LPAREN))
         {
            checkSymbol (LPAREN);
            result.type2 = parse_type_id ();
            checkSymbol (RPAREN);
         }
         else {
            stop ("Unexpected token");
         }
         if (isSymbol (LPAREN))
         {
            checkSymbol (LPAREN);
            result.init_list = parse_expr_list ();
            checkSymbol (RPAREN);
         }
         on_allocation_expr (result);
         return result;
   }

   public CmmNewTypeId parse_new_type_id ()
   {

         CmmNewTypeId result = new CmmNewTypeId ();
         storeLocation (result);
         result.type_spec = parse_type_specifiers ();
         result.ptr = parse_ptr_specifier_list ();
         while (isSymbol (LBRACKET))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_allocation_array_limit ());
         }
         return result;
   }

   public CmmNewArrayLimit parse_allocation_array_limit ()
   {

         CmmNewArrayLimit result = new CmmNewArrayLimit ();
         storeLocation (result);
         checkSymbol (LBRACKET);
         result.value = parse_expr ();
         checkSymbol (RBRACKET);
         return result;
   }

   public CmmDeleteExpr parse_deallocation_expr ()
   {

         CmmDeleteExpr result = new CmmDeleteExpr ();
         result.kind = deleteExpr;
         storeLocation (result);
         checkSymbol (KEYWORD_delete);
         if (isSymbol (LBRACKET))
         {
            checkSymbol (LBRACKET);
            checkSymbol (RBRACKET);
            result.a_array = true;
         }
         result.param = parse_cast_expr ();
         on_deallocation_expr (result);
         return result;
   }

   public CmmExpr parse_cast_expr ()
   {

         CmmExpr result = null;
         result = parse_unary_expr ();
         if (is_cast_expression (result))
         {
            if (testSymbols (set_5))
            {
               CmmExpr store = result;
               CmmCastExpr result0 = new CmmCastExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               result0.kind = castExpr;
               result0.right = parse_cast_expr ();
            }
         }
         return result;
   }

   public CmmExpr parse_pm_expr ()
   {

         CmmExpr result = null;
         result = parse_cast_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (DOT_STAR) || isSymbol (ARROW_STAR))
            {
               CmmExpr store = result;
               CmmPtrMemExpr result0 = new CmmPtrMemExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               if (isSymbol (DOT_STAR))
               {
                  checkSymbol (DOT_STAR);
                  result0.kind = dotMemberExpr;
               }
               else if (isSymbol (ARROW_STAR))
               {
                  checkSymbol (ARROW_STAR);
                  result0.kind = arrowMemberExpr;
               }
               else {
                  stop ("Unexpected token");
               }
               result0.right = parse_cast_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_multiplicative_expr ()
   {

         CmmExpr result = null;
         result = parse_pm_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (STAR) || isSymbol (SLASH) || isSymbol (MOD) || isSymbol (IDENT) && is_mul ())
            {
               CmmExpr store = result;
               CmmMulExpr result0 = new CmmMulExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               if (isSymbol (STAR))
               {
                  checkSymbol (STAR);
                  result0.kind = mulExpr;
               }
               else if (isSymbol (SLASH))
               {
                  checkSymbol (SLASH);
                  result0.kind = divExpr;
               }
               else if (isSymbol (MOD))
               {
                  checkSymbol (MOD);
                  result0.kind = modExpr;
               }
               else if (isSymbol (IDENT) && is_mul ())
               {
                  result0.kind = customMulExpr;
                  result0.custom_mul = readIdent ();
               }
               else {
                  stop ("Unexpected token");
               }
               result0.right = parse_pm_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_additive_expr ()
   {

         CmmExpr result = null;
         result = parse_multiplicative_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (PLUS) || isSymbol (MINUS) || isSymbol (IDENT) && is_add ())
            {
               CmmExpr store = result;
               CmmAddExpr result0 = new CmmAddExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               if (isSymbol (PLUS))
               {
                  checkSymbol (PLUS);
                  result0.kind = addExpr;
               }
               else if (isSymbol (MINUS))
               {
                  checkSymbol (MINUS);
                  result0.kind = subExpr;
               }
               else if (isSymbol (IDENT) && is_add ())
               {
                  result0.kind = customAddExpr;
                  result0.custom_add = readIdent ();
               }
               else {
                  stop ("Unexpected token");
               }
               result0.right = parse_multiplicative_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_shift_expr ()
   {

         CmmExpr result = null;
         result = parse_additive_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (SHL) || isSymbol (SHR))
            {
               CmmExpr store = result;
               CmmShiftExpr result0 = new CmmShiftExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               if (isSymbol (SHL))
               {
                  checkSymbol (SHL);
                  result0.kind = shlExpr;
               }
               else if (isSymbol (SHR))
               {
                  checkSymbol (SHR);
                  result0.kind = shrExpr;
               }
               else {
                  stop ("Unexpected token");
               }
               result0.right = parse_additive_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_relational_expr ()
   {

         CmmExpr result = null;
         result = parse_shift_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (LESS) || isSymbol (GREATER) || isSymbol (LESS_OR_EQUAL) || isSymbol (GREATER_OR_EQUAL))
            {
               CmmExpr store = result;
               CmmRelExpr result0 = new CmmRelExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               if (isSymbol (LESS))
               {
                  checkSymbol (LESS);
                  result0.kind = ltExpr;
               }
               else if (isSymbol (GREATER))
               {
                  checkSymbol (GREATER);
                  result0.kind = gtExpr;
               }
               else if (isSymbol (LESS_OR_EQUAL))
               {
                  checkSymbol (LESS_OR_EQUAL);
                  result0.kind = leExpr;
               }
               else if (isSymbol (GREATER_OR_EQUAL))
               {
                  checkSymbol (GREATER_OR_EQUAL);
                  result0.kind = geExpr;
               }
               else {
                  stop ("Unexpected token");
               }
               result0.right = parse_shift_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_equality_expr ()
   {

         CmmExpr result = null;
         result = parse_relational_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (EQUAL) || isSymbol (UNEQUAL))
            {
               CmmExpr store = result;
               CmmEqExpr result0 = new CmmEqExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               if (isSymbol (EQUAL))
               {
                  checkSymbol (EQUAL);
                  result0.kind = eqExpr;
               }
               else if (isSymbol (UNEQUAL))
               {
                  checkSymbol (UNEQUAL);
                  result0.kind = neExpr;
               }
               else {
                  stop ("Unexpected token");
               }
               result0.right = parse_relational_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_and_expr ()
   {

         CmmExpr result = null;
         result = parse_equality_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (BIT_AND))
            {
               CmmExpr store = result;
               CmmAndExpr result0 = new CmmAndExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               checkSymbol (BIT_AND);
               result0.kind = bitAndExpr;
               result0.right = parse_equality_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_exclusive_or_expr ()
   {

         CmmExpr result = null;
         result = parse_and_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (BIT_XOR))
            {
               CmmExpr store = result;
               CmmXorExpr result0 = new CmmXorExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               checkSymbol (BIT_XOR);
               result0.kind = bitXorExpr;
               result0.right = parse_and_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_inclusive_or_expr ()
   {

         CmmExpr result = null;
         result = parse_exclusive_or_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (BIT_OR))
            {
               CmmExpr store = result;
               CmmOrExpr result0 = new CmmOrExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               checkSymbol (BIT_OR);
               result0.kind = bitOrExpr;
               result0.right = parse_exclusive_or_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_logical_and_expr ()
   {

         CmmExpr result = null;
         result = parse_inclusive_or_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (LOG_AND))
            {
               CmmExpr store = result;
               CmmAndAndExpr result0 = new CmmAndAndExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               checkSymbol (LOG_AND);
               result0.kind = logAndExpr;
               result0.right = parse_inclusive_or_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_logical_or_expr ()
   {

         CmmExpr result = null;
         result = parse_logical_and_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (LOG_OR))
            {
               CmmExpr store = result;
               CmmOrOrExpr result0 = new CmmOrOrExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               checkSymbol (LOG_OR);
               result0.kind = logOrExpr;
               result0.right = parse_logical_and_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_assignment_expr ()
   {

         CmmExpr result = null;
         result = parse_logical_or_expr ();
         if (is_binary_expression (result))
         {
            if (isSymbol (ASSIGN) || isSymbol (PLUS_ASSIGN) || isSymbol (MINUS_ASSIGN) || isSymbol (MUL_ASSIGN) || isSymbol (DIV_ASSIGN) || isSymbol (MOD_ASSIGN) || isSymbol (SHL_ASSIGN) || isSymbol (SHR_ASSIGN) || isSymbol (BIT_AND_ASSIGN) || isSymbol (BIT_XOR_ASSIGN) || isSymbol (BIT_OR_ASSIGN) || isSymbol (QUESTION))
            {
               CmmExpr store = result;
               CmmAssignExpr result0 = new CmmAssignExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               if (isSymbol (ASSIGN))
               {
                  checkSymbol (ASSIGN);
                  result0.kind = assignExpr;
               }
               else if (isSymbol (PLUS_ASSIGN))
               {
                  checkSymbol (PLUS_ASSIGN);
                  result0.kind = addAssignExpr;
               }
               else if (isSymbol (MINUS_ASSIGN))
               {
                  checkSymbol (MINUS_ASSIGN);
                  result0.kind = subAssignExpr;
               }
               else if (isSymbol (MUL_ASSIGN))
               {
                  checkSymbol (MUL_ASSIGN);
                  result0.kind = mulAssignExpr;
               }
               else if (isSymbol (DIV_ASSIGN))
               {
                  checkSymbol (DIV_ASSIGN);
                  result0.kind = divAssignExpr;
               }
               else if (isSymbol (MOD_ASSIGN))
               {
                  checkSymbol (MOD_ASSIGN);
                  result0.kind = modAssignExpr;
               }
               else if (isSymbol (SHL_ASSIGN))
               {
                  checkSymbol (SHL_ASSIGN);
                  result0.kind = shlAssignExpr;
               }
               else if (isSymbol (SHR_ASSIGN))
               {
                  checkSymbol (SHR_ASSIGN);
                  result0.kind = shrAssignExpr;
               }
               else if (isSymbol (BIT_AND_ASSIGN))
               {
                  checkSymbol (BIT_AND_ASSIGN);
                  result0.kind = andAssignExpr;
               }
               else if (isSymbol (BIT_XOR_ASSIGN))
               {
                  checkSymbol (BIT_XOR_ASSIGN);
                  result0.kind = xorAssignExpr;
               }
               else if (isSymbol (BIT_OR_ASSIGN))
               {
                  checkSymbol (BIT_OR_ASSIGN);
                  result0.kind = orAssignExpr;
               }
               else if (isSymbol (QUESTION))
               {
                  checkSymbol (QUESTION);
                  result0.kind = condExpr;
                  result0.middle = parse_assignment_expr ();
                  checkSymbol (COLON);
               }
               else {
                  stop ("Unexpected token");
               }
               result0.right = parse_logical_or_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_colon_expr ()
   {

         CmmExpr result = null;
         result = parse_assignment_expr ();
         return result;
   }

   public CmmExpr parse_comma_expr ()
   {

         CmmExpr result = null;
         result = parse_colon_expr ();
         if (is_binary_expression (result))
         {
            while (isSymbol (COMMA))
            {
               CmmExpr store = result;
               CmmCommaExpr result0 = new CmmCommaExpr ();
               storeLocation (result0);
               result0.left = store;
               result = result0;
               checkSymbol (COMMA);
               result0.kind = commaExpr;
               result0.right = parse_colon_expr ();
               on_binary_expr (result);
            }
         }
         return result;
   }

   public CmmExpr parse_expr ()
   {

         CmmExpr result = null;
         result = parse_comma_expr ();
         on_expr (result);
         return result;
   }

   public CmmExpr parse_const_expr ()
   {

         CmmExpr result = null;
         result = parse_assignment_expr ();
         return result;
   }

   public CmmStat parse_stat ()
   {

         CmmStat result = null;
         if (testSymbols (set_5))
         {
            result = parse_flexible_stat ();
         }
         else if (isSymbol (SEMICOLON))
         {
            result = parse_empty_stat ();
         }
         else if (isSymbol (LBRACE))
         {
            result = parse_compound_stat ();
         }
         else if (isSymbol (KEYWORD_if))
         {
            result = parse_if_stat ();
         }
         else if (isSymbol (KEYWORD_while))
         {
            result = parse_while_stat ();
         }
         else if (isSymbol (KEYWORD_do))
         {
            result = parse_do_stat ();
         }
         else if (isSymbol (KEYWORD_for))
         {
            result = parse_for_stat ();
         }
         else if (isSymbol (KEYWORD_switch))
         {
            result = parse_switch_stat ();
         }
         else if (isSymbol (KEYWORD_case))
         {
            result = parse_case_stat ();
         }
         else if (isSymbol (KEYWORD_default))
         {
            result = parse_default_stat ();
         }
         else if (isSymbol (KEYWORD_break))
         {
            result = parse_break_stat ();
         }
         else if (isSymbol (KEYWORD_continue))
         {
            result = parse_continue_stat ();
         }
         else if (isSymbol (KEYWORD_return))
         {
            result = parse_return_stat ();
         }
         else if (isSymbol (KEYWORD_goto))
         {
            result = parse_goto_stat ();
         }
         else if (isSymbol (KEYWORD_try))
         {
            result = parse_try_stat ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmStat parse_nested_stat ()
   {

         CmmStat result = null;
         result = parse_stat ();
         return result;
   }

   public CmmStat parse_tail_stat ()
   {

         CmmStat result = null;
         result = parse_stat ();
         return result;
   }

   public CmmEmptyStat parse_empty_stat ()
   {

         CmmEmptyStat result = new CmmEmptyStat ();
         result.kind = emptyStat;
         storeLocation (result);
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmCompoundStat parse_compound_stat ()
   {

         CmmCompoundStat result = new CmmCompoundStat ();
         result.kind = compoundStat;
         storeLocation (result);
         checkSymbol (LBRACE);
         on_open_compound_statement (result);
         while (testSymbols (set_11))
         {
            on_declaration (result);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_stat ());
         }
         on_close_compound_statement (result);
         checkSymbol (RBRACE);
         return result;
   }

   public CmmIfStat parse_if_stat ()
   {

         CmmIfStat result = new CmmIfStat ();
         result.kind = ifStat;
         storeLocation (result);
         checkSymbol (KEYWORD_if);
         checkSymbol (LPAREN);
         result.cond = parse_condition ();
         checkSymbol (RPAREN);
         on_open_if_statement (result);
         result.then_stat = parse_nested_stat ();
         if (isSymbol (KEYWORD_else))
         {
            checkSymbol (KEYWORD_else);
            result.else_stat = parse_tail_stat ();
         }
         on_close_if_statement (result);
         return result;
   }

   public CmmWhileStat parse_while_stat ()
   {

         CmmWhileStat result = new CmmWhileStat ();
         result.kind = whileStat;
         storeLocation (result);
         checkSymbol (KEYWORD_while);
         checkSymbol (LPAREN);
         result.cond = parse_condition ();
         checkSymbol (RPAREN);
         on_open_while_statement (result);
         result.body = parse_nested_stat ();
         on_close_while_statement (result);
         return result;
   }

   public CmmDoStat parse_do_stat ()
   {

         CmmDoStat result = new CmmDoStat ();
         result.kind = doStat;
         storeLocation (result);
         checkSymbol (KEYWORD_do);
         result.body = parse_nested_stat ();
         checkSymbol (KEYWORD_while);
         checkSymbol (LPAREN);
         result.cond_expr = parse_expr ();
         checkSymbol (RPAREN);
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmForStat parse_for_stat ()
   {

         CmmForStat result = new CmmForStat ();
         result.kind = forStat;
         storeLocation (result);
         checkSymbol (KEYWORD_for);
         checkSymbol (LPAREN);
         if (testSymbols (set_5))
         {
            result.from_expr = parse_condition ();
         }
         if (isSymbol (COLON))
         {
            checkSymbol (COLON);
            result.iter_expr = parse_expr ();
         }
         else if (isSymbol (SEMICOLON))
         {
            checkSymbol (SEMICOLON);
            if (testSymbols (set_5))
            {
               result.cond_expr = parse_expr ();
            }
            checkSymbol (SEMICOLON);
            if (testSymbols (set_5))
            {
               result.step_expr = parse_expr ();
            }
         }
         else {
            stop ("Unexpected token");
         }
         checkSymbol (RPAREN);
         on_open_for_statement (result);
         result.body = parse_nested_stat ();
         on_close_for_statement (result);
         return result;
   }

   public CmmSwitchStat parse_switch_stat ()
   {

         CmmSwitchStat result = new CmmSwitchStat ();
         result.kind = switchStat;
         storeLocation (result);
         checkSymbol (KEYWORD_switch);
         checkSymbol (LPAREN);
         result.cond = parse_condition ();
         checkSymbol (RPAREN);
         on_open_switch_statement (result);
         result.body = parse_nested_stat ();
         on_close_switch_statement (result);
         return result;
   }

   public CmmCaseStat parse_case_stat ()
   {

         CmmCaseStat result = new CmmCaseStat ();
         result.kind = caseStat;
         storeLocation (result);
         checkSymbol (KEYWORD_case);
         result.case_expr = parse_expr ();
         checkSymbol (COLON);
         result.body = parse_nested_stat ();
         return result;
   }

   public CmmDefaultStat parse_default_stat ()
   {

         CmmDefaultStat result = new CmmDefaultStat ();
         result.kind = defaultStat;
         storeLocation (result);
         checkSymbol (KEYWORD_default);
         checkSymbol (COLON);
         result.body = parse_nested_stat ();
         return result;
   }

   public CmmBreakStat parse_break_stat ()
   {

         CmmBreakStat result = new CmmBreakStat ();
         result.kind = breakStat;
         storeLocation (result);
         checkSymbol (KEYWORD_break);
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmContinueStat parse_continue_stat ()
   {

         CmmContinueStat result = new CmmContinueStat ();
         result.kind = continueStat;
         storeLocation (result);
         checkSymbol (KEYWORD_continue);
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmReturnStat parse_return_stat ()
   {

         CmmReturnStat result = new CmmReturnStat ();
         result.kind = returnStat;
         storeLocation (result);
         checkSymbol (KEYWORD_return);
         if (testSymbols (set_5))
         {
            result.return_expr = parse_expr ();
         }
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmGotoStat parse_goto_stat ()
   {

         CmmGotoStat result = new CmmGotoStat ();
         result.kind = gotoStat;
         storeLocation (result);
         checkSymbol (KEYWORD_goto);
         result.goto_lab = readIdent ();
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmStat parse_flexible_stat ()
   {

         CmmStat result = null;
         on_open_flexible_stat ();
         CmmExpr result0 = parse_expr ();
         if ((isSymbol (SEMICOLON) || isSymbol (LBRACE)) && is_expression (result0))
         {
            result = parse_simple_stat (result0);
         }
         else if (isSymbol (LPAREN) && is_constructor (result0))
         {
            result = parse_constructor_declaration (result0);
         }
         else if (testSymbols (set_12))
         {
            result = parse_simple_declaration (result0);
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmSimpleStat parse_simple_stat (CmmExpr store)
   {

         CmmSimpleStat result = new CmmSimpleStat ();
         result.kind = simpleStat;
         storeLocation (result);
         result.inner_expr = store;
         on_open_simple_stat (result);
         if (isSymbol (LBRACE))
         {
            on_open_expr_block (result);
            result.body = parse_compound_stat ();
            on_close_expr_block (result);
         }
         else if (isSymbol (SEMICOLON))
         {
            checkSymbol (SEMICOLON);
            on_simple_statement (result);
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmDeclSpec parse_decl_specifier ()
   {

         CmmDeclSpec result = new CmmDeclSpec ();
         result.kind = declSpec;
         storeLocation (result);
         if (isSymbol (KEYWORD_inline))
         {
            checkSymbol (KEYWORD_inline);
            result.a_inline = true;
         }
         else if (isSymbol (KEYWORD_virtual))
         {
            checkSymbol (KEYWORD_virtual);
            result.a_virtual = true;
         }
         else if (isSymbol (KEYWORD_explicit))
         {
            checkSymbol (KEYWORD_explicit);
            result.a_explicit = true;
         }
         else if (isSymbol (KEYWORD_mutable))
         {
            checkSymbol (KEYWORD_mutable);
            result.a_mutable = true;
         }
         else if (isSymbol (KEYWORD_static))
         {
            checkSymbol (KEYWORD_static);
            result.a_static = true;
         }
         else if (isSymbol (KEYWORD_register))
         {
            checkSymbol (KEYWORD_register);
            result.a_register = true;
         }
         else {
            stop ("Unexpected token");
         }
         if (isSymbol (BIT_NOT))
         {
            checkSymbol (BIT_NOT);
            result.a_destructor = true;
            on_middle_decl_specifier (result);
         }
         result.param = parse_type_specifiers ();
         on_decl_specifier (result);
         return result;
   }

   public CmmConstSpecifier parse_const_specifier ()
   {

         CmmConstSpecifier result = new CmmConstSpecifier ();
         result.kind = constSpec;
         storeLocation (result);
         checkSymbol (KEYWORD_const);
         result.param = parse_type_specifiers ();
         on_const_specifier (result);
         return result;
   }

   public CmmVolatileSpecifier parse_volatile_specifier ()
   {

         CmmVolatileSpecifier result = new CmmVolatileSpecifier ();
         result.kind = volatileSpec;
         storeLocation (result);
         checkSymbol (KEYWORD_volatile);
         result.param = parse_type_specifiers ();
         on_volatile_specifier (result);
         return result;
   }

   public CmmTypeSpec parse_type_specifier ()
   {

         CmmTypeSpec result = new CmmTypeSpec ();
         result.kind = typeSpec;
         storeLocation (result);
         if (isSymbol (KEYWORD_signed) || isSymbol (KEYWORD_unsigned))
         {
            if (isSymbol (KEYWORD_signed))
            {
               checkSymbol (KEYWORD_signed);
               result.a_signed = true;
            }
            else if (isSymbol (KEYWORD_unsigned))
            {
               checkSymbol (KEYWORD_unsigned);
               result.a_unsigned = true;
            }
            else {
               stop ("Unexpected token");
            }
         }
         if (isSymbol (KEYWORD_short))
         {
            checkSymbol (KEYWORD_short);
            result.a_short = true;
         }
         else if (isSymbol (KEYWORD_long))
         {
            checkSymbol (KEYWORD_long);
            result.a_long = true;
            if (isSymbol (KEYWORD_long) || isSymbol (KEYWORD_double))
            {
               if (isSymbol (KEYWORD_long))
               {
                  checkSymbol (KEYWORD_long);
                  result.a_long_long = true;
               }
               else if (isSymbol (KEYWORD_double))
               {
                  checkSymbol (KEYWORD_double);
                  result.a_long_double = true;
               }
               else {
                  stop ("Unexpected token");
               }
            }
         }
         else if (isSymbol (KEYWORD_bool))
         {
            checkSymbol (KEYWORD_bool);
            result.a_bool = true;
         }
         else if (isSymbol (KEYWORD_char))
         {
            checkSymbol (KEYWORD_char);
            result.a_char = true;
         }
         else if (isSymbol (KEYWORD_wchar_t))
         {
            checkSymbol (KEYWORD_wchar_t);
            result.a_wchar = true;
         }
         else if (isSymbol (KEYWORD_int))
         {
            checkSymbol (KEYWORD_int);
            result.a_int = true;
         }
         else if (isSymbol (KEYWORD_float))
         {
            checkSymbol (KEYWORD_float);
            result.a_float = true;
         }
         else if (isSymbol (KEYWORD_double))
         {
            checkSymbol (KEYWORD_double);
            result.a_double = true;
         }
         else if (isSymbol (KEYWORD_void))
         {
            checkSymbol (KEYWORD_void);
            result.a_void = true;
         }
         else {
            stop ("Unexpected token");
         }
         on_type_specifier (result);
         return result;
   }

   public CmmTypeName parse_type_name ()
   {

         CmmTypeName result = new CmmTypeName ();
         result.kind = typeName;
         storeLocation (result);
         checkSymbol (KEYWORD_typename);
         result.qual_name = parse_qualified_name ();
         on_type_name (result);
         return result;
   }

   public CmmExpr parse_type_specifiers ()
   {

         CmmExpr result = null;
         if (isSymbol (IDENT) || isSymbol (SCOPE) || isSymbol (KEYWORD_operator))
         {
            result = parse_ident_expr ();
         }
         else if (isSymbol (KEYWORD_typename))
         {
            result = parse_type_name ();
         }
         else if (testSymbols (set_2))
         {
            result = parse_type_specifier ();
         }
         else if (isSymbol (KEYWORD_const))
         {
            result = parse_const_specifier ();
         }
         else if (isSymbol (KEYWORD_volatile))
         {
            result = parse_volatile_specifier ();
         }
         else if (testSymbols (set_3))
         {
            result = parse_decl_specifier ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmPointerDeclarator parse_pointer_declarator ()
   {

         CmmPointerDeclarator result = new CmmPointerDeclarator ();
         result.kind = pointerDeclarator;
         storeLocation (result);
         checkSymbol (STAR);
         result.cv_spec = parse_cv_specifier_list ();
         result.inner_declarator = parse_declarator ();
         return result;
   }

   public CmmReferenceDeclator parse_reference_declarator ()
   {

         CmmReferenceDeclator result = new CmmReferenceDeclator ();
         result.kind = referenceDeclarator;
         storeLocation (result);
         checkSymbol (BIT_AND);
         result.cv_spec = parse_cv_specifier_list ();
         result.inner_declarator = parse_declarator ();
         return result;
   }

   public CmmCvSpecifier parse_cv_specifier_list ()
   {

         CmmCvSpecifier result = new CmmCvSpecifier ();
         storeLocation (result);
         while (isSymbol (KEYWORD_const) || isSymbol (KEYWORD_volatile))
         {
            if (isSymbol (KEYWORD_const))
            {
               checkSymbol (KEYWORD_const);
               result.cv_const = true;
            }
            else if (isSymbol (KEYWORD_volatile))
            {
               checkSymbol (KEYWORD_volatile);
               result.cv_volatile = true;
            }
            else {
               stop ("Unexpected token");
            }
         }
         return result;
   }

   public CmmBasicDeclarator parse_basic_declarator ()
   {

         CmmBasicDeclarator result = new CmmBasicDeclarator ();
         result.kind = basicDeclarator;
         storeLocation (result);
         result.qual_name = parse_new_qualified_name ();
         return result;
   }

   public CmmEmptyDeclarator parse_empty_declarator ()
   {

         CmmEmptyDeclarator result = new CmmEmptyDeclarator ();
         result.kind = emptyDeclarator;
         storeLocation (result);
         return result;
   }

   public CmmNestedDeclarator parse_nested_declarator ()
   {

         CmmNestedDeclarator result = new CmmNestedDeclarator ();
         result.kind = nestedDeclarator;
         storeLocation (result);
         checkSymbol (LPAREN);
         result.inner_declarator = parse_declarator ();
         checkSymbol (RPAREN);
         return result;
   }

   public CmmArrayDeclarator parse_array_declarator (CmmDeclarator store)
   {

         CmmArrayDeclarator result = new CmmArrayDeclarator ();
         result.kind = arrayDeclarator;
         storeLocation (result);
         result.inner_declarator = store;
         checkSymbol (LBRACKET);
         if (testSymbols (set_5))
         {
            result.lim = parse_expr ();
         }
         checkSymbol (RBRACKET);
         return result;
   }

   public CmmFunctionDeclarator parse_function_declarator (CmmDeclarator store)
   {

         CmmFunctionDeclarator result = new CmmFunctionDeclarator ();
         result.kind = functionDeclarator;
         storeLocation (result);
         result.inner_declarator = store;
         checkSymbol (LPAREN);
         result.parameters = parse_parameter_declaration_list ();
         checkSymbol (RPAREN);
         if (isSymbol (KEYWORD_const))
         {
            checkSymbol (KEYWORD_const);
            result.a_const = true;
         }
         if (isSymbol (KEYWORD_override))
         {
            checkSymbol (KEYWORD_override);
            result.a_override = true;
         }
         if (isSymbol (KEYWORD_throw))
         {
            result.exception_spec = parse_exception_specification ();
         }
         return result;
   }

   public CmmDeclarator parse_entry_declarator ()
   {

         CmmDeclarator result = null;
         if (isSymbol (IDENT) || isSymbol (SCOPE) || isSymbol (KEYWORD_operator))
         {
            result = parse_basic_declarator ();
         }
         else if (isSymbol (LPAREN))
         {
            result = parse_nested_declarator ();
         }
         else
         {
            result = parse_empty_declarator ();
         }
         return result;
   }

   public CmmDeclarator parse_continue_declarator ()
   {

         CmmDeclarator result = null;
         result = parse_entry_declarator ();
         while (isSymbol (LBRACKET) || isSymbol (LPAREN))
         {
            if (isSymbol (LBRACKET))
            {
               result = parse_array_declarator (result);
            }
            else if (isSymbol (LPAREN))
            {
               result = parse_function_declarator (result);
            }
            else {
               stop ("Unexpected token");
            }
         }
         return result;
   }

   public CmmDeclarator parse_declarator ()
   {

         CmmDeclarator result = null;
         if (isSymbol (STAR))
         {
            result = parse_pointer_declarator ();
         }
         else if (isSymbol (BIT_AND))
         {
            result = parse_reference_declarator ();
         }
         else
         {
            result = parse_continue_declarator ();
         }
         return result;
   }

   public CmmDeclarator parse_simple_declarator ()
   {

         CmmDeclarator result = null;
         result = parse_declarator ();
         on_simple_declarator (result);
         return result;
   }

   public CmmDeclarator parse_common_declarator ()
   {

         CmmDeclarator result = null;
         result = parse_declarator ();
         return result;
   }

   public CmmDeclarator parse_constructor_declarator ()
   {

         CmmDeclarator result = null;
         CmmEmptyDeclarator result0 = parse_empty_declarator ();
         result = parse_function_declarator (result0);
         return result;
   }

   public CmmPtrSpecifierSect parse_ptr_specifier_list ()
   {

         CmmPtrSpecifierSect result = new CmmPtrSpecifierSect ();
         storeLocation (result);
         return result;
   }

   public CmmStatSect parse_parameter_declaration_list ()
   {

         CmmStatSect result = new CmmStatSect ();
         storeLocation (result);
         if (testSymbols (set_14))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_parameter_declaration ());
            while (isSymbol (COMMA))
            {
               checkSymbol (COMMA);
               result.items.resize (result.items.length + 1);
               result.items [result.items.length - 1] = (parse_parameter_declaration ());
            }
         }
         return result;
   }

   public CmmStat parse_parameter_declaration ()
   {

         CmmStat result = null;
         if (testSymbols (set_5))
         {
            CmmExpr result0 = parse_assignment_expr ();
            if (is_value_parameter (result0))
            {
               result = parse_value_parameter (result0);
            }
            else
            {
               result = parse_plain_parameter (result0);
            }
         }
         else if (isSymbol (DOTS))
         {
            result = parse_dots_parameter ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmSimpleStat parse_value_parameter (CmmExpr store)
   {

         CmmSimpleStat result = new CmmSimpleStat ();
         result.kind = simpleStat;
         storeLocation (result);
         result.inner_expr = store;
         return result;
   }

   public CmmSimpleDecl parse_plain_parameter (CmmExpr store)
   {

         CmmSimpleDecl result = new CmmSimpleDecl ();
         result.kind = simpleDecl;
         storeLocation (result);
         result.type_spec = store;
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_parameter_item ());
         return result;
   }

   public CmmSimpleItem parse_parameter_item ()
   {

         CmmSimpleItem result = new CmmSimpleItem ();
         result.kind = simpleItem;
         storeLocation (result);
         result.declarator = parse_common_declarator ();
         if (isSymbol (ASSIGN))
         {
            result.init = parse_initializer ();
         }
         result.attr = parse_attr_list ();
         return result;
   }

   public CmmDotsParam parse_dots_parameter ()
   {

         CmmDotsParam result = new CmmDotsParam ();
         result.kind = dotsParam;
         storeLocation (result);
         checkSymbol (DOTS);
         return result;
   }

   public CmmTypeId parse_type_id ()
   {

         CmmTypeId result = new CmmTypeId ();
         storeLocation (result);
         result.type_spec = parse_type_specifiers ();
         result.declarator = parse_common_declarator ();
         return result;
   }

   public CmmInitializer parse_initializer ()
   {

         CmmInitializer result = new CmmInitializer ();
         storeLocation (result);
         checkSymbol (ASSIGN);
         result.value = parse_initializer_item ();
         return result;
   }

   public CmmInitItem parse_initializer_item ()
   {

         CmmInitItem result = null;
         if (testSymbols (set_5))
         {
            result = parse_simple_initializer ();
         }
         else if (isSymbol (LBRACE))
         {
            result = parse_initializer_list ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmInitSimple parse_simple_initializer ()
   {

         CmmInitSimple result = new CmmInitSimple ();
         storeLocation (result);
         result.inner_expr = parse_assignment_expr ();
         return result;
   }

   public CmmInitList parse_initializer_list ()
   {

         CmmInitList result = new CmmInitList ();
         storeLocation (result);
         checkSymbol (LBRACE);
         if (testSymbols (set_16))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_initializer_item ());
            while (isSymbol (COMMA))
            {
               checkSymbol (COMMA);
               result.items.resize (result.items.length + 1);
               result.items [result.items.length - 1] = (parse_initializer_item ());
            }
         }
         checkSymbol (RBRACE);
         return result;
   }

   public CmmAttr parse_attr_item ()
   {

         CmmAttr result = new CmmAttr ();
         storeLocation (result);
         result.attr_expr = parse_assignment_expr ();
         return result;
   }

   public CmmAttrGroup parse_attr_group ()
   {

         CmmAttrGroup result = new CmmAttrGroup ();
         storeLocation (result);
         checkSymbol (LITERAL_1);
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_attr_item ());
         while (isSymbol (COMMA))
         {
            checkSymbol (COMMA);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_attr_item ());
         }
         checkSymbol (LITERAL_2);
         return result;
   }

   public CmmAttrSect parse_attr_list ()
   {

         CmmAttrSect result = new CmmAttrSect ();
         storeLocation (result);
         while (isSymbol (LITERAL_1))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_attr_group ());
         }
         return result;
   }

   public CmmSimpleDecl parse_simple_declaration (CmmExpr store)
   {

         CmmSimpleDecl result = new CmmSimpleDecl ();
         result.kind = simpleDecl;
         storeLocation (result);
         result.type_spec = store;
         on_open_simple_declaration (result);
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_simple_item ());
         on_simple_item (result);
         while (isSymbol (COMMA))
         {
            checkSymbol (COMMA);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_simple_item ());
            on_simple_item (result);
         }
         if (isSymbol (LBRACE))
         {
            on_open_function (result);
            result.body = parse_compound_stat ();
            on_close_function (result);
         }
         else if (isSymbol (SEMICOLON))
         {
            checkSymbol (SEMICOLON);
         }
         else {
            stop ("Unexpected token");
         }
         on_simple_declaration (result);
         return result;
   }

   public CmmSimpleItem parse_simple_item ()
   {

         CmmSimpleItem result = new CmmSimpleItem ();
         result.kind = simpleItem;
         storeLocation (result);
         result.declarator = parse_simple_declarator ();
         if (isSymbol (ASSIGN))
         {
            result.init = parse_initializer ();
         }
         result.attr = parse_attr_list ();
         return result;
   }

   public CmmSimpleDecl parse_constructor_declaration (CmmExpr store)
   {

         CmmSimpleDecl result = new CmmSimpleDecl ();
         result.kind = simpleDecl;
         storeLocation (result);
         result.type_spec = store;
         on_open_constructor_declaration (result);
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_constructor_item ());
         on_simple_item (result);
         if (isSymbol (COLON) || isSymbol (LBRACE))
         {
            on_open_function (result);
            if (isSymbol (COLON))
            {
               checkSymbol (COLON);
               result.ctor_init = parse_ctor_initializer ();
            }
            result.body = parse_compound_stat ();
            on_close_function (result);
         }
         else if (isSymbol (SEMICOLON))
         {
            checkSymbol (SEMICOLON);
         }
         else {
            stop ("Unexpected token");
         }
         on_simple_declaration (result);
         return result;
   }

   public CmmSimpleItem parse_constructor_item ()
   {

         CmmSimpleItem result = new CmmSimpleItem ();
         result.kind = simpleItem;
         storeLocation (result);
         result.declarator = parse_constructor_declarator ();
         result.attr = parse_attr_list ();
         return result;
   }

   public CmmStat parse_condition ()
   {

         CmmStat result = null;
         CmmExpr result0 = parse_expr ();
         if (is_expression (result0))
         {
            result = parse_condition_value (result0);
         }
         else
         {
            result = parse_condition_declaration (result0);
         }
         return result;
   }

   public CmmSimpleDecl parse_condition_declaration (CmmExpr store)
   {

         CmmSimpleDecl result = new CmmSimpleDecl ();
         result.kind = simpleDecl;
         storeLocation (result);
         result.type_spec = store;
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_condition_item ());
         on_simple_item (result);
         while (isSymbol (COMMA))
         {
            checkSymbol (COMMA);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_condition_item ());
            on_simple_item (result);
         }
         return result;
   }

   public CmmSimpleItem parse_condition_item ()
   {

         CmmSimpleItem result = new CmmSimpleItem ();
         result.kind = simpleItem;
         storeLocation (result);
         result.declarator = parse_simple_declarator ();
         if (isSymbol (ASSIGN))
         {
            result.init = parse_initializer ();
         }
         result.attr = parse_attr_list ();
         return result;
   }

   public CmmSimpleStat parse_condition_value (CmmExpr store)
   {

         CmmSimpleStat result = new CmmSimpleStat ();
         result.kind = simpleStat;
         storeLocation (result);
         result.inner_expr = store;
         return result;
   }

   public CmmStatSect parse_declaration_list ()
   {

         CmmStatSect result = new CmmStatSect ();
         storeLocation (result);
         while (testSymbols (set_18))
         {
            on_declaration (result);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_declaration ());
         }
         return result;
   }

   public CmmStat parse_declaration ()
   {

         CmmStat result = null;
         if (testSymbols (set_5))
         {
            result = parse_flexible_stat ();
         }
         else if (isSymbol (SEMICOLON))
         {
            result = parse_empty_stat ();
         }
         else if (isSymbol (LBRACE))
         {
            result = parse_compound_stat ();
         }
         else if (isSymbol (KEYWORD_if))
         {
            result = parse_if_stat ();
         }
         else if (isSymbol (KEYWORD_while))
         {
            result = parse_while_stat ();
         }
         else if (isSymbol (KEYWORD_do))
         {
            result = parse_do_stat ();
         }
         else if (isSymbol (KEYWORD_for))
         {
            result = parse_for_stat ();
         }
         else if (isSymbol (KEYWORD_switch))
         {
            result = parse_switch_stat ();
         }
         else if (isSymbol (KEYWORD_class) || isSymbol (KEYWORD_struct) || isSymbol (KEYWORD_union))
         {
            result = parse_class_declaration ();
         }
         else if (isSymbol (KEYWORD_enum))
         {
            result = parse_enum_declaration ();
         }
         else if (isSymbol (KEYWORD_typedef))
         {
            result = parse_typedef_declaration ();
         }
         else if (isSymbol (KEYWORD_friend))
         {
            result = parse_friend_declaration ();
         }
         else if (isSymbol (KEYWORD_namespace))
         {
            result = parse_namespace_declaration ();
         }
         else if (isSymbol (KEYWORD_using))
         {
            result = parse_using_declaration ();
         }
         else if (isSymbol (KEYWORD_extern))
         {
            result = parse_extern_declaration ();
         }
         else if (isSymbol (KEYWORD_template))
         {
            result = parse_template_declaration ();
         }
         else if (isSymbol (KEYWORD_stencil))
         {
            result = parse_stencil_declaration ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmNamespaceDecl parse_namespace_declaration ()
   {

         CmmNamespaceDecl result = new CmmNamespaceDecl ();
         result.kind = namespaceDecl;
         storeLocation (result);
         on_start_namespace (result);
         checkSymbol (KEYWORD_namespace);
         result.simp_name = parse_simple_name ();
         result.attr = parse_attr_list ();
         on_namespace (result);
         checkSymbol (LBRACE);
         on_open_namespace (result);
         result.members = parse_declaration_list ();
         on_close_namespace (result);
         checkSymbol (RBRACE);
         on_stop_namespace (result);
         return result;
   }

   public CmmUsingDecl parse_using_declaration ()
   {

         CmmUsingDecl result = new CmmUsingDecl ();
         result.kind = usingDecl;
         storeLocation (result);
         checkSymbol (KEYWORD_using);
         if (isSymbol (KEYWORD_namespace))
         {
            checkSymbol (KEYWORD_namespace);
            result.a_namespace = true;
         }
         result.qual_name = parse_qualified_name ();
         on_using (result);
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmExternDecl parse_extern_declaration ()
   {

         CmmExternDecl result = new CmmExternDecl ();
         result.kind = externDecl;
         storeLocation (result);
         checkSymbol (KEYWORD_extern);
         if (isSymbol (STRING_LITERAL))
         {
            result.language = readQuotedString ();
         }
         if (isSymbol (LBRACE))
         {
            checkSymbol (LBRACE);
            result.members = parse_declaration_list ();
            checkSymbol (RBRACE);
         }
         else if (testSymbols (set_18))
         {
            result.inner_declaration = parse_declaration ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmTypedefDecl parse_typedef_declaration ()
   {

         CmmTypedefDecl result = new CmmTypedefDecl ();
         result.kind = typedefDecl;
         storeLocation (result);
         checkSymbol (KEYWORD_typedef);
         result.type_spec = parse_type_specifiers ();
         result.declarator = parse_simple_declarator ();
         on_typedef (result);
         checkSymbol (SEMICOLON);
         return result;
   }

   public CmmFriendDecl parse_friend_declaration ()
   {

         CmmFriendDecl result = new CmmFriendDecl ();
         result.kind = friendDecl;
         storeLocation (result);
         checkSymbol (KEYWORD_friend);
         result.inner_declaration = parse_declaration ();
         return result;
   }

   public CmmEnumDecl parse_enum_declaration ()
   {

         CmmEnumDecl result = new CmmEnumDecl ();
         result.kind = enumDecl;
         storeLocation (result);
         on_start_enum (result);
         checkSymbol (KEYWORD_enum);
         result.simp_name = parse_simple_name ();
         on_enum (result);
         if (isSymbol (LBRACE))
         {
            checkSymbol (LBRACE);
            on_open_enum (result);
            result.enum_items = parse_enum_list ();
            on_close_enum (result);
            checkSymbol (RBRACE);
         }
         checkSymbol (SEMICOLON);
         on_stop_enum (result);
         return result;
   }

   public CmmEnumSect parse_enum_list ()
   {

         CmmEnumSect result = new CmmEnumSect ();
         storeLocation (result);
         if (isSymbol (IDENT))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_enumerator ());
            while (isSymbol (COMMA))
            {
               checkSymbol (COMMA);
               result.items.resize (result.items.length + 1);
               result.items [result.items.length - 1] = (parse_enumerator ());
            }
         }
         return result;
   }

   public CmmEnumItem parse_enumerator ()
   {

         CmmEnumItem result = new CmmEnumItem ();
         storeLocation (result);
         result.simp_name = parse_simple_name ();
         on_enum_item (result);
         if (isSymbol (ASSIGN))
         {
            checkSymbol (ASSIGN);
            result.init_value = parse_const_expr ();
         }
         return result;
   }

   public CmmClassDecl parse_class_declaration ()
   {

         CmmClassDecl result = new CmmClassDecl ();
         result.kind = classDecl;
         storeLocation (result);
         on_start_class (result);
         if (isSymbol (KEYWORD_class))
         {
            checkSymbol (KEYWORD_class);
            result.style = classStyle;
         }
         else if (isSymbol (KEYWORD_struct))
         {
            checkSymbol (KEYWORD_struct);
            result.style = structStyle;
         }
         else if (isSymbol (KEYWORD_union))
         {
            checkSymbol (KEYWORD_union);
            result.style = unionStyle;
         }
         else {
            stop ("Unexpected token");
         }
         result.simp_name = parse_simple_name ();
         result.attr = parse_attr_list ();
         on_class (result);
         if (isSymbol (COLON) || isSymbol (LBRACE))
         {
            if (isSymbol (COLON))
            {
               checkSymbol (COLON);
               result.base_list = parse_base_specifier_list ();
            }
            checkSymbol (LBRACE);
            on_open_class (result);
            result.members = parse_member_list ();
            on_close_class (result);
            checkSymbol (RBRACE);
         }
         checkSymbol (SEMICOLON);
         on_stop_class (result);
         return result;
   }

   public CmmMemberVisibility parse_member_visibility ()
   {

         CmmMemberVisibility result = new CmmMemberVisibility ();
         result.kind = visibilityDecl;
         storeLocation (result);
         if (isSymbol (KEYWORD_private))
         {
            checkSymbol (KEYWORD_private);
            result.access = privateAccess;
         }
         else if (isSymbol (KEYWORD_protected))
         {
            checkSymbol (KEYWORD_protected);
            result.access = protectedAccess;
         }
         else if (isSymbol (KEYWORD_public))
         {
            checkSymbol (KEYWORD_public);
            result.access = publicAccess;
         }
         else {
            stop ("Unexpected token");
         }
         on_member_visibility (result);
         checkSymbol (COLON);
         return result;
   }

   public CmmStat parse_member_item ()
   {

         CmmStat result = null;
         if (isSymbol (KEYWORD_private) || isSymbol (KEYWORD_protected) || isSymbol (KEYWORD_public))
         {
            result = parse_member_visibility ();
         }
         else if (testSymbols (set_5))
         {
            result = parse_flexible_stat ();
         }
         else if (isSymbol (SEMICOLON))
         {
            result = parse_empty_stat ();
         }
         else if (isSymbol (LBRACE))
         {
            result = parse_compound_stat ();
         }
         else if (isSymbol (KEYWORD_if))
         {
            result = parse_if_stat ();
         }
         else if (isSymbol (KEYWORD_while))
         {
            result = parse_while_stat ();
         }
         else if (isSymbol (KEYWORD_for))
         {
            result = parse_for_stat ();
         }
         else if (isSymbol (KEYWORD_class) || isSymbol (KEYWORD_struct) || isSymbol (KEYWORD_union))
         {
            result = parse_class_declaration ();
         }
         else if (isSymbol (KEYWORD_enum))
         {
            result = parse_enum_declaration ();
         }
         else if (isSymbol (KEYWORD_typedef))
         {
            result = parse_typedef_declaration ();
         }
         else if (isSymbol (KEYWORD_friend))
         {
            result = parse_friend_declaration ();
         }
         else if (isSymbol (KEYWORD_using))
         {
            result = parse_using_declaration ();
         }
         else if (isSymbol (KEYWORD_template))
         {
            result = parse_template_declaration ();
         }
         else if (isSymbol (KEYWORD_stencil))
         {
            result = parse_stencil_declaration ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmStatSect parse_member_list ()
   {

         CmmStatSect result = new CmmStatSect ();
         storeLocation (result);
         while (testSymbols (set_19))
         {
            on_declaration (result);
            on_start_member_item (result);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_member_item ());
         }
         return result;
   }

   public CmmBaseSect parse_base_specifier_list ()
   {

         CmmBaseSect result = new CmmBaseSect ();
         storeLocation (result);
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_base_specifier ());
         while (isSymbol (COMMA))
         {
            checkSymbol (COMMA);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_base_specifier ());
         }
         return result;
   }

   public CmmBaseItem parse_base_specifier ()
   {

         CmmBaseItem result = new CmmBaseItem ();
         storeLocation (result);
         if (isSymbol (KEYWORD_virtual))
         {
            checkSymbol (KEYWORD_virtual);
            result.a_virtual = true;
         }
         if (isSymbol (KEYWORD_private))
         {
            checkSymbol (KEYWORD_private);
            result.access = privateBase;
         }
         else if (isSymbol (KEYWORD_protected))
         {
            checkSymbol (KEYWORD_protected);
            result.access = protectedBase;
         }
         else if (isSymbol (KEYWORD_public))
         {
            checkSymbol (KEYWORD_public);
            result.access = publicBase;
         }
         else
         {
            result.access = unknownBase;
         }
         result.from_cls = parse_qualified_name ();
         return result;
   }

   public CmmCtorInitializer parse_ctor_initializer ()
   {

         CmmCtorInitializer result = new CmmCtorInitializer ();
         storeLocation (result);
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_member_initializer ());
         while (isSymbol (COMMA))
         {
            checkSymbol (COMMA);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_member_initializer ());
         }
         return result;
   }

   public CmmMemberInitializer parse_member_initializer ()
   {

         CmmMemberInitializer result = new CmmMemberInitializer ();
         storeLocation (result);
         result.simp_name = parse_simple_name ();
         on_member_initializer (result);
         checkSymbol (LPAREN);
         result.params = parse_expr_list ();
         checkSymbol (RPAREN);
         return result;
   }

   public CmmConvSpec parse_conversion_specifiers ()
   {

         CmmConvSpec result = new CmmConvSpec ();
         storeLocation (result);
         result.type_spec = parse_type_specifiers ();
         result.ptr_spec = parse_ptr_specifier_list ();
         return result;
   }

   public CmmSpecialFuction parse_special_function ()
   {

         CmmSpecialFuction result = new CmmSpecialFuction ();
         result.kind = specialName;
         storeLocation (result);
         checkSymbol (KEYWORD_operator);
         if (testSymbols (set_7))
         {
            result.conv = parse_conversion_specifiers ();
         }
         else if (isSymbol (KEYWORD_new))
         {
            checkSymbol (KEYWORD_new);
            result.spec_new = true;
            if (isSymbol (LBRACKET))
            {
               checkSymbol (LBRACKET);
               checkSymbol (RBRACKET);
               result.spec_new_array = true;
            }
         }
         else if (isSymbol (KEYWORD_delete))
         {
            checkSymbol (KEYWORD_delete);
            result.spec_delete = true;
            if (isSymbol (LBRACKET))
            {
               checkSymbol (LBRACKET);
               checkSymbol (RBRACKET);
               result.spec_delete_array = true;
            }
         }
         else if (isSymbol (PLUS))
         {
            checkSymbol (PLUS);
            result.spec_add = true;
         }
         else if (isSymbol (MINUS))
         {
            checkSymbol (MINUS);
            result.spec_sub = true;
         }
         else if (isSymbol (STAR))
         {
            checkSymbol (STAR);
            result.spec_mul = true;
         }
         else if (isSymbol (SLASH))
         {
            checkSymbol (SLASH);
            result.spec_div = true;
         }
         else if (isSymbol (MOD))
         {
            checkSymbol (MOD);
            result.spec_mod = true;
         }
         else if (isSymbol (BIT_XOR))
         {
            checkSymbol (BIT_XOR);
            result.spec_xor = true;
         }
         else if (isSymbol (BIT_AND))
         {
            checkSymbol (BIT_AND);
            result.spec_and = true;
         }
         else if (isSymbol (BIT_OR))
         {
            checkSymbol (BIT_OR);
            result.spec_or = true;
         }
         else if (isSymbol (BIT_NOT))
         {
            checkSymbol (BIT_NOT);
            result.spec_not = true;
         }
         else if (isSymbol (LOG_NOT))
         {
            checkSymbol (LOG_NOT);
            result.spec_log_not = true;
         }
         else if (isSymbol (ASSIGN))
         {
            checkSymbol (ASSIGN);
            result.spec_assign = true;
         }
         else if (isSymbol (LESS))
         {
            checkSymbol (LESS);
            result.spec_lt = true;
         }
         else if (isSymbol (GREATER))
         {
            checkSymbol (GREATER);
            result.spec_gt = true;
         }
         else if (isSymbol (PLUS_ASSIGN))
         {
            checkSymbol (PLUS_ASSIGN);
            result.spec_add_assign = true;
         }
         else if (isSymbol (MINUS_ASSIGN))
         {
            checkSymbol (MINUS_ASSIGN);
            result.spec_sub_assign = true;
         }
         else if (isSymbol (MUL_ASSIGN))
         {
            checkSymbol (MUL_ASSIGN);
            result.spec_mul_assign = true;
         }
         else if (isSymbol (DIV_ASSIGN))
         {
            checkSymbol (DIV_ASSIGN);
            result.spec_div_assign = true;
         }
         else if (isSymbol (MOD_ASSIGN))
         {
            checkSymbol (MOD_ASSIGN);
            result.spec_mod_assign = true;
         }
         else if (isSymbol (BIT_XOR_ASSIGN))
         {
            checkSymbol (BIT_XOR_ASSIGN);
            result.spec_xor_assign = true;
         }
         else if (isSymbol (BIT_AND_ASSIGN))
         {
            checkSymbol (BIT_AND_ASSIGN);
            result.spec_and_assign = true;
         }
         else if (isSymbol (BIT_OR_ASSIGN))
         {
            checkSymbol (BIT_OR_ASSIGN);
            result.spec_or_assign = true;
         }
         else if (isSymbol (SHL))
         {
            checkSymbol (SHL);
            result.spec_shl = true;
         }
         else if (isSymbol (SHR))
         {
            checkSymbol (SHR);
            result.spec_shr = true;
         }
         else if (isSymbol (SHR_ASSIGN))
         {
            checkSymbol (SHR_ASSIGN);
            result.spec_shl_assign = true;
         }
         else if (isSymbol (SHL_ASSIGN))
         {
            checkSymbol (SHL_ASSIGN);
            result.spec_shr_assign = true;
         }
         else if (isSymbol (EQUAL))
         {
            checkSymbol (EQUAL);
            result.spec_eq = true;
         }
         else if (isSymbol (UNEQUAL))
         {
            checkSymbol (UNEQUAL);
            result.spec_ne = true;
         }
         else if (isSymbol (LESS_OR_EQUAL))
         {
            checkSymbol (LESS_OR_EQUAL);
            result.spec_le = true;
         }
         else if (isSymbol (GREATER_OR_EQUAL))
         {
            checkSymbol (GREATER_OR_EQUAL);
            result.spec_ge = true;
         }
         else if (isSymbol (LOG_AND))
         {
            checkSymbol (LOG_AND);
            result.spec_log_and = true;
         }
         else if (isSymbol (LOG_OR))
         {
            checkSymbol (LOG_OR);
            result.spec_log_or = true;
         }
         else if (isSymbol (INC))
         {
            checkSymbol (INC);
            result.spec_inc = true;
         }
         else if (isSymbol (DEC))
         {
            checkSymbol (DEC);
            result.spec_dec = true;
         }
         else if (isSymbol (COMMA))
         {
            checkSymbol (COMMA);
            result.spec_comma = true;
         }
         else if (isSymbol (ARROW_STAR))
         {
            checkSymbol (ARROW_STAR);
            result.spec_member_deref = true;
         }
         else if (isSymbol (ARROW))
         {
            checkSymbol (ARROW);
            result.spec_deref = true;
         }
         else if (isSymbol (LPAREN))
         {
            checkSymbol (LPAREN);
            checkSymbol (RPAREN);
            result.spec_call = true;
         }
         else if (isSymbol (LBRACKET))
         {
            checkSymbol (LBRACKET);
            checkSymbol (RBRACKET);
            result.spec_index = true;
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmTemplateDecl parse_template_declaration ()
   {

         CmmTemplateDecl result = new CmmTemplateDecl ();
         result.kind = templateDecl;
         storeLocation (result);
         checkSymbol (KEYWORD_template);
         if (isSymbol (LESS))
         {
            checkSymbol (LESS);
            result.params = parse_template_param_list ();
            checkSymbol (GREATER);
         }
         result.inner_declaration = parse_declaration ();
         on_template_declaration (result);
         return result;
   }

   public CmmStencilDecl parse_stencil_declaration ()
   {

         CmmStencilDecl result = new CmmStencilDecl ();
         result.kind = stencilDecl;
         storeLocation (result);
         checkSymbol (KEYWORD_stencil);
         result.simp_name = parse_simple_name ();
         checkSymbol (LESS);
         result.params = parse_template_param_list ();
         checkSymbol (GREATER);
         on_stencil_params (result);
         checkSymbol (LBRACE);
         on_open_stencil (result);
         result.members = parse_stencil_member_list ();
         on_close_stencil (result);
         checkSymbol (RBRACE);
         on_stencil_declaration (result);
         return result;
   }

   public CmmStatSect parse_stencil_member_list ()
   {

         CmmStatSect result = new CmmStatSect ();
         storeLocation (result);
         while (testSymbols (set_18))
         {
            on_declaration (result);
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_declaration ());
         }
         return result;
   }

   public CmmTemplateParamSect parse_template_param_list ()
   {

         CmmTemplateParamSect result = new CmmTemplateParamSect ();
         storeLocation (result);
         if (testSymbols (set_20))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_template_param ());
            while (isSymbol (COMMA))
            {
               checkSymbol (COMMA);
               result.items.resize (result.items.length + 1);
               result.items [result.items.length - 1] = (parse_template_param ());
            }
         }
         return result;
   }

   public CmmTemplateParam parse_template_param ()
   {

         CmmTemplateParam result = null;
         if (isSymbol (KEYWORD_class) || isSymbol (KEYWORD_template) || isSymbol (KEYWORD_typename))
         {
            result = parse_template_type_param ();
         }
         else if (testSymbols (set_7))
         {
            result = parse_template_normal_param ();
         }
         else {
            stop ("Unexpected token");
         }
         return result;
   }

   public CmmTemplateTypeParam parse_template_type_param ()
   {

         CmmTemplateTypeParam result = new CmmTemplateTypeParam ();
         result.kind = templateTypeParam;
         storeLocation (result);
         if (isSymbol (KEYWORD_template))
         {
            checkSymbol (KEYWORD_template);
            checkSymbol (LESS);
            result.params = parse_template_param_list ();
            checkSymbol (GREATER);
         }
         if (isSymbol (KEYWORD_class))
         {
            checkSymbol (KEYWORD_class);
            result.a_class = true;
         }
         else if (isSymbol (KEYWORD_typename))
         {
            checkSymbol (KEYWORD_typename);
            result.a_typename = true;
         }
         else {
            stop ("Unexpected token");
         }
         if (isSymbol (IDENT))
         {
            result.simp_name = parse_simple_name ();
         }
         return result;
   }

   public CmmTemplateNormalParam parse_template_normal_param ()
   {

         CmmTemplateNormalParam result = new CmmTemplateNormalParam ();
         result.kind = templateCommonParam;
         storeLocation (result);
         result.type_spec = parse_type_specifiers ();
         result.declarator = parse_common_declarator ();
         if (isSymbol (ASSIGN))
         {
            checkSymbol (ASSIGN);
            result.init = parse_shift_expr ();
         }
         return result;
   }

   public CmmTemplateArgSect parse_template_arg_list ()
   {

         CmmTemplateArgSect result = new CmmTemplateArgSect ();
         storeLocation (result);
         checkSymbol (LESS);
         if (testSymbols (set_14))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_template_arg ());
            while (isSymbol (COMMA))
            {
               checkSymbol (COMMA);
               result.items.resize (result.items.length + 1);
               result.items [result.items.length - 1] = (parse_template_arg ());
            }
         }
         checkSymbol (GREATER);
         return result;
   }

   public CmmTemplateArg parse_template_arg ()
   {

         CmmTemplateArg result = new CmmTemplateArg ();
         storeLocation (result);
         result.value = parse_parameter_declaration ();
         return result;
   }

   public CmmTryStat parse_try_stat ()
   {

         CmmTryStat result = new CmmTryStat ();
         result.kind = tryStat;
         storeLocation (result);
         checkSymbol (KEYWORD_try);
         result.body = parse_compound_stat ();
         result.handlers = parse_handler_list ();
         return result;
   }

   public CmmHandlerSect parse_handler_list ()
   {

         CmmHandlerSect result = new CmmHandlerSect ();
         storeLocation (result);
         result.items.resize (result.items.length + 1);
         result.items [result.items.length - 1] = (parse_handler ());
         while (isSymbol (KEYWORD_catch))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_handler ());
         }
         return result;
   }

   public CmmHandlerItem parse_handler ()
   {

         CmmHandlerItem result = new CmmHandlerItem ();
         storeLocation (result);
         checkSymbol (KEYWORD_catch);
         checkSymbol (LPAREN);
         if (testSymbols (set_7))
         {
            result.type_spec = parse_type_specifiers ();
            result.declarator = parse_common_declarator ();
         }
         else if (isSymbol (DOTS))
         {
            checkSymbol (DOTS);
            result.dots = true;
         }
         else {
            stop ("Unexpected token");
         }
         checkSymbol (RPAREN);
         result.body = parse_compound_stat ();
         return result;
   }

   public CmmThrowExpr parse_throw_expr ()
   {

         CmmThrowExpr result = new CmmThrowExpr ();
         result.kind = throwExpr;
         storeLocation (result);
         checkSymbol (KEYWORD_throw);
         if (testSymbols (set_5))
         {
            result.inner_expr = parse_assignment_expr ();
         }
         on_throw_expr (result);
         return result;
   }

   public CmmExceptionSect parse_exception_specification ()
   {

         CmmExceptionSect result = new CmmExceptionSect ();
         storeLocation (result);
         checkSymbol (KEYWORD_throw);
         checkSymbol (LPAREN);
         if (testSymbols (set_7))
         {
            result.items.resize (result.items.length + 1);
            result.items [result.items.length - 1] = (parse_exception_specification_item ());
            while (isSymbol (COMMA))
            {
               checkSymbol (COMMA);
               result.items.resize (result.items.length + 1);
               result.items [result.items.length - 1] = (parse_exception_specification_item ());
            }
         }
         checkSymbol (RPAREN);
         return result;
   }

   public CmmExceptionItem parse_exception_specification_item ()
   {

         CmmExceptionItem result = new CmmExceptionItem ();
         storeLocation (result);
         result.type = parse_type_id ();
         return result;
   }

   public bool isSymbol (CmmSymbol sym)
   {

         return token == sym;
   }

   public void checkSymbol (CmmSymbol sym)
   {
         if (token != sym)
         {
            stop (tokenToString (sym) + " expected");
         }
         nextToken ();
   }

   public bool testSymbols (uchar [ ] table)
   {
         int pos = (int) token / 8;
         int bit = (int) token % 8;
         return (table [pos]  &  (1 << bit)) != 0;
   }

   public void stop (string msg)
   {
         error (msg);
   }

   public void stop_str ()
   {
         stop ("Unexpected " + tokenToString (token));
   }

   public void lookupKeyword ()
   {
         string s = tokenTxt;
         int n = s.length;
         if (n == 2)
         {
            if (s[0] == 'd')
            {
                  if (s[1] == 'o')
                  {
                        token = KEYWORD_do;
                  }
            }
            else if (s[0] == 'i')
            {
                  if (s[1] == 'f')
                  {
                        token = KEYWORD_if;
                  }
            }
         }
         else if (n == 3)
         {
            if (s[0] == 'f')
            {
                  if (s.substring (1,2) == "or")
                  {
                        token = KEYWORD_for;
                  }
            }
            else if (s[0] == 'i')
            {
                  if (s.substring (1,2) == "nt")
                  {
                        token = KEYWORD_int;
                  }
            }
            else if (s[0] == 'n')
            {
                  if (s.substring (1,2) == "ew")
                  {
                        token = KEYWORD_new;
                  }
            }
            else if (s[0] == 't')
            {
                  if (s.substring (1,2) == "ry")
                  {
                        token = KEYWORD_try;
                  }
            }
         }
         else if (n == 4)
         {
            if (s[0] == 'b')
            {
                  if (s.substring (1,3) == "ool")
                  {
                        token = KEYWORD_bool;
                  }
            }
            else if (s[0] == 'c')
            {
                  if (s[1] == 'a')
                  {
                        if (s.substring (2,2) == "se")
                        {
                              token = KEYWORD_case;
                        }
                  }
                  else if (s[1] == 'h')
                  {
                        if (s.substring (2,2) == "ar")
                        {
                              token = KEYWORD_char;
                        }
                  }
            }
            else if (s[0] == 'e')
            {
                  if (s[1] == 'l')
                  {
                        if (s.substring (2,2) == "se")
                        {
                              token = KEYWORD_else;
                        }
                  }
                  else if (s[1] == 'n')
                  {
                        if (s.substring (2,2) == "um")
                        {
                              token = KEYWORD_enum;
                        }
                  }
            }
            else if (s[0] == 'g')
            {
                  if (s.substring (1,3) == "oto")
                  {
                        token = KEYWORD_goto;
                  }
            }
            else if (s[0] == 'l')
            {
                  if (s.substring (1,3) == "ong")
                  {
                        token = KEYWORD_long;
                  }
            }
            else if (s[0] == 't')
            {
                  if (s.substring (1,3) == "his")
                  {
                        token = KEYWORD_this;
                  }
            }
            else if (s[0] == 'v')
            {
                  if (s.substring (1,3) == "oid")
                  {
                        token = KEYWORD_void;
                  }
            }
         }
         else if (n == 5)
         {
            if (s[0] == 'b')
            {
                  if (s.substring (1,4) == "reak")
                  {
                        token = KEYWORD_break;
                  }
            }
            else if (s[0] == 'c')
            {
                  if (s[1] == 'a')
                  {
                        if (s.substring (2,3) == "tch")
                        {
                              token = KEYWORD_catch;
                        }
                  }
                  else if (s[1] == 'l')
                  {
                        if (s.substring (2,3) == "ass")
                        {
                              token = KEYWORD_class;
                        }
                  }
                  else if (s[1] == 'o')
                  {
                        if (s.substring (2,3) == "nst")
                        {
                              token = KEYWORD_const;
                        }
                  }
            }
            else if (s[0] == 'f')
            {
                  if (s.substring (1,4) == "loat")
                  {
                        token = KEYWORD_float;
                  }
            }
            else if (s[0] == 's')
            {
                  if (s.substring (1,4) == "hort")
                  {
                        token = KEYWORD_short;
                  }
            }
            else if (s[0] == 't')
            {
                  if (s.substring (1,4) == "hrow")
                  {
                        token = KEYWORD_throw;
                  }
            }
            else if (s[0] == 'u')
            {
                  if (s[1] == 'n')
                  {
                        if (s.substring (2,3) == "ion")
                        {
                              token = KEYWORD_union;
                        }
                  }
                  else if (s[1] == 's')
                  {
                        if (s.substring (2,3) == "ing")
                        {
                              token = KEYWORD_using;
                        }
                  }
            }
            else if (s[0] == 'w')
            {
                  if (s.substring (1,4) == "hile")
                  {
                        token = KEYWORD_while;
                  }
            }
         }
         else if (n == 6)
         {
            if (s[0] == 'd')
            {
                  if (s[1] == 'e')
                  {
                        if (s.substring (2,4) == "lete")
                        {
                              token = KEYWORD_delete;
                        }
                  }
                  else if (s[1] == 'o')
                  {
                        if (s.substring (2,4) == "uble")
                        {
                              token = KEYWORD_double;
                        }
                  }
            }
            else if (s[0] == 'e')
            {
                  if (s.substring (1,5) == "xtern")
                  {
                        token = KEYWORD_extern;
                  }
            }
            else if (s[0] == 'f')
            {
                  if (s.substring (1,5) == "riend")
                  {
                        token = KEYWORD_friend;
                  }
            }
            else if (s[0] == 'i')
            {
                  if (s.substring (1,5) == "nline")
                  {
                        token = KEYWORD_inline;
                  }
            }
            else if (s[0] == 'p')
            {
                  if (s.substring (1,5) == "ublic")
                  {
                        token = KEYWORD_public;
                  }
            }
            else if (s[0] == 'r')
            {
                  if (s.substring (1,5) == "eturn")
                  {
                        token = KEYWORD_return;
                  }
            }
            else if (s[0] == 's')
            {
                  if (s[1] == 'i')
                  {
                        if (s[2] == 'g')
                        {
                              if (s.substring (3,3) == "ned")
                              {
                                    token = KEYWORD_signed;
                              }
                        }
                        else if (s[2] == 'z')
                        {
                              if (s.substring (3,3) == "eof")
                              {
                                    token = KEYWORD_sizeof;
                              }
                        }
                  }
                  else if (s[1] == 't')
                  {
                        if (s[2] == 'a')
                        {
                              if (s.substring (3,3) == "tic")
                              {
                                    token = KEYWORD_static;
                              }
                        }
                        else if (s[2] == 'r')
                        {
                              if (s.substring (3,3) == "uct")
                              {
                                    token = KEYWORD_struct;
                              }
                        }
                  }
                  else if (s[1] == 'w')
                  {
                        if (s.substring (2,4) == "itch")
                        {
                              token = KEYWORD_switch;
                        }
                  }
            }
            else if (s[0] == 't')
            {
                  if (s.substring (1,5) == "ypeid")
                  {
                        token = KEYWORD_typeid;
                  }
            }
         }
         else if (n == 7)
         {
            if (s[0] == 'd')
            {
                  if (s.substring (1,6) == "efault")
                  {
                        token = KEYWORD_default;
                  }
            }
            else if (s[0] == 'm')
            {
                  if (s.substring (1,6) == "utable")
                  {
                        token = KEYWORD_mutable;
                  }
            }
            else if (s[0] == 'p')
            {
                  if (s.substring (1,6) == "rivate")
                  {
                        token = KEYWORD_private;
                  }
            }
            else if (s[0] == 's')
            {
                  if (s.substring (1,6) == "tencil")
                  {
                        token = KEYWORD_stencil;
                  }
            }
            else if (s[0] == 't')
            {
                  if (s.substring (1,6) == "ypedef")
                  {
                        token = KEYWORD_typedef;
                  }
            }
            else if (s[0] == 'v')
            {
                  if (s.substring (1,6) == "irtual")
                  {
                        token = KEYWORD_virtual;
                  }
            }
            else if (s[0] == 'w')
            {
                  if (s.substring (1,6) == "char_t")
                  {
                        token = KEYWORD_wchar_t;
                  }
            }
         }
         else if (n == 8)
         {
            if (s[0] == 'c')
            {
                  if (s.substring (1,7) == "ontinue")
                  {
                        token = KEYWORD_continue;
                  }
            }
            else if (s[0] == 'e')
            {
                  if (s.substring (1,7) == "xplicit")
                  {
                        token = KEYWORD_explicit;
                  }
            }
            else if (s[0] == 'o')
            {
                  if (s[1] == 'p')
                  {
                        if (s.substring (2,6) == "erator")
                        {
                              token = KEYWORD_operator;
                        }
                  }
                  else if (s[1] == 'v')
                  {
                        if (s.substring (2,6) == "erride")
                        {
                              token = KEYWORD_override;
                        }
                  }
            }
            else if (s[0] == 'r')
            {
                  if (s.substring (1,7) == "egister")
                  {
                        token = KEYWORD_register;
                  }
            }
            else if (s[0] == 't')
            {
                  if (s[1] == 'e')
                  {
                        if (s.substring (2,6) == "mplate")
                        {
                              token = KEYWORD_template;
                        }
                  }
                  else if (s[1] == 'y')
                  {
                        if (s.substring (2,6) == "pename")
                        {
                              token = KEYWORD_typename;
                        }
                  }
            }
            else if (s[0] == 'u')
            {
                  if (s.substring (1,7) == "nsigned")
                  {
                        token = KEYWORD_unsigned;
                  }
            }
            else if (s[0] == 'v')
            {
                  if (s.substring (1,7) == "olatile")
                  {
                        token = KEYWORD_volatile;
                  }
            }
         }
         else if (n == 9)
         {
            if (s[0] == 'n')
            {
                  if (s.substring (1,8) == "amespace")
                  {
                        token = KEYWORD_namespace;
                  }
            }
            else if (s[0] == 'p')
            {
                  if (s.substring (1,8) == "rotected")
                  {
                        token = KEYWORD_protected;
                  }
            }
         }
         else if (n == 10)
         {
            if (s.substring (0,10) == "const_cast")
            {
                  token = KEYWORD_const_cast;
            }
         }
         else if (n == 11)
         {
            if (s.substring (0,11) == "static_cast")
            {
                  token = KEYWORD_static_cast;
            }
         }
         else if (n == 12)
         {
            if (s.substring (0,12) == "dynamic_cast")
            {
                  token = KEYWORD_dynamic_cast;
            }
         }
         else if (n == 16)
         {
            if (s.substring (0,16) == "reinterpret_cast")
            {
                  token = KEYWORD_reinterpret_cast;
            }
         }
   }

   public void processSeparator ()
   {
         if (tokenTxt == "::")
         {
            token = SCOPE;
         }
         if (tokenTxt == "->")
         {
            token = ARROW;
         }
         if (tokenTxt == "++")
         {
            token = INC;
         }
         if (tokenTxt == "--")
         {
            token = DEC;
         }
         if (tokenTxt == ".*")
         {
            token = DOT_STAR;
         }
         if (tokenTxt == "->*")
         {
            token = ARROW_STAR;
         }
         if (tokenTxt == "<<")
         {
            token = SHL;
         }
         if (tokenTxt == ">>")
         {
            token = SHR;
         }
         if (tokenTxt == "<=")
         {
            token = LESS_OR_EQUAL;
         }
         if (tokenTxt == ">=")
         {
            token = GREATER_OR_EQUAL;
         }
         if (tokenTxt == "==")
         {
            token = EQUAL;
         }
         if (tokenTxt == "!=")
         {
            token = UNEQUAL;
         }
         if (tokenTxt == "&&")
         {
            token = LOG_AND;
         }
         if (tokenTxt == "||")
         {
            token = LOG_OR;
         }
         if (tokenTxt == "+=")
         {
            token = PLUS_ASSIGN;
         }
         if (tokenTxt == "-=")
         {
            token = MINUS_ASSIGN;
         }
         if (tokenTxt == "*=")
         {
            token = MUL_ASSIGN;
         }
         if (tokenTxt == "/=")
         {
            token = DIV_ASSIGN;
         }
         if (tokenTxt == "%=")
         {
            token = MOD_ASSIGN;
         }
         if (tokenTxt == "<<=")
         {
            token = SHL_ASSIGN;
         }
         if (tokenTxt == ">>=")
         {
            token = SHR_ASSIGN;
         }
         if (tokenTxt == "&=")
         {
            token = BIT_AND_ASSIGN;
         }
         if (tokenTxt == "^=")
         {
            token = BIT_XOR_ASSIGN;
         }
         if (tokenTxt == "|=")
         {
            token = BIT_OR_ASSIGN;
         }
         if (tokenTxt == "...")
         {
            token = DOTS;
         }
         if (tokenTxt == "[[")
         {
            token = LITERAL_1;
         }
         if (tokenTxt == "]]")
         {
            token = LITERAL_2;
         }
         if (tokenTxt == "!")
         {
            token = LOG_NOT;
            if (inpCh == '=')
            {
               token = UNEQUAL;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "%")
         {
            token = MOD;
            if (inpCh == '=')
            {
               token = MOD_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "&")
         {
            token = BIT_AND;
            if (inpCh == '&')
            {
               token = LOG_AND;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
            if (inpCh == '=')
            {
               token = BIT_AND_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "(")
         {
            token = LPAREN;
         }
         if (tokenTxt == ")")
         {
            token = RPAREN;
         }
         if (tokenTxt == "*")
         {
            token = STAR;
            if (inpCh == '=')
            {
               token = MUL_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "+")
         {
            token = PLUS;
            if (inpCh == '+')
            {
               token = INC;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
            if (inpCh == '=')
            {
               token = PLUS_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == ",")
         {
            token = COMMA;
         }
         if (tokenTxt == "-")
         {
            token = MINUS;
            if (inpCh == '-')
            {
               token = DEC;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
            if (inpCh == '=')
            {
               token = MINUS_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
            if (inpCh == '>')
            {
               token = ARROW;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
               if (inpCh == '*')
               {
                  token = ARROW_STAR;
                  tokenTxt = tokenTxt + inpCh.to_string ();
                  nextCh ();
               }
            }
         }
         if (tokenTxt == ".")
         {
            token = DOT;
            if (inpCh == '*')
            {
               token = DOT_STAR;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
            if (inpCh == '.')
            {
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
               if (inpCh == '.')
               {
                  token = DOTS;
                  tokenTxt = tokenTxt + inpCh.to_string ();
                  nextCh ();
               }
            }
         }
         if (tokenTxt == "/")
         {
            token = SLASH;
            if (inpCh == '=')
            {
               token = DIV_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == ":")
         {
            token = COLON;
            if (inpCh == ':')
            {
               token = SCOPE;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == ";")
         {
            token = SEMICOLON;
         }
         if (tokenTxt == "<")
         {
            token = LESS;
            if (inpCh == '<')
            {
               token = SHL;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
               if (inpCh == '=')
               {
                  token = SHL_ASSIGN;
                  tokenTxt = tokenTxt + inpCh.to_string ();
                  nextCh ();
               }
            }
            if (inpCh == '=')
            {
               token = LESS_OR_EQUAL;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "=")
         {
            token = ASSIGN;
            if (inpCh == '=')
            {
               token = EQUAL;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == ">")
         {
            token = GREATER;
            if (inpCh == '=')
            {
               token = GREATER_OR_EQUAL;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
            if (inpCh == '>')
            {
               token = SHR;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
               if (inpCh == '=')
               {
                  token = SHR_ASSIGN;
                  tokenTxt = tokenTxt + inpCh.to_string ();
                  nextCh ();
               }
            }
         }
         if (tokenTxt == "?")
         {
            token = QUESTION;
         }
         if (tokenTxt == "[")
         {
            token = LBRACKET;
            if (inpCh == '[')
            {
               token = LITERAL_1;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "]")
         {
            token = RBRACKET;
            if (inpCh == ']')
            {
               token = LITERAL_2;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "^")
         {
            token = BIT_XOR;
            if (inpCh == '=')
            {
               token = BIT_XOR_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "{")
         {
            token = LBRACE;
         }
         if (tokenTxt == "|")
         {
            token = BIT_OR;
            if (inpCh == '=')
            {
               token = BIT_OR_ASSIGN;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
            if (inpCh == '|')
            {
               token = LOG_OR;
               tokenTxt = tokenTxt + inpCh.to_string ();
               nextCh ();
            }
         }
         if (tokenTxt == "}")
         {
            token = RBRACE;
         }
         if (tokenTxt == "~")
         {
            token = BIT_NOT;
         }
         if (token == separator)
         {
            stop ("Unknown separator");
         }
   }

   public string tokenToString (CmmSymbol value)
   {
         if (value  ==  0)
            return "<end of source text>";
         if (value  ==  1)
            return "<identifier>";
         if (value  ==  2)
            return "<number>";
         if (value  ==  3)
            return "<real_number>";
         if (value  ==  4)
            return "<character_literal>";
         if (value  ==  5)
            return "<string_literal>";
         if (value  ==  6)
            return "<unknown separator>";
         if (value  ==  7)
            return "<end of line>";
         if (value  ==  8)
            return "!";
         if (value  ==  9)
            return "!=";
         if (value  ==  10)
            return "%";
         if (value  ==  11)
            return "%=";
         if (value  ==  12)
            return "&";
         if (value  ==  13)
            return "&&";
         if (value  ==  14)
            return "&=";
         if (value  ==  15)
            return "(";
         if (value  ==  16)
            return ")";
         if (value  ==  17)
            return "*";
         if (value  ==  18)
            return "*=";
         if (value  ==  19)
            return "+";
         if (value  ==  20)
            return "++";
         if (value  ==  21)
            return "+=";
         if (value  ==  22)
            return ",";
         if (value  ==  23)
            return "-";
         if (value  ==  24)
            return "--";
         if (value  ==  25)
            return "-=";
         if (value  ==  26)
            return "->";
         if (value  ==  27)
            return "->*";
         if (value  ==  28)
            return ".";
         if (value  ==  29)
            return ".*";
         if (value  ==  30)
            return "...";
         if (value  ==  31)
            return "/";
         if (value  ==  32)
            return "/=";
         if (value  ==  33)
            return ":";
         if (value  ==  34)
            return "::";
         if (value  ==  35)
            return ";";
         if (value  ==  36)
            return "<";
         if (value  ==  37)
            return "<<";
         if (value  ==  38)
            return "<<=";
         if (value  ==  39)
            return "<=";
         if (value  ==  40)
            return "=";
         if (value  ==  41)
            return "==";
         if (value  ==  42)
            return ">";
         if (value  ==  43)
            return ">=";
         if (value  ==  44)
            return ">>";
         if (value  ==  45)
            return ">>=";
         if (value  ==  46)
            return "?";
         if (value  ==  47)
            return "[";
         if (value  ==  48)
            return "[[";
         if (value  ==  49)
            return "]";
         if (value  ==  50)
            return "]]";
         if (value  ==  51)
            return "^";
         if (value  ==  52)
            return "^=";
         if (value  ==  53)
            return "{";
         if (value  ==  54)
            return "|";
         if (value  ==  55)
            return "|=";
         if (value  ==  56)
            return "||";
         if (value  ==  57)
            return "}";
         if (value  ==  58)
            return "~";
         if (value  ==  59)
            return "bool";
         if (value  ==  60)
            return "break";
         if (value  ==  61)
            return "case";
         if (value  ==  62)
            return "catch";
         if (value  ==  63)
            return "char";
         if (value  ==  64)
            return "class";
         if (value  ==  65)
            return "const";
         if (value  ==  66)
            return "const_cast";
         if (value  ==  67)
            return "continue";
         if (value  ==  68)
            return "default";
         if (value  ==  69)
            return "delete";
         if (value  ==  70)
            return "do";
         if (value  ==  71)
            return "double";
         if (value  ==  72)
            return "dynamic_cast";
         if (value  ==  73)
            return "else";
         if (value  ==  74)
            return "enum";
         if (value  ==  75)
            return "explicit";
         if (value  ==  76)
            return "extern";
         if (value  ==  77)
            return "float";
         if (value  ==  78)
            return "for";
         if (value  ==  79)
            return "friend";
         if (value  ==  80)
            return "goto";
         if (value  ==  81)
            return "if";
         if (value  ==  82)
            return "inline";
         if (value  ==  83)
            return "int";
         if (value  ==  84)
            return "long";
         if (value  ==  85)
            return "mutable";
         if (value  ==  86)
            return "namespace";
         if (value  ==  87)
            return "new";
         if (value  ==  88)
            return "operator";
         if (value  ==  89)
            return "override";
         if (value  ==  90)
            return "private";
         if (value  ==  91)
            return "protected";
         if (value  ==  92)
            return "public";
         if (value  ==  93)
            return "register";
         if (value  ==  94)
            return "reinterpret_cast";
         if (value  ==  95)
            return "return";
         if (value  ==  96)
            return "short";
         if (value  ==  97)
            return "signed";
         if (value  ==  98)
            return "sizeof";
         if (value  ==  99)
            return "static";
         if (value  ==  100)
            return "static_cast";
         if (value  ==  101)
            return "stencil";
         if (value  ==  102)
            return "struct";
         if (value  ==  103)
            return "switch";
         if (value  ==  104)
            return "template";
         if (value  ==  105)
            return "this";
         if (value  ==  106)
            return "throw";
         if (value  ==  107)
            return "try";
         if (value  ==  108)
            return "typedef";
         if (value  ==  109)
            return "typeid";
         if (value  ==  110)
            return "typename";
         if (value  ==  111)
            return "union";
         if (value  ==  112)
            return "unsigned";
         if (value  ==  113)
            return "using";
         if (value  ==  114)
            return "virtual";
         if (value  ==  115)
            return "void";
         if (value  ==  116)
            return "volatile";
         if (value  ==  117)
            return "wchar_t";
         if (value  ==  118)
            return "while";
         return "<unknown symbol>";
   }

   public override void translate ()
   {
         if (tokenKind == nameToken)
         {
            token = IDENT;
            lookupKeyword ();
         }
         else if (tokenKind == numberToken)
         {
            token = NUMBER;
         }
         else if (tokenKind == realToken)
         {
            token = REAL_NUMBER;
         }
         else if (tokenKind == charToken)
         {
            token = CHAR_LITERAL;
         }
         else if (tokenKind == stringToken)
         {
            token = STRING_LITERAL;
         }
         else if (tokenKind == eofToken)
         {
            token = NONE;
         }
         else
         {
            token = separator;
            processSeparator ();
         }
   }

   public void storeLocation (CmmBasic item)
   {
         item.src_file = getTokenFileInx ();
         item.src_line = getTokenLine ();
         item.src_col = getTokenCol ();
   }

   public virtual void on_binary_expr (CmmExpr item)
   {
   }

   public virtual bool is_binary_expression (CmmExpr item)
   {
         return false;
   }

   public virtual bool is_postfix_expression (CmmExpr item)
   {
         return false;
   }

   public virtual bool is_cast_expression (CmmExpr item)
   {
         return false;
   }

   public virtual void on_ident_expr (CmmName item)
   {
   }

   public virtual void on_int_value (CmmIntValue item)
   {
   }

   public virtual void on_real_value (CmmRealValue item)
   {
   }

   public virtual void on_char_value (CmmCharValue item)
   {
   }

   public virtual void on_string_value (CmmStringValue item)
   {
   }

   public virtual void on_this_expr (CmmThisExpr item)
   {
   }

   public virtual void on_subexpr_expr (CmmSubexprExpr item)
   {
   }

   public virtual void on_modern_cast_expr (CmmModernCastExpr item)
   {
   }

   public virtual void on_typeid_expr (CmmTypeIdExpr item)
   {
   }

   public virtual void on_type_name (CmmTypeName item)
   {
   }

   public virtual void on_type_specifier (CmmTypeSpec item)
   {
   }

   public virtual void on_const_specifier (CmmConstSpecifier item)
   {
   }

   public virtual void on_volatile_specifier (CmmVolatileSpecifier item)
   {
   }

   public virtual void on_decl_specifier (CmmDeclSpec item)
   {
   }

   public virtual void on_index_expr (CmmIndexExpr item)
   {
   }

   public virtual void on_call_expr (CmmCallExpr item)
   {
   }

   public virtual void on_field_expr (CmmFieldExpr item)
   {
   }

   public virtual void on_ptr_field_expr (CmmPtrFieldExpr item)
   {
   }

   public virtual void on_post_inc_expr (CmmPostIncExpr item)
   {
   }

   public virtual void on_post_dec_expr (CmmPostDecExpr item)
   {
   }

   public virtual void on_bit_not_expr (CmmBitNotExpr item)
   {
   }

   public virtual void on_inc_expr (CmmIncExpr item)
   {
   }

   public virtual void on_dec_expr (CmmDecExpr item)
   {
   }

   public virtual void on_deref_expr (CmmDerefExpr item)
   {
   }

   public virtual void on_addr_expr (CmmAddrExpr item)
   {
   }

   public virtual void on_plus_expr (CmmPlusExpr item)
   {
   }

   public virtual void on_minus_expr (CmmMinusExpr item)
   {
   }

   public virtual void on_log_not_expr (CmmLogNotExpr item)
   {
   }

   public virtual void on_sizeof_expr (CmmSizeofExpr item)
   {
   }

   public virtual void on_allocation_expr (CmmNewExpr item)
   {
   }

   public virtual void on_deallocation_expr (CmmDeleteExpr item)
   {
   }

   public virtual void on_throw_expr (CmmThrowExpr item)
   {
   }

   public virtual void on_base_name (CmmName item)
   {
   }

   public virtual void on_cont_name (CmmCompoundName item)
   {
   }

   public virtual void on_template_name (CmmTemplateName item)
   {
   }

   public virtual bool is_template_name (CmmName item)
   {
         return false;
   }

   public virtual bool is_signal_slot ()
   {
         return false;
   }

   public virtual void on_middle_bit_not_expr (CmmBitNotExpr item)
   {
   }

   public virtual bool is_mul ()
   {
         return false;
   }

   public virtual bool is_add ()
   {
         return false;
   }

   public virtual void on_expr (CmmExpr item)
   {
   }

   public virtual void on_open_compound_statement (CmmCompoundStat item)
   {
   }

   public virtual void on_declaration (CmmBasic item)
   {
   }

   public virtual void on_close_compound_statement (CmmCompoundStat item)
   {
   }

   public virtual void on_open_if_statement (CmmIfStat item)
   {
   }

   public virtual void on_close_if_statement (CmmIfStat item)
   {
   }

   public virtual void on_open_while_statement (CmmWhileStat item)
   {
   }

   public virtual void on_close_while_statement (CmmWhileStat item)
   {
   }

   public virtual void on_open_for_statement (CmmForStat item)
   {
   }

   public virtual void on_close_for_statement (CmmForStat item)
   {
   }

   public virtual void on_open_switch_statement (CmmSwitchStat item)
   {
   }

   public virtual void on_close_switch_statement (CmmSwitchStat item)
   {
   }

   public virtual void on_open_flexible_stat ()
   {
   }

   public virtual bool is_expression (CmmExpr item)
   {
         return false;
   }

   public virtual bool is_constructor (CmmExpr item)
   {
         return false;
   }

   public virtual void on_open_simple_stat (CmmSimpleStat item)
   {
   }

   public virtual void on_open_expr_block (CmmSimpleStat item)
   {
   }

   public virtual void on_close_expr_block (CmmSimpleStat item)
   {
   }

   public virtual void on_simple_statement (CmmSimpleStat item)
   {
   }

   public virtual void on_middle_decl_specifier (CmmDeclSpec item)
   {
   }

   public virtual void on_simple_declarator (CmmDeclarator item)
   {
   }

   public virtual bool is_value_parameter (CmmExpr item)
   {
         return false;
   }

   public virtual void on_open_simple_declaration (CmmSimpleDecl item)
   {
   }

   public virtual void on_simple_item (CmmSimpleDecl item)
   {
   }

   public virtual void on_open_function (CmmSimpleDecl item)
   {
   }

   public virtual void on_close_function (CmmSimpleDecl item)
   {
   }

   public virtual void on_simple_declaration (CmmSimpleDecl item)
   {
   }

   public virtual void on_open_constructor_declaration (CmmSimpleDecl item)
   {
   }

   public virtual void on_start_namespace (CmmNamespaceDecl item)
   {
   }

   public virtual void on_namespace (CmmNamespaceDecl item)
   {
   }

   public virtual void on_open_namespace (CmmNamespaceDecl item)
   {
   }

   public virtual void on_close_namespace (CmmNamespaceDecl item)
   {
   }

   public virtual void on_stop_namespace (CmmNamespaceDecl item)
   {
   }

   public virtual void on_using (CmmUsingDecl item)
   {
   }

   public virtual void on_typedef (CmmTypedefDecl item)
   {
   }

   public virtual void on_start_enum (CmmEnumDecl item)
   {
   }

   public virtual void on_enum (CmmEnumDecl item)
   {
   }

   public virtual void on_open_enum (CmmEnumDecl item)
   {
   }

   public virtual void on_close_enum (CmmEnumDecl item)
   {
   }

   public virtual void on_stop_enum (CmmEnumDecl item)
   {
   }

   public virtual void on_enum_item (CmmEnumItem item)
   {
   }

   public virtual void on_start_class (CmmClassDecl item)
   {
   }

   public virtual void on_class (CmmClassDecl item)
   {
   }

   public virtual void on_open_class (CmmClassDecl item)
   {
   }

   public virtual void on_close_class (CmmClassDecl item)
   {
   }

   public virtual void on_stop_class (CmmClassDecl item)
   {
   }

   public virtual void on_member_visibility (CmmMemberVisibility item)
   {
   }

   public virtual void on_start_member_item (CmmStatSect item)
   {
   }

   public virtual void on_member_initializer (CmmMemberInitializer item)
   {
   }

   public virtual void on_template_declaration (CmmTemplateDecl item)
   {
   }

   public virtual void on_stencil_params (CmmStencilDecl item)
   {
   }

   public virtual void on_open_stencil (CmmStencilDecl item)
   {
   }

   public virtual void on_close_stencil (CmmStencilDecl item)
   {
   }

   public virtual void on_stencil_declaration (CmmStencilDecl item)
   {
   }

   public Parser ()
   {
   }
}

public class CmmBasic
{
   public int src_file;
   public int src_line;
   public int src_col;

   public CmmBasic ()
   {
      src_file = 0;
      src_line = 0;
      src_col = 0;
   }

   public virtual CmmCommon conv_CmmCommon ()
   {

         return null;
   }

   public virtual CmmExpr conv_CmmExpr ()
   {
         return null;
   }

   public virtual CmmName conv_CmmName ()
   {
         return null;
   }

   public virtual CmmUnaryExpr conv_CmmUnaryExpr ()
   {
         return null;
   }

   public virtual CmmBinaryExpr conv_CmmBinaryExpr ()
   {
         return null;
   }

   public virtual CmmStat conv_CmmStat ()
   {
         return null;
   }

   public virtual CmmDecl conv_CmmDecl ()
   {
         return null;
   }

   public virtual CmmSimpleItem conv_CmmSimpleItem ()
   {
         return null;
   }

   public virtual CmmDeclarator conv_CmmDeclarator ()
   {
         return null;
   }

   public virtual CmmPtrSpecifier conv_CmmPtrSpecifier ()
   {
         return null;
   }

   public virtual CmmContSpecifier conv_CmmContSpecifier ()
   {
         return null;
   }

   public virtual CmmTemplateParam conv_CmmTemplateParam ()
   {
         return null;
   }

   public virtual CmmExtensionStat conv_CmmExtensionStat ()
   {
         return null;
   }

   public virtual CmmSimpleName conv_CmmSimpleName ()
   {
         return null;
   }

   public virtual CmmGlobalName conv_CmmGlobalName ()
   {
         return null;
   }

   public virtual CmmDestructorName conv_CmmDestructorName ()
   {
         return null;
   }

   public virtual CmmCompoundName conv_CmmCompoundName ()
   {
         return null;
   }

   public virtual CmmTemplateName conv_CmmTemplateName ()
   {
         return null;
   }

   public virtual CmmIntValue conv_CmmIntValue ()
   {
         return null;
   }

   public virtual CmmRealValue conv_CmmRealValue ()
   {
         return null;
   }

   public virtual CmmCharValue conv_CmmCharValue ()
   {
         return null;
   }

   public virtual CmmStringValue conv_CmmStringValue ()
   {
         return null;
   }

   public virtual CmmStringCont conv_CmmStringCont ()
   {
         return null;
   }

   public virtual CmmThisExpr conv_CmmThisExpr ()
   {
         return null;
   }

   public virtual CmmLambdaExpr conv_CmmLambdaExpr ()
   {
         return null;
   }

   public virtual CmmSubexprExpr conv_CmmSubexprExpr ()
   {
         return null;
   }

   public virtual CmmSignalSlotExpr conv_CmmSignalSlotExpr ()
   {
         return null;
   }

   public virtual CmmModernCastExpr conv_CmmModernCastExpr ()
   {
         return null;
   }

   public virtual CmmTypeIdExpr conv_CmmTypeIdExpr ()
   {
         return null;
   }

   public virtual CmmIndexExpr conv_CmmIndexExpr ()
   {
         return null;
   }

   public virtual CmmCallExpr conv_CmmCallExpr ()
   {
         return null;
   }

   public virtual CmmFieldExpr conv_CmmFieldExpr ()
   {
         return null;
   }

   public virtual CmmPtrFieldExpr conv_CmmPtrFieldExpr ()
   {
         return null;
   }

   public virtual CmmPostIncExpr conv_CmmPostIncExpr ()
   {
         return null;
   }

   public virtual CmmPostDecExpr conv_CmmPostDecExpr ()
   {
         return null;
   }

   public virtual CmmExprList conv_CmmExprList ()
   {
         return null;
   }

   public virtual CmmIncExpr conv_CmmIncExpr ()
   {
         return null;
   }

   public virtual CmmDecExpr conv_CmmDecExpr ()
   {
         return null;
   }

   public virtual CmmDerefExpr conv_CmmDerefExpr ()
   {
         return null;
   }

   public virtual CmmAddrExpr conv_CmmAddrExpr ()
   {
         return null;
   }

   public virtual CmmPlusExpr conv_CmmPlusExpr ()
   {
         return null;
   }

   public virtual CmmMinusExpr conv_CmmMinusExpr ()
   {
         return null;
   }

   public virtual CmmBitNotExpr conv_CmmBitNotExpr ()
   {
         return null;
   }

   public virtual CmmLogNotExpr conv_CmmLogNotExpr ()
   {
         return null;
   }

   public virtual CmmSizeofExpr conv_CmmSizeofExpr ()
   {
         return null;
   }

   public virtual CmmNewExpr conv_CmmNewExpr ()
   {
         return null;
   }

   public virtual CmmNewTypeId conv_CmmNewTypeId ()
   {
         return null;
   }

   public virtual CmmNewArrayLimit conv_CmmNewArrayLimit ()
   {
         return null;
   }

   public virtual CmmDeleteExpr conv_CmmDeleteExpr ()
   {
         return null;
   }

   public virtual CmmEmptyStat conv_CmmEmptyStat ()
   {
         return null;
   }

   public virtual CmmCompoundStat conv_CmmCompoundStat ()
   {
         return null;
   }

   public virtual CmmIfStat conv_CmmIfStat ()
   {
         return null;
   }

   public virtual CmmWhileStat conv_CmmWhileStat ()
   {
         return null;
   }

   public virtual CmmDoStat conv_CmmDoStat ()
   {
         return null;
   }

   public virtual CmmForStat conv_CmmForStat ()
   {
         return null;
   }

   public virtual CmmSwitchStat conv_CmmSwitchStat ()
   {
         return null;
   }

   public virtual CmmCaseStat conv_CmmCaseStat ()
   {
         return null;
   }

   public virtual CmmDefaultStat conv_CmmDefaultStat ()
   {
         return null;
   }

   public virtual CmmBreakStat conv_CmmBreakStat ()
   {
         return null;
   }

   public virtual CmmContinueStat conv_CmmContinueStat ()
   {
         return null;
   }

   public virtual CmmReturnStat conv_CmmReturnStat ()
   {
         return null;
   }

   public virtual CmmGotoStat conv_CmmGotoStat ()
   {
         return null;
   }

   public virtual CmmSimpleStat conv_CmmSimpleStat ()
   {
         return null;
   }

   public virtual CmmDeclSpec conv_CmmDeclSpec ()
   {
         return null;
   }

   public virtual CmmConstSpecifier conv_CmmConstSpecifier ()
   {
         return null;
   }

   public virtual CmmVolatileSpecifier conv_CmmVolatileSpecifier ()
   {
         return null;
   }

   public virtual CmmTypeSpec conv_CmmTypeSpec ()
   {
         return null;
   }

   public virtual CmmTypeName conv_CmmTypeName ()
   {
         return null;
   }

   public virtual CmmPointerDeclarator conv_CmmPointerDeclarator ()
   {
         return null;
   }

   public virtual CmmReferenceDeclator conv_CmmReferenceDeclator ()
   {
         return null;
   }

   public virtual CmmCvSpecifier conv_CmmCvSpecifier ()
   {
         return null;
   }

   public virtual CmmBasicDeclarator conv_CmmBasicDeclarator ()
   {
         return null;
   }

   public virtual CmmEmptyDeclarator conv_CmmEmptyDeclarator ()
   {
         return null;
   }

   public virtual CmmNestedDeclarator conv_CmmNestedDeclarator ()
   {
         return null;
   }

   public virtual CmmArrayDeclarator conv_CmmArrayDeclarator ()
   {
         return null;
   }

   public virtual CmmFunctionDeclarator conv_CmmFunctionDeclarator ()
   {
         return null;
   }

   public virtual CmmPtrSpecifierSect conv_CmmPtrSpecifierSect ()
   {
         return null;
   }

   public virtual CmmStatSect conv_CmmStatSect ()
   {
         return null;
   }

   public virtual CmmSimpleDecl conv_CmmSimpleDecl ()
   {
         return null;
   }

   public virtual CmmDotsParam conv_CmmDotsParam ()
   {
         return null;
   }

   public virtual CmmTypeId conv_CmmTypeId ()
   {
         return null;
   }

   public virtual CmmInitializer conv_CmmInitializer ()
   {
         return null;
   }

   public virtual CmmInitItem conv_CmmInitItem ()
   {
         return null;
   }

   public virtual CmmInitSimple conv_CmmInitSimple ()
   {
         return null;
   }

   public virtual CmmInitList conv_CmmInitList ()
   {
         return null;
   }

   public virtual CmmAttr conv_CmmAttr ()
   {
         return null;
   }

   public virtual CmmAttrGroup conv_CmmAttrGroup ()
   {
         return null;
   }

   public virtual CmmAttrSect conv_CmmAttrSect ()
   {
         return null;
   }

   public virtual CmmNamespaceDecl conv_CmmNamespaceDecl ()
   {
         return null;
   }

   public virtual CmmUsingDecl conv_CmmUsingDecl ()
   {
         return null;
   }

   public virtual CmmExternDecl conv_CmmExternDecl ()
   {
         return null;
   }

   public virtual CmmTypedefDecl conv_CmmTypedefDecl ()
   {
         return null;
   }

   public virtual CmmFriendDecl conv_CmmFriendDecl ()
   {
         return null;
   }

   public virtual CmmEnumDecl conv_CmmEnumDecl ()
   {
         return null;
   }

   public virtual CmmEnumSect conv_CmmEnumSect ()
   {
         return null;
   }

   public virtual CmmEnumItem conv_CmmEnumItem ()
   {
         return null;
   }

   public virtual CmmClassDecl conv_CmmClassDecl ()
   {
         return null;
   }

   public virtual CmmMemberVisibility conv_CmmMemberVisibility ()
   {
         return null;
   }

   public virtual CmmBaseSect conv_CmmBaseSect ()
   {
         return null;
   }

   public virtual CmmBaseItem conv_CmmBaseItem ()
   {
         return null;
   }

   public virtual CmmCtorInitializer conv_CmmCtorInitializer ()
   {
         return null;
   }

   public virtual CmmMemberInitializer conv_CmmMemberInitializer ()
   {
         return null;
   }

   public virtual CmmConvSpec conv_CmmConvSpec ()
   {
         return null;
   }

   public virtual CmmSpecialFuction conv_CmmSpecialFuction ()
   {
         return null;
   }

   public virtual CmmTemplateDecl conv_CmmTemplateDecl ()
   {
         return null;
   }

   public virtual CmmStencilDecl conv_CmmStencilDecl ()
   {
         return null;
   }

   public virtual CmmTemplateParamSect conv_CmmTemplateParamSect ()
   {
         return null;
   }

   public virtual CmmTemplateTypeParam conv_CmmTemplateTypeParam ()
   {
         return null;
   }

   public virtual CmmTemplateNormalParam conv_CmmTemplateNormalParam ()
   {
         return null;
   }

   public virtual CmmTemplateArgSect conv_CmmTemplateArgSect ()
   {
         return null;
   }

   public virtual CmmTemplateArg conv_CmmTemplateArg ()
   {
         return null;
   }

   public virtual CmmTryStat conv_CmmTryStat ()
   {
         return null;
   }

   public virtual CmmHandlerSect conv_CmmHandlerSect ()
   {
         return null;
   }

   public virtual CmmHandlerItem conv_CmmHandlerItem ()
   {
         return null;
   }

   public virtual CmmThrowExpr conv_CmmThrowExpr ()
   {
         return null;
   }

   public virtual CmmExceptionSect conv_CmmExceptionSect ()
   {
         return null;
   }

   public virtual CmmExceptionItem conv_CmmExceptionItem ()
   {
         return null;
   }

   public virtual CmmCastExpr conv_CmmCastExpr ()
   {
         return null;
   }

   public virtual CmmPtrMemExpr conv_CmmPtrMemExpr ()
   {
         return null;
   }

   public virtual CmmMulExpr conv_CmmMulExpr ()
   {
         return null;
   }

   public virtual CmmAddExpr conv_CmmAddExpr ()
   {
         return null;
   }

   public virtual CmmShiftExpr conv_CmmShiftExpr ()
   {
         return null;
   }

   public virtual CmmRelExpr conv_CmmRelExpr ()
   {
         return null;
   }

   public virtual CmmEqExpr conv_CmmEqExpr ()
   {
         return null;
   }

   public virtual CmmAndExpr conv_CmmAndExpr ()
   {
         return null;
   }

   public virtual CmmXorExpr conv_CmmXorExpr ()
   {
         return null;
   }

   public virtual CmmOrExpr conv_CmmOrExpr ()
   {
         return null;
   }

   public virtual CmmAndAndExpr conv_CmmAndAndExpr ()
   {
         return null;
   }

   public virtual CmmOrOrExpr conv_CmmOrOrExpr ()
   {
         return null;
   }

   public virtual CmmAssignExpr conv_CmmAssignExpr ()
   {
         return null;
   }

   public virtual CmmCommaExpr conv_CmmCommaExpr ()
   {
         return null;
   }

   public virtual CmmBasic conv_CmmBasic ()
   {
         return this;
   }

   public virtual void properties (PropertyIfc prop)
   {
         prop.add_int ("src_file", this.src_file);
         prop.add_int ("src_line", this.src_line);
         prop.add_int ("src_col", this.src_col);
   }

   public virtual void subitems (TreeIfc tree)
   {
   }

   public virtual string type_name ()
   {
         return "CmmBasic";
   }
}

public class CmmCommon : CmmBasic
{
   public CmmKind kind;

   public CmmCommon ()
   {
   }

   public override CmmCommon conv_CmmCommon ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("kind", toCmmKind (this.kind));
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmCommon";
   }
}

public class CmmExpr : CmmCommon
{
   public bool type_flag;
   public bool constructor_flag;
   public bool destructor_flag;
   public CmmDecl item_decl;
   public CmmBasic item_type;
   public string alt_assign;
   public string alt_assign_index;
   public string alt_assign_param;
   public string alt_read;
   public string alt_connect;
   public CmmExpr alt_connect_expr;
   public CmmDecl alt_connect_decl;
   public string alt_connect_signal;
   public string alt_display;
   public string alt_store;
   public string alt_read_json;
   public string alt_write_json;
   public string alt_read_xml;
   public string alt_write_xml;
   public bool gpu_global;
   public bool extra_assign;
   public bool call_func;
   public CmmClassDecl class_member;
   public bool var_field;
   public bool str_field;
   public bool stream_flag;
   public bool leading_flag;
   public CmmDecl [] following_items;

   public CmmExpr ()
   {
      type_flag = false;
      constructor_flag = false;
      destructor_flag = false;
      item_decl = null;
      item_type = null;
      alt_assign = "";
      alt_assign_index = "";
      alt_assign_param = "";
      alt_read = "";
      alt_connect = "";
      alt_connect_expr = null;
      alt_connect_decl = null;
      alt_connect_signal = "";
      alt_display = "";
      alt_store = "";
      alt_read_json = "";
      alt_write_json = "";
      alt_read_xml = "";
      alt_write_xml = "";
      gpu_global = false;
      extra_assign = false;
      call_func = false;
      class_member = null;
      var_field = false;
      str_field = false;
      stream_flag = false;
      leading_flag = false;
      following_items = new CmmDecl [] { };
   }

   public override CmmExpr conv_CmmExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("type_flag", this.type_flag);
         prop.add_bool ("constructor_flag", this.constructor_flag);
         prop.add_bool ("destructor_flag", this.destructor_flag);
         prop.add_pointer ("item_decl", this.item_decl);
         prop.add_unknown ("item_type");
         prop.add_string ("alt_assign", this.alt_assign);
         prop.add_string ("alt_assign_index", this.alt_assign_index);
         prop.add_string ("alt_assign_param", this.alt_assign_param);
         prop.add_string ("alt_read", this.alt_read);
         prop.add_string ("alt_connect", this.alt_connect);
         prop.add_pointer ("alt_connect_expr", this.alt_connect_expr);
         prop.add_pointer ("alt_connect_decl", this.alt_connect_decl);
         prop.add_string ("alt_connect_signal", this.alt_connect_signal);
         prop.add_string ("alt_display", this.alt_display);
         prop.add_string ("alt_store", this.alt_store);
         prop.add_string ("alt_read_json", this.alt_read_json);
         prop.add_string ("alt_write_json", this.alt_write_json);
         prop.add_string ("alt_read_xml", this.alt_read_xml);
         prop.add_string ("alt_write_xml", this.alt_write_xml);
         prop.add_bool ("gpu_global", this.gpu_global);
         prop.add_bool ("extra_assign", this.extra_assign);
         prop.add_bool ("call_func", this.call_func);
         prop.add_pointer ("class_member", this.class_member);
         prop.add_bool ("var_field", this.var_field);
         prop.add_bool ("str_field", this.str_field);
         prop.add_bool ("stream_flag", this.stream_flag);
         prop.add_bool ("leading_flag", this.leading_flag);
         prop.add_unknown ("following_items");
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmExpr";
   }
}

public class CmmName : CmmExpr
{

   public CmmName ()
   {
   }

   public override CmmName conv_CmmName ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmName";
   }
}

public class CmmUnaryExpr : CmmExpr
{

   public CmmUnaryExpr ()
   {
   }

   public override CmmUnaryExpr conv_CmmUnaryExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmUnaryExpr";
   }
}

public class CmmBinaryExpr : CmmExpr
{

   public CmmBinaryExpr ()
   {
   }

   public override CmmBinaryExpr conv_CmmBinaryExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmBinaryExpr";
   }
}

public class CmmStat : CmmCommon
{
   public bool move_statement;

   public CmmStat ()
   {
      move_statement = false;
   }

   public override CmmStat conv_CmmStat ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("move_statement", this.move_statement);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmStat";
   }
}

public class CmmDecl : CmmStat
{

   public CmmDecl ()
   {
   }

   public override CmmDecl conv_CmmDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmDecl";
   }
}

public class CmmSimpleItem : CmmDecl
{
   public bool no_init;
   public bool extra_assign;
   public bool cont_line;
   public CmmDeclarator declarator;
   public CmmInitializer init;
   public CmmAttrSect attr;

   public CmmSimpleItem ()
   {
      no_init = false;
      extra_assign = false;
      cont_line = false;
      declarator = null;
      init = null;
      attr = null;

         kind = simpleItem;
   }

   public override CmmSimpleItem conv_CmmSimpleItem ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("no_init", this.no_init);
         prop.add_bool ("extra_assign", this.extra_assign);
         prop.add_bool ("cont_line", this.cont_line);
         prop.add_pointer ("declarator", this.declarator);
         prop.add_pointer ("init", this.init);
         prop.add_pointer ("attr", this.attr);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.declarator != null)
            tree.add ("declarator", this.declarator);
         if (this.init != null)
            tree.add ("init", this.init);
         if (this.attr != null)
            tree.add ("attr", this.attr);
   }

   public override string type_name ()
   {
         return "CmmSimpleItem";
   }
}

public class CmmDeclarator : CmmBasic
{
   public CmmDeclaratorKind kind;

   public CmmDeclarator ()
   {
   }

   public override CmmDeclarator conv_CmmDeclarator ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("kind", toCmmDeclaratorKind (this.kind));
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmDeclarator";
   }
}

public class CmmPtrSpecifier : CmmBasic
{
   public CmmPtrKind kind;

   public CmmPtrSpecifier ()
   {
   }

   public override CmmPtrSpecifier conv_CmmPtrSpecifier ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("kind", toCmmPtrKind (this.kind));
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmPtrSpecifier";
   }
}

public class CmmContSpecifier : CmmBasic
{
   public CmmContKind kind;

   public CmmContSpecifier ()
   {
   }

   public override CmmContSpecifier conv_CmmContSpecifier ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("kind", toCmmContKind (this.kind));
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmContSpecifier";
   }
}

public class CmmTemplateParam : CmmBasic
{
   public CmmTemplateParamKind kind;

   public CmmTemplateParam ()
   {

         kind = templateParam;
   }

   public override CmmTemplateParam conv_CmmTemplateParam ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("kind", toCmmTemplateParamKind (this.kind));
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmTemplateParam";
   }
}

public class CmmExtensionStat : CmmStat
{

   public CmmExtensionStat ()
   {
         kind = extensionStat;
   }

   public override CmmExtensionStat conv_CmmExtensionStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmExtensionStat";
   }
}

public class CmmSimpleName : CmmName
{
   public string id;

   public CmmSimpleName ()
   {
      id = "";

         kind = simpleName;
   }

   public override CmmSimpleName conv_CmmSimpleName ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("id", this.id);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmSimpleName";
   }
}

public class CmmGlobalName : CmmName
{
   public CmmName inner_name;

   public CmmGlobalName ()
   {
      inner_name = null;

         kind = globalName;
   }

   public override CmmGlobalName conv_CmmGlobalName ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_name", this.inner_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_name != null)
            tree.add ("inner_name", this.inner_name);
   }

   public override string type_name ()
   {
         return "CmmGlobalName";
   }
}

public class CmmDestructorName : CmmName
{
   public CmmSimpleName inner_name;

   public CmmDestructorName ()
   {
      inner_name = null;

         kind = destructorName;
   }

   public override CmmDestructorName conv_CmmDestructorName ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_name", this.inner_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_name != null)
            tree.add ("inner_name", this.inner_name);
   }

   public override string type_name ()
   {
         return "CmmDestructorName";
   }
}

public class CmmCompoundName : CmmName
{
   public CmmName left;
   public CmmName right;

   public CmmCompoundName ()
   {
      left = null;
      right = null;

         kind = compoundName;
   }

   public override CmmCompoundName conv_CmmCompoundName ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmCompoundName";
   }
}

public class CmmTemplateName : CmmName
{
   public CmmName left;
   public CmmTemplateArgSect template_args;

   public CmmTemplateName ()
   {
      left = null;
      template_args = null;

         kind = templateName;
   }

   public override CmmTemplateName conv_CmmTemplateName ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("template_args", this.template_args);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.template_args != null)
            tree.add ("template_args", this.template_args);
   }

   public override string type_name ()
   {
         return "CmmTemplateName";
   }
}

public class CmmIntValue : CmmExpr
{
   public string value;

   public CmmIntValue ()
   {
      value = "";

         kind = intValue;
   }

   public override CmmIntValue conv_CmmIntValue ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmIntValue";
   }
}

public class CmmRealValue : CmmExpr
{
   public string value;

   public CmmRealValue ()
   {
      value = "";

         kind = realValue;
   }

   public override CmmRealValue conv_CmmRealValue ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmRealValue";
   }
}

public class CmmCharValue : CmmExpr
{
   public string value;

   public CmmCharValue ()
   {
      value = "";

         kind = charValue;
   }

   public override CmmCharValue conv_CmmCharValue ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmCharValue";
   }
}

public class CmmStringValue : CmmExpr
{
   public string value;
   public CmmStringCont [] items;

   public CmmStringValue ()
   {
      value = "";
      items = new CmmStringCont [] { };

         kind = stringValue;
   }

   public override CmmStringValue conv_CmmStringValue ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmStringCont subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmStringValue";
   }
}

public class CmmStringCont : CmmBasic
{
   public string value;

   public CmmStringCont ()
   {
      value = "";
   }

   public override CmmStringCont conv_CmmStringCont ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmStringCont";
   }
}

public class CmmThisExpr : CmmExpr
{

   public CmmThisExpr ()
   {
         kind = thisExpr;
   }

   public override CmmThisExpr conv_CmmThisExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmThisExpr";
   }
}

public class CmmLambdaExpr : CmmExpr
{
   public bool by_reference;
   public CmmCompoundStat body;

   public CmmLambdaExpr ()
   {
      by_reference = false;
      body = null;

         kind = lambdaExpr;
   }

   public override CmmLambdaExpr conv_CmmLambdaExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("by_reference", this.by_reference);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmLambdaExpr";
   }
}

public class CmmSubexprExpr : CmmExpr
{
   public CmmExpr param;

   public CmmSubexprExpr ()
   {
      param = null;

         kind = subexprExpr;
   }

   public override CmmSubexprExpr conv_CmmSubexprExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmSubexprExpr";
   }
}

public class CmmSignalSlotExpr : CmmExpr
{
   public string macro_name;
   public string func_name;
   public CmmStatSect parameters;

   public CmmSignalSlotExpr ()
   {
      macro_name = "";
      func_name = "";
      parameters = null;

         kind = signalSlotExpr;
   }

   public override CmmSignalSlotExpr conv_CmmSignalSlotExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("macro_name", this.macro_name);
         prop.add_string ("func_name", this.func_name);
         prop.add_pointer ("parameters", this.parameters);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.parameters != null)
            tree.add ("parameters", this.parameters);
   }

   public override string type_name ()
   {
         return "CmmSignalSlotExpr";
   }
}

public class CmmModernCastExpr : CmmExpr
{
   public CmmModernCastExprCast_kind cast_kind;
   public CmmTypeId type;
   public CmmExpr param;

   public CmmModernCastExpr ()
   {
      cast_kind = CmmModernCastExprCast_kind.dynamicCast;
      type = null;
      param = null;

         kind = modernCastExpr;
   }

   public override CmmModernCastExpr conv_CmmModernCastExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("cast_kind", toCmmModernCastExprCast_kind (this.cast_kind));
         prop.add_pointer ("type", this.type);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type != null)
            tree.add ("type", this.type);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmModernCastExpr";
   }
}

public class CmmTypeIdExpr : CmmExpr
{
   public CmmExpr value;

   public CmmTypeIdExpr ()
   {
      value = null;

         kind = typeIdExpr;
   }

   public override CmmTypeIdExpr conv_CmmTypeIdExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.value != null)
            tree.add ("value", this.value);
   }

   public override string type_name ()
   {
         return "CmmTypeIdExpr";
   }
}

public class CmmIndexExpr : CmmExpr
{
   public CmmExpr left;
   public CmmExpr param;

   public CmmIndexExpr ()
   {
      left = null;
      param = null;

         kind = indexExpr;
   }

   public override CmmIndexExpr conv_CmmIndexExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmIndexExpr";
   }
}

public class CmmCallExpr : CmmExpr
{
   public CmmExpr left;
   public CmmExprList param_list;

   public CmmCallExpr ()
   {
      left = null;
      param_list = null;

         kind = callExpr;
   }

   public override CmmCallExpr conv_CmmCallExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("param_list", this.param_list);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.param_list != null)
            tree.add ("param_list", this.param_list);
   }

   public override string type_name ()
   {
         return "CmmCallExpr";
   }
}

public class CmmFieldExpr : CmmExpr
{
   public CmmExpr left;
   public CmmName field_name;

   public CmmFieldExpr ()
   {
      left = null;
      field_name = null;

         kind = fieldExpr;
   }

   public override CmmFieldExpr conv_CmmFieldExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("field_name", this.field_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.field_name != null)
            tree.add ("field_name", this.field_name);
   }

   public override string type_name ()
   {
         return "CmmFieldExpr";
   }
}

public class CmmPtrFieldExpr : CmmExpr
{
   public CmmExpr left;
   public CmmName field_name;

   public CmmPtrFieldExpr ()
   {
      left = null;
      field_name = null;

         kind = ptrFieldExpr;
   }

   public override CmmPtrFieldExpr conv_CmmPtrFieldExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("field_name", this.field_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.field_name != null)
            tree.add ("field_name", this.field_name);
   }

   public override string type_name ()
   {
         return "CmmPtrFieldExpr";
   }
}

public class CmmPostIncExpr : CmmExpr
{
   public CmmExpr left;

   public CmmPostIncExpr ()
   {
      left = null;

         kind = postIncExpr;
   }

   public override CmmPostIncExpr conv_CmmPostIncExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
   }

   public override string type_name ()
   {
         return "CmmPostIncExpr";
   }
}

public class CmmPostDecExpr : CmmExpr
{
   public CmmExpr left;

   public CmmPostDecExpr ()
   {
      left = null;

         kind = postDecExpr;
   }

   public override CmmPostDecExpr conv_CmmPostDecExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
   }

   public override string type_name ()
   {
         return "CmmPostDecExpr";
   }
}

public class CmmExprList : CmmBasic
{
   public CmmExpr [] items;

   public CmmExprList ()
   {
      items = new CmmExpr [] { };
   }

   public override CmmExprList conv_CmmExprList ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmExpr subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmExprList";
   }
}

public class CmmIncExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmIncExpr ()
   {
      param = null;

         kind = incExpr;
   }

   public override CmmIncExpr conv_CmmIncExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmIncExpr";
   }
}

public class CmmDecExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmDecExpr ()
   {
      param = null;

         kind = decExpr;
   }

   public override CmmDecExpr conv_CmmDecExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmDecExpr";
   }
}

public class CmmDerefExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmDerefExpr ()
   {
      param = null;

         kind = derefExpr;
   }

   public override CmmDerefExpr conv_CmmDerefExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmDerefExpr";
   }
}

public class CmmAddrExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmAddrExpr ()
   {
      param = null;

         kind = addrExpr;
   }

   public override CmmAddrExpr conv_CmmAddrExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmAddrExpr";
   }
}

public class CmmPlusExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmPlusExpr ()
   {
      param = null;

         kind = plusExpr;
   }

   public override CmmPlusExpr conv_CmmPlusExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmPlusExpr";
   }
}

public class CmmMinusExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmMinusExpr ()
   {
      param = null;

         kind = minusExpr;
   }

   public override CmmMinusExpr conv_CmmMinusExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmMinusExpr";
   }
}

public class CmmBitNotExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmBitNotExpr ()
   {
      param = null;

         kind = bitNotExpr;
   }

   public override CmmBitNotExpr conv_CmmBitNotExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmBitNotExpr";
   }
}

public class CmmLogNotExpr : CmmUnaryExpr
{
   public CmmExpr param;

   public CmmLogNotExpr ()
   {
      param = null;

         kind = logNotExpr;
   }

   public override CmmLogNotExpr conv_CmmLogNotExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmLogNotExpr";
   }
}

public class CmmSizeofExpr : CmmUnaryExpr
{
   public CmmExpr value;

   public CmmSizeofExpr ()
   {
      value = null;

         kind = sizeofExpr;
   }

   public override CmmSizeofExpr conv_CmmSizeofExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.value != null)
            tree.add ("value", this.value);
   }

   public override string type_name ()
   {
         return "CmmSizeofExpr";
   }
}

public class CmmNewExpr : CmmUnaryExpr
{
   public CmmNewTypeId type1;
   public CmmTypeId type2;
   public CmmExprList init_list;

   public CmmNewExpr ()
   {
      type1 = null;
      type2 = null;
      init_list = null;

         kind = newExpr;
   }

   public override CmmNewExpr conv_CmmNewExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type1", this.type1);
         prop.add_pointer ("type2", this.type2);
         prop.add_pointer ("init_list", this.init_list);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type1 != null)
            tree.add ("type1", this.type1);
         if (this.type2 != null)
            tree.add ("type2", this.type2);
         if (this.init_list != null)
            tree.add ("init_list", this.init_list);
   }

   public override string type_name ()
   {
         return "CmmNewExpr";
   }
}

public class CmmNewTypeId : CmmBasic
{
   public CmmExpr type_spec;
   public CmmPtrSpecifierSect ptr;
   public CmmNewArrayLimit [] items;

   public CmmNewTypeId ()
   {
      type_spec = null;
      ptr = null;
      items = new CmmNewArrayLimit [] { };
   }

   public override CmmNewTypeId conv_CmmNewTypeId ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type_spec", this.type_spec);
         prop.add_pointer ("ptr", this.ptr);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type_spec != null)
            tree.add ("type_spec", this.type_spec);
         if (this.ptr != null)
            tree.add ("ptr", this.ptr);
         foreach (weak CmmNewArrayLimit subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmNewTypeId";
   }
}

public class CmmNewArrayLimit : CmmBasic
{
   public CmmExpr value;

   public CmmNewArrayLimit ()
   {
      value = null;
   }

   public override CmmNewArrayLimit conv_CmmNewArrayLimit ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.value != null)
            tree.add ("value", this.value);
   }

   public override string type_name ()
   {
         return "CmmNewArrayLimit";
   }
}

public class CmmDeleteExpr : CmmUnaryExpr
{
   public bool a_array;
   public CmmExpr param;

   public CmmDeleteExpr ()
   {
      a_array = false;
      param = null;

         kind = deleteExpr;
   }

   public override CmmDeleteExpr conv_CmmDeleteExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("a_array", this.a_array);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmDeleteExpr";
   }
}

public class CmmEmptyStat : CmmStat
{

   public CmmEmptyStat ()
   {
         kind = emptyStat;
   }

   public override CmmEmptyStat conv_CmmEmptyStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmEmptyStat";
   }
}

public class CmmCompoundStat : CmmStat
{
   public CmmStat [] items;

   public CmmCompoundStat ()
   {
      items = new CmmStat [] { };

         kind = compoundStat;
   }

   public override CmmCompoundStat conv_CmmCompoundStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmStat subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmCompoundStat";
   }
}

public class CmmIfStat : CmmStat
{
   public CmmStat cond;
   public CmmStat then_stat;
   public CmmStat else_stat;

   public CmmIfStat ()
   {
      cond = null;
      then_stat = null;
      else_stat = null;

         kind = ifStat;
   }

   public override CmmIfStat conv_CmmIfStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("cond", this.cond);
         prop.add_pointer ("then_stat", this.then_stat);
         prop.add_pointer ("else_stat", this.else_stat);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.cond != null)
            tree.add ("cond", this.cond);
         if (this.then_stat != null)
            tree.add ("then_stat", this.then_stat);
         if (this.else_stat != null)
            tree.add ("else_stat", this.else_stat);
   }

   public override string type_name ()
   {
         return "CmmIfStat";
   }
}

public class CmmWhileStat : CmmStat
{
   public CmmStat cond;
   public CmmStat body;

   public CmmWhileStat ()
   {
      cond = null;
      body = null;

         kind = whileStat;
   }

   public override CmmWhileStat conv_CmmWhileStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("cond", this.cond);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.cond != null)
            tree.add ("cond", this.cond);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmWhileStat";
   }
}

public class CmmDoStat : CmmStat
{
   public CmmStat body;
   public CmmExpr cond_expr;

   public CmmDoStat ()
   {
      body = null;
      cond_expr = null;

         kind = doStat;
   }

   public override CmmDoStat conv_CmmDoStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("body", this.body);
         prop.add_pointer ("cond_expr", this.cond_expr);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.body != null)
            tree.add ("body", this.body);
         if (this.cond_expr != null)
            tree.add ("cond_expr", this.cond_expr);
   }

   public override string type_name ()
   {
         return "CmmDoStat";
   }
}

public class CmmForStat : CmmStat
{
   public CmmStat from_expr;
   public CmmExpr iter_expr;
   public CmmExpr cond_expr;
   public CmmExpr step_expr;
   public CmmStat body;

   public CmmForStat ()
   {
      from_expr = null;
      iter_expr = null;
      cond_expr = null;
      step_expr = null;
      body = null;

         kind = forStat;
   }

   public override CmmForStat conv_CmmForStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("from_expr", this.from_expr);
         prop.add_pointer ("iter_expr", this.iter_expr);
         prop.add_pointer ("cond_expr", this.cond_expr);
         prop.add_pointer ("step_expr", this.step_expr);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.from_expr != null)
            tree.add ("from_expr", this.from_expr);
         if (this.iter_expr != null)
            tree.add ("iter_expr", this.iter_expr);
         if (this.cond_expr != null)
            tree.add ("cond_expr", this.cond_expr);
         if (this.step_expr != null)
            tree.add ("step_expr", this.step_expr);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmForStat";
   }
}

public class CmmSwitchStat : CmmStat
{
   public CmmStat cond;
   public CmmStat body;

   public CmmSwitchStat ()
   {
      cond = null;
      body = null;

         kind = switchStat;
   }

   public override CmmSwitchStat conv_CmmSwitchStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("cond", this.cond);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.cond != null)
            tree.add ("cond", this.cond);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmSwitchStat";
   }
}

public class CmmCaseStat : CmmStat
{
   public CmmExpr case_expr;
   public CmmStat body;

   public CmmCaseStat ()
   {
      case_expr = null;
      body = null;

         kind = caseStat;
   }

   public override CmmCaseStat conv_CmmCaseStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("case_expr", this.case_expr);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.case_expr != null)
            tree.add ("case_expr", this.case_expr);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmCaseStat";
   }
}

public class CmmDefaultStat : CmmStat
{
   public CmmStat body;

   public CmmDefaultStat ()
   {
      body = null;

         kind = defaultStat;
   }

   public override CmmDefaultStat conv_CmmDefaultStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmDefaultStat";
   }
}

public class CmmBreakStat : CmmStat
{

   public CmmBreakStat ()
   {
         kind = breakStat;
   }

   public override CmmBreakStat conv_CmmBreakStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmBreakStat";
   }
}

public class CmmContinueStat : CmmStat
{

   public CmmContinueStat ()
   {
         kind = continueStat;
   }

   public override CmmContinueStat conv_CmmContinueStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmContinueStat";
   }
}

public class CmmReturnStat : CmmStat
{
   public CmmExpr return_expr;

   public CmmReturnStat ()
   {
      return_expr = null;

         kind = returnStat;
   }

   public override CmmReturnStat conv_CmmReturnStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("return_expr", this.return_expr);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.return_expr != null)
            tree.add ("return_expr", this.return_expr);
   }

   public override string type_name ()
   {
         return "CmmReturnStat";
   }
}

public class CmmGotoStat : CmmStat
{
   public string goto_lab;

   public CmmGotoStat ()
   {
      goto_lab = "";

         kind = gotoStat;
   }

   public override CmmGotoStat conv_CmmGotoStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("goto_lab", this.goto_lab);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmGotoStat";
   }
}

public class CmmSimpleStat : CmmStat
{
   public CmmExpr inner_expr;
   public CmmCompoundStat body;

   public CmmSimpleStat ()
   {
      inner_expr = null;
      body = null;

         kind = simpleStat;
   }

   public override CmmSimpleStat conv_CmmSimpleStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_expr", this.inner_expr);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_expr != null)
            tree.add ("inner_expr", this.inner_expr);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmSimpleStat";
   }
}

public class CmmDeclSpec : CmmExpr
{
   public bool a_inline;
   public bool a_virtual;
   public bool a_explicit;
   public bool a_mutable;
   public bool a_static;
   public bool a_register;
   public bool a_destructor;
   public CmmExpr param;

   public CmmDeclSpec ()
   {
      a_inline = false;
      a_virtual = false;
      a_explicit = false;
      a_mutable = false;
      a_static = false;
      a_register = false;
      a_destructor = false;
      param = null;

         kind = declSpec;
   }

   public override CmmDeclSpec conv_CmmDeclSpec ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("a_inline", this.a_inline);
         prop.add_bool ("a_virtual", this.a_virtual);
         prop.add_bool ("a_explicit", this.a_explicit);
         prop.add_bool ("a_mutable", this.a_mutable);
         prop.add_bool ("a_static", this.a_static);
         prop.add_bool ("a_register", this.a_register);
         prop.add_bool ("a_destructor", this.a_destructor);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmDeclSpec";
   }
}

public class CmmConstSpecifier : CmmExpr
{
   public CmmExpr param;

   public CmmConstSpecifier ()
   {
      param = null;

         kind = constSpec;
   }

   public override CmmConstSpecifier conv_CmmConstSpecifier ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmConstSpecifier";
   }
}

public class CmmVolatileSpecifier : CmmExpr
{
   public CmmExpr param;

   public CmmVolatileSpecifier ()
   {
      param = null;

         kind = volatileSpec;
   }

   public override CmmVolatileSpecifier conv_CmmVolatileSpecifier ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("param", this.param);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.param != null)
            tree.add ("param", this.param);
   }

   public override string type_name ()
   {
         return "CmmVolatileSpecifier";
   }
}

public class CmmTypeSpec : CmmExpr
{
   public bool a_signed;
   public bool a_unsigned;
   public bool a_short;
   public bool a_long;
   public bool a_long_long;
   public bool a_long_double;
   public bool a_bool;
   public bool a_char;
   public bool a_wchar;
   public bool a_int;
   public bool a_float;
   public bool a_double;
   public bool a_void;

   public CmmTypeSpec ()
   {
      a_signed = false;
      a_unsigned = false;
      a_short = false;
      a_long = false;
      a_long_long = false;
      a_long_double = false;
      a_bool = false;
      a_char = false;
      a_wchar = false;
      a_int = false;
      a_float = false;
      a_double = false;
      a_void = false;

         kind = typeSpec;
   }

   public override CmmTypeSpec conv_CmmTypeSpec ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("a_signed", this.a_signed);
         prop.add_bool ("a_unsigned", this.a_unsigned);
         prop.add_bool ("a_short", this.a_short);
         prop.add_bool ("a_long", this.a_long);
         prop.add_bool ("a_long_long", this.a_long_long);
         prop.add_bool ("a_long_double", this.a_long_double);
         prop.add_bool ("a_bool", this.a_bool);
         prop.add_bool ("a_char", this.a_char);
         prop.add_bool ("a_wchar", this.a_wchar);
         prop.add_bool ("a_int", this.a_int);
         prop.add_bool ("a_float", this.a_float);
         prop.add_bool ("a_double", this.a_double);
         prop.add_bool ("a_void", this.a_void);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmTypeSpec";
   }
}

public class CmmTypeName : CmmExpr
{
   public CmmName qual_name;

   public CmmTypeName ()
   {
      qual_name = null;

         kind = typeName;
   }

   public override CmmTypeName conv_CmmTypeName ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("qual_name", this.qual_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.qual_name != null)
            tree.add ("qual_name", this.qual_name);
   }

   public override string type_name ()
   {
         return "CmmTypeName";
   }
}

public class CmmPointerDeclarator : CmmDeclarator
{
   public CmmCvSpecifier cv_spec;
   public CmmDeclarator inner_declarator;

   public CmmPointerDeclarator ()
   {
      cv_spec = null;
      inner_declarator = null;

         kind = pointerDeclarator;
   }

   public override CmmPointerDeclarator conv_CmmPointerDeclarator ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("cv_spec", this.cv_spec);
         prop.add_pointer ("inner_declarator", this.inner_declarator);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.cv_spec != null)
            tree.add ("cv_spec", this.cv_spec);
         if (this.inner_declarator != null)
            tree.add ("inner_declarator", this.inner_declarator);
   }

   public override string type_name ()
   {
         return "CmmPointerDeclarator";
   }
}

public class CmmReferenceDeclator : CmmDeclarator
{
   public CmmCvSpecifier cv_spec;
   public CmmDeclarator inner_declarator;

   public CmmReferenceDeclator ()
   {
      cv_spec = null;
      inner_declarator = null;

         kind = referenceDeclarator;
   }

   public override CmmReferenceDeclator conv_CmmReferenceDeclator ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("cv_spec", this.cv_spec);
         prop.add_pointer ("inner_declarator", this.inner_declarator);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.cv_spec != null)
            tree.add ("cv_spec", this.cv_spec);
         if (this.inner_declarator != null)
            tree.add ("inner_declarator", this.inner_declarator);
   }

   public override string type_name ()
   {
         return "CmmReferenceDeclator";
   }
}

public class CmmCvSpecifier : CmmBasic
{
   public bool cv_const;
   public bool cv_volatile;

   public CmmCvSpecifier ()
   {
      cv_const = false;
      cv_volatile = false;
   }

   public override CmmCvSpecifier conv_CmmCvSpecifier ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("cv_const", this.cv_const);
         prop.add_bool ("cv_volatile", this.cv_volatile);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmCvSpecifier";
   }
}

public class CmmBasicDeclarator : CmmDeclarator
{
   public CmmName qual_name;

   public CmmBasicDeclarator ()
   {
      qual_name = null;

         kind = basicDeclarator;
   }

   public override CmmBasicDeclarator conv_CmmBasicDeclarator ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("qual_name", this.qual_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.qual_name != null)
            tree.add ("qual_name", this.qual_name);
   }

   public override string type_name ()
   {
         return "CmmBasicDeclarator";
   }
}

public class CmmEmptyDeclarator : CmmDeclarator
{

   public CmmEmptyDeclarator ()
   {
         kind = emptyDeclarator;
   }

   public override CmmEmptyDeclarator conv_CmmEmptyDeclarator ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmEmptyDeclarator";
   }
}

public class CmmNestedDeclarator : CmmDeclarator
{
   public CmmDeclarator inner_declarator;

   public CmmNestedDeclarator ()
   {
      inner_declarator = null;

         kind = nestedDeclarator;
   }

   public override CmmNestedDeclarator conv_CmmNestedDeclarator ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_declarator", this.inner_declarator);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_declarator != null)
            tree.add ("inner_declarator", this.inner_declarator);
   }

   public override string type_name ()
   {
         return "CmmNestedDeclarator";
   }
}

public class CmmArrayDeclarator : CmmDeclarator
{
   public CmmDeclarator inner_declarator;
   public CmmExpr lim;

   public CmmArrayDeclarator ()
   {
      inner_declarator = null;
      lim = null;

         kind = arrayDeclarator;
   }

   public override CmmArrayDeclarator conv_CmmArrayDeclarator ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_declarator", this.inner_declarator);
         prop.add_pointer ("lim", this.lim);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_declarator != null)
            tree.add ("inner_declarator", this.inner_declarator);
         if (this.lim != null)
            tree.add ("lim", this.lim);
   }

   public override string type_name ()
   {
         return "CmmArrayDeclarator";
   }
}

public class CmmFunctionDeclarator : CmmDeclarator
{
   public CmmDeclarator inner_declarator;
   public CmmStatSect parameters;
   public bool a_const;
   public bool a_override;
   public CmmExceptionSect exception_spec;

   public CmmFunctionDeclarator ()
   {
      inner_declarator = null;
      parameters = null;
      a_const = false;
      a_override = false;
      exception_spec = null;

         kind = functionDeclarator;
   }

   public override CmmFunctionDeclarator conv_CmmFunctionDeclarator ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_declarator", this.inner_declarator);
         prop.add_pointer ("parameters", this.parameters);
         prop.add_bool ("a_const", this.a_const);
         prop.add_bool ("a_override", this.a_override);
         prop.add_pointer ("exception_spec", this.exception_spec);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_declarator != null)
            tree.add ("inner_declarator", this.inner_declarator);
         if (this.parameters != null)
            tree.add ("parameters", this.parameters);
         if (this.exception_spec != null)
            tree.add ("exception_spec", this.exception_spec);
   }

   public override string type_name ()
   {
         return "CmmFunctionDeclarator";
   }
}

public class CmmPtrSpecifierSect : CmmBasic
{

   public CmmPtrSpecifierSect ()
   {
   }

   public override CmmPtrSpecifierSect conv_CmmPtrSpecifierSect ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmPtrSpecifierSect";
   }
}

public class CmmStatSect : CmmBasic
{
   public CmmStat [] items;

   public CmmStatSect ()
   {
      items = new CmmStat [] { };
   }

   public override CmmStatSect conv_CmmStatSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmStat subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmStatSect";
   }
}

public class CmmSimpleDecl : CmmDecl
{
   public CmmExpr type_spec;
   public CmmSimpleItem [] items;
   public CmmCompoundStat body;
   public CmmCtorInitializer ctor_init;

   public CmmSimpleDecl ()
   {
      type_spec = null;
      items = new CmmSimpleItem [] { };
      body = null;
      ctor_init = null;

         kind = simpleDecl;
   }

   public override CmmSimpleDecl conv_CmmSimpleDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type_spec", this.type_spec);
         prop.add_pointer ("body", this.body);
         prop.add_pointer ("ctor_init", this.ctor_init);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type_spec != null)
            tree.add ("type_spec", this.type_spec);
         if (this.body != null)
            tree.add ("body", this.body);
         if (this.ctor_init != null)
            tree.add ("ctor_init", this.ctor_init);
         foreach (weak CmmSimpleItem subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmSimpleDecl";
   }
}

public class CmmDotsParam : CmmStat
{

   public CmmDotsParam ()
   {
         kind = dotsParam;
   }

   public override CmmDotsParam conv_CmmDotsParam ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmDotsParam";
   }
}

public class CmmTypeId : CmmBasic
{
   public CmmExpr type_spec;
   public CmmDeclarator declarator;

   public CmmTypeId ()
   {
      type_spec = null;
      declarator = null;
   }

   public override CmmTypeId conv_CmmTypeId ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type_spec", this.type_spec);
         prop.add_pointer ("declarator", this.declarator);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type_spec != null)
            tree.add ("type_spec", this.type_spec);
         if (this.declarator != null)
            tree.add ("declarator", this.declarator);
   }

   public override string type_name ()
   {
         return "CmmTypeId";
   }
}

public class CmmInitializer : CmmBasic
{
   public CmmInitItem value;

   public CmmInitializer ()
   {
      value = null;
   }

   public override CmmInitializer conv_CmmInitializer ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.value != null)
            tree.add ("value", this.value);
   }

   public override string type_name ()
   {
         return "CmmInitializer";
   }
}

public class CmmInitItem : CmmBasic
{

   public CmmInitItem ()
   {
   }

   public override CmmInitItem conv_CmmInitItem ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmInitItem";
   }
}

public class CmmInitSimple : CmmInitItem
{
   public CmmExpr inner_expr;

   public CmmInitSimple ()
   {
      inner_expr = null;
   }

   public override CmmInitSimple conv_CmmInitSimple ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_expr", this.inner_expr);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_expr != null)
            tree.add ("inner_expr", this.inner_expr);
   }

   public override string type_name ()
   {
         return "CmmInitSimple";
   }
}

public class CmmInitList : CmmInitItem
{
   public CmmInitItem [] items;

   public CmmInitList ()
   {
      items = new CmmInitItem [] { };
   }

   public override CmmInitList conv_CmmInitList ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmInitItem subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmInitList";
   }
}

public class CmmAttr : CmmBasic
{
   public CmmExpr attr_expr;

   public CmmAttr ()
   {
      attr_expr = null;
   }

   public override CmmAttr conv_CmmAttr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("attr_expr", this.attr_expr);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.attr_expr != null)
            tree.add ("attr_expr", this.attr_expr);
   }

   public override string type_name ()
   {
         return "CmmAttr";
   }
}

public class CmmAttrGroup : CmmBasic
{
   public CmmAttr [] items;

   public CmmAttrGroup ()
   {
      items = new CmmAttr [] { };
   }

   public override CmmAttrGroup conv_CmmAttrGroup ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmAttr subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmAttrGroup";
   }
}

public class CmmAttrSect : CmmBasic
{
   public CmmAttrGroup [] items;

   public CmmAttrSect ()
   {
      items = new CmmAttrGroup [] { };
   }

   public override CmmAttrSect conv_CmmAttrSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmAttrGroup subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmAttrSect";
   }
}

public class CmmNamespaceDecl : CmmDecl
{
   public CmmSimpleName simp_name;
   public CmmAttrSect attr;
   public CmmStatSect members;

   public CmmNamespaceDecl ()
   {
      simp_name = null;
      attr = null;
      members = null;

         kind = namespaceDecl;
   }

   public override CmmNamespaceDecl conv_CmmNamespaceDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("simp_name", this.simp_name);
         prop.add_pointer ("attr", this.attr);
         prop.add_pointer ("members", this.members);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.simp_name != null)
            tree.add ("simp_name", this.simp_name);
         if (this.attr != null)
            tree.add ("attr", this.attr);
         if (this.members != null)
            tree.add ("members", this.members);
   }

   public override string type_name ()
   {
         return "CmmNamespaceDecl";
   }
}

public class CmmUsingDecl : CmmDecl
{
   public bool a_namespace;
   public CmmName qual_name;

   public CmmUsingDecl ()
   {
      a_namespace = false;
      qual_name = null;

         kind = usingDecl;
   }

   public override CmmUsingDecl conv_CmmUsingDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("a_namespace", this.a_namespace);
         prop.add_pointer ("qual_name", this.qual_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.qual_name != null)
            tree.add ("qual_name", this.qual_name);
   }

   public override string type_name ()
   {
         return "CmmUsingDecl";
   }
}

public class CmmExternDecl : CmmDecl
{
   public string language;
   public CmmStatSect members;
   public CmmStat inner_declaration;

   public CmmExternDecl ()
   {
      language = "";
      members = null;
      inner_declaration = null;

         kind = externDecl;
   }

   public override CmmExternDecl conv_CmmExternDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("language", this.language);
         prop.add_pointer ("members", this.members);
         prop.add_pointer ("inner_declaration", this.inner_declaration);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.members != null)
            tree.add ("members", this.members);
         if (this.inner_declaration != null)
            tree.add ("inner_declaration", this.inner_declaration);
   }

   public override string type_name ()
   {
         return "CmmExternDecl";
   }
}

public class CmmTypedefDecl : CmmDecl
{
   public CmmExpr type_spec;
   public CmmDeclarator declarator;

   public CmmTypedefDecl ()
   {
      type_spec = null;
      declarator = null;

         kind = typedefDecl;
   }

   public override CmmTypedefDecl conv_CmmTypedefDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type_spec", this.type_spec);
         prop.add_pointer ("declarator", this.declarator);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type_spec != null)
            tree.add ("type_spec", this.type_spec);
         if (this.declarator != null)
            tree.add ("declarator", this.declarator);
   }

   public override string type_name ()
   {
         return "CmmTypedefDecl";
   }
}

public class CmmFriendDecl : CmmDecl
{
   public CmmStat inner_declaration;

   public CmmFriendDecl ()
   {
      inner_declaration = null;

         kind = friendDecl;
   }

   public override CmmFriendDecl conv_CmmFriendDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_declaration", this.inner_declaration);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_declaration != null)
            tree.add ("inner_declaration", this.inner_declaration);
   }

   public override string type_name ()
   {
         return "CmmFriendDecl";
   }
}

public class CmmEnumDecl : CmmDecl
{
   public CmmSimpleName simp_name;
   public CmmEnumSect enum_items;

   public CmmEnumDecl ()
   {
      simp_name = null;
      enum_items = null;

         kind = enumDecl;
   }

   public override CmmEnumDecl conv_CmmEnumDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("simp_name", this.simp_name);
         prop.add_pointer ("enum_items", this.enum_items);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.simp_name != null)
            tree.add ("simp_name", this.simp_name);
         if (this.enum_items != null)
            tree.add ("enum_items", this.enum_items);
   }

   public override string type_name ()
   {
         return "CmmEnumDecl";
   }
}

public class CmmEnumSect : CmmBasic
{
   public CmmEnumItem [] items;

   public CmmEnumSect ()
   {
      items = new CmmEnumItem [] { };
   }

   public override CmmEnumSect conv_CmmEnumSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmEnumItem subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmEnumSect";
   }
}

public class CmmEnumItem : CmmBasic
{
   public CmmSimpleName simp_name;
   public CmmExpr init_value;

   public CmmEnumItem ()
   {
      simp_name = null;
      init_value = null;
   }

   public override CmmEnumItem conv_CmmEnumItem ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("simp_name", this.simp_name);
         prop.add_pointer ("init_value", this.init_value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.simp_name != null)
            tree.add ("simp_name", this.simp_name);
         if (this.init_value != null)
            tree.add ("init_value", this.init_value);
   }

   public override string type_name ()
   {
         return "CmmEnumItem";
   }
}

public class CmmClassDecl : CmmDecl
{
   public CmmClassDeclStyle style;
   public CmmSimpleName simp_name;
   public CmmAttrSect attr;
   public CmmBaseSect base_list;
   public CmmStatSect members;

   public CmmClassDecl ()
   {
      style = CmmClassDeclStyle.classStyle;
      simp_name = null;
      attr = null;
      base_list = null;
      members = null;

         kind = classDecl;
   }

   public override CmmClassDecl conv_CmmClassDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("style", toCmmClassDeclStyle (this.style));
         prop.add_pointer ("simp_name", this.simp_name);
         prop.add_pointer ("attr", this.attr);
         prop.add_pointer ("base_list", this.base_list);
         prop.add_pointer ("members", this.members);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.simp_name != null)
            tree.add ("simp_name", this.simp_name);
         if (this.attr != null)
            tree.add ("attr", this.attr);
         if (this.base_list != null)
            tree.add ("base_list", this.base_list);
         if (this.members != null)
            tree.add ("members", this.members);
   }

   public override string type_name ()
   {
         return "CmmClassDecl";
   }
}

public class CmmMemberVisibility : CmmDecl
{
   public CmmMemberVisibilityAccess access;

   public CmmMemberVisibility ()
   {
      access = CmmMemberVisibilityAccess.privateAccess;

         kind = visibilityDecl;
   }

   public override CmmMemberVisibility conv_CmmMemberVisibility ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_string ("access", toCmmMemberVisibilityAccess (this.access));
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
   }

   public override string type_name ()
   {
         return "CmmMemberVisibility";
   }
}

public class CmmBaseSect : CmmBasic
{
   public CmmBaseItem [] items;

   public CmmBaseSect ()
   {
      items = new CmmBaseItem [] { };
   }

   public override CmmBaseSect conv_CmmBaseSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmBaseItem subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmBaseSect";
   }
}

public class CmmBaseItem : CmmBasic
{
   public bool a_virtual;
   public CmmBaseItemAccess access;
   public CmmName from_cls;

   public CmmBaseItem ()
   {
      a_virtual = false;
      access = CmmBaseItemAccess.privateBase;
      from_cls = null;
   }

   public override CmmBaseItem conv_CmmBaseItem ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_bool ("a_virtual", this.a_virtual);
         prop.add_string ("access", toCmmBaseItemAccess (this.access));
         prop.add_pointer ("from_cls", this.from_cls);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.from_cls != null)
            tree.add ("from_cls", this.from_cls);
   }

   public override string type_name ()
   {
         return "CmmBaseItem";
   }
}

public class CmmCtorInitializer : CmmBasic
{
   public CmmMemberInitializer [] items;

   public CmmCtorInitializer ()
   {
      items = new CmmMemberInitializer [] { };
   }

   public override CmmCtorInitializer conv_CmmCtorInitializer ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmMemberInitializer subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmCtorInitializer";
   }
}

public class CmmMemberInitializer : CmmBasic
{
   public CmmSimpleName simp_name;
   public CmmExprList params;

   public CmmMemberInitializer ()
   {
      simp_name = null;
      params = null;
   }

   public override CmmMemberInitializer conv_CmmMemberInitializer ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("simp_name", this.simp_name);
         prop.add_pointer ("params", this.params);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.simp_name != null)
            tree.add ("simp_name", this.simp_name);
         if (this.params != null)
            tree.add ("params", this.params);
   }

   public override string type_name ()
   {
         return "CmmMemberInitializer";
   }
}

public class CmmConvSpec : CmmBasic
{
   public CmmExpr type_spec;
   public CmmPtrSpecifierSect ptr_spec;

   public CmmConvSpec ()
   {
      type_spec = null;
      ptr_spec = null;
   }

   public override CmmConvSpec conv_CmmConvSpec ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type_spec", this.type_spec);
         prop.add_pointer ("ptr_spec", this.ptr_spec);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type_spec != null)
            tree.add ("type_spec", this.type_spec);
         if (this.ptr_spec != null)
            tree.add ("ptr_spec", this.ptr_spec);
   }

   public override string type_name ()
   {
         return "CmmConvSpec";
   }
}

public class CmmSpecialFuction : CmmName
{
   public CmmConvSpec conv;
   public bool spec_new;
   public bool spec_new_array;
   public bool spec_delete;
   public bool spec_delete_array;
   public bool spec_add;
   public bool spec_sub;
   public bool spec_mul;
   public bool spec_div;
   public bool spec_mod;
   public bool spec_xor;
   public bool spec_and;
   public bool spec_or;
   public bool spec_not;
   public bool spec_log_not;
   public bool spec_assign;
   public bool spec_lt;
   public bool spec_gt;
   public bool spec_add_assign;
   public bool spec_sub_assign;
   public bool spec_mul_assign;
   public bool spec_div_assign;
   public bool spec_mod_assign;
   public bool spec_xor_assign;
   public bool spec_and_assign;
   public bool spec_or_assign;
   public bool spec_shl;
   public bool spec_shr;
   public bool spec_shl_assign;
   public bool spec_shr_assign;
   public bool spec_eq;
   public bool spec_ne;
   public bool spec_le;
   public bool spec_ge;
   public bool spec_log_and;
   public bool spec_log_or;
   public bool spec_inc;
   public bool spec_dec;
   public bool spec_comma;
   public bool spec_member_deref;
   public bool spec_deref;
   public bool spec_call;
   public bool spec_index;

   public CmmSpecialFuction ()
   {
      conv = null;
      spec_new = false;
      spec_new_array = false;
      spec_delete = false;
      spec_delete_array = false;
      spec_add = false;
      spec_sub = false;
      spec_mul = false;
      spec_div = false;
      spec_mod = false;
      spec_xor = false;
      spec_and = false;
      spec_or = false;
      spec_not = false;
      spec_log_not = false;
      spec_assign = false;
      spec_lt = false;
      spec_gt = false;
      spec_add_assign = false;
      spec_sub_assign = false;
      spec_mul_assign = false;
      spec_div_assign = false;
      spec_mod_assign = false;
      spec_xor_assign = false;
      spec_and_assign = false;
      spec_or_assign = false;
      spec_shl = false;
      spec_shr = false;
      spec_shl_assign = false;
      spec_shr_assign = false;
      spec_eq = false;
      spec_ne = false;
      spec_le = false;
      spec_ge = false;
      spec_log_and = false;
      spec_log_or = false;
      spec_inc = false;
      spec_dec = false;
      spec_comma = false;
      spec_member_deref = false;
      spec_deref = false;
      spec_call = false;
      spec_index = false;

         kind = specialName;
   }

   public override CmmSpecialFuction conv_CmmSpecialFuction ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("conv", this.conv);
         prop.add_bool ("spec_new", this.spec_new);
         prop.add_bool ("spec_new_array", this.spec_new_array);
         prop.add_bool ("spec_delete", this.spec_delete);
         prop.add_bool ("spec_delete_array", this.spec_delete_array);
         prop.add_bool ("spec_add", this.spec_add);
         prop.add_bool ("spec_sub", this.spec_sub);
         prop.add_bool ("spec_mul", this.spec_mul);
         prop.add_bool ("spec_div", this.spec_div);
         prop.add_bool ("spec_mod", this.spec_mod);
         prop.add_bool ("spec_xor", this.spec_xor);
         prop.add_bool ("spec_and", this.spec_and);
         prop.add_bool ("spec_or", this.spec_or);
         prop.add_bool ("spec_not", this.spec_not);
         prop.add_bool ("spec_log_not", this.spec_log_not);
         prop.add_bool ("spec_assign", this.spec_assign);
         prop.add_bool ("spec_lt", this.spec_lt);
         prop.add_bool ("spec_gt", this.spec_gt);
         prop.add_bool ("spec_add_assign", this.spec_add_assign);
         prop.add_bool ("spec_sub_assign", this.spec_sub_assign);
         prop.add_bool ("spec_mul_assign", this.spec_mul_assign);
         prop.add_bool ("spec_div_assign", this.spec_div_assign);
         prop.add_bool ("spec_mod_assign", this.spec_mod_assign);
         prop.add_bool ("spec_xor_assign", this.spec_xor_assign);
         prop.add_bool ("spec_and_assign", this.spec_and_assign);
         prop.add_bool ("spec_or_assign", this.spec_or_assign);
         prop.add_bool ("spec_shl", this.spec_shl);
         prop.add_bool ("spec_shr", this.spec_shr);
         prop.add_bool ("spec_shl_assign", this.spec_shl_assign);
         prop.add_bool ("spec_shr_assign", this.spec_shr_assign);
         prop.add_bool ("spec_eq", this.spec_eq);
         prop.add_bool ("spec_ne", this.spec_ne);
         prop.add_bool ("spec_le", this.spec_le);
         prop.add_bool ("spec_ge", this.spec_ge);
         prop.add_bool ("spec_log_and", this.spec_log_and);
         prop.add_bool ("spec_log_or", this.spec_log_or);
         prop.add_bool ("spec_inc", this.spec_inc);
         prop.add_bool ("spec_dec", this.spec_dec);
         prop.add_bool ("spec_comma", this.spec_comma);
         prop.add_bool ("spec_member_deref", this.spec_member_deref);
         prop.add_bool ("spec_deref", this.spec_deref);
         prop.add_bool ("spec_call", this.spec_call);
         prop.add_bool ("spec_index", this.spec_index);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.conv != null)
            tree.add ("conv", this.conv);
   }

   public override string type_name ()
   {
         return "CmmSpecialFuction";
   }
}

public class CmmTemplateDecl : CmmDecl
{
   public CmmTemplateParamSect params;
   public CmmStat inner_declaration;

   public CmmTemplateDecl ()
   {
      params = null;
      inner_declaration = null;

         kind = templateDecl;
   }

   public override CmmTemplateDecl conv_CmmTemplateDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("params", this.params);
         prop.add_pointer ("inner_declaration", this.inner_declaration);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.params != null)
            tree.add ("params", this.params);
         if (this.inner_declaration != null)
            tree.add ("inner_declaration", this.inner_declaration);
   }

   public override string type_name ()
   {
         return "CmmTemplateDecl";
   }
}

public class CmmStencilDecl : CmmDecl
{
   public CmmSimpleName simp_name;
   public CmmTemplateParamSect params;
   public CmmStatSect members;

   public CmmStencilDecl ()
   {
      simp_name = null;
      params = null;
      members = null;

         kind = stencilDecl;
   }

   public override CmmStencilDecl conv_CmmStencilDecl ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("simp_name", this.simp_name);
         prop.add_pointer ("params", this.params);
         prop.add_pointer ("members", this.members);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.simp_name != null)
            tree.add ("simp_name", this.simp_name);
         if (this.params != null)
            tree.add ("params", this.params);
         if (this.members != null)
            tree.add ("members", this.members);
   }

   public override string type_name ()
   {
         return "CmmStencilDecl";
   }
}

public class CmmTemplateParamSect : CmmBasic
{
   public CmmTemplateParam [] items;

   public CmmTemplateParamSect ()
   {
      items = new CmmTemplateParam [] { };
   }

   public override CmmTemplateParamSect conv_CmmTemplateParamSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmTemplateParam subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmTemplateParamSect";
   }
}

public class CmmTemplateTypeParam : CmmTemplateParam
{
   public CmmTemplateParamSect params;
   public bool a_class;
   public bool a_typename;
   public CmmSimpleName simp_name;

   public CmmTemplateTypeParam ()
   {
      params = null;
      a_class = false;
      a_typename = false;
      simp_name = null;

         kind = templateTypeParam;
   }

   public override CmmTemplateTypeParam conv_CmmTemplateTypeParam ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("params", this.params);
         prop.add_bool ("a_class", this.a_class);
         prop.add_bool ("a_typename", this.a_typename);
         prop.add_pointer ("simp_name", this.simp_name);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.params != null)
            tree.add ("params", this.params);
         if (this.simp_name != null)
            tree.add ("simp_name", this.simp_name);
   }

   public override string type_name ()
   {
         return "CmmTemplateTypeParam";
   }
}

public class CmmTemplateNormalParam : CmmTemplateParam
{
   public CmmExpr type_spec;
   public CmmDeclarator declarator;
   public CmmExpr init;

   public CmmTemplateNormalParam ()
   {
      type_spec = null;
      declarator = null;
      init = null;

         kind = templateCommonParam;
   }

   public override CmmTemplateNormalParam conv_CmmTemplateNormalParam ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type_spec", this.type_spec);
         prop.add_pointer ("declarator", this.declarator);
         prop.add_pointer ("init", this.init);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type_spec != null)
            tree.add ("type_spec", this.type_spec);
         if (this.declarator != null)
            tree.add ("declarator", this.declarator);
         if (this.init != null)
            tree.add ("init", this.init);
   }

   public override string type_name ()
   {
         return "CmmTemplateNormalParam";
   }
}

public class CmmTemplateArgSect : CmmBasic
{
   public CmmTemplateArg [] items;

   public CmmTemplateArgSect ()
   {
      items = new CmmTemplateArg [] { };
   }

   public override CmmTemplateArgSect conv_CmmTemplateArgSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmTemplateArg subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmTemplateArgSect";
   }
}

public class CmmTemplateArg : CmmBasic
{
   public CmmStat value;

   public CmmTemplateArg ()
   {
      value = null;
   }

   public override CmmTemplateArg conv_CmmTemplateArg ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("value", this.value);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.value != null)
            tree.add ("value", this.value);
   }

   public override string type_name ()
   {
         return "CmmTemplateArg";
   }
}

public class CmmTryStat : CmmStat
{
   public CmmCompoundStat body;
   public CmmHandlerSect handlers;

   public CmmTryStat ()
   {
      body = null;
      handlers = null;

         kind = tryStat;
   }

   public override CmmTryStat conv_CmmTryStat ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("body", this.body);
         prop.add_pointer ("handlers", this.handlers);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.body != null)
            tree.add ("body", this.body);
         if (this.handlers != null)
            tree.add ("handlers", this.handlers);
   }

   public override string type_name ()
   {
         return "CmmTryStat";
   }
}

public class CmmHandlerSect : CmmBasic
{
   public CmmHandlerItem [] items;

   public CmmHandlerSect ()
   {
      items = new CmmHandlerItem [] { };
   }

   public override CmmHandlerSect conv_CmmHandlerSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmHandlerItem subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmHandlerSect";
   }
}

public class CmmHandlerItem : CmmBasic
{
   public CmmExpr type_spec;
   public CmmDeclarator declarator;
   public bool dots;
   public CmmCompoundStat body;

   public CmmHandlerItem ()
   {
      type_spec = null;
      declarator = null;
      dots = false;
      body = null;
   }

   public override CmmHandlerItem conv_CmmHandlerItem ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type_spec", this.type_spec);
         prop.add_pointer ("declarator", this.declarator);
         prop.add_bool ("dots", this.dots);
         prop.add_pointer ("body", this.body);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type_spec != null)
            tree.add ("type_spec", this.type_spec);
         if (this.declarator != null)
            tree.add ("declarator", this.declarator);
         if (this.body != null)
            tree.add ("body", this.body);
   }

   public override string type_name ()
   {
         return "CmmHandlerItem";
   }
}

public class CmmThrowExpr : CmmUnaryExpr
{
   public CmmExpr inner_expr;

   public CmmThrowExpr ()
   {
      inner_expr = null;

         kind = throwExpr;
   }

   public override CmmThrowExpr conv_CmmThrowExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("inner_expr", this.inner_expr);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.inner_expr != null)
            tree.add ("inner_expr", this.inner_expr);
   }

   public override string type_name ()
   {
         return "CmmThrowExpr";
   }
}

public class CmmExceptionSect : CmmBasic
{
   public CmmExceptionItem [] items;

   public CmmExceptionSect ()
   {
      items = new CmmExceptionItem [] { };
   }

   public override CmmExceptionSect conv_CmmExceptionSect ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         foreach (weak CmmExceptionItem subitem in this.items)
            tree.add ("item", subitem);
   }

   public override string type_name ()
   {
         return "CmmExceptionSect";
   }
}

public class CmmExceptionItem : CmmBasic
{
   public CmmTypeId type;

   public CmmExceptionItem ()
   {
      type = null;
   }

   public override CmmExceptionItem conv_CmmExceptionItem ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("type", this.type);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.type != null)
            tree.add ("type", this.type);
   }

   public override string type_name ()
   {
         return "CmmExceptionItem";
   }
}

public class CmmCastExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmCastExpr ()
   {
      left = null;
      right = null;

         kind = castExpr;
   }

   public override CmmCastExpr conv_CmmCastExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmCastExpr";
   }
}

public class CmmPtrMemExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmPtrMemExpr ()
   {
      left = null;
      right = null;
   }

   public override CmmPtrMemExpr conv_CmmPtrMemExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmPtrMemExpr";
   }
}

public class CmmMulExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public string custom_mul;
   public CmmExpr right;

   public CmmMulExpr ()
   {
      left = null;
      custom_mul = "";
      right = null;
   }

   public override CmmMulExpr conv_CmmMulExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_string ("custom_mul", this.custom_mul);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmMulExpr";
   }
}

public class CmmAddExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public string custom_add;
   public CmmExpr right;

   public CmmAddExpr ()
   {
      left = null;
      custom_add = "";
      right = null;
   }

   public override CmmAddExpr conv_CmmAddExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_string ("custom_add", this.custom_add);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmAddExpr";
   }
}

public class CmmShiftExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmShiftExpr ()
   {
      left = null;
      right = null;
   }

   public override CmmShiftExpr conv_CmmShiftExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmShiftExpr";
   }
}

public class CmmRelExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmRelExpr ()
   {
      left = null;
      right = null;
   }

   public override CmmRelExpr conv_CmmRelExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmRelExpr";
   }
}

public class CmmEqExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmEqExpr ()
   {
      left = null;
      right = null;
   }

   public override CmmEqExpr conv_CmmEqExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmEqExpr";
   }
}

public class CmmAndExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmAndExpr ()
   {
      left = null;
      right = null;

         kind = bitAndExpr;
   }

   public override CmmAndExpr conv_CmmAndExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmAndExpr";
   }
}

public class CmmXorExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmXorExpr ()
   {
      left = null;
      right = null;

         kind = bitXorExpr;
   }

   public override CmmXorExpr conv_CmmXorExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmXorExpr";
   }
}

public class CmmOrExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmOrExpr ()
   {
      left = null;
      right = null;
   }

   public override CmmOrExpr conv_CmmOrExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmOrExpr";
   }
}

public class CmmAndAndExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmAndAndExpr ()
   {
      left = null;
      right = null;

         kind = logAndExpr;
   }

   public override CmmAndAndExpr conv_CmmAndAndExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmAndAndExpr";
   }
}

public class CmmOrOrExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmOrOrExpr ()
   {
      left = null;
      right = null;

         kind = logOrExpr;
   }

   public override CmmOrOrExpr conv_CmmOrOrExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmOrOrExpr";
   }
}

public class CmmAssignExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr middle;
   public CmmExpr right;

   public CmmAssignExpr ()
   {
      left = null;
      middle = null;
      right = null;
   }

   public override CmmAssignExpr conv_CmmAssignExpr ()
   {

         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("middle", this.middle);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.middle != null)
            tree.add ("middle", this.middle);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmAssignExpr";
   }
}

public class CmmCommaExpr : CmmBinaryExpr
{
   public CmmExpr left;
   public CmmExpr right;

   public CmmCommaExpr ()
   {
      left = null;
      right = null;

         kind = commaExpr;
   }

   public override CmmCommaExpr conv_CmmCommaExpr ()
   {
         return this;
   }

   public override void properties (PropertyIfc prop)
   {
         base.properties (prop);
         prop.add_pointer ("left", this.left);
         prop.add_pointer ("right", this.right);
   }

   public override void subitems (TreeIfc tree)
   {
         base.subitems (tree);
         if (this.left != null)
            tree.add ("left", this.left);
         if (this.right != null)
            tree.add ("right", this.right);
   }

   public override string type_name ()
   {
         return "CmmCommaExpr";
   }
}
