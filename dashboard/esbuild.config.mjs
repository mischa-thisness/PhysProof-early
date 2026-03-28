import { build } from 'esbuild';

await build({
  entryPoints: ['src/index.js'],
  bundle: true,
  format: 'esm',
  outfile: 'dist/index.js',
  minifySyntax: true,
  charset: 'ascii',
  target: 'es2022',
  loader: { '.woff2': 'binary' },
});
