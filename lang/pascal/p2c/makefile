# p2c — jednoduchý převodník Pascal -> C
#
#   make             vygeneruje pas_parser.py z lang/pas.g (běžný Pascal)
#   make run         převede examples/idedemo.pas na C (stdout)
#   make dialect     pas_parser.py s pas2c.g přepisy (C-like dialekt)
#   make clean       smaže vygenerované soubory
#
# Parser je generovaný grm (toparser); runtime (lexer/input/output) se
# nekopíruje, run_p2c.py ho přidá do sys.path z code/. p2c.py je
# převzat z /abc/gibbon/view/pas (upravené enum konstanty a main).

pas_parser.py: gen_parser.py ../../../lang/pas.g
	python3 gen_parser.py

dialect: gen_parser.py pas2c.g ../../../lang/pas.g
	python3 gen_parser.py --combine

run: pas_parser.py
	python3 run_p2c.py examples/idedemo.pas

clean:
	rm -f pas_parser.py

.PHONY: run dialect clean
