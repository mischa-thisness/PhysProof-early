---
name: project_papers_export_traps
description: s894/s895 — re-exporting papers reverts two files because .papers-db is BEHIND the on-disk HTML; the <-in-math rule and its boundary; the exporter now prints its own rewrite footprint
metadata: 
  node_type: memory
  type: project
  originSessionId: 0aeff275-f962-4433-9ee9-d7d9abb06d6b
  modified: 2026-08-31T17:11:28.624Z
---

**s895** — three things to know before running `python3 scripts/export-papers-html.py`.

**1. Two files regress on every re-export.** `.papers-db` is *behind* the
on-disk HTML for exactly two papers, so regenerating overwrites good pages with
stale content:

- `Papers/modules/PhysProof_Validation_CosmologyGravity_BlackHoleShadowTest.html`
  — pre-rename `kerr_shadow_diameter_coefficient_value`
- `Papers/modules/PhysProof_Validation_FundamentalConstantsTest.html`
  — α⁻¹ band `[137, 137.04]` where the page *and the Lean statement* say
  `[137.03, 137.04]`

Reverted by hand with `git checkout --` in s894 and again in s895. **Always run
`git diff --stat Papers/modules` after an export and check for those two
names.** Reverting by hand a third time is the wrong answer — regenerate the
database or write the guard.

**2. The `<`-in-math rule (s895, in `normalize_katex`).** Inside a math span a
tag-shaped `<` is escaped to `\lt` **unless** it opens an allowlisted inline
HTML tag (`code`, `kbd`, …). Two boundaries, both pinned by self-test cases:
*tag-shaped* means `<` followed by an **ASCII letter or `/`** — HTML5's tag-open
state requires a letter, so `i<2n` was never a defect and is left alone; and the
rule touches **math spans only**, never prose. `\lt` rather than `&lt;` because
it is a KaTeX *and* MathJax macro, so the character never reaches the HTML
parser (module papers use KaTeX, pillar papers MathJax).

**3. The exporter prints its own footprint.** `KaTeX rewrites applied:
empty_env=1 lt_in_math=29 psmallmatrix=4`. A number that moves without a paper
changing is a signal. `--self-test` (10 cases, 6 mutants all caught) is the
guard.

Verification must go **off the pointed path** ([[feedback_verify_elsewhere]]):
the audit harness reaches a paper through `wrangler kv put` → dashboard node, so
check with a separate puppeteer probe loading `Papers/modules/*.html` directly
and reading `.katex-error` **including its `title` attribute** — KaTeX's own
message is how the stray `\end{}` was identified rather than guessed. Copy the
harness's launch args exactly (`--no-sandbox --disable-setuid-sandbox
--disable-dev-shm-usage --disable-gpu --use-gl=swiftshader`); a minimal
`headless:'new'` browser never navigates and times out at 60 s on **both**
`file://` and `http://localhost`, which reads as a page problem and is not one.
