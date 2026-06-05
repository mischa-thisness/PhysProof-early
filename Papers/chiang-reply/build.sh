#!/usr/bin/env bash
# Build script for Papers/chiang-reply/main.tex.
# Matches the style of Papers/in-verse-elephant/build.sh — tectonic preferred,
# then texlive+biber+lualatex, then a fallback that prints the section outline
# to standard output.

set -eu

cd "$(dirname "$0")"

have() { command -v "$1" >/dev/null 2>&1; }

if have tectonic; then
  echo "[chiang-reply] building with tectonic..."
  tectonic --chatter minimal --keep-intermediates main.tex
  echo "[chiang-reply] wrote main.pdf"
  exit 0
fi

if have lualatex && have biber; then
  echo "[chiang-reply] building with lualatex + biber..."
  lualatex -interaction=nonstopmode main.tex
  biber main || true
  lualatex -interaction=nonstopmode main.tex
  lualatex -interaction=nonstopmode main.tex
  echo "[chiang-reply] wrote main.pdf"
  exit 0
fi

echo "[chiang-reply] no LaTeX toolchain found; printing paper outline."
echo
grep -E '^\\(section|subsection|paragraph)' main.tex | sed -E \
  -e 's/\\section\{([^}]*)\}.*/\n§ \1/' \
  -e 's/\\subsection\{([^}]*)\}.*/   § \1/' \
  -e 's/\\paragraph\{([^}]*)\}.*/      • \1/'
echo
echo "[chiang-reply] install tectonic (cargo install tectonic) or texlive-full to build the PDF."
echo "[chiang-reply] note: the live dashboard serves index.html, not main.pdf."
exit 0
