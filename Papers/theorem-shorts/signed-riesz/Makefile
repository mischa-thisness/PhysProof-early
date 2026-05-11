# Papers/theorem-shorts/signed-riesz/Makefile — build targets
#
# Engines, in order of preference:
#   1. tectonic (single-binary, no system texlive)
#   2. latexmk -pdf (full texlive)
#   3. lualatex + biber (manual three-pass)
#
# Install path for tectonic:   cargo install tectonic
# Install path for texlive:    sudo apt install texlive-full biber

MAIN = main

.PHONY: all paper clean distclean view html

all: paper

paper: $(MAIN).pdf

# === Main paper ======================================================
$(MAIN).pdf: $(MAIN).tex draft.tex refs.bib
	@if command -v tectonic >/dev/null 2>&1; then \
	  tectonic --keep-logs --keep-intermediates --synctex $(MAIN).tex; \
	elif command -v latexmk >/dev/null 2>&1; then \
	  latexmk -pdf -shell-escape -interaction=nonstopmode $(MAIN).tex; \
	elif command -v lualatex >/dev/null 2>&1; then \
	  lualatex --interaction=nonstopmode $(MAIN).tex && \
	  biber $(MAIN) && \
	  lualatex --interaction=nonstopmode $(MAIN).tex && \
	  lualatex --interaction=nonstopmode $(MAIN).tex; \
	else \
	  echo "ERROR: no LaTeX engine found (tectonic / latexmk / lualatex)." >&2; exit 1; \
	fi

# === HTML preview ====================================================
html:
	@echo "HTML preview is at Papers/theorem-shorts/signed-riesz/index.html"
	@xdg-open index.html 2>/dev/null || firefox index.html 2>/dev/null || \
	  echo "Open Papers/theorem-shorts/signed-riesz/index.html in your browser"

# === Utility =========================================================
view: $(MAIN).pdf
	@xdg-open $(MAIN).pdf 2>/dev/null || open $(MAIN).pdf 2>/dev/null || echo "Open $(MAIN).pdf"

clean:
	@rm -f *.aux *.bbl *.bcf *.blg *.log *.out *.toc *.run.xml *.synctex.gz *.fls *.fdb_latexmk

distclean: clean
	@rm -f $(MAIN).pdf
