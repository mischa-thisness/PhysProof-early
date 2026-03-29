// Custom animated SVG icons for the 4 physics claims
// Style: minimalist, symbolic, dark-theme-friendly, CSS-animated

// Mass Gap — energy spectrum with a visible gap between ground state and first excited state
export const ICON_MASS_GAP = `<svg viewBox="0 0 32 32" width="32" height="32" xmlns="http://www.w3.org/2000/svg" class="claim-icon-svg">
  <style>
    .mg-gap { animation: mg-pulse 3s ease-in-out infinite; }
    @keyframes mg-pulse { 0%,100% { opacity: 0.4; } 50% { opacity: 1; } }
    @media (prefers-reduced-motion: reduce) { .mg-gap { animation: none; opacity: 0.7; } }
  </style>
  <!-- Ground state -->
  <line x1="4" y1="26" x2="28" y2="26" stroke="#22d3ee" stroke-width="2.5" stroke-linecap="round"/>
  <!-- Gap region -->
  <rect x="4" y="14" width="24" height="10" fill="none" stroke="none" class="mg-gap">
    <animate attributeName="opacity" values="0.15;0.35;0.15" dur="3s" repeatCount="indefinite"/>
  </rect>
  <line x1="10" y1="19" x2="22" y2="19" stroke="#22d3ee" stroke-width="1" stroke-dasharray="2 2" opacity="0.3" class="mg-gap"/>
  <text x="16" y="21" text-anchor="middle" fill="#22d3ee" font-size="5" font-family="monospace" opacity="0.6" class="mg-gap">&#916;</text>
  <!-- Excited states -->
  <line x1="4" y1="12" x2="28" y2="12" stroke="#22d3ee" stroke-width="2" stroke-linecap="round" opacity="0.7"/>
  <line x1="4" y1="6" x2="28" y2="6" stroke="#22d3ee" stroke-width="1.5" stroke-linecap="round" opacity="0.45"/>
  <!-- Particle on ground state -->
  <circle cx="16" cy="26" r="2.5" fill="#22d3ee">
    <animate attributeName="cy" values="26;25;26" dur="2s" repeatCount="indefinite"/>
  </circle>
</svg>`;

// Quantum Nonlocality — two entangled particles in anti-correlated oscillation
export const ICON_NONLOCALITY = `<svg viewBox="0 0 32 32" width="32" height="32" xmlns="http://www.w3.org/2000/svg" class="claim-icon-svg">
  <style>
    @media (prefers-reduced-motion: reduce) {
      .nl-a, .nl-b, .nl-wave { animation: none !important; }
    }
  </style>
  <!-- Entanglement wave -->
  <path d="M8 16 Q12 10 16 16 Q20 22 24 16" fill="none" stroke="#a855f7" stroke-width="1" opacity="0.4" class="nl-wave">
    <animate attributeName="d" values="M8 16 Q12 10 16 16 Q20 22 24 16;M8 16 Q12 22 16 16 Q20 10 24 16;M8 16 Q12 10 16 16 Q20 22 24 16" dur="2.5s" repeatCount="indefinite"/>
  </path>
  <!-- Particle A -->
  <circle cx="8" cy="16" r="4" fill="none" stroke="#22d3ee" stroke-width="1.5" class="nl-a">
    <animate attributeName="cy" values="16;12;16" dur="2.5s" repeatCount="indefinite"/>
  </circle>
  <circle cx="8" cy="16" r="1.5" fill="#22d3ee" class="nl-a">
    <animate attributeName="cy" values="16;12;16" dur="2.5s" repeatCount="indefinite"/>
  </circle>
  <!-- Spin arrow A (up) -->
  <line x1="8" y1="10" x2="8" y2="6" stroke="#22d3ee" stroke-width="1.2" stroke-linecap="round" class="nl-a">
    <animate attributeName="y1" values="10;6;10" dur="2.5s" repeatCount="indefinite"/>
    <animate attributeName="y2" values="6;2;6" dur="2.5s" repeatCount="indefinite"/>
  </line>
  <!-- Particle B -->
  <circle cx="24" cy="16" r="4" fill="none" stroke="#f97316" stroke-width="1.5" class="nl-b">
    <animate attributeName="cy" values="16;20;16" dur="2.5s" repeatCount="indefinite"/>
  </circle>
  <circle cx="24" cy="16" r="1.5" fill="#f97316" class="nl-b">
    <animate attributeName="cy" values="16;20;16" dur="2.5s" repeatCount="indefinite"/>
  </circle>
  <!-- Spin arrow B (down — anti-correlated) -->
  <line x1="24" y1="22" x2="24" y2="26" stroke="#f97316" stroke-width="1.2" stroke-linecap="round" class="nl-b">
    <animate attributeName="y1" values="22;26;22" dur="2.5s" repeatCount="indefinite"/>
    <animate attributeName="y2" values="26;30;26" dur="2.5s" repeatCount="indefinite"/>
  </line>
  <!-- S > 2 label -->
  <text x="16" y="29" text-anchor="middle" fill="#a855f7" font-size="5" font-family="monospace" font-weight="bold" opacity="0.7">S&gt;2</text>
</svg>`;

// Bekenstein Bound — black hole horizon with information bits orbiting
export const ICON_BEKENSTEIN = `<svg viewBox="0 0 32 32" width="32" height="32" xmlns="http://www.w3.org/2000/svg" class="claim-icon-svg">
  <style>
    .bk-orbit { animation: bk-spin 8s linear infinite; transform-origin: 16px 16px; }
    .bk-glow { animation: bk-pulse 4s ease-in-out infinite; }
    @media (prefers-reduced-motion: reduce) { .bk-orbit, .bk-glow { animation: none; } }
    @keyframes bk-spin { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }
    @keyframes bk-pulse { 0%,100% { opacity: 0.3; } 50% { opacity: 0.7; } }
  </style>
  <!-- Hawking glow -->
  <circle cx="16" cy="16" r="11" fill="none" stroke="#f59e0b" stroke-width="0.5" opacity="0.3" class="bk-glow"/>
  <circle cx="16" cy="16" r="13" fill="none" stroke="#f59e0b" stroke-width="0.3" opacity="0.15" class="bk-glow"/>
  <!-- Event horizon -->
  <circle cx="16" cy="16" r="8" fill="#0a0a0f" stroke="#f59e0b" stroke-width="1.5"/>
  <!-- Singularity -->
  <circle cx="16" cy="16" r="1.5" fill="#f59e0b" opacity="0.6"/>
  <!-- Information bits orbiting the horizon -->
  <g class="bk-orbit">
    <circle cx="16" cy="4" r="1.2" fill="#22d3ee"/>
    <circle cx="27" cy="12" r="1" fill="#a855f7"/>
    <circle cx="24" cy="24" r="1.2" fill="#22c55e"/>
    <circle cx="8" cy="24" r="1" fill="#f97316"/>
    <circle cx="5" cy="12" r="1.2" fill="#22d3ee" opacity="0.7"/>
    <circle cx="20" cy="4.5" r="0.8" fill="#a855f7" opacity="0.5"/>
  </g>
  <!-- S = A/4 label -->
  <text x="16" y="18" text-anchor="middle" fill="#f59e0b" font-size="4" font-family="monospace" opacity="0.8">S&#8804;A/4</text>
</svg>`;

// Spectral Theory — hydrogen emission spectrum lines
export const ICON_SPECTRAL = `<svg viewBox="0 0 32 32" width="32" height="32" xmlns="http://www.w3.org/2000/svg" class="claim-icon-svg">
  <style>
    .sp-line { animation: sp-glow 3s ease-in-out infinite; }
    .sp-d1 { animation-delay: 0s; }
    .sp-d2 { animation-delay: 0.5s; }
    .sp-d3 { animation-delay: 1s; }
    .sp-d4 { animation-delay: 1.5s; }
    @keyframes sp-glow { 0%,100% { opacity: 0.5; } 50% { opacity: 1; } }
    @media (prefers-reduced-motion: reduce) { .sp-line { animation: none; opacity: 0.8; } }
  </style>
  <!-- Background slit -->
  <rect x="0" y="2" width="32" height="28" rx="3" fill="#0a0a0f" stroke="none"/>
  <!-- Hydrogen Balmer series lines (Hα red, Hβ cyan, Hγ blue, Hδ violet) -->
  <line x1="7" y1="4" x2="7" y2="28" stroke="#ef4444" stroke-width="2.5" stroke-linecap="round" class="sp-line sp-d1"/>
  <line x1="14" y1="4" x2="14" y2="28" stroke="#22d3ee" stroke-width="2" stroke-linecap="round" class="sp-line sp-d2"/>
  <line x1="20" y1="4" x2="20" y2="28" stroke="#3b82f6" stroke-width="1.8" stroke-linecap="round" class="sp-line sp-d3"/>
  <line x1="24.5" y1="4" x2="24.5" y2="28" stroke="#8b5cf6" stroke-width="1.5" stroke-linecap="round" class="sp-line sp-d4"/>
  <!-- Convergence lines (getting closer — Balmer series limit) -->
  <line x1="27.5" y1="4" x2="27.5" y2="28" stroke="#6366f1" stroke-width="0.8" opacity="0.4"/>
  <line x1="29" y1="4" x2="29" y2="28" stroke="#6366f1" stroke-width="0.5" opacity="0.25"/>
</svg>`;

// Grand Unification — three coupling lines converging to a single point
export const ICON_GUT = `<svg viewBox="0 0 32 32" width="32" height="32" xmlns="http://www.w3.org/2000/svg" class="claim-icon-svg">
  <style>
    .gut-dot { animation: gut-pulse 2.5s ease-in-out infinite; }
    @keyframes gut-pulse { 0%,100% { r: 2.5; opacity: 0.8; } 50% { r: 4; opacity: 1; } }
    @media (prefers-reduced-motion: reduce) { .gut-dot { animation: none; r: 3; opacity: 0.9; } }
  </style>
  <!-- Three coupling lines converging to unification point -->
  <line x1="2" y1="8" x2="24" y2="16" stroke="#22d3ee" stroke-width="1.5" stroke-linecap="round" opacity="0.8"/>
  <line x1="2" y1="16" x2="24" y2="16" stroke="#a855f7" stroke-width="1.5" stroke-linecap="round" opacity="0.8"/>
  <line x1="2" y1="26" x2="24" y2="16" stroke="#f97316" stroke-width="1.5" stroke-linecap="round" opacity="0.8"/>
  <!-- Labels -->
  <text x="1" y="7" fill="#22d3ee" font-size="4" font-family="monospace" opacity="0.6">\u03b1\u2081</text>
  <text x="1" y="15" fill="#a855f7" font-size="4" font-family="monospace" opacity="0.6">\u03b1\u2082</text>
  <text x="1" y="29" fill="#f97316" font-size="4" font-family="monospace" opacity="0.6">\u03b1\u2083</text>
  <!-- Unification point (pulsing) -->
  <circle cx="24" cy="16" r="3" fill="#22c55e" class="gut-dot"/>
  <!-- M_GUT label -->
  <text x="24" y="8" text-anchor="middle" fill="#22c55e" font-size="4" font-family="monospace" opacity="0.7">M_GUT</text>
</svg>`;

// Digital Physics — binary code matrix morphing into spacetime grid
export const ICON_DIGITAL = `<svg viewBox="0 0 32 32" width="32" height="32" xmlns="http://www.w3.org/2000/svg" class="claim-icon-svg">
  <style>
    .dp-bit { animation: dp-flicker 4s step-end infinite; }
    .dp-d1 { animation-delay: 0s; }
    .dp-d2 { animation-delay: 0.7s; }
    .dp-d3 { animation-delay: 1.4s; }
    .dp-d4 { animation-delay: 2.1s; }
    @keyframes dp-flicker { 0%,49% { opacity: 1; } 50%,100% { opacity: 0.3; } }
    @media (prefers-reduced-motion: reduce) { .dp-bit { animation: none; opacity: 0.8; } }
  </style>
  <!-- Binary bits (left side) -->
  <text x="3" y="10" fill="#22d3ee" font-size="5" font-family="monospace" class="dp-bit dp-d1">01</text>
  <text x="3" y="17" fill="#22d3ee" font-size="5" font-family="monospace" class="dp-bit dp-d2">10</text>
  <text x="3" y="24" fill="#22d3ee" font-size="5" font-family="monospace" class="dp-bit dp-d3">11</text>
  <text x="3" y="31" fill="#22d3ee" font-size="5" font-family="monospace" class="dp-bit dp-d4">01</text>
  <!-- Arrow: bits -> spacetime -->
  <line x1="14" y1="16" x2="18" y2="16" stroke="#a855f7" stroke-width="1.2" stroke-linecap="round" opacity="0.6"/>
  <polyline points="17,14 19,16 17,18" fill="none" stroke="#a855f7" stroke-width="1" stroke-linecap="round" opacity="0.6"/>
  <!-- Spacetime grid (right side) -->
  <line x1="20" y1="6" x2="20" y2="28" stroke="#f59e0b" stroke-width="0.6" opacity="0.4"/>
  <line x1="24" y1="6" x2="24" y2="28" stroke="#f59e0b" stroke-width="0.6" opacity="0.4"/>
  <line x1="28" y1="6" x2="28" y2="28" stroke="#f59e0b" stroke-width="0.6" opacity="0.4"/>
  <line x1="18" y1="10" x2="30" y2="10" stroke="#f59e0b" stroke-width="0.6" opacity="0.4"/>
  <line x1="18" y1="16" x2="30" y2="16" stroke="#f59e0b" stroke-width="0.6" opacity="0.4"/>
  <line x1="18" y1="22" x2="30" y2="22" stroke="#f59e0b" stroke-width="0.6" opacity="0.4"/>
  <!-- Curvature hint -->
  <path d="M20 10 Q24 8 28 10" fill="none" stroke="#f59e0b" stroke-width="0.8" opacity="0.6"/>
</svg>`;
