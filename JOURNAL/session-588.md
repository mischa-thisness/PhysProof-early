# Session 588 — The spectrum of the number operator, read off the diagonal

## Goal

Continue the unbounded-operator charter arc (the Stone's-theorem reconstruction
that climbed bounded → tight-binding → diagonal/number operator across s581–585).
The open-sorry pool stayed dry of attackable targets this session as it has for
nine: `horizontalLift_exists_unconditional` is Layer-7-frozen (manifold-valued
Picard–Lindelöf, named blocker, documented twice), `SheafOfSorries` companions
are opaque-Prop AVOID-list (0% win rate), `LCQFT`/`latticeGap` are YM-hard
(Balaban). Per charter posture, default to in-house construction.

The concrete target — directly from the s585 carry-forward (#11) and the LLM
narrative's #1 recommendation: **establish the spectrum of the s584 diagonal /
number operator directly from diagonal structure, no spectral theorem, the way
density was.** The module `DiagonalOperator.lean` invokes `N |n⟩ = n |n⟩` in
every docstring but never proved it; the point spectrum was never connected to
the project's `Spectrum.lean` `pointSpectrum` machinery.

## What we proved

New module `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean`
(~225 LOC, 11 theorems, sorry-free, **no new axiom**):

1. **`diagOp_apply_single`** — the eigenvalue equation `D (a·eₖ) = λₖ · (a·eₖ)`,
   `eₖ = lp.single 2 k 1`. A pointwise identity: the diagonal coefficient `λⱼ`
   multiplies `(single 2 k a) j`, which vanishes off `k`, leaving exactly `λₖ`.
2. **`single_one_ne_zero`** — the basis vector `eₖ ≠ 0` in `ℓ²` (its `k`-th
   coordinate is `1`).
3. **`diagOp_lam_mem_pointSpectrum`** — forward inclusion `{λₖ} ⊆ σₚ(D)`: each
   `λₖ` is an eigenvalue, witnessed by `eₖ` and `(D − λₖ) eₖ = 0`.
4. **`diagOp_pointSpectrum_subset_range`** — reverse inclusion `σₚ(D) ⊆ {λₖ}`:
   a nonzero finite-support eigenvector has some `xₖ ≠ 0`; the diagonal kernel
   condition `(λₖ − z) xₖ = 0` at that index forces `z = λₖ`.
5. **`diagOp_pointSpectrum`** — the characterization `σₚ(D) = { λₖ : k ∈ ℕ }`
   (`= Set.range (fun k => (λ k : ℂ))`). No spectral theorem; the argument never
   uses injectivity of `λ`, so repeated eigenvalues are exact at the set level.
6. **`diagOp_pointSpectrum_real`** — `σₚ(D) ⊆ ℝ ⊂ ℂ`: the eigenvalues are real,
   an elementary witness of the self-adjoint spectral-reality principle
   (`spectrum_real`), read off the real eigenvalue sequence rather than the
   adjoint machinery.
7. **`numberOperator_apply_single`** — `N |n⟩ = n |n⟩`, the defining identity
   the module repeatedly invoked, now a theorem (`λ n = n` of (1)).
8. **`numberOperator_pointSpectrum`** — `σₚ(N) = ℕ ⊂ ℂ`.
9. **`numberOperator_groundState_mem`** — `0 ∈ σₚ(N)` (the vacuum `|0⟩`).
10. **`numberOperator_firstExcited_mem`** — `1 ∈ σₚ(N)` (the gap is attained).
11. **`numberOperator_spectral_gap`** — the spectral gap is **exactly 1**: every
    eigenvalue is real and either `0` or `≥ 1` (`z = 0 ∨ (z.im = 0 ∧ 1 ≤ z.re)`).
    With (10), this pins the gap above the ground state at 1.

**Axiom footprint** (`#print axioms`): every theorem depends only on
`[propext, Classical.choice, Quot.sound]` — the three standard Lean axioms. NO
Nelson axiom, NO PhysProof-specific axioms. This is the honesty certificate: the
spectrum is kernel-clean, read straight off the diagonal. (Contrast
`diagOp_isEssSelfAdjoint`, s585, which genuinely *does* depend on the Nelson
analytic-vector axiom.)

## What we advanced but didn't complete

The **full** spectrum `σ(D̄) = closure {λₖ}` (resolvent set, continuous spectrum)
remains open — and this session clarified *why* it is the wrong target for the
operator on its core (see Open questions / Formalization insights). It belongs to
the self-adjoint **closure** `D̄`, not the bare finite-support core, and needs the
closure / bounded-inverse construction (a genuine multi-session build).

## What worked / what didn't

- **Worked:** recon-before-build, again. A 3-agent read-only recon fan-out
  (adversarial statement-verify + Mathlib-lemma scout + wiring/architecture
  scout) confirmed both spectrum inclusions before any Lean was written, pinned
  the exact lemma names (`lp.single_apply_self`, `lp.coeFn_smul`,
  `Submodule.coe_eq_zero`, `lp.eq_zero_iff_coeFn_eq_zero`), and correctly
  recommended *deferring* a `TestablePrediction` wrapper as vacuous dressing
  (the spectrum is a pure theorem, not a theory-vs-experiment pair).
- **Worked:** the recon's gap-statement strengthening — adding `z.im = 0`
  (eigenvalues are real) made `numberOperator_spectral_gap` strictly stronger
  than the bare `1 ≤ z.re` for a one-line cost.
- **Didn't (first pass):** three build errors, all mechanical — (a) a `show`
  left lp-family metavariables, (b) `rw [numberOperator]` can't rewrite a `def`,
  (c) `lp.single_apply_ne 2 k a` couldn't infer the `lp` family. Fixes:
  explicit `rfl`-coercion `have hcoe`, definitional `rfl`-equality to `diagOp`
  instead of `rw` on the def, and `simp [lp.single_apply, Pi.single_eq_of_ne]`
  which unifies against the goal.

## Proof patterns discovered

- **Point spectrum on a core vs. full spectrum on the closure.** For an
  unbounded `T` defined on a dense core, the *point* spectrum is well-posed
  directly (eigenvectors are core elements), but `resolventSet`/`spectrum` (which
  demand `(T − z)` bijective `domain → H`) are degenerate on the core — `(T − z)`
  maps a finite-support core into finite-support, never onto `H`. Full spectrum
  is a fact about the closure. *Read the point spectrum off the core; defer the
  full spectrum to the closure.*
- **The coercion-reduction `have`.** When `↑⟨v, h⟩ : H` (a subtype element
  coerced back) blocks `rw`/`simp` pattern-matching despite being defeq to `v`,
  name the equality `have hcoe : (↑⟨v, h⟩ : H) = v := rfl` and `rw [hcoe]`. This
  surfaces the underlying vector for downstream rewriting.
- **Unfold a `def` by `rfl`-equality, not `rw`.** `rw [someDef]` fails on a
  plain `def`; `have h : lhs = rhs := rfl; rw [h]` (or `exact`) routes around the
  missing equation lemma.

## Difficulty calibration

Predicted: a clean, single-iteration in-house build (the recon de-risked it to
"elementary, both inclusions, no spectral theorem"). Actual: matched — the math
landed exactly as reasoned; only mechanical Lean-elaboration friction (3 errors,
all coercion/def-unfolding) cost iterations. Calibration: accurate.

## Literature

- **E. Nelson**, *Analytic vectors*, Ann. of Math. **70** (1959), 572–615 — the
  analytic-vector criterion for essential self-adjointness (exercised at this
  operator in s585; *not* used by the spectrum results here).
- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I: Functional
  Analysis*, ch. VII — point/continuous/residual spectrum decomposition; the
  point spectrum as the eigenvalue set.
- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics II: Fourier
  Analysis, Self-Adjointness*, X.39 — the number operator on the finite-particle
  domain and its essential self-adjointness; the harmonic-oscillator occupation
  spectrum `{0, 1, 2, …}`.
- Background on diagonals/spectra of self-adjoint operators on separable
  infinite-dimensional Hilbert space (the broader context for "which sequences
  arise as diagonal eigenvalue sets"): *Diagonals of self-adjoint operators with
  finite spectrum* ([arXiv:1302.5106](https://arxiv.org/pdf/1302.5106)) and
  *Diagonals of self-adjoint operators II: Non-compact operators*
  ([arXiv:2304.14468](https://arxiv.org/pdf/2304.14468)).

## Formalization insights

The decisive realization mid-build: the `resolventSet` of `Spectrum.lean` is
*empty* for the un-closed `diagOp`, because `shiftByScalar z` on the
finite-support core is never surjective onto `ℓ²`. So `spectrum (diagOp lam)`
as currently defined would be all of `ℂ` — a degenerate, dishonest "full
spectrum." The honest object on the core is the **point** spectrum, which this
module establishes; the honest full spectrum is `σ(D̄)` for the self-adjoint
closure. This is now documented in the module docstring to spare a future
session a doomed attempt — the same "name the gate / name the obstruction"
discipline that paid off in s580.

## In plain language
Picture a long rack of independent kitchen scales, one per direction, each stamped with its own fixed multiplier on the dial. Put a weight on a single scale and the machine hands it back unchanged except scaled by that scale's number — so the only inputs that come out as clean scaled copies of themselves are the single-scale ones, and the set of allowed multipliers is just the list of numbers stamped on the dials, read straight off without any heavy solving. This session proved exactly that for such a machine, and for the counting version whose dials read 0, 1, 2, 3, ..., it showed the ground setting is 0, the next rung up is 1, and the step between them is exactly one — no bigger, no smaller.
Analogy confidence: 82/100

## How this connects to the mass gap

The Yang-Mills mass gap *is* a spectral statement: a gap above the ground state
in the spectrum of an unbounded energy (Hamiltonian) operator. This session
proves, for a concrete unbounded operator, exactly that *shape* of fact —
discrete spectrum, identified ground state, an exactly-known gap — using only
elementary diagonal structure and the project's own `pointSpectrum` machinery,
with a verified clean kernel footprint. It is a worked miniature of the real
target: not the gap of `H_{YM}`, but a fully honest, axiom-free instance of
"discrete spectrum, ground state, gap = 1" on a genuinely unbounded operator.

## What should happen next

- **The Fock number operator** (carry-forward #6): build `N` on `BoseFockSpace`
  as `n · id` on the `n`-particle sector, then transport these spectrum results
  (`σₚ(N) = ℕ`, ground state, gap) onto the physically-anchored Fock space. More
  glue (sector bookkeeping) than the abstract `ℓ²` instance.
- **The full spectrum via the closure.** Construct `D̄` (self-adjoint via
  `diagOp_isEssSelfAdjoint`) and the bounded resolvent `(D̄ − z)⁻¹` =
  diagonal `1/(λₖ − z)` for `z ∉ closure {λₖ}`, yielding `σ(D̄) = closure {λₖ}`.
  This is the honest full-spectrum statement and a real multi-session build.
- The open-sorry counter is unchanged at 11 — say so loudly: this is charter
  construction, real work that by design does not move the visible counter. The
  axiom footprint and the build are the certificate.

## Open questions

- Is exposing `σₚ(N) = ℕ` enough of a "spectral gap" anchor to wire into the
  `Targets/SpectralGapHierarchy.lean` or `MassGap` definitions as a worked
  example, or does that require the closure's full spectrum first?
- The reverse-inclusion argument used `ℂ` being a field (no zero divisors) at
  the support index. Does the same pattern generalize verbatim to a
  Hilbert-basis multiplication operator on an arbitrary separable `H` (the s584
  carry-forward generalization), or does the lack of a canonical index set
  obstruct the `lp.single` evaluation?

## Sorry status changes

None. 11 open / 812 done unchanged — the new theorems are sorry-free *additions*
that close no pre-existing sorry, so the counters do not move (charter
construction, as predicted by carry-forward #13).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (new, 11
  theorems, sorry-free, axiom-clean)
- `PhysProof.lean` (aggregator import, line 336)

## Session audit

- Full build: green (8567 jobs), all linting checks passed.
- `assert_no_sorry` regression guards on all 11 theorems.
- `#print axioms`: clean (`propext, Classical.choice, Quot.sound` only).
- Recon fan-out (3 read-only agents) verified statements before the build.

## Activity log highlights

session_start → strategy (objective + recon plan) → 3-agent recon → 11-theorem
build → 3 mechanical fixes → green module → clean axiom footprint verified →
real-spectrum corollary → closure-subtlety documented → full build green.
