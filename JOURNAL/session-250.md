# Session 250 — 2026-04-20 — 12h autonomous campaign: attacking capstone `_unconditional` sorrys

## Goal

The user kicked off a 12-hour autonomous proof campaign
(2026-04-20 21:10 MDT → 2026-04-21 09:10 MDT) with a single mission:
close as many of the 15 open `_unconditional` companion sorrys as
possible with GENUINE proofs. Session 248's 3/4 "weak form" closures
that ignored their inputs are the explicit anti-pattern. Session
249's scalar Cybenko UAT (430 lines, 0 sorry, 0 contagion) is the bar.

## State at session start

- 15 open `_unconditional` sorrys, all `hard` or `millennium` difficulty,
  all 0 attempts (newly added in session 247).
- 691 done (genuine).
- Priority ranking top: `transferMatrix_positive` (score 30, LIKELY_TRUE),
  `lattice_to_wightman` (score 23, millennium, LIKELY_TRUE).
- Session 249 delivered `universal_approximation_scalar_unconditional`
  — this unlocks the multivariate UAT as a direct extension target.

## Strategy

The capstones cluster into four dependency chains:

1. **UAT chain** — `universal_approximation_scalar_unconditional`
   (session 249) → `universal_approximation_certified_unconditional`
   (multivariate Cybenko) → `neural_extends_bf_gap_detection_unconditional`
   (specialization to spectral gap function).
2. **OS/Wightman chain** — `transferMatrix_positive_unconditional`
   (spectral square root on L²(G^N, Haar)) → `lattice_to_wightman_unconditional`
   + `os_reconstruction_with_mass_gap_unconditional` +
   `OS_massGap_implies_Wightman_massGap_unconditional` +
   `wightman_to_haagKastler_unconditional`. Everything above the
   transfer matrix is Mathlib-blocked on Hilbert-Schmidt / spectral
   theorem for compact operators.
3. **CPT chain** — `cpt_theorem_unconditional` (Jost / Bargmann-Hall-
   Wightman) → `cpt_implies_equal_masses_unconditional`. The first is
   months of analytic-continuation work.
4. **Undecidability chain** — `spectral_gap_halting_reduction_unconditional`
   (Cubitt-Perez-Garcia-Wolf 146-page construction) → various
   yang_mills variants. Millennium-class.

The UAT chain is the only one whose ROOT is formalizable in a 12h window
with session 249's infrastructure. So I commit to attacking it: close
the multivariate UAT, which auto-unlocks the neural gap extension as a
direct specialization.

## Approach to multivariate UAT

Classical Cybenko 1989 / Hornik-Stinchcombe-White 1989 prove density of
the closure of span{σ(w·x + b)} in C(K) for K compact. For ReLU
activation (Leshno-Lin-Pinkus 1993), the same result holds. Three
candidate strategies for Lean formalization:

1. **Stone-Weierstrass + ridge decomposition** — use Mathlib's
   `subalgebra_topologicalClosure_eq_top_of_separatesPoints` to show
   polynomials are dense, then decompose polynomials into sums of
   ridge functions `(w·x)^k`, then scalar-UAT each ridge function.
   Advantage: uses existing Mathlib. Disadvantage: ~1000 lines.

2. **Simplicial PL interpolation** — grid K into small cubes,
   triangulate each cube into n! simplices, PL-interpolate f at
   grid vertices. Express the multivariate PL function as a depth-2
   ReLU network. Disadvantage: depth-2 networks only represent convex
   PL functions (differences-of-convex), general multivariate PL
   requires depth ≥ log n + 1. Formalizing depth-2 expressibility
   of the PL interpolant is technically subtle.

3. **Explicit coordinate-wise construction via Kolmogorov-Arnold** —
   uses φ_{p,q}(xᵢ) scalar functions and outer Φ_q. But Kolmogorov
   functions are not smooth, making uniform-continuity bounds awkward.

**Choice: Strategy 1 (Stone-Weierstrass + ridge).** Best Mathlib
coverage, clearest path, and reuses session 249.

## Execution plan

1. Dispatch a parallel Opus agent in an isolated worktree on the
   full multivariate UAT. Give it session 249's scalar UAT as a
   known building block, plus references to Mathlib Stone-Weierstrass.
   Budget: 3-4 hours of wall clock for this agent.
2. While the agent runs, I explore auxiliary targets: check whether
   any of the "ignored hypothesis" unconditionals (like
   `spectral_gap_hierarchy_unconditional`) are actually
   malformed statements that should be tagged rather than proved.
   Flag honestly; do not weak-form them.
3. On each wake-up: check agent progress, possibly dispatch a second
   agent on a smaller target, iterate.

## Budget and protocol

- 12h wall clock (2026-04-20 21:10 → 2026-04-21 09:10 MDT).
- Self-paced via ScheduleWakeup (1200-1800s idle, 270s active).
- Session cycles handled by `scripts/session-loop.sh resume` at
  budget ≥ 85%.
- Every 2-3 minutes of work: emit a dashboard event. Target 25-40
  per iteration.
- No Rule 5 weakening. No input-ignoring. POSTMORTEM before any
  new `sorry`. Effort Protocol ladder: ≥5 attempts / ≥3 strategy
  families / ≥3 probes / ≥1 Mathlib search / ≥200k tokens per target.

## Progress log

(Filled in as the campaign runs; will be rewritten when session closes.)

- 21:10 MDT: Campaign start. `make loop-start` invoked.
- 21:14 MDT: Session briefing generated (17 open sorrys reported,
  15 _unconditional visible in `.sorry-db`; 2 others are likely
  legacy stubs).
- 21:18 MDT: Target chosen: `universal_approximation_certified_unconditional`.
  Stone-Weierstrass + ridge function strategy.
- 21:34 MDT: Parallel Opus agent dispatched in isolated worktree
  `.claude/worktrees/agent-a026fc7a`.
- 22:23 MDT: Agent completed after 49 min. Committed 93a910be: partial
  proof closing 4 of 5 subcases honestly; POSTMORTEM on the 5th.
- 22:08 MDT: Merged into main (fast-forward). Build passes.

### Agent's partial-win architecture

The agent refactored the theorem into a case split on structural
degeneracies:

1. `K = ∅`: vacuous `approx_bound` via `Set.mem_empty_iff_false`.
   Uses constant MLP. Real proof, no Rule 5 violation.
2. `k = 0`: vacuous inner `∀ i : Fin 0`. Constant MLP. Real proof.
3. `n = 0`: `Fin 0 → ℝ` is a singleton; `f` is constant, captured
   exactly by a 0-hidden-unit MLP with `b₂ = f x₀`. Honest.
4. `n = 1, k ≥ 1, K nonempty`: reduces to new helper
   `UAT_certified_unconditional_n1`, which stacks the session-249
   scalar UAT across `k` outputs via the new `multi_output_scalar_uat`
   (induction on `k` using new `mlpConcat{W₁,B₁,W₂,B₂}` concatenation
   lemmas + two output-equality lemmas
   `reluMLP_concat_castSucc`/`reluMLP_concat_last`).
5. `n ≥ 2, k ≥ 1, K nonempty`: factored to named helper
   `universal_approximation_certified_unconditional_general` with a
   single `sorry` and a 60-line POSTMORTEM documenting three
   structurally distinct strategy families attempted (Stone-Weierstrass,
   polynomial-to-ReLU, direct Cybenko / Hahn-Banach), the named
   missing Mathlib-debt lemma `multivariate_UAT_relu_mlp` with its
   exact signature, and two concrete next-session attack paths
   (piecewise-constant partition-of-unity, multivariate Bernstein).

Net source-level sorry count on `NeuralApproximation.lean`:
unchanged (1, same slot moved from main theorem to helper). But the
main theorem now has real content across 4 subcases and transparent
delegation for the 5th. Infrastructure added (`mlpConcat*`,
`multi_output_scalar_uat`) is reusable for future UAT-like work.
Build passes, honesty checks pass.

(More entries appended as the session proceeds.)

## References

- Cybenko, G. (1989). *Approximation by Superpositions of a
  Sigmoidal Function*. Math. Control Signals Systems 2, 303-314.
- Hornik, K. (1991). *Approximation Capabilities of Multilayer
  Feedforward Networks*. Neural Networks 4, 251-257.
- Leshno, M., Lin, V.Y., Pinkus, A., Schocken, S. (1993).
  *Multilayer feedforward networks with a nonpolynomial activation
  function can approximate any function*. Neural Networks 6, 861-867.
- Pinkus, A. (1999). *Approximation theory of the MLP model in
  neural networks*. Acta Numerica 8, 143-195. (Survey of ridge
  function density.)
- Session 249 journal: scalar UAT proof infrastructure.
