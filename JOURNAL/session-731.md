# Session 731 — 2026-07-23 (ST-A7 Stage 2 LANDED: the clamp calculus exists — 668 LOC, zero sorrys, 40 dual-axiom kernel pins; the second PVM axiom fell where banked)

## Goal

Loop iteration 6: Stage 2 of the ST-A7 program — build the clamp-based
unbounded calculus as an additive parallel construction: `clampId`, the
monotone-inequality Cauchy leg, the window-projection density leg (the
second-axiom drop), and `clampedIntegralUnbounded` with public
characterizations. Prediction: Cauchy leg lands this session; density
leg lands or names its sub-gap.

**Outcome: strong branch again — ALL legs landed, zero sorrys**, via one
worktree builder + seam verification (0 sorrys in diff; audit re-built
on main = all 42 assertions kernel-checked; full build 8641 green in the
worktree). New file `ClampedIntegral.lean` (668 LOC). The feared
linearity-in-symbol cost was already paid in s660 (fifth
walls-are-archaeology instance today). One genuine discovery: the second
axiom is `private`, so the builder added `assert_not_axiom_matching`
(+ a positive-control command so string pins cannot rot) — additive,
+46 LOC in Util.

## What we proved

- `clampId N = t ↦ max(−N, min(N, t))` cast to ℂ: continuous, bounded by
  N, dominated by |t|, identity on the window, with the sign-matched
  product facts (`conj(c_n)·(c_m − c_n)` has pointwise nonneg real part —
  the case-split at t ≥ 0 / t < 0 where both factors share sign).
- `norm_sq_le_re_inner_clampIntegral`: `Re⟪T_n x, T_m x⟫ ≥ ‖T_n x‖²` —
  ONE adjoint + ONE comp + ONE sub fused onto the single difference
  symbol, then the s730 positivity lemma. Simpler than the banked
  two-product route.
- `cauchySeq_clampIntegrals`: the truncFun Cauchy skeleton with exact
  Pythagoras replaced by `‖T_m x − T_n x‖² ≤ a_m − a_n` — the ramp's
  degraded identity is exactly enough.
- `clampDomain` + `clampDomain_dense`: density via the s730 windowed
  bound (Cw = N+1 uniform in the clamp index since `‖clampId n t‖ ≤ |t|`)
  + `tendsto_proj_Ico_to_id` — **this is where the second PVM axiom
  fell**, exactly as the bank predicted: the indicatorBdd density
  machinery existed only to manage the hard cut's discontinuity.
- `clampedIntegralUnbounded : UnboundedOperator H` + `mem_clampDomain_iff`
  + `clampedIntegralUnbounded_apply_eq_of_tendsto` (the s726
  characterization idiom) — the RepresentsC subject, whose statement
  names nothing measurable.
- **42 kernel assertions**: 20 declarations × 2 axioms + 2 positive
  controls (`assert_uses_axiom_matching` on `integralUnbounded` — the
  anti-rot control for string-matched pins on the private axiom).

## What we advanced but didn't complete

Stage 3 (one session, per the builder's exact surface inventory):
`RepresentsC` def; diagonal domain equality `maxDomain = clampDomain`
(the s726 proof transfers — clamp is exact per coordinate once
N ≥ ⌈|lam k|⌉); value agreement via the s717 vanishing-tail lemma; BK
witness restatement + pins. Deliberately NOT stating the agreement
theorem with the measurable calculus (would re-import both axioms via
the statement).

## What worked / what didn't

**Worked.** The bank's break/survive table functioned as a literal
build script — every predicted break had its replacement land
first-build (Cauchy 1 round, density 1 round, operator 1 round). Fourth
consecutive seam-clean delegation arc. The builder simplified the
banked Cauchy route (fusing onto one difference symbol) — banked specs
are floors on PROOF SHAPE too.

**Didn't.** One drift bite (`le_or_lt` → `le_or_gt`, the known s715
class) cost the only extra build round. The `private` second axiom was
invisible to the recon (it classified the axiom's role correctly but
not its visibility) — certificate tooling had to grow mid-build. Bank
lesson: spec-writers should record the VISIBILITY of every axiom named
in a retirement program.

## Proof patterns discovered

- **Degraded-identity sufficiency**: when replacing exact algebraic
  structure (Pythagoras) with an inequality, check what the downstream
  argument actually consumes — Cauchy needed only monotonicity +
  boundedness of `‖T_n x‖²`, which the inequality delivers. Exactness
  was decoration.
- **Positive-control pins**: any string-matched assertion (needed for
  private names) must ship with an `assert_uses_axiom_matching` twin on
  a declaration KNOWN to use the axiom — otherwise a rename silently
  vacuates the entire certificate block.

## Difficulty calibration

- s731 prediction — **strong branch held** (both legs, first-build).
  Gap-kind taxonomy 4-for-4. The strong-branch streak (Stage 0, Stage 1,
  Stage 2) revives hb 446's sandbagging question at program scale; the
  honest counterpoint: each stage's price was set by a FRESH recon of
  real code, and the beats came from archaeology (already-paid costs),
  not padded estimates.

## Literature

- Reed & Simon, *Methods I*, VIII.3; Schmüdgen §5.9 — bounded
  approximations of the identity (the clamp is the piecewise-linear
  cousin of their smooth transforms).
- s660's `integralBoundedContinuous_add/_smul/_neg/_sub` — the
  already-paid linearity; s717 `tendsto_proj_Ico_to_id`; s730 Stage-0
  tools.

## Formalization insights

- A `private` axiom is a real audit surface problem: `assert_not_axiom`
  resolves via `realizeGlobalConst` and cannot see it cross-module. The
  matching-command extension (logical-name suffix through the
  `_private.<mod>.<idx>` mangling) closes the gap generically.
- Naming the bound witness (`clampId_bdd` as a def rather than an
  anonymous `⟨N, _⟩`) makes every occurrence syntactically identical for
  `rw` — a two-line choice that saved the whole file from `show`-dances.

## In plain language

The smooth-edged machine is now assembled and certified. Its safety
argument runs on an inequality where the old machine used an exact
balance — and the inspection showed the exactness was never load-
bearing. The crumb-tray assumption (the second of the two) fell off
exactly where predicted: it only ever existed to catch what the sharp
edge scattered, and the smooth edge scatters nothing. Forty
machine-stamped tags certify no forbidden assumption anywhere inside;
two deliberately-failing control tags prove the stamp gun itself works.
One rebuild remains: re-hanging the Riemann witness on the new machine.
**Confidence 83/100.** Breaks: "certified" = kernel `collectAxioms`
absence of the two NAMED axioms (Nelson and the kernel set remain, by
design); and the old machine stays installed for the genuinely
measurable workloads.

## How this connects to the mass gap

`clampedIntegralUnbounded` is now the axiom-light way to say `∫ λ dE` —
the object every `Represents`-grade mass-gap statement consumes. After
Stage 3, the diagonal witness chain (gap predicate s719 → tie s726-727 →
evolution s729 → calculus s731) carries Nelson + kernel only, and every
future Hamiltonian instance inherits that lighter debt. The YM road's
spectral stratum is measurably shallower tonight than this morning.

## What should happen next

1. **Stage 3** (the closer): `RepresentsC` + diagonal domain equality +
   value agreement + BK witness restatement + pins. The builder's
   surface inventory says everything needed exists; the s726 diagonal
   proofs transfer with `clampId_of_abs_le` replacing the intCast
   workaround (SIMPLER than the original).
2. Then re-price the pillar audit's ledger blockers against
   prop-2026-07-11-001 (open for Mischa) — after Stage 3 the honest
   in-house referent story for `berry_keating_spectral_bridge` is
   materially stronger.
3. **Prediction (calibration hook):** Stage 3 lands whole in its first
   dedicated session (all four pieces; the domain-equality transfer is
   the largest but its s726 original was built in one pass against
   HARDER machinery). If any piece walls, it is the `RepresentsC`
   statement design (getting the def to name only clamp objects), not
   the proofs.

## Open questions

- Should retirement-program banks record axiom VISIBILITY (public/
  private) as a mandatory field? One mid-build tooling scramble says
  yes.
- The strong-branch streak: is the program's pricing conservative, or
  is archaeology systematically deflating true costs? The next FRESH
  program (not this one's Stage 3) should pre-register which.

## Sorry status changes

None — 7 open / 682 done unchanged; 17 permanent admissions untouched.
+668 LOC new axiom-free file + 46 LOC certificate tooling + 42
assertions; zero new axioms; zero sorrys (grep-verified at the seam).

## Session audit (22 dimensions)

Worktree: 6 commits, full `lake build` 8641/8641 green. Main: audit
re-build 2928 jobs (kernel-checks all 42 assertions). Measurable chain
untouched (0 deletions in any Lean file — the additive mandate held).
Registration order in PhysProof.lean verified (ClampedIntegral before
the audit).

## Files modified

`ClampedIntegral.lean` (NEW, 668), `PVMIntegrationAxiomAudit.lean`
(+95), `Util/AssertNotAxiom.lean` (+46), `PhysProof.lean` (+1).
Worktree commits `7a842c95c`…`df7f5ec68` (agent); main commit +
artifacts.

## Activity log highlights

- `session_start 731` — Stage 2 declared with the two-leg prediction.
- agent `strategy` + 5× `proved st_a7_stage2` — per-leg from the
  worktree.
- `proved st_a7_stage2` (orchestrator) — the strong branch; the second
  axiom fell where banked; certificate tooling grew a matching command.
