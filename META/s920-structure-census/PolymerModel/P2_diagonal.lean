import PhysProof.Physics.QFT.Constructive.ClusterExpansion
set_option autoImplicit false

/-! P2 — the diagonal of `incompatible` is forced to `False` (`incomp_irrefl`), contrary to the
    reflexive incompatibility of Kotecký–Preiss 1986 and to the module's own lattice instantiation
    ("incompatible iff they share a link or plaquette"). Consequences for the KP condition stated
    on top of it (open neighbourhood, self-term lost). -/

namespace S920PolymerModelP2
open PhysProof.ClusterExpansion

/-! ### (a) The module's intended lattice relation cannot inhabit the `incompatible` field. -/

/-- Polymers = nonempty finite sets of plaquettes (labelled by ℕ), size = number of plaquettes. -/
abbrev Plaq := {X : Finset ℕ // X.Nonempty}

instance plaqPolymerType : PolymerType Plaq where
  size := fun X => X.1.card
  size_pos := fun X => Finset.card_pos.mpr X.2

/-- "share a plaquette" — the incompatibility the module docstring names for lattice gauge theory. -/
def sharePlaquette (X Y : Plaq) : Prop := (X.1 ∩ Y.1).Nonempty

theorem sharePlaquette_refl (X : Plaq) : sharePlaquette X X := by
  simpa [sharePlaquette] using X.2

theorem lattice_relation_not_a_polymerModel :
    ¬ ∃ M : PolymerModel Plaq, ∀ X Y, M.incompatible X Y ↔ sharePlaquette X Y := by
  rintro ⟨M, hM⟩
  let X : Plaq := ⟨{0}, Finset.singleton_nonempty 0⟩
  exact M.incomp_irrefl X ((hM X X).2 (sharePlaquette_refl X))

/-! ### (b) KP condition built on it: an isolated polymer is unconstrained. -/

instance fin1PolymerType : PolymerType (Fin 1) where
  size := fun _ => 1
  size_pos := fun _ => Nat.one_pos

/-- One polymer; `incomp_irrefl` + `Fin 1` FORCE the relation to be empty. -/
theorem fin1_relation_forced_empty (M : PolymerModel (Fin 1)) (p q : Fin 1) :
    ¬ M.incompatible p q := by
  have : p = q := Subsingleton.elim p q
  subst this
  exact M.incomp_irrefl p

def singleModel (c : ℝ) : PolymerModel (Fin 1) where
  incompatible := fun _ _ => False
  incomp_symm := fun _ _ h => h
  incomp_irrefl := fun _ h => h
  activity := fun _ => c

/-- The library's `KoteckyPreissCondition` holds for EVERY activity value c (size function ≡ 0). -/
def kp_any (c : ℝ) : KoteckyPreissCondition (singleModel c) where
  sizeFunction := fun _ => 0
  sizeFunction_nonneg := fun _ => le_refl 0
  kp_bound := by
    intro p S hS
    have hSe : S = ∅ := by
      rcases Finset.eq_empty_or_nonempty S with h | ⟨q, hq⟩
      · exact h
      · exact absurd (hS q hq) id
    simp [hSe]

theorem kp_holds_for_every_activity (c : ℝ) :
    Nonempty (KoteckyPreissCondition (singleModel c)) := ⟨kp_any c⟩

/-- Indeed for ANY PolymerModel on Fin 1, the library KP condition holds (relation forced empty). -/
def kp_any_model (M : PolymerModel (Fin 1)) : KoteckyPreissCondition M where
  sizeFunction := fun _ => 0
  sizeFunction_nonneg := fun _ => le_refl 0
  kp_bound := by
    intro p S hS
    have hSe : S = ∅ := by
      rcases Finset.eq_empty_or_nonempty S with h | ⟨q, hq⟩
      · exact h
      · exact absurd (hS q hq) (fin1_relation_forced_empty M p q)
    simp [hSe]

/-- Polymer partition function Z = ∑_{compatible families S} ∏_{γ∈S} z(γ) (KP 1986 eq. (1)),
    for a finite polymer type. Families are sets of pairwise compatible polymers. -/
noncomputable def partitionFn {γ : Type} [Fintype γ] [PolymerType γ] (M : PolymerModel γ) : ℝ :=
  by classical exact
    ∑ S ∈ (Finset.univ : Finset γ).powerset.filter
        (fun S => ∀ p ∈ S, ∀ q ∈ S, ¬ M.incompatible p q),
      ∏ p ∈ S, M.activity p

theorem partitionFn_single (c : ℝ) : partitionFn (singleModel c) = 1 + c := by
  classical
  unfold partitionFn
  have hfil : ((Finset.univ : Finset (Fin 1)).powerset.filter
      (fun S => ∀ p ∈ S, ∀ q ∈ S, ¬ (singleModel c).incompatible p q))
      = (Finset.univ : Finset (Fin 1)).powerset := by
    apply Finset.filter_true_of_mem
    intro S _ p _ q _ h
    exact h
  rw [Finset.filter_congr_decidable, hfil, ← Finset.prod_one_add]
  simp [singleModel]

/-- **Headline.** A PolymerModel satisfying the library's KoteckyPreissCondition whose partition
    function VANISHES, so log Z does not exist: the condition advertised as "the cluster expansion
    converges absolutely" does not even give Z ≠ 0. (Real activity c = -1; c ≤ -1 gives Z ≤ 0.) -/
theorem kp_holds_but_Z_zero :
    ∃ M : PolymerModel (Fin 1), Nonempty (KoteckyPreissCondition M) ∧ partitionFn M = 0 :=
  ⟨singleModel (-1), ⟨kp_any (-1)⟩, by rw [partitionFn_single]; norm_num⟩

theorem kp_holds_but_Z_negative :
    ∃ M : PolymerModel (Fin 1), Nonempty (KoteckyPreissCondition M) ∧ partitionFn M < 0 :=
  ⟨singleModel (-2), ⟨kp_any (-2)⟩, by rw [partitionFn_single]; norm_num⟩

/-! ### (c) Literature KP (closed neighbourhood, i.e. reflexive incompatibility). -/

/-- KP condition with the self-term restored: sum over S ⊆ {p} ∪ Γ(p). -/
structure KPClosed {γ : Type} [PolymerType γ] (M : PolymerModel γ) where
  a : γ → ℝ
  a_nonneg : ∀ p, 0 ≤ a p
  bound : ∀ (p : γ) (S : Finset γ), (∀ q ∈ S, q = p ∨ M.incompatible p q) →
    ∑ q ∈ S, |M.activity q| * Real.exp (a q) ≤ a p

/-- The closed form constrains every activity: |z(p)| ≤ e⁻¹ (since a·e^{-a} ≤ e⁻¹). -/
theorem kpClosed_activity_le {γ : Type} [PolymerType γ] (M : PolymerModel γ) (K : KPClosed M)
    (p : γ) : |M.activity p| ≤ Real.exp (-1) := by
  have h := K.bound p {p} (by intro q hq; left; simpa using hq)
  simp only [Finset.sum_singleton] at h
  -- a ≤ exp(a - 1)
  have h1 : K.a p ≤ Real.exp (K.a p - 1) := by
    have := Real.add_one_le_exp (K.a p - 1); linarith
  have hpos : 0 < Real.exp (K.a p) := Real.exp_pos _
  have h2 : |M.activity p| * Real.exp (K.a p) ≤ Real.exp (-1) * Real.exp (K.a p) := by
    calc |M.activity p| * Real.exp (K.a p) ≤ K.a p := h
      _ ≤ Real.exp (K.a p - 1) := h1
      _ = Real.exp (-1) * Real.exp (K.a p) := by rw [← Real.exp_add]; ring_nf
  exact le_of_mul_le_mul_right h2 hpos

/-- The closed form rejects the Z = 0 model. -/
theorem kpClosed_rejects_Z_zero : IsEmpty (KPClosed (singleModel (-1))) := by
  constructor
  intro K
  have := kpClosed_activity_le _ K 0
  simp [singleModel] at this
  have he : Real.exp (-1) < 1 := by
    rw [Real.exp_lt_one]; norm_num
  linarith

/-- The library's own KP witness `trivialKoteckyPreissCondition` is NOT a KP witness under the
    literature condition: no size function at all satisfies closed-neighbourhood KP for
    `trivialPolymerModel` (activity e⁻¹ on a two-polymer hard core). -/
theorem trivialPolymerModel_not_closedKP : IsEmpty (KPClosed trivialPolymerModel) := by
  constructor
  intro K
  have h := K.bound 0 Finset.univ (by
    intro q _
    by_cases hq : q = 0
    · left; exact hq
    · right; exact fun h => hq h.symm)
  rw [Fin.sum_univ_two] at h
  simp only [trivialPolymerModel] at h
  rw [abs_of_pos (Real.exp_pos _)] at h
  have h1 : K.a 0 ≤ Real.exp (-1) * Real.exp (K.a 0) := by
    have := Real.add_one_le_exp (K.a 0 - 1)
    rw [← Real.exp_add]; ring_nf; ring_nf at this; linarith
  have h2 : 0 < Real.exp (-1) * Real.exp (K.a 1) := mul_pos (Real.exp_pos _) (Real.exp_pos _)
  linarith

/-- The repaired condition is non-vacuous: the hard-core Fin 2 model with activity e⁻² satisfies
    closed KP with a ≡ 1 (needs 2e⁻¹ ≤ 1, i.e. e ≥ 2). -/
noncomputable def hardCore2' : PolymerModel (Fin 2) where
  incompatible := fun p q => p ≠ q
  incomp_symm := fun _ _ h => h.symm
  incomp_irrefl := fun _ h => h rfl
  activity := fun _ => Real.exp (-2)

def hardCore2'_closedKP : KPClosed hardCore2' where
  a := fun _ => 1
  a_nonneg := fun _ => zero_le_one
  bound := by
    intro p S _
    have hterm : ∀ q : Fin 2, |hardCore2'.activity q| * Real.exp 1 = Real.exp (-1) := by
      intro q
      change |Real.exp (-2)| * Real.exp 1 = Real.exp (-1)
      rw [abs_of_pos (Real.exp_pos _), ← Real.exp_add]; norm_num
    have hcard : S.card ≤ 2 := by
      calc S.card ≤ (Finset.univ : Finset (Fin 2)).card := Finset.card_le_univ S
        _ = 2 := by simp
    have he : 2 * Real.exp (-1) ≤ 1 := by
      rw [Real.exp_neg]
      have := Real.exp_one_gt_d9
      rw [mul_inv_le_iff₀ (Real.exp_pos 1)]; linarith
    calc ∑ q ∈ S, |hardCore2'.activity q| * Real.exp ((fun _ => (1 : ℝ)) q)
        = ∑ _q ∈ S, Real.exp (-1) := Finset.sum_congr rfl (fun q _ => hterm q)
      _ = S.card * Real.exp (-1) := by simp
      _ ≤ 2 * Real.exp (-1) := by
          apply mul_le_mul_of_nonneg_right (by exact_mod_cast hcard) (Real.exp_pos _).le
      _ ≤ 1 := he

end S920PolymerModelP2

open S920PolymerModelP2 in
#print axioms lattice_relation_not_a_polymerModel
open S920PolymerModelP2 in
#print axioms fin1_relation_forced_empty
open S920PolymerModelP2 in
#print axioms kp_holds_for_every_activity
open S920PolymerModelP2 in
#print axioms kp_any_model
open S920PolymerModelP2 in
#print axioms partitionFn_single
open S920PolymerModelP2 in
#print axioms kp_holds_but_Z_zero
open S920PolymerModelP2 in
#print axioms kp_holds_but_Z_negative
open S920PolymerModelP2 in
#print axioms kpClosed_activity_le
open S920PolymerModelP2 in
#print axioms kpClosed_rejects_Z_zero
open S920PolymerModelP2 in
#print axioms trivialPolymerModel_not_closedKP
open S920PolymerModelP2 in
#print axioms hardCore2'_closedKP
