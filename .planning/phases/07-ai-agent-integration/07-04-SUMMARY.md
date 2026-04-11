---
phase: 07-ai-agent-integration
plan: 04
subsystem: ui
tags: [agent, entry-points, decomposition, sorry-picker, layout-wiring]
key_files:
  created:
    - dashboard/.planning/physproof-studio/src/client/components/agent/sorry_picker.rs
    - dashboard/.planning/physproof-studio/src/client/components/agent/decomposition.rs
  modified:
    - dashboard/.planning/physproof-studio/src/client/components/agent/agent_panel.rs
    - dashboard/.planning/physproof-studio/src/client/components/agent/chat_input.rs
    - dashboard/.planning/physproof-studio/src/client/components/agent/mod.rs
    - dashboard/.planning/physproof-studio/src/client/components/dashboard/sorry_table.rs
    - dashboard/.planning/physproof-studio/src/client/components/layout.rs
---

# Plan 07-04 Summary: Entry Points, Decomposition, and Layout Wiring

## What was built
Three sorry entry points (D-05), DecompositionTree for subgoal tracking (AGENT-05), and full layout wiring connecting the Agent tab to all other Studio components.

## Key deliverables
- **SorryPicker** (170 lines) — autocomplete dropdown for `/prove <sorry-name>` command. Reads SorryDb signal, filters on input, auto-submits on selection.
- **DecompositionTree** (163 lines) — recursive tree display of sub-lemma decomposition. Click any sub-lemma to start a new proof attempt.
- **Entry Point A** (editor) — Sorry click sets AgentTargetSorry, "Attempt Proof" button in agent panel triggers proof loop.
- **Entry Point B** (sorry table) — Gear icon (U+2699) on each sorry row, click switches to Agent tab with context pre-loaded.
- **Entry Point C** (chat) — `/prove` prefix triggers SorryPicker autocomplete in ChatInput.
- **Layout wiring** — AgentPanel renders in right panel when Agent tab active. Sub-tabs (Chat/InfoView) preserved.

## Results
- All 12 human verification checklist items approved
- 7 files changed, 588 lines added

## Self-Check: PASSED
- [x] SorryPicker component with autocomplete
- [x] DecompositionTree recursive component
- [x] Entry Point A: editor sorry → agent panel
- [x] Entry Point B: sorry table gear icon → Agent tab
- [x] Entry Point C: /prove autocomplete in chat input
- [x] Layout wiring: AgentPanel in right panel
- [x] Human verification: approved
