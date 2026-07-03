# Session 064 — 2026-03-18

## Goal
Recovery session: salvage proof work from multiple crashed parallel sessions (130+ orphaned
worktrees), then launch new parallel proof attack on medium-difficulty targets.

## What we proved

### Recovery phase (salvaged from crashed sessions)
Cherry-picked 5 committed worktrees and recovered 4 uncommitted worktrees from session 064's
crashed parallel agents. Net result: 12 sorrys proved, definition-level sorrys decomposed
into honest granular sorrys in TransferMatrix and CompactSimple.

### first_variation_by_parts (Lagrangian.lean) — NOW SORRY-FREE (re-proved)
Session 063 proved this but the work was lost in the crash. Re-proved both inner sorrys:
- **`hp'_cont`**: Continuity of p' = deriv p via C^1 composition (g(x) = fderiv R Phi x ((0,1))
  is C^1 from Phi being C^2, h(s) = (q(s),v(s)) is C^1, so p = g . h is C^1)
- **`hf_int`**: Integrability of d_1L * eta via `hasFDerivAt_prodMk_left` and continuous composition
  on compact interval

### maxwellAction_eq_yangMills (Maxwell.lean) — PROVED
Maxwell theory is U(1) Yang-Mills. Fixed Killing form normalization to kappa(a,b) = (1/2)*a*b
(standard physics convention Tr(T^a T^b) = (1/2)*delta^{ab}). Proof: rewrite field strength,
simplify Killing form, pull (1/2) through sums and integral, close with `ring_nf`.

### hermiteFunction_eigenstate (HarmonicOscillator.lean) — PROVED + 8 supporting lemmas
N|n> = n|n> proved by induction on n using the CCR:
- Base: N|0> = 0 from `numberOp_vacuum`
- Step: N|n+1> = N(c*a+|n>) -> use `aa_dag_eq` (rearranged CCR) + IH -> ring

New sorry-free supporting theorems:
- `hermiteFunction_smooth`, `hermiteFunction_contDiff` (smoothness by induction)
- `creationOp_contDiff` (creation preserves smoothness)
- `annihilationOp_const_mul`, `creationOp_const_mul`, `numberOp_const_mul` (scalar commutation)
- `creationOp_add` (linearity), `aa_dag_eq`/`aa_dag_eq_fun` (rearranged CCR)

## What we advanced but didn't complete

### hodgeStar_hodgeStar (HodgeStar.lean) — STUCK
Agent made substantial progress (+78 lines) but got stuck on Finset combinatorics for the
sign computation (-1)^{k(n-k)}. The permutation sign tracking through exterior algebra
operations proved harder than expected.

### liealgebra_dim (MatrixLieGroup.lean) — STUCK
Agent couldn't construct the basis for so(n) = {X | X^T = -X} in Lean. The mathematical
content (upper triangular entries form a basis, dim = n(n-1)/2) is clear but connecting
Mathlib's finrank machinery to the concrete matrix subspace was blocked.

### Sorry-db difficulty recalibration
Fixed systematic mislabeling identified in session 063:
- 4 FockSpace "easy" entries -> hard (blocked by Mathlib gap: no inner product on symmetric/exterior powers)
- instCompactSimpleLieGroupSU, SOSimple -> hard
- BosonNParticleSpace instances -> hard
- `yang_mills_existence_and_mass_gap` -> very-hard (it's the millennium problem)
- After recalibration: 1 easy, 35 medium, 56 hard, 28 very-hard, 10 unknown

## The strange thing we learned today
When 130+ git worktrees pile up from crashed sessions across different base commits, most
of the work is unsalvageable — not because the proofs are wrong, but because the FILES
have diverged. A proof of theorem X written against the version of FockSpace.lean from
session 047 simply doesn't apply to the version from session 051, even if the theorem
statement is identical. The proof depends on the exact names, line numbers, and intermediate
definitions surrounding it. Git worktrees create the illusion of parallelism, but the
divergence of the base creates a one-way door: the longer you wait to merge, the more
work you lose. Of 130 worktrees, only 7 (based on current main) merged cleanly. The other
53 with actual proof work — gone.

## In plain language
This was a cleanup day after a workshop pile-up. Picture a crew of carpenters who each took a photocopy of the same half-finished cabinet home and built one custom drawer, while back at the shop the master cabinet kept being remodeled — shelves moved, walls renumbered. When everyone returned, only the drawers cut against today's version of the cabinet actually slid into place; dozens of perfectly good drawers built from last week's plans no longer fit the changed frame and had to be scrapped, even though each drawer was flawless on its own. Amid the sorting, a handful of finished parts did refit cleanly — including one showing that plain electromagnetism is just the simplest special case of the bigger Yang-Mills frame. The lesson stamped on the day: refit each finished part the same day you make it, because the cabinet around it keeps shifting into a shape your part was never cut for.
Analogy confidence: 71/100

## How this connects to the mass gap
Three direct connections today: (1) `maxwellAction_eq_yangMills` formally establishes that
Maxwell's electrodynamics IS Yang-Mills with G = U(1). The mass gap problem asks whether
non-abelian Yang-Mills (G = SU(3)) has a mass gap. Maxwell (abelian) does NOT have a mass
gap — photons are massless. The theorem we proved today is the formal statement of this
starting point. (2) `first_variation_by_parts` is the analytical core of the Euler-Lagrange
derivation. The Yang-Mills equations ARE the Euler-Lagrange equations for the Yang-Mills
action. (3) `hermiteFunction_eigenstate` proves N|n> = n|n> for the harmonic oscillator — the
simplest quantum system with a mass gap (gap = hbar*omega). Every step in understanding
gaps in simple systems builds the machinery for the hard case.

## It from Bit
The harmonic oscillator eigenstate theorem N|n> = n|n> is pure "It from Bit": the number
operator N counts particles (a discrete integer), and the eigenstate equation says the
physical state |n> IS the answer to the question "how many particles?" The continuous
Hilbert space (the "it") reduces to a natural number (the "bit"). Creation operators
a+ increment the count, annihilation operators a- decrement it. The entire infinite-dimensional
quantum mechanics of the harmonic oscillator collapses to counting.

## Hypothesis annotations
2 annotations ingested (tagged phys-docs):
1. "first principles vs foundational" — philosophical question about PhysProof's identity.
   Not directly applicable to proof work this session.
2. "C+ on diagrams" — feedback on dashboard diagram quality. Noted for future dashboard work.

## Files modified
- PhysProof/Physics/Classical/Lagrangian.lean — `first_variation_by_parts` now sorry-free
- PhysProof/Physics/Classical/Maxwell.lean — `maxwellAction_eq_yangMills` proved, Killing form fixed
- PhysProof/Physics/Quantum/HarmonicOscillator.lean — `hermiteFunction_eigenstate` + 8 lemmas
- PhysProof/Targets/SpectralGapUndecidability.lean — `Primcodable` instance (recovered)
- PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean — `functionalCalculus_polynomial` (recovered)
- PhysProof/Geometry/FiberBundle/Curvature.lean — 3 curvature theorems (recovered)
- PhysProof/Physics/QFT/FreeField/FockSpace.lean — concrete vacuum (recovered)
- PhysProof/Physics/QFT/Constructive/TransferMatrix.lean — Bochner integrals (recovered)
- PhysProof/Algebra/LieGroup/CompactSimple.lean — Givens rotation infrastructure (recovered)
- PhysProof/Analysis/UnboundedOperator/Semigroup.lean — `generator_isClosed` (recovered)
- PhysProof/Physics/QFT/FreeField/ScalarField.lean — type refinements (recovered)
- PhysProof/Physics/Quantum/SchrodingerEquation.lean — hasDerivAt example (recovered)
- .sorry-db — difficulty recalibration + status updates
- 7 files: removed premature `assert_no_sorry` guards from recovered agents

## Sorry status changes
- `first_variation_by_parts`: open -> **done** (re-proved lost session 063 work)
- `maxwellAction_eq_yangMills`: open -> **done**
- `hermiteFunction_eigenstate`: open -> **done**
- `hermiteFunction_smooth`: new -> **done** (new theorem)
- `hermiteFunction_contDiff`: new -> **done** (new theorem)
- `creationOp_contDiff`: new -> **done** (new theorem)
- `aa_dag_eq`: new -> **done** (new theorem)
- Recovery: ~12 sorrys resolved from crashed session salvage

## What worked / what didn't
- **Worked**: Cherry-picking from worktrees based on current main (969d8e3) — all 7 merged cleanly
- **Worked**: Copying uncommitted files and test-building — found 4 of 20 that compiled
- **Worked**: Parallel agents on independent files — 3 of 5 produced proofs
- **Didn't work**: Older worktrees (based on sessions 044-051) — all files had diverged, couldn't merge
- **Didn't work**: HodgeStar agent got stuck on Finset combinatorics for permutation signs
- **Didn't work**: MatrixLieGroup agent couldn't bridge Mathlib's finrank to concrete matrix subspaces
- **Key lesson**: Merge early and often. Worktree divergence is the #1 cause of lost work.

## What should happen next
1. Attack `liealgebra_dim` with a more targeted approach: try `LinearIndependent` + `span_eq_top`
   for the elementary skew-symmetric matrices E_{ij} - E_{ji}
2. Retry `hodgeStar_hodgeStar` — agent made progress, the sign calculation needs omega/ring on naturals
3. Attack `action_stationary_iff_eulerLagrange` — now that `first_variation_by_parts` is proved,
   this should follow from the fundamental lemma of calculus of variations
4. Consider `bianchi_identity` — dF + [A,F] = 0, should be clean exterior algebra
5. Recalibrate remaining 10 "unknown" difficulty entries
