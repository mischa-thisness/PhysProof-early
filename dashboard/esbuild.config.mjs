import { build } from 'esbuild';
import { createHash } from 'node:crypto';
import { mkdirSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

// The atlas client imports data/gloss.gen.js (glossary rollover excerpts).
// Regenerate it from src/html/glossary.js before every build so the popovers
// can never lag a glossary edit; the generator exits 1 on a missing
// whitelisted id, which fails this build loudly (the fail-closed convention).
execFileSync('node', [fileURLToPath(new URL('../scripts/atlas-gloss-gen.mjs', import.meta.url))], { stdio: 'inherit' });

// ---------------------------------------------------------------------------
// Stage 1 — Proof Atlas client (dashboard/src/atlas/main.js): real ES modules
// bundled to ONE iife script, served same-origin at /atlas/atlas.<hash>.js by
// the Worker (src/index.js via src/atlas/serve.js). Written to dist/atlas/ for
// inspection and handed to stage 2 as the virtual modules `atlas:client`
// (the script text) and `atlas:hash` (12-hex sha256 of that text).
// ---------------------------------------------------------------------------
const atlas = await build({
  entryPoints: ['src/atlas/main.js'],
  bundle: true,
  format: 'iife',
  write: false,
  charset: 'ascii',
  target: 'es2022',
  // CRITICAL: minify MUST be true here as well (same rule as the Worker build).
  minify: true,
  legalComments: 'none',
});
const ATLAS_JS = atlas.outputFiles[0].text;
const ATLAS_HASH = createHash('sha256').update(ATLAS_JS).digest('hex').slice(0, 12);
mkdirSync('dist/atlas', { recursive: true });
writeFileSync('dist/atlas/atlas.js', ATLAS_JS);
writeFileSync('dist/atlas/atlas.hash', ATLAS_HASH + '\n');

const atlasVirtualModules = {
  name: 'atlas-virtual-modules',
  setup(b) {
    b.onResolve({ filter: /^atlas:(client|hash)$/ }, (args) => ({ path: args.path, namespace: 'atlas-virtual' }));
    b.onLoad({ filter: /.*/, namespace: 'atlas-virtual' }, (args) => ({
      contents: args.path === 'atlas:client' ? ATLAS_JS : ATLAS_HASH,
      loader: 'text',
    }));
  },
};

// ---------------------------------------------------------------------------
// Stage 2 — the Worker (unchanged apart from the plugin).
// ---------------------------------------------------------------------------
await build({
  entryPoints: ['src/index.js'],
  bundle: true,
  format: 'esm',
  outfile: 'dist/index.js',
  charset: 'ascii',
  target: 'es2022',
  loader: { '.woff2': 'binary', '.html': 'text' },
  plugins: [atlasVirtualModules],
  // CRITICAL: minify MUST be true. Changing to false breaks the build output
  // format and causes blank pages in production (Session 163 incident).
  // validate-dashboard-js.js enforces this as a pre-deploy gate.
  minify: true,
});
console.log('atlas client: dist/atlas/atlas.js (' + ATLAS_JS.length + ' chars, hash ' + ATLAS_HASH + ')');
