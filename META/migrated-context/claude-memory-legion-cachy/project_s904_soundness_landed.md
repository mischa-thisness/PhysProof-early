---
name: project_s904_soundness_landed
description: "s904–s905 (2026-09-17/18) — Mischa's three Batch-1 soundness decisions landed (S4 560e36c71, S7 fc5d50447, S8 63b2c9181); witness census COMPLETE 43 → 1 (40 structures in 34 files + detector repair + 1 suppressed + zeta kept); the (D) design point; second-seat protocol; remaining queue = audit §5 repairs + the deploy block."
metadata: 
  node_type: memory
  type: project
  originSessionId: 710e9aae-01fb-434a-830c-2541e5a2ff92
  modified: 2026-09-19T16:10:21.017Z
---

**Decisions (Mischa, 2026-09-17, via AskUserQuestion; recorded in
`.proposals.json` notes):** prop-2026-09-09-002 → (a) narrow the free scalar
field to the finite-particle domain; -003 → (A) drop both `@[implemented_by]`
attributes and pay ~15 min of build; -001 → (D) variational tie in the Clay
axiom's hypotheses. All three landed on main the same session, each built
green (8740/8741 jobs) in its own worktree before a rebase + `--ff-only`.

**Shape of (D) as landed** (the one design point not in the proposal):
`IsEulerLagrangeOpOf S D` has TWO clauses — Gateaux derivative along Schwartz
directions at Schwartz configurations, AND Schwartz preservation of `D`. The
second is load-bearing: the admissible action `S(φ) = (∫φ)²` has E-L operator
`2(∫φ)·1`, not Schwartz, so the pinned-representative existential in
`schwingerDysonCondition` would have no witness and the axiom would be false by
a fresh channel. Configurations restricted to Schwartz because Mathlib's
Bochner integral is junk on non-measurable `φ : MinkowskiSpace → ℝ`.

**Second seat.** `physproof-35` (socket `uds:/run/user/1000/cc-socks/9741.sock`)
ran in parallel on s904 in the SAME checkout: map_smul theorem (7659e3c22),
OVD adjoint field (e502335c0), road-001 U4c, bisect decomposition, lattice
refutation, the read-only census verdict fleet (43/43 settled: 41 inhabited,
2 undecided, 0 empty — `META/witness-census-s904/`), heartbeats 655–657, and
the journal/close-out (`make end`). File-level split negotiated by message;
worked without collision.

**Witness census — COMPLETE (s905, 2026-09-18).** 43 rows at s904 start → 1.
40 structures witnessed in 34 files: batch 1 `328dcb2f4` (13), batch 2
`f3fa8b45a` (4 + two disclosures), batch 3 `9824fb572` (8), batch 4
`731efcedf` (11 — its commit title wrongly says "ten" and "16 → 6"; true is 11
and 16 → 5), hand-written `8284acbd3` (3: DigitalEncoding, Interval,
InformationMassGap), `a6286bf96` (ProjectionValuedMeasure4, held until the other
seat's road-001 bloc deletion 1627015f9). Plus: IsCausalSymmetry cleared by the
detector repair `05393b6a8` (Prop-valued structures count theorem producers);
OrthogonalizingEvolution suppressed `unwitnessed-by-design` (s801);
NontrivialZetaZero KEPT and disclosed (Hardy 1914 = build-queue item). Three
rows remain in the anonymous-witness-only tier (CapabilitySpec,
TrivConnectionData, ReflexiveSystem) — out of this programme's scope. One
finding of a new class recorded in a docstring, not filed:
`InformationMassGap.decayRate` is declared and read by no declaration (the dual
of an unwitnessed structure; the census does not look for it).

The fleet died at the account usage window three times (s904 night: 23 of 36
agents; s905: the final wave twice, the second time on Fable credits
exhausted). The seat switched to Opus 5 and wrote the last three by hand.

**Still open after s905 (next session's queue):**
1. Audit `META/audit-papers-source-2026-09-05.md` §5: items 3 (Lean
   statement fixes, L3 → proposals), 4 (honest-count taxonomy), 6 (per-paper
   errata, L2-propose), 7 (tooling, L2 blanket), 8 (README/CLAUDE.md prose),
   10–11 (L1 docstring/refs.bib sweeps). Verification is COMPLETE (2365
   findings, all with verdicts); only repair remains.
2. ~~deploy blocked~~ RESOLVED s905: the Mac line merged (8b0a50c80) and
   deployed; see [[dashboard_published_from_absent_clone]]. The merge brought
   3 PERMANENT sorrys (PvsNPCompiled: p_ne_np_open + 2 siblings), so the
   permanent count reads 32, not CLAUDE.md's 29.
3. Road-001 step E (weighted_stepFun_L2_convergence, the last refuted axiom)
   plus the stale-name sweep of its deletions.
4. `scripts/axiom-stratification.py:359-361` hardcodes "Mathlib Debt" for
   that axiom by name; it should consult `.refuted-axioms.json`. Also 8
   advisory "PVM debt" lines that name no axiom (the s905 prose sweep covered
   only the 16 named ones).
5. The s905 journal was written jointly (peer seat + this seat, sections
   interleaved); session 905 closed via `make end` 2026-09-19.
