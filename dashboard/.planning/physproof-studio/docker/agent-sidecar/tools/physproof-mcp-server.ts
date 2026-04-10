/**
 * PhysProof MCP Server
 *
 * Registers 5 custom tools for the Agent SDK:
 * 1. get_sorry_dossier  -- Fetch full sorry context from sorry-db + contagion-db
 * 2. lean_tactic_search -- Search for applicable tactics at a file/line position
 * 3. lean_edit_file     -- Edit a Lean4 source file at a specific line
 * 4. lean_check_diagnostics -- Get LSP diagnostics for a file
 * 5. record_attempt     -- Record a proof attempt to sorry-db
 *
 * Runs as a subprocess spawned by the Agent SDK. Communicates via stdin/stdout
 * using the MCP protocol.
 */

import { handleSorryDossier } from "./sorry-dossier.js";
import { handleLeanTactic } from "./lean-tactic.js";
import { handleLeanEdit } from "./lean-edit.js";
import { handleLeanDiagnostics } from "./lean-diagnostics.js";
import { handleRecordAttempt } from "./record-attempt.js";

const AXUM_URL = process.env.AXUM_URL || "http://studio:8080";

/** Validate sorry_name to prevent injection (T-07-02) */
function validateSorryName(name: unknown): string {
  if (typeof name !== "string" || !/^[a-zA-Z0-9_.]+$/.test(name)) {
    throw new Error("Invalid sorry_name: must match /^[a-zA-Z0-9_.]+$/");
  }
  return name;
}

/** Tool definitions for MCP registration */
const TOOLS = [
  {
    name: "get_sorry_dossier",
    description:
      "Fetch the complete sorry dossier for a given sorry name. Returns file location, " +
      "status, difficulty, blocker classification, attempt history, contagion data, " +
      "known dead-end strategies, and dependency chain. Always call this first before " +
      "attempting a proof.",
    inputSchema: {
      type: "object" as const,
      properties: {
        sorry_name: {
          type: "string",
          description: "The sorry name (e.g., 'massGap_positive' or 'spectralMeasure_unique')",
        },
      },
      required: ["sorry_name"],
    },
  },
  {
    name: "lean_tactic_search",
    description:
      "Search for applicable Lean4 tactics at a specific file and line position. " +
      "Returns suggestions from the Lean4 LSP (like exact?, apply?, simp?).",
    inputSchema: {
      type: "object" as const,
      properties: {
        file: {
          type: "string",
          description: "Path to the Lean4 file (relative to /repo/)",
        },
        line: {
          type: "number",
          description: "Line number in the file",
        },
        tactic: {
          type: "string",
          description: "Tactic to try (e.g., 'exact?', 'apply?', 'simp?')",
        },
      },
      required: ["file", "line", "tactic"],
    },
  },
  {
    name: "lean_edit_file",
    description:
      "Edit a Lean4 source file by replacing content at a specific line. " +
      "The file must be within the /repo/ directory. After editing, use " +
      "lean_check_diagnostics to verify the change compiled correctly.",
    inputSchema: {
      type: "object" as const,
      properties: {
        file: {
          type: "string",
          description: "Path to the Lean4 file (must start with /repo/)",
        },
        line: {
          type: "number",
          description: "Line number to edit at",
        },
        content: {
          type: "string",
          description: "New content to write at the specified line",
        },
      },
      required: ["file", "line", "content"],
    },
  },
  {
    name: "lean_check_diagnostics",
    description:
      "Get LSP diagnostics (errors, warnings, info) for a Lean4 file. " +
      "Use after editing to check if the file compiles. Returns an array " +
      "of diagnostic objects with severity, line, and message.",
    inputSchema: {
      type: "object" as const,
      properties: {
        file: {
          type: "string",
          description: "Path to the Lean4 file to check",
        },
      },
      required: ["file"],
    },
  },
  {
    name: "record_attempt",
    description:
      "Record a proof attempt in the sorry-db. Call this after each attempt " +
      "(whether it succeeded, failed, or was partial) to maintain the " +
      "institutional memory. Uses the same format as attempt-log.py.",
    inputSchema: {
      type: "object" as const,
      properties: {
        sorry_name: {
          type: "string",
          description: "The sorry name this attempt is for",
        },
        session: {
          type: "number",
          description: "Session number",
        },
        strategy: {
          type: "string",
          description: "Description of the proof strategy attempted",
        },
        result: {
          type: "string",
          enum: ["fail", "partial", "success"],
          description: "Outcome of the attempt",
        },
        reason: {
          type: "string",
          description: "Explanation of why the attempt succeeded or failed",
        },
      },
      required: ["sorry_name", "session", "strategy", "result", "reason"],
    },
  },
];

/**
 * MCP protocol message handler.
 * Reads JSON-RPC messages from stdin, dispatches to tool handlers,
 * writes responses to stdout.
 */
async function handleMessage(message: {
  jsonrpc: string;
  id: number | string;
  method: string;
  params?: Record<string, unknown>;
}): Promise<unknown> {
  const { method, params } = message;

  switch (method) {
    case "initialize":
      return {
        protocolVersion: "2024-11-05",
        capabilities: { tools: {} },
        serverInfo: {
          name: "physproof-mcp-server",
          version: "1.0.0",
        },
      };

    case "tools/list":
      return { tools: TOOLS };

    case "tools/call": {
      const toolName = (params as { name: string })?.name;
      const args = (params as { arguments: Record<string, unknown> })?.arguments || {};

      switch (toolName) {
        case "get_sorry_dossier": {
          const name = validateSorryName(args.sorry_name);
          const result = await handleSorryDossier(name, AXUM_URL);
          return { content: [{ type: "text", text: JSON.stringify(result, null, 2) }] };
        }

        case "lean_tactic_search": {
          const result = await handleLeanTactic(
            args.file as string,
            args.line as number,
            args.tactic as string,
            AXUM_URL,
          );
          return { content: [{ type: "text", text: JSON.stringify(result, null, 2) }] };
        }

        case "lean_edit_file": {
          const result = await handleLeanEdit(
            args.file as string,
            args.line as number,
            args.content as string,
            AXUM_URL,
          );
          return { content: [{ type: "text", text: JSON.stringify(result, null, 2) }] };
        }

        case "lean_check_diagnostics": {
          const result = await handleLeanDiagnostics(args.file as string, AXUM_URL);
          return { content: [{ type: "text", text: JSON.stringify(result, null, 2) }] };
        }

        case "record_attempt": {
          const name = validateSorryName(args.sorry_name);
          const result = await handleRecordAttempt(
            name,
            args.session as number,
            args.strategy as string,
            args.result as "fail" | "partial" | "success",
            args.reason as string,
            AXUM_URL,
          );
          return { content: [{ type: "text", text: JSON.stringify(result, null, 2) }] };
        }

        default:
          throw new Error(`Unknown tool: ${toolName}`);
      }
    }

    default:
      throw new Error(`Unknown method: ${method}`);
  }
}

// ===// Main: read JSON-RPC messages from stdin, write responses to stdout
let buffer = "";

process.stdin.setEncoding("utf-8");
process.stdin.on("data", async (chunk: string) => {
  buffer += chunk;

  // Process complete messages (delimited by newlines)
  const lines = buffer.split("\n");
  buffer = lines.pop() || "";

  for (const line of lines) {
    if (!line.trim()) continue;

    try {
      const message = JSON.parse(line);
      const result = await handleMessage(message);

      const response = {
        jsonrpc: "2.0",
        id: message.id,
        result,
      };
      process.stdout.write(JSON.stringify(response) + "\n");
    } catch (err: unknown) {
      const errMsg = err instanceof Error ? err.message : String(err);
      const errorResponse = {
        jsonrpc: "2.0",
        id: null,
        error: {
          code: -32603,
          message: errMsg,
        },
      };
      process.stdout.write(JSON.stringify(errorResponse) + "\n");
    }
  }
});

process.stderr.write("PhysProof MCP server started\n");
