# Standalone Rust parser: generated sources stay here, the executable is
# written to lang/_build/rust-parser.

OUT = ../_build/rust-parser
GENERATED = cmm_parser.rs cmm_product.rs lexer.rs cmm_main.rs

build: translate.sh compile.sh $(OUT)/cmm_test.bin

$(OUT)/cmm_test.bin: $(GENERATED) compile.sh
	sh compile.sh

$(GENERATED): translate.sh ../../cmm-example/cmm.g textio.rs
	sh translate.sh

clean:
	rm -rf $(OUT) build
	rm -f $(GENERATED)

.PHONY: build clean
