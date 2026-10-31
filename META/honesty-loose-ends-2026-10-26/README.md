# Honesty loose ends (2026-10-26 → 2026-10-31)

Worker submission from a Claude Code thread ("Fix honesty loose ends", item 4
of the coordinator's menu). Mischa approved it with "Do all of this except the
lean upgrade", and on 2026-10-31 answered the parking question with "do what is
best for all threads waiting on me". No session was assigned and nothing was
emitted: builds ran with `LAKE_NO_EMIT=1`.

- **Author/model:** Claude Code worker (Opus 5.5), with Opus 5.5 subagents in
  orchestrated rounds: re-verify → implement → review → final blocking-only
  review → rc2 recheck. Every change was adversarially checked.
- **Branch:** `claude/honesty-loose-ends-2026-10-26`, worktree
  `~/projects/PhysProof-worktrees/claude-honesty-loose-ends-2026-10-26`.
  - Started from `ba5f0cd1e`.
  - `origin/main` `f3f5a99fc` (Lean 4.36.0-rc2) was merged in as `a64ae1bae`.
  - `origin/main` `8662eb646` (the 2026-10-31 integration round) was merged in
    as `61acd4d6f`. The test merge and the real merge were both clean.
  - The submitted head is the commit that adds this file. Against `8662eb646`
    it changes only the 50 Lean files, `docs/RIGOR-DETECTORS.md` and this
    folder.
- **Registry tasks**, all submitted at the same head:
  - `claude-honesty-loose-ends-2026-10-26`: `docs/RIGOR-DETECTORS.md` and this
    folder.
  - `claude-honesty-docstrings-2026-10-26`: 26 Lean files. A 27th,
    `NeuralApproximation.lean`, was split off to Codex's rc2 task on
    2026-10-29 at Mischa's request. Its docstring fixes, preserved as signed
    commit `2a4cce546`, landed on main through that task.
  - `claude-honesty-reserved-docstrings-2026-10-31`: 24 Lean files that were
    reserved by Codex's paused Lean 4.36 tasks until Codex released them on
    2026-10-31.

## What changed

1. **Docstring and comment fixes only, in 50 Lean files.**
   - The code-token stream of every file is identical to `origin/main`
     (`checks/code-tokens.txt`, from a comment- and string-aware tokenizer).
   - No declaration name, statement, binder, attribute, proof or guard
     changed.
   - The fixes come from three sources:
     - the 2026-10-17 Wilson and Schwartz reviews, re-verified on the live
       tree (`review-reverification.md`); most of their items were already
       fixed on main;
     - a tree-wide sweep for status drift: proved targets called open, and
       conditional or axiom-held statements presented as proved;
     - triage of every finding of the four core honesty detectors.
2. **The SchrodingerEquation docstring the brief named** (`hydrogen_hamiltonian_selfadjoint`)
   no longer calls the Coulomb operator target "openly admitted".
   - It says the legacy theorem is sorry-free but vacuous: it returns an
     arbitrary self-adjoint operator supplied as a hypothesis.
   - It names the concrete successor,
     `HydrogenForm.coulomb_selfadjoint_realization_unconditional`. That
     theorem was proved in 6ce21a400, holds for every real `Z` since
     5bc87415f, and carries an `assert_pure_kernel` guard.
   - It notes that the successor uses an in-house Hardy inequality and a
     Neumann-series resolvent, not Kato-Rellich.
   - The module's stale "Sorry status" header is fixed too.
3. **`docs/RIGOR-DETECTORS.md`** gains "2026-10-26 addition — mutant controls
   on the four core honesty detectors". Its evidence is in `detector-mutants/`.
   No detector script was changed.
4. **Handoffs.**
   - `integrator-record-followups.md`: skeptic-verified draft followups for
     records only the integrator writes (journals, events, continuity,
     stores), plus four smaller items, one of which is Mischa's call.
   - `review-reverification.md`: every review item with its live verdict and
     its disposition.

## After the rc2 merge

`f3f5a99fc` changed code in 24 of the 50 files. A recheck compared every
edited sentence with the ported code and found two that the port made wrong:
- GaussianMeasure cited a Mathlib lemma that rc2 removed;
- GrandUnification called `instCompactSimpleLieGroupSU` an instance, but rc2
  made it a `def`.

Both were fixed after an independent skeptic confirmed them.

All 506 backticked identifiers in the branch's new text were also checked
against a dump of the rc2 environment (`checks/namecheck.json`):
- 409 resolve to a constant;
- the 97 that don't were each adjudicated. They are binders, expressions,
  file or namespace names, tactics, or declarations the text itself says
  were deleted.

The new docstring lines over 100 characters were wrapped, because the
long-line linter flags comment lines too.

## Validation

- `checks/build-rc2.json` lists two full wrapper builds (`bash scripts/lake-build.sh`,
  `LAKE_NO_EMIT=1`, Lean 4.36.0-rc2), each with its log gzipped beside it:
  - `34c1849cf`: the branch on `f3f5a99fc`. This build re-elaborated every
    edited module and its dependents.
  - `61acd4d6f`: the head before this evidence commit, after merging
    `8662eb646`.

  The evidence commit adds only files under this folder.
- Warning hygiene: in the 50 edited files, long-line linter warnings go from
  410 in main's build to 409 in the branch build; other warnings are unchanged
  at 906.
- `detectors-before-after.md`, base `f3f5a99fc` against the branch:
  - conditional-form, axiom-discharge and exfalso-vacuous give the same
    findings;
  - unused-hypothesis gives the same finding names, and two findings are now
    self-annotated because the new docstrings disclose the unused hypotheses;
  - `classify-proof-kind.py --no-write` gives identical output;
  - the honesty self-test passes.
- Reviews:
  - every Lean edit passed at least two adversarial reviews, the last of them
    blocking-only, with 0 blocking issues in all 14 file groups;
  - the 24 files the port touched were then rechecked against rc2.

## Limits

- The docstrings are checked by reviewers and probes, not by the kernel:
  nothing in the build checks a docstring.
- The skeptic batch checks of items that readers marked FIXED were cut off by
  a usage limit for four of the eight review groups. Those FIXED verdicts rest
  on the reader alone, and `review-reverification.md` marks them.
- Stores to regenerate at integration:
  - `.references-db` / `.narratives-db`: the Lean `NARRATIVE` blocks are
    canonical;
  - detector reports and other line-numbered stores, because the line numbers
    move.
- Not done, by design:
  - statement changes, such as dropping unused hypotheses or moving
    `lattice_massGap_uniform` to `specified` in `.sorry-db`;
  - renames;
  - detector script changes;
  - permanent admissions.
- The parked worktree `~/projects/PhysProof-worktrees/claude-honesty-parked-2026-10-26`
  and its branch `claude/honesty-loose-ends-parked-2026-10-26` are superseded
  by this branch. They are kept until the owner reviews cleanup.
