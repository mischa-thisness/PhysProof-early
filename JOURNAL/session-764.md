# Session 764 — The graph audit: four projections, one node set

**Date:** 2026-07-30 · **Mode:** directed (Mischa: `make loop-start` + "audit
node dependency graph, ensure all theorems are represented with inspect
details, ensure that all nodes are accurately categorized for each lens and
filter view and path") · **Regime:** PROOF (overridden by directive) ·
**Report:** `reports/graph-audit-20260730.md`

## Goal

Audit the dashboard's node dependency graph end-to-end: (1) every module and
theorem represented, with working inspect details; (2) every node accurately
categorized on every lens, filter view, and path; (3) fix what the audit
finds; (4) leave the findings guarded so they cannot silently reopen.

## What we proved

No Lean theorems this session — deliberately. The work was integrity: the
kernel-checked layer was untouched (build clean, 8,281 jobs re-verified after
comment-only edits), and every change was to categorization data, client
rendering, audit tooling, or prose. The honest ledger for today counts
repaired *representations* of proofs, not proofs.

## What we advanced but didn't complete

- The 6 remaining unresolved curated refs (`leandojo_audit` ×6 resolves to a
  client-side fallback node; 5 future-theorem labels) stay as documented
  category labels — converting them to `status:"planned"` nodes is a design
  decision, not a repair, so it was left open.
- The 30 spectral-arc files still have no `/- REFERENCES -/` blocks (their
  citations render via `@dashboard links:`); formal blocks remain optional
  enrichment.
- `PHASE_NARRATIVES` has no entries for the new phase-10/11 bands (clicking
  those band headers is a guarded no-op); writing the two narratives is a
  small follow-up.

## What worked / what didn't

**Worked.** (1) Mapping before touching: a single Explore agent produced a
precise pipeline map (data → scanner → KV → client) that converted "audit the
graph" into 13 named findings. (2) The re-derivation diff discipline from the
July-26 memory — extract old and new SEMANTIC_PATH_RULES, re-classify all 362
nodes, assert exactly the intended set moved (34 nodes, 13 cluster-only, zero
sub_phase drift). (3) The s667 all-node regression harness earned its keep
twice: it caught my new Declarations section throwing on a malformed
decl-index payload within minutes of the bug existing. (4) The narrative
fan-out doubled as a docstring audit because each agent was ordered to verify
every claim against source — three false-prose defects fell out as side
effects.

**Didn't.** (1) My own new lens check had a first-run bug (the axiomOnly
regex matched the `anyFilter` aggregation line, not the predicate), exactly
the pexp-751 class — recorded `first_run_detector_bugs = 1`. (2) I piped the
regression test through `tail`, masking its exit code, and briefly read a
hard failure as ambient noise; the harness output, not my pipeline, was the
truth. (3) The smoke test I ran mid-session validated a bundle that predated
half my edits — rebuilt and re-ran everything at the end to close that hole.

## Proof patterns discovered

Not proof patterns — audit patterns, three of them:

1. **Default views rot invisibly.** The Phase lens (the landing view) carried
   a pre-phase-10 clamp folding 127/362 nodes into the wrong band; the Track
   lens silently unbanded 91 nodes; the Axioms-only filter matched zero nodes
   since it shipped. The exotic views were mostly fine. Everyone looks AT the
   default; nobody looks FOR it.
2. **A moved file makes an audit vacuous, not wrong.** `graph-audit.py`
   grepped `shell.js` after the code moved to `client-app.js` — its two
   headline checks passed vacuously while reporting artifacts. Audits need
   freshness checks on their own inputs.
3. **Substring joins age into contamination.** `indexOf(nodePath)` was
   correct until the repo grew prefix-sharing families
   (DiagonalOperator/DiagonalOperatorMaximal, Pauli/PauliCHSH…). Joins that
   were right at birth become wrong by growth; exact-match on a normalized
   key is the stable form.

## Difficulty calibration

Predicted a mostly-read-only audit with a handful of data fixes; actual scope
was 13 findings across five layers (audit tooling, categorization rules,
client rendering, Lean source blocks, generated caches) plus a new inspect
section. The under-estimate was benign (no proof-effort quotas involved), but
the shape repeats the s759 lesson inverted: an audit plan written before the
map described the *smallest* work imaginable, not the actual surface.

## Literature

No new physics literature entered the project today. One existing citation
chain was independently re-verified while categorizing `MoserSpindle.lean`:
Aubrey de Grey, *The chromatic number of the plane is at least 5*,
Geombinatorics 28(1) 18–31 (2018), arXiv:1804.02385 — confirmed via web
search (submitted 2018-04-08; smallest non-4-colourable unit-distance graph
1581 vertices), matching the file's `@dashboard` block verbatim, alongside
Moser & Moser, Canad. Math. Bull. 4 (1961) 187–189, and the Davis–Ivanisvili–
Tao optimization-constants database the node serves (constant C27a).

## Formalization insights

- The graph's five semantic axes (phase / track / layer / pillar / cluster)
  live in three different truth regimes: `phase` is authored in Lean
  `@dashboard` blocks, `track/layer/pillar/cluster` are derived client-side
  from file paths, and `status/kind/recency` are derived from `.sorry-db`
  records. An accuracy audit has to check each axis against ITS OWN source of
  truth — there is no single place where "the node is correct" can be read.
- `.decl-index.json` (8,093 declarations, 353 files) was already the perfect
  witness for "every theorem is represented" — it just had no inspect-panel
  surface. The new `Declarations` section is thin plumbing over an existing
  honest index, which is why it cost ~90 lines, not a subsystem.
- The permanent-sorry convention holds cleanly through the whole pipeline:
  files whose only non-done sorrys are `permanent` scan as `done` with their
  tokens still counted in `sorry_count`, and the client preserves that
  verdict by falling through every status branch — convention by
  construction on the scanner side, by accident on the client side. Noted,
  not "fixed": the accident currently lands on the documented answer.

## In plain language

The dashboard graph is a city map of the project: every building (module) is
a dot, and the map offers four different overlays — by construction era
(Phase), by which crew built it (Track), by which grand project it serves
(Pillar), by neighborhood (Cluster). The audit found the map itself was
honest about the buildings but sloppy about the overlays: a whole new
district built since 2026 was being printed inside an old district's
borders, one crew's 91 buildings were labeled "no crew," and one of the
map's filter buttons had never matched a single building. We re-surveyed
every dot against the city records, fixed the overlays, and added a
building directory to every dot — tap a building, see every room (theorem)
inside it, including the unfinished ones, honestly flagged.
**Confidence: 88.** The metaphor loses one thing: map overlays don't have a
"source of truth" the way these lenses do — a city district is a
convention, while a node's phase is an authored fact that can be *wrong*.

## How this connects to the mass gap

Indirectly but concretely: the graph is the project's public claim about
what exists on the road to `yang_mills_existence_and_mass_gap`. Today the
Imports overlay recovered 172 real dependency edges (587 → 759) that the
41-day-stale module graph had dropped — including every edge of the
spectral Stage 0–2 arc, which is the YM road's active construction site.
The computed import critical path and the curated milestone storylines both
resolve cleanly again, and the two YM-relevant severed edges
(`analytic_vector → stones_thm`, transfer-matrix chain) draw once more. A
proof program whose public dependency map understates its own structure is
leaving credibility on the table; that understatement is now zero.

## What should happen next

1. Write the two missing `PHASE_NARRATIVES` entries (10 "Participatory
   Capstones", 11 "Sheaf Cohomology") so the new band headers open a
   narrative like the other ten.
2. Decide whether the 5 future-theorem category labels become
   `status:"planned"` nodes (one design decision; would make the Deps
   overlay draw them dashed instead of dropping them).
3. The 34 text-only PLAIN entries flagged by the narrative audit's advisory
   ramp (352/352 have analogies; 318 have theme-aware SVGs) are a
   hand-authoring vein for future housekeeping iterations.
4. Resume the ranked pillar work: the spectral converse's last step
   `√S y = x` remains the standing Yang-Mills item (unchanged from s762).

## Open questions

- Should lens accuracy be release-gated? `make graph-audit` now detects all
  of today's classes, but it is advisory outside `make integrity`; a red
  catch-all count could reasonably block deploy the way the SVG gate blocks
  the loop.
- The client re-derives node status from sorry records, discarding the
  scanner's ready/blocked dependency pass. Today the two derivations agree
  on every node; nothing structural forces them to keep agreeing. One
  derivation should eventually own the answer.

## Sorry status changes

None. Open 7 · permanent 26 · done 682 — unchanged. No sorry was added,
proved, or reclassified; the 4 prose fixes touched docstrings above
already-complete proofs.

## Session audit (22 dimensions)

Build clean (8,281 jobs, re-verified after comment edits). `graph-audit.py`
0 errors / 0 warnings across 9 checks (self-test PASS, including the three
new checks' positive and negative fixtures). Dashboard: validate + esbuild
green ×3 rebuilds, smoke green ×2, node-inspect regression green (363/363
panels, no throws). Deploy: Layer 2 JS syntax ✓, Layer 3 Puppeteer 10/10 ✓,
Layer 4 API routes ✓, live-grep confirms the new code is serving. Narratives
352/352 with PLAIN (one pre-existing stale entry, SheafOfSorries, remains
flagged by `narrative-audit` — its narrative says 5 sorrys, file has 2; next
housekeeping pass should evict-then-regen it per the s704 recipe).

## Files modified

Commits: `55795e4fa` (graph-audit repointing + 4 new checks + import-graph
regen), `0f7a7c781` (9 curated-edge repairs across 7 Lean `@dashboard`
blocks + rescan), `b5f2f2d29` (client-app.js lens/filter/join/robustness
fixes + Declarations section + lean-refs hardening + navigation maps +
DASHBOARD-GUIDE), `16cf2ec1f`-series (4 false-prose fixes + audit report).
Plus `.narratives-db` (ephemeral, +54 entries via plg-merge) and
`JOURNAL/session-764{,.mobile}.svg`.

## Activity log highlights

strategy (7-finding fix plan) · discovery ×3 (lens rules diff · V-band +
dead filter · import-graph regen) · insight (phase clamp, 127 nodes) ·
surprise (the DEFAULT lens was the drifted one) · calibration (my own
detector's first-run bug, pexp-751 held) · connection (stale-cache twins =
cache-on-content) · pattern (narrative fleet as docstring audit) · explain
(what a lens is, depth 1) · milestone (audit green, deployed, verified).
