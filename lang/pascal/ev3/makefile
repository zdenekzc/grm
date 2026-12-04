# ev3 — Pascal pro Lego EV3 (parser, sémantika, bytecode, p2c)
#
#   make        vygeneruje ev3pas_parser.py + ev3pas_product.py
#   make run    přeloží examples/example.pas (instrukce + .rbf + p2c.cpp)
#   make view   spustí PyQt IDE view/view-ev3.py (EV3 menu, F5 = compile)
#   make clean  smaže vygenerované soubory a výstupy

ev3pas_parser.py: gen_parser.py ev3pas.g
	python3 gen_parser.py

run: ev3pas_parser.py
	python3 run_ev3.py examples/example.pas
	mv examples/example_instr.txt examples/example.rbf \
	   examples/example_p2c.cpp . 2>/dev/null || true

view: ev3pas_parser.py
	python3 view/view-ev3.py

clean:
	rm -f ev3pas_parser.py ev3pas_product.py \
	      example_instr.txt example.rbf example_p2c.cpp

.PHONY: run view clean
