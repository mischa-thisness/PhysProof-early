// Proof Atlas API — serves the artefacts scripts/build-proof-atlas.py pushes to
// KV (see dashboard/src/atlas/data/format.js for ROUTES / KV_KEYS, the
// contract of record).
//
//   GET /api/atlas/manifest            KV atlas:manifest (JSON). When absent →
//                                      200 {"published":false} so Layer-4
//                                      probes and the client never see a 404.
//   GET /api/atlas/manifest/v2         KV atlas:manifest:v2; only v2 clients
//                                      request this. The old endpoint stays v1.
//   GET /api/atlas/bin/<12hex>         KV atlas:bin:<h> — a PRE-GZIPPED PATL
//                                      blob. Cloudflare does not compress
//                                      application/octet-stream, so we serve
//                                      the stored gzip bytes verbatim with
//                                      encodeBody:'manual' + Content-Encoding.
//   GET /api/atlas/detail/<12hex>/<k>  KV atlas:detail:<h>:<k> raw JSON shard
//                                      (k = d0..d99); Cloudflare compresses
//                                      application/json itself.
//
// Hashed blobs are immutable (a new build = a new hash); only the manifest
// changes in place, so it carries a short max-age + content ETag.
import { corsHeaders } from './cors.js';
import { KV_KEYS, ROUTES, HASH_RE } from '../atlas/data/format.js';

function hashString(s) {
  var h = 2166136261;
  for (var i = 0; i < s.length; i++) {
    h ^= s.charCodeAt(i);
    h = (h * 16777619) >>> 0;
  }
  return h | 0;
}

// If-None-Match is a comma-separated list of entity tags, or "*". Weak
// comparison (RFC 9110 §8.8.3): Cloudflare turns the strong manifest ETag into
// W/"..." whenever it compresses the response, and browsers revalidate with
// that weak form. Same logic as index.js's etagMatches, copied so this module
// still imports into node without the whole Worker.
function etagMatches(ifNoneMatch, etag) {
  if (!ifNoneMatch) return false;
  if (ifNoneMatch.trim() === '*') return true;
  return ifNoneMatch.split(',').some(function (t) {
    t = t.trim();
    if (t.startsWith('W/')) t = t.slice(2);
    return t === etag;
  });
}

var IMMUTABLE = 'public, max-age=31536000, immutable';
var DETAIL_KEY_RE = /^d\d{1,2}$/;

function jsonError(msg, status) {
  return new Response(JSON.stringify({ error: msg }), {
    status: status || 404,
    headers: { ...corsHeaders, 'Content-Type': 'application/json', 'Cache-Control': 'no-cache, no-store' },
  });
}

export async function handleAtlasApi(request, env, path, url) {
  if (request.method !== 'GET' && request.method !== 'HEAD') {
    return jsonError('method not allowed', 405);
  }

  if (path === ROUTES.legacyManifest || path === ROUTES.manifest) {
    const legacy = path === ROUTES.legacyManifest;
    var text = null;
    try { text = await env.PHYSPROOF.get(legacy ? KV_KEYS.legacyManifest : KV_KEYS.manifest, 'text'); } catch (e) { text = null; }
    if (!text) {
      return new Response(JSON.stringify({ published: false }), {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
          'Cache-Control': 'public, max-age=60',
          'Vary': 'Accept-Encoding',
        },
      });
    }
    // A wrongly populated key must not hand a new encoding to an older client.
    try {
      const manifest = JSON.parse(text);
      if (manifest.schema !== 'proof-atlas-v1' || manifest.version !== (legacy ? 1 : 2)) {
        return jsonError('atlas manifest version mismatch', 503);
      }
    } catch (e) { return jsonError('invalid atlas manifest', 503); }
    var etag = '"atlas' + text.length + '-' + Math.abs(hashString(text)).toString(16) + '"';
    var headers = {
      ...corsHeaders,
      'Content-Type': 'application/json',
      'Cache-Control': 'public, max-age=300, stale-while-revalidate=3600',
      'Vary': 'Accept-Encoding',
      'ETag': etag,
    };
    if (etagMatches(request.headers.get('If-None-Match'), etag)) {
      return new Response(null, { status: 304, headers: headers });
    }
    return new Response(text, { headers: headers });
  }

  var m = path.match(/^\/api\/atlas\/bin\/([0-9a-f]+)$/);
  if (m) {
    if (!HASH_RE.test(m[1])) return jsonError('bad hash', 400);
    var buf = null;
    try { buf = await env.PHYSPROOF.get(KV_KEYS.bin(m[1]), 'arrayBuffer'); } catch (e) { buf = null; }
    if (!buf) return jsonError('atlas bin not found', 404);
    return new Response(buf, {
      encodeBody: 'manual',
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/octet-stream',
        'Content-Encoding': 'gzip',
        'Cache-Control': IMMUTABLE,
        'Vary': 'Accept-Encoding',
      },
    });
  }

  m = path.match(/^\/api\/atlas\/detail\/([0-9a-f]+)\/([A-Za-z0-9]+)$/);
  if (m) {
    if (!HASH_RE.test(m[1])) return jsonError('bad hash', 400);
    if (!DETAIL_KEY_RE.test(m[2])) return jsonError('bad shard', 400);
    var shard = null;
    try { shard = await env.PHYSPROOF.get(KV_KEYS.detail(m[1], m[2]), 'text'); } catch (e) { shard = null; }
    if (!shard) return jsonError('atlas detail shard not found', 404);
    return new Response(shard, {
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json',
        'Cache-Control': IMMUTABLE,
        'Vary': 'Accept-Encoding',
      },
    });
  }

  return jsonError('not found', 404);
}
