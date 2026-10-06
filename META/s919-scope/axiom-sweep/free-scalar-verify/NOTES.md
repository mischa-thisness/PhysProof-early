# s919 axiom sweep: adversarial verification, free-scalar spectralCondition

Target: `PhysProof.freeScalarField_spectralCondition_axiom` (private axiom),
PhysProof/Physics/QFT/FreeField/ScalarField.lean:890.
Scout verdict under test: REFUTED (jointly). Scout probe: `META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean`.

**Result: CONFIRMED as a JOINT refutation, kernel-checked. Caveat: the attribution to
spectralCondition specifically is not unique. The same derivation refutes `_covariance_axiom`
and `_translations_generated_axiom` from the rest. See "Attribution" below.**

## What I checked

1. **Recompile, verbatim.** I copied the probe to `SpectralSignRecheck.lean` (`cmp` identical)
   and ran it with probe.sh: EXIT 0. `SpectralSignRecheck.out` matches the scout's `.out`
   line for line, apart from the file path in four linter warnings. The probe has no
   `sorry`, `admit` or `native_decide`.

2. **Stale-build check.** ScalarField.lean and FockSpace.lean are unmodified in git, and their
   oleans (2026-10-05) are newer than their sources. The same holds for StonesTheorem, BorelPVM,
   BorelSpectralMeasure, SpectralUniqueness, WightmanAxioms, PoincareGroup and
   UnboundedOperator/Basic. The only `.lean` files newer than the ScalarField olean are
   GaugeTransformation and KolmogorovComplexity, and neither is in the import closure.

3. **Independent exact-statement checks** (`SpectralCondAttribution.lean`, EXIT 0).
   - **V1.** I wrote fresh verbatim copies of the five statements: :819 vacuum_invariant,
     :883 jointSpectralMeasure, :890 spectralCondition, :1112 covariance and
     :1153 translations_generated. Each is checked by
     `example : type_of% @ax = ∀ m hm, Stmt m hm := rfl`.
   - **V2.** A MetaM check finds each private constant by suffix in the env (exactly one
     candidate each). It confirms each is an `axiomInfo`, and it checks that the stored type's
     body is alpha-equal (`Expr ==`) to the copy. Result: `structuralMatch=true` for all five.

4. **The negation of the exact statement, from the other axioms (V3).**
   `spectralCondition_stmt_refuted_by_rest : ¬ SpecCondStmt m hm`. Its closure is
   `[propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace, covariance,
   energyMomentumOp, jointSpectralMeasure, momentum_selfAdjoint, poincareRep,
   translations_generated, vacuum_invariant]`. `freeScalarField_spectralCondition_axiom` is
   absent. So every model of the other library axioms violates spectralCondition's exact
   statement.

5. **The hypothesis is not dead (V5).** A MetaM walk over the proof term of
   `free_scalar_spectral_sign_inconsistent` shows all ten binders occur in the body
   (`hspec: usedInProof=true`).

6. **The non-kernel axiom in the closure.** `bosonGramPerm_cons_laplace` (FockSpace.lean:784)
   was found PROVABLE_AS_STATED by the sibling verifier.
   - Evidence: `fock-boson-laplace-verify/BosonLaplaceIndependent.out`, EXIT 0.
     `bosonGramPerm_cons_laplace_v919` depends on `[propext, Classical.choice, Quot.sound]`,
     with a structural alpha-match to the axiom.
   - So it cannot be the source of the contradiction. Replacing it by that theorem leaves the
     hypothesis-form closure as the kernel three.

7. **Could the remaining axioms be inconsistent on their own?** If they were,
   spectralCondition would be irrelevant. Kernel cannot decide this; I checked it by hand.
   - `PoincareCover` multiplication `(a + Λ_A b, AB)` and `poincareActTestFn`
     `f(Λ⁻¹(x - a))` form a genuine left action. So mul + covariance + vacuum_invariant are
     compatible.
   - `massShellMeasure` = d³p/(2ω) is Lorentz-invariant.
   - In the scout's model Γ(u_Θ), with `(u(a,A)h)(p) = e^{-2πi⟨a,ι p⟩} h(φ_Λ p)` and
     `ι(φ_Λ p) = Λᵀ ι(p)`, I re-derived `(g·f)~ = u(g) f̃` for both the translation and the
     Lorentz parts (Λᵀ ∈ SO⁺(1,3)). So covariance holds, and u is unitary and a homomorphism.
   - I agree that Γ(u_Θ) satisfies every free-scalar axiom except spectralCondition: its
     translation generators have joint spectrum on the backward shell.

## Attribution: the defect is joint, not single

- **V4.** `covariance_stmt_refuted_by_rest : ¬ CovStmt m hm` has a closure that excludes
  `freeScalarField_covariance_axiom` but includes spectralCondition.
- **V4'.** `translations_stmt_refuted_by_rest` likewise excludes `_translations_generated_axiom`.
- So the kernel shows that {vacuum_invariant, covariance, translations_generated,
  jointSpectralMeasure, spectralCondition} cannot all hold. It does NOT single out
  spectralCondition.
- A model satisfying everything except covariance also exists: the physical positive-energy
  Γ(u_phys), where covariance fails against this `segalFieldFn`.
- spectralCondition's text is W3 verbatim and mentions only opaque constants. On its own it is
  satisfiable, e.g. P = 0 with the PVM at 0 ∈ `forwardLightCone`, since `0 ≤ 0` and
  `lorentzInner 0 0 = 0 ≤ 0`. I did not kernel-check this.
- The scout's own repair (evaluate `𝓕f` at `(-ω_p, p)` in `def massShellRestrictionFn`)
  changes the elaborated statement of `_covariance_axiom` (through `segalFieldFn`) and leaves
  `_spectralCondition_axiom`'s statement untouched.
- So the ledger should record a jointly-inconsistent family whose repair site is the
  `massShellRestrictionFn` sign used by covariance. It should not record "spectralCondition is
  false".

## Probe index (all compiled with probe.sh)
- `SpectralSignRecheck.lean` / `.out`: verbatim recompile, EXIT 0.
- `SpectralCondAttribution.lean` / `.out`: scout probe plus V1–V5, EXIT 0, no sorry/admit/native_decide.
  - It needs `set_option Elab.async false` for the V5 meta walk.
  - The file has no "Probe" substring in its name.
