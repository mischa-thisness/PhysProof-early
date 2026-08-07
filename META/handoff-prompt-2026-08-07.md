# Handoff prompt — resume the 2026-08-06 full-audit execution

Paste the block below into a fresh session in `/home/mischa/projects/PhysProof`.
It is self-contained: it assumes no prior context.

*(Alternative: `claude --resume f0d0cc1d-1c15-4edc-86c8-810640f0b8ab` restores
the original conversation with all thirteen agent summaries in context — but
see the resume hazard in `META/session-recovery-2026-08-07.md`: the session's
last two edits are on disk but absent from the transcript, so it will try to
redo them. The prompt below has no such problem.)*

---

```
You are picking up an execution run that a hard system freeze interrupted on
2026-08-06 at 21:00:42 local, six minutes in. Read the session contract first
(CLAUDE.md, AUTONOMY.md, DIRECTIVES.md, PROTOCOLS.md, OPERATIONS.md, all of
docs/*.md), then these three recovered files, which are the mandate:

  META/session-recovery-2026-08-07.md      — what happened, exact disk state
  META/audit-2026-08-06-synthesis.md       — the assessment driving the work
  META/audit-2026-08-06-agent-summaries.md — 13 agent findings with file:line

BACKGROUND. A thirteen-agent audit read all 364 Lean files (251,636 lines)
plus the 278-script tooling layer end-to-end and produced the synthesis
above. Mischa's instruction was "do it all, start with the decision session
queue". The session then approved the entire proposal backlog and split the
work into five bundles, A–E. It was executing Bundle A when the machine died.

GROUND TRUTH — verify this yourself before touching anything:

  git log --oneline -1          # expect 34c9fc057
  git status --short            # expect uncommitted work, described below
  git diff --stat scripts/
  git worktree list

Uncommitted in the working tree, all of it intentional and already correct:

  1. .proposals.json — 26 open proposals flipped to approved by the decision
     session, each noted "execute per Bundle A". This is the decision
     session's real output. Do not re-run the approvals.
  2. scripts/sorry-db-guard.sh — DONE. Full rewrite making the guard
     diagnosis-only (snapshot, rebuild, compare a normalized view stripping
     proof_kind/meta/timestamp, always restore). Closes prop-2026-08-02-005
     and prop-2026-08-03-001. Passes bash -n. It is UNTESTED functionally —
     exercise it before relying on it, including one known-bad probe.
  3. scripts/end-session.sh — DONE. Ghost-session gate (prop-2026-08-02-001):
     stub minting now requires .session-number to confirm allocation instead
     of inferring from journal mtime. Passes bash -n. Also untested.

DO NOT REDO items 2 and 3. Their edits landed on disk but their transcript
records were lost in the freeze, so any account of that session will look
like they never happened. The working tree is authoritative; read the diffs.

The four agent worktrees under .claude/worktrees/ are pristine at main's HEAD
with zero changes — their agents (Borel-grade HasMassGap migration, ODE pair
option-2 restatement, Stone bridge DCT lemma, small soundness fixes batch)
died before writing anything. Re-dispatch them clean when you reach the
bundles that need them.

THE WORK. Bundle A is in progress; B–E are queued. Full descriptions are in
the recovery file; in short:

  A  Tooling fixes in main tree — 2 of 13 items done (above). Remaining:
     stratification phantom-axiom fixes, loop-lock fd close, end-session
     explicit staging, network timeouts + wedged-daemon restart, svg_overlap
     noise, driverless watcher, proposals<->sorry-db trigger, release-audit
     path, kernel-gate advisory wiring, the {scanned:N} guard pattern,
     emission pipeline repair.
  B  Honest-count reclassification — retag 2 inconsistency-vacuous;
     reclassify the 4 axiom-discharge evasions (YM 4D/3D, lattice, CPT) to
     axiom_discharged and delete the evasion comments; disclose or demote
     ~10 undisclosed vacuities inside genuine:591; add a
     conclusion-defeq-to-axiom semantic detector; publish the genuine-count
     delta in journal, dashboard, and a papers erratum.
  C  Soundness sprint — worktree agents for ODE option-2 restatement and the
     SSA/relu/Sturm hypothesis fixes; main tree for the weighted_stepFun
     FALSE-AS-STATED record, junk-entangled markings, spectral quartet
     deletion with tombstones, dead-script deletion, build-log untracking,
     AxiomCooccurrence wired into make integrity.
  D  Clay-statement repair + Stone bridge — Borel-grade HasMassGap /
     SpectralMeasure migration, then WightmanTheory field repairs
     (schwingerDyson strengthening, W6 x' pinning via poincareRep_domain,
     translations_generated Stone field), OS-recon input tie, HasCausalOrder
     mixin, the DCT lemma for h_stone_quot_conv, then cpt_preserves_mass_gap
     via the s711 reduction.
  E  Prose sweep + citation scrub + close-out — self-deprecating drift sweep
     (MT / HarmonicOscillator / FockSpace / Rich / Reconstruction headers),
     wrong-abstract REFERENCES scrub and disable the enrichment path,
     Convention attribution swap, 102-char fixes; then journal >=95, session
     SVG + mobile twin, heartbeat, make end, deploy.

Work A -> E in order. Land and commit in coherent pieces rather than one
sweep; every Lean change must typecheck via scripts/lake-build.sh.

FOUR CONSTRAINTS THAT ARE EASY TO GET WRONG HERE:

1. The recovered agent summaries are summaries of full reports that no longer
   exist — the originals were written to /tmp, which is tmpfs, and the reboot
   erased them. Every finding you act on must be re-verified against source
   before you edit anything. Several findings are explicitly auditor-derived
   arguments that were never kernel-checked; the synthesis says so, and for
   the three "false axiom" claims formalizing the refutation IS the first
   step, not a formality. Do not treat a recovered summary as a verified fact.

2. Never write a deliverable to the session scratchpad under /tmp. It is a
   RAM disk. Agent reports, audit output, anything expensive to regenerate
   goes to META/ or reports/. Require every agent you dispatch to return a
   self-contained executive summary in its final message, because that is the
   only channel that survives a machine failure.

3. Bundle B lowers the published genuine count and Bundle D changes what the
   flagship Clay statement MEANS. Both are covered by "do it all", but
   neither should land quietly — surface each explicitly in the commit
   message and the journal, with the before/after numbers stated plainly.
   This project's whole discipline is that a number nobody can audit is worse
   than a smaller number that anyone can.

4. Honesty discipline governs, as always: sorry is always the right answer
   when something does not close, type signatures never get weakened to make
   a proof land, and a conclusion that repackages its own hypothesis is a
   specification rather than a proof.

Start by verifying ground truth, then continue Bundle A.
```
