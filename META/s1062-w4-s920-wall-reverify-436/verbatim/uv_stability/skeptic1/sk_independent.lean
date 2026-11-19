import PhysProof.Physics.QFT.Constructive.RenormalizationGroup

set_option autoImplicit false

/-! Skeptic 1 for the uv_stability verdict, independent probe.

This probe imports ONLY the module under test (not the s852 audit module and not the
first agent's probe), so nothing in it relies on their helper definitions.

* (S1) The theorem's signature is copied VERBATIM from RenormalizationGroup.lean:403-410 and
  proved with a different witness (a thirding map, not halving). The three binders are unused.
* (S2) Defeq in both directions: the live constant inhabits the verbatim type, and the
  verbatim proof inhabits `type_of% @uv_stability`.
* (S3) A meta check: the two constants' types are compared as `Expr`s (`equal` and
  `eqv`), their universe parameters are listed, and we test whether the live type
  mentions `Classical.choose`.
* (S4) The conclusion is proved with NO binders, so the result does not depend on
  whether the opaque package can be inhabited (a non-vacuity point).
* (S5) The `0 < g < g₀` window is slack: the inner existential is proved for g ≤ 0,
  using a witness different from the first agent's.
-/

namespace S920SK

open PhysProof.Constructive

/-- Thirding block-spin map (a different witness from the audit's halving). -/
noncomputable def thirdBS : BlockSpinTransformation 4 where
  blockFactor := 3
  blockFactor_pos := by norm_num
  effectiveCoupling := fun x => x / 3
  effectiveCoupling_pos := fun _ hx => by positivity

noncomputable def thirdSteps (g : ℝ) : ℕ → RGStep 4 := fun k =>
  { blocking := thirdBS
    coupling_in := g / 3 ^ k
    coupling_out := g / 3 ^ (k + 1)
    flow := by
      show g / 3 ^ (k + 1) = (g / 3 ^ k) / 3
      rw [pow_succ]; ring }

/-- (S4) The bare conclusion, with no binders at all. -/
theorem sk_concl :
    ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in := by
  refine ⟨1, one_pos, fun g hg _ => ⟨thirdSteps g, ?_, fun k => rfl, fun k => ?_⟩⟩
  · show g / 3 ^ 0 = g
    simp
  · show g / 3 ^ (k + 1) < g / 3 ^ k
    have hp : 0 < g / 3 ^ k := by positivity
    calc g / 3 ^ (k + 1) = (g / 3 ^ k) / 3 := by rw [pow_succ]; ring
      _ < g / 3 ^ k := by linarith

/-- (S1) VERBATIM signature from RenormalizationGroup.lean:403-410. -/
theorem sk_uv_verbatim (N : ℕ) (_hN : 2 ≤ N)
    (_bsp : BalabanStructuralPackage 4 N) :
    ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in :=
  sk_concl

/-- (S2a) The live constant has the verbatim type. -/
theorem sk_live_has_verbatim_type (N : ℕ) (hN : 2 ≤ N)
    (bsp : BalabanStructuralPackage 4 N) :
    ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in :=
  PhysProof.Constructive.uv_stability N hN bsp

/-- (S2b) The verbatim proof inhabits the live type, as elaborated by `type_of%`. -/
theorem sk_live_type_proved : type_of% @PhysProof.Constructive.uv_stability :=
  @sk_uv_verbatim

/-- (S5) The window is slack: the inner existential also holds for g ≤ 0, using a
different witness, the constant step map x ↦ x - 1 on nonpositives. On positives this
map would break positivity, so it uses `if`. -/
noncomputable def shiftBS : BlockSpinTransformation 4 where
  blockFactor := 1
  blockFactor_pos := Nat.one_pos
  effectiveCoupling := fun x => if 0 < x then x else x - 1
  effectiveCoupling_pos := fun x hx => by simp [hx]

theorem sk_inner_nonpos (g : ℝ) (hg : g ≤ 0) :
    ∃ (rg_steps : ℕ → RGStep 4),
      (rg_steps 0).coupling_in = g ∧
      (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
      ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in := by
  have hneg : ∀ k : ℕ, ¬ (0 < g - k) := fun k h => by
    have : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    linarith
  refine ⟨fun k =>
    { blocking := shiftBS
      coupling_in := g - k
      coupling_out := g - (k + 1)
      flow := by
        show g - ((k : ℝ) + 1) = if 0 < g - (k : ℝ) then g - (k : ℝ) else g - (k : ℝ) - 1
        rw [if_neg (hneg k)]; ring }, ?_, fun k => ?_, fun k => ?_⟩
  · show g - ((0 : ℕ) : ℝ) = g
    simp
  · show g - (((k + 1 : ℕ)) : ℝ) = g - ((k : ℝ) + 1)
    push_cast; ring
  · show g - ((k : ℝ) + 1) < g - (k : ℝ)
    linarith

end S920SK

open Lean Meta Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let some c1 := env.find? ``PhysProof.Constructive.uv_stability | throwError "no live"
  let some c2 := env.find? ``S920SK.sk_uv_verbatim | throwError "no verbatim"
  logInfo m!"Expr.equal (names+binders) live vs verbatim: {c1.type.equal c2.type}"
  logInfo m!"Expr.eqv (alpha) live vs verbatim: {c1.type.eqv c2.type}"
  logInfo m!"levelParams live={c1.levelParams} verbatim={c2.levelParams}"
  let consts := c1.type.getUsedConstants
  logInfo m!"constants in live type: {consts}"
  logInfo m!"live type mentions Classical.choose: {consts.contains ``Classical.choose}"

#check @PhysProof.Constructive.uv_stability

#print axioms S920SK.sk_concl
#print axioms S920SK.sk_uv_verbatim
#print axioms S920SK.sk_live_has_verbatim_type
#print axioms S920SK.sk_live_type_proved
#print axioms S920SK.sk_inner_nonpos
#print axioms PhysProof.Constructive.uv_stability
