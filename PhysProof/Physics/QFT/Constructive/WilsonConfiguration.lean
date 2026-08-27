/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: wilson_configuration
label: The Wilson configuration space with product Haar
phase: 4
difficulty: medium
blocks:
blockedBy:
desc: road-003 U2 — the finite-lattice gauge configuration space as the finite product ∏_{e ∈ E} SU(N), carrying the NORMALIZED product Haar probability measure, fully constructed (no assumed fields). suHaar = the Haar measure of SU(N) normalized at the whole compact group (haarMeasure ⊤, normalization kernel-checked via haarMeasure_self); configMeasure = its finite product with the probability instance derived, not asserted. The 2×2-lattice SU(2) anchor instantiates concretely (the road's computable non-degeneracy obligation). Rides the s888 in-house bricks: UnitaryGroupCompact (compactness of SU(N) + its topological-group structure, both absent from Mathlib at our pin) and MatrixMeasurableSpace (the Borel structure on complex matrices, also absent).
relevance: M1 of the D1 summit ladder (STRATEGY.md): the Wilson-Gibbs measure dμ_β = Z⁻¹·exp(−β·S_Wilson)·∏ dHaar needs exactly this base measure. Until s888 the repo had NO gauge-group measure at all — WilsonLoopExpectation has assumed fields, and the OS road's measure is the trivial vacuum. This module is the first genuinely constructed measure on a gauge configuration space in the tree. Next (U3): the Gibbs density exp(−β·S_Wilson) against this measure with Z > 0 proved.
diffRationale: Medium — the assembly is short BECAUSE the session's two shim bricks made it short; the measured absences (compactness, Borel structure, SU topological-group instance) were the real cost.
ref: META/osforgff-audit-2026-08-26.md; road-2026-08-26-003 U2; docs/STRATEGY.md § Summit reframe (M1); docs/YANG-MILLS-CONSTRUCTION.md Layer 12
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-26
---
# The Wilson configuration space, with its product Haar probability measure

The finite-lattice gauge configuration space `E → SU(N)` (one group element
per edge), carrying the normalized product Haar measure — the base measure
of the Wilson–Gibbs measure the D1 summit is priced on. Everything here is
CONSTRUCTED: the normalization `suHaar univ = 1` is a kernel-checked
theorem (not an assumed field), and the product probability instance is
derived from Mathlib's `pi.instIsProbabilityMeasure`.
-/

import PhysProof.Analysis.Matrix.UnitaryGroupCompact
import PhysProof.Mathlib.MatrixMeasurableSpace
import Mathlib.MeasureTheory.Measure.Haar.Basic
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace WilsonConfiguration

open Matrix MeasureTheory TopologicalSpace

/-- The gauge group of the lattice theory: `SU(N)` as a compact topological
group (compactness and the topological-group structure are the s888 in-house
bricks in `UnitaryGroupCompact.lean`). -/
abbrev GaugeGroup (N : ℕ) := Matrix.specialUnitaryGroup (Fin N) ℂ

/-- Second countability of `SU(N)` — Mathlib's subtype instance is stated
for `(s : Set α)` and never fires on the `SetLike` submonoid coercion, so
the induced-topology transfer is named here. `Pi.borelSpace` on the
configuration space consumes this. -/
instance (N : ℕ) : SecondCountableTopology (GaugeGroup N) :=
  Topology.IsEmbedding.subtypeVal.secondCountableTopology

/-- **The normalized Haar measure on `SU(N)`** — `haarMeasure` at the whole
compact group (`⊤ : PositiveCompacts`), so the normalization is by
construction rather than by a chosen constant. -/
noncomputable def suHaar (N : ℕ) : Measure (GaugeGroup N) :=
  Measure.haarMeasure (⊤ : PositiveCompacts (GaugeGroup N))

/-- **The Haar measure of the whole group is `1`** — `haarMeasure_self` at
`K₀ = ⊤`. This is the normalization the Wilson–Gibbs construction consumes,
kernel-checked. -/
theorem suHaar_univ (N : ℕ) : suHaar N Set.univ = 1 := by
  have h := Measure.haarMeasure_self
    (K₀ := (⊤ : PositiveCompacts (GaugeGroup N)))
  simpa [suHaar] using h

/-- `suHaar` is a probability measure. -/
instance suHaar_isProbability (N : ℕ) : IsProbabilityMeasure (suHaar N) :=
  ⟨suHaar_univ N⟩

/-- `suHaar` is left-invariant — `haarMeasure`'s own instance, re-exported
because `suHaar` is a `def` and instance search does not unfold it. The
product measure inherits invariance through `pi.isMulLeftInvariant`. -/
instance suHaar_isMulLeftInvariant (N : ℕ) :
    (suHaar N).IsMulLeftInvariant :=
  Measure.isMulLeftInvariant_haarMeasure _

/-- **The Wilson configuration space**: one gauge-group element per lattice
edge. For a finite edge set this is a compact topological group under
pointwise operations (all instances derived). -/
abbrev ConfigSpace (N : ℕ) (E : Type*) := E → GaugeGroup N

/-- **The product Haar measure on the configuration space** — the base
measure of the Wilson–Gibbs measure. An `abbrev` deliberately: a `def`
would hide `Measure.pi` from the probability-instance search (measured in
the s888 audit probe). -/
noncomputable abbrev configMeasure (N : ℕ) (E : Type*) [Fintype E] :
    Measure (ConfigSpace N E) :=
  Measure.pi fun _ => suHaar N

/-- The configuration measure is a probability measure — derived from the
factor instances, not asserted. -/
example (N : ℕ) (E : Type*) [Fintype E] :
    IsProbabilityMeasure (configMeasure N E) := inferInstance

/-- **The named probability certificate** for the configuration measure (the
`example` above shows it is found by search; this names it so downstream
files and the guards can reference it). -/
theorem configMeasure_univ (N : ℕ) (E : Type*) [Fintype E] :
    configMeasure N E Set.univ = 1 :=
  measure_univ

/-- **The 2×2-lattice `SU(2)` anchor** (the road's computable non-degeneracy
obligation): the configuration space of the 2×2 periodic lattice (8 edges)
over `SU(2)` carries its product Haar probability measure, concretely
instantiated. -/
theorem su2_lattice_anchor :
    configMeasure 2 (Fin 8) Set.univ = 1 :=
  configMeasure_univ 2 (Fin 8)

/-- The configuration space is compact (pointwise from the factor). -/
example (N : ℕ) (E : Type*) : CompactSpace (ConfigSpace N E) := inferInstance

/-- The configuration space is a topological group (pointwise). -/
example (N : ℕ) (E : Type*) : IsTopologicalGroup (ConfigSpace N E) :=
  inferInstance

-- Type-check verification (Core Principle 6)
#check @GaugeGroup
#check @suHaar
#check @suHaar_univ
#check @configMeasure
#check @configMeasure_univ
#check @su2_lattice_anchor

end WilsonConfiguration
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.WilsonConfiguration
assert_no_sorry suHaar_univ
assert_no_sorry configMeasure_univ
assert_no_sorry su2_lattice_anchor
end PhysProof.WilsonConfiguration
-- ============================================================

-- ============================================================
-- Pure-kernel guards: the whole assembly — normalization, product,
-- anchor — rides Mathlib's Haar + pi machinery and the s888 bricks;
-- no project axiom, no sorry, no native_decide.
namespace PhysProof.WilsonConfiguration
assert_pure_kernel suHaar_univ
assert_pure_kernel configMeasure_univ
assert_pure_kernel su2_lattice_anchor
end PhysProof.WilsonConfiguration
-- ============================================================
