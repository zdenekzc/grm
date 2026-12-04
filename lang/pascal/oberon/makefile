# oberon — Oberon parser + o2c (Oberon -> C) + sémantika
#
#   make        vygeneruje oberon_parser.py (oberon.g)
#   make run    převede examples/hello.mod na C (stdout)
#   make comp   symbolové tabulky examples/hello.mod
#   make clean  smaže vygenerované soubory

oberon_parser.py: gen_parser.py oberon.g
	python3 gen_parser.py

run: oberon_parser.py
	python3 run_o2c.py examples/hello.mod

comp: oberon_parser.py
	python3 run_comp.py examples/hello.mod

clean:
	rm -f oberon_parser.py

.PHONY: run comp clean
