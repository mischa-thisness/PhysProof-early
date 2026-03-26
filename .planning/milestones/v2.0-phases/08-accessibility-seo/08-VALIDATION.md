---
phase: 08
slug: accessibility-seo
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-20
---

# Phase 08 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Manual a11y verification + grep-based checks + curl for OG tags |
| **Config file** | none — Cloudflare Worker, no test framework |
| **Quick run command** | `cd dashboard && npm run build 2>&1` |
| **Full suite command** | `cd dashboard && npm run build && echo "BUILD OK"` |
| **Estimated runtime** | ~3 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick build check
- **After every plan wave:** Deploy and verify with curl + browser a11y inspection
- **Before `/gsd:verify-work`:** Full build + deploy + OG tag curl check
- **Max feedback latency:** 3 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 08-01-01 | 01 | 1 | A11Y-01 | grep | `grep -c 'aria-label' dashboard/src/html/shell.js` | ❌ W0 | ⬜ pending |
| 08-01-02 | 01 | 1 | A11Y-02 | grep | `grep 'trapFocus\|focusTrap' dashboard/src/html/shell.js` | ❌ W0 | ⬜ pending |
| 08-01-03 | 01 | 1 | A11Y-03 | grep | `grep 'roving\|aria-activedescendant\|role.*listbox' dashboard/src/html/shell.js` | ❌ W0 | ⬜ pending |
| 08-02-01 | 02 | 1 | SEO-01 | curl | `curl -s https://physproof.thisness.us/ \| grep 'og:title'` | ❌ W0 | ⬜ pending |
| 08-02-02 | 02 | 1 | SEO-02 | curl | `curl -sI https://physproof.thisness.us/ \| grep 'Cache-Control'` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- Existing infrastructure covers all phase requirements (esbuild build pipeline).

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Tab key reaches all interactive elements | A11Y-01 | Requires keyboard interaction | Tab through entire page, verify focus ring on each element |
| Modal focus trap | A11Y-02 | Requires keyboard + modal interaction | Open modal, Tab forward/backward, verify focus stays inside |
| Arrow key graph navigation | A11Y-03 | Requires keyboard interaction | Tab to graph, arrow keys move between nodes, Enter opens detail |
| Screen reader announces nodes | A11Y-03 | Requires screen reader | NVDA/VoiceOver on graph region, verify node names announced |
| OG preview renders on Slack | SEO-01 | Requires external service | Paste URL in Slack, verify preview card appears |
| Skip-nav link works | A11Y-04 | Requires keyboard interaction | Tab once from fresh load, verify "Skip to content" link appears |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 3s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
