# s1062: `LieGroupRepIsSmooth` cannot be read as continuity while its axiom stands

**Task:** `claude-lie-group-rep-smooth-intended-reading-2026-11-16` (session 1062, Claude Code
worker (Opus 5.5)).
**Informs decision:** no continuity record holds an open decision on this axiom. A search of
`JOURNAL/continuity/*.json` for `LieGroupRep`, `LieAlgValued`, `IsSmooth` and "smoothness
placeholder" found nothing. The evidence concerns the live Mathlib-debt axiom
`PhysProof.LieGroupRepIsSmooth.placeholder`: it is listed in `mathlibDebtItems` and
`activeMathlibDebtItems`, and its s397 charter retirement plan is at
`PhysProof/Axioms/MathLibDebt.lean:624-650`. Proposed decision id for the integrator to
record: **`s1062-lie-rep-smooth-retirement-route`** (question below).
**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.

## The question

`PhysProof/Algebra/LieGroup/Representations.lean` contains the following:

* line 196: `opaque LieGroupRepIsSmooth (G V) … (_ρ : G →* (V →ₗ[ℂ] V)) : Prop`;
* line 210: `axiom LieGroupRepIsSmooth.placeholder (ρ : G →* (V →ₗ[ℂ] V)) : LieGroupRepIsSmooth G V ρ`,
  for EVERY topological group `G`, every complex vector space `V` and every monoid
  homomorphism `ρ`;
* line 238: `LieGroupRep.smooth`, whose default value is that axiom.

The docstrings give two retirement routes, and both keep the axiom:

1. lines 157-159: "unfold this `opaque` into `Smooth G (V →L[ℂ] V) ρ` and replace the axiom
   with a real proof". Line 202, in the axiom's docstring, says the same: "replace with a real
   smoothness proof".
2. lines 190-192: "Add `[TopologicalSpace V]` and a topology on `V →ₗ[ℂ] V` (e.g. via
   `V →L[ℂ] V`), then state `Continuous ρ` directly".

The file's NARRATIVE (line 132) and the docstring of `character_orthogonality` (lines
1346-1352) add that the continuity hypotheses `hcont_ρ`/`hcont_σ` (line 1374) "will become
derivable once `LieGroupRep.smooth` carries real content".

**Finding:** every reading of the opaque that, at `G = (ℝ, +)` and `V = ℂ`, entails
continuity of the matrix coefficient `t ↦ ρ t 1` makes the axiom's statement false. That
covers every reading uniform in `G`, in particular both docstring routes, so neither route
can keep the axiom. It also covers the NARRATIVE's claim when "real content" means content at
every `G`. It does not cover a reading that gives the opaque content only on compact simple
groups, which is all `character_orthogonality` needs; see point 3 below. The counterexample
needs no exotic structure. It uses the simplest Lie group `(ℝ, +)` acting on the
one-dimensional space `ℂ`, with standard topologies and a unitary action.

## What is proved

File: `LieRepContinuityReading.lean` (namespace `PhysProof.S1062LieRepSmooth`, 61
declarations). Exactly 58 of them are pure kernel: `#print axioms` shows only `propext`,
`Classical.choice` and `Quot.sound`, and each has an `assert_pure_kernel` guard. The remaining
3 use the project axiom. They are disclosed below, and each is pinned by a `#guard_msgs`
check on its `#print axioms` output. The file imports `PhysProof.Util.AssertPureKernel`, not
`AxiomCarriers` or `AssertNativeCount`.

| Declaration | Statement (informal) |
|---|---|
| `one_sqrtTwo_linearIndepOn` | `{1, √2}` is `ℚ`-linearly independent in `ℝ` (from `irrational_sqrt_two`). |
| `hamelBasis`, `hamelCoord` | Mathlib's `Basis.extend` of `{1, √2}` (a Hamel basis), and its `ℚ`-linear coordinate `f` at the basis vector `1`. |
| `hamelCoord_rat_combination` | `f (a + b√2) = a` for all `a b : ℚ`. In particular `f 1 = 1` and `f √2 = 0`. |
| `not_continuous_comp_hamelF` (engine) | For ANY `φ : ℝ → X` into a Hausdorff space with `φ 0 ≠ φ 1`, the map `t ↦ φ (f t)` is not continuous. `φ` itself need not be continuous. |
| `hamelF_not_real_homogeneous` (target 2) | `f (√2 · 1) = 0 ≠ √2 = √2 · f 1`. |
| `rhoHamel` (target 1) | `ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ)`, `ρ t = exp (f t) • id`, built as `algebraMap ∘ χ`. It has the exact type that `LieGroupRepIsSmooth` takes. |
| `expRep_coeff_continuous_iff` | For EVERY additive `F : ℝ →+ ℝ`: the coefficient `t ↦ exp (F t)` is continuous iff `F` is. |
| `real_homogeneous_of_expRep_coeff_continuous` | If that coefficient is continuous, then `F (c x) = c F x` (Mathlib `map_real_smul`). The hypothesis is satisfiable, e.g. by `F = id` (`expRep_id_coeff_continuous`). |
| **`rhoHamel_coeff_not_continuous`** (targets 1+2) | `t ↦ ρ t 1` is not continuous. Continuity would make `f` `ℝ`-homogeneous. |
| `phaseRep_inner`, `phaseRep_norm` | `t ↦ exp (i F t) • id` preserves the inner product of `ℂ`. This is the shape of `character_orthogonality`'s `hunit_σ`. |
| **`rhoHamelU_coeff_not_continuous`** | The unitary `ρ t = exp (i f t) • id` also has a discontinuous coefficient at `1`. |
| `not_continuous_of_eval_continuous` | For ANY topology `τ` on `ℂ →ₗ[ℂ] ℂ` in which `A ↦ A 1` is continuous (strong, weak, transported norm, any Hausdorff vector topology), a discontinuous coefficient at `1` forbids `τ`-continuity of `ρ`. Mathlib has no topology on `ℂ →ₗ[ℂ] ℂ` (`#synth` fails), so `τ` is explicit. |
| `rhoHamel_continuous_indiscrete`, `eval_not_continuous_indiscrete` (control) | Into the indiscrete topology `⊤` every map is continuous (the s346 iter-20 vacuity remark). Hence evaluation is not `⊤`-continuous, and the hypothesis `heval` is load-bearing. |
| `rhoHamel_clm_not_continuous`, `rhoHamelU_clm_not_continuous` | Neither is continuous into `ℂ →L[ℂ] ℂ` with the operator norm (route 2's "via `V →L[ℂ] V`"). |
| `rhoHamel_clm_not_contDiff`, `rhoHamelU_clm_not_contDiff` | Neither is `C^n` for any `n : WithTop ℕ∞` (so neither `C^∞` nor analytic) along the chart `s ↦ ofAdd s` of `ℝ` (route 1's `Smooth`). |
| `coeffContinuityReading_false` | `¬ ∀ ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ), ∀ v, Continuous (fun t => ρ t v)`. |
| **`reading_entailing_coeff_continuity_false`** (target 3) | For EVERY predicate `P` with `P ρ → Continuous (fun t => ρ t 1)`, `¬ ∀ ρ, P ρ`. The hypothesis is satisfiable, e.g. by `P := continuity`. |
| `unitary_coeffContinuityReading_false` | The axiom's shape over all topological groups `G : Type` and finite-dimensional complex inner-product spaces `V : Type`, restricted to UNITARY `ρ`, with the conclusion read as `∀ v, Continuous (fun g => ρ g v)` (the `hcont_ρ` shape), is false. |
| `unitary_clmReading_false` | The same restricted shape with the conclusion read as `Continuous (fun g => toContinuousLinearMap (ρ g))` is false. |
| **`opaque_entailing_coeff_continuity_incompatible`** (pure kernel) | For the in-tree opaque at `G = Multiplicative ℝ`, `V = ℂ`: "it entails continuity of the coefficient at `1`" and "it holds for every `ρ`" are jointly refutable. Proved without the axiom. |
| `one_two_not_linearIndepOn`, `const_comp_hamelF_continuous` (controls) | These are the twins of mutants M1 and M5 (below). |

**These three use `PhysProof.LieGroupRepIsSmooth.placeholder` (disclosed and pinned):**

| Declaration | Statement |
|---|---|
| `placeholder_does_not_entail_coeff_continuity` | In the current environment the opaque does not entail continuity of the coefficient at `1`. |
| `discontinuousUnitaryLieGroupRep` | An inhabitant of the in-tree `LieGroupRep (Multiplicative ℝ) ℂ`, built from `rhoHamelU`. Its `smooth` field is the axiom. |
| `lieGroupRep_unitary_discontinuous_exists` | The in-tree `LieGroupRep (Multiplicative ℝ) ℂ` has a unitary inhabitant whose coefficient at `1` is discontinuous. |

### The mechanism in one paragraph

The Hamel coordinate `f` is `1` along the whole rational line `{1 + q√2 : q ∈ ℚ}`. That line
comes arbitrarily close to `0`: take `q` near `-1/√2`. But `f(0) = 0`. A continuous function
of `t` that agrees with the constant `φ(1)` on that line must equal `φ(1)` at its limit point
`0`, where it is `φ(0)`. So no readout `φ` that tells `0` from `1` can make `φ ∘ f`
continuous. Both `exp` and `exp(i ·)` tell them apart. The representation property is free,
because `f` is additive, so `exp(f(s+t)) = exp(f s) exp(f t)`.

## What it means for the retirement

1. **Neither docstring route can keep the axiom.** If `LieGroupRepIsSmooth` is defined as
   continuity, or as anything that entails continuity of a matrix coefficient (smoothness,
   `C^n`, analyticity, or continuity into `V →L[ℂ] V`), then
   `LieGroupRepIsSmooth.placeholder` becomes a false statement at `G = ℝ`, `V = ℂ`. Kept as an
   axiom, it would make the environment inconsistent. The opaque docstring calls this a
   "real proof" (lines 157-159, 202), but no such proof exists. The bare `Continuous ρ` of
   route 2 needs a topology on `V →ₗ[ℂ] V`, and once one is chosen in which evaluation is
   continuous, the same refutation applies.
2. **What an honest retirement has to do instead** (options for Mischa, in prose, not
   checked here). (a) Remove the axiom, and make `smooth` a genuine field with no default:
   every constructor of `LieGroupRep` then proves continuity or smoothness. The in-tree
   constructors are `trivial`, `adjointRep` (constant `id`), `fundamentalRepSU`,
   `antiFundamentalRepSU`, `quarkColorRep` and the GUT `fiveBarRep` (`SymmetryBreaking` only
   stores a `LieGroupRep`). They look continuous, but that is not verified here. (b) Keep an
   axiom but restrict it to homomorphisms that are already continuous, so that it asserts the
   textbook automatic-smoothness theorem (Hall, *Lie Groups*, §3: a continuous homomorphism of
   matrix Lie groups is smooth). The continuity then has to come from somewhere, as in (a).
   (c) Keep the opaque + axiom as it is. That is consistent but carries no content, and
   `character_orthogonality` then keeps its explicit `hcont_ρ`/`hcont_σ` hypotheses. Route
   (d), "define the opaque as continuity or smoothness and prove the axiom", is the one
   refuted here, for every such definition that has content at `G = (ℝ, +)`. (e) Give the
   opaque content only on compact (semisimple) groups, for instance "if `G` is compact
   semisimple and `ρ` is unitary on a finite-dimensional `V`, then `ρ` is continuous", and
   `True` elsewhere. Nothing here refutes or supports (e) in the kernel. By the literature
   in "Compact groups" below (not checked), the axiom would then state van der Waerden's
   automatic-continuity theorem, which is true but would itself be unproved Mathlib debt.
   Without the unitarity clause, the cited `SU(2)` example would make the axiom false again.
3. **The `character_orthogonality` claim needs a qualifier.** "These will become derivable
   once `LieGroupRep.smooth` carries real content" (line 1352). Among readings with content
   at `G = (ℝ, +)`, which includes every `G`-uniform one, the kernel results leave only
   option (a) or (b). `character_orthogonality` assumes `[CompactSimpleLieGroup G]`, though,
   so a reading of type (e) is also a candidate, and nothing here rules it out. Read against
   the theorem's hypotheses (prose, not checked): a type-(e) reading would yield `hcont_σ`,
   because `σ` is assumed unitary (`hunit_σ`), but it would not yield `hcont_ρ` as the
   theorem is stated, because `ρ` carries no unitarity hypothesis. The docstring's remark
   that "every finite-dimensional complex representation of a compact group admits an
   invariant inner product" does not close that gap without continuity: the Haar average
   needs a measurable action, and (by van der Waerden, cited) the discontinuous
   `SU(2) → SL(2, ℂ)` described below cannot preserve any inner product. Whether the axiom
   is even consistent under (e) rests on the cited literature, not on this package. Under
   the current axiom, `lieGroupRep_unitary_discontinuous_exists` shows that
   `LieGroupRep` membership plus unitarity does not yield `hcont_ρ`, at least on the
   non-compact group `ℝ`.
4. **Physically**, `rhoHamelU` is a one-parameter unitary group on a one-dimensional quantum
   state space with no Hamiltonian. Stone's theorem gives `U(t) = e^{-iHt}` only for
   strongly continuous groups, and `rhoHamelU` is not strongly continuous. Its "phase" `f(t)`
   is additive in time, yet it jumps everywhere. Read as smoothness (the docstring's intended
   reading), an axiom quantified over all homomorphisms would assert in effect that every such
   time evolution has a generator, and that is false. With the opaque left opaque, the
   current axiom asserts nothing of the kind and stays consistent. (Stone's theorem itself is
   cited, not used or proved here.)

## What is NOT proved

* **The current axiom is not shown inconsistent.** With the opaque left opaque, the
  environment has the model `LieGroupRepIsSmooth := True`, which validates the axiom. Only
  the routes that would give the opaque content AND keep the axiom are refuted. The model
  argument is metatheoretic, not kernel-checked.
* **Choice.** The counterexample uses `Classical.choice`, because `Basis.extend` uses Zorn's
  lemma. Some use of choice beyond ZF + DC is unavoidable. In Solovay's model of ZF + DC
  (Annals of Math. 92, 1970; its construction assumes an inaccessible cardinal) every set of
  reals is Lebesgue measurable. There, by the Banach-Sierpiński theorem, every additive
  `ℝ → ℝ` is continuous, so no discontinuous `ρ` of this kind exists. Hence ZF + DC cannot
  prove that a discontinuous `ρ` of this kind exists. This is a statement about provability,
  not about definability: in ZFC + V = L there is a definable (Δ¹₂) Hamel basis, and hence a
  definable discontinuous `ρ` of this kind. Lean's logic includes choice, and the axiom's
  quantifier ranges over choice-built `ρ` too, so in Lean the reading is refuted. These
  set-theory facts are literature, not checked here. (Repair round: an earlier version of
  this bullet said "no definable discontinuous `ρ` exists", which is false in ZFC + V = L.)
* **Compact groups.** `character_orthogonality` assumes `[CompactSimpleLieGroup G]`. Nothing
  here is about compact groups. Literature (not checked here): van der Waerden (Math. Z. 36,
  1933) proved that every homomorphism from a compact semisimple Lie group into a compact
  group is continuous, so a unitary representation of such a group on a finite-dimensional
  space is automatically continuous. Into non-compact `GL(n, ℂ)`, discontinuous homomorphisms
  of `SU(2)` exist: apply a discontinuous field automorphism of `ℂ` entrywise (choice again).
  An axiom restricted to compact semisimple `G` and unitary `ρ` might therefore survive a
  continuity reading (option (e) above). The in-tree axiom is not restricted that way: it
  covers `G = ℝ`. A reading of the opaque with content only on compact groups is outside
  every kernel result in this package.
* **No `LieGroup`/`ContMDiff` instance is used.** `Multiplicative ℝ` is a Lie group, but the
  binders are those of the axiom (`[Group G] [TopologicalSpace G]`), plus `IsTopologicalGroup`
  in the restricted shapes. Smoothness is reached through continuity, and through `ContDiff`
  on the chart `ℝ`.
* **Sibling placeholders are not checked.** `LieAlgValued1FormIsSmooth.placeholder`
  (`Connection.lean:187`) and `LieAlgValued2FormIsSmooth.placeholder` (`Curvature.lean:274`)
  have the same shape: an axiom over every map `apply` into `LieAlgebraOf G`, whose `coords`
  field is `ℕ → ℝ`. They also carry the same "unfold … and replace the axiom with a proof"
  plan. By inspection the same objection seems to apply, and a step function `P = ℝ → …`
  would already break a continuity reading, with no choice needed. This is not
  kernel-checked here.
* No in-tree statement, axiom, sorry or count changes.

## Corrections from the repair round (independent review)

An independent claims review of the first submission (head `cfd79c705`) found four minor
wording defects. None touched a theorem statement or proof. The repair changed only prose.

1. **Definability.** The "Choice" bullet said "no definable discontinuous `ρ` exists". That
   is false as a ZFC statement, since V = L gives a definable one. It now says that ZF + DC
   cannot prove one exists (Solovay).
2. **Scope of "every reading".** The module header and point 3 above said that every reading,
   the NARRATIVE's included, makes the axiom false, and that line 1352 holds "only under (a)
   or (b)". The kernel covers readings with content at `G = (ℝ, +)`, which includes every
   `G`-uniform reading. It does not cover a reading with content only on compact simple
   groups. The header, two Part F docstrings (`reading_entailing_coeff_continuity_false`,
   `opaque_entailing_coeff_continuity_incompatible`) and points 2 and 3 now say so, and
   option (e) is listed.
3. **Commit message of `59db4247b`** (pushed, not rewritten) says the rational line
   `1 + q√2` (`q ∈ ℚ`) "passes through 0". It does not: reaching `0` would need
   `q = -1/√2`, which is irrational. The real line through those points contains `0`, and
   the rational points *accumulate* at `0`. The Lean proof (density at `s = -√2/2`), its
   docstring and this README were already right. **For the integrator:** please write
   "accumulates at 0" if the merge message restates the hinge, and write "any continuity
   reading with content at `G = ℝ`" in place of that subject's "any continuity reading".
4. **Live-feed events.** The 19:01:37 `explain` event said that the kernel refutes "that
   claim at G = R" without saying that it refutes the axiom only under a continuity reading.
   The 19:01:38 `connection` event said that the `hcont` hypotheses can become derivable
   "only by deleting the axiom", which omitted option (b) and the compact-only option (e).
   Correction events were emitted in the repair round.

## Negative controls (`controls/`, each expected to FAIL; not part of the evidence build)

| Mutant | Change | Observed failure | Twin (negation, proved in main file) |
|---|---|---|---|
| `M1RationalPartner` | `√2 → 2` in the independence proof | `unsolved goals q : ℚ, hq : ↑q = 2 ⊢ False` | `one_two_not_linearIndepOn` |
| `M2IndiscreteTopology` | drop `heval` by taking `τ = ⊤` | `` `fun_prop` was unable to prove `Continuous fun A ↦ A 1` `` | `rhoHamel_continuous_indiscrete`, `eval_not_continuous_indiscrete` |
| `M3ContinuousCharacter` | Hamel coordinate → `id` in the headline route | `unsolved goals … this : True ⊢ False` | `expRep_id_coeff_continuous` |
| `M4GuardInstrument` | `assert_pure_kernel` on an axiom-using declaration | `assert_pure_kernel failed: … depends on non-standard axiom(s) [PhysProof.LieGroupRepIsSmooth.placeholder]` | (instrument; no twin) |
| `M5ConstantReadout` | drop `φ 0 ≠ φ 1` (constant `φ`) | `unsolved goals ⊢ False` | `const_comp_hamelF_continuous` |
| `M6GuardMsgsPin` | pin an axiom-using declaration's report to the pure-kernel list | `❌️ Docstring on #guard_msgs does not match generated message: … + PhysProof.LieGroupRepIsSmooth.placeholder]` | (instrument; no twin) |

M1, M2, M3 and M5 each fail at the mathematically false step, not on a type error, and the
main file proves the negation of each. M4 and M6 are instrument checks rather than false
claims: they show that the 58 `assert_pure_kernel` guards and the 3 `#guard_msgs` pins
actually detect the project axiom.

## Reproduce

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/s1062-lie-rep-smooth-intended-reading/LieRepContinuityReading.lean --olean
# then each control (expected exit 1):
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> \
  META/s1062-lie-rep-smooth-intended-reading/controls/M1RationalPartner.lean
```
