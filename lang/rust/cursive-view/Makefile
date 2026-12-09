# cursive-view — TUI IDE nad generovaným Rust parserem (cmm.g) postavené
# na knihovně cursive (crossterm backend).
#
#   make        vygeneruje parser + introspekci a přeloží binárku
#   make run    spustí cursive-view s tests/parsers/cmm_demo.cc
#   make clean  smaže binárku a vygenerované zdroje
#
# Potřebuje: cargo + rustc, python3 (Parser output jede přes
# ../view/product.py se skutečnými predikáty).

OUT = ../../_build/rust-cursive-view
BIN = $(OUT)/release/cursive-view

build: src/cmm_parser.rs src/lexer.rs src/view_introspect.rs Cargo.toml \
       src/main.rs src/model.rs src/editor.rs src/tree.rs src/props.rs
	CARGO_TARGET_DIR=$(OUT) cargo build --release

src/cmm_parser.rs src/lexer.rs src/view_introspect.rs: translate-cmm.sh \
        ../../../cmm-example/cmm.g ../textio.rs ../view/gen-view.py
	sh translate-cmm.sh

run: build
	$(BIN) --parse

clean:
	rm -rf $(OUT) target src/cmm_parser.rs src/lexer.rs src/view_introspect.rs

.PHONY: build run clean
