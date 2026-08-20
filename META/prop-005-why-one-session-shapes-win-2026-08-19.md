# Why `prop-2026-08-08-005` has not run — the memo s848 asked for

*Session 857 (2026-08-19). The ask, verbatim from the s848 journal: execute
the bulk migration "or write down why one-session shapes keep winning."
Fifteen sessions later, neither had happened. This is the write-down.*

## The item

`prop-2026-08-08-005` (**approved**, s801): retire the refuted axiom
`weighted_stepFun_L2_convergence` and migrate its carriers. Measured at s850:
61 reportable carriers, 60 inside `Analysis/UnboundedOperator/`, one
cross-layer site. Pinned two-sided in `PhysProof.lean` (59 names in the
confinement list today). Ordered at s851: the `prop-009` predicate swap goes
first.

## Why it keeps losing to one-session shapes — four reasons, ranked

**1. Its first step is itself a session-sized block with no partial credit.**
The measured order gates the migration behind `prop-009` (swap
`PVMRepresents` for the clamp-grade predicate), which s815 measured as a
*restatement of nine theorems* — MEDIUM-HARD, 300–500 LOC, all-or-nothing
within `SpectralTheorem.lean`. A task whose step 1 is a cliff loses every
marginal-choice comparison against a task whose step 1 is a brick.

**2. The loop banks by iteration, and the migration's intermediate states
don't land.** The autonomous loop commits, pushes, and deploys every
iteration (s615 directive); `docs/LAND-CRITERIA.md`'s size floor pushes each
iteration toward something *landable*. A 61-carrier migration's honest
midpoint is a tree carrying both grades — buildable but not a deliverable —
so at every iteration boundary the choice is "a finished brick tonight" vs
"day 1 of 3 with nothing to show," and the protocol itself (correctly)
prefers the brick. One-session shapes don't win by charisma; they win by
the banking rule.

**3. The debt is contained, and contained debt loses ties.** The axiom is
refuted *in hypothesis form* (never invoked), carrier-pinned two-sided, its
contamination fraction memorized (s829: strict subset in 18/18 files), and
every consumer's honest status is knowable by one `#print axioms`. The
migration's payoff is accounting hygiene, not new mathematics — and under a
PROOF-regime objective, hygiene loses ties to theorems. That is a defensible
standing loss, but it should be a *chosen* one, which is what this memo
makes it.

**4. Nobody decomposed it to the salvage unit.** The house lesson from the
fleet era (`workflow_completion_is_salvage_unit`, s704) is that per-item
units survive interruption. s850's by-file split already exists:
`PVMIntegration.lean` holds 28 of the carriers. A per-file brick — migrate
one file's carriers, keep both grades compiling, land — is a one-session
shape. The migration has been priced only as a monolith, so it has only ever
competed as a monolith.

## The falsifiable claim, so this memo is not just prose

If reason 4 is the binding one, then a single iteration that attempts
"migrate the `PVMIntegration.lean` carriers only, both grades kept" should
LAND. If it does not — if the attempt dies on the `prop-009` type dependency
— then reason 1 is binding, the per-file decomposition is a mirage, and the
honest schedule is a dedicated LAND-regime session for the `prop-009` swap
first. Either outcome retires this memo's question; the next session that
wants the migration should run that experiment rather than re-reading this.

## What this changes today

Nothing is migrated by this memo, deliberately — writing it *instead of*
starting the monolith at midnight is the point. It converts a 15-session
silent deferral into a stated decision with a named test, which is what
s848 actually asked for.
