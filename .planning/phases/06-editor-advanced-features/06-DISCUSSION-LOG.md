# Phase 6: Editor Advanced Features - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md -- this log preserves the alternatives considered.

**Date:** 2026-04-09
**Phase:** 06-editor-advanced-features
**Areas discussed:** Tactic Discovery UX, Verification Protocol, VS Code Deep-linking, Panel Placement

---

## Tactic Discovery UX

### Invocation Method

| Option | Description | Selected |
|--------|-------------|----------|
| Inline cursor action | Right-click or lightbulb at cursor, results in dropdown | |
| Buttons in InfoView | exact?/apply?/rw? buttons next to goal state | |
| Dedicated sidebar panel | Tactic Finder panel in left sidebar | |
| You decide | Claude picks based on lean4monaco capabilities | ✓ |

**User's choice:** Claude's discretion
**Notes:** User deferred to Claude to pick the best integration point based on lean4monaco capabilities.

### Insertion Behavior

| Option | Description | Selected |
|--------|-------------|----------|
| One-click insert | Clicking result immediately inserts at cursor | |
| Preview then insert | Click shows proof state preview, confirm button inserts | ✓ |
| You decide | Claude picks simplest approach | |

**User's choice:** Preview then insert
**Notes:** User wants to see what the proof state becomes before committing to insertion.

---

## Verification Protocol

### Presentation Style

| Option | Description | Selected |
|--------|-------------|----------|
| Wizard (step-by-step) | Linear flow, run each check in sequence, stop on failure | |
| All-at-once dashboard | Run all 4 checks in parallel, show scorecard | ✓ |
| You decide | Claude picks | |

**User's choice:** All-at-once dashboard
**Notes:** All 4 checks run in parallel with pass/fail scorecard display.

### Trigger Mechanism

| Option | Description | Selected |
|--------|-------------|----------|
| Right-click context menu | 'Verify Statement' in editor right-click | |
| Button on sorry markers | Verify icon in gutter next to each sorry | |
| Panel action | Select statement, click Verify in dedicated panel | ✓ |
| You decide | Claude picks | |

**User's choice:** Panel action
**Notes:** Dedicated verification panel in sidebar where user triggers checks.

---

## VS Code Deep-linking

### URI Scheme

| Option | Description | Selected |
|--------|-------------|----------|
| vscode:// URI scheme | Standard protocol handler, fails silently without VS Code | |
| Copy command | Copy `code --goto file:line` to clipboard | |
| Both | Primary: vscode:// link. Fallback: copy-to-clipboard command | ✓ |

**User's choice:** Both (primary vscode://, fallback copy command)
**Notes:** Dual approach for maximum compatibility.

### Link Placement

| Option | Description | Selected |
|--------|-------------|----------|
| Editor gutter icon | Small VS Code icon in margin on theorem/def lines | ✓ |
| Right-click menu only | No visible icon, menu option only | |
| Header bar button | Single button in editor toolbar for current file | |
| You decide | Claude picks least intrusive option | |

**User's choice:** Editor gutter icon
**Notes:** Icon on every theorem/def line in the editor gutter margin.

---

## Panel Placement

| Option | Description | Selected |
|--------|-------------|----------|
| Tabs in right panel | New tabs alongside InfoView: Goals, Tactics, Verify | |
| Sections within InfoView | Collapsible sections below goal state | |
| Sidebar sections | Collapsible sections below file tree in left sidebar | ✓ |
| You decide | Claude picks | |

**User's choice:** Sidebar sections
**Notes:** Tactic Finder and Statement Verifier as collapsible sections in left sidebar, below the file tree. InfoView remains dedicated to goal state.

---

## Claude's Discretion

- Tactic discovery invocation mechanism
- Tactic result formatting and sorting
- Verification protocol implementation details
- Gutter icon design and hover behavior
- Sidebar section expand/collapse state persistence
- Loading states and error handling

## Deferred Ideas

None -- discussion stayed within phase scope
