#!/bin/sh
# translate-cmm.sh - vygeneruje C++ parser a produkt z cmm.g (spousteno
# z lang/cpp/fltk-view) a okopiruje runtime lang/cpp/utils do adresare
# (stejna sestava jako test balicek tests/test_parser_in.py --lang cpp).
# Volby generatoru odpovidaji generate_cpp () v test frameworku.

cd "$(dirname "$0")" || exit 1
ROOT=$(cd ../../.. && pwd) || exit 1

python3 - "$ROOT" <<'EOF' || exit 1
import sys, os

root = sys.argv [1]
sys.path.insert (0, os.path.join (root, "grm"))
sys.path.insert (1, os.path.join (root, "code"))

from grammar import Grammar
from cparser import CParser
from cproduct import CProduct

g = Grammar ()
g.openFile (os.path.join (root, "cmm-example", "cmm.g"))
g.parseRules ()
g.close ()

p = CParser ()
p.cpp = True
p.set_consts ()
p.lexer_header = "parser_lexer.h"
p.lexer_name = "ParserLexer"
p.class_name = "Parser"
p.mark_type = "InputItem *"
p.parser_header = "cmm_parser.h"
p.open ("cmm_parser.h")
p.parserHeader (g, "cmm_parser.h")
p.close ()
p.open ("cmm_parser.cpp")
p.parserCode (g)
p.close ()

q = CProduct ()
q.cpp = True
q.set_consts ()
q.class_name = "Product"
q.super_name = "TextOutput"
q.parser_header = "cmm_parser.h"
q.product_header = "cmm_product.h"
q.open ("cmm_product.h")
q.productHeader (g, "cmm_product.h")
q.close ()
q.open ("cmm_product.cpp")
q.productCode (g)
q.close ()
print ("generated cmm_parser.{h,cpp}, cmm_product.{h,cpp}")
EOF

# runtime z lang/cpp/utils (parser_lexer.h ma TreeIfc/PropertyIfc)
UTILS="$ROOT/lang/cpp/utils"
for f in collection.h containers.h conv.cc conv.h dictionary.h envio.cc \
         envio.h inf.cc inf.h ioexception.h msglevel.h parser_lexer.h \
         sequence.h std.h str.cc str.h textio.cc textio.h ; do
   cp "$UTILS/$f" . || exit 1
done
echo "runtime copied from lang/cpp/utils"
