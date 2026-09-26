import PhysProof.Linter
/-
Route A probe 8 (end-to-end: a1 + a3 Layer T) — the arithmetic core of the cavity witness, and its
instantiation of `objectivity_geometrically_bounded` on the general-N
classical broadcast `casBroadcastSetup N` (uniform record, p₁ = 1/2).

Model: fragment k is the occupation (0/1) of a massless-field mode of
frequency ω k confined to a region of circumscribing radius R.
MODEL PREMISE (Dirichlet confinement): ∀ k, π/(2R) ≤ ω k.
Energy E := q · Σ ω k, q = mean occupation of each mode in the record state.
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism

open scoped BigOperators

/-- Named model premise: every fragment-carrying mode has frequency at least
the fundamental Dirichlet frequency of a slab of width 2R. -/
def DirichletConfined {N : ℕ} (R : ℝ) (ω : Fin N → ℝ) : Prop :=
  ∀ k, Real.pi / (2 * R) ≤ ω k

/-- Mean excitation energy (vacuum-subtracted) of a record state in which
each fragment mode is occupied with probability q. -/
noncomputable def recordEnergy {N : ℕ} (q : ℝ) (ω : Fin N → ℝ) : ℝ :=
  q * ∑ k, ω k

/-- **Energy lower bound from confinement**: 2πR·E ≥ π²·q·N. R cancels. -/
theorem two_pi_R_recordEnergy_ge {N : ℕ} (R : ℝ) (hR : 0 < R)
    (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) (q : ℝ) (hq : 0 ≤ q) :
    Real.pi ^ 2 * q * (N : ℝ) ≤ bekensteinBound R (recordEnergy q ω) := by
  unfold bekensteinBound recordEnergy
  have hsum : (N : ℝ) * (Real.pi / (2 * R)) ≤ ∑ k, ω k := by
    have h := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => hconf k)
    simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using h
  have h2piR : 0 ≤ 2 * Real.pi * R := by positivity
  have key : 2 * Real.pi * R * (q * ((N : ℝ) * (Real.pi / (2 * R)))) =
      Real.pi ^ 2 * q * (N : ℝ) := by
    field_simp
  calc Real.pi ^ 2 * q * (N : ℝ)
      = 2 * Real.pi * R * (q * ((N : ℝ) * (Real.pi / (2 * R)))) := key.symm
    _ ≤ 2 * Real.pi * R * (q * ∑ k, ω k) := by
        apply mul_le_mul_of_nonneg_left _ h2piR
        exact mul_le_mul_of_nonneg_left hsum hq

/-- **hBek, derived** (general occupation): if the per-fragment capacity
ceiling satisfies L ≤ π²·q, the confinement premise forces N·L ≤ 2πRE,
for EVERY R > 0. -/
theorem hBek_of_confined {N : ℕ} (R : ℝ) (hR : 0 < R)
    (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) (q L : ℝ) (hq : 0 ≤ q)
    (hLq : L ≤ Real.pi ^ 2 * q) :
    (N : ℝ) * L ≤ bekensteinBound R (recordEnergy q ω) := by
  have h := two_pi_R_recordEnergy_ge R hR ω hconf q hq
  have hN : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  nlinarith

/-- The margin at the uniform record: ln 2 < π²/2 (ratio ≈ 7.1). -/
theorem log_two_lt_pi_sq_half : Real.log 2 < Real.pi ^ 2 * (1 / 2) := by
  have h1 : Real.log 2 < 1 := by
    have := Real.log_two_lt_d9; linarith
  have h3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  nlinarith

/-- **hBek at the uniform record** (q = 1/2, L = ln 2): holds for every R > 0
and every confined spectrum. -/
theorem hBek_uniform_record {N : ℕ} (R : ℝ) (hR : 0 < R)
    (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound R (recordEnergy (1 / 2) ω) :=
  hBek_of_confined R hR ω hconf (1 / 2) (Real.log 2) (by norm_num)
    log_two_lt_pi_sq_half.le

/-- **The cavity witness, general N**: `objectivity_geometrically_bounded`
fires on the classical broadcast `casBroadcastSetup N` with E the record's
mean mode energy — hsys, hAL, hcap, hne, hBek ALL discharged; the only
remaining hypothesis is the named confinement premise. -/
theorem casBroadcast_objectivity_in_cavity (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    (R : ℝ) (hR : 0 < R) (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) :
    redundancy (casBroadcastSetup N) δ *
        ((1 - δ) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound R (recordEnergy (1 / 2) ω) := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetup N) δ hδ1 hS
    (vonNeumannEntropy mixedQubit) hS (casBroadcast_arakiLieb N) ?hcap ?hne R
    (recordEnergy (1 / 2) ω) ?hBek
  case hcap =>
    intro F
    change (if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit) ≤
      (F.card : ℝ) * vonNeumannEntropy mixedQubit
    by_cases hFe : F = ∅
    · subst hFe; rw [if_pos rfl]; exact mul_nonneg (Nat.cast_nonneg _) hS.le
    · have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [if_neg hFe]; nlinarith
  case hne =>
    refine ⟨{(⟨0, hN⟩ : Fin N)}, ?_⟩
    rw [casBroadcast_plateau N _ (Finset.singleton_ne_empty _)]
    change vonNeumannEntropy mixedQubit ≥ (1 - δ) * vonNeumannEntropy mixedQubit
    nlinarith
  case hBek =>
    rw [vonNeumannEntropy_mixedQubit]
    exact hBek_uniform_record R hR ω hconf

/-- Closed form with the redundancy EVALUATED (R_δ = N): N·(1-δ)·ln 2 ≤ 4πR·E. -/
theorem casBroadcast_cavity_closed (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    (R : ℝ) (hR : 0 < R) (ω : Fin N → ℝ) (hconf : DirichletConfined R ω) :
    (N : ℝ) * ((1 - δ) * Real.log 2) ≤
      2 * bekensteinBound R (recordEnergy (1 / 2) ω) := by
  have h := casBroadcast_objectivity_in_cavity N hN δ hδ0 hδ1 R hR ω hconf
  rw [casBroadcast_redundancy N hN δ hδ0 hδ1] at h
  have hS : (casBroadcastSetup N).system_entropy = Real.log 2 :=
    vonNeumannEntropy_mixedQubit
  rw [hS] at h
  exact h

-- Concrete exercise: N = 3 fragments in the fundamental of a segment of
-- length 2R (equality in the premise — the tightest confined spectrum).
example (R : ℝ) (hR : 0 < R) :
    redundancy (casBroadcastSetup 3) (1 / 2) *
        ((1 - 1 / 2) * (casBroadcastSetup 3).system_entropy) ≤
      2 * bekensteinBound R (recordEnergy (1 / 2) (fun _ : Fin 3 => Real.pi / (2 * R))) :=
  casBroadcast_objectivity_in_cavity 3 (by norm_num) (1 / 2) (by norm_num) (by norm_num)
    R hR _ (fun _ => le_rfl)

/-- Frequency of the n-th (0-indexed) Dirichlet mode of a massless field
(c = 1) on a segment of length ℓ. -/
noncomputable def dirichletModeFreq (ℓ : ℝ) (n : ℕ) : ℝ := ((n : ℝ) + 1) * Real.pi / ℓ

/-- The n-th Dirichlet mode profile. -/
noncomputable def dirichletMode (ℓ : ℝ) (n : ℕ) (x : ℝ) : ℝ :=
  Real.sin (dirichletModeFreq ℓ n * x)

theorem dirichletMode_zero (ℓ : ℝ) (n : ℕ) : dirichletMode ℓ n 0 = 0 := by
  simp [dirichletMode]

theorem dirichletMode_end (ℓ : ℝ) (hℓ : 0 < ℓ) (n : ℕ) : dirichletMode ℓ n ℓ = 0 := by
  unfold dirichletMode dirichletModeFreq
  have : ((n : ℝ) + 1) * Real.pi / ℓ * ℓ = ((n + 1 : ℕ) : ℤ) * Real.pi := by
    field_simp; push_cast; ring
  rw [this]
  exact Real.sin_int_mul_pi _

/-- First derivative of the mode. -/
theorem dirichletMode_hasDerivAt (ℓ : ℝ) (n : ℕ) (x : ℝ) :
    HasDerivAt (dirichletMode ℓ n)
      (dirichletModeFreq ℓ n * Real.cos (dirichletModeFreq ℓ n * x)) x := by
  unfold dirichletMode
  have h := ((hasDerivAt_id x).const_mul (dirichletModeFreq ℓ n)).sin
  simpa [mul_comm] using h

/-- **Eigenmode equation**: u'' = -ω² u. -/
theorem dirichletMode_eigen (ℓ : ℝ) (n : ℕ) (x : ℝ) :
    HasDerivAt (fun y => dirichletModeFreq ℓ n * Real.cos (dirichletModeFreq ℓ n * y))
      (-(dirichletModeFreq ℓ n) ^ 2 * dirichletMode ℓ n x) x := by
  unfold dirichletMode
  have h := (((hasDerivAt_id x).const_mul (dirichletModeFreq ℓ n)).cos).const_mul
    (dirichletModeFreq ℓ n)
  convert h using 1
  simp; ring

/-- Every Dirichlet frequency is at least the fundamental π/ℓ. -/
theorem dirichletModeFreq_ge_fundamental (ℓ : ℝ) (hℓ : 0 < ℓ) (n : ℕ) :
    Real.pi / ℓ ≤ dirichletModeFreq ℓ n := by
  unfold dirichletModeFreq
  rw [div_le_div_iff_of_pos_right hℓ]
  have : (1 : ℝ) ≤ (n : ℝ) + 1 := by linarith [(Nat.cast_nonneg n : (0:ℝ) ≤ n)]
  nlinarith [Real.pi_pos]

/-- A cavity embedding: the region of circumscribing radius R contains a
segment of length ℓ ≤ 2R on which a massless field obeys Dirichlet
conditions; fragment k is the occupation of mode `mode k`. -/
structure CavityEmbedding (N : ℕ) where
  R : ℝ
  hR : 0 < R
  ℓ : ℝ
  hℓ : 0 < ℓ
  hℓR : ℓ ≤ 2 * R
  mode : Fin N → ℕ

noncomputable def CavityEmbedding.ω {N : ℕ} (M : CavityEmbedding N) (k : Fin N) : ℝ :=
  dirichletModeFreq M.ℓ (M.mode k)

/-- **The confinement premise, now a theorem** for every cavity embedding. -/
theorem CavityEmbedding.confined {N : ℕ} (M : CavityEmbedding N) :
    DirichletConfined M.R M.ω := by
  intro k
  have h1 := dirichletModeFreq_ge_fundamental M.ℓ M.hℓ (M.mode k)
  have h2 : Real.pi / (2 * M.R) ≤ Real.pi / M.ℓ :=
    div_le_div_of_nonneg_left Real.pi_pos.le M.hℓ M.hℓR
  exact h2.trans h1


/-- **HEADLINE (premise-free cavity witness)**: for EVERY cavity embedding of
the N fragments (Dirichlet modes of a segment of length ℓ ≤ 2R), the objectivity
bound holds with E the record's computed mean mode energy. No hypothesis beyond
the embedding data: the confinement premise is `CavityEmbedding.confined`. -/
theorem objectivity_in_cavity {N : ℕ} (M : CavityEmbedding N) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    redundancy (casBroadcastSetup N) δ *
        ((1 - δ) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound M.R (recordEnergy (1 / 2) M.ω) :=
  casBroadcast_objectivity_in_cavity N hN δ hδ0 hδ1 M.R M.hR M.ω M.confined

/-- Concrete: three fragments in modes 0,1,2 of a segment of length 2 in a
region of radius 1. -/
noncomputable def threeModeCavity : CavityEmbedding 3 where
  R := 1
  hR := one_pos
  ℓ := 2
  hℓ := two_pos
  hℓR := by norm_num
  mode := fun k => k.val

example : redundancy (casBroadcastSetup 3) (1 / 2) *
        ((1 - 1 / 2) * (casBroadcastSetup 3).system_entropy) ≤
      2 * bekensteinBound 1 (recordEnergy (1 / 2) threeModeCavity.ω) :=
  objectivity_in_cavity threeModeCavity (by norm_num) (1 / 2) (by norm_num) (by norm_num)

#print axioms objectivity_in_cavity

#print axioms casBroadcast_objectivity_in_cavity
#print axioms casBroadcast_cavity_closed
#print axioms hBek_uniform_record

end QuantumDarwinism
end PhysProof

#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs
