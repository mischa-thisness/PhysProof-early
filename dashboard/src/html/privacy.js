// Privacy policy standalone page
export const PRIVACY_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Privacy Policy \u2014 PhysProof</title>
<style>
  :root { --bg: #1a1a2e; --fg: #e0e0e0; --accent: #4588e8; --muted: #888; }
  body { font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace; background: var(--bg); color: var(--fg); max-width: 640px; margin: 0 auto; padding: 2rem 1rem; line-height: 1.7; font-size: 13px; }
  h1 { font-size: 1.3rem; border-bottom: 1px solid #333; padding-bottom: 0.5rem; }
  h2 { font-size: 1rem; margin-top: 1.5rem; color: var(--accent); }
  a { color: var(--accent); }
  ul { padding-left: 1.2rem; }
  li { margin: 0.3rem 0; }
  .back { display: inline-block; margin-bottom: 1rem; font-size: 0.9rem; }
  .updated { color: var(--muted); font-size: 0.85rem; }
</style>
</head>
<body>
<a class="back" href="/">\u2190 Back to dashboard</a>
<h1>Privacy Policy</h1>
<p class="updated">Last updated: March 17, 2026</p>

<p><strong>physproof.thisness.us</strong> is an open-source research dashboard for a Lean4 formal mathematics project. We are committed to respecting your privacy.</p>

<h2>Analytics</h2>
<p>We use <a href="https://www.cloudflare.com/web-analytics/" target="_blank" rel="noopener">Cloudflare Web Analytics</a> to understand how the dashboard is used. Cloudflare Web Analytics:</p>
<ul>
  <li>Does <strong>not</strong> use cookies or local storage</li>
  <li>Does <strong>not</strong> collect personal data or track individual users</li>
  <li>Does <strong>not</strong> fingerprint browsers</li>
  <li>Collects only: page views, referrers, browser type, country (derived from IP, not stored), and page performance metrics</li>
</ul>
<p>No data is sold, shared with third parties, or used for advertising. Analytics data is processed by Cloudflare under their <a href="https://www.cloudflare.com/privacypolicy/" target="_blank" rel="noopener">privacy policy</a>.</p>

<h2>Annotations</h2>
<p>The dashboard includes <a href="https://hypothes.is" target="_blank" rel="noopener">Hypothes.is</a> for collaborative annotation. If you choose to create annotations, Hypothes.is processes that data under their own <a href="https://web.hypothes.is/privacy/" target="_blank" rel="noopener">privacy policy</a>. Loading the Hypothes.is script is automatic but no data is sent until you interact with it.</p>

<h2>Hosting</h2>
<p>This site is hosted on <a href="https://workers.cloudflare.com" target="_blank" rel="noopener">Cloudflare Workers</a>. Cloudflare may process standard HTTP request metadata (IP address, user agent) as part of delivering the page. See Cloudflare\u2019s <a href="https://www.cloudflare.com/privacypolicy/" target="_blank" rel="noopener">privacy policy</a>.</p>

<h2>Data We Store</h2>
<p>The dashboard stores no user data. There are no accounts, logins, forms, or user-generated content (aside from optional Hypothes.is annotations, which are managed by Hypothes.is). All dashboard content \u2014 sorry counts, session journals, dependency graphs \u2014 is project data synced from the local development environment.</p>

<h2>Source Code</h2>
<p>This project is open source: <a href="https://git.sr.ht/~thisness-us/PhysProof-alpha" target="_blank" rel="noopener">git.sr.ht/~thisness-us/PhysProof-alpha</a></p>
</body>
</html>`;
