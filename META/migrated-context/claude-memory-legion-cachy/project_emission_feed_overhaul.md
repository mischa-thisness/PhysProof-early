---
name: project_emission_feed_overhaul
description: "s614 live-feed emission audit + overhaul — new types, live nudge hook, rebalanced compliance, cognition lens"
metadata: 
  node_type: memory
  type: project
  originSessionId: bb0c7856-52c9-4e19-b811-7809e5ed1e54
---

**s614** — Audited the live proof activity feed (`META/emission-audit-2026-06-04.md`, 4-facet workflow) and overhauled it end-to-end. The feed was **~9% creative-intelligence, 56% decoration/watchdog noise**: flagship `insight` was 79% auto-celebration SVG (emit.sh re-emitted every celebration as `insight`); `stuck`/`calibration`/`strategy` were 75–100% byte-identical watchdog/backfill; `counterexample`/`pivot`/`surprise`/`deadend` ~0 lifetime; **no live nudge** existed (the Stop hook self-disabled within 60s via the `.emit-stats-done` daemon touch, and `systemMessage` reaches the USER not Claude).

**What shipped (all validated: esbuild build + validate-dashboard-js + smoke + focused puppeteer live-view + unit tests + e2e emit):**
- **2 new types** `surprise` ("expected X, got Y") + `deadend` (abandoned approach + why) — the cognition that was entirely absent. In `emission-schema.py`, `emit.sh` dispatch, `emission-compliance.py` THINKING/PRIMARY sets, render maps.
- **`figure` type** = decoration channel; celebration SVGs route here (was `insight`), so the cognitive count stops being inflated. `emit.sh:~486`.
- **Live nudge** = the missing lever. `.claude/hooks/cognitive-nudge.sh` (PostToolUse on `*.lean`) injects `hookSpecificOutput.additionalContext` (the channel Claude reads — confirmed via claude-code-guide) when a proof file changes and the feed's been quiet >12m. Rate-limited 10m. Tunable: `PHYSPROOF_NUDGE_SILENCE_MIN`/`_RATE_MIN`; off via `PHYSPROOF_COGNITIVE_NUDGE=0`. Registered in `settings.json` Write|Edit matcher.
- **`scripts/_cognitive_silence.py`** — shared "minutes since last GENUINE cognitive emit" helper (excludes telemetry/lifecycle/figure/retro/`[auto]`/watchdog targets). Both hooks use it.
- **`mid-session-checkpoint.sh`** rewritten: fires on cognitive-silence (not the dead 2h+0-commit condition), stays `systemMessage` (Stop-hook additionalContext would force unwanted continuation).
- **`emission-schema.py` wired into `emit.sh` push path** (was dead code) — at-emit stderr hints ("Include the key insight"; "insight is SVG-only — emit as figure"). Activity channel only.
- **Aliases** `emit.sh hard|aha|think` → stuck|discovery|insight.
- **Compliance rebalanced** (was: saturated at ~10 events → 86 EXCELLENT, discouraging volume). Now volume-dominant 45pts (full at 15) + thinking 25 (sat 6) + diversity 10 + richness 10 (>120 chars) + svg 10. Watchdog/decoration/retro excluded from manual. `is_watchdog()` flags session_gap_detector/loop_iter/`[auto]`/briefing-ingested stubs.
- **`auto-emit-thinking.py`**: `detect_idle_during_work` (closes 954-min silence windows) + `_describe_blocker` (build error text / sorry-db strategy prose instead of content-free "[auto] N attempts").
- **Render**: `/live` default-on **Cognition lens** ([Cognition]/[All]/[Build] pills, `window._feedLens`, `eventPassesLens`); card identity left-borders for insight/strategy/pattern/stuck/explain/connection/surprise/deadend; `proved` events show sorry-db difficulty+attempt chips (`ppProvedMeta`); `figure` muted. `routes.js`: `?channel=cognition|...` param + `deriveEventChannel`, msg cap 500→2000, ring 500→1000.

**Gotchas hit:** (1) shell.js client JS is inside the HTML_BODY template literal — inline `//` after code is fine, but verify with esbuild build (run from `dashboard/`, not repo root, or "Could not resolve src/index.js"). (2) puppeteer lives in `tests/node_modules`; live-view test needs `headless:true` + `--disable-dev-shm-usage --disable-gpu --use-gl=swiftshader` (headless:'new' hangs goto) and `domcontentloaded` not `networkidle0`. (3) channel field existed end-to-end but render read it 0×; lens keys off TYPE-sets (robust to legacy events lacking channel), uses channel only as API hint. See [[feedback_dashboard]] [[feedback_emit_protocol]] [[heartbeats-data-source]].

**DEPLOYED s614** (was "not yet"): committed (32ab8623e + 443979961) and shipped live via `make deploy` under the standing "auto-deploy on smoke pass" directive. Creds resolved via **keyring** (layer 2 — no interactive `op signin` needed). Pre-deploy gates passed (JS valid, worker 1.65MB HTML); post-deploy Layer 2 (V8 syntax) clean, Layer 3 (Puppeteer) 10/0. Production-parse verified (hb 313): live page serves app-shell+header+content (propagation cleared), and the **cognition channel `/api/events?channel=cognition` returns real proved/pattern/connection events**. Build had a non-blocking V8 build-line WARN (line ~2014 "Unexpected token ','") that the authoritative post-deploy V8 check cleared. One trailing journal-push step was cut by a command timeout but the deploy+verify completed.

**Tier-3 render-polish (audit items 14-16) shipped + LIVE s644** — the 16-item audit is now COMPLETE.
Item 14: depth-aware `explain` teaching card (Intuitive/Undergrad/Grad, `||`-ladder). Item 15: pinned
"What's hard right now" card (REAL `.sorry-db` sorrys + lazy `/api/intelligence` priority enrichment,
permanent-by-design/honest-open-gap excluded — they aren't "hard", they're deliberately open) +
per-target reasoning-thread grouping (consecutive same-target cognitive events, ≥2 visible, session
boundaries break runs). Item 16: `connection` de-dup (normalized (target,message) key, newest kept +
×N badge, render-only — API stores all). All in `shell.js` HTML_BODY + `base.js`; NO API/route change
(reused `/api/state` + `/api/intelligence`). `loadIntelData` re-render is one-shot (intelData caches).
Gotcha: backticks in added comments close the template literal (esbuild caught it). Gates green
(smoke/esbuild/validate) + clean 3-layer post-deploy verify. `make deploy` shipped it.

## Former index line (preserved verbatim at the s646 trim)

- [project_emission_feed_overhaul.md](project_emission_feed_overhaul.md) — **s614** — live-feed emission audit (was ~9% intelligence/56% noise) + end-to-end overhaul: surprise/deadend/figure types, live `cognitive-nudge.sh` PostToolUse hook (additionalContext reaches Claude, systemMessage doesn't), `_cognitive_silence.py`, rebalanced compliance (volume-dominant, watchdog-excluded), Cognition lens on /live, proved-enrichment chips; full audit in META/emission-audit-2026-06-04.md; **DEPLOYED s614**; **Tier-3 items 14-16 (explain teaching card / 'what's hard now' pinned card + per-target threads / connection de-dup) shipped+LIVE s644 — full 16-item audit now complete**
