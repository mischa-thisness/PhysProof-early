---
name: Effort Protocol — keep trying on proofs
description: Per-target investment minimums + attempt ladder + vocabulary ban + post-mortem before any `sorry` fallback. Formalized in docs/EFFORT-PROTOCOL.md and enforced via `make effort`.
type: feedback
originSessionId: ecabdaf1-2654-49fd-9183-ff69bce524ca
---
Mischa installed the Effort Protocol in session 248 after explicitly asking me to keep trying longer on proofs. The full protocol lives in `docs/EFFORT-PROTOCOL.md` and is summarized in CLAUDE.md under "Effort Protocol." Standing rules:

**Per-target minimums before declaring blocked or falling back to `sorry`:**
- ≥ 5 attempts logged in `.sorry-db` via `scripts/attempt-log.py`
- ≥ 3 structurally distinct strategy families (not 5 tactic tweaks)
- ≥ 3 `example` / `#check` probes
- ≥ 1 Mathlib search (with `grep`/`exact?` output recorded)
- ≥ 1 counterexample attempt (`decide`/`norm_num` on a concrete instance)
- ≥ 200k tokens spent *on this target*
- Written POSTMORTEM before any `sorry` fallback

**Attempt ladder** (strategy-prefix when logging via attempt-log.py):
`mathlib-lookup:` → `direct:` → `decomposition:` → `alt:` → `parallel:` (make prove) → `verification:`

**Vocabulary ban** — these are forbidden without a concrete named referent:
"Mathlib-blocked" / "needs infrastructure" / "circular" / "false statement" / "too hard" / "stuck"

**Enforcement**: `make effort TARGET=<name>` returns GREEN/YELLOW/RED. RED verdict = KEEP TRYING regardless of how blocked it feels. Session briefing (`.session-briefing.md`) includes an "Effort audit — under-invested targets" section listing all RED/YELLOW open sorrys every session.

**Why:** Mischa observed (session 247 conversation) that I under-invest by default — concision bias + first-strategy anchoring + "deliver progress" pressure cause abandonment at 2–5 attempts / ~100k tokens when the target is still tractable. The 5h budget exists to be spent. Common failure mode is touching 6 sorrys and abandoning each at attempt 2, not "burned 500k tokens on one sorry."

**How to apply:** On any proof target — before writing "this is blocked," "this needs infrastructure," or dropping a `sorry`, run `make effort TARGET=<name>`. If RED: climb the next ladder step, log the attempt, try again. Pivot *fast* between strategies (don't tactic-tune past 2 fails); persist *long* on the target (don't abandon before floor threshold).

## Former index line (preserved verbatim at the s646 trim)

- [feedback_effort_protocol.md](feedback_effort_protocol.md) — Effort Protocol (session 248): ≥5 attempts / ≥3 families / ≥3 probes / POSTMORTEM before `sorry`. `make effort TARGET=X`. RED = keep trying.
