import PhysProof.Physics.QFT.Axioms.Reconstruction
set_option autoImplicit false

/-!
# s920 SKEPTIC 1 — sibling: the s799 two-point tie is vacated by S₂ ≡ 0

Uses only the in-file collapse lemma (re-proved here, time axis, as in WallProbe) to show that
`OSReconstructionTwoPointTie os qft` holds for EVERY `os` and `qft` (witness `R := 0`), so the
tie conjunct of `os_reconstruction_with_mass_gap_and_nontriviality_axiom` adds nothing.
-/

open PhysProof

universe u v

namespace S920SkepticTie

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

def cPat (n : ℕ) : Fin (4 * n) → ℝ := fun i => if (i : ℕ) % 4 = 0 then 1 else 0

noncomputable def aVec : EuclideanSpace4 :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun j => if j = 0 then 1 else 0)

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

theorem schwinger_eq_zero (os : OSTheory) (n : ℕ) (hn : 0 < n)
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

/-- The s799 two-point tie holds for every OS theory and every Wightman theory (`R := 0`). -/
theorem twoPointTie_always {FI : Type u} [Fintype FI] [DecidableEq FI]
    {H : Type v} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (os : OSTheory) (qft : WightmanTheory FI H) : OSReconstructionTwoPointTie os qft := by
  refine ⟨fun _ => 0, ?_, ?_⟩
  · intro f g _ _
    rw [schwinger_eq_zero os 2 (by norm_num)]
    simp
  · intro s _ f g _ _
    rw [schwinger_eq_zero os 2 (by norm_num)]
    simp [BorelPVM.offDiagIntegralB]

/-- Hence the axiom's property is exactly the pre-s799 `∃ nontrivial gapped qft` form. -/
theorem reconstructionProperty_iff (FI : Type) [Fintype FI] [DecidableEq FI] [Nonempty FI]
    (os : OSTheory) (Δ : ℝ) (hΔ : 0 < Δ) (hos : os.hasMassGap Δ) :
    OSReconstructionWithMassGapProperty FI os Δ hΔ hos ↔
      ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
        (_ : CompleteSpace H) (qft : WightmanTheory FI H),
        qft.isNontrivial ∧ qft.hasMassGap Δ := by
  constructor
  · rintro ⟨H, i1, i2, i3, qft, hnt, hg, _⟩
    exact ⟨H, i1, i2, i3, qft, hnt, hg⟩
  · rintro ⟨H, i1, i2, i3, qft, hnt, hg⟩
    exact ⟨H, i1, i2, i3, qft, hnt, hg, twoPointTie_always os qft⟩

#print axioms schwinger_eq_zero
#print axioms twoPointTie_always
#print axioms reconstructionProperty_iff

end S920SkepticTie
