# rust-view: textové IDE nad generovaným Rust parserem (cmm.g)
#
#   make        vygeneruje parser + introspekci a přeloží binárku
#   make run    spustí rust-view s tests/parsers/cmm_demo.cc
#   make clean  smaže binárku a vygenerované zdroje
#
# Potřebuje: rustc (edition 2021), python3 (pro Parser output).

OUT = ../../_build/rust-view
BIN = $(OUT)/rust-view.bin

build: cmm_parser.rs lexer.rs view_introspect.rs rust_view.rs
	@mkdir -p $(OUT)
	rustc --edition 2021 -A warnings rust_view.rs -o $(BIN)

cmm_parser.rs lexer.rs view_introspect.rs: translate-cmm.sh \
        ../../../cmm-example/cmm.g ../textio.rs gen-view.py
	sh translate-cmm.sh

run: build
	$(BIN) --parse

clean:
	rm -rf $(OUT)
	rm -f rust-view.bin cmm_parser.rs lexer.rs view_introspect.rs

.PHONY: build run clean
