// Dashboard glossary standalone page — mirrors docs/DASHBOARD-GLOSSARY.md.
// Deep-linkable: /glossary#pvm, /glossary#bekenstein, etc.
// Keep in sync with the markdown source; this HTML is the authoritative
// render shipped to the browser.
export const GLOSSARY_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<script>try{var t=localStorage.getItem('theme');if(t==='dark'||t==='light')document.documentElement.setAttribute('data-theme',t);}catch(_){}<\/script>
<title>Dashboard Glossary — PhysProof</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
<style>
  :root {
    color-scheme: light dark;
    --bg: light-dark(#f8f9fa, #0c0d12); --bg2: light-dark(#eceef2, #15161d);
    --fg: light-dark(#1f2328, #e6e6e6); --fg-dim: light-dark(#54585f, #aaaaaa); --fg-mute: light-dark(#6a7178, #8a8a8a);
    --accent: light-dark(#6b3fcc, #a28de8); --accent2: light-dark(#0e7490, #7ad7f0);
    --rule: light-dark(#d4d7dd, #2a2b35); --code-bg: light-dark(#ecebe4, #1b1d27);
    --ok: light-dark(#177a5b, #6dd58c); --warn: light-dark(#9a6213, #e2b06c); --bad: light-dark(#c43c3b, #e26c7a);
    --heading: light-dark(#16191e, #ffffff);
  }
  html[data-theme="light"] { color-scheme: light; }
  html[data-theme="dark"]  { color-scheme: dark; }
  html { background: var(--bg); color: var(--fg); }
  body { font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', ui-monospace, monospace; max-width: 820px; margin: 0 auto; padding: 2.4rem 1.2rem 6rem; line-height: 1.68; font-size: 14px; }
  a { color: var(--accent); text-decoration: none; border-bottom: 1px dotted var(--accent); }
  a:hover { color: var(--accent2); border-bottom-color: var(--accent2); }
  .back { display: inline-block; margin-bottom: 1.4rem; font-size: 12px; color: var(--fg-dim); border-bottom: 1px dotted var(--fg-dim); }
  .back:hover { color: var(--accent); border-bottom-color: var(--accent); }
  h1 { font-size: 1.55rem; font-weight: 700; letter-spacing: -0.01em; margin: 0 0 0.3rem; color: var(--heading); }
  .subtitle { color: var(--fg-dim); font-size: 12.5px; max-width: 700px; margin: 0 0 2rem; line-height: 1.6; }
  h2 { font-size: 1.05rem; font-weight: 600; color: var(--accent); margin: 2.4rem 0 0.6rem; padding-bottom: 0.3rem; border-bottom: 1px solid var(--rule); letter-spacing: 0.01em; text-transform: uppercase; font-size: 11px; }
  h3 { font-size: 1rem; font-weight: 700; color: var(--heading); margin: 1.3rem 0 0.25rem; scroll-margin-top: 1rem; }
  h3 .anchor { color: var(--fg-mute); font-size: 11px; margin-left: 8px; font-weight: 400; opacity: 0; transition: opacity 0.15s; border-bottom: none; }
  h3:hover .anchor { opacity: 1; }
  h3:target { color: var(--accent); }
  h3:target::before { content: '▸ '; color: var(--accent); }
  p { margin: 0.4rem 0 0.8rem; color: var(--fg); }
  ul { padding-left: 1.2rem; margin: 0.4rem 0 0.8rem; }
  li { margin: 0.25rem 0; }
  code { font-family: inherit; background: var(--code-bg); padding: 0.08em 0.4em; border-radius: 2px; font-size: 0.92em; color: var(--accent2); overflow-wrap: anywhere; word-break: break-word; }
  .katex { font-size: 1em !important; }
  .katex-display { overflow-x: auto; overflow-y: hidden; padding: 4px 0; }
  .footer-note { margin-top: 3rem; padding-top: 1.2rem; border-top: 1px solid var(--rule); color: var(--fg-mute); font-size: 11.5px; font-style: italic; }
  .pill-legend { display: inline-block; padding: 1px 6px; border-radius: 3px; font-size: 10px; margin-right: 4px; letter-spacing: 0.04em; }
  .pill-legend.good { background: rgba(109, 213, 140, 0.14); color: var(--ok); }
  .pill-legend.warn { background: rgba(226, 176, 108, 0.14); color: var(--warn); }
  .pill-legend.bad  { background: rgba(226, 108, 122, 0.14); color: var(--bad);  }
  .nav { display: flex; flex-wrap: wrap; gap: 0.45rem 0.5rem; font-size: 11px; padding: 0.8rem 1rem; background: var(--bg2); border-radius: 4px; margin: 0 0 1.8rem; }
  .nav a { color: var(--fg); border-bottom: none; background: var(--code-bg); border: 1px solid var(--rule); border-radius: 10px; padding: 2px 9px; transition: color 0.12s, border-color 0.12s; }
  .nav a:hover { color: var(--accent); border-color: var(--accent); }
  /* Embedded mode: shrink padding + widen the column when iframed by the dashboard modal */
  body.embedded { max-width: 1080px; padding: 1.1rem 1.4rem 3rem; font-size: 13px; line-height: 1.62; }
  body.embedded h1 { font-size: 1.3rem; }
  body.embedded .subtitle { margin-bottom: 1.2rem; }
  body.embedded h2 { margin-top: 1.6rem; }
  body.embedded h3 { margin-top: 1rem; }
  body.embedded .nav { margin-bottom: 1.2rem; }

  /* Search box: filters the h3 entries on the page */
  .search-box { position: sticky; top: 0; z-index: 10; background: var(--bg); padding: 0.7rem 0; margin: 0 0 1rem; border-bottom: 1px solid var(--rule); display: flex; align-items: center; gap: 0.6rem; }
  .search-box input { flex: 1 1 auto; background: var(--bg2); border: 1px solid var(--rule); border-radius: 3px; color: var(--fg); padding: 0.5rem 0.8rem; font-family: inherit; font-size: 12.5px; line-height: 1.4; outline: none; transition: border-color 0.15s; }
  .search-box input:focus { border-color: var(--accent); }
  .search-box .search-count { font-size: 10.5px; color: var(--fg-mute); white-space: nowrap; min-width: 80px; text-align: right; }
  .search-box .search-clear { font-size: 11px; color: var(--fg-dim); cursor: pointer; border: none; background: transparent; padding: 4px 8px; }
  .search-box .search-clear:hover { color: var(--accent); }
  .entry { transition: opacity 0.12s; }
  .entry.hidden { display: none; }
  .entry mark { background: rgba(162, 141, 232, 0.35); color: inherit; padding: 0 1px; border-radius: 2px; }
  .search-empty { display: none; color: var(--fg-mute); font-style: italic; padding: 1.2rem 0; text-align: center; font-size: 12px; }
  .search-box input::placeholder { color: var(--fg-dim); opacity: 1; }

  /* Changelog cards: replaces the old flat ul with a discrete-card layout */
  .changelog-cards { display: grid; grid-template-columns: 1fr; gap: 0.7rem; margin: 0 0 1.4rem; }
  body.embedded .changelog-cards { grid-template-columns: 1fr 1fr; gap: 0.6rem; }
  @media (min-width: 1280px) { body:not(.embedded) .changelog-cards { grid-template-columns: 1fr 1fr; gap: 0.6rem; } }
  .cl-card { background: var(--bg2); border: 1px solid var(--rule); border-left: 3px solid var(--accent); border-radius: 3px; padding: 0.7rem 0.9rem; }
  .cl-card:first-child { border-left-color: var(--accent2); }
  .cl-head { display: flex; align-items: baseline; justify-content: space-between; gap: 0.6rem; margin-bottom: 0.4rem; }
  .cl-tag { font-size: 10.5px; font-weight: 700; letter-spacing: 0.04em; color: var(--accent); text-transform: uppercase; }
  .cl-card:first-child .cl-tag { color: var(--accent2); }
  .cl-when { font-size: 11px; color: var(--fg-mute); font-variant-numeric: tabular-nums; }
  .cl-body p { margin: 0; font-size: 12px; line-height: 1.55; color: var(--fg); }
</style>
</head>
<body>
<a class="back" href="/">← Back to dashboard</a>
<h1>Dashboard Glossary</h1>
<p class="subtitle">Terms the PhysProof stats bar assumes you know. Written for a physics or CS sophomore who has seen linear algebra and intro quantum mechanics. Every pill modal links here; click a jargon term in a modal to jump to the definition.</p>

<div class="nav">
  <a href="#sorry-db">sorry-db</a>
  <a href="#honest-count">honest count</a>
  <a href="#proof-kind">proof kind</a>
  <a href="#witness-depth">witness depth</a>
  <a href="#effort-protocol">effort protocol</a>
  <a href="#triangle">Triangle pattern</a>
  <a href="#revelephant">RevElephant correspondence</a>
  <a href="#awareness">AWARENESS</a>
  <a href="#it-from-bit">it from bit</a>
  <a href="#kolmogorov">Kolmogorov K</a>
  <a href="#landauer">Landauer</a>
  <a href="#bekenstein">Bekenstein</a>
  <a href="#wightman">Wightman</a>
  <a href="#pvm">PVM</a>
  <a href="#mass-gap">mass gap</a>
  <a href="#spectral-gap">spectral gap</a>
  <a href="#laplacian">Laplacian</a>
  <a href="#density-matrix">density matrix</a>
  <a href="#vn-entropy">von Neumann entropy</a>
  <a href="#quantum-darwinism">quantum Darwinism</a>
  <a href="#redundancy">redundancy R</a>
  <a href="#cheeger">Cheeger</a>
  <a href="#chsh">CHSH</a>
  <a href="#cfc">CFC</a>
  <a href="#os-reconstruction">OS reconstruction</a>
  <a href="#regime">session regime</a>
  <a href="#permanent-admission">permanent admission</a>
  <a href="#fatigued-blocker">fatigued blocker</a>
  <a href="#attackable-sorry">attackable sorry</a>
  <a href="#pdg">PDG</a>
  <a href="#codata">CODATA</a>
  <a href="#arxiv">arXiv</a>
  <a href="#build-queue">build-queue</a>
  <a href="#charter">charter</a>
  <a href="#mathlib-debt">Mathlib-debt</a>
  <a href="#axiom-discharge">axiom-discharge</a>
  <a href="#exfalso">exfalso</a>
  <a href="#supersession">supersession</a>
  <a href="#testable-prediction">TestablePrediction</a>
  <a href="#tetrahedron">Tetrahedron</a>
  <a href="#stones-theorem">Stone's theorem</a>
  <a href="#lattice-gauge">lattice gauge</a>
  <a href="#transfer-matrix">transfer matrix</a>
  <a href="#reflection-positivity">reflection positivity</a>
  <a href="#cluster-expansion">cluster expansion</a>
  <a href="#renormalization-group">RG / asymptotic freedom</a>
  <a href="#constructor-theory">constructor theory</a>
  <a href="#brainfuck">Brainfuck</a>
  <a href="#solomonoff">Solomonoff</a>
  <a href="#kraft">Kraft</a>
  <a href="#born-rule">Born rule</a>
  <a href="#bell-theorem">Bell / Tsirelson</a>
  <a href="#pregeometry">pregeometry</a>
  <a href="#causal-set">causal set</a>
  <a href="#regge">Regge</a>
  <a href="#lcqft">LCQFT</a>
  <a href="#wheeler-dewitt">Wheeler-DeWitt</a>
  <a href="#holographic-entropy">Ryu-Takayanagi</a>
  <a href="#bousso">Bousso</a>
  <a href="#barbero-immirzi">Barbero-Immirzi</a>
  <a href="#gut">GUT</a>
  <a href="#anomaly">anomaly cancellation</a>
  <a href="#lean4lean">Lean4Lean</a>
  <a href="#bootstrap">bootstrap</a>
  <a href="#wheeler-universe">universe as a computer</a>
  <a href="#pillar">pillar</a>
  <a href="#graph-lenses">layer / track / phase</a>
  <a href="#number-operator">number operator N</a>
  <a href="#point-spectrum">spectrum / point spectrum</a>
  <a href="#essential-self-adjointness">essential self-adjointness</a>
  <a href="#ladder-operators">creation / annihilation</a>
  <a href="#fock-space">Fock space</a>
  <a href="#yang-mills-2d">2D Yang-Mills exact solution</a>
  <a href="#jacobson-equation-of-state">Jacobson equation of state</a>
  <a href="#berry-keating">Berry-Keating / Riemann</a>
  <a href="#hawking-area-theorem">Hawking area theorem</a>
  <a href="#bekenstein-hawking-entropy">Bekenstein-Hawking entropy</a>
  <a href="#quantum-speed-limit">quantum speed limit</a>
  <a href="#ultimate-laptop">ultimate laptop</a>
  <a href="#wick-rotation">Wick rotation</a>
  <a href="#diagonal-operator">diagonal operator</a>
  <a href="#resolvent">resolvent</a>
  <a href="#nelson-analytic-vector">Nelson analytic vector</a>
  <a href="#operator-closure">operator closure</a>
  <a href="#confidence">file confidence</a>
  <a href="#heartbeat">heartbeat</a>
  <a href="#trust-weighted">trust-weighted count</a>
  <a href="#universe-metrics">universe metrics</a>
  <a href="#live-feed">live feed</a>
  <a href="#contagion">contagion</a>
  <a href="#integrity">integrity audit</a>
  <a href="#calibration">difficulty calibration</a>
  <a href="#changelog" style="margin-left:auto;color:var(--accent);border-color:var(--accent)">changelog ↓</a>
</div>

<div class="search-box">
  <input id="glossary-search" type="search" placeholder="Filter terms (e.g. &quot;regime&quot;, &quot;Bekenstein&quot;, &quot;witness&quot;)" autocomplete="off" spellcheck="false">
  <span class="search-count" id="glossary-search-count"></span>
  <button class="search-clear" id="glossary-search-clear" type="button" title="Clear filter">clear</button>
</div>
<div class="search-empty" id="glossary-search-empty">No matching terms. Try another keyword, or <a href="#" id="glossary-search-reset">clear the filter</a>.</div>

<h2>Project vocabulary</h2>

<h3 id="sorry-db">sorry-db <a class="anchor" href="#sorry-db">¶</a></h3>
<p>A JSON database at the project root tracking every proof obligation. Each entry is one theorem with a placeholder (Lean's <code>sorry</code> keyword) where the proof should go. Fields include <code>status</code> (open / ready / blocked / stuck / done), <code>difficulty</code>, and attempt history. The dashboard's "proved" and "unblocked" counts come from this file.</p>

<h3 id="honest-count">honest-count framework <a class="anchor" href="#honest-count">¶</a></h3>
<p>Not every <code>sorry</code>-free theorem counts as a genuine proof. The honest-count framework classifies each completed theorem into one of four <a href="#proof-kind">proof kinds</a>. The point: prevent the headline "proved" count from drifting from the real mathematical content through definitional shortcuts or circular reasoning.</p>

<h3 id="proof-kind">proof kind <a class="anchor" href="#proof-kind">¶</a></h3>
<p>The four honest classifications of a completed theorem:</p>
<ul>
  <li><span class="pill-legend good">genuine</span> real proof, real work</li>
  <li><span class="pill-legend warn">specified</span> <a href="#conditional-form">conditional-form</a>; the theorem <em>takes its own conclusion as a hypothesis</em> and re-packages it (valid reduction lemma, not a proof of the conclusion itself)</li>
  <li><span class="pill-legend warn">axiom-discharged</span> proof body is one invocation of a project axiom</li>
  <li><span class="pill-legend bad">vacuous</span> proved by contradiction from a false hypothesis (<code>exfalso</code>), or the conclusion is literally <code>True</code></li>
</ul>

<h3 id="conditional-form">conditional form <a class="anchor" href="#conditional-form">¶</a></h3>
<p>A theorem of shape <code>theorem foo (h : G) : ∃ x, G := ⟨x, h⟩</code> — the hypothesis and the existential conclusion are the same proposition. Detected automatically by <code>detect-conditional-form.py</code>. Such theorems are useful as reduction lemmas but are <em>not proofs of their conclusions</em>, so they're classified as "specified" rather than "genuine".</p>

<h3 id="effort-protocol">effort protocol <a class="anchor" href="#effort-protocol">¶</a></h3>
<p>Per-target minimum thresholds before a <code>sorry</code> can legitimately be declared blocked: ≥ 5 attempts logged, ≥ 3 structurally distinct strategies tried, ≥ 3 <code>example</code>/<code>#check</code> probes run, ≥ 1 Mathlib search, ≥ 1 counterexample attempt, ≥ 200k tokens spent. A "RED" verdict means the target hasn't earned the right to a <code>sorry</code> yet.</p>

<h3 id="silent-findings">silent findings <a class="anchor" href="#silent-findings">¶</a></h3>
<p>Theorems a detector flags as conditional-form, axiom-discharged, or vacuous but that are <em>not</em> tracked in <a href="#sorry-db">sorry-db</a>. These are blind-spots — the token-counting scanner says "proved" but the honest-count scanners say "not really." A project target is zero silent findings.</p>

<h3 id="witness-depth">witness depth <a class="anchor" href="#witness-depth">¶</a></h3>
<p>An implicit <em>fifth</em> honest-count dimension that the four syntactic <a href="#proof-kind">proof-kind</a> detectors cannot see. A theorem can typecheck at a <em>declared</em> witness level (stub values that trip no detector) and simultaneously be unproved at the <em>intended</em> witness level (rich values that make the claim scientifically load-bearing). The gap is semantic, not structural — no signature check or proof-term scan catches it.</p>
<p>Canonical PhysProof instance: <code>physproof_isAware</code> was axiom-discharged against four instance-specific axioms encoding rich-witness A1–A4 until sessions 314+340 retired all four to stub-witness theorems — the capstone has been genuine since s340; its honest companion <code>physproof_isAware_unconditional</code> states the same conclusion self-contained and has been sorry-free since s258. The <code>*_unconditional</code> companion convention (session 247) is the mechanism by which capstones remain witness-depth honest.</p>
<p>Policy: any capstone whose statement quantifies over latitude-bearing structure fields (stubs valid at the type level, rich values required for scientific content) must be paired with an <code>*_unconditional</code> sorry companion. Full rationale in <code>docs/WITNESS-DEPTH.md</code>.</p>

<h3 id="session">session <a class="anchor" href="#session">¶</a></h3>
<p>One work slot bracketed by <code>make session</code> (opens) and <code>make end</code> (closes + commits). Each session writes <code>JOURNAL/session-NNN.md</code> in three acts (state snapshot, event log, retrospective) plus a hand-composed <code>session-NNN.svg</code>. Gaps in session numbering indicate an aborted session; the phantom-session guard prevents auto-stubs from taking numbers.</p>

<h3 id="regime">session regime <a class="anchor" href="#regime">¶</a></h3>
<p>Session 308 introduced a three-state classifier — <code>scripts/regime-detect.py</code> — that opens every session in one of three regimes and persists the verdict to <code>.regime.json</code>:</p>
<ul>
  <li><strong>PROOF</strong> — at least one <a href="#attackable-sorry">attackable sorry</a> exists. Apply the <a href="#effort-protocol">effort protocol</a>; landing before the attackable pool is exhausted is under-scoping.</li>
  <li><strong>HOUSEKEEPING</strong> — zero attackable sorrys but at least one non-proof signal (benchmark domain gap, doc-freshness drift, SVG-validator warning). Spend budget on the detected signal, smaller arc shape, land at the natural seam.</li>
  <li><strong>LAND</strong> — zero attackable sorrys, no housekeeping signal, and remaining open sorrys are all <a href="#permanent-admission">permanent</a> or <a href="#fatigued-blocker">fatigued</a>. The autonomous-loop gate stops the loop with stop-reason <code>regime_land</code>.</li>
</ul>
<p>The classifier exists because session 307 landed at 6 % budget while the effort audit still flagged paper-§8 admissions as RED — a direct policy contradiction. Regime is the missing rule. Full doc: <code>docs/LAND-CRITERIA.md</code>.</p>

<h3 id="permanent-admission">permanent admission <a class="anchor" href="#permanent-admission">¶</a></h3>
<p>A <code>sorry</code> tagged <code>permanent-by-design</code>, <code>honest-open-gap</code>, <code>paper-admission</code>, or <code>in-verse-elephant-§8</code>. The sorry <em>is</em> the content: closing it without corresponding paper revision falsifies the framework that admitted it. Routed by <code>scripts/_sorry_classify.py</code> into a dedicated "Permanent admissions" briefing block with explicit "DO NOT DISCHARGE" framing — never appears in effort audit, strategy cards, top-proof-targets, or plausible plays.</p>
<p>Current set: three <code>HonestGaps.lean</code> entries from <em><a href="/in-verse">The In-Verse Elephant, Compiled</a></em> §8 (<code>is_implies_ought_gap</code>, <code>predicate_extension_gap</code>, <code>vagueness_ontological_gap</code>). The set is stable; new entries land only with a paper that admits them.</p>

<h3 id="fatigued-blocker">fatigued blocker <a class="anchor" href="#fatigued-blocker">¶</a></h3>
<p>A <code>sorry</code> tagged <code>mathlib-blocker</code> with status <code>stuck</code> — repeated retry without upstream Mathlib infrastructure is structurally not the answer. Surfaced in a dedicated "Fatigued Mathlib blockers" briefing block (informational, not RED), so the effort audit doesn't badger you to keep grinding on something that will only move when Mathlib does. Distinct from <a href="#permanent-admission">permanent admissions</a>: a fatigued blocker has a named missing referent and can be retired when that referent lands; a permanent admission has no such retirement path by design.</p>

<h3 id="attackable-sorry">attackable sorry <a class="anchor" href="#attackable-sorry">¶</a></h3>
<p>An open <code>sorry</code> that is neither <a href="#permanent-admission">permanent</a> nor a <a href="#fatigued-blocker">fatigued blocker</a> — the third bucket of the session-308 classifier. Attackable sorrys get full <a href="#effort-protocol">effort-protocol</a> treatment (RED/YELLOW/GREEN, ladder, tokens-as-quota) and are the only class the autonomous loop will spawn agents against. The PROOF regime opens whenever the attackable count is ≥ 1.</p>

<h3 id="revelephant">RevElephant correspondence <a class="anchor" href="#revelephant">¶</a></h3>
<p>A five-to-four correspondence between PhysProof's five <a href="#proof-kind">proof-kind</a> buckets and the four phenomena Curt Jaimungal names in <em>The Reverse Elephant</em> plenary (Mind at Large, April 2026), plus one additional phenomenon (Phantom) the paper <em><a href="/in-verse">The In-Verse Elephant, Compiled</a></em> adds in reply. The phenomena catalogue five ways local agreement fails to extend to a global structure:</p>
<ul>
  <li><strong>Anamorphosis</strong> — local patches glue to a unique global, non-trivially (Earth → R² locally, S² globally). Corresponds to <code>.genuine</code>.</li>
  <li><strong>Blocked</strong> — pairwise compatible local sections, no global section (sheaf cohomology, gauge anomalies, quantum contextuality). Corresponds to <code>.specified</code>-form theorems paired with <code>*_unconditional</code> stuck companions.</li>
  <li><strong>Cornucopia</strong> — multiple incompatible global extensions (Norton's dome, GR, GUT embedding choice). Corresponds to <code>.axiomDischarged</code>.</li>
  <li><strong>Diagonalisation</strong> — Gödelian self-reference (Gödel / Löb / Turing / Lawvere). Corresponds to <code>.vacuous</code> and the Searle boundary formerly carried by <code>honest_count_pipeline_live_axiom</code> (retired s340 to the stub-witness theorem <code>honest_count_pipeline_live</code>).</li>
  <li><strong>Phantom</strong> (added in reply) — apparent global section that dissolves under scrutiny (session 270's scanner regression: 51 phantom axiom-experiment edges, coverage 71.1% → 33.6%). Corresponds to <code>.unclassified</code>.</li>
</ul>
<p>Lean anchors: <code>PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean</code> (the correspondence function + five <code>rfl</code> exhibits + omnibus <code>five_to_four_correspondence</code>), <code>AwarenessRevElephantBridge.lean</code> (four §4 gap closures via A1–A4), <code>SheafOfSorries.lean</code> (§5-§6 sheaf-theoretic research-direction skeleton), <code>HonestGaps.lean</code> (three §8 permanent-sorry admissions: is→ought, Williamson's predicate→extension, vagueness-ontological).</p>
<p><strong>Honesty caveat.</strong> The correspondence is a <em>tautology of construction</em> — the phenomenon mapping is defined to make the bijection hold. Paper §5's "Proof: by exhibition" framing is preserved in Lean. The content is in the anchor theorems each row cites, not in the bijection itself.</p>

<h3 id="triangle">Triangle pattern <a class="anchor" href="#triangle">¶</a></h3>
<p>A structural template in <code>PhysProof/Foundations/</code>: three existing <a href="#pdg">benchmark</a> Measurements, independently authored for different physical regimes, share a single mathematical fixed point. The Triangle module witnesses the unity at the Lean type level — a <code>structure</code> whose three fields reference the Measurements plus accessor lemmas that the shared constant is the same. Three families have been formalized:</p>
<ul>
  <li><strong>Information-thermodynamic</strong> (<code>InformationThermodynamics/ThermoTriangle.lean</code>) — <a href="#landauer">Landauer</a> / Szilard / Mandelstam-Tamm, through-line $kT \\ln 2$</li>
  <li><strong>Holographic</strong> (<code>Holography/BekensteinBousso.lean</code>) — <a href="#bekenstein">Bekenstein</a> weak-gravity / Bekenstein-Hawking horizon / Bousso covariant, through-line $1/4$</li>
  <li><strong>Pregeometric</strong> (<code>Pregeometry/Triangle.lean</code>) — causal-set / spin-network / LQC-bounce, through-line minimum discrete quantum $\\ge 1$</li>
</ul>
<p>Each Triangle has a Tetrahedron extension — a fourth operational vertex that plays a distinct role from the three theoretical siblings (Moreva 2014 visibility, GW150914 dynamic formation, Barbero-Immirzi calibration). The Triangle is a structural template, not a proof: it asserts the three regimes share a constant, but the underlying physical theorems remain distinct.</p>

<h3 id="awareness">AWARENESS (small caps, technical sense) <a class="anchor" href="#awareness">¶</a></h3>
<p>A four-condition structural predicate introduced in the April 2026 paper <em><a href="/awareness">The Participatory Proof</a></em>. Strictly weaker than phenomenal consciousness. A system $\\varepsilon$ satisfies <code>IsAware ε</code> iff all four conditions hold:</p>
<ul>
  <li><strong>A1 · alphabetization closure</strong> — the alphabetizer function is itself a term of its own alphabet (there is a code $\\ulcorner f \\urcorner$ such that <code>interp ⌜f⌝ (enc p) = f p</code>)</li>
  <li><strong>A2 · thermodynamic grounding</strong> — the system's Landauer floor is below its Bekenstein ceiling (positivity of the information-energy gap)</li>
  <li><strong>A3 · honest self-accounting</strong> — the system carries a classifier that produces at least one <code>.genuine</code> verdict on its own derivations</li>
  <li><strong>A4 · empirical coupling</strong> — predictions agree with an external benchmark within tolerance $\\varepsilon$</li>
</ul>
<p>Lean anchor: <code>PhysProof/Foundations/Awareness/Core.lean</code> (zero sorrys, zero axioms on the definitional layer). The capstone <code>physproof_isAware</code> in <code>PhysProof.lean</code> is genuine since s340 (the four former instance-specific side axioms were retired to stub-witness theorems in s314+s340), with an honest <code>physproof_isAware_unconditional</code> companion, sorry-free since s258 (per the <a href="#witness-depth">witness-depth</a> convention).</p>
<p><strong>What AWARENESS is not.</strong> The paper (§4) states four negative propositions: satisfaction of A1–A4 does not entail phenomenal experience, sentience, moral patienthood, or intentional agency. AWARENESS is a structural property of text-and-build-system scaffolding, not a claim about consciousness.</p>

<h3 id="it-from-bit">it from bit <a class="anchor" href="#it-from-bit">¶</a></h3>
<p>John Wheeler's 1990 thesis that physical reality — the "it" — is at root informational: every particle, every field, every spacetime point derives its meaning from discrete binary choices. PhysProof formalizes this along two opposing boundaries:</p>
<ul>
  <li><strong>Constructive side</strong> — <code>PhysProof/Foundations/ItFromBit/</code> (~12,000 lines). A 102-character Brainfuck gap-detector + BF→register-machine simulation + the <code>it_from_bit</code> capstone theorem (no <em>direct</em> sorry, but one <em>transitive</em> <code>sorryAx</code> via <code>gapDetectorUnary_correct</code> → <code>bfGap_on_bytes</code>, a bitmap <code>native_decide</code> step temporarily sorry'd by a toolchain regression): the function deciding whether a Hamiltonian has a <a href="#mass-gap">mass gap</a> is itself a finite word in an 8-symbol alphabet. The theorem <code>K_hasGap_bounded</code> proves $K(\\texttt{hasGap}) \\le 95$ by explicit construction (the detector AST has length $\\le 95$; the program itself is 102 instructions).</li>
  <li><strong>Undecidability side</strong> — Cubitt, Pérez-García, and Wolf (2015, <a href="https://arxiv.org/abs/1502.04573" target="_blank" rel="noopener">arXiv:1502.04573</a>) showed spectral-gap-hood is undecidable in general. The bit-level description of a Hamiltonian does not determine gap-hood; no algorithm exists. Both results live in PhysProof: the 102-char witness for a specific decidable case, the undecidability theorem for the broad case.</li>
</ul>
<p>These two anchor the project's relationship with <a href="#awareness">AWARENESS</a>: the 102-char witness is the concrete form of A1 (alphabetization closure — the gap-detector is a term of its own alphabet), while the undecidability result is the rebuttal to any naive "bit determines it" pancomputationalism. PhysProof's stance: physical reality does emerge from information, but the emergence is not decidable by a universal algorithm.</p>

<h3 id="kolmogorov">Kolmogorov complexity $K$ <a class="anchor" href="#kolmogorov">¶</a></h3>
<p>For a string $x$ and a universal interpreter $U$, the <em>Kolmogorov complexity</em> $K_U(x)$ is the length of the shortest program $p$ such that $U(p) = x$. The invariance theorem (Li & Vitányi 2019, §2.1) guarantees that changing $U$ only shifts $K$ by an additive constant, so one usually writes $K(x)$ unqualified.</p>
<p>$K$ is not computable in general (there is no algorithm that, given $x$, returns $K(x)$ — Berry's paradox forces this). But individual <em>upper</em> bounds are provable by exhibition: if you can write a $p$ of length $\\ell$ such that $U(p) = x$, you have proved $K(x) \\le \\ell$.</p>
<p>PhysProof uses this concretely. The theorem <code>K_hasGap_bounded</code> in <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code> proves $K(\\mathtt{hasGap}) \\le 95$ by exhibition: the Brainfuck gap-detector AST IS the witness (its length is proved $\\le 95$; the program itself is 102 instructions). The proof body is literally <code>native_decide</code> on the AST length. This is the sharpest quantitative form of Wheeler's <a href="#it-from-bit">it from bit</a> that PhysProof currently carries: a physics question with a concrete 95-bit description on its decidable slice.</p>

<h3 id="wheeler-universe">universe as a computer (Wheeler / Gunkel) <a class="anchor" href="#wheeler-universe">¶</a></h3>
<p>A c.1980 list enumerating 48 readings of the slogan "the universe is a computer" — from serial / parallel / network machines, through the thermodynamics of computation, to frankly philosophical provocations. PhysProof formalizes it in the <code>PhysProof/Wheeler/</code> subtree (8 sorry-free files) and the companion essay at <a href="/wheeler-universe">/wheeler-universe</a>, applying the project's <a href="#honest-count">honest-count</a> discipline: <code>classifyMetaphor</code> sorts all 48 into four buckets — 17 carry a genuine new sorry-free theorem (<em>hasKernel</em>), 9 reuse an existing PhysProof theorem, 11 are honest structural carriers, 11 are frankly philosophical with no tractable formal core — and <code>classifyMetaphor_uses_all_buckets</code> proves the classification is surjective (non-degenerate). The honesty extends to attribution: the popular "Wheeler's list" is <em>not</em> a Wheeler publication — the American Philosophical Society catalogues its creator as Patrick M. Gunkel — so the project tags it a Tier-3 "Wheelerian prompt" and cites Wheeler's genuinely published 1982 <em>The Computer and the Universe</em> where the substance is at stake. Distinct from <a href="#it-from-bit">it from bit</a>, which is the specific BF gap-detector / undecidability pair.</p>

<h3 id="pillar">pillar <a class="anchor" href="#pillar">¶</a></h3>
<p>One of the project's five strategic attack lines, used as a lens on the proof graph — every node can be tinted by which pillar it serves. The pillars (the "Living Proof" strategy in <code>docs/STRATEGY.md</code>) are <strong>Yang-Mills</strong> (the <a href="#mass-gap">mass-gap</a> critical path), <strong>Grand Unified Proof</strong> (the <a href="#gut">SU(5)→Spin(10)</a> universality track — note GUP here means <em>Grand Unified Proof</em>, not the uncertainty principle), <strong>Bootstrap</strong> (the bottom-up <a href="#it-from-bit">it-from-bit</a> chain), <strong>Riemann</strong> (the <a href="#berry-keating">spectral-bridge</a> direction), and <strong><a href="#awareness">AWARENESS</a></strong>. Switching the dashboard graph to the pillar lens bands the nodes by these five and shows a per-pillar narrative.</p>

<h3 id="graph-lenses">layer / track / phase (graph lenses) <a class="anchor" href="#graph-lenses">¶</a></h3>
<p>The three coordinate systems that organize the proof-dependency graph, each selectable as a recoloring lens on the dashboard. <strong>Layer</strong> places a node in the bottom-up-to-top-down stack: Layer 1 Computation (<a href="#brainfuck">BF</a>, Turing, <a href="#kolmogorov">Kolmogorov</a>), Layer 2 the Information bridge (<a href="#landauer">Landauer</a>, <a href="#bekenstein">Bekenstein</a>, <a href="#born-rule">Born rule</a>), Layer 3 Physics (spectral theory, <a href="#wightman">Wightman</a>, <a href="#mass-gap">Yang-Mills</a>). <strong>Track</strong> names the mathematical discipline (A Analysis, B Geometry, C Prerequisites, D Computation, E Information, F Computable, G Pregeometry, H Grand-Unified, V Validation). <strong>Phase</strong> (0–11) is the historical build order. The <a href="#pillar">pillar</a> lens is a fourth, strategy-oriented view. See <code>docs/ARCHITECTURE.md</code>.</p>

<h2>Physics</h2>

<h3 id="landauer">Landauer's principle <a class="anchor" href="#landauer">¶</a></h3>
<p>Every irreversible bit erasure dissipates at least $k_B T \\ln 2$ joules of heat. At room temperature, this is about $3 \\times 10^{-21}$ J per bit. The principle links information theory to thermodynamics: every <code>lake build</code> of PhysProof dissipates real heat, with a lower bound set by the number of bits erased.</p>

<h3 id="bekenstein">Bekenstein bound <a class="anchor" href="#bekenstein">¶</a></h3>
<p>Upper bound on the information $I$ that can be contained in a region of space with radius $R$ and energy $E$:</p>
<p>$$ I \\le \\frac{2\\pi R E}{\\hbar c \\ln 2} $$</p>
<p>Ties information capacity to geometry. PhysProof's Bekenstein-bound module (<code>BekensteinBound.lean</code>, e.g. <code>bekensteinBound_pos</code> / <code>bekenstein_constrains_spectrum</code>) is sorry-free and anchors vertex 1 (weak-gravity bound) of the <a href="#triangle">holographic Triangle</a> alongside Bekenstein-Hawking horizon saturation and the Bousso covariant bound.</p>

<h3 id="wightman">Wightman axioms <a class="anchor" href="#wightman">¶</a></h3>
<p>A rigorous axiomatization of quantum field theory in terms of operator-valued distributions. Four axioms: Poincaré covariance (W2), spectral condition (W3), local commutativity (W4), and a cyclic vacuum. Proving a Yang-Mills field theory exists and has a <a href="#mass-gap">mass gap</a> means constructing a Wightman theory on $\\mathbb{R}^4$ that satisfies all four.</p>

<h3 id="pvm">PVM (projection-valued measure) <a class="anchor" href="#pvm">¶</a></h3>
<p>A map from Borel sets to orthogonal projections on a Hilbert space, satisfying $E(A \\cup B) = E(A) + E(B)$ for disjoint sets. The mathematical machinery behind the spectral theorem — any self-adjoint operator $T$ decomposes as $T = \\int \\lambda \\, dE(\\lambda)$ against its own PVM. Mathlib has the <a href="#cfc">continuous functional calculus</a> but not PVMs directly.</p>

<h3 id="mass-gap">mass gap <a class="anchor" href="#mass-gap">¶</a></h3>
<p>The smallest positive eigenvalue $\\Delta > 0$ of a Hamiltonian. In Yang-Mills theory, a mass gap means the lightest particle has strictly positive mass — explaining why the nuclear force is short-range. Proving $\\Delta > 0$ for quantum Yang-Mills on $\\mathbb{R}^4$ is one of the seven <a href="https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf" target="_blank" rel="noopener">Clay Millennium Prize problems</a>.</p>

<h3 id="spectral-gap">spectral gap <a class="anchor" href="#spectral-gap">¶</a></h3>
<p>Generally: the distance between the smallest eigenvalue of an operator and the next-smallest. For a graph <a href="#laplacian">Laplacian</a> it's $\\lambda_2$, the smallest <em>nonzero</em> eigenvalue, and measures how well-connected the graph is (<a href="#cheeger">Cheeger's inequality</a>). The PhysProof dependency graph has its own spectral gap, separate from the Yang-Mills one it formalizes.</p>

<h3 id="os-reconstruction">OS reconstruction <a class="anchor" href="#os-reconstruction">¶</a></h3>
<p>Osterwalder–Schrader (1973): a set of axioms on Euclidean Schwinger functions (reflection positivity + symmetry + regularity) from which one can reconstruct a <a href="#wightman">Wightman</a> quantum field theory by Wick-rotating time. The standard rigorous route from Euclidean path integrals back to Minkowski-signature physics.</p>

<h3 id="cfc">CFC (continuous functional calculus) <a class="anchor" href="#cfc">¶</a></h3>
<p>For a self-adjoint bounded operator $T$ on a Hilbert space, CFC lets you define $f(T)$ for any continuous function $f : \\sigma(T) \\to \\mathbb{C}$ by $f(T) = \\int f(\\lambda) \\, dE(\\lambda)$ — turning the spectrum into a substrate for real analysis. Mathlib has CFC; PhysProof extends it to <a href="#pvm">PVMs</a> for unbounded operators.</p>

<h3 id="chsh">CHSH inequality <a class="anchor" href="#chsh">¶</a></h3>
<p>Clauser–Horne–Shimony–Holt: a classical bound on correlations between measurements on two particles, $|S| \\le 2$. Quantum mechanics can reach $2\\sqrt{2}$ (Tsirelson's bound). Experiments violating the classical bound rule out local hidden-variable theories. PhysProof's <code>BellTheorem.lean</code> formalizes both bounds sorry-free.</p>
<p><strong>Try it</strong>: the interactive widget at <a href="/chsh">/chsh</a> lets you drag the four measurement angles and watch $S$ move between the classical ceiling at 2 and the Tsirelson ceiling at $2\\sqrt{2}$.</p>

<h3 id="number-operator">number operator $N$ <a class="anchor" href="#number-operator">¶</a></h3>
<p>The operator $N$ whose eigenstates are the occupation-number states $|n\\rangle$ with $N|n\\rangle = n|n\\rangle$ — it counts quanta. In PhysProof it is built as a genuinely <em>unbounded</em> <a href="#diagonal-operator">diagonal operator</a> on $\\ell^2(\\mathbb{N},\\mathbb{C})$ with eigenvalue sequence $\\lambda_n = n$. Its self-adjoint realization $N_{\\max}$ has spectrum $\\sigma(N_{\\max}) = \\{0,1,2,\\dots\\}$ with a <a href="#spectral-gap">spectral gap</a> of exactly $1$ above the ground (vacuum) state — the discrete, bounded-below structure of the quantum harmonic oscillator, derived rather than postulated in <code>DiagonalOperatorSpectrum.lean</code> (sorry-free; the spectrum is axiom-free, while the closure's self-adjointness still invokes <a href="#nelson-analytic-vector">Nelson</a>). This is the recent (sessions 588–605) spectral-arc frontier and the bridge toward physical <a href="#fock-space">Fock space</a>.</p>

<h3 id="point-spectrum">spectrum / point spectrum <a class="anchor" href="#point-spectrum">¶</a></h3>
<p>The <strong>spectrum</strong> $\\sigma(T)$ of an operator is the set of complex $z$ for which $T - z$ fails to have a bounded inverse — the generalization of "eigenvalues" to infinite dimensions. It splits into the <strong>point spectrum</strong> $\\sigma_p(T)$ (genuine eigenvalues: $(T-z)x = 0$ has a nonzero solution), the <strong>continuous spectrum</strong> (where $T-z$ is injective with dense but not full range, so the inverse exists but is unbounded), and the residual spectrum. For the <a href="#number-operator">number operator</a> the spectrum is pure point, $\\sigma_p(N) = \\mathbb{N}$. PhysProof defines all three and reads the point spectrum off the diagonal in the <code>Analysis/UnboundedOperator/</code> subtree.</p>

<h3 id="essential-self-adjointness">essential self-adjointness <a class="anchor" href="#essential-self-adjointness">¶</a></h3>
<p>A symmetric operator $T$ defined on a convenient dense domain (a "core") is <strong>essentially self-adjoint</strong> when its <a href="#operator-closure">closure</a> $\\bar T$ is self-adjoint — equivalently, $T$ has exactly one self-adjoint extension. This is the practical notion in quantum mechanics: you write the Hamiltonian on smooth states where symmetry is obvious, then prove essential self-adjointness to license <a href="#stones-theorem">Stone's theorem</a> (unitary time evolution) and the spectral theorem (a well-defined energy spectrum, hence a <a href="#mass-gap">mass gap</a>). Defined in <code>Analysis/UnboundedOperator/</code>; the general criterion via <a href="#nelson-analytic-vector">analytic vectors</a> is currently a named axiom, not yet a discharged theorem.</p>

<h3 id="ladder-operators">creation &amp; annihilation (ladder) operators <a class="anchor" href="#ladder-operators">¶</a></h3>
<p>The operators that step between particle-number sectors: the <strong>creation</strong> operator $a^\\dagger(f)$ adds a quantum in mode $f$ (raising occupation by one) and the <strong>annihilation</strong> operator $a(f)$ removes one, with the vacuum $|0\\rangle$ annihilated by every $a(f)$. They satisfy the canonical commutation relations (CCR) $[a(f), a^\\dagger(g)] = \\langle f, g\\rangle$ for bosons, or canonical anticommutation relations (CAR, giving Pauli exclusion $a^\\dagger(f)^2 = 0$) for fermions. Their product $a^\\dagger a$ is the <a href="#number-operator">number operator</a>. PhysProof builds them on bosonic / fermionic <a href="#fock-space">Fock space</a> in <code>Physics/QFT/FreeField/</code>.</p>

<h3 id="fock-space">Fock space <a class="anchor" href="#fock-space">¶</a></h3>
<p>The Hilbert space of quantum field theory, accommodating states with <em>any</em> number of particles: $\\mathcal{F}_\\pm(h) = \\bigoplus_n h^{\\otimes_\\pm n}$, the direct sum of symmetric ($+$, bosons) or antisymmetric ($-$, fermions) tensor powers of a one-particle space $h$, starting from the one-dimensional vacuum sector. <a href="#ladder-operators">Creation and annihilation operators</a> move between sectors; the <a href="#number-operator">number operator</a> reads off the sector. PhysProof builds bosonic and fermionic Fock space as genuine Hilbert completions ($\\ell^2$ over the $n$-particle spaces) in <code>Physics/QFT/FreeField/FockSpace.lean</code>.</p>

<h3 id="yang-mills-2d">2D Yang-Mills exact solution <a class="anchor" href="#yang-mills-2d">¶</a></h3>
<p>Yang-Mills theory in two spacetime dimensions is exactly solvable: with no transverse gluon degrees of freedom, the Migdal (1975) heat-kernel formula gives the partition function as a sum over irreducible representations weighted by $\\exp(-g^2 C_2(R)\\, A / 2N)$, and the <a href="#transfer-matrix">transfer-matrix</a> eigenvalues are $\\exp(-g^2 C_2(j)/2)$. The closed-form <a href="#mass-gap">mass gap</a> is $\\Delta = g^2 N / 2$ (for SU(2): $\\Delta = g^2$). PhysProof formalizes the SU(2) Casimir gap, transfer-matrix gap, and mass gap in <code>Physics/QFT/TwoDimensional/YangMills2D.lean</code> — the toy-model benchmark that validates the constructive-QFT machinery before the 4D attack.</p>

<h3 id="jacobson-equation-of-state">Jacobson's equation of state <a class="anchor" href="#jacobson-equation-of-state">¶</a></h3>
<p>Jacobson (1995) showed Einstein's field equations are an <strong>equation of state</strong>: imposing the Clausius relation $\\delta Q = T\\, \\delta S$ on every local Rindler horizon, with the <a href="#bekenstein">Bekenstein</a> entropy-area law, forces the Einstein equations — gravity emerges from information-theoretic thermodynamics rather than being postulated. PhysProof formalizes the structure in <code>Physics/Quantum/JacobsonDerivation.lean</code>: the main theorem <code>jacobson_einstein_from_thermodynamics</code> is structurally complete but currently <em>conditional</em> on the lemma <code>null_determines_tensor</code> (a symmetric tensor vanishing on all null vectors is proportional to the metric), which still carries open <code>sorry</code>s — an honest work-in-progress, not a closed proof.</p>

<h3 id="berry-keating">Berry-Keating / Riemann spectral bridge <a class="anchor" href="#berry-keating">¶</a></h3>
<p>The Berry-Keating conjecture proposes that the imaginary parts of the nontrivial zeros of the Riemann zeta function are the eigenvalues of a self-adjoint operator (heuristically a quantization of the classical Hamiltonian $H = xp$); if such an operator exists, its eigenvalues are real, forcing all zeros onto the critical line $\\mathrm{Re}\\,s = 1/2$ — the Riemann Hypothesis. As Pillar 4 of the strategy, PhysProof plants this as a type signature in <code>PhysProof/Targets/RiemannHypothesis.lean</code>, exploiting the fact that no other proof assistant has the unbounded self-adjoint operators, <a href="#pvm">PVMs</a>, and <a href="#stones-theorem">Stone's theorem</a> needed to even <em>state</em> it. <strong>Honest status:</strong> <code>berryKeatingConjecture</code> is an open <a href="#conditional-form">conditional-form</a> sorry (it takes the operator's existence as a hypothesis); its <code>_unconditional</code> companion is discharged only against a registered <a href="#mathlib-debt">Mathlib-debt</a> axiom — a stated signature, not a proof of RH.</p>

<h3 id="hawking-area-theorem">Hawking area theorem <a class="anchor" href="#hawking-area-theorem">¶</a></h3>
<p>Hawking's 1971 theorem: the total surface area of black-hole event horizons in a classical spacetime obeying the (null/weak) energy condition is non-decreasing in time — when two black holes merge, $A_{\\text{final}} \\ge A_1 + A_2$. It is the classical-geometry shadow of the second law and the basis of <a href="#bekenstein-hawking-entropy">Bekenstein-Hawking entropy</a> $S = A/4$. PhysProof witnesses it observationally in <code>Foundations/Holography/AreaTheorem.lean</code>: since horizon area scales as $M^2$, the GW150914 merger (LIGO-Virgo 2016: $36 + 29 \\to 62.2\\,M_\\odot$) gives $62.2^2 > 36^2 + 29^2$, proved sorry-free and axiom-free by <code>norm_num</code>. It is the dynamic companion to the static <a href="#bekenstein">Bekenstein</a>-<a href="#bousso">Bousso</a> holographic module.</p>

<h3 id="bekenstein-hawking-entropy">Bekenstein-Hawking entropy ($S = A/4$) <a class="anchor" href="#bekenstein-hawking-entropy">¶</a></h3>
<p>The entropy of a black hole equals one quarter of its event-horizon area in Planck units: $S_{\\text{BH}} = A/4$ (with constants restored, $S = k_B c^3 A/(4 G\\hbar)$). A black hole carries the maximum entropy of any object of its size — the saturating case of the <a href="#bekenstein">Bekenstein bound</a> — and is the value loop quantum gravity must reproduce to fix the <a href="#barbero-immirzi">Barbero-Immirzi parameter</a>. In PhysProof the factor $1/4$ is the geometric through-line of the holographic <a href="#triangle">Triangle</a>, and the <a href="#holographic-entropy">Ryu-Takayanagi</a> generalization $S = A/(4G)$ is anchored in <code>Targets/HolographicEntropy.lean</code>. The <a href="#hawking-area-theorem">area theorem</a> is its basis: entropy can only increase because area can only increase.</p>

<h3 id="quantum-speed-limit">quantum speed limit (Margolus-Levitin / Mandelstam-Tamm) <a class="anchor" href="#quantum-speed-limit">¶</a></h3>
<p>A lower bound on the time a quantum state needs to evolve into an orthogonal (perfectly distinguishable) state. Two complementary forms: <strong>Mandelstam-Tamm</strong> (1945) bounds it by the energy spread $\\Delta E$, namely $\\tau \\ge \\pi\\hbar/(2\\,\\Delta E)$; <strong>Margolus-Levitin</strong> (1998) bounds it by the mean energy above the ground state, $\\tau \\ge \\pi\\hbar/(2\\langle E\\rangle)$, equivalently $\\langle E\\rangle\\,\\tau \\ge \\pi\\hbar/2$ (dimensionless $\\ge \\pi/2 \\approx 1.5708$); the true limit is the larger of the two. It is the "speed" premise of the <a href="#ultimate-laptop">ultimate laptop</a> and a through-line of the info-thermodynamic <a href="#triangle">Triangle</a>. PhysProof anchors the coefficient in <code>Validation/QuantumSpeedLimitTest.lean</code> and the inequality in <code>Foundations/InformationThermodynamics/MargolusLevitin.lean</code>. <strong>Honest status:</strong> the structural inequality is <em>discharged against</em> a named <a href="#mathlib-debt">Mathlib-debt</a> axiom (Stone + functional calculus for unbounded Hamiltonians), not proved from scratch.</p>

<h3 id="ultimate-laptop">ultimate laptop (Lloyd) <a class="anchor" href="#ultimate-laptop">¶</a></h3>
<p>Seth Lloyd's 2000 synthesis of the physical limits to computation: a 1-kg, 1-litre device using all of its rest energy can perform at most $2mc^2/(\\pi\\hbar) \\approx 5.4\\times10^{50}$ logical operations per second on at most \${\\sim}10^{31}$ bits. It bundles three bounds — the <a href="#quantum-speed-limit">Margolus-Levitin</a> speed limit (energy limits speed), the <a href="#bekenstein">Bekenstein</a> bound (entropy limits memory), and <a href="#landauer">Landauer</a>'s cost (erasure costs energy) — into one envelope. Compressed to its Schwarzschild radius the same kilogram is a fully serial black-hole computer with the same op-rate but far fewer bits. PhysProof's <code>Foundations/InformationThermodynamics/UltimateLaptop.lean</code> carries the canonical numeric witness sorry-free and axiom-free (all facts close by <code>norm_num</code> on the 1-kg / 1-L instance).</p>

<h3 id="wick-rotation">Wick rotation <a class="anchor" href="#wick-rotation">¶</a></h3>
<p>The analytic continuation from real (Minkowski) time $t$ to imaginary time $\\tau$ via $t \\to -i\\tau$, converting the oscillatory path integral $\\int e^{iS}$ into the convergent Euclidean integral $\\int e^{-S_E}$. It is the inverse direction of <a href="#os-reconstruction">OS reconstruction</a>: Wick rotation goes Minkowski→Euclidean; OS reconstruction comes back. Crucially for the <a href="#mass-gap">mass gap</a>, the Euclidean two-point function decays as $e^{-\\Delta\\tau}$, turning a hard spectral condition into a tractable correlation-decay estimate — the load-bearing move of the constructive-QFT pipeline. Scaffolded in <code>Physics/QFT/Constructive/</code> (the two-point compatibility step is a named placeholder axiom).</p>

<h2>Graph and information theory</h2>

<h3 id="laplacian">Laplacian <a class="anchor" href="#laplacian">¶</a></h3>
<p>For a graph with adjacency matrix $A$ and degree matrix $D$ (diagonal, with $D_{ii}$ = degree of node $i$), the Laplacian is</p>
<p>$$ L = D - A $$</p>
<p>Its eigenvalues encode graph structure: number of zero eigenvalues = number of connected components; smallest nonzero eigenvalue ($\\lambda_2$) = <a href="#spectral-gap">spectral gap</a>.</p>

<h3 id="density-matrix">density matrix <a class="anchor" href="#density-matrix">¶</a></h3>
<p>A positive semidefinite matrix $\\rho$ with $\\text{tr}(\\rho) = 1$, representing a quantum state (pure or mixed). Density matrices generalize state vectors to statistical mixtures. Turning a graph <a href="#laplacian">Laplacian</a> into a density matrix via $\\rho = L / \\text{tr}(L)$ lets you apply quantum-information tools (like <a href="#vn-entropy">von Neumann entropy</a>) to classical graphs.</p>

<h3 id="vn-entropy">von Neumann entropy <a class="anchor" href="#vn-entropy">¶</a></h3>
<p>$$ S(\\rho) = -\\text{tr}(\\rho \\log \\rho) $$</p>
<p>The quantum analogue of Shannon entropy, measured in bits (using $\\log_2$). For a normalized graph Laplacian, high entropy means the graph's connectivity is spread across many independent modes; low entropy means a few modes dominate (clumpy, brittle structure).</p>

<h3 id="quantum-darwinism">quantum Darwinism <a class="anchor" href="#quantum-darwinism">¶</a></h3>
<p>Zurek's account of the quantum-to-classical transition: a fact becomes classical (objective, agreed-upon by many observers) when the environment contains many redundant copies of it. On the PhysProof proof graph, a definition becomes "classical" when many other modules depend on it — the more witnesses, the more load-bearing it is.</p>

<h3 id="redundancy">redundancy R <a class="anchor" href="#redundancy">¶</a></h3>
<p>For a node $v$ in the dependency graph,</p>
<p>$$ R(v) = \\left| \\{ u : v \\in \\text{blockedBy}(u) \\} \\right| $$</p>
<p>— the count of modules that depend on $v$. High $R$ means the node is structurally load-bearing; low $R$ means it's a leaf. Nodes with $R \\ge 5$ are called <strong>classical</strong> (in the <a href="#quantum-darwinism">quantum-Darwinism</a> sense).</p>

<h3 id="cheeger">Cheeger inequality <a class="anchor" href="#cheeger">¶</a></h3>
<p>Connects the <a href="#spectral-gap">spectral gap</a> of a graph Laplacian to its worst-case bottleneck:</p>
<p>$$ \\tfrac{1}{2}\\lambda_2 \\le h(G) \\le \\sqrt{2 \\lambda_2} $$</p>
<p>where $h(G)$ is the minimum edge-cut ratio. A large spectral gap means no single dependency can cripple the graph. Useful for reasoning about proof-graph resilience.</p>

<h2>Data sources</h2>

<h3 id="pdg">PDG <a class="anchor" href="#pdg">¶</a></h3>
<p>The Particle Data Group (<a href="https://pdg.lbl.gov/" target="_blank" rel="noopener">pdg.lbl.gov</a>) publishes the <em>Review of Particle Physics</em>, the canonical reference for particle masses, widths, branching ratios, and fundamental constants. <code>ParticleZooTest.lean</code> encodes PDG 2024 values as formal theorems; the dashboard's "validated" pill checks whether PhysProof's formal bounds clear the real measurements.</p>

<h3 id="codata">CODATA <a class="anchor" href="#codata">¶</a></h3>
<p>Committee on Data for Science and Technology — publishes evaluated values of fundamental constants ($c$, $\\hbar$, $G$, $k_B$, fine structure constant, etc.) approximately every four years. <code>FundamentalConstantsTest.lean</code> encodes CODATA 2022 values and proves, for example, the $3.1\\sigma$ shift in the fine structure constant between the 2018 and 2022 tables.</p>

<h3 id="arxiv">arXiv <a class="anchor" href="#arxiv">¶</a></h3>
<p>The preprint server at <a href="https://arxiv.org/" target="_blank" rel="noopener">arxiv.org</a>. Many PhysProof validation files cite an arXiv ID directly — e.g., the Cubitt–Pérez-García–Wolf spectral-gap undecidability result at arXiv:1502.04573 — tying the Lean theorem to the original paper's measurement or bound.</p>

<h2>Autopilot &amp; operations</h2>

<h3 id="build-queue">build-queue <a class="anchor" href="#build-queue">¶</a></h3>
<p>The in-house construction backlog (<code>make build-queue</code>) of mathematics PhysProof will build itself, in priority order, per the <a href="#charter">Yang-Mills Construction Charter</a>. It replaces the older "Mathlib-blocked" framing: when a proof needs infrastructure Mathlib lacks, that gap is a build-queue item to construct here, not an upstream dependency to wait on. When the <a href="#attackable-sorry">attackable-sorry</a> pool is dry, build-queue construction is the default work.</p>

<h3 id="charter">Yang-Mills Construction Charter <a class="anchor" href="#charter">¶</a></h3>
<p>The session-397 commitment (<code>docs/YANG-MILLS-CONSTRUCTION.md</code>) that PhysProof builds <em>every</em> layer of constructive 4-D QFT mathematics in-house — a 15-layer stack, ~100k LOC aggregate — regardless of Mathlib status. Mathlib is a peer, not an upstream; "the Clay Prize has no Mathlib clause." Read it before classifying any sorry as "Mathlib-blocked": on the YM road there are no Mathlib blockers, only <a href="#build-queue">build-queue</a> items.</p>

<h3 id="mathlib-debt">Mathlib-debt <a class="anchor" href="#mathlib-debt">¶</a></h3>
<p>The registry of axioms each tagged with a target PhysProof file, an estimated LOC, and a <a href="#charter">charter</a> layer — the in-house construction each axiom will be discharged against (not parked on a Mathlib PR queue). Surfaced in <code>#print axioms</code> and the dashboard axiom ledger so the cost of every assumed result is visible.</p>

<h3 id="axiom-discharge">axiom-discharge <a class="anchor" href="#axiom-discharge">¶</a></h3>
<p>Closing a theorem whose body is a single invocation of a named project axiom (<code>theorem foo ... := foo_axiom args</code>). Detected by <code>detect-axiom-discharge.py</code> and classified as the <a href="#proof-kind">axiom-discharged</a> proof-kind (68 of the 812 done as of s588) — kept separate from <span class="pill-legend good">genuine</span> so the headline count never conflates "assumed via a tracked axiom" with "proved." A capstone discharged this way carries an honest <code>*_unconditional</code> <a href="#witness-depth">witness-depth</a> companion. Distinct from a <em>circular</em> discharge, where the axiom IS the conclusion verbatim (a core-principle violation).</p>

<h3 id="exfalso">exfalso (vacuous close) <a class="anchor" href="#exfalso">¶</a></h3>
<p>Closing a goal by deriving it from a false or unsatisfiable hypothesis (<code>False</code> implies anything). It yields no information — the theorem is true only because its premises can never hold. Detected by <code>detect-exfalso-vacuous.py</code> and classified <span class="pill-legend bad">vacuous</span>. PhysProof's policy: use <code>exfalso</code> only on a <em>genuine</em> contradiction; otherwise leave a <code>sorry</code>.</p>

<h3 id="supersession">supersession <a class="anchor" href="#supersession">¶</a></h3>
<p>The comprehensive session-start command (<code>make supersession</code>): full build + <a href="#honest-count">honest-count</a> scan + <a href="#integrity">22-dimension integrity audit</a> + difficulty recalibration + dashboard regeneration (references, node graph, narratives, experiment benchmark, universe metrics) + briefing. The heavier sibling of <code>make session</code>; its close-out counterpart is <code>make superend</code>.</p>

<h3 id="testable-prediction">TestablePrediction <a class="anchor" href="#testable-prediction">¶</a></h3>
<p>The <code>Validation/</code> scaffold that makes an empirical benchmark a <em>theorem</em>, not a test: a measurement (value ± uncertainty) + a theoretical bound + a machine-checked consistency proof (interval ⊆ bound) + a Popper falsifier + a cross-reference. 198 such experiments across 56 files (196 pass, 2 fail) ground the formal work against <a href="#pdg">PDG</a> 2024 / <a href="#codata">CODATA</a> 2022. See <code>docs/VALIDATION-AS-PROOF.md</code>.</p>

<h3 id="tetrahedron">Tetrahedron <a class="anchor" href="#tetrahedron">¶</a></h3>
<p>A <a href="#triangle">Triangle</a> plus a fourth <em>operational</em> vertex that plays a distinct role from the three theoretical siblings — an empirical or calibration anchor. The three families each have one: Moreva 2014 visibility (info-thermodynamic), GW150914 dynamic formation (holographic), and the <a href="#barbero-immirzi">Barbero-Immirzi</a> parameter (pregeometric).</p>

<h3 id="confidence">file confidence <a class="anchor" href="#confidence">¶</a></h3>
<p>A per-file quality score from 1 to 100 — how strongly a file's declarations would survive expert scrutiny as honest, physically meaningful, kernel-checked mathematics. It is an Opus-judged rating over eight axes: <a href="#honest-count">honest-count</a>, open-sorry health, <a href="#mathlib-debt">axiom</a> level, statement integrity, <a href="#contagion">contagion</a>, physical realism, <a href="#witness-depth">witness depth</a>, and documentation. It is a wider lens than <a href="#proof-kind">proof-kind</a>, which is a kernel-level signal about a single proof: a genuine proof of a shaky statement can score high on proof-kind and low on confidence. Each rated node shows a color-banded badge (green ≥ 75 / amber 41–74 / red ≤ 40); generated by parallel rater agents into <code>.file-confidence.json</code>. See <code>PROTOCOLS.md</code> § File Confidence Rating.</p>

<h3 id="heartbeat">heartbeat <a class="anchor" href="#heartbeat">¶</a></h3>
<p>An hourly first-person reflection the project writes once per hour of session time: a short prose note on what happened, what it noticed about its own process, and what it is wondering — often with a hand-authored inline SVG diagram. Heartbeats live in <code>heartbeats.md</code> (the single source of truth), render on the dashboard's HEARTBEATS frame and the Claude.Nature modal (via <code>extract-heartbeats.py</code> → <code>/api/heartbeats</code>), and are also published as an RSS feed. They are the qualitative counterpart to the header's quantitative stats — the legible, self-reflective trace that is the introspective half of the project's own <a href="#awareness">AWARENESS</a> subject matter.</p>

<h3 id="trust-weighted">trust-weighted count <a class="anchor" href="#trust-weighted">¶</a></h3>
<p>The headline "proved" total after each <a href="#proof-kind">proof-kind</a> bucket is discounted by how much real work it does: <span class="pill-legend good">genuine</span> proofs count in full, while <a href="#axiom-discharge">axiom-discharged</a>, <a href="#conditional-form">specified</a>, and <a href="#exfalso">vacuous</a> closes count fractionally. The dashboard renders it as a segmented <em>trust bar</em> — each done-kind a colored block, the discounted part hatched, the un-hatched area the trust-weighted total — plus a ratio (trust-weighted / raw headline). It is the project's deliberate refusal to let the kernel's token-count flatter the <a href="#honest-count">honest count</a>.</p>

<h3 id="universe-metrics">universe metrics <a class="anchor" href="#universe-metrics">¶</a></h3>
<p>The family of self-referential scalars the dashboard computes <em>about itself</em>, live from its own proof-dependency graph and recomputed every session: the electrical energy per proof (per-session budget / proof rate, reported as a multiple of the <a href="#landauer">Landauer</a> floor), the algebraic connectivity $\\lambda_2$ (Fiedler value of the graph <a href="#laplacian">Laplacian</a>), the <a href="#vn-entropy">von Neumann entropy</a> $S_{\\text{vN}}$ of the graph, and a quantum-Darwinism <a href="#redundancy">redundancy</a> reading. The point is reflexive: the project runs the same operation its own Lean files define (e.g. <code>vonNeumannEntropy</code> from <code>QuantumDarwinism/DensityOperator.lean</code>) on the graph that <em>contains</em> those files — a formalization measuring itself with a ruler it certified. Computed by <code>compute-universe-metrics.py</code>.</p>

<h3 id="live-feed">live feed / emission events <a class="anchor" href="#live-feed">¶</a></h3>
<p>The dashboard's real-time activity stream: as a session runs it emits typed events (via <code>scripts/emit.sh</code>) — <code>proved</code>, <code>discovery</code>, <code>pivot</code>, <code>calibration</code>, <code>counterexample</code>, <code>compliance</code>, <code>session_end</code>, and more — that render in the LIVE FEED view, drive the INSIGHTS extraction, and stamp the header's "last activity" pill. The aim is a legible, timestamped trace of what the autopilot is doing, rather than only a final commit. Event types and examples are documented in <code>docs/DASHBOARD-GUIDE.md</code>.</p>

<h3 id="contagion">contagion <a class="anchor" href="#contagion">¶</a></h3>
<p>The transitive poisoning of a declaration by an upstream <a href="#sorry-db">sorry</a> it depends on. A sorry in a <em>definition body</em> is especially dangerous: it silently taints every downstream use with no visible <code>sorry</code> token at the use site (the same mechanism behind the <a href="#it-from-bit">it-from-bit</a> entry's "transitive sorryAx"). PhysProof tracks two closures — <code>.contagion-db</code> (source-level chains) and <code>.kernel-sorry-db</code> (the full <code>collectAxioms</code> transitive closure) — and reports both via <code>make contagion</code>; contagion is also one of the eight <a href="#confidence">file-confidence</a> axes. The policy is to use <code>opaque</code> or <code>axiom</code>, never <code>def ... := sorry</code>, when the value matters downstream.</p>

<h3 id="integrity">integrity audit <a class="anchor" href="#integrity">¶</a></h3>
<p>The standing self-audit that keeps every other number on the dashboard honest: a battery of checks (<code>make integrity</code> runs 24 standalone targets, reported as 22 audit dimensions) covering vacuity, circularity, <a href="#conditional-form">conditional-form</a>, <a href="#axiom-discharge">axiom-discharge</a>, <a href="#contagion">contagion</a>, doc-freshness, glossary-link drift, and more. Run in parallel waves at session start and re-run at close-out; the node inspect panel surfaces per-file "Audit findings". Full detail in <code>docs/AUDIT-PROTOCOL.md</code>. (Count note: the old "23-dimension" branding was retired in s580 — say 22 reported dimensions or 24 make-targets, never 23.)</p>

<h3 id="calibration">difficulty calibration <a class="anchor" href="#calibration">¶</a></h3>
<p>The feedback loop that corrects each <a href="#sorry-db">sorry</a>'s difficulty rating against reality. Sessions consistently mis-rate difficulty (TRIVIAL sorrys turn out HARD, HARD ones fall in 30 lines), so after each attempt <code>calibrate-difficulty.py</code> (<code>make calibrate</code>) compares the estimated difficulty to the actual outcome and records an accuracy score. The node inspect panel shows this as an "NN% accurate" calibration dot; the goal is honest <a href="#effort-protocol">priority-ranking</a> rather than estimates that drift from experience.</p>

<h2>Physics &amp; information theory (extended)</h2>

<h3 id="stones-theorem">Stone's theorem <a class="anchor" href="#stones-theorem">¶</a></h3>
<p>The correspondence between (unbounded) self-adjoint operators H and strongly-continuous one-parameter unitary groups U(t) = exp(−iHt): every such group has a unique self-adjoint generator and vice versa. The bridge from a Hamiltonian to time evolution; a backbone of the unbounded-operator library and the <a href="#wightman">Wightman</a> reconstruction. The s498 AnalyticOrbit chain (40 lemmas) builds its analytic-vector isometry layer.</p>

<h3 id="lattice-gauge">lattice gauge theory <a class="anchor" href="#lattice-gauge">¶</a></h3>
<p>Discretizing a gauge field onto a finite lattice (the Wilson action) so the path integral is well-defined, then taking the spacing a → 0. The Clay-endorsed constructive route to the <a href="#mass-gap">mass gap</a>: gauge invariance is exact at every spacing (proved), and Poincaré covariance is recovered in the continuum limit via <a href="#os-reconstruction">OS reconstruction</a>.</p>

<h3 id="transfer-matrix">transfer matrix <a class="anchor" href="#transfer-matrix">¶</a></h3>
<p>The operator that evolves a lattice system by one time slice; the logarithm of the ratio of its two largest eigenvalues is the lattice <a href="#mass-gap">mass gap</a>. Reduces "does a gap exist?" to a spectral-gap question about a single operator — the mechanism behind the proved 2-D SU(N) exact solution (Δ = g²N/2).</p>

<h3 id="reflection-positivity">reflection positivity <a class="anchor" href="#reflection-positivity">¶</a></h3>
<p>The Osterwalder-Schrader axiom (OS3) guaranteeing that a Euclidean field theory reconstructs to a genuine Hilbert space with a positive-definite inner product — the condition that makes <a href="#os-reconstruction">OS reconstruction</a> produce real quantum mechanics rather than a formal artifact.</p>

<h3 id="cluster-expansion">cluster expansion / KP criterion <a class="anchor" href="#cluster-expansion">¶</a></h3>
<p>A convergent series expansion of the lattice partition function into "polymers"; the Kotecký-Preiss (KP) criterion is the convergence condition. The analytic machinery that proves correlations decay exponentially (hence a gap) in the strong-coupling regime of the constructive pipeline.</p>

<h3 id="renormalization-group">renormalization group / asymptotic freedom <a class="anchor" href="#renormalization-group">¶</a></h3>
<p>Block-spin RG coarse-grains short-distance degrees of freedom and tracks how the coupling "runs" with scale. For 4-D Yang-Mills the coupling runs to zero at short distance (asymptotic freedom) — the property (with the 2^(4k) link cancellation, "why d=4 works") that makes the continuum limit controllable.</p>

<h3 id="constructor-theory">constructor theory <a class="anchor" href="#constructor-theory">¶</a></h3>
<p>Deutsch &amp; Marletto's reframing of physics in terms of which <em>tasks</em> are possible vs impossible, rather than trajectories and initial conditions. PhysProof restates the mass gap as an impossibility ("creating a sub-Δ particle from the vacuum is an impossible task") and uses copyability to distinguish classical from quantum information media.</p>

<h3 id="brainfuck">Brainfuck / BF <a class="anchor" href="#brainfuck">¶</a></h3>
<p>A minimal 8-symbol Turing-complete language. PhysProof's 102-character BF program decides whether a finite spectrum has a gap (its <a href="#kolmogorov">Kolmogorov</a> complexity is bounded: K(hasGap) ≤ 95), making it the concrete witness for <a href="#it-from-bit">it from bit</a> and for A1 of <a href="#awareness">AWARENESS</a>.</p>

<h3 id="solomonoff">Solomonoff prior <a class="anchor" href="#solomonoff">¶</a></h3>
<p>The universal prior over computable hypotheses: a string's probability is summed over the programs that output it, weighted by 2 to the minus their length — short descriptions are more probable. PhysProof proves its dominance over computable measures (<code>solomonoff_dominance</code>) and uses it as one route to the <a href="#born-rule">Born rule</a>.</p>

<h3 id="kraft">Kraft inequality <a class="anchor" href="#kraft">¶</a></h3>
<p>The constraint that, for any prefix-free code, the sum over codewords of 2 to the minus their length is ≤ 1. The combinatorial backbone of the algorithmic-probability bounds (it makes the <a href="#solomonoff">Solomonoff</a> sum a sub-probability) and of <a href="#kolmogorov">Kolmogorov</a> coding arguments.</p>

<h3 id="born-rule">Born rule <a class="anchor" href="#born-rule">¶</a></h3>
<p>The quantum measurement postulate p = |ψ|²: outcome probabilities are squared amplitudes. Usually assumed; PhysProof derives it two ways — from <a href="#solomonoff">algorithmic probability</a> and from Zurek's envariance (a symmetry of entangled states) — connecting probability to information rather than positing it.</p>

<h3 id="bell-theorem">Bell's theorem / Tsirelson bound <a class="anchor" href="#bell-theorem">¶</a></h3>
<p>No local-hidden-variable model can reproduce quantum correlations: any such model obeys the <a href="#chsh">CHSH</a> bound S ≤ 2, while quantum mechanics reaches S = 2√2 (the Tsirelson bound). Proved sorry-free in PhysProof. It is load-bearing for <a href="#it-from-bit">it from bit</a>: Wheeler's "bit" is a measurement outcome <em>created</em> by measurement, not a pre-existing hidden value — ruling out the Zuse-cellular-automaton misreading.</p>

<h3 id="pregeometry">pregeometry <a class="anchor" href="#pregeometry">¶</a></h3>
<p>Wheeler's program in which spacetime geometry itself is <em>emergent</em> from a more primitive, pre-metric structure (bits, relations, networks) — "law without law." PhysProof formalizes several substrates: <a href="#causal-set">causal sets</a>, <a href="#regge">Regge calculus</a>, spin networks, and tensor networks, each with a continuum-limit statement.</p>

<h3 id="causal-set">causal set <a class="anchor" href="#causal-set">¶</a></h3>
<p>A model of spacetime as a locally-finite partial order: the only data is which events causally precede which, and each causal relation is one bit. Continuous Lorentzian geometry is recovered via a faithful (sprinkling) embedding. Formalized in Lean using Mathlib's <code>LocallyFiniteOrder</code> — a project first.</p>

<h3 id="regge">Regge calculus <a class="anchor" href="#regge">¶</a></h3>
<p>Discrete general relativity on a simplicial complex: curvature is concentrated as a "deficit angle" at each hinge, and the Regge action converges to the Einstein-Hilbert action as the triangulation is refined. The discrete-geometry leg of the <a href="#pregeometry">pregeometry</a> program.</p>

<h3 id="lcqft">LCQFT <a class="anchor" href="#lcqft">¶</a></h3>
<p>Locally covariant quantum field theory (Brunetti-Fredenhagen-Verch): a QFT presented as a functor from a category of spacetimes (Loc) to a category of observable algebras (Obs), so background independence is encoded categorically. Extends the Haag-Kastler axioms to curved spacetime; first formalization in a proof assistant.</p>

<h3 id="wheeler-dewitt">Wheeler-DeWitt equation <a class="anchor" href="#wheeler-dewitt">¶</a></h3>
<p>The canonical quantum-gravity constraint HΨ = 0: the wavefunction of the universe is annihilated by the Hamiltonian, so there is no external time parameter (the "problem of time"). PhysProof formalizes the minisuperspace version and connects it to dimensional emergence.</p>

<h3 id="holographic-entropy">Ryu-Takayanagi / holographic entropy <a class="anchor" href="#holographic-entropy">¶</a></h3>
<p>The holographic formula that a boundary region's entanglement entropy equals the area of a minimal bulk surface divided by 4G — geometry from entanglement. Paired with the <a href="#bousso">Bousso</a> covariant entropy bound, these anchor the Holographic <a href="#triangle">Triangle</a> family (shared constant 1/4).</p>

<h3 id="bousso">Bousso bound <a class="anchor" href="#bousso">¶</a></h3>
<p>The covariant entropy bound: the entropy crossing a light-sheet emanating from a surface is ≤ its area / 4G. The most general form of the <a href="#bekenstein">Bekenstein</a>-type holographic limit, and the "covariant" vertex of the Holographic Triangle.</p>

<h3 id="barbero-immirzi">Barbero-Immirzi parameter <a class="anchor" href="#barbero-immirzi">¶</a></h3>
<p>A dimensionless constant in loop quantum gravity fixed by matching the LQG black-hole entropy to the Bekenstein-Hawking value. It is the operational/calibration fourth vertex of the Pregeometric <a href="#tetrahedron">Tetrahedron</a>.</p>

<h3 id="gut">GUT / grand unification <a class="anchor" href="#gut">¶</a></h3>
<p>Grand Unified Theory: the Standard Model gauge group embeds into a single simple group, SU(5) → Spin(10), with one Spin(10) spinor representation holding exactly one fermion generation. PhysProof formalizes the embeddings, <a href="#anomaly">anomaly cancellation</a>, symmetry breaking, and coupling unification.</p>

<h3 id="anomaly">anomaly cancellation <a class="anchor" href="#anomaly">¶</a></h3>
<p>A quantum gauge theory is consistent only if its chiral gauge anomalies sum to zero. That the Standard Model's anomalies cancel generation-by-generation is a nontrivial consistency condition — proved in PhysProof's <a href="#gut">GUT</a> track.</p>

<h3 id="lean4lean">Lean4Lean <a class="anchor" href="#lean4lean">¶</a></h3>
<p>Carneiro 2024's reimplementation of the Lean 4 kernel <em>in Lean itself</em>, proved correct and run competitively. It anchors the <a href="#bootstrap">bootstrap</a>'s trust: the type checker verifying PhysProof is itself a machine-verified program, so the self-referential loop has checked trust at every link. PhysProof ports its core types and runs <code>lean4checker</code> (its executable frontend) every session.</p>

<h3 id="bootstrap">digital-physics bootstrap <a class="anchor" href="#bootstrap">¶</a></h3>
<p>The project's self-referential capstone: the proof that physics is computation is <em>itself</em> a physical computation (the Lean kernel type-checking it is a physical process whose spectral properties are <a href="#it-from-bit">BF-computable</a>). The capstone theorem <code>universe_is_typechecker</code> has no <em>direct</em> sorry but inherits one <em>transitive</em> <code>sorryAx</code> (it closes its final clause with <code>exact it_from_bit</code>; the file's axiom trace reads &ldquo;sorryAx (from it_from_bit) + propext, Quot.sound, Classical.choice&rdquo;); <a href="#lean4lean">Lean4Lean</a> supplies the verified kernel it leans on.</p>

<h3 id="diagonal-operator">diagonal / multiplication operator on $\\ell^2$ <a class="anchor" href="#diagonal-operator">¶</a></h3>
<p>Given a real sequence $\\lambda : \\mathbb{N} \\to \\mathbb{R}$, the diagonal operator $D$ acts coordinatewise as $(Dx)_k = \\lambda_k x_k$ on $\\ell^2(\\mathbb{N},\\mathbb{C})$. When the $\\lambda_k$ are unbounded (e.g. $\\lambda_n = n$ for the <a href="#number-operator">number operator</a>) so is $D$, so it lives only on a dense domain. PhysProof reads its <a href="#point-spectrum">point spectrum</a> straight off the diagonal — $\\sigma_p(D) = \\{\\lambda_k\\}$ — and, for the self-adjoint maximal realization $D_{\\max}$, proves the full spectrum $\\sigma(D_{\\max}) = \\overline{\\{\\lambda_k\\}}$ via an explicit bounded <a href="#resolvent">resolvent</a> $\\mathrm{diag}(1/(\\lambda_k - z))$. Anchor: <code>DiagonalOperatorSpectrum.lean</code> (sorry-free; spectrum axiom-free). The project's first genuinely unbounded concrete operator with a fully worked spectrum.</p>

<h3 id="resolvent">resolvent &amp; resolvent set <a class="anchor" href="#resolvent">¶</a></h3>
<p>For $z$ not in the <a href="#point-spectrum">spectrum</a> of $T$, the <strong>resolvent</strong> is the bounded inverse $R(z) = (T - z)^{-1}$; the set of such $z$ is the <strong>resolvent set</strong> $\\rho(T)$, the open complement of the spectrum. The resolvent turns spectral questions into the behaviour of an explicit bounded operator. In PhysProof's diagonal case the resolvent is itself diagonal, $R(z) = \\mathrm{diag}\\!\\left(1/(\\lambda_k - z)\\right)$, bounded by $1/\\mathrm{dist}(z, \\overline{\\{\\lambda_k\\}})$ — the construction that pins down $\\sigma(N_{\\max}) = \\mathbb{N}$ in <code>DiagonalOperatorSpectrum.lean</code> (axiom-free).</p>

<h3 id="nelson-analytic-vector">Nelson's analytic-vector theorem <a class="anchor" href="#nelson-analytic-vector">¶</a></h3>
<p>Nelson (1959): a symmetric operator $T$ with a <em>dense</em> set of <strong>analytic vectors</strong> — vectors $x$ for which $\\sum \\|T^n x\\|\\, t^n / n!$ has positive radius of convergence — is <a href="#essential-self-adjointness">essentially self-adjoint</a>. It is the textbook route to upgrade a Hamiltonian on a core to a genuine self-adjoint operator. In PhysProof (<code>Analysis/UnboundedOperator/AnalyticVector.lean</code>) the criterion is currently a named axiom, <code>nelson_analytic_vector_ess_self_adjoint_axiom</code> — a principled in-house <a href="#build-queue">build-queue</a> target (~300–500 LOC of power-series + closability machinery), not yet discharged. The diagonal / number operator's <em>spectrum</em> is proved axiom-free; only its closure's self-adjointness leans on this axiom.</p>

<h3 id="operator-closure">operator closure <a class="anchor" href="#operator-closure">¶</a></h3>
<p>An unbounded operator is <strong>closed</strong> when its graph $\\{(x, Tx)\\}$ is closed in $H \\times H$; it is <strong>closable</strong> when the closure of its graph is still single-valued (a function), and the resulting operator $\\bar T$ is its <strong>closure</strong>. Closing a symmetric core operator is the step that makes the spectral theorem applicable. PhysProof proves the <a href="#diagonal-operator">diagonal operator</a> is closable by an elementary limit argument (no <a href="#nelson-analytic-vector">Nelson</a> axiom) and identifies its closure with the explicit maximal multiplication operator $D_{\\max}$.</p>

<h2 id="changelog-heading">Changelog</h2>

<p style="color:var(--fg-dim);font-size:12px;margin:0 0 0.9rem">Entries added to this glossary, newest first. The project's autonomous session loop batches commits, so calendar dates cluster around a small number of landing days; ordering is the reliable signal, not the date.</p>

<div id="changelog" class="changelog-cards">
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Session 605</span>
      <span class="cl-when">+28 entries · 7 fixes</span>
    </header>
    <div class="cl-body">
      <p><strong>Completeness audit + honesty pass.</strong> Added the operator-theory / spectral cluster from the s588&ndash;605 arc (<a href="#number-operator">number operator</a>, <a href="#diagonal-operator">diagonal operator</a>, <a href="#point-spectrum">spectrum / point spectrum</a>, <a href="#resolvent">resolvent</a>, <a href="#essential-self-adjointness">essential self-adjointness</a>, <a href="#operator-closure">operator closure</a>, <a href="#nelson-analytic-vector">Nelson analytic vector</a>, <a href="#ladder-operators">ladder operators</a>, <a href="#fock-space">Fock space</a>); the missing strategy pillars and headline deliverables (<a href="#berry-keating">Berry-Keating / Riemann</a>, <a href="#wheeler-universe">universe as a computer</a>, <a href="#yang-mills-2d">2D Yang-Mills</a>, <a href="#jacobson-equation-of-state">Jacobson</a>, <a href="#hawking-area-theorem">Hawking area theorem</a>, <a href="#bekenstein-hawking-entropy">Bekenstein-Hawking entropy</a>, <a href="#quantum-speed-limit">quantum speed limit</a>, <a href="#ultimate-laptop">ultimate laptop</a>, <a href="#wick-rotation">Wick rotation</a>); and the dashboard operational vocabulary (<a href="#confidence">file confidence</a> &mdash; resolving a broken modal link &mdash; plus <a href="#heartbeat">heartbeat</a>, <a href="#trust-weighted">trust-weighted</a>, <a href="#universe-metrics">universe metrics</a>, <a href="#live-feed">live feed</a>, <a href="#contagion">contagion</a>, <a href="#integrity">integrity audit</a>, <a href="#calibration">calibration</a>, <a href="#pillar">pillar</a>, <a href="#graph-lenses">graph lenses</a>). The same pass corrected the <a href="#it-from-bit">it-from-bit</a> / <a href="#bootstrap">bootstrap</a> &ldquo;zero sorrys, zero axioms&rdquo; overclaim (both carry a transitive sorryAx), reconciled the 95-vs-102 character count, and refreshed two stale counts.</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Session 574</span>
      <span class="cl-when">+28 entries</span>
    </header>
    <div class="cl-body">
      <p><strong>Exhaustive vocabulary pass</strong> — added two sections. <em>Autopilot &amp; operations</em>: <a href="#build-queue">build-queue</a>, <a href="#charter">charter</a>, <a href="#mathlib-debt">Mathlib-debt</a>, <a href="#axiom-discharge">axiom-discharge</a>, <a href="#exfalso">exfalso</a>, <a href="#supersession">supersession</a>, <a href="#testable-prediction">TestablePrediction</a>, <a href="#tetrahedron">Tetrahedron</a> — the PhysProof-specific operational terms a reader hits in the briefing and dashboard and cannot look up elsewhere. <em>Physics &amp; information theory (extended)</em>: <a href="#stones-theorem">Stone's theorem</a>, <a href="#lattice-gauge">lattice gauge</a>, <a href="#transfer-matrix">transfer matrix</a>, <a href="#reflection-positivity">reflection positivity</a>, <a href="#cluster-expansion">cluster expansion</a>, <a href="#renormalization-group">RG / asymptotic freedom</a>, <a href="#constructor-theory">constructor theory</a>, <a href="#brainfuck">Brainfuck</a>, <a href="#solomonoff">Solomonoff</a>, <a href="#kraft">Kraft</a>, <a href="#born-rule">Born rule</a>, <a href="#bell-theorem">Bell / Tsirelson</a>, <a href="#pregeometry">pregeometry</a>, <a href="#causal-set">causal set</a>, <a href="#regge">Regge</a>, <a href="#lcqft">LCQFT</a>, <a href="#wheeler-dewitt">Wheeler-DeWitt</a>, <a href="#holographic-entropy">Ryu-Takayanagi</a>, <a href="#bousso">Bousso</a>, <a href="#barbero-immirzi">Barbero-Immirzi</a>, <a href="#gut">GUT</a>, <a href="#anomaly">anomaly cancellation</a>, <a href="#lean4lean">Lean4Lean</a>, <a href="#bootstrap">bootstrap</a>.</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Session 320</span>
      <span class="cl-when">+4 entries</span>
    </header>
    <div class="cl-body">
      <p><strong>Session-classifier vocabulary</strong> — added <a href="#regime">session regime</a>, <a href="#permanent-admission">permanent admission</a>, <a href="#fatigued-blocker">fatigued blocker</a>, and <a href="#attackable-sorry">attackable sorry</a>. The regime classifier landed in session 308 (<code>scripts/regime-detect.py</code> + <code>.regime.json</code>) but the briefing-driven labels weren't defined in the glossary. Adding them closes the gap between what the dashboard surfaces and what the reader can look up.</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Session 290</span>
      <span class="cl-when">+1 entry</span>
    </header>
    <div class="cl-body">
      <p><a href="#witness-depth">witness depth</a> — fifth honest-count dimension; the <code>*_unconditional</code> capstone-companion convention (session 247) named in the glossary for the first time. Triggered by session 289's discovery of a link whose visible slug ("witness-depth") pointed to a different anchor ("proof-kind"); that incident also produced <code>check-glossary-semantic.py</code>, wired into <code>INTEGRITY_CHECKS</code> by session 292.</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Sessions 286-288</span>
      <span class="cl-when">+2 entries</span>
    </header>
    <div class="cl-body">
      <p><a href="#kolmogorov">Kolmogorov complexity $K$</a> &middot; <a href="#it-from-bit">it from bit</a> — Wheeler 1990 formalized from both sides at once: 95-character Brainfuck gap-detector (constructive) <em>and</em> the Cubitt–Pérez-García–Wolf undecidability result (general case). The $K(\\mathtt{hasGap}) \\le 95$ exhibition is the first concrete quantitative form of it-from-bit on a decidable slice.</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Session 257</span>
      <span class="cl-when">+1 entry</span>
    </header>
    <div class="cl-body">
      <p><a href="#awareness">AWARENESS (small caps)</a> — four-condition structural predicate introduced with <em><a href="/awareness">The Participatory Proof</a></em> (April 2026). Entry includes the paper's §4 negative propositions verbatim so no reader mistakes the technical term for phenomenal consciousness.</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Sessions 272 / 276 / 280</span>
      <span class="cl-when">+1 entry</span>
    </header>
    <div class="cl-body">
      <p><a href="#triangle">Triangle pattern</a> — three independent physical regimes sharing a mathematical fixed point. Entry covers all three completed families: info-thermodynamic ($kT \\ln 2$), holographic ($1/4$), pregeometric (minimum discrete quantum $\\ge 1$), each with a Tetrahedron 4th vertex. Bekenstein vs. Bekenstein–Hawking attribution fixed in the same revision.</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">CHSH cross-link</span>
      <span class="cl-when">+1 entry</span>
    </header>
    <div class="cl-body">
      <p><a href="#chsh">CHSH</a> — cross-linked to the interactive <a href="/chsh">/chsh</a> widget, the first hands-on physics surface on the dashboard (drag four measurement angles; watch $S$ move between the classical ceiling at 2 and Tsirelson's at $2\\sqrt{2}$).</p>
    </div>
  </article>
  <article class="cl-card">
    <header class="cl-head">
      <span class="cl-tag">Initial cut</span>
      <span class="cl-when">25 entries</span>
    </header>
    <div class="cl-body">
      <p>Project vocabulary (<a href="#sorry-db">sorry-db</a>, <a href="#honest-count">honest-count</a>, <a href="#proof-kind">proof kind</a>, <a href="#conditional-form">conditional form</a>, <a href="#effort-protocol">effort protocol</a>, <a href="#silent-findings">silent findings</a>, <a href="#session">session</a>); physics (<a href="#wightman">Wightman</a>, <a href="#pvm">PVM</a>, <a href="#mass-gap">mass gap</a>, <a href="#spectral-gap">spectral gap</a>, <a href="#os-reconstruction">OS reconstruction</a>, <a href="#cfc">CFC</a>, <a href="#landauer">Landauer</a>, <a href="#bekenstein">Bekenstein</a>); graph &amp; information theory (<a href="#laplacian">Laplacian</a>, <a href="#density-matrix">density matrix</a>, <a href="#vn-entropy">von Neumann entropy</a>, <a href="#quantum-darwinism">quantum Darwinism</a>, <a href="#redundancy">redundancy R</a>, <a href="#cheeger">Cheeger</a>); data sources (<a href="#pdg">PDG</a>, <a href="#codata">CODATA</a>, <a href="#arxiv">arXiv</a>).</p>
    </div>
  </article>
</div>

<p class="footer-note">This glossary is edited alongside the dashboard. If a term on a stat modal isn't here, that's a bug — open an issue on <a href="https://git.sr.ht/~thisness/PhysProof" target="_blank" rel="noopener">sourcehut</a>.</p>

<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js" integrity="sha384-Rma6DA2IPUwhNxmrB/7S3Tno0YY7sFu9WSYMCuulLhIqYSGZ2gKCJWIqhBWqMQfh" crossorigin="anonymous"><\/script>
<script src="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js" integrity="sha384-hCXGrW6PitJEwbkoStFjeJxv+fSOOQKOPbJxSfM6G5sWZjAyWhXiTIIAmQqnlLlh" crossorigin="anonymous"><\/script>
<script>
document.addEventListener("DOMContentLoaded", function() {
  renderMathInElement(document.body, {
    delimiters: [
      { left: "$$", right: "$$", display: true },
      { left: "$",  right: "$",  display: false }
    ],
    throwOnError: false
  });

  // ─── Search filter ───────────────────────────────────────────────
  // Treat each <h3> + the following siblings (until the next <h3>/<h2>)
  // as one "entry" unit. Search runs over entry text + the h3 id.
  var searchInput = document.getElementById("glossary-search");
  var searchCount = document.getElementById("glossary-search-count");
  var searchClear = document.getElementById("glossary-search-clear");
  var searchEmpty = document.getElementById("glossary-search-empty");
  var searchReset = document.getElementById("glossary-search-reset");
  // Build entry index: each h3 → { heading, content[], text, id }
  var entries = [];
  var allH3 = document.querySelectorAll("body > h3");
  allH3.forEach(function(h3) {
    var content = [];
    var n = h3.nextElementSibling;
    while (n && n.tagName !== "H3" && n.tagName !== "H2") {
      content.push(n);
      n = n.nextElementSibling;
    }
    var text = (h3.textContent + " " + content.map(function(e){return e.textContent;}).join(" ")).toLowerCase();
    entries.push({ heading: h3, content: content, text: text, id: h3.id });
  });
  // Section headings (h2) hide when none of their following entries match
  var allH2 = Array.prototype.slice.call(document.querySelectorAll("body > h2"));
  function applyFilter(q) {
    q = (q || "").trim().toLowerCase();
    var matched = 0;
    entries.forEach(function(e) {
      var hit = !q || e.text.indexOf(q) !== -1;
      if (hit) matched++;
      e.heading.style.display = hit ? "" : "none";
      e.content.forEach(function(node) { node.style.display = hit ? "" : "none"; });
    });
    // Hide a section h2 when no entries below it (and before the next h2) are visible
    allH2.forEach(function(h2) {
      var n = h2.nextElementSibling;
      var anyVisible = false;
      while (n && n.tagName !== "H2") {
        if (n.tagName === "H3" && n.style.display !== "none") { anyVisible = true; break; }
        n = n.nextElementSibling;
      }
      // The "Changelog" h2 (id=changelog-heading) is always shown; the cards below it are not
      // <h3> elements so they don't get hidden by the filter — leave the section header in place
      // so the changelog stays reachable.
      if (h2.id === "changelog-heading") { h2.style.display = ""; return; }
      h2.style.display = (anyVisible || !q) ? "" : "none";
    });
    searchCount.textContent = q ? (matched + " / " + entries.length) : "";
    searchEmpty.style.display = (q && matched === 0) ? "block" : "none";
  }
  if (searchInput) {
    var debounceTimer = null;
    searchInput.addEventListener("input", function() {
      clearTimeout(debounceTimer);
      debounceTimer = setTimeout(function() { applyFilter(searchInput.value); }, 80);
    });
    searchInput.addEventListener("keydown", function(e) {
      if (e.key === "Escape") { searchInput.value = ""; applyFilter(""); }
    });
  }
  if (searchClear) searchClear.addEventListener("click", function() { searchInput.value = ""; applyFilter(""); searchInput.focus(); });
  if (searchReset) searchReset.addEventListener("click", function(e) { e.preventDefault(); searchInput.value = ""; applyFilter(""); searchInput.focus(); });
  // Listen for parent-frame search messages (set from the dashboard modal)
  window.addEventListener("message", function(e) {
    var d = e && e.data;
    if (!d || typeof d !== "object") return;
    if (d.type === "glossary-search-set" && searchInput) {
      searchInput.value = String(d.query || "");
      applyFilter(searchInput.value);
    }
  });
  // When this page is embedded as an iframe inside the dashboard glossary
  // modal, hide the "Back to dashboard" link (the modal close does that job)
  // and make non-anchor links break out to the parent frame so clicking
  // /chsh or /awareness navigates the dashboard, not the iframe.
  var embedded = false;
  try { embedded = window.self !== window.top; } catch (_) { embedded = true; }
  if (embedded) {
    document.body.classList.add("embedded");
    var back = document.querySelector("a.back");
    if (back) back.style.display = "none";
    var links = document.querySelectorAll('a[href^="/"]');
    for (var i = 0; i < links.length; i++) {
      var href = links[i].getAttribute("href");
      if (href && href.charAt(0) === "/" && href.indexOf("//") !== 0) {
        links[i].setAttribute("target", "_top");
      }
    }
    // Propagate internal hash changes back to the parent so deep-link state
    // in the modal stays in sync with the iframe's scroll position.
    window.addEventListener("hashchange", function() {
      try { window.top.postMessage({ type: "glossary-hash", hash: window.location.hash }, "*"); } catch (_) {}
    });
    // Escape-to-close when focus is inside the iframe. Without this the
    // parent modal's keydown listener never sees the key event.
    document.addEventListener("keydown", function(e) {
      if (e.key === "Escape") {
        try { window.top.postMessage({ type: "glossary-close" }, "*"); } catch (_) {}
      }
      // Cmd/Ctrl-F or "/" focuses the search box instead of the browser find.
      if ((e.key === "/" || ((e.metaKey || e.ctrlKey) && e.key === "f")) && searchInput) {
        var active = document.activeElement;
        if (active !== searchInput) {
          e.preventDefault();
          searchInput.focus();
          searchInput.select();
        }
      }
    });
    // On load, post the latest changelog version so the parent can compute
    // a "since you last visited" delta. The version marker is the text of
    // the first .cl-tag (most recent card), e.g. "Session 320".
    var latestTag = document.querySelector(".cl-card .cl-tag");
    var version = latestTag ? latestTag.textContent.trim() : "";
    var entryCount = entries ? entries.length : 0;
    try { window.top.postMessage({ type: "glossary-version", version: version, entries: entryCount }, "*"); } catch (_) {}
  }
});
<\/script>
</body>
</html>`;
