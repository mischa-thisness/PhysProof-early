---
name: mac-satellite-deploy
description: "make deploy from the Mac satellite — scoped token minted s902 (2026-09-06) in 1Password item \"PhysProof Cloudflare Deploy (Mac satellite)\" + ~/.config/physproof/deploy.env; op CLI only with the Bash sandbox off; uploads paced via CF_UPLOAD_CURL_EXTRA; legion's tokens untouched"
metadata: 
  node_type: memory
  type: project
  originSessionId: 681d0f38-9863-4333-a561-16cfd0bf3074
  modified: 2026-09-06T15:30:37.401Z
---

Deploying the dashboard from the Mac satellite (session 902, 2026-09-03 → 06):

- **Credential (resolved 2026-09-06).** Cloudflare token `physproof-deploy-mac-satellite
  (s902)`, id [REDACTED-CF-ID], Workers Scripts Write + Workers KV
  Storage Write on account 0e9177e2… only, no expiry, minted through the API with the
  account's Global API Key. Stored in 1Password item `[REDACTED-1PASSWORD-ITEM-ID]`
  ("PhysProof Cloudflare Deploy (Mac satellite)", Personal vault; fields "Deploy API
  Token" + "Analytics API Token") and cached in `~/.config/physproof/deploy.env`
  (mode 600), which the script prefers. The Mac's `.env` sets `OP_CF_ITEM` to that item.
- **Do not reuse the "Cloudflare" item's "Deploy API Token" field** (item in
  `OP_CF_ITEM` before 2026-09-06): it holds `kt-kitchen-deploy` (D1 + Pages), another
  project's live token. Its value passed through the s902 transcript; Mischa was told.
- **Legion is untouched.** Legion deploys with `physproof-deploy-unattended (s820)`
  (also `physproof-deploy-scoped`, audit 2026-06-10); its 1Password item
  `[REDACTED-1PASSWORD-ITEM-ID]` is not in this Mac's account. Never delete those tokens
  from this machine.
- `op` (app-integration mode) says "account is not signed in" inside the sandboxed Bash
  tool; with `dangerouslyDisableSandbox: true`, `op signin --account my.1password.com`
  works through the desktop app; if the app locks, reads fail with
  "RequestDelegatedSession: cannot setup session" until Mischa unlocks it. With the
  cache file present the deploy does not need `op` at all.
- This link resets an unpaced 7 MB multipart PUT at 0 bytes (curl 56/92) even with a
  valid credential; `.env` carries `CF_UPLOAD_CURL_EXTRA="--http1.1 --limit-rate
  400k"`, spliced into both upload calls by the s902 script knob.
- The whole pipeline can exceed the 10-minute Bash cap on this link; run it in the
  background with a log. The journal re-push at the very end is optional (done by
  `make end`).

**Why:** the deploy tooling was written for legion-cachy ([[physproof-sync-architecture]],
[[mac-satellite-integrity]]); the satellite needed its own token, item and pacing.

**How to apply:** `make deploy` in the background; if it fails at "Preflight failed",
read the printed API error before touching anything; to rotate the Mac token, mint a
new one with the same two permission groups and update BOTH the item and the cache
file.

**Update 2026-09-20 (s906 refresh audit).** The s904 deploy withholding is lifted (merge 8b0a50c80 landed, legion deployed at s905; prop-2026-09-18-001 executed). A Mac deploy is policy-permitted only behind two uncodified checks from journal 905: `main...sourcehut/main` reads `0 0` after a fetch, and the live `/api/atlas/manifest` `sources.gitHead` resolves in this checkout (`git cat-file -t`). Build first — `push-dashboard.sh` now publishes build_status from `.last-build-output.exit` + `.build-clean-stamp` instead of "unknown". Every deploy re-runs `scripts/bundle-*.js`, which stamps 23 tracked `dashboard/src/assets/*-paper.js` files with source mtimes; on the Mac that is banner-only churn — check with `git diff -U0 -- dashboard/src/assets/ | grep -E '^[-+]' | grep -vE '^(\+\+\+|---|[-+]// Bundled from source mtime)'` and `git checkout -- dashboard/src/assets/` when empty rather than committing Mac mtimes. `scripts/deploy-dashboard.sh:308`'s comment still calls the OLD "Cloudflare" item "the Mac item" — the real Mac item is the one above; fix the comment in an editing session.
