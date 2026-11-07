import DensityEndToEnd
import DensityControls
import DensityCausalControl

/-! Integrator audit of the end-to-end theorem. Nothing here is an input to the chain.

* `free_scalar_not_hasMassGap_pin`: the statement, re-typed with full names and no `open`.
* A meta check that the re-typed statement and the compiled one are the same `Expr`, a kernel-level
  axiom collection through `Lean.collectAxioms`, and a walk of the used-constant closure that
  confirms the five leaves really are in it.
* `onePoint_hasMassGap`: `hasMassGap` holds on the one-point net at every positive rate, so the
  refutation is about the free net and not a predicate false for every theory.
* `tube_closure_proper`: the tube's real closure is a proper subset of the one-particle space, so
  density is not trivially true of every target.
* `tube_closure_discriminates`: that closure contains the remote box's vectors and omits a nearby
  time-shifted mode, whose support is outside the diamond (`DensityCausalControl`).
-/

noncomputable section

namespace PhysProof.DensityAudit

/-- The end-to-end statement, re-typed with full names. -/
theorem free_scalar_not_hasMassGap_pin :
    ∀ (m : ℝ) (hm : 0 < m) (Δ : ℝ),
      ¬ PhysProof.HKTheory.hasMassGap (PhysProof.FreeScalarVacuumAlgebraNet.theory m hm) Δ :=
  PhysProof.DensityRoute.free_scalar_not_hasMassGap

/-- `OneParticleTubeDensity` is what it says, unfolded by `rfl` to the repo's own vocabulary. -/
theorem oneParticleTubeDensity_unfolds (m : ℝ) (hm : 0 < m) :
    PhysProof.DensityProbe.OneParticleTubeDensity m hm =
      ∀ n : ℕ,
        PhysProof.FreeScalarLocalAlgebras.localizedOneParticle m hm
            (WithLp.ofLp ⁻¹' PhysProof.FreeScalarSeparatedCovarianceNonzero.separatedBox) ⊆
          closure (PhysProof.FreeScalarLocalAlgebras.localizedOneParticle m hm
            (WithLp.ofLp ⁻¹' PhysProof.FreeScalarFiniteTubeGeometry.tube ((n : ℝ) + 8))) :=
  rfl

open PhysProof

/-- The one-point net: every local algebra is `ℂ`. -/
def onePointNet : LocalAlgebraNet.{0, 0} where
  algebra := fun _ => ℂ
  inclusion := fun _ _ _ => StarAlgHom.id ℂ ℂ
  globalAlgebra := ℂ
  embed := fun _ => StarAlgHom.id ℂ ℂ
  embed_compatible := fun _ _ _ _ => rfl

/-- The one-point theory. -/
def onePointHK : HKTheory.{0, 0} where
  net := onePointNet
  locality := fun _ _ _ a b => mul_comm (G := ℂ) a b
  poincareAction := fun _ => StarAlgHom.id ℂ ℂ
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := ContinuousLinearMap.id ℂ ℂ
  vacuum_positive := fun (a : ℂ) => by
    change 0 ≤ (star a * a : ℂ).re
    have h : (star a * a : ℂ).re = a.re * a.re + a.im * a.im := by
      simp [Complex.mul_re]
    rw [h]
    nlinarith [mul_self_nonneg a.re, mul_self_nonneg a.im]
  vacuum_normalized := rfl
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

theorem onePoint_hasMassGap {Δ : ℝ} (hΔ : 0 < Δ) : onePointHK.hasMassGap Δ := by
  refine ⟨hΔ, 1, one_pos, fun O₁ O₂ a b _ d _ _ => ?_⟩
  have h0 : onePointHK.vacuum (onePointHK.net.embed O₁ a * onePointHK.net.embed O₂ b)
      - onePointHK.vacuum (onePointHK.net.embed O₁ a) * onePointHK.vacuum (onePointHK.net.embed O₂ b)
      = 0 := sub_self _
  rw [h0, norm_zero]
  positivity

/-- **The predicate separates theories.** The same predicate holds on the one-point net at every
positive rate and fails on the free net at every rate. -/
theorem hasMassGap_separates {Δ : ℝ} (hΔ : 0 < Δ) (m : ℝ) (hm : 0 < m) :
    onePointHK.hasMassGap Δ ∧ ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=
  ⟨onePoint_hasMassGap hΔ, DensityRoute.free_scalar_not_hasMassGap m hm Δ⟩

/-- **The tube closure is proper.** Some one-particle vector lies outside the closure of the tube's
real-test vectors, so `OneParticleTubeDensity` is not the trivial fact that this closure is
everything. -/
theorem tube_closure_proper (m : ℝ) (hm : 0 < m) (n : ℕ) :
    ∃ v : OneParticleSpace m hm,
      v ∉ closure (DensityProbe.shellVectors m hm (FreeScalarFiniteTubeGeometry.tubeSequence n)) := by
  obtain ⟨v, hv0, hv⟩ := DensityRoute.annihilator_control m hm n
  refine ⟨v, fun hmem => hv0 ?_⟩
  have hc : Continuous fun u : OneParticleSpace m hm =>
      (inner ℂ v u).re :=
    Complex.continuous_re.comp (continuous_const.inner continuous_id)
  have hclosed : IsClosed {u | (inner ℂ v u).re = 0} := isClosed_eq hc continuous_const
  have hzero : (inner ℂ v v).re = 0 := by
    refine closure_minimal ?_ hclosed hmem
    rintro _ ⟨g, hg, rfl⟩
    exact hv g hg
  have hnorm : (inner ℂ v v : ℂ).re = ‖v‖ ^ 2 := inner_self_eq_norm_sq (𝕜 := ℂ) v
  rw [hnorm] at hzero
  exact norm_eq_zero.mp (pow_eq_zero_iff (two_ne_zero) |>.mp hzero)

/-- **The tube closure discriminates.** It contains every real-test vector of the remote box and
omits a nearby time-shifted mode whose support lies outside the tube's diamond. -/
theorem tube_closure_discriminates (m : ℝ) (hm : 0 < m) :
    (∀ n : ℕ, DensityProbe.shellVectors m hm FreeScalarSeparatedCovarianceNonzero.separatedBox ⊆
        closure (DensityProbe.shellVectors m hm (FreeScalarFiniteTubeGeometry.tubeSequence n))) ∧
    ∃ a : ℝ, 0 < a ∧ a ≤ 1 ∧ ∀ n : ℕ,
      massShellRestriction m hm
          (poincareActTestFn (FreeScalarKleinGordonRegularization.spacetime (a, 0), (1 : SL2C))
            (FreeScalarLocalRealKleinGordon.modeTest m hm)) ∉
        closure (DensityProbe.shellVectors m hm (FreeScalarFiniteTubeGeometry.tubeSequence n)) :=
  ⟨DensityRoute.oneParticleTubeDensity m hm, DensityRoute.density_fails_for_shifted_mode m hm⟩

end PhysProof.DensityAudit

-- Same-`Expr` pin, axioms through `collectAxioms`, and the used-constant closure.
open Lean Elab Command Meta in
run_cmd do
  let env ← getEnv
  let a := ``PhysProof.DensityAudit.free_scalar_not_hasMassGap_pin
  let b := ``PhysProof.DensityRoute.free_scalar_not_hasMassGap
  let some ca := env.find? a | throwError "no {a}"
  let some cb := env.find? b | throwError "no {b}"
  logInfo m!"pin: types are the same Expr = {ca.type == cb.type}; compiled is a theorem = {cb.isTheorem}"
  let ax ← liftCoreM (collectAxioms b)
  logInfo m!"collectAxioms {b} = {ax.toList}"
  -- used-constant closure of the theorem (type and value)
  let mut seen : NameSet := {}
  let mut stack : List Name := [b]
  while !stack.isEmpty do
    let n := stack.head!
    stack := stack.tail!
    if seen.contains n then continue
    seen := seen.insert n
    if let some c := env.find? n then
      for u in c.getUsedConstantsAsSet.toList do
        if !seen.contains u then stack := u :: stack
  let names := seen.toList
  let phys := names.filter (fun n => (`PhysProof).isPrefixOf n)
  logInfo m!"closure: {names.length} constants, {phys.length} under PhysProof"
  let required : List Name :=
    [``PhysProof.DensityRoute.regularizedCoefficient_transmutation,
     ``PhysProof.DensityRoute.gaussian_decay_of_cylinder,
     ``PhysProof.DensityRoute.closedBall_integral_eq_zero_of_gaussian_decay,
     ``PhysProof.DensityRoute.eq_zero_of_exp_moments,
     ``PhysProof.DensityRoute.eq_zero_of_local,
     ``PhysProof.DensityRoute.oneParticleTubeDensity,
     ``PhysProof.DensityProbe.not_hasMassGap_of_oneParticleTubeDensity,
     ``PhysProof.FreeScalarLocalRealKleinGordon.finite_tube_closure_criterion,
     ``PhysProof.HKTheory.hasMassGap,
     ``PhysProof.FreeScalarVacuumAlgebraNet.theory]
  for r in required do
    logInfo m!"in closure {r} = {seen.contains r}"
  logInfo m!"sorryAx in closure = {seen.contains ``sorryAx}"
  -- which PhysProof modules the closure draws on
  let mut mods : NameSet := {}
  for n in phys do
    if let some i := env.getModuleIdxFor? n then
      mods := mods.insert (env.header.moduleNames[i.toNat]!)
  logInfo m!"modules touched by the closure: {mods.toList.length}"
  logInfo m!"{mods.toList}"
  -- import closure, for the receipt
  let allMods := env.header.moduleNames.toList
  let physMods := allMods.filter (fun n => (`PhysProof).isPrefixOf n)
  logInfo m!"import closure: {allMods.length} modules, {physMods.length} under PhysProof"
  IO.FS.writeFile "notes/integrator/phys-import-closure.txt"
    (String.intercalate "\n" (physMods.map toString) ++ "\n")
  IO.FS.writeFile "notes/integrator/phys-used-modules.txt"
    (String.intercalate "\n" (mods.toList.map toString) ++ "\n")

#print axioms PhysProof.DensityAudit.free_scalar_not_hasMassGap_pin
#print axioms PhysProof.DensityAudit.oneParticleTubeDensity_unfolds
#print axioms PhysProof.DensityAudit.onePoint_hasMassGap
#print axioms PhysProof.DensityAudit.hasMassGap_separates
#print axioms PhysProof.DensityAudit.tube_closure_proper
#print axioms PhysProof.DensityAudit.tube_closure_discriminates
#check @PhysProof.HKTheory.hasMassGap
#print PhysProof.HKTheory.hasMassGap
#print PhysProof.DensityProbe.OneParticleTubeDensity
#print PhysProof.DensityProbe.shellVectors
#print PhysProof.FreeScalarLocalAlgebras.localizedOneParticle
#print PhysProof.FreeScalarFiniteTubeGeometry.tubeSequence
#print PhysProof.FreeScalarFiniteTubeGeometry.tube
#print PhysProof.FreeScalarSeparatedCovarianceNonzero.separatedBox
