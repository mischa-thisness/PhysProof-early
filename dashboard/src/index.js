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
import SHIKI_LEAN_JS from 'shiki:client';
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
// Self-hosted Shiki for the Lean viewer (src/lib/shiki-lean.js). The version
// in the path is the pinned `shiki` devDependency; client-app.js imports it.
const SHIKI_LEAN_PATH = '/vendor/shiki-lean-3.4.2.js';
let shikiLeanEtag = null;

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
    // Serve inline <script> on GET / so scripts/deploy-dashboard.sh Layer 2
    // extracts the main inline <script> (>=1000 chars) and runs V8 syntax check,
    // while /assets/app.<hash>.js and .css routes remain served alongside.
    var body = buildSpaHtml({ ogDescription: ogDesc });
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

// Declarative static/paper/tool HTML route table (Audit §5.3).
// Preserves exact-only vs trailing-slash matching, satellite chrome, Lean
// source-overlay injection, framable CSP, YouTube nocookie CSP, and ETag support.
export const STATIC_PAGE_ROUTES = [
  { path: "/glossary", slash: false, html: () => GLOSSARY_HTML, leanRefs: true, framable: true, maxAge: 300 },
  { path: "/explain/spectral-gap", slash: true, html: () => SPECTRAL_GAP_HTML, leanRefs: false, maxAge: 300 },
  { path: "/labs", slash: true, html: () => renderLabsPage(), leanRefs: true, maxAge: 300, etag: true },
  { path: "/validation", slash: false, html: () => VALIDATION_HTML.replace("__VALIDATION_SCRIPT__", "/validation/validation." + VALIDATION_HASH + ".js"), leanRefs: false, maxAge: 60 },
  { path: "/openai-math", slash: false, html: () => OPENAI_MATH_HTML.replace("<!-- OPENAI_MATH_WORKSHOP -->", OPENAI_MATH_WORKSHOP), leanRefs: false, maxAge: 60 },
  { path: "/chsh", slash: false, html: () => CHSH_HTML, leanRefs: true, maxAge: 300 },
  { path: "/darwinism", slash: false, html: () => DARWINISM_HTML, leanRefs: true, maxAge: 300 },
  { path: "/paper-manifests", slash: false, html: () => MANIFESTS_HTML, leanRefs: true, maxAge: 300 },
  { path: "/growth", slash: false, html: () => GROWTH_HTML, leanRefs: false, maxAge: 300 },
  { path: "/the-field-that-wants-me", slash: true, html: () => FIELD_ESSAY_HTML, leanRefs: true, maxAge: 300 },
  { path: "/wheeler-universe", slash: true, html: () => WHEELER_ESSAY_HTML, leanRefs: true, maxAge: 300 },
  { path: "/read-me-against-the-evidence", slash: true, html: () => CARD_READER_ESSAY_HTML, leanRefs: true, maxAge: 300 },
  { path: "/the-words-i-think-with", slash: true, html: () => WORKSPACE_ESSAY_HTML, leanRefs: true, maxAge: 300 },
  { path: "/awareness", slash: true, html: () => AWARENESS_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/in-verse", slash: true, html: () => IN_VERSE_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/aware-sun", slash: true, html: () => AWARE_SUN_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/chiang-reply", slash: true, html: () => CHIANG_REPLY_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/compression-intelligence", slash: true, html: () => COMPRESSION_INTELLIGENCE_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/proof-indigestion", slash: true, html: () => PROOF_INDIGESTION_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/objectivity-geometry", slash: true, html: () => OBJECTIVITY_GEOMETRY_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/einselection-coarse-grained", slash: true, html: () => EINSELECTION_COARSE_GRAINED_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/extractable-fraction", slash: true, html: () => EXTRACTABLE_FRACTION_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/p-vs-np", slash: true, html: () => P_VS_NP_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/learning-curve", slash: true, html: () => LEARNING_CURVE_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/math-2-0", slash: true, html: () => MATH_2_0_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/theophyseval-claude", slash: true, html: () => THEOPHYSEVAL_CLAUDE_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/theophyseval-gemini-4-argon", slash: true, html: () => THEOPHYSEVAL_GEMINI_4_ARGON_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/cluster-area-law", slash: true, html: () => CLUSTER_AREA_LAW_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/materials-technology", slash: true, html: () => MATERIALS_TECHNOLOGY_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/heritable-whole", slash: true, html: () => HERITABLE_WHOLE_PAPER_HTML, leanRefs: true, maxAge: 300, youtubeNoCookie: true },
  { path: "/theophyseval-gpt6", slash: true, html: () => THEOPHYSEVAL_GPT6_HTML, leanRefs: true, maxAge: 300 },
  { path: "/stochastic-superoptimization", slash: true, html: () => STOCHASTIC_SUPEROPTIMIZATION_HTML, leanRefs: true, maxAge: 300 },
  { path: "/compassionate-intelligence", slash: true, html: () => COMPASSIONATE_INTELLIGENCE_HTML, leanRefs: true, maxAge: 300 },
  { path: "/common-model", slash: true, html: () => COMMON_MODEL_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/language-of-thought", slash: true, html: () => LANGUAGE_OF_THOUGHT_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/yang-mills", slash: true, html: () => YANG_MILLS_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/bootstrap", slash: true, html: () => BOOTSTRAP_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/gup", slash: true, html: () => GUP_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/riemann", slash: true, html: () => RIEMANN_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/signed-riesz", slash: true, html: () => SIGNED_RIESZ_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/cyclic-universe", slash: true, html: () => CYCLIC_UNIVERSE_PAPER_HTML, leanRefs: true, maxAge: 300 },
  { path: "/validation-as-proof", slash: true, html: () => VALIDATION_AS_PROOF_PAPER_HTML, leanRefs: true, maxAge: 300 },
  {
    path: "/astra-nature",
    slash: true,
    html: () => '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>GPT-6 Astra \u00b7 Nature \u2014 PhysProof</title><style>' + STORY_CSS + '</style></head><body><main class="story-sheet">' + renderMd(ASTRA_NATURE_MD) + '</main></body></html>',
    leanRefs: true,
    maxAge: 300,
  },
];

const STATIC_ROUTE_MAP = new Map();
for (const route of STATIC_PAGE_ROUTES) {
  STATIC_ROUTE_MAP.set(route.path, route);
  if (route.slash) STATIC_ROUTE_MAP.set(route.path + "/", route);
}

const FIGURE_BUNDLES = {
  "/awareness/figures/": AWARENESS_FIGURES,
  "/in-verse/figures/": IN_VERSE_FIGURES,
  "/aware-sun/figures/": AWARE_SUN_FIGURES,
  "/chiang-reply/figures/": CHIANG_REPLY_FIGURES,
  "/compression-intelligence/figures/": COMPRESSION_INTELLIGENCE_FIGURES,
  "/proof-indigestion/figures/": PROOF_INDIGESTION_FIGURES,
  "/common-model/figures/": COMMON_MODEL_FIGURES,
  "/language-of-thought/figures/": LANGUAGE_OF_THOUGHT_FIGURES,
  "/yang-mills/figures/": YANG_MILLS_FIGURES,
  "/bootstrap/figures/": BOOTSTRAP_FIGURES,
  "/gup/figures/": GUP_FIGURES,
  "/riemann/figures/": RIEMANN_FIGURES,
  "/signed-riesz/figures/": SIGNED_RIESZ_FIGURES,
  "/cyclic-universe/figures/": CYCLIC_UNIVERSE_FIGURES,
};
const FIGURE_PREFIXES = Object.keys(FIGURE_BUNDLES);

const SUPPLEMENT_ROUTES = new Map([
  ["/cluster-area-law/paper.md", () => [CLUSTER_AREA_LAW_PAPER_MD, "text/markdown; charset=utf-8", null]],
  ["/materials-technology/paper.md", () => [MATERIALS_TECHNOLOGY_PAPER_MD, "text/markdown; charset=utf-8", 'attachment; filename="from-proof-to-prototype.md"']],
  ["/materials-technology/claim-audit.json", () => [JSON.stringify(MATERIALS_TECHNOLOGY_CLAIM_AUDIT, null, 2) + "\n", "application/json; charset=utf-8", 'attachment; filename="materials-technology-claim-audit.json"']],
  ["/heritable-whole/paper.pdf", () => [HERITABLE_WHOLE_PAPER_PDF, "application/pdf", 'inline; filename="the-heritable-whole.pdf"']],
  ["/heritable-whole/plain-language.md", () => [HERITABLE_WHOLE_PLAIN_LANGUAGE, "text/markdown; charset=utf-8", 'attachment; filename="heritable-whole-in-plain-language.md"']],
  ["/heritable-whole/paper.md", () => [HERITABLE_WHOLE_PAPER_MD, "text/markdown; charset=utf-8", 'attachment; filename="the-heritable-whole.md"']],
  ["/heritable-whole/bibliography.json", () => [JSON.stringify(HERITABLE_WHOLE_BIBLIOGRAPHY, null, 2) + "\n", "application/json; charset=utf-8", 'attachment; filename="bibliography.json"']],
  ["/heritable-whole/claim-audit.json", () => [JSON.stringify(HERITABLE_WHOLE_CLAIM_AUDIT, null, 2) + "\n", "application/json; charset=utf-8", 'attachment; filename="claim-audit.json"']],
  ["/theophyseval-gpt6/main.tex", () => [THEOPHYSEVAL_GPT6_TEX, "application/x-tex; charset=utf-8", 'attachment; filename="theophyseval-gpt6.tex"']],
  ["/theophyseval-gpt6/publication-audit.json", () => [JSON.stringify(THEOPHYSEVAL_GPT6_AUDIT, null, 2) + "\n", "application/json; charset=utf-8", 'attachment; filename="theophyseval-gpt6-publication-audit.json"']],
  ["/theophyseval-gpt6/source-audit.json", () => [JSON.stringify(THEOPHYSEVAL_GPT6_SOURCES, null, 2) + "\n", "application/json; charset=utf-8", 'attachment; filename="theophyseval-gpt6-source-audit.json"']],
  ["/theophyseval-gpt6/web-receipt.json", () => [JSON.stringify(THEOPHYSEVAL_GPT6_WEB_RECEIPT, null, 2) + "\n", "application/json; charset=utf-8", 'attachment; filename="theophyseval-gpt6-web-receipt.json"']],
  ["/stochastic-superoptimization/paper.pdf", () => [STOCHASTIC_SUPEROPTIMIZATION_PDF, "application/pdf", 'inline; filename="let-search-wander.pdf"']],
  ["/stochastic-superoptimization/paper.md", () => [STOCHASTIC_SUPEROPTIMIZATION_MD, "text/markdown; charset=utf-8", 'attachment; filename="let-search-wander.md"']],
  ["/stochastic-superoptimization/plain-language.md", () => [STOCHASTIC_SUPEROPTIMIZATION_PLAIN_LANGUAGE, "text/markdown; charset=utf-8", 'attachment; filename="let-search-wander-in-plain-language.md"']],
  ["/stochastic-superoptimization/refs.bib", () => [STOCHASTIC_SUPEROPTIMIZATION_BIB, "application/x-bibtex; charset=utf-8", 'attachment; filename="let-search-wander.bib"']],
  ["/stochastic-superoptimization/claim-audit.json", () => [JSON.stringify(STOCHASTIC_SUPEROPTIMIZATION_AUDIT, null, 2) + "\n", "application/json; charset=utf-8", 'attachment; filename="let-search-wander-claim-audit.json"']],
  ["/compassionate-intelligence/plain-language.md", () => [COMPASSIONATE_INTELLIGENCE_PLAIN_LANGUAGE, "text/markdown; charset=utf-8", 'attachment; filename="compassionate-intelligence-in-plain-language.md"']],
  ["/compassionate-intelligence/paper.pdf", () => [COMPASSIONATE_INTELLIGENCE_PDF, "application/pdf", 'inline; filename="compassionate-intelligence.pdf"']],
  ["/compassionate-intelligence/paper.md", () => [COMPASSIONATE_INTELLIGENCE_MD, "text/markdown; charset=utf-8", 'attachment; filename="compassionate-intelligence.md"']],
  ["/compassionate-intelligence/refs.bib", () => [COMPASSIONATE_INTELLIGENCE_BIB, "application/x-bibtex; charset=utf-8", 'attachment; filename="compassionate-intelligence.bib"']],
  ["/compassionate-intelligence/review-bundle.zip", () => [COMPASSIONATE_INTELLIGENCE_REVIEW, "application/zip", 'attachment; filename="compassionate-intelligence-review-bundle.zip"']],
]);

const SPA_ROUTES = new Set([
  "/", "/index.html", "/live", "/classic",
  "/sorrys",
  "/awareness/live", "/falsifiers", "/lessons", "/honest-history",
  "/axiom-simulator", "/papers", "/progress", "/roadmap",
]);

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
      if (path === SHIKI_LEAN_PATH) {
        if (!shikiLeanEtag) {
          shikiLeanEtag = '"' + SHIKI_LEAN_JS.length.toString(16) + '-' + fnv1aHex(SHIKI_LEAN_JS) + '"';
        }
        const headers = withSecurityHeaders({
          'Content-Type': 'application/javascript; charset=utf-8',
          'Cache-Control': 'public, max-age=3600, must-revalidate',
          'ETag': shikiLeanEtag,
        });
        return etagMatches(request.headers.get('If-None-Match'), shikiLeanEtag)
          ? new Response(null, { status: 304, headers }) : new Response(SHIKI_LEAN_JS, { headers });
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
          return new Response("atlas bundle not found", { status: 404, headers: withSecurityHeaders({ "Content-Type": "text/plain", "Cache-Control": "no-cache" }) });
        }
        return new Response(ATLAS_JS, {
          headers: withSecurityHeaders({
            "Content-Type": "application/javascript; charset=utf-8",
            "Cache-Control": "public, max-age=31536000, immutable"
          })
        });
      }

      // A build-time snapshot: audit judgments and local receipts stay distinct.
      // Supports both /results?declaration=<name> and /results/<slug>.
      if (path === "/results" || (path.startsWith("/results/") && path.length > 9)) {
        let resultParams = url.searchParams;
        if (path.startsWith("/results/") && !url.searchParams.has("declaration")) {
          resultParams = new URLSearchParams(url.searchParams);
          let slug = path.slice(9).replace(/\/$/, "");
          try { slug = decodeURIComponent(slug); } catch (_) { /* keep raw */ }
          if (slug) resultParams.set("declaration", slug);
        }
        const page = renderResultsPage(RESULT_CATALOGUE, resultParams);
        return new Response(withResultsChrome(page.html), {
          status: page.status,
          headers: withSecurityHeaders({ "Content-Type": "text/html; charset=utf-8", "Cache-Control": "public, max-age=60" }),
        });
      }
      if (path === "/validation/validation." + VALIDATION_HASH + ".js") {
        return new Response(VALIDATION_JS, {
          headers: withSecurityHeaders({ "Content-Type": "application/javascript; charset=utf-8", "Cache-Control": "public, max-age=31536000, immutable" }),
        });
      }

      // Declarative static/paper/tool HTML routes (STATIC_PAGE_ROUTES).
      const staticRoute = STATIC_ROUTE_MAP.get(path);
      if (staticRoute) {
        const rawHtml = staticRoute.html();
        const body = withChrome(staticRoute.leanRefs ? withLeanRefs(rawHtml) : rawHtml, staticRoute.path);
        const baseHeaders = {
          "Content-Type": "text/html; charset=utf-8",
          "Cache-Control": "public, max-age=" + staticRoute.maxAge,
        };
        if (staticRoute.etag) {
          baseHeaders.ETag = '"' + body.length.toString(16) + "-" + fnv1aHex(body) + '"';
        }
        let headers = staticRoute.framable
          ? withFramableSecurityHeaders(baseHeaders)
          : withSecurityHeaders(baseHeaders);
        if (staticRoute.youtubeNoCookie) {
          headers = {
            ...headers,
            "Content-Security-Policy": securityHeaders["Content-Security-Policy"].replace(
              "frame-src 'self' https://www.youtube.com;",
              "frame-src 'self' https://www.youtube.com https://www.youtube-nocookie.com;"
            ),
          };
        }
        if (staticRoute.etag && etagMatches(request.headers.get("If-None-Match"), baseHeaders.ETag)) {
          return new Response(null, { status: 304, headers });
        }
        return new Response(body, { headers });
      }

      // Declarative paper figure SVG bundles (/paper/figures/*.svg).
      if (path.endsWith(".svg")) {
        for (let i = 0; i < FIGURE_PREFIXES.length; i++) {
          const prefix = FIGURE_PREFIXES[i];
          if (path.startsWith(prefix)) {
            const figName = path.slice(prefix.length);
            if (!/^[a-zA-Z0-9_.\-]+\.svg$/.test(figName)) {
              return new Response("Invalid figure name", { status: 400 });
            }
            const figSvg = FIGURE_BUNDLES[prefix][figName];
            if (!figSvg) return new Response("Figure not found", { status: 404 });
            return new Response(figSvg, {
              headers: withSecurityHeaders({
                "Content-Type": "image/svg+xml; charset=utf-8",
                "Cache-Control": "public, max-age=3600",
              }),
            });
          }
        }
      }

      // Declarative paper downloadable supplements (serialized lazily on hit).
      const supplementFactory = SUPPLEMENT_ROUTES.get(path);
      if (supplementFactory) {
        const [suppBody, contentType, disposition] = supplementFactory();
        const suppHeaders = {
          "Content-Type": contentType,
          "Cache-Control": "public, max-age=300",
        };
        if (disposition) suppHeaders["Content-Disposition"] = disposition;
        return new Response(suppBody, { headers: withSecurityHeaders(suppHeaders) });
      }

      // Milestone proof stories (s873, MORE-audit P4): SSR from KV markdown.
      if (path.startsWith("/story/")) {
        const storyKey = path.slice("/story/".length).replace(/\/$/, "");
        if (storyKey === "wheeler") {
          return Response.redirect(url.origin + "/wheeler-universe", 302);
        }
        const storyPage = sitePage("/story/" + storyKey);
        if (!storyPage || !storyPage.kvKey) {
          return new Response("story not found", { status: 404, headers: withSecurityHeaders({ "Content-Type": "text/plain", "Cache-Control": "no-cache" }) });
        }
        const storyMd = await env.PHYSPROOF.get(storyPage.kvKey, "text");
        if (!storyMd) {
          return new Response("story not synced yet", { status: 404, headers: withSecurityHeaders({ "Content-Type": "text/plain", "Cache-Control": "no-cache" }) });
        }
        const storyMemoKey = storyKey + "|" + storyMd.length + "|" + fnv1aHex(storyMd.slice(0, 512));
        let story = STORY_PAGE_CACHE.get(storyMemoKey);
        if (!story) {
          const inner = '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">'
            + '<meta name="viewport" content="width=device-width, initial-scale=1">'
            + '<title>' + escapeHtml(storyPage.label) + ' \u2014 PhysProof</title>'
            + '<style>' + STORY_CSS + '</style></head><body>'
            + '<div class="story-sheet">'
            + '<div class="story-eyebrow">Proof story \u00b7 the project told in 100-proof eras</div>'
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

      // SPA — serve for all dashboard routes (client-side router reads location.pathname)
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
