.PHONY: all clean
SHELL := /bin/bash

DATE := $(shell date '+%d/%m/%Y')

BEFORE := layouts/before.html
AFTER  := layouts/after.html

ORDRE := about jeux autres_créations liens

PAGES   := $(wildcard pages/*.html)
TOUS    := $(filter-out index,$(patsubst pages/%.html,%,$(PAGES)))
NOMS    := $(ORDRE) $(filter-out $(ORDRE),$(TOUS))
SORTIES := $(patsubst %,final_pages/%_final.html,$(NOMS))
SORTIES += index.html

menu = for nom in $(NOMS); do titre=$${nom//_/ }; echo "<li> <a href=\"$(1)$${nom}_final.html\"> $${titre^^} </a> </li>"; done

define construire
@html=$$(cat $(BEFORE) "$<" $(AFTER)) || exit 1; \
nav=$$($(call menu,$(1))); \
html=$${html//'###NAV###'/"$$nav"}; \
html=$${html//'###DATE###'/"$(DATE)"}; \
$(2) \
printf '%s\n' "$$html" > "$@"
endef

all: $(SORTIES)

index.html: pages/index.html $(BEFORE) $(AFTER) FORCE
	$(call construire,final_pages/,html=$${html//'../'/};)

final_pages/%_final.html: pages/%.html $(BEFORE) $(AFTER) FORCE | final_pages
	$(call construire,,)

final_pages:
	mkdir -p $@

FORCE:

clean:
	rm -f $(SORTIES)