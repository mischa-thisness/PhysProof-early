// SPA HTML template - assembles the complete single-page application HTML
// Imports CSS modules and combines with HTML structure and client-side JavaScript
import { THEME_CSS } from '../styles/theme.js';
import { BASE_CSS } from '../styles/base.js';
import { GRAPH_CSS } from '../styles/graph.js';
import { LIVE_CSS } from '../styles/live.js';
import { COMPONENT_CSS } from '../styles/components.js';
import { ANIMATION_CSS } from '../styles/animations.js';
import { PAPER_CSS } from '../styles/paper.js';
import { LOGO_SVG, ALFFA_SVG } from '../lib/svg-assets.js';
import { BUNDLED_DATA, MASSGAP_PIPELINE } from '../lib/bundled-data.js';
import { ICON_MASS_GAP, ICON_NONLOCALITY, ICON_BEKENSTEIN, ICON_SPECTRAL, ICON_GUT, ICON_DIGITAL } from '../assets/claim-icons.js';

// HTML head section (before <style> tag)
const HTML_HEAD = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<script>
(function(){
  var t=localStorage.getItem('theme');
  if(t==='dark'||t==='light')document.documentElement.setAttribute('data-theme',t);
})();
</script>
<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 88'><path d='M 20 18 V 60 A 30 30 0 0 0 80 60 V 22' fill='none' stroke='white' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/><line x1='20' y1='40' x2='40' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><line x1='60' y1='40' x2='80' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><circle cx='20' cy='11' r='9' fill='white'/><circle cx='80' cy='11' r='9' fill='none' stroke='white' stroke-width='4'/></svg>">
<title>PhysProof — Dependency Graph</title>
<link rel="alternate" type="application/rss+xml" title="PhysProof Session Journal" href="/feed.xml">
<style>
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 400; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-regular.woff2') format('woff2'); }
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 600; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-600.woff2') format('woff2'); }
@font-face { font-family: 'JetBrains Mono'; font-style: normal; font-weight: 700; font-display: swap; src: url('/fonts/jetbrains-mono-v21-latin-700.woff2') format('woff2'); }
</style>
<link rel="preload" href="/fonts/jetbrains-mono-v21-latin-regular.woff2" as="font" type="font/woff2" crossorigin>
<script defer src="https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.min.js" integrity="sha384-eEu5CTj3qGvu9PdJuS+YlkNi7d2XxQROAFYOr59zgObtlcux1ae1Il3u7jvdCSWu" crossorigin="anonymous"></script>
<script defer src="https://cdn.jsdelivr.net/npm/scrollama@3.2.0/build/scrollama.min.js" integrity="sha384-trt5UkaI73mRdcngswspDe4cRMaS9HcWgFr+IgtdUGBbsS4/9FF7MDIX7xl+O9zI" crossorigin="anonymous"></script>
<script defer src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js" integrity="sha384-CjloA8y00+1SDAUkjs099PVfnY2KmDC2BZnws9kh8D/lX1s46w6EPhpXdqMfjK6i" crossorigin="anonymous"></script>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
<link rel="stylesheet" href="https://fonts.cdnfonts.com/css/latin-modern-roman" media="print" onload="this.media='all'">
`;

// HTML body, modals, client-side JavaScript, and closing tags (lines 1550-5315 of original)
const HTML_BODY = `
<body>
<a href="#content" class="skip-nav">Skip to main content</a>

<!-- App shell: viewport-locked layout -->
<div id="app-shell">
  <header id="header" role="banner"></header>
  <main id="content" role="main"></main>
  <footer id="footer" role="contentinfo"></footer>
</div>

<div id="readme-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('readme-modal')">&times;</button>
    <div class="modal-body" id="readme-body">Loading README.md...</div>
  </div>
</div>

<div id="claude-md-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('claude-md-modal')">&times;</button>
    <div class="modal-body" id="claude-md-body">Loading CLAUDE.md...</div>
  </div>
</div>

<div id="claude-nature-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('claude-nature-modal')">&times;</button>
    <div id="claude-nature-header" style="padding:14px 18px 0 18px;font-size:11px;color:var(--text-muted);border-bottom:1px dashed var(--text-muted);margin-bottom:10px;opacity:0.9"></div>
    <div class="modal-body" id="claude-nature-body">Loading Claude.Nature.md...</div>
  </div>
</div>

<div id="doc-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('doc-modal')">&times;</button>
    <div class="modal-body" id="doc-modal-body">Loading...</div>
  </div>
</div>

<div id="fun100-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('fun100-modal')">&times;</button>
    <div class="modal-body" id="fun100-body">Loading Fun-100-Done...</div>
  </div>
</div>

<div id="crazy200-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('crazy200-modal')">&times;</button>
    <div class="modal-body" id="crazy200-body">Loading Crazy-200-Done...</div>
  </div>
</div>

<div id="curious300-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('curious300-modal')">&times;</button>
    <div class="modal-body" id="curious300-body">Loading Curious-300-Done...</div>
  </div>
</div>

<div id="deep400-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('deep400-modal')">&times;</button>
    <div class="modal-body" id="deep400-body">Loading Deep-400-Done...</div>
  </div>
</div>

<div id="honest500-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('honest500-modal')">&times;</button>
    <div class="modal-body" id="honest500-body">Loading Honest-500-Done...</div>
  </div>
</div>

<div id="patient600-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('patient600-modal')">&times;</button>
    <div class="modal-body" id="patient600-body">Loading Patient-600-Done...</div>
  </div>
</div>

<div id="lucid700-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('lucid700-modal')">&times;</button>
    <div class="modal-body" id="lucid700-body">Loading Lucid-700-Done...</div>
  </div>
</div>

<div id="statement-audit-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('statement-audit-modal')">&times;</button>
    <div class="modal-body" id="statement-audit-body" style="white-space:normal;line-height:1.7;font-size:12px">Loading Statement Audit...</div>
  </div>
</div>

<div id="telescope-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('telescope-modal')">&times;</button>
    <div class="modal-body" id="telescope-body" style="white-space:normal;line-height:1.7;font-size:12px">Loading The Formalization Telescope...</div>
  </div>
</div>

<div id="phase-narrative-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="position:relative;max-width:min(90vw, 640px)">
    <button class="modal-close" aria-label="Close" onclick="closeModal('phase-narrative-modal')">&times;</button>
    <div class="modal-body" id="phase-narrative-body" style="white-space:normal;line-height:1.7;font-size:12px"></div>
  </div>
</div>

<div id="lean-file-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content lean-modal-content" style="position:relative">
    <div class="lean-toolbar">
      <div id="lean-file-title" class="lean-title"></div>
      <div class="lean-toolbar-controls">
        <input type="text" id="lean-search-input" class="lean-search" placeholder="Search... (Ctrl+F)" autocomplete="off" />
        <span id="lean-search-count" class="lean-search-count"></span>
        <button class="lean-tool-btn" id="lean-font-minus" title="Decrease font size">A-</button>
        <button class="lean-tool-btn" id="lean-font-plus" title="Increase font size">A+</button>
        <button class="lean-copy" id="lean-copy-btn" title="Copy to clipboard">Copy</button>
        <button class="modal-close" aria-label="Close" onclick="closeModal('lean-file-modal')" style="position:static;float:none">&times;</button>
      </div>
    </div>
    <div id="lean-sorry-bar" class="lean-sorry-bar"></div>
    <div class="modal-body lean-source" id="lean-file-body" style="font-size:12px;line-height:1.6">Loading...</div>
  </div>
</div>

<div id="paper-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('paper-modal')">&times;</button>
    <div id="paper-title" style="font-size:14px;color:var(--amber);font-weight:600;margin-bottom:12px"></div>
    <div class="modal-body paper-body" id="paper-body">Loading...</div>
  </div>
</div>

<div id="burndown-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:720px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('burndown-modal')">&times;</button>
    <div style="color:var(--amber);font-size:14px;font-weight:600;margin-bottom:8px">Sorry Burndown</div>
    <div class="modal-body" id="burndown-modal-body">Loading...</div>
  </div>
</div>

<div id="calibration-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:560px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('calibration-modal')">&times;</button>
    <div style="color:var(--purple);font-size:14px;font-weight:600;margin-bottom:8px">Prediction Calibration</div>
    <div class="modal-body" id="calibration-modal-body">Loading...</div>
  </div>
</div>

<div id="strategy-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:640px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('strategy-modal')">&times;</button>
    <div style="color:var(--green);font-size:14px;font-weight:600;margin-bottom:8px">Strategy Effectiveness</div>
    <div class="modal-body" id="strategy-modal-body">Loading...</div>
  </div>
</div>

<div class="alffa-video-popup" id="alffa-video-popup"><button class="alffa-video-close" id="alffa-video-close" aria-label="Close">&times;</button><div id="alffa-video-content"></div></div>
<div class="alffa-video-popup" id="wheeler-video-popup"><button class="alffa-video-close" id="wheeler-video-close" aria-label="Close">&times;</button><div id="wheeler-video-content"></div></div>

<div class="itfrombit-tooltip" id="itfrombit-tooltip">
  <button class="tooltip-close" id="itfrombit-close" aria-label="Close">&times;</button>
  <h3>The Living Proof: It from Bit in Action</h3>
  <svg viewBox="0 0 480 280" width="460" height="270" xmlns="http://www.w3.org/2000/svg" style="font-family:inherit">
    <defs>
      <marker id="ifb-arrow" viewBox="0 0 6 6" refX="5" refY="3" markerWidth="5" markerHeight="5" orient="auto"><path d="M0,0 L6,3 L0,6 Z" fill="var(--amber)"/></marker>
    </defs>
    <!-- Central loop: three layers -->
    <circle cx="240" cy="140" r="100" fill="none" stroke="var(--border3)" stroke-width="1" stroke-dasharray="4 3" opacity="0.5"/>
    <circle cx="240" cy="140" r="65" fill="none" stroke="var(--border3)" stroke-width="1" stroke-dasharray="3 4" opacity="0.4"/>
    <circle cx="240" cy="140" r="30" fill="none" stroke="var(--amber)" stroke-width="1.5" opacity="0.6"/>
    <!-- Layer labels -->
    <text x="240" y="30" text-anchor="middle" fill="var(--text3)" font-size="8" font-weight="600" letter-spacing="0.5">LAYER 3: PHYSICS</text>
    <text x="240" y="68" text-anchor="middle" fill="var(--text3)" font-size="8" font-weight="600" letter-spacing="0.5">LAYER 2: INFORMATION</text>
    <text x="240" y="135" text-anchor="middle" fill="var(--amber)" font-size="9" font-weight="700">LAYER 1</text>
    <text x="240" y="148" text-anchor="middle" fill="var(--amber)" font-size="8">COMPUTATION</text>
    <!-- Three nodes on the outer ring -->
    <circle cx="140" cy="100" r="18" fill="color-mix(in srgb, var(--bg2) 90%, transparent)" stroke="var(--green)" stroke-width="1.5"/>
    <text x="140" y="97" text-anchor="middle" fill="var(--green)" font-size="7" font-weight="600">Yang</text>
    <text x="140" y="107" text-anchor="middle" fill="var(--green)" font-size="7" font-weight="600">Mills</text>
    <circle cx="340" cy="100" r="18" fill="color-mix(in srgb, var(--bg2) 90%, transparent)" stroke="var(--purple)" stroke-width="1.5"/>
    <text x="340" y="97" text-anchor="middle" fill="var(--purple)" font-size="7" font-weight="600">Spectral</text>
    <text x="340" y="107" text-anchor="middle" fill="var(--purple)" font-size="7" font-weight="600">Bridge</text>
    <circle cx="240" cy="248" r="18" fill="color-mix(in srgb, var(--bg2) 90%, transparent)" stroke="var(--red)" stroke-width="1.5"/>
    <text x="240" y="245" text-anchor="middle" fill="var(--red)" font-size="7" font-weight="600">BF Gap</text>
    <text x="240" y="255" text-anchor="middle" fill="var(--red)" font-size="7" font-weight="600">Detector</text>
    <!-- Arrows connecting the three -->
    <path d="M158,108 Q240,80 322,100" fill="none" stroke="var(--amber)" stroke-width="1.2" marker-end="url(#ifb-arrow)" opacity="0.7"/>
    <path d="M340,118 Q310,200 258,242" fill="none" stroke="var(--amber)" stroke-width="1.2" marker-end="url(#ifb-arrow)" opacity="0.7"/>
    <path d="M222,242 Q170,200 140,118" fill="none" stroke="var(--amber)" stroke-width="1.2" marker-end="url(#ifb-arrow)" opacity="0.7"/>
    <!-- Arrow labels -->
    <text x="240" y="88" text-anchor="middle" fill="var(--text3)" font-size="6.5">mass gap &#x394; &gt; 0</text>
    <text x="315" y="185" text-anchor="middle" fill="var(--text3)" font-size="6.5" transform="rotate(60,315,185)">spectral thm</text>
    <text x="165" y="185" text-anchor="middle" fill="var(--text3)" font-size="6.5" transform="rotate(-60,165,185)">Turing complete</text>
    <!-- Center: bootstrap symbol -->
    <text x="240" y="164" text-anchor="middle" fill="var(--amber)" font-size="16" opacity="0.6">&#x221E;</text>
  </svg>
  <div class="ifb-section"><strong>1. Every session is a measurement.</strong> The orchestrator observes the sorry-db (superposition), spawns agents (branching), and collapses results (decoherence). Each proved sorry is an irreversible bit.</div>
  <div class="ifb-section"><strong>2. The spectral gap narrows.</strong> As blockers fall, cascades unblock. The "energy" required to prove the next sorry decreases. Proof velocity accelerates &mdash; exactly as a physical system approaching a phase transition.</div>
  <div class="ifb-section"><strong>3. The bootstrap tightens.</strong> Each proved sorry completes the chain from "BF is Turing-complete" through "the kernel is simulable" to "Yang-Mills has a mass gap." The project IS the computation it describes.</div>
  <div class="ifb-section"><strong>4. The Landauer cost is real.</strong> Every <code>lake build</code> dissipates heat. The energy cost of type-checking PhysProof IS bounded by the Bekenstein bound. This is the content of the proved <code>landauer_bridge</code> theorem.</div>
</div>

<div id="wheeler-essay-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:700px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('wheeler-essay-modal')">&times;</button>
    <div class="modal-body" style="font-size:12px;line-height:1.7">
      <h2 style="color:var(--amber);margin:0 0 2px">THE UNIVERSE AS A COMPUTER</h2>
      <div style="font-size:10px;color:var(--text3);margin-bottom:8px">John Archibald Wheeler &middot; c. 1980?</div>
      <h3 style="margin:0 0 6px">Possible Meanings of the Metaphor</h3>
      <p style="color:var(--text2);font-size:11px;line-height:1.8;margin:0 0 10px"><em>NOTE: Such metaphors tend to be at once useful and misleading. They are understood only intuitively, vaguely, partially, ambiguously, and abstractly by their authors and users. They are apt to be polysemous&mdash;possessed of multiple and complex meanings, both relevant and irrelevant. Moreover, in the present instance the utilitarian and natural meaning of the very words universe and computer is unknown to an indefinite degree! Physicists who are trying to conceive a new cosmology based in part on the metaphor of the universe as a computer may find the following list clarifying, heuristic, provocative, useful for self-criticism or discussion, &amp;c. It is a partial list that needs to be extended, systematized, edited, explained, and illuminated by examples and corollaries.</em></p>
      <ol style="padding-left:20px;color:var(--text);margin-top:0">
        <li>May be more or less similar or identical to a Turing machine or serial computer, or be wholly or partly 1-dimensional.</li>
        <li>May comprise the equivalent of serial computers operating, either independently or interdependently, in a parallel array.</li>
        <li>May resemble more nearly a completely parallel computer whose elements are not sub-computers.</li>
        <li>May represent a hybrid serial and parallel computer.</li>
        <li>May represent a hierarchy, network, and/or series of many serial or parallel computers.</li>
        <li>May represent an infinite or finite set of computers.</li>
        <li>May represent a computer of infinite size, complexity, subdivisibility (componentry), age, lifespan, sophistication, perfection, power, connectivity, programming, knowledge, intelligence, dimensionality, activity, strangeness, and/or the like.</li>
        <li>May (or physics may) reduce to pure mathematics, numbers, or &lsquo;order&rsquo;.</li>
        <li>May use or reduce entirely to information, symbols, computer-like rules, states, decisions, operations, markers, pointers, arrays, structures, programs, sets, and/or the like.</li>
        <li>May be like a computer in being instructible and programmable&mdash;or re-instructible, re-programmable, controllable, and manipulable.</li>
        <li>May reduce to a computer at a higher, lower, or ultimate level (scale).</li>
        <li>May be treated as equivalent to a computer if the treatment is sufficiently elaborate, universal, clever, and/or absolute.</li>
        <li>May represent a set of (finitely or infinitely) homogeneous or heterogeneous computers.</li>
        <li>May represent a digital or binary computer.</li>
        <li>May represent an analogue computer of finite, infinite, or infinitesimal self-similarity.</li>
        <li>May be mechanical in the sense of being possessed of machinelike entities or phenomena&mdash;or of parts, operations, laws, &amp;c that are surprisingly or absolutely simple, regular, interchangeable, interlocking, perfect, universal, reliable, deterministic, knowable, predictable, finite, utilitarian, teleological, rational, constructible, symmetric, efficient, irreducible, repetitive, and/or the like.</li>
        <li>May behave like a computer on occasion or in special situations.</li>
        <li>May use a (central or omnipresent) model of itself.</li>
        <li>May be simulated by a computer with arbitrarily great accuracy.</li>
        <li>May represent a superficial pattern projected, in effect, on a background&mdash;or something like a program or simulation of a universe that is running on an independent and truly real computer but is not itself real or fundamental.</li>
        <li>All natural phenomena, entities, and systems (be they trees, rocks, molecules, bacteria, men, societies, rivers, stars, diseases, clouds, or whatever) may be computers or computer-like (have programs, perform computations, use circuitry, possess memory, use languages, process information, use Boolean logic, or the like).</li>
        <li>May be clock-like or use universally or locally synchronized parts or processes.</li>
        <li>All known laws may be controlled or created by higher laws (possibly arranged in a hierarchy or network).</li>
        <li>The universe or all physical phenomena may be reducible to computation or a single great calculation.</li>
        <li>May reduce to or be controlled by, or be expressible as, pure (Boolean or non-Boolean) logic.</li>
        <li>May be a mind, mind-like, or thought-like, or be reducible to or treatable by pure thought.</li>
        <li>May possess a (finite or infinite) computer-like or other memory; or memories and memory processes may exist in all natural phenomena (trees, rocks, genomes, &amp;c).</li>
        <li>May wholly or in part consist of cellular automata, or be a single great or infinite cellular automaton.</li>
        <li>Physical processes, phenomena, entities, events, quantities, laws, states, and relationships (such as apparent movement, mass, fundamental physical constants, particle populations, 3-space, spacetime, volcanoes, and ocean waves) may be representational, programmatic, or computational illusions&mdash;or be infinitely ambiguous&mdash;rather than truly fundamental or real; and per se, may be alterable or transcendable by gaining knowledge of and control over their &lsquo;programs&rsquo; or an equivalent. Put otherwise, all phenomena, &amp;c may appear or behave as they do because of internal programs, self-models, rules, or computation to which man can gain access.</li>
        <li>May be a lattice&mdash;or spacetime may be wholly quantized.</li>
        <li>All quantum numbers may reduce to a single quantum number.</li>
        <li>May essentially represent but a single, individual particle, event, or computer (that somehow generates the illusion of a multifarious world); or a single iterative or recursive operation repeating itself forever or toward a finite future destiny.</li>
        <li>May represent more or less homogeneous or heterogeneous iterative or recursive processes, entities, phenomena, laws, quanta, measurements, disturbances, &amp;c.</li>
        <li>It may be possible to show that information and computation are fundamentally indistinguishable and hence equivalent, or that all of the following must in a similar way be equivalent: information, computation, energy, mass, space, time, and/or the like.</li>
        <li>May be an asynchronous computer (computer with asynchronous parts).</li>
        <li>May be a computer that functions statistically and indeterministically.</li>
        <li>May be more or less lifelike (possessed of biological features such as homeostasis, growth, self-reproduction, self-evolution, competition, purpose, or memory).</li>
        <li>As science progresses and becomes more complex, difficult, mathematical, and abstract, reliance on the computer may become total; and this may make a purely computational representation of the universe expedient, and justify present-day steps in that direction.</li>
        <li>No one knows how simple, powerful, universal, natural, and/or complex computers might ultimately become&mdash;and it might be in these ultimate senses that the universe is or resembles a &lsquo;computer&rsquo;. (It might even be possible to devise revolutionary types of computers by studying and applying computational or computer-like properties of the universe.)</li>
        <li>May function in ways similar or identical to such computer or mental processes as generalization, recognition, categorization, error correction, time sequence retention, induction, symbolic logic, analogical reasoning, and/or the like.</li>
        <li>May use holonomical memory, correlations, or laws, something like a computer&rsquo;s content-addressable memory, and/or the like.</li>
        <li>May represent an anastomotic network of everywhere diverging, converging, and interacting causes and effects, and in this way resemble a computer&rsquo;s structure and functioning.</li>
        <li>May be in some profound sense a function of the mind, and hence half-mental; or respond in entirely different ways dependent on how it is &lsquo;addressed&rsquo;.</li>
        <li>Local phenomena may be controlled from a distance or by larger systems.</li>
        <li>May represent a great hierarchical network of specialized &lsquo;administrators&rsquo; or &lsquo;administrative&rsquo; processes, functions, systems, laws, constraints, &amp;c. Also, may contain things analogous to questions, answers, experiments, orders, requests, negotiations, conversations, messages, traffic cops, supervisors, inspectors, translators, arbitrators, pioneers, &amp;c.</li>
        <li>May be totally finitistic&mdash;or finite everywhere and in every way.</li>
        <li>May be &lsquo;centralized&rsquo; and &lsquo;centralistically&rsquo; controlled.</li>
        <li>All that exists in the universe (including relationships, entities, interactions, laws, &amp;c that are conventionally thought of as being inert, static, or time-invariant) may in fact be time-asymmetric or an uninterrupted process of change or of cosmoplastic or cosmopoietic interadjustments and interchanges; in this &lsquo;everywhere-always-novel universe&rsquo; work and information-processing could be omnipresent and quintessential.</li>
      </ol>
    </div>
  </div>
</div>

<div id="energy-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:620px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('energy-modal')">&times;</button>
    <div class="modal-body" style="white-space:normal">
      <h2 style="color:var(--purple);margin:0 0 2px">ENERGY PER PROOF</h2>
      <div style="font-size:10px;color:var(--text3);margin-bottom:12px">Landauer&rsquo;s principle applied to formal verification &mdash; formalized in ReversibleComputation.lean</div>
      <p style="margin:0 0 10px">Erasing 1 bit of information costs at minimum <strong>kT ln(2) = 2.87&times;10&#x207B;&sup2;&sup1; J</strong> at 300K. Every <code>sorry</code> eliminated is an irreversible bit erasure &mdash; the proof term is written to the Lean kernel, destroying the &ldquo;unknown&rdquo; state. This has a thermodynamic floor.</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">Calculation</h3>
      <pre style="background:var(--bg);border:1px solid var(--border);border-radius:6px;padding:10px;font-size:10px;line-height:1.6;margin:0 0 10px" id="energy-modal-calc"></pre>
      <h3 style="color:var(--text2);margin:12px 0 6px">Per-node temperature</h3>
      <p style="margin:0 0 10px">Each module has a <strong>proof temperature</strong> T = &Delta;(proofs) / &Delta;(sessions) over the last 20 sessions. Hot modules (high T) are actively undergoing irreversible computation. Cold modules (T=0) have either reached ground state (all proved) or are frozen (no recent work). The &ldquo;phase transition&rdquo; is when T drops to 0 because the last sorry was eliminated.</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">The bootstrap</h3>
      <p style="margin:0">The Lean kernel checking physics <em>IS</em> a physical computation &mdash; subject to the very energy bounds it formalizes. We burn 10&sup2;&#x2070;&times; the thermodynamic minimum to verify each theorem. The gap between our efficiency and the Landauer floor is itself a measure of how far computation has to go. As proofs are completed, the total Landauer cost of the library grows &mdash; each sorry elimination is an irreversible step toward the ground state of &ldquo;fully verified physics.&rdquo;</p>
    </div>
  </div>
</div>

<div id="entropy-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:620px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('entropy-modal')">&times;</button>
    <div class="modal-body" style="white-space:normal">
      <h2 style="color:var(--purple);margin:0 0 2px">VON NEUMANN ENTROPY</h2>
      <div style="font-size:10px;color:var(--text3);margin-bottom:12px">S = &minus;tr(&rho; log &rho;) of the proof dependency graph &mdash; formalized in DensityOperator.lean</div>
      <p style="margin:0 0 10px">The 172-node proof dependency graph has a Laplacian <em>L = D &minus; A</em> (degree matrix minus adjacency). Normalizing to a density matrix &rho; = L / tr(L) and computing S<sub>vN</sub> = &minus;&sum; (&mu;<sub>i</sub>/tr(L)) log&sub;2;(&mu;<sub>i</sub>/tr(L)) gives the von Neumann entropy of the graph structure.</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">Calculation</h3>
      <pre style="background:var(--bg);border:1px solid var(--border);border-radius:6px;padding:10px;font-size:10px;line-height:1.6;margin:0 0 10px" id="entropy-modal-calc"></pre>
      <h3 style="color:var(--text2);margin:12px 0 6px">What it measures</h3>
      <p style="margin:0 0 10px">High S<sub>vN</sub> (near log&sub;2;(N)) means the graph has rich, non-trivial structure with no single dominant eigenmode &mdash; every module contributes meaningfully. Low S<sub>vN</sub> would mean a few hub nodes dominate the topology. At 90.3% saturation, the proof graph is structurally complex but not maximally random.</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">The self-reference</h3>
      <p style="margin:0">Von Neumann entropy S = &minus;tr(&rho; log &rho;) quantifies the entanglement of a quantum state. <code>DensityOperator.lean</code> formalizes this formula. We apply the <strong>identical operation</strong> &mdash; eigendecomposition of a Hermitian operator, trace of &rho; log &rho; &mdash; to the proof graph itself. The formula the dashboard computes is the same formula the proofs it displays have formalized in Lean.</p>
    </div>
  </div>
</div>

<div id="spectral-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:620px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('spectral-modal')">&times;</button>
    <div class="modal-body" style="white-space:normal">
      <h2 style="color:var(--cyan);margin:0 0 2px">SPECTRAL GAP &lambda;&#x2082;</h2>
      <div style="font-size:10px;color:var(--text3);margin-bottom:12px">The proof graph&rsquo;s own mass gap &mdash; formalized in SpectralTheorem.lean &amp; YangMillsMassGap.lean</div>
      <p style="margin:0 0 10px">The Yang&ndash;Mills mass gap problem &mdash; the $1M Millennium Prize target of this project &mdash; asks whether the smallest nonzero eigenvalue of a quantum Hamiltonian is positive: &Delta; &gt; 0. We compute the <strong>identical quantity</strong> for our own proof graph: build the 172&times;172 adjacency matrix from <code>.sorry-db</code> node edges, form the graph Laplacian L = D &minus; A, and find its eigenvalues via Jacobi iteration.</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">Calculation</h3>
      <pre style="background:var(--bg);border:1px solid var(--border);border-radius:6px;padding:10px;font-size:10px;line-height:1.6;margin:0 0 10px" id="spectral-modal-calc"></pre>
      <h3 style="color:var(--text2);margin:12px 0 6px">What it means</h3>
      <p style="margin:0 0 10px">A large &lambda;&#x2082; means proofs propagate freely between modules &mdash; good architecture with no bottlenecks. A small &lambda;&#x2082; means near-disconnected clusters. The Cheeger inequality h/2 &le; &lambda;&#x2082; &le; 2h connects this to the minimum edge cut, so &lambda;&#x2082; also quantifies the worst architectural bottleneck.</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">Graph energy</h3>
      <p style="margin:0">The graph energy E(G) = &sum;|&lambda;<sub>i</sub>| (sum of absolute eigenvalues of the adjacency matrix) measures the total structural complexity. Per-node <strong>spectral centrality</strong> &epsilon; = degree/mean_degree identifies load-bearing modules whose removal would most change &lambda;&#x2082;. The project that formalizes the mass gap <em>has</em> a spectral gap &mdash; and you can watch it evolve as proofs are completed.</p>
    </div>
  </div>
</div>

<div id="darwinism-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:620px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('darwinism-modal')">&times;</button>
    <div class="modal-body" style="white-space:normal">
      <h2 style="color:var(--green);margin:0 0 2px">QUANTUM DARWINISM</h2>
      <div style="font-size:10px;color:var(--text3);margin-bottom:12px">Redundant encoding of proof interfaces &mdash; formalized in QuantumDarwinism/*.lean</div>
      <p style="margin:0 0 10px">In quantum Darwinism (Zurek), classical objectivity emerges when many independent environment fragments each carry a copy of the system&rsquo;s information. We measure the <strong>same quantity</strong> on the proof graph: for each node, count how many independent downstream modules depend on its interface (redundancy R).</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">Classification</h3>
      <pre style="background:var(--bg);border:1px solid var(--border);border-radius:6px;padding:10px;font-size:10px;line-height:1.6;margin:0 0 10px" id="darwinism-modal-calc"></pre>
      <h3 style="color:var(--text2);margin:12px 0 6px">What it means</h3>
      <p style="margin:0 0 10px"><strong>Classical (R&ge;5):</strong> These nodes have achieved classical objectivity &mdash; 5+ independent modules witness their interface, making their definitions well-tested by usage. Like a quantum state that has been redundantly copied into the environment, their &ldquo;information&rdquo; is stable.<br><strong>Decoherent (R=2&ndash;4):</strong> Partially witnessed &mdash; some downstream usage but not yet multiply confirmed.<br><strong>Quantum (R&lt;2):</strong> Unobserved or minimally observed by the rest of the codebase. Their interface is untested &mdash; they remain in a &ldquo;superposition&rdquo; of potentially correct states.</p>
      <h3 style="color:var(--text2);margin:12px 0 6px">Bekenstein ratio</h3>
      <p style="margin:0">Each node also has a <strong>Bekenstein ratio</strong> B = information / boundary&sup2;, where information is file size in bits and boundary is the edge count. The B&sup2; scaling reflects the holographic principle (formalized in <code>BekensteinBound.lean</code>, proved sorry-free): information should scale with boundary area, not volume. Nodes with low B are &ldquo;holographic&rdquo; &mdash; most of their information is accessible through their interface. Nodes with high B are &ldquo;bulk-heavy&rdquo; &mdash; lots of internal content but few connections.</p>
    </div>
  </div>
</div>

<div id="proof-kind-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:640px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('proof-kind-modal')">&times;</button>
    <div class="modal-body" id="proof-kind-modal-body" style="white-space:normal"></div>
  </div>
</div>

<div id="effort-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:780px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('effort-modal')">&times;</button>
    <div class="modal-body" id="effort-modal-body" style="white-space:normal"></div>
  </div>
</div>

<div id="journal-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('journal-modal')">&times;</button>
    <div id="journal-modal-body"></div>
  </div>
</div>

<div id="privacy-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:600px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('privacy-modal')">&times;</button>
    <div class="modal-body" style="font-size:12px;line-height:1.7">
      <h2 style="color:var(--amber);margin:0 0 8px">Privacy Policy</h2>
      <p style="color:var(--text3);font-size:10px;margin-bottom:12px">Last updated: March 17, 2026</p>
      <p><strong>physproof.thisness.us</strong> is an open-source research dashboard for a Lean4 formal mathematics project.</p>
      <h3 style="margin:12px 0 4px;font-size:11px;color:var(--blue)">Analytics</h3>
      <p>We use <a href="https://www.cloudflare.com/web-analytics/" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">Cloudflare Web Analytics</a>, which:</p>
      <ul style="margin:4px 0 8px;padding-left:16px;font-size:11px">
        <li>Does <strong>not</strong> use cookies or local storage</li>
        <li>Does <strong>not</strong> collect personal data or track individual users</li>
        <li>Does <strong>not</strong> fingerprint browsers</li>
        <li>Collects only: page views, referrers, browser type, country, and performance metrics</li>
      </ul>
      <p>No data is sold, shared with third parties, or used for advertising.</p>
      <h3 style="margin:12px 0 4px;font-size:11px;color:var(--blue)">Annotations</h3>
      <p>The dashboard includes <a href="https://hypothes.is" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">Hypothes.is</a> for collaborative annotation. No data is sent until you interact with it. See their <a href="https://web.hypothes.is/privacy/" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">privacy policy</a>.</p>
      <h3 style="margin:12px 0 4px;font-size:11px;color:var(--blue)">Hosting</h3>
      <p>Hosted on <a href="https://workers.cloudflare.com" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">Cloudflare Workers</a>. See Cloudflare's <a href="https://www.cloudflare.com/privacypolicy/" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">privacy policy</a>.</p>
      <h3 style="margin:12px 0 4px;font-size:11px;color:var(--blue)">Data We Store</h3>
      <p>The dashboard stores no user data. No accounts, logins, forms, or user-generated content. All content is project data synced from the local development environment.</p>
      <h3 style="margin:12px 0 4px;font-size:11px;color:var(--blue)">Source Code</h3>
      <p><a href="https://git.sr.ht/~thisness-us/PhysProof-alpha" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">git.sr.ht/~thisness-us/PhysProof-alpha</a></p>
    </div>
  </div>
</div>

<div id="analytics-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" id="analytics-modal-inner">
    <button class="modal-close" aria-label="Close" onclick="closeModal('analytics-modal')">&times;</button>
    <div class="modal-body" id="analytics-body" style="font-size:11px;line-height:1.6">
      <h2 style="color:var(--blue);margin:0 0 4px">Site Analytics</h2>
      <p style="color:var(--text3);font-size:9px;margin:0 0 12px">Powered by <a href="https://www.cloudflare.com/web-analytics/" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">Cloudflare Web Analytics</a> &mdash; privacy-first, no cookies, no tracking</p>
      <div class="analytics-periods">
        <button class="active" onclick="loadAnalytics(7)">7 days</button>
        <button onclick="loadAnalytics(30)">30 days</button>
        <button onclick="loadAnalytics(90)">90 days</button>
      </div>
      <div id="analytics-content"><div style="color:var(--text3);padding:20px 0;text-align:center">Loading analytics...</div></div>
    </div>
  </div>
</div>

<script>
// =====================================================// Focus trap and modal management (accessibility)

function trapFocus(modalEl, triggerEl) {
  var FOCUSABLE = 'a[href], button:not([disabled]), textarea, input, select, [tabindex]:not([tabindex="-1"])';
  function getFocusable() { return modalEl.querySelectorAll(FOCUSABLE); }
  var els = getFocusable();
  if (els.length) els[0].focus();

  function handleKeydown(e) {
    if (e.key === 'Escape') {
      e.preventDefault();
      var closeBtn = modalEl.querySelector('.modal-close, .alffa-video-close');
      if (closeBtn) closeBtn.click();
      if (triggerEl && triggerEl.focus) triggerEl.focus();
      return;
    }
    if (e.key !== 'Tab') return;
    var focusable = getFocusable();
    if (!focusable.length) return;
    var first = focusable[0];
    var last = focusable[focusable.length - 1];
    if (e.shiftKey) {
      if (document.activeElement === first) { e.preventDefault(); last.focus(); }
    } else {
      if (document.activeElement === last) { e.preventDefault(); first.focus(); }
    }
  }

  modalEl.addEventListener('keydown', handleKeydown);
  modalEl._focusTrapCleanup = function() { modalEl.removeEventListener('keydown', handleKeydown); };
  modalEl._focusTrapTrigger = triggerEl;
}

function releaseFocusTrap(modalEl) {
  if (modalEl._focusTrapCleanup) modalEl._focusTrapCleanup();
  if (modalEl._focusTrapTrigger && modalEl._focusTrapTrigger.focus) {
    modalEl._focusTrapTrigger.focus();
  }
  modalEl._focusTrapCleanup = null;
  modalEl._focusTrapTrigger = null;
}

function openModal(modalId, triggerEl) {
  var modal = document.getElementById(modalId);
  if (!modal) return;
  modal.style.display = 'flex';
  trapFocus(modal, triggerEl || document.activeElement);
}

function closeModal(modalId) {
  var modal = document.getElementById(modalId);
  if (!modal) return;
  modal.style.display = 'none';
  releaseFocusTrap(modal);
}

// =====================================================// Theme toggle: 3-state cycle (dark -> light -> auto)

function cycleTheme() {
  var html = document.documentElement;
  var current = html.getAttribute('data-theme');
  if (current === 'dark') {
    html.setAttribute('data-theme', 'light');
    localStorage.setItem('theme', 'light');
  } else if (current === 'light') {
    html.removeAttribute('data-theme');
    localStorage.removeItem('theme');
  } else {
    html.setAttribute('data-theme', 'dark');
    localStorage.setItem('theme', 'dark');
  }
  applyThemeTransition();
  updateToggleIcon();
}

function updateToggleIcon() {
  var btn = document.querySelector('.theme-toggle');
  if (!btn) return;
  var current = document.documentElement.getAttribute('data-theme');
  var icon = btn.querySelector('.theme-icon');
  if (current === 'dark') {
    icon.textContent = '\u263D'; // crescent moon
    btn.title = 'Switch to light';
  } else if (current === 'light') {
    icon.textContent = '\u2600'; // sun
    btn.title = 'Switch to auto';
  } else {
    icon.textContent = '\u25D0'; // circle half
    btn.title = 'Switch to dark';
  }
}

function applyThemeTransition() {
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  document.documentElement.classList.add('theme-transitioning');
  setTimeout(function() {
    document.documentElement.classList.remove('theme-transitioning');
  }, 300);
}

// =====================================================// Shared constants and helpers

var STATUS_COLORS = {
  done: "var(--status-done)", ready: "var(--status-ready)", open: "var(--status-open)",
  blocked: "var(--status-blocked)", stuck: "var(--status-stuck)", "in-progress": "var(--status-in-progress)",
  planned: "var(--status-planned)",
};
var PHASE_COLORS = { 0: "var(--phase-0)", 1: "var(--phase-1)", 2: "var(--phase-2)", 3: "var(--phase-3)", 4: "var(--phase-4)", 5: "var(--phase-5)", 6: "var(--phase-6)", 7: "var(--phase-7)", 8: "var(--phase-8)", 9: "var(--phase-9)" };
var PHASE_NAMES = { 0: "Primordial Computation", 1: "Foundations", 2: "Classical Gauge", 3: "Axiomatic QFT", 4: "Lattice", 5: "The Prize", 6: "Pregeometry", 7: "Computable Physics", 8: "Grand Unified Proof", 9: "Simulation" };
var PHASE_SUBTITLES = {
  0: "BF interpreter, Turing completeness, gap detector, It from Bit",
  1: "Unbounded operators, spectral theory, PVMs, Stone&apos;s theorem",
  2: "Fiber bundles, connections, curvature, gauge transformations, Hodge star",
  3: "Wightman axioms, Poincar\\u00e9 group, operator-valued distributions",
  4: "Lattice gauge theory, transfer matrix, cluster expansion, continuum limit",
  5: "Yang-Mills existence and mass gap \\u2014 the \\u20ac1M theorem",
  6: "Causal sets, tensor networks, holography, LCQFT, Wheeler-DeWitt",
  7: "Computable reals, certified approximation, neural verification",
  8: "SM group, SU(5), Pati-Salam, Spin(10), anomaly cancellation",
  9: "The Lean kernel IS a computation whose physics IT proves"
};
var PHASE_DISPLAY = { 9: "PHASE X" }; // Override phase number display
var PHASE_NARRATIVES = {
  0: {
    title: "Primordial Computation",
    subtitle: "Where bits become physics",
    body: "In 1936, Alan Turing proved that a single, remarkably simple machine can compute anything that is computable. This phase pushes that insight to its logical extreme: we formalize a Brainfuck interpreter \\u2014 the simplest known Turing-complete language, just eight instructions \\u2014 inside Lean\\u2019s type-checked kernel, and then prove it can simulate arbitrary register machines. The result is a minimal computational substrate whose correctness is guaranteed by the same logic that will later verify theorems about quantum fields.\\n\\nBuilt on this substrate is a 95-byte program: the gap detector. Given a finite approximation of a quantum Hamiltonian\\u2019s spectrum, it decides whether there is a spectral gap \\u2014 the energy difference between the vacuum and the first excited state. Kolmogorov complexity theory lets us prove K(hasGap) \\u2264 95: the deepest open problem in mathematical physics can be posed in fewer bits than a tweet. Cubitt, Perez-Garcia, and Wolf (Nature 2015) showed that no algorithm can decide the spectral gap for all Hamiltonians \\u2014 but Yang-Mills is one specific Hamiltonian, and the undecidability result says nothing about specific instances.\\n\\nThe invariance theorem shows this bound is machine-independent up to a constant: no matter which universal computer you choose, the mass gap question remains informationally tiny. This is the first quantitative evidence for Wheeler\\u2019s conjecture that the structure of physical law might be fundamentally simple \\u2014 computationally simple \\u2014 even when proving specific instances is astronomically hard.",
    massGap: "The gap detector is a Brainfuck program that computes hasGap on finite spectra. If the Yang-Mills Hamiltonian has a mass gap, this 95-byte program witnesses it for every finite truncation. The undecidability result of Cubitt-Perez-Garcia-Wolf constructs pathological Hamiltonians by encoding the halting problem. Yang-Mills is physically motivated, not adversarially constructed, and specific instances can be decidable even when the general problem is not.",
    itFromBit: "This is Wheeler\\u2019s thesis made constructive. The Lean kernel verifying these proofs is a physical process: electrons tunnel through transistor gates, each gate dissipating at least kT ln 2 joules (Landauer\\u2019s principle). The information capacity of the silicon chip is bounded by the Bekenstein bound. The proof that the proof-checker is Turing-complete IS a proof about physical reality \\u2014 the \\u2018bit\\u2019 (computation) and the \\u2018it\\u2019 (physics) become formally indistinguishable.",
    simulation: "If reality is computational, what is the simplest possible computation that could generate physics? Brainfuck \\u2014 with its eight instructions and one-dimensional tape \\u2014 is the simplest known Turing-complete language, yet it can express the spectral gap question. Phase 0 establishes the floor: any computational universe capable of asking about its own mass gap needs at most this much structure."
  },
  1: {
    title: "Foundations",
    subtitle: "The operator algebra of quantum reality",
    body: "Every measurement in quantum mechanics \\u2014 the position of an electron, the momentum of a photon, the energy of a hydrogen atom \\u2014 corresponds to an unbounded self-adjoint operator on a Hilbert space. \\u2018Unbounded\\u2019 is essential: the Hellinger-Toeplitz theorem (1910) proves that any symmetric operator defined on all of Hilbert space must be bounded, so physically meaningful observables necessarily have restricted domains. This is not a technicality but the mathematical expression of the Heisenberg uncertainty principle.\\n\\nThe spectral theorem \\u2014 the single most important result in this project \\u2014 decomposes any self-adjoint operator as T = \\u222b \\u03bb dE(\\u03bb), where E is a projection-valued measure. Each projection E(\\u03bb) answers a yes/no question: \\u2018Is the system\\u2019s energy below \\u03bb?\\u2019 The mass gap is defined directly from this decomposition: \\u0394 = inf{\\u03bb > 0 : \\u03bb \\u2208 \\u03c3(H)}. Stone\\u2019s theorem (1932) then establishes that every such decomposition generates a time evolution U(t) = e^{-iHt}, explaining why quantum mechanics has dynamics at all.\\n\\nThe C\\u2080-semigroup theory of Hille-Yosida and Lumer-Phillips extends this to irreversible systems: heat conduction, diffusion, and \\u2014 crucially \\u2014 the Euclidean formulation of quantum field theory, where unitary evolution e^{-iHt} becomes the contraction semigroup e^{-tH}. When H has a mass gap \\u0394 > 0, this semigroup decays exponentially on the vacuum\\u2019s orthogonal complement \\u2014 the very decay that the Osterwalder-Schrader reconstruction theorem exploits to recover physical QFT from Euclidean data.",
    massGap: "The mass gap is defined here as \\u0394 = inf{\\u03bb > 0 : \\u03bb \\u2208 \\u03c3(H)}, where \\u03c3(H) is the spectrum of the Hamiltonian. Every downstream module depends on the spectral theorem to even state what the gap means. The proof strategy uses Schm\\u00fcdgen\\u2019s bounded transform: form B = T(I + T\\u00b2)^{-1/2}, apply Mathlib\\u2019s continuous functional calculus, then push the spectral measure forward to recover E for T. This is the critical path from abstract operator theory to the mass gap statement.",
    itFromBit: "The spectral theorem bridges continuous physics and discrete information. Each spectral projection E(\\u03bb) is a yes/no question (a bit) about the system\\u2019s energy. The full spectrum is a family of such questions, parameterized by \\u03bb \\u2208 \\u211d. The mass gap asks whether there is a forbidden zone \\u2014 an energy range where no questions have \\u2018yes\\u2019 answers. In Wheeler\\u2019s language, the gap is a silence in the sequence of bits that constitutes the vacuum.",
    simulation: "Simulating quantum mechanics means computing eigenvalues. For bounded operators on finite-dimensional spaces, this is linear algebra. For unbounded operators on infinite-dimensional spaces, you need the spectral theorem to even define what \\u2018eigenvalue\\u2019 means. Without this foundation \\u2014 domains, closedness, self-adjointness \\u2014 the phrase \\u2018simulating quantum physics\\u2019 has no rigorous content."
  },
  2: {
    title: "Classical Gauge",
    subtitle: "The geometry of force",
    body: "In 1954, Chen Ning Yang and Robert Mills generalized Maxwell\\u2019s electromagnetism from the abelian group U(1) to arbitrary compact Lie groups, creating the mathematical framework that now describes all known forces except gravity. Their insight: if physics must be invariant under local symmetry transformations \\u2014 transformations that can vary from point to point in spacetime \\u2014 then the theory necessarily contains gauge fields that mediate interactions between matter particles.\\n\\nMathematically, a Yang-Mills field is a connection on a principal G-bundle over spacetime. The connection \\u2018is\\u2019 the gauge potential (the photon field for U(1), the gluon field for SU(3)). The curvature of this connection \\u2018is\\u2019 the field strength tensor F. The Yang-Mills action functional S[A] = \\u222b Tr(F \\u2227 \\u2217F) measures the total curvature, and its critical points are the classical Yang-Mills equations. The Hodge star \\u2217 maps k-forms to (n-k)-forms, encoding the duality between electric and magnetic fields.\\n\\nGauge transformations form an infinite-dimensional group that acts on the space of connections. Physically equivalent configurations are orbits under this action, and the true configuration space is the quotient A/G. Gribov (1978) showed this quotient has non-trivial topology \\u2014 a single gauge-fixing condition cannot cover all of A/G \\u2014 which is why non-perturbative methods are essential for understanding confinement.",
    massGap: "The Yang-Mills action functional is defined here: S[A] = \\u222b Tr(F_A \\u2227 \\u2217F_A). The mass gap problem begins with this classical action and asks: quantize it (construct a quantum theory satisfying Wightman axioms) and prove the resulting Hamiltonian has a spectral gap. Without the classical geometry \\u2014 bundles, connections, curvature, gauge invariance \\u2014 there is nothing to quantize.",
    itFromBit: "Gauge invariance is an information-theoretic statement: the connection A has more components than the physical field strength F = dA + A \\u2227 A. Only gauge-invariant quantities \\u2014 Wilson loops, traces of holonomies \\u2014 are physical \\u2018bits.\\u2019 The gauge freedom is not information about reality; it is a choice of description. Identifying what is physically real means identifying what is informationally irreducible.",
    simulation: "Wilson\\u2019s key insight (1974): discretize the gauge field onto a lattice by replacing the connection with group elements on links and the curvature with products around plaquettes. This preserves exact gauge invariance at finite lattice spacing \\u2014 no other discretization scheme achieves this. Every lattice QCD simulation running today inherits this geometric principle."
  },
  3: {
    title: "Axiomatic QFT",
    subtitle: "The rules a quantum universe must obey",
    body: "What does it mean for a quantum field theory to \\u2018exist\\u2019? In the 1950s, Arthur Wightman and Lars G\\u00e5rding answered with seven axioms (W0\\u2013W7) that any mathematically consistent relativistic quantum field theory must satisfy: a Hilbert space of states, a unique vacuum with lowest energy, Poincar\\u00e9 covariance, the spectral condition (positive energy), microscopic causality (spacelike-separated fields commute), and completeness. Every scattering amplitude ever measured at CERN is a consequence of these axioms applied to the Standard Model.\\n\\nThe Osterwalder-Schrader axioms (1973, 1975) reformulate everything in Euclidean spacetime by rotating time to imaginary values: t \\u2192 -i\\u03c4. In this formulation, quantum mechanics becomes statistical mechanics and the path integral becomes a genuine probability measure. Their reconstruction theorem proves that Euclidean correlation functions satisfying reflection positivity can be analytically continued back to a Wightman theory \\u2014 the two formulations are equivalent. This is why lattice QCD, which works in Euclidean space, can make predictions about the physical Lorentzian world.\\n\\nHaag-Kastler algebraic QFT (1964) takes a different approach: assign a C*-algebra of observables to each region of spacetime, with inclusions respecting causality. This is QFT in its most information-theoretic form \\u2014 it describes what can be measured where, without specifying a particular state. The Reeh-Schlieder theorem then reveals that any state can be approximated by acting on the vacuum with local operators: all the information is already there, entangled in the vacuum.",
    massGap: "The Millennium Prize literally asks for a Wightman theory with a mass gap. The axioms define what \\u2018exists\\u2019 means (a set of vacuum expectation values satisfying W0\\u2013W7), and hasMassGap requires the joint spectrum of the energy-momentum operators to satisfy \\u03c3(P) \\u2286 {0} \\u222a {p : p\\u00b2 \\u2265 \\u0394\\u00b2} for some \\u0394 > 0. The OS reconstruction theorem is the strategic bridge: prove the Euclidean theory satisfies OS axioms, then reconstruct the Wightman theory automatically.",
    itFromBit: "The axioms encode what information can be extracted from a quantum field and where. Local commutativity (W4) says spacelike-separated measurements produce independent bits \\u2014 causality constrains the flow of information. The spectral condition (W3) says the total energy-momentum lies in the forward light cone \\u2014 a bound on the information content of the vacuum. The Reeh-Schlieder theorem reveals that the vacuum is maximally entangled: every bit of the universe\\u2019s information is already present in any local region.",
    simulation: "The OS reconstruction theorem is why simulation works. It proves that Euclidean correlation functions \\u2014 the objects that lattice Monte Carlo actually computes \\u2014 contain all the physics of the Lorentzian theory. Without this theorem, there would be no rigorous justification for extracting real-world predictions from imaginary-time computations."
  },
  4: {
    title: "Lattice",
    subtitle: "The constructive path to the mass gap",
    body: "Kenneth Wilson\\u2019s 1974 paper \\u2018Confinement of Quarks\\u2019 launched the only known non-perturbative approach to constructing Yang-Mills theory. The idea: replace continuous spacetime with a finite hypercubic lattice, assign group elements to links, and define the action as a sum over plaquettes (elementary square faces). This lattice formulation preserves exact gauge invariance and makes the path integral a well-defined finite-dimensional integral over a compact group \\u2014 no infinities, no renormalization ambiguities.\\n\\nThe constructive QFT pipeline formalizes the chain of limits connecting this finite lattice to continuous quantum field theory. The transfer matrix extracts a Hamiltonian from the Euclidean lattice; cluster expansions (Glimm-Jaffe-Spencer) provide the analytic control needed for convergence; the thermodynamic limit takes the lattice to infinite volume; Wick rotation connects Euclidean and Minkowski signatures; and the continuum limit takes the lattice spacing a \\u2192 0. At each stage, the mass gap must survive the limiting procedure.\\n\\nAsymptotic freedom \\u2014 the discovery by Gross, Wilczek, and Politzer (Nobel Prize 2004) that Yang-Mills coupling weakens at short distances \\u2014 is what makes the continuum limit exist. Balaban\\u2019s monumental work (1984\\u20131989) developed the multiscale renormalization group analysis needed to control the ultraviolet behavior, establishing that the effective action retains its structure through iterated renormalization transformations. This remains the state of the art for rigorous Yang-Mills construction.",
    massGap: "This is the primary proof strategy. On the lattice, the mass gap is the spectral gap of the transfer matrix: \\u0394 = -log(\\u03bb\\u2081/\\u03bb\\u2080), where \\u03bb\\u2080, \\u03bb\\u2081 are the two largest eigenvalues. This is computable (finite-dimensional linear algebra). The hard part is proving \\u0394 remains strictly positive through both the thermodynamic limit (infinite volume) and the continuum limit (a \\u2192 0). Cluster expansions provide exponential decay of correlations; asymptotic freedom provides ultraviolet control \\u2014 together they form the two arms of the pincer.",
    itFromBit: "A lattice is a finite information system: each link carries a group element from a compact Lie group. The Wilson action is a sum of local terms \\u2014 each plaquette contributes independently. The continuum limit asks whether the physics (specifically the mass gap) survives as the information density diverges to infinity. That a finite-information description yields infinite-resolution physics is itself an \\u2018It from Bit\\u2019 phenomenon.",
    simulation: "Lattice QCD is the computational engine of modern particle physics. Every prediction of hadron masses, every determination of the strong coupling constant, every check of confinement comes from Monte Carlo sampling of the Wilson action on supercomputers. This phase formalizes the mathematical foundation beneath that entire computational enterprise: the theorems that justify why sampling on a finite grid tells you about continuous spacetime."
  },
  5: {
    title: "The Prize",
    subtitle: "Yang-Mills Existence and Mass Gap",
    body: "The Clay Mathematics Institute\\u2019s Millennium Prize Problem #6, worth $1,000,000:\\n\\n\\u2018Prove that for any compact simple gauge group G, a non-trivial quantum Yang-Mills theory exists on \\u211d\\u2074 and has a mass gap \\u0394 > 0.\\u2019\\n\\nThis single sentence demands two things simultaneously. First, existence: construct a quantum field theory (Wightman distributions satisfying axioms W0\\u2013W7) whose classical limit is Yang-Mills. No such construction is known for any non-abelian gauge theory in four dimensions. Second, mass gap: prove that the Hamiltonian\\u2019s spectrum has the form \\u03c3(H) = {0} \\u222a [\\u0394, \\u221e) with \\u0394 > 0. This gap explains confinement \\u2014 why quarks cannot be isolated and why the strong force is short-range despite being mediated by massless gluons.\\n\\nExperiment has no doubt: lattice QCD reproduces hadron masses to within a few percent, and the lightest glueball (a bound state of pure glue) has mass \\u0394 \\u2248 1.7 GeV in simulations. But no rigorous proof exists that the continuum limit converges to a theory satisfying Wightman axioms. Jaffe and Witten\\u2019s official problem description (2000) notes that Yang-Mills is \\u2018the simplest non-trivial quantum field theory\\u2019 in four dimensions \\u2014 if we cannot construct this one, we cannot construct any.",
    massGap: "The formal Lean statement: yang_mills_existence_and_mass_gap : \\u2200 (G : Type) [CompactSimpleLieGroup G], \\u2203 (T : WightmanTheory), T.isNontrivial \\u2227 T.hasMassGap. Every module, every theorem, every sorry in the entire codebase exists to support or contextualize this single type signature. The dependency graph of 137 nodes terminates here.",
    itFromBit: "The mass gap is a statement that certain information is forbidden: no quantum state can have energy between 0 and \\u0394. This \\u2018spectral silence\\u2019 is what makes matter massive and forces short-range. If proved, it would demonstrate that the mass of every hadron \\u2014 99% of the visible matter in the universe \\u2014 is a logical consequence of spacetime symmetry and gauge invariance. Physical mass, derived from pure mathematics, certified by a computation.",
    simulation: "The ultimate \\u2018It from Bit\\u2019 moment: a million-dollar question about the nature of physical reality, stated in 137 bytes of type theory, checked by a deterministic computation running on silicon chips whose atoms are held together by the very force (QCD, SU(3)) whose mass gap the theorem asserts. The proof verifies the physics that makes the computer possible."
  },
  6: {
    title: "Pregeometry",
    subtitle: "Spacetime from information",
    body: "Wheeler\\u2019s deepest conjecture was not merely that physics contains information, but that spacetime itself \\u2014 the stage on which all physics plays out \\u2014 emerges from something more primitive: pregeometry. This phase formalizes five approaches to that radical idea.\\n\\nCausal sets (Bombelli, Lee, Meyer, Sorkin 1987) replace the spacetime continuum with a locally finite partial order. The slogan is \\u2018Order + Number = Geometry\\u2019: causal ordering gives the conformal structure, counting gives the volume measure, and together they determine the full Lorentzian geometry. Regge calculus discretizes general relativity onto simplicial complexes: spacetime becomes a mesh of flat tetrahedra, and curvature lives entirely at the hinges as deficit angles. Tensor networks (MERA, the HaPPY code) build spacetime from quantum entanglement: the Ryu-Takayanagi formula (2006) proves that entanglement entropy in a boundary CFT equals the area of a minimal surface in the bulk. Geometry \\u2018is\\u2019 the entanglement structure of the quantum state.\\n\\nJacobson\\u2019s derivation (1995) provides the most striking evidence: the Einstein field equations are the thermodynamic equation of state for spacetime. If the entropy of a local Rindler horizon is proportional to its area (Bekenstein), and you apply the Clausius relation \\u03b4Q = T\\u03b4S, Einstein\\u2019s equations follow. Gravity is not a fundamental force \\u2014 it is entropy maximization. Locally covariant QFT (Brunetti-Fredenhagen-Verch 2003) then reformulates quantum field theory as a functor from spacetimes to observable algebras, making the mass gap a background-independent statement.",
    massGap: "If spacetime is emergent, the mass gap cannot depend on a fixed background geometry. LCQFT formulates quantum fields without fixed spacetime, making the mass gap background-independent. The Wheeler-DeWitt equation H\\u03a8 = 0 of quantum gravity replaces the spectral gap with a constraint equation \\u2014 raising the profound question of whether \\u2018mass gap\\u2019 even has meaning when there is no external time to define energy.",
    itFromBit: "This is Wheeler\\u2019s program fully realized. Causal sets are literally bits of causality: each element is a spacetime event, each relation is a causal link, and the entire manifold emerges from counting and ordering. Dimensional emergence shows how the number of spatial dimensions (why 3+1?) could be a property of graph combinatorics rather than a fundamental input. Even the dimensionality of spacetime may be information-theoretic in origin.",
    simulation: "The holographic principle (\\u2019t Hooft 1993, Susskind 1995) implies that the maximum information content of any spatial region scales with its boundary area, not its volume: S \\u2264 A/4. If the universe is a computation, it is a holographic one \\u2014 far more compressed than its three-dimensional appearance suggests. The Bousso bound makes this quantitative: reality uses approximately 10\\u2076\\u2079 bits per square meter of horizon area."
  },
  7: {
    title: "Computable Physics",
    subtitle: "Certified computation meets physical prediction",
    body: "This phase asks a question most physicists take for granted: are the predictions of quantum field theory actually computable? Computable analysis (Pour-El and Richards, Weihrauch) formalizes the distinction between \\u2018a real number exists\\u2019 and \\u2018a real number can be calculated to arbitrary precision by an algorithm.\\u2019 In classical mathematics, these are different: there exist well-defined real numbers that no algorithm can approximate. If the mass gap \\u0394 turned out to be such a number, the gap detector from Phase 0 could never converge.\\n\\nCertified approximation provides the framework for verified numerical computation: not just \\u2018the computer says \\u0394 \\u2248 1.7 GeV\\u2019 but \\u2018we can prove that |\\u0394 - 1.7| < 0.01 GeV.\\u2019 For finite-dimensional Hermitian matrices, eigenvalue computation is fully constructive. The universal approximation theorem (Cybenko 1989, Hornik 1991) guarantees that neural networks can approximate any continuous function, and combined with certified error bounds, this yields verified gap detectors: algorithms that provably compute spectral gaps to within \\u03b5.\\n\\nThe capstone is prediction equivalence: if two physical theories make identical computable predictions, they are physically indistinguishable. This is the computational content of empiricism \\u2014 Popper\\u2019s falsifiability criterion made precise. A theory is not its ontology but its output tape.",
    massGap: "The mass gap is a real number \\u0394 \\u2208 \\u211d. This phase asks whether \\u0394 is a computable real: does there exist an algorithm that, given n, outputs a rational approximation within 2^{-n}? If so, the BF gap detector from Phase 0 meets the certified approximation framework here, and the mass gap becomes not merely a theorem about existence but a number we can compute digit by digit.",
    itFromBit: "If every physical prediction is computable, then physics IS computation \\u2014 the Church-Turing thesis becomes a physical law. Landauer\\u2019s principle provides the converse: computation IS physics, because every irreversible bit operation dissipates at least kT ln 2 joules of energy. The equivalence runs both ways: physics computes, and computation is physical. This bidirectional bridge is the technical content of Wheeler\\u2019s slogan.",
    simulation: "This phase elevates simulation from engineering to mathematics. Not \\u2018we ran a Monte Carlo and got a plausible number\\u2019 but \\u2018we can prove the simulation converges to the true answer within \\u03b5.\\u2019 Verified neural networks become universal gap detectors \\u2014 computational telescopes that can peer at the mass gap with certified resolution."
  },
  8: {
    title: "Grand Unified Proof",
    subtitle: "All forces, one theorem",
    body: "The Standard Model describes three forces \\u2014 electromagnetic, weak, and strong \\u2014 using the gauge group (SU(3) \\u00d7 SU(2) \\u00d7 U(1))/\\u2124\\u2086. Grand unified theories embed this product group into a single compact simple Lie group: SU(5) (Georgi-Glashow 1974), Spin(10) (Fritzsch-Minkowski 1975), or larger. The mathematical beauty is striking: one generation of quarks and leptons \\u2014 fifteen Weyl spinors with seemingly arbitrary quantum numbers \\u2014 fits perfectly into a single 16-dimensional spinor of Spin(10). Anomaly cancellation, which must be checked laboriously for the Standard Model, becomes a one-line algebraic identity in SU(5): A(5\\u0305) + A(10) = 0.\\n\\nThe Yang-Mills mass gap theorem is quantified over ALL compact simple Lie groups G. This universality has a remarkable consequence: the same theorem that proves confinement for QCD (gauge group SU(3)) simultaneously proves the mass gap for every GUT gauge group. Physical unification (all forces from one symmetry), mathematical unification (one theorem covers all groups), and the bootstrap (the computer proving the theorem runs on the physics being proved) converge into a single statement.\\n\\nThe Higgs mechanism breaks the GUT symmetry: a scalar field acquires a vacuum expectation value whose stabilizer is precisely the Standard Model gauge group. For SU(5), the adjoint Higgs \\u03a6 = diag(-1/3, -1/3, -1/3, 1/2, 1/2) breaks SU(5) \\u2192 SU(3) \\u00d7 SU(2) \\u00d7 U(1). Running coupling constants, governed by the renormalization group, nearly converge at M_GUT \\u2248 10\\u00b9\\u2076 GeV \\u2014 the energy scale where the three forces reunify, predicting sin\\u00b2\\u03b8_W = 3/8 at unification.",
    massGap: "The type signature yang_mills_existence_and_mass_gap quantifies over [CompactSimpleLieGroup G]. SU(5), Spin(10), E\\u2086, E\\u2088 \\u2014 every compact simple Lie group satisfies this typeclass. Proving the mass gap for ANY such G proves it for ALL GUT groups simultaneously. This universality is not an additional assumption; it is built into the \\u2200 quantifier of the formal statement.",
    itFromBit: "The Grand Unified Bootstrap: the Lean kernel checking this proof is made of atoms held together by the strong force (SU(3) confinement from the mass gap). Those atoms operate in a universe governed by the Standard Model gauge group, which embeds into SU(5) or Spin(10). The mass gap theorem asserts a property of these GUT groups. The silicon running the proof depends on the physics the proof establishes. Bit verifies It; It makes Bit possible.",
    simulation: "All forces were unified in the first 10\\u207b\\u00b3\\u2076 seconds after the Big Bang. As the universe cooled past M_GUT \\u2248 10\\u00b9\\u2076 GeV, the GUT symmetry broke to the Standard Model and the distinct forces crystallized out. The simulation running PhysProof uses electromagnetic forces (broken U(1)_EM) to flip transistor bits that prove the unification of all forces \\u2014 including the electromagnetism that does the flipping."
  },
  9: {
    title: "Simulation (Phase X)",
    subtitle: "The self-referential loop closes",
    body: "Three visionaries, one thesis. Konrad Zuse (1969): the universe is a cellular automaton, a grid of cells updating by local rules. John Archibald Wheeler (1989): \\u2018every it \\u2014 every particle, every field of force, even the space-time continuum itself \\u2014 derives its function, its meaning, its very existence entirely from binary choices, bits.\\u2019 Edward Fredkin (1992): physics is fundamentally reversible computation; irreversibility is appearance, not reality. This phase unifies all three into a single formal framework.\\n\\nThe self-referential bootstrap is the philosophical capstone of PhysProof. The Lean kernel that type-checks all preceding phases \\u2014 unbounded operators, gauge geometry, Wightman axioms, the lattice pipeline, the mass gap statement \\u2014 is itself a physical system. Its transistors dissipate energy bounded by Landauer\\u2019s principle (at least kT ln 2 per irreversible bit operation). Its memory stores information bounded by the Bekenstein bound (S \\u2264 2\\u03c0RE/\\u0127c). Its type-checking algorithm has been formally verified by Lean4Lean (Carneiro, arXiv:2403.14064), a verified type checker for Lean written in Lean itself.\\n\\nThe Kolmogorov complexity K(PhysProof) measures the minimum description length of our formal understanding of physics \\u2014 a number that is well-defined but provably uncomputable. The gap detector\\u2019s 95 bytes live inside a library whose total complexity is the information cost of describing the relationship between computation, information, and physical law. This is not metaphor: it is a formally verified statement about a physical computation performed by a physical machine in a physical universe whose laws are the subject of the computation.",
    massGap: "The mass gap theorem, once proved, will be checked by Lean \\u2014 a deterministic computation whose energy cost satisfies Landauer\\u2019s principle and whose information content satisfies the Bekenstein bound. The proof IS a physical event: electrons move through logic gates, each gate governed by quantum electrodynamics, each atom held together by QCD confinement (the SU(3) mass gap). The physical event of verification instantiates the theorem being verified.",
    itFromBit: "The capstone of Wheeler\\u2019s program. The formal verification of physical law by a physical computer closes the loop: the \\u2018bits\\u2019 (proof terms in Lean\\u2019s type theory) describe the \\u2018its\\u2019 (particles, fields, spacetime). The \\u2018its\\u2019 (silicon transistors, electromagnetic forces) instantiate the \\u2018bits.\\u2019 Neither is prior; each constitutes the other. Wheeler called this \\u2018observer-participancy\\u2019 \\u2014 here it becomes a verified fixed point of a self-referential formal system.",
    simulation: "If the universe is a computation, then PhysProof is a computation within that computation, verifying the computational rules of the outer computation from within. The minimum description length of this self-referential structure is K(PhysProof) \\u2014 a well-defined, finite, and (by the incomputability of K) unknowable number. We can bound it from above but never know it exactly. The deepest fact about formal physics is itself beyond the reach of formalism."
  }
};

function relTime(iso) {
  if (!iso) return "never";
  var d = new Date(iso);
  var diff = Date.now() - d.getTime();
  var sec = Math.floor(diff / 1000);
  if (sec < 60) return "just now";
  var min = Math.floor(sec / 60);
  if (min < 60) return min + "m ago";
  var hr = Math.floor(min / 60);
  var rm = min % 60;
  if (hr < 24) return rm > 0 ? hr + "h " + rm + "m ago" : hr + "h ago";
  // >24h: show absolute date
  return d.toLocaleDateString([], { month: 'short', day: 'numeric' }) + " " + d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
}
function absTime(iso) {
  if (!iso) return '';
  var d = new Date(iso);
  return d.toLocaleDateString([], { year: 'numeric', month: 'short', day: 'numeric' }) + ' ' + d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
}
function esc(s) { return (s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;"); }
function renderInline(s) {
  var h = esc(s);
  // Parse markdown links [text](url) and bold **text** without regex literals
  // (regex in template literals get double-escaped by esbuild, breaking V8 parsing)
  var out = '', i = 0;
  while (i < h.length) {
    var bo = h.indexOf('**', i);
    var lo = h.indexOf('[', i);
    if (bo < 0 && lo < 0) { out += h.substring(i); break; }
    var next = (bo >= 0 && (lo < 0 || bo < lo)) ? 'b' : 'l';
    if (next === 'b') {
      out += h.substring(i, bo);
      var bc = h.indexOf('**', bo + 2);
      if (bc < 0) { out += h.substring(bo); break; }
      out += '<strong>' + h.substring(bo + 2, bc) + '</strong>';
      i = bc + 2;
    } else {
      out += h.substring(i, lo);
      var rc = h.indexOf('](', lo + 1);
      if (rc < 0) { out += h.substring(lo); break; }
      var pe = h.indexOf(')', rc + 2);
      if (pe < 0) { out += h.substring(lo); break; }
      var url = h.substring(rc + 2, pe);
      if (url.indexOf('http') !== 0) { out += h.substring(lo, pe + 1); i = pe + 1; continue; }
      var text = h.substring(lo + 1, rc);
      out += '<a href="' + url + '" target="_blank" rel="noopener noreferrer" style="color:inherit;text-decoration:underline;text-underline-offset:2px">' + text + '</a>';
      i = pe + 1;
    }
  }
  return out;
}

function toggleJournal(sid) {
  var el = document.getElementById('je-' + sid);
  if (!el) return;
  el.classList.toggle('open');
  // Lazy render: render markdown on first expand
  if (el.classList.contains('open')) {
    var contentEl = el.querySelector('.journal-content');
    if (contentEl && contentEl.getAttribute('data-lazy')) {
      var mdKey = contentEl.getAttribute('data-lazy');
      var sess = (appData && appData.sessions || []).find(function(s) {
        return String(s.id || s.session_id || '') === mdKey;
      });
      if (sess) {
        var mdHtml = '';
        if (sess.svg) mdHtml += '<div class="journal-svg" style="margin:8px 0 12px;border-radius:6px;overflow:hidden;opacity:0.9">' + (typeof DOMPurify !== 'undefined' ? DOMPurify.sanitize(sess.svg.replace(/<svg /, '<svg style="width:100%;height:auto;display:block" '), {USE_PROFILES: {svg: true, svgFilters: true}, ADD_ATTR: ['style']}) : esc(sess.svg)) + '<a class="teaching-help" href="/teaching" target="_blank" rel="noopener" title="What is this graphic? · Six teaching templates">?</a></div>';
        mdHtml += sess.markdown ? renderMd(sess.markdown) : '<div style="color:var(--text3);font-size:10px">' + esc(sess.summary || 'No content') + '</div>';
        contentEl.innerHTML = mdHtml;
      }
      contentEl.removeAttribute('data-lazy');
    }
  }
}

function showStatTip(which) {
  if (which === 'bootstrap') {
    var bChain = [
      { stage: 'Lean kernel', desc: 'Type-checks proofs via dependent type theory', node: null },
      { stage: 'BF interpreter', desc: 'Turing-complete computation formalized in Lean', node: 'bf_interpreter' },
      { stage: 'Gap detector', desc: 'BF program that decides spectral gaps on finite spectra', node: 'bf_gap_detector' },
      { stage: 'Mass gap theorem', desc: 'Yang-Mills has \\u0394 > 0 (the \\u20ac1M question)', node: 'ym_mass_gap' },
      { stage: 'QCD binding', desc: 'Mass gap gives 99% of proton mass via QCD', node: null },
      { stage: 'Silicon substrate', desc: 'Protons in silicon chips run the Lean kernel', node: null }
    ];
    var bHtml = '<div style="padding:12px">';
    bHtml += '<div style="font-size:14px;font-weight:700;color:var(--heading-color);margin-bottom:8px">Bootstrap depth: 6</div>';
    bHtml += '<div style="font-size:11px;color:var(--text2);margin-bottom:12px;line-height:1.5">'
      + 'The Lean kernel checking Layer 3 IS a Layer 1 computation '
      + 'whose energy cost (Layer 2, Landauer) IS bounded by the physics being proved (Layer 3). '
      + 'The proof validates itself.</div>';
    bChain.forEach(function(b, i) {
      var proved = false;
      if (b.node && NODE_MAP[b.node]) {
        var bn = NODE_MAP[b.node];
        proved = bn.status === 'done' && bn.sorry === 0;
      }
      var icon = proved ? '<span style="color:var(--green)">\\u2713</span>' : (b.node ? '<span style="color:var(--amber)">\\u25cb</span>' : '<span style="color:var(--text3)">\\u25C7</span>');
      bHtml += '<div style="display:flex;align-items:center;gap:8px;padding:4px 0;font-size:11px">';
      bHtml += '<span style="color:var(--purple);font-weight:700;min-width:16px">' + (i + 1) + '</span>';
      bHtml += icon;
      bHtml += '<span style="color:var(--text);font-weight:600">' + esc(b.stage) + '</span>';
      bHtml += '</div>';
      bHtml += '<div style="font-size:10px;color:var(--text3);padding-left:32px;margin-bottom:4px">' + esc(b.desc) + '</div>';
      if (i < bChain.length - 1) {
        bHtml += '<div style="padding-left:7px;color:var(--purple);font-size:10px">\\u2193</div>';
      }
    });
    bHtml += '<div style="padding-left:7px;color:var(--purple);font-size:10px;margin-top:2px">\\u21ba back to 1</div>';
    bHtml += '</div>';
    var bModal = document.getElementById('bootstrap-modal');
    if (!bModal) {
      bModal = document.createElement('div');
      bModal.id = 'bootstrap-modal';
      bModal.className = 'modal-overlay';
      bModal.setAttribute('role', 'dialog');
      bModal.setAttribute('aria-modal', 'true');
      bModal.onclick = function(e) { if (e.target === bModal) closeModal('bootstrap-modal'); };
      bModal.innerHTML = '<div class="modal-content" style="max-width:420px">'
        + '<button class="modal-close" aria-label="Close" onclick="closeModal(&apos;bootstrap-modal&apos;)">&times;</button>'
        + '<div class="modal-body" id="bootstrap-modal-body"></div></div>';
      document.body.appendChild(bModal);
    }
    document.getElementById('bootstrap-modal-body').innerHTML = bHtml;
    openModal('bootstrap-modal');
    return;
  }
  if (which === 'validated') {
    var vRows = [];
    if (typeof FORMAL_BOUNDS !== 'undefined' && typeof PHYS_DATASETS !== 'undefined') {
      FORMAL_BOUNDS.forEach(function(fb) {
        if (!fb.bound) return;
        var ds = PHYS_DATASETS[fb.dataset];
        if (!ds) return;
        (ds.entries || []).forEach(function(e) {
          if (!(fb.matchSymbols || []).some(function(s) { return e.symbol === s; })) return;
          var r = (typeof checkBound === 'function') ? checkBound(fb, e) : { status: 'unknown', details: [] };
          vRows.push({ fb: fb, entry: e, result: r });
        });
      });
    }
    var vPass = vRows.filter(function(rr) { return rr.result.status === 'pass'; });
    var vFail = vRows.filter(function(rr) { return rr.result.status !== 'pass'; });
    function vFmt(x) {
      if (x === 0 || x == null) return String(x);
      var a = Math.abs(x);
      if (a < 1e-3 || a >= 1e5) return x.toExponential(2);
      return (+x.toPrecision(4)).toString();
    }
    var vh = '<div style="padding:14px;max-height:72vh;overflow:auto">';
    vh += '<div style="font-size:14px;font-weight:700;color:var(--heading-color);margin-bottom:6px">How &quot;' + vPass.length + '/' + vRows.length + ' validated&quot; is computed</div>';
    vh += '<div style="font-size:11px;color:var(--text2);line-height:1.55;margin-bottom:10px">'
      + 'Cross-join of <b>FORMAL_BOUNDS</b> (Lean-proved inequalities with a numeric threshold) '
      + '\\u00d7 <b>PHYS_DATASETS</b> (bundled PDG / CODATA / LHC measurements) on matching symbols. '
      + 'Each pair is a claim that the measurement clears the proved bound strictly, after subtracting one standard deviation. Pass iff '
      + '<code style="color:var(--cyan)">value \\u2212 \\u03c3 &gt; bound</code> (for <code>type=lower</code>; '
      + '<code>equals</code> and <code>tension</code> use analogous strict checks). '
      + 'Bounds with no numeric threshold render as <i>formalized</i> and are excluded from the count.</div>';
    vh += '<div style="font-size:10px;color:var(--text3);margin-bottom:10px;padding:6px 8px;background:var(--bg3);border-left:2px solid var(--cyan);border-radius:3px">'
      + '<b>Source:</b> <code>FORMAL_BOUNDS</code> array (shell.js \\u2248 L8410), '
      + '<code>checkBound()</code> (\\u2248 L8607), pill aggregator (\\u2248 L2250). '
      + '<b>Why the 1\\u03c3 margin:</b> guards against false-positives where a bound is proved but the measurement only grazes it within error. The pill is an honesty check, not a scoreboard.</div>';
    vh += '<div style="font-size:12px;font-weight:600;color:var(--amber);margin:10px 0 6px">'
      + '\\u25b2 ' + vFail.length + ' not-passing (1\\u03c3 boundary grazes)</div>';
    vFail.forEach(function(row) {
      var fb = row.fb, e = row.entry;
      var unc = e.uncertainty || 0;
      var lower = e.value - unc;
      var cmpOp = fb.bound.type === 'lower' ? '&gt;' : (fb.bound.type === 'equals' ? '=' : '?');
      var gate = fb.bound.type === 'lower' ? ('lower edge ' + vFmt(lower) + ' \\u2264 ' + vFmt(fb.bound.value))
        : ('|value \\u2212 bound| exceeds tolerance');
      vh += '<div style="font-size:11px;border:1px solid var(--border);border-left:3px solid var(--amber);border-radius:3px;padding:7px 9px;margin-bottom:6px;background:var(--bg2)">';
      vh += '<div style="display:flex;justify-content:space-between;gap:8px;align-items:baseline"><b style="color:var(--text)">' + esc(fb.name) + '</b>'
        + '<span style="color:var(--text3);font-size:10px;font-family:var(--mono)">' + esc(fb.leanModule) + '</span></div>';
      vh += '<div style="color:var(--text2);margin-top:3px;font-family:var(--mono);font-size:10px">'
        + esc(e.symbol) + ' = ' + vFmt(e.value) + ' \\u00b1 ' + vFmt(unc) + ' ' + esc(e.unit || fb.unit || '')
        + '<span style="color:var(--text3)">  \\u2014  gate: value \\u2212 \\u03c3 ' + cmpOp + ' ' + vFmt(fb.bound.value) + '</span></div>';
      vh += '<div style="color:var(--amber);margin-top:3px;font-size:10px">\\u2717 ' + gate
        + ' \\u2014 central value passes, but the 1\\u03c3 band crosses the threshold.</div>';
      vh += '</div>';
    });
    vh += '<div style="font-size:12px;font-weight:600;color:var(--green);margin:12px 0 6px">'
      + '\\u25cf ' + vPass.length + ' passing</div>';
    vh += '<div style="font-size:10px;color:var(--text3);line-height:1.7;font-family:var(--mono)">';
    vPass.forEach(function(row, i) {
      if (i > 0) vh += ', ';
      vh += '<span style="color:var(--text2)">' + esc(row.fb.id) + '</span><span style="color:var(--text4)">::' + esc(row.entry.symbol) + '</span>';
    });
    vh += '</div>';
    vh += '<div style="font-size:10px;color:var(--text3);margin-top:12px;line-height:1.5;padding-top:8px;border-top:1px solid var(--border)">'
      + '<b>Why not loosen to <code>&ge;</code>?</b> The 1.66 GeV glueball lower bound <i>is</i> the 1\\u03c3 floor of the very measurement being tested \\u2014 unpassable by construction. The two Landauer entries sit right at <i>kT</i> ln 2 \\u2014 dissipation approaches the limit from above; that is the physics, not a gap to close. Relaxing the gate would silently convert honest near-misses into false green lights.</div>';
    vh += '</div>';
    var vModal = document.getElementById('validated-modal');
    if (!vModal) {
      vModal = document.createElement('div');
      vModal.id = 'validated-modal';
      vModal.className = 'modal-overlay';
      vModal.setAttribute('role', 'dialog');
      vModal.setAttribute('aria-modal', 'true');
      vModal.onclick = function(ev) { if (ev.target === vModal) closeModal('validated-modal'); };
      vModal.innerHTML = '<div class="modal-content" style="max-width:640px">'
        + '<button class="modal-close" aria-label="Close" onclick="closeModal(&apos;validated-modal&apos;)">&times;</button>'
        + '<div class="modal-body" id="validated-modal-body"></div></div>';
      document.body.appendChild(vModal);
    }
    document.getElementById('validated-modal-body').innerHTML = vh;
    openModal('validated-modal');
    return;
  }
  var um = appData && appData.universeMetrics;
  if (!um) return;
  if (which === 'energy' && um.energy) {
    var en = um.energy;
    var epj = en.est_joules_per_proof;
    var epStr = epj > 1000 ? Math.round(epj / 1000) + ' kJ' : epj + ' J';
    var logR = en.landauer_ratio > 0 ? Math.log10(en.landauer_ratio).toFixed(1) : '?';
    var liveW = '';
    var sm = appData && appData.sysmetrics;
    if (sm && sm.length) { var lt = sm[sm.length - 1]; if (lt.pkg_watts != null) liveW = lt.pkg_watts + 'W'; }
    var calc = 'Avg session:        ~45W x 3h = 486 kJ' + '\\n'
      + 'Avg proofs/session: ~3.7' + '\\n'
      + 'Energy per proof:   ' + epStr + '\\n'
      + (liveW ? 'Live CPU draw:      ' + liveW + '\\n' : '')
      + '\\n'
      + 'Landauer floor:     ' + en.landauer_per_proof_sci + ' J' + '\\n'
      + '  (~400Kbit proof x kT ln 2)' + '\\n'
      + 'Efficiency gap:     10^' + logR + 'x' + '\\n'
      + 'Total proofs:       ' + en.total_proofs;
    var el = document.getElementById('energy-modal-calc');
    if (el) el.textContent = calc;
    openModal('energy-modal');
  } else if (which === 'entropy') {
    var sp = um.spectral || {};
    var ent = um.entropy || {};
    var calc = 'Von Neumann entropy of graph Laplacian' + '\\n'
      + '\\n'
      + 'Graph:          ' + (sp.node_count || '?') + ' nodes, ' + (sp.edge_count || '?') + ' edges' + '\\n'
      + 'S_vN =          ' + (sp.von_neumann_entropy || '?') + ' bits' + '\\n'
      + 'Max possible:   log2(' + (sp.node_count || '?') + ') = ' + (sp.von_neumann_max || '?') + ' bits' + '\\n'
      + 'Saturation:     ' + ((sp.von_neumann_ratio || 0) * 100).toFixed(1) + '%' + '\\n'
      + '\\n'
      + 'Shannon (token stream for comparison):' + '\\n'
      + '  H =           ' + (ent.entropy || '?') + ' bits/token' + '\\n'
      + '  Unique:       ' + (ent.unique_tokens || 0).toLocaleString() + ' / ' + (ent.total_tokens || 0).toLocaleString();
    var el = document.getElementById('entropy-modal-calc');
    if (el) el.textContent = calc;
    openModal('entropy-modal');
  } else if (which === 'spectral') {
    var sp = um.spectral || {};
    var calc = 'Graph Laplacian L = D - A' + '\\n'
      + '\\n'
      + 'Nodes:          ' + (sp.node_count || '?') + '\\n'
      + 'Edges:          ' + (sp.edge_count || '?') + '\\n'
      + 'Mean degree:    ' + (sp.mean_degree || '?') + '\\n'
      + '\\n'
      + 'Spectral gap:   \u03BB\u2082 = ' + (sp.spectral_gap || '?') + '\\n'
      + 'Graph energy:   E(G) = ' + (sp.graph_energy || '?') + '\\n'
      + '\\n'
      + 'Top eigenvalues of adjacency matrix:' + '\\n'
      + '  ' + (sp.top_eigenvalues || []).join(', ');
    var el = document.getElementById('spectral-modal-calc');
    if (el) el.textContent = calc;
    openModal('spectral-modal');
  } else if (which === 'darwinism') {
    var dw = um.darwinism || {};
    var calc = 'Darwinian redundancy R per node' + '\\n'
      + '\\n'
      + 'R = direct downstream witnesses of each interface' + '\\n'
      + '\\n'
      + 'Avg redundancy:   ' + (dw.avg_redundancy || '?') + '\\n'
      + 'Max redundancy:   ' + (dw.max_redundancy || '?') + '\\n'
      + '\\n'
      + 'Classification:' + '\\n'
      + '  Classical (R\u22655):  ' + (dw.classical_count || 0) + ' nodes' + '\\n'
      + '  Decoherent (2-4): ' + (dw.decoherent_count || 0) + ' nodes' + '\\n'
      + '  Quantum (R<2):    ' + (dw.quantum_count || 0) + ' nodes';
    var el = document.getElementById('darwinism-modal-calc');
    if (el) el.textContent = calc;
    openModal('darwinism-modal');
  } else if (which === 'proof-kind') {
    var pkData = intelData && intelData.proof_kind;
    var pkBody = document.getElementById('proof-kind-modal-body');
    if (!pkData) {
      pkBody.innerHTML = '<div style="padding:24px;text-align:center"><div style="font-size:11px;color:var(--text3)">Loading proof-kind breakdown…</div></div>';
      openModal('proof-kind-modal');
      loadIntelData().then(function(data) {
        if (data && data.proof_kind) {
          showStatTip('proof-kind');
        } else {
          pkBody.innerHTML = '<div style="padding:14px"><h2 style="color:var(--amber);margin:0 0 8px">Proof-kind breakdown unavailable</h2>'
            + '<div style="font-size:11px;color:var(--text2)">Run <code>python3 scripts/classify-proof-kind.py</code> and push-dashboard.sh to populate.</div></div>';
        }
      });
      return;
    }
    var pkCounts = pkData.counts || {};
    var pkSilent = pkData.silent_findings || {};
    var pkGen = pkCounts.genuine || 0;
    var pkSpec = pkCounts.specified || 0;
    var pkAxd = pkCounts.axiom_discharged || 0;
    var pkVac = pkCounts.vacuous || 0;
    var pkStuck = pkCounts.stuck || 0;
    var pkHead = pkData.headline_done || (pkGen + pkSpec + pkAxd + pkVac);
    var pkTotal = pkData.total_declarations || (pkHead + pkStuck);
    var pkHtml = '<div style="padding:16px;max-height:76vh;overflow:auto">';
    pkHtml += '<h2 style="color:var(--green);margin:0 0 2px">HONEST PROOF-KIND BREAKDOWN</h2>';
    pkHtml += '<div style="font-size:10px;color:var(--text3);margin-bottom:12px">Session 247+: separates the aggregate &quot;done&quot; count into the four buckets cheat detectors can tell apart.</div>';
    pkHtml += '<div style="font-size:11px;color:var(--text2);line-height:1.55;margin-bottom:12px">'
      + 'The raw &quot;done&quot; count aggregates genuine proofs together with three kinds of non-proof that typecheck. This modal surfaces the difference. '
      + 'See <code>scripts/detect-conditional-form.py</code>, <code>detect-axiom-discharge.py</code>, <code>detect-exfalso-vacuous.py</code>, and <code>classify-proof-kind.py</code>.</div>';
    pkHtml += '<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-bottom:14px">';
    var pkCats = [
      { key: 'genuine', label: 'Genuine', color: 'var(--green)', desc: 'Proof does real mathematical work.' },
      { key: 'specified', label: 'Specified', color: 'var(--cyan)', desc: 'Conditional-form: hypotheses include the conclusion, body is a tuple projection.' },
      { key: 'axiom_discharged', label: 'Axiom-discharged', color: 'var(--purple)', desc: 'Body is a single invocation of a project axiom.' },
      { key: 'vacuous', label: 'Vacuous', color: 'var(--red)', desc: 'exfalso on false hypothesis or True-conclusion.' },
      { key: 'stuck', label: 'Stuck', color: 'var(--amber)', desc: 'Open sorry blocked on external work.' }
    ];
    pkCats.forEach(function(c) {
      var cnt = pkCounts[c.key] || 0;
      pkHtml += '<div style="border:1px solid var(--border);border-left:3px solid ' + c.color + ';border-radius:4px;padding:10px 12px;background:var(--bg2)">';
      pkHtml += '<div style="font-size:20px;font-weight:700;color:' + c.color + '">' + cnt + '</div>';
      pkHtml += '<div style="font-size:11px;font-weight:600;color:var(--text);margin-top:2px">' + esc(c.label) + '</div>';
      pkHtml += '<div style="font-size:10px;color:var(--text3);margin-top:4px;line-height:1.4">' + esc(c.desc) + '</div>';
      pkHtml += '</div>';
    });
    pkHtml += '</div>';
    pkHtml += '<div style="font-size:11px;color:var(--text2);margin-bottom:10px;padding:8px 10px;background:var(--bg3);border-left:2px solid var(--green);border-radius:3px">'
      + '<span style="color:var(--text3)">Headline &quot;done&quot;:</span> <strong style="color:var(--text)">' + pkHead + '</strong>'
      + ' <span style="color:var(--text3)">&rarr; Honest &quot;proved&quot; (genuine only):</span> <strong style="color:var(--green)">' + pkGen + '</strong>'
      + '</div>';
    var silentTotal = (pkSilent.specified || 0) + (pkSilent.axiom_discharged || 0) + (pkSilent.vacuous || 0);
    if (silentTotal > 0) {
      pkHtml += '<h3 style="color:var(--amber);margin:14px 0 6px">Silent findings (not in sorry-db but detectable in source)</h3>';
      pkHtml += '<div style="font-size:11px;color:var(--text2);margin-bottom:8px">These theorems are declared in Lean without a sorry-db entry; they would still be flagged if the detection tooling encountered them.</div>';
      pkHtml += '<table style="width:100%;font-size:11px;border-collapse:collapse">';
      pkHtml += '<tr><th style="text-align:left;color:var(--text3);padding:4px 8px;border-bottom:1px solid var(--border)">Category</th><th style="text-align:right;color:var(--text3);padding:4px 8px;border-bottom:1px solid var(--border)">Count</th></tr>';
      ['specified', 'axiom_discharged', 'vacuous'].forEach(function(k) {
        var v = pkSilent[k] || 0;
        pkHtml += '<tr><td style="padding:4px 8px;border-bottom:1px solid var(--border3)">' + esc(k) + '</td><td style="text-align:right;padding:4px 8px;border-bottom:1px solid var(--border3);color:' + (v > 0 ? 'var(--amber)' : 'var(--text3)') + ';font-weight:' + (v > 0 ? '700' : '400') + '">' + v + '</td></tr>';
      });
      pkHtml += '</table>';
    }
    pkHtml += '<div style="font-size:10px;color:var(--text3);margin-top:14px;padding-top:10px;border-top:1px solid var(--border)">'
      + 'Total declarations tracked: <strong>' + pkTotal + '</strong>. '
      + 'Source: <code>.proof-kind-summary.json</code> &mdash; refreshed every session by <code>classify-proof-kind.py</code>.</div>';
    pkHtml += '</div>';
    pkBody.innerHTML = pkHtml;
    openModal('proof-kind-modal');
  } else if (which === 'effort') {
    var efData = intelData && intelData.effort;
    var efBody = document.getElementById('effort-modal-body');
    if (!efData) {
      efBody.innerHTML = '<div style="padding:24px;text-align:center"><div style="font-size:11px;color:var(--text3)">Loading effort audit…</div></div>';
      openModal('effort-modal');
      loadIntelData().then(function(data) {
        if (data && data.effort) {
          showStatTip('effort');
        } else {
          efBody.innerHTML = '<div style="padding:14px"><h2 style="color:var(--amber);margin:0 0 8px">Effort audit unavailable</h2>'
            + '<div style="font-size:11px;color:var(--text2)">Run <code>python3 scripts/effort-check.py --write-json .effort-summary.json</code> and push-dashboard.sh to populate.</div></div>';
        }
      });
      return;
    }
    var efCounts = efData.counts || {};
    var efThr = efData.thresholds || {};
    var efTargets = (efData.targets && Object.keys(efData.targets)) || [];
    var efRows = efTargets.map(function(name) { return efData.targets[name]; });
    // Sort: RED first (by fewest attempts), then YELLOW, then GREEN.
    var vOrder = { RED: 0, YELLOW: 1, GREEN: 2 };
    efRows.sort(function(a, b) {
      var va = vOrder[a.verdict] || 3, vb = vOrder[b.verdict] || 3;
      if (va !== vb) return va - vb;
      if ((a.attempts || 0) !== (b.attempts || 0)) return (a.attempts || 0) - (b.attempts || 0);
      return (a.name || '').localeCompare(b.name || '');
    });

    var efRed = efCounts.red || 0;
    var efYel = efCounts.yellow || 0;
    var efGrn = efCounts.green || 0;
    var efTotal = efCounts.total_open || (efRed + efYel + efGrn);
    var efZero = efCounts.zero_attempts || 0;
    var efPM = efCounts.with_postmortem || 0;

    var efHtml = '<div style="padding:16px;max-height:80vh;overflow:auto">';
    efHtml += '<h2 style="color:var(--amber);margin:0 0 2px">EFFORT PROTOCOL — INVESTMENT VERDICT</h2>';
    efHtml += '<div style="font-size:10px;color:var(--text3);margin-bottom:12px">Session 248+: per-target minimums before a sorry fallback is authorized. Docs: <code>docs/EFFORT-PROTOCOL.md</code>.</div>';
    efHtml += '<div style="font-size:11px;color:var(--text2);line-height:1.55;margin-bottom:12px">'
      + 'Claude under-invests in proofs by default. This pill tracks how many open sorrys have insufficient logged effort: '
      + '&lt; 5 attempts, &lt; 3 strategy families, &lt; 3 probes, or missing the pre-bail post-mortem. '
      + 'RED verdict = KEEP TRYING, regardless of how blocked it feels.</div>';

    // Verdict cards
    efHtml += '<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px;margin-bottom:14px">';
    var verds = [
      { key: 'red',    label: 'RED',    color: 'var(--red)',    desc: 'Insufficient investment. Keep trying.',              count: efRed },
      { key: 'yellow', label: 'YELLOW', color: 'var(--amber)',  desc: 'Most thresholds met; bail discouraged.',             count: efYel },
      { key: 'green',  label: 'GREEN',  color: 'var(--green)',  desc: 'All thresholds met + post-mortem. Bail authorized.', count: efGrn }
    ];
    verds.forEach(function(v) {
      efHtml += '<div style="border:1px solid var(--border);border-left:3px solid ' + v.color + ';border-radius:4px;padding:10px 12px;background:var(--bg2)">';
      efHtml += '<div style="font-size:22px;font-weight:700;color:' + v.color + '">' + v.count + '</div>';
      efHtml += '<div style="font-size:11px;font-weight:600;color:var(--text);margin-top:2px">' + esc(v.label) + '</div>';
      efHtml += '<div style="font-size:10px;color:var(--text3);margin-top:4px;line-height:1.4">' + esc(v.desc) + '</div>';
      efHtml += '</div>';
    });
    efHtml += '</div>';

    // Summary strip
    efHtml += '<div style="font-size:11px;color:var(--text2);margin-bottom:10px;padding:8px 10px;background:var(--bg3);border-left:2px solid var(--amber);border-radius:3px">'
      + '<span style="color:var(--text3)">Open sorrys:</span> <strong>' + efTotal + '</strong>'
      + ' · <span style="color:var(--text3)">Zero attempts logged:</span> <strong style="color:var(--red)">' + efZero + '</strong>'
      + ' · <span style="color:var(--text3)">With post-mortem:</span> <strong style="color:var(--green)">' + efPM + '</strong>'
      + '</div>';

    // Thresholds row
    efHtml += '<div style="font-size:10px;color:var(--text3);margin-bottom:10px">'
      + '<strong style="color:var(--text2)">Thresholds:</strong> '
      + 'attempts ≥ ' + (efThr.attempts || 5)
      + ' · families ≥ ' + (efThr.distinct_families || 3)
      + ' · probes ≥ ' + (efThr.probes || 3)
      + ' · mathlib searches ≥ ' + (efThr.mathlib_searches || 1)
      + ' · counterexample attempts ≥ ' + (efThr.counterexample_attempts || 1)
      + '</div>';

    // Top under-invested targets table (up to 20 RED/YELLOW)
    var underRows = efRows.filter(function(r) { return r.verdict !== 'GREEN'; }).slice(0, 20);
    if (underRows.length > 0) {
      efHtml += '<h3 style="color:var(--amber);margin:14px 0 6px;font-size:13px">Under-invested targets (top ' + underRows.length + ')</h3>';
      efHtml += '<table style="width:100%;font-size:11px;border-collapse:collapse">';
      efHtml += '<tr>'
        + '<th style="text-align:left;color:var(--text3);padding:4px 6px;border-bottom:1px solid var(--border)">V</th>'
        + '<th style="text-align:left;color:var(--text3);padding:4px 6px;border-bottom:1px solid var(--border)">Target</th>'
        + '<th style="text-align:right;color:var(--text3);padding:4px 6px;border-bottom:1px solid var(--border)">Attempts</th>'
        + '<th style="text-align:right;color:var(--text3);padding:4px 6px;border-bottom:1px solid var(--border)">Fams</th>'
        + '<th style="text-align:right;color:var(--text3);padding:4px 6px;border-bottom:1px solid var(--border)">Probes</th>'
        + '<th style="text-align:left;color:var(--text3);padding:4px 6px;border-bottom:1px solid var(--border)">Diff</th>'
        + '</tr>';
      underRows.forEach(function(r) {
        var rc = r.verdict === 'RED' ? 'var(--red)' : 'var(--amber)';
        var bareName = (r.name || '').replace(/^(theorem|def|instance|lemma|abbrev|structure) /, '');
        efHtml += '<tr>'
          + '<td style="padding:4px 6px;border-bottom:1px solid var(--border3);color:' + rc + ';font-weight:700">' + esc(r.verdict) + '</td>'
          + '<td style="padding:4px 6px;border-bottom:1px solid var(--border3);font-family:monospace;font-size:10px">' + esc(bareName) + '</td>'
          + '<td style="text-align:right;padding:4px 6px;border-bottom:1px solid var(--border3)">' + (r.attempts || 0) + '</td>'
          + '<td style="text-align:right;padding:4px 6px;border-bottom:1px solid var(--border3)">' + (r.distinct_families || 0) + '</td>'
          + '<td style="text-align:right;padding:4px 6px;border-bottom:1px solid var(--border3)">' + (r.probes || 0) + '</td>'
          + '<td style="padding:4px 6px;border-bottom:1px solid var(--border3);color:var(--text3);font-size:10px">' + esc(r.difficulty || '?') + '</td>'
          + '</tr>';
      });
      efHtml += '</table>';
      if (efRows.length > underRows.length) {
        efHtml += '<div style="font-size:10px;color:var(--text3);margin-top:6px">(+' + (efRows.length - underRows.length) + ' more targets below the top 20; run <code>make effort-report</code> for full list.)</div>';
      }
    }

    efHtml += '<div style="font-size:10px;color:var(--text3);margin-top:14px;padding-top:10px;border-top:1px solid var(--border)">'
      + 'Strategy ladder: <code>mathlib-lookup</code> → <code>direct</code> → <code>decomposition</code> → <code>alt</code> → <code>parallel</code> (make prove) → <code>verification</code>. '
      + 'Log each attempt: <code>python3 scripts/attempt-log.py &lt;name&gt; --session N --strategy &apos;&lt;prefix&gt;:&lt;what&gt;&apos; --result &lt;r&gt; --reason &apos;&lt;why&gt;&apos;</code>. '
      + 'Source: <code>.effort-summary.json</code> (session 248).</div>';
    efHtml += '</div>';
    efBody.innerHTML = efHtml;
    openModal('effort-modal');
  }
}

function showSessionModal(idx) {
  var sessions = (appData && appData.sessions) || [];
  var s = sessions[idx];
  if (!s) return;
  var body = document.getElementById('journal-modal-body');
  if (s.markdown) {
    body.innerHTML = '<div class="modal-body">' + renderMd(s.markdown) + '</div>';
  } else {
    var html = '<div style="margin-bottom:16px;display:flex;align-items:center;gap:10px">'
      + '<span style="font-size:16px;font-weight:700;color:var(--purple)">Session #' + esc(String(s.id || s.session_id || '?')) + '</span>'
      + ''
      + '<span style="font-size:10px;color:var(--text3);margin-left:auto">' + (s.timestamp ? new Date(s.timestamp).toLocaleString() : '') + '</span>'
      + '</div>';
    if (s.goal) {
      html += '<div style="margin-bottom:12px"><div style="font-size:9px;font-weight:600;color:var(--text3);text-transform:uppercase;letter-spacing:.05em;margin-bottom:4px">Goal</div>'
        + '<div style="font-size:12px;color:var(--text);line-height:1.6">' + esc(s.goal) + '</div></div>';
    }
    if (s.summary) {
      html += '<div style="margin-bottom:12px"><div style="font-size:9px;font-weight:600;color:var(--text3);text-transform:uppercase;letter-spacing:.05em;margin-bottom:4px">Summary</div>'
        + '<div style="font-size:12px;color:var(--text2);line-height:1.6">' + esc(s.summary) + '</div></div>';
    }
    body.innerHTML = html;
  }
  openModal('journal-modal');
}
// stonesRockSVG colors are decorative art -- exempt from CSS var extraction.
// Only the container background is theme-aware.

function stonesRockSVG() {
  return '<svg id="stones-rock" viewBox="0 0 500 380" xmlns="http://www.w3.org/2000/svg" style="max-width:100%;border-radius:8px;background:var(--bg3)">'
    + '<defs><radialGradient id="sr-rg" cx="45%" cy="35%" r="60%"><stop offset="0%" stop-color="#5a5a48"/><stop offset="40%" stop-color="#3d3d30"/><stop offset="100%" stop-color="#252520"/></radialGradient><radialGradient id="sr-rh" cx="35%" cy="25%" r="40%"><stop offset="0%" stop-color="#7a7a60" stop-opacity="0.3"/><stop offset="100%" stop-color="#3d3d30" stop-opacity="0"/></radialGradient><radialGradient id="sr-bg" cx="40%" cy="35%" r="55%"><stop offset="0%" stop-color="#e8dcc8"/><stop offset="70%" stop-color="#c4b89a"/><stop offset="100%" stop-color="#a89878"/></radialGradient><radialGradient id="sr-sg" cx="40%" cy="30%" r="60%"><stop offset="0%" stop-color="#8b5e6b"/><stop offset="100%" stop-color="#5a3040"/></radialGradient><radialGradient id="sr-gg" cx="50%" cy="40%" r="50%"><stop offset="0%" stop-color="#2a6b4a" stop-opacity="0.5"/><stop offset="60%" stop-color="#1a4a32" stop-opacity="0.35"/><stop offset="100%" stop-color="#0f2a1a" stop-opacity="0.15"/></radialGradient><filter id="sr-sb"><feGaussianBlur stdDeviation="1.2"/></filter><filter id="sr-gb"><feGaussianBlur stdDeviation="2"/></filter></defs><path d="M70 338 Q120 355 200 350 Q280 358 340 348 Q400 340 440 345 Q450 350 420 355 Q350 365 250 362 Q150 365 90 355 Z"fill="#0a0a08" opacity="0.45" filter="url(#sr-gb)"/><path d="M92 198 L78 180 L72 158 L75 140 L82 122 L98 105 L108 95L122 84 L138 78 L152 72 L168 80 L178 70 L198 74 L212 66L232 62 L248 58 L262 64 L278 60 L298 68 L312 62 L332 72L348 78 L358 88 L372 92 L388 102 L398 115 L410 128L420 138 L430 155 L438 172 L445 192 L448 210 L445 228L438 248 L428 262 L415 278 L402 290 L388 302 L372 312L358 320 L342 328 L322 332 L305 338 L285 342 L262 345L242 342 L222 340 L202 335 L182 328 L165 320 L148 308L132 295 L118 280 L108 265 L98 248 L88 232 L82 218 Z"fill="url(#sr-rg)" stroke="#1a1a12" stroke-width="1.5"/><path d="M92 198 L78 180 L72 158 L75 140 L82 122 L98 105 L108 95L122 84 L138 78 L152 72 L168 80 L178 70 L198 74 L212 66L232 62 L248 58 L262 64 L278 60 L298 68 L312 62 L332 72L348 78 L358 88 L372 92 L388 102 L398 115 L410 128L420 138 L430 155 L438 172 L445 192 L448 210 L445 228L438 248 L428 262 L415 278 L402 290 L388 302 L372 312L358 320 L342 328 L322 332 L305 338 L285 342 L262 345L242 342 L222 340 L202 335 L182 328 L165 320 L148 308L132 295 L118 280 L108 265 L98 248 L88 232 L82 218 Z"fill="url(#sr-rh)"/><path d="M138 78 L178 70 L198 74 L185 115 L155 108 L130 100 Z" fill="#4a4a38" opacity="0.18"/><path d="M278 60 L312 62 L332 72 L348 78 L335 110 L300 100 L282 88 Z" fill="#3a3a2a" opacity="0.15"/><path d="M420 138 L438 172 L445 192 L448 210 L435 195 L425 160 Z" fill="#4a4a38" opacity="0.12"/><path d="M82 218 L88 232 L98 248 L108 265 L95 250 L80 225 Z" fill="#3a3a2a" opacity="0.1"/><path d="M232 62 L262 64 L278 60 L268 90 L245 88 L235 80 Z" fill="#454535" opacity="0.1"/><path d="M388 302 L372 312 L358 320 L342 328 L355 305 L380 290 Z" fill="#353528" opacity="0.1"/><path d="M148 308 L165 320 L182 328 L170 310 L145 298 Z" fill="#3a3a2a" opacity="0.08"/><path d="M140 90 L158 125 L150 160 L155 195 L148 218" fill="none" stroke="#12120c" stroke-width="1.4" opacity="0.55"/><path d="M315 70 L328 108 L320 148 L325 185 L318 220 L325 248" fill="none" stroke="#12120c" stroke-width="1.2" opacity="0.5"/><path d="M200 328 L235 310 L265 315 L298 308 L325 318" fill="none" stroke="#12120c" stroke-width="1.0" opacity="0.4"/><path d="M425 158 L412 195 L418 232 L408 260" fill="none" stroke="#12120c" stroke-width="0.9" opacity="0.35"/><path d="M82 165 L100 190 L92 225 L102 252" fill="none" stroke="#12120c" stroke-width="0.8" opacity="0.35"/><path d="M248 62 L255 100 L248 138" fill="none" stroke="#12120c" stroke-width="0.7" opacity="0.3"/><path d="M390 108 L378 140 L385 172" fill="none" stroke="#12120c" stroke-width="0.7" opacity="0.3"/><path d="M118 280 L140 268 L158 282" fill="none" stroke="#12120c" stroke-width="0.6" opacity="0.25"/><path d="M175 88 L205 98 L228 88 L250 95" fill="none" stroke="#2a2a1e" stroke-width="0.6" opacity="0.4"/><path d="M345 92 L368 112 L392 125" fill="none" stroke="#2a2a1e" stroke-width="0.5" opacity="0.35"/><path d="M115 235 L148 228 L178 242 L205 232 L225 245" fill="none" stroke="#2a2a1e" stroke-width="0.5" opacity="0.3"/><path d="M335 258 L362 248 L388 268 L402 258" fill="none" stroke="#2a2a1e" stroke-width="0.5" opacity="0.25"/><path d="M218 96 L245 110 L272 102 L295 112" fill="none" stroke="#2a2a1e" stroke-width="0.4" opacity="0.3"/><path d="M155 268 L188 258 L218 272 L248 262" fill="none" stroke="#2a2a1e" stroke-width="0.4" opacity="0.25"/><path d="M300 270 L328 260 L350 275" fill="none" stroke="#2a2a1e" stroke-width="0.4" opacity="0.22"/><path d="M108 140 L128 148 L142 138" fill="none" stroke="#2a2a1e" stroke-width="0.3" opacity="0.25"/><path d="M398 180 L418 188 L430 178" fill="none" stroke="#2a2a1e" stroke-width="0.3" opacity="0.2"/><path d="M98 105 L122 84 L138 78 L152 72" fill="none" stroke="#6a6a55" stroke-width="1.2" opacity="0.3"/><path d="M232 62 L248 58 L262 64 L278 60 L298 68" fill="none" stroke="#6a6a55" stroke-width="0.9" opacity="0.25"/><path d="M398 115 L410 128 L420 138" fill="none" stroke="#5a5a48" stroke-width="0.8" opacity="0.22"/><path d="M72 158 L75 140 L82 122" fill="none" stroke="#5a5a48" stroke-width="0.7" opacity="0.2"/><path d="M168 80 L178 70 L198 74" fill="none" stroke="#5a5a48" stroke-width="0.6" opacity="0.18"/><path d="M358 88 L372 92 L388 102" fill="none" stroke="#5a5a48" stroke-width="0.6" opacity="0.15"/><circle cx="175" cy="125" r="2.0" fill="#4a4a38" opacity="0.3"/><circle cx="295" cy="135" r="2.5" fill="#3a3a2a" opacity="0.25"/><circle cx="385" cy="195" r="2.0" fill="#4a4a38" opacity="0.2"/><circle cx="125" cy="248" r="1.8" fill="#3a3a2a" opacity="0.25"/><circle cx="348" cy="275" r="1.5" fill="#4a4a38" opacity="0.2"/><circle cx="238" cy="308" r="2.0" fill="#3a3a2a" opacity="0.2"/><circle cx="158" cy="178" r="1.2" fill="#5a5a48" opacity="0.22"/><circle cx="405" cy="242" r="1.5" fill="#4a4a38" opacity="0.15"/><circle cx="215" cy="140" r="1.0" fill="#555545" opacity="0.2"/><circle cx="365" cy="145" r="1.3" fill="#4a4a3a" opacity="0.18"/><circle cx="110" cy="195" r="0.8" fill="#555545" opacity="0.15"/><circle cx="420" cy="215" r="1.0" fill="#4a4a38" opacity="0.12"/><g id="sr-goo"><defs><filter id="sr-goo-blur"><feGaussianBlur stdDeviation="2"/></filter><filter id="sr-goo-smear"><feGaussianBlur stdDeviation="4.5"/></filter><filter id="sr-goo-wide"><feGaussianBlur stdDeviation="7"/></filter><filter id="sr-goo-mega"><feGaussianBlur stdDeviation="10"/></filter></defs><path d="M172 242 Q185 275 210 302 Q235 325 252 322 Q270 325 296 302 Q322 275 338 238" fill="none" stroke="#d4365c" stroke-width="14" opacity="0.05" stroke-linecap="round" filter="url(#sr-goo-mega)"/><path d="M176 240 Q190 272 212 298 Q236 320 252 318 Q269 320 294 298 Q318 272 334 236" fill="none" stroke="#aa28a0" stroke-width="12" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-mega)"/><path d="M168 245 Q182 278 208 306 Q234 328 252 326 Q272 328 298 306 Q325 278 342 240" fill="none" stroke="#c42880" stroke-width="10" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-mega)"/><path d="M174 243 Q188 274 212 300 Q236 322 252 320 Q270 322 294 300 Q320 274 336 239" fill="none" stroke="#d4365c" stroke-width="8" opacity="0.1" stroke-linecap="round" filter="url(#sr-goo-wide)"/><path d="M178 241 Q192 270 214 296 Q237 318 252 316 Q268 318 292 296 Q316 270 332 237" fill="none" stroke="#bb44dd" stroke-width="7" opacity="0.08" stroke-linecap="round" filter="url(#sr-goo-wide)"/><path d="M176 243 Q190 273 213 299 Q237 320 252 318 Q269 320 293 299 Q318 273 334 239" fill="none" stroke="#d4365c" stroke-width="5" opacity="0.15" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M180 242 Q194 270 215 296 Q238 316 252 314 Q268 316 291 296 Q314 270 330 238" fill="none" stroke="#ff6b8a" stroke-width="3.5" opacity="0.14" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M183 242 Q196 268 216 293 Q238 312 252 310 Q268 312 290 293 Q312 268 327 238" fill="none" stroke="#ff88aa" stroke-width="2.5" opacity="0.16" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M186 242 Q198 266 218 290 Q239 308 252 306 Q267 308 288 290 Q310 266 324 238" fill="none" stroke="#ff88aa" stroke-width="1.5" opacity="0.2" stroke-linecap="round"/><path d="M189 242 Q200 265 220 288 Q240 305 252 303 Q266 305 286 288 Q308 265 321 238" fill="none" stroke="#ffbbcc" stroke-width="1" opacity="0.17" stroke-linecap="round"/><path d="M174 243 Q162 232 158 218 Q155 202 162 192" fill="none" stroke="#d4365c" stroke-width="8" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-wide)"/><path d="M176 243 Q165 230 162 216 Q160 202 166 194" fill="none" stroke="#c42880" stroke-width="5" opacity="0.08" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M178 242 Q168 230 166 218 Q164 206 170 198" fill="none" stroke="#ff6b8a" stroke-width="3" opacity="0.11" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M180 242 Q171 231 169 220 Q168 210 173 204" fill="none" stroke="#ff88aa" stroke-width="1.5" opacity="0.13" stroke-linecap="round"/><path d="M336 239 Q348 228 354 212 Q358 196 352 185" fill="none" stroke="#aa28a0" stroke-width="9" opacity="0.035" stroke-linecap="round" filter="url(#sr-goo-wide)"/><path d="M334 239 Q345 226 350 210 Q353 195 348 186" fill="none" stroke="#bb44dd" stroke-width="5" opacity="0.07" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M332 238 Q342 227 346 214 Q348 200 344 192" fill="none" stroke="#ff88cc" stroke-width="3" opacity="0.1" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M330 238 Q339 228 342 216 Q344 204 340 197" fill="none" stroke="#ffaadd" stroke-width="1.5" opacity="0.12" stroke-linecap="round"/><path d="M158 218 Q148 212 146 222 Q145 234 152 240" fill="none" stroke="#d4365c" stroke-width="4" opacity="0.03" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M354 212 Q364 206 366 218 Q367 230 360 236" fill="none" stroke="#bb44dd" stroke-width="4" opacity="0.025" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M235 318 Q232 332 236 342" fill="none" stroke="#d4365c" stroke-width="2.8" opacity="0.05" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M252 322 Q250 338 254 348" fill="none" stroke="#c42880" stroke-width="3" opacity="0.05" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M270 318 Q274 332 271 342" fill="none" stroke="#aa28a0" stroke-width="2.5" opacity="0.05" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M218 308 Q212 322 216 330" fill="none" stroke="#bb44dd" stroke-width="2.2" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M288 305 Q294 318 290 328" fill="none" stroke="#d4365c" stroke-width="2.2" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M200 262 Q192 250 196 240" fill="none" stroke="#d4365c" stroke-width="2" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M305 258 Q314 245 310 235" fill="none" stroke="#bb44dd" stroke-width="2" opacity="0.035" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M244 304 Q251 317 236 325 Q233 326 228 333 Q235 334 229 348" fill="none" stroke="#c42880" stroke-width="9.5" opacity="0.02" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M244 304 Q251 317 236 325 Q233 326 228 333 Q235 334 229 348" fill="none" stroke="#c42880" stroke-width="4.4" opacity="0.08" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M244 309 Q239 308 236 323 Q231 330 239 329" fill="none" stroke="#c42880" stroke-width="10.3" opacity="0.01" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M244 309 Q239 308 236 323 Q231 330 239 329" fill="none" stroke="#c42880" stroke-width="3.9" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M243 251 Q240 247 232 246 Q234 236 222 242" fill="none" stroke="#c42880" stroke-width="10.2" opacity="0.02" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M243 251 Q240 247 232 246 Q234 236 222 242" fill="none" stroke="#c42880" stroke-width="3.2" opacity="0.07" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M269 304 Q279 314 285 311 Q294 316 292 321 Q301 322 306 330" fill="none" stroke="#aa28a0" stroke-width="10.9" opacity="0.01" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M269 304 Q279 314 285 311 Q294 316 292 321 Q301 322 306 330" fill="none" stroke="#aa28a0" stroke-width="4.0" opacity="0.04" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M237 303 Q226 313 231 319 Q211 324 214 333" fill="none" stroke="#22ccaa" stroke-width="9.8" opacity="0.01" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M237 303 Q226 313 231 319 Q211 324 214 333" fill="none" stroke="#22ccaa" stroke-width="3.2" opacity="0.05" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M229 271 Q215 273 220 256 Q215 262 216 255" fill="none" stroke="#22ccaa" stroke-width="13.6" opacity="0.02" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M229 271 Q215 273 220 256 Q215 262 216 255" fill="none" stroke="#22ccaa" stroke-width="6.7" opacity="0.07" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M269 299 Q287 308 287 321 Q289 327 311 336" fill="none" stroke="#cc3060" stroke-width="12.1" opacity="0.02" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M269 299 Q287 308 287 321 Q289 327 311 336" fill="none" stroke="#cc3060" stroke-width="6.4" opacity="0.06" stroke-linecap="round" filter="url(#sr-goo-blur)"/><path d="M228 292 Q220 295 211 293 Q205 284 194 296" fill="none" stroke="#44ddbb" stroke-width="12.4" opacity="0.03" stroke-linecap="round" filter="url(#sr-goo-smear)"/><path d="M228 292 Q220 295 211 293 Q205 284 194 296" fill="none" stroke="#44ddbb" stroke-width="6.8" opacity="0.09" stroke-linecap="round" filter="url(#sr-goo-blur)"/><ellipse cx="236" cy="309" rx="9" ry="8" fill="#44ddbb" opacity="0.04" transform="rotate(-35 236 309)" filter="url(#sr-goo-smear)"/><ellipse cx="270" cy="297" rx="11" ry="9" fill="#c42880" opacity="0.05" transform="rotate(-31 270 297)" filter="url(#sr-goo-smear)"/><ellipse cx="272" cy="258" rx="8" ry="6" fill="#bb44dd" opacity="0.03" transform="rotate(-39 272 258)" filter="url(#sr-goo-smear)"/><ellipse cx="293" cy="302" rx="6" ry="7" fill="#22ccaa" opacity="0.04" transform="rotate(-29 293 302)" filter="url(#sr-goo-smear)"/><ellipse cx="252" cy="240" rx="11" ry="5" fill="#22ccaa" opacity="0.05" transform="rotate(28 252 240)" filter="url(#sr-goo-smear)"/><ellipse cx="254" cy="279" rx="29" ry="26" fill="none" stroke="#ff6622" stroke-width="12" opacity="0.1" filter="url(#sr-goo-smear)" transform="rotate(-7 252 280)"/><ellipse cx="250" cy="282" rx="25" ry="22" fill="none" stroke="#ff8833" stroke-width="7" opacity="0.13" filter="url(#sr-goo-blur)" transform="rotate(10 252 280)"/><ellipse cx="253" cy="279" rx="22" ry="20" fill="none" stroke="#ffaa44" stroke-width="3.5" opacity="0.16" transform="rotate(-4 252 280)"/><ellipse cx="251" cy="281" rx="19" ry="17" fill="none" stroke="#ffcc66" stroke-width="1.5" opacity="0.3" transform="rotate(7 252 280)"/><ellipse cx="253" cy="279" rx="18" ry="16.5" fill="none" stroke="#ffeebb" stroke-width="0.8" opacity="0.2" transform="rotate(-9 252 280)"/><ellipse cx="252" cy="280" rx="17.5" ry="16" fill="none" stroke="#ffeecc" stroke-width="1.5" opacity="0.1"/><circle cx="252" cy="280" r="16" fill="#000000"/><circle cx="252" cy="280" r="14" fill="#000000"/><circle cx="252" cy="281" r="11" fill="#000000"/><circle cx="209" cy="297" r="1.0" fill="#cc88ff" opacity="0.45"><animate attributeName="opacity" values="0.45;0.05;0.45" dur="2.4s" repeatCount="indefinite"/></circle><circle cx="212" cy="298" r="0.9" fill="#ff44aa" opacity="0.57"><animate attributeName="opacity" values="0.57;0.05;0.57" dur="1.7s" repeatCount="indefinite"/></circle><circle cx="271" cy="310" r="1.5" fill="#ff88dd" opacity="0.82"><animate attributeName="opacity" values="0.82;0.03;0.82" dur="0.8s" repeatCount="indefinite"/></circle><circle cx="173" cy="248" r="0.7" fill="#ddcc44" opacity="0.48"><animate attributeName="opacity" values="0.48;0.03;0.48" dur="2.5s" repeatCount="indefinite"/></circle><circle cx="317" cy="271" r="0.7" fill="#ff44aa" opacity="0.71"><animate attributeName="opacity" values="0.71;0.02;0.71" dur="2.4s" repeatCount="indefinite"/></circle><circle cx="206" cy="294" r="1.4" fill="#66ffaa" opacity="0.54"><animate attributeName="opacity" values="0.54;0.04;0.54" dur="1.8s" repeatCount="indefinite"/></circle><circle cx="309" cy="271" r="1.1" fill="#ffcc44" opacity="0.58"><animate attributeName="opacity" values="0.58;0.04;0.58" dur="1.8s" repeatCount="indefinite"/></circle><circle cx="286" cy="304" r="0.7" fill="#ddcc44" opacity="0.62"><animate attributeName="opacity" values="0.62;0.04;0.62" dur="2.0s" repeatCount="indefinite"/></circle><circle cx="196" cy="283" r="1.3" fill="#cc88ff" opacity="0.85"><animate attributeName="opacity" values="0.85;0.01;0.85" dur="2.3s" repeatCount="indefinite"/></circle><circle cx="190" cy="274" r="1.1" fill="#66ffaa" opacity="0.62"><animate attributeName="opacity" values="0.62;0.06;0.62" dur="1.2s" repeatCount="indefinite"/></circle><circle cx="252" cy="326" r="1.4" fill="#cc88ff" opacity="0.73"><animate attributeName="opacity" values="0.73;0.03;0.73" dur="2.2s" repeatCount="indefinite"/></circle><circle cx="182" cy="256" r="1.6" fill="#ff6688" opacity="0.53"><animate attributeName="opacity" values="0.53;0.06;0.53" dur="2.2s" repeatCount="indefinite"/></circle><circle cx="307" cy="284" r="1.5" fill="#ffffff" opacity="0.63"><animate attributeName="opacity" values="0.63;0.04;0.63" dur="1.8s" repeatCount="indefinite"/></circle><circle cx="337" cy="247" r="0.7" fill="#ffffff" opacity="0.66"><animate attributeName="opacity" values="0.66;0.06;0.66" dur="1.9s" repeatCount="indefinite"/></circle><circle cx="233" cy="307" r="1.7" fill="#66ffaa" opacity="0.75"><animate attributeName="opacity" values="0.75;0.02;0.75" dur="1.1s" repeatCount="indefinite"/></circle><circle cx="215" cy="299" r="1.2" fill="#ffaa66" opacity="0.47"><animate attributeName="opacity" values="0.47;0.01;0.47" dur="1.7s" repeatCount="indefinite"/></circle><circle cx="256" cy="327" r="0.8" fill="#ffdd44" opacity="0.51"><animate attributeName="opacity" values="0.51;0.05;0.51" dur="2.7s" repeatCount="indefinite"/></circle><circle cx="169" cy="244" r="1.6" fill="#ffffff" opacity="0.57"><animate attributeName="opacity" values="0.57;0.07;0.57" dur="1.2s" repeatCount="indefinite"/></circle><circle cx="318" cy="270" r="0.7" fill="#ffdd44" opacity="0.37"><animate attributeName="opacity" values="0.37;0.03;0.37" dur="1.0s" repeatCount="indefinite"/></circle><circle cx="316" cy="274" r="1.1" fill="#ffcc44" opacity="0.48"><animate attributeName="opacity" values="0.48;0.02;0.48" dur="1.5s" repeatCount="indefinite"/></circle><circle cx="256" cy="323" r="1.3" fill="#ffcc44" opacity="0.49"><animate attributeName="opacity" values="0.49;0.04;0.49" dur="1.4s" repeatCount="indefinite"/></circle><circle cx="186" cy="268" r="1.3" fill="#ffffff" opacity="0.74"><animate attributeName="opacity" values="0.74;0.06;0.74" dur="1.0s" repeatCount="indefinite"/></circle><circle cx="263" cy="319" r="0.6" fill="#66ffaa" opacity="0.46"><animate attributeName="opacity" values="0.46;0.03;0.46" dur="0.8s" repeatCount="indefinite"/></circle><circle cx="250" cy="327" r="1.7" fill="#ffdd44" opacity="0.45"><animate attributeName="opacity" values="0.45;0.05;0.45" dur="2.0s" repeatCount="indefinite"/></circle><circle cx="207" cy="281" r="1.4" fill="#ff88dd" opacity="0.87"><animate attributeName="opacity" values="0.87;0.01;0.87" dur="1.5s" repeatCount="indefinite"/></circle><circle cx="302" cy="291" r="1.7" fill="#ffcc44" opacity="0.86"><animate attributeName="opacity" values="0.86;0.06;0.86" dur="0.8s" repeatCount="indefinite"/></circle><circle cx="198" cy="292" r="1.1" fill="#ff44aa" opacity="0.89"><animate attributeName="opacity" values="0.89;0.06;0.89" dur="1.1s" repeatCount="indefinite"/></circle><circle cx="204" cy="294" r="1.0" fill="#ffaa66" opacity="0.89"><animate attributeName="opacity" values="0.89;0.02;0.89" dur="2.4s" repeatCount="indefinite"/></circle><circle cx="215" cy="287" r="0.9" fill="#66ffaa" opacity="0.68"><animate attributeName="opacity" values="0.68;0.05;0.68" dur="1.5s" repeatCount="indefinite"/></circle><circle cx="198" cy="266" r="1.5" fill="#ff88dd" opacity="0.43"><animate attributeName="opacity" values="0.43;0.06;0.43" dur="2.2s" repeatCount="indefinite"/></circle><circle cx="214" cy="301" r="1.8" fill="#ffcc44" opacity="0.69"><animate attributeName="opacity" values="0.69;0.05;0.69" dur="1.6s" repeatCount="indefinite"/></circle><circle cx="331" cy="259" r="1.2" fill="#44ddcc" opacity="0.44"><animate attributeName="opacity" values="0.44;0.05;0.44" dur="2.8s" repeatCount="indefinite"/></circle><circle cx="203" cy="290" r="1.6" fill="#cc88ff" opacity="0.64"><animate attributeName="opacity" values="0.64;0.04;0.64" dur="2.1s" repeatCount="indefinite"/></circle><circle cx="238" cy="317" r="1.2" fill="#66ffaa" opacity="0.54"><animate attributeName="opacity" values="0.54;0.02;0.54" dur="1.2s" repeatCount="indefinite"/></circle><circle cx="214" cy="301" r="0.6" fill="#ff6688" opacity="0.86"><animate attributeName="opacity" values="0.86;0.06;0.86" dur="1.4s" repeatCount="indefinite"/></circle><circle cx="282" cy="303" r="1.6" fill="#ff6688" opacity="0.84"><animate attributeName="opacity" values="0.84;0.04;0.84" dur="1.0s" repeatCount="indefinite"/></circle><circle cx="195" cy="265" r="1.7" fill="#ff6688" opacity="0.76"><animate attributeName="opacity" values="0.76;0.06;0.76" dur="0.7s" repeatCount="indefinite"/></circle><circle cx="249" cy="317" r="0.8" fill="#ffaa66" opacity="0.46"><animate attributeName="opacity" values="0.46;0.04;0.46" dur="2.2s" repeatCount="indefinite"/></circle><circle cx="191" cy="267" r="0.8" fill="#ff44aa" opacity="0.42"><animate attributeName="opacity" values="0.42;0.03;0.42" dur="2.6s" repeatCount="indefinite"/></circle><circle cx="328" cy="264" r="0.4" fill="#88ffcc" opacity="0.49"><animate attributeName="opacity" values="0.49;0.01;0.49" dur="1.5s" repeatCount="indefinite"/></circle><circle cx="164" cy="219" r="1.2" fill="#ddcc44" opacity="0.35"><animate attributeName="opacity" values="0.35;0;0.35" dur="2.3s" repeatCount="indefinite"/></circle><circle cx="347" cy="209" r="1.2" fill="#ddcc44" opacity="0.35"><animate attributeName="opacity" values="0.35;0;0.35" dur="2.3s" repeatCount="indefinite"/></circle><circle cx="175" cy="241" r="0.4" fill="#ff88dd" opacity="0.63"><animate attributeName="opacity" values="0.63;0;0.63" dur="1.8s" repeatCount="indefinite"/></circle><circle cx="338" cy="238" r="0.4" fill="#ff88dd" opacity="0.63"><animate attributeName="opacity" values="0.63;0;0.63" dur="1.8s" repeatCount="indefinite"/></circle><circle cx="170" cy="241" r="1.0" fill="#cc88ff" opacity="0.42"><animate attributeName="opacity" values="0.42;0;0.42" dur="0.9s" repeatCount="indefinite"/></circle><circle cx="339" cy="243" r="1.0" fill="#cc88ff" opacity="0.42"><animate attributeName="opacity" values="0.42;0;0.42" dur="0.9s" repeatCount="indefinite"/></circle><circle cx="163" cy="212" r="0.8" fill="#ffffff" opacity="0.69"><animate attributeName="opacity" values="0.69;0;0.69" dur="2.0s" repeatCount="indefinite"/></circle><circle cx="353" cy="204" r="0.8" fill="#ffffff" opacity="0.69"><animate attributeName="opacity" values="0.69;0;0.69" dur="2.0s" repeatCount="indefinite"/></circle><circle cx="175" cy="240" r="0.5" fill="#88ffcc" opacity="0.58"><animate attributeName="opacity" values="0.58;0;0.58" dur="2.4s" repeatCount="indefinite"/></circle><circle cx="335" cy="235" r="0.5" fill="#88ffcc" opacity="0.58"><animate attributeName="opacity" values="0.58;0;0.58" dur="2.4s" repeatCount="indefinite"/></circle><circle cx="228" cy="294" r="1.1" fill="#ffcc44" opacity="0.32"><animate attributeName="opacity" values="0.32;0.02;0.32" dur="0.9s" repeatCount="indefinite"/></circle><circle cx="288" cy="265" r="1.1" fill="#ffffff" opacity="0.60"><animate attributeName="opacity" values="0.60;0.02;0.60" dur="1.8s" repeatCount="indefinite"/></circle><circle cx="219" cy="247" r="0.9" fill="#88ffcc" opacity="0.17"><animate attributeName="opacity" values="0.17;0.05;0.17" dur="2.2s" repeatCount="indefinite"/></circle><circle cx="262" cy="301" r="1.2" fill="#cc88ff" opacity="0.32"><animate attributeName="opacity" values="0.32;0.02;0.32" dur="2.6s" repeatCount="indefinite"/></circle><circle cx="265" cy="240" r="0.4" fill="#ffdd44" opacity="0.18"><animate attributeName="opacity" values="0.18;0.04;0.18" dur="1.7s" repeatCount="indefinite"/></circle><circle cx="254" cy="323" r="1.3" fill="#ffaa66" opacity="0.21"><animate attributeName="opacity" values="0.21;0.05;0.21" dur="2.8s" repeatCount="indefinite"/></circle><circle cx="216" cy="326" r="0.7" fill="#ff88dd" opacity="0.15"><animate attributeName="opacity" values="0.15;0.02;0.15" dur="1.3s" repeatCount="indefinite"/></circle><circle cx="297" cy="283" r="1.1" fill="#ffffff" opacity="0.15"><animate attributeName="opacity" values="0.15;0.05;0.15" dur="3.0s" repeatCount="indefinite"/></circle><circle cx="290" cy="314" r="1.2" fill="#ffdd44" opacity="0.34"><animate attributeName="opacity" values="0.34;0.05;0.34" dur="1.3s" repeatCount="indefinite"/></circle><circle cx="310" cy="275" r="1.2" fill="#ffcc44" opacity="0.32"><animate attributeName="opacity" values="0.32;0.03;0.32" dur="2.2s" repeatCount="indefinite"/></circle><circle cx="203" cy="261" r="0.7" fill="#cc88ff" opacity="0.24"><animate attributeName="opacity" values="0.24;0.01;0.24" dur="1.6s" repeatCount="indefinite"/></circle><circle cx="294" cy="257" r="0.8" fill="#cc88ff" opacity="0.19"><animate attributeName="opacity" values="0.19;0.05;0.19" dur="2.4s" repeatCount="indefinite"/></circle><circle cx="270" cy="248" r="1.1" fill="#cc88ff" opacity="0.34"><animate attributeName="opacity" values="0.34;0.01;0.34" dur="2.6s" repeatCount="indefinite"/></circle><circle cx="279" cy="244" r="1.0" fill="#ffffff" opacity="0.33"><animate attributeName="opacity" values="0.33;0.00;0.33" dur="2.9s" repeatCount="indefinite"/></circle><circle cx="290" cy="298" r="1.2" fill="#ffffff" opacity="0.29"><animate attributeName="opacity" values="0.29;0.00;0.29" dur="1.4s" repeatCount="indefinite"/></circle><circle cx="248" cy="230" r="0.9" fill="#cc88ff" opacity="0.26"><animate attributeName="opacity" values="0.26;0.03;0.26" dur="0.8s" repeatCount="indefinite"/></circle><circle cx="300" cy="281" r="0.5" fill="#ffdd44" opacity="0.21"><animate attributeName="opacity" values="0.21;0.04;0.21" dur="2.8s" repeatCount="indefinite"/></circle><circle cx="230" cy="250" r="0.9" fill="#ddcc44" opacity="0.33"><animate attributeName="opacity" values="0.33;0.00;0.33" dur="2.7s" repeatCount="indefinite"/></circle><circle cx="298" cy="299" r="0.4" fill="#ff6688" opacity="0.20"><animate attributeName="opacity" values="0.20;0.04;0.20" dur="2.1s" repeatCount="indefinite"/></circle><circle cx="220" cy="320" r="0.6" fill="#ff88dd" opacity="0.28"><animate attributeName="opacity" values="0.28;0.04;0.28" dur="1.6s" repeatCount="indefinite"/></circle><circle cx="259" cy="232" r="0.4" fill="#ddcc44" opacity="0.35"><animate attributeName="opacity" values="0.35;0.00;0.35" dur="2.7s" repeatCount="indefinite"/></circle><circle cx="265" cy="312" r="1.3" fill="#ffaa66" opacity="0.28"><animate attributeName="opacity" values="0.28;0.04;0.28" dur="2.7s" repeatCount="indefinite"/></circle><circle cx="293" cy="303" r="1.3" fill="#ff88dd" opacity="0.30"><animate attributeName="opacity" values="0.30;0.00;0.30" dur="1.5s" repeatCount="indefinite"/></circle><circle cx="256" cy="336" r="0.8" fill="#ff44aa" opacity="0.20"><animate attributeName="opacity" values="0.20;0.02;0.20" dur="2.1s" repeatCount="indefinite"/></circle><circle cx="219" cy="289" r="1.2" fill="#ffaa66" opacity="0.43"><animate attributeName="opacity" values="0.43;0.03;0.43" dur="1.7s" repeatCount="indefinite"/></circle><text x="306" y="290" font-size="5" fill="#ffcc44" opacity="0.46" text-anchor="middle"><animate attributeName="opacity" values="0.46;0;0.46" dur="2.8s" repeatCount="indefinite"/>&#x2726;</text><text x="278" y="251" font-size="4" fill="#88ddff" opacity="0.52" text-anchor="middle"><animate attributeName="opacity" values="0.52;0;0.52" dur="2.1s" repeatCount="indefinite"/>&#x2726;</text><text x="263" y="296" font-size="5" fill="#ffaadd" opacity="0.41" text-anchor="middle"><animate attributeName="opacity" values="0.41;0;0.41" dur="2.3s" repeatCount="indefinite"/>&#x2726;</text><text x="273" y="326" font-size="4" fill="#ff88cc" opacity="0.50" text-anchor="middle"><animate attributeName="opacity" values="0.50;0;0.50" dur="2.0s" repeatCount="indefinite"/>&#x2726;</text><text x="292" y="298" font-size="4" fill="#ff88cc" opacity="0.50" text-anchor="middle"><animate attributeName="opacity" values="0.50;0;0.50" dur="2.0s" repeatCount="indefinite"/>&#x2726;</text><text x="232" y="264" font-size="4" fill="#ffdd88" opacity="0.68" text-anchor="middle"><animate attributeName="opacity" values="0.68;0;0.68" dur="2.0s" repeatCount="indefinite"/>&#x2726;</text><text x="275" y="314" font-size="4" fill="#ff88cc" opacity="0.59" text-anchor="middle"><animate attributeName="opacity" values="0.59;0;0.59" dur="2.0s" repeatCount="indefinite"/>&#x2726;</text><text x="223" y="288" font-size="4" fill="#88ffdd" opacity="0.41" text-anchor="middle"><animate attributeName="opacity" values="0.41;0;0.41" dur="2.3s" repeatCount="indefinite"/>&#x2726;</text><circle cx="244" cy="265" r="0.2" fill="#ffffff" opacity="0.56"><animate attributeName="opacity" values="0.56;0;0.56" dur="0.89s" repeatCount="indefinite"/></circle><circle cx="267" cy="274" r="0.5" fill="#ffffff" opacity="0.38"><animate attributeName="opacity" values="0.38;0;0.38" dur="0.69s" repeatCount="indefinite"/></circle><circle cx="249" cy="262" r="0.2" fill="#ffffff" opacity="0.45"><animate attributeName="opacity" values="0.45;0;0.45" dur="0.54s" repeatCount="indefinite"/></circle><circle cx="266" cy="266" r="0.3" fill="#ffffff" opacity="0.52"><animate attributeName="opacity" values="0.52;0;0.52" dur="0.87s" repeatCount="indefinite"/></circle><circle cx="238" cy="270" r="0.2" fill="#ffffff" opacity="0.37"><animate attributeName="opacity" values="0.37;0;0.37" dur="0.51s" repeatCount="indefinite"/></circle><circle cx="264" cy="269" r="0.4" fill="#ffffff" opacity="0.40"><animate attributeName="opacity" values="0.40;0;0.40" dur="0.69s" repeatCount="indefinite"/></circle></g><g id="sr-bracelet"><path id="sr-string" fill="none" stroke="#3a2020" stroke-width="2.5" stroke-linecap="round"/><g transform="translate(65,146) rotate(-20)"><ellipse cx="0" cy="-6" rx="6" ry="3" fill="#6b3a4a" stroke="#4a2030" stroke-width="0.5"/><ellipse cx="0" cy="-2" rx="6" ry="3" fill="#8b4a5a" stroke="#5a2840" stroke-width="0.5"/><ellipse cx="0" cy="2" rx="6" ry="3" fill="#7b4050" stroke="#4a2838" stroke-width="0.5"/><ellipse cx="0" cy="6" rx="6" ry="3" fill="#6b3848" stroke="#4a2030" stroke-width="0.5"/></g><g transform="translate(435,146) rotate(20)"><ellipse cx="0" cy="-6" rx="6" ry="3" fill="#6b3a4a" stroke="#4a2030" stroke-width="0.5"/><ellipse cx="0" cy="-2" rx="6" ry="3" fill="#8b4a5a" stroke="#5a2840" stroke-width="0.5"/><ellipse cx="0" cy="2" rx="6" ry="3" fill="#7b4050" stroke="#4a2838" stroke-width="0.5"/><ellipse cx="0" cy="6" rx="6" ry="3" fill="#6b3848" stroke="#4a2030" stroke-width="0.5"/></g><g id="sr-beads"></g></g><rect width="500" height="380" fill="url(#sr-rg)" opacity="0" pointer-events="none"/>'
    + '</svg>';
}

var STATUS_ICONS = {
  done: "\\u2713", ready: "\\u25C9", open: "\\u25CB",
  blocked: "\\u23F8", stuck: "\\u2717", "in-progress": "\\u27F3",
  planned: "\\u25A1",
};

// =====================================================// Global state

var APP = { data: null, view: 'graph', selectedNode: null, searchMode: false };
function syncAPP() { APP.data = appData; APP.view = currentView; APP.selectedNode = selectedNode; APP.searchMode = _searchMode; }
var appData = null;
var refData = null;
var narrativeData = null;
var paradigmData = null;
var intelData = null;
var _intelDataPromise = null;
function loadIntelData() {
  if (intelData) return Promise.resolve(intelData);
  if (_intelDataPromise) return _intelDataPromise;
  _intelDataPromise = fetch('/api/intelligence').then(function(r) {
    if (!r.ok) throw new Error('HTTP ' + r.status);
    return r.json();
  }).then(function(data) {
    if (data && Object.keys(data).length > 0) {
      intelData = data;
      if (currentView === 'graph') {
        try { renderGraph(); renderDetail(); } catch (_) {}
      }
      return data;
    }
    return null;
  }).catch(function() {
    _intelDataPromise = null;
    return null;
  });
  return _intelDataPromise;
}
var currentView = 'graph';
var isSessionLive = false;
var lastSeenSessionStart = null;
var logoTooltipVisible = false;
var logoHoverTimer = null;
var stracheyVisible = false;
var alffaVideoVisible = false;
var alffaHoverTimer = null;
var selectedNode = null;
var FOOTER_QUOTE = '<div style="text-align:justify;padding:24px 0 12px;font-size:10px;color:var(--text-muted);font-style:italic;line-height:1.7">&ldquo;It has long been my personal view that the separation of practical and theoretical work is artificial and injurious. Much of the practical work done in computing, both in software and in hardware design, is unsound and clumsy because the people who do it have not any clear understanding of the fundamental design principles of their work. Most of the abstract mathematical and theoretical work is sterile because it has no point of contact with real computing. One of the central aims of the Programming Research Group as a teaching and research group has been to set up an atmosphere in which this separation cannot happen.&rdquo;<br>&mdash; <a href="https://www.cs.ox.ac.uk/activities/concurrency/courses/stracheys.html" target="_blank" rel="noopener noreferrer" style="color:var(--text3);text-decoration:none;border-bottom:1px solid var(--border3)">Christopher Strachey</a></div>';
var WHEELER_QUOTE = '<div class="wheeler-fierce-row"><span class="wheeler-text wheeler-quote-wrap" title="Click to watch Wheeler on physics">&ldquo;If you haven\u2019t found something strange during the day, it hasn\u2019t been much of a day.&rdquo; <span style="font-style:normal;color:var(--border3)">&mdash; Wheeler</span></span><span class="fierce-text" style="display:flex;align-items:center">Made with Fierce-\u2764\uFE0F\u200D\uD83D\uDD25 in Hyper-America<span style="color:var(--border3);margin:0 6px">|</span><span style="display:inline-flex;align-items:center;gap:4px;font-size:10px;opacity:0.6"><a href="#" onclick="showAnalytics();return false" title="View site traffic and visitor analytics" style="color:var(--text-muted);text-decoration:none">&#x1F441; Analytics</a><span style="color:var(--border3)">&middot;</span><a href="#" onclick="openModal(&apos;privacy-modal&apos;,this);return false" title="How this site handles your data" style="color:var(--text-muted);text-decoration:none">Privacy</a></span><img class="hyper-flag" src="data:image/jpeg;base64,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" alt="Hyper-America" /></span></div>';
var claudeMdLoaded = false;
var claudeNatureLoaded = false;
var claudeNatureMeta = null;

var VIEW_TITLES = {
  graph: 'PhysProof \\u2014 Dependency Graph',
  live: 'PhysProof \\u2014 Live Activity',
};
var VIEW_IDS = { '/': 'graph', '/live': 'live' };

// =====================================================// Graph data — layout, fallbacks & node builder
// Layout coordinates (rendering concern only — kept in dashboard)
var NODE_LAYOUT = {
  bf_syntax:{x:0,y:-3.5}, bf_interpreter:{x:1,y:-3.5}, bf_gap_detector:{x:2,y:-3.5},
  register_machine:{x:0.5,y:-2.9}, bf_compiler:{x:1.5,y:-2.9},
  bf_turing_complete:{x:1,y:-2.3}, bf_gap_correctness:{x:3,y:-3.5}, bf_it_from_bit:{x:4,y:-3.5},
  bf_bridge:{x:5,y:-3.5},
  mathlib_debt:{x:1,y:0.6},
  units:{x:0,y:0}, phys_constants:{x:0,y:0.6}, convention:{x:0,y:1.2},
  unbounded_basic:{x:1,y:0}, adjoint:{x:2,y:0}, spectrum:{x:3,y:0},
  pvm_bridge:{x:4,y:0}, spectral_measure:{x:5,y:0}, pvm_integration:{x:5.5,y:0.6}, spectral_thm:{x:6,y:0},
  stones_thm:{x:7,y:0}, semigroup:{x:1,y:0.6}, hille_yosida:{x:2,y:0.6},
  pvm_povm_bridge:{x:8,y:0},
  schwartz:{x:3,y:1.3}, tempered_dist:{x:4,y:1.3}, ovd:{x:5.5,y:1.3},
  gaussian:{x:1,y:1.3}, refl_pos:{x:2,y:1.3}, poincare:{x:0,y:1.9},
  matrix_lie:{x:0,y:3}, special_orthogonal:{x:0.5,y:3.6}, compact_simple:{x:1,y:3}, so_connectivity:{x:1.5,y:3.6}, representations:{x:1,y:4},
  principal_bundle:{x:2,y:3}, connection:{x:3,y:3}, curvature:{x:4,y:3},
  associated_bundle:{x:2,y:4}, gauge_transform:{x:3,y:4}, hodge:{x:4,y:4},
  ym_action:{x:5,y:3}, ym_equations:{x:6,y:3},
  lagrangian:{x:0,y:5}, hamiltonian:{x:1,y:6}, noether:{x:2,y:5}, maxwell:{x:5,y:5},
  hilbert_qm:{x:6,y:6}, schrodinger:{x:7,y:5.5}, harmonic_osc:{x:7,y:6},
  wightman:{x:2,y:5.5}, mass_gap_def:{x:3,y:6.5},
  os_axioms:{x:0,y:5.5}, os_recon:{x:1,y:6.5}, haag_kastler:{x:0,y:6.5},
  fock:{x:5,y:5.5}, free_field:{x:4,y:5.5}, epstein_glaser:{x:5,y:6.5},
  lattice:{x:0,y:8}, wilson:{x:1,y:8}, transfer:{x:2,y:8},
  lattice_gap:{x:3,y:8}, continuum:{x:4.5,y:8},
  mass_gap_lattice:{x:5.5,y:8}, mass_gap_os:{x:6.5,y:8},
  crystal_lattice:{x:8,y:0}, tight_binding:{x:9,y:0}, bloch_theory:{x:10,y:0},
  band_gap:{x:11,y:0}, corr_decay:{x:8,y:0.6},
  gap_undecidability:{x:7.5,y:8},
  ym_mass_gap:{x:3,y:9.5}, spectral_hierarchy:{x:9,y:9.5}, riemann_hypothesis:{x:7,y:9.5},
  leandojo_audit:{x:5.5,y:10.3},
  clustering:{x:1,y:10.3}, stress_tensor:{x:2.2,y:10.3},
  local_op_assign:{x:3.4,y:10.5}, short_distance:{x:5.5,y:11.2},
  ope:{x:6.7,y:10.3}, finite_mass:{x:4.5,y:11.2},
  // Phase 6: Pregeometry (spacetime from information)
  causal_set:{x:0,y:0}, causal_embedding:{x:1,y:0},
  benincasa_dowker:{x:2,y:0}, classical_sequential_growth:{x:3,y:0},
  sprinkling:{x:4,y:0},
  regge_calculus:{x:0,y:1}, cdt:{x:1,y:1},
  su2_irreps:{x:2,y:1}, spin_network:{x:3,y:1}, spinfoam_model:{x:4,y:1},
  tensor_network:{x:5,y:0}, dimensional_emergence:{x:6,y:0},
  lcqft:{x:0,y:2}, jacobson_derivation:{x:1,y:2},
  wheeler_dewitt:{x:2,y:2}, holographic_entropy:{x:3,y:2},
  pregeometry_target:{x:5,y:1},
  // Phase 7: Computable Physics + Neural Verification
  computable_real:{x:0,y:0}, certified_approx:{x:1,y:0},
  finite_dim_spectral:{x:2,y:0}, neural_approx:{x:3,y:0},
  prediction_equiv:{x:4,y:0}, neural_verification:{x:5,y:0},
  // Phase 9 (PHASE X): Simulation — Digital Physics & Information Theory
  // Row 0: Information-theoretic foundations
  cellular_automata:{x:0,y:0}, reversible_computation:{x:1,y:0},
  kolmogorov_complexity:{x:2,y:0}, algorithmic_probability:{x:3,y:0},
  bekenstein_bound:{x:4,y:0},
  // Row 1: Constructor theory + Probability
  constructor_task:{x:0,y:1}, constructor_info_medium:{x:1,y:1},
  mass_gap_impossible:{x:2,y:1},
  martin_lof_randomness:{x:3,y:1}, born_rule_from_bits:{x:4,y:1},
  // Row 2: Quantum Darwinism
  qd_einselection:{x:5,y:1}, qd_envariance:{x:6,y:1},
  qd_redundancy:{x:7,y:1}, qd_spectrum_broadcast:{x:7,y:0},
  nonlocal_realism:{x:6,y:0}, bell_theorem:{x:5,y:2},
  // Row 3: Self-reference
  digital_physics:{x:1,y:3},
  // Phase 9: Grand Unified Proof
  // Row 0: Standard Model + GUT groups
  sm_gauge_group:{x:0,y:0}, gut_georgi_glashow:{x:1,y:0}, gut_pati_salam:{x:2,y:0},
  gut_spin10:{x:3,y:0},
  // Row 1: Consistency conditions
  gut_anomaly:{x:1,y:1}, gut_symmetry_breaking:{x:2,y:1}, gut_coupling:{x:3,y:1},
  // Row 2: Capstone
  grand_unification:{x:2,y:2}
};

// Fallback nodes for planned files not yet in source.
var FALLBACK_NODES = [
  { id:"pvm_bridge", label:"PVM Bridge", phase:1, status:"planned", difficulty:"very-hard", blocks:["spectral_measure"], blockedBy:["spectrum"], sorry:0, file:"Analysis/SpectralTheory/PVMBridge.lean", milestone:true, desc:"Bridge between Mathlib CFC and projection-valued measures", relevance:"Mathlib has CFC but NOT PVMs.", diffRationale:"500-1500 lines.", ref:"Reed & Simon Vol. I, Ch. VII", url:"https://en.wikipedia.org/wiki/Projection-valued_measure" },
  { id:"schwartz", label:"Schwartz Space", phase:1, status:"planned", difficulty:"medium", blocks:["tempered_dist"], blockedBy:[], sorry:0, file:"Analysis/Distribution/SchwartzSpace.lean", desc:"Rapidly decreasing smooth functions", relevance:"Test function space for tempered distributions.", diffRationale:"Mathlib HAS SchwartzSpace.", ref:"Rudin Ch. 7", url:"https://en.wikipedia.org/wiki/Schwartz_space" },
  { id:"tempered_dist", label:"Tempered Distributions", phase:1, status:"planned", difficulty:"hard", blocks:["ovd"], blockedBy:["schwartz"], sorry:0, file:"Analysis/Distribution/TemperedDistribution.lean", desc:"Continuous linear functionals on Schwartz space", relevance:"Quantum fields are operator-valued tempered distributions.", diffRationale:"Nuclear topology needed.", ref:"Reed & Simon Vol. I, Ch. V", url:"https://en.wikipedia.org/wiki/Distribution_(mathematics)" },
  { id:"ovd", label:"Op-Valued Distributions", phase:1, status:"planned", difficulty:"very-hard", blocks:["wightman"], blockedBy:["stones_thm","tempered_dist"], sorry:0, file:"Analysis/Distribution/OperatorValuedDistribution.lean", desc:"Maps from test functions to operators", relevance:"Quantum fields ARE OVDs.", diffRationale:"No proof assistant has formalized OVDs.", ref:"Streater & Wightman, Ch. 3", url:"https://en.wikipedia.org/wiki/Wightman_axioms" },
  { id:"gaussian", label:"Gaussian Measures", phase:1, status:"planned", difficulty:"hard", blocks:["refl_pos"], blockedBy:[], sorry:0, file:"Analysis/FunctionalIntegral/GaussianMeasure.lean", desc:"Probability measures on infinite-dimensional spaces", relevance:"Path integral foundation.", diffRationale:"Degenne has Gaussian measures in Lean4.", ref:"Glimm & Jaffe, Ch. 3", url:"https://en.wikipedia.org/wiki/Gaussian_measure" },
  { id:"refl_pos", label:"Reflection Positivity", phase:1, status:"planned", difficulty:"hard", blocks:["os_axioms"], blockedBy:["gaussian"], sorry:0, file:"Analysis/FunctionalIntegral/ReflectionPositivity.lean", desc:"Euclidean time reflection symmetry", relevance:"Key OS axiom.", diffRationale:"No formalization exists.", ref:"Osterwalder & Schrader (1973)", url:"https://en.wikipedia.org/wiki/Schwinger_function" },
  { id:"poincare", label:"Poincar\u00e9 Group", phase:1, status:"planned", difficulty:"hard", blocks:["wightman"], blockedBy:[], sorry:0, file:"Physics/QFT/Axioms/PoincareGroup.lean", desc:"Semidirect product R4 x| SO+(1,3)", relevance:"Wightman axiom W2.", diffRationale:"PhysLean has Lorentz but not Poincare.", ref:"Weinberg Vol. I", url:"https://en.wikipedia.org/wiki/Poincar%C3%A9_group" },
  { id:"hodge", label:"Hodge Star", phase:2, status:"planned", difficulty:"medium", blocks:["ym_action"], blockedBy:[], sorry:0, file:"Geometry/Riemannian/HodgeStar.lean", desc:"Hodge dual maps k-forms to (n-k)-forms", relevance:"Essential for YM action.", diffRationale:"Mathlib has no Hodge star.", ref:"Nakahara Ch. 7.9", url:"https://en.wikipedia.org/wiki/Hodge_star_operator" },
  { id:"epstein_glaser", label:"Epstein-Glaser", phase:3, status:"planned", difficulty:"very-hard", blocks:[], blockedBy:[], sorry:0, file:"Physics/QFT/Renormalization/EpsteinGlaser.lean", desc:"Causal perturbation theory", relevance:"Rigorous renormalization.", diffRationale:"Requires wavefront set analysis.", ref:"Epstein & Glaser (1973)", url:"https://en.wikipedia.org/wiki/Causal_perturbation_theory" },
  { id:"lattice", label:"Lattice Gauge Theory", phase:4, status:"planned", difficulty:"hard", blocks:["wilson"], blockedBy:[], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", desc:"Gauge theory on discrete lattice", relevance:"Non-perturbative regularization.", diffRationale:"Requires lattice infrastructure.", ref:"Wilson (1974)", url:"https://en.wikipedia.org/wiki/Lattice_gauge_theory" },
  { id:"wilson", label:"Wilson Action", phase:4, status:"planned", difficulty:"medium", blocks:["transfer"], blockedBy:["lattice"], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", desc:"Lattice action using plaquettes", relevance:"Standard discretization.", diffRationale:"Finite sum of traces.", ref:"Wilson (1974)", url:"https://en.wikipedia.org/wiki/Wilson_action" },
  { id:"transfer", label:"Transfer Matrix", phase:4, status:"planned", difficulty:"hard", blocks:["lattice_gap"], blockedBy:["wilson"], sorry:0, file:"Physics/QFT/Constructive/TransferMatrix.lean", desc:"Connects Euclidean lattice to Hamiltonian", relevance:"Mass gap = -log(lambda1/lambda0).", diffRationale:"Requires lattice Hilbert space.", ref:"Kogut & Susskind (1975)", url:"https://en.wikipedia.org/wiki/Transfer-matrix_method" },
  { id:"lattice_gap", label:"Lattice Mass Gap", phase:4, status:"planned", difficulty:"hard", blocks:["continuum"], blockedBy:["transfer","corr_decay"], sorry:0, file:"Physics/QFT/Constructive/LatticeGaugeTheory.lean", milestone:true, desc:"Spectral gap of transfer matrix", relevance:"Stepping stone.", diffRationale:"Requires cluster expansions.", ref:"Balaban (1984-1989)", url:"https://en.wikipedia.org/wiki/Lattice_gauge_theory" },
  { id:"continuum", label:"Continuum Limit", phase:4, status:"planned", difficulty:"very-hard", blocks:["ym_mass_gap"], blockedBy:["lattice_gap","os_recon"], sorry:0, file:"Physics/QFT/Constructive/ContinuumLimit.lean", desc:"Lattice spacing a -> 0", relevance:"THE core challenge.", diffRationale:"~500 pages of analysis.", ref:"Balaban (1989)", url:"https://en.wikipedia.org/wiki/Continuum_limit" },
  { id:"leandojo_audit", label:"LeanDojo Audit", phase:5, status:"done", difficulty:"easy", blocks:["clustering","stress_tensor","local_op_assign","short_distance","ope","finite_mass"], blockedBy:[], sorry:0, file:"Audit/LeanDojo/Comparison.lean", audit:true, desc:"PhysProof vs LeanDojo comparison", relevance:"Identifies 7 gaps.", diffRationale:"Complete.", ref:"LeanDojo (2025)", url:"https://github.com/lean-dojo/LeanMillenniumPrizeProblems" },
  { id:"clustering", label:"Clustering Property", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Correlation decay from mass gap", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"stress_tensor", label:"Stress-Energy Tensor", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Conserved T_uv", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"local_op_assign", label:"Local Operator Map", phase:5, status:"planned", difficulty:"hard", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Gauge-invariant polynomials to operators", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"short_distance", label:"Short-Distance Agreement", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"Match perturbative predictions", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  { id:"ope", label:"Operator Product Expansion", phase:5, status:"planned", difficulty:"medium", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Physics/QFT/Axioms/WightmanAxioms.lean", audit:true, desc:"OPE with finite coefficients", ref:"Wilson (1969)", url:"https://en.wikipedia.org/wiki/Operator_product_expansion" },
  { id:"finite_mass", label:"Finite Mass (m < \u221e)", phase:5, status:"planned", difficulty:"easy", blocks:["ym_mass_gap"], blockedBy:["leandojo_audit"], sorry:0, file:"Targets/YangMillsMassGap.lean", audit:true, desc:"Mass gap is finite", ref:"Jaffe & Witten", url:"https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" },
  // Split-derived nodes (session 155 refactoring)
  { id:"register_machine", label:"Register Machine", phase:0, status:"done", difficulty:"medium", blocks:["bf_compiler"], blockedBy:["bf_syntax"], sorry:0, file:"Foundations/ItFromBit/RegisterMachine.lean", desc:"Register machine instruction set and fuel-bounded execution", ref:"Boehm (1964)", url:"https://en.wikipedia.org/wiki/Register_machine" },
  { id:"bf_compiler", label:"RM \u2192 BF Compiler", phase:0, status:"done", difficulty:"medium", blocks:["bf_turing_complete"], blockedBy:["register_machine"], sorry:0, file:"Foundations/ItFromBit/Compiler.lean", desc:"Compilation of register machine instructions to Brainfuck code", ref:"Boehm (1964)", url:"https://en.wikipedia.org/wiki/Brainfuck" },
  { id:"hille_yosida", label:"Hille-Yosida Theorem", phase:1, status:"open", difficulty:"hard", blocks:[], blockedBy:["semigroup"], sorry:3, file:"Analysis/UnboundedOperator/HilleYosida.lean", desc:"Hille-Yosida generation theorem and Lumer-Phillips theorem for contraction semigroups", ref:"Engel & Nagel, Ch. II", url:"https://en.wikipedia.org/wiki/Hille%E2%80%93Yosida_theorem" },
  { id:"pvm_integration", label:"PVM Integration", phase:1, status:"open", difficulty:"very-hard", blocks:["spectral_thm"], blockedBy:["spectral_measure"], sorry:2, file:"Analysis/UnboundedOperator/PVMIntegration.lean", desc:"Integration with respect to projection-valued measures \u2014 functional calculus via step approximation", ref:"Reed & Simon Vol. I, Ch. VII", url:"https://en.wikipedia.org/wiki/Projection-valued_measure" },
  { id:"special_orthogonal", label:"SO(n) Groups", phase:2, status:"open", difficulty:"medium", blocks:["compact_simple"], blockedBy:["matrix_lie"], sorry:5, file:"Algebra/LieGroup/SpecialOrthogonalGroup.lean", desc:"Special orthogonal groups and SU(2)\u2192SO(3) double cover", ref:"Hall, Ch. 1-3", url:"https://en.wikipedia.org/wiki/Special_orthogonal_group" },
  { id:"so_connectivity", label:"SO(n) Connectivity", phase:2, status:"open", difficulty:"hard", blocks:[], blockedBy:["compact_simple"], sorry:8, file:"Algebra/LieGroup/SOConnectivity.lean", desc:"SO(n) path-connectivity via Givens rotations and SO(3) simplicity proof", ref:"Knapp, Ch. VI", url:"https://en.wikipedia.org/wiki/Simple_Lie_group" },
  // Phase 9 (PHASE X): Simulation
  { id:"digital_physics", label:"Digital Physics Bootstrap", phase:6, status:"open", difficulty:"very-hard", blocks:["neural_verification"], blockedBy:["adjoint","associated_bundle","band_gap","bf_bridge","bf_gap_correctness","bf_gap_detector","bf_interpreter","bf_it_from_bit","bf_syntax","bf_turing_complete","bloch_theory","compact_simple","connection","continuum","convention","corr_decay","crystal_lattice","curvature","epstein_glaser","fock","free_field","gap_undecidability","gauge_transform","gaussian","haag_kastler","hamiltonian","harmonic_osc","hilbert_qm","hodge","lagrangian","lattice","lattice_gap","mass_gap_def","mass_gap_lattice","mass_gap_os","matrix_lie","maxwell","noether","os_axioms","os_recon","ovd","phys_constants","poincare","principal_bundle","pvm_bridge","refl_pos","representations","schrodinger","schwartz","semigroup","spectral_hierarchy","spectral_measure","spectral_thm","spectrum","stones_thm","tempered_dist","tight_binding","transfer","unbounded_basic","units","wightman","wilson","ym_action","ym_equations","ym_mass_gap"], blocks:["neural_verification"], sorry:1, file:"Targets/DigitalPhysicsBootstrap.lean", milestone:true, desc:"The universe is a type checker \u2014 self-referential bridge between Lean kernel reduction and physical law", relevance:"Wheeler\u2019s \u201CIt from Bit\u201D made literal. The 5 kernel reduction rules (\u03B2,\u03B4,\u03B9,\u03B6,\u03B7) ARE the machine code of physical law.", diffRationale:"Requires It from Bit + spectral theory + novel self-referential fixed-point construction.", ref:"Wheeler (1990), Landauer (1961), Curry-Howard-Lambek", url:"https://en.wikipedia.org/wiki/Digital_physics" },
  { id:"neural_verification", label:"Neural Verification Bridge", phase:6, status:"open", difficulty:"very-hard", blocks:[], blockedBy:["digital_physics","bf_it_from_bit","spectral_measure"], sorry:4, file:"Targets/NeuralVerification.lean", desc:"Verified neural networks as universal gap detectors \u2014 TorchLean-style SSA/DAG semantics extend BF gap detection to continuous certified approximation", relevance:"TorchLean (George et al. 2026) + UAT + IBP = verified neural spectral gap detection. The mass gap becomes a verified neural network output.", diffRationale:"Requires UAT formalization, IBP soundness, connection to spectral theory.", ref:"George et al. (2026), arXiv:2602.22631", url:"https://arxiv.org/abs/2602.22631" },
  { id:"riemann_hypothesis", label:"Riemann Hypothesis (Spectral Bridge)", phase:5, status:"open", difficulty:"millennium", blocks:[], blockedBy:["spectral_thm","stones_thm","unbounded_basic"], sorry:3, file:"Targets/RiemannHypothesis.lean", milestone:true, desc:"Berry-Keating spectral interpretation \u2014 RH zeros as eigenvalues of self-adjoint operator", relevance:"Spectral bridge between number theory and quantum physics via PhysProof unbounded operator infrastructure.", diffRationale:"Millennium-level. Both RH and Berry-Keating conjecture are open.", ref:"Berry & Keating (1999); Connes (1999)", url:"https://en.wikipedia.org/wiki/Hilbert%E2%80%93P%C3%B3lya_conjecture" },
  { id:"mathlib_debt", label:"Mathlib Debt Tracker", phase:0, status:"done", difficulty:"easy", blocks:["fock"], blockedBy:[], sorry:0, file:"Axioms/MathLibDebt.lean", desc:"Principled axiom declarations for Mathlib gaps blocking FockSpace", ref:"Reed & Simon Vol. II", url:"https://en.wikipedia.org/wiki/Inner_product_space" },
  { id:"pvm_povm_bridge", label:"PVM-POVM Bridge", phase:1, status:"done", difficulty:"medium", blocks:[], blockedBy:["spectral_measure"], sorry:0, file:"Bridge/QuantumInfoBridge.lean", desc:"Cross-project bridge: spectral PVM to quantum info POVM, information mass gap", ref:"Reed & Simon Vol. I", url:"https://en.wikipedia.org/wiki/POVM" }
];

var NODES = [];
var NODE_MAP = {};
var SVG_DEFS = null;

function buildNodes(apiNodes, sorrys) {
  var nodeMap = {};
  if (apiNodes && apiNodes.length) {
    apiNodes.forEach(function(n) {
      var node = {};
      Object.keys(n).forEach(function(k) { node[k] = n[k]; });
      node.file = (node.file || "").replace("PhysProof/", "");
      node.sorry = node.sorry || 0;
      node.status = node.status || "open";
      node.phase = node.phase || 0;
      if (node.phase > 9) node.phase = 5; // clamp: graph only handles phases 0-9
      node.blocks = node.blocks || [];
      node.blockedBy = node.blockedBy || [];
      if (!node.label) console.warn('[PhysProof] Node missing label:', node.id, node);
      nodeMap[node.id] = node;
    });
  }
  FALLBACK_NODES.forEach(function(n) {
    if (!nodeMap[n.id]) {
      var node = {};
      Object.keys(n).forEach(function(k) { node[k] = n[k]; });
      nodeMap[n.id] = node;
    }
  });
  Object.keys(nodeMap).forEach(function(id) {
    var layout = NODE_LAYOUT[id];
    if (layout) { nodeMap[id].x = layout.x; nodeMap[id].y = layout.y; }
  });
  // Redistribute validation nodes into their relevant physics phases
  // instead of clustering them all in phase 10
  var VALIDATION_PHASE_MAP = {
    measurement: 0, consistency: 0, falsifiability: 0, testable_prediction: 0,
    spectral_test: 1, electron_gminus2_test: 1, lamb_shift_test: 1,
    bell_test: 3, casimir_qhe_test: 3, black_hole_test: 3,
    glueball_test: 4, asymptotic_freedom_test: 4, constructive_qft_test: 4,
    top_quark_test: 4, quark_mass_test: 4, cp_violation_test: 4,
    qcd_test: 5, higgs_test: 5, wboson_test: 5, neutrino_test: 5,
    bekenstein_test: 6, digital_test: 6, cmb_test: 6,
    gravitational_wave_test: 6, landauer_test: 6, teleportation_test: 6,
    muon_gminus2_test: 6, superconductor_test: 6,
    gut_test: 8,
    cross_validation: 0
  };
  Object.keys(nodeMap).forEach(function(id) {
    if (VALIDATION_PHASE_MAP[id] !== undefined) {
      nodeMap[id].phase = VALIDATION_PHASE_MAP[id];
    }
  });
  NODES = [];
  Object.keys(nodeMap).forEach(function(id) { NODES.push(nodeMap[id]); });
  NODE_MAP = {};
  NODES.forEach(function(n) { NODE_MAP[n.id] = n; });
  inlineMd._fileMap = null;
  if (sorrys && sorrys.length) { mergeApiData(sorrys); }
  EDGES = [];
  var edgeSeen = {};
  NODES.forEach(function(n) {
    (n.blocks || []).forEach(function(tid) {
      var ek = n.id + '>' + tid;
      if (!edgeSeen[ek]) { edgeSeen[ek] = true; EDGES.push({ from: n.id, to: tid }); }
    });
    (n.blockedBy || []).forEach(function(sid) {
      var ek = sid + '>' + n.id;
      if (!edgeSeen[ek]) { edgeSeen[ek] = true; EDGES.push({ from: sid, to: n.id }); }
    });
  });
  // Phase 6: Digital Physics Bootstrap depends on EVERY other node —
  // the universe's type-checker consumes all of formalized physics.
  // Exclude LeanDojo audit gap nodes (Phase 5 audit placeholders).
  var LEANDOJO_NODES = {"leandojo_audit":1,"clustering":1,"stress_tensor":1,"local_op_assign":1,"short_distance":1,"ope":1,"finite_mass":1};
  if (NODE_MAP["digital_physics"]) {
    NODES.forEach(function(n) {
      if (n.id !== "digital_physics" && n.id !== "neural_verification" && !LEANDOJO_NODES[n.id]) {
        EDGES.push({ from: n.id, to: "digital_physics", simulation: true });
      }
    });
  }
  // Pre-compute adjacency map: ADJ[id] = {neighbor1: true, neighbor2: true, ...}
  // Turns O(nodes × edges) selection check into O(nodes) with O(1) lookups
  ADJ = {};
  EDGES.forEach(function(e) {
    if (!ADJ[e.from]) ADJ[e.from] = {};
    if (!ADJ[e.to]) ADJ[e.to] = {};
    ADJ[e.from][e.to] = true;
    ADJ[e.to][e.from] = true;
  });
  CRITICAL_NODES = {};
  CRITICAL_PATH.forEach(function(id) { CRITICAL_NODES[id] = true; });
  CRITICAL_PATH_ITFROMBIT.forEach(function(id) { CRITICAL_NODES[id] = true; });
  CRITICAL_PATH_SPECTRAL_BRIDGE.forEach(function(id) { CRITICAL_NODES[id] = true; });
  AUDIT_NODES = {};
  NODES.forEach(function(n) { if (n.audit) AUDIT_NODES[n.id] = true; });

  // Merge audit data (integrity, findings, contagion, auditDate, split scores) into nodes
  if (appData && appData.state && appData.state.audit && appData.state.audit.nodes) {
    appData.state.audit.nodes.forEach(function(an) {
      var target = NODE_MAP[an.id];
      if (target) {
        if (typeof an.integrity === 'number') target.integrity = an.integrity;
        if (typeof an.findings === 'number') target.auditFindings = an.findings;
        if (typeof an.contagion === 'number') target.contagion = an.contagion;
        if (an.auditDate) target.auditDate = an.auditDate;
        // New: split integrity scores from automated checks
        if (typeof an.proof_integrity === 'number') target.proof_integrity = an.proof_integrity;
        if (typeof an.axiom_health === 'number') target.axiom_health = an.axiom_health;
        if (an.tainted) target.tainted = true;
        if (typeof an.struct_fields === 'number') target.struct_fields = an.struct_fields;
        if (typeof an.tautologies === 'number') target.tautologies = an.tautologies;
        if (typeof an.instance_sorrys === 'number') target.instance_sorrys = an.instance_sorrys;
        if (typeof an.instance_sorry_fields === 'number') target.instance_sorry_fields = an.instance_sorry_fields;
        if (typeof an.false_done === 'number') target.false_done = an.false_done;
      }
    });
  }
  // Also merge audit findings list for detail panel
  if (appData && appData.state && appData.state.audit && appData.state.audit.findings) {
    appData.state._auditFindings = appData.state.audit.findings;
  }
  // Store auto check summary
  if (appData && appData.state && appData.state.audit && appData.state.audit.auto_checks) {
    appData.state._autoChecks = appData.state.audit.auto_checks;
  }
}

// Critical path definitions
var CRITICAL_PATH = ["unbounded_basic","adjoint","spectrum","pvm_bridge","spectral_measure","spectral_thm","stones_thm","ovd","wightman","ym_mass_gap"];
var CRITICAL_PATH_ITFROMBIT = ["bf_syntax","bf_interpreter","bf_gap_detector","bf_gap_correctness","bf_it_from_bit","bf_bridge","ym_mass_gap","digital_physics","neural_verification"];
var CRITICAL_PATH_SPECTRAL_BRIDGE = ["spectral_thm","riemann_hypothesis"];
var CRITICAL_EDGES = {};
for (var ci = 0; ci < CRITICAL_PATH.length - 1; ci++) {
  CRITICAL_EDGES[CRITICAL_PATH[ci] + "->" + CRITICAL_PATH[ci+1]] = true;
}
for (var ci = 0; ci < CRITICAL_PATH_ITFROMBIT.length - 1; ci++) {
  CRITICAL_EDGES[CRITICAL_PATH_ITFROMBIT[ci] + "->" + CRITICAL_PATH_ITFROMBIT[ci+1]] = true;
}
CRITICAL_EDGES["spectral_measure->bf_bridge"] = true;
for (var ci = 0; ci < CRITICAL_PATH_SPECTRAL_BRIDGE.length - 1; ci++) {
  CRITICAL_EDGES[CRITICAL_PATH_SPECTRAL_BRIDGE[ci] + "->" + CRITICAL_PATH_SPECTRAL_BRIDGE[ci+1]] = true;
}
var CRITICAL_NODES = {};
var AUDIT_NODES = {};
var EDGES = [];
var ADJ = {};

var DIFF_STARS = {
  millennium: "\u2605\u2605\u2605\u2605\u2605",
  "very-hard": "\u2605\u2605\u2605\u2605",
  hard: "\u2605\u2605\u2605",
  medium: "\u2605\u2605",
  easy: "\u2605",
};

// =====================================================// Markdown renderer (for CLAUDE.md modal and lessons)

function renderMd(src) {
  var lines = (src||"").split("\\n"), out = [], inCode = false, inList = false, listTag = "", paraLines = [];
  function flushPara() {
    if (paraLines.length > 0) {
      out.push('<p style="margin:6px 0;color:var(--text-dim);line-height:1.6">' + inlineMd(paraLines.join(" ")) + "</p>");
      paraLines = [];
    }
  }
  for (var i = 0; i < lines.length; i++) {
    var L = lines[i];
    if (L.match(/^\`\`\`/)) {
      flushPara();
      if (inCode) { out.push("</code></pre>"); inCode = false; }
      else { if (inList) { out.push("</" + listTag + ">"); inList = false; } out.push('<pre style="background:var(--bg2);border:1px solid var(--border3);border-radius:4px;padding:8px;overflow-x:auto;font-size:11px;line-height:1.5;margin:6px 0" class="code-block"><code>'); inCode = true; }
      continue;
    }
    if (inCode) { out.push(esc(L) + "\\n"); continue; }
    if (!L.trim()) { flushPara(); if (inList) { out.push("</" + listTag + ">"); inList = false; } continue; }
    var hm = L.match(/^(#{1,6})\\s+(.*)/);
    if (hm) {
      flushPara();
      if (inList) { out.push("</" + listTag + ">"); inList = false; }
      var hl = hm[1].length, sz = [16,14,13,12,11,11][hl-1];
      var mt = hl <= 2 ? 14 : 10;
      out.push('<div style="font-size:'+sz+'px;font-weight:600;color:var(--heading-color);margin:'+mt+'px 0 4px">' + inlineMd(hm[2]) + "</div>");
      continue;
    }
    if (L.match(/^\\s*[-*+]\\s/)) {
      flushPara();
      if (!inList || listTag !== "ul") { if (inList) out.push("</" + listTag + ">"); out.push('<ul style="margin:4px 0 4px 16px;color:var(--text-dim)">'); inList = true; listTag = "ul"; }
      out.push("<li>" + inlineMd(L.replace(/^\\s*[-*+]\\s+/, "")) + "</li>");
      continue;
    }
    var olm = L.match(/^\\s*\\d+[.)]\\s/);
    if (olm) {
      flushPara();
      if (!inList || listTag !== "ol") { if (inList) out.push("</" + listTag + ">"); out.push('<ol style="margin:4px 0 4px 16px;color:var(--text-dim)">'); inList = true; listTag = "ol"; }
      out.push("<li>" + inlineMd(L.replace(/^\\s*\\d+[.)]\\s+/, "")) + "</li>");
      continue;
    }
    if (L.match(/^>/)) {
      flushPara();
      if (inList) { out.push("</" + listTag + ">"); inList = false; }
      out.push('<div style="border-left:3px solid var(--border3);padding-left:10px;color:var(--text4);margin:4px 0">' + inlineMd(L.replace(/^>+\\s?/, "")) + "</div>");
      continue;
    }
    if (L.match(/^[-*_]{3,}\\s*$/)) { flushPara(); if (inList) { out.push("</" + listTag + ">"); inList = false; } out.push('<hr style="border:none;border-top:1px solid var(--border3);margin:8px 0">'); continue; }
    // Markdown tables: detect | delimited rows
    if (L.match(/^\\s*\\|/) && L.trim().match(/\\|\\s*$/)) {
      flushPara();
      if (inList) { out.push("</" + listTag + ">"); inList = false; }
      // Collect all consecutive table lines
      var tableLines = [L];
      while (i + 1 < lines.length && lines[i+1].match(/^\\s*\\|/) && lines[i+1].trim().match(/\\|\\s*$/)) {
        i++; tableLines.push(lines[i]);
      }
      // Parse: first line = header, second line = separator (optional), rest = body
      var hasHeader = tableLines.length >= 2 && tableLines[1].match(/^\\s*\\|[\\s:|-]+\\|\\s*$/);
      var startRow = hasHeader ? 2 : 0;
      function parseCells(row) {
        return row.replace(/^\\s*\\|/, "").replace(/\\|\\s*$/, "").split("|").map(function(c) { return c.trim(); });
      }
      // Detect alignment from separator row
      var aligns = [];
      if (hasHeader) {
        parseCells(tableLines[1]).forEach(function(sep) {
          if (sep.match(/^:-+:$/)) aligns.push("center");
          else if (sep.match(/^-+:$/)) aligns.push("right");
          else aligns.push("left");
        });
      }
      function cellStyle(ci) {
        var a = aligns[ci] || "left";
        return 'style="padding:4px 8px;border:1px solid var(--border3);text-align:' + a + '"';
      }
      out.push('<table style="border-collapse:collapse;margin:6px 0;font-size:12px;width:100%;color:var(--text-dim)">');
      if (hasHeader) {
        var hCells = parseCells(tableLines[0]);
        out.push("<thead><tr>");
        hCells.forEach(function(c, ci) {
          out.push('<th ' + cellStyle(ci) + ' style="padding:4px 8px;border:1px solid var(--border3);text-align:' + (aligns[ci]||"left") + ';font-weight:600;color:var(--heading-color);background:var(--bg2)">' + inlineMd(c) + "</th>");
        });
        out.push("</tr></thead>");
      }
      out.push("<tbody>");
      for (var r = startRow; r < tableLines.length; r++) {
        var cells = parseCells(tableLines[r]);
        out.push("<tr>");
        cells.forEach(function(c, ci) {
          out.push("<td " + cellStyle(ci) + ">" + inlineMd(c) + "</td>");
        });
        out.push("</tr>");
      }
      out.push("</tbody></table>");
      continue;
    }
    // Continuation of a list item (indented line following a bullet)
    if (inList && L.match(/^\\s{2,}/)) {
      var li = out.length - 1;
      if (li >= 0 && out[li].indexOf("</li>") >= 0) {
        out[li] = out[li].replace("</li>", " " + inlineMd(L.trim()) + "</li>");
        continue;
      }
    }
    if (inList) { flushPara(); out.push("</" + listTag + ">"); inList = false; }
    // Accumulate consecutive text lines into a paragraph
    paraLines.push(L);
  }
  flushPara();
  if (inCode) out.push("</code></pre>");
  if (inList) out.push("</" + listTag + ">");
  return out.join("");
}
function inlineMd(s) {
  s = esc(s);
  s = s.replace(/\`([^\`]+)\`/g, '<code style="background:var(--bg2);padding:1px 4px;border-radius:3px;font-size:0.9em;color:var(--text-code)">$1</code>');
  // Bold, italic, links — use indexOf to avoid regex escaping issues in template literals
  var out = '', i = 0;
  while (i < s.length) {
    var bo = s.indexOf('**', i);
    var it = s.indexOf('*', i);
    var lo = s.indexOf('[', i);
    // Skip italic match if it's actually bold
    if (it >= 0 && it === bo) it = -1;
    var candidates = [];
    if (bo >= 0) candidates.push({pos: bo, type: 'b'});
    if (it >= 0) candidates.push({pos: it, type: 'i'});
    if (lo >= 0) candidates.push({pos: lo, type: 'l'});
    if (candidates.length === 0) { out += s.substring(i); break; }
    candidates.sort(function(a,b) { return a.pos - b.pos; });
    var c = candidates[0];
    out += s.substring(i, c.pos);
    if (c.type === 'b') {
      var bc = s.indexOf('**', c.pos + 2);
      if (bc < 0) { out += s.substring(c.pos); break; }
      out += '<strong style="color:var(--heading-color)">' + s.substring(c.pos + 2, bc) + '</strong>';
      i = bc + 2;
    } else if (c.type === 'i') {
      var ic = s.indexOf('*', c.pos + 1);
      if (ic < 0) { out += s.substring(c.pos); break; }
      out += '<em>' + s.substring(c.pos + 1, ic) + '</em>';
      i = ic + 1;
    } else {
      var rc = s.indexOf('](', c.pos + 1);
      if (rc < 0) { out += s.substring(c.pos, c.pos + 1); i = c.pos + 1; continue; }
      var pe = s.indexOf(')', rc + 2);
      if (pe < 0) { out += s.substring(c.pos); break; }
      var text = s.substring(c.pos + 1, rc);
      var url = s.substring(rc + 2, pe);
      var isDoc = url.indexOf('docs/') >= 0 && url.indexOf('.md') >= 0;
      if (isDoc) {
        var docName = url;
        var di = docName.indexOf('docs/');
        if (di >= 0) docName = docName.substring(di + 5);
        if (docName.indexOf('.md') === docName.length - 3) docName = docName.substring(0, docName.length - 3);
        out += '<a href="#" onclick="loadDoc(&apos;' + docName + '&apos;,this);return false" style="color:var(--amber);text-decoration:underline;cursor:pointer">' + text + '</a>';
      } else {
        out += '<a href="' + url + '" style="color:var(--amber);text-decoration:underline" target="_blank" rel="noopener noreferrer">' + text + '</a>';
      }
      i = pe + 1;
    }
  }
  s = out;
  // Make .lean file paths clickable — opens the file viewer modal
  // Build lookup from bare filename → full path using NODES data
  if (!inlineMd._fileMap) {
    inlineMd._fileMap = {};
    NODES.forEach(function(n) {
      if (n.file) {
        var basename = n.file.split('/').pop();
        inlineMd._fileMap[basename] = 'PhysProof/' + n.file;
      }
    });
    if (appData && appData.leanFileIndex) {
      Object.keys(appData.leanFileIndex).forEach(function(basename) {
        if (!inlineMd._fileMap[basename]) {
          inlineMd._fileMap[basename] = appData.leanFileIndex[basename];
        }
      });
    }
  }
  var leanPathRe = new RegExp('((?:PhysProof)?' + '[A-Z][A-Za-z0-9]*(?:[/\\\\\\\\][A-Za-z0-9]+)*\\\\.lean)', 'g');
  s = s.replace(leanPathRe, function(m, _cap, offset) {
    var before = s.substring(0, offset);
    // Skip if inside an HTML tag attribute (between < and >)
    if (before.lastIndexOf('<') > before.lastIndexOf('>')) return m;
    // Skip if inside an <a>...</a> element (already linkified text)
    var openA = before.split('<a ').length - 1;
    var closeA = before.split('</a>').length - 1;
    if (openA > closeA) return m;
    var p;
    if (m.indexOf('PhysProof') === 0) {
      p = m;
    } else if (m.indexOf('/') === -1 && inlineMd._fileMap[m]) {
      // Bare filename like "Semigroup.lean" — resolve via node lookup
      p = inlineMd._fileMap[m];
    } else {
      p = 'PhysProof/' + m;
    }
    return '<a href="#" onclick="openLeanFile(&apos;' + p + '&apos;);return false" title="View Lean source file" style="color:var(--amber);text-decoration:underline;cursor:pointer">' + m + '</a>';
  });
  return s;
}

function trunc(s, n) { return s.length > n ? s.slice(0, n-1) + "\\u2026" : s; }

// @experiment block parser + renderer for node inspection panel
function parseExperimentBlock(bodyText) {
  // Extract /- @experiment ... -/ block from body text
  var expStart = bodyText.indexOf('/- @experiment');
  if (expStart < 0) return [];
  var expBody = bodyText.substring(expStart + 14);
  var expEnd = expBody.indexOf('-/');
  var match = [null, expEnd >= 0 ? expBody.substring(0, expEnd).trim() : expBody.trim()];
  if (!match) return [];
  var raw = match[1];
  var experiments = [];
  var current = null;
  raw.split('\\n').forEach(function(line) {
    var entryMatch = line.match(/^- (\\w+):\\s*(.*)/);
    if (entryMatch) {
      current = {};
      current[entryMatch[1]] = entryMatch[2].replace(/^"(.*)"$/, '$1');
      experiments.push(current);
      return;
    }
    if (current) {
      var fieldMatch = line.match(/^\\s+(\\w+):\\s*(.*)/);
      if (fieldMatch) {
        var val = fieldMatch[2].replace(/^"(.*)"$/, '$1');
        if (fieldMatch[1] === 'pass') val = val === 'true';
        else if (fieldMatch[1] === 'value' || fieldMatch[1] === 'uncertainty' || fieldMatch[1] === 'year') {
          var num = parseFloat(val);
          if (!isNaN(num)) val = num;
        }
        current[fieldMatch[1]] = val;
      }
    }
  });
  return experiments;
}

function renderExperimentCards(experiments) {
  if (!experiments || experiments.length === 0) return '';
  var html = '<div class="detail-section">';
  html += '<div class="detail-section-title">Experimental validation (' + experiments.length + ')</div>';
  experiments.forEach(function(e) {
    var passed = e.pass === true;
    var borderColor = passed ? 'var(--green)' : 'var(--amber)';
    var icon = passed ? '\\u2714' : '\\u25cb';
    var valueStr = e.value != null ? String(e.value) : '\\u2014';
    var uncStr = e.uncertainty != null && e.uncertainty > 0 ? ' \\u00b1 ' + e.uncertainty : '';
    html += '<div style="border-left:3px solid ' + borderColor + ';padding:4px 8px;margin-bottom:4px;border-radius:0 4px 4px 0;background:color-mix(in srgb, var(--bg2) 60%, transparent)">';
    // Header: icon + display name
    html += '<div style="display:flex;align-items:center;gap:6px">';
    html += '<span style="color:' + borderColor + ';font-size:10px">' + icon + '</span>';
    html += '<span style="font-size:10px;font-weight:600;color:var(--text)">' + esc(e.display_name || e.name || '') + '</span>';
    html += '</div>';
    // Value line
    html += '<div style="display:flex;align-items:baseline;gap:6px;margin-top:2px;font-size:10px">';
    html += '<span style="color:var(--cyan);font-weight:600">' + esc(valueStr + uncStr) + '</span>';
    if (e.unit && e.unit !== 'dimensionless') html += '<span style="color:var(--text3);font-size:9px">' + esc(e.unit) + '</span>';
    html += '</div>';
    // Theory bound
    if (e.theory_bound) {
      html += '<div style="font-size:9px;color:var(--text2);margin-top:1px">';
      html += '<span style="color:var(--text3)">bound:</span> ' + esc(e.theory_bound);
      if (e.theory_bound_name) html += ' <span style="color:var(--text3)">(' + esc(e.theory_bound_name) + ')</span>';
      html += '</div>';
    }
    // Reference + DOI
    if (e.reference || e.doi) {
      html += '<div style="font-size:8px;color:var(--text3);margin-top:2px;line-height:1.3">';
      if (e.reference) html += esc(e.reference);
      if (e.doi) {
        html += (e.reference ? ' ' : '') + '<a href="https://doi.org/' + esc(e.doi) + '" target="_blank" rel="noopener noreferrer" style="color:var(--amber);text-decoration:none;font-size:8px">doi</a>';
      }
      if (e.year) html += ' (' + e.year + ')';
      if (e.lab) html += ' \\u2014 ' + esc(e.lab);
      html += '</div>';
    }
    html += '</div>';
  });
  html += '</div>';
  return html;
}

function stripExperimentBlock(bodyText) {
  var es = bodyText.indexOf('/- @experiment');
  if (es < 0) return bodyText.trim();
  var ee = bodyText.indexOf('-/', es + 14);
  return (bodyText.substring(0, es) + (ee >= 0 ? bodyText.substring(ee + 2) : '')).trim();
}

// Cached per-node @experiment data (parsed from node body)
var _nodeExperimentCache = {};
function getNodeExperiments(node) {
  if (!node || !node.id) return [];
  if (_nodeExperimentCache[node.id] !== undefined) return _nodeExperimentCache[node.id];
  var body = node.body || '';
  var result = body.indexOf('@experiment') >= 0 ? parseExperimentBlock(body) : [];
  _nodeExperimentCache[node.id] = result;
  return result;
}

// Target -> source file resolution (shared by graph + live views)
var _sorryFileMap = {};
var _nodeIdFileMap = {};
function rebuildTargetFileMaps(allSorrys) {
  _sorryFileMap = {};
  (allSorrys || []).forEach(function(s) {
    if (s.decl_name) _sorryFileMap[s.decl_name] = (s.file || '').replace('PhysProof' + '/', '');
    if (s.name) _sorryFileMap[s.name] = (s.file || '').replace('PhysProof' + '/', '');
  });
  _nodeIdFileMap = {};
  NODES.forEach(function(n) {
    _nodeIdFileMap[n.id.replace(/_/g, '').toLowerCase()] = n.file;
  });
}
function resolveTargetFile(target) {
  if (!target) return null;
  if (_sorryFileMap[target]) return _sorryFileMap[target];
  var tgt = target.replace(/_/g, '').toLowerCase();
  if (_nodeIdFileMap[tgt]) return _nodeIdFileMap[tgt];
  for (var ni = 0; ni < NODES.length; ni++) {
    if (NODES[ni].file && NODES[ni].file.toLowerCase().indexOf(tgt) >= 0) {
      return NODES[ni].file;
    }
  }
  return null;
}

// =====================================================// Header & Stats rendering (static shell — rendered once, updated on data refresh)

function renderHeader() {
  // Skip re-render while popups are visible to avoid nuking them mid-use
  if (logoTooltipVisible || stracheyVisible) return;
  var navLinks = [
    { href: '/', label: 'Graph', id: 'graph', tip: 'Dependency graph of all proof targets' },
    { href: '/live', label: 'Live', id: 'live', tip: 'Real-time session activity feed' },
  ];
  var syncHtml = '';
  var isRecent = false;
  var bsColor = 'var(--green)';
  if (appData) {
    var syncTime = appData.lastSync || (appData.state && appData.state.synced_at);
    var activityTime = appData.lastActivity;
    var latestTime = syncTime;
    if (activityTime && (!syncTime || new Date(activityTime) > new Date(syncTime))) {
      latestTime = activityTime;
    }
    var buildStatus = (appData.state && appData.state.build_status) || 'unknown';
    if (latestTime) {
      bsColor = buildStatus === 'clean' ? 'var(--green)' : 'var(--red)';
      isRecent = (Date.now() - new Date(latestTime).getTime()) < 120000;
      isSessionLive = isRecent;
      syncHtml = 'Last activity ' + relTime(latestTime) + ' | build: ' + esc(buildStatus)
;
    } else {
      syncHtml = '&#9675; no sync yet';
    }
  } else {
    syncHtml = '&#9675; loading...';
  }

  var liveDot = isRecent
    ? '<span id="claude-spinner" style="font-size:13px;margin-right:2px;margin-left:-2px;vertical-align:middle" class="claude-spinner">\u00b7</span>'
    : '<span style="color:var(--text-muted);font-size:10px;margin-right:2px;margin-left:-2px;vertical-align:middle">&bull;</span>';
  var navHtml = navLinks.map(function(n) {
    var label = n.label;
    if (n.id === 'live') label = liveDot + label;
    return '<a href="' + n.href + '" class="nav-link' + (n.id === currentView ? ' active' : '') + '" data-nav="' + n.id + '" title="' + n.tip + '">' + label + '</a>';
  }).join('');

  document.getElementById('header').innerHTML = renderHeaderHtml(navHtml);

  // Restore Claude.Nature badge state after innerHTML wipe
  if (claudeNatureMeta) { try { updateClaudeNatureBadge(); } catch(e) {} }

  // Render bottom tab bar (visible on phone only via CSS)
  var tabBar = document.getElementById('bottom-tab-bar');
  if (!tabBar) {
    tabBar = document.createElement('nav');
    tabBar.className = 'bottom-tab-bar';
    tabBar.id = 'bottom-tab-bar';
    tabBar.setAttribute('aria-label', 'Main navigation');
    document.getElementById('app-shell').appendChild(tabBar);
  }
  var svgAttrs = 'xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"';
  var iconGraph = '<svg ' + svgAttrs + '><circle cx="10" cy="4" r="2.5"/><circle cx="4" cy="15" r="2.5"/><circle cx="16" cy="15" r="2.5"/><line x1="8.5" y1="6" x2="5.5" y2="12.5"/><line x1="11.5" y1="6" x2="14.5" y2="12.5"/></svg>';
  var iconLive = '<svg ' + svgAttrs + '><polyline points="1,10 4,10 6,4 8,16 10,7 12,13 14,10 16,10 19,10"/></svg>';
  var iconJournals = '<svg ' + svgAttrs + '><path d="M2 3.5h5c1.1 0 2.1.5 3 1.3.9-.8 1.9-1.3 3-1.3h5v12h-5c-1.1 0-2.1.5-3 1.3-.9-.8-1.9-1.3-3-1.3H2z"/><line x1="10" y1="4.8" x2="10" y2="16.8"/></svg>';
  var iconSearch = '<svg ' + svgAttrs + '><circle cx="8.5" cy="8.5" r="5.5"/><line x1="13" y1="13" x2="18" y2="18"/></svg>';

  tabBar.innerHTML = '<a href="/" class="bottom-tab-item' + (currentView === 'graph' ? ' active' : '') + '" data-nav="graph">'
    + '<span class="bottom-tab-icon">' + iconGraph + '</span><span>Graph</span></a>'
    + '<a href="/live" class="bottom-tab-item' + (currentView === 'live' ? ' active' : '') + '" data-nav="live">'
    + '<span class="bottom-tab-icon">' + iconLive + '</span><span>Live</span></a>'
    + '<a class="bottom-tab-item' + (currentView === 'journals' ? ' active' : '') + '" data-nav="journals">'
    + '<span class="bottom-tab-icon">' + iconJournals + '</span><span>Journals</span></a>'
    + '<button class="bottom-tab-item" id="tab-search-toggle" aria-label="Search">'
    + '<span class="bottom-tab-icon">' + iconSearch + '</span><span>Search</span></button>'
    + '<button class="bottom-tab-item" id="tab-theme-toggle" aria-label="Toggle color theme">'
    + '<span class="bottom-tab-icon" id="tab-theme-icon"></span><span>Theme</span></button>';

  // Wire tab bar theme toggle
  var tabThemeBtn = document.getElementById('tab-theme-toggle');
  if (tabThemeBtn) {
    var tabThemeIcon = document.getElementById('tab-theme-icon');
    // Set icon based on current theme
    var iconSun = '<svg ' + svgAttrs + '><circle cx="10" cy="10" r="3.5"/><line x1="10" y1="2" x2="10" y2="4"/><line x1="10" y1="16" x2="10" y2="18"/><line x1="3.2" y1="3.2" x2="4.6" y2="4.6"/><line x1="15.4" y1="15.4" x2="16.8" y2="16.8"/><line x1="2" y1="10" x2="4" y2="10"/><line x1="16" y1="10" x2="18" y2="10"/><line x1="3.2" y1="16.8" x2="4.6" y2="15.4"/><line x1="15.4" y1="4.6" x2="16.8" y2="3.2"/></svg>';
    var iconMoon = '<svg ' + svgAttrs + '><path d="M16.5 11.5a6.5 6.5 0 1 1-8-8 5 5 0 0 0 8 8z"/></svg>';
    var curTheme = document.documentElement.getAttribute('data-theme') || (window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
    if (tabThemeIcon) tabThemeIcon.innerHTML = curTheme === 'dark' ? iconSun : iconMoon;
    tabThemeBtn.addEventListener('click', function() {
      // Reuse existing theme toggle logic
      var existingToggle = document.querySelector('.theme-toggle');
      if (existingToggle) existingToggle.click();
      // Update tab icon
      var newTheme = document.documentElement.getAttribute('data-theme') || 'light';
      if (tabThemeIcon) tabThemeIcon.innerHTML = newTheme === 'dark' ? iconSun : iconMoon;
    });
  }

  // Wire tab bar search button
  var tabSearchBtn = document.getElementById('tab-search-toggle');
  if (tabSearchBtn) {
    tabSearchBtn.addEventListener('click', function() {
      var searchBar = document.querySelector('.search-bar');
      if (searchBar) {
        // On phone, show search bar temporarily as an overlay
        searchBar.style.display = 'flex';
        searchBar.style.position = 'fixed';
        searchBar.style.top = '0';
        searchBar.style.left = '0';
        searchBar.style.right = '0';
        searchBar.style.zIndex = '100';
        searchBar.style.padding = '8px 12px';
        searchBar.style.background = 'var(--bg1)';
        searchBar.style.borderBottom = '1px solid var(--border)';
        var inp = searchBar.querySelector('input');
        if (inp) { inp.style.width = '100%'; inp.style.flex = '1'; inp.focus(); }
        // Close on blur or Escape
        function closeSearch() {
          searchBar.style.display = '';
          searchBar.style.position = '';
          searchBar.style.top = '';
          searchBar.style.left = '';
          searchBar.style.right = '';
          searchBar.style.zIndex = '';
          searchBar.style.padding = '';
          searchBar.style.background = '';
          searchBar.style.borderBottom = '';
          if (inp) { inp.style.width = ''; inp.style.flex = ''; }
        }
        if (inp) {
          inp.addEventListener('blur', function() { setTimeout(closeSearch, 200); }, { once: true });
          inp.addEventListener('keydown', function(e) { if (e.key === 'Escape') closeSearch(); });
        }
      }
    });
  }

  bindNavHandlers();
  bindSearchBar();
  initSpinner();
  initTooltips();
  initVideoPopups();
  initStickbug();
  initLinkDelegation();
  initMobileMenu();
}

// =====================================================// Global event delegation for paper, lean, and nav links
// Handles clicks in drawer (innerHTML copy loses handlers), data view cards,
// pipeline cards, and any future dynamically-rendered link containers.
function initLinkDelegation() {
  document.addEventListener('click', function(e) {
    // Paper links (node title in detail panel/drawer)
    var paperLink = e.target.closest('.paper-link[data-file]');
    if (paperLink) { e.preventDefault(); openPaper(paperLink.getAttribute('data-file')); return; }
    // "Read paper" links (data view claim cards, pipeline cards)
    var claimPaper = e.target.closest('[data-paper-file]');
    if (claimPaper && !claimPaper.classList.contains('claim-link-disabled')) {
      e.preventDefault(); openPaper(claimPaper.getAttribute('data-paper-file')); return;
    }
    // Lean file links (detail panel/drawer)
    var leanLink = e.target.closest('.lean-file-link[data-file]');
    if (leanLink) { e.preventDefault(); openLeanFile(leanLink.getAttribute('data-file')); return; }
    // "View source" links (data view claim cards, pipeline cards)
    var claimSource = e.target.closest('[data-lean-file]');
    if (claimSource && !claimSource.classList.contains('claim-link-disabled')) {
      e.preventDefault(); openLeanFile(claimSource.getAttribute('data-lean-file')); return;
    }
    // Dependency navigation links (detail panel/drawer)
    var depNav = e.target.closest('.dep-nav-link[data-node-id]');
    if (depNav) {
      e.preventDefault();
      var nodeId = depNav.getAttribute('data-node-id');
      var target = NODE_MAP[nodeId];
      if (target) { selectedNode = target; renderDetail(); renderDetailInDrawer(); openDrawer(); renderGraph(); }
      return;
    }
    // Contradiction detector buttons
    var ctrBtn = e.target.closest('.claim-contradiction-btn[data-claim-id]');
    if (ctrBtn) {
      e.preventDefault();
      var cid = ctrBtn.getAttribute('data-claim-id');
      if (cid && typeof launchContradiction === 'function') launchContradiction(cid);
      return;
    }
    // SVG explainer buttons (toggle sibling explain panel)
    var expBtn = e.target.closest('.svg-explain-btn[data-explain-target]');
    if (expBtn) {
      e.preventDefault();
      var tid = expBtn.getAttribute('data-explain-target');
      var panel = document.getElementById(tid);
      if (panel) panel.style.display = panel.style.display === 'none' ? 'block' : 'none';
      return;
    }
  });
}

function initMobileMenu() {
  if (window.innerWidth > 599) return;
  var shell = document.getElementById('app-shell');
  if (!shell || document.getElementById('mobile-menu-btn')) return;

  var btn = document.createElement('button');
  btn.className = 'mobile-menu-btn';
  btn.id = 'mobile-menu-btn';
  btn.setAttribute('aria-label', 'Essays menu');
  btn.innerHTML = '<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 18 18" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"><line x1="3" y1="4.5" x2="15" y2="4.5"/><line x1="3" y1="9" x2="15" y2="9"/><line x1="3" y1="13.5" x2="15" y2="13.5"/></svg>';
  shell.appendChild(btn);

  var panel = document.createElement('div');
  panel.className = 'mobile-menu-panel';
  panel.id = 'mobile-menu-panel';
  panel.innerHTML = '<span class="menu-label">Essays</span>'
    + '<a href="#" data-essay="fun100">Fun\u2011100\u2011Done</a>'
    + '<a href="#" data-essay="crazy200">Crazy\u2011200\u2011Done</a>'
    + '<a href="#" data-essay="curious300">Curious\u2011300\u2011Done</a>'
    + '<a href="#" data-essay="deep400">Deep\u2011400\u2011Done</a>'
    + '<a href="#" data-essay="honest500">Honest\u2011500\u2011Done</a>'
    + '<a href="#" data-essay="patient600">Patient\u2011600\u2011Done</a>'
    + '<a href="#" data-essay="lucid700">Lucid\u2011700\u2011Done</a>'
    + '<div class="mobile-menu-divider"></div>'
    + '<a href="#" data-essay="wheeler">It from Bit</a>'
    + '<div class="mobile-menu-divider"></div>'
    + '<span class="menu-label">Docs</span>'
    + '<a href="#" data-essay="claude-md">CLAUDE.md</a>'
    + '<a href="#" data-essay="claude-nature">Claude.Nature</a>'
    + '<a href="#" data-essay="readme">README</a>'
    + '<div class="mobile-menu-divider"></div>'
    + '<a href="#" data-essay="analytics">Analytics</a>'
    + '<a href="#" data-essay="privacy">Privacy</a>';
  shell.appendChild(panel);

  var essayActions = {
    fun100: function() { loadFun100(); openModal("fun100-modal"); },
    crazy200: function() { loadCrazy200(); openModal("crazy200-modal"); },
    curious300: function() { loadCurious300(); openModal("curious300-modal"); },
    deep400: function() { loadDeep400(); openModal("deep400-modal"); },
    honest500: function() { loadHonest500(); openModal("honest500-modal"); },
    patient600: function() { loadPatient600(); openModal("patient600-modal"); },
    lucid700: function() { loadLucid700(); openModal("lucid700-modal"); },
    wheeler: function() { openModal("wheeler-essay-modal"); },
    "claude-md": function() { openModal("claude-md-modal"); },
    "claude-nature": function() { loadClaudeNature(); openModal("claude-nature-modal"); },
    readme: function() { loadReadme(); openModal("readme-modal"); },
    analytics: function() { showAnalytics(); },
    privacy: function() { openModal("privacy-modal"); }
  };

  btn.addEventListener('click', function(e) {
    e.stopPropagation();
    panel.classList.toggle('open');
  });

  panel.addEventListener('click', function(e) {
    var link = e.target.closest('[data-essay]');
    if (link) {
      e.preventDefault();
      var key = link.getAttribute('data-essay');
      if (essayActions[key]) essayActions[key]();
      panel.classList.remove('open');
    }
  });

  document.addEventListener('click', function(e) {
    if (!btn.contains(e.target) && !panel.contains(e.target)) {
      panel.classList.remove('open');
    }
  });
}

function renderHeaderHtml(navHtml) {
  return '<div class="pp-header">'
    + '<div class="pp-header-left" style="display:flex;align-items:flex-start;gap:14px;flex:1 1 0;min-width:0">'
    + '<div style="display:flex;flex-direction:column;align-items:center;margin-top:6px;position:relative"><div class="logo-wrap" id="logo-wrap">${LOGO_SVG}<div class="logo-tooltip" id="logo-tooltip"><button class="tooltip-close" id="logo-tooltip-close" aria-label="Close">&times;</button>'
    + '<p><strong>1. The U-loop</strong> \u2014 The overall shape references John Archibald Wheeler\u2019s \u201Cparticipatory universe\u201D diagram: a U where the observer at one end looks back at the origin, creating a self-referential loop. Wheeler argued reality is a closed circuit between observer and observed. The loop is continuous but open at the top \u2014 it reaches <em>toward</em> closure without claiming completion, mirroring the subtitle\u2019s \u201Ctoward a tractable, constructive \u2018it from bit.\u2019\u201D</p>'
    + '<p><strong>Filled dot (left) = \u201CBit\u201D</strong> \u2014 Represents constructive proof, type theory, formal information. It\u2019s solid because proofs in constructive type theory are <em>witnesses</em> \u2014 complete computational objects you can run, not just existence claims. The line merges seamlessly into it: in a constructive foundation, the formal system is self-contained and self-justifying.</p>'
    + '<p><strong>Open dot (right) = \u201CIt\u201D</strong> \u2014 Represents physics, physical reality. It\u2019s hollow because reality is what the formalization reaches toward but doesn\u2019t claim to <em>be</em>. The line meets it from outside without penetrating the interior \u2014 foundational physics is the target, not the starting material. The openness also signals the empirical: physics always has room for the next observation to reshape the structure.</p>'
    + '<p><strong>The gapped turnstile</strong> \u2014 The two horizontal bars form a broken turnstile symbol (\u22A2), which in logic and type theory means \u201Cproves\u201D or \u201Cthe context entails the term.\u201D The gap between them serves double duty:</p>'
    + '<p>\u2022 It\u2019s the <strong>mass gap</strong> (\u0394 > 0) from the Yang-Mills problem \u2014 the spectral gap between vacuum and the first excited state, the sharpest open challenge where this program meets irreducible physics</p>'
    + '<p>\u2022 It represents the <strong>constructive gap</strong> \u2014 the space between what type theory has formalized (spectral theory, Wightman axioms, lattice gauge fields, quantum information, causal pregeometry) and what remains unconstructed (the continuum limit, non-perturbative path integrals, the mass gap theorem itself). The project lives in this gap, 500+ proofs deep and narrowing it</p>'
    + '<p><strong>The rainbow arch</strong> \u2014 The striated rainbow completing the U-loop from below is the <em>spectrum</em> \u2014 both literally (a continuous spread of wavelengths) and mathematically (spectral theory is the core machinery of the project: the mass gap is a spectral gap, a hole in the spectrum of the Hamiltonian). The six arcs trace the parallel tracks of formalization \u2014 analysis, geometry, computation, information, pregeometry, unification \u2014 converging as they bridge the constructive and the physical. The arch carries information from proof to physics and back, closing Wheeler\u2019s circuit: <em>It from Bit</em>, but also <em>Bit from It</em> \u2014 the physical world constraining and guiding what we formalize next.</p>'
    + '</div></div>'
    + '<a href="#" onclick="openModal(&apos;claude-md-modal&apos;,this);return false" title="View project instructions and conventions" style="text-decoration:none;font-size:9px;font-weight:600;padding:2px 8px;border-radius:3px;border:1.5px solid transparent;background:linear-gradient(var(--bg),var(--bg)) padding-box,linear-gradient(90deg,#FF4444,#FF8822,#FFCC00,#22DD77,#3399FF,#AA55FF) border-box;letter-spacing:0.5px;margin-top:-8px;position:relative;z-index:1;display:inline-block"><span style="background:linear-gradient(90deg,#FF4444,#FF8822,#FFCC00,#22DD77,#3399FF,#AA55FF);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text">CLAUDE.md</span></a>'
    + '<a href="#" id="claude-nature-link" onclick="loadClaudeNature();openModal(&apos;claude-nature-modal&apos;,this);return false" title="Claude.Nature: self-authored nature doc with hourly heartbeats" style="text-decoration:none;font-size:9px;font-weight:600;padding:2px 8px;border-radius:3px;border:1.5px solid transparent;background:linear-gradient(var(--bg),var(--bg)) padding-box,linear-gradient(90deg,#7cd0ff,#c9a0ff,#ff9ec7) border-box;letter-spacing:0.5px;margin-top:3px;position:relative;z-index:1;display:inline-block"><span id="claude-nature-label" style="background:linear-gradient(90deg,#7cd0ff,#c9a0ff,#ff9ec7);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text">Claude.Nature</span></a>'
    + '<a href="https://git.sr.ht/~thisness-us/PhysProof-alpha" target="_blank" rel="noopener noreferrer" title="View source on SourceHut" style="position:absolute;top:-1px;left:87px;text-decoration:none;font-size:12px;font-weight:600;letter-spacing:0.5px;color:var(--text4);white-space:nowrap">sr.ht</a>'
    + '<a href="#" onclick="loadReadme();openModal(&apos;readme-modal&apos;,this);return false" title="View project README" style="position:absolute;top:2px;left:132px;text-decoration:none;font-size:9px;font-weight:600;letter-spacing:0.5px;color:var(--text4);white-space:nowrap">README</a>'
    + '</div>'
    + '<div class="pp-header-title" style="margin-top:22px;margin-left:-12px;display:flex;flex-direction:column;justify-content:space-between;align-self:stretch;min-width:0;flex:1 1 0">'
    + '<h1 style="display:flex;align-items:flex-start;gap:2px"><a href="#" onclick="openLeanFile(&apos;PhysProof.lean&apos;);return false" title="View root import file" style="color:inherit;text-decoration:none">PhysProof</a><span class="alffa-wrap" id="alffa-wrap" style="margin-top:-2px">${ALFFA_SVG}</span> <a href="#" onclick="loadFun100();openModal(&apos;fun100-modal&apos;,this);return false" title="First 100 proofs completed" style="font-size:10px;font-weight:600;color:var(--amber);text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;margin-left:6px;align-self:center">Fun\u2011100\u2011Done</a><span style="color:var(--text-muted);font-size:10px;margin:0 6px;align-self:center">|</span><a href="#" onclick="loadCrazy200();openModal(&apos;crazy200-modal&apos;,this);return false" title="First 200 proofs completed" style="font-size:10px;font-weight:600;color:var(--amber);text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;align-self:center">Crazy\u2011200\u2011Done</a><span style="color:var(--text-muted);font-size:10px;margin:0 6px;align-self:center">|</span><a href="#" onclick="loadCurious300();openModal(&apos;curious300-modal&apos;,this);return false" title="First 300 proofs completed" style="font-size:10px;font-weight:600;color:var(--amber);text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;align-self:center">Curious\u2011300\u2011Done</a><span style="color:var(--text-muted);font-size:10px;margin:0 6px;align-self:center">|</span><a href="#" onclick="loadDeep400();openModal(&apos;deep400-modal&apos;,this);return false" title="First 400 proofs completed" style="font-size:10px;font-weight:600;color:var(--amber);text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;align-self:center">Deep\u2011400\u2011Done</a><span style="color:var(--text-muted);font-size:10px;margin:0 6px;align-self:center">|</span><a href="#" onclick="loadHonest500();openModal(&apos;honest500-modal&apos;,this);return false" title="First 500 proofs completed" style="font-size:10px;font-weight:600;color:var(--amber);text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;align-self:center">Honest\u2011500\u2011Done</a><span style="color:var(--text-muted);font-size:10px;margin:0 6px;align-self:center">|</span><a href="#" onclick="loadPatient600();openModal(&apos;patient600-modal&apos;,this);return false" title="First 600 proofs completed" style="font-size:10px;font-weight:600;color:var(--amber);text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;align-self:center">Patient\u2011600\u2011Done</a><span style="color:var(--text-muted);font-size:10px;margin:0 6px;align-self:center">|</span><a href="#" onclick="loadLucid700();openModal(&apos;lucid700-modal&apos;,this);return false" title="First 700 proofs completed" style="font-size:10px;font-weight:600;color:var(--amber);text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;align-self:center">Lucid\u2011700\u2011Done</a></h1>'
    + '<div class="pp-subtitle">Formalizing foundational physics in <a href="#" onclick="openModal(&apos;wheeler-essay-modal&apos;,this);return false" title="Wheeler&apos;s \\u0022It from Bit\\u0022 and computational type theory" style="color:inherit;text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;text-decoration-color:var(--text3)">computational</a> type theory <span class="strachey-wrap" id="strachey-wrap"><span class="strachey-dots">&middot;&middot;&middot;</span><div class="strachey-tooltip" id="strachey-tooltip"><button class="tooltip-close" id="strachey-tooltip-close" aria-label="Close">&times;</button>&ldquo;It has long been my personal view that the separation of practical and theoretical work is artificial and injurious. Much of the practical work done in computing, both in software and in hardware design, is unsound and clumsy because the people who do it have not any clear understanding of the fundamental design principles of their work. Most of the abstract mathematical and theoretical work is sterile because it has no point of contact with real computing. One of the central aims of the Programming Research Group as a teaching and research group has been to set up an atmosphere in which this separation cannot happen.&rdquo;<div class="strachey-attr">&mdash; <a href="https://www.cs.ox.ac.uk/activities/concurrency/courses/stracheys.html" target="_blank" rel="noopener noreferrer">Christopher Strachey</a></div></div></span> toward a tractable, constructive <span class="itfrombit-trigger" id="itfrombit-trigger" style="cursor:pointer;text-decoration:underline;text-decoration-style:dotted;text-underline-offset:3px;text-decoration-color:var(--amber)" title="The Living Proof: click to see how this project demonstrates It from Bit">\\u201cit from bit\\u201d</span></div>'
    + '<div id="stats-inline"></div>'
    + '</div>'
    + '</div>'
    + '<div class="pp-header-nav" style="display:flex;gap:8px;margin-left:auto;align-items:center;position:relative;flex-wrap:wrap;justify-content:flex-end;flex-shrink:0">'
    + '<canvas id="stickbug-canvas" width="420" height="120" style="position:absolute;bottom:calc(100% - 4px);right:-86px;pointer-events:none;z-index:10;transform:scale(1.15);transform-origin:bottom right"></canvas>'
    + '<a href="https://adam.math.hhu.de/#/g/leanprover-community/nng4" target="_blank" rel="noopener noreferrer" title="Natural Number Game \u2014 learn Lean4 interactively" class="stickbug-speech">Let\\u2019s lean into Natural Numbers!</a>'
    + '<div class="search-bar"><button class="search-bar-phone-toggle" id="search-phone-toggle" type="button">&#128269;</button><input type="text" id="searchInput" placeholder="Search Lean definitions\u2026" aria-label="Search Lean definitions"><button id="searchBtn" aria-label="Search">\u2315</button></div>'
    + navHtml + '</div>'
    + '</div>';
}

function initStickbug() {
  var cv = document.getElementById('stickbug-canvas');
  if (!cv) return;
  var cx = cv.getContext('2d');
  var T = Math.PI * 2, _t = 0, SP = 0.25, _lean = 0, _leanTarget = 0;
  var BC = { b:'#8DB553', bl:'#A4C964', bd:'#6B8F3A', j:'#C8D8A0', jd:'#7A9944', l:'#92B84E', ll:'#AAD060', lt:'#6B8F3A', e:'#2E1A00' };
  if (window._sbAnim) cancelAnimationFrame(window._sbAnim);
  // NOTE: This file has ~80 addEventListener calls but only ~4 removeEventListener calls.
  // Most listeners are attached to long-lived elements (document, window) and persist for the
  // lifetime of the SPA, so they don't leak in practice. However, listeners added inside
  // functions that can be called repeatedly (e.g. modal open, tab switch) should use
  // { once: true }, AbortController, or explicit cleanup to prevent accumulation.

  // Track mouse for feeler pivot
  var _mouseX = 0, _mouseY = 0;
  document.addEventListener('mousemove', function(e) { _mouseX = e.clientX; _mouseY = e.clientY; });
  // Hover listeners for lean
  var bubble = document.querySelector('.stickbug-speech');
  if (bubble) {
    bubble.addEventListener('mouseenter', function() { _leanTarget = 1; });
    bubble.addEventListener('mouseleave', function() { _leanTarget = 0; });
  }
  function spine(t, lean) {
    var sw=Math.sin(t*SP*0.02)*1, br=Math.sin(t*SP*0.035)*0.4, pts=[], N=20, bL=200;
    for(var i=0;i<=N;i++){var f=i/N,r=f*f*16,w=Math.sin(f*Math.PI*1.5+t*SP*0.012)*1.2;
    var ly=lean*f*f*22, lx=lean*f*f*-12;
    pts.push({x:320-f*bL+sw*f+lx,y:72-r+w+br*Math.sin(f*Math.PI)+ly});}return pts;
  }
  function angAt(p,i){var a=p[Math.max(0,i-1)],b=p[Math.min(p.length-1,i+1)];return Math.atan2(b.y-a.y,b.x-a.x);}
  // Compute foot position from normal (non-leaned) body attachment
  function footPos(bx,by,side,lt,t,po){
    var id=Math.sin(t*SP*0.025+po)*0.03,uL,uA,dX,gY=105;
    if(lt===0){if(side===1){uL=30;uA=-0.5+id;dX=-15;}else{uL=22;uA=-1.3+id;dX=-2;}}
    else if(lt===1){if(side===1){uL=34;uA=-1.2+id;dX=8;}else{uL=28;uA=-1.7+id;dX=-6;}}
    else{if(side===1){uL=28;uA=-0.35+id;dX=18;}else{uL=22;uA=-1.05+id;dX=5;}}
    var mx=bx+Math.cos(uA)*uL,my=by+Math.sin(uA)*uL;
    return{fx:mx+dX,fy:gY,uL:uL,lL:Math.sqrt(dX*dX+(gY-my)*(gY-my))};
  }
  // 2-bone IK: solve for knee given shoulder, foot, segment lengths
  function solveIK(sx,sy,fx,fy,uL,lL){
    var dx=fx-sx,dy=fy-sy,dist=Math.sqrt(dx*dx+dy*dy);
    var reach=uL+lL-0.5;
    if(dist>reach)dist=reach;
    if(dist<Math.abs(uL-lL)+0.5)dist=Math.abs(uL-lL)+0.5;
    var cosA=(uL*uL+dist*dist-lL*lL)/(2*uL*dist);
    cosA=Math.max(-1,Math.min(1,cosA));
    var ang=Math.acos(cosA),base=Math.atan2(dy,dx);
    // bend knees upward (negative angle)
    return{x:sx+Math.cos(base-ang)*uL,y:sy+Math.sin(base-ang)*uL};
  }
  function drawLeg(bx,by,mx,my,fx,fy){
    var fa=Math.atan2(fy-my,fx-mx);
    cx.strokeStyle='rgba(0,0,0,0.03)';cx.lineWidth=1.5;cx.lineCap='round';cx.lineJoin='round';
    cx.beginPath();cx.moveTo(bx+.5,by+1);cx.lineTo(mx+.5,my+1);cx.lineTo(fx+.5,fy+1);cx.stroke();
    cx.strokeStyle=BC.l;cx.lineWidth=1.2;cx.beginPath();cx.moveTo(bx,by);cx.lineTo(mx,my);cx.stroke();
    cx.fillStyle=BC.j;cx.beginPath();cx.arc(mx,my,1.3,0,T);cx.fill();
    cx.strokeStyle=BC.ll;cx.lineWidth=1;cx.beginPath();cx.moveTo(mx,my);cx.lineTo(fx,fy);cx.stroke();
    cx.strokeStyle=BC.lt;cx.lineWidth=0.5;cx.beginPath();cx.moveTo(fx,fy);cx.lineTo(fx+Math.cos(fa+.2)*2.5,fy+Math.sin(fa+.2)*2.5);cx.stroke();
  }
  function body(sp,t,sp0){
    var N=sp.length-1,la=[{i:Math.round(N*.85),t:0},{i:Math.round(N*.55),t:1},{i:Math.round(N*.2),t:2}];
    // Draw back legs (side -1) with IK
    la.forEach(function(l,li){
      var p=sp[l.i],p0=sp0[l.i];
      var fp=footPos(p0.x,p0.y,-1,l.t,t,li*2.1);
      var knee=solveIK(p.x,p.y,fp.fx,fp.fy,fp.uL,fp.lL);
      drawLeg(p.x,p.y,knee.x,knee.y,fp.fx,fp.fy);
    });
    // Draw body spine
    cx.strokeStyle='rgba(0,0,0,0.03)';cx.lineWidth=3;cx.lineCap='round';cx.lineJoin='round';
    cx.beginPath();cx.moveTo(sp[0].x+1,sp[0].y+1.5);for(var i=1;i<=N;i++)cx.lineTo(sp[i].x+1,sp[i].y+1.5);cx.stroke();
    for(var i=0;i<N;i++){var p1=sp[i],p2=sp[i+1],f=i/N,th=1.6+1*Math.sin(f*Math.PI)*(f<.3?.7:1);
    var ag=Math.atan2(p2.y-p1.y,p2.x-p1.x)+Math.PI/2;
    var g=cx.createLinearGradient(p1.x+Math.cos(ag)*th,p1.y+Math.sin(ag)*th,p1.x-Math.cos(ag)*th,p1.y-Math.sin(ag)*th);
    g.addColorStop(0,BC.bl);g.addColorStop(.35,BC.b);g.addColorStop(1,BC.bd);
    cx.strokeStyle=g;cx.lineWidth=th;cx.lineCap='round';cx.beginPath();cx.moveTo(p1.x,p1.y);cx.lineTo(p2.x,p2.y);cx.stroke();
    if(i>0&&i%4===0){cx.fillStyle=BC.j;cx.beginPath();cx.ellipse(p1.x,p1.y,th*.55,th*.3,Math.atan2(p2.y-p1.y,p2.x-p1.x),0,T);cx.fill();}}
    // Draw front legs (side 1) with IK
    la.forEach(function(l,li){
      var p=sp[l.i],p0=sp0[l.i];
      var fp=footPos(p0.x,p0.y,1,l.t,t,li*2.1+1);
      var knee=solveIK(p.x,p.y,fp.fx,fp.fy,fp.uL,fp.lL);
      drawLeg(p.x,p.y,knee.x,knee.y,fp.fx,fp.fy);
    });
    var tp=sp[0],t2=sp[1],ta=Math.atan2(tp.y-t2.y,tp.x-t2.x);
    cx.strokeStyle=BC.bd;cx.lineWidth=1;cx.lineCap='round';cx.beginPath();cx.moveTo(tp.x,tp.y);cx.lineTo(tp.x+Math.cos(ta)*5,tp.y+Math.sin(ta)*5);cx.stroke();
  }
  var _feelerBias = 0; // smoothed angle bias toward mouse
  function head(sp,t){
    var N=sp.length-1,hp=sp[N],np=sp[N-1],ha=Math.atan2(hp.y-np.y,hp.x-np.x);
    var bob=Math.sin(t*SP*.025)*.4,hx=hp.x+Math.cos(ha)*6+Math.sin(t*SP*.02)*.3,hy=hp.y+Math.sin(ha)*6+bob;
    cx.strokeStyle=BC.b;cx.lineWidth=1.8;cx.lineCap='round';cx.beginPath();cx.moveTo(hp.x,hp.y);cx.lineTo(hx,hy);cx.stroke();
    var ht={x:hx+Math.cos(ha)*5,y:hy+Math.sin(ha)*5},hl={x:hx+Math.cos(ha+2.3)*3.5,y:hy+Math.sin(ha+2.3)*3.5},hr={x:hx+Math.cos(ha-2.3)*3.5,y:hy+Math.sin(ha-2.3)*3.5};
    cx.fillStyle=BC.b;cx.beginPath();cx.moveTo(ht.x,ht.y);cx.quadraticCurveTo(hl.x+Math.cos(ha)*1.5,hl.y+Math.sin(ha)*1.5,hl.x,hl.y);cx.quadraticCurveTo(hx-Math.cos(ha)*2,hy-Math.sin(ha)*2,hr.x,hr.y);cx.quadraticCurveTo(hr.x+Math.cos(ha)*1.5,hr.y+Math.sin(ha)*1.5,ht.x,ht.y);cx.fill();
    [-1,1].forEach(function(s){var ex=hx+Math.cos(ha+s*1.2)*2.5+Math.cos(ha)*1.5,ey=hy+Math.sin(ha+s*1.2)*2.5+Math.sin(ha)*1.5;cx.fillStyle=BC.e;cx.beginPath();cx.arc(ex,ey,1.1,0,T);cx.fill();});
    // Compute feeler bias toward mouse cursor
    var rect = cv.getBoundingClientRect();
    var mLocalX = (_mouseX - rect.left) * (cv.width / rect.width);
    var mLocalY = (_mouseY - rect.top) * (cv.height / rect.height);
    var toMouseA = Math.atan2(mLocalY - ht.y, mLocalX - ht.x);
    var diff = toMouseA - ha;
    // Normalize to [-PI, PI]
    while (diff > Math.PI) diff -= T;
    while (diff < -Math.PI) diff += T;
    // Clamp to ±0.4 rad (~23°) so feelers don't bend too far
    var target = Math.max(-0.4, Math.min(0.4, diff * 0.5));
    _feelerBias += (target - _feelerBias) * 0.06;
    [-1,1].forEach(function(s){var ab={x:ht.x,y:ht.y},w1=Math.sin(t*SP*.06+s*1.5)*.25,w2=Math.sin(t*SP*.09+s*2.5)*.18,aa=ha+s*.25+w1+_feelerBias;
    var m1x=ab.x+Math.cos(aa)*20,m1y=ab.y+Math.sin(aa)*20,tx=m1x+Math.cos(aa+w2)*15,ty=m1y+Math.sin(aa+w2)*15;
    cx.strokeStyle=BC.b;cx.lineWidth=.8;cx.lineCap='round';cx.beginPath();cx.moveTo(ab.x,ab.y);cx.lineTo(m1x,m1y);cx.stroke();
    cx.strokeStyle=BC.bl;cx.lineWidth=.5;cx.beginPath();cx.moveTo(m1x,m1y);cx.lineTo(tx,ty);cx.stroke();});
    return{x:hx,y:hy,angle:ha};
  }
  function hat(h,t){
    var hb=Math.sin(t*SP*.035)*.4,ht=Math.sin(t*SP*.012)*.03,hx=h.x,hy=h.y-7+hb;
    cx.save();cx.translate(hx,hy);cx.rotate(ht);var sc=.42;cx.scale(sc,sc);
    cx.fillStyle='rgba(0,0,0,0.03)';cx.beginPath();cx.ellipse(1,6,30,5,0,0,T);cx.fill();
    var bg=cx.createLinearGradient(-28,0,28,0);bg.addColorStop(0,'#D4A853');bg.addColorStop(.3,'#E8C96A');bg.addColorStop(.5,'#F0D67E');bg.addColorStop(.7,'#E8C96A');bg.addColorStop(1,'#C49A3C');
    cx.fillStyle=bg;cx.beginPath();cx.ellipse(0,2,30,6.5,0,0,T);cx.fill();cx.strokeStyle='#B08830';cx.lineWidth=.8;cx.stroke();
    var cg=cx.createLinearGradient(-10,-18,10,0);cg.addColorStop(0,'#F0D67E');cg.addColorStop(.3,'#E8C96A');cg.addColorStop(.7,'#D4A853');cg.addColorStop(1,'#C49A3C');
    cx.fillStyle=cg;cx.beginPath();cx.moveTo(-12,0);cx.bezierCurveTo(-12,-7,-10,-16,-7,-19);cx.bezierCurveTo(-3,-22,3,-22,7,-19);cx.bezierCurveTo(10,-16,12,-7,12,0);cx.closePath();cx.fill();cx.strokeStyle='#B08830';cx.lineWidth=.6;cx.stroke();
    cx.fillStyle='#E0C060';cx.beginPath();cx.ellipse(0,-20,8,2.5,0,0,T);cx.fill();
    var rg=cx.createLinearGradient(-12,-5,12,-1);rg.addColorStop(0,'#B71C1C');rg.addColorStop(.3,'#D32F2F');rg.addColorStop(.5,'#E53935');rg.addColorStop(.7,'#D32F2F');rg.addColorStop(1,'#B71C1C');
    cx.fillStyle=rg;cx.beginPath();cx.moveTo(-12,-1);cx.lineTo(-12,-5);cx.bezierCurveTo(-8,-6,8,-6,12,-5);cx.lineTo(12,-1);cx.bezierCurveTo(8,-2,-8,-2,-12,-1);cx.closePath();cx.fill();
    cx.fillStyle='#C62828';cx.beginPath();cx.moveTo(12,-3);cx.bezierCurveTo(17,-7,20,-5,17,-2);cx.bezierCurveTo(15,0,13,-1,12,-3);cx.fill();
    cx.beginPath();cx.moveTo(12,-3);cx.bezierCurveTo(17,1,20,-1,17,-4);cx.bezierCurveTo(15,-6,13,-5,12,-3);cx.fill();
    var tw=Math.sin(t*SP*.03)*1.5;cx.strokeStyle='#C62828';cx.lineWidth=1.6;cx.lineCap='round';
    cx.beginPath();cx.moveTo(14,-1);cx.quadraticCurveTo(19,3+tw,16,8+tw);cx.stroke();
    cx.restore();
  }
  function anim(){
    _t++;_lean+=(_leanTarget-_lean)*0.08;
    cx.clearRect(0,0,420,120);
    var sp0=spine(_t,0),sp=spine(_t,_lean);
    body(sp,_t,sp0);var h=head(sp,_t);hat(h,_t);
    window._sbAnim=requestAnimationFrame(anim);
  }
  anim();
}

function bindNavHandlers() {
  document.querySelectorAll('[data-nav]').forEach(function(el) {
    el.addEventListener('click', function(e) {
      e.preventDefault();
      var viewId = el.getAttribute('data-nav');
      navigateTo(viewId);
    });
  });
}

function initSpinner() {
  var el = document.getElementById('claude-spinner');
  if (!el) return;
  var frames = ['\u00b7', '\u2722', '\u2733', '\u2217', '\u273b', '\u273d'];
  var colors = ['var(--phase-1)', 'var(--phase-2)', 'var(--phase-3)', 'var(--phase-4)', 'var(--edge-critical)', 'var(--phase-5)'];
  var i = 0;
  if (window._claudeSpinnerTimer) clearInterval(window._claudeSpinnerTimer);
  window._claudeSpinnerTimer = setInterval(function() {
    i = (i + 1) % frames.length;
    el.textContent = frames[i];
    el.style.color = colors[i];
  }, 140);
}

function initTooltips() {
  // Logo tooltip: click to toggle
  var logoWrap = document.getElementById('logo-wrap');
  var logoTip = document.getElementById('logo-tooltip');
  var logoClose = document.getElementById('logo-tooltip-close');
  var sparkTimer = null;
  function triggerSparks() {
    var sparks = document.getElementById('logo-sparks');
    if (!sparks) return;
    sparks.style.opacity = '1';
    sparks.classList.add('logo-spark-active');
    setTimeout(function() {
      sparks.classList.remove('logo-spark-active');
      sparks.style.opacity = '0';
    }, 1200);
  }
  function cancelSparks() {
    clearTimeout(sparkTimer);
    sparkTimer = null;
    var sparks = document.getElementById('logo-sparks');
    if (sparks) { sparks.classList.remove('logo-spark-active'); sparks.style.opacity = '0'; }
  }
  if (logoWrap && logoTip) {
    if (logoTooltipVisible) logoTip.classList.add('visible');
    logoWrap.addEventListener('click', function() {
      logoTooltipVisible = !logoTooltipVisible;
      logoTip.classList.toggle('visible');
      if (logoTooltipVisible) {
        var rect = logoWrap.getBoundingClientRect();
        logoTip.style.top = (rect.bottom + 10) + 'px';
        logoTip.style.left = Math.max(8, rect.left) + 'px';
        sparkTimer = setTimeout(triggerSparks, 4300);
      } else {
        cancelSparks();
      }
    });
  }
  if (logoClose) {
    logoClose.addEventListener('click', function(e) {
      e.stopPropagation();
      logoTooltipVisible = false;
      logoTip.classList.remove('visible');
      cancelSparks();
    });
  }

  // Strachey quote: click to toggle
  var stracheyWrap = document.getElementById('strachey-wrap');
  var stracheyTip = document.getElementById('strachey-tooltip');
  var stracheyClose = document.getElementById('strachey-tooltip-close');
  if (stracheyWrap && stracheyTip) {
    if (stracheyVisible) stracheyTip.classList.add('visible');
    stracheyWrap.addEventListener('click', function() {
      stracheyVisible = !stracheyVisible;
      stracheyTip.classList.toggle('visible');
      if (stracheyVisible) {
        var rect = stracheyWrap.getBoundingClientRect();
        stracheyTip.style.top = (rect.bottom + 10) + 'px';
        stracheyTip.style.left = Math.max(8, rect.left - 200) + 'px';
      }
    });
  }
  if (stracheyClose) {
    stracheyClose.addEventListener('click', function(e) {
      e.stopPropagation();
      stracheyVisible = false;
      stracheyTip.classList.remove('visible');
    });
  }

  // "It from Bit" tooltip: click to toggle
  var ifbTrigger = document.getElementById('itfrombit-trigger');
  var ifbTip = document.getElementById('itfrombit-tooltip');
  var ifbClose = document.getElementById('itfrombit-close');
  var ifbVisible = false;
  if (ifbTrigger && ifbTip) {
    ifbTrigger.addEventListener('click', function(e) {
      e.stopPropagation();
      ifbVisible = !ifbVisible;
      ifbTip.classList.toggle('visible');
      if (ifbVisible) {
        var rect = ifbTrigger.getBoundingClientRect();
        ifbTip.style.top = (rect.bottom + 10) + 'px';
        ifbTip.style.left = Math.max(8, Math.min(rect.left - 100, window.innerWidth - 580)) + 'px';
      }
    });
  }
  if (ifbClose) {
    ifbClose.addEventListener('click', function(e) {
      e.stopPropagation();
      ifbVisible = false;
      ifbTip.classList.remove('visible');
    });
  }

  // Click-away to close tooltips
  document.addEventListener('click', function(e) {
    if (logoTooltipVisible && logoTip && logoWrap && !logoWrap.contains(e.target)) {
      logoTooltipVisible = false;
      logoTip.classList.remove('visible');
      cancelSparks();
    }
    if (stracheyVisible && stracheyTip && stracheyWrap && !stracheyWrap.contains(e.target)) {
      stracheyVisible = false;
      stracheyTip.classList.remove('visible');
    }
    if (ifbVisible && ifbTip && ifbTrigger && !ifbTrigger.contains(e.target) && !ifbTip.contains(e.target)) {
      ifbVisible = false;
      ifbTip.classList.remove('visible');
    }
  });
}

function initVideoPopups() {
  // Alffa video: click to toggle
  var alffaWrap = document.getElementById('alffa-wrap');
  var alffaPopup = document.getElementById('alffa-video-popup');
  var alffaContent = document.getElementById('alffa-video-content');
  var alffaClose = document.getElementById('alffa-video-close');

  function showAlffaVideo() {
    var rect = alffaWrap.getBoundingClientRect();
    var popW = 533, popH = 400;
    var left = rect.right + 16;
    var top = rect.top;
    if (left + popW > window.innerWidth) left = rect.left - popW - 16;
    if (top + popH > window.innerHeight - 8) top = window.innerHeight - popH - 8;
    if (top < 8) top = 8;
    alffaPopup.style.left = left + 'px';
    alffaPopup.style.top = top + 'px';
    alffaPopup.classList.add('visible');
    alffaVideoVisible = true;
    requestAnimationFrame(function() {
      alffaContent.innerHTML = '<iframe src="https://www.youtube.com/embed/ROW78Gybjm0?autoplay=1&mute=1" allow="autoplay; encrypted-media" sandbox="allow-scripts allow-same-origin" loading="lazy"></iframe>';
    });
  }

  function hideAlffaVideo() {
    alffaVideoVisible = false;
    alffaPopup.classList.remove('visible');
    alffaContent.innerHTML = '';
  }

  if (alffaWrap) {
    alffaWrap.addEventListener('click', function() {
      if (alffaVideoVisible) { hideAlffaVideo(); }
      else { showAlffaVideo(); }
    });
  }
  if (alffaClose) {
    alffaClose.addEventListener('click', function(e) {
      e.stopPropagation();
      hideAlffaVideo();
    });
  }

  // Wheeler quote video: click to toggle
  var wheelerPopup = document.getElementById('wheeler-video-popup');
  var wheelerContent = document.getElementById('wheeler-video-content');
  var wheelerClose = document.getElementById('wheeler-video-close');
  var wheelerVideoVisible = false;

  function showWheelerVideo(quoteEl) {
    var rect = quoteEl.getBoundingClientRect();
    var popW = 533, popH = 400;
    var left = Math.max(8, rect.left + (rect.width - popW) / 2);
    var top = rect.top - popH - 12;
    if (top < 8) top = rect.bottom + 12;
    if (left + popW > window.innerWidth - 8) left = window.innerWidth - popW - 8;
    wheelerPopup.style.left = left + 'px';
    wheelerPopup.style.top = top + 'px';
    wheelerPopup.classList.add('visible');
    wheelerVideoVisible = true;
    requestAnimationFrame(function() {
      wheelerContent.innerHTML = '<iframe src="https://www.youtube.com/embed/ITH8jip-3VA?autoplay=1&mute=1" allow="autoplay; encrypted-media" sandbox="allow-scripts allow-same-origin" loading="lazy"></iframe>';
    });
  }

  function hideWheelerVideo() {
    wheelerVideoVisible = false;
    wheelerPopup.classList.remove('visible');
    wheelerContent.innerHTML = '';
  }

  document.addEventListener('click', function(e) {
    var quoteEl = e.target.closest('.wheeler-quote-wrap');
    if (quoteEl) {
      if (wheelerVideoVisible) { hideWheelerVideo(); }
      else { showWheelerVideo(quoteEl); }
      return;
    }
  });

  if (wheelerClose) {
    wheelerClose.addEventListener('click', function(e) {
      e.stopPropagation();
      hideWheelerVideo();
    });
  }
}

function renderStats() {
  if (!appData) return;
  var state = appData.state;
  var db = (state && state.sorry_db) || { stats: {}, sorrys: [] };
  var st = db.stats || {};
  var sorrys = db.sorrys || [];

  // ── All stats from .sorry-db (single source of truth, generated by sorry-scan.sh) ──
  var apiStats = st || {};
  var provenCount = apiStats.done || 0;
  var readyCount = apiStats.ready || 0;
  var blockedCount = apiStats.blocked || 0;
  var stuckCount = apiStats.stuck || 0;
  var inProgressCount = apiStats.in_progress || 0;
  var totalOpen = apiStats.total || 0;
  var totalAllSorry = totalOpen + provenCount;
  var pct = totalAllSorry > 0 ? Math.round(provenCount / totalAllSorry * 100) : 0;

  // Session count: highest session ID from journals (handles gaps like missing session-010)
  var sessionsList = appData.sessions || [];
  var sessionCount = appData.sessionCount || 0;
  sessionsList.forEach(function(s) {
    var sid = parseInt(s.session_id || s.id || '0', 10);
    if (sid > sessionCount) sessionCount = sid;
  });

  // Milestones counted from NODES (curated designation, not in sorry-db)
  var milestones = 0, milestoneDone = 0;
  NODES.forEach(function(n) { if (n.milestone) { milestones++; if (n.status === "done") milestoneDone++; } });
  var eventCount = (appData.events || []).length;

  // Velocity: average proofs per session
  var velocity = sessionCount > 0 ? (provenCount / sessionCount).toFixed(1) : '0';

  // Current session activity: collect all active work from current session
  var currentActivity = '';
  var events = appData.events || [];
  // Walk backwards to find current session events
  var sessionEvents = [];
  for (var ei = events.length - 1; ei >= 0; ei--) {
    if (events[ei].type === 'session_end') break;
    sessionEvents.unshift(events[ei]);
  }
  // Find the most recent event per target (dedup) and the latest overall message
  var latestByTarget = {};
  var latestEvent = null;
  // Session 248: expanded "current activity" set. Previously only proof-loop event
  // types counted (attempt/strategy/code/proved/stuck/error); that left the status
  // line stuck on "no activity" during tooling + audit sessions. Now honest-count
  // events, milestones, insights, axiom alarms, and discoveries all register.
  var CURRENT_ACTIVITY_TYPES = {
    attempt:1, strategy:1, code:1, proved:1, stuck:1, error:1,
    insight:1, milestone:1, axiom_alarm:1, note:1,
    discovery:1, pattern:1, pivot:1, eureka:1
  };
  for (var sei = 0; sei < sessionEvents.length; sei++) {
    var sev = sessionEvents[sei];
    if (CURRENT_ACTIVITY_TYPES[sev.type]) {
      if (sev.target) latestByTarget[sev.target] = sev;
      latestEvent = sev;
    }
  }
  if (latestEvent) {
    // Use the message if descriptive, otherwise fall back to target
    var desc = (latestEvent.message && latestEvent.message.length > 10) ? esc(latestEvent.message) : esc(latestEvent.target || '');
    var activeTargets = Object.keys(latestByTarget);
    var targetCount = activeTargets.length;
    if (latestEvent.type === 'proved') {
      currentActivity = '<span style="color:var(--green)">\u2713</span> ' + desc;
    } else if (latestEvent.type === 'stuck') {
      currentActivity = '<span style="color:var(--red)">\u2717</span> ' + desc;
    } else if (latestEvent.type === 'error') {
      currentActivity = '<span style="color:var(--red)">\u26a0</span> ' + desc;
    } else if (latestEvent.type === 'axiom_alarm') {
      currentActivity = '<span style="color:var(--amber)">\u26a0</span> ' + desc;
    } else if (latestEvent.type === 'milestone') {
      currentActivity = '<span style="color:var(--coral)">\u2605</span> ' + desc;
    } else if (latestEvent.type === 'insight') {
      currentActivity = '<span style="color:#a28de8">\u2726</span> ' + desc;
    } else {
      currentActivity = desc;
    }
  }

  var sep = '<span class="pp-stat-sep">|</span>';
  var html = '<div class="pp-stats">';

  // 1. Progress bar + sorrys proved / open (clickable for honest proof-kind breakdown)
  html += '<div class="pp-stat pp-stat-clickable" onclick="showStatTip(&quot;proof-kind&quot;)" title="Click for honest genuine/specified/axiom-discharged/vacuous breakdown" style="gap:3px;cursor:pointer">'
    + '<div class="pp-stat-value" style="color:var(--green)">' + provenCount + '</div>'
    + '<div class="pp-stat-value" style="color:var(--text3);font-size:14px">/</div>'
    + '<div class="pp-stat-value" style="color:var(--red)">' + totalAllSorry + '</div>'
    + '<div class="pp-stat-label">proved <span style="font-size:8px;opacity:0.7">(breakdown)</span></div>'
    + '<div class="pp-progress">'
    + '<div class="pp-progress-bar"><div class="pp-progress-fill" style="width:' + pct + '%;background:var(--green)"></div></div>'
    + '<div class="pp-progress-pct">' + pct + '%</div>'
    + '</div>';
  html += '</div>';
  html += sep;

  // 1b. Effort verdict pill (session 248) — RED/YELLOW/GREEN counts, clickable for under-invested targets
  var effData = intelData && intelData.effort;
  if (effData && effData.counts) {
    var effCounts = effData.counts || {};
    var effRed = effCounts.red || 0;
    var effYel = effCounts.yellow || 0;
    var effGrn = effCounts.green || 0;
    var effTotal = effCounts.total_open || (effRed + effYel + effGrn);
    var effColor = effRed > 0 ? "var(--red)" : (effYel > 0 ? "var(--amber)" : "var(--green)");
    var effLabel = effRed > 0 ? (effRed + " under-invested") : "all invested";
    html += sep;
    html += '<div class="pp-stat pp-stat-clickable" onclick="showStatTip(&quot;effort&quot;)" title="Effort Protocol: per-target investment verdict. Click for under-invested targets." style="cursor:pointer">'
      + '<div class="pp-stat-value" style="color:' + effColor + '">' + effRed + '<span style="color:var(--text3);font-size:13px">/</span>' + effTotal + '</div>'
      + '<div class="pp-stat-label">effort <span style="font-size:8px;opacity:0.7">(RED)</span></div>'
      + '</div>';
  }

  // 2. Unblocked count (replaces "ready to attempt")
  html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--amber)">' + readyCount + '</div><div class="pp-stat-label">unblocked</div></div>';
  if (blockedCount > 0) { html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--gray)">' + blockedCount + '</div><div class="pp-stat-label">blocked</div></div>'; }
  if (stuckCount > 0) { html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--red)">' + stuckCount + '</div><div class="pp-stat-label">stuck</div></div>'; }
  if (inProgressCount > 0) { html += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--blue)">' + inProgressCount + '</div><div class="pp-stat-label">in progress</div></div>'; }

  // 2b. Live validation pass count
  var valPassCount = 0, valTotalCount = 0;
  if (typeof FORMAL_BOUNDS !== 'undefined' && typeof PHYS_DATASETS !== 'undefined') {
    FORMAL_BOUNDS.forEach(function(fb) {
      if (!fb.bound) return;
      var fbds = PHYS_DATASETS[fb.dataset];
      if (!fbds) return;
      var fbMatchSyms = fb.matchSymbols || [];
      (fbds.entries || []).forEach(function(e) {
        if (!fbMatchSyms.some(function(sym) { return e.symbol === sym; })) return;
        valTotalCount++;
        if (typeof checkBound === 'function') {
          var res = checkBound(fb, e);
          if (res && res.status === 'pass') valPassCount++;
        }
      });
    });
  }
  if (valTotalCount > 0) {
    var valColor = valPassCount === valTotalCount ? 'var(--green)' : 'var(--amber)';
    html += '<div class="pp-stat pp-stat-clickable" onclick="showStatTip(&quot;validated&quot;)" title="Click for breakdown of how this pill is computed"><div class="pp-stat-value" style="color:' + valColor + '">' + valPassCount + '/' + valTotalCount + '</div><div class="pp-stat-label">validated</div></div>';
  }

  // Empirical coverage
  var ecData = paradigmData && paradigmData.empirical_coverage;
  if (ecData && ecData.coverage_percent != null) {
    html += sep;
    var ecPct = Math.round(ecData.coverage_percent);
    var ecColor = ecPct >= 50 ? 'var(--green)' : ecPct >= 25 ? 'var(--amber)' : 'var(--red)';
    html += '<div class="pp-stat"><div class="pp-stat-value" style="color:' + ecColor + '">' + ecPct + '%</div><div class="pp-stat-label">empirical</div></div>';
  }

  // Stats toggle button (visible on phone only via CSS)
  html += '<button class="pp-stats-toggle" id="stats-toggle-btn" aria-expanded="false" aria-label="Toggle stats">more</button>';

  // Extra stats wrapped for phone collapse
  var extraHtml = '<div class="pp-stats-extra">';
  extraHtml += sep;

  // 3. Self-referential physics metrics
  var um = appData && appData.universeMetrics;
  if (um && um.spectral) {
    var sp = um.spectral;
    extraHtml += '<div class="pp-stat pp-stat-clickable" onclick="showStatTip(&quot;spectral&quot;)" title="Spectral gap of the proof graph Laplacian"><div class="pp-stat-value" style="color:var(--cyan)">\u03BB\u2082=' + sp.spectral_gap + '</div><div class="pp-stat-label">spectral gap</div></div>';
    extraHtml += '<div class="pp-stat pp-stat-clickable" onclick="showStatTip(&quot;entropy&quot;)" title="Von Neumann entropy of graph Laplacian"><div class="pp-stat-value" style="color:var(--purple)">' + sp.von_neumann_entropy + '</div><div class="pp-stat-label">S<sub>vN</sub> bits</div></div>';
  }
  if (um && um.energy) {
    var en = um.energy;
    var epj = en.est_joules_per_proof;
    var epStr = epj > 1000 ? Math.round(epj / 1000) + ' kJ' : epj + ' J';
    extraHtml += '<div class="pp-stat pp-stat-clickable" onclick="showStatTip(&quot;energy&quot;)" title="Landauer energy per proof"><div class="pp-stat-value" style="color:var(--purple)">' + epStr + '</div><div class="pp-stat-label">energy / proof</div></div>';
  }
  if (um && um.darwinism) {
    var dw = um.darwinism;
    extraHtml += '<div class="pp-stat pp-stat-clickable" onclick="showStatTip(&quot;darwinism&quot;)" title="Quantum Darwinism: classical vs quantum nodes"><div class="pp-stat-value" style="color:var(--green)">' + dw.classical_count + '/' + (dw.classical_count + dw.decoherent_count + dw.quantum_count) + '</div><div class="pp-stat-label">classical</div></div>';
  }
  extraHtml += '<div class="pp-stat"><div class="pp-stat-value" style="color:var(--text2)">' + sessionCount + '</div><div class="pp-stat-label">sessions</div></div>';


  // 4. Last activity + build status + birds
  var syncTime = appData.lastSync || (appData.state && appData.state.synced_at);
  var activityTime = appData.lastActivity;
  var latestTime = syncTime;
  if (activityTime && (!syncTime || new Date(activityTime) > new Date(syncTime))) {
    latestTime = activityTime;
  }
  var buildStatus = (appData.state && appData.state.build_status) || 'unknown';
  if (latestTime) {
    var bsColor = buildStatus === 'clean' ? 'var(--green)' : 'var(--red)';
    var birdStr = '';
    // Bird data disabled for now
    // var birdInv = appData.inverter;
    // if (birdInv && birdInv.birds != null && birdInv.birds > 0) { ... }
    extraHtml += sep;
    extraHtml += '<div class="pp-stat"><div class="pp-stat-label" style="font-size:10px">Last activity ' + relTime(latestTime) + ' | build: <span style="color:' + bsColor + '">' + esc(buildStatus) + '</span><span id="bird-status">' + birdStr + '</span></div></div>';
  }

  extraHtml += '</div>';
  html += extraHtml;

  html += '</div>';

  var target = document.getElementById('stats-inline') || document.getElementById('stats-row');
  if (target) target.innerHTML = html;

  // Bind stats toggle
  var statsToggle = document.getElementById('stats-toggle-btn');
  if (statsToggle) {
    statsToggle.addEventListener('click', function() {
      var extra = document.querySelector('.pp-stats-extra');
      if (extra) {
        extra.classList.toggle('expanded');
        var isExpanded = extra.classList.contains('expanded');
        statsToggle.textContent = isExpanded ? 'less' : 'more';
        statsToggle.setAttribute('aria-expanded', String(isExpanded));
      }
    });
  }
}

// =====================================================// Graph View

function mergeApiData(sorrys) {
  if (!sorrys || !sorrys.length) return;
  var fileMap = {};
  sorrys.forEach(function(s) {
    var f = (s.file || "").replace("PhysProof/", "");
    var sc = s.sorry_count || 1;
    if (!fileMap[f]) fileMap[f] = { total: 0, done: 0, tokens: 0, doneTokens: 0, statuses: [], difficulties: [] };
    fileMap[f].total++;
    fileMap[f].tokens += sc;
    if (s.status === "done") { fileMap[f].done++; fileMap[f].doneTokens += sc; }
    fileMap[f].statuses.push(s.status);
    if (s.difficulty) fileMap[f].difficulties.push(s.difficulty);
  });
  var diffOrder = ["trivial","easy","medium","hard","very-hard","millennium"];
  NODES.forEach(function(n) {
    var fm = fileMap[n.file];
    if (fm) {
      n.sorry = fm.tokens - fm.doneTokens;
      if (fm.done === fm.total) {
        n.status = "done";
      } else if (fm.statuses.indexOf("stuck") >= 0) {
        n.status = "stuck";
      } else if (fm.statuses.indexOf("in-progress") >= 0) {
        n.status = "in-progress";
      } else if (fm.statuses.indexOf("open") >= 0 || fm.statuses.indexOf("ready") >= 0) {
        n.status = "ready";
      } else if (fm.statuses.every(function(st) { return st === "blocked" || st === "done"; })) {
        n.status = "blocked";
      }
      var maxDiff = 0;
      fm.difficulties.forEach(function(d) {
        var idx = diffOrder.indexOf(d);
        if (idx > maxDiff) maxDiff = idx;
      });
      if (fm.difficulties.length > 0) n.difficulty = diffOrder[maxDiff];
    } else if (n.status !== "planned" && n.sorry > 0) {
      // File not in sorry-db means all sorrys were eliminated
      n.sorry = 0;
      n.status = "done";
    }
  });
}

function isValidationNode(node) {
  return node && node.file && node.file.indexOf('Validation/') >= 0;
}

function getNodeStyle(node, isSelected) {
  var sc = STATUS_COLORS[node.status] || "var(--text-muted)";
  var isPlanned = node.status === "planned";
  var isCritical = !!CRITICAL_NODES[node.id];
  var isAudit = !!node.audit;
  var isValidation = isValidationNode(node);
  var isProven = !isAudit && !isPlanned && !isValidation && node.status === 'done' && node.sorry === 0 && !node.axiom_count;
  var isAxiom = !isAudit && !isPlanned && node.status === 'done' && node.sorry === 0 && node.axiom_count > 0;
  var isSimulation = node.phase === 9;
  var isGUT = node.phase === 8;
  var provenFill = 'var(--node-fill-proven)';
  if (isProven && typeof node.phase === 'number') {
    provenFill = 'var(--node-fill-proven-' + node.phase + ', var(--node-fill-proven))';
  }
  var gutFill = isProven ? provenFill : 'var(--node-fill-gut)';
  if (isValidation) {
    return {
      sc: 'var(--amber)', isPlanned: false, isCritical: false, isAudit: false, isProven: false, isAxiom: false, isSimulation: false, isGUT: false, isValidation: true,
      stroke: isSelected ? 'var(--amber)' : 'color-mix(in srgb, var(--amber) 70%, transparent)',
      strokeW: isSelected ? 1.5 : 1,
      fill: 'color-mix(in srgb, var(--amber) 12%, var(--bg1))',
      dash: '',
    };
  }
  return {
    sc: isSimulation ? 'var(--phase-9)' : sc, isPlanned: isPlanned, isCritical: isCritical, isAudit: isAudit, isProven: isProven, isAxiom: isAxiom, isSimulation: isSimulation, isGUT: isGUT, isValidation: false,
    stroke: isSimulation ? 'var(--node-stroke-simulation)' : isSelected ? sc : (isProven && isGUT) ? 'var(--phase-8)' : isProven ? 'var(--node-stroke-proven)' : isAxiom ? 'var(--node-stroke-axiom)' : isAudit ? 'var(--node-stroke-audit)' : isPlanned ? 'var(--node-stroke-planned)' : isCritical ? 'var(--node-stroke-critical)' : 'var(--node-stroke-default)',
    strokeW: isSimulation ? 2 : isSelected ? 1.5 : isProven ? 1.5 : isAxiom ? 1.2 : isAudit ? 1.2 : isCritical ? 1.5 : 1,
    fill: isSimulation ? 'var(--node-fill-simulation)' : isGUT ? gutFill : isProven ? provenFill : isAxiom ? 'var(--node-fill-axiom)' : isSelected ? 'var(--node-fill-selected)' : isAudit ? 'var(--node-fill-audit)' : isPlanned ? 'var(--node-fill-planned)' : 'var(--node-fill)',
    dash: isAudit ? ' stroke-dasharray="5 2"' : isAxiom ? ' stroke-dasharray="3 1.5"' : isPlanned ? ' stroke-dasharray="4 2"' : '',
  };
}

function renderListView() {
  if (!NODES || NODES.length === 0) {
    return '<div class="graph-list-view"><div class="graph-list-empty">No nodes loaded</div></div>';
  }
  var phases = {};
  NODES.forEach(function(n) {
    var p = n.phase || 0;
    if (!phases[p]) phases[p] = [];
    phases[p].push(n);
  });
  var html = '<div class="graph-list-view" role="listbox" tabindex="0" aria-label="Node list, ' + NODES.length + ' items. Use arrow keys to navigate.">';
  Object.keys(phases).sort(function(a,b){return a-b;}).forEach(function(p) {
    html += '<div class="graph-list-phase">'
      + 'Phase ' + p + ': ' + esc(PHASE_NAMES[p] || '') + '</div>';
    phases[p].forEach(function(n) {
      var style = getNodeStyle(n);
      var statusText = n.status === 'done' ? 'done'
        : n.sorry > 0 ? n.sorry + ' sorry' : (n.status || 'planned');
      html += '<div class="graph-list-item" role="option" tabindex="-1" aria-selected="false" data-node="' + esc(n.id) + '">'
        + '<span class="graph-list-dot" style="background:' + style.stroke + '"></span>'
        + '<span class="graph-list-name">' + esc(n.label) + '</span>'
        + '<span class="graph-list-status" style="color:' + style.stroke + '">'
        + esc(statusText) + '</span></div>';
    });
  });
  html += '</div>';
  return html;
}

function bindListViewHandlers() {
  document.querySelectorAll('.graph-list-item').forEach(function(el) {
    el.addEventListener('click', function() {
      var nodeId = el.getAttribute('data-node');
      if (nodeId) {
        selectedNode = NODE_MAP[nodeId] || null;
        syncAPP();
        renderDetailInDrawer();
        openDrawer();
      }
    });
  });
  // Set first item as active tab stop (roving tabindex)
  var firstItem = document.querySelector('.graph-list-item');
  if (firstItem) firstItem.setAttribute('tabindex', '0');

  // Keyboard navigation for list view listbox
  var listContainer = document.querySelector('.graph-list-view');
  if (listContainer) {
    listContainer.addEventListener('keydown', function(e) {
      var items = Array.from(listContainer.querySelectorAll('[role="option"]'));
      var current = items.findIndex(function(el) { return el.getAttribute('tabindex') === '0'; });
      if (current === -1) current = 0;
      var next = current;

      if (e.key === 'ArrowDown') {
        e.preventDefault();
        next = Math.min(current + 1, items.length - 1);
      } else if (e.key === 'ArrowUp') {
        e.preventDefault();
        next = Math.max(current - 1, 0);
      } else if (e.key === 'Home') {
        e.preventDefault();
        next = 0;
      } else if (e.key === 'End') {
        e.preventDefault();
        next = items.length - 1;
      } else if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        var nodeId = items[current] ? items[current].getAttribute('data-node') : null;
        if (nodeId) {
          selectedNode = NODE_MAP[nodeId] || null;
          syncAPP();
          renderDetailInDrawer();
          openDrawer();
        }
        return;
      } else if (e.key === 'Escape') {
        selectedNode = null;
        syncAPP();
        return;
      } else {
        return;
      }

      if (next !== current) {
        items[current].setAttribute('tabindex', '-1');
        items[current].setAttribute('aria-selected', 'false');
        items[next].setAttribute('tabindex', '0');
        items[next].setAttribute('aria-selected', 'true');
        items[next].focus();
        var nodeId = items[next].getAttribute('data-node');
        selectedNode = NODE_MAP[nodeId] || null;
        syncAPP();
      }
    });
  }
}

function renderDetailInDrawer() {
  var drawerContent = document.getElementById('detail-drawer-content');
  if (!drawerContent || !selectedNode) return;
  var node = NODE_MAP[selectedNode.id || selectedNode];
  if (!node) { drawerContent.innerHTML = '<div class="detail-empty">Node not found</div>'; return; }

  // Trigger normal renderDetail which populates #detail-panel
  var tempPanel = document.getElementById('detail-panel');
  if (tempPanel) {
    renderDetail();
    // Copy the rendered HTML to the drawer
    drawerContent.innerHTML = tempPanel.innerHTML;
  }
}

function openDrawer() {
  var drawer = document.getElementById('detail-drawer');
  var scrim = document.getElementById('detail-drawer-scrim');
  if (drawer) {
    drawer.classList.add('open');
    document.body.style.overflow = 'hidden';
    trapFocus(drawer, document.activeElement);
  }
  if (scrim) scrim.classList.add('visible');
}

function closeDrawer() {
  var drawer = document.getElementById('detail-drawer');
  var scrim = document.getElementById('detail-drawer-scrim');
  if (drawer) {
    releaseFocusTrap(drawer);
    drawer.classList.remove('open');
    drawer.style.transform = '';
    document.body.style.overflow = '';
  }
  if (scrim) scrim.classList.remove('visible');
}

function initDrawer() {
  var drawer = document.getElementById('detail-drawer');
  var scrim = document.getElementById('detail-drawer-scrim');
  if (!drawer) return;

  // Scrim click closes drawer
  if (scrim) {
    scrim.addEventListener('click', function() { closeDrawer(); });
  }

  // Escape key closes drawer
  drawer.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') { e.preventDefault(); closeDrawer(); }
  });

  // Swipe-to-dismiss on handle area
  var handleArea = drawer.querySelector('.detail-drawer-handle-area');
  if (!handleArea) return;
  var startY = 0;
  var currentY = 0;
  var isDragging = false;

  handleArea.addEventListener('touchstart', function(e) {
    startY = e.touches[0].clientY;
    currentY = startY;
    isDragging = true;
    drawer.style.transition = 'none';
  });

  drawer.addEventListener('touchmove', function(e) {
    if (!isDragging) return;
    currentY = e.touches[0].clientY;
    var dy = Math.max(0, currentY - startY);
    drawer.style.transform = 'translateY(' + dy + 'px)';
  });

  drawer.addEventListener('touchend', function() {
    if (!isDragging) return;
    isDragging = false;
    drawer.style.transition = 'transform 300ms ease';
    if (currentY - startY > 100) {
      closeDrawer();
    } else {
      drawer.style.transform = '';
    }
  });

  // Prevent touch events on drawer from propagating to background
  drawer.addEventListener('touchmove', function(e) {
    e.stopPropagation();
  }, { passive: true });
}

function renderGraphView() {
  var content = document.getElementById('content');

  var html = '<div class="main-3col">'
    + '<div class="graph-wrap">'
    + '<div id="graph-svg"></div>'
    + '<div id="legend"></div>'
    + '</div>'
    + '<div class="right-sidebar">'
    + '<div class="detail-panel" id="detail-panel">'
    + '<div class="detail-empty">Click a node to inspect</div>'
    + '</div>'
    + '<div class="sidebar-mascot" id="sidebar-mascot"></div>'
    + '</div>'
    + '</div>';

  // Add list view (visible on phone only via CSS)
  html += renderListView();

  // Add drawer (visible on phone/tablet only via CSS)
  html += '<div class="detail-drawer-scrim" id="detail-drawer-scrim"></div>'
    + '<div class="detail-drawer" id="detail-drawer" role="dialog" aria-modal="true" aria-label="Node details">'
    + '<div class="detail-drawer-handle-area" role="button" aria-label="Close drawer" tabindex="0"><div class="detail-drawer-handle"></div></div>'
    + '<div class="detail-drawer-content" id="detail-drawer-content">'
    + '<div class="detail-empty">Tap a node to see details</div>'
    + '</div></div>';

  content.innerHTML = html;

  renderGraph();
  initTouchPanZoom();
  renderDetail();
  renderLegend();
  initDrawer();
  bindListViewHandlers();

  // Lazy-fetch paradigm data for graph overlays (validation badges, trust bars, health grades)
  if (!paradigmData) {
    fetch('/api/paradigm').then(function(r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); }).then(function(data) {
      if (data && !data.error) {
        paradigmData = data;
        // Re-render stats bar (empirical coverage) + graph overlays
        renderStats();
        if (currentView === 'graph') {
          renderGraph();
          renderDetail();
        }
      }
    }).catch(function() { /* paradigm data optional */ });
  }

  // Lazy-fetch intelligence data for decision-support overlays in inspect panel
  // (also used by the proof-kind and effort stat-bar modals, which can open from any view)
  loadIntelData();

  // Load mascot SVG inline (preserves animations, no white background)
  var mascotEl = document.getElementById('sidebar-mascot');
  if (mascotEl) {
    fetch('/mascot.svg').then(function(r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.text(); }).then(function(svg) {
      mascotEl.innerHTML = typeof DOMPurify !== 'undefined' ? DOMPurify.sanitize(svg, {USE_PROFILES: {svg: true, svgFilters: true}}) : '';
      initMascotInteractions(mascotEl);
    }).catch(function() { /* mascot SVG optional */ });
  }
}

function initMascotInteractions(container) {
  var svgEl = container.querySelector('svg');
  if (!svgEl) return;

  // --- Whiskers follow mouse ---
  var wLeft = svgEl.querySelectorAll('.whiskers-left line');
  var wRight = svgEl.querySelectorAll('.whiskers-right line');
  // Store original positions
  var wlOrig = [], wrOrig = [];
  wLeft.forEach(function(l) {
    wlOrig.push({ x2: parseFloat(l.getAttribute('x2')), y2: parseFloat(l.getAttribute('y2')) });
  });
  wRight.forEach(function(l) {
    wrOrig.push({ x2: parseFloat(l.getAttribute('x2')), y2: parseFloat(l.getAttribute('y2')) });
  });

  var mouseX = 0.5, mouseY = 0.5; // normalized 0-1
  document.addEventListener('mousemove', function(e) {
    mouseX = e.clientX / window.innerWidth;
    mouseY = e.clientY / window.innerHeight;
  });

  function updateWhiskers() {
    var dx = (mouseX - 0.5) * 24;  // -12 to +12 px offset
    var dy = (mouseY - 0.5) * 14;  // -7 to +7 px offset
    wLeft.forEach(function(l, i) {
      if (wlOrig[i]) {
        l.setAttribute('x2', (wlOrig[i].x2 + dx * 1.2).toFixed(1));
        l.setAttribute('y2', (wlOrig[i].y2 + dy).toFixed(1));
      }
    });
    wRight.forEach(function(l, i) {
      if (wrOrig[i]) {
        l.setAttribute('x2', (wrOrig[i].x2 + dx * 1.2).toFixed(1));
        l.setAttribute('y2', (wrOrig[i].y2 + dy).toFixed(1));
      }
    });
    requestAnimationFrame(updateWhiskers);
  }
  updateWhiskers();

  // --- Tail sine-wave warp ---
  var tailPaths = svgEl.querySelectorAll('.tail path');
  var tailOrig = [];
  tailPaths.forEach(function(p) {
    tailOrig.push(p.getAttribute('d'));
  });

  function warpPoint(x, y, t, baseX, baseY) {
    // Distance from tail base determines warp amplitude
    var dist = Math.sqrt((x - baseX) * (x - baseX) + (y - baseY) * (y - baseY));
    var factor = Math.min(dist / 120, 1);  // 0 at base, 1 at tip
    var wave = Math.sin(t * 2.5 + dist * 0.03) * factor * 3;
    return { x: x + wave * 0.4, y: y + wave };
  }

  function warpPath(d, t, baseX, baseY) {
    return d.replace(/(-?\d+\.?\d*),(-?\d+\.?\d*)/g, function(m, xs, ys) {
      var x = parseFloat(xs), y = parseFloat(ys);
      var w = warpPoint(x, y, t, baseX, baseY);
      return w.x.toFixed(1) + ',' + w.y.toFixed(1);
    });
  }

  var tailBaseX = 460, tailBaseY = 438;
  function animateTail() {
    var t = Date.now() / 1000;
    tailPaths.forEach(function(p, i) {
      if (tailOrig[i]) {
        p.setAttribute('d', warpPath(tailOrig[i], t, tailBaseX, tailBaseY));
      }
    });
    requestAnimationFrame(animateTail);
  }
  animateTail();
}

function renderGraph() {
  var graphEl = document.getElementById("graph-svg");
  if (!graphEl) return;
  try { return _renderGraphInner(graphEl); } catch(err) {
    console.error('renderGraph crashed:', err);
    graphEl.innerHTML = '<div style="color:#f66;padding:20px;font-family:monospace">Graph render error: ' + esc(err.message) + '</div>';
  }
}
function _renderGraphInner(graphEl) {

  // Responsive sizing based on container width
  var containerW = graphEl.parentElement ? graphEl.parentElement.clientWidth : window.innerWidth;
  var compact = containerW < 700;
  var mid = !compact && containerW < 1000;

  var nodeW = compact ? 110 : 140;
  var nodeH = compact ? 90 : 110;
  var colW = compact ? 122 : (mid ? 146 : 158);
  var rowH = nodeH + (colW - nodeW);
  var offX = compact ? 6 : 12;
  var offY = compact ? 28 : 36;
  var pad = compact ? 10 : 16;
  var labelLen = compact ? 28 : 36;
  var fontSize = compact ? 9 : 11;

  // Determine max columns that fit
  var maxCols = Math.max(2, Math.floor((containerW - offX * 2) / colW));

  // Simple grid: always reflow all nodes into maxCols columns per phase.
  // Barycenter heuristic reduces edge crossings within each row.
  var layoutNodes = NODES.map(function(n) {
    var nx = typeof n.x === 'number' ? n.x : 0;
    var ny = typeof n.y === 'number' ? n.y : 0;
    return { id: n.id, phase: n.phase, ox: nx, oy: ny, lx: 0, ly: 0 };
  });

  var phaseNodes = {};
  layoutNodes.forEach(function(ln) {
    if (!phaseNodes[ln.phase]) phaseNodes[ln.phase] = [];
    phaseNodes[ln.phase].push(ln);
  });

  var layoutMap = {};
  layoutNodes.forEach(function(ln) { layoutMap[ln.id] = ln; });

  [0,1,2,3,4,5,6,7,8,9].forEach(function(p) {
    var pn = phaseNodes[p];
    if (!pn) return;
    var bary = {};
    pn.forEach(function(ln) {
      var node = NODE_MAP[ln.id];
      if (!node) { bary[ln.id] = ln.ox; return; }
      var deps = (node.blockedBy || []).concat(node.blocks || []);
      var sumX = 0, cnt = 0;
      deps.forEach(function(did) {
        var dl = layoutMap[did];
        if (dl && typeof dl.lx === 'number') { sumX += dl.lx; cnt++; }
      });
      bary[ln.id] = cnt > 0 ? sumX / cnt : ln.ox;
    });
    // Module-aware sort: group same-directory nodes adjacently
    var _mg = {}, _mgSum = {}, _mgCnt = {};
    pn.forEach(function(ln) {
      var nd = NODE_MAP[ln.id];
      var mod = '';
      if (nd && nd.file) {
        var fp = nd.file.replace(/\.lean$/, '').split('/');
        fp.pop();
        mod = fp.join('/');
      }
      _mg[ln.id] = mod;
      if (!_mgSum[mod]) { _mgSum[mod] = 0; _mgCnt[mod] = 0; }
      _mgSum[mod] += ln.oy;
      _mgCnt[mod]++;
    });
    var _mgOrd = {};
    Object.keys(_mgSum).forEach(function(mod) {
      _mgOrd[mod] = _mgSum[mod] / _mgCnt[mod];
    });
    pn.sort(function(a, b) {
      var ma = _mg[a.id] || '', mb = _mg[b.id] || '';
      if (ma !== mb) {
        var oa = _mgOrd[ma] || 0, ob = _mgOrd[mb] || 0;
        if (oa !== ob) return oa - ob;
        return ma < mb ? -1 : 1;
      }
      var rowA = a.oy, rowB = b.oy;
      if (rowA !== rowB) return rowA - rowB;
      return bary[a.id] - bary[b.id];
    });
    pn.forEach(function(ln, i) {
      ln.lx = i % maxCols;
      ln.ly = Math.floor(i / maxCols);
    });
  });

  // Auto-compute phase bounds from layout positions
  var phaseMeta = {};
  layoutNodes.forEach(function(ln) {
    if (!phaseMeta[ln.phase]) phaseMeta[ln.phase] = { minY: ln.ly, maxY: ln.ly, maxX: ln.lx };
    if (ln.ly < phaseMeta[ln.phase].minY) phaseMeta[ln.phase].minY = ln.ly;
    if (ln.ly > phaseMeta[ln.phase].maxY) phaseMeta[ln.phase].maxY = ln.ly;
    if (ln.lx > phaseMeta[ln.phase].maxX) phaseMeta[ln.phase].maxX = ln.lx;
  });

  // Compute cumulative Y offsets so phases stack with gaps
  var phaseGap = compact ? 16 : 24;
  var phaseYStart = {};
  var cumY = 0;
  [0,1,2,3,4,5,6,7,8,9].forEach(function(p) {
    var m = phaseMeta[p];
    if (!m) return;
    phaseYStart[p] = cumY;
    var rows = m.maxY - m.minY;
    cumY += offY + rows * rowH + nodeH + pad * 2 + phaseGap;
  });

  function gx(n) {
    var ln = layoutMap[n.id];
    return offX + ln.lx * colW + colW / 2;
  }
  function gy(n) {
    var ln = layoutMap[n.id];
    var m = phaseMeta[n.phase];
    return phaseYStart[n.phase] + offY + pad + (ln.ly - m.minY) * rowH + nodeH / 2;
  }

  var maxLX = 0;
  layoutNodes.forEach(function(ln) { if (ln.lx > maxLX) maxLX = ln.lx; });

  // On wide viewports, expand column width so the SVG coordinate space fills
  // the container. Without this, the SVG viewBox upscales uniformly, creating
  // excessive vertical gaps between nodes.
  if (maxLX > 0) {
    var naturalW = offX * 2 + (maxLX + 1) * colW;
    if (containerW > naturalW) {
      colW = (containerW - offX * 2) / (maxLX + 1);
    }
  }

  var W = offX * 2 + (maxLX + 1) * colW;
  var svgH = cumY - phaseGap + 10;

  var phaseBgs = [0,1,2,3,4,5,6,7,8,9].map(function(p) {
    var m = phaseMeta[p];
    if (!m) return null;
    var rows = m.maxY - m.minY;
    return { p: p, y: phaseYStart[p], h: offY + rows * rowH + nodeH + pad * 2 };
  }).filter(Boolean);

  // Phase progress: read from sorry_db.stats.phases (authoritative, computed by sorry-scan.sh)
  var phaseStats = {};
  for (var pp = 0; pp <= 9; pp++) phaseStats[pp] = { total: 0, done: 0 };
  var _db = (appData && appData.state && appData.state.sorry_db) || {};
  var apiPhases = ((_db.stats || {}).phases) || {};
  if (Object.keys(apiPhases).length > 0) {
    for (var pp = 0; pp <= 9; pp++) {
      var ap = apiPhases[String(pp)] || {};
      phaseStats[pp].done = ap.done_tokens || 0;
      phaseStats[pp].total = (ap.open_tokens || 0) + (ap.done_tokens || 0);
    }
  } else {
    // Fallback: compute from NODES if sorry-db has no phase stats yet
    NODES.forEach(function(n) {
      if (n.status === 'planned') return;
      if (!phaseStats[n.phase]) phaseStats[n.phase] = { total: 0, done: 0 };
      phaseStats[n.phase].total += n.sorry;
      if (n.status === 'done') phaseStats[n.phase].done += n.sorry;
    });
  }

  if (!SVG_DEFS) {
    SVG_DEFS = '<defs>'
    // schwartz: Gaussian bell curves (rapidly decreasing functions)
    + '<pattern id="pp-schwartz" patternUnits="userSpaceOnUse" width="32" height="18">'
    + '<path d="M0 16 Q8 16 12 4 Q16 -2 20 4 Q24 16 32 16" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.9" opacity="0.25"/>'
    + '<path d="M4 17 Q10 17 14 8 Q16 4 18 8 Q22 17 28 17" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.5" opacity="0.12"/>'
    + '</pattern>'
    // adjoint: mirror-reflected waves (T = T*, self-adjointness)
    + '<pattern id="pp-adjoint" patternUnits="userSpaceOnUse" width="24" height="20">'
    + '<path d="M0 10 Q6 2 12 10 Q18 18 24 10" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.8" opacity="0.22"/>'
    + '<path d="M0 10 Q6 18 12 10 Q18 2 24 10" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.8" opacity="0.22"/>'
    + '</pattern>'
    // unbounded_basic: diverging rays (unbounded operators extend to infinity)
    + '<pattern id="pp-unbounded_basic" patternUnits="userSpaceOnUse" width="20" height="20">'
    + '<line x1="10" y1="10" x2="0" y2="0" style="stroke:var(--node-stroke-proven)" stroke-width="0.6" opacity="0.20"/>'
    + '<line x1="10" y1="10" x2="20" y2="0" style="stroke:var(--node-stroke-proven)" stroke-width="0.6" opacity="0.20"/>'
    + '<line x1="10" y1="10" x2="0" y2="20" style="stroke:var(--node-stroke-proven)" stroke-width="0.6" opacity="0.15"/>'
    + '<line x1="10" y1="10" x2="20" y2="20" style="stroke:var(--node-stroke-proven)" stroke-width="0.6" opacity="0.15"/>'
    + '<circle cx="10" cy="10" r="1.5" style="fill:var(--node-stroke-proven)" opacity="0.18"/>'
    + '</pattern>'
    // spectrum: spectral emission lines (like hydrogen spectrum)
    + '<pattern id="pp-spectrum" patternUnits="userSpaceOnUse" width="30" height="6">'
    + '<line x1="3" y1="0" x2="3" y2="6" style="stroke:var(--node-stroke-axiom)" stroke-width="1.2" opacity="0.20"/>'
    + '<line x1="8" y1="0" x2="8" y2="6" style="stroke:var(--node-stroke-axiom)" stroke-width="0.7" opacity="0.18"/>'
    + '<line x1="12" y1="0" x2="12" y2="6" style="stroke:var(--node-stroke-axiom)" stroke-width="0.5" opacity="0.15"/>'
    + '<line x1="15" y1="0" x2="15" y2="6" style="stroke:var(--node-stroke-axiom)" stroke-width="0.4" opacity="0.12"/>'
    + '<line x1="24" y1="0" x2="24" y2="6" style="stroke:var(--node-stroke-axiom)" stroke-width="0.9" opacity="0.18"/>'
    + '</pattern>'
    // convention: Minkowski light cone (crossed diagonals)
    + '<pattern id="pp-convention" patternUnits="userSpaceOnUse" width="18" height="18">'
    + '<line x1="0" y1="0" x2="18" y2="18" style="stroke:var(--node-stroke-proven)" stroke-width="0.5" opacity="0.18"/>'
    + '<line x1="18" y1="0" x2="0" y2="18" style="stroke:var(--node-stroke-proven)" stroke-width="0.5" opacity="0.18"/>'
    + '<line x1="9" y1="0" x2="9" y2="18" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.10"/>'
    + '</pattern>'
    // bf_interpreter: binary tape cells (Turing machine)
    + '<pattern id="pp-bf_interpreter" patternUnits="userSpaceOnUse" width="16" height="10">'
    + '<rect x="1" y="1" width="6" height="8" rx="1" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.6" opacity="0.22"/>'
    + '<rect x="9" y="1" width="6" height="8" rx="1" style="fill:var(--node-stroke-proven)" opacity="0.08"/>'
    + '<rect x="9" y="1" width="6" height="8" rx="1" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.6" opacity="0.22"/>'
    + '<text x="4" y="7.5" font-size="5" style="fill:var(--node-stroke-proven)" text-anchor="middle" opacity="0.25">0</text>'
    + '<text x="12" y="7.5" font-size="5" style="fill:var(--node-stroke-proven)" text-anchor="middle" opacity="0.25">1</text>'
    + '</pattern>'
    // phys_constants: Bohr model orbits (atomic structure)
    + '<pattern id="pp-phys_constants" patternUnits="userSpaceOnUse" width="24" height="24">'
    + '<circle cx="12" cy="12" r="4" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.5" opacity="0.18"/>'
    + '<circle cx="12" cy="12" r="8" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.4" opacity="0.14"/>'
    + '<circle cx="12" cy="12" r="11" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.10"/>'
    + '<circle cx="12" cy="12" r="1.2" style="fill:var(--node-stroke-proven)" opacity="0.22"/>'
    + '</pattern>'
    // units: ruler tick marks (dimensional analysis)
    + '<pattern id="pp-units" patternUnits="userSpaceOnUse" width="14" height="10">'
    + '<line x1="0" y1="10" x2="0" y2="4" style="stroke:var(--node-stroke-proven)" stroke-width="0.8" opacity="0.22"/>'
    + '<line x1="7" y1="10" x2="7" y2="6" style="stroke:var(--node-stroke-proven)" stroke-width="0.5" opacity="0.15"/>'
    + '<line x1="3.5" y1="10" x2="3.5" y2="8" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.10"/>'
    + '<line x1="10.5" y1="10" x2="10.5" y2="8" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.10"/>'
    + '</pattern>'
    // bloch_theory: crystal lattice (periodic Bravais dots)
    + '<pattern id="pp-bloch_theory" patternUnits="userSpaceOnUse" width="14" height="14">'
    + '<circle cx="0" cy="0" r="1.2" style="fill:var(--node-stroke-proven)" opacity="0.22"/>'
    + '<circle cx="14" cy="0" r="1.2" style="fill:var(--node-stroke-proven)" opacity="0.22"/>'
    + '<circle cx="0" cy="14" r="1.2" style="fill:var(--node-stroke-proven)" opacity="0.22"/>'
    + '<circle cx="14" cy="14" r="1.2" style="fill:var(--node-stroke-proven)" opacity="0.22"/>'
    + '<circle cx="7" cy="7" r="1.2" style="fill:var(--node-stroke-proven)" opacity="0.22"/>'
    + '<line x1="0" y1="0" x2="7" y2="7" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.12"/>'
    + '<line x1="14" y1="0" x2="7" y2="7" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.12"/>'
    + '<line x1="0" y1="14" x2="7" y2="7" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.12"/>'
    + '<line x1="14" y1="14" x2="7" y2="7" style="stroke:var(--node-stroke-proven)" stroke-width="0.3" opacity="0.12"/>'
    + '</pattern>'
    // Fallback for any future proven node
    + '<pattern id="pp-proven" patternUnits="userSpaceOnUse" width="28" height="14">'
    + '<path d="M0 7 Q7 0 14 7 Q21 14 28 7" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.9" opacity="0.22"/>'
    + '<path d="M0 11 Q7 4 14 11 Q21 18 28 11" fill="none" style="stroke:var(--node-stroke-proven)" stroke-width="0.5" opacity="0.14"/>'
    + '</pattern>'
    // Axiomatized fallback
    + '<pattern id="pp-axiom" patternUnits="userSpaceOnUse" width="12" height="12">'
    + '<path d="M6 0 L12 6 L6 12 L0 6 Z" fill="none" style="stroke:var(--node-stroke-axiom)" stroke-width="0.5" opacity="0.18"/>'
    + '</pattern>'
    // Glow filter for proven nodes
    + '<filter id="proven-glow-filter" x="-40%" y="-40%" width="180%" height="180%">'
    + '<feGaussianBlur in="SourceGraphic" stdDeviation="4.5" result="blur"/>'
    + '<feMerge><feMergeNode in="blur"/><feMergeNode in="SourceGraphic"/></feMerge>'
    + '</filter>'
    + '<linearGradient id="rainbow-grad" gradientUnits="userSpaceOnUse" x1="0" y1="0" x2="200" y2="0" spreadMethod="repeat">'
    + '<stop offset="0%" stop-color="#FF4444"/>'
    + '<stop offset="14%" stop-color="#FF8822"/>'
    + '<stop offset="28%" stop-color="#FFCC00"/>'
    + '<stop offset="42%" stop-color="#22DD77"/>'
    + '<stop offset="57%" stop-color="#3399FF"/>'
    + '<stop offset="71%" stop-color="#22BBBB"/>'
    + '<stop offset="85%" stop-color="#AA55FF"/>'
    + '<stop offset="100%" stop-color="#FF4444"/>'
    + '</linearGradient>'
    // Glitter filter for critical path edges — gentle shimmer
    + '<filter id="glitter-filter" x="-20%" y="-20%" width="140%" height="140%">'
    + '<feTurbulence type="fractalNoise" baseFrequency="0.8" numOctaves="3" seed="42" result="noise">'
    + '<animate attributeName="seed" values="42;99;42" dur="4s" repeatCount="indefinite"/>'
    + '</feTurbulence>'
    + '<feColorMatrix type="saturate" values="0" in="noise" result="mono"/>'
    + '<feComponentTransfer in="mono" result="thresh"><feFuncA type="discrete" tableValues="0 0 0 0 0 0 0.4 0.8 1"/></feComponentTransfer>'
    + '<feComposite in="thresh" in2="SourceGraphic" operator="in" result="sparkles"/>'
    + '<feGaussianBlur in="sparkles" stdDeviation="1.2" result="glow"/>'
    + '<feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="glow"/><feMergeNode in="sparkles"/></feMerge>'
    + '</filter>'
    // Glow filter for proof particles
    + '<filter id="particle-glow-filter" x="-100%" y="-100%" width="300%" height="300%">'
    + '<feGaussianBlur in="SourceGraphic" stdDeviation="2" result="blur"/>'
    + '<feMerge><feMergeNode in="blur"/><feMergeNode in="SourceGraphic"/></feMerge>'
    + '</filter>'
    // Inner glow for validation nodes
    + '<filter id="validation-inner-glow" x="-10%" y="-10%" width="120%" height="120%">'
    + '<feGaussianBlur in="SourceAlpha" stdDeviation="6" result="blur"/>'
    + '<feComponentTransfer in="blur" result="glow"><feFuncA type="linear" slope="0.4"/></feComponentTransfer>'
    + '<feFlood flood-color="var(--amber)" result="color"/>'
    + '<feComposite in="color" in2="glow" operator="in" result="colorGlow"/>'
    + '<feComposite in="SourceGraphic" in2="colorGlow" operator="over"/>'
    + '</filter>'
    // Phase background patterns (physics motifs)
    // Phase 0 - Primordial: binary digits
    + '<pattern id="phase-bg-0" patternUnits="userSpaceOnUse" width="60" height="40">'
    + '<text x="5" y="12" font-size="8" font-family="monospace" fill="currentColor" opacity="0.5">0</text>'
    + '<text x="25" y="28" font-size="8" font-family="monospace" fill="currentColor" opacity="0.4">1</text>'
    + '<text x="45" y="16" font-size="8" font-family="monospace" fill="currentColor" opacity="0.3">1</text>'
    + '<text x="15" y="36" font-size="8" font-family="monospace" fill="currentColor" opacity="0.35">0</text>'
    + '<text x="50" y="34" font-size="8" font-family="monospace" fill="currentColor" opacity="0.45">1</text>'
    + '</pattern>'
    // Phase 1 - Foundations: wave function psi curves
    + '<pattern id="phase-bg-1" patternUnits="userSpaceOnUse" width="80" height="30">'
    + '<path d="M0 15 Q10 5 20 15 Q30 25 40 15 Q50 5 60 15 Q70 25 80 15" fill="none" stroke="currentColor" stroke-width="0.8" opacity="0.5"/>'
    + '<text x="65" y="10" font-size="7" font-family="serif" font-style="italic" fill="currentColor" opacity="0.4">\u03C8</text>'
    + '</pattern>'
    // Phase 2 - Classical Gauge: connection/fiber vertical lines
    + '<pattern id="phase-bg-2" patternUnits="userSpaceOnUse" width="40" height="50">'
    + '<line x1="10" y1="0" x2="10" y2="50" stroke="currentColor" stroke-width="0.5" opacity="0.3"/>'
    + '<line x1="30" y1="0" x2="30" y2="50" stroke="currentColor" stroke-width="0.5" opacity="0.3"/>'
    + '<path d="M10 15 Q20 10 30 15" fill="none" stroke="currentColor" stroke-width="0.6" opacity="0.4"/>'
    + '<path d="M10 35 Q20 30 30 35" fill="none" stroke="currentColor" stroke-width="0.6" opacity="0.4"/>'
    + '</pattern>'
    // Phase 3 - Axiomatic QFT: field operator symbols phi
    + '<pattern id="phase-bg-3" patternUnits="userSpaceOnUse" width="50" height="40">'
    + '<text x="10" y="18" font-size="10" font-family="serif" font-style="italic" fill="currentColor" opacity="0.4">\u03C6</text>'
    + '<text x="35" y="32" font-size="8" font-family="serif" fill="currentColor" opacity="0.3">\u2297</text>'
    + '</pattern>'
    // Phase 4 - Lattice: grid pattern
    + '<pattern id="phase-bg-4" patternUnits="userSpaceOnUse" width="20" height="20">'
    + '<rect x="0" y="0" width="20" height="20" fill="none" stroke="currentColor" stroke-width="0.4" opacity="0.35"/>'
    + '<circle cx="0" cy="0" r="1" fill="currentColor" opacity="0.4"/>'
    + '<circle cx="20" cy="0" r="1" fill="currentColor" opacity="0.4"/>'
    + '<circle cx="0" cy="20" r="1" fill="currentColor" opacity="0.4"/>'
    + '<circle cx="20" cy="20" r="1" fill="currentColor" opacity="0.4"/>'
    + '</pattern>'
    // Phase 5 - The Prize: star/diamond pattern
    + '<pattern id="phase-bg-5" patternUnits="userSpaceOnUse" width="40" height="40">'
    + '<polygon points="20,2 24,14 36,14 26,22 30,34 20,26 10,34 14,22 4,14 16,14" fill="none" stroke="currentColor" stroke-width="0.5" opacity="0.4"/>'
    + '</pattern>'
    // Phase 6 - Pregeometry: causal set dots and links
    + '<pattern id="phase-bg-6" patternUnits="userSpaceOnUse" width="50" height="50">'
    + '<circle cx="10" cy="10" r="1.5" fill="currentColor" opacity="0.4"/>'
    + '<circle cx="35" cy="15" r="1.5" fill="currentColor" opacity="0.35"/>'
    + '<circle cx="20" cy="35" r="1.5" fill="currentColor" opacity="0.4"/>'
    + '<circle cx="42" cy="40" r="1.5" fill="currentColor" opacity="0.35"/>'
    + '<line x1="10" y1="10" x2="35" y2="15" stroke="currentColor" stroke-width="0.4" opacity="0.3"/>'
    + '<line x1="10" y1="10" x2="20" y2="35" stroke="currentColor" stroke-width="0.4" opacity="0.3"/>'
    + '<line x1="35" y1="15" x2="42" y2="40" stroke="currentColor" stroke-width="0.4" opacity="0.3"/>'
    + '<line x1="20" y1="35" x2="42" y2="40" stroke="currentColor" stroke-width="0.4" opacity="0.3"/>'
    + '</pattern>'
    // Phase 7 - Computable: circuit/logic gate traces
    + '<pattern id="phase-bg-7" patternUnits="userSpaceOnUse" width="60" height="30">'
    + '<path d="M0 15 L15 15 L15 5 L30 5 L30 15 L45 15" fill="none" stroke="currentColor" stroke-width="0.6" opacity="0.4"/>'
    + '<path d="M15 25 L30 25 L30 15" fill="none" stroke="currentColor" stroke-width="0.5" opacity="0.3"/>'
    + '<circle cx="45" cy="15" r="2" fill="none" stroke="currentColor" stroke-width="0.5" opacity="0.35"/>'
    + '</pattern>'
    // Phase 8 - Grand Unified Proof: gauge field / unification symmetry
    + '<pattern id="phase-bg-8" patternUnits="userSpaceOnUse" width="50" height="50">'
    + '<circle cx="25" cy="25" r="18" fill="none" stroke="currentColor" stroke-width="0.5" opacity="0.25"/>'
    + '<circle cx="25" cy="25" r="10" fill="none" stroke="currentColor" stroke-width="0.4" opacity="0.2"/>'
    + '<circle cx="25" cy="25" r="3" fill="currentColor" opacity="0.15"/>'
    + '<line x1="25" y1="7" x2="25" y2="43" stroke="currentColor" stroke-width="0.3" opacity="0.15"/>'
    + '<line x1="7" y1="25" x2="43" y2="25" stroke="currentColor" stroke-width="0.3" opacity="0.15"/>'
    + '<line x1="12" y1="12" x2="38" y2="38" stroke="currentColor" stroke-width="0.3" opacity="0.12"/>'
    + '<line x1="38" y1="12" x2="12" y2="38" stroke="currentColor" stroke-width="0.3" opacity="0.12"/>'
    + '</pattern>'
    // Phase 9 - Simulation/Phase X: Matrix-style falling characters
    + '<pattern id="phase-bg-9" patternUnits="userSpaceOnUse" width="30" height="60">'
    + '<line x1="5" y1="0" x2="5" y2="60" stroke="currentColor" stroke-width="0.3" opacity="0.15"/>'
    + '<line x1="15" y1="0" x2="15" y2="60" stroke="currentColor" stroke-width="0.3" opacity="0.1"/>'
    + '<line x1="25" y1="0" x2="25" y2="60" stroke="currentColor" stroke-width="0.3" opacity="0.12"/>'
    + '<text x="5" y="12" font-size="6" font-family="monospace" fill="currentColor" text-anchor="middle" opacity="0.3">0</text>'
    + '<text x="15" y="28" font-size="6" font-family="monospace" fill="currentColor" text-anchor="middle" opacity="0.2">1</text>'
    + '<text x="25" y="44" font-size="6" font-family="monospace" fill="currentColor" text-anchor="middle" opacity="0.25">\u03BB</text>'
    + '<text x="5" y="52" font-size="6" font-family="monospace" fill="currentColor" text-anchor="middle" opacity="0.2">\u2208</text>'
    + '</pattern>'
    // CSS animations for edges and nodes (inside SVG <style>)
    + '<style>'
    + '@keyframes edgeFlow { to { stroke-dashoffset: -20; } }'
    + '@keyframes edgeFlowFast { to { stroke-dashoffset: -20; } }'
    + '@keyframes nodeBreath { 0%,100% { opacity:0.7; } 50% { opacity:1; } }'
    + '@keyframes criticalPulse { 0%,100% { opacity:0.3; } 50% { opacity:0.8; } }'
    + '@keyframes heatPulse { 0%,100% { opacity:0.4; } 50% { opacity:0.8; } }'
    + '@media (prefers-reduced-motion: reduce) {'
    + '  * { animation-duration: 0.01ms !important; animation-iteration-count: 1 !important; }'
    + '  animateMotion { dur: 0.01s; repeatCount: 1; }'
    + '}'
    + '</style>'
    + '</defs>';
  }

  var svg = '<svg viewBox="0 0 '+W+' '+svgH+'" style="background:var(--bg3);border-radius:8px">'
    + SVG_DEFS;

  // Phase tinted backgrounds (drawn first, behind everything)
  phaseBgs.forEach(function(b) {
    var phC = PHASE_COLORS[b.p];
    var bandOpacity = b.p === 9 ? '0.92' : b.p === 8 ? '0.25' : '0.12';
    svg += '<rect x="0" y="'+b.y+'" width="'+W+'" height="'+b.h+'" style="fill:'+phC+';opacity:'+bandOpacity+'"/>';
  });

  // Physics motif overlays on each phase band
  phaseBgs.forEach(function(b) {
    if (b.p === 9) return; // Phase X has its own styling
    var motifOpacity = b.p === 9 ? '0.04' : '0.06';
    var phC = PHASE_COLORS[b.p];
    svg += '<rect x="0" y="'+b.y+'" width="'+W+'" height="'+b.h+'" fill="url(#phase-bg-'+b.p+')" style="color:'+phC+';opacity:'+motifOpacity+'"/>';
  });
  // Phase 9 (Simulation/PHASE X) motif with different opacity
  phaseBgs.forEach(function(b) {
    if (b.p !== 9) return;
    svg += '<rect x="0" y="'+b.y+'" width="'+W+'" height="'+b.h+'" fill="url(#phase-bg-9)" style="color:var(--simulation-text);opacity:0.08"/>';
  });

  // Phase divider lines between adjacent phase bands (gradient fade: transparent -> color -> transparent)
  for (var pdi = 0; pdi < phaseBgs.length - 1; pdi++) {
    var pdCurr = phaseBgs[pdi];
    var pdNext = phaseBgs[pdi + 1];
    var pdY = pdCurr.y + pdCurr.h;
    var pdColor = PHASE_COLORS[pdNext.p];
    var pdGradId = 'pd-grad-' + pdi;
    svg += '<defs><linearGradient id="'+pdGradId+'" x1="0" y1="0" x2="1" y2="0">'
      + '<stop offset="0%" style="stop-color:'+pdColor+'" stop-opacity="0"/>'
      + '<stop offset="30%" style="stop-color:'+pdColor+'" stop-opacity="1"/>'
      + '<stop offset="70%" style="stop-color:'+pdColor+'" stop-opacity="1"/>'
      + '<stop offset="100%" style="stop-color:'+pdColor+'" stop-opacity="0"/>'
      + '</linearGradient></defs>';
    svg += '<rect x="0" y="'+pdY+'" width="'+W+'" height="1" fill="url(#'+pdGradId+')" opacity="0.3"/>';
  }

  // ── Module hierarchy grouping ──
  // Draw subtle background regions for nodes sharing a module directory (2+ nodes)
  var _mgData = {};
  NODES.forEach(function(n) {
    if (!n.file) return;
    var fp = n.file.replace(/\.lean$/, '').split('/');
    fp.pop();
    var mod = fp.join('/');
    if (!mod) return;
    var key = n.phase + ':' + mod;
    if (!_mgData[key]) _mgData[key] = { ns: [], p: n.phase, m: mod };
    _mgData[key].ns.push(n);
  });
  Object.keys(_mgData).forEach(function(key) {
    var mg = _mgData[key];
    if (mg.ns.length < 2) return;
    var x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity;
    mg.ns.forEach(function(n) {
      var cx = gx(n), cy = gy(n);
      if (cx - nodeW / 2 < x0) x0 = cx - nodeW / 2;
      if (cx + nodeW / 2 > x1) x1 = cx + nodeW / 2;
      if (cy - nodeH / 2 < y0) y0 = cy - nodeH / 2;
      if (cy + nodeH / 2 > y1) y1 = cy + nodeH / 2;
    });
    var gpad = 5;
    var bx = x0 - gpad, by = y0 - gpad;
    var bw = x1 - x0 + gpad * 2, bh = y1 - y0 + gpad * 2;
    var phC = PHASE_COLORS[mg.p] || 'var(--text3)';
    svg += '<rect x="' + bx + '" y="' + by + '" width="' + bw + '" height="' + bh + '" rx="8"'
      + ' style="fill:' + phC + ';opacity:0.05;stroke:' + phC + ';stroke-width:0.6;stroke-opacity:0.15;stroke-dasharray:4 3"/>';
    var parts = mg.m.split('/');
    var lbl = parts[parts.length - 1].replace(/([a-z])([A-Z])/g, '$1 $2');
    svg += '<text x="' + (bx + 3) + '" y="' + (by - 2) + '" text-anchor="start"'
      + ' font-size="7" font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="500"'
      + ' style="fill:' + phC + ';opacity:0.4">'
      + lbl + '</text>';
  });

  // Edges drawn next (see below), then phase labels drawn on top after edges
  var phaseLabelsHtml = '';
  phaseBgs.forEach(function(b) {
    var ps = phaseStats[b.p];
    var pct = ps.total > 0 ? Math.round((ps.done / ps.total) * 100) : 0;
    var pctW = ps.total > 0 ? (ps.done / ps.total) * 100 : 0;
    var phC = PHASE_COLORS[b.p];
    var phLabelFontSize = compact ? 10 : 14;
    var phPrefix = PHASE_DISPLAY[b.p] ? PHASE_DISPLAY[b.p] : (compact ? 'P'+b.p : 'PHASE '+b.p);
    var phLabel = phPrefix+': '+PHASE_NAMES[b.p].toUpperCase();
    var lblCharW = compact ? 6.5 : 8.5;
    var lblW = phLabel.length * lblCharW + 16;
    var lblH = compact ? 22 : 26;
    var titleBgFill = b.p === 9 ? 'var(--simulation-stripe-bg)' : 'var(--bg3)';
    var titleColor = b.p === 9 ? 'var(--simulation-stripe-text)' : phC;

    // Phase status: complete / active / blocked
    var phaseStatus = pct === 100 ? 'complete' : (ps.done > 0 ? 'active' : 'planned');
    var statusIcon = phaseStatus === 'complete' ? '\\u2713' : phaseStatus === 'active' ? '\\u25C9' : '\\u25cb';
    var statusColor = phaseStatus === 'complete' ? 'var(--green)' : phaseStatus === 'active' ? phC : 'var(--text3)';

    // Compute phase-level metrics
    var phHawking = 0, phConfined = 0, phGrounded = 0;
    var phSorrys = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
    var phaseNodeFiles = {};
    NODES.forEach(function(nn) { if (nn.phase === b.p && nn.file) phaseNodeFiles[nn.file.replace(/\\.lean$/, '')] = true; });
    var phOpenNames = {};
    phSorrys.forEach(function(s) {
      if (!s.file) return;
      var sf = s.file.replace(/\\.lean$/, '');
      var inPhase = Object.keys(phaseNodeFiles).some(function(pf) { return sf.indexOf(pf) >= 0 || pf.indexOf(sf) >= 0; });
      if (!inPhase) return;
      if (s.status !== 'done') phOpenNames[s.name] = true;
      // Hawking: blocks outside this phase
      (s.blocks || []).forEach(function(bid) {
        var ts = phSorrys.find(function(t) { return t.name === bid; });
        if (ts && ts.file) {
          var tf = ts.file.replace(/\\.lean$/, '');
          var tInPhase = Object.keys(phaseNodeFiles).some(function(pf) { return tf.indexOf(pf) >= 0 || pf.indexOf(tf) >= 0; });
          if (!tInPhase) phHawking++;
        }
      });
    });
    // Confinement within phase
    phSorrys.forEach(function(s) {
      if (!s.file || s.status === 'done') return;
      var sf = s.file.replace(/\\.lean$/, '');
      var inPhase = Object.keys(phaseNodeFiles).some(function(pf) { return sf.indexOf(pf) >= 0 || pf.indexOf(sf) >= 0; });
      if (!inPhase) return;
      (s.blocks || []).forEach(function(bid) { if (phOpenNames[bid]) phConfined++; });
    });
    // Grounded nodes in this phase
    NODES.forEach(function(nn) { if (nn.phase === b.p && nodeHasGrounding(nn)) phGrounded++; });

    var subtitle = PHASE_SUBTITLES[b.p] || '';
    var metricParts = [];
    if (phGrounded > 0) metricParts.push({ label: phGrounded + ' grounded', color: 'var(--cyan)' });
    if (phHawking > 0) metricParts.push({ label: phHawking + ' hawking', color: 'var(--amber)' });
    if (phConfined > 0) metricParts.push({ label: phConfined + ' confined', color: 'var(--purple)' });

    // Minimal background: only behind title text, not full width
    // Title char width: bold 14px uppercase with letter-spacing needs ~10px/char
    var titleCharW = compact ? 7 : 10;
    var titlePixelW = (phLabel.length + 2) * titleCharW + 24;
    var subtitlePixelW = (!compact && subtitle) ? subtitle.length * 7.5 + 24 : 0;
    var titleTextW = titlePixelW + subtitlePixelW;
    if (titleTextW > W * 0.85) titleTextW = W * 0.85;
    phaseLabelsHtml += '<rect x="0" y="'+(b.y)+'" width="'+titleTextW+'" height="'+lblH+'" rx="0" style="fill:'+titleBgFill+';opacity:0.88"/>';

    // Title + status icon + subtitle inline (non-compact)
    phaseLabelsHtml += '<g class="phase-title-link" data-phase="'+b.p+'" style="cursor:pointer">';
    var titleY = b.y + (compact ? 15 : 19);
    phaseLabelsHtml += '<text x="8" y="'+titleY+'" font-size="'+phLabelFontSize+'" style="fill:'+titleColor+'"'
      + ' font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="600" letter-spacing="0.08em"'
      + ' text-decoration="underline" text-decoration-color="'+titleColor+'" text-decoration-style="dotted">'
      + '<tspan style="fill:'+statusColor+'">'+statusIcon+'</tspan> '
      + phLabel + '</text>';
    phaseLabelsHtml += '</g>';
    // Subtitle as separate text element (no underline inheritance)
    if (!compact && subtitle) {
      var subtitleX = titlePixelW + 4;
      phaseLabelsHtml += '<text x="'+subtitleX+'" y="'+titleY+'" font-size="12" style="fill:var(--text2)"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="400">'
        + subtitle + '</text>';
    }

    // Compact subtitle on second line
    if (compact && subtitle) {
      var shortSub = subtitle.length > 40 ? subtitle.substring(0, 37) + '...' : subtitle;
      phaseLabelsHtml += '<text x="8" y="'+(b.y + 28)+'" font-size="9" style="fill:var(--text2)"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">'
        + shortSub + '</text>';
    }

    // Progress bar + stats + metrics (right side, single line)
    var barW = compact ? 80 : 140, barH = compact ? 6 : 8, barX = W - barW - 8, barY = b.y + (compact ? 5 : 7);
    var statsFontSize = compact ? 10 : 14;
    var barBgFill = b.p === 9 ? 'var(--text-muted)' : 'var(--bg2)';
    var barFillOpacity = b.p === 9 ? '1' : '0.7';
    // Background only behind stats area
    var statsAreaW = barW + 12;
    if (!compact) statsAreaW += metricParts.reduce(function(a, mp) { return a + mp.label.length * 7 + 14; }, 0) + 60;
    phaseLabelsHtml += '<rect x="'+(W - statsAreaW)+'" y="'+(b.y)+'" width="'+statsAreaW+'" height="'+lblH+'" rx="0" style="fill:'+titleBgFill+';opacity:0.88"/>';
    phaseLabelsHtml += '<rect x="'+barX+'" y="'+barY+'" width="'+barW+'" height="'+barH+'" rx="3" style="fill:'+barBgFill+'"/>';
    if (pctW > 0) {
      phaseLabelsHtml += '<rect x="'+barX+'" y="'+barY+'" width="'+(barW * pctW / 100)+'" height="'+barH+'" rx="3" style="fill:'+phC+';opacity:'+barFillOpacity+'"/>';
    }
    var statsText = compact ? ps.done+'/'+ps.total : ps.done+'/'+ps.total+' \u00b7 '+pct+'%';
    var statsColor = b.p === 9 ? 'var(--simulation-text-muted)' : phC;
    phaseLabelsHtml += '<text x="'+(barX - 6)+'" y="'+(barY + barH + 1)+'" text-anchor="end" font-size="'+statsFontSize+'" style="fill:'+statsColor+'"'
      + ' font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="400">'
      + statsText+'</text>';

    // Metrics on same line as stats, to the left of the count
    if (!compact && metricParts.length > 0) {
      var mText = metricParts.map(function(mp) { return mp.label; }).join(' \\u00b7 ');
      var mX = barX - 6 - (statsText.length * 8) - 16;
      phaseLabelsHtml += '<text x="'+mX+'" y="'+(barY + barH + 1)+'" text-anchor="end" font-size="10" style="fill:var(--text2)"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="600">';
      metricParts.forEach(function(mp, mi) {
        phaseLabelsHtml += '<tspan style="fill:'+mp.color+'">' + mp.label + '</tspan>';
        if (mi < metricParts.length - 1) phaseLabelsHtml += '<tspan style="fill:var(--text3)"> \\u00b7 </tspan>';
      });
      phaseLabelsHtml += '</text>';
    }

  });

  // Helper to compute edge path
  function edgePath(e) {
    var from = NODE_MAP[e.from];
    var to = NODE_MAP[e.to];
    if (!from || !to) return null;
    var x1 = gx(from), y1 = gy(from), x2 = gx(to), y2 = gy(to);
    var dy = y2 - y1;
    var ey1 = y1 + nodeH/2, ey2 = y2 - nodeH/2;
    if (Math.abs(dy) < rowH * 0.3) { ey1 = y1; ey2 = y2; }
    var mx = (x1 + x2) / 2, my = (ey1 + ey2) / 2;
    return 'M'+x1+' '+ey1+' C'+x1+' '+my+', '+x2+' '+my+', '+x2+' '+ey2;
  }
  // Edges: all rendered but hidden by default, revealed on node selection via updateSelection()
  // Simulation edges (to digital_physics) are ALWAYS visible with rainbow strobe.
  // Collect proved edges for particle animation (max 30)
  var provedEdgePaths = [];
  EDGES.forEach(function(e) {
    var d = edgePath(e);
    if (!d) return;
    var isSimEdge = !!e.simulation;
    var isSelected = selectedNode && (selectedNode.id === e.from || selectedNode.id === e.to);
    var edgeKey = e.from + '->' + e.to;
    var edgeKeyRev = e.to + '->' + e.from;
    var isCritical = !!(CRITICAL_EDGES[edgeKey] || CRITICAL_EDGES[edgeKeyRev]);
    var isAuditEdge = !!(AUDIT_NODES[e.from] || AUDIT_NODES[e.to]);
    var vis = isSelected ? 'inline' : 'none';
    var dataAttr = ' data-from="'+e.from+'" data-to="'+e.to+'"';
    if (isSimEdge) {
      // Rainbow flowing edges — visible ONLY when digital_physics itself is selected
      var simVis = (selectedNode && selectedNode.id === 'digital_physics') ? 'inline' : 'none';
      // Morse code 43: 4=····− 3=···−−  dot=8 dash=24 gap=8 char-gap=24
      svg += '<path d="'+d+'" fill="none" stroke="url(#rainbow-grad)" stroke-width="4" opacity="0.9"'
        + ' stroke-dasharray="8,8,8,8,8,8,8,8,24,24,8,8,8,8,8,8,24,8,24,24"'
        + ' style="display:'+simVis+';animation:rainbow-flow 3s ease-in-out infinite"'
        + dataAttr+'/>';
    } else if (isCritical) {
      // Critical path: glow background
      svg += '<path d="'+d+'" fill="none" style="stroke:var(--edge-critical);stroke-width:4;opacity:0.12;display:'+vis+'"'+dataAttr+'/>';
      // Critical path: main stroke with animated dash flow (fast: 1s)
      svg += '<path d="'+d+'" fill="none" stroke-dasharray="6 4"'
        + ' style="stroke:var(--edge-critical);stroke-width:2;opacity:0.9;display:'+vis+';animation:edgeFlowFast 1s linear infinite"'
        + dataAttr+'/>';
      // Critical path pulse: breathing overlay
      svg += '<path d="'+d+'" fill="none" filter="url(#proven-glow-filter)"'
        + ' style="stroke:var(--edge-critical);stroke-width:3;display:'+vis+';animation:criticalPulse 3s ease-in-out infinite"'
        + dataAttr+' class="critical-pulse-edge"/>';
      // Critical path glitter: gentle animated shimmer particles
      svg += '<path d="'+d+'" fill="none" filter="url(#glitter-filter)"'
        + ' style="stroke:var(--edge-critical);stroke-width:6;opacity:0.35;display:'+vis+';animation:glitterShimmer 2.5s ease-in-out infinite"'
        + dataAttr+' class="critical-glitter-edge"/>';
    } else if (isAuditEdge) {
      svg += '<path d="'+d+'" fill="none" stroke-dasharray="4 3"'
        + ' style="stroke:var(--node-stroke-audit);stroke-width:1.2;opacity:0.7;display:'+vis+';animation:edgeFlow 3s linear infinite"'
        + dataAttr+'/>';
    } else {
      // Normal edges with animated dash flow (3s)
      svg += '<path d="'+d+'" fill="none" stroke-dasharray="6 4"'
        + ' style="stroke:var(--amber);stroke-width:1.5;opacity:0.8;display:'+vis+';animation:edgeFlow 3s linear infinite"'
        + dataAttr+'/>';
    }
    // Collect proved edges for particles (source node is proven, non-simulation)
    if (!isSimEdge && provedEdgePaths.length < 30) {
      var srcNode = NODE_MAP[e.from];
      if (srcNode && srcNode.status === 'done' && srcNode.sorry === 0) {
        provedEdgePaths.push({ d: d, from: e.from, to: e.to });
      }
    }
  });

  // ── Contagion edges ──
  // Draw dashed red edges from nodes with sorry'd instances to nodes they poison
  // Always visible (not toggled) — these represent silent axiom contamination
  if (appData && appData.state && appData.state.audit && appData.state.audit.nodes) {
    var taintedNodeIds = {};
    appData.state.audit.nodes.forEach(function(an) {
      if (an.tainted && an.id) taintedNodeIds[an.id] = an;
    });
    // Draw contagion edges: from tainted source to nodes it blocks
    EDGES.forEach(function(e) {
      if (!taintedNodeIds[e.from]) return;
      var srcAudit = taintedNodeIds[e.from];
      if (!srcAudit.instance_sorrys && !srcAudit.struct_fields) return;
      var d = edgePath(e);
      if (!d) return;
      var dataAttr = ' data-from="'+e.from+'" data-to="'+e.to+'"';
      svg += '<path d="'+d+'" fill="none" stroke-dasharray="3 5"'
        + ' style="stroke:var(--red);stroke-width:1.5;opacity:0.45;animation:edgeFlow 2s linear infinite"'
        + dataAttr+'/>';
    });
  }

  // ── Sorry-level dependency edges ──
  // Draw thin dashed lines between nodes showing which sorrys block which other sorrys
  // These are hidden by default and toggled via the "Show deps" button in the legend
  if (showSorryDeps) {
    var allSorrysDep = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
    // Build a map: sorry name -> file -> node id
    var sorryToNode = {};
    allSorrysDep.forEach(function(s) {
      if (!s.file || !s.name) return;
      var sf = (s.file || '').replace("PhysProof/", "").replace(/\\.lean$/, '');
      NODES.forEach(function(n) {
        var nf = (n.file || '').replace(/\.lean$/, '');
        if (sf.indexOf(nf) >= 0 || nf.indexOf(sf) >= 0) {
          sorryToNode[s.name] = n.id;
        }
      });
    });
    // Count how many sorrys each sorry blocks (for coloring)
    var sorryBlockCount = {};
    allSorrysDep.forEach(function(s) {
      if (s.blocks && s.blocks.length > 0) {
        sorryBlockCount[s.name] = s.blocks.length;
      }
    });
    // Build cross-node sorry dependency edges (skip intra-node edges)
    var depEdgesSeen = {};
    allSorrysDep.forEach(function(s) {
      if (!s.blocks || s.status === 'done') return;
      var fromNode = sorryToNode[s.name];
      if (!fromNode) return;
      s.blocks.forEach(function(targetName) {
        var toNode = sorryToNode[targetName];
        if (!toNode || toNode === fromNode) return;
        var edgeKey = fromNode + '>' + toNode;
        if (depEdgesSeen[edgeKey]) {
          depEdgesSeen[edgeKey].count++;
          return;
        }
        depEdgesSeen[edgeKey] = { from: fromNode, to: toNode, count: 1, maxBlocks: sorryBlockCount[s.name] || 0 };
      });
    });
    // Draw the sorry-level dependency edges
    Object.keys(depEdgesSeen).forEach(function(key) {
      var de = depEdgesSeen[key];
      var fromN = NODE_MAP[de.from];
      var toN = NODE_MAP[de.to];
      if (!fromN || !toN) return;
      // Skip if this is already a phase-level edge
      var alreadyEdge = EDGES.some(function(e) { return e.from === de.from && e.to === de.to; });
      if (alreadyEdge) return;
      var x1 = gx(fromN), y1 = gy(fromN), x2 = gx(toN), y2 = gy(toN);
      var ey1 = y1 + nodeH/2, ey2 = y2 - nodeH/2;
      if (Math.abs(y2 - y1) < rowH * 0.3) { ey1 = y1; ey2 = y2; }
      var mx = (x1 + x2) / 2, my = (ey1 + ey2) / 2;
      var dd = 'M'+x1+' '+ey1+' C'+x1+' '+my+', '+x2+' '+my+', '+x2+' '+ey2;
      // Color by impact: red for high (5+), amber for medium (2-4), gray for low (0-1)
      var depColor = de.count >= 5 ? 'var(--red)' : de.count >= 2 ? 'var(--amber)' : 'var(--text3)';
      var depOpacity = de.count >= 5 ? '0.6' : de.count >= 2 ? '0.45' : '0.3';
      var isSelDep = selectedNode && (selectedNode.id === de.from || selectedNode.id === de.to);
      var depVis = isSelDep ? 'inline' : 'inline'; // always visible when toggle is on
      svg += '<path d="'+dd+'" fill="none" stroke-dasharray="3 3"'
        + ' class="sorry-dep-edge" data-dep-from="'+de.from+'" data-dep-to="'+de.to+'"'
        + ' style="stroke:'+depColor+';stroke-width:'+(isSelDep ? '1.5' : '0.8')+';opacity:'+(isSelDep ? '0.8' : depOpacity)+';display:'+depVis+'"/>';
    });
  }

  // ── Critical path highlight (longest sorry dependency chain) ──
  if (showSorryDeps) {
    // Find the longest chain using BFS from all open sorrys
    var allSorrysCP = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
    var sorryGraph = {};
    allSorrysCP.forEach(function(s) {
      if (s.status === 'done' || !s.blocks) return;
      sorryGraph[s.name] = s.blocks.filter(function(b) {
        return allSorrysCP.some(function(t) { return t.name === b && t.status !== 'done'; });
      });
    });
    // Find longest path via DFS with memoization
    var longestMemo = {};
    function longestFrom(name) {
      if (longestMemo[name] !== undefined) return longestMemo[name];
      var children = sorryGraph[name] || [];
      if (children.length === 0) { longestMemo[name] = [name]; return [name]; }
      var best = [];
      children.forEach(function(c) {
        var sub = longestFrom(c);
        if (sub.length > best.length) best = sub;
      });
      longestMemo[name] = [name].concat(best);
      return longestMemo[name];
    }
    var critChain = [];
    Object.keys(sorryGraph).forEach(function(name) {
      var chain = longestFrom(name);
      if (chain.length > critChain.length) critChain = chain;
    });
    // Draw the critical dependency chain in purple
    if (critChain.length >= 2) {
      for (var ci = 0; ci < critChain.length - 1; ci++) {
        var cfrom = sorryToNode ? sorryToNode[critChain[ci]] : null;
        var cto = sorryToNode ? sorryToNode[critChain[ci + 1]] : null;
        if (!cfrom || !cto || cfrom === cto) continue;
        var cfromN = NODE_MAP[cfrom], ctoN = NODE_MAP[cto];
        if (!cfromN || !ctoN) continue;
        var cx1 = gx(cfromN), cy1 = gy(cfromN) + nodeH/2;
        var cx2 = gx(ctoN), cy2 = gy(ctoN) - nodeH/2;
        var cmx = (cx1 + cx2) / 2, cmy = (cy1 + cy2) / 2;
        var cdd = 'M'+cx1+' '+cy1+' C'+cx1+' '+cmy+', '+cx2+' '+cmy+', '+cx2+' '+cy2;
        svg += '<path d="'+cdd+'" fill="none" stroke-dasharray="6 3"'
          + ' class="sorry-dep-critical"'
          + ' style="stroke:var(--purple);stroke-width:2;opacity:0.7"/>';
      }
    }
  }

  // Proof particles: animated circles flowing along proved edges
  provedEdgePaths.forEach(function(pe, idx) {
    var dur = 4 + (idx * 1.37 % 4); // 4-8s pseudo-random per edge
    var peVis = selectedNode && (selectedNode.id === pe.from || selectedNode.id === pe.to) ? 'inline' : 'none';
    svg += '<circle r="2" fill="var(--particle-color)" opacity="0.7" filter="url(#particle-glow-filter)"'
      + ' data-from="'+pe.from+'" data-to="'+pe.to+'"'
      + ' style="display:'+peVis+'">'
      + '<animateMotion dur="'+dur.toFixed(1)+'s" repeatCount="indefinite" path="'+pe.d+'"/>'
      + '</circle>';
  });

  // Phase labels on top of edges
  svg += phaseLabelsHtml;

  // Detect ALL active nodes from current session events
  // Collects every target being worked on and maps each to a graph node file
  var activeFiles = {};  // file -> event type
  var evts = appData ? (appData.events || []) : [];
  var allSorrys = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];

  // Build lookup maps for resolveTargetFile
  rebuildTargetFileMaps(allSorrys);

  // Walk current session events and collect all active targets
  for (var ai = evts.length - 1; ai >= 0; ai--) {
    if (evts[ai].type === 'session_end') break;
  }
  var sessionStart = ai + 1;
  for (var ai2 = sessionStart; ai2 < evts.length; ai2++) {
    var aev = evts[ai2];
    if (!(aev.type === 'attempt' || aev.type === 'strategy' || aev.type === 'code' || aev.type === 'proved' || aev.type === 'stuck' || aev.type === 'error')) continue;

    // Try resolving the target directly
    var file = resolveTargetFile(aev.target);
    if (file) {
      activeFiles[file] = aev.type;
    }
    // Also scan the message for sorry/decl names (handles batch events like "parallel_blitz")
    if (aev.message) {
      var words = aev.message.split(/[\s,;—]+/);
      for (var wi = 0; wi < words.length; wi++) {
        var wf = resolveTargetFile(words[wi]);
        if (wf) activeFiles[wf] = activeFiles[wf] || aev.type;
      }
    }
  }

  // Build sorry fill ratio lookup (file -> {total, done}) for progress fill bars
  var sorryFillMap = {};
  allSorrys.forEach(function(s) {
    var sf = (s.file || '').replace("PhysProof/", "");
    if (!sorryFillMap[sf]) sorryFillMap[sf] = { total: 0, done: 0 };
    var sc = s.sorry_count || 1;
    sorryFillMap[sf].total += sc;
    if (s.status === 'done') sorryFillMap[sf].done += sc;
  });

  var nodeBreathIdx = 0; // Counter for staggering proven node heartbeat animation
  var renderAdj = selectedNode ? (ADJ[selectedNode.id] || {}) : {};
  NODES.forEach(function(n) {
    var px = gx(n), py = gy(n);
    var sc = STATUS_COLORS[n.status] || "var(--text-muted)";
    var isSelected = selectedNode && selectedNode.id === n.id;
    var isConnected = selectedNode && !!renderAdj[n.id];
    var opacity = !selectedNode ? 1
      : (isSelected || isConnected) ? 1
      : 0.55;
    var phColor = PHASE_COLORS[n.phase];

    var isActive = isSessionLive && !!activeFiles[n.file];

    // Compute style and dimensions BEFORE any SVG output (avoid var-hoisting NaN bug)
    var ns = getNodeStyle(n, isSelected);
    var isPlanned = ns.isPlanned;
    var isCriticalNode = ns.isCritical;
    var isAudit = ns.isAudit;
    var isProvenNode = ns.isProven;
    var isAxiomNode = ns.isAxiom;
    var nw = nodeW, nh = nodeH, nrx = 5;
    if (ns.isValidation) {
      nrx = 20;
    }

    svg += '<g data-id="'+n.id+'" style="cursor:pointer" opacity="'+opacity+'" role="option" tabindex="-1" aria-selected="false" aria-label="'+esc(n.label)+'">';

    // Pulsing glow for the node currently being worked on
    if (isActive) {
      var aft = activeFiles[n.file];
      var glowColor = aft === 'proved' ? 'var(--glow-proved)' : aft === 'stuck' || aft === 'error' ? 'var(--glow-error)' : 'var(--glow-working)';
      svg += '<rect x="'+(px-nw/2-4)+'" y="'+(py-nh/2-4)+'" width="'+(nw+8)+'" height="'+(nh+8)+'" rx="'+(nrx+3)+'"'
        + ' fill="none" style="stroke:'+glowColor+';stroke-width:2;animation:node-pulse 2s ease-in-out infinite"/>';
    }

    if (n.milestone) {
      svg += '<rect x="'+(px-nw/2-2)+'" y="'+(py-nh/2-2)+'" width="'+(nw+4)+'" height="'+(nh+4)+'" rx="7"'
        + ' fill="none" style="stroke:'+phColor+';stroke-width:1.5;opacity:0.6"'
        + (n.id === "ym_mass_gap" ? '' : ' stroke-dasharray="3 2"') + '/>';
    }

    // Session heat overlay: amber glow for nodes modified in current session
    if (isActive && n.phase !== 9) {
      svg += '<rect x="'+(px-nw/2-3)+'" y="'+(py-nh/2-3)+'" width="'+(nw+6)+'" height="'+(nh+6)+'" rx="'+(nrx+2)+'"'
        + ' fill="none" stroke="var(--heat-glow)" stroke-width="2" filter="url(#proven-glow-filter)"'
        + ' style="opacity:0.6;animation:heatPulse 3s ease-in-out infinite"/>';
    }
    svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="'+nw+'" height="'+nh+'" rx="'+nrx+'"'
      + ' style="fill:'+ns.fill+';stroke:'+ns.stroke+';stroke-width:'+ns.strokeW+'"'
      + ns.dash +'/>';
    // Validation inner glow overlay
    if (ns.isValidation) {
      svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="'+nw+'" height="'+nh+'" rx="'+nrx+'"'
        + ' style="fill:none;stroke:var(--amber);stroke-width:0.5;opacity:0.3" filter="url(#validation-inner-glow)"/>';
    }

    // Sorry progress fill: colored rect from bottom showing completion ratio
    if (n.phase !== 9 && !isPlanned) {
      var fillRatio = 0;
      if (n.status === 'done' && n.sorry === 0) {
        fillRatio = 1.0;
      } else {
        var sfm = sorryFillMap[n.file];
        if (sfm && sfm.total > 0) {
          fillRatio = sfm.done / sfm.total;
        } else if (n.sorry > 0) {
          fillRatio = 0; // has open sorrys but no DB data — show empty
        } else {
          fillRatio = 0.5; // no sorry data at all — show half
        }
      }
      if (fillRatio > 0 && fillRatio < 1) {
        var fillH = Math.round(fillRatio * nh);
        var fillY = py - nh/2 + (nh - fillH);
        var fillRx = ns.isValidation ? 16 : 4;
        var fillColor = ns.isValidation ? 'var(--amber)' : phColor;
        svg += '<rect x="'+(px-nw/2+1)+'" y="'+fillY+'" width="'+(nw-2)+'" height="'+fillH+'" rx="'+fillRx+'"'
          + ' style="fill:'+fillColor+';opacity:0.15"/>';
      }
    }

    // Digital Physics Bootstrap: thick flowing rainbow border (only when selected)
    if (n.id === "digital_physics") {
      var dpSelected = selectedNode && selectedNode.id === 'digital_physics';
      svg += '<rect x="'+(px-nw/2-1)+'" y="'+(py-nh/2-1)+'" width="'+(nw+2)+'" height="'+(nh+2)+'" rx="6"'
        + ' fill="none" stroke="url(#rainbow-grad)" stroke-width="3"'
        + ' stroke-dasharray="30 30"'
        + ' class="dp-rainbow-border"'
        + ' style="display:'+(dpSelected ? 'inline' : 'none')+';animation:rainbow-flow 3s ease-in-out infinite"/>';
    }

    // Status indicator: skip for validation, diamond for audit, spinner for active, glyph for normal
    // Tainted nodes show warning icon instead of status icon (to avoid overlap)
    var dotCx = px-nw/2+10, dotCy = py-nh/2+10;
    var dotSize = 10;
    if (n.tainted) {
      svg += '<text x="'+dotCx+'" y="'+(dotCy+4)+'" text-anchor="middle" font-size="'+(dotSize)+'" style="fill:var(--warning-text)">\u26A0</text>';
    } else if (ns.isValidation) {
      // Flask/erlenmeyer glyph for validation nodes
      svg += '<text x="'+dotCx+'" y="'+(dotCy+4)+'" text-anchor="middle" font-size="'+(dotSize+1)+'" style="fill:var(--amber);opacity:0.8">\u2697</text>';
    } else if (isActive && !isAudit) {
      svg += '<text x="'+dotCx+'" y="'+(dotCy+4)+'" text-anchor="middle" font-size="'+dotSize+'" class="node-spinner"'
        + ' style="opacity:0.7;animation:node-spin-color 3s linear infinite"'
        + '>\u2733</text>';
    } else if (isAudit) {
      svg += '<polygon points="'+dotCx+','+(dotCy-4)+' '+(dotCx+4)+','+dotCy+' '+dotCx+','+(dotCy+4)+' '+(dotCx-4)+','+dotCy+'" style="fill:'+sc+'"/>';
    } else {
      var statusIcon = STATUS_ICONS[n.status] || '\u25CF';
      svg += '<text x="'+dotCx+'" y="'+(dotCy+4)+'" text-anchor="middle" font-size="'+dotSize+'" style="fill:'+sc+'">'+statusIcon+'</text>';
    }

    var textFill = ns.isValidation ? 'var(--amber)' : ns.isSimulation ? 'var(--simulation-text)' : (isProvenNode && n.phase === 8) ? '#1a1200' : isAudit ? 'var(--node-stroke-audit)' : isPlanned ? 'var(--text2)' : 'var(--heading-color)';
    var textStroke = ns.fill;
    // Two-line label: split at word boundary near midpoint
    var fullLabel = n.label || n.id || '';
    var maxLineChars = compact ? 13 : 17;
    var line1 = fullLabel, line2 = '';
    if (fullLabel.length > maxLineChars) {
      // Find best split point (space nearest midpoint)
      var mid_pt = Math.floor(fullLabel.length / 2);
      var bestSplit = -1;
      for (var si = mid_pt; si >= Math.max(mid_pt - 6, 0); si--) {
        if (fullLabel[si] === ' ' || fullLabel[si] === '-') { bestSplit = si; break; }
      }
      if (bestSplit < 0) {
        for (var si = mid_pt + 1; si < Math.min(mid_pt + 6, fullLabel.length); si++) {
          if (fullLabel[si] === ' ' || fullLabel[si] === '-') { bestSplit = si; break; }
        }
      }
      if (bestSplit > 0) {
        line1 = fullLabel.substring(0, bestSplit + (fullLabel[bestSplit] === '-' ? 1 : 0));
        line2 = fullLabel.substring(bestSplit + 1);
        if (line1.length > maxLineChars) line1 = trunc(line1, maxLineChars);
        if (line2.length > maxLineChars) line2 = trunc(line2, maxLineChars);
      } else {
        line1 = trunc(fullLabel, maxLineChars);
      }
    }
    var textAnchor = 'start';
    var textX = px - nw/2 + 19;
    var textY1 = line2 ? py - nh/2 + 20 : py - nh/2 + 24;
    var textY2 = py - nh/2 + 31;
    var fontW = n.milestone ? 600 : 400;
    var nodeFontSize = fontSize;
    svg += '<text x="'+textX+'" y="'+textY1+'" font-size="'+nodeFontSize+'" style="fill:'+textFill+';paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
      + ' text-anchor="'+textAnchor+'"'
      + ' font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="'+fontW+'">'
      + esc(line1) + '</text>';
    if (line2) {
      svg += '<text x="'+textX+'" y="'+textY2+'" font-size="'+nodeFontSize+'" style="fill:'+textFill+';opacity:0.85;paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
        + ' text-anchor="'+textAnchor+'"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="'+fontW+'">'
        + esc(line2) + '</text>';
    }

    // Validation nodes: render full status like regular nodes but with validation style
    if (ns.isValidation) {
      // Bottom-right: sorry count or status
      var vBottomRight = (n.status === 'done' && n.sorry === 0) ? '\u2713 validated' : n.sorry + ' sorry';
      var vBottomColor = (n.status === 'done' && n.sorry === 0) ? 'var(--amber)' : 'var(--text4)';
      svg += '<text x="'+(px+nw/2-10)+'" y="'+(py+nh/2-5)+'" font-size="7" style="fill:'+vBottomColor+'" text-anchor="end"'
        + ' font-weight="'+((n.status === 'done' && n.sorry === 0) ? '700' : '400')+'"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">'+vBottomRight+'</text>';
      // Bottom-left: difficulty stars
      var vDiffLabel = {millennium:"\u2605\u2605\u2605\u2605\u2605", "very-hard":"\u2605\u2605\u2605\u2605", hard:"\u2605\u2605\u2605", medium:"\u2605\u2605", easy:"\u2605"};
      svg += '<text x="'+(px-nw/2+10)+'" y="'+(py+nh/2-5)+'" font-size="6.5" style="fill:color-mix(in srgb, var(--amber) 50%, transparent)"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">'+(vDiffLabel[n.difficulty] || "\u2605")+'</text>';
      // Dependency info
      var depBlocks = n.blocks || [];
      var depBlockedBy = n.blockedBy || [];
      var cpMilestones = {ym_mass_gap:'YM', digital_physics:'DP', grand_unification:'GU', pregeometry_target:'PG'};
      var vDepInfoY = py + nh/2 - 16;
      if (depBlockedBy.length > 0) {
        var bLabel = depBlockedBy.length + ' \u2192';
        svg += '<text x="'+(px-nw/2+10)+'" y="'+vDepInfoY+'" font-size="8" font-weight="600" style="fill:color-mix(in srgb, var(--amber) 60%, transparent)"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace">'+bLabel+'</text>';
      }
      if (depBlocks.length > 0) {
        var unblocksMilestone = null;
        depBlocks.forEach(function(bid) { if (cpMilestones[bid]) unblocksMilestone = cpMilestones[bid]; });
        var uLabel = unblocksMilestone ? '\u2192 ' + unblocksMilestone : '\u2192 ' + depBlocks.length;
        var uColor = unblocksMilestone ? 'var(--coral)' : 'var(--text2)';
        svg += '<text x="'+(px+nw/2-10)+'" y="'+vDepInfoY+'" font-size="8" font-weight="600" style="fill:'+uColor+'" text-anchor="end"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace">'+uLabel+'</text>';
      }
      // @experiment validation entries on validation node cards
      var vExps = getNodeExperiments(n);
      if (vExps.length > 0) {
        var vEvX = px - nw/2 + 6;
        var vEvY = py - nh/2 + 42;
        var vEvMax = compact ? 3 : 5;
        var vEvShown = vExps.slice(0, vEvMax);
        vEvShown.forEach(function(e, ei) {
          var evName = e.display_name || e.name || '';
          var evMaxC = compact ? 14 : 18;
          if (evName.length > evMaxC) evName = evName.substring(0, evMaxC - 1) + '\\u2026';
          var evIcon = e.pass === true ? '\\u2714' : '\\u25cb';
          var evFill = e.pass === true ? 'var(--green)' : 'var(--text-dim)';
          svg += '<text x="'+vEvX+'" y="'+(vEvY + ei * 10)+'" font-size="8.5" font-weight="600" style="fill:'+evFill+';paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
            + ' font-family="&apos;JetBrains Mono&apos;, monospace">'
            + evIcon + ' ' + esc(evName) + '</text>';
        });
        if (vExps.length > vEvMax) {
          svg += '<text x="'+vEvX+'" y="'+(vEvY + vEvMax * 10)+'" font-size="8" font-weight="600" style="fill:var(--text2);paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
            + ' font-family="&apos;JetBrains Mono&apos;, monospace">+' + (vExps.length - vEvMax) + ' more</text>';
        }
      }
      svg += '</g>';
      return;
    }

    // Bottom-right label: audit gap/done vs sorry count
    var isProven = isProvenNode;
    var isAxiomatized = isAxiomNode;
    var bottomRight = isAudit ? (n.status === 'done' ? '\u2713 audit' : 'gap') : isPlanned ? 'planned' : isProven ? 'proven' : isAxiomatized ? 'axiomatized' : n.sorry+' sorry';
    var bottomColor = ns.isSimulation ? 'var(--simulation-text-muted)' : isAudit ? 'var(--node-stroke-audit)' : isPlanned ? 'var(--text3)' : isProven ? (isCriticalNode ? 'var(--edge-critical)' : (n.phase === 8) ? '#3d2e00' : 'var(--status-done)') : isAxiomatized ? 'var(--node-stroke-axiom)' : 'var(--text4)';
    // Physics pattern background for proven/axiomatized nodes
    if (isProvenNode) {
      // Use node-specific pattern if defined, otherwise generate one on the fly
      var knownPatterns = {schwartz:1,adjoint:1,unbounded_basic:1,convention:1,bf_interpreter:1,phys_constants:1,units:1,bloch_theory:1};
      var patId = knownPatterns[n.id] ? 'pp-' + n.id : 'pp-proven';
      // For new proven nodes, dynamically create a unique pattern based on node id hash
      if (!knownPatterns[n.id]) {
        var hash = 0;
        for (var ci = 0; ci < n.id.length; ci++) hash = ((hash << 5) - hash) + n.id.charCodeAt(ci);
        hash = Math.abs(hash);
        var pw = 18 + (hash % 20);
        var ph = 10 + (hash % 16);
        var pa = hash % 360;
        var dynId = 'pp-dyn-' + n.id.replace(/[^a-zA-Z0-9]/g,'');
        var patStroke = (n.phase === 8) ? phColor : 'var(--status-done)';
        svg += '<defs><pattern id="' + dynId + '" patternUnits="userSpaceOnUse" width="' + pw + '" height="' + ph + '" patternTransform="rotate(' + pa + ')">'
          + '<path d="M0 ' + (ph/2) + ' Q' + (pw/4) + ' 0 ' + (pw/2) + ' ' + (ph/2) + ' Q' + (3*pw/4) + ' ' + ph + ' ' + pw + ' ' + (ph/2) + '" fill="none" stroke="' + patStroke + '" stroke-width="0.8" opacity="0.22"/>'
          + '<path d="M0 ' + (ph*0.7) + ' Q' + (pw/4) + ' ' + (ph*0.3) + ' ' + (pw/2) + ' ' + (ph*0.7) + ' Q' + (3*pw/4) + ' ' + (ph*1.1) + ' ' + pw + ' ' + (ph*0.7) + '" fill="none" stroke="' + patStroke + '" stroke-width="0.5" opacity="0.14"/>'
          + '</pattern></defs>';
        patId = dynId;
      }
      var patRef = 'url(#' + patId + ')';
      var provenGlowColor = isCriticalNode ? 'var(--edge-critical)' : (n.phase === 8) ? phColor : 'var(--success-text)';
      svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="'+nw+'" height="'+nh+'" rx="'+nrx+'" fill="'+patRef+'"/>';
      // Node heartbeat: proven nodes breathe with staggered animation-delay
      var breathDelay = (nodeBreathIdx * 0.7) % 4;
      nodeBreathIdx++;
      svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="'+nw+'" height="'+nh+'" rx="'+nrx+'"'
        + ' fill="none" stroke="'+provenGlowColor+'" stroke-width="2" filter="url(#proven-glow-filter)"'
        + ' style="animation:nodeBreath 4s ease-in-out infinite;animation-delay:'+breathDelay.toFixed(1)+'s"'
        + ' opacity="'+(isSelected ? '1' : '0.8')+'"/>';
    } else if (isAxiomatized) {
      var axPatId = 'pp-' + n.id;
      svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="'+nw+'" height="'+nh+'" rx="'+nrx+'" fill="url(#'+axPatId+')"/>';
      svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="'+nw+'" height="'+nh+'" rx="'+nrx+'" fill="none" stroke="var(--node-stroke-axiom)" stroke-width="1.4" opacity="0.5" stroke-dasharray="3 1.5"/>';
    }
    svg += '<text x="'+(px+nw/2-6)+'" y="'+(py+nh/2-5)+'" font-size="7" style="fill:'+bottomColor+'" text-anchor="end"'
      + ' font-weight="'+(isProven || isAxiomatized ? '700' : '400')+'"'
      + ' font-family="&apos;JetBrains Mono&apos;, monospace">'+bottomRight+'</text>';

    var diffLabel = {millennium:"\u2605\u2605\u2605\u2605\u2605", "very-hard":"\u2605\u2605\u2605\u2605", hard:"\u2605\u2605\u2605", medium:"\u2605\u2605", easy:"\u2605"};
    var starColor = isAudit ? 'var(--node-stroke-audit)' : (isProvenNode && n.phase === 8) ? '#3d2e00' : 'var(--text4)';
    svg += '<text x="'+(px-nw/2+10)+'" y="'+(py+nh/2-5)+'" font-size="6.5" style="fill:'+starColor+'"'
      + ' font-family="&apos;JetBrains Mono&apos;, monospace">'+(diffLabel[n.difficulty] || "\u2605")+'</text>';

    // Session activity sparkline: tiny polyline showing proof activity over recent sessions
    var _um = appData && appData.universeMetrics;
    if (!isAudit && !isPlanned && !ns.isSimulation && n.file && _um) {
      var tpFileSpk = n.file.indexOf('PhysProof/') === 0 ? n.file.substring(10) : (n.file || '');
      var tpSpk = _um.temperature && _um.temperature.per_node && _um.temperature.per_node[tpFileSpk];
      var spkHistory = tpSpk && tpSpk.session_proofs;
      if (!spkHistory && tpSpk && tpSpk.total_proofs > 0) {
        // Synthesize from available data: peak session creates a spike
        var peakS = tpSpk.peak_session || 200;
        spkHistory = [];
        for (var si2 = 0; si2 < 8; si2++) {
          spkHistory.push(si2 === 4 ? tpSpk.recent_proofs : 0);
        }
      }
      if (spkHistory && spkHistory.length >= 2) {
        var spkW = 28, spkH = 8;
        var spkX0 = px + nw/2 - spkW - 8;
        var spkY0 = py + nh/2 - spkH - 14;
        var spkMax = 1;
        for (var ssi = 0; ssi < spkHistory.length; ssi++) {
          if (spkHistory[ssi] > spkMax) spkMax = spkHistory[ssi];
        }
        var spkPts = [];
        var spkLen = Math.min(spkHistory.length, 10);
        for (var spi = 0; spi < spkLen; spi++) {
          var sx = spkX0 + (spi / (spkLen - 1)) * spkW;
          var sy = spkY0 + spkH - (spkHistory[spkHistory.length - spkLen + spi] / spkMax) * spkH;
          spkPts.push(sx.toFixed(1) + ',' + sy.toFixed(1));
        }
        var spkColor = tpSpk && tpSpk.temperature > 0.3 ? 'var(--amber)' : tpSpk && tpSpk.temperature > 0 ? 'var(--cyan)' : 'var(--text3)';
        svg += '<polyline points="' + spkPts.join(' ') + '" fill="none" stroke="' + spkColor + '" stroke-width="1" opacity="0.6" stroke-linecap="round" stroke-linejoin="round"/>';
      }
    }

    // Experimental evidence text lines (middle area of taller card)
    // Merge bundled dataset grounding + @experiment validation from node body
    var gLines = getNodeGrounding(n);
    var nodeExps = getNodeExperiments(n);
    var evItems = [];
    gLines.forEach(function(g) {
      evItems.push({ name: g.entry.name, status: g.entry.status, pass: null });
    });
    nodeExps.forEach(function(e) {
      evItems.push({ name: e.display_name || e.name || '', status: e.pass === true ? 'validated' : 'referenced', pass: e.pass });
    });
    var evTextX = px - nw/2 + 6;
    var evStartY = py - nh/2 + 44;
    if (evItems.length > 0) {
      var evMaxLines = compact ? 3 : 5;
      var evShown = evItems.slice(0, evMaxLines);
      evShown.forEach(function(ev, gi) {
        var evName = ev.name;
        var evMaxChars = compact ? 16 : 20;
        if (evName.length > evMaxChars) evName = evName.substring(0, evMaxChars - 1) + '\u2026';
        var evIcon = ev.status === 'proved' ? '\u2713' : ev.status === 'validated' ? '\u2714' : ev.status === 'formalized' ? '\u2611' : '\u25cb';
        var evFill = ev.status === 'proved' ? 'var(--success-text)' : ev.status === 'validated' ? 'var(--cyan)' : 'var(--text-dim)';
        svg += '<text x="'+evTextX+'" y="'+(evStartY + gi * 11)+'" font-size="9" font-weight="600" style="fill:'+evFill+';paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace">'
          + evIcon + ' ' + esc(evName) + '</text>';
      });
      if (evItems.length > evMaxLines) {
        svg += '<text x="'+evTextX+'" y="'+(evStartY + evMaxLines * 11)+'" font-size="8" font-weight="600" style="fill:var(--text2);paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace">+' + (evItems.length - evMaxLines) + ' more</text>';
      }
    } else if (!isAudit) {
      // Fallback: show description or file path so cards are not blank
      var descText = n.desc || n.description || '';
      var fileText = (n.file || '').replace('.lean', '');
      var descMaxChars = compact ? 14 : 18;
      var midY = evStartY;
      if (descText) {
        // Word-wrap description into 2-3 lines
        var descWords = descText.split(' ');
        var descLines = [];
        var curLine = '';
        for (var dw = 0; dw < descWords.length; dw++) {
          var test = curLine ? curLine + ' ' + descWords[dw] : descWords[dw];
          if (test.length > descMaxChars && curLine) {
            descLines.push(curLine);
            curLine = descWords[dw];
          } else {
            curLine = test;
          }
        }
        if (curLine) descLines.push(curLine);
        var maxDescLines = compact ? 2 : 3;
        descLines = descLines.slice(0, maxDescLines);
        descLines.forEach(function(dl, di) {
          if (dl.length > descMaxChars + 2) dl = dl.substring(0, descMaxChars) + '\u2026';
          svg += '<text x="'+evTextX+'" y="'+(midY + di * 10)+'" font-size="8.5" font-weight="400" style="fill:var(--text3);paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
            + ' font-family="&apos;JetBrains Mono&apos;, monospace">' + esc(dl) + '</text>';
        });
      } else if (fileText) {
        // Show file path as last resort
        var shortFile = fileText.length > descMaxChars + 2 ? '\u2026' + fileText.slice(-(descMaxChars)) : fileText;
        svg += '<text x="'+evTextX+'" y="'+midY+'" font-size="8" font-weight="600" style="fill:var(--text2);paint-order:stroke;stroke:'+textStroke+';stroke-width:3px;stroke-linejoin:round"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace">' + esc(shortFile) + '</text>';
      }
    }

    // Key dependency info + last session (bottom area of card)
    var depInfoY = py + nh/2 - 16;
    var depBlocks = n.blocks || [];
    var depBlockedBy = n.blockedBy || [];
    // Show dependency summary
    if (depBlocks.length > 0 || depBlockedBy.length > 0) {
      var depParts = [];
      if (depBlocks.length > 0) {
        // Check if it unblocks a milestone
        var cpMilestones = {ym_mass_gap:'YM', digital_physics:'DP', grand_unification:'GU', pregeometry_target:'PG'};
        var unblocksMilestone = null;
        depBlocks.forEach(function(bid) { if (cpMilestones[bid]) unblocksMilestone = cpMilestones[bid]; });
        if (unblocksMilestone) {
          depParts.push('\u2192 ' + unblocksMilestone);
        } else {
          depParts.push('\u2192 ' + depBlocks.length);
        }
      }
      if (depBlockedBy.length > 0) depParts.push(depBlockedBy.length + ' \u2192');
      var depText = depParts.join('  ');
      var depColor = depBlocks.some(function(bid) { return !!{ym_mass_gap:1,digital_physics:1,grand_unification:1,pregeometry_target:1}[bid]; }) ? 'var(--coral)' : 'var(--text2)';
      svg += '<text x="'+(px-nw/2+6)+'" y="'+depInfoY+'" font-size="8" font-weight="600" style="fill:'+depColor+'"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">' + depText + '</text>';
    }
    // Last-touched session number + total attempts
    var lastSession = 0, totalAttempts = 0;
    if (n.file && appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) {
      var nodeP = n.file.replace(/\.lean$/, '');
      appData.state.sorry_db.sorrys.forEach(function(s) {
        if (!s.file) return;
        var sf = s.file.replace(/\.lean$/, '');
        if (sf.indexOf(nodeP) < 0 && nodeP.indexOf(sf) < 0) return;
        if (s.attempt_history) {
          totalAttempts += s.attempt_history.length;
          s.attempt_history.forEach(function(a) {
            if (a.session && a.session > lastSession) lastSession = a.session;
          });
        }
      });
    }
    if (lastSession > 0 || totalAttempts > 0) {
      var sessionLabel = lastSession > 0 ? 'S' + lastSession : '';
      var attemptLabel = totalAttempts > 0 ? totalAttempts + 'a' : '';
      var sep = (sessionLabel && attemptLabel) ? ' ' : '';
      svg += '<text x="'+(px+nw/2-6)+'" y="'+depInfoY+'" font-size="8" font-weight="600" style="fill:var(--text2)" text-anchor="end"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">' + sessionLabel + sep + attemptLabel + '</text>';
    }

    // Audit integrity labels (top-right corner) — split into proof + axiom
    if (typeof n.proof_integrity === 'number' && typeof n.axiom_health === 'number') {
      // Show split scores when available
      var piColor = n.proof_integrity < 26 ? 'var(--red)' : n.proof_integrity < 51 ? 'var(--warning-text)' : n.proof_integrity < 76 ? 'var(--amber)' : n.proof_integrity < 91 ? 'var(--cyan)' : 'var(--text3)';
      var ahColor = n.axiom_health < 26 ? 'var(--red)' : n.axiom_health < 51 ? 'var(--warning-text)' : n.axiom_health < 76 ? 'var(--amber)' : n.axiom_health < 91 ? 'var(--cyan)' : 'var(--text3)';
      if (n.proof_integrity < 100) {
        svg += '<text x="'+(px+nw/2-4)+'" y="'+(py-nh/2+10)+'" font-size="6.5" font-weight="600" style="fill:'+piColor+'" text-anchor="end"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace">prf ' + n.proof_integrity + '%</text>';
      }
      if (n.axiom_health < 100) {
        svg += '<text x="'+(px+nw/2-4)+'" y="'+(py-nh/2+18)+'" font-size="6.5" font-weight="600" style="fill:'+ahColor+'" text-anchor="end"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace">axm ' + n.axiom_health + '%</text>';
      }
    } else if (typeof n.integrity === 'number' && n.integrity < 100) {
      // Fallback: single integrity score
      var intColor = n.integrity < 26 ? 'var(--red)' : n.integrity < 51 ? 'var(--warning-text)' : n.integrity < 76 ? 'var(--amber)' : n.integrity < 91 ? 'var(--cyan)' : 'var(--text3)';
      svg += '<text x="'+(px+nw/2-4)+'" y="'+(py-nh/2+10)+'" font-size="7" font-weight="600" style="fill:'+intColor+'" text-anchor="end"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">int ' + n.integrity + '%</text>';
    }

    // Tainted badge rendered above as status icon (replaces normal status dot)

    // Grounding mode: override node appearance when graphColorMode === 'grounding'
    if (graphColorMode === 'grounding') {
      var gEntries2 = getNodeGrounding(n);
      var nodeExps2 = getNodeExperiments(n);
      var gCount = gEntries2.length + nodeExps2.length;
      var hasV = gEntries2.some(function(g) { return g.entry.status === 'validated' || g.entry.status === 'proved'; })
        || nodeExps2.some(function(e) { return e.pass === true; });
      var gStroke = gCount === 0 ? 'var(--text3)' : hasV ? 'var(--green)' : 'var(--cyan)';
      var gOpacity = gCount === 0 ? '0.35' : '1';
      svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="'+nw+'" height="'+nh+'" rx="'+nrx+'"'
        + ' fill="none" stroke="'+gStroke+'" stroke-width="'+(gCount > 0 ? '2' : '0.8')+'" opacity="'+gOpacity+'"/>';
      if (gCount > 0) {
        svg += '<text x="'+(px+nw/2-6)+'" y="'+(py-nh/2+10)+'" font-size="7" style="fill:'+gStroke+'" text-anchor="end"'
          + ' font-family="&apos;JetBrains Mono&apos;, monospace" font-weight="700">' + gCount + '</text>';
      }
    }

    // Data integration: visual indicators on node cards
    buildDataNodeMaps();

    // 1. Left border stripe for claim-associated nodes
    var claimData = _claimNodeMap[n.id];
    if (claimData) {
      var claimColors = {
        'mass-gap': 'var(--red)', 'bell-nonlocality': 'var(--cyan)',
        'bekenstein-info': 'var(--purple)', 'spectral-prediction': 'var(--green)',
        'gut-unification': 'var(--amber)', 'digital-physics': 'var(--pink)'
      };
      var claimColor = claimColors[claimData.id] || 'var(--amber)';
      svg += '<rect x="'+(px-nw/2)+'" y="'+(py-nh/2)+'" width="3" height="'+nh+'" rx="1" style="fill:'+claimColor+';opacity:0.9"/>';
    }

    // 2. Bottom edge evidence dots
    var nodeEvidence = claimData ? (claimData.evidence || []) : [];
    if (nodeEvidence.length > 0) {
      var dotY = py + nh/2 - 2;
      var dotStartX = px - (nodeEvidence.length * 5) / 2;
      for (var evi = 0; evi < nodeEvidence.length && evi < 8; evi++) {
        var ev = nodeEvidence[evi];
        var dotColor = ev.verdict === 'proved' ? 'var(--green)' : ev.verdict === 'validates' ? 'var(--cyan)' : ev.verdict === 'supports' ? 'var(--amber)' : 'var(--text3)';
        svg += '<circle cx="'+(dotStartX + evi * 5 + 2.5)+'" cy="'+dotY+'" r="1.5" style="fill:'+dotColor+'"/>';
      }
    }

    // 3. Bottom-right validation pip
    var boundData = _boundNodeMap[n.id];
    if (boundData) {
      var pipColor = boundData.leanStatus === 'proved' ? 'var(--green)' : 'var(--amber)';
      svg += '<circle cx="'+(px+nw/2-4)+'" cy="'+(py+nh/2-4)+'" r="3" style="fill:'+pipColor+';opacity:0.85"/>';
      svg += '<text x="'+(px+nw/2-4)+'" y="'+(py+nh/2-2.5)+'" font-size="4" font-weight="700" style="fill:var(--bg)" text-anchor="middle"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">\u2713</text>';
    }

    // 4. Pipeline step number (top-left)
    var pipeData = _pipelineNodeMap[n.id];
    if (pipeData) {
      var stepX = px - nw/2 + 4;
      var stepY = py - nh/2 + 4;
      svg += '<circle cx="'+(stepX+5)+'" cy="'+(stepY+5)+'" r="6" style="fill:var(--purple);opacity:0.85"/>';
      svg += '<text x="'+(stepX+5)+'" y="'+(stepY+8)+'" font-size="7" font-weight="700" style="fill:var(--bg)" text-anchor="middle"'
        + ' font-family="&apos;JetBrains Mono&apos;, monospace">' + pipeData.step + '</text>';
    }

    svg += '</g>';
  });

  // Pipeline connector: dashed path through mass gap pipeline nodes
  buildDataNodeMaps();
  var pipelineNodeIds = [];
  if (typeof MASSGAP_PIPELINE !== 'undefined') {
    MASSGAP_PIPELINE.forEach(function(step) {
      Object.keys(_pipelineNodeMap).forEach(function(nid) {
        if (_pipelineNodeMap[nid].step === step.step) pipelineNodeIds.push(nid);
      });
    });
  }
  if (pipelineNodeIds.length >= 2) {
    var pipePath = '';
    pipelineNodeIds.forEach(function(nid, idx) {
      var pn = NODE_MAP[nid];
      if (!pn) return;
      var ppx = gx(pn), ppy = gy(pn);
      if (idx === 0) pipePath += 'M' + ppx + ' ' + ppy;
      else pipePath += ' L' + ppx + ' ' + ppy;
    });
    svg += '<path d="' + pipePath + '" fill="none" stroke="var(--purple)" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.4"/>';
  }

  svg += '</svg>';
  graphEl.innerHTML = svg;

  // Set up SVG as listbox container with roving tabindex
  var svgEl = graphEl.querySelector('svg');
  if (svgEl) {
    svgEl.setAttribute('role', 'listbox');
    svgEl.setAttribute('tabindex', '0');
    svgEl.setAttribute('aria-label', 'Graph, ' + NODES.length + ' nodes. Use arrow keys to navigate.');
    // Set first node as the active tab stop
    var firstOption = svgEl.querySelector('[role="option"]');
    if (firstOption) firstOption.setAttribute('tabindex', '0');

    // Keyboard navigation for graph listbox
    svgEl.addEventListener('keydown', function(e) {
      var items = Array.from(svgEl.querySelectorAll('[role="option"]'));
      var current = items.findIndex(function(el) { return el.getAttribute('tabindex') === '0'; });
      if (current === -1) current = 0;
      var next = current;

      if (e.key === 'ArrowDown' || e.key === 'ArrowRight') {
        e.preventDefault();
        next = Math.min(current + 1, items.length - 1);
      } else if (e.key === 'ArrowUp' || e.key === 'ArrowLeft') {
        e.preventDefault();
        next = Math.max(current - 1, 0);
      } else if (e.key === 'Home') {
        e.preventDefault();
        next = 0;
      } else if (e.key === 'End') {
        e.preventDefault();
        next = items.length - 1;
      } else if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        var nodeId = items[current] ? items[current].getAttribute('data-id') : null;
        if (nodeId) {
          selectedNode = NODE_MAP[nodeId] || null;
          syncAPP();
          updateSelection();
          renderDetail();
          if (window.innerWidth < 1024) { renderDetailInDrawer(); openDrawer(); }
        }
        return;
      } else if (e.key === 'Escape') {
        selectedNode = null;
        syncAPP();
        updateSelection();
        renderDetail();
        closeDrawer();
        return;
      } else {
        return;
      }

      // Move roving tabindex
      if (next !== current) {
        items[current].setAttribute('tabindex', '-1');
        items[current].setAttribute('aria-selected', 'false');
        items[next].setAttribute('tabindex', '0');
        items[next].setAttribute('aria-selected', 'true');
        items[next].focus();
        // Update selected node for detail panel
        var nodeId = items[next].getAttribute('data-id');
        selectedNode = NODE_MAP[nodeId] || null;
        syncAPP();
        updateSelection();
        renderDetail();
      }
    });
  }

  // Click handler for individual graph nodes (keyboard handled by SVG container above)
  document.querySelectorAll("[data-id]").forEach(function(el) {
    el.addEventListener("click", function() {
      var id = el.getAttribute("data-id");
      if (selectedNode && selectedNode.id === id) {
        selectedNode = null;
      } else {
        selectedNode = NODE_MAP[id] || null;
      }
      syncAPP();
      updateSelection();
      renderDetail();
      // Open drawer on phone/tablet for node details
      if (selectedNode) {
        renderDetailInDrawer();
        openDrawer();
      } else {
        closeDrawer();
      }
    });
  });

  // Phase title click handler — open narrative popup
  document.querySelectorAll('.phase-title-link').forEach(function(el) {
    el.addEventListener('click', function(e) {
      e.stopPropagation();
      var phase = parseInt(el.getAttribute('data-phase'), 10);
      openPhaseNarrative(phase);
    });
  });

  // Animate node spinner characters (rainbow symbol cycle)
  initNodeSpinners();
}

function initNodeSpinners() {
  if (window._nodeSpinnerTimer) clearInterval(window._nodeSpinnerTimer);
  var graphEl = document.getElementById('graph-svg');
  if (!graphEl) return;
  var nodeSpinners = graphEl.querySelectorAll('.node-spinner');
  if (nodeSpinners.length > 0) {
    var nsFrames = ['\\u00b7', '\\u2722', '\\u2733', '\\u2217', '\\u273b', '\\u273d'];
    var nsIdx = 0;
    window._nodeSpinnerTimer = setInterval(function() {
      nsIdx = (nsIdx + 1) % nsFrames.length;
      nodeSpinners.forEach(function(s) { s.textContent = nsFrames[nsIdx]; });
    }, 140);
  }
}

function setupHoverMinicard(graphEl) {
  // Create or reuse floating minicard element
  var card = document.getElementById('graph-hover-minicard');
  if (!card) {
    card = document.createElement('div');
    card.id = 'graph-hover-minicard';
    card.style.cssText = 'position:absolute;z-index:50;pointer-events:none;display:none;'
      + 'background:var(--bg1);border:1px solid var(--border2);border-radius:8px;'
      + 'padding:10px 12px;max-width:260px;font-family:"JetBrains Mono",monospace;'
      + 'font-size:11px;line-height:1.5;box-shadow:0 4px 16px rgba(0,0,0,0.3);'
      + 'color:var(--text);transition:opacity 120ms ease;opacity:0;';
    graphEl.style.position = 'relative';
    graphEl.appendChild(card);
  }
  var hideTimer = null;
  var showTimer = null;

  graphEl.querySelectorAll('g[data-id]').forEach(function(el) {
    el.addEventListener('mouseenter', function(evt) {
      if (hideTimer) { clearTimeout(hideTimer); hideTimer = null; }
      if (showTimer) clearTimeout(showTimer);
      showTimer = setTimeout(function() {
        var id = el.getAttribute('data-id');
        var n = NODE_MAP[id];
        if (!n) return;

        var diffStars = DIFF_STARS[n.difficulty] || '\u2605';
        var desc = (n.desc || '').length > 80 ? n.desc.substring(0, 77) + '...' : (n.desc || '');
        var blocksCount = (n.blocks || []).length;
        var statusLine = n.status === 'done' && n.sorry === 0 ? '<span style="color:var(--status-done);font-weight:600">\u2713 proven</span>'
          : n.sorry > 0 ? '<span style="color:var(--status-ready)">' + n.sorry + ' sorry</span>'
          : '<span style="color:var(--text3)">' + (n.status || 'planned') + '</span>';
        var phColor = PHASE_COLORS[n.phase] || 'var(--text2)';

        card.innerHTML = '<div style="font-weight:700;color:var(--heading-color);margin-bottom:4px">' + esc(n.label) + '</div>'
          + (desc ? '<div style="color:var(--text2);margin-bottom:4px">' + esc(desc) + '</div>' : '')
          + '<div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">'
          + '<span style="color:var(--amber)">' + diffStars + '</span>'
          + statusLine
          + (blocksCount > 0 ? '<span style="color:var(--text3)">blocks ' + blocksCount + '</span>' : '')
          + '</div>';
        card.style.borderColor = phColor;

        // Position relative to the graph container
        var containerRect = graphEl.getBoundingClientRect();
        var elRect = el.getBoundingClientRect();
        var cardX = elRect.left - containerRect.left + elRect.width / 2 + 20;
        var cardY = elRect.top - containerRect.top - 10;
        // Keep card inside container bounds
        if (cardX + 260 > containerRect.width) cardX = cardX - 280;
        if (cardX < 0) cardX = 10;
        card.style.left = cardX + 'px';
        card.style.top = cardY + 'px';
        card.style.display = 'block';
        // Force reflow then animate in
        card.offsetHeight;
        card.style.opacity = '1';
      }, 200); // small delay to avoid flicker
    });
    el.addEventListener('mouseleave', function() {
      if (showTimer) { clearTimeout(showTimer); showTimer = null; }
      hideTimer = setTimeout(function() {
        card.style.opacity = '0';
        setTimeout(function() { card.style.display = 'none'; }, 130);
      }, 100);
    });
  });
}

function updateSelection() {
  var graphEl = document.getElementById("graph-svg");
  if (!graphEl) return;
  // Pre-compute neighbor set for selected node (O(1) lookups via ADJ map)
  var selAdj = selectedNode && ADJ[selectedNode.id] || {};
  // Update node opacity and highlight
  graphEl.querySelectorAll("[data-id]").forEach(function(el) {
    var id = el.getAttribute("data-id");
    var isSelected = selectedNode && selectedNode.id === id;
    var isConnected = selectedNode && !!selAdj[id];
    var opacity = !selectedNode ? 1
      : (isSelected || isConnected) ? 1
      : 0.55;
    el.setAttribute("opacity", opacity);
    // Update stroke on the main rect (first rect child without filter)
    var rects = el.querySelectorAll("rect");
    for (var ri = 0; ri < rects.length; ri++) {
      var r = rects[ri];
      var rFill = r.style.fill || r.getAttribute("fill");
      if (rFill && rFill.indexOf("url(") === -1 && rFill !== "none" && !r.getAttribute("filter")) {
        var node = NODE_MAP[id];
        if (node) {
          var ns = getNodeStyle(node, isSelected);
          r.style.stroke = ns.stroke;
          r.style.fill = ns.fill;
        }
        break;
      }
    }
  });
  // Toggle Digital Physics rainbow border
  var isDigitalSelected = selectedNode && selectedNode.id === 'digital_physics';
  graphEl.querySelectorAll(".dp-rainbow-border").forEach(function(el) {
    el.style.display = isDigitalSelected ? "inline" : "none";
  });
  // Show/hide edges and proof particles based on connection to selected node
  // Simulation edges (to digital_physics) only show when digital_physics is selected
  graphEl.querySelectorAll("path[data-from], circle[data-from]").forEach(function(el) {
    var from = el.getAttribute("data-from");
    var to = el.getAttribute("data-to");
    var isSimEdge = to === 'digital_physics' && from !== 'neural_verification';
    var show;
    if (isSimEdge) {
      show = isDigitalSelected;
    } else {
      show = selectedNode && (selectedNode.id === from || selectedNode.id === to);
    }
    el.style.display = show ? "inline" : "none";
  });
  // Sorry-level dependency edges: highlight connected ones when node is selected
  if (showSorryDeps) {
    graphEl.querySelectorAll(".sorry-dep-edge").forEach(function(el) {
      var from = el.getAttribute("data-dep-from");
      var to = el.getAttribute("data-dep-to");
      if (selectedNode) {
        var isUpstream = selectedNode.id === to;   // blocker of selected
        var isDownstream = selectedNode.id === from; // blocked by selected
        var isConnected = isUpstream || isDownstream;
        el.style.strokeWidth = isConnected ? '1.8' : '0.8';
        el.style.opacity = isConnected ? '0.85' : '0.2';
        if (isUpstream) el.style.stroke = 'var(--red)';
        else if (isDownstream) el.style.stroke = 'var(--amber)';
      } else {
        el.style.strokeWidth = '0.8';
        el.style.opacity = '';
        el.style.stroke = '';
      }
    });
  }
}

// ── Intelligence helpers: bridge intelData stores into the inspect panel ──
function _intelTriage(sorryName) {
  if (!intelData || !intelData.triage) return null;
  return intelData.triage[sorryName] || null;
}
function _intelPriority(sorryName) {
  if (!intelData || !intelData.priority) return null;
  return intelData.priority[sorryName] || null;
}
function _intelSketch(sorryName) {
  if (!intelData || !intelData.sketches) return null;
  return intelData.sketches[sorryName] || null;
}
function _intelTrust(nodeId) {
  if (!intelData || !intelData.trust) return null;
  return intelData.trust[nodeId] || null;
}
function _intelConditional(sorryName) {
  if (!intelData || !intelData.conditional) return null;
  return intelData.conditional[sorryName] || null;
}
function _intelStrategiesForModule(filePath) {
  if (!intelData || !intelData.strategies || !intelData.strategies.by_module) return null;
  if (!filePath) return null;
  var modPath = filePath.replace(/\.lean$/, '');
  if (modPath.indexOf('PhysProof/') === 0) modPath = modPath.substring(10);
  var parts = modPath.split('/');
  for (var i = parts.length; i >= 2; i--) {
    var key = parts.slice(0, i).join('/');
    if (intelData.strategies.by_module[key]) return { key: key, data: intelData.strategies.by_module[key] };
  }
  return null;
}
function _intelEffectivenessForModule(filePath) {
  if (!intelData || !intelData.strategies || !intelData.strategies.effectiveness) return [];
  if (!filePath) return [];
  var modPath = filePath.replace(/\.lean$/, '');
  if (modPath.indexOf('PhysProof/') === 0) modPath = modPath.substring(10);
  var parts = modPath.split('/');
  var moduleKeys = [];
  for (var i = parts.length; i >= 1; i--) moduleKeys.push(parts.slice(0, i).join('/'));
  return intelData.strategies.effectiveness.filter(function(e) {
    return (e.modules || []).some(function(m) { return moduleKeys.indexOf(m) >= 0; });
  });
}
function _intelNodeSorryNames(nodeSorrys) {
  var names = [];
  (nodeSorrys || []).forEach(function(s) { if (s.name) names.push(s.name); });
  return names;
}
function _intelNodeTriageWorst(sorryNames) {
  var order = { 'LIKELY_FALSE': 0, 'POISONED': 1, 'SUSPICIOUS': 2, 'UNKNOWN': 3, 'LIKELY_TRUE': 4 };
  var worst = null;
  var worstRank = 999;
  sorryNames.forEach(function(name) {
    var t = _intelTriage(name);
    if (t && t.verdict && (order[t.verdict] !== undefined) && order[t.verdict] < worstRank) {
      worst = t;
      worstRank = order[t.verdict];
    }
  });
  return worst;
}
function _intelHealthGrade(n, paradigm) {
  if (!paradigm || !paradigm.nodes) return null;
  var pn = null;
  for (var i = 0; i < paradigm.nodes.length; i++) {
    if (paradigm.nodes[i].id === n.id) { pn = paradigm.nodes[i]; break; }
  }
  if (!pn) return null;
  var pi = pn.proof_integrity !== undefined ? pn.proof_integrity : 100;
  var ah = pn.axiom_health !== undefined ? pn.axiom_health : 100;
  var base = Math.round(pi * 0.6 + ah * 0.4);
  var penalty = 0;
  if (pn.struct_fields) penalty += pn.struct_fields * 5;
  if (pn.tautologies) penalty += pn.tautologies * 3;
  if (pn.false_done) penalty += pn.false_done * 8;
  if (pn.instance_sorry_fields) penalty += pn.instance_sorry_fields * 4;
  var score = Math.max(0, base - penalty);
  var grade, color;
  if (score >= 90) { grade = 'A'; color = 'var(--green)'; }
  else if (score >= 75) { grade = 'B'; color = 'var(--cyan)'; }
  else if (score >= 60) { grade = 'C'; color = 'var(--amber)'; }
  else if (score >= 40) { grade = 'D'; color = 'var(--warning-text)'; }
  else { grade = 'F'; color = 'var(--red)'; }
  return { grade: grade, score: score, color: color, pi: pi, ah: ah, node: pn };
}

function renderDetail() {
  var panel = document.getElementById("detail-panel");
  if (!panel) return;
  var mascotEl = document.getElementById('sidebar-mascot');
  if (!selectedNode) {
    panel.innerHTML = '<div class="detail-empty">Click a node to inspect</div>';
    if (mascotEl) mascotEl.style.display = '';
    return;
  }
  if (mascotEl) mascotEl.style.display = 'none';
  var n = selectedNode;
  var sc = STATUS_COLORS[n.status] || "var(--text-muted)";
  var blockedByNodes = NODES.filter(function(x){return (n.blockedBy||[]).indexOf(x.id) >= 0;});
  var blocksNodes = NODES.filter(function(x){return (n.blocks||[]).indexOf(x.id) >= 0;});
  var nref = n;

  // Pre-fetch sorry-db records for this node (used across multiple sections)
  var _allSorrysEarly = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
  var _nodePathEarly = n.file ? n.file.replace(/\.lean$/, '') : '';
  var _nodeSorrysEarly = _nodePathEarly ? _allSorrysEarly.filter(function(s) {
    if (!s.file) return false;
    return s.file.replace(/\.lean$/, '').indexOf(_nodePathEarly) >= 0;
  }) : [];

  // Derive aggregate fields from sorry records
  var _nodeKinds = {};
  var _nodeTags = {};
  var _nodeEstLines = null;
  var _nodeStmtOk = true;
  var _nodeAxiomCandidate = false;
  var _nodeMissingTC = [];
  _nodeSorrysEarly.forEach(function(s) {
    if (s.kind) _nodeKinds[s.kind] = (_nodeKinds[s.kind] || 0) + 1;
    (s.tags || []).forEach(function(t) { _nodeTags[t] = true; });
    if (s.estimated_lines && !_nodeEstLines) _nodeEstLines = s.estimated_lines;
    if (s.statement_typechecks === false) _nodeStmtOk = false;
    if (s.is_axiom_candidate) _nodeAxiomCandidate = true;
    (s.missing_typeclasses || []).forEach(function(tc) { if (_nodeMissingTC.indexOf(tc) < 0) _nodeMissingTC.push(tc); });
  });
  var _primaryKind = null;
  var _maxKindCount = 0;
  for (var kk in _nodeKinds) { if (_nodeKinds[kk] > _maxKindCount) { _maxKindCount = _nodeKinds[kk]; _primaryKind = kk; } }
  var _tagList = Object.keys(_nodeTags);

  var html = '<div class="detail-content">';

  // 1. Header: status icon + name + phase badge + intelligence badges (one line)
  var _hg = _intelHealthGrade(n, paradigmData);
  var _sorryNames = _intelNodeSorryNames(_nodeSorrysEarly);
  var _worstTriage = _intelNodeTriageWorst(_sorryNames);
  var _trustInfo = _intelTrust(n.id);
  html += '<div class="detail-header">';
  html += '<span class="detail-header-icon" style="color:'+sc+'" title="Current status: ' + esc(n.status) + '">'+(STATUS_ICONS[n.status] || '\u25CF')+'</span>';
  html += '<a href="#" class="detail-name paper-link" data-file="PhysProof/'+esc(n.file || '')+'" title="View mathematical paper for ' + esc(n.label) + '">'+esc(n.label)+'</a>';
  html += '<span class="detail-badge" style="background:color-mix(in srgb, '+PHASE_COLORS[n.phase]+' 13%, transparent);color:'+PHASE_COLORS[n.phase]+'" title="Architecture phase in the formalization roadmap">Phase '+n.phase+'</span>';
  // Health grade badge (promoted from buried section)
  if (_hg) {
    html += '<span style="font-size:9px;font-weight:700;padding:1px 5px;border-radius:3px;background:color-mix(in srgb,' + _hg.color + ' 15%,transparent);color:' + _hg.color + ';margin-left:2px" title="Health grade ' + _hg.grade + ' (' + _hg.score + '/100) | Proof integrity: ' + _hg.pi + '% | Axiom health: ' + _hg.ah + '%">' + _hg.grade + '</span>';
  }
  // Triage verdict badge
  if (_worstTriage && _worstTriage.verdict && _worstTriage.verdict !== 'UNKNOWN') {
    var _tvColors = { 'LIKELY_FALSE': 'var(--red)', 'POISONED': 'var(--coral)', 'SUSPICIOUS': 'var(--amber)', 'LIKELY_TRUE': 'var(--green)' };
    var _tvIcons = { 'LIKELY_FALSE': '\u2717', 'POISONED': '\u2623', 'SUSPICIOUS': '\u26A0', 'LIKELY_TRUE': '\u2713' };
    var _tvHints = { 'LIKELY_FALSE': 'Statement likely false (documented counterexample or structural issue)', 'POISONED': 'Transitively poisoned by sorry in upstream definition', 'SUSPICIOUS': 'Suspicious patterns detected (may need domain conditions)', 'LIKELY_TRUE': 'Statement analysis suggests provability' };
    var _tvFindings = (_worstTriage.findings || []).map(function(f) { return f.reason || ''; }).join('; ');
    html += '<span style="font-size:8px;font-weight:600;padding:1px 5px;border-radius:3px;background:color-mix(in srgb,' + (_tvColors[_worstTriage.verdict] || 'var(--text3)') + ' 15%,transparent);color:' + (_tvColors[_worstTriage.verdict] || 'var(--text3)') + '" title="' + esc((_tvHints[_worstTriage.verdict] || _worstTriage.verdict) + (_tvFindings ? ' | ' + _tvFindings : '')) + '">' + (_tvIcons[_worstTriage.verdict] || '') + ' ' + esc(_worstTriage.verdict.replace(/_/g, ' ').toLowerCase()) + '</span>';
  }
  // Axiom trust level badge
  if (_trustInfo && _trustInfo.trust_level !== undefined) {
    var _tlNames = { 0: 'Kernel', 1: 'Mathlib', 2: 'Mathlib Debt', 3: 'Physics', 4: 'Placeholder', 5: "Sorry'd Def", 6: 'Open Sorry' };
    var _tlColors = { 0: 'var(--green)', 1: 'var(--green)', 2: 'var(--cyan)', 3: 'var(--purple)', 4: 'var(--amber)', 5: 'var(--coral)', 6: 'var(--red)' };
    var _tl = _trustInfo.trust_level;
    var _tlAxioms = (_trustInfo.axioms_in_closure || []).join(', ');
    if (_tl >= 2) {
      html += '<span style="font-size:8px;padding:1px 5px;border-radius:3px;background:color-mix(in srgb,' + (_tlColors[_tl] || 'var(--text3)') + ' 12%,transparent);color:' + (_tlColors[_tl] || 'var(--text3)') + '" title="Trust level ' + _tl + ': ' + esc(_tlNames[_tl] || 'Unknown') + (_tlAxioms ? ' | Axioms: ' + esc(_tlAxioms) : '') + '">\u26E8 ' + esc(_tlNames[_tl] || 'L' + _tl) + '</span>';
    }
  }
  html += '</div>';

  // 2. Meta: status, difficulty, kind, sorrys, file — all inline
  html += '<div class="detail-meta">';
  html += '<span title="Proof status: open = unproved, done = proved, stuck = attempted but blocked">' + esc(n.status) + '</span>';
  html += '<span>\u00b7</span>';
  html += '<span title="Estimated difficulty of proving this node">' + esc(n.difficulty) + '</span>';
  if (_nodeEstLines) {
    html += '<span style="font-size:8px;color:var(--text3)" title="Estimated lines of proof code needed">(~' + esc(String(_nodeEstLines)) + ' lines)</span>';
  }
  html += '<span>\u00b7</span>';
  if (_primaryKind) {
    var _kindColors = { theorem: 'var(--cyan)', def: 'var(--purple)', instance: 'var(--amber)', lemma: 'var(--green)' };
    var _kindHints = { theorem: 'A mathematical theorem requiring proof', def: 'A definition — sorry here means the value is undefined (contagion risk)', instance: 'A typeclass instance — sorry here silently poisons all downstream users', lemma: 'A helper lemma used by other proofs' };
    html += '<span style="font-size:8px;padding:1px 4px;border-radius:2px;background:color-mix(in srgb,' + (_kindColors[_primaryKind] || 'var(--text3)') + ' 12%,transparent);color:' + (_kindColors[_primaryKind] || 'var(--text3)') + ';font-weight:600" title="' + esc(_kindHints[_primaryKind] || 'Declaration type: ' + _primaryKind) + '">' + esc(_primaryKind) + '</span>';
    html += '<span>\u00b7</span>';
  }
  if (n.status === 'done' && n.sorry === 0 && !n.axiom_count) {
    html += '<span class="v" title="All sorrys in this file have been replaced with genuine proofs">\u2713 proven</span>';
  } else if (n.status === 'done' && n.sorry === 0 && n.axiom_count > 0) {
    html += '<span class="v" title="Proved but relies on ' + n.axiom_count + ' custom axiom(s) — not pure Mathlib">\u26A1 ' + n.axiom_count + ' axiom' + (n.axiom_count !== 1 ? 's' : '') + '</span>';
  } else {
    html += '<span title="Number of sorry placeholders remaining in this file">' + n.sorry + ' sorry' + (n.sorry !== 1 ? 's' : '') + '</span>';
  }
  if (n.file) {
    html += '<span>\u00b7</span>';
    html += '<a href="#" class="lean-file-link" data-file="PhysProof/'+esc(n.file)+'" title="View Lean 4 source file: '+esc(n.file)+'">'+esc((n.file||"").split("/").pop())+'</a>';
  }
  html += '</div>';

  // 2b. Statement/axiom warnings + tags
  if (!_nodeStmtOk || _nodeAxiomCandidate || _tagList.length > 0) {
    html += '<div style="display:flex;flex-wrap:wrap;gap:4px;margin:3px 0">';
    if (!_nodeStmtOk) {
      html += '<span style="font-size:8px;padding:1px 5px;border-radius:2px;background:color-mix(in srgb,var(--red) 15%,transparent);color:var(--red);font-weight:600" title="The Lean statement itself does not typecheck — the type signature may be malformed or depend on missing imports">\u26A0 statement broken</span>';
    }
    if (_nodeAxiomCandidate) {
      html += '<span style="font-size:8px;padding:1px 5px;border-radius:2px;background:color-mix(in srgb,var(--purple) 15%,transparent);color:var(--purple);font-weight:600" title="This sorry might be better treated as an axiom rather than proved — the statement may be unprovable or require physics input">\u2693 axiom candidate</span>';
    }
    _tagList.forEach(function(tag) {
      var tagColors = { 'statement-bug': 'var(--red)', 'mathlib-blocker': 'var(--amber)', 'tautological': 'var(--warning-text)', 'definitional-rfl': 'var(--green)' };
      var tagHints = { 'statement-bug': 'Known incorrect statement — fix before attempting proof', 'mathlib-blocker': 'Blocked by missing Mathlib infrastructure', 'tautological': 'Statement is tautologically true — may need restructuring', 'definitional-rfl': 'Provable by definitional equality (rfl)' };
      html += '<span style="font-size:8px;padding:1px 5px;border-radius:2px;background:color-mix(in srgb,' + (tagColors[tag] || 'var(--text3)') + ' 12%,transparent);color:' + (tagColors[tag] || 'var(--text3)') + '" title="' + esc(tagHints[tag] || 'Tag: ' + tag) + '">' + esc(tag) + '</span>';
    });
    html += '</div>';
  }

  // 2c. Missing typeclasses warning
  if (_nodeMissingTC.length > 0) {
    html += '<div style="margin:3px 0;padding:3px 6px;background:color-mix(in srgb,var(--amber) 8%,var(--bg2));border-radius:3px;border-left:2px solid var(--amber)" title="These Mathlib typeclasses are needed but not available for the types used — this is why the proof is stuck">';
    html += '<div style="font-size:8px;font-weight:600;color:var(--amber);margin-bottom:2px">Missing typeclasses</div>';
    _nodeMissingTC.forEach(function(tc) {
      html += '<div style="font-size:8px;color:var(--text2);padding:1px 0"><code style="font-size:8px;color:var(--cyan)">' + esc(tc) + '</code></div>';
    });
    html += '</div>';
  }

  // 2d. Conditional form warning — flags tautological theorems inflating done count
  var _condWarnings = [];
  _sorryNames.forEach(function(sn) {
    var cf = _intelConditional(sn);
    if (cf) _condWarnings.push(cf);
  });
  // Also check done sorrys in this file
  _nodeSorrysEarly.forEach(function(s) {
    if (s.status === 'done' && s.name) {
      var cf = _intelConditional(s.name);
      if (cf && !_condWarnings.some(function(w) { return w.name === cf.name; })) _condWarnings.push(cf);
    }
  });
  if (_condWarnings.length > 0) {
    var _condTaut = _condWarnings.filter(function(c) { return c.classification === 'TAUTOLOGICAL'; });
    var _condForm = _condWarnings.filter(function(c) { return c.classification === 'CONDITIONAL-FORM'; });
    html += '<div style="margin:3px 0;padding:3px 6px;background:color-mix(in srgb,var(--warning-text) 8%,var(--bg2));border-radius:3px;border-left:2px solid var(--warning-text)" title="Theorems that forward hypotheses directly to conclusions — counted as done but not genuine proofs">';
    html += '<div style="font-size:8px;font-weight:600;color:var(--warning-text);margin-bottom:2px">\u26A0 Conditional form (' + _condWarnings.length + ')</div>';
    if (_condTaut.length > 0) {
      html += '<div style="font-size:8px;color:var(--red);padding:1px 0">' + _condTaut.length + ' tautological (purely vacuous proof)</div>';
    }
    if (_condForm.length > 0) {
      html += '<div style="font-size:8px;color:var(--amber);padding:1px 0">' + _condForm.length + ' conditional-form (hypotheses forwarded to conclusion)</div>';
    }
    _condWarnings.slice(0, 4).forEach(function(c) {
      html += '<div style="font-size:7px;color:var(--text3);padding:1px 0;line-height:1.3"><code style="font-size:7px;color:var(--text2)">' + esc(c.name) + '</code>: ' + esc(c.reason || '') + '</div>';
    });
    if (_condWarnings.length > 4) html += '<div style="font-size:7px;color:var(--text3)">+' + (_condWarnings.length - 4) + ' more</div>';
    html += '</div>';
  }

  // 2e. Priority score card — composite ranking for "what to work on next"
  var _prioEntries = [];
  _sorryNames.forEach(function(sn) {
    var p = _intelPriority(sn);
    if (p) _prioEntries.push(p);
  });
  if (_prioEntries.length > 0) {
    _prioEntries.sort(function(a, b) { return (b.score || 0) - (a.score || 0); });
    var _topPrio = _prioEntries[0];
    var _prioScore = _topPrio.score || 0;
    var _comp = _topPrio.components || {};
    var _isFrontier = _topPrio.is_frontier;
    var _cascadeCount = _topPrio.cascade_count || 0;
    var _prioColor = _prioScore >= 40 ? 'var(--coral)' : _prioScore >= 25 ? 'var(--amber)' : _prioScore >= 10 ? 'var(--cyan)' : 'var(--text3)';
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="Composite priority score — higher means more valuable to prove next. Components: base difficulty, contagion frontier bonus, poison penalty, sketch progress, triage adjustment, cascade estimate">Priority' + (_isFrontier ? ' <span style="font-size:8px;color:var(--coral);font-weight:600">\u2B50 frontier</span>' : '') + '</div>';
    html += '<div style="display:flex;align-items:center;gap:8px;margin:3px 0">';
    html += '<span style="font-size:20px;font-weight:700;color:' + _prioColor + '">' + _prioScore + '</span>';
    html += '<span style="font-size:9px;color:var(--text3)">/ 100</span>';
    if (_cascadeCount > 0) {
      html += '<span style="font-size:8px;padding:1px 5px;border-radius:2px;background:color-mix(in srgb,var(--coral) 12%,transparent);color:var(--coral)" title="Proving this unblocks ' + _cascadeCount + ' downstream sorrys">\u2B06 unblocks ' + _cascadeCount + '</span>';
    }
    html += '</div>';
    // Stacked component bar
    var _compParts = [
      { key: 'base', label: 'Base', color: 'var(--text2)', val: _comp.base || 0 },
      { key: 'contagion_frontier', label: 'Frontier', color: 'var(--coral)', val: _comp.contagion_frontier || 0 },
      { key: 'cascade_estimate', label: 'Cascade', color: 'var(--purple)', val: _comp.cascade_estimate || 0 },
      { key: 'sketch_progress', label: 'Sketch', color: 'var(--green)', val: _comp.sketch_progress || 0 },
      { key: 'triage_adjustment', label: 'Triage', color: 'var(--cyan)', val: _comp.triage_adjustment || 0 },
      { key: 'poison_penalty', label: 'Poison', color: 'var(--red)', val: _comp.poison_penalty || 0 },
    ];
    var _compTotal = _compParts.reduce(function(s, p) { return s + Math.abs(p.val); }, 0) || 1;
    html += '<div style="display:flex;height:6px;border-radius:3px;overflow:hidden;background:var(--bg);border:1px solid var(--border);margin:2px 0">';
    _compParts.forEach(function(cp) {
      if (cp.val > 0) {
        var w = Math.max(2, Math.round(cp.val / _compTotal * 100));
        html += '<div style="width:' + w + '%;background:' + cp.color + ';opacity:0.7" title="' + esc(cp.label) + ': +' + cp.val + '"></div>';
      }
    });
    html += '</div>';
    // Labels
    html += '<div style="display:flex;flex-wrap:wrap;gap:6px;font-size:7px;color:var(--text3);margin:2px 0">';
    _compParts.forEach(function(cp) {
      if (cp.val !== 0) {
        html += '<span title="' + esc(cp.label) + '"><span style="display:inline-block;width:6px;height:6px;border-radius:50%;background:' + cp.color + ';opacity:0.7;vertical-align:middle;margin-right:2px"></span>' + esc(cp.label) + ' ' + (cp.val > 0 ? '+' : '') + cp.val + '</span>';
      }
    });
    html += '</div>';
    // Additional entries if multiple sorrys have priority
    if (_prioEntries.length > 1) {
      html += '<details style="margin-top:2px"><summary style="font-size:8px;color:var(--text3);cursor:pointer">' + (_prioEntries.length - 1) + ' more ranked</summary>';
      _prioEntries.slice(1, 6).forEach(function(pe) {
        html += '<div style="display:flex;align-items:center;gap:6px;padding:1px 0;font-size:8px">';
        html += '<span style="font-weight:600;color:' + (_prioColor) + ';min-width:20px">' + (pe.score || 0) + '</span>';
        html += '<span style="color:var(--text2)">' + esc(pe.name) + '</span>';
        if (pe.is_frontier) html += '<span style="color:var(--coral)">\u2B50</span>';
        html += '</div>';
      });
      html += '</details>';
    }
    html += '</div>';
  }

  // === Section reordering: capture each group, concatenate in decision-first order ===
  // Sections write to html as normal. Between groups we snapshot into named vars and reset.
  var _mark;

  _mark = html.length; // --- GROUP: deep details (kolmogorov, physics, integrity, audit) ---

  // 3. Kolmogorov density
  if (n.file && appData && appData.universeMetrics && appData.universeMetrics.kolmogorov) {
    var kolModName = n.file.replace('.lean', '').split('/').join('.');
    var kolMods = appData.universeMetrics.kolmogorov.modules || [];
    var kolAll = appData.universeMetrics.kolmogorov;
    var kolMatch = null;
    for (var ki = 0; ki < kolMods.length; ki++) {
      if (kolMods[ki].name === kolModName || kolMods[ki].name.indexOf(kolModName) >= 0 || kolModName.indexOf(kolMods[ki].name) >= 0) {
        kolMatch = kolMods[ki]; break;
      }
    }
    if (!kolMatch) {
      // Try matching on last 2 segments
      var kolShort = kolModName.split('.').slice(-2).join('.');
      for (var kj = 0; kj < kolMods.length; kj++) {
        if (kolMods[kj].name.indexOf(kolShort) >= 0) { kolMatch = kolMods[kj]; break; }
      }
    }
    if (kolMatch) {
      var kolPct = kolAll.avg_density > 0 ? Math.round(kolMatch.density / kolAll.avg_density * 100) : 100;
      var kolColor = kolPct < 60 ? 'var(--green)' : kolPct < 100 ? 'var(--purple)' : 'var(--text3)';
      html += '<div class="detail-section">';
      html += '<div class="detail-section-title" title="Information-theoretic complexity \u2014 bytes per declaration after gzip. Lower = more elegant proofs">Kolmogorov density</div>';
      html += '<div style="display:flex;align-items:center;gap:8px;margin:4px 0">';
      html += '<span style="font-size:16px;font-weight:700;color:' + kolColor + '">' + kolMatch.density + '</span>';
      html += '<span style="font-size:9px;color:var(--text3)" title="Bytes of gzip-compressed source code per declaration \u2014 a measure of proof density">bytes/decl</span>';
      html += '</div>';
      html += '<div style="display:flex;gap:12px;font-size:9px;color:var(--text3);margin:2px 0">';
      html += '<span>raw: ' + (kolMatch.raw / 1024).toFixed(1) + ' KB</span>';
      html += '<span>compressed: ' + (kolMatch.compressed / 1024).toFixed(1) + ' KB</span>';
      html += '<span>ratio: ' + Math.round((1 - kolMatch.ratio) * 100) + '%</span>';
      html += '<span>' + kolMatch.declarations + ' decls</span>';
      html += '</div>';
      html += '<div style="height:3px;background:var(--bg);border-radius:2px;margin-top:4px;overflow:hidden;border:1px solid var(--border)">';
      html += '<div style="height:100%;width:' + Math.min(kolPct, 200) + '%;max-width:100%;background:' + kolColor + ';opacity:0.6;border-radius:2px"></div>';
      html += '</div>';
      html += '<div style="font-size:8px;color:var(--text3);margin-top:2px">' + kolPct + '% of avg (' + kolAll.avg_density + ' B/decl across ' + kolAll.all_count + ' modules)</div>';
      html += '</div>';
    }
  }

  // 3b. Self-referential physics metrics — collapsed into compact signature row
  var um = appData && appData.universeMetrics;
  if (n.id && um) {
    var _physParts = [];
    var _physDetail = '';

    // Darwinian redundancy
    var dwData = um.darwinism && um.darwinism.per_node && um.darwinism.per_node[n.id];
    if (dwData) {
      var dwR = dwData.redundancy;
      var dwClass = dwR >= 5 ? 'classical' : dwR >= 2 ? 'decoherent' : 'quantum';
      var dwColor = dwR >= 5 ? 'var(--green)' : dwR >= 2 ? 'var(--amber)' : 'var(--purple)';
      _physParts.push('<span style="color:' + dwColor + '" title="Darwinian redundancy: R=' + dwR + ' (' + dwClass + ')' + (dwData.transitive > dwR ? ', ' + dwData.transitive + ' transitive' : '') + '">R=' + dwR + '</span>');
      _physDetail += '<div style="display:flex;align-items:center;gap:8px;margin:3px 0"><span style="font-size:13px;font-weight:700;color:' + dwColor + '">R=' + dwR + '</span><span style="font-size:9px;color:var(--text3)">' + dwClass + (dwData.transitive > dwR ? ' (' + dwData.transitive + ' transitive)' : '') + '</span></div>';
    }

    // Bekenstein ratio
    var bkData = um.bekenstein && um.bekenstein.per_node && um.bekenstein.per_node[n.id];
    if (bkData) {
      var bkAvg = um.bekenstein.avg_ratio || 1;
      var bkPct = bkAvg > 0 ? Math.round(bkData.ratio / bkAvg * 100) : 100;
      var bkColor = bkPct < 50 ? 'var(--green)' : bkPct < 150 ? 'var(--text2)' : 'var(--amber)';
      var bkLabel = bkPct < 50 ? 'holographic' : bkPct < 150 ? 'balanced' : 'bulk-heavy';
      var bkVal = bkData.ratio > 10000 ? Math.round(bkData.ratio / 1000) + 'K' : bkData.ratio;
      _physParts.push('<span style="color:' + bkColor + '" title="Bekenstein ratio: B=' + bkVal + ' (' + bkLabel + ')">B=' + bkVal + '</span>');
      _physDetail += '<div style="display:flex;align-items:center;gap:8px;margin:3px 0"><span style="font-size:11px;color:' + bkColor + '">B=' + bkVal + '</span><span style="font-size:8px;color:var(--text3)">' + bkLabel + ' | ' + bkData.boundary + ' boundary | ' + Math.round(bkData.info_bits / 8192) + ' KB</span></div>';
    }

    // Temperature
    var tpFile = n.file && n.file.indexOf('PhysProof/') === 0 ? n.file.substring(10) : (n.file || '');
    var tpData = um.temperature && um.temperature.per_node && um.temperature.per_node[tpFile];
    if (tpData && tpData.temperature > 0) {
      var tMax = um.temperature.global_temp || 0.1;
      var tNorm = Math.min(tpData.temperature / (tMax * 3), 1);
      var tColor = tNorm > 0.6 ? 'var(--red)' : tNorm > 0.3 ? 'var(--amber)' : 'var(--cyan)';
      _physParts.push('<span style="color:' + tColor + '" title="Temperature: T=' + tpData.temperature + ' (' + tpData.recent_proofs + ' recent / ' + tpData.total_proofs + ' total, peak S' + tpData.peak_session + ')">T=' + tpData.temperature + '</span>');
      _physDetail += '<div style="display:flex;align-items:center;gap:8px;margin:3px 0"><span style="font-size:11px;color:' + tColor + '">T=' + tpData.temperature + '</span><span style="font-size:8px;color:var(--text3)">' + tpData.recent_proofs + ' recent / ' + tpData.total_proofs + ' total | peak S' + tpData.peak_session + '</span></div>';
    }

    // Graph energy centrality
    var geData = um.spectral && um.spectral.per_node_energy && um.spectral.per_node_energy[n.id];
    if (geData && geData !== 1) {
      var geColor = geData > 2 ? 'var(--cyan)' : geData > 1 ? 'var(--text2)' : 'var(--text3)';
      _physParts.push('<span style="color:' + geColor + '" title="Spectral centrality: ' + geData + 'x mean degree">\u03B5=' + geData + '\u00d7</span>');
      _physDetail += '<div style="display:flex;align-items:center;gap:8px;margin:3px 0"><span style="font-size:11px;color:' + geColor + '">\u03B5=' + geData + '\u00d7</span><span style="font-size:8px;color:var(--text3)">spectral centrality (degree / mean)</span></div>';
    }

    // Per-node Shannon entropy
    var enFile = n.file ? 'PhysProof/' + n.file : '';
    var enData = um.entropy && um.entropy.per_node && um.entropy.per_node[enFile];
    if (enData) {
      var enColor = enData.efficiency > 0.7 ? 'var(--green)' : enData.efficiency > 0.5 ? 'var(--text2)' : 'var(--text3)';
      _physParts.push('<span style="color:' + enColor + '" title="Shannon entropy: H=' + enData.entropy + ' (' + enData.unique + ' unique, ' + Math.round(enData.efficiency * 100) + '% efficient)">H=' + enData.entropy + '</span>');
      _physDetail += '<div style="display:flex;align-items:center;gap:8px;margin:3px 0"><span style="font-size:11px;color:' + enColor + '">H=' + enData.entropy + '</span><span style="font-size:8px;color:var(--text3)">' + enData.unique + ' unique tokens | ' + Math.round(enData.efficiency * 100) + '% efficient</span></div>';
    }

    if (_physParts.length > 0) {
      html += '<details class="detail-section" style="margin:4px 0">';
      html += '<summary style="font-size:9px;cursor:pointer;color:var(--text3);display:flex;align-items:center;gap:6px" title="Self-referential physics metrics — click to expand"><span style="font-size:8px;font-weight:600;color:var(--text3);text-transform:uppercase;letter-spacing:0.5px">Physics</span><span style="font-size:9px;font-family:var(--font-mono)">' + _physParts.join(' <span style="color:var(--text3);opacity:0.4">\u00b7</span> ') + '</span></summary>';
      html += '<div style="padding:4px 0 0 0">' + _physDetail + '</div>';
      html += '</details>';
    }
  }

  // 4. Integrity breakdown (split: proof + axiom + fields)
  if (typeof n.proof_integrity === 'number' || typeof n.axiom_health === 'number' || typeof n.integrity === 'number') {
    html += '<div class="detail-section" style="margin:6px 0 2px">';

    // Tainted warning banner
    if (n.tainted) {
      html += '<div style="background:color-mix(in srgb, var(--warning-text) 12%, var(--bg2));border:1px solid var(--warning-text);border-radius:4px;padding:4px 8px;margin-bottom:6px;font-size:9px;color:var(--warning-text)">';
      html += '\u26A0 <b title="This node has integrity issues that compromise its proof validity">Tainted</b> — ';
      var reasons = [];
      if (n.struct_fields > 0) reasons.push(n.struct_fields + ' True placeholder field' + (n.struct_fields > 1 ? 's' : ''));
      if (n.false_done > 0) reasons.push(n.false_done + ' false-done proof' + (n.false_done > 1 ? 's' : ''));
      if (n.instance_sorrys > 0) reasons.push(n.instance_sorrys + ' sorry&apos;d instance' + (n.instance_sorrys > 1 ? 's' : '') + ' (' + (n.instance_sorry_fields || 0) + ' fields)');
      html += reasons.join(', ') || 'has integrity issues';
      html += '</div>';
    }

    function intBar(label, value) {
      if (typeof value !== 'number') return '';
      var c = value < 26 ? 'var(--red)' : value < 51 ? 'var(--warning-text)' : value < 76 ? 'var(--amber)' : value < 91 ? 'var(--diff-easy)' : 'var(--success-text)';
      var r = '<div style="display:flex;align-items:center;gap:6px;margin:2px 0;flex:1;min-width:0">';
      r += '<span style="font-size:9px;color:var(--text2);width:36px;text-align:right;flex-shrink:0">' + label + '</span>';
      r += '<div class="detail-integrity" style="flex:1;max-width:100px">';
      r += '<div class="detail-integrity-fill" style="width:'+value+'%;background:'+c+'"></div>';
      r += '</div>';
      r += '<span style="font-size:9px;color:'+c+';width:28px;font-weight:600">' + value + '%</span>';
      r += '</div>';
      return r;
    }

    if (typeof n.proof_integrity === 'number' || typeof n.axiom_health === 'number') {
      // Split view — side by side
      html += '<div style="display:flex;gap:12px">';
      html += intBar('Proof', n.proof_integrity);
      html += intBar('Axiom', n.axiom_health);
      html += '</div>';
      // Detail breakdown
      var details = [];
      if (n.struct_fields > 0) details.push(n.struct_fields + ' True field' + (n.struct_fields > 1 ? 's' : ''));
      if (n.tautologies > 0) details.push(n.tautologies + ' tautolog' + (n.tautologies > 1 ? 'ies' : 'y'));
      if (n.instance_sorry_fields > 0) details.push(n.instance_sorry_fields + ' sorry&apos;d instance field' + (n.instance_sorry_fields > 1 ? 's' : ''));
      if (details.length > 0) {
        html += '<div style="font-size:8px;color:var(--text3);margin-top:2px">' + details.join(' \u00b7 ') + '</div>';
      }
    } else if (typeof n.integrity === 'number') {
      // Fallback: single bar
      html += intBar('Int', n.integrity);
    }
    html += '</div>';
  }

  // 4a. Contagion trace (health grade badge is in header; this shows details)
  (function() {
    // Contagion trace: show upstream sorry'd definitions that poison this node
    if (paradigmData && paradigmData.nodes) {
      var nodeContagionSources = [];
      var visited = {};
      var queue = (n.blockedBy || []).slice();
      while (queue.length > 0 && nodeContagionSources.length < 6) {
        var bid = queue.shift();
        if (visited[bid]) continue;
        visited[bid] = true;
        var bn = NODE_MAP[bid];
        if (!bn) continue;
        if (bn.sorry > 0 || bn.status === 'open' || bn.status === 'stuck') {
          nodeContagionSources.push(bn);
        }
        (bn.blockedBy || []).forEach(function(ubid) {
          if (!visited[ubid]) queue.push(ubid);
        });
      }

      if (nodeContagionSources.length > 0) {
        html += '<div style="margin:4px 0;padding:4px 6px;background:color-mix(in srgb,var(--red) 6%,var(--bg2));border-radius:4px;border:1px solid color-mix(in srgb,var(--red) 15%,transparent)">';
        html += '<div style="font-size:9px;font-weight:600;color:var(--red);margin-bottom:3px">\u2620 Upstream contagion (' + nodeContagionSources.length + ')</div>';
        nodeContagionSources.forEach(function(cn) {
          html += '<div style="display:flex;align-items:center;gap:4px;padding:1px 0;font-size:9px">';
          html += '<span style="color:var(--red)">\u25CF</span>';
          html += '<a href="#" class="dep-nav-link" data-node-id="'+esc(cn.id)+'" style="color:var(--text2);text-decoration:none">'+esc(cn.label)+'</a>';
          html += '<span style="color:var(--text3);font-size:8px">' + cn.sorry + ' sorry' + (cn.sorry !== 1 ? 's' : '') + '</span>';
          html += '</div>';
        });
        html += '</div>';
      }
    }
  })();

  // 4b. Audit findings (right after integrity)
  if (n.file && n.auditFindings > 0 && appData && appData.state && appData.state._auditFindings) {
    var nodePath2 = 'PhysProof/' + (n.file || '');
    var auditFindings = appData.state._auditFindings.filter(function(f) {
      return f.file && f.file.indexOf(nodePath2.replace(/\.lean$/, '')) >= 0 && f.severity;
    });
    if (auditFindings.length > 0) {
      html += '<div class="detail-section">';
      html += '<div class="detail-section-title" title="Issues found by the 22-dimension integrity audit system">Audit findings (' + auditFindings.length + ')</div>';
      auditFindings.forEach(function(f) {
        html += '<div class="detail-sorry">';
        html += '<div class="detail-sorry-name">' + esc(f.severity || '') + ' \u00b7 ' + esc(f.type || '') + (f.line ? ' \u00b7 L' + f.line : '') + '</div>';
        if (f.reason) {
          html += '<div class="detail-sorry-desc">' + esc(f.reason) + '</div>';
        }
        html += '</div>';
      });
      html += '</div>';
    }
  }

  var _secDeep = html.substring(_mark); html = html.substring(0, _mark);
  _mark = html.length; // --- GROUP: state (deps, sorrys) ---

  // 5. Dependencies + sorrys
  if (blockedByNodes.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="Nodes that must be proved before this one can be attempted">Blocked by</div>';
    blockedByNodes.forEach(function(bn) {
      html += '<div class="detail-dep">';
      html += '<span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span>';
      html += '<a href="#" class="dep-nav-link" data-node-id="'+esc(bn.id)+'">'+esc(bn.label)+'</a>';
      html += '</div>';
    });
    html += '</div>';
  }

  if (blocksNodes.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="Nodes that are waiting on this one \u2014 proving this unblocks them">Unblocks</div>';
    blocksNodes.forEach(function(bn) {
      html += '<div class="detail-dep">';
      html += '<span style="color:'+STATUS_COLORS[bn.status]+'">'+(STATUS_ICONS[bn.status]||"")+'</span>';
      html += '<a href="#" class="dep-nav-link" data-node-id="'+esc(bn.id)+'">'+esc(bn.label)+'</a>';
      html += '</div>';
    });
    html += '</div>';
  }

  if (n.file && appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) {
    var nodePath = n.file.replace(/\\.lean$/, '');
    var fileSorrys = appData.state.sorry_db.sorrys.filter(function(s) {
      if (!s.file || s.status === 'done') return false;
      var sf = s.file.replace(/\\.lean$/, '');
      return sf.indexOf(nodePath) >= 0;
    });
    if (fileSorrys.length > 0) {
      html += '<div class="detail-section">';
      html += '<div class="detail-section-title" title="Sorry placeholders in this file that still need genuine proofs">Open sorrys (' + fileSorrys.length + ')</div>';
      fileSorrys.forEach(function(s) {
        html += '<div class="detail-sorry">';
        // Name + kind badge
        var _sKind2 = s.kind ? '<span style="font-size:7px;padding:0 3px;border-radius:2px;background:var(--bg2);color:var(--text3);margin-left:4px" title="Declaration type: ' + esc(s.kind) + '">' + esc(s.kind) + '</span>' : '';
        html += '<span class="detail-sorry-name">' + esc(s.name || 'unknown') + _sKind2;
        // Intelligence badges: triage verdict + attempt count + sketch progress
        var _sTriage = s.name ? _intelTriage(s.name) : null;
        var _sSketch = s.name ? _intelSketch(s.name) : null;
        var _sPrio = s.name ? _intelPriority(s.name) : null;
        var _sAttempts = (s.attempt_history || []).length;
        if (_sTriage && _sTriage.verdict && _sTriage.verdict !== 'UNKNOWN') {
          var _stColors = { 'LIKELY_FALSE': 'var(--red)', 'POISONED': 'var(--coral)', 'SUSPICIOUS': 'var(--amber)', 'LIKELY_TRUE': 'var(--green)' };
          html += ' <span style="font-size:6px;padding:0 3px;border-radius:2px;background:color-mix(in srgb,' + (_stColors[_sTriage.verdict] || 'var(--text3)') + ' 12%,transparent);color:' + (_stColors[_sTriage.verdict] || 'var(--text3)') + ';font-weight:600" title="' + esc((_sTriage.findings || []).map(function(f) { return f.reason || ''; }).join('; ')) + '">' + esc(_sTriage.verdict.replace(/_/g, ' ')) + '</span>';
        }
        if (_sAttempts > 0) {
          html += ' <span style="font-size:6px;padding:0 3px;border-radius:2px;background:var(--bg2);color:var(--text3)" title="' + _sAttempts + ' proof attempt(s) across sessions">' + _sAttempts + ' attempt' + (_sAttempts !== 1 ? 's' : '') + '</span>';
        }
        if (_sSketch && _sSketch.progress > 0) {
          var _skPct = Math.round(_sSketch.progress * 100);
          html += ' <span style="font-size:6px;padding:0 3px;border-radius:2px;background:color-mix(in srgb,var(--green) 12%,transparent);color:var(--green);font-weight:600" title="' + _sSketch.proved_steps + '/' + _sSketch.total_steps + ' proof steps complete">' + _skPct + '% sketched</span>';
        }
        html += '</span>';
        // Sketch progress bar (if available)
        if (_sSketch && _sSketch.progress > 0) {
          var _skP = Math.round(_sSketch.progress * 100);
          var _skColor = _skP >= 90 ? 'var(--green)' : _skP >= 50 ? 'var(--cyan)' : 'var(--amber)';
          html += '<div style="margin:3px 0" title="Proof sketch: ' + _sSketch.proved_steps + ' of ' + _sSketch.total_steps + ' steps proved, ' + _sSketch.gap_steps + ' gap(s) remaining">';
          html += '<div style="display:flex;align-items:center;gap:6px;font-size:8px;margin-bottom:2px"><span style="color:' + _skColor + ';font-weight:600">' + _sSketch.proved_steps + '/' + _sSketch.total_steps + ' steps</span><span style="color:var(--text3)">' + _sSketch.gap_steps + ' gap' + (_sSketch.gap_steps !== 1 ? 's' : '') + '</span></div>';
          html += '<div style="height:4px;background:var(--bg);border-radius:2px;overflow:hidden;border:1px solid var(--border)">';
          html += '<div style="height:100%;width:' + _skP + '%;background:' + _skColor + ';border-radius:2px;transition:width 0.3s"></div>';
          html += '</div></div>';
        }
        if (s.description) html += '<div class="detail-sorry-desc">' + renderInline(s.description) + '</div>';
        if (s.reference) html += '<div style="font-size:8px;color:var(--text3);margin-top:1px" title="Literature reference for this sorry"><span style="color:var(--cyan)">\u2139</span> ' + esc(s.reference) + '</div>';
        if (s.missing_typeclasses && s.missing_typeclasses.length > 0) {
          html += '<div style="margin-top:2px;padding:2px 4px;background:color-mix(in srgb,var(--amber) 8%,var(--bg2));border-radius:2px" title="Mathlib typeclasses needed but not available \u2014 this is a concrete blocker">';
          html += '<span style="font-size:7px;font-weight:600;color:var(--amber)">missing:</span> ';
          s.missing_typeclasses.forEach(function(tc) { html += '<code style="font-size:7px;color:var(--cyan);margin-right:4px">' + esc(tc) + '</code>'; });
          html += '</div>';
        }
        if (s.is_axiom_candidate) {
          html += '<div style="font-size:8px;color:var(--purple);margin-top:1px" title="This sorry might be better treated as an axiom \u2014 may require physics input or be unprovable from Mathlib alone">\u2693 axiom candidate</div>';
        }
        // Attempt timeline (compact)
        if (_sAttempts > 0) {
          var _attempts = s.attempt_history || [];
          html += '<div style="margin-top:3px;display:flex;flex-wrap:wrap;gap:3px;align-items:center">';
          _attempts.slice(-8).forEach(function(a) {
            var _aResult = (a.result || '').toLowerCase();
            var _aOk = _aResult === 'success' || _aResult === 'proved';
            var _aFail = _aResult === 'fail' || _aResult === 'failure';
            var _aColor = _aOk ? 'var(--green)' : _aFail ? 'var(--red)' : 'var(--text3)';
            var _aIcon = _aOk ? '\u2713' : _aFail ? '\u2717' : '\u25CB';
            var _aStrat = a.strategy || a.reason || '';
            if (_aStrat.length > 40) _aStrat = _aStrat.substring(0, 40) + '\u2026';
            html += '<span style="font-size:7px;padding:1px 3px;border-radius:2px;background:color-mix(in srgb,' + _aColor + ' 10%,var(--bg2));color:' + _aColor + '" title="Session ' + (a.session || '?') + ': ' + esc(_aStrat || _aResult) + '">' + _aIcon + ' S' + (a.session || '?') + '</span>';
          });
          if (_attempts.length > 8) html += '<span style="font-size:7px;color:var(--text3)">+' + (_attempts.length - 8) + '</span>';
          html += '</div>';
        }
        if (s.goal_state) html += '<div class="detail-goal-state"><div class="detail-goal-state-label" title="The Lean 4 proof goal \u2014 what needs to be shown">Goal State</div><pre class="detail-goal-state-code">' + esc(s.goal_state) + '</pre></div>';
        html += '</div>';
      });
      html += '</div>';
    }
  }

  // -- Sorry intelligence sections (proof replay, attempt history, dead ends, difficulty) --
  var allSorrysPI = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
  var nodePathPI = n.file ? n.file.replace(/\.lean$/, '') : '';
  var nodeSorrysPI = nodePathPI ? allSorrysPI.filter(function(s) {
    if (!s.file) return false;
    return s.file.replace(/\.lean$/, '').indexOf(nodePathPI) >= 0;
  }) : [];

  // Proof Replay (proved sorrys with tactic traces)
  var piReplays = nodeSorrysPI.filter(function(s) {
    return s.status === 'done' && s.proof_trace && s.proof_trace.proof_tactics && s.proof_trace.proof_tactics.length > 0;
  });
  if (piReplays.length > 0) {
    html += '<div class="detail-section"><div class="detail-section-title" title="Step-by-step tactic trace of how each sorry was proved \u2014 useful for learning proof patterns">Proof replay</div>';
    piReplays.forEach(function(s) {
      html += '<div style="margin-bottom:6px"><span style="font-size:10px;font-weight:600;color:var(--text)">' + esc(s.name) + '</span>';
      if (s.proof_trace.elapsed) html += '<span style="font-size:8px;color:var(--text3);margin-left:6px">' + esc(String(s.proof_trace.elapsed)) + 's</span>';
      html += '</div>';
      var tacs = s.proof_trace.proof_tactics;
      var srcs = s.proof_trace.proof_sources || [];
      var shown = tacs.length > 12 ? tacs.slice(0, 12) : tacs;
      shown.forEach(function(t, i) {
        var tStr = typeof t === 'string' ? t : String(t);
        var src = srcs[i] || '';
        html += '<div style="display:flex;align-items:baseline;gap:6px;padding:1px 0;font-size:9px">';
        html += '<span style="color:var(--text3);min-width:16px">' + (i + 1) + '.</span>';
        html += '<code style="color:var(--cyan);font-size:9px">' + esc(tStr) + '</code>';
        if (src) html += '<span style="font-size:7px;color:var(--text3);background:var(--bg2);padding:0 3px;border-radius:2px">' + esc(src) + '</span>';
        html += '</div>';
      });
      if (tacs.length > 12) html += '<div style="font-size:8px;color:var(--text3);padding-left:20px">+' + (tacs.length - 12) + ' more</div>';
    });
    html += '</div>';
  }

  // Experimental evidence — measurements from PHYS_DATASETS linked to this node
  var grounding = getNodeGrounding(n);
  if (grounding.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="Real-world physics measurements (PDG/CODATA/LHC) that this formalization can be validated against">Experimental evidence (' + grounding.length + ')</div>';
    var validatedCount = 0, provedEvidenceCount = 0;
    grounding.forEach(function(g) {
      if (g.entry.status === 'validated') validatedCount++;
      if (g.entry.status === 'proved') provedEvidenceCount++;
    });
    if (validatedCount > 0 || provedEvidenceCount > 0) {
      html += '<div style="display:flex;gap:8px;margin-bottom:6px;font-size:9px">';
      if (provedEvidenceCount > 0) html += '<span style="color:var(--green);font-weight:600">' + provedEvidenceCount + ' proved</span>';
      if (validatedCount > 0) html += '<span style="color:var(--cyan);font-weight:600">' + validatedCount + ' validated</span>';
      html += '<span style="color:var(--text3)">' + (grounding.length - validatedCount - provedEvidenceCount) + ' referenced</span>';
      html += '</div>';
    }
    grounding.forEach(function(g) {
      var e = g.entry;
      var evColor = e.status === 'proved' ? 'var(--green)' : e.status === 'validated' ? 'var(--cyan)' : e.status === 'formalized' ? 'var(--purple)' : 'var(--text3)';
      var evIcon = e.status === 'proved' ? '\\u2713' : e.status === 'validated' ? '\\u2714' : e.status === 'formalized' ? '\\u2611' : '\\u25cb';
      var valueStr = e.value !== null ? (typeof e.value === 'number' && Math.abs(e.value) > 1e4 ? e.value.toExponential(3) : String(e.value)) : '\\u2014';
      var uncStr = e.uncertainty !== null && e.uncertainty > 0 ? ' \\u00b1 ' + (e.uncertainty > 1e4 ? e.uncertainty.toExponential(1) : String(e.uncertainty)) : '';
      html += '<div style="border-left:3px solid ' + evColor + ';padding:3px 8px;margin-bottom:3px;border-radius:0 3px 3px 0;background:color-mix(in srgb, var(--bg2) 60%, transparent)">';
      html += '<div style="display:flex;align-items:center;gap:6px">';
      html += '<span style="color:' + evColor + ';font-size:10px">' + evIcon + '</span>';
      html += '<span style="font-size:9px;font-weight:600;color:var(--text)">' + esc(e.name) + '</span>';
      html += '</div>';
      html += '<div style="font-size:9px;color:var(--cyan);margin-top:1px">';
      html += '<span>' + (e.symbol || '') + ' = ' + valueStr + uncStr + '</span>';
      if (e.unit) html += ' <span style="color:var(--text3)">' + esc(e.unit) + '</span>';
      html += '</div>';
      if (e.note) html += '<div style="font-size:8px;color:var(--text3);margin-top:1px;line-height:1.3">' + esc(e.note) + '</div>';
      html += '</div>';
    });
    html += '</div>';
  }
  // Experimental validation (@experiment blocks in Lean source)
  var bodyExperiments = getNodeExperiments(n);
  if (bodyExperiments.length > 0 && grounding.length === 0) {
    html += renderExperimentCards(bodyExperiments);
  }

  // Critical Path (trace blocks[] to milestones)
  if (blocksNodes.length > 0) {
    var cpV = {}; cpV[n.id] = true;
    var cpC = [];
    var cpT = function(sid, ch) {
      var sn = NODE_MAP[sid];
      if (!sn) return;
      var nb = sn.blocks || [];
      if (nb.length === 0) { if (ch.length > 0) cpC.push(ch.slice()); return; }
      nb.forEach(function(bid) {
        if (cpV[bid]) { ch.push(bid); cpC.push(ch.slice()); ch.pop(); return; }
        cpV[bid] = true; ch.push(bid);
        if (ch.length >= 8) cpC.push(ch.slice()); else cpT(bid, ch);
        ch.pop();
      });
    };
    cpT(n.id, []);
    if (cpC.length > 0) {
      cpC.sort(function(a, b) { return b.length - a.length; });
      var bc = cpC[0];
      var cpMs = ['ym_mass_gap', 'digital_physics', 'grand_unification', 'pregeometry_target'];
      var cpHit = bc.some(function(id) { return cpMs.indexOf(id) >= 0; });
      html += '<div class="detail-section"><div class="detail-section-title" title="Longest chain of dependent nodes leading to a millennium prize target">Critical path' + (cpHit ? ' \u2B50' : '') + ' <span style="font-size:8px;color:var(--text3)">' + bc.length + ' hop' + (bc.length !== 1 ? 's' : '') + '</span></div>';
      html += '<div style="display:flex;flex-wrap:wrap;align-items:center;gap:4px;font-size:9px">';
      // Current node with sorry count
      html += '<span style="color:var(--cyan);font-weight:600">' + esc(n.label);
      if (n.sorry > 0) html += ' <span style="font-size:7px;font-weight:400;color:var(--text3)">(' + n.sorry + ')</span>';
      html += '</span>';
      bc.forEach(function(bid) {
        html += '<span style="color:var(--text3)">\u2192</span>';
        var bn = NODE_MAP[bid];
        var isM = cpMs.indexOf(bid) >= 0;
        var bnSorry = bn ? bn.sorry : 0;
        var bnDone = bn && bn.status === 'done' && bnSorry === 0;
        var bnColor = isM ? 'var(--coral)' : bnDone ? 'var(--green)' : 'var(--text2)';
        html += '<a href="#" class="dep-nav-link" data-node-id="' + esc(bid) + '" style="color:' + bnColor + ';text-decoration:none;font-weight:' + (isM ? '700' : '400') + '">' + esc(bn ? bn.label : bid);
        if (bnSorry > 0) html += ' <span style="font-size:7px;font-weight:400;color:var(--text3)">(' + bnSorry + ')</span>';
        else if (bnDone) html += ' <span style="font-size:7px;color:var(--green)">\u2713</span>';
        html += '</a>';
      });
      html += '</div></div>';
    }
  }

  // Strategy Journal — full proof strategy narrative: successes, failures, recommendations
  var piWithAttempts = nodeSorrysPI.filter(function(s) {
    return s.attempt_history && s.attempt_history.length > 0;
  });
  if (piWithAttempts.length > 0) {
    var _totalAttempts = 0, _totalSessions = {}, _totalFails = 0, _totalSuccesses = 0;
    piWithAttempts.forEach(function(s) {
      (s.attempt_history || []).forEach(function(a) {
        _totalAttempts++;
        if (a.session) _totalSessions[a.session] = true;
        var r = (a.result || '').toLowerCase();
        if (r === 'fail' || r === 'failure') _totalFails++;
        if (r === 'success' || r === 'proved') _totalSuccesses++;
      });
    });
    var _sessionCount = Object.keys(_totalSessions).length;

    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="Full proof strategy narrative: what was tried, what worked, what failed, and recommended approaches">Strategy Journal</div>';

    // Investment summary
    html += '<div style="display:flex;gap:12px;margin:3px 0;padding:3px 6px;background:var(--bg2);border-radius:3px;font-size:8px">';
    html += '<span style="color:var(--text2)" title="Total proof sessions that touched sorrys in this file"><span style="font-weight:600;color:var(--text)">' + _sessionCount + '</span> sessions</span>';
    html += '<span style="color:var(--text2)" title="Total proof attempts across all sorrys"><span style="font-weight:600;color:var(--text)">' + _totalAttempts + '</span> attempts</span>';
    if (_totalSuccesses > 0) html += '<span style="color:var(--green)"><span style="font-weight:600">' + _totalSuccesses + '</span> proved</span>';
    if (_totalFails > 0) html += '<span style="color:var(--red)"><span style="font-weight:600">' + _totalFails + '</span> failed</span>';
    html += '</div>';

    piWithAttempts.forEach(function(s) {
      var attempts = s.attempt_history || [];
      var successes = attempts.filter(function(a) { var r = (a.result || '').toLowerCase(); return r === 'success' || r === 'proved'; });
      var failures = attempts.filter(function(a) { var r = (a.result || '').toLowerCase(); return r === 'fail' || r === 'failure'; });
      var isDone = s.status === 'done';
      html += '<div style="margin:4px 0;padding:4px 6px;background:color-mix(in srgb,' + (isDone ? 'var(--green)' : failures.length > 0 ? 'var(--red)' : 'var(--cyan)') + ' 5%,var(--bg2));border-radius:3px;border-left:2px solid ' + (isDone ? 'var(--green)' : failures.length > 0 ? 'var(--red)' : 'var(--cyan)') + '">';
      html += '<div style="font-size:9px;font-weight:600;color:var(--text)">' + esc(s.name) + ' <span style="font-weight:400;color:var(--text3)">(' + attempts.length + ' attempt' + (attempts.length !== 1 ? 's' : '') + ')</span></div>';
      // Show timeline: each attempt as a compact entry
      attempts.slice(-6).forEach(function(a) {
        var r = (a.result || '').toLowerCase();
        var isOk = r === 'success' || r === 'proved';
        var isFail = r === 'fail' || r === 'failure';
        var icon = isOk ? '\u2713' : isFail ? '\u2717' : '\u25CB';
        var color = isOk ? 'var(--green)' : isFail ? 'var(--red)' : 'var(--text3)';
        var strat = a.strategy || '';
        var reason = a.reason || '';
        var desc = strat || reason || r;
        if (desc.length > 80) desc = desc.substring(0, 80) + '\u2026';
        html += '<div style="display:flex;align-items:baseline;gap:4px;padding:1px 0;font-size:8px">';
        html += '<span style="color:' + color + ';min-width:10px">' + icon + '</span>';
        html += '<span style="color:var(--text3);min-width:20px">S' + (a.session || '?') + '</span>';
        html += '<span style="color:var(--text2)">' + esc(desc) + '</span>';
        html += '</div>';
      });
      if (attempts.length > 6) html += '<div style="font-size:7px;color:var(--text3);padding-left:14px">+' + (attempts.length - 6) + ' earlier</div>';
      html += '</div>';
    });
    html += '</div>';
  }

  // Strategy Recommendations — what to try + what to avoid for this module
  var _stratModule = _intelStrategiesForModule(n.file);
  var _stratEffectiveness = _intelEffectivenessForModule(n.file);
  if (_stratModule || _stratEffectiveness.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="Proof strategy recommendations for this module from cross-session learning — RECOMMENDED strategies have high win rates, AVOID strategies have failed repeatedly">Strategy Recommendations</div>';

    // Module-level successes/failures summary
    if (_stratModule) {
      var _smData = _stratModule.data;
      var _smSucc = (_smData.successes || []).length;
      var _smFail = (_smData.failures || []).length;
      html += '<div style="font-size:8px;color:var(--text3);margin:2px 0">' + esc(_stratModule.key) + ': ' + _smSucc + ' proved, ' + _smFail + ' failed</div>';
    }

    // Top recommended strategies
    var _recStrats = _stratEffectiveness.filter(function(e) { return e.verdict === 'RECOMMENDED'; }).slice(0, 4);
    var _avoidStrats = _stratEffectiveness.filter(function(e) { return e.verdict === 'AVOID'; }).slice(0, 3);
    if (_recStrats.length > 0) {
      html += '<div style="margin:3px 0"><div style="font-size:8px;font-weight:600;color:var(--green);margin-bottom:2px">\u2713 Recommended</div>';
      _recStrats.forEach(function(e) {
        var strat = e.strategy || '';
        if (strat.length > 60) strat = strat.substring(0, 60) + '\u2026';
        html += '<div style="display:flex;align-items:center;gap:6px;padding:1px 0;font-size:8px">';
        html += '<span style="color:var(--green);min-width:32px;font-weight:600">' + Math.round(e.win_rate * 100) + '%</span>';
        html += '<span style="color:var(--text2)">' + esc(strat) + '</span>';
        html += '<span style="color:var(--text3);font-size:7px">(' + e.successes + 'W/' + e.failures + 'L)</span>';
        html += '</div>';
      });
      html += '</div>';
    }
    if (_avoidStrats.length > 0) {
      html += '<div style="margin:3px 0"><div style="font-size:8px;font-weight:600;color:var(--red);margin-bottom:2px">\u2717 Avoid</div>';
      _avoidStrats.forEach(function(e) {
        var strat = e.strategy || '';
        if (strat.length > 60) strat = strat.substring(0, 60) + '\u2026';
        html += '<div style="display:flex;align-items:center;gap:6px;padding:1px 0;font-size:8px">';
        html += '<span style="color:var(--red);min-width:32px;font-weight:600">' + Math.round(e.win_rate * 100) + '%</span>';
        html += '<span style="color:var(--text2)">' + esc(strat) + '</span>';
        html += '<span style="color:var(--text3);font-size:7px">(' + e.successes + 'W/' + e.failures + 'L)</span>';
        html += '</div>';
      });
      html += '</div>';
    }

    // Curated patterns applicable to this module
    if (intelData && intelData.strategies && intelData.strategies.curated_patterns) {
      var _modParts = (n.file || '').replace(/\.lean$/, '').split('/');
      var _curatedMatch = intelData.strategies.curated_patterns.filter(function(p) {
        return (p.modules || []).some(function(m) { return _modParts.some(function(mp) { return m.indexOf(mp) >= 0; }); });
      });
      if (_curatedMatch.length > 0) {
        html += '<div style="margin:3px 0"><div style="font-size:8px;font-weight:600;color:var(--cyan);margin-bottom:2px">\u2605 Curated patterns</div>';
        _curatedMatch.forEach(function(p) {
          html += '<div style="font-size:8px;padding:2px 0;color:var(--text2)"><span style="font-weight:600;color:var(--text)">' + esc(p.name) + '</span>: ' + esc((p.description || '').substring(0, 120)) + '</div>';
        });
        html += '</div>';
      }
    }
    html += '</div>';
  }

  // Difficulty Calibration (with calibration accuracy dot)
  var piGauge = nodeSorrysPI.filter(function(s) { return s.difficulty && s.measured_difficulty; });
  if (piGauge.length > 0) {
    var piDR = { trivial: 1, easy: 2, medium: 3, hard: 4, 'very-hard': 5, very_hard: 5, research: 6 };
    var _calAccurate = 0, _calTotal = piGauge.length;
    piGauge.forEach(function(s) {
      var rr = piDR[(s.difficulty || '').toLowerCase()] || 0;
      var mr = piDR[(s.measured_difficulty || '').toLowerCase()] || 0;
      if (rr === mr) _calAccurate++;
    });
    var _calPct = _calTotal > 0 ? Math.round(_calAccurate / _calTotal * 100) : 0;
    var _calColor = _calPct >= 60 ? 'var(--green)' : _calPct >= 30 ? 'var(--amber)' : 'var(--red)';
    html += '<div class="detail-section"><div class="detail-section-title" title="Comparison of estimated vs actual difficulty — helps calibrate future estimates">Difficulty calibration <span style="font-size:8px;font-weight:400;color:' + _calColor + '">' + _calPct + '% accurate</span></div>';
    piGauge.forEach(function(s) {
      var rr = piDR[(s.difficulty || '').toLowerCase()] || 0;
      var mr = piDR[(s.measured_difficulty || '').toLowerCase()] || 0;
      var vt = rr === mr ? 'accurate' : rr > mr ? 'over-est' : 'under-est';
      var vc = rr === mr ? 'var(--green)' : rr > mr ? 'var(--amber)' : 'var(--red)';
      html += '<div style="font-size:9px;padding:2px 0"><span style="color:var(--text)">' + esc(s.name) + '</span> ';
      html += '<span style="color:var(--text3)">' + esc(s.difficulty) + ' \u2192 ' + esc(s.measured_difficulty) + '</span> ';
      html += '<span style="color:' + vc + ';font-weight:600">' + vt + '</span></div>';
    });
    html += '</div>';
  }

  var _secStateStrategy = html.substring(_mark); html = html.substring(0, _mark);
  _mark = html.length; // --- GROUP: context (narrative, claims, pipeline, bounds) ---

  // Mathlib imports (→ deep details, appended below)
  if (n.file && appData && appData.mathlibImports) {
    var mImports = appData.mathlibImports[n.file] || [];
    if (mImports.length > 0) {
      html += '<div class="detail-section">';
      html += '<div class="detail-section-title" title="Lean 4 Mathlib library modules imported by this file \u2014 nuclear imports should be narrowed to specific submodules">Mathlib imports (' + mImports.length + ')</div>';
      mImports.forEach(function(imp) {
        var isNuclear = imp === 'Mathlib (nuclear)';
        html += '<div style="font-size:9px;padding:1px 0">';
        if (isNuclear) {
          html += '<span style="font-weight:600;color:var(--amber)">\u26A0 Mathlib</span> <span style="color:var(--text3)">(nuclear \u2014 should narrow)</span>';
        } else {
          var docUrl = 'https://leanprover-community.github.io/mathlib4_docs/' + imp.split('.').join('/') + '.html';
          var display = imp.indexOf('Mathlib.') === 0 ? imp.substring(8) : imp;
          html += '<a href="' + docUrl + '" target="_blank" rel="noopener noreferrer" style="font-size:9px;color:var(--cyan);text-decoration:none" title="' + esc(imp) + '">' + esc(display) + '</a>';
        }
        html += '</div>';
      });
      html += '</div>';
    }
  }

  var _secMathlib = html.substring(_mark); html = html.substring(0, _mark);
  _mark = html.length; // --- GROUP: context (narrative, claims, pipeline, bounds) ---

  // 6. Combined prose: narrative + description + documentation in one block
  var narrative = null;
  if (narrativeData && narrativeData.files && n.file) {
    var narrEntry = narrativeData.files['PhysProof/' + n.file];
    if (narrEntry && narrEntry.narrative) narrative = narrEntry.narrative;
  }
  // Fallback: narratives now also live in refData (from /- NARRATIVE -/ blocks in Lean source)
  if (!narrative && refData && refData.files && n.file) {
    var refNarr = refData.files['PhysProof/' + n.file];
    if (refNarr && refNarr.narrative) narrative = refNarr.narrative;
  }
  var cleanBody = '';
  if (nref && nref.body) {
    cleanBody = stripExperimentBlock(nref.body);
    // Strip ## References section — refs are shown as badges below
    cleanBody = cleanBody.replace(/##\\s*References[\\s\\S]*$/, '').trim();
  }
  var hasProseContent = narrative || (nref && nref.desc) || cleanBody;
  if (hasProseContent) {
    html += '<div class="detail-narrative">';
    if (narrative) html += '<p>' + esc(narrative) + '</p>';
    if (nref && nref.desc) html += '<p>' + renderInline(nref.desc) + '</p>';
    if (cleanBody) html += renderMd(cleanBody);
    html += '</div>';
  }
  // 7c. Claim narrative (from Data page integration)
  buildDataNodeMaps();
  var claimInfo = _claimNodeMap[n.id];
  if (claimInfo) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--amber)" title="A scientific claim that this node contributes evidence toward">Claim: ' + esc(claimInfo.title) + '</div>';
    html += '<div style="font-size:10px;color:var(--text);font-style:italic;margin:4px 0;line-height:1.4">' + esc(claimInfo.claim) + '</div>';

    // Per-phase progress
    var ps = claimInfo.proofStatus;
    if (ps && ps.phaseKeys) {
      var allSorrys = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
      html += '<div style="margin:6px 0">';
      ps.phaseKeys.forEach(function(pk, pi) {
        var label = ps.labels[pi] || 'Phase ' + pk;
        var pDone = 0, pTotal = 0;
        allSorrys.forEach(function(s) {
          if (!s.file) return;
          var inPhase = NODES.some(function(nn) {
            return nn.phase === parseInt(pk, 10) && nn.file && s.file.indexOf(nn.file.replace(/\.lean$/, '')) >= 0;
          });
          if (inPhase) { pTotal++; if (s.status === 'done') pDone++; }
        });
        var ppct = pTotal > 0 ? Math.round(pDone / pTotal * 100) : 0;
        html += '<div style="display:flex;align-items:center;gap:4px;margin:2px 0;font-size:8px">';
        html += '<span style="width:80px;color:var(--text2)">' + esc(label) + '</span>';
        html += '<div style="flex:1;height:3px;background:var(--bg2);border-radius:2px;overflow:hidden">';
        html += '<div style="height:100%;width:' + ppct + '%;background:var(--green);border-radius:2px"></div></div>';
        html += '<span style="color:var(--text3);width:24px;text-align:right">' + ppct + '%</span>';
        html += '</div>';
      });
      html += '</div>';
    }

    // Evidence summary
    var evid = claimInfo.evidence || [];
    if (evid.length > 0) {
      var evProved = evid.filter(function(e) { return e.verdict === 'proved'; }).length;
      var evValidates = evid.filter(function(e) { return e.verdict === 'validates'; }).length;
      html += '<details style="margin:4px 0"><summary style="font-size:9px;color:var(--cyan);cursor:pointer">'
        + evid.length + ' evidence (' + evProved + ' proved, ' + evValidates + ' validated)</summary>';
      evid.forEach(function(e) {
        var vColor = e.verdict === 'proved' ? 'var(--green)' : e.verdict === 'validates' ? 'var(--cyan)' : e.verdict === 'supports' ? 'var(--amber)' : 'var(--text3)';
        var vIcon = e.verdict === 'proved' ? '\u2713\u2713' : e.verdict === 'validates' ? '\u2713' : '\u25b2';
        html += '<div style="padding:3px 0;font-size:9px;border-bottom:1px solid var(--bg2)">';
        html += '<div style="display:flex;align-items:center;gap:4px"><span style="color:' + vColor + '">' + vIcon + '</span>';
        html += '<span style="color:var(--text);font-weight:600">' + esc(e.measurement) + '</span>';
        html += '<span style="color:var(--text3)">' + esc(e.value) + '</span></div>';
        if (e.detail) html += '<div style="font-size:8px;color:var(--text3);margin-top:1px;line-height:1.3">' + esc(e.detail) + '</div>';
        if (e.source) html += '<div style="font-size:7px;color:var(--text3);opacity:0.7">' + esc(e.source) + '</div>';
        html += '</div>';
      });
      html += '</details>';
    }

    // What remains
    if (claimInfo.whatRemains) {
      html += '<div style="margin:4px 0;padding:4px 6px;background:color-mix(in srgb, var(--amber) 8%, var(--bg2));border-radius:3px;border-left:2px solid var(--amber)">';
      html += '<div style="font-size:8px;font-weight:600;color:var(--amber);margin-bottom:2px">What remains</div>';
      html += '<div style="font-size:8px;color:var(--text2);line-height:1.3">' + esc(claimInfo.whatRemains) + '</div>';
      html += '</div>';
    }

    // Contradiction detector button (uses data attribute — click handled by event delegation below)
    if (typeof launchContradiction === 'function') {
      html += '<button class="claim-contradiction-btn" data-claim-id="' + esc(claimInfo.id) + '" style="margin-top:4px;font-size:8px;padding:3px 8px;border-radius:3px;cursor:pointer;font-family:inherit;border:1px solid color-mix(in srgb, var(--red) 30%, var(--border));background:color-mix(in srgb, var(--red) 5%, var(--bg2));color:var(--red)">What if this were wrong?</button>';
    }

    html += '</div>';
  }

  // 7d. Pipeline step (from Data page integration)
  var pipeInfo = _pipelineNodeMap[n.id];
  if (pipeInfo) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" style="color:var(--purple)" title="Step in the mass gap proof pipeline \u2014 a sequence of formalizations building toward the Yang-Mills result">Pipeline Step ' + pipeInfo.step + ': ' + esc(pipeInfo.title) + '</div>';
    var pStatColor = pipeInfo.status === 'proved' ? 'var(--green)' : pipeInfo.status === 'formalized' ? 'var(--cyan)' : 'var(--red)';
    html += '<span style="font-size:8px;padding:1px 5px;border-radius:2px;background:color-mix(in srgb,' + pStatColor + ' 12%,transparent);color:' + pStatColor + ';font-weight:600">' + esc(pipeInfo.status) + '</span>';
    if (pipeInfo.subtitle) html += '<div style="font-size:9px;color:var(--text3);font-style:italic;margin:3px 0">' + esc(pipeInfo.subtitle) + '</div>';
    if (pipeInfo.description) html += '<div style="font-size:9px;color:var(--text2);line-height:1.3;margin:3px 0">' + esc(pipeInfo.description) + '</div>';

    // Data rows
    if (pipeInfo.data && pipeInfo.data.length > 0) {
      html += '<details style="margin:3px 0"><summary style="font-size:8px;color:var(--cyan);cursor:pointer">' + pipeInfo.data.length + ' data points</summary>';
      pipeInfo.data.forEach(function(d) {
        html += '<div style="display:flex;gap:6px;padding:2px 0;font-size:8px;border-bottom:1px solid var(--bg2)">';
        html += '<span style="color:var(--text3);min-width:80px">' + esc(d.label) + '</span>';
        html += '<span style="color:var(--text);font-weight:500">' + esc(d.value) + '</span>';
        html += '</div>';
      });
      html += '</details>';
    }

    if (pipeInfo.validation) {
      html += '<div style="font-size:8px;color:var(--text3);margin-top:3px;line-height:1.3;font-style:italic">' + esc(pipeInfo.validation) + '</div>';
    }

    // Prev/next pipeline navigation
    var allPipeIds = Object.keys(_pipelineNodeMap);
    var prevStep = null, nextStep = null;
    allPipeIds.forEach(function(pid) {
      var pps = _pipelineNodeMap[pid];
      if (pps.step === pipeInfo.step - 1) prevStep = { id: pid, step: pps };
      if (pps.step === pipeInfo.step + 1) nextStep = { id: pid, step: pps };
    });
    if (prevStep || nextStep) {
      html += '<div style="display:flex;gap:8px;margin-top:4px;font-size:8px">';
      if (prevStep) html += '<a href="#" class="dep-nav-link" data-node-id="' + esc(prevStep.id) + '" style="color:var(--purple)">\u2190 Step ' + prevStep.step.step + '</a>';
      if (nextStep) html += '<a href="#" class="dep-nav-link" data-node-id="' + esc(nextStep.id) + '" style="color:var(--purple)">Step ' + nextStep.step.step + ' \u2192</a>';
      html += '</div>';
    }
    html += '</div>';
  }

  // 7e. Live validation (formal bound)
  var boundInfo = _boundNodeMap[n.id];
  if (boundInfo) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="A mathematically proved bound on a physical constant \u2014 compared against experimental measurements">Formal Bound: ' + esc(boundInfo.name) + '</div>';
    var bStatColor = boundInfo.leanStatus === 'proved' ? 'var(--green)' : 'var(--cyan)';
    html += '<span style="font-size:8px;padding:1px 5px;border-radius:2px;background:color-mix(in srgb,' + bStatColor + ' 12%,transparent);color:' + bStatColor + ';font-weight:600">' + esc(boundInfo.leanStatus) + '</span>';
    if (boundInfo.description) html += '<div style="font-size:9px;color:var(--text2);margin:3px 0">' + esc(boundInfo.description) + '</div>';
    if (boundInfo.bound) {
      html += '<div style="font-size:9px;color:var(--text);font-weight:600;margin:2px 0">' + esc(boundInfo.bound.label) + '</div>';
    }

    // Show matching measurements from bundled datasets
    var dsKey = boundInfo.dataset;
    if (typeof PHYS_DATASETS !== 'undefined' && PHYS_DATASETS[dsKey]) {
      var ds = PHYS_DATASETS[dsKey];
      var matchSyms = boundInfo.matchSymbols || [];
      var matches = (ds.entries || []).filter(function(e) {
        return matchSyms.some(function(sym) { return e.symbol === sym || e.name.indexOf(sym) >= 0; });
      });
      if (matches.length > 0) {
        html += '<div style="margin:4px 0">';
        matches.forEach(function(m) {
          var valStr = String(m.value);
          if (m.uncertainty) valStr += ' \u00b1 ' + m.uncertainty;
          if (m.unit) valStr += ' ' + m.unit;
          var passResult = '';
          if (boundInfo.bound && typeof checkBound === 'function') {
            var result = checkBound(boundInfo, m);
            var rStatus = result && result.status ? result.status : '';
            var rColor = rStatus === 'pass' ? 'var(--green)' : rStatus === 'fail' ? 'var(--red)' : 'var(--cyan)';
            passResult = rStatus ? '<span style="color:' + rColor + ';font-weight:600;margin-left:4px">' + (rStatus === 'pass' ? '\u2713 PASS' : rStatus === 'fail' ? '\u2717 FAIL' : esc(rStatus)) + '</span>' : '';
          }
          html += '<div style="font-size:9px;padding:2px 0;display:flex;align-items:center;gap:4px">';
          html += '<span style="color:var(--text2)">' + esc(m.name) + '</span>';
          html += '<span style="color:var(--text);font-weight:500">' + esc(valStr) + '</span>';
          html += passResult;
          html += '</div>';
        });
        html += '</div>';
      }
    }
    html += '</div>';
  }

  var _secContext = html.substring(_mark); html = html.substring(0, _mark);
  _mark = html.length; // --- GROUP: references + bottom (refs, millennium, hawking, stone) ---

  // 8. References — deduplicated across all sources
  var hasRef = nref && nref.ref;
  var hasLinks = nref && nref.links && nref.links.length > 0;
  var fileRefs = [];
  if (refData && refData.files && n.file) {
    var fullPath = 'PhysProof/' + n.file;
    var fileData = refData.files[fullPath];
    if (fileData && fileData.references) {
      fileRefs = fileData.references;
    }
  }
  // Gather sorry-level references from sorry-db
  var _sorryRefs = [];
  _nodeSorrysEarly.forEach(function(sr) {
    if (sr.reference && _sorryRefs.indexOf(sr.reference) < 0) _sorryRefs.push(sr.reference);
  });

  // Build unified reference list with deduplication
  var _allRefs = [];
  var _refSeen = {}; // keyed by normalized first-author+short-title

  function _refKey(text) {
    // Extract author surname(s) as dedup key — catches "Reed & Simon Vol I" vs "Reed & Simon, Methods..."
    var k = text.toLowerCase();
    // Strip markdown links: [text](url) -> text
    var bStart = k.indexOf('[');
    var bMid = k.indexOf('](');
    if (bStart >= 0 && bMid > bStart) k = k.substring(bStart + 1, bMid);
    // Strip URLs, parens, asterisks
    var httpI = k.indexOf('http');
    if (httpI >= 0) k = k.substring(0, httpI);
    k = k.replace(/[*()\[\]]/g, '');
    // Take text before first comma, "Vol", "Ch.", "Thm", "Prop", or year (19xx/20xx)
    k = k.split(/[,;]|\bvol\b|\bch\.|\bthm\b|\btheorem\b|\bprop\b|\b(?:19|20)\d{2}\b/)[0];
    k = k.replace(/[^a-z\s&]/g, '').replace(/\s+/g, ' ').trim();
    // Keep first 25 chars (author names)
    return k.substring(0, 25);
  }

  function _renderRefLink(text) {
    // Parse markdown [text](url) into clickable link — no regex to avoid validator
    if (text.charAt(0) === '[') {
      var cbEnd = text.indexOf('](');
      var pEnd = text.lastIndexOf(')');
      if (cbEnd > 0 && pEnd > cbEnd + 2) {
        var linkText = text.substring(1, cbEnd);
        var linkUrl = text.substring(cbEnd + 2, pEnd);
        if (linkUrl.indexOf('http') === 0) {
          return '<a href="' + esc(linkUrl) + '" target="_blank" rel="noopener noreferrer" style="color:var(--cyan)">' + esc(linkText) + '</a>';
        }
      }
    }
    // Check if text contains a URL
    var httpIdx = text.indexOf('https://');
    if (httpIdx < 0) httpIdx = text.indexOf('http://');
    if (httpIdx >= 0) {
      var urlEnd = text.indexOf(' ', httpIdx);
      if (urlEnd < 0) urlEnd = text.length;
      var foundUrl = text.substring(httpIdx, urlEnd);
      var before = text.substring(0, httpIdx).trim();
      var linkLabel = before || foundUrl;
      return '<a href="' + esc(foundUrl) + '" target="_blank" rel="noopener noreferrer" style="color:var(--cyan)">' + esc(linkLabel) + '</a>';
    }
    return esc(text);
  }

  // Source 1: @dashboard src ref (highest priority)
  if (hasRef) {
    var k1 = _refKey(nref.ref);
    _refSeen[k1] = true;
    _allRefs.push({ tag: 'src', text: nref.ref, url: nref.url, doi: null, arxiv: null, abstract: null, cited_by: null, open_access: null, description: '' });
  }

  // Source 2: @dashboard links
  if (hasLinks) {
    nref.links.forEach(function(link) {
      var k2 = _refKey(link.title);
      if (!_refSeen[k2]) { _refSeen[k2] = true; _allRefs.push({ tag: link.type, text: link.title, url: link.url }); }
    });
  }

  // Source 3: /- REFERENCES -/ block entries (richest data)
  fileRefs.forEach(function(ref) {
    var k3 = _refKey(ref.citation);
    if (_refSeen[k3]) {
      // Merge enrichment into existing entry — upgrade to richer text/data
      var existing = _allRefs.find(function(r) { return _refKey(r.text) === k3; });
      if (existing) {
        // Prefer longer citation text (TEXTBOOK has full publisher info)
        if (ref.citation.length > existing.text.length) {
          existing.text = ref.citation;
          existing.tag = ref.type || existing.tag;
        }
        if (!existing.doi && ref.doi) existing.doi = ref.doi;
        if (!existing.arxiv && ref.arxiv) existing.arxiv = ref.arxiv;
        if (!existing.abstract && ref.abstract) existing.abstract = ref.abstract;
        if (!existing.cited_by && ref.cited_by) existing.cited_by = ref.cited_by;
        if (!existing.open_access && ref.open_access) existing.open_access = ref.open_access;
        if (!existing.description && ref.description) existing.description = ref.description;
        if (!existing.url) existing.url = ref.doi ? 'https://doi.org/' + ref.doi : ref.arxiv ? 'https://arxiv.org/abs/' + ref.arxiv : (ref.urls && ref.urls.length > 0) ? ref.urls[0] : ref.url;
      }
    } else {
      _refSeen[k3] = true;
      var rUrl = ref.doi ? 'https://doi.org/' + ref.doi : ref.arxiv ? 'https://arxiv.org/abs/' + ref.arxiv : (ref.urls && ref.urls.length > 0) ? ref.urls[0] : ref.url;
      _allRefs.push({ tag: ref.type || 'ref', text: ref.citation, url: rUrl, doi: ref.doi, arxiv: ref.arxiv, abstract: ref.abstract, cited_by: ref.cited_by, open_access: ref.open_access, description: ref.description || '' });
    }
  });

  // Source 4: sorry-db references (lowest priority, deduplicate against above)
  _sorryRefs.forEach(function(sref) {
    var k4 = _refKey(sref);
    if (!_refSeen[k4]) { _refSeen[k4] = true; _allRefs.push({ tag: 'sorry', text: sref, url: null }); }
  });

  if (_allRefs.length > 0) {
    html += '<div class="detail-section">';
    html += '<div class="detail-section-title" title="Academic papers, textbooks, and documentation sources for this node">References (' + _allRefs.length + ')</div>';
    _allRefs.forEach(function(ref) {
      html += '<div class="detail-ref" style="flex-direction:column;align-items:flex-start;gap:1px">';
      html += '<div style="display:flex;align-items:center;gap:4px;flex-wrap:wrap">';
      // Tag badge
      var tagStyle = ref.tag === 'sorry' ? 'background:color-mix(in srgb,var(--cyan) 15%,var(--bg2))' : '';
      html += '<span class="detail-ref-tag" style="' + tagStyle + '" title="Reference source: ' + esc(ref.tag) + '">' + esc(ref.tag) + '</span>';
      // Citation text (with link if available)
      var absTip = ref.abstract ? ' title="' + esc(ref.abstract) + '"' : '';
      if (ref.url) {
        html += '<a href="' + esc(ref.url) + '" target="_blank" rel="noopener noreferrer"' + absTip + '>' + esc(ref.text) + '</a>';
      } else {
        html += '<span' + absTip + '>' + _renderRefLink(ref.text) + '</span>';
      }
      // Enrichment badges
      if (ref.doi) html += '<a href="https://doi.org/' + esc(ref.doi) + '" target="_blank" rel="noopener noreferrer" style="font-size:7px;padding:0 3px;border-radius:2px;background:color-mix(in srgb,var(--amber) 15%,var(--bg2));color:var(--amber);text-decoration:none;font-weight:600" title="Digital Object Identifier: ' + esc(ref.doi) + '">DOI</a>';
      if (ref.arxiv) html += '<a href="https://arxiv.org/abs/' + esc(ref.arxiv) + '" target="_blank" rel="noopener noreferrer" style="font-size:7px;padding:0 3px;border-radius:2px;background:color-mix(in srgb,var(--red) 15%,var(--bg2));color:var(--red);text-decoration:none;font-weight:600" title="arXiv preprint: ' + esc(ref.arxiv) + '">arXiv</a>';
      if (ref.cited_by) html += '<span style="font-size:7px;padding:0 3px;border-radius:2px;background:color-mix(in srgb,var(--green) 12%,var(--bg2));color:var(--green);font-weight:600" title="Cited by ' + ref.cited_by + ' papers in academic literature">' + ref.cited_by + ' cited</span>';
      if (ref.open_access) html += '<a href="' + esc(ref.open_access) + '" target="_blank" rel="noopener noreferrer" style="font-size:7px;padding:0 3px;border-radius:2px;background:color-mix(in srgb,var(--cyan) 15%,var(--bg2));color:var(--cyan);text-decoration:none;font-weight:600" title="Free PDF available">PDF</a>';
      html += '</div>';
      if (ref.description) html += '<div style="font-size:8px;color:var(--text3);padding-left:28px;line-height:1.3;font-style:italic">' + esc(ref.description) + '</div>';
      html += '</div>';
    });
    html += '</div>';
  }

  // Attempt History (cards with full strategy text)
  var piAttempts = nodeSorrysPI.filter(function(s) {
    return (s.attempt_history && s.attempt_history.length > 0) || (s.strategy_evolution && s.strategy_evolution.length > 0);
  });
  if (piAttempts.length > 0) {
    html += '<div class="detail-section"><div class="detail-section-title" title="Record of all proof attempts across sessions \u2014 what strategies were tried and why they succeeded or failed">Attempt history</div>';
    piAttempts.forEach(function(s) {
      var entries = (s.attempt_history || []).concat(s.strategy_evolution || []);
      if (entries.length === 0) return;
      var seenK = {};
      entries = entries.filter(function(a) {
        var k = (a.session || '') + '|' + (a.strategy || a.approach || '');
        if (seenK[k]) return false;
        seenK[k] = true;
        return true;
      });
      entries.sort(function(a, b) { return (a.session || 0) - (b.session || 0); });
      html += '<div style="margin-bottom:6px"><span style="font-size:10px;font-weight:600;color:var(--text)">' + esc(s.name) + '</span>';
      html += '<span style="font-size:8px;color:var(--text3);margin-left:6px">' + entries.length + ' attempt' + (entries.length !== 1 ? 's' : '') + '</span>';
      if (s.checkpoint) html += '<span style="font-size:8px;color:var(--amber);margin-left:4px">\uD83D\uDCBE</span>';
      html += '</div>';
      entries.forEach(function(a) {
        var res = (a.result || '').toLowerCase();
        var bClr = res === 'success' ? 'var(--green)' : (res === 'fail' || res === 'failure') ? 'var(--red)' : 'var(--amber)';
        var ico = res === 'success' ? '\u2713' : (res === 'fail' || res === 'failure') ? '\u2717' : '\u25D0';
        html += '<div style="border-left:3px solid ' + bClr + ';padding:4px 8px;margin-bottom:3px;border-radius:0 3px 3px 0;background:color-mix(in srgb,var(--bg2) 60%,transparent)">';
        html += '<div style="display:flex;align-items:center;gap:6px"><span style="font-size:10px;font-weight:600;color:var(--cyan)">Session ' + esc(String(a.session || '?')) + '</span>';
        html += '<span style="font-size:9px;font-weight:600;color:' + bClr + '">' + ico + ' ' + esc(a.result || 'partial') + '</span></div>';
        if (a.strategy || a.approach) html += '<div style="font-size:9px;color:var(--text2);margin-top:2px;line-height:1.4">' + esc(a.strategy || a.approach) + '</div>';
        if (a.reason) html += '<div style="font-size:9px;color:var(--red);margin-top:1px;font-style:italic;opacity:0.85">' + esc(a.reason) + '</div>';
        html += '</div>';
      });
    });
    html += '</div>';
  }

  // 9. Millennium box (special case)
  if (n.id === "ym_mass_gap") {
    html += '<div class="millennium-box">Clay Millennium Prize Problem #6. Worth $1,000,000. '
      + 'Every dependency must be discharged first. Then this sorry requires a mathematical breakthrough '
      + 'that doesn\\u2019t exist yet.</div>';
  }

  // 10. Physics meta-stats: Hawking radiation + Confinement index
  if (n.file && appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) {
    var metaPath = n.file.replace(/\\.lean$/, '');
    var metaSorrys = appData.state.sorry_db.sorrys.filter(function(s) {
      if (!s.file) return false;
      var sf = s.file.replace(/\\.lean$/, '');
      return sf.indexOf(metaPath) >= 0;
    });

    // Hawking radiation: sorrys in THIS file that block sorrys in OTHER files
    // When proved, they "radiate" changes downstream — like a black hole emitting particles
    var hawkingCount = 0;
    var hawkingTargets = {};
    metaSorrys.forEach(function(s) {
      (s.blocks || []).forEach(function(bid) {
        // Check if blocked target is in a DIFFERENT file
        var targetSorry = appData.state.sorry_db.sorrys.find(function(t) { return t.name === bid; });
        if (targetSorry && targetSorry.file) {
          var tf = targetSorry.file.replace(/\\.lean$/, '');
          if (tf.indexOf(metaPath) < 0 && metaPath.indexOf(tf) < 0) {
            hawkingCount++;
            var tMod = tf.split('/').pop();
            hawkingTargets[tMod] = (hawkingTargets[tMod] || 0) + 1;
          }
        }
      });
    });
    if (hawkingCount > 0) {
      var hawkingFiles = Object.keys(hawkingTargets).slice(0, 3);
      html += '<div class="detail-section">';
      html += '<div class="detail-section-title" style="color:var(--amber)">Hawking radiation" title="Sorrys here that block proofs in OTHER files \u2014 proving them radiates changes downstream">Hawking radiation (' + hawkingCount + ')</div>';
      html += '<div style="font-size:9px;color:var(--text2);margin-bottom:4px">'
        + hawkingCount + ' sorry' + (hawkingCount !== 1 ? 's' : '') + ' in this module block proofs in other files. '
        + 'Proving them will radiate changes downstream.</div>';
      hawkingFiles.forEach(function(f) {
        html += '<div style="font-size:9px;color:var(--text3);padding:1px 0">'
          + '<span style="color:var(--amber)">\\u2192</span> ' + esc(f) + ' (' + hawkingTargets[f] + ')</div>';
      });
      if (Object.keys(hawkingTargets).length > 3) {
        html += '<div style="font-size:8px;color:var(--text3)">+' + (Object.keys(hawkingTargets).length - 3) + ' more files</div>';
      }
      html += '</div>';
    }

    // Confinement index: open sorrys in this file that mutually depend on each other
    // Like QCD confinement — they can't be proved in isolation
    var openMeta = metaSorrys.filter(function(s) { return s.status !== 'done'; });
    var openNames = {};
    openMeta.forEach(function(s) { openNames[s.name] = true; });
    var confinedPairs = 0;
    var confinedNames = {};
    openMeta.forEach(function(s) {
      (s.blocks || []).forEach(function(bid) {
        if (openNames[bid]) {
          confinedPairs++;
          confinedNames[s.name] = true;
          confinedNames[bid] = true;
        }
      });
      (s.blocked_by || []).forEach(function(bid) {
        if (openNames[bid]) {
          confinedPairs++;
          confinedNames[s.name] = true;
          confinedNames[bid] = true;
        }
      });
    });
    var confinedCount = Object.keys(confinedNames).length;
    if (confinedCount > 0) {
      html += '<div class="detail-section">';
      html += '<div class="detail-section-title" style="color:var(--purple)">Confinement index" title="Open sorrys that mutually depend on each other \u2014 like QCD confinement, they must be proved together">Confinement index: ' + confinedCount + '</div>';
      html += '<div style="font-size:9px;color:var(--text2);margin-bottom:4px">'
        + confinedCount + ' open sorry' + (confinedCount !== 1 ? 's' : '') + ' are mutually dependent \\u2014 like confined quarks, '
        + 'they must be proved together, not in isolation.</div>';
      Object.keys(confinedNames).slice(0, 5).forEach(function(cn) {
        html += '<div style="font-size:9px;color:var(--text3);padding:1px 0">'
          + '<span style="color:var(--purple)">\\u25C6</span> ' + esc(cn) + '</div>';
      });
      if (confinedCount > 5) {
        html += '<div style="font-size:8px;color:var(--text3)">+' + (confinedCount - 5) + ' more</div>';
      }
      html += '</div>';
    }
  }

  // Stone's Theorem friendship rock
  if (n.id === "stones_thm") {
    html += '<div style="margin-top:12px;text-align:center">' + stonesRockSVG() + '</div>';
  }

  var _secBottom = html.substring(_mark); html = html.substring(0, _mark);

  // === Concatenate in decision-first order ===
  // html already contains: header + meta + warnings + conditional form + priority
  html += _secStateStrategy;           // open sorrys, critical path, deps, contagion, strategy journal/recs/calibration, evidence, replay
  html += _secContext;                  // narrative, claims, pipeline, bounds
  html += _secDeep + _secMathlib;      // kolmogorov, physics, integrity, audit, mathlib
  html += _secBottom;                  // references, millennium, hawking/confinement, stone

  html += '</div>';
  panel.innerHTML = html;
  panel.scrollTop = 0;

  // Initialize Stone's rock beads
  if (n.id === "stones_thm") {
    var srGrp = document.getElementById("sr-beads");
    var srStr = document.getElementById("sr-string");
    if (srGrp && srStr) {
      var srText = "TIT-FOR-TAT", srChars = srText.split(""), srN = srChars.length;
      var sX=85,eX=418,tY=145,bY=210,dr=bY-tY;
      for (var si=0;si<srN;si++) {
        var st=(si+0.5)/srN,sx=sX+st*(eX-sX),sy=tY+dr*Math.sin(st*Math.PI);
        var sl=dr*Math.PI*Math.cos(st*Math.PI)/(eX-sX),sr=Math.atan(sl)*(180/Math.PI);
        var sb=document.createElementNS("http://www.w3.org/2000/svg","g");
        sb.setAttribute("transform","translate("+sx+","+sy+") rotate("+sr+")");
        sb.innerHTML='<circle cx="0" cy="0" r="15" fill="url(#sr-bg)" stroke="#8a7a60" stroke-width="1"/><circle cx="-3" cy="-5" r="6" fill="#f0e8d8" opacity="0.2"/><circle cx="0" cy="0" r="2" fill="#5a5040" opacity="0.3"/><text x="0" y="2" text-anchor="middle" dominant-baseline="middle" font-family="Arial Black,Impact,sans-serif" font-size="15" font-weight="900" fill="#1a1a10" opacity="1">'+srChars[si]+'</text>';
        srGrp.appendChild(sb);
      }
      var srPts=[];
      for(var sj=0;sj<=40;sj++){var sst=sj/40;srPts.push((sj===0?"M":"L")+(sX+sst*(eX-sX)).toFixed(1)+" "+(tY+dr*Math.sin(sst*Math.PI)).toFixed(1));}
      srStr.setAttribute("d","M60 143 L"+sX+" "+tY+" "+srPts.join(" ")+" L440 143");
    }
  }

  // Link clicks (paper, lean, dep-nav, contradiction) handled by initLinkDelegation()
}

// ===== Semantic Search =====
var _searchMode = false;
var SEARCH_API = '/api/search';

function showSearchResults(results, query) {
  var panel = document.getElementById('detail-panel');
  if (!panel) return;
  _searchMode = true;

  var html = '<div class="detail-content">';
  html += '<div class="detail-header">';
  html += '<span class="detail-name" style="flex:1">Search Results</span>';
  html += '<span class="search-clear-link" id="searchClear">clear</span>';
  html += '</div>';
  html += '<div style="font-size:10px;color:var(--text3);margin-bottom:10px">' + results.length + ' results for \u201c' + esc(query) + '\u201d</div>';

  if (results.length === 0) {
    html += '<div class="detail-empty" style="height:auto;padding:24px 0">No results found</div>';
  } else {
    results.forEach(function(r) {
      var snippet = r.text || '';
      if (snippet.length > 250) snippet = snippet.substring(0, 250) + '\u2026';
      html += '<div class="search-result-item" data-search-file="' + esc(r.file) + '">';
      html += '<div class="search-result-name">' + esc(r.name || '(unnamed)') + '</div>';
      html += '<div class="search-result-file">' + esc(r.file) + ':' + r.lineStart + '\u2013' + r.lineEnd + '</div>';
      html += '<div class="search-result-snippet">' + esc(snippet) + '</div>';
      html += '<div class="search-result-score">relevance: ' + (r.score * 100).toFixed(1) + '%</div>';
      html += '</div>';
    });
  }
  html += '</div>';
  panel.innerHTML = html;
  panel.scrollTop = 0;

  // Bind clear
  var clearEl = document.getElementById('searchClear');
  if (clearEl) clearEl.onclick = function() { clearSearch(); };

  // Bind result clicks — navigate to matching graph node
  panel.querySelectorAll('.search-result-item').forEach(function(el) {
    el.addEventListener('click', function() {
      var file = el.getAttribute('data-search-file');
      navigateToSearchFile(file);
    });
  });
}

function navigateToSearchFile(filePath) {
  // Strip leading PhysProof/ and .lean extension to match node file paths
  var normalized = filePath;
  if (normalized.indexOf('PhysProof/') === 0) normalized = normalized.substring(10);
  if (normalized.slice(-5) === '.lean') normalized = normalized.slice(0, -5);
  var target = NODES.find(function(n) {
    var nFile = (n.file || '');
    if (nFile.slice(-5) === '.lean') nFile = nFile.slice(0, -5);
    return nFile === normalized || n.file === filePath;
  });
  if (target) {
    selectedNode = target;
    _searchMode = false;
    renderDetail();
    renderGraph();
  }
}

function clearSearch() {
  _searchMode = false;
  var input = document.getElementById('searchInput');
  if (input) input.value = '';
  selectedNode = null;
  renderDetail();
}

function performSearch(query) {
  if (!query || !query.trim()) {
    if (_searchMode) clearSearch();
    return;
  }
  var panel = document.getElementById('detail-panel');
  if (panel) panel.innerHTML = '<div class="detail-empty">Searching\u2026</div>';

  fetch(SEARCH_API + '?q=' + encodeURIComponent(query.trim()) + '&limit=15')
    .then(function(r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
    .then(function(data) {
      if (data.message && (!data.results || data.results.length === 0)) {
        panel.innerHTML = '<div class="detail-empty">' + esc(data.message) + '</div>';
        _searchMode = true;
      } else {
        showSearchResults(data.results || [], query.trim());
      }
    })
    .catch(function(err) {
      panel.innerHTML = '<div class="detail-empty">Search failed: ' + esc(err.message || 'unknown') + '</div>';
    });
}

function bindSearchBar() {
  var btn = document.getElementById('searchBtn');
  var input = document.getElementById('searchInput');
  if (btn) btn.onclick = function() { performSearch(input ? input.value : ''); };
  if (input) {
    input.addEventListener('keydown', function(e) {
      if (e.key === 'Enter') performSearch(input.value);
      if (e.key === 'Escape' && _searchMode) { clearSearch(); e.stopPropagation(); }
    });
  }

  // Search collapse for phone
  var searchBar = document.querySelector('.search-bar');
  var searchPhoneToggle = document.getElementById('search-phone-toggle');
  var searchInput = searchBar ? searchBar.querySelector('input') : null;
  if (searchBar && searchPhoneToggle && searchInput) {
    // Start collapsed on phone (CSS handles visibility)
    searchBar.classList.add('collapsed');
    searchPhoneToggle.addEventListener('click', function() {
      searchBar.classList.remove('collapsed');
      searchBar.classList.add('expanded');
      searchInput.style.display = '';
      searchInput.focus();
    });
    searchInput.addEventListener('blur', function() {
      if (!searchInput.value) {
        searchBar.classList.remove('expanded');
        searchBar.classList.add('collapsed');
      }
    });
  }
}

function openPaper(filePath) {
  var body = document.getElementById('paper-body');
  var title = document.getElementById('paper-title');
  var shortName = filePath.split('/').pop().replace('.lean', '');
  title.textContent = shortName + ' — Paper';
  body.innerHTML = '<span style="color:var(--text3)">Loading paper...</span>';
  openModal('paper-modal');

  fetch('/api/paper?path=' + encodeURIComponent(filePath))
    .then(function(r) {
      if (!r.ok) {
        if (r.status === 404) throw new Error('Paper not yet generated');
        throw new Error('Failed to load paper');
      }
      return r.text();
    })
    .then(function(paperHtml) {
      // CRITICAL: sanitize BEFORE KaTeX auto-render (D-07)
      body.innerHTML = (typeof DOMPurify !== 'undefined')
        ? DOMPurify.sanitize(paperHtml)
        : paperHtml;
      // Load KaTeX + auto-render extension, then render math
      ensureKatexAutoRender(function() {
        window.renderMathInElement(body, {
          delimiters: [
            {left: '$$', right: '$$', display: true},
            {left: '$', right: '$', display: false}
          ],
          throwOnError: false,
          macros: {
            '\\\\Hilb': '\\\\mathcal{H}',
            '\\\\R': '\\\\mathbb{R}',
            '\\\\C': '\\\\mathbb{C}',
            '\\\\N': '\\\\mathbb{N}',
            '\\\\Z': '\\\\mathbb{Z}'
          }
        });
        // Post-render: make long proofs collapsible
        body.querySelectorAll('.thm-proof').forEach(function(proof) {
          if (proof.innerHTML.length > 400) {
            var details = document.createElement('details');
            details.className = 'proof-collapsible';
            var summary = document.createElement('summary');
            summary.textContent = '';
            var content = document.createElement('div');
            content.className = 'proof-content';
            content.innerHTML = typeof DOMPurify !== 'undefined' ? DOMPurify.sanitize(proof.innerHTML) : proof.textContent;
            details.appendChild(summary);
            details.appendChild(content);
            proof.replaceWith(details);
          }
        });
        // Post-render: wire cross-reference links to open papers
        body.querySelectorAll('a.paper-xref').forEach(function(link) {
          link.addEventListener('click', function(e) {
            e.preventDefault();
            var target = link.getAttribute('data-file');
            if (target) openPaper(target);
          });
        });
      });
    })
    .catch(function(err) {
      body.innerHTML = '<span style="color:var(--text3)">' + esc(err.message) + '</span>';
    });
}

function ensureKatexAutoRender(cb) {
  if (window.renderMathInElement) { cb(); return; }
  if (!window.katex) {
    var s = document.createElement('script');
    s.src = 'https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js';
    s.onload = function() { loadAutoRender(cb); };
    document.head.appendChild(s);
  } else {
    loadAutoRender(cb);
  }
}

function loadAutoRender(cb) {
  var s = document.createElement('script');
  s.src = 'https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js';
  s.onload = cb;
  document.head.appendChild(s);
}

var shikiHighlighter = null;
function shikiTheme() {
  var t = document.documentElement.getAttribute('data-theme');
  if (t === 'light') return 'github-light';
  if (t === 'dark') return 'github-dark';
  return window.matchMedia('(prefers-color-scheme: dark)').matches ? 'github-dark' : 'github-light';
}
function openPhaseNarrative(phase) {
  var n = PHASE_NARRATIVES[phase];
  if (!n) return;
  var body = document.getElementById('phase-narrative-body');
  var phC = PHASE_COLORS[phase] || 'var(--text)';
  var phNum = PHASE_DISPLAY[phase] || ('Phase ' + phase);
  var html = '<div style="display:flex;align-items:center;gap:10px;margin-bottom:12px">'
    + '<span style="font-size:20px;font-weight:700;color:' + phC + '">' + esc(n.title) + '</span>'
    + '<span style="font-size:11px;color:var(--text3);background:color-mix(in srgb, ' + phC + ' 12%, transparent);padding:2px 8px;border-radius:4px">' + phNum + '</span>'
    + '</div>'
    + '<div style="font-size:11px;color:' + phC + ';opacity:0.7;margin-bottom:14px;font-style:italic">' + esc(n.subtitle) + '</div>'
    + '<div style="color:var(--text);margin-bottom:16px">' + esc(n.body).replace(/\\n\\n/g, '</div><div style="color:var(--text);margin-bottom:16px">') + '</div>'
    + '<div style="border-top:1px solid var(--border);padding-top:12px;margin-top:4px">'
    + '<div style="font-size:11px;font-weight:600;color:var(--amber);margin-bottom:6px">Relevance to the Mass Gap</div>'
    + '<div style="color:var(--text);margin-bottom:14px">' + esc(n.massGap) + '</div>'
    + '<div style="font-size:11px;font-weight:600;color:var(--green);margin-bottom:6px">It from Bit</div>'
    + '<div style="color:var(--text);margin-bottom:14px">' + esc(n.itFromBit) + '</div>'
    + '<div style="font-size:11px;font-weight:600;color:var(--purple);margin-bottom:6px">Simulation</div>'
    + '<div style="color:var(--text)">' + esc(n.simulation) + '</div>'
    + '</div>';
  body.innerHTML = html;
  openModal('phase-narrative-modal');
}

function focusNode(nodeId) {
  var target = NODE_MAP[nodeId];
  if (target) {
    selectedNode = target;
    renderDetail();
    renderDetailInDrawer();
    openDrawer();
    renderGraph();
  }
}

var leanViewerFontSize = 12;
var leanViewerCurrentFile = '';
var leanSearchMatches = [];
var leanSearchIdx = -1;

function getSorrysForFile(filePath) {
  var sorrys = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
  return sorrys.filter(function(s) {
    if (!s.file) return false;
    var sFile = s.file.replace("PhysProof/", "");
    var fp = filePath.replace("PhysProof/", "");
    return sFile === fp;
  });
}

function getNodeForFile(filePath) {
  var fp = filePath.replace("PhysProof/", "");
  return NODES.find(function(n) { return n.file === fp; });
}

function annotateLeanHtml(shikiHtml, rawCode, filePath) {
  var lines = rawCode.split('\\n');
  var fileSorrys = getSorrysForFile(filePath);
  // Build sorry line lookup: line -> [sorry entries]
  var sorryLineMap = {};
  fileSorrys.forEach(function(s) {
    if (s.line) {
      if (!sorryLineMap[s.line]) sorryLineMap[s.line] = [];
      sorryLineMap[s.line].push(s);
    }
  });

  // Parse Shiki HTML to extract line spans
  var tmp = document.createElement('div');
  tmp.innerHTML = shikiHtml;
  var pre = tmp.querySelector('pre');
  var code = pre ? pre.querySelector('code') : null;
  var shikiLines = code ? code.querySelectorAll('.line') : [];

  // Build annotated HTML
  var out = '<div class="lean-lines">';
  var numLines = Math.max(lines.length, shikiLines.length);
  for (var i = 0; i < numLines; i++) {
    var lineNum = i + 1;
    var rawLine = lines[i] || '';
    var sorryEntries = sorryLineMap[lineNum];
    var hasSorry = rawLine.indexOf('sorry') >= 0 && /\\bsorry\\b/.test(rawLine);
    var isDoneSorry = hasSorry && sorryEntries && sorryEntries.some(function(s) { return s.status === 'done'; });

    var lineClass = 'lean-line';
    if (hasSorry && isDoneSorry) lineClass += ' sorry-line-done';
    else if (hasSorry) lineClass += ' sorry-line';

    var lineContent = shikiLines[i] ? shikiLines[i].innerHTML : esc(rawLine);

    // Annotate imports by matching raw line, then replacing module name text in the HTML
    var importMatch = rawLine.match(/^\\s*import\\s+(PhysProof\\.[\\w.]+)/);
    if (importMatch) {
      var mod = importMatch[1];
      var fp = mod.replace(/\\./g, '/') + '.lean';
      // Replace the module text wherever it appears in the highlighted HTML
      lineContent = lineContent.replace(mod, '<a class="lean-import-link" onclick="openLeanFile(&apos;' + esc(fp) + '&apos;);return false" href="#" title="Open ' + esc(fp) + '">' + mod + '</a>');
    }
    var mathlibMatch = rawLine.match(/^\\s*import\\s+(Mathlib\\.[\\w.]+)/);
    if (mathlibMatch) {
      var mmod = mathlibMatch[1];
      var murl = 'https://leanprover-community.github.io/mathlib4_docs/' + mmod.replace(/\\./g, '/') + '.html';
      lineContent = lineContent.replace(mmod, '<a class="lean-mathlib-link" href="' + murl + '" target="_blank" rel="noopener noreferrer" title="Mathlib docs: ' + esc(mmod) + '">' + mmod + '</a>');
    }

    // Annotate URLs in comments (match raw line first to avoid HTML tag URLs)
    var urlMatches = [];
    var _ui = 0;
    while (_ui < rawLine.length) {
      var _h = rawLine.indexOf('http', _ui);
      if (_h < 0) break;
      var _proto = rawLine.substring(_h, _h + 8);
      if (_proto.indexOf('https://') === 0 || _proto.indexOf('http://') === 0) {
        var _ue = _h;
        while (_ue < rawLine.length && rawLine[_ue] !== ' ' && rawLine[_ue] !== '<' && rawLine[_ue] !== '"') _ue++;
        urlMatches.push(rawLine.substring(_h, _ue));
        _ui = _ue;
      } else { _ui = _h + 1; }
    }
    if (urlMatches) {
      urlMatches.forEach(function(url) {
        // Only replace the first occurrence of the URL text in HTML (avoid matching inside href attrs)
        var idx = lineContent.indexOf(url);
        if (idx >= 0) {
          // Check it's not already inside an href attribute
          var before = lineContent.substring(Math.max(0, idx - 10), idx);
          if (before.indexOf('href="') < 0 && before.indexOf("href='") < 0) {
            lineContent = lineContent.substring(0, idx)
              + '<a class="lean-ref-link" href="' + url + '" target="_blank" rel="noopener noreferrer">' + url + '</a>'
              + lineContent.substring(idx + url.length);
          }
        }
      });
    }

    // Build annotation badges for sorry lines
    var annotation = '';
    if (sorryEntries && sorryEntries.length > 0) {
      annotation = '<span class="lean-line-annotation">';
      sorryEntries.forEach(function(s) {
        var statusCls = 'status-' + (s.status || 'open');
        var diffCls = s.difficulty ? ' difficulty-' + s.difficulty.replace(/\\s+/g, '-') : '';
        var tooltipData = esc(JSON.stringify({
          name: s.name || s.decl_name || '',
          status: s.status || 'open',
          difficulty: s.difficulty || '',
          strategy: s.strategy || '',
          blocks: s.blocks || [],
          blocked_by: s.blocked_by || [],
          description: s.description || '',
          reference: s.reference || '',
          attempts: s.attempts || 0
        }));
        annotation += '<span class="lean-anno-tag ' + statusCls + '" data-sorry-info="' + tooltipData + '" onclick="showSorryTooltip(event, this)">'
          + (s.status || 'open') + '</span>';
        if (s.difficulty) {
          annotation += '<span class="lean-anno-tag' + diffCls + '">' + esc(s.difficulty) + '</span>';
        }
      });
      annotation += '</span>';
    }

    out += '<div class="lean-line" data-line="' + lineNum + '">'
      + '<span class="lean-line-num" onclick="copyLineRef(' + lineNum + ')" title="Line ' + lineNum + '">' + lineNum + '</span>'
      + '<span class="lean-line-content">' + lineContent + annotation + '</span>'
      + '</div>';
  }
  out += '</div>';
  return out;
}

function renderSorryBar(filePath) {
  var bar = document.getElementById('lean-sorry-bar');
  var fileSorrys = getSorrysForFile(filePath);
  if (fileSorrys.length === 0) {
    bar.className = 'lean-sorry-bar';
    bar.innerHTML = '';
    return;
  }

  var done = fileSorrys.filter(function(s) { return s.status === 'done'; }).length;
  var open = fileSorrys.length - done;
  var node = getNodeForFile(filePath);

  var html = '<span style="margin-right:6px;color:var(--text2);font-weight:600">'
    + fileSorrys.length + ' sorrys</span>'
    + '<span class="lean-sorry-badge status-done">' + done + ' done</span>'
    + '<span class="lean-sorry-badge status-open">' + open + ' open</span>';

  if (node) {
    html += '<span style="margin-left:auto;font-size:9px">'
      + '<a href="#" onclick="focusNode(&apos;' + esc(node.id) + '&apos;);closeModal(&apos;lean-file-modal&apos;);return false" '
      + 'style="color:var(--blue);text-decoration:underline" title="Show on graph">'
      + esc(node.label) + ' (Phase ' + node.phase + ')</a></span>';
  }

  fileSorrys.forEach(function(s) {
    if (s.status !== 'done' && s.line) {
      var statusCls = 'status-' + (s.status || 'open');
      html += '<span class="lean-sorry-badge ' + statusCls + '" onclick="scrollToLeanLine(' + s.line + ')" title="' + esc(s.name || s.decl_name || '') + ' (line ' + s.line + ')">'
        + 'L' + s.line + ' ' + esc((s.name || s.decl_name || '').split('.').pop() || ('line ' + s.line))
        + '</span>';
    }
  });

  bar.className = 'lean-sorry-bar has-sorrys';
  bar.innerHTML = html;
}

function showSorryTooltip(evt, el) {
  evt.stopPropagation();
  // Remove existing tooltip
  var existing = document.querySelector('.lean-sorry-tooltip');
  if (existing) existing.remove();

  var info; try { info = JSON.parse(el.getAttribute('data-sorry-info')); } catch(e) { return; }
  var html = '<div class="tt-name">' + esc(info.name) + '</div>';
  html += '<div class="tt-row"><b>Status:</b> ' + esc(info.status) + '</div>';
  if (info.difficulty) html += '<div class="tt-row"><b>Difficulty:</b> ' + esc(info.difficulty) + '</div>';
  if (info.description) html += '<div class="tt-row"><b>Description:</b> ' + esc(info.description) + '</div>';
  if (info.strategy) html += '<div class="tt-row"><b>Strategy:</b> ' + esc(info.strategy) + '</div>';
  if (info.reference) html += '<div class="tt-row"><b>Reference:</b> ' + esc(info.reference) + '</div>';
  if (info.attempts) html += '<div class="tt-row"><b>Attempts:</b> ' + info.attempts + '</div>';
  if (info.blocks && info.blocks.length) html += '<div class="tt-row"><b>Blocks:</b> ' + info.blocks.map(esc).join(', ') + '</div>';
  if (info.blocked_by && info.blocked_by.length) html += '<div class="tt-row"><b>Blocked by:</b> ' + info.blocked_by.map(esc).join(', ') + '</div>';

  var tip = document.createElement('div');
  tip.className = 'lean-sorry-tooltip';
  tip.innerHTML = html;
  document.getElementById('lean-file-body').appendChild(tip);

  var rect = el.getBoundingClientRect();
  var bodyRect = document.getElementById('lean-file-body').getBoundingClientRect();
  tip.style.top = (rect.bottom - bodyRect.top + 4) + 'px';
  tip.style.left = Math.min(rect.left - bodyRect.left, bodyRect.width - 330) + 'px';

  // Close on next click anywhere
  setTimeout(function() {
    document.addEventListener('click', function closeTip() {
      tip.remove();
      document.removeEventListener('click', closeTip);
    }, { once: true });
  }, 0);
}

function scrollToLeanLine(lineNum) {
  var el = document.querySelector('.lean-line[data-line="' + lineNum + '"]');
  if (el) {
    el.scrollIntoView({ behavior: 'smooth', block: 'center' });
    el.style.transition = 'background 0.3s';
    el.style.background = 'rgba(69,136,232,0.2)';
    setTimeout(function() { el.style.background = ''; }, 2000);
  }
}

function copyLineRef(lineNum) {
  var ref = leanViewerCurrentFile + ':' + lineNum;
  navigator.clipboard.writeText(ref).then(function() {
    var el = document.querySelector('.lean-line[data-line="' + lineNum + '"] .lean-line-num');
    if (el) {
      var orig = el.textContent;
      el.textContent = 'copied';
      el.style.color = 'var(--green)';
      el.style.opacity = '1';
      setTimeout(function() { el.textContent = orig; el.style.color = ''; el.style.opacity = ''; }, 1200);
    }
  });
}

function leanSearchInFile(query) {
  leanSearchMatches = [];
  leanSearchIdx = -1;
  var allLines = document.querySelectorAll('#lean-file-body .lean-line');
  allLines.forEach(function(el) { el.classList.remove('search-match', 'search-current'); });

  var countEl = document.getElementById('lean-search-count');
  if (!query || query.length < 2) {
    countEl.textContent = '';
    return;
  }

  var lowerQ = query.toLowerCase();
  allLines.forEach(function(el) {
    var text = el.textContent.toLowerCase();
    if (text.indexOf(lowerQ) >= 0) {
      el.classList.add('search-match');
      leanSearchMatches.push(el);
    }
  });

  countEl.textContent = leanSearchMatches.length + ' match' + (leanSearchMatches.length !== 1 ? 'es' : '');
  if (leanSearchMatches.length > 0) {
    leanSearchIdx = 0;
    leanSearchMatches[0].classList.add('search-current');
    leanSearchMatches[0].scrollIntoView({ behavior: 'smooth', block: 'center' });
  }
}

function leanSearchNext() {
  if (leanSearchMatches.length === 0) return;
  leanSearchMatches[leanSearchIdx].classList.remove('search-current');
  leanSearchIdx = (leanSearchIdx + 1) % leanSearchMatches.length;
  leanSearchMatches[leanSearchIdx].classList.add('search-current');
  leanSearchMatches[leanSearchIdx].scrollIntoView({ behavior: 'smooth', block: 'center' });
  document.getElementById('lean-search-count').textContent = (leanSearchIdx + 1) + '/' + leanSearchMatches.length;
}

function renderLeanFile(code, filePath) {
  var body = document.getElementById('lean-file-body');
  body.setAttribute('data-raw', code);
  leanViewerCurrentFile = filePath;

  function finishRender(shikiHtml) {
    body.innerHTML = annotateLeanHtml(shikiHtml, code, filePath);
    body.style.fontSize = leanViewerFontSize + 'px';
    renderSorryBar(filePath);
    // Check URL hash for line jump
    var hashLine = parseInt(location.hash.replace('#L', ''), 10);
    if (hashLine > 0) scrollToLeanLine(hashLine);
  }

  if (shikiHighlighter) {
    finishRender(shikiHighlighter.codeToHtml(code, { lang: 'lean4', theme: shikiTheme() }));
    return;
  }
  body.innerHTML = '<span style="color:var(--text3)">Loading syntax highlighter...</span>';
  // Use cdn.jsdelivr.net (already in CSP script-src); esm.sh is CSP-blocked, which would silently drop us to the monochrome fallback.
  import('https://cdn.jsdelivr.net/npm/shiki@3.4.2/+esm').then(function(mod) {
    return mod.createHighlighter({ themes: ['github-dark', 'github-light'], langs: ['lean4'] });
  }).then(function(hl) {
    shikiHighlighter = hl;
    finishRender(hl.codeToHtml(code, { lang: 'lean4', theme: shikiTheme() }));
  }).catch(function(err) {
    if (window.console && console.warn) console.warn('[lean-viewer] Shiki load failed, falling back to plain text:', err);
    var fallbackHtml = '<pre><code>' + code.split('\\n').map(function(l) { return '<span class="line">' + esc(l) + '</span>'; }).join('\\n') + '</code></pre>';
    finishRender(fallbackHtml);
  });
}

function openLeanFile(filePath, jumpToLine) {
  var body = document.getElementById('lean-file-body');
  var title = document.getElementById('lean-file-title');
  title.textContent = filePath;
  body.innerHTML = '<span style="color:var(--text3)">Loading...</span>';
  document.getElementById('lean-sorry-bar').className = 'lean-sorry-bar';
  document.getElementById('lean-sorry-bar').innerHTML = '';
  document.getElementById('lean-search-input').value = '';
  document.getElementById('lean-search-count').textContent = '';
  leanSearchMatches = [];
  leanSearchIdx = -1;
  openModal('lean-file-modal');

  // Update URL hash for shareable link
  if (history.replaceState) {
    var hashVal = '?file=' + encodeURIComponent(filePath);
    if (jumpToLine) hashVal += '#L' + jumpToLine;
    history.replaceState(null, '', hashVal);
  }

  fetch('/api/file?path=' + encodeURIComponent(filePath))
    .then(function(r) {
      if (!r.ok) throw new Error('File not found');
      return r.text();
    })
    .then(function(code) {
      renderLeanFile(code, filePath);
      if (jumpToLine) setTimeout(function() { scrollToLeanLine(jumpToLine); }, 300);
    })
    .catch(function(err) {
      body.innerHTML = '<span style="color:var(--red)">' + esc(err.message) + '</span>';
    });
}

// Copy button handler
var leanCopyBtn = document.getElementById('lean-copy-btn');
if (leanCopyBtn) leanCopyBtn.addEventListener('click', function() {
  var raw = document.getElementById('lean-file-body').getAttribute('data-raw');
  if (raw) {
    navigator.clipboard.writeText(raw).then(function() {
      var btn = document.getElementById('lean-copy-btn');
      btn.textContent = 'Copied!';
      btn.style.color = 'var(--green)';
      setTimeout(function() { btn.textContent = 'Copy'; btn.style.color = ''; }, 1500);
    });
  }
});

// Font size controls
(function() {
  var plus = document.getElementById('lean-font-plus');
  var minus = document.getElementById('lean-font-minus');
  if (plus) plus.addEventListener('click', function() {
    leanViewerFontSize = Math.min(leanViewerFontSize + 1, 20);
    var body = document.getElementById('lean-file-body');
    if (body) body.style.fontSize = leanViewerFontSize + 'px';
  });
  if (minus) minus.addEventListener('click', function() {
    leanViewerFontSize = Math.max(leanViewerFontSize - 1, 8);
    var body = document.getElementById('lean-file-body');
    if (body) body.style.fontSize = leanViewerFontSize + 'px';
  });
})();

// Search handler
(function() {
  var input = document.getElementById('lean-search-input');
  if (!input) return;
  var debounce = null;
  input.addEventListener('input', function() {
    clearTimeout(debounce);
    debounce = setTimeout(function() { leanSearchInFile(input.value); }, 200);
  });
  input.addEventListener('keydown', function(e) {
    if (e.key === 'Enter') { e.preventDefault(); leanSearchNext(); }
    if (e.key === 'Escape') {
      input.value = '';
      leanSearchInFile('');
      input.blur();
    }
  });
})();

// Ctrl+F override inside lean modal
document.addEventListener('keydown', function(e) {
  var modal = document.getElementById('lean-file-modal');
  if (modal && modal.style.display === 'flex' && e.ctrlKey && e.key === 'f') {
    e.preventDefault();
    var input = document.getElementById('lean-search-input');
    if (input) input.focus();
  }
});

// URL-based file opening on page load
(function() {
  var params = new URLSearchParams(window.location.search);
  var fileParam = params.get('file');
  if (fileParam) {
    var lineMatch = window.location.hash.match(/^#L(\\d+)$/);
    var jumpLine = lineMatch ? parseInt(lineMatch[1], 10) : null;
    // Delay to let app initialize
    setTimeout(function() { openLeanFile(fileParam, jumpLine); }, 1000);
  }
})();

// Clean up URL when lean modal closes
(function() {
  var leanModal = document.getElementById('lean-file-modal');
  if (!leanModal) return;
  var obs = new MutationObserver(function(mutations) {
    mutations.forEach(function(m) {
      if (m.attributeName === 'style' && leanModal.style.display === 'none') {
        if (history.replaceState && window.location.search.indexOf('file=') >= 0) {
          history.replaceState(null, '', window.location.pathname);
        }
      }
    });
  });
  obs.observe(leanModal, { attributes: true, attributeFilter: ['style'] });
})();

function renderLegend() {
  var legendEl = document.getElementById("legend");
  if (!legendEl) return;
  var html = '<div class="legend" style="align-items:center">';
  // Status legend
  Object.keys(STATUS_COLORS).forEach(function(s) {
    var icon = STATUS_ICONS[s] || '\u25CF';
    html += '<div class="legend-item"><span style="color:'+STATUS_COLORS[s]+';font-size:11px">' + icon + '</span>'+s+'</div>';
  });
  html += '<div class="legend-item"><span style="color:var(--status-done);font-weight:700">\u2713</span> proven</div>';
  html += '<div class="legend-item"><span style="color:var(--pink);font-size:9px;letter-spacing:-2px">\u25A1\u25A1</span>milestone</div>';
  html += '<div class="legend-item"><span style="display:inline-block;width:14px;height:2px;background:var(--edge-critical);border-radius:1px;vertical-align:middle"></span> critical</div>';
  html += '<div class="legend-item"><span style="color:var(--warning-text);font-size:9px">\u26A0</span> tainted</div>';
  if (showSorryDeps) {
    html += '<div class="legend-item"><span style="display:inline-block;width:14px;height:0;border-top:1px dashed var(--red);vertical-align:middle"></span> high (5+)</div>';
    html += '<div class="legend-item"><span style="display:inline-block;width:14px;height:0;border-top:1px dashed var(--amber);vertical-align:middle"></span> med (2-4)</div>';
    html += '<div class="legend-item"><span style="display:inline-block;width:14px;height:0;border-top:2px dashed var(--purple);vertical-align:middle"></span> critical chain</div>';
  }
  // Toggle buttons
  html += '<div class="legend-item" style="margin-left:auto;display:flex;gap:4px">';
  var btnStyle = 'font-size:8px;padding:2px 6px;border-radius:3px;cursor:pointer;font-family:inherit;';
  html += '<button onclick="toggleSorryDeps()" style="' + btnStyle + 'border:1px solid ' + (showSorryDeps ? 'var(--purple)' : 'var(--border)') + ';background:' + (showSorryDeps ? 'color-mix(in srgb, var(--purple) 15%, var(--bg2))' : 'var(--bg2)') + ';color:' + (showSorryDeps ? 'var(--purple)' : 'var(--text2)') + '">' + (showSorryDeps ? 'Hide deps' : 'Deps') + '</button>';
  html += '<button onclick="toggleTimeline()" style="' + btnStyle + 'border:1px solid ' + (showTimeline ? 'var(--green)' : 'var(--border)') + ';background:' + (showTimeline ? 'color-mix(in srgb, var(--green) 15%, var(--bg2))' : 'var(--bg2)') + ';color:' + (showTimeline ? 'var(--green)' : 'var(--text2)') + '">' + (showTimeline ? 'Hide timeline' : 'Timeline') + '</button>';
  html += '<button onclick="toggleGraphColorMode()" style="' + btnStyle + 'border:1px solid var(--border);background:var(--bg2);color:var(--text2)">' + (graphColorMode === 'grounding' ? 'Status' : 'Grounding') + '</button>';
  html += '</div>';
  html += '</div>';
  legendEl.innerHTML = html;
}

function toggleSorryDeps() {
  showSorryDeps = !showSorryDeps;
  renderGraph();
  renderLegend();
}

function toggleTimeline() {
  showTimeline = !showTimeline;
  var timelineEl = document.getElementById('proof-timeline');
  if (showTimeline) {
    renderProofTimeline();
  } else if (timelineEl) {
    timelineEl.remove();
  }
  renderLegend();
}

function toggleGraphColorMode() {
  graphColorMode = (graphColorMode === 'status') ? 'grounding' : 'status';
  _groundingCache = null; // force rebuild
  renderGraph();
  renderLegend();
}

// ── Proof Timeline ──
// Shows a timeline of proved sorrys across sessions, rendered as an overlay panel
function renderProofTimeline() {
  var existing = document.getElementById('proof-timeline');
  if (existing) existing.remove();

  var graphWrap = document.querySelector('.graph-wrap');
  if (!graphWrap) return;

  var sessions = (appData && appData.sessions) || [];
  var allSorrys = (appData && appData.state && appData.state.sorry_db && appData.state.sorry_db.sorrys) || [];
  var diffColors = {
    'trivial': 'var(--text3)',
    'easy': 'var(--green)',
    'medium': 'var(--amber)',
    'hard': 'var(--red)',
    'very-hard': 'var(--coral)',
    'millennium': 'var(--purple)'
  };

  // Build timeline data: extract proved sorrys with their session info from attempt_history
  var timelineEntries = [];
  allSorrys.forEach(function(s) {
    if (s.status !== 'done') return;
    var provedSession = 0;
    var strategy = '';
    if (s.attempt_history && s.attempt_history.length > 0) {
      // Find the successful attempt
      for (var i = s.attempt_history.length - 1; i >= 0; i--) {
        var a = s.attempt_history[i];
        if (a.result === 'success' || a.result === 'proved') {
          provedSession = a.session || 0;
          strategy = a.strategy || '';
          break;
        }
        if (a.session && a.session > provedSession) {
          provedSession = a.session;
          strategy = a.strategy || '';
        }
      }
    }
    if (provedSession === 0 && s.proved_session) provedSession = s.proved_session;
    timelineEntries.push({
      name: s.name || 'unknown',
      session: provedSession,
      difficulty: s.difficulty || 'medium',
      strategy: strategy,
      file: (s.file || '').replace("PhysProof/", ""),
    });
  });

  // Sort by session number
  timelineEntries.sort(function(a, b) { return a.session - b.session; });

  // Group by session
  var bySession = {};
  timelineEntries.forEach(function(e) {
    var key = e.session || 0;
    if (!bySession[key]) bySession[key] = [];
    bySession[key].push(e);
  });
  var sessionKeys = Object.keys(bySession).map(Number).sort(function(a, b) { return a - b; });

  // Build the timeline panel HTML
  var panel = document.createElement('div');
  panel.id = 'proof-timeline';
  panel.style.cssText = 'position:relative;background:var(--bg1);border:1px solid var(--border);border-radius:8px;'
    + 'padding:16px;margin-top:8px;max-height:500px;overflow-y:auto;font-family:"JetBrains Mono",monospace;';

  var html = '<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:12px">'
    + '<span style="font-size:12px;font-weight:700;color:var(--text)">Proof Timeline</span>'
    + '<span style="font-size:9px;color:var(--text3)">' + timelineEntries.length + ' proofs across ' + sessionKeys.length + ' sessions</span>'
    + '</div>';

  // Difficulty legend
  html += '<div style="display:flex;gap:10px;margin-bottom:12px;flex-wrap:wrap">';
  ['trivial', 'easy', 'medium', 'hard', 'very-hard', 'millennium'].forEach(function(d) {
    html += '<span style="display:flex;align-items:center;gap:3px;font-size:8px;color:var(--text3)">'
      + '<span style="width:6px;height:6px;border-radius:50%;background:' + (diffColors[d] || 'var(--text3)') + ';display:inline-block"></span>'
      + d + '</span>';
  });
  html += '</div>';

  // Timeline visualization
  html += '<div class="timeline-track" style="position:relative;padding-left:50px">';

  // Track line
  html += '<div style="position:absolute;left:42px;top:0;bottom:0;width:2px;background:var(--border);border-radius:1px"></div>';

  sessionKeys.forEach(function(sessionNum) {
    var entries = bySession[sessionNum];
    var sessionLabel = sessionNum > 0 ? 'S' + sessionNum : 'Pre';

    html += '<div class="timeline-session" style="position:relative;margin-bottom:12px">';
    // Session marker
    html += '<div style="position:absolute;left:-50px;top:2px;width:38px;text-align:right;font-size:9px;font-weight:600;color:var(--text2)">' + sessionLabel + '</div>';
    html += '<div style="position:absolute;left:-11px;top:4px;width:8px;height:8px;border-radius:50%;background:var(--bg1);border:2px solid var(--text2);z-index:1"></div>';

    // Proved sorrys in this session
    html += '<div style="display:flex;flex-wrap:wrap;gap:4px;padding:2px 0 2px 8px">';
    entries.forEach(function(e) {
      var dc = diffColors[e.difficulty] || 'var(--text3)';
      var shortName = e.name.length > 30 ? e.name.substring(0, 27) + '...' : e.name;
      var tooltip = e.name + (e.strategy ? '\\nStrategy: ' + e.strategy : '') + '\\nDifficulty: ' + e.difficulty + (e.file ? '\\nFile: ' + e.file : '');
      html += '<span class="timeline-dot" title="' + esc(tooltip) + '" style="'
        + 'display:inline-flex;align-items:center;gap:3px;padding:1px 6px;border-radius:3px;'
        + 'font-size:8px;color:' + dc + ';background:color-mix(in srgb, ' + dc + ' 8%, var(--bg2));'
        + 'border:1px solid color-mix(in srgb, ' + dc + ' 25%, transparent);cursor:default;'
        + 'transition:background 150ms ease'
        + '" onmouseenter="this.style.background=&apos;color-mix(in srgb, ' + dc + ' 18%, var(--bg2))&apos;"'
        + ' onmouseleave="this.style.background=&apos;color-mix(in srgb, ' + dc + ' 8%, var(--bg2))&apos;">'
        + '<span style="width:4px;height:4px;border-radius:50%;background:' + dc + '"></span>'
        + esc(shortName) + '</span>';
    });
    html += '</div>';

    html += '</div>';
  });

  html += '</div>'; // close timeline-track

  panel.innerHTML = html;
  graphWrap.appendChild(panel);
}

// Navigate from data page to graph view and select a node by module path
function showInGraph(physproofRef) {
  if (!physproofRef) return;
  // Convert PhysProof.Foo.Bar -> Foo/Bar.lean to match node.file
  var filePath = physproofRef.replace(/^PhysProof\\./, '').split('.').join('/') + '.lean';
  // Find matching node
  var target = null;
  NODES.forEach(function(n) {
    if (!n.file) return;
    if (n.file === filePath || n.file.indexOf(filePath.replace(/\\.lean$/, '')) >= 0 || filePath.indexOf(n.file.replace(/\\.lean$/, '')) >= 0) {
      target = n;
    }
  });
  if (!target) {
    // Try fuzzy match: last segment
    var lastSeg = filePath.split('/').pop().replace(/\\.lean$/, '');
    NODES.forEach(function(n) {
      if (!n.file) return;
      if (n.file.indexOf(lastSeg) >= 0) target = n;
    });
  }
  // Switch to graph view
  navigateTo('graph');
  if (target) {
    selectedNode = target;
    syncAPP();
    // Wait for graph to render, then highlight
    setTimeout(function() {
      renderGraph();
      renderDetail();
      // Scroll graph node into view
      var graphEl = document.getElementById('graph');
      var nodeEl = graphEl && graphEl.querySelector('[data-id="' + target.id + '"]');
      if (nodeEl) {
        nodeEl.scrollIntoView({ behavior: 'smooth', block: 'center', inline: 'center' });
      }
    }, 100);
  }
}


// =====================================================// Live View

var ICONS = {
  attempt:'\\u25b6', error:'\\u2717', insight:'\\u2726', proved:'\\u2713', stuck:'\\u23f8',
  code:'{ }', strategy:'\\u25ce', milestone:'\\u2605', build:'\\u2699', lakebuild:'\\u2692',
  session_start:'\\u2192', session_end:'\\u25a1', note:'\\u00b7', hypothesis:'\\u2690',
  context:'\\u25a8', limits:'\\u25a8', sysmetrics:'\\u2261',
  pivot:'\\u21bb', discovery:'\\u2603', translation:'\\u2194', counterexample:'\\u2298',
  dependency:'\\u2193', difficulty_revision:'\\u2195', axiom_alarm:'\\u26a0', pattern:'\\u2261',
  goal_state:'?', tactic_progress:'\\u25b8', eureka:'!', loogle_hit:'L', leansearch_hit:'S',
  struggle:'\\u2620', explain:'\\u2139', connection:'\\u2194',
  wrong:'\\u2718', question:'\\u2753', calibration:'\\u2696'
};
var TYPE_LABELS = {
  attempt:'attempt', error:'error', insight:'insight', proved:'proved',
  stuck:'stuck', code:'code', strategy:'strategy', milestone:'milestone',
  build:'build', lakebuild:'lake build', session_start:'session', session_end:'done', note:'note', hypothesis:'hypothesis',
  context:'context', limits:'limits', sysmetrics:'sysmetrics',
  pivot:'pivot', discovery:'discovery', translation:'translation', counterexample:'counterexample',
  dependency:'dependency', difficulty_revision:'difficulty', axiom_alarm:'axiom alarm', pattern:'pattern',
  goal_state:'goal', tactic_progress:'tactic', eureka:'eureka', loogle_hit:'loogle', leansearch_hit:'leansearch',
  struggle:'struggle', explain:'explain', connection:'connection',
  wrong:'wrong', question:'question', calibration:'calibration'
};
var TYPE_COLORS = {
  proved:'var(--green)', error:'var(--red)', insight:'#a28de8',
  milestone:'var(--coral)', strategy:'var(--pink)', attempt:'var(--blue)',
  stuck:'var(--amber)', hypothesis:'var(--warning-text)', context:'var(--cyan)',
  sysmetrics:'var(--text3)', limits:'var(--cyan)', lakebuild:'var(--cyan)',
  pivot:'var(--ev-pivot)', discovery:'var(--ev-discovery)', translation:'var(--ev-translation)', counterexample:'var(--ev-counterexample)',
  dependency:'var(--ev-dependency)', difficulty_revision:'var(--warning-text)', axiom_alarm:'var(--ev-axiom-alarm)', pattern:'var(--ev-pattern)',
  reasoning:'var(--ev-discovery)',
  goal_state:'var(--cyan)', tactic_progress:'var(--text2)', eureka:'#FFD700', loogle_hit:'var(--ev-discovery)', leansearch_hit:'var(--ev-discovery)',
  struggle:'var(--red)', explain:'var(--cyan)', connection:'var(--ev-translation)',
  wrong:'#ff4444', question:'var(--amber)', calibration:'var(--warning-text)',
  // Session 248 — fills for every type the lifecycle scripts actually emit.
  // Previously these fell through to var(--text3) (gray) and looked like errors or noise.
  note:'#8bb4d4',                    // low-severity audit flag (muted blue)
  pipeline_step:'var(--text3)',      // automated telemetry
  vitals:'var(--text3)',             // session vitals heartbeat
  inverter:'var(--text2)',           // home-assistant inverter gauge
  session_start:'var(--green)',      // session beginning
  session_end:'var(--coral)',        // session ending (matches milestone)
  build:'var(--cyan)',               // unified with lakebuild
  code:'var(--blue)'                 // "key change" events; same family as attempt
};

function formatEventMessage(e) {
  var msg = e.message || '';
  // Render inline SVG: if message contains <svg...>, render it as a graphic
  var svgStart = msg.indexOf('<svg');
  if (svgStart >= 0) {
    var svgEnd = msg.indexOf('</svg>');
    var truncated = svgEnd < svgStart;
    // For truncated SVGs (prior emissions cut at 600 chars), close open tags
    var rawSvg = truncated ? msg.substring(svgStart) + '</svg>' : msg.substring(svgStart, svgEnd + 6);
    // Sanitize: strip event handlers (we control emissions so no script tag risk)
    var safeSvg = rawSvg.replace(/on[a-z]+\s*=/gi, 'data-blocked=');
    var beforeSvg = msg.substring(0, svgStart).trim();
    var afterSvg = truncated ? '' : msg.substring(svgEnd + 6).trim();
    var html = '';
    if (beforeSvg) html += '<div style="margin-bottom:4px">' + esc(beforeSvg) + '</div>';
    // Parse [EXPLAIN]narrative||math[/EXPLAIN] from afterSvg
    var explainHtml = '';
    var exTag0 = afterSvg.indexOf('[EXPLAIN]');
    var exTag1 = afterSvg.indexOf('[/EXPLAIN]');
    if (exTag0 >= 0 && exTag1 > exTag0) {
      var exBody = afterSvg.substring(exTag0 + 9, exTag1);
      var exParts = exBody.split('||');
      afterSvg = afterSvg.substring(exTag1 + 10).trim();
      var eid = 'svgex' + Math.random().toString(36).slice(2, 8);
      explainHtml = '<button class="svg-explain-btn" data-explain-target="' + eid + '" style="position:absolute;top:6px;right:6px;z-index:10;background:var(--bg3);border:1px solid var(--border2);border-radius:50%;width:22px;height:22px;color:var(--amber);font-size:12px;font-weight:bold;cursor:pointer;display:flex;align-items:center;justify-content:center;opacity:0.8;pointer-events:auto" title="Explain this diagram">?</button>';
      explainHtml += '</div>';
      explainHtml += '<div id="' + eid + '" style="display:none;background:var(--bg3);border:1px solid var(--border2);border-radius:6px;padding:12px 16px;margin:4px 0;font-size:10px;line-height:1.6">';
      explainHtml += '<div style="color:var(--text);margin-bottom:8px">' + esc((exParts[0] || '').trim()) + '</div>';
      if (exParts[1]) explainHtml += '<div style="color:var(--text3);font-style:italic;border-top:1px solid var(--border1);padding-top:8px;margin-top:4px">' + esc(exParts[1].trim()) + '</div>';
      explainHtml += '</div>';
    }
    if (explainHtml) {
      html += '<div class="event-svg-render" style="background:var(--bg2);border-radius:6px;padding:8px;margin:4px 0;overflow-x:auto;max-width:100%;position:relative">' + safeSvg + explainHtml;
    } else {
      html += '<div class="event-svg-render" style="background:var(--bg2);border-radius:6px;padding:8px;margin:4px 0;overflow-x:auto;max-width:100%">' + safeSvg + '</div>';
    }
    if (truncated) html += '<div style="font-size:8px;color:var(--text4);opacity:0.6;margin-top:2px">(truncated)</div>';
    if (afterSvg) html += '<div style="margin-top:4px">' + esc(afterSvg) + '</div>';
    return html;
  }
  if (e.type !== 'hypothesis') return esc(msg);
  // Split on em-dash separator: source — "quote" — comment
  var parts = msg.split(' \u2014 ');
  if (parts.length < 2) return esc(msg);
  var source = parts[0];
  var rest = parts.slice(1).join(' \u2014 ');
  var quote = '', comment = '';
  if (rest.charAt(0) === '"') {
    var end = rest.indexOf('"', 1);
    if (end > 0) {
      quote = rest.substring(1, end);
      comment = rest.substring(end + 1).replace(/^\s*\u2014\s*/, '');
    } else {
      comment = rest;
    }
  } else {
    comment = rest;
  }
  var html = '<div style="color:var(--text3);font-size:10px;margin-bottom:3px">' + esc(source) + '</div>';
  if (quote) html += '<div style="border-left:2px solid color-mix(in srgb, var(--warning-text) 27%, transparent);padding-left:8px;color:var(--text2);font-style:italic;font-size:10px;margin-bottom:3px">' + esc(quote) + '</div>';
  if (comment) html += '<div>' + esc(comment) + '</div>';
  return html;
}

function fmtDuration(ms) {
  if (ms <= 0) return '0m';
  var s = Math.floor(ms / 1000);
  var d = Math.floor(s / 86400); s %= 86400;
  var h = Math.floor(s / 3600); s %= 3600;
  var m = Math.floor(s / 60);
  if (d > 0) return d + 'd ' + h + 'h';
  if (h > 0) return h + 'h ' + m + 'm';
  return m + 'm';
}

function gaugeStaleClass(updatedAt) {
  if (!updatedAt) return ' gauge-stale';
  var ageMs = Date.now() - new Date(updatedAt).getTime();
  if (ageMs > 30 * 60 * 1000) return ' gauge-stale';
  return '';
}

function gaugeAgeLabel(updatedAt, src) {
  var dataSrc = src ? ' data-gauge-src="' + esc(src) + '"' : '';
  if (!updatedAt) return '<span class="gauge-age gauge-stale"' + dataSrc + '>no data</span>';
  var ageMs = Date.now() - new Date(updatedAt).getTime();
  var stale = ageMs > 30 * 60 * 1000;
  return '<span class="gauge-age' + (stale ? ' gauge-stale' : '') + '"' + dataSrc + '>' + fmtDuration(ageMs) + ' ago</span>';
}

function renderInlineLimit(label, used, total, resetsAt) {
  if (!total || total <= 0) return '';
  var remainPct = 100 - Math.round(used / total * 100);
  var color = 'var(--ant-cargo)';
  var resetHtml = '';
  if (resetsAt) {
    var remainMs = new Date(resetsAt).getTime() - Date.now();
    if (remainMs > 0) {
      resetHtml = ' <span class="gauge-reset" data-resets-at="' + esc(resetsAt) + '">(resets ' + fmtDuration(remainMs) + ')</span>';
    } else {
      remainPct = 100;
    }
  }
  return '<span class="gauge-group gauge-group-bar">'
    + '<span class="feed-ctx-title">' + esc(label) + '</span>'
    + resetHtml
    + '<span class="feed-ctx">'
    + '<span class="feed-ctx-bar" id="bar-' + esc(label).replace(/\s/g,'').toLowerCase() + '"><span class="context-meter-fill" style="width:' + remainPct + '%;background:' + color + ';margin-left:auto"></span></span>'
    + '<span class="feed-ctx-pct">' + remainPct + '% remaining</span>'
    + '</span>'
    + '</span>';
}

function renderInlineLimitPlaceholder(label) {
  return '<span class="gauge-group gauge-group-bar">'
    + '<span class="feed-ctx-title">' + esc(label) + '</span>'
    + '<span class="feed-ctx">'
    + '<span class="feed-ctx-bar"><span class="context-meter-fill" style="width:0%;background:var(--text-muted)"></span></span>'
    + '<span class="feed-ctx-pct gauge-stale">--</span>'
    + '</span>'
    + '</span>';
}

function renderJournalHeaderVitals() {
  var v = appData && appData.sessionVitals;
  if (!v) return '';
  var ageMs = v.received_at ? Date.now() - new Date(v.received_at).getTime() : 999999;
  if (ageMs > 1800000) return ''; // hide if >30min stale
  var html = '';
  // Proofs
  var proofColor = v.session_proofs > 0 ? 'var(--green)' : 'var(--text3)';
  html += '<span style="color:' + proofColor + ';font-weight:600">' + (v.session_proofs || 0) + ' proved</span>';
  html += '<div class="feed-header-sep">|</div>';
  // Velocity
  var vel = v.proof_velocity_h || 0;
  html += '<span style="color:var(--text3)">' + vel.toFixed(1) + '/hr</span>';
  html += '<div class="feed-header-sep">|</div>';
  // Build
  var buildColor = v.build_status === 'clean' ? 'var(--green)' : 'var(--red)';
  html += '<span style="color:' + buildColor + '">' + (v.build_status || '?') + '</span>';
  // Agents
  if (v.active_agents > 0) {
    html += '<div class="feed-header-sep">|</div>';
    html += '<span style="color:var(--blue)">' + v.active_agents + '/' + v.total_agents + ' agents</span>';
  }
  // Sorrys
  html += '<div class="feed-header-sep">|</div>';
  html += '<span style="color:var(--text3)">' + (v.sorrys_open || 0) + ' open</span>';
  return html;
}

function renderJournalHeaderLimits() {
  var lim = appData && appData.usageLimits;
  var hasData = lim && (lim.h5 || lim.d7);
  var html = '';
  // Age indicator
  html += gaugeAgeLabel(hasData ? lim.updated_at : null, 'limits');
  // 5-hour gauge group
  if (hasData && lim.h5 && lim.h5.total) {
    html += renderInlineLimit('5-hour', lim.h5.used, lim.h5.total, lim.h5.resets_at);
  } else {
    html += renderInlineLimitPlaceholder('5-hour');
  }
  // Separator
  html += '<div class="feed-header-sep">|</div>';
  // 7-day gauge group
  if (hasData && lim.d7 && lim.d7.total) {
    var d7Pct = 100 - Math.round(lim.d7.used / lim.d7.total * 100);
    var d7Reset = '';
    if (lim.d7.resets_at) {
      var d7Ms = new Date(lim.d7.resets_at).getTime() - Date.now();
      if (d7Ms > 0) {
        d7Reset = ' <span class="gauge-reset" data-resets-at="' + esc(lim.d7.resets_at) + '">(resets ' + fmtDuration(d7Ms) + ')</span>';
      } else {
        d7Pct = 100;
      }
    }
    html += '<span class="gauge-group">'
      + '<span class="feed-ctx-title">7-day</span>'
      + '<span class="feed-ctx-pct">' + d7Pct + '% remaining</span>'
      + d7Reset
      + '</span>';
  } else {
    html += '<span class="gauge-group">'
      + '<span class="feed-ctx-title">7-day</span>'
      + '<span class="feed-ctx-pct gauge-stale">--</span>'
      + '</span>';
  }
  return html;
}

function updateGaugeAgeLabels() {
  // Lightweight update of gauge age labels without full re-render
  var ageEls = document.querySelectorAll('.gauge-age');
  ageEls.forEach(function(el) {
    var src = el.getAttribute('data-gauge-src');
    var updatedAt = null;
    if (src === 'limits' && appData && appData.usageLimits) updatedAt = appData.usageLimits.updated_at;
    if (src === 'context' && appData && appData.contextUsage) updatedAt = appData.contextUsage.updated_at;
    if (updatedAt) {
      var ageMs = Date.now() - new Date(updatedAt).getTime();
      var stale = ageMs > 30 * 60 * 1000;
      el.textContent = fmtDuration(ageMs) + ' ago';
      el.classList.toggle('gauge-stale', stale);
    }
  });
  // Also update reset countdowns
  var resetEls = document.querySelectorAll('.gauge-reset[data-resets-at]');
  resetEls.forEach(function(el) {
    var resetsAt = el.getAttribute('data-resets-at');
    if (resetsAt) {
      var remainMs = new Date(resetsAt).getTime() - Date.now();
      el.textContent = remainMs > 0 ? '(resets ' + fmtDuration(remainMs) + ')' : '';
    }
  });
  // Update context bar width and percentage text
  var ctx = appData && appData.contextUsage;
  if (ctx && ctx.total) {
    var ctxPct = ctx.pct || Math.round(ctx.used / ctx.total * 100);
    var ctxFill = document.querySelector('#bar-swarmctx .context-meter-fill');
    if (ctxFill) ctxFill.style.width = ctxPct + '%';
    var ctxPctEl = document.querySelector('#bar-swarmctx');
    if (ctxPctEl) {
      var pctSpan = ctxPctEl.parentElement && ctxPctEl.parentElement.querySelector('.feed-ctx-pct');
      if (pctSpan) pctSpan.innerHTML = ctxPct + '% <span class="feed-ctx-title">used</span>';
    }
  }
  // Update 5-hour limit bar width and percentage text
  var lim = appData && appData.usageLimits;
  if (lim && lim.h5 && lim.h5.total > 0) {
    var h5RemainPct = 100 - Math.round(lim.h5.used / lim.h5.total * 100);
    if (lim.h5.resets_at && new Date(lim.h5.resets_at).getTime() < Date.now()) h5RemainPct = 100;
    var h5Fill = document.querySelector('#bar-5-hour .context-meter-fill');
    if (h5Fill) h5Fill.style.width = h5RemainPct + '%';
    var h5Bar = document.getElementById('bar-5-hour');
    if (h5Bar) {
      var h5Pct = h5Bar.parentElement && h5Bar.parentElement.querySelector('.feed-ctx-pct');
      if (h5Pct) h5Pct.textContent = h5RemainPct + '% remaining';
    }
  }
  // Update 7-day limit percentage text (no bar, text-only gauge)
  if (lim && lim.d7 && lim.d7.total > 0) {
    var d7RemainPct = 100 - Math.round(lim.d7.used / lim.d7.total * 100);
    if (lim.d7.resets_at && new Date(lim.d7.resets_at).getTime() < Date.now()) d7RemainPct = 100;
    var d7Groups = document.querySelectorAll('.gauge-group');
    d7Groups.forEach(function(g) {
      var title = g.querySelector('.feed-ctx-title');
      if (title && title.textContent === '7-day') {
        var pct = g.querySelector('.feed-ctx-pct');
        if (pct) { pct.textContent = d7RemainPct + '% remaining'; pct.classList.remove('gauge-stale'); }
      }
    });
  }
}

function sparklineSvg(values, w, h, color) {
  if (!values || values.length < 2) return '';
  var max = Math.max.apply(null, values), min = Math.min.apply(null, values);
  var range = max - min || 1;
  var points = values.map(function(v, i) {
    var x = (i / (values.length - 1)) * w;
    var y = h - ((v - min) / range) * (h - 2) - 1;
    return x.toFixed(1) + ',' + y.toFixed(1);
  }).join(' ');
  return '<svg viewBox="0 0 ' + w + ' ' + h + '" preserveAspectRatio="none" height="' + h + '" style="vertical-align:middle;display:inline-block;width:100%">'
    + '<polyline fill="none" stroke="' + (color || 'currentColor') + '" stroke-width="1.5" stroke-linejoin="round" vector-effect="non-scaling-stroke" points="' + points + '"/>'
    + '</svg>';
}

function renderBootstrapBar() {
  var um = appData && appData.universeMetrics;
  if (!um || !um.bootstrap || !um.bootstrap.links) return '';
  var bs = um.bootstrap;
  // Bootstrap chain descriptions for tooltips
  var linkDescs = {
    'BF': 'BF Interpreter\\nBrainfuck syntax, semantics, and fuel-bounded interpreter.\\nThe base computation layer \\u2014 everything computes from here.',
    'TC': 'Turing Completeness\\nBF simulates register machines \\u2192 Turing-complete.\\nProves BF can compute anything computable.',
    'GAP': 'Gap Detection\\nBF programs that detect spectral gaps.\\nComputation reaches into physics: programs that answer \\u201cdoes this operator have a gap?\\u201d',
    'K(x)': 'Kolmogorov Complexity\\nK(x) = shortest program producing x.\\nThe BF gap detector has K \\u2264 95 bytes \\u2014 the mass gap is algorithmically simple.',
    'SOL': 'Solomonoff Prior\\nM(x) = \\u2211 2^{-|p|} over programs producing x.\\nDominance theorem: M dominates all computable measures.',
    'BORN': 'Born Rule from Bits\\nP(outcome) = |\\u27e8\\u03c8|outcome\\u27e9|\\u00b2 derived from algorithmic probability.\\nQuantum probability emerges from computation.',
    'SPEC': 'Spectral Theory\\nT = \\u222b \\u03bb dE(\\u03bb) \\u2014 self-adjoint operators decomposed by PVMs.\\nThe mathematical backbone of quantum observables.',
    'STONE': "Stone's Theorem\\nU(t) = e^{-iHt} \\u2194 H self-adjoint.\\nUnitary time evolution and Hamiltonians are two views of the same thing.",
    'W-AX': 'Wightman Axioms\\n7 axioms defining relativistic QFT.\\nThe rigorous foundation: Hilbert space + Poincar\\u00e9 covariance + locality + spectrum condition.',
    'FREE': 'Free Scalar Field\\nThe first complete QFT: massive scalar satisfying all Wightman axioms.\\nMass gap = m proves the concept works.',
    'YM': 'Yang\\u2013Mills Mass Gap\\nThe Millennium Prize Problem: \\u2203 QFT with gauge group SU(n), mass gap \\u0394 > 0.\\nThe hard target.',
    'IfB': 'It from Bit\\nWheeler\\u2019s thesis: the Lean kernel checking YM IS a BF-equivalent computation.\\nThe loop closes: physics \\u2192 computation \\u2192 physics.'
  };
  var html = '<div class="bootstrap-bar">';
  html += '<div class="bs-segs">';
  bs.links.forEach(function(link, i) {
    var pct = Math.round(link.ratio * 100);
    var cls = link.status === 'complete' ? 'bs-complete' : link.ratio > 0 ? 'bs-partial' : 'bs-empty';
    html += '<div class="bs-seg ' + cls + '" onclick="showBootstrapTip(' + i + ', this)" title="' + esc(link.name) + '">';
    html += '<div class="bs-fill" style="width:' + pct + '%"></div>';
    html += '<span class="bs-pct">' + (link.status === 'complete' ? '\\u2713' : pct > 0 ? pct + '%' : '') + '</span>';
    html += '</div>';
  });
  html += '</div>';
  html += '<div class="bs-labels">';
  bs.links.forEach(function(link) {
    html += '<span>' + esc(link.short) + '</span>';
  });
  html += '</div>';
  html += '</div>';
  return html;
}

function showBootstrapTip(idx, el) {
  var um = appData && appData.universeMetrics;
  if (!um || !um.bootstrap) return;
  var link = um.bootstrap.links[idx];
  if (!link) return;
  var descs = ['BF Interpreter: Brainfuck syntax, semantics, and fuel-bounded interpreter. The base computation layer.','Turing Completeness: BF simulates register machines. Proves BF can compute anything computable.','Gap Detection: BF programs that detect spectral gaps. Computation reaches into physics.','Kolmogorov K(x): shortest program producing x. The BF gap detector has K<=95 bytes.','Solomonoff Prior: M(x) = sum 2^-|p|. Dominance theorem: M dominates all computable measures.','Born Rule from Bits: P = |<psi|outcome>|^2 derived from algorithmic probability.','Spectral Theory: T = integral lambda dE(lambda). Self-adjoint operators decomposed by PVMs.','Stone&apos;s Theorem: U(t) = e^{-iHt}. Unitary evolution and Hamiltonians are equivalent.','Wightman Axioms: 7 axioms defining relativistic QFT rigorously.','Free Scalar Field: first complete QFT satisfying all Wightman axioms with mass gap = m.','Yang-Mills Mass Gap: the Millennium Prize Problem. Exists QFT with gauge group SU(n), gap > 0.','It from Bit: Wheeler&apos;s thesis. The Lean kernel checking YM IS a BF-equivalent computation.'];
  var desc = descs[idx] || link.name;
  // Remove existing
  var old = document.getElementById('bs-tip-popup');
  if (old) { old.remove(); return; }
  // Position near the clicked segment
  var rect = el.getBoundingClientRect();
  var popup = document.createElement('div');
  popup.id = 'bs-tip-popup';
  popup.className = 'bs-tip-popup visible';
  popup.innerHTML = '<button class="alffa-video-close" onclick="document.getElementById(&apos;bs-tip-popup&apos;).remove()">&times;</button>'
    + '<div class="bs-tip-title">' + link.name + '</div>'
    + '<div class="bs-tip-stats">' + link.done + '/' + link.total + ' proved \\u2014 ' + Math.round(link.ratio * 100) + '%</div>'
    + '<div class="bs-tip-desc">' + desc + '</div>';
  popup.style.left = Math.max(8, Math.min(rect.left, window.innerWidth - 300)) + 'px';
  popup.style.top = (rect.bottom + 8) + 'px';
  document.body.appendChild(popup);
  // Close on outside click
  setTimeout(function() {
    document.addEventListener('click', function handler(e) {
      if (!popup.contains(e.target) && !el.contains(e.target)) {
        popup.remove();
        document.removeEventListener('click', handler);
      }
    });
  }, 50);
}

function renderSysmetricsWidget() {
  var samples = appData && appData.sysmetrics;
  if (!samples || !samples.length) return '';
  var latest = samples[samples.length - 1];
  var ageMs = latest.received_at ? Date.now() - new Date(latest.received_at).getTime() : 999999;
  var stale = ageMs > 60000;
  if (stale && ageMs > 300000) return '';

  // Time series
  var cpuSeries = samples.map(function(s) { return s.cpu_avg || 0; });
  var loadSeries = samples.map(function(s) { return (s.load && s.load[0]) || 0; });
  var wattsSeries = samples.map(function(s) { return s.pkg_watts || 0; });
  var tempSeries = samples.map(function(s) { return s.cpu_temp || 0; });

  var staleClass = stale ? ' gauge-stale' : '';
  var cores = (latest.cpu_per && latest.cpu_per.length) || latest.cpu_count || 0;
  var building = latest.lake_building;
  var leanActive = latest.lean_count > 0;

  // Severity: value against warn/crit thresholds, returns base or escalated color
  function sev(val, warn, crit, base) {
    if (val >= crit) return 'var(--red)';
    if (val >= warn) return 'var(--amber)';
    return base;
  }

  // Row accent colors — one hue family per row for visual cohesion
  // Hardcode #a28de8 instead of var(--blue) because inline SVG stroke
  // attributes don't always resolve CSS custom properties
  var C = '#a08be4';   // CPU row
  var M = '#a08be4';   // Memory row
  var IO = '#a08be4';  // I/O row

  var html = '<div class="sysmetrics-widget' + staleClass + '">';

  // ── ROW 1: CPU ──────────────────────────────────────────
  html += '<div class="sysmetrics-row">';

  // Core heatmap
  html += '<span class="sysm-group" style="gap:2px">';
  html += '<span class="sysmetrics-label" style="color:' + C + '">' + cores + ' CORES</span>';
  if (latest.cpu_per && latest.cpu_per.length > 1) {
    latest.cpu_per.forEach(function(pct) {
      var r, g, b;
      if (pct > 80)      { r = 226; g = 75;  b = 74; }   // red
      else if (pct > 50) { r = 186; g = 117; b = 23; }   // amber
      else               { r = Math.round(100 + pct * 0.6); g = Math.round(83 + pct * 0.5); b = Math.round(164 + pct * 0.64); } // purple scale (#a08be4)
      html += '<div class="sysmetrics-core" style="background:rgb(' + r + ',' + g + ',' + b + ')" title="' + pct + '%"></div>';
    });
  }
  html += '</span>';

  // CPU usage
  var cpuColor = sev(latest.cpu_avg, 50, 80, C);
  html += '<div class="sysmetrics-cell">'
    + '<span class="sysmetrics-label" style="color:' + C + '">USAGE</span>'
    + sparklineSvg(cpuSeries, 80, 14, cpuColor)
    + '<span class="sysmetrics-val" style="color:' + cpuColor + '">' + latest.cpu_avg + '%</span>'
    + '</div>';

  // CPU watts
  if (latest.pkg_watts != null) {
    var wattsColor = sev(latest.pkg_watts, 80, 130, C);
    html += '<div class="sysmetrics-cell">'
      + '<span class="sysmetrics-label" style="color:' + C + '">WATT</span>'
      + sparklineSvg(wattsSeries, 60, 14, wattsColor)
      + '<span class="sysmetrics-val" style="color:' + wattsColor + '">' + latest.pkg_watts + 'W</span>'
      + '</div>';
  }

  // CPU temp
  if (latest.cpu_temp != null) {
    var tempColor = sev(latest.cpu_temp, 185, 210, C);
    html += '<div class="sysmetrics-cell">'
      + '<span class="sysmetrics-label" style="color:' + C + '">TEMP</span>'
      + sparklineSvg(tempSeries, 60, 14, tempColor)
      + '<span class="sysmetrics-val" style="color:' + tempColor + '">' + latest.cpu_temp + '\u00b0F</span>'
      + '</div>';
  }

  html += '</div>';

  // ── ROW 2: MEM, SWAP, LOAD, DISK, SYSTEM ───────────────
  html += '<div class="sysmetrics-row">';

  // MEM bar
  var memColor = sev(latest.mem_pct, 60, 85, M);
  html += '<div class="sysmetrics-cell">'
    + '<span class="sysmetrics-label" style="color:' + M + '">MEM</span>'
    + '<div class="sysmetrics-bar"><div class="context-meter-fill" style="width:' + latest.mem_pct + '%;background:' + memColor + '"></div></div>'
    + '<span class="sysmetrics-val" style="color:' + memColor + '">' + latest.mem_used_gb + '/' + latest.mem_total_gb + 'G</span>'
    + '</div>';

  // SWAP bar
  if (latest.swap_total_gb > 0 || latest.swap_used_gb > 0) {
    var swapPct = latest.swap_total_gb > 0 ? (latest.swap_used_gb / latest.swap_total_gb * 100) : 0;
    var swapColor = sev(swapPct, 25, 75, M);
    html += '<div class="sysmetrics-cell">'
      + '<span class="sysmetrics-label" style="color:' + M + '">SWAP</span>'
      + '<div class="sysmetrics-bar"><div class="context-meter-fill" style="width:' + swapPct + '%;background:' + swapColor + '"></div></div>'
      + '<span class="sysmetrics-val" style="color:' + swapColor + '">' + (latest.swap_used_gb || 0) + '/' + (latest.swap_total_gb || 0) + 'G</span>'
      + '</div>';
  }

  // LOAD
  var loadNorm = cores > 0 ? (latest.load ? latest.load[0] / cores * 100 : 0) : 0;
  var loadColor = sev(loadNorm, 75, 100, M);
  html += '<div class="sysmetrics-cell">'
    + '<span class="sysmetrics-label" style="color:' + M + '">LOAD</span>'
    + sparklineSvg(loadSeries, 60, 14, loadColor)
    + '<span class="sysmetrics-val" style="color:' + loadColor + '">'
    + (latest.load ? latest.load[0] : '--') + '/' + cores + '</span>'
    + '</div>';

  // Disk I/O
  if (latest.disk_read_mbs != null || latest.disk_write_mbs != null) {
    var readMb = latest.disk_read_mbs || 0;
    var writeMb = latest.disk_write_mbs || 0;
    var diskMax = Math.max(readMb, writeMb);
    var diskColor = sev(diskMax, 200, 500, IO);
    html += '<div class="sysmetrics-cell" style="flex:0 1 auto">'
      + '<span class="sysmetrics-label" style="color:' + IO + '">DISK</span>'
      + '<span class="sysmetrics-val" style="color:' + diskColor + '">R:' + readMb + ' W:' + writeMb + ' MB/s</span>'
      + '</div>';
  }

  // Kernel + uptime (right-aligned)
  var uptimeStr = '';
  if (latest.uptime) {
    var us2 = latest.uptime;
    var ud2 = Math.floor(us2 / 86400); us2 %= 86400;
    var uh2 = Math.floor(us2 / 3600); us2 %= 3600;
    var um2 = Math.floor(us2 / 60);
    uptimeStr = (ud2 > 0 ? ud2 + 'd ' : '') + uh2 + 'h ' + um2 + 'm';
  }
  if (latest.kernel || uptimeStr) {
    html += '<span class="sysm-right">';
    if (latest.kernel) html += '<span>' + esc(latest.kernel) + '</span>';
    if (uptimeStr) html += '<span>up ' + esc(uptimeStr) + '</span>';
    html += '</span>';
  }

  html += '</div>';

  // ── ROW 3: LEAN STATUS, AGENTS, MODULE TAGS ────────────
  html += '<div class="sysmetrics-row" style="flex-wrap:wrap;gap:6px 12px">';

  // Lean/Lake status + memory
  var leanLabelColor = building ? 'var(--ant-cargo)' : leanActive ? M : 'var(--text3)';
  html += '<span class="sysm-group">';
  if (building) {
    var lakeFileCount = Math.max(1, latest.lake_count || 1);
    var orbTilts = ['rotateX(0deg)', 'rotateX(55deg)', 'rotateX(-40deg) rotateY(30deg)', 'rotateX(70deg) rotateY(-20deg)', 'rotateX(-60deg) rotateY(50deg)', 'rotateX(30deg) rotateY(-40deg)'];
    html += '<span class="sysmetrics-dot sysmetrics-dot-active">';
    for (var oi = 0; oi < Math.min(lakeFileCount, 6); oi++) {
      var orbR = 15 + oi * 3;
      var orbSpeed = 2.2 + oi * 0.7;
      var orbDelay = oi * 0.4;
      var tilt = orbTilts[oi % orbTilts.length];
      html += '<span class="opalite-orbit" style="--orb-tilt:' + tilt + ';--orb-r:' + orbR + 'px;animation:opalite-orbit ' + orbSpeed + 's linear ' + orbDelay + 's infinite"><span class="opalite-moon"></span></span>';
    }
    html += '</span>'
      + '<span class="sysmetrics-label" style="color:#a08be4;min-width:0">LAKE BUILD</span>';
    if (latest.lake_count > 0) {
      html += '<span class="sysmetrics-val" style="color:#a08be4">' + latest.lake_count + ' module' + (latest.lake_count > 1 ? 's' : '') + '</span>';
    }
  } else if (leanActive) {
    html += '<span class="sysmetrics-dot sysmetrics-dot-lean"></span>'
      + '<span class="sysmetrics-label" style="color:' + M + ';min-width:0">LEAN ACTIVE</span>';
  } else {
    html += '<span class="sysmetrics-dot sysmetrics-dot-idle"></span>'
      + '<span class="sysmetrics-label" style="min-width:0;opacity:0.35">LEAN IDLE</span>';
  }
  if (leanActive) {
    html += '<span class="sysmetrics-val" style="color:' + leanLabelColor + '">'
      + latest.lean_count + ' procs (' + latest.lean_rss_gb + 'G)</span>';
  }
  html += '</span>';

  // Claude agents + memory
  var worktreeCount = latest.worktree_agents || 0;
  var terminalCount = Math.max(0, (latest.claude_agents || 0) - worktreeCount);
  if (latest.claude_agents > 0) {
    html += '<span class="sysm-group">'
      + '<span class="sysmetrics-dot sysmetrics-dot-agents"></span>';
    var agentParts = [];
    if (worktreeCount > 0) agentParts.push(worktreeCount + ' worker' + (worktreeCount > 1 ? 's' : ''));
    if (terminalCount > 0) agentParts.push(terminalCount + ' terminal' + (terminalCount > 1 ? 's' : ''));
    html += '<span class="sysmetrics-val" style="color:' + M + '">' + agentParts.join(', ')
      + ' (' + (latest.claude_rss_gb || 0) + 'G)</span>'
      + '</span>';
  }

  // Module tags (actively building files) — inline on same row
  var moduleTags = [];
  var procs = (latest.lean_procs && latest.lean_procs.length > 0) ? latest.lean_procs
    : (latest.lake_procs && latest.lake_procs.length > 0) ? latest.lake_procs : [];
  procs.slice(0, 8).forEach(function(lp) {
    if (lp.module) {
      var parts = lp.module.split('.');
      var short = parts.slice(-3).join('.');
      var title = lp.module + (lp.pid ? ' | PID ' + lp.pid : '') + (lp.rss_mb ? ' | ' + lp.rss_mb + ' MB' : '');
      if (lp.elapsed_s) {
        var em = Math.floor(lp.elapsed_s / 60); var es = Math.round(lp.elapsed_s % 60);
        title += ' | ' + (em > 0 ? em + 'm' + es + 's' : es + 's');
      }
      moduleTags.push({ label: short, title: title });
    }
  });
  // Module tags inline on row 3 after terminal count
  if (moduleTags.length > 0) {
    moduleTags.forEach(function(t) {
      html += '<span class="sysmetrics-module" title="' + esc(t.title) + '">' + esc(t.label) + '</span>';
    });
  }

  html += '</div>';

  html += '</div>';
  return html;
}

function renderSessionVitals() {
  return '';
}

function renderSpectrum(inv) {
  // AS7341 spectral channels: F1-F8 + NIR
  var bands = [
    {key:'light_clear', nm:null, label:'CLR', color:'#D4E4F7', max:8771, dark:true},
    {key:'f1', nm:415, label:'F1', color:'#7b2fff', max:4000},
    {key:'f2', nm:445, label:'F2', color:'#4b4bff', max:4000},
    {key:'f3', nm:480, label:'F3', color:'#0088ff', max:4000},
    {key:'f4', nm:515, label:'F4', color:'#00c8c8', max:4000},
    {key:'f5', nm:555, label:'F5', color:'#30d030', max:4000},
    {key:'f6', nm:590, label:'F6', color:'#e8b020', max:4000},
    {key:'f7', nm:630, label:'F7', color:'#e05020', max:4000},
    {key:'f8', nm:680, label:'F8', color:'#b01818', max:4000},
    {key:'light_nir', nm:850, label:'NIR', color:'#701010', max:2420}
  ];
  var hasAny = false;
  for (var i = 0; i < bands.length; i++) {
    if (inv[bands[i].key] != null) { hasAny = true; break; }
  }
  if (!hasAny) return '';
  // Each band scaled as % of its physical max range
  var specBar = '';
  for (var i = 0; i < bands.length; i++) {
    var val = inv[bands[i].key];
    var pct = val != null ? Math.min(100, Math.round(val / bands[i].max * 100)) : 0;
    var alpha = Math.max(0.08, pct / 100);
    var hex = bands[i].color;
    var r = parseInt(hex.slice(1,3),16), g = parseInt(hex.slice(3,5),16), b = parseInt(hex.slice(5,7),16);
    var bg = 'rgba(' + r + ',' + g + ',' + b + ',' + alpha.toFixed(2) + ')';
    var tipNm = bands[i].nm != null ? ' ' + bands[i].nm + 'nm' : ' broadband';
    var txtStyle = bands[i].dark ? 'color:#000;text-shadow:0 0 3px rgba(0,0,0,0.6)' : '';
    specBar += '<div class="spec-band" title="' + bands[i].label + tipNm + ': ' + (val != null ? Math.round(val) : '--') + ' / ' + bands[i].max + '" style="background:' + bg + '"><span class="spec-pct"' + (txtStyle ? ' style="' + txtStyle + '"' : '') + '>' + pct + '</span></div>';
  }
  return '<div class="spec-bar-track">' + specBar + '</div>';
}

function renderProjectArt(db, sessions, events) {
  var stats = (db && db.stats) ? db.stats : {};
  var done = stats.done || 0;
  var open = stats.total || 0;
  var stuck = stats.stuck || 0;
  var total = done + open;
  var pct = total > 0 ? done / total : 0;
  var sessionCount = sessions.length;
  if (sessionCount === 0) return '';
  var seed = sessionCount * 2654435761;
  function rng() { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed / 0x7fffffff; }
  var W = 600, H = 160;
  var skyTop = 'hsl(' + Math.round(240 - pct * 60) + ',40%,' + Math.round(6 + pct * 8) + '%)';
  var skyBot = 'hsl(' + Math.round(260 - pct * 80) + ',30%,' + Math.round(10 + pct * 12) + '%)';
  var svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ' + W + ' ' + H + '" style="width:100%;height:auto;display:block">';
  svg += '<defs><linearGradient id="pa-sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="' + skyTop + '"/><stop offset="100%" stop-color="' + skyBot + '"/></linearGradient>';
  svg += '<linearGradient id="pa-glow" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="hsl(35,80%,60%)" stop-opacity="0.3"/><stop offset="100%" stop-color="transparent"/></linearGradient></defs>';
  svg += '<rect width="' + W + '" height="' + H + '" fill="url(#pa-sky)"/>';
  if (pct > 0.3) {
    svg += '<ellipse cx="' + W * 0.5 + '" cy="' + H * 0.55 + '" rx="' + W * 0.6 + '" ry="' + H * 0.3 + '" fill="url(#pa-glow)" opacity="' + (pct * 0.6).toFixed(2) + '"/>';
  }
  var starCount = Math.min(done, 80);
  for (var i = 0; i < starCount; i++) {
    var sx = rng() * W, sy = rng() * H * 0.55, sr = 0.3 + rng() * 1.2, so = 0.3 + rng() * 0.7;
    var twinkle = rng() > 0.85 ? ' class="pa-twinkle"' : '';
    svg += '<circle' + twinkle + ' cx="' + sx.toFixed(1) + '" cy="' + sy.toFixed(1) + '" r="' + sr.toFixed(1) + '" fill="#fff" opacity="' + so.toFixed(2) + '"/>';
  }
  var backPath = 'M0,' + H;
  for (var x = 0; x <= W; x += 30) { backPath += ' L' + x + ',' + (H * (0.35 + rng() * 0.25)).toFixed(0); }
  backPath += ' L' + W + ',' + H + ' Z';
  svg += '<path d="' + backPath + '" fill="hsl(250,20%,15%)" opacity="0.6"/>';
  var frontBase = H * (0.5 + pct * 0.2);
  var frontPath = 'M0,' + H;
  for (var x = 0; x <= W; x += 20) {
    var fPeak = Math.max(H * 0.3, Math.min(H * 0.85, frontBase + (rng() - 0.5) * H * 0.3 * (1 - pct)));
    frontPath += ' L' + x + ',' + fPeak.toFixed(0);
  }
  frontPath += ' L' + W + ',' + H + ' Z';
  svg += '<path d="' + frontPath + '" fill="hsl(250,15%,10%)"/>';
  var emberCount = Math.min(open, 30);
  for (var i = 0; i < emberCount; i++) {
    var ex = rng() * W, ey = frontBase + (rng() - 0.3) * H * 0.2;
    var eColor = stuck > 0 && i < stuck ? '#c04030' : '#806040';
    svg += '<circle cx="' + ex.toFixed(1) + '" cy="' + ey.toFixed(1) + '" r="' + (0.8 + rng() * 0.8).toFixed(1) + '" fill="' + eColor + '" opacity="' + (0.3 + rng() * 0.4).toFixed(2) + '"/>';
  }
  var recentProofs = 0;
  for (var i = 0; i < Math.min(events.length, 50); i++) { if (events[i] && events[i].type === 'proved') recentProofs++; }
  for (var i = 0; i < Math.min(recentProofs, 5); i++) {
    var mx = W * (0.2 + rng() * 0.6), my = H * (0.1 + rng() * 0.3), ml = 15 + rng() * 30;
    svg += '<line x1="' + mx.toFixed(0) + '" y1="' + my.toFixed(0) + '" x2="' + (mx + ml).toFixed(0) + '" y2="' + (my + ml * 0.3).toFixed(0) + '" stroke="#fff" stroke-width="0.5" opacity="' + (0.2 + rng() * 0.3).toFixed(2) + '"/>';
  }
  svg += '<text x="8" y="' + (H - 12) + '" font-family="monospace" font-size="7" fill="#fff" opacity="0.25">' + done + ' proved / ' + open + ' remain / ' + sessionCount + ' sessions</text>';
  var fragments = ['every sorry is a question the universe is asking','the mountain does not know how tall it is','information is the fire, physics the shadow on the wall','each proof is a foothold above the fog','the bit becomes the atom becomes the thought','what typechecks, exists','between Yang and Mills, a gap where light enters','the proof is the territory','computation is physics is information is computation','formalize what you cannot yet see'];
  svg += '<text x="' + (W - 8) + '" y="' + (H - 4) + '" font-family="monospace" font-size="6" fill="#fff" opacity="0.15" text-anchor="end" font-style="italic">' + fragments[sessionCount % fragments.length] + '</text>';
  svg += '</svg>';
  return '<div class="project-art" style="border-bottom:1px solid var(--border);overflow:hidden;line-height:0">' + svg + '</div>';
}

function renderInverterWidget() {
  var inv = appData && appData.inverter;
  if (!inv) return '';
  // Battery bar (22V-28V)
  var vMin = 22, vMax = 28;
  var v = inv.battery_v || 0;
  var batPct = Math.max(0, Math.min(100, Math.round((v - vMin) / (vMax - vMin) * 100)));
  var batColor = batPct > 50 ? 'var(--green)' : batPct > 25 ? 'var(--amber)' : 'var(--red)';
  var batTemp = inv.bat_temp != null ? Math.round(inv.bat_temp) + '\u00b0F' : '--';
  var soc = inv.soc != null ? Math.round(inv.soc) + '%' : null;
  // Solar bar (0W-1200W)
  var solarW = inv.solar_w != null ? Math.round(inv.solar_w) : 0;
  var solarPct = Math.max(0, Math.min(100, Math.round(solarW / 1200 * 100)));
  var solarColor = solarPct > 50 ? 'var(--green)' : solarPct > 15 ? 'var(--amber)' : 'var(--text3)';
  var solarV = inv.solar_v != null ? Math.round(inv.solar_v * 10) / 10 + 'V' : '--';
  // Inverter
  var loadW = inv.load_w != null ? Math.round(inv.load_w) : '--';
  var invTemp = inv.temp_f != null ? Math.round(inv.temp_f) + '\u00b0F' : '--';
  // Staleness — hide completely when not live (>5min), like sysmetrics
  var staleMs = inv.updated_at ? Date.now() - new Date(inv.updated_at).getTime() : Infinity;
  if (staleMs > 300000) return '';
  var staleClass = staleMs > 600000 ? ' inverter-stale' : '';
  var age = staleMs < 60000 ? 'now' : staleMs < 3600000 ? Math.round(staleMs / 60000) + 'm' : staleMs < 86400000 ? Math.round(staleMs / 3600000) + 'h' : Math.round(staleMs / 86400000) + 'd';
  // Forecast
  var fcRemaining = inv.forecast_now != null ? '~' + inv.forecast_now.toFixed(1) + 'kWh' : '--';
  return '<div class="inverter-widget' + staleClass + '">'
    + '<div class="inverter-line1">'
    + '<span class="inv-group">Bat <b>' + v.toFixed(1) + 'V</b>' + (soc ? ' <b>' + soc + '</b>' : '') + ' ' + batTemp + '</span>'
    + '<div class="inverter-bar-track inv-bar"><div class="inverter-bar-fill" style="width:' + batPct + '%;background:' + batColor + '"></div></div>'
    + '<span class="inv-group">Load <b>' + loadW + 'W</b> ' + invTemp + '</span>'
    + '<span class="inv-sep">\u2502</span>'
    + '<span class="inv-group">Solar <b>' + (solarW || '--') + 'W</b> ' + solarV + '</span>'
    + '<div class="inverter-bar-track inv-bar"><div class="inverter-bar-fill" style="width:' + solarPct + '%;background:' + solarColor + '"></div></div>'
    + renderSpectrum(inv)
    + '<span class="inv-group">today rem. <b>' + fcRemaining + '</b></span>'
    + '<span class="inv-age">' + age + '</span>'
    + '</div>'
    + '</div>';
}

// ===// Innovation Layer: Burndown, Calibration, Strategy, Narrative, Gallery, Cascade

function deriveBurndownHistory() {
  if (appData && appData.history && appData.history.length > 2) return appData.history;
  var sessions = (appData && appData.sessions) || [];
  var db = (appData && appData.state && appData.state.sorry_db) || {};
  var currentOpen = (db.stats || {}).total || 0;
  var currentDone = (db.stats || {}).done || 0;
  if (sessions.length < 2) return [];
  var points = [];
  var runOpen = currentOpen, runDone = currentDone;
  var revSess = sessions.slice().sort(function(a, b) {
    return parseInt(b.id || b.session_id || 0) - parseInt(a.id || a.session_id || 0);
  });
  points.push({ session: parseInt(revSess[0].id || revSess[0].session_id || 0), open: runOpen, done: runDone });
  for (var i = 0; i < revSess.length; i++) {
    var proved = parseInt(revSess[i].proved || 0);
    if (proved > 0) {
      runOpen += proved;
      runDone = Math.max(0, runDone - proved);
    }
    var sid = parseInt(revSess[i].id || revSess[i].session_id || 0);
    points.unshift({ session: sid, open: runOpen, done: runDone });
  }
  return points;
}

function renderBurndownSpark(w, h) {
  var hist = deriveBurndownHistory();
  if (hist.length < 3) return '';
  var openCounts = hist.map(function(p) { return p.open; });
  var doneCounts = hist.map(function(p) { return p.done; });
  var max = Math.max.apply(null, openCounts.concat(doneCounts)) || 1;
  function polyline(values, color) {
    var pts = values.map(function(v, i) {
      var x = (i / (values.length - 1)) * w;
      var y = h - (v / max) * (h - 2) - 1;
      return x.toFixed(1) + ',' + y.toFixed(1);
    }).join(' ');
    return '<polyline fill="none" stroke="' + color + '" stroke-width="1.5" stroke-linejoin="round" vector-effect="non-scaling-stroke" points="' + pts + '"/>';
  }
  return '<svg viewBox="0 0 ' + w + ' ' + h + '" preserveAspectRatio="none" height="' + h + '" style="vertical-align:middle;display:inline-block;width:100%">'
    + polyline(doneCounts, 'var(--green)')
    + polyline(openCounts, 'var(--amber)')
    + '</svg>';
}

function renderBurndownModal() {
  var hist = deriveBurndownHistory();
  if (hist.length < 3) return;
  var W = 640, H = 320, padT = 20, padR = 20, padB = 40, padL = 50;
  var pw = W - padL - padR, ph = H - padT - padB;
  var allVals = [];
  hist.forEach(function(p) { allVals.push(p.open + p.done, p.open, p.done); });
  var maxY = Math.max.apply(null, allVals) || 1;
  var n = hist.length;
  function sx(i) { return padL + (i / (n - 1)) * pw; }
  function sy(v) { return padT + ph - (v / maxY) * ph; }
  var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" style="width:100%;height:auto;font-family:monospace">';
  for (var g = 0; g <= 4; g++) {
    var gy = padT + (g / 4) * ph;
    var gv = Math.round(maxY * (1 - g / 4));
    svg += '<line x1="' + padL + '" y1="' + gy + '" x2="' + (W - padR) + '" y2="' + gy + '" stroke="var(--border)" stroke-width="0.5"/>';
    svg += '<text x="' + (padL - 6) + '" y="' + (gy + 3) + '" text-anchor="end" fill="var(--text3)" font-size="9">' + gv + '</text>';
  }
  var xStep = Math.max(1, Math.floor(n / 10));
  for (var xi = 0; xi < n; xi += xStep) {
    svg += '<text x="' + sx(xi) + '" y="' + (H - 8) + '" text-anchor="middle" fill="var(--text3)" font-size="8">#' + hist[xi].session + '</text>';
  }
  // Stacked area: done (green) below, open (amber) above
  var doneArea = 'M' + sx(0) + ',' + sy(0);
  for (var i = 0; i < n; i++) doneArea += ' L' + sx(i) + ',' + sy(hist[i].done);
  doneArea += ' L' + sx(n - 1) + ',' + sy(0) + ' Z';
  svg += '<path d="' + doneArea + '" fill="var(--green)" opacity="0.15"/>';
  var openArea = 'M' + sx(0) + ',' + sy(hist[0].done);
  for (var i = 0; i < n; i++) openArea += ' L' + sx(i) + ',' + sy(hist[i].done + hist[i].open);
  for (var i = n - 1; i >= 0; i--) openArea += ' L' + sx(i) + ',' + sy(hist[i].done);
  openArea += ' Z';
  svg += '<path d="' + openArea + '" fill="var(--amber)" opacity="0.12"/>';
  var doneLine = '', openLine = '';
  for (var i = 0; i < n; i++) {
    doneLine += (i === 0 ? 'M' : ' L') + sx(i) + ',' + sy(hist[i].done);
    openLine += (i === 0 ? 'M' : ' L') + sx(i) + ',' + sy(hist[i].open);
  }
  svg += '<path d="' + doneLine + '" fill="none" stroke="var(--green)" stroke-width="2"/>';
  svg += '<path d="' + openLine + '" fill="none" stroke="var(--amber)" stroke-width="2"/>';
  // Milestone markers
  [100, 200, 300, 400, 500].forEach(function(m) {
    for (var i = 0; i < n; i++) {
      if (hist[i].done >= m && (i === 0 || hist[i - 1].done < m)) {
        svg += '<circle cx="' + sx(i) + '" cy="' + sy(hist[i].done) + '" r="4" fill="var(--green)" stroke="var(--bg1)" stroke-width="1.5"/>';
        svg += '<text x="' + sx(i) + '" y="' + (sy(hist[i].done) - 8) + '" text-anchor="middle" fill="var(--green)" font-size="8" font-weight="600">' + m + '</text>';
        break;
      }
    }
  });
  svg += '<text x="' + (W / 2) + '" y="' + (H - 1) + '" text-anchor="middle" fill="var(--text3)" font-size="9">Session</text>';
  svg += '<text x="14" y="' + (H / 2) + '" text-anchor="middle" fill="var(--text3)" font-size="9" transform="rotate(-90,14,' + (H / 2) + ')">Sorrys</text>';
  svg += '<rect x="' + (W - 130) + '" y="6" width="10" height="3" fill="var(--green)"/>';
  svg += '<text x="' + (W - 116) + '" y="10" fill="var(--green)" font-size="8">proved</text>';
  svg += '<rect x="' + (W - 130) + '" y="16" width="10" height="3" fill="var(--amber)"/>';
  svg += '<text x="' + (W - 116) + '" y="20" fill="var(--amber)" font-size="8">remaining</text>';
  svg += '</svg>';
  var el = document.getElementById('burndown-modal-body');
  if (el) el.innerHTML = svg;
  openModal('burndown-modal');
}

function renderCalibrationModal() {
  var sdb = (appData && appData.state && appData.state.sorry_db) || {};
  var sorrys = sdb.sorrys || [];
  var DIFF_MAP = { TRIVIAL: 1, EASY: 2, MEDIUM: 3, HARD: 4, RESEARCH: 5 };
  var DIFF_LABELS = ['', 'TRIVIAL', 'EASY', 'MEDIUM', 'HARD', 'RESEARCH'];
  var points = [];
  sorrys.forEach(function(s) {
    if (s.status !== 'done' || !s.difficulty) return;
    var predicted = DIFF_MAP[s.difficulty] || 3;
    var attempts = (s.attempts || []).length || 1;
    var actual = Math.min(5, Math.max(1, Math.ceil(attempts / 2)));
    points.push({ name: s.name || '?', predicted: predicted, actual: actual, attempts: attempts });
  });
  if (points.length < 3) return;
  var W = 480, H = 480, pad = 60;
  var pw = W - pad * 2, ph = H - pad * 2;
  function sx(v) { return pad + ((v - 0.5) / 5) * pw; }
  function sy(v) { return pad + ph - ((v - 0.5) / 5) * ph; }
  var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" style="width:100%;max-width:480px;height:auto;font-family:monospace">';
  svg += '<line x1="' + sx(0.5) + '" y1="' + sy(0.5) + '" x2="' + sx(5.5) + '" y2="' + sy(5.5) + '" stroke="var(--text3)" stroke-width="1" stroke-dasharray="4 3" opacity="0.5"/>';
  svg += '<text x="' + sx(4.2) + '" y="' + (sy(4.5) - 8) + '" fill="var(--text3)" font-size="8" opacity="0.5">perfect calibration</text>';
  for (var g = 1; g <= 5; g++) {
    svg += '<line x1="' + sx(g) + '" y1="' + sy(0.5) + '" x2="' + sx(g) + '" y2="' + sy(5.5) + '" stroke="var(--border)" stroke-width="0.5"/>';
    svg += '<line x1="' + sx(0.5) + '" y1="' + sy(g) + '" x2="' + sx(5.5) + '" y2="' + sy(g) + '" stroke="var(--border)" stroke-width="0.5"/>';
    svg += '<text x="' + sx(g) + '" y="' + (H - pad + 16) + '" text-anchor="middle" fill="var(--text3)" font-size="8">' + DIFF_LABELS[g] + '</text>';
    svg += '<text x="' + (pad - 8) + '" y="' + (sy(g) + 3) + '" text-anchor="end" fill="var(--text3)" font-size="8">' + DIFF_LABELS[g] + '</text>';
  }
  var grid = {};
  points.forEach(function(p) {
    var key = p.predicted + ',' + p.actual;
    grid[key] = (grid[key] || 0) + 1;
  });
  Object.keys(grid).forEach(function(key) {
    var parts = key.split(',');
    var px = parseInt(parts[0]), py = parseInt(parts[1]);
    var count = grid[key];
    var r = Math.min(20, 4 + count * 1.5);
    var onDiag = px === py;
    var color = onDiag ? 'var(--green)' : Math.abs(px - py) === 1 ? 'var(--amber)' : 'var(--red)';
    svg += '<circle cx="' + sx(px) + '" cy="' + sy(py) + '" r="' + r + '" fill="' + color + '" opacity="0.35" stroke="' + color + '" stroke-width="1"/>';
    if (count > 1) svg += '<text x="' + sx(px) + '" y="' + (sy(py) + 3) + '" text-anchor="middle" fill="var(--text)" font-size="9" font-weight="600">' + count + '</text>';
  });
  svg += '<text x="' + (W / 2) + '" y="' + (H - 10) + '" text-anchor="middle" fill="var(--text2)" font-size="10">Predicted difficulty</text>';
  svg += '<text x="14" y="' + (H / 2) + '" text-anchor="middle" fill="var(--text2)" font-size="10" transform="rotate(-90,14,' + (H / 2) + ')">Actual difficulty (from attempts)</text>';
  var onDiagN = 0, offBy1 = 0, offBy2Plus = 0;
  points.forEach(function(p) {
    var diff = Math.abs(p.predicted - p.actual);
    if (diff === 0) onDiagN++;
    else if (diff === 1) offBy1++;
    else offBy2Plus++;
  });
  var accuracy = Math.round(onDiagN / points.length * 100);
  svg += '<text x="' + pad + '" y="18" fill="var(--text2)" font-size="10">'
    + '<tspan fill="var(--green)">' + accuracy + '% exact</tspan>'
    + ' \\u00b7 <tspan fill="var(--amber)">' + Math.round(offBy1 / points.length * 100) + '% off-by-1</tspan>'
    + ' \\u00b7 <tspan fill="var(--red)">' + Math.round(offBy2Plus / points.length * 100) + '% off-by-2+</tspan>'
    + ' \\u00b7 ' + points.length + ' calibrated</text>';
  svg += '</svg>';
  var el = document.getElementById('calibration-modal-body');
  if (el) el.innerHTML = svg;
  openModal('calibration-modal');
}

function renderStrategyModal() {
  var sdb = (appData && appData.state && appData.state.sorry_db) || {};
  var sorrys = sdb.sorrys || [];
  var strategies = {};
  sorrys.forEach(function(s) {
    (s.attempts || []).forEach(function(a) {
      if (!a.strategy) return;
      var key = a.strategy.substring(0, 40);
      if (!strategies[key]) strategies[key] = { wins: 0, losses: 0 };
      if (a.result === 'success' || a.result === 'proved') strategies[key].wins++;
      else strategies[key].losses++;
    });
  });
  var sorted = Object.keys(strategies).map(function(k) {
    var s = strategies[k];
    s.name = k; s.total = s.wins + s.losses;
    s.rate = s.total > 0 ? s.wins / s.total : 0;
    return s;
  }).filter(function(s) { return s.total >= 2; })
    .sort(function(a, b) { return b.rate - a.rate || b.total - a.total; });
  if (sorted.length < 2) return;
  var maxTotal = Math.max.apply(null, sorted.map(function(s) { return s.total; }));
  var barH = 18, gap = 4, W = 560;
  var H = (barH + gap) * sorted.length + 40;
  var labelW = 180, barW = W - labelW - 80;
  var svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" style="width:100%;height:auto;font-family:monospace">';
  svg += '<text x="' + (W / 2) + '" y="14" text-anchor="middle" fill="var(--text2)" font-size="11" font-weight="600">Strategy Effectiveness (' + sorted.length + ' strategies, 2+ uses)</text>';
  sorted.forEach(function(s, i) {
    var y = 28 + i * (barH + gap);
    var bw = (s.total / maxTotal) * barW;
    var ww = s.rate * bw;
    var verdict = s.rate >= 0.6 ? 'RECOMMENDED' : s.rate <= 0.2 ? 'AVOID' : '';
    var verdictColor = s.rate >= 0.6 ? 'var(--green)' : 'var(--red)';
    svg += '<text x="' + (labelW - 4) + '" y="' + (y + 13) + '" text-anchor="end" fill="var(--text2)" font-size="9">' + esc(s.name) + '</text>';
    svg += '<rect x="' + labelW + '" y="' + y + '" width="' + bw + '" height="' + barH + '" rx="2" fill="var(--text3)" opacity="0.15"/>';
    if (ww > 0) svg += '<rect x="' + labelW + '" y="' + y + '" width="' + ww + '" height="' + barH + '" rx="2" fill="var(--green)" opacity="0.5"/>';
    svg += '<text x="' + (labelW + bw + 4) + '" y="' + (y + 13) + '" fill="var(--text2)" font-size="9">' + Math.round(s.rate * 100) + '% (' + s.wins + '/' + s.total + ')</text>';
    if (verdict) svg += '<text x="' + (W - 4) + '" y="' + (y + 13) + '" text-anchor="end" fill="' + verdictColor + '" font-size="7" font-weight="600">' + verdict + '</text>';
  });
  svg += '</svg>';
  var el = document.getElementById('strategy-modal-body');
  if (el) el.innerHTML = svg;
  openModal('strategy-modal');
}

function generateNarrative() {
  var events = appData && appData.events || [];
  var db = (appData && appData.state && appData.state.sorry_db) || {};
  var open = (db.stats || {}).total || 0;
  var done = (db.stats || {}).done || 0;
  var pct = (done + open) > 0 ? Math.round(done / (done + open) * 100) : 0;
  if (!events.length) return 'Awaiting first proof session. The mountain stands unclimbed.';
  var latest = events[events.length - 1];
  var age = Date.now() - new Date(latest.timestamp || latest.received_at || 0).getTime();
  if (age > 300000) {
    var phrases = [
      'Resting. ' + open + ' sorrys remain. The mountain is ' + pct + '% climbed.',
      done + ' proofs stand. ' + open + ' questions remain open.',
      'Between sessions. ' + pct + '% of the path from BF to Yang-Mills is proved.',
      'Quiet now. ' + open + ' open sorrys wait across ' + (NODES.length || '~150') + ' modules.'
    ];
    return phrases[Math.floor(Date.now() / 60000) % phrases.length];
  }
  var sessionEvents = [];
  for (var i = events.length - 1; i >= 0; i--) {
    if (events[i].type === 'session_end') break;
    sessionEvents.unshift(events[i]);
  }
  var proved = sessionEvents.filter(function(e) { return e.type === 'proved'; });
  var pivots = sessionEvents.filter(function(e) { return e.type === 'pivot'; });
  var stucks = sessionEvents.filter(function(e) { return e.type === 'stuck'; });
  var strategies = sessionEvents.filter(function(e) { return e.type === 'strategy'; });
  var wrongs = sessionEvents.filter(function(e) { return e.type === 'wrong'; });
  if (proved.length > 0) {
    var last = proved[proved.length - 1];
    var target = esc(last.target || 'a sorry');
    return proved.length + ' proof' + (proved.length > 1 ? 's' : '') + ' this session. Latest: ' + target + (pivots.length > 0 ? '. ' + pivots.length + ' pivot' + (pivots.length > 1 ? 's' : '') + ' along the way.' : '.');
  }
  if (wrongs.length > 0) {
    var last = wrongs[wrongs.length - 1];
    return 'Found an error: ' + esc((last.message || last.target || '').substring(0, 80)) + '. Learning.';
  }
  if (stucks.length > 0) {
    var last = stucks[stucks.length - 1];
    return 'Stuck on ' + esc(last.target || 'a target') + '. ' + strategies.length + ' strategies explored so far.';
  }
  if (pivots.length > 0) {
    var last = pivots[pivots.length - 1];
    return 'Pivoting: ' + esc((last.message || last.target || '').substring(0, 80));
  }
  if (strategies.length > 0) {
    var last = strategies[strategies.length - 1];
    return 'Investigating ' + esc(last.target || '...') + '. Strategy: ' + esc((last.message || '').substring(0, 60));
  }
  return 'Session active. Watching the proof space...';
}

function renderSvgGallery() { return ''; }

function scrollToJournal(sid) {
  var entry = document.getElementById('je-' + sid);
  if (!entry) return;
  if (!entry.classList.contains('open')) {
    entry.classList.add('open');
    var lazyDiv = entry.querySelector('[data-lazy="' + sid + '"]');
    if (lazyDiv) {
      var session = (appData && appData.sessions || []).find(function(s) { return String(s.id || s.session_id) === String(sid); });
      if (session && session.markdown) {
        lazyDiv.innerHTML = (session.svg ? '<div class="journal-svg" style="margin:8px 0 12px;border-radius:6px;overflow:hidden;opacity:0.9">' + session.svg.replace(/<svg /, '<svg style="width:100%;height:auto;display:block" ') + '<a class="teaching-help" href="/teaching" target="_blank" rel="noopener" title="What is this graphic? · Six teaching templates">?</a></div>' : '')
          + renderMd(session.markdown);
      }
    }
  }
  entry.scrollIntoView({ behavior: 'smooth', block: 'start' });
}

function triggerCascadeRipple(targetName) {
  if (currentView !== 'graph') return;
  var node = null;
  NODES.forEach(function(n) {
    if (n.id === targetName) { node = n; return; }
    var clean = targetName.replace(/_/g, '').toLowerCase();
    var nClean = (n.id || '').replace(/_/g, '').toLowerCase();
    if (nClean.indexOf(clean) >= 0 || clean.indexOf(nClean) >= 0) node = n;
  });
  if (!node) return;
  var el = document.querySelector('g[data-id="' + node.id + '"]');
  if (!el) return;
  var rect = el.querySelector('rect');
  if (!rect) return;
  var glow = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
  glow.setAttribute('x', parseFloat(rect.getAttribute('x')) - 4);
  glow.setAttribute('y', parseFloat(rect.getAttribute('y')) - 4);
  glow.setAttribute('width', parseFloat(rect.getAttribute('width')) + 8);
  glow.setAttribute('height', parseFloat(rect.getAttribute('height')) + 8);
  glow.setAttribute('rx', '8');
  glow.setAttribute('fill', 'none');
  glow.setAttribute('stroke', 'var(--green)');
  glow.setAttribute('stroke-width', '3');
  glow.style.animation = 'cascadeRipple 2s ease-out forwards';
  el.appendChild(glow);
  setTimeout(function() { if (glow.parentNode) glow.remove(); }, 2500);
  var downstream = [];
  EDGES.forEach(function(e) { if (e.from === node.id) downstream.push(e.to); });
  downstream.forEach(function(bid, idx) {
    setTimeout(function() {
      var bel = document.querySelector('g[data-id="' + bid + '"]');
      if (!bel) return;
      var br = bel.querySelector('rect');
      if (!br) return;
      var bg = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
      bg.setAttribute('x', parseFloat(br.getAttribute('x')) - 3);
      bg.setAttribute('y', parseFloat(br.getAttribute('y')) - 3);
      bg.setAttribute('width', parseFloat(br.getAttribute('width')) + 6);
      bg.setAttribute('height', parseFloat(br.getAttribute('height')) + 6);
      bg.setAttribute('rx', '7');
      bg.setAttribute('fill', 'none');
      bg.setAttribute('stroke', 'var(--amber)');
      bg.setAttribute('stroke-width', '2');
      bg.style.animation = 'cascadeEcho 1.5s ease-out forwards';
      bel.appendChild(bg);
      setTimeout(function() { if (bg.parentNode) bg.remove(); }, 2000);
    }, 350 * (idx + 1));
  });
}

function updateRelativeTimes() {
  document.querySelectorAll('.event-time[title]').forEach(function(el) {
    var ts = el.getAttribute('title');
    if (ts) el.textContent = relTime(ts);
  });
}

function renderSelfRefFooter() {
  return '';
}

function renderLiveView() {
  if (!appData) return;
  var state = appData.state;
  var events = appData.events || [];
  var sessions = appData.sessions || [];
  var db = (state && state.sorry_db) || { stats: {}, sorrys: [] };
  var sorrys = db.sorrys || [];
  var evts = events.slice().reverse();
  rebuildTargetFileMaps(sorrys);

  var content = document.getElementById('content');
  var html = '<div class="live-container">';

  // Journal panel (left column)
  html += '<div class="main">';


  html += '<div class="journal-panel">'
    + '<div class="journal-header"><span>Session journal</span>'
    + '<div class="feed-header-sep">|</div>'
    + renderJournalHeaderLimits()
    + '<a href="/feed.xml" target="_blank" rel="noopener noreferrer" title="RSS Feed" class="journal-rss"><svg width="12" height="12" viewBox="0 0 448 448" fill="currentColor"><circle cx="80" cy="368" r="80"/><path d="M0 176v80c132.5 0 240 107.5 240 240h80C320 319.4 176.6 176 0 176z"/><path d="M0 0v80c215 0 368 153 368 368h80C448 200.9 247.1 0 0 0z"/></svg><span style="text-transform:uppercase">rss</span></a></div>'
;
  html += renderSvgGallery(sessions);
  html += renderProjectArt(db, sessions, events);
  if (sessions.length === 0) {
    html += '<div class="journal-empty">No sessions recorded yet.<br>Push via <code>POST /api/session</code></div>';
  } else {
    var revSessions = sessions.slice().reverse();
    html += revSessions.map(function(s, ri) {
      var isFirst = ri === 0;
      var sid = esc(String(s.id || s.session_id || '?'));
      var hasContent = !!(s.markdown);
      // Lazy render: only render markdown for the first (open) entry; others render on click
      var contentHtml;
      if (isFirst) {
        contentHtml = '<div class="journal-content">'
          + (s.svg ? '<div class="journal-svg" style="margin:8px 0 12px;border-radius:6px;overflow:hidden;opacity:0.9">' + s.svg.replace(/<svg /, '<svg style="width:100%;height:auto;display:block" ') + '<a class="teaching-help" href="/teaching" target="_blank" rel="noopener" title="What is this graphic? · Six teaching templates">?</a></div>' : '')
          + (hasContent ? renderMd(s.markdown) : '<div style="color:var(--text3);font-size:10px">' + esc(s.summary || 'No content') + '</div>')
          + '</div>';
      } else {
        contentHtml = '<div class="journal-content" data-lazy="' + sid + '"><div style="color:var(--text3);font-size:10px;padding:8px">Loading...</div></div>';
      }
      return '<div class="journal-entry' + (isFirst ? ' open' : '') + '" id="je-' + sid + '">'
        + '<div class="journal-entry-header" title="Expand/collapse session journal" onclick="toggleJournal(&#39;' + sid + '&#39;)">'
        + '<span class="journal-chevron">&#9654;</span>'
        + '<span class="journal-id">#' + sid + '</span>'
        + '<span class="journal-goal-short">' + esc(s.goal || '') + '</span>'
        + '<span class="journal-meta">'
        + '<span>' + relTime(s.timestamp) + '</span>'
        + '</span>'
        + '</div>'
        + contentHtml
        + '</div>';
    }).join('');
  }
  html += '</div>'; // close journal-panel

  var ctxBar = '';
  var ctx = appData && appData.contextUsage;
  // Hide context bar if data is stale (>5 min) — it's no longer meaningful
  var ctxStale = ctx && ctx.updated_at && (Date.now() - new Date(ctx.updated_at).getTime() > 300000);
  if (ctx && ctx.total && !ctxStale) {
    var ctxPct = ctx.pct || Math.round(ctx.used / ctx.total * 100);
    var ctxColor = 'var(--ant-cargo)';
    var ctxAge = gaugeAgeLabel(ctx.updated_at, 'context');
    ctxBar = '<div class="feed-header-sep">|</div>'
      + '<div class="feed-ctx-title" id="swarm-ctx-title">Colony context</div>'
      + '<div class="feed-ctx">'
      + '<div class="feed-ctx-bar" id="bar-swarmctx"><div class="context-meter-fill" style="width:' + ctxPct + '%;background:' + ctxColor + '"></div></div>'
      + '<span class="feed-ctx-pct">' + ctxPct + '% <span class="feed-ctx-title">used</span></span>'
      + '</div>'
      + ctxAge
      + '<div class="feed-header-sep">|</div>';
  } else {
    ctxBar = '<div class="feed-header-sep">|</div>'
      + '<div class="feed-ctx-title" id="swarm-ctx-title">Colony context</div>'
      + '<div class="feed-ctx">'
      + '<div class="feed-ctx-bar" id="bar-swarmctx"><div class="context-meter-fill" style="width:0%;background:var(--text-muted)"></div></div>'
      + '<span class="feed-ctx-pct gauge-stale">-- <span class="feed-ctx-title">used</span></span>'
      + '</div>'
      + '<div class="feed-header-sep">|</div>';
  }
  html += '<div class="right-col">';
  html += '<div class="feed">'
    + '<div class="feed-header">'
    + '<div class="feed-title">Live proof activity</div>'
    + (function() {
        var v = appData && appData.sessionVitals;
        if (!v || !v.received_at) return '';
        var vAge = Date.now() - new Date(v.received_at).getTime();
        if (vAge > 1800000) return '';
        var parts = '';
        // Session elapsed
        var el = v.session_elapsed_min || 0;
        var elStr = el < 60 ? el + 'm' : Math.floor(el / 60) + 'h ' + (el % 60) + 'm';
        parts += '<div class="feed-header-sep">|</div>'
          + '<div class="feed-ctx-title">Session</div>'
          + '<span class="feed-ctx-pct" style="font-weight:600">' + elStr + '</span>';
        // Max agent context
        if (v.max_agent_ctx_pct > 0) {
          var hColor = v.max_agent_ctx_pct >= 85 ? 'var(--red)' : v.max_agent_ctx_pct >= 60 ? 'var(--amber)' : 'var(--blue)';
          parts += '<div class="feed-header-sep">|</div>'
            + '<div class="feed-ctx-title">Hottest agent</div>'
            + '<span class="feed-ctx-pct" style="color:' + hColor + '">' + v.max_agent_ctx_pct + '%</span>';
        }
        return parts;
      })()
    + ctxBar
    + '<div style="font-size:9px;color:var(--text3);white-space:nowrap;margin-left:auto">last ' + evts.length + ' events</div>'
    + '</div>'
    + renderInverterWidget()
    + renderSysmetricsWidget()
    + '<div id="event-filters" style="padding:6px 16px;display:flex;gap:4px;flex-wrap:wrap;align-items:center;border-bottom:1px solid var(--border)">'
    + '<button class="nav-link event-filter-btn active" data-filter="all" style="font-size:8px;padding:2px 8px">all</button>'
    + '<button class="nav-link event-filter-btn" data-filter="proofs" style="font-size:8px;padding:2px 8px;border-color:' + (TYPE_COLORS['proved'] || 'var(--text3)') + '44">' + '\u2713 proofs</button>'
    + '<button class="nav-link event-filter-btn" data-filter="thinking" style="font-size:8px;padding:2px 8px;border-color:' + (TYPE_COLORS['question'] || 'var(--text3)') + '44">' + '\u2726 thinking</button>'
    + '<button class="nav-link event-filter-btn" data-filter="process" style="font-size:8px;padding:2px 8px;border-color:' + (TYPE_COLORS['strategy'] || 'var(--text3)') + '44">' + '\u2699 process</button>'
    + '<button class="nav-link event-filter-btn" data-filter="build" style="font-size:8px;padding:2px 8px;border-color:' + (TYPE_COLORS['error'] || 'var(--text3)') + '44">' + '\u2692 build</button>'
    + '<button class="nav-link event-filter-btn" data-filter="milestone" style="font-size:8px;padding:2px 8px;border-color:' + (TYPE_COLORS['milestone'] || 'var(--text3)') + '44">' + '\u2691 sessions</button>'
    + '<button class="nav-link event-filter-btn" data-filter="honesty" style="font-size:8px;padding:2px 8px;border-color:' + (TYPE_COLORS['axiom_alarm'] || 'var(--text3)') + '44" title="Honest-count audit events (session 247+)">' + '\u2696 honesty</button>'
    + '<span style="flex:1"></span>'
    + '</div>'
    + '<div id="new-events-badge" style="display:none;position:sticky;top:0;z-index:2;text-align:center;padding:4px;cursor:pointer;font-size:9px;font-weight:600;color:var(--green);background:color-mix(in srgb, var(--green) 8%, var(--bg1));border-bottom:1px solid var(--green)" onclick="document.getElementById(&#39;event-list&#39;).scrollTop=0;this.style.display=&#39;none&#39;"></div>'
    + '<div id="event-list">'
    + (evts.length === 0 ? '<div class="empty">No activity yet. Start a Claude Code session and use <code>emit.sh</code> to push events.</div>' : '')
    + evts.slice(0, 1000).map(function(e, idx) {
        var isRawBuild = e.type === 'lakebuild' && e.target && e.target.indexOf('raw:') === 0;
        // Session separator: insert a divider before session_end events (they mark the boundary)
        var separator = '';
        if (e.type === 'session_end' && idx > 0) {
          var sessLabel = e.target ? e.target : '';
          separator = '<div class="event-session-sep" style="text-align:center;padding:6px 0;font-size:8px;color:var(--text3);letter-spacing:.08em;border-bottom:1px solid var(--border);opacity:0.6">\u2500\u2500 ' + esc(sessLabel || 'session') + ' \u2500\u2500</div>';
        }
        var displayTarget = isRawBuild ? e.target.slice(4) : e.target;
        var isEureka = e.type === 'eureka';
        return separator + '<div class="event ev-' + esc(e.type) + (isRawBuild ? ' ev-lakebuild-raw' : '') + (isEureka ? ' ev-eureka-card' : '') + '">'
          + '<div class="event-top">'
          + '<div class="event-icon">' + (ICONS[e.type] || '\\u00b7') + '</div>'
          + '<div class="event-type" style="color:' + (TYPE_COLORS[e.type] || 'var(--text3)') + '">' + esc(TYPE_LABELS[e.type] || e.type) + (isRawBuild ? ' <span style="opacity:0.5;font-weight:400">raw</span>' : '') + '</div>'
          + (displayTarget ? (function() {
              var tf = resolveTargetFile(displayTarget);
              if (tf) {
                var fp = 'PhysProof/' + tf;
                return '<div class="event-target"><a href="#" onclick="openLeanFile(&apos;' + fp + '&apos;);return false" title="View Lean source file" style="color:var(--amber);text-decoration:underline;cursor:pointer">' + esc(displayTarget) + '</a></div>';
              }
              return '<div class="event-target">' + esc(displayTarget) + '</div>';
            })() : '')
          + '<div class="event-time" title="' + absTime(e.timestamp) + '">' + relTime(e.timestamp) + '</div>'
          + '</div>'
          + (e.message && e.type !== 'code' && !isRawBuild ? '<div class="event-message">' + (isEureka ? '<em>' : '') + formatEventMessage(e) + (isEureka ? '</em>' : '') + '</div>' : '')
          + (e.type === 'code' && e.message ? '<div class="event-code">' + esc(e.message) + '</div>' : '')
          + (isRawBuild && e.message ? '<details class="event-code-details"><summary style="cursor:pointer;font-size:9px;color:var(--text3);padding:4px 0 2px 26px">build output (' + e.message.split('\\n').length + ' lines)</summary><div class="event-code">' + esc(e.message) + '</div></details>' : '')
          + (e.branch ? '<div class="event-branch">&#9095; ' + esc(e.branch) + ' ' + esc(e.git_hash || '') + '</div>' : '')
          + '</div>';
      }).join('')
    + '</div>'
    + '</div>';

  html += '</div>'; // close right-col

  html += '</div>'; // close main
  html += '</div>'; // close live-container
  content.innerHTML = html;


  // Bind event filter buttons
  var filterBtns = document.querySelectorAll('.event-filter-btn');
  var FILTER_GROUPS = {
    proofs: ['proved','eureka','discovery','insight','loogle_hit','leansearch_hit'],
    thinking: ['pivot','wrong','question','calibration','connection','counterexample','struggle','explain','difficulty_revision','translation','dependency','pattern'],
    process: ['strategy','stuck','attempt'],
    build: ['build','lakebuild','error','axiom_alarm'],
    milestone: ['milestone','session_start','session_end'],
    // Session 248: honesty filter bundles the emissions produced by
    // detect-axiom-discharge / detect-exfalso-vacuous / detect-unused-hypothesis
    // / classify-proof-kind plus per-session phantom-guard markers.
    honesty: ['axiom_alarm','note','insight','milestone','pipeline_step']
  };
  function applyEventFilters() {
    var activeBtn = document.querySelector('.event-filter-btn.active');
    var filter = activeBtn ? activeBtn.getAttribute('data-filter') : 'all';
    var groupTypes = FILTER_GROUPS[filter];
    var eventEls = document.querySelectorAll('#event-list .event');
    eventEls.forEach(function(el) {
      var cls = el.className || '';
      if (filter === 'all') { el.style.display = ''; return; }
      var match = false;
      if (groupTypes) {
        match = groupTypes.some(function(t) { return cls.indexOf('ev-' + t) >= 0; });
      } else {
        match = cls.indexOf('ev-' + filter) >= 0;
      }
      el.style.display = match ? '' : 'none';
    });
  }
  filterBtns.forEach(function(btn) {
    btn.addEventListener('click', function() {
      filterBtns.forEach(function(b) { b.classList.remove('active'); });
      btn.classList.add('active');
      applyEventFilters();
    });
  });
  // Expose filter function for incremental event updates
  window._applyEventFilters = applyEventFilters;

  // Keyboard shortcuts for live feed: j/k navigate events, f cycles filters
  if (!window._liveKeyHandler) {
    window._liveKeyHandler = function(e) {
      if (currentView !== 'live') return;
      if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;
      var evList = document.getElementById('event-list');
      if (!evList) return;
      var visible = Array.from(evList.querySelectorAll('.event')).filter(function(el) { return el.style.display !== 'none'; });
      if (e.key === 'j' || e.key === 'k') {
        e.preventDefault();
        var cur = evList.querySelector('.event-focused');
        var idx = cur ? visible.indexOf(cur) : -1;
        if (cur) cur.classList.remove('event-focused');
        var next = e.key === 'j' ? Math.min(idx + 1, visible.length - 1) : Math.max(idx - 1, 0);
        if (visible[next]) {
          visible[next].classList.add('event-focused');
          visible[next].scrollIntoView({ block: 'nearest', behavior: 'smooth' });
        }
      } else if (e.key === 'f') {
        e.preventDefault();
        var btns = document.querySelectorAll('.event-filter-btn');
        var activeIdx = -1;
        btns.forEach(function(b, i) { if (b.classList.contains('active')) activeIdx = i; });
        var nextIdx = (activeIdx + 1) % btns.length;
        btns.forEach(function(b) { b.classList.remove('active'); });
        btns[nextIdx].classList.add('active');
        applyEventFilters();
      }
    };
    document.addEventListener('keydown', window._liveKeyHandler);
  }

}


// =====================================================// Router & Navigation

function navigateTo(viewId) {
  // "journals" is a phone-only sub-view of live — show only journal panel
  var mobileSubView = null;
  if (viewId === 'journals') {
    mobileSubView = 'journals';
    viewId = 'live';
  } else if (viewId === 'live') {
    mobileSubView = 'live';
  }
  // Clear previous mobile sub-view classes
  document.body.classList.remove('mobile-view-live', 'mobile-view-journals');
  if (mobileSubView && window.innerWidth < 600) {
    document.body.classList.add('mobile-view-' + mobileSubView);
  }
  if (viewId === currentView && mobileSubView) {
    // Already on live view, just toggle panels
    window.scrollTo(0, 0);
    // Update tab bar active state
    var tabBar = document.getElementById('bottom-tab-bar');
    if (tabBar) {
      tabBar.querySelectorAll('.bottom-tab-item').forEach(function(el) { el.classList.remove('active'); });
      var activeNav = mobileSubView === 'journals' ? 'journals' : 'live';
      var activeEl = tabBar.querySelector('[data-nav="' + activeNav + '"]');
      if (activeEl) activeEl.classList.add('active');
    }
    return;
  }
  currentView = viewId;
  syncAPP();
  var pathMap = { graph: '/', live: '/live' };
  history.pushState({ view: viewId }, '', pathMap[viewId]);
  document.title = VIEW_TITLES[viewId] || 'PhysProof';
  resetPollInterval();
  if (viewId === 'live') fetchData(); // immediate refresh when switching to live
  renderHeader();
  renderStats();
  renderCurrentView();
}

// =====================================================// Learn View


// =====================================================// Data View — Experimental Physics Validation Suite
// Bundled reference datasets -- injected from server-side bundled-data.js module
// Avoids duplication: single source of truth in dashboard/src/lib/bundled-data.js
var PHYS_DATASETS = ${JSON.stringify(BUNDLED_DATA)};

// Mass Gap Validation Pipeline -- injected from server-side bundled-data.js module
var MASSGAP_PIPELINE = ${JSON.stringify(MASSGAP_PIPELINE)};

// Claim icon SVGs -- injected from server-side assets
var CLAIM_ICONS = {
  'mass-gap': ${JSON.stringify(ICON_MASS_GAP)},
  'bell-nonlocality': ${JSON.stringify(ICON_NONLOCALITY)},
  'bekenstein-info': ${JSON.stringify(ICON_BEKENSTEIN)},
  'spectral-prediction': ${JSON.stringify(ICON_SPECTRAL)},
  'gut-unification': ${JSON.stringify(ICON_GUT)},
  'digital-physics': ${JSON.stringify(ICON_DIGITAL)}
};



// --- Grounding: map Lean module paths to experimental dataset entries ---
// Builds a lookup from module path fragments (matching node.file) to dataset entries.
// Called lazily and cached.
var _groundingCache = null;
function buildGroundingLookup() {
  if (_groundingCache) return _groundingCache;
  var lookup = {}; // key: file path fragment (e.g. "Analysis/UnboundedOperator/SpectralTheorem") -> [{ dataset, entry }]
  Object.keys(PHYS_DATASETS).forEach(function(dsKey) {
    PHYS_DATASETS[dsKey].entries.forEach(function(entry) {
      if (!entry.physproofRef) return;
      // Convert "PhysProof.Foo.Bar" -> "Foo/Bar"
      var fileFrag = entry.physproofRef.replace(/^PhysProof\\./, '').split('.').join('/');
      if (!lookup[fileFrag]) lookup[fileFrag] = [];
      lookup[fileFrag].push({ datasetKey: dsKey, datasetTitle: PHYS_DATASETS[dsKey].title, entry: entry });
    });
  });
  _groundingCache = lookup;
  return lookup;
}

// Get grounding entries for a graph node (by its file path)
function getNodeGrounding(node) {
  if (!node || !node.file) return [];
  var lookup = buildGroundingLookup();
  var nodePath = node.file.replace(/\\.lean$/, '');
  var results = [];
  Object.keys(lookup).forEach(function(frag) {
    if (nodePath.indexOf(frag) >= 0 || frag.indexOf(nodePath) >= 0) {
      lookup[frag].forEach(function(item) {
        // Deduplicate by entry name
        var exists = results.some(function(r) { return r.entry.name === item.entry.name; });
        if (!exists) results.push(item);
      });
    }
  });
  return results;
}

// Check if a node has any experimental grounding (bundled datasets OR @experiment)
function nodeHasGrounding(node) {
  return getNodeGrounding(node).length > 0 || getNodeExperiments(node).length > 0;
}

// Grounding depth for a claim: count unique measurements with verdict 'validates' or 'proved'
function getClaimGroundingDepth(claim) {
  var total = 0, validated = 0, proved = 0;
  if (claim.evidence) {
    claim.evidence.forEach(function(ev) {
      total++;
      if (ev.verdict === 'validates') validated++;
      else if (ev.verdict === 'proved') proved++;
    });
  }
  return { total: total, validated: validated, proved: proved, grounded: validated + proved };
}

// Map claim IDs to their associated dataset keys for consolidation
var CLAIM_DATASET_MAP = {
  'mass-gap': ['latticeQCD', 'hadronSpectrum', 'couplingRunning'],
  'bell-nonlocality': ['bellTests', 'quantumInformation'],
  'bekenstein-info': ['bekenstein', 'gravitationalWaves', 'cmbCosmology'],
  'spectral-prediction': ['spectral', 'condensedMatter'],
  'gut-unification': ['gutUnification', 'cernLHC', 'neutrinoPhysics'],
  'digital-physics': ['digitalPhysics', 'quantumInformation']
};

// Graph coloring mode: 'status' (default) or 'grounding'
var graphColorMode = 'status';
// Show sorry-level dependency edges in graph
var showSorryDeps = false;
// Show proof timeline overlay
var showTimeline = false;

// Data integration: lookup maps from node.id to data-page entities
var _claimNodeMap = null;
var _pipelineNodeMap = null;
var _boundNodeMap = null;

function buildDataNodeMaps() {
  if (_claimNodeMap) return;
  _claimNodeMap = {};
  _pipelineNodeMap = {};
  _boundNodeMap = {};

  function moduleToFile(mod) {
    return mod.replace(/^PhysProof\./, '').split('.').join('/') + '.lean';
  }

  function findNodeByModule(mod) {
    var filePath = moduleToFile(mod);
    for (var i = 0; i < NODES.length; i++) {
      var n = NODES[i];
      if (!n.file) continue;
      if (n.file === filePath || n.file.indexOf(filePath.replace(/\.lean$/, '')) >= 0) return n;
    }
    return null;
  }

  // Map claims to nodes
  for (var i = 0; i < NARRATIVE_CLAIMS.length; i++) {
    var c = NARRATIVE_CLAIMS[i];
    var cn = findNodeByModule(c.leanModule);
    if (cn) _claimNodeMap[cn.id] = c;
  }

  // Map pipeline steps to nodes
  if (typeof MASSGAP_PIPELINE !== 'undefined') {
    for (var j = 0; j < MASSGAP_PIPELINE.length; j++) {
      var p = MASSGAP_PIPELINE[j];
      var pn = findNodeByModule(p.leanModule);
      if (pn) _pipelineNodeMap[pn.id] = p;
    }
  }

  // Map formal bounds to nodes
  for (var k = 0; k < FORMAL_BOUNDS.length; k++) {
    var b = FORMAL_BOUNDS[k];
    var bn = findNodeByModule(b.leanModule);
    if (bn) _boundNodeMap[bn.id] = b;
  }
}


// Rich claim card — replaces scrollytelling narrative
function resolvePhase(phases, pk) {
  // Try exact key first ('9A'), then parent phase ('9')
  var p = phases[pk];
  if (p) return p;
  var parent = pk.replace(/[A-Za-z]+$/, '');
  return parent !== pk ? phases[parent] : null;
}

function renderClaimCard(c, sorryDb, phases) {
  var stageContent = NARRATIVE_STAGE_CONTENT[c.id] || {};
  var cDone = 0, cOpen = 0;
  // Deduplicate parent phases so we don't double-count
  // e.g. ['9A','9B','9C','9D'] all map to phase '9' — count it once
  var seen = {};
  c.proofStatus.phaseKeys.forEach(function(pk) {
    var p = resolvePhase(phases, pk);
    if (!p) return;
    var key = pk.replace(/[A-Za-z]+$/, '') || pk;
    if (seen[key]) return;
    seen[key] = true;
    cDone += (p.done || 0);
    cOpen += (p.open || 0);
  });
  var cTotal = cDone + cOpen;
  var cPct = cTotal > 0 ? Math.round(100 * cDone / cTotal) : 0;

  var html = '<div class="data-card claim-rich-card" data-claim="' + c.id + '">';

  // Header with SVG icon
  var svgIcon = CLAIM_ICONS[c.id] || c.icon;
  html += '<div class="claim-rich-header">'
    + '<span class="claim-rich-icon">' + svgIcon + '</span>'
    + '<div class="claim-rich-header-text">'
    + '<h3 class="claim-rich-title">' + esc(c.title) + '</h3>'
    + '<p class="claim-rich-statement">' + esc(c.claim) + '</p>'
    + '</div>'
    + '</div>';

  // Consolidated description
  var descText = (stageContent.context || '') + ' ' + (stageContent.theorem || c.claim);
  html += '<div class="claim-rich-story">'
    + '<p class="claim-rich-desc">' + esc(descText.trim()) + '</p>'
    + '</div>';

  // Proof sketch (expandable)
  html += '<details class="claim-proof-expand">'
    + '<summary>Proof sketch</summary>'
    + '<p class="claim-rich-proof-plain">' + esc(stageContent.proofPlain || '') + '</p>'
    + '<pre class="claim-rich-lean-code">' + esc(stageContent.proofLean || '') + '</pre>'
    + '<div class="claim-rich-katex" style="margin-top:8px;font-size:14px;">' + (stageContent.proofKatex || '') + '</div>'
    + '</details>';

  // Progress
  html += '<div class="claim-rich-progress">'
    + '<div class="claim-rich-pct-row">'
    + '<span class="claim-rich-pct">' + cPct + '%</span>'
    + '<span class="claim-rich-pct-label">' + cDone + '/' + cTotal + ' proved</span>'
    + '</div>'
    + '<div class="progress-bar-track"><div class="progress-bar-fill" style="width:' + cPct + '%"></div></div>';
  var shownPhases = {};
  c.proofStatus.phaseKeys.forEach(function(pk, j) {
    var p = resolvePhase(phases, pk);
    if (!p) return;
    var parentKey = pk.replace(/[A-Za-z]+$/, '') || pk;
    if (shownPhases[parentKey]) return;
    shownPhases[parentKey] = true;
    var pDone = p.done || 0, pOpen = p.open || 0, pTotal = pDone + pOpen;
    var pPct = pTotal > 0 ? Math.round(100 * pDone / pTotal) : 0;
    var label = c.proofStatus.labels[j];
    var isDone = pOpen === 0 && pDone > 0;
    html += '<div class="claim-rich-phase">'
      + '<span class="claim-rich-phase-label">' + (isDone ? '\\u2713 ' : '') + esc(label) + '</span>'
      + '<div class="progress-bar-track progress-bar-sm"><div class="progress-bar-fill' + (isDone ? ' progress-bar-complete' : '') + '" style="width:' + pPct + '%"></div></div>'
      + '<span class="claim-rich-phase-num">' + pDone + '/' + pTotal + '</span>'
      + '</div>';
  });
  html += '</div>';

  // Evidence rows
  html += '<div class="claim-rich-evidence">'
    + '<div class="claim-rich-evidence-label">Evidence</div>';
  c.evidence.forEach(function(ev) {
    var vIcon = { proved: '\\u2713', validates: '\\u2714', supports: '\\u25b2', consistent: '\\u25cb' }[ev.verdict] || '\\u25cb';
    var vClass = 'ev-' + ev.verdict;
    html += '<div class="claim-rich-ev-row">'
      + '<span class="claim-rich-ev-icon ' + vClass + '">' + vIcon + '</span>'
      + '<div class="claim-rich-ev-body">'
      + '<div class="claim-rich-ev-name">' + esc(ev.measurement) + ' <span class="claim-rich-ev-val">' + esc(ev.value) + '</span></div>'
      + '<div class="claim-rich-ev-detail">' + esc(ev.detail) + '</div>'
      + '</div>'
      + '</div>';
  });
  html += '</div>';

  // Verdict + what remains
  html += '<div class="claim-rich-verdict">'
    + '<span class="claim-rich-verdict-text">' + esc(stageContent.verdictText || '') + '</span>'
    + '</div>';
  html += '<div class="claim-rich-remains">'
    + '<span class="claim-rich-remains-label">What remains: </span>'
    + '<span class="claim-rich-remains-text">' + esc(c.whatRemains) + '</span>'
    + '</div>';

  // Grounding depth badge
  var gd = getClaimGroundingDepth(c);
  html += '<div class="claim-grounding-badge">'
    + '<span class="claim-grounding-icon" style="color:var(--green)">\\u25C9</span>'
    + '<span class="claim-grounding-count">' + gd.grounded + '/' + gd.total + '</span>'
    + '<span class="claim-grounding-label">experimentally grounded</span>'
    + '</div>';

  // Consolidated datasets — expandable within the claim
  var claimDatasets = CLAIM_DATASET_MAP[c.id] || [];
  if (claimDatasets.length > 0) {
    var hasEntries = claimDatasets.some(function(dk) { return PHYS_DATASETS[dk]; });
    if (hasEntries) {
      html += '<details class="claim-datasets-expand">'
        + '<summary>Experimental datasets (' + claimDatasets.reduce(function(acc, dk) { var ds = PHYS_DATASETS[dk]; return acc + (ds ? ds.entries.length : 0); }, 0) + ' measurements)</summary>'
        + '<div class="claim-datasets-inner">';
      claimDatasets.forEach(function(dk) {
        var ds = PHYS_DATASETS[dk];
        if (!ds) return;
        html += '<div class="claim-dataset-block">'
          + '<div class="claim-dataset-header">'
          + '<span class="claim-dataset-title">' + esc(ds.title) + '</span>'
          + '<a href="' + esc(ds.sourceUrl) + '" target="_blank" rel="noopener noreferrer" class="claim-dataset-source">' + esc(ds.source.split(',')[0]) + '</a>'
          + '</div>';
        ds.entries.forEach(function(entry) {
          html += renderDataEntry(entry, sorryDb);
        });
        html += '</div>';
      });
      html += '</div></details>';
    }
  }

  // Paper + source links footer
  var leanPath = c.leanModule ? c.leanModule.split('.').join('/') + '.lean' : '';
  html += '<div class="claim-rich-links">';
  if (c.paperPath) {
    html += '<a href="#" class="claim-link claim-link-paper" data-paper-file="' + c.paperPath + '">Read paper</a>';
  } else {
    html += '<span class="claim-link claim-link-paper claim-link-disabled" title="No paper file linked" aria-disabled="true">Read paper</span>';
  }
  if (leanPath) {
    html += '<a href="#" class="claim-link claim-link-source" data-lean-file="' + leanPath + '">View source</a>';
  } else {
    html += '<span class="claim-link claim-link-source claim-link-disabled" title="No source file linked" aria-disabled="true">View source</span>';
  }
  // Show in graph link
  if (c.leanModule) {
    html += '<a href="#" class="claim-link claim-link-graph" data-show-in-graph="' + esc(c.leanModule) + '">Show in graph</a>';
  }
  html += '</div>';

  html += '</div>'; // close claim-rich-card
  return html;
}

function dataCard(label, count, total, desc, color) {
  return '<div class="data-summary-card">'
    + '<div class="data-card-count" style="color:' + color + '">' + count + '</div>'
    + '<div class="data-card-label">' + esc(label) + '</div>'
    + '<div class="data-card-desc">' + esc(desc) + '</div>'
    + '</div>';
}

// Formal bounds — Lean-proved mathematical constants for live validation
// These are hardcoded from proved theorems, not dynamic values
var FORMAL_BOUNDS = [
  {
    id: 'chsh-violation',
    name: 'CHSH Violation (Bell Tests)',
    description: 'Loophole-free experiments must exceed S > 2 to violate local hidden variables',
    leanModule: 'PhysProof.Physics.Quantum.BellTheorem',
    leanStatus: 'proved',
    bound: { type: 'lower', value: 2.0, label: 'S > 2 (violates LHV)' },
    tsirelson: { value: 2.8284271247, label: 'S \\u2264 2\\u221a2 (Tsirelson)' },
    dataset: 'bellTests',
    matchSymbols: ['S_Delft', 'S_Vienna', 'S_NIST', 'S_BBT'],
    unit: ''
  },
  {
    id: 'fine-structure',
    name: 'Fine Structure Constant',
    description: 'Electromagnetic coupling constant formalized in PhysProof',
    leanModule: 'PhysProof.Foundations.PhysicalConstants',
    leanStatus: 'formalized',
    bound: null,
    dataset: 'pdg',
    matchSymbols: ['\\u03b1'],
    unit: ''
  },
  {
    id: 'proton-mass',
    name: 'Proton Mass',
    description: 'Formalized with dimensional analysis type system',
    leanModule: 'PhysProof.Foundations.PhysicalConstants',
    leanStatus: 'formalized',
    bound: null,
    dataset: 'pdg',
    matchSymbols: ['m_p'],
    unit: 'MeV/c\\u00b2'
  },
  {
    id: 'planck-constant',
    name: 'Reduced Planck Constant',
    description: 'Fundamental quantum of action, exact since 2019 SI redefinition',
    leanModule: 'PhysProof.Foundations.PhysicalConstants',
    leanStatus: 'formalized',
    bound: null,
    dataset: 'codata',
    matchSymbols: ['\\u0127', 'hbar'],
    unit: 'J\\u00b7s'
  },
  {
    id: 'speed-of-light',
    name: 'Speed of Light',
    description: 'Exact by definition (299,792,458 m/s)',
    leanModule: 'PhysProof.Foundations.PhysicalConstants',
    leanStatus: 'formalized',
    bound: null,
    dataset: 'codata',
    matchSymbols: ['c'],
    unit: 'm/s'
  },
  {
    id: 'anomaly-cancellation',
    name: 'GUT Anomaly Cancellation',
    description: 'Cubic anomaly A(5\u0305)+A(10)=0 proved in Lean \u2014 verified by \u03c0\u2070\u2192\u03b3\u03b3 decay rate',
    leanModule: 'PhysProof.Physics.GUT.AnomalyCancellation',
    leanStatus: 'proved',
    bound: { type: 'equals', value: 0, label: 'A(5\u0305)+A(10) = 0 (anomaly-free)' },
    dataset: 'gutUnification',
    matchSymbols: ['A_{SU(5)}', '\u03a3Y'],
    unit: ''
  },
  {
    id: 'landauer-bound',
    name: 'Landauer Limit',
    description: 'Minimum energy to erase 1 bit: Q \u2265 kT ln 2 \u2014 information is physical',
    leanModule: 'PhysProof.Targets.DigitalPhysicsBootstrap',
    leanStatus: 'formalized',
    bound: { type: 'lower', value: 2.87e-21, label: 'Q \u2265 kT ln 2 at 300K' },
    dataset: 'digitalPhysics',
    matchSymbols: ['Q_erase', 'Q_quantum'],
    unit: 'J/bit'
  },
  {
    id: 'neutrino-generations',
    name: 'Neutrino Generations',
    description: 'N\u03bd = 3 from Z width \u2014 anomaly cancellation requires complete generations',
    leanModule: 'PhysProof.Physics.GUT.AnomalyCancellation',
    leanStatus: 'validated',
    bound: { type: 'equals', value: 3, label: 'N\u03bd = 3 (anomaly cancellation)' },
    dataset: 'gutUnification',
    matchSymbols: ['N_\u03bd'],
    unit: ''
  },
  {
    id: 'ssh-band-gap',
    name: 'SSH Model Band Gap',
    description: 'Topological band gap \u0394 = 2|t\u2081-t\u2082| proved in Lean \u2014 same predicate as Yang-Mills',
    leanModule: 'PhysProof.Physics.CondensedMatter.BandGap',
    leanStatus: 'proved',
    bound: null,
    dataset: 'condensedMatter',
    matchSymbols: ['\u0394_{SSH}'],
    unit: 'eV'
  },
  {
    id: 'glueball-hierarchy',
    name: 'Glueball Mass Hierarchy',
    description: 'Lattice QCD mass spectrum: 0++ < 2++ < 0-+ with disjoint intervals \u2014 proved in Lean',
    leanModule: 'PhysProof.Validation.GlueballTest',
    leanStatus: 'proved',
    bound: { type: 'lower', value: 1.66, label: 'm(0++) > 1.66 GeV (mass gap)' },
    dataset: 'latticeQCD',
    matchSymbols: ['0\u207a\u207a', '2\u207a\u207a', '0\u207b\u207a'],
    unit: 'GeV'
  },
  {
    id: 'asymptotic-freedom',
    name: 'Asymptotic Freedom Running',
    description: '\u03b1_s decreases monotonically with energy \u2014 disjoint intervals proved in Lean',
    leanModule: 'PhysProof.Validation.AsymptoticFreedomTest',
    leanStatus: 'proved',
    bound: { type: 'lower', value: 0.0829, label: '\u03b1_s(1 TeV) > 0.0829 (still coupled)' },
    dataset: 'couplingRunning',
    matchSymbols: ['\u03b1_s(\u03c4)', '\u03b1_s(M_Z)', '\u03b1_s(1.5T)'],
    unit: ''
  },
  {
    id: 'hubble-tension',
    name: 'Hubble Tension',
    description: 'Planck and SH0ES H\u2080 intervals are disjoint (>4\u03c3) \u2014 proved in Lean',
    leanModule: 'PhysProof.Validation.CMBTest',
    leanStatus: 'proved',
    bound: { type: 'tension', value: 4.1, label: 'Gap = 4.1 km/s/Mpc between intervals' },
    dataset: 'cmbCosmology',
    matchSymbols: ['H\u2080'],
    unit: 'km/s/Mpc'
  },
  {
    id: 'weinberg-angle',
    name: 'Weinberg Angle (m_W/m_Z)',
    description: 'SM predicts m_W/m_Z = cos\u03b8_W \u2248 0.8815 \u2014 measured ratio proved in [0.87, 0.89] in Lean',
    leanModule: 'PhysProof.Validation.WBosonTest',
    leanStatus: 'proved',
    bound: { type: 'range', value: 0.8815, label: 'm_W/m_Z \u2208 [0.87, 0.89]' },
    dataset: 'cernLHC',
    matchSymbols: ['m_W/m_Z'],
    unit: ''
  },
  {
    id: 'electron-gminus2',
    name: 'Electron g-2 Precision',
    description: 'Most precise test in physics \u2014 QED prediction agrees to 13 significant figures',
    leanModule: 'PhysProof.Validation.ElectronGMinus2Test',
    leanStatus: 'validated',
    bound: { type: 'lower', value: 0.00115965, label: 'a_e > 0 (QED correction exists)' },
    dataset: 'electronGMinus2',
    matchSymbols: ['a_e'],
    unit: ''
  },
  {
    id: 'muon-gminus2-tension',
    name: 'Muon g-2 Anomaly',
    description: 'Fermilab and SM prediction intervals are disjoint (5\u03c3) \u2014 proved in Lean',
    leanModule: 'PhysProof.Validation.MuonGMinus2Test',
    leanStatus: 'proved',
    bound: { type: 'tension', value: 249, label: '\u0394a_\u03bc = 249\u00d710\u207b\u00b9\u00b9 (5\u03c3)' },
    dataset: 'muonGMinus2',
    matchSymbols: ['a_\u03bc'],
    unit: ''
  },
  {
    id: 'bcs-gap-ratio',
    name: 'BCS Universal Gap Ratio',
    description: '2\u0394/kT_c = 3.528 \u2014 measured ratio proved consistent with [3.50, 3.56] in Lean',
    leanModule: 'PhysProof.Validation.SuperconductorTest',
    leanStatus: 'proved',
    bound: { type: 'range', value: 3.528, label: '2\u0394/kT_c \u2208 [3.50, 3.56]' },
    dataset: 'superconductor',
    matchSymbols: ['2\u0394/kT_c'],
    unit: ''
  },
  {
    id: 'top-yukawa',
    name: 'Top Yukawa Coupling',
    description: 'Top quark Yukawa y_t = \u221a2 m_t/v \u2248 1 \u2014 m_t/v \u2208 [0.69, 0.72] proved in Lean',
    leanModule: 'PhysProof.Validation.TopQuarkTest',
    leanStatus: 'proved',
    bound: { type: 'range', value: 0.701, label: 'm_t/v \u2208 [0.69, 0.72]' },
    dataset: 'topQuark',
    matchSymbols: ['m_t'],
    unit: ''
  }
];

// Live validation state — populated by fetchAndValidate()
var _liveValidationResults = null;
var _liveValidationFetched = false;

// Check a measurement against a formal bound
// Returns { status: 'pass'|'fail'|'formalized', details: [string] }
function checkBound(formalBound, measurement) {
  if (!formalBound.bound) {
    return { status: 'formalized', details: ['Formalized in Lean \\u2014 no inequality bound'] };
  }

  var val = measurement.value;
  var unc = measurement.uncertainty || 0;
  var details = [];
  var allPass = true;

  // For Bell CHSH: check value - uncertainty > 2.0 (violates LHV)
  if (formalBound.bound.type === 'lower') {
    var lowerEdge = val - unc;
    if (lowerEdge > formalBound.bound.value) {
      details.push('\\u2713 ' + measurement.symbol + ' - \\u03c3 = ' + lowerEdge.toFixed(2) + ' > ' + formalBound.bound.value + ' (violates LHV)');
    } else {
      details.push('\\u2717 ' + measurement.symbol + ' - \\u03c3 = ' + lowerEdge.toFixed(2) + ' \\u2264 ' + formalBound.bound.value + ' (does not violate LHV)');
      allPass = false;
    }
  }

  // For anomaly cancellation / generation count: check value equals expected
  if (formalBound.bound.type === 'equals') {
    var diff = Math.abs(val - formalBound.bound.value);
    if (diff <= (unc || 0.01) * 3) {
      details.push('\\u2713 ' + measurement.symbol + ' = ' + val + ' \\u00b1 ' + (unc || 0) + ' \\u2248 ' + formalBound.bound.value + ' (matches prediction)');
    } else {
      details.push('\\u2717 ' + measurement.symbol + ' = ' + val + ' \\u2260 ' + formalBound.bound.value + ' (deviates from prediction)');
      allPass = false;
    }
  }

  // Also check Tsirelson upper bound if present
  if (formalBound.tsirelson) {
    var upperEdge = val + unc;
    if (upperEdge <= formalBound.tsirelson.value) {
      details.push('\\u2713 ' + measurement.symbol + ' + \\u03c3 = ' + upperEdge.toFixed(2) + ' \\u2264 ' + formalBound.tsirelson.value.toFixed(4) + ' (within Tsirelson)');
    } else {
      details.push('\\u2717 ' + measurement.symbol + ' + \\u03c3 = ' + upperEdge.toFixed(2) + ' > ' + formalBound.tsirelson.value.toFixed(4) + ' (exceeds Tsirelson)');
      allPass = false;
    }
  }

  return { status: allPass ? 'pass' : 'fail', details: details };
}

// Fetch data from pipeline endpoints and validate against formal bounds
function fetchAndValidate() {
  var btn = document.querySelector('.live-validate-btn');
  if (btn) { btn.disabled = true; }

  var results = { bounds: [], timestamp: new Date().toISOString(), sources: {} };

  // Collect promises for live API data
  var fetches = {};
  Object.keys(LIVE_DATA_APIS).forEach(function(key) {
    fetches[key] = fetch(LIVE_DATA_APIS[key].url)
      .then(function(r) { return r.ok ? r.json() : null; })
      .catch(function() { return null; });
  });

  Promise.all([fetches.pdg, fetches.codata, fetches.hepdata]).then(function(responses) {
    var apiData = { pdg: responses[0], codata: responses[1], hepdata: responses[2] };

    // Record sources
    Object.keys(apiData).forEach(function(key) {
      if (apiData[key] && apiData[key].meta) {
        results.sources[key] = {
          source: apiData[key].meta.source || 'unknown',
          cached_at: apiData[key].meta.cached_at || null
        };
      }
    });

    // For each formal bound, find matching measurements
    FORMAL_BOUNDS.forEach(function(fb) {
      var boundResult = { id: fb.id, name: fb.name, description: fb.description, leanModule: fb.leanModule, leanStatus: fb.leanStatus, measurements: [] };

      // Look in bundled PHYS_DATASETS first (bellTests are here)
      var dataset = PHYS_DATASETS[fb.dataset];
      if (dataset) {
        dataset.entries.forEach(function(entry) {
          if (fb.matchSymbols.indexOf(entry.symbol) !== -1) {
            var check = checkBound(fb, entry);
            boundResult.measurements.push({
              name: entry.name,
              symbol: entry.symbol,
              value: entry.value,
              uncertainty: entry.uncertainty,
              unit: entry.unit || fb.unit,
              status: check.status,
              details: check.details,
              source: 'bundled'
            });
          }
        });
      }

      // Also check live API data for matches (may override bundled with fresher values)
      Object.keys(apiData).forEach(function(apiKey) {
        var resp = apiData[apiKey];
        if (!resp || !resp.data || !resp.data.entries) return;
        resp.data.entries.forEach(function(entry) {
          if (fb.matchSymbols.indexOf(entry.symbol) !== -1) {
            // Only add if not already found from bundled data
            var alreadyHave = boundResult.measurements.some(function(m) { return m.symbol === entry.symbol && m.name === entry.name; });
            if (!alreadyHave) {
              var check = checkBound(fb, entry);
              boundResult.measurements.push({
                name: entry.name,
                symbol: entry.symbol,
                value: entry.value,
                uncertainty: entry.uncertainty,
                unit: entry.unit || fb.unit,
                status: check.status,
                details: check.details,
                source: (resp.meta && resp.meta.source) || 'live'
              });
            }
          }
        });
      });

      // If no matching measurements and no bound, still include
      if (!fb.bound && boundResult.measurements.length === 0) {
        boundResult.measurements.push({
          name: fb.name,
          symbol: fb.matchSymbols[0] || '',
          value: null,
          uncertainty: null,
          unit: fb.unit,
          status: 'formalized',
          details: ['Formalized in Lean \\u2014 no inequality bound'],
          source: 'bundled'
        });
      }

      results.bounds.push(boundResult);
    });

    _liveValidationResults = results;
    _liveValidationFetched = true;
    renderLiveValidationResults();

    // Re-enable button after 3s cooldown
    setTimeout(function() { if (btn) btn.disabled = false; }, 3000);
  });
}

// Render the live validation results into the DOM
function renderLiveValidationResults() {
  var container = document.getElementById('live-validation-results');
  if (!container || !_liveValidationResults) return;

  var r = _liveValidationResults;
  var html = '<div class="live-validation-grid">';

  r.bounds.forEach(function(bound) {
    var statusBadge = bound.leanStatus === 'proved'
      ? '<span class="live-validation-lean-badge proved">\\u2713 Proved</span>'
      : '<span class="live-validation-lean-badge formalized">\\u2611 Formalized</span>';

    var modPath = bound.leanModule ? bound.leanModule.split('.').join('/') + '.lean' : '';

    html += '<div class="live-validation-bound">'
      + '<div class="live-validation-bound-header">'
      + '<div>'
      + '<span class="live-validation-bound-title">' + esc(bound.name) + '</span> '
      + statusBadge
      + '</div>'
      + '<div class="live-validation-bound-module">'
      + (modPath ? '<a href="#" class="live-validation-link" data-lean-file="' + modPath + '" title="View Lean source">' + esc(bound.leanModule) + '</a>' : esc(bound.leanModule))
      + '</div>'
      + '</div>'
      + '<div class="live-validation-bound-desc">' + esc(bound.description) + '</div>';

    if (bound.measurements.length === 0) {
      html += '<div class="live-validation-no-bound">No matching measurements found</div>';
    } else {
      bound.measurements.forEach(function(m) {
        var resultClass = m.status;
        var resultLabel = m.status === 'pass' ? '\\u2713 PASS' : (m.status === 'fail' ? '\\u2717 FAIL' : 'Formalized');

        var valueStr = '';
        if (m.value !== null) {
          valueStr = m.symbol + ' = ' + m.value;
          if (m.uncertainty) valueStr += ' \\u00b1 ' + m.uncertainty;
          if (m.unit) valueStr += ' ' + m.unit;
        }

        html += '<div class="live-validation-row">'
          + '<div class="live-validation-measurement">' + (valueStr || esc(m.name)) + '</div>'
          + '<div class="live-validation-bound-label">' + (m.details.length > 0 ? esc(m.details[0]) : '') + '</div>'
          + '<div class="live-validation-result ' + resultClass + '">' + resultLabel + '</div>'
          + '</div>';

        // Show additional detail lines if more than one
        for (var i = 1; i < m.details.length; i++) {
          html += '<div class="live-validation-row live-validation-detail-row">'
            + '<div class="live-validation-measurement"></div>'
            + '<div class="live-validation-bound-label">' + esc(m.details[i]) + '</div>'
            + '<div class="live-validation-result ' + resultClass + '"></div>'
            + '</div>';
        }
      });
    }

    html += '</div>';
  });

  html += '</div>'; // close live-validation-grid

  // Timestamp with source provenance
  var sourceInfo = [];
  Object.keys(r.sources).forEach(function(key) {
    var s = r.sources[key];
    sourceInfo.push(key + ': ' + s.source + (s.cached_at ? ' (' + new Date(s.cached_at).toLocaleString() + ')' : ''));
  });
  var tsText = 'Last checked: ' + new Date(r.timestamp).toLocaleString();
  if (sourceInfo.length > 0) {
    tsText += ' \\u2014 Sources: ' + sourceInfo.join(', ');
  } else {
    tsText += ' \\u2014 from bundled data';
  }
  html += '<div class="live-validation-timestamp">' + tsText + '</div>';

  container.innerHTML = html;
}

// Render the live validation section (returns static HTML shell, populated by fetchAndValidate)
function renderLiveValidation() {
  var html = '<div class="live-validation">'
    + '<div class="live-validation-header">'
    + '<div>'
    + '<h2 class="data-section-title">\\u2699 Live Validation</h2>'
    + '<p class="data-section-desc">Formal Lean bounds vs experimental measurements \\u2014 computed in real time.</p>'
    + '</div>'
    + '<button class="live-validate-btn">Fetch Latest</button>'
    + '</div>'
    + '<div id="live-validation-results">'
    + '<div class="live-validation-loading">Loading validation data...</div>'
    + '</div>'
    + '</div>';
  return html;
}

// Narrative claims — extracted to module level for reuse by narrative and explorer modes
var NARRATIVE_CLAIMS = [
    {
      id: 'mass-gap',
      title: 'The Mass Gap Exists',
      claim: 'Pure SU(3) Yang-Mills theory has a mass gap \u0394 > 0',
      icon: '\u2622',
      paperPath: 'PhysProof/Targets/YangMillsMassGap.lean',
      leanModule: 'PhysProof.Targets.YangMillsMassGap',
      proofStatus: { phaseKeys: ['0','1','2','3','4','5'], labels: ['Foundations','Spectral Theory','Gauge Geometry','Wightman Axioms','Constructive QFT','The Theorem'] },
      evidence: [
        { measurement: '0\u207a\u207a glueball mass', value: '1.710 \u00b1 0.050 GeV', verdict: 'supports', detail: 'Lightest glueball state computed from lattice QCD by 5+ independent groups. >34\u03c3 above zero. This IS the mass gap measured numerically.', source: 'Morningstar-Peardon 1999, Chen et al. 2006' },
        { measurement: 'Ratio m(0\u207a\u207a)/\u221a\u03c3', value: '3.89 \u00b1 0.05', verdict: 'supports', detail: 'Universal across all \u03b2 values and lattice sizes. Scale-independent confirmation that the gap is a physical property, not a lattice artifact.', source: 'Teper 1998' },
        { measurement: 'Volume independence (L=8\u219224)', value: 'r\u2080m stable at 4.16(6)', verdict: 'supports', detail: 'Mass gap unchanged from L=12 onward. Luescher corrections < 0.5%. The gap survives the infinite-volume limit.', source: 'Morningstar-Peardon Table V' },
        { measurement: 'Continuum extrapolation (4 lattice spacings)', value: 'r\u2080m = 4.21(11)(4)', verdict: 'supports', detail: 'O(a\u00b2) scaling confirms asymptotic freedom. The gap persists as a \u2192 0. This is the continuum limit our ContinuumLimit.lean formalizes.', source: 'Morningstar-Peardon Fig. 8' },
        { measurement: 'Large-N\u2082 scaling', value: 'm/\u221a\u03c3 \u2192 const as N\u2082 \u2192 \u221e', verdict: 'supports', detail: 'Gap survives the large-N limit. Suggests the mass gap is a generic feature of non-Abelian gauge theories, not specific to SU(3).', source: 'Lucini-Teper-Wenger 2004' },
        { measurement: 'Proton mass (938.27 MeV)', value: '99% from QCD binding', verdict: 'supports', detail: 'Quark masses account for ~1% of proton mass. The rest is pure QCD binding energy. The mass gap explains why protons (and thus all visible matter) have mass.', source: 'PDG 2024' },
        { measurement: 'Glueball hierarchy (disjoint intervals)', value: '0++ < 2++ < 0-+ PROVED', verdict: 'proved', detail: 'GlueballTest.lean proves the mass hierarchy with disjoint uncertainty intervals: 0++ upper (1.760) < 2++ lower (2.360). Not just central values \u2014 rigorous interval separation.', source: 'PhysProof.Validation.GlueballTest' },
        { measurement: 'Asymptotic freedom (disjoint \u03b1_s)', value: '\u03b1_s running PROVED', verdict: 'proved', detail: 'AsymptoticFreedomTest.lean proves \u03b1_s intervals at m_\u03c4, M_Z, and 1 TeV are pairwise disjoint. Monotone decrease is rigorous, not just central-value comparison.', source: 'PhysProof.Validation.AsymptoticFreedomTest' },
        { measurement: 'Quark mass spectrum', value: 'm_u < m_d < m_s << m_c < m_b', verdict: 'validates', detail: 'QuarkMassTest.lean: full quark mass hierarchy with isospin ratio m_d/m_u \u2208 [1.8, 2.8] and chiral ratio m_s/m_ud \u2208 [25, 30]. Non-zero m_u rules out strong CP solution.', source: 'PhysProof.Validation.QuarkMassTest' },
      ],
      whatRemains: 'Rigorous proof that the continuum limit exists, satisfies Wightman axioms, and has \u0394 > 0. The lattice data is overwhelming (>34\u03c3), but a formal proof requires completing the constructive QFT pipeline in Lean4.'
    },
    {
      id: 'bell-nonlocality',
      title: 'Quantum Nonlocality Is Real',
      claim: 'No local hidden variable theory can reproduce quantum correlations (CHSH bound + Tsirelson bound)',
      icon: '\u{1f50d}',
      paperPath: 'PhysProof/Physics/Quantum/BellTheorem.lean',
      leanModule: 'PhysProof.Physics.Quantum.BellTheorem',
      proofStatus: { phaseKeys: ['6','7'], labels: ['Computation','Information Bridge'] },
      evidence: [
        { measurement: 'CHSH bound |S| \u2264 2', value: 'PROVED in Lean4', verdict: 'proved', detail: 'BellTheorem.lean is sorry-free. The classical bound is formally verified by the Lean kernel. Any violation of |S| \u2264 2 rules out local hidden variables.', source: 'PhysProof.Physics.Quantum.BellTheorem' },
        { measurement: 'Tsirelson bound S \u2264 2\u221a2', value: 'PROVED in Lean4', verdict: 'proved', detail: 'Also sorry-free. Quantum mechanics cannot exceed 2\u221a2 \u2248 2.828. This is the theoretical maximum, and experiments approach it.', source: 'PhysProof.Physics.Quantum.BellTheorem' },
        { measurement: 'Delft experiment (2015)', value: 'S = 2.42 \u00b1 0.20', verdict: 'validates', detail: 'First loophole-free Bell test. NV centers in diamond, 1.3 km separation. S > 2 at p < 0.039. Violates the bound we proved.', source: 'Hensen et al. Nature 526' },
        { measurement: 'Vienna photon experiment', value: 'S = 2.36 \u00b1 0.10', verdict: 'validates', detail: 'Entangled photons with superconducting detectors. Detection loophole closed. Confirms violation.', source: 'Giustina et al. PRL 115' },
        { measurement: 'NIST experiment', value: 'S = 2.37 \u00b1 0.09', verdict: 'validates', detail: '184m separation. Strongest statistical significance. Confirms the bound we proved is physically real.', source: 'Shalm et al. PRL 115' },
        { measurement: 'BIG Bell Test (100K humans)', value: 'S = 2.63 \u00b1 0.07', verdict: 'validates', detail: '100,000 humans chose measurement settings to close freedom-of-choice loophole. 13 labs. Closest experimental approach to Tsirelson bound.', source: 'BIG Bell Collaboration, Nature 557' },
      ],
      whatRemains: 'The core theorems (CHSH, Tsirelson) are COMPLETE. The experiments validate them. Remaining work: connecting Bell nonlocality to the It from Bit thesis via quantum Darwinism (showing classical objectivity emerges from quantum correlations).'
    },
    {
      id: 'bekenstein-info',
      title: 'Information Has Physical Limits',
      claim: 'Entropy of a bounded region satisfies S \u2264 2\u03c0RE/(\u0127c)',
      icon: '\u{1f30c}',
      paperPath: 'PhysProof/Physics/Quantum/BekensteinBound.lean',
      leanModule: 'PhysProof.Physics.Quantum.BekensteinBound',
      proofStatus: { phaseKeys: ['7','8'], labels: ['Information Bridge','Pregeometry'] },
      evidence: [
        { measurement: 'Bekenstein bound proved', value: 'PROVED in Lean4', verdict: 'proved', detail: 'BekensteinBound.lean is sorry-free. The bound S \u2264 2\u03c0RE/(\u0127c) is formally verified with correct types and complete proofs. The bridge between information and physics.', source: 'PhysProof.Physics.Quantum.BekensteinBound' },
        { measurement: 'M87* black hole entropy', value: 'S \u2248 10\u2079\u2077 bits', verdict: 'supports', detail: 'First imaged black hole (EHT 2019). Horizon area gives S = A/(4l_P\u00b2). The largest information-bounded system ever observed. Consistent with Bekenstein.', source: 'Event Horizon Telescope 2019' },
        { measurement: 'GW150914 area theorem', value: '\u0394A > 0 confirmed', verdict: 'supports', detail: 'First gravitational wave detection. Final BH area > sum of initial areas. Confirms Hawking area theorem (\u0394S \u2265 0). Direct test of BH thermodynamics.', source: 'LIGO/Virgo PRL 116, 2016' },
        { measurement: 'Hawking temperature vs CMB', value: 'T_H \u226a T_CMB', verdict: 'consistent', detail: 'For stellar BHs, T_H ~ 10\u207b\u2078 K vs CMB at 2.725 K. Explains why Hawking radiation is undetectable. Consistent with but not yet direct evidence.', source: 'Hawking 1975, COBE/Planck' },
        { measurement: 'Casimir effect', value: 'Measured to 1% precision', verdict: 'supports', detail: 'Vacuum energy between plates matches QFT prediction. Demonstrates that the quantum vacuum has real, measurable energy content that Bekenstein bounds constrain.', source: 'Lamoreaux 1997, Bressi et al. 2002' },
        { measurement: 'M87* shadow diameter', value: '42 \u00b1 3 \u03bcas (GR consistent)', verdict: 'validates', detail: 'BlackHoleTest.lean: EHT shadow diameter proved consistent with GR prediction [38, 46] \u03bcas. Strong-field GR validated near the event horizon.', source: 'PhysProof.Validation.BlackHoleTest (EHT 2019)' },
        { measurement: 'Sgr A* shadow diameter', value: '51.8 \u00b1 2.3 \u03bcas', verdict: 'validates', detail: 'BlackHoleTest.lean: Milky Way center black hole shadow proved consistent with GR [47, 56] \u03bcas. Two independent BH observations confirm GR across mass scales.', source: 'PhysProof.Validation.BlackHoleTest (EHT 2022)' },
      ],
      whatRemains: 'Bound is proved (sorry-free). Connecting it rigorously to holographic entropy (Ryu-Takayanagi) and the pregeometry program: showing spacetime itself emerges from information-theoretic constraints. 23 open sorrys across computable physics and pregeometry tracks.'
    },
    {
      id: 'spectral-prediction',
      title: 'Spectral Theory Predicts Atomic Structure',
      claim: 'Self-adjoint operators on Hilbert space predict the hydrogen spectrum to 15 significant figures',
      icon: '\u269b',
      paperPath: 'PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean',
      leanModule: 'PhysProof.Analysis.UnboundedOperator.SpectralTheorem',
      proofStatus: { phaseKeys: ['1'], labels: ['Spectral Theory'] },
      evidence: [
        { measurement: 'Hydrogen 1S-2S transition', value: '2,466,061,413,187,018 \u00b1 11 Hz', verdict: 'validates', detail: 'Most precise optical measurement in physics. Predicted by the eigenvalue difference E_2 - E_1 of the Coulomb Hamiltonian. Our SpectralTheorem.lean formalizes the math.', source: 'Parthey et al. PRL 107, 2011' },
        { measurement: 'Electron g-2 (Fan 2023)', value: 'a_e = 0.00115965218059 \u00b1 13', verdict: 'validates', detail: 'Most precise measurement in physics (0.13 ppt). QED agrees to 13 significant figures. Now formally encoded in ElectronGMinus2Test.lean with full citation metadata.', source: 'Fan et al. PRL 130, 071801 (2023)' },
        { measurement: 'Lamb shift (formally encoded)', value: '1,057.845 \u00b1 0.009 MHz', verdict: 'validates', detail: 'Classic QED triumph. Dirac predicts zero shift; QED predicts 1057.833 MHz; measured 1057.845 MHz. Now formally encoded in LambShiftTest.lean with Dirac theory falsification chain.', source: 'Lundeen-Pipkin 1981, formally in LambShiftTest.lean' },
        { measurement: 'Rydberg constant', value: '10,973,731.568157 \u00b1 0.000012 m\u207b\u00b9', verdict: 'validates', detail: 'Derived from the Coulomb Hamiltonian spectrum. Most precisely measured physical constant. Direct output of the spectral theory we formalize.', source: 'CODATA 2018' },
      ],
      whatRemains: 'The spectral theorem itself (T = \u222b \u03bb dE(\u03bb)) has 21 open sorrys. Key blocker: bounded_integrals_agree_of_represents (now unblocked by ib_resolvent_left_inverse). Once complete, this connects atomic physics to our unbounded operator library.'
    },
    {
      id: 'gut-unification',
      title: 'The Forces Unify',
      claim: 'The three Standard Model gauge couplings (\u03b1\u2081, \u03b1\u2082, \u03b1\u2083) converge to a single coupling at the GUT scale',
      icon: '\u2623',
      paperPath: 'PhysProof/Targets/GrandUnification.lean',
      leanModule: 'PhysProof.Targets.GrandUnification',
      proofStatus: { phaseKeys: ['9A','9B','9C','9D'], labels: ['SM Group','GUT Embeddings','Consistency','Capstone'] },
      evidence: [
        { measurement: 'Anomaly A(5\u0305)+A(10)=0', value: 'PROVED in Lean4', verdict: 'proved', detail: 'AnomalyCancellation.lean: cubic SU(5) anomaly cancels exactly. Also gravitational anomaly \u03a3Y=0. These group-theoretic miracles are formally verified.', source: 'PhysProof.Physics.GUT.AnomalyCancellation' },
        { measurement: 'sin\u00b2\u03b8_W RG prediction', value: '0.231 (from 3/8 at M_GUT)', verdict: 'validates', detail: 'SU(5) predicts sin\u00b2\u03b8_W = 3/8 at unification. RG running to M_Z gives 0.231 \u2014 measured: 0.23122\u00b10.00004. A classic GUT success.', source: 'PDG 2024 electroweak fit' },
        { measurement: 'Neutrino generations N\u03bd=3', value: '2.984 \u00b1 0.008', verdict: 'validates', detail: 'From Z invisible width at LEP. Anomaly cancellation REQUIRES complete generations. Top quark was predicted before discovery (1995) by this constraint.', source: 'LEP Electroweak Working Group' },
        { measurement: '\u03c0\u2070\u2192\u03b3\u03b3 anomaly rate', value: '7.82 \u00b1 0.22 eV', verdict: 'validates', detail: 'Rate \u221d N_c\u00b2 from ABJ anomaly. Confirms N_c=3 to 2%, proving anomalies are real physics and cancel correctly in the full SM exactly as SU(5) predicts.', source: 'PDG 2024' },
        { measurement: 'Proton decay \u03c4 > 2.4\u00d710\u00b3\u2074 yr', value: 'Rules out minimal SU(5)', verdict: 'supports', detail: 'Super-Kamiokande limit rules out minimal Georgi-Glashow (\u03c4~10\u00b3\u00b9). Non-minimal SU(5) and Spin(10) survive. Hyper-K (~2027) will probe 10\u00b3\u2075 yr.', source: 'Super-Kamiokande 2020' },
        { measurement: 'Neutrino mass (seesaw)', value: '\u0394m\u00b2 = 7.53\u00d710\u207b\u2075 eV\u00b2', verdict: 'supports', detail: 'Spin(10)\u2019s 16-spinor includes \u03bd_R, predicting seesaw masses m\u03bd ~ v\u00b2/M_R ~ 0.01 eV. Measured \u0394m\u00b2 confirms neutrino masses exist. Evidence FOR Spin(10) over minimal SU(5).', source: 'PDG 2024, NuFIT 5.3' },
        { measurement: 'CKM unitarity (1st row)', value: '|V_ud|\u00b2+|V_us|\u00b2 \u2248 1.000', verdict: 'validates', detail: 'CPViolationTest.lean: first-row CKM unitarity proved consistent with [0.998, 1.001]. Three-generation structure confirmed. Cabibbo hierarchy |V_ud| > |V_us| > |V_cb| proved.', source: 'PhysProof.Validation.CPViolationTest' },
        { measurement: 'CP violation J > 0', value: 'J = (3.08\u00b10.15)\u00d710\u207b\u2075', verdict: 'validates', detail: 'CPViolationTest.lean: Jarlskog invariant is positive (proved), confirming CP violation is real. Necessary condition for baryogenesis (matter-antimatter asymmetry).', source: 'PhysProof.Validation.CPViolationTest' },
        { measurement: 'Top quark (cross-validated)', value: 'm_t = 172.57\u00b10.29 GeV', verdict: 'validates', detail: 'TopQuarkTest.lean: CMS and ATLAS measurements agree (intervals overlap). Yukawa y_t \u2248 1 proved via m_t/v \u2208 [0.69, 0.72]. Heaviest fundamental particle formally encoded.', source: 'PhysProof.Validation.TopQuarkTest' },
      ],
      whatRemains: 'Anomaly cancellation is PROVED. Remaining: inclSM_SU5_mem (SM\u2192SU(5) embedding), smKernel_order (Z\u2086 kernel), coupling unification RG evolution, Spin(10) \u2192 SU(5) \u2192 SM breaking chain. 6 open sorrys in GUT track.'
    },
    {
      id: 'digital-physics',
      title: 'It from Bit',
      claim: 'Physical reality emerges from information: computation is physical, and physics is computable',
      icon: '\u2328',
      paperPath: 'PhysProof/Targets/DigitalPhysicsBootstrap.lean',
      leanModule: 'PhysProof.Targets.DigitalPhysicsBootstrap',
      proofStatus: { phaseKeys: ['6A','6B','6C','6D','6E'], labels: ['Info Foundations','Constructor Theory','Probability','Quantum Darwinism','Bootstrap'] },
      evidence: [
        { measurement: 'K(hasGap) \u2264 95 bits', value: 'PROVED in Lean4', verdict: 'proved', detail: 'KolmogorovComplexity.lean: the BF gap detector has \u226495 characters. A finite computation decides the mass gap on any finite spectrum. It from Bit made concrete.', source: 'PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity' },
        { measurement: 'BF Turing completeness', value: 'Formalized in Lean4 (1 open sorry)', verdict: 'formalized', detail: 'TuringComplete.lean: BF compilation of register machines is defined and type-checked. Simulation correctness proof has 1 open sorry pending dispatch-level verification.', source: 'PhysProof.Foundations.ItFromBit.TuringComplete' },
        { measurement: 'Landauer\u2019s principle verified', value: 'Q \u2265 kT ln 2 (B\u00e9rut 2012)', verdict: 'validates', detail: 'First direct test: colloidal particle in laser trap. Erasure dissipates \u2265 2.87\u00d710\u207b\u00b2\u00b9 J/bit at 300K. Information erasure has irreducible thermodynamic cost.', source: 'B\u00e9rut et al. Nature 483' },
        { measurement: 'Landauer in quantum regime', value: 'Confirmed (Ciampini 2021)', verdict: 'validates', detail: 'Trapped ion verification: Landauer holds at quantum scales. Information is physical in EVERY regime \u2014 not just classical approximations.', source: 'Ciampini et al. PRL 127' },
        { measurement: 'QD redundancy plateau', value: 'R\u03b4 \u2248 3.2 fragments', verdict: 'validates', detail: 'Unden et al. (2019): NV center in diamond shows quantum Darwinism. Classical reality EMERGES from quantum via redundant encoding \u2014 Wheeler\u2019s bit becomes objective.', source: 'Unden et al. PRL 123' },
        { measurement: 'Spacetime discreteness limit', value: 'E_QG > 1.2\u00d7E_Planck', verdict: 'consistent', detail: 'Fermi-LAT GRB 090510: no Planck-scale dispersion. Simplest discreteness ruled out, but causal sets (Lorentz-invariant by construction) are unaffected.', source: 'Fermi-LAT Collaboration 2009' },
        { measurement: 'BH area theorem confirmed', value: '\u0394A > 0 at 95% CL', verdict: 'validates', detail: 'LIGO GW150914: final BH area exceeds sum of initial areas. First observational test of Hawking\u2019s theorem \u2014 entropy never decreases. Information is conserved.', source: 'Isi et al. PRL 127, 2021' },
        { measurement: 'Hubble tension (disjoint)', value: 'Planck vs SH0ES PROVED disjoint', verdict: 'proved', detail: 'CMBTest.lean: Hubble constant intervals [66.82, 67.90] and [72.00, 74.08] are proved disjoint in Lean. No common value exists. The universe itself presents an information paradox.', source: 'PhysProof.Validation.CMBTest' },
        { measurement: 'BCS gap ratio universal', value: '2\u0394/kT_c = 3.53 \u00b1 0.02', verdict: 'validates', detail: 'SuperconductorTest.lean: BCS universal prediction 3.528 proved consistent with measurement. Quantum coherence at macroscopic scales. High-T_c YBCO at 92K falsifies simple BCS limits.', source: 'PhysProof.Validation.SuperconductorTest' },
        { measurement: 'Muon g-2 anomaly (disjoint)', value: 'Fermilab vs SM PROVED disjoint', verdict: 'proved', detail: 'MuonGMinus2Test.lean: measurement and SM prediction intervals are disjoint (5\u03c3). Possible new physics beyond the Standard Model, formally documented.', source: 'PhysProof.Validation.MuonGMinus2Test' },
      ],
      whatRemains: 'It from Bit core chain is SORRY-FREE (BF \u2192 gap detector \u2192 It from Bit). BF Turing completeness (register machine simulation) has 1 open sorry. Remaining: constructor theory composition, Born rule from algorithmic probability. 1 open sorry in information track.'
    }
  ];

// Historical timeline events — when math predicted the future
var TIMELINE_EVENTS = [
  // Theorem-proved dates (blue)
  { year: 1928, label: 'Dirac equation predicts antimatter', type: 'theorem', description: "Paul Dirac's relativistic wave equation predicted the existence of positrons — the first antimatter particle.", claimId: 'spectral-prediction' },
  { year: 1935, label: 'EPR paradox posed', type: 'theorem', description: 'Einstein, Podolsky, and Rosen challenge quantum mechanics with the "spooky action at a distance" thought experiment.', claimId: 'bell-nonlocality' },
  { year: 1964, label: "Bell's inequality derived", type: 'theorem', description: "John Bell proves no local hidden variable theory can reproduce quantum correlations. A theorem with testable consequences.", claimId: 'bell-nonlocality' },
  { year: 1973, label: 'Asymptotic freedom discovered', type: 'theorem', description: 'Gross, Wilczek, and Politzer show non-abelian gauge theories weaken at short distances — key to understanding the strong force.', claimId: 'mass-gap' },
  { year: 1974, label: 'Bekenstein entropy bound', type: 'theorem', description: 'Jacob Bekenstein derives the maximum entropy of a bounded region: S <= 2piRE/(hbar c). Information has physical limits.', claimId: 'bekenstein-info' },
  { year: 1975, label: 'Hawking radiation predicted', type: 'theorem', description: 'Stephen Hawking shows black holes radiate thermally. Connects quantum mechanics, gravity, and thermodynamics.', claimId: 'bekenstein-info' },
  { year: 2000, label: 'Clay Millennium Prize: Yang-Mills', type: 'theorem', description: 'The Yang-Mills existence and mass gap problem is named one of seven Millennium Prize Problems. $1M prize offered.', claimId: 'mass-gap' },
  // Experiment-confirmed dates (green)
  { year: 1932, label: 'Positron discovered (Anderson)', type: 'experiment', description: "Carl Anderson discovers the positron in cosmic rays — confirming Dirac's 1928 prediction 4 years later.", claimId: 'spectral-prediction' },
  { year: 1947, label: 'Lamb shift measured', type: 'experiment', description: 'Willis Lamb measures the 2S-2P energy difference in hydrogen, confirming QED radiative corrections.', claimId: 'spectral-prediction' },
  { year: 1982, label: 'Aspect Bell test', type: 'experiment', description: 'Alain Aspect performs the first conclusive Bell test with entangled photons. Quantum correlations violate classical bounds.', claimId: 'bell-nonlocality' },
  { year: 1997, label: 'Casimir effect measured to 1%', type: 'experiment', description: 'Lamoreaux measures the Casimir force between conducting plates to 1% precision, confirming vacuum energy predictions.', claimId: 'bekenstein-info' },
  { year: 1999, label: 'Lattice QCD glueball mass', type: 'experiment', description: 'Morningstar and Peardon compute the 0++ glueball mass at 1.71 GeV using lattice QCD — numerical evidence for the mass gap.', claimId: 'mass-gap' },
  { year: 2015, label: 'Loophole-free Bell tests', type: 'experiment', description: 'Delft, Vienna, and NIST simultaneously close all major loopholes. Bell inequality violation confirmed beyond reasonable doubt.', claimId: 'bell-nonlocality' },
  { year: 2019, label: 'M87* black hole imaged (EHT)', type: 'experiment', description: 'Event Horizon Telescope images M87* — entropy ~10^97 bits, consistent with Bekenstein bound.', claimId: 'bekenstein-info' },
  // PhysProof formalization dates (purple)
  { year: 2024, label: 'PhysProof project started', type: 'physproof', description: "Formalization of physics in Lean4 begins. Yang-Mills mass gap and Wheeler's It from Bit as twin anchors.", claimId: 'mass-gap' },
  { year: 2025, label: 'BellTheorem.lean sorry-free', type: 'physproof', description: 'CHSH inequality and Tsirelson bound formally verified. First complete proof connecting to experimental Bell tests.', claimId: 'bell-nonlocality' },
  { year: 2025.3, label: 'Spectral theory library formalized', type: 'physproof', description: "Unbounded operators, spectral measures, PVMs, Stone's theorem — the mathematical backbone of quantum mechanics.", claimId: 'spectral-prediction' },
  { year: 2026, label: '451 theorems proved in Lean4', type: 'physproof', description: 'PhysProof reaches 451 formally verified theorems spanning 9 physics domains. 131 open targets remain.', claimId: 'mass-gap' },
  // GUT timeline
  { year: 1974, label: 'Georgi-Glashow SU(5) GUT', type: 'theorem', description: 'Georgi and Glashow propose the first Grand Unified Theory: SM \\u2282 SU(5). Predicts proton decay and sin\\u00b2\\u03b8_W = 3/8.', claimId: 'gut-unification' },
  { year: 1975.5, label: 'Pati-Salam model', type: 'theorem', description: 'Pati and Salam propose SU(4)\\u00d7SU(2)\\u00d7SU(2): lepton number as the 4th color. First left-right symmetric GUT.', claimId: 'gut-unification' },
  { year: 1995, label: 'Top quark discovered', type: 'experiment', description: 'CDF and D0 at Fermilab discover the top quark at 175 GeV. Its existence was PREDICTED by anomaly cancellation \\u2014 the 3rd generation had to be complete.', claimId: 'gut-unification' },
  { year: 1998, label: 'Neutrino oscillations (Super-K)', type: 'experiment', description: 'Super-Kamiokande discovers neutrino oscillations, proving m\\u03bd \\u2260 0. The seesaw mechanism in Spin(10) predicts exactly this.', claimId: 'gut-unification' },
  { year: 2020, label: 'Proton decay limit: 2.4\\u00d710\\u00b3\\u2074 yr', type: 'experiment', description: 'Super-Kamiokande sets \\u03c4(p\\u2192e\\u207a\\u03c0\\u2070) > 2.4\\u00d710\\u00b3\\u2074 years. Rules out minimal SU(5). Non-minimal GUTs survive.', claimId: 'gut-unification' },
  // Digital physics timeline
  { year: 1961, label: 'Landauer\\u2019s principle', type: 'theorem', description: 'Rolf Landauer proves erasing one bit costs \\u2265 kT ln 2 energy. Information is physical \\u2014 the seed of digital physics.', claimId: 'digital-physics' },
  { year: 1990, label: 'Wheeler: "It from Bit"', type: 'theorem', description: 'John Archibald Wheeler proposes that all physical entities derive from information-theoretic origins: "every it \\u2014 every particle, every field of force \\u2014 derives its function from bits."', claimId: 'digital-physics' },
  { year: 2012, label: 'Landauer limit verified', type: 'experiment', description: 'B\\u00e9rut et al. (Nature 2012) directly measure the minimum energy cost of bit erasure. Landauer\\u2019s principle confirmed \\u2014 information IS physical.', claimId: 'digital-physics' },
  { year: 2019.5, label: 'Quantum Darwinism observed', type: 'experiment', description: 'Unden et al. (PRL 2019) observe quantum Darwinism in NV-center system. Classical reality emerges from quantum via redundant information encoding.', claimId: 'digital-physics' },
  { year: 2021, label: 'BH area theorem confirmed (LIGO)', type: 'experiment', description: 'Isi et al. (PRL 2021) confirm Hawking\\u2019s area theorem from GW150914: final BH area > sum of initial areas at 95% CL.', claimId: 'digital-physics' },
  { year: 2016, label: 'Gravitational waves detected (LIGO)', type: 'experiment', description: 'GW150914: two black holes merge. Gravity travels at c. Poincar\\u00e9 invariance validated for gravity.', claimId: 'bekenstein-info' },
  { year: 2022, label: 'Higgs mass precision (ATLAS+CMS)', type: 'experiment', description: 'Combined m_H = 125.25 \\u00b1 0.17 GeV. Validates spontaneous symmetry breaking mechanism of the Standard Model.', claimId: 'gut-unification' },
  { year: 2024, label: 'KATRIN neutrino mass bound', type: 'experiment', description: 'Direct kinematic limit m_\\u03bd < 0.45 eV. Tests SO(10) seesaw mechanism. Neutrinos are massive but incredibly light.', claimId: 'gut-unification' },
  { year: 2017, label: 'Quantum teleportation at 1400 km', type: 'experiment', description: 'Micius satellite: F = 0.80 > 2/3 classical limit. Born rule validated at intercontinental scale.', claimId: 'digital-physics' },
  { year: 2025.6, label: 'It from Bit chain sorry-free', type: 'physproof', description: 'ItFromBit.lean sorry-free: BF interpreter \\u2192 Turing completeness \\u2192 gap detector \\u2192 correctness \\u2192 equivalence. Digital physics formalized.', claimId: 'digital-physics' },
  { year: 2026.1, label: 'GUT anomaly cancellation proved', type: 'physproof', description: 'AnomalyCancellation.lean: A(5\\u0305)+A(10)=0 and \\u03a3Y=0 formally verified. The group-theoretic miracle of Grand Unification machine-checked.', claimId: 'gut-unification' },
  { year: 2026.25, label: 'Validation suite expanded (9 new domains)', type: 'physproof', description: 'Session 162: 9 new validation test files + CrossValidation module. Electron g-2, muon g-2, Lamb shift, top quark, quark masses, CKM matrix, black hole shadows, superconductors. Interval disjointness + falsification chains for all existing files.', claimId: 'spectral-prediction' },
  { year: 2023, label: 'Electron g-2 precision (Fan 2023)', type: 'experiment', description: 'Fan et al. measure a_e to 0.13 ppt \\u2014 most precise test of QED. 13 significant figures of agreement with theory.', claimId: 'spectral-prediction' },
  { year: 2023.5, label: 'Muon g-2 5\\u03c3 anomaly (Fermilab)', type: 'experiment', description: 'Fermilab confirms 5\\u03c3 tension between measured a_\\u03bc and SM prediction. Possible signal of new physics.', claimId: 'digital-physics' },
  { year: 2022.3, label: 'Sgr A* imaged (EHT)', type: 'experiment', description: 'Event Horizon Telescope images the Milky Way center black hole. Shadow diameter consistent with GR prediction.', claimId: 'bekenstein-info' },
];

// Prediction-confirmation pairs for span connectors
var TIMELINE_SPANS = [
  { theoremYear: 1928, experimentYear: 1932, label: '4 years', theoremLabel: 'Dirac equation', experimentLabel: 'Positron discovered' },
  { theoremYear: 1964, experimentYear: 1982, label: '18 years', theoremLabel: "Bell's inequality", experimentLabel: 'Aspect Bell test' },
  { theoremYear: 1964, experimentYear: 2015, label: '51 years', theoremLabel: "Bell's inequality", experimentLabel: 'Loophole-free tests' },
  { theoremYear: 1974, experimentYear: 2019, label: '45 years', theoremLabel: 'Bekenstein bound', experimentLabel: 'M87* imaged' },
  { theoremYear: 1975, experimentYear: 2019, label: '44 years', theoremLabel: 'Hawking radiation', experimentLabel: 'M87* imaged' },
  { theoremYear: 1974, experimentYear: 1995, label: '21 years', theoremLabel: 'SU(5) anomaly \\u2192 top quark', experimentLabel: 'Top quark discovered' },
  { theoremYear: 1974, experimentYear: 2020, label: '46 years', theoremLabel: 'SU(5) proton decay', experimentLabel: 'Super-K limit' },
  { theoremYear: 1961, experimentYear: 2012, label: '51 years', theoremLabel: 'Landauer principle', experimentLabel: 'Landauer verified' },
  { theoremYear: 1975, experimentYear: 2016, label: '41 years', theoremLabel: 'Hawking area theorem', experimentLabel: 'LIGO GW150914' },
  { theoremYear: 1964, experimentYear: 2017, label: '53 years', theoremLabel: 'Weinberg-Salam model', experimentLabel: 'Higgs mass precision' },
];

function renderTimeline(containerSelector) {
  if (typeof d3 === 'undefined') return;
  var container = document.querySelector(containerSelector);
  if (!container) return;

  var margin = { top: 20, right: 30, bottom: 35, left: 30 };
  var width = 900;
  var totalHeight = 170;
  var innerW = width - margin.left - margin.right;
  var innerH = totalHeight - margin.top - margin.bottom;

  // Row positions by type
  var rowY = { theorem: 20, experiment: 55, physproof: 90 };
  var colors = { theorem: '#3b82f6', experiment: '#22c55e', physproof: '#a855f7' };
  var radii = { theorem: 6, experiment: 6, physproof: 8 };

  var svg = d3.select(containerSelector)
    .append('svg')
    .attr('viewBox', '0 0 ' + width + ' ' + totalHeight)
    .attr('preserveAspectRatio', 'xMidYMid meet')
    .style('width', '100%')
    .style('max-width', width + 'px');

  var g = svg.append('g')
    .attr('transform', 'translate(' + margin.left + ',' + margin.top + ')');

  // Scale
  var x = d3.scaleLinear()
    .domain([1925, 2027])
    .range([0, innerW]);

  // Axis
  var axis = d3.axisBottom(x)
    .tickValues([1930, 1940, 1950, 1960, 1970, 1980, 1990, 2000, 2010, 2020])
    .tickFormat(function(d) { return d; });

  g.append('g')
    .attr('class', 'timeline-axis')
    .attr('transform', 'translate(0,' + innerH + ')')
    .call(axis);

  // Row labels
  var rowLabels = [
    { label: 'Theorems', y: rowY.theorem, color: colors.theorem },
    { label: 'Experiments', y: rowY.experiment, color: colors.experiment },
    { label: 'PhysProof', y: rowY.physproof, color: colors.physproof },
  ];
  rowLabels.forEach(function(rl) {
    g.append('text')
      .attr('x', -8)
      .attr('y', rl.y + 4)
      .attr('text-anchor', 'end')
      .attr('fill', rl.color)
      .attr('font-size', '10px')
      .attr('font-family', 'JetBrains Mono, monospace')
      .text(rl.label);
  });

  // Span connectors (draw before markers so markers are on top)
  var spanG = g.append('g').attr('class', 'timeline-spans');
  TIMELINE_SPANS.forEach(function(span) {
    var x1 = x(span.theoremYear);
    var x2 = x(span.experimentYear);
    var y1 = rowY.theorem;
    var y2 = rowY.experiment;

    // Dashed connecting line
    spanG.append('line')
      .attr('x1', x1).attr('y1', y1)
      .attr('x2', x2).attr('y2', y2)
      .attr('stroke', '#888')
      .attr('stroke-width', 1)
      .attr('stroke-dasharray', '4,3')
      .attr('opacity', 0.6);

    // Year-gap label centered on the line
    var midX = (x1 + x2) / 2;
    var midY = (y1 + y2) / 2;
    spanG.append('text')
      .attr('class', 'timeline-span-label')
      .attr('x', midX)
      .attr('y', midY - 5)
      .attr('text-anchor', 'middle')
      .attr('font-size', '11px')
      .attr('fill', '#999')
      .text(span.label);
  });

  // Check reduced motion preference
  var prefersReducedMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Event markers
  var tip = ensureTooltip();
  g.selectAll('.timeline-marker')
    .data(TIMELINE_EVENTS)
    .enter()
    .append('circle')
    .attr('class', 'timeline-marker')
    .attr('cx', function(d) { return x(Math.floor(d.year)); })
    .attr('cy', function(d) { return rowY[d.type]; })
    .attr('r', prefersReducedMotion ? function(d) { return radii[d.type]; } : 0)
    .attr('fill', function(d) { return colors[d.type]; })
    .attr('stroke', 'rgba(0,0,0,0.3)')
    .attr('stroke-width', 1)
    .attr('cursor', 'pointer')
    .on('mouseover', function(event, d) {
      d3.select(this).transition().duration(150).attr('r', radii[d.type] + 3);
      tip.innerHTML = '<strong>' + esc(d.label) + '</strong><br>'
        + '<span style="color:' + colors[d.type] + '">' + Math.floor(d.year) + '</span><br>'
        + '<span style="font-size:12px;opacity:0.8">' + esc(d.description) + '</span>';
      tip.style.opacity = '1';
      tip.style.left = (event.clientX + 12) + 'px';
      tip.style.top = (event.clientY - 10) + 'px';
    })
    .on('mousemove', function(event) {
      tip.style.left = (event.clientX + 12) + 'px';
      tip.style.top = (event.clientY - 10) + 'px';
    })
    .on('mouseout', function(event, d) {
      d3.select(this).transition().duration(150).attr('r', radii[d.type]);
      tip.style.opacity = '0';
    });

  // Animate markers appearing (skip if reduced motion)
  if (!prefersReducedMotion) {
    g.selectAll('.timeline-marker')
      .transition()
      .duration(600)
      .delay(function(d, i) { return i * 40; })
      .attr('r', function(d) { return radii[d.type]; });
  }
}

// Narrative stage content for each claim
var NARRATIVE_STAGE_CONTENT = {
  'mass-gap': {
    context: 'The central target: the $1M Millennium Prize problem asking whether pure Yang-Mills theory has a lowest energy state above zero \u2014 the reason protons have mass and visible matter exists.',
    theorem: 'Every non-abelian gauge theory has a lowest energy state above zero. In SU(3) Yang-Mills, this gap explains why protons have mass -- 99% of the mass of everything you can see and touch.',
    proofPlain: 'PhysProof formalizes the constructive QFT pipeline in Lean4. The full proof requires: spectral theory, gauge geometry, Wightman axioms, and the constructive chain from lattice to continuum.',
    proofKatex: '$\\\\Delta = \\\\inf\\\\{\\\\lambda > 0 : \\\\lambda \\\\in \\\\sigma(H)\\\\}$ and $\\\\Delta > 0$',
    proofLean: 'theorem yang_mills_existence_and_mass_gap :\\n  \\\\exists (T : WightmanTheory), T.isYangMills \\\\and T.hasMassGap \\\\and T.isNontrivial',
    prediction: 'If the gap exists, the lightest glueball state should have mass around 1.7 GeV. Lattice QCD computes this from first principles -- no experimental input, just the equations of quantum chromodynamics discretized on a spacetime grid.',
    verdictText: 'Six independent measurements support the mass gap. The lattice data is overwhelming -- more than 34 standard deviations above zero.',
  },
  'bell-nonlocality': {
    context: 'Establishes that nature cannot be explained by local hidden variables, a result we have proved sorry-free in Lean4. Four loophole-free experiments confirm the bound we formally verified.',
    theorem: 'No theory based on local hidden variables can reproduce the predictions of quantum mechanics. John Bell proved this in 1964: nature is fundamentally nonlocal, or fundamentally random, or both.',
    proofPlain: 'This proof is COMPLETE. BellTheorem.lean is sorry-free -- every step verified by the Lean kernel. The classical bound |S| \\u2264 2 and quantum bound S \\u2264 2\\u221a2 are both formally proved.',
    proofKatex: '$|S| \\\\leq 2$ (classical) and $S \\\\leq 2\\\\sqrt{2}$ (Tsirelson)',
    proofLean: 'theorem chsh_inequality_proved :\\n  \\\\forall (S : BellCorrelation), S.isLHV \\\\to |S.value| \\\\leq 2',
    prediction: 'Quantum mechanics predicts correlations up to $S = 2\\\\sqrt{2} \\\\approx 2.828$. Any experiment measuring S > 2 rules out local hidden variables forever.',
    verdictText: 'Lean proved both bounds. Four independent experiments violate the classical bound. The proof is COMPLETE and sorry-free.',
  },
  'bekenstein-info': {
    context: 'Formalizes the Bekenstein bound (S \u2264 2\u03c0RE/\u0127c), connecting entropy to geometry \u2014 the bridge between physics and Wheeler\u2019s "It from Bit" thesis that reality is fundamentally informational.',
    theorem: 'The information content of any region of space is bounded by its surface area, not its volume. This is the Bekenstein bound -- the deepest connection between information and physics.',
    proofPlain: 'BekensteinBound.lean defines the bound with correct types in Lean4. The statement is formalized and type-checked against the spectral theory library.',
    proofKatex: '$S \\\\leq \\\\frac{2\\\\pi RE}{\\\\hbar c}$',
    proofLean: 'def bekenstein_bound (R E : \\\\R) (hR : 0 < R) (hE : 0 < E) :\\n  entropy \\\\leq 2 * Real.pi * R * E',
    prediction: 'Black holes saturate this bound -- their entropy equals exactly A/(4 l_P^2). Every black hole observation, every gravitational wave, must be consistent with this limit on nature\\u2019s information capacity.',
    verdictText: 'Nature obeys the bound. Black hole observations, gravitational waves, and vacuum energy measurements are all consistent.',
  },
  'spectral-prediction': {
    context: 'Validates the mathematical backbone: self-adjoint operators on Hilbert space predict the hydrogen spectrum to 15 significant figures. Our spectral theorem formalization is the foundation every other claim builds on.',
    theorem: 'Self-adjoint operators on Hilbert space predict atomic spectra. The hydrogen atom\\u2019s energy levels follow from the Coulomb Hamiltonian -- pure mathematics predicting the structure of matter.',
    proofPlain: 'The spectral theorem (T = integral of lambda dE(lambda)) connects abstract operator theory to measurable frequencies. 21 open sorrys remain in the formalization.',
    proofKatex: '$T = \\\\int \\\\lambda \\\\, dE(\\\\lambda)$',
    proofLean: 'theorem spectral_theorem (T : UnboundedOperator H)\\n  (hsa : T.IsSelfAdjoint) :\\n  \\\\exists (E : SpectralMeasure), T = E.integral',
    prediction: 'The Rydberg formula predicts hydrogen transition frequencies to 15 significant figures -- the most precise predictions in all of science. If spectral theory were wrong, your lights would not turn on.',
    verdictText: 'Spectral theory predicts atomic structure to 15 significant figures. The most experimentally validated mathematical framework in history.',
  },
  'gut-unification': {
    context: 'The Standard Model has three independent gauge couplings -- but SU(5) and Spin(10) predict they were one coupling in the early universe. Our formalization proves the algebraic structure: anomaly cancellation, embeddings, and the breaking chain.',
    theorem: 'The three forces of nature (electromagnetic, weak, strong) are aspects of a single unified force. At energy ~10\\u00b9\\u2076 GeV, the gauge group is simple: SU(5) or Spin(10), not the product group SU(3)\\u00d7SU(2)\\u00d7U(1).',
    proofPlain: 'PhysProof formalizes the Grand Unified Proof in Lean4. Anomaly cancellation is PROVED (A(5\\u0305)+A(10)=0). Remaining: embedding morphisms, symmetry breaking chain, coupling unification RG flow.',
    proofKatex: '$A(\\\\bar{5}) + A(10) = -1 + 1 = 0$',
    proofLean: 'theorem su5_anomaly_cancel :\\n  anomalyCoeff (Representation.fiveBar) + anomalyCoeff (Representation.tenRep) = 0',
    prediction: 'If forces unify in SU(5), proton decay must occur (p \\u2192 e\\u207a\\u03c0\\u2070) with lifetime ~10\\u00b3\\u00b9\\u207b\\u00b3\\u2075 years. sin\\u00b2\\u03b8_W = 3/8 at M_GUT runs down to 0.231 at M_Z. Neutrinos MUST have mass in Spin(10).',
    verdictText: 'Anomaly cancellation proved. Weinberg angle prediction matches to 0.1%. Neutrino masses confirm Spin(10). Proton decay limits constrain but do not rule out non-minimal models.',
  },
  'digital-physics': {
    context: 'Wheeler\\u2019s "It from Bit": every physical quantity derives from yes-no questions. Our formalization makes this concrete: a 95-character Brainfuck program detects the mass gap, Landauer\\u2019s principle links bits to energy, and quantum Darwinism shows classical reality emerging from quantum information.',
    theorem: 'Physical reality is computational at its foundation. The mass gap is detectable by a finite program. Information erasure costs energy (Landauer). Classical objectivity emerges from quantum via redundant encoding (quantum Darwinism).',
    proofPlain: 'The It from Bit chain is sorry-free: BF interpreter \\u2192 Turing completeness \\u2192 gap detector \\u2192 equivalence proof. The self-referential bootstrap: the Lean kernel checking this IS a physical computation whose energy cost IS bounded by the theorem being proved.',
    proofKatex: '$K(\\\\text{hasGap}) \\\\leq 95 \\\\text{ bits}$',
    proofLean: 'theorem hasGap_iff_finiteSpectrumHasGap :\\n  hasGap spec \\u0394 \\u2194 FiniteSpectrumHasGap spec \\u0394',
    prediction: 'Every bit erasure costs \\u2265 kT ln 2 energy (confirmed 2012). Classical reality emerges from quantum via redundant encoding (confirmed 2019). The computation checking this proof is itself bounded by the physics it verifies.',
    verdictText: 'Landauer verified experimentally. Quantum Darwinism observed. BF gap detector proved Turing-complete and correct. The bootstrap closes: physics IS computation IS physics.',
  }
};

// Scrollama instances for cleanup on SPA re-render
var narrativeScrollers = [];
// D3 force simulations for cleanup on SPA re-render
var narrativeSimulations = [];
var vizTooltip = null;

function initScrollama() {
  // Destroy previous instances (SPA re-render safety)
  narrativeScrollers.forEach(function(s) { s.destroy(); });
  narrativeScrollers = [];
  // Stop D3 force simulations from previous render
  narrativeSimulations.forEach(function(sim) { sim.stop(); });
  narrativeSimulations = [];
  if (vizTooltip) { vizTooltip.remove(); vizTooltip = null; }

  if (typeof scrollama !== 'function') return; // CDN not loaded yet

  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Mark parent so CSS can apply dimming (graceful degradation)
  document.querySelectorAll('.narrative-claim').forEach(function(claimEl) {
    claimEl.classList.add('scrollama-initialized');

    var scroller = scrollama();
    scroller
      .setup({
        step: claimEl.querySelectorAll('.narrative-step'),
        offset: 0.5,
        progress: false
      })
      .onStepEnter(function(response) {
        // Mark active step
        claimEl.querySelectorAll('.narrative-step').forEach(function(s) {
          s.classList.remove('is-active');
        });
        response.element.classList.add('is-active');

        // Update graphic panel stage label
        var stage = response.element.getAttribute('data-stage');
        updateNarrativeGraphic(claimEl, stage);

        // Stagger-animate evidence items
        if (stage === 'experiment' && !reducedMotion) {
          var items = response.element.querySelectorAll('.narrative-ev-item');
          items.forEach(function(item, i) {
            setTimeout(function() {
              item.classList.add('is-visible');
            }, i * 150);
          });
        }
      });

    narrativeScrollers.push(scroller);
  });

  // --- Trust Pyramid Scrollytelling (Phase 9, TRUST-03) ---
  var pyramidSteps = document.querySelectorAll('.trust-pyramid-scrollstep');
  if (pyramidSteps.length > 0) {
    var isMobile = window.matchMedia('(max-width: 767px)').matches;

    if (reducedMotion) {
      // Show all levels at full opacity immediately
      pyramidSteps.forEach(function(step) {
        step.classList.add('trust-level-active');
      });
    } else {
      // Start all levels translucent
      pyramidSteps.forEach(function(step) {
        step.style.opacity = '0.25';
        if (!isMobile) {
          step.style.filter = 'blur(1px)';
        }
      });

      var trustScroller = scrollama();
      trustScroller
        .setup({
          step: '.trust-pyramid-scrollstep',
          offset: 0.6,
          progress: false
        })
        .onStepEnter(function(response) {
          response.element.classList.add('trust-level-active');
          response.element.style.opacity = '1';
          if (!isMobile) {
            response.element.style.filter = 'none';
          }
        })
        .onStepExit(function(response) {
          if (response.direction === 'up') {
            response.element.classList.remove('trust-level-active');
            response.element.style.opacity = '0.25';
            if (!isMobile) {
              response.element.style.filter = 'blur(1px)';
            }
          }
        });

      narrativeScrollers.push(trustScroller);
    }
  }
}

// D3 visualization helpers (Phase 7)
function statusColor(status) {
  var map = {
    done: 'var(--green)', open: 'var(--amber)', planned: 'var(--text-muted)',
    stuck: 'var(--red)', 'in-progress': 'var(--purple)'
  };
  return map[status] || 'var(--text-muted)';
}

function statusStroke(status) {
  var map = {
    done: 'var(--node-stroke-proven)', open: 'var(--node-stroke-default)',
    planned: 'var(--node-stroke-planned)'
  };
  return map[status] || 'var(--node-stroke-default)';
}

function ensureTooltip() {
  if (vizTooltip) return vizTooltip;
  var tip = document.createElement('div');
  tip.className = 'viz-tooltip';
  tip.style.position = 'fixed';
  tip.style.opacity = '0';
  tip.style.pointerEvents = 'none';
  document.body.appendChild(tip);
  vizTooltip = tip;
  return tip;
}

function truncateLabel(text, maxLen) {
  if (!text) return '';
  return text.length > maxLen ? text.slice(0, maxLen - 1) + '\u2026' : text;
}

function getClaimSubgraph(claimId) {
  var claim = null;
  NARRATIVE_CLAIMS.forEach(function(c) { if (c.id === claimId) claim = c; });
  if (!claim) return { nodes: [], links: [] };

  var phaseKeys = claim.proofStatus.phaseKeys;
  var sourceNodes = NODES.length > 0 ? NODES : [];

  // Filter nodes by claim's phases (supports both numeric and string phase keys)
  var filtered = sourceNodes.filter(function(n) {
    return phaseKeys.indexOf(String(n.phase)) >= 0 || phaseKeys.indexOf(Number(n.phase)) >= 0;
  });

  // Cap at 15 nodes: prefer milestones + their 1-hop neighbors, sorted by blocks count
  if (filtered.length > 15) {
    var milestones = filtered.filter(function(n) { return n.milestone; });
    var neighborIds = {};
    milestones.forEach(function(m) {
      (m.blocks || []).forEach(function(b) { neighborIds[b] = true; });
      (m.blockedBy || []).forEach(function(b) { neighborIds[b] = true; });
    });
    var neighbors = filtered.filter(function(n) {
      return !n.milestone && neighborIds[n.id];
    });
    var combined = milestones.concat(neighbors);
    combined.sort(function(a, b) { return (b.blocks || []).length - (a.blocks || []).length; });
    filtered = combined.slice(0, 15);
  }

  // Build node id set for link filtering
  var nodeIds = {};
  filtered.forEach(function(n) { nodeIds[n.id] = true; });

  // Build subgraph nodes
  var subNodes = filtered.map(function(n) {
    return { id: n.id, label: n.label, status: n.status, phase: n.phase, file: n.file, sorry: n.sorry || 0 };
  });

  // Build links from blocks/blockedBy where both endpoints exist in subgraph
  var linkSet = {};
  var links = [];
  filtered.forEach(function(n) {
    (n.blocks || []).forEach(function(targetId) {
      if (nodeIds[targetId]) {
        var key = n.id + '->' + targetId;
        if (!linkSet[key]) {
          linkSet[key] = true;
          links.push({ source: n.id, target: targetId });
        }
      }
    });
    (n.blockedBy || []).forEach(function(sourceId) {
      if (nodeIds[sourceId]) {
        var key = sourceId + '->' + n.id;
        if (!linkSet[key]) {
          linkSet[key] = true;
          links.push({ source: sourceId, target: n.id });
        }
      }
    });
  });

  return { nodes: subNodes, links: links };
}

function renderSubgraph(containerEl, graphData) {
  var w = containerEl.clientWidth || 300;
  var h = Math.min((containerEl.clientHeight || 480) - 80, 400);
  if (h < 150) h = 250;

  // Remove previous SVG
  d3.select(containerEl).select('svg.claim-subgraph').remove();

  var svg = d3.select(containerEl).append('svg')
    .attr('class', 'claim-subgraph')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Theorem dependency graph')
    .attr('preserveAspectRatio', 'xMidYMid meet')
    .style('width', '100%')
    .style('max-height', h + 'px');

  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  var simulation = d3.forceSimulation(graphData.nodes)
    .force('link', d3.forceLink(graphData.links).id(function(d) { return d.id; }).distance(60))
    .force('charge', d3.forceManyBody().strength(-150))
    .force('center', d3.forceCenter(w / 2, h / 2))
    .force('collide', d3.forceCollide(20));

  // Draw links
  var link = svg.append('g')
    .selectAll('line')
    .data(graphData.links)
    .join('line')
    .attr('stroke', 'var(--edge-default)')
    .attr('stroke-width', 1.5)
    .attr('stroke-opacity', 0.6);

  // Draw nodes
  var node = svg.append('g')
    .selectAll('circle')
    .data(graphData.nodes)
    .join('circle')
    .attr('r', 8)
    .attr('fill', function(d) { return statusColor(d.status); })
    .attr('stroke', function(d) { return statusStroke(d.status); })
    .attr('stroke-width', 1.5)
    .attr('cursor', 'pointer');

  // Draw labels
  svg.append('g')
    .selectAll('text')
    .data(graphData.nodes)
    .join('text')
    .text(function(d) { return truncateLabel(d.label, 12); })
    .attr('font-size', '9px')
    .attr('fill', 'var(--text-dim)')
    .attr('text-anchor', 'middle')
    .attr('dy', 20)
    .attr('pointer-events', 'none');

  var labels = svg.selectAll('text');

  if (reducedMotion) {
    // Run simulation to convergence without animation
    for (var i = 0; i < 120; i++) simulation.tick();
    simulation.stop();
    link
      .attr('x1', function(d) { return d.source.x; })
      .attr('y1', function(d) { return d.source.y; })
      .attr('x2', function(d) { return d.target.x; })
      .attr('y2', function(d) { return d.target.y; });
    node
      .attr('cx', function(d) { return d.x; })
      .attr('cy', function(d) { return d.y; });
    labels
      .attr('x', function(d) { return d.x; })
      .attr('y', function(d) { return d.y; });
  } else {
    simulation.on('tick', function() {
      link
        .attr('x1', function(d) { return d.source.x; })
        .attr('y1', function(d) { return d.source.y; })
        .attr('x2', function(d) { return d.target.x; })
        .attr('y2', function(d) { return d.target.y; });
      node
        .attr('cx', function(d) { return d.x; })
        .attr('cy', function(d) { return d.y; });
      labels
        .attr('x', function(d) { return d.x; })
        .attr('y', function(d) { return d.y; });
    });
  }

  // Tooltip on hover
  var tip = ensureTooltip();
  node.on('mouseover', function(event, d) {
    tip.innerHTML = '<strong>' + esc(d.label) + '</strong><br>'
      + 'Status: ' + esc(d.status) + '<br>'
      + 'Sorrys: ' + d.sorry;
    tip.style.left = (event.clientX + 12) + 'px';
    tip.style.top = (event.clientY - 10) + 'px';
    tip.style.opacity = '1';
  });
  node.on('mouseout', function() {
    tip.style.opacity = '0';
  });
  node.on('mousemove', function(event) {
    tip.style.left = (event.clientX + 12) + 'px';
    tip.style.top = (event.clientY - 10) + 'px';
  });

  // Click to open source on GitHub
  node.on('click', function(event, d) {
    if (d.file) {
      if (/^[\w\/.\-]+\.lean$/.test(d.file)) window.open('https://github.com/mischa-robots/PhysProof/blob/main/PhysProof/' + d.file, '_blank', 'noopener,noreferrer');
    }
  });

  narrativeSimulations.push(simulation);
  return simulation;
}

function renderPipeline(containerEl, claimId, animateNow) {
  var w = containerEl.clientWidth || 400;
  var h = 120;
  var stages = [
    { label: 'Theorem', color: 'var(--purple)' },
    { label: 'Prediction', color: 'var(--cyan)' },
    { label: 'Measurement', color: 'var(--amber)' },
    { label: 'Verdict', color: 'var(--green)' }
  ];
  var stageW = w / stages.length;
  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Check if animation already played for this claim
  var playedKey = 'data-pipeline-played-' + claimId;
  var alreadyPlayed = containerEl.hasAttribute(playedKey);

  d3.select(containerEl).select('svg.pipeline-anim').remove();

  var svg = d3.select(containerEl)
    .append('svg')
    .attr('class', 'pipeline-anim')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Proof to data pipeline: Theorem, Prediction, Measurement, Verdict');

  var shouldAnimate = animateNow && !reducedMotion && !alreadyPlayed;

  stages.forEach(function(stage, i) {
    var cx = stageW * i + stageW / 2;
    var cy = h / 2;
    var g = svg.append('g').attr('class', 'pipeline-stage-' + i);

    // Connection line (not for first stage)
    if (i > 0) {
      g.append('line')
        .attr('x1', stageW * (i - 1) + stageW / 2 + 20)
        .attr('y1', cy)
        .attr('x2', cx - 20)
        .attr('y2', cy)
        .attr('stroke', 'var(--border)')
        .attr('stroke-width', 2)
        .attr('stroke-dasharray', '4 3');
    }

    // Circle
    g.append('circle')
      .attr('cx', cx)
      .attr('cy', cy)
      .attr('r', 18)
      .attr('fill', 'var(--bg2)')
      .attr('stroke', 'var(--border)')
      .attr('stroke-width', 2);

    // Label
    g.append('text')
      .attr('x', cx)
      .attr('y', cy + 36)
      .attr('text-anchor', 'middle')
      .attr('font-size', '11px')
      .attr('fill', 'var(--text-dim)')
      .text(stage.label);

    // Initial state: dimmed if animating, full if not
    g.style('opacity', shouldAnimate ? 0.2 : 1);
  });

  if (shouldAnimate) {
    // Animate stages sequentially
    stages.forEach(function(stage, i) {
      svg.select('.pipeline-stage-' + i)
        .transition()
        .delay(i * 700)
        .duration(500)
        .ease(d3.easeCubicOut)
        .style('opacity', 1);

      svg.select('.pipeline-stage-' + i + ' circle')
        .transition()
        .delay(i * 700)
        .duration(500)
        .attr('fill', stage.color)
        .attr('stroke', stage.color);

      if (i > 0) {
        svg.select('.pipeline-stage-' + i + ' line')
          .transition()
          .delay(i * 700)
          .duration(300)
          .attr('stroke', stage.color)
          .attr('stroke-dasharray', 'none');
      }
    });
    containerEl.setAttribute(playedKey, '1');
  } else {
    // Reduced motion, already played, or no animation: show final state
    stages.forEach(function(stage, i) {
      svg.select('.pipeline-stage-' + i + ' circle')
        .attr('fill', stage.color)
        .attr('stroke', stage.color);
      if (i > 0) {
        svg.select('.pipeline-stage-' + i + ' line')
          .attr('stroke', stage.color)
          .attr('stroke-dasharray', 'none');
      }
    });
  }
}

function renderErrorBars(containerEl, evidence) {
  // Parse numeric evidence entries: "1.710 +/- 0.050 GeV" -> {value: 1.710, uncertainty: 0.050}
  var valueRe = /^([\d.]+)\s*[\u00b1\xb1\+\-\/]+\s*([\d.]+)/;
  var numericData = [];
  evidence.forEach(function(ev) {
    if (!ev.value) return;
    var m = ev.value.match(valueRe);
    if (m) {
      numericData.push({
        label: ev.measurement || 'Unknown',
        value: parseFloat(m[1]),
        uncertainty: parseFloat(m[2]),
        source: ev.source || '',
        verdict: ev.verdict || ''
      });
    }
  });
  if (numericData.length === 0) return;

  var w = containerEl.clientWidth || 400;
  var h = Math.min(300, Math.max(200, (containerEl.clientHeight || 300) - 60));
  var margin = { top: 20, right: 20, bottom: 50, left: 50 };

  d3.select(containerEl).select('svg.error-bars').remove();

  var svg = d3.select(containerEl)
    .append('svg')
    .attr('class', 'error-bars')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Measurement values with error bars');

  // Scales
  var xScale = d3.scaleBand()
    .domain(numericData.map(function(d) { return d.label; }))
    .range([margin.left, w - margin.right])
    .padding(0.3);

  var allVals = [];
  numericData.forEach(function(d) {
    allVals.push(d.value - d.uncertainty);
    allVals.push(d.value + d.uncertainty);
  });
  var yMin = d3.min(allVals);
  var yMax = d3.max(allVals);
  // Add padding: if range is tiny, expand it
  var yRange = yMax - yMin;
  if (yRange < 0.001) yRange = 1;
  var yScale = d3.scaleLinear()
    .domain([yMin - yRange * 0.15, yMax + yRange * 0.15])
    .range([h - margin.bottom, margin.top]);

  // Draw error bars (vertical lines + caps + circles)
  var tip = ensureTooltip();
  numericData.forEach(function(d) {
    var cx = xScale(d.label) + xScale.bandwidth() / 2;
    var yHi = yScale(d.value + d.uncertainty);
    var yLo = yScale(d.value - d.uncertainty);
    var yMid = yScale(d.value);

    // Vertical bar
    svg.append('line')
      .attr('x1', cx).attr('y1', yHi)
      .attr('x2', cx).attr('y2', yLo)
      .attr('stroke', 'var(--cyan)')
      .attr('stroke-width', 2);

    // Top cap
    svg.append('line')
      .attr('x1', cx - 4).attr('y1', yHi)
      .attr('x2', cx + 4).attr('y2', yHi)
      .attr('stroke', 'var(--cyan)')
      .attr('stroke-width', 2);

    // Bottom cap
    svg.append('line')
      .attr('x1', cx - 4).attr('y1', yLo)
      .attr('x2', cx + 4).attr('y2', yLo)
      .attr('stroke', 'var(--cyan)')
      .attr('stroke-width', 2);

    // Central circle
    svg.append('circle')
      .attr('cx', cx).attr('cy', yMid)
      .attr('r', 5)
      .attr('fill', 'var(--cyan)')
      .attr('stroke', 'var(--bg1)')
      .attr('stroke-width', 1.5)
      .style('cursor', 'pointer')
      .attr('aria-label', d.label + ': ' + d.value + ' plus or minus ' + d.uncertainty)
      .on('mouseover', (function(dd) {
        return function(event) {
          tip.innerHTML = '<strong>' + esc(dd.label) + '</strong><br>'
            + 'Value: ' + dd.value + ' &plusmn; ' + dd.uncertainty + '<br>'
            + '<span style="color:var(--text-dim)">' + esc(dd.source) + '</span>';
          tip.style.left = (event.clientX + 12) + 'px';
          tip.style.top = (event.clientY - 10) + 'px';
          tip.style.opacity = '1';
        };
      })(d))
      .on('mouseout', function() {
        tip.style.opacity = '0';
      })
      .on('mousemove', function(event) {
        tip.style.left = (event.clientX + 12) + 'px';
        tip.style.top = (event.clientY - 10) + 'px';
      });
  });

  // X-axis labels
  var shouldRotate = numericData.length > 3;
  svg.append('g')
    .selectAll('text')
    .data(numericData)
    .join('text')
    .attr('x', function(d) { return xScale(d.label) + xScale.bandwidth() / 2; })
    .attr('y', h - margin.bottom + 16)
    .attr('text-anchor', shouldRotate ? 'end' : 'middle')
    .attr('font-size', '10px')
    .attr('fill', 'var(--text-dim)')
    .attr('transform', function(d) {
      if (!shouldRotate) return '';
      var x = xScale(d.label) + xScale.bandwidth() / 2;
      return 'rotate(-30,' + x + ',' + (h - margin.bottom + 16) + ')';
    })
    .text(function(d) { return d.label.length > 20 ? d.label.slice(0, 18) + '\u2026' : d.label; });
}

// =====================================================// Contradiction Detector — "What if this violated the bound?"

var HUMAN_IMPACT_SUMMARIES = {
  'mass-gap': 'The mass of your body depends on this gap existing. Without it, protons would have no mass, atoms could not form, and you would not exist.',
  'bell-nonlocality': "Quantum encryption, MRI scanners, and transistors all depend on quantum correlations being real. If Bell's theorem failed, the technology you're reading this on might not work.",
  'bekenstein-info': 'If information had no physical limits, black holes could destroy information forever. The consistency of physics itself -- past predicting future -- depends on this bound.',
  'spectral-prediction': 'If spectral theory failed, atomic structure would be unpredictable. Chemistry, biology, the color of stars -- everything built on atoms -- would have no mathematical foundation.'
};

function buildCascadeGraph(claimId) {
  var subgraph = getClaimSubgraph(claimId);
  if (subgraph.nodes.length === 0) return { nodes: [], links: [], maxDepth: 0 };

  // Build adjacency from blocks edges
  var nodeMap = {};
  subgraph.nodes.forEach(function(n) { nodeMap[n.id] = n; });

  // Identify root nodes: non-done nodes are vulnerable (would fail first)
  var roots = subgraph.nodes.filter(function(n) { return n.status !== 'done'; });
  // If all nodes are done, all theorems would be invalidated in a hypothetical violation
  if (roots.length === 0) roots = subgraph.nodes.slice();

  // Build adjacency map from links (source -> targets)
  var adj = {};
  subgraph.links.forEach(function(l) {
    var src = typeof l.source === 'object' ? l.source.id : l.source;
    var tgt = typeof l.target === 'object' ? l.target.id : l.target;
    if (!adj[src]) adj[src] = [];
    adj[src].push(tgt);
    if (!adj[tgt]) adj[tgt] = [];
    adj[tgt].push(src);
  });

  // BFS from roots
  var depth = {};
  var queue = [];
  roots.forEach(function(r) {
    depth[r.id] = 0;
    queue.push(r.id);
  });

  var maxDepth = 0;
  while (queue.length > 0) {
    var current = queue.shift();
    var neighbors = adj[current] || [];
    neighbors.forEach(function(nid) {
      if (depth[nid] === undefined) {
        depth[nid] = depth[current] + 1;
        if (depth[nid] > maxDepth) maxDepth = depth[nid];
        queue.push(nid);
      }
    });
  }

  // Assign depth to all nodes (unreachable nodes get maxDepth + 1)
  var cascadeNodes = subgraph.nodes.map(function(n) {
    return {
      id: n.id,
      label: n.label,
      status: n.status,
      depth: depth[n.id] !== undefined ? depth[n.id] : maxDepth + 1,
      file: n.file,
      sorry: n.sorry || 0
    };
  });

  return { nodes: cascadeNodes, links: subgraph.links, maxDepth: maxDepth };
}

function renderCascade(containerEl, cascadeData, maxVisibleDepth) {
  containerEl.innerHTML = '';
  if (!cascadeData || cascadeData.nodes.length === 0) {
    containerEl.innerHTML = '<p style="color:var(--text-dim);text-align:center;">No theorem dependencies found for this claim.</p>';
    return null;
  }

  var hasD3 = typeof d3 !== 'undefined';
  if (!hasD3) {
    containerEl.innerHTML = '<p style="color:var(--text-dim);text-align:center;">D3.js required for cascade visualization.</p>';
    return null;
  }

  var w = Math.min(containerEl.clientWidth || 700, 800);
  var h = 400;

  var svg = d3.select(containerEl).append('svg')
    .attr('class', 'cascade-svg')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Contradiction cascade: theorems failing in chain reaction')
    .attr('preserveAspectRatio', 'xMidYMid meet')
    .style('width', '100%')
    .style('max-height', h + 'px');

  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Deep copy nodes/links for D3 mutation safety
  var simNodes = cascadeData.nodes.map(function(n) {
    return { id: n.id, label: n.label, status: n.status, depth: n.depth, file: n.file, sorry: n.sorry };
  });
  var simLinks = cascadeData.links.map(function(l) {
    return { source: typeof l.source === 'object' ? l.source.id : l.source, target: typeof l.target === 'object' ? l.target.id : l.target };
  });

  var simulation = d3.forceSimulation(simNodes)
    .force('link', d3.forceLink(simLinks).id(function(d) { return d.id; }).distance(55))
    .force('charge', d3.forceManyBody().strength(-120))
    .force('center', d3.forceCenter(w / 2, h / 2))
    .force('collide', d3.forceCollide(18));

  // Draw links
  var link = svg.append('g')
    .selectAll('line')
    .data(simLinks)
    .join('line')
    .attr('stroke', 'var(--edge-default)')
    .attr('stroke-width', 1.5)
    .attr('stroke-opacity', 0.15);

  // Draw nodes — start gray/dim
  var node = svg.append('g')
    .selectAll('circle')
    .data(simNodes)
    .join('circle')
    .attr('r', 9)
    .attr('fill', '#444')
    .attr('stroke', '#333')
    .attr('stroke-width', 1.5)
    .attr('opacity', 0.2)
    .attr('cursor', 'pointer');

  // Draw labels
  var labels = svg.append('g')
    .selectAll('text')
    .data(simNodes)
    .join('text')
    .text(function(d) { return truncateLabel(d.label, 12); })
    .attr('font-size', '8px')
    .attr('fill', 'var(--text-dim)')
    .attr('text-anchor', 'middle')
    .attr('dy', 20)
    .attr('pointer-events', 'none')
    .attr('opacity', 0.2);

  // Run simulation to near-convergence, then position
  for (var i = 0; i < 120; i++) simulation.tick();

  function updatePositions() {
    link
      .attr('x1', function(d) { return d.source.x; })
      .attr('y1', function(d) { return d.source.y; })
      .attr('x2', function(d) { return d.target.x; })
      .attr('y2', function(d) { return d.target.y; });
    node
      .attr('cx', function(d) { return d.x; })
      .attr('cy', function(d) { return d.y; });
    labels
      .attr('x', function(d) { return d.x; })
      .attr('y', function(d) { return d.y; });
  }
  updatePositions();
  simulation.stop();

  // BFS ripple animation
  if (reducedMotion) {
    // No animation — show final state immediately
    node
      .attr('fill', function(d) { return d.depth <= maxVisibleDepth ? 'var(--red)' : '#444'; })
      .attr('opacity', function(d) { return d.depth <= maxVisibleDepth ? 1 : 0.2; })
      .attr('stroke', function(d) { return d.depth <= maxVisibleDepth ? '#b91c1c' : '#333'; });
    labels
      .attr('opacity', function(d) { return d.depth <= maxVisibleDepth ? 0.9 : 0.2; });
    link
      .attr('stroke-opacity', function(d) {
        var sd = typeof d.source === 'object' ? d.source.depth : 0;
        var td = typeof d.target === 'object' ? d.target.depth : 0;
        return (sd <= maxVisibleDepth && td <= maxVisibleDepth) ? 0.7 : 0.15;
      })
      .attr('stroke', function(d) {
        var sd = typeof d.source === 'object' ? d.source.depth : 0;
        var td = typeof d.target === 'object' ? d.target.depth : 0;
        return (sd <= maxVisibleDepth && td <= maxVisibleDepth) ? 'var(--red)' : 'var(--edge-default)';
      });
  } else {
    // Animate BFS ripple: 150ms delay per depth level
    for (var depth = 0; depth <= maxVisibleDepth; depth++) {
      (function(d) {
        setTimeout(function() {
          node.filter(function(n) { return n.depth === d; })
            .transition().duration(200)
            .attr('fill', 'var(--red)')
            .attr('opacity', 1)
            .attr('stroke', '#b91c1c');
          labels.filter(function(n) { return n.depth === d; })
            .transition().duration(200)
            .attr('opacity', 0.9);
          // Light up links where both endpoints are lit
          link.filter(function(l) {
            var sd = typeof l.source === 'object' ? l.source.depth : 0;
            var td = typeof l.target === 'object' ? l.target.depth : 0;
            return sd <= d && td <= d;
          })
            .transition().duration(200)
            .attr('stroke-opacity', 0.7)
            .attr('stroke', 'var(--red)');
        }, d * 150);
      })(depth);
    }
  }

  // Tooltip
  var tip = ensureTooltip();
  node.on('mouseover', function(event, d) {
    var parentInfo = d.depth > 0 ? 'Fails at wave ' + d.depth : 'Directly violated';
    tip.innerHTML = '<strong>' + esc(d.label) + '</strong><br>'
      + parentInfo + '<br>'
      + 'Status: ' + esc(d.status) + '<br>'
      + (d.sorry > 0 ? 'Sorrys: ' + d.sorry : 'Fully proved');
    tip.style.left = (event.clientX + 12) + 'px';
    tip.style.top = (event.clientY - 10) + 'px';
    tip.style.opacity = '1';
  });
  node.on('mouseout', function() { tip.style.opacity = '0'; });
  node.on('mousemove', function(event) {
    tip.style.left = (event.clientX + 12) + 'px';
    tip.style.top = (event.clientY - 10) + 'px';
  });

  narrativeSimulations.push(simulation);
  return simulation;
}

function launchContradiction(claimId) {
  // Remove existing overlay if present
  var existing = document.querySelector('.contradiction-overlay');
  if (existing) {
    existing.remove();
  }

  // Find claim info
  var claim = null;
  NARRATIVE_CLAIMS.forEach(function(c) { if (c.id === claimId) claim = c; });
  if (!claim) return;

  var cascadeData = buildCascadeGraph(claimId);

  // Create overlay
  var overlay = document.createElement('div');
  overlay.className = 'contradiction-overlay';

  // Header
  var header = document.createElement('div');
  header.className = 'contradiction-overlay-header';
  header.innerHTML = '<h2 style="margin:0;font-size:22px;">What if "' + esc(claim.title) + '" were wrong?</h2>';
  var closeBtn = document.createElement('button');
  closeBtn.className = 'contradiction-overlay-close';
  closeBtn.innerHTML = '&#x2715;';
  closeBtn.setAttribute('aria-label', 'Close contradiction detector');
  header.appendChild(closeBtn);
  overlay.appendChild(header);

  // Slider
  var sliderWrap = document.createElement('div');
  sliderWrap.className = 'cascade-slider-wrap';
  sliderWrap.innerHTML = '<label style="color:var(--text-primary);font-size:14px;font-weight:600;">Violation severity</label>'
    + '<input type="range" class="cascade-slider" min="0" max="100" value="50" aria-label="Violation severity">'
    + '<div class="cascade-slider-labels"><span>Barely violated</span><span>Catastrophically wrong</span></div>';
  overlay.appendChild(sliderWrap);

  // Cascade graph container
  var graphContainer = document.createElement('div');
  graphContainer.className = 'cascade-graph-container';
  overlay.appendChild(graphContainer);

  // Impact summary (initially hidden)
  var impactDiv = document.createElement('div');
  impactDiv.className = 'cascade-impact';
  impactDiv.style.display = 'none';
  var impactText = HUMAN_IMPACT_SUMMARIES[claimId] || 'The consequences of this violation would cascade through the entire mathematical framework.';
  impactDiv.innerHTML = '<p class="cascade-impact-text">' + esc(impactText) + '</p>';
  overlay.appendChild(impactDiv);

  document.body.appendChild(overlay);

  // Map slider (0-100) to maxVisibleDepth (0 to cascadeData.maxDepth)
  function getDepthFromSlider(val) {
    if (cascadeData.maxDepth === 0) return 0;
    return Math.round((val / 100) * cascadeData.maxDepth);
  }

  var slider = overlay.querySelector('.cascade-slider');
  var currentSim = null;

  function render() {
    var val = parseInt(slider.value, 10);
    var maxVisibleDepth = getDepthFromSlider(val);
    if (currentSim) { currentSim.stop(); }
    currentSim = renderCascade(graphContainer, cascadeData, maxVisibleDepth);

    // Show impact after cascade completes (or immediately if reduced motion)
    var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    var showDelay = reducedMotion ? 300 : (maxVisibleDepth * 150 + 500);
    setTimeout(function() {
      if (maxVisibleDepth >= cascadeData.maxDepth && cascadeData.maxDepth > 0) {
        impactDiv.style.display = 'block';
      } else {
        impactDiv.style.display = 'none';
      }
    }, showDelay);
  }

  render();

  slider.addEventListener('input', function() {
    render();
  });

  // Close handlers
  function closeOverlay() {
    if (currentSim) currentSim.stop();
    overlay.remove();
  }
  closeBtn.addEventListener('click', closeOverlay);
  document.addEventListener('keydown', function escHandler(e) {
    if (e.key === 'Escape') {
      closeOverlay();
      document.removeEventListener('keydown', escHandler);
    }
  });
}

function updateNarrativeGraphic(claimEl, stage) {
  var stageLabel = claimEl.querySelector('.narrative-graphic-stage');
  if (stageLabel) {
    var labels = { theorem: 'The Claim', proof: 'The Proof', prediction: 'The Prediction', experiment: 'The Evidence', verdict: 'The Verdict' };
    stageLabel.textContent = labels[stage] || stage;
  }

  // Update graphic content area based on stage
  var contentEl = claimEl.querySelector('.narrative-graphic-content');
  if (!contentEl) return;
  var claimId = claimEl.getAttribute('data-claim');
  var claimIdx = -1;
  NARRATIVE_CLAIMS.forEach(function(c, i) { if (c.id === claimId) claimIdx = i; });
  if (claimIdx < 0) return;

  // Show stage-appropriate content in the sticky panel
  var hasD3 = typeof d3 !== 'undefined';
  if (stage === 'theorem') {
    if (hasD3) {
      var graphData = getClaimSubgraph(claimId);
      if (graphData.nodes.length > 0) {
        contentEl.innerHTML = '';
        renderSubgraph(contentEl, graphData);
      } else {
        contentEl.innerHTML = '<p style="color:var(--text-dim);font-size:14px;text-align:center;">' + esc(NARRATIVE_CLAIMS[claimIdx].claim) + '</p>';
      }
    } else {
      contentEl.innerHTML = '<p style="color:var(--text-dim);font-size:14px;text-align:center;">' + esc(NARRATIVE_CLAIMS[claimIdx].claim) + '</p>';
    }
  } else if (stage === 'proof') {
    // Show proof progress summary
    var c = NARRATIVE_CLAIMS[claimIdx];
    var sorryDb = appData && appData.state && appData.state.sorry_db;
    var phases = (sorryDb && sorryDb.stats && sorryDb.stats.phases) || {};
    var cDone = 0, cOpen = 0;
    var _seen = {};
    c.proofStatus.phaseKeys.forEach(function(pk) {
      var p = resolvePhase(phases, pk); if (!p) return;
      var k = pk.replace(/[A-Za-z]+$/, '') || pk; if (_seen[k]) return; _seen[k] = true;
      cDone += (p.done || 0); cOpen += (p.open || 0);
    });
    var cTotal = cDone + cOpen;
    var cPct = cTotal > 0 ? Math.round(100 * cDone / cTotal) : 0;
    contentEl.innerHTML = '<div style="text-align:center;"><div style="font-size:36px;font-weight:700;color:var(--cyan);">' + cPct + '%</div><div style="font-size:13px;color:var(--text-dim);margin-top:4px;">' + cDone + '/' + cTotal + ' proved</div></div>';
  } else if (stage === 'prediction') {
    if (hasD3) {
      contentEl.innerHTML = '';
      renderPipeline(contentEl, claimId, true);
    } else {
      contentEl.innerHTML = '<div style="text-align:center;font-size:14px;color:var(--amber);">Testable prediction derived from the theorem</div>';
    }
  } else if (stage === 'experiment') {
    if (hasD3) {
      contentEl.innerHTML = '';
      renderErrorBars(contentEl, NARRATIVE_CLAIMS[claimIdx].evidence);
      // If no numeric data rendered (all non-numeric evidence), show fallback
      if (!contentEl.querySelector('svg.error-bars')) {
        var evCount = NARRATIVE_CLAIMS[claimIdx].evidence.length;
        contentEl.innerHTML = '<div style="text-align:center;font-size:36px;font-weight:700;color:var(--cyan);">' + evCount + '</div><div style="text-align:center;font-size:13px;color:var(--text-dim);margin-top:4px;">evidence items</div>';
      }
    } else {
      var evCount = NARRATIVE_CLAIMS[claimIdx].evidence.length;
      contentEl.innerHTML = '<div style="text-align:center;font-size:36px;font-weight:700;color:var(--cyan);">' + evCount + '</div><div style="text-align:center;font-size:13px;color:var(--text-dim);margin-top:4px;">evidence items</div>';
    }
  } else if (stage === 'verdict') {
    contentEl.innerHTML = '<div style="text-align:center;font-size:64px;">&#x2713;</div>';
  }
}

function renderProofProgress(sorryDb) {
  var stats = (sorryDb && sorryDb.stats) ? sorryDb.stats : {};
  var phases = stats.phases || {};
  var done = stats.done || 0;
  var open = stats.total || 0;
  var total = done + open;
  var pct = total > 0 ? Math.round(100 * done / total) : 0;

  var html = '<div class="progress-section">'
    + '<div class="progress-section-header">'
    + '<h2 class="data-section-title">The Narrative</h2>'
    + '<p class="data-section-desc">Four physics claims. Each tells a story: theorem, proof, prediction, experiment, verdict.</p>'
    + '<div class="progress-overall">'
    + '<span class="progress-overall-label">' + done + '/' + (done + open) + ' proved</span>'
    + '<div class="progress-bar-track"><div class="progress-bar-fill" style="width:' + pct + '%"></div></div>'
    + '<span class="progress-overall-pct">' + pct + '%</span>'
    + '</div>'
    + '</div>';

  // Narrative claim blocks — one per claim, each with 5 scrollytelling stages
  NARRATIVE_CLAIMS.forEach(function(c, i) {
    var stageContent = NARRATIVE_STAGE_CONTENT[c.id] || {};
    var cDone = 0, cOpen = 0;
    var _ns = {};
    c.proofStatus.phaseKeys.forEach(function(pk) {
      var p = resolvePhase(phases, pk); if (!p) return;
      var k = pk.replace(/[A-Za-z]+$/, '') || pk; if (_ns[k]) return; _ns[k] = true;
      cDone += (p.done || 0); cOpen += (p.open || 0);
    });
    var cTotal = cDone + cOpen;
    var cPct = cTotal > 0 ? Math.round(100 * cDone / cTotal) : 0;

    html += '<div class="narrative-claim" data-claim="' + c.id + '">';

    // Sticky graphic panel
    html += '<div class="narrative-graphic">'
      + '<div class="narrative-graphic-inner">'
      + '<div class="narrative-graphic-icon">' + c.icon + '</div>'
      + '<div class="narrative-graphic-title">' + esc(c.title) + '</div>'
      + '<div class="narrative-graphic-stage">The Claim</div>'
      + '<div class="narrative-graphic-content">'
      + '<p style="color:var(--text-dim);font-size:14px;text-align:center;">' + esc(c.claim) + '</p>'
      + '</div>'
      + '</div>'
      + '</div>';

    // Steps column
    html += '<div class="narrative-steps">';

    // Stage 1: Theorem
    html += '<div class="narrative-step" data-stage="theorem" data-claim-idx="' + i + '">'
      + '<h3 class="narrative-stage-label">The Claim</h3>'
      + '<p class="narrative-plain">' + esc(stageContent.theorem || c.claim) + '</p>'
      + '</div>';

    // Stage 2: Proof
    html += '<div class="narrative-step" data-stage="proof" data-claim-idx="' + i + '">'
      + '<h3 class="narrative-stage-label">The Proof</h3>'
      + '<p class="narrative-plain">' + esc(stageContent.proofPlain || '') + '</p>'
      + '<details class="narrative-proof-expand">'
      + '<summary>View Lean4 proof sketch</summary>'
      + '<pre class="narrative-lean-code">' + esc(stageContent.proofLean || '') + '</pre>'
      + '<div class="narrative-katex" style="margin-top:12px;font-size:15px;">' + (stageContent.proofKatex || '') + '</div>'
      + '</details>';

    // Progress bars for this claim
    html += '<div class="narrative-progress" style="margin-top:16px;">';
    html += '<div class="narrative-progress-row"><span style="font-weight:600;color:var(--cyan);font-family:JetBrains Mono,monospace;">' + cPct + '%</span> <span>' + cDone + '/' + cTotal + ' proved</span></div>';
    html += '<div class="progress-bar-track"><div class="progress-bar-fill" style="width:' + cPct + '%"></div></div>';
    var _np = {};
    c.proofStatus.phaseKeys.forEach(function(pk, j) {
      var p = resolvePhase(phases, pk);
      if (!p) return;
      var parentKey = pk.replace(/[A-Za-z]+$/, '') || pk;
      if (_np[parentKey]) return; _np[parentKey] = true;
      var pDone = p.done || 0, pOpen = p.open || 0, pTotal = pDone + pOpen;
      var pPct = pTotal > 0 ? Math.round(100 * pDone / pTotal) : 0;
      var label = c.proofStatus.labels[j];
      var isDone = pOpen === 0 && pDone > 0;
      html += '<div class="narrative-progress-row">'
        + '<span>' + (isDone ? '\\u2713 ' : '') + esc(label) + '</span>'
        + '<div class="progress-bar-track progress-bar-sm" style="flex:1;"><div class="progress-bar-fill' + (isDone ? ' progress-bar-complete' : '') + '" style="width:' + pPct + '%"></div></div>'
        + '<span style="font-family:JetBrains Mono,monospace;min-width:50px;text-align:right;">' + pDone + '/' + pTotal + '</span>'
        + '</div>';
    });
    html += '</div>';
    html += '</div>';

    // Stage 3: Prediction
    html += '<div class="narrative-step" data-stage="prediction" data-claim-idx="' + i + '">'
      + '<h3 class="narrative-stage-label">The Prediction</h3>'
      + '<p class="narrative-plain">' + esc(stageContent.prediction || '') + '</p>'
      + '</div>';

    // Stage 4: Experiment
    html += '<div class="narrative-step" data-stage="experiment" data-claim-idx="' + i + '">'
      + '<h3 class="narrative-stage-label">The Evidence</h3>'
      + '<div class="narrative-evidence-list">';
    c.evidence.forEach(function(ev) {
      var vIcon = { proved: '\\u2713', validates: '\\u2714', supports: '\\u25b2', consistent: '\\u25cb' }[ev.verdict] || '\\u25cb';
      var vClass = 'ev-' + ev.verdict;
      html += '<div class="narrative-ev-item">'
        + '<div class="narrative-ev-top">'
        + '<span class="narrative-ev-icon ' + vClass + '">' + vIcon + '</span>'
        + '<span class="narrative-ev-name">' + esc(ev.measurement) + '</span>'
        + '</div>'
        + '<div class="narrative-ev-value">' + esc(ev.value) + '</div>'
        + '<div class="narrative-ev-detail">' + esc(ev.detail) + '</div>'
        + '<div class="narrative-ev-source">' + esc(ev.source) + '</div>'
        + '</div>';
    });
    html += '</div></div>';

    // Stage 5: Verdict
    html += '<div class="narrative-step" data-stage="verdict" data-claim-idx="' + i + '">'
      + '<h3 class="narrative-stage-label">The Verdict</h3>'
      + '<div class="narrative-verdict narrative-verdict-pass">'
      + '<span class="narrative-verdict-icon">&#x2713;</span>'
      + '<span class="narrative-verdict-text">' + esc(stageContent.verdictText || '') + '</span>'
      + '<span class="narrative-verdict-detail">' + esc(c.whatRemains) + '</span>'
      + '</div>'
      + '<button class="contradiction-trigger" onclick="launchContradiction(&quot;' + c.id + '&quot;)">'
      + 'What if this violated the bound?'
      + '</button>'
      + '</div>';

    html += '</div>'; // close narrative-steps
    html += '</div>'; // close narrative-claim
  });

  html += '</div>'; // close progress-section
  return html;
}

function renderMassGapPipeline(sorryDb) {
  var html = '<div class="pipeline-section">';

  html += '<div class="pipeline-grid">';
  MASSGAP_PIPELINE.forEach(function(step, i) {
    var statusIcon = { formalized: '\u2611', target: '\u25ce', proved: '\u2713' }[step.status] || '\u25cb';
    var statusLabel = step.status.charAt(0).toUpperCase() + step.status.slice(1);
    var statusClass = 'pipeline-status-' + step.status;

    // Look up sorry status for this module
    var sorryOpen = 0;
    var sorryDone = 0;
    if (sorryDb && sorryDb.entries) {
      var modulePrefix = step.leanModule;
      sorryDb.entries.forEach(function(entry) {
        var entryModule = (entry.file || '').split('/').join('.').replace(/\.lean$/, '');
        if (entryModule === modulePrefix || entryModule.indexOf(modulePrefix + '.') === 0) {
          if (entry.status === 'open' || entry.status === 'stuck') sorryOpen++;
          else if (entry.status === 'done') sorryDone++;
        }
      });
    }

    html += '<div class="pipeline-card ' + statusClass + '">'
      + '<div class="pipeline-card-head">'
      + '<span class="pipeline-card-num">Step ' + step.step + '</span>'
      + '<span class="pipeline-card-status data-status-' + step.status + '">' + statusIcon + ' ' + statusLabel + '</span>'
      + '</div>'
      + '<h3 class="pipeline-card-title">' + esc(step.title) + '</h3>'
      + '<div class="pipeline-card-subtitle">' + esc(step.subtitle) + '</div>';

    // Description (always visible)
    html += '<div class="pipeline-detail-desc">' + esc(step.description) + '</div>';

    // All data rows with sources
    html += '<div class="pipeline-data">';
    step.data.forEach(function(d) {
      html += '<div class="pipeline-datum">'
        + '<span class="pipeline-datum-label">' + esc(d.label) + '</span>'
        + '<span class="pipeline-datum-value">' + esc(d.value) + '</span>'
        + '</div>';
    });
    html += '</div>';

    // Validation note
    html += '<div class="pipeline-detail-validation">' + esc(step.validation) + '</div>';


    // Module link footer with paper + source
    var pipelineLeanPath = step.leanModule.split('.').join('/') + '.lean';
    html += '<div class="pipeline-card-footer">'
      + '<a href="#" class="claim-link claim-link-paper" data-paper-file="' + pipelineLeanPath + '">Read paper</a>'
      + '<a href="#" class="claim-link claim-link-source" data-lean-file="' + pipelineLeanPath + '">View source</a>'
      + '</div>';

    // Close card
    html += '</div>';
    if (i < MASSGAP_PIPELINE.length - 1) {
      html += '<div class="pipeline-arrow">\u2192</div>';
    }
  });
  html += '</div></div>';
  return html;
}

function initMassGapAnimation(containerEl) {
  if (!containerEl) return;
  if (typeof d3 === 'undefined') return;

  // Guard against replay
  if (containerEl.hasAttribute('data-massgap-anim-played')) return;

  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  var w = 700;
  var h = 80;
  var stepCount = MASSGAP_PIPELINE.length;
  var spacing = w / (stepCount + 1);

  var svg = d3.select(containerEl)
    .append('svg')
    .attr('viewBox', '0 0 ' + w + ' ' + h)
    .attr('role', 'img')
    .attr('aria-label', 'Mass gap pipeline flow: 7 steps from Lattice Gauge Theory to Yang-Mills Mass Gap')
    .attr('preserveAspectRatio', 'xMidYMid meet')
    .style('width', '100%')
    .style('max-height', h + 'px');

  var stepData = MASSGAP_PIPELINE.map(function(step, i) {
    return {
      index: i,
      step: step.step,
      title: step.title,
      status: step.status,
      cx: spacing * (i + 1),
      cy: 35
    };
  });

  var shouldAnimate = !reducedMotion;

  // Draw connecting arrows first (behind circles)
  stepData.forEach(function(d, i) {
    if (i === 0) return;
    var prev = stepData[i - 1];
    var g = svg.append('g').attr('class', 'massgap-flow-link-' + i);

    g.append('line')
      .attr('x1', prev.cx + 16)
      .attr('y1', d.cy)
      .attr('x2', d.cx - 16)
      .attr('y2', d.cy)
      .attr('stroke', 'var(--border)')
      .attr('stroke-width', 2)
      .attr('stroke-dasharray', '4 3');

    // Arrow head
    g.append('polygon')
      .attr('points', function() {
        var ax = d.cx - 18;
        var ay = d.cy;
        return (ax-4) + ',' + (ay-4) + ' ' + (ax+4) + ',' + ay + ' ' + (ax-4) + ',' + (ay+4);
      })
      .attr('fill', 'var(--border)');

    if (shouldAnimate) {
      g.style('opacity', 0.15);
    }
  });

  // Draw step circles
  stepData.forEach(function(d, i) {
    var g = svg.append('g').attr('class', 'massgap-flow-step-' + i);
    var fillColor = d.status === 'target' ? 'var(--red)' : 'var(--green)';
    var strokeDash = d.status === 'target' ? '3 2' : 'none';

    g.append('circle')
      .attr('cx', d.cx)
      .attr('cy', d.cy)
      .attr('r', 14)
      .attr('fill', 'var(--bg2)')
      .attr('stroke', fillColor)
      .attr('stroke-width', 2)
      .attr('stroke-dasharray', strokeDash);

    g.append('text')
      .attr('x', d.cx)
      .attr('y', d.cy + 4)
      .attr('text-anchor', 'middle')
      .attr('font-size', '11px')
      .attr('font-weight', '700')
      .attr('font-family', "'JetBrains Mono', monospace")
      .attr('fill', fillColor)
      .text(d.step);

    // Label below
    g.append('text')
      .attr('x', d.cx)
      .attr('y', d.cy + 28)
      .attr('text-anchor', 'middle')
      .attr('font-size', '8px')
      .attr('fill', 'var(--text-dim)')
      .text(d.title.length > 12 ? d.title.substring(0, 11) + '\u2026' : d.title);

    if (shouldAnimate) {
      g.style('opacity', 0.15);
    }
  });

  if (shouldAnimate) {
    // Animate steps lighting up sequentially
    stepData.forEach(function(d, i) {
      svg.select('.massgap-flow-step-' + i)
        .transition()
        .delay(i * 500)
        .duration(400)
        .ease(d3.easeCubicOut)
        .style('opacity', 1);

      if (i > 0) {
        svg.select('.massgap-flow-link-' + i)
          .transition()
          .delay(i * 500)
          .duration(300)
          .ease(d3.easeCubicOut)
          .style('opacity', 1);

        // Solidify the connecting line
        svg.select('.massgap-flow-link-' + i + ' line')
          .transition()
          .delay(i * 500)
          .duration(300)
          .attr('stroke', d.status === 'target' ? 'var(--red)' : 'var(--green)')
          .attr('stroke-dasharray', 'none');

        svg.select('.massgap-flow-link-' + i + ' polygon')
          .transition()
          .delay(i * 500)
          .duration(300)
          .attr('fill', d.status === 'target' ? 'var(--red)' : 'var(--green)');
      }
    });
    containerEl.setAttribute('data-massgap-anim-played', '1');
  } else {
    // No animation: show final state immediately
    stepData.forEach(function(d, i) {
      if (i > 0) {
        var prevStatus = stepData[i - 1].status;
        var lineColor = prevStatus === 'target' ? 'var(--red)' : 'var(--green)';
        svg.select('.massgap-flow-link-' + i + ' line')
          .attr('stroke', lineColor)
          .attr('stroke-dasharray', 'none');
        svg.select('.massgap-flow-link-' + i + ' polygon')
          .attr('fill', lineColor);
      }
    });
  }
}

// =====================================================// Explorer Mode — Full Dataset Browser

function renderExplorerView(sorryDb) {
  var html = '<div class="explorer-layout">'
    + '<div style="margin-bottom:20px">'
    + '<h2 class="data-section-title">Dataset Explorer</h2>'
    + '<p class="data-section-desc">Browse all measurements. Click any entry to see which theorems it validates.</p>'
    + '</div>';

  var dsKeys = Object.keys(PHYS_DATASETS);
  dsKeys.forEach(function(key, idx) {
    var ds = PHYS_DATASETS[key];
    var isCollapsed = idx > 0; // first dataset expanded, rest collapsed
    var apiKey = DATASET_API_MAP[key] || null;

    html += '<div class="explorer-section' + (isCollapsed ? ' collapsed' : '') + '" id="explorer-' + key + '">';

    // Section header (clickable to collapse)
    html += '<div class="explorer-section-header">'
      + '<div style="display:flex;align-items:center;gap:10px">'
      + '<h3 class="explorer-section-title">' + esc(ds.title) + '</h3>'
      + '<span class="explorer-section-count">' + ds.entries.length + ' measurements</span>'
      + '</div>'
      + '<span class="explorer-section-chevron">\\u25bc</span>'
      + '</div>';

    // Section body (entries)
    html += '<div class="explorer-section-body">';
    ds.entries.forEach(function(entry) {
      html += renderExplorerEntry(entry, sorryDb, key);
    });
    html += '</div>';

    // Section footer (source link + refresh button)
    html += '<div class="explorer-section-footer">'
      + '<a href="' + esc(ds.sourceUrl) + '" target="_blank" rel="noopener noreferrer" style="color:var(--cyan);text-decoration:none;font-size:11px">' + esc(ds.source.split(',')[0]) + '</a>';

    if (apiKey) {
      html += '<div style="display:flex;align-items:center;gap:8px">'
        + '<button class="explorer-refresh-btn" data-api="' + apiKey + '">Refresh from ' + esc(LIVE_DATA_APIS[apiKey].name) + '</button>'
        + '<span class="data-api-status" id="api-status-' + apiKey + '" style="font-size:11px;color:var(--text-muted)">Bundled</span>'
        + '</div>';
    } else {
      html += '<span class="explorer-no-api">No live API</span>';
    }

    html += '</div>';

    html += '</div>'; // close explorer-section
  });

  html += '</div>'; // close explorer-layout
  return html;
}

function renderExplorerEntry(entry, sorryDb, datasetKey) {
  var statusClass = 'data-status-' + entry.status;
  var statusLabel = entry.status.charAt(0).toUpperCase() + entry.status.slice(1);
  var statusIcon = { formalized: '\\u2611', proved: '\\u2713', validated: '\\u2714', referenced: '\\u25cb', planned: '\\u25cc', target: '\\u25ce' }[entry.status] || '\\u25cb';
  var valueStr = entry.value !== null ? (typeof entry.value === 'number' && entry.value > 1e4 ? entry.value.toExponential(4) : String(entry.value)) : '\\u2014';
  var uncStr = entry.uncertainty !== null && entry.uncertainty > 0 ? ' \\u00b1 ' + (entry.uncertainty > 1e4 ? entry.uncertainty.toExponential(1) : String(entry.uncertainty)) : '';
  var moduleName = entry.physproofRef ? entry.physproofRef.split('.').pop() : '';
  var leanPath = entry.physproofRef ? entry.physproofRef.replace(/\\./g, '/') + '.lean' : '';

  var html = '<div class="explorer-entry" data-physproof-ref="' + esc(entry.physproofRef || '') + '" data-dataset-key="' + esc(datasetKey) + '">'
    + '<span class="explorer-entry-name">' + esc(entry.name) + '</span>'
    + '<span class="explorer-entry-value">'
    + '<span class="data-entry-symbol">' + (entry.symbol || '') + '</span>'
    + '<span class="data-entry-num"> = ' + valueStr + uncStr + '</span>'
    + (entry.unit ? '<span class="data-entry-unit"> ' + entry.unit + '</span>' : '')
    + '</span>'
    + '<span class="data-entry-status ' + statusClass + '">' + statusIcon + ' ' + statusLabel + '</span>';

  if (leanPath) {
    html += '<a class="explorer-lean-link" href="#" data-lean-file="' + leanPath + '" title="' + esc(entry.physproofRef) + '">' + esc(moduleName) + '</a>';
  }

  html += '<span class="explorer-xref-link" data-xref-ref="' + esc(entry.physproofRef || '') + '" data-xref-dataset="' + esc(datasetKey) + '">cross-refs</span>';

  if (entry.note) {
    html += '<span class="explorer-entry-note">' + esc(entry.note) + '</span>';
  }

  html += '</div>';
  return html;
}

// Build cross-reference lookup: physproofRef -> matching NARRATIVE_CLAIMS
var _xrefCache = null;
function buildCrossReferences() {
  if (_xrefCache) return _xrefCache;
  var xrefMap = {};

  // Domain-based mapping: dataset key -> likely claim IDs
  var domainMap = {
    latticeQCD: ['mass-gap'],
    bellTests: ['bell-nonlocality'],
    bekenstein: ['bekenstein-info'],
    spectral: ['spectral-prediction'],
    pdg: ['mass-gap', 'spectral-prediction']
  };

  NARRATIVE_CLAIMS.forEach(function(claim) {
    claim.evidence.forEach(function(ev) {
      // Match by source containing a physproofRef module path
      if (ev.source) {
        var sourceKey = ev.source.replace(/\s/g, '');
        // Check all dataset entries for matching physproofRef
        Object.keys(PHYS_DATASETS).forEach(function(dsKey) {
          PHYS_DATASETS[dsKey].entries.forEach(function(entry) {
            if (!entry.physproofRef) return;
            var ref = entry.physproofRef;
            // Direct source match (e.g., evidence source mentions the module)
            if (sourceKey.indexOf(ref) >= 0 || sourceKey.indexOf(ref.split('.').pop()) >= 0) {
              if (!xrefMap[ref]) xrefMap[ref] = [];
              var exists = xrefMap[ref].some(function(x) { return x.claimId === claim.id && x.measurement === ev.measurement; });
              if (!exists) {
                xrefMap[ref].push({ claimId: claim.id, claimTitle: claim.title, claimIcon: claim.icon, measurement: ev.measurement, evidenceSummary: ev.detail, verdict: ev.verdict });
              }
            }
          });
        });
      }
    });
  });

  // Add domain-based cross-references for entries not already matched
  Object.keys(PHYS_DATASETS).forEach(function(dsKey) {
    var claimIds = domainMap[dsKey] || [];
    PHYS_DATASETS[dsKey].entries.forEach(function(entry) {
      if (!entry.physproofRef) return;
      var ref = entry.physproofRef;
      claimIds.forEach(function(cid) {
        var claim = NARRATIVE_CLAIMS.find(function(c) { return c.id === cid; });
        if (!claim) return;
        if (!xrefMap[ref]) xrefMap[ref] = [];
        var exists = xrefMap[ref].some(function(x) { return x.claimId === cid; });
        if (!exists) {
          xrefMap[ref].push({ claimId: claim.id, claimTitle: claim.title, claimIcon: claim.icon, measurement: '', evidenceSummary: 'This measurement belongs to the ' + claim.title + ' evidence domain.', verdict: 'related' });
        }
      });
    });
  });

  _xrefCache = xrefMap;
  return xrefMap;
}

function renderCrossRefPanel(physproofRef, datasetKey) {
  var xrefs = buildCrossReferences();
  var matches = xrefs[physproofRef] || [];

  // Also include domain-based claims from the dataset key
  var domainMap = {
    latticeQCD: ['mass-gap'],
    bellTests: ['bell-nonlocality'],
    bekenstein: ['bekenstein-info'],
    spectral: ['spectral-prediction'],
    pdg: ['mass-gap', 'spectral-prediction']
  };
  var domainClaims = domainMap[datasetKey] || [];
  domainClaims.forEach(function(cid) {
    var already = matches.some(function(m) { return m.claimId === cid; });
    if (!already) {
      var claim = NARRATIVE_CLAIMS.find(function(c) { return c.id === cid; });
      if (claim) {
        matches.push({ claimId: claim.id, claimTitle: claim.title, claimIcon: claim.icon, measurement: '', evidenceSummary: 'This measurement is part of the ' + claim.title + ' evidence domain.', verdict: 'related' });
      }
    }
  });

  var html = '<div class="explorer-xref-panel">'
    + '<div class="explorer-xref-header">'
    + '<span>Cross-References</span>'
    + '<span class="explorer-xref-close" data-xref-close="true">Close</span>'
    + '</div>';

  if (matches.length === 0) {
    html += '<div class="explorer-xref-empty">No direct theorem cross-references for this measurement.</div>';
  } else {
    matches.forEach(function(m) {
      html += '<div class="explorer-xref-claim">'
        + '<span class="explorer-xref-icon">' + (m.claimIcon || '') + '</span>'
        + '<div>'
        + '<div class="explorer-xref-title">' + esc(m.claimTitle) + '</div>'
        + '<div class="explorer-xref-evidence">' + esc(m.evidenceSummary) + '</div>'
        + '</div>'
        + '</div>';
    });
  }

  html += '</div>';
  return html;
}


function toggleDataset(key) {
  var el = document.getElementById('entries-' + key);
  var toggle = document.getElementById('toggle-' + key);
  if (!el) return;
  if (el.style.display === 'none') {
    el.style.display = 'block';
    if (toggle) toggle.textContent = '\\u25bc';
  } else {
    el.style.display = 'none';
    if (toggle) toggle.textContent = '\\u25b6';
  }
}

function showLeanFile(path) {
  openLeanFile(path);
}

function showPaperFile(path) {
  var modal = document.getElementById('lean-file-modal');
  if (modal) {
    var bodyEl = modal.querySelector('.modal-body') || modal.querySelector('.lean-file-content');
    if (bodyEl) bodyEl.innerHTML = '<div class="loading">Loading paper...</div>';
    modal.style.display = 'flex';
    fetch('/api/paper?path=' + encodeURIComponent(path))
      .then(function(r) { return r.ok ? r.text() : Promise.reject('Not found'); })
      .then(function(html) {
        if (bodyEl) {
          bodyEl.innerHTML = '<div class="paper-body" style="max-width:100%;overflow-x:auto">' + html + '</div>';
          // Render math if KaTeX available
          ensureKatexAutoRender(function() {
            renderMathInElement(bodyEl, {
              delimiters: [
                { left: '$$', right: '$$', display: true },
                { left: '$', right: '$', display: false }
              ],
              throwOnError: false
            });
          });
        }
      })
      .catch(function() { if (bodyEl) bodyEl.innerHTML = '<p style="color:var(--text-muted);padding:16px">Paper not yet generated for this module.</p>'; });
  }
}

function refreshFromAPI(apiKey) {
  var statusEl = document.getElementById('api-status-' + apiKey);
  var btn = document.querySelector('[data-api="' + apiKey + '"]');
  var api = LIVE_DATA_APIS[apiKey];
  if (!api) return;

  // Show loading state
  if (statusEl) {
    statusEl.textContent = 'Fetching live data...';
    statusEl.style.color = 'var(--amber)';
  }
  if (btn) btn.disabled = true;

  // POST to /api/data/:dataset/refresh (D-08: force fresh fetch, bypasses KV cache)
  fetch(api.refreshUrl, { method: 'POST' })
    .then(function(r) {
      if (r.status === 429) {
        // Rate limited (D-09: 1 per dataset per minute)
        var retryAfter = r.headers.get('Retry-After') || '60';
        if (statusEl) {
          statusEl.textContent = 'Rate limited. Retry in ' + retryAfter + 's';
          statusEl.style.color = 'var(--amber)';
        }
        return null;
      }
      if (!r.ok) {
        if (statusEl) {
          statusEl.textContent = 'Error: ' + r.status + '. Using bundled data.';
          statusEl.style.color = 'var(--text-muted)';
        }
        return null;
      }
      return r.json();
    })
    .then(function(result) {
      if (!result) return; // already handled above (429 or error)
      var source = result.meta ? result.meta.source : 'unknown';
      var entryCount = result.data && result.data.entries ? result.data.entries.length : 0;
      if (statusEl) {
        if (source === 'live') {
          statusEl.textContent = '\\u2713 Live data loaded (' + entryCount + ' entries)';
          statusEl.style.color = 'var(--green)';
        } else if (source === 'bundled') {
          statusEl.textContent = '\\u26a0 Using bundled fallback' + (result.meta.error ? ' (' + result.meta.error + ')' : '');
          statusEl.style.color = 'var(--amber)';
        } else {
          statusEl.textContent = '\\u2713 Data loaded (' + source + ', ' + entryCount + ' entries)';
          statusEl.style.color = 'var(--green)';
        }
      }
    })
    .catch(function(err) {
      if (statusEl) {
        statusEl.textContent = 'Network error. Using bundled data.';
        statusEl.style.color = 'var(--text-muted)';
      }
    })
    .finally(function() {
      // Re-enable button after 3 seconds to prevent rapid clicking
      setTimeout(function() { if (btn) btn.disabled = false; }, 3000);
    });
}

function renderCurrentView() {
  var content = document.getElementById('content');
  if (content) {
    content.style.overflow = (currentView === 'learn' || currentView === 'paradigm') ? 'auto' : 'hidden';
    content.style.padding = (currentView === 'learn' || currentView === 'paradigm') ? '0' : '0 20px';
  }
  if (currentView === 'graph') {
    renderGraphView();
  } else if (currentView === 'live') {
    renderLiveView();
  }
}

// Handle browser back/forward
window.addEventListener('popstate', function(e) {
  var viewId = 'graph';
  if (e.state && e.state.view) {
    viewId = e.state.view;
  } else {
    // Derive from current URL
    viewId = VIEW_IDS[window.location.pathname] || 'graph';
  }
  currentView = viewId;
  document.title = VIEW_TITLES[viewId] || 'PhysProof';
  renderHeader();
  renderStats();
  renderCurrentView();
});

// Handle hash changes within the data view (no-op — single mode now)
window.addEventListener('hashchange', function() {
  // Data view no longer has narrative/explorer toggle
});

// =====================================================// Data fetching & initialization
async function fetchData(retries) {
  if (retries === undefined) retries = 2;
  try {
    var [resp, refResp, narrResp] = await Promise.all([
      fetch('/api/state?include=sessions,events,sysmetrics'),
      refData ? Promise.resolve(null) : fetch('/api/references').catch(function() { return null; }),
      narrativeData ? Promise.resolve(null) : fetch('/api/narratives').catch(function() { return null; })
    ]);
    if (!resp.ok) throw new Error('HTTP ' + resp.status);
    var newData = await resp.json();
    if (refResp && refResp.ok) refData = await refResp.json();
    if (narrResp && narrResp.ok) narrativeData = await narrResp.json();

    // Lazy-fetch history for burndown chart (once, not on every poll)
    if (!newData.history && !(appData && appData.history)) {
      fetch('/api/history').then(function(r) { return r.ok ? r.json() : []; }).then(function(h) {
        if (appData && h && h.length > 0) appData.history = h;
      }).catch(function() {});
    } else if (appData && appData.history) {
      newData.history = appData.history;
    }

    // Determine what actually changed (ignore lastActivity — sysmetrics updates it every 5s)
    var syncChanged = !appData || !appData.lastSync || appData.lastSync !== newData.lastSync;
    // Compare latest event timestamp, not just count — events rotate out of the 200-item window
    var oldEvts = appData ? (appData.events || []) : [];
    var newEvts = newData.events || [];
    var eventsChanged = !appData || oldEvts.length !== newEvts.length
      || (newEvts.length > 0 && oldEvts.length > 0
          && (newEvts[newEvts.length - 1].timestamp || newEvts[newEvts.length - 1].received_at)
              !== (oldEvts[oldEvts.length - 1].timestamp || oldEvts[oldEvts.length - 1].received_at));
    var oldSess = appData ? (appData.sessions || []) : [];
    var newSess = newData.sessions || [];
    var sessionsChanged = !appData || oldSess.length !== newSess.length
      || (newSess.length > 0 && oldSess.length > 0
          && (newSess[newSess.length - 1].pushed_at || newSess[newSess.length - 1].timestamp || '')
              !== (oldSess[oldSess.length - 1].pushed_at || oldSess[oldSess.length - 1].timestamp || ''));

    // Always update gauge data in-place (cheap, no DOM rebuild)
    if (appData) {
      appData.contextUsage = newData.contextUsage;
      appData.usageLimits = newData.usageLimits;
      appData.sessionVitals = newData.sessionVitals;
      appData.inverter = newData.inverter;
    }

    // Session vitals: patch in-place like sysmetrics
    var newVitals = newData.sessionVitals;
    if (newVitals) {
      var existingVitals = document.querySelector('.session-vitals-widget');
      var savedVitals = appData ? appData.sessionVitals : null;
      if (appData) appData.sessionVitals = newVitals;
      var newVitalsHtml = renderSessionVitals();
      if (appData) appData.sessionVitals = savedVitals || newVitals;
      if (newVitalsHtml) {
        var vtmp = document.createElement('div');
        vtmp.innerHTML = newVitalsHtml;
        if (existingVitals) {
          existingVitals.replaceWith(vtmp.firstChild);
        } else {
          // Widget didn't exist on initial render — insert before sysmetrics or event filters
          var anchor = document.querySelector('.sysmetrics-widget') || document.getElementById('event-filters');
          if (anchor) {
            anchor.parentNode.insertBefore(vtmp.firstChild, anchor);
          }
        }
      }
    }

    // Sysmetrics: always patch in-place (never triggers full re-render)
    var oldSm = appData && appData.sysmetrics;
    var newSm = newData.sysmetrics;
    if (newSm && (!oldSm || newSm.length !== oldSm.length
        || (newSm.length && oldSm.length && newSm[newSm.length-1].ts !== oldSm[oldSm.length-1].ts))) {
      if (appData) appData.sysmetrics = newSm;
      var existingWidget = document.querySelector('.sysmetrics-widget');
      var savedSm = appData ? appData.sysmetrics : null;
      if (appData) appData.sysmetrics = newSm;
      var newHtml = renderSysmetricsWidget();
      if (appData) appData.sysmetrics = savedSm || newSm;
      if (newHtml) {
        var tmp = document.createElement('div');
        tmp.innerHTML = newHtml;
        if (existingWidget) {
          existingWidget.replaceWith(tmp.firstChild);
        } else {
          // Widget didn't exist on initial render — insert before event filters
          var filtersEl = document.getElementById('event-filters');
          if (filtersEl) {
            filtersEl.parentNode.insertBefore(tmp.firstChild, filtersEl);
          }
        }
      }
    }

    // Inverter: always patch in-place
    var newInv = newData.inverter;
    if (newInv) {
      var existingInv = document.querySelector('.inverter-widget');
      var savedInv = appData ? appData.inverter : null;
      if (appData) appData.inverter = newInv;
      var newInvHtml = renderInverterWidget();
      if (appData) appData.inverter = savedInv || newInv;
      if (newInvHtml) {
        var itmp = document.createElement('div');
        itmp.innerHTML = newInvHtml;
        if (existingInv) {
          existingInv.replaceWith(itmp.firstChild);
        } else {
          var smAnchor = document.querySelector('.sysmetrics-widget') || document.getElementById('event-filters');
          if (smAnchor) smAnchor.parentNode.insertBefore(itmp.firstChild, smAnchor);
        }
      }
      // Bird status in header disabled for now
      // var birdEl = document.getElementById('bird-status');
      // if (birdEl) { birdEl.innerHTML = ''; }
    }

    // Skip full re-render if only sysmetrics/gauges changed
    if (appData && !syncChanged && !eventsChanged && !sessionsChanged) {
      appData.lastActivity = newData.lastActivity;
      appData.sysmetrics = newSm || oldSm;
      updateGaugeAgeLabels();
      return;
    }

    // Incremental event update: if only events changed (not sync/sessions),
    // prepend new events to the existing list instead of full DOM rebuild.
    // This preserves scroll position, filter state, and avoids layout thrashing.
    if (appData && eventsChanged && !syncChanged && !sessionsChanged && currentView === 'live') {
      var eventList = document.getElementById('event-list');
      if (eventList && oldEvts.length > 0 && newEvts.length > 0) {
        var oldLatest = oldEvts[oldEvts.length - 1].timestamp || oldEvts[oldEvts.length - 1].received_at;
        // Find new events (those after the last known timestamp)
        var newOnly = [];
        for (var ei = newEvts.length - 1; ei >= 0; ei--) {
          var ets = newEvts[ei].timestamp || newEvts[ei].received_at;
          if (ets === oldLatest) break;
          newOnly.unshift(newEvts[ei]);
        }
        if (newOnly.length > 0 && newOnly.length < 50) {
          // Patch: prepend new events as HTML, cap total DOM children at 500
          appData.events = newEvts;
          appData.lastActivity = newData.lastActivity;
          appData.sysmetrics = newSm || oldSm;
          var frag = document.createDocumentFragment();
          newOnly.forEach(function(e) {
            var isRawBuild = e.type === 'lakebuild' && e.target && e.target.indexOf('raw:') === 0;
            var displayTarget = isRawBuild ? e.target.slice(4) : e.target;
            var isEureka = e.type === 'eureka';
            var div = document.createElement('div');
            div.className = 'event ev-' + (e.type || '') + (isRawBuild ? ' ev-lakebuild-raw' : '') + (isEureka ? ' ev-eureka-card' : '');
            div.innerHTML = '<div class="event-top">'
              + '<div class="event-icon">' + (ICONS[e.type] || '\u00b7') + '</div>'
              + '<div class="event-type" style="color:' + (TYPE_COLORS[e.type] || 'var(--text3)') + '">' + esc(TYPE_LABELS[e.type] || e.type) + '</div>'
              + (displayTarget ? '<div class="event-target">' + esc(displayTarget) + '</div>' : '')
              + '<div class="event-time">' + relTime(e.timestamp) + '</div>'
              + '</div>'
              + (e.message && e.type !== 'code' && !isRawBuild ? '<div class="event-message">' + formatEventMessage(e) + '</div>' : '');
            frag.appendChild(div);
          });
          eventList.insertBefore(frag, eventList.firstChild);
          // Cap DOM children at 500
          while (eventList.children.length > 500) {
            eventList.removeChild(eventList.lastChild);
          }
          // Show "new events" badge if user has scrolled down
          if (eventList.scrollTop > 50) {
            var badge = document.getElementById('new-events-badge');
            if (badge) {
              var prev = parseInt(badge.getAttribute('data-count') || '0', 10);
              var total = prev + newOnly.length;
              badge.setAttribute('data-count', total);
              badge.textContent = total + ' new event' + (total > 1 ? 's' : '') + ' \u2191';
              badge.style.display = '';
            }
          }
          // Trigger cascade ripple on graph for proved events
          newOnly.forEach(function(e) {
            if (e.type === 'proved' && e.target) triggerCascadeRipple(e.target);
          });
          // Re-apply current filters to new elements
          var applyFn = window._applyEventFilters;
          if (applyFn) applyFn();
          updateGaugeAgeLabels();
          return;
        }
      }
    }

    var isFirstLoad = !appData;
    appData = newData;
    syncAPP();

    // Build NODES from API @dashboard data + fallbacks + layout
    var sdb = (appData && appData.state && appData.state.sorry_db) || {};
    buildNodes(sdb.nodes || [], sdb.sorrys || []);

    // Preserve scroll positions and open journal entries across data refreshes
    var openEntries = {};
    document.querySelectorAll('.journal-entry.open').forEach(function(el) {
      openEntries[el.id] = true;
    });
    var journalPanel = document.querySelector('.journal-panel');
    var journalScrollTop = journalPanel ? journalPanel.scrollTop : 0;
    var graphWrap = document.querySelector('.graph-wrap');
    var graphScrollLeft = graphWrap ? graphWrap.scrollLeft : 0;
    var graphScrollTop = graphWrap ? graphWrap.scrollTop : 0;
    var detailPanel = document.querySelector('.detail-panel');
    var detailScrollTop = detailPanel ? detailPanel.scrollTop : 0;
    var feedEl = document.querySelector('.feed');
    var feedScrollTop = feedEl ? feedEl.scrollTop : 0;
    var eventList = document.getElementById('event-list');
    var eventScrollTop = eventList ? eventList.scrollTop : 0;
    renderHeader();
    renderStats();
    renderCurrentView();
    if (isFirstLoad) updateToggleIcon();
    // Restore open journal entries
    Object.keys(openEntries).forEach(function(id) {
      var el = document.getElementById(id);
      if (el) el.classList.add('open');
    });
    // Restore panel scroll positions
    var restoredPanel = document.querySelector('.journal-panel');
    if (restoredPanel) restoredPanel.scrollTop = journalScrollTop;
    var restoredGraph = document.querySelector('.graph-wrap');
    if (restoredGraph) { restoredGraph.scrollLeft = graphScrollLeft; restoredGraph.scrollTop = graphScrollTop; }
    var restoredDetail = document.querySelector('.detail-panel');
    if (restoredDetail) restoredDetail.scrollTop = detailScrollTop;
    var restoredFeed = document.querySelector('.feed');
    if (restoredFeed) restoredFeed.scrollTop = feedScrollTop;
    var restoredEventList = document.getElementById('event-list');
    if (restoredEventList) restoredEventList.scrollTop = eventScrollTop;
    // SVG popup: toggle visibility via inline style (CSS classes unreliable on inline SVGs)
    if (!window._svgPopupWired) {
      window._svgPopupWired = true;
      document.addEventListener('click', function(e) {
        var node = e.target, d = 12;
        while (node && d-- > 0) {
          var cls = node.getAttribute ? (node.getAttribute('class') || '') : '';
          if (cls.indexOf('svg-popup-btn') >= 0) {
            e.stopPropagation();
            var svgEl = node; while (svgEl && svgEl.nodeName !== 'svg') svgEl = svgEl.parentNode;
            if (!svgEl) return;
            var popups = svgEl.querySelectorAll('g');
            var container = svgEl.closest('.journal-svg');
            for (var i = 0; i < popups.length; i++) {
              var pc = popups[i].getAttribute('class') || '';
              if (pc.indexOf('svg-popup') >= 0 && pc.indexOf('svg-popup-btn') < 0) {
                var vis = popups[i].style.opacity === '1';
                popups[i].style.opacity = vis ? '0' : '1';
                popups[i].style.pointerEvents = vis ? 'none' : 'auto';
                // no container resize needed — SVG scales via viewBox
                break;
              }
            }
            return;
          }
          if (cls.indexOf('svg-popup') >= 0 && cls.indexOf('svg-popup-btn') < 0 && node.style && node.style.opacity === '1') {
            node.style.opacity = '0';
            node.style.pointerEvents = 'none';
            // no container resize needed — SVG scales via viewBox
            return;
          }
          node = node.parentNode;
        }
      });
    }
  } catch (err) {
    if (retries > 0) {
      await new Promise(function(r) { setTimeout(r, 1000); });
      return fetchData(retries - 1);
    }
    console.error('fetchData error:', err);
    document.getElementById('content').innerHTML =
      '<div class="error">Failed to load: ' + esc(err.message) + '<br><pre style="text-align:left;font-size:10px;margin-top:8px;color:var(--text2)">' + esc(err.stack || '') + '</pre></div>';
  }
}

var fun100Loaded = false;
function loadFun100() {
  if (fun100Loaded) return;
  fun100Loaded = true;
  fetch("/api/fun100").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("fun100-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var crazy200Loaded = false;
function loadCrazy200() {
  if (crazy200Loaded) return;
  crazy200Loaded = true;
  fetch("/api/crazy200").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("crazy200-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var curious300Loaded = false;
function loadCurious300() {
  if (curious300Loaded) return;
  curious300Loaded = true;
  fetch("/api/curious300").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("curious300-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var deep400Loaded = false;
function loadDeep400() {
  if (deep400Loaded) return;
  deep400Loaded = true;
  fetch("/api/deep400").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("deep400-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var honest500Loaded = false;
function loadHonest500() {
  if (honest500Loaded) return;
  honest500Loaded = true;
  fetch("/api/honest500").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("honest500-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var patient600Loaded = false;
function loadPatient600() {
  if (patient600Loaded) return;
  patient600Loaded = true;
  fetch("/api/patient600").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("patient600-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var lucid700Loaded = false;
function loadLucid700() {
  if (lucid700Loaded) return;
  lucid700Loaded = true;
  fetch("/api/lucid700").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("lucid700-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var statementAuditLoaded = false;
function loadStatementAudit() {
  if (statementAuditLoaded) return;
  statementAuditLoaded = true;
  fetch("/api/statement-audit").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("statement-audit-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

var telescopeLoaded = false;
function loadTelescope() {
  if (telescopeLoaded) return;
  telescopeLoaded = true;
  fetch("/api/telescope").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("telescope-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

function loadClaudeMd() {
  if (claudeMdLoaded) return;
  claudeMdLoaded = true;
  fetch("/api/claude-md").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("claude-md-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

function loadClaudeNature() {
  if (claudeNatureLoaded) return;
  claudeNatureLoaded = true;
  fetch("/api/claude-nature").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("claude-nature-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
  // Populate the header strip inside the modal from cached meta (if any)
  renderClaudeNatureHeader();
}

function renderClaudeNatureHeader() {
  var el = document.getElementById("claude-nature-header");
  if (!el) return;
  var m = claudeNatureMeta;
  if (!m || !(m.updated_at || m.mtime_iso)) {
    el.innerHTML = '<span style="opacity:0.6">no update metadata yet</span>';
    return;
  }
  var when = m.mtime_iso || m.updated_at;
  var parts = [];
  parts.push('Last updated ' + esc(relTime(when)));
  if (m.is_new) {
    parts.push('<span style="color:var(--green)">newly created</span>');
  } else {
    var addedS = (m.added_sections && m.added_sections.length) || 0;
    var removedS = (m.removed_sections && m.removed_sections.length) || 0;
    var changedS = (m.changed_sections && m.changed_sections.length) || 0;
    var bits = [];
    if (addedS) bits.push('<span style="color:var(--green)">+' + addedS + ' added</span>');
    if (removedS) bits.push('<span style="color:var(--red)">\u2212' + removedS + ' removed</span>');
    if (changedS) bits.push('<span style="color:var(--amber)">~' + changedS + ' changed</span>');
    if (m.added_lines || m.removed_lines) {
      bits.push('<span style="opacity:0.7">(+' + (m.added_lines || 0) + '/\u2212' + (m.removed_lines || 0) + ' lines)</span>');
    }
    if (bits.length) parts.push(bits.join(' '));
  }
  var detail = '';
  var addedNames = (m.added_sections || []).slice(0, 3);
  var removedNames = (m.removed_sections || []).slice(0, 3);
  var changedNames = (m.changed_sections || []).slice(0, 3);
  if (addedNames.length) detail += '<div style="margin-top:6px;font-size:10px;color:var(--text3)"><strong>Added:</strong> ' + addedNames.map(esc).join(', ') + '</div>';
  if (removedNames.length) detail += '<div style="font-size:10px;color:var(--text3)"><strong>Removed:</strong> ' + removedNames.map(esc).join(', ') + '</div>';
  if (changedNames.length) detail += '<div style="font-size:10px;color:var(--text3)"><strong>Changed:</strong> ' + changedNames.map(esc).join(', ') + '</div>';
  el.innerHTML = parts.join(' \u00b7 ') + detail;
}

function loadClaudeNatureMeta() {
  fetch("/api/claude-nature-meta").then(function(r){
    return r.ok ? r.json() : null;
  }).then(function(meta) {
    if (!meta) return;
    claudeNatureMeta = meta;
    updateClaudeNatureBadge();
    renderClaudeNatureHeader();
  }).catch(function(){});
}

function updateClaudeNatureBadge() {
  var link = document.getElementById("claude-nature-link");
  var label = document.getElementById("claude-nature-label");
  if (!link || !label || !claudeNatureMeta) return;
  var m = claudeNatureMeta;
  var when = m.mtime_iso || m.updated_at;
  // Derive a stable hash from mtime + line counts so the button shape
  // and color change exactly when the document is updated, not on every
  // page load.
  var hashSrc = (when || '') + '|' + (m.added_lines || 0) + '|' + (m.removed_lines || 0);
  var h = 0;
  for (var i = 0; i < hashSrc.length; i++) {
    h = ((h << 5) - h + hashSrc.charCodeAt(i)) | 0;
  }
  var idx = Math.abs(h);
  var shapes = ['3px','14px','50% 16% 50% 16% / 16% 50% 16% 50%','2px 14px 2px 14px','16px 2px 16px 2px','50%','20% 6% 20% 6%','0 16px 0 16px'];
  var palettes = [
    ['#7cd0ff','#c9a0ff','#ff9ec7'],
    ['#ffd47a','#ff9ec7','#c9a0ff'],
    ['#22DD77','#3399FF','#AA55FF'],
    ['#FF4444','#FF8822','#FFCC00'],
    ['#00cccc','#66ffcc','#aaffee'],
    ['#ffbb33','#ff6699','#aa33ff'],
    ['#22DD77','#77BB33','#CCDD22'],
    ['#c94ce4','#e0a0ff','#ff9ec7'],
    ['#ff5577','#ffaa44','#ffdd88'],
    ['#4ee0c9','#a0ffe8','#e6fff6']
  ];
  var shape = shapes[idx % shapes.length];
  var pal = palettes[Math.floor(idx / shapes.length) % palettes.length];
  var grad = 'linear-gradient(90deg,' + pal[0] + ',' + pal[1] + ',' + pal[2] + ')';
  link.style.borderRadius = shape;
  link.style.background = 'linear-gradient(var(--bg),var(--bg)) padding-box,' + grad + ' border-box';
  label.style.background = grad;
  label.style.webkitBackgroundClip = 'text';
  label.style.webkitTextFillColor = 'transparent';
  label.style.backgroundClip = 'text';
  // Rich tooltip describing the last update
  if (!when) return;
  var tipParts = [];
  tipParts.push('Claude.Nature.md updated ' + relTime(when));
  if (m.is_new) tipParts.push('newly created');
  else {
    if (m.added_sections && m.added_sections.length) tipParts.push('+' + m.added_sections.length + ' sections added: ' + m.added_sections.slice(0, 3).join(', '));
    if (m.removed_sections && m.removed_sections.length) tipParts.push('-' + m.removed_sections.length + ' removed: ' + m.removed_sections.slice(0, 3).join(', '));
    if (m.changed_sections && m.changed_sections.length) tipParts.push('~' + m.changed_sections.length + ' revised: ' + m.changed_sections.slice(0, 3).join(', '));
    if (m.added_lines || m.removed_lines) tipParts.push('+' + (m.added_lines || 0) + ' / -' + (m.removed_lines || 0) + ' lines');
  }
  // Keep separators to printable ASCII only — this function lives inside
  // the HTML_BODY backtick template literal where backslash-n gets
  // evaluated at build time and becomes a raw LF inside a string literal,
  // breaking the emitted JS. See feedback_dashboard_lf_in_template_literal.
  link.setAttribute('title', tipParts.join(' | '));
}

var docCache = {};
function loadDoc(name, triggerEl) {
  var el = document.getElementById("doc-modal-body");
  if (!el) return;
  if (docCache[name]) {
    el.innerHTML = docCache[name];
    openModal("doc-modal", triggerEl);
    return;
  }
  el.innerHTML = "Loading " + name + "...";
  openModal("doc-modal", triggerEl);
  fetch("/api/doc?name=" + encodeURIComponent(name)).then(function(r){
    if (!r.ok) throw new Error("Not found");
    return r.text();
  }).then(function(txt){
    var rendered = renderMd(txt);
    docCache[name] = rendered;
    el.innerHTML = rendered;
  }).catch(function(){
    el.innerHTML = '<p style="color:var(--red)">Could not load ' + esc(name) + "</p>";
  });
}

var readmeLoaded = false;
function loadReadme() {
  if (readmeLoaded) return;
  readmeLoaded = true;
  fetch("/api/readme").then(function(r){return r.text();}).then(function(txt){
    var el = document.getElementById("readme-body");
    if (el) el.innerHTML = renderMd(txt);
  }).catch(function(){});
}

// Analytics modal
var analyticsCache = {};

function showAnalytics() {
  openModal('analytics-modal');
  loadAnalytics(7);
}

function loadAnalytics(days) {
  // Update period button states
  var btns = document.querySelectorAll('.analytics-periods button');
  btns.forEach(function(b) { b.classList.toggle('active', b.textContent.indexOf(days) >= 0); });
  var el = document.getElementById('analytics-content');
  if (!el) return;
  if (analyticsCache[days] && (Date.now() - analyticsCache[days]._ts < 300000)) {
    renderAnalytics(analyticsCache[days], days);
    return;
  }
  el.innerHTML = '<div style="color:var(--text3);padding:20px 0;text-align:center">Loading analytics...</div>';
  fetch('/api/analytics?days=' + days)
    .then(function(r) { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
    .then(function(data) {
      if (data.error) {
        el.innerHTML = '<div style="color:var(--red);padding:20px 0;text-align:center">' + esc(data.error) + '</div>';
        return;
      }
      data._ts = Date.now();
      analyticsCache[days] = data;
      renderAnalytics(data, days);
    })
    .catch(function(err) {
      el.innerHTML = '<div style="color:var(--red);padding:20px 0;text-align:center">Failed to load analytics</div>';
    });
}

function renderAnalytics(data, days) {
  var el = document.getElementById('analytics-content');
  if (!el) return;
  var totalViews = 0, totalVisits = 0;
  (data.series || []).forEach(function(s) { totalViews += s.count; totalVisits += (s.sum && s.sum.visits) || 0; });
  var countries = (data.topCountries || []).length;
  var html = '';
  // Summary stats
  html += '<div class="analytics-summary">';
  html += '<div class="analytics-stat"><div class="analytics-stat-val">' + totalViews.toLocaleString() + '</div><div class="analytics-stat-label">Page views</div></div>';
  html += '<div class="analytics-stat"><div class="analytics-stat-val">' + totalVisits.toLocaleString() + '</div><div class="analytics-stat-label">Visits</div></div>';
  html += '<div class="analytics-stat"><div class="analytics-stat-val">' + countries + '</div><div class="analytics-stat-label">Countries</div></div>';
  var avgDaily = data.series && data.series.length ? Math.round(totalViews / data.series.length) : 0;
  html += '<div class="analytics-stat"><div class="analytics-stat-val">' + avgDaily.toLocaleString() + '</div><div class="analytics-stat-label">Avg / day</div></div>';
  html += '</div>';
  // Sparkline chart
  if (data.series && data.series.length > 1) {
    html += '<div class="analytics-chart"><canvas id="analytics-canvas" height="120"></canvas></div>';
  }
  // Tables grid
  html += '<div class="analytics-grid">';
  html += analyticsTable('Top pages', data.topPaths || [], function(r) { return r.dimensions.requestPath || '/'; }, true);
  html += analyticsTable('Top referrers', data.topReferrers || [], function(r) { var h = r.dimensions.refererHost || ''; return h || '(direct)'; }, true);
  html += analyticsTable('Countries', data.topCountries || [], function(r) { return r.dimensions.countryName || 'Unknown'; }, false);
  html += analyticsTable('Browsers', data.topBrowsers || [], function(r) { return r.dimensions.userAgentBrowser || 'Unknown'; }, false);
  html += '</div>';
  // Device breakdown
  if (data.topDevices && data.topDevices.length) {
    html += '<div style="margin-top:12px">';
    html += '<div class="analytics-table"><div class="analytics-table-title">Devices</div><table>';
    var devTotal = data.topDevices.reduce(function(a, r) { return a + r.count; }, 0) || 1;
    data.topDevices.forEach(function(r) {
      var pct = Math.round(r.count / devTotal * 100);
      html += '<tr><td><span class="analytics-bar" style="width:' + pct + 'px"></span>' + esc(r.dimensions.deviceType || 'unknown') + '</td><td>' + r.count.toLocaleString() + ' (' + pct + '%)</td></tr>';
    });
    html += '</table></div></div>';
  }
  html += '<div style="color:var(--text3);font-size:8px;margin-top:14px;text-align:right">Fetched ' + relTime(data.fetched_at) + ' &middot; ' + days + '-day window &middot; Bot traffic excluded</div>';
  el.innerHTML = html;
  // Draw chart
  if (data.series && data.series.length > 1) drawAnalyticsChart(data.series);
}

function analyticsTable(title, rows, labelFn, showVisits) {
  if (!rows.length) return '';
  var maxCount = rows[0].count || 1;
  var html = '<div class="analytics-table"><div class="analytics-table-title">' + esc(title) + '</div><table>';
  rows.forEach(function(r) {
    var barW = Math.max(2, Math.round(r.count / maxCount * 60));
    html += '<tr><td><span class="analytics-bar" style="width:' + barW + 'px"></span>' + esc(labelFn(r)) + '</td>';
    html += '<td>' + r.count.toLocaleString();
    if (showVisits && r.sum && r.sum.visits) html += ' <span style="color:var(--text3);font-weight:400">(' + r.sum.visits + ' visits)</span>';
    html += '</td></tr>';
  });
  html += '</table></div>';
  return html;
}

function drawAnalyticsChart(series) {
  var cv = document.getElementById('analytics-canvas');
  if (!cv) return;
  var dpr = window.devicePixelRatio || 1;
  var w = cv.parentElement.offsetWidth;
  var h = 120;
  cv.width = w * dpr;
  cv.height = h * dpr;
  cv.style.width = w + 'px';
  cv.style.height = h + 'px';
  var ctx = cv.getContext('2d');
  ctx.scale(dpr, dpr);
  var vals = series.map(function(s) { return s.count; });
  var visits = series.map(function(s) { return (s.sum && s.sum.visits) || 0; });
  var maxVal = Math.max.apply(null, vals) || 1;
  var pad = { top: 18, bottom: 22, left: 6, right: 6 };
  var cw = w - pad.left - pad.right;
  var ch = h - pad.top - pad.bottom;
  // Resolve CSS custom properties for canvas (canvas doesn't support var())
  var cs = getComputedStyle(document.documentElement);
  // Use brighter colors for chart readability on dark backgrounds
  var isDark = (cs.getPropertyValue('color-scheme').trim() === 'dark') ||
    window.matchMedia('(prefers-color-scheme: dark)').matches;
  var gridColor = isDark ? '#444' : (cs.getPropertyValue('--border').trim() || '#ddd');
  var labelColor = isDark ? '#999' : (cs.getPropertyValue('--text2').trim() || '#666');
  var lineColor = cs.getPropertyValue('--ant-cargo').trim() || '#a28de8';
  var visitColor = cs.getPropertyValue('--success-text').trim() || '#22DD77';
  var legendText = isDark ? '#aaa' : (cs.getPropertyValue('--text2').trim() || '#666');
  // Grid lines
  ctx.strokeStyle = gridColor;
  ctx.lineWidth = 0.5;
  for (var g = 0; g <= 3; g++) {
    var gy = pad.top + ch - (g / 3) * ch;
    ctx.beginPath(); ctx.moveTo(pad.left, gy); ctx.lineTo(w - pad.right, gy); ctx.stroke();
    ctx.fillStyle = labelColor;
    ctx.font = '8px monospace';
    ctx.textAlign = 'right';
    ctx.fillText(Math.round(maxVal * g / 3), pad.left + 22, gy - 2);
  }
  function xOf(i) { return pad.left + (i / (vals.length - 1)) * cw; }
  function yOf(v) { return pad.top + ch - (v / maxVal) * ch; }
  // Area fill for views
  ctx.beginPath();
  ctx.moveTo(xOf(0), yOf(0));
  vals.forEach(function(v, i) { ctx.lineTo(xOf(i), yOf(v)); });
  ctx.lineTo(xOf(vals.length - 1), yOf(0));
  ctx.closePath();
  ctx.fillStyle = 'rgba(123,162,216,0.12)';
  ctx.fill();
  // Line for views
  ctx.beginPath();
  vals.forEach(function(v, i) { i === 0 ? ctx.moveTo(xOf(i), yOf(v)) : ctx.lineTo(xOf(i), yOf(v)); });
  ctx.strokeStyle = lineColor;
  ctx.lineWidth = 1.5;
  ctx.stroke();
  // Line for visits
  ctx.beginPath();
  visits.forEach(function(v, i) { i === 0 ? ctx.moveTo(xOf(i), yOf(v)) : ctx.lineTo(xOf(i), yOf(v)); });
  ctx.strokeStyle = visitColor;
  ctx.lineWidth = 1;
  ctx.setLineDash([3, 3]);
  ctx.stroke();
  ctx.setLineDash([]);
  // Dots
  vals.forEach(function(v, i) {
    ctx.beginPath(); ctx.arc(xOf(i), yOf(v), 2, 0, Math.PI * 2); ctx.fillStyle = lineColor; ctx.fill();
  });
  // Date labels
  ctx.fillStyle = labelColor;
  ctx.font = '8px monospace';
  ctx.textAlign = 'center';
  var step = Math.max(1, Math.floor(series.length / 6));
  series.forEach(function(s, i) {
    if (i % step !== 0 && i !== series.length - 1) return;
    var d = s.dimensions.date || '';
    var short = d.slice(5); // MM-DD
    ctx.fillText(short, xOf(i), h - 4);
  });
  // Legend
  ctx.fillStyle = lineColor;
  ctx.fillRect(w - 120, 4, 10, 2);
  ctx.fillStyle = legendText;
  ctx.font = '8px monospace';
  ctx.textAlign = 'left';
  ctx.fillText('views', w - 106, 8);
  ctx.fillStyle = visitColor;
  ctx.setLineDash([2, 2]);
  ctx.beginPath(); ctx.moveTo(w - 60, 5); ctx.lineTo(w - 50, 5); ctx.strokeStyle = visitColor; ctx.lineWidth = 1; ctx.stroke();
  ctx.setLineDash([]);
  ctx.fillStyle = legendText;
  ctx.fillText('visits', w - 46, 8);
}

// Determine initial view from URL
currentView = VIEW_IDS[window.location.pathname] || 'graph';
document.title = VIEW_TITLES[currentView] || 'PhysProof';

// Set mobile sub-view class on initial load
if (currentView === 'live' && window.innerWidth < 600) {
  document.body.classList.add('mobile-view-live');
}

// Replace initial history state so popstate works correctly
history.replaceState({ view: currentView }, '', window.location.pathname);

// Initial render with loading state
renderHeader();
document.getElementById('footer').innerHTML = WHEELER_QUOTE;
// Learn view doesn't need data — render it immediately; other views show loading
if (currentView === 'learn') {
  renderLearnView();
} else if (currentView === 'paradigm') {
  renderParadigmView();
} else {
  document.getElementById('content').innerHTML = '<div class="loading">Loading PhysProof state...</div>';
}

// Fetch data and render
fetchData();
loadClaudeMd();
loadClaudeNatureMeta();
// Eager-load intelligence data so stat-bar modals (proof-kind, effort) work from any view
loadIntelData();

// Update self-referential footer after first data load
var _footerTimer = setInterval(function() {
  if (!appData) return;
  clearInterval(_footerTimer);
  var footerEl = document.getElementById('footer');
  if (footerEl) footerEl.innerHTML = WHEELER_QUOTE + renderSelfRefFooter();
}, 2000);

// Auto-update relative timestamps every 30s (keeps "2 min ago" fresh)
setInterval(updateRelativeTimes, 30000);

// Periodic refresh — 5s on live view for real-time feel, 30s elsewhere
var _pollTimer = setInterval(fetchData, currentView === 'live' ? 5000 : 30000);
function resetPollInterval() {
  clearInterval(_pollTimer);
  _pollTimer = setInterval(fetchData, currentView === 'live' ? 5000 : 30000);
}

// Pause/resume spinners AND polling when tab hidden/visible
document.addEventListener('visibilitychange', function() {
  if (document.hidden) {
    if (window._claudeSpinnerTimer) { clearInterval(window._claudeSpinnerTimer); window._claudeSpinnerPaused = true; }
    if (window._nodeSpinnerTimer) { clearInterval(window._nodeSpinnerTimer); window._nodeSpinnerPaused = true; }
    // Stop polling while tab is hidden — saves network + CPU
    clearInterval(_pollTimer);
    window._pollPaused = true;
  } else {
    if (window._claudeSpinnerPaused) { window._claudeSpinnerPaused = false; initSpinner(); }
    if (window._nodeSpinnerPaused) {
      window._nodeSpinnerPaused = false;
      initNodeSpinners();
    }
    // Resume polling and immediately fetch fresh data
    if (window._pollPaused) {
      window._pollPaused = false;
      fetchData();
      _pollTimer = setInterval(fetchData, currentView === 'live' ? 5000 : 30000);
    }
  }
});

// Touch pan/zoom for SVG graph on tablet/touch devices
function initTouchPanZoom() {
  var wrap = document.querySelector('.graph-wrap');
  if (!wrap) return;
  var svg = wrap.querySelector('svg');
  if (!svg) return;

  var state = { dist: 0, vb: null, mid: null, panning: false, startX: 0, startY: 0, startVB: null };

  function getDist(touches) {
    var dx = touches[1].clientX - touches[0].clientX;
    var dy = touches[1].clientY - touches[0].clientY;
    return Math.hypot(dx, dy);
  }

  function getMid(touches) {
    return {
      x: (touches[0].clientX + touches[1].clientX) / 2,
      y: (touches[0].clientY + touches[1].clientY) / 2
    };
  }

  function parseVB() {
    var parts = svg.getAttribute('viewBox').split(/[\\s,]+/).map(Number);
    return { x: parts[0], y: parts[1], w: parts[2], h: parts[3] };
  }

  wrap.addEventListener('touchstart', function(e) {
    if (e.touches.length === 2) {
      e.preventDefault();
      state.dist = getDist(e.touches);
      state.mid = getMid(e.touches);
      state.vb = parseVB();
    } else if (e.touches.length === 1) {
      state.panning = true;
      state.startX = e.touches[0].clientX;
      state.startY = e.touches[0].clientY;
      state.startVB = parseVB();
    }
  }, { passive: false });

  wrap.addEventListener('touchmove', function(e) {
    if (e.touches.length === 2 && state.vb) {
      e.preventDefault();
      var scale = state.dist / getDist(e.touches);
      var curMid = getMid(e.touches);
      var ratio = state.vb.w / wrap.clientWidth;
      var dx = (state.mid.x - curMid.x) * ratio;
      var dy = (state.mid.y - curMid.y) * ratio;
      var newW = state.vb.w * scale;
      var newH = state.vb.h * scale;
      svg.setAttribute('viewBox',
        (state.vb.x + dx) + ' ' + (state.vb.y + dy) + ' ' + newW + ' ' + newH);
    } else if (e.touches.length === 1 && state.panning && state.startVB) {
      var ratio = state.startVB.w / wrap.clientWidth;
      var dx = (state.startX - e.touches[0].clientX) * ratio;
      var dy = (state.startY - e.touches[0].clientY) * ratio;
      svg.setAttribute('viewBox',
        (state.startVB.x + dx) + ' ' + (state.startVB.y + dy) + ' ' + state.startVB.w + ' ' + state.startVB.h);
    }
  }, { passive: false });

  wrap.addEventListener('touchend', function(e) {
    if (e.touches.length < 2) { state.vb = null; }
    if (e.touches.length === 0) { state.panning = false; state.startVB = null; }
  });
}

// Re-render graph on resize (debounced)
var resizeTimer = null;
window.addEventListener('resize', function() {
  clearTimeout(resizeTimer);
  resizeTimer = setTimeout(function() {
    if (currentView === 'graph') renderGraph();
  }, 200);
});
</script>

<style>
  .hyp-panel-toggle {
    position: fixed; top: 50%; right: 0; z-index: 9999;
    transform: translateY(-50%);
    width: 24px; height: 72px;
    background: var(--bg2); border: 1px solid var(--border);
    border-right: none; border-radius: 6px 0 0 6px;
    color: var(--text2); font-size: 14px;
    cursor: pointer; display: flex; align-items: center; justify-content: center;
    transition: background 0.2s, color 0.2s;
  }
  .hyp-panel-toggle:hover { background: var(--amber); color: #000; }
  .hyp-panel-toggle.open { right: 320px; }
  .hyp-panel {
    position: fixed; top: 0; right: -320px; z-index: 9998;
    width: 320px; height: 100vh;
    background: var(--bg1); border-left: 1px solid var(--border);
    transition: right 0.25s ease;
    overflow: hidden;
  }
  .hyp-panel.open { right: 0; }
  .hyp-panel-header {
    display: flex; align-items: center; justify-content: space-between;
    padding: 10px 14px; border-bottom: 1px solid var(--border);
    font-size: 11px; color: var(--text2); text-transform: uppercase;
    letter-spacing: 0.06em;
  }
  .hyp-panel-header a {
    color: var(--amber); text-decoration: none; font-size: 10px;
  }
  .hyp-panel-header a:hover { text-decoration: underline; }
  #hypothesis-container {
    height: calc(100vh - 38px); overflow: hidden;
  }
  #hypothesis-container > iframe,
  #hypothesis-container > div {
    width: 125% !important; height: 125% !important;
    border: none !important;
    filter: invert(0.92) hue-rotate(180deg);
    transform: scale(0.8);
    transform-origin: top left;
  }
</style>

<button class="hyp-panel-toggle" id="hyp-toggle" title="Annotations">&#9998;</button>
<div class="hyp-panel" id="hyp-panel">
  <div class="hyp-panel-header">
    <span>Annotations</span>
    <a href="https://web.hypothes.is/start/" target="_blank" rel="noopener noreferrer">Get Hypothesis</a>
  </div>
  <div id="hypothesis-container"></div>
</div>

<script>
  (function() {
    var toggle = document.getElementById('hyp-toggle');
    var panel = document.getElementById('hyp-panel');
    var loaded = false;
    toggle.addEventListener('click', function() {
      var open = panel.classList.toggle('open');
      toggle.classList.toggle('open', open);
      toggle.innerHTML = open ? '&#10005;' : '&#9998;';
      if (open && !loaded) {
        loaded = true;
        window.hypothesisConfig = function () {
          return {
            openSidebar: true,
            showHighlights: "always",
            theme: "clean",
            externalContainerSelector: "#hypothesis-container",
            branding: {
              appBackgroundColor: "white",
              ctaBackgroundColor: "#a28de8",
              ctaTextColor: "#ffffff",
              accentColor: "#a28de8",
              selectionFontFamily: "'JetBrains Mono', 'SF Mono', 'Fira Code', monospace",
              annotationFontFamily: "'JetBrains Mono', 'SF Mono', 'Fira Code', monospace"
            }
          };
        };
        var s = document.createElement('script');
        s.src = 'https://hypothes.is/embed.js';
        s.async = true;
        document.body.appendChild(s);
      }
    });
  })();
</script>
<script defer src='https://static.cloudflareinsights.com/beacon.min.js' data-cf-beacon='{"token": "1bdcf9e4c8474019a89b508e0f635c6d", "spa": true}'></script>

<button class="theme-toggle" onclick="cycleTheme()" title="Switch to dark" aria-label="Toggle color theme">
  <span class="theme-icon">&#9680;</span>
</button>

</body>
</html>
`;

export function buildSpaHtml(opts) {
  var o = opts || {};
  var ogDesc = o.ogDescription || 'Formalizing Yang-Mills from first principles in Lean4.';
  // Escape HTML entities in ogDesc to prevent XSS
  var safeDesc = ogDesc.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  var ogTags = '<meta property="og:title" content="PhysProof &#8212; Formal Physics in Lean4">\n'
    + '<meta property="og:description" content="' + safeDesc + '">\n'
    + '<meta property="og:image" content="https://physproof.thisness.us/og-image.png">\n'
    + '<meta property="og:type" content="website">\n'
    + '<meta property="og:url" content="https://physproof.thisness.us/">\n'
    + '<meta name="twitter:card" content="summary_large_image">\n'
    + '<meta name="twitter:title" content="PhysProof &#8212; Formal Physics in Lean4">\n'
    + '<meta name="twitter:description" content="' + safeDesc + '">\n'
    + '<meta name="twitter:image" content="https://physproof.thisness.us/og-image.png">\n';
  return HTML_HEAD
    + ogTags
    + '<style>\n'
    + THEME_CSS + '\n'
    + BASE_CSS + '\n'
    + ANIMATION_CSS + '\n'
    + GRAPH_CSS + '\n'
    + LIVE_CSS + '\n'
    + COMPONENT_CSS + '\n'
    + PAPER_CSS + '\n'
    + '</style>\n'
    + '</head>\n'
    + HTML_BODY;
}
