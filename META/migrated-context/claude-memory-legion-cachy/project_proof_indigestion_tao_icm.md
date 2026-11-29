---
name: project_proof_indigestion_tao_icm
description: "s738 — Proof Indigestion paper (Tao ICM 2026): the conditional-form habit found a finding in someone else's prose argument; node-inspect needs 4 separate blocks + `make scan-references`"
metadata: 
  node_type: memory
  type: project
  originSessionId: 970bd1b4-ca31-4f5d-8e02-f036f2218c51
  modified: 2026-07-26T22:05:48.174Z
---

**s738 (2026-07-26)** — compiled Terence Tao's ICM 2026 public lecture into
`Papers/proof-indigestion/` + 5 Lean modules (`Foundations/ProofEconomy/`
{Pipeline, Goodhart, ExpositionChannel}, `Metatheory/TaoICM.lean`,
`Validation/ProofEconomyTest.lean`). 16 claims → 5 verdicts; 3 permanent sorrys.

**The transferable finding.** The project's `make conditional-form` habit —
"which hypotheses does the proof term actually consume?" — turned out to work on
an argument delivered in *prose, from a stage*. Tao frames his whole talk as
conditional on a Working Hypothesis about AI capability. Writing the two forms
side by side (`indigestion_under_WH` / `indigestion_unconditional`, forced by the
house `_unconditional`-companion convention) showed the hypothesis supplies only
the **antecedent**; every implication in the network argument is a theorem about
series capacity. **The convention found the finding — I did not go looking for
it.** Worth trying deliberately on the next compiled paper.

**Node-inspect completeness needs FOUR blocks, not one.** A node card is only
comprehensive when the Lean file carries all of:
1. `/- @dashboard ... -/` — id/label/phase/difficulty/desc + blocks/blockedBy/ref/url/links (parsed by `sorry-scan.sh` → `.sorry-db.nodes`)
2. `/- NARRATIVE ... -/` and `/- PLAIN ... -/` (text + `confidence:` + `breaks:` + inline `<svg>`)
3. `/- REFERENCES ... -/` — **only `PAPER:` / `TEXTBOOK:` / `EXPERIMENT:` / `OPEN:` parse**; `TALK:`/`WEBSITE:`/`DECLARATION:`/`BOOK:` are silently dropped, and a quote string wrapped across two lines warns and drops.
4. `-- REFERENCE:` within **15 lines below** each `sorry` (else `citation-lint.sh` counts it uncited — the house norm leaves permanent sorrys uncited, so this is an improvement, not a requirement).

**Blocks 2 and 3 only reach the dashboard after `make scan-references`** (they
land in `.references-db`, served at `/api/references`); `sorry-scan.sh` alone
does NOT pick them up. `narrative-audit` will list the node as missing until you
run it.

**Permanent sorrys need a `.sorry-db` patch, not just in-file markers.** New
sorrys scan in as `status: open`. Set `status`/`difficulty` = `permanent` and
`tags` = `[honest-open-gap, <paper-slug>, paper-admission, permanent-by-design]`,
then **re-run `sorry-scan.sh`** so it recomputes `stats` (do not hand-edit
`stats.total` — its semantics exclude permanent entries, and my strict
`status=='open'` recount was wrong). Verify with `check-admission-tags.py`.

**Paper shipping checklist** (beyond the files): `scripts/bundle-<slug>-paper.js`
(sed-clone an existing one), route + figures route in `dashboard/src/index.js`,
the papers pill count **and** link in `shell.js`, a glossary term + changelog card
in `glossary.js`, and `KNOWN_PAPER_DIRS`/`KNOWN_PAPER_ASSETS` in
`check-glossary-coverage.py`.

**SVG gate is real:** render each figure at 900px (`rsvg-convert`) and *look* —
4 of 7 had text collisions the LAYOUT comment did not prevent (a label crossing a
plotted line, a caption clipped past the viewBox).

See [[feedback_deploy_vs_push]], [[project_compression_v2_part2_2026_07_23]]
(the in-house Shannon subtree this paper's exposition-channel results reuse),
[[project_concurrent_committer_main]].

## Follow-on work, same session (s738)

**The citation-graft class — bigger than one bad DOI.** The briefing's
"add a title-check guard to `enrich-references.py`" item was not a hypothetical:
the bug had already fired **37 times**. Pre-s738 `_best_match` scored overlap
against the WHOLE citation and added a flat **+0.30 for any author-surname
hit**, accepting above 0.20 — so *the author bonus alone cleared the gate*, with
zero title overlap. `"Born 1926"` had acquired a *Who's Who* DOI; `"Turing 1936"`
a Springer chapter; `"Deutsch 1999"` an abstract about *variable stars*.

Fix that actually works: **symmetric Dice ≥ 0.60** over content words with
author surnames stripped from *both* sides, plus ≥2 shared tokens; the author
bonus may only *reorder* candidates that already passed. Dice, not a one-sided
fraction — the "Reed & Simon, perturbation theory for eigenvalues" topic-label
still scores 0.67 one-sided and 0.50 symmetric. Guard it with a self-test that
pins the *positive* cases too (5 legitimate book enrichments), or tightening
silently breaks what works. `make research-guard` / `make research-audit
VERIFY=1 STRIP=1`.

**A wrong DOI is worse than no DOI** — it resolves, so the reader has no reason
to doubt it. And sibling fields from the same false merge (arxiv/abstract/
open_access/cited_by) are equally suspect; strip **entry-scoped**, not by
line-matching the identifier.

**Verdict heuristics have a blind spot worth stating:** surname+year matching
rates same-surname collisions as PLAUSIBLE. The audit found `"Wilson 1974"` →
*Engineering Hydrology* (right surname, right year, wrong Wilson). 59 entries
sit in that bucket, deliberately untouched.

**The exposition-channel measurement (paper V1.1).** Two independent difficulty
proxies — recorded attempts, proof-body length — sharing no input data, over
corpora differing 45-fold, both put our docstrings **~30% below a per-file
permutation null** (29.0% / 30.2%, agreeing to 1.2 points) and both put them
**above the flat baseline**. Informative and misallocated at once. The design
lesson: *the permutation null is the load-bearing comparison*; a raw KL is
uninterpretable, and the flat comparison is weak whenever `d` is near-uniform
(say so rather than banking the flattering half). `make exposition-channel`.

**`decide` over `Fin 7 → Fin 3`** (2187 functions) needs
`set_option maxRecDepth 40000` + `maxHeartbeats 2000000`. Kernel `decide`, never
`native_decide` — the latter adds `ofReduceBool` and fails `assert_pure_kernel`.
