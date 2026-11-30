pkgname=$(patsubst %.ins,%,$(wildcard *.ins))
TEXMFLOCAL = $(shell kpsewhich -var-value TEXMFLOCAL)
TEXMFDIST = $(shell kpsewhich -var-value TEXMFDIST)
LATEXFLAGS = -interaction=nonstopmode -halt-on-error
LATEXMK := $(shell command -v latexmk 2>/dev/null)
# latexmk settings: index style (gind.ist) and change history (.glo -> .gls, gglo.ist)
LATEXMKRC = -e '$$makeindex = q/makeindex -s gind.ist %O -o %D %S/' \
	-e 'add_cus_dep(q/glo/, q/gls/, 0, q/makeglo/)' \
	-e 'sub makeglo { return system(qq/makeindex -s gglo.ist -o "$$_[0].gls" "$$_[0].glo"/) }' \
	-e 'push @generated_exts, qw(glo gls hd)'

.PHONY: all test clean localinstall localuninstall localinstallcheck distinstall distuninstall distinstallcheck dist installcheck

all: $(pkgname).pdf

# Test document: every unit with every prefix, exponent and separator.
test: $(pkgname)-test.pdf

.PRECIOUS: %.sty %.dtx %.pdf
.DELETE_ON_ERROR:
.NOTPARALLEL:

%.sty: %.dtx %.ins
	latex $(pkgname).ins
	
# Use latexmk if it is installed; otherwise run XeLaTeX and makeindex directly
# (two passes so the page numbers are final before the index is made).
# To force the direct rule, run: make LATEXMK=
%.pdf: %.sty
ifneq (,$(LATEXMK))
	$(LATEXMK) -xelatex $(LATEXFLAGS) $(LATEXMKRC) $(pkgname).dtx
	touch $@
else
	xelatex $(LATEXFLAGS) $(pkgname).dtx
	xelatex $(LATEXFLAGS) $(pkgname).dtx
	makeindex -s gind.ist -o $(pkgname).ind $(pkgname).idx
	makeindex -s gglo.ist -o $(pkgname).gls $(pkgname).glo
	xelatex $(LATEXFLAGS) $(pkgname).dtx
endif

# The test document uses the same engine as the documentation. It has a table
# of contents, so the direct rule runs XeLaTeX three times.
$(pkgname)-test.pdf: $(pkgname)-test.tex $(pkgname).sty
ifneq (,$(LATEXMK))
	$(LATEXMK) -xelatex $(LATEXFLAGS) $(pkgname)-test.tex
	touch $@
else
	xelatex $(LATEXFLAGS) $(pkgname)-test.tex
	xelatex $(LATEXFLAGS) $(pkgname)-test.tex
	xelatex $(LATEXFLAGS) $(pkgname)-test.tex
endif

clean:
	-rm *.pdf
	-rm *.log
	-rm *.out
	-rm *.aux
	-rm *.bib
	-rm *.snm
	-rm *.toc
	-rm *.nav
	-rm *.idx
	-rm *.sty
	-rm *.gls
	-rm *.ilg
	-rm *.ind
	-rm *.glo
	-rm *.hd
	-rm *.fls
	-rm *.fdb_latexmk
	-rm *.xdv
	-rm $(pkgname).zip
	-rm $(pkgname).tar
	-rm $(pkgname).tar.gz
	-rm -r $(pkgname)
	-rm -r tmptar
	-rm -r tmpzip

$(TEXMFLOCAL)/tex/latex/$(pkgname):
	mkdir -p $(TEXMFLOCAL)/tex/latex/$(pkgname)

$(TEXMFLOCAL)/doc/latex/$(pkgname):
	mkdir -p $(TEXMFLOCAL)/doc/latex/$(pkgname)

$(TEXMFLOCAL)/tex/latex/$(pkgname)/$(pkgname).sty: $(pkgname).sty $(TEXMFLOCAL)/tex/latex/$(pkgname)
	cp $(pkgname).sty $(TEXMFLOCAL)/tex/latex/$(pkgname)/.

$(TEXMFLOCAL)/doc/latex/$(pkgname)/$(pkgname).pdf: $(pkgname).pdf $(TEXMFLOCAL)/doc/latex/$(pkgname)
	cp $(pkgname).pdf $(TEXMFLOCAL)/doc/latex/$(pkgname)/.

localinstall: $(pkgname).pdf $(pkgname).sty $(TEXMFLOCAL)/tex/latex/$(pkgname) $(TEXMFLOCAL)/doc/latex/$(pkgname) $(TEXMFLOCAL)/tex/latex/$(pkgname)/$(pkgname).sty $(TEXMFLOCAL)/doc/latex/$(pkgname)/$(pkgname).pdf
	@echo Installing to $(TEXMFLOCAL)/tex/latex/$(pkgname)
	texhash
	$(MAKE) localinstallcheck

localuninstall: 
	@echo Removing from $(TEXMFLOCAL)/tex/latex/$(pkgname)
	-rm -r $(TEXMFLOCAL)/tex/latex/$(pkgname)
	-rm -r $(TEXMFLOCAL)/doc/latex/$(pkgname)
	texhash


$(TEXMFDIST)/tex/latex/$(pkgname):
	mkdir -p $(TEXMFDIST)/tex/latex/$(pkgname)

$(TEXMFDIST)/doc/latex/$(pkgname):
	mkdir -p $(TEXMFDIST)/doc/latex/$(pkgname)

$(TEXMFDIST)/tex/latex/$(pkgname)/$(pkgname).sty: $(pkgname).sty $(TEXMFDIST)/tex/latex/$(pkgname)
	cp $(pkgname).sty $(TEXMFDIST)/tex/latex/$(pkgname)/.

$(TEXMFDIST)/doc/latex/$(pkgname)/$(pkgname).pdf: $(pkgname).pdf $(TEXMFDIST)/doc/latex/$(pkgname)
	cp $(pkgname).pdf $(TEXMFDIST)/doc/latex/$(pkgname)/.

distinstall: $(pkgname).pdf $(pkgname).sty $(TEXMFDIST)/tex/latex/$(pkgname) $(TEXMFDIST)/doc/latex/$(pkgname) $(TEXMFDIST)/tex/latex/$(pkgname)/$(pkgname).sty $(TEXMFDIST)/doc/latex/$(pkgname)/$(pkgname).pdf
	@echo Installing to $(TEXMFDIST)/tex/latex/$(pkgname)
	texhash
	$(MAKE) distinstallcheck

distuninstall: 
	@echo Removing from $(TEXMFDIST)/tex/latex/$(pkgname)
	-rm -r $(TEXMFDIST)/tex/latex/$(pkgname)
	-rm -r $(TEXMFDIST)/doc/latex/$(pkgname)
	texhash

%.tar: %.dtx %.ins %.pdf README.dist.md CHANGELOG.dist.md makefile.dist
	mkdir -p $(pkgname)
	cp $(pkgname).pdf $(pkgname)/.
	cp $(pkgname).dtx $(pkgname)/.
	cp $(pkgname).ins $(pkgname)/.
	cp README.dist.md $(pkgname)/README.md
	cp makefile.dist $(pkgname)/makefile
	cp CHANGELOG.dist.md $(pkgname)/CHANGELOG.md
	tar -cvf $(pkgname).tar $(pkgname)
	rm -r $(pkgname)

%.tar.gz: %.tar
	gzip -f $(pkgname).tar
 
%.zip: %.dtx %.ins %.pdf README.dist.md CHANGELOG.dist.md makefile.dist
	mkdir -p $(pkgname)
	cp $(pkgname).pdf $(pkgname)/.
	cp $(pkgname).dtx $(pkgname)/.
	cp $(pkgname).ins $(pkgname)/.
	cp README.dist.md $(pkgname)/README.md
	cp makefile.dist $(pkgname)/makefile
	cp CHANGELOG.dist.md $(pkgname)/CHANGELOG.md
	rm -f $(pkgname).zip
	zip -r $(pkgname).zip $(pkgname)
	rm -r $(pkgname)

dist: $(pkgname).tar.gz $(pkgname).zip

#######################################################
# checks - will be called recursively
#######################################################

localinstallcheck:
ifeq (0,$(shell test -d $(TEXMFLOCAL)/tex/latex/$(pkgname); echo $$?))
	@echo $(pkgname) installed as local: $(TEXMFLOCAL)/tex/latex/$(pkgname)
else
	$(error $(pkgname) is not installed as local)
endif

distinstallcheck:
ifeq (0,$(shell test -d $(TEXMFDIST)/tex/latex/$(pkgname); echo $$?))
	@echo $(pkgname) installed as dist: $(TEXMFDIST)/tex/latex/$(pkgname)
else
	$(error $(pkgname) is not installed as dist)
endif

installcheck:
ifeq (,$(shell cd / && kpsewhich $(pkgname).sty))
	$(error $(pkgname) is not installed)
else
	@echo LaTeX will use $(pkgname) from: $(shell cd / && kpsewhich $(pkgname).sty)
endif



