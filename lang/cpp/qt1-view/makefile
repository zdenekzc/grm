# qt1-view: male IDE pro generovany C++ parser (cmm.g) v Qt 1.44
#
#   make          vygeneruje cmm_parser/cmm_product (translate-cmm.sh),
#                 prelozi view + runtime a binarku do lang/_build/cpp-qt1-view
#   make run      spusti GUI
#   make clean    smaze binarku, vygenerovane soubory, view.moc a objekty
#
# Qt 1.44 neni v systemu - ocekava se strom z /big/build-qt
# (make QDIR=... ho prepne). Runtime (TextInput/EnvInput/TextOutput) se
# bere z lang/cpp/utils; parser_lexer.h tam definuje TreeIfc/PropertyIfc
# a ParserLexer (fronta tokenu pro mark/rewind).

QDIR ?= /big/build-qt/_library/qt-1.44

QT_CFLAGS = -I $(QDIR)/include
QT_LIBS = -L $(QDIR)/lib -Wl,--rpath -Wl,$(QDIR)/lib -lqt
MOC = $(QDIR)/bin/moc

CXXFLAGS = -g -w -I. -I../utils $(QT_CFLAGS)

OUT = ../../_build/cpp-qt1-view
BIN = $(OUT)/qt1-view.bin

GENERATED = cmm_parser.h cmm_parser.cpp cmm_product.h cmm_product.cpp
STAMP = $(OUT)/grammar.stamp

SOURCES = view.cc edit.cc \
          $(GENERATED) \
          ../utils/textio.cc ../utils/envio.cc ../utils/str.cc \
          ../utils/conv.cc ../utils/inf.cc

all: $(BIN)

$(BIN): $(SOURCES) view.moc
	@mkdir -p $(OUT)
	$(CXX) $(CXXFLAGS) $(SOURCES) -o $@ $(QT_LIBS)

view.moc: view.h edit.h tree.h
	$(MOC) view.h -o view.moc

view.o: view.moc

$(GENERATED): $(STAMP)

$(STAMP): ../../../cmm-example/cmm.g translate-cmm.sh
	sh translate-cmm.sh
	@mkdir -p $(OUT)
	touch $@

parser: $(GENERATED)

run: $(BIN)
	$(BIN)

clean:
	rm -f $(BIN) $(STAMP) $(GENERATED) view.moc *.o
	rm -rf .deps

.PHONY: all parser run clean
