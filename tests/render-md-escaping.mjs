#!/usr/bin/env node
// Worker-side renderMd (dashboard/src/lib/render-md.js, behind /story/* and
// /astra-nature): link hrefs, image srcs and alts are HTML-escaped exactly
// once, stay attribute-safe, and the scheme allowlists still drop javascript:.
import assert from 'node:assert/strict';
import { inlineMd, renderMd } from '../dashboard/src/lib/render-md.js';

// What a browser hands back from getAttribute() for a double-quoted value.
const decode = s => s.replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&amp;/g, '&');
function attr(html, name) {
  const m = html.match(new RegExp(' ' + name + '="([^"]*)"'));
  assert.ok(m, name + ' attribute missing in ' + html);
  return m[1];
}

const EXT = ' target="_blank" rel="noopener noreferrer"';
assert.equal(inlineMd('[q](https://example.org/search?a=1&b=2)'),
  '<a href="https://example.org/search?a=1&amp;b=2"' + EXT + '>q</a>');
assert.equal(inlineMd('![fig](/img?x=1&y=2)'),
  '<img src="/img?x=1&amp;y=2" alt="fig" loading="lazy">');

// Each URL must survive the round trip through the attribute unchanged.
const hrefs = [
  'https://example.org/search?a=1&b=2&c=3',
  'https://example.org/?q="quoted"',
  '/path?x=<b>&y=>',
  '#sec-a&b',
  'mailto:someone@example.org?subject=a&body=b',
  'https://example.org/already&amp;escaped',
];
for (const href of hrefs) {
  const out = inlineMd('see [link](' + href + ') here');
  assert.ok(!out.includes('&amp;amp;') || href.includes('&amp;'), 'double-escaped: ' + out);
  assert.equal(decode(attr(out, 'href')), href);
  assert.ok(!/[<>"]/.test(attr(out, 'href')), 'raw markup character in href: ' + out);
}
const srcs = [
  'https://example.org/i.png?w=1&h=2',
  '/fig.svg?label="x"',
  '/fig.svg?a=<1>&b=2',
  'data:image/svg+xml,<svg/>&x="1"',
];
for (const src of srcs) {
  const out = inlineMd('![A & B "c" <d>](' + src + ')');
  assert.equal(decode(attr(out, 'src')), src);
  assert.equal(decode(attr(out, 'alt')), 'A & B "c" <d>');
  assert.ok(!/[<>"]/.test(attr(out, 'src')) && !/[<>"]/.test(attr(out, 'alt')), 'raw markup character in img: ' + out);
}

// Blocked schemes: links keep only their label, images only their alt text,
// and that text is escaped once like the rest of the line.
for (const bad of ['javascript:alert%281%29', 'JavaScript:void0', 'vbscript:x', 'data:text/html,x', '&#106;avascript:x']) {
  const link = inlineMd('[click & go](' + bad + ')');
  assert.equal(link, 'click &amp; go');
  const img = inlineMd('![a & b](' + bad + ')');
  assert.equal(img, 'a &amp; b');
}
assert.equal(inlineMd('![x](http://example.org/plain-http.png)'), 'x');

// A link cannot start inside an image the line already emitted: its label
// would carry the image's closing quote and open an attribute (onerror=...).
const nested = inlineMd('![x [y](/z)](/w/onerror=location=name//)');
assert.match(nested, /^<img src="[^"]*" alt="[^"]*" loading="lazy">[^<"]*$/, 'image tag gained markup: ' + nested);
// Linked images and labels that hold inline code still link.
assert.equal(inlineMd('[![logo](/a.png)](/home)'), '<a href="/home"><img src="/a.png" alt="logo" loading="lazy"></a>');
assert.equal(inlineMd('[`renderMd`](/docs)'), '<a href="/docs"><code>renderMd</code></a>');

// Text outside links is still escaped once, and block rendering goes through
// the same inline path.
assert.equal(inlineMd('Tom & Jerry <b>"hi"</b>'), 'Tom &amp; Jerry &lt;b&gt;&quot;hi&quot;&lt;/b&gt;');
assert.equal(renderMd('Read [the paper](https://example.org/p?id=7&v=2).'),
  '<p>Read <a href="https://example.org/p?id=7&amp;v=2"' + EXT + '>the paper</a>.</p>');
assert.equal(renderMd('| a |\n|---|\n| [x](/q?a=1&b=2) |'),
  '<div class="table-wrap"><table><thead><tr><th style="text-align:left">a</th></tr></thead><tbody><tr><td style="text-align:left"><a href="/q?a=1&amp;b=2">x</a></td></tr></tbody></table></div>');

console.log('ALL OK: renderMd escapes link hrefs, image srcs and alts once; blocked schemes stay text');
