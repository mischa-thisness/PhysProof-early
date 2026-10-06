# s919 axiom sweep -- lie-gut-verify (adversarial check of the lie-gut scout)

Probes are compiled with `bash META/s919-scope/axiom-sweep/probe.sh <file>`. Each probe's output sits beside it as `<File>.out`.

## compact_simple_classification (PhysProof/Algebra/LieGroup/CompactSimple.lean:850) -- scout verdict DEGENERATE_TRUE: CONFIRMED

Probe: `META/s919-scope/axiom-sweep/lie-gut-verify/ClassificationAdversarial.lean`. It compiles with rc=0 in about 4 s. It is a copy of the scout's
`lie-gut/ClassificationRecheck.lean` with the namespace renamed, plus independent checks. It contains no sorry, admit or native_decide.
The CompactSimple.olean (2026-09-19) is newer than the source (2026-08-07, clean in git). The `#print` output from the olean matches the source text.

- `#print PhysProof.HasDynkinType` (from the olean): the body is `∃ Φ, Φ.IsIrreducible ∧ Φ.roots.card = τ.dim - τ.rank`.
  G and the `CompactSimpleLieGroup` instance are bound but never used.
- `csc_exact : type_of% @PhysProof.compact_simple_classification.{u}` holds at an ARBITRARY universe u, not only `.{0}`.
  Its axioms are the kernel three only: [propext, Classical.choice, Quot.sound].
- `csc_core`: a closed term with no group in scope, `∃ τ Φ, Φ.IsIrreducible ∧ card = dim - rank`, witnessed by A₁ in ℝ¹.
  `csc_from_core := fun _ _ _ _ => csc_core` has the axiom's exact type. Axioms: kernel three only.
- `hasDynkinType_G_independent (G : Type u) (H : Type v) : HasDynkinType G τ ↔ HasDynkinType H τ := Iff.rfl` (kernel three).
- `hasDynkinType_ignores_instance`: any two `CompactSimpleLieGroup G` instance terms give the same predicate, by `Iff.rfl`.
- `lieDim_G_independent : lieDim G = lieDim H := rfl` across universes. Its closure is the kernel three plus
  `compact_simple_classification`, which is expected because `lieDim` is defined through that axiom.

Attempts to refute the scout's claim all failed:
- Universe: the proof holds at a universe variable.
- Instances and implicit arguments: the check is `type_of%` against the axiom constant itself.
- Weaker conclusion: the conclusion is the same `∃ τ, HasDynkinType G τ`.
- Hidden axioms: only the kernel three appear.
- Degeneracy: shown by `Iff.rfl` / `rfl`. The statement says nothing about G, contrary to its name and docstring. The source's own s647 scope caveat (lines 838-844) also concedes this.

The verdict is DEGENERATE_TRUE.

## Adversarial verify: PhysProof.instT2SpaceG₂ (Algebra/LieGroup/SOConnectivity.lean:3264) -- scout verdict PROVABLE_AS_STATED (redundant)
Result: CONFIRMED (as "redundant given the sibling axiom", not axiom-free).
- Scout probe recopied as `lie-gut-verify/T2G2ExceptionalCopy.lean` (namespace renamed S919LieGutV),
  recompiled with probe.sh, rc=0, output `T2G2ExceptionalCopy.out` identical in axiom closures to the scout's .out.
- Independent check `lie-gut-verify/T2G2IndependentCheck.lean` (rc=0, output `.out`), no sorry/admit/native_decide:
  - class `CompactSimpleLieGroup (G) [TopologicalSpace G] [Group G]` (CompactSimple.lean:245) has NO T2Space binder;
    `t2 : T2Space G` is a field. pp.explicit: axiom type `@T2Space G₂ instTopologicalSpaceG₂`;
    sibling type `@CompactSimpleLieGroup G₂ instTopologicalSpaceG₂ instGroupG₂` (no T2 instance mentioned).
  - (A) fully explicit term `@CompactSimpleLieGroup.t2 G₂ instTopologicalSpaceG₂ instGroupG₂ instCompactSimpleLieGroupG₂`
    (no instance synthesis); (B) the explicit statement is inhabited by `@instT2SpaceG₂` (copy pinned);
    (C) `type_of%` check; (D) run_cmd: syntactic `Expr ==` of the axiom's type and the theorem's type = true,
    both levelParams [] ; (E) same proof with `attribute [-instance] instT2SpaceG₂` -- still closes.
  - #print axioms (A),(E): propext, Classical.choice, Quot.sound, G₂, instTopologicalSpaceG₂, instGroupG₂,
    instCompactSimpleLieGroupG₂. NOT instT2SpaceG₂, no sorryAx.
  - (F) `t2_not_free` (kernel three): indiscrete Bool is not T2, so T2Space G₂ is not derivable from the carrier +
    topology axioms alone; the sibling `instCompactSimpleLieGroupG₂` is essential. The verdict means
    "redundant given the sibling", not "provable from nothing". Retirement: `instance : T2Space G₂ :=
    CompactSimpleLieGroup.t2` placed after the sibling (Prop, so proof-irrelevant for every downstream use).
- Oleans for SOConnectivity / CompactSimple are newer than their (unmodified) sources.

## Verification: `PhysProof.inclPS_Spin10` (Physics/GUT/Spin10Model.lean:226) -- scout verdict DEGENERATE_TRUE: CONFIRMED

Probe: `META/s919-scope/axiom-sweep/lie-gut-verify/Spin10InclPSVerify.lean` (rc=0, output in `Spin10InclPSVerify.out`).
Part A is the scout's `lie-gut/Spin10Model.lean`, copied verbatim (namespace renamed `S919LieGutVerify`). It recompiles.
No sorry/admit/native_decide in either file (grep), and the build printed no `declaration uses sorry` warning.

Independent checks (Part B):
- (B1) A verbatim copy of the source line: `example : PatiSalamGroup →* Spin10 := @PhysProof.inclPS_Spin10`, plus
  `InclPSStatement = type_of% @inclPS_Spin10 := rfl`.
- (B5) The pp.explicit elaborated type is `@MonoidHom PatiSalamGroup Spin10 (..instGroupPatiSalamGroup) (..instGroupSpin10)`.
  It has no universe parameters, no implicit binders and no hidden hypotheses.
- (B2) `example : type_of% @inclPS_Spin10 := (1 : PatiSalamGroup →* Spin10)` and `inclPS_type_inhabited : Nonempty (type_of% ..)`
  both compile. Closure: `PhysProof.Spin10` and `PhysProof.Spin10.instGroup` plus the kernel three. Both are needed just to
  state the type. `inclPS_Spin10` itself is not in the closure.
- (B3) `inclPS_trivial x = 1 := rfl`, so the inhabitant is literally the constant map.
- (B4) `psNontrivialElt_ne_one` takes `(1, -1, 1) ∈ SU4 × SU2 × SU2` and shows it is not 1. Closure is the kernel three.
  From this, `inclPS_trivial_not_injective` follows. So the bare `→*` type is inhabited by a non-embedding, and the
  name and docstring ("embedding", "PS/Z₂ ↪ Spin(10)") are not expressed by the statement. The degeneracy claim stands.

Caveats found (none overturns the verdict):
- The scout's summary says "no injectivity". Injectivity is NOT the right strengthening, though. The Lean domain is the
  unquotiented `PatiSalamGroup := SU4 × SU2 × SU2` (PatiSalam.lean:146), not PS/Z₂. The real map Spin(6)×Spin(4) → Spin(10)
  has kernel Z₂ = {1, (-I₄,-I₂,-I₂)}, and the axiom's own docstring says "the Z₂ kernel is quotiented out". An honest
  strengthening is `ker = {1, (-1,-1,-1)}`, or a domain of PS/Z₂ with injectivity. Adding `Injective` with this domain
  would be false for the real Spin(10). It would still be consistent with the opaque `Spin10` (e.g. model SU(8) with a
  block-diagonal embedding).
- Retirement coupling. `baez_huerta_commutative_axiom` (:268) consumes `inclPS_Spin10` as data. Replacing it alone with
  `def := 1` would make BH say `inclSU5_Spin10.comp inclSM = 1`. That is still consistent (scout's `so3_model`), but
  BH and the `grand_unified_proof_spin10` conjunct 1 (Targets/GrandUnification.lean:411, :675) would then be trivially
  true, with no Baez-Huerta content. Retire the incl axioms, BH and the capstone conjunct together.

## Verification: `PhysProof.inclSU5_Spin10` (Physics/GUT/Spin10Model.lean:214) -- scout verdict DEGENERATE_TRUE: CONFIRMED

Probes:
- `META/s919-scope/axiom-sweep/lie-gut-verify/Spin10ModelRecompile.lean` is a byte-identical copy of the scout's
  `lie-gut/Spin10Model.lean` (checked with `diff`). Recompiled with probe.sh: rc=0. The `#print axioms` closures in
  `Spin10ModelRecompile.out` match the scout's `.out` line for line.
- `META/s919-scope/axiom-sweep/lie-gut-verify/InclSU5IndependentCheck.lean` holds the independent checks: rc=0, output in
  `InclSU5IndependentCheck.out`, no errors or warnings. It contains no sorry, admit tactic or native_decide; the only grep
  hits for "admit" are the word "admits" in a docstring and in a theorem name.

Independent checks:
- (a) The pp.explicit elaborated type is `@MonoidHom SU5 Spin10 (MulOneClass.toMulOne (Submonoid.toMulOneClass ...
  Matrix.specialUnitaryGroup (Fin 5) ℂ)) (MulOneClass.toMulOne (... instGroupSpin10))`. It has no binders, no universe
  parameters and no hypotheses. `SU5` is `abbrev SU5 := Matrix.specialUnitaryGroup (Fin 5) ℂ` (GeorgiGlashow.lean:158),
  which is genuine SU(5), not an axiom.
- (b) Verbatim source copy checked against the original: `example : SU5 →* Spin10 := @PhysProof.inclSU5_Spin10`.
- (c)/(d) `trivialInclSU5 : SU5 →* Spin10 := 1`. Two checks pass:
  `type_of% @inclSU5_Spin10 = type_of% @trivialInclSU5 := by with_reducible rfl` (the instances agree at REDUCIBLE
  transparency), and `example : type_of% @inclSU5_Spin10 := trivialInclSU5`. `trivialInclSU5_apply : trivialInclSU5 g = 1 := rfl`.
- (e) `negPairSU5 := diag(-1,-1,1,1,1) ∈ SU(5)` and `negPairSU5_ne_one`. Closure: kernel three only.
  From these, `trivialInclSU5_not_injective`, and then
  `inclSU5_type_admits_non_embedding : ∃ f : type_of% @inclSU5_Spin10, ¬ Function.Injective f`.
  So the exact type is inhabited by a non-embedding, and the "↪"/"embedding" in the name and docstring is not stated.
- #print axioms for trivialInclSU5, inclSU5_type_nonempty, trivialInclSU5_not_injective and
  inclSU5_type_admits_non_embedding: [propext, Classical.choice, Quot.sound, PhysProof.Spin10, PhysProof.Spin10.instGroup].
  `inclSU5_Spin10` is not in the closure and sorryAx is absent. The two Spin10 axioms are the statement's own vocabulary:
  the type `SU5 →* Spin10` cannot be formed without them. So they do not weaken the verdict.
- Grep of the repo: no injectivity or kernel statement about `inclSU5_Spin10` exists anywhere. The only consumers are
  `baez_huerta_commutative_axiom` (:268) and conjunct 1 of `grand_unified_proof_spin10` and its `_unconditional`
  (Targets/GrandUnification.lean:411, :675).

Attempts to refute the scout's claim, all failed:
- Instances: they match at reducible transparency.
- Universes: there are none.
- Implicit arguments: there are none.
- Hidden axioms: only the Spin10 vocabulary appears.
- Degeneracy: the non-embedding inhabitant was kernel-checked.

Notes:
- Unlike `inclPS_Spin10`, injectivity IS the right strengthening here. The domain is genuine SU(5). The real map is
  SU(5) ⊂ U(5) ⊂ SO(10), lifted through the double cover, which is injective (π ∘ lift = the injective inclusion).
  So `Function.Injective inclSU5_Spin10` could be added honestly. With the opaque `Spin10` it would only be
  CONSISTENT_BY_CONSTRUCTION: the SO(3) model fails, because SU(5) contains (Z/2)^4 while SO(3) does not, so a model
  needs a larger carrier.
- Retirement coupling, the same as for inclPS: replacing this axiom with `def := 1` makes BH (:268) and the capstone
  conjunct 1 trivially true. Retire these three together.
- On the category: DEGENERATE_TRUE and CONSISTENT_BY_CONSTRUCTION both describe a data axiom whose type is inhabited.
  DEGENERATE_TRUE is the better fit, because the axiom's type is inhabited outright by `1`, and only because the name's
  promised injectivity was left out.

## Adversarial verification: `PhysProof.instT2SpaceE₈` (Algebra/LieGroup/SOConnectivity.lean:3296), scout verdict PROVABLE_AS_STATED

Outcome: CONFIRMED, with a caveat about the axiom closure.
- I copied the scout probe to `T2E8ExceptionalCopy.lean` (namespace renamed) and recompiled it: rc=0. Output is in `T2E8ExceptionalCopy.out`. Its
  `example : type_of% @instT2SpaceE₈ := instT2SpaceE₈_from_cslg` compiles.
- My independent probe is `T2E8Adversarial.lean` (rc=0, output in `T2E8Adversarial.out`). Neither file contains sorry, admit or native_decide.
  - A verbatim copy `@T2Space E₈ instTopologicalSpaceE₈` is inhabited by `@instT2SpaceE₈`. `type_of% @instT2SpaceE₈ = <copy>` holds by `rfl`.
  - The proof is `@CompactSimpleLieGroup.t2 E₈ instTopologicalSpaceE₈ instGroupE₈ instCompactSimpleLieGroupE₈`. Every argument is explicit.
    `t2` is a class FIELD (CompactSimple.lean:252), not a `[T2Space G]` parameter, so the class type cannot carry a T2 instance.
  - Meta check: the used constants of the CSLG-E₈ axiom's type are exactly [CompactSimpleLieGroup, E₈, instTopologicalSpaceE₈, instGroupE₈].
    Those of the proof term are [CompactSimpleLieGroup.t2, E₈, instTopologicalSpaceE₈, instGroupE₈, instCompactSimpleLieGroupE₈].
    Neither list contains instT2SpaceE₈, so the proof does not reach the axiom through elaboration.
  - `#print axioms t2E8_of_cslg_explicit` gives the kernel three plus E₈, instTopologicalSpaceE₈, instGroupE₈ and instCompactSimpleLieGroupE₈.
    instT2SpaceE₈ is NOT in that list.
- Caveat: the axiom is redundant only GIVEN the sibling axiom instCompactSimpleLieGroupE₈; the proof is not axiom-free.
  The statement itself mentions the axioms E₈ and instTopologicalSpaceE₈, so no proof of it can be axiom-free.
  `general_t2_false` (kernel three) shows that "every type with a topology and a group is T2" is false
  (counterexample: Multiplicative (ZMod 2) with the indiscrete topology).
  So without the CSLG axiom, the carrier, topology and group axioms do not determine T2Space E₈.
  That last step is a model argument made outside the kernel.
- Retirement: replace the axiom at :3296 with `instance : T2Space E₈ := instCompactSimpleLieGroupE₈.t2`, placed AFTER :3304.
  The axiom currently precedes the CSLG axiom. The CSLG field is not registered as an instance in CompactSimple.lean.
  No other file in PhysProof/ references instT2SpaceE₈ by name.
  This removes a redundant axiom but does not weaken the axiom set logically.
