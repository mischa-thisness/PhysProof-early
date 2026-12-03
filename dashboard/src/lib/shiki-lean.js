// Self-hosted Shiki for the Lean source viewer (client-app.js).
//
// esbuild bundles this file from the pinned `shiki` devDependency into one
// ES module, served by the Worker at SHIKI_LEAN_PATH. It replaces a dynamic
// import of jsDelivr's generated `+esm` bundle, whose bytes are not
// guaranteed immutable and cannot be integrity-checked.
//
// Only what the viewer uses is included: the lean4 grammar, the two GitHub
// themes, and the JavaScript regex engine. The Oniguruma engine would need a
// WebAssembly compile, which the dashboard CSP (no 'wasm-unsafe-eval') blocks.
import { createHighlighterCore } from 'shiki/core';
import { createJavaScriptRegexEngine } from 'shiki/engine/javascript';
import lean4 from 'shiki/langs/lean4.mjs';
import githubDark from 'shiki/themes/github-dark.mjs';
import githubLight from 'shiki/themes/github-light.mjs';

// Same shape as shiki's createHighlighter for the options the viewer passes;
// the themes and language are fixed at build time.
export function createHighlighter() {
  return createHighlighterCore({
    themes: [githubDark, githubLight],
    langs: [lean4],
    engine: createJavaScriptRegexEngine(),
  });
}
