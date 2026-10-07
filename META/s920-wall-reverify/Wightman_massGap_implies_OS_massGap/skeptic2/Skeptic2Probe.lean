import PhysProof.Physics.QFT.Axioms.Reconstruction
set_option autoImplicit false

/-!
# s920 SKEPTIC 2 — independent checks on `Wightman_massGap_implies_OS_massGap`

(A) olean currency + statement identity: the live wall still carries `sorryAx`, and its type is
    definitionally the statement the source reads (so `type_of%` in WallProbe checks the real thing).
(B) independent route (no antiDeriv / shiftVec / transl_coord from WallProbe): for EVERY `OSTheory`,
    `S_n(1) = 0` for `n ≥ 1`, via the explicit coboundary `1 = F - F ∘ T` with `F x = ⌊x₀⌋`.
    Uses only `schwinger_linear` and `euclidean_covariance` at `R = 1`, `a = e₀`.
(C) the collapse stops exactly at `n = 0` (`S₀(1) = 1`), so `OSTheory` is not inconsistent and the
    `0 < n` side condition is load-bearing.
-/

open PhysProof

universe u v

namespace S920Skeptic2

/-! ## (A) The wall as it lives in the olean. -/

#print axioms PhysProof.Wightman_massGap_implies_OS_massGap

theorem wall_type_is_source_reading :
    type_of% @PhysProof.Wightman_massGap_implies_OS_massGap.{u, v} =
      ∀ {FI : Type u} [Fintype FI] [DecidableEq FI] {H : Type v} [NormedAddCommGroup H]
        [InnerProductSpace ℂ H] [CompleteSpace H] (_qft : WightmanTheory FI H) (Δ : ℝ),
        0 < Δ → _qft.hasMassGap Δ → ∃ os : OSTheory, os.hasMassGap Δ := rfl

/-! ## (B) Independent route: `S_n(1) = 0` for every OS theory, `n ≥ 1`. -/

/-- Unit Euclidean time vector, built with `Pi.single` (not WallProbe's `aVec`). -/
noncomputable def e0 : EuclideanSpace4 := (WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 1)

/-- The time coordinate of the first point. -/
noncomputable def t0 (n : ℕ) (hn : 0 < n) (y : EuclideanSpace ℝ (Fin (4 * n))) : ℝ :=
  WithLp.equiv 2 (Fin (4 * n) → ℝ) y ⟨0, by omega⟩

/-- `F x = ⌊x₀⌋` (as a real). -/
noncomputable def Ffloor (n : ℕ) (hn : 0 < n) (y : EuclideanSpace ℝ (Fin (4 * n))) : ℝ :=
  ((⌊t0 n hn y⌋ : ℤ) : ℝ)

theorem sum_block0 (n : ℕ) (hn : 0 < n) (x : EuclideanSpace ℝ (Fin (4 * n))) :
    (∑ j : Fin 4, (1 : Matrix (Fin 4) (Fin 4) ℝ) j ⟨(0 : ℕ) % 4, by omega⟩ *
        (WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ) x ⟨(0 : ℕ) / 4 * 4 + j, by omega⟩ -
          WithLp.equiv 2 (∀ _ : Fin 4, ℝ) e0 j)) = t0 n hn x - 1 := by
  rw [Finset.sum_eq_single (0 : Fin 4)]
  · have h00 : (⟨(0 : ℕ) % 4, by omega⟩ : Fin 4) = 0 := rfl
    rw [h00, Matrix.one_apply_eq, one_mul]
    unfold e0 t0
    rw [Equiv.apply_symm_apply, Pi.single_eq_same]
    rfl
  · intro j _ hj
    have h00 : (⟨(0 : ℕ) % 4, by omega⟩ : Fin 4) = 0 := rfl
    rw [h00, Matrix.one_apply_ne hj, zero_mul]
  · intro h; exact absurd (Finset.mem_univ _) h

theorem transl_Ffloor (n : ℕ) (hn : 0 < n) :
    euclideanTransformTestFn n 1 e0 (Ffloor n hn) = fun x => Ffloor n hn x - 1 := by
  funext x
  unfold euclideanTransformTestFn
  show ((⌊t0 n hn _⌋ : ℤ) : ℝ) = ((⌊t0 n hn x⌋ : ℤ) : ℝ) - 1
  have ht : t0 n hn ((WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ)).symm (fun i =>
      ∑ j : Fin 4, (1 : Matrix (Fin 4) (Fin 4) ℝ) j ⟨(i : ℕ) % 4, by omega⟩ *
        (WithLp.equiv 2 (∀ _ : Fin (4 * n), ℝ) x ⟨(i : ℕ) / 4 * 4 + j, by omega⟩ -
          WithLp.equiv 2 (∀ _ : Fin 4, ℝ) e0 j))) = t0 n hn x - 1 := by
    conv_lhs => unfold t0
    rw [Equiv.apply_symm_apply]
    exact sum_block0 n hn x
  rw [ht, Int.floor_sub_one]
  push_cast
  ring

/-- **Independent route:** every OS theory assigns `0` to the constant test function `1`
for `n ≥ 1`. Only `schwinger_linear` and `euclidean_covariance` (R = 1, a = e₀) are used. -/
theorem OSTheory_schwinger_one_eq_zero (os : OSTheory) (n : ℕ) (hn : 0 < n) :
    os.schwingerFn n (fun _ => 1) = 0 := by
  have hcov := os.euclidean_covariance n 1 (by simp) e0 (Ffloor n hn)
  rw [transl_Ffloor n hn] at hcov
  have hlin := os.schwinger_linear n 1 (-1) (Ffloor n hn) (fun x => Ffloor n hn x - 1)
  have hfun : (1 : ℝ) • Ffloor n hn + (-1 : ℝ) • (fun x => Ffloor n hn x - 1) =
      fun _ => (1 : ℝ) := by
    funext x
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    ring
  rw [hfun, hcov] at hlin
  linarith

/-- Two-point specialisation: `S₂(1) = 0` for every OS theory (no gap hypothesis). -/
theorem OSTheory_S2_one_eq_zero (os : OSTheory) : os.schwingerFn 2 (fun _ => 1) = 0 :=
  OSTheory_schwinger_one_eq_zero os 2 (by norm_num)

/-! ## (C) Boundary of the collapse: it stops at `n = 0`. -/

theorem OSTheory_S0_one_ne_zero (os : OSTheory) : os.schwingerFn 0 (fun _ => 1) ≠ 0 := by
  rw [os.schwinger_zero]; norm_num

/-- Non-vacuity: the universal statements above range over a nonempty type. -/
theorem OSTheory_nonempty : Nonempty OSTheory := ⟨trivialOSTheory⟩

#print axioms wall_type_is_source_reading
#print axioms sum_block0
#print axioms transl_Ffloor
#print axioms OSTheory_schwinger_one_eq_zero
#print axioms OSTheory_S2_one_eq_zero
#print axioms OSTheory_S0_one_ne_zero
#print axioms OSTheory_nonempty

end S920Skeptic2
