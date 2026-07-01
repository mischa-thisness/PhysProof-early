# Session 579 — Hardening low-confidence theorems

## Goal

User directive: `make session && harden low-confidence theorems`. Not the
auto-ranked Nelson-density objective — a deliberate sweep over the *quality*
of the project's weakest files. The operational reading, fixed by the project's
own culture (Statement Verification Protocol + honest-count): **harden = protect
a theorem's honesty** — catch vacuous / circular / weak statements, enforce the
`_unconditional` companion convention *where warranted*, correct overclaiming
docs. Never weaken; never close a permanent admission.

## Method

Ran a Workflow over the 21 files with file-confidence ≤ 66/100 (the s498 audit,
81 sessions stale): **21 Opus auditors (one per file) → 21 Opus default-reject
skeptics**, as an independent pipeline. Agents were read-only; I applied every
edit by hand under the honesty discipline, build-gated through
`scripts/lake-build.sh`. The closed-body honesty detectors were already clean
(`silent: 0`), so the audit targeted what scanners *structurally miss*: vacuous
**conclusions** on `sorry`/`le_refl` bodies (the s573/s574 detector gap) and
docstrings that overclaim. 87 findings; the load-bearing ones were 7
statement-bugs and 21 companion-boundary decisions.

## What we proved / hardened

**Real statement strengthening (vacuous "done" → genuine theorem):**
- `n20q_entropy_bound` (DimensionalEmergence): was
  `game.numQuestions ≤ game.numQuestions := le_refl _` — a number ≤ itself, zero
  entropy content under an "at most numQuestions bits" docstring. Now
  `Fintype.card (Fin game.numQuestions → Bool) = 2 ^ game.numQuestions`
  (`simp [Fintype.card_pi]`): it actually counts the answer-configuration space,
  so the theorem genuinely means "≤ numQuestions bits."
- `csg_preserves_causet` (ClassicalSequentialGrowth): was
  `∃ C', C'.size = C.size + 1`, witnessed by a fresh causet that **ignored**
  `C.order`, `S`, and the downward-closure hypothesis (`_hdown`, unused). Now a
  fully-proved **order-extension** theorem: the new top element's past is exactly
  `S`, the extended order restricts to `C.order` on the old elements via
  `Fin.castSucc`, and the conclusion records
  `C'.order a.castSucc b.castSucc ↔ C.order a b`. `hdown` is load-bearing — it is
  precisely transitivity's discharge in the `C.order a b` + `b ∈ S ⟹ a ∈ S` case.
  Sorry-free; `#print axioms` = `[propext, Classical.choice, Quot.sound]` only.
  Built in an isolated worktree, applied by surgical theorem-swap.

**Vacuity surfaced at the statement level (Level-1 doc honesty):** the 4
HolographicEntropy `*_unconditional` companions (bousso / casini /
holographic_principle / entanglement_is_geometry) and the LatticeLimit companion
were vacuously-true (∃-at-floor / `S = A/4G → S ≤ A/4G` identity / gameable ∃)
under "— OPEN" docstrings claiming "substantive content." Docstrings now flag the
vacuity their own proof-bodies already admitted, and point to the headline opaque
axioms that carry the genuine open content.

**Stale-doc corrections (honesty):** `RiemannHypothesis` header ("all theorems
sorry'd" → file is sorry-free), `TuringComplete` ("two sorrys remain" → proved,
`assert_no_sorry`-guarded), `ClusterExpansion` (pressure-bound ≠ spectral-gap;
`polymerDistance := 1` placeholder), `PVMIntegration` (`integralBounded` axiom
dependency; `assert_no_sorry` checks `sorryAx` not axioms), AdjointBundle
(identity `adjointAction` placeholder).

**21 smoke-tests** (`#check`/`example`, CLAUDE.md principle 6) across 9 files.

## What we advanced but didn't complete

The 4 vacuous HolographicEntropy companions need a *design decision* (restate
against an independent quantity + honest `sorry`, moving the `assert_no_sorry`
guards; or retire and rely on the headline opaque-axiom pattern). Filed as
Level-2 `prop-2026-05-31-001` rather than auto-applied — it changes the s247
honest-count contract on a Targets capstone.

## What worked / what didn't

- **Worked:** the audit→adversarial-verify pipeline. The skeptics *applied + rebuilt
  + restored* each candidate edit, so the apply-now set was build-pre-verified. The
  default-reject posture correctly downgraded 5 "warranted-companion" findings and
  held all 7 statement-bugs as report-only (they need proof/design, not mechanical
  application). The worktree-prove-then-surgical-swap pattern landed the csg proof
  sorry-free without an `.olean` stampede.

- **Didn't (and shouldn't have):** the naive read of "companion-convention
enforcement" would have added ~21 `_unconditional` sorry companions. **The
auditors refused 19 as unwarranted** (textbook results / opaque-Prop idioms) and
the verifier caught 2 more (SymmetryRecovery) as the AVOID-listed
"Nonempty-of-opaque-axiom" pattern. That discrimination *is* the deliverable.

## Proof patterns discovered

- **Surface, don't soften.** When a statement is vacuous but the honest fix is
  blocked on infra (LatticeLimit → TransferMatrix eigenvalue export) or is a
  design decision (HolographicEntropy companions), the Level-1 move is to lift the
  vacuity admission from the *proof-body NOTE* up to the *signature/docstring*, so
  a reader of the type alone isn't misled. Honesty as a documentation invariant.
- **`Fin.lastCases` × `Fin.lastCases` for one-element causet extension.** The
  4-case order definition (old/old, old/new, new/old, new/new) discharges the
  three partial-order axioms by nested `Fin.lastCases`, with downward-closure
  feeding exactly the one transitivity case that bridges old→new.
- **`Fin.cast h.symm` to state an order-extension over an abstract `∃ C'`.**
  `a.castSucc : Fin (C.size+1)` isn't defeq to `Fin C'.size` for bound `C'`;
  bundling `(h : C'.size = C.size+1)` and transporting recovers a non-vacuous,
  typecheckable equivalence that is the identity at the `rfl` witness.

## Difficulty calibration

- doc-hardening / vacuity-surfacing: TRIVIAL (build-safe, ~minutes each).
- `n20q_entropy_bound`: EASY (one `simp [Fintype.card_pi]` once the honest
  statement is chosen — choosing the statement was the work).
- `csg_preserves_causet`: MEDIUM (a real ~70-line `Fin.lastCases` proof;
  delegated to a worktree builder, ~12 min wall, landed first build-clean after
  the agent's own iteration).

## Literature

- **Wheeler, J. A. (1990). *Information, Physics, Quantum: The Search for Links.***
  Proc. 3rd Int. Symp. Foundations of Quantum Mechanics, Tokyo, 1989, 354–368.
  Source of "Negative Twenty Questions" — reality from yes/no answers, "It from
  Bit." Grounds the `n20q_entropy_bound` reading (numQuestions binary answers ⟹
  ≤ 2^numQuestions distinguishable realities ⟹ ≤ numQuestions bits).
  https://philpapers.org/archive/WHEIPQ.pdf
- **Rideout, D. P. & Sorkin, R. D. (2000). A classical sequential growth dynamics
  for causal sets.** *Phys. Rev. D* 61, 024002 (gr-qc/9904062). The CSG model that
  `csg_preserves_causet` formalizes: elements born one at a time, each choosing
  its past among existing elements — the order-extension proved here is the
  single growth step. https://arxiv.org/abs/gr-qc/9904062
- Internal: `docs/WITNESS-DEPTH.md` (s247 `_unconditional` companion convention —
  the companion must *carry* the open problem, the criterion the 4 HolographicEntropy
  companions fail); the s573/s574 sorried-conclusion-vacuity detector gap (the
  class all 7 statement-bugs belong to).

## Formalization insights

The single most important call this session was *negative*: knowing when adding a
companion is dishonest. A `theorem foo_unconditional : Holds := sorry` over an
opaque `Holds` Prop, or over a named axiom standing for a textbook result, fakes
intent to re-derive a classical theorem from scratch. The named axiom already *is*
the honest end state. This resolves the briefing's recurring "L4 placeholders
without companions" flag with the honest answer: don't add them — and it explains
the s247 convention's 0% win rate on those targets (the AVOID list). The convention
is for *project-intended placeholders* (a witness-depth gap we mean to close), not
for results we never intend to formalize.

## In plain language
This session was a quality inspector's sweep through the project's worst-rated storerooms. Some crates were stamped "holds 20 units of information" but, opened up, contained only a slip reading "a number equals itself" — pure filler; the inspector either repacked them with the real count of possible contents, or, where an honest refill needed shelving that doesn't exist yet, at least rewrote the outside label so nobody is fooled by the stamp alone. The harder and more valuable call was the restraint: refusing to staple fresh "we'll manufacture this from scratch someday" IOU tags onto crates already honestly marked as store-bought textbook goods — those tags would have faked an intention the project never had.
Analogy confidence: 80/100

## How this connects to the mass gap

Indirect but real: PVMIntegration (the 3843-LOC functional-calculus engine behind
Stone's theorem and `HasMassGap`) now documents its `weighted_stepFun_L2_convergence`
axiom dependency and the `assert_no_sorry`-vs-axiom distinction at the point of use
— so the YM road's honest-count is legible where it was previously only legible to
someone cross-referencing `PVMIntegrationAxiomAudit.lean`. LatticeLimit's vacuity
surfacing keeps the lattice-continuum-limit companion from being mistaken for
content-bearing on the constructive-QFT track.

## What should happen next

1. Resolve `prop-2026-05-31-001` (restate-or-retire the 4 HolographicEntropy
   companions). Recommendation in the dossier: retire casini/holographic/entanglement
   (no stronger statement is build-stateable pre-Charter-Layers-9–12); drop the
   "OPEN" claim on bousso or restate against an independent `S`.
2. The `NegativeTwentyQuestions.consistent : ∀ k, True` vacuous *field* (under a
   docstring claiming "each answer is consistent") — needs a real consistency
   predicate; design decision, flagged not changed.
3. Re-rate the file-confidence audit (8-agent s438 protocol) — it is 81 sessions
   stale; the map this sweep used predates ~80 sessions of churn.
4. Back to the Nelson density sub-theorem (the standing #1 target) for the next
   proof session.

## Open questions

- Is surfacing a vacuity at the docstring level (while leaving the vacuous proof)
  a genuine hardening, or a half-measure that should always escalate to
  restate-or-retire? This session treated it as the honest Level-1 floor with a
  Level-2 proposal on top; the tension is real.
- How many of the other ~210 rated files carry sorried/le_refl-conclusion vacuities
  the closed-body detectors miss? This sweep found 7 in 21 low-confidence files; a
  dedicated *sorried-conclusion vacuity linter* (the standing s573/s574 want) would
  generalize the catch beyond a manual audit.

## Sorry status changes

None. Open 11 (8 attackable + 3 permanent) / done 811 — **unchanged**. The two
statement-bugs fixed (`n20q`, `csg`) were vacuous *non-sorry* theorems the
detectors never tracked, so quality rose without moving the ledger — the honest
signature of a hardening session. The 1 DB "vacuous" is a pre-existing known item.

## Files modified

15 Lean files (DimensionalEmergence, ClassicalSequentialGrowth, HolographicEntropy,
LatticeLimit, RiemannHypothesis, TuringComplete, PVMIntegration, SymmetryRecovery,
WheelerDeWitt, GaugeQuotient, WickRotation, ClusterExpansion, AssociatedBundle,
PrincipalBundle) + `META/hardening-dossier-s579.md` + `.proposals.json` + `.sorry-db`.
6 commits. Full build clean (8557 jobs, 0 errors, all linters pass).

## Session audit

Honest-count discipline held throughout: no statement weakened, no permanent
admission touched, no fake-intent companion added. Every doc claim verified against
source before writing (referenced identifiers, axiom-vs-theorem status, placeholder
values). The work that looks smallest — the 21 REFUSED companions — is the work that
most embodies the project's culture.
