// Response helpers shared by the Worker modules (index.js, api/routes.js,
// api/atlas.js). No imports, so each module still loads in node tests
// without the whole Worker.

// The site's security headers. Every HTML document the Worker serves carries
// them; index.js derives its framable and Argon variants from this CSP.
export const securityHeaders = {
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "SAMEORIGIN",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=()",
  "Content-Security-Policy": "default-src 'self'; script-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://static.cloudflareinsights.com https://hypothes.is; style-src 'self' 'unsafe-inline' https://cdn.jsdelivr.net https://fonts.cdnfonts.com; font-src 'self' https://fonts.cdnfonts.com https://cdn.jsdelivr.net; img-src 'self' data: https:; frame-src 'self' https://www.youtube.com; frame-ancestors 'self'; object-src 'none'; base-uri 'self'; connect-src 'self' https://hypothes.is https://cloudflareinsights.com https://static.cloudflareinsights.com",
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
