# Session 215 Journal

**Date:** 2026-04-16
**Type:** Autonomous proof loop (continuation, brute-force Mathlib blockers)
**Budget:** 69% used of 5h window (with 4 background agents launched)

## Goal

Continue brute-forcing Mathlib blockers from session 214. Primary focus:
complete the FockSpace Inner Product Space construction (`bosonSectorCore`
fields, fermion inner product). Secondary: attack other tractable targets.

## What we proved

### bosonSectorCore: 3 fields proved (add_left, smul_left, conj_inner_symm)

Building on session 214's `bosonSymInner` definition, proved the three
algebraically-derivable InnerProductSpace.Core fields:

- **add_left**: Trivial — `conjGramOnSym_left h z` is an AddMonoidHom, so
  `map_add` gives additivity immediately.
- **smul_left**: Via `conjGramOnSym_left_smul` helper — uses quotient
  induction + PiTensorProduct induction to show the conjugate-scalar
  property `φ(r • x) = star(r) * φ(x)` from the liftAddHom construction.
- **conj_inner_symm**: Via `conjGramOnSym_left_conj_symm` helper — double
  quotient + double PiTensorProduct induction, reducing on generators to
  `bosonGramPerm_conj` (star of permanent swaps arguments).

5 new helper lemmas added.

### fermionSectorCore: approach validated (not yet merged)

Launched a worktree agent that built the complete fermion inner product
using the Gram determinant via `AlternatingMap` + Mathlib's
`exteriorPower.alternatingMapLinearEquiv`. The agent proved:
- `fermionGramDet`: determinant of the Gram matrix
- `fermionGramAlternating_right`: alternating map in second argument
- `fermionGramLinear_right`: lift to exterior power
- `fermionGramDet_conj`: conjugation symmetry
- `fermionSectorInner`: full inner product
- `add_left`, `smul_left` for the Core

Build succeeded in the agent's worktree but has ~10 Mathlib API mismatches
when merged into the main tree (`updateColumn`→`updateCol`, `Function.update` API
differences, `conjTranspose` notation). Next session: fix these API calls.

## Sorry status changes

- bosonSectorCore: sorry_count 5 → 2 (add_left, smul_left, conj_inner_symm proved)

Sorry count: 33 open, 652 done (net: 0 new, but 3 field sorrys eliminated
within the def — these are sub-sorry level, not tracked as separate entries).

## What worked

- **Cascading from session 214's bosonSymInner.** The 3 Core fields proved
  in this session were direct consequences of the infrastructure built in
  session 214. The proofs were short (5-20 lines each) because the
  liftAddHom construction encoded the algebraic properties.

- **The fermion approach via AlternatingMap.** Using Mathlib's
  `exteriorPower.alternatingMapLinearEquiv` (the alternating universal
  property) is the right tool. For the first argument, the conjugation
  trick works identically to the boson case. The agent validated this
  end-to-end.

## What didn't work

**Merging worktree agent code.** The fermion agent's code was built from
the pre-session-215 commit (missing the `bosonSectorCore` improvements) and
used slightly different Mathlib API names. The merge failed with ~10
API mismatches. Lesson: worktree agents that modify the same file as the
main session need careful merge handling.

**`re_inner_nonneg`.** Investigated three approaches:
1. Simple PiTensorProduct induction — fails because cross terms can be
   negative (Cauchy-Schwarz chicken-and-egg).
2. TensorPowerHilbert embedding — needs 200+ lines of bridge infrastructure.
3. Schur product theorem — the mathematically correct approach (Hadamard
   product of PSD Gram matrices → PSD permanent kernel) but requires
   formalizing the Schur product theorem from scratch.

All three need substantial new infrastructure. Classified as blocked.

## Key discoveries

**Schur product theorem for permanent non-negativity.** The permanent of
a PSD Hermitian matrix is nonneg because: for each permutation σ, the
matrix M^σ_{ij} = ∏_k ⟨(f_i)_k, (f_j)_{σ(k)}⟩ is a Hadamard product of
n Gram matrices (each PSD). By the Schur product theorem, Hadamard of PSD
= PSD. The permanent Gram matrix G = Σ_σ M^σ is a sum of PSD matrices,
hence PSD. This is the correct proof for `re_inner_nonneg`.

**Mathlib CFC for `spectralPVM`.** The Explore agent confirmed that Mathlib
has all the pieces: `cfcHom` (star-algebra homomorphism from C(spectrum) to
operators), Riesz-Markov-Kakutani (functional → measure), CFC integration
(commutativity). No pre-built PVM exists, but assembly is ~200 lines.

## In plain language
This session builds a rule for scoring how much two whole clusters of particles overlap, assembled from a grid of pairwise overlap scores between the individual particles in each cluster — like rating how well two dinner parties mesh by first tabulating how well each guest from one party gets along with each guest from the other. For a cluster of interchangeable bosons you total every possible guest-pairing (a "permanent"); for fermions you use a signed total (a "determinant") that flips whenever two guests swap seats, which is exactly the no-two-alike exclusion rule. The session nailed down the housekeeping properties this scoring must obey — merging two guest lists adds their scores, rescaling one list rescales the score, and reading the two parties in the opposite order gives the mirror-image score — and mapped out (but did not yet finish) the argument that a cluster scored against itself can never come out negative, by stacking guaranteed-nonnegative building blocks.
Analogy confidence: 82/100

## What should happen next

1. **Fix fermion API (10 calls):** Port the agent's `fermionSectorCore` code
   to the correct Mathlib v4.30 API. The framework compiles in the worktree;
   just needs `updateCol`, `Function.update`, `conjTranspose` fixes.

2. **Prove re_inner_nonneg via Schur product:** Build `Matrix.hadamard_posSemidef`
   (Hadamard product of PSD matrices is PSD, ~30 lines), then apply to the
   permanent Gram matrix.

3. **Spectral cluster restructure:** The FALSE sub-statement in
   `ib_resolvent_left_inverse` needs the proof rewritten to use direct
   norm-difference bound instead of the stepApprox decomposition.

4. **spectralPVM construction:** Use CFC + Riesz-Markov to build the PVM
   for bounded self-adjoint operators (~200 lines).

## Literature

No external references needed. All approaches use standard functional
analysis (Reed & Simon Vol. I-II) and linear algebra (Schur product theorem,
1911).
