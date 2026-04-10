/**
 * PhysProof Agent SDK Sidecar
 *
 * Express server that wraps the Claude Agent SDK, exposing REST+SSE endpoints
 * for theorem proving, explanation, and decomposition. Registers custom MCP
 * tools for PhysProof-specific capabilities (sorry dossier, Lean tactics,
 * file editing, diagnostics, attempt recording).
 *
 * Per D-01: Replaces legacy agent-os@0.1.1 with @anthropic-ai/claude-agent-sdk@0.2.101.
 */

import express from "express";
import { query } from "@anthropic-ai/claude-agent-sdk";
import { buildSorryPrompt, buildExplainPrompt, buildDecomposePrompt } from "./prompts.js";

const app = express();
app.use(express.json());

const PORT = parseInt(process.env.AGENT_SIDECAR_PORT || "8082", 10);
const AXUM_URL = process.env.AXUM_URL || "http://studio:8080";

// MCP server configuration for PhysProof tools
const MCP_SERVER_CONFIG = {
  physproof: {
    command: "node",
    args: ["dist/tools/physproof-mcp-server.js"],
    env: { AXUM_URL },
  },
};

// Allowed MCP tools (prefixed per Agent SDK convention)
const ALLOWED_TOOLS = [
  "mcp__physproof__get_sorry_dossier",
  "mcp__physproof__lean_tactic_search",
  "mcp__physproof__lean_edit_file",
  "mcp__physproof__lean_check_diagnostics",
  "mcp__physproof__record_attempt",
];

/**
 * Sanitize error messages to prevent API key leakage (T-07-01).
 * Strips any string that looks like an env var value.
 */
function sanitizeError(message: string): string {
  let sanitized = message;
  // Redact all env var values from error messages to prevent key leakage.
  // Iterates all env vars rather than naming sensitive ones explicitly.
  for (const [, value] of Object.entries(process.env)) {
    if (value && value.length > 8) {
      sanitized = sanitized.split(value).join("[REDACTED]");
    }
  }
  // Redact anything that looks like an API key pattern (sk-ant-...)
  sanitized = sanitized.replace(/sk-ant-[a-zA-Z0-9_-]+/g, "[REDACTED]");
  return sanitized;
}

/**
 * Set up SSE headers on a response.
 */
function setupSSE(res: express.Response): void {
  res.setHeader("Content-Type", "text/event-stream");
  res.setHeader("Cache-Control", "no-cache");
  res.setHeader("Connection", "keep-alive");
  res.flushHeaders();
}

/**
 * Write an SSE event to the response.
 */
function writeSSE(res: express.Response, data: unknown): void {
  res.write(`data: ${JSON.stringify(data)}\n\n`);
}

// ===// Health check endpoint
app.get("/health", (_req, res) => {
  res.json({
    status: "ready",
    sdk: "@anthropic-ai/claude-agent-sdk",
    version: "0.2.101",
  });
});

// ===// POST /api/agent/prove -- Start a proof attempt via Agent SDK
app.post("/api/agent/prove", async (req, res) => {
  const { sorry_name, dossier, max_retries = 3 } = req.body;

  if (!sorry_name || typeof sorry_name !== "string") {
    res.status(400).json({ error: "sorry_name is required" });
    return;
  }

  setupSSE(res);

  // 5-minute timeout for SSE connections (T-07-04)
  req.setTimeout(5 * 60 * 1000);

  try {
    const systemPrompt = buildSorryPrompt(sorry_name, dossier);
    const maxTurns = max_retries * 5;

    for await (const message of query({
      prompt: systemPrompt,
      options: {
        maxTurns,
        allowedTools: ALLOWED_TOOLS,
        mcpServers: MCP_SERVER_CONFIG,
      },
    })) {
      writeSSE(res, message);
    }

    writeSSE(res, "[DONE]");
  } catch (err: unknown) {
    const errMsg = err instanceof Error ? err.message : String(err);
    writeSSE(res, { type: "error", message: sanitizeError(errMsg) });
  } finally {
    res.end();
  }
});

// ===// POST /api/agent/explain -- Explain a theorem in natural language
app.post("/api/agent/explain", async (req, res) => {
  const { sorry_name, dossier } = req.body;

  if (!sorry_name || typeof sorry_name !== "string") {
    res.status(400).json({ error: "sorry_name is required" });
    return;
  }

  setupSSE(res);
  req.setTimeout(2 * 60 * 1000);

  try {
    const prompt = buildExplainPrompt(sorry_name, dossier);

    for await (const message of query({
      prompt,
      options: {
        maxTurns: 1,
        allowedTools: [],
        mcpServers: {},
      },
    })) {
      writeSSE(res, message);
    }

    writeSSE(res, "[DONE]");
  } catch (err: unknown) {
    const errMsg = err instanceof Error ? err.message : String(err);
    writeSSE(res, { type: "error", message: sanitizeError(errMsg) });
  } finally {
    res.end();
  }
});

// ===// POST /api/agent/decompose -- Break a sorry into sub-lemmas
app.post("/api/agent/decompose", async (req, res) => {
  const { sorry_name, dossier } = req.body;

  if (!sorry_name || typeof sorry_name !== "string") {
    res.status(400).json({ error: "sorry_name is required" });
    return;
  }

  setupSSE(res);
  req.setTimeout(3 * 60 * 1000);

  try {
    const prompt = buildDecomposePrompt(sorry_name, dossier);

    for await (const message of query({
      prompt,
      options: {
        maxTurns: 10,
        allowedTools: [
          "mcp__physproof__get_sorry_dossier",
          "mcp__physproof__lean_check_diagnostics",
        ],
        mcpServers: MCP_SERVER_CONFIG,
      },
    })) {
      writeSSE(res, message);
    }

    writeSSE(res, "[DONE]");
  } catch (err: unknown) {
    const errMsg = err instanceof Error ? err.message : String(err);
    writeSSE(res, { type: "error", message: sanitizeError(errMsg) });
  } finally {
    res.end();
  }
});

app.listen(PORT, () => {
  console.log(`PhysProof Agent Sidecar listening on port ${PORT}`);
  console.log(`AXUM_URL: ${AXUM_URL}`);
  console.log(`SDK: @anthropic-ai/claude-agent-sdk@0.2.101`);
});
