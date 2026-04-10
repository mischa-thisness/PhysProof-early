# Phase 7: AI Agent Integration - Context

**Gathered:** 2026-04-10
**Status:** Ready for planning

<domain>
## Phase Boundary

Embedded Claude agent accessible through a chat panel in Studio. Users can prove sorrys (with configurable auto-retry), explain theorems with LaTeX math, decompose subgoals into sub-lemmas, and build a persistent strategy library. Agent runs as an Agent OS sidecar in Docker Compose, communicating with Studio's Axum server.

</domain>

<decisions>
## Implementation Decisions

### Agent Runtime (AGENT-01)
- **D-01:** Agent OS sidecar in Docker Compose, as originally architected. Agent OS manages sessions, tool routing, and agent lifecycle.
- **D-02:** Communication between Axum server and Agent OS is Claude's discretion — pick whatever Agent OS supports best (REST+SSE or WebSocket bridge to existing ws infrastructure).

### Chat Panel UX (AGENT-01, AGENT-04)
- **D-03:** Chat panel lives in the right panel, replacing InfoView when the Agent tab is active. InfoView moves to a tab or overlay within the right panel so proof goal state is still accessible.
- **D-04:** Math rendering library is Claude's discretion — pick based on what's already in the project or the lightest option that covers Lean4 math notation.
- **D-05:** Multiple entry points for invoking the agent on a sorry: (a) click sorry in editor + "Attempt Proof" button in agent panel, (b) click sorry in Dashboard sorry table to open agent panel pre-loaded with context, (c) type `/prove <sorry-name>` in chat input. All three entry points must work.

### Proof Attempt Loop (AGENT-02)
- **D-06:** LSP interaction strategy is Claude's discretion — reuse Phase 6 tactic search, direct file-edit, or hybrid approach based on Agent OS capabilities and LSP constraints.
- **D-07:** Configurable retry limit for failed proof attempts. Default 3 retries. Agent auto-retries with refinement up to the limit, then reports failure with analysis. User can override mid-attempt.

### Context Injection (AGENT-03)
- **D-08:** Full automatic context injection. Agent always receives the complete sorry dossier: attempt history, all failed strategies, full dependency chain, contagion graph, blocker classification, difficulty rating. No progressive disclosure — send everything.

### Strategy Library (AGENT-06)
- **D-09:** Agent writes failed strategies back to .sorry-db so they persist across sessions and are visible in the dashboard. Integrates with existing attempt-log infrastructure (`python3 scripts/attempt-log.py`).

### Claude's Discretion
- Agent OS ↔ Axum communication protocol (D-02)
- Math rendering library (D-04)
- LSP interaction approach for proof attempts (D-06)
- Chat message formatting and streaming implementation
- Sub-lemma decomposition UI (how decomposed goals are displayed and tracked)
- Explain mode formatting (how theorem explanations are structured)
- Agent OS configuration and session management details

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 Assets (data layer)
- `dashboard/.planning/physproof-studio/src/server/api.rs` — REST API endpoints (extend with agent endpoints)
- `dashboard/.planning/physproof-studio/src/server/ws.rs` — WebSocket broadcast (may extend for agent streaming)
- `dashboard/.planning/physproof-studio/src/data/mod.rs` — Data parsers for sorry-db, contagion-db (agent reads these)

### Phase 5 Assets (LSP)
- `dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs` — LSP proxy (agent may route through this)
- `dashboard/.planning/physproof-studio/src/server/lean_process.rs` — Lean4 process lifecycle and memory watchdog

### Phase 6 Assets (tactic search)
- `dashboard/.planning/physproof-studio/js/editor-island.js` — runTacticSearch, applyTacticSuggestion (agent may reuse)
- `dashboard/.planning/physproof-studio/src/client/components/editor/editor_island.rs` — wasm-bindgen bridge declarations

### Design System
- `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` — Color tokens, spacing, typography
- `.planning/phases/06-editor-advanced-features/06-UI-SPEC.md` — Editor layout patterns

### Project Documentation
- `CLAUDE.md` — Sorry-db format, attempt-log script, proof patterns, statement verification protocol
- `docs/AUDIT-PROTOCOL.md` — Blocker classification system (architectural, circular, false, mathlib-blocked)

### External References
- Agent OS documentation (https://github.com/anthropics/agent-os) — Agent runtime API
- Anthropic Claude API — Tool use, streaming, context management

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `ws_client.rs` — Client-side WebSocket with message routing; extend with agent message types
- `sorry_table.rs` — Sorry table component with click handlers; wire to agent panel
- `attempt_history.rs` — Attempt history display; agent reads same data
- `store.rs` — Signal wrapper pattern; add agent state signals (AgentStatus, ChatMessages, CurrentSorry)
- `editor-island.js` — runTacticSearch for tactic execution; agent may call via tool

### Established Patterns
- JS Island pattern for browser APIs (Monaco, 3D graph) — may need for chat rendering
- Newtype signal wrappers with `provide_context` — follow for agent state
- Tagged WebSocket protocol with message type routing — extend for agent messages
- Collapsible sidebar sections — follow for any agent sidebar elements

### Integration Points
- Right panel: replace InfoView with agent chat when Agent tab active
- Sorry table: add "Attempt with Agent" action on each sorry row
- Editor: connect sorry clicks to agent context loading
- Server: new `/api/agent/*` routes proxying to Agent OS sidecar
- Docker Compose: add Agent OS service alongside Axum + Lean4

</code_context>

<specifics>
## Specific Ideas

- Agent should follow the same statement verification protocol from CLAUDE.md (vacuity, circularity, type constraint, counterexample) before attempting a sorry, to avoid wasting attempts on false/circular statements.
- The sorry dossier sent to the agent should include the blocker classification from .sorry-db — the agent should not attempt a mathlib-blocked sorry and should flag false statements rather than trying to prove them.
- Strategy library writes to .sorry-db using the same format as `python3 scripts/attempt-log.py` so existing tooling (dashboard charts, difficulty calibration) works without changes.
- Streaming responses should show the agent's reasoning process (what tactic it's trying, why, what the error was) so users learn from watching the agent work.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 07-ai-agent-integration*
*Context gathered: 2026-04-10*
