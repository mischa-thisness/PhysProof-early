/**
 * MCP Tool: lean_edit_file
 *
 * Edits a Lean4 source file at a specific line via the Axum server.
 * Includes path traversal protection per T-07-03: validates file path
 * starts with /repo/ and rejects paths containing "..".
 */

import * as path from "node:path";

/**
 * Validate that a file path is safe (T-07-03: path traversal protection).
 * The file must resolve to within /repo/ after canonicalization.
 */
function validateFilePath(file: string): string {
  if (!file || typeof file !== "string") {
    throw new Error("file is required and must be a string");
  }

  // Must start with /repo/
  if (!file.startsWith("/repo/")) {
    throw new Error("File path must start with /repo/ for security");
  }

  // Reject any ".." path components
  if (file.includes("..")) {
    throw new Error("File path must not contain '..' components");
  }

  // Canonicalize and verify it still resolves within /repo/
  const resolved = path.resolve(file);
  if (!resolved.startsWith("/repo/")) {
    throw new Error("Resolved file path escapes /repo/ directory");
  }

  return resolved;
}

/**
 * Edit a Lean4 file at a specific line.
 */
export async function handleLeanEdit(
  file: string,
  line: number,
  content: string,
  axumUrl: string,
): Promise<{ success: boolean; message: string }> {
  const validatedPath = validateFilePath(file);

  if (typeof line !== "number" || line < 1) {
    throw new Error("line must be a positive number");
  }
  if (typeof content !== "string") {
    throw new Error("content must be a string");
  }

  const resp = await fetch(`${axumUrl}/api/agent/edit`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ file: validatedPath, line, content }),
  });

  if (!resp.ok) {
    const text = await resp.text();
    throw new Error(`File edit failed (${resp.status}): ${text}`);
  }

  return (await resp.json()) as { success: boolean; message: string };
}
