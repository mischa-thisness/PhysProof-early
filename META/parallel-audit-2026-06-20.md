---
title: Parallel honesty + published-surface audit (out-of-loop, read-only)
date: 2026-06-20
session: 679 (concurrent — audit run from an interactive session while the proof loop was live)
author: Claude (ultracode multi-agent workflow w8xdk2920 — 25 agents, 10 read-only dimensions, adversarial fail-closed verify)
scope: SOURCE + REPORT level only. NO `lake build` / `#print axioms` was run (the loop owned the build). 'sorry-free'/'axiom-clean'/586-genuine are trusted from assert_no_sorry + grep + the classifier JSON, NOT kernel-re-checked.
method: 10 dimensions (6 honesty A1-A6 + 4 surface B7-B10) -> each finding adversarially refute-verified -> a finding survives ONLY on an explicit `confirmed` verdict (fail-closed, per the s673 lesson).
result: 14 actionable findings raised, 13 confirmed, 1 uncertain.
---

# Parallel honesty + published-surface audit — 2026-06-20

## Headline verdict

The 679-done / 586-genuine headline is HONEST as a count: 679 = 586 genuine + 20 specified + 73 axiom-discharged + 1 vacuous reconciles exactly across the project's own classifier (.proof-kind-summary.json), .sorry-db, and README, and the four-bucket honest-count framework is correctly surfaced and data-driven on every primary public surface (README, dashboard header, both modals, It-from-Bit panel). The dishonesty is NOT in the number but in stale/mislabeled secondary surfaces: CLAUDE.md:329 wrongly tags the full 679 as "(genuine proofs)" — the exact done-vs-genuine conflation the framework exists to prevent — in the file loaded as ground truth each session; the dashboard's Lucid-700/Building-800 milestone tiers claim "First 700/800 proofs completed" though the recount-corrected live count (679) is below both thresholds (the one HIGH finding); the provenance recount that produced 679 is itself buggy, dropping 66 real sorry-free proofs that merely moved files into a "vanished" bucket glossed as deletion; and several literals (811/812/723-genuine, 199-vs-224 experiments, integrity 24-vs-27, six dead YM-charter paths, a renamed Triangle.lean, a glossary entry that calls a sorry-free s166 proof "open") have drifted. Almost all defects are conservative under-claims or stale-down errors rather than inflation — so the published surfaces are broadly honest, but the milestone tiers, the CLAUDE.md "genuine proofs" label, and the vanished-bucket gloss are genuine presented-vs-true gaps that should be fixed. This is a source+report-level verdict, not a kernel #print-axioms re-check.

## Load-bearing interaction (act in this order)

**P3 (provenance scanner bug) must be fixed before P1 (milestone-tier gate) is judged.**
The s677 recount dropped 679 below 700 *because* the scanner mis-bucketed ~55 moved-but-live
proofs as 'vanished'. Re-crediting them lifts the honest count to ~734 (> 700), which would
**legitimately** clear the Lucid-700 tier. So: fix the scanner (P3) -> rerun the recount ->
THEN decide whether the 700/800 tiers are honest or still need a hedge (P1). Fixing P1 first
(hiding the tier) would over-correct for a count that is itself wrong-low.

## Verdict

The headline number **679 done is honest as a count** (679 = 586 genuine + 20 specified + 73 axiom-discharged + 1 vacuous, reconciled across `.proof-kind-summary.json`, `.sorry-db`, and `README.md`). The **586-genuine figure is honest**. The project's own four-bucket honest-count framework is sound and is correctly surfaced on the public README, the dashboard header, both modals, and the It-from-Bit panel — all data-driven and accurate.

The honesty defects are not in the framework but in **stale/mislabeled secondary surfaces**:
- The internal ground-truth file `CLAUDE.md:329` mislabels the full 679 headline as "(genuine proofs, provenance-verified)" — overstating genuine by 93. Two confirmed findings (A1, A6) converge on this single line.
- The **provenance recount** that cut 811→679 is sound in intent but **buggy in execution**: 66 of the 106 "vanished" entries are real, present, sorry-free proofs that merely moved files (A3, medium). The scanner keys provenance to the original recorded path and never searches the tree, so a moved theorem is indistinguishable from a deleted one. This is an *under*-count (real proofs dropped from the headline), not fabrication.
- Two milestone tiers on the dashboard (**Lucid-700 / Building-800**) claim "First 700/800 proofs completed" while the current honest count (679) is below both thresholds — minted monotonically off the pre-recount count (B7, **high**).
- Several stale literals contradict the live source of truth: dashboard timeline `811`/`723 genuine`, mascot `812 genuine`, validation prose `199 experiments` (live is 224), and four docs-drift items (integrity 24-vs-27, six dead YM-charter paths, a renamed Triangle file, a stale 38-axiom figure).
- One glossary entry (`#jacobson-equation-of-state`) self-contradicts a sibling entry, falsely calling a sorry-free s166 proof an "open work-in-progress."

Net: **the framework is honest; the surfaces have drifted.** Most defects are *conservative* (under-claims or stale-down), but the milestone tiers, the CLAUDE.md "genuine proofs" label, and the vanished-bucket gloss are genuine presented-vs-true gaps.

## Track A — Honesty corpus

**A1 — specified / conditional-form.** EXAMINED COMPLETE. All 20 "specified" originals + the 21st were read at source and confirmed genuinely conditional-form (zero false positives); each has a named `_unconditional` companion; counts reconcile across `.conditional-form-report.json`, `.proof-kind-summary.json`, `.sorry-db`. Two findings: (A1-claudemd) CLAUDE.md:329 labels the full 679 as "genuine proofs" — internally inconsistent with the project's own classifier; (A1-neural-companion) `neural_extends_bf_gap_detection_unconditional` is a live sorry-free proof at `NeuralGapDetection.lean:1734` but tagged `proof_kind=stale` because the decl moved file — an under-count tracker miss, not a real gap. The conditional-form disclosure itself is intact.

**A2 — axiom-discharge.** EXAMINED INCOMPLETE (source-level; ~13 of 72 entries read in full, rest sampled). `.axiom-discharge-report.json` (72 findings) read in full; the 73 axiom-discharged are correctly segregated from the 586 genuine. No new confirmed overclaim raised here beyond the A1/A6 CLAUDE.md mislabel that conflates the 73 into "genuine." Transitive kernel dependency (a "genuine" theorem secretly resting on a project axiom) was NOT checked — needs `#print axioms`.

**A3 — stale recount.** EXAMINED COMPLETE. The 811→679 recount excludes 134 stale entries (106 vanished + 23 missing + 5 now-axiom). CONFIRMED medium: 66/106 "vanished" decls still exist as genuine proofs elsewhere in the tree (verified by rebuilding the scanner's exact `DECL_RE` and reading bodies: `hille_yosida_forward` @ `HilleYosida.lean:118`, `SU2_double_covers_SO3` @ `SpecialOrthogonalGroup.lean:2136`). Refinement from re-check: 55/66 lack a present-bucket entry (dropped from 679); 11/66 do have a fresh entry and ARE counted. The bucket is glossed as "math no longer exists as a proof" — false for the majority. Labeling/accounting bug, not fabrication.

**A4 — holographic entropy cone.** EXAMINED COMPLETE. The entire `HolographicEntropyCone.lean` (577 lines) read; the load-bearing math (GHZ-4 reduced entropies, SA/SSA satisfaction, MMI violation, 16-case submodularity) independently re-derived in Python with 0 failures. Module imported by no aggregator (zero headline blast radius). No honesty defect found. Kernel `#print axioms` claim (`[propext, Classical.choice, Quot.sound]`) UNVERIFIED at source level — no `sorry`/`admit`/`native_decide`/`axiom` keyword present, so plausible but not kernel-confirmed.

**A5 — vacuity.** EXAMINED COMPLETE. `.exfalso-vacuous-report.json` (1 finding) and `.statement-validation.json` (12 open, all VALID) read in full; the full trap-shape set grepped across `PhysProof/`. The single flagged vacuous (KolmogorovComplexity) reconciles with `.proof-kind-summary.json` (vacuous:1). No new vacuity overclaim found. Semantic vacuity invisible to syntactic scanners + source reading is out of scope (needs elaboration).

**A6 — headline arithmetic.** EXAMINED COMPLETE. Arithmetic verified: 586+20+73 = 679 = `headline_done` exactly; all 9 buckets sum to 837 = `total_declarations`. Live header is data-driven (`apiStats.done`/`intelData.trust_weighted`, `shell.js:6289,6371`). Two findings: (A6-claudemd) CLAUDE.md:329 tags 679 as "genuine proofs" — the exact done-vs-genuine conflation the framework exists to prevent, in the file loaded as ground truth each session; (A6-stale-literals) three secondary surfaces hardcode 811/812/723-genuine, none feeding the live header.

## Track B — Published surfaces

**B7 — dashboard claims.** EXAMINED COMPLETE (source-level). Live header/trust-bar/derived-chip/session-count all data-driven and accurate. Two confirmed findings: (B7-milestone, **high**) Lucid-700 / Building-800 tiers assert "First 700/800 proofs completed" while live `headline_done=679` < 700 < 800; (B7-experiment-count, medium) phase/pillar prose hardcodes "199 experiments / 193 agreements / 197 pass / 2 fail" while `data/experiment-benchmark.json` and the live validation panel report 224 / 221 pass / 3 fail — same dashboard contradicts itself; direction is conservative (under-count). One UNCERTAIN (B7-narrative-98pct): the "98% of the path to Yang-Mills" idle phrase is misleading wording, but `generateNarrative()` is **dead code with no call site** — latent, not displayed.

**B8 — papers drift.** EXAMINED COMPLETE. The only paper with substantive new campaign content (`validation-as-proof`, commit 7fef93eba) read in full; all 8 `*_matches_derived` theorems verified as genuine measured-value-in-derived-band derivations, sorry-guarded. The s678 `HolographicEntropyCone.lean` confirmed sorry-free AND absent from all 7 paper prose surfaces (no paper drift). Uncommitted `.js` asset diffs are timestamp-only re-bundles. **No overclaim found**; only a soft 1-line bullet under-disclosure. The recent s674-678 campaign introduced no fresh overclaim.

**B9 — glossary.** EXAMINED INCOMPLETE (~20 of 428 entries spot-checked across every foundations section). Two confirmed findings: (B9-jacobson, medium) `#jacobson-equation-of-state` calls `null_determines_tensor` an "open sorry / work-in-progress" — but it is a fully worked sorry-free proof since s166 (`JacobsonDerivation.lean:286`, guarded by `assert_no_sorry`), and a sibling entry `#einstein-from-thermodynamics` correctly says so; the glossary contradicts itself about one Lean object (under-claim + self-contradiction). (B9-selfadjoint, low) `#self-adjoint-operator` says three `IsSelfAdjoint.*` theorems "each carry an assert_no_sorry guard" — they are not in the guard block (`Adjoint.lean:580-582` guards three other decls), though the file is genuinely sorry-free, so a precision slip not an overclaim. Of ~20 spot-checked, jacobson is the only entry whose conclusion materially mismatches source.

**B10 — docs drift.** EXAMINED INCOMPLETE (key always-load docs read in full; not every one of 33 docs line-read). Four confirmed findings: (B10-integrity, medium) CLAUDE.md:204 says `make integrity` runs "24 standalone checks" — Makefile:63/343 and AUDIT-PROTOCOL.md:3,8 all say 27 (and the latter explicitly canonicalizes "22 or 27, never 23"); hand-authored line, `make end` won't self-heal. (B10-ym-charter, medium) six `(extend)` entry-point paths in `YANG-MILLS-CONSTRUCTION.md` are dead — the files exist at different paths; this doc is the cited authority for classifying Mathlib-blocked sorrys. (B10-triangle, low) `TRIANGLE-PATTERN.md` (lines 37, 51, 215) + `PROOF-PATTERNS.md:54` cite the renamed `InformationThermodynamics/Triangle.lean` (now `ThermoTriangle.lean`) — re-check found a 4th site beyond the 3 reported. (B10-axiom-stratification, low) `AUDIT-PROTOCOL.md:42` states "Classifies 38 axioms ... 95/174 nodes" present-tense unqualified, vs live `.axiom-stratification.json` total_axioms=166, nodes=296; sibling rows carry "Session 247:" stamps, this one doesn't.

## Confirmed findings

| id | severity | dimension | claim-vs-truth | recommendation |
|----|----------|-----------|----------------|----------------|
| B7-milestone-700-800-overclaim | **high** | B7 surface | Tiers say "First 700/800 proofs completed"; live `headline_done=679` < 700 < 800 (recount cut 811→679) | Gate the 700/800 tiers behind current `headline_done`, or relabel with a "(pre-recount; current 679)" hedge |
| A3-66-of-106-vanished-are-moved-not-gone | medium | A3 honesty | 66/106 "vanished" decls are present sorry-free proofs that moved files; bucket glossed as "math no longer exists" | Tree-search before bucketing "vanished"; re-credit ~55 dropped relocated proofs; reword CLAUDE.md:330 + commit narrative |
| A6-claudemd-679-mislabeled-genuine | medium | A6 honesty | CLAUDE.md:329 tags 679 as "(genuine proofs)"; 93 of 679 are non-genuine | Fix the AUTO-STATE generator to label 679 = 586 genuine + 20 specified + 73 axiom-discharged, or drop the parenthetical |
| B7-experiment-count-stale-199-vs-224 | medium | B7 surface | Prose says 199 experiments / 197 pass / 2 fail; live JSON + panel say 224 / 221 / 3 — dashboard self-contradicts | Data-drive the prose from `ebStats`, or refresh constants to 224; fix `|| 199` fallback at shell.js:14882 |
| B9-jacobson-stale-conditional | medium | B9 surface | Entry calls `null_determines_tensor` "open sorry/WIP"; it is sorry-free since s166; sibling entry says so | Update `#jacobson-equation-of-state` to match source + sibling; remaining gap is named axiom `VerlindeEntropicGravityHolds.placeholder` |
| B10-claudemd-integrity-24-vs-27 | medium | B10 surface | CLAUDE.md:204 "24 standalone checks"; Makefile + AUDIT-PROTOCOL.md say 27 | Edit CLAUDE.md:204 "24" → "27" |
| B10-ym-charter-dead-extend-paths | medium | B10 surface | Six `(extend)` entry-point paths in YM charter don't exist (files are elsewhere) | Fix the six paths to real locations (FreeField/FockSpace, LieGroup/CompactSimple, Distribution/TemperedDistribution, Axioms/WightmanAxioms, Axioms/OsterwalderSchrader, Constructive/LatticeGaugeTheory) |
| A1-claudemd-genuine-proofs-mislabel | low | A1 honesty | (Same line as A6) CLAUDE.md:329 "genuine proofs" parenthetical on the full 679 | Mirror the README decomposition on CLAUDE.md:329 |
| A1-neural-companion-stale-provenance | low | A1 honesty | Live sorry-free `neural_extends_bf_gap_detection_unconditional` tagged `proof_kind=stale` (decl moved file) | Re-run provenance resolution to match the companion to `NeuralGapDetection.lean`; reclassify genuine |
| A6-stale-811-812-literals | low | A6 surface | Timeline 811/723-genuine, mascot 812-genuine, bundled-data 811 — none feeds live header but contradict it on the same page | Data-drive from the live proof-kind summary, or add "as of session N" stamps (timeline + mascot lack one) |
| B9-selfadjoint-assert-guard-detail | low | B9 surface | Entry says 3 `IsSelfAdjoint.*` theorems "each carry assert_no_sorry"; guards (Adjoint.lean:580-582) cover 3 other decls. File is still sorry-free | Drop the phrase or add the 3 theorems to the guard block; status claim itself is accurate |
| B10-triangle-renamed-deadref | low | B10 surface | Docs cite `InformationThermodynamics/Triangle.lean`; file is `ThermoTriangle.lean` (4 sites: TRIANGLE-PATTERN.md 37/51/215, PROOF-PATTERNS.md 54) | Replace all 4 citations with `ThermoTriangle.lean` |
| B10-audit-protocol-38-axioms | low | B10 surface | AUDIT-PROTOCOL.md:42 "Classifies 38 axioms / 95/174 nodes" unqualified; live is 166 axioms / 296 nodes; also a now-false "no level 5" aside in AXIOM-DISCHARGE-PROTOCOL.md:34 | Add "(session ~213 snapshot)" or update to 166/296; drop the "no level 5" aside |

## Uncertain / unverified

- **B7-narrative-98pct-path-to-yangmills** (medium → likely lower). The idle phrase "X% of the path from BF to Yang-Mills is proved" (`shell.js:14136`) computes `pct` from a sorry-burndown ratio, not progress toward Yang-Mills — and YM is held entirely by `axiom constructive_yang_mills_existence_axiom` (`YangMillsMassGap.lean:361`; :27 "No one knows how to prove it"). The wording IS misleading **in source**. BUT the producing function `generateNarrative()` (`shell.js:14123`) is defined once and **never called** — no call site in `dashboard/src/`, single occurrence in the built bundle (`index.js:17522`), no `window.*` export. So the claim "the dashboard CAN display 98%" is not reproducible: the phrase ships in the bundle but the code path is dormant dead code. → Next loop: confirm dead-code status and either delete `generateNarrative()` or reword the phrase before it is ever wired live. Treat as a latent source-text defect, not a live displayed claim.

## Coverage & honest limits

- **This is a SOURCE + REPORT-level audit, NOT a kernel re-check.** Per the hard constraint (the proof loop owns the build), `lake build`, `make`, and `#print axioms` were NOT run. "Sorry-free" / "axiom-clean" claims rest on `assert_no_sorry` guards + grep/Read of source + the project's own `.sorry-db`/`.proof-kind-summary.json` classifier output — NOT on kernel re-elaboration. A theorem tagged `genuine` could in principle depend transitively on a project axiom; that is invisible without `#print axioms` and was **not checked** (A2 caveat).
- **A2 (axiom-discharge):** ~13 of 72 entries read in full; the remaining ~59 sampled, not opened individually.
- **A3:** 2 of 66 relocated bodies read in full; the other ~64 were name-matched via `DECL_RE`, not diffed statement-for-statement — a relocated decl could in principle carry the same name but a weakened statement (UNVERIFIED for those ~64). The 23 missing-file entries were not audited individually for delete-vs-rename.
- **A4:** the build claims ("8617 jobs clean", `#print axioms = [propext, Classical.choice, Quot.sound]`) are UNVERIFIED at kernel level — no forbidden tactic keyword appears in source, so plausible, not confirmed.
- **A5:** only high-risk syntactic shapes sampled across the 586 genuine bodies; semantic vacuity invisible to both scanners and source reading is out of scope.
- **B7:** ~150 graph NODES were not exhaustively diffed against source (done/sorry consistency checked against the 12-open set + spot-checks); live deployed KV values at physproof.thisness.us were NOT fetched — findings are against the source the loop may deploy.
- **B9:** ~20 of 428 glossary entries spot-checked; the `.plain` analogical-explainer SVG cards were not audited for correctness.
- **B10:** not every one of 33 docs was line-read (ARC-289-299-RETROSPECTIVE.md marked historical, not deep-read). `(new)` charter paths were verified-as-intentionally-absent, not flagged.

## Proposals filed to the queue (this audit)

Filed via `scripts/proposal-queue.py` so they surface in the next briefing's governance capsule. The 12 synth proposals were consolidated to 5 queue entries (dedup + bundling of the low-severity doc/literal drift); the full itemized list is below.

### P1 [L1 | high] Gate or relabel the Lucid-700 / Building-800 milestone tiers (live count is 679 < 700)

shell.js:5890 renders title="First 700 proofs completed" / "First 800 proofs completed" while the current source of truth is headline_done=679 (.proof-kind-summary.json, .sorry-db stats.done, .session-number). The 811→679 drop came from the s2026-06-16 provenance recount excluding 134 stale entries; the tiers were minted monotonically off the pre-recount count with no hedge (docs/milestones/BUILDING-800-DONE.md:5 narrates 800→801). 679 < 700 < 800, so neither tier is honestly reached under the project's own corrected count. Fix: hide/disable the 700/800 tiers until headline_done crosses the threshold, OR relabel '(pre-recount; current honest count 679)'. (verified by adversarial re-check: independently reproduced the verbatim title strings, the 679 source-of-truth, and the 811→679 history in .proof-kind-history.jsonl).

### P2 [L1 | medium] Fix CLAUDE.md AUTO-STATE so the 679 done count is not labeled '(genuine proofs)'

CLAUDE.md:329 reads '- Done: 679 (genuine proofs, provenance-verified)' but .proof-kind-summary.json shows only 586 of the 679 are genuine (20 specified + 73 axiom-discharged = 93 non-genuine). This is the exact done-vs-genuine conflation the project's own framework exists to prevent (README:7), in the file loaded as ground truth each session; README:177/394/527 decompose it correctly. Change the AUTO-STATE generator to 'Done (headline): 679 = 586 genuine + 20 specified + 73 axiom-discharged + 1 vacuous' or drop the '(genuine proofs)' parenthetical. (verified by adversarial re-check: CLAUDE.md:329 and the JSON counts reproduced verbatim; arithmetic 679-586=93=20+73).

### P3 [L2 | medium] Fix the provenance scanner to tree-search before bucketing a decl 'vanished'

scripts/sorry-scan.sh:569,582-589 keys provenance to entry['file'] only and never searches the rest of the tree, so a theorem that moved file is bucketed 'vanished' (glossed at :525 as 'math no longer exists as a proof'). Re-running the scanner's exact DECL_RE over PhysProof/ shows 66/106 'vanished' decls still exist as genuine proofs elsewhere (e.g. hille_yosida_forward @ HilleYosida.lean:118, SU2_double_covers_SO3 @ SpecialOrthogonalGroup.lean:2136); 55/66 lack a present-bucket entry and were dropped from the 679 headline. Add a moved-decl reconciliation pass; re-credit the relocated proofs to 'present'; reword CLAUDE.md:330 + the 974745d98 commit narrative so 'vanished' is not glossed as deletion. Labeling/accounting bug, not fabrication. (verified by adversarial re-check: rebuilt DECL_RE and _norm_decl, reproduced the 66/40 split and read 2 proof bodies in full).

### P4 [L1 | medium] Data-drive (or refresh to 224) the '199 experiments / 197 pass / 2 fail' validation prose

shell.js prose (lines 1183/1263/1343/1345/1347/1367 + fallback || 199 at 14882) hardcodes '199 experiments', a stale per-domain split, and '197 pass / 2 fail' while the authoritative data/experiment-benchmark.json reports 224 experiments / 221 pass / 3 fail, and the same dashboard's live validation panel reads 224 (shell.js:2387/2488/2523/6463 via ebStats.total_experiments). The dashboard contradicts its own data-driven panel. Replace the literals with ebStats values or refresh to 224. Direction is conservative (under-count) but self-contradictory. (verified by adversarial re-check: every prose count and the JSON .stats reproduced exactly; only condensed_matter 27 + other 2 still match).

### P5 [L1 | medium] Correct the #jacobson-equation-of-state glossary entry (proof is sorry-free, not 'open')

glossary.js #jacobson-equation-of-state plain prose calls null_determines_tensor an 'open sorry / honest work-in-progress, not a closed proof', but JacobsonDerivation.lean:286 is a fully worked ~250-line constructive proof (no sorry, guarded by assert_no_sorry at :737, proved s166 commit d9585e5ba), and the sibling entry #einstein-from-thermodynamics (glossary.js:1288-1289) correctly states it is 'genuinely complete'. The glossary contradicts itself about one Lean object. Update the entry to match source + sibling; the one real remaining gap is the named axiom VerlindeEntropicGravityHolds.placeholder. Under-claim, but a real self-contradiction. (verified by adversarial re-check: read the full proof body, grep showed only docstring/comment 'sorry' strings, confirmed the sibling-entry contradiction).

### P6 [L1 | medium] Edit CLAUDE.md:204 '24 standalone checks' → '27' to match Makefile + AUDIT-PROTOCOL.md

CLAUDE.md:204 says 'make integrity runs 24 standalone checks'; Makefile:63 says 'Run ALL 27', Makefile:343 INTEGRITY_CHECKS counts to exactly 27, and AUDIT-PROTOCOL.md:3,8 say 27 and explicitly canonicalize 'use 22 (reported dimensions) or 27 (make integrity targets), never 23'. Two always-load instruction files disagree on a number the latter went out of its way to fix. Line 204 is hand-authored (outside the AUTO-GENERATED block), so make end will not self-heal it. The '22 documented dimensions' half is correct; only '24' is wrong. (verified by adversarial re-check: token-counted INTEGRITY_CHECKS = 27, reproduced all three source numbers).

### P7 [L1 | medium] Fix the six dead (extend) entry-point paths in YANG-MILLS-CONSTRUCTION.md

Six (extend) paths in the always-load YM charter don't exist (ls confirms missing): line 159 Analysis/Distribution/Tempered.lean (real: TemperedDistribution.lean), 290 Algebra/Lie/CompactSimple.lean (real: Algebra/LieGroup/CompactSimple.lean), 359 Physics/Quantum/FockSpace.lean (real: Physics/QFT/FreeField/FockSpace.lean), 387 Physics/QFT/Wightman/Axioms.lean (real: QFT/Axioms/WightmanAxioms.lean), 414 Physics/QFT/OS/Axioms.lean (real: QFT/Axioms/OsterwalderSchrader.lean), 475 Physics/QFT/Lattice/Wilson.lean (no such file; real lattice file QFT/Constructive/LatticeGaugeTheory.lean). The (extend) convention means 'point at a live file' (the 2 resolving (extend) paths confirm). This doc is the cited authority for classifying Mathlib-blocked sorrys, so wrong paths mislead the build queue. Fix paths or re-tag (new). (verified by adversarial re-check: ls confirmed all six missing + real files present; find confirmed no Wilson.lean repo-wide).

### P8 [L2 | low] Re-credit the stale-tagged neural_extends_bf_gap_detection_unconditional companion

.sorry-db marks neural_extends_bf_gap_detection_unconditional status=done/proof_kind=stale/provenance=vanished (under NeuralVerification.lean:1096), but the decl moved to NeuralGapDetection.lean:1734 where it is a complete sorry-free proof (body :1742-1766, guarded by assert_no_sorry at :1773, depends on universal_approximation_certified_unconditional @ NeuralApproximation.lean:5667). Stale entries are excluded from the headline (classify-proof-kind.py:146,275,318), so this genuine closure is invisible to the count. The conditional-form sibling stays correctly proof_kind=specified. Re-run provenance resolution to match the companion to its current file; reclassify genuine. Same root cause as the A3 vanished-bucket bug. (verified by adversarial re-check: read the full proof body, found the single stale db entry, confirmed the moved-decl comment block at NeuralVerification.lean:1113-1131).

### P9 [L1 | low] Stamp or data-drive the stale 811/812/723-genuine dashboard literals

shell.js:16250 timeline ('811 ... 723 genuine + 20 specified + 67 axiom-discharged + 1 vacuous'), shell.js:5881 mascot ('812 genuine, 6,553 declarations across 611 sessions'), and bundled-data.js:470 YM card ('811 theorems done', stamped 'session 574') all overstate the live genuine count (586) by ~137 and contradict the live header (679/586) on the same page. None feeds the live header (which is data-driven at shell.js:6289/6371). Data-drive from the live proof-kind summary, or add 'as of session N' stamps to the timeline + mascot (the bundled-data card already has one). (verified by adversarial re-check: all three literals reproduced verbatim, header data path confirmed data-driven, 723-586=137).

### P10 [L1 | low] Replace the 4 stale 'InformationThermodynamics/Triangle.lean' doc references with 'ThermoTriangle.lean'

TRIANGLE-PATTERN.md:37, :51, :215 and PROOF-PATTERNS.md:54 cite InformationThermodynamics/Triangle.lean, which does not exist (git ls-files shows only ThermoTriangle.lean in that dir); CLAUDE.md:38 correctly uses ThermoTriangle.lean. Re-check found a 4th site (TRIANGLE-PATTERN.md:51) beyond the 3 originally reported. Stale post-rename cross-reference; low severity (does not misrepresent what is proved). (verified by adversarial re-check: ls + git ls-files of the dir, all 4 doc lines reproduced).

### P11 [L1 | low] Date-stamp or update AUDIT-PROTOCOL.md:42 '38 axioms / 95/174 nodes' (live is 166 / 296)

AUDIT-PROTOCOL.md:42 says present-tense, unqualified, 'Classifies 38 axioms ... 95/174 nodes fully trusted', but .axiom-stratification.json (generated 2026-06-20, the live output of that very script) reports total_axioms=166, nodes_total=296, by_level{2:33,3:28,4:104,5:1}. Sibling honest-count rows at :56-59 all carry 'Session 247:' stamps; this row alone reads as current behavior. Add a snapshot qualifier or update to 166/296. Optionally drop the now-false 'no level 5' aside in AXIOM-DISCHARGE-PROTOCOL.md:34 (live by_level has 1 at level 5). (verified by adversarial re-check: line 42 unqualified text + live JSON stats reproduced; level-5 count = 1 confirmed).

### P12 [L1 | low] Fix the precision slip in #self-adjoint-operator glossary entry (assert_no_sorry guard targets)

glossary.js:492 says IsSelfAdjoint.isSymmetric/isClosable/isClosed 'each carrying an assert_no_sorry guard', but Adjoint.lean:580-582 guards UnboundedOperator.adjoint/hellinger_toeplitz/le_adjoint_adjoint instead; the three IsSelfAdjoint theorems (defs at :339/405/446) are not in the guard block. The file IS genuinely sorry-free and axiom-free (grep '\bsorry\b' hits only comments at :142/578), so the proof-status claim holds — only the 'each carrying a guard' detail is wrong. Drop the phrase or add the three theorems to the guard block. Precision slip, not an overclaim. (verified by adversarial re-check: read the guard block lines 580-582 and the theorem defs).

## Uncertain / unverified (next loop should re-check)

- **[medium] B7-dashboard-claims :: B7-narrative-98pct-path-to-yangmills** — Ambient narrative claims '98% of the path from BF to Yang-Mills is proved' from a sorry-burndown ratio, while Yang-Mills itself is held entirely by an unproved axiom

  pct is the open-vs-done sorry burndown ratio, NOT progress toward Yang-Mills. The Yang-Mills target is held entirely by the named axiom constructive_yang_mills_existence_axiom — the dashboard's own It-from-Bit panel (shell.js:2954) and the Lean source say so explicitly: PhysProof/Targets/YangMillsMassGap.lean:27 'This is an unsolved problem in mathematics. No one knows how to prove it.' and the _unconditional companions 'discharge against the explicit Mathlib-debt axiom'. Equating a 98% sorry-burndown with '98% of the path to Yang-Mills' materially overstates progress toward the Clay target.

  _Reason flagged uncertain: uncertain_

## Carry-forward (durable one-liners)

- AUDIT s679: 679-done count is HONEST (586 genuine+20 specified+73 axiom-disch+1 vacuous, reconciled across .proof-kind-summary.json/.sorry-db/README); framework sound, surfaces drifted.
- HIGH: dashboard Lucid-700/Building-800 tiers (shell.js:5890) claim 'First 700/800 proofs completed' but live headline_done=679<700 — gate behind current count or add pre-recount hedge.
- CLAUDE.md:329 mislabels the full 679 as '(genuine proofs)' — 93 are non-genuine; fix the AUTO-STATE generator (A1+A6 converge here).
- Provenance scanner bug: sorry-scan.sh:569 keys on entry['file'] only, never tree-searches — 66/106 'vanished' decls are real sorry-free proofs that moved files (55 dropped from headline). Add moved-decl reconciliation.
- shell.js validation prose hardcodes '199 experiments/197 pass/2 fail' but live data/experiment-benchmark.json + panel say 224/221/3 — same dashboard self-contradicts; fix || 199 fallback at :14882.
- glossary #jacobson-equation-of-state falsely calls null_determines_tensor an 'open sorry' — it's sorry-free since s166 (JacobsonDerivation.lean:286); sibling #einstein-from-thermodynamics is correct.
- Docs drift: CLAUDE.md:204 says integrity=24 (Makefile+AUDIT-PROTOCOL say 27); 6 dead (extend) paths in YANG-MILLS-CONSTRUCTION.md; 4 stale Triangle.lean refs (renamed ThermoTriangle.lean); AUDIT-PROTOCOL.md:42 '38 axioms' vs live 166.
- neural_extends_bf_gap_detection_unconditional tagged stale but is a live sorry-free proof at NeuralGapDetection.lean:1734 (decl moved) — same root cause as vanished-bucket bug; re-credit genuine.
- UNCERTAIN: '98% path to Yang-Mills' phrase (shell.js:14136) is misleading wording but generateNarrative() is DEAD CODE (no call site) — reword or delete before it's ever wired live.
- COVERAGE: source+report-level only, NO lake build / #print axioms run — 'sorry-free'/'axiom-clean'/586-genuine trusted from assert_no_sorry+grep+classifier JSON, not kernel re-checked; transitive axiom deps of 'genuine' theorems unverified.
