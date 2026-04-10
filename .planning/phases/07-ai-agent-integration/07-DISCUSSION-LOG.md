# Phase 7: AI Agent Integration - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-04-10
**Phase:** 07-ai-agent-integration
**Areas discussed:** Agent Runtime, Chat Panel UX, Proof Attempt Loop, Context Injection

---

## Agent Runtime

| Option | Description | Selected |
|--------|-------------|----------|
| Claude API direct | Call Anthropic API from Axum server. Full control, simplest. | |
| Agent OS sidecar | Docker sidecar per original architecture. Agent OS manages sessions. | ✓ |
| Claude Code SDK | Claude Agent SDK for custom agents. Newer, purpose-built. | |
| You decide | Claude picks best approach | |

**User's choice:** Agent OS sidecar
**Notes:** Matches the original Docker Compose architecture from Phase 1.

| Option | Description | Selected |
|--------|-------------|----------|
| REST + SSE | Axum proxies REST to Agent OS, streams via SSE | |
| WebSocket bridge | Extend existing WS with agent message types | |
| You decide | Claude picks based on Agent OS support | ✓ |

**User's choice:** You decide (Claude's discretion)

---

## Chat Panel UX

| Option | Description | Selected |
|--------|-------------|----------|
| Right panel (replace InfoView) | Chat takes over right panel. InfoView to tab/overlay. | ✓ |
| Bottom panel (new) | Collapsible bottom panel below editor | |
| Left sidebar section | Below TacticFinder in sidebar | |
| Dedicated Agent tab | New top-level tab | |

**User's choice:** Right panel (replace InfoView)

| Option | Description | Selected |
|--------|-------------|----------|
| KaTeX inline | Fast, lightweight LaTeX rendering | |
| MathJax | Full MathJax, heavier | |
| You decide | Claude picks best rendering library | ✓ |

**User's choice:** You decide (Claude's discretion)

| Option | Description | Selected |
|--------|-------------|----------|
| Click sorry + agent button | Editor click + agent panel button | |
| Sorry table integration | Dashboard sorry table opens agent | |
| Both + chat command | All above + /prove command | ✓ |
| You decide | Claude picks | |

**User's choice:** All of these options (all three entry points)

---

## Proof Attempt Loop

| Option | Description | Selected |
|--------|-------------|----------|
| Reuse Phase 6 tactic search | Agent calls runTacticSearch | |
| Agent gets own LSP session | Separate LSP for arbitrary Lean4 code | |
| Hybrid | Phase 6 for quick search, direct edit for multi-step | |
| You decide | Claude picks based on Agent OS + LSP constraints | ✓ |

**User's choice:** You decide (Claude's discretion)

| Option | Description | Selected |
|--------|-------------|----------|
| Auto-retry with refinement | Automatic retries based on errors | |
| Report and wait | Conservative, user controls each retry | |
| Configurable | User sets retry limit (default 3) | ✓ |
| You decide | Claude picks | |

**User's choice:** Configurable retry limit (default 3)

---

## Context Injection

| Option | Description | Selected |
|--------|-------------|----------|
| Full automatic | Complete sorry dossier always sent | ✓ |
| Progressive disclosure | Summary first, deeper context on demand | |
| User-curated | User selects context per attempt | |
| You decide | Claude picks | |

**User's choice:** Full automatic

| Option | Description | Selected |
|--------|-------------|----------|
| Persist to sorry-db | Write strategies to .sorry-db | ✓ |
| Separate agent memory | Agent OS maintains own store | |
| Both | sorry-db + Agent OS memory | |
| You decide | Claude picks | |

**User's choice:** Persist to sorry-db

---

## Claude's Discretion

- Agent OS ↔ Axum communication protocol
- Math rendering library
- LSP interaction approach for proof attempts
- Chat message formatting and streaming
- Sub-lemma decomposition UI
- Explain mode formatting

## Deferred Ideas

None
