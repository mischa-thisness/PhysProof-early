# Argon follow-ups from the 2026-10-23 integration review

Worker task `claude-argon-followups-2026-10-25` (Claude Fable worker loop, worktree
`.worktrees/claude-updates-2026-10-25`, base `d57552c64`). Items recorded as follow-ups in
`META/claude-integration-2026-10-23/README.md`.

## What changes

- `dashboard/src/index.js`: `/argon.js` (576 KB, unhashed URL) carries an ETag computed once per isolate and
  answers 304 to a matching `If-None-Match`, with `Cache-Control: public, max-age=300, must-revalidate`
  (mirrors the `/glossary-tooltips.js` handler).
- `dashboard/src/html/client-app.js`: `VIEW_IDS` maps `/classic` to the graph view explicitly (the Worker has
  served the SPA shell there since 2026-10-22 and the Argon shell links to it; it worked only by fallback).
- `dashboard/src/argon/app.js`: `ev.analogy_conf` is escaped like every other feed field; `sanitizeSvg` now
  scopes any `<style>` inside a sanitized SVG to that artwork (ported from the classic client's
  `ppScopeSvgStyles`), so a feed SVG's stylesheet cannot style the Argon document.
- `tests/dashboard-mobile-audit.js`: `/classic` joins the default route list; `/argon` gets a chrome declaration
  (`#argon-top-bar`) and is audited on request only, because its shell carries eight 9.5 px text rules below the
  audit's 11 px compact floor and a `--gate` run would fail on it until the Argon owner raises them.
- Review fix-forward: the sanitizer's fail-closed fallback branch (DOMPurify absent) also scopes `<style>`, as the
  classic client's `ppSanitizeSvg` does on both branches.

## Verification

- `node --check` on all three JS files; `npm run build`; `node scripts/validate-dashboard-js.js` on src and dist.
- Node render of nine routes across both hosts unchanged except the new headers: `/argon.js` first request 200
  with ETag and the 300 s cache header, revalidation 304.
- `node tests/dashboard-smoke.js`: all hard assertions pass (1 pre-existing soft warning).
- `node tests/dashboard-mobile-audit.js --local-shell --routes /argon,/classic --widths 360,390`: no horizontal
  overflow on either route at either width; chrome found at the declared selectors. Informational: `/argon` has
  28 tap targets under 44 px and 12 text runs at 9.5 px (below the 11 px floor); `/classic` has 130 small tap
  targets, as the home view always had. Not fixed here; recorded for the Argon owner.

## Not done (recorded)

- `catalog-data.js` is still a lossy frozen copy of the glossary and paper catalogs (definitions truncated at
  420 characters, aliases capped at 6, one stale paper date); a generator with authored overrides is still due.
- `/argon.js` is still served at an unhashed path; a content-hashed path with a long cache would need the shell
  to learn the hash at build time.
