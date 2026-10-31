// JetBrains Mono is one variable font (fvar/gvar) covering every weight. The
// -600 and -700 URLs that typography.js declares were byte-identical copies, so
// all three names serve the same embedded file.
import jetbrainsMono from './jetbrains-mono-v21-latin-regular.woff2';
import sourceSans from './source-sans-3-v20-latin-var.woff2';
// Papers serif (s873, MORE-audit P1): latin-subset VARIABLE files — the
// upright covers weights 200-900 in one 48 KB woff2. Referenced by the
// satellite chrome's paper profile; the CSP bundlers strip the old Google
// Fonts links, so without these every "Crimson Pro" paper fell back to Georgia.
import crimsonVar from './crimson-pro-v28-latin-var.woff2';
import crimsonVarItalic from './crimson-pro-v28-latin-var-italic.woff2';

export const FONTS = {
  'source-sans-3-v20-latin-var.woff2': sourceSans,
  'jetbrains-mono-v21-latin-regular.woff2': jetbrainsMono,
  'jetbrains-mono-v21-latin-600.woff2': jetbrainsMono,
  'jetbrains-mono-v21-latin-700.woff2': jetbrainsMono,
  'crimson-pro-v28-latin-var.woff2': crimsonVar,
  'crimson-pro-v28-latin-var-italic.woff2': crimsonVarItalic,
};
