// Pre-projected Cmd-K palette JSON derived from GLOSSARY_INDEX.
// Bundled as a pre-evaluated string literal by esbuild.config.mjs so the
// 1.21 MB glossary-index.js AST is not duplicated inside dist/index.js, while
// offline Node ESM imports still compute the identical JSON directly.
import { GLOSSARY_INDEX } from './glossary-index.js';

export const PALETTE_GLOSSARY_JSON = JSON.stringify(
  GLOSSARY_INDEX.map(e => ({
    id: e.id,
    title: e.title,
    aliases: e.aliases,
    definition: e.definition,
  }))
);
