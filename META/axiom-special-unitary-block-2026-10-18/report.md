# Native SU(n) block stabilizer construction

Author: Codex special unitary block worker. Investigation: axiom-special-unitary-block-2026-10-18. No session assigned; no global lifecycle or publication performed.

## Delivered mathematics

`PhysProof.SpecialUnitaryBlock.SU n` is Mathlib's native `Matrix.specialUnitaryGroup (Fin n) ℂ`. `embed n` is the monoid homomorphism with matrix `diag(1,B)`. Entrywise multiplication and conjugate transpose commute with the block constructor; Laplace expansion proves its determinant equals `det B`. The embedding is injective for every natural n, including zero.

`stabilizerSubgroup n` has the exact predicate `∀ i, U.val i 0 = if i = 0 then 1 else 0`. Unitarity forces the corresponding first row. The inverse extracts the lower principal block; the unitary equations and determinant-one property are inherited by that block. `equivStabilizer n : SU n ≃ₜ Stabilizer n` proves both inverse identities and both continuities, and respects multiplication. Native continuous multiplication, continuous inversion, and topological group instances are exported.

The nontrivial control uses `negativeIdentityTwo = -I₂`. Its image `diag(1,-1,-1)` is proved different from the identity, with the leading and lower diagonal entries checked and the extraction round-trip instantiated. This detects collapsing the lower block or replacing the embedding with a constant.

## Scope and dependency honesty

Only the new source module and this investigation's META directory are owned. Existing statements and model constructors are unchanged. The module imports Mathlib and the project's assertion utility only, so it introduces no import cycle through `MatrixLieGroup.lean`. Its guarded declarations depend only on Lean's allowed standard axioms (`propext`, `Classical.choice`, `Quot.sound`), with no `sorryAx` or project axiom. This is a concrete supporting construction for the parent's SU(n) induction; it does not itself claim that `su_n_simply_connected_axiom` has been retired.

## Validation and handoff

Wrapper target: `bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitaryBlock`. Worker environment has `LAKE_NO_EMIT=1` and no `PHYSPROOF_SESSION_ID`. The private writable `.lake` was prepared by `scripts/setup-worktree.sh`; actual target compiler paths point into this worktree. Cached replay messages in full logs can contain historical paths and do not indicate writes to those checkouts.

All failed iteration logs are retained. Build 01 caught predicate and determinant reducibility plus a Fin equality normalization. Build 02 isolated the remaining determinant predicate unfolding. Build 03 validated the complete core but exposed concrete regression normalization issues. Build 04 passed with one flexible-tactic linter warning in the concrete witness; build 05 passed without source warnings after its explicit rewrite replacement (1989 jobs). The final source hash and exact results are in validation.json. Full combined integration and clean kernel replay remain the integrator's separate responsibility.

## Earlier read-only Physics opportunity findings

The requested physics sweep found no honest immediate exact-statement retirement outside the concurrent and explicitly excluded lanes. In particular, `ElitzurTheoremHolds.placeholder` is opaque and its prose claim about every gauge-noninvariant observable is too broad: existing `WilsonOpenPathSelection` supplies the noninvariant observable `1 + openPathTrace` with expectation one. A useful stronger foundation would prove compact local Haar averaging preserves the Wilson expectation, and hence zero local Haar average implies zero expectation, using `WilsonTorusGaugeMeasure.integral_siteGauge` and Fubini. That would require an explicitly repaired formal specification before replacing the opaque placeholder.

Page-Wootters already has substantial normalized finite-model conditioning and exact Schrödinger derivative results, but these do not prove the opaque cosmological placeholder. The CPT reconstruction axiom additionally requires an antiunitary preserving the arbitrary common operator domain; the present Wightman interface lacks the needed generated-domain/cyclicity link. The Spin(10) axioms require an actual group/representation construction. Existing owner-kept degenerate models and paused OS quotient work were excluded. These findings explain the redirect to the concrete SU(n) construction instead of relabeling such results as axiom retirement.
