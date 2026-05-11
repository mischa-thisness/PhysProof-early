# Papers/gup/Makefile — build targets for Grand Unified Proof (the dependency graph)
#
# Engines, in order of preference:
#   1. tectonic (single-binary, no system texlive)
#   2. latexmk -pdf (full texlive)
#   3. lualatex + biber (manual three-pass)
#
# Install path for tectonic:   cargo install tectonic
# Install path for texlive:    sudo apt install texlive-full biber
#
# NOTE: the GUP pillar has no blueprint/ subdirectory (unlike the
# AWARENESS paper this template came from); the `blueprint` target is
# kept as a stub for compatibility but is a no-op for GUP.

MAIN      = main
BLUEPRINT = blueprint/blueprint
FIGURES   = $(wildcard figures/*.svg)
FIGURES_PDF = $(FIGURES:.svg=.svg.pdf)

.PHONY: all paper blueprint figures clean distclean view pdf-figures html

all: paper

paper: $(MAIN).pdf

blueprint:
	@echo "GUP pillar has no blueprint/ subdirectory; skipping."

# === Figures =========================================================
# Convert each hand-authored SVG to PDF for LaTeX inclusion.
# Prefers rsvg-convert (GNOME) or inkscape; falls back to leaving SVG
# for builds that support svg directly (svg package + inkscape).
pdf-figures: $(FIGURES_PDF)

figures/%.svg.pdf: figures/%.svg
	@command -v rsvg-convert >/dev/null 2>&1 && rsvg-convert -f pdf -o $@ $< || \
	 (command -v inkscape >/dev/null 2>&1 && inkscape $< --export-type=pdf --export-filename=$@) || \
	 (echo "WARN: no rsvg-convert or inkscape; LaTeX svg package will convert at build time" && touch $@)

# === Main paper ======================================================
$(MAIN).pdf: $(MAIN).tex refs.bib $(FIGURES_PDF)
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

# === Blueprint =======================================================
$(BLUEPRINT).pdf: $(BLUEPRINT).tex blueprint/blueprint.sty
	@cd blueprint && if command -v tectonic >/dev/null 2>&1; then \
	  tectonic blueprint.tex; \
	elif command -v latexmk >/dev/null 2>&1; then \
	  latexmk -pdf -interaction=nonstopmode blueprint.tex; \
	else \
	  pdflatex -interaction=nonstopmode blueprint.tex && \
	  pdflatex -interaction=nonstopmode blueprint.tex; \
	fi

# === HTML preview ====================================================
# The self-rendering HTML at index.html does not require a LaTeX engine.
html:
	@echo "HTML preview is at Papers/gup/index.html"
	@xdg-open index.html 2>/dev/null || firefox index.html 2>/dev/null || \
	  echo "Open Papers/gup/index.html in your browser"

# === Utility =========================================================
view: $(MAIN).pdf
	@xdg-open $(MAIN).pdf 2>/dev/null || open $(MAIN).pdf 2>/dev/null || echo "Open $(MAIN).pdf"

clean:
	@rm -f *.aux *.bbl *.bcf *.blg *.log *.out *.toc *.run.xml *.synctex.gz *.fls *.fdb_latexmk
	@rm -f blueprint/*.aux blueprint/*.log blueprint/*.out blueprint/*.toc blueprint/*.synctex.gz

distclean: clean
	@rm -f $(MAIN).pdf $(BLUEPRINT).pdf figures/*.svg.pdf
