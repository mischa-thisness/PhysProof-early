/-
# The two bounded Borel calculi are one operator

PhysProof built the bounded Borel functional calculus of a projection-valued measure
**twice**, on two development lines that ran in parallel and never met:

* `pvmBorelOp` (`SpectralMeasure.lean`, session 902) — the adjoint of the operator
  `InnerProductSpace.continuousLinearMapOfBilin` produces from the sesquilinear form
  `offDiagSesq E f`. Built on the main line as the axiom-free successor to the
  kernel-refuted `integralBounded`, and carrying the analytic results: the sharp norm
  bound, multiplicativity (`pvmBorelOp_mul`), the indicator calculus, and the bridge to
  `integralBoundedContinuous` for continuous symbols.

* `offDiagOp` (`OffDiagOperator.lean`) — `continuousLinearMapOfBilin` applied directly to
  the form of the *conjugate* symbol. Built on the other line, and carrying the algebraic
  results: additivity, scalar homogeneity, the indicator value, the general adjoint
  formula `(T_f)* = T_{conj f}`, and self-adjointness for real symbols.

Both are total on bounded measurable symbols; both are pure kernel; and the s905 merge
recorded, in the ledger of road-2026-08-26-001, that "no theorem in either line relates
them". Three road units stayed open for that reason, priced at ~120, ~200 and ~300 lines
of re-proof.

They do not need re-proving. Each construction is characterised by the SAME identity —

  `⟪x, T y⟫ = offDiagIntegral E f x y`

(`offDiagOp_inner` and `inner_pvmBorelOp`, stated in exactly those words) — and
`eq_offDiagOp_of_inner` already proves that identity determines the operator. So the
identification is one application of a uniqueness lemma, and every theorem on either
line transfers.

This module is where the two lines meet. It exists as a separate file because
`PVMIntegration.lean` and `OffDiagOperator.lean` are siblings: both import
`SpectralMeasure.lean` and neither imports the other, so nothing in the tree could see
both calculi at once until now.

**What transfers, proved here:**

| direction | theorem | was priced at |
|---|---|---|
| main → other | `offDiagOp_mul` | ~200 lines (road-001 U3a-iii) |
| main → other | `offDiagOp_eq_integralBoundedContinuous` | ~120 lines (road-001 U3a-ii) |
| other → main | `pvmBorelOp_adjoint` | not previously stated |

The last row is the one worth noticing: the transfer is not a courtesy extended by the
older line to the newer one. `pvmBorelOp` had self-adjointness only for real symbols;
the general `(T_f)* = T_{conj f}` was proved on the other line and had no counterpart
here. Two constructions of the same object prove different theorems about it, and
identifying them is what lets each keep the other's.

Charter Layer 1. Zero sorrys, zero axioms beyond the kernel three.
-/
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.OffDiagOperator
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

namespace PhysProof

namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **The identification.** The two bounded Borel calculi are the same operator.

Both satisfy `⟪x, T y⟫ = ∫ f dμ_{x,y}` — `inner_pvmBorelOp` for the left-hand side,
`offDiagOp_inner` for the right — and `eq_offDiagOp_of_inner` says that identity pins the
operator down. So this is a uniqueness argument, not a computation: nothing about either
construction's internals is unfolded.

The bounded-symbol hypotheses take different shapes on the two sides (`∀ t, ‖f t‖ ≤ C`
with `C` implicit, versus a bundled `∃ C, ∀ t, ‖f t‖ ≤ C`). They are propositions, so
proof irrelevance makes the two forms interchangeable definitionally; the statement
simply supplies the bundled form from the explicit one. -/
theorem pvmBorelOp_eq_offDiagOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    pvmBorelOp E f hf_meas hf_bdd = offDiagOp E f ⟨C, hf_bdd⟩ hf_meas :=
  eq_offDiagOp_of_inner E f ⟨C, hf_bdd⟩ hf_meas _ (inner_pvmBorelOp E f hf_meas hf_bdd)

/-- **Multiplicativity for `offDiagOp`** — the `*`-homomorphism law of Reed & Simon
VII.2(a), inherited from `pvmBorelOp_mul` through the identification.

Note the composition order: `T_f ∘ T_g = T_{g·f}`, matching `pvmBorelOp_mul`. For
commuting scalar symbols the product is symmetric, but the statement is kept in the
orientation its source proves.

road-2026-08-26-001 unit `U3a-iii-multiplicativity` priced this at ~200 lines — "the
simple-function case is bookkeeping, the limit is one DCT per side". The DCT argument was
already done once, on the other line; what was missing was the sentence saying the two
operators are the same. -/
theorem offDiagOp_mul (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ)
    (hbf : ∃ C, ∀ t, ‖f t‖ ≤ C) (hmf : Measurable f)
    (hbg : ∃ C, ∀ t, ‖g t‖ ≤ C) (hmg : Measurable g)
    (hbp : ∃ C, ∀ t, ‖g t * f t‖ ≤ C) (hmp : Measurable (fun t => g t * f t)) :
    (offDiagOp E f hbf hmf).comp (offDiagOp E g hbg hmg)
      = offDiagOp E (fun t => g t * f t) hbp hmp := by
  obtain ⟨Cf, hCf⟩ := id hbf
  obtain ⟨Cg, hCg⟩ := id hbg
  obtain ⟨Cp, hCp⟩ := id hbp
  rw [← pvmBorelOp_eq_offDiagOp E f hmf hCf,
      ← pvmBorelOp_eq_offDiagOp E g hmg hCg,
      ← pvmBorelOp_eq_offDiagOp E (fun t => g t * f t) hmp hCp]
  exact pvmBorelOp_mul E f g hmf hCf hmg hCg hmp hCp

/-- **The continuous bridge for `offDiagOp`.** For a continuous bounded symbol the
off-diagonal operator agrees with `integralBoundedContinuous`, the axiom-free
Heine–Cantor object the s498 consumers were pointed at when `integralBounded` was found
unsound.

Composes the identification with `pvmBorelOp_eq_integralBoundedContinuous` (session 902,
a weak limit and a strong limit of one sequence of step approximants).

road-2026-08-26-001 unit `U3a-ii-bridge-continuous` priced this at ~120 lines and routed
it through `integralBoundedContinuous_eq_integralBounded`, which was deleted in session
905 — and through `integralBounded`, deleted in session 906. The unit's original route no
longer has a statement; this is the same theorem reached from the other side, and it does
not mention either deleted declaration. -/
theorem offDiagOp_eq_integralBoundedContinuous (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) {C : ℝ} (hC : 0 ≤ C) (hb : ∀ t, ‖f t‖ ≤ C)
    (hfc : Continuous f) (hf_bdd : ∃ C : ℝ, ∀ t, ‖f t‖ ≤ C) :
    offDiagOp E f hf_bdd hfc.measurable = integralBoundedContinuous E f hf_bdd hfc :=
  (pvmBorelOp_eq_offDiagOp E f hfc.measurable hb).symm.trans
    (pvmBorelOp_eq_integralBoundedContinuous E f hC hb hfc hf_bdd)

/-- **The general adjoint formula for `pvmBorelOp`**: `(∫ f dE)* = ∫ conj f dE`.

This one travels the other way. `SpectralMeasure.lean` proves only
`pvmBorelOp_isSelfAdjoint`, the real-symbol case; the general formula was proved on the
other line as `offDiagOp_adjoint` and had no counterpart here. The identification hands
it over.

Two constructions of the same object prove different theorems about it. That is the
argument for identifying them rather than picking a winner. -/
theorem pvmBorelOp_adjoint (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ContinuousLinearMap.adjoint (pvmBorelOp E f hf_meas hf_bdd) =
      offDiagOp E (fun t => (starRingEnd ℂ) (f t)) (bdd_conj ⟨C, hf_bdd⟩)
        (measurable_conj_comp hf_meas) := by
  rw [pvmBorelOp_eq_offDiagOp E f hf_meas hf_bdd]
  exact offDiagOp_adjoint E f ⟨C, hf_bdd⟩ hf_meas

end ProjectionValuedMeasure

end PhysProof

-- ============================================================
-- Honesty gates. Each of the four is pure kernel: the closure is exactly
-- `propext`, `Classical.choice`, `Quot.sound` and nothing else. In particular
-- none of them carries either kernel-refuted PVM axiom, both of which were
-- deleted by session 906 — `assert_pure_kernel` states that positively, over
-- the whole closure, rather than naming one axiom it must avoid.
assert_no_sorry PhysProof.ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOp
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_mul
assert_no_sorry PhysProof.ProjectionValuedMeasure.offDiagOp_eq_integralBoundedContinuous
assert_no_sorry PhysProof.ProjectionValuedMeasure.pvmBorelOp_adjoint

assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOp
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_mul
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagOp_eq_integralBoundedContinuous
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmBorelOp_adjoint
-- ============================================================

/- @dashboard
id: calculus_identification
label: Identification of two spectral calculi
phase: 1
difficulty: medium
blocks:
blockedBy: pvm_integration, off_diag_operator
desc: Two bounded measurable operator constructions for the same all-sets PVM agree through their common inner-product characterisation.
relevance: Transfers multiplication, the continuous-symbol bridge and the adjoint law between the existing constructions. The theorem retains the supplied ProjectionValuedMeasure and symbol hypotheses.
-/

/- PLAIN
Two machines are the same linear operator when every input produces the same
inner-product reading against every test state. That identity lets each
construction reuse the other construction's established rules.
confidence: 93
-/
