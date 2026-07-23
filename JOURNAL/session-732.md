# Session 732 — 2026-07-23 (ST-A7 Stage 3 LANDED — the program CLOSES: the constructive Berry–Keating instance is Nelson-only, machine-checked; the last measurable consumer is a structure field, filed for Mischa)

## Goal

Loop iteration 7: Stage 3, the closer — `RepresentsC`, the diagonal
domain equality on the clamp calculus, value agreement, and the
Berry–Keating restatement with dual certificate pins. Prediction: lands
whole in this dedicated session; the risk named as the `RepresentsC`
statement design.

**Outcome: landed whole; the predicted design wall never materialized.**
`#print axioms diagonalBKSpectralMeasure_representsC` = `{propext,
Classical.choice, Quot.sound, nelson_analytic_vector_ess_self_adjoint_axiom}`
— **neither PVM axiom**. The four-stage program banked at s728 (priced
2-4 sessions) closed in four same-day iterations. 468 LOC this stage;
14 dual pins + 3 positive controls (including a Nelson-PRESENCE pin
that documents the endgame closure exactly, and both-PVM-PRESENCE pins
on the measurable twin — the machine-checked statement of why
RepresentsC exists). The one remaining measurable-statement consumer in
the witness is the `BerryKeatingOperator.represents` STRUCTURE FIELD —
a published-witness-shape decision, filed as **prop-2026-07-23-002**
(Level 2) rather than executed.

## What we proved

- `SpectralMeasure.RepresentsC` (ClampedIntegral.lean) — the
  representation predicate over `clampedIntegralUnbounded`, mirroring
  `Represents` binder-for-binder; statement-clean of both PVM axioms by
  construction (needs only the `SpectralMeasure` structure from
  PVMIntegration, not SpectralTheorem). No symbol argument: the clamp
  calculus is monolithically about `idℂ`, documented in-def.
- `norm_sub_clampId_le_abs` : `‖t − clampId N t‖ ≤ |t|` unconditionally.
- `clampIntegral_diagPVM'`/`_diagPVM` — the clamp-integral evaluation on
  the diagonal via the axiom-free s718 continuous tie (witness defeq
  `clampId_bdd`, as inventoried).
- `diagOpMax_domain_eq_clampedIntegralUnbounded_domain` — the s726
  Parseval proof transferred to the clamp ladder.
- `tendsto_clampIntegrals_diagOpMax` — value agreement via the
  **χ-division route**: `χ N k := if N < |lam k| then
  (lam k − clampId N (lam k))·(lam k)⁻¹ else 0` — bounded by 1, eventually
  zero per coordinate, exact recombination closed by manual
  `mul_assoc`/`inv_mul_cancel₀` (no field_simp risk); the s717
  vanishing-tail lemma applied verbatim.
- `diagPVM_representsC_diagOpMax` + `diagonalBKSpectralMeasure_representsC`
  — the endgame instance at the zeta-ordinate enumeration, with inline
  `#print axioms` validation.

## What we advanced but didn't complete

- The `BerryKeatingOperator.represents` field retargeting —
  deliberately NOT done (Level 2/3: changes a published witness shape);
  options (retarget / parallel field / leave standalone) laid out in
  prop-2026-07-23-002. The mathematics is complete either way.
- ST-A7 path (a) — the general measurable case (`borelFunctionalCalculus`)
  keeps the first axiom by design; the dyadic-martingale route remains
  the named multi-session residual.

## What worked / what didn't

**Worked.** Fifth consecutive seam-clean delegation arc; the appended
Stage-3 surface inventory (banked from the Stage-2 builder's report)
functioned as a zero-rediscovery spec — the builder confirmed every
"now exists" claim by name and used all of them. Pre-specifying THREE
candidate routes for the deficit symbol let the builder pick and
document rather than wall.

**Didn't.** Nothing walled. The honest asterisk: the structure-field
finding means `berryKeatingOperator_exists_diagonal` itself still
carries both PVM axioms through its statement — the program's endgame
lives on the standalone theorem until Mischa's decision. Named in the
docstring, the proposal, and here.

## Proof patterns discovered

- **χ-division deficit**: when a ramp deficit isn't a clean indicator,
  divide it back through the target symbol — the quotient is a bounded
  eventually-zero multiplier and the eventually-zero tail lemma applies
  unchanged. Recombination by explicit `inv_mul_cancel₀` beats
  `field_simp` for kernel-predictability.
- **Presence pins as documentation**: `assert_uses_axiom` on the OLD
  twin + on the endgame's Nelson dependency turns the honest-count
  story itself into build-gated fact — the certificate file now states
  "why RepresentsC exists" as a kernel check, not prose.

## Difficulty calibration

- s731 prediction ("Stage 3 lands whole in its first dedicated session;
  if anything walls it is the RepresentsC statement design") — **HELD on
  the landing, and the named risk was the one part that turned out
  riskless**. Gap-kind taxonomy 5-for-5 on session counts; the
  systematic residual error is now clearly identified as risk-TERM
  selection, not sizing.
- Program totals vs bank: priced ~800-1200 LOC / 2-4 sessions; actual
  ~1470 LOC (incl. certificates and tooling) / 4 iterations in one day.
  LOC over (the honesty scaffolding, as always — s719's lesson), time
  under (archaeology deflated three legs).

## Literature

- Reed & Simon, *Methods I*, VIII.3; Schmüdgen Thm 5.8 — the
  representation `RepresentsC` instantiates for the diagonal model.
- Berry & Keating (1999); the witness remains honestly sub-Berry-Keating
  (forward inclusion only) — unchanged by this program, restated in the
  new theorem's docstring.

## Formalization insights

- A predicate can be made statement-clean of an axiom class by CHOOSING
  ITS HOME: `RepresentsC` lives where only the `SpectralMeasure`
  structure is visible, so its type cannot name the measurable calculus
  even by accident. Placement is an honesty tool.
- Structure fields are statement-contagion's last mile: everything
  provable can be re-founded, but a field's TYPE pins consumers until
  the structure itself moves — which is a design decision, not a proof,
  and belongs to the owner of the published shape.

## In plain language

The rebuilt machine passed its final inspection today: the Riemann
test rig's frequency analyzer now runs, certified, on the smooth-edged
assembly — and the inspection stamp lists exactly one remaining
workshop assumption (about self-adjointness), where yesterday morning
there were three. The only leftover is administrative: the rig's
original mounting bracket was cast with a slot shaped for the old
analyzer, and recasting a bracket that others have photographed is the
owner's call, not the mechanic's — so the certified analyzer hangs
beside it with its own stamp until then. **Confidence 84/100.** Breaks:
"one assumption" counts only the named non-kernel axioms in THIS
witness's closure; the kernel trio and every other consumer of the
measurable calculus are untouched, deliberately.

## How this connects to the mass gap

The full spectral chain a mass-gap claim needs — predicate, measure,
representation tie, evolution — now exists in a form whose diagonal
instance carries a single physics-layer axiom. When the general
self-adjoint case is built (the standing multi-session pole), it will
be built against THIS calculus, not the axiom-riding one: the Clay
road's spectral stratum has a clean load-bearing floor as of tonight.

## What should happen next

1. **prop-2026-07-23-002** awaits Mischa (witness-shape decision).
2. **The spectral general case** — now the program's natural successor:
   the tie law beyond the diagonal, against the clamp calculus.
3. **Meta-review's drift proposal** (prop-2026-07-23-001) + the three
   older proposals still open.
4. **Prediction:** no new prediction tonight beyond the standing ones —
   the next iteration should open with the briefing's fresh ranking and
   the two open proposal decisions surfaced, not with a pre-committed
   target; five strong-branch landings in a row is exactly when
   discipline says re-read the board before swinging.

## Open questions

- The strong-branch streak ended the day 5-for-5. The pre-registered
  question for the next FRESH program: is the pricing conservative, or
  does archaeology systematically deflate true costs? (Deferred from
  s731; unanswerable within this program's own sample.)

## Sorry status changes

None — 7 open / 682 done unchanged; 17 permanent admissions untouched.
+468 LOC axiom-free; zero new axioms; zero sorrys (grep-verified).
One new open proposal (prop-2026-07-23-002, Level 2, mine).

## Session audit (22 dimensions)

Worktree: 4 commits, per-piece builds green (2490/2902/8288/8291 jobs).
Main: independent audit-set re-build 8291 jobs (kernel-checks all
certificates including the endgame's exact closure). Diff sorry-greped
across all four files. Additive mandate held (0 deletions).

## Files modified

`ClampedIntegral.lean` (+74), `DiagonalRepresents.lean` (+274),
`Targets/RiemannHypothesis.lean` (+51), `PVMIntegrationAxiomAudit.lean`
(+69). Worktree commits `8615de7a3`…`e3d494684` (agent); main commit +
artifacts. Proposal: prop-2026-07-23-002.

## Activity log highlights

- `session_start 732` — Stage 3 declared as the closer.
- agent `proved`/`milestone st_a7_stage3` — from the worktree.
- `milestone st_a7_program` — the program closes: Nelson-only,
  machine-checked; the last measurable consumer is a structure field,
  filed as a proposal.
