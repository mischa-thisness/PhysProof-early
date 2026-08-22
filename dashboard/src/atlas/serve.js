// Proof Atlas — Worker-side serving constants.
//
// `atlas:client` and `atlas:hash` are VIRTUAL modules provided by the
// esbuild plugin in ../../esbuild.config.mjs (stage 1 builds src/atlas/main.js
// to dist/atlas/atlas.js and hands the text + its 12-hex content hash to
// stage 2 as loader:'text'). Nothing else may import them.
import ATLAS_JS_TEXT from 'atlas:client';
import ATLAS_HASH_TEXT from 'atlas:hash';
import { buildAtlasHtml } from './shell.js';

export const ATLAS_HASH = String(ATLAS_HASH_TEXT || '').trim();
export const ATLAS_JS = ATLAS_JS_TEXT;
export const ATLAS_SCRIPT_PATH = '/atlas/atlas.' + ATLAS_HASH + '.js';
export const ATLAS_SCRIPT_RE = /^\/atlas\/atlas\.([0-9a-f]{12})\.js$/;
export const ATLAS_HTML = buildAtlasHtml({ scriptSrc: ATLAS_SCRIPT_PATH });
// The served page with the bin preload included. The bin hash lives in the KV
// manifest, which only the Worker can read at request time — index.js memoises
// that read (60 s) and calls this; a missing hash falls back to ATLAS_HTML
// (script + manifest preloads only), which is strictly today's behaviour plus
// two hints.
export function atlasHtmlWithBin(binHash) {
  return /^[0-9a-f]{12}$/.test(binHash || '') ? buildAtlasHtml({ scriptSrc: ATLAS_SCRIPT_PATH, binHash: binHash }) : ATLAS_HTML;
}
