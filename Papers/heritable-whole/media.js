/* Analytical teaching models. No measurements or executable BFF semantics. */
(function (root) {
  "use strict";
  function finite(value, name) {
    if (!Number.isFinite(value)) throw new RangeError(name + " must be finite");
    return value;
  }
  function nonnegative(value, name) {
    finite(value, name);
    if (value < 0) throw new RangeError(name + " must be nonnegative");
    return value;
  }
  function discoveryProbability(lambda, time) {
    nonnegative(lambda, "hazard"); nonnegative(time, "time");
    return -Math.expm1(-lambda * time);
  }
  function populationFraction(rate, seed, time) {
    finite(rate, "growth rate"); finite(seed, "seed fraction"); nonnegative(time, "time");
    if (seed <= 0 || seed > 1) throw new RangeError("seed fraction must lie in (0, 1]");
    if (seed === 1) return 1;
    const logOdds = Math.log(seed) - Math.log1p(-seed) + rate * time;
    return logOdds >= 0 ? 1 / (1 + Math.exp(-logOdds)) : Math.exp(logOdds) / (1 + Math.exp(logOdds));
  }
  function timeToHalf(rate, seed) {
    populationFraction(rate, seed, 0);
    if (seed >= 0.5) return 0;
    return rate <= 0 ? Infinity : (Math.log1p(-seed) - Math.log(seed)) / rate;
  }
  function interactionContrast(q00, q10, q01, q11) {
    [q00, q10, q01, q11].forEach(function (v) { finite(v, "outcome"); });
    return q11 - q10 - q01 + q00;
  }
  function integrationProfile(intact, separated, reassembled, retention) {
    [intact, separated, reassembled, retention].forEach(function (v) { finite(v, "profile value"); });
    if (retention < 0 || retention > 1) throw new RangeError("retention must lie in [0, 1]");
    return { loss: intact - separated, rescue: reassembled - separated, retention: retention };
  }
  const PAYLOAD = Object.freeze(["A", "C", "G", "T"]);
  function copyState(operation) {
    if (!Number.isInteger(operation) || operation < 0 || operation > 30) throw new RangeError("operation must be an integer from 0 to 30");
    const finished = operation === 30;
    const local = finished ? 9 : operation % 10;
    const committed = Math.floor((operation + 1) / 10);
    const written = Math.min(4, Math.floor(local / 2));
    const phase = finished ? "finished" : local === 9 ? "commit" : local === 0 ? "ready" : local % 2 === 1 ? "read" : "write";
    return {
      operation: operation, phase: phase, written: written,
      parent: PAYLOAD.slice(), offspring: PAYLOAD.slice(0, written),
      symbolIndex: local === 0 ? -1 : Math.min(3, Math.floor((local - 1) / 2)),
      abundance: 1 + committed, distinctGenotypes: 1, perGenotypeMeasure: "c(g) = c₀",
      complete: local === 9, finished: finished
    };
  }
  function init() {
    if (!root.document) return;
    const document = root.document;
    const byId = function (id) { return document.getElementById(id); };
    const percent = function (v) { return (100 * v).toFixed(1) + "%"; };
    const setText = function (id, value) { const el = byId(id); if (el) el.textContent = value; };
    const query = function (el, selector) { return Array.from(el.querySelectorAll(selector)); };
    const numeric = function (id) {
      const input = byId(id);
      if (!input || input.value.trim() === "" || !input.checkValidity()) return NaN;
      return Number(input.value);
    };
    const discovery = byId("fig-discovery-takeover");
    if (discovery && !discovery.dataset.hwInitialized) {
      discovery.dataset.hwInitialized = "true";
      let announcement = null;
      function curve(fn) {
        return Array.from({length: 121}, function (_, i) {
          const time = i / 2;
          return (i ? "L" : "M") + (42 + 5 * time).toFixed(2) + " " + (185 - 160 * fn(time)).toFixed(2);
        }).join(" ");
      }
      function updateDiscovery(immediate) {
        const hazard = numeric("hw-lambda"), rate = numeric("hw-growth"), seed = numeric("hw-seed"), time = numeric("hw-time");
        if (![hazard, rate, seed, time].every(Number.isFinite)) return;
        setText("hw-lambda-value", hazard.toFixed(2));
        setText("hw-growth-value", rate.toFixed(2));
        setText("hw-seed-value", (seed * 100).toFixed(1) + "%");
        setText("hw-time-value", time + " units");
        const dp = discoveryProbability(hazard, time), fraction = populationFraction(rate, seed, time), half = timeToHalf(rate, seed);
        byId("hw-discovery-curve").setAttribute("d", curve(function (t) { return discoveryProbability(hazard, t); }));
        byId("hw-growth-curve").setAttribute("d", curve(function (t) { return populationFraction(rate, seed, t); }));
        ["discovery", "growth"].forEach(function (name, index) {
          byId("hw-" + name + "-cross").setAttribute("d", "M" + (42 + 5 * time) + " 25V185");
          byId("hw-" + name + "-dot").setAttribute("cx", 42 + 5 * time);
          byId("hw-" + name + "-dot").setAttribute("cy", 185 - 160 * [dp, fraction][index]);
        });
        setText("hw-discovery-prob", percent(dp)); setText("hw-pop-share", percent(fraction));
        setText("hw-half-time", Number.isFinite(half) ? half.toFixed(1) + " units" : "Never");
        const summary = "At " + time + " search-time units, " + percent(dp) + " discovery probability. At " + time + " units after seeding, " + percent(fraction) + " population share. " + (rate <= 0 ? "This population does not grow to 50% under the chosen rate." : "The 50% share threshold is reached " + half.toFixed(1) + " units after introduction.");
        root.clearTimeout(announcement);
        if (immediate) setText("hw-discovery-status", summary);
        else announcement = root.setTimeout(function () { setText("hw-discovery-status", summary); }, 180);
      }
      const discoveryPresets = {
        "default": [0.08, 0.18, 0.02], "fast-find": [0.3, 0.03, 0.02],
        "fast-grow": [0.01, 0.3, 0.02], "decline": [0.3, -0.1, 0.02]
      };
      query(discovery, "input").forEach(function (input) { input.addEventListener("input", function () { query(discovery,"[data-hw-preset]").forEach(function (b) { b.setAttribute("aria-pressed", "false"); }); updateDiscovery(false); }); });
      query(discovery, "[data-hw-preset]").forEach(function (button) {
        button.setAttribute("aria-pressed", "false");
        button.addEventListener("click", function () {
          const values = discoveryPresets[button.dataset.hwPreset];
          ["hw-lambda", "hw-growth", "hw-seed"].forEach(function (id, i) { byId(id).value = values[i]; });
          query(discovery, "[data-hw-preset]").forEach(function (b) { b.setAttribute("aria-pressed", String(b === button)); });
          updateDiscovery(true);
        });
      });
      discovery.classList.add("hw-ready"); updateDiscovery(true);
    }
    const integration = byId("fig-integration");
    if (integration && !integration.dataset.hwInitialized) {
      integration.dataset.hwInitialized = "true";
      const fields = ["q00", "q10", "q01", "q11", "separated", "reassembled", "sham", "retention", "null-retention", "generation"];
      const examples = {
        coupled: [10, 25, 20, 80, 30, 75, 79, 90, 20, 10],
        transient: [10, 25, 20, 80, 30, 75, 79, 15, 10, 10],
        negative: [10, 65, 60, 80, 35, 77, 79, 90, 20, 10],
        sham: [10, 25, 20, 80, 30, 75, 35, 90, 20, 10],
        rebuilding: [10, 25, 20, 80, 30, 75, 79, 90, 90, 10]
      };
      let announcement = null;
      function updateIntegration(immediate) {
        const values = fields.map(function (field) { return numeric("hw-" + field); });
        const thresholds = [numeric("hw-loss-min"), numeric("hw-rescue-min"), numeric("hw-retention-min"), numeric("hw-null-margin"), numeric("hw-intact-min")];
        if (!values.concat(thresholds).every(Number.isFinite)) { setText("hw-integration-status", "Enter valid values: performance and percentages from 0 to 100; an integer generation from 1 to 1000."); return; }
        const q00 = values[0], q10 = values[1], q01 = values[2], intact = values[3], separated = values[4], reassembled = values[5], sham = values[6], retention = values[7], nullRetention = values[8], generation = values[9];
        const eta = interactionContrast(q00, q10, q01, intact), profile = integrationProfile(intact, separated, reassembled, retention / 100);
        setText("hw-eta", eta.toFixed(0)); setText("hw-loss", profile.loss.toFixed(0)); setText("hw-rescue", profile.rescue.toFixed(0));
        setText("hw-h", retention.toFixed(0) + "%"); setText("hw-h-label", "H at g = " + generation + "; ΔH = " + (retention - nullRetention).toFixed(0) + " pp");
        const lossPass = profile.loss >= thresholds[0], rescuePass = profile.rescue >= thresholds[1], persistencePass = retention >= thresholds[2], shamPass = Math.abs(intact - sham) <= 5, nullPass = retention - nullRetention > thresholds[3], intactPass = intact >= thresholds[4], viabilityAssumed = byId("hw-null-viability").checked;
        let summary = "Illustrative thresholds: intact function " + (intactPass ? "passes" : "fails") + ", loss " + (lossPass ? "passes" : "fails") + ", rescue " + (rescuePass ? "passes" : "fails") + ", generation-" + generation + " retention " + (persistencePass ? "passes" : "fails") + ". ";
        summary += !shamPass ? "Sham treatment changes performance by more than 5 points: handling damage confounds the separation result." : !viabilityAssumed ? "Baseline viability is unmatched in the transmission null: low null success cannot isolate inheritance of the nominated dependency." : !nullPass ? "The transmission-ablation margin fails: persistence does not establish an inherited contribution beyond the matched null." : intactPass && lossPass && rescuePass && persistencePass ? "The chosen values meet the numerical profile and transmission-ablation margin under the stated viability assumption; real integration evidence still requires valid controls and uncertainty analysis." : "These chosen values do not meet the full numerical profile.";
        if (eta <= 0 && lossPass && rescuePass) summary += " Separation dependence is present despite nonpositive factorial interaction.";
        root.clearTimeout(announcement);
        if (immediate) setText("hw-integration-status", summary);
        else announcement = root.setTimeout(function () { setText("hw-integration-status", summary); }, 180);
      }
      query(integration, "input").forEach(function (input) { input.addEventListener("input", function () { query(integration,"[data-hw-integration]").forEach(function(b){b.setAttribute("aria-pressed","false");}); updateIntegration(false); }); });
      query(integration, "[data-hw-integration]").forEach(function (button) {
        button.setAttribute("aria-pressed", "false");
        button.addEventListener("click", function () {
          const example = examples[button.dataset.hwIntegration];
          fields.forEach(function (field, i) { byId("hw-" + field).value = example[i]; });
          ["hw-loss-min", "hw-rescue-min", "hw-retention-min", "hw-null-margin", "hw-intact-min"].forEach(function (id, i) { byId(id).value = [10, 10, 80, 10, 50][i]; });
          byId("hw-null-viability").checked = true;
          query(integration,"[data-hw-integration]").forEach(function(b){b.setAttribute("aria-pressed",String(b === button));});
          updateIntegration(true);
        });
      });
      integration.classList.add("hw-ready"); updateIntegration(true);
    }
    const replication = byId("fig-replication");
    if (replication && !replication.dataset.hwInitialized) {
      replication.dataset.hwInitialized = "true";
      let operation = 0, timer = null;
      const play = byId("hw-copy-play"), step = byId("hw-copy-step"), reducedMotion = root.matchMedia ? root.matchMedia("(prefers-reduced-motion: reduce)") : null;
      function drawCells(group, payload, state, parent, narrow) {
        const ns = "http://www.w3.org/2000/svg";
        while (group.firstChild) group.removeChild(group.firstChild);
        const startX = narrow ? 31 : parent ? 47 : 407, startY = narrow ? parent ? 66 : 238 : 87, width = narrow ? 55 : 48, stride = narrow ? 73 : 62;
        for (let i = 0; i < 4; i++) {
          const active = state.symbolIndex === i && state.phase !== "ready" && state.phase !== "finished" && state.phase !== "commit";
          const rect = document.createElementNS(ns,"rect");
          rect.setAttribute("x",startX + i * stride); rect.setAttribute("y",startY); rect.setAttribute("width",width); rect.setAttribute("height",49); rect.setAttribute("rx",3);
          rect.setAttribute("fill",active ? parent ? "#006c67" : "#9a5a13" : "#fffefa");
          rect.setAttribute("stroke",active ? parent ? "#006c67" : "#9a5a13" : "#8fa496");
          rect.setAttribute("stroke-width",active ? "2.5" : "1"); group.appendChild(rect);
          const text = document.createElementNS(ns,"text");
          text.setAttribute("x",startX + i * stride + width / 2); text.setAttribute("y",startY + 32); text.setAttribute("text-anchor","middle"); text.setAttribute("font-size","22");
          text.setAttribute("style","fill:" + (active ? "#fffefa" : "#193638"));
          text.textContent = payload[i] || "·"; group.appendChild(text);
        }
      }
      function description(state) {
        if (state.finished) return "Three copying cycles complete. Four individuals, one genotype, unchanged per-genotype measure. The supplied copying rule used fresh recipients.";
        if (state.phase === "commit") return "Exact offspring committed. " + state.abundance + " complete individuals; one genotype. Every complete copy retains the same payload.";
        if (state.phase === "ready") return "Ready for a fresh recipient. " + state.abundance + " complete individuals; one genotype. The next operation reads A.";
        return (state.phase === "read" ? "Read " : "Wrote ") + PAYLOAD[state.symbolIndex] + " at position " + (state.symbolIndex + 1) + ". " + state.written + " of 4 recipient symbols written. Parent payload unchanged.";
      }
      function render(announce) {
        const state = copyState(operation);
        query(replication,"[data-hw-parent]").forEach(function(g){drawCells(g,state.parent,state,true,g.dataset.hwParent === "narrow");});
        query(replication,"[data-hw-child]").forEach(function(g){drawCells(g,state.offspring,state,false,g.dataset.hwChild === "narrow");});
        query(replication,"[data-hw-copy-caption]").forEach(function(t){t.textContent = state.complete ? "Exact offspring completed" : state.written + " of 4 symbols written";});
        setText("hw-copy-abundance",state.abundance); setText("hw-copy-operation","Operation " + operation + " / 30");
        step.disabled = state.finished;
        const phaseNumber = state.phase === "read" || state.phase === "ready" ? "0" : state.phase === "write" ? "1" : state.phase === "commit" ? "2" : "3";
        query(replication,"[data-hw-phase]").forEach(function(el){el.classList.toggle("current",el.dataset.hwPhase === phaseNumber);});
        if (announce || state.complete || state.finished) setText("hw-copy-status",description(state));
      }
      function pause(reason) {
        if (timer !== null) root.clearInterval(timer);
        timer = null; play.textContent = operation === 30 ? "Replay copying" : "Play copying"; play.setAttribute("aria-pressed","false");
        if (reason) setText("hw-copy-status",reason + " " + description(copyState(operation)));
      }
      function advance(manual) {
        if (operation < 30) operation++;
        render(manual);
        if (operation === 30) pause();
      }
      play.addEventListener("click",function(){
        if(timer !== null){pause("Paused.");return;}
        if(operation === 30){operation=0;render(true);}
        play.textContent="Pause copying";play.setAttribute("aria-pressed","true");
        setText("hw-copy-status","Copying started. Updates are announced after each complete offspring.");
        timer=root.setInterval(function(){advance(false);},reducedMotion && reducedMotion.matches ? 1000 : 650);
      });
      step.addEventListener("click",function(){pause();advance(true);});
      byId("hw-copy-reset").addEventListener("click",function(){pause();operation=0;render(true);play.textContent="Play copying";});
      document.addEventListener("visibilitychange",function(){if(document.hidden && timer !== null)pause("Paused while the page is hidden.");});
      if(root.IntersectionObserver){const observer=new root.IntersectionObserver(function(entries){if(!entries[0].isIntersecting && timer !== null)pause("Paused while the figure is out of view.");},{threshold:0});observer.observe(replication);}
      if(reducedMotion && reducedMotion.addEventListener)reducedMotion.addEventListener("change",function(){if(timer !== null)pause("Motion preference changed; playback paused.");});
      replication.classList.add("hw-ready");render(true);
    }
  }
  root.PP_HERITABLE = Object.freeze({ discoveryProbability: discoveryProbability, populationFraction: populationFraction, timeToHalf: timeToHalf, interactionContrast: interactionContrast, integrationProfile: integrationProfile, copyState: copyState, init: init });
  if (root.document) {
    if (root.document.readyState === "loading") root.document.addEventListener("DOMContentLoaded",init,{once:true});
    else init();
  }
})(typeof window !== "undefined" ? window : globalThis);
