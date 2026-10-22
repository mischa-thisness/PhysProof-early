# PhysProof Security Audit Report

> **Historical audit snapshot (2026-04-12 — provenance preserved).** This document records the point-in-time security audit and remediation performed on 2026-04-12. Note that item H9 below (adding `.sorry-db` to `.gitignore`) was subsequently superseded: `.sorry-db` is tracked durable state per [`.state/README.md`](.state/README.md) (carrying permanent-by-design admissions, attempt history, and proof-kind classifications).

**Date:** 2026-04-12
**Scope:** Full project (Lean4 library, Cloudflare Workers dashboard, Python/shell tooling)
**Method:** 5 parallel automated audit agents + manual verification
**Backup branch:** `pre-security-audit-backup`

---

## Summary

| Severity | Found | Fixed | Deferred |
|----------|-------|-------|----------|
| CRITICAL | 3 | 3 | 0 |
| HIGH | 9 | 9 | 0 |
| MEDIUM | 11 | 10 | 1 |
| LOW | 8 | 7 | 1 |
| **Total** | **31** | **29** | **2** |

**Good news confirmed during audit:**
- `.env` file was never committed to git history (properly gitignored from the start)
- Credentials are fetched from 1Password at deploy time, not hardcoded
- Bearer tokens are passed via stdin (not CLI args) to avoid `ps aux` exposure
- Gitleaks pre-commit hook is active

---

## Fixes Applied

### CRITICAL

#### C1. Missing Subresource Integrity (SRI) on CDN scripts
**Files:** `dashboard/src/html/shell.js`, `dashboard/src/index.js`, `scripts/export-papers-html.py`
**Fix:** Added `integrity="sha384-..."` and `crossorigin="anonymous"` to all 7 external `<script>` and `<link>` tags (DOMPurify, Scrollama, D3, KaTeX CSS, KaTeX JS, KaTeX auto-render). Prevents CDN compromise from injecting malicious code.

#### C2. Unsafe SVG injection (XSS)
**File:** `dashboard/src/html/shell.js`
**Fix:** All SVG content inserted via `innerHTML` is now sanitized through `DOMPurify.sanitize()` with SVG profile:
- Session journal SVGs (`sess.svg`) -- line 656
- Mascot SVG (`/mascot.svg` fetch) -- line 2618
Falls back to `esc()` (text-only) if DOMPurify hasn't loaded yet.

#### C3. Unprotected JSON.parse on DOM data
**File:** `dashboard/src/html/shell.js`
**Fix:** Wrapped `JSON.parse(el.getAttribute('data-sorry-info'))` in try/catch with early return on malformed data.

### HIGH

#### H1. Missing Content Security Policy (CSP) headers
**File:** `dashboard/src/index.js`
**Fix:** Added comprehensive CSP header:
```
default-src 'self';
script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://static.cloudflareinsights.com https://hypothes.is;
style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://fonts.cdnfonts.com;
font-src 'self' https://fonts.cdnfonts.com;
img-src 'self' data: https:;
frame-src https://www.youtube.com;
frame-ancestors 'none';
object-src 'none';
base-uri 'self';
connect-src 'self' https://hypothes.is
```

#### H2. Hardcoded Cloudflare infrastructure IDs
**Files:** `scripts/deploy-dashboard.sh`, `dashboard/src/api/routes.js`
**Fix:**
- Deploy script: IDs now read from env vars with fallback (`${CF_ACCOUNT_ID:-...}`)
- Routes.js: Removed hardcoded fallback defaults for `CF_ACCOUNT_TAG` and `CF_SITE_TAG`. Now requires Worker secrets to be set (returns "Analytics not configured" if missing).

#### H3. Credential file permissions race condition
**File:** `scripts/deploy-dashboard.sh`
**Fix:** Changed `mktemp` + `chmod 600` to `umask 077 && mktemp` (file created with 600 permissions from the start, no race window).

#### H4. DOM-based XSS in paper proof view
**File:** `dashboard/src/html/shell.js`
**Fix:** `content.innerHTML = proof.innerHTML` now sanitized through DOMPurify.

#### H5. Wildcard CORS on font responses
**File:** `dashboard/src/index.js`
**Fix:** Changed `Access-Control-Allow-Origin: *` to `Access-Control-Allow-Origin: https://physproof.thisness.us`.

#### H6. Open redirect via data-file attribute
**File:** `dashboard/src/index.js`
**Fix:** Added regex validation (`/^[a-zA-Z0-9\\/_.\\-]+$/`) before constructing redirect URL.

#### H7. Insecure temp file creation (14 calls across 11 scripts)
**Files:** 11 shell scripts in `scripts/`
**Fix:** All `mktemp` calls wrapped in `umask 077 && mktemp` subshell. Files/directories created with 600/700 permissions regardless of parent umask.

#### H8. tests/node_modules tracked in git (3,593 files, 46 MB)
**Fix:** `git rm -r --cached tests/node_modules`. Already in `.gitignore`.

#### H9. Generated DB files tracked (5.8 MB churn)
**Files:** `.sorry-db`, `.papers-db`, `.signature-registry`, `.contagion-db`, `report.html`
**Fix:** `git rm --cached` + added to `.gitignore`.

### MEDIUM

#### M1. Error messages expose infrastructure details
**File:** `dashboard/src/api/routes.js`
**Fix:** Changed `"CF_ANALYTICS_TOKEN not configured. Add it via: wrangler secret put..."` to generic `"Analytics unavailable"`.

#### M2. RSS CDATA injection
**File:** `dashboard/src/api/routes.js`
**Fix:** Escape `]]>` sequences in CDATA content: `.replace(/\]\]>/g, ']]]]><![CDATA[>')`.

#### M3. GitHub URL manipulation
**File:** `dashboard/src/html/shell.js`
**Fix:** Added path validation (`/^[\w\/.\-]+\.lean$/`) and `noopener,noreferrer` to `window.open`.

#### M5. YouTube iframes without sandbox
**File:** `dashboard/src/html/shell.js`
**Fix:** Replaced `allowfullscreen` with `sandbox="allow-scripts allow-same-origin"` on both YouTube embeds.

#### M6. Subprocess commit hash not validated
**File:** `scripts/generate-auto-journal.py`
**Fix:** Added `re.match(r'^[0-9a-f]{40}$', last_commit)` validation.

#### M8. Session state files not gitignored
**Fix:** Added `.session-loop-state.json`, `.session-loop-protocol.md`, `.session-start-sorry-db` to `.gitignore`.

#### M9. `.inverter.pid` not gitignored
**Fix:** Added `.inverter.pid` to `.gitignore`.

#### M10. ArXiv API accessed via HTTP
**File:** `scripts/scholarly-search.py`
**Fix:** Changed `http://export.arxiv.org` to `https://export.arxiv.org` (2 URLs).

#### M12. Hardcoded account/site tags as fallback defaults
**File:** `dashboard/src/api/routes.js`
**Fix:** Removed fallbacks. Analytics now requires `CF_ACCOUNT_TAG` and `CF_SITE_TAG` Worker secrets.

#### L2. Missing `noreferrer` on external links
**File:** `dashboard/src/html/shell.js`
**Fix:** Upgraded all `rel="noopener"` to `rel="noopener noreferrer"` (25 instances). Added `rel="noopener noreferrer"` to remaining `target="_blank"` links that had none (privacy page links, Strachey quote, SourceHut link, RSS link, markdown renderer links).

#### L8. NPM dependencies use caret ranges
**File:** `dashboard/package.json`
**Fix:** Pinned exact versions: `"esbuild": "0.25.12"`, `"wrangler": "4.80.0"`.

### Additional

#### Stray file cleanup
**Fix:** Deleted orphan file `9` from project root.

#### `.env.example` updated
**Fix:** Added documentation for new env vars: `CF_ACCOUNT_ID`, `CF_KV_NAMESPACE_ID`, `CF_DEPLOY_EMAIL`, `CF_ACCOUNT_TAG`, `CF_SITE_TAG`.

#### Security headers on SVG responses
**File:** `dashboard/src/index.js`
**Fix:** Added `withSecurityHeaders()` to OG image and mascot SVG responses (adds `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, etc.).

#### SRI on export-papers-html.py
**File:** `scripts/export-papers-html.py`
**Fix:** Added SRI hashes to KaTeX CSS and JS script tags.

---

## Deferred Items (Require Manual Action)

### D1. Set Cloudflare Worker secrets
The hardcoded analytics fallbacks were removed. Run interactively, substituting
the real values (this committed document does not carry them — pasting secret
values into the doc would contradict the Worker-secret posture it mandates):
```bash
cd dashboard
echo "<ACCOUNT_TAG>" | npx wrangler secret put CF_ACCOUNT_TAG  # = wrangler.toml account_id (public, see table below)
echo "<SITE_TAG>" | npx wrangler secret put CF_SITE_TAG        # Cloudflare dash → Web Analytics → site tag
```
Until set, the `/api/analytics` endpoint returns "Analytics not configured".

### D2. Remove tracked files from git history (optional, high effort)
The DB files and `tests/node_modules` are now untracked going forward, but remain in git history. To fully purge (saves ~50MB on clone):
```bash
git filter-repo --invert-paths \
  --path tests/node_modules \
  --path .sorry-db \
  --path .papers-db \
  --path .signature-registry \
  --path .contagion-db \
  --path report.html
```
**Warning:** This rewrites history and requires force-push. Only do if repo is not widely cloned.

---

## Not Fixed (Assessed as Acceptable Risk)

| Finding | Reason |
|---------|--------|
| `wrangler.toml` account_id | Required by wrangler tooling, not a secret (public Cloudflare account ID) |
| Activity logs in `JOURNAL/` | Intentionally tracked as project history |
| `exec_module` in Python scripts | Loads from same directory (controlled paths), refactoring not warranted |
| Personal paths in `.claude/` agent files | Gitignored (`.claude/` in `.gitignore`) |
| `.env` file permissions (644) | Single-user dev machine, no multi-user risk |
| Cloudflare beacon token in HTML | Public analytics ID (equivalent to GA measurement ID), allowlisted in `.gitleaks.toml` |
| Hypothes.is script loaded without SRI | Third-party embed that changes frequently; SRI would break updates |

---

## Verification

- Dashboard build: PASS (esbuild succeeded)
- Smoke test: PASS (all assertions passed)
- Screenshot: PASS (dashboard renders correctly)
- Built bundle contains: 7 SRI hashes, 4 DOMPurify.sanitize calls, 1 CSP header, 25 noopener noreferrer, 2 YouTube sandboxes
- Git status: 3,598 files removed from tracking (~730K lines), 0 untracked leaks
