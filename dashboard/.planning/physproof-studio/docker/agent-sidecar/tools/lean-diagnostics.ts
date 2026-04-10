/**
 * MCP Tool: lean_check_diagnostics
 *
 * Fetches LSP diagnostics (errors, warnings, info) for a Lean4 file
 * via the Axum server. Used after editing to verify compilation status.
 */

/** A single diagnostic from the Lean4 LSP */
interface Diagnostic {
  severity: string;
  line: number;
  column: number;
  message: string;
}

/**
 * Get diagnostics for a Lean4 file.
 */
export async function handleLeanDiagnostics(
  file: string,
  axumUrl: string,
): Promise<{ diagnostics: Diagnostic[]; error?: string }> {
  if (!file || typeof file !== "string") {
    throw new Error("file is required and must be a string");
  }

  const encodedFile = encodeURIComponent(file);
  const resp = await fetch(`${axumUrl}/api/agent/diagnostics?file=${encodedFile}`);

  if (!resp.ok) {
    const text = await resp.text();
    throw new Error(`Diagnostics fetch failed (${resp.status}): ${text}`);
  }

  return (await resp.json()) as { diagnostics: Diagnostic[]; error?: string };
}
