import regular from './jetbrains-mono-v21-latin-regular.woff2';
import semibold from './jetbrains-mono-v21-latin-600.woff2';
import bold from './jetbrains-mono-v21-latin-700.woff2';
import sourceSans from './source-sans-3-v20-latin-var.woff2';
// Papers serif (s873, MORE-audit P1): latin-subset VARIABLE files — the
// upright covers weights 200-900 in one 48 KB woff2. Referenced by the
// satellite chrome's paper profile; the CSP bundlers strip the old Google
// Fonts links, so without these every "Crimson Pro" paper fell back to Georgia.
import crimsonVar from './crimson-pro-v28-latin-var.woff2';
import crimsonVarItalic from './crimson-pro-v28-latin-var-italic.woff2';

export const FONTS = {
  'source-sans-3-v20-latin-var.woff2': sourceSans,
  'jetbrains-mono-v21-latin-regular.woff2': regular,
  'jetbrains-mono-v21-latin-600.woff2': semibold,
  'jetbrains-mono-v21-latin-700.woff2': bold,
  'crimson-pro-v28-latin-var.woff2': crimsonVar,
  'crimson-pro-v28-latin-var-italic.woff2': crimsonVarItalic,
};
