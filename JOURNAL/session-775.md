# Session 775 — Existence lands at the grade that reads signs, and the ladder was never needed

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean three times (verify-first 8,667; module 2,908; full-with-guards 8,667) · **Open sorrys:** 10 → 9 (`spectral_existsBW` closed) · **Done:** 683 · **Permanent:** 26

## Goal

The briefing's #1: `spectral_existsBW` — prove the constructed lift satisfies
the first-moment tie, closing the existence half of Stage 4 at the repaired
weak-operator grade. Opened recheck-first per the SUSPICIOUS triage flag and
the six-for-six discipline.

**Outcome:** 1/1 target proved, pure kernel set, in one session — against a
MEDIUM price that budgeted 1–2 iterations. Plus one silent-loop-wedge
root-caused (the `op daemon` fd leak, prop-2026-08-02-003) and one
effort-gate lesson banked.

## What we proved

All in `BoundedTransformLift.lean` §16 (~200 LOC) + the closure in
`SpectralUniqueness.lean`; kernel closure everywhere exactly
`{propext, Classical.choice, Quot.sound}`:

- **`first_moment_identity`** — `∫ λ dμ^T_x = Re ⟪x, Tx⟫` on ALL of `D(T)`:
  the sibling of the §7 energy identity, one moment down. Measure side:
  change of variables (§4) + density law (§5) + junk hygiene (§3). Operator
  side: `√S` moves across the inner product (cfc values self-adjoint),
  `√S∘B` is the calculus value of `√(1−t²)·t`
  (`gramSqrt_eq_cfcApply` + `cfcApply_id` + `cfcApply_mul`), the cutoff
  repackages to `C_c` (`cfcApply_congr` on the spectrum), RMK
  (`diagMeasure_integral`) lands it, the cutoff strips a.e.
- **`inner_toFun_eq_offDiagIntegralB`** — Option C's clause (2) at the
  constructed lift: `⟪Tx, y⟫ = ∫ λ dμ_{x,y}` for `x, y ∈ D(T)`. The
  polarization is free by design: `offDiagIntegralB` is *defined* as the
  four-diagonal combination, and the form `(x,y) ↦ ⟪Tx,y⟫` polarizes
  identically (`inner_toFun_polarization`, the `inner_map_polarization'`
  algebra hand-rolled for `T.toFun` — compiled first try).
- **`representsBW_lift`** + **`spectral_existsBW`** — every unbounded
  self-adjoint operator has a Borel PVM representing it at the sign-reading
  grade. The s774 sorry replaced by the real witness; audit §13 pins landed
  with the proof per the Group-3 withholding idiom.

## What we advanced but didn't complete

**Stage 4's remaining leg is now exactly one theorem: `spectral_uniqueBW`**
(route (ii) over `RepresentsBW`). First brick next iteration: the resolvent
left-inverse at BorelPVM grade, built from the clean §10 calculus — NOT a
re-plumb of the legacy D4, which rides the
`integralBounded_indicatorBdd_tendsto` transitive sorry.

## What worked / what didn't

- **The recheck paid again, in the opposite direction.** s774's recheck
  *killed* a statement; tonight's recheck *cheapened* a proof: re-reading
  the §6 energy identity before pricing showed the density law had already
  absorbed the symbol's pole once (for `φ²`), and the same move works for
  `φ`. The banked truncation ladder — the priced centerpiece — was never
  needed. Second consecutive brick at this stage where the file already
  contained the weaker step that suffices (s759 pattern, positive face).
- **Mimic, don't invent, for polarization.** The coercion-heavy sesquilinear
  polarization compiled on the FIRST attempt by transplanting Mathlib's own
  proof shape (`inner_map_polarization'`'s simp set + `ring`) with
  `Submodule.coe_*` added. The step I feared most cost the least.
- **Five scratch rounds, zero mathematical walls.** Every error was
  mechanical: `rw` rewrote both sides of an equation (rewrite-all semantics
  damaged the RHS √ — switched to `linear_combination` against the mul-self
  fact), the RCLike-vs-Complex coercion split (`integral_ofReal` never
  matches a `Complex.ofReal` goal — `integral_complex_ofReal` does), one
  `linear_combination` coefficient read off two residuals, one `omit … in`
  that must precede the docstring, one already-closed goal (the
  `boundedTransformClm_apply` rewrite is `rfl`).
- **Didn't work, by design, then fixed truthfully: the never-give-up gate.**
  s774's close failed R1 (zero genuine attempts on RED targets) because the
  session's targets entered `.sorry-db` only during that very close — the
  work existed, the ledger postdated the names. Remedy: truthful
  `attempt-log` entries (the committed counterexample IS a positive outcome
  per the protocol), then a clean re-close. Not `EFFORT_AUDIT_SKIP`.
- **The loop wedge, round two:** the deploy attempt respawned `op daemon`
  with the inherited lock fd, exactly as predicted; the post-cycle
  kill-check routine caught it in seconds. Recurs until prop-2026-08-02-003
  lands or the CF credential is re-armed.

## Proof patterns discovered

- **Evaluate at the shifted state before reaching for a ladder.** When a
  symbol diverges on the support boundary, check whether the state you need
  it at is in the range of a smoothing operator whose density law multiplies
  by the vanishing factor. `μ_{√S y} = (1−t²)·μ_y` turns `t/√(1−t²)` into
  `t·√(1−t²)`. The ladder is for states you cannot shift.
- **Polarization-defined objects inherit their diagonals.** If a
  sesquilinear quantity is *defined* as the four-diagonal combination
  (here `offDiagIntegralB`), proving its off-diagonal identity reduces to
  the diagonal case plus the generic polarization of the comparison form —
  never expand both sides.
- **`rw` rewrites every occurrence of the instantiated pattern** — on goals
  with the same subterm on both sides (√(1−t²) here), prefer
  `linear_combination`/`field_simp` over targeted rewriting.

## Difficulty calibration

- `spectral_existsBW`: priced MEDIUM (200–400 LOC, 1–2 iterations, risk =
  ladder integrability). Actual: ~200 LOC, ONE session, the risk item
  nonexistent. The miss is diagnostic and now twice-repeated at this stage:
  the price didn't re-read the file's own §6 before budgeting.

## Literature

- M. Reed, B. Simon, *Methods of Modern Mathematical Physics I* (1972),
  Thm VIII.6 — the spectral theorem whose existence half, at weak-operator
  grade, is now `spectral_existsBW`.
- K. Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
  Springer GTM 265 (2012), Thm 5.8 and §5.2 —
  `D(T) = ran((I+T²)^{−1/2})`, the `range_gramSqrt_eq_domain` fact both
  moment identities stand on,
  [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1).
- W. Rudin, *Real and Complex Analysis*, 3rd ed. (1987), Thm 2.14 — the
  RMK representation underlying `diagMeasure_integral`, tonight's landing
  strip.

## Formalization insights

- **Lean's `rw` is rewrite-all, and equal subterms on both sides are a
  trap** — the √(1−t²) damage produced the surreal goal
  `t·√(1−t²)² = t·√(√(1−t²)²)²`, worth recognizing on sight.
- **The RCLike/Complex coercion split is load-bearing in integration:**
  `integral_ofReal` (RCLike) will not match a goal coerced via
  `Complex.ofReal`; the ℂ-specialized `integral_complex_ofReal` exists for
  exactly this. Third coercion-class lesson this arc
  (cf. `COERCION-DISPLAY-PATTERNS.md`).
- **`omit [inst] in` must precede the doc-comment**, not sit between it and
  the theorem — the docstring binds to the next declaration and `omit`
  is not one.
- **Two residuals identify a linear_combination coefficient:** running the
  tactic with a guess and reading the ring-normalized remainder twice (for
  two guesses) solves for the true coefficient linearly — faster than
  re-deriving the algebra.

## In plain language

Yesterday we proved the old checklist for owning a measurement catalog
couldn't tell a catalog from its mirror image, and wrote the corrected
checklist. Today we proved the factory's own catalog passes the corrected
checklist — for every machine, not just examples. The plan had budgeted
serious scaffolding for this: the signed-average test involves a quantity
that blows up at the measurement range's edges. But the factory's records
are kept at calibrated reference states, and translating any state to its
reference multiplies the dangerous quantity by exactly the factor that
tames it — the blow-up cancels before any measuring happens. The
scaffolding line in the budget was crossed out unspent.

Analogy confidence: 87/100

The checklist/catalog frame carries over from s774 exactly; "calibrated
reference states" for the range of √S and "the factor that tames it" for
the density law's (1−t²) are faithful. What the picture underplays: the
"translation" is itself one of the day's proved theorems (the density law),
not free bookkeeping, and the remaining open line — that the corrected
checklist identifies catalogs *uniquely* — is the arc's next and last leg.

## How this connects to the mass gap

`spectral_existsBW` is the existence half of `spectral_theoremB`, the
object the Stone-theorem road (`spectralGenerator_extends`,
`stones_theorem_forward`) consumes on the way to
`cpt_preserves_mass_gap`. After tonight, the entire remaining distance
between the constructed spectral calculus and the front theorem is ONE
statement: uniqueness. The Yang-Mills road's spectral leg has never been
shorter.

## What should happen next

1. **`spectral_uniqueBW`, first brick:** the BorelPVM-grade resolvent
   left-inverse from the §10 calculus. Re-price route (ii) against the
   post-§16 landscape first — twice now the price missed a drawer the file
   already held; check whether the resolvent bricks similarly exist in
   near-usable form (D4's SHAPE at :1613, the clean calculus at §10).
2. **Mischa's queue unchanged** (three 08-02 lifecycle proposals; the
   decision cluster; CF credential for deploys — the wedge-kill routine
   holds until then).
3. **Walls stay rotation.**

### Previous predictions

s774 predicted MEDIUM, 200–400 LOC, 1–2 iterations, risk = truncation
integrability. Actual: one iteration, ~200 LOC, no ladder — price
directionally right on size, wrong on the load-bearing risk, for the
now-named reason (didn't re-read §6).

### Predictions for next session

- `spectral_uniqueBW` first brick (resolvent left-inverse at BorelPVM
  grade): MEDIUM-HARD, 150–350 LOC, key risk: the resolvent operator's
  E-side construction (integration of `(t−z)⁻¹` against a BorelPVM needs
  the bounded-Borel functional calculus at stepApprox grade — the bank's
  pre-registered sub-risk, now actually approaching).

## Open questions

- Does the §10 BorelPVM calculus already contain enough to define
  `R_E(z) = ∫(λ−z)⁻¹ dE` as a bounded operator directly, or does the
  resolvent brick first need a bounded-Borel-symbol integration layer?
  (This is exactly the pre-registered sub-risk; next session answers it.)

---

## Sorry status changes

`spectral_existsBW`: open → **done** (proved, pure kernel). Scanner: 9 open,
683 done. `spectral_uniqueBW` remains the Stage-4 target.

## Session audit (23 dimensions)

- **Build:** verify-first green (8,667), module green (2,908), full green
  with regenerated guards (8,667); audit §13 extended pins all pass.
- **Honesty:** the sorry was closed by proving the original claim at the
  original signature; the ladder's absence is documented in-module, not
  hidden; the s774 effort-gate failure was remedied with truthful attempt
  logs, not the skip flag.
- **Contagion:** `make contagion` clean; guards regenerated post-prove.
- **Emissions:** objective strategy + proved with PLG; heartbeat 498
  composed and synced; celebration SVG auto-emitted.

## Files modified

- `PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean` — §16 (+~215)
- `PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean` — existsBW closed, guards regenerated
- `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean` — §13 s775 pins
- `META/spectral-general-case-program-2026-07-23.md` — Brick-B actuals
- `heartbeats.md` — #498 · state files (sorry-db 9/683, contagion, guards)

## Activity log highlights

- [20:1x] strategy **spectral_existsBW**: recheck-first objective, the convention-stability argument
- [20:2x] discovery **loop_lock_wedge** (s774 tail): op daemon fd leak root-caused
- [20:4x] proved **spectral_existsBW**: closed pure-kernel, the ladder that wasn't
- [20:5x] heartbeat **498**: the ladder that was never needed
