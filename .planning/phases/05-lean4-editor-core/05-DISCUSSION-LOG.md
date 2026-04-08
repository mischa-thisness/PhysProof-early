# Phase 5: Lean4 Editor Core - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.

**Date:** 2026-04-08
**Phase:** 05-lean4-editor-core
**Areas discussed:** Editor layout & panels, LSP connection model, File management, InfoView behavior

---

## Editor Layout & Panels

| Option | Selected |
|--------|----------|
| VS Code style (editor main, InfoView right, file tree sidebar) | ✓ |
| Side-by-side split | |

**User's choice:** VS Code style — reuses Phase 1 IDE panels completely.

| Option | Selected |
|--------|----------|
| Click file:line opens editor from graph/sorry | ✓ |
| No cross-navigation | |

**User's choice:** Cross-navigation enabled.

---

## LSP Connection Model

| Option | Selected |
|--------|----------|
| WebSocket proxy through Axum | ✓ |
| Direct LSP in WASM | (initially selected, reconsidered after discussion) |

**Discussion:** User initially chose WASM but reconsidered after learning Lean4 has no WASM build and needs 2-4GB runtime memory. WebSocket proxy is lean4web's proven approach.

| Option | Selected |
|--------|----------|
| Single shared LSP process | ✓ |
| Process per file | |

| Option | Selected |
|--------|----------|
| Memory watchdog (8GB threshold) | ✓ |
| No watchdog (Docker OOM) | |

| Option | Selected |
|--------|----------|
| lean4monaco + monaco-languageclient + @leanprover/infoview | ✓ |
| Custom LSP client | |

---

## File Management

| Option | Selected |
|--------|----------|
| Sidebar file tree + tabs | ✓ |
| Quick-open only | |

| Option | Selected |
|--------|----------|
| Auto-save with 1s debounce | ✓ |
| Manual save (Ctrl+S) | |

---

## InfoView Behavior

| Option | Selected |
|--------|----------|
| Cursor-synced live updates (200ms debounce) | ✓ |
| Manual refresh | |

| Option | Selected |
|--------|----------|
| Plain text with Unicode | ✓ |
| KaTeX rendering | |

---

## Claude's Discretion

- Monaco theme, CDN vs npm, file tree implementation, WebSocket reconnection, tab behavior, InfoView resize, watchdog interval, LSP init sequence

## Deferred Ideas

None
