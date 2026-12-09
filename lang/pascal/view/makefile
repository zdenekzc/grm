# lang/pascal/view: Pascal parser a produkt z lang/pas.g (grm --pascal), Free Pascal / Lazarus
#
#   make          vygeneruje pas_parser.pas, pas_product.pas a prelozi pastest (fpc)
#   make test     pastest na ../p2c/examples/*.pas (parse), vypis produktu, semantika tests/sem.pas, compat.pas, oper.pas, calls.pas, stat.pas, decl.pas, std.pas
#   make test-conv zdroje stareho prevodniku /abc/sim-conv (parse, produkt, semantika)
#   make view     IDE PasView (lazbuild PasView.lpi; spusteni: $(OUT)/PasView [soubor.pas])
#   make clean    smaze vygenerovane soubory a binarky
#
# Potrebuje: python3, fpc (Free Pascal), pro view Lazarus (lazbuild, LCL, SynEdit).

OUT = ../../_build/pascal-view
FPC = fpc -Mobjfpc -Sh -FU$(OUT) -o

build: $(OUT)/pastest

pas_parser.pas pas_product.pas: ../../pas.g translate.sh ../../../grm/cparser.py ../../../grm/cproduct.py ../../../code/code_output.py
	sh translate.sh

$(OUT)/pastest: pastest.pas lexerunit.pas passem.pas pas_parser.pas pas_product.pas
	@mkdir -p $(OUT)
	$(FPC)$@ pastest.pas > $(OUT)/fpc.log 2>&1 || { grep -E "Error|Fatal" $(OUT)/fpc.log; exit 1; }

test: $(OUT)/pastest
	$(OUT)/pastest ../p2c/examples/*.pas
	$(OUT)/pastest -p ../p2c/examples/testio.pas > $(OUT)/testio.out && echo "  OK    product ($(OUT)/testio.out)"
	@for t in sem compat oper calls stat decl std ; do \
	   $(OUT)/pastest -s tests/$$t.pas > $(OUT)/$$t.out; \
	   cmp -s $(OUT)/$$t.out tests/$$t.txt && echo "  OK    semantics (tests/$$t.txt)" || { echo "  FAIL  semantics (diff $(OUT)/$$t.out tests/$$t.txt)"; exit 1; }; done

# zdroje stareho prevodniku (pokud jsou): parse, produkt a znovu parse, semantika
CONV = /abc/sim-conv
test-conv: $(OUT)/pastest
	@for f in $(CONV)/pro/*.pas $(CONV)/list/*.pas $(CONV)/cpp/*.pas ; do \
	   $(OUT)/pastest -p $$f > $(OUT)/rt.pas && $(OUT)/pastest $(OUT)/rt.pas > /dev/null || echo "  FAIL  $$f"; done
	$(OUT)/pastest -s $(CONV)/pro/*.pas | grep "^SEM"

view: pas_parser.pas pas_product.pas
	@mkdir -p $(OUT)
	lazbuild -q PasView.lpi

clean:
	rm -rf $(OUT) .build
	rm -f pastest PasView pas_parser.pas pas_product.pas

.PHONY: build test test-conv view clean
