---
phase: 06
slug: theming-animation-performance
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-19
---

# Phase 06 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Manual browser verification + grep-based checks |
| **Config file** | none — Cloudflare Worker, no test framework |
| **Quick run command** | `cd dashboard && npx esbuild src/index.js --bundle --format=esm --outfile=/dev/null 2>&1` |
| **Full suite command** | `cd dashboard && npm run build && make -C .. deploy-dry` |
| **Estimated runtime** | ~5 seconds |

---

## Sampling Rate

- **After every task commit:** Run quick build check (esbuild bundle succeeds)
- **After every plan wave:** Deploy to preview and visual check both themes
- **Before `/gsd:verify-work`:** Full build + deploy must succeed
- **Max feedback latency:** 5 seconds

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|-----------|-------------------|-------------|--------|
| 06-01-01 | 01 | 1 | THEME-01,02,03 | grep+build | `grep 'light-dark\|data-theme\|localStorage' dashboard/src/styles/theme.js` | ❌ W0 | ⬜ pending |
| 06-01-02 | 01 | 1 | THEME-04,05 | grep | `grep -c 'light-dark' dashboard/src/styles/theme.js` | ❌ W0 | ⬜ pending |
| 06-02-01 | 02 | 1 | PERF-01 | grep | `grep -cE 'stroke-dashoffset\|fill:.*keyframes' dashboard/src/styles/animations.js` | ❌ W0 | ⬜ pending |
| 06-02-02 | 02 | 1 | PERF-04 | grep | `grep -c 'translateX\|translateY' dashboard/src/styles/animations.js` | ❌ W0 | ⬜ pending |
| 06-03-01 | 03 | 1 | PERF-03 | grep | `grep 'font-display\|media="print"' dashboard/src/html/shell.js` | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- Existing infrastructure covers all phase requirements (esbuild build pipeline from Phase 05).

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| No flash of wrong theme on load | THEME-01 | Requires browser render timing | Load page with OS light mode, verify no dark flash |
| Theme toggle cycles dark→light→auto | THEME-02 | Requires UI interaction | Click toggle 3 times, verify cycle |
| Both themes render correctly | THEME-04 | Visual comparison | Compare graph/live/learn in both themes |
| SVG idle CPU < 5% | PERF-01 | Requires browser profiler | Open Performance tab, record 10s idle |
| No layout shift from font swap | PERF-03 | Visual verification | Throttle network, reload, watch for CLS |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 5s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
