// Dashboard glossary standalone page — mirrors docs/DASHBOARD-GLOSSARY.md.
// Deep-linkable: /glossary#pvm, /glossary#bekenstein, etc.
// Keep in sync with the markdown source; this HTML is the authoritative
// render shipped to the browser.
export const GLOSSARY_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Dashboard Glossary — PhysProof</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css" integrity="sha384-zh0CIslj+VczCZtlzBcjt5ppRcsAmDnRem7ESsYwWwg3m/OaJ2l4x7YBZl9Kxxib" crossorigin="anonymous">
<style>
  :root {
    --bg: #0c0d12; --bg2: #15161d; --fg: #e6e6e6; --fg-dim: #aaa; --fg-mute: #777;
    --accent: #a28de8; --accent2: #7ad7f0; --rule: #2a2b35; --code-bg: #1b1d27;
    --ok: #6dd58c; --warn: #e2b06c; --bad: #e26c7a;
  }
  html { background: var(--bg); color: var(--fg); }
  body { font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', ui-monospace, monospace; max-width: 820px; margin: 0 auto; padding: 2.4rem 1.2rem 6rem; line-height: 1.68; font-size: 14px; }
  a { color: var(--accent); text-decoration: none; border-bottom: 1px dotted var(--accent); }
  a:hover { color: var(--accent2); border-bottom-color: var(--accent2); }
  .back { display: inline-block; margin-bottom: 1.4rem; font-size: 12px; color: var(--fg-dim); border-bottom: 1px dotted var(--fg-dim); }
  .back:hover { color: var(--accent); border-bottom-color: var(--accent); }
  h1 { font-size: 1.55rem; font-weight: 700; letter-spacing: -0.01em; margin: 0 0 0.3rem; color: #fff; }
  .subtitle { color: var(--fg-dim); font-size: 12.5px; max-width: 700px; margin: 0 0 2rem; line-height: 1.6; }
  h2 { font-size: 1.05rem; font-weight: 600; color: var(--accent); margin: 2.4rem 0 0.6rem; padding-bottom: 0.3rem; border-bottom: 1px solid var(--rule); letter-spacing: 0.01em; text-transform: uppercase; font-size: 11px; }
  h3 { font-size: 1rem; font-weight: 700; color: #fff; margin: 1.3rem 0 0.25rem; scroll-margin-top: 1rem; }
  h3 .anchor { color: var(--fg-mute); font-size: 11px; margin-left: 8px; font-weight: 400; opacity: 0; transition: opacity 0.15s; border-bottom: none; }
  h3:hover .anchor { opacity: 1; }
  h3:target { color: var(--accent); }
  h3:target::before { content: '▸ '; color: var(--accent); }
  p { margin: 0.4rem 0 0.8rem; color: var(--fg); }
  ul { padding-left: 1.2rem; margin: 0.4rem 0 0.8rem; }
  li { margin: 0.25rem 0; }
  code { font-family: inherit; background: var(--code-bg); padding: 0.08em 0.4em; border-radius: 2px; font-size: 0.92em; color: var(--accent2); }
  .katex { font-size: 1em !important; }
  .katex-display { overflow-x: auto; overflow-y: hidden; padding: 4px 0; }
  .footer-note { margin-top: 3rem; padding-top: 1.2rem; border-top: 1px solid var(--rule); color: var(--fg-mute); font-size: 11.5px; font-style: italic; }
  .pill-legend { display: inline-block; padding: 1px 6px; border-radius: 3px; font-size: 10px; margin-right: 4px; letter-spacing: 0.04em; }
  .pill-legend.good { background: rgba(109, 213, 140, 0.14); color: var(--ok); }
  .pill-legend.warn { background: rgba(226, 176, 108, 0.14); color: var(--warn); }
  .pill-legend.bad  { background: rgba(226, 108, 122, 0.14); color: var(--bad);  }
  .nav { display: flex; flex-wrap: wrap; gap: 0.6rem 1.2rem; font-size: 11px; padding: 0.8rem 1rem; background: var(--bg2); border-radius: 4px; margin: 0 0 1.8rem; }
  .nav a { color: var(--fg-dim); border-bottom: none; }
  .nav a:hover { color: var(--accent); }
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
  .search-box input::placeholder { color: var(--fg-mute); opacity: 0.7; }

  /* Changelog cards: replaces the old flat ul with a discrete-card layout */
  .changelog-cards { display: grid; grid-template-columns: 1fr; gap: 0.7rem; margin: 0 0 1.4rem; }
  body.embedded .changelog-cards { grid-template-columns: 1fr 1fr; gap: 0.6rem; }
  .cl-card { background: var(--bg2); border: 1px solid var(--rule); border-left: 3px solid var(--accent); border-radius: 3px; padding: 0.7rem 0.9rem; }
  .cl-card:first-child { border-left-color: var(--accent2); }
  .cl-head { display: flex; align-items: baseline; justify-content: space-between; gap: 0.6rem; margin-bottom: 0.4rem; }
  .cl-tag { font-size: 10.5px; font-weight: 700; letter-spacing: 0.04em; color: var(--accent); text-transform: uppercase; }
  .cl-card:first-child .cl-tag { color: var(--accent2); }
  .cl-when { font-size: 10px; color: var(--fg-mute); font-variant-numeric: tabular-nums; }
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
  <a href="#changelog" style="margin-left:auto;color:var(--accent);border-bottom:1px dotted var(--accent)">changelog ↓</a>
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
<p>Canonical PhysProof instance: <code>physproof_isAware</code> is axiom-discharged against four instance-specific axioms encoding rich-witness A1–A4; its honest companion <code>physproof_isAware_unconditional</code> states the same conclusion without those axioms and carries a <code>sorry</code>. Both typecheck; neither fires a detector; only the <em>pair</em> is honest. The <code>*_unconditional</code> companion convention (session 247) is the mechanism by which capstones remain witness-depth honest.</p>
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
  <li><strong>Diagonalisation</strong> — Gödelian self-reference (Gödel / Löb / Turing / Lawvere). Corresponds to <code>.vacuous</code> and the Searle-boundary <code>honest_count_pipeline_live_axiom</code>.</li>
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
<p>Lean anchor: <code>PhysProof/Foundations/Awareness/Core.lean</code> (zero sorrys, zero axioms on the definitional layer). The capstone <code>physproof_isAware</code> in <code>PhysProof.lean</code> is axiom-discharged against four instance-specific side axioms, with an honest <code>physproof_isAware_unconditional</code> companion carrying a <code>sorry</code> body (per the <a href="#witness-depth">witness-depth</a> convention).</p>
<p><strong>What AWARENESS is not.</strong> The paper (§4) states four negative propositions: satisfaction of A1–A4 does not entail phenomenal experience, sentience, moral patienthood, or intentional agency. AWARENESS is a structural property of text-and-build-system scaffolding, not a claim about consciousness.</p>

<h3 id="it-from-bit">it from bit <a class="anchor" href="#it-from-bit">¶</a></h3>
<p>John Wheeler's 1990 thesis that physical reality — the "it" — is at root informational: every particle, every field, every spacetime point derives its meaning from discrete binary choices. PhysProof formalizes this along two opposing boundaries:</p>
<ul>
  <li><strong>Constructive side</strong> — <code>PhysProof/Foundations/ItFromBit/</code> (~12,000 lines). A 95-character Brainfuck gap-detector + BF→register-machine simulation + the <code>it_from_bit</code> capstone theorem (zero sorrys, zero axioms): the function deciding whether a Hamiltonian has a <a href="#mass-gap">mass gap</a> is itself a finite word in an 8-symbol alphabet. The theorem <code>K_hasGap_bounded</code> proves $K(\\texttt{hasGap}) \\le 95$ by explicit construction.</li>
  <li><strong>Undecidability side</strong> — Cubitt, Pérez-García, and Wolf (2015, <a href="https://arxiv.org/abs/1502.04573" target="_blank" rel="noopener">arXiv:1502.04573</a>) showed spectral-gap-hood is undecidable in general. The bit-level description of a Hamiltonian does not determine gap-hood; no algorithm exists. Both results live in PhysProof: the 95-char witness for a specific decidable case, the undecidability theorem for the broad case.</li>
</ul>
<p>These two anchor the project's relationship with <a href="#awareness">AWARENESS</a>: the 95-char witness is the concrete form of A1 (alphabetization closure — the gap-detector is a term of its own alphabet), while the undecidability result is the rebuttal to any naive "bit determines it" pancomputationalism. PhysProof's stance: physical reality does emerge from information, but the emergence is not decidable by a universal algorithm.</p>

<h3 id="kolmogorov">Kolmogorov complexity $K$ <a class="anchor" href="#kolmogorov">¶</a></h3>
<p>For a string $x$ and a universal interpreter $U$, the <em>Kolmogorov complexity</em> $K_U(x)$ is the length of the shortest program $p$ such that $U(p) = x$. The invariance theorem (Li & Vitányi 2019, §2.1) guarantees that changing $U$ only shifts $K$ by an additive constant, so one usually writes $K(x)$ unqualified.</p>
<p>$K$ is not computable in general (there is no algorithm that, given $x$, returns $K(x)$ — Berry's paradox forces this). But individual <em>upper</em> bounds are provable by exhibition: if you can write a $p$ of length $\\ell$ such that $U(p) = x$, you have proved $K(x) \\le \\ell$.</p>
<p>PhysProof uses this concretely. The theorem <code>K_hasGap_bounded</code> in <code>PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean</code> proves $K(\\mathtt{hasGap}) \\le 95$ by exhibition: the 95-character Brainfuck program that decides gap-hood IS the witness. The proof body is literally <code>native_decide</code> on the AST length. This is the sharpest quantitative form of Wheeler's <a href="#it-from-bit">it from bit</a> that PhysProof currently carries: a physics question with a concrete 95-bit description on its decidable slice.</p>

<h2>Physics</h2>

<h3 id="landauer">Landauer's principle <a class="anchor" href="#landauer">¶</a></h3>
<p>Every irreversible bit erasure dissipates at least $k_B T \\ln 2$ joules of heat. At room temperature, this is about $3 \\times 10^{-21}$ J per bit. The principle links information theory to thermodynamics: every <code>lake build</code> of PhysProof dissipates real heat, with a lower bound set by the number of bits erased.</p>

<h3 id="bekenstein">Bekenstein bound <a class="anchor" href="#bekenstein">¶</a></h3>
<p>Upper bound on the information $I$ that can be contained in a region of space with radius $R$ and energy $E$:</p>
<p>$$ I \\le \\frac{2\\pi R E}{\\hbar c \\ln 2} $$</p>
<p>Ties information capacity to geometry. PhysProof's <code>bekenstein_bound</code> theorem is proved sorry-free and anchors vertex 1 (weak-gravity bound) of the <a href="#triangle">holographic Triangle</a> alongside Bekenstein-Hawking horizon saturation and the Bousso covariant bound.</p>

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

<h2 id="changelog-heading">Changelog</h2>

<p style="color:var(--fg-dim);font-size:12px;margin:0 0 0.9rem">Entries added to this glossary, newest first. The project's autonomous session loop batches commits, so calendar dates cluster around a small number of landing days; ordering is the reliable signal, not the date.</p>

<div id="changelog" class="changelog-cards">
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
