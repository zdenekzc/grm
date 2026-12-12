# gtk-view: male IDE pro generovany C++ parser (cmm.g), obdoba fltk-view
#
#   make          vygeneruje cmm_parser/cmm_product (translate-cmm.sh)
#                 a prelozi binarku do lang/_build/cpp-gtk-view
#   make run      spusti GUI
#   make clean    smaze binarku, vygenerovane soubory a objekty
#
# Puvodni ukazka byla GTK 1/2/3/4; tato vetev je GTK3 (gtk+-3.0).
# Potrebuje: gtk3-devel, gobject-introspection-devel, g++.
#
# Runtime (TextInput/EnvInput/TextOutput) se nelinkuje odtud, bere se
# z lang/cpp/utils; parser_lexer.h tam definuje TreeIfc/PropertyIfc
# a ParserLexer (fronta tokenu pro mark/rewind).

CXXFLAGS = -std=c++20 -g -w -DNEW_TOOLS -I. -I../utils \
           $(shell pkg-config gtk+-3.0 --cflags) \
           $(shell pkg-config gobject-introspection-1.0 --cflags)
LDLIBS = $(shell pkg-config gtk+-3.0 --libs) \
         $(shell pkg-config gobject-introspection-1.0 --libs)

OUT = ../../_build/cpp-gtk-view
BIN = $(OUT)/gtk-view.bin

GENERATED = cmm_parser.h cmm_parser.cpp cmm_product.h cmm_product.cpp
STAMP = $(OUT)/grammar.stamp

SOURCES = win.cc edit.cc palette.cc prop.cc tree.cc toolbox.cc \
          $(GENERATED) \
          ../utils/textio.cc ../utils/envio.cc ../utils/str.cc \
          ../utils/conv.cc ../utils/inf.cc

$(BIN): $(SOURCES)
	@mkdir -p $(OUT)
	$(CXX) $(CXXFLAGS) $(SOURCES) $(LDLIBS) -o $@

$(GENERATED): $(STAMP)

$(STAMP): ../../../cmm-example/cmm.g translate-cmm.sh
	sh translate-cmm.sh
	@mkdir -p $(OUT)
	touch $@

parser: $(GENERATED)

run: $(BIN)
	$(BIN)

clean:
	rm -f $(BIN) $(STAMP) $(GENERATED) *.o
	rm -rf .deps

.PHONY: parser run clean
