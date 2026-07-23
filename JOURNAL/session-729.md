# Session 729 — 2026-07-23 (ST-A7 Stage 1 LANDED: U(t) sheds the axiom — the unitary group rides the continuous calculus, 8 kernel certificate pins)

## Goal

Loop iteration 4: execute Stage 1 of the banked ST-A7 program
(`META/st-a7-path-b-program-2026-07-23.md`) — swap `spectralUnitaryOp`'s
body from the measurable `integralBounded` to the axiom-free
`integralBoundedContinuous`, re-point the five unitary-group proofs to
the continuous twins, pin with `assert_not_axiom` certificates.

**Outcome: LANDED, everything first-round.** One worktree builder
executed the banked spec exactly (anchors re-verified by name first, per
the rot rule); I applied by diff-and-cp and re-built on main myself
(8290 jobs clean, downstream included). Bonus beyond the bank:
`spectralUnitaryGroup` itself (all three fields) and
`spectralUnitaryGroup_strong_continuity` also certified axiom-free — the
ENTIRE unitary-group half of Stone's theorem no longer rides
`weighted_stepFun_L2_convergence`. Eight kernel pins in
`PVMIntegrationAxiomAudit.lean`. The generator half still
statement-inherits via `Represents` — untouched, named, Stages 2-3's job.

## What we proved

- `expFun_continuous` (new, 5 LOC) — the witness the continuous calculus
  needs; the proof existed inline as `hexpFun_cont` since the file was
  written.
- `spectralUnitaryOp` def body swap + five proofs re-pointed:
  `_inner_preserving` (adjoint→comp→one chain, conj-side continuity via
  `continuous_star.comp`), `_surjective`, `_map_add` (the
  `congr 1`/proof-irrelevance trick works identically on `Continuous`
  Props), `_map_zero`, `_strong_continuity` (hypothesis re-plumb only;
  its 140-line stepApprox core untouched). No statement changed; no
  sorry introduced (diff greped).
- Eight `assert_not_axiom … uses weighted_stepFun_L2_convergence` pins —
  kernel-checked `collectAxioms` absence, the fail-closed certificate
  per the s573 ST-A6 pattern.

## What we advanced but didn't complete

Stages 0/2/3 of the program (API lemmas + window extraction; clamp
calculus; RepresentsC + BK restatement) — banked, priced, not started.
The endgame (BK witness closure = Nelson + kernel only) is 2-3 sessions
out.

## What worked / what didn't

**Worked.** The full bank-verify-build-audit chain in one arc: recon
agent banks the spec (s728) → builder agent executes in a worktree →
orchestrator re-verifies (diff sorry-grep + independent main build).
Every seam re-derived; zero rounds lost. The banked spec's line numbers
had already drifted (s726-727 edits) and the relocate-by-name rule
absorbed it silently.

**Didn't.** Nothing failed this iteration. The near-miss worth
recording: the certificate file needed `import StonesTheorem` added —
the builder caught it; a spec-writer should list certificate-file import
edits explicitly next time.

## Proof patterns discovered

- **The continuous-twin swap is mechanical when the twin API is
  complete**: bound witnesses carry over (proof irrelevance), continuity
  witnesses compose (`continuous_star.comp`, `.mul`), and
  `congr 1`-on-symbol-equality doesn't care which Prop class the side
  conditions live in. Interface-kind gap, confirmed at interface-kind
  price — the first prediction made WITH the gap-kind taxonomy, and it
  held exactly.

## Difficulty calibration

- s728 prediction: "Stage 1 (interface-kind) lands in ≤ half a session
  with all five re-pointed proofs closing on existing twins" — **HELD
  exactly** (all five, first build round, one worktree pass).
- The gap-kind taxonomy (hb 453) is now 2-for-2: interface-kind priced
  right (Stage 1), mathematical-kind respected (Stage 0 not attempted in
  the same window).

## Literature

- Reed & Simon, *Methods I*, Thm VIII.8 (the unitary group U(t) whose
  in-repo calculus is now axiom-free) and VIII.4 (Stone).
- The s573 `assert_not_axiom` certificate pattern
  (PVMIntegrationAxiomAudit.lean) — extended by 8 pins.

## Formalization insights

- A def-body swap propagates axiom-freedom to every downstream theorem
  whose TYPE doesn't name the measurable calculus — the exact inverse of
  the statement-contagion mechanism that makes the rest of ST-A7 need
  parallel definitions. Both directions of the same lesson in one
  program.

## In plain language

Quantum mechanics' clock — the operator that advances "now" to
"later" — was assembled years ago with a scaffolding assumption bolted
on, not because the clock needed it but because the assembly line's
cutting tool did. Today the clock was re-assembled with the smooth tool
whose certification already existed, every gear re-seated on the first
try, and eight inspection tags now hang where the scaffold stood,
machine-checked to say "no assumption inside." The pendulum's
mathematical guts (the generator) still await the same treatment — that
rebuild is priced and staged. **Confidence 85/100.** Breaks: the "clock"
is U(t) = e^{iλt} integrated against a spectral measure, and the
"inspection tags" are kernel `collectAxioms` checks — stronger than any
physical inspection; also the scaffold still stands under OTHER
machines (the measurable calculus keeps the axiom by design).

## How this connects to the mass gap

e^{-iHt} is the object every Hamiltonian claim ultimately animates —
the Clay problem's H generates exactly such a group. The repository's
U(t) construction is now axiom-free at the calculus level, which
tightens the honest chain: mass-gap predicate (s719 witness) →
Represents tie (s726-727) → unitary evolution (today). What remains on
this road is the generator direction of Stone's theorem and the clamp
program's Nelson-only endgame — both priced.

## What should happen next

1. **Stage 0** (three continuous-namespace API lemmas + the
   window-machinery extraction from the private proof) — one dedicated
   session, mathematical-kind; the bank's per-lemma routes are named.
2. **Stages 2-3** (clamp calculus; RepresentsC + BK restatement +
   double-axiom drop) — after Stage 0; never one-shot.
3. **Prediction (calibration hook):** Stage 0 produces either all three
   lemmas in one dedicated session or a named sub-gap in the windowed
   bound (the extraction is the risk term); the positivity lemma closes
   first and cheapest of the three.

## Open questions

- Should spec-banks list certificate-file import edits explicitly (the
  one near-miss this iteration)? One data point; adopt if it recurs.

## Sorry status changes

None — 7 open / 682 done unchanged; 17 permanent admissions untouched.
New declarations: `expFun_continuous` + 8 certificate pins; zero new
axioms; zero sorrys.

## Session audit (22 dimensions)

Worktree build clean (2925/2927/8309 jobs) AND independent main re-build
clean (8290 jobs) — build-as-verified on both sides of the seam. Diff
sorry-greped before apply. No statements changed (agent contract +
diff-verified). Certificates are kernel checks, not lint.

## Files modified

`StonesTheorem.lean` (+58/−42), `PVMIntegrationAxiomAudit.lean` (+22).
Commits: worktree `e4820451a` (agent), main Stage-1 commit + artifacts.

## Activity log highlights

- `session_start 729` — Stage 1 declared.
- agent `strategy`/`proved spectralUnitaryOp_swap` — from the worktree.
- `proved spectralUnitaryOp_swap` (orchestrator) — landed on main with
  independent re-build; 8 kernel pins; the gap-kind taxonomy's first
  exact hit.
