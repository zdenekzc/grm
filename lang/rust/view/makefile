# rust-view: textové IDE nad generovaným Rust parserem (cmm.g)
#
#   make        vygeneruje parser + introspekci a přeloží rust-view.bin
#   make run    spustí rust-view s tests/parsers/cmm_demo.cc
#   make clean  smaže binárku a vygenerované zdroje
#
# Potřebuje: rustc (edition 2021), python3 (pro Parser output).

build: cmm_parser.rs lexer.rs view_introspect.rs rust_view.rs
	rustc --edition 2021 -A warnings rust_view.rs -o rust-view.bin

cmm_parser.rs lexer.rs view_introspect.rs: translate-cmm.sh \
        ../../../cmm/cmm.g ../textio.rs gen-view.py
	sh translate-cmm.sh

run: build
	./rust-view.bin --parse

clean:
	rm -f rust-view.bin cmm_parser.rs lexer.rs view_introspect.rs

.PHONY: build run clean
