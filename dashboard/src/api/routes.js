import { withGlossaryTooltips } from '../lib/glossary-tooltips.js';
import { analyticsResponse } from './analytics.js';
// All API route handlers
import { corsHeaders, corsHeadersFor, checkAuth, isAuthorized, extractClientIp, requestIdentity, hasScope } from './cors.js';
import { publicTelemetryMode, coarseSysmetrics, scrubSysmetricsSample } from './telemetry.js';
import { defaultState } from '../lib/constants.js';
import { handleAtlasApi } from './atlas.js';
import { escapeHtml, fnv1aHex, etagMatches, paperSecurityHeaders, svgSecurityHeaders } from '../lib/http.js';
import { appendLiveEvent, readLiveEventSnapshot, eventIdentityFingerprint, liveEventsUnavailable } from './event-client.js';

// A body served with a content ETag, or a 304 when the client already holds
// it. headers must carry the ETag. etagMatches compares weakly: Cloudflare
// weakens the tag whenever it compresses the response.
function revalidated(request, body, headers) {
  return etagMatches(request.headers.get("If-None-Match"), headers.ETag)
    ? new Response(null, { status: 304, headers }) : new Response(body, { headers });
}

function escXml(s) {
  return String(s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

// NaN-safe integer query-param parsing with clamping. parseInt of an
// attacker-controlled query string yields NaN for non-numeric input, which
// silently bypasses Math.min caps (Array.slice(NaN) → slice(0)) or throws
// deep in a handler (new Date(NaN).toISOString() → RangeError → 500).
function clampInt(value, fallback, min, max) {
  var n = parseInt(value, 10);
  if (!Number.isFinite(n)) return fallback;
  return Math.min(Math.max(n, min), max);
}

// Session 614: derive an event's channel from its type when the stored event
// predates channel tagging (mirrors scripts/emit.sh routing). Lets /api/events
// ?channel=cognition return the thinking stream even for legacy events.
var LIFECYCLE_EVENT_TYPES = new Set([
  "lakebuild", "pipeline_step", "build", "error", "briefing",
  "session_start", "session_end", "freshness", "compliance",
  "queue_flush", "emit_queued", "queue_rotate",
]);
var METRIC_EVENT_TYPES = new Set(["context", "limits", "sysmetrics", "vitals", "inverter"]);
function deriveEventChannel(type) {
  if (METRIC_EVENT_TYPES.has(type)) return "metrics";
  if (LIFECYCLE_EVENT_TYPES.has(type)) return "lifecycle";
  if (type === "figure") return "figure";
  return "activity";
}
// Session 614: the cognition/build lenses are TYPE-based (mirroring the
// /live client lens), NOT stored-channel based — legacy events carry a
// stale channel:"activity" tag, so trusting it would leak lakebuild into
// the cognition stream. Keep in sync with shell.js FEED_*_TYPES.
var COGNITIVE_API_TYPES = new Set([
  "strategy", "discovery", "pivot", "stuck", "surprise", "deadend",
  "insight", "pattern", "counterexample", "eureka", "hypothesis",
  "explain", "connection", "milestone", "proved", "calibration", "wrong", "question",
]);
var BUILD_API_TYPES = new Set(["build", "lakebuild", "error", "pipeline_step"]);

var apiHeaders = { ...corsHeaders, "Cache-Control": "no-cache, no-store", "X-Content-Type-Options": "nosniff" };

// Per-isolate ETag & metadata memos keyed by lastSync / summary stamps so
// conditional 304 revalidations and lite polls skip multi-MB hashing and JSON
// parsing while never serving stale tags after any KV mutation.
var _kvWriteSeq = 0;
var _routeEtagMemo = new Map();
var ROUTE_ETAG_MEMO_MAX_AGE_MS = 60_000;
var _paperRenderMemo = new Map();
var _sessionsLiteMemo = { sync: null, activity: null, writeSeq: -1, sessionCount: 0, sessionsSig: "" };

function rememberRouteEtag(key, stamp, etag) {
  if (!stamp || !etag) return;
  if (_routeEtagMemo.size >= 64 && !_routeEtagMemo.has(key)) {
    _routeEtagMemo.delete(_routeEtagMemo.keys().next().value);
  }
  _routeEtagMemo.set(key, { stamp, writeSeq: _kvWriteSeq, etag, recordedAt: Date.now() });
}

function getFreshRouteEtagMemo(key, stamp) {
  const memo = _routeEtagMemo.get(key);
  if (!memo) return null;
  if (memo.stamp !== stamp || memo.writeSeq !== _kvWriteSeq || !(Date.now() - memo.recordedAt < ROUTE_ETAG_MEMO_MAX_AGE_MS)) {
    _routeEtagMemo.delete(key);
    return null;
  }
  return memo;
}

function buildStrongEtag(prefix, body) {
  return '"' + prefix + body.length + '-' + fnv1aHex(body) + '"';
}

async function kvGetTextWithMeta(env, key) {
  if (env && env.PHYSPROOF && typeof env.PHYSPROOF.getWithMetadata === "function") {
    const res = await env.PHYSPROOF.getWithMetadata(key, "text");
    return {
      value: res && res.value !== undefined ? res.value : null,
      metadata: res && res.metadata && typeof res.metadata === "object" ? res.metadata : null,
    };
  }
  const value = await env.PHYSPROOF.get(key, "text");
  return { value, metadata: null };
}

async function serveRevalidatedKvJson(request, env, { key, prefix, fallbackJson, stamp, headers }) {
  const inm = request.headers.get("If-None-Match");
  if (inm && stamp) {
    const memo = getFreshRouteEtagMemo(key, stamp);
    if (memo && etagMatches(inm, memo.etag)) {
      return new Response(null, { status: 304, headers: { ...headers, "ETag": memo.etag } });
    }
  }
  if (inm && env && env.PHYSPROOF && typeof env.PHYSPROOF.getWithMetadata === "function") {
    const { value, metadata } = await kvGetTextWithMeta(env, key);
    if (metadata && typeof metadata.etag === "string" && value !== null) {
      if (stamp) rememberRouteEtag(key, stamp, metadata.etag);
      return revalidated(request, value, { ...headers, "ETag": metadata.etag });
    }
    const body = value || fallbackJson;
    const etag = (metadata && typeof metadata.etag === "string" && value !== null)
      ? metadata.etag : buildStrongEtag(prefix, body);
    if (stamp && value !== null) rememberRouteEtag(key, stamp, etag);
    return revalidated(request, body, { ...headers, "ETag": etag });
  }
  const { value, metadata } = await kvGetTextWithMeta(env, key);
  const body = value || fallbackJson;
  let etag = (metadata && typeof metadata.etag === "string" && value !== null) ? metadata.etag : null;
  if (!etag && stamp && value !== null) {
    const memo = getFreshRouteEtagMemo(key, stamp);
    if (memo) etag = memo.etag;
  }
  if (!etag) etag = buildStrongEtag(prefix, body);
  if (stamp && value !== null) rememberRouteEtag(key, stamp, etag);
  return revalidated(request, body, { ...headers, "ETag": etag });
}

// s920 (W2): the header pill's heartbeats summary, {count, svg_count,
// latest_label, generated}: the same shape and rule as the
// intelligence.heartbeats_summary that scripts/push-dashboard.sh builds
// (count defaults to the entry count; svg_count counts entries whose svg is
// non-blank). Kept under its own small KV key, "heartbeats-summary", written
// by POST /api/heartbeats and by /api/sync.
function heartbeatsSummaryFrom(hb) {
  if (!hb || typeof hb !== "object" || Array.isArray(hb)) return null;
  const entries = Array.isArray(hb.entries) ? hb.entries : [];
  const count = (typeof hb.count === "number" && Number.isFinite(hb.count)) ? hb.count : entries.length;
  const svgCount = entries.filter(e => e && typeof e === "object" && String(e.svg || "").trim()).length;
  return {
    count,
    svg_count: svgCount,
    latest_label: hb.latest_label === undefined ? null : hb.latest_label,
    generated: typeof hb.generated === "string" ? hb.generated : null,
  };
}
function validHeartbeatsSummary(s) {
  return !!s && typeof s === "object" && !Array.isArray(s) && typeof s.count === "number"
    && (s.generated === null || s.generated === undefined || (typeof s.generated === "string" && s.generated.length <= 64));
}
function summaryStamp(s) {
  const t = s && typeof s.generated === "string" ? Date.parse(s.generated) : NaN;
  return Number.isFinite(t) ? t : -Infinity;
}
// Whether summary a is newer content than summary b. Heartbeats are only ever
// added, so the higher count wins; the generated stamp breaks a tie (an SVG
// added to an existing entry). The stamp alone is not a content version: it is
// the extraction time, and sync-heartbeats.sh re-extracts just before every
// POST, so a POST from a checkout that is behind carries a newer stamp with a
// lower count. The client's ppHbNewer (client-app.js) uses the same rule.
function heartbeatsSummaryNewer(a, b) {
  if (!validHeartbeatsSummary(a) || !Number.isFinite(a.count)) return false;
  if (!b || typeof b !== "object" || typeof b.count !== "number" || !Number.isFinite(b.count)) return true;
  if (a.count !== b.count) return a.count > b.count;
  return summaryStamp(a) > summaryStamp(b);
}
async function readHeartbeatsSummary(env) {
  try {
    const s = await env.PHYSPROOF.get("heartbeats-summary", "json");
    return validHeartbeatsSummary(s) ? s : null;
  } catch { return null; }
}
// Two revision ids name the same commit when they are equal, or when both are
// abbreviations of at least 7 hex digits and one is a prefix of the other
// (seats can abbreviate to different lengths).
function sameRevision(a, b) {
  if (typeof a !== "string" || typeof b !== "string" || !a || !b) return false;
  if (a === b) return true;
  const x = a.toLowerCase(), y = b.toLowerCase();
  return x.length >= 7 && y.length >= 7 && /^[0-9a-f]+$/.test(x) && /^[0-9a-f]+$/.test(y) && (x.startsWith(y) || y.startsWith(x));
}
async function readSyncMeta(env) {
  try {
    const m = await env.PHYSPROOF.get("sync-meta", "json");
    return m && typeof m === "object" && !Array.isArray(m) ? m : null;
  } catch { return null; }
}

const paperPath = value => typeof value === 'string' && /^PhysProof(?:\.lean|\/[\w/-]+\.lean)$/.test(value);
const paperHash = (value, size) => typeof value === 'string' && new RegExp('^[0-9a-f]{' + size + '}$').test(value);
function supportedPaperCurrentness(report) {
  return report && report.schema_version === 1 && typeof report.publish_nonce === 'string'
    && /^[0-9a-f]{32}$/.test(report.publish_nonce) && typeof report.generated_at === 'string'
    && Number.isFinite(Date.parse(report.generated_at)) && report.files && typeof report.files === 'object'
    && !Array.isArray(report.files) && Object.keys(report.files).length <= 5000
    && Object.entries(report.files).every(([path, row]) => paperPath(path) && row && typeof row === 'object'
      && ['current', 'stale', 'unverified'].includes(row.status)
      && (row.generated_at === null || (typeof row.generated_at === 'string' && row.generated_at.length <= 64))
      && Array.isArray(row.reasons) && row.reasons.every(reason => ['source-missing', 'inputs-changed',
        'full-source-changed', 'full-source-provenance-missing'].includes(reason))
      && paperHash(row.paper_sha256, 64)
      && [row.cached_input_hash, row.current_input_hash].every(hash => hash === null || paperHash(hash, 16))
      && (row.current_source_sha256 === null || paperHash(row.current_source_sha256, 64))
      && (row.status !== 'current' || (row.reasons.length === 0 && paperHash(row.current_input_hash, 16)
        && row.cached_input_hash === row.current_input_hash && paperHash(row.current_source_sha256, 64))));
}
async function readPaperCurrentness(env) {
  try {
    const [report, sync] = await Promise.all([env.PHYSPROOF.get('paper-currentness', 'json'), readSyncMeta(env)]);
    if (!supportedPaperCurrentness(report)) return { report: null, synced: false };
    return { report, synced: !!sync && report.publish_nonce === sync.nonce };
  } catch { return { report: null, synced: false }; }
}
async function paperContentHash(content) {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(content));
  return Array.from(new Uint8Array(digest), byte => byte.toString(16).padStart(2, '0')).join('');
}

function supportedProgress(report) {
  return report && report.schema_version === 1
    && typeof report.source_revision === "string"
    && report.evidence && typeof report.evidence === "object"
    && report.methodology && typeof report.methodology === "object"
    && ["dividends", "landmarks", "scope_gains", "reuse", "frontier", "dead_ends"]
      .every(key => report[key] && typeof report[key].status === "string" && Array.isArray(report[key].items));
}

// ROADMAP.md as published. push-dashboard.sh sends {schema_version, markdown,
// revision, uncommitted} with the data sync; the Worker stores it under KV
// "roadmap" with its own synced_at. Before the first sync after a code deploy,
// GET /api/roadmap answers with the copy esbuild.config.mjs bundled at build
// time (source "bundled"), so the page never shows an empty success.
const ROADMAP_MAX_CHARS = 256 * 1024;
const ROADMAP_INPUT_KEYS = ['schema_version', 'markdown', 'revision', 'uncommitted'];
function roadmapFields(r) {
  return r !== null && typeof r === 'object' && !Array.isArray(r) && r.schema_version === 1
    && typeof r.markdown === 'string' && r.markdown.trim().length > 0 && r.markdown.length <= ROADMAP_MAX_CHARS
    && (r.revision === undefined || r.revision === null || (typeof r.revision === 'string' && /^[0-9a-f]{7,40}$/.test(r.revision)))
    && (r.uncommitted === undefined || r.uncommitted === null || typeof r.uncommitted === 'boolean');
}
function supportedRoadmapInput(r) {
  return roadmapFields(r) && Object.keys(r).every(k => ROADMAP_INPUT_KEYS.includes(k));
}
function supportedRoadmap(r) {
  return roadmapFields(r) && (r.synced_at === undefined || r.synced_at === null || (typeof r.synced_at === 'string' && r.synced_at.length <= 64));
}
// esbuild defines __PP_BUNDLED_ROADMAP__ (an object or null) at build time;
// unbundled (node tests) it is whatever the global holds, usually undefined.
function bundledRoadmap() {
  try { return typeof __PP_BUNDLED_ROADMAP__ !== 'undefined' ? __PP_BUNDLED_ROADMAP__ : null; } catch { return null; }
}

const continuityId = value => typeof value === 'string' && /^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$/.test(value);
const continuityObject = value => value !== null && typeof value === 'object' && !Array.isArray(value);
const continuityText = value => typeof value === 'string' && value.trim().length > 0 && value.length <= 20000;
const continuityUtc = value => {
  if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,6})?(?:Z|\+00:00)$/.test(value)) return false;
  const millis = Date.parse(value);
  // Date.parse normalizes February 30 and 24:00; reject impossible dates.
  return Number.isFinite(millis) && new Date(millis).toISOString().slice(0, 19) === value.slice(0, 19);
};
function continuityEvidence(evidence) {
  return Array.isArray(evidence) && evidence.length <= 100 && evidence.every(e => {
    if (!continuityObject(e) || !continuityText(e.label) || Object.keys(e).some(k => !['label', 'path', 'url'].includes(k))) return false;
    if (Object.hasOwn(e, 'path') === Object.hasOwn(e, 'url')) return false;
    if (e.url !== undefined) {
      if (typeof e.url !== 'string' || e.url.length > 2048 || /[\s\\\x00-\x1f]/.test(e.url)) return false;
      try { const u = new URL(e.url); return ['http:', 'https:'].includes(u.protocol) && !!u.hostname && !u.username && !u.password; } catch { return false; }
    }
    if (typeof e.path !== 'string' || !e.path || e.path.length > 512 || /[\\%\x00-\x1f]/.test(e.path)) return false;
    const parts = e.path.split('/');
    const dotFiles = ['.roads.json', '.proof-kind-summary.json', '.axiom-closure-census.json', '.progress-observatory.json'];
    if (dotFiles.includes(e.path)) return true;
    if (parts.some(p => !p || p.startsWith('.'))) return false;
    return ['JOURNAL', 'META', 'docs', 'PhysProof', 'Papers', 'dashboard', 'scripts', 'tests', 'data'].includes(parts[0])
      || (parts.length === 1 && /\.(md|lean)$/.test(e.path));
  });
}
function continuityRecord(r, expectedKind) {
  if (!continuityObject(r) || r.schema_version !== 1 || !continuityId(r.id) || !continuityId(r.session_id)
      || !continuityText(r.author) || !continuityUtc(r.recorded_at) || !continuityEvidence(r.evidence)
      || (expectedKind && r.kind !== expectedKind) || (r.investigation_id !== undefined && !continuityId(r.investigation_id))) return false;
  if (r.record_path !== undefined && r.record_path !== 'JOURNAL/continuity/' + r.id + '.json') return false;
  if (['evidence_valid', 'conflict'].some(k => r[k] !== undefined && typeof r[k] !== 'boolean')) return false;
  if (['matched_event_ids', 'matched_record_ids', 'followup_ids'].some(k => r[k] !== undefined && (!Array.isArray(r[k]) || !r[k].every(continuityId)))) return false;
  if (r.kind === 'session') return ['title', 'outcome', 'uncertainty', 'next_decision'].every(k => continuityText(r[k]))
    && Array.isArray(r.changes) && r.changes.every(continuityText)
    && (r.investigation_ids === undefined || (Array.isArray(r.investigation_ids) && r.investigation_ids.every(continuityId)))
    && (r.records === undefined || (Array.isArray(r.records) && r.records.every(x => x !== r && x?.session_id === r.session_id && !Object.hasOwn(x, 'records') && continuityRecord(x, 'session'))));
  if (r.kind === 'investigation') return continuityId(r.investigation_id) && continuityText(r.title) && continuityText(r.question)
    && Array.isArray(r.session_ids) && r.session_ids.every(continuityId) && Array.isArray(r.targets) && r.targets.every(continuityText)
    && ['open', 'answered', 'resolved', 'revised', 'paused'].includes(r.status);
  if (r.kind === 'decision') return continuityId(r.decision_id) && continuityText(r.text)
    && ['open', 'answered', 'resolved', 'revised'].includes(r.status) && (r.falsifier === undefined || continuityText(r.falsifier));
  if (r.kind !== 'followup' || !continuityText(r.summary) || !['open', 'answered', 'resolved', 'revised', 'verified'].includes(r.status)
      || (['answered', 'resolved', 'verified'].includes(r.status) && !r.evidence.length)) return false;
  const s = r.subject;
  if (!continuityObject(s) || !['event', 'heartbeat', 'decision', 'investigation'].includes(s.kind)) return false;
  if (Object.hasOwn(s, 'id')) return continuityId(s.id) && Object.keys(s).every(k => ['kind', 'id'].includes(k));
  return s.kind === 'event' && continuityId(s.session_id) && continuityText(s.target)
    && (s.type === undefined || continuityText(s.type)) && Object.keys(s).every(k => ['kind', 'session_id', 'target', 'type'].includes(k));
}
function continuityEvent(e, requireId = true) {
  return continuityObject(e) && continuityText(e.type)
    && (!requireId && e.event_id === undefined || continuityId(e.event_id))
    && ['session_id', 'investigation_id'].every(k => e[k] === undefined || continuityId(e[k]))
    && (e.agent === undefined || continuityText(e.agent))
    && (e.target === undefined || (typeof e.target === 'string' && e.target.length <= 1000))
    && (e.message === undefined ? !requireId && e.event_id === undefined : typeof e.message === 'string' && e.message.length <= 100000)
    && (!requireId && e.event_id === undefined ? e.timestamp === undefined || typeof e.timestamp === 'string' : continuityUtc(e.timestamp));
}
function supportedContinuity(report) {
  return continuityObject(report) && report.schema_version === 1 && typeof report.generated_at === 'string'
    && Number.isFinite(Date.parse(report.generated_at)) && typeof report.source_revision === 'string'
    && continuityObject(report.sessions) && Object.entries(report.sessions).every(([id, r]) => continuityId(id) && id === r?.session_id && continuityRecord(r, 'session'))
    && ['investigations', 'followups', 'decisions'].every((k, i) => Array.isArray(report[k]) && report[k].every(r => continuityRecord(r, ['investigation', 'followup', 'decision'][i])))
    && (report.events === undefined || (Array.isArray(report.events) && report.events.length <= 4000 && report.events.every(e => continuityEvent(e))))
    && Array.isArray(report.warnings) && report.warnings.every(w => continuityObject(w) && continuityText(w.code) && continuityText(w.message) && Array.isArray(w.record_ids) && w.record_ids.every(continuityId));
}
// Read-only data endpoints can be cached briefly. The dashboard polls every 5-30 s
// and data only changes when push-dashboard.sh writes to KV; a 10 s public cache
// with stale-while-revalidate keeps repeat fetches cheap without staleness ever
// exceeding the polling cadence. ETag-based 304 saves the body when unchanged.
var cachedHeaders = {
  ...corsHeaders,
  "Cache-Control": "public, max-age=10, stale-while-revalidate=60",
  "Vary": "Accept-Encoding, Origin",
  "X-Content-Type-Options": "nosniff"
};

// Simple in-memory rate limiter: 120 requests per minute per endpoint+IP.
// Raised from 30 to handle parallel sessions (6 agents * sysmetrics + manual emits).
// Uses a Map of `${endpoint}:${ip}` -> timestamps[]. Entries older than 60s are
// pruned on each check, and empty buckets are evicted so _rateBuckets stays bounded.
var _rateBuckets = new Map();
var _rateLastSweep = 0;
function checkRateLimit(endpoint, request, respHeaders, max = 120) {
  var now = Date.now();
  var cutoff = now - 60000;
  if (now - _rateLastSweep >= 60000 || _rateBuckets.size > 512) {
    _rateLastSweep = now;
    for (const [k, arr] of _rateBuckets.entries()) {
      while (arr.length > 0 && arr[0] < cutoff) arr.shift();
      if (arr.length === 0) _rateBuckets.delete(k);
    }
  }
  var key = endpoint + ":" + extractClientIp(request);
  var bucket = _rateBuckets.get(key);
  if (bucket) {
    while (bucket.length > 0 && bucket[0] < cutoff) bucket.shift();
    if (bucket.length === 0) _rateBuckets.delete(key);
  }
  if (!bucket || !_rateBuckets.has(key)) {
    bucket = [];
    if (_rateBuckets.size >= 2048) _rateBuckets.delete(_rateBuckets.keys().next().value);
    _rateBuckets.set(key, bucket);
  }
  if (bucket.length >= max) {
    return Response.json({ error: "Rate limit exceeded" }, { status: 429, headers: respHeaders || apiHeaders });
  }
  bucket.push(now);
  return null;
}

export async function handleApiRequest(request, env, path, url) {
      const reqCors = corsHeadersFor(request, env);
      const apiHeaders = { ...reqCors, "Cache-Control": "no-cache, no-store", "X-Content-Type-Options": "nosniff" };
      const cachedHeaders = {
        ...reqCors,
        "Cache-Control": "public, max-age=10, stale-while-revalidate=60",
        "Vary": "Accept-Encoding, Origin",
        "X-Content-Type-Options": "nosniff",
      };
      if (path === "/api/session-continuity" && request.method === "GET") {
        let report;
        try { report = await env.PHYSPROOF.get("session-continuity", "json"); } catch { report = null; }
        if (!supportedContinuity(report)) return Response.json({ status: "unavailable", error: "Connected session records have not been published in a supported format." }, { status: 503, headers: apiHeaders });
        return Response.json(report, { headers: apiHeaders });
      }
      if (path === "/api/roadmap" && request.method === "GET") {
        let stored;
        try { stored = await env.PHYSPROOF.get("roadmap", "json"); } catch { stored = null; }
        if (supportedRoadmap(stored)) {
          return Response.json({ schema_version: 1, source: "sync", markdown: stored.markdown, revision: stored.revision || null,
            uncommitted: typeof stored.uncommitted === "boolean" ? stored.uncommitted : null, synced_at: stored.synced_at || null }, { headers: apiHeaders });
        }
        const bundled = bundledRoadmap();
        if (supportedRoadmap(bundled)) {
          return Response.json({ schema_version: 1, source: "bundled", markdown: bundled.markdown, revision: bundled.revision || null,
            uncommitted: typeof bundled.uncommitted === "boolean" ? bundled.uncommitted : null, synced_at: null }, { headers: apiHeaders });
        }
        return Response.json({ status: "unavailable", error: "The roadmap has not been synced yet, and this deployment carries no bundled copy." },
          { status: 503, headers: apiHeaders });
      }
      if (path === "/api/progress") {
        let report;
        try { report = await env.PHYSPROOF.get("progress-observatory", "json"); } catch { report = null; }
        if (!supportedProgress(report)) {
          return Response.json({ status: "unavailable", error: "Progress evidence has not been published in a supported format." },
            { status: 503, headers: apiHeaders });
        }
        return Response.json(report, { headers: apiHeaders });
      }
      if (path === "/api/state") {
        const include = url.searchParams.get("include") || "";
        const wantSessions = include.includes("sessions");
        const wantEvents = include.includes("events");
        const wantSysmetrics = include.includes("sysmetrics");
        // Host and home telemetry is private (telemetry.js): a request with a
        // valid write key gets all of it; an anonymous one gets only what
        // PUBLIC_TELEMETRY allows, and the private keys are not even read.
        const privileged = isAuthorized(request, env);
        const telemetryMode = privileged ? "full" : publicTelemetryMode(env);
        const showPrivate = telemetryMode === "full";
        const showSysmetrics = wantSysmetrics && telemetryMode !== "off";
        // Read one coherent snapshot before the conditional request check.
        // A KV last-activity stamp cannot version strongly consistent events.
        let eventSnapshot = null;
        if (wantEvents) {
          try { eventSnapshot = await readLiveEventSnapshot(env); }
          catch { return liveEventsUnavailable(apiHeaders); }
        }
        // LITE poll mode (mobile-audit perf): the high-frequency poll loop only
        // needs the things that change on event/telemetry cadence — the event
        // stream + gauges. The heavy, sync-cadence blobs (state.sorry_db ~2 MB,
        // sessions ~440 KB, universe-metrics ~140 KB, mathlib-imports,
        // lean-file-index, history) change only on a push, so a `lite=1` poll
        // OMITS them; the client keeps its cached copies and triggers ONE full
        // refetch when lastSync (or the sessions signature) changes, repeated
        // a bounded number of times while that full body's stamps disagree
        // (state.synced_at, lastSync, the newest history row). This cuts
        // the steady-state per-poll body from ~3.2 MB to ~250 KB during an
        // active session, where the ETag rotates on every event.
        const lite = url.searchParams.get("lite") === "1";
        // The ETag must change whenever the body could, or a 304 serves a
        // stale copy. Two kinds of input:
        // - Version stamps. last-sync covers every key /api/sync writes
        //   (state, history, universe-metrics, mathlib-imports,
        //   lean-file-index) and is written after them. last-activity covers
        //   sessions and POSTed universe-metrics. Events have a revision from
        //   the same DO transaction as their snapshot, independent of KV.
        // - Content. The telemetry keys (context-usage, usage-limits,
        //   sysmetrics, session-vitals, inverter-state) are served in both
        //   modes and are small (the 60-sample sysmetrics ring is ~80 KB), and
        //   sysmetrics ticks deliberately do not bump last-activity. Their
        //   stored text is folded into the ETag, so a 304 always means the
        //   client already holds this exact telemetry: the Live freshness
        //   badge, which ages the newest sysmetrics sample against the client
        //   clock, shows what a 200 would have shown.
        // include= and the lite flag are folded in so selections don't collide.
        // The event snapshot and these small keys precede the conditional
        // check; a 304 still avoids sessions and the ~3 MB state payload.
        // Stamps have millisecond resolution, and KV propagates keys
        // independently (an edge caches a value for about a minute), so a
        // second write in the same millisecond, or a distant edge pairing a
        // new stamp with an older value, can put a stale body behind a fresh
        // tag. A sync is usually followed by hours with no write at all, so
        // waiting for the next input change is no bound. Instead a tag minted
        // within 5 minutes of the newest stamp is marked as settling and
        // cannot outlive that window: the first request after it is a 200
        // built from settled keys, and 304s resume. During a session the
        // stamps move every minute anyway, so this costs one 200 per client
        // after the last write. The mark bounds the HTTP cache only: a client
        // that keeps a mixed body in memory and polls lite never sees it, so
        // the SPA checks the full body's stamps itself (fetchData).
        const [lastSync, kvLastActivity, ...telemetryText] = await Promise.all([
          env.PHYSPROOF.get("last-sync"),
          env.PHYSPROOF.get("last-activity"),
          showPrivate ? env.PHYSPROOF.get("context-usage", "text") : Promise.resolve(null),
          showPrivate ? env.PHYSPROOF.get("usage-limits", "text") : Promise.resolve(null),
          showSysmetrics ? env.PHYSPROOF.get("sysmetrics", "text") : Promise.resolve(null),
          env.PHYSPROOF.get("session-vitals", "text"),
          showPrivate ? env.PHYSPROOF.get("inverter-state", "text") : Promise.resolve(null),
        ]);
        // A privileged body must never be stored by a shared cache or served
        // to an anonymous reader, so it is private and its tag differs.
        const stateHeaders = privileged
          ? { ...cachedHeaders, "Cache-Control": "private, no-cache", "Vary": "Accept-Encoding, Origin, X-Sync-Key" }
          : cachedHeaders;
        const eventActivity = eventSnapshot?.lastActivity;
        const lastActivity = eventActivity && (!Number.isFinite(Date.parse(kvLastActivity)) || Date.parse(eventActivity) > Date.parse(kvLastActivity))
          ? eventActivity : kvLastActivity;
        // A missing or unparseable stamp is NaN, which counts as long settled.
        const newestStamp = Math.max(Date.parse(lastSync) || 0, Date.parse(lastActivity) || 0);
        const settling = Date.now() - newestStamp < 300000;
        // Length-prefixed, so no two telemetry tuples share an ETag input.
        const etagBase = String(lastSync || '') + '|' + String(lastActivity || '') + '|' + include + (lite ? '|lite' : '')
          + '|telemetry:' + telemetryMode
          + (eventSnapshot ? '|event-revision:' + eventSnapshot.revision : '')
          + (settling ? '|settling' : '')
          + telemetryText.map(t => t === null ? '|' : '|' + t.length + ':' + t).join('');
        const etag = '"s' + (etagBase.length) + '-' + fnv1aHex(etagBase) + '"';
        if (etagMatches(request.headers.get('If-None-Match'), etag)) {
          return new Response(null, { status: 304, headers: { ...stateHeaders, "ETag": etag } });
        }
        const [contextUsage, usageLimits, rawSysmetrics, sessionVitals, inverterState] = telemetryText.map(t => t === null ? null : JSON.parse(t));
        const sysmetrics = telemetryMode === "coarse" ? coarseSysmetrics(rawSysmetrics) : rawSysmetrics;
        // Events: trim to the newest 400. The feed renders newest-first and the
        // client caps the DOM at 500; older events rotate out anyway. (was 1000)
        const EVENTS_TAIL = 400;
        if (lite) {
          // Lite body: only the fast-changing data + a sessions signature so the
          // client can detect a new session push and trigger a full refetch.
          // When lastSync / kvLastActivity match the isolate memo (or KV metadata
          // / sync-meta carries sessionCount + sessionsSig), skip reading and
          // JSON.parse-ing the 440 KB sessions array on every poll!
          const safeEvents = eventSnapshot?.events || [];
          const hasStamps = Boolean(lastSync || kvLastActivity);
          let sessionCount = 0;
          let sessionsSig = "";
          let haveSessionsMeta = false;
          if (hasStamps && _sessionsLiteMemo.writeSeq === _kvWriteSeq
              && _sessionsLiteMemo.sync === String(lastSync || "")
              && _sessionsLiteMemo.activity === String(kvLastActivity || "")) {
            sessionCount = _sessionsLiteMemo.sessionCount;
            sessionsSig = _sessionsLiteMemo.sessionsSig;
            haveSessionsMeta = true;
          }
          if (!haveSessionsMeta && env && env.PHYSPROOF && typeof env.PHYSPROOF.getWithMetadata === "function") {
            const smMetaRes = await env.PHYSPROOF.getWithMetadata("sessions", "stream");
            if (smMetaRes && smMetaRes.value && typeof smMetaRes.value.cancel === "function") {
              try { await smMetaRes.value.cancel(); } catch { /* ignore */ }
            }
            const md = smMetaRes && smMetaRes.metadata;
            if (md && typeof md.sessionCount === "number" && typeof md.sessionsSig === "string") {
              sessionCount = md.sessionCount;
              sessionsSig = md.sessionsSig;
              haveSessionsMeta = true;
            }
          }
          if (!haveSessionsMeta) {
            const syncMeta = hasStamps ? await readSyncMeta(env) : null;
            if (syncMeta && typeof syncMeta.session_count === "number" && typeof syncMeta.sessions_sig === "string"
                && String(syncMeta.last_activity || "") === String(kvLastActivity || "")) {
              sessionCount = syncMeta.session_count;
              sessionsSig = syncMeta.sessions_sig;
              haveSessionsMeta = true;
            }
          }
          if (!haveSessionsMeta) {
            const sm = (await env.PHYSPROOF.get("sessions", "json")) || [];
            const lastSess = sm.length ? sm[sm.length - 1] : null;
            sessionCount = sm.length;
            sessionsSig = lastSess ? String(lastSess.pushed_at || lastSess.timestamp || "") + "#" + sm.length : "";
          }
          if (hasStamps) {
            _sessionsLiteMemo = {
              sync: String(lastSync || ""),
              activity: String(kvLastActivity || ""),
              writeSeq: _kvWriteSeq,
              sessionCount,
              sessionsSig,
            };
          }
          return Response.json({
            lite: true,
            events: safeEvents.slice(-EVENTS_TAIL),
            lastSync,
            lastActivity,
            contextUsage: contextUsage || null,
            usageLimits: usageLimits || null,
            sysmetrics: sysmetrics || null,
            sessionVitals: sessionVitals || null,
            inverter: inverterState || null,
            sessionCount,
            sessionsSig,
          }, { headers: { ...stateHeaders, "ETag": etag } });
        }
        const fetches = [
          env.PHYSPROOF.get("current-state", "json"),
          wantSessions ? env.PHYSPROOF.get("sessions", "json") : Promise.resolve(null),
          env.PHYSPROOF.get("history", "json"),
          Promise.resolve(eventSnapshot?.events || null),
          env.PHYSPROOF.get("universe-metrics", "json"),
          env.PHYSPROOF.get("mathlib-imports", "json"),
          env.PHYSPROOF.get("lean-file-index", "json"),
        ];
        const [state, sessions, history, events, universeMetrics, mathlibImports, leanFileIndex] = await Promise.all(fetches);
        const safeSessions = sessions || [];
        const safeHistory = history || [];
        const safeEvents = events || [];
        const lastSess = safeSessions.length ? safeSessions[safeSessions.length - 1] : null;
        const computedSessionsSig = lastSess ? String(lastSess.pushed_at || lastSess.timestamp || '') + '#' + safeSessions.length : '';
        if (wantSessions && (lastSync || kvLastActivity)) {
          _sessionsLiteMemo = {
            sync: String(lastSync || ""),
            activity: String(kvLastActivity || ""),
            writeSeq: _kvWriteSeq,
            sessionCount: safeSessions.length,
            sessionsSig: computedSessionsSig,
          };
        }
        return Response.json({
          state: state || defaultState(),
          sessions: safeSessions.slice(-30),
          sessionCount: safeSessions.length,
          sessionsSig: computedSessionsSig,
          history: safeHistory.slice(-100),
          events: safeEvents.slice(-EVENTS_TAIL),
          lastSync,
          lastActivity,
          contextUsage: contextUsage || null,
          usageLimits: usageLimits || null,
          sysmetrics: sysmetrics || null,
          universeMetrics: universeMetrics || null,
          sessionVitals: sessionVitals || null,
          mathlibImports: mathlibImports || null,
          inverter: inverterState || null,
          leanFileIndex: leanFileIndex || null,
        }, { headers: { ...stateHeaders, "ETag": etag } });
      }

      if (path === "/api/sysmetrics") {
        // Private like the /api/state gauges: full for a valid write key,
        // projected under PUBLIC_TELEMETRY=coarse, otherwise 401.
        const mode = isAuthorized(request, env) ? "full" : publicTelemetryMode(env);
        if (mode === "off") return Response.json({ error: "unauthorized" }, { status: 401, headers: apiHeaders });
        const data = await env.PHYSPROOF.get("sysmetrics", "json") || [];
        return Response.json(mode === "coarse" ? coarseSysmetrics(data) : data, { headers: apiHeaders });
      }

      if (path === "/api/universe-metrics" && request.method === "POST") {
        const authErr = checkAuth(request, env, "universe-metrics");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/universe-metrics", request, apiHeaders);
        if (rlErr) return rlErr;
        const body = await request.text();
        if (body.length > 512 * 1024) return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        await env.PHYSPROOF.put("universe-metrics", body);
        // universe-metrics is served by /api/state, whose ETag derives from
        // last-sync + last-activity — bump it so conditional requests don't
        // keep 304ing on the stale value (audit 2026-06-10).
        const actTs = new Date().toISOString();
        await env.PHYSPROOF.put("last-activity", actTs);
        _kvWriteSeq++;
        return Response.json({ ok: true }, { headers: apiHeaders });
      }

      if (path === "/api/universe-metrics") {
        const data = await env.PHYSPROOF.get("universe-metrics", "json") || null;
        return Response.json(data, { headers: apiHeaders });
      }

      if (path === "/api/event" && request.method === "POST") {
        const authErr = checkAuth(request, env, "event");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/event", request, apiHeaders);
        if (rlErr) return rlErr;
        const eventBody = await request.text();
        if (eventBody.length > 100 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        let event;
        try { event = JSON.parse(eventBody); } catch { return Response.json({ error: "Invalid event JSON" }, { status: 400, headers: apiHeaders }); }
        if (!continuityEvent(event, false)) return Response.json({ error: "Invalid event identity or attribution" }, { status: 400, headers: apiHeaders });
        // A key scoped to "metrics" (a telemetry daemon) may post gauge events
        // only, never feed content.
        if (!hasScope(requestIdentity(request), "event") && !METRIC_EVENT_TYPES.has(event && event.type)) {
          return Response.json({ error: "forbidden: this key may post metric events only" }, { status: 403, headers: apiHeaders });
        }
        // Identity covers the original payload, before presentation truncation or
        // hypothesis promotion. A changed suffix must never become a retry.
        if (event.event_id) event._identity_sha256 = await eventIdentityFingerprint(event);
        event.received_at = new Date().toISOString();
        // Promote [hypothesis]-prefixed insights to their own type
        if (event.type === 'insight' && event.message && event.message.startsWith('[hypothesis]')) {
          event.type = 'hypothesis';
          // '[hypothesis]' is 12 chars; slicing at its length (a hardcoded 13
          // used to eat the first message character when no space followed
          // the tag). trimStart handles the optional space.
          event.message = event.message.slice('[hypothesis]'.length).trimStart();
        }
        // Truncate fields to prevent oversized events (skip sysmetrics — it needs full JSON payload)
        // SVG events get 4KB (they contain inline diagrams); others get 2000 chars
        // (session 614: raised from 500 — a 500-char cap silently truncated
        // rich strategy/insight/explain prose, penalizing the cognition the
        // feed exists to show).
        const msgLimit = (event.message && event.message.includes("<svg")) ? 4000 : 2000;
        if (event.type !== "sysmetrics" && event.type !== "vitals" && event.type !== "inverter" && event.message && event.message.length > msgLimit) event.message = event.message.slice(0, msgLimit) + "...";
        if (event.target && event.target.length > 120) event.target = event.target.slice(0, 120) + "...";
        // Gauge events: update KV directly, skip event list (shown as widgets instead)
        if (event.type === "context" && event.message) {
          await env.PHYSPROOF.put("last-activity", event.received_at);
          const parts = event.message.split("/");
          if (parts.length === 2) {
            const used = parseInt(parts[0], 10);
            const total = parseInt(parts[1], 10);
            if (!isNaN(used) && !isNaN(total) && total > 0) {
              await env.PHYSPROOF.put("context-usage", JSON.stringify({
                used, total, pct: Math.round(used / total * 100),
                updated_at: event.received_at,
              }));
            }
          }
          return Response.json({ ok: true }, { headers: apiHeaders });
        }
        if (event.type === "limits" && event.message) {
          await env.PHYSPROOF.put("last-activity", event.received_at);
          // Format: "5h:used/total/reset_secs,7d:used/total/reset_secs"
          // e.g. "5h:62000/100000/7200,7d:350000/1000000/432000"
          const limitsData = { updated_at: event.received_at };
          const receivedMs = new Date(event.received_at).getTime();
          event.message.split(",").forEach(part => {
            const [label, vals] = part.split(":");
            if (!vals) return;
            const nums = vals.split("/").map(Number);
            const [u, t] = nums;
            if (!isNaN(u) && !isNaN(t) && t > 0) {
              const key = label.trim() === "7d" ? "d7" : "h5";
              const entry = { used: u, total: t, pct: Math.round(u / t * 100) };
              if (nums[2] && !isNaN(nums[2]) && nums[2] > 0) {
                entry.resets_at = new Date(receivedMs + nums[2] * 1000).toISOString();
              }
              limitsData[key] = entry;
            }
          });
          await env.PHYSPROOF.put("usage-limits", JSON.stringify(limitsData));
          return Response.json({ ok: true }, { headers: apiHeaders });
        }
        // System metrics: store as ring buffer (last 60 samples ≈ 5 min at 5s intervals)
        if (event.type === "sysmetrics" && event.message) {
          // Pure machine telemetry — deliberately NO last-activity bump (audit
          // 2026-06-10): a 30 s CPU/RAM tick isn't project activity. /api/state
          // folds the sysmetrics text into its ETag by content instead, so a
          // 304 never hides a newer sample (see the /api/state ETag comment).
          try {
            // Kernel, uptime and process ids are dropped on the way in,
            // whatever the emitter sent.
            const sample = scrubSysmetricsSample(typeof event.message === "string" ? JSON.parse(event.message) : event.message);
            sample.received_at = event.received_at;
            const ring = await env.PHYSPROOF.get("sysmetrics", "json") || [];
            ring.push(sample);
            // Keep last 60 samples
            await env.PHYSPROOF.put("sysmetrics", JSON.stringify(ring.slice(-60)));
          } catch (e) { /* ignore parse errors */ }
          return Response.json({ ok: true }, { headers: apiHeaders });
        }
        // Inverter: store latest Renogy inverter reading from Home Assistant
        if (event.type === "inverter" && event.message) {
          await env.PHYSPROOF.put("last-activity", event.received_at);
          try {
            const reading = typeof event.message === "string" ? JSON.parse(event.message) : event.message;
            reading.updated_at = event.received_at;
            await env.PHYSPROOF.put("inverter-state", JSON.stringify(reading));
          } catch (e) { /* ignore parse errors */ }
          return Response.json({ ok: true }, { headers: apiHeaders });
        }
        // Vitals: store latest session vitals snapshot
        if (event.type === "vitals" && event.message) {
          await env.PHYSPROOF.put("last-activity", event.received_at);
          try {
            const vitals = typeof event.message === "string" ? JSON.parse(event.message) : event.message;
            vitals.received_at = event.received_at;
            await env.PHYSPROOF.put("session-vitals", JSON.stringify(vitals));
          } catch (e) { /* ignore parse errors */ }
          return Response.json({ ok: true }, { headers: apiHeaders });
        }
        // The DO commits identity checks, append, retention and revision in
        // one transaction. KV is not a fallback writer when the binding fails.
        let result;
        try { result = await appendLiveEvent(env, event); }
        catch { return liveEventsUnavailable(apiHeaders); }
        if (result.status === 200 && !result.body.duplicate) {
          // Compatibility stamp for readers not requesting events. Event-bearing
          // responses use the DO's own timestamp/revision even if this fails.
          try { await env.PHYSPROOF.put("last-activity", event.received_at); } catch { /* event is already durably committed */ }
        }
        return Response.json(result.body, { status: result.status, headers: apiHeaders });
      }

      if (path === "/api/events") {
        let events;
        try { events = (await readLiveEventSnapshot(env)).events; }
        catch { return liveEventsUnavailable(apiHeaders); }
        // clampInt: a non-numeric limit used to yield slice(NaN) → slice(0),
        // returning the ENTIRE ring instead of the default 50.
        const limit = clampInt(url.searchParams.get("limit"), 50, 1, 1000);
        // Session 614: ?channel=cognition|activity|lifecycle|figure|all and
        // ?type=a,b,c let consumers request just the thinking stream.
        const chan = url.searchParams.get("channel");
        const typeParam = url.searchParams.get("type");
        let out = events;
        if (chan === "cognition") {
          out = out.filter(e => e && COGNITIVE_API_TYPES.has(e.type));
        } else if (chan === "build") {
          out = out.filter(e => e && BUILD_API_TYPES.has(e.type));
        } else if (chan && chan !== "all") {
          out = out.filter(e => e && (e.channel || deriveEventChannel(e.type)) === chan);
        }
        if (typeParam) {
          const types = new Set(typeParam.split(","));
          out = out.filter(e => e && types.has(e.type));
        }
        return Response.json(out.slice(-limit), { headers: apiHeaders });
      }

      // References and narratives change only on /api/sync, which stores them
      // as JSON.stringify output: serve that text verbatim (the bytes a parse
      // and re-stringify produced) with a content ETag. no-cache keeps every
      // use revalidated, as no-store did, but an unchanged copy is now a 304.
      if (path === "/api/references" || path === "/api/narratives") {
        const refs = path === "/api/references";
        const lastSync = await env.PHYSPROOF.get("last-sync");
        return serveRevalidatedKvJson(request, env, {
          key: refs ? "references" : "narratives",
          prefix: refs ? "rf" : "nr",
          fallbackJson: JSON.stringify(refs ? { sources: [] } : { files: {} }),
          stamp: typeof lastSync === "string" && lastSync ? lastSync : null,
          headers: {
            ...reqCors,
            "Cache-Control": "no-cache",
            "Vary": "Accept-Encoding, Origin",
            "Content-Type": "application/json",
            "X-Content-Type-Options": "nosniff",
          },
        });
      }

      if (path === "/api/history") {
        const history = await env.PHYSPROOF.get("history", "json") || [];
        return Response.json(history, { headers: apiHeaders });
      }

      if (path === "/api/intelligence") {
        // s920 (W2): a heartbeat POST cannot patch the ~1.4 MB intelligence blob
        // safely (a read-modify-write would race /api/sync and could roll every
        // other stat back), so it writes the small "heartbeats-summary" key and
        // the response overlays it here when it is newer content (higher
        // count; on equal counts, the newer stamp). KV is not changed.
        const [data, hbSummary] = await Promise.all([
          env.PHYSPROOF.get("intelligence", "json"),
          readHeartbeatsSummary(env),
        ]);
        if (data && typeof data === "object" && !Array.isArray(data) && Object.keys(data).length > 0 && hbSummary
            && heartbeatsSummaryNewer(hbSummary, data.heartbeats_summary)) {
          data.heartbeats_summary = hbSummary;
        }
        return Response.json(data || {}, { headers: apiHeaders });
      }

      // Heartbeats: structured Claude.Nature.md heartbeat reflections, extracted
      // into their own source (heartbeats.md → heartbeats.json) in session 575.
      // POST stores the heartbeats payload; GET serves it to the dashboard frame
      // and the Claude.Nature.md heartbeats view. The body passed 3.3 MB in
      // October 2026 and grows 15-25 KB a day; the cap is 16 MiB of UTF-16
      // units, under the 25 MiB KV value limit. scripts/sync-heartbeats.sh
      // carries the same cap (HB_CAP_BYTES, in bytes, which is never fewer than
      // UTF-16 units) and warns past 85%; tests/heartbeats-post-cap.mjs fails
      // if the two disagree.
      if (path === "/api/heartbeats" && request.method === "POST") {
        const authErr = checkAuth(request, env, "heartbeats");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/heartbeats", request, apiHeaders);
        if (rlErr) return rlErr;
        const rawBody = await request.text();
        if (rawBody.length > 16 * 1024 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        // s920 (W2): derive the header's heartbeats summary from the same body,
        // parsed once, so the pill and /api/heartbeats move together on the
        // fast paths (emit-heartbeat.sh, .githooks/post-commit) instead of the
        // pill lagging until the next full push. A body that does not parse is
        // still stored verbatim, as before; it just yields no summary.
        let hbParsed = null;
        try { hbParsed = JSON.parse(rawBody); } catch { hbParsed = null; }
        const hbSummary = heartbeatsSummaryFrom(hbParsed);
        const hbEtag = buildStrongEtag("hb", rawBody);
        const hbWrites = [env.PHYSPROOF.put("heartbeats", rawBody, { metadata: { etag: hbEtag } })];
        if (hbSummary) hbWrites.push(env.PHYSPROOF.put("heartbeats-summary", JSON.stringify(hbSummary)));
        await Promise.all(hbWrites);
        _kvWriteSeq++;
        if (hbSummary) rememberRouteEtag("heartbeats", JSON.stringify(hbSummary), hbEtag);
        return Response.json({ ok: true, bytes: rawBody.length, summary: hbSummary }, { headers: apiHeaders });
      }

      if (path === "/api/heartbeats") {
        // Heartbeats change ~hourly, so real caching is safe (audit 2026-06-10:
        // no-cache,no-store re-shipped ~540 KB gz on every fetch). Serve the
        // stored text verbatim — skips the worker's ~1.6 MB parse/re-stringify
        // — with a content-derived ETag memoized via getWithMetadata + summary stamp.
        const [hbSummary, lastSync] = await Promise.all([
          readHeartbeatsSummary(env),
          env.PHYSPROOF.get("last-sync"),
        ]);
        const hbStamp = hbSummary ? JSON.stringify(hbSummary) : (typeof lastSync === "string" && lastSync ? lastSync : null);
        return serveRevalidatedKvJson(request, env, {
          key: "heartbeats",
          prefix: "hb",
          fallbackJson: JSON.stringify({ entries: [], count: 0, latest: null, latest_label: null, generated: "" }),
          stamp: hbStamp,
          headers: {
            ...reqCors,
            "Cache-Control": "public, max-age=300, stale-while-revalidate=3600",
            "Vary": "Accept-Encoding, Origin",
            "Content-Type": "application/json",
            "X-Content-Type-Options": "nosniff",
          },
        });
      }

      if (path === "/api/lessons") {
        const lastSync = await env.PHYSPROOF.get("last-sync");
        return serveRevalidatedKvJson(request, env, {
          key: "lessons-index",
          prefix: "ls",
          fallbackJson: JSON.stringify({ entries: [], count: 0, generated: "" }),
          stamp: typeof lastSync === "string" && lastSync ? lastSync : null,
          headers: {
            ...reqCors,
            "Cache-Control": "public, max-age=300, stale-while-revalidate=3600",
            "Vary": "Accept-Encoding, Origin",
            "Content-Type": "application/json",
            "X-Content-Type-Options": "nosniff",
          },
        });
      }

      if (path === "/api/annotations" && request.method === "POST") {
        const authErr = checkAuth(request, env, "annotations");
        if (authErr) return authErr;
        const limited = checkRateLimit("/api/annotations:POST", request, apiHeaders);
        if (limited) return limited;
        // Size cap (audit 2026-06-10): like the sibling write routes, reject
        // oversized pushes with a clear 413 instead of buffering the whole
        // body and failing deep in the KV put (25 MB value limit) as a 500.
        var annRawBody;
        try { annRawBody = await request.text(); } catch (e) {
          return Response.json({ error: "Failed to read request body" }, { status: 400, headers: apiHeaders });
        }
        if (annRawBody.length > 2 * 1024 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        var body;
        try { body = JSON.parse(annRawBody); } catch (e) { body = null; }
        if (!body || !Array.isArray(body.annotations)) {
          return Response.json({ error: "Expected { annotations: [...] }" }, { status: 400, headers: apiHeaders });
        }
        await env.PHYSPROOF.put("annotations", JSON.stringify(body));
        return Response.json({ ok: true, count: body.annotations.length },
                             { headers: apiHeaders });
      }

      if (path === "/api/annotations") {
        const data = await env.PHYSPROOF.get("annotations", "json")
                     || { annotations: [], fetched_at: null, total: 0 };
        return Response.json(data, { headers: apiHeaders });
      }

      if (path === "/atom.xml" || path === "/api/atom.xml") {
        // ATOM feed of recently-proved theorems (session 253 redesign task #18).
        const state = await env.PHYSPROOF.get("current-state", "json") || {};
        const sorrys = (state.sorry_db && state.sorry_db.sorrys) || [];
        const proved = sorrys
          .filter(s => s.status === 'done' && (s.attempt_history || []).length > 0)
          .map(s => {
            const h = s.attempt_history || [];
            const last = h[h.length - 1] || {};
            return { name: s.name || s.decl_name, file: s.file || '', session: last.session, timestamp: last.timestamp || '', strategy: last.strategy || '', kind: s.kind || '', difficulty: s.difficulty || '' };
          })
          .sort((a, b) => String(b.timestamp).localeCompare(String(a.timestamp)))
          .slice(0, 50);
        const nowIso = new Date().toISOString();
        let atom = '<?xml version="1.0" encoding="utf-8"?>\n';
        atom += '<feed xmlns="http://www.w3.org/2005/Atom">\n';
        atom += '<title>PhysProof — Proved Theorems</title>\n';
        atom += '<link href="https://physproof.thisness.us/"/>\n';
        atom += '<link rel="self" href="https://physproof.thisness.us/atom.xml"/>\n';
        atom += `<updated>${nowIso}</updated>\n`;
        atom += '<id>urn:physproof:proved-theorems</id>\n';
        atom += '<subtitle>Recent proofs completed in the PhysProof Lean4 formalization. One entry per proved sorry.</subtitle>\n';
        for (const p of proved) {
          const nodeAnchor = (p.name || '').replace(/\s+/g, '_');
          atom += '<entry>\n';
          atom += `<title>${escXml(p.name)}</title>\n`;
          atom += `<link href="https://physproof.thisness.us/#node:${escXml(nodeAnchor)}"/>\n`;
          atom += `<id>urn:physproof:proved:${escXml(p.name)}:${escXml(p.timestamp)}</id>\n`;
          atom += `<updated>${escXml(p.timestamp || nowIso)}</updated>\n`;
          atom += '<author><name>PhysProof</name></author>\n';
          atom += `<summary>${escXml(p.kind)} ${escXml(p.difficulty ? '(' + p.difficulty + ')' : '')} — ${escXml(p.file)} — session ${p.session || '?'}${p.strategy ? ' — ' + escXml(p.strategy) : ''}</summary>\n`;
          atom += '</entry>\n';
        }
        atom += '</feed>\n';
        return new Response(atom, { headers: { 'Content-Type': 'application/atom+xml; charset=utf-8', 'Cache-Control': 'public, max-age=300' } });
      }

      if (path === "/api/sync" && request.method === "POST") {
        const authErr = checkAuth(request, env, "sync");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/sync", request, apiHeaders);
        if (rlErr) return rlErr;
        const rawBody = await request.text();
        // 2026-07-26: 8 MiB → 16 MiB, mirroring the same raise in
        // scripts/push-dashboard.sh (the two caps are a matched pair — raising
        // only the client side turns a clean local failure into an HTTP 413).
        // 2026-10-18 (s975): 16 MiB → 24 MiB after the aggregate /api/sync
        // envelope reached ~16.8 MB across 975 sessions. Cloudflare's KV
        // value ceiling (25 MB) applies per-key below, not to this body.
        if (rawBody.length > 24 * 1024 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        const body = JSON.parse(rawBody);
        if (Object.hasOwn(body, 'paper_currentness') && (!supportedPaperCurrentness(body.paper_currentness)
            || body.paper_currentness.publish_nonce !== body.sorry_db?.publish?.nonce)) {
          return Response.json({ error: 'Invalid paper currentness or publication nonce' }, { status: 400, headers: apiHeaders });
        }
        if (Object.prototype.hasOwnProperty.call(body, "progress") && !supportedProgress(body.progress)) {
          return Response.json({ error: "Unsupported progress evidence schema" }, { status: 400, headers: apiHeaders });
        }
        if (Object.prototype.hasOwnProperty.call(body, "session_continuity") && !supportedContinuity(body.session_continuity)) {
          return Response.json({ error: "Unsupported or unsafe session continuity schema" }, { status: 400, headers: apiHeaders });
        }
        if (Object.prototype.hasOwnProperty.call(body, "roadmap") && !supportedRoadmapInput(body.roadmap)) {
          return Response.json({ error: "Unsupported roadmap payload (schema_version 1; markdown 1.." + ROADMAP_MAX_CHARS + " chars; revision a hex commit or null; uncommitted a boolean or null)" }, { status: 400, headers: apiHeaders });
        }
        // s920 (W1): compare-and-swap on the published revision. /api/sync was
        // last-writer-wins, and 10 of 500 syncs had rolled the site back to an
        // ancestor or overwritten it from a diverged tree. A pusher that
        // checked the live revision (scripts/push-dashboard.sh, P2) sends what
        // it saw as expected_git_hash; if the stored revision has moved since,
        // the write is refused with 409 and nothing is stored. Enforced only
        // when the body carries expected_git_hash as a string, so a pusher that
        // predates the field (the other seat's older script) is unaffected;
        // force: true bypasses it only for a key that holds the "sync:force"
        // scope (never the legacy shared SYNC_KEY); for any other key force is
        // ignored. Re-pushing the stored revision always passes.
        // KV has no atomic CAS, so two syncs inside about a second can still
        // interleave; at this write rate that window is accepted.
        const forced = body.force === true && hasScope(requestIdentity(request), "sync:force");
        if (typeof body.expected_git_hash === "string" && !forced) {
          let storedHash = "";
          const meta = await readSyncMeta(env);
          if (meta && typeof meta.git_hash === "string") {
            storedHash = meta.git_hash;
          } else {
            // No sync-meta yet (the first sync after this check deployed):
            // the newest history row carries the same git_hash.
            try {
              const h = await env.PHYSPROOF.get("history", "json");
              if (Array.isArray(h) && h.length && h[h.length - 1] && typeof h[h.length - 1].git_hash === "string") storedHash = h[h.length - 1].git_hash;
            } catch { storedHash = ""; }
          }
          const incoming = typeof body.git_hash === "string" ? body.git_hash : "";
          if (storedHash && !sameRevision(body.expected_git_hash, storedHash) && !sameRevision(incoming, storedHash)) {
            return Response.json({
              error: "Revision conflict: the live dashboard is at " + storedHash + ", not the expected " + (body.expected_git_hash || "(none)")
                + ". Another publisher wrote after this push checked; pull and merge, then push again (a key with the sync:force scope may send force: true).",
              code: "revision_conflict",
              live_git_hash: storedHash,
              expected_git_hash: body.expected_git_hash,
              git_hash: incoming,
            }, { status: 409, headers: apiHeaders });
          }
        }
        // One stamp per sync: state.synced_at, last-sync, sync-meta, the roadmap
        // copy and the history row all carry the same instant, so a reader can
        // tell that two keys came from the same POST.
        const syncedAt = new Date().toISOString();
        const state = {
          sorry_db: body.sorry_db,
          audit: body.audit || {},
          build_status: body.build_status || "unknown",
          git_hash: body.git_hash || "",
          lessons: body.lessons || "",
          synced_at: syncedAt,
        };
        var kvWrites = [env.PHYSPROOF.put("current-state", JSON.stringify(state))];
        if (body.audit) kvWrites.push(env.PHYSPROOF.put("audit-db", JSON.stringify(body.audit)));
        if (body.claude_md) kvWrites.push(env.PHYSPROOF.put("claude-md", body.claude_md));
        if (body.claude_nature) kvWrites.push(env.PHYSPROOF.put("claude-nature", body.claude_nature));
        if (body.claude_nature_meta) kvWrites.push(env.PHYSPROOF.put("claude-nature-meta", JSON.stringify(body.claude_nature_meta)));
        if (body.heartbeats) {
          const hbJson = JSON.stringify(body.heartbeats);
          kvWrites.push(env.PHYSPROOF.put("heartbeats", hbJson, { metadata: { etag: buildStrongEtag("hb", hbJson) } }));
        }
        if (body.readme) kvWrites.push(env.PHYSPROOF.put("readme", body.readme));
        if (body.fun100) kvWrites.push(env.PHYSPROOF.put("fun100-done", body.fun100));
        if (body.crazy200) kvWrites.push(env.PHYSPROOF.put("crazy200-done", body.crazy200));
        if (body.curious300) kvWrites.push(env.PHYSPROOF.put("curious300-done", body.curious300));
        if (body.deep400) kvWrites.push(env.PHYSPROOF.put("deep400-done", body.deep400));
        if (body.honest500) kvWrites.push(env.PHYSPROOF.put("honest500-done", body.honest500));
        if (body.patient600) kvWrites.push(env.PHYSPROOF.put("patient600-done", body.patient600));
        if (body.lucid700) kvWrites.push(env.PHYSPROOF.put("lucid700-done", body.lucid700));
        if (body.building800) kvWrites.push(env.PHYSPROOF.put("building800-done", body.building800));
        if (body.docs) {
          for (const [name, content] of Object.entries(body.docs)) {
            kvWrites.push(env.PHYSPROOF.put("doc-" + name.toLowerCase(), content));
          }
        }
        if (body.statement_audit) kvWrites.push(env.PHYSPROOF.put("statement-audit", body.statement_audit));
        if (body.formalization_telescope) kvWrites.push(env.PHYSPROOF.put("formalization-telescope", body.formalization_telescope));
        if (body.references) {
          const rfJson = JSON.stringify(body.references);
          kvWrites.push(env.PHYSPROOF.put("references", rfJson, { metadata: { etag: buildStrongEtag("rf", rfJson) } }));
        }
        if (body.narratives) {
          const nrJson = JSON.stringify(body.narratives);
          kvWrites.push(env.PHYSPROOF.put("narratives", nrJson, { metadata: { etag: buildStrongEtag("nr", nrJson) } }));
        }
        if (body.mathlib_imports) kvWrites.push(env.PHYSPROOF.put("mathlib-imports", JSON.stringify(body.mathlib_imports)));
        if (body.lean_file_index) kvWrites.push(env.PHYSPROOF.put("lean-file-index", JSON.stringify(body.lean_file_index)));
        if (body.intelligence) kvWrites.push(env.PHYSPROOF.put("intelligence", JSON.stringify(body.intelligence)));
        if (body.progress) kvWrites.push(env.PHYSPROOF.put("progress-observatory", JSON.stringify(body.progress)));
        if (body.session_continuity) kvWrites.push(env.PHYSPROOF.put("session-continuity", JSON.stringify(body.session_continuity)));
        if (body.paper_currentness) kvWrites.push(env.PHYSPROOF.put('paper-currentness', JSON.stringify(body.paper_currentness)));
        if (body.roadmap) kvWrites.push(env.PHYSPROOF.put("roadmap", JSON.stringify({ schema_version: 1, markdown: body.roadmap.markdown,
          revision: body.roadmap.revision || null, uncommitted: typeof body.roadmap.uncommitted === "boolean" ? body.roadmap.uncommitted : null,
          synced_at: syncedAt })));
        // s920 (W2): keep the small heartbeats-summary key in step with the
        // heartbeats this sync carries (the push's own summary when present,
        // else derived from body.heartbeats), so the overlay in GET
        // /api/intelligence agrees with /api/heartbeats after a full push too.
        const syncHb = (body.intelligence && validHeartbeatsSummary(body.intelligence.heartbeats_summary))
          ? body.intelligence.heartbeats_summary : heartbeatsSummaryFrom(body.heartbeats);
        if (syncHb) kvWrites.push(env.PHYSPROOF.put("heartbeats-summary", JSON.stringify({
          count: syncHb.count, svg_count: typeof syncHb.svg_count === "number" ? syncHb.svg_count : 0,
          latest_label: syncHb.latest_label === undefined ? null : syncHb.latest_label,
          generated: typeof syncHb.generated === "string" ? syncHb.generated : null })));
        if (body.universe_metrics) kvWrites.push(env.PHYSPROOF.put("universe-metrics", JSON.stringify(body.universe_metrics)));
        // s873 (MORE-audit H): durable lessons store — journal insights from
        // .strategy-index.json, its own key so /api/intelligence stays lean.
        if (body.lessons_index) {
          const lsJson = JSON.stringify(body.lessons_index);
          kvWrites.push(env.PHYSPROOF.put("lessons-index", lsJson, { metadata: { etag: buildStrongEtag("ls", lsJson) } }));
        }
        if (body.briefing) {
          kvWrites.push(env.PHYSPROOF.put("session-briefing", body.briefing));
          kvWrites.push(env.PHYSPROOF.put("session-briefing-meta", JSON.stringify({
            session_id: body.briefing_session_id || "",
            synced_at: syncedAt,
            size_bytes: body.briefing.length,
          })));
        }
        // s920 (W1): the revision this sync published, in a ~100-byte key the
        // compare-and-swap above can read without parsing the ~2 MB
        // current-state. nonce is the push's own provenance nonce
        // (sorry_db.publish.nonce) when it sends one.
        const publishRec = body.sorry_db && typeof body.sorry_db === "object" ? body.sorry_db.publish : null;
        kvWrites.push(env.PHYSPROOF.put("sync-meta", JSON.stringify({
          git_hash: body.git_hash || "", synced_at: syncedAt,
          nonce: publishRec && typeof publishRec.nonce === "string" ? publishRec.nonce.slice(0, 64) : null,
        })));
        // Wait for every data write, failed or not: one that failed may still
        // have left the others stored, so the served body can have changed.
        const failedWrites = (await Promise.allSettled(kvWrites)).filter(r => r.status === "rejected");
        let failure = failedWrites.length
          ? failedWrites.length + " of " + kvWrites.length + " data writes failed (" + String(failedWrites[0].reason && failedWrites[0].reason.message || failedWrites[0].reason) + ")"
          : null;
        // The history append is best-effort: its read-modify-write already
        // loses a row when two syncs interleave (see the compare-and-swap
        // above), and its failure must not keep last-sync from moving. A sync
        // whose data writes failed appends no row; its re-push will.
        if (!failure) {
          try {
            const history = await env.PHYSPROOF.get("history", "json") || [];
            const stats = body.sorry_db?.stats || {};
            history.push({
              timestamp: syncedAt,
              total: stats.total || 0, done: stats.done || 0,
              ready: stats.ready || 0, blocked: stats.blocked || 0,
              stuck: stats.stuck || 0, git_hash: body.git_hash || "",
            });
            await env.PHYSPROOF.put("history", JSON.stringify(history.slice(-500)));
          } catch (e) {
            failure = "the history row was not appended (" + String(e && e.message || e) + ")";
          }
        }
        // last-sync is the /api/state ETag's version stamp for everything this
        // sync wrote, so it goes after those writes and is written whatever
        // they did: once any may have landed, a stamp left behind would let a
        // 304 pin the old body. The order holds only where KV reads see the
        // writes as made (the writing location). A distant edge can pair the
        // new stamp with an older value for about a minute; the settling mark
        // in GET /api/state bounds how long that can sit behind a 304, and the
        // SPA refetches a full body whose stamps disagree (fetchData).
        await env.PHYSPROOF.put("last-sync", syncedAt);
        _kvWriteSeq++;
        if (failure) {
          // Reported after the stamp, so a failed sync still rotates the ETag.
          // Not a 200: the pusher records no publication and retries, and the
          // compare-and-swap lets the retry through (sync-meta already holds
          // this git_hash, or still holds the expected one).
          return Response.json({
            error: "Sync incomplete: " + failure + ". last-sync was still moved to " + syncedAt + "; push again.",
            code: "sync_incomplete",
            timestamp: syncedAt,
          }, { status: 500, headers: apiHeaders });
        }
        return Response.json({ ok: true, timestamp: state.synced_at }, { headers: apiHeaders });
      }

      if (path === "/api/session" && request.method === "POST") {
        const authErr = checkAuth(request, env, "session");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/session", request, apiHeaders);
        if (rlErr) return rlErr;
        const rawBody = await request.text();
        if (rawBody.length > 2 * 1024 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        const body = JSON.parse(rawBody);
        // Support bulk: { sessions: [...] } or single: { session_id, ... }
        const entries = Array.isArray(body.sessions) ? body.sessions : [body];
        const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
        // Dedup-normalized ids touched by THIS post — limits the per-session
        // key re-puts below to entries that could actually have changed.
        const numNorm = function (sid) { return /^\d+$/.test(sid) ? String(parseInt(sid, 10)) : sid; };
        const incomingIds = new Set();
        for (const item of entries) {
          const sid = String(item.session_id || item.id || sessions.length + 1);
          incomingIds.add(numNorm(sid));
          const idx = sessions.findIndex(s => String(s.id) === sid || String(s.session_id) === sid);
          const existing = idx >= 0 ? sessions[idx] : null;
          const entry = {
            id: sid,
            summary: item.summary || "",
            goal: item.goal || "",
            result: item.result || "",
            markdown: item.markdown || "",
            svg: item.svg || (existing ? existing.svg || "" : ""),
            // Portrait mobile twin. Without this the worker would silently
            // drop the field and the journal's mobile twins would never
            // render. undefined serialises away, so single-artwork sessions
            // stay lean.
            svg_mobile: item.svg_mobile || (existing ? existing.svg_mobile : undefined),
            sorrys_proved: item.sorrys_proved || 0,
            timestamp: existing ? existing.timestamp : new Date().toISOString(),
            pushed_at: new Date().toISOString(),
          };
          if (idx >= 0) { sessions[idx] = entry; } else { sessions.push(entry); }
        }
        // Deduplicate: only collapse purely numeric IDs (e.g. "079" and "79").
        // IDs with non-numeric suffixes (e.g. "147a", "147b") are kept as distinct entries.
        const seen = new Map();
        for (const s of sessions) {
          const sid = String(s.id);
          const isPureNum = /^\d+$/.test(sid);
          const dedupKey = isPureNum ? String(parseInt(sid, 10)) : sid;
          const existing = seen.get(dedupKey);
          if (!existing || (isPureNum && sid.length >= String(existing.id).length)) {
            seen.set(dedupKey, s);
          }
        }
        const deduped = Array.from(seen.values());
        sessions.length = 0;
        sessions.push(...deduped);
        sessions.sort(function(a, b) {
          var na = parseFloat(a.id) || parseInt(a.id, 10) || 0;
          var nb = parseFloat(b.id) || parseInt(b.id, 10) || 0;
          if (na !== nb) return na - nb;
          return String(a.id).localeCompare(String(b.id));
        });
        const cappedSessions = sessions.slice(-100);
        const lastCapped = cappedSessions.length ? cappedSessions[cappedSessions.length - 1] : null;
        const sessMeta = {
          sessionCount: cappedSessions.length,
          sessionsSig: lastCapped ? String(lastCapped.pushed_at || lastCapped.timestamp || "") + "#" + cappedSessions.length : "",
        };
        await env.PHYSPROOF.put("sessions", JSON.stringify(cappedSessions), { metadata: sessMeta });
        // Per-session keys (s577): in addition to the capped blob above (which
        // feeds /api/state's last-30), write each session to its own
        // `session:<id>` key so the full, uncapped history is browsable via
        // /api/sessions (index from list metadata) and /api/session/:id (full
        // entry). Distinct keys => no shared-key write contention, and no -100
        // cap. We rebuild the entry from the deduped/sorted list so per-key and
        // blob agree — but re-put ONLY keys whose id arrived in this POST
        // (audit 2026-06-10): the other ~99 deduped values are byte-identical,
        // and rewriting them turned a 39-chunk journal push into ~4,300 KV
        // writes brushing the 1-write/sec/key limit. KV list metadata stays
        // < 1KB (goal truncated) so the index can be served without value reads.
        await Promise.all(deduped.filter(function (s) {
          return incomingIds.has(numNorm(String(s.id)));
        }).map(function (s) {
          var meta = {
            id: String(s.id),
            goal: (s.goal || "").slice(0, 180),
            sorrys_proved: s.sorrys_proved || 0,
            timestamp: s.timestamp || "",
          };
          return env.PHYSPROOF.put("session:" + String(s.id), JSON.stringify(s), { metadata: meta });
        }));
        // sessions are served by /api/state, whose ETag derives from last-sync
        // + last-activity — bump it so conditional requests see the new
        // journal instead of 304ing on stale data (audit 2026-06-10).
        const actTs = new Date().toISOString();
        await env.PHYSPROOF.put("last-activity", actTs);
        _kvWriteSeq++;
        return Response.json({ ok: true, count: entries.length }, { headers: apiHeaders });
      }

      // GET /api/sessions — list all session journals (id, goal, sorrys_proved)
      // GET /api/session/:id — check if a specific session exists
      if (path === "/api/sessions" && request.method === "GET") {
        // Uncapped index (s577): list `session:*` keys and read their metadata
        // (id/goal/sorrys_proved) WITHOUT fetching values. Falls back to the
        // legacy blob if per-key storage hasn't been populated yet (zero-downtime
        // before the first re-push). KV list returns up to 1000 keys/call, so
        // follow the cursor until list_complete — the session count is past
        // 600 and growing; a single page would silently truncate at 1000
        // (audit 2026-06-10).
        let listed = await env.PHYSPROOF.list({ prefix: "session:" });
        const listedKeys = (listed && listed.keys) ? listed.keys.slice() : [];
        while (listed && !listed.list_complete && listed.cursor) {
          listed = await env.PHYSPROOF.list({ prefix: "session:", cursor: listed.cursor });
          if (listed && listed.keys) listedKeys.push(...listed.keys);
        }
        let summary;
        if (listedKeys.length > 0) {
          summary = listedKeys.map(function(k) {
            const m = k.metadata || {};
            return { id: m.id || k.name.replace("session:", ""), goal: m.goal || "", sorrys_proved: m.sorrys_proved || 0 };
          });
          summary.sort(function(a, b) {
            const na = parseFloat(a.id) || 0, nb = parseFloat(b.id) || 0;
            if (na !== nb) return na - nb;
            return String(a.id).localeCompare(String(b.id));
          });
        } else {
          const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
          summary = sessions.map(function(s) {
            return { id: s.id, goal: s.goal || "", sorrys_proved: s.sorrys_proved || 0 };
          });
        }
        return Response.json({ sessions: summary, count: summary.length }, { headers: apiHeaders });
      }

      if (path.startsWith("/api/session/") && request.method === "GET") {
        const sid = path.replace("/api/session/", "");
        // Full single-session fetch (s577): return the complete entry (incl.
        // markdown + svg) so the client can lazy-load journals beyond the last
        // 30 that /api/state ships. Try the per-key store first, then fall back
        // to scanning the legacy blob (handles the pre-re-push window).
        let match = await env.PHYSPROOF.get("session:" + sid, "json");
        if (!match) {
          const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
          match = sessions.find(function(s) {
            return String(s.id) === sid || String(parseInt(s.id, 10)) === sid;
          }) || null;
        }
        if (match) {
          return Response.json({ ok: true, session: match }, { headers: apiHeaders });
        }
        return Response.json({ ok: false, error: "Session not found" }, { status: 404, headers: apiHeaders });
      }

      // DELETE /api/session/:id — remove a session from KV (s470).
      //
      // Needed for cleaning up phantom auto-stub journals that the
      // session-loop's auto-generator emitted before end-session.sh's
      // PHANTOM_DETECTED guard was tightened. Auth-gated (X-Sync-Key);
      // rate-limited. Returns 404 if the session ID isn't present.
      // No-op if the session is already absent.
      if (path.startsWith("/api/session/") && request.method === "DELETE") {
        const authErr = checkAuth(request, env, "session");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/session-delete", request, apiHeaders);
        if (rlErr) return rlErr;
        const sid = path.replace("/api/session/", "");
        const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
        const before = sessions.length;
        const filtered = sessions.filter(function(s) {
          return !(String(s.id) === sid || String(parseInt(s.id, 10)) === sid);
        });
        if (filtered.length === before) {
          // Not in the blob, but it may still exist as a per-key entry (s577).
          // Read it first: blindly deleting and then returning 404 made a
          // successful per-key delete look like a failure to cleanup scripts
          // checking the status code (audit 2026-06-10). 404 only when
          // NEITHER store contained the id.
          const perKey = await env.PHYSPROOF.get("session:" + sid);
          if (perKey === null) {
            return Response.json({ ok: false, error: "Session not found" }, { status: 404, headers: apiHeaders });
          }
          await env.PHYSPROOF.delete("session:" + sid);
          await env.PHYSPROOF.put("last-activity", new Date().toISOString());
          _kvWriteSeq++;
          return Response.json({ ok: true, id: sid, removed: 1 }, { headers: apiHeaders });
        }
        const lastFiltered = filtered.length ? filtered[filtered.length - 1] : null;
        await env.PHYSPROOF.put("sessions", JSON.stringify(filtered), {
          metadata: {
            sessionCount: filtered.length,
            sessionsSig: lastFiltered ? String(lastFiltered.pushed_at || lastFiltered.timestamp || "") + "#" + filtered.length : "",
          },
        });
        await env.PHYSPROOF.delete("session:" + sid);  // s577: drop the per-key copy too
        // sessions feed /api/state — rotate its ETag (audit 2026-06-10).
        await env.PHYSPROOF.put("last-activity", new Date().toISOString());
        _kvWriteSeq++;
        return Response.json({ ok: true, id: sid, removed: before - filtered.length }, { headers: apiHeaders });
      }

      if (path === "/api/claude-md") {
        const claudeMd = await env.PHYSPROOF.get("claude-md") || "No CLAUDE.md synced yet.";
        return new Response(claudeMd, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/claude-nature" && request.method === "POST") {
        const authErr = checkAuth(request, env, "claude-nature");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/claude-nature", request, apiHeaders);
        if (rlErr) return rlErr;
        const rawBody = await request.text();
        if (rawBody.length > 1 * 1024 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        const body = JSON.parse(rawBody);
        var kvWrites = [];
        if (body.content) kvWrites.push(env.PHYSPROOF.put("claude-nature", body.content));
        if (body.meta) kvWrites.push(env.PHYSPROOF.put("claude-nature-meta", JSON.stringify(body.meta)));
        await Promise.all(kvWrites);
        return Response.json({ ok: true, synced: kvWrites.length }, { headers: apiHeaders });
      }

      if (path === "/api/claude-nature") {
        const claudeNature = await env.PHYSPROOF.get("claude-nature")
          || "No Claude.Nature.md synced yet. Claude will write one when given the space to.";
        return new Response(claudeNature, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/claude-nature-meta") {
        const meta = await env.PHYSPROOF.get("claude-nature-meta", "json")
          || { updated_at: "", added_lines: 0, removed_lines: 0,
               added_sections: [], removed_sections: [], changed_sections: [], is_new: false };
        return Response.json(meta, { headers: apiHeaders });
      }

      if (path === "/api/readme") {
        const readme = await env.PHYSPROOF.get("readme") || "No README.md synced yet.";
        return new Response(readme, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/briefing") {
        // The session briefing is the agent's local working notes (gitignored
        // in the repo); only a request with a valid write key may read it.
        if (!isAuthorized(request, env)) {
          return Response.json({ error: "unauthorized" }, { status: 401, headers: apiHeaders });
        }
        const briefing = await env.PHYSPROOF.get("session-briefing")
          || "No session briefing synced yet. The briefing is written by `make session` and pushed as part of the next dashboard sync.";
        return new Response(briefing, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/briefing-meta") {
        const meta = await env.PHYSPROOF.get("session-briefing-meta", "json")
          || { session_id: "", synced_at: "", size_bytes: 0 };
        return Response.json(meta, { headers: apiHeaders });
      }

      if (path === "/api/doc") {
        const name = url.searchParams.get("name");
        const allowed = ["ARCHITECTURE", "SESSION-PROTOCOL", "BRIEFING-SYSTEM", "PARALLEL-SESSIONS", "AUDIT-PROTOCOL", "DASHBOARD-GUIDE", "GOTCHAS", "FRONTIER-RESEARCH"];
        if (!name || !allowed.includes(name)) {
          return new Response("Not found", { status: 404, headers: apiHeaders });
        }
        const doc = await env.PHYSPROOF.get("doc-" + name.toLowerCase());
        if (!doc) return new Response("Document not synced yet.", { status: 404, headers: apiHeaders });
        return new Response(doc, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/fun100") {
        const fun100 = await env.PHYSPROOF.get("fun100-done");
        if (!fun100) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(fun100, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/crazy200") {
        const crazy200 = await env.PHYSPROOF.get("crazy200-done");
        if (!crazy200) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(crazy200, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/curious300") {
        const curious300 = await env.PHYSPROOF.get("curious300-done");
        if (!curious300) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(curious300, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/deep400") {
        const deep400 = await env.PHYSPROOF.get("deep400-done");
        if (!deep400) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(deep400, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/honest500") {
        const honest500 = await env.PHYSPROOF.get("honest500-done");
        if (!honest500) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(honest500, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/patient600") {
        const patient600 = await env.PHYSPROOF.get("patient600-done");
        if (!patient600) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(patient600, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/lucid700") {
        const lucid700 = await env.PHYSPROOF.get("lucid700-done");
        if (!lucid700) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(lucid700, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/building800") {
        const building800 = await env.PHYSPROOF.get("building800-done");
        if (!building800) return new Response("Essay not found", { status: 404, headers: apiHeaders });
        return new Response(building800, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/statement-audit") {
        const audit = await env.PHYSPROOF.get("statement-audit");
        if (!audit) return new Response("Document not found", { status: 404, headers: apiHeaders });
        return new Response(audit, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/telescope") {
        const telescope = await env.PHYSPROOF.get("formalization-telescope");
        if (!telescope) return new Response("Document not found", { status: 404, headers: apiHeaders });
        return new Response(telescope, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      if (path === "/api/file") {
        const filePath = url.searchParams.get("path");
        // The old guard required a slash after "PhysProof", so the root import
        // file — which the header logo links to — always 400'd. Hyphens are
        // allowed in path segments now too; "." stays out of the character
        // class, so ".." traversal remains unrepresentable.
        if (!filePath || !/^PhysProof(\.lean|\/[\w/-]+\.lean)$/.test(filePath)) {
          return new Response("Invalid path", { status: 400, headers: apiHeaders });
        }
        const content = await env.PHYSPROOF.get("lean-file:" + filePath);
        if (!content) return new Response("File not found", { status: 404, headers: apiHeaders });
        return new Response(content, { headers: { ...apiHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }

      // Declaration index: name -> file:line for every declaration in the
      // library, plus per-file outlines, axiom trust levels, and honest-count
      // detector marks. Lazy by design — ~1.5 MB raw / ~370 KB gzipped
      // (October 2026), fetched once on first use and cached client-side,
      // never in /api/state.
      if (path === "/api/decl-index") {
        const lastSync = await env.PHYSPROOF.get("last-sync");
        const stamp = typeof lastSync === "string" && lastSync ? lastSync : null;
        const diHeaders = {
          ...apiHeaders,
          "Content-Type": "application/json; charset=utf-8",
          "Cache-Control": "public, max-age=300",
        };
        const inm = request.headers.get("If-None-Match");
        if (inm && stamp) {
          const memo = getFreshRouteEtagMemo("decl-index", stamp);
          if (memo && etagMatches(inm, memo.etag)) {
            return new Response(null, { status: 304, headers: { ...diHeaders, "ETag": memo.etag } });
          }
        }
        const { value: idx, metadata } = await kvGetTextWithMeta(env, "decl-index");
        if (!idx) return new Response("Index not built", { status: 404, headers: apiHeaders });
        let etag = (metadata && typeof metadata.etag === "string") ? metadata.etag : null;
        if (!etag && stamp) {
          const memo = getFreshRouteEtagMemo("decl-index", stamp);
          if (memo) etag = memo.etag;
        }
        if (!etag) etag = buildStrongEtag("di", idx);
        if (stamp) rememberRouteEtag("decl-index", stamp, etag);
        return revalidated(request, idx, { ...diHeaders, "ETag": etag });
      }

      if (path === "/api/paper") {
        const filePath = url.searchParams.get("path");
        if (!filePath) return new Response("Missing path", { status: 400, headers: apiHeaders });
        if (!paperPath(filePath)) {
          return new Response("Invalid path", { status: 400, headers: apiHeaders });
        }
        const wantArchive = url.searchParams.get('archive') === '1';
        // Paper HTML comes from KV (LLM-generated): sandboxed CSP, see http.js.
        const securityHeaders = paperSecurityHeaders(url.origin);
        const { report, synced } = await readPaperCurrentness(env);
        const row = report?.files[filePath];
        const inm = request.headers.get('If-None-Match');
        if (row && (wantArchive || (synced && row.status === 'current'))) {
          const paperEtag = '"pp-' + (wantArchive ? 'ar-' : 'cu-') + row.paper_sha256.slice(0, 16) + '"';
          const memoKey = filePath + '|' + (wantArchive ? '1' : '0') + '|' + row.paper_sha256;
          if (inm && _paperRenderMemo.has(memoKey) && etagMatches(inm, paperEtag)) {
            return new Response(null, { status: 304, headers: { ...apiHeaders, ...securityHeaders,
              'Content-Type': 'text/html; charset=utf-8', 'ETag': paperEtag,
              'X-Paper-Status': wantArchive ? 'archived' : 'current-inputs' } });
          }
        }
        const { value: content, metadata: paperMeta } = await kvGetTextWithMeta(env, 'paper:' + filePath);
        let actualSha = (paperMeta && typeof paperMeta.sha256 === 'string') ? paperMeta.sha256 : null;
        if (!actualSha && content && row) {
          const cached = _paperRenderMemo.get(filePath + '|sha|' + content.length);
          if (cached && cached.sample === content.slice(0, 64) + content.slice(-64)) actualSha = cached.sha;
          else {
            actualSha = await paperContentHash(content);
            if (_paperRenderMemo.size >= 32) _paperRenderMemo.delete(_paperRenderMemo.keys().next().value);
            _paperRenderMemo.set(filePath + '|sha|' + content.length, { sample: content.slice(0, 64) + content.slice(-64), sha: actualSha });
          }
        }
        const matches = !!content && !!row && actualSha === row.paper_sha256;
        const current = matches && synced && row.status === 'current';
        if (wantArchive && content && matches) {
          const paperEtag = '"pp-ar-' + row.paper_sha256.slice(0, 16) + '"';
          const memoKey = filePath + '|1|' + row.paper_sha256;
          if (_paperRenderMemo.size >= 32 && !_paperRenderMemo.has(memoKey)) _paperRenderMemo.delete(_paperRenderMemo.keys().next().value);
          _paperRenderMemo.set(memoKey, true);
          const archHeaders = { ...apiHeaders, ...securityHeaders,
            'Content-Type': 'text/html; charset=utf-8', 'ETag': paperEtag, 'X-Paper-Status': 'archived' };
          if (etagMatches(inm, paperEtag)) return new Response(null, { status: 304, headers: archHeaders });
          const notice = '<aside role="note" style="padding:1rem;border:2px solid #b7791f">'
            + '<strong>Archived generated draft</strong><p>Generated ' + escapeHtml(row.generated_at || 'at an unrecorded date')
            + '. This retained text may contain obsolete claims or proof status; matching inputs is not scientific review.</p>'
            + '<a href="/api/file?path=' + encodeURIComponent(filePath) + '">Read the current Lean source</a></aside>';
          const page = '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8">'
            + '<meta name="viewport" content="width=device-width,initial-scale=1">'
            + '<title>Archived draft — ' + escapeHtml(filePath.split('/').pop()) + '</title>'
            + '<style>body{max-width:850px;margin:2rem auto;padding:0 1rem;font:18px/1.65 Georgia,serif;color:#222;background:#fffdf8}aside{font:16px/1.5 system-ui;margin-bottom:2rem}a{color:#075985}.katex-display{overflow:auto}pre{overflow:auto}article code{overflow-wrap:anywhere}img,svg{max-width:100%;height:auto}</style>'
            + '<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">'
            + '<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js" integrity="sha384-Rma6DA2IPUwhNxmrB/7S3Tno0YY7sFu9WSYMCuulLhIqYSGZ2gKCJWIqhBWqMQfh" crossorigin="anonymous"></script>'
            + '<script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js" integrity="sha384-hCXGrW6PitJEwbkoStFjeJxv+fSOOQKOPbJxSfM6G5sWZjAyWhXiTIIAmQqnlLlh" crossorigin="anonymous"></script>'
            + '</head><body>' + notice + '<article>' + content + '</article>'
            + String.raw`<script>window.addEventListener("DOMContentLoaded",function(){if(window.renderMathInElement)renderMathInElement(document.querySelector("article"),{delimiters:[{left:"$$",right:"$$",display:true},{left:"$",right:"$",display:false}],throwOnError:false,preProcess:function(math){return math.split("\\begin{psmallmatrix}").join("\\left(\\begin{smallmatrix}").split("\\end{psmallmatrix}").join("\\end{smallmatrix}\\right)");}});});</script></body></html>`;
          return new Response(withGlossaryTooltips(page), { headers: archHeaders });
        }
        if (!current) {
          return Response.json({ error: 'No current generated paper is available', paper_status: row?.status || 'unverified',
            reasons: !synced ? ['publication-unverified'] : !matches ? ['paper-bytes-unverified'] : row.reasons,
            generated_at: matches ? row.generated_at : null, archive_available: matches,
          }, { status: 404, headers: apiHeaders });
        }
        const paperEtag = '"pp-cu-' + row.paper_sha256.slice(0, 16) + '"';
        const memoKey = filePath + '|0|' + row.paper_sha256;
        if (_paperRenderMemo.size >= 32 && !_paperRenderMemo.has(memoKey)) _paperRenderMemo.delete(_paperRenderMemo.keys().next().value);
        _paperRenderMemo.set(memoKey, true);
        const curHeaders = { ...apiHeaders, ...securityHeaders,
          'Content-Type': 'text/html; charset=utf-8', 'ETag': paperEtag, 'X-Paper-Status': 'current-inputs' };
        if (etagMatches(inm, paperEtag)) return new Response(null, { status: 304, headers: curHeaders });
        return new Response(withGlossaryTooltips(content), { headers: curHeaders });
      }


      // === Analytics ===

      // Unauthenticated, so cache misses (which query Cloudflare's GraphQL API
      // and write KV) are limited to 10 a minute per client address.
      if (path === "/api/analytics") {
        return analyticsResponse(url, env, apiHeaders, { limit: () => checkRateLimit("/api/analytics:miss", request, apiHeaders, 10) });
      }

      // === RSS Feed ===

      if (path === "/feed.xml") {
        const sessions = await env.PHYSPROOF.get("sessions", "json") || [];
        const revSessions = sessions.slice().reverse().slice(0, 30);
        const items = revSessions.map(s => {
          const sid = s.id || s.session_id || "?";
          const title = `Session #${sid}` + (s.goal ? ` — ${escXml(s.goal)}` : "");
          const proved = s.sorrys_proved ? `<p>${s.sorrys_proved} sorry(s) proved.</p>` : "";
          const desc = escXml(s.summary || s.result || s.goal || "");
          const pubDate = s.timestamp ? new Date(s.timestamp).toUTCString() : "";
          const body = s.markdown || "";
          const safeBody = escXml(body).replace(/\]\]>/g, ']]]]><![CDATA[>');
          const contentEncoded = body ? `\n      <content:encoded><![CDATA[<pre style="white-space:pre-wrap;font-family:monospace;font-size:13px;line-height:1.6">${safeBody}</pre>]]></content:encoded>` : "";
          return `    <item>
      <title>${title}</title>
      <link>https://physproof.thisness.us/live</link>
      <guid isPermaLink="false">physproof-session-${sid}</guid>
      <description>${desc}${proved ? " " + escXml(proved) : ""}</description>${contentEncoded}${pubDate ? `\n      <pubDate>${pubDate}</pubDate>` : ""}
    </item>`;
        }).join("\n");
        const lastBuildDate = sessions.length > 0 && sessions[sessions.length - 1].timestamp
          ? new Date(sessions[sessions.length - 1].timestamp).toUTCString() : new Date().toUTCString();
        const rss = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom" xmlns:content="http://purl.org/rss/1.0/modules/content/">
  <channel>
    <title>PhysProof Session Journal</title>
    <link>https://physproof.thisness.us/live</link>
    <atom:link href="https://physproof.thisness.us/feed.xml" rel="self" type="application/rss+xml"/>
    <description>Session journals from PhysProof — formalizing the Yang-Mills mass gap in Lean 4</description>
    <language>en-us</language>
    <lastBuildDate>${lastBuildDate}</lastBuildDate>
${items}
  </channel>
</rss>`;
        return new Response(rss, { headers: { ...reqCors, "Content-Type": "application/rss+xml; charset=utf-8", "Cache-Control": "public, max-age=300", "X-Content-Type-Options": "nosniff" } });
      }

      // Heartbeats RSS feed — companion to /feed.xml (sessions). Serves the
      // hourly Claude.Nature.md heartbeat reflections (heartbeats.md →
      // heartbeats.json → KV "heartbeats") so the dashboard's HEARTBEATS frame
      // can carry an RSS link beside the session-journal one. Newest first.
      if (path === "/heartbeats.xml") {
        const hb = await env.PHYSPROOF.get("heartbeats", "json") || { entries: [], generated: "" };
        const entries = (hb.entries || []).slice(0, 30);
        const items = entries.map(e => {
          const label = e.label || e.n || "?";
          const title = `Heartbeat ${escXml(label)}` + (e.title ? ` — ${escXml(e.title)}` : "");
          const desc = escXml(e.haiku || e.title || "");
          let pubDate = "";
          if (e.date) {
            const dt = new Date(`${e.date}T${e.time || "00:00"}:00Z`);
            if (!isNaN(dt.getTime())) pubDate = dt.toUTCString();
          }
          const body = e.body_md || "";
          const safeBody = escXml(body).replace(/\]\]>/g, ']]]]><![CDATA[>');
          const contentEncoded = body ? `\n      <content:encoded><![CDATA[<pre style="white-space:pre-wrap;font-family:monospace;font-size:13px;line-height:1.6">${safeBody}</pre>]]></content:encoded>` : "";
          return `    <item>
      <title>${title}</title>
      <link>https://physproof.thisness.us/live</link>
      <guid isPermaLink="false">physproof-heartbeat-${escXml(label)}</guid>
      <description>${desc}</description>${contentEncoded}${pubDate ? `\n      <pubDate>${pubDate}</pubDate>` : ""}
    </item>`;
        }).join("\n");
        const lastBuildDate = hb.generated ? new Date(hb.generated).toUTCString() : new Date().toUTCString();
        const rss = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom" xmlns:content="http://purl.org/rss/1.0/modules/content/">
  <channel>
    <title>PhysProof Heartbeats</title>
    <link>https://physproof.thisness.us/live</link>
    <atom:link href="https://physproof.thisness.us/heartbeats.xml" rel="self" type="application/rss+xml"/>
    <description>Hourly heartbeat reflections from PhysProof — Claude's running notes while formalizing the Yang-Mills mass gap in Lean 4</description>
    <language>en-us</language>
    <lastBuildDate>${lastBuildDate}</lastBuildDate>
${items}
  </channel>
</rss>`;
        return new Response(rss, { headers: { ...reqCors, "Content-Type": "application/rss+xml; charset=utf-8", "Cache-Control": "public, max-age=300", "X-Content-Type-Options": "nosniff" } });
      }

      // === Reports API ===

      if (path === "/api/reports" && request.method === "POST") {
        const authErr = checkAuth(request, env, "reports");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/reports", request, apiHeaders);
        if (rlErr) return rlErr;
        var reportsRawBody;
        try { reportsRawBody = await request.text(); } catch (e) {
          return Response.json({ error: "Failed to read request body" }, { status: 400, headers: apiHeaders });
        }
        // Size cap (audit 2026-06-10): mirror the sibling write routes — a
        // clear 413 beats failing deep in the per-report KV puts as a 500.
        if (reportsRawBody.length > 8 * 1024 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        var body;
        try { body = JSON.parse(reportsRawBody); } catch (e) {
          return Response.json({ error: "Invalid JSON" }, { status: 400, headers: apiHeaders });
        }
        const reports = body.reports || [];
        // replace: true → replace entire index with only these reports (removes deleted ones)
        const replace = body.replace === true;
        const existing = replace ? [] : (await env.PHYSPROOF.get("report-index", "json") || []);
        const indexMap = new Map(existing.map(r => [r.id, r]));
        // If replacing, delete old report KV entries not in the new set
        if (replace) {
          const oldIndex = await env.PHYSPROOF.get("report-index", "json") || [];
          const newIds = new Set(reports.map(r => r.id).filter(Boolean));
          for (const old of oldIndex) {
            if (old.id && !newIds.has(old.id)) {
              await env.PHYSPROOF.delete("report:" + old.id);
            }
          }
        }
        for (const report of reports) {
          if (report.id && report.markdown) {
            await env.PHYSPROOF.put("report:" + report.id, JSON.stringify(report));
            indexMap.set(report.id, {
              id: report.id,
              title: report.title || "Untitled",
              uri: report.uri || "",
              user_comment: report.user_comment || "",
              created: report.created || new Date().toISOString(),
              agents_used: report.agents_used || [],
              paper_count: report.paper_count || 0,
            });
          }
        }
        const newIndex = [...indexMap.values()].sort((a, b) => (b.created || "").localeCompare(a.created || ""));
        await env.PHYSPROOF.put("report-index", JSON.stringify(newIndex));
        return Response.json({ ok: true, count: newIndex.length }, { headers: apiHeaders });
      }

      if (path === "/api/reports" && request.method === "GET") {
        const index = await env.PHYSPROOF.get("report-index", "json") || [];
        return Response.json(index, { headers: apiHeaders });
      }

      if (path.startsWith("/api/report/")) {
        const id = path.replace("/api/report/", "").replace(/[^a-z0-9]/g, "");
        const report = await env.PHYSPROOF.get("report:" + id, "json");
        if (!report) return new Response("Not found", { status: 404, headers: apiHeaders });
        return Response.json(report, { headers: { ...reqCors, "Cache-Control": "public, max-age=300", "X-Content-Type-Options": "nosniff" } });
      }

      // === Diagram API ===

      if (path === "/api/diagrams" && request.method === "POST") {
        const authErr = checkAuth(request, env, "diagrams");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/diagrams", request, apiHeaders);
        if (rlErr) return rlErr;
        var diagramsRawBody;
        try { diagramsRawBody = await request.text(); } catch (e) {
          return Response.json({ error: "Failed to read request body" }, { status: 400, headers: apiHeaders });
        }
        // Size cap (audit 2026-06-10): mirror the sibling write routes.
        if (diagramsRawBody.length > 4 * 1024 * 1024) {
          return Response.json({ error: "Request too large" }, { status: 413, headers: apiHeaders });
        }
        var body;
        try { body = JSON.parse(diagramsRawBody); } catch (e) {
          return Response.json({ error: "Invalid JSON" }, { status: 400, headers: apiHeaders });
        }
        const diagrams = body.diagrams || [];
        const existing = await env.PHYSPROOF.get("diagram-index", "json") || [];
        const names = new Set(existing);
        for (const d of diagrams) {
          if (d.name && d.content) {
            await env.PHYSPROOF.put("diagram:" + d.name, d.content);
            names.add(d.name);
          }
        }
        await env.PHYSPROOF.put("diagram-index", JSON.stringify([...names]));
        return Response.json({ ok: true, count: names.length }, { headers: apiHeaders });
      }

      if (path === "/api/diagrams" && request.method === "GET") {
        const index = await env.PHYSPROOF.get("diagram-index", "json") || [];
        return Response.json(index, { headers: apiHeaders });
      }

      if (path.startsWith("/api/diagram/")) {
        const name = path.replace("/api/diagram/", "").replace(/[^a-z0-9-]/g, "");
        const svg = await env.PHYSPROOF.get("diagram:" + name);
        if (!svg) return new Response("Not found", { status: 404, headers: apiHeaders });
        // Agent-authored SVG from KV: nothing in it may run when opened directly.
        return new Response(svg, { headers: { ...reqCors, ...svgSecurityHeaders, "Content-Type": "image/svg+xml; charset=utf-8", "Cache-Control": "public, max-age=3600" } });
      }

      // === Search Index ===

      if (path === "/api/search-index" && request.method === "POST") {
        const authErr = checkAuth(request, env, "search-index");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/search-index", request, apiHeaders);
        if (rlErr) return rlErr;
        var siRawBody;
        try { siRawBody = await request.text(); } catch (e) {
          return Response.json({ error: "Failed to read body" }, { status: 400, headers: apiHeaders });
        }
        // Byte budget, not JS UTF-16 length: leave 1 MiB below the KV value
        // limit. Reject before either write so the previous index survives.
        const indexByteLimit = 24 * 1024 * 1024;
        if (new TextEncoder().encode(siRawBody).byteLength > indexByteLimit) {
          return new Response("Search index exceeds 24 MiB byte budget", { status: 413, headers: apiHeaders });
        }
        var siBody;
        try { siBody = JSON.parse(siRawBody); } catch (e) {
          return Response.json({ error: "Invalid JSON" }, { status: 400, headers: apiHeaders });
        }
        var chunks = siBody && siBody.chunks;
        if (!Array.isArray(chunks) || !chunks.every(chunk => chunk && typeof chunk === 'object'
          && typeof chunk.text === 'string' && paperPath(chunk.file) && typeof chunk.name === 'string'
          && Number.isSafeInteger(chunk.lineStart) && chunk.lineStart >= 0
          && Number.isSafeInteger(chunk.lineEnd) && chunk.lineEnd >= chunk.lineStart
          && (chunk.type === undefined || chunk.type === 'source' || chunk.type === 'paper')
          && (chunk.type !== 'paper' || paperHash(chunk.paper_sha256, 64)))) {
          return Response.json({ error: "Invalid search chunks" }, { status: 400, headers: apiHeaders });
        }
        const serializedIndex = JSON.stringify(chunks);
        const indexBytes = new TextEncoder().encode(serializedIndex).byteLength;
        if (indexBytes > indexByteLimit) {
          return new Response("Search index exceeds 24 MiB KV byte budget", { status: 413, headers: apiHeaders });
        }
        await env.PHYSPROOF.put("search-index", serializedIndex);
        await env.PHYSPROOF.put("search-index-meta", JSON.stringify({
          count: chunks.length,
          bytes: indexBytes,
          updated: new Date().toISOString(),
        }));
        return Response.json({ ok: true, indexed: chunks.length, bytes: indexBytes }, { headers: apiHeaders });
      }

      // Sharded upload (2026-10-25): the single-key index crossed the 24 MiB
      // byte budget (a KV value is capped at 25 MiB), so a builder that cannot
      // fit one key sends N parts to this route with a shared build id. Parts
      // land under their own keys; only the final part switches
      // search-index-meta to the new build, so a partial upload never replaces
      // the index readers see. An old Worker answers 404 here, which the
      // builder treats as "no shard support" instead of storing one part as
      // the whole index.
      if (path === "/api/search-index-shard" && request.method === "POST") {
        const authErr = checkAuth(request, env, "search-index");
        if (authErr) return authErr;
        const rlErr = checkRateLimit("/api/search-index", request, apiHeaders);
        if (rlErr) return rlErr;
        var ssRawBody;
        try { ssRawBody = await request.text(); } catch (e) {
          return Response.json({ error: "Failed to read body" }, { status: 400, headers: apiHeaders });
        }
        const shardByteLimit = 24 * 1024 * 1024;
        if (new TextEncoder().encode(ssRawBody).byteLength > shardByteLimit) {
          return new Response("Search index shard exceeds 24 MiB byte budget", { status: 413, headers: apiHeaders });
        }
        var ssBody;
        try { ssBody = JSON.parse(ssRawBody); } catch (e) {
          return Response.json({ error: "Invalid JSON" }, { status: 400, headers: apiHeaders });
        }
        var shardChunks = ssBody && ssBody.chunks;
        var shardNo = ssBody && ssBody.shard, shardCount = ssBody && ssBody.shards, buildId = ssBody && ssBody.build;
        if (!Number.isSafeInteger(shardNo) || !Number.isSafeInteger(shardCount) || shardCount < 1 || shardCount > 64
          || shardNo < 0 || shardNo >= shardCount || typeof buildId !== 'string' || !/^[0-9a-f]{12,64}$/.test(buildId)) {
          return Response.json({ error: "Invalid shard descriptor" }, { status: 400, headers: apiHeaders });
        }
        if (!Array.isArray(shardChunks) || !shardChunks.every(chunk => chunk && typeof chunk === 'object'
          && typeof chunk.text === 'string' && paperPath(chunk.file) && typeof chunk.name === 'string'
          && Number.isSafeInteger(chunk.lineStart) && chunk.lineStart >= 0
          && Number.isSafeInteger(chunk.lineEnd) && chunk.lineEnd >= chunk.lineStart
          && (chunk.type === undefined || chunk.type === 'source' || chunk.type === 'paper')
          && (chunk.type !== 'paper' || paperHash(chunk.paper_sha256, 64)))) {
          return Response.json({ error: "Invalid search chunks" }, { status: 400, headers: apiHeaders });
        }
        const serializedShard = JSON.stringify(shardChunks);
        const shardBytes = new TextEncoder().encode(serializedShard).byteLength;
        if (shardBytes > shardByteLimit) {
          return new Response("Search index shard exceeds 24 MiB KV byte budget", { status: 413, headers: apiHeaders });
        }
        const partKey = "search-index-part-" + buildId + "-" + shardNo;
        await env.PHYSPROOF.put(partKey, serializedShard);
        await env.PHYSPROOF.put(partKey + "-meta", JSON.stringify({ count: shardChunks.length, bytes: shardBytes }));
        if (shardNo !== shardCount - 1) {
          return Response.json({ ok: true, shard: shardNo, shards: shardCount, indexed: shardChunks.length, bytes: shardBytes, committed: false }, { headers: apiHeaders });
        }
        // Final part: every earlier part of this build must exist before the
        // meta switch, otherwise readers would see a truncated index.
        var totalCount = 0, totalBytes = 0;
        for (var p = 0; p < shardCount; p++) {
          const pm = await env.PHYSPROOF.get("search-index-part-" + buildId + "-" + p + "-meta", "json");
          if (!pm || !Number.isSafeInteger(pm.count)) {
            return Response.json({ error: "Missing shard " + p + " for build " + buildId + "; nothing switched" }, { status: 409, headers: apiHeaders });
          }
          totalCount += pm.count; totalBytes += pm.bytes || 0;
        }
        const previous = await env.PHYSPROOF.get("search-index-meta", "json");
        // KV is eventually consistent: an edge that already sees the new meta
        // may not yet see every new part. Keep ONE previous generation (and the
        // legacy single key for one more generation) so the read path can fall
        // back to it during that window; retire only the generation before.
        const keepPrevious = previous && typeof previous.build === 'string' && previous.build !== buildId
          && Number.isSafeInteger(previous.shards) ? { build: previous.build, shards: previous.shards } : null;
        await env.PHYSPROOF.put("search-index-meta", JSON.stringify({
          count: totalCount, bytes: totalBytes, build: buildId, shards: shardCount, updated: new Date().toISOString(),
          previous: keepPrevious,
        }));
        const retire = previous && previous.previous && typeof previous.previous.build === 'string'
          && previous.previous.build !== buildId && Number.isSafeInteger(previous.previous.shards) ? previous.previous : null;
        if (retire) {
          for (var o = 0; o < retire.shards; o++) {
            await env.PHYSPROOF.delete("search-index-part-" + retire.build + "-" + o);
            await env.PHYSPROOF.delete("search-index-part-" + retire.build + "-" + o + "-meta");
          }
        }
        // The legacy single key goes once a sharded generation has already
        // been the fallback for a full generation.
        if (keepPrevious) await env.PHYSPROOF.delete("search-index");
        return Response.json({ ok: true, shard: shardNo, shards: shardCount, indexed: totalCount, bytes: totalBytes, committed: true, build: buildId }, { headers: apiHeaders });
      }

      if (path === "/api/search") {
        var q = (url.searchParams.get("q") || "").trim().toLowerCase();
        // clampInt: a non-numeric limit used to yield Math.min(NaN, 50) = NaN
        // → slice(0, NaN) → always-empty results.
        var limit = clampInt(url.searchParams.get("limit"), 15, 1, 50);
        if (!q) return Response.json({ results: [], message: "Empty query" }, { headers: apiHeaders });
        const SEARCH_LRU_MAX_BYTES = 32 * 1024 * 1024;
        function prepareSearchChunks(chunks) {
          let bytes = 0;
          for (let i = 0; i < chunks.length; i++) {
            const c = chunks[i];
            if (!c || typeof c !== "object") continue;
            if (typeof c._lcText !== "string") {
              c._lcTitle = String(c.name || c.title || "").toLowerCase();
              c._lcId = String(c.file || c.id || "").toLowerCase();
              c._lcKind = String(c.type || c.kind || "source").toLowerCase();
              c._lcText = String(c.text || "").toLowerCase();
            }
            bytes += 96 + (c._lcTitle.length + c._lcId.length + c._lcKind.length + c._lcText.length) * 2;
          }
          return bytes;
        }
        function getSearchCache() {
          let c = globalThis.__ppSearchIndexCache;
          if (!c || !(c.lru instanceof Map)) {
            c = globalThis.__ppSearchIndexCache = {
              build: null,
              index: null,
              maxBytes: SEARCH_LRU_MAX_BYTES,
              totalBytes: 0,
              lru: new Map(),
            };
          }
          return c;
        }
        function lruGetSearchBuild(cache, key) {
          if (!cache.lru.has(key)) return null;
          const entry = cache.lru.get(key);
          cache.lru.delete(key);
          cache.lru.set(key, entry);
          cache.build = key;
          cache.index = entry.chunks;
          return entry.chunks;
        }
        function lruPutSearchBuild(cache, key, chunks, estBytes) {
          if (cache.lru.has(key)) {
            const old = cache.lru.get(key);
            cache.totalBytes = Math.max(0, cache.totalBytes - old.bytes);
            cache.lru.delete(key);
          }
          if (estBytes > cache.maxBytes) {
            cache.lru.clear();
            cache.totalBytes = 0;
            cache.build = null;
            cache.index = null;
            return;
          }
          while (cache.lru.size > 0 && cache.totalBytes + estBytes > cache.maxBytes) {
            const oldestKey = cache.lru.keys().next().value;
            const oldest = cache.lru.get(oldestKey);
            cache.lru.delete(oldestKey);
            cache.totalBytes = Math.max(0, cache.totalBytes - oldest.bytes);
          }
          cache.lru.set(key, { chunks, bytes: estBytes });
          cache.totalBytes += estBytes;
          cache.build = key;
          cache.index = chunks;
        }
        // A sharded build (search-index-meta.shards) is read part by part and
        // kept per isolate keyed by its build id under a 32 MB LRU ceiling; a
        // legacy single-key index is cached under its updated stamp when small.
        var index = null;
        const searchMeta = await env.PHYSPROOF.get("search-index-meta", "json");
        const cache = getSearchCache();
        if (searchMeta && Number.isSafeInteger(searchMeta.shards) && typeof searchMeta.build === 'string') {
          const readGeneration = async (gen) => {
            const parts = [];
            for (let p = 0; p < gen.shards; p++) {
              const part = await env.PHYSPROOF.get("search-index-part-" + gen.build + "-" + p, "json");
              if (!Array.isArray(part)) return null;
              parts.push(part);
            }
            return [].concat.apply([], parts);
          };
          index = lruGetSearchBuild(cache, searchMeta.build);
          if (!index) {
            let loaded = await readGeneration(searchMeta);
            let loadedBuild = searchMeta.build;
            if (!loaded && searchMeta.previous && typeof searchMeta.previous.build === 'string'
              && Number.isSafeInteger(searchMeta.previous.shards)) {
              index = lruGetSearchBuild(cache, searchMeta.previous.build);
              if (!index) {
                loaded = await readGeneration(searchMeta.previous);
                loadedBuild = searchMeta.previous.build;
              }
            }
            if (loaded) {
              const estBytes = prepareSearchChunks(loaded);
              lruPutSearchBuild(cache, loadedBuild, loaded, estBytes);
              index = loaded;
            }
          }
        }
        if (!index) {
          const legacyKey = searchMeta && typeof searchMeta.updated === "string" ? "legacy:" + searchMeta.updated : null;
          if (legacyKey) index = lruGetSearchBuild(cache, legacyKey);
          if (!index) {
            index = await env.PHYSPROOF.get("search-index", "json");
            if (Array.isArray(index) && index.length) {
              const estBytes = prepareSearchChunks(index);
              if (legacyKey) lruPutSearchBuild(cache, legacyKey, index, estBytes);
            }
          }
        }
        if (!index || !index.length) {
          return Response.json({ results: [], message: "Search index not built yet" }, { headers: apiHeaders });
        }
        // Ensure precomputed lowercase fields exist even if globalThis.__ppSearchIndexCache was seeded externally
        if (index[0] && typeof index[0]._lcText !== "string") prepareSearchChunks(index);
        // Old indexes can outlive their paper inputs. Bind paper chunks to the
        // current sync and exact draft bytes; source chunks retain their route.
        const papers = index.some(chunk => chunk._lcKind === 'paper' || chunk.type === 'paper') ? await readPaperCurrentness(env) : null;
        // Tokenize query into words
        var terms = q.split(/\s+/).filter(function(t) { return t.length > 1; });
        if (!terms.length) return Response.json({ results: [], message: "Query too short" }, { headers: apiHeaders });
        // Score each chunk by term matches using precomputed _lcTitle / _lcId / _lcKind / _lcText
        var scored = [];
        for (var i = 0; i < index.length; i++) {
          var chunk = index[i];
          if (chunk._lcKind === 'paper' || chunk.type === 'paper') {
            const row = papers?.report?.files[chunk.file];
            if (!papers?.synced || row?.status !== 'current' || chunk.paper_sha256 !== row.paper_sha256) continue;
          }
          var nameHay = chunk._lcTitle;
          var fileHay = chunk._lcId;
          var textHay = chunk._lcText;
          var hits = 0;
          var totalWeight = 0;
          for (var t = 0; t < terms.length; t++) {
            var term = terms[t];
            // Name match weighted 3x, file match 2x, text match 1x
            if (nameHay.includes(term)) { hits++; totalWeight += 3; }
            if (fileHay.includes(term)) { hits++; totalWeight += 2; }
            if (textHay.includes(term)) { hits++; totalWeight += 1; }
          }
          if (hits > 0) {
            scored.push({ idx: i, score: totalWeight / (terms.length * 6) });
          }
        }
        scored.sort(function(a, b) { return b.score - a.score; });
        var results = scored.slice(0, limit).map(function(s) {
          var c = index[s.idx];
          return { file: c.file, name: c.name, text: c.text, lineStart: c.lineStart, lineEnd: c.lineEnd, type: c.type || "source", score: Math.min(s.score, 1) };
        });
        return Response.json({ results: results }, { headers: apiHeaders });
      }

      // Proof Atlas artefacts (manifest / gzip bin / detail shards) — api/atlas.js
      if (path.startsWith("/api/atlas/")) {
        return handleAtlasApi(request, env, path, url);
      }

      return new Response("Not found", { status: 404, headers: apiHeaders });
}
