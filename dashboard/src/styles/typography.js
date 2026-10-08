// Shared by the app, Atlas and standalone readers. Self-hosted; no font CDN.
// Source Sans 3: interface. Crimson Pro: reading. JetBrains Mono: source/data.
export const FONT_CSS = String.raw`
@font-face { font-family:'Source Sans 3'; font-style:normal; font-weight:200 900; font-display:swap; src:url('/fonts/source-sans-3-v20-latin-var.woff2') format('woff2'); }
@font-face { font-family:'Crimson Pro'; font-style:normal; font-weight:200 900; font-display:swap; src:url('/fonts/crimson-pro-v28-latin-var.woff2') format('woff2'); }
@font-face { font-family:'Crimson Pro'; font-style:italic; font-weight:200 900; font-display:swap; src:url('/fonts/crimson-pro-v28-latin-var-italic.woff2') format('woff2'); }
@font-face { font-family:'JetBrains Mono'; font-style:normal; font-weight:400; font-display:swap; src:url('/fonts/jetbrains-mono-v21-latin-regular.woff2') format('woff2'); }
@font-face { font-family:'JetBrains Mono'; font-style:normal; font-weight:600; font-display:swap; src:url('/fonts/jetbrains-mono-v21-latin-600.woff2') format('woff2'); }
@font-face { font-family:'JetBrains Mono'; font-style:normal; font-weight:700; font-display:swap; src:url('/fonts/jetbrains-mono-v21-latin-700.woff2') format('woff2'); }
`;
export const FONT_HEAD = '<style>' + FONT_CSS + '</style><link rel="preload" href="/fonts/source-sans-3-v20-latin-var.woff2" as="font" type="font/woff2" crossorigin>';
