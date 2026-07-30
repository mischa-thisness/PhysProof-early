/- @dashboard
id: awareness_rich_benchmark
label: AWARENESS · rich A4 — interval→point bridge (s612 shape bug repaired)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone, awareness_capstone_empirical
witness_level: intended
desc: The bridge that lets the rich capstone satisfy the Core A4 SHAPE over the REAL nine-entry PDG/CODATA benchmark — each interval entry projects to a point entry whose errorBound is the theory window's HALF-WIDTH (not the experimental σ, whose reading the s612 audit proved unsatisfiable-or-tautological). At ε = 1, Core A4 over the projection says exactly "measured inside theory window": satisfiable, non-tautological, and implied by the already-proved physproof_A4_empirical.
relevance: Core A4's σ-budget reading was the documented shape bug (Core.lean:222-232). This module repairs it WITHOUT touching Core: the projection reinterprets errorBound as window half-width, so the stub {0,0,1} benchmark and every σ-form consumer stay untouched, while Rich.lean's capstone gets a Core-shaped A4 leg over nine real measurements whose window checks each ride an existing Validation consistency theorem.
diffRationale: One noncomputable projection def, the entry-level bridge lemma (Icc containment → half-width deviation bound, pure interval arithmetic), the benchmark-level projection + anchoring theorem instantiated on pdgCodataBenchmarkEmpirical, and a positivity lemma showing the budget is real (no 0-budget tautology collapse). Zero axioms, zero sorrys, no native_decide — fully pure-kernel.
ref: Core.lean A4 shape caveat (s612); Empirical.lean (EmpiricallyAnchoredInterval, physproof_A4_empirical, s647 Rydberg tight bound); docs/WITNESS-DEPTH.md
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
-/

/- NARRATIVE
The session-612 audit documented a shape bug in Core A4: reading errorBound as the
experimental σ makes the predicate unsatisfiable for the one genuine Lean-derived
prediction (Rydberg misses by ~1e11 σ) and tautological for recorded constants
(collapse to predicted = measured). Empirical.lean supplied the honest form —
interval membership over the real nine-entry PDG/CODATA benchmark — but left the
Core-shaped predicate stranded at the stub {0,0,1} entry. This module builds the
missing bridge, additively. IntervalBenchmarkExperiment.toPoint projects an
interval entry to a Core BenchmarkExperiment whose predicted is the window
midpoint, measured is the measurement's central value, and errorBound is the
window HALF-WIDTH — the reading under which Core A4 at ε = 1 says precisely
"the measured value lies inside the theory window." The entry-level bridge
(toPoint_anchored_of_consistent) is pure interval arithmetic: Icc containment of
the measurement interval in the window, plus σ ≥ 0, yields the half-width
deviation bound. Mapping it over the benchmark and instantiating at
physproof_A4_empirical gives pointProjection_pdg_anchored: a Core-shaped A4
statement over nine real measurements, each window check riding its existing
Validation consistency theorem. toPoint_errorBound_pos guards against the
tautology collapse the audit flagged: for genuine windows (lo < hi) the budget is
strictly positive, so ε·errorBound is a real tolerance, not a disguised equality.
Honest scope, unchanged from Empirical.lean: of the nine entries exactly one
(Rydberg 1S-2S) is a genuine Lean-derived point prediction; the other eight are
consistency checks against deliberately wide sanity windows — the projection
changes the SHAPE of the claim, not its evidential weight. Core.lean, the stub
benchmark, and every σ-form consumer are untouched. Zero axioms, zero sorrys,
fully pure-kernel guarded.
-/

/- PLAIN
The old menu-matching rule was written so strictly that a real kitchen could
never pass it (match the printed dish to the atom) — and so loosely for canned
goods that passing meant nothing (the can matches itself). The repair: judge each
dish against the **plate-sized target zone** the recipe declares — pass if the
served dish lands anywhere in the zone. We prove the house's nine real dishes all
land in their zones (that was already proven, dish by dish), that this new
reading fits the ORIGINAL rulebook's sentence shape (so the old rulebook finally
has a real menu it can certify), and that every zone has actual width — no
zero-width zones that would sneak the old "matches itself" trick back in.
confidence: 84
breaks: "plate-sized zone" hides that eight of the nine zones are deliberately wide sanity windows and only one (Rydberg) is a sharp in-house prediction — the projection changes the claim's shape, not its evidential weight, and the docstrings say so.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="40" x2="70" y2="40" stroke="var(--text2)"/>
  <line x1="22" y1="34" x2="22" y2="46" stroke="var(--green)"/>
  <line x1="58" y1="34" x2="58" y2="46" stroke="var(--green)"/>
  <line x1="40" y1="32" x2="40" y2="48" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <circle cx="47" cy="40" r="3.4" fill="var(--amber)" stroke="var(--amber)"/>
  <path d="M43 24 h8 M47 24 v-8" stroke="var(--amber)"/>
  <path d="M22 56 h36" stroke="var(--green)" stroke-dasharray="4 3"/>
  <text x="40" y="68" font-size="7" fill="var(--text2)" stroke="none" text-anchor="middle">half-width budget</text>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.Empirical
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.RichBenchmark

**The interval→point bridge for rich A4.** `Empirical.lean` holds the honest
interval form over the real nine-entry benchmark; `Core.lean` holds the paper's
stated point-form A4 with the documented s612 shape bug. This module connects
them: project each interval entry to a point entry with

* `predicted`  := theory-window midpoint,
* `measured`   := the measurement's central value,
* `errorBound` := theory-window **half-width** (NOT the experimental σ),

so that Core A4 at `ε = 1` over the projection is literally "measured value
inside theory window" — satisfiable, non-tautological (`toPoint_errorBound_pos`),
and implied by the proved `physproof_A4_empirical`.

Consumed by `Rich.lean`: the rich system's `base.benchmark` is
`pdgCodataBenchmarkEmpirical.pointProjection`, so the grade bridge
`physproof_isAwareRich_to_declared` lands a Core-shaped `IsAware` over real
data instead of the `{0,0,1}` stub.
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-! ## The projection -/

/-- Project an interval entry to a Core `BenchmarkExperiment`: window midpoint
    as the prediction, central measured value, window half-width as the error
    budget. The half-width reading is the s612-audited repair of the σ reading
    (unsatisfiable for real predictions, tautological for constants). -/
noncomputable def IntervalBenchmarkExperiment.toPoint
    (e : IntervalBenchmarkExperiment) : BenchmarkExperiment where
  predicted  := (e.predictedLo + e.predictedHi) / 2
  measured   := (e.measured.value : ℝ)
  errorBound := (e.predictedHi - e.predictedLo) / 2

/-- Project a whole interval benchmark; non-emptiness is preserved by `map`. -/
noncomputable def IntervalBenchmark.pointProjection
    (B : IntervalBenchmark) : EmpiricalBenchmark where
  experiments := B.experiments.map IntervalBenchmarkExperiment.toPoint
  nonempty := by
    intro h
    exact B.nonempty (List.map_eq_nil_iff.mp h)

/-! ## The entry-level bridge -/

/-- **Interval consistency implies the half-width deviation bound.** If the
    measurement's `[v−σ, v+σ]` interval sits inside the theory window, then the
    central value deviates from the window midpoint by at most the half-width —
    the Core A4 inequality at `ε = 1` for the projected entry. Pure interval
    arithmetic; uses `σ ≥ 0` (`uncertainty_nonneg`). -/
theorem toPoint_anchored_of_consistent (e : IntervalBenchmarkExperiment)
    (h : e.measured.consistentWith (Set.Icc e.predictedLo e.predictedHi)) :
    |e.toPoint.predicted - e.toPoint.measured| ≤ 1 * e.toPoint.errorBound := by
  rw [Measurement.consistentWith_Icc_iff] at h
  obtain ⟨hlo, hhi⟩ := h
  have hu : (0 : ℝ) ≤ (e.measured.uncertainty : ℝ) := by
    exact_mod_cast e.measured.uncertainty_nonneg
  simp only [IntervalBenchmarkExperiment.toPoint, one_mul]
  rw [abs_le]
  constructor <;> linarith

/-- **No tautology collapse.** For a genuine window (`lo < hi`) the projected
    error budget is strictly positive — `ε · errorBound` is a real tolerance,
    not the disguised equality the s612 audit flagged for σ-of-constants. -/
theorem toPoint_errorBound_pos (e : IntervalBenchmarkExperiment)
    (hlt : e.predictedLo < e.predictedHi) : 0 < e.toPoint.errorBound := by
  simp only [IntervalBenchmarkExperiment.toPoint]
  linarith

/-! ## The benchmark-level bridge, instantiated on the real benchmark -/

/-- **Anchoring transports through the projection.** An interval-anchored
    benchmark projects to a point benchmark satisfying the Core A4 inequality
    shape at `ε = 1` on every entry. -/
theorem anchoredInterval_pointProjection {B : IntervalBenchmark}
    (h : EmpiricallyAnchoredInterval B) :
    ∀ e ∈ B.pointProjection.experiments,
      |e.predicted - e.measured| ≤ 1 * e.errorBound := by
  intro e he
  simp only [IntervalBenchmark.pointProjection, List.mem_map] at he
  obtain ⟨e', he', rfl⟩ := he
  exact toPoint_anchored_of_consistent e' (h e' he')

/-- **The real nine-entry benchmark, Core-shaped.** The projection of
    `pdgCodataBenchmarkEmpirical` satisfies Core A4's inequality at `ε = 1` on
    every entry — each window check riding its existing Validation consistency
    theorem through `physproof_A4_empirical`. This is the A4 leg `Rich.lean`
    plugs into the grade bridge. -/
theorem pointProjection_pdg_anchored :
    ∀ e ∈ pdgCodataBenchmarkEmpirical.pointProjection.experiments,
      |e.predicted - e.measured| ≤ 1 * e.errorBound :=
  anchoredInterval_pointProjection physproof_A4_empirical

-- Inline probes (CLAUDE.md Core Principle 6).
#check pointProjection_pdg_anchored
example (e : IntervalBenchmarkExperiment)
    (h : e.measured.consistentWith (Set.Icc e.predictedLo e.predictedHi)) :
    |e.toPoint.predicted - e.toPoint.measured| ≤ 1 * e.toPoint.errorBound :=
  toPoint_anchored_of_consistent e h
example : pdgCodataBenchmarkEmpirical.pointProjection.experiments.length = 9 := by
  simp [IntervalBenchmark.pointProjection, pdgCodataBenchmarkEmpirical]

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (no native_decide anywhere in this module — full pure-kernel).
namespace PhysProof.Awareness
assert_no_sorry toPoint_anchored_of_consistent
assert_no_sorry toPoint_errorBound_pos
assert_no_sorry anchoredInterval_pointProjection
assert_no_sorry pointProjection_pdg_anchored
assert_pure_kernel toPoint_anchored_of_consistent
assert_pure_kernel toPoint_errorBound_pos
assert_pure_kernel anchoredInterval_pointProjection
assert_pure_kernel pointProjection_pdg_anchored
end PhysProof.Awareness
-- ============================================================
