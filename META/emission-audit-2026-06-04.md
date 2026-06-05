# Live Proof Activity Feed — Emission Audit (2026-06-04)

**Method.** 4-facet parallel audit (cadence · cognitive-message-quality ·
governance-tooling · render-surface) over `JOURNAL/activity.log` (3 187
events), the live `/api/events` stream, the emission scripts, the hooks,
and the dashboard renderer. Every finding is evidence-backed with a
number, a `file:line`, or quoted event text.

## Verdict

**The feed today is overwhelmingly tooling, not creative intelligence.**
Of 226 cognitive events only **~9 % exhibit a mind working** (Tier A);
35 % are flat-but-informative (Tier B); **56 % are decoration / watchdog
noise** (Tier C). The flagship `insight` type is **79 % auto-emitted SVG
decoration**, and the three richest-*sounding* types — `stuck`,
`calibration`, `strategy` — are **75–100 % byte-identical watchdog /
backfill noise**. The genuine signal is sparse and bursty: the **median
session emits 1 real cognitive event**, four reasoning-struggle types
(`counterexample`/`pivot`/`struggle`/`pattern`) sit at **0–3 lifetime**,
nothing ever names a **surprise** or a **dead-end**, and the feed goes
dark for up to **15.9 h** while the machine visibly works.

**Root cause is structural.** Emission is voluntary with **no live
nudge**; the only safety nets are a stale end-of-session backfill and a
score that **saturates at ~10 events and is never gated or surfaced
mid-session** — so the tooling actively *caps* "emit more, richer"
instead of driving it.

## Top findings

| # | Finding | Evidence |
|---|---------|----------|
| 1 | Feed is tooling, not intelligence | 226 cog events: Tier A 21 (9 %), B 78 (35 %), C 127 (56 %) |
| 2 | Flagship `insight` is 79 % empty decoration | 55/70 carry only `<svg>`; `emit.sh:486` re-emits every celebration card as `insight`. True textual insight ~15, fewer than `proved` (34) |
| 3 | No live nudge mechanism exists | `mid-session-checkpoint.sh` gates on `age<2h` + self-disables within 60 s (daemon touches `.emit-stats-done`). No PostToolUse `*.lean` cognitive nudge |
| 4 | Richest-sounding types are impostor noise | `stuck` 26/30 byte-identical `session_gap_detector`; `calibration` 21/21 `[auto] loop_iter`; `strategy` 21/28 `briefing ingested…` stub |
| 5 | Compliance score is cosmetic, discourages volume | `act=10/think=3/svg=1 → 86 EXCELLENT`; 10→15 band adds +14, 15→20 adds 0. Never gated; lands only in next briefing |
| 6 | Reasoning-struggle types never fire | `counterexample=0, pivot=1, struggle=1, pattern=3`. 0 events name a surprise / corrected prediction / abandoned approach |
| 7 | Viewers see 66–70 % lifecycle scaffolding | `/api/events` (50): 66 % lifecycle, lakebuild alone 17/50. `shell.js` reads `e.channel` **0 times**; no cognition filter on `/live` |
| 8 | Cognitive stream bursty-then-dark; backfill stale | Silence stretches 954/520/338/259 min. `.auto-emit-state.json`: 13 auto events EVER; daemon runs auto-emit with `capture_output=True` and **discards** it |
| 9 | Best events catch the project's OWN dishonesty | "Refused to cite a tautology"; "s469 correctly REFUSED it"; "Wheeler 48-list is NOT a Wheeler paper" — PhysProof's real differentiated cognition, under-emitted |
| 10 | Both API caps penalize richer emission | non-SVG prose truncated at 500 chars vs 4000 for SVG; 500-event ring holds ~150 cognitive at current ratio |

## Change plan (impact-per-effort)

### Tier 1 — backend / protocol (safe, no UX/deploy risk)

1. **De-decorate `insight`.** Route celebration/briefing SVGs to a new
   `figure` type so they stop inflating the cognitive stream.
   `emit.sh:466-489`, `emission-compliance.py:71,213`, renderer type maps. **[S, high]**
2. **Wire the dead `emission-schema.py` into the emit push path** for
   at-emit richness feedback (it already accepts stdin; `emit.sh` never
   calls it). `emit.sh ~431`. **[S, high]**
3. **Add `surprise` + `deadend` event types** with forced templates —
   capture the currently-invisible "I expected X, got Y" and abandoned
   approaches. `emission-schema.py`, `emit.sh`, `emission-compliance.py`,
   `DASHBOARD-GUIDE.md`. **[S, high]**
4. **Reclassify watchdog/auto output OUT of cognitive types**
   (`session_gap_detector`, `journal_quality`, `loop_iter`,
   briefing-ingested stub → `watchdog`/`retro`). `auto-emit-thinking.py`,
   `freshness-watchdog.py`, `compliance:213`. **[M, high]**
5. **Live cognitive-nudge.** Re-point `mid-session-checkpoint.sh` at
   cognitive-silence (not commit-silence) + add a rate-limited PostToolUse
   `*.lean` nudge hook. `.claude/hooks/`, `settings.json`. **[M, high]**
6. **Rebalance compliance scoring** — volume-dominant + diversity +
   message-length, remove the ~10-event saturation. `compliance:71-244`,
   `compose-briefing.py`. **[M, high]**
7. **auto-emit-thinking.py: per-session cadence + real content** (read
   build-error text, sorry-db difficulty/strategy prose, git diff) + an
   idle-during-work watchdog. **[M, high]**
8. **Low-friction aliases + self-audit-catch convention** (`emit.sh
   hard/aha/think`; emit-prompt at vacuity/citation-refusal moments).
   `emit.sh`, `DASHBOARD-GUIDE.md`, `detect-vacuous.py`, `attempt-log.py`. **[S, med]**

### Tier 2 — render surface (needs care + `make deploy`; flagged NEEDS MISCHA)

9. **Default-on "Cognition" lens filter** on `/live` ([Cognition]/[All]/[Build]). `shell.js`, `base.js`. **[M, high]**
10. **Card identity** for high-signal cognitive types (left-border ladder) + fill gray-fallthrough gaps. `base.js`, `shell.js`. **[S, med]**
11. **Enrich `proved` events at render time** with sorry-db metadata (difficulty/cascade/attempts/verdict). `shell.js`. **[M, med]**
12. **Throttle lakebuild + real channel filtering** server-side (`?channel=`). `emit.sh`, `routes.js`, `auto-emit-build.sh`. **[M, med]**
13. **Raise non-SVG message cap (500→~2000) + retention (500→~1500)**, longer for cognitive channel. `routes.js:141,219,221,90`. **[S, med]**

### Tier 3 — render polish

14. Depth-aware teaching card for `explain` events. **[M, low]**
15. Pinned "What's hard right now" card + per-target reasoning-thread grouping. **[L, med]**
16. De-duplicate `connection` via reference-prior convention. **[S, low]**

---
*Audit run via 4-facet Workflow (5 agents, 393 k tokens). Full structured
output in the run transcript.*
