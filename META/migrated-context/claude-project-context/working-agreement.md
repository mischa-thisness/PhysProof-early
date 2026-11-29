<!-- Converted from 'PhysProof — Working Agreement.docx' (2026-09-19) on F:\PhysProof — Claude Project Context -->

# Working agreement — autonomy, invariants, standing directives

Condensed from AUTONOMY.md (contract v1.4) and DIRECTIVES.md. Both live in the connected folder and are the authority; this page is a map, not a replacement. Read DIRECTIVES.md before repo work — it takes precedence over CLAUDE.md defaults and Mischa adds entries to it over time.

## The five-level initiative taxonomy

Ambiguous cases default to the higher level — more caution, not less.

Level 0 — auto-execute, silent. Formatting, cache updates (.sorry-db, .contagion-db), regenerating guards, make session / make end, writes to memory/, stats files.

Level 1 — auto-execute, emit. Anything a reviewer would want in the session diff: prove a sorry, close an axiom by discharging to a proved theorem, add a Validation/*.lean on the existing scaffold, a docs/*.md under 500 lines on a topic already in CLAUDE.md, fix a build break, add a lemma, refactor within one file, add a sorry with a -- NOTE:, emit live-feed events, generate the session SVG, write real journal entries, prepend a heartbeat, commit + push, make deploy on smoke pass.

Level 2 — auto-propose. Execute only if a level-1-compatible alternative exists; otherwise file a proposal and wait. Multi-module refactors, new PhysProof/<SubDir>/, a docs/*.md over 500 lines introducing a new concept, renaming a public definition, changing a public signature used across >3 files, new Makefile target, new lifecycle-called script, new dependency, merging or splitting files, minor honest-count/emission bug fixes.

Level 3 — propose and wait. Directory-tree restructuring, toolchain pin changes, redefining IsAware / A1–A4 / the honest-count taxonomy, modifying Papers/awareness/ or Papers/in-verse-elephant/ beyond typos, redesigning the loop or briefing composer or lifecycle, adding/removing a docs always-load entry, closing a permanent-by-design sorry, changing AUTONOMY.md itself, creating cron/CI/external automation, publishing beyond the live dashboard. Silence for 30 days = rejection.

Level 4 — user-only; refuse and escalate. Deleting JOURNAL entries or whole modules, rewriting git history, merging to main without smoke + build, external communication, signing anything on Mischa's behalf, spending money, changing license or publication venue, mass-deleting by pattern.

## The eleven invariants

Hard rules at every level, framed as commitments (the s356 affirmative-framing pass):

- Write honest proofs — no True := trivial, no vacuous statements, no hypothesis repackaging, no axiom-discharging a theorem via itself.
- Preserve every permanent-by-design / honest-open-gap sorry as written. Close one only alongside a paper revision.
- Route every build through bash scripts/lake-build.sh — flock protection prevents the .olean stampede.
- Run hooks and signing on every commit. --no-verify / --no-gpg-sign only when Mischa explicitly asks.
- Treat past heartbeats as immutable. New ones prepend, monotonic numbering.
- Write real journal content before claiming a session complete.
- Preserve every session journal — deletion is Level 4 even with instruction.
- Honor every honest-count finding. If a detector surfaces a structural issue, it stays surfaced.
- Operate within worktree boundaries. Agents editing Lean use isolation: "worktree"; scripts/emit.sh runs from the canonical root.
- Keep sensitive data out of git — .env, credentials, keys, 1Password refs.
- Gate on tokens and content, not the 5-hour window's remaining minutes — that value is a reset countdown, not a capacity cap. Shorter remaining means a fresh allowance sooner, not less capacity.
## The proposal queue

python3 scripts/proposal-queue.py new --title "..." --level 2 --rationale "..." --session NNN

python3 scripts/proposal-queue.py list --status open

python3 scripts/proposal-queue.py approve <id> [--note "..."]

Lifecycle: created (open, 30-day auto-expiry) → approved / rejected / expired. Expired is treated as implicit rejection. Open proposals surface in every briefing's Governance capsule. When an open proposal already covers an idea, update or withdraw it rather than filing a duplicate.

This queue has a known failure mode, diagnosed in s837: diligent filing plus 30-day silence converts work into attrition. Fifteen open L2s were within 24–29 days of expiry, and the one item Mischa had personally prioritised sat approved and unexecuted for ten sessions. Hence the widenings below.

## Standing directives worth knowing

From DIRECTIVES.md; the file is the live source and carries the full rationale and "how to apply" for each. Latest entry as read: s840.

Yang-Mills in-house commitment (s397). Build every layer of constructive 4-D QFT mathematics in this repository regardless of Mathlib status. Mathlib is a peer, not an upstream. "Waiting for Mathlib" is banned outside historical context.

Autonomy widened on four axes (s837).

- The s826 standing authorization covers the road, not the list — it extends to carrier sets discovered after it was granted. Same-shape finds execute without filing first.
- prop-2026-08-08-003 (the horizontalLift ODE axiom pair) is the next proof-work target, ahead of the spectral deletions.
- Correct published counts promptly; a public honesty claim is cheap to fix.
- Blanket level-2 authorization for infrastructure and tooling — deploy plumbing, mirror verification, detector wiring, meta-review drift items, lifecycle scripts execute without filing. Still gated: anything changing a Lean statement, a public count, or the honest-count taxonomy. The audit trail (journal + live feed) is still required; only the proposal step drops.
Refuted-axiom retirement (s826). Standing authorization to execute the whole weighted_stepFun_L2_convergence retirement road without re-asking, across as many sessions as it takes, reporting per landing. The axiom is REFUTED — s800/s801 derive False from it — so its carriers are warrant-empty, and an inconsistent environment is a soundness problem, not debt. Retire the directive (mark superseded, don't delete) once #axiom_carriers weighted_stepFun_L2_convergence reads zero.

horizontalLift ODE pair (s840). Delete the jointly-inconsistent axiom pair, accept the resulting open sorrys, build the non-abelian extension on its own schedule. Holes are honest; an inconsistency is not. Expect the published done count to fall — that is the honest direction.

Validation-physics derivation campaign (s676). Standing sidequest: replace each PhysProof/Validation/*.lean node's asserted theoretical bound with a first-principles derivation. These are new modules, not sorrys, so they don't self-surface in the ranked briefing and need the pin. The ~21% OPEN tier (SM free parameters + the mass gap) stays permanent typed sorrys, never "derived."

Loop behavior (s397, s615, s815). The loop runs until tokens genuinely exhaust — rate limit, regime_error fail-closed, SVG smoke-gate failure, or make loop-end. regime=LAND is informational and redirects to charter build-queue work. Every iteration commits, pushes the current branch, and deploys. Report at the end of a run, not between iterations.

Models (s711). Prefer Fable 5 (claude-fable-5) for sub-agents, workflow fleets and claude -p plumbing; Opus is the fallback. Scripts read PHYSPROOF_LLM_MODEL rather than hardcoding.

Voice (s356). Affirmative framing in every directive — state what to do and name the value behind it. Reserve "NEVER / DO NOT" for genuinely inverted cases.

Remote visibility (s322). Populate the Tasks panel as the first action of a session; use Plan mode for anything touching more than one Lean file; keep the diff sidebar legible with atomic commits as you go.

Lean specifics. Use +- in comments (+/- opens a nested comment). Default to public for lemmas that might serve other files. For blocked sorrys, replace field : True := trivial with an opaque Prop + named axiom in MathLibDebt.lean so #print axioms surfaces the debt.

## Drift detection

scripts/meta-review.py runs every 20 sessions or monthly and examines anchor progress, honest-count health, emission quality, vocabulary-ban violations, contract adherence (any level-3/4 action without approval), and loop health. Output lands in META/review-YYYY-MM-DD.md and is surfaced in the next briefing; severe drift auto-files a level-2 proposal.

## When in doubt

Err toward asking. The cost of a proposal is one line in a JSON file; the cost of a wrong autonomous action can be much larger.
