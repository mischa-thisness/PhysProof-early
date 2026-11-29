---
name: project_awareness_strengthening
description: s612 AWARENESS audit + 3 new axiom-free modules; the A4 σ-shape defect; paper→V3 + bundle-deploy gotcha
metadata: 
  node_type: memory
  type: project
  originSessionId: bf86f8a5-2744-4fbf-a923-11a02ac372f8
---

**s612** — Audited AWARENESS (structure/proof/paper) and added three axiom-free,
`assert_pure_kernel`-guarded modules under `PhysProof/Foundations/Awareness/`
(wired into root `PhysProof.lean`; full build green):

- **Independence.lean** — `awareness_conditions_independent`: four countermodels
  proving A1–A4 mutually **irredundant** (NOT completeness — that distinction is
  load-bearing and stated in the theorem/docstring). + `empiricallyAnchored_mono_eps`
  (needs `0 ≤ errorBound` side-condition) + `_of_sublist`.
- **Separation.lean** — `isAware_underdetermines_valence`: the four §4 negative
  propositions backed as **underdetermination/silence** (two systems, same IsAware
  base, opposite free `valence : Bool` marker), explicitly NOT "proof of no
  consciousness." + `isAware_iff_core_and_witnessed` (decidable A2∧A4 core vs
  semi-decidable A1∧A3 existential core; honest classical-`Real.decidableLT` caveat;
  NO blanket `Decidable (IsAware)`).
- **Empirical.lean** — `physproof_A4_empirical`: A4 at intended witness via a real
  9-entry PDG/CODATA **interval** benchmark (`EmpiricallyAnchoredInterval`, reuses
  `Validation/*_consistent` theorems via `fin_cases`) + `rydberg_relative_agreement`
  (the genuine headline: Lean-derived Rydberg 1S–2S tracks Parthey 2011 to 5.4e-4).

**The load-bearing finding — A4's predicate shape is a bug in the paper's Def 4.1.**
`EmpiricallyAnchored := |predicted−measured| ≤ ε·errorBound` with `errorBound = σ`
is **unsatisfiable** for any real point prediction (the only Lean-derived one,
Rydberg 1S–2S, misses by ~1e11 σ) and **tautological** for recorded constants
(forces predicted=measured). Honest fix = interval-membership (matches the
`Validation` `Measurement.consistentWith (Set.Icc lo hi)` scaffold) + a relative
budget `ε·|measured|`. The stub capstones `physproof_isAware(_unconditional)` are
untouched (everything rests on the degenerate `physproofSystem`: state=Unit, maps→[]).

**Witness-depth flag.** Added `witness_level: stub|intended` to the AWARENESS
`@dashboard` nodes + a passthrough in `scripts/extract-experiment-benchmark.py`
(defaults `stub`). No frontend pill yet (follow-up). See [[heartbeats-data-source]].

**Paper → V3** (`Papers/awareness/main.tex` + `index.html`): A4 reframe, new
independence subsection, underdetermination anchor, Prop 5.5 decidability, A2
positivity honesty, Melody "singleton"→"incompatible ruled out", conclusion
"is AWARE"→"satisfies AWARENESS". Kept the abstract "dissolves" thesis-metaphor and
did NOT refresh body stats (separate pass).

**DEPLOY GOTCHA (awareness paper).** `/awareness` is served from
`dashboard/src/assets/awareness-paper.js` (a generated string-literal bundle of
`Papers/awareness/index.html`), produced by `node scripts/bundle-awareness-paper.js`.
This is **NOT** wired into `make deploy` — after editing `index.html` you MUST run
the bundler and commit the regenerated asset, then `make deploy`. (Same pattern:
`bundle-in-verse-paper.js`, `bundle-cyclic-universe-paper.js`.) Don't edit the
`*-paper.js` asset directly.

## Former index line (preserved verbatim at the s646 trim)

- [project_awareness_strengthening.md](project_awareness_strengthening.md) — **s612** — AWARENESS audit + 3 new axiom-free modules (Independence=irredundancy-not-completeness, Separation=underdetermination/decidability, Empirical=real interval A4 + Rydberg 5.4e-4); **A4 σ-shape is a bug in Def 4.1** (unsatisfiable/tautological → interval-membership); paper→V3 LIVE; `witness_level` flag; **deploy gotcha: bundle-awareness-paper.js NOT auto-wired into make deploy**
