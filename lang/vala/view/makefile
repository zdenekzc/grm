# vala-view: malé IDE pro generovaný Vala parser (cmm.g)
#
#   make          vygeneruje cmm_parser.vala/cmm_product.vala a přeloží
#   make run      spustí GUI
#   make clean    smaže binárku, vygenerované .vala a .build/
#
#   make build-pas  varianta s parserem z lang/pas.g
#
# Potřebuje: valac, gtk+-3.0 (gtksourceview3 už ne).

build: cmm_parser.vala cmm_product.vala
	@mkdir -p .build
	valac -q --directory .build vala-view.vala ../textio.vala \
	      cmm_parser.vala cmm_product.vala --pkg gtk+-3.0 \
	      -o $(CURDIR)/vala-view.bin

cmm_parser.vala cmm_product.vala: ../../../cmm/cmm.g translate-cmm.sh
	sh translate-cmm.sh

build-pas: pas_parser.vala pas_product.vala
	@mkdir -p .build
	valac -q --directory .build vala-view.vala ../textio.vala \
	      pas_parser.vala pas_product.vala --pkg gtk+-3.0 \
	      -o $(CURDIR)/vala-view-pas.bin

pas_parser.vala pas_product.vala: ../../pas.g translate-pas.sh
	sh translate-pas.sh

run: build
	./vala-view.bin

clean:
	rm -rf vala-view.bin vala-view-pas.bin .build \
	       cmm_parser.vala cmm_product.vala pas_parser.vala pas_product.vala

.PHONY: build build-pas run clean
