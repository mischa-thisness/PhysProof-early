import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit
set_option autoImplicit false

/-!
# s919 axiom sweep (qft-axioms): the two thermodynamic-limit axioms are provable

`mathlib_debt_limit_cluster_decomposition` (ThermodynamicLimit.lean:1301) and
`mathlib_debt_limit_temperedness` (:1343) take `hdec`, a bound on
`|S_L(n,f) − S_{L+1}(n,f)|` by `C·exp(−m·L)` UNIFORM in `f`, and `_hrep`, which
exhibits every `S_L` (`L ≥ 1`) as an `OSTheory.schwingerFn`, hence ℝ-homogeneous.
A homogeneous difference bounded uniformly in `f` is zero (scale `f`), so the family
is constant from `L = 1` and `schwinger_limit = S_1 = os_1.schwingerFn`; the two
conclusions are then `os_1.cluster_decomposition` and `os_1.temperedness`.

This re-checks, against the CURRENT tree, the argument first written in
META/batch1-soundness-2026-09-08/probes/S6-schwingerfamily-3.lean (s903 audit S6),
and adds the exact-statement check against the live axioms.
-/

open PhysProof PhysProof.Constructive

namespace S919QFTTempCopy

variable (d : ℕ) (family : FiniteVolumeSchwingerFamily d)

theorem smul_of_rep (hrep : familyReproducedByOSTheory d family)
    (L : ℕ) (hL : 0 < L) (n : ℕ) (t : ℝ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    family.schwingerAtVolume L n (t • f) = t * family.schwingerAtVolume L n f := by
  obtain ⟨os, heq⟩ := hrep L hL
  rw [← heq, ← heq]
  simpa using os.schwinger_linear n t 0 f 0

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

theorem limit_eq_os1 (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hrep : familyReproducedByOSTheory d family) :
    ∃ os1 : OSTheory, ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      schwinger_limit d family m C hm hC hdec n f = os1.schwingerFn n f := by
  obtain ⟨os1, heq1⟩ := hrep 1 one_pos
  exact ⟨os1, fun n f => by
    rw [limit_eq_one_of_rep d family m C hm hC hdec hrep n f]; exact (heq1 n f).symm⟩

end S919QFTTempCopy

open S919QFTTempCopy in
/-- Exact statement of `mathlib_debt_limit_cluster_decomposition`, proved. -/
theorem S919QFTTempCopy.cluster_decomposition_provable :
    type_of% @PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition := by
  intro d family m C hm hC hdec hrep
  obtain ⟨os1, key⟩ := limit_eq_os1 d family m C hm hC hdec hrep
  intro n k hk f g h hfact ε hε
  simp only [key]
  exact os1.cluster_decomposition n k hk f g h hfact ε hε

open S919QFTTempCopy in
/-- Exact statement of `mathlib_debt_limit_temperedness`, proved. -/
theorem S919QFTTempCopy.temperedness_provable :
    type_of% @PhysProof.Constructive.mathlib_debt_limit_temperedness := by
  intro d family m C hm hC hdec hrep
  obtain ⟨os1, key⟩ := limit_eq_os1 d family m C hm hC hdec hrep
  intro g f hf
  simp only [key]
  exact os1.temperedness g f hf

/-- Non-vacuity: the hypotheses are jointly instantiable (constant family of the
trivial OS theory), so the provability is not an artefact of an empty binder. -/
example : ∃ (family : FiniteVolumeSchwingerFamily 4),
    familyReproducedByOSTheory 4 family ∧
    (∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          1 * Real.exp (-1 * ↑L)) :=
  ⟨⟨fun _ n => trivialOSTheory.schwingerFn n⟩,
   fun _ _ => ⟨trivialOSTheory, fun _ _ => rfl⟩,
   fun L n f _ => by simp only [sub_self, abs_zero]; positivity⟩

#print axioms S919QFTTempCopy.cluster_decomposition_provable
#print axioms S919QFTTempCopy.temperedness_provable
