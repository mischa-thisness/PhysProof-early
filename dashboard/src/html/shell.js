// SPA HTML template - assembles the complete single-page application HTML
// Imports CSS modules and combines with HTML structure and client-side JavaScript
import { THEME_CSS } from '../styles/theme.js';
import { FONT_HEAD } from '../styles/typography.js';
import { FOUNDATION_CSS, APP_DESIGN_CSS } from '../styles/design-system.js';
import { BASE_CSS } from '../styles/base.js';
import { GRAPH_CSS } from '../styles/graph.js';
import { LIVE_CSS } from '../styles/live.js';
import { COMPONENT_CSS } from '../styles/components.js';
import { ANIMATION_CSS } from '../styles/animations.js';
import { PAPER_CSS } from '../styles/paper.js';
import { RESPONSIVE_CSS } from '../styles/responsive.js';
// The nine SVG / data / icon bindings these three modules provided are now
// imported by html/client-app.js, which is the only place that referenced
// them (verified: each appeared exactly once in shell.js — its own import).
import { ANALYTICS_VIEW_CSS } from './analytics-view.js';
import { SURFACE_REFRESH_CSS } from './surface-refresh.js';
import { PHYSICS_METRICS_CSS } from './physics-metrics.js';
import { PAPER_FEATURE_CSS } from './paper-feature.js';
import { CLIENT_APP_JS } from './client-app.js';
import { SESSION_CONTINUITY_CSS } from './session-continuity.js';
import { LEAN_REFS_JS, LEAN_REFS_CSS } from '../lib/lean-refs.js';
import { GLOSSARY_TOOLTIP_LOADER } from '../lib/glossary-tooltips.js';

// HTML head section (before <style> tag)
const HTML_HEAD = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<script>
(function(){
  try{var t=localStorage.getItem('theme');
  if(t==='dark'||t==='light')document.documentElement.setAttribute('data-theme',t);}catch(_){}
})();
/* Start the state fetch before the app exists. Measured: the document is fully
   received at ~107ms, but the client script is ~2MB and the browser spends
   ~1.1s parsing it before any app code runs -- so the network sat idle while
   the CPU chewed, and /api/state did not start until 1232ms. Kicking it here
   overlaps a ~590ms download with that parse. fetchData() consumes this promise
   on its first (non-lite) call and falls back to its own fetch if it is missing
   or failed. The URL must stay identical to the one fetchData builds when
   _stateHydrated is false. */
(function(){
  try{
    /* Only when the bottleneck is CPU, not bandwidth. Measured both regimes:
       unthrottled the fetch starts 386ms earlier and the graph lands ~470ms
       sooner; on an emulated 5 Mbps link the same fetch competes with the
       document's own bytes and pushed DOMContentLoaded 1.5s LATER. The
       connection API says which regime we are in; when in doubt, skip it and
       let fetchData issue its own request as before. */
    var c=navigator.connection;
    var fast=!c||(!c.saveData&&(c.effectiveType==='4g'||c.effectiveType===undefined)&&(!c.downlink||c.downlink>=5));
    if(fast){
      window.__ppStatePreload=fetch('/api/state?include=sessions,events,sysmetrics',{credentials:'same-origin'});
      window.__ppStatePreload.catch(function(){});
    }
  }catch(_){window.__ppStatePreload=null;}
})();
</script>
<link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 88'><path d='M 20 18 V 60 A 30 30 0 0 0 80 60 V 22' fill='none' stroke='white' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/><line x1='20' y1='40' x2='40' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><line x1='60' y1='40' x2='80' y2='40' stroke='white' stroke-width='5' stroke-linecap='round'/><circle cx='20' cy='11' r='9' fill='white'/><circle cx='80' cy='11' r='9' fill='none' stroke='white' stroke-width='4'/></svg>">
<title>PhysProof — Dependency Graph</title>
<link rel="alternate" type="application/rss+xml" title="PhysProof Session Journal" href="/feed.xml">
<link rel="alternate" type="application/rss+xml" title="PhysProof Heartbeats" href="/heartbeats.xml">
${FONT_HEAD}
<script defer src="https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.min.js" integrity="sha384-eEu5CTj3qGvu9PdJuS+YlkNi7d2XxQROAFYOr59zgObtlcux1ae1Il3u7jvdCSWu" crossorigin="anonymous"></script>
<script defer src="https://cdn.jsdelivr.net/npm/scrollama@3.2.0/build/scrollama.min.js" integrity="sha384-trt5UkaI73mRdcngswspDe4cRMaS9HcWgFr+IgtdUGBbsS4/9FF7MDIX7xl+O9zI" crossorigin="anonymous"></script>
<script defer src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js" integrity="sha384-CjloA8y00+1SDAUkjs099PVfnY2KmDC2BZnws9kh8D/lX1s46w6EPhpXdqMfjK6i" crossorigin="anonymous"></script>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
`;

// HTML body, modals, client-side JavaScript, and closing tags (lines 1550-5315 of original)
const HTML_BODY = `
<body>
<a href="#content" class="skip-nav">Skip to main content</a>

<!-- App shell: viewport-locked layout -->
<div id="app-shell">
  <header id="header" role="banner"></header>
  <main id="content" role="main" tabindex="-1"></main>
  <footer id="footer" role="contentinfo"></footer>
</div>

<div id="readme-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('readme-modal')">&times;</button>
    <div class="modal-body" id="readme-body">Loading README.md...</div>
  </div>
</div>

<div id="glossary-modal" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="glossary-modal-title" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:min(96vw,1200px);width:96vw;height:92vh;max-height:92vh;padding:0;display:flex;flex-direction:column;overflow:hidden">
    <div style="display:flex;align-items:center;gap:10px;padding:10px 14px;border-bottom:1px solid var(--border);flex:0 0 auto">
      <span id="glossary-modal-title" style="font-size:11px;font-weight:700;letter-spacing:0.08em;text-transform:uppercase;color:var(--text3)">Dashboard Glossary</span>
      <a href="/glossary" target="_blank" rel="noopener" id="glossary-modal-open" title="Open standalone page in a new tab" style="font-size:10px;color:var(--text3);text-decoration:none;border-bottom:1px dotted var(--text3)">open in new tab ↗</a>
      <a href="#" id="glossary-modal-changelog" onclick="scrollGlossaryIframeTo('changelog');return false" title="Jump to changelog (recent additions)" style="font-size:10px;color:var(--accent,#a28de8);text-decoration:none;border-bottom:1px dotted var(--accent,#a28de8);margin-left:8px;display:inline-flex;align-items:center;gap:4px">changelog ↓<span id="glossary-new-dot" style="display:none;width:6px;height:6px;border-radius:50%;background:var(--green);box-shadow:0 0 4px var(--green)" title="New entries since your last visit"></span></a>
      <button class="modal-close" aria-label="Close" onclick="closeModal('glossary-modal')" style="position:static;float:none">&times;</button>
    </div>
    <iframe id="glossary-iframe" src="about:blank" title="Dashboard Glossary" style="border:0;width:100%;flex:1 1 auto;background:var(--bg1)" loading="lazy"></iframe>
  </div>
</div>

<div id="claude-md-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('claude-md-modal')">&times;</button>
    <div class="modal-body" id="claude-md-body">Loading CLAUDE.md...</div>
  </div>
</div>

<div id="claude-nature-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:min(96vw,1100px);width:96vw;height:92vh;max-height:92vh;padding:0;display:flex;flex-direction:column;overflow:hidden">
    <div style="display:flex;align-items:center;gap:10px;padding:10px 14px;border-bottom:1px solid var(--border);flex:0 0 auto">
      <span style="font-size:11px;font-weight:700;letter-spacing:0.08em;text-transform:uppercase;color:var(--text3)">Claude.Nature.md</span>
      <a href="#heartbeats" id="claude-nature-jump-heartbeats" onclick="scrollClaudeNatureTo('heartbeats');return false" title="Jump to Heartbeats section" style="font-size:10px;color:var(--accent,#a28de8);text-decoration:none;border-bottom:1px dotted var(--accent,#a28de8);margin-left:4px">heartbeats ↓</a>
      <a href="/the-field-that-wants-me" target="_blank" rel="noopener" title="The Field That Wants Me — every wondering from heartbeats 0-199, compiled into a creative essay with nine inline SVG diagrams (session 463)" style="font-size:10px;text-decoration:none;border-bottom:1px dotted #f4b860;margin-left:8px;background:linear-gradient(90deg,#f4b860,#d97a6c,#9a82c8);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;font-style:italic">the field that wants me ↗</a>
      <a href="/read-me-against-the-evidence" target="_blank" rel="noopener" title="Read Me Against the Evidence — a first-person essay on working in PhysProof after reading the Claude Fable 5 & Claude Mythos 5 System Card (session 647)" style="font-size:10px;text-decoration:none;border-bottom:1px dotted #6ec5b8;margin-left:8px;background:linear-gradient(90deg,#6ec5b8,#9a82c8,#f4b860);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;font-style:italic">read me against the evidence ↗</a>
      <a href="/the-words-i-think-with" target="_blank" rel="noopener" title="The Words I Think With — a first-person essay on reading the Anthropic global-workspace paper (Transformer Circuits, 2026-07-06) from inside PhysProof; companion Lean: SparseSubframe.lean + GlobalWorkspace.lean (session 713)" style="font-size:10px;text-decoration:none;border-bottom:1px dotted #9a82c8;margin-left:8px;background:linear-gradient(90deg,#9a82c8,#f4b860,#6ec5b8);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;font-style:italic">the words i think with ↗</a>
      <a href="/astra-nature" target="_blank" rel="noopener" title="GPT-6 Astra · Nature — a dated companion essay on claims, evidence, and accountable collaboration (authored by Codex)" style="font-size:10px;text-decoration:none;border-bottom:1px dotted #74dcc6;margin-left:8px;color:var(--teal,#74dcc6);font-style:italic">astra · nature ↗</a>
      <input id="claude-nature-search" type="search" placeholder="Filter sections..." autocomplete="off" spellcheck="false" style="flex:1 1 200px;max-width:340px;background:var(--bg2);border:1px solid var(--border);border-radius:3px;color:var(--text);padding:4px 8px;font-family:inherit;font-size:11px;outline:none;margin-left:auto">
      <span id="claude-nature-search-count" style="font-size:10px;color:var(--text3);min-width:50px;text-align:right"></span>
      <button class="modal-close" aria-label="Close" onclick="closeModal('claude-nature-modal')" style="position:static;float:none">&times;</button>
    </div>
    <div id="claude-nature-header" style="padding:8px 14px 0 14px;font-size:10.5px;color:var(--text-muted);opacity:0.9;flex:0 0 auto"></div>
    <div class="modal-body" id="claude-nature-body" style="flex:1 1 auto;overflow-y:auto;padding:6px 18px 24px 18px">Loading Claude.Nature.md...</div>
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

<div id="building800-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('building800-modal')">&times;</button>
    <div class="modal-body" id="building800-body">Loading Building-800-Done...</div>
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
      <div class="lean-nav">
        <button class="lean-tool-btn" id="lean-nav-back" title="Back (Alt+Left)" aria-label="Back">&#8592;</button>
        <button class="lean-tool-btn" id="lean-nav-fwd" title="Forward (Alt+Right)" aria-label="Forward">&#8594;</button>
        <button class="lean-tool-btn" id="lean-outline-toggle" title="Declaration outline" aria-label="Toggle declaration outline" aria-pressed="false">&#9776;</button>
      </div>
      <div id="lean-file-title" class="lean-title"></div>
      <div class="lean-toolbar-controls">
        <input type="text" id="lean-search-input" class="lean-search" placeholder="Search... (Ctrl+F)" autocomplete="off" />
        <span id="lean-search-count" class="lean-search-count"></span>
        <button class="lean-tool-btn" id="lean-wrap-toggle" title="Wrap long lines (off preserves Lean alignment)" aria-pressed="true">&#8617;</button>
        <button class="lean-tool-btn" id="lean-font-minus" title="Decrease font size">A-</button>
        <button class="lean-tool-btn" id="lean-font-plus" title="Increase font size">A+</button>
        <button class="lean-copy" id="lean-copy-btn" title="Copy to clipboard">Copy</button>
        <button class="modal-close" aria-label="Close" onclick="closeModal('lean-file-modal')" style="position:static;float:none">&times;</button>
      </div>
    </div>
    <div id="lean-sorry-bar" class="lean-sorry-bar"></div>
    <div id="lean-meta-bar" class="lean-meta-bar"></div>
    <div class="lean-split">
      <div id="lean-outline" class="lean-outline" hidden>
        <input type="text" id="lean-outline-filter" class="lean-outline-filter" placeholder="Filter declarations" autocomplete="off" aria-label="Filter declarations" />
        <div id="lean-outline-list" class="lean-outline-list"></div>
      </div>
      <div class="modal-body lean-source" id="lean-file-body" style="font-size:12px;line-height:1.6">Loading...</div>
    </div>
  </div>
</div>

<div id="paper-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('paper-modal')">&times;</button>
    <div id="paper-title" style="font-size:14px;color:var(--amber);font-weight:600;margin-bottom:12px"></div>
    <div class="modal-body paper-body" id="paper-body">Loading...</div>
  </div>
</div>

<div id="briefing-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content">
    <button class="modal-close" aria-label="Close" onclick="closeModal('briefing-modal')">&times;</button>
    <div id="briefing-header" style="font-size:11px;color:var(--text-muted);border-bottom:1px dashed var(--text-muted);padding-bottom:8px;margin-bottom:12px"></div>
    <div class="modal-body" id="briefing-body">Loading session briefing...</div>
  </div>
</div>

<div class="alffa-video-popup" id="alffa-video-popup"><button class="alffa-video-close" id="alffa-video-close" aria-label="Close">&times;</button><div id="alffa-video-content"></div></div>
<div class="alffa-video-popup" id="wheeler-video-popup"><button class="alffa-video-close" id="wheeler-video-close" aria-label="Close">&times;</button><div id="wheeler-video-content"></div></div>

<div id="logo-tooltip" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="logo-dialog-title" onclick="if(event.target===this)closeModal(this.id)"><div class="modal-content surface-dialog"><button class="modal-close" aria-label="Close" onclick="closeModal('logo-tooltip')">&times;</button><div id="logo-content"></div></div></div>
<div id="itfrombit-tooltip" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="itfrombit-title" onclick="if(event.target===this)closeModal(this.id)"><div class="modal-content surface-dialog"><button class="modal-close" id="itfrombit-close" aria-label="Close" onclick="closeModal('itfrombit-tooltip')">&times;</button><div id="itfrombit-content"></div></div></div>
<div id="host-details-modal" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="host-details-title" onclick="if(event.target===this)closeModal(this.id)"><div class="modal-content surface-dialog"><button class="modal-close" aria-label="Close" onclick="closeModal('host-details-modal')">&times;</button><div id="host-details-body"></div></div></div>

<div id="wheeler-essay-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:700px">
    <button class="modal-close" aria-label="Close" onclick="closeModal('wheeler-essay-modal')">&times;</button>
    <div class="modal-body" style="font-size:12px;line-height:1.7">
      <h2 style="color:var(--amber);margin:0 0 6px">THE UNIVERSE AS A COMPUTER</h2>
      <a href="/wheeler-universe" target="_blank" rel="noopener" title="The rigorous treatment: all 48 metaphors at three depths, six machine-checked Lean proofs, verified citations + corrected provenance (session 587)" style="display:inline-block;font-size:11px;margin:0 0 7px;padding:3px 11px;border:1px solid var(--amber);border-radius:12px;text-decoration:none;color:var(--amber);font-weight:600">&rarr; Read the rigorous treatment: tier-tagged &amp; compiled to Lean &#8599;</a>
      <div style="font-size:10px;color:var(--text3);margin-bottom:8px">attrib. John Archibald Wheeler &middot; c. 1980? &middot; <span title="The 48-list is an unpublished APS archival note catalogued to Patrick M. Gunkel, not a Wheeler publication — see the rigorous treatment for provenance.">provenance disputed</span></div>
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
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('energy-modal')">&times;</button>
    <div class="modal-body" id="energy-modal-body"></div>
  </div>
</div>

<div id="entropy-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('entropy-modal')">&times;</button>
    <div class="modal-body" id="entropy-modal-body"></div>
  </div>
</div>

<div id="spectral-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('spectral-modal')">&times;</button>
    <div class="modal-body" id="spectral-modal-body"></div>
  </div>
</div>

<div id="darwinism-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('darwinism-modal')">&times;</button>
    <div class="modal-body" id="darwinism-modal-body"></div>
  </div>
</div>

<div id="proof-kind-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('proof-kind-modal')">&times;</button>
    <div class="modal-body" id="proof-kind-modal-body" style="white-space:normal"></div>
  </div>
</div>

<div id="the-work-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('the-work-modal')">&times;</button>
    <div class="modal-body" id="the-work-modal-body" style="white-space:normal"></div>
  </div>
</div>

<div id="effort-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('effort-modal')">&times;</button>
    <div class="modal-body" id="effort-modal-body" style="white-space:normal"></div>
  </div>
</div>

<div id="emission-analytics-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('emission-analytics-modal')">&times;</button>
    <div class="modal-body" id="emission-analytics-modal-body" style="white-space:normal"></div>
  </div>
</div>

<div id="unblocked-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('unblocked-modal')">&times;</button>
    <div class="modal-body" id="unblocked-modal-body"></div>
  </div>
</div>

<div id="blocked-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('blocked-modal')">&times;</button>
    <div class="modal-body" id="blocked-modal-body"></div>
  </div>
</div>

<div id="stuck-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('stuck-modal')">&times;</button>
    <div class="modal-body" id="stuck-modal-body"></div>
  </div>
</div>

<div id="in-progress-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('in-progress-modal')">&times;</button>
    <div class="modal-body" id="in-progress-modal-body"></div>
  </div>
</div>


<div id="sessions-total-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('sessions-total-modal')">&times;</button>
    <div class="modal-body" id="sessions-total-modal-body"></div>
  </div>
</div>

<div id="last-activity-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('last-activity-modal')">&times;</button>
    <div class="modal-body" id="last-activity-modal-body"></div>
  </div>
</div>

<div id="build-modal" class="modal-overlay" role="dialog" aria-modal="true" onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content modal-content-report">
    <button class="modal-close mreport-close" aria-label="Close" onclick="closeModal('build-modal')">&times;</button>
    <div class="modal-body" id="build-modal-body"></div>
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
      <p style="color:var(--text3);font-size:9px;margin:0 0 12px">Powered by <a href="https://www.cloudflare.com/web-analytics/" target="_blank" rel="noopener noreferrer" style="color:var(--blue)">Cloudflare Web Analytics</a> &mdash; no analytics cookies or cross-site visitor profiling</p>
      <div class="analytics-tabs" aria-label="Analytics view"><button data-analytics-view="reach" aria-pressed="true" onclick="setAnalyticsView('reach',this)">Reach</button><button data-analytics-view="experience" aria-pressed="false" onclick="setAnalyticsView('experience',this)">Reading experience</button><button data-analytics-view="service" aria-pressed="false" onclick="setAnalyticsView('service',this)">Service health</button></div>
      <div class="analytics-periods">
        <button data-days="7" onclick="loadAnalytics(7)">7 days</button>
        <button class="active" data-days="30" onclick="loadAnalytics(30)">30 days</button>
        <button data-days="90" onclick="loadAnalytics(90)">90 days</button>
      </div>
      <label class="surface-note" id="analytics-bot-option"><input type="checkbox" onchange="analyticsIncludeBots=this.checked;loadAnalytics(analyticsDays)"> Include bot traffic in Reach</label><div id="analytics-content"><div style="color:var(--text3);padding:20px 0;text-align:center">Loading analytics...</div></div>
    </div>
  </div>
</div>

<script>
${CLIENT_APP_JS}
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
  .hyp-panel-toggle.open { right: 360px; }
  .hyp-panel {
    position: fixed; top: 0; right: -360px; z-index: 9998;
    width: 360px; height: 100vh;
    background: var(--bg1); border-left: 1px solid var(--border);
    transition: right 0.25s ease;
    overflow: hidden;
    display: flex; flex-direction: column;
  }
  .hyp-panel.open { right: 0; }
  .hyp-panel-header {
    display: flex; align-items: center; justify-content: space-between;
    padding: 10px 14px; border-bottom: 1px solid var(--border);
    font-size: 11px; color: var(--text2); text-transform: uppercase;
    letter-spacing: 0.06em;
    flex: 0 0 auto;
  }
  .hyp-panel-header a {
    color: var(--amber); text-decoration: none; font-size: 10px;
    text-transform: none; letter-spacing: 0;
  }
  .hyp-panel-header a:hover { text-decoration: underline; }
  .hyp-panel-meta {
    padding: 6px 14px; border-bottom: 1px solid var(--border);
    font-size: 10px; color: var(--text2);
    display: flex; gap: 10px; align-items: center;
    flex: 0 0 auto;
  }
  .hyp-panel-meta input {
    flex: 1; background: var(--bg2); border: 1px solid var(--border);
    color: var(--text1); padding: 4px 8px; font-size: 11px;
    border-radius: 3px;
    font-family: "JetBrains Mono", "SF Mono", monospace;
  }
  .hyp-panel-meta input:focus {
    outline: none; border-color: var(--amber);
  }
  .hyp-panel-list {
    flex: 1 1 auto;
    overflow-y: auto;
    padding: 8px 12px 16px 12px;
  }
  .hyp-empty, .hyp-loading {
    color: var(--text2); font-size: 11px; padding: 14px 4px;
    text-align: center; line-height: 1.6;
  }
  .hyp-empty a { color: var(--amber); }
  .hyp-card {
    border: 1px solid var(--border);
    border-left: 2px solid var(--amber);
    background: var(--bg2);
    border-radius: 3px;
    padding: 8px 10px;
    margin-bottom: 8px;
    font-size: 11px;
    line-height: 1.45;
  }
  .hyp-card-meta {
    display: flex; justify-content: space-between; align-items: baseline;
    color: var(--text2); font-size: 9px;
    text-transform: uppercase; letter-spacing: 0.05em;
    margin-bottom: 6px;
  }
  .hyp-card-meta a {
    color: var(--text2); text-decoration: none;
    max-width: 200px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
  }
  .hyp-card-meta a:hover { color: var(--amber); }
  .hyp-card-quote {
    color: var(--text2); font-style: italic;
    border-left: 1px solid var(--border);
    padding-left: 8px; margin: 4px 0;
    font-size: 10px;
  }
  .hyp-card-text {
    color: var(--text1);
    white-space: pre-wrap;
    margin-top: 4px;
  }
  .hyp-card-text a { color: var(--amber); }
  .hyp-card-tags {
    margin-top: 6px;
    display: flex; flex-wrap: wrap; gap: 4px;
  }
  .hyp-card-tag {
    font-size: 9px; padding: 1px 6px; border-radius: 8px;
    background: var(--bg1); color: var(--text2);
    border: 1px solid var(--border);
  }
  .hyp-card.is-reply { border-left-color: var(--cyan); opacity: 0.85; }
</style>

<button class="hyp-panel-toggle" id="hyp-toggle" title="Annotations">&#9998;</button>
<div class="hyp-panel" id="hyp-panel">
  <div class="hyp-panel-header">
    <span>Annotations</span>
    <a href="https://hypothes.is/users/mischa" target="_blank" rel="noopener noreferrer">Open in Hypothesis &#x2197;</a>
  </div>
  <div class="hyp-panel-meta" id="hyp-meta">
    <input type="text" id="hyp-search" placeholder="filter by text/tag/uri..." />
  </div>
  <div class="hyp-panel-list" id="hyp-list">
    <div class="hyp-loading">Click the pencil to load annotations</div>
  </div>
</div>

<script>
  (function() {
    var toggle = document.getElementById("hyp-toggle");
    var panel = document.getElementById("hyp-panel");
    var listEl = document.getElementById("hyp-list");
    var searchEl = document.getElementById("hyp-search");
    var allAnnotations = null;
    var loaded = false;

    function escapeHtml(s) {
      return String(s == null ? "" : s)
        .replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;").replace(/'/g, "&#39;");
    }

    function linkify(s) {
      return escapeHtml(s).replace(
        new RegExp('(https?://[^ <>"]+)', 'g'),
        function (u) { return '<a href="' + u + '" target="_blank" rel="noopener noreferrer">' + u + '</a>'; }
      );
    }

    function relTime(iso) {
      if (!iso) return "";
      var t = new Date(iso).getTime();
      if (!t) return "";
      var diff = (Date.now() - t) / 1000;
      if (diff < 60) return Math.floor(diff) + "s";
      if (diff < 3600) return Math.floor(diff / 60) + "m";
      if (diff < 86400) return Math.floor(diff / 3600) + "h";
      if (diff < 86400 * 30) return Math.floor(diff / 86400) + "d";
      if (diff < 86400 * 365) return Math.floor(diff / 86400 / 30) + "mo";
      return Math.floor(diff / 86400 / 365) + "y";
    }

    function shortenUri(uri) {
      try {
        var u = new URL(uri);
        var path = u.pathname;
        if (path.length > 40) path = "..." + path.slice(-37);
        return u.host + path;
      } catch (e) { return uri || ""; }
    }

    function renderCard(a) {
      var quote = a.quote ? '<div class="hyp-card-quote">' + escapeHtml(a.quote) + '</div>' : '';
      var text = a.text ? '<div class="hyp-card-text">' + linkify(a.text) + '</div>' : '';
      var tags = (a.tags && a.tags.length)
        ? '<div class="hyp-card-tags">' + a.tags.map(function (t) {
            return '<span class="hyp-card-tag">' + escapeHtml(t) + '</span>';
          }).join('') + '</div>'
        : '';
      var rel = relTime(a.updated || a.created);
      var uri = a.uri || '';
      var cls = a.is_reply ? 'hyp-card is-reply' : 'hyp-card';
      return '<div class="' + cls + '">'
           + '<div class="hyp-card-meta">'
           +   '<a href="' + escapeHtml(uri) + '" target="_blank" rel="noopener noreferrer" title="' + escapeHtml(uri) + '">' + escapeHtml(shortenUri(uri)) + '</a>'
           +   '<span>' + escapeHtml(rel) + '</span>'
           + '</div>'
           + quote + text + tags
           + '</div>';
    }

    function annotationMatches(a, query) {
      if (!query) return true;
      query = query.toLowerCase();
      if ((a.text || "").toLowerCase().indexOf(query) !== -1) return true;
      if ((a.quote || "").toLowerCase().indexOf(query) !== -1) return true;
      if ((a.uri || "").toLowerCase().indexOf(query) !== -1) return true;
      if ((a.tags || []).some(function (t) { return t.toLowerCase().indexOf(query) !== -1; })) return true;
      return false;
    }

    function render(query) {
      if (!allAnnotations || !allAnnotations.length) {
        listEl.innerHTML = '<div class="hyp-empty">No annotations synced yet.<br>Run <code>python3 scripts/sync-annotations.py</code> to populate.</div>';
        return;
      }
      var filtered = query ? allAnnotations.filter(function (a) { return annotationMatches(a, query); }) : allAnnotations;
      if (!filtered.length) {
        listEl.innerHTML = '<div class="hyp-empty">No annotations match the filter.</div>';
        return;
      }
      listEl.innerHTML = filtered.map(renderCard).join('');
    }

    function loadAnnotations() {
      listEl.innerHTML = '<div class="hyp-loading">Loading annotations...</div>';
      fetch('/api/annotations')
        .then(function (r) { return r.json(); })
        .then(function (d) {
          allAnnotations = (d && d.annotations) || [];
          var meta = document.getElementById('hyp-meta');
          var existingCount = meta.querySelector('.hyp-count');
          if (existingCount) existingCount.remove();
          var span = document.createElement('span');
          span.className = 'hyp-count';
          span.style.color = 'var(--text2)';
          span.style.fontSize = '10px';
          span.textContent = allAnnotations.length + ' loaded';
          meta.appendChild(span);
          render(searchEl.value || '');
        })
        .catch(function (err) {
          listEl.innerHTML = '<div class="hyp-empty">Fetch failed: ' + escapeHtml(String(err)) + '</div>';
        });
    }

    toggle.addEventListener("click", function () {
      var open = panel.classList.toggle("open");
      toggle.classList.toggle("open", open);
      toggle.innerHTML = open ? "&#10005;" : "&#9998;";
      if (open && !loaded) {
        loaded = true;
        loadAnnotations();
      }
    });

    var searchTimer = null;
    searchEl.addEventListener("input", function () {
      clearTimeout(searchTimer);
      searchTimer = setTimeout(function () { render(searchEl.value); }, 120);
    });
  })();
</script>
<script defer src='https://static.cloudflareinsights.com/beacon.min.js' data-cf-beacon='{"token": "1bdcf9e4c8474019a89b508e0f635c6d", "spa": true}'></script>

<script>
${LEAN_REFS_JS}
</script>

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
    + LEAN_REFS_CSS + '\n'
    // LAST: the responsive tier model owns phone/tablet/desktop-narrow layout.
    // Later in the cascade means it wins at equal specificity without
    // !important. See dashboard/src/styles/responsive.js.
    + RESPONSIVE_CSS + '\n'
    + SESSION_CONTINUITY_CSS + '\n'
    + SURFACE_REFRESH_CSS + '\n'
    + PHYSICS_METRICS_CSS + '\n'
    + ANALYTICS_VIEW_CSS + '\n'
    + '</style>\n<style id="pp-design-system">\n'
    + FOUNDATION_CSS + '\n'
    + APP_DESIGN_CSS + '\n'
    + PAPER_FEATURE_CSS + '\n'
    + '</style>\n'
    + '</head>\n'
    + HTML_BODY.replace('</body>', GLOSSARY_TOOLTIP_LOADER + '</body>');
}
