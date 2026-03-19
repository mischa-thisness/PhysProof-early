// PhysProof Dashboard — Cloudflare Worker entry point
// Modular ES build: source files in src/, bundled to dist/index.js by esbuild
import { handleApiRequest } from './api/routes.js';
import { buildSpaHtml } from './html/shell.js';
import { PRIVACY_HTML } from './html/privacy.js';
import { corsHeaders } from './api/cors.js';

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    if (request.method === "OPTIONS") {
      return new Response(null, { headers: corsHeaders });
    }

    try {
      // API routes + RSS feed
      if (path.startsWith('/api/') || path === '/feed.xml') {
        return handleApiRequest(request, env, path, url);
      }

      // Privacy policy (standalone page)
      if (path === "/privacy") {
        return new Response(PRIVACY_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
      }

      // SPA — serve for all dashboard routes
      if (path === "/" || path === "/index.html" || path === "/live" || path === "/learn") {
        return new Response(buildSpaHtml(), { headers: { "Content-Type": "text/html; charset=utf-8" } });
      }

      return new Response("Not found", { status: 404, headers: corsHeaders });
    } catch (err) {
      const status = err instanceof SyntaxError ? 400 : 500;
      const message = err instanceof SyntaxError ? "Invalid JSON" : "Internal server error";
      return Response.json({ error: message }, { status, headers: corsHeaders });
    }
  }
};
