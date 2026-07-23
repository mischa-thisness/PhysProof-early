# Session 730 — 2026-07-23 (ST-A7 Stage 0 LANDED: all three continuous-API lemmas axiom-free — the risk term closed by liberation, not proof; Stage 2 unblocked)

## Goal

Loop iteration 5: Stage 0 of the banked ST-A7 program — the three
continuous-namespace prerequisites for the clamp calculus: (1) positivity
of the continuous integral against nonneg symbols, (2) the operator-norm
bound, (3) the windowed uniform bound (the priced risk term, requiring
extraction from the private window-localization proof).

**Outcome: the prediction's strong branch — all three LANDED axiom-free,
each on its first build**, via one worktree builder + orchestrator
re-verification (0 sorrys in diff; independent main re-build 2945 jobs
clean). Eight more `assert_not_axiom` kernel pins. Two genuinely public
extractions from the private proof. The positivity lemma landed STRONGER
than banked (realness hypothesis provably redundant). Stage 2 (the clamp
unbounded calculus) is now fully unblocked.

## What we proved

- `integralBoundedContinuous_re_inner_nonneg` (PVMIntegration:~2985):
  `0 ≤ Re⟪x, (∫g dE)x⟫` from `∀ t, 0 ≤ (g t).re` ALONE — the banked
  `(g t).im = 0` hypothesis dropped as provably redundant (each diagonal
  summand is `Re(g(val_k)·⟪E(I)x, E(I)x⟫)` and `inner_self_im` kills the
  imaginary coupling). Strictly stronger than the spec; clamp-product
  symbols satisfy it directly.
- `norm_integralBoundedContinuous_le` + `_apply_le` corollary: the
  operator-norm bound `‖∫f dE‖ ≤ C`, mirroring the measurable
  `norm_integralBounded_le` shape but landed in PVMIntegration so
  SpectralTheorem is untouched.
- `norm_integralBoundedContinuous_proj_window_le` (+ step-level lemma +
  clamp corollary `norm_integralBoundedContinuous_window_clamp_le`): the
  windowed uniform bound at GENERAL window constant `Cw` with the
  fixed-point hypothesis `y = E([-N,N))y` — uniformity in the Stage-2
  clamp index is automatic since `Cw` is symbol-independent.
- **Extractions** (the drawer): `proj_apply_eq_zero_of_disjoint`
  (`Disjoint S W → y = E(W)y → E(S)y = 0`) and
  `proj_dyadic_cell_window_eq_zero` (level-m dyadic cells never straddle
  the integer window edges ±N) — public now; they lived inline, twice,
  inside `cauchySeq_stepApprox_fixed` since the file's early era.

## What we advanced but didn't complete

Stages 2-3 (clamp calculus; RepresentsC + BK restatement + the
double-axiom drop) — every prerequisite now pinned; 1-2 dedicated
sessions per the bank.

## What worked / what didn't

**Worked.** The bank→builder→verifier chain, third consecutive arc with
zero seam losses. The builder applied the effort discipline exactly
where the bank predicted risk — and found the risk was archaeological:
the window machinery existed inline in a private proof; extraction
(~90 LOC of genuine re-proving into public form), not invention, closed
it. Third same-day instance of walls-are-archaeology (riemann carry,
Tier-0 price tag, window drawer).

**Didn't.** Nothing failed. Near-miss class from the whole day, worth
one line: every banked artifact — values, price tags, hypotheses — has
now been caught being a floor rather than a truth at least once.

## Proof patterns discovered

- **Diagonal-imaginary decoupling**: against a PVM's diagonal quadratic
  form, only `Re g` acts (`inner_self_im = 0` termwise through the step
  approximation) — positivity hypotheses on symbols need only bound the
  real part. Kills a hypothesis class across future spectral lemmas.
- **Liberation before invention**: when a needed estimate concerns
  machinery a private proof already manipulates, extract-public-first is
  a full strategy family, and it should be attempted BEFORE pricing the
  lemma as new mathematics. (Generalizes the s716 "4300 pre-existing
  calculus lines" lesson into an attempt-ladder step.)

## Difficulty calibration

- s730 prediction (set at iteration open): "all three in this dedicated
  session OR a named sub-gap in the windowed bound; positivity closes
  first and cheapest" — **strong branch held**: all three, in the
  predicted order, positivity cheapest (78 LOC), first-build each.
- Gap-kind taxonomy now 3-for-3 (interface priced right at Stage 1;
  mathematical-kind respected and delivered at Stage 0's dedicated
  session).

## Literature

- Reed & Simon, *Methods I*, VII.2-3 — the positive functional calculus
  the positivity lemma instantiates at step level; Bessel/Pythagoras for
  the window bound.
- The s573 `assert_not_axiom` certificate pattern — now 16 pins across
  Stages 0-1.

## Formalization insights

- Private proofs are load-bearing dark matter: the repo's second-oldest
  analytic file carried two publicly-useful lemmas invisibly for ~500
  sessions. `private` is a modularity tool that silently becomes an
  information tax; periodic extraction sweeps of long private proofs may
  be worth a detector.
- Symbol-independent window constants make uniformity-in-n free — a
  statement-design choice (general `Cw` over the literal `N+1`) that
  cost nothing and saved Stage 2 a quantifier alternation.

## In plain language

The rebuild plan needed three custom tools before the main work could
start. Two were machined to spec — one came out better than its drawing,
because the drawing had an unnecessary brace on it. The third, priced as
the risky one, was found already finished inside a stuck drawer of the
workshop's oldest bench: opening the drawer properly (and re-labeling
the tools inside for public use) was the whole job. All three now carry
machine-stamped certificates that no forbidden assumption is inside.
**Confidence 82/100.** Breaks: "already finished" still cost ~90 lines
of genuine re-proving into public form; and the certificates check one
NAMED assumption's absence, not all assumptions — the kernel set and
Nelson remain, by design and by name.

## How this connects to the mass gap

The clamp program these lemmas unblock ends with the spectral calculus
the mass-gap road actually consumes — `T = ∫λ dE` on maximal domains —
carrying only Nelson + kernel in the diagonal witness closure. Every
Hamiltonian-shaped claim downstream (transfer matrices, continuum
limits, ultimately the YM generator) inherits whatever this stratum
carries; today the stratum's debt got three rungs lighter and its
remaining two stages have no unpriced steps.

## What should happen next

1. **Stage 2: the clamp unbounded calculus** (`clampId`, the parallel
   `integralUnboundedContinuous`, monotone-inequality Cauchy via the new
   positivity lemma, window-projection density via the new windowed
   bound) — 1-2 dedicated sessions; the bank's break/survive table is
   the spec.
2. **Stage 3: RepresentsC + BK restatement + certificates** — after
   Stage 2; the double-axiom drop is the exit.
3. **Prediction (calibration hook):** Stage 2's Cauchy leg
   (mathematical-kind, but now tool-complete) lands in its first
   dedicated session; the density leg either lands in the same session
   or names its sub-gap inside `integralDomain_dense`'s replacement —
   predicting same-session, on the strength of today's tool inventory.

## Open questions

- Should long `private` proofs get an extraction-sweep detector (private
  proofs > ~150 lines whose inline `have` blocks match public-lemma
  shape)? Three archaeology wins in one day argue the information tax is
  real and measurable.

## Sorry status changes

None — 7 open / 682 done unchanged; 17 permanent admissions untouched.
+330 LOC of new axiom-free declarations (3 lemmas + corollaries + 2
extractions + 8 pins); zero new axioms; zero sorrys anywhere in the
diff (grep-verified at the seam).

## Session audit (22 dimensions)

Worktree builds green each round (6 builds; module 2489 / audit 2927
jobs) AND independent main re-build clean (2945 jobs incl.
DiagonalRepresents downstream). Diff sorry-greped before apply. All
statement deviations from the bank are strictly stronger, documented in
docstrings. Certificates are kernel `collectAxioms` checks.

## Files modified

`PVMIntegration.lean` (+308: the Stage-0 block at ~2954-3265),
`PVMIntegrationAxiomAudit.lean` (+22: 8 pins). Worktree commits
`fc1c6b252`/`b8cd9d14a`/`83cda7267` (agent); main commit + artifacts.

## Activity log highlights

- `session_start 730` — Stage 0 declared with its two-branch prediction.
- agent `strategy` + 3× `proved st_a7_stage0` — from the worktree,
  per-lemma.
- `proved st_a7_stage0` (orchestrator) — verified + applied; the strong
  branch; the drawer that opened.
