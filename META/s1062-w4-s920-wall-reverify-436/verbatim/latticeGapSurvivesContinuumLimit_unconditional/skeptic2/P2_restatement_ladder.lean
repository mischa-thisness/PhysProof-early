import PhysProof.Physics.QFT.Constructive.LatticeLimit
import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit
import PhysProof.Physics.QFT.Constructive.WilsonGibbsMeasure
set_option autoImplicit false

/-!
# s920 wall re-verify, probe 2: what a restatement over M1–M3 objects would say

STRATEGY.md (M3) and road-003's `consumer` field say M1–M3 "supply exactly the
defined objects" the honest restatement is blocked on. M1's `wilsonGibbs P β`
takes no lattice spacing; M3's "decay rate of the constructed measure" is a
lattice-units rate `m β` (a function of the coupling only). The physical gap at
spacing `a` is `m (β a) / a`. This probe measures every way the spacing can be
wired in, abstractly over ANY lattice-units rate `m : ℝ → ℝ`:

(B) coupling fixed, all spacings      : FALSE for every value (generalises s904 probe 6);
(B') coupling fixed, spacings ≤ a₀     : ↔ `0 < m β` — positivity of ONE lattice number;
(C) coupling existential `β : ℝ → ℝ`   : ↔ `m` unbounded above — gameable (and by
                                          strong coupling, the wrong regime);
(D) coupling AND rate both defined     : separates inputs (both arms exhibited).

(A) Separately: the 2-D "defined pair" the s855 ladder uses for its positive rung-3
arm is, at the very instance `statement_ladder_summary` uses ((g,N) = (1,2)), the
s573 rung-2 gaming witness: same ratio `ev₁/ev₀` at every `a`, hence the same
`LatticeMassGap` at every `a`. "Defined" there means "a closed-form exp written as
a def", not "derived from an operator".
-/

namespace S920LGSCL2

open Real PhysProof.Constructive

/-! ## (A) the 2-D defined pair vs the s573 gaming witness -/

theorem transferEv1_closed_form (g : ℝ) (N : ℕ) (a : ℝ) :
    transferEv1 g N a = Real.exp (-(g ^ 2) * (N : ℝ) * a / 2) := rfl

theorem ratio_2D_eq_s573 (a : ℝ) :
    transferEv1 1 2 a / transferEv0 1 a = Real.exp (-(2 * a)) / Real.exp (-a) := by
  rw [transferEv0_eq_one, div_one, transferEv1_closed_form, ← Real.exp_sub]
  congr 1
  push_cast
  ring

theorem gap_2D_eq_s573 (a : ℝ) :
    LatticeMassGap (transferEv0 1 a) (transferEv1 1 2 a) a =
      LatticeMassGap (Real.exp (-a)) (Real.exp (-(2 * a))) a := by
  unfold LatticeMassGap
  rw [ratio_2D_eq_s573]

/-! ## (B) coupling fixed: the lattice-units rate is one number `C` -/

theorem fixed_all_spacings_false (C : ℝ) :
    ¬ ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → c ≤ C / a := by
  rintro ⟨c, hc, h⟩
  have hpos : 0 < |C| + 1 := by positivity
  have ha : 0 < (|C| + 1) / c := by positivity
  have h1 := h _ ha
  rw [div_div_eq_mul_div, le_div_iff₀ hpos] at h1
  nlinarith [le_abs_self C]

theorem fixed_bounded_spacings_iff (C a₀ : ℝ) (ha₀ : 0 < a₀) :
    (∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a ≤ a₀ → c ≤ C / a) ↔ 0 < C := by
  constructor
  · rintro ⟨c, hc, h⟩
    have h1 := h a₀ ha₀ le_rfl
    rw [le_div_iff₀ ha₀] at h1
    nlinarith
  · intro hC
    refine ⟨C / a₀, div_pos hC ha₀, fun a ha hle => ?_⟩
    exact div_le_div_of_nonneg_left hC.le ha hle

/-! ## (C) coupling existential -/

theorem existential_coupling_iff (m : ℝ → ℝ) :
    (∃ β : ℝ → ℝ, ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → c ≤ m (β a) / a) ↔
      ¬ BddAbove (Set.range m) := by
  constructor
  · rintro ⟨β, c, hc, h⟩ ⟨M, hM⟩
    have hpos : 0 < |M| + 1 := by positivity
    have ha : 0 < (|M| + 1) / c := by positivity
    have h1 := h _ ha
    rw [le_div_iff₀ ha] at h1
    have h2 : m (β ((|M| + 1) / c)) ≤ M := hM ⟨_, rfl⟩
    have h3 : c * ((|M| + 1) / c) = |M| + 1 := by field_simp
    rw [h3] at h1
    linarith [le_abs_self M]
  · intro hnb
    rw [not_bddAbove_iff] at hnb
    have hex : ∀ a : ℝ, ∃ b : ℝ, a < m b := by
      intro a
      obtain ⟨y, ⟨b, rfl⟩, hy⟩ := hnb a
      exact ⟨b, hy⟩
    choose β hβ using hex
    refine ⟨β, 1, one_pos, fun a ha => ?_⟩
    rw [le_div_iff₀ ha, one_mul]
    exact (hβ a).le

/-- non-vacuity, positive arm: a strong-coupling-shaped rate (`-log β`, unbounded as
`β → 0⁺`) satisfies the existential-coupling form. -/
theorem neg_log_unbounded : ¬ BddAbove (Set.range (fun b : ℝ => -Real.log b)) := by
  rw [not_bddAbove_iff]
  intro M
  refine ⟨M + 1, ⟨Real.exp (-(M + 1)), ?_⟩, by linarith⟩
  simp [Real.log_exp]

theorem existential_coupling_gamed :
    ∃ β : ℝ → ℝ, ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → c ≤ -Real.log (β a) / a :=
  (existential_coupling_iff (fun b : ℝ => -Real.log b)).mpr neg_log_unbounded

/-- non-vacuity, negative arm: a bounded rate cannot satisfy it. -/
theorem existential_coupling_bounded_fails :
    ¬ ∃ β : ℝ → ℝ, ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → c ≤ (fun _ : ℝ => (0 : ℝ)) (β a) / a := by
  intro h
  exact ((existential_coupling_iff (fun _ : ℝ => (0 : ℝ))).mp h)
    ⟨0, by rintro _ ⟨_, rfl⟩; exact le_rfl⟩

/-! ## (D) coupling and rate both defined: the statement separates inputs -/

/-- The honest shape: a DEFINED coupling-vs-spacing map `β` and a DEFINED
lattice-units rate `m`, near the continuum (`a < a₀`). -/
def HonestShape (m β : ℝ → ℝ) (a₀ : ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a < a₀ → c ≤ m (β a) / a

theorem honest_shape_holds :
    HonestShape (fun b => Real.exp (-b)) (fun a => Real.log a⁻¹) 1 := by
  refine ⟨1, one_pos, fun a ha _ => ?_⟩
  show 1 ≤ Real.exp (-Real.log a⁻¹) / a
  rw [Real.log_inv, neg_neg, Real.exp_log ha, div_self ha.ne']

theorem honest_shape_fails :
    ¬ HonestShape (fun b => Real.exp (-(2 * b))) (fun a => Real.log a⁻¹) 1 := by
  rintro ⟨c, hc, h⟩
  have key : ∀ a : ℝ, 0 < a → Real.exp (-(2 * Real.log a⁻¹)) / a = a := by
    intro a ha
    rw [Real.log_inv, mul_neg, neg_neg, two_mul, Real.exp_add, Real.exp_log ha]
    field_simp
  set a : ℝ := min (c / 2) (1 / 2) with ha_def
  have ha : 0 < a := lt_min (by linarith) (by norm_num)
  have ha1 : a < 1 := lt_of_le_of_lt (min_le_right _ _) (by norm_num)
  have hac : a ≤ c / 2 := min_le_left _ _
  have h1 := h a ha ha1
  simp only at h1
  rw [key a ha] at h1
  linarith

end S920LGSCL2

-- M1's measure takes no lattice spacing:
#check @PhysProof.WilsonGibbs.wilsonGibbs

-- every constant whose TYPE mentions the 2-D closed form (is any an eigen-relation?)
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let targets : List Name := [`PhysProof.Constructive.transferEigenvalue2D,
    `PhysProof.Constructive.transferEv0, `PhysProof.Constructive.transferEv1]
  let mut hits : Array Name := #[]
  for (n, ci) in env.constants.toList do
    let cs := ci.type.getUsedConstants
    if targets.any (fun t => cs.contains t) then
      hits := hits.push n
  logInfo m!"decls whose type mentions the 2-D closed-form eigenvalues: {hits}"

#print axioms S920LGSCL2.transferEv1_closed_form
#print axioms S920LGSCL2.ratio_2D_eq_s573
#print axioms S920LGSCL2.gap_2D_eq_s573
#print axioms S920LGSCL2.fixed_all_spacings_false
#print axioms S920LGSCL2.fixed_bounded_spacings_iff
#print axioms S920LGSCL2.existential_coupling_iff
#print axioms S920LGSCL2.neg_log_unbounded
#print axioms S920LGSCL2.existential_coupling_gamed
#print axioms S920LGSCL2.existential_coupling_bounded_fails
#print axioms S920LGSCL2.honest_shape_holds
#print axioms S920LGSCL2.honest_shape_fails
