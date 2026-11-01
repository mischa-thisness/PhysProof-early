import PhysProof.Foundations.Pregeometry.ThreeQutritErasureCode
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastInformationLoss

/-!
# The logical state's contribution to boundary entropy

The same three-qutrit encoder and star graph give different two-share entropies
for pure and mixed logical inputs. Actual partial traces give the quantum
entropy; a separately defined edge-crossing count gives the cut cost. Their
minimum identity is proved for all eight boundary regions.

This is a finite-code instance of the bulk-entropy term discussed by Harlow,
arXiv:1607.03901v2, section 3.2. It asserts no continuum gravity, general RT,
operator-algebra center theorem or opaque HaPPY specification. For mixed inputs
these are subsystem von Neumann entropies. The two pair-region placements tie
at the maximally mixed input; no unique geometry or transition is asserted.
-/

noncomputable section
open BigOperators Braket
namespace PhysProof.ThreeQutritBulkEntropy
open FourQutritPerfectTensor ThreeQutritErasureCode
open QuantumDarwinism.SpectrumBroadcastInformationLoss

/-- The eight possible regions of the three physical boundary sites. -/
inductive Region where
  | empty
  | single (k : Fin 3)
  | pairMissing (k : Fin 3)
  | all
  deriving DecidableEq, Fintype

/-- Actual site subsets, with the missing-site label used for a pair. -/
def boundarySubset : Region → Finset (Fin 3)
  | .empty => ∅
  | .single k => {k}
  | .pairMissing k => Finset.univ.erase k
  | .all => Finset.univ

/-- Exhaustive finite kernel computation: the eight region constructors enumerate
all eight subsets exactly once. This is a combinatorial enumeration, not an
entropy assumption. -/
theorem boundarySubset_bijective : Function.Bijective boundarySubset := by decide

/-- Every boundary subset has exactly the corresponding region constructor. -/
def boundaryEquiv : Region ≃ Finset (Fin 3) :=
  Equiv.ofBijective boundarySubset boundarySubset_bijective

/-- The actual subsystem Hilbert-space index for each region. -/
def Carrier : Region → Type
  | .empty => Unit
  | .single _ => Qutrit
  | .pairMissing _ => Pair
  | .all => Triple

instance carrierFintype (r : Region) : Fintype (Carrier r) := by
  cases r <;> dsimp [Carrier] <;> infer_instance

instance carrierDecidableEq (r : Region) : DecidableEq (Carrier r) := by
  cases r <;> dsimp [Carrier] <;> infer_instance

/-- Add an explicit one-dimensional retained factor before tracing all outputs. -/
def emptySplit : (Unit × Triple) ≃ Triple where
  toFun x := x.2
  invFun x := ((), x)
  left_inv x := by rcases x with ⟨⟨⟩, x⟩; rfl
  right_inv _ := rfl

/-- Actual reduced density operators, including full trace for the empty region. -/
def reduced : (r : Region) → MState Qutrit → MState (Carrier r)
  | .empty, ρ => ((encode ρ).relabel emptySplit).traceRight
  | .single k, ρ => ((encode ρ).relabel (split k)).traceLeft
  | .pairMissing k, ρ => ((encode ρ).relabel (split k)).traceRight
  | .all, ρ => encode ρ

/-- Encoding appends a pure ancilla and permutes coordinates, preserving entropy. -/
theorem entropy_encode (ρ : MState Qutrit) : Sᵥₙ (encode ρ) = Sᵥₙ ρ := by
  rw [encode, Sᵥₙ_relabel, entropy_product, Sᵥₙ_of_pure_zero, add_zero]

/-- A recovered pair carries the logical entropy plus one uniform qutrit. -/
theorem entropy_pair (k : Fin 3) (ρ : MState Qutrit) :
    Sᵥₙ ((encode ρ).relabel (split k)).traceRight = Sᵥₙ ρ + Real.log 3 := by
  have h := congrArg Sᵥₙ (decoded_eq_prod k ρ)
  simpa only [decoded, Sᵥₙ_relabel, entropy_product, uniform_entropy,
    Fintype.card_fin, ZMod.card] using! h

/-- Each individual share has its earned state-independent entropy. -/
theorem entropy_single (k : Fin 3) (ρ : MState Qutrit) :
    Sᵥₙ ((encode ρ).relabel (split k)).traceLeft = Real.log 3 := by
  rw [single_share_uniform, uniform_entropy]
  norm_num [Qutrit]

/-- All subsystem entropies, derived from the actual reductions. -/
theorem entropy_reduced (r : Region) (ρ : MState Qutrit) :
    Sᵥₙ (reduced r ρ) = match r with
      | .empty => 0
      | .single _ => Real.log 3
      | .pairMissing _ => Sᵥₙ ρ + Real.log 3
      | .all => Sᵥₙ ρ := by
  cases r with
  | empty =>
    change Sᵥₙ (((encode ρ).relabel emptySplit).traceRight : MState Unit) = 0
    exact Sᵥₙ_unit_zero _
  | single k => exact entropy_single k ρ
  | pairMissing k => exact entropy_pair k ρ
  | all => exact entropy_encode ρ

/-- One bulk vertex (none) and three boundary vertices (some k). -/
abbrev Vertex := Option (Fin 3)

/-- Each actual star edge joins the bulk vertex to one boundary vertex.
The orientation only lists each undirected edge once. -/
def starEdges : Finset (Vertex × Vertex) :=
  Finset.univ.image (fun k : Fin 3 => (none, some k))

/-- Membership in a cut side, fixing the boundary region and choosing the bulk side. -/
def inside (r : Region) (bulkInside : Bool) : Vertex → Bool
  | none => bulkInside
  | some k => decide (k ∈ boundarySubset r)

/-- Count crossing edges of the independently specified three-edge graph. -/
def capacity (r : Region) (bulkInside : Bool) : ℕ :=
  (starEdges.filter (fun e => inside r bulkInside e.1 ≠ inside r bulkInside e.2)).card

/-- Finite kernel enumeration of the three concrete star edges. -/
theorem starEdges_card : starEdges.card = 3 := by decide

/-- Finite kernel computation of all eight regions against each bulk placement.
These capacities count actual edges and use no density matrix or entropy. -/
theorem capacity_values (r : Region) :
    (capacity r false, capacity r true) = match r with
      | .empty => (0, 3)
      | .single _ => (1, 2)
      | .pairMissing _ => (2, 1)
      | .all => (3, 0) := by
  revert r
  decide

/-- Edge cost plus the logical state's entropy exactly when the bulk is included. -/
def generalizedCost (r : Region) (ρ : MState Qutrit) (bulkInside : Bool) : ℝ :=
  (capacity r bulkInside : ℝ) * Real.log 3 + if bulkInside then Sᵥₙ ρ else 0

/-- Actual qutrit entropy bounds, including singular and pure inputs. -/
theorem logical_entropy_bounds (ρ : MState Qutrit) :
    0 ≤ Sᵥₙ ρ ∧ Sᵥₙ ρ ≤ Real.log 3 := by
  refine ⟨Sᵥₙ_nonneg ρ, ?_⟩
  simpa [Qutrit] using Sᵥₙ_le_log_d ρ

/-- For every boundary region, the actual subsystem entropy is the minimum of
both independently computed generalized star-cut costs. -/
theorem entropy_eq_min_generalizedCost (r : Region) (ρ : MState Qutrit) :
    Sᵥₙ (reduced r ρ) = min (generalizedCost r ρ false) (generalizedCost r ρ true) := by
  obtain ⟨h0, hmax⟩ := logical_entropy_bounds ρ
  have hlog : 0 ≤ Real.log 3 := Real.log_nonneg (by norm_num)
  have hc := capacity_values r
  have hc0 := congrArg Prod.fst hc
  have hc1 := congrArg Prod.snd hc
  rw [entropy_reduced]
  cases r <;> simp only at hc0 hc1 ⊢ <;>
    simp only [generalizedCost, hc0, hc1, Bool.false_eq_true, ↓reduceIte,
      Nat.cast_zero, Nat.cast_one, Nat.cast_ofNat, zero_mul,
      one_mul, add_zero, zero_add]
  · rw [min_eq_left (by linarith)]
  · rw [min_eq_left (by linarith)]
  · rw [min_eq_right (by linarith)]
    ring
  · rw [min_eq_right (by linarith)]

/-- A pure logical input contributes zero bulk entropy to a two-share region. -/
theorem pair_pure_control (k : Fin 3) :
    Sᵥₙ (reduced (.pairMissing k) (MState.pure (Ket.basis (0 : Qutrit)))) =
      Real.log 3 := by
  simp [entropy_reduced]

/-- The same encoder with uniform logical input has twice the pair entropy. -/
theorem pair_uniform_control (k : Fin 3) :
    Sᵥₙ (reduced (.pairMissing k) (MState.uniform : MState Qutrit)) =
      2 * Real.log 3 := by
  rw [entropy_reduced, uniform_entropy]
  norm_num [Qutrit]
  ring

/-- Fixed graph and region cannot determine entropy independently of the input state. -/
theorem no_input_independent_pair_entropy (k : Fin 3) :
    ¬ ∃ c : ℝ, ∀ ρ : MState Qutrit, Sᵥₙ (reduced (.pairMissing k) ρ) = c := by
  rintro ⟨c, hc⟩
  have hp := hc (MState.pure (Ket.basis (0 : Qutrit)))
  have hu := hc MState.uniform
  rw [pair_pure_control] at hp
  rw [pair_uniform_control] at hu
  have hlog : 0 < Real.log 3 := Real.log_pos (by norm_num)
  linarith

/-- The two pair-region costs tie at maximal mixing; uniqueness is not asserted. -/
theorem pair_uniform_cost_tie (k : Fin 3) :
    generalizedCost (.pairMissing k) MState.uniform false =
      generalizedCost (.pairMissing k) MState.uniform true := by
  have hc := capacity_values (.pairMissing k)
  have hc0 := congrArg Prod.fst hc
  have hc1 := congrArg Prod.snd hc
  simp only at hc0 hc1
  simp [generalizedCost, hc0, hc1, uniform_entropy, Qutrit]
  ring

#check entropy_eq_min_generalizedCost
#check no_input_independent_pair_entropy
/-- The kernel evaluates the finite subset enumeration: removing site zero
retains sites one and two. -/
example : boundarySubset (.pairMissing 0) = {1, 2} := by decide
example : Sᵥₙ (reduced .empty (MState.uniform : MState Qutrit)) = 0 :=
  entropy_reduced _ _

assert_pure_kernel Region
assert_pure_kernel boundarySubset
assert_pure_kernel boundarySubset_bijective
assert_pure_kernel boundaryEquiv
assert_pure_kernel Carrier
assert_pure_kernel carrierFintype
assert_pure_kernel carrierDecidableEq
assert_pure_kernel emptySplit
assert_pure_kernel reduced
assert_pure_kernel entropy_encode
assert_pure_kernel entropy_pair
assert_pure_kernel entropy_single
assert_pure_kernel entropy_reduced
assert_pure_kernel Vertex
assert_pure_kernel starEdges
assert_pure_kernel inside
assert_pure_kernel capacity
assert_pure_kernel starEdges_card
assert_pure_kernel capacity_values
assert_pure_kernel generalizedCost
assert_pure_kernel logical_entropy_bounds
assert_pure_kernel entropy_eq_min_generalizedCost
assert_pure_kernel pair_pure_control
assert_pure_kernel pair_uniform_control
assert_pure_kernel no_input_independent_pair_entropy
assert_pure_kernel pair_uniform_cost_tie
#print axioms entropy_encode
#print axioms entropy_pair
#print axioms entropy_reduced
#print axioms boundarySubset_bijective
#print axioms capacity_values
#print axioms entropy_eq_min_generalizedCost
#print axioms no_input_independent_pair_entropy
#print axioms pair_uniform_cost_tie
end PhysProof.ThreeQutritBulkEntropy
