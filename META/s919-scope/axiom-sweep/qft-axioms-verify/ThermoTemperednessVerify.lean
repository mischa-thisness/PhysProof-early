import PhysProof.Physics.QFT.Constructive.ThermodynamicLimit
set_option autoImplicit false

/-!
# s919 adversarial verification: `mathlib_debt_limit_temperedness`

Independent of the scout's probe (ThermoLimitCollapse.lean). Three checks:

1. `#print` the declaration under test (must be an `axiom`).
2. A VERBATIM copy of the axiom's statement (binders copied from
   ThermodynamicLimit.lean:1343), anchored both ways against the live axiom.
3. A SECOND proof route that does not use the homogeneity collapse at all:
   `hdec` bounds consecutive differences by a constant that does not depend on
   the test function, so the geometric series gives
   `|S_1(φ) − S_∞(φ)| ≤ C / (1 − e^{−m})` UNIFORMLY in `φ`; temperedness of
   `os_1` (from `_hrep` at `L = 1` only) then bounds `S_∞` by `M₁ + C/(1−e^{−m})`.
   This isolates the defect: it is the f-uniform constant in `hdec`, not
   linearity.
-/

open PhysProof PhysProof.Constructive

#print PhysProof.Constructive.mathlib_debt_limit_temperedness

namespace S919QFTVerify

/-- Uniform-in-`φ` distance between the volume-1 functional and the limit. -/
theorem limit_close_to_one (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (n : ℕ) (φ : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    |family.schwingerAtVolume 1 n φ - schwinger_limit d family m C hm hC hdec n φ|
      ≤ C / (1 - Real.exp (-m)) := by
  have hdiff : ∀ k, |family.schwingerAtVolume (k + 1) n φ -
      family.schwingerAtVolume (k + 1 + 1) n φ| ≤ C * Real.exp (-m * ↑k) := by
    intro k
    calc |family.schwingerAtVolume (k + 1) n φ -
          family.schwingerAtVolume ((k + 1) + 1) n φ|
        ≤ C * Real.exp (-m * ↑(k + 1)) := hdec (k + 1) n φ (Nat.succ_pos k)
      _ ≤ C * Real.exp (-m * ↑k) := by
          apply mul_le_mul_of_nonneg_left _ hC.le
          apply Real.exp_le_exp_of_le
          have : (↑(k + 1) : ℝ) = ↑k + 1 := by push_cast; ring
          nlinarith
  have hg := geometric_cauchy_bound m C hm hC
    (fun k => family.schwingerAtVolume (k + 1) n φ) hdiff 0
  have htend := schwinger_limit_tendsto d family m C hm hC hdec n φ
  have htend' : Filter.Tendsto (fun L => family.schwingerAtVolume (L + 1) n φ)
      Filter.atTop (nhds (schwinger_limit d family m C hm hC hdec n φ)) :=
    (Filter.tendsto_add_atTop_iff_nat 1).mpr htend
  have h2 : Filter.Tendsto
      (fun L => |family.schwingerAtVolume 1 n φ - family.schwingerAtVolume (L + 1) n φ|)
      Filter.atTop
      (nhds |family.schwingerAtVolume 1 n φ - schwinger_limit d family m C hm hC hdec n φ|) :=
    (tendsto_const_nhds.sub htend').abs
  refine le_of_tendsto' h2 (fun L => ?_)
  have := hg L (Nat.zero_le L)
  simpa using this

end S919QFTVerify

open S919QFTVerify in
/-- Route 2 (no homogeneity, `_hrep` used only at `L = 1`), proving the axiom's
    exact elaborated type. -/
theorem S919QFTVerify.temperedness_route2 :
    type_of% @PhysProof.Constructive.mathlib_debt_limit_temperedness := by
  intro d family m C hm hC hdec hrep g f hf
  obtain ⟨os1, heq1⟩ := hrep 1 one_pos
  obtain ⟨M, hM⟩ := os1.temperedness g f hf
  have key : ∀ φ : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      |schwinger_limit d family m C hm hC hdec 2 φ|
        ≤ |os1.schwingerFn 2 φ| + C / (1 - Real.exp (-m)) := by
    intro φ
    have hc := limit_close_to_one d family m C hm hC hdec 2 φ
    rw [← heq1] at hc
    have h3 := abs_sub_abs_le_abs_sub (schwinger_limit d family m C hm hC hdec 2 φ)
      (os1.schwingerFn 2 φ)
    rw [abs_sub_comm] at h3
    linarith
  refine ⟨M + C / (1 - Real.exp (-m)), fun s hs => ?_⟩
  exact le_trans (key _) (by linarith [hM s hs])

/-- VERBATIM copy of the axiom statement (ThermodynamicLimit.lean:1343-1368),
    proved via route 2. -/
theorem S919QFTVerify.temperedness_verbatim
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (_hrep : familyReproducedByOSTheory d family) :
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
          g x * f y')| ≤ M :=
  S919QFTVerify.temperedness_route2 d family m C hm hC hdec _hrep

/-- Anchor A: the verbatim copy is the live axiom's type (axiom fits copy). -/
example : ∀ (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (_hrep : familyReproducedByOSTheory d family),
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
          g x * f y')| ≤ M :=
  @PhysProof.Constructive.mathlib_debt_limit_temperedness

/-- Anchor B: the copy proved without the axiom inhabits the axiom's own type. -/
example : type_of% @PhysProof.Constructive.mathlib_debt_limit_temperedness :=
  @S919QFTVerify.temperedness_verbatim

/-- Anchor C: syntactic (reducible-defeq) equality of the two types, checked by `rfl`
    at the level of `Prop` equality. -/
example : (type_of% @PhysProof.Constructive.mathlib_debt_limit_temperedness)
    = (type_of% @S919QFTVerify.temperedness_verbatim) := rfl

/-- Non-vacuity with a NON-trivial volume-0 slot and a non-trivial OS theory is not
    needed for the verdict; the constant trivial family suffices to show the binders
    are jointly instantiable. -/
example : ∃ (family : FiniteVolumeSchwingerFamily 4),
    familyReproducedByOSTheory 4 family ∧
    (∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          1 * Real.exp (-1 * ↑L)) :=
  ⟨⟨fun _ n => trivialOSTheory.schwingerFn n⟩,
   fun _ _ => ⟨trivialOSTheory, fun _ _ => rfl⟩,
   fun L n f _ => by simp only [sub_self, abs_zero]; positivity⟩

#print axioms S919QFTVerify.limit_close_to_one
#print axioms S919QFTVerify.temperedness_route2
#print axioms S919QFTVerify.temperedness_verbatim
