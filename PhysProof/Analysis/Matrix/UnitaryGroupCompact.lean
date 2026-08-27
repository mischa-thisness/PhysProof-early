/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: unitary_group_compact
label: Compactness of U(n) and SU(n)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: road-003 U2's first brick, priced by the s888 audit (META/osforgff-audit-2026-08-26.md) — Mathlib at our pin has NO compactness statement for Matrix.unitaryGroup or specialUnitaryGroup, and the M1 Wilson-Gibbs configuration space needs a compact group for the normalized Haar measure. Proved here in-house — entry bound (a unitary matrix's entries lie in the closed unit ball, read off the diagonal of star U * U = 1), closedness (preimage of {(1,1)} under the continuous U ↦ (star U * U, U * star U)), containment in the compact pi-of-closed-balls (Tychonoff), and closed-subset-of-compact. SU(n) follows as the intersection with the closed det = 1 level set. CompactSpace instances registered for both.
relevance: The D1 summit (Osterwalder-Seiler strong-coupling gap via the Wilson-Gibbs measure) needs the finite-lattice configuration space ∏_{e ∈ E} SU(N) as a compact group carrying normalized Haar — the s888 probe verified every other ingredient exists in Mathlib (haarMeasure at ⊤ PositiveCompacts, pi.instIsProbabilityMeasure); this was the one absent brick. Charter Layer 6/12.
diffRationale: Medium — the four steps are standard (Heine-Borel via Tychonoff on the entry balls), and the value is that the census was right: nothing here existed at the pin.
ref: META/osforgff-audit-2026-08-26.md (the pricing measurement); road-2026-08-26-003 U2; docs/YANG-MILLS-CONSTRUCTION.md Layer 12
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-26
---
# Compactness of the unitary and special unitary groups

The one missing brick the s888 M1 feasibility probe found: Mathlib (at our
pin) has `Matrix.unitaryGroup`, its group and topological-group structure,
Haar measures on compact groups, and finite products of probability
measures — but no statement anywhere that `U(n)` is compact. Without it the
normalized Haar measure on the lattice configuration space `∏ SU(N)` cannot
be assembled. Proved here: entries of a unitary matrix are bounded by `1`
(the diagonal of `Uᴴ U = 1` is a sum of squared norms), the unitary set is
closed, it sits inside the compact product of closed unit balls, and a
closed subset of a compact set is compact. `SU(n)` is the intersection with
the closed `det = 1` level set.
-/

import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Topology.Instances.Matrix
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Complex.Norm
import Mathlib.Analysis.RCLike.Basic
import Mathlib.Data.Complex.BigOperators
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryGroupCompact

open Matrix Set Metric

variable (n : ℕ)

/-- **Entries of a unitary matrix lie in the closed unit ball.** The `(i,i)`
entry of `Uᴴ U = 1` reads `∑ₖ ‖U k i‖² = 1` (each term `conj z · z` is
`normSq z`), so every single term is at most `1`. -/
theorem norm_entry_le_one {U : Matrix (Fin n) (Fin n) ℂ}
    (hU : U ∈ Matrix.unitaryGroup (Fin n) ℂ) (k i : Fin n) : ‖U k i‖ ≤ 1 := by
  have h : star U * U = 1 := Matrix.mem_unitaryGroup_iff'.mp hU
  have hii : (star U * U) i i = (1 : Matrix (Fin n) (Fin n) ℂ) i i := by rw [h]
  rw [Matrix.mul_apply, Matrix.one_apply_eq] at hii
  have hterm : ∀ j, (star U) i j * U j i = (Complex.normSq (U j i) : ℂ) := by
    intro j
    rw [Matrix.star_apply, RCLike.star_def]
    exact (Complex.normSq_eq_conj_mul_self).symm
  rw [Finset.sum_congr rfl fun j _ => hterm j] at hii
  have hre : (∑ j, (Complex.normSq (U j i) : ℂ)).re = 1 := by rw [hii]; simp
  rw [Complex.re_sum] at hre
  simp only [Complex.ofReal_re] at hre
  have hle : Complex.normSq (U k i) ≤ 1 := by
    rw [← hre]
    exact Finset.single_le_sum (f := fun j => Complex.normSq (U j i))
      (fun j _ => Complex.normSq_nonneg _) (Finset.mem_univ k)
  rw [Complex.normSq_eq_norm_sq] at hle
  nlinarith [norm_nonneg (U k i)]

/-- **The unitary set is closed**: it is the preimage of `{(1,1)}` under the
continuous map `U ↦ (Uᴴ U, U Uᴴ)`. -/
theorem isClosed_unitaryGroup :
    IsClosed ((Matrix.unitaryGroup (Fin n) ℂ : Submonoid _)
      : Set (Matrix (Fin n) (Fin n) ℂ)) := by
  have hf : Continuous fun U : Matrix (Fin n) (Fin n) ℂ =>
      (star U * U, U * star U) :=
    (continuous_id.matrix_conjTranspose.matrix_mul continuous_id).prodMk
      (continuous_id.matrix_mul continuous_id.matrix_conjTranspose)
  have hset : ((Matrix.unitaryGroup (Fin n) ℂ : Submonoid _)
        : Set (Matrix (Fin n) (Fin n) ℂ))
      = (fun U : Matrix (Fin n) (Fin n) ℂ => (star U * U, U * star U))
          ⁻¹' {(1, 1)} := by
    ext U
    simp [Unitary.mem_iff, Prod.ext_iff]
  rw [hset]
  exact IsClosed.preimage hf isClosed_singleton

/-- **`U(n)` is compact**: closed (above) and contained in the compact
product of closed unit balls (Tychonoff over the entries, using the entry
bound). -/
theorem isCompact_unitaryGroup :
    IsCompact ((Matrix.unitaryGroup (Fin n) ℂ : Submonoid _)
      : Set (Matrix (Fin n) (Fin n) ℂ)) := by
  have hpi : IsCompact (Set.pi Set.univ fun _ : Fin n =>
      Set.pi Set.univ fun _ : Fin n => closedBall (0 : ℂ) 1) :=
    isCompact_univ_pi fun _ =>
      isCompact_univ_pi fun _ => isCompact_closedBall 0 1
  refine IsCompact.of_isClosed_subset hpi (isClosed_unitaryGroup n) ?_
  intro U hU
  intro k _
  intro i _
  rw [mem_closedBall_zero_iff]
  exact norm_entry_le_one n hU k i

/-- `U(n)` as a topological space is compact. -/
instance : CompactSpace (Matrix.unitaryGroup (Fin n) ℂ) :=
  isCompact_iff_compactSpace.mp (isCompact_unitaryGroup n)

/-- **`SU(n)` is compact**: the intersection of the compact unitary set with
the closed `det = 1` level set. -/
theorem isCompact_specialUnitaryGroup :
    IsCompact ((Matrix.specialUnitaryGroup (Fin n) ℂ : Submonoid _)
      : Set (Matrix (Fin n) (Fin n) ℂ)) := by
  have hset : ((Matrix.specialUnitaryGroup (Fin n) ℂ : Submonoid _)
        : Set (Matrix (Fin n) (Fin n) ℂ))
      = ((Matrix.unitaryGroup (Fin n) ℂ : Submonoid _)
          : Set (Matrix (Fin n) (Fin n) ℂ))
        ∩ (fun U : Matrix (Fin n) (Fin n) ℂ => U.det) ⁻¹' {1} := by
    ext U
    simp [Matrix.mem_specialUnitaryGroup_iff]
  rw [hset]
  exact (isCompact_unitaryGroup n).inter_right
    (IsClosed.preimage (continuous_id.matrix_det) isClosed_singleton)

/-- `SU(n)` as a topological space is compact. -/
instance : CompactSpace (Matrix.specialUnitaryGroup (Fin n) ℂ) :=
  isCompact_iff_compactSpace.mp (isCompact_specialUnitaryGroup n)

/-- **`SU(n)` is a topological group.** Multiplication restricts from
(continuous) matrix multiplication and the group inverse IS the conjugate
transpose (`Matrix.star_eq_inv`). Mathlib's generic
`IsTopologicalGroup (unitary R)` instance does not apply —
`specialUnitaryGroup` is a different submonoid of the matrix ring — so the
instance the Haar measure needs is supplied here. -/
instance : IsTopologicalGroup (Matrix.specialUnitaryGroup (Fin n) ℂ) where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact (continuous_subtype_val.comp continuous_fst).matrix_mul
      (continuous_subtype_val.comp continuous_snd)
  continuous_inv := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.matrix_conjTranspose

-- Type-check verification (Core Principle 6)
#check @norm_entry_le_one
#check @isClosed_unitaryGroup
#check @isCompact_unitaryGroup
#check @isCompact_specialUnitaryGroup

-- Inline probes (Core Principle 6): the instances the M1 assembly will ask
-- for are now found by typeclass search.
example : CompactSpace (Matrix.unitaryGroup (Fin 2) ℂ) := inferInstance
example : CompactSpace (Matrix.specialUnitaryGroup (Fin 2) ℂ) := inferInstance
-- (`IsTopologicalGroup (unitaryGroup n ℂ)` lives elsewhere in Mathlib and was
-- verified present in the full environment by the s888 audit probe.)

end UnitaryGroupCompact
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnitaryGroupCompact
assert_no_sorry norm_entry_le_one
assert_no_sorry isClosed_unitaryGroup
assert_no_sorry isCompact_unitaryGroup
assert_no_sorry isCompact_specialUnitaryGroup
end PhysProof.UnitaryGroupCompact
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryGroupCompact
assert_pure_kernel norm_entry_le_one
assert_pure_kernel isClosed_unitaryGroup
assert_pure_kernel isCompact_unitaryGroup
assert_pure_kernel isCompact_specialUnitaryGroup
end PhysProof.UnitaryGroupCompact
-- ============================================================
