import PhysProof.Physics.Quantum.GridState
import PhysProof.Targets.HolographicEntropyCone
import PhysProof.Util.AssertPureKernel

/-!
# The two-dimensional gapped area-law target

This is an explicitly open manuscript-level target from OpenAI family 265.
Its source development supplies matrix entropy and a subvolume result; it
has not supplied a checked proof of this uniform area law. We use the actual
square-grid Hamiltonian, unique ground state, full-system gap and reduced
matrix entropy, and PhysProof's existing graph cut. No entropy bound is a
premise. The constant is uniform in lattice size and state at fixed q, J, Δ.

Source inspected at adc7f1241b42e322a6451854ab7e4b4c146bf78a:
lean/OAI/MathematicalPhysics/PEPSFilters/Basic.lean, UniformAreaLaw.
The new admission records a target; it does not change the MERA placeholder.
-/
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The open square grid, with both directions of each nearest-neighbour edge. -/
def grid (L : ℕ) : SimpleGraph (Vertex L) where
  Adj v w := ForwardAdjacent v w ∨ ForwardAdjacent w v
  symm := ⟨fun _ _ h => h.symm⟩
  loopless := ⟨by
    intro v
    simp only [ForwardAdjacent]
    omega⟩

instance (L : ℕ) : DecidableRel (grid L).Adj := fun v w => by
  change Decidable (ForwardAdjacent v w ∨ ForwardAdjacent w v)
  unfold ForwardAdjacent
  infer_instance

/-- Boundary size counted by PhysProof's existing oriented-crossing cut. -/
def boundary {L : ℕ} (A : Finset (Vertex L)) : ℝ :=
  Targets.HolographicEntropyCone.cut (grid L) A

theorem corner_boundary : boundary ({(0, 0)} : Finset (Vertex 2)) = 2 := by
  norm_num [boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent,
    Fintype.sum_prod_type, Fin.sum_univ_two]
  norm_cast

/-- Manuscript-level area law. This is a construction target, not a verified
external theorem or a consequence of the subvolume estimate. -/
def UniformAreaLaw : Prop :=
  ∀ q : ℕ, 2 ≤ q → ∀ J Δ : ℝ, 0 < J → 0 < Δ →
    ∃ C : ℝ, 0 < C ∧ ∀ L : ℕ, 2 ≤ L →
      ∀ (hv : Vertex L → Operator L q) (he : Edge L → Operator L q)
        (Ω : State L q) (E₀ : ℝ),
        IsGridHamiltonian J hv he →
        UniqueGround (Hamiltonian hv he) Ω E₀ →
        FullSystemGap (Hamiltonian hv he) Ω E₀ Δ →
        ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A

/-- Open target requested by the integration audit; not a failed proof attempt.
    NOTE: the source's checked subvolume result is weaker than this claim. -/
theorem uniform_area_law_unconditional : UniformAreaLaw := by
  -- NOTE: the checked subvolume estimate does not prove this uniform area law; the target remains open.
  -- TODO: construct a volume-uniform area-law argument from the local gapped Hamiltonian.
  sorry

#check uniform_area_law_unconditional
example : boundary ({(0, 0)} : Finset (Vertex 2)) = 2 := corner_boundary
assert_pure_kernel corner_boundary
end PhysProof.GridAreaLaw
