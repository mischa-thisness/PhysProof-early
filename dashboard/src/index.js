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

      // OG image for social media previews
      if (path === "/og-image.png") {
        var ogSvg = '<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630" viewBox="0 0 1200 630">'
          + '<rect width="1200" height="630" fill="#0a0a0f"/>'
          + '<g transform="translate(480, 140) scale(2.4)">'
          + '<path d="M 20 18 V 60 A 30 30 0 0 0 80 60 V 22" fill="none" stroke="white" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>'
          + '<line x1="20" y1="40" x2="40" y2="40" stroke="white" stroke-width="5" stroke-linecap="round"/>'
          + '<line x1="60" y1="40" x2="80" y2="40" stroke="white" stroke-width="5" stroke-linecap="round"/>'
          + '<circle cx="20" cy="11" r="9" fill="white"/>'
          + '<circle cx="80" cy="11" r="9" fill="none" stroke="white" stroke-width="4"/>'
          + '</g>'
          + '<text x="600" y="460" text-anchor="middle" fill="white" font-family="monospace" font-size="48" font-weight="bold">PhysProof</text>'
          + '<text x="600" y="510" text-anchor="middle" fill="#a0a0a0" font-family="monospace" font-size="24">Formal Physics in Lean4</text>'
          + '<text x="600" y="560" text-anchor="middle" fill="#e5a624" font-family="monospace" font-size="20">Yang-Mills Mass Gap from First Principles</text>'
          + '</svg>';
        return new Response(ogSvg, {
          headers: {
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=86400"
          }
        });
      }

      // Privacy policy (standalone page)
      if (path === "/privacy") {
        return new Response(PRIVACY_HTML, { headers: { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-cache" } });
      }

      // SPA — serve for all dashboard routes
      if (path === "/" || path === "/index.html" || path === "/live" || path === "/learn") {
        var ogDesc = 'Formalizing Yang-Mills from first principles in Lean4.';
        try {
          var state = await env.PHYSPROOF.get("current-state", "json");
          var stats = state && state.sorry_db && state.sorry_db.stats ? state.sorry_db.stats : {};
          var done = typeof stats.done === 'number' ? stats.done : 0;
          var open = typeof stats.total === 'number' ? stats.total : 0;
          if (done > 0 || open > 0) {
            ogDesc = done + ' proofs done, ' + open + ' open \u2014 Formalizing Yang-Mills from first principles.';
          }
        } catch (e) { /* Use default description if KV read fails */ }
        return new Response(buildSpaHtml({ ogDescription: ogDesc }), {
          headers: {
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "no-cache"
          }
        });
      }

      return new Response("Not found", { status: 404, headers: corsHeaders });
    } catch (err) {
      const status = err instanceof SyntaxError ? 400 : 500;
      const message = err instanceof SyntaxError ? "Invalid JSON" : "Internal server error";
      return Response.json({ error: message }, { status, headers: corsHeaders });
    }
  }
};
