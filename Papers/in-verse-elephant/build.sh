#!/usr/bin/env bash
# Build script for Papers/in-verse-elephant/main.tex.
# Matches the style of Papers/awareness/build.sh — tectonic preferred, then
# texlive+biber+lualatex, then a fallback that prints the Lean anchors
# appendix to standard output.

set -eu

cd "$(dirname "$0")"

have() { command -v "$1" >/dev/null 2>&1; }

if have tectonic; then
  echo "[in-verse-elephant] building with tectonic..."
  tectonic --chatter minimal --keep-intermediates main.tex
  echo "[in-verse-elephant] wrote main.pdf"
  exit 0
fi

if have lualatex && have biber; then
  echo "[in-verse-elephant] building with lualatex + biber..."
  lualatex -interaction=nonstopmode main.tex
  biber main || true
  lualatex -interaction=nonstopmode main.tex
  lualatex -interaction=nonstopmode main.tex
  echo "[in-verse-elephant] wrote main.pdf"
  exit 0
fi

echo "[in-verse-elephant] no LaTeX toolchain found; printing paper outline."
echo
grep -E '^\\(section|subsection|paragraph)' main.tex | sed -E \
  -e 's/\\section\{([^}]*)\}.*/\n§ \1/' \
  -e 's/\\subsection\{([^}]*)\}.*/   § \1/' \
  -e 's/\\paragraph\{([^}]*)\}.*/      • \1/'
echo
echo "[in-verse-elephant] install tectonic (cargo install tectonic) or texlive-full to build the PDF."
exit 0
