# qt3-view: male IDE pro generovany C++ parser (cmm.g) v Qt 3.3
#
#   make          vygeneruje cmm_parser/cmm_product (translate-cmm.sh),
#                 prelozi view + runtime a binarku do lang/_build/cpp-qt3-view
#   make run      spusti GUI
#   make clean    smaze binarku, vygenerovane soubory, view.moc a objekty
#
# Qt3 je v systemu (qt3-devel, pkg-config qt-mt). Runtime
# (TextInput/EnvInput/TextOutput) se bere z lang/cpp/utils; parser_lexer.h
# tam definuje TreeIfc/PropertyIfc a ParserLexer (fronta tokenu pro
# mark/rewind).

QT_MODULES ?= qt-mt
QT_CFLAGS = $(shell pkg-config $(QT_MODULES) --cflags)
QT_LIBS = $(shell pkg-config $(QT_MODULES) --libs)
MOC = moc

CXXFLAGS = -g -w -I. -I../utils $(QT_CFLAGS)

OUT = ../../_build/cpp-qt3-view
BIN = $(OUT)/qt3-view.bin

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

# Qt3 moc nezna -I; hlavicky se neprochazi, trida se parsuje primo
view.moc: view.h edit.h
	$(MOC) view.h -o view.moc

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
