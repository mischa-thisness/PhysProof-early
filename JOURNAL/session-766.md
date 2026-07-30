# Session 766 — Two names, one measure, and the ↔

**Date:** 2026-07-30 · **Mode:** loop iteration · **Regime:** PROOF ·
**Commit:** `a4d1c4269`.

## Goal

The briefing's fresh primary: open with the scalar change of variables,
recheck first, consumer-first; land the `↔` at the bridge's native level;
treat the bridge as a named two-name repair; measure `pexp-758-01` while the
material is hot; claim no supersession.

## What we proved

**§14 of `BoundedTransformLift.lean` — four theorems, certs pinned:**

- `scalarPVMMeasureB_lift_eq_map_diagMeasure` — the lifted scalar measure IS
  the pushforward of the diagonal measure: two rewrites over existing names
  (the s748 Born-rule pushforward + the RMK identity). Nothing new proved;
  two names tied — the prop-2026-07-29-004 repair pattern executed.
- `integrable_sq_lift_iff` — integrability transport: `λ²` against the lifted
  measure ↔ `fwd(t)²` against the diagonal measure.
- `integrable_fwd_sq_of_mem_domain` — forward integrability on the domain via
  the §5 density law: for `x = √S y`, `fwd²·(1−t²) = t² ≤ 1` on the
  full-measure window (`inv_one_sub_sq_eq` did the algebra).
- `mem_domain_iff_integrable_sq` — **the domain characterization, both
  directions**: `x ∈ D(T) ↔ Integrable λ²` against the lift's scalar measure.

## What we advanced but didn't complete

**Supersession — withheld, tenth session.** The legacy
`constructSpectralPVM_domain_scalarMeasure_axiom` states an integer-grid
`BddAbove` characterization over `constructSpectralPVM` — a third surface.
Equating it with the native `↔` is entangled with the `represents`-design
proposals (prop-2026-07-23-002, prop-2026-07-27-001) — blocked-on-decision,
named by id in the §14 docstring, not silently deferred.

## What worked / what didn't

**Worked.** (1) Consumer-first recheck: reading the axiom's actual statement
BEFORE designing the `↔` revealed the third formulation and prevented a
supersession claim against the wrong surface. (2) The recheck caught a real
gap in the carried plan: `energy_identity` gives a *value*, not
*integrability* — a Bochner integral is defined even for non-integrable
integrands; the forward direction needed the density law, not §7. (3) The
kernel as duplicate detector (see below).

**Didn't — and it's the session's best specimen.** I drafted the bridge as a
new 15-line `Measure.ext` proof; the compiler answered `already declared`:
the s748 Born-rule pushforward at line 373 IS the bridge, one composition
short. My recheck grep had searched the RMK file for the lifted variant but
not the target file itself — the unread-surface lesson, again, caught this
time by the kernel rather than a reviewer. The duplicate became a two-rewrite
corollary, and `pexp-758-01` (duplicate-argument shapes) got its honest
measurement: value 1, live, not fabricated.

## Proof patterns discovered

- **Value ≠ integrability.** An energy *identity* (`∫ = ‖Tx‖²`) does not
  certify membership in L¹ — the forward half of a domain characterization
  must come from a domination argument (here: the density law making the
  transported symbol literally `t²`).
- **The kernel is the last duplicate detector.** When an arc has landed 60+
  lemmas across ten sessions, `already declared` is not an error to route
  around but a finding to record: the plan carried a work item that was
  already done.

## Difficulty calibration

Planned as "a real brick" (measure map + transport); actual: the bridge was
two rewrites (already done in s748), the transport one Mathlib lemma, and the
only genuine new content was forward integrability (~35 lines). Total ~130
lines, three compile iterations (duplicate name; a missing `ring`; one
`ENNReal.coe_toReal` layer). Overestimated — in the good direction, and for
the recurring reason: carried plans price the strongest step imaginable.

## Literature

No new literature; the argument is Reed & Simon I VIII.3 / Schmüdgen Thm 5.8
territory already cited by the file. No citation added.

## Formalization insights

The `↔`'s two hypotheses landed asymmetrically on purpose: `Integrable` (not
`∫⁻ < ∞`) was chosen because the lift-side consumer (Berry–Keating's
`represents`, prop-2026-07-23-002) speaks Bochner integrals; the lintegral
contrapositive form remains derivable on demand. Recording the choice here so
the supersession discussion can revisit it deliberately.

## In plain language

We had two ledgers for the same account — one kept in the machine's original
units, one in the squashed units the bookkeeper prefers — and the arc had
been planning to prove they agree. It turned out the agreement was already
notarized two weeks ago; we just had to staple the two notarizations
together. With that, the big statement reads cleanly in either ledger: a
vector belongs to the operator's domain exactly when its energy account is
finite. **Confidence: 86.** The ledger picture underplays that "finite
account" means genuine integrability, a stronger book-keeping standard than
"the total happens to be a number."

## How this connects to the mass gap

`mem_domain_iff_integrable_sq` is the honest content of the last spectral
axiom's norm clause, at the constructed PVM's native level. The Yang-Mills
Hamiltonian's domain — where the mass-gap statement lives — is now
characterized by a genuine second-moment condition over the in-house
spectral measure, with no axiom in the chain. What separates this from the
axiom's retirement is a *form* question (integer-grid vs integrable), gated
on two filed design proposals, not on mathematics.

## What should happen next

1. Decide prop-2026-07-23-002 / prop-2026-07-27-001 (Mischa) — then the
   supersession step: relate the axiom's grid form to the native `↔`, run
   `assert_uses_axiom_matching` control pair, write the Stage-2 close-out
   report against the bank's pricing.
2. The `∫⁻`-form corollary if a consumer materializes for it.
3. Wall rotation unchanged: horizontalLift's Layer-7 referent remains the
   only sanctioned YM-wall work.

## Open questions

- Which surface should the *retired* axiom's replacement theorem state —
  the native Integrable form, or a translated grid form for byte-compatible
  consumers? (This IS the prop-2026-07-23-002 question, held.)

## Sorry status changes

None. Open 7 · permanent 26 unchanged; §14's four theorems are new
declarations.

## Session audit (22 dimensions)

Module build clean ×3 (2,896 jobs final); full build detached at close (see
`.build-766.log`, verified before cycling). Certs: 4 new `assert_no_sorry`
pins + 1 probe. `pexp-758-01` recorded (1, measured live). No dashboard-code
changes this iteration; data ships with the cycle's publish.

## Files modified

`a4d1c4269`: `BoundedTransformLift.lean` §14 (+131). Plus this journal,
`session-766{,.mobile}.svg`, heartbeat 490.

## Activity log highlights

discovery (the bridge already existed — kernel as duplicate detector) ·
milestone (the ↔ lands; supersession withheld a tenth session) · strategy
(consumer-first recheck: the axiom speaks a third surface) · pexp-758-01
measured live.
