# java-view: small Swing IDE for the generated Java parser (cmm.g).
#
#   make          generate the parser/product and compile the GUI
#   make run      run the GUI
#   make clean    remove classes and generated Java sources
#
#   sh run-example.sh [--parse] [example.cc]
#
# Requires: javac, java, python3.

OUT = .build
SOURCES = src/jview/MainWindow.java src/jview/cmm_parser.java \
          src/jview/cmm_product.java src/jview/textio.java

build: $(OUT)/jview/MainWindow.class

$(OUT)/jview/MainWindow.class: $(SOURCES)
	@mkdir -p $(OUT)
	javac -encoding UTF-8 -d $(OUT) $(SOURCES)

src/jview/cmm_parser.java src/jview/cmm_product.java src/jview/textio.java: \
		../../../cmm/cmm.g ../textio.java translate-cmm.sh
	sh translate-cmm.sh

run: build
	java -cp $(OUT) jview.MainWindow

clean:
	rm -rf $(OUT) src/jview/cmm_parser.java src/jview/cmm_product.java \
	       src/jview/textio.java

.PHONY: build run clean
