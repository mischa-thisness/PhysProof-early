import PhysProof.Targets.GridThreeBoxClusterErasure
import PhysProof.Physics.Quantum.GridLocalSupport

/-!
# Exactly which regions distinguish the actual cluster pair

For the fixed normalized cluster and its orthogonal partner, a region has
different reduced matrices exactly when it contains F=(1,2), G=(1,1), and at
least one of H=(0,1) or K=(0,0). Spectator sites do not alter this criterion.
The inclusion-minimal distinguishing regions are precisely FGH and FGK.

The positive direction earns a matrix-unit witness on either triple and lifts
distinction to supersets using actual supported operators and trace duality.
The negative direction uses the proved missing-F/G result and a genuine
seven-site cancellation when both H and K are absent. No entropy monotonicity,
measurement premise, approximate-state, recovery or general QEC claim is used.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev seven : Finset (Vertex 3) := ({(0, 1), (0, 0)} : Finset (Vertex 3))ᶜ
private def triple (t : Vertex 3) : Finset (Vertex 3) := {(1, 2), (1, 1), t}
private def restriction (t : Vertex 3) (i : Fin 4) : RegionConfiguration 2 (triple t) :=
  fun v => c i v.val

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply, PiLp.single_apply]

private theorem reducedDensity_eq_of_subset {L q : ℕ} (Ω Ξ : State L q)
    {S A : Finset (Vertex L)} (hSA : S ⊆ A)
    (hA : reducedDensity Ω A = reducedDensity Ξ A) :
    reducedDensity Ω S = reducedDensity Ξ S := by
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  obtain ⟨aA, haA⟩ := SupportedOn.mono
    (show SupportedOn (liftLocal S a) S from ⟨a, rfl⟩) hSA
  rw [← inner_liftLocal_eq_trace_reducedDensity,
    ← inner_liftLocal_eq_trace_reducedDensity]
  simp only [haA, inner_liftLocal_eq_trace_reducedDensity, hA]

private theorem seven_energy_eq {T : Operator 3 2} (hT : SupportedOn T seven) :
    inner ℂ threeBoxClusterState (asMap T threeBoxClusterState) =
      inner ℂ threeBoxClusterPartner (asMap T threeBoxClusterPartner) := by
  have hz (i j : Fin 4) (hij : c i (0, 1) ≠ c j (0, 1)) : T (c i) (c j) = 0 := by
    obtain ⟨a, rfl⟩ := hT
    apply ite_eq_right
    intro hext
    exact hij (hext (0, 1) (by decide))
  have hp : T (c 0) (c 2) = T (c 1) (c 3) ∧
      T (c 2) (c 0) = T (c 3) (c 1) := by
    obtain ⟨a, rfl⟩ := hT
    have h02 : ∀ v, v ∉ seven → c 0 v = c 2 v := by decide
    have h13 : ∀ v, v ∉ seven → c 1 v = c 3 v := by decide
    have h01 : (fun v : {v // v ∈ seven} => c 0 v.val) =
        (fun v => c 1 v.val) := by decide
    have h23 : (fun v : {v // v ∈ seven} => c 2 v.val) =
        (fun v => c 3 v.val) := by decide
    constructor <;> simp only [liftLocal, ite_eq_left h02, ite_eq_left h13,
      ite_eq_left (fun v hv => (h02 v hv).symm),
      ite_eq_left (fun v hv => (h13 v hv).symm), h01, h23]
  have hc : T (c 0) (c 2) - T (c 0) (c 3) + T (c 1) (c 2) - T (c 1) (c 3) +
      T (c 2) (c 0) + T (c 2) (c 1) - T (c 3) (c 0) - T (c 3) (c 1) = 0 := by
    rw [hz 0 3 (by decide), hz 1 2 (by decide), hz 2 1 (by decide), hz 3 0 (by decide),
      hp.1, hp.2]
    ring
  rw [cluster_superposition, threeBoxClusterPartner]
  simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
    inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy]
  norm_num only [map_div₀, map_one, map_ofNat]
  linear_combination (1 / 2 : ℂ) * hc

private theorem seven_reducedDensity_eq :
    reducedDensity threeBoxClusterState seven = reducedDensity threeBoxClusterPartner seven := by
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  rw [← inner_liftLocal_eq_trace_reducedDensity,
    ← inner_liftLocal_eq_trace_reducedDensity]
  exact seven_energy_eq ⟨a, rfl⟩

private theorem triple_distinguishes (t : Vertex 3) (ht : t = (0, 1) ∨ t = (0, 0)) :
    reducedDensity threeBoxClusterState (triple t) ≠
      reducedDensity threeBoxClusterPartner (triple t) := by
  let E := Matrix.single (restriction t 2) (restriction t 0) (1 : ℂ)
  have hi : Function.Injective (restriction t) := by
    rcases ht with rfl | rfl <;> decide
  have h20 : ∀ v, v ∉ triple t → c 2 v = c 0 v := by
    rcases ht with rfl | rfl <;> decide
  have he (i j : Fin 4) :
      liftLocal (triple t) E (c i) (c j) = if i = 2 ∧ j = 0 then 1 else 0 := by
    change (if ∀ v, v ∉ triple t → c i v = c j v
      then E (restriction t i) (restriction t j) else 0) = _
    fin_cases i <;> fin_cases j <;>
      norm_num [E, Matrix.single_apply, hi.eq_iff, h20]
    exact fun a b => h20 (a, b)
  have henergy :
      inner ℂ threeBoxClusterState (asMap (liftLocal (triple t) E) threeBoxClusterState) =
          (1 / 4 : ℂ) ∧
        inner ℂ threeBoxClusterPartner (asMap (liftLocal (triple t) E) threeBoxClusterPartner) =
          -(1 / 4 : ℂ) := by
    rw [cluster_superposition, threeBoxClusterPartner]
    constructor <;>
      simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
        inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy, he] <;>
      norm_num [map_ofNat]
  intro hred
  have heq := henergy.1
  rw [inner_liftLocal_eq_trace_reducedDensity, hred,
    ← inner_liftLocal_eq_trace_reducedDensity, henergy.2] at heq
  norm_num at heq

/-- The exact region criterion for the actual pair, including arbitrary spectator sites. -/
theorem threeBoxCluster_reducedDensity_ne_iff (A : Finset (Vertex 3)) :
    reducedDensity threeBoxClusterState A ≠ reducedDensity threeBoxClusterPartner A ↔
      (1, 2) ∈ A ∧ (1, 1) ∈ A ∧ ((0, 1) ∈ A ∨ (0, 0) ∈ A) := by
  classical
  constructor
  · intro hne
    have hF : (1, 2) ∈ A := by
      by_contra hn
      exact hne (threeBoxCluster_reducedDensity_eq_of_missing_site A (Or.inl hn))
    have hG : (1, 1) ∈ A := by
      by_contra hn
      exact hne (threeBoxCluster_reducedDensity_eq_of_missing_site A (Or.inr hn))
    refine ⟨hF, hG, ?_⟩
    by_contra hn
    have hsub : A ⊆ seven := by
      intro v hv
      have hH : (0, 1) ∉ A := fun h => hn (Or.inl h)
      have hK : (0, 0) ∉ A := fun h => hn (Or.inr h)
      simp only [Finset.mem_compl, Finset.mem_insert, Finset.mem_singleton]
      rintro (rfl | rfl) <;> contradiction
    exact hne (reducedDensity_eq_of_subset _ _ hsub seven_reducedDensity_eq)
  · rintro ⟨hF, hG, hH | hK⟩ hred
    · have hsub : triple (0, 1) ⊆ A := by
        simpa only [triple, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
          And.intro hF (And.intro hG hH)
      exact triple_distinguishes (0, 1) (Or.inl rfl)
        (reducedDensity_eq_of_subset _ _ hsub hred)
    · have hsub : triple (0, 0) ⊆ A := by
        simpa only [triple, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
          And.intro hF (And.intro hG hK)
      exact triple_distinguishes (0, 0) (Or.inr rfl)
        (reducedDensity_eq_of_subset _ _ hsub hred)

/-- Inclusion-minimal distinguishing regions are exactly the two actual triples. -/
theorem threeBoxCluster_minimal_distinguishing_iff (A : Finset (Vertex 3)) :
    (reducedDensity threeBoxClusterState A ≠ reducedDensity threeBoxClusterPartner A ∧
      ∀ B : Finset (Vertex 3), B ⊂ A →
        reducedDensity threeBoxClusterState B = reducedDensity threeBoxClusterPartner B) ↔
      A = {(1, 2), (1, 1), (0, 1)} ∨ A = {(1, 2), (1, 1), (0, 0)} := by
  classical
  constructor
  · rintro ⟨hne, hmin⟩
    obtain ⟨hF, hG, hH | hK⟩ := (threeBoxCluster_reducedDensity_ne_iff A).mp hne
    · have hsub : triple (0, 1) ⊆ A := by
        simpa only [triple, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
          And.intro hF (And.intro hG hH)
      by_cases heq : triple (0, 1) = A
      · exact Or.inl heq.symm
      · exact False.elim (triple_distinguishes (0, 1) (Or.inl rfl)
          (hmin _ (Finset.ssubset_iff_subset_ne.mpr ⟨hsub, heq⟩)))
    · have hsub : triple (0, 0) ⊆ A := by
        simpa only [triple, Finset.insert_subset_iff, Finset.singleton_subset_iff] using
          And.intro hF (And.intro hG hK)
      by_cases heq : triple (0, 0) = A
      · exact Or.inr heq.symm
      · exact False.elim (triple_distinguishes (0, 0) (Or.inr rfl)
          (hmin _ (Finset.ssubset_iff_subset_ne.mpr ⟨hsub, heq⟩)))
  · rintro (rfl | rfl)
    · refine ⟨triple_distinguishes (0, 1) (Or.inl rfl), ?_⟩
      intro B hB
      have hc := Finset.card_lt_card hB
      have ht : ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3)).card = 3 := by decide
      exact threeBoxCluster_reducedDensity_eq_partner B (by omega)
    · refine ⟨triple_distinguishes (0, 0) (Or.inr rfl), ?_⟩
      intro B hB
      have hc := Finset.card_lt_card hB
      have ht : ({(1, 2), (1, 1), (0, 0)} : Finset (Vertex 3)).card = 3 := by decide
      exact threeBoxCluster_reducedDensity_eq_partner B (by omega)

-- Both named triples are genuine size-three distinguishing regions.
example : ({(1, 2), (1, 1), (0, 1)} : Finset (Vertex 3)).card = 3 ∧
    ({(1, 2), (1, 1), (0, 0)} : Finset (Vertex 3)).card = 3 ∧
    reducedDensity threeBoxClusterState {(1, 2), (1, 1), (0, 1)} ≠
      reducedDensity threeBoxClusterPartner {(1, 2), (1, 1), (0, 1)} ∧
    reducedDensity threeBoxClusterState {(1, 2), (1, 1), (0, 0)} ≠
      reducedDensity threeBoxClusterPartner {(1, 2), (1, 1), (0, 0)} := by
  exact ⟨by decide, by decide, triple_distinguishes _ (Or.inl rfl),
    triple_distinguishes _ (Or.inr rfl)⟩

-- All five spectators and both F/G sites still agree when H and K are absent.
example : seven.card = 7 ∧ (1, 2) ∈ seven ∧ (1, 1) ∈ seven ∧
    reducedDensity threeBoxClusterState seven = reducedDensity threeBoxClusterPartner seven := by
  exact ⟨by decide, by decide, by decide, seven_reducedDensity_eq⟩

-- The full grid distinguishes, whereas the empty region agrees.
example : reducedDensity threeBoxClusterState Finset.univ ≠
      reducedDensity threeBoxClusterPartner Finset.univ ∧
    reducedDensity threeBoxClusterState ∅ = reducedDensity threeBoxClusterPartner ∅ := by
  refine ⟨(threeBoxCluster_reducedDensity_ne_iff _).mpr (by simp), ?_⟩
  exact threeBoxCluster_reducedDensity_eq_partner ∅ (by simp)

-- The minimality export is instantiated on the FGK triple, including every strict subset.
example : reducedDensity threeBoxClusterState {(1, 2), (1, 1), (0, 0)} ≠
      reducedDensity threeBoxClusterPartner {(1, 2), (1, 1), (0, 0)} ∧
    ∀ B : Finset (Vertex 3), B ⊂ {(1, 2), (1, 1), (0, 0)} →
      reducedDensity threeBoxClusterState B = reducedDensity threeBoxClusterPartner B :=
  (threeBoxCluster_minimal_distinguishing_iff _).mpr (Or.inr rfl)

#check threeBoxCluster_reducedDensity_ne_iff
#check threeBoxCluster_minimal_distinguishing_iff
assert_pure_kernel threeBoxCluster_reducedDensity_ne_iff
assert_pure_kernel threeBoxCluster_minimal_distinguishing_iff
#print axioms threeBoxCluster_reducedDensity_ne_iff
#print axioms threeBoxCluster_minimal_distinguishing_iff
end PhysProof.GridAreaLaw
