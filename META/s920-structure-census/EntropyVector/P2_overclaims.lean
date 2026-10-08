import PhysProof.Targets.HolographicEntropyCone
set_option autoImplicit false

/-! P2: the carrier is the ambient orthant, so (a) the docstring's "exactly" fails, (b)
`IsHolographic` admits vectors outside the holographic (indeed quantum) cone, and (c) the type
of `mmi_independent_of_sa_ssa` is witnessed by a non-quantum vector. -/

open PhysProof.Targets.HolographicEntropyCone

/-! (a) An `EntropyVector` violating subadditivity. The file's own `Subadditivity` docstring:
"Holds for every quantum state." So this inhabitant is the entropy vector of no quantum state,
refuting the reading "quantum entropy vectors are exactly the EntropyVectors". -/

def sqN (X : Finset (Fin 2)) : ℕ := X.card ^ 2

def sqEV : EntropyVector (Fin 2) where
  S := fun X => (sqN X : ℝ)
  nonneg := fun _ => by positivity
  empty := by simp [sqN]

theorem sqEV_not_subadditive : ¬ Subadditivity sqEV := by
  intro h
  have h1 := h {0} {1} (by decide)
  have e0 : sqN ({0} : Finset (Fin 2)) = 1 := by decide
  have e1 : sqN ({1} : Finset (Fin 2)) = 1 := by decide
  have e01 : sqN (({0} : Finset (Fin 2)) ∪ {1}) = 4 := by decide
  change (sqN _ : ℝ) ≤ (sqN _ : ℝ) + (sqN _ : ℝ) at h1
  rw [e0, e1, e01] at h1
  norm_num at h1

/-! (b) `IsHolographic` (= Submodular ∧ MonogamyMI) is satisfied by a two-party vector that
violates Araki-Lieb. Araki-Lieb holds for EVERY quantum state (Araki-Lieb 1970), and in the
Bao et al. 2015 cone it is the purifier instance of SA; so this vector lies outside the
holographic entropy cone, refuting the `IsHolographic` docstring "For at most four regions this
is exactly the holographic entropy cone". Physically: S(B)=0 forces B pure and decoupled, hence
S(AB)=S(A)=1, but the vector has S(AB)=0. -/

def alN (X : Finset (Fin 2)) : ℕ := if X = {0} then 1 else 0

def alEV : EntropyVector (Fin 2) where
  S := fun X => (alN X : ℝ)
  nonneg := fun _ => by positivity
  empty := by simp [alN]

theorem alEV_isHolographic : IsHolographic alEV := by
  refine ⟨?_, ?_⟩
  · intro X Y
    have hN : ∀ X Y : Finset (Fin 2), alN (X ∪ Y) + alN (X ∩ Y) ≤ alN X + alN Y := by
      decide
    change (alN _ : ℝ) + (alN _ : ℝ) ≤ (alN _ : ℝ) + (alN _ : ℝ)
    exact_mod_cast hN X Y
  · intro A B C hAB hBC hAC
    have hN : ∀ A B C : Finset (Fin 2), Disjoint A B → Disjoint B C → Disjoint A C →
        alN A + alN B + alN C + alN (A ∪ B ∪ C) ≤ alN (A ∪ B) + alN (A ∪ C) + alN (B ∪ C) := by
      decide
    change (alN _ : ℝ) + (alN _ : ℝ) + (alN _ : ℝ) + (alN _ : ℝ)
      ≤ (alN _ : ℝ) + (alN _ : ℝ) + (alN _ : ℝ)
    exact_mod_cast hN A B C hAB hBC hAC

theorem alEV_not_arakiLieb : ¬ ArakiLieb alEV := by
  intro h
  have h1 := h {0} {1} (by decide)
  have e0 : alN ({0} : Finset (Fin 2)) = 1 := by decide
  have e1 : alN ({1} : Finset (Fin 2)) = 0 := by decide
  have e01 : alN (({0} : Finset (Fin 2)) ∪ {1}) = 0 := by decide
  change |(alN _ : ℝ) - (alN _ : ℝ)| ≤ (alN _ : ℝ) at h1
  rw [e0, e1, e01] at h1
  norm_num at h1

theorem isHolographic_not_imp_arakiLieb :
    ∃ E : EntropyVector (Fin 2), IsHolographic E ∧ ¬ ArakiLieb E :=
  ⟨alEV, alEV_isHolographic, alEV_not_arakiLieb⟩

/-! (c) The exact type of `mmi_independent_of_sa_ssa` (∃ E : EntropyVector (Fin 4), SA ∧ SSA ∧
¬MMI) is also witnessed by a NON-quantum vector (it violates Araki-Lieb, and is even
submodular). So the theorem's type does not carry "a quantum state violates MMI"; that content
lives only in the choice of witness `ghzModel`, whose quantum realizability is a docstring
claim the kernel does not see. (The physics claim itself is correct: GHZ-4 has I3 = +1.) -/

def junkN (X : Finset (Fin 4)) : ℕ := if X = ∅ ∨ (0 : Fin 4) ∈ X then 0 else 1

def junkEV : EntropyVector (Fin 4) where
  S := fun X => (junkN X : ℝ)
  nonneg := fun _ => by positivity
  empty := by simp [junkN]

theorem junkEV_sa : Subadditivity junkEV := by
  intro A B hAB
  have hN : ∀ A B : Finset (Fin 4), Disjoint A B → junkN (A ∪ B) ≤ junkN A + junkN B := by
    decide
  change (junkN _ : ℝ) ≤ (junkN _ : ℝ) + (junkN _ : ℝ)
  exact_mod_cast hN A B hAB

theorem junkEV_ssa : StrongSubadditivity junkEV := by
  intro A B C hAB hBC hAC
  have hN : ∀ A B C : Finset (Fin 4), Disjoint A B → Disjoint B C → Disjoint A C →
      junkN (A ∪ B ∪ C) + junkN B ≤ junkN (A ∪ B) + junkN (B ∪ C) := by
    decide
  change (junkN _ : ℝ) + (junkN _ : ℝ) ≤ (junkN _ : ℝ) + (junkN _ : ℝ)
  exact_mod_cast hN A B C hAB hBC hAC

theorem junkEV_submodular : Submodular junkEV.S := by
  intro X Y
  have hN : ∀ X Y : Finset (Fin 4), junkN (X ∪ Y) + junkN (X ∩ Y) ≤ junkN X + junkN Y := by
    decide
  change (junkN _ : ℝ) + (junkN _ : ℝ) ≤ (junkN _ : ℝ) + (junkN _ : ℝ)
  exact_mod_cast hN X Y

theorem junkEV_not_mmi : ¬ MonogamyMI junkEV := by
  intro h
  have h1 := h {0} {1} {2} (by decide) (by decide) (by decide)
  have e0 : junkN ({0} : Finset (Fin 4)) = 0 := by decide
  have e1 : junkN ({1} : Finset (Fin 4)) = 1 := by decide
  have e2 : junkN ({2} : Finset (Fin 4)) = 1 := by decide
  have e012 : junkN (({0} : Finset (Fin 4)) ∪ {1} ∪ {2}) = 0 := by decide
  have e01 : junkN (({0} : Finset (Fin 4)) ∪ {1}) = 0 := by decide
  have e02 : junkN (({0} : Finset (Fin 4)) ∪ {2}) = 0 := by decide
  have e12 : junkN (({1} : Finset (Fin 4)) ∪ {2}) = 1 := by decide
  change (junkN _ : ℝ) + (junkN _ : ℝ) + (junkN _ : ℝ) + (junkN _ : ℝ)
    ≤ (junkN _ : ℝ) + (junkN _ : ℝ) + (junkN _ : ℝ) at h1
  rw [e0, e1, e2, e012, e01, e02, e12] at h1
  norm_num at h1

theorem junkEV_not_arakiLieb : ¬ ArakiLieb junkEV := by
  intro h
  have h1 := h {0} {1} (by decide)
  have e0 : junkN ({0} : Finset (Fin 4)) = 0 := by decide
  have e1 : junkN ({1} : Finset (Fin 4)) = 1 := by decide
  have e01 : junkN (({0} : Finset (Fin 4)) ∪ {1}) = 0 := by decide
  change |(junkN _ : ℝ) - (junkN _ : ℝ)| ≤ (junkN _ : ℝ) at h1
  rw [e0, e1, e01] at h1
  norm_num at h1

/-- The live theorem's statement, re-proved with a witness no quantum state realizes. -/
theorem mmi_independent_witnessed_by_nonquantum :
    ∃ E : EntropyVector (Fin 4),
      (Subadditivity E ∧ StrongSubadditivity E ∧ ¬ MonogamyMI E) ∧ ¬ ArakiLieb E :=
  ⟨junkEV, ⟨junkEV_sa, junkEV_ssa, junkEV_not_mmi⟩, junkEV_not_arakiLieb⟩

/-- Type-match: the first conjunct is literally the live theorem's type. -/
example : ∃ E : EntropyVector (Fin 4),
    Subadditivity E ∧ StrongSubadditivity E ∧ ¬ MonogamyMI E :=
  ⟨junkEV, junkEV_sa, junkEV_ssa, junkEV_not_mmi⟩

/-- Control: the genuine GHZ-4 witness DOES satisfy Araki-Lieb (as a quantum vector must). -/
theorem ghzModel_arakiLieb : ArakiLieb ghzModel := by
  intro A B hAB
  have hN : ∀ A B : Finset (Fin 4), Disjoint A B →
      ((ghzS A : ℤ) - ghzS B ≤ ghzS (A ∪ B) ∧ (ghzS B : ℤ) - ghzS A ≤ ghzS (A ∪ B)) := by
    decide
  obtain ⟨h1, h2⟩ := hN A B hAB
  change |(ghzS A : ℝ) - (ghzS B : ℝ)| ≤ (ghzS (A ∪ B) : ℝ)
  rw [abs_le]
  constructor
  · have : ((ghzS B : ℤ) : ℝ) - ((ghzS A : ℤ) : ℝ) ≤ ((ghzS (A ∪ B) : ℤ) : ℝ) := by
      exact_mod_cast h2
    push_cast at this
    linarith
  · have : ((ghzS A : ℤ) : ℝ) - ((ghzS B : ℤ) : ℝ) ≤ ((ghzS (A ∪ B) : ℤ) : ℝ) := by
      exact_mod_cast h1
    push_cast at this
    linarith

#print axioms sqEV_not_subadditive
#print axioms alEV_isHolographic
#print axioms alEV_not_arakiLieb
#print axioms isHolographic_not_imp_arakiLieb
#print axioms junkEV_sa
#print axioms junkEV_ssa
#print axioms junkEV_submodular
#print axioms junkEV_not_mmi
#print axioms junkEV_not_arakiLieb
#print axioms mmi_independent_witnessed_by_nonquantum
#print axioms ghzModel_arakiLieb
