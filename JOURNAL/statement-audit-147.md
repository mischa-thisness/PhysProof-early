# Statement Audit — Session 147

> *"The most intelligent thing you can do before proving a theorem is verify the theorem is worth proving."*

## Methodology

Session 141 discovered that 8.6% (3/35) of targeted sorry statements were **provably false**. This audit extends that analysis to all 125 open sorrys, reading ~80 declarations and their type signatures against cited references, mathematical consistency, and counterexample search.

**Known false statements (sessions 141-147, already cataloged):**
- `isNonGaussian_implies_isNontrivial` — 1-dim counterexample
- `massGap_equivalence` — unrelated params, no Wick rotation link
- `norm_sq_stepApprox_diff_le` — RHS only covers annular term
- `scan_loop_step_invariant` — same pre/post BFState (fixed session 147)

## New Findings

### FALSE: `constructSpectralPVM_domain_eq`

**File:** `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:611`
**Severity:** FALSE — structural contradiction

The theorem claims D(T) = D(∫ λ dE_T(λ)) for unbounded self-adjoint T via the bounded transform. Analysis reveals: since |ψ(t)| < 1 (where ψ = invBoundedTransformFun), the pushforward PVM concentrates mass into k = -1, 0 bands. This makes integralBounded(tfc(id, n)) give bounded projections for ALL x ∈ H, implying D(integralUnbounded E_T id) = H. But D(T) ≠ H for unbounded T — **contradiction**.

The code comment (session 095 analysis) explicitly flags: "the forward direction (D(T) ⊆ H) is trivially true but vacuous."

**Fix:** Restructure integralBounded/integralUnbounded to use finer spectral partitions that don't collapse the integer grid. The bounded transform maps σ(T) into (-1, 1) via t ↦ t/√(1+t²), so the inverse map should be used to pull back the PVM from (-1,1) to ℝ, not the integer-grid stepApprox.

### IMPRECISE: `bit_implies_it`

**File:** `PhysProof/Targets/ItFromBitBridge.lean:251`
**Severity:** IMPRECISE — hypothesis insufficient for conclusion

The converse of the It-from-Bit bridge: "if all finite approximations show a gap, then the continuous operator has a mass gap." The hypothesis only rules out integers in σ(T) via FiniteSpectrum (which uses ℕ), but doesn't test non-integer spectral values. Two blockers:

1. `FiniteSpectrum` = `List ℕ`, so rational/real spectral densities go untested
2. `FiniteSpectrumHasGap` on naturals doesn't imply continuous `HasMassGap`

The code itself notes: "Nat embeddings don't test non-integer spectral values."

**Fix:** Either change FiniteSpectrum to `List ℚ` with rational embedding (allows ℚ-density arguments), or add explicit spectrum-PVM support hypothesis connecting the discrete approximation to the continuous measure.

### ENCODING: `schwingerDysonCondition`

**File:** `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:609`
**Severity:** ENCODING — bare sorry Prop, no mathematical content

Defined as `sorry : Prop` with a docstring explaining what SHOULD be there (the Schwinger-Dyson distributional equation D_x W_2(x,y) = -iδ(x-y)), but the Lean encoding is vacuous. Every theorem using this condition is vacuously true.

**Fix:** Implement using OperatorValuedDistribution infrastructure, or restructure as a structure field with actual content.

### ENCODING: `wightmanFunction` (pointwise kernel)

**File:** `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:714`
**Severity:** ENCODING — sorry'd definition body

Returns a function from spacetime to ℂ but has NO mathematical content — the body is `sorry`. The comment correctly notes this requires the Schwartz nuclear theorem. Downstream theorems using it are vacuous.

**Fix:** Defer to nuclear theorem infrastructure, or provide distributional kernel via delta-function machinery.

### ENCODING: `HasDynkinType` + `compact_simple_classification`

**File:** `PhysProof/Algebra/LieGroup/CompactSimple.lean:521, 538`
**Severity:** ENCODING — bare sorry Prop in classification predicate

`HasDynkinType` is `sorry : Prop` — the Lie group classification predicate has no definition. Downstream theorems use `Classical.choose` to extract a Dynkin type from the unproven existence, making those definitions vacuously dependent on `sorryAx`.

**Fix:** Implement root system classification, or restructure to avoid sorry'd Prop in definitions.

### ENCODING: `fieldStrength_gauge_covariant`

**File:** `PhysProof/Physics/Classical/YangMillsClassical.lean:291`
**Severity:** ENCODING — missing hypothesis

The proof strategy relies on the Maurer-Cartan equation for `gaugeDeriv`, but the theorem statement has NO hypothesis constraining `gaugeDeriv` to satisfy this equation. The statement is type-complete but mathematically incomplete.

**Fix:** Add hypothesis `(hMC : MaurerCartanEq gaugeDeriv gauge)` or define `gaugeDeriv` as a term with the MC equation built in.

### CRITICAL BLOCKER: Scalar PVM Measure Infrastructure

**Files:** `SpectralMeasure.lean:752, 2862, 2876`
**Affected:** `stepApprox_convergence`, `integralDomain_dense`, `cauchySeq_truncIntegrals`
**Severity:** CRITICAL INFRASTRUCTURE — all 3 share the same blocker

All three sorrys explicitly flag the same missing infrastructure: constructing the scalar measure μ_x(S) = ‖E(S)x‖² as a `MeasureTheory.Measure ℝ`. Without this, the spectral integral for non-continuous functions is built on sand. This is the single most impactful infrastructure gap — it blocks 6+ downstream theorems in SpectralTheorem.lean.

**Fix:** Implement scalar PVM measure construction as a dedicated project. This is not a proof problem — it's a definition problem that requires bridging PVM structure to Mathlib's measure theory.

### SUSPICIOUS: `sun_simple` + `son_simple`

**File:** `PhysProof/Algebra/LieGroup/CompactSimple.lean:3352, 3437`
**Severity:** SUSPICIOUS — strategy sound but infrastructure missing

Both claim simplicity via "block embedding" (SU(2) ↪ SU(n)). The code notes missing infrastructure: block embedding as continuous group homomorphism + proof that SU(2)_ij blocks generate SU(n). Strategy is standard (textbook), but formalization requires substantial development.

**Not false, but high risk of implementation-level bugs.** Prioritize after scalar measure infrastructure.

## Summary

| Severity | Count | Impact |
|----------|-------|--------|
| FALSE | 1 new (constructSpectralPVM_domain_eq) | Blocks spectral theorem |
| IMPRECISE | 1 (bit_implies_it) | Weakens bootstrap converse |
| ENCODING | 4 (sorry'd Prop defs, missing hyp) | Cascade risk |
| CRITICAL BLOCKER | 3 (scalar measure infra) | Blocks 6+ theorems |
| SUSPICIOUS | 2 (Lie simplicity) | Strategy risk |
| **Total new** | **11** | |

**Combined with session 141 (4 known):** 15 problematic statements out of 125 open sorrys = **12% problem rate**.

This is higher than the 8.6% from session 141, likely because the remaining sorrys are harder (all easy/trivial sorrys have been proved) and harder statements are more likely to have subtle issues.

## Recommendations

1. **Do not assign agents to** `constructSpectralPVM_domain_eq` — it is false as stated
2. **Scalar PVM measure infrastructure** should be the #1 priority — it unblocks 6+ theorems
3. **Statement validation** (5 min counterexample search) should precede every proof assignment
4. The **encoding issues** (sorry'd Prop defs) should be tracked separately from proof sorrys — they inflate the sorry count without being provable
