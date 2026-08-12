# s807 — the domain witness, proved and awaiting assembly

Both halves of ingredient 2 for the `constructSpectralPVM_domain_scalarMeasure_axiom`
refutation are PROVED and verified compiling (2026-08-11, session 807).
They are recorded here rather than in the scratchpad because
`/home/mischa/.claude/jobs/.../probes` is tmpfs and has eaten agent work before (s797).

WHAT IS DONE (compiles clean, no sorry, with the two extra imports shown):

  w_mem       : Memℓp w 2                                  -- x k = 1/(k+1) is square-summable
  img_not_mem : ¬ Memℓp (fun k => ((k:ℝ):ℂ) * w k) 2       -- k/(k+1) → 1, so not summable

WHAT REMAINS, and why it is not done here: `maxDomain` is `private` to
`PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean`, so the
assembly

  maxDomain (fun k : ℕ => (k:ℝ)) ≠ ⊤

cannot be stated from any other file. It must be added INSIDE that module.
Two further details for whoever does it:
  * `DiagH = lp (fun _ : ℕ => ℂ) 2`; the anonymous constructor `⟨w, w_mem⟩` is
    rejected ("not an inductive type") and `Memℓp.toLp` does not resolve under
    this import set — find the correct lp-element constructor first.
  * `mem_maxDomain` (the membership simp lemma, DiagonalOperatorMaximal.lean:103)
    is also private, and is what turns membership into the `Memℓp` goal.

Once assembled, combine with `diagOpMax_isSelfAdjoint` (PROVED for every `lam`,
DiagonalOperatorSpectrum.lean:377) to get a self-adjoint operator with proper
domain — ingredient 2 of the refutation. Ingredient 1 (the
`constructSpectralPVM` → ψ-pushforward reduction, which TIMES OUT at `whnf`)
remains separately open; see the `SecondMomentCollapse` section header in
`SpectralTheorem.lean`.

THE PROVED SOURCE, verbatim:

```lean
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum
import Mathlib.Analysis.PSeries
import Mathlib.Analysis.SpecificLimits.Basic
open PhysProof Filter
set_option maxHeartbeats 1000000
namespace Wit

noncomputable def w : ℕ → ℂ := fun k => (((k + 1 : ℕ) : ℂ))⁻¹

lemma norm_img (k : ℕ) : ‖((k : ℝ) : ℂ) * w k‖ = (k : ℝ) / ((k : ℝ) + 1) := by
  unfold w
  rw [norm_mul, norm_inv, Complex.norm_natCast, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (Nat.cast_nonneg k)]
  push_cast
  field_simp

lemma img_not_mem : ¬ Memℓp (fun k : ℕ => ((k : ℝ) : ℂ) * w k) 2 := by
  rw [Memℓp]
  norm_num
  intro hsum
  have hz : Tendsto (fun k : ℕ => ‖((k : ℝ) : ℂ) * w k‖ ^ 2) atTop (nhds 0) := by
    simpa using hsum.tendsto_atTop_zero
  have hone : Tendsto (fun k : ℕ => ‖((k : ℝ) : ℂ) * w k‖ ^ 2) atTop (nhds 1) := by
    simp only [norm_img]
    have := tendsto_natCast_div_add_atTop (1 : ℝ)
    simpa using this.pow 2
  have := tendsto_nhds_unique hz hone
  norm_num at this

end Wit

namespace Wit2
```
