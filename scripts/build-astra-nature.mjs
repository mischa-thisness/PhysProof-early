import { readFileSync, writeFileSync } from 'node:fs';
const root = new URL('../', import.meta.url);
const text = readFileSync(new URL('GPT-6-Astra.Nature.md', root), 'utf8');
writeFileSync(new URL('dashboard/src/html/astra-nature-text.js', root), '// Generated from GPT-6-Astra.Nature.md; edit the Markdown source.\nexport const ASTRA_NATURE_MD = ' + JSON.stringify(text) + ';\n');
