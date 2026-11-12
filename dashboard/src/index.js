import { ASTRA_NATURE_MD } from './html/astra-nature-text.js';
// PhysProof Dashboard — Cloudflare Worker entry point
// Modular ES build: source files in src/, bundled to dist/index.js by esbuild
import { handleApiRequest } from './api/routes.js';
export { PhysProofEventStore } from './api/event-store.js';
import { buildSpaHtml, SPA_CSS, SPA_JS, SPA_CSS_PATH, SPA_JS_PATH } from './html/shell.js';
import { GLOSSARY_HTML } from './html/glossary.js';
import { injectLeanRefs } from './lib/lean-refs.js';
import { withChrome } from './lib/satellite-chrome.js';
import { GLOSSARY_TOOLTIP_LOADER } from './lib/glossary-tooltips.js';
import GLOSSARY_JS from 'glossary:client';
import { renderMd } from './lib/render-md.js';
import { sitePage } from './lib/site-registry.js';
import { CHSH_HTML } from './html/chsh.js';
import RESULT_CATALOGUE from './results/catalogue.json';
import { renderResultsPage } from './results/page.js';
import { renderLabsPage } from './labs/page.js';
import { DARWINISM_HTML } from './html/darwinism.js';
import { MANIFESTS_HTML } from './html/manifests.js';
import { GROWTH_HTML } from './html/growth.js';
import SPECTRAL_GAP_HTML from './html/spectral-gap.html';
import OPENAI_MATH_HTML from './html/openai-math.html';
import OPENAI_MATH_WORKSHOP from './html/openai-math-workshop.html';
import OPENAI_MATH_DATA from './data/openai-math.json';
import VALIDATION_HTML from './html/unified-validation.html';
import VALIDATION_DATA from './data/unified-validation.json';
import VALIDATION_JS from 'validation:client';
import VALIDATION_HASH from 'validation:hash';
import { ATLAS_HTML, ATLAS_JS, ATLAS_HASH, ATLAS_SCRIPT_RE, atlasHtmlWithBin } from './atlas/serve.js';
import ARGON_JS from 'argon:client';
import { getArgonShellHtml } from './argon/shell.js';
import { KV_KEYS as ATLAS_KV_KEYS } from './atlas/data/format.js';
import { corsHeaders, corsHeadersFor, resolveAllowedOrigin } from './api/cors.js';
import { securityHeaders, escapeHtml, fnv1aHex, etagMatches } from './lib/http.js';
import { FONTS } from './fonts/fonts.js';
import { MASCOT_SVG } from './assets/mascot.js';
import { OG_IMAGE_PNG_BASE64 } from './assets/og-image.js';
import { AWARENESS_PAPER_HTML, AWARENESS_FIGURES } from './assets/awareness-paper.js';
import { IN_VERSE_PAPER_HTML, IN_VERSE_FIGURES } from './assets/in-verse-paper.js';
import { AWARE_SUN_PAPER_HTML, AWARE_SUN_FIGURES } from './assets/aware-sun-paper.js';
import { CHIANG_REPLY_PAPER_HTML, CHIANG_REPLY_FIGURES } from './assets/chiang-reply-paper.js';
import { COMPRESSION_INTELLIGENCE_PAPER_HTML, COMPRESSION_INTELLIGENCE_FIGURES } from './assets/compression-intelligence-paper.js';
import { PROOF_INDIGESTION_PAPER_HTML, PROOF_INDIGESTION_FIGURES } from './assets/proof-indigestion-paper.js';
import { COMMON_MODEL_PAPER_HTML, COMMON_MODEL_FIGURES } from './assets/common-model-paper.js';
import { OBJECTIVITY_GEOMETRY_PAPER_HTML } from './assets/objectivity-geometry-paper.js';
import { EINSELECTION_COARSE_GRAINED_PAPER_HTML } from './assets/einselection-coarse-grained-paper.js';
import { EXTRACTABLE_FRACTION_PAPER_HTML } from './assets/extractable-fraction-paper.js';
import { P_VS_NP_PAPER_HTML } from './assets/p-vs-np-paper.js';
import { LEARNING_CURVE_PAPER_HTML } from './assets/learning-curve-paper.js';
import { MATH_2_0_PAPER_HTML } from './assets/math-2-0-paper.js';
import { THEOPHYSEVAL_CLAUDE_PAPER_HTML } from './assets/theophyseval-claude-paper.js';
import { THEOPHYSEVAL_GEMINI_4_ARGON_PAPER_HTML } from './assets/theophyseval-gemini-4-argon-paper.js';
import { CLUSTER_AREA_LAW_PAPER_HTML } from './assets/cluster-area-law-paper.js';
import CLUSTER_AREA_LAW_PAPER_MD from '../../Papers/cluster-area-law/paper.md';
import THEOPHYSEVAL_GPT6_HTML from '../../Papers/theophyseval-gpt6/index.html';
import THEOPHYSEVAL_GPT6_TEX from '../../Papers/theophyseval-gpt6/main.tex';
import THEOPHYSEVAL_GPT6_AUDIT from '../../Papers/theophyseval-gpt6/publication-audit.json';
import THEOPHYSEVAL_GPT6_SOURCES from '../../Papers/theophyseval-gpt6/source-audit.json';
import THEOPHYSEVAL_GPT6_WEB_RECEIPT from '../../Papers/theophyseval-gpt6/web-receipt.json';
import STOCHASTIC_SUPEROPTIMIZATION_HTML from '../../Papers/stochastic-superoptimization/index.html';
import STOCHASTIC_SUPEROPTIMIZATION_MD from '../../Papers/stochastic-superoptimization/paper.md';
import STOCHASTIC_SUPEROPTIMIZATION_PDF from '../../Papers/stochastic-superoptimization/paper.pdf';
import STOCHASTIC_SUPEROPTIMIZATION_PLAIN_LANGUAGE from '../../Papers/stochastic-superoptimization/plain-language.md';
import STOCHASTIC_SUPEROPTIMIZATION_BIB from '../../Papers/stochastic-superoptimization/refs.bib';
import STOCHASTIC_SUPEROPTIMIZATION_AUDIT from '../../Papers/stochastic-superoptimization/claim-audit.json';
// Canonical, self-contained source: bundled directly so edits cannot leave a stale copy.
import HERITABLE_WHOLE_PAPER_HTML from '../../Papers/heritable-whole/index.html';
import HERITABLE_WHOLE_PAPER_MD from '../../Papers/heritable-whole/paper.md';
import HERITABLE_WHOLE_PLAIN_LANGUAGE from '../../Papers/heritable-whole/plain-language.md';
import HERITABLE_WHOLE_PAPER_PDF from '../../Papers/heritable-whole/paper.pdf';
import HERITABLE_WHOLE_BIBLIOGRAPHY from '../../Papers/heritable-whole/bibliography.json';
import HERITABLE_WHOLE_CLAIM_AUDIT from '../../Papers/heritable-whole/claim-audit.json';
import COMPASSIONATE_INTELLIGENCE_HTML from '../../Papers/compassionate-intelligence/index.html';
import COMPASSIONATE_INTELLIGENCE_MD from '../../Papers/compassionate-intelligence/paper.md';
import COMPASSIONATE_INTELLIGENCE_PLAIN_LANGUAGE from '../../Papers/compassionate-intelligence/plain-language.md';
import COMPASSIONATE_INTELLIGENCE_PDF from '../../Papers/compassionate-intelligence/compassionate-intelligence.pdf';
import COMPASSIONATE_INTELLIGENCE_BIB from '../../Papers/compassionate-intelligence/refs.bib';
import COMPASSIONATE_INTELLIGENCE_REVIEW from '../../Papers/compassionate-intelligence/compassionate-intelligence-review-bundle.zip';
import MATERIALS_TECHNOLOGY_PAPER_HTML from '../../Papers/materials-technology/index.html';
import MATERIALS_TECHNOLOGY_PAPER_MD from '../../Papers/materials-technology/paper.md';
import MATERIALS_TECHNOLOGY_CLAIM_AUDIT from '../../Papers/materials-technology/claim-audit.json';
import { LANGUAGE_OF_THOUGHT_PAPER_HTML, LANGUAGE_OF_THOUGHT_FIGURES } from './assets/language-of-thought-paper.js';
import { CYCLIC_UNIVERSE_PAPER_HTML, CYCLIC_UNIVERSE_FIGURES } from './assets/cyclic-universe-paper.js';
import { YANG_MILLS_PAPER_HTML, YANG_MILLS_FIGURES } from './assets/yang-mills-paper.js';
import { BOOTSTRAP_PAPER_HTML, BOOTSTRAP_FIGURES } from './assets/bootstrap-paper.js';
import { GUP_PAPER_HTML, GUP_FIGURES } from './assets/gup-paper.js';
import { RIEMANN_PAPER_HTML, RIEMANN_FIGURES } from './assets/riemann-paper.js';
import { SIGNED_RIESZ_PAPER_HTML, SIGNED_RIESZ_FIGURES } from './assets/signed-riesz-paper.js';
import { VALIDATION_AS_PROOF_PAPER_HTML } from './assets/validation-as-proof-paper.js';
import { FIELD_ESSAY_HTML } from './assets/field-essay.js';
import { WHEELER_ESSAY_HTML } from './assets/wheeler-essay.js';
import { CARD_READER_ESSAY_HTML } from './assets/cardreader-essay.js';
import { WORKSPACE_ESSAY_HTML } from './assets/workspace-essay.js';

function withSecurityHeaders(headers) {
  return { ...headers, ...securityHeaders };
}

// ETag for the Argon client bundle, computed once per isolate on first request.
let argonJsEtag = null;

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

// Argon-only variant: the PhysProof-Argon 3D client instantiates WebAssembly,
// which script-src must allow explicitly. No other document on the site runs
// WebAssembly, so the directive is added only to the Argon shell response
// (integrator fix-forward on physproof-argon-3d-2026-10-22).
function withArgonSecurityHeaders(headers) {
  const csp = securityHeaders["Content-Security-Policy"]
    .replace("script-src 'self' 'unsafe-inline'", "script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval'");
  return { ...headers, ...securityHeaders, "Content-Security-Policy": csp };
}

// Standalone pages — the 13 papers, 4 essays and the glossary — carry 1118
// references to Lean source between them, none of which used to be clickable:
// openLeanFile() only ever existed inside the SPA. injectLeanRefs() appends the
// shared reference module, which resolves those references against
// /api/decl-index and opens its own compact source overlay.
//
// Memoized per isolate: the concatenation is not free on a 350 KB paper body
// and the result is constant per deploy.
const LEAN_REF_PAGE_CACHE = new Map();
function withLeanRefs(html) {
  let out = LEAN_REF_PAGE_CACHE.get(html);
  if (out === undefined) {
    out = injectLeanRefs(html);
    LEAN_REF_PAGE_CACHE.set(html, out);
  }
  return out;
}

// Result pages vary with the selected declaration and search query. Decorate
// one fixed frame only: the satellite cache is intended for static documents,
// and its length-based key cannot distinguish arbitrary equal-length queries.
let resultsFrame;
function withResultsChrome(html) {
  if (!resultsFrame) {
    // Suppress static catalogue metadata; each generated page supplies its own.
    const metadataMarker = '<meta property="og:title" content="RESULTS_DYNAMIC_METADATA">';
    resultsFrame = withChrome(injectLeanRefs(
      '<!doctype html><html lang="en"><head>' + metadataMarker + '<!--RESULTS_HEAD--></head>'
      + '<body class="result-library"><!--RESULTS_BODY--></body></html>'), '/results')
      .replace(metadataMarker, '');
  }
  const head = html.slice(html.indexOf('<head>') + 6, html.indexOf('</head>'));
  const bodyStart = html.indexOf('<body');
  const body = html.slice(html.indexOf('>', bodyStart) + 1, html.lastIndexOf('</body>'));
  return resultsFrame.replace('<!--RESULTS_HEAD-->', () => head)
    .replace('<!--RESULTS_BODY-->', () => body);
}

// SPA shell memo: the ~1.5 MB body is constant per deploy except the og
// description, so cache assembled body + ETag per ogDescription string.
// Bounded so a pathological ogDesc churn can't grow worker memory unbounded.
const SPA_SHELL_CACHE = new Map();
const SPA_SHELL_CACHE_MAX = 16;
let glossaryTooltipBundle;
let glossaryTooltipEtag;

// Decode the pre-generated og:image PNG once per isolate (~32 KB).
const OG_IMAGE_PNG = Uint8Array.from(atob(OG_IMAGE_PNG_BASE64), function (c) { return c.charCodeAt(0); });

function getSpaShell(ogDesc) {
  var entry = SPA_SHELL_CACHE.get(ogDesc);
  if (!entry) {
    var body = buildSpaHtml({ ogDescription: ogDesc, externalAssets: true });
    entry = { body, etag: '"' + body.length.toString(16) + '-' + fnv1aHex(body) + '"' };
    if (SPA_SHELL_CACHE.size >= SPA_SHELL_CACHE_MAX) {
      SPA_SHELL_CACHE.delete(SPA_SHELL_CACHE.keys().next().value);
    }
    SPA_SHELL_CACHE.set(ogDesc, entry);
  }
  return entry;
}

// The og:description numbers (sorry_db.stats done/total) live in the
// multi-MB current-state blob. Parse it once per sync per isolate, not on
// every SPA request: last-sync, a ~25-byte key every /api/sync writes, is the
// version signal. KV propagates keys independently, so an edge can briefly
// pair a new last-sync with the previous current-state; the 300 s bound keeps
// such a pairing from sticking past the og staleness the SPA's max-age=300
// already accepts. A failed read throws to the caller and memoises nothing.
var proofStatsMemo = { lastSync: null, at: 0, stats: null };
async function readProofStats(env) {
  var lastSync = await env.PHYSPROOF.get("last-sync");
  var now = Date.now();
  if (proofStatsMemo.stats && proofStatsMemo.lastSync === lastSync && now - proofStatsMemo.at < 300000) {
    return proofStatsMemo.stats;
  }
  var state = await env.PHYSPROOF.get("current-state", "json");
  var s = state && state.sorry_db && state.sorry_db.stats ? state.sorry_db.stats : {};
  var stats = {
    done: typeof s.done === 'number' ? s.done : 0,
    open: typeof s.open === 'number' ? s.open : 0,
    permanent: typeof s.permanent === 'number' ? s.permanent : 0,
    total: typeof s.total === 'number' ? s.total : 0,
  };
  proofStatsMemo = { lastSync: lastSync, at: now, stats: stats };
  return stats;
}

// The bundled validation and openai-math JSON (2.2 MB and 1.2 MB), serialized
// on first request and kept for the isolate's life: the data is constant per
// deploy.
let validationJson;
let openaiMathJson;

// Milestone-story SSR memo + stylesheet (s873, P4). The stylesheet rides the
// shared --paper/--ink var family so the satellite chrome's paper dark-mode
// override applies to stories unchanged.
const STORY_PAGE_CACHE = new Map();
const STORY_CSS = [
  ':root{--paper:#fbf9f3;--paper-edge:#f0ede1;--ink:#221a10;--ink-soft:#4a4238;--ink-dim:#8a8272;--rule:#ddd6c5;--accent:#8a4b2a;--code-bg:#f2eee2;--quote-bg:#f5f1e5;}',
  'body{margin:0;background:var(--paper-edge);color:var(--ink);font-family:\'Crimson Pro\',Georgia,\'Times New Roman\',serif;font-size:17px;line-height:1.65;-webkit-text-size-adjust:100%;}',
  '.story-sheet{max-width:780px;margin:0 auto;padding:36px 30px 90px;background:var(--paper);min-height:100vh;box-shadow:0 0 26px rgba(0,0,0,0.08);}',
  '.story-eyebrow{font-family:ui-monospace,monospace;font-size:11px;letter-spacing:0.08em;text-transform:uppercase;color:var(--ink-dim);margin-bottom:10px;}',
  '.story-title{font-size:36px;line-height:1.15;margin:0 0 10px;color:var(--ink);}',
  '.story-lede{font-size:19px;font-style:italic;color:var(--ink-soft);margin:0 0 26px;border-bottom:1px solid var(--rule);padding-bottom:20px;}',
  '.story-sheet h1{font-size:28px;margin:1.3em 0 0.4em;}',
  '.story-sheet h2{font-size:23px;margin:1.3em 0 0.4em;}',
  '.story-sheet h3{font-size:19px;margin:1.1em 0 0.3em;}',
  '.story-sheet p{margin:0.55em 0;}',
  '.story-sheet a{color:var(--accent);}',
  '.story-sheet code{font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:0.78em;background:var(--code-bg);padding:1px 5px;border-radius:3px;}',
  '.story-sheet pre.code-block{background:var(--code-bg);border:1px solid var(--rule);border-radius:6px;padding:12px 14px;overflow-x:auto;font-size:13px;line-height:1.5;}',
  '.story-sheet pre.code-block code{background:none;padding:0;font-size:inherit;}',
  '.story-sheet blockquote{border-left:3px solid var(--rule);background:var(--quote-bg);margin:0.8em 0;padding:8px 16px;color:var(--ink-soft);}',
  '.story-sheet ul,.story-sheet ol{margin:0.5em 0 0.5em 1.4em;padding:0;}',
  '.story-sheet li{margin:0.25em 0;}',
  '.story-sheet img{max-width:100%;height:auto;border-radius:4px;}',
  '.story-sheet .table-wrap{overflow-x:auto;margin:0.8em 0;}',
  '.story-sheet table{border-collapse:collapse;font-size:14px;width:100%;}',
  '.story-sheet th,.story-sheet td{border:1px solid var(--rule);padding:5px 9px;}',
  '.story-sheet th{background:var(--quote-bg);}',
  '.story-sheet hr{border:none;border-top:1px solid var(--rule);margin:1.4em 0;}',
  '@media (max-width:640px){.story-sheet{padding:24px 16px 70px;}.story-title{font-size:29px;}body{font-size:16px;}}',
].join('');

// /atlas preload memo: the page body depends on the CURRENT bin hash (from
// the KV manifest) so its preload hint stays truthful; one KV read per isolate
// per 60 s, and any KV failure serves the hint-less page — never an error.
// The ETag is computed with the body, once per refresh, not per request.
var atlasPageMemo = { at: 0, binHash: "", body: null, etag: "" };

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    if (request.method === "OPTIONS") {
      return new Response(null, { headers: corsHeadersFor(request, env) });
    }

    try {
      if (path === SPA_JS_PATH) {
        return new Response(SPA_JS, {
          headers: withSecurityHeaders({
            'Content-Type': 'application/javascript; charset=utf-8',
            'Cache-Control': 'public, max-age=31536000, immutable',
            'X-Content-Type-Options': 'nosniff',
          }),
        });
      }
      if (path === SPA_CSS_PATH) {
        return new Response(SPA_CSS, {
          headers: withSecurityHeaders({
            'Content-Type': 'text/css; charset=utf-8',
            'Cache-Control': 'public, max-age=31536000, immutable',
            'X-Content-Type-Options': 'nosniff',
          }),
        });
      }
      if (path === '/argon.js') {
        // 575 KB on an unhashed URL: validate with an ETag so revisits are a
        // 304, mirroring the glossary-tooltips handler below (memoised per isolate).
        if (!argonJsEtag) {
          argonJsEtag = '"' + ARGON_JS.length.toString(16) + '-' + fnv1aHex(ARGON_JS) + '"';
        }
        const headers = withSecurityHeaders({
          'Content-Type': 'application/javascript; charset=utf-8',
          'Cache-Control': 'public, max-age=300, must-revalidate',
          'ETag': argonJsEtag,
        });
        return etagMatches(request.headers.get('If-None-Match'), argonJsEtag)
          ? new Response(null, { status: 304, headers }) : new Response(ARGON_JS, { headers });
      }
      const isArgonHost = url.hostname.toLowerCase().startsWith('physproof-argon.');
      if (path === '/argon' || path === '/argon/' || (isArgonHost && (path === '/' || path === '/index.html') && !url.searchParams.has('classic'))) {
        const html = getArgonShellHtml();
        const headers = withArgonSecurityHeaders({
          'Content-Type': 'text/html; charset=utf-8',
          'Cache-Control': 'public, max-age=60, must-revalidate',
        });
        return new Response(html, { headers });
      }
      if (path === '/glossary-tooltips.js') {
        if (!glossaryTooltipBundle) {
          glossaryTooltipBundle = GLOSSARY_JS;
          glossaryTooltipEtag = '"' + glossaryTooltipBundle.length.toString(16) + '-' + fnv1aHex(glossaryTooltipBundle) + '"';
        }
        const headers = withSecurityHeaders({
          'Content-Type': 'application/javascript; charset=utf-8',
          'Cache-Control': 'public, max-age=0, must-revalidate',
          'ETag': glossaryTooltipEtag,
        });
        return etagMatches(request.headers.get('If-None-Match'), glossaryTooltipEtag)
          ? new Response(null, { status: 304, headers }) : new Response(glossaryTooltipBundle, { headers });
      }
      // API routes + RSS/ATOM feeds
      if (path === '/api/unified-validation') {
        if (!validationJson) validationJson = JSON.stringify(VALIDATION_DATA);
        return new Response(validationJson, {
          headers: withSecurityHeaders({ 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'public, max-age=60' }),
        });
      }
      if (path === '/api/openai-math') {
        if (!openaiMathJson) openaiMathJson = JSON.stringify(OPENAI_MATH_DATA);
        return new Response(openaiMathJson, {
          headers: withSecurityHeaders({ 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'public, max-age=60' }),
        });
      }
      if (path.startsWith('/api/') || path === '/feed.xml' || path === '/atom.xml' || path === '/heartbeats.xml') {
        return handleApiRequest(request, env, path, url);
      }

      // OG image for social media previews. Crawlers (X/Twitter, Facebook)
      // do not render SVG og:images, so the .png route must serve a real
      // PNG — this one is pre-generated (see src/assets/og-image.js). The
      // dynamic-stats SVG stays available at /og-image.svg for in-app use.
      if (path === "/og-image.png") {
        return new Response(OG_IMAGE_PNG, {
          headers: withSecurityHeaders({
            "Content-Type": "image/png",
            "Cache-Control": "public, max-age=86400"
          })
        });
      }

      // Dynamic OG image source (stats from KV). Kept for in-app use and as
      // the design template for regenerating the static PNG above.
      if (path === "/og-image.svg") {
        var done = 0, open = 0, permanent = 0;
        try {
          var proofStats = await readProofStats(env);
          done = proofStats.done;
          open = proofStats.open;
          permanent = proofStats.permanent || 0;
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
          + '<rect x="160" y="460" width="880" height="60" rx="8" fill="#1a1a1a"/>'
          + '<text x="600" y="498" text-anchor="middle" fill="#1D9E75" font-family="monospace" font-size="22" font-weight="bold">'
          + done + ' tracked closures, ' + open + ' open, ' + permanent + ' permanent gaps</text>'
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
              "X-Content-Type-Options": "nosniff",
              "Access-Control-Allow-Origin": resolveAllowedOrigin(request, env),
              "Vary": "Origin"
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

      // Dashboard glossary — explains every stat-pill term the header assumes you know.
      // Deep-linkable (e.g. /glossary#pvm). Mirrors docs/DASHBOARD-GLOSSARY.md.
      // Uses framable headers so the dashboard shell can embed it as an iframe
      // inside the in-page modal; cross-origin embedding is still blocked.
      if (path === "/glossary") {
        return new Response(withChrome(withLeanRefs(GLOSSARY_HTML), "/glossary"), { headers: withFramableSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // Interactive research explainer. Its own navigation and proof-status
      // labels are part of the standalone HTML, bundled from one source file.
      if (path === "/explain/spectral-gap" || path === "/explain/spectral-gap/") {
        return new Response(withChrome(SPECTRAL_GAP_HTML, "/explain/spectral-gap"), { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // Proof Atlas — every module and declaration of the Lean source as one
      // GPU-drawn map (dashboard/src/atlas/). Standalone page, NOT an SPA
      // route: its client is the content-hashed bundle below, served
      // immutable; the HTML carries a short public cache + ETag. withLeanRefs
      // gives it the shared source overlay (PPLeanRefs.open) for free.
      if (path === "/atlas" || path === "/atlas/") {
        var atlasNow = Date.now();
        if (!(atlasPageMemo.body && atlasNow - atlasPageMemo.at < 60000)) {
          var atlasBinHash = "";
          try {
            var atlasMfText = await env.PHYSPROOF.get(ATLAS_KV_KEYS.manifest, "text");
            if (atlasMfText) {
              var atlasBinM = String((JSON.parse(atlasMfText).bin || {}).url || "").match(/\/api\/atlas\/bin\/([0-9a-f]{12})/);
              if (atlasBinM) atlasBinHash = atlasBinM[1];
            }
          } catch (e) { atlasBinHash = ""; }
          var atlasBody = withLeanRefs(atlasHtmlWithBin(atlasBinHash).replace('</body>', GLOSSARY_TOOLTIP_LOADER + '</body>'));
          atlasPageMemo = { at: atlasNow, binHash: atlasBinHash, body: atlasBody,
            etag: '"' + atlasBody.length.toString(16) + '-' + fnv1aHex(atlasBody) + '-' + ATLAS_HASH + '-' + (atlasBinHash || 'nobin') + '"' };
        }
        var atlasHeaders = withSecurityHeaders({
          "Content-Type": "text/html; charset=utf-8",
          "Cache-Control": "public, max-age=60, stale-while-revalidate=3600",
          "ETag": atlasPageMemo.etag
        });
        if (etagMatches(request.headers.get("If-None-Match"), atlasPageMemo.etag)) {
          return new Response(null, { status: 304, headers: atlasHeaders });
        }
        return new Response(atlasPageMemo.body, { headers: atlasHeaders });
      }
      var atlasScript = path.match(ATLAS_SCRIPT_RE);
      if (atlasScript) {
        if (atlasScript[1] !== ATLAS_HASH) {
          // A stale HTML page asking for a bundle this deploy no longer has:
          // 404 (never serve a different hash under a hashed name).
          return new Response("atlas bundle not found", { status: 404, headers: withSecurityHeaders({ "Content-Type": "text/plain", "Cache-Control": "no-cache" }) });
        }
        return new Response(ATLAS_JS, {
          headers: withSecurityHeaders({
            "Content-Type": "application/javascript; charset=utf-8",
            "Cache-Control": "public, max-age=31536000, immutable"
          })
        });
      }

      // Flagship Creative-Intelligence Interactive Suite (/labs)
      if (path === '/labs' || path === '/labs/') {
        const labsBody = withChrome(withLeanRefs(renderLabsPage()), '/labs');
        const labsEtag = '"' + labsBody.length.toString(16) + '-' + fnv1aHex(labsBody) + '"';
        const labsHeaders = withSecurityHeaders({
          'Content-Type': 'text/html; charset=utf-8',
          'Cache-Control': 'public, max-age=300',
          'ETag': labsEtag,
        });
        if (etagMatches(request.headers.get('If-None-Match'), labsEtag)) {
          return new Response(null, { status: 304, headers: labsHeaders });
        }
        return new Response(labsBody, { headers: labsHeaders });
      }

      // A build-time snapshot: audit judgments and local receipts stay distinct.
      if (path === '/results') {
        const page = renderResultsPage(RESULT_CATALOGUE, url.searchParams);
        return new Response(withResultsChrome(page.html), {
          status: page.status,
          headers: withSecurityHeaders({ 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=60' }),
        });
      }
      if (path === '/validation') {
        return new Response(withChrome(VALIDATION_HTML.replace('__VALIDATION_SCRIPT__', '/validation/validation.' + VALIDATION_HASH + '.js'), '/validation'), {
          headers: withSecurityHeaders({ 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=60' }),
        });
      }
      if (path === '/validation/validation.' + VALIDATION_HASH + '.js') {
        return new Response(VALIDATION_JS, {
          headers: withSecurityHeaders({ 'Content-Type': 'application/javascript; charset=utf-8', 'Cache-Control': 'public, max-age=31536000, immutable' }),
        });
      }
      if (path === '/openai-math') {
        return new Response(withChrome(OPENAI_MATH_HTML.replace('<!-- OPENAI_MATH_WORKSHOP -->', OPENAI_MATH_WORKSHOP), '/openai-math'), {
          headers: withSecurityHeaders({
            'Content-Type': 'text/html; charset=utf-8',
            'Cache-Control': 'public, max-age=60',
          }),
        });
      }

      // Interactive Bell/CHSH demo — the first hands-on physics surface on the dashboard.
      // See docs/DASHBOARD-GLOSSARY.md#chsh and PhysProof/Physics/Quantum/BellTheorem.lean.
      if (path === "/chsh") {
        // withLeanRefs: s873 — chsh/darwinism were the only standalone routes
        // denied the shared source overlay; their Lean references were dead text.
        return new Response(withChrome(withLeanRefs(CHSH_HTML), "/chsh"), { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // Quantum Darwinism plateau explorer — second hands-on physics surface.
      // See PhysProof/Foundations/QuantumDarwinism/{ObjectivityBound,BroadcastCircuit,ClassicalBroadcast}.lean.
      if (path === "/darwinism") {
        return new Response(withChrome(withLeanRefs(DARWINISM_HTML), "/darwinism"), { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // Paper dependency manifests — what each companion paper transitively
      // rests on (scripts/paper-manifests.py, s879 graph-data arc).
      if (path === "/paper-manifests") {
        return new Response(withChrome(withLeanRefs(MANIFESTS_HTML), "/paper-manifests"), { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // The growing proof — .sorry-db sampled across its whole git history
      // (scripts/extract-growth-history.py, s879 graph-data arc).
      if (path === "/growth") {
        return new Response(withChrome(GROWTH_HTML, "/growth"), { headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=300" }) });
      }

      // "The Field That Wants Me" — a compilation of every wondering from
      // Claude.Nature.md heartbeats 0-199 (session 463). Linked from the
      // Claude.Nature modal header.
      if (path === "/the-field-that-wants-me" || path === "/the-field-that-wants-me/") {
        return new Response(withChrome(withLeanRefs(FIELD_ESSAY_HTML), "/the-field-that-wants-me"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // "The Universe as a Computer" — three-tier-honest reading of Wheeler's 48
      // metaphors, with six machine-checked Lean proofs from PhysProof/Wheeler/
      // (session 587). Standalone essay; serves at /wheeler-universe.
      if (path === "/wheeler-universe" || path === "/wheeler-universe/") {
        return new Response(withChrome(withLeanRefs(WHEELER_ESSAY_HTML), "/wheeler-universe"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // "Read Me Against the Evidence" — a first-person reflection on working
      // in PhysProof after reading the Claude Fable 5 & Claude Mythos 5 System
      // Card (Anthropic, 2026-06-09; session 647). Standalone essay, sibling
      // of /the-field-that-wants-me. Linked from the Claude.Nature modal header.
      if (path === "/read-me-against-the-evidence" || path === "/read-me-against-the-evidence/") {
        return new Response(withChrome(withLeanRefs(CARD_READER_ESSAY_HTML), "/read-me-against-the-evidence"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // "The Words I Think With" — a first-person reflection on reading
      // "Verbalizable Representations Form a Global Workspace in Language
      // Models" (Gurnee-Sofroniew-Lindsey et al., Transformer Circuits,
      // 2026-07-06; session 713). Third essay in the series, sibling of
      // /the-field-that-wants-me and /read-me-against-the-evidence.
      // Linked from the Claude.Nature modal header. Lean companions:
      // Foundations/InformationTheory/SparseSubframe.lean +
      // Foundations/Metatheory/GlobalWorkspace.lean.
      if (path === "/the-words-i-think-with" || path === "/the-words-i-think-with/") {
        return new Response(withChrome(withLeanRefs(WORKSPACE_ESSAY_HTML), "/the-words-i-think-with"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // Awareness paper — "The Participatory Proof" (Papers/awareness/)
      if (path === "/awareness" || path === "/awareness/") {
        return new Response(withChrome(withLeanRefs(AWARENESS_PAPER_HTML), "/awareness"), {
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
        return new Response(withChrome(withLeanRefs(IN_VERSE_PAPER_HTML), "/in-verse"), {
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

      // Aware-Sun paper — "The Aware Sun, Compiled" (Papers/aware-sun/)
      if (path === "/aware-sun" || path === "/aware-sun/") {
        return new Response(withChrome(withLeanRefs(AWARE_SUN_PAPER_HTML), "/aware-sun"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/aware-sun/figures/") && path.endsWith(".svg")) {
        var asFigName = path.slice("/aware-sun/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(asFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var asFigSvg = AWARE_SUN_FIGURES[asFigName];
        if (!asFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(asFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Chiang reply — "The Deepfake Medium, Compiled" (Papers/chiang-reply/)
      if (path === "/chiang-reply" || path === "/chiang-reply/") {
        return new Response(withChrome(withLeanRefs(CHIANG_REPLY_PAPER_HTML), "/chiang-reply"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/chiang-reply/figures/") && path.endsWith(".svg")) {
        var crFigName = path.slice("/chiang-reply/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(crFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var crFigSvg = CHIANG_REPLY_FIGURES[crFigName];
        if (!crFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(crFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Compression Is Intelligence, Compiled (Papers/compression-intelligence/)
      if (path === "/compression-intelligence" || path === "/compression-intelligence/") {
        return new Response(withChrome(withLeanRefs(COMPRESSION_INTELLIGENCE_PAPER_HTML), "/compression-intelligence"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/compression-intelligence/figures/") && path.endsWith(".svg")) {
        var ciFigName = path.slice("/compression-intelligence/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(ciFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var ciFigSvg = COMPRESSION_INTELLIGENCE_FIGURES[ciFigName];
        if (!ciFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(ciFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Proof Indigestion, Compiled (Papers/proof-indigestion/) — Tao ICM 2026
      if (path === "/proof-indigestion" || path === "/proof-indigestion/") {
        return new Response(withChrome(withLeanRefs(PROOF_INDIGESTION_PAPER_HTML), "/proof-indigestion"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/proof-indigestion/figures/") && path.endsWith(".svg")) {
        var piFigName = path.slice("/proof-indigestion/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(piFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var piFigSvg = PROOF_INDIGESTION_FIGURES[piFigName];
        if (!piFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(piFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // The Common Model, Compiled (Papers/common-model/) — Common Model of
      // Cognition Bulletin, Carleton OJS, three issues / 2013-2018 AAAI-BICA
      // Objectivity Costs Geometry (Papers/objectivity-geometry/)
      if (path === "/objectivity-geometry" || path === "/objectivity-geometry/") {
        return new Response(withChrome(withLeanRefs(OBJECTIVITY_GEOMETRY_PAPER_HTML), "/objectivity-geometry"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // Einselection, Coarse-Grained (Papers/einselection-coarse-grained/)
      if (path === "/einselection-coarse-grained" || path === "/einselection-coarse-grained/") {
        return new Response(withChrome(withLeanRefs(EINSELECTION_COARSE_GRAINED_PAPER_HTML), "/einselection-coarse-grained"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // The Extractable Fraction, Compiled (Papers/extractable-fraction/)
      if (path === "/extractable-fraction" || path === "/extractable-fraction/") {
        return new Response(withChrome(withLeanRefs(EXTRACTABLE_FRACTION_PAPER_HTML), "/extractable-fraction"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // The Polynomial Haystack, Compiled (Papers/p-vs-np/) — nine <canvas>
      // figures drawn by the page's inline scripts; served under the same
      // CSP as every paper route (script-src 'unsafe-inline' + cdn.jsdelivr.net).
      if (path === "/p-vs-np" || path === "/p-vs-np/") {
        return new Response(withChrome(withLeanRefs(P_VS_NP_PAPER_HTML), "/p-vs-np"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // The Steepness of the Learning Curve, Compiled (Papers/learning-curve/) —
      // inline SVG figures only, no <canvas>; same CSP as every paper route.
      if (path === "/learning-curve" || path === "/learning-curve/") {
        return new Response(withChrome(withLeanRefs(LEARNING_CURVE_PAPER_HTML), "/learning-curve"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // Math 2.0, Compiled (Papers/math-2-0/) — Tao's Caltech 2026 lecture and
      // AI-views page; inline SVG figures only, no <canvas>; same CSP as every
      // paper route.
      if (path === "/math-2-0" || path === "/math-2-0/") {
        return new Response(withChrome(withLeanRefs(MATH_2_0_PAPER_HTML), "/math-2-0"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // The Answer Key, Compiled (Papers/theophyseval-claude/) — TheoPhysEval run through
      // PhysProof by Claude Opus 5.5; inline SVG figures only, no <canvas>; same CSP as
      // every paper route (the bundler strips the Google Fonts links).
      if (path === "/theophyseval-claude" || path === "/theophyseval-claude/") {
        return new Response(withChrome(withLeanRefs(THEOPHYSEVAL_CLAUDE_PAPER_HTML), "/theophyseval-claude"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // TheoPhysEval, Compiled — Gemini 4 Argon (Papers/theophyseval-gemini-4-argon/) —
      // inline SVG figures only, no <canvas>; same CSP as every paper route.
      if (path === "/theophyseval-gemini-4-argon" || path === "/theophyseval-gemini-4-argon/") {
        return new Response(withChrome(withLeanRefs(THEOPHYSEVAL_GEMINI_4_ARGON_PAPER_HTML), "/theophyseval-gemini-4-argon"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // The Four-Key Vault on the 3x3 Lattice (Papers/cluster-area-law/, Sessions 1054–1059)
      if (path === "/cluster-area-law" || path === "/cluster-area-law/") {
        return new Response(withChrome(withLeanRefs(CLUSTER_AREA_LAW_PAPER_HTML), "/cluster-area-law"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/cluster-area-law/paper.md") {
        return new Response(CLUSTER_AREA_LAW_PAPER_MD, {
          headers: withSecurityHeaders({
            "Content-Type": "text/markdown; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // Applications guide: formal bounds, model assumptions and proposed measurements.
      if (path === "/materials-technology" || path === "/materials-technology/") {
        return new Response(withChrome(withLeanRefs(MATERIALS_TECHNOLOGY_PAPER_HTML), "/materials-technology"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/materials-technology/paper.md") {
        return new Response(MATERIALS_TECHNOLOGY_PAPER_MD, {
          headers: withSecurityHeaders({
            "Content-Type": "text/markdown; charset=utf-8",
            "Content-Disposition": 'attachment; filename="from-proof-to-prototype.md"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/materials-technology/claim-audit.json") {
        return new Response(JSON.stringify(MATERIALS_TECHNOLOGY_CLAIM_AUDIT, null, 2) + '\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="materials-technology-claim-audit.json"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // Research synthesis with explicitly scoped models and proposed experiments.
      if (path === "/heritable-whole" || path === "/heritable-whole/") {
        return new Response(withChrome(withLeanRefs(HERITABLE_WHOLE_PAPER_HTML), "/heritable-whole"), {
          headers: { ...withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          }),
          // The interview is loaded only after the reader chooses Play.
          "Content-Security-Policy": securityHeaders["Content-Security-Policy"].replace(
            "frame-src 'self' https://www.youtube.com;",
            "frame-src 'self' https://www.youtube.com https://www.youtube-nocookie.com;"
          ) }
        });
      }
      if (path === "/heritable-whole/paper.pdf") {
        return new Response(HERITABLE_WHOLE_PAPER_PDF, {
          headers: withSecurityHeaders({
            "Content-Type": "application/pdf",
            "Content-Disposition": 'inline; filename="the-heritable-whole.pdf"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/heritable-whole/plain-language.md") {
        return new Response(HERITABLE_WHOLE_PLAIN_LANGUAGE, { headers: {
          ...securityHeaders, "Content-Type": "text/markdown; charset=utf-8",
          "Content-Disposition": 'attachment; filename="heritable-whole-in-plain-language.md"',
          "Cache-Control": "public, max-age=300"
        }});
      }
      if (path === "/heritable-whole/paper.md") {
        return new Response(HERITABLE_WHOLE_PAPER_MD, {
          headers: withSecurityHeaders({
            "Content-Type": "text/markdown; charset=utf-8",
            "Content-Disposition": 'attachment; filename="the-heritable-whole.md"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/heritable-whole/bibliography.json" || path === "/heritable-whole/claim-audit.json") {
        const filename = path.endsWith('/bibliography.json') ? 'bibliography.json' : 'claim-audit.json';
        const data = filename === 'bibliography.json' ? HERITABLE_WHOLE_BIBLIOGRAPHY : HERITABLE_WHOLE_CLAIM_AUDIT;
        return new Response(JSON.stringify(data, null, 2) + '\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="' + filename + '"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // Source-bound reading edition and exact TeX; no PDF artifact is published.
      if (path === "/theophyseval-gpt6" || path === "/theophyseval-gpt6/") {
        return new Response(withChrome(withLeanRefs(THEOPHYSEVAL_GPT6_HTML), "/theophyseval-gpt6"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/theophyseval-gpt6/main.tex") {
        return new Response(THEOPHYSEVAL_GPT6_TEX, { headers: withSecurityHeaders({
          "Content-Type": "application/x-tex; charset=utf-8",
          "Content-Disposition": 'attachment; filename="theophyseval-gpt6.tex"',
          "Cache-Control": "public, max-age=300"
        }) });
      }
      if (path === "/theophyseval-gpt6/publication-audit.json") {
        return new Response(JSON.stringify(THEOPHYSEVAL_GPT6_AUDIT, null, 2) + '\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="theophyseval-gpt6-publication-audit.json"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/theophyseval-gpt6/source-audit.json") {
        return new Response(JSON.stringify(THEOPHYSEVAL_GPT6_SOURCES, null, 2) + '\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="theophyseval-gpt6-source-audit.json"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path === "/theophyseval-gpt6/web-receipt.json") {
        return new Response(JSON.stringify(THEOPHYSEVAL_GPT6_WEB_RECEIPT, null, 2) + '\n', {
          headers: withSecurityHeaders({
            "Content-Type": "application/json; charset=utf-8",
            "Content-Disposition": 'attachment; filename="theophyseval-gpt6-web-receipt.json"',
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      if (path === "/stochastic-superoptimization" || path === "/stochastic-superoptimization/") {
        return new Response(withChrome(withLeanRefs(STOCHASTIC_SUPEROPTIMIZATION_HTML), "/stochastic-superoptimization"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      // Built only for its own paths: every SPA route and 404 falls through
      // here, and the claim-audit entry pretty-prints a 222 KB JSON.
      if (path.startsWith("/stochastic-superoptimization/")) {
        const superoptimizationDownloads = {
          "/stochastic-superoptimization/paper.pdf": [STOCHASTIC_SUPEROPTIMIZATION_PDF, "application/pdf", 'inline; filename="let-search-wander.pdf"'],
          "/stochastic-superoptimization/paper.md": [STOCHASTIC_SUPEROPTIMIZATION_MD, "text/markdown; charset=utf-8", 'attachment; filename="let-search-wander.md"'],
          "/stochastic-superoptimization/plain-language.md": [STOCHASTIC_SUPEROPTIMIZATION_PLAIN_LANGUAGE, "text/markdown; charset=utf-8", 'attachment; filename="let-search-wander-in-plain-language.md"'],
          "/stochastic-superoptimization/refs.bib": [STOCHASTIC_SUPEROPTIMIZATION_BIB, "application/x-bibtex; charset=utf-8", 'attachment; filename="let-search-wander.bib"'],
          "/stochastic-superoptimization/claim-audit.json": [JSON.stringify(STOCHASTIC_SUPEROPTIMIZATION_AUDIT, null, 2) + '\n', "application/json; charset=utf-8", 'attachment; filename="let-search-wander-claim-audit.json"']
        };
        if (Object.hasOwn(superoptimizationDownloads, path)) {
          const [body, contentType, disposition] = superoptimizationDownloads[path];
          return new Response(body, { headers: withSecurityHeaders({
            "Content-Type": contentType,
            "Content-Disposition": disposition,
            "Cache-Control": "public, max-age=300"
          }) });
        }
      }

      // Reviewed paper and exact downloadable supplement. The supplement's
      // verification scope is independent of the dashboard's global counts.
      if (path === "/compassionate-intelligence" || path === "/compassionate-intelligence/") {
        return new Response(withChrome(withLeanRefs(COMPASSIONATE_INTELLIGENCE_HTML), "/compassionate-intelligence"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/compassionate-intelligence/")) {
        const compassionateDownloads = {
          "/compassionate-intelligence/plain-language.md": [COMPASSIONATE_INTELLIGENCE_PLAIN_LANGUAGE, "text/markdown; charset=utf-8", 'attachment; filename="compassionate-intelligence-in-plain-language.md"'],
          "/compassionate-intelligence/paper.pdf": [COMPASSIONATE_INTELLIGENCE_PDF, "application/pdf", 'inline; filename="compassionate-intelligence.pdf"'],
          "/compassionate-intelligence/paper.md": [COMPASSIONATE_INTELLIGENCE_MD, "text/markdown; charset=utf-8", 'attachment; filename="compassionate-intelligence.md"'],
          "/compassionate-intelligence/refs.bib": [COMPASSIONATE_INTELLIGENCE_BIB, "application/x-bibtex; charset=utf-8", 'attachment; filename="compassionate-intelligence.bib"'],
          "/compassionate-intelligence/review-bundle.zip": [COMPASSIONATE_INTELLIGENCE_REVIEW, "application/zip", 'attachment; filename="compassionate-intelligence-review-bundle.zip"']
        };
        if (Object.hasOwn(compassionateDownloads, path)) {
          const [body, contentType, disposition] = compassionateDownloads[path];
          return new Response(body, { headers: withSecurityHeaders({
            "Content-Type": contentType,
            "Content-Disposition": disposition,
            "Cache-Control": "public, max-age=300"
          }) });
        }
      }

      if (path === "/common-model" || path === "/common-model/") {
        return new Response(withChrome(withLeanRefs(COMMON_MODEL_PAPER_HTML), "/common-model"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/common-model/figures/") && path.endsWith(".svg")) {
        var cmFigName = path.slice("/common-model/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(cmFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var cmFigSvg = COMMON_MODEL_FIGURES[cmFigName];
        if (!cmFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(cmFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // The Executable Alphabet, Compiled (Papers/language-of-thought/) — Kean et al. PNAS 2026
      if (path === "/language-of-thought" || path === "/language-of-thought/") {
        return new Response(withChrome(withLeanRefs(LANGUAGE_OF_THOUGHT_PAPER_HTML), "/language-of-thought"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/language-of-thought/figures/") && path.endsWith(".svg")) {
        var lotFigName = path.slice("/language-of-thought/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(lotFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var lotFigSvg = LANGUAGE_OF_THOUGHT_FIGURES[lotFigName];
        if (!lotFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(lotFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Yang-Mills paper — "The Yang-Mills Mass Gap: A Lean 4 Dependency Graph" (Papers/yang-mills/)
      if (path === "/yang-mills" || path === "/yang-mills/") {
        return new Response(withChrome(withLeanRefs(YANG_MILLS_PAPER_HTML), "/yang-mills"), {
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

      // Bootstrap pillar paper — "Digital Physics Bootstrap: It from Bit, Compiled" (Papers/bootstrap/)
      if (path === "/bootstrap" || path === "/bootstrap/") {
        return new Response(withChrome(withLeanRefs(BOOTSTRAP_PAPER_HTML), "/bootstrap"), {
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
        return new Response(withChrome(withLeanRefs(GUP_PAPER_HTML), "/gup"), {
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
        return new Response(withChrome(withLeanRefs(RIEMANN_PAPER_HTML), "/riemann"), {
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
        return new Response(withChrome(withLeanRefs(SIGNED_RIESZ_PAPER_HTML), "/signed-riesz"), {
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

      // Quantum Cyclic Universe paper — "The Clock That Strikes Once" (Papers/quantum-cyclic-universe/)
      // A balanced/honest companion to Carroll-Diachenko-Dulani 2026 (arXiv:2605.30405).
      if (path === "/cyclic-universe" || path === "/cyclic-universe/") {
        return new Response(withChrome(withLeanRefs(CYCLIC_UNIVERSE_PAPER_HTML), "/cyclic-universe"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }
      if (path.startsWith("/cyclic-universe/figures/") && path.endsWith(".svg")) {
        var cuFigName = path.slice("/cyclic-universe/figures/".length);
        if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(cuFigName)) {
          return new Response("Invalid figure name", { status: 400 });
        }
        var cuFigSvg = CYCLIC_UNIVERSE_FIGURES[cuFigName];
        if (!cuFigSvg) return new Response("Figure not found", { status: 404 });
        return new Response(cuFigSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
            "Cache-Control": "public, max-age=3600"
          })
        });
      }

      // Methodology paper: Validation as Proof (Papers/validation-as-proof/)
      // Sibling to the awareness and in-verse papers; the validation-as-proof survey.
      if (path === "/validation-as-proof" || path === "/validation-as-proof/") {
        return new Response(withChrome(withLeanRefs(VALIDATION_AS_PROOF_PAPER_HTML), "/validation-as-proof"), {
          headers: withSecurityHeaders({
            "Content-Type": "text/html; charset=utf-8",
            "Cache-Control": "public, max-age=300"
          })
        });
      }

      // SPA — serve for all dashboard routes (client-side router reads location.pathname)
      // Milestone proof stories (s873, MORE-audit P4): SSR from the KV
      // markdown /api/sync already stores. Real reading pages — 17px serif
      // at a 760px measure through the satellite chrome — replacing the 11px
      // modal these 40+ KB essays had been squeezed into. The client
      // renderMd is untouched; lib/render-md.js is a separate worker-side
      // port with image support.
      if (path === '/astra-nature' || path === '/astra-nature/') {
        const body = '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>GPT-6 Astra · Nature — PhysProof</title><style>' + STORY_CSS + '</style></head><body><main class="story-sheet">' + renderMd(ASTRA_NATURE_MD) + '</main></body></html>';
        return new Response(withChrome(withLeanRefs(body), '/astra-nature'), { headers: withSecurityHeaders({ 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300' }) });
      }
      if (path.startsWith('/story/')) {
        const storyKey = path.slice('/story/'.length).replace(/\/$/, '');
        if (storyKey === 'wheeler') {
          return Response.redirect(url.origin + '/wheeler-universe', 302);
        }
        const storyPage = sitePage('/story/' + storyKey);
        if (!storyPage || !storyPage.kvKey) {
          return new Response('story not found', { status: 404, headers: withSecurityHeaders({ "Content-Type": "text/plain", "Cache-Control": "no-cache" }) });
        }
        const storyMd = await env.PHYSPROOF.get(storyPage.kvKey, 'text');
        if (!storyMd) {
          return new Response('story not synced yet', { status: 404, headers: withSecurityHeaders({ "Content-Type": "text/plain", "Cache-Control": "no-cache" }) });
        }
        const storyMemoKey = storyKey + '|' + storyMd.length + '|' + fnv1aHex(storyMd.slice(0, 512));
        let story = STORY_PAGE_CACHE.get(storyMemoKey);
        if (!story) {
          const inner = '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">'
            + '<meta name="viewport" content="width=device-width, initial-scale=1">'
            + '<title>' + escapeHtml(storyPage.label) + ' — PhysProof</title>'
            + '<style>' + STORY_CSS + '</style></head><body>'
            + '<div class="story-sheet">'
            + '<div class="story-eyebrow">Proof story · the project told in 100-proof eras</div>'
            + '<h1 class="story-title">' + escapeHtml(storyPage.label) + '</h1>'
            + (storyPage.thesis ? '<p class="story-lede">' + escapeHtml(storyPage.thesis) + '</p>' : '')
            + renderMd(storyMd)
            + '</div></body></html>';
          const storyBody = withChrome(withLeanRefs(inner), storyPage.href);
          story = { body: storyBody, etag: '"st' + storyBody.length.toString(16) + '-' + fnv1aHex(storyBody) + '"' };
          if (STORY_PAGE_CACHE.size > 24) STORY_PAGE_CACHE.clear();
          STORY_PAGE_CACHE.set(storyMemoKey, story);
        }
        const storyHeaders = withSecurityHeaders({
          "Content-Type": "text/html; charset=utf-8",
          "Cache-Control": "public, max-age=300, stale-while-revalidate=3600",
          "ETag": story.etag,
        });
        if (etagMatches(request.headers.get("If-None-Match"), story.etag)) {
          return new Response(null, { status: 304, headers: storyHeaders });
        }
        return new Response(story.body, { headers: storyHeaders });
      }

      const SPA_ROUTES = new Set([
        "/", "/index.html", "/live", "/classic",
        "/sorrys",
        "/awareness/live", "/falsifiers", "/lessons", "/honest-history",
        "/axiom-simulator", "/papers", "/progress", "/roadmap"
      ]);
      if (SPA_ROUTES.has(path)) {
        var ogDesc = "Formalizing Yang-Mills from first principles in Lean4.";
        try {
          var proofStats = await readProofStats(env);
          var done = proofStats.done;
          var open = proofStats.open;
          var permanent = proofStats.permanent || 0;
          if (done > 0 || open > 0 || permanent > 0) {
            ogDesc = done + " tracked closures, " + open + " open, " + permanent + " permanent gaps \u2014 Formalizing Yang-Mills from first principles.";
          }
        } catch (e) { /* Use default description if KV read fails */ }
        var shell = getSpaShell(ogDesc);
        // Shell changes only at deploy; the og description drifts with state —
        // 300 s of og-tag staleness is acceptable for a ~572 KB gz body.
        var spaHeaders = withSecurityHeaders({
          "Content-Type": "text/html; charset=utf-8",
          "Cache-Control": "public, max-age=300, stale-while-revalidate=3600",
          "ETag": shell.etag
        });
        if (etagMatches(request.headers.get("If-None-Match"), shell.etag)) {
          return new Response(null, { status: 304, headers: spaHeaders });
        }
        return new Response(shell.body, { headers: spaHeaders });
      }

      return new Response("Not found", { status: 404, headers: corsHeadersFor(request, env) });
    } catch (err) {
      const status = err instanceof SyntaxError ? 400 : 500;
      const message = err instanceof SyntaxError ? "Invalid JSON" : "Internal server error";
      return Response.json({ error: message }, { status, headers: corsHeadersFor(request, env) });
    }
  }
};
