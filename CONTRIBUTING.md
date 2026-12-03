# Contributing to PhysProof

This is the condensed entry-point. [`AGENTS.md`](AGENTS.md) is the shared instruction entry point. This file is "what a new contributor needs to stop making expensive mistakes in their first week."

---

## The one rule

**Never fake a proof.** Specifically:
- Never weaken a type signature to `True`, `∃ x, True`, or anything trivially inhabited.
- Never replace `sorry` with `trivial` on a vacuous statement.
- Never close a theorem with `exfalso` from an unsatisfiable hypothesis.
- Never discharge a theorem via `theorem foo := some_axiom` if that axiom IS the conclusion.
- Never repackage hypotheses as the conclusion via tuple projection (if `theorem foo (h : P) : ∃ x, P := ⟨x, h⟩`, that's a specification, not a proof).

If you can't prove it, leave `sorry` with a `-- NOTE:` comment explaining what's blocking. Typed `sorry` is a feature of this project.

`make honesty` runs five detectors that will catch most of the above automatically. Run it before you commit anything that looks like a capstone theorem.

---

## Quickstart

```bash
git clone https://git.sr.ht/~thisness-us/PhysProof-alpha PhysProof
cd PhysProof
# Lean toolchain pinned in lean-toolchain; elan reads it.
bash scripts/lake-build.sh              # NEVER use raw `lake build` — see below
make session                            # full briefing + session start
```

The dashboard at [physproof.thisness.us](https://physproof.thisness.us/) shows the live state.

### Why `bash scripts/lake-build.sh` and never `lake build`

The wrapper holds a file lock at `.lake-build.lock`. Raw `lake build` from two agents (or two terminals) causes intra-worktree stampede — multiple concurrent compilations of the same `.olean`. Session 253 discovered load average 119 this way. Every agent prompt in `scripts/meta-orchestrator.py` says the same. No exceptions.

### Line endings (Windows)

The root `.gitattributes` stores and checks out LF everywhere, so bash scripts, hooks, `lean-toolchain` and SHA-bound evidence are byte-identical to a Linux checkout even with Git for Windows' default `core.autocrlf=true`. Run the bash tooling from WSL or Git Bash. A clone made before `.gitattributes` existed may still hold CRLF copies: delete the affected files and `git checkout -- <path>` to rewrite them. `bash scripts/check-line-endings.sh` lists any LF-only file (`*.sh`, `*.lean`, `*.py`, `*.json`, `Makefile`, `lean-toolchain`, `.githooks/*`) that carries CR. Evidence under `META/` is marked `-text` and keeps its committed bytes.

### Opening the repo in an agent IDE runs its hooks

If you trust this folder in Claude Code or Codex, the tracked `.claude/settings.json` and `.codex/hooks.json` run repository scripts from `.claude/hooks/` on session start and before Bash and subagent calls. They are kept to read-only guards (worktree inventory, the credential-file guard that keeps agents out of `.env`, the sorry-db check, the briefing gate, and in Claude Code the live-feed gloss check) that start no process. Telemetry and daemon hooks are opt-in through `.claude/settings.local.example.json`; see the hooks table in `docs/SESSION-PROTOCOL.md`. Review changes to `.claude/`, `.codex/`, `.githooks/` and `scripts/` in a pull request before you open that branch in an agent IDE: hook code runs with your permissions. `.github/CODEOWNERS` requires owner review for those paths.

---

## Before investing time on a `sorry`

Roughly 12% of `sorry`s that survive multiple sessions turn out to be false or circular. Always run the **Statement Verification Protocol** first:

1. **Vacuity:** Can the hypotheses be instantiated at all?
2. **Circularity:** Does the strategy's premise require the conclusion?
3. **Conditional-form:** Does the theorem take the conclusion as a hypothesis and repackage it? `make conditional-form` detects this.
4. **Type constraints:** Are there hidden ℕ-vs-ℚ or bounded-vs-unbounded issues?
5. **Counterexample search:** Try `norm_num`, `decide`, or a small `example`.

If a `sorry` has survived 2+ sessions, run `python3 scripts/attempt-log.py <name> --show` before attempting again.

---

## Effort protocol (don't bail early)

Per-target minimum before you're allowed to say "blocked":

- ≥ 5 attempts logged in `.sorry-db` (`scripts/attempt-log.py --session N --strategy "..." --result fail`)
- ≥ 3 structurally distinct strategy families (not 5 tactic tweaks)
- ≥ 3 `example` / `#check` probes in-file
- ≥ 1 Mathlib search with `exact?`/`apply?` output recorded
- ≥ 1 counterexample attempt
- Token investment follows the difficulty-scaled table in `docs/EFFORT-PROTOCOL.md` (TRIVIAL 10–30k through HARD 300k–1M); there is no blanket 200k floor.

`make effort TARGET=<name>` prints the verdict. **RED verdict = keep trying.** Record actual effort; do not fabricate counts to clear a gate.

When you finally do classify a target as blocked, **name the specific missing lemma** — "Mathlib-blocked" or "needs infrastructure" without a concrete referent is banned vocabulary. See [`docs/EFFORT-PROTOCOL.md`](docs/EFFORT-PROTOCOL.md) for the full rules.

---

## Coding standards (bare minimum)

### Naming (Mathlib conventions)
- Types: `CamelCase`. Definitions/lemmas: `camelCase`. Hypotheses: `h`-prefix (`hsa`, `hgap`).
- Universe-polymorphic where possible (`{H : Type*}`).

### Documentation
- Every public definition gets a docstring with physics context and a citation.
- Never write multi-paragraph docstrings on simple helpers. One short line max.
- Never write comments that restate what the code obviously does. Only the non-obvious *why*.

### Sorry discipline
- Add a `-- NOTE:` comment with the `sorry` explaining what's blocking.
- `.sorry-db` auto-tracks metadata; manual enrichment via `scripts/attempt-log.py`.
- Every headline-class theorem must have an honest `_unconditional` companion (see Witness Depth in [`docs/WITNESS-DEPTH.md`](docs/WITNESS-DEPTH.md)).

### Contagion
- A `sorry` in a `def` body silently poisons every downstream user. Check `.contagion-db` before working on a `sorry`.
- Use `opaque` or `axiom` instead of `def ... := sorry` when the value matters downstream.

---

## Tests

- Lean: any change to `PhysProof/**/*.lean` runs through `bash scripts/lake-build.sh`.
- Dashboard: `node tests/dashboard-smoke.js` before and after any `dashboard/src/` edit.
- Full integrity suite: `make integrity` (<!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone checks in parallel; distinct from the 22 *reported dimensions* in `scripts/integrity-summary.py`).

---

## Commits

- Signed-off commits follow the existing style. See `git log --oneline -20` for examples.
- Don't commit `.env` or any credential. The gitleaks pre-commit hook (`make install-hooks`; `make session` sets it) scans staged changes with `.gitleaks.toml`, and the `Secret scan` GitHub Actions workflow scans every pushed and pull-request commit with the rules as they stand on `main` (a branch cannot loosen the rules it is scanned with). A false positive goes in `.gitleaksignore` as a gitleaks fingerprint (`<commit>:<file>:<rule>:<line>`), never as a file-wide exclusion; the CI scan honours it once it is on `main`.
- Keep disposable local state untracked; preserve durable DBs and explicitly classified report snapshots. See `.state/README.md`.
- Refresh `.sorry-db` through the scan/lifecycle tooling when sorry declarations change; the pre-commit guard checks consistency. The post-commit hook syncs changed heartbeat/nature files.

---

## Parallel agent sessions

If you're spawning agents to work on multiple files:

- **Agents editing Lean files MUST use `isolation: "worktree"`.** Shared-worktree edits trigger N-concurrent compilations of the same `.olean` (session 187 lesson).
- 4-6 agents is the sweet spot; 8+ hits API rate limits.
- Never mix infrastructure/dashboard agents with proof agents in the same wave.
- See [`docs/PARALLEL-SESSIONS.md`](docs/PARALLEL-SESSIONS.md) for the template.

---

## License

By contributing you dedicate your contribution to the public domain under [CC0 1.0 Universal](LICENSE), the repo's license — subject to the third-party exceptions enumerated in [NOTICE.md](NOTICE.md). Don't submit material you don't have the rights to dedicate.

---

## Where to look next

- [`docs/QUICKSTART.md`](docs/QUICKSTART.md) — 10-minute orientation to the whole project.
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — directory tree, build order, conceptual layers.
- [`docs/STRATEGY.md`](docs/STRATEGY.md) — "the living proof" vision, 5-pillar attack order.
- [`docs/SESSION-PROTOCOL.md`](docs/SESSION-PROTOCOL.md) — `make session` / `make end` / autonomous loop.
- [`docs/GOTCHAS.md`](docs/GOTCHAS.md) — Lean4/Mathlib pitfalls specific to this project.
- [`AGENTS.md`](AGENTS.md) — shared core and task-specific reading routes.

---

## If you get stuck

1. Run `make progress` — shows current phase and next action.
2. `python3 scripts/query-history.py --target <name>` — attempt history across all sessions.
3. `make knowledge-query ARGS="--target <name>"` — unified query across 6 data stores.
4. Ask on the project Discord (see `make join-discord`).

If none of that unblocks you, the next session's briefing will surface the issue. Session-by-session continuity is the project's core mechanism.
