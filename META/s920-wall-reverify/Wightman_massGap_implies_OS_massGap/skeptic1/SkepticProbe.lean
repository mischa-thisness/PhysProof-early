import PhysProof.Physics.QFT.Axioms.Reconstruction
set_option autoImplicit false

/-!
# s920 SKEPTIC 1 — independent checks on the `Wightman_massGap_implies_OS_massGap` verdict

* C0: the live constant is the `sorry`'d one (its `#print axioms` must show `sorryAx`).
* C1: a hand-written copy of the statement, universes explicit, is `rfl`-equal to the live type,
      and is provable by the reverted vacuous witness.
* C2: SIDEWAYS axis: the S_n ≡ 0 collapse re-derived from invariance under a SPATIAL translation
      (e₁), not the time translation used in WallProbe — then the singleton result from it.
* C3: consistency control: S₀ is NOT collapsed (the argument does not prove too much).
* C4: mutation controls on the abstract lemma: drop invariance (evaluation at 0) or drop linearity
      (indicator of `f ≠ 0`) while the geometric hypotheses still hold, and the conclusion fails.
* C5: the tripwire-direction claim: any predicate failing on `trivialOSTheory` fails everywhere.
-/

open PhysProof

universe u v

namespace S920Skeptic1

/-! ## C0 -/
#check @PhysProof.Wightman_massGap_implies_OS_massGap
#print axioms PhysProof.Wightman_massGap_implies_OS_massGap

/-! ## C1 -/
def WallStmt : Prop :=
  ∀ {FI : Type u} [Fintype FI] [DecidableEq FI]
    {H : Type v} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (_qft : WightmanTheory FI H) (Δ : ℝ) (_hΔ : 0 < Δ) (_hqft : _qft.hasMassGap Δ),
    ∃ os : OSTheory, os.hasMassGap Δ

theorem wallStmt_eq_live :
    WallStmt.{u, v} = type_of% @PhysProof.Wightman_massGap_implies_OS_massGap.{u, v} := rfl

theorem wallStmt_holds : WallStmt.{u, v} := by
  unfold WallStmt
  intro FI _ _ H _ _ _ _qft Δ hΔ _hqft
  exact ⟨trivialOSTheory, trivialOSTheory_hasMassGap hΔ⟩

/-! ## C2: spatial-axis collapse -/

noncomputable def antiDeriv (G : ℤ → ℝ) (m : ℤ) : ℝ :=
  (∑ j ∈ Finset.range m.toNat, G ((j : ℤ) + 1)) -
    ∑ j ∈ Finset.range (-m).toNat, G (-(j : ℤ))

theorem antiDeriv_step (G : ℤ → ℝ) (m : ℤ) :
    antiDeriv G m - antiDeriv G (m - 1) = G m := by
  unfold antiDeriv
  rcases le_or_gt 1 m with h | h
  · obtain ⟨N, rfl⟩ : ∃ N : ℕ, m = (N : ℤ) + 1 := ⟨(m - 1).toNat, by omega⟩
    have h1 : ((N : ℤ) + 1).toNat = N + 1 := by omega
    have h2 : ((N : ℤ) + 1 - 1).toNat = N := by omega
    have h3 : (-((N : ℤ) + 1)).toNat = 0 := by omega
    have h4 : (-((N : ℤ) + 1 - 1)).toNat = 0 := by omega
    rw [h1, h2, h3, h4, Finset.sum_range_succ]
    simp only [Finset.range_zero, Finset.sum_empty, sub_zero]
    ring
  · obtain ⟨N, rfl⟩ : ∃ N : ℕ, m = -(N : ℤ) := ⟨(-m).toNat, by omega⟩
    have h1 : (-(N : ℤ)).toNat = 0 := by omega
    have h2 : (-(N : ℤ) - 1).toNat = 0 := by omega
    have h3 : (-(-(N : ℤ))).toNat = N := by omega
    have h4 : (-(-(N : ℤ) - 1)).toNat = N + 1 := by omega
    rw [h1, h2, h3, h4, Finset.sum_range_succ]
    simp only [Finset.range_zero, Finset.sum_empty, zero_sub]
    ring

theorem linear_invariant_zero {X : Type*} (S : (X → ℝ) → ℝ)
    (hlin : ∀ (a b : ℝ) (f g : X → ℝ), S (a • f + b • g) = a * S f + b * S g)
    (σ : X → X) (hinv : ∀ f : X → ℝ, S (fun x => f (σ x)) = S f)
    (k : X → ℤ) (hk : ∀ x, k (σ x) = k x - 1)
    (base : X → X) (hbase : ∀ x, base (σ x) = base x)
    (shift : X → ℤ → X) (hrecon : ∀ x, shift (base x) (k x) = x)
    (g : X → ℝ) : S g = 0 := by
  let F : X → ℝ := fun x => antiDeriv (fun j => g (shift (base x) j)) (k x)
  have hg : g = (1 : ℝ) • F + (-1 : ℝ) • (fun x => F (σ x)) := by
    funext x
    have hstep := antiDeriv_step (fun j => g (shift (base x) j)) (k x)
    rw [hrecon] at hstep
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, F, hk, hbase]
    linarith
  have h := hlin 1 (-1) F (fun x => F (σ x))
  rw [← hg, hinv] at h
  linarith

/-- `1` on the first SPATIAL component (index 1 mod 4) of every block. -/
def sPat (n : ℕ) : Fin (4 * n) → ℝ := fun i => if (i : ℕ) % 4 = 1 then 1 else 0

/-- Unit spatial vector e₁. -/
noncomputable def eVec : EuclideanSpace4 :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun j => if j = 1 then 1 else 0)

noncomputable def sShift (n : ℕ) (x : EuclideanSpace ℝ (Fin (4 * n))) (m : ℤ) :
    EuclideanSpace ℝ (Fin (4 * n)) :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm
    (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + (m : ℝ) * sPat n i)

theorem sShift_coord (n : ℕ) (x : EuclideanSpace ℝ (Fin (4 * n))) (m : ℤ)
    (i : Fin (4 * n)) :
    WithLp.equiv 2 (Fin (4 * n) → ℝ) (sShift n x m) i =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + (m : ℝ) * sPat n i := by
  unfold sShift
  rw [Equiv.apply_symm_apply]

theorem sTransl_coord (n : ℕ) (x : EuclideanSpace ℝ (Fin (4 * n))) (i : Fin (4 * n)) :
    (∑ j : Fin 4, (1 : Matrix (Fin 4) (Fin 4) ℝ) j ⟨(i : ℕ) % 4, by omega⟩ *
        (WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ) x ⟨(i : ℕ) / 4 * 4 + j, by omega⟩ -
          WithLp.equiv 2 (∀ _ : Fin 4, ℝ) eVec j)) =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + ((-1 : ℤ) : ℝ) * sPat n i := by
  simp only [Matrix.one_apply, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq',
    Finset.mem_univ, if_true]
  have hidx : (⟨(i : ℕ) / 4 * 4 + (i : ℕ) % 4, by omega⟩ : Fin (4 * n)) = i := by
    ext; exact Nat.div_add_mod' (i : ℕ) 4
  simp only [hidx]
  unfold eVec sPat
  rw [Equiv.apply_symm_apply]
  by_cases h1 : (i : ℕ) % 4 = 1
  · have : (⟨(i : ℕ) % 4, by omega⟩ : Fin 4) = 1 := by ext; simpa using h1
    rw [if_pos this, if_pos h1]; push_cast; ring
  · have : (⟨(i : ℕ) % 4, by omega⟩ : Fin 4) ≠ 1 := by
      intro h; apply h1; simpa using congrArg Fin.val h
    rw [if_neg this, if_neg h1]; push_cast; ring

theorem sTransl_eq (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    euclideanTransformTestFn n 1 eVec f = fun x => f (sShift n x (-1)) := by
  funext x
  unfold euclideanTransformTestFn
  show f _ = f _
  congr 1
  unfold sShift
  congr 1
  funext i
  exact sTransl_coord n x i

/-- Collapse via the spatial translation e₁ (independent of the time-axis route). -/
theorem schwinger_eq_zero_spatial (os : OSTheory) (n : ℕ) (hn : 0 < n)
    (g : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) : os.schwingerFn n g = 0 := by
  let i1 : Fin (4 * n) := ⟨1, by omega⟩
  have hc1 : sPat n i1 = 1 := by simp [sPat, i1]
  let k : EuclideanSpace ℝ (Fin (4 * n)) → ℤ :=
    fun x => ⌊WithLp.equiv 2 (Fin (4 * n) → ℝ) x i1⌋
  have hk : ∀ x, k (sShift n x (-1)) = k x - 1 := by
    intro x
    simp only [k]
    rw [sShift_coord, hc1]
    have : WithLp.equiv 2 (Fin (4 * n) → ℝ) x i1 + ((-1 : ℤ) : ℝ) * 1 =
        WithLp.equiv 2 (Fin (4 * n) → ℝ) x i1 - 1 := by push_cast; ring
    rw [this, Int.floor_sub_one]
  have hbase : ∀ x, sShift n (sShift n x (-1)) (-(k (sShift n x (-1)))) =
      sShift n x (-(k x)) := by
    intro x
    rw [hk]
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [sShift_coord, sShift_coord, sShift_coord]
    push_cast; ring
  have hrecon : ∀ x, sShift n (sShift n x (-(k x))) (k x) = x := by
    intro x
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [sShift_coord, sShift_coord]
    push_cast; ring
  have hinv : ∀ f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ,
      os.schwingerFn n (fun x => f (sShift n x (-1))) = os.schwingerFn n f := by
    intro f
    rw [← sTransl_eq]
    exact os.euclidean_covariance n 1 (by simp) eVec f
  exact linear_invariant_zero (os.schwingerFn n) (os.schwinger_linear n)
    (fun x => sShift n x (-1)) hinv k hk (fun x => sShift n x (-(k x))) hbase
    (sShift n) hrecon g

theorem pt_eq_zero (x : EuclideanSpace ℝ (Fin (4 * 0))) : x = 0 := by
  apply (WithLp.equiv 2 (Fin (4 * 0) → ℝ)).injective
  funext i
  exact absurd i.2 (by simp)

theorem schwingerFn_eq_trivial (os : OSTheory) :
    os.schwingerFn = trivialSchwingerFunction := by
  funext n f
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · have hf : f = (f 0) • (fun _ => (1 : ℝ)) + (0 : ℝ) • (fun _ => (1 : ℝ)) := by
      funext x
      simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, mul_one, add_zero]
      rw [pt_eq_zero x]
    have hlin := os.schwinger_linear 0 (f 0) 0 (fun _ => 1) (fun _ => 1)
    rw [← hf, os.schwinger_zero] at hlin
    rw [hlin, trivialSchwingerFunction_zero]
    ring
  · rw [schwinger_eq_zero_spatial os n hn f, trivialSchwingerFunction_pos (by omega) f]

/-- Singleton result, re-derived through the spatial route. -/
theorem OSTheory_eq_trivial' (os : OSTheory) : os = trivialOSTheory := by
  have h := schwingerFn_eq_trivial os
  cases os with
  | mk s h0 hl hc hr hp hcl ht =>
    simp only at h
    subst h
    rfl

/-- Exact characterisation of the live conclusion, via the spatial route. -/
theorem wall_conclusion_iff' (Δ : ℝ) : (∃ os : OSTheory, os.hasMassGap Δ) ↔ 0 < Δ :=
  ⟨fun ⟨_, h⟩ => h.1, fun h => ⟨trivialOSTheory, trivialOSTheory_hasMassGap h⟩⟩

/-! ## C3: consistency control — the n = 0 function is NOT collapsed -/
theorem S0_not_collapsed :
    ¬ ∀ (os : OSTheory) (n : ℕ) (g : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      os.schwingerFn n g = 0 := by
  intro h
  have h1 := h trivialOSTheory 0 (fun _ => 1)
  rw [OSTheory.schwinger_zero] at h1
  exact one_ne_zero h1

/-! ## C4: mutation controls for `linear_invariant_zero` on X = ℝ, σ x = x − 1 -/

def σR : ℝ → ℝ := fun x => x - 1
noncomputable def kR : ℝ → ℤ := fun x => ⌊x⌋
noncomputable def baseR : ℝ → ℝ := fun x => x - ⌊x⌋
def shiftR : ℝ → ℤ → ℝ := fun b m => b + m

/-- The geometric hypotheses (height, invariant base, reconstruction) are satisfiable. -/
theorem geom_hyps_hold :
    (∀ x, kR (σR x) = kR x - 1) ∧ (∀ x, baseR (σR x) = baseR x) ∧
    (∀ x, shiftR (baseR x) (kR x) = x) := by
  refine ⟨fun x => ?_, fun x => ?_, fun x => ?_⟩
  · simp only [kR, σR]; exact Int.floor_sub_one x
  · simp only [baseR, σR]; rw [Int.floor_sub_one]; push_cast; ring
  · simp only [shiftR, baseR, kR]; ring

/-- Mutant A (drop invariance): evaluation at 0 is linear and nonzero but not σ-invariant. -/
theorem mutantA :
    (∀ (a b : ℝ) (f g : ℝ → ℝ), (a • f + b • g) 0 = a * f 0 + b * g 0) ∧
    ¬ (∀ f : ℝ → ℝ, (fun x => f (σR x)) 0 = f 0) ∧
    (fun _ : ℝ => (1 : ℝ)) 0 ≠ 0 := by
  refine ⟨fun a b f g => by simp [smul_eq_mul], fun h => ?_, by norm_num⟩
  have := h id
  simp [σR] at this

open Classical in
/-- Indicator of `f ≠ 0`: σ-invariant, nonzero, not linear. -/
noncomputable def Snl (f : ℝ → ℝ) : ℝ := if f = 0 then 0 else 1

theorem Snl_of_ne {f : ℝ → ℝ} (hf : f ≠ 0) : Snl f = 1 := by
  unfold Snl; rw [if_neg hf]

theorem one_fn_ne : (fun _ : ℝ => (1 : ℝ)) ≠ 0 := fun h' => by
  have := congrFun h' 0; simp at this

/-- Mutant B (drop linearity): `Snl` is σ-invariant and nonzero, and not linear. -/
theorem mutantB :
    (∀ f : ℝ → ℝ, Snl (fun x => f (σR x)) = Snl f) ∧ Snl (fun _ => 1) ≠ 0 ∧
    ¬ (∀ (a b : ℝ) (f g : ℝ → ℝ), Snl (a • f + b • g) = a * Snl f + b * Snl g) := by
  refine ⟨fun f => ?_, ?_, fun h => ?_⟩
  · have hiff : (fun x => f (σR x)) = 0 ↔ f = 0 := by
      constructor
      · intro hf; funext y; have := congrFun hf (y + 1); simpa [σR] using this
      · intro hf; funext x; simp [hf]
    unfold Snl
    by_cases hf : f = 0
    · rw [if_pos (hiff.2 hf), if_pos hf]
    · rw [if_neg (fun h' => hf (hiff.1 h')), if_neg hf]
  · rw [Snl_of_ne one_fn_ne]; norm_num
  · have h2 := h 2 0 (fun _ => 1) (fun _ => 1)
    have hne2 : ((2 : ℝ) • (fun _ : ℝ => (1 : ℝ)) + (0 : ℝ) • (fun _ : ℝ => (1 : ℝ))) ≠ 0 :=
      fun h' => by have := congrFun h' 0; simp at this
    rw [Snl_of_ne one_fn_ne, Snl_of_ne hne2] at h2
    norm_num at h2

/-! ## C5: tripwire direction -/

/-- Any predicate that `trivialOSTheory` fails is unsatisfiable on `OSTheory`. -/
theorem tripwire_direction (P : OSTheory → Prop) (h : ¬ P trivialOSTheory) :
    ¬ ∃ os, P os := by
  rintro ⟨os, hos⟩
  rw [OSTheory_eq_trivial' os] at hos
  exact h hos

/-- Concretely: a gap predicate that also demands a nonzero two-point functional is empty. -/
theorem strengthened_gap_unsat (Δ : ℝ) :
    ¬ ∃ os : OSTheory, os.hasMassGap Δ ∧ ∃ f, os.schwingerFn 2 f ≠ 0 := by
  rintro ⟨os, _, f, hf⟩
  exact hf (schwinger_eq_zero_spatial os 2 (by norm_num) f)

/-- Non-vacuity for `strengthened_gap_unsat`: each conjunct alone is satisfiable in the
    ambient type of two-point functionals / by trivialOSTheory. -/
example : trivialOSTheory.hasMassGap 1 := trivialOSTheory_hasMassGap one_pos
example : ∃ W : SchwingerFunction 2, ∃ f, W f ≠ 0 := ⟨fun f => f 0, fun _ => 1, one_ne_zero⟩

/-! ## Environment: which PhysProof modules are in this probe's closure -/
open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  let mods := env.header.moduleNames.filter (fun m => (`PhysProof).isPrefixOf m)
  IO.println s!"PHYSPROOF_MODULES {mods.size}"
  for m in mods do IO.println s!"MOD {m}"

#print axioms wallStmt_eq_live
#print axioms wallStmt_holds
#print axioms antiDeriv_step
#print axioms linear_invariant_zero
#print axioms sTransl_eq
#print axioms schwinger_eq_zero_spatial
#print axioms schwingerFn_eq_trivial
#print axioms OSTheory_eq_trivial'
#print axioms wall_conclusion_iff'
#print axioms S0_not_collapsed
#print axioms geom_hyps_hold
#print axioms mutantA
#print axioms mutantB
#print axioms tripwire_direction
#print axioms strengthened_gap_unsat

end S920Skeptic1
