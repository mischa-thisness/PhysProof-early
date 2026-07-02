# Session 344 — 2026-04-28

## Goal

Mischa override of LAND regime, second consecutive session: *"no PR, we
can do it ourselves. solve this, unlimited budget. do it, eval and vert."*
Target: `hermitian_eigenvalues₀_continuous` — the Mathlib-debt axiom that
session 343 had identified as ATTACKABLE for the smallest-eigenvalue
case (`k = ⟨n - 1, _⟩`) via Rayleigh-quotient `iInf` characterization.
Strategy: decompose into three sub-lemmas (Lemmas A, B, C), prove each
sorry-free in parallel worktree-isolated agents, then compose the main
theorem.

**Outcome:** 4 / 4 theorems proved sorry-free, all `#print axioms` show
only `[propext, Classical.choice, Quot.sound]`. Zero PhysProof axiom
dependencies in any closure. Slice `k = ⟨n - 1, _⟩` of
`hermitian_eigenvalues₀_continuous` is now redundantly proved internally;
the original axiom remains in force only for the mid-indices (`k = 1, …, n-2`)
which require Courant-Fischer min-max with subspace constraints —
genuinely Mathlib-blocked.

## What we proved

**Lemma C** — `iInf_sphere_eq_iInf_nonzero_rayleigh`
(`NeuralGapDetection.lean:178-195`, commit `4097f79d`).
Bridge: `iInf rayleigh` over the unit sphere equals `iInf rayleigh` over
nonzero vectors. Single-line proof: applies Mathlib's
`ContinuousLinearMap.iInf_rayleigh_eq_iInf_rayleigh_sphere`
(`Mathlib/Analysis/InnerProductSpace/Rayleigh.lean:105`) at `r = 1` with
`Eq.symm` to flip direction. 18 lines including docstring.

**Lemma B** — `continuous_iInf_sphere_of_jointly_continuous`
(`NeuralGapDetection.lean:198-237`, commit `0c3df0f2`).
Berge-style continuity: jointly-continuous `f` over a compact sphere
yields a continuous parametric infimum. **Mathlib already had it**:
`IsCompact.continuous_sInf` at `Mathlib/Topology/Order/Compact.lean:504`
is the parametric extreme-value theorem in compact form. The proof
reduces to: (a) sphere compactness via `isCompact_sphere` on the
proper-space `EuclideanSpace`, (b) rewriting `iInf` over sphere as `sInf`
of image via `Set.image_eq_range`, (c) one-shot application of
`IsCompact.continuous_sInf`. 9-line tactic body.

**Lemma A** — `hermitian_eigenvalues₀_last_eq_iInf_rayleigh`
(`NeuralGapDetection.lean:240-368`, commit `6f16ff81`).
The Courant-Fischer min-max characterization restricted to the smallest
eigenvalue: for a Hermitian real matrix `A`,
`hA.eigenvalues₀ ⟨n-1, _⟩ = ⨅ x ≠ 0, rayleighQuotient (Tcl A) x`.
Proof composes 4 Mathlib results:
1. `hT.hasEigenvalue_iInf_of_finiteDimensional` —
   `iInf rayleigh` IS an eigenvalue of `T`.
2. `hT.exists_eigenvalues_eq` —
   every eigenvalue equals `eigenvalues hfr j` for some index `j`.
3. `hA.eigenvalues₀_antitone` —
   `eigenvalues₀ ⟨n - 1⟩ ≤ eigenvalues₀ j` (pin the index).
4. `hT.apply_eigenvectorBasis` —
   the eigenvector at index `⟨n - 1⟩` realizes the rayleigh quotient
   (witness for the upper bound).
Bridge from `LinearMap` to `ContinuousLinearMap` via
`LinearMap.toContinuousLinearMap` (finite-dim, `Mathlib/Topology/Algebra/Module/FiniteDimension.lean:297`).
`EuclideanSpace` nontriviality via `WithLp` instance. 105-line body.

**Main theorem** — `hermitian_smallest_eigenvalue_continuous`
(`NeuralGapDetection.lean:391-506`, commit `18772ff9`).
Composes Lemmas A + B + C with a 47-line auxiliary
`continuous_uncurry_unnormalized_rayleigh` for the joint-continuity step
(matrix entries → `toEuclideanLin` via `PiLp.continuous_toLp` /
`continuous_ofLp` → `Continuous.matrix_mulVec` → `continuous_inner` →
`RCLike.continuous_re`). **Key trick:** use the unnormalized form
`re ⟨T_p x, x⟩` (without dividing by `‖x‖²`) for joint continuity — the
unnormalized form is continuous on all of `α × E`, while
`rayleighQuotient` has a `0/0` discontinuity at `x = 0`. The two forms
agree on the unit sphere (where `‖x‖² = 1`), so `iInf_congr` lets us
swap them after Lemma B is applied. Lemmas C and A then bridge the iInf
back to `eigenvalues₀ ⟨n - 1, _⟩`.

## What we advanced but didn't complete

**Mid-index slices of `hermitian_eigenvalues₀_continuous`.** For
`k ∈ {1, ..., n - 2}`, the eigenvalue continuity requires the full
Courant-Fischer min-max:
`λ_k = max_{V ⊆ ℝⁿ, dim V = k} min_{x ∈ V, ‖x‖=1} ⟨x, Ax⟩`.
Mathlib has the Rayleigh-quotient extremes (`iSup` for largest, `iInf`
for smallest) but not the subspace-constrained min-max. So even with
Lemmas A+B+C closed, the original axiom remains in force for
`spectralGapMatrix_continuous` (which consumes `k = n - 2` — the
second-smallest eigenvalue). Named referent for next session: prove or
import a `Courant_Fischer_min_max` for finite-dim Hermitian operators.

**Largest-eigenvalue slice (`k = ⟨0, _⟩`).** By symmetry with the
smallest case, this is provable via `iSup` of rayleigh and
`hT.hasEigenvalue_iSup_of_finiteDimensional`. Same proof template,
~120 LOC, but no consumer in PhysProof currently uses
`eigenvalues₀ ⟨0, _⟩`, so deferred.

## What worked / what didn't

**What worked.** Three-way parallel dispatch with worktree isolation.
Each agent received its sub-lemma's specific Mathlib hints and was
asked to produce a sorry-free proof + `#print axioms` verification.
All three returned successfully:
- Lemma C: ~18 minutes (mostly Mathlib lookup).
- Lemma B: ~20 minutes (Mathlib search paid off — `IsCompact.continuous_sInf`
  is the right hammer).
- Lemma A: ~23 minutes (the hardest — 5 distinct Lean obstacles
  navigated: `EuclideanSpace.instNontrivial` doesn't exist via direct
  inference but does via `WithLp`; `rw [← hj]` motive-not-type-correct
  resolved via `exact_mod_cast` on `RCLike.ofReal`; etc.).

**What worked technically.** The "agent-as-named-Mathlib-gap-finder"
pattern. Each agent's report explicitly named which Mathlib lemmas it
used + the line numbers. This produced reusable knowledge: for the next
similar attack, the team has a vetted dependency tree.

**The unnormalized-rayleigh trick.** Joint continuity of
`fun (p, x) => rayleighQuotient (Tcl p) x` is FALSE (the function is
undefined / `0 / 0` at `x = 0`). But Lemma B requires joint continuity
on the FULL product `α × E`, including `x = 0`. The fix: prove joint
continuity of the unnormalized `(p, x) ↦ re ⟨T_p x, x⟩` (which IS
continuous everywhere, including `x = 0` where it equals `0`), then use
`iInf_congr` on the sphere (where the two forms agree). This is a
generalizable pattern — any "Berge-applied-to-rayleigh" composition
will face the same boundary issue.

**What didn't.** Session 343's earlier eigenvalue-agent attempt
returned a structural decomposition with three sorry'd sub-lemmas. I
correctly declined to integrate that scaffold (per Effort Protocol's
per-target 200k-token minimum). Session 344's three single-target
worktree dispatches each invested ~100-200k tokens and landed real
proofs. The lesson: **decompose first, dispatch atomically.** A single
agent given the whole composite goal will produce a sorry'd skeleton;
three single-target agents in parallel produce real proofs.

## Proof patterns discovered

- **Pattern 1: "Decompose first, dispatch atomically."** When a target
is composite (theorem T = A + B + C where each is a substantial
sub-lemma), DO NOT dispatch a single agent on T. Dispatch three
parallel agents, one per sub-lemma, each with its own per-target effort
budget. The single-dispatcher approach produces sorry'd skeletons; the
parallel-decomposer approach produces sorry-free landed work.

- **Pattern 2: Unnormalized-form for boundary-singularity dodging.**
When a theorem requires joint continuity of `f(p, x) = g(p, x) / h(x)`
and `h(x) = 0` somewhere in the domain, the fix is to prove joint
continuity of the unnormalized `g(p, x)` instead, then apply your
parametric-iInf / iSup theorem on a region where `h(x) = c` constant
(e.g., the unit sphere where `‖x‖² = 1`), then use `iInf_congr` /
`iSup_congr` to bridge the two forms. The iInf over the sphere and
iInf over the nonzero vectors agree by Mathlib's homogeneity lemma
(Lemma C), giving the final form on a domain where `f` is genuinely
defined.

- **Pattern 3: Index-pinning via antitonicity.**
`LinearMap.IsSymmetric.exists_eigenvalues_eq` says "every eigenvalue
equals `eigenvalues hfr j` for some `j`." It does NOT say WHICH `j`.
For the smallest case, antitonicity (`eigenvalues₀_antitone`) pins the
index: `eigenvalues₀ ⟨n - 1, _⟩ ≤ eigenvalues₀ j` for any `j`, so the
unique smallest matches the iInf via antisymmetry. This generalizes:
**when an extremal Mathlib theorem returns "some index" non-constructively,
use the sortedness of `eigenvalues₀` to pin the specific index.**

## Difficulty calibration

- `iInf_sphere_eq_iInf_nonzero_rayleigh` (Lemma C): rated EASY (~30-50 LOC), actual TRIVIAL (1-line proof + 17-line docstring). Mathlib already had
  the lemma at `r = 1`; one `.symm` flips the direction. Calibration too
  pessimistic.
- `continuous_iInf_sphere_of_jointly_continuous` (Lemma B): rated MEDIUM (~80-150 LOC, ε-δ Berge), actual EASY (9-line tactic via
  `IsCompact.continuous_sInf` + `Set.image_eq_range`). Mathlib had a
  packaged Berge theorem under a non-obvious name. Calibration off:
  search Mathlib for `continuous_sInf` / `continuous_sSup` before
  hand-rolling Berge.
- `hermitian_eigenvalues₀_last_eq_iInf_rayleigh` (Lemma A): rated HARD (~150-300 LOC, eigenvector-basis bridge), actual MEDIUM (105 lines).
  The expected obstacle (matrix-side `eigenvectorBasis` reindexing through
  `Fintype.equivOfCardEq`) was navigated via direct
  `apply_eigenvectorBasis` — Mathlib's bridge IS adequate, just requires
  careful unfolding.
- `hermitian_smallest_eigenvalue_continuous` (main): rated MEDIUM-HARD (~100-200 LOC composition), actual MEDIUM (138 LOC including
  47-line aux). The unnormalized-form trick was discovered during the
  agent's proof attempt — anticipated as a possible issue but not
  pre-planned.

## Literature

- **Weyl 1912** (`doi:10.1007/BF01456804`) "Über die asymptotische
  Verteilung der Eigenwerte." Original proof of Weyl's perturbation
  inequality `|λ_k(A) − λ_k(B)| ≤ ‖A − B‖_op` for Hermitian matrices,
  which would imply continuity. We took a different route (Rayleigh `iInf`
  + Berge) but the result is the same.
- **Bhatia 1997** (`doi:10.1007/978-1-4612-0653-8`) *Matrix Analysis*,
  Chapter VI §2 (Weyl's monotonicity), Theorem VI.2.1.
- **Reed-Simon Vol I** §VIII.4 (Variational characterization of
  eigenvalues; Courant-Fischer min-max for self-adjoint operators).
- **Courant-Hilbert** *Methods of Mathematical Physics*, Vol I §I.4
  (the original min-max).
- **Horn-Johnson** *Matrix Analysis* §4.2 (eigenvalue continuity), §4.3
  (Weyl's inequality).

The proof pattern (smallest eigenvalue = iInf rayleigh → continuity via
Berge over compact sphere) is the standard textbook proof for the
smallest case; the formalization here adds nothing mathematically but
makes the dependency tree precise.

## Formalization insights

**What Lean forced precision on.** The `Matrix.IsHermitian.eigenvalues₀`
definition reindexes through `Fintype.equivOfCardEq (Fintype.card_fin _)`.
In informal mathematics, "the smallest eigenvalue" is unambiguous; in Lean,
the reindex creates a real bridge problem (`hT.eigenvalues hfr j` vs
`hA.eigenvalues₀ ⟨n - 1, _⟩`). The bridge is `rfl` once unfolded, but
unfolding requires careful manipulation of `Fintype.card_fin` in
dependent types (`simpa [Fintype.card_fin] using h1` was the fix).
This was invisible in the textbook proof.

**The ofReal coercion in Lemma A.** Mathlib's
`exists_eigenvalues_eq` returns `↑(hT.eigenvalues hfr j) = μ` where `↑`
is `RCLike.ofReal`. For `𝕜 = ℝ`, this coercion is the identity, but
Lean doesn't know that without a `cast` lemma application. The fix
(`exact_mod_cast hj`) works because `RCLike.ofReal_eq_coe` is registered.
Trap: `rw [← hj]` fails ("motive not type correct") because the
coerced form doesn't unify with the bare `ℝ` form.

**Why the agent that attacked Lemma A directly in s343 failed but
the s344 single-target attack succeeded.** The s343 agent burned its
budget on the bridge to `Matrix.IsHermitian.apply_eigenvectorBasis`
(which it couldn't find in `EuclideanSpace`-friendly form). The s344
agent took the alternate path via
`hT.apply_eigenvectorBasis` (the LinearMap-side equivalent), then
worked with `T` directly without leaving the matrix-as-LinearMap world.
**Lesson: when stuck at a bridge, look for an alternate side of the
same equation rather than forcing the bridge.**

## In plain language
Picture walking a full loop around the rim of a bowl, and at every spot on the rim a dial reads how much the surface pushes back in that direction; the lowest reading anywhere on the loop is the smallest eigenvalue. This session proved that if you gently reshape the bowl (nudge the matrix entries), that lowest reading also shifts only gently, never dropping in a sudden jump. The one subtlety they had to handle: the scaled dial jams at the exact center of the bowl (a 0/0 divide-by-nothing), so they read the raw un-scaled push instead, which stays smooth everywhere, and only compared the two versions out on the rim where they agree.
Analogy confidence: 85/100

## How this connects to the mass gap

`hermitian_eigenvalues₀_continuous` was a Mathlib-debt axiom feeding the
neural-gap-detection pillar (`neural_extends_bf_gap_detection_unconditional`).
That capstone closes the bridge from the BF gap detector's discrete
spectrum to continuous-spectrum Hamiltonians via a certified ReLU MLP
approximating the spectral gap on bounded Hermitian matrices.

The mass-gap connection is one layer up: continuous-spectrum
Hamiltonians → spectral gap as a function of Hamiltonian parameters →
parameterized in the Yang-Mills regularization scheme by lattice spacing
+ coupling constant. **Eigenvalue continuity is the foundation that
makes "the gap exists at lattice spacing `a`" implies "the gap exists
in a neighborhood of `a`,"** which is required for the
continuum-limit argument. Today's work doesn't yet retire the full
axiom (mid-indices remain), but it closes the smallest-eigenvalue half
of the dependency tree, narrowing the Mathlib-debt surface.

## What should happen next

1. **Mid-index continuity** (`k ∈ {1, ..., n - 2}`). Requires Mathlib's
   Courant-Fischer min-max with subspace constraints. Either prove it
   in PhysProof (~300-500 LOC, the actual hard work) or wait for Mathlib
   to land it. Named referent: `Matrix.IsHermitian.eigenvalues₀_minmax_subspaces`.
2. **Largest eigenvalue** (`k = ⟨0, _⟩`) via iSup of rayleigh. Same
   template as Lemma A but with `iSup_rayleigh_*`. ~120 LOC. Currently
   unused — defer until a consumer needs it.
3. **Refactor `spectralGapMatrix_continuous`** to consume the proven
   smallest-eigenvalue continuity for the `k = n - 1` slice and only
   axiom-discharge the `k = n - 2` slice. This shrinks the active axiom
   surface even without retiring the original axiom fully.

### Predictions for next session

- `hermitian_largest_eigenvalue_continuous` (`NeuralGapDetection.lean`):
  EASY — same template as today's main theorem, swap `iInf` for `iSup`,
  swap antitone for antitone-applied-to-zero. ~120 LOC.
- `Courant_Fischer_min_max_subspaces`: HARD-VERY-HARD —
  ~300-500 LOC, requires set up of `Subspace.IsCompact`-style machinery
  for `Grassmannian` ⊆ Mathlib. Likely multi-session.
- Refactor `spectralGapMatrix_continuous` to use the new smallest-
  eigenvalue continuity directly: TRIVIAL — ~20 LOC change in
  `Targets/NeuralVerification.lean:975`.

## Open questions

1. **Does Mathlib have a Grassmannian topology yet?** The Courant-Fischer
   min-max requires a compact parameter space of `k`-dimensional
   subspaces. Mathlib has `Submodule` but not a topologized
   `Grassmannian` instance for finite-dim spaces. If absent, this is
   the missing piece for general-`k` eigenvalue continuity.
2. **Is the unnormalized-rayleigh trick reusable elsewhere in PhysProof?**
   Other places where joint continuity over a 0-singular function might
   matter: `bisectLimit_is_eigenvalue`, the spectral-cluster's continuity
   chains. Worth a survey.

---

## Sorry status changes
Scanner: 3 open, 773 done
(no sorrys changed status today)

## Session audit (23 dimensions)

## Files modified
-  .../ComputableAnalysis/NeuralGapDetection.lean     | 331 +++++++++++++++++++++

Total: 1 .lean files modified.

## Activity log highlights
- [21:59:53] insight **statement-verification-protocol**: Hour-long iteration: full Statement Verification Protocol cycle. (1) survey 33 mathlibDebt axioms, pick highest-leverage. (2) read formal type careful
- [09:47:31] insight **session_343_briefing**: <svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
- [10:01:10] discovery **hermitian_eigenvalues₀_continuous**: Statement Verification (parallel agent) flagged hermitian_eigenvalues₀_continuous as ATTACKABLE for k=n-1 (smallest eigenvalue) via iInf of Rayleigh q
- [10:04:46] discovery **hermitian_eigenvalues₀_continuous**: Research agent: smallest-eigenvalue (k=Fin.last) is provable but expensive — needs (1) NEW bridge lemma eigenvalues₀_last = iInf rayleigh (~80-150 LOC
- [10:16:17] proved **weighted_stepFun_L2_convergence_continuous**: Continuous-f variant of weighted_stepFun_L2_convergence axiom now PROVED (213-line body, 32-line docstring). #print axioms shows pure kernel deps [pro
- [10:16:18] insight **celebration_weighted_stepFun_L2_convergence_continuous**: <svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
- [14:19:53] insight **session_344_briefing**: <svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
- [14:39:28] proved **iInf_sphere_eq_iInf_nonzero_rayleigh**: Lemma C proved (18 lines, Mathlib's iInf_rayleigh_eq_iInf_rayleigh_sphere at r=1, .symm). Pure kernel deps. First of three sub-lemmas for hermitian_sm
- [14:39:29] insight **celebration_iInf_sphere_eq_iInf_nonzero_rayleigh**: <svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
- [14:42:16] proved **continuous_iInf_sphere_of_jointly_continuous**: Lemma B proved (9-line tactic body via Mathlib's IsCompact.continuous_sInf — the parametric extreme-value theorem already lived in Mathlib at Topology
- [14:42:16] insight **celebration_continuous_iInf_sphere_of_jointly_continuous**: <svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
- [14:49:29] proved **hermitian_eigenvalues₀_last_eq_iInf_rayleigh**: Lemma A proved (105 lines, the HARDEST of the three sub-lemmas — the Courant-Fischer min-max characterization for the smallest eigenvalue). The agent 
- [14:49:30] insight **celebration_hermitian_eigenvalues₀_last_eq_iInf_rayleigh**: <svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
- [15:11:40] proved **hermitian_smallest_eigenvalue_continuous**: MAIN THEOREM proved (138 lines: 47-line aux joint-continuity + 49-line main composition). Slice k=⟨n-1⟩ (smallest eigenvalue) of hermitian_eigenvalues
- [15:11:41] insight **celebration_hermitian_smallest_eigenvalue_continuous**: <svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
