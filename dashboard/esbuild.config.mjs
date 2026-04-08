import { build } from 'esbuild';

await build({
  entryPoints: ['src/index.js'],
  bundle: true,
  format: 'esm',
  outfile: 'dist/index.js',
  charset: 'ascii',
  target: 'es2022',
  loader: { '.woff2': 'binary' },
  // CRITICAL: minify MUST be true. Changing to false breaks the build output
  // format and causes blank pages in production (Session 163 incident).
  // validate-dashboard-js.js enforces this as a pre-deploy gate.
  minify: true,
});
