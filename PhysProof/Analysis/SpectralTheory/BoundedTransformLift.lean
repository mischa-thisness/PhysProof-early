/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: bounded_transform_lift
label: The bounded-transform lift (Stage 2)
phase: 1
difficulty: hard
blocks:
blockedBy: rmk_spectral_construction
desc: Stage 2 of the spectral general-case program — lifting the Borel-grade bounded spectral measure to an unbounded self-adjoint operator through the bounded transform B = T(I+T²)^{-1/2}. Constructs E_T as the pushforward of E_B along the (−1,1)→ℝ leg, in the direction the mathematics requires rather than the one the legacy all-sets pushforward took. Carries the surjectivity certificate that distinguishes the two.
relevance: The Hamiltonian of a field theory is unbounded, so the mass-gap statement lives on the unbounded side. Session 746 constructed the bounded spectral measure and tied it to its operator; this module is the first half of carrying both facts across the transform. The legacy pushforward has pushed in the wrong direction since session 095, collapsing all spectral mass into (−1,1); the direction here is a named argument and the contrast is a theorem.
ref: META/spectral-general-case-program-2026-07-23.md, RMKSpectralConstruction.lean, BorelPVM.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Prop. 5.9 and Prop. 10.2 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VIII.4 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# The bounded-transform lift

Stage 2 of the spectral general-case program: `E_T` from `E_B`, in the right
direction.
-/

/- NARRATIVE
An unbounded self-adjoint `T` has no bounded functional calculus to build a
spectral measure from directly. The classical route squashes it: the bounded
transform `B = T(I+T²)^{-1/2}` is bounded self-adjoint with spectrum inside
`[−1,1]`, its spectral measure `E_B` is constructible (session 746, at Borel
grade, `RMKSpectral.spectralBorelPVM`), and `E_T` is recovered by pushing
`E_B` forward along the inverse squash.

The whole difficulty is which way "forward" runs, and the repository has a
seven-hundred-session-old scar to prove it. The legacy all-sets
`pushforwardPVM` (SpectralTheorem.lean) computes `E_B(ψ ⁻¹' S)` where
`ψ : ℝ → (−1,1)` is the squash itself. Because `ψ`'s range is `(−1,1)`, that
preimage is empty for every `S` clear of the unit interval, so `E_T(S) = 0`
there and all the spectral mass collapses inward — the documented s095/s148
"mass concentrates in (−1,1)" false-statement history, still live in that
declaration.

This module pushes along the OTHER leg, `φ : (−1,1) → ℝ`
(`fwdBoundedTransformFun`), which is equivalent to taking the image under `ψ`
and is what the textbooks mean. The distinguishing property is not a comment:
`φ` is **surjective** onto `ℝ` (`surjective_fwdBoundedTransformFun`, from the
liberated `fwd_inv_compose_eq_id`), so no nonempty set has an empty preimage
and the collapse theorem of `BorelPVM.pushforward_collapses_outside_bound`
provably does not apply. The two theorems are mirror images and are meant to
be read together.

**State (session 749).** `spectralBorelPVMUnbounded` is constructed and
sorry-free, and its projections are shown to vanish exactly where the bounded
measure does. What is NOT here: the junk-set hygiene `E_B({t : 1 ≤ |t|}) = 0`
(which needs `±1 ∉ σ(B)`, i.e. injectivity of `I − B²`), the scalar change of
variables, and the energy identity `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞`. Until those
land this module constructs the lift but does not yet claim it represents `T`.
-/

/- PLAIN
To measure something with no upper limit using an instrument that only reads
between −1 and 1, you first compress the quantity into that range, take the
reading, then undo the compression. The compression here is
`λ ↦ λ/√(1+λ²)`, and undoing it is `t ↦ t/√(1−t²)`.

The trap — and the repository fell into it for seven hundred sessions — is
doing the last step with the compressing map instead of the un-compressing
one. Asked "which uncompressed values land on this far-away reading?", the
compressor answers "none", because it cannot produce far-away readings at
all; conclude from that and every distant value vanishes. The certificate
that this module has it right is that its map can produce every real number
as an output, so no question about a far-away value comes back empty.
confidence: 88
breaks: "Compression" suggests information loss, but ψ is a bijection onto (−1,1) and loses nothing; and the instrument metaphor makes the spectral measure sound like a single reading rather than a whole family of yes/no projections.
-/

import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem

noncomputable section

namespace PhysProof

open MeasureTheory Set

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace BoundedTransformLift

/-! ## §1 — The lifting map, and why it is the right one

`fwdBoundedTransformFun : t ↦ t/√(1−t²)` runs `(−1,1) → ℝ`; its partner
`invBoundedTransformFun : λ ↦ λ/√(1+λ²)` runs `ℝ → (−1,1)` and is the squash
that defines `B`. Both were `private` in `SpectralTheorem.lean` until this
session; the program bank's D1 entry schedules Stage 2 to liberate them.

Note their names follow a **B-centric** convention declared in their own
docstrings — "forward" runs from the bounded picture onward to `T`. That is
the opposite of the convention `boundedTransform` (`T ↦ B`) suggests, and the
mismatch is the reason the legacy call site is hard to read. The certificates
below are written so that reading is never required. -/

/-- Measurability of the `(−1,1) → ℝ` leg. -/
theorem measurable_fwdBoundedTransformFun :
    Measurable (fwdBoundedTransformFun : ℝ → ℝ) := by
  unfold fwdBoundedTransformFun
  fun_prop

/-- **The right direction is surjective onto `ℝ`** — every real number is the
image of a point of the squashed picture, witnessed by the squash itself.

This is the exact mirror of `BorelPVM.pushforward_collapses_outside_bound`,
which says a map confined to a bounded window kills everything outside it.
`fwdBoundedTransformFun` is confined to no window, so the collapse hypothesis
is unsatisfiable for it and the legacy failure mode cannot arise here. -/
theorem surjective_fwdBoundedTransformFun :
    Function.Surjective (fwdBoundedTransformFun : ℝ → ℝ) :=
  fun s => ⟨invBoundedTransformFun s, fwd_inv_compose_eq_id s⟩

/-- **No nonempty set has an empty preimage.** The property the legacy
direction fails: there, a set clear of `(−1,1)` pulls back to `∅`. -/
theorem preimage_nonempty {S : Set ℝ} (hS : S.Nonempty) :
    (fwdBoundedTransformFun ⁻¹' S).Nonempty := by
  obtain ⟨s, hs⟩ := hS
  obtain ⟨t, ht⟩ := surjective_fwdBoundedTransformFun s
  exact ⟨t, by simp only [Set.mem_preimage, ht]; exact hs⟩

/-! ## §2 — The lift -/

/-- **The Stage-2 lift.** For unbounded self-adjoint `T`, push the Borel-grade
spectral measure of `B = T(I+T²)^{-1/2}` (constructed in session 746) forward
along the `(−1,1) → ℝ` leg.

The direction is an explicit argument of `BorelPVM.pushforward`, so this
declaration names the map it lifts along rather than burying it. -/
def spectralBorelPVMUnbounded (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] : BorelPVM H :=
  BorelPVM.pushforward (RMKSpectral.spectralBorelPVM (boundedTransform T hsa))
    fwdBoundedTransformFun measurable_fwdBoundedTransformFun

@[simp]
theorem spectralBorelPVMUnbounded_proj (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] (S : Set ℝ) (hS : MeasurableSet S) :
    ((spectralBorelPVMUnbounded T hsa).proj S hS).toClm
      = RMKSpectral.specProj (boundedTransform T hsa)
          (fwdBoundedTransformFun ⁻¹' S) := rfl

/-- The lift's projections vanish exactly where the bounded measure does —
§10.16's support statement, transported. -/
theorem spectralBorelPVMUnbounded_proj_eq_zero (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] {S : Set ℝ} (hS : MeasurableSet S)
    (h : Disjoint (fwdBoundedTransformFun ⁻¹' S)
      (spectrum ℝ (boundedTransform T hsa).toClm)) :
    ((spectralBorelPVMUnbounded T hsa).proj S hS).toClm = 0 := by
  rw [spectralBorelPVMUnbounded_proj]
  exact RMKSpectral.specProj_eq_zero_of_disjoint_spectrum _
    (measurable_fwdBoundedTransformFun hS) h

end BoundedTransformLift

/-! ## Inline probes (CLAUDE.md core principle 6) -/

section Probes

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- The lift exists for every unbounded self-adjoint operator.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    BorelPVM H :=
  BoundedTransformLift.spectralBorelPVMUnbounded T hsa

-- The direction certificate: every real number is hit.
example (s : ℝ) : ∃ t : ℝ, fwdBoundedTransformFun t = s :=
  BoundedTransformLift.surjective_fwdBoundedTransformFun s

-- The contrast with the legacy direction, side by side: the squash IS
-- confined to (−1,1), which is exactly the hypothesis of the collapse
-- theorem, and the lifting map is not.
example (lam : ℝ) : |invBoundedTransformFun lam| < 1 :=
  invBoundedTransformFun_abs_lt_one lam

end Probes

end PhysProof

/-! ## Stage-2 certificates -/

assert_no_sorry PhysProof.BoundedTransformLift.measurable_fwdBoundedTransformFun
assert_no_sorry PhysProof.BoundedTransformLift.surjective_fwdBoundedTransformFun
assert_no_sorry PhysProof.BoundedTransformLift.preimage_nonempty
assert_no_sorry PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded
assert_no_sorry PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded_proj
assert_no_sorry PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded_proj_eq_zero
