/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: matrix_measurable_space
label: Borel measurable structure on complex matrices
phase: 1
difficulty: trivial
blocks:
blockedBy:
desc: Upstream-candidate shim (s888, road-003 U2): Mathlib at our pin has NO MeasurableSpace instance on Matrix m n ℂ (the type synonym does not inherit the pi instances), so the Haar measure on matrix groups cannot even be typed. Declares the Borel sigma-algebra and its BorelSpace certificate. Two instances, no theorems — the smallest honest shim.
relevance: The M1 Wilson-Gibbs configuration space (WilsonConfiguration.lean) needs SU(N) as a measurable Borel group; the subtype instances derive from these.
ref: META/osforgff-audit-2026-08-26.md; road-2026-08-26-003 U2
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-26
---
# Borel measurable structure on `Matrix m n ℂ`

Mathlib at our pin gives `Matrix` its topology (`Topology/Instances/Matrix`)
but no measurable structure — the type synonym does not inherit the pi
`MeasurableSpace`. These two instances declare the Borel σ-algebra of that
topology, which is what every measure on a matrix group needs. Upstream
candidate; if Mathlib grows its own instance at a future pin, this file
retires in the bump.
-/

import Mathlib.Topology.Instances.Matrix
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.Analysis.Complex.Basic

set_option autoImplicit false

namespace PhysProof

/-- The Borel σ-algebra on complex matrices (of the pi topology the matrix
type carries). -/
noncomputable instance matrixMeasurableSpace {m n : Type*} [Fintype m]
    [Fintype n] : MeasurableSpace (Matrix m n ℂ) := borel _

/-- The declared σ-algebra IS the Borel one — by construction. -/
instance matrixBorelSpace {m n : Type*} [Fintype m] [Fintype n] :
    BorelSpace (Matrix m n ℂ) := ⟨rfl⟩

/-- Second countability of the matrix topology — transferred along the type
synonym (`Matrix`'s `TopologicalSpace` is definitionally the pi instance, so
`inferInstanceAs` closes it). Needed by `Pi.borelSpace` when the
configuration space `E → SU(N)` asks for its Borel certificate. -/
instance matrixSecondCountable {m n : Type*} [Fintype m] [Fintype n] :
    SecondCountableTopology (Matrix m n ℂ) :=
  inferInstanceAs (SecondCountableTopology (m → n → ℂ))

end PhysProof
