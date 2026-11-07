# claude-lattice-gap-honesty-2026-11-07

Worker: Claude (claude-opus-5-5), workflow worker for the 2026-11-07 Claude loop.
Branch `claude/claude-lattice-gap-honesty-2026-11-07`, base
`ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-lattice-gap-honesty-2026-11-07.md`
(the adversarial review's REVISED units were followed where they differ from the proposal).

Target concerned: `latticeGapSurvivesContinuumLimit_unconditional`
(`PhysProof/Physics/QFT/Constructive/LatticeLimit.lean:218` after this branch; it was
`:198` at base). **Its statement and its `sorry` are unchanged** (`#print axioms` still
shows `sorryAx`; code-token stream of `LatticeLimit.lean` identical to base). No open
count, statement, axiom or permanent sorry is touched.

## What landed

### (a) Honesty fix: corrected prose, each sentence backed by a kernel lemma

Docstring and comment edits only in `LatticeLimit.lean` and `TransferMatrix.lean`
(code-token stream identical to base for both; `code_token_check.py`). In
`LatticeLimitStatementAudit.lean` the existing declarations keep their code tokens
(insert-only check passes); new declarations and one import were added.

| Stale or wrong text (base) | Correction | Backing lemma |
|---|---|---|
| LatticeLimit.lean:150-157 "restatement blocked on the export" | dated pointer: superseded, export exists for 2-D only | `latticeGapSurvives_2D_SUN_export` (existing) |
| LatticeLimit.lean:159-165 s797 "precisely the closure shape" | s920 caveat: the 2-D pair is a closed-form exponential family, at (1,2) the s573 ratio | `ratio_2D_family` (new) |
| LatticeLimit.lean:166-172 "4-D needs the Mathlib-debt axiom" | the axiom is degenerate (s919) and supplies no eigenvalues; an axiom-free 4-D sSup pair exists, spectral facts unproved; fixed-beta restatement false / one-number positivity; what is missing | `lattice_massGap_uniform_hbound_unsatisfiable` (existing), `targets_near_continuum_iff` (new), `assert_pure_kernel` on `transferMatrix_largestEigenvalue`/`_secondEigenvalue`/`latticeMassGap` (new guards) |
| LatticeLimit.lean:192 "the weakest honest form" | equivalent to `∃ x : ℝ, 0 < x`, no lattice content | `targetConclusion_iff_exists_pos` (existing) |
| s856 NOTE (LatticeLimit.lean:205-221) | NOT rewritten; a dated CORRECTION is appended (now :242-255): decision stands, constant-witness close stays REFUSED, reason and remedy stale; remedy "restate exactly as 2-D" and the s573 "ONLY non-vacuous form" are false at fixed beta; missing pieces named; points to VERDICTS.md:516 | `lattice_massGap_uniform_hbound_unsatisfiable`, `fixed_all_spacings_false`, `targets_near_continuum_iff`, `existential_coupling_iff`, `gap_renormalised_trap` |
| TransferMatrix.lean:1165 section doc "4-D needs the axiom"; "ONLY honest closure route"; stale line refs :198/:225 | axiom degenerate, axiom-free 4-D pair exists but takes no spacing; defined pair necessary not sufficient; line refs updated to :218 / :244, :260 | as above, `ratio_2D_family` |
| TransferMatrix.lean:1229 "s573 gaming unavailable"; "INTENDED GENERAL RESTATEMENT (identical shape, forall a>0)" | no witness to choose, but closed-form def with no operator link, (1,2) ratio = s573 witness; the fixed-coupling restatement is FALSE; what an honest one needs | `ratio_2D_family`, `lattice_massGap_uniform_hbound_unsatisfiable`, `fixed_all_spacings_false` |
| Audit :13-14 dashboard desc/relevance, :41-54 module doc "restate it at rung 3 ... transferEv form" | remedy withdrawn, dated correction; "do not restate over transferEv0/transferEv1" | the new section |
| Audit :215-239 `definedPair_can_hold`, `statement_ladder_summary` docstrings | positive arm certifies a formula; "4-D Wilson pair is the honest target" corrected | `ratio_2D_family`, `fixed_all_spacings_false`, `HonestShape` |

New audit section "Rung 3 revisited (s920)" in
`PhysProof/Physics/QFT/Constructive/LatticeLimitStatementAudit.lean` (ports of s920
P2(A,B,C,D), P3, P4; all pure kernel, all guarded with `assert_no_sorry` and
`assert_pure_kernel`):

| Declaration | Line | Plain statement |
|---|---|---|
| `transferEv1_closed_form` | 323 | `transferEv1 g N a = exp (-(g²) N a / 2)` by `rfl` |
| `ratio_2D_family` | 337 | for all g, N, a: `transferEv1 g N a / transferEv0 g a = exp (-(g² N / 2) a)`; (1,2) = s573 ratio and same `LatticeMassGap` as the s573 witness are two `example`s after it |
| `targets_near_continuum_iff` | 376 | over the defined 4-D Targets pair at fixed beta, the near-continuum floor holds iff `0 < -log(λ₁/λ₀)` (one number) |
| `fixed_all_spacings_false` | 409 | for any number C, no c > 0 has `c ≤ C/a` for all a > 0 |
| `fixed_bounded_spacings_iff` | 420 | near-continuum version: iff `0 < C` |
| `existential_coupling_iff` | 436 | existential coupling map gives a floor iff the rate m is unbounded above |
| `neg_log_unbounded` | 462 | `-log` is unbounded above |
| `existential_coupling_gamed` | 472 | so the existential-coupling form is satisfied by the strong-coupling rate `-log` |
| `existential_coupling_bounded_fails` | 478 | a bounded rate (0) cannot satisfy it |
| `HonestShape` | 488 | defined rate m, defined map β, floor on `m (β a) / a` for a in (0, a₀) |
| `honest_shape_holds` | 493 | `exp(-b)` along `log a⁻¹` satisfies it |
| `honest_shape_fails` | 502 | `exp(-2b)` along `log a⁻¹` does not |
| `gap_renormalised_trap` | 523 | a map defined by "gap at β(a) = M a" satisfies it by construction |

Import added to the audit: `PhysProof.Targets.MassGapFromLattice` (no cycle: its
import closure contains neither the audit, `LatticeLimit`, `TransferMatrix` nor the
new module; there is precedent for Physics importing Targets, e.g. `BandGap.lean`,
`BekensteinBound.lean`, `Spin10Model.lean`). It pulls `import Mathlib` into the audit's
closure.

### (b) New module `PhysProof/Physics/QFT/Constructive/LatticeGapRung4Objects.lean`

Namespace `PhysProof.LatticeGapRung4Objects`. Imports `RenormalizationGroup`,
`WilsonStrongCouplingDecayRate`. No sorry, no axiom; every declaration is
`assert_pure_kernel` (and every theorem also `assert_no_sorry`).

| Declaration | Line | Plain statement |
|---|---|---|
| `wilsonBetaOneLoop` | 177 | `β(a) = 4 N b₀ log a⁻¹`, one-loop, Λ = 1, no gap input |
| `wilsonBetaOneLoop_eq_two_N_div_sq` | 182 | on (0,1) it equals `2N / g(a)²` for the in-tree `oneLoopRGFlow (betaCoefficient_SUN N)` (deprecated `if_pos` replaced by `↓reduceIte`) |
| `tendsto_wilsonBetaOneLoop` | 198 | β(a) → ∞ as a → 0⁺ |
| `wilsonBetaOneLoop_exp_neg` | 211 | β(exp(-β/(4N b₀))) = β: the map is onto |
| `wilsonBetaOneLoop_pos` | 221 | positive on (0,1) |
| `ValidClusterRateAt` | 240 | ∃ C ≥ 0 (β-dependent only), for all L, S, T, m, F, G: `|cov| ≤ C MF MG |S| exp(-r m)` under `wilsonGibbs (torusPlaquettes 4 L) β`, fixed N |
| `clusterRateAt` | 254 | ℝ≥0∞ supremum of valid rates |
| `validClusterRateAt_antitone` | 258 | smaller rates stay valid |
| `validClusterRateAt_of_valid` | 269 | an in-tree pinned M3 rate is a cluster rate with C = 3/5 |
| `ofReal_le_clusterRateAt` | 278 | valid r is a lower bound |
| `strongCouplingDecayRate_le_clusterRateAt` | 283 | in-tree M3 rate ≤ cluster rate, every N |
| `log_two_le_clusterRateAt` | 291 | ≥ log 2 on 0 ≤ β ≤ 1/160 |
| `validClusterRateAt_zero_coupling`, `clusterRateAt_zero` | 296, 302 | at β = 0 every rate is valid, the rate is ⊤ (recorded degeneracy) |
| `strongWindowSpacing`, `strongWindowSpacing_lt_one` | 313, 317 | a* = exp(-1/(160·4N b₀)) < 1 |
| `wilsonBetaOneLoop_mem_window` | 327 | on [a*, 1] the map lies in [0, 1/160] |
| `rung4_inequality_on_strong_window` | 352 | on [a*, 1): `ofReal (log 2 · a) ≤ clusterRateAt N (β(a))` |
| `strongWindowSpacing_two_gt` | 363 | a* > 0.97 for SU(2) |
| `Rung4Shape` | 386 | ∃ c > 0, ∃ a₀ > 0, ∀ a ∈ (0, a₀): `ofReal (c a) ≤ m (β a)` |
| `LatticeGapRung4` | 394 | `Rung4Shape (clusterRateAt N) (wilsonBetaOneLoop N)` — a `def`, NOT asserted |
| `rung4Shape_exp_neg_log` | 400 | positive control: non-constant inputs satisfy the shape |
| `not_rung4Shape_exp_neg_two_log` | 410 | mutant control: squared decay fails |
| `not_rung4Shape_zero` | 429 | negative control: zero rate fails for every map |
| `rung4Shape_constant_strong_coupling` | 438 | trap: frozen coupling 1/160 makes the shape a theorem on the actual rate |
| `rung4_of_eventually_top` | 450 | trap: an eventually-⊤ rate makes `LatticeGapRung4` hold |
| `rung4Shape_wilsonBetaOneLoop_eventually_pos` | 466 | along the one-loop map the shape forces `m β > 0` for all large β |
| `latticeGapRung4_eventually_pos` | 489 | corollary for the cluster rate |
| `PinnedPrefactorBound` | 499 | the distance-free bound `|cov| ≤ (3|S|/5) MF MG` |
| `separatedAt_zero` | 508 | every pair of supports is separated at cutoff 0 |
| `pinnedPrefactorBound_of_validDecayRate` | 514 | a pinned-valid rate forces the distance-free bound |
| `pinnedPrefactorBound_strong` | 521 | the bound holds on [0, 1/160] (predicate non-empty) |
| `pinnedPrefactorBound_of_strongCouplingDecayRate_pos` | 526 | positive pinned rate forces it |
| `strongCouplingDecayRate_eq_zero_of_not_pinned` | 535 | if the bound fails for one N, the pinned rate is exactly 0 |
| `rung4Shape_pinned_forces_prefactor_bound` | 544 | the pinned form of rung 4 forces the bound at every large β |

**Dropped, and why.** The proposal's pinned `ValidDecayRateAt`/`wilsonDecayRateAt`
(a fixed-N copy of the in-tree M3 predicate with prefactor pinned to `3|S|/5`) is not
defined. With it the proposed restatement is false, not open: the pinned prefactor
forces the distance-free bound (section E lemmas, kernel-checked, stated on the in-tree
pinned rate `strongCouplingDecayRate`, which has the same prefactor), and that bound
fails at weak coupling by a Laplace-concentration and Haar-marginal argument
(L = 3, S = {e}, T = rest of a plaquette, F = f(U_e), G = f(W⁻¹), cov → Var_Haar f > 3/5).
That last step is argued in the module docstring, not kernel-checked. The rate was
replaced by `clusterRateAt` with an existential, β-dependent prefactor, as the review
prescribed. Also not landed: the optional (F) abstract ports in this module (they landed
in the audit instead: `existential_coupling_gamed`, `gap_renormalised_trap`), and a
kernel proof that rate 0 is always cluster-valid (argued only).

## Controls

- Non-vacuity (not the degenerate model): `rung4Shape_exp_neg_log`,
  `honest_shape_holds`, `rung4_inequality_on_strong_window` (with the `example` at
  a = a* for SU(2) and `strongWindowSpacing_lt_one`, so the window is non-empty),
  `log_two_le_clusterRateAt` at SU(3), β = 1/200, `pinnedPrefactorBound_strong`,
  `targets_near_continuum_iff` (an iff, both directions), `ratio_2D_family` (all g, N).
- Mutant / negative controls that must fail (proved as negations):
  `not_rung4Shape_exp_neg_two_log`, `not_rung4Shape_zero`, `honest_shape_fails`,
  `existential_coupling_bounded_fails`, `fixed_all_spacings_false`.
- Traps recorded as theorems so they cannot be used as closures:
  `rung4Shape_constant_strong_coupling`, `rung4_of_eventually_top`,
  `existential_coupling_gamed`, `gap_renormalised_trap`,
  `rung4Shape_pinned_forces_prefactor_bound`.

## What this does NOT prove

- It does not close, weaken or restate `latticeGapSurvivesContinuumLimit_unconditional`;
  the sorry stays, the refused constant-witness escape stays refused.
- `LatticeGapRung4 N` is not asserted anywhere. It is the open lattice mass-gap problem
  (exponential clustering at every weak coupling with correct asymptotic scaling).
- Nothing is near the continuum: the only positive input (M2) reaches a ∈ [a*, 1),
  a* > 0.97 for SU(2).
- `clusterRateAt` is not a spectral or transfer-matrix gap. Its finiteness at β > 0 is
  not proved; no nonzero separated covariance is exhibited.
- One-loop prescription, Λ = 1; no two-loop scaling, no Balaban content, no infinite
  volume limit taken (uniformity in L stands in for it), no physical-distance conversion.
- The weak-coupling failure of the pinned bound is argued, not kernel-checked.
- The brick refutes nothing in the kernel about prose: it shows only that the objects of
  the s920 sketch can be defined without gap input.

## Relation to the open target

The open target is a registered statement bug (equivalent to `∃ x, 0 < x`). This branch
corrects the recorded reasons and remedies around it and defines candidate objects for a
restatement. It does not close the target because the target as typed has only the
refused degenerate proof, and any honest replacement (`LatticeGapRung4` or similar) is a
new statement, which is Mischa's decision (DIRECTIVES s837; open decision d2671882).

## Integrator requests

1. Root imports in `PhysProof.lean` (I did not edit it):
   `import PhysProof.Physics.QFT.Constructive.LatticeGapRung4Objects`
   (next to the existing `import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit`,
   line 661 at base). The audit is already imported.
2. Glossary / new-module review entries for `LatticeGapRung4Objects.lean` (new module,
   35 declarations) and for the 13 new declarations of `LatticeLimitStatementAudit.lean`.
3. `docs/STRATEGY.md:59-62` (generated AUTO-STATE file; not edited here): M1–M3 do not
   "supply exactly the defined objects"; they give a lattice-units rate m(β) only, and an
   honest restatement also needs a gap-independent β(a) (see
   `existential_coupling_iff`, `gap_renormalised_trap`) and a volume-uniform rate
   (`LatticeGapRung4Objects.clusterRateAt`). Then run `check-doc-freshness` on it.
4. Same overclaim, outside my claimed paths: `WilsonGibbsMeasure.lean:14` (dashboard
   relevance) and `PlaquetteExpectation.lean:14`; and the `.roads.json` road-003
   `consumer` field.
5. `.refused-escapes.json` entry for `latticeGapSurvivesContinuumLimit_unconditional`:
   `source_comment_line` 225 is stale; the refusal markers are now at
   `LatticeLimit.lean:244` (new dated correction, "REFUSED") and `:260` (s468 NOTE). The
   registry-binding check passes (0 violations; decl at :218, window :203-:253).
6. `prop-2026-08-20-001`: its resolution_note carries the stale s856 reason; an
   amendment entry (not a reopen: the reject outcome stands) is the integrator's call.
7. `.sorry-db` record for the target stores line 198 (now 218); the integrator's
   regeneration will pick it up.
8. Optional docstring follow-up in `WilsonStrongCouplingDecayRate.lean` (not my path):
   the pinned prefactor makes `strongCouplingDecayRate β = 0` whenever the distance-free
   bound fails (`strongCouplingDecayRate_eq_zero_of_not_pinned`), and that bound is argued
   to fail at weak coupling.
9. Decisions for Mischa, none taken here: (a) the referent change for a restatement
   (clustering rate, SU(N), one-loop β(a)); (b) whether `LatticeGapRung4` becomes a
   sorry-bearing declaration (+1 open); (c) d2671882, how the live degenerate target is
   counted.

## Evidence files

- `build-receipt.json`: base SHA, sha256 of every new/changed file, toolchain, build
  commands and exit codes, last output lines, `#print axioms` per headline.
- `detectors.txt`: detector commands and the relevant output.
- `code_token_check.py`: comment- and string-aware code-token comparison (tokenizer from
  `META/claude-transfer-relabel-2026-10-17/strip_lean.py`, plus an insert-only mode).
- `check_axioms_lattice_gap_honesty.lean` / `.out`: the axiom check, run against this
  worktree's `.lake`.
