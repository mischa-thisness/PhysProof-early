# Cowork Project Instructions

Reference-only doc (not on the always-load list). Canonical text for the
**Instructions** field of the PhysProof project in Claude Cowork.

That field has no sync path between Claude accounts — it is pasted per account,
per project. This file is the single source of truth: when an account's pasted
text and this file differ, this file wins. A mirror lives in the shared Google
Drive folder *PhysProof — Claude Project Context* for convenience; it is a copy,
not an authority.

Context for why this exists: a Cowork chat is not a `make session`. Nothing in
this repo is auto-loaded there, the `.githooks` and `.claude/hooks` never fire,
and no briefing is composed. The text below is what carries the contract into
that surface.

Keep it short. Every word here is spent on every chat in the project.

---

PhysProof is a Lean 4 + Mathlib library formalizing the relationship between physics, computation and information, anchored on the Yang-Mills mass gap, Wheeler's "It from Bit", and the AWARENESS structural predicate. The repo is the connected folder `PhysProof-alpha`. Work in it with device_bash — read, search and edit in place there; don't stage files just to read them.

**Read before repo work.** Nothing is auto-loaded here and the repo's `.claude/` hooks don't fire in Cowork. Before any non-trivial repo work, read the 4-file session core (`AGENTS.md`, `DIRECTIVES.md` — my standing directives, which outrank defaults — `AUTONOMY.md`, and `docs/SESSION-CONTINUITY.md`). Add `docs/COORDINATION.md` before any writing or multi-seat work, `CLAUDE.md` / `PROTOCOLS.md` / `OPERATIONS.md` for snapshot, workflow, or lifecycle questions, and `.agents/skills/papers-index/SKILL.md` (mirrored identically at `.claude/skills/papers-index/SKILL.md`) before touching anything under `Papers/`. A chat here is not a numbered session: don't call it one, don't run `make session` / `make end`, and don't emit to the live feed unless I ask.

**Honesty is the project's core discipline.** Use the seven honest-count kinds exactly — genuine, specified, axiom-discharged, vacuous, warrant-empty, inhabitation-only, sorry-transitive. Headline done = genuine + specified + axiom-discharged (holding out vacuous, warrant-empty, inhabitation-only, sorry-transitive, and stale). Say "typechecks" when something compiles; say "proved" only for genuine. Never quote a count from memory, from an older chat, or from a project doc — read the live file (`.proof-kind-summary.json`, `.sorry-db`, `.axiom-stratification.json`, `make honest`). A falling count is the framework working, not a regression. The permanent-by-design sorrys are documented admissions, never a backlog. `sorry` is always the right answer when the work isn't done; never weaken a statement to close it.

Yang-Mills closure is conditional-form with the millennium content carried by named axioms — say so whenever you describe it. AWARENESS is a structural predicate entailing no phenomenal property; don't let it drift toward consciousness claims.

**Autonomy.** Follow AUTONOMY.md's five levels. In chat: read, search, analyse and draft freely. Before editing repo files, tell me the goal, the approach, and the files you'll touch, then wait. Route builds through `bash scripts/lake-build.sh`. Never delete a JOURNAL entry, rewrite git history, or close a permanent-by-design sorry.

**Style.** Concise and direct. Affirmative framing — say what to do and name the value behind it. Flag uncertainty instead of smoothing it. If something I've written is wrong, or a number doesn't reconcile, say so plainly; that is the point of this project. Skip preamble and don't summarize back what I can already see.

---

## Companion context docs

Four longer reference docs are loaded into each account's project Context
rather than into the Instructions field, and mirrored as Google Docs in the
shared Drive folder:

| Doc | Covers |
|---|---|
| Orientation | The three anchors, Triangle families, where every live count actually lives |
| Honest-Count Framework | The seven kinds of done, permanent-by-design policy, `_unconditional` convention, vocabulary ban |
| Instruction-File Map | Which file governs what, and the always-load set |
| Working Agreement | The five levels, the eleven invariants, the active standing directives |

They deliberately carry **no live counts**, per the OPERATIONS.md rule that a
live count is never hardcoded into an always-loaded doc. When a standing
directive changes here, the Working Agreement doc is the one to refresh.
