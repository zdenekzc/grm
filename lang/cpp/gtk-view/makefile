# gtk-view: male IDE pro generovany C++ parser (cmm.g), obdoba fltk-view
#
#   make             vygeneruje cmm_parser/cmm_product (translate-cmm.sh)
#                    a prelozi binarku do lang/_build/cpp-gtk-view
#   make GTK=1       varianta pro GTK1 (gtk+ 1.2, bez GtkSourceView)
#   make GTK=2       varianta pro GTK2 (gtk+-2.0, GtkSourceView 2)
#   make GTK=4       varianta pro GTK4 (gtk4, bez GtkSourceView - chybi verze 5)
#   make run         spusti GUI (aktualni GTK=)
#   make clean       smaze binarky vsech variant, vygenerovane soubory a objekty
#
# Kazda varianta ma vlastni binarku gtk-view-gtk<N>.bin, takze se pri
# prepinani GTK= nemusi prekladat znovu.
#
# Potrebuje: gtk3-devel (nebo gtk2-devel/gtk+-devel/gtk4-devel),
#            gobject-introspection-devel, g++ a volitelne
#            gtksourceview3-devel (2 pro GTK2).
#
# Runtime (TextInput/EnvInput/TextOutput) se nelinkuje odtud, bere se
# z lang/cpp/utils; parser_lexer.h tam definuje TreeIfc/PropertyIfc
# a ParserLexer (fronta tokenu pro mark/rewind).

GTK ?= 3

ifeq ($(GTK),1)
   GTK_PKG = gtk+
   SV_PKG =            # GtkSourceView pro GTK1 neexistuje
else ifeq ($(GTK),2)
   GTK_PKG = gtk+-2.0
   SV_PKG = gtksourceview-2.0
else ifeq ($(GTK),4)
   GTK_PKG = gtk4
   SV_PKG =            # GtkSourceView 5 neni; 4 je pro GTK3
else
   GTK_PKG = gtk+-3.0
   SV_PKG = gtksourceview-3.0
endif

CXXFLAGS = -std=c++20 -g -w -DNEW_TOOLS -I. -I../utils \
           $(shell pkg-config $(GTK_PKG) --cflags) \
           $(shell pkg-config gobject-introspection-1.0 --cflags)
LDLIBS = $(shell pkg-config $(GTK_PKG) --libs) \
         $(shell pkg-config gobject-introspection-1.0 --libs)

# GtkSourceView v editoru (zvyrazneni syntaxe "c"); make SOURCE_VIEW=0 vypne
ifeq ($(strip $(SV_PKG)),)
   SOURCE_VIEW ?= 0
else
   SOURCE_VIEW ?= $(shell pkg-config --exists $(SV_PKG) && echo 1 || echo 0)
endif
ifeq ($(SOURCE_VIEW),1)
   CXXFLAGS += -DSOURCE_VIEW $(shell pkg-config $(SV_PKG) --cflags)
   LDLIBS += $(shell pkg-config $(SV_PKG) --libs)
endif

OUT = ../../_build/cpp-gtk-view
BIN = $(OUT)/gtk-view-gtk$(GTK).bin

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
	rm -f $(OUT)/gtk-view-gtk*.bin $(STAMP) $(GENERATED) *.o
	rm -rf .deps

.PHONY: parser run clean
