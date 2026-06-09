#!/usr/bin/env bash
# Build script for Papers/compression-intelligence/main.tex.
# Matches the style of Papers/chiang-reply/build.sh — tectonic preferred,
# then texlive+biber+lualatex, then a fallback that prints the section outline.
# Note: the live dashboard serves index.html, NOT main.pdf.

set -eu

cd "$(dirname "$0")"

have() { command -v "$1" >/dev/null 2>&1; }

if have tectonic; then
  echo "[compression-intelligence] building with tectonic..."
  tectonic --chatter minimal --keep-intermediates main.tex
  echo "[compression-intelligence] wrote main.pdf"
  exit 0
fi

if have lualatex && have biber; then
  echo "[compression-intelligence] building with lualatex + biber..."
  lualatex -interaction=nonstopmode main.tex
  biber main || true
  lualatex -interaction=nonstopmode main.tex
  lualatex -interaction=nonstopmode main.tex
  echo "[compression-intelligence] wrote main.pdf"
  exit 0
fi

echo "[compression-intelligence] no LaTeX toolchain found; printing paper outline."
echo
grep -E '^\\(section|subsection|paragraph)' main.tex | sed -E \
  -e 's/\\section\{([^}]*)\}.*/\n§ \1/' \
  -e 's/\\subsection\{([^}]*)\}.*/   § \1/' \
  -e 's/\\paragraph\{([^}]*)\}.*/      • \1/'
echo
echo "[compression-intelligence] install tectonic (cargo install tectonic) or texlive-full to build the PDF."
echo "[compression-intelligence] note: the live dashboard serves index.html, not main.pdf."
exit 0
