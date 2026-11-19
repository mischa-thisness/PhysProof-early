# s1062 RQ-6 controls: the OS Hilbert space of every `OSTheory` is one point, and time translation does not descend for `pointReflectionPositive`

**Task:** `claude-os-hilbert-space-rq6-controls-2026-11-16` (session 1062, Claude Code worker
(Opus 5.5)).
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), item **RQ-6**
`s919-restate-os-hamiltonian` in `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5.
Related: `s920-ostheory-test-function-restatement` (the `OSTheory` collapse repair).
**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.

## The question

RQ-6 proposes replacing the bare-endofunction marker `ReflPos.OSHamiltonian_axiom`
(inhabited by `id`) with a generator object: an operator `H` on `ReflPos.OSHilbertSpace rp`,
self-adjoint and non-negative, that generates the OS time semigroup
(`OS_timeSemigroup t = exp(-tH)`). Before that restatement is written, two questions decide
whether it can be tested and what hypotheses it needs:

1. On the inputs the project actually feeds it (`OSTheory`), is there anything for `H` to do?
2. Over the general input type `ReflPos.ReflectionPositive`, does time translation even act on
   the OS space?

## What is proved (all sorry-free; `#print axioms` = propext, Classical.choice, Quot.sound)

File `OSHilbertSpaceControls.lean` (namespace `PhysProof.S1062RQ6`), 50 declarations, each with
an `assert_pure_kernel` guard; the 41 theorems among them also carry `#print axioms` in the log. It imports
`PhysProof.Util.AssertPureKernel`, not `AxiomCarriers` or `AssertNativeCount`.

The instance trap: `positiveTimeTestFunctions` is a submodule of `ℝ⁴ → ℝ`, whose product
topology gives it a registered subtype uniformity, while `OSHilbertSpace rp` is built from the
unregistered OS seminorm. The file works through a type synonym `OSPre rp` that carries only
the OS seminorm; `osHilbertSpace_eq` checks by `rfl` that its completed separation quotient is
`OSHilbertSpace rp`.

| Declaration | Statement (informal) |
|---|---|
| `osEmbed_eq_iff` (hinge) | For any `rp`: two positive-time functions have the same image in `OSHilbertSpace rp` iff `S₂(θ(f−g), f−g) = 0`. |
| **`subsingleton_iff`** (target 1, general) | For any `rp`: `OSHilbertSpace rp` is a subsingleton **iff** `osForm rp f f = 0` for every positive-time `f`. |
| `subsingleton_of_S₂_eq_zero` | `S₂ ≡ 0` ⇒ subsingleton (the target's form of the hypothesis). |
| `osHilbertSpace_nonempty` | It always contains the class of `0`. |
| `toReflectionPositive_S₂_eq_zero` | For every `os : OSTheory`, `os.toReflectionPositive.S₂ ≡ 0` (in-tree `OSTheoryCollapse.OSTheory_schwinger_eq_zero` at `n = 2`). |
| **`OS_HilbertSpace_subsingleton`**, `OS_HilbertSpace_eq_singleton` (target 1) | For every `os : OSTheory`, `OS_HilbertSpace os` is a single point. |
| `OS_HilbertSpace_endo_eq_id` | Every endofunction of `OS_HilbertSpace os` is `id`. |
| **`OS_timeSemigroup_eq_id`** (target 1) | `OS_timeSemigroup os τ = id` for every `os` and every `τ`. |
| `OS_HilbertSpace_norm_eq_zero`, `OS_HilbertSpace_no_unit_vector` | With the norm Mathlib puts on the completion of the OS seminorm (carrier definitionally `OS_HilbertSpace os`), every vector has norm `0`, so there is no unit vector: the one point is the zero vector, and no normalized state, a vacuum included, lives on the space. |
| `osForm_point` | For `pointReflectionPositive`, on positive-time functions `B(f, g) = f p · g p`, `p = (1,0,0,0)`. |
| `halfIndicator_null`, `halfIndicator_translate_form` (target 2) | The indicator of `(1/2,0,0,0)` is null; its translate by the in-tree `timeTranslateOnPositiveTime (1/2)` has `B = 1`. |
| **`point_not_descends_half`** (target 2) | No function on `OSHilbertSpace pointReflectionPositive` intertwines `T_{1/2}` with the canonical map. |
| **`point_descends_iff`** | Exact range: for `τ ≥ 0`, `T_τ` descends **iff** `τ = 0 ∨ 1 ≤ τ`. The failure is existential in `τ`. |
| `descends_iff` | For any `rp` and linear `T`: `T` descends (as a bare function) iff it maps null vectors to null vectors. |
| `key_reduction` | For any `rp` with time-translation-invariant `S₂`: `B(T_τ f, T_τ f) = B(f, T_{2τ} f)` (the in-tree `OS_contraction_key_reduction`, re-proved off `OSTheory`). |
| `descends_of_invariant` | Invariance of `S₂` ⇒ every `T_τ`, `τ ≥ 0`, descends. Cauchy–Schwarz, no bound. |
| `point_not_invariant` | `pointReflectionPositive.S₂` is not time-translation invariant. |
| `OSTheory_descends` | On `OSTheory` inputs every `T_τ` descends, trivially (one-point space; `id` intertwines). |
| `not_forall_subsingleton`, `point_nontrivial` (controls) | The naive "every `OSHilbertSpace rp` is one point" is false; `pointReflectionPositive` has two distinct points. |
| `point_ne_toReflectionPositive` (control) | The failing input is not `os.toReflectionPositive` for any `os`. |
| `point_has_unit_vector` (control) | For `pointReflectionPositive` the same completion norm has a unit vector (the class of the indicator of `p`), so the no-unit-vector theorem comes from `S₂ ≡ 0`, not from the construction. |

Instantiations in the file (`example`): `OS_timeSemigroup trivialOSTheory 1 = id`;
`OS_Hamiltonian os = id` (this one goes through the marker axiom `OSHamiltonian_axiom`, so it is
an `example`, not a pinned theorem); the `OS_timeSemigroup` recipe
`Completion.map (SeparationQuotient.map T_{1/2})`, built on `pointReflectionPositive`, does not
intertwine; descent holds at `τ = 2` and fails at `τ = 3/4`; the zero form of any `OSTheory`
satisfies the invariance hypothesis.

File `SchwartzDescentPointer.lean` (target 3): `#check` lines showing that the Schwartz
prototype's `osTimeTranslate B hB hT t ht` takes the invariance hypothesis
`hT : IsBlockTranslateInvariant B` as an argument and is linear on the quotient, and
`schwartz_descent_pointer`, a repackaging (no new mathematics) of four in-tree theorems of
`SchwartzPositiveControls.lean`: `timeKernelForm` is reflection positive and block-translation
invariant, its quotient is nontrivial, and the descended `T(t) = e^{-t} • id` is not `id` for
`t > 0`.

## What it means for RQ-6

1. **On `OSTheory` inputs, a restated Hamiltonian cannot be tested.** While `OSTheory` is
   collapsed, `OS_HilbertSpace os` is one point for every `os`, and that point is the zero
   vector: the reconstructed space is the zero space, with no unit vector and so no state at
   all, not a one-state world holding only the vacuum (`OS_HilbertSpace_no_unit_vector`). Any operator a restatement
   defines on this same type is `id` (and, with any additive structure, also `0`), so
   self-adjointness, non-negativity and `exp(-tH) = OS_timeSemigroup t` would all hold with
   nothing to check. The restatement needs a non-collapsed input first, i.e. decision
   `s920-ostheory-test-function-restatement`, or it must be tested on a non-`OSTheory` input.
   A restatement on a different carrier built from `os.toReflectionPositive` (complexified,
   or a domain subtype) is not covered by these theorems; it would be fed the same `S₂ ≡ 0`.
2. **Over general `ReflectionPositive` inputs, an invariance hypothesis is needed.** The
   structure has no translation-invariance field, and `pointReflectionPositive` (in tree since
   s904) is an input on which `T_τ` has no well-defined action on the OS space for
   `0 < τ < 1`. So a restated `OSHamiltonian rp` over arbitrary `rp` cannot be "the generator of
   time translation" without an extra hypothesis. `descends_of_invariant` shows that
   time-translation invariance of `S₂` is enough for the action on the pre-Hilbert quotient;
   a bounded extension to the completion additionally needs a contraction bound (in-tree
   `OS_contraction_property` gets it from OS temperedness, for `OSTheory` only).
3. **Where descent already works.** The Schwartz prototype takes exactly that hypothesis
   (`IsBlockTranslateInvariant`) as an argument of `osTimeTranslate`, and
   `SchwartzPositiveControls.timeKernelForm` is a nonzero invariant form on which the
   descended semigroup is `e^{-t} • id`. That layer, not `ReflPos`, is where an RQ-6 generator
   could be exercised today. It is a one-dimensional toy (in-tree
   `rank_osPreHilbert_timeKernelForm`).
4. **Prose refinement for the integrator (not edited here).** The `ReflectionPositivity.lean`
   NARRATIVE (lines 155–157) says time translation "need not descend ...; for
   `pointReflectionPositive` it does not". Read per time `τ`, that holds exactly for
   `0 < τ < 1` (`point_descends_iff`); at `τ = 0` and `τ ≥ 1` the translate does descend.
   The axiom docstring's step 4 (line 562: "this fails for `pointReflectionPositive`, whose
   null space is not translation-invariant") is consistent with this.

## What is NOT proved

* Nothing constructs or restates the OS Hamiltonian; RQ-6 stays open.
* `Descends` asks for a bare function. The function `descends_iff` builds is defined by
  choice on the image of the canonical map and as the identity off it: not claimed linear or
  continuous. No bounded or continuous extension to the completion is proved.
* No nonzero `ReflectionPositive` satisfying `TimeTranslationInvariant` is exhibited. The only
  in-tree inputs known to satisfy it have `S₂ ≡ 0`. Whether invariance of a bilinear form on
  ALL functions `ℝ⁴ → ℝ` (no test-function domain, no continuity) forces degeneracy, as it does
  for a single linear functional (`OSTheoryCollapse.linear_invariant_zero`), is open. If it
  does, `descends_of_invariant` only ever applies to degenerate inputs on the `ReflPos` side,
  which strengthens point 3.
* `pointReflectionPositive` is a rank-one toy, not the Schwinger function of any field. The
  file shows its OS space has at least two points, not that it is exactly one-dimensional.
* The Schwartz pointer is a repackaging of in-tree results; its quotient is one-dimensional,
  uncompleted, single-order, and its decay rate is the kernel's parameter, not a spectral gap.

## Controls (`controls/`)

Each mutant fails at the mathematical point it targets; each twin runs the same route with
the hypothesis or value restored and passes.

| File | Kind | Expected | Observed |
|---|---|---|---|
| `M1TauBranchHalf.lean` | mutant | fail: runs the `τ ≥ 1` proof at `τ = 1/2`; the landing point `(1/2,0,0,0)` has positive time | exit 1, `unsolved goals ... ⊢ False` at the `by norm_num` for `1 - 1/2 ≤ 0` (line 22, col 27) |
| `M1TauBranchHalfTwin.lean` | twin | pass at `τ = 2` | exit 0 |
| `M2DropS2Zero.lean` | mutant | fail: drop `S₂ ≡ 0`, claim every `OSHilbertSpace rp` is a subsingleton | exit 1, `unsolved goals ⊢ ∀ (f g ...), rp.S₂ f g = 0` |
| `M2DropS2ZeroTwin.lean` | twin | pass with the hypothesis | exit 0 |
| `M3DropInvariance.lean` | mutant | fail: drop invariance, claim every `T_τ` descends for every `rp` | exit 1, `unsolved goals case hinv ⊢ TimeTranslationInvariant rp` |
| `M3DropInvarianceTwin.lean` | twin | pass with the hypothesis | exit 0 |
| `M4UniversalInTau.lean` | mutant | fail: claim no `T_τ`, `τ > 0`, descends for `pointReflectionPositive` | exit 1, `linarith failed` on case `inr` with `h1 : 1 ≤ τ` |
| `M4UniversalInTauTwin.lean` | twin | pass restricted to `τ < 1` | exit 0 |

The main file proves the negation of M2 (`not_forall_subsingleton`), refutes M3 at
`pointReflectionPositive`, `τ = 1/2` (`point_not_descends_half`), and refutes M1 and M4 by the
exact range `point_descends_iff`.

## Review round (repair, session 1062)

Independent verifiers flagged three minor claim issues in the first submission (f7a350acc).
All are fixed here; no theorem statement was weakened or dropped.

1. The module header said `pointReflectionPositive`'s OS space "is one-dimensional". Nothing
   here proves that (only `point_nontrivial`, two distinct points). The header now attributes
   one-dimensionality to the in-tree docstring and says what this file proves.
2. The header said the map from `descends_of_invariant` is "in general neither linear nor
   continuous off the dense image", an unproved negative. It now says the map is built by
   choice in `descends_iff` (the induced map on the image of `osEmbed`, `id` off it) and is not
   claimed linear or continuous.
3. A live-feed `explain` event said a collapsed theory reconstructs "one state, the vacuum".
   The one point is the class of `0`, and a zero space has no unit vector, so no state at all.
   This is now kernel-checked: `OS_HilbertSpace_norm_eq_zero`, `OS_HilbertSpace_no_unit_vector`,
   with `point_has_unit_vector` as the control showing the same norm does have a unit vector
   when `S₂` is nonzero. A correction event was emitted in the same investigation.

Also reworded: `OSTheory_descends` holds "trivially", not "vacuously". The integrator may note
that emit.sh's auto figure for a `proved` event carries the default caption about pushing the
boundary of what has been rigorously proved; for this META package that overstates.

## Reproduce

From the worker worktree, one file at a time (the main file first, with `--olean`, because the
controls import it):

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-os-hamiltonian-rq6-controls/OSHilbertSpaceControls.lean --olean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-os-hamiltonian-rq6-controls/SchwartzDescentPointer.lean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-os-hamiltonian-rq6-controls/controls/<M>.lean
```

Toolchain `leanprover/lean4:v4.36.0-rc2`, against main at `d1e7780fc`. Local check only,
pending integration.
