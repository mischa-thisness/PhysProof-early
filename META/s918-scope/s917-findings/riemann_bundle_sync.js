// Read-only: does dashboard/src/assets/riemann-paper.js carry the current
// Papers/riemann/index.html (after the bundler's transforms)? Writes nothing.
const fs = require('fs');
const ROOT = '/home/mischa/projects/PhysProof';
let html = fs.readFileSync(ROOT + '/Papers/riemann/index.html', 'utf8');
html = html.replace(/<link rel="preconnect" href="https:\/\/fonts\.googleapis\.com">\s*/g, '');
html = html.replace(/<link rel="preconnect" href="https:\/\/fonts\.gstatic\.com" crossorigin>\s*/g, '');
html = html.replace(/<link href="https:\/\/fonts\.googleapis\.com\/[^"]*" rel="stylesheet">\s*/g, '');
html = html.replace(/src="figures\//g, 'src="/riemann/figures/');
html = html.replace(/src="predrafting\//g, 'src="/riemann/figures/');
const js = fs.readFileSync(ROOT + '/dashboard/src/assets/riemann-paper.js', 'utf8');
const m = js.match(/export const RIEMANN_PAPER_HTML = (".*?");\n/s);
const bundled = JSON.parse(m[1]);
console.log('bundle == transform(index.html):', bundled === html, 'lens', bundled.length, html.length);
