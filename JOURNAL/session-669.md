# Session 669 — 2026-06-18

> _A verdict no one reads is a confession whispered into a sealed room.
> The fix was never a better verdict — it was a door that won't close
> until someone answers it._

Regime: HOUSEKEEPING (infrastructure) · interactive · scope: audit the effort/
attempt procedures against Mischa's directive — *keep trying the hard problems,
never give up, try numerous variations, brute force if need be* — and rebuild
them from descriptive to enforcing.

## Goal

Audit the project's effort/attempt machinery for whether it actually enforces
persistence, then — on Mischa's go-ahead — rebuild it end to end so the directive
*never give up, brute force if need be* is binding rather than aspirational.

## What we proved

No Lean theorems this session — it was an infrastructure session on the
meta-layer (the machinery that governs how proofs get attacked), not the proof
layer. The honest output is enforcement code, not a discharged `sorry`. The
attackable count is unchanged at 12; what changed is that the system now refuses
to let those 12 sit untouched.

## What we advanced

- Reframed the effort system from **descriptive to prescriptive**: a RED verdict that was computed and discarded now drives a hard `make end` gate, the priority ranker, and the briefing's default pickup.
- De-conflated the honest open-sorry count from **23 to 12** by moving the 11 permanent-by-design paper admissions out of `stuck` into a dedicated `permanent` status that the scanner preserves across regeneration.
- Built `scripts/effort-rot.py`, a rot detector that distinguishes a genuine proof attempt from a `verification:`/POSTMORTEM bail and names the target frozen longest since a real attempt as the mandatory next pickup.
- Built `scripts/brute-prove.py`, the project's first real automated brute-force engine: an in-process tactic sweep that edits the file, runs `lake build`, detects closure, and always reverts byte-identically unless `--apply` keeps a winner.
- Made `0 genuine proof attempts ⇒ forced RED` in `effort-check.py`, closing the hole where five logged `verification:` bails could clear the 5-attempt floor without any real attack.

## What worked

- A 54-agent adversarial workflow read the whole machinery through one lens (enforce vs. license-surrender) and produced 37 confirmed / 11 refuted findings — the refutations (LAND is not a giving-up hatch; the token table doesn't override the attempt floor) kept the rebuild honest and scoped.
- Centralising the new scoring philosophy in a single shared module (`_persistence_score.py`) imported by both rankers meant the never-give-up weighting lives in exactly one auditable place instead of being copy-pasted and drifting.
- Verifying the load-bearing claims against source myself (the attempt-penalty, the exhausted-gate, the fake `make prove` dispatch) caught a case where an adversarial verifier had wrongly refuted a finding the code in fact confirmed.
- Testing the brute-force engine's revert path with a monkeypatched build before any real `lake build` proved the safety mechanic (file restored in all-fail / win-no-apply / win-apply cases) without a slow build marathon.

## Proof patterns discovered

- The "real attempt vs. bail" distinction is the load-bearing primitive: a `verification:`/POSTMORTEM/`probe:` entry is diligence, not an attack, and must not reset a staleness clock or count toward an effort floor — otherwise neglect hides behind activity.
- An effort gate that checks "touched but unlogged" rewards *not touching* hard targets; the correct predicate is "touched proof work but advanced no RED target with a genuine attempt", which catches the reclassify-and-move-on pattern without penalising legitimate non-proof sessions.

## Difficulty calibration

No theorem declarations were attempted, so per-decl difficulty calibration is N/A
this session. Process calibration instead: the rebuild was estimated medium and
ran long because the `.sorry-db` data pipeline (who writes `status`, whether the
scanner preserves it) had to be mapped before R6 could be trusted to stick.

## Literature

- Effort Protocol lineage: the session-247 (2026) self-introspection that named
  concision bias, first-strategy anchoring, and silent-`sorry` fallback, and the
  session-248 enforceable protocol that followed. This session is the shift from
  advisory to enforced. See `docs/EFFORT-PROTOCOL.md`.
- C. A. E. Goodhart (1975), "Problems of Monetary Management" — *when a measure
  becomes a target it ceases to be a good measure*. The mirror-image failure here:
  a measure (RED) that was *never* made a target degraded into decoration. Cf.
  [Goodhart's law](https://en.wikipedia.org/wiki/Goodhart%27s_law).
- Audit artifact: `META/never-give-up-rebuild-plan.md` (R1–R7 plan + the five
  confirmed anti-persistence mechanisms with file:line evidence).

## Formalization insights

- The scanner (`sorry-scan.sh`) preserves any truthy `status` it finds, so a new
  status value (`permanent`) persists across `make scan` once consumers know it —
  the migration is a data edit plus a vocabulary teach, not a losing fight against
  regeneration.
- A tactic-sweep brute-forcer must locate the target `sorry` with full block-comment
  awareness AND terminate the declaration span on `axiom`/`inductive` — the first
  version over-ran the span into the next decl's docstring and saw a second "sorry"
  inside a `/-- -/` comment.

## In plain language
This session fixed the project's own work habits rather than any physics proof. Picture a chore chart on the fridge that only ever suggested "tackle the hardest jobs, never give up" with nobody enforcing it; the rebuild swaps it for a kitchen door that won't open until you've actually scrubbed the pot that has sat dirtiest the longest, and it can tell a real scrubbing from someone who merely glanced at the pot and scribbled "looked at it" on the chart. It also adds a tireless helper that tries every key on the keyring against a stuck lock and, when none turns it, puts every key back exactly where it was so nothing is disturbed. Finally it recounts how many jobs are genuinely still open (12) by setting aside the 11 that are deliberately, permanently left undone.
Analogy confidence: 84/100

## How this connects to the mass gap

Indirectly but materially: the Yang-Mills road is a long chain of hard,
multi-session targets exactly of the kind the old machinery let rot at one or two
attempts. The attackable RED set includes `Wightman_massGap_implies_OS_massGap`,
`cpt_preserves_mass_gap`, and `latticeGapSurvivesContinuumLimit_unconditional`.
A loop that now grinds the most-neglected hard target instead of picking fresh
easy work is the precondition for the gap chain getting genuinely attacked.

## What should happen next

- Run the new loop for real: `make rot` → `make brute TARGET=horizontalLift_exists_unconditional`
  (the never-genuinely-attempted target), logging real `brute:`/`direct:` attempts.
- Watch for the RED-rot gate firing on a genuine proof session and confirm it
  reads as a useful nudge, not noise; tune the touched-proof predicate if needed.
- Consider extending the tactic ladder (e.g. `gcongr`, `bound`, combinator sweeps)
  once we see which closing tactics land on the easy tail.

## Sorry status changes

- 11 entries reclassified `stuck` → `permanent` (the permanent-by-design paper
  admissions: aware-sun §A1/A3/A4, chiang-reply ×2, compression ×3, in-verse §8 ×3).
  No `sorry` was discharged or introduced. Open (attackable) count: 12. Done: 677.

## Session audit

Infrastructure session: ~16 scripts/docs touched, 3 new scripts, 1 data
reclassify, all changes compile and run; the rebuilt pipeline was smoke-tested end
to end (effort-check / effort-rot / next-target / contagion-priority / regime-detect
/ effort-session-audit / meta-orchestrator plan / brute-prove live build+revert).
No Lean build regression (no `.lean` changes). Honest count headline corrected
23 → 12 open.
