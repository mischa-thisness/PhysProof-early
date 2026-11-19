# s1062: the operator-level CPT conclusion does not fix how Θ acts on fields

**Task:** `claude-cpt-conclusion-field-silence-2026-11-16` (session 1062, Claude Code worker
(Opus 5.5)).
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), specifically the CPT chain
that item RQ-5 (`s919-restate-forward-tube`, `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`)
feeds, and the s919 verdict UNDETERMINED on `wightman_reconstruction_antiunitary_axiom`
(`META/s919-scope/axiom-sweep/DIGEST.md:604-610`).
**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Nothing is retired
or relabelled. Root import: none.

## The question

Four in-tree declarations end in the same operator-level CPT conclusion, for a Wightman theory
`qft` on `H` with vacuum `Ω` and common domain `D`:

```
∃ Θ : CPTOperator H,  Θ Ω = Ω  ∧  Θ D ⊆ D  ∧  ∀ a, ∀ v ∈ D, Θ (U(a,1) v) = U(-a,1) (Θ v)
```

* `wightman_reconstruction_antiunitary_axiom` (`CPTTheorem.lean:1294`) concludes
  `WightmanReconstructionAntiunitaryProperty qft` (`:1218`), which is `JostPointReflectionProperty qft`
  and this existential;
* `jost_cpt_theorem` (`:1549`) and `cpt_theorem_unconditional` (`:1640`) conclude exactly this
  existential;
* `cpt_implies_equal_masses_unconditional` (`:1766`) keeps the third conjunct only.

The physical CPT theorem (Streater–Wightman Thm 4-3) also says how `Θ` acts on fields:
`Θ φ(f) Θ⁻¹ = φ(f_CPT)`, which for a real scalar test function is `f_CPT = f ∘ (-·)`. The
`cpt_theorem` docstring (`CPTTheorem.lean:347-349`) already says this field law "is NOT part of
this statement", and the s919 sweep (`DIGEST.md:605`) says by inspection that "no field
operator appears". Neither showed whether the three conjuncts nevertheless force the field law.
This directory shows, kernel-checked, that they do not: at the repo's free scalar field the
conclusion is met by operators that obey no scalar test-function field law.

## What is proved (all sorry-free; `#print axioms` = propext, Classical.choice, Quot.sound)

Two modules (namespaces `PhysProof.S1062CPT`, 47 declarations, and
`PhysProof.S1062CPT.FreeField`, 35 declarations). Every declaration in both files carries an
`assert_pure_kernel` guard and a `#print axioms` line; both files import
`PhysProof.Util.AssertPureKernel`, not `AxiomCarriers` or `AssertNativeCount`. The only other
`#print axioms` line is a comparison print of the in-tree `jost_cpt_theorem`, whose closure
names `wightman_forward_tube_analyticity_axiom` and `wightman_reconstruction_antiunitary_axiom`.

### `CPTPhaseFamily.lean`: generic, any `WightmanTheory`

| Declaration | Statement (informal) |
|---|---|
| `vacPhase Ω u` | `V_u = P_Ω + u (1 - P_Ω)`, `P_Ω v = ⟪Ω, v⟫ Ω`; `vacPhase_exp` is the target's `V_α = P_Ω + e^{iα}(1 - P_Ω)`. |
| `twist Θ Ω hΩ hΘΩ u` | For `⟪Ω, Ω⟫ = 1`, `Θ Ω = Ω` and `u` on the unit circle, `Θ ∘ V_u` is a `CPTOperator` (antilinear, antiunitary, involutive). Hinge: `Θ V_u Θ = V_ū` (`cpt_conj_vacPhase`), so `(Θ V_u)² = V_{ū u} = 1`. |
| `CPTConclusion qft Θ` | The three conjuncts above. `property_iff`, `jost_cpt_theorem_shape`, `cpt_theorem_unconditional_shape`, `cpt_implies_equal_masses_unconditional_shape` and `antiunitary_axiom_shape` check by `rfl` that it is literally the in-tree conclusion (no use of the axiom-backed proofs). |
| **`twist_conclusion`** (target 1) | For every `qft`, every `Θ` with `CPTConclusion qft Θ` and every `u` on the circle, `Θ ∘ V_u` meets `CPTConclusion qft`. `V_u` fixes `Ω`, keeps `D` and commutes with every unitary `U(g)` that fixes `Ω` (`vacPhase_comm`). |
| **`qftTwist_injective`**, `qftTwist_exp_injOn` (target 2) | In a nontrivial theory (`qft.isNontrivial`) the maps `Θ ∘ V_u` are pairwise distinct; `α ↦ Θ ∘ V_{e^{iα}}` is injective on `[0, 2π)`. `twist_injective` needs only a nonzero vector orthogonal to `Ω`. |
| `property_circle_injective` | From any witness `h` of `WightmanReconstructionAntiunitaryProperty qft` (assumed, not derived), a nontrivial theory has an injective circle of `CPTConclusion` operators through `h`'s own operator. The hypothesis is met at `freeScalarField` (`free_property_circle_injective`). |
| `FieldLaw qft Θ hdom θ` | The scalar field law `Θ (φ_α(f) x) = φ_α(θ f) (Θ x)` for all `α`, real `f` and `x ∈ D`. |
| `twist_fieldLaw_iff` | If `Θ` meets the conclusion and `FieldLaw θ`, and some `φ_α(θ f) Ω` is not a multiple of `Ω`, then `Θ ∘ V_u` meets `FieldLaw θ` iff `u = 1`. |
| `conclusion_not_entails_fieldLaw_of_witness` | In a nontrivial theory where SOME operator meets the conclusion and `FieldLaw θ` for an involutive `θ`, not every operator meeting the conclusion meets `FieldLaw θ`. |

### `FreeFieldPhaseFlip.lean`: the repo's `freeScalarField m hm` (`m > 0`)

`Θ = FreeScalarCPT.operator m hm` is the in-tree mass-shell Fock antiunitary
(`FreeScalarCPTWitness.lean:31`); in-tree, it meets the conclusion and the field law for
`reflect f = f ∘ (-·)` (`FreeScalarCPTWightman.lean:115`, `cpt_field`). `Θ_u = Θ ∘ V_u`.

| Declaration | Statement (informal) |
|---|---|
| `free_conclusion`, `free_fieldLaw` | The in-tree `Θ` meets `CPTConclusion` and `FieldLaw reflect` (so the field law is satisfiable here). |
| `freeTwist_conclusion`, `freeTwist_injective` | Targets 1 and 2 at the free field. |
| `freeTwist_poincare` | Each `Θ_u` also meets the full reversal law `Θ_u U(a, A) = U(-a, A) Θ_u` on all of `H`, for every element of the Poincaré cover. Even this stronger covariance leaves `u` free. |
| `freeTwist_onePt` | For EVERY real `f` and every `u`: `Θ_u (φ(f) Ω) = ū φ(reflect f) Ω`, where `φ(f) Ω = a†(f̂|shell) Ω` (`onePt_eq_creation`) is orthogonal to `Ω`. |
| **`flip_onePt`**, `flip_ne_of_ne_zero` (target 3) | For every `f`: `Θ_π (φ(f) Ω) = -φ(reflect f) Ω`; whenever `φ(reflect f) Ω ≠ 0` this differs from `φ(reflect f) Ω`. |
| **`flip_reverses_field`** (target 3) | SOME real `f` has `φ(f) Ω ≠ 0`, `⟪Ω, φ(f) Ω⟫ = 0`, `φ(reflect f) Ω ≠ 0`, `Θ (φ(f) Ω) = φ(reflect f) Ω` and `Θ_π (φ(f) Ω) = -φ(reflect f) Ω ≠ φ(reflect f) Ω`. |
| `freeTwist_fieldLaw_iff`, `conclusion_not_entails_fieldLaw` | `Θ_u` meets `FieldLaw reflect` iff `u = 1`; so the conclusion at `freeScalarField` does not entail the field law for `reflect`. |
| **`freeTwist_no_fieldLaw`** | For `u ≠ 1` there is NO map `θ' : SchwartzSpace4 → SchwartzSpace4` with `FieldLaw θ'` for `Θ_u`. The law at `Ω` forces `(θ' f)^|shell = ū (reflect f)^|shell`; the law at `φ(f) Ω`, projected on the two-particle vector `W = a†(F) a†(F) Ω` (`two_particle_projection`), forces `ū = ū²`. |
| `freeTwist_has_fieldLaw_iff`, `flip_no_fieldLaw`, `conclusion_not_entails_any_fieldLaw` | `Θ_u` meets some field law iff `u = 1`; `Θ_π` meets none (in particular not `θ' f = -reflect f`); the conclusion does not even entail that `Θ` implements SOME test-function map. |
| `free_forwardTube`, `free_antiunitaryProperty`, `free_property_circle_injective` | `WightmanReconstructionAntiunitaryProperty (freeScalarField m hm)` holds without the antiunitary axiom (positive control; see Controls), and `property_circle_injective` applies at this theory. |

## Controls

Kernel-checked negations (theorems in the two modules, pure kernel):

* `line_twist_not_injective`: on `H = ℂ`, `Ω = 1`, `Θ` = conjugation, every `V_u` is the
  identity and the twists coincide. The orthogonal-vector hypothesis of `twist_injective` is
  load-bearing.
* `no_cpt_with_nonunit_phase`: for `‖u‖ ≠ 1` (and a nonzero vector orthogonal to `Ω`) no
  `CPTOperator` has the map `Θ ∘ V_u`. The family is a circle, not the punctured plane.
* `conclusion_not_entails_fieldLaw`, `conclusion_not_entails_any_fieldLaw`: the naive reading
  "the conclusion gives the field law" is refuted at the free field.
* Positive controls: `free_fieldLaw` (the field-law predicate is met by the in-tree operator, so
  it is not vacuous or unsatisfiable) and `freeTwist_fieldLaw_iff` at `u = 1`.
* Positive control for `property_circle_injective`, whose witness of
  `WightmanReconstructionAntiunitaryProperty` is assumed: `free_antiunitaryProperty` builds one
  at `freeScalarField` without either project axiom (Jost conjunct: the s919 degenerate
  forward-tube witness `ζ₀ = (i, 0, 0, 0)`, `F = ‖Ω‖²`, through the in-tree theorems
  `bargmann_hall_wightman_extension_axiom` and `jost_point_total_reflection_axiom`; existential:
  `free_conclusion`), and `free_property_circle_injective` applies the lemma there. So its
  hypothesis is satisfiable, not vacuous. (Added in the repair round after review.)

Compile-failure mutants, each with an unmutated twin that runs the identical tactic script
(`controls/`):

| File | Change | Expected | Observed |
|---|---|---|---|
| `M1PhaseOffCircle.lean` | involution step of `twist` with `u : ℂ` instead of `u : Circle` | fail at `‖u‖ = 1` | exit 1, one error: `unsolved goals ... u : ℂ ... ⊢ ‖u‖ = 1` |
| `M1PhaseOffCircleTwin.lean` | none (`u : Circle`) | pass | exit 0, no output |
| `M2FlipKeepsLaw.lean` | claim `Θ_π (φ(f) Ω) = φ(reflect f) Ω` for every `f` | fail at the phase | exit 1, one error: `unsolved goals ... ⊢ -1 = 1` |
| `M2FlipKeepsLawTwin.lean` | angle `0` (`Θ_1 = Θ`) | pass | exit 0, no output |

## What it means for the decision

1. The operator-level conclusion that the antiunitary axiom asserts, and that
   `jost_cpt_theorem`, `cpt_theorem_unconditional` and `cpt_implies_equal_masses_unconditional`
   inherit, is met, in any nontrivial theory (`qft.isNontrivial`) and whenever it is met at all,
   by a whole circle of distinct operators (`twist_conclusion`, `qftTwist_injective`; in a
   trivial theory the twists can coincide, `line_twist_not_injective`). At the free scalar field
   only one of them, `u = 1`, implements the CPT field law, and the others implement no field law
   of the scalar form at all (`freeTwist_no_fieldLaw`). So the conclusion does not determine how
   `Θ` acts on fields: it does not entail any scalar test-function field law (shown at
   `freeScalarField`, `conclusion_not_entails_any_fieldLaw`), and the reading "the chain proves
   `Θ φ(f) Θ⁻¹ = φ(f_CPT)`" is not available from these statements. (The conclusion does still
   constrain `Θ`, for instance on the domain `D`; the claim is non-entailment of a field law,
   not that it says nothing.)
2. Consequence for a restatement of the CPT chain (RQ-5 restates only the forward tube): an
   honest operator-level conclusion has to carry a field-law conjunct, e.g.
   `∀ α f, ∀ x ∈ D, Θ (φ_α(f) x) = ε_α φ̄_α(f_CPT) (Θ x)` (scalar case: `FieldLaw qft Θ _ reflect`).
   With that conjunct the twists drop out (`twist_fieldLaw_iff`), and the free field meets the
   scalar case (`free_fieldLaw`), so the restated conclusion is satisfiable at `freeScalarField`.
   Whether a restated axiom quantified over every `WightmanTheory` is true, and how `ε_α` and
   the conjugate field `φ̄_α` would be expressed on the in-tree structure (which has no
   conjugate-field or spin-sign data), is not addressed here.
3. Physically: `V_u` is a symmetry of the vacuum, the domain and the whole Poincaré
   representation, and it multiplies every non-vacuum vector by the same phase `u`. An operator
   with a field law is pinned on multi-particle vectors by its action on one-particle vectors
   (`Θ' φ(f₁) ⋯ φ(fₙ) Ω = φ(θ' f₁) ⋯ φ(θ' fₙ) Ω`), so a phase `ū` on one-particle vectors
   would have to show up as `ū²` on the two-particle part; `V_u` gives `ū` there too. That
   mismatch at `n = 2` is exactly the kernel argument of `freeTwist_no_fieldLaw`. Vacuum
   invariance and translation covariance cannot see it; the field operators can.

## What is NOT proved

* Nothing about the truth of `wightman_reconstruction_antiunitary_axiom` (s919: UNDETERMINED).
  The axiom is never used; its statement appears only inside `type_of%` shape checks.
* No claim that the circle exhausts the operators meeting the conclusion, and no claim about
  which operator the axiom's `∃` picks.
* Only the scalar field law is modelled: one map `θ` for every field component, acting on real
  test functions. Laws with a spin matrix, a charge conjugation onto another field, or other
  operator-valued corrections are not ruled out by `freeTwist_no_fieldLaw`.
* The free-field instance is one theory (`freeScalarField m hm`, any `m > 0`). The generic
  non-entailment (`conclusion_not_entails_fieldLaw_of_witness`) needs, in another theory, an
  operator that meets both the conclusion and the field law; this directory supplies one only
  for the free field.
* Nothing about a restated CPT conclusion with a field-law conjunct beyond satisfiability of
  its scalar case at `freeScalarField` (`free_fieldLaw`): not whether a restated axiom over every
  `WightmanTheory` holds, and not how a sign `ε_α` or a conjugate field `φ̄_α` would be encoded,
  since the in-tree `WightmanTheory` has no conjugate-field or spin-sign data.
* `free_antiunitaryProperty` shows the axiom's conclusion holds at one theory, through the s919
  degenerate forward-tube witness. It is not evidence that the axiom is true, and its Jost
  conjunct says nothing about the Wightman functions.
* Not new as prose: `CPTTheorem.lean:347-349` and `DIGEST.md:605` already note that the field
  law is absent from the statement. What is new is the kernel-checked non-entailment.

## How to re-check

From the worktree root, with main's build at `d1e7780fc`:

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-cpt-field-silence/CPTPhaseFamily.lean --olean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-cpt-field-silence/FreeFieldPhaseFlip.lean --olean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-cpt-field-silence/controls/<file>.lean
```

The first two must run in that order (the second imports the first; the controls import both).
Outputs and the axiom report are in `receipt.json`.
