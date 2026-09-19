// Scratch Worker build: the same esbuild options as dashboard/esbuild.config.mjs
// stage 2 (bundle, esm, ascii, es2022, minify:true, .woff2 binary), minus the
// atlas stage (atlas:client/hash stubbed -- irrelevant to paper routes) and
// minus the gloss.gen.js regeneration (which would write into the worktree).
//
// usage: node build.mjs <worktree> <outfile.mjs> [satellite-chrome override path]
import path from 'node:path';
import { createRequire } from 'node:module';
const [, , worktree, outfile, chromeOverride] = process.argv;
const require = createRequire(path.join(worktree, 'dashboard', 'package.json'));
const { build } = require('esbuild');

const atlasStub = {
  name: 'atlas-stub',
  setup(b) {
    b.onResolve({ filter: /^atlas:(client|hash)$/ }, (a) => ({ path: a.path, namespace: 'atlas-stub' }));
    b.onLoad({ filter: /.*/, namespace: 'atlas-stub' }, (a) => ({ contents: a.path === 'atlas:client' ? '' : 'stubstubstub', loader: 'text' }));
  },
};
const chromeRedirect = {
  name: 'chrome-redirect',
  setup(b) {
    if (!chromeOverride) return;
    b.onResolve({ filter: /satellite-chrome\.js$/ }, () => ({ path: path.resolve(chromeOverride) }));
  },
};
await build({
  entryPoints: [path.join(worktree, 'dashboard/src/index.js')],
  bundle: true,
  format: 'esm',
  outfile,
  charset: 'ascii',
  target: 'es2022',
  loader: { '.woff2': 'binary' },
  plugins: [atlasStub, chromeRedirect],
  minify: true,
  logLevel: 'warning',
  // the override file lives outside dashboard/: let it resolve ../styles etc.
  // against the real tree by giving it the same relative anchors
  nodePaths: [path.join(worktree, 'dashboard/node_modules')],
});
console.log('built', outfile, chromeOverride ? '(satellite-chrome override: ' + chromeOverride + ')' : '(worktree satellite-chrome)');
