# sharp-view: small WinForms IDE for the generated C# parser (cmm.g).
#
#   make          generate cmm_parser.cs/cmm_product.cs and compile
#   make run      run the GUI with Mono
#   make clean    remove the executable and generated C# sources
#
#   sh run-example.sh [--parse] [example.cc]
#
# Requires: mcs, mono, python3.

build: sharp-view.exe

sharp-view.exe: MainWindow.cs Program.cs cmm_parser.cs cmm_product.cs ../textio.cs
	mcs -target:winexe -out:$@ -r:System.Windows.Forms -r:System.Drawing \
	    MainWindow.cs Program.cs cmm_parser.cs cmm_product.cs ../textio.cs

cmm_parser.cs cmm_product.cs: ../../../cmm/cmm.g translate-cmm.sh
	sh translate-cmm.sh

run: sharp-view.exe
	mono ./sharp-view.exe

clean:
	rm -f sharp-view.exe sharp-view.exe.mdb sharp-view.exe.config \
	      cmm_parser.cs cmm_product.cs
	rm -rf bin obj

.PHONY: build run clean
