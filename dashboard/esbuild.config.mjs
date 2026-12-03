import { build } from 'esbuild';
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

if (process.env.SKIP_PREBUILD === '1') {
  // Local iteration switch only. scripts/deploy-dashboard.sh aborts when it is
  // set, so a bundle built this way cannot reach the live Worker.
  console.warn('[esbuild] SKIP_PREBUILD=1: paper regeneration and exact-hash gates SKIPPED — this bundle must not be deployed');
}
if (process.env.SKIP_PREBUILD !== '1') {
  // This paper has authored Markdown + interactive assets as canonical inputs.
  // Regenerate before bundling on every build/deploy; stale HTML must not ship.
  execFileSync('python3', [fileURLToPath(new URL('../Papers/heritable-whole/build.py', import.meta.url))], { stdio: 'inherit' });
  // The published reading edition is generated explicitly with Pandoc. Check
  // exact source/HTML hashes at every build without rerunning its PDF compiler.
  execFileSync('python3', [fileURLToPath(new URL('../Papers/compassionate-intelligence/build_web.py', import.meta.url)), '--check'], { stdio: 'inherit' });
  execFileSync('python3', [fileURLToPath(new URL('../Papers/materials-technology/build.py', import.meta.url))], { stdio: 'inherit' });
  // Keep the authored manuscript, reading edition and PDF receipt in agreement.
  execFileSync('python3', [fileURLToPath(new URL('../Papers/stochastic-superoptimization/build.py', import.meta.url)), '--check'], { stdio: 'inherit' });
  // Validate the retained reading edition; this check never runs a PDF compiler.
  execFileSync('python3', [fileURLToPath(new URL('../Papers/theophyseval-gpt6/build_web.py', import.meta.url)), '--check'], { stdio: 'inherit' });

  execFileSync('node', [fileURLToPath(new URL('../scripts/build-astra-nature.mjs', import.meta.url))], { stdio: 'inherit' });

  execFileSync('node', [fileURLToPath(new URL('../scripts/build-surface-receipt.mjs', import.meta.url))], { stdio: 'inherit' });

  execFileSync('python3', [fileURLToPath(new URL('../scripts/build-glossary.py', import.meta.url))], { stdio: 'inherit' });

  // Audit + authored ledger are the source of truth; regenerate on every deploy.
  execFileSync('python3', [fileURLToPath(new URL('../scripts/build-openai-math-dashboard.py', import.meta.url))], { stdio: 'inherit' });
  execFileSync('python3', [fileURLToPath(new URL('../scripts/build-unified-validation.py', import.meta.url))], { stdio: 'inherit' });

  // Every term the atlas marks (src/atlas/ui/gloss.js TERMS) opens in the
  // shared glossary reader, which knows only the entries in GLOSSARY_POPUPS.
  // A renamed or emptied entry would leave a dotted term that opens nothing,
  // so it fails this build loudly (the fail-closed convention). Imported only
  // now, after build-glossary.py above has regenerated the registry.
  const { GLOSSARY_POPUPS } = await import('./src/lib/glossary-index.js');
  const { TERMS } = await import('./src/atlas/ui/gloss.js');
  const defined = new Set(GLOSSARY_POPUPS.filter((e) => e.popup_definition && e.popup_definition.trim()).map((e) => e.id));
  const unresolved = [...TERMS].filter((id) => !defined.has(id));
  if (unresolved.length) {
    console.error('[esbuild] atlas glossary terms with no shared definition: ' + unresolved.join(', '));
    process.exit(1);
  }
}

// ---------------------------------------------------------------------------
// Stage 1 — Proof Atlas client (dashboard/src/atlas/main.js) & PhysProof-Argon
// 3D WebGL2 + WebAssembly client (dashboard/src/argon/app.js)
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
const validation = await build({ entryPoints: ['src/validation/main.js'], bundle: true,
  format: 'iife', write: false, charset: 'ascii', target: 'es2022', minify: true });
const VALIDATION_JS = validation.outputFiles[0].text;
const VALIDATION_HASH = createHash('sha256').update(VALIDATION_JS).digest('hex').slice(0, 12);
const glossary = await build({ entryPoints: ['src/glossary/main.js'], bundle: true,
  format: 'iife', write: false, charset: 'ascii', target: 'es2022', minify: true });
const GLOSSARY_JS = glossary.outputFiles[0].text;
const argon = await build({
  entryPoints: ['src/argon/app.js'],
  bundle: true,
  format: 'iife',
  write: false,
  charset: 'ascii',
  target: 'es2022',
  minify: true,
  legalComments: 'none',
});
const ARGON_JS = argon.outputFiles[0].text;
// Self-hosted Shiki (lean4 grammar, two themes, JS regex engine) for the Lean
// viewer, from the pinned `shiki` devDependency; an ES module because the
// client loads it with a dynamic import().
const shiki = await build({
  entryPoints: ['src/lib/shiki-lean.js'],
  bundle: true,
  format: 'esm',
  write: false,
  charset: 'ascii',
  target: 'es2022',
  minify: true,
  legalComments: 'none',
});
const SHIKI_LEAN_JS = shiki.outputFiles[0].text;
const ARGON_HASH = createHash('sha256').update(ARGON_JS).digest('hex').slice(0, 12);
mkdirSync('dist/atlas', { recursive: true });
writeFileSync('dist/atlas/atlas.js', ATLAS_JS);
writeFileSync('dist/atlas/atlas.hash', ATLAS_HASH + '\n');
mkdirSync('dist/argon', { recursive: true });
writeFileSync('dist/argon/argon.js', ARGON_JS);
writeFileSync('dist/argon/argon.hash', ARGON_HASH + '\n');

const { PALETTE_GLOSSARY_JSON } = await import('./src/lib/glossary-palette.js');

const atlasVirtualModules = {
  name: 'atlas-virtual-modules',
  setup(b) {
    b.onResolve({ filter: /\/glossary-palette\.js$/ }, () => ({ path: 'glossary:palette', namespace: 'glossary-palette-virtual' }));
    b.onLoad({ filter: /.*/, namespace: 'glossary-palette-virtual' }, () => ({
      contents: 'export const PALETTE_GLOSSARY_JSON = ' + JSON.stringify(PALETTE_GLOSSARY_JSON) + ';\n',
      loader: 'js',
    }));
    b.onResolve({ filter: /^argon:client$/ }, (args) => ({ path: args.path, namespace: 'argon-virtual' }));
    b.onLoad({ filter: /.*/, namespace: 'argon-virtual' }, () => ({ contents: ARGON_JS, loader: 'text' }));
    b.onResolve({ filter: /^shiki:client$/ }, (args) => ({ path: args.path, namespace: 'shiki-virtual' }));
    b.onLoad({ filter: /.*/, namespace: 'shiki-virtual' }, () => ({ contents: SHIKI_LEAN_JS, loader: 'text' }));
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
  const repoRoot = fileURLToPath(new URL('..', import.meta.url));
  let markdown;
  try { markdown = readFileSync(new URL('../ROADMAP.md', import.meta.url), 'utf8'); } catch { return null; }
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

// Precompute SPA_CSS_HASH and SPA_JS_HASH at build time so the Cloudflare
// Worker embeds string literals and never hashes ~2.3 MB on isolate cold start.
// Uses shell.js's pure-ECMAScript hash so unbundled Node imports of shell.js
// produce identical SPA_CSS_PATH / SPA_JS_PATH values.
const { SPA_CSS_HASH: BUILD_SPA_CSS_HASH, SPA_JS_HASH: BUILD_SPA_JS_HASH } = await import('./src/html/shell.js');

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
  loader: { '.woff2': 'binary', '.html': 'text', '.md': 'text', '.bib': 'text', '.tex': 'text', '.pdf': 'binary', '.zip': 'binary' },
  plugins: [atlasVirtualModules],
  define: {
    __PP_BUNDLED_ROADMAP__: JSON.stringify(BUNDLED_ROADMAP),
    __BUILD_SPA_CSS_HASH__: JSON.stringify(BUILD_SPA_CSS_HASH),
    __BUILD_SPA_JS_HASH__: JSON.stringify(BUILD_SPA_JS_HASH),
  },
  // CRITICAL: minify MUST be true. Changing to false breaks the build output
  // format and causes blank pages in production (Session 163 incident).
  // validate-dashboard-js.js enforces this as a pre-deploy gate.
  minify: true,
});
console.log('atlas client: dist/atlas/atlas.js (' + ATLAS_JS.length + ' chars, hash ' + ATLAS_HASH + ')');
console.log('argon client: dist/argon/argon.js (' + ARGON_JS.length + ' chars, hash ' + ARGON_HASH + ')');
console.log('shiki (lean4): ' + SHIKI_LEAN_JS.length + ' chars');
console.log(BUNDLED_ROADMAP ? 'roadmap fallback: ROADMAP.md at ' + (BUNDLED_ROADMAP.revision || 'unknown revision').slice(0, 12) + (BUNDLED_ROADMAP.uncommitted ? ' + uncommitted edits' : '') : 'roadmap fallback: none (ROADMAP.md missing, empty or too large)');
