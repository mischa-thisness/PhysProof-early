# claude-lattice-gap-honesty-2026-11-07

Worker: Claude (claude-opus-5-5), workflow worker for the 2026-11-07 Claude loop.
Branch `claude/claude-lattice-gap-honesty-2026-11-07`, base
`ef1273f8925a327a336a40fbf26621847334c5a2`.
Spec: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/specs/claude-lattice-gap-honesty-2026-11-07.md`
(the adversarial review's REVISED units were followed where they differ from the proposal).

Commits: `9c90f467a` (first submission), `4d22f7dd1` (fix round, answering two
adversarial reviews of `9c90f467a`; section "Fix round" below), `f4fc61a74` (round-2
polish; section "Round 2" below), `2ff0eb5d5` (round-2 fix, answering two reviews of
`f4fc61a74`; section "Round 2 fix" below) and the edge-fix commit on top of it, answering
the adversarial recheck of `2ff0eb5d5` (section "Edge fix" below). Line numbers in this
file are for the edge-fix head unless a section says otherwise. The edge fix keeps the
line count of `LatticeLimit.lean`, `TransferMatrix.lean` and `LatticeGapRung4Objects.lean`,
so their line numbers are also the `2ff0eb5d5` ones. The audit's line numbers changed; the
audit table below gives the new ones. The sections "Fix round", "Round 2" and "Round 2 fix"
record those rounds and keep their own line numbers and counts.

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
(insert-only check against base passes); new declarations were added. The import of
`PhysProof.Targets.MassGapFromLattice` that `9c90f467a` added was removed in the edge fix,
and the one declaration that needed it, `targets_near_continuum_iff`, moved to the new
module `PhysProof/Targets/LatticeGapStatementAuditTargets.lean` (section (c)).

| Stale or wrong text (base) | Correction | Backing lemma |
|---|---|---|
| LatticeLimit.lean:150-157 "restatement blocked on the export" | dated pointer: superseded, export exists for 2-D only | `latticeGapSurvives_2D_SUN_export` (existing) |
| LatticeLimit.lean:159-165 s797 "precisely the closure shape" | s920 caveat: the 2-D pair is a closed-form exponential family, at (1,2) the s573 ratio | `ratio_2D_family` (new) |
| LatticeLimit.lean:166-172 "4-D needs the Mathlib-debt axiom" | the axiom is degenerate (s919) and supplies no eigenvalues; an axiom-free 4-D sSup pair exists, spectral facts unproved; fixed-beta restatement false / one-number positivity; what is missing | `lattice_massGap_uniform_hbound_unsatisfiable` (existing), `targets_near_continuum_iff` (new; in `Targets/LatticeGapStatementAuditTargets.lean` since the edge fix), `assert_pure_kernel` on `transferMatrix_largestEigenvalue`/`_secondEigenvalue`/`latticeMassGap` (new guards, same module) |
| LatticeLimit.lean:192 "the weakest honest form" | equivalent to `∃ x : ℝ, 0 < x`, no lattice content | `targetConclusion_iff_exists_pos` (existing) |
| s856 NOTE (LatticeLimit.lean:205-221) | NOT rewritten; a dated CORRECTION is appended (now :243-256): decision stands, constant-witness close stays REFUSED, reason and remedy stale; remedy "restate exactly as 2-D" and the s573 "ONLY non-vacuous form" are false at fixed beta; missing pieces named; points to VERDICTS.md:516 | `lattice_massGap_uniform_hbound_unsatisfiable`, `fixed_all_spacings_false`, `targets_near_continuum_iff`, `existential_coupling_iff`, `gap_renormalised_trap` |
| TransferMatrix.lean:1165 section doc "4-D needs the axiom"; "ONLY honest closure route"; stale line refs :198/:225 | axiom degenerate, axiom-free 4-D pair exists but takes no spacing; a defined object (eigenvalue pair or rate) necessary, not sufficient; line refs updated to :218 / :225, :245, :261 | as above, `ratio_2D_family` (closed form); the "no operator behind it" claim is a dated source grep, not a lemma |
| TransferMatrix.lean:1229 "s573 gaming unavailable"; "INTENDED GENERAL RESTATEMENT (identical shape, forall a>0)" | no witness to choose, but a closed-form def (no operator link by a dated 2026-11-07 source grep), (1,2) ratio = s573 witness; the fixed-coupling restatement is FALSE; what an honest one needs | `ratio_2D_family`, `lattice_massGap_uniform_hbound_unsatisfiable`, `fixed_all_spacings_false` |
| Audit :13-14 dashboard desc/relevance, :41-54 module doc "restate it at rung 3 ... transferEv form" | remedy withdrawn, dated correction; "do not restate over transferEv0/transferEv1" | the new section |
| Audit :215-239 `definedPair_can_hold`, `statement_ladder_summary` docstrings | positive arm certifies a formula; "4-D Wilson pair is the honest target" corrected | `ratio_2D_family`, `fixed_all_spacings_false`, `HonestShape` |
| (fix round) the registry binding relied on the new correction block alone | one-line comment marker after the `sorry`, LatticeLimit.lean:225, inside the detector window on purpose | `.refused-escapes.json` (`source_comment_line` 225), `scripts/detect-degenerate-witness.py:482` |

New audit section "Rung 3 revisited (s920)" in
`PhysProof/Physics/QFT/Constructive/LatticeLimitStatementAudit.lean` (ports of s920
P2(A,B,C,D), P3, P4; all pure kernel, all guarded with `assert_no_sorry` and
`assert_pure_kernel`). One of the 13, `targets_near_continuum_iff` (P3), is in the new
Targets module since the edge fix, under the same name and namespace; its row gives that
location. The other 12 are in the audit:

| Declaration | Line | Plain statement |
|---|---|---|
| `transferEv1_closed_form` | 342 | `transferEv1 g N a = exp (-(g²) N a / 2)` by `rfl` |
| `ratio_2D_family` | 359 | for all g, N, a: `transferEv1 g N a / transferEv0 g a = exp (-(g² N / 2) a)`; (1,2) = s573 ratio and same `LatticeMassGap` as the s573 witness are two `example`s after it |
| `targets_near_continuum_iff` | `Targets/LatticeGapStatementAuditTargets.lean`:67 (edge fix; was audit :386) | over the defined 4-D Targets pair at fixed beta, the near-continuum floor holds iff `0 < -log(λ₁/λ₀)` (one number) |
| `fixed_all_spacings_false` | 396 | for any number C, no c > 0 has `c ≤ C/a` for all a > 0 |
| `fixed_bounded_spacings_iff` | 407 | near-continuum version: iff `0 < C` |
| `existential_coupling_iff` | 423 | existential coupling map gives a floor iff the rate m is unbounded above |
| `neg_log_unbounded` | 449 | `-log` is unbounded above |
| `existential_coupling_gamed` | 459 | so the existential-coupling form is satisfied by the strong-coupling rate `-log` |
| `existential_coupling_bounded_fails` | 465 | a bounded rate (0) cannot satisfy it |
| `HonestShape` | 475 | defined rate m, defined map β, floor on `m (β a) / a` for a in (0, a₀) |
| `honest_shape_holds` | 480 | `exp(-b)` along `log a⁻¹` satisfies it |
| `honest_shape_fails` | 489 | `exp(-2b)` along `log a⁻¹` does not |
| `gap_renormalised_trap` | 510 | a map defined by "gap at β(a) = M a" satisfies it by construction |

Import (corrected in the edge fix). `9c90f467a` added
`import PhysProof.Targets.MassGapFromLattice` to the audit, and this record defended it with
"no cycle" and "there is precedent for Physics importing Targets, e.g. `BandGap.lean`,
`BekensteinBound.lean`, `Spin10Model.lean`". Both facts held, and neither was the test.
Those precedent edges are registered debt in `.architecture-layers-baseline.json`, which
`scripts/check-architecture-layers.py` lets stand and forbids to grow. The new edge
`LatticeLimitStatementAudit -> Targets.MassGapFromLattice` (Physics, layer 3, to Targets,
layer 4) is not in that list, so `--gate` would have turned red once the import graph is
regenerated (adversarial recheck of `2ff0eb5d5`; measured in "Edge fix" below). The edge
fix removes the import. The audit's import lines are again exactly base's
(`LatticeGaugeTheory`, `TransferMatrix`, `Exp`, `Log.Basic`, `AssertNoSorry`,
`AssertPureKernel`), so its import closure is base's. `import Mathlib` and the OS /
Wightman / Reconstruction / `MassGapFromOS` layer that `MassGapFromLattice.lean` imports
are now in the closure of the new Targets module only. Nothing in either module
references `hasMassGap`, so the frozen HaagKastler thread is not touched.
Fix-round hardening: `assert_pure_kernel` guards added for the
base declarations `TargetConclusion`, `PinnedGap` and `definedPair_can_hold`, which had none.

### (b) New module `PhysProof/Physics/QFT/Constructive/LatticeGapRung4Objects.lean`

Namespace `PhysProof.LatticeGapRung4Objects`. Imports `RenormalizationGroup`,
`WilsonStrongCouplingDecayRate`. No sorry, no axiom; every declaration is
`assert_pure_kernel` (and every theorem also `assert_no_sorry`). 43 declarations
(35 at `9c90f467a`, 8 added in the fix round, marked *fix*).

| Declaration | Line | Plain statement |
|---|---|---|
| `wilsonBetaOneLoop` | 211 | `β(a) = 4 N b₀ log a⁻¹`, one-loop, Λ = 1, no gap input |
| `wilsonBetaOneLoop_eq_two_N_div_sq` | 216 | on (0,1) it equals `2N / g(a)²` for the in-tree `oneLoopRGFlow (betaCoefficient_SUN N)` |
| `tendsto_wilsonBetaOneLoop` | 232 | β(a) → ∞ as a → 0⁺ (N ≥ 1) |
| `wilsonBetaOneLoop_exp_neg` | 245 | β(exp(-β/(4N b₀))) = β: the map is onto (N ≥ 1) |
| `wilsonBetaOneLoop_pos` | 255 | positive on (0,1) (N ≥ 1) |
| `ValidClusterRateAt` | 278 | ∃ C ≥ 0, for all L, S, T, m, F, G: `|cov| ≤ C MF MG |S| exp(-r m)` under `wilsonGibbs (torusPlaquettes 4 L) β`, fixed N. C is chosen after N, β, r (may depend on them) and is uniform in L, S, T, m, F, G |
| `clusterRateAt` | 293 | ℝ≥0∞ supremum of valid rates |
| `validClusterRateAt_antitone` | 297 | smaller rates stay valid |
| `validClusterRateAt_of_valid` | 308 | an in-tree pinned M3 rate is a cluster rate with C = 3/5 |
| `ofReal_le_clusterRateAt` | 317 | valid r is a lower bound |
| `strongCouplingDecayRate_le_clusterRateAt` | 322 | in-tree M3 rate ≤ cluster rate, every N |
| `log_two_le_clusterRateAt` | 330 | ≥ log 2 on 0 ≤ β ≤ 1/160 |
| `validClusterRateAt_zero_coupling`, `clusterRateAt_zero` | 335, 341 | at β = 0 every rate is valid, the rate is ⊤ (recorded degeneracy in the coupling) |
| `strongWindowSpacing`, `strongWindowSpacing_lt_one` | 352, 356 | a* = exp(-1/(160·4N b₀)) < 1 |
| `wilsonBetaOneLoop_mem_window` | 366 | on [a*, 1] the map lies in [0, 1/160] |
| `rung4_inequality_on_strong_window` | 393 | on [a*, 1): `ofReal (log 2 · a) ≤ clusterRateAt N (β(a))` |
| `strongWindowSpacing_two_gt` | 404 | a* > 0.97 for SU(2) |
| `Rung4Shape` | 427 | ∃ c > 0, ∃ a₀ > 0, ∀ a ∈ (0, a₀): `ofReal (c a) ≤ m (β a)` |
| `LatticeGapRung4` | 439 | `Rung4Shape (clusterRateAt N) (wilsonBetaOneLoop N)`, a `def`; not asserted for any N ≥ 2; a degenerate theorem at N ≤ 1 (below). The def carries no `2 ≤ N` |
| `rung4Shape_exp_neg_log` | 445 | positive control: non-constant inputs satisfy the shape |
| `not_rung4Shape_exp_neg_two_log` | 455 | mutant control: squared decay fails |
| `not_rung4Shape_zero` | 474 | negative control: zero rate fails for every map |
| `rung4Shape_constant_strong_coupling` | 483 | trap: frozen coupling 1/160 makes the shape a theorem on the actual rate |
| `rung4_of_eventually_top` | 498 | trap: an eventually-⊤ rate makes `LatticeGapRung4 N` hold (N ≥ 1); realised at N = 1 |
| *fix* `gaugeGroup_subsingleton_of_le_one` | 523 | SU(0) and SU(1) have one element (a theorem, not a global instance) |
| *fix* `not_subsingleton_gaugeGroup_two` | 539 | mutant control: SU(2) is not a point (-1 ≠ 1), so the degeneracy stops at N = 2; says nothing about finiteness of the SU(2) rate |
| *fix* `validClusterRateAt_of_le_one` | 557 | at N ≤ 1 every rate r is valid at every β (C = 0: every observable is constant, every covariance 0) |
| *fix* `clusterRateAt_of_le_one` | 571 | at N ≤ 1, `clusterRateAt N β = ⊤` at every β: finiteness fails |
| *fix* `validClusterRateAt_one`, `clusterRateAt_one` | 580, 585 | the N = 1 cases (the `1` is the rank N, not a coupling) |
| *fix* `latticeGapRung4_zero` | 590 | `LatticeGapRung4 0` holds (rate ⊤ everywhere) |
| *fix* `latticeGapRung4_one` | 598 | `LatticeGapRung4 1` holds, through `rung4_of_eventually_top` |
| `rung4Shape_wilsonBetaOneLoop_eventually_pos` | 604 | along the one-loop map the shape forces `m β > 0` for all large β |
| `latticeGapRung4_eventually_pos` | 628 | corollary for the cluster rate: a necessary consequence of the open part (N ≥ 2), not the whole of it |
| `PinnedPrefactorBound` | 639 | the distance-free bound `|cov| ≤ (3|S|/5) MF MG` |
| `separatedAt_zero` | 648 | every pair of supports is separated at cutoff 0 |
| `pinnedPrefactorBound_of_validDecayRate` | 654 | a pinned-valid rate forces the distance-free bound |
| `pinnedPrefactorBound_strong` | 661 | the bound holds on [0, 1/160] (predicate non-empty) |
| `pinnedPrefactorBound_of_strongCouplingDecayRate_pos` | 666 | positive pinned rate forces it |
| `strongCouplingDecayRate_eq_zero_of_not_pinned` | 675 | if the bound fails for one N, the pinned rate is exactly 0 |
| `rung4Shape_pinned_forces_prefactor_bound` | 685 | the pinned form of rung 4 forces the bound at every large β |

**Dropped, and why.** The proposal's pinned `ValidDecayRateAt`/`wilsonDecayRateAt`
(a fixed-N copy of the in-tree M3 predicate with prefactor pinned to `3|S|/5`) is not
defined. With it the proposed restatement (stated for N ≥ 2) is false, not open: the
pinned prefactor forces the distance-free bound (section E lemmas, kernel-checked, stated
on the in-tree pinned rate `strongCouplingDecayRate`, which has the same prefactor), and
that bound fails at weak coupling for N ≥ 2 by a Laplace-concentration and Haar-marginal
argument (L = 3, S = {e}, T = rest of a plaquette, F = f(U_e), G = f(W⁻¹), cov → Var_Haar f > 3/5).
That last step is argued in the module docstring, not kernel-checked. The rate was
replaced by `clusterRateAt` with an existential prefactor, as the review prescribed.
Also not landed: the optional (F) abstract ports in this module (they landed in the
audit instead: `existential_coupling_gamed`, `gap_renormalised_trap`), and a kernel
proof that rate 0 is always cluster-valid at N ≥ 2 (argued only).

### (c) Edge fix: new module `PhysProof/Targets/LatticeGapStatementAuditTargets.lean`

Imports `PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit` and
`PhysProof.Targets.MassGapFromLattice`, plus `Mathlib.Util.AssertNoSorry` and
`PhysProof.Util.AssertPureKernel`. A Targets module may import Physics, and Targets to
Targets is lateral, so neither edge is upward. Namespace
`PhysProof.Constructive.LatticeLimitStatementAudit`, the audit's. No sorry, no axiom. It
holds exactly the part of the audit at `2ff0eb5d5` that needs the Targets pair, moved and
not changed:

| Item | Line | Note |
|---|---|---|
| `targets_near_continuum_iff` | 67 | docstring, statement and proof byte-identical to the audit's lines 373-412 at `2ff0eb5d5`; same `set_option autoImplicit false`, `open Real` and namespace; the elaborated type printed by `#check` is identical in the two builds |
| its `#check`, `assert_no_sorry`, `assert_pure_kernel` | 96, 105, 114 | moved with it, in the same namespaces as before |
| `assert_pure_kernel` on `PhysProof.transferMatrix_largestEigenvalue`, `PhysProof.transferMatrix_secondEigenvalue`, `PhysProof.latticeMassGap`, `PhysProof.lattice_massGap_uniform_hbound_unsatisfiable` | 115-118 | the guards behind "defined, axiom-free 4-D pair" in the audit, `LatticeLimit.lean` and `TransferMatrix.lean` |

No declaration name or statement changed, and every guard still exists. The moved guards now
run in a module that a default `lake build` reaches only after its root import lands
(integrator request 1); at `2ff0eb5d5` they ran inside the root-imported audit. In the
interval a default build enforces neither guard on `targets_near_continuum_iff` and no
`assert_pure_kernel` on `transferMatrix_largestEigenvalue`, `transferMatrix_secondEigenvalue`
or `latticeMassGap`. What stays enforced is `MassGapFromLattice.lean`'s own guards (root-imported):
`assert_no_sorry` on those three and on `lattice_massGap_uniform_hbound_unsatisfiable`
(lines 1930-1935) and `assert_pure_kernel` on the last (line 1936). That gap is the cost of
removing the edge, and it closes when request 1 lands.

## Controls

- Non-vacuity (not the degenerate model): `rung4Shape_exp_neg_log`,
  `honest_shape_holds`, `rung4_inequality_on_strong_window` (with the `example` at
  a = a* for SU(2) and `strongWindowSpacing_lt_one`, so the window is non-empty),
  `log_two_le_clusterRateAt` at SU(3), β = 1/200, `pinnedPrefactorBound_strong`,
  `ratio_2D_family` (all g, N).
- Reduction, not a positive instance: `targets_near_continuum_iff` (in the new Targets
  module since the edge fix) reduces the
  near-continuum floor over the defined 4-D Targets pair to the sign of one number,
  `-log(λ₁/λ₀)`. It exhibits no case where that number is positive.
- **No kernel non-vacuity control exists for `LatticeGapRung4 N` itself at N ≥ 2.**
  Every positive and mutant control is on `Rung4Shape` with synthetic inputs. That
  `LatticeGapRung4 N` is a meaningful, expected-true statement for N ≥ 2 rests on the
  argued weak-coupling physics only (two-loop asymptotic scaling: along the one-loop
  map the lattice rate behaves like `(M/Λ)(2 log a⁻¹)^(b₁/(2b₀²)) · a`, b₁ > 0).
- Degenerate model, recorded (fix round): at N ≤ 1 the gauge group is a point and
  `LatticeGapRung4 0`, `LatticeGapRung4 1` are theorems (`latticeGapRung4_zero`,
  `latticeGapRung4_one`), with `example`s `clusterRateAt 1 100 = ⊤` and
  `ValidClusterRateAt 0 100 1000`. Mutant: `not_subsingleton_gaugeGroup_two` (the
  one-point-group route cannot reach N = 2).
- Mutant / negative controls that must fail (proved as negations):
  `not_rung4Shape_exp_neg_two_log`, `not_rung4Shape_zero`, `honest_shape_fails`,
  `existential_coupling_bounded_fails`, `fixed_all_spacings_false`.
- Traps recorded as theorems so they cannot be used as closures:
  `rung4Shape_constant_strong_coupling`, `rung4_of_eventually_top` (realised at N = 1
  by `latticeGapRung4_one`), `existential_coupling_gamed`, `gap_renormalised_trap`,
  `rung4Shape_pinned_forces_prefactor_bound`.

## What this does NOT prove

- It does not close, weaken or restate `latticeGapSurvivesContinuumLimit_unconditional`;
  the sorry stays, the refused constant-witness escape stays refused.
- `LatticeGapRung4 N` is not asserted for any N ≥ 2. For N ≥ 2 it is the open lattice
  mass-gap problem (exponential clustering at every weak coupling with correct
  asymptotic scaling). For N ≤ 1 it is a degenerate theorem (SU(0), SU(1) are trivial
  groups; the rate is ⊤ at every coupling) and says nothing about Yang-Mills.
- Nothing is near the continuum for N ≥ 2: there the only positive input (M2) reaches
  a ∈ [a*, 1), a* > 0.97 for SU(2). (At N ≤ 1 the rate is ⊤ at every coupling, near
  the continuum included; that is the one-point-group degeneracy, not continuum
  information.)
- `clusterRateAt` is not a spectral or transfer-matrix gap. Its finiteness fails at
  N ≤ 1 (`clusterRateAt_of_le_one`); for N ≥ 2 its finiteness at β > 0 is not proved
  and no nonzero separated covariance is exhibited.
- One-loop prescription, Λ = 1; no two-loop scaling, no Balaban content, no infinite
  volume limit taken (uniformity in L stands in for it), no physical-distance conversion.
- The weak-coupling failure of the pinned bound is argued, not kernel-checked.
- The brick refutes nothing in the kernel about prose: it shows only that the objects of
  the s920 sketch can be defined without gap input.
- "No in-tree operator stands behind `transferEv0`/`transferEv1`" is a dated source-grep
  finding (2026-11-07: `git grep -w` over `PhysProof/` finds `transferEv0`, `transferEv1`
  and `transferEigenvalue2D` only in `TransferMatrix.lean`, `LatticeLimit.lean` and the
  audit), not a theorem; `ratio_2D_family` backs only the closed form. Re-run on the
  edge-fix source with the same result; the new Targets module does not mention the three
  names.

## Relation to the open target

The open target is a registered statement bug (equivalent to `∃ x, 0 < x`). This branch
corrects the recorded reasons and remedies around it and defines candidate objects for a
restatement. It does not close the target because the target as typed has only the
refused degenerate proof, and any honest replacement (`LatticeGapRung4` at N ≥ 2 or
similar) is a new statement, which is Mischa's decision (DIRECTIVES s837; open decision
d2671882).

## Integrator requests

1. Root imports in `PhysProof.lean` (I did not edit it). Both go next to the existing
   `import PhysProof.Physics.QFT.Constructive.LatticeLimitStatementAudit` (line 661 at base):
   `import PhysProof.Physics.QFT.Constructive.LatticeGapRung4Objects` and (edge fix)
   `import PhysProof.Targets.LatticeGapStatementAuditTargets`. The audit is already imported.
   Until these imports land, the two new modules and their guards are not built or enforced
   by a default `lake build`:
   `lakefile.toml` declares `[[lean_lib]] PhysProof` with no `globs`, so only modules
   reachable from `PhysProof.lean` are compiled. For the Targets module this includes the
   guards that ran inside the audit at `2ff0eb5d5` (section (c) says which stay enforced
   meanwhile). The round-1 recheck's root-closure probe (`import PhysProof` plus
   `LatticeGapRung4Objects`) loaded with no name clash. The edge fix's probe
   (`edgefix/root_closure_probe.lean`: `import PhysProof` plus both new modules) loads
   with exit 0 and resolves `targets_near_continuum_iff` by its old full name, kernel trio
   only. The root `PhysProof.olean` it loads dates from 2026-11-04 and predates the branch,
   so the probe checks the closure as built in this worktree, not a rebuilt root.
   **Until these imports land, `make orphan-check`, and therefore `make integrity` and
   `make audit`, exits 1 on both new modules. The branch introduces this; it is
   not pre-existing.** Measured with `bash scripts/check-orphans.sh` (the
   `orphan-check` recipe, `Makefile:1461`). At the edge-fix head it reports 1203 modules,
   1201 reachable, `ORPHANED (2)`
   `PhysProof.Physics.QFT.Constructive.LatticeGapRung4Objects` and
   `PhysProof.Targets.LatticeGapStatementAuditTargets`, exit 1. At `2ff0eb5d5` it reported
   1202 modules and `ORPHANED (1)`. On a
   `git archive` of the base `ef1273f89` it reports 1201 of 1201 reachable, exit 0.
   `orphan-check` is listed in `INTEGRITY_CHECKS` (`Makefile:408`) and is the
   prerequisite of `audit` (`Makefile:757`). (`make integrity` has other checks that
   are red at base as well, e.g. `glossary-coverage`, request 2; this branch adds the
   orphan failure to them.)
2. Glossary / new-module review entries for `LatticeGapRung4Objects.lean` (new module,
   43 declarations), for `Targets/LatticeGapStatementAuditTargets.lean` (edge fix; one
   declaration, `targets_near_continuum_iff`, and five guards) and for the 12 new
   declarations that stay in `LatticeLimitStatementAudit.lean` (request 14 has the
   environment-scan counts). Until the review entries for the two new modules land,
   `python3 scripts/check-glossary-coverage.py --gate` (`make glossary-coverage`) has two
   new HARD findings,
   `new-module-review: PhysProof/Physics/QFT/Constructive/LatticeGapRung4Objects.lean` and
   `new-module-review: PhysProof/Targets/LatticeGapStatementAuditTargets.lean`.
   The gate is already red at base: 334 HARD findings at base (329 `new-module-review`,
   3 `unmapped-document`, 2 `unmapped-domain`) against 336 at the edge-fix head (331
   `new-module-review`, the same 5 others; 335 at `2ff0eb5d5`), exit 1 at both, and 346
   ADVISORY findings at both. In the round-2 fix, base and head were compared on
   `git archive` copies of `ef1273f89` and `f4fc61a74`, with the 641 META files the
   glossary data names and the JOURNAL Markdown copied in. The output for `f4fc61a74` is
   identical to a run in this worktree. The only differences are that new HARD line and
   the module count (1201, then 1202). (edge fix) A worktree run on the edge-fix source
   differs from the `2ff0eb5d5` worktree run only in the HARD line for
   `LatticeGapStatementAuditTargets.lean` and the module count (1202, then 1203). The
   ADVISORY `stale-source-review` findings for the glossary entries
   `transfer-matrix` and `partition-function` (source `TransferMatrix.lean`) already
   fire at base, so this branch does not introduce them. This branch's edits to
   `TransferMatrix.lean` are comment-only, and a re-stamp of those two reviews should
   be taken against the branch version of the file.
3. `docs/STRATEGY.md:59-62` (generated AUTO-STATE file; not edited here): M1–M3 do not
   "supply exactly the defined objects"; they give a lattice-units rate m(β) only, and an
   honest restatement also needs a gap-independent β(a) (see
   `existential_coupling_iff`, `gap_renormalised_trap`) and a volume-uniform rate
   (`LatticeGapRung4Objects.clusterRateAt`, meaningful only at N ≥ 2). Then run
   `check-doc-freshness` on it.
4. Same overclaim, outside my claimed paths: `WilsonGibbsMeasure.lean:14` (dashboard
   relevance) and `PlaquetteExpectation.lean:14`; and the `.roads.json` road-003
   `consumer` field.
5. `.refused-escapes.json` entry for `latticeGapSurvivesContinuumLimit_unconditional`:
   after the fix round, `source_comment_line` 225 is correct again. Line 225 of
   `LatticeLimit.lean` is now a one-line binding marker placed on purpose right after the
   `sorry` ("REFUSED escape, DO NOT CLOSE as typed (.refused-escapes.json binding; NOTEs
   below)"), inside the detector window (decl :218, window :203-:253), so trimming or
   moving the dated correction (REFUSED at :245) can no longer break the binding. The
   s468 NOTE's REFUSED is at :261, outside the window. No registry edit is needed for the
   line; refresh `reverified_session` if desired.
6. `prop-2026-08-20-001`: its resolution_note carries the stale s856 reason; an
   amendment entry (not a reopen: the reject outcome stands) is the integrator's call.
7. `.sorry-db` record for the target stores line 198 (now 218), and new done theorems
   were added. At integration, run
   `bash scripts/sorry-scan.sh && python3 scripts/classify-proof-kind.py` (never the
   scan alone); until then the pre-commit sorry-db-guard WARNs (normalized sha
   6e7751d1 -> 4872dfbc) and BLOCKs under STRICT=1. Per the guard's own warning text
   (`scripts/sorry-db-guard.sh`), the scan alone strips the 26 permanent-by-design
   `proof_kind` tags, which is why the classifier must follow it. (edge fix)
   `targets_near_continuum_iff` is now in
   `PhysProof/Targets/LatticeGapStatementAuditTargets.lean`, so the integration scan will
   record it under that path. The scan has not been run on this branch.
8. Do NOT edit the historical stale `:198` references in `.session-continuity.json`,
   `heartbeats.md` and `dashboard/src/data/openai-math.json`; they are records.
9. Optional docstring follow-up in `WilsonStrongCouplingDecayRate.lean` (not my path):
   the pinned prefactor makes `strongCouplingDecayRate β = 0` whenever the distance-free
   bound fails (`strongCouplingDecayRate_eq_zero_of_not_pinned`), and that bound is argued
   to fail at weak coupling for N ≥ 2.
10. Build-closure note (superseded by the edge fix): the audit no longer imports
    `PhysProof.Targets.MassGapFromLattice`, and its import closure is base's again.
    `import Mathlib` and the OS / Wightman / Reconstruction / `MassGapFromOS` layer are in
    the closure of `Targets/LatticeGapStatementAuditTargets.lean` only (`hasMassGap` is not
    referenced).
11. Decisions for Mischa, none taken here: (a) the referent change for a restatement
    (clustering rate, SU(N), one-loop β(a)); (b) whether `LatticeGapRung4` becomes a
    sorry-bearing declaration (+1 open), and if so it **must carry `(hN : 2 ≤ N)`**
    (at N ≤ 1 it is a pure-kernel theorem, `latticeGapRung4_zero`/`_one`); (c)
    d2671882, how the live degenerate target is counted.
12. (round 2) Downstream importers of the changed modules (`ContinuumLimit`,
    `TransferMatrixKernelAudit`, `WilsonOSTransferKernel`, `WilsonTransferSquareRoot`,
    `ConstructiveProofChain`, and the root `PhysProof`) are rebuilt in the parent's
    combined probe, not by this worker. This worker ran wrapper builds of the four
    changed modules only, in round 2 and again in the round-2 fix
    (`build-receipt.json`, `builds_final`). In both rounds Lake recompiled
    `ContinuumLimit` (imports `TransferMatrix`) inside the `LatticeLimit` build and
    `RenormalizationGroup` (imports `ContinuumLimit`) inside the
    `LatticeGapRung4Objects` build, both successfully. The per-importer results in
    `downstream_builds` are the ones recorded for `9c90f467a`. All fix-round, round-2
    and round-2 fix edits to `LatticeLimit.lean` and `TransferMatrix.lean` are comment
    or docstring only (code tokens identical to base, `code_token_checks_vs_base`).
    (edge fix) The audit's only importer in `PhysProof/` is the root `PhysProof`, and the
    new Targets module has none until request 1 lands. The edge fix ran wrapper builds of
    the audit, the new Targets module and `LatticeLimit` (`build-receipt.json`,
    `builds_edge_fix`). It does not change `TransferMatrix.lean` or
    `LatticeGapRung4Objects.lean`, and it changes `LatticeLimit.lean` in comment and
    docstring text only.
13. (round 2) If the branch is squashed, the squash message must use the corrected
    wording: `LatticeGapRung4 N` is the open lattice mass-gap problem **for N ≥ 2**, and a
    degenerate pure-kernel theorem at N ≤ 1. The first commit `9c90f467a` still carries
    three unqualified sentences: "Nothing here is near the continuum", "LatticeGapRung4 is
    the open lattice mass-gap problem and is not asserted", and "Its finiteness at beta > 0
    is unproved". Each holds only for N ≥ 2; at N ≤ 1 finiteness fails. The `4d22f7dd1`
    message corrects the second and third, and the round-2 message corrects the first.
    Nothing was amended. The `4d22f7dd1` message also says that every "open problem"
    sentence now says N >= 2. That was incomplete: the round-2 sweep (`f4fc61a74`)
    found and qualified more sentences of the same class. A squash message must not
    carry that sentence over verbatim. (edge fix) Nor may it carry the `9c90f467a`
    sentence "new lemmas and one import were added", or say that the audit imports
    `Targets.MassGapFromLattice` or holds `targets_near_continuum_iff` and the four
    Targets-pair guards. Since the edge fix those live in
    `Targets/LatticeGapStatementAuditTargets.lean`, and the audit's imports are base's.
14. (round 2) An environment scan of `LatticeGapRung4Objects` finds 44 non-internal
    constants for 43 source declarations. Elaboration adds the auxiliary
    `PhysProof.Constructive.RGFlow.mk.congr_simp` (round-1 recheck; re-checked in round 2
    with `round2/check_module_constants.lean`). The module's raw constant list has 64
    entries; the other 20 are internal details: 4 `_proof_` and 14 `_simp_` helpers,
    and the equation lemmas `wilsonBetaOneLoop.eq_1` and
    `PhysProof.Constructive.oneLoopRGFlow.eq_1`. The extra constants are harmless and
    coexist with the root closure. Declaration counts taken from environment scans
    should expect them. (round-2 fix) The audit `LatticeLimitStatementAudit` gains one
    auxiliary constant too. An environment scan finds 22 constants there, all
    non-internal, for 21 source declarations (8 base + 13 new). The extra one is
    `PhysProof.latticeMassGap.congr_simp`, generated in the audit, which uses
    `latticeMassGap` from its new import `Targets.MassGapFromLattice`. Its
    `#print axioms` is the kernel trio only. The round-2 review's root-closure probe
    (`round2-review-build/rb2_root_closure.out`) loads it beside `import PhysProof`.
    So in an environment scan the "13 new declarations" of request 2 are 14 new
    constants. Scan: `check_module_constants.lean`/`.out` in this directory (both
    modules, run after the round-2 fix builds). (edge fix) Re-scanned after the edge-fix
    builds, now over three modules. The audit has 20 constants, all non-internal, for 20
    source declarations (8 base + 12 new). `PhysProof.latticeMassGap.congr_simp` is no
    longer generated there. `LatticeGapStatementAuditTargets` has 2 constants, both
    non-internal, for 1 source declaration: `targets_near_continuum_iff` and the auxiliary
    `PhysProof.latticeMassGap.congr_simp` (kernel trio only), which elaboration of the moved
    theorem now generates in that module. `LatticeGapRung4Objects` is unchanged (64 raw,
    44 non-internal). So the branch's 13 new audit-side declarations are 12 + 1, and
    14 new constants (12 + 2).
15. (round-2 fix) Gate status, this head against base `ef1273f89`. Each was measured
    with the same command on both. `orphan-check`: introduced here, see request 1.
    `glossary-coverage --gate`: red at both, plus one HARD finding, see request 2.
    `python3 scripts/detect-degenerate-witness.py --gate --summary`: exits 1
    identically at base and at this head. Both report 30 mode-b findings (0
    critical), 5 mode-a findings, 0 registry violations and 6 registry entries. The
    two `.degenerate-witness-report.json` files differ only in the line of the
    pre-existing `targetConclusion_iff_exists_pos` (:137 at base, :155 here), the
    scan stats (1201 then 1202 files) and the timestamp. `scripts/lint-name-claim.py`
    (advisory; `make name-claim-lint` runs it with `--summary` and exits 0): 153
    findings at base, 154 here. The one new finding is MEDIUM polarity on a branch
    declaration, `LatticeLimitStatementAudit.lean:488`
    `existential_coupling_bounded_fails`: the positive name token "bounded" sits over a
    negated conclusion. The name is meant as "the bounded rate fails". A rename (for
    example `not_existential_coupling_of_zero_rate`) is left to integration or a
    later round, because it would change code and guard lines.
    (edge fix) Re-measured on the edge-fix source.
    `architecture-layers`: the gate logic of `scripts/check-architecture-layers.py`
    (`upward_edges` and `run`, loaded unchanged from the script) was applied to import
    graphs regenerated with `scripts/export-module-import-graph.py --output <scratch>`
    (no tracked file changed) for `git archive` copies of base and `2ff0eb5d5` and for the
    edge-fix worktree, against the unchanged `.architecture-layers-baseline.json` (16
    registered edges). Base: 18 live upward edges, 2 not registered, both
    `PhysProof.Axioms.MathLibDebt` (to `Analysis.MargolusLevitinBound` and to
    `Analysis.OrthogonalizingSpectralEvolution`), so `--gate` is red at base already.
    `2ff0eb5d5`: 19 live, 3 not registered, the base two plus
    `Physics.QFT.Constructive.LatticeLimitStatementAudit -> Targets.MassGapFromLattice`.
    Edge-fix head: 18 live, the same 2 as base. **The branch adds no upward edge.** The
    gate still exits 1 after regeneration, because of the two base edges, which this branch
    does not touch. Registering or healing them is not a worker decision.
    `orphan-check`: `ORPHANED (2)`, see request 1. `glossary-coverage --gate`: 336 HARD,
    see request 2. `detect-degenerate-witness.py --gate --summary`: the same summary as at
    base and `2ff0eb5d5` (mode-b 30 [0 critical], mode-a 5, registry violations 0, 6
    registry entries; exit 1). The pre-existing `targetConclusion_iff_exists_pos` finding is
    now at `:161` (the audit's module docstring grew), and the scan covers 1203 files.
    `lint-name-claim.py`: 154 findings over 1203 files, exit 0. The branch finding
    `existential_coupling_bounded_fails` is now at `LatticeLimitStatementAudit.lean:465`.

## Fix round (answering the two reviews of `9c90f467a`)

Blocking defect, accepted as correct and fixed: `LatticeGapRung4 N` is a pure-kernel
theorem at N = 0 and N = 1 (the reviewer's probe
`/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/runs/claude-lattice-gap-honesty-2026-11-07/review-honesty/check_rung4_degenerate_N.lean`,
exit 0, kernel trio only), yet the module, the README and the commit message called it
"the open lattice mass-gap problem" with no N ≥ 2 qualifier, and said finiteness of the
rate is unproved at every β > 0 while it provably fails at N ≤ 1. Fixed by (1) the
N ≥ 2 qualifier in every such sentence (module docstring, `LatticeGapRung4`,
`clusterRateAt`, `rung4_of_eventually_top`, `latticeGapRung4_eventually_pos`, this README,
the fix-round commit message, which also corrects the first commit's sentence); (2) the
seven guarded degenerate-rank lemmas above, ported from the probe (generalised to
N ≤ 1 via `gaugeGroup_subsingleton_of_le_one`, a theorem rather than a global instance),
plus the mutant `not_subsingleton_gaugeGroup_two` showing the degeneracy stops at N = 2;
(3) the trap is stated as realised at N = 1; (4) decision 11(b) above.

Non-blocking notes, all taken:
- `ratio_2D_family` docstring and the audit section bullet no longer claim a ratio
  identity says anything about operators; the absence claim is stated as a dated grep
  finding (re-run on 2026-11-07, see "What this does NOT prove"). Same for
  `TransferMatrix.lean` (two docstrings) and the `LatticeLimit.lean` s920 caveat.
- Prefactor dependence: "may depend on N, β, r; uniform in L, S, T, m, F, G"
  (module docstring and `ValidClusterRateAt`).
- `latticeGapRung4_eventually_pos`: "a necessary consequence of the open part, not the
  whole of it".
- `TransferMatrix.lean:1166`: "a defined object (an eigenvalue pair, or a clustering rate
  as in LatticeGapRung4Objects.lean) is necessary".
- Import closure of the audit: integrator request 10.
- Audit relevance field: counts dated ("as recorded at s855, not re-measured on
  2026-11-07").
- N ≥ 2 non-vacuity rests on argued physics only: said in the module and under Controls.
- Axiom-check timing: the fix-round check
  (`check_axioms_lattice_gap_honesty.lean`/`.out`) was re-run after the final build of
  every module, on the committed source; `build-receipt.json` records the timestamps.
- `assert_pure_kernel` hardening for `TargetConclusion`, `PinnedGap`,
  `definedPair_can_hold`.
- Registry binding marker: integrator request 5.

## Round 2 (2026-11-07, polish after the round-1 recheck of `4d22f7dd1`)

The recheck accepted `4d22f7dd1` with no blocking item. Every round-2 change to the four
Lean files is docstring or comment text: `code_token_check.py` reports CODE IDENTICAL
against `4d22f7dd1` for all four (`build-receipt.json`, `code_token_checks_vs_previous_head`).
No declaration was added, removed or changed; the module still has 43 declarations.

N ≥ 2 qualifiers. The recheck's item was `rung4_inequality_on_strong_window`, whose
docstring said "the part `a < a*` is the open mathematics" without a rank. It now says
that for N ≥ 2 the part `a < a*` is the open mathematics, and that at N ≤ 1 the
inequality holds degenerately at every `a`, because the rate is ⊤
(`clusterRateAt_of_le_one`; at N = 1, `clusterRateAt_one`). I then swept the four Lean
files, this README and the receipts once more for any sentence that calls something
open, unproved, false or "not asserted" without the N ≥ 2 qualifier, in a case where
N ≤ 1 makes it a theorem. Fixed:
- Module docstring, "What is NOT claimed": "Nothing here is near the continuum" is now
  "for N ≥ 2". It also says that at N ≤ 1 the rate is ⊤ at every coupling, near the
  continuum included, and that this is one-point-group degeneracy.
- Module docstring, section E: the proposed restatement is "(stated for N ≥ 2)". The
  argued weak-coupling failure of the pinned bound is "at N ≥ 2". The pinned shape forces
  the bound "along the one-loop map at any N ≥ 1", the hypothesis of
  `rung4Shape_pinned_forces_prefactor_bound`. The pinned form of rung 4 is false "for
  N ≥ 2 (the proposal's range)".
- `PinnedPrefactorBound` docstring: argued to fail at weak coupling "for N ≥ 2".
- `rung4Shape_pinned_forces_prefactor_bound` docstring: the bound is demanded at every
  rank N′, its failure is argued at N′ ≥ 2, so the pinned form is false at every N ≥ 1
  that the lemma covers (argued, not kernel-checked).
- Audit module docstring and the "Rung 3 revisited" section: "asserts nothing" and "does
  not assert the result" now say that the new module asserts the rung-4 shape for no
  N ≥ 2, and that at N ≤ 1 the shape is a degenerate theorem (`latticeGapRung4_zero`,
  `latticeGapRung4_one`).
- `TransferMatrix.lean:1229` ("defines such objects and asserts nothing") and
  `LatticeLimit.lean:255-256` ("objects defined, nothing asserted") have the same fix.
  The `LatticeLimit.lean` edit keeps the line count, so `:218`, `:225`, `:245`, `:261`
  and the detector window `:203-:253` do not move.
- This README: "Nothing is near the continuum", "Dropped, and why" and integrator
  request 9 are qualified the same way.
- Receipts (`build-receipt.json`, `detectors.txt`): no such sentence found.

Left as is, already qualified: the `LatticeGapRung4` and `clusterRateAt` docstrings,
`rung4_of_eventually_top`, `latticeGapRung4_eventually_pos`, and
`not_subsingleton_gaugeGroup_two` (which is about N = 2). Also left: the pre-existing "4-D
remains the open target" sentences in `LatticeLimit.lean` and `TransferMatrix.lean`. Those
concern the original target over an arbitrary compact `G`, not `LatticeGapRung4`.

The recheck's non-blocking notes:
- Squash wording for the first commit's unqualified sentences: integrator request 13.
- Default `lake build` and the module's guards: the lakefile has no globs, so they are
  enforced only once the root import lands. Integrator request 1.
- Downstream importers: integrator request 12. `ContinuumLimit` (which imports
  `TransferMatrix`) and `RenormalizationGroup` (which imports `ContinuumLimit`) were
  recompiled in this round only as dependencies of the `LatticeLimit` and
  `LatticeGapRung4Objects` wrapper builds. The other importers and the root are left to
  the parent's combined probe.
- `detect-degenerate-witness --gate` exit 1: re-run on the round-2 source
  (`detectors.txt`). The counts are unchanged and no finding names a branch
  declaration. `.sorry-db` regeneration is integrator request 7.
- `RGFlow.mk.congr_simp` (44 non-internal constants for 43 declarations): integrator request 14.
- `code_token_check.py` and `/-` inside string literals: **not changed, because the note
  is wrong.** The tokenizer scans left to right. At depth 0, a `"` consumes the whole
  literal, through its closing quote, before any later character is examined. A comment
  opener is recognised only at a position where `--` or `/-` begins, which can never be
  the position of a `"`. So the order of the checks does not matter. Test, outside the
  repo, in
  `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/runs/claude-lattice-gap-honesty-2026-11-07/round2/tokcheck/`:
  - `a.lean` against `b.lean`, string literals containing `/-`, `-/` and `--`, with only
    a trailing line comment removed: CODE IDENTICAL.
  - `a.lean` against `c.lean`, one character changed inside the literal that contains
    `--`: reported as a replace.
  - A variant with string literals checked first gives the same token stream on
    `a.lean`.
  The real remaining limitation is a character literal `'"'`, which would open a string.
  A grep finds none in the base, `4d22f7dd1` or round-2 versions of the four files.

## Round 2 fix (2026-11-07, answering two reviews of `f4fc61a74`)

Both blocking items concerned the record, not the Lean. Both are taken.
- Gate status was missing. Integrator request 1 now says that `make orphan-check`, and
  with it `make integrity` and `make audit`, exits 1 on `LatticeGapRung4Objects` until
  the root import lands, and that the branch introduces this. Request 2 now gives the
  glossary gate's one new HARD `new-module-review` finding, against 334 HARD findings
  already present at base. The new request 15 says that `detect-degenerate-witness
  --gate` exits 1 identically at base and here. Each number was measured on both trees
  (`detectors.txt`, section "Round-2 fix"). The receipt carries the same facts
  (`build-receipt.json`, `gate_status`).
- Request 7 now gives the exact regeneration command
  (`bash scripts/sorry-scan.sh && python3 scripts/classify-proof-kind.py`, never the scan
  alone) and the guard's WARN / STRICT=1 BLOCK behaviour. Following the old wording
  literally could have stripped the permanent-by-design `proof_kind` tags.

Non-blocking notes:
- `TransferMatrix.lean:1166`: "This section exports that for the 2-D SU(N) ..." now
  reads "exports a defined eigenvalue pair for the 2-D SU(N) ...". The old wording
  could be read as saying the section exports a gap-free coupling map, which it does
  not. Comment only, one line, line count kept.
- `LatticeGapRung4Objects.lean:40-42`: the identification with `oneLoopRGFlow` now
  carries its range, "For `N ≥ 1` it is identified on `(0, 1)`". These are the hypotheses
  `hN : 1 ≤ N`, `0 < a`, `a < 1` of `wilsonBetaOneLoop_eq_two_N_div_sq`. The `N ≥ 1`
  also covers `tendsto_wilsonBetaOneLoop` and `wilsonBetaOneLoop_exp_neg` in the same
  sentence, which carry `hN : 1 ≤ N` as well.
- `LatticeGapRung4Objects.lean:104`: "The adversarial review showed" is now "argued",
  because the decisive weak-coupling step is not kernel-checked (as the section says
  a few lines later).
- Controls: `targets_near_continuum_iff` moved out of the non-vacuity list into its own
  bullet, as a reduction to one number's sign.
- Request 14 now also covers the audit's auxiliary constant
  `PhysProof.latticeMassGap.congr_simp` (22 non-internal constants for 21 source
  declarations, `check_module_constants.out`).
- Request 13: the `4d22f7dd1` sentence that every "open problem" sentence says N >= 2
  must not be carried into a squash message verbatim.
- Name-claim lint: the one new advisory MEDIUM finding,
  `existential_coupling_bounded_fails`, is recorded in request 15. No rename was made in
  this round.
- Glossary `stale-source-review` for `transfer-matrix` and `partition-function`: the
  note attributed these two advisories to this branch's `TransferMatrix.lean` edit, but
  they fire at base already, so the branch does not introduce them. A re-stamp should
  still use the branch version of the file. Recorded in request 2.
- Request 12 (downstream importers): confirmed by the review. Only its build sentence
  was extended to cover the round-2 fix builds.

Lean: docstring or comment text only, in `TransferMatrix.lean` (one line) and
`LatticeGapRung4Objects.lean` (four lines). Code tokens are identical to `f4fc61a74` in
all four files, and to base for `LatticeLimit.lean` and `TransferMatrix.lean`. The
audit's insert-only check passes. No declaration was added, removed or changed. The
four changed modules were rebuilt through the wrapper, and the axiom check
(`check_axioms_lattice_gap_honesty.out`, byte-identical to the round-2 output) and the
five honesty detectors (stdout byte-identical to round 2) were re-run on this source.

## Edge fix (2026-11-07, answering the adversarial recheck of `2ff0eb5d5`)

Defect, accepted as correct. `LatticeLimitStatementAudit.lean:113` at `2ff0eb5d5` imported
`PhysProof.Targets.MassGapFromLattice`. That is a new upward edge, Physics (layer 3) to
Targets (layer 4), and it is not in `.architecture-layers-baseline.json`, so
`scripts/check-architecture-layers.py --gate` turns red on it once the import graph is
regenerated at integration. Registering the edge is a policy change reserved to Mischa, so
the edge was removed instead.

What the audit used from that module: one theorem, `targets_near_continuum_iff`, stated over
`latticeMassGap`, `transferMatrix_largestEigenvalue` and `transferMatrix_secondEigenvalue`,
and four `assert_pure_kernel` guards, on those three and on
`lattice_massGap_uniform_hbound_unsatisfiable`. Nothing else, as the build without the
import shows. The audit still builds after removing the import, the theorem and its
guards; no tactic or lemma came only through that import.

Fix (section (c) above):
- New module `PhysProof/Targets/LatticeGapStatementAuditTargets.lean` (claimed as task
  `claude-lattice-gap-audit-targets-2026-11-07`). It imports the audit and
  `MassGapFromLattice` and holds the theorem, its `#check` and two guards, and the four
  Targets-pair guards. Name, namespace, statement, proof and docstring are unchanged.
  Checks: a byte diff of the moved source block (identical to `2ff0eb5d5` lines 373-412);
  a code-token check showing that every token block deleted from the audit reappears
  contiguously in the new module, apart from the import line, which the new module carries
  (`edgefix/moved_tokens_check.txt`); and the identical `#check` type in the `2ff0eb5d5`
  build log and the new build log (`edgefix/check_type_{head,new}.txt`).
- Audit: import removed, theorem and its guards removed, a comment at the old place points
  to the new module. The dashboard `desc`, the module docstring (correction bullet and
  "Do not restate" paragraph) and the "Rung 3 revisited" section docstring now say where
  `targets_near_continuum_iff` and the pair's guards live, and why. The guard comments say
  the same. Against base the audit still passes the insert-only check (3 insertion blocks,
  0 delete/replace). Its import lines are base's.
- `LatticeLimit.lean`: two comment/docstring edits, line count kept (290), code tokens
  identical to base. The NOTE line `:248` said "pure-kernel guards in
  LatticeLimitStatementAudit.lean", which the move made false. It now names
  `Targets/LatticeGapStatementAuditTargets.lean`. The docstring lines `:185-187` now give
  `targets_near_continuum_iff`'s module beside its namespace. `:218`, `:225`, `:245`,
  `:261` and the detector window `:203-:253` do not move.
- `TransferMatrix.lean` and `LatticeGapRung4Objects.lean`: not changed. Every name they cite
  (`ratio_2D_family`, `fixed_all_spacings_false`, `gap_renormalised_trap`,
  `targetConclusion_iff_exists_pos`, and `lattice_massGap_uniform_hbound_unsatisfiable` in
  `Targets/MassGapFromLattice.lean`) is still where they say. No Physics file imports the
  new Targets module.

Verification (edge-fix source; logs in the `edgefix/` run directory listed under
"Evidence files"):
- Wrapper builds in slot 2 of the audit, the new Targets module and `LatticeLimit`: all
  exit 0 (`build-receipt.json`, `builds_edge_fix`). The audit's own-file warnings are the
  ones it had at `2ff0eb5d5`: long dashboard-block lines 13-16, and the module-docstring
  position warning, now at :125 (was :119). `LatticeLimit.lean` has the same 15 own-file
  warnings as at `2ff0eb5d5`. The new module's only own-file warning is the `module`-system
  import note. The only `sorry` warning is the unchanged target at `LatticeLimit.lean:218`.
- `#print axioms` (`edgefix/check_axioms_edgefix.lean`/`.out`, and the refreshed
  `check_axioms_lattice_gap_honesty.lean`/`.out` here, which now imports the new module and
  also prints `latticeMassGap` and `lattice_massGap_uniform_hbound_unsatisfiable`). The
  moved theorem and the four guard targets depend on `[propext, Classical.choice,
  Quot.sound]` only. An environment query places `targets_near_continuum_iff` in
  `PhysProof.Targets.LatticeGapStatementAuditTargets` and the four in
  `PhysProof.Targets.MassGapFromLattice`. `sorryAx` appears only on the unchanged target.
- Architecture layers (request 15): the edge-fix head adds no upward edge; the live
  unregistered set equals base's (the two `Axioms.MathLibDebt` edges).
- Five honesty detectors: stdout identical to the `2ff0eb5d5` run except
  conditional-form's file count (1202 to 1203; 25854 theorems at both). No report names
  the new module or `targets_near_continuum_iff`. Regenerated reports: see the note in
  `detectors.txt`.

Honest boundary. The move changes where the theorem and five guards are compiled, not what
they say. Until the root import lands (request 1), a default build does not compile the
new module, so it enforces neither guard on `targets_near_continuum_iff` nor the
pure-kernel guards on the three Targets definitions (section (c) says what stays enforced).
The architecture gate is still red after regeneration because of two base edges that this
branch neither adds nor touches. Nothing about the open target changes: it keeps its
statement and its `sorry`.

## Evidence files

- `build-receipt.json`: base SHA, sha256 of every new/changed file, toolchain, build
  commands and exit codes, last output lines, `#print axioms` per headline, timestamps.
- `detectors.txt`: detector commands and the relevant output (edge-fix run at the top;
  earlier rounds below it).
- `code_token_check.py`: comment- and string-aware code-token comparison (tokenizer from
  `META/claude-transfer-relabel-2026-10-17/strip_lean.py`, plus an insert-only mode).
- `check_axioms_lattice_gap_honesty.lean` / `.out`: the axiom check, run against this
  worktree's `.lake` after the final builds (re-run in round 2 after the round-2 builds,
  in the round-2 fix after its builds, and in the edge fix after its builds, now importing
  the new Targets module).
- `check_module_constants.lean` / `.out` (round-2 fix; edge fix adds the third module):
  environment scan of the constants of `LatticeLimitStatementAudit`,
  `LatticeGapRung4Objects` and `LatticeGapStatementAuditTargets`, plus `#print axioms` of
  the two auxiliary `congr_simp` constants.
- Round-2 logs: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/runs/claude-lattice-gap-honesty-2026-11-07/round2/`
  (`final_*.log`, `final_exits.txt`, `axiom_check_times.txt`, `detectors.raw`, `tokcheck/`).
- Round-2 fix logs: the `fixround/` subdirectory of that directory (`final_*.log`,
  `final_exits.txt`, `axiom_check_times.txt`, `detectors.raw`, `report_search.txt`,
  `tokcheck_vs_prev.txt`, `tokcheck_vs_base.txt`, and the base/head gate outputs
  `orphans_*.out`, `glossary_*.out`, `degwit_*.out`, `nameclaim_*.out`).
- Edge-fix logs: `/home/mischa/projects/PhysProof-scratch/claude-loop-2026-11-07/runs/claude-lattice-gap-honesty-2026-11-07/edgefix/`
  (`build_*.full.log` with `.start`/`.end` stamps, `check_axioms_edgefix.lean`/`.out`,
  `root_closure_probe.lean`/`.out`, `graph_{base,head,worktree}.json`,
  `arch_gate_compare.out`, `arch_gate_tracked_graph.out`, `tools/arch_gate_compare.py`,
  `tools/moved_tokens_check.py`, `moved_tokens_check.txt`, `tokcheck.txt`,
  `check_type_{head,new}.txt`, `detectors.raw`, `report_search.txt`,
  `orphans_worktree.out`, `glossary_worktree.out`, `nameclaim_worktree.out`,
  `reports_backup/` (committed report blobs) and `reports_regen/` (regenerated reports)).
