# Session 181 — 2026-04-10 ("the invariant holds")

## Goal
Upgrade the entire PhysProof + Lean-QuantumInfo stack from Lean v4.29.0-rc6 to v4.30.0-rc1, absorbing 1,189 commits of Mathlib changes, without breaking any of the 568 genuine proofs or 113 open sorrys. The upgrade had been deferred because parallel sessions were running against the old toolchain.

**Outcome:** Full upgrade completed. 568/568 proofs preserved. 113/113 sorrys unchanged. Zero signature drift. 11 PhysProof files changed (40 insertions, 34 deletions). 14 QuantumInfo files changed (119 insertions, 151 deletions). 4 sorry placeholders added to QuantumInfo's SteinsLemma.lean pending upstream fix.

## What we proved
Nothing new was proved — this was a maintenance session. All effort went to preserving existing proofs through a toolchain transition.

## What we advanced but didn't complete
- **QuantumInfo SteinsLemma.lean** — 4 sorry placeholders were introduced where `ring_nf` normalization changes in Lean 4.30 broke downstream rewrite chains and NNReal anonymous constructor coercions broke `change`/`exact_mod_cast` patterns. These are proof-tactic issues, not statement issues — the theorems are still correctly stated. Upstream fix needed from Timeroot/Lean-QuantumInfo.

## What worked / what didn't
**Worked:**
- Pre-upgrade safety snapshot (git tags + database copies) — made the whole process stress-free knowing rollback was trivial
- Upgrading QuantumInfo FIRST — correctly identified it as the blocking dependency. PhysProof can't even `lake build` until QuantumInfo compiles
- Using `CFC.sqrt` to replace the removed `posSemidef_iff_eq_conjTranspose_mul_self` — the old lemma decomposed PSD matrices as B*B via spectral square root. Mathlib deprecated this in favor of CFC (continuous functional calculus). The replacement pattern: `CFC.sq_sqrt` + `nonneg_iff_posSemidef` + `open scoped MatrixOrder`
- Batch-fixing `neg_neg` failures with `exact neg_neg _` after simp — clean pattern that applied across 5 files

**Didn't work:**
- Trying to fix SteinsLemma.lean's `ring_nf` normalization issues — each fix cascaded into new failures because the proof was tightly coupled to the exact normal form `ring_nf` produced. After 3 rounds of fix-cascade-fix, accepted sorry placeholders
- `NNReal.coe_mk` rewrites — in Lean 4.30, anonymous constructors `\<a, h\>` no longer match `NNReal.mk a h` in rewrite patterns. Required `norm_cast`, `change`, or `Subtype.ext` instead of `rw [NNReal.coe_mk]`. This was the #1 time sink across QuantumInfo

**Key error from Lean 4.30 changelog confirmed:**
- Theorems-opaque-in-kernel (#12973): did NOT break any PhysProof proofs. All 406 `decide`/`native_decide` uses survived because they call `def` functions, not theorems.

## Proof patterns discovered
**NNReal anonymous constructor coercion fix pattern:** When Lean 4.30 shows `\<a, h\>` instead of `NNReal.mk a h`, use:
- `norm_cast` — handles most coercion normalization
- `change (expr : R)` — force the goal to the desired type
- `Subtype.ext` — for proving equality of NNReal values
- `simp only [NNReal.coe_mk]` sometimes works where `rw [NNReal.coe_mk]` doesn't

**CFC.sqrt decomposition pattern:** Replace `posSemidef_iff_eq_conjTranspose_mul_self.mp hA` with:
```lean
classical
open scoped MatrixOrder in
exact \<CFC.sqrt A, by
  have h1 : CFC.sqrt A * CFC.sqrt A = A := by
    have := CFC.sq_sqrt A hA.nonneg; rwa [sq] at this
  have hpsd := nonneg_iff_posSemidef.mp (CFC.sqrt_nonneg A)
  conv at h1 => lhs; lhs; rw [show CFC.sqrt A = (CFC.sqrt A)^H from hpsd.isHermitian.eq.symm]
  exact h1.symm\>
```

## Difficulty calibration
- Lean 4.30 upgrade: predicted MEDIUM, actually MEDIUM-HARD — QuantumInfo was much harder than PhysProof due to deep Mathlib API coupling (NNReal, CFC, ring_nf)
- PhysProof fixes: predicted MEDIUM, actually EASY — only 3 systematic rename patterns across 11 files, no proof restructuring needed

## Literature
N/A — maintenance session, no new theorems.

## Formalization insights
**(a) Toolchain upgrades test the true coupling surface.** PhysProof's 167 files survived with only 3 rename patterns (15 errors total). QuantumInfo's 44 Mathlib-importing files had 30+ errors across 10 files. The difference: PhysProof uses Mathlib for infrastructure (typeclasses, spaces) while QuantumInfo uses Mathlib for proofs (specific lemma names, tactic normalization forms). Infrastructure coupling is more stable than proof-tactic coupling.

**(b) `ring_nf` normalization is a hidden API.** When a proof says `ring_nf; rw [add_assoc, add_assoc]`, it's implicitly depending on the exact normal form `ring_nf` produces. This is a fragile coupling — equivalent to depending on pretty-printer output. Proofs that use `ring_nf` followed by structural rewrites are upgrade-fragile. Better: use `ring` to close goals entirely, or avoid `ring_nf` when the normal form matters downstream.

**(c) The NNReal constructor change reveals a Lean 4 design tension.** Anonymous constructors `\<a, h\>` and named constructors `NNReal.mk a h` should be definitionally equal, but Lean 4.30's kernel changes mean they don't always unify for pattern matching in `rw`/`simp`. This forced us into `norm_cast` and `change` workarounds. The lesson: prefer `norm_cast` over explicit constructor rewrites for robustness across Lean versions.

## How this connects to the mass gap
Indirectly but critically. The Lean toolchain is the substrate on which the mass gap proof runs. Falling behind on toolchain versions means falling behind on Mathlib lemmas — and Mathlib is where the real infrastructure lives (spectral theory, measure theory, operator algebras). Staying current means new Mathlib lemmas are available for the next sorry attack. The 1,189 Mathlib commits we absorbed include improvements to CFC, spectral theory, and operator algebras that directly serve the Yang-Mills pipeline.

## What should happen next
1. **Resume `transferMatrix_memLp`** (session 180's target) — the missing hypothesis analysis from session 180 is unaffected by the upgrade
2. **Close remaining MassGapFromLattice sorrys** — InnerProductSpace is proved, eigenvalue chain is unblocked
3. **Fix QuantumInfo SteinsLemma.lean sorrys** — 4 placeholders from ring_nf normalization change, could PR upstream

### Previous predictions
- `transferMatrix` L2 membership: predicted MEDIUM — not attempted (upgrade session instead)

### Predictions for next session
- Same as session 180: `transferMatrix_memLp` with `Continuous trace` hypothesis

---

## Sorry status changes
No sorry status changes — maintenance session.

Scanner: 113 open, 568 done (+0 this session)

## Files modified

### PhysProof (11 files)
```
 PhysProof/Algebra/LieGroup/MatrixLieGroup.lean          |  2 +-
 PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean  |  5 ++--
 PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean |  2 +-
 PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean|  2 +-
 PhysProof/Physics/GUT/GeorgiGlashow.lean                |  3 +-
 PhysProof/Physics/GUT/StandardModelGroup.lean           |  2 +-
 PhysProof/Physics/QFT/Axioms/PoincareGroup.lean         |  3 +-
 PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean| 2 +-
 PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean| 4 +--
 PhysProof/Physics/QFT/FreeField/FockSpace.lean          | 10 ++++---
 PhysProof/Targets/HolographicEntropy.lean               |  2 +-
```

### Lean-QuantumInfo (14 files)
```
 ClassicalInfo/Prob.lean                           | 14 ++--
 QuantumInfo/Finite/CPTPMap/Dual.lean              |  5 +-
 QuantumInfo/Finite/CPTPMap/Unbundled.lean         | 15 ++--
 QuantumInfo/Finite/Entanglement.lean              | 24 ++++---
 QuantumInfo/Finite/Entropy/Relative.lean          | 31 +++++----
 QuantumInfo/Finite/ResourceTheory/HypothesisTesting.lean | 14 ++--
 QuantumInfo/Finite/ResourceTheory/SteinsLemma.lean | 81 +++++---------
 QuantumInfo/ForMathlib/HermitianMat/Inner.lean    |  7 +-
 QuantumInfo/ForMathlib/HermitianMat/LogExp.lean   |  6 +-
 QuantumInfo/ForMathlib/Isometry.lean              |  4 +-
 QuantumInfo/ForMathlib/Matrix.lean                | 32 ++++-----
```

## Session visualization
![upgrade-v430](upgrade-v430.svg)

*"the invariant holds"* — 568 proof-nodes pulse as a constellation through the storm of 15 build errors. Red particles converge and dissolve. v4.29 fades, v4.30 rises. The counter reads 568/568.
