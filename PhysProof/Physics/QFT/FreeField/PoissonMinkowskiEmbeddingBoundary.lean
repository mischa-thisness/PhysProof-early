/- @dashboard
id: poisson_minkowski_embedding_boundary
label: Atomless Volume Embedding Boundary
phase: 6
difficulty: medium
blocks:
blockedBy: poisson_minkowski_infinite_total
desc: Exact interval-image volume excludes inhabited causets in atomless Minkowski volume.
relevance: Separates an interface obstruction from the proved stochastic expected-count law.
diffRationale: Singleton intervals force the obstruction; positive-volume and empty cases test it.
ref: Current VolumeFaithfulEmbedding interface and actual Minkowski four-volume
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/Typeclasses/NoAtoms.html
-/

import PhysProof.Physics.QFT.FreeField.PoissonMinkowskiInfiniteTotal
import PhysProof.Foundations.Pregeometry.FaithfulEmbedding

/-!
# The exact volume-embedding interface excludes atomless geometry

`VolumeFaithfulEmbedding.interval_volume` measures the image of a finite causal
interval, not the surrounding geometric diamond and not an expectation. At a
singleton interval it requires volume one. Atomless geometric volume gives zero.
Thus no inhabited causal set satisfies this interface in geometric Minkowski
volume, even though its order injection and stochastic expected counts are valid.

The existing `zeroVolume_no_volumeFaithfulEmbedding` assumes all sets have zero
volume. The theorem here needs only singleton volumes to vanish. The actual unit
cube has volume one, so the new application is outside that earlier hypothesis.

`legacyMinkowski` explicitly projects the actual ENNReal measure into the existing
real-valued field. This is not a new measure: actual total volume is infinity,
whereas its real projection is zero. All obstruction arguments use singleton
sets of finite volume; no global finiteness is inferred from that projection.
The old interfaces and all opaque propositions remain unchanged. Their axioms
are neither retired nor refuted by this interface theorem.
-/

/- PLAIN
A finite collection of points occupies zero ordinary spacetime volume, even
though it contains one or more points. The old embedding rule asks those two
numbers to be equal. A single point already makes that impossible. The random
construction instead matches average counts to the volume of a surrounding
region, which is a different and compatible statement.
confidence: 99
breaks: This is an obstruction to the present exact field, not to causal-set
physics, stochastic volume reconstruction, or the opaque geometry conjectures.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory
open scoped ENNReal NNReal

namespace PhysProof.PoissonMinkowskiEmbeddingBoundary

open Pregeometry PoissonMinkowskiLocallyFinite PoissonMinkowskiDistinctCount
open PoissonMinkowskiCausalSet PoissonMinkowskiInfiniteTotal
open PoissonMinkowskiCovariance (unitCube unitCube_volume)

/-- Singleton-zero volume already contradicts the current exact interval-image field. -/
theorem no_volumeFaithfulEmbedding_of_singleton_zero {C : Type*} [CausalSet C]
    (x : C) (M : LorentzianManifold)
    (hzero : ∀ y : M.carrier, M.volume {y} = 0) :
    IsEmpty (VolumeFaithfulEmbedding C M) := by
  constructor
  intro e
  have h := e.interval_volume x x
  rw [Set.Icc_self, Set.image_singleton, hzero, causalVolume_self] at h
  norm_num at h

#check no_volumeFaithfulEmbedding_of_singleton_zero

/-- A named adapter to the unchanged legacy field. `Measure.real` loses infinite mass. -/
noncomputable def legacyMinkowski : LorentzianManifold where
  carrier := Spacetime
  dim := 4
  causalOrder := Precedes
  volume := (volume : Measure Spacetime).real
  causal_refl _ := minkowskiPrecedes_refl _
  causal_antisymm _ _ := precedes_antisymm
  causal_trans _ _ _ := minkowskiPrecedes_trans
  volume_nonneg _ := measureReal_nonneg

/-- The actual atomless four-volume gives each singleton zero volume. -/
theorem legacyMinkowski_singleton (x : Spacetime) :
    legacyMinkowski.volume {x} = 0 := by
  change (volume : Measure Spacetime).real {x} = 0
  rw [measureReal_def, measure_singleton]
  rfl

/-- The same volume is nonzero: the actual unit cube has volume one. -/
theorem legacyMinkowski_unitCube : legacyMinkowski.volume unitCube = 1 := by
  simp [legacyMinkowski, measureReal_def, unitCube_volume]

theorem legacyMinkowski_not_zeroVolume :
    ¬ ∀ A : Set Spacetime, legacyMinkowski.volume A = 0 := by
  intro h
  have hc := h unitCube
  rw [legacyMinkowski_unitCube] at hc
  norm_num at hc

/-- Every inhabited causet is excluded, without any Poisson or density premise. -/
theorem legacyMinkowski_no_volumeFaithfulEmbedding {C : Type*} [CausalSet C]
    (x : C) : IsEmpty (VolumeFaithfulEmbedding C legacyMinkowski) :=
  no_volumeFaithfulEmbedding_of_singleton_zero x legacyMinkowski
    legacyMinkowski_singleton

/-- The actual geometric total volume remains infinite. -/
theorem minkowski_volume_univ : (volume : Measure Spacetime) Set.univ = ∞ := by
  have hu : volume (⋃ n : ℕ, trialCube n) = ∞ := by
    rw [measure_iUnion trialCube_disjoint trialCube_measurable]
    simp_rw [trialCube_volume]
    exact ENNReal.tsum_const_eq_top_of_ne_zero one_ne_zero
  exact top_unique (hu ▸ measure_mono (Set.subset_univ (⋃ n : ℕ, trialCube n)))

/-- This control exposes the information lost by the legacy real-valued field. -/
theorem legacyMinkowski_univ_projection :
    (volume : Measure Spacetime) Set.univ = ∞ ∧ legacyMinkowski.volume Set.univ = 0 := by
  refine ⟨minkowski_volume_univ, ?_⟩
  change ((volume : Measure Spacetime) Set.univ).toReal = 0
  rw [minkowski_volume_univ, ENNReal.toReal_top]

/-- Every realized retained carrier has the actual order-preserving injection. -/
noncomputable def retainedOrderEmbedding (ω : Sample) :
    FaithfulEmbedding (CausalEvent (retainedLocations ω)) legacyMinkowski where
  map := CausalEvent.point
  injective := point_injective _
  order_preserving _ _ := Iff.rfl

#check retainedOrderEmbedding

/-- Positive density gives the exact interface obstruction almost surely. -/
theorem samplingLaw_ae_no_volumeFaithfulEmbedding (ρ : ℝ≥0) (hρ : 0 < ρ) :
    ∀ᵐ ω ∂samplingLaw ρ,
      IsEmpty (VolumeFaithfulEmbedding (CausalEvent (retainedLocations ω)) legacyMinkowski) := by
  filter_upwards [samplingLaw_ae_infinite_total ρ hρ] with ω hω
  obtain ⟨x, hx⟩ := hω.2.nonempty
  exact legacyMinkowski_no_volumeFaithfulEmbedding (C := CausalEvent (retainedLocations ω)) ⟨x, hx⟩

/-- Empty causal carriers satisfy the exact interface, for any target. -/
def emptyVolumeEmbedding (C : Type*) [CausalSet C] [IsEmpty C]
    (M : LorentzianManifold) : VolumeFaithfulEmbedding C M where
  map x := isEmptyElim x
  injective x := isEmptyElim x
  order_preserving x := isEmptyElim x
  interval_volume x := isEmptyElim x

private instance causalSetFin (n : ℕ) : CausalSet (Fin n) where
  toPartialOrder := inferInstance
  toLocallyFiniteOrder := inferInstance
  countable := inferInstance

/-- One actual event at the origin meets the order-only interface. -/
noncomputable def oneEventOrderEmbedding : FaithfulEmbedding (Fin 1) legacyMinkowski where
  map _ := (0 : Spacetime)
  injective _ _ _ := Subsingleton.elim _ _
  order_preserving x y := by
    constructor
    · intro _
      exact minkowskiPrecedes_refl _
    · intro _
      exact le_of_eq (Subsingleton.elim x y)

/-- Inhabited control: order succeeds while the current volume field fails. -/
theorem one_event_boundary :
    Nonempty (FaithfulEmbedding (Fin 1) legacyMinkowski) ∧
      IsEmpty (VolumeFaithfulEmbedding (Fin 1) legacyMinkowski) :=
  ⟨⟨oneEventOrderEmbedding⟩, legacyMinkowski_no_volumeFaithfulEmbedding (0 : Fin 1)⟩

/-- Empty control: the nonexistence statement requires an actual event. -/
noncomputable def emptyEventVolumeEmbedding : VolumeFaithfulEmbedding (Fin 0) legacyMinkowski :=
  emptyVolumeEmbedding (Fin 0) legacyMinkowski

example : Nonempty (VolumeFaithfulEmbedding (Fin 0) legacyMinkowski) :=
  ⟨emptyEventVolumeEmbedding⟩

/-- Zero-density samples provide the actual probabilistic empty boundary. -/
theorem zero_density_volumeEmbedding :
    ∀ᵐ ω ∂samplingLaw 0,
      Nonempty (VolumeFaithfulEmbedding (CausalEvent (retainedLocations ω)) legacyMinkowski) := by
  filter_upwards [zero_density_retainedLocations] with ω hω
  letI : IsEmpty (CausalEvent (retainedLocations ω)) := ⟨fun x => by
    simpa only [hω, Set.mem_empty_iff_false] using x.mem⟩
  exact ⟨emptyVolumeEmbedding _ legacyMinkowski⟩

assert_pure_kernel no_volumeFaithfulEmbedding_of_singleton_zero
assert_pure_kernel legacyMinkowski
assert_pure_kernel legacyMinkowski_singleton
assert_pure_kernel legacyMinkowski_unitCube
assert_pure_kernel legacyMinkowski_not_zeroVolume
assert_pure_kernel legacyMinkowski_no_volumeFaithfulEmbedding
assert_pure_kernel minkowski_volume_univ
assert_pure_kernel legacyMinkowski_univ_projection
assert_pure_kernel retainedOrderEmbedding
assert_pure_kernel samplingLaw_ae_no_volumeFaithfulEmbedding
assert_pure_kernel emptyVolumeEmbedding
assert_pure_kernel oneEventOrderEmbedding
assert_pure_kernel one_event_boundary
assert_pure_kernel emptyEventVolumeEmbedding
assert_pure_kernel zero_density_volumeEmbedding

#print axioms no_volumeFaithfulEmbedding_of_singleton_zero
#print axioms retainedOrderEmbedding
#print axioms samplingLaw_ae_no_volumeFaithfulEmbedding
#print axioms one_event_boundary
#print axioms emptyEventVolumeEmbedding
#print axioms zero_density_volumeEmbedding

end PhysProof.PoissonMinkowskiEmbeddingBoundary
