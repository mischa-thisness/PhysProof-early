---
name: project_local_shell_render_loop
description: "s851 — `make mobile-audit` (--local-shell) renders the WORKING TREE shell against live production data in ~10s, no deploy; the loop that made the responsive rebuild possible. Screenshot beats number three times in one session."
metadata:
  node_type: memory
  type: project
---

**s851** — `make mobile-audit` / `make mobile-audit-prod`
(`tests/dashboard-mobile-audit.js`, flags `--local-shell --out <dir> --gate`).

**The mechanism.** `--local-shell` esbuild-emits `buildSpaHtml({})` from the
working tree, then in puppeteer intercepts only the **document** request to
`https://physproof.thisness.us` and answers it with that HTML; every other
request (`/api/*`, CDN, fonts) passes through. Result: **uncommitted CSS/JS
against real production data, in ~10 seconds, with no deploy and no wrangler.**
Same-origin, so all the SPA's fetches work. This is strictly better than the
s740 offline recipe when you want live data, and strictly better than auditing
production when you want to see your own edit.

**Why it exists.** A green build does not prove a stylesheet survived — s584
lost an entire stylesheet to an *even pair* of backticks in a CSS comment
(evaluates to `0`) with esbuild, `vm.Script`, brace-balance and `node --check`
all passing. **Only a render catches that class.** The harness now also carries
CSS sentinel probes (`.bottom-tab-bar` display at 390, `.live-subnav` at 768)
so a blanked stylesheet trips a named check rather than a vibe.

**What it measures** beyond the old harness: `#content` itself as a scroll trap
(not just its descendants), panel overlap (pairwise rect intersection), header
budget (px AND ratio — an iPhone SE is 568px tall, so a compact 284px header
reads as 50% there; failing on both together is the honest rule), menu
reachability (opens More, counts items and papers, checks palette Search),
and it drives the tablet sub-view / graph-mode controls, not just the phone tab
bar. `--gate` exits 1 on findings; default stays exit 0 (an audit, not a gate).

**Also fixed:** the wrangler spawn now passes `--config ./wrangler.toml`.
Without it wrangler 4.x walks up and picks `wrangler.papers.jsonc`, serving an
assets-only worker whose SPA routes 404 — a local run would look blank for a
reason that has nothing to do with your change.

**The habit that actually paid.** Three times in one session the NUMBER said
better and the SCREENSHOT said worse: a header that grew when I "fixed" it,
graph node text spilling out of its cards, a menu probe reporting 0 items
because it had grabbed the hidden desktop popover instead of the visible phone
sheet. Read the summary line, then look at the PNG. See
[[project_responsive_tier_model]].
