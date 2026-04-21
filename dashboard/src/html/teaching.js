// Teaching SVG library — 6 session-character variants embedded as strings.
// Served from /teaching route; loaded by the teaching modal on the dashboard.

export const TEACHING_SVGS = {
  audit: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>
    <linearGradient id="bgT" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#070a14"/>
      <stop offset="1" stop-color="#030509"/>
    </linearGradient>
    <linearGradient id="segGenuine" x1="0" x2="1">
      <stop offset="0" stop-color="#2a9a5e"/>
      <stop offset="1" stop-color="#52c986"/>
    </linearGradient>
    <linearGradient id="segSpec" x1="0" x2="1">
      <stop offset="0" stop-color="#d89a2a"/>
      <stop offset="1" stop-color="#e8bc5a"/>
    </linearGradient>
    <linearGradient id="segAxiom" x1="0" x2="1">
      <stop offset="0" stop-color="#d46a30"/>
      <stop offset="1" stop-color="#e89060"/>
    </linearGradient>
    <linearGradient id="segVac" x1="0" x2="1">
      <stop offset="0" stop-color="#c4404c"/>
      <stop offset="1" stop-color="#e06070"/>
    </linearGradient>
    <linearGradient id="segOpen" x1="0" x2="1">
      <stop offset="0" stop-color="#3a5a8a"/>
      <stop offset="1" stop-color="#5078b0"/>
    </linearGradient>
    <linearGradient id="barSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0"   stop-color="#ffffff" stop-opacity="0.12"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.02"/>
      <stop offset="1"   stop-color="#000000" stop-opacity="0.15"/>
    </linearGradient>
    <filter id="softGlow"><feGaussianBlur stdDeviation="1.1"/></filter>

    <style>
      @keyframes sweepIn {
        from { clip-path: inset(0 100% 0 0); }
        to   { clip-path: inset(0 0% 0 0); }
      }
      @keyframes fadeInA { from { opacity: 0; } to { opacity: 0.9; } }
      @keyframes fadeInB { from { opacity: 0; } to { opacity: 0.7; } }
      @keyframes fadeInC { from { opacity: 0; } to { opacity: 0.55; } }
</style>
  </defs>

  <rect width="900" height="300" fill="url(#bgT)"/>

  <text x="24" y="22" font-family="ui-monospace, monospace" font-size="10" fill="#71e1f7" letter-spacing="2.5" opacity="0.85">SESSION 247  ·  2026-04-20  ·  1 AGENT  ·  0 PROVED</text>

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="#e5ebf5" font-weight="500" letter-spacing="0.3">The Honest Count</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="#9ab0cc" font-style="italic" opacity="0">
    <animate attributeName="opacity" from="0" to="0.9" dur="1.2s" begin="0.3s" fill="freeze"/>
    Token scanners count <tspan font-family="ui-monospace, monospace" font-size="11"
        fill="#c5d8ed">sorry</tspan>. We count structure.
  </text>

  <!-- TOP ROW: HEADLINE -->
  <text x="24" y="108" font-family="ui-monospace, monospace" font-size="11"
        fill="#9ab0cc" letter-spacing="2">HEADLINE</text>
  <text x="24" y="122" font-family="ui-monospace, monospace" font-size="10"
        fill="#5e7091" letter-spacing="1.2">token scan</text>
  <rect x="110" y="98" width="685" height="24" rx="2.5" fill="#0f1422"
        stroke="#2a3550" stroke-width="0.5"/>
  <g style="animation: sweepIn 1.4s cubic-bezier(0.2,0.1,0.3,1) 0.5s both">
    <rect x="111" y="99" width="658" height="22" rx="2" fill="url(#segGenuine)"/>
    <rect x="111" y="99" width="658" height="22" rx="2" fill="url(#barSheen)"/>
  </g>
  <text x="815" y="116" font-family="ui-monospace, monospace" font-size="15"
        fill="#52c986" font-weight="600" opacity="0">
    <animate attributeName="opacity" from="0" to="1" dur="0.5s" begin="2s" fill="freeze"/>690</text>
  <text x="815" y="128" font-family="ui-monospace, monospace" font-size="8"
        fill="#3a7a5a" opacity="0">
    <animate attributeName="opacity" from="0" to="0.9" dur="0.5s" begin="2.1s" fill="freeze"/>done</text>

  <!-- DELTA CALLOUT -->
  <g opacity="0" style="animation: fadeInA 1s 2.6s forwards">
    <path d="M 500,130 L 500,170 L 496,166 M 500,170 L 504,166"
          stroke="#5e7091" stroke-width="1.1" fill="none"/>
    <text x="495" y="150" text-anchor="end" font-family="ui-monospace, monospace"
          font-size="10" fill="#e89060" letter-spacing="1.2">− 33 cheats</text>
    <text x="506" y="150" font-family="ui-monospace, monospace" font-size="10"
          fill="#9ab0cc" letter-spacing="1.2">detected this session</text>
  </g>

  <!-- BOTTOM ROW: HONEST -->
  <text x="24" y="200" font-family="ui-monospace, monospace" font-size="11"
        fill="#e5ebf5" letter-spacing="2">HONEST</text>
  <text x="24" y="214" font-family="ui-monospace, monospace" font-size="10"
        fill="#5e7091" letter-spacing="1.2">structural audit</text>
  <rect x="110" y="190" width="685" height="24" rx="2.5" fill="#0f1422"
        stroke="#2a3550" stroke-width="0.5"/>
  <g>
    <g style="animation: sweepIn 1.2s cubic-bezier(0.2,0.1,0.3,1) 3.2s both">
      <rect x="111" y="191" width="625" height="22" fill="url(#segGenuine)"/>
      <rect x="111" y="191" width="625" height="22" fill="url(#barSheen)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 4.5s forwards">
      <rect x="736" y="191" width="18" height="22" fill="url(#segSpec)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 4.7s forwards">
      <rect x="754" y="191" width="11" height="22" fill="url(#segAxiom)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 4.9s forwards">
      <rect x="765" y="191" width="4" height="22" fill="url(#segVac)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 5.1s forwards">
      <rect x="769" y="191" width="17" height="22" fill="url(#segOpen)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 5.3s forwards">
      <rect x="786" y="191" width="3" height="22" fill="#6a3a4a"/>
    </g>
  </g>
  <text x="815" y="208" font-family="ui-monospace, monospace" font-size="15"
        fill="#52c986" font-weight="600" opacity="0">
    <animate attributeName="opacity" from="0" to="1" dur="0.5s" begin="4.4s" fill="freeze"/>657</text>
  <text x="815" y="220" font-family="ui-monospace, monospace" font-size="8"
        fill="#3a7a5a" opacity="0">
    <animate attributeName="opacity" from="0" to="0.9" dur="0.5s" begin="4.5s" fill="freeze"/>genuine</text>

  <g opacity="0" style="animation: fadeInA 1s 5.6s forwards">
    <g transform="translate(110, 240)">
      <rect x="0" y="0" width="12" height="10" fill="url(#segSpec)"/>
      <text x="18" y="9" font-family="ui-monospace, monospace" font-size="10"
            fill="#e8bc5a" letter-spacing="1">SPECIFIED</text>
      <text x="18" y="22" font-family="ui-monospace, monospace" font-size="8.5"
            fill="#7a7060" opacity="0.9">20  hypothesis repackaged</text>
      <text x="18" y="34" font-family="ui-monospace, monospace" font-size="8"
            fill="#5a5a4a" opacity="0.75">(h : P) : ∃ x, P := ⟨_, h⟩</text>
    </g>
    <g transform="translate(290, 240)">
      <rect x="0" y="0" width="12" height="10" fill="url(#segAxiom)"/>
      <text x="18" y="9" font-family="ui-monospace, monospace" font-size="10"
            fill="#e89060" letter-spacing="1">AXIOM</text>
      <text x="18" y="22" font-family="ui-monospace, monospace" font-size="8.5"
            fill="#7a7060" opacity="0.9">12  axiom IS conclusion</text>
      <text x="18" y="34" font-family="ui-monospace, monospace" font-size="8"
            fill="#5a5a4a" opacity="0.75">theorem foo := foo_axiom</text>
    </g>
    <g transform="translate(470, 240)">
      <rect x="0" y="0" width="12" height="10" fill="url(#segVac)"/>
      <text x="18" y="9" font-family="ui-monospace, monospace" font-size="10"
            fill="#e06070" letter-spacing="1">VACUOUS</text>
      <text x="18" y="22" font-family="ui-monospace, monospace" font-size="8.5"
            fill="#7a7060" opacity="0.9">1  false → anything</text>
      <text x="18" y="34" font-family="ui-monospace, monospace" font-size="8"
            fill="#5a5a4a" opacity="0.75">exfalso from ∀ x ∈ ∅, P x</text>
    </g>
    <g transform="translate(650, 240)">
      <rect x="0" y="0" width="12" height="10" fill="url(#segOpen)"/>
      <text x="18" y="9" font-family="ui-monospace, monospace" font-size="10"
            fill="#5078b0" letter-spacing="1">HONEST OPEN</text>
      <text x="18" y="22" font-family="ui-monospace, monospace" font-size="8.5"
            fill="#7a7060" opacity="0.9">18  sorry / stuck</text>
      <text x="18" y="34" font-family="ui-monospace, monospace" font-size="8"
            fill="#5a5a4a" opacity="0.75">honest admission of gap</text>
    </g>
  </g>

  <g opacity="0" style="animation: fadeInB 1.2s 6.2s forwards">
    <text x="24" y="286" font-family="Georgia, serif" font-size="11"
          fill="#8ea5c0" font-style="italic">
      a foundations library whose headline lies is worthless — so this session audited every theorem.
    </text>
  </g>


  <g transform="translate(860, 48) scale(0.75)" opacity="0" style="animation: fadeInA 0.8s 1s forwards">
    <ellipse cx="0" cy="0" rx="13" ry="16" fill="#7a8aa0" opacity="0.7"/>
    <ellipse cx="0" cy="-2" rx="10" ry="12" fill="#92a3b8" opacity="0.55"/>
    <circle cx="0" cy="-13" r="10" fill="#7a8aa0" opacity="0.85"/>
    <circle cx="0" cy="-13" r="8"  fill="#92a3b8" opacity="0.7"/>
    <path d="M -7,-21 L -5,-25 L -3,-21" fill="#4e5668" opacity="0.85"/>
    <path d="M  7,-21 L  5,-25 L  3,-21" fill="#4e5668" opacity="0.85"/>
    <circle cx="-3.5" cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="3.5"  cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="-3.5" cy="-14" r="1.6" fill="#0a0e18"/>
    <circle cx="3.5"  cy="-14" r="1.6" fill="#0a0e18"/>
    <path d="M -1.5,-11 L 1.5,-11 L 0,-8 Z" fill="#c89040"/>
  </g>

  <text x="877" y="82" text-anchor="end" font-family="Georgia, serif" font-size="9"
        fill="#8ea5c0" opacity="0" font-style="italic">
    <animate attributeName="opacity" from="0" to="0.75" dur="0.8s" begin="1.8s" fill="freeze"/>
    33 were pretending
  </text>
</svg>`,
  proved: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>
    <linearGradient id="bgT" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#070a14"/>
      <stop offset="1" stop-color="#030509"/>
    </linearGradient>
    <linearGradient id="segGenuine" x1="0" x2="1">
      <stop offset="0" stop-color="#2a9a5e"/>
      <stop offset="1" stop-color="#52c986"/>
    </linearGradient>
    <linearGradient id="segSpec" x1="0" x2="1">
      <stop offset="0" stop-color="#d89a2a"/>
      <stop offset="1" stop-color="#e8bc5a"/>
    </linearGradient>
    <linearGradient id="segAxiom" x1="0" x2="1">
      <stop offset="0" stop-color="#d46a30"/>
      <stop offset="1" stop-color="#e89060"/>
    </linearGradient>
    <linearGradient id="segVac" x1="0" x2="1">
      <stop offset="0" stop-color="#c4404c"/>
      <stop offset="1" stop-color="#e06070"/>
    </linearGradient>
    <linearGradient id="segOpen" x1="0" x2="1">
      <stop offset="0" stop-color="#3a5a8a"/>
      <stop offset="1" stop-color="#5078b0"/>
    </linearGradient>
    <linearGradient id="barSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0"   stop-color="#ffffff" stop-opacity="0.12"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.02"/>
      <stop offset="1"   stop-color="#000000" stop-opacity="0.15"/>
    </linearGradient>
    <filter id="softGlow"><feGaussianBlur stdDeviation="1.1"/></filter>
<style>
      @keyframes sweepIn {
        from { clip-path: inset(0 100% 0 0); }
        to   { clip-path: inset(0 0% 0 0); }
      }
      @keyframes fadeInA { from { opacity: 0; } to { opacity: 0.9; } }
      @keyframes fadeInB { from { opacity: 0; } to { opacity: 0.7; } }
      @keyframes fadeInC { from { opacity: 0; } to { opacity: 0.55; } }
</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  <text x="24" y="22" font-family="ui-monospace, monospace" font-size="10" fill="#71e1f7" letter-spacing="2.5" opacity="0.85">SESSION 237  ·  2026-04-19  ·  1 AGENT  ·  0 PROVED</text>

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="#e5ebf5" font-weight="500">+ 0 theorems proved</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="#9ab0cc" font-style="italic">
    A proved theorem is a permanent object — it survives every /clear.
  </text>

  <line x1="110" y1="160" x2="790" y2="160" stroke="#2a3550" stroke-width="0.5" stroke-dasharray="2 4"/>
  

  <g opacity="0" style="animation: fadeInB 1.2s 2.2s forwards">
    <text x="24" y="260" font-family="Georgia, serif" font-size="11.5"
          fill="#8ea5c0" font-style="italic">
      Each green node is a lemma now in the trusted kernel. Future sessions can <tspan fill="#c5d8ed">use</tspan> them without reproving.
    </text>
    <text x="24" y="280" font-family="Georgia, serif" font-size="10.5" fill="#5e7091">
      The formalization graph grew by 0 nodes today.
    </text>
  </g>


  <g transform="translate(860, 48) scale(0.75)" opacity="0" style="animation: fadeInA 0.8s 1s forwards">
    <ellipse cx="0" cy="0" rx="13" ry="16" fill="#7a8aa0" opacity="0.7"/>
    <ellipse cx="0" cy="-2" rx="10" ry="12" fill="#92a3b8" opacity="0.55"/>
    <circle cx="0" cy="-13" r="10" fill="#7a8aa0" opacity="0.85"/>
    <circle cx="0" cy="-13" r="8"  fill="#92a3b8" opacity="0.7"/>
    <path d="M -7,-21 L -5,-25 L -3,-21" fill="#4e5668" opacity="0.85"/>
    <path d="M  7,-21 L  5,-25 L  3,-21" fill="#4e5668" opacity="0.85"/>
    <circle cx="-3.5" cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="3.5"  cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="-3.5" cy="-14" r="1.6" fill="#0a0e18"/>
    <circle cx="3.5"  cy="-14" r="1.6" fill="#0a0e18"/>
    <path d="M -1.5,-11 L 1.5,-11 L 0,-8 Z" fill="#c89040"/>
  </g>

</svg>`,
  scaffolding: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>
    <linearGradient id="bgT" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#070a14"/>
      <stop offset="1" stop-color="#030509"/>
    </linearGradient>
    <linearGradient id="segGenuine" x1="0" x2="1">
      <stop offset="0" stop-color="#2a9a5e"/>
      <stop offset="1" stop-color="#52c986"/>
    </linearGradient>
    <linearGradient id="segSpec" x1="0" x2="1">
      <stop offset="0" stop-color="#d89a2a"/>
      <stop offset="1" stop-color="#e8bc5a"/>
    </linearGradient>
    <linearGradient id="segAxiom" x1="0" x2="1">
      <stop offset="0" stop-color="#d46a30"/>
      <stop offset="1" stop-color="#e89060"/>
    </linearGradient>
    <linearGradient id="segVac" x1="0" x2="1">
      <stop offset="0" stop-color="#c4404c"/>
      <stop offset="1" stop-color="#e06070"/>
    </linearGradient>
    <linearGradient id="segOpen" x1="0" x2="1">
      <stop offset="0" stop-color="#3a5a8a"/>
      <stop offset="1" stop-color="#5078b0"/>
    </linearGradient>
    <linearGradient id="barSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0"   stop-color="#ffffff" stop-opacity="0.12"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.02"/>
      <stop offset="1"   stop-color="#000000" stop-opacity="0.15"/>
    </linearGradient>
    <filter id="softGlow"><feGaussianBlur stdDeviation="1.1"/></filter>
<style>
      @keyframes sweepIn {
        from { clip-path: inset(0 100% 0 0); }
        to   { clip-path: inset(0 0% 0 0); }
      }
      @keyframes fadeInA { from { opacity: 0; } to { opacity: 0.9; } }
      @keyframes fadeInB { from { opacity: 0; } to { opacity: 0.7; } }
      @keyframes fadeInC { from { opacity: 0; } to { opacity: 0.55; } }
</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  <text x="24" y="22" font-family="ui-monospace, monospace" font-size="10" fill="#71e1f7" letter-spacing="2.5" opacity="0.85">SESSION 247  ·  2026-04-20  ·  1 AGENT  ·  0 PROVED</text>

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="#e5ebf5" font-weight="500">Scaffolding — + 0 new modules</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="#9ab0cc" font-style="italic">
    A new module is a new vocabulary. Scaffolding sessions pay off later.
  </text>

  <!-- A small isometric stack of "blocks" to represent new files -->
  <g transform="translate(450, 180)" opacity="0"
     style="animation: fadeInA 1s 0.8s forwards">
    
  </g>

  <text x="24" y="270" font-family="Georgia, serif" font-size="11.5"
        fill="#8ea5c0" font-style="italic" opacity="0"
        style="animation: fadeInB 1.2s 1.8s forwards">
    Infrastructure is invisible until it bears the weight of the next proof.
  </text>

  <g transform="translate(860, 48) scale(0.75)" opacity="0" style="animation: fadeInA 0.8s 1s forwards">
    <ellipse cx="0" cy="0" rx="13" ry="16" fill="#7a8aa0" opacity="0.7"/>
    <ellipse cx="0" cy="-2" rx="10" ry="12" fill="#92a3b8" opacity="0.55"/>
    <circle cx="0" cy="-13" r="10" fill="#7a8aa0" opacity="0.85"/>
    <circle cx="0" cy="-13" r="8"  fill="#92a3b8" opacity="0.7"/>
    <path d="M -7,-21 L -5,-25 L -3,-21" fill="#4e5668" opacity="0.85"/>
    <path d="M  7,-21 L  5,-25 L  3,-21" fill="#4e5668" opacity="0.85"/>
    <circle cx="-3.5" cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="3.5"  cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="-3.5" cy="-14" r="1.6" fill="#0a0e18"/>
    <circle cx="3.5"  cy="-14" r="1.6" fill="#0a0e18"/>
    <path d="M -1.5,-11 L 1.5,-11 L 0,-8 Z" fill="#c89040"/>
  </g>

</svg>`,
  stuck: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>
    <linearGradient id="bgT" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#070a14"/>
      <stop offset="1" stop-color="#030509"/>
    </linearGradient>
    <linearGradient id="segGenuine" x1="0" x2="1">
      <stop offset="0" stop-color="#2a9a5e"/>
      <stop offset="1" stop-color="#52c986"/>
    </linearGradient>
    <linearGradient id="segSpec" x1="0" x2="1">
      <stop offset="0" stop-color="#d89a2a"/>
      <stop offset="1" stop-color="#e8bc5a"/>
    </linearGradient>
    <linearGradient id="segAxiom" x1="0" x2="1">
      <stop offset="0" stop-color="#d46a30"/>
      <stop offset="1" stop-color="#e89060"/>
    </linearGradient>
    <linearGradient id="segVac" x1="0" x2="1">
      <stop offset="0" stop-color="#c4404c"/>
      <stop offset="1" stop-color="#e06070"/>
    </linearGradient>
    <linearGradient id="segOpen" x1="0" x2="1">
      <stop offset="0" stop-color="#3a5a8a"/>
      <stop offset="1" stop-color="#5078b0"/>
    </linearGradient>
    <linearGradient id="barSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0"   stop-color="#ffffff" stop-opacity="0.12"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.02"/>
      <stop offset="1"   stop-color="#000000" stop-opacity="0.15"/>
    </linearGradient>
    <filter id="softGlow"><feGaussianBlur stdDeviation="1.1"/></filter>
<style>
      @keyframes sweepIn {
        from { clip-path: inset(0 100% 0 0); }
        to   { clip-path: inset(0 0% 0 0); }
      }
      @keyframes fadeInA { from { opacity: 0; } to { opacity: 0.9; } }
      @keyframes fadeInB { from { opacity: 0; } to { opacity: 0.7; } }
      @keyframes fadeInC { from { opacity: 0; } to { opacity: 0.55; } }
</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  <text x="24" y="22" font-family="ui-monospace, monospace" font-size="10" fill="#71e1f7" letter-spacing="2.5" opacity="0.85">SESSION 247  ·  2026-04-20  ·  1 AGENT  ·  0 PROVED</text>

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="#e5ebf5" font-weight="500">Stuck, honestly.</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="#9ab0cc" font-style="italic">
    When a proof resists, we log what didn't work. Tomorrow's attempt starts informed.
  </text>

  <!-- Attempt-ladder: 5 rungs, some X-struck -->
  <g transform="translate(450, 180)">
    <g transform="translate(0, -40)" opacity="0" style="animation: fadeInA 0.4s 0.4s forwards">  <line x1="-110" y1="0" x2="110" y2="0" stroke="#5e7091" stroke-width="1"/>  <line x1="-115" y1="-5" x2="-105" y2="5" stroke="#e06070" stroke-width="1.5"/>  <line x1="-115" y1="5"  x2="-105" y2="-5" stroke="#e06070" stroke-width="1.5"/>  <text x="130" y="4" font-family="ui-monospace, monospace" font-size="10" fill="#8ea5c0">  attempt 1 — exact?</text></g><g transform="translate(0, -20)" opacity="0" style="animation: fadeInA 0.4s 0.7s forwards">  <line x1="-110" y1="0" x2="110" y2="0" stroke="#5e7091" stroke-width="1"/>  <line x1="-115" y1="-5" x2="-105" y2="5" stroke="#e06070" stroke-width="1.5"/>  <line x1="-115" y1="5"  x2="-105" y2="-5" stroke="#e06070" stroke-width="1.5"/>  <text x="130" y="4" font-family="ui-monospace, monospace" font-size="10" fill="#8ea5c0">  attempt 2 — apply spectral</text></g><g transform="translate(0, 0)" opacity="0" style="animation: fadeInA 0.4s 1.0s forwards">  <line x1="-110" y1="0" x2="110" y2="0" stroke="#5e7091" stroke-width="1"/>  <line x1="-115" y1="-5" x2="-105" y2="5" stroke="#e06070" stroke-width="1.5"/>  <line x1="-115" y1="5"  x2="-105" y2="-5" stroke="#e06070" stroke-width="1.5"/>  <text x="130" y="4" font-family="ui-monospace, monospace" font-size="10" fill="#8ea5c0">  attempt 3 — induct on n</text></g><g transform="translate(0, 20)" opacity="0" style="animation: fadeInA 0.4s 1.2999999999999998s forwards">  <line x1="-110" y1="0" x2="110" y2="0" stroke="#5e7091" stroke-width="1"/>  <line x1="-115" y1="-5" x2="-105" y2="5" stroke="#e06070" stroke-width="1.5"/>  <line x1="-115" y1="5"  x2="-105" y2="-5" stroke="#e06070" stroke-width="1.5"/>  <text x="130" y="4" font-family="ui-monospace, monospace" font-size="10" fill="#8ea5c0">  attempt 4 — by contradiction</text></g><g transform="translate(0, 40)" opacity="0" style="animation: fadeInA 0.4s 1.6s forwards">  <line x1="-110" y1="0" x2="110" y2="0" stroke="#5e7091" stroke-width="1"/>  <line x1="-115" y1="-5" x2="-105" y2="5" stroke="#e06070" stroke-width="1.5"/>  <line x1="-115" y1="5"  x2="-105" y2="-5" stroke="#e06070" stroke-width="1.5"/>  <text x="130" y="4" font-family="ui-monospace, monospace" font-size="10" fill="#8ea5c0">  attempt 5 — hand construction</text></g>
  </g>

  <text x="24" y="270" font-family="Georgia, serif" font-size="11.5"
        fill="#8ea5c0" font-style="italic" opacity="0"
        style="animation: fadeInB 1.2s 2.2s forwards">
    Every failed attempt narrows the search. A log of dead ends is knowledge too.
  </text>

  <g transform="translate(860, 48) scale(0.75)" opacity="0" style="animation: fadeInA 0.8s 1s forwards">
    <ellipse cx="0" cy="0" rx="13" ry="16" fill="#7a8aa0" opacity="0.7"/>
    <ellipse cx="0" cy="-2" rx="10" ry="12" fill="#92a3b8" opacity="0.55"/>
    <circle cx="0" cy="-13" r="10" fill="#7a8aa0" opacity="0.85"/>
    <circle cx="0" cy="-13" r="8"  fill="#92a3b8" opacity="0.7"/>
    <path d="M -7,-21 L -5,-25 L -3,-21" fill="#4e5668" opacity="0.85"/>
    <path d="M  7,-21 L  5,-25 L  3,-21" fill="#4e5668" opacity="0.85"/>
    <circle cx="-3.5" cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="3.5"  cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="-3.5" cy="-14" r="1.6" fill="#0a0e18"/>
    <circle cx="3.5"  cy="-14" r="1.6" fill="#0a0e18"/>
    <path d="M -1.5,-11 L 1.5,-11 L 0,-8 Z" fill="#c89040"/>
  </g>

</svg>`,
  debugging: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>
    <linearGradient id="bgT" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#070a14"/>
      <stop offset="1" stop-color="#030509"/>
    </linearGradient>
    <linearGradient id="segGenuine" x1="0" x2="1">
      <stop offset="0" stop-color="#2a9a5e"/>
      <stop offset="1" stop-color="#52c986"/>
    </linearGradient>
    <linearGradient id="segSpec" x1="0" x2="1">
      <stop offset="0" stop-color="#d89a2a"/>
      <stop offset="1" stop-color="#e8bc5a"/>
    </linearGradient>
    <linearGradient id="segAxiom" x1="0" x2="1">
      <stop offset="0" stop-color="#d46a30"/>
      <stop offset="1" stop-color="#e89060"/>
    </linearGradient>
    <linearGradient id="segVac" x1="0" x2="1">
      <stop offset="0" stop-color="#c4404c"/>
      <stop offset="1" stop-color="#e06070"/>
    </linearGradient>
    <linearGradient id="segOpen" x1="0" x2="1">
      <stop offset="0" stop-color="#3a5a8a"/>
      <stop offset="1" stop-color="#5078b0"/>
    </linearGradient>
    <linearGradient id="barSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0"   stop-color="#ffffff" stop-opacity="0.12"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.02"/>
      <stop offset="1"   stop-color="#000000" stop-opacity="0.15"/>
    </linearGradient>
    <filter id="softGlow"><feGaussianBlur stdDeviation="1.1"/></filter>
<style>
      @keyframes sweepIn {
        from { clip-path: inset(0 100% 0 0); }
        to   { clip-path: inset(0 0% 0 0); }
      }
      @keyframes fadeInA { from { opacity: 0; } to { opacity: 0.9; } }
      @keyframes fadeInB { from { opacity: 0; } to { opacity: 0.7; } }
      @keyframes fadeInC { from { opacity: 0; } to { opacity: 0.55; } }
</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  <text x="24" y="22" font-family="ui-monospace, monospace" font-size="10" fill="#71e1f7" letter-spacing="2.5" opacity="0.85">SESSION 247  ·  2026-04-20  ·  1 AGENT  ·  0 PROVED</text>

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="#e5ebf5" font-weight="500">Bug → fix</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="#9ab0cc" font-style="italic">
    A debugging session closes a loop that was silently open for sessions.
  </text>

  <!-- Before/after flow -->
  <g transform="translate(0, 160)">
    <!-- BEFORE -->
    <g opacity="0" style="animation: fadeInA 0.8s 0.5s forwards">
      <text x="130" y="-30" text-anchor="middle" font-family="ui-monospace, monospace"
            font-size="11" fill="#e06070" letter-spacing="2">BEFORE</text>
      <rect x="40" y="-10" width="180" height="60" rx="4" fill="#1e0a10" stroke="#c4404c" stroke-width="1"/>
      <text x="130" y="10" text-anchor="middle" font-family="ui-monospace, monospace" font-size="9"
            fill="#e06070">phantom-session loop bug</text>
      <text x="130" y="26" text-anchor="middle" font-family="ui-monospace, monospace" font-size="8" fill="#8a5055">
        silent failure in production
      </text>
    </g>
    <!-- arrow -->
    <g opacity="0" style="animation: fadeInA 0.6s 1.2s forwards">
      <path d="M 240,20 L 310,20 L 300,15 M 310,20 L 300,25"
            stroke="#9ab0cc" stroke-width="1.2" fill="none"/>
    </g>
    <!-- AFTER -->
    <g opacity="0" style="animation: fadeInA 0.8s 1.6s forwards">
      <text x="420" y="-30" text-anchor="middle" font-family="ui-monospace, monospace"
            font-size="11" fill="#52c986" letter-spacing="2">AFTER</text>
      <rect x="330" y="-10" width="180" height="60" rx="4" fill="#0a1e12" stroke="#52c986" stroke-width="1"/>
      <text x="420" y="10" text-anchor="middle" font-family="ui-monospace, monospace" font-size="9"
            fill="#52c986">guard added + regression test</text>
      <text x="420" y="26" text-anchor="middle" font-family="ui-monospace, monospace" font-size="8" fill="#3a7a5a">
        problem can no longer recur
      </text>
    </g>
  </g>

  <text x="24" y="270" font-family="Georgia, serif" font-size="11.5" fill="#8ea5c0"
        font-style="italic" opacity="0" style="animation: fadeInB 1.2s 2.4s forwards">
    A bug's cost is counted in the sessions it ran before anyone noticed.
  </text>

  <g transform="translate(860, 48) scale(0.75)" opacity="0" style="animation: fadeInA 0.8s 1s forwards">
    <ellipse cx="0" cy="0" rx="13" ry="16" fill="#7a8aa0" opacity="0.7"/>
    <ellipse cx="0" cy="-2" rx="10" ry="12" fill="#92a3b8" opacity="0.55"/>
    <circle cx="0" cy="-13" r="10" fill="#7a8aa0" opacity="0.85"/>
    <circle cx="0" cy="-13" r="8"  fill="#92a3b8" opacity="0.7"/>
    <path d="M -7,-21 L -5,-25 L -3,-21" fill="#4e5668" opacity="0.85"/>
    <path d="M  7,-21 L  5,-25 L  3,-21" fill="#4e5668" opacity="0.85"/>
    <circle cx="-3.5" cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="3.5"  cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="-3.5" cy="-14" r="1.6" fill="#0a0e18"/>
    <circle cx="3.5"  cy="-14" r="1.6" fill="#0a0e18"/>
    <path d="M -1.5,-11 L 1.5,-11 L 0,-8 Z" fill="#c89040"/>
  </g>

</svg>`,
  generic: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>
    <linearGradient id="bgT" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#070a14"/>
      <stop offset="1" stop-color="#030509"/>
    </linearGradient>
    <linearGradient id="segGenuine" x1="0" x2="1">
      <stop offset="0" stop-color="#2a9a5e"/>
      <stop offset="1" stop-color="#52c986"/>
    </linearGradient>
    <linearGradient id="segSpec" x1="0" x2="1">
      <stop offset="0" stop-color="#d89a2a"/>
      <stop offset="1" stop-color="#e8bc5a"/>
    </linearGradient>
    <linearGradient id="segAxiom" x1="0" x2="1">
      <stop offset="0" stop-color="#d46a30"/>
      <stop offset="1" stop-color="#e89060"/>
    </linearGradient>
    <linearGradient id="segVac" x1="0" x2="1">
      <stop offset="0" stop-color="#c4404c"/>
      <stop offset="1" stop-color="#e06070"/>
    </linearGradient>
    <linearGradient id="segOpen" x1="0" x2="1">
      <stop offset="0" stop-color="#3a5a8a"/>
      <stop offset="1" stop-color="#5078b0"/>
    </linearGradient>
    <linearGradient id="barSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0"   stop-color="#ffffff" stop-opacity="0.12"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.02"/>
      <stop offset="1"   stop-color="#000000" stop-opacity="0.15"/>
    </linearGradient>
    <filter id="softGlow"><feGaussianBlur stdDeviation="1.1"/></filter>
<style>
      @keyframes sweepIn {
        from { clip-path: inset(0 100% 0 0); }
        to   { clip-path: inset(0 0% 0 0); }
      }
      @keyframes fadeInA { from { opacity: 0; } to { opacity: 0.9; } }
      @keyframes fadeInB { from { opacity: 0; } to { opacity: 0.7; } }
      @keyframes fadeInC { from { opacity: 0; } to { opacity: 0.55; } }
</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  <text x="24" y="22" font-family="ui-monospace, monospace" font-size="10" fill="#71e1f7" letter-spacing="2.5" opacity="0.85">SESSION 247  ·  2026-04-20  ·  1 AGENT  ·  0 PROVED</text>

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="#e5ebf5" font-weight="500">State of the library</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="#9ab0cc" font-style="italic">
    657 genuine proofs · 16 honest open sorrys · 97% complete
  </text>

  <!-- Simple progress bar -->
  <rect x="110" y="140" width="685" height="22" rx="2.5" fill="#0f1422"
        stroke="#2a3550" stroke-width="0.5"/>
  <g style="animation: sweepIn 1.4s cubic-bezier(0.2,0.1,0.3,1) 0.5s both">
    <rect x="111" y="141" width="666" height="20" rx="2"
          fill="url(#segGenuine)"/>
    <rect x="111" y="141" width="666" height="20" rx="2"
          fill="url(#barSheen)"/>
  </g>

  <text x="24" y="210" font-family="Georgia, serif" font-size="11.5"
        fill="#8ea5c0" font-style="italic">
    A formalization is complete when every sorry is honestly closed. Each session removes a few.
  </text>


  <g transform="translate(860, 48) scale(0.75)" opacity="0" style="animation: fadeInA 0.8s 1s forwards">
    <ellipse cx="0" cy="0" rx="13" ry="16" fill="#7a8aa0" opacity="0.7"/>
    <ellipse cx="0" cy="-2" rx="10" ry="12" fill="#92a3b8" opacity="0.55"/>
    <circle cx="0" cy="-13" r="10" fill="#7a8aa0" opacity="0.85"/>
    <circle cx="0" cy="-13" r="8"  fill="#92a3b8" opacity="0.7"/>
    <path d="M -7,-21 L -5,-25 L -3,-21" fill="#4e5668" opacity="0.85"/>
    <path d="M  7,-21 L  5,-25 L  3,-21" fill="#4e5668" opacity="0.85"/>
    <circle cx="-3.5" cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="3.5"  cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="-3.5" cy="-14" r="1.6" fill="#0a0e18"/>
    <circle cx="3.5"  cy="-14" r="1.6" fill="#0a0e18"/>
    <path d="M -1.5,-11 L 1.5,-11 L 0,-8 Z" fill="#c89040"/>
  </g>

</svg>`,
};


// Full HTML page served at /teaching — stacked 6-widget modal-style view
// with the dashboard's dark theme. The page header is present; the modal
// below fills the remaining viewport. Non-interactive (no clicks into SVGs).
export const TEACHING_HTML = `<!doctype html>
<html lang="en"><head><meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>Teaching graphics — six session-character variants · PhysProof</title>
<style>
  :root { --bg:#06080f; --bg2:#030509; --panel:#0e1220; --edge:#1e2438;
          --text:#d7e3f2; --text2:#9eb1ca; --dim:#7a88a0; --accent:#71e1f7; --warm:#ffd070; }
  * { box-sizing: border-box; }
  html,body { margin:0; padding:0; height:100%; background:#000; color:var(--text);
    font-family:-apple-system,BlinkMacSystemFont,Inter,sans-serif; overflow:hidden; }
  .page { position:absolute; inset:0;
    background:linear-gradient(180deg,var(--bg) 0%, var(--bg2) 100%);
    display:flex; flex-direction:column; }
  header { flex-shrink:0; padding:18px 32px 14px; display:flex;
    align-items:baseline; justify-content:space-between; gap:20px;
    border-bottom:1px solid var(--edge);
    background:rgba(6,8,15,0.9); position:relative; z-index:200; }
  header h1 { margin:0; font-size:17px; font-weight:500; letter-spacing:0.4px; }
  header .sub { color:var(--dim); font-size:12px; line-height:1.5; text-align:right; }
  header .brand { font-family:ui-monospace,"SF Mono",Menlo,monospace;
    color:var(--accent); font-size:10px; letter-spacing:2px;
    display:block; margin-bottom:3px; }
  .modal-backdrop { position:absolute; top:68px; left:0; right:0; bottom:0;
    background:rgba(2,3,8,0.6); z-index:100;
    display:flex; align-items:stretch; justify-content:center; padding:20px; }
  .modal { width:100%; height:100%; max-width:1120px; background:var(--panel);
    border:1px solid var(--edge); border-radius:14px;
    box-shadow:0 24px 64px rgba(0,0,0,0.55); display:flex; flex-direction:column; overflow:hidden; }
  .modal-head { flex-shrink:0; padding:16px 24px 14px; border-bottom:1px solid var(--edge);
    display:flex; align-items:baseline; gap:14px; }
  .modal-head .kicker { font-family:ui-monospace,"SF Mono",Menlo,monospace;
    font-size:10.5px; color:var(--accent); letter-spacing:1.8px;
    padding:3px 9px; border:1px solid var(--edge); border-radius:3px; }
  .modal-head h2 { margin:0; font-size:17px; font-weight:500; }
  .modal-head .desc { color:var(--dim); font-size:12px; margin-left:auto;
    text-align:right; max-width:420px; line-height:1.5; }
  .modal-body { flex:1 1 auto; overflow-y:auto; overflow-x:hidden;
    padding:22px 24px 28px; background:radial-gradient(ellipse at 50% 0%,rgba(30,40,60,0.25),transparent 60%),#060910; }
  .widget { margin-bottom:22px; display:flex; flex-direction:column; gap:6px; }
  .widget:last-child { margin-bottom:4px; }
  .widget + .widget { padding-top:22px; border-top:1px solid var(--edge); }
  .widget.highlight { outline:2px solid var(--accent); outline-offset:4px; border-radius:10px; }
  .widget .caption { display:flex; align-items:baseline; gap:10px;
    font-family:ui-monospace,"SF Mono",Menlo,monospace; font-size:10.5px; padding:0 2px; }
  .widget .caption .tag { color:var(--accent); letter-spacing:1.6px;
    padding:2px 7px; border:1px solid var(--edge); border-radius:3px; }
  .widget.highlight .caption .tag { background:rgba(113,225,247,0.12); color:var(--accent); }
  .widget .caption .tname { color:var(--text); font-family:Georgia,serif;
    font-size:13.5px; font-style:italic; letter-spacing:0.2px; }
  .widget .caption .note { color:var(--dim); font-size:11px; margin-left:auto;
    font-family:ui-monospace,"SF Mono",Menlo,monospace; }
  .svg-frame { border-radius:8px; overflow:hidden; border:1px solid var(--edge);
    background:#000; box-shadow:0 4px 18px rgba(0,0,0,0.4); }
  .svg-frame svg { display:block; width:100%; height:auto; aspect-ratio:3/1; }
  .widget .detail { color:var(--text2); font-size:12.5px; line-height:1.55;
    padding:2px 2px 0; max-width:960px; }
  .widget .detail em { color:var(--text); font-style:italic; }
  .widget .detail code { font-family:ui-monospace,"SF Mono",Menlo,monospace;
    font-size:11.5px; background:rgba(120,180,220,0.08); color:var(--accent);
    padding:1px 5px; border-radius:3px; }
  .modal-foot { flex-shrink:0; padding:10px 24px; border-top:1px solid var(--edge);
    display:flex; justify-content:space-between; align-items:center;
    font-family:ui-monospace,"SF Mono",Menlo,monospace; font-size:10.5px;
    color:var(--dim); letter-spacing:0.5px; }
  .modal-foot a { color:var(--accent); text-decoration:none; border-bottom:1px dotted rgba(113,225,247,0.35); }
  .jump-rail { position:fixed; top:130px; right:24px; display:flex; flex-direction:column;
    gap:8px; z-index:150; }
  .jump-rail a { display:block; padding:4px 10px; background:rgba(14,18,32,0.9);
    border:1px solid var(--edge); border-radius:12px; color:var(--text2);
    font-family:ui-monospace,"SF Mono",Menlo,monospace; font-size:9.5px;
    letter-spacing:1.4px; text-decoration:none; text-align:center;
    transition:color .15s, border-color .15s; }
  .jump-rail a:hover { color:var(--accent); border-color:var(--accent); }
  @media (max-width:1280px) { .jump-rail { display:none; } }
</style></head>
<body><div class="page">
<header>
  <div><span class="brand">PHYSPROOF · TEACHING GRAPHICS</span>
  <h1>Six session-character variants</h1></div>
  <div class="sub">One graphic per session, auto-picked from what happened.<br>
  900×300 · non-interactive · educational at undergrad level.</div>
</header>
<div class="modal-backdrop"><div class="modal">
<div class="modal-head">
  <span class="kicker">SIX VARIANTS</span>
  <h2>Teaching SVG library</h2>
  <div class="desc">Every session journal gets one 900×300 header graphic, chosen automatically from the session's character. Scroll to browse all six.</div>
</div>
<div class="modal-body" id="modal-body">
  <section class="widget" id="w-audit" data-kind="audit">
    <div class="caption"><span class="tag">AUDIT</span>
      <span class="tname">The Honest Count</span>
      <span class="note">trigger: detectors run · cheats found</span></div>
    <div class="svg-frame" id="f-audit"></div>
    <p class="detail">Two stacked bars compare <em>HEADLINE</em> (what the token scanner sees) with <em>HONEST</em> (what the structural audit finds after stripping conditional-form, axiom-discharged, and vacuous proofs). The delta — <code>−33 cheats</code> for session 247 — is the story. Four legend boxes each show a real Lean snippet of that cheat pattern.</p>
  </section>
  <section class="widget" id="w-proved" data-kind="proved">
    <div class="caption"><span class="tag">PROVED</span>
      <span class="tname">+ N theorems proved</span>
      <span class="note">trigger: proved ≥ 1</span></div>
    <div class="svg-frame" id="f-proved"></div>
    <p class="detail">Each theorem appears as a green node on a dashed timeline; the row becomes part of the permanent proof graph. The undergraduate idea: <em>a proved theorem survives every /clear</em> — the one kind of memory this system has that can't be lost.</p>
  </section>
  <section class="widget" id="w-scaffolding" data-kind="scaffolding">
    <div class="caption"><span class="tag">SCAFFOLDING</span>
      <span class="tname">+ N new modules</span>
      <span class="note">trigger: files_new ≥ 3</span></div>
    <div class="svg-frame" id="f-scaffolding"></div>
    <p class="detail">Isometric blocks stack up, one per new module. Undergraduate idea: infrastructure pays off later — you can't prove a theorem about a concept you haven't named.</p>
  </section>
  <section class="widget" id="w-stuck" data-kind="stuck">
    <div class="caption"><span class="tag">STUCK</span>
      <span class="tname">Stuck, honestly.</span>
      <span class="note">trigger: proved == 0 · stuck_count &gt; 0</span></div>
    <div class="svg-frame" id="f-stuck"></div>
    <p class="detail">Five-rung attempt ladder with each failed strategy visibly crossed. Honesty about dead ends is knowledge. A session that produced nothing but five detailed failure reports has still narrowed the search.</p>
  </section>
  <section class="widget" id="w-debugging" data-kind="debugging">
    <div class="caption"><span class="tag">DEBUGGING</span>
      <span class="tname">Bug → fix</span>
      <span class="note">trigger: fix/bug mention · regression closed</span></div>
    <div class="svg-frame" id="f-debugging"></div>
    <p class="detail">Before/after boxes side by side; the red box shows the silent failure, the green box shows the guard. A bug's real cost is measured in the sessions it ran silently before anyone noticed.</p>
  </section>
  <section class="widget" id="w-generic" data-kind="generic">
    <div class="caption"><span class="tag">GENERIC</span>
      <span class="tname">State of the library</span>
      <span class="note">trigger: fallback</span></div>
    <div class="svg-frame" id="f-generic"></div>
    <p class="detail">Clean progress bar — genuine proofs vs. open sorrys. A formalization is complete when every sorry is honestly closed. Each session removes a few.</p>
  </section>
</div>
<div class="modal-foot">
  <div>6 widgets · stacked scroll · <a href="/live">back to live</a></div>
  <div>generated by <code>scripts/generate-teaching-svg.py</code></div>
</div>
</div></div>
<nav class="jump-rail" aria-label="Jump to widget">
  <a href="#w-audit">AUDIT</a><a href="#w-proved">PROVED</a>
  <a href="#w-scaffolding">SCAFFOLD</a><a href="#w-stuck">STUCK</a>
  <a href="#w-debugging">DEBUG</a><a href="#w-generic">GENERIC</a>
</nav>
</div>
<script>
  // Load SVGs inline from /teaching/svg/KIND endpoint
  var kinds = ['audit','proved','scaffolding','stuck','debugging','generic'];
  Promise.all(kinds.map(function(k){
    return fetch('/teaching/svg/' + k).then(function(r){ return r.text(); })
      .then(function(s){ var el = document.getElementById('f-' + k); if (el) el.innerHTML = s; });
  }));
  // Highlight active widget from URL hash (e.g. #audit)
  var hash = location.hash.replace('#','').replace('w-','');
  if (hash && kinds.indexOf(hash) >= 0) {
    var active = document.getElementById('w-' + hash);
    if (active) {
      active.classList.add('highlight');
      setTimeout(function(){ active.scrollIntoView({behavior:'smooth',block:'start'}); }, 200);
    }
  }
  // Keyboard 1-6 to jump
  window.addEventListener('keydown', function(e){
    var n = parseInt(e.key, 10);
    if (n >= 1 && n <= 6) {
      document.getElementById('w-' + kinds[n - 1]).scrollIntoView({behavior:'smooth',block:'start'});
      e.preventDefault();
    }
  });
</script>
</body></html>`;
