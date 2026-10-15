export var MASCOT_SVG = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="200 250 400 270">
  <defs>
    <style>
      :root, svg { background: transparent; }
    </style>
    <style>
      @keyframes umbrellaWobble {
        0%, 100% { transform: rotate(0deg); }
        25% { transform: rotate(1.2deg); }
        50% { transform: rotate(-0.4deg); }
        75% { transform: rotate(0.8deg); }
      }
      @keyframes tailWave {
        0%, 100% { transform: rotate(0deg); }
        25% { transform: rotate(-8deg); }
        50% { transform: rotate(4deg); }
        75% { transform: rotate(-5deg); }
      }
      @keyframes breathe {
        0%, 100% { transform: scaleY(1); }
        50% { transform: scaleY(1.015); }
      }
      @keyframes earTwitch {
        0%, 85%, 100% { transform: rotate(0deg); }
        90% { transform: rotate(-8deg); }
        95% { transform: rotate(2deg); }
      }
      @keyframes eyeBlink {
        0%, 92%, 100% { transform: scaleY(1); }
        96% { transform: scaleY(0.1); }
      }
      @keyframes whiskerTwitch {
        0%, 80%, 100% { transform: rotate(0deg); }
        85% { transform: rotate(3deg); }
        90% { transform: rotate(-2deg); }
      }
      @keyframes fringeFlutter {
        0%, 100% { transform: translateY(0); }
        30% { transform: translateY(1.5px); }
        60% { transform: translateY(-0.5px); }
      }
      .umbrella-group {
        animation: umbrellaWobble 5s ease-in-out infinite;
        transform-origin: 380px 510px;
      }
      .tail {
        animation: tailWave 2.8s ease-in-out infinite;
        transform-origin: 462px 432px;
      }
      .fox-body {
        animation: breathe 4s ease-in-out infinite;
        transform-origin: 400px 450px;
      }
      .ear-left {
        animation: earTwitch 6s ease-in-out infinite;
        transform-origin: 355px 345px;
      }
      .ear-right {
        animation: earTwitch 6s ease-in-out infinite 3s;
        transform-origin: 395px 342px;
      }
      .eye-blink {
        animation: eyeBlink 5s ease-in-out infinite;
        transform-origin: 363px 367px;
      }
      .eye-blink-r {
        animation: eyeBlink 5s ease-in-out infinite;
        transform-origin: 387px 365px;
      }
      .whiskers-left {
        animation: whiskerTwitch 5s ease-in-out infinite;
        transform-origin: 365px 385px;
      }
      .whiskers-right {
        animation: whiskerTwitch 5s ease-in-out infinite 1s;
        transform-origin: 395px 385px;
      }
      .fringe {
        animation: fringeFlutter 3s ease-in-out infinite;
      }
    </style>

    <radialGradient id="foxFur" cx="40%" cy="35%" r="65%">
      <stop offset="0%" stop-color="#B0B0B8"/>
      <stop offset="40%" stop-color="#9898A0"/>
      <stop offset="75%" stop-color="#787880"/>
      <stop offset="100%" stop-color="#585860"/>
    </radialGradient>

    <radialGradient id="foxChest" cx="45%" cy="25%" r="70%">
      <stop offset="0%" stop-color="#FAF5ED"/>
      <stop offset="50%" stop-color="#F0EBE0"/>
      <stop offset="100%" stop-color="#E0D8C8"/>
    </radialGradient>

    <radialGradient id="headGrad" cx="45%" cy="38%" r="60%">
      <stop offset="0%" stop-color="#A8A8B0"/>
      <stop offset="60%" stop-color="#909098"/>
      <stop offset="100%" stop-color="#707078"/>
    </radialGradient>

    <linearGradient id="legGrad" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#6A6A72"/>
      <stop offset="50%" stop-color="#585860"/>
      <stop offset="100%" stop-color="#484850"/>
    </linearGradient>

    <linearGradient id="polewood" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#7A5C10"/>
      <stop offset="35%" stop-color="#A07818"/>
      <stop offset="65%" stop-color="#B8901E"/>
      <stop offset="100%" stop-color="#8A6812"/>
    </linearGradient>

    <filter id="softShadow" x="-20%" y="-20%" width="140%" height="140%">
      <feGaussianBlur in="SourceAlpha" stdDeviation="3"/>
      <feOffset dx="2" dy="4"/>
      <feComponentTransfer>
        <feFuncA type="linear" slope="0.12"/>
      </feComponentTransfer>
      <feMerge>
        <feMergeNode/>
        <feMergeNode in="SourceGraphic"/>
      </feMerge>
    </filter>

    <clipPath id="domeClip">
      <path d="M210,330 C220,185 340,160 380,160 C420,160 540,185 550,330 Z"/>
    </clipPath>
  </defs>

  <!-- ====== UMBRELLA (behind fox, scaled to 65%) ====== -->
  <g transform="translate(380,486) scale(0.65) translate(-380,-510)" opacity="0.9">
    <ellipse cx="365" cy="510" rx="130" ry="14" fill="#000" opacity="0.05"/>

    <g transform="rotate(-7, 380, 510)">
      <g class="umbrella-group" filter="url(#softShadow)">
        <rect x="376" y="163" width="8" height="350" rx="3" fill="url(#polewood)"/>
        <line x1="381" y1="168" x2="381" y2="510" stroke="#C8A030" stroke-width="1" opacity="0.3" stroke-linecap="round"/>

        <path d="M210,330 C220,185 340,160 380,160 C420,160 540,185 550,330 Z" fill="#FFD700"/>

        <g clip-path="url(#domeClip)">
          <path d="M380,160 Q282,187 221,414 L281,443 Q322,178 380,160 Z" fill="#fff" opacity="0.18"/>
          <path d="M380,160 Q350,178 346,458 L414,458 Q410,178 380,160 Z" fill="#fff" opacity="0.18"/>
          <path d="M380,160 Q438,178 479,443 L539,414 Q478,187 380,160 Z" fill="#fff" opacity="0.18"/>
        </g>

        <path d="M210,330 C220,185 340,160 380,160 C420,160 540,185 550,330" fill="none" stroke="#B89500" stroke-width="4" opacity="0.2"/>
        <path d="M210,330 C220,185 340,160 380,160 C420,160 540,185 550,330" fill="none" stroke="#C8A000" stroke-width="2"/>

        <g clip-path="url(#domeClip)" fill="none" stroke="#C4A000" stroke-width="1.2" opacity="0.4">
          <path d="M380,160 Q248,190 168,372"/>
          <path d="M380,160 Q282,187 221,414"/>
          <path d="M380,160 Q322,178 281,443"/>
          <path d="M380,160 Q350,178 346,458"/>
          <path d="M380,160 Q410,178 414,458"/>
          <path d="M380,160 Q438,178 479,443"/>
          <path d="M380,160 Q478,187 539,414"/>
          <path d="M380,160 Q512,190 592,372"/>
        </g>

        <path d="M210,330 Q220,285 232,240 Q260,200 285,186 Q330,168 380,160 Q430,168 475,186 Q500,200 528,240 Q540,285 550,330" fill="none" stroke="#C8A000" stroke-width="1.5" opacity="0.4"/>

        <g class="fringe">
          <polygon points="207,330 210,343 213,330" fill="#C8A000" opacity="0.45"/>
          <polygon points="229,240 232,253 235,240" fill="#C8A000" opacity="0.45"/>
          <polygon points="282,186 285,199 288,186" fill="#C8A000" opacity="0.45"/>
          <polygon points="347,165 350,178 353,165" fill="#C8A000" opacity="0.45"/>
          <polygon points="407,165 410,178 413,165" fill="#C8A000" opacity="0.45"/>
          <polygon points="472,186 475,199 478,186" fill="#C8A000" opacity="0.45"/>
          <polygon points="525,240 528,253 531,240" fill="#C8A000" opacity="0.45"/>
          <polygon points="547,330 550,343 553,330" fill="#C8A000" opacity="0.45"/>
        </g>

        <ellipse cx="380" cy="163" rx="8" ry="3" fill="#9A7418"/>
        <circle cx="380" cy="156" r="6" fill="#C8A000"/>
        <circle cx="380" cy="156" r="4" fill="#FFE040"/>
        <path d="M377,508 L380,520 L383,508" fill="#7A5C10"/>
      </g>
    </g>
  </g>

  <!-- ====== FOX-HEDGEHOG (in front of umbrella) ====== -->
  <ellipse cx="400" cy="500" rx="80" ry="8" fill="#000" opacity="0.08"/>

  <g filter="url(#softShadow)">

    <!-- Fox tail (extra bushy, curling up, waving) -->
    <g class="tail">
      <!-- Outermost wispy fluff -->
      <path d="M452,446 Q472,440 496,426 Q530,404 546,366 Q556,335 550,320 Q540,312 520,326 Q506,342 500,366 Q490,400 475,420 Q458,438 447,442Z" fill="#606068" opacity="0.3"/>
      <!-- Outer fluff -->
      <path d="M454,444 Q474,436 498,422 Q530,398 544,362 Q554,334 548,322 Q538,316 522,328 Q510,344 504,366 Q494,398 480,418 Q462,434 451,439Z" fill="#707078" opacity="0.45"/>
      <!-- Main tail shape -->
      <path d="M458,440 Q482,428 506,410 Q532,386 542,354 Q548,332 538,328 Q526,332 518,352 Q510,376 498,396 Q484,416 466,430 Q458,436 456,438Z" fill="#808088"/>
      <!-- Mid highlight -->
      <path d="M462,436 Q484,426 504,408 Q524,386 534,358 Q538,342 530,342 Q522,350 516,368 Q506,390 492,408 Q478,424 464,432Z" fill="#909098" opacity="0.7"/>
      <!-- Inner light fur -->
      <path d="M466,432 Q482,424 498,408 Q516,388 524,366 Q528,352 522,352 Q516,360 510,376 Q500,398 488,412 Q476,422 468,428Z" fill="#A0A0A8" opacity="0.5"/>
      <!-- Fluffy edge tufts (more of them) -->
      <path d="M452,440 Q447,436 450,429 Q455,433 452,440Z" fill="#808088" opacity="0.4"/>
      <path d="M458,436 Q453,430 456,424 Q460,429 458,436Z" fill="#909098" opacity="0.35"/>
      <path d="M485,422 Q490,413 496,417 Q492,424 485,422Z" fill="#909098" opacity="0.3"/>
      <path d="M495,414 Q501,406 505,411 Q500,418 495,414Z" fill="#808088" opacity="0.3"/>
      <path d="M508,396 Q514,387 518,393 Q513,400 508,396Z" fill="#909098" opacity="0.3"/>
      <path d="M518,380 Q524,370 528,377 Q523,384 518,380Z" fill="#808088" opacity="0.25"/>
      <path d="M528,362 Q534,352 538,359 Q533,366 528,362Z" fill="#909098" opacity="0.25"/>
      <path d="M534,348 Q540,338 543,346 Q538,353 534,348Z" fill="#808088" opacity="0.2"/>
      <!-- White tip (bigger) -->
      <path d="M535,335 Q548,320 544,335 Q542,350 532,360 Q524,354 528,342 Q532,328 535,335Z" fill="#F0EBE0"/>
      <path d="M540,328 Q546,322 544,332 Q540,338 540,328Z" fill="#FDFAF0" opacity="0.7"/>
      <path d="M536,334 Q538,328 536,336" fill="none" stroke="#E8E0D0" stroke-width="0.5" opacity="0.3"/>
    </g>

    <!-- Back legs (short, sturdy) -->
    <path d="M440,462 L442,490 L452,490 L450,462Z" fill="url(#legGrad)"/>
    <path d="M444,462 L445,488 L449,488 L448,462Z" fill="#6A6A72" opacity="0.3"/>
    <ellipse cx="447" cy="491" rx="7.5" ry="4" fill="#383840"/>
    <ellipse cx="447" cy="491" rx="6" ry="3" fill="#303038"/>
    <!-- Toe lines -->
    <line x1="444" y1="491" x2="444" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
    <line x1="447" y1="491" x2="447" y2="495" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
    <line x1="450" y1="491" x2="450" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>

    <!-- Body — elongated, detailed -->
    <g class="fox-body">
      <!-- Main body (elongated) -->
      <ellipse cx="410" cy="440" rx="78" ry="38" fill="url(#foxFur)"/>
      <!-- Top-light highlight -->
      <ellipse cx="405" cy="430" rx="65" ry="25" fill="#A8A8B0" opacity="0.2"/>
      <!-- Underside shadow -->
      <ellipse cx="410" cy="460" rx="70" ry="18" fill="#505058" opacity="0.15"/>
      <!-- Fur texture layers -->
      <ellipse cx="415" cy="436" rx="68" ry="30" fill="#888890" opacity="0.25"/>
      <!-- Spiny back texture overlay -->
      <ellipse cx="425" cy="425" rx="55" ry="22" fill="#6E6E76" opacity="0.2"/>
      <!-- Back ridge line -->
      <path d="M345,440 Q380,418 420,416 Q460,418 480,428" fill="none" stroke="#686870" stroke-width="1" opacity="0.2"/>
      <!-- Haunch definition -->
      <path d="M445,430 Q465,425 472,440 Q470,456 452,460 Q442,454 445,430Z" fill="#6E6E76" opacity="0.25"/>
      <path d="M450,435 Q462,432 465,442 Q463,452 455,455Z" fill="#808088" opacity="0.15"/>
      <!-- Shoulder definition -->
      <path d="M365,432 Q352,427 348,442 Q350,456 368,458 Q378,450 365,432Z" fill="#6E6E76" opacity="0.25"/>
      <path d="M360,436 Q354,434 352,442 Q354,450 362,452Z" fill="#808088" opacity="0.15"/>
      <!-- Lighter belly/chest -->
      <ellipse cx="390" cy="455" rx="42" ry="24" fill="url(#foxChest)" opacity="0.85"/>
      <!-- Belly fur detail -->
      <ellipse cx="390" cy="458" rx="30" ry="16" fill="#F0EBE0" opacity="0.25"/>
      <!-- Belly fur strokes -->
      <path d="M375,450 Q378,455 375,460" fill="none" stroke="#E0D8C8" stroke-width="0.5" opacity="0.3"/>
      <path d="M382,448 Q385,454 382,460" fill="none" stroke="#E0D8C8" stroke-width="0.5" opacity="0.3"/>
      <path d="M390,447 Q392,453 390,459" fill="none" stroke="#E0D8C8" stroke-width="0.5" opacity="0.3"/>
      <path d="M398,448 Q400,454 398,460" fill="none" stroke="#E0D8C8" stroke-width="0.5" opacity="0.3"/>
      <path d="M405,450 Q407,455 405,461" fill="none" stroke="#E0D8C8" stroke-width="0.5" opacity="0.3"/>
      <!-- Front legs -->
      <rect x="358" y="462" width="11" height="30" rx="4" fill="url(#legGrad)"/>
      <rect x="361" y="462" width="5" height="28" rx="2" fill="#6E6E76" opacity="0.2"/>
      <rect x="376" y="464" width="11" height="28" rx="4" fill="url(#legGrad)"/>
      <rect x="379" y="464" width="5" height="26" rx="2" fill="#6E6E76" opacity="0.2"/>
      <!-- Front paws -->
      <ellipse cx="364" cy="491" rx="7.5" ry="4" fill="#383840"/>
      <ellipse cx="364" cy="491" rx="6" ry="3" fill="#303038"/>
      <line x1="361" y1="491" x2="361" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <line x1="364" y1="491" x2="364" y2="495" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <line x1="367" y1="491" x2="367" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <ellipse cx="382" cy="491" rx="7.5" ry="4" fill="#383840"/>
      <ellipse cx="382" cy="491" rx="6" ry="3" fill="#303038"/>
      <line x1="379" y1="491" x2="379" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <line x1="382" y1="491" x2="382" y2="495" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <line x1="385" y1="491" x2="385" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <!-- Back leg (front-facing) -->
      <path d="M432,462 L430,490 L440,490 L438,462Z" fill="url(#legGrad)"/>
      <path d="M434,462 L433,488 L437,488 L436,462Z" fill="#6E6E76" opacity="0.2"/>
      <ellipse cx="435" cy="491" rx="7.5" ry="4" fill="#383840"/>
      <ellipse cx="435" cy="491" rx="6" ry="3" fill="#303038"/>
      <line x1="432" y1="491" x2="432" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <line x1="435" y1="491" x2="435" y2="495" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
      <line x1="438" y1="491" x2="438" y2="494" stroke="#252530" stroke-width="0.5" opacity="0.4"/>
    </g>

    <!-- Quills (randomized natural spacing and directions) -->
    <g transform="translate(0,17)">
      <!-- Top ridge -->
      <path d="M366,400 L361,378 L372,399" fill="#5E5E66" stroke="#58585F" stroke-width="0.4"/>
      <path d="M373,401 L369,377 L380,401" fill="#646468" stroke="#505058" stroke-width="0.33"/>
      <path d="M379,399 L377,375 L385,400" fill="#6E6E74" stroke="#58585F" stroke-width="0.41"/>
      <path d="M386,400 L387,372 L394,400" fill="#6A6A70" stroke="#505058" stroke-width="0.36"/>
      <path d="M395,399 L395,376 L402,400" fill="#5E5E66" stroke="#505058" stroke-width="0.38"/>
      <path d="M402,401 L405,375 L409,401" fill="#5E5E66" stroke="#60606A" stroke-width="0.48"/>
      <path d="M410,402 L414,373 L418,402" fill="#727278" stroke="#505058" stroke-width="0.37"/>
      <path d="M417,401 L423,376 L425,401" fill="#727278" stroke="#505058" stroke-width="0.41"/>
      <path d="M426,401 L432,372 L432,401" fill="#6E6E74" stroke="#58585F" stroke-width="0.49"/>
      <path d="M434,400 L443,377 L441,399" fill="#626268" stroke="#58585F" stroke-width="0.41"/>
      <path d="M443,400 L450,375 L449,400" fill="#727278" stroke="#58585F" stroke-width="0.32"/>
      <path d="M449,402 L459,378 L457,401" fill="#5E5E66" stroke="#60606A" stroke-width="0.45"/>
      <path d="M457,401 L468,375 L464,401" fill="#727278" stroke="#58585F" stroke-width="0.42"/>
      <path d="M465,399 L476,370 L471,399" fill="#686870" stroke="#60606A" stroke-width="0.42"/>
      <!-- Row 2 -->
      <path d="M369,404 L365,381 L376,404" fill="#686870" stroke="#58585F" stroke-width="0.31"/>
      <path d="M374,405 L371,378 L381,404" fill="#626268" stroke="#60606A" stroke-width="0.32"/>
      <path d="M382,405 L380,380 L388,405" fill="#5E5E66" stroke="#505058" stroke-width="0.3"/>
      <path d="M388,405 L388,380 L396,405" fill="#5E5E66" stroke="#58585F" stroke-width="0.42"/>
      <path d="M395,405 L395,383 L401,405" fill="#727278" stroke="#58585F" stroke-width="0.44"/>
      <path d="M401,405 L403,385 L409,405" fill="#5E5E66" stroke="#60606A" stroke-width="0.44"/>
      <path d="M406,405 L409,384 L414,405" fill="#6A6A70" stroke="#60606A" stroke-width="0.34"/>
      <path d="M412,407 L416,380 L420,407" fill="#686870" stroke="#60606A" stroke-width="0.3"/>
      <path d="M418,407 L422,384 L426,407" fill="#686870" stroke="#505058" stroke-width="0.34"/>
      <path d="M426,406 L433,384 L433,407" fill="#686870" stroke="#505058" stroke-width="0.33"/>
      <path d="M432,404 L441,381 L439,404" fill="#6E6E74" stroke="#58585F" stroke-width="0.31"/>
      <path d="M439,404 L447,379 L447,404" fill="#727278" stroke="#60606A" stroke-width="0.33"/>
      <path d="M445,407 L456,379 L453,407" fill="#626268" stroke="#60606A" stroke-width="0.46"/>
      <path d="M454,406 L465,381 L459,407" fill="#5E5E66" stroke="#58585F" stroke-width="0.3"/>
      <path d="M458,407 L470,386 L467,407" fill="#6A6A70" stroke="#505058" stroke-width="0.34"/>
      <!-- Row 3 -->
      <path d="M374,412 L371,393 L380,412" fill="#646468" stroke="#58585F" stroke-width="0.44"/>
      <path d="M381,413 L380,391 L387,413" fill="#646468" stroke="#60606A" stroke-width="0.47"/>
      <path d="M386,412 L385,393 L392,412" fill="#5E5E66" stroke="#60606A" stroke-width="0.41"/>
      <path d="M393,412 L394,390 L399,412" fill="#626268" stroke="#60606A" stroke-width="0.33"/>
      <path d="M399,412 L401,393 L405,411" fill="#5E5E66" stroke="#505058" stroke-width="0.42"/>
      <path d="M404,413 L407,393 L411,413" fill="#626268" stroke="#58585F" stroke-width="0.46"/>
      <path d="M411,412 L414,392 L417,412" fill="#727278" stroke="#60606A" stroke-width="0.36"/>
      <path d="M416,414 L421,396 L423,413" fill="#626268" stroke="#58585F" stroke-width="0.47"/>
      <path d="M423,412 L429,391 L430,411" fill="#5E5E66" stroke="#58585F" stroke-width="0.38"/>
      <path d="M430,412 L436,392 L435,412" fill="#6A6A70" stroke="#60606A" stroke-width="0.38"/>
      <path d="M435,413 L443,394 L441,413" fill="#5E5E66" stroke="#505058" stroke-width="0.39"/>
      <path d="M439,412 L447,393 L446,412" fill="#727278" stroke="#60606A" stroke-width="0.31"/>
      <path d="M445,411 L454,393 L451,411" fill="#626268" stroke="#505058" stroke-width="0.35"/>
      <path d="M452,414 L461,397 L458,414" fill="#5E5E66" stroke="#58585F" stroke-width="0.42"/>
      <path d="M457,414 L468,393 L463,414" fill="#626268" stroke="#58585F" stroke-width="0.49"/>
      <!-- Row 4 -->
      <path d="M380,420 L377,405 L384,420" fill="#6A6A70" stroke="#60606A" stroke-width="0.45"/>
      <path d="M385,420 L383,403 L389,420" fill="#626268" stroke="#505058" stroke-width="0.46"/>
      <path d="M391,420 L391,401 L397,420" fill="#727278" stroke="#505058" stroke-width="0.39"/>
      <path d="M396,419 L398,401 L402,419" fill="#646468" stroke="#58585F" stroke-width="0.4"/>
      <path d="M403,419 L403,403 L408,419" fill="#5E5E66" stroke="#60606A" stroke-width="0.38"/>
      <path d="M408,420 L411,403 L414,420" fill="#646468" stroke="#505058" stroke-width="0.41"/>
      <path d="M414,419 L418,399 L421,419" fill="#626268" stroke="#60606A" stroke-width="0.34"/>
      <path d="M420,420 L425,403 L426,420" fill="#6A6A70" stroke="#60606A" stroke-width="0.41"/>
      <path d="M426,420 L430,402 L432,420" fill="#6E6E74" stroke="#505058" stroke-width="0.34"/>
      <path d="M432,420 L437,400 L437,420" fill="#646468" stroke="#58585F" stroke-width="0.5"/>
      <path d="M436,420 L443,402 L442,421" fill="#646468" stroke="#60606A" stroke-width="0.42"/>
      <path d="M441,418 L449,402 L448,418" fill="#6E6E74" stroke="#60606A" stroke-width="0.42"/>
      <path d="M448,420 L457,405 L454,420" fill="#5E5E66" stroke="#505058" stroke-width="0.32"/>
      <path d="M454,419 L462,405 L459,419" fill="#6E6E74" stroke="#60606A" stroke-width="0.36"/>
      <!-- Row 5 -->
      <path d="M386,425 L383,413 L391,425" fill="#686870" stroke="#60606A" stroke-width="0.42"/>
      <path d="M391,425 L391,408 L397,426" fill="#6E6E74" stroke="#60606A" stroke-width="0.46"/>
      <path d="M396,425 L395,409 L401,425" fill="#626268" stroke="#60606A" stroke-width="0.31"/>
      <path d="M403,426 L405,413 L408,425" fill="#727278" stroke="#505058" stroke-width="0.42"/>
      <path d="M409,424 L409,409 L413,425" fill="#626268" stroke="#58585F" stroke-width="0.44"/>
      <path d="M415,424 L418,410 L420,425" fill="#646468" stroke="#60606A" stroke-width="0.44"/>
      <path d="M420,425 L423,409 L425,425" fill="#626268" stroke="#505058" stroke-width="0.37"/>
      <path d="M427,426 L432,412 L431,426" fill="#646468" stroke="#60606A" stroke-width="0.45"/>
      <path d="M432,426 L438,409 L438,426" fill="#626268" stroke="#505058" stroke-width="0.38"/>
      <path d="M438,426 L444,409 L444,425" fill="#727278" stroke="#505058" stroke-width="0.3"/>
      <path d="M444,424 L454,407 L450,424" fill="#686870" stroke="#60606A" stroke-width="0.38"/>
      <path d="M450,426 L458,408 L456,426" fill="#6E6E74" stroke="#58585F" stroke-width="0.45"/>
      <!-- Row 6 -->
      <path d="M392,432 L389,420 L396,432" fill="#6E6E74" stroke="#60606A" stroke-width="0.44"/>
      <path d="M399,432 L399,421 L403,432" fill="#686870" stroke="#58585F" stroke-width="0.48"/>
      <path d="M404,432 L407,422 L410,432" fill="#646468" stroke="#58585F" stroke-width="0.5"/>
      <path d="M411,432 L412,422 L416,432" fill="#626268" stroke="#60606A" stroke-width="0.46"/>
      <path d="M418,432 L423,420 L423,432" fill="#646468" stroke="#60606A" stroke-width="0.45"/>
      <path d="M426,432 L431,417 L429,431" fill="#646468" stroke="#505058" stroke-width="0.45"/>
      <path d="M433,433 L439,424 L437,433" fill="#626268" stroke="#505058" stroke-width="0.45"/>
      <path d="M438,432 L447,422 L444,432" fill="#646468" stroke="#58585F" stroke-width="0.46"/>
      <path d="M445,432 L453,420 L450,432" fill="#6A6A70" stroke="#60606A" stroke-width="0.48"/>
      <path d="M450,431 L460,419 L454,432" fill="#646468" stroke="#505058" stroke-width="0.32"/>
      <!-- Row 7 -->
      <path d="M398,437 L399,427 L402,437" fill="#686870" stroke="#58585F" stroke-width="0.47"/>
      <path d="M404,438 L404,424 L408,437" fill="#686870" stroke="#505058" stroke-width="0.31"/>
      <path d="M411,437 L412,424 L417,438" fill="#5E5E66" stroke="#60606A" stroke-width="0.34"/>
      <path d="M418,437 L420,427 L422,438" fill="#5E5E66" stroke="#60606A" stroke-width="0.35"/>
      <path d="M426,436 L431,424 L429,437" fill="#727278" stroke="#58585F" stroke-width="0.45"/>
      <path d="M432,437 L438,426 L437,437" fill="#6E6E74" stroke="#60606A" stroke-width="0.49"/>
      <path d="M439,438 L446,428 L443,437" fill="#646468" stroke="#60606A" stroke-width="0.43"/>
      <path d="M444,438 L453,427 L450,437" fill="#626268" stroke="#60606A" stroke-width="0.44"/>
      <!-- Left shoulder (leaning left) -->
      <g transform="rotate(-14, 355, 445)">
        <path d="M360,405 L362,389 L366,404" fill="#5E5E66" stroke="#60606A" stroke-width="0.48"/>
        <path d="M356,410 L358,397 L362,410" fill="#6A6A70" stroke="#505058" stroke-width="0.37"/>
        <path d="M352,417 L356,400 L358,418" fill="#5E5E66" stroke="#58585F" stroke-width="0.37"/>
        <path d="M350,423 L350,405 L354,423" fill="#727278" stroke="#60606A" stroke-width="0.47"/>
        <path d="M347,429 L347,412 L351,429" fill="#686870" stroke="#58585F" stroke-width="0.32"/>
        <path d="M344,435 L344,417 L349,435" fill="#626268" stroke="#60606A" stroke-width="0.31"/>
        <path d="M354,407 L356,392 L360,408" fill="#727278" stroke="#505058" stroke-width="0.41"/>
        <path d="M351,415 L350,401 L356,415" fill="#6E6E74" stroke="#60606A" stroke-width="0.39"/>
        <path d="M347,419 L350,404 L353,419" fill="#6A6A70" stroke="#505058" stroke-width="0.42"/>
        <path d="M343,426 L343,408 L349,426" fill="#6A6A70" stroke="#505058" stroke-width="0.47"/>
        <path d="M340,432 L341,416 L346,432" fill="#727278" stroke="#58585F" stroke-width="0.48"/>
        <path d="M337,429 L339,411 L343,429" fill="#5E5E66" stroke="#60606A" stroke-width="0.4"/>
        <path d="M335,434 L338,416 L342,434" fill="#6A6A70" stroke="#505058" stroke-width="0.39"/>
        <path d="M333,423 L334,407 L339,423" fill="#626268" stroke="#58585F" stroke-width="0.42"/>
      </g>
      <!-- Right flank (leaning right) -->
      <g transform="rotate(14, 468, 445)">
        <path d="M464,408 L469,391 L469,408" fill="#5E5E66" stroke="#58585F" stroke-width="0.39"/>
        <path d="M466,415 L470,394 L473,415" fill="#646468" stroke="#505058" stroke-width="0.48"/>
        <path d="M464,420 L467,403 L470,420" fill="#626268" stroke="#60606A" stroke-width="0.49"/>
        <path d="M463,425 L468,407 L467,425" fill="#6A6A70" stroke="#505058" stroke-width="0.41"/>
        <path d="M461,431 L466,415 L465,431" fill="#6A6A70" stroke="#505058" stroke-width="0.36"/>
      </g>
    </g>

    <!-- Neck (very short, almost flush) -->
    <path d="M362,416 Q368,408 375,400 Q382,408 388,416Z" fill="#909098"/>

    <!-- Head — fox-like face -->
    <g>
      <!-- Head base with lighting gradient -->
      <ellipse cx="375" cy="378" rx="32" ry="27" fill="url(#headGrad)"/>
      <!-- Top-of-head highlight -->
      <ellipse cx="372" cy="368" rx="20" ry="12" fill="#B0B0B8" opacity="0.25"/>
      <!-- Dark mask markings (fox pattern) -->
      <path d="M343,378 Q352,364 365,358 Q356,376 347,388Z" fill="#686870" opacity="0.4"/>
      <path d="M407,378 Q398,364 385,358 Q394,376 403,388Z" fill="#686870" opacity="0.4"/>
      <!-- Brow ridge -->
      <path d="M350,370 Q362,365 375,367 Q388,365 400,370" fill="none" stroke="#7A7A82" stroke-width="0.8" opacity="0.3"/>
      <!-- Lighter face center -->
      <ellipse cx="375" cy="382" rx="16" ry="15" fill="#A8A8B0" opacity="0.45"/>
      <!-- Chin highlight -->
      <ellipse cx="375" cy="398" rx="8" ry="4" fill="#B8B8C0" opacity="0.2"/>

      <!-- Ears (pointy fox ears, 35px tall, wide base) -->
      <g class="ear-left">
        <path d="M353,368 L346,333 L370,360Z" fill="#808088"/>
        <!-- Ear edge highlight -->
        <path d="M353,368 L346,333" fill="none" stroke="#9090A0" stroke-width="0.8" opacity="0.4"/>
        <path d="M356,364 L349,338 L366,358Z" fill="#C0A090" opacity="0.6"/>
        <!-- Inner ear shadow -->
        <path d="M358,360 L352,342 L363,356Z" fill="#A08070" opacity="0.3"/>
      </g>
      <g class="ear-right">
        <path d="M391,365 L404,330 L381,356Z" fill="#808088"/>
        <path d="M404,330 L381,356" fill="none" stroke="#9090A0" stroke-width="0.8" opacity="0.4"/>
        <path d="M390,361 L401,335 L384,354Z" fill="#C0A090" opacity="0.6"/>
        <path d="M389,357 L398,339 L386,352Z" fill="#A08070" opacity="0.3"/>
      </g>

      <!-- Eyes — detailed with eyelids -->
      <g class="eye-blink">
        <!-- Eye socket shadow -->
        <ellipse cx="363" cy="374" rx="7" ry="6" fill="#505058" opacity="0.15"/>
        <!-- Sclera hint -->
        <ellipse cx="363" cy="374" rx="6" ry="5.2" fill="#3A2A18" opacity="0.3"/>
        <!-- Iris -->
        <ellipse cx="363" cy="374" rx="5.5" ry="5" fill="#2D1F10"/>
        <ellipse cx="363" cy="373" rx="3.8" ry="3.4" fill="#5A4030"/>
        <ellipse cx="363" cy="373" rx="2.8" ry="2.5" fill="#4A3520"/>
        <!-- Pupil -->
        <ellipse cx="363" cy="374" rx="1.8" ry="2" fill="#1A1008"/>
        <!-- Catchlights -->
        <ellipse cx="361" cy="372" rx="1.8" ry="1.6" fill="#F8F0E0" opacity="0.8"/>
        <circle cx="365" cy="375" r="0.7" fill="#F0E8D8" opacity="0.4"/>
        <!-- Upper eyelid line -->
        <path d="M357,372 Q363,370 369,372" fill="none" stroke="#505058" stroke-width="0.6" opacity="0.4"/>
      </g>
      <g class="eye-blink-r">
        <ellipse cx="387" cy="372" rx="7" ry="6" fill="#505058" opacity="0.15"/>
        <ellipse cx="387" cy="372" rx="6" ry="5.2" fill="#3A2A18" opacity="0.3"/>
        <ellipse cx="387" cy="372" rx="5.5" ry="5" fill="#2D1F10"/>
        <ellipse cx="387" cy="371" rx="3.8" ry="3.4" fill="#5A4030"/>
        <ellipse cx="387" cy="371" rx="2.8" ry="2.5" fill="#4A3520"/>
        <ellipse cx="387" cy="372" rx="1.8" ry="2" fill="#1A1008"/>
        <ellipse cx="385" cy="370" rx="1.8" ry="1.6" fill="#F8F0E0" opacity="0.8"/>
        <circle cx="389" cy="373" r="0.7" fill="#F0E8D8" opacity="0.4"/>
        <path d="M381,370 Q387,368 393,370" fill="none" stroke="#505058" stroke-width="0.6" opacity="0.4"/>
      </g>

      <!-- Nose — detailed with nostrils -->
      <ellipse cx="375" cy="390" rx="5" ry="3.2" fill="#1A1A1A"/>
      <!-- Nose bridge -->
      <path d="M375,384 Q375,387 375,390" fill="none" stroke="#808088" stroke-width="1.5" opacity="0.15"/>
      <!-- Nostrils -->
      <ellipse cx="373" cy="390.5" rx="1.2" ry="0.8" fill="#0A0A0A" opacity="0.6"/>
      <ellipse cx="377" cy="390.5" rx="1.2" ry="0.8" fill="#0A0A0A" opacity="0.6"/>
      <!-- Nose highlight (wet shine) -->
      <ellipse cx="374" cy="389" rx="2" ry="1.2" fill="#404048" opacity="0.4"/>
      <circle cx="373.5" cy="388.5" r="0.8" fill="#606068" opacity="0.5"/>

      <!-- Muzzle -->
      <ellipse cx="375" cy="386" rx="11" ry="7" fill="#C0B8A8" opacity="0.35"/>
      <!-- Muzzle fur texture -->
      <path d="M368,385 Q370,388 368,391" fill="none" stroke="#B0A898" stroke-width="0.4" opacity="0.3"/>
      <path d="M382,383 Q384,386 382,389" fill="none" stroke="#B0A898" stroke-width="0.4" opacity="0.3"/>

      <!-- Mouth -->
      <path d="M375,393 Q370,397 367,395" fill="none" stroke="#505050" stroke-width="0.8" opacity="0.6"/>
      <path d="M375,393 Q380,397 383,395" fill="none" stroke="#505050" stroke-width="0.8" opacity="0.6"/>
      <!-- Philtrum (nose-to-lip line) -->
      <line x1="375" y1="391" x2="375" y2="393" stroke="#505050" stroke-width="0.5" opacity="0.3"/>

      <!-- Whiskers -->
      <g class="whiskers-left">
        <line x1="361" y1="389" x2="325" y2="383" stroke="#C8C8D0" stroke-width="0.6" opacity="0.45"/>
        <line x1="360" y1="392" x2="323" y2="390" stroke="#C8C8D0" stroke-width="0.6" opacity="0.5"/>
        <line x1="361" y1="395" x2="327" y2="398" stroke="#C8C8D0" stroke-width="0.6" opacity="0.45"/>
      </g>
      <g class="whiskers-right">
        <line x1="389" y1="387" x2="425" y2="381" stroke="#C8C8D0" stroke-width="0.6" opacity="0.45"/>
        <line x1="390" y1="390" x2="427" y2="388" stroke="#C8C8D0" stroke-width="0.6" opacity="0.5"/>
        <line x1="389" y1="393" x2="423" y2="396" stroke="#C8C8D0" stroke-width="0.6" opacity="0.45"/>
      </g>

      <!-- Cheek tufts (more detailed) -->
      <path d="M343,381 Q337,386 340,392 Q344,389 343,381Z" fill="#9898A0" opacity="0.5"/>
      <path d="M341,384 Q336,388 339,393" fill="none" stroke="#A0A0A8" stroke-width="0.5" opacity="0.3"/>
      <path d="M407,379 Q413,384 410,390 Q406,387 407,379Z" fill="#9898A0" opacity="0.5"/>
      <path d="M409,382 Q414,386 411,391" fill="none" stroke="#A0A0A8" stroke-width="0.5" opacity="0.3"/>

      <!-- Forehead fur texture -->
      <path d="M365,365 Q368,362 371,365" fill="none" stroke="#9090A0" stroke-width="0.4" opacity="0.2"/>
      <path d="M372,363 Q375,360 378,363" fill="none" stroke="#9090A0" stroke-width="0.4" opacity="0.2"/>
      <path d="M379,365 Q382,362 385,365" fill="none" stroke="#9090A0" stroke-width="0.4" opacity="0.2"/>
    </g>
  </g>
</svg>`;
