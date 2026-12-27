SHELL := /bin/bash

# Date calculée à chaque lancement de make
DATE := $(shell date '+%d/%m/%Y')

# Ordre des pages dans le menu (noms des fichiers sans .html)
ORDRE := about jeux autres_créations liens

PAGES   := $(wildcard pages/*.html)
TOUS    := $(filter-out index,$(patsubst pages/%.html,%,$(PAGES)))
NOMS    := $(ORDRE) $(filter-out $(ORDRE),$(TOUS))
SORTIES := $(patsubst %,final_pages/%_final.html,$(NOMS))
ifneq ($(filter pages/index.html,$(PAGES)),)
SORTIES += index.html
endif

# Construit les <li> ; $(1) = préfixe des liens. Les _ deviennent des espaces
menu = for nom in $(NOMS); do titre=$${nom//_/ }; echo "<li> <a href=\"$(1)$${nom}_final.html\"> $${titre^^} </a> </li>"; done

# $(1) = préfixe des liens, $(2) = commande supplémentaire
define construire
@html=$$(bash scripts/page.sh "$<") || exit 1; \
nav=$$($(call menu,$(1))); \
html=$${html//'###NAV###'/"$$nav"}; \
html=$${html//'###DATE###'/"$(DATE)"}; \
$(2) \
printf '%s\n' "$$html" > "$@"
@echo "$< -> $@"
endef

.PHONY: all clean FORCE

all: $(SORTIES)

# index.html est à la racine : on retire les ../ des chemins
index.html: pages/index.html FORCE
	$(call construire,final_pages/,html=$${html//'../'/};)

final_pages/%_final.html: pages/%.html FORCE | final_pages
	$(call construire,,)

final_pages:
	mkdir -p $@

# Force la reconstruction, pour que la date et le menu soient à jour
FORCE:

clean:
	rm -f $(SORTIES)
