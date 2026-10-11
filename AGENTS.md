# PhysProof agent instructions

PhysProof formalizes physics, computation and information in Lean 4. Its anchors
are Yang–Mills, It from Bit and AWARENESS. See [project context](docs/PROJECT-CONTEXT.md)
for their scope; [architecture](docs/ARCHITECTURE.md) governs cross-module imports.

## Session core and task routing

Every agent reads this file, [DIRECTIVES.md](DIRECTIVES.md),
[AUTONOMY.md](AUTONOMY.md), and [session continuity](docs/SESSION-CONTINUITY.md)
at session start. DIRECTIVES takes precedence over defaults here.

The user approved a small core plus task routing in s920 (2026-10-06).
This supersedes the former requirement to read every `docs/*.md` file.
Read additional manuals before specialist work, and again when the scope grows:

```sh
python3 scripts/mandatory_docs.py --topic proof --path PhysProof/YourModule.lean
```

Use `PHYSPROOF_DOC_TOPICS=proof,lifecycle` for the same topic selection in startup,
briefings and transcript checks. Available topics and path rules live only in
`scripts/mandatory_docs.py`; see [the reading contract](docs/DOCUMENTATION-CONTRACT.md).
Proof agents automatically receive proof and parallel manuals. All-docs audits
still cover the complete inventory. Summaries and self-authored flags are not
reading evidence; unavailable transcripts remain unverified.

## Collaboration and validation

Before non-trivial changes, state the goal, approach and files involved. Existing
user approval of that scope satisfies confirmation; otherwise wait for confirmation.
Use isolated worktrees for Lean edits. Preserve other agents' work. Only the
coordinator reserves a session number; cooperating agents use the assigned number
explicitly and do not run global startup/closeout independently.

Before completion, show relevant validation output. All Lean builds go through
`bash scripts/lake-build.sh` (targeted while iterating, full build at integration).
Run syntax checks for changed HTML/JS and dashboard smoke for dashboard changes.
Run normal Git hooks and signing. Do not merge to main without build and smoke.
An mtime stamp is local evidence only; external verification uses the exact-commit
procedure in [REPRODUCIBILITY.md](docs/REPRODUCIBILITY.md).

## Concurrent seats

Several agents work this repository at once: the autonomous loop, Claude
Remote Control threads, the Codex app, sometimes another machine. Each is a
seat. Mischa approved these rules on 2026-10-11; the evidence and the changes
still to come are in
[the coordination proposal](META/claude-project/claude-codex-coordination-2026-10-11.md).

1. **Work in your own worktree on your own branch**, created from a freshly
   fetched `origin/main`, never from local `main` or `HEAD`. The main checkout
   `~/projects/PhysProof` belongs to the integrator (the loop when it runs):
   other seats read there and nothing more. `emit.sh` is the exception; it
   writes every seat's events there on purpose. Codex threads start in the
   main checkout, so create a worktree (`create_worktree` from `origin/main`)
   before the first write and pass it as the working directory to every
   command and subagent. No worktrees under `/tmp`.
2. **Look before you choose work.** Run `python3 scripts/seats.py --fetch --live`.
   Search for the target on main (`git grep -n <name> origin/main`), on other
   branches, in `.proposals.json` and in its `.sorry-db` notes.
3. **Commit each verified piece by explicit path and push your branch** to
   `origin`. Never force-push, and never rebase a branch you have pushed.
4. **Only the integrator pushes `main` and publishes.** Push your branch and
   hand it over. The integrator merges between cycles, builds, runs the
   honesty detectors and the dashboard smoke, pushes `main` to both remotes,
   then deploys from the main checkout at that commit. Do not deploy from a
   worktree or a seat branch, and do not upload the Worker or KV values
   directly to Cloudflare.
5. **The integrator reserves session numbers.** Other seats do not run
   `make session`, `make end` or `session-loop.sh`. They set
   `PHYSPROOF_AGENT` (`Codex`, `Claude Fable`, `Claude Opus`),
   `PHYSPROOF_SESSION_ID` to the open session and their own
   `PHYSPROOF_INVESTIGATION_ID`.
6. **Hand off before you stop.** Commit, push your branch and add a continuity
   followup that names what is unfinished. To take over another seat's work,
   branch from its tip as `handoff/<seat>/<task>`; never commit inside another
   seat's worktree or on its branch.
7. **Never hand-merge generated files.** Pure reports take main's copy and are
   regenerated. History stores (`.sorry-db` attempt history and permanent
   admissions, `.retrospective.json`) are unioned by record. Decisions
   (`.proposals.json`) are merged entry by entry.

## Core Principles

1. **Everything must typecheck.** `bash scripts/lake-build.sh <Target>` for fast iteration, full `bash scripts/lake-build.sh` when done. If you can't make it typecheck, leave a `sorry` with a `-- TODO:` comment.

2. **Mathlib-eager, in-house-committed.** Search Mathlib first — use `exact?`, `apply?`, search `.lake/packages/mathlib/`, reuse everything that fits. When Mathlib lacks what the proof needs, **build the mathematics ourselves in-house** rather than parking the proof on a Mathlib PR queue. The Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`, session 397) commits the project to building every layer of constructive 4-D QFT mathematics in this repository. Mathlib is a peer; not an upstream we wait on.

3. **Two directions drive architecture.** Top-down from Yang-Mills, bottom-up from computation. Information theory is the bridge. Consult `docs/ARCHITECTURE.md` before adding cross-module imports.

4. **Typed `sorry` is a feature.** Correct type signature = scientifically valuable. Add a brief `-- NOTE:` comment with context; `.sorry-db` handles structured tracking automatically.

5. **Honesty is non-negotiable.** This is the most important rule, and the
   heart of the project's culture. Honest proofs are the form of work this
   project exists to produce. When the work in front of you doesn't yet
   close, name that openly with `sorry` — it is always the right answer.
   Specifically:
   - **Preserve the strength of every type signature.** Weakening a
     conclusion to `True` or `∃ x, True` forfeits the proof's content.
   - **Reserve `sorry` for what genuinely isn't yet proved.** A `trivial`
     on a vacuous statement falsely closes work that remains open.
   - **Earn sorry-free status by proving the original claim**, never by
     softening what you set out to prove.
   - **Prove the conclusion from genuine premises.** A theorem that takes
     `(hgap : hasMassGap Δ)` and concludes `∃ Δ, hasMassGap Δ` is a
     specification, not a proof — run `make conditional-form` to detect
     this pattern, and add a `*_unconditional` sorry companion (see below).
   - **Keep the body of a theorem distinct from the axiom it discharges.**
     When the body is `some_axiom args` and the axiom IS the conclusion,
     the proof is circular — run `make axiom-discharge` to detect.
   - **Use `exfalso` only on a genuine contradiction.** Closing a theorem
     with `exfalso` from an unsatisfiable hypothesis (False → anything)
     yields no information — run `make exfalso` to detect.
   - **The sorry scanner counts tokens; you carry the honesty discipline
     beyond what scanners detect.** A `def foo : True := trivial` is fraud,
     and so is `theorem foo (hgap : G) : ∃ x, G := ⟨x, hgap⟩`.
   - When in doubt: `sorry` is always the right answer.

6. **Test inline with `#check` and `example`.** After definitions, write `#check` statements. After theorems, instantiate on concrete cases. These go in the same file, not separate test files.

## Statement Verification Protocol

**Before spending significant time on a sorry, verify the statement is correct.** This is the #1 time sink — sessions 148-153 found a 12% false/circular statement rate.

1. **Vacuity check:** Can the hypotheses be instantiated at all? (Session 150: `bit_implies_it` was vacuously true — universal quantifier over empty list.)
2. **Circularity check:** Does the strategy's premises require the conclusion? (Session 151: `cpt_implies_equal_masses` assumed mass equality to derive mass equality.)
3. **Conditional-form check** (session 247): Does the theorem take the conclusion as a hypothesis and repackage it? If the body is `⟨a, b, c, ...⟩` projecting binder names into an existential, that's specification, not proof. `make conditional-form` detects this.
4. **Type constraint check:** Are there hidden constraints? (e.g., ℕ vs ℚ for approximation, bounded vs unbounded operators)
5. **Counterexample search:** Try `norm_num`, `decide`, or small examples to find counterexamples before investing in a proof.

If a sorry has survived 2+ sessions unproved, **verify the statement before attempting again**. Check `.sorry-db` attempt history with `python3 scripts/attempt-log.py <name> --show`.

## Durable records

Follow [session continuity](docs/SESSION-CONTINUITY.md) for attributed live updates,
reflective heartbeats, authored outcome capsules and evidence-linked decisions.
Historical journals, heartbeats and continuity records are immutable; append
followups. Run `python3 scripts/session-record.py check --session N` at closeout.
Quantity scores are historical observations, never quality floors.

Invoke the `papers-index` skill before working under `Papers/`. The permanent
In-Verse Elephant admissions stay permanent unless the corresponding paper is
explicitly revised. Classify state with [.state/README.md](.state/README.md):
admissions, provenance, decisions and history must not be mistaken for caches.

Current generated project snapshots are in CLAUDE.md and the dashboard; use an
exact-commit receipt to establish which checkout was actually verified. This
entry point deliberately carries no copied counts or local build stamp.
