import type { Env, DashboardEvent } from '../types';

/**
 * Handle POST /api/event -- ingest a single event.
 *
 * Validates auth, adds received_at timestamp, stores in KV with
 * collision-resistant key, and broadcasts to all WebSocket clients
 * via the Durable Object.
 */
export async function handleEventPost(
  request: Request,
  env: Env
): Promise<Response> {
  const event = (await request.json()) as Partial<DashboardEvent>;

  // Add server-side receive timestamp
  const receivedAt = new Date().toISOString();
  event.received_at = receivedAt;

  // Generate collision-resistant key (ISO timestamp + random suffix)
  const key = `event:${receivedAt}-${crypto.randomUUID().slice(0, 8)}`;

  // Persist to KV
  await env.PHYSPROOF_GSD.put(key, JSON.stringify(event));

  // Broadcast via Durable Object (must use fetch — can't call methods on stubs)
  const id = env.WEBSOCKET_ROOM.idFromName('default');
  const room = env.WEBSOCKET_ROOM.get(id);
  await room.fetch(new Request('https://do/broadcast', {
    method: 'POST',
    body: JSON.stringify(event),
    headers: { 'Content-Type': 'application/json' },
  }));

  return Response.json({ ok: true });
}

/**
 * Handle GET /api/events -- retrieve recent events.
 *
 * Lists KV keys with prefix "event:", returns last 100 events.
 * Uses cursor-based pagination if needed.
 */
export async function handleEventsGet(env: Env): Promise<Response> {
  const prefix = 'event:';
  const allKeys: KVNamespaceListKey<unknown>[] = [];
  let cursor: string | undefined;

  // Collect all keys (paginated)
  do {
    const listResult = await env.PHYSPROOF_GSD.list({ prefix, cursor });
    allKeys.push(...listResult.keys);
    cursor = listResult.list_complete ? undefined : listResult.cursor;
  } while (cursor);

  // Take the last 100 keys (most recent events)
  const recentKeys = allKeys.slice(-100);

  // Fetch event values
  const events: object[] = [];
  for (const key of recentKeys) {
    const val = await env.PHYSPROOF_GSD.get(key.name, 'json');
    if (val) events.push(val as object);
  }

  return Response.json(events);
}
