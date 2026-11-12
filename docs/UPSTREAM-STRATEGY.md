# Upstream Strategy — Charter-vs-Upstream Resolution

> The Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`,
> session 397) commits PhysProof to building every layer of constructive
> 4-D QFT mathematics in-house, regardless of Mathlib status. This
> document answers the implementation question that commit raised:
> *what is PhysProof's relationship to Mathlib (and to other upstream
> Lean projects) now that "waiting for Mathlib" is no longer a valid
> retirement plan?*

## TL;DR

PhysProof is **a peer to Mathlib, not a downstream of it.** When the
mathematics required by a proof exists in Mathlib in a form
PhysProof can use, we use it; when it does not, we build it. The
default is **build in-house**. Upstream PRs to Mathlib are a
separate question (they happen on a different timeline, by separate
process, and do not gate PhysProof's roadmap). The phrase "waiting
for Mathlib" is banned outside historical context.

## Why this is the policy

The charter's argument is short. The Clay Millennium Prize for the
Yang-Mills mass gap has no Mathlib clause. The unconditional
companion `yang_mills_existence_and_mass_gap_unconditional` closes
when PhysProof discharges `constructive_yang_mills_existence_axiom`
against in-house mathematics. If Mathlib happens to ship a relevant
result first, the discharge is faster; if Mathlib does not, the
discharge proceeds anyway. The Prize is awarded for proof, not for
upstream attribution.

The deeper argument is about *agency*. A project that defers its
load-bearing mathematics to an upstream's roadmap inherits that
upstream's velocity, prioritisation, and abandonment risk. PhysProof
cannot afford any of those for the load-bearing parts of its proof.
For non-load-bearing parts (Mathlib's many excellent algebraic and
analytic primitives), we use Mathlib freely and gratefully — the
question is not "do we use Mathlib" but "do we *block on* Mathlib."

The answer is no.

## What this means in practice

### Axiom retirement plans

Every named axiom in PhysProof (`123` as of session 469, historical) carries a
retirement plan. Before the s397 charter, retirement plans named
the missing Mathlib upstream (`"retires when Mathlib gains X"`).
After the charter, retirement plans name **the in-house file +
rough LOC + charter layer** where the work will live. The
charter's Layer 1 (~360 LOC for Nelson essential self-adjointness)
is canonical. (Retired in session 918:
`nelson_analytic_vector_ess_self_adjoint_axiom` is now a theorem of
the same name, about 430 lines in section `NelsonRoute` of
`AnalyticVector.lean`, by a different route from this plan — the
deficiency argument on the closure, not the planned unitary-group
construction.) Layer 7 (Differential geometry / principal bundles,
~600 LOC for ODE existence + equivariant patching) was the original charter
route for `horizontalLift_ode_existence` (the charter filed all three
`horizontalLift_ode_*` / `pathVelocity_const_coords` Picard-Lindelöf
retirements under Layer 7, not Layer 4 — Layer 4 is the Gaussian-free-field
measures; `pathVelocity_const_coords` was subsequently proved as a theorem,
while `horizontalLift_ode_existence` and `horizontalLift_ode_uniqueness` were
kernel-refuted as stated and deleted in s840, with honest restatement tracked
in `docs/STATEMENT-REPAIR-PROTOTYPES.md` §1.2). Each
axiom's retirement is a build-queue item, not a wait-for-upstream
item.

### Mathlib usage at the use-site

When writing a proof, the priority order is:

1. **Mathlib direct.** If `exact?` / `apply?` / a known Mathlib
   lemma closes the goal, use it. Most of PhysProof's analytic
   plumbing (norms, inner products, completeness, dominated
   convergence) is Mathlib calls.

2. **PhysProof in-house lemma.** If we have a relevant lemma in
   our own tree, prefer the local one — it does not depend on
   Mathlib version drift, and its retirement plan is in our
   control.

3. **Named axiom with a charter retirement plan.** If neither (1)
   nor (2) closes, declare an axiom with a docstring naming the
   in-house file + LOC where it will discharge per the charter.
   Do not declare an axiom whose retirement plan is "Mathlib will
   add this."

The shift from (3-Mathlib) to (3-charter) is the operational change
the s397 charter introduced. The shift from (1)-(2) is unchanged.

### Mathlib PRs

PhysProof contributors may submit upstream Mathlib PRs at their
discretion. PhysProof's roadmap does not depend on any of them
landing. When an upstream PR does land in a relevant area:

- The corresponding in-house file becomes deprecated (delete or
  re-export).
- The retirement plan resolves (no axiom to discharge, the in-house
  lemma is the discharge).
- The charter's build queue is shortened by the layer-LOC delta.

This is asymmetric on purpose: upstream PRs are nice-to-have
accelerants, not load-bearing dependencies.

## Categories of upstream interaction

| Category | PhysProof policy |
|----------|------------------|
| Mathlib direct (existing) | use freely |
| Mathlib about to land (PR open) | wait if a few days; otherwise in-house and reconcile later |
| Mathlib missing (charter-named) | in-house at the charter's named file + LOC |
| Mathlib missing (not charter-named) | propose charter addition before in-house work begins |
| Non-Mathlib upstreams (Lean4Lean, Aesop, Plausible) | rely on; no in-house equivalents planned |
| AI-drafted peer libraries (openai/math, AxiomMath/Stacks) | cite and link freely; port single files under the port discipline below; no Lake dependency without a level-2 proposal and Mischa's decision |
| Mischa-side tooling (Hypothesis Selection, dashboard) | in-house, not upstream candidates |

The "propose charter addition" row is the one place the charter is
not yet exhaustive. The 15-layer build queue covers the YM critical
path; non-YM work (Riemann pillar, GUP pillar, AWARENESS extensions)
may need new layers added when their axioms exceed the current
queue's scope.

### AI-drafted peer libraries (added 2026-11-12)

This row records practice that already exists. It was written by a Claude
worker under Mischa's 2026-11-12 "resume all threads, make best decisions";
the decision record is
`META/claude-project/stacks-integration-decision-2026-11-12.md`, and Mischa
can reverse it.

Two large AI-drafted Lean libraries have been reviewed: OpenAI's `openai/math`
(2026-10-06) and Axiom Math's Stacks (2026-11-07). Each time PhysProof ported
a few files and added no dependency. The rule those two rounds followed:

- **The unit of trust is the declaration, not the upstream's tier.**
  `openai/math` marks its own review `unchecked`. Stacks has a human-reviewed
  tier (StacksCore) and an unreviewed one (StacksFrontier). In both cases
  PhysProof reads the statement, and every definition it uses, before a
  declaration is ported or relied on. A second, independent review of a
  32-declaration Stacks sample is recorded in
  `PhysProof/Validation/StacksLabelFidelityTest.lean`; it measures how often
  a tag label claims more than its declaration proves.
- **Port discipline.** A ported file carries a header naming the source
  repository and commit, and its licence. It is recorded in a notice: a row
  in the root `NOTICE.md` for the Stacks ports, and a per-directory
  `NOTICE.md` with a hash-pinned source manifest for the `openai/math` ports
  (which have no root row yet). Its headline results carry
  `assert_pure_kernel`, and it uses no `native_decide`. No upstream build
  file is run. How ported files are
  licensed inside a CC0 repository remains Mischa's decision (`NOTICE.md`).
- **No dependency by default.** A Lake dependency on such a library is a
  level-2 proposal (`AUTONOMY.md`), and matching its toolchain would be a
  level-3 pin change. The conditions under which a Stacks dependency would
  be worth reopening are listed in
  `META/claude-project/stacks-integration-independent-2026-11-07.md`
  (section 4, Layer D).
- **Counts stay PhysProof's.** A ported or cited result is named as the
  upstream's. It enters PhysProof's counts only through the same scanners as
  any other file under `PhysProof/`.

## What was historical

Before s397 (sessions ~234 → 396), the project read like a Mathlib
downstream. `docs/MATHLIB-BLOCKERS-REPORT.md` (s234)
catalogued "26 open sorrys awaiting upstream Mathlib formalisation." The
phrase "Mathlib-blocker" was a recognised classification in the
sorry-db. The retirement plan vocabulary was upstream-shaped.

The s397 charter inverted this. The blockers report's banner now
reads "this document is now read as the historical snapshot of
what later became the PhysProof in-house build queue" (the
s397 update banner; see `docs/MATHLIB-BLOCKERS-REPORT.md` head).
The sorry-db's `mathlib-blocker` tag still exists for `#print
axioms` continuity but the routing goes through the charter's
build queue, not a wait list.

The s402 retirement of the FALSE `stepFun_tendsto_ae_of_finite_borel_measure`
axiom is the canonical example of the inverted policy: an axiom
was retired by *demonstrating it was provably wrong*, not by
waiting for Mathlib to formalise an equivalent. The honest
replacement plan named in the retirement note is in-house.

## See also

- `docs/YANG-MILLS-CONSTRUCTION.md` — the charter document
  (15-layer build queue, ~100k LOC aggregate, priority order)
- `docs/MATHLIB-BLOCKERS-REPORT.md` — historical snapshot (now
  read as the in-house build queue)
- `docs/AXIOM-DISCHARGE-PROTOCOL.md` — how to retire axioms
  honestly (charter-shaped retirement plans)
- `CLAUDE.md` § "Mathlib-eager, in-house-committed" — the
  CLAUDE-instruction expression of this policy
- `PhysProof/Axioms/MathLibDebt.lean` — registry of named
  axioms with charter-shaped retirement plans
- `JOURNAL/session-397.md` — the charter's commit session

## When the policy might change

Two scenarios would prompt a charter revision:

1. **Mathlib ships the entire constructive 4-D QFT stack.** If
   Mathlib's contributors decide constructive QFT is in their
   scope and land the 15 layers PhysProof's charter covers, the
   in-house build queue becomes redundant. The reasonable response
   would be to re-classify our local files as exports from
   Mathlib and delete the charter. As of 2026-05, no such effort
   is known. Even if started, the timeline (years) is incompatible
   with the project's Clay-Prize timeline (months).

2. **Mathlib's stability surface degrades.** If Mathlib's per-
   release breaking changes accelerate (versioning churn, API
   drift), the in-house policy becomes load-bearing for
   reproducibility too — not just velocity. We would then build
   *more* in-house, not less. The current degree of stability is
   acceptable.

Neither scenario is active. The policy stands.

---

*Document established session 469 as EW-8. Resolution of the
charter-vs-upstream tension that the s397 commit introduced
without immediately documenting. Read with `docs/YANG-MILLS-CONSTRUCTION.md`
for full picture.*
