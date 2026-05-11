#!/usr/bin/env bash
# Papers/gup/build.sh — opinionated one-shot build script.
#
# Detects the available LaTeX engine and builds main.pdf + blueprint.pdf.
# If no engine is present, opens the HTML preview as a fallback.
#
# Usage:   ./build.sh           # build both, fall back to HTML if needed
#          ./build.sh html      # open HTML preview only
#          ./build.sh clean     # remove build artefacts

set -eu

HERE="$(cd -- "$(dirname "$0")" && pwd)"
cd "$HERE"

echo "=== PhysProof · Grand Unified Proof (the dependency graph) · builder ==="

case "${1:-}" in
  clean)
    make clean
    exit 0
    ;;
  html)
    xdg-open index.html 2>/dev/null || firefox index.html 2>/dev/null || {
      echo "Open Papers/awareness/index.html in your browser."; exit 1;
    }
    exit 0
    ;;
esac

have() { command -v "$1" >/dev/null 2>&1; }

if have tectonic || have latexmk || have lualatex || have pdflatex; then
  echo "→ LaTeX engine detected; building PDF…"
  make pdf-figures
  make paper
  make blueprint
  echo ""
  echo "✓ paper → $HERE/main.pdf"
  echo "✓ blueprint → $HERE/blueprint/blueprint.pdf"
  xdg-open main.pdf 2>/dev/null || true
  exit 0
fi

echo "⚠  No LaTeX engine found on this system."
echo "   install one of:  tectonic (cargo install tectonic)"
echo "                    texlive-full (sudo apt install texlive-full biber)"
echo ""
echo "→ Opening HTML preview instead."
xdg-open index.html 2>/dev/null || firefox index.html 2>/dev/null || {
  echo "   (and open $HERE/index.html manually)"
  exit 1
}
