# Validation as Proof

`index.html` is the canonical source for the visual essay, its inline diagrams,
and its two browser illustrations. Edit it directly. Do not run the generic
`render-paper.py` on this paper: it cannot preserve the interactive composition.

After editing:

```sh
python3 scripts/export-validation-as-proof.py
node scripts/bundle-validation-as-proof-paper.js
node tests/validation-as-proof-test.js
python3 scripts/export-validation-as-proof.py --check
```

The exporter derives the Markdown companion, including citations and figure
descriptions, from the HTML. The bundler ships the same HTML through the dashboard
Worker. Run the dashboard build, JS validation, and smoke suite before publication;
inspect the served essay on desktop, narrow mobile, and both themes.

Browser comparisons use scaled integers. Plot coordinates are illustrative;
the browser does not execute Lean. The source declarations named in the essay
are resolved by the shared source viewer when its declaration index is available.

`archive/pre-rewrite-2026-10-08.{html,md}` preserve the previous files verbatim,
including the original SVG figures and the July correction record. They are
historical artifacts, not the current scientific claims. See the dated audit
for the reasons the essay was rewritten.
