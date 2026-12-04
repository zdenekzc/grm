# ev3 — Pascal pro Lego EV3 (parser, sémantika, bytecode, p2c)
#
#   make        vygeneruje ev3pas_parser.py + ev3pas_product.py
#   make run    přeloží examples/example.pas (instrukce + .rbf + p2c.cpp)
#   make view   spustí PyQt IDE view/view-ev3.py (EV3 menu, F5 = compile)
#   make clean  smaže vygenerované soubory a výstupy

OUT = ../../_build/pascal-ev3

ev3pas_parser.py: gen_parser.py ev3pas.g
	python3 gen_parser.py

run: ev3pas_parser.py
	@mkdir -p $(OUT)
	cd $(OUT) && python3 $(CURDIR)/run_ev3.py $(CURDIR)/examples/example.pas

view: ev3pas_parser.py
	python3 view/view-ev3.py

clean:
	rm -rf $(OUT) _output
	rm -f ev3pas_parser.py ev3pas_product.py \
	      example_instr.txt example.rbf example_p2c.cpp

.PHONY: run view clean
