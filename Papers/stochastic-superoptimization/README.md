# Let Search Wander

Companion research manuscript: **Certified incumbents and the limits of stochastic superoptimization**. Written with Codex, 13 October 2026, version 1.0. Not peer reviewed.

The source dependency is reviewed commit `0495096bf3ea7479c3612d27207a8dfaedb86f98`. The manuscript is a scoped worker submission. Local artifact validation, branch submission, canonical integration and public publication are separate events.

## Read and inspect

- `paper.md`: canonical scientific text (about 3,700 words).
- `index.html`: generated, self-contained, responsive reading edition; no network dependency for its text or interaction.
- `paper.pdf`: generated A4 print edition of the scientific text. The interactive NOT example becomes a static walkthrough. Optional plain-language explanations remain in the HTML and downloadable guide.
- `claim-audit.json`: exact declarations and conditions, source hashes, five pinned source snapshots, complete experiment receipt (24 stochastic and 24 comparison runs), and source-bound validation receipts. Private log-location fields are omitted from the embedded public copies; original receipt hashes remain available.
- `refs.bib`: primary sources and artifact citation data.
- `plain-language.json`: authored editorial explanation for every manuscript h2/h3, with fidelity ratings and analogy limits. `plain-language.md` is generated from it.
- `figure.html`, `paper.css`, `paper.js`: authored reading assets; all inlined by the builder.
- `pdf-receipt.json`: source and generated PDF fingerprints plus browser version.

## Rebuild

From the repository root, with Python `markdown-it-py` and the repository browser-test `puppeteer` dependency installed:

```sh
node Papers/stochastic-superoptimization/render-pdf.mjs
python3 Papers/stochastic-superoptimization/build.py --check
node --check Papers/stochastic-superoptimization/paper.js
```

The renderer builds the HTML and guide before printing. The builder's `--check` does not rewrite files or regenerate the PDF: it checks exact HTML/guide freshness and verifies the receipt's HTML, Markdown, renderer and PDF hashes. HTML generation is deterministic for these source inputs. PDF byte output may differ across Chromium versions or render timestamps; the receipt identifies the actual artifact. If sharing a browser-test installation across worktrees, set `NODE_PATH` to that checkout's `tests/node_modules`; no dependency directory needs to be copied.

The browser example uses native buttons and a polite live result region. It starts with incumbent cost 2. Offering one NOT fails correctness and retains 2; offering zero NOTs succeeds and retains 0; offering two afterward is correct but rejected on cost. Reset restores the illustration. With JavaScript disabled, controls are hidden and the static explanation remains complete. Shared plain-language sections remain usable as native disclosure elements.

## Scope

The new Lean interface preserves successful specified outputs and nonincreasing natural cost over arbitrary finite proposals, assuming an initially valid incumbent. It does not verify the Python program. The NOT obstruction depends on one-instruction insertion/deletion. The 19-instruction Brainfuck detector predates this work and was found by hand; arbitrary accepted replacements are certified only for the chosen finite encoded domain. The experiment is an exhaustively inspectable four-bit model, not a replication of STOKE's x86 results. Its correctness-only baselines are deliberately trapped, and its third target starts at a known optimum. No runtime speedup, minimal Brainfuck program, stochastic convergence or physical theorem is claimed.
