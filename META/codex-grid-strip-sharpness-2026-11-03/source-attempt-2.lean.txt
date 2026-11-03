import PhysProof.Targets.GridIsoperimetry
import PhysProof.Physics.Quantum.GridArbitraryCut

/-!
# Exact entropy saturation on strips of prescribed width

The first `k` rows of an open `L × L` grid contain `kL` sites and have `L`
crossing edges when `0 < k < L`. If `2k ≤ L`, an actual normalized state
attains entropy `kL log q = (k log q) * boundary` and complementary mutual
information `(2k log q) * boundary`, for every positive on-site dimension q.
The matching upper bound holds for every normalized state on this strip.

Thus the width-dependent coefficient in the proper-row-strip entropy estimate
is attained, including unbalanced cuts. The empty and full strips have zero
boundary; the `boundary = L` formula deliberately requires a proper strip.
The state is constructed through the arbitrary-cut maximal-entanglement API.
No Hamiltonian, ground-state, preparation circuit, or spectral gap is claimed.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The first `k` rows of the square grid of side `L`. -/
def rowPrefix (L k : ℕ) : Finset (Vertex L) :=
  Finset.univ.filter (fun v => v.1.val < k)

@[simp] theorem mem_rowPrefix {L k : ℕ} (v : Vertex L) :
    v ∈ rowPrefix L k ↔ v.1.val < k := by
  simp [rowPrefix]

@[simp] theorem rowPrefix_zero (L : ℕ) : rowPrefix L 0 = ∅ := by
  ext v
  simp [rowPrefix]

@[simp] theorem rowPrefix_full (L : ℕ) : rowPrefix L L = Finset.univ := by
  ext v
  simp [rowPrefix]

/-- A strip vertex is a row in `Fin k` and a column in `Fin L`. -/
def rowPrefixEquiv (L k : ℕ) (hk : k ≤ L) :
    {v : Vertex L // v ∈ rowPrefix L k} ≃ Fin k × Fin L where
  toFun v := (⟨v.val.1.val, (mem_rowPrefix v.val).mp v.property⟩, v.val.2)
  invFun v := ⟨(⟨v.1.val, by have := v.1.isLt; omega⟩, v.2), by
    simp only [mem_rowPrefix]; exact v.1.isLt⟩
  left_inv v := by apply Subtype.ext; rfl
  right_inv v := rfl

theorem card_rowPrefix (L k : ℕ) (hk : k ≤ L) : (rowPrefix L k).card = k * L := by
  have h := Fintype.card_congr (rowPrefixEquiv L k hk)
  simpa only [Fintype.card_coe, Fintype.card_prod, Fintype.card_fin] using h

theorem card_compl_rowPrefix (L k : ℕ) (hk : k ≤ L) :
    (rowPrefix L k)ᶜ.card = (L - k) * L := by
  rw [Finset.card_compl, card_rowPrefix L k hk]
  simp only [Vertex, Fintype.card_prod, Fintype.card_fin]
  exact (Nat.sub_mul L k L).symm

/-- Any crossing edge passes from row `k-1` to row `k` at a fixed column. -/
theorem crossingEdge_rowPrefix_coordinates {L k : ℕ}
    (e : CrossingEdge (rowPrefix L k)) :
    e.val.val.1.1.val = k - 1 ∧ e.val.val.2.1.val = k ∧
      e.val.val.1.2 = e.val.val.2.2 := by
  have ha := e.val.property
  have hc := e.property
  simp only [Crosses, mem_rowPrefix] at hc
  rcases ha with ⟨hi, hj⟩ | ⟨hi, hj⟩
  · exact ⟨by omega, by omega, hj⟩
  · have hr := congrArg Fin.val hi
    omega

/-- A nonempty proper strip has one crossing edge at every column. -/
def rowPrefixCrossingEdge (L k : ℕ) (hk : 0 < k) (hkL : k < L) (j : Fin L) :
    CrossingEdge (rowPrefix L k) :=
  ⟨⟨((⟨k - 1, by omega⟩, j), (⟨k, hkL⟩, j)),
    Or.inl ⟨by dsimp; omega, rfl⟩⟩,
    Or.inl ⟨by simp only [mem_rowPrefix]; omega,
      by simp only [mem_rowPrefix]; omega⟩⟩

/-- The strip's oriented crossing edges are in bijection with its columns. -/
def rowPrefixCrossingEdgeEquiv (L k : ℕ) (hk : 0 < k) (hkL : k < L) :
    CrossingEdge (rowPrefix L k) ≃ Fin L where
  toFun e := e.val.val.1.2
  invFun j := rowPrefixCrossingEdge L k hk hkL j
  left_inv e := by
    obtain ⟨hi, hj, hc⟩ := crossingEdge_rowPrefix_coordinates e
    apply Subtype.ext
    apply Subtype.ext
    apply Prod.ext
    · apply Prod.ext
      · apply Fin.ext
        exact hi.symm
      · rfl
    · apply Prod.ext
      · apply Fin.ext
        exact hj.symm
      · exact hc
  right_inv j := rfl

theorem boundary_rowPrefix (L k : ℕ) (hk : 0 < k) (hkL : k < L) :
    boundary (rowPrefix L k) = L := by
  rw [← card_crossingEdge, Fintype.card_congr (rowPrefixCrossingEdgeEquiv L k hk hkL),
    Fintype.card_fin]

/-- Every normalized state obeys the width-dependent linear bound on this
proper strip; the next theorem attains it when the strip is the smaller side. -/
theorem entropy_rowPrefix_le {L k q : ℕ} (hk : 0 < k) (hkL : k < L)
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    vonNeumannEntropy Ω (rowPrefix L k) ≤
      ((k : ℝ) * Real.log q) * boundary (rowPrefix L k) := by
  calc
    _ ≤ ((rowPrefix L k).card : ℝ) * Real.log q :=
      vonNeumannEntropy_le_volume Ω hΩ _
    _ = _ := by
      rw [card_rowPrefix L k (by omega), boundary_rowPrefix L k hk hkL]
      push_cast
      ring

/-- The same actual normalized state attains the strip's volume and linear
boundary entropy bounds and twice that entropy as complementary MI. -/
theorem exists_rowPrefix_entropy_mutualInfo_saturation
    (L k q : ℕ) (hq : 0 < q) (hk : 0 < k) (hhalf : 2 * k ≤ L) :
    ∃ Ω : State L q, ‖Ω‖ = 1 ∧
      vonNeumannEntropy Ω (rowPrefix L k) = ((k * L : ℕ) : ℝ) * Real.log q ∧
      vonNeumannEntropy Ω (rowPrefix L k) =
        ((k : ℝ) * Real.log q) * boundary (rowPrefix L k) ∧
      mutualInformation Ω (rowPrefix L k) (rowPrefix L k)ᶜ =
        (2 * (k : ℝ) * Real.log q) * boundary (rowPrefix L k) := by
  have hkL : k < L := by omega
  have hcard : (rowPrefix L k).card ≤ (rowPrefix L k)ᶜ.card := by
    rw [card_rowPrefix L k (by omega), card_compl_rowPrefix L k (by omega)]
    exact Nat.mul_le_mul_right L (by omega : k ≤ L - k)
  obtain ⟨Ω, hΩ, hS⟩ :=
    exists_state_entropy_eq_volume_of_card_le_compl hq (rowPrefix L k) hcard
  rw [card_rowPrefix L k (by omega)] at hS
  have hboundary : vonNeumannEntropy Ω (rowPrefix L k) =
      ((k : ℝ) * Real.log q) * boundary (rowPrefix L k) := by
    rw [hS, boundary_rowPrefix L k hk hkL]
    push_cast
    ring
  refine ⟨Ω, hΩ, hS, hboundary, ?_⟩
  rw [mutualInformation_compl_right Ω hΩ, hboundary]
  ring

/-- An unbalanced one-row strip of a three-by-three grid has three sites,
six exterior sites, and three crossing edges. -/
example : (rowPrefix 3 1).card = 3 ∧ (rowPrefix 3 1)ᶜ.card = 6 ∧
    boundary (rowPrefix 3 1) = 3 := by
  norm_num [card_rowPrefix, card_compl_rowPrefix, boundary_rowPrefix]

example : ∃ Ω : State 3 3, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω (rowPrefix 3 1) = 3 * Real.log 3 ∧
    mutualInformation Ω (rowPrefix 3 1) (rowPrefix 3 1)ᶜ = 6 * Real.log 3 ∧
    0 < vonNeumannEntropy Ω (rowPrefix 3 1) := by
  obtain ⟨Ω, hΩ, hS, _, hI⟩ :=
    exists_rowPrefix_entropy_mutualInfo_saturation 3 1 3 (by norm_num) (by norm_num)
      (by norm_num)
  have hS' : vonNeumannEntropy Ω (rowPrefix 3 1) = 3 * Real.log 3 := by
    simpa using hS
  refine ⟨Ω, hΩ, hS', ?_, ?_⟩
  · rw [hI, boundary_rowPrefix 3 1 (by norm_num) (by norm_num)]
    norm_num
    ring
  · rw [hS']
    exact mul_pos (by norm_num) (Real.log_pos (by norm_num))

/-- Empty and full strips are outside the proper-strip boundary formula. -/
example : boundary (rowPrefix 3 0) = 0 ∧ boundary (rowPrefix 3 3) = 0 := by
  simp

example : (rowPrefix 3 0).card = 0 ∧ (rowPrefix 3 3).card = 9 := by
  norm_num [card_rowPrefix]

/-- The dimension-one endpoint still attains both bounds, at zero. -/
example : ∃ Ω : State 3 1, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω (rowPrefix 3 1) = 0 ∧
    mutualInformation Ω (rowPrefix 3 1) (rowPrefix 3 1)ᶜ = 0 := by
  obtain ⟨Ω, hΩ, hS, _, hI⟩ :=
    exists_rowPrefix_entropy_mutualInfo_saturation 3 1 1 (by norm_num) (by norm_num)
      (by norm_num)
  exact ⟨Ω, hΩ, by simpa using hS, by simpa using hI⟩

#check rowPrefix
#check boundary_rowPrefix
#check entropy_rowPrefix_le
#check exists_rowPrefix_entropy_mutualInfo_saturation
assert_pure_kernel rowPrefix
assert_pure_kernel mem_rowPrefix
assert_pure_kernel rowPrefix_zero
assert_pure_kernel rowPrefix_full
assert_pure_kernel rowPrefixEquiv
assert_pure_kernel card_rowPrefix
assert_pure_kernel card_compl_rowPrefix
assert_pure_kernel crossingEdge_rowPrefix_coordinates
assert_pure_kernel rowPrefixCrossingEdge
assert_pure_kernel rowPrefixCrossingEdgeEquiv
assert_pure_kernel boundary_rowPrefix
assert_pure_kernel entropy_rowPrefix_le
assert_pure_kernel exists_rowPrefix_entropy_mutualInfo_saturation

#print axioms boundary_rowPrefix
#print axioms entropy_rowPrefix_le
#print axioms exists_rowPrefix_entropy_mutualInfo_saturation
end PhysProof.GridAreaLaw
