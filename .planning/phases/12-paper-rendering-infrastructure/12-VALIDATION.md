---
phase: 12
slug: paper-rendering-infrastructure
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-25
---

# Phase 12 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Puppeteer (already installed in `tests/`) + existing `dashboard-smoke.js` |
| **Config file** | `tests/package.json` (exists, has puppeteer dependency) |
| **Quick run command** | `node tests/dashboard-smoke.js` |
| **Full suite command** | `node tests/dashboard-smoke.js && node tests/paper-render-test.js` |
| **Estimated runtime** | ~15 seconds |

---

## Sampling Rate

- **After every task commit:** Run `node tests/dashboard-smoke.js`
- **After every wave merge:** Run `node tests/dashboard-smoke.js && node tests/paper-render-test.js`
- **Phase gate:** Full suite green + visual inspection of test paper screenshot

---

## Phase Requirements -> Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| RENDER-01 | Paper link opens modal with KaTeX math | smoke/e2e | `node tests/paper-render-test.js --test modal-open` | No — Wave 0 |
| RENDER-02 | Theorem environments render with CSS numbering and styling | smoke/e2e | `node tests/paper-render-test.js --test theorem-envs` | No — Wave 0 |
| RENDER-03 | Paper body uses Latin Modern Roman font | smoke/e2e | `node tests/paper-render-test.js --test font-check` | No — Wave 0 |
| RENDER-05 | `$...$` and `$$...$$` delimiters render as KaTeX math | smoke/e2e | `node tests/paper-render-test.js --test math-delimiters` | No — Wave 0 |
| PIPE-02 | `/api/paper?path=...` returns HTML from KV (or 404) | integration | `node tests/paper-render-test.js --test api-endpoint` | No — Wave 0 |

---

## Wave 0 Gaps

- [ ] `tests/paper-render-test.js` — Puppeteer test: populates test paper in KV, opens modal, screenshots, asserts `.paper-body` exists, `.thm-theorem` has italic text, `.thm-proof` has QED tombstone, `.katex` elements present, `#paper-modal` visible, font-family includes "Latin Modern", theorem numbering sequential
- [ ] `tests/test-paper.html` — Static test paper HTML with theorem/definition/proof environments and inline/display math

---

## Success Criteria Mapping

| Success Criterion | Test | Automated? |
|-------------------|------|-----------|
| Paper link opens modal with inline/display KaTeX | paper-render-test.js modal-open | Yes |
| Theorem/Definition/Lemma/Proof CSS with numbering and QED | paper-render-test.js theorem-envs | Yes |
| Latin Modern Roman body text | paper-render-test.js font-check | Yes |
| /api/paper endpoint serves HTML from KV | paper-render-test.js api-endpoint | Yes |
| DOMPurify before KaTeX auto-render | Code inspection (ordering in openPaper) | Manual |
