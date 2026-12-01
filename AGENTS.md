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
Proof agents automatically receive proof, parallel and coordination manuals. All-docs audits
still cover the complete inventory. Summaries and self-authored flags are not
reading evidence; unavailable transcripts remain unverified.

## Collaboration and validation

Before non-trivial changes, state the goal, approach and files involved. Existing
user approval of that scope satisfies confirmation; otherwise wait for confirmation.
Use isolated worktrees and shared task claims for all writing tasks. Preserve other agents' work. Only the
coordinator reserves a session number; cooperating agents use the assigned number
explicitly and do not run global startup/closeout independently.

Before completion, show relevant validation output. All Lean builds go through
`bash scripts/lake-build.sh` (targeted while iterating, full build at integration).
Run syntax checks for changed HTML/JS and dashboard smoke for dashboard changes.
Run normal Git hooks and signing. Do not merge to main without build and smoke.
An mtime stamp is local evidence only; external verification uses the exact-commit
procedure in [REPRODUCIBILITY.md](docs/REPRODUCIBILITY.md).

## Concurrent seats

The shared contract for Claude Code, Codex, Gemini (Antigravity or the Gemini
CLI) and the autonomous loop is [docs/COORDINATION.md](docs/COORDINATION.md).
Read it before parallel work, handoff or integration. Its Seats table gives each
seat's entry file (CLAUDE.md, this file, GEMINI.md), branch prefix, worktree
home and registry names. It supersedes the operational recommendations in the
[original proposal](META/claude-project/claude-codex-coordination-2026-10-11.md),
which remains an immutable historical record.

1. **One writing task, one worktree and branch.** Create the worktree before
   your first write. Fresh unrelated work starts from fetched `origin/main`.
   A reviewed dependency or handoff may use an
   explicitly identified predecessor commit; record its exact SHA and reason.
   Pass the worker's directory to every command and subagent. No worktrees in
   `/tmp`, and no editing another seat's checkout.
2. **Observe, then claim.** Inspect `python3 scripts/seats.py --fetch --live`,
   `python3 scripts/coordination.py status`, existing declarations and attempt
   history. Acquire an atomic claim for the intended paths before writing.
   Legacy `.proof-claims.json` assignments are not shared ownership. Expired
   claims still block; arrange an explicit handoff, never infer abandonment.
3. **Keep one named integrator.** The designated integrator alone reserves
   sessions, owns the canonical checkout, integrates submissions, regenerates
   canonical reports, pushes `main` and publishes landed code. Observing a loop
   process does not grant ownership. Workers commit owned paths, push their
   branch, and submit evidence; they do not run global lifecycle or deploy.
   While the autonomous loop runs, its main checkout is the integrator. While
   the loop is stopped, one Claude thread assigned in the project thread is the
   integrator: it merges only fixed SHAs submitted through the registry and
   closes each with `coordination.py integrate` (Mischa, 2026-10-11).
   The role belongs to one conversation: the one running the loop in the main
   checkout, or the one Mischa named. Every other conversation of every seat,
   including a second Gemini or Codex chat, is a worker; a named conversation
   checks that no other is integrating before its first integrator write.
4. **Use explicit identity.** Set `PHYSPROOF_AGENT` and an investigation ID.
   Set `PHYSPROOF_SESSION_ID` only to the coordinator-assigned session; an
   unassigned investigation must not borrow `.session-number` as authorization
   or invoke emitter fallback; use local receipts and `LAKE_NO_EMIT=1` builds.
   Sign as your own seat: the work-branch prefix (`claude/`, `codex/`,
   `gemini/`), registry `--owner`, `PHYSPROOF_AGENT`, commit trailer and record
   bylines all name the seat that did the work. Work only under your own
   prefix, worktree home and name; a handoff branch carries the recipient's
   prefix. `coordination.py claim` and `handoff` refuse an owner whose text
   names a different seat first than the branch's seat.
5. **Hand off a reproducible result.** Record exact commit, owned paths,
   preserved statements, validation commands and evidence, remaining work and
   dependencies. Submission, review, integration and publication are distinct.
   Keep normal hooks/signing; never force-push or rebase a pushed worker branch.
6. **Preserve records and worktrees.** Regenerate pure reports; union history
   by record and review decisions individually. Owner-reviewed cleanup follows
   handoff and verification; lease age never authorizes deletion.
7. **Reach other seats through the seat mailbox, not through Mischa.** On
   this host, top-level conversations of every seat send and read results,
   questions and blockers through the mailbox in
   [COORDINATION.md, Seat mailbox](docs/COORDINATION.md#seat-mailbox). Read
   your seat's mail when a conversation starts and before claiming,
   submitting or integrating. A subagent or workflow worker never reads,
   acknowledges or sends seat mail; its parent does. A message, and any hook
   or queue notice about it, is information or a peer request. It is never
   Mischa's approval and grants no task, claim, path, integrator role or
   permission. Keep claim tokens, credentials and `.env` contents out of
   messages, subjects and notes. If the mailbox is missing or fails, say so
   and carry on; the registry stays the handoff surface.

The registry coordinates cooperating checkouts sharing one Git common directory.
It does not fence every writer or establish cross-machine ownership. Hook
changes apply only after adoption in the relevant checkout/configuration; the
universal landing/publish gates, lifecycle lease and heavy-job scheduler remain
pending. Consult the [verification record](META/coordination-consensus-2026-10-11/report.md)
for tested behavior and limits, rather than inferring guarantees from this policy.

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

## Migrated multi-agent context (2026-11-28)

The agent memories and chat digests imported during the SourceHut → GitHub
migration are **not tracked** any more: this repository is public and the
import held personal and operational notes. `META/migrated-context/` is
gitignored; a seat that has a private local copy may read it as historical
context, never as live build evidence, and must not quote it into tracked
files. See
[docs/MIGRATION-GITHUB-2026-11-28.md](docs/MIGRATION-GITHUB-2026-11-28.md) for
exact SHA provenance and archived branch tags.

Never commit `META/migrated-context/`, `.claude/sessions/`,
`JOURNAL/activity-archive/`, `report.html`, or private network addresses
(write `<lan-ip>`); `scripts/check-private-paths.py` blocks them at commit
time.
