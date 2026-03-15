import { DurableObject } from 'cloudflare:workers';
import type { Env } from '../types';

/**
 * WebSocket room Durable Object using the Hibernatable WebSocket API.
 *
 * Manages all WebSocket connections for the dashboard. Uses hibernation
 * so the DO sleeps when idle, waking only on incoming messages.
 * Auto ping/pong keeps connections alive without waking the DO.
 *
 * Catch-up: When a client reconnects, it sends its lastSeen timestamp
 * and receives all events since then from KV.
 */
export class WebSocketRoom extends DurableObject<Env> {
  constructor(ctx: DurableObjectState, env: Env) {
    super(ctx, env);
    // Auto-respond to ping/pong without waking the DO
    this.ctx.setWebSocketAutoResponse(
      new WebSocketRequestResponsePair('ping', 'pong')
    );
  }

  /**
   * Handle incoming requests: WebSocket upgrades and broadcast POSTs.
   */
  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);

    // Internal broadcast route (called by Worker event handler)
    if (url.pathname === '/broadcast' && request.method === 'POST') {
      const event = await request.json();
      await this.broadcast(event as object);
      return Response.json({ ok: true });
    }

    // WebSocket upgrade
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);

    // Accept via ctx (NOT ws.accept()) to enable hibernation
    this.ctx.acceptWebSocket(server);

    // Attach per-connection metadata
    server.serializeAttachment({
      connectedAt: Date.now(),
      lastSeen: 0,
    });

    return new Response(null, { status: 101, webSocket: client });
  }

  /**
   * Handle incoming WebSocket messages (wakes DO from hibernation).
   */
  async webSocketMessage(ws: WebSocket, message: string | ArrayBuffer): Promise<void> {
    try {
      const msg = JSON.parse(message as string);

      if (msg.type === 'catch-up') {
        const events = await this.getCatchUpEvents(msg.lastSeen);
        ws.send(JSON.stringify({ type: 'catch-up', events }));

        // Update lastSeen
        const attachment = ws.deserializeAttachment() as Record<string, unknown>;
        ws.serializeAttachment({ ...attachment, lastSeen: Date.now() });
      }
    } catch {
      // Ignore malformed messages
    }
  }

  /**
   * Handle WebSocket close.
   */
  async webSocketClose(ws: WebSocket, code: number, reason: string): Promise<void> {
    ws.close(code, reason);
  }

  /**
   * Handle WebSocket error.
   */
  async webSocketError(ws: WebSocket): Promise<void> {
    ws.close(1011, 'error');
  }

  /**
   * Broadcast an event to all connected WebSocket clients.
   * Called from the Worker fetch handler when an event is POSTed.
   */
  async broadcast(event: object): Promise<void> {
    const message = JSON.stringify(event);
    for (const ws of this.ctx.getWebSockets()) {
      try {
        ws.send(message);
      } catch {
        // Client disconnected, skip
      }
    }
  }

  /**
   * Retrieve events from KV that occurred after lastSeen timestamp.
   * Uses cursor-based pagination to handle >1000 keys.
   * Returns at most 500 events.
   */
  private async getCatchUpEvents(lastSeen: number): Promise<object[]> {
    const prefix = 'event:';
    const cutoff = new Date(lastSeen).toISOString();
    const events: object[] = [];
    let cursor: string | undefined;
    const MAX_EVENTS = 500;

    do {
      const listResult = await this.env.PHYSPROOF_GSD.list({
        prefix,
        cursor,
      });

      for (const key of listResult.keys) {
        if (events.length >= MAX_EVENTS) break;

        // Keys are event:{ISO timestamp}-{random}, lexicographic order = chronological
        const keyTimestamp = key.name.slice(prefix.length, prefix.length + 24); // ISO timestamp portion
        if (keyTimestamp > cutoff) {
          const val = await this.env.PHYSPROOF_GSD.get(key.name, 'json');
          if (val) events.push(val as object);
        }
      }

      cursor = listResult.list_complete ? undefined : listResult.cursor;
    } while (cursor && events.length < MAX_EVENTS);

    return events;
  }
}
