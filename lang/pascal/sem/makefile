# sem — sémantika pro pas.g (symbolové tabulky)
#
#   make        vygeneruje pas_parser.py (z lang/pas.g)
#   make run    analyzuje ../p2c/examples/idedemo.pas
#   make clean  smaže vygenerované soubory
#
# pas_comp.py je převzat z /abc/gibbon/view/pas (funguje s naším
# lang/pas.g beze změn); staví global_scope s deklarovanými jmény,
# zanořuje scopy (display/openScope/closeScope) a umí lookup ().

pas_parser.py: gen_parser.py ../../../lang/pas.g
	python3 gen_parser.py

run: pas_parser.py
	python3 run_sem.py ../p2c/examples/idedemo.pas

clean:
	rm -f pas_parser.py

.PHONY: run clean
