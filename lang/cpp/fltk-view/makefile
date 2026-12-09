# fltk-view: malé IDE pro generovaný C++ parser (cmm.g), obdoba vala-view
#
#   make          vygeneruje cmm_parser/cmm_product (translate-cmm.sh),
#                 okopíruje runtime lang/cpp/utils a přeloží binárku
#   make run      spustí GUI
#   make clean    smaže binárku, vygenerované a okopírované soubory
#
#   sh run-example.sh [--parse] [priklad.cc ...]
#
# Potřebuje: fltk-devel (fltk-config), g++.

FLTK_CFLAGS = $(shell fltk-config --cflags)
FLTK_LDFLAGS = $(shell fltk-config --use-images --ldflags)

CXXFLAGS = -std=c++20 -w $(FLTK_CFLAGS)
LDLIBS = $(FLTK_LDFLAGS)
OUT = ../../_build/cpp-fltk-view
BIN = $(OUT)/fltk-view.bin

GENERATED = cmm_parser.h cmm_parser.cpp cmm_product.h cmm_product.cpp
RUNTIME = collection.h containers.h conv.cc conv.h dictionary.h envio.cc \
          envio.h inf.cc inf.h ioexception.h msglevel.h parser_lexer.h \
          sequence.h std.h str.cc str.h textio.cc textio.h

$(BIN): fltk-view.cc cmm_parser.cpp cmm_product.cpp $(RUNTIME)
	@mkdir -p $(OUT)
	$(CXX) $(CXXFLAGS) -I. fltk-view.cc cmm_parser.cpp cmm_product.cpp \
	      textio.cc envio.cc str.cc conv.cc inf.cc $(LDLIBS) -o $@

cmm_parser.h cmm_parser.cpp: ../../../cmm-example/cmm.g translate-cmm.sh
	sh translate-cmm.sh

run: $(BIN)
	$(BIN)

clean:
	rm -f fltk-view.bin $(GENERATED) $(RUNTIME)
	rm -rf $(OUT)

.PHONY: run clean
