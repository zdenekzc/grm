# vala-view: malé IDE pro generovaný Vala parser (cmm.g)
# Parsery zůstávají mezi zdroji, binárky a C výstupy v lang/_build.
#
#   make          vygeneruje cmm_parser.vala/cmm_product.vala a přeloží
#   make run      spustí GUI
#   make clean    smaže binárku a vygenerované .vala
#
#   make build-pas  varianta s parserem z lang/pas.g
#
# Potřebuje: valac, gtk+-3.0 (gtksourceview3 už ne).

OUT = ../../_build/vala-view

build: cmm_parser.vala cmm_product.vala
	@mkdir -p $(OUT)
	valac -q --directory $(OUT) vala-view.vala ../textio.vala \
	      cmm_parser.vala cmm_product.vala --pkg gtk+-3.0 \
	      -o $(CURDIR)/$(OUT)/vala-view.bin

cmm_parser.vala cmm_product.vala: ../../../cmm-example/cmm.g translate-cmm.sh
	sh translate-cmm.sh

build-pas: pas_parser.vala pas_product.vala
	@mkdir -p $(OUT)
	valac -q --directory $(OUT) vala-view.vala ../textio.vala \
	      pas_parser.vala pas_product.vala --pkg gtk+-3.0 \
	      -o $(CURDIR)/$(OUT)/vala-view-pas.bin

pas_parser.vala pas_product.vala: ../../pas.g translate-pas.sh
	sh translate-pas.sh

run: build
	$(OUT)/vala-view.bin

clean:
	rm -rf $(OUT) .build
	rm -f vala-view.bin vala-view-pas.bin \
	      cmm_parser.vala cmm_product.vala pas_parser.vala pas_product.vala

.PHONY: build build-pas run clean
