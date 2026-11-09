// Fin 3 × Fin 3 coordinates; bit 3 * row + column selects that vertex.
// These are the active-site labels used by CoherentRegionInformation, not
// the larger threeBoxBellF/G/H/K partition regions in BellControls.
export const SUPPORTS = Object.freeze({ F: 32, G: 16, H: 2, K: 1, HK: 3 });
export const CLUSTER_SITES = Object.freeze(Array.from({ length: 9 }, (_, index) =>
  Object.freeze({
    row: Math.floor(index / 3),
    column: index % 3,
    bit: 1 << index,
    label: ({ 0: "K", 1: "H", 4: "G", 5: "F" })[index] || "",
  })));

// This function is self-contained so the same implementation can be embedded
// in the browser after bundling. It evaluates the theorem's finite criterion;
// it does not compute density matrices or rerun Lean.
export function classifyRegion(mask) {
  if (!Number.isInteger(mask) || mask < 0 || mask > 511) {
    throw new RangeError("A region must be an integer mask from 0 to 511.");
  }
  const selected = [];
  for (let row = 0; row < 3; row++) {
    for (let column = 0; column < 3; column++) {
      if (mask & (1 << (3 * row + column))) selected.push([row, column]);
    }
  }
  const witnesses = [];
  if (mask & (1 << (3 * 1 + 2))) witnesses.push("F");
  if (mask & (1 << (3 * 1 + 1))) witnesses.push("G");
  if ((mask & (1 << (3 * 0 + 1))) && (mask & (1 << (3 * 0 + 0)))) witnesses.push("HK");
  return { mask, eligible: witnesses.length > 0, selected, witnesses };
}

const PRESETS = Object.freeze([
  { label: "Empty", mask: 0 },
  { label: "Full grid", mask: 511 },
  { label: "F alone", mask: SUPPORTS.F },
  { label: "G alone", mask: SUPPORTS.G },
  { label: "H alone", mask: SUPPORTS.H },
  { label: "K alone", mask: SUPPORTS.K },
  { label: "H and K", mask: SUPPORTS.HK },
  { label: "Six sites, zero information", mask: 461 },
]);

const CLUSTER_CSS = String.raw`
.pp-cluster{margin:24px 0;padding:24px;border:1px solid var(--border);border-radius:var(--radius-md,10px);background:var(--bg1);color:var(--text);font-family:var(--font-ui);line-height:1.6;min-width:0}
.pp-cluster h2{margin:0 0 8px;font-size:24px;line-height:1.3}
.pp-cluster p{margin:8px 0}
.pp-cluster .cluster-scope,.pp-cluster .cluster-help,.pp-cluster .cluster-note{color:var(--text2);font-size:14px}
.pp-cluster .cluster-workbench{display:grid;grid-template-columns:minmax(220px,300px) minmax(0,1fr);gap:28px;margin-top:20px;align-items:start}
.pp-cluster fieldset{border:0;padding:0;margin:0;min-width:0}
.pp-cluster legend{font-weight:600;font-size:16px;padding:0;margin-bottom:8px}
.pp-cluster .cluster-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}
.pp-cluster button{box-sizing:border-box;min-height:44px;border:1px solid var(--border);border-radius:var(--radius-sm,6px);background:var(--bg2);color:var(--text);font:inherit;cursor:pointer;touch-action:manipulation}
.pp-cluster button:hover{border-color:var(--accent,var(--cyan))}
.pp-cluster button:focus-visible{outline:3px solid var(--accent,var(--cyan));outline-offset:3px}
.pp-cluster button:disabled{cursor:default}
.pp-cluster .cluster-site{min-height:100px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;padding:10px 4px;line-height:1.4}
.pp-cluster .cluster-site[aria-pressed=true]{border:2px solid var(--accent,var(--cyan));padding:9px 3px;background:var(--accent-soft,var(--bg3));color:var(--text)}
.pp-cluster .cluster-site-name{font-size:18px;font-weight:700}
.pp-cluster .cluster-site-name[data-spectator=true]{font-size:13px;font-weight:400}
.pp-cluster .cluster-coordinate{font:13px/1.5 var(--font-mono)}
.pp-cluster .cluster-site-state{font-size:12px}
.pp-cluster .cluster-presets{display:flex;flex-wrap:wrap;gap:8px;margin:16px 0 0}
.pp-cluster .cluster-presets button{font-size:14px;padding:7px 12px}
.pp-cluster .cluster-presets button[aria-pressed=true]{border-color:var(--accent,var(--cyan));background:var(--accent-soft,var(--bg3));text-decoration:underline;text-underline-offset:3px}
.pp-cluster .cluster-result{padding:16px;border-left:3px solid var(--accent,var(--cyan));background:var(--bg2)}
.pp-cluster .cluster-result h3{margin:0 0 8px;font-size:21px;line-height:1.4}
.pp-cluster .cluster-clauses{list-style:none;margin:12px 0 0;padding:0;display:grid;gap:6px;font-size:14px}
.pp-cluster .cluster-clauses li{display:flex;align-items:baseline;justify-content:space-between;gap:12px;padding:6px 0;border-bottom:1px solid var(--border)}
.pp-cluster .cluster-clause-state{white-space:nowrap;font-weight:600}
.pp-cluster .cluster-selected{font-size:14px;overflow-wrap:anywhere}
.pp-cluster details{margin-top:20px;font-size:14px}
.pp-cluster summary{cursor:pointer;min-height:44px;display:flex;align-items:center;font-weight:600}
.pp-cluster summary:focus-visible{outline:3px solid var(--accent,var(--cyan));outline-offset:3px}
.pp-cluster summary::before{content:"+";margin-right:8px}
.pp-cluster details[open] summary::before{content:"−"}
.pp-cluster .cluster-formula{font-family:var(--font-mono);font-size:13px;overflow-wrap:anywhere}
@media(max-width:650px){.pp-cluster{padding:16px}.pp-cluster .cluster-workbench{grid-template-columns:minmax(0,1fr);gap:20px}.pp-cluster .cluster-grid{max-width:360px}.pp-cluster .cluster-site{min-height:90px}.pp-cluster .cluster-result{padding:12px}.pp-cluster .cluster-clauses li{flex-wrap:wrap;gap:2px 12px}}
`;

/** One self-contained explorer per result page. CLUSTER_JS initializes it. */
export function clusterHtml() {
  const cells = CLUSTER_SITES.map(site => {
    const coordinate = `(${site.row},${site.column})`;
    const label = site.label ? `${site.label}, site ${coordinate}` : `Spectator site ${coordinate}`;
    return `<button type="button" class="cluster-site" data-cluster-bit="${site.bit}" aria-label="${label}" aria-pressed="false" disabled>
      <span aria-hidden="true" class="cluster-site-name" data-spectator="${!site.label}">${site.label || "Spectator"}</span>
      <span aria-hidden="true" class="cluster-coordinate">${coordinate}</span>
      <span aria-hidden="true" class="cluster-site-state">Not selected</span>
    </button>`;
  }).join("");
  const presets = PRESETS.map(preset => `<button type="button" data-cluster-preset="${preset.mask}" aria-pressed="${preset.mask === 0}" disabled>${preset.label}</button>`).join("");
  return `<style>${CLUSTER_CSS}</style>
  <section id="cluster-explorer" class="pp-cluster" aria-labelledby="cluster-heading">
    <h2 id="cluster-heading">Choose where to look</h2>
    <p class="cluster-scope">A fixed coherent plus/minus pair on a 3 × 3 qubit grid, with a uniform binary label.</p>
    <p id="cluster-instructions">Select sites to form the observed region A. The criterion is: include F, include G, or include both H and K.</p>
    <div class="cluster-workbench">
      <fieldset aria-describedby="cluster-instructions cluster-orientation">
        <legend>Observed region A</legend>
        <div class="cluster-grid">${cells}</div>
        <p id="cluster-orientation" class="cluster-help">Coordinates are (row, column), starting at zero. Rows increase downward; columns increase to the right.</p>
        <p class="cluster-selected" data-cluster-selected>Selected: none (0 of 9 sites).</p>
      </fieldset>
      <div>
        <div class="cluster-result" role="status" aria-live="polite" aria-atomic="true">
          <h3 data-cluster-title>No classical label information</h3>
          <p data-cluster-conclusion>Every finite-outcome POVM on this region yields zero information about the label of these two reduced states.</p>
          <p class="cluster-note" data-cluster-reason>The selected region contains neither F nor G, and does not contain both H and K.</p>
        </div>
        <ul class="cluster-clauses" aria-label="The three alternatives in the criterion">
          <li><span>F = (1,2) is selected</span><span class="cluster-clause-state" data-cluster-clause="F">Not met</span></li>
          <li><span>G = (1,1) is selected</span><span class="cluster-clause-state" data-cluster-clause="G">Not met</span></li>
          <li><span>H = (0,1) and K = (0,0) are selected</span><span class="cluster-clause-state" data-cluster-clause="HK">Not met</span></li>
        </ul>
      </div>
    </div>
    <div class="cluster-presets" role="group" aria-label="Example regions">${presets}</div>
    <p class="cluster-note">The five spectator sites do not change this criterion. Try H alone, then add K. Here a POVM is a quantum measurement with a finite list of possible outcomes.</p>
    <details>
      <summary>What this illustration means</summary>
      <p>The browser evaluates the region criterion from the theorem. It does not rerun Lean or simulate a measurement.</p>
      <p>If the criterion holds, a binary POVM exists that obtains log 2 nats, or one bit, of measured classical information. Other measurements on that same region can still be uninformative.</p>
      <p>If the criterion fails, the two reduced states coincide and every finite-outcome POVM has zero label information. This result is about the specified coherent pair and uniform prior; it does not assert general quantum-state recovery or error correction.</p>
      <p class="cluster-formula">(1,2) ∈ A ∨ (1,1) ∈ A ∨ ((0,1) ∈ A ∧ (0,0) ∈ A)</p>
    </details>
    <noscript><p>The selector needs JavaScript. The exact criterion and its mathematical scope are written above.</p></noscript>
  </section>`;
}

export const CLUSTER_JS = String.raw`
(function () {
  "use strict";
  var classifyRegion = ${classifyRegion.toString()};
  document.querySelectorAll(".pp-cluster").forEach(function (root) {
    if (root.dataset.clusterReady === "true") return;
    var mask = 0;
    var sites = Array.from(root.querySelectorAll("[data-cluster-bit]"));
    var presets = Array.from(root.querySelectorAll("[data-cluster-preset]"));
    function render() {
      var state = classifyRegion(mask);
      root.dataset.regionMask = String(mask);
      root.dataset.regionEligible = String(state.eligible);
      sites.forEach(function (button) {
        var selected = Boolean(mask & Number(button.dataset.clusterBit));
        button.setAttribute("aria-pressed", String(selected));
        button.querySelector(".cluster-site-state").textContent = selected ? "Selected" : "Not selected";
      });
      presets.forEach(function (button) {
        button.setAttribute("aria-pressed", String(mask === Number(button.dataset.clusterPreset)));
      });
      root.querySelector("[data-cluster-selected]").textContent = "Selected: " +
        (state.selected.length ? state.selected.map(function (site) { return "(" + site[0] + "," + site[1] + ")"; }).join(", ") : "none") +
        " (" + state.selected.length + " of 9 sites).";
      root.querySelectorAll("[data-cluster-clause]").forEach(function (clause) {
        clause.textContent = state.witnesses.includes(clause.dataset.clusterClause) ? "Met" : "Not met";
      });
      root.querySelector("[data-cluster-title]").textContent = state.eligible ? "A full classical bit is obtainable" : "No classical label information";
      root.querySelector("[data-cluster-conclusion]").textContent = state.eligible ?
        "A binary POVM on this region exists with measured classical information log 2 nats (one bit)." :
        "Every finite-outcome POVM on this region yields zero information about the label of these two reduced states.";
      root.querySelector("[data-cluster-reason]").textContent = state.eligible ?
        "The criterion is met. This is an existence result: some other measurements on this region remain uninformative." :
        "The selected region contains neither F nor G, and does not contain both H and K.";
    }
    sites.forEach(function (button) {
      button.disabled = false;
      button.addEventListener("click", function () { mask ^= Number(button.dataset.clusterBit); render(); });
    });
    presets.forEach(function (button) {
      button.disabled = false;
      button.addEventListener("click", function () { mask = Number(button.dataset.clusterPreset); render(); });
    });
    root.dataset.clusterReady = "true";
    render();
  });
}());
`;
