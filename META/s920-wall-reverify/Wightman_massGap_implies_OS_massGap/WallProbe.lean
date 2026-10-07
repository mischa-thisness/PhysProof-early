import PhysProof.Physics.QFT.Axioms.Reconstruction
set_option autoImplicit false

/-!
# s920 wall re-verify: `Wightman_massGap_implies_OS_massGap`

Claims compiled here:

* `wall_provable` — the live statement, verbatim via `type_of%`, is provable
  (degenerate witness `trivialOSTheory`; `_qft`, `_hqft` unused).
* `OSTheory_schwinger_eq_zero` — EVERY `OSTheory` has `schwingerFn n ≡ 0` for all
  `n ≥ 1`. No mass gap, no integral: only `schwinger_linear` (linearity over ALL
  functions) and `euclidean_covariance` at `R = 1` (invariance under one time
  translation). Any `g` is a coboundary `f - f ∘ τ` (telescoping along `⌊x₀⌋`).
* `OSTheory_hasMassGap_iff` — for every `os` and `Δ`: `os.hasMassGap Δ ↔ 0 < Δ`.
* `wall_conclusion_iff` — `(∃ os : OSTheory, os.hasMassGap Δ) ↔ 0 < Δ`.
* `any_wick_map_is_gapped` — ANY map `WightmanTheory FI H → OSTheory` sends every
  theory to a gapped one at every `Δ > 0`; so restating the target as
  `(osFromWightman qft).hasMassGap Δ` would be degenerate as well.
-/

open PhysProof

universe u v

namespace S920Wall

/-! ## Part A: the exact live statement is provable (degenerate). -/

theorem wall_provable :
    type_of% @PhysProof.Wightman_massGap_implies_OS_massGap.{u, v} :=
  fun _qft _Δ hΔ _hqft => ⟨trivialOSTheory, trivialOSTheory_hasMassGap hΔ⟩

/-! ## Part B: every linear, translation-invariant functional on all functions vanishes. -/

/-- Discrete antiderivative on `ℤ`. -/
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
    push_cast
    ring
  · obtain ⟨N, rfl⟩ : ∃ N : ℕ, m = -(N : ℤ) := ⟨(-m).toNat, by omega⟩
    have h1 : (-(N : ℤ)).toNat = 0 := by omega
    have h2 : (-(N : ℤ) - 1).toNat = 0 := by omega
    have h3 : (-(-(N : ℤ))).toNat = N := by omega
    have h4 : (-(-(N : ℤ) - 1)).toNat = N + 1 := by omega
    rw [h1, h2, h3, h4, Finset.sum_range_succ]
    simp only [Finset.range_zero, Finset.sum_empty, zero_sub]
    ring

/-- A functional that is linear on the whole function space and invariant under a map
`σ` admitting a `ℤ`-valued height (dropping by one under `σ`) and a `σ`-invariant base
point from which every point is reached, is identically zero. -/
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

/-! ## Part C: instantiate for `OSTheory.schwingerFn n`, `n ≥ 1`. -/

/-- `1` on the time component of every 4-block, `0` elsewhere. -/
def cPat (n : ℕ) : Fin (4 * n) → ℝ := fun i => if (i : ℕ) % 4 = 0 then 1 else 0

/-- Unit Euclidean time vector. -/
noncomputable def aVec : EuclideanSpace4 :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun j => if j = 0 then 1 else 0)

/-- Shift every block's time coordinate by `m`. -/
noncomputable def shiftVec (n : ℕ) (x : EuclideanSpace ℝ (Fin (4 * n))) (m : ℤ) :
    EuclideanSpace ℝ (Fin (4 * n)) :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm
    (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + (m : ℝ) * cPat n i)

theorem shiftVec_coord (n : ℕ) (x : EuclideanSpace ℝ (Fin (4 * n))) (m : ℤ)
    (i : Fin (4 * n)) :
    WithLp.equiv 2 (Fin (4 * n) → ℝ) (shiftVec n x m) i =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + (m : ℝ) * cPat n i := by
  unfold shiftVec
  rw [Equiv.apply_symm_apply]

theorem transl_coord (n : ℕ) (x : EuclideanSpace ℝ (Fin (4 * n))) (i : Fin (4 * n)) :
    (∑ j : Fin 4, (1 : Matrix (Fin 4) (Fin 4) ℝ) j ⟨(i : ℕ) % 4, by omega⟩ *
        (WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ) x ⟨(i : ℕ) / 4 * 4 + j, by omega⟩ -
          WithLp.equiv 2 (∀ _ : Fin 4, ℝ) aVec j)) =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + ((-1 : ℤ) : ℝ) * cPat n i := by
  simp only [Matrix.one_apply, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq',
    Finset.mem_univ, if_true]
  have hidx : (⟨(i : ℕ) / 4 * 4 + (i : ℕ) % 4, by omega⟩ : Fin (4 * n)) = i := by
    ext; exact Nat.div_add_mod' (i : ℕ) 4
  simp only [hidx]
  unfold aVec cPat
  rw [Equiv.apply_symm_apply]
  by_cases h0 : (i : ℕ) % 4 = 0
  · have : (⟨(i : ℕ) % 4, by omega⟩ : Fin 4) = 0 := by ext; exact h0
    rw [if_pos this, if_pos h0]; push_cast; ring
  · have : (⟨(i : ℕ) % 4, by omega⟩ : Fin 4) ≠ 0 := by
      intro h; apply h0; exact congrArg Fin.val h
    rw [if_neg this, if_neg h0]; push_cast; ring

theorem transl_eq (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    euclideanTransformTestFn n 1 aVec f = fun x => f (shiftVec n x (-1)) := by
  funext x
  unfold euclideanTransformTestFn
  show f _ = f _
  congr 1
  unfold shiftVec
  congr 1
  funext i
  exact transl_coord n x i

/-- **Every OS theory has identically zero `n`-point Schwinger functions for `n ≥ 1`.** -/
theorem OSTheory_schwinger_eq_zero (os : OSTheory) (n : ℕ) (hn : 0 < n)
    (g : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) : os.schwingerFn n g = 0 := by
  let i0 : Fin (4 * n) := ⟨0, by omega⟩
  have hc0 : cPat n i0 = 1 := by simp [cPat, i0]
  let k : EuclideanSpace ℝ (Fin (4 * n)) → ℤ :=
    fun x => ⌊WithLp.equiv 2 (Fin (4 * n) → ℝ) x i0⌋
  have hk : ∀ x, k (shiftVec n x (-1)) = k x - 1 := by
    intro x
    simp only [k]
    rw [shiftVec_coord, hc0]
    have : WithLp.equiv 2 (Fin (4 * n) → ℝ) x i0 + ((-1 : ℤ) : ℝ) * 1 =
        WithLp.equiv 2 (Fin (4 * n) → ℝ) x i0 - 1 := by push_cast; ring
    rw [this, Int.floor_sub_one]
  have hbase : ∀ x, shiftVec n (shiftVec n x (-1)) (-(k (shiftVec n x (-1)))) =
      shiftVec n x (-(k x)) := by
    intro x
    rw [hk]
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [shiftVec_coord, shiftVec_coord, shiftVec_coord]
    push_cast; ring
  have hrecon : ∀ x, shiftVec n (shiftVec n x (-(k x))) (k x) = x := by
    intro x
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [shiftVec_coord, shiftVec_coord]
    push_cast; ring
  have hinv : ∀ f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ,
      os.schwingerFn n (fun x => f (shiftVec n x (-1))) = os.schwingerFn n f := by
    intro f
    rw [← transl_eq]
    exact os.euclidean_covariance n 1 (by simp) aVec f
  exact linear_invariant_zero (os.schwingerFn n) (os.schwinger_linear n)
    (fun x => shiftVec n x (-1)) hinv k hk (fun x => shiftVec n x (-(k x))) hbase
    (shiftVec n) hrecon g

/-- The s919 lemma is a special case (no gap needed). -/
theorem s919_lemma_recovered (os : OSTheory) (f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ) :
    os.schwingerFn 2 f = 0 := OSTheory_schwinger_eq_zero os 2 (by norm_num) f

/-! ## Part D: exact characterisations. -/

/-- For EVERY OS theory, the Euclidean mass gap is the bare condition `0 < Δ`. -/
theorem OSTheory_hasMassGap_iff (os : OSTheory) (Δ : ℝ) : os.hasMassGap Δ ↔ 0 < Δ := by
  constructor
  · exact fun h => h.1
  · intro hΔ
    refine ⟨hΔ, 1, fun _ => 0, fun f => ?_, fun x y => ?_⟩
    · rw [OSTheory_schwinger_eq_zero os 2 (by norm_num) f]; simp
    · simp only [abs_zero, one_mul]; exact (Real.exp_pos _).le

/-- Same for the explicit-constant variant (any `C > 0`). -/
theorem OSTheory_hasMassGapWithConstant_iff (os : OSTheory) (Δ C : ℝ) :
    os.hasMassGapWithConstant Δ C ↔ 0 < Δ ∧ 0 < C := by
  constructor
  · exact fun h => ⟨h.1, h.2.1⟩
  · rintro ⟨hΔ, hC⟩
    refine ⟨hΔ, hC, fun _ => 0, fun f => ?_, fun x y => ?_⟩
    · rw [OSTheory_schwinger_eq_zero os 2 (by norm_num) f]; simp
    · simp only [abs_zero]; exact (mul_pos hC (Real.exp_pos _)).le

/-- The wall's conclusion is exactly `0 < Δ`. -/
theorem wall_conclusion_iff (Δ : ℝ) : (∃ os : OSTheory, os.hasMassGap Δ) ↔ 0 < Δ :=
  ⟨fun ⟨_, h⟩ => h.1, fun h => ⟨trivialOSTheory, (OSTheory_hasMassGap_iff _ _).2 h⟩⟩

/-- Restating the target against a Wick map does not help: ANY map into `OSTheory`
produces a gapped theory at every positive `Δ`. -/
theorem any_wick_map_is_gapped {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (wick : WightmanTheory FI H → OSTheory) (qft : WightmanTheory FI H)
    (Δ : ℝ) (hΔ : 0 < Δ) : (wick qft).hasMassGap Δ :=
  (OSTheory_hasMassGap_iff _ _).2 hΔ

/-- A faithful Wick rotation is impossible as typed: whatever two-point functional `W`
one wants an `OSTheory` to carry, agreement `os.schwingerFn 2 = W` forces `W = 0`. -/
theorem no_OSTheory_carries_nonzero_two_point (W : SchwingerFunction 2)
    (hW : ∃ f, W f ≠ 0) : ¬ ∃ os : OSTheory, os.schwingerFn 2 = W := by
  rintro ⟨os, hos⟩
  obtain ⟨f, hf⟩ := hW
  apply hf
  rw [← hos]
  exact OSTheory_schwinger_eq_zero os 2 (by norm_num) f

/-- Non-vacuity of the `no_OSTheory_carries_nonzero_two_point` hypothesis: a nonzero
two-point functional exists (evaluation at the origin). -/
theorem nonzero_two_point_exists : ∃ W : SchwingerFunction 2, ∃ f, W f ≠ 0 :=
  ⟨fun f => f 0, fun _ => 1, one_ne_zero⟩

/-- Non-vacuity: `OSTheory` is inhabited, so the universal statements are not empty. -/
example : Nonempty OSTheory := ⟨trivialOSTheory⟩

/-- The in-tree tripwire is now a corollary of the characterisation. -/
example {Δ : ℝ} (hΔ : 0 < Δ) : ∃ os : OSTheory, os.hasMassGap Δ :=
  (wall_conclusion_iff Δ).2 hΔ

#print axioms wall_provable
#print axioms antiDeriv_step
#print axioms linear_invariant_zero
#print axioms transl_eq
#print axioms OSTheory_schwinger_eq_zero
#print axioms s919_lemma_recovered
#print axioms OSTheory_hasMassGap_iff
#print axioms OSTheory_hasMassGapWithConstant_iff
#print axioms wall_conclusion_iff
#print axioms any_wick_map_is_gapped
#print axioms no_OSTheory_carries_nonzero_two_point
#print axioms nonzero_two_point_exists

end S920Wall
