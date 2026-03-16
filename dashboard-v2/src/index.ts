/**
 * PhysProof v2 Worker entry point.
 *
 * Routes:
 *   GET  /                 -> SPA HTML page
 *   GET  /ws               -> WebSocket upgrade to Durable Object
 *   POST /api/event        -> Ingest event (authed) -> KV + DO broadcast
 *   GET  /api/events       -> List recent events (public)
 *   GET  /api/state        -> Read sorry-db state (public)
 *   POST /api/state        -> Write sorry-db state (authed)
 *   GET  /api/search?q=... -> Semantic search over Lean codebase (public)
 *   POST /api/search-index -> Rebuild search index (authed)
 */
import type { Env } from './types';
import { handleEventPost, handleEventsGet } from './api/events';
import { handleSearchGet, handleSearchIndexPost } from './api/search';
import { handleStateGet, handleStatePost } from './api/state';
import { SPA_HTML } from './html/spa';

// Re-export the Durable Object class so wrangler can find it
export { WebSocketRoom } from './durable-objects/websocket-room';

/** CORS headers applied to all API responses. */
const CORS_HEADERS: Record<string, string> = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, X-Sync-Key',
};

/**
 * Create a JSON error response with CORS headers.
 */
function errorResponse(message: string, status: number): Response {
  return Response.json({ error: message }, { status, headers: CORS_HEADERS });
}

/**
 * Wrap a Response with CORS headers.
 */
function withCors(response: Response): Response {
  const newHeaders = new Headers(response.headers);
  for (const [key, value] of Object.entries(CORS_HEADERS)) {
    newHeaders.set(key, value);
  }
  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers: newHeaders,
  });
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    try {
      const url = new URL(request.url);
      const path = url.pathname;

      // CORS preflight
      if (request.method === 'OPTIONS') {
        return new Response(null, { headers: CORS_HEADERS });
      }

      /**
       * Auth check for write endpoints.
       * Returns an error Response if unauthorized, or null if OK.
       */
      function requireAuth(): Response | null {
        if (!env.SYNC_KEY) {
          return errorResponse('SYNC_KEY not configured', 500);
        }
        if (request.headers.get('X-Sync-Key') !== env.SYNC_KEY) {
          return errorResponse('unauthorized', 401);
        }
        return null;
      }

      // WebSocket upgrade -> Durable Object
      if (path === '/ws') {
        if (request.headers.get('Upgrade') !== 'websocket') {
          return errorResponse('Expected WebSocket upgrade', 426);
        }
        const id = env.WEBSOCKET_ROOM.idFromName('default');
        const room = env.WEBSOCKET_ROOM.get(id);
        return room.fetch(request);
      }

      // POST /api/event -- ingest event (authed)
      if (path === '/api/event' && request.method === 'POST') {
        const authErr = requireAuth();
        if (authErr) return authErr;
        return withCors(await handleEventPost(request, env));
      }

      // GET /api/events -- list recent events (public)
      if (path === '/api/events' && request.method === 'GET') {
        return withCors(await handleEventsGet(env));
      }

      // GET /api/state -- read sorry-db state (public)
      if (path === '/api/state' && request.method === 'GET') {
        return withCors(await handleStateGet(env));
      }

      // POST /api/state -- write sorry-db state (authed)
      if (path === '/api/state' && request.method === 'POST') {
        const authErr = requireAuth();
        if (authErr) return authErr;
        return withCors(await handleStatePost(request, env));
      }

      // GET /api/search -- semantic search over Lean codebase (public)
      if (path === '/api/search' && request.method === 'GET') {
        return withCors(await handleSearchGet(request, env));
      }

      // POST /api/search-index -- rebuild search index (authed)
      if (path === '/api/search-index' && request.method === 'POST') {
        const authErr = requireAuth();
        if (authErr) return authErr;
        return withCors(await handleSearchIndexPost(request, env));
      }

      // Default: serve SPA
      return new Response(SPA_HTML, {
        headers: { 'Content-Type': 'text/html; charset=utf-8' },
      });
    } catch (err) {
      const message = err instanceof Error ? err.message : 'Internal server error';
      return errorResponse(message, 500);
    }
  },
} satisfies ExportedHandler<Env>;
