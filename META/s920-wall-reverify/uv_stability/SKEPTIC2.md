# s920 SKEPTIC 2: uv_stability (verdict PROVABLE_AS_STATED_DEGENERATE)

Goal: try to refute the first agent's verdict. Probes and outputs are in `skeptic2/`.

## K1 (compiled): the original probe reproduces
`skeptic2/uv_wall_check_rerun.lean` is a byte-for-byte copy of `uv_wall_check.lean`, compiled with
probe.sh. Output is `skeptic2/uv_wall_check_rerun.out`, exit 0, and it matches the original `.out`
line for line. All 12 claimed theorems use only [propext, Classical.choice, Quot.sound], with no
sorryAx. Control: `uv_stability` has [propext, sorryAx, Classical.choice, Quot.sound].

## K2 (reading): no stale olean, no source drift
- `RenormalizationGroup.lean` was last modified 2026-09-18 13:24, at commit 9824fb572 (s905).
  Its olean is from 2026-10-06 17:40, which is newer. The audit module's source is from
  2026-08-19 and its olean is also from 2026-10-06 17:40. So the probe did not read a stale
  upstream olean (memory lake_env_lean_ignores_lakefile_options).
- `git status` shows nothing modified under Constructive/ or in .refused-escapes.json.
- In K3, `#print uv_stability` from the olean shows `fun N _hN _bsp => sorry` with exactly the
  source signature.

## K3 (compiled, independent): provable as stated with ONE fixed map, every real seed
`skeptic2/uv_skeptic2_independent.lean` (exit 0, output in `.out`) is independent of the first
probe in three ways:
1. The statement was extracted with sed from source lines 403-410; only the name was changed.
2. It does not import RenormalizationGroupStatementAudit.
3. It uses a different witness: one fixed map
   `B x := if 0 < x then x/(1+x) else x - 1`, with blockFactor 2, iterated. It is not halving
   and not a per-step map.

Results:
- `inner_every (g : ℝ)` gives the chain existential for every real g.
- `uv_copy` is the extracted statement, proved with its binders unused.
- `copy_type_eq : type_of% @uv_copy = type_of% @uv_stability` holds by `rfl`.
- `uv_stability_as_stated_skeptic2 : type_of% @uv_stability` holds.
- `live_iff_true` shows the live type is equivalent to True.
- `chain_preserves_pos` independently checks the forward half of the claim that the only
  RGStep-level constraint is positivity preservation.

All of these use [propext, Classical.choice, Quot.sound], with no sorryAx.

This is sharper than the verdict: per-step freedom is not even needed, because the iterate of
a single map already works. The `#print`s of RGStep, BlockSpinTransformation and
BalabanStructuralPackage show no hidden field, instance or parameter that the verdict missed.
RGStep has 4 fields and BlockSpin has 4. The package is a Prop structure with 3 opaque fields
indexed by (d, N) only. No Classical.choose appears in any of them.

## K4 (read-only run of the classifier): the recommended move has already been made on the scheduler side
`skeptic2/classifier_readout.txt` is the output of running the project's own
`scripts/_sorry_classify.py:classify` on the live .sorry-db record. It reads:
`classify: statement_finding | is_refused_escape: True | is_fatigued_blocker: False | status: open | proof_kind: open`.
The classifier puts uv_stability in `statement_finding` because it is in the refused-escape
registry (D2, s888, PHYSPROOF_ROADS_RECLASSIFY on by default). `.priority-ranking.json` still
lists it with score 40 and triage `FATIGUED`.

So the verdict's line "Move it from the genuine-open pool to the statement-finding bucket"
describes the current state inaccurately: the classifier already places it there. What is
still true is what the verdict says next. `.sorry-db` has status open and proof_kind open, the
headline "Open: 7" counts it, and the priority ranking scores it as FATIGUED rather than leaving
it out. Whether those surfaces should follow the classifier is an owner decision, and the
verdict does defer it. This finding corrects the reclassification wording only. It does not
affect the statement verdict.

## K5 (reading): the registration and stale-prose claims check out
- .refused-escapes.json entry: decl uv_stability, shape geometric-coupling-sequence,
  refused_since 852, source_comment_line 412, reverified 904. Line 412 is the live
  `-- DO NOT CLOSE (s852 ...)` line. The note says the rate clause was "REJECTED at s856; no
  repair is currently proposed". This matches the verdict.
- (a) The `BalabanStructuralPackage` docstring at :341-344 does say "IF these three Balaban
  ingredients hold, THEN UV stability follows". This is stale, as the verdict says.
- (b) The DIFFICULTY note at :444-450 does say "Hard (~200 lines) ... once the bsp ingredients
  carry real content". This is stale, because the conclusion is equivalent to True whatever the
  package contains (K3).
- (c) The .sorry-db strategy is the truncated fragment "This is Balaban's main result,
  summarized as:", and blocked_by is [cluster_expansion, thermo_limit]. Both confirmed.
- (d) The memory note project_uv_stability_statement_bug still says "Repair = a rate-bound
  clause ... prop-2026-08-19-003, awaiting Mischa". This is stale: s856 rejected it.
- Small precision point: "no RG map exists, grep finds only prose" is slightly loose. There are
  two defined `BlockSpinTransformation 4` terms, `halvingBlockSpin` and `oneLoopBlockSpin`, in
  RenormalizationGroupStatementAudit.lean. Both are hand-written gaming witnesses, and neither
  is derived from the Wilson action. No Wilson-action block-spin map exists. Grep finds
  `BlockSpinTransformation`, `RGStep` and `BalabanStructuralPackage` only in the two RG files.
  This does not change the verdict.

## Conclusion: NOT REFUTED
The core verdict, PROVABLE_AS_STATED_DEGENERATE with the live type equivalent to True, is
upheld by two compiled probes. One is a re-run. The other is independent: the statement was
extracted mechanically, the audit import is dropped, and it uses a different single-map
witness. No missed field, instance or hypothesis changes it.
- The conclusion is closed in N, _hN and _bsp.
- The RGStep and BlockSpin layer constrains nothing beyond positivity preservation.
- Even one fixed map works for every real seed.

The proof covers only the degenerate reading. Landing it is the registered refused escape.

Correction to the reclassification (K4): uv_stability already classifies as
`statement_finding` in `_sorry_classify.py`, through refused-escape membership. The remaining
inconsistency is between that classifier and the headline open count, .sorry-db status and
proof_kind, and the priority ranking's FATIGUED score. How to resolve it is an owner decision.

Minor precision point (K5): two gaming-witness `BlockSpinTransformation` defs exist, but no
Wilson-action map does.

UNCHECKED: the rung-3 restatement, because its objects do not exist; and whether the opaque
package fields can be inhabited, which does not matter for the verdict.
