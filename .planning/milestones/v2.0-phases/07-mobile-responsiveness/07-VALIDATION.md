---
phase: 07
slug: mobile-responsiveness
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-20
---

# Phase 07 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Manual browser verification + grep-based checks |
| **Config file** | none — Cloudflare Worker, no test framework |
| **Quick run command** | `cd dashboard && npm run build 2>&1` |
| **Full suite command** | `cd dashboard && npm run build && echo "BUILD OK"` |
| **Estimated runtime** | ~3 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick build check (esbuild bundle succeeds)
- **After every plan wave:** Deploy to preview and visual check at 375px, 768px, 1440px viewports
- **Before `/gsd:verify-work`:** Full build + deploy must succeed
- **Max feedback latency:** 3 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 07-01-01 | 01 | 1 | MOBILE-01,05 | grep+build | `grep '@media.*599\|@media.*1023' dashboard/src/styles/base.js` | ❌ W0 | ⬜ pending |
| 07-01-02 | 01 | 1 | MOBILE-03 | grep | `grep 'bottom-tab-bar\|tab-bar' dashboard/src/styles/base.js` | ❌ W0 | ⬜ pending |
| 07-02-01 | 02 | 2 | MOBILE-02 | grep | `grep 'mobile-list-view\|bottom-drawer' dashboard/src/html/shell.js` | ❌ W0 | ⬜ pending |
| 07-02-02 | 02 | 2 | MOBILE-04 | grep | `grep 'min-.*44\|touch-target' dashboard/src/styles/base.js` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- Existing infrastructure covers all phase requirements (esbuild build pipeline from Phase 05).

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| 375px usable without horizontal scroll | MOBILE-01 | Requires viewport resize | Chrome DevTools → Responsive → 375px, verify no horizontal scroll |
| Graph list view on phone | MOBILE-02 | Requires viewport resize | At 375px, verify graph shows list view not SVG |
| Bottom drawer opens on node tap | MOBILE-02 | Requires interaction | Tap a node in list view, verify drawer slides up |
| 44px touch targets | MOBILE-04 | Requires element inspection | Inspect all interactive elements, verify min 44x44px |
| No blank space 375-2560px | MOBILE-05 | Requires viewport sweep | Resize from 375px to 2560px, check for gaps/overflow |
| Bottom tab bar on phone | MOBILE-03 | Requires viewport resize | At 375px, verify bottom tab bar with Graph/Live/Learn/theme |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 3s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
