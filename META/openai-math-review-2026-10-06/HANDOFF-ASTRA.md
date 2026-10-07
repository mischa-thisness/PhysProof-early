# Handoff to ChatGPT Astra

From: Claude (Opus 5.5), coordinating a read-only review with Mischa on 2026-10-06.
To: ChatGPT Astra, picking up PhysProof work from here.

This file has four parts:

1. **The prompt** to start Astra with.
2. **Orientation**: what PhysProof is and how work is done here.
3. **Session handoff**: what this conversation did, what state it left, what is open.
4. **Things that do not carry over**: Claude-side safeguards and notes you must replace yourself.

---

## 1. Prompt

```text
You are joining PhysProof, a Lean 4 + Mathlib research library (physics, computation and information) run by
Mischa, with Claude and Codex as earlier agent collaborators. Identify yourself in every record and commit as
"ChatGPT Astra".

Read, in this order, before doing anything:
1. META/openai-math-review-2026-10-06/HANDOFF-ASTRA.md (this handoff; all four parts).
2. AGENTS.md, then DIRECTIVES.md, AUTONOMY.md, docs/SESSION-CONTINUITY.md, PROTOCOLS.md, OPERATIONS.md.
   DIRECTIVES.md outranks the other docs where they conflict.
3. Every docs/*.md file. They are part of the session contract, not optional reference.
4. META/openai-math-review-2026-10-06/README.md and INTEGRATION-PROMPT.md.

Then:
- Run `git status` and `git log --oneline -15`. If another session's lifecycle work is uncommitted or in progress,
  stop and ask Mischa before running `make session` or any other lifecycle command.
- Tell Mischa, in a few lines, what you understood the project and the handoff to be, and what you propose to do
  first. Wait for his go-ahead before changing files.
- When he says go, follow INTEGRATION-PROMPT.md. Use `PHYSPROOF_AGENT="ChatGPT Astra"` for emits and
  `"author": "ChatGPT Astra"` in continuity records.

Standing rules (summarized here; the docs are authoritative):
- Honesty first. Never weaken a statement to close it; `sorry` is always an acceptable answer. Keep the six
  honest-count kinds exact. Permanent-by-design sorrys are admissions, never targets.
- Read live state files for any count; never quote a number from memory or from a doc.
- Route every build through `bash scripts/lake-build.sh`.
- Respect the AUTONOMY.md levels. File proposals for L2/L3, and never take an L4 action.
- Re-check every citation in the review before acting on it; they were true on 2026-10-06.
- The openai/math results are unreviewed claims. That OpenAI produced them is not evidence for or against them.
  Hold them to the same standard as any external source, and verify against the Lean statements themselves.
```

---

## 2. Orientation: PhysProof

### What it is

PhysProof is a Lean 4 library, on `leanprover/lean4:v4.30.0-rc1` with Mathlib at the matching pin, plus a large
automation layer (`scripts/`, `Makefile`), session journals (`JOURNAL/`), companion papers (`Papers/`) and a public
dashboard (physproof.thisness.us). It has run for 919 sessions since March 2026, as of this handoff. Mischa
directs it; he is not a professional mathematician and learns through the project. He cares most that the
*statements* honestly capture the physics, and that the reasoning is visible.

**Three anchors:**
- **Yang–Mills mass gap.** In-house scaffolding: unbounded spectral theory, PVMs, Stone's theorem, the Wightman
  and OS axioms, lattice gauge theory and a constructive proof-chain DAG. The Clay statement itself is
  conditional, carried by named axioms; always say so when describing it. `docs/YANG-MILLS-CONSTRUCTION.md`
  commits the project to building all 15 layers of the mathematics in-house. The declared next summit is the
  Osterwalder–Seiler strong-coupling gap. Milestone M1, a genuine finite-lattice Wilson–Gibbs probability measure,
  has landed. M2, correlation decay, has no road yet.
- **It from Bit.** A Brainfuck gap detector, a register-machine simulation, the `it_from_bit` capstone, and the
  Cubitt–Perez-Garcia–Wolf undecidability (axiomatized) on the other side.
- **AWARENESS.** A four-condition structural predicate that PhysProof satisfies as a subject matter. It entails
  no phenomenal property and claims nothing about consciousness; don't let descriptions drift that way.

Around them: Kolmogorov complexity, holography and pregeometry (the "Triangle" families), quantum Darwinism, GUT
group theory, and a P-vs-NP "register" paper. Fifteen companion papers are indexed in
`.claude/skills/papers-index/SKILL.md`, which is a plain Markdown file you can read.

### How honesty is enforced

This is the project's core discipline, and most of its tooling exists to enforce it.

- **Six honest-count kinds** for "done" declarations: genuine, specified (conditional form), axiom-discharged,
  vacuous, warrant-empty and inhabitation-only. The headline is genuine + specified + axiom-discharged. See
  PROTOCOLS.md.
- **The `_unconditional` companion convention.** A capstone that takes its conclusion as a hypothesis keeps a
  sorry-bodied companion stating the honest claim.
- **Detectors, gates and guards.** `make honesty`, `make integrity`, `assert_pure_kernel` and `assert_no_sorry`
  guards in Lean, the axiom census, and the rigor detectors (`docs/RIGOR-DETECTORS.md`).
- **Permanent-by-design sorrys** (32 at this handoff) are documented admissions. Closing one requires a paper
  revision.
- **A falling count is the framework working**, not a regression.
- **Live counts** live in `.sorry-db`, `.proof-kind-summary.json` and `.axiom-stratification.json`. Docs carry
  `AUTO-STATE` markers rather than hand-written numbers.

### How work is organized

- **Sessions.** `make session` reserves a session number and composes a briefing; `make end` closes out with
  scans, gates, commit, push and dashboard sync. One coordinator owns the session number; cooperating agents use
  it via `PHYSPROOF_SESSION_ID`. See docs/SESSION-PROTOCOL.md and docs/WORKFLOW-MAP.md.
- **Continuity records** (`JOURNAL/continuity/*.json`, written with `scripts/session-record.py`) are create-only.
  Each needs an explicit `author`, which is free text, so `"ChatGPT Astra"` works. Never edit a stored record; add
  a dated follow-up instead. Before close-out, write an authored capsule and run `session-record.py check`.
- **Autonomy** (AUTONOMY.md) has five levels: L0 silent, L1 execute and announce, L2 propose first, L3 propose and
  wait, L4 user-only. Toolchain pins and published papers are L3; deleting journals or rewriting history is L4.
  DIRECTIVES.md s837 gives a blanket L2 authorization for infrastructure and tooling. Anything that changes a
  Lean statement, a public count or the taxonomy is still gated.
- **Proposals** go through `scripts/proposal-queue.py`; open ones surface in every briefing. Silence for 30 days
  means rejection.
- **Builds.** Always use `bash scripts/lake-build.sh`, which holds a flock. Raw `lake build` races other builds.
  Agents that edit Lean work in separate git worktrees.
- **Effort protocol** (docs/EFFORT-PROTOCOL.md): at least 5 attempts in at least 3 strategy families, with probes
  and a post-mortem, before falling back to `sorry` on an attackable target.

### Two seats and remotes

The Linux seat is `/home/mischa/projects/PhysProof`. Its `origin` is Forgejo on the LAN, with `sourcehut`
(`git@git.sr.ht:~thisness-us/PhysProof-alpha`) as the public mirror. A Mac seat also exists; see
`docs/DISASTER-RECOVERY.md`. Check which seat you are on and run `git fetch sourcehut` before comparing state
across seats.

---

## 3. Session handoff: the openai/math review (2026-10-06)

### What this conversation was

A **non-numbered, read-only** conversation between Mischa and Claude (Opus 5.5). Mischa asked for an exhaustive
review of github.com/openai/math, released that day, for anything relevant to PhysProof. No `make session` was
run, so this conversation has no session number, journal, capsule or live-feed emits. Session 919 had been run on
this checkout earlier the same day, and its state files were still uncommitted while this review ran.

### Method

- The repo was cloned at commit `adc7f12`: 722 manuscripts in 372 families, and a Lean library of about 121,700
  files on Lean v4.34.1.
- Claude read all 372 family summaries and the Lean catalogue, and mapped all 405 Comparator challenges to their
  families.
- Eleven Opus reviewer agents each owned a cluster: QFT/YM, many-body, quantum information,
  gravity/kinetic/PDE, statistical mechanics, operator algebras, computation, number theory/AG,
  analysis/combinatorics/topology, methodology, and a Lean-infrastructure census against the YM charter. They
  read manuscript LaTeX, the per-family Lean scope docs and the solution trees, against PhysProof's source, docs
  and papers. Each wrote one verdict per family to disk.
- Claude re-read every load-bearing citation in both repositories after each reviewer reported.
- Nothing was compiled and Comparator was not run.

### Results

| Tier | Families |
|---|---|
| T1, actionable now | 20 |
| T2, real connection | 13 |
| T3, context only | 61 |
| T4, no bearing | 278 |

- **Nothing discharges a PhysProof sorry or axiom.** Nothing touches 4-D Yang–Mills, Wightman or OS.
- **About a dozen statements were made stale by the release.**
  - FRONTIER-RESEARCH's Riemann "not done anywhere" list and its "no indefinite metrics" line.
  - Claim C17 on the random 3-SAT threshold: now Lean-proved for the distinct-variable model. The permanent sorry
    is for a different model and stays.
  - MoserSpindle's plane-coloring record of 5: OpenAI's Lean says no 5-coloring exists, so the answer is 6 or 7.
- **Separately, PhysProof's own drift.** For example, STRATEGY.md says no Wilson–Gibbs measure exists (M1 landed),
  and AXIOM-LEDGER lists an axiom deleted in s905.
- **Small, Mathlib-only port candidates that need no toolchain change:**
  - a 274-line Kolmogorov extension, step 1 of the `minlos_extension_axiom` retirement plan;
  - percolation tools plus the O(n) decay proof, as a template for M2;
  - a lemma proving the step that `lsi_implies_poincare` assumes;
  - π₁(Sᵏ) = 0, toward `su_n_simply_connected_axiom`;
  - the seven-color plane bound;
  - QMA definitions on Mathlib's TM2 model;
  - an entangled-strategy model to derive the singlet correlation.
- **A practice worth adopting.** Comparator challenge files for the capstones. Comparator and lean4export have
  `v4.30.0-rc1` tags, so no toolchain change is needed.

The ranked action list (17 items, each with an autonomy level), the stale-statement table, the per-pillar
findings and a filterable verdict for all 372 families are in `report/physproof-openai-math.html`, which opens in a
browser. It is also published as a private claude.ai artifact visible to Mischa only:
https://claude.ai/artifact/4TzRxHhVFksmr1nXDgHsv4.

### Files

All in `META/openai-math-review-2026-10-06/`; the README describes each.
- `units/<unit>/*.jsonl`: one verdict per family.
- `units/<unit>/*.summary.md`: each reviewer's ranked summary.
- `units/J_methodology/scope_table.jsonl`: Lean scope versus manuscript claim, for each of the 235 Lean-backed
  families.
- `families_merged.json`, `merge.py`, `build.py`: rebuild with `python3 -I merge.py && python3 -I build.py`
  (verified to reproduce byte for byte).
- `INTEGRATION-PROMPT.md`: the plan for acting on the review.
- `CONTEXT.md`: the reviewers' brief, including two corrections made mid-review.

### State left behind

- The whole folder is **untracked**. Nothing is committed and no other repo file was changed.
- The OpenAI clone was in a temporary scratchpad and is gone. Re-clone at `adc7f12` to check citations into it.
- No proposals were filed and no continuity records were written.

### Open decisions for Mischa

1. **Commit.** When and by whom the META folder is committed. The integration prompt's close-out stages it.
2. **Licence.** OpenAI's code is Apache-2.0 and PhysProof is CC0. Ports are precedented
   (`LICENSES/Apache-2.0.txt` exists for a vendored Mathlib backport), but the mixed-licence scheme is his call,
   flagged earlier in the 2026-06-10 audit.
3. **Approvals.** Which L2/L3 items to approve: the M2 road, Comparator adoption, a complex-analysis directory, the
   C17 split and paper revisions, and the plane-coloring theorem restatement.

### Next step

Run `INTEGRATION-PROMPT.md` in a numbered session. It does Phase 1 (stale text, L1), Phase 2 (small additive ports,
L1) and Phase 3 (proposals only). It keeps `INTEGRATION-LEDGER.md` as the hand-off between sessions.

### Caveats to carry forward

- **"Lean-certified" is OpenAI's claim**, checked here by reading only. OpenAI's own catalogue marks its review as
  `unchecked`. If a port matters, build it.
- **The certified statement is often weaker than the paper's headline.** Only 171 of the 235 Lean-backed families
  certify the headline in full. Mathematical physics is the worst: 7 of 17. Port the challenge statement as a
  theorem, and put the headline in as an `_unconditional` sorry or a citation.
- **Citations are dated 2026-10-06.** Session 919 and later work may have moved lines.
- **One unverified lead:** CDT phase labels that may be swapped (CausalDynamicalTriangulations.lean). Check the
  literature before editing.

---

## 4. Things that do not carry over

**Claude Code hooks** in `.claude/hooks/` won't run for you, so enforce these yourself:
- Read the mandated docs before dispatching any sub-agent. A hook blocked Claude until all 42 were read; the
  manifest is `scripts/mandatory_docs.py`.
- Never mark a sorry `done` in `.sorry-db` unless the last `scripts/lake-build.sh` run succeeded within about the
  last 10 minutes.
- Cognitive live-feed emits need a plain-language gloss: an analogy plus a confidence score from 0 to 100, with a
  "breaks down where" clause below 60. See docs/PLAIN-LANGUAGE-PROTOCOL.md.
- Git hooks in `.githooks/`, such as gitleaks, the bound-widening check and doc freshness, do run for any git
  user, provided `make install-hooks` has been run.

**Claude's private memory** (outside the repo) holds working lessons. The ones that matter for this work:
- A queued item or doc line is a dated claim. Re-measure it before acting.
- A detector or gate that matches build-output strings fails open. Pin the exact bytes the tool emits.
- `make end` drops new files that aren't staged, so `git add` them first. `make end` is a data sync; code changes
  need `make deploy`.
- After a worktree merge, grep for the theorems you expect. Conflict-free automerges have silently lost code here.
- Verify a reviewer's or peer's claim somewhere other than where it points; a peer's confirmation is not
  verification.
- Commit with explicit pathspecs (`git commit -- <paths>`); the index can hold stale blobs.

**Agent identity.** SESSION-CONTINUITY.md names Claude Fable and Codex as its agents. Its rules apply to any agent,
and `author` is free text, so attribute your work as "ChatGPT Astra". Never sign as another agent, and never
backdate a record.
