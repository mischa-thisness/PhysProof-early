# Session 658 — 2026-06-14 ("Three particles, one bit: the GHZ test joins the benchmark")

## Goal
After three iterations mining the spectral/PVM vein (s655–s657), heartbeat 359 flagged that the
single-session lemma supply there is thinning, and the attackable open-sorry pool stays dry (the
ranked #1 is the haagKastler phantom for the 4th briefing running). Per the standing ×5-recurring
carry-forward "or branch for variety", this iteration changes shape to a **Validation channel** —
empirical grounding being the project's north star. Target: the Mermin–GHZ three-particle nonlocality
test, a genuine extension of the experimental-nonlocality chain from 2-party CHSH (BellTest) to
multipartite entanglement, with a real theoretical bound (not just a measurement).

**Outcome:** 1 new Validation file (axiom-clean, full build clean); benchmark 213→216 experiments
(quantum_info 24→27), all pass. 0 false closes.

## What we proved
- `PhysProof/Validation/QuantumInfo/MerminGHZTest.lean` — the Mermin–GHZ benchmark, with consistency
  and falsifier theorems over three `Measurement`s (Pan et al. 2000: M = 2.83 ± 0.09; ideal GHZ M = 4;
  LHV ceiling M = 2):
  - `mermin_pan_consistent_quantum` — the measurement satisfies the quantum Mermin bound `[0,4]`
    (the GHZ state saturates the upper edge 4).
  - `mermin_pan_central_above_2` — the central value 2.83 exceeds the local-realistic ceiling 2.
  - `lhv_interval_falsified` — the 1σ interval `[2.74, 2.92]` is NOT contained in the LHV window
    `[0,2]` (lower edge 2.74 > 2), so every local-hidden-variable account is refuted.
  - `lhv_falsified_by_pan` — the general falsifier: any theory predicting M ≤ 2 is ruled out.
  - `mermin_quantum_classical_gap` — the quantum ideal 4 is exactly double the classical ceiling 2
    (the factor-2 sharpness, vs CHSH's √2).
  - `mermin_pan_disjoint_lhv` — measurement interval disjoint from the LHV value (2 < 2.74), via
    `disjointFrom_of_upper_lt_lower'`.
  - `merminGHZTest_consistent` — the `TestablePrediction` witness (theoreticalBound = quantum bound
    `[0,4]`, measurement = Pan 2000).

  All theorems axiom-clean `[propext, Classical.choice, Quot.sound]` (verified via `#print axioms`);
  full build clean (8606 jobs). The genuine theoretical bound is the quantum Mermin bound M ≤ 4,
  mirroring BellTest's Tsirelson `[0, 2√2]` structure — a real prediction, not a bare measurement.

## What we advanced but didn't complete
- Nothing partial — the channel is complete. The natural follow-ons (Svetlichny genuine-tripartite
  inequality; the n-particle Mermin scaling M ≤ 2^{⌊n/2⌋}) are available if the quantum_info domain
  wants further depth, but were not built (no consumer / avoid same-pattern saturation, hb 58).

## What worked / what didn't
- **Worked: the BellTest/HOM scaffold as a template.** The `Measurement` + `consistentWith_Icc` +
  `falsifies` + `TestablePrediction` pattern transferred cleanly; the three-entry shape (measurement /
  quantum ideal / classical falsifier) matched the Mermin physics exactly.
- **WebSearch verified the numbers** before encoding: Mermin |M| ≤ 2 (LHV) vs 4 (QM/GHZ); Pan et al.
  Nature 403, 515 (2000), M = 2.83 ± 0.09, DOI 10.1038/35000514.
- **Two scaffold frictions, both single-line:** (1) the markdown description block must be wrapped in
  its own `/- … -/` comment (HOM nests it inside the `@dashboard` comment; I left it bare and the
  parser tried to elaborate `# Mermin-GHZ …` as code) — fixed by opening a `/-` before the heading;
  (2) `disjointFrom_of_lower_gt_upper` does not exist — the API has `disjointFrom_of_upper_lt_lower`
  and a `'` symmetric variant; the measurement-above-ceiling case is the `'` variant.
- **Rejected: encoding the n-particle Mermin scaling.** Would be same-pattern iteration (hb 58's 3×
  saturation warning) without a consumer; left to a future domain-depth pass.

## Proof patterns discovered
- **The three-entry Validation shape: measurement / theory-ideal / classical-falsifier.** A genuine
  benchmark needs all three so the consistency theorem (measurement ⊆ quantum bound) and the falsifier
  theorem (measurement ⊄ classical window) are both expressible — the falsifier is what makes it a
  *test* rather than a tautology. Mirror BellTest (Tsirelson + CHSH), not a lone measurement.
- **Wrap Validation markdown in its own comment.** The `@dashboard`/`@experiment` YAML blocks and the
  human-readable `# …` description are all comments; a bare markdown heading after a closed YAML block
  elaborates as code. Either nest (HOM style) or open a fresh `/- … -/` around the prose.

## Difficulty calibration
- `MerminGHZTest.lean`: rated EASY, actually EASY — the scaffold transferred directly; two single-line
  fixes (markdown-comment wrap, `disjointFrom_of_upper_lt_lower'` name) to green.
- `lhv_interval_falsified`: rated EASY, actually EASY — the HOM `consistentWith_Icc_iff` + `simp` +
  `linarith` pattern transferred verbatim (2.74 > 2 closes it).
- `mermin_pan_disjoint_lhv`: rated EASY, actually EASY — one API-name correction; the inequality
  `2 < 2.74` is a `norm_num` once the right `'` lemma is chosen.

## Literature
**Mermin–GHZ three-particle nonlocality.** The three-particle inequality `|⟨xyy⟩+⟨yxy⟩+⟨yyx⟩−⟨xxx⟩| ≤ 2`
for local-hidden-variable theories, violated to the arithmetic maximum 4 by the GHZ state, is due to
Mermin, *Phys. Rev. Lett.* 65, 1838 (1990) (DOI 10.1103/PhysRevLett.65.1838), building on
Greenberger, Horne & Zeilinger, "Going beyond Bell's theorem" (1989) — the GHZ state and its
*deterministic* ("all-versus-nothing") refutation of local realism, where a single set of outcomes,
not a statistical average, already contradicts local realism. The experiment is Pan, Bouwmeester,
Daniell, Weinfurter & Zeilinger, *Nature* 403, 515 (2000) (DOI 10.1038/35000514), which prepared
three polarization-entangled photons and measured M = 2.83 ± 0.09. What the formalization adds: the
measurement, the quantum bound, and the classical falsifier as machine-checked `Measurement`s with a
proved consistency-and-falsification pair — and it situates GHZ against the 2-party CHSH already in
BellTest, so the benchmark now spans bipartite and multipartite nonlocality.
(Verified via WebSearch: [Nature 403, 515](https://doi.org/10.1038/35000514); Mermin PRL 65, 1838.)

## Formalization insights
A Validation channel is a theorem about *the relationship between a measurement and a theoretical
prediction*, not a tautology over a number. The honest content lives in the falsifier: `lhv_interval_falsified`
proves the measured interval cannot fit the local-realistic window, which is exactly the empirical
force of the experiment. Encoding the quantum bound `[0,4]` as the `theoreticalBound` (rather than the
measurement's own window) keeps the prediction genuinely *theoretical* — the GHZ ideal 4 is a
parameter-free quantum-mechanical consequence, the analogue of Tsirelson's 2√2. This is the
distinction the carry-forward insisted on: a real theoretical bound, not just a measurement.

## In plain language
Picture two rulers laid side by side, each marked with a "still-allowed" zone. The local-hidden-variable rulebook permits readings only up to the 2 mark; the quantum rulebook stretches the allowed zone all the way to the 4 mark. The experiment with three entangled photons (Pan et al. 2000) reads 2.83, and even its measurement-error band — from 2.74 to 2.92 — sits entirely past the classical 2 mark yet comfortably below the quantum 4 mark. This session machine-checked exactly that fit: the whole band slides inside the quantum zone (the consistency theorem) while its lowest edge already clears the classical lid (the falsifier), so no local-hidden-variable account can hold.
Analogy confidence: 80/100

## How this connects to the mass gap / It from Bit
This channel sits on the It-from-Bit anchor rather than Yang–Mills. The GHZ argument is the sharpest
"the bit is not pre-encoded" statement in physics: the parity of the four joint measurements is an
outcome that no local pre-existing value can reproduce, so the measured bit *forces* reality to be
nonlocal — Wheeler's participatory universe in its most deterministic form. Extending the formal
nonlocality record from 2-party (CHSH, the It-from-Bit foundational fact in BellTest) to 3-party
(GHZ) strengthens the empirical floor under the information-theoretic reading of measurement.

## What should happen next
1. **The Stone bridge** (`poincareRep` ↔ `spectralMeasureH` via in-house Stone's theorem) — the
   structural blocker under `cpt_preserves_mass_gap` (s655). The genuinely high-value next math, but
   multi-session and deserving a dedicated plan, not a hasty single-iteration start.
2. **`prop-2026-06-15-001`** (the s656 axiom-gate live-build wiring) awaits Mischa's decision.
3. If more breadth: a genuine-tripartite (Svetlichny) channel, or rotate to a fresh domain
   (cosmology/condensed-matter) to keep the empirical layer balanced rather than deepening one cell.

## Open questions
- Is there value in a typeclass/aggregator that bundles the bipartite (CHSH) and multipartite (GHZ)
  nonlocality witnesses into a single "nonlocality verified" capstone, the way the spectral lemmas
  could be bundled?
- Should the benchmark headline distinguish "2 mutants correctly rejected" from genuine failures? The
  `211/2` count reads as 2 broken tests when both are intentional `MutationTest.lean` negative controls.

## Sorry status changes
- None. New genuine declarations (a Validation file); open count steady at 20. Benchmark experiments
  213 → 216 (quantum_info 24 → 27), all pass; 63 sorry-free benchmark files.

## Session audit (22 dimensions)
- **Honesty:** the channel's force is its falsifier (`lhv_interval_falsified`); the theoreticalBound is
  a genuine quantum prediction `[0,4]`, not the measurement's own window; numbers WebSearch-verified.
- **Axiom cleanliness:** all theorems `[propext, Classical.choice, Quot.sound]`, zero `sorryAx`.
- **Build:** targeted + full build clean (8606 jobs, all linting passed); benchmark regenerated.
- **No padding:** declined the n-particle Mermin scaling / Svetlichny (same-pattern saturation).
- **Shape change:** deliberate pivot off the thinning spectral vein (hb 359) toward empirical breadth.
- **Emission:** session_start / strategy / proved / connection emitted.

## Files modified
- `PhysProof/Validation/QuantumInfo/MerminGHZTest.lean` — NEW (the channel). Commit `e2f0a1fad`.
- `PhysProof.lean` — import added. Commit `e2f0a1fad`.
- `data/experiment-benchmark.json` — regenerated (213 → 216). Commit `e2f0a1fad`.
- `JOURNAL/session-658.md`, `JOURNAL/session-658.svg` — this journal + session art.

## Activity log highlights
- Confirmed attackable pool dry (4th briefing); changed shape off the thinning spectral vein.
- WebSearch-verified Mermin/GHZ/Pan-2000 facts before encoding.
- Built the Mermin–GHZ channel (3 measurements + consistency + falsifier + TestablePrediction).
- Two single-line scaffold fixes (markdown-comment wrap; `disjointFrom_of_upper_lt_lower'`).
- Axiom-clean; full build clean; benchmark 213→216; committed.
