/**
 * MCP Tool: record_attempt
 *
 * Records a proof attempt in the sorry-db via the Axum server.
 * Per D-09: integrates with attempt-log infrastructure, writing in the
 * same format as scripts/attempt-log.py.
 */

/**
 * Record a proof attempt for a sorry.
 */
export async function handleRecordAttempt(
  sorryName: string,
  session: number,
  strategy: string,
  result: "fail" | "partial" | "success",
  reason: string,
  axumUrl: string,
): Promise<{ success: boolean; message: string }> {
  if (!sorryName || typeof sorryName !== "string") {
    throw new Error("sorry_name is required");
  }
  if (typeof session !== "number" || session < 1) {
    throw new Error("session must be a positive number");
  }
  if (!strategy || typeof strategy !== "string") {
    throw new Error("strategy is required");
  }
  if (!["fail", "partial", "success"].includes(result)) {
    throw new Error("result must be 'fail', 'partial', or 'success'");
  }
  if (!reason || typeof reason !== "string") {
    throw new Error("reason is required");
  }

  const resp = await fetch(`${axumUrl}/api/agent/record-attempt`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      sorry_name: sorryName,
      session,
      strategy,
      result,
      reason,
      source: "agent-sdk",
      timestamp: new Date().toISOString(),
    }),
  });

  if (!resp.ok) {
    const text = await resp.text();
    throw new Error(`Record attempt failed (${resp.status}): ${text}`);
  }

  return (await resp.json()) as { success: boolean; message: string };
}
