# Phase 7: AI Agent Integration - Research

**Researched:** 2026-04-10
**Domain:** AI agent runtime (Claude Agent SDK), WebSocket streaming, chat UI, Lean4 LSP tool integration
**Confidence:** MEDIUM

## Summary

Phase 7 integrates an embedded Claude agent into PhysProof Studio that can prove sorrys, explain theorems, decompose subgoals, and learn from past attempts. The core architecture is a Node.js sidecar running the Claude Agent SDK (`@anthropic-ai/claude-agent-sdk`) inside Docker Compose, communicating with the Axum server which bridges to the Leptos browser client via the existing WebSocket infrastructure.

The CONTEXT.md references "Agent OS" as the sidecar runtime. Research reveals that Anthropic renamed the Claude Code SDK to the **Claude Agent SDK** (npm: `@anthropic-ai/claude-agent-sdk` v0.2.101). The Dockerfile.agent in the project already installs `agent-os@0.1.1` -- this needs updating to the current SDK package. The Agent SDK provides built-in tools (Read, Edit, Bash, Grep, Glob), session management with resume/fork, streaming input mode, MCP server integration for custom tools, and hook-based lifecycle customization. This is a stronger foundation than a raw Claude API integration would be.

**Primary recommendation:** Use `@anthropic-ai/claude-agent-sdk` (TypeScript) as the agent sidecar runtime in Docker Compose. Expose a REST+SSE API from the sidecar to Axum. Extend the existing WebSocket protocol with new `agent_*` message types to stream agent responses to the browser. Use KaTeX (v0.16.45) for math rendering in the chat panel. Build custom MCP tools for sorry-db access and Lean4 LSP interaction rather than giving the agent direct filesystem access to project databases.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Agent OS sidecar in Docker Compose, as originally architected. Agent OS manages sessions, tool routing, and agent lifecycle.
- **D-03:** Chat panel lives in the right panel, replacing InfoView when the Agent tab is active. InfoView moves to a tab or overlay within the right panel so proof goal state is still accessible.
- **D-05:** Multiple entry points for invoking the agent on a sorry: (a) click sorry in editor + "Attempt Proof" button in agent panel, (b) click sorry in Dashboard sorry table to open agent panel pre-loaded with context, (c) type `/prove <sorry-name>` in chat input. All three entry points must work.
- **D-07:** Configurable retry limit for failed proof attempts. Default 3 retries. Agent auto-retries with refinement up to the limit, then reports failure with analysis. User can override mid-attempt.
- **D-08:** Full automatic context injection. Agent always receives the complete sorry dossier: attempt history, all failed strategies, full dependency chain, contagion graph, blocker classification, difficulty rating. No progressive disclosure -- send everything.
- **D-09:** Agent writes failed strategies back to .sorry-db so they persist across sessions and are visible in the dashboard. Integrates with existing attempt-log infrastructure (`python3 scripts/attempt-log.py`).

### Claude's Discretion
- Agent OS <-> Axum communication protocol (D-02)
- Math rendering library (D-04)
- LSP interaction approach for proof attempts (D-06)
- Chat message formatting and streaming implementation
- Sub-lemma decomposition UI (how decomposed goals are displayed and tracked)
- Explain mode formatting (how theorem explanations are structured)
- Agent OS configuration and session management details

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| AGENT-01 | Claude runs as embedded agent inside Agent OS, accessible via chat-style UI panel | Agent SDK sidecar in Docker Compose; chat panel in right panel replacing InfoView; Leptos component + JS island for rendering |
| AGENT-02 | Agent can attempt to prove sorrys by proposing tactics, executing against live Lean4 LSP, refining on error feedback | Custom MCP tools: `lean_tactic_search` (reuses Phase 6 runTacticSearch), `lean_edit_file` (writes to file via Axum), `lean_check_diagnostics` (reads LSP markers) |
| AGENT-03 | Agent receives full project context: attempt history, failed strategies, dependency chain, contagion status, blocker classification | Custom MCP tool `get_sorry_dossier` reads from sorry-db/contagion-db and injects into agent prompt as structured context |
| AGENT-04 | Agent can explain theorems and proof strategies in natural language with LaTeX-rendered math | KaTeX v0.16.45 for math rendering; chat message component with markdown + LaTeX block detection |
| AGENT-05 | Agent supports subgoal decomposition: break complex sorry into sub-lemmas, track progress | Agent can create sub-lemma entries in sorry-db; UI shows decomposition tree in chat panel |
| AGENT-06 | Agent maintains strategy library -- records attempts, prevents re-attempting known dead ends | Writes to .sorry-db attempt_history via `record_attempt` MCP tool; reads `--suggest` data at session start |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- **NEVER fake a proof.** Agent must follow the same standard: `sorry` is always the right answer when in doubt. Agent-generated proofs must be verified by the Lean4 LSP before being presented as proved.
- **Statement Verification Protocol:** Agent should run vacuity/circularity/type-constraint/counterexample checks before attempting a sorry (per D-08 context injection includes blocker classification).
- **Blocker Classification:** Agent must respect blocker types -- never attempt a `mathlib-blocked` sorry; flag `false` statements rather than proving them.
- **Sorry Documentation:** Agent writes attempt history using the same format as `scripts/attempt-log.py` (session, strategy, result, reason, timestamp).
- **JavaScript / HTML Editing:** Apostrophe escaping rules (double quotes, never `\u0027`). Comment separator rules (never standalone `// ===...`).
- **Smoke test:** `node tests/dashboard-smoke.js` before and after every dashboard edit.

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `@anthropic-ai/claude-agent-sdk` | 0.2.101 | Agent runtime in Docker sidecar | Official Anthropic SDK; provides agent loop, built-in tools, session management, MCP, streaming. Replaces the legacy `agent-os@0.1.1` in current Dockerfile [VERIFIED: npm registry] |
| `katex` | 0.16.45 | LaTeX math rendering in chat | Fastest math renderer for the web; no dependencies; 100KB gzipped; synchronous rendering [VERIFIED: npm registry] |
| `axum` | 0.8 | Server-side agent proxy routes | Already in project (Phase 1); extends with `/api/agent/*` proxy endpoints [VERIFIED: Cargo.toml] |
| `leptos` | 0.8 | Client-side agent panel component | Already in project (Phase 1); newtype signal pattern for agent state [VERIFIED: Cargo.toml] |

### Supporting

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `marked` or inline parser | latest | Markdown rendering in chat messages | Agent responses contain mixed markdown + LaTeX; need a parser that identifies `$...$` and `$$...$$` blocks [ASSUMED] |
| `web-sys` | 0.3 | SSE/EventSource from browser to proxy | Already in project; may need `EventSource` feature for streaming agent responses [VERIFIED: Cargo.toml] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Claude Agent SDK sidecar | Raw Claude API (messages endpoint) | Would lose built-in tools, session management, MCP integration. Must hand-roll the agent loop. Not worth it. |
| KaTeX | MathJax 3 | MathJax is 5x larger, renders asynchronously, reflows page. KaTeX is purpose-built for fast inline rendering. |
| REST+SSE (sidecar to Axum) | WebSocket (sidecar to Axum) | SSE is simpler for the primary use case (server pushes stream to client). WebSocket adds bidirectional complexity. REST for commands + SSE for streaming is the recommended pattern. |
| Custom MCP tools | Direct filesystem access for agent | Custom tools are safer (no arbitrary file access), provide structured interfaces, and let us control exactly what the agent can read/write. |

**Installation (sidecar):**
```bash
npm install @anthropic-ai/claude-agent-sdk@0.2.101
```

**Installation (client):**
```bash
npm install katex@0.16.45
```

## Architecture Patterns

### Recommended Project Structure

```
src/
  server/
    agent_proxy.rs          # REST+SSE proxy routes to Agent SDK sidecar
  client/
    components/
      agent/
        mod.rs              # Agent module barrel file
        agent_panel.rs      # Main chat panel component (right panel)
        chat_message.rs     # Individual message rendering (markdown + LaTeX)
        sorry_picker.rs     # Sorry selection UI for /prove command
        retry_controls.rs   # Retry limit slider + cancel button
        decomposition.rs    # Sub-lemma decomposition tree display
    store.rs                # + AgentStatus, ChatMessage, AgentSession signals
  data/
    agent_types.rs          # Shared types: AgentMessage, AgentCommand, SorryDossier
docker/
  Dockerfile.agent          # Updated from agent-os to claude-agent-sdk
  agent-sidecar/
    index.ts                # Agent SDK entry point
    tools/                  # Custom MCP tool implementations
      sorry_dossier.ts      # get_sorry_dossier -- reads sorry-db + contagion-db
      lean_tactic.ts        # lean_tactic_search -- wraps Phase 6 tactic search
      lean_edit.ts          # lean_edit_file -- writes Lean4 files via Axum API
      lean_diagnostics.ts   # lean_check_diagnostics -- reads LSP markers
      record_attempt.ts     # record_attempt -- writes to sorry-db attempt history
    package.json
```

### Pattern 1: Agent SDK Sidecar with Custom MCP Tools

**What:** The Agent SDK runs in a Docker container as a Node.js process. It exposes an HTTP API that the Axum server proxies. Custom MCP tools give the agent access to PhysProof-specific capabilities without filesystem access.

**When to use:** This is the primary architecture for the entire phase.

**Example (TypeScript sidecar):**
```typescript
// Source: https://code.claude.com/docs/en/agent-sdk/overview [CITED]
import { query, ClaudeAgentOptions } from "@anthropic-ai/claude-agent-sdk";
import express from "express";

const app = express();

app.post("/api/agent/prove", async (req, res) => {
  const { sorryName, dossier, maxRetries } = req.body;

  // Set SSE headers for streaming
  res.setHeader("Content-Type", "text/event-stream");
  res.setHeader("Cache-Control", "no-cache");
  res.setHeader("Connection", "keep-alive");

  const systemPrompt = buildSorryPrompt(sorryName, dossier);

  for await (const message of query({
    prompt: systemPrompt,
    options: {
      maxTurns: maxRetries * 5, // ~5 tool calls per retry
      allowedTools: [
        "mcp__physproof__get_sorry_dossier",
        "mcp__physproof__lean_tactic_search",
        "mcp__physproof__lean_edit_file",
        "mcp__physproof__lean_check_diagnostics",
        "mcp__physproof__record_attempt",
      ],
      mcpServers: {
        physproof: {
          command: "node",
          args: ["./tools/physproof-mcp-server.js"],
          env: { AXUM_URL: process.env.AXUM_URL || "http://studio:8080" }
        }
      }
    }
  })) {
    // Stream each message as SSE event
    res.write(`data: ${JSON.stringify(message)}\n\n`);
  }

  res.end();
});
```

### Pattern 2: WebSocket Protocol Extension for Agent Messages

**What:** Extend the existing tagged `WsMessage` enum with agent-specific message types. The Axum server receives SSE events from the sidecar and rebroadcasts as WebSocket messages to the browser.

**When to use:** All agent communication to the browser goes through this channel.

**Example (Rust server-side):**
```rust
// Source: existing ws.rs WsMessage pattern [VERIFIED: codebase]
#[derive(Serialize, Debug, Clone)]
#[serde(tag = "type")]
pub enum WsMessage {
    // ... existing variants ...

    /// Agent streaming text chunk.
    #[serde(rename = "agent_text")]
    AgentText {
        session_id: String,
        text: String,
        /// Whether this is a final chunk
        done: bool,
    },
    /// Agent tool call notification (shows what the agent is doing).
    #[serde(rename = "agent_tool_call")]
    AgentToolCall {
        session_id: String,
        tool_name: String,
        tool_input: serde_json::Value,
    },
    /// Agent tool result (shows tool output).
    #[serde(rename = "agent_tool_result")]
    AgentToolResult {
        session_id: String,
        tool_name: String,
        result: serde_json::Value,
    },
    /// Agent session complete (proof attempt finished).
    #[serde(rename = "agent_complete")]
    AgentComplete {
        session_id: String,
        success: bool,
        summary: String,
    },
    /// Agent error.
    #[serde(rename = "agent_error")]
    AgentError {
        session_id: String,
        error: String,
    },
}
```

### Pattern 3: Newtype Signal Wrappers for Agent State

**What:** Follow the established store.rs pattern (Phase 3/4/5/6) for agent reactive state.

**When to use:** All agent UI state.

**Example (Rust client-side):**
```rust
// Source: existing store.rs pattern [VERIFIED: codebase]

/// Agent connection/activity status.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AgentStatus {
    Idle,
    Connecting,
    Thinking,
    UsingTool(/* tool name in separate signal */),
    Complete,
    Error,
}

/// A single chat message in the agent panel.
#[derive(Debug, Clone)]
pub struct ChatMessage {
    pub id: String,
    pub role: ChatRole,       // User | Agent | System | ToolCall | ToolResult
    pub content: String,      // Markdown + LaTeX
    pub timestamp: String,
    pub sorry_name: Option<String>,
}

// Newtype signal wrappers
#[derive(Debug, Clone)]
pub struct AgentStatusSignal(pub RwSignal<AgentStatus>);

#[derive(Debug, Clone)]
pub struct ChatMessagesSignal(pub RwSignal<Vec<ChatMessage>>);

#[derive(Debug, Clone)]
pub struct AgentSessionId(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct AgentTargetSorry(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct AgentRetryLimit(pub RwSignal<u32>);

#[derive(Debug, Clone)]
pub struct AgentCurrentRetry(pub RwSignal<u32>);
```

### Pattern 4: Chat Panel as JS Island with KaTeX

**What:** The chat message rendering uses a JS island pattern (like Monaco editor) because KaTeX runs in the browser and needs DOM access for math rendering. The Leptos component provides the container; JS handles rendering.

**When to use:** For all chat message display.

**Example (JS island):**
```javascript
// Source: KaTeX browser docs [CITED: https://katex.org/docs/browser.html]
import katex from "katex";

// Render a chat message with mixed markdown and LaTeX
export function renderChatMessage(container, content) {
  // Split content into text and math segments
  const segments = splitMathSegments(content);
  container.innerHTML = "";

  for (const seg of segments) {
    if (seg.type === "math_inline") {
      const span = document.createElement("span");
      katex.render(seg.text, span, { throwOnError: false });
      container.appendChild(span);
    } else if (seg.type === "math_block") {
      const div = document.createElement("div");
      div.className = "math-block";
      katex.render(seg.text, div, { throwOnError: false, displayMode: true });
      container.appendChild(div);
    } else {
      // Render markdown to HTML (simple inline parser)
      const div = document.createElement("div");
      div.innerHTML = markdownToHtml(seg.text);
      container.appendChild(div);
    }
  }
}

// Parse $...$ (inline) and $$...$$ (block) math delimiters
function splitMathSegments(text) {
  const segments = [];
  const regex = /(\$\$[\s\S]*?\$\$|\$[^$\n]+?\$)/g;
  let lastIndex = 0;
  let match;

  while ((match = regex.exec(text)) !== null) {
    if (match.index > lastIndex) {
      segments.push({ type: "text", text: text.slice(lastIndex, match.index) });
    }
    const raw = match[1];
    if (raw.startsWith("$$")) {
      segments.push({ type: "math_block", text: raw.slice(2, -2).trim() });
    } else {
      segments.push({ type: "math_inline", text: raw.slice(1, -1) });
    }
    lastIndex = regex.lastIndex;
  }

  if (lastIndex < text.length) {
    segments.push({ type: "text", text: text.slice(lastIndex) });
  }

  return segments;
}
```

### Anti-Patterns to Avoid

- **Giving the agent raw filesystem access to .sorry-db:** The sorry-db is a hand-maintained JSON file used by multiple scripts. The agent should write to it through a controlled MCP tool that validates entries, not via raw `Edit` tool access.
- **Streaming directly from Agent SDK to browser via WebSocket:** The Axum server must be the intermediary. It validates, transforms, and rate-limits messages before sending to clients. Never expose the sidecar directly to the browser.
- **Monolithic agent state signal:** Follow the established newtype wrapper pattern from store.rs. Do NOT put all agent state in a single `RwSignal<AgentState>`.
- **Blocking the Lean4 LSP with agent proof attempts:** Agent tactic execution must be serialized with user editor operations. The single shared LSP process (D-04 from Phase 5) cannot handle concurrent tactic insertions.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Agent loop (tool execution cycle) | Custom tool dispatch + retry logic | `@anthropic-ai/claude-agent-sdk` `query()` | SDK handles the entire agentic loop: tool calls, results, retries, context management, streaming |
| Math rendering | Custom LaTeX parser | `katex` | Thousands of edge cases in TeX parsing; KaTeX handles them all, renders synchronously |
| Session management | Custom conversation state persistence | Agent SDK session management (resume, fork) | SDK writes sessions to disk as JSONL, supports resume by ID, fork for branching |
| Tool permissions | Custom permission checking | Agent SDK `allowedTools` | SDK enforces tool permissions at the runtime level, including MCP tool wildcards |
| Sorry dossier assembly | Manual JSON reading in the agent | Custom MCP tool `get_sorry_dossier` | Structured tool interface is safer than giving agent filesystem access; tool can validate and format data |
| Markdown + LaTeX parsing | regex-only parsing | Dedicated splitter with KaTeX | Edge cases around nested delimiters, escaped `$` signs, code blocks containing `$` |

**Key insight:** The Claude Agent SDK is a full agent runtime, not just an API wrapper. It provides the tool execution loop, session persistence, MCP integration, and streaming that would take weeks to hand-build. The only custom code needed is the MCP tools specific to PhysProof (sorry-db access, LSP tactic execution) and the UI bridge.

## Common Pitfalls

### Pitfall 1: Agent Modifying Files While User is Editing

**What goes wrong:** The agent inserts tactics via the LSP while the user is actively editing the same file. The two sets of edits conflict, corrupting the buffer.
**Why it happens:** The Lean4 LSP process is shared (D-04, Phase 5). File edits from the agent and user are not serialized.
**How to avoid:** Agent proof attempts must acquire a lock on the target file. While the agent is working on a file, the editor shows a read-only banner. User can cancel the attempt to regain editing. Implement a file-level mutex in the Axum server.
**Warning signs:** Garbled editor content, LSP crashes, duplicate tactic insertions.

### Pitfall 2: Agent Attempting Mathlib-Blocked or False Sorrys

**What goes wrong:** The agent spends retries on a sorry that is provably impossible or blocked by missing Mathlib infrastructure.
**Why it happens:** The agent doesn't check the blocker classification before attempting.
**How to avoid:** The `get_sorry_dossier` MCP tool MUST include `blocker_classification` and `tags` fields. The agent system prompt MUST instruct it to refuse `mathlib-blocked` sorrys and flag `false-statement` sorrys. The sidecar should pre-filter these before even sending to Claude.
**Warning signs:** Agent repeatedly fails on the same sorry with "failed to synthesize" or "type mismatch" errors that match known Mathlib gaps.

### Pitfall 3: Stale Dockerfile Using Legacy `agent-os` Package

**What goes wrong:** The current `Dockerfile.agent` installs `agent-os@0.1.1` which is the old package. Build fails or agent doesn't work.
**Why it happens:** The project was planned when the package was called "Agent OS". Anthropic renamed it to Claude Agent SDK.
**How to avoid:** Update `Dockerfile.agent` to install `@anthropic-ai/claude-agent-sdk@0.2.101`. Update `docker-compose.yml` agent service configuration accordingly.
**Warning signs:** `npm ERR! 404 Not Found` during Docker build, or agent sidecar starts but cannot run `query()`.

### Pitfall 4: Streaming Backpressure from Agent to Browser

**What goes wrong:** The agent generates text faster than the browser can render it. WebSocket messages queue up, causing memory growth and eventual disconnect.
**Why it happens:** Claude generates tokens at ~100-200 tokens/second. Each token generates a WebSocket message. Browser rendering (especially with KaTeX math blocks) is slower.
**How to avoid:** Batch agent text chunks on the Axum server side. Accumulate text for 50-100ms before sending a single WebSocket message. This reduces message count by 10-20x while maintaining perceived streaming speed.
**Warning signs:** Browser tab memory growing during long agent responses, WebSocket disconnect during proof attempts.

### Pitfall 5: KaTeX Errors Breaking the Entire Chat

**What goes wrong:** A malformed LaTeX expression from the agent causes KaTeX to throw, breaking the entire chat message rendering.
**Why it happens:** The agent may produce invalid LaTeX (missing braces, unsupported commands).
**How to avoid:** Always pass `{ throwOnError: false }` to `katex.render()`. This renders error messages inline instead of throwing. Additionally, wrap each math segment rendering in a try/catch.
**Warning signs:** Blank chat messages, "KaTeX parse error" in console, entire chat panel going blank.

### Pitfall 6: Agent SDK API Key Exposure

**What goes wrong:** The `ANTHROPIC_API_KEY` environment variable is exposed to the browser or logged.
**Why it happens:** The key lives in the Docker sidecar environment. If error messages or debug logs are forwarded to the browser, the key could leak.
**How to avoid:** The Axum proxy MUST strip all environment variable references from agent error messages. Never forward raw sidecar logs to the browser. The API key must ONLY exist in the Docker sidecar environment, never in the Axum server or browser client.
**Warning signs:** API key appearing in browser dev tools network tab, or in WebSocket messages.

## Code Examples

### Sorry Dossier Assembly (MCP Tool)

```typescript
// Source: sorry-db format from src/data/sorry_db.rs [VERIFIED: codebase]
// Source: attempt-log.py format [VERIFIED: codebase]

interface SorryDossier {
  name: string;
  file: string;
  line: number;
  kind: string;
  status: string;             // "open" | "stuck"
  difficulty: string;         // "trivial" | "easy" | "medium" | "hard" | "research"
  blocker_classification: string | null;  // "architectural" | "circular" | "false" | "mathlib-blocked" | null
  description: string;
  strategy: string;
  sorry_count: number;
  estimated_lines: string;

  // Dependency chain
  blocked_by: string[];
  blocks: string[];

  // Contagion
  contagion_severity: string | null;   // "critical" | "high" | "medium" | "low" | null
  downstream_poisoned: number;

  // Attempt history
  attempt_history: Array<{
    session: number;
    strategy: string;
    result: string;           // "fail" | "partial" | "success"
    reason: string;
    timestamp?: string;
    lines_written?: number;
    key_error?: string;
  }>;

  // Dead-end strategies (from --suggest)
  known_dead_ends: string[];

  // Tags (e.g., "audit:false-statement", "mathlib-blocker")
  tags: string[];
}
```

### Agent System Prompt Template

```typescript
// Source: CLAUDE.md statement verification protocol + blocker classification [VERIFIED: codebase]

function buildSorryPrompt(sorry: string, dossier: SorryDossier): string {
  return `You are a Lean4 proof assistant working on the PhysProof project.

## Target Sorry: ${sorry}

File: ${dossier.file}:${dossier.line}
Type: ${dossier.kind}
Difficulty: ${dossier.difficulty}
Status: ${dossier.status}

## Statement
${dossier.description}

## Current Strategy
${dossier.strategy}

## Blocker Classification
${dossier.blocker_classification || "None -- ready to attempt"}
${dossier.blocker_classification === "mathlib-blocked" ? "STOP: This sorry is blocked by missing Mathlib infrastructure. Do NOT attempt to prove it. Report what Mathlib lemma/instance is needed." : ""}
${dossier.tags.includes("audit:false-statement") ? "WARNING: This statement may be false. Run counterexample search before attempting proof." : ""}

## Attempt History (${dossier.attempt_history.length} prior attempts)
${dossier.attempt_history.map(a =>
  `- Session ${a.session}: ${a.strategy} -> ${a.result}: ${a.reason}`
).join("\n") || "No prior attempts"}

## Known Dead Ends (DO NOT retry these strategies)
${dossier.known_dead_ends.map(s => `- ${s}`).join("\n") || "None"}

## Dependencies
Blocked by: ${dossier.blocked_by.join(", ") || "nothing"}
Blocks: ${dossier.blocks.join(", ") || "nothing"}

## Contagion
${dossier.contagion_severity ? `Severity: ${dossier.contagion_severity} (${dossier.downstream_poisoned} downstream poisoned)` : "Not in contagion chain"}

## Instructions
1. First, verify the statement is correct (vacuity check, type constraints).
2. Review the attempt history and avoid known dead-end strategies.
3. Propose a tactic strategy, then execute it step by step.
4. After each tactic, check LSP diagnostics. If errors, refine.
5. If after ${3} retries you cannot prove it, report:
   - What you tried
   - What went wrong
   - What the likely blocker is
   - Suggested difficulty recalibration
6. NEVER weaken the type signature. NEVER replace sorry with trivial.
   sorry is always the right answer when in doubt.
`;
}
```

### Axum Agent Proxy Route

```rust
// Source: existing api.rs pattern [VERIFIED: codebase]

/// POST /api/agent/prove -- start a proof attempt via the Agent SDK sidecar.
///
/// Accepts: { sorry_name: String, max_retries: u32 }
/// Returns: SSE stream of agent messages (proxied from sidecar).
///
/// The Axum server:
/// 1. Assembles the sorry dossier from ProjectData
/// 2. POSTs to the sidecar at http://agent:8082/api/agent/prove
/// 3. Streams the sidecar SSE response back through WebSocket
async fn start_proof_attempt(
    State(state): State<AppState>,
    Json(request): Json<ProveRequest>,
) -> impl axum::response::IntoResponse {
    // Assemble dossier from shared ProjectData
    let data = state.project_data.read().await;
    let dossier = assemble_sorry_dossier(
        &request.sorry_name,
        data.sorry.as_ref(),
        data.contagion.as_ref(),
    );

    // Forward to sidecar
    let client = reqwest::Client::new();
    let sidecar_url = std::env::var("AGENT_SIDECAR_URL")
        .unwrap_or_else(|_| "http://agent:8082".to_string());

    let resp = client
        .post(format!("{}/api/agent/prove", sidecar_url))
        .json(&serde_json::json!({
            "sorry_name": request.sorry_name,
            "dossier": dossier,
            "max_retries": request.max_retries.unwrap_or(3),
        }))
        .send()
        .await;

    // Stream SSE events from sidecar to WebSocket broadcaster
    // ... (handled by tokio::spawn streaming task)
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `agent-os` npm package | `@anthropic-ai/claude-agent-sdk` | April 2026 | Dockerfile.agent must be updated; API is different [VERIFIED: npm registry + official docs] |
| Raw Claude API tool_use | Agent SDK with built-in tool execution | 2025-2026 | No need to hand-roll the tool execution loop |
| Beta tool streaming header | GA fine-grained tool streaming | March 2026 | No beta headers needed for streaming [CITED: https://platform.claude.com/docs/en/release-notes/overview] |
| Claude Code SDK | Claude Agent SDK (renamed) | April 2026 | Import paths changed; migration guide available [CITED: https://code.claude.com/docs/en/agent-sdk/overview] |

**Deprecated/outdated:**
- `agent-os@0.1.1` in Dockerfile.agent: Must be replaced with `@anthropic-ai/claude-agent-sdk`
- Manual tool execution loops: The Agent SDK `query()` function handles the entire agentic loop

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | A lightweight markdown parser (marked or similar) is needed for chat message rendering alongside KaTeX | Standard Stack | LOW -- could use a simpler inline parser or render markdown server-side |
| A2 | REST+SSE is the best communication protocol between Axum and the Agent SDK sidecar | Architecture Patterns | LOW -- WebSocket would also work; SSE is simpler for the unidirectional streaming case |
| A3 | File-level mutex is sufficient to prevent agent/user edit conflicts | Pitfalls | MEDIUM -- may need more sophisticated conflict resolution if agent works across multiple files simultaneously |
| A4 | Agent SDK v0.2.101 supports custom MCP servers running as stdio subprocess within the sidecar container | Architecture Patterns | HIGH if wrong -- would need to restructure tool delivery. But this is verified from official docs. |
| A5 | The Agent SDK sidecar can run in a Docker container with only Node.js 18+ and network access to api.anthropic.com | Environment | LOW -- verified from official hosting docs |

## Open Questions (RESOLVED)

1. **LSP Contention Between Agent and User**
   - What we know: The Lean4 LSP is a single shared process (Phase 5, D-04). The agent needs to insert tactics and read diagnostics. The user may also be editing.
   - What's unclear: Whether the LSP can handle rapid tactic insertions from the agent without crashing or producing stale diagnostics.
   - Recommendation: Implement a file-level lock. When agent is working on a file, editor shows read-only. User can cancel agent to regain control. Agent edits should use a dedicated scratch file or namespace to avoid corrupting user work.
   - RESOLVED: Plan 07-03 implements file-level lock via AgentFileLocked signal + agent_file_lock WebSocket message. Editor shows read-only when agent holds lock.

2. **Agent SDK API Key Management in Docker**
   - What we know: The Agent SDK requires `ANTHROPIC_API_KEY` environment variable. The sidecar runs in Docker.
   - What's unclear: Whether the user provides their own API key or if the project bundles one.
   - Recommendation: User provides their own API key via `.env` file or Docker environment variable. The sidecar reads it from the environment. No key is bundled in the image or checked into git. Document this in setup instructions.
   - RESOLVED: Plan 07-02 configures ANTHROPIC_API_KEY as Docker environment variable from user .env file. No key bundled. Documented in user_setup frontmatter of Plan 07-02.

3. **Session Persistence Across Docker Restarts**
   - What we know: Agent SDK stores sessions as `.jsonl` files under `~/.claude/projects/`. Docker containers are ephemeral.
   - What's unclear: Whether proof attempt history should persist across container restarts.
   - Recommendation: Mount a Docker volume for `~/.claude/` in the agent sidecar. This preserves sessions across restarts. The sorry-db is the authoritative record (it lives in the project repo), but agent sessions provide useful context for resume.
   - RESOLVED: Plan 07-02 Docker Compose config mounts a named volume for ~/.claude/ in the agent sidecar, preserving sessions across restarts.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Node.js | Agent SDK sidecar | Yes (Docker) | 22 (in Dockerfile) | -- |
| Docker | Container orchestration | Not running | -- | Must start Docker daemon |
| Lean4 | LSP for tactic execution | Yes | 4.29.0-rc6 | -- |
| Cargo/Rust | Axum server compilation | Yes | 1.92.0 | -- |
| npm | Package management | Yes | 11.12.0 | -- |
| ANTHROPIC_API_KEY | Agent SDK authentication | Not checked | -- | User must provide |

**Missing dependencies with no fallback:**
- Docker daemon must be running for the 3-service Docker Compose setup

**Missing dependencies with fallback:**
- None

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Rust `#[cfg(test)]` + Node.js (sidecar) + Puppeteer (E2E) |
| Config file | Cargo.toml `[dev-dependencies]`, package.json `scripts.test` |
| Quick run command | `cargo test --lib --features server` |
| Full suite command | `cargo test --all-features && node tests/dashboard-smoke.js` |

### Phase Requirements -> Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| AGENT-01 | Agent sidecar starts, health check passes | integration | `docker compose up agent && curl http://localhost:8082/health` | No -- Wave 0 |
| AGENT-01 | Chat panel renders in right panel when Agent tab active | smoke | `node tests/dashboard-smoke.js` (extend) | Partial -- needs agent panel check |
| AGENT-02 | Agent proposes tactic, executes against LSP, refines | integration | `cargo test --features server test_agent_proof_attempt` | No -- Wave 0 |
| AGENT-03 | Sorry dossier includes all context fields | unit | `cargo test --features server test_sorry_dossier_assembly` | No -- Wave 0 |
| AGENT-04 | KaTeX renders math in chat messages | smoke | `node tests/dashboard-smoke.js` (extend with math rendering check) | No -- Wave 0 |
| AGENT-05 | Decomposed sub-lemmas appear in chat | manual-only | Manual verification -- decomposition depends on Claude response | N/A |
| AGENT-06 | Failed strategy written to sorry-db | unit | `cargo test --features server test_record_attempt` | No -- Wave 0 |

### Sampling Rate

- **Per task commit:** `cargo test --lib --features server`
- **Per wave merge:** `cargo test --all-features && node tests/dashboard-smoke.js`
- **Phase gate:** Full suite green + manual verification of all 3 entry points (D-05)

### Wave 0 Gaps

- [ ] `tests/agent_proxy_test.rs` -- covers AGENT-01, AGENT-03 (dossier assembly and proxy routes)
- [ ] `tests/agent_integration.rs` -- covers AGENT-02 (proof attempt flow, requires mock sidecar)
- [ ] `docker/agent-sidecar/tests/` -- covers sidecar MCP tools unit tests
- [ ] Extend `tests/dashboard-smoke.js` -- covers AGENT-01 (chat panel), AGENT-04 (math rendering)

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | Yes | API key management -- ANTHROPIC_API_KEY in Docker env only, never in browser |
| V3 Session Management | Yes | Agent SDK session IDs -- opaque, not user-controlled |
| V4 Access Control | Yes | MCP tool allowlist -- agent can ONLY use explicitly allowed tools |
| V5 Input Validation | Yes | Sorry name validation, JSON schema validation on proxy routes |
| V6 Cryptography | No | No crypto operations in this phase |

### Known Threat Patterns for Agent Integration

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| API key leakage via error messages | Information Disclosure | Strip env vars from all error messages forwarded to browser |
| Prompt injection via sorry names | Tampering | Validate sorry names against known sorry-db entries; reject arbitrary strings |
| Agent writing arbitrary files | Elevation of Privilege | Custom MCP tools with explicit file path validation; no raw Edit/Write/Bash tools |
| DoS via infinite agent loops | Denial of Service | `maxTurns` limit on Agent SDK; configurable retry limit (D-07, default 3) |
| Cross-user session access | Information Disclosure | Single-user self-hosted; no multi-tenancy. Session IDs are local filesystem paths. |

## Sources

### Primary (HIGH confidence)
- [Agent SDK Overview](https://code.claude.com/docs/en/agent-sdk/overview) -- SDK architecture, query() API, built-in tools, MCP integration
- [Agent SDK Hosting](https://code.claude.com/docs/en/agent-sdk/hosting) -- Docker deployment, container patterns, system requirements
- [Agent SDK Sessions](https://code.claude.com/docs/en/agent-sdk/sessions) -- Session management, resume, fork
- [Agent SDK Streaming](https://code.claude.com/docs/en/agent-sdk/streaming-vs-single-mode) -- Streaming input mode, message types
- [Agent SDK MCP](https://code.claude.com/docs/en/agent-sdk/mcp) -- Custom MCP tools, tool permissions
- npm registry: `@anthropic-ai/claude-agent-sdk@0.2.101` -- verified version
- npm registry: `katex@0.16.45` -- verified version
- PhysProof codebase: api.rs, ws.rs, store.rs, sorry_db.rs, lsp_proxy.rs, editor-island.js, attempt-log.py, docker-compose.yml, Dockerfile.agent

### Secondary (MEDIUM confidence)
- [KaTeX documentation](https://katex.org/docs/browser.html) -- browser rendering API
- [Anthropic Managed Agents announcement](https://siliconangle.com/2026/04/08/anthropic-launches-claude-managed-agents-speed-ai-agent-development/) -- context on Agent OS -> Agent SDK rename

### Tertiary (LOW confidence)
- None

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- Agent SDK and KaTeX versions verified against npm registry; existing codebase patterns verified
- Architecture: MEDIUM -- Communication patterns (REST+SSE, WS extension) are well-established but untested in this specific combination
- Pitfalls: HIGH -- Based on verified codebase constraints (single LSP process, sorry-db format, existing patterns)

**Research date:** 2026-04-10
**Valid until:** 2026-05-10 (Agent SDK is fast-moving; check for API changes before execution)
