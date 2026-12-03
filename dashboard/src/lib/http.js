// Response helpers shared by the Worker modules (index.js, api/routes.js,
// api/atlas.js). No imports, so each module still loads in node tests
// without the whole Worker.

// jsDelivr is allowed only for the exact package versions the site loads
// (each load also carries SRI where the page sets it). Allowing all of
// cdn.jsdelivr.net would let an injected <script src> pull any npm package.
const JSD = "https://cdn.jsdelivr.net/npm/";
export const CDN_KATEX = JSD + "katex@0.16.21/";
const CDN_SCRIPTS = [CDN_KATEX, JSD + "mathjax@3.2.2/", JSD + "dompurify@3.2.4/", JSD + "d3@7.9.0/"].join(" ");
const CDN_FONTS = [CDN_KATEX, JSD + "mathjax@3.2.2/"].join(" ");

// The site's security headers. Every HTML document the Worker serves carries
// them; index.js derives its framable and Argon variants from this CSP.
export const securityHeaders = {
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "SAMEORIGIN",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
  "Content-Security-Policy": "default-src 'self'; script-src 'self' 'unsafe-inline' " + CDN_SCRIPTS + " https://static.cloudflareinsights.com https://hypothes.is; style-src 'self' 'unsafe-inline' " + CDN_KATEX + " https://fonts.cdnfonts.com; font-src 'self' https://fonts.cdnfonts.com " + CDN_FONTS + "; img-src 'self' data: https:; frame-src 'self' https://www.youtube.com; frame-ancestors 'self'; object-src 'none'; base-uri 'self'; connect-src 'self' https://hypothes.is https://cloudflareinsights.com https://static.cloudflareinsights.com",
};

// Generated paper HTML (/api/paper) is LLM-written content from KV. It is
// served as a sandboxed document: its scripts (KaTeX, the paper's own render
// script, the glossary reader) run in an opaque origin with no access to the
// site's storage, other frames or same-origin API reads, and it may load
// nothing but KaTeX, the site's own scripts and fonts. origin is the site
// origin the page was requested on, listed explicitly because 'self' is
// ambiguous inside a sandbox.
export function paperSecurityHeaders(origin) {
  const self = origin && /^https?:[/][/][^/]+$/.test(origin) ? " " + origin : "";
  return {
    ...securityHeaders,
    "Content-Security-Policy": "default-src 'none'; script-src 'self'" + self + " 'unsafe-inline' " + CDN_KATEX
      + "; style-src 'self'" + self + " 'unsafe-inline' " + CDN_KATEX + " https://fonts.cdnfonts.com; font-src " + CDN_KATEX
      + " https://fonts.cdnfonts.com data:; img-src 'self'" + self + " data: https:; connect-src 'none'; frame-ancestors 'self'; base-uri 'none'; form-action 'none'; object-src 'none'; sandbox allow-scripts allow-popups allow-popups-to-escape-sandbox",
  };
}

// Stored SVG diagrams (/api/diagram/*): opened directly, nothing in them may
// run or load.
export const svgSecurityHeaders = {
  "X-Content-Type-Options": "nosniff",
  "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'; img-src data:; font-src data:; sandbox",
};

export function escapeHtml(s) {
  return String(s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
}

// FNV-1a over UTF-16 code units — sync and deterministic (crypto.subtle is
// async). Combined with body length in the ETag; collision risk is acceptable
// for a validator scoped to a single resource.
export function fnv1aHex(s) {
  var h = 0x811c9dc5;
  for (var i = 0; i < s.length; i++) {
    h ^= s.charCodeAt(i);
    h = Math.imul(h, 0x01000193);
  }
  return (h >>> 0).toString(16);
}

// If-None-Match is a comma-separated list of entity tags, or "*".
// Weak comparison (RFC 9110 §8.8.3): a W/ prefix on a listed tag still
// matches our strong tag. Cloudflare turns a strong ETag into W/"..." whenever
// it compresses the response, and browsers revalidate with that weak form, so
// a strict === never matches in production.
export function etagMatches(ifNoneMatch, etag) {
  if (!ifNoneMatch) return false;
  if (ifNoneMatch.trim() === '*') return true;
  return ifNoneMatch.split(',').some(function (t) {
    t = t.trim();
    if (t.startsWith('W/')) t = t.slice(2);
    return t === etag;
  });
}

// Synchronous FIPS 180-4 SHA-256 over UTF-8 bytes. Pure JS fallback for raw
// unbundled Node ESM unit tests when build-time defines (__BUILD_SPA_*_HASH__)
// are absent; tree-shaken out of the production Cloudflare Worker bundle.
let _sha256K = null;

function _utf8BytesPure(str) {
  const out = [];
  for (let i = 0; i < str.length; i++) {
    let c = str.charCodeAt(i);
    if (c < 0x80) {
      out.push(c);
    } else if (c < 0x800) {
      out.push(0xc0 | (c >> 6), 0x80 | (c & 0x3f));
    } else if (c >= 0xd800 && c <= 0xdbff && i + 1 < str.length) {
      const c2 = str.charCodeAt(i + 1);
      if (c2 >= 0xdc00 && c2 <= 0xdfff) {
        const cp = 0x10000 + (((c - 0xd800) << 10) | (c2 - 0xdc00));
        out.push(0xf0 | (cp >> 18), 0x80 | ((cp >> 12) & 0x3f), 0x80 | ((cp >> 6) & 0x3f), 0x80 | (cp & 0x3f));
        i++;
      } else {
        out.push(0xef, 0xbf, 0xbd);
      }
    } else {
      out.push(0xe0 | (c >> 12), 0x80 | ((c >> 6) & 0x3f), 0x80 | (c & 0x3f));
    }
  }
  return Uint8Array.from(out);
}

export function sha256Hex(input) {
  const SHA256_K = _sha256K || (_sha256K = new Uint32Array([
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ]));
  const bytes = typeof input === 'string' ? _utf8BytesPure(input) : input;
  const len = bytes.length;
  const bitHi = Math.floor((len * 8) / 0x100000000) >>> 0;
  const bitLo = (len * 8) >>> 0;
  const paddedLen = (((len + 9 + 63) >> 6) << 6);
  const buf = new Uint8Array(paddedLen);
  buf.set(bytes);
  buf[len] = 0x80;
  const view = new DataView(buf.buffer);
  view.setUint32(paddedLen - 8, bitHi, false);
  view.setUint32(paddedLen - 4, bitLo, false);

  let h0 = 0x6a09e667, h1 = 0xbb67ae85, h2 = 0x3c6ef372, h3 = 0xa54ff53a;
  let h4 = 0x510e527f, h5 = 0x9b05688c, h6 = 0x1f83d9ab, h7 = 0x5be0cd19;
  const w = new Uint32Array(64);

  for (let off = 0; off < paddedLen; off += 64) {
    for (let i = 0; i < 16; i++) w[i] = view.getUint32(off + i * 4, false);
    for (let i = 16; i < 64; i++) {
      const x = w[i - 15], y = w[i - 2];
      const s0 = (((x >>> 7) | (x << 25)) ^ ((x >>> 18) | (x << 14)) ^ (x >>> 3)) >>> 0;
      const s1 = (((y >>> 17) | (y << 15)) ^ ((y >>> 19) | (y << 13)) ^ (y >>> 10)) >>> 0;
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) >>> 0;
    }
    let a = h0, b = h1, c = h2, d = h3, e = h4, f = h5, g = h6, h = h7;
    for (let i = 0; i < 64; i++) {
      const S1 = (((e >>> 6) | (e << 26)) ^ ((e >>> 11) | (e << 21)) ^ ((e >>> 25) | (e << 7))) >>> 0;
      const ch = ((e & f) ^ ((~e) & g)) >>> 0;
      const temp1 = (h + S1 + ch + SHA256_K[i] + w[i]) >>> 0;
      const S0 = (((a >>> 2) | (a << 30)) ^ ((a >>> 13) | (a << 19)) ^ ((a >>> 22) | (a << 10))) >>> 0;
      const maj = ((a & b) ^ (a & c) ^ (b & c)) >>> 0;
      const temp2 = (S0 + maj) >>> 0;
      h = g; g = f; f = e; e = (d + temp1) >>> 0;
      d = c; c = b; b = a; a = (temp1 + temp2) >>> 0;
    }
    h0 = (h0 + a) >>> 0; h1 = (h1 + b) >>> 0; h2 = (h2 + c) >>> 0; h3 = (h3 + d) >>> 0;
    h4 = (h4 + e) >>> 0; h5 = (h5 + f) >>> 0; h6 = (h6 + g) >>> 0; h7 = (h7 + h) >>> 0;
  }
  return [h0, h1, h2, h3, h4, h5, h6, h7].map(n => n.toString(16).padStart(8, '0')).join('');
}
