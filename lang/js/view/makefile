# js-view: EasyUI IDE v prohlížeči nad generovaným JS parserem (cmm.g)
#
#   make        vygeneruje parser + produkt a zkopíruje demo zdroj
#   make run    spustí jsview.py a vypíše URL (otevřít v prohlížeči)
#   make clean  smaže vygenerované soubory
#
# Potřebuje: python3 (server + Parser output), prohlížeč s přístupem na
# CDN (EasyUI + ACE); parser samotný běží čistě v prohlížeči.

build: cmm_parser.js cmm_product.js lexer.js demo.cc

cmm_parser.js cmm_product.js lexer.js: translate-cmm.sh \
        ../../../cmm-example/cmm.g ../textio.js
	sh translate-cmm.sh

demo.cc: ../../../tests/parsers/cmm_demo.cc
	cp ../../../tests/parsers/cmm_demo.cc demo.cc

run: build
	python3 jsview.py -p 1234

clean:
	rm -f cmm_parser.js cmm_product.js lexer.js demo.cc

.PHONY: build run clean
