// PhysProof Dashboard — Cloudflare Worker entry point
// Modular ES build: source files in src/, bundled to dist/index.js by esbuild
import { handleApiRequest } from './api/routes.js';
import { buildSpaHtml } from './html/shell.js';
import { PRIVACY_HTML } from './html/privacy.js';
import { TEACHING_HTML, TEACHING_SVGS } from './html/teaching.js';
import { GLOSSARY_HTML } from './html/glossary.js';
import { CHSH_HTML } from './html/chsh.js';
import { corsHeaders } from './api/cors.js';
import { FONTS } from './fonts/fonts.js';
import { MASCOT_SVG } from './assets/mascot.js';
import { AWARENESS_PAPER_HTML, AWARENESS_FIGURES } from './assets/awareness-paper.js';
import { IN_VERSE_PAPER_HTML, IN_VERSE_FIGURES } from './assets/in-verse-paper.js';
import { YANG_MILLS_PAPER_HTML, YANG_MILLS_FIGURES } from './assets/yang-mills-paper.js';
import { BOOTSTRAP_PAPER_HTML, BOOTSTRAP_FIGURES } from './assets/bootstrap-paper.js';
import { GUP_PAPER_HTML, GUP_FIGURES } from './assets/gup-paper.js';
import { RIEMANN_PAPER_HTML, RIEMANN_FIGURES } from './assets/riemann-paper.js';
import { SIGNED_RIESZ_PAPER_HTML, SIGNED_RIESZ_FIGURES } from './assets/signed-riesz-paper.js';
import { VALIDATION_AS_PROOF_PAPER_HTML } from './assets/validation-as-proof-paper.js';
import { FIELD_ESSAY_HTML } from './assets/field-essay.js';

function escapeHtml(s) {
  return String(s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}

const securityHeaders = {
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "DENY",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
  "Content-Security-Policy": "default-src 'self'; script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://static.cloudflareinsights.com https://hypothes.is; style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://fonts.cdnfonts.com; font-src 'self' https://fonts.cdnfonts.com https://cdn.jsdelivr.net; img-src 'self' data: https:; frame-src 'self' https://www.youtube.com; frame-ancestors 'none'; object-src 'none'; base-uri 'self'; connect-src 'self' https://hypothes.is https://cloudflareinsights.com https://static.cloudflareinsights.com",
};

function withSecurityHeaders(headers) {
  return { ...headers, ...securityHeaders };
}

// Same-origin variant: lets the dashboard iframe its own pages (e.g. /glossary)
// while still blocking cross-origin clickjacking. Used by routes that the
// shell intentionally embeds via <iframe>.
function withFramableSecurityHeaders(headers) {
  const csp = securityHeaders["Content-Security-Policy"]
    .replace("frame-ancestors 'none'", "frame-ancestors 'self'");
  return {
    ...headers,
    ...securityHeaders,
    "X-Frame-Options": "SAMEORIGIN",
    "Content-Security-Policy": csp,
  };
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    if (request.method === "OPTIONS") {
      return new Response(null, { headers: corsHeaders });
    }

    try {
      // API routes + RSS/ATOM feeds
      if (path.startsWith('/api/') || path === '/feed.xml' || path === '/atom.xml') {
        return handleApiRequest(request, env, path, url);
      }

      // OG image for social media previews (dynamic stats from KV)
      if (path === "/og-image.png") {
        var done = 0, open = 0;
        try {
          var state = await env.PHYSPROOF.get("current-state", "json");
          var stats = state && state.sorry_db && state.sorry_db.stats ? state.sorry_db.stats : {};
          done = typeof stats.done === 'number' ? stats.done : 0;
          open = typeof stats.total === 'number' ? stats.total : 0;
        } catch (e) { /* defaults remain 0 */ }

        var ogSvg = '<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630" viewBox="0 0 1200 630">'
          + '<rect width="1200" height="630" fill="#0a0a0f"/>'
          + '<g transform="translate(200, 160) scale(2.4)">'
          + '<path d="M 20 18 V 60 A 30 30 0 0 0 80 60 V 22" fill="none" stroke="white" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>'
          + '<line x1="20" y1="40" x2="40" y2="40" stroke="white" stroke-width="5" stroke-linecap="round"/>'
          + '<line x1="60" y1="40" x2="80" y2="40" stroke="white" stroke-width="5" stroke-linecap="round"/>'
          + '<circle cx="20" cy="11" r="9" fill="white"/>'
          + '<circle cx="80" cy="11" r="9" fill="none" stroke="white" stroke-width="4"/>'
          + '</g>'
          + '<text x="700" y="260" text-anchor="middle" fill="white" font-family="monospace" font-size="56" font-weight="bold">PhysProof</text>'
          + '<text x="700" y="320" text-anchor="middle" fill="#a0a0a0" font-family="monospace" font-size="26">Formal Physics in Lean4</text>'
          + '<rect x="200" y="460" width="800" height="60" rx="8" fill="#1a1a1a"/>'
          + '<text x="400" y="498" text-anchor="middle" fill="#1D9E75" font-family="monospace" font-size="28" font-weight="bold">' + done + ' proved</text>'
          + '<text x="600" y="498" text-anchor="middle" fill="#555" font-family="monospace" font-size="28">|</text>'
          + '<text x="800" y="498" text-anchor="middle" fill="#BA7517" font-family="monospace" font-size="28" font-weight="bold">' + open + ' open</text>'
          + '</svg>';
        return new Response(ogSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Self-hosted font files
      if (path.startsWith("/fonts/") && path.endsWith(".woff2")) {
        var fontName = path.slice(7); // remove "/fonts/"
        var fontBuf = FONTS[fontName];
        if (fontBuf) {
          return new Response(fontBuf, {
            headers: {
              "Content-Type": "font/woff2",
              "Cache-Control": "public, max-age=31536000, immutable",
              "Access-Control-Allow-Origin": "https://physproof.thisness.us"
            }
          });
        }
      }

      // Mascot SVG (animated fox-hedgehog)
      if (path === "/mascot.svg") {
        return new Response(MASCOT_SVG, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=86400"
          })
        });
      }

      // Privacy policy (standalone page)
      if (path === "/privacy") {
        return new Response(PRIVACY_HTML, { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-cache" }) });
      }

      // Dashboard glossary — explains every stat-pill term the header assumes you know.
      // Deep-linkable (e.g. /glossary#pvm). Mirrors docs/DASHBOARD-GLOSSARY.md.
      // Uses framable headers so the dashboard shell can embed it as an iframe
      // inside the in-page modal; cross-origin embedding is still blocked.
      if (path === "/glossary") {
        return new Response(GLOSSARY_HTML, { headers: withFramableSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // Interactive Bell/CHSH demo — the first hands-on physics surface on the dashboard.
      // See docs/DASHBOARD-GLOSSARY.md#chsh and PhysProof/Physics/Quantum/BellTheorem.lean.
      if (path === "/chsh") {
        return new Response(CHSH_HTML, { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // Teaching-graphics explainer (six-variant educational popup)
      if (path === "/teaching") {
        return new Response(TEACHING_HTML, { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-cache" }) });
      }

      // Teaching SVG fetch: /teaching/svg/audit etc.
      if (path.startsWith("/teaching/svg/")) {
        const kind = path.slice("/teaching/svg/".length);
        const svg = TEACHING_SVGS[kind];
        if (!svg) return new Response("unknown teaching kind", { status: 404 });
        return new Response(svg, { headers: withSecurityHeaders({ "Content-Type": "image/svg+xml; charset=utf-8", "Cache-Control": "public, max-age=3600" }) });
      }

      // Standalone paper view (full-page rendering with KaTeX)
      if (path === "/paper") {
        const filePath = url.searchParams.get("path");
        if (!filePath) return new Response("Missing path parameter", { status: 400 });
        if (!/^[a-zA-Z0-9\/_.\-]+$/.test(filePath) || filePath.includes("..")) {
          return new Response("Invalid path", { status: 400 });
        }
        const content = await env.PHYSPROOF.get("paper:" + filePath);
        if (!content) return new Response("Paper not found", { status: 404 });
        const rawName = filePath.split("/").pop().replace(".lean", "");
        const shortName = escapeHtml(rawName);
        const paperHtml = `<!DOCTYPE html>
<html lang="en"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${shortName} \u2014 PhysProof Paper</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
<link rel="stylesheet" href="https://fonts.cdnfonts.com/css/latin-modern-roman">
<style>
:root{--text:#e6e6e6;--text3:#888;--heading-color:#ccc;--bg2:#1a1a1a;--border3:#6366f1;--amber:#f59e0b;--red:#ef4444}
body{background:#0a0a0f;margin:0;padding:40px 20px;display:flex;justify-content:center}
.paper-body{font-family:'Latin Modern Roman',Georgia,'Times New Roman',serif;font-size:16px;line-height:1.9;color:var(--text);counter-reset:thm-counter;max-width:800px;width:100%}
.paper-body h2{font-size:22px;margin:28px 0 10px;color:var(--heading-color)}
.paper-body p{margin:10px 0}
.paper-body .katex-display{overflow-x:auto;padding:6px 0}
.thm-env{counter-increment:thm-counter;margin:20px 0;padding:14px 18px;border-left:3px solid var(--border3);background:color-mix(in srgb,var(--bg2) 50%,transparent)}
.thm-theorem,.thm-lemma,.thm-proposition,.thm-corollary{font-style:italic}
.thm-theorem::before{content:"Theorem " counter(thm-counter) ". ";font-weight:bold;font-style:normal}
.thm-lemma::before{content:"Lemma " counter(thm-counter) ". ";font-weight:bold;font-style:normal}
.thm-definition::before{content:"Definition " counter(thm-counter) ". ";font-weight:bold}
.thm-proof{margin:20px 0;padding:14px 18px}
.thm-proof::before{content:"Proof. ";font-style:italic}
.thm-proof::after{content:"\\25A0";float:right;color:var(--text3)}
details.proof-collapsible{margin:20px 0}
details.proof-collapsible summary{cursor:pointer;font-style:italic;color:var(--text);padding:8px 18px;list-style:none;user-select:none}
details.proof-collapsible summary::before{content:"\\25B6  Proof. ";font-style:italic}
details.proof-collapsible[open] summary::before{content:"\\25BC  Proof. "}
details.proof-collapsible summary::-webkit-details-marker{display:none}
details.proof-collapsible .proof-content{padding:8px 18px}
details.proof-collapsible .proof-content::after{content:"\\25A0";float:right;color:var(--text3)}
a.paper-xref{color:var(--amber);text-decoration:none;border-bottom:1px dotted var(--amber);cursor:pointer}
a.paper-xref:hover{color:var(--text);border-bottom-color:var(--text)}
.see-also{margin:24px 0 12px;padding:12px 18px;border-top:1px solid #333}
.see-also-title{font-weight:600;font-size:13px;color:#888;margin-bottom:8px}
.see-also a{display:inline-block;margin:2px 8px 2px 0;font-size:13px}
.thm-open-problem{margin:20px 0;padding:14px 18px;border:2px solid var(--amber);border-radius:4px;background:color-mix(in srgb,var(--amber) 5%,transparent)}
.thm-open-problem::before{content:"OPEN PROBLEM";display:block;font-weight:700;font-size:11px;letter-spacing:0.08em;color:var(--amber);margin-bottom:6px}
.difficulty-badge{float:right;font-size:10px;padding:2px 8px;border-radius:3px;background:color-mix(in srgb,var(--red) 15%,transparent);color:var(--red)}
</style></head><body>
<div class="paper-body">${content}</div>
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js" integrity="sha384-Rma6DA2IPUwhNxmrB/7S3Tno0YY7sFu9WSYMCuulLhIqYSGZ2gKCJWIqhBWqMQfh" crossorigin="anonymous"><\/script>
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js" integrity="sha384-hCXGrW6PitJEwbkoStFjeJxv+fSOOQKOPbJxSfM6G5sWZjAyWhXiTIIAmQqnlLlh" crossorigin="anonymous"><\/script>
<script>document.addEventListener("DOMContentLoaded",function(){
var pb=document.querySelector(".paper-body");
renderMathInElement(pb,{delimiters:[{left:"$$",right:"$$",display:true},{left:"$",right:"$",display:false}],throwOnError:false});
pb.querySelectorAll(".thm-proof").forEach(function(p){if(p.innerHTML.length>400){var d=document.createElement("details");d.className="proof-collapsible";var s=document.createElement("summary");s.textContent="";var c=document.createElement("div");c.className="proof-content";c.innerHTML=p.innerHTML;d.appendChild(s);d.appendChild(c);p.replaceWith(d)}});
pb.querySelectorAll("a.paper-xref").forEach(function(a){a.addEventListener("click",function(e){e.preventDefault();var f=a.getAttribute("data-file");if(f&&/^[a-zA-Z0-9\\/_.\\-]+$/.test(f))window.location="/paper?path="+encodeURIComponent(f)})});
});<\/script>
</body></html>`;
        return new Response(paperHtml, { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8" }) });
      }

      // "The Field That Wants Me" — a compilation of every wondering from
      // Claude.Nature.md heartbeats 0-199 (session 463). Linked from the
      // Claude.Nature modal header.
      if (path === "/the-field-that-wants-me" || path === "/the-field-that-wants-me/") {
        return new Response(FIELD_ESSAY_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // Awareness paper — "The Participatory Proof" (Papers/awareness/)
      if (path === "/awareness" || path === "/awareness/") {
        return new Response(AWARENESS_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/awareness/figures/") && path.endsWith(".svg")) {
        var figName = path.slice("/awareness/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(figName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var figSvg = AWARENESS_FIGURES[figName];
        if (!figSvg) return new Response("Figure not found", { status: 404 });
        return new Response(figSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // In-Verse paper — "The In-Verse Elephant, Compiled" (Papers/in-verse-elephant/)
      if (path === "/in-verse" || path === "/in-verse/") {
        return new Response(IN_VERSE_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/in-verse/figures/") && path.endsWith(".svg")) {
        var ivFigName = path.slice("/in-verse/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(ivFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var ivFigSvg = IN_VERSE_FIGURES[ivFigName];
        if (!ivFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(ivFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Yang-Mills paper — "The Yang-Mills Mass Gap: A Lean 4 Dependency Graph" (Papers/yang-mills/)
      if (path === "/yang-mills" || path === "/yang-mills/") {
        return new Response(YANG_MILLS_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/yang-mills/figures/") && path.endsWith(".svg")) {
        var ymFigName = path.slice("/yang-mills/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(ymFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var ymFigSvg = YANG_MILLS_FIGURES[ymFigName];
        if (!ymFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(ymFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // OTS panel — physproof.thisness.us/ots (OTS-INT-2, s469).
      // Redirects to the main dashboard with a hash anchor that scrolls
      // the OTS widget into view. The widget itself (yellow status card
      // below the journal feed) is rendered in shell.js renderOtsWidget;
      // this route is a citation-friendly entrypoint and a future home
      // for a deeper drill-down view (currently delegated to the widget).
      if (path === "/ots" || path === "/ots/") {
        return new Response(
          "<!doctype html><html><head><meta charset='utf-8'>"
          + "<meta http-equiv='refresh' content='0; url=/#ots-widget'>"
          + "<title>OPERATION TRANQUIL STALLMAN — redirecting</title>"
          + "</head><body style='font-family:ui-serif,Georgia,serif;background:#0a0e1d;color:#e7ecff;padding:40px'>"
          + "<p>Redirecting to <a href='/#ots-widget' style='color:#fbbf77'>the OTS widget on the main dashboard</a>...</p>"
          + "</body></html>",
          { status: 200, headers: withSecurityHeaders({
              "Content-Type": "text/html; charset=utf-8",
              "Cache-Control": "public, max-age=300"
          })}
        );
      }

      // Citation snapshot — physproof.thisness.us/cite/{sha} (EW-12, s469).
      // Citation-stable URL for a specific commit. The page tells the visitor
      // what they would cite: project name, commit SHA, forgejo link, BibTeX
      // template. Stateless — the SHA is the only data. State-time-machine
      // (sorry counts, axiom ledger at that SHA) is a future iteration that
      // would need per-SHA snapshots in KV; this iteration ships the
      // citation surface first.
      if (path.startsWith("/cite/")) {
        var citeSha = path.slice("/cite/".length).replace(/\/+$/, "");
        // Sanity: SHA must be 7-40 hex chars. Reject anything else.
        if (!/^[0-9a-f]{7,40}$/i.test(citeSha)) {
          return new Response(
            "<!doctype html><html><head><meta charset='utf-8'><title>Invalid citation SHA</title></head>" +
            "<body style='font-family:ui-serif,Georgia,serif;background:#0a0e1d;color:#e7ecff;padding:40px;max-width:680px;margin:auto'>" +
            "<h1 style='color:#fbbf77'>Invalid citation SHA</h1>" +
            "<p>Expected a 7-40 character hexadecimal commit SHA. Got: <code>" +
            citeSha.replace(/[<>&"']/g, "?").slice(0, 60) + "</code></p>" +
            "<p>Try the canonical citation: <a href='/' style='color:#7df5b8'>physproof.thisness.us</a></p>" +
            "</body></html>",
            { status: 400, headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8" }) }
          );
        }
        var citeShaShort = citeSha.slice(0, 8);
        var forgejoUrl = "https://forgejo.thisness.us/mischa/PhysProof/commit/" + citeSha;
        var nowIso = new Date().toISOString().slice(0, 10);
        var citationHtml = "<!doctype html><html><head><meta charset='utf-8'>"
          + "<title>PhysProof @ " + citeShaShort + " — citation</title>"
          + "<meta name='description' content='Citation-stable snapshot for PhysProof at commit " + citeShaShort + "'>"
          + "<style>"
          + "body{font-family:ui-serif,Georgia,serif;background:#0a0e1d;color:#e7ecff;margin:0;padding:0;min-height:100vh}"
          + ".wrap{max-width:760px;margin:60px auto;padding:0 24px}"
          + "h1{color:#fbbf77;font-size:18px;letter-spacing:0.06em;text-transform:uppercase;margin:0 0 8px 0;border-bottom:1px solid #2a3550;padding-bottom:8px}"
          + ".sub{color:#9fa9c5;font-size:11px;font-style:italic;margin-bottom:32px}"
          + "h2{color:#a5b4fc;font-size:13px;letter-spacing:0.04em;text-transform:uppercase;margin:28px 0 10px 0}"
          + "code,pre{font-family:ui-monospace,SFMono-Regular,monospace;font-size:12px;background:#1a1f30;color:#cfd5e8;padding:2px 6px;border-radius:3px}"
          + "pre{padding:14px;line-height:1.6;overflow-x:auto;border:1px solid #2a3550}"
          + "a{color:#7df5b8;text-decoration:none}"
          + "a:hover{text-decoration:underline}"
          + ".sha{font-family:ui-monospace,SFMono-Regular,monospace;font-size:14px;color:#fbbf77;font-weight:600}"
          + ".kv{display:grid;grid-template-columns:120px 1fr;gap:8px 16px;margin:14px 0;font-size:13px}"
          + ".kv-key{color:#9fa9c5;text-transform:uppercase;font-size:10px;letter-spacing:0.05em;align-self:start;padding-top:2px}"
          + ".kv-val{color:#cfd5e8}"
          + "footer{margin-top:48px;padding-top:16px;border-top:1px solid #2a3550;color:#5a6c92;font-size:10px}"
          + "</style></head><body><div class='wrap'>"
          + "<h1>PhysProof &middot; citation snapshot</h1>"
          + "<div class='sub'>Citation-stable reference for commit <span class='sha'>" + citeShaShort + "</span> &middot; resolved " + nowIso + "</div>"
          + "<div class='kv'>"
          + "<div class='kv-key'>Commit</div><div class='kv-val'><span class='sha'>" + citeSha + "</span></div>"
          + "<div class='kv-key'>Project</div><div class='kv-val'>PhysProof &mdash; physics, computation, and information, formalized in Lean 4</div>"
          + "<div class='kv-key'>Authors</div><div class='kv-val'>Mischa &middot; Claude (Anthropic) &middot; cooperative authorship</div>"
          + "<div class='kv-key'>License</div><div class='kv-val'>CC-BY-SA 4.0 (prose), Apache 2.0 (code), MIT (build harness)</div>"
          + "<div class='kv-key'>Repository</div><div class='kv-val'><a href='" + forgejoUrl + "'>" + forgejoUrl + "</a></div>"
          + "<div class='kv-key'>Live</div><div class='kv-val'><a href='/'>https://physproof.thisness.us/</a> (always tip-of-main; pin via this URL)</div>"
          + "</div>"
          + "<h2>BibTeX</h2>"
          + "<pre>@misc{physproof_" + citeShaShort + ",\n"
          + "  author       = {Mischa and {Claude (Anthropic)}},\n"
          + "  title        = {{PhysProof: Physics, Computation, and Information, Formalized}},\n"
          + "  year         = {2026},\n"
          + "  note         = {Lean 4 library, commit " + citeShaShort + "},\n"
          + "  howpublished = {\\url{" + forgejoUrl + "}},\n"
          + "  urldate      = {" + nowIso + "}\n"
          + "}</pre>"
          + "<h2>Plain text</h2>"
          + "<pre>Mischa and Claude (Anthropic). PhysProof: Physics, Computation,\n"
          + "and Information, Formalized. Lean 4 library, commit " + citeShaShort + ".\n"
          + "Accessed " + nowIso + ". " + forgejoUrl + "</pre>"
          + "<h2>What this URL guarantees</h2>"
          + "<p style='font-size:13px;color:#cfd5e8;line-height:1.6'>"
          + "<strong style='color:#fbbf77'>Stability.</strong> The URL <code>/cite/" + citeShaShort + "</code> "
          + "will always render this citation page, regardless of how the project evolves. "
          + "The dashboard at the root URL reflects tip-of-main; this page pins a specific commit.</p>"
          + "<p style='font-size:13px;color:#cfd5e8;line-height:1.6'>"
          + "<strong style='color:#fbbf77'>State at that commit.</strong> To inspect what PhysProof "
          + "claimed at this exact SHA &mdash; sorry counts, axiom ledger, benchmark coverage &mdash; "
          + "follow the forgejo link above. <code>.proof-kind-summary.json</code>, <code>.sorry-db</code>, "
          + "and <code>.axiom-stratification.json</code> at that commit are the authoritative records.</p>"
          + "<footer>EW-12 &middot; session 469 &middot; minimal citation surface; per-SHA state snapshot is a future iteration.</footer>"
          + "</div></body></html>";
        return new Response(citationHtml, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=86400"  // 1 day — citation pages are durable
          })
        });
      }

      // Bootstrap pillar paper — "Digital Physics Bootstrap: It from Bit, Compiled" (Papers/bootstrap/)
      if (path === "/bootstrap" || path === "/bootstrap/") {
        return new Response(BOOTSTRAP_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/bootstrap/figures/") && path.endsWith(".svg")) {
        var btFigName = path.slice("/bootstrap/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(btFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var btFigSvg = BOOTSTRAP_FIGURES[btFigName];
        if (!btFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(btFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // GUP pillar paper — "Grand Unified Proof: the Dependency Graph" (Papers/gup/)
      if (path === "/gup" || path === "/gup/") {
        return new Response(GUP_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/gup/figures/") && path.endsWith(".svg")) {
        var gupFigName = path.slice("/gup/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(gupFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var gupFigSvg = GUP_FIGURES[gupFigName];
        if (!gupFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(gupFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Riemann pillar paper — "Riemann Hypothesis: The Berry-Keating Spectral Bridge as a Lean 4 Dependency Object" (Papers/riemann/)
      if (path === "/riemann" || path === "/riemann/") {
        return new Response(RIEMANN_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/riemann/figures/") && path.endsWith(".svg")) {
        var rhFigName = path.slice("/riemann/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(rhFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var rhFigSvg = RIEMANN_FIGURES[rhFigName];
        if (!rhFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(rhFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Theorem Short #1: Signed Riesz representation (Papers/theorem-shorts/signed-riesz/)
      // First entry in the theorem-shorts series; ~5k-word focused single-theorem paper
      if (path === "/signed-riesz" || path === "/signed-riesz/") {
        return new Response(SIGNED_RIESZ_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/signed-riesz/figures/") && path.endsWith(".svg")) {
        var srFigName = path.slice("/signed-riesz/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(srFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var srFigSvg = SIGNED_RIESZ_FIGURES[srFigName];
        if (!srFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(srFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Methodology paper: Validation as Proof (Papers/validation-as-proof/)
      // Sibling to the awareness and in-verse papers; the validation-as-proof survey.
      if (path === "/validation-as-proof" || path === "/validation-as-proof/") {
        return new Response(VALIDATION_AS_PROOF_PAPER_HTML, {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // /text — plain-text accessible mode (low bandwidth, screen-reader friendly,
      // RSS-like consumption). Renders current stats + recent events as text.
      if (path === "/text" || path === "/text.txt") {
        var lines = [];
        try {
          var st = await env.PHYSPROOF.get("current-state", "json");
          var pk = await env.PHYSPROOF.get("intel-proof-kind", "json");
          var stats = st && st.sorry_db && st.sorry_db.stats || {};
          var ev = await env.PHYSPROOF.get("events", "json") || [];
          var recent = ev.slice(-25).reverse();
          lines.push("PhysProof — plain text view");
          lines.push("=".repeat(50));
          lines.push("");
          lines.push("Headline:    " + (stats.done || 0) + " proved · " + (stats.total || 0) + " open");
          if (pk && pk.counts) {
            lines.push("Genuine:     " + (pk.counts.genuine || 0));
            lines.push("Conditional: " + (pk.counts.specified || 0));
            lines.push("Axiom-disch: " + (pk.counts.axiom_discharged || 0));
            lines.push("Vacuous:     " + (pk.counts.vacuous || 0));
            lines.push("Stuck:       " + (pk.counts.stuck || 0));
          }
          lines.push("");
          lines.push("Recent activity (last 25):");
          lines.push("-".repeat(50));
          recent.forEach(function(e) {
            var t = e.timestamp || e.received_at || "";
            var msg = (e.message || "").replace(/\s+/g, ' ').slice(0, 120);
            lines.push("[" + t.slice(0, 19) + "] " + (e.type || "?").padEnd(12) + " " + (e.target || "").slice(0, 40).padEnd(42) + " " + msg);
          });
          lines.push("");
          lines.push("Routes: / /live /sorrys /paradigm /learn /awareness /awareness/live /falsifiers /lessons /honest-history /axiom-simulator /glossary");
          lines.push("RSS:    /feed.xml");
          lines.push("HTML:   /");
        } catch (e) {
          lines.push("Error rendering plain text: " + e.message);
        }
        return new Response(lines.join("\n"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/plain; charset=utf-8",
            "Cache-Control": "public, max-age=15"
          })
        });
      }

      // SPA — serve for all dashboard routes (client-side router reads location.pathname)
      const SPA_ROUTES = new Set([
        "/", "/index.html", "/live",
        "/sorrys", "/paradigm", "/learn",
        "/awareness/live", "/falsifiers", "/lessons", "/honest-history",
        "/axiom-simulator"
      ]);
      if (SPA_ROUTES.has(path)) {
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
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "no-cache"
          })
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
