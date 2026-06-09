# Makefile for Papers/compression-intelligence
# Mirrors the interface of Papers/chiang-reply/Makefile.

.PHONY: all pdf clean watch open

all: pdf

pdf:
	./build.sh

clean:
	rm -f main.aux main.bbl main.bcf main.blg main.log main.out main.run.xml main.toc main.pdf

watch:
	@command -v latexmk >/dev/null 2>&1 || { echo "latexmk required for watch mode"; exit 1; }
	latexmk -pdflua -pvc -interaction=nonstopmode main.tex

open: pdf
	@command -v xdg-open >/dev/null 2>&1 && xdg-open main.pdf || echo "open main.pdf manually"
