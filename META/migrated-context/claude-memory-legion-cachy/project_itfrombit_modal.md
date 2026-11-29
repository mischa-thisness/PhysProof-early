---
name: project_itfrombit_modal
description: "s589 — It-from-Bit \"Living Proof\" dashboard modal rebuilt data-driven + honesty-tagged; source-verified overclaim facts the old copy got wrong"
metadata: 
  node_type: memory
  type: project
  originSessionId: 54b1f1c9-c935-45a9-8eef-cc559a25a6fc
---

The dashboard **"It from Bit" tooltip** (header trigger `itfrombit-trigger`, shell.js)
was rebuilt s589 (deployed live) from 4 static prose metaphors into a data-driven,
honesty-tagged panel. `buildItFromBitContent()` fills `#itfrombit-content` on open,
reading `appData.universeMetrics.{spectral,energy}` + `intelData.proof_kind` (lazy via
`loadIntelData()`), wiring live λ₂ / S_vN / Landauer numbers. Every line carries an
epistemic tag: **LITERAL / ANALOGY / OPEN / LIVE**. CSS lives in animations.js
(`.ifb-tag/.ifb-claim/.ifb-legend/.ifb-cliff/.ifb-foot`). SVG recolored by honesty
(BF-detector green / Spectral-Bridge amber / Yang-Mills red).

**Source-verified honesty findings — the OLD copy overclaimed; do NOT reintroduce:**
- `landauer_bridge` (DigitalPhysicsBootstrap.lean:454) proves ONLY `0 < n·T·ln2`
  (its body is `landauerBound_pos`). NO Bekenstein term, NO `lake build` claim.
  `landauerBekensteinConsistent` (BekensteinBound.lean:281) is an UNPROVED def, never
  instantiated. The old claim 4 ("type-checking IS bounded by Bekenstein, content of
  landauer_bridge") was a triple overclaim.
- `it_from_bit` (ItFromBit.lean:328): no DIRECT sorry but `#print axioms` carries a
  transitive `sorryAx` via `bfGap_on_bytes` (bitmap `native_decide`). `assert_no_sorry`
  only checks direct sorrys. So NOT "zero sorrys, zero axioms" — glossary #it-from-bit +
  #bootstrap **overclaim FIXED s605** (now say "no direct sorry, one transitive sorryAx").
- Yang-Mills mass gap is OPEN, held entirely by axiom
  `constructive_yang_mills_existence_axiom` (YangMillsMassGap.lean:356);
  `yang_mills_existence_and_mass_gap` is conditional-form (in .conditional-form-report).
- `kernel_simulable_by_bf` = constant 2-instruction stub, not real kernel simulation.
- `reductionPhysicsCorrespondence` maps β/δ/ι/ζ/η to physics STRINGS;
  `all_reductions_are_physical` proves only `.length > 0`.

Shared-index gotcha during this work: a concurrent autonomous proof-loop was running
main (s588→605+, owns the heartbeat cadence). Used `git commit --only <paths>` to commit
my 2 dashboard files without sweeping its staged work. See [[project_concurrent_committer_main]],
[[feedback_dashboard]], [[project_wheeler_subtree]].

## Former index line (preserved verbatim at the s646 trim)

- [project_itfrombit_modal.md](project_itfrombit_modal.md) — **s589** — It-from-Bit "Living Proof" dashboard modal rebuilt data-driven + honesty-tagged (LITERAL/ANALOGY/OPEN/LIVE); source-verified the OLD copy overclaimed (landauer_bridge proves only 0<n·T·ln2 not Bekenstein; it_from_bit has a transitive sorryAx; YM held by constructive_yang_mills_existence_axiom; glossary #it-from-bit + #bootstrap overclaim FIXED s605)
