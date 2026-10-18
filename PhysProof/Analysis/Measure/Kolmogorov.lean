/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI, openai/math, commit adc7f1241b42e322a6451854ab7e4b4c146bf78a:
lean/OAI/Probability/StrongRayleigh/{BinaryProjective,CantorProjective}.lean.
Upstream is distributed under Apache-2.0; see LICENSES/Apache-2.0.txt.
Modified by Codex for PhysProof, 2026-10-06: combined the files, narrowed imports,
renamed the namespace, adapted tactic syntax, added uniqueness and build guards.
This file retains its Apache-2.0 provenance; it is not relicensed as CC0.
-/

import Mathlib.MeasureTheory.Constructions.ProjectiveFamilyContent
import Mathlib.MeasureTheory.Constructions.Polish.Basic
import Mathlib.MeasureTheory.Measure.ProbabilityMeasure
import Mathlib.MeasureTheory.OuterMeasure.OfAddContent
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel


/-!
# Kolmogorov extension for real-valued coordinates

A consistent family of finite-dimensional probability measures extends to a
unique probability measure on the full product, for an arbitrary index type.
The binary case uses compactness of cylinders; a measurable Cantor-space
encoding transfers the result to real coordinates.

This supplies the product-space existence step of charter Layer 3 (connected to
`CylindricalMeasure` in `PhysProof/Analysis/Measure/CylindricalExtension.lean`).
It does not establish concentration on continuous linear functionals or Minlos's
theorem. In particular, `minlos_extension_axiom` is not discharged by this module.
Source: https://github.com/openai/math/tree/adc7f1241b42e322a6451854ab7e4b4c146bf78a/lean/OAI/Probability/StrongRayleigh
-/


namespace PhysProof.MeasureExtension

universe u_1 u_2 u_3 u_4

noncomputable section

open MeasureTheory Filter
open scoped ENNReal Topology

namespace Kolmogorov

/-- A cylinder depending on finitely many binary coordinates is closed. -/
theorem binary_cylinder_isClosed {I : Type u_1} {s : Set (I → Bool)}
    (hs : s ∈ measurableCylinders (fun _ : I => Bool)) : IsClosed s := by
  obtain ⟨S, t, ht, rfl⟩ := (mem_measurableCylinders s).mp hs
  exact (isClosed_discrete t).preimage S.continuous_restrict

/-- A decreasing sequence of closed binary cylinders with empty intersection is eventually empty. -/
theorem binary_cylinders_eventually_empty {I : Type u_2} {s : ℕ → Set (I → Bool)}
    (hs : ∀ n, s n ∈ measurableCylinders (fun _ : I => Bool))
    (hanti : Antitone s) (hempty : (⋂ n, s n) = ∅) :
    ∃ n, s n = ∅ := by
  by_contra h
  push Not at h
  have hn : ∀ n, (s n).Nonempty := h
  have hc : ∀ n, IsClosed (s n) := fun n => binary_cylinder_isClosed (hs n)
  have hi := IsCompact.nonempty_iInter_of_sequence_nonempty_isCompact_isClosed s
    (fun n => hanti (Nat.le_succ n)) hn (hc 0).isCompact hc
  rw [hempty] at hi
  exact Set.not_nonempty_empty hi

/-- Compact binary cylinders extend any consistent finite probability family to its full product. -/
theorem binary_projective_exists {I : Type u_3}
    (P : (S : Finset I) → Measure (S → Bool))
    [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => Bool) P) :
    ∃ μ : ProbabilityMeasure (I → Bool),
      IsProjectiveLimit (α := fun _ : I => Bool) (μ : Measure (I → Bool)) P := by
  let m := projectiveFamilyContent hP
  have htend : ∀ {s : ℕ → Set (I → Bool)},
      (∀ n, s n ∈ measurableCylinders (fun _ : I => Bool)) →
      Antitone s → (⋂ n, s n) = ∅ →
      Tendsto (fun n => m (s n)) atTop (𝓝 0) := by
    intro s hs hanti hempty
    obtain ⟨N, hN⟩ := binary_cylinders_eventually_empty hs hanti hempty
    have heq : (fun n => m (s n)) =ᶠ[atTop] fun _ => 0 := by
      refine eventually_atTop.mpr ⟨N, fun n hn => ?_⟩
      have hsub := hanti hn
      rw [hN] at hsub
      have hz : s n = ∅ := Set.eq_empty_of_subset_empty hsub
      simp [hz, m]
    exact tendsto_const_nhds.congr' heq.symm
  have hsig : m.IsSigmaSubadditive := by
    refine isSigmaSubadditive_of_addContent_iUnion_eq_tsum
      isSetRing_measurableCylinders (fun f hf hfU hdisj => ?_)
    exact addContent_iUnion_eq_sum_of_tendsto_zero isSetRing_measurableCylinders m
      (fun _ _ => projectiveFamilyContent_ne_top hP) @htend hf hfU hdisj
  let μ := m.measure isSetSemiring_measurableCylinders
    generateFrom_measurableCylinders.ge hsig
  have hlim : IsProjectiveLimit (α := fun _ : I => Bool) μ P := by
    intro S
    ext t ht
    rw [Measure.map_apply (Finset.measurable_restrict S) ht]
    change μ (cylinder S t) = P S t
    dsimp [μ]
    rw [AddContent.measure_eq _ _ generateFrom_measurableCylinders.symm _
      (cylinder_mem_measurableCylinders _ _ ht)]
    exact projectiveFamilyContent_cylinder hP ht
  have : IsProbabilityMeasure μ := hlim.isProbabilityMeasure
  exact ⟨⟨μ, inferInstance⟩, hlim⟩

/-- The binary product extension is unique on the product sigma algebra. -/
theorem binary_projective_exists_unique {I : Type u_4}
    (P : (S : Finset I) → Measure (S → Bool))
    [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => Bool) P) :
    ∃! μ : ProbabilityMeasure (I → Bool),
      IsProjectiveLimit (α := fun _ : I => Bool) (μ : Measure (I → Bool)) P := by
  obtain ⟨μ, hμ⟩ := binary_projective_exists P hP
  exact ⟨μ, hμ, fun ν hν => Subtype.ext (hν.unique hμ)⟩

end Kolmogorov

end

end PhysProof.MeasureExtension


namespace PhysProof.MeasureExtension

universe u_1 u_2 u_3 u_4

noncomputable section
open MeasureTheory

namespace Kolmogorov.CantorProjective

variable {I : Type u_1} {E : Type u_2} [MeasurableSpace E]

/-- The original coordinate sites used by a finite collection of encoded bits. -/
def sites (A : Finset (I × ℕ)) : Finset I := by
  classical
  exact A.image Prod.fst

/-- Every encoded bit has its original coordinate among the finite sites. -/
lemma mem_sites {A : Finset (I × ℕ)} (a : A) : a.1.1 ∈ sites A := by
  classical
  exact Finset.mem_image.mpr ⟨a.1, a.2, rfl⟩

/-- Restricting the bit indices can only remove coordinate sites. -/
lemma sites_mono {A B : Finset (I × ℕ)} (h : B ⊆ A) : sites B ⊆ sites A := by
  classical
  exact Finset.image_subset_image h

/-- Read a finite collection of bits from real or other Cantor-encoded coordinates. -/
def extract (e : E ≃ᵐ (ℕ → Bool)) (A : Finset (I × ℕ))
    (x : sites A → E) : A → Bool :=
  fun a => e (x ⟨a.1.1, mem_sites a⟩) a.1.2

/-- Reading finitely many encoded bits is measurable. -/
lemma measurable_extract (e : E ≃ᵐ (ℕ → Bool)) (A : Finset (I × ℕ)) :
    Measurable (extract e A) := by
  apply measurable_pi_iff.mpr
  intro a
  exact (measurable_pi_apply a.1.2).comp
    (e.measurable.comp (measurable_pi_apply (⟨a.1.1, mem_sites a⟩ : sites A)))

/-- The finite binary marginals induced by the original probability family. -/
def bitFamily (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E)) (A : Finset (I × ℕ)) : Measure (A → Bool) :=
  (P (sites A)).map (extract e A)

/-- Encoding preserves normalization of each marginal. -/
instance bitFamily_isProbabilityMeasure (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E)) [∀ S, IsProbabilityMeasure (P S)]
    (A : Finset (I × ℕ)) : IsProbabilityMeasure (bitFamily e P A) :=
  by
    unfold bitFamily
    exact Measure.isProbabilityMeasure_map (measurable_extract e A).aemeasurable

/-- Consistent coordinate marginals induce consistent binary marginals. -/
lemma bitFamily_projective (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E))
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => E) P) :
    IsProjectiveMeasureFamily (α := fun _ : I × ℕ => Bool) (bitFamily e P) := by
  intro A B hBA
  unfold bitFamily
  rw [hP (sites A) (sites B) (sites_mono hBA)]
  rw [Measure.map_map (measurable_extract e B) (Finset.measurable_restrict₂ _),
    Measure.map_map (Finset.measurable_restrict₂ (X := fun _ : I × ℕ => Bool) hBA)
      (measurable_extract e A)]
  congr 1

/-- The encoded binary family admits a full product probability measure. -/
theorem exists_bit_limit (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E)) [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => E) P) :
    ∃ μ : ProbabilityMeasure ((I × ℕ) → Bool),
      IsProjectiveLimit (α := fun _ : I × ℕ => Bool) (μ : Measure ((I × ℕ) → Bool))
        (bitFamily e P) :=
  binary_projective_exists (bitFamily e P) (bitFamily_projective e P hP)

/-- Read the encoded bits from any larger finite collection of sites. -/
def extractFrom (e : E ≃ᵐ (ℕ → Bool)) (A : Finset (I × ℕ)) (S : Finset I)
    (hAS : sites A ⊆ S) (x : S → E) : A → Bool :=
  fun a => e (x ⟨a.1.1, hAS (mem_sites a)⟩) a.1.2

/-- Reading bits from a larger finite coordinate set is measurable. -/
lemma measurable_extractFrom (e : E ≃ᵐ (ℕ → Bool)) (A : Finset (I × ℕ))
    (S : Finset I) (hAS : sites A ⊆ S) : Measurable (extractFrom e A S hAS) := by
  apply measurable_pi_iff.mpr
  intro a
  exact (measurable_pi_apply a.1.2).comp
    (e.measurable.comp (measurable_pi_apply (⟨a.1.1, hAS (mem_sites a)⟩ : S)))

/-- Projectivity identifies the bit law computed from any sufficient finite set. -/
lemma bitFamily_eq_map_of_sites_subset (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E))
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => E) P)
    (A : Finset (I × ℕ)) (S : Finset I) (hAS : sites A ⊆ S) :
    bitFamily e P A = (P S).map (extractFrom e A S hAS) := by
  unfold bitFamily
  rw [hP S (sites A) hAS,
    Measure.map_map (measurable_extract e A) (Finset.measurable_restrict₂ _)]
  rfl

/-- The binary limit has the required law on every finite collection of observations. -/
theorem map_finite_observations (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E))
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => E) P)
    (μ : Measure ((I × ℕ) → Bool))
    (hμ : IsProjectiveLimit (α := fun _ : I × ℕ => Bool) μ (bitFamily e P))
    {F : Type u_3} [Finite F] (f : F → I × ℕ) (S : Finset I)
    (hf : ∀ a, (f a).1 ∈ S) :
    μ.map (fun b a => b (f a)) =
      (P S).map (fun x a => e (x ⟨(f a).1, hf a⟩) (f a).2) := by
  classical
  letI := Fintype.ofFinite F
  let A : Finset (I × ℕ) := Finset.univ.image f
  have hA (a : F) : f a ∈ A := Finset.mem_image.mpr ⟨a, Finset.mem_univ _, rfl⟩
  have hAS : sites A ⊆ S := by
    intro i hi
    obtain ⟨p, hp, rfl⟩ := Finset.mem_image.mp hi
    obtain ⟨a, _, rfl⟩ := Finset.mem_image.mp hp
    exact hf a
  let r : (A → Bool) → F → Bool := fun b a => b ⟨f a, hA a⟩
  have hr : Measurable r := measurable_pi_iff.mpr (fun a => measurable_pi_apply _)
  calc
    μ.map (fun b a => b (f a)) = (μ.map A.restrict).map r := by
      rw [Measure.map_map hr (Finset.measurable_restrict _)]
      rfl
    _ = (bitFamily e P A).map r := by rw [hμ A]
    _ = ((P S).map (extractFrom e A S hAS)).map r := by
      rw [bitFamily_eq_map_of_sites_subset e P hP A S hAS]
    _ = (P S).map (fun x a => e (x ⟨(f a).1, hf a⟩) (f a).2) := by
      rw [Measure.map_map hr (measurable_extractFrom e A S hAS)]
      rfl

/-- Measurably encode an entire coordinate configuration as a single array of bits. -/
def encodeEquiv (e : E ≃ᵐ (ℕ → Bool)) (J : Type u_4) :
    (J → E) ≃ᵐ ((J × ℕ) → Bool) where
  toFun x p := e (x p.1) p.2
  invFun b j := e.symm (fun n => b (j, n))
  left_inv x := by ext j; exact e.symm_apply_apply (x j)
  right_inv b := by ext p; exact congrFun (e.apply_symm_apply (fun n => b (p.1, n))) p.2
  measurable_toFun := by
    exact measurable_pi_iff.mpr (fun p => (measurable_pi_apply p.2).comp
      (e.measurable.comp (measurable_pi_apply p.1)))
  measurable_invFun := by
    exact measurable_pi_iff.mpr (fun j => e.symm.measurable.comp
      (measurable_pi_iff.mpr (fun n => measurable_pi_apply (j, n))))

/-- Every finite-site marginal agrees after the Cantor encoding. -/
theorem encoded_marginal (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E)) [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => E) P)
    (μ : Measure ((I × ℕ) → Bool))
    (hμ : IsProjectiveLimit (α := fun _ : I × ℕ => Bool) μ (bitFamily e P))
    (S : Finset I) :
    μ.map (fun b (p : S × ℕ) => b (p.1.1, p.2)) =
      (P S).map (encodeEquiv e S) := by
  let Q : Measure ((S × ℕ) → Bool) := (P S).map (encodeEquiv e S)
  have hQ : IsProjectiveLimit (α := fun _ : S × ℕ => Bool) Q
      (fun A => Q.map A.restrict) := fun _ => rfl
  apply IsProjectiveLimit.unique (P := fun A => Q.map A.restrict) ?_ hQ
  intro A
  dsimp only [Q]
  have hm : Measurable (fun (b : (I × ℕ) → Bool) (p : S × ℕ) =>
      b (p.1.1, p.2)) := by fun_prop
  rw [Measure.map_map (Finset.measurable_restrict A) hm,
    Measure.map_map (Finset.measurable_restrict A) (encodeEquiv e S).measurable]
  exact map_finite_observations e P hP μ hμ
    (fun a : A => (a.1.1.1, a.1.2)) S (fun a => a.1.1.2)

/-- Decoding the binary limit recovers the original finite coordinate laws. -/
theorem decoded_isProjectiveLimit (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E)) [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => E) P)
    (μ : Measure ((I × ℕ) → Bool))
    (hμ : IsProjectiveLimit (α := fun _ : I × ℕ => Bool) μ (bitFamily e P)) :
    IsProjectiveLimit (α := fun _ : I => E)
      (μ.map (encodeEquiv e I).symm) P := by
  intro S
  apply (encodeEquiv e S).measurableEmbedding.map_injective
  rw [Measure.map_map (Finset.measurable_restrict S) (encodeEquiv e I).symm.measurable,
    Measure.map_map (encodeEquiv e S).measurable
      ((Finset.measurable_restrict S).comp (encodeEquiv e I).symm.measurable)]
  have heq : (encodeEquiv e S) ∘ (S.restrict ∘ (encodeEquiv e I).symm) =
      (fun b (p : S × ℕ) => b (p.1.1, p.2)) := by
    funext b p
    exact congrFun (e.apply_symm_apply (fun n => b (p.1.1, n))) p.2
  rw [heq]
  exact encoded_marginal e P hP μ hμ S

/-- Any coordinate space measurably equivalent to Cantor space admits this extension. -/
theorem projective_exists_of_cantor_equiv (e : E ≃ᵐ (ℕ → Bool))
    (P : (S : Finset I) → Measure (S → E)) [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => E) P) :
    ∃ μ : ProbabilityMeasure (I → E),
      IsProjectiveLimit (α := fun _ : I => E) (μ : Measure (I → E)) P := by
  obtain ⟨μ, hμ⟩ := exists_bit_limit e P hP
  refine ⟨μ.map (encodeEquiv e I).symm.measurable.aemeasurable, ?_⟩
  exact decoded_isProjectiveLimit e P hP (μ : Measure _) hμ

/-- Kolmogorov extension for real coordinates, without countability of the index set. -/
theorem real_projective_exists
    (P : (S : Finset I) → Measure (S → ℝ)) [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => ℝ) P) :
    ∃ μ : ProbabilityMeasure (I → ℝ),
      IsProjectiveLimit (α := fun _ : I => ℝ) (μ : Measure (I → ℝ)) P :=
  projective_exists_of_cantor_equiv
    (PolishSpace.measurableEquivNatBoolOfNotCountable (α := ℝ) not_countable) P hP

end Kolmogorov.CantorProjective

end

end PhysProof.MeasureExtension

namespace PhysProof.MeasureExtension.Kolmogorov
open MeasureTheory

/-- Uniqueness of the real-valued extension on the product sigma algebra.
This extends the source existence result using Mathlib's projective-limit uniqueness. -/
theorem real_projective_exists_unique {I : Type*}
    (P : (S : Finset I) → Measure (S → ℝ)) [∀ S, IsProbabilityMeasure (P S)]
    (hP : IsProjectiveMeasureFamily (α := fun _ : I => ℝ) P) :
    ∃! μ : ProbabilityMeasure (I → ℝ),
      IsProjectiveLimit (α := fun _ : I => ℝ) (μ : Measure (I → ℝ)) P := by
  obtain ⟨μ, hμ⟩ := CantorProjective.real_projective_exists P hP
  exact ⟨μ, hμ, fun ν hν => Subtype.ext (hν.unique hμ)⟩

#check @binary_projective_exists_unique
#check @CantorProjective.projective_exists_of_cantor_equiv
#check @CantorProjective.real_projective_exists
#check @real_projective_exists_unique

/-- The hypotheses are inhabited: consistent point-mass marginals on countably
many real coordinates have an extension. -/
example : ∃ μ : ProbabilityMeasure (ℕ → ℝ),
    IsProjectiveLimit (α := fun _ : ℕ => ℝ) (μ : Measure (ℕ → ℝ))
      (fun S => Measure.dirac (fun _ : S => (0 : ℝ))) := by
  apply CantorProjective.real_projective_exists
  intro S T hTS
  exact (Measure.map_dirac' (Finset.measurable_restrict₂ (X := fun _ : ℕ => ℝ) hTS)
    (fun _ : S => (0 : ℝ))).symm

assert_pure_kernel binary_projective_exists_unique
assert_pure_kernel CantorProjective.real_projective_exists
assert_pure_kernel real_projective_exists_unique

end PhysProof.MeasureExtension.Kolmogorov
