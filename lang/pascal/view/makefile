# lang/pascal/view: Pascal parser a produkt z lang/pas.g (grm --pascal), Free Pascal / Lazarus
#
#   make          vygeneruje pas_parser.pas, pas_product.pas a prelozi pastest (fpc)
#   make test     pastest na ../p2c/examples/*.pas (parse) a vypis produktu
#   make clean    smaze vygenerovane soubory a binarky
#
# Potrebuje: python3, fpc (Free Pascal).

FPC = fpc -Mobjfpc -Sh -FU.build -o

build: pastest

pas_parser.pas pas_product.pas: ../../pas.g translate.sh ../../../grm/cparser.py ../../../grm/cproduct.py ../../../code/code_output.py
	sh translate.sh

pastest: pastest.pas lexerunit.pas pas_parser.pas pas_product.pas
	@mkdir -p .build
	$(FPC)pastest pastest.pas > .build/fpc.log 2>&1 || { grep -E "Error|Fatal" .build/fpc.log; exit 1; }

test: pastest
	./pastest ../p2c/examples/*.pas
	./pastest -p ../p2c/examples/testio.pas > .build/testio.out && echo "  OK    product (.build/testio.out)"

clean:
	rm -rf .build pastest pas_parser.pas pas_product.pas

.PHONY: build test clean
