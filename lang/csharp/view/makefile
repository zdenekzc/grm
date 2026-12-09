# sharp-view: small WinForms IDE for the generated C# parser (cmm.g).
# Parser/product sources stay next to the GUI; build outputs use lang/_build.
#
#   make          generate cmm_parser.cs/cmm_product.cs and compile
#   make run      run the GUI with Mono
#   make clean    remove the executable and generated C# sources
#
#   sh run-example.sh [--parse] [example.cc]
#
# Requires: mcs, mono, python3.

OUT = ../../_build/csharp-view
BIN = $(OUT)/sharp-view.exe

build: $(BIN)

$(BIN): MainWindow.cs Program.cs cmm_parser.cs cmm_product.cs ../textio.cs
	@mkdir -p $(OUT)
	mcs -target:winexe -out:$@ -r:System.Windows.Forms -r:System.Drawing \
	    MainWindow.cs Program.cs cmm_parser.cs cmm_product.cs ../textio.cs

cmm_parser.cs cmm_product.cs: ../../../cmm-example/cmm.g translate-cmm.sh
	sh translate-cmm.sh

run: $(BIN)
	mono $(BIN)

clean:
	rm -rf $(OUT) bin obj
	rm -f sharp-view.exe sharp-view.exe.mdb sharp-view.exe.config \
	      cmm_parser.cs cmm_product.cs

.PHONY: build run clean
