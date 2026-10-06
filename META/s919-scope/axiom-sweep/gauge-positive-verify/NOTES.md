# s919 adversarial verification: gaugeElement_inv_continuous_axiom (REFUTED claim)

Axiom: `PhysProof.gaugeElement_inv_continuous_axiom` (private).
Location: GaugeTransformation.lean:216 at 7b81e84b5. It is at :227 at HEAD 5ae63f88b and in the
working tree, which is clean against HEAD for Geometry/FiberBundle/. The statement text is
byte-identical between 7b81e84b5 and the working tree. The oleans (16:04) postdate the source edit (16:04:11).

Elaborated type (`#check` with pp.privateNames):
  ∀ {G : Type u_1} [Group G] [TopologicalSpace G] [IsTopologicalGroup G] {P : Type u_2} {M : Type u_3}
    [TopologicalSpace P] [MulAction G P] [TopologicalSpace M] {PB : PrincipalBundle G P M}
    (f : GaugeTransformation PB), Continuous fun p => (f.gaugeElement p)⁻¹ • p

## Verdict: CONFIRMED REFUTED

1. GaugeInvRefuteCopy.lean is the orchestrator's probe, unchanged apart from the namespace rename and
   `set_option autoImplicit false`. A diff against the original shows nothing else. It compiles.
   - live `..._yields_false`: [propext, Classical.choice, Quot.sound, PhysProof.gaugeElement_inv_continuous_axiom✝]
   - `rmul_σ_not_continuous` and `f` use only the kernel three.
2. GaugeInvIndependentCheck.lean is an independent check, and it compiles.
   (A) The verbatim, universe-polymorphic copy `AxiomStatement` is checked against the original: the
       original implies the copy, and the copy is rfl-equal at universe 0 to the axiom's binder list. The
       `type_of%` of the axiom at the counter-model is rfl-equal to the expected Continuous statement.
   (B) `axiomStatement_false` takes the copy as a hypothesis and derives False using only the kernel three.
   (C) `axiom_direct_false` applies the axiom directly, not through `inv'`, with every instance argument
       spelled out. Its closure is the kernel three plus
       `_private.PhysProof.Geometry.FiberBundle.GaugeTransformation.0.PhysProof.gaugeElement_inv_continuous_axiom`.
   (D) `(inv' cexGauge).continuous_toFun = gaugeElement_inv_continuous_axiom cexGauge` holds by rfl.
   (E) Every instance binder is synthesized on the counter-model, and the `IsTopologicalGroup` instance is
       `topologicalGroup_of_discreteTopology`. The topology on CexG is rfl-equal to ⊥. The CexP topology is
       neither discrete nor indiscrete (`singleton_one_not_open`), and `intTranslations` is open.
   - The in-tree `gaugeElement_inv_continuous_hypothesis_yields_false` uses only the kernel three. The
     in-tree live form uses the kernel three plus the axiom. No other project axiom appears in any closure.
3. The mathematics was checked by hand. G = Perm ℚ is discrete, so the action is continuous iff each left
   translation is continuous, which holds because left multiplication commutes with right multiplication
   by Htr. Next, σ h σ⁻¹ = x + 2n stays in Htr, so f(p) = pσ⁻¹ is continuous. The gauge element is
   pσ⁻¹p⁻¹, so the inverse map sends p to pσ. Finally, σ⁻¹τσ = x + 1/2 is not in Htr, so pσ is
   discontinuous.
4. The probes contain no sorry, admit, native_decide or local axioms (grep returned rc=1).

## Attempts to break the claim (all failed)
- I looked for an instance binder the counter-model does not satisfy. All seven synthesize.
  PrincipalBundle has no further fields (no local triviality and no division continuity), so the
  counter-model is a legitimate instance of it.
- I checked whether the False theorem actually uses the axiom under test. It does: the closure
  contains it, and the direct application (C) works without `inv'`.
- I compared the copied statement with the original. The two are mutually checked, and the hypothesis
  form is at Type, which is an instance of the universe-polymorphic axiom.

## Scout's positive side (secondary), re-run
GaugeLocallyTrivialInverseCopy.lean is an unchanged copy of the scout's file, and it compiles. Every
listed theorem uses only the kernel three. `HasContinuousDivision`
(∃ δ, ContinuousOn δ fibre-product ∧ δ(p,q)•p = q) is a genuine hypothesis that the counter-model fails.
The repaired statement adds exactly that hypothesis.

Minor correction to the scout's note: line 216 is the 7b81e84b5 numbering, and current HEAD (5ae63f88b)
already has the axiom at :227. The scout's labels are consistent with this; the task text's ":216 HEAD"
is the pre-commit numbering.
