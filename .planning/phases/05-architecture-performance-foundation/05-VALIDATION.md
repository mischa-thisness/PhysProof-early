---
phase: 05
slug: architecture-performance-foundation
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-19
---

# Phase 05 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Manual + CLI verification (no test framework — Worker SPA) |
| **Config file** | none |
| **Quick run command** | `cd dashboard && npx esbuild src/worker.js --bundle --format=esm --outfile=dist/index.js && echo "BUILD OK"` |
| **Full suite command** | `make deploy` (deploys and verifies title tag) |
| **Estimated runtime** | ~10 seconds (build), ~30 seconds (deploy + verify) |

---

## Sampling Rate

- **After every task commit:** Run quick build command
- **After every plan wave:** Run `make deploy` and verify live site
- **Before `/gsd:verify-work`:** Full deploy must succeed with correct title
- **Max feedback latency:** 30 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 05-01-01 | 01 | 1 | ARCH-02 | build | `npx esbuild ...` | ❌ W0 | ⬜ pending |
| 05-01-02 | 01 | 1 | ARCH-03 | build | `npx esbuild ...` | ❌ W0 | ⬜ pending |
| 05-01-03 | 01 | 1 | ARCH-04 | deploy | `make deploy` | ✅ | ⬜ pending |
| 05-02-01 | 02 | 2 | ARCH-01 | grep | `grep -c '#[0-9a-fA-F]' dist/index.js` | ✅ | ⬜ pending |
| 05-02-02 | 02 | 2 | PERF-02 | grep | `grep 'prefers-reduced-motion' dist/index.js` | ✅ | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `dashboard/package.json` — add esbuild devDependency
- [ ] `dashboard/build.js` or esbuild CLI config — build script
- [ ] `dashboard/dist/` — output directory (gitignored)

*Existing infrastructure partially covers: deploy script exists, wrangler.toml exists.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Dashboard looks identical before/after split | ARCH-02 | Visual comparison | Open live site, compare graph/live/learn views side-by-side with screenshot |
| Reduced-motion disables ALL animations | PERF-02 | Requires OS setting | Set prefers-reduced-motion:reduce in browser devtools, verify no motion |

---

## Validation Sign-Off

- [ ] All tasks have automated verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 30s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
