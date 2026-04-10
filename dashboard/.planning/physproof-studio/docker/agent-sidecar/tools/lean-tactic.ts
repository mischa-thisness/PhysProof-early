/**
 * MCP Tool: lean_tactic_search
 *
 * Forwards tactic search requests to the Axum server, which proxies them
 * to the Lean4 LSP. Supports tactics like exact?, apply?, simp?, etc.
 */

/**
 * Search for applicable tactics at a file/line position.
 */
export async function handleLeanTactic(
  file: string,
  line: number,
  tactic: string,
  axumUrl: string,
): Promise<{ suggestions: string[]; error?: string }> {
  if (!file || typeof file !== "string") {
    throw new Error("file is required and must be a string");
  }
  if (typeof line !== "number" || line < 1) {
    throw new Error("line must be a positive number");
  }
  if (!tactic || typeof tactic !== "string") {
    throw new Error("tactic is required and must be a string");
  }

  const resp = await fetch(`${axumUrl}/api/agent/tactic`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ file, line, tactic }),
  });

  if (!resp.ok) {
    const text = await resp.text();
    throw new Error(`Tactic search failed (${resp.status}): ${text}`);
  }

  return (await resp.json()) as { suggestions: string[]; error?: string };
}
