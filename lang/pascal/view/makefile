# lang/pascal/view: Pascal parser a produkt z lang/pas.g (grm --pascal), Free Pascal / Lazarus
#
#   make          vygeneruje pas_parser.pas, pas_product.pas a prelozi pastest (fpc)
#   make test     pastest na ../p2c/examples/*.pas (parse), vypis produktu, semantika tests/sem.pas
#   make test-conv zdroje stareho prevodniku /abc/gibbon/other/conv (parse, produkt, semantika)
#   make view     IDE PasView (lazbuild PasView.lpi; spusteni: ./PasView [soubor.pas])
#   make clean    smaze vygenerovane soubory a binarky
#
# Potrebuje: python3, fpc (Free Pascal), pro view Lazarus (lazbuild, LCL, SynEdit).

FPC = fpc -Mobjfpc -Sh -FU.build -o

build: pastest

pas_parser.pas pas_product.pas: ../../pas.g translate.sh ../../../grm/cparser.py ../../../grm/cproduct.py ../../../code/code_output.py
	sh translate.sh

pastest: pastest.pas lexerunit.pas passem.pas pas_parser.pas pas_product.pas
	@mkdir -p .build
	$(FPC)pastest pastest.pas > .build/fpc.log 2>&1 || { grep -E "Error|Fatal" .build/fpc.log; exit 1; }

test: pastest
	./pastest ../p2c/examples/*.pas
	./pastest -p ../p2c/examples/testio.pas > .build/testio.out && echo "  OK    product (.build/testio.out)"
	./pastest -s tests/sem.pas > .build/sem.out; cmp -s .build/sem.out tests/sem.txt && echo "  OK    semantics (tests/sem.txt)" || { echo "  FAIL  semantics (diff .build/sem.out tests/sem.txt)"; exit 1; }

# zdroje stareho prevodniku (pokud jsou): parse, produkt a znovu parse, semantika
CONV = /abc/gibbon/other/conv
test-conv: pastest
	@for f in $(CONV)/pro/*.pas $(CONV)/list/*.pas $(CONV)/cpp/*.pas; do \
	   ./pastest -p $$f > .build/rt.pas && ./pastest .build/rt.pas > /dev/null || echo "  FAIL  $$f"; done
	./pastest -s $(CONV)/pro/*.pas | grep "^SEM"

view: pas_parser.pas pas_product.pas
	lazbuild -q PasView.lpi

clean:
	rm -rf .build pastest PasView pas_parser.pas pas_product.pas

.PHONY: build test test-conv view clean
