// Local source bundle only; canonical data generators are intentionally not run.
import { build } from '/home/mischa/.codex/worktrees/dashboard-freshness/PhysProof/dashboard/node_modules/esbuild/lib/main.js';
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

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
const validation = await build({ entryPoints: ['src/validation/main.js'], bundle: true,
  format: 'iife', write: false, charset: 'ascii', target: 'es2022', minify: true });
const VALIDATION_JS = validation.outputFiles[0].text;
const VALIDATION_HASH = createHash('sha256').update(VALIDATION_JS).digest('hex').slice(0, 12);
const glossary = await build({ entryPoints: ['src/glossary/main.js'], bundle: true,
  format: 'iife', write: false, charset: 'ascii', target: 'es2022', minify: true });
const GLOSSARY_JS = glossary.outputFiles[0].text;
mkdirSync('dist/atlas', { recursive: true });
writeFileSync('dist/atlas/atlas.js', ATLAS_JS);
writeFileSync('dist/atlas/atlas.hash', ATLAS_HASH + '\n');

const atlasVirtualModules = {
  name: 'atlas-virtual-modules',
  setup(b) {
    b.onResolve({ filter: /^glossary:client$/ }, (args) => ({ path: args.path, namespace: 'glossary-virtual' }));
    b.onLoad({ filter: /.*/, namespace: 'glossary-virtual' }, () => ({ contents: GLOSSARY_JS, loader: 'text' }));
    b.onResolve({ filter: /^validation:(client|hash)$/ }, (args) => ({ path: args.path, namespace: 'validation-virtual' }));
    b.onLoad({ filter: /.*/, namespace: 'validation-virtual' }, (args) => ({
      contents: args.path === 'validation:client' ? VALIDATION_JS : VALIDATION_HASH, loader: 'text',
    }));
    b.onResolve({ filter: /^atlas:(client|hash)$/ }, (args) => ({ path: args.path, namespace: 'atlas-virtual' }));
    b.onLoad({ filter: /.*/, namespace: 'atlas-virtual' }, (args) => ({
      contents: args.path === 'atlas:client' ? ATLAS_JS : ATLAS_HASH,
      loader: 'text',
    }));
  },
};

// ---------------------------------------------------------------------------
// The roadmap fallback: ROADMAP.md as of this build, so /roadmap has text to
// show between a code deploy and the next data sync (which replaces it with
// the synced copy). Deterministic for a given tree: no build timestamp.
// `revision` is the last commit that touched ROADMAP.md; `uncommitted` says
// whether the working copy differed from HEAD (null when git is unavailable).
// ---------------------------------------------------------------------------
function bundledRoadmap() {
  const repoRoot = fileURLToPath(new URL('..', 'file:///home/mischa/.codex/worktrees/dashboard-freshness/PhysProof/dashboard/esbuild.config.mjs'));
  let markdown;
  try { markdown = readFileSync(new URL('../ROADMAP.md', 'file:///home/mischa/.codex/worktrees/dashboard-freshness/PhysProof/dashboard/esbuild.config.mjs'), 'utf8'); } catch { return null; }
  if (!markdown.trim() || markdown.length > 256 * 1024) return null;
  let revision = null, uncommitted = null;
  try {
    revision = execFileSync('git', ['log', '-1', '--format=%H', '--', 'ROADMAP.md'], { cwd: repoRoot, stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim() || null;
  } catch { revision = null; }
  try {
    execFileSync('git', ['diff', '--quiet', 'HEAD', '--', 'ROADMAP.md'], { cwd: repoRoot, stdio: 'ignore' });
    uncommitted = false;
  } catch (e) { uncommitted = e && e.status === 1 ? true : null; }
  if (revision && !/^[0-9a-f]{7,40}$/.test(revision)) revision = null;
  return { schema_version: 1, markdown, revision, uncommitted };
}
const BUNDLED_ROADMAP = bundledRoadmap();

// ---------------------------------------------------------------------------
// Stage 2 — the Worker (unchanged apart from the plugin and the roadmap define).
// ---------------------------------------------------------------------------
await build({
  entryPoints: ['src/index.js'],
  bundle: true,
  format: 'esm',
  outfile: 'dist/index.js',
  charset: 'ascii',
  target: 'es2022',
  loader: { '.woff2': 'binary', '.html': 'text', '.md': 'text', '.bib': 'text', '.pdf': 'binary', '.zip': 'binary' },
  plugins: [atlasVirtualModules],
  define: { __PP_BUNDLED_ROADMAP__: JSON.stringify(BUNDLED_ROADMAP) },
  // CRITICAL: minify MUST be true. Changing to false breaks the build output
  // format and causes blank pages in production (Session 163 incident).
  // validate-dashboard-js.js enforces this as a pre-deploy gate.
  minify: true,
});
console.log('atlas client: dist/atlas/atlas.js (' + ATLAS_JS.length + ' chars, hash ' + ATLAS_HASH + ')');
console.log(BUNDLED_ROADMAP ? 'roadmap fallback: ROADMAP.md at ' + (BUNDLED_ROADMAP.revision || 'unknown revision').slice(0, 12) + (BUNDLED_ROADMAP.uncommitted ? ' + uncommitted edits' : '') : 'roadmap fallback: none (ROADMAP.md missing, empty or too large)');
