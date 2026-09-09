import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit

open PhysProof PhysProof.Constructive

namespace S6Axioms

variable (d : ℕ) (family : FiniteVolumeSchwingerFamily d)

/-- Homogeneity from the *reproduction* hypothesis alone (the s803 argument
    used the stronger `hgap`; `hrep` already suffices). -/
theorem smul_of_rep (hrep : familyReproducedByOSTheory d family)
    (L : ℕ) (hL : 0 < L) (n : ℕ) (t : ℝ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    family.schwingerAtVolume L n (t • f) = t * family.schwingerAtVolume L n f := by
  obtain ⟨os, heq⟩ := hrep L hL
  rw [← heq, ← heq]
  simpa using os.schwinger_linear n t 0 f 0

/-- The s803 collapse, from `hdec` + `hrep` only. -/
theorem const_of_rep (m C : ℝ)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hrep : familyReproducedByOSTheory d family)
    (L : ℕ) (hL : 0 < L) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    family.schwingerAtVolume L n f = family.schwingerAtVolume (L + 1) n f := by
  by_contra hne
  set D := family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f with hD
  have hD0 : D ≠ 0 := sub_ne_zero.mpr hne
  set B := C * Real.exp (-m * (L : ℝ)) with hB
  set t : ℝ := (|B| + 1) / |D| with ht
  have hDpos : 0 < |D| := abs_pos.mpr hD0
  have htpos : 0 < t := by apply div_pos _ hDpos; positivity
  have hscaled := hdec L n (t • f) hL
  rw [smul_of_rep d family hrep L hL n t f,
      smul_of_rep d family hrep (L + 1) (by omega) n t f] at hscaled
  have hfactor : t * family.schwingerAtVolume L n f
      - t * family.schwingerAtVolume (L + 1) n f = t * D := by rw [hD]; ring
  rw [hfactor, abs_mul, abs_of_pos htpos, ht] at hscaled
  have hval : |D| * ((|B| + 1) / |D|) = |B| + 1 := by field_simp
  have hval' : (|B| + 1) / |D| * |D| = |B| + 1 := by rw [mul_comm]; exact hval
  rw [hval'] at hscaled
  have := le_abs_self B
  linarith

/-- The limit is the `L = 1` value, from `hdec` + `hrep` only. -/
theorem limit_eq_one_of_rep (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hrep : familyReproducedByOSTheory d family)
    (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    schwinger_limit d family m C hm hC hdec n f = family.schwingerAtVolume 1 n f := by
  have hconst : ∀ L : ℕ, 1 ≤ L →
      family.schwingerAtVolume L n f = family.schwingerAtVolume 1 n f := by
    intro L hL
    induction L with
    | zero => omega
    | succ k ih =>
        rcases Nat.eq_or_lt_of_le hL with h | h
        · rw [← h]
        · have hk : 1 ≤ k := by omega
          rw [← const_of_rep d family m C hdec hrep k (by omega) n f]
          exact ih hk
  have htend := schwinger_limit_tendsto d family m C hm hC hdec n f
  have heq : (fun L => family.schwingerAtVolume L n f)
      =ᶠ[Filter.atTop] (fun _ => family.schwingerAtVolume 1 n f) := by
    filter_upwards [Filter.eventually_ge_atTop 1] with L hL using hconst L hL
  exact tendsto_nhds_unique htend (Filter.Tendsto.congr' heq.symm tendsto_const_nhds)

/-! ## The two live Mathlib-debt axioms are PROVABLE from their own hypotheses. -/

/-- Successor to `mathlib_debt_limit_cluster_decomposition`: same signature,
    proved. -/
theorem cluster_decomposition_provable (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hrep : familyReproducedByOSTheory d family) :
    ∀ (n k : ℕ) (hk : k < n)
      (f : EuclideanSpace ℝ (Fin (4 * k)) → ℝ)
      (g : EuclideanSpace ℝ (Fin (4 * (n - k))) → ℝ)
      (h : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      (∀ x, h x = f ((WithLp.equiv 2 (Fin (4 * k) → ℝ)).symm
          (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨i, by omega⟩)) *
        g ((WithLp.equiv 2 (Fin (4 * (n - k)) → ℝ)).symm
          (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨4 * k + i, by omega⟩))) →
      ∀ (ε : ℝ), 0 < ε →
        ∃ (R : ℝ), 0 < R ∧
          ∀ (a : Fin 3 → ℝ), ∑ i, a i ^ 2 > R ^ 2 →
            |schwinger_limit d family m C hm hC hdec n
                (translateLastBlock n k (le_of_lt hk) a h)
              - schwinger_limit d family m C hm hC hdec k f *
                schwinger_limit d family m C hm hC hdec (n - k) g| < ε := by
  obtain ⟨os1, heq1⟩ := hrep 1 one_pos
  have key : ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      schwinger_limit d family m C hm hC hdec n f = os1.schwingerFn n f := by
    intro n f
    rw [limit_eq_one_of_rep d family m C hm hC hdec hrep n f]
    exact (heq1 n f).symm
  intro n k hk f g h hfact ε hε
  simp only [key]
  exact os1.cluster_decomposition n k hk f g h hfact ε hε

/-- Successor to `mathlib_debt_limit_temperedness`: same signature, proved. -/
theorem temperedness_provable (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hrep : familyReproducedByOSTheory d family) :
    ∀ (g f : EuclideanSpace ℝ (Fin 4) → ℝ),
      (∀ x, f x ≠ 0 → x ∈ positiveHalfSpace) →
      ∃ M : ℝ, ∀ (s : ℝ), 0 ≤ s →
        |schwinger_limit d family m C hm hC hdec 2 (fun p =>
          let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
          let x : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
          let y : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
          let y' : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm
              (fun k => if k = (0 : Fin 4) then
                WithLp.equiv 2 (Fin 4 → ℝ) y k - s
              else WithLp.equiv 2 (Fin 4 → ℝ) y k)
          g x * f y')| ≤ M := by
  obtain ⟨os1, heq1⟩ := hrep 1 one_pos
  have key : ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      schwinger_limit d family m C hm hC hdec n f = os1.schwingerFn n f := by
    intro n f
    rw [limit_eq_one_of_rep d family m C hm hC hdec hrep n f]
    exact (heq1 n f).symm
  intro g f hf
  simp only [key]
  exact os1.temperedness g f hf

#print axioms cluster_decomposition_provable
#print axioms temperedness_provable

end S6Axioms
