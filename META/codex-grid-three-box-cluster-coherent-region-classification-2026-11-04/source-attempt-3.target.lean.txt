import PhysProof.Targets.GridThreeBoxClusterCoherentPair
import PhysProof.Physics.Quantum.GridLocalExpectations
import PhysProof.Physics.Quantum.GridLocalSupport

/-!
# Exact region distinction for the actual coherent cluster combinations

The actual normalized coherent plus/minus vectors reduce to FG fixed at 00/11
and opposite Bell phases on HK, with all spectators zero. Their reduced
matrices differ exactly on regions containing F=(1,2), G=(1,1), or both
H=(0,1) and K=(0,0). The inclusion-minimal such regions are {F}, {G}, and HK.

Small supported observables earn distinction, and actual trace duality
transports it to supersets. Two six-site cancellation identities earn equality
in every remaining region. This is a fixed-pair reduced-matrix classification,
not entropy monotonicity, an all-measurement claim, or a recovery/QEC theorem.
The private support/trace transport follows the reviewed original-pair
RegionClassification proof; that leaf is not imported or required.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix
namespace PhysProof.GridAreaLaw
open GridQuantumState

private abbrev c := threeBoxClusterConfiguration
private abbrev b (i : Fin 4) := productGround (c i)
private abbrev r : ℂ := (Real.sqrt (1 / 2 : ℝ) : ℂ)
private abbrev HK : Finset (Vertex 3) := {(0, 1), (0, 0)}
private def six (t : Vertex 3) : Finset (Vertex 3) := {(1, 2), (1, 1), t}ᶜ
private def restriction (A : Finset (Vertex 3)) (i : Fin 4) : RegionConfiguration 2 A :=
  fun v => c i v.val

private theorem cluster_superposition :
    threeBoxClusterState = (1 / 2 : ℂ) • (b 0 + b 1 + b 2 - b 3) := by
  ext x
  change (∑ i : Fin 4, (if x = c i then (1 : ℂ) else 0) *
    (if i = 3 then -(1 / 2) else 1 / 2)) = _
  simp [Fin.sum_univ_four, b, productGround, PiLp.single_apply]
  split_ifs <;> ring

private theorem coherent_superposition :
    threeBoxClusterCoherentPlus = r • (b 0 + b 1) ∧
      threeBoxClusterCoherentMinus = r • (b 2 - b 3) := by
  rw [threeBoxClusterCoherentPlus, threeBoxClusterCoherentMinus,
    cluster_superposition, threeBoxClusterPartner]
  constructor <;> module

private theorem basis_energy (T : Operator 3 2) (i j : Fin 4) :
    inner ℂ (b i) (asMap T (b j)) = T (c i) (c j) := by
  simp [b, productGround, EuclideanSpace.inner_single_left, asMap_apply, PiLp.single_apply]

private theorem coherent_energies (T : Operator 3 2) :
    inner ℂ threeBoxClusterCoherentPlus (asMap T threeBoxClusterCoherentPlus) =
        (1 / 2 : ℂ) * (T (c 0) (c 0) + T (c 0) (c 1) + T (c 1) (c 0) + T (c 1) (c 1)) ∧
      inner ℂ threeBoxClusterCoherentMinus (asMap T threeBoxClusterCoherentMinus) =
        (1 / 2 : ℂ) * (T (c 2) (c 2) - T (c 2) (c 3) - T (c 3) (c 2) + T (c 3) (c 3)) := by
  have hr : r ^ 2 = (1 / 2 : ℂ) := by
    rw [← Complex.ofReal_pow, Real.sq_sqrt (by norm_num)]
    norm_num
  have hs : starRingEnd ℂ r = r := by simp [r]
  rw [coherent_superposition.1, coherent_superposition.2]
  constructor <;>
    simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
      inner_add_left, inner_add_right, inner_sub_left, inner_sub_right, basis_energy, hs] <;>
    ring_nf <;> simp only [hr] <;> ring

private theorem reducedDensity_eq_of_subset (Ω Ξ : State 3 2)
    {S A : Finset (Vertex 3)} (hSA : S ⊆ A)
    (hA : reducedDensity Ω A = reducedDensity Ξ A) :
    reducedDensity Ω S = reducedDensity Ξ S := by
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  obtain ⟨aA, haA⟩ := SupportedOn.mono
    (show SupportedOn (liftLocal S a) S from ⟨a, rfl⟩) hSA
  rw [← inner_liftLocal_eq_trace_reducedDensity,
    ← inner_liftLocal_eq_trace_reducedDensity]
  simp only [haA, inner_liftLocal_eq_trace_reducedDensity, hA]

private theorem singleton_distinguishes (t : Vertex 3)
    (ht : t = (1, 2) ∨ t = (1, 1)) :
    reducedDensity threeBoxClusterCoherentPlus {t} ≠
      reducedDensity threeBoxClusterCoherentMinus {t} := by
  let D : Matrix (RegionConfiguration 2 ({t} : Finset (Vertex 3)))
      (RegionConfiguration 2 ({t} : Finset (Vertex 3))) ℂ :=
    Matrix.diagonal (fun x => if x ⟨t, Finset.mem_singleton_self t⟩ = 0 then 1 else 0)
  have hx (i j : Fin 4) : (∀ v, v ∉ ({t} : Finset (Vertex 3)) → c i v = c j v) ↔ i = j := by
    rcases ht with rfl | rfl <;> fin_cases i <;> fin_cases j <;> decide
  have hb (i : Fin 4) : c i t = if i < 2 then 0 else 1 := by
    rcases ht with rfl | rfl <;> fin_cases i <;> rfl
  have he (i j : Fin 4) : liftLocal {t} D (c i) (c j) =
      if i = j ∧ i < 2 then 1 else 0 := by
    unfold liftLocal
    simp only [hx]
    fin_cases i <;> fin_cases j <;> norm_num [D, hb]
  have henergy := coherent_energies (liftLocal {t} D)
  simp only [he] at henergy
  norm_num at henergy
  intro hred
  have h := henergy.1
  rw [inner_liftLocal_eq_trace_reducedDensity, hred,
    ← inner_liftLocal_eq_trace_reducedDensity, henergy.2] at h
  norm_num at h

private theorem HK_distinguishes :
    reducedDensity threeBoxClusterCoherentPlus HK ≠
      reducedDensity threeBoxClusterCoherentMinus HK := by
  let E := Matrix.single (restriction HK 1) (restriction HK 0) (1 : ℂ) +
    Matrix.single (restriction HK 0) (restriction HK 1) 1
  have hx (i j : Fin 4) : (∀ v, v ∉ HK → c i v = c j v) ↔ (i < 2 ↔ j < 2) := by
    fin_cases i <;> fin_cases j <;> decide
  have hi (i j : Fin 4) : restriction HK i = restriction HK j ↔ i.val % 2 = j.val % 2 := by
    fin_cases i <;> fin_cases j <;> decide
  have he (i j : Fin 4) : liftLocal HK E (c i) (c j) =
      if (i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 0) ∨ (i = 2 ∧ j = 3) ∨ (i = 3 ∧ j = 2)
        then 1 else 0 := by
    change (if ∀ v, v ∉ HK → c i v = c j v
      then E (restriction HK i) (restriction HK j) else 0) = _
    simp only [hx]
    fin_cases i <;> fin_cases j <;> norm_num [E, Matrix.single_apply, hi]
  have henergy := coherent_energies (liftLocal HK E)
  simp only [he] at henergy
  norm_num at henergy
  intro hred
  have h := henergy.1
  rw [inner_liftLocal_eq_trace_reducedDensity, hred,
    ← inner_liftLocal_eq_trace_reducedDensity, henergy.2] at h
  norm_num at h

private theorem six_reducedDensity_eq (t : Vertex 3)
    (ht : t = (0, 1) ∨ t = (0, 0)) :
    reducedDensity threeBoxClusterCoherentPlus (six t) =
      reducedDensity threeBoxClusterCoherentMinus (six t) := by
  apply Matrix.ext_iff_trace_mul_left.mpr
  intro a
  let T := liftLocal (six t) a
  have hz (i j : Fin 4) (hij : c i t ≠ c j t) : T (c i) (c j) = 0 := by
    apply ite_eq_right
    intro hext
    exact hij (hext t (by simp [six]))
  have h02 : restriction (six t) 0 = restriction (six t) 2 := by
    rcases ht with rfl | rfl <;> decide
  have h13 : restriction (six t) 1 = restriction (six t) 3 := by
    rcases ht with rfl | rfl <;> decide
  have hd : T (c 0) (c 0) = T (c 2) (c 2) ∧
      T (c 1) (c 1) = T (c 3) (c 3) := by
    have hd0 (i : Fin 4) : T (c i) (c i) =
        a (restriction (six t) i) (restriction (six t) i) := by
      change (if ∀ v, v ∉ six t → c i v = c i v then
        a (restriction (six t) i) (restriction (six t) i) else 0) = _
      exact ite_eq_left (fun _ _ => rfl)
    constructor
    · rw [hd0, hd0, h02]
    · rw [hd0, hd0, h13]
  have henergy := coherent_energies T
  rw [hz 0 1 (by rcases ht with rfl | rfl <;> decide),
    hz 1 0 (by rcases ht with rfl | rfl <;> decide),
    hz 2 3 (by rcases ht with rfl | rfl <;> decide),
    hz 3 2 (by rcases ht with rfl | rfl <;> decide), hd.1, hd.2] at henergy
  rw [← inner_liftLocal_eq_trace_reducedDensity,
    ← inner_liftLocal_eq_trace_reducedDensity]
  exact henergy.1.trans (by simpa using henergy.2.symm)

/-- Exact actual reduced-matrix distinction for arbitrary inclusion of spectator sites. -/
theorem threeBoxClusterCoherent_reducedDensity_ne_iff (A : Finset (Vertex 3)) :
    reducedDensity threeBoxClusterCoherentPlus A ≠ reducedDensity threeBoxClusterCoherentMinus A ↔
      (1, 2) ∈ A ∨ (1, 1) ∈ A ∨ ((0, 1) ∈ A ∧ (0, 0) ∈ A) := by
  classical
  constructor
  · intro hne
    by_contra hn
    have hF : (1, 2) ∉ A := fun h => hn (Or.inl h)
    have hG : (1, 1) ∉ A := fun h => hn (Or.inr (Or.inl h))
    have hHK : (0, 1) ∉ A ∨ (0, 0) ∉ A := by tauto
    rcases hHK with hH | hK
    · have hsub : A ⊆ six (0, 1) := by
        intro v hv
        simp only [six, Finset.mem_compl, Finset.mem_insert, Finset.mem_singleton]
        rintro (rfl | rfl | rfl) <;> contradiction
      exact hne (reducedDensity_eq_of_subset _ _ hsub (six_reducedDensity_eq _ (Or.inl rfl)))
    · have hsub : A ⊆ six (0, 0) := by
        intro v hv
        simp only [six, Finset.mem_compl, Finset.mem_insert, Finset.mem_singleton]
        rintro (rfl | rfl | rfl) <;> contradiction
      exact hne (reducedDensity_eq_of_subset _ _ hsub (six_reducedDensity_eq _ (Or.inr rfl)))
  · rintro (hF | hG | ⟨hH, hK⟩) hred
    · exact singleton_distinguishes _ (Or.inl rfl)
        (reducedDensity_eq_of_subset _ _ (Finset.singleton_subset_iff.mpr hF) hred)
    · exact singleton_distinguishes _ (Or.inr rfl)
        (reducedDensity_eq_of_subset _ _ (Finset.singleton_subset_iff.mpr hG) hred)
    · have hsub : HK ⊆ A := by
        simpa only [Finset.insert_subset_iff, Finset.singleton_subset_iff] using And.intro hH hK
      exact HK_distinguishes (reducedDensity_eq_of_subset _ _ hsub hred)

private theorem minimal_forces {S A : Finset (Vertex 3)}
    (hmin : ∀ B : Finset (Vertex 3), B ⊂ A →
      reducedDensity threeBoxClusterCoherentPlus B = reducedDensity threeBoxClusterCoherentMinus B)
    (hSA : S ⊆ A)
    (hne : reducedDensity threeBoxClusterCoherentPlus S ≠
      reducedDensity threeBoxClusterCoherentMinus S) :
    A = S := by
  by_contra h
  exact hne (hmin S (Finset.ssubset_iff_subset_ne.mpr ⟨hSA, Ne.symm h⟩))

/-- Inclusion-minimal distinguishing regions are exactly F, G, and the pair HK. -/
theorem threeBoxClusterCoherent_minimal_distinguishing_iff (A : Finset (Vertex 3)) :
    (reducedDensity threeBoxClusterCoherentPlus A ≠ reducedDensity threeBoxClusterCoherentMinus A ∧
      ∀ B : Finset (Vertex 3), B ⊂ A →
        reducedDensity threeBoxClusterCoherentPlus B =
          reducedDensity threeBoxClusterCoherentMinus B) ↔
      A = {(1, 2)} ∨ A = {(1, 1)} ∨ A = {(0, 1), (0, 0)} := by
  classical
  constructor
  · rintro ⟨hne, hmin⟩
    rcases (threeBoxClusterCoherent_reducedDensity_ne_iff A).mp hne with hF | hG | ⟨hH, hK⟩
    · exact Or.inl (minimal_forces hmin (Finset.singleton_subset_iff.mpr hF)
        (singleton_distinguishes _ (Or.inl rfl)))
    · exact Or.inr (Or.inl (minimal_forces hmin (Finset.singleton_subset_iff.mpr hG)
        (singleton_distinguishes _ (Or.inr rfl))))
    · have hsub : HK ⊆ A := by
        simpa only [Finset.insert_subset_iff, Finset.singleton_subset_iff] using And.intro hH hK
      exact Or.inr (Or.inr (minimal_forces hmin hsub HK_distinguishes))
  · rintro (rfl | rfl | rfl)
    · refine ⟨singleton_distinguishes _ (Or.inl rfl), ?_⟩
      intro B hB
      have hc := Finset.card_lt_card hB
      have hz : B = ∅ := Finset.card_eq_zero.mp (by simpa using hc)
      subst B
      by_contra hn
      simpa using (threeBoxClusterCoherent_reducedDensity_ne_iff ∅).mp hn
    · refine ⟨singleton_distinguishes _ (Or.inr rfl), ?_⟩
      intro B hB
      have hc := Finset.card_lt_card hB
      have hz : B = ∅ := Finset.card_eq_zero.mp (by simpa using hc)
      subst B
      by_contra hn
      simpa using (threeBoxClusterCoherent_reducedDensity_ne_iff ∅).mp hn
    · refine ⟨HK_distinguishes, ?_⟩
      intro B hB
      by_contra hn
      rcases (threeBoxClusterCoherent_reducedDensity_ne_iff B).mp hn with hF | hG | ⟨hH, hK⟩
      · have := hB.1 hF
        norm_num at this
      · have := hB.1 hG
        norm_num at this
      · have hsub : HK ⊆ B := by
          simpa only [Finset.insert_subset_iff, Finset.singleton_subset_iff] using And.intro hH hK
        exact (Finset.ssubset_iff_subset_ne.mp hB).2 (Finset.Subset.antisymm hB.1 hsub)

-- Two singleton bits distinguish; either singleton half of HK alone agrees.
example : reducedDensity threeBoxClusterCoherentPlus {(1, 2)} ≠
      reducedDensity threeBoxClusterCoherentMinus {(1, 2)} ∧
    reducedDensity threeBoxClusterCoherentPlus {(1, 1)} ≠
      reducedDensity threeBoxClusterCoherentMinus {(1, 1)} ∧
    reducedDensity threeBoxClusterCoherentPlus {(0, 1)} =
      reducedDensity threeBoxClusterCoherentMinus {(0, 1)} ∧
    reducedDensity threeBoxClusterCoherentPlus {(0, 0)} =
      reducedDensity threeBoxClusterCoherentMinus {(0, 0)} := by
  refine ⟨singleton_distinguishes _ (Or.inl rfl), singleton_distinguishes _ (Or.inr rfl), ?_, ?_⟩
  all_goals
    by_contra h
    simpa using (threeBoxClusterCoherent_reducedDensity_ne_iff _).mp h

-- HK is a genuine two-site minimal distinguishing region.
example : HK.card = 2 ∧
    reducedDensity threeBoxClusterCoherentPlus HK ≠ reducedDensity threeBoxClusterCoherentMinus HK ∧
    ∀ B : Finset (Vertex 3), B ⊂ HK →
      reducedDensity threeBoxClusterCoherentPlus B =
        reducedDensity threeBoxClusterCoherentMinus B := by
  exact ⟨by decide,
    (threeBoxClusterCoherent_minimal_distinguishing_iff HK).mpr (Or.inr (Or.inr rfl))⟩

-- Each six-site region retains all spectators yet has equal actual marginals.
example : (six (0, 1)).card = 6 ∧ (six (0, 0)).card = 6 ∧
    reducedDensity threeBoxClusterCoherentPlus (six (0, 1)) =
      reducedDensity threeBoxClusterCoherentMinus (six (0, 1)) ∧
    reducedDensity threeBoxClusterCoherentPlus (six (0, 0)) =
      reducedDensity threeBoxClusterCoherentMinus (six (0, 0)) := by
  exact ⟨by decide, by decide, six_reducedDensity_eq _ (Or.inl rfl),
    six_reducedDensity_eq _ (Or.inr rfl)⟩

-- Full and empty endpoints instantiate the same exact classification.
example : reducedDensity threeBoxClusterCoherentPlus Finset.univ ≠
      reducedDensity threeBoxClusterCoherentMinus Finset.univ ∧
    reducedDensity threeBoxClusterCoherentPlus ∅ =
      reducedDensity threeBoxClusterCoherentMinus ∅ := by
  refine ⟨(threeBoxClusterCoherent_reducedDensity_ne_iff _).mpr (by simp), ?_⟩
  by_contra h
  simpa using (threeBoxClusterCoherent_reducedDensity_ne_iff ∅).mp h

#check threeBoxClusterCoherent_reducedDensity_ne_iff
#check threeBoxClusterCoherent_minimal_distinguishing_iff
assert_pure_kernel threeBoxClusterCoherent_reducedDensity_ne_iff
assert_pure_kernel threeBoxClusterCoherent_minimal_distinguishing_iff
#print axioms threeBoxClusterCoherent_reducedDensity_ne_iff
#print axioms threeBoxClusterCoherent_minimal_distinguishing_iff
end PhysProof.GridAreaLaw
