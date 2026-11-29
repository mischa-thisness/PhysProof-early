---
name: project_spectral_stage1a_rmk_2026_07_26
description: "s738 autonomous-loop track — Stage 1a of the spectral general-case program LANDED (RMK diagonal-measure engine, sorry-free axiom-clean); reusable patterns + the session-738 concurrency collision handling"
metadata: 
  node_type: memory
  type: project
  originSessionId: ba87eed0-bbf1-4061-b6ce-6368322b3a64
  modified: 2026-07-26T21:11:29.656Z
---

**s738 (2026-07-26, autonomous-loop track)** — Stage 1a of the spectral
general-case program LANDED:
`PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean` (475 code LOC,
sorry-free, axiom-clean = propext/Classical.choice/Quot.sound only) + 4 bundle
lemmas in PVMBridge (`cfcApply_smul/congr/zero/one`). Commit `fde959dae`
(code) + `54ea06574` (journal+SVG). This is the **diagonal-measure engine
layer** of Stage 1: `diagMeasure T v` (= `RealRMK.rieszMeasure` of
`f ↦ Re⟨v,f(T)v⟩`), `diagMeasure_integral`/`_univ`(=‖v‖²)/finiteness/support,
the uniqueness `engine_eq`/`engine_add`, re/im polarization pairs, and the
diagonal measure laws (parallelogram, |c|²-smul, real-homog). 12 assert_no_sorry.

**Next = Stage 1 session 2 (the actual supersession):** form `B_S(x,y)` =
polarization of the four `μ_·(S)` → sesquilinear (JvN from parallelogram +
homog from smul/real-homog) → `E(S)` via
`InnerProductSpace.continuousLinearMapOfBilin` (Lax-Milgram, probe-validated) →
orthogonal-projection + multiplicativity (`cfc_mul` through engine) +
σ-additivity → strong tie `‖(S_n−T)x‖²=∫(s_n−t)²dμ_x ≤ 4⁻ⁿ‖x‖²` → deliver
`boundedBorelPVM_tie` in the `spectralPVM_exists_axiom` statement shape (with
bank §7 positive/negative `assert_uses_axiom_matching` controls).

**Why:** supersedes the existence half of `spectralPVM_exists_axiom` (not
provable in ZFC / false-under-CH at the all-sets grade, s733/s736 recon) with a
genuine theorem at Borel grade — mechanically the trust-factor repair for the
Clay apex (yang_mills_existence/OS_reconstruction/cpt_theorem all thread the
all-sets spectral axiom family). See [[project_spectral_stage0_borelpvm_2026_07_23]].

**How to apply — reusable patterns (proven this session):**
- **Diagonal-measure-via-RMK:** bundle `f↦Re⟨v,f(T)v⟩` as `PositiveLinearMap.mk₀`
  (positivity = the √f·√f trick: `f=√f·√f` via `cfc_mul` ⇒ sandwich = `‖·‖²≥0`,
  NO operator-order/StarOrderedRing instances) → `RealRMK.rieszMeasure` →
  `integral_rieszMeasure` gives the representation. Finite Borel measures on ℝ
  are `Regular` by instance (free).
- **2-vs-2 signed uniqueness engine:** signed `μ₁−μ₂=ρ₁−ρ₂` is unprovable
  directly (measures aren't a group); the additive `μ₁+ρ₂=ρ₁+μ₂` IS, via
  `Measure.ext_of_integral_eq_on_compactlySupported` (Mathlib, was thought
  hand-build in the bank — FREE). `toReal` corollary recovers set-wise signed
  identity. Every measure law used it.
- **Bundle-lemma-in-declaring-file (H5-class trap):** raw `cfc_smul/one/congr/
  const_zero` fail to synthesize `ContinuousFunctionalCalculus ℝ (H→L[ℂ]H)
  IsSelfAdjoint` in a downstream file EVEN WITH concrete predicate — the
  instance resolves only where `CStarAlgebra (H→L[ℂ]H)` is *declared*
  (PVMBridge). Fix: wrap the raw lemma as a bundled lemma IN that file, route
  callers through the wrapper. `cfcApply`'s own def works downstream because it
  bakes the instance in at PVMBridge compile time.
- **IsScalarTower ℝ ℂ H is NOT global** (the s696 gotcha, re-bitten): `t•w` real
  scalar needs `instance : IsScalarTower ℝ ℂ H := IsScalarTower.complexToReal`
  (Semigroup.lean idiom) to relate to `(↑t:ℂ)•w`.
- **Support control:** Urysohn `exists_continuousMap_one_of_isCompact_subset_isOpen`
  cutoff + inner regularity `IsOpen.exists_lt_isCompact` + `rieszMeasure_le_of_eq_one`
  / `le_rieszMeasure_tsupport_subset`; off-spectrum plateaus killed by
  `cfcApply_congr` to 0.

**Pricing test (bank §6):** ~503 code LOC this session for the diagonal layer,
tracking the **(ii) archaeology column** at the Stage-1 mid-point. Risk-KIND
prediction held a **3rd time**: both walls interface-kind (IsScalarTower + CFC
instance context), ZERO measure-theory walls. The drawer (Mathlib RMK) was
richer than the recon banked (engine was free). See [[feedback_effort_protocol]].

**CONCURRENCY (s714 precedent, re-lived):** session 738 collided with a LIVE
user-*directed* all-papers-accuracy-audit instance that owns `session-738.md`,
heartbeats 461-462, and the session lifecycle. Its waves interleave cleanly with
my Stage-1a (`fde959dae` between their wave-2 and wave-3). **Checkpoint, don't
clobber:** filed my journal+SVG under `session-738-spectral-stage1a.*` (distinct
name, AUTONOMY inv #7 preserves theirs), did NOT run `session-loop.sh resume`
(would collide with their lifecycle + monotonic heartbeat gate), did NOT write a
competing heartbeat (they were actively grabbing 461→462). Verified my module
builds at their HEAD (their "23 axiom names excised" wave 3 didn't touch my
deps). See [[project_concurrent_committer_main]], [[feedback_worktree_merge_code_loss]].
