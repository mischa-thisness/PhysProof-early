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

**State (session 751).** `spectralBorelPVMUnbounded` is constructed and
sorry-free; its projections vanish where the bounded measure does; and §3
below adds the junk-set hygiene `E_B({t : 1 ≤ |t|}) = 0`, so the lift is
provably blind to the degeneracy of Lean's total lifting map.

A correction rides with it. Five session journals named the brick that would
deliver the hygiene as "`±1 ∉ σ(B)`, i.e. injectivity of `I − B²`". Those are
two statements and only the second is true: `±1` are typically *in* `σ(B)`
(`PVMBridge.domain_eq_top_of_notMem_spectrum` — if they were not, `T` would
be everywhere defined), while they are never eigenvalues
(`PVMBridge.one_sub_boundedTransformClm_sq_injective`). The hygiene runs
through the point spectrum.

**State (session 754).** §4 adds the scalar change of variables, §5 the
density law `dμ^B_{√S x} = (1 − t²)·dμ^B_x` (upgraded to a `withDensity`
measure identity, so it holds for every measurable symbol), and §6 the
**energy identity** `∫ λ² dμ^T_x = ‖Tx‖²` — the content of
`constructSpectralPVM_domain_scalarMeasure_axiom`, proved at its honest home.

**State (session 755).** The scope caveat s754 wrote here has retired.
`PVMBridge.range_gramSqrt_eq_domain` proves Schmüdgen §5.2's
`D(T) = ran((I+T²)^{-1/2})` — with bounded operators only, because `R(i)` is
onto `D(T)` and factors as `B∘√S + i·S`. So §7's `energy_identity` holds for
**every** `x ∈ D(T)`.

What is NOT here: the converse half of the `↔`, `x ∉ D(T) → ∫ λ² dμ_x = ∞`.
`μ^T_x` is finite for every `x` and the Bochner integral returns `0` on a
non-integrable integrand, so the honest statement of that direction is in the
`lintegral` form and is not yet written. Supersession of
`constructSpectralPVM_domain_scalarMeasure_axiom` is therefore still NOT
claimed.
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
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="18" x2="74" y2="18" stroke="var(--text3)"/>
  <path d="M70 15 L74 18 L70 21" stroke="var(--text3)"/>
  <text x="8" y="12" font-size="7" fill="var(--text3)" stroke="none">unbounded axis</text>
  <rect x="28" y="34" width="24" height="10" rx="3" stroke="var(--amber)"/>
  <text x="31" y="42" font-size="7" fill="var(--amber)" stroke="none">(-1,1)</text>
  <path d="M14 22 C 20 30, 24 32, 30 36" stroke="var(--text2)"/>
  <path d="M66 22 C 60 30, 56 32, 50 36" stroke="var(--text2)"/>
  <path d="M40 46 C 40 56, 40 58, 40 62" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M37 58 L40 63 L43 58" stroke="var(--green)" stroke-width="2.2"/>
  <text x="10" y="72" font-size="7" fill="var(--green)" stroke="none">un-squash: the true inverse</text></svg>
-/

import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem

noncomputable section

namespace PhysProof

open MeasureTheory CompactlySupported CompactlySupportedContinuousMap Set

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

/-! ## §3 — Junk-set hygiene (s751)

`fwdBoundedTransformFun t = t/√(1−t²)` is total in Lean: for `1 ≤ |t|` the
radicand is `≤ 0`, `Real.sqrt` returns `0`, and division by `0` returns `0`.
So the lifting map degenerates exactly on `{t : 1 ≤ |t|}`, and image and
preimage come apart exactly there. §10.16 said the clean repair is not to
reason about that set but to prove the measure never charges it.

That is what this section does, and it takes three facts of different kinds:

* `σ(B) ⊆ [−1,1]` (`abs_le_one_of_mem_spectrum_boundedTransform`) kills the
  *open* part `{t : 1 < |t|}` through §10.16 — nothing there is in the
  spectrum at all;
* `±1` are not *eigenvalues* of `B` (`boundedTransformClm_eq_self_imp_zero`
  and its partner, from the s751 identity `I − B² = (I+T²)⁻¹`) kills the two
  endpoints through §10.17;
* additivity glues the three pieces.

**The endpoints genuinely need the second fact.** They are typically *in*
`σ(B)` — see the s751 statement finding recorded at
`PVMBridge.domain_eq_top_of_notMem_spectrum`: if both endpoints missed the
spectrum, `T` would be everywhere defined. The junk set is cleared by the
point spectrum being empty there, never by the spectrum avoiding it. -/

section Junk

variable (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]

/-- Measurability of the three windows, in the exact set-builder shape the
rewrites below need (`|t|`, not `‖t‖`). -/
theorem measurableSet_one_le_abs : MeasurableSet {t : ℝ | 1 ≤ |t|} :=
  measurableSet_le measurable_const measurable_norm

theorem measurableSet_one_lt_abs : MeasurableSet {t : ℝ | 1 < |t|} :=
  measurableSet_lt measurable_const measurable_norm

theorem measurableSet_abs_lt_one : MeasurableSet {t : ℝ | |t| < 1} :=
  measurableSet_lt measurable_norm measurable_const

/-- The open part of the junk set misses the spectrum entirely. -/
theorem specProj_one_lt_abs_eq_zero :
    RMKSpectral.specProj (boundedTransform T hsa) {t : ℝ | 1 < |t|} = 0 := by
  refine RMKSpectral.specProj_eq_zero_of_disjoint_spectrum _
    measurableSet_one_lt_abs ?_
  rw [Set.disjoint_left]
  intro t ht hts
  simp only [Set.mem_setOf_eq] at ht
  exact absurd (abs_le_one_of_mem_spectrum_boundedTransform hsa hts)
    (not_le.mpr ht)

/-- `E_B({1}) = 0` — `1` is not an eigenvalue of the bounded transform. -/
theorem specProj_one_eq_zero :
    RMKSpectral.specProj (boundedTransform T hsa) ({1} : Set ℝ) = 0 := by
  refine RMKSpectral.specProj_singleton_eq_zero_of_no_eigenvector _ 1
    (fun y hy => boundedTransformClm_eq_self_imp_zero hsa ?_)
  simpa [boundedTransform] using hy

/-- `E_B({−1}) = 0` — `−1` is not an eigenvalue of the bounded transform. -/
theorem specProj_neg_one_eq_zero :
    RMKSpectral.specProj (boundedTransform T hsa) ({-1} : Set ℝ) = 0 := by
  refine RMKSpectral.specProj_singleton_eq_zero_of_no_eigenvector _ (-1)
    (fun y hy => boundedTransformClm_eq_neg_self_imp_zero hsa ?_)
  simpa [boundedTransform] using hy

/-- **The junk set carries no spectral mass**: `E_B({t : 1 ≤ |t|}) = 0`.

The statement Stage 2 has named as its next brick since session 748, now
proved — and proved from the point spectrum rather than from the spectrum,
which is the s751 correction. -/
theorem specProj_junk_eq_zero :
    RMKSpectral.specProj (boundedTransform T hsa) {t : ℝ | 1 ≤ |t|} = 0 := by
  have hsplit : {t : ℝ | 1 ≤ |t|}
      = {t : ℝ | 1 < |t|} ∪ (({-1} : Set ℝ) ∪ ({1} : Set ℝ)) := by
    ext t
    simp only [Set.mem_setOf_eq, Set.mem_union, Set.mem_singleton_iff]
    constructor
    · intro h
      rcases lt_or_eq_of_le h with hlt | heq
      · exact Or.inl hlt
      · rcases (abs_eq (le_of_lt one_pos)).mp heq.symm with h1 | h2
        · exact Or.inr (Or.inr h1)
        · exact Or.inr (Or.inl h2)
    · rintro (h | h | h)
      · exact le_of_lt h
      · subst h; simp
      · subst h; simp
  have hdisj1 : Disjoint {t : ℝ | 1 < |t|} (({-1} : Set ℝ) ∪ ({1} : Set ℝ)) := by
    rw [Set.disjoint_left]
    intro t ht hmem
    simp only [Set.mem_setOf_eq] at ht
    rcases hmem with h | h <;>
      · rw [Set.mem_singleton_iff] at h
        subst h
        simp at ht
  have hdisj2 : Disjoint ({-1} : Set ℝ) ({1} : Set ℝ) :=
    Set.disjoint_singleton.mpr (by norm_num)
  rw [hsplit, RMKSpectral.specProj_union_disjoint _
      ((measurableSet_singleton (-1)).union (measurableSet_singleton 1)) hdisj1,
    RMKSpectral.specProj_union_disjoint _ (measurableSet_singleton 1) hdisj2,
    specProj_one_lt_abs_eq_zero, specProj_one_eq_zero, specProj_neg_one_eq_zero]
  simp

/-- **The lift does not see its own degeneracy.** Every preimage under the
total Lean map agrees, as a spectral projection, with its restriction to the
window `|t| < 1` where the map is the genuine inverse squash.

This is the identification every textbook performs silently between the image
under `ψ` and the preimage under `φ`. -/
theorem specProj_preimage_eq_restrict {S : Set ℝ} (hS : MeasurableSet S) :
    RMKSpectral.specProj (boundedTransform T hsa) (fwdBoundedTransformFun ⁻¹' S)
      = RMKSpectral.specProj (boundedTransform T hsa)
          (fwdBoundedTransformFun ⁻¹' S ∩ {t : ℝ | |t| < 1}) := by
  have hpre : MeasurableSet (fwdBoundedTransformFun ⁻¹' S) :=
    measurable_fwdBoundedTransformFun hS
  have hjunk : RMKSpectral.specProj (boundedTransform T hsa)
      (fwdBoundedTransformFun ⁻¹' S ∩ {t : ℝ | 1 ≤ |t|}) = 0 :=
    RMKSpectral.specProj_eq_zero_of_subset _
      (hpre.inter measurableSet_one_le_abs) measurableSet_one_le_abs
      Set.inter_subset_right (specProj_junk_eq_zero T hsa)
  have hsplit : fwdBoundedTransformFun ⁻¹' S
      = (fwdBoundedTransformFun ⁻¹' S ∩ {t : ℝ | |t| < 1})
        ∪ (fwdBoundedTransformFun ⁻¹' S ∩ {t : ℝ | 1 ≤ |t|}) := by
    ext t
    simp only [Set.mem_union, Set.mem_inter_iff, Set.mem_setOf_eq]
    constructor
    · intro h
      rcases lt_or_ge |t| 1 with hlt | hge
      · exact Or.inl ⟨h, hlt⟩
      · exact Or.inr ⟨h, hge⟩
    · rintro (⟨h, _⟩ | ⟨h, _⟩) <;> exact h
  have hdisj : Disjoint (fwdBoundedTransformFun ⁻¹' S ∩ {t : ℝ | |t| < 1})
      (fwdBoundedTransformFun ⁻¹' S ∩ {t : ℝ | 1 ≤ |t|}) := by
    refine Set.disjoint_of_subset Set.inter_subset_right Set.inter_subset_right ?_
    rw [Set.disjoint_left]
    intro t ht ht'
    simp only [Set.mem_setOf_eq] at ht ht'
    linarith
  conv_lhs => rw [hsplit]
  rw [RMKSpectral.specProj_union_disjoint _
      (hpre.inter measurableSet_one_le_abs) hdisj, hjunk, add_zero]

/-- The same, read off the constructed lift. -/
theorem spectralBorelPVMUnbounded_proj_eq_restrict {S : Set ℝ}
    (hS : MeasurableSet S) :
    ((spectralBorelPVMUnbounded T hsa).proj S hS).toClm
      = RMKSpectral.specProj (boundedTransform T hsa)
          (fwdBoundedTransformFun ⁻¹' S ∩ {t : ℝ | |t| < 1}) := by
  rw [spectralBorelPVMUnbounded_proj]
  exact specProj_preimage_eq_restrict T hsa hS

/-! ## §4 — The scalar change of variables (s752)

The lift is a `pushforward`, so `BorelPVM.scalarPVMMeasureB_pushforward` says
its Born-rule measure is the pushforward of the bounded one:
`μ^T_x = φ_*(μ^B_x)`. Every scalar quantity Stage 2 wants — total mass, the
energy `∫ λ² dμ_x` — may therefore be evaluated upstairs, on the bounded
picture, which is the only picture where the measure was constructed.

§3 earns its keep here. `φ` is total and degenerate on `{t : 1 ≤ |t|}`; the
junk-set theorem says that set is `μ^B_x`-**null**, so the change of variables
may be read on the good window `|t| < 1` where `φ` is the genuine inverse
squash, and the degeneracy contributes nothing to any integral. -/

/-- **The junk set is null for every state.** The measure-level reading of
`specProj_junk_eq_zero`. -/
theorem scalarPVMMeasureB_junk_eq_zero (x : H) :
    BorelPVM.scalarPVMMeasureB
        (RMKSpectral.spectralBorelPVM (boundedTransform T hsa)) x
        {t : ℝ | 1 ≤ |t|} = 0 := by
  rw [BorelPVM.scalarPVMMeasureB_apply _ x _ measurableSet_one_le_abs,
    RMKSpectral.spectralBorelPVM_proj, specProj_junk_eq_zero T hsa]
  simp

/-- **The lift's Born-rule measure is the pushforward of the bounded one**:
`μ^T_x = φ_*(μ^B_x)`. -/
theorem scalarPVMMeasureB_spectralBorelPVMUnbounded (x : H) :
    BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x
      = MeasureTheory.Measure.map fwdBoundedTransformFun
          (BorelPVM.scalarPVMMeasureB
            (RMKSpectral.spectralBorelPVM (boundedTransform T hsa)) x) :=
  BorelPVM.scalarPVMMeasureB_pushforward _ _ measurable_fwdBoundedTransformFun x

/-- **Change of variables for the lift**: a symbol integrated against the
unbounded measure is the composed symbol integrated against the bounded one.

At `g = fun λ => λ ^ 2` this is the left-hand side of the energy identity,
transported to the side where the measure exists. -/
theorem integral_scalarPVMMeasureB_lift (x : H) {g : ℝ → ℝ} (hg : Measurable g) :
    ∫ lam, g lam ∂(BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x)
      = ∫ t, g (fwdBoundedTransformFun t)
          ∂(BorelPVM.scalarPVMMeasureB
            (RMKSpectral.spectralBorelPVM (boundedTransform T hsa)) x) :=
  BorelPVM.integral_scalarPVMMeasureB_pushforward_of_measurable _ _
    measurable_fwdBoundedTransformFun x hg

/-- **And the degenerate window contributes nothing.** The right-hand integral
may be restricted to `|t| < 1`, where `φ` is the genuine inverse squash — so
no statement downstream depends on what Lean's total `φ` returns off it. -/
theorem integral_scalarPVMMeasureB_lift_restrict (x : H) {g : ℝ → ℝ}
    (hg : Measurable g) :
    ∫ lam, g lam ∂(BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x)
      = ∫ t in {t : ℝ | |t| < 1}, g (fwdBoundedTransformFun t)
          ∂(BorelPVM.scalarPVMMeasureB
            (RMKSpectral.spectralBorelPVM (boundedTransform T hsa)) x) := by
  rw [integral_scalarPVMMeasureB_lift T hsa x hg]
  have hae : ∀ᵐ t ∂(BorelPVM.scalarPVMMeasureB
      (RMKSpectral.spectralBorelPVM (boundedTransform T hsa)) x),
      t ∈ {t : ℝ | |t| < 1} := by
    rw [MeasureTheory.ae_iff]
    have hsub : {t : ℝ | ¬ t ∈ {t : ℝ | |t| < 1}} = {t : ℝ | 1 ≤ |t|} := by
      ext t; simp [not_lt]
    rw [hsub]
    exact scalarPVMMeasureB_junk_eq_zero T hsa x
  rw [MeasureTheory.Measure.restrict_eq_self_of_ae_mem hae]

/-! ## §5 — The density law for `√S` (s753)

The energy identity wants `‖Tx‖² = ∫ λ² dμ^T_x`, and §4 moves the right-hand
side to `∫ φ(t)² dμ^B_x`. The remaining question is how `μ^B_x` behaves when
`x` is itself of the form `√S y` — which is the only form the domain `D(T)` is
reached by (`gramSqrt_maps_to_domain`).

`RMKSpectral.diagMeasure_integral_cfc` answers it for any symbol of `B`:
`∫ g dμ_{f(B)x} = ∫ f²·g dμ_x`. What makes it usable here is s753's
`gramSqrt_eq_cfc_sqrt_one_sub_sq` — `√S` *is* a symbol of `B`, namely
`√(1 − t²)`. Its square is `1 − t²` wherever the radicand is nonnegative, and
`μ^B_x` is carried by `σ(B) ⊆ [−1,1]`, so the identification is a.e. and the
density is exactly `1 − t²`.

That density is the reciprocal of the energy symbol `φ(t)² = t²/(1 − t²)`.
The cancellation is why the energy identity collapses to `‖By‖²` — and why the
remaining step is a monotone-convergence passage rather than a new operator
theory. -/

section Density

variable (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]

/-- **The density law**: `dμ^B_{√S x} = (1 − t²) · dμ^B_x`, at test-symbol
grade. -/
theorem diagMeasure_gramSqrt (x : H) (g : C_c(ℝ, ℝ)) :
    ∫ t, g t ∂(RMKSpectral.diagMeasure (boundedTransform T hsa)
        (gramSqrt T hsa x))
      = ∫ t, (1 - t * t) * g t
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  set B := boundedTransform T hsa with hBdef
  have hcont : Continuous (fun t : ℝ => Real.sqrt (1 - t * t)) := by fun_prop
  set f : C(ℝ, ℝ) := ⟨fun t => Real.sqrt (1 - t * t), hcont⟩ with hfdef
  have hcfc := RMKSpectral.diagMeasure_integral_cfc B f g x
  have hval : (B.cfcApply ⇑f).toClm x = gramSqrt T hsa x := by
    rw [show (⇑f : ℝ → ℝ) = fun t => Real.sqrt (1 - t * t) from rfl,
      gramSqrt_eq_cfcApply hsa]
  rw [hval] at hcfc
  rw [hcfc]
  refine MeasureTheory.integral_congr_ae ?_
  have hnull : RMKSpectral.diagMeasure B x (spectrum ℝ B.toClm)ᶜ = 0 :=
    RMKSpectral.diagMeasure_compl_spectrum B x
  have hae : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x), t ∈ spectrum ℝ B.toClm := by
    rw [MeasureTheory.ae_iff]
    convert hnull using 1 <;> rfl
  filter_upwards [hae] with t ht
  have habs : |t| ≤ 1 := abs_le_one_of_mem_spectrum_boundedTransform hsa ht
  have hrad : 0 ≤ 1 - t * t := by nlinarith [abs_le.mp habs]
  have hff : ((f * f) • g) t
      = (Real.sqrt (1 - t * t) * Real.sqrt (1 - t * t)) * g t := rfl
  rw [hff, Real.mul_self_sqrt hrad]

/-- **The density law, upgraded from test symbols to a measure identity**
(s754): `μ^B_{√S x} = μ^B_x.withDensity (1 − t²)`.

s753 proved the law against `C_c` test symbols. The energy symbol
`φ(t)² = t²/(1 − t²)` is not one — it is unbounded on the window — and the
plan recorded at the end of s753 was a monotone-convergence passage from
truncations, built by hand.

That is not needed. `RMKSpectral.engine_eq` says two *finite* Borel measures
agreeing on every `C_c` test function are equal, so the test-symbol law is
already a statement about the measures themselves; and once it is, Mathlib's
`withDensity` integration lemmas deliver every measurable symbol at once.
Finiteness of the right-hand side is free because `1 − t² ≤ 1` for every real
`t`, so the density is bounded by `1` globally — no support argument needed. -/
theorem diagMeasure_gramSqrt_withDensity (x : H) :
    RMKSpectral.diagMeasure (boundedTransform T hsa) (gramSqrt T hsa x)
      = (RMKSpectral.diagMeasure (boundedTransform T hsa) x).withDensity
          (fun t => ((Real.toNNReal (1 - t * t) : NNReal) : ENNReal)) := by
  set B := boundedTransform T hsa with hBdef
  have hle : ∀ t : ℝ, ((Real.toNNReal (1 - t * t) : NNReal) : ENNReal) ≤ 1 := by
    intro t
    have h1 : Real.toNNReal (1 - t * t) ≤ 1 := by
      rw [← Real.toNNReal_one]
      exact Real.toNNReal_mono (by nlinarith [mul_self_nonneg t])
    exact_mod_cast h1
  haveI hfin : MeasureTheory.IsFiniteMeasure
      ((RMKSpectral.diagMeasure B x).withDensity
        (fun t => ((Real.toNNReal (1 - t * t) : NNReal) : ENNReal))) := by
    refine MeasureTheory.isFiniteMeasure_withDensity ?_
    refine ne_of_lt (lt_of_le_of_lt
      (MeasureTheory.lintegral_mono (fun t => hle t)) ?_)
    simpa using MeasureTheory.measure_lt_top (RMKSpectral.diagMeasure B x) Set.univ
  refine RMKSpectral.engine_eq (fun g => ?_)
  rw [integral_withDensity_eq_integral_smul
      (f := fun t => Real.toNNReal (1 - t * t)) (by fun_prop) (fun t => g t),
    diagMeasure_gramSqrt T hsa x g]
  refine MeasureTheory.integral_congr_ae ?_
  have hnull : RMKSpectral.diagMeasure B x (spectrum ℝ B.toClm)ᶜ = 0 :=
    RMKSpectral.diagMeasure_compl_spectrum B x
  have hae : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x), t ∈ spectrum ℝ B.toClm := by
    rw [MeasureTheory.ae_iff]
    convert hnull using 1 <;> rfl
  filter_upwards [hae] with t ht
  have habs : |t| ≤ 1 := abs_le_one_of_mem_spectrum_boundedTransform hsa ht
  have hrad : 0 ≤ 1 - t * t := by nlinarith [abs_le.mp habs]
  show (1 - t * t) * g t = (Real.toNNReal (1 - t * t) : ℝ) • g t
  rw [Real.coe_toNNReal _ hrad, smul_eq_mul]

/-- **Every measurable symbol, at once.** The payoff of the measure identity:
the density law now holds for symbols that are neither continuous nor
bounded — in particular for the energy symbol `φ(t)² = t²/(1 − t²)`. -/
theorem integral_diagMeasure_gramSqrt (x : H) {g : ℝ → ℝ} (hg : Measurable g) :
    ∫ t, g t ∂(RMKSpectral.diagMeasure (boundedTransform T hsa)
        (gramSqrt T hsa x))
      = ∫ t, (Real.toNNReal (1 - t * t) : ℝ) * g t
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  rw [diagMeasure_gramSqrt_withDensity T hsa x,
    integral_withDensity_eq_integral_smul
      (f := fun t => Real.toNNReal (1 - t * t)) (by fun_prop) g]
  simp only [NNReal.smul_def, smul_eq_mul]

/-! ### §6 — The energy identity, on `range gramSqrt` (s754)

`‖Tx‖² = ∫ λ² dμ^T_x`. This is the content of
`constructSpectralPVM_domain_scalarMeasure_axiom`, proved at its honest home,
and it is what makes the lift a *quantitative* statement about `T` rather than
a construction that merely exists.

**Scope, stated rather than implied.** It is proved here for
`x ∈ range gramSqrt`. That range is contained in `D(T)`
(`gramSqrt_maps_to_domain`), so every `x` covered is genuinely a domain
element; the reverse inclusion `D(T) ⊆ range gramSqrt` — Schmüdgen §5.2's
`D(T) = ran((I+T²)^{-1/2})` — is **not** proved, so the `↔` form
`x ∈ D(T) ↔ ∫ λ² dμ_x < ∞` remains open. Naming that is the point: the
identity below is true as stated and weaker than the axiom it is heading for.

Five links, every one landed in the four sessions before this line:

1. `integral_scalarPVMMeasureB_lift` (s752) — change of variables into the
   bounded picture;
2. `RMKSpectral.scalarPVMMeasureB_spectralBorelPVM` (s754) — the Born-rule
   measure of the lift *is* the Riesz–Markov diagonal measure;
3. `integral_diagMeasure_gramSqrt` (s754) — the density law, at unbounded
   symbol grade via `withDensity`;
4. `scalarPVMMeasureB_junk_eq_zero` (s751) — the junk set is null, which is
   what makes the cancellation `(1 − t²)·t²/(1 − t²) = t²` legal a.e.;
5. `RMKSpectral.norm_T_sq_eq_integral` (s746) — the bounded integral is the
   bounded norm. -/

/-- **The energy identity on the range of `√S`**, in `B`-form. -/
theorem energy_identity_on_range (y : H) :
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (gramSqrt T hsa y))
      = ‖boundedTransformClm T hsa y‖ ^ 2 := by
  set B := boundedTransform T hsa with hBdef
  rw [integral_scalarPVMMeasureB_lift T hsa _ (by fun_prop),
    RMKSpectral.scalarPVMMeasureB_spectralBorelPVM,
    integral_diagMeasure_gramSqrt T hsa y
      (g := fun t => (fwdBoundedTransformFun t) ^ 2)
      (measurable_fwdBoundedTransformFun.pow_const 2)]
  have hjunk : RMKSpectral.diagMeasure B y {t : ℝ | 1 ≤ |t|} = 0 := by
    rw [← RMKSpectral.scalarPVMMeasureB_spectralBorelPVM]
    exact scalarPVMMeasureB_junk_eq_zero T hsa y
  have hae : ∀ᵐ t ∂(RMKSpectral.diagMeasure B y), |t| < 1 := by
    rw [MeasureTheory.ae_iff]
    have hset : {t : ℝ | ¬ |t| < 1} = {t : ℝ | 1 ≤ |t|} := by ext t; simp [not_lt]
    rw [hset]; exact hjunk
  have hcong : ∫ t, (Real.toNNReal (1 - t * t) : ℝ) * (fwdBoundedTransformFun t) ^ 2
        ∂(RMKSpectral.diagMeasure B y)
      = ∫ t, t ^ 2 ∂(RMKSpectral.diagMeasure B y) := by
    refine MeasureTheory.integral_congr_ae ?_
    filter_upwards [hae] with t ht
    have hpos : (0 : ℝ) < 1 - t ^ 2 := by nlinarith [abs_lt.mp ht]
    rw [Real.coe_toNNReal _ (by nlinarith), fwdBoundedTransformFun,
      div_pow, Real.sq_sqrt hpos.le]
    field_simp
  rw [hcong, sq]
  have hnorm : ‖(boundedTransformClm T hsa) y‖ * ‖(boundedTransformClm T hsa) y‖
      = ∫ t, ((ContinuousMap.id ℝ * ContinuousMap.id ℝ) • RMKSpectral.cutoff B) t
          ∂(RMKSpectral.diagMeasure B y) := RMKSpectral.norm_T_sq_eq_integral B y
  rw [hnorm]
  refine MeasureTheory.integral_congr_ae ?_
  have haesp : ∀ᵐ t ∂(RMKSpectral.diagMeasure B y), t ∈ spectrum ℝ B.toClm := by
    rw [MeasureTheory.ae_iff]
    convert RMKSpectral.diagMeasure_compl_spectrum B y using 1 <;> rfl
  filter_upwards [haesp] with t ht
  have hcut : RMKSpectral.cutoff B t = 1 := RMKSpectral.cutoff_eqOn_spectrum B t ht
  have hval : ((ContinuousMap.id ℝ * ContinuousMap.id ℝ) • RMKSpectral.cutoff B) t
      = (t * t) * RMKSpectral.cutoff B t := rfl
  rw [hval, hcut]
  ring

/-- **The energy identity, in `T`-form**: `∫ λ² dμ^T_x = ‖Tx‖²` for
`x = √S y`. Same theorem, with `B y` unfolded to `T(√S y)` — the shape the
axiom being superseded is stated in. -/
theorem energy_identity_on_range_T (y : H) :
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (gramSqrt T hsa y))
      = ‖T.toFun ⟨gramSqrt T hsa y, gramSqrt_maps_to_domain hsa y⟩‖ ^ 2 := by
  rw [energy_identity_on_range T hsa y, boundedTransformClm_apply hsa y]

/-! ### §7 — The energy identity on all of `D(T)` (s755)

s754 proved `∫ λ² dμ^T_x = ‖Tx‖²` for `x ∈ range √S` and said, in three
places, that `range √S` was not known to exhaust `D(T)`. s755's
`range_gramSqrt_eq_domain` closes that: the range **is** the domain. So the
scope caveat retires and the identity holds for every domain element.

The `↔` form follows for free in one direction — the integral is finite
because it equals a norm — and the other direction is the honest content of
`x ∉ D(T) → ∫ λ² dμ_x = ∞`, which is *not* proved here: `μ^T_x` is a finite
measure for every `x`, and `∫ λ² dμ^T_x` is a Bochner integral that Lean
assigns `0` when the integrand is not integrable. Stating the converse
honestly needs the `lintegral` form, and that is left for the next session
rather than papered over. -/

/-- **The energy identity**, on every element of `D(T)`.

This is the content of `constructSpectralPVM_domain_scalarMeasure_axiom`'s
norm clause, proved at its honest home and at full domain scope. -/
theorem energy_identity (x : T.domain) :
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (↑x : H))
      = ‖T.toFun x‖ ^ 2 := by
  obtain ⟨y, hy⟩ := mem_range_gramSqrt_of_mem_domain hsa x
  have hx : (⟨gramSqrt T hsa y, gramSqrt_maps_to_domain hsa y⟩ : T.domain) = x :=
    Subtype.ext hy
  rw [← hy, energy_identity_on_range_T T hsa y, hx]

/-- The finiteness half of the `↔`, for free: on the domain the energy
integral is a norm, hence finite. -/
theorem energy_integral_lt_top (x : T.domain) :
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (↑x : H)) < ‖T.toFun x‖ ^ 2 + 1 := by
  rw [energy_identity T hsa x]
  linarith

/-! ### §8 — The truncation family for the converse (s757)

What remains after §7 is the other direction: `x ∉ D(T) → ∫⁻ λ² dμ_x = ∞`.
By `range_gramSqrt_eq_domain` its contrapositive is *finite energy produces a
preimage under `√S`*, and the preimage is `(I − B²)^{-1/2} x` — an unbounded
symbol of `B`, so it has to be reached as a limit of bounded ones.

This section is the **vocabulary** that limit needs, and only that. It is
landed separately because s746's post-mortem named exactly this failure: an
argument gets priced and the vocabulary it will need does not.

**The design choice worth recording.** The obvious truncation clamps the
*value*, `min ((1 − t²)^{-1/2}) n`. That is discontinuous at `|t| = 1`: Lean's
`√` of a negative is `0`, so the function jumps from `n` to `0` there, and the
isometry `RMKSpectral.norm_cfcApply_sq_eq_integral` wants a `C(ℝ, ℝ)`. Padding
the *radicand* instead — `1 / √(max (1 − t²) (1/(n+1)²))` — keeps it
continuous, because the `max` holds the radicand at `1/(n+1)² > 0` and the
square root never reaches zero.

**What is NOT here**, named rather than implied: the per-truncation isometry
`‖fₙ(B)x‖² = ∫ fₙ² dμ_x`, the monotone-convergence passage
`∫ fₙ² dμ_x ↗ ∫ (1 − t²)⁻¹ dμ_x`, the Cauchy estimate that turns a finite
limit into a convergent sequence, and the identification of that limit's
image under `√S` with `x`. Supersession of
`constructSpectralPVM_domain_scalarMeasure_axiom` remains NOT claimed. -/

section Truncation

/-- The continuous truncation family for `(1 − t²)^{-1/2}`. Padding the
radicand rather than clamping the value is what keeps it continuous — see the
section docstring. Bounded by `n + 1`, and exactly `(1 − t²)^{-1/2}` once
`1/(n+1)² ≤ 1 − t²`. -/
def truncGram (n : ℕ) (t : ℝ) : ℝ :=
  1 / Real.sqrt (max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2))

theorem continuous_truncGram (n : ℕ) : Continuous (truncGram n) := by
  unfold truncGram
  have hpos : ∀ t : ℝ, 0 < max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2) := fun t =>
    lt_of_lt_of_le (by positivity) (le_max_right _ _)
  fun_prop (disch := intro t; exact (Real.sqrt_pos.mpr (hpos t)).ne')

theorem truncGram_nonneg (n : ℕ) (t : ℝ) : 0 ≤ truncGram n t := by
  unfold truncGram; positivity

/-- Bounded by `n + 1` — the bound that makes each `fₙ(B)` a bounded operator. -/
theorem truncGram_le (n : ℕ) (t : ℝ) : truncGram n t ≤ (n : ℝ) + 1 := by
  unfold truncGram
  have hn : (0 : ℝ) < (n : ℝ) + 1 := by positivity
  have hge : 1 / ((n : ℝ) + 1) ^ 2 ≤ max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2) :=
    le_max_right _ _
  have hs : 1 / ((n : ℝ) + 1)
      ≤ Real.sqrt (max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2)) := by
    have hsq : (1 : ℝ) / ((n : ℝ) + 1) ^ 2 = ((1 : ℝ) / ((n : ℝ) + 1)) ^ 2 := by
      rw [div_pow, one_pow]
    rw [show (1 : ℝ) / ((n : ℝ) + 1) = Real.sqrt (1 / ((n : ℝ) + 1) ^ 2) by
      rw [hsq, Real.sqrt_sq (by positivity)]]
    exact Real.sqrt_le_sqrt hge
  have hspos : 0 < Real.sqrt (max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2)) :=
    lt_of_lt_of_le (by positivity) hs
  rw [div_le_iff₀ hspos]
  calc (1 : ℝ) = ((n : ℝ) + 1) * (1 / ((n : ℝ) + 1)) := by field_simp
    _ ≤ ((n : ℝ) + 1) * Real.sqrt (max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2)) :=
        mul_le_mul_of_nonneg_left hs hn.le

/-- The companion family `gₙ = √(1 − t²)·fₙ` is bounded by `1` on the window —
the domination that will let its limit be taken under the integral. -/
theorem sqrt_mul_truncGram_le_one (n : ℕ) {t : ℝ} (ht : 0 ≤ 1 - t ^ 2) :
    Real.sqrt (1 - t ^ 2) * truncGram n t ≤ 1 := by
  unfold truncGram
  have hpos : 0 < Real.sqrt (max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2)) :=
    Real.sqrt_pos.mpr (lt_of_lt_of_le (by positivity) (le_max_right _ _))
  rw [mul_one_div, div_le_one hpos]
  exact Real.sqrt_le_sqrt (le_max_left _ _)

/-- **And it is eventually exactly `1`, not merely convergent.** Once
`1/(n+1)² ≤ 1 − t²` the `max` selects the radicand and the product telescopes.
An eventually-constant sequence is a much cheaper limit than a general one. -/
theorem sqrt_mul_truncGram_eq_one (n : ℕ) {t : ℝ}
    (ht : 1 / ((n : ℝ) + 1) ^ 2 ≤ 1 - t ^ 2) :
    Real.sqrt (1 - t ^ 2) * truncGram n t = 1 := by
  unfold truncGram
  rw [max_eq_left ht, mul_one_div, div_self]
  exact (Real.sqrt_pos.mpr (lt_of_lt_of_le (by positivity) ht)).ne'

/-- Every point of the **open** window is eventually exact. Together with
`scalarPVMMeasureB_junk_eq_zero` (§3) — which says the closed complement is
null — this is a.e. eventual exactness. -/
theorem exists_truncGram_exact {t : ℝ} (ht : |t| < 1) :
    ∃ n : ℕ, 1 / ((n : ℝ) + 1) ^ 2 ≤ 1 - t ^ 2 := by
  have hpos : 0 < 1 - t ^ 2 := by nlinarith [abs_lt.mp ht]
  obtain ⟨n, hn⟩ := exists_nat_gt (1 / Real.sqrt (1 - t ^ 2))
  refine ⟨n, ?_⟩
  have hs : 0 < Real.sqrt (1 - t ^ 2) := Real.sqrt_pos.mpr hpos
  have hn' : 1 / ((n : ℝ) + 1) ≤ Real.sqrt (1 - t ^ 2) := by
    rw [div_le_iff₀ (by positivity)]
    have hlt : 1 / Real.sqrt (1 - t ^ 2) < (n : ℝ) + 1 := by linarith
    rw [div_lt_iff₀ hs] at hlt
    linarith
  calc 1 / ((n : ℝ) + 1) ^ 2 = (1 / ((n : ℝ) + 1)) ^ 2 := by rw [div_pow, one_pow]
    _ ≤ (Real.sqrt (1 - t ^ 2)) ^ 2 := pow_le_pow_left₀ (by positivity) hn' 2
    _ = 1 - t ^ 2 := Real.sq_sqrt hpos.le

/-! ### §9 — The isometry and the two inequalities (s758)

Three of the four steps §8 listed now have their vocabulary. What this section
adds:

* the **per-truncation isometry** `‖fₙ(B)x‖² = ∫ fₙ² dμ_x`, obtained from
  `RMKSpectral.norm_cfcApply_sq_eq_integral` with the `cutoff` cleared a.e. on
  the spectrum — the fifth time this arc has run that step;
* **monotonicity** `fₙ ≤ fₘ` for `n ≤ m`: a smaller pad means a smaller `max`
  and hence a larger reciprocal;
* the **Cauchy inequality** `(a − b)² ≤ a² − b²` for `0 ≤ b ≤ a`, which is what
  turns a bounded monotone sequence of *norms* into a Cauchy sequence of
  *vectors*. It is the same move `ClampedIntegral.lean` makes at s731 for the
  clamp family, and it is why the argument needs no ε-management: applied to
  the isometry it gives `‖fₘ(B)x − fₙ(B)x‖² ≤ ∫fₘ² − ∫fₙ²` directly.

**The shape of what remains**, now that the pieces are visible. `fₙ²` is
monotone with pointwise supremum `(1 − t²)⁻¹` on the open window and `∞` on the
null junk set, so `lintegral_iSup` gives
`∫⁻ fₙ² dμ ↗ ∫⁻ (1 − t²)⁻¹ dμ = ‖x‖² + ∫⁻ φ² dμ`. Finite energy therefore
bounds `‖fₙ(B)x‖`, the inequality above makes the sequence Cauchy, and its
limit `y` satisfies `√S y = x` because `√(1−t²)·fₙ → 1` a.e. — *eventually
exactly*, by `sqrt_mul_truncGram_eq_one`.

**Still NOT here**: the `lintegral` monotone-convergence step and the limit
identification. Supersession of
`constructSpectralPVM_domain_scalarMeasure_axiom` remains NOT claimed. -/

section Isometry

/-- **The per-truncation isometry.** `‖fₙ(B)x‖² = ∫ fₙ² dμ_x`. -/
theorem norm_cfcApply_truncGram_sq (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] (x : H) (n : ℕ) :
    ‖((boundedTransform T hsa).cfcApply (truncGram n)).toClm x‖ ^ 2
      = ∫ t, (truncGram n t) ^ 2
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  set B := boundedTransform T hsa with hBdef
  set f : C(ℝ, ℝ) := ⟨truncGram n, continuous_truncGram n⟩ with hfdef
  have hiso := RMKSpectral.norm_cfcApply_sq_eq_integral B f x
  rw [sq, show ((B.cfcApply (truncGram n)).toClm x)
      = ((B.cfcApply ⇑f).toClm x) from rfl, hiso]
  refine MeasureTheory.integral_congr_ae ?_
  have haesp : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x), t ∈ spectrum ℝ B.toClm := by
    rw [MeasureTheory.ae_iff]
    convert RMKSpectral.diagMeasure_compl_spectrum B x using 1 <;> rfl
  filter_upwards [haesp] with t ht
  have hcut : RMKSpectral.cutoff B t = 1 := RMKSpectral.cutoff_eqOn_spectrum B t ht
  have hval : ((f * f) • RMKSpectral.cutoff B) t
      = (truncGram n t * truncGram n t) * RMKSpectral.cutoff B t := rfl
  rw [hval, hcut, sq]
  ring

/-- **Monotone in `n`** — a smaller pad gives a smaller `max`, hence a larger
reciprocal. -/
theorem truncGram_mono {n m : ℕ} (hnm : n ≤ m) (t : ℝ) :
    truncGram n t ≤ truncGram m t := by
  unfold truncGram
  have hpad : 1 / ((m : ℝ) + 1) ^ 2 ≤ 1 / ((n : ℝ) + 1) ^ 2 := by
    apply one_div_le_one_div_of_le (by positivity)
    have hle : (n : ℝ) ≤ (m : ℝ) := by exact_mod_cast hnm
    nlinarith
  have hmax : max (1 - t ^ 2) (1 / ((m : ℝ) + 1) ^ 2)
      ≤ max (1 - t ^ 2) (1 / ((n : ℝ) + 1) ^ 2) := max_le_max le_rfl hpad
  have hposm : 0 < Real.sqrt (max (1 - t ^ 2) (1 / ((m : ℝ) + 1) ^ 2)) :=
    Real.sqrt_pos.mpr (lt_of_lt_of_le (by positivity) (le_max_right _ _))
  exact one_div_le_one_div_of_le hposm (Real.sqrt_le_sqrt hmax)

/-- **The Cauchy inequality**: `(a − b)² ≤ a² − b²` for `0 ≤ b ≤ a`.

Applied to the isometry it reads `‖fₘ(B)x − fₙ(B)x‖² ≤ ∫fₘ² − ∫fₙ²`, so a
bounded monotone sequence of norms makes the vectors Cauchy with no
ε-management. Same move as `ClampedIntegral.lean` (s731) for the clamp
family. -/
theorem sub_sq_le_sq_sub_sq {a b : ℝ} (hb : 0 ≤ b) (hba : b ≤ a) :
    (a - b) ^ 2 ≤ a ^ 2 - b ^ 2 := by nlinarith

/-! ### §10 — The dominating bound, and a plan that was heavier than needed (s759)

§9 ended by describing the next step as a `lintegral` monotone-convergence
passage: identify `⨆ₙ fₙ²` with `(1 − t²)⁻¹` and pass the integral to the
limit. **That is not needed.** The Cauchy argument only requires the sequence
of integrals to be *monotone and bounded*; the supremum never has to be
identified, and an upper bound is enough.

And the upper bound is pointwise on the open window: `fₙ² ≤ (1 − t²)⁻¹` simply
because the `max` in the denominator is at least the radicand. Combined with
`(1 − t²)⁻¹ = 1 + φ²` it reads `fₙ² ≤ 1 + φ²`, whose integral is
`‖x‖² + energy` — finite exactly when the energy is. The junk set is null
(§3), so a.e. is enough.

This is the fourth time in this arc that the remedy was lighter than the plan
(s754's `engine_eq` for the ladder, s755's factorisation for the inverse,
s757's padding for the clamp, and this). The pattern is worth naming: **a plan
written while the pieces are still missing tends to describe the strongest
step you can imagine needing, not the weakest one that suffices.**

Recorded anyway, because it is true and cheap: the family is *eventually
exactly* `(1 − t²)⁻¹`, not merely increasing to it — the same phenomenon as
`sqrt_mul_truncGram_eq_one`. -/

section Domination

/-- Eventually **exactly** `(1 − t²)⁻¹`, once the pad is small enough. -/
theorem truncGram_sq_eq_of_le (n : ℕ) {t : ℝ}
    (ht : 1 / ((n : ℝ) + 1) ^ 2 ≤ 1 - t ^ 2) :
    truncGram n t ^ 2 = (1 - t ^ 2)⁻¹ := by
  have hpos : 0 < 1 - t ^ 2 := lt_of_lt_of_le (by positivity) ht
  unfold truncGram
  rw [max_eq_left ht, div_pow, one_pow, Real.sq_sqrt hpos.le, inv_eq_one_div]

/-- The identity that turns the bound into the energy: on the open window,
`(1 − t²)⁻¹ = 1 + φ(t)²`. -/
theorem inv_one_sub_sq_eq {t : ℝ} (ht : |t| < 1) :
    (1 - t ^ 2)⁻¹ = 1 + (fwdBoundedTransformFun t) ^ 2 := by
  have hpos : 0 < 1 - t ^ 2 := by nlinarith [abs_lt.mp ht]
  unfold fwdBoundedTransformFun
  rw [div_pow, Real.sq_sqrt hpos.le]
  field_simp
  ring

/-- **The dominating bound** — all the Cauchy argument needs. `fₙ² ≤ 1 + φ²`
on the open window, because the `max` is at least the radicand; and `1 + φ²`
integrates to `‖x‖² + energy`. -/
theorem truncGram_sq_le (n : ℕ) {t : ℝ} (ht : |t| < 1) :
    truncGram n t ^ 2 ≤ 1 + (fwdBoundedTransformFun t) ^ 2 := by
  have hpos : 0 < 1 - t ^ 2 := by nlinarith [abs_lt.mp ht]
  rw [← inv_one_sub_sq_eq ht]
  unfold truncGram
  rw [div_pow, one_pow,
    Real.sq_sqrt (le_trans (by positivity) (le_max_right _ _)), inv_eq_one_div]
  exact one_div_le_one_div_of_le hpos (le_max_left _ _)

/-- The squares are monotone too, so `monotone + bounded` applies to the
integrals directly. -/
theorem truncGram_sq_mono {n m : ℕ} (hnm : n ≤ m) (t : ℝ) :
    truncGram n t ^ 2 ≤ truncGram m t ^ 2 :=
  pow_le_pow_left₀ (truncGram_nonneg n t) (truncGram_mono hnm t) 2

/-! ### §11 — Monotone and bounded, at the level of the integrals (s760)

§10 said the Cauchy argument needs the integrals monotone and bounded. This
section supplies both, plus the integrability that makes `integral_mono`
applicable at all.

Before writing it, the s759 plan was re-read against the finished pieces — the
four-for-four habit — and **no lighter route was found this time**. The limit is
genuinely required: s755's trick (build the preimage from `(T − i)x`) uses `Tx`,
which is exactly what is unavailable here, since whether `x ∈ D(T)` is what the
converse is proving.

What remains after this section: `monotone + bounded ⇒ convergent` in `ℝ`, then
`sub_sq_le_sq_sub_sq` with the isometry to make `(fₙ(B)x)` Cauchy, then the
limit and its identification via `sqrt_mul_truncGram_eq_one`. Supersession of
`constructSpectralPVM_domain_scalarMeasure_axiom` remains NOT claimed. -/

section Bounds

variable (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]

/-- Each `fₙ²` is integrable — bounded by `(n+1)²` against a finite measure. -/
theorem integrable_truncGram_sq (x : H) (n : ℕ) :
    MeasureTheory.Integrable (fun t => truncGram n t ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  refine MeasureTheory.Integrable.mono'
    (MeasureTheory.integrable_const (((n : ℝ) + 1) ^ 2)) ?_ ?_
  · exact ((continuous_truncGram n).pow 2).aestronglyMeasurable
  · filter_upwards with t
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    exact pow_le_pow_left₀ (truncGram_nonneg n t) (truncGram_le n t) 2

/-- The integrals are monotone in `n`. -/
theorem integral_truncGram_sq_mono (x : H) {n m : ℕ} (hnm : n ≤ m) :
    ∫ t, truncGram n t ^ 2 ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x)
      ≤ ∫ t, truncGram m t ^ 2
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) :=
  MeasureTheory.integral_mono (integrable_truncGram_sq T hsa x n)
    (integrable_truncGram_sq T hsa x m) (fun t => truncGram_sq_mono hnm t)

/-- Total mass: `∫ 1 dμ_x = ‖x‖²`. -/
theorem integral_one_diagMeasure (x : H) :
    ∫ _t, (1 : ℝ) ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x)
      = ‖x‖ * ‖x‖ := by
  rw [MeasureTheory.integral_const, smul_eq_mul, mul_one,
    MeasureTheory.measureReal_def,
    RMKSpectral.diagMeasure_univ (boundedTransform T hsa) x,
    ENNReal.toReal_ofReal (by positivity)]

/-- **The ceiling**: `∫ fₙ² ≤ ‖x‖² + energy`, uniformly in `n`, whenever the
energy is finite. With `integral_truncGram_sq_mono` this is the
monotone-and-bounded hypothesis the Cauchy argument consumes. -/
theorem integral_truncGram_sq_le (x : H) (n : ℕ)
    (hint : MeasureTheory.Integrable (fun t => (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x)) :
    ∫ t, truncGram n t ^ 2 ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x)
      ≤ ‖x‖ * ‖x‖ + ∫ t, (fwdBoundedTransformFun t) ^ 2
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  set B := boundedTransform T hsa with hBdef
  have hjunk : RMKSpectral.diagMeasure B x {t : ℝ | 1 ≤ |t|} = 0 := by
    rw [← RMKSpectral.scalarPVMMeasureB_spectralBorelPVM]
    exact scalarPVMMeasureB_junk_eq_zero T hsa x
  have hae : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x), |t| < 1 := by
    rw [MeasureTheory.ae_iff]
    have hset : {t : ℝ | ¬ |t| < 1} = {t : ℝ | 1 ≤ |t|} := by ext t; simp [not_lt]
    rw [hset]; exact hjunk
  have hbound : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x),
      truncGram n t ^ 2 ≤ 1 + (fwdBoundedTransformFun t) ^ 2 := by
    filter_upwards [hae] with t ht using truncGram_sq_le n ht
  have hsum : MeasureTheory.Integrable
      (fun t => 1 + (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure B x) :=
    (MeasureTheory.integrable_const (1 : ℝ)).add hint
  calc ∫ t, truncGram n t ^ 2 ∂(RMKSpectral.diagMeasure B x)
      ≤ ∫ t, (1 + (fwdBoundedTransformFun t) ^ 2)
          ∂(RMKSpectral.diagMeasure B x) :=
        MeasureTheory.integral_mono_ae (integrable_truncGram_sq T hsa x n)
          hsum hbound
    _ = ‖x‖ * ‖x‖ + ∫ t, (fwdBoundedTransformFun t) ^ 2
          ∂(RMKSpectral.diagMeasure B x) := by
        rw [MeasureTheory.integral_add
          (MeasureTheory.integrable_const (1 : ℝ)) hint]
        congr 1
        exact integral_one_diagMeasure T hsa x

/-! ### §12 — The Cauchy estimate (s761)

`‖fₘ(B)x − fₙ(B)x‖² ≤ ∫fₘ² − ∫fₙ²`, which with §11's monotone-and-bounded
integrals makes `(fₙ(B)x)` a Cauchy sequence.

Two things worth recording about how it was built.

**The wrapper trap, documented and walked into anyway.** The difference step
needs `cfc_sub`, and `PVMBridge.cfcApply_smul`'s docstring says plainly that
the raw `cfc` lemmas need the `ContinuousFunctionalCalculus ℝ (H →L[ℂ] H)
IsSelfAdjoint` instance resolved in *that* file's context, so downstream files
route through the wrappers. The wrapper family had `add`, `mul`, `smul`,
`congr`, `zero`, `one` — and no `sub`. The fix was to add the missing wrapper
where the instance lives (`PVMBridge.cfcApply_sub`, s761), not to fight the
instance here.

**Composition, not cost, was the performance wall.** All three pieces below
compile in well under the default heartbeat budget *separately*. Assembled
into a single `calc`, the elaborator diverged at `whnf` and stayed diverged at
four times the budget — so it was a unification pathology, not expense. Stating
them as named lemmas and composing with `.trans` costs nothing and removes it.
Raising `maxHeartbeats` would have hidden a wall rather than removed one. -/

section Cauchy

variable (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]

/-- The isometry at a **general** continuous symbol — `norm_cfcApply_truncGram_sq`
generalised, which is what the difference symbol needs. -/
theorem norm_cfcApply_sq (x : H) (g : ℝ → ℝ) (hg : Continuous g) :
    ‖((boundedTransform T hsa).cfcApply g).toClm x‖ ^ 2
      = ∫ t, (g t) ^ 2
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  set B := boundedTransform T hsa with hBdef
  set f : C(ℝ, ℝ) := ⟨g, hg⟩ with hfdef
  have hiso := RMKSpectral.norm_cfcApply_sq_eq_integral B f x
  rw [sq, show ((B.cfcApply g).toClm x) = ((B.cfcApply ⇑f).toClm x) from rfl, hiso]
  refine MeasureTheory.integral_congr_ae ?_
  have haesp : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x), t ∈ spectrum ℝ B.toClm := by
    rw [MeasureTheory.ae_iff]
    convert RMKSpectral.diagMeasure_compl_spectrum B x using 1 <;> rfl
  filter_upwards [haesp] with t ht
  have hcut : RMKSpectral.cutoff B t = 1 := RMKSpectral.cutoff_eqOn_spectrum B t ht
  have hval : ((f * f) • RMKSpectral.cutoff B) t
      = (g t * g t) * RMKSpectral.cutoff B t := rfl
  rw [hval, hcut, sq]
  ring

/-- The difference of the vectors is the vector of the difference symbol. -/
theorem cfcApply_truncGram_sub (x : H) (n m : ℕ) :
    ((boundedTransform T hsa).cfcApply (truncGram m)).toClm x
      - ((boundedTransform T hsa).cfcApply (truncGram n)).toClm x
      = ((boundedTransform T hsa).cfcApply
          (fun t => truncGram m t - truncGram n t)).toClm x := by
  rw [BoundedSelfAdjoint.cfcApply_sub (boundedTransform T hsa) (truncGram m)
    (truncGram n) (continuous_truncGram m).continuousOn
    (continuous_truncGram n).continuousOn, ContinuousLinearMap.sub_apply]

/-- The isometry, read at the difference symbol. -/
theorem norm_sub_cfcApply_truncGram_sq (x : H) (n m : ℕ) :
    ‖((boundedTransform T hsa).cfcApply (truncGram m)).toClm x
      - ((boundedTransform T hsa).cfcApply (truncGram n)).toClm x‖ ^ 2
      = ∫ t, (truncGram m t - truncGram n t) ^ 2
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  rw [cfcApply_truncGram_sub T hsa x n m]
  exact norm_cfcApply_sq T hsa x _
    ((continuous_truncGram m).sub (continuous_truncGram n))

/-- The integral comparison, from the pointwise `sub_sq_le_sq_sub_sq`. -/
theorem integral_truncGram_sub_sq_le (x : H) {n m : ℕ} (hnm : n ≤ m) :
    (∫ t, (truncGram m t - truncGram n t) ^ 2
        ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x))
      ≤ (∫ t, truncGram m t ^ 2
            ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x))
        - ∫ t, truncGram n t ^ 2
            ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  have hptwise : ∀ t, (truncGram m t - truncGram n t) ^ 2
      ≤ truncGram m t ^ 2 - truncGram n t ^ 2 := fun t =>
    sub_sq_le_sq_sub_sq (truncGram_nonneg n t) (truncGram_mono hnm t)
  have hsub := (integrable_truncGram_sq T hsa x m).sub
    (integrable_truncGram_sq T hsa x n)
  have hint_diff : MeasureTheory.Integrable
      (fun t => (truncGram m t - truncGram n t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
    refine MeasureTheory.Integrable.mono' hsub
      (((continuous_truncGram m).sub
        (continuous_truncGram n)).pow 2).aestronglyMeasurable ?_
    filter_upwards with t
    rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    exact hptwise t
  rw [← MeasureTheory.integral_sub (integrable_truncGram_sq T hsa x m)
    (integrable_truncGram_sq T hsa x n)]
  exact MeasureTheory.integral_mono hint_diff hsub hptwise

/-- **The Cauchy estimate.** With §11's monotone-and-bounded integrals, this
makes `(fₙ(B)x)` a Cauchy sequence. -/
theorem norm_sub_cfcApply_truncGram_sq_le (x : H) {n m : ℕ} (hnm : n ≤ m) :
    ‖((boundedTransform T hsa).cfcApply (truncGram m)).toClm x
      - ((boundedTransform T hsa).cfcApply (truncGram n)).toClm x‖ ^ 2
      ≤ (∫ t, truncGram m t ^ 2
            ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x))
        - ∫ t, truncGram n t ^ 2
            ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) :=
  (norm_sub_cfcApply_truncGram_sq T hsa x n m).le.trans
    (integral_truncGram_sub_sq_le T hsa x hnm)

/-- The integrals are bounded above, packaged for `ciSup`. -/
theorem bddAbove_integral_truncGram_sq (x : H)
    (hint : MeasureTheory.Integrable (fun t => (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x)) :
    BddAbove (Set.range (fun n : ℕ => ∫ t, truncGram n t ^ 2
      ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x))) := by
  refine ⟨‖x‖ * ‖x‖ + ∫ t, (fwdBoundedTransformFun t) ^ 2
      ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x), ?_⟩
  rintro y ⟨n, rfl⟩
  exact integral_truncGram_sq_le T hsa x n hint

/-- **The approximating vectors are Cauchy.** Monotone-and-bounded integrals
(§11) plus the Cauchy estimate (§12): pick `N` with `⨆ aₖ − ε² < a_N`, and for
`n ≥ N` the estimate gives `‖vₙ − v_N‖² ≤ aₙ − a_N ≤ ⨆ aₖ − a_N < ε²`. -/
theorem cauchySeq_cfcApply_truncGram (x : H)
    (hint : MeasureTheory.Integrable (fun t => (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x)) :
    CauchySeq (fun n : ℕ =>
      ((boundedTransform T hsa).cfcApply (truncGram n)).toClm x) := by
  set a : ℕ → ℝ := fun n => ∫ t, truncGram n t ^ 2
    ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) with ha
  have hbdd : BddAbove (Set.range a) :=
    bddAbove_integral_truncGram_sq T hsa x hint
  rw [Metric.cauchySeq_iff']
  intro ε hε
  have hlt : (⨆ n, a n) - ε ^ 2 < ⨆ n, a n := by nlinarith
  obtain ⟨N, hN⟩ := exists_lt_of_lt_ciSup hlt
  refine ⟨N, fun n hn => ?_⟩
  have hest : ‖((boundedTransform T hsa).cfcApply (truncGram n)).toClm x
      - ((boundedTransform T hsa).cfcApply (truncGram N)).toClm x‖ ^ 2
      ≤ a n - a N := norm_sub_cfcApply_truncGram_sq_le T hsa x hn
  have hle : a n ≤ ⨆ k, a k := le_ciSup hbdd n
  rw [dist_eq_norm]
  nlinarith [norm_nonneg (((boundedTransform T hsa).cfcApply (truncGram n)).toClm x
    - ((boundedTransform T hsa).cfcApply (truncGram N)).toClm x)]

/-- **The limit exists**, because `H` is complete. What remains of the converse
is to identify it: `√S y = x`, for which `sqrt_mul_truncGram_eq_one` (§8) says
the companion family is a.e. *eventually exactly* `1`. -/
theorem exists_limit_cfcApply_truncGram (x : H)
    (hint : MeasureTheory.Integrable (fun t => (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x)) :
    ∃ y : H, Filter.Tendsto
      (fun n : ℕ => ((boundedTransform T hsa).cfcApply (truncGram n)).toClm x)
      Filter.atTop (nhds y) :=
  cauchySeq_tendsto_of_complete (cauchySeq_cfcApply_truncGram T hsa x hint)

/-! ### §13 — the identification `√S y = x` (s765)

The converse's last step, assembled from committed vocabulary only:
`√S ∘ fₙ(B) = (√(1−t²)·fₙ)(B)` (`cfcApply_mul` through `gramSqrt_eq_cfcApply`),
the companion symbol is a.e. *eventually exactly* `1`
(`sqrt_mul_truncGram_eq_one` on the open window, which carries full measure by
§3's junk hygiene), so dominated convergence — dominator the constant `1`,
because the companion sits in `[0, 1]` on the window — sends
`‖√S vₙ − x‖² = ∫ (gₙ − 1)² dμₓ` to zero. Continuity of `√S` then identifies
the §12 Cauchy limit: `√S y = x`.

Statement finding of the recheck (s765): the *identification* half needs no
integrability hypothesis at all — `√S vₙ → x` holds for EVERY `x`; only the
existence of the limit `y` (§12) consumes `hint`. The carried s762 sentence
had not noticed this split. -/

/-- The companion symbol `gₙ = √(1 − t²)·fₙ` is continuous. -/
theorem continuous_sqrt_one_sub_mul_truncGram (n : ℕ) :
    Continuous (fun t : ℝ => Real.sqrt (1 - t * t) * truncGram n t) :=
  (Real.continuous_sqrt.comp
    (continuous_const.sub (continuous_id.mul continuous_id))).mul
    (continuous_truncGram n)

/-- **`√S` against the truncation vector is the companion-symbol vector** —
`gramSqrt_eq_cfcApply` composed with `cfcApply_mul`. -/
theorem gramSqrt_cfcApply_truncGram (x : H) (n : ℕ) :
    gramSqrt T hsa (((boundedTransform T hsa).cfcApply (truncGram n)).toClm x)
      = ((boundedTransform T hsa).cfcApply
          (fun t => Real.sqrt (1 - t * t) * truncGram n t)).toClm x := by
  set B := boundedTransform T hsa with hB
  have hf : ContinuousOn (fun t : ℝ => Real.sqrt (1 - t * t))
      (spectrum ℝ B.toClm) :=
    (Real.continuous_sqrt.comp
      (continuous_const.sub (continuous_id.mul continuous_id))).continuousOn
  have hg : ContinuousOn (truncGram n) (spectrum ℝ B.toClm) :=
    (continuous_truncGram n).continuousOn
  rw [B.cfcApply_mul _ _ hf hg, ContinuousLinearMap.mul_apply,
    gramSqrt_eq_cfcApply hsa]

/-- The defect from `x`, in norm-squared, is the companion-defect integral —
`cfcApply_sub` against the constant symbol `1`, then the §12 isometry. -/
theorem norm_gramSqrt_cfcApply_truncGram_sub_sq (x : H) (n : ℕ) :
    ‖gramSqrt T hsa
        (((boundedTransform T hsa).cfcApply (truncGram n)).toClm x) - x‖ ^ 2
      = ∫ t, (Real.sqrt (1 - t * t) * truncGram n t - 1) ^ 2
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  set B := boundedTransform T hsa with hB
  have hcomp : Continuous (fun t : ℝ => Real.sqrt (1 - t * t) * truncGram n t) :=
    continuous_sqrt_one_sub_mul_truncGram n
  have hdiff : ((B.cfcApply
        (fun t => Real.sqrt (1 - t * t) * truncGram n t)).toClm x) - x
      = (B.cfcApply
          (fun t => Real.sqrt (1 - t * t) * truncGram n t - 1)).toClm x := by
    rw [B.cfcApply_sub _ _ hcomp.continuousOn continuousOn_const,
      ContinuousLinearMap.sub_apply, B.cfcApply_one,
      ContinuousLinearMap.one_apply]
  rw [gramSqrt_cfcApply_truncGram T hsa x n, hdiff]
  exact norm_cfcApply_sq T hsa x _ (hcomp.sub continuous_const)

/-- **The defect integral vanishes.** Every point of the open window is
eventually exact (§8), the window carries full measure (§3), and on it the
companion sits in `[0, 1]`, so the squared defect is dominated by `1` —
dominated convergence over the finite measure `μₓ`. No integrability
hypothesis on `x` is needed. -/
theorem tendsto_integral_companion_defect (x : H) :
    Filter.Tendsto (fun n : ℕ =>
        ∫ t, (Real.sqrt (1 - t * t) * truncGram n t - 1) ^ 2
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) x))
      Filter.atTop (nhds 0) := by
  set B := boundedTransform T hsa with hB
  have hjunk : RMKSpectral.diagMeasure B x {t : ℝ | 1 ≤ |t|} = 0 := by
    rw [← RMKSpectral.scalarPVMMeasureB_spectralBorelPVM]
    exact scalarPVMMeasureB_junk_eq_zero T hsa x
  have hae : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x), |t| < 1 := by
    rw [MeasureTheory.ae_iff]
    have hset : {t : ℝ | ¬ |t| < 1} = {t : ℝ | 1 ≤ |t|} := by ext t; simp [not_lt]
    rw [hset]; exact hjunk
  have hmeas : ∀ n : ℕ, MeasureTheory.AEStronglyMeasurable
      (fun t => (Real.sqrt (1 - t * t) * truncGram n t - 1) ^ 2)
      (RMKSpectral.diagMeasure B x) := fun n =>
    (((continuous_sqrt_one_sub_mul_truncGram n).sub continuous_const).pow
      2).aestronglyMeasurable
  have hbound : ∀ n : ℕ, ∀ᵐ t ∂(RMKSpectral.diagMeasure B x),
      ‖(Real.sqrt (1 - t * t) * truncGram n t - 1) ^ 2‖ ≤ (1 : ℝ) := by
    intro n
    filter_upwards [hae] with t ht
    have ht2 : (0 : ℝ) ≤ 1 - t ^ 2 := by nlinarith [abs_lt.mp ht]
    have hle : Real.sqrt (1 - t ^ 2) * truncGram n t ≤ 1 :=
      sqrt_mul_truncGram_le_one n ht2
    have hge : (0 : ℝ) ≤ Real.sqrt (1 - t ^ 2) * truncGram n t :=
      mul_nonneg (Real.sqrt_nonneg _) (truncGram_nonneg n t)
    have htt : (1 : ℝ) - t * t = 1 - t ^ 2 := by ring
    rw [htt, Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    nlinarith [hle, hge]
  have hlim : ∀ᵐ t ∂(RMKSpectral.diagMeasure B x),
      Filter.Tendsto (fun n : ℕ =>
        (Real.sqrt (1 - t * t) * truncGram n t - 1) ^ 2)
        Filter.atTop (nhds 0) := by
    filter_upwards [hae] with t ht
    obtain ⟨N, hN⟩ := exists_truncGram_exact ht
    refine tendsto_atTop_of_eventually_const (i₀ := N) (fun n hn => ?_)
    have hcast : ((N : ℝ) + 1) ^ 2 ≤ ((n : ℝ) + 1) ^ 2 := by
      have : ((N : ℝ)) ≤ (n : ℝ) := Nat.cast_le.mpr hn
      nlinarith [Nat.cast_nonneg (α := ℝ) N]
    have hmono : 1 / ((n : ℝ) + 1) ^ 2 ≤ 1 / ((N : ℝ) + 1) ^ 2 :=
      one_div_le_one_div_of_le (by positivity) hcast
    have hexact : Real.sqrt (1 - t ^ 2) * truncGram n t = 1 :=
      sqrt_mul_truncGram_eq_one n (hmono.trans hN)
    have htt : (1 : ℝ) - t * t = 1 - t ^ 2 := by ring
    rw [htt, hexact]
    ring
  have hdct := MeasureTheory.tendsto_integral_of_dominated_convergence
    (F := fun (n : ℕ) (t : ℝ) =>
      (Real.sqrt (1 - t * t) * truncGram n t - 1) ^ 2)
    (f := fun _ => (0 : ℝ)) (bound := fun _ => (1 : ℝ))
    hmeas (MeasureTheory.integrable_const 1) hbound hlim
  simpa using hdct

/-- **`√S vₙ → x`, for every `x`** — the identification half, hypothesis-free:
the defect integral vanishes, so the norms do. -/
theorem tendsto_gramSqrt_cfcApply_truncGram (x : H) :
    Filter.Tendsto (fun n : ℕ => gramSqrt T hsa
        (((boundedTransform T hsa).cfcApply (truncGram n)).toClm x))
      Filter.atTop (nhds x) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have hsq : Filter.Tendsto (fun n : ℕ => ‖gramSqrt T hsa
      (((boundedTransform T hsa).cfcApply (truncGram n)).toClm x) - x‖ ^ 2)
      Filter.atTop (nhds 0) := by
    have hcongr := tendsto_integral_companion_defect T hsa x
    exact hcongr.congr
      (fun n => (norm_gramSqrt_cfcApply_truncGram_sub_sq T hsa x n).symm)
  have hroot : Filter.Tendsto (fun n : ℕ => Real.sqrt (‖gramSqrt T hsa
      (((boundedTransform T hsa).cfcApply (truncGram n)).toClm x) - x‖ ^ 2))
      Filter.atTop (nhds (Real.sqrt 0)) :=
    (Real.continuous_sqrt.tendsto 0).comp hsq
  simpa [Real.sqrt_sq (norm_nonneg _)] using hroot

/-- **THE CONVERSE, identified.** Finite transported energy puts `x` in the
range of `√S`: the truncation vectors converge by §12's completeness argument,
and the identification names their limit's image — `√S y = x`.

Companion to `energy_identity` (§7): together they are the two directions of
`x ∈ D(T) ↔ ∫ λ² dμₓ < ∞` at the level of `range (gramSqrt)`; the `↔` itself
is the next brick, and supersession of
`constructSpectralPVM_domain_scalarMeasure_axiom` is claimed only after it
lands (s746 discipline). -/
theorem exists_gramSqrt_eq_of_integrable (x : H)
    (hint : MeasureTheory.Integrable (fun t => (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x)) :
    ∃ y : H, gramSqrt T hsa y = x := by
  obtain ⟨y, hy⟩ := exists_limit_cfcApply_truncGram T hsa x hint
  refine ⟨y, ?_⟩
  have h1 : Filter.Tendsto (fun n : ℕ => gramSqrt T hsa
      (((boundedTransform T hsa).cfcApply (truncGram n)).toClm x))
      Filter.atTop (nhds (gramSqrt T hsa y)) :=
    ((gramSqrt T hsa).continuous.tendsto y).comp hy
  exact tendsto_nhds_unique h1 (tendsto_gramSqrt_cfcApply_truncGram T hsa x)

/-! ### §14 — the lifted scalar measure is the pushforward, and the `↔` (s766)

Two names for one object, repaired at source (the prop-2026-07-29-004
precedent): the forward side of the domain characterization (§7) speaks
`scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x` in the symbol `λ²`;
the converse (§13) speaks `diagMeasure (boundedTransform T hsa) x` in the
symbol `fwd(t)²`. They are the SAME integrability statement because the
lifted scalar measure IS the pushforward of the diagonal measure under
`fwdBoundedTransformFun` — proved here, then consumed by the `↔`.

Forward integrability is NOT the §7 value statement: a Bochner integral's
value is defined even for non-integrable integrands, so `energy_identity`
alone does not give `Integrable`. The §5 density law does: for `x = √S y`,
`dμₓ = (1 − t²) dμ_y`, and `fwd(t)² · (1 − t²) = t² ≤ 1` on the
full-measure window (`inv_one_sub_sq_eq`), so the transported second moment
is dominated by `1` against a finite measure.

**Supersession is NOT claimed here** (tenth session of the s746 withholding).
The legacy `constructSpectralPVM_domain_scalarMeasure_axiom` states an
integer-grid `BddAbove` characterization over `constructSpectralPVM`;
relating THAT form to this native one is entangled with the `represents`
design decisions filed as prop-2026-07-23-002 / prop-2026-07-27-001 —
blocked-on-decision, not blocked-on-work. -/

/-- **The lifted scalar measure is the pushforward of the DIAGONAL measure**
— the s748 Born-rule pushforward (`scalarPVMMeasureB_spectralBorelPVMUnbounded`,
line ~373) with its inner measure named by the RMK identity. The two-name
repair is exactly this composition: nothing new is proved, the two existing
names are tied. -/
theorem scalarPVMMeasureB_lift_eq_map_diagMeasure (x : H) :
    BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x
      = (RMKSpectral.diagMeasure (boundedTransform T hsa) x).map
          fwdBoundedTransformFun := by
  rw [scalarPVMMeasureB_spectralBorelPVMUnbounded T hsa x,
    RMKSpectral.scalarPVMMeasureB_spectralBorelPVM]

/-- Integrability transport across the bridge: `λ²` against the lifted
measure is `fwd(t)²` against the diagonal measure. -/
theorem integrable_sq_lift_iff (x : H) :
    MeasureTheory.Integrable (fun lam : ℝ => lam ^ 2)
        (BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x)
      ↔ MeasureTheory.Integrable
          (fun t => (fwdBoundedTransformFun t) ^ 2)
          (RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  rw [scalarPVMMeasureB_lift_eq_map_diagMeasure T hsa x]
  exact MeasureTheory.integrable_map_measure
    (continuous_pow 2).aestronglyMeasurable
    measurable_fwdBoundedTransformFun.aemeasurable

/-- **Forward integrability.** On the domain the transported second moment is
genuinely integrable: writing `x = √S y` (§5's `range_gramSqrt_eq_domain`),
the density law turns `fwd² dμₓ` into `fwd²·(1 − t²) dμ_y = t² dμ_y ≤ 1·dμ_y`. -/
theorem integrable_fwd_sq_of_mem_domain (x : H)
    (hx : x ∈ (T.domain : Set H)) :
    MeasureTheory.Integrable (fun t => (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x) := by
  have hxr : x ∈ Set.range (gramSqrt T hsa) :=
    (range_gramSqrt_eq_domain hsa).symm ▸ hx
  obtain ⟨y, rfl⟩ := hxr
  rw [diagMeasure_gramSqrt_withDensity T hsa y,
    MeasureTheory.integrable_withDensity_iff (by measurability)
      (MeasureTheory.ae_of_all _ (fun t => ENNReal.coe_lt_top))]
  have hjunk : RMKSpectral.diagMeasure (boundedTransform T hsa) y
      {t : ℝ | 1 ≤ |t|} = 0 := by
    rw [← RMKSpectral.scalarPVMMeasureB_spectralBorelPVM]
    exact scalarPVMMeasureB_junk_eq_zero T hsa y
  have hae : ∀ᵐ t ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) y),
      |t| < 1 := by
    rw [MeasureTheory.ae_iff]
    have hset : {t : ℝ | ¬ |t| < 1} = {t : ℝ | 1 ≤ |t|} := by ext t; simp [not_lt]
    rw [hset]; exact hjunk
  refine MeasureTheory.Integrable.mono'
    (MeasureTheory.integrable_const (1 : ℝ)) ?_ ?_
  · exact ((measurable_fwdBoundedTransformFun.pow_const 2).mul
      ((measurable_const.sub (measurable_id'.mul measurable_id')).real_toNNReal.coe_nnreal_real)).aestronglyMeasurable
  · filter_upwards [hae] with t ht
    have hpos : (0 : ℝ) < 1 - t ^ 2 := by nlinarith [abs_lt.mp ht]
    have htt : (1 : ℝ) - t * t = 1 - t ^ 2 := by ring
    have htoReal : ((Real.toNNReal (1 - t * t) : NNReal) : ℝ) = 1 - t ^ 2 := by
      rw [Real.coe_toNNReal _ (by nlinarith), htt]
    have hfsq : (fwdBoundedTransformFun t) ^ 2 = (1 - t ^ 2)⁻¹ - 1 := by
      have := inv_one_sub_sq_eq ht
      linarith
    have hval : (fwdBoundedTransformFun t) ^ 2
        * ((Real.toNNReal (1 - t * t) : NNReal) : ℝ) = t ^ 2 := by
      rw [htoReal, hfsq]
      field_simp
      ring
    rw [Real.norm_eq_abs, ENNReal.coe_toReal, hval,
      abs_of_nonneg (sq_nonneg t)]
    nlinarith [abs_lt.mp ht]

/-- **The domain characterization, both directions, at the lift's native
level**: `x ∈ D(T)` iff the second moment of the lifted scalar measure is
finite (as genuine integrability).

Forward is the §5 density argument; backward is §13's identified converse
composed with `range_gramSqrt_eq_domain`. This is the honest content of the
legacy axiom's norm clause at THIS formulation; the axiom's own integer-grid
`BddAbove` form is a different surface and is not re-derived.

**SUPERSESSION CLAIMED (s771).** The gate named here through fourteen
sessions of withholding is open: prop-2026-07-23-002 and
prop-2026-07-27-001 were approved by Mischa 2026-07-30 and executed in
s771, so this theorem now formally supersedes
`constructSpectralPVM_domain_scalarMeasure_axiom`
(`SpectralTheorem.lean`, which carries the SUPERSEDED banner). Control
pair: `SpectralGeneralCaseAudit.lean` §12 — this theorem's closure is
machine-checked free of the superseded axiom, both kernel-refuted
PVM-integration axioms (deleted s905 and s906), and `spectral_theorem_axiom`; the legacy private wrapper still
rides its axiom (presence pin, same file as the axiom). -/
theorem mem_domain_iff_integrable_sq (x : H) :
    x ∈ (T.domain : Set H)
      ↔ MeasureTheory.Integrable (fun lam : ℝ => lam ^ 2)
          (BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) x) := by
  rw [integrable_sq_lift_iff T hsa x]
  constructor
  · exact integrable_fwd_sq_of_mem_domain T hsa x
  · intro hint
    obtain ⟨y, hy⟩ := exists_gramSqrt_eq_of_integrable T hsa x hint
    exact (range_gramSqrt_eq_domain hsa) ▸ (⟨y, hy⟩ : x ∈ Set.range (gramSqrt T hsa))

end Cauchy

end Bounds

end Domination

end Isometry

end Truncation

end Density

end Junk

/-! ### §15 — Stage-2b packaging: `RepresentsB` and `spectral_existsB` (s772)

The bank's Stage-2 deliverable list (`META/spectral-general-case-program-
2026-07-23.md`) named two vocabulary items beyond the mathematics: the s148
"Option C" statement packaged as a predicate at its honest home, and the
existence theorem instantiating it at the constructed lift. The s771
close-out recorded both as **Stage-2b (packaging) — open**: every ingredient
existed (construction, junk hygiene, change of variables, both halves of the
energy identity, the §13 converse, the §14 iff), and neither name did.

This section is that packaging, and nothing else. **No new mathematics is
claimed.** `RepresentsB` conjoins the two proved clauses; `spectral_existsB`
is a pair of the two §7/§14 theorems at the constructed witness.

**What the predicate does and does not say (scalar grade).** Option C's
clause (1) is the domain characterization and its norm identity — statements
about the DIAGONAL scalar measures `μ_x`. Option C's clause (2), the
off-diagonal inner-product representation `⟪Tx, y⟫ = ∫ λ dμ_{x,y}`, is NOT
proved in this file and is deliberately NOT a conjunct: a predicate stating
more than its witness can pay would be the conditional-form trap with extra
steps. Scalar grade is exactly what the bank prices Stage 2 at; the
operator-grade tie is Stage 3's question (`RepresentsCB`, descope valve open,
landscape changed by s771 — see the program doc's close-out).

**Statement hygiene.** `RepresentsB` names only `BorelPVM.scalarPVMMeasureB`
and Bochner integration — neither kernel-refuted PVM-integration axiom, and
not `spectral_theorem_axiom`, can enter through the statement. The witness's
closure is machine-checked against all three in `SpectralGeneralCaseAudit.lean`
§12 alongside the construction's own pins. -/

section Packaging

/-- **The scalar-grade general spectral tie** — the s148 "Option C"
statement, stated where it is true.

A Borel PVM `E` represents the self-adjoint `T` at scalar grade when its
diagonal scalar measures characterize the domain and carry the energy:

* **domain clause** — `x ∈ D(T)` iff `λ ↦ λ²` is integrable against
  `μ_x = ⟪x, E(·)x⟫`;
* **energy clause** — on the domain, `∫ λ² dμ_x = ‖Tx‖²`.

The `hsa` parameter does not occur in the body; it is carried for signature
uniformity with the rest of the representation-predicate family
(`PVMRepresents` — deleted s905 — `PVMRepresentsC`, `SpectralMeasure.RepresentsC`), all of
which take the self-adjointness witness so that consumers quantifying over
the family do not special-case this one. Same convention, same reason, as
`PVMRepresents` (s771; deleted s905). -/
def RepresentsB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) : Prop :=
  (∀ x : H, x ∈ (T.domain : Set H)
      ↔ MeasureTheory.Integrable (fun lam : ℝ => lam ^ 2)
          (BorelPVM.scalarPVMMeasureB E x)) ∧
  ∀ x : T.domain,
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB E (↑x : H)) = ‖T.toFun x‖ ^ 2

/-- **Existence at scalar grade: the constructed lift represents `T`.**

`spectral_existsB` — the Stage-2 front theorem. The witness is
`spectralBorelPVMUnbounded T hsa`, the pushforward of the RMK construction
for the bounded transform through the genuine forward map; the two conjuncts
are the §14 iff (`mem_domain_iff_integrable_sq`) and the §7 energy identity
(`energy_identity`), verbatim.

This is what `constructSpectralPVM_domain_scalarMeasure_axiom` asserted,
now carried by a constructed object — the axiom's SUPERSEDED banner
(s771) points at the iff; this theorem is the packaged existential form
the s148 restructuring plan asked for. -/
theorem spectral_existsB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    ∃ E : BorelPVM H, RepresentsB T hsa E :=
  ⟨spectralBorelPVMUnbounded T hsa,
   fun x => mem_domain_iff_integrable_sq T hsa x,
   fun x => energy_identity T hsa x⟩

end Packaging

/-! ### §16 — The first moment, and Option C's clause (2) (s775)

The s774 statement finding (`SpectralUniqueness.lean`) showed scalar grade
cannot see the sign of the spectrum; the repaired grade `RepresentsBW` adds
the first-moment tie. This section proves that tie AT THE CONSTRUCTED LIFT —
Option C's clause (2), the one s772 honestly withheld.

**No truncation ladder.** The bank priced this brick with a ladder for the
unbounded symbol `φ`. It is not needed: evaluating at a state `√S y` and
applying the §5 density law multiplies the integrand by `(1 − t²)`, and
`(1 − t²)·φ(t) = t·√(1 − t²)` is BOUNDED continuous — the RMK identity
applies directly. The s759 pattern, positive direction: the plan priced the
strongest step imaginable; the file already contained the weaker one that
suffices.

The polarization step is free by design: `offDiagIntegralB` is *defined* as
the four-diagonal combination, and the sesquilinear form
`(x, y) ↦ ⟪Tx, y⟫` polarizes identically (the `inner_map_polarization'`
algebra, hand-rolled here for `T.toFun` on the domain submodule). -/

section FirstMoment

variable (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H]

/-- On `|t| < 1`, the §5 density factor times the lifting symbol is the
bounded symbol `t·√(1 − t²)`: `(1 − t·t)·φ(t) = t·√(1 − t·t)`. -/
theorem one_sub_mul_fwdBoundedTransformFun {t : ℝ} (ht : |t| < 1) :
    (Real.toNNReal (1 - t * t) : ℝ) * fwdBoundedTransformFun t
      = t * Real.sqrt (1 - t * t) := by
  have hpos : (0 : ℝ) < 1 - t ^ 2 := by nlinarith [abs_lt.mp ht]
  have hs : Real.sqrt (1 - t ^ 2) ≠ 0 := ne_of_gt (Real.sqrt_pos.mpr hpos)
  have hsq2 : Real.sqrt (1 - t ^ 2) ^ 2 = 1 - t ^ 2 := Real.sq_sqrt hpos.le
  have h1 : (1 : ℝ) - t * t = 1 - t ^ 2 := by ring
  rw [Real.coe_toNNReal _ (by nlinarith), fwdBoundedTransformFun, h1]
  field_simp
  linear_combination (-t) * hsq2

/-- **The measure-side chain**: the first moment of the lifted measure at a
state `√S y` is the integral of the BOUNDED symbol `t·√(1 − t²)` against the
bounded-side measure at `y`. Change of variables (§4), then the density law
(§5), then the junk-set hygiene (§3) to evaluate the product a.e. -/
theorem integral_id_lift_gramSqrt (y : H) :
    ∫ lam, lam ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (gramSqrt T hsa y))
      = ∫ t, t * Real.sqrt (1 - t * t)
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) y) := by
  rw [integral_scalarPVMMeasureB_lift T hsa _ (g := fun lam : ℝ => lam)
      (by fun_prop),
    RMKSpectral.scalarPVMMeasureB_spectralBorelPVM,
    integral_diagMeasure_gramSqrt T hsa y
      (g := fun t => fwdBoundedTransformFun t)
      measurable_fwdBoundedTransformFun]
  have hjunk : RMKSpectral.diagMeasure (boundedTransform T hsa) y
      {t : ℝ | 1 ≤ |t|} = 0 := by
    rw [← RMKSpectral.scalarPVMMeasureB_spectralBorelPVM]
    exact scalarPVMMeasureB_junk_eq_zero T hsa y
  have hae : ∀ᵐ t ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) y),
      |t| < 1 := by
    rw [MeasureTheory.ae_iff]
    have hset : {t : ℝ | ¬ |t| < 1} = {t : ℝ | 1 ≤ |t|} := by
      ext t; simp [not_lt]
    rw [hset]; exact hjunk
  refine MeasureTheory.integral_congr_ae ?_
  filter_upwards [hae] with t ht
  exact one_sub_mul_fwdBoundedTransformFun ht

/-- **The operator-side chain**: `Re ⟪√S y, B y⟫` is the SAME bounded-symbol
integral. `√S` moves across the inner product (cfc values are self-adjoint),
`√S ∘ B` is the calculus value of `√(1 − t²)·t` (`gramSqrt_eq_cfcApply` +
`cfcApply_id` + `cfcApply_mul`), the cutoff repackages it as a `C_c` symbol
(`cfcApply_congr` on the spectrum), and the RMK identity
(`diagMeasure_integral`) lands the integral; the cutoff strips a.e. -/
theorem re_inner_gramSqrt_boundedTransform (y : H) :
    Complex.re (@inner ℂ H _ (gramSqrt T hsa y)
        ((boundedTransformClm T hsa) y))
      = ∫ t, t * Real.sqrt (1 - t * t)
          ∂(RMKSpectral.diagMeasure (boundedTransform T hsa) y) := by
  classical
  set B' := boundedTransform T hsa with hB'
  have hmove : @inner ℂ H _ (gramSqrt T hsa y) ((boundedTransformClm T hsa) y)
      = @inner ℂ H _ y (gramSqrt T hsa ((boundedTransformClm T hsa) y)) := by
    rw [← gramSqrt_eq_cfcApply hsa]
    exact (B'.cfcApply (fun t => Real.sqrt (1 - t * t))).self_adjoint y _
  have hBclm : (boundedTransformClm T hsa) = B'.toClm := rfl
  have hid : (B'.cfcApply (fun t : ℝ => t)).toClm = B'.toClm := by
    simpa using B'.cfcApply_id
  have hmul : (B'.cfcApply (fun t => Real.sqrt (1 - t * t) * t)).toClm
      = ((B'.cfcApply (fun t => Real.sqrt (1 - t * t))).toClm).comp
          ((B'.cfcApply (fun t : ℝ => t)).toClm) :=
    B'.cfcApply_mul _ _ (by fun_prop) (by fun_prop)
  have hcomp : gramSqrt T hsa ((boundedTransformClm T hsa) y)
      = (B'.cfcApply (fun t => Real.sqrt (1 - t * t) * t)).toClm y := by
    rw [hmul, ContinuousLinearMap.comp_apply, hid, hBclm,
      ← gramSqrt_eq_cfcApply hsa]
  set sqrtCM : ContinuousMap ℝ ℝ :=
    ⟨fun t => Real.sqrt (1 - t * t), by fun_prop⟩ with hsq
  set fcc : CompactlySupportedContinuousMap ℝ ℝ :=
    ((sqrtCM * ContinuousMap.id ℝ) • RMKSpectral.cutoff B') with hfcc
  have hcongr : (B'.cfcApply (fun t => Real.sqrt (1 - t * t) * t)).toClm
      = (B'.cfcApply (⇑fcc)).toClm := by
    refine B'.cfcApply_congr (fun t htmem => ?_)
    have hcut : RMKSpectral.cutoff B' t = 1 :=
      RMKSpectral.cutoff_eqOn_spectrum B' t htmem
    show Real.sqrt (1 - t * t) * t
        = ((sqrtCM * ContinuousMap.id ℝ) • RMKSpectral.cutoff B') t
    have hv : ((sqrtCM * ContinuousMap.id ℝ) • RMKSpectral.cutoff B') t
        = (Real.sqrt (1 - t * t) * t) * RMKSpectral.cutoff B' t := rfl
    rw [hv, hcut, mul_one]
  rw [hmove, hcomp, hcongr, ← RMKSpectral.diagMeasure_integral B' y fcc]
  have haesp : ∀ᵐ t ∂(RMKSpectral.diagMeasure B' y),
      t ∈ spectrum ℝ B'.toClm := by
    rw [MeasureTheory.ae_iff]
    convert RMKSpectral.diagMeasure_compl_spectrum B' y using 1 <;> rfl
  refine MeasureTheory.integral_congr_ae ?_
  filter_upwards [haesp] with t ht
  have hcut : RMKSpectral.cutoff B' t = 1 :=
    RMKSpectral.cutoff_eqOn_spectrum B' t ht
  have hv : (⇑fcc) t
      = (Real.sqrt (1 - t * t) * t) * RMKSpectral.cutoff B' t := rfl
  rw [hv, hcut, mul_one, mul_comm]

/-- **The first-moment identity** on every element of `D(T)`:
`∫ λ dμ^T_x = Re ⟪x, Tx⟫`.

The sibling of the §7 `energy_identity` one moment down — and the diagonal
form of Option C's clause (2). Both chains meet at the bounded symbol
`t·√(1 − t²)`; the final step is `B y = T(√S y)`, which is `rfl`. -/
theorem first_moment_identity (x : T.domain) :
    ∫ lam, lam ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (↑x : H))
      = Complex.re (@inner ℂ H _ (↑x : H) (T.toFun x)) := by
  obtain ⟨y, hy⟩ := mem_range_gramSqrt_of_mem_domain hsa x
  have hx : (⟨gramSqrt T hsa y, gramSqrt_maps_to_domain hsa y⟩ : T.domain) = x :=
    Subtype.ext hy
  rw [← hy, ← hx]
  rw [integral_id_lift_gramSqrt T hsa y,
    ← re_inner_gramSqrt_boundedTransform T hsa y,
    boundedTransformClm_apply hsa y]

omit [Nontrivial H] in
/-- The complex polarization of the form `(x, y) ↦ ⟪Tx, y⟫` on the domain —
`inner_map_polarization'`'s algebra, for `T.toFun` on the submodule. Pure
sesquilinear bookkeeping; no self-adjointness used. -/
theorem inner_toFun_polarization (x y : T.domain) :
    @inner ℂ H _ (T.toFun x) (↑y : H)
      = (@inner ℂ H _ (T.toFun (x + y)) (↑(x + y) : H)
          - @inner ℂ H _ (T.toFun (x - y)) (↑(x - y) : H)
          - Complex.I * @inner ℂ H _ (T.toFun (x + Complex.I • y))
              (↑(x + Complex.I • y) : H)
          + Complex.I * @inner ℂ H _ (T.toFun (x - Complex.I • y))
              (↑(x - Complex.I • y) : H)) / 4 := by
  simp only [map_add, map_sub, map_smul, Submodule.coe_add, Submodule.coe_sub,
    Submodule.coe_smul_of_tower, inner_add_left, inner_add_right,
    inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right,
    Complex.conj_I, ← pow_two, Complex.I_sq, mul_add, ← mul_assoc, mul_neg,
    neg_neg, one_mul, neg_one_mul, mul_sub, sub_sub]
  ring

/-- The ℂ-valued first moment at a domain state is the form's diagonal value:
`∫ λ dμ_v = ⟪Tv, v⟫` (real by symmetry, so the coercion is exact). -/
theorem integral_complex_id_eq_inner_toFun (v : T.domain) :
    ∫ lam, (lam : ℂ) ∂(BorelPVM.scalarPVMMeasureB
        (spectralBorelPVMUnbounded T hsa) (↑v : H))
      = @inner ℂ H _ (T.toFun v) (↑v : H) := by
  rw [integral_complex_ofReal (f := fun lam : ℝ => lam),
    first_moment_identity T hsa v]
  have hsym : @inner ℂ H _ (T.toFun v) (↑v : H)
      = @inner ℂ H _ (↑v : H) (T.toFun v) := hsa.isSymmetric v v
  have hconj : (starRingEnd ℂ) (@inner ℂ H _ (T.toFun v) (↑v : H))
      = @inner ℂ H _ (T.toFun v) (↑v : H) := by
    rw [inner_conj_symm]
    exact hsym.symm
  have hre := Complex.conj_eq_iff_re.mp hconj
  rw [hsym] at hre ⊢
  exact hre

/-- **Option C's clause (2), proved at the constructed lift**:
`⟪Tx, y⟫ = ∫ λ dμ_{x,y}` for `x, y ∈ D(T)`, with the right-hand side the
four-diagonal polarization `offDiagIntegralB`. Both sides polarize their
diagonals identically, and the diagonals are `first_moment_identity`.

This is the clause `RepresentsB` (s772, §15) deliberately withheld as
unproved, now paid — the weak-operator grade `RepresentsBW`
(`SpectralUniqueness.lean`) is inhabited at the constructed witness. -/
theorem inner_toFun_eq_offDiagIntegralB (x y : T.domain) :
    @inner ℂ H _ (T.toFun x) (↑y : H)
      = BorelPVM.offDiagIntegralB (spectralBorelPVMUnbounded T hsa)
          (fun lam => (lam : ℂ)) (↑x : H) (↑y : H) := by
  rw [inner_toFun_polarization T x y]
  simp only [BorelPVM.offDiagIntegralB]
  have k1 := integral_complex_id_eq_inner_toFun T hsa (x + y)
  have k2 := integral_complex_id_eq_inner_toFun T hsa (x - y)
  have k3 := integral_complex_id_eq_inner_toFun T hsa (x - Complex.I • y)
  have k4 := integral_complex_id_eq_inner_toFun T hsa (x + Complex.I • y)
  simp only [Submodule.coe_add, Submodule.coe_sub,
    Submodule.coe_smul_of_tower] at k1 k2 k3 k4
  rw [k1, k2, k3, k4]
  simp only [Submodule.coe_add, Submodule.coe_sub, Submodule.coe_smul_of_tower]
  ring

end FirstMoment

end BoundedTransformLift

/-! ## Inline probes (CLAUDE.md core principle 6) -/

section Probes

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- The lift exists for every unbounded self-adjoint operator.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    BorelPVM H :=
  BoundedTransformLift.spectralBorelPVMUnbounded T hsa

-- §15: the scalar-grade tie is inhabited for every unbounded self-adjoint
-- operator — the Stage-2 front statement, closed by the constructed witness.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    ∃ E : BorelPVM H, BoundedTransformLift.RepresentsB T hsa E :=
  BoundedTransformLift.spectral_existsB T hsa

-- §15: the two clauses project back to the theorems they package — the
-- predicate instance at the constructed witness is literally the pair, and
-- its second projection is the §7 energy identity again.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] (x : T.domain) :
    ∫ lam, lam ^ 2 ∂(BorelPVM.scalarPVMMeasureB
        (BoundedTransformLift.spectralBorelPVMUnbounded T hsa) (↑x : H))
      = ‖T.toFun x‖ ^ 2 :=
  (show BoundedTransformLift.RepresentsB T hsa
      (BoundedTransformLift.spectralBorelPVMUnbounded T hsa) from
    ⟨fun y => BoundedTransformLift.mem_domain_iff_integrable_sq T hsa y,
     fun y => BoundedTransformLift.energy_identity T hsa y⟩).2 x

-- The direction certificate: every real number is hit.
example (s : ℝ) : ∃ t : ℝ, fwdBoundedTransformFun t = s :=
  BoundedTransformLift.surjective_fwdBoundedTransformFun s

-- The contrast with the legacy direction, side by side: the squash IS
-- confined to (−1,1), which is exactly the hypothesis of the collapse
-- theorem, and the lifting map is not.
example (lam : ℝ) : |invBoundedTransformFun lam| < 1 :=
  invBoundedTransformFun_abs_lt_one lam

-- The junk set, where Lean's total lifting map degenerates, carries no
-- spectral mass.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] :
    RMKSpectral.specProj (boundedTransform T hsa) {t : ℝ | 1 ≤ |t|} = 0 :=
  BoundedTransformLift.specProj_junk_eq_zero T hsa

-- And the endpoints are cleared by the POINT spectrum, not the spectrum:
-- `±1` are not eigenvalues of the bounded transform.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (y : H)
    (hy : boundedTransformClm T hsa y = y) : y = 0 :=
  boundedTransformClm_eq_self_imp_zero hsa hy

-- §13: finite transported energy lands x in range(√S) — the converse,
-- identified. (The identification half itself is hypothesis-free:
-- `tendsto_gramSqrt_cfcApply_truncGram` takes no integrability input.)
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] (x : H)
    (hint : MeasureTheory.Integrable (fun t => (fwdBoundedTransformFun t) ^ 2)
      (RMKSpectral.diagMeasure (boundedTransform T hsa) x)) :
    ∃ y : H, gramSqrt T hsa y = x :=
  BoundedTransformLift.exists_gramSqrt_eq_of_integrable T hsa x hint

-- §14: the domain characterization, both directions, at the lift's native
-- level — x ∈ D(T) iff the lifted second moment is genuinely integrable.
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] (x : H) :
    x ∈ (T.domain : Set H)
      ↔ MeasureTheory.Integrable (fun lam : ℝ => lam ^ 2)
          (BorelPVM.scalarPVMMeasureB
            (BoundedTransformLift.spectralBorelPVMUnbounded T hsa) x) :=
  BoundedTransformLift.mem_domain_iff_integrable_sq T hsa x

end Probes

end PhysProof

/-! ## Stage-2 certificates -/

assert_no_sorry PhysProof.BoundedTransformLift.measurable_fwdBoundedTransformFun
assert_no_sorry PhysProof.BoundedTransformLift.surjective_fwdBoundedTransformFun
assert_no_sorry PhysProof.BoundedTransformLift.preimage_nonempty
assert_no_sorry PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded
assert_no_sorry PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded_proj
assert_no_sorry PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded_proj_eq_zero

-- §3 — junk-set hygiene (s751).
assert_no_sorry PhysProof.BoundedTransformLift.measurableSet_one_le_abs
assert_no_sorry PhysProof.BoundedTransformLift.measurableSet_one_lt_abs
assert_no_sorry PhysProof.BoundedTransformLift.measurableSet_abs_lt_one
assert_no_sorry PhysProof.BoundedTransformLift.specProj_one_lt_abs_eq_zero
assert_no_sorry PhysProof.BoundedTransformLift.specProj_one_eq_zero
assert_no_sorry PhysProof.BoundedTransformLift.specProj_neg_one_eq_zero
assert_no_sorry PhysProof.BoundedTransformLift.specProj_junk_eq_zero
assert_no_sorry PhysProof.BoundedTransformLift.specProj_preimage_eq_restrict
assert_no_sorry PhysProof.BoundedTransformLift.spectralBorelPVMUnbounded_proj_eq_restrict

-- §5 — the density law for √S (s753).
assert_no_sorry PhysProof.BoundedTransformLift.diagMeasure_gramSqrt
assert_no_sorry PhysProof.BoundedTransformLift.diagMeasure_gramSqrt_withDensity
assert_no_sorry PhysProof.BoundedTransformLift.integral_diagMeasure_gramSqrt

-- §6 — the energy identity on range(gramSqrt) (s754).
assert_no_sorry PhysProof.BoundedTransformLift.energy_identity_on_range
assert_no_sorry PhysProof.BoundedTransformLift.energy_identity_on_range_T

-- §7 — the energy identity on all of D(T) (s755).
assert_no_sorry PhysProof.BoundedTransformLift.energy_identity
assert_no_sorry PhysProof.BoundedTransformLift.energy_integral_lt_top

-- §8 — the truncation family for the converse (s757).
assert_no_sorry PhysProof.BoundedTransformLift.truncGram
assert_no_sorry PhysProof.BoundedTransformLift.continuous_truncGram
assert_no_sorry PhysProof.BoundedTransformLift.truncGram_nonneg
assert_no_sorry PhysProof.BoundedTransformLift.truncGram_le
assert_no_sorry PhysProof.BoundedTransformLift.sqrt_mul_truncGram_le_one
assert_no_sorry PhysProof.BoundedTransformLift.sqrt_mul_truncGram_eq_one
assert_no_sorry PhysProof.BoundedTransformLift.exists_truncGram_exact

-- §9 — the isometry and the two inequalities (s758).
assert_no_sorry PhysProof.BoundedTransformLift.norm_cfcApply_truncGram_sq
assert_no_sorry PhysProof.BoundedTransformLift.truncGram_mono
assert_no_sorry PhysProof.BoundedTransformLift.sub_sq_le_sq_sub_sq

-- §10 — the dominating bound (s759).
assert_no_sorry PhysProof.BoundedTransformLift.truncGram_sq_eq_of_le
assert_no_sorry PhysProof.BoundedTransformLift.inv_one_sub_sq_eq
assert_no_sorry PhysProof.BoundedTransformLift.truncGram_sq_le
assert_no_sorry PhysProof.BoundedTransformLift.truncGram_sq_mono

-- §11 — monotone and bounded, at the level of the integrals (s760).
assert_no_sorry PhysProof.BoundedTransformLift.integrable_truncGram_sq
assert_no_sorry PhysProof.BoundedTransformLift.integral_truncGram_sq_mono
assert_no_sorry PhysProof.BoundedTransformLift.integral_one_diagMeasure
assert_no_sorry PhysProof.BoundedTransformLift.integral_truncGram_sq_le

-- §12 — the Cauchy estimate (s761).
assert_no_sorry PhysProof.BoundedTransformLift.norm_cfcApply_sq
assert_no_sorry PhysProof.BoundedTransformLift.cfcApply_truncGram_sub

-- §13 — the identification √S y = x (s765).
assert_no_sorry PhysProof.BoundedTransformLift.continuous_sqrt_one_sub_mul_truncGram
assert_no_sorry PhysProof.BoundedTransformLift.gramSqrt_cfcApply_truncGram
assert_no_sorry PhysProof.BoundedTransformLift.norm_gramSqrt_cfcApply_truncGram_sub_sq
assert_no_sorry PhysProof.BoundedTransformLift.tendsto_integral_companion_defect
assert_no_sorry PhysProof.BoundedTransformLift.tendsto_gramSqrt_cfcApply_truncGram
assert_no_sorry PhysProof.BoundedTransformLift.exists_gramSqrt_eq_of_integrable

-- §14 — the two-name bridge and the domain ↔ (s766). Supersession of
-- constructSpectralPVM_domain_scalarMeasure_axiom is NOT claimed: its
-- integer-grid BddAbove form is gated on prop-2026-07-23-002 /
-- prop-2026-07-27-001 (blocked-on-decision, not blocked-on-work).
assert_no_sorry PhysProof.BoundedTransformLift.scalarPVMMeasureB_lift_eq_map_diagMeasure
assert_no_sorry PhysProof.BoundedTransformLift.integrable_sq_lift_iff
assert_no_sorry PhysProof.BoundedTransformLift.integrable_fwd_sq_of_mem_domain
assert_no_sorry PhysProof.BoundedTransformLift.mem_domain_iff_integrable_sq
assert_no_sorry PhysProof.BoundedTransformLift.norm_sub_cfcApply_truncGram_sq
assert_no_sorry PhysProof.BoundedTransformLift.integral_truncGram_sub_sq_le
assert_no_sorry PhysProof.BoundedTransformLift.norm_sub_cfcApply_truncGram_sq_le

-- §13 — Cauchy, and the limit exists (s762).
assert_no_sorry PhysProof.BoundedTransformLift.bddAbove_integral_truncGram_sq
assert_no_sorry PhysProof.BoundedTransformLift.cauchySeq_cfcApply_truncGram
assert_no_sorry PhysProof.BoundedTransformLift.exists_limit_cfcApply_truncGram

-- §15 — Stage-2b packaging (s772): the scalar-grade tie, named, and its
-- existence theorem. Assembly of §7 + §14 — the guards certify the pair
-- stays sorry-free, and the §12 audit pins certify the witness's closure.
assert_no_sorry PhysProof.BoundedTransformLift.RepresentsB
assert_no_sorry PhysProof.BoundedTransformLift.spectral_existsB
