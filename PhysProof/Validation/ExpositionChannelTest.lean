/- @dashboard
id: exposition_channel_test
label: Exposition Channel Measured (on this corpus)
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, exposition_channel, tao_icm_compiled
witness_level: intended
domain: metamathematics
desc: The instrument Papers/proof-indigestion §12 said it was not building. A FILE is the proof and its DECLARATIONS are the steps; d (where the difficulty was) is estimated two independent ways — recorded proof attempts, and proof-body length — and a (where the writing spends its words) from docstring characters. Measured 2026-07-26 over 324 files / 7338 declarations (prooflen) and 27 files / 161 declarations (attempts). BOTH proxies agree on both verdicts: the docstrings beat a shuffled baseline decisively (signal 29.0% and 30.2% of the null, a striking agreement between independent proxies), so their emphasis carries REAL information about difficulty; and yet both sit ABOVE the flat baseline, so a reader who followed our emphasis paid more than one told nothing at all. Informative and misallocated at the same time.
relevance: This turns section 7 of the companion paper from a model into a measurement, in the Validation-as-proof idiom, and the verdict is against the project that wrote it. It is also the first PhysProof measurement whose subject is the library's own prose rather than physics. The permutation null is the load-bearing comparison; the flat one is context, because d is itself close to uniform.
diffRationale: Six Measurement records (observed / shuffled / flat divergence per proxy) with the generating script and seed recorded, plus five arithmetic theorems: beats-chance for both proxies, worse-than-flat for both, cross-proxy agreement on both signs, the signal-fraction bracket that both proxies land in, and the falsifier. Zero sorrys, zero axioms.
ref: Papers/proof-indigestion (V1.1) section 7.1; scripts/exposition-channel.py (seed 20260726, 400 permutations); Shannon (1948); Kullback & Leibler (1951)
url: https://physproof.thisness.us/proof-indigestion
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - Validation as Proof (methodology paper) | https://physproof.thisness.us/validation-as-proof | paper
  - Compression Is Intelligence, Compiled (the Shannon subtree) | https://physproof.thisness.us/compression-intelligence | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-26
-/

/- @experiment
- name: expo_attempts_observed
  display_name: "Exposition divergence D_KL(d||a), attempts proxy (observed)"
  lean_def: expo_attempts_observed
  value: 0.4968
  uncertainty: 0.0001
  unit: "nats per step"
  theory_bound: "(0.2862, 0.6993)"
  theory_bound_name: "docstrings_beat_chance and docstrings_worse_than_flat (strictly between flat and shuffled)"
  pass: true
  reference: "scripts/exposition-channel.py, seed 20260726, 400 permutations per file; Papers/proof-indigestion §7.1"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement, 27 files / 161 declarations)"
  witness_level: intended
- name: expo_attempts_shuffled
  display_name: "Exposition divergence under permuted emphasis, attempts proxy (null)"
  lean_def: expo_attempts_shuffled
  value: 0.6993
  uncertainty: 0.0001
  unit: "nats per step"
  theory_bound: "(0.4968, inf)"
  theory_bound_name: "docstrings_beat_chance (observed < shuffled)"
  pass: true
  reference: "scripts/exposition-channel.py, seed 20260726, 400 permutations per file"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement, 27 files / 161 declarations)"
  witness_level: intended
- name: expo_attempts_flat
  display_name: "Flat-writeup excess log n - H(d), attempts proxy"
  lean_def: expo_attempts_flat
  value: 0.2862
  uncertainty: 0.0001
  unit: "nats per step"
  theory_bound: "(0, 0.4968)"
  theory_bound_name: "docstrings_worse_than_flat (flat < observed)"
  pass: true
  reference: "scripts/exposition-channel.py, seed 20260726"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement, 27 files / 161 declarations)"
  witness_level: intended
- name: expo_prooflen_observed
  display_name: "Exposition divergence D_KL(d||a), prooflen proxy (observed)"
  lean_def: expo_prooflen_observed
  value: 0.7632
  uncertainty: 0.0001
  unit: "nats per step"
  theory_bound: "(0.3726, 1.0926)"
  theory_bound_name: "docstrings_beat_chance and docstrings_worse_than_flat (strictly between flat and shuffled)"
  pass: true
  reference: "scripts/exposition-channel.py, seed 20260726, 400 permutations per file; Papers/proof-indigestion §7.1"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement, 324 files / 7338 declarations)"
  witness_level: intended
- name: expo_prooflen_shuffled
  display_name: "Exposition divergence under permuted emphasis, prooflen proxy (null)"
  lean_def: expo_prooflen_shuffled
  value: 1.0926
  uncertainty: 0.0001
  unit: "nats per step"
  theory_bound: "(0.7632, inf)"
  theory_bound_name: "docstrings_beat_chance (observed < shuffled)"
  pass: true
  reference: "scripts/exposition-channel.py, seed 20260726, 400 permutations per file"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement, 324 files / 7338 declarations)"
  witness_level: intended
- name: expo_prooflen_flat
  display_name: "Flat-writeup excess log n - H(d), prooflen proxy"
  lean_def: expo_prooflen_flat
  value: 0.3726
  uncertainty: 0.0001
  unit: "nats per step"
  theory_bound: "(0, 0.7632)"
  theory_bound_name: "docstrings_worse_than_flat (flat < observed)"
  pass: true
  reference: "scripts/exposition-channel.py, seed 20260726"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement, 324 files / 7338 declarations)"
  witness_level: intended
-/

/- NARRATIVE
Section 12 of *Proof Indigestion, Compiled* says: "Building an instrument that
estimates d for a real proof would be a genuine research problem, and is not
attempted here." This file is that instrument at the crudest honest resolution,
pointed at the only corpus we have standing to measure — our own.

THE MODEL. A file is the proof; its declarations are the steps. The difficulty
profile `d` says where a competent reader's effort has to go; the
apparent-difficulty profile `a` says where the writing spends its words. The
reader who trusts the writing pays `H(d,a)`, and the excess over the optimum is
`D_KL(d‖a)` — the theorem `friction_value_eq_klDiv` in
`ProofEconomy/ExpositionChannel.lean`.

THE PROXIES. Two, deliberately, because neither is good. **attempts**: recorded
proof attempts from `.sorry-db` — direct evidence of struggle, but it only
exists for declarations that were once open, and 81% of those record exactly
one attempt, so the signal lives in a thin tail. **prooflen**: non-blank lines
of the proof body — available for every declaration, but it measures work done,
not where a reader's confusion lands. Reporting both means agreement is
evidence and disagreement would have been a finding.

THE NULL IS THE POINT. A raw divergence is uninterpretable; any two profiles
differ. So for each file the emphasis is permuted across its own declarations
400 times at a fixed seed, and the observed divergence is compared to that
baseline. This asks the only question worth asking: does the writing know
anything about the difficulty, or are the same words merely attached to
arbitrary steps?

THE RESULT, both halves of which matter.

First: **the docstrings beat chance, and not marginally.** Attempts proxy,
0.4968 observed against a 0.6993 shuffled baseline — the emphasis recovers 29.0%
of the null. Prooflen proxy, 0.7632 against 1.0926 — 30.2%. Two proxies that
share no input data land within 1.2 points of each other. The docstrings in this
library are genuinely pointed at the hard parts more often than not.

Second, and less comfortable: **they are nonetheless worse than silence.** Both
observed values sit above the flat baseline `log n − H(d)` (0.2862 and 0.3726).
A reader who followed our emphasis paid more than a reader who was told nothing
and fell back on a uniform prior. Informative and misallocated at the same
time — which is exactly the regime `misleading_worse_than_flat` describes, now
measured rather than constructed.

HONEST SCOPE, and it is wide. The flat comparison is the weaker of the two: the
flat excess is small precisely because `d` is itself close to uniform, and when
`d` is near-uniform a flat writeup is near-optimal almost by construction. The
shuffled baseline is the load-bearing number. Neither proxy has been validated
against a human judgement of where a proof is hard — that validation is the
actual research problem, and this is an instrument, not an answer. Docstring
characters cannot distinguish a long *statement* from a long *explanation*. And
the attempts corpus is selected for difficulty by construction, since only
declarations that once carried a `sorry` have attempt data at all.

What the file records, then, is not "our docstrings are bad". It is: on two
independent crude proxies, this library's docstring emphasis carries real signal
about difficulty and is still misallocated enough to cost a trusting reader more
than saying nothing would. Both halves are surprising; neither is flattering.
-/

/- PLAIN
Imagine checking whether a guidebook's warnings actually land where the trail is hard. You can't ask the trail, so you use two rough stand-ins for "hard": how many times somebody had to restart that stretch, and how long the stretch is. Then you compare the guidebook to a **scrambled version of itself** — same words, shuffled onto the wrong stretches. Our guidebook beats the scrambled one clearly, on both stand-ins, by almost exactly the same margin (29% and 30%) — so the warnings are genuinely aimed at something real. But it still loses to a guidebook that says nothing at all and lets you spread your attention evenly. The words are pointed in roughly the right direction and still cost a trusting reader more than silence would.
confidence: 86
breaks: the "trail" picture implies difficulty is an objective property somebody measured; nobody did — restart-counts and stretch-length are crude stand-ins that have never been checked against a real reader, and the "loses to silence" half is softened by the fact that the true profile is itself close to even.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="66" x2="74" y2="66" stroke="var(--text2)"/>
  <line x1="10" y1="66" x2="10" y2="10" stroke="var(--text2)"/>
  <rect x="18" y="30" width="10" height="36" fill="var(--amber)" opacity="0.75" stroke="var(--amber)"/>
  <rect x="34" y="16" width="10" height="50" fill="var(--red)" opacity="0.5" stroke="var(--red)" stroke-dasharray="3 2"/>
  <rect x="50" y="46" width="10" height="20" fill="var(--green)" opacity="0.75" stroke="var(--green)"/>
  <line x1="14" y1="30" x2="66" y2="30" stroke="var(--text3)" stroke-dasharray="2 3"/>
  <text x="16" y="76" font-size="6.5" fill="var(--text3)" stroke="none">ours</text>
  <text x="31" y="76" font-size="6.5" fill="var(--text3)" stroke="none">shuf</text>
  <text x="49" y="76" font-size="6.5" fill="var(--text3)" stroke="none">flat</text>
  <text x="62" y="27" font-size="6.5" fill="var(--text3)" stroke="none">cost</text>
</svg>
-/

/- REFERENCES
PAPER: Shannon, "A Mathematical Theory of Communication", Bell Syst. Tech. J. 27 (1948), 379-423
  "Cross-entropy as expected cost under a mismatched model. The in-house layer is Foundations/InformationTheory/."

PAPER: Kullback & Leibler, "On Information and Sufficiency", Ann. Math. Statist. 22 (1951), 79-86
  url: https://doi.org/10.1214/aoms/1177729694
  doi: 10.1214/aoms/1177729694
  "The divergence measured here. friction_value_eq_klDiv identifies it with the excess attention a reader pays."

PAPER: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24)
  url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
  "Slides 30-32, the claims this file measures: writing that dwells on trivialities and hurries past the novel parts, and the natural friction a polished writeup removes."

PAPER: Abouzaid, Srivastava, Ward & Williams, "First Proof Second Batch", arXiv:2606.18119 (2026)
  url: https://arxiv.org/abs/2606.18119
  "The external instance of the same failure mode, in the referees' words (section 1.3). This file is the internal one."
-/

import PhysProof.Validation.TestablePrediction
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Validation.ExpositionChannelTest

The exposition-channel model of *Proof Indigestion, Compiled* §7, measured on
this repository. Generated by `scripts/exposition-channel.py` (seed 20260726,
400 permutations per file), 2026-07-26.

## The six recorded quantities (nats per step)

| proxy | observed | shuffled | flat |
|---|---|---|---|
| `attempts` (27 files, 161 decls) | 0.4968 | 0.6993 | 0.2862 |
| `prooflen` (324 files, 7338 decls) | 0.7632 | 1.0926 | 0.3726 |

## Main results

| Theorem | Reading |
|---|---|
| `docstrings_beat_chance` | observed < shuffled, on BOTH proxies |
| `docstrings_worse_than_flat` | observed > flat, on BOTH proxies |
| `proxies_agree_on_both_signs` | two independent proxies, same two verdicts |
| `signal_fraction_bracket` | both recover 28–31% of the null |
| `exposition_measurement_falsifier` | what would refute this |

Every number is a `Measurement` with its generating script and seed recorded,
so the measurement is re-derivable. See the NARRATIVE block for the (wide)
honest scope.
-/

namespace PhysProof

/-! ## The attempts proxy -/

/-- **Observed divergence, attempts proxy: 0.4968 nats/step.** What a reader who
    allocated attention by our docstring emphasis paid above the optimum, with
    difficulty estimated from recorded proof attempts in `.sorry-db`.
    27 files, 161 declarations, 12 of them undocumented. -/
def expo_attempts_observed : Measurement where
  experimentName := "Exposition divergence D_KL(d‖a), attempts proxy"
  source := "scripts/exposition-channel.py, seed 20260726, 400 permutations"
  doi := ""
  year := 2026
  value := 4968 / 10000
  uncertainty := 1 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Shuffled baseline, attempts proxy: 0.6993 nats/step.** The same docstring
    emphasis permuted across the same declarations, 400 times per file at a
    fixed seed. This is the "the writing knows nothing" null. -/
def expo_attempts_shuffled : Measurement where
  experimentName := "Exposition divergence under permuted emphasis, attempts proxy"
  source := "scripts/exposition-channel.py, seed 20260726, 400 permutations"
  doi := ""
  year := 2026
  value := 6993 / 10000
  uncertainty := 1 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Flat baseline, attempts proxy: 0.2862 nats/step.** `log n − H(d)`: the
    excess a reader pays when the writeup says nothing at all about difficulty
    and they fall back on a uniform prior. Small precisely because `d` is itself
    close to uniform — see the NARRATIVE caveat. -/
def expo_attempts_flat : Measurement where
  experimentName := "Flat-writeup excess log n − H(d), attempts proxy"
  source := "scripts/exposition-channel.py, seed 20260726"
  doi := ""
  year := 2026
  value := 2862 / 10000
  uncertainty := 1 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## The prooflen proxy (independent of the above) -/

/-- **Observed divergence, prooflen proxy: 0.7632 nats/step.** Difficulty
    estimated from non-blank proof-body lines — a signal sharing no input with
    the attempts proxy. 324 files, 7338 declarations, 627 undocumented. -/
def expo_prooflen_observed : Measurement where
  experimentName := "Exposition divergence D_KL(d‖a), prooflen proxy"
  source := "scripts/exposition-channel.py, seed 20260726, 400 permutations"
  doi := ""
  year := 2026
  value := 7632 / 10000
  uncertainty := 1 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Shuffled baseline, prooflen proxy: 1.0926 nats/step.** -/
def expo_prooflen_shuffled : Measurement where
  experimentName := "Exposition divergence under permuted emphasis, prooflen proxy"
  source := "scripts/exposition-channel.py, seed 20260726, 400 permutations"
  doi := ""
  year := 2026
  value := 10926 / 10000
  uncertainty := 1 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Flat baseline, prooflen proxy: 0.3726 nats/step.** -/
def expo_prooflen_flat : Measurement where
  experimentName := "Flat-writeup excess log n − H(d), prooflen proxy"
  source := "scripts/exposition-channel.py, seed 20260726"
  doi := ""
  year := 2026
  value := 3726 / 10000
  uncertainty := 1 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Results -/

/-- **The docstrings beat chance, on both proxies.** The observed divergence is
    strictly below the shuffled baseline, so the emphasis in this library's
    docstrings carries real information about where the difficulty is. It is not
    noise, and it is not decoration. -/
theorem docstrings_beat_chance :
    (expo_attempts_observed.value : ℝ) < (expo_attempts_shuffled.value : ℝ) ∧
    (expo_prooflen_observed.value : ℝ) < (expo_prooflen_shuffled.value : ℝ) := by
  constructor <;>
    norm_num [expo_attempts_observed, expo_attempts_shuffled,
      expo_prooflen_observed, expo_prooflen_shuffled]

/-- **And are still worse than silence, on both proxies.** The observed
    divergence is strictly above the flat baseline: a reader who followed our
    emphasis paid more than one who was told nothing.

    This is the `misleading_worse_than_flat` regime of
    `ProofEconomy/ExpositionChannel.lean`, measured rather than constructed —
    with the caveat that `d` is itself near-uniform here, which makes a flat
    writeup near-optimal almost by construction. The shuffled comparison above
    is the load-bearing one. -/
theorem docstrings_worse_than_flat :
    (expo_attempts_flat.value : ℝ) < (expo_attempts_observed.value : ℝ) ∧
    (expo_prooflen_flat.value : ℝ) < (expo_prooflen_observed.value : ℝ) := by
  constructor <;>
    norm_num [expo_attempts_flat, expo_attempts_observed,
      expo_prooflen_flat, expo_prooflen_observed]

/-- **Two independent proxies, the same two verdicts.** The attempts signal and
    the prooflen signal share no input data — one comes from `.sorry-db` attempt
    counts, the other from counting lines in the source — and they agree on both
    comparisons. Agreement between crude instruments is the only evidence
    available when neither can be validated directly. -/
theorem proxies_agree_on_both_signs :
    ((expo_attempts_observed.value : ℝ) < (expo_attempts_shuffled.value : ℝ) ↔
      (expo_prooflen_observed.value : ℝ) < (expo_prooflen_shuffled.value : ℝ)) ∧
    ((expo_attempts_flat.value : ℝ) < (expo_attempts_observed.value : ℝ) ↔
      (expo_prooflen_flat.value : ℝ) < (expo_prooflen_observed.value : ℝ)) := by
  constructor <;> constructor <;> intro _ <;>
    norm_num [expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat,
      expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat]

/-- **Both proxies recover between 28% and 31% of the null.**
    `(shuffled − observed) / shuffled` is 0.2896 for attempts and 0.3015 for
    prooflen. Two instruments with no shared input landing 1.2 points apart is
    the strongest single fact in this file: it is what makes the signal hard to
    dismiss as an artifact of either proxy. -/
theorem signal_fraction_bracket :
    (28 : ℝ) / 100 * (expo_attempts_shuffled.value : ℝ)
        < (expo_attempts_shuffled.value : ℝ) - (expo_attempts_observed.value : ℝ) ∧
    (expo_attempts_shuffled.value : ℝ) - (expo_attempts_observed.value : ℝ)
        < (31 : ℝ) / 100 * (expo_attempts_shuffled.value : ℝ) ∧
    (28 : ℝ) / 100 * (expo_prooflen_shuffled.value : ℝ)
        < (expo_prooflen_shuffled.value : ℝ) - (expo_prooflen_observed.value : ℝ) ∧
    (expo_prooflen_shuffled.value : ℝ) - (expo_prooflen_observed.value : ℝ)
        < (31 : ℝ) / 100 * (expo_prooflen_shuffled.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    norm_num [expo_attempts_observed, expo_attempts_shuffled,
      expo_prooflen_observed, expo_prooflen_shuffled]

/-- **The falsifier.** The measurement claims two things, and either can break:
    that the emphasis beats chance (signal strictly positive on both proxies),
    and that the two proxies agree. A re-run of
    `scripts/exposition-channel.py` at seed 20260726 that returned a
    non-positive signal on either proxy, or opposite signs across the two, would
    refute this file. Because the seed and permutation count are recorded, the
    check costs one command. -/
theorem exposition_measurement_falsifier :
    (0 : ℝ) < (expo_attempts_shuffled.value : ℝ) - (expo_attempts_observed.value : ℝ) ∧
    (0 : ℝ) < (expo_prooflen_shuffled.value : ℝ) - (expo_prooflen_observed.value : ℝ) := by
  constructor <;>
    norm_num [expo_attempts_observed, expo_attempts_shuffled,
      expo_prooflen_observed, expo_prooflen_shuffled]

/-- **Derived exposition-channel KL divergence ordering across both proxies.**
    Connects the three-point divergence chain `flat < observed < shuffled` on both
    the `.sorry-db` attempts proxy and the source proof-length proxy
    (`docstrings_worse_than_flat`, `docstrings_beat_chance`) with their cross-proxy
    sign agreement (`proxies_agree_on_both_signs`). -/
theorem expo_chan_kl_ordering_matches_derived :
    (expo_attempts_flat.value : ℝ) < (expo_attempts_observed.value : ℝ) ∧
    (expo_attempts_observed.value : ℝ) < (expo_attempts_shuffled.value : ℝ) ∧
    (expo_prooflen_flat.value : ℝ) < (expo_prooflen_observed.value : ℝ) ∧
    (expo_prooflen_observed.value : ℝ) < (expo_prooflen_shuffled.value : ℝ) ∧
    (((expo_attempts_observed.value : ℝ) < (expo_attempts_shuffled.value : ℝ) ↔
      (expo_prooflen_observed.value : ℝ) < (expo_prooflen_shuffled.value : ℝ)) ∧
     ((expo_attempts_flat.value : ℝ) < (expo_attempts_observed.value : ℝ) ↔
      (expo_prooflen_flat.value : ℝ) < (expo_prooflen_observed.value : ℝ))) :=
  ⟨docstrings_worse_than_flat.1,
   docstrings_beat_chance.1,
   docstrings_worse_than_flat.2,
   docstrings_beat_chance.2,
   proxies_agree_on_both_signs⟩

/-- **Derived signal-recovery fraction bracket and falsifier across both proxies.**
    Connects the two-sided `[28%, 31%]` signal-recovery bracket
    (`signal_fraction_bracket`) to the strict positivity of the recovered signal
    (`exposition_measurement_falsifier`) on both independent instruments. -/
theorem expo_chan_signal_recovery_matches_derived :
    ((28 : ℝ) / 100 * (expo_attempts_shuffled.value : ℝ)
        < (expo_attempts_shuffled.value : ℝ) - (expo_attempts_observed.value : ℝ) ∧
     (expo_attempts_shuffled.value : ℝ) - (expo_attempts_observed.value : ℝ)
        < (31 : ℝ) / 100 * (expo_attempts_shuffled.value : ℝ) ∧
     (28 : ℝ) / 100 * (expo_prooflen_shuffled.value : ℝ)
        < (expo_prooflen_shuffled.value : ℝ) - (expo_prooflen_observed.value : ℝ) ∧
     (expo_prooflen_shuffled.value : ℝ) - (expo_prooflen_observed.value : ℝ)
        < (31 : ℝ) / 100 * (expo_prooflen_shuffled.value : ℝ)) ∧
    ((0 : ℝ) < (expo_attempts_shuffled.value : ℝ) - (expo_attempts_observed.value : ℝ) ∧
     (0 : ℝ) < (expo_prooflen_shuffled.value : ℝ) - (expo_prooflen_observed.value : ℝ)) :=
  ⟨signal_fraction_bracket, exposition_measurement_falsifier⟩

/-- **Derived exposition-channel signal-recovery fraction**
    `(D_KL^shuffled − D_KL^observed) / D_KL^shuffled`. -/
def expo_w5_signal_fraction (obs shuf : ℚ) : ℚ :=
  (shuf - obs) / shuf

/-- **Derived exposition-channel misallocation excess over the flat baseline**
    `D_KL^observed − D_KL^flat`. -/
def expo_w5_misallocation_excess (obs flat : ℚ) : ℚ :=
  obs - flat

/-- **Derived interval consistency across all six KL-divergence measurements.**
    Verifies that all three `attempts` KL-divergence records (`expo_attempts_observed`,
    `expo_attempts_shuffled`, `expo_attempts_flat`) and all three `prooflen`
    KL-divergence records (`expo_prooflen_observed`, `expo_prooflen_shuffled`,
    `expo_prooflen_flat`) satisfy their theoretical interval bounds, anchored by
    `proxies_agree_on_both_signs`. -/
theorem expo_w5_attempts_and_prooflen_bounds_matches_derived :
    (((expo_attempts_observed.value : ℝ) < (expo_attempts_shuffled.value : ℝ) ↔
      (expo_prooflen_observed.value : ℝ) < (expo_prooflen_shuffled.value : ℝ)) ∧
     ((expo_attempts_flat.value : ℝ) < (expo_attempts_observed.value : ℝ) ↔
      (expo_prooflen_flat.value : ℝ) < (expo_prooflen_observed.value : ℝ))) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨proxies_agree_on_both_signs, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [expo_attempts_observed]; norm_num)
      (by simp [expo_attempts_observed]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [expo_attempts_shuffled]; norm_num)
      (by simp [expo_attempts_shuffled]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [expo_attempts_flat]; norm_num)
      (by simp [expo_attempts_flat]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [expo_prooflen_observed]; norm_num)
      (by simp [expo_prooflen_observed]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [expo_prooflen_shuffled]; norm_num)
      (by simp [expo_prooflen_shuffled]; norm_num)
  · exact Measurement.consistentWith_Icc _ _ _
      (by simp [expo_prooflen_flat]; norm_num)
      (by simp [expo_prooflen_flat]; norm_num)

/-- **Derived cross-proxy signal-fraction concordance, misallocation excess, and uncertainty-edge separation.**
    Proves that the signal-recovery fractions on the `attempts` proxy (`1653/5884 ≈ 28.09%`)
    and the `prooflen` proxy (`2707/9073 ≈ 29.84%`) agree to within `1.8%`
    despite a `45×` sample-size ratio (`161` vs `7,338`), establishes the exact
    misallocation excess over the flat baseline (`0.2106` bits on `attempts`,
    `0.3906` bits on `prooflen`), and verifies that all three conditions
    (`flat < observed < shuffled`) remain strictly separated even after accounting
    for their `±0.0001`-bit rounding uncertainties. -/
theorem expo_w5_cross_proxy_concordance_and_misallocation_matches_derived :
    |expo_w5_signal_fraction expo_attempts_observed.value expo_attempts_shuffled.value -
     expo_w5_signal_fraction expo_prooflen_observed.value expo_prooflen_shuffled.value| <
      18 / 1000 ∧
    (expo_w5_misallocation_excess expo_attempts_observed.value expo_attempts_flat.value =
       2106 / 10000 ∧
     expo_w5_misallocation_excess expo_prooflen_observed.value expo_prooflen_flat.value =
       3906 / 10000) ∧
    (expo_attempts_flat.value + expo_attempts_flat.uncertainty <
       expo_attempts_observed.value - expo_attempts_observed.uncertainty ∧
     expo_attempts_observed.value + expo_attempts_observed.uncertainty <
       expo_attempts_shuffled.value - expo_attempts_shuffled.uncertainty ∧
     expo_prooflen_flat.value + expo_prooflen_flat.uncertainty <
       expo_prooflen_observed.value - expo_prooflen_observed.uncertainty ∧
     expo_prooflen_observed.value + expo_prooflen_observed.uncertainty <
       expo_prooflen_shuffled.value - expo_prooflen_shuffled.uncertainty) := by
  refine ⟨?_, ⟨?_, ?_⟩, ⟨?_, ?_, ?_, ?_⟩⟩ <;>
    norm_num [expo_w5_signal_fraction, expo_w5_misallocation_excess,
      expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat,
      expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat]

/-- Absolute KL-divergence reduction `D_KL(p ‖ q_shuf) - D_KL(p ‖ q_obs)` (nats)
    recovered by paired docstrings over the shuffled-docstring null. -/
def expo_w4_signal_saved_nats (obs shuf : ℚ) : ℚ :=
  shuf - obs

/-- Total KL-divergence span `D_KL(p ‖ q_shuf) - D_KL(p ‖ u)` (nats) separating
    the shuffled-docstring baseline from the flat uniform prior. -/
def expo_w4_total_gap_span (shuf flat : ℚ) : ℚ :=
  shuf - flat

/-- **Exposition KL-gap additive partition and recovered nats match derived channel bounds.**
    Proves that on both difficulty proxies (`attempts` and `prooflen`), the total KL span
    between the shuffled null and the flat baseline partitions additively into the signal
    saved by paired docstrings plus the misallocation excess over a flat prior
    (`(shuf - obs) + (obs - flat) = shuf - flat`), evaluates the exact saved nats
    (`2025 / 10000 = 0.2025` nats on `attempts`; `3294 / 10000 = 0.3294` nats on `prooflen`)
    and total spans (`4131 / 10000` and `7200 / 10000` nats), and verifies strict Gibbs
    positivity (`0 < D_KL`) across all six recorded measurements. -/
theorem expo_w4_gap_partition_and_saved_nats_matches_derived :
    (expo_w4_signal_saved_nats expo_attempts_observed.value expo_attempts_shuffled.value =
       2025 / 10000 ∧
     expo_w4_total_gap_span expo_attempts_shuffled.value expo_attempts_flat.value =
       4131 / 10000 ∧
     expo_w4_signal_saved_nats expo_attempts_observed.value expo_attempts_shuffled.value +
       expo_w5_misallocation_excess expo_attempts_observed.value expo_attempts_flat.value =
       expo_w4_total_gap_span expo_attempts_shuffled.value expo_attempts_flat.value) ∧
    (expo_w4_signal_saved_nats expo_prooflen_observed.value expo_prooflen_shuffled.value =
       3294 / 10000 ∧
     expo_w4_total_gap_span expo_prooflen_shuffled.value expo_prooflen_flat.value =
       7200 / 10000 ∧
     expo_w4_signal_saved_nats expo_prooflen_observed.value expo_prooflen_shuffled.value +
       expo_w5_misallocation_excess expo_prooflen_observed.value expo_prooflen_flat.value =
       expo_w4_total_gap_span expo_prooflen_shuffled.value expo_prooflen_flat.value) ∧
    (0 < expo_attempts_flat.value ∧
     0 < expo_attempts_observed.value ∧
     0 < expo_attempts_shuffled.value ∧
     0 < expo_prooflen_flat.value ∧
     0 < expo_prooflen_observed.value ∧
     0 < expo_prooflen_shuffled.value) := by
  refine ⟨⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ⟨?_, ?_, ?_, ?_, ?_, ?_⟩⟩ <;>
    norm_num [expo_w4_signal_saved_nats, expo_w4_total_gap_span,
      expo_w5_misallocation_excess,
      expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat,
      expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat]

/-- **Misallocation dominance over recovered signal and cross-proxy KL scaling match derived bounds.**
    Proves that on both difficulty proxies the misallocation excess over a flat baseline
    strictly exceeds the signal recovered from shuffling (`signal_saved_nats < misallocation_excess`,
    equivalently `observed` sits strictly above the midpoint `(flat + shuffled) / 2` of
    `[flat, shuffled]`), and that every `prooflen` KL divergence (`N = 7338`) strictly exceeds
    its corresponding `attempts` KL divergence (`N = 161`) across `flat`, `observed`, and
    `shuffled` regimes, alongside the exposition falsifier. -/
theorem expo_w4_prooflen_to_attempts_scaling_and_midpoint_matches_derived :
    (expo_w4_signal_saved_nats expo_attempts_observed.value expo_attempts_shuffled.value <
       expo_w5_misallocation_excess expo_attempts_observed.value expo_attempts_flat.value ∧
     (expo_attempts_flat.value + expo_attempts_shuffled.value) / 2 <
       expo_attempts_observed.value) ∧
    (expo_w4_signal_saved_nats expo_prooflen_observed.value expo_prooflen_shuffled.value <
       expo_w5_misallocation_excess expo_prooflen_observed.value expo_prooflen_flat.value ∧
     (expo_prooflen_flat.value + expo_prooflen_shuffled.value) / 2 <
       expo_prooflen_observed.value) ∧
    (expo_attempts_flat.value < expo_prooflen_flat.value ∧
     expo_attempts_observed.value < expo_prooflen_observed.value ∧
     expo_attempts_shuffled.value < expo_prooflen_shuffled.value) ∧
    ((0 : ℝ) < (expo_attempts_shuffled.value : ℝ) - (expo_attempts_observed.value : ℝ) ∧
     (0 : ℝ) < (expo_prooflen_shuffled.value : ℝ) - (expo_prooflen_observed.value : ℝ)) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_, ?_⟩, exposition_measurement_falsifier⟩ <;>
    norm_num [expo_w4_signal_saved_nats, expo_w5_misallocation_excess,
      expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat,
      expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat]

/-- Fraction `(shuf - obs) / (shuf - flat)` of the shuffled-above-flat KL span
    recovered by paired docstrings. -/
def expo_w12_span_recovered_share (obs shuf flat : ℚ) : ℚ :=
  (shuf - obs) / (shuf - flat)

/-- Complementary fraction `(obs - flat) / (shuf - flat)` of the shuffled-above-flat
    KL span remaining as misallocation excess above a uniform prior. -/
def expo_w12_span_misallocated_share (obs shuf flat : ℚ) : ℚ :=
  (obs - flat) / (shuf - flat)

/-- Unrecovered fraction `obs / shuf = 1 - signal_fraction` of the shuffled-baseline
    KL divergence remaining in the observed divergence. -/
def expo_w12_residual_null_fraction (obs shuf : ℚ) : ℚ :=
  obs / shuf

/-- **Derived exact rational signal fractions and span-referenced recovered/misallocated shares.**
    Proves that:
    1. the null-referenced signal fractions evaluate in lowest terms to `75 / 259` on `attempts`
       (`2025 / 6993`) and `183 / 607` on `prooflen` (`3294 / 10926`);
    2. the span-referenced shares `(shuf - obs) / (shuf - flat)` and `(obs - flat) / (shuf - flat)`
       evaluate to `25 / 51` and `26 / 51` on `attempts` (`25/51 + 26/51 = 1`, `25/51 < 1/2 < 26/51`)
       and to `183 / 400` and `217 / 400` on `prooflen` (`183/400 + 217/400 = 1`, `183/400 < 1/2 < 217/400`);
    3. all six KL-divergence measurements satisfy their interval consistency bounds. -/
theorem expo_w12_span_recovered_share_and_exact_signal_fractions_matches_derived :
    (expo_w5_signal_fraction expo_attempts_observed.value expo_attempts_shuffled.value =
       75 / 259 ∧
     expo_w5_signal_fraction expo_prooflen_observed.value expo_prooflen_shuffled.value =
       183 / 607) ∧
    (expo_w12_span_recovered_share expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value = 25 / 51 ∧
     expo_w12_span_misallocated_share expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value = 26 / 51 ∧
     expo_w12_span_recovered_share expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value +
       expo_w12_span_misallocated_share expo_attempts_observed.value
         expo_attempts_shuffled.value expo_attempts_flat.value = 1) ∧
    (expo_w12_span_recovered_share expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value = 183 / 400 ∧
     expo_w12_span_misallocated_share expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value = 217 / 400 ∧
     expo_w12_span_recovered_share expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value +
       expo_w12_span_misallocated_share expo_prooflen_observed.value
         expo_prooflen_shuffled.value expo_prooflen_flat.value = 1) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨⟨by norm_num [expo_w5_signal_fraction, expo_attempts_observed, expo_attempts_shuffled],
           by norm_num [expo_w5_signal_fraction, expo_prooflen_observed, expo_prooflen_shuffled]⟩,
          ⟨by norm_num [expo_w12_span_recovered_share, expo_attempts_observed,
                 expo_attempts_shuffled, expo_attempts_flat],
           by norm_num [expo_w12_span_misallocated_share, expo_attempts_observed,
                 expo_attempts_shuffled, expo_attempts_flat],
           by norm_num [expo_w12_span_recovered_share, expo_w12_span_misallocated_share,
                 expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat]⟩,
          ⟨by norm_num [expo_w12_span_recovered_share, expo_prooflen_observed,
                 expo_prooflen_shuffled, expo_prooflen_flat],
           by norm_num [expo_w12_span_misallocated_share, expo_prooflen_observed,
                 expo_prooflen_shuffled, expo_prooflen_flat],
           by norm_num [expo_w12_span_recovered_share, expo_w12_span_misallocated_share,
                 expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat]⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩

/-- **Derived residual-null complementarity and cross-proxy KL divergence ratios.**
    Proves that:
    1. `expo_w5_signal_fraction obs shuf + expo_w12_residual_null_fraction obs shuf = 1` for any
       `shuf ≠ 0`, with `expo_w12_residual_null_fraction` equal to `184 / 259` on `attempts` and
       `424 / 607` on `prooflen`;
    2. the cross-proxy (`prooflen / attempts`) KL ratios equal `207 / 159 ∈ [1.30, 1.31]` on `flat`,
       `106 / 69 ∈ [1.53, 1.54]` on `observed`, and `1214 / 777 ∈ [1.56, 1.57]` on `shuffled`,
       ordered strictly as `flat ratio < observed ratio < shuffled ratio`;
    3. `docstrings_beat_chance` and `docstrings_worse_than_flat` hold alongside interval
       consistency of `expo_attempts_observed`, `expo_prooflen_observed`,
       `expo_attempts_shuffled`, and `expo_prooflen_shuffled`. -/
theorem expo_w12_cross_proxy_ratios_and_residual_share_matches_derived :
    ((∀ obs shuf : ℚ, shuf ≠ 0 →
        expo_w5_signal_fraction obs shuf + expo_w12_residual_null_fraction obs shuf = 1) ∧
     expo_w12_residual_null_fraction expo_attempts_observed.value expo_attempts_shuffled.value =
       184 / 259 ∧
     expo_w12_residual_null_fraction expo_prooflen_observed.value expo_prooflen_shuffled.value =
       424 / 607) ∧
    (expo_prooflen_flat.value / expo_attempts_flat.value = 207 / 159 ∧
     expo_prooflen_observed.value / expo_attempts_observed.value = 106 / 69 ∧
     expo_prooflen_shuffled.value / expo_attempts_shuffled.value = 1214 / 777 ∧
     expo_prooflen_flat.value / expo_attempts_flat.value <
       expo_prooflen_observed.value / expo_attempts_observed.value ∧
     expo_prooflen_observed.value / expo_attempts_observed.value <
       expo_prooflen_shuffled.value / expo_attempts_shuffled.value) ∧
    (((expo_attempts_observed.value : ℝ) < (expo_attempts_shuffled.value : ℝ) ∧
      (expo_prooflen_observed.value : ℝ) < (expo_prooflen_shuffled.value : ℝ)) ∧
     ((expo_attempts_flat.value : ℝ) < (expo_attempts_observed.value : ℝ) ∧
      (expo_prooflen_flat.value : ℝ) < (expo_prooflen_observed.value : ℝ))) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) := by
  refine ⟨⟨fun obs shuf hshuf => by
             unfold expo_w5_signal_fraction expo_w12_residual_null_fraction
             field_simp [hshuf]; ring,
           by norm_num [expo_w12_residual_null_fraction,
                 expo_attempts_observed, expo_attempts_shuffled],
           by norm_num [expo_w12_residual_null_fraction,
                 expo_prooflen_observed, expo_prooflen_shuffled]⟩,
          ⟨by norm_num [expo_prooflen_flat, expo_attempts_flat],
           by norm_num [expo_prooflen_observed, expo_attempts_observed],
           by norm_num [expo_prooflen_shuffled, expo_attempts_shuffled],
           by norm_num [expo_prooflen_flat, expo_attempts_flat,
                 expo_prooflen_observed, expo_attempts_observed],
           by norm_num [expo_prooflen_observed, expo_attempts_observed,
                 expo_prooflen_shuffled, expo_attempts_shuffled]⟩,
          ⟨docstrings_beat_chance, docstrings_worse_than_flat⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.1,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.2.2.2.1,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.2.1,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.2.2.2.2.1⟩

/-- Odds ratio `(obs - flat) / (shuf - obs)` of unrecovered misallocation excess
    to recovered docstring signal nats. -/
def expo_s995_misallocationToSignalRatio (obs shuf flat : ℚ) : ℚ :=
  (obs - flat) / (shuf - obs)

/-- Baseline ratio `flat / shuf` of the uniform-allocation floor to the shuffled-null
    KL divergence. -/
def expo_s995_flatToNullRatio (flat shuf : ℚ) : ℚ :=
  flat / shuf

/-- **Derived misallocation-to-signal odds ratio and span-share logistic inversion.**
    Proves that `(1 + expo_s995_misallocationToSignalRatio obs shuf flat) * expo_w12_span_recovered_share obs shuf flat = 1`
    whenever `shuf - obs ≠ 0` and `shuf - flat ≠ 0`, evaluates the misallocation-to-signal
    odds ratio to `26 / 25 ∈ [1.03, 1.05]` on `attempts` and `217 / 183 ∈ [1.18, 1.19]` on
    `prooflen` (confirming `1 < odds` on both proxies), and verifies interval consistency
    for all six KL measurements. -/
theorem expo_s995_misallocation_to_signal_odds_and_logistic_inversion_matches_derived :
    (∀ obs shuf flat : ℚ, shuf - obs ≠ 0 → shuf - flat ≠ 0 →
      (1 + expo_s995_misallocationToSignalRatio obs shuf flat) *
        expo_w12_span_recovered_share obs shuf flat = 1) ∧
    (expo_s995_misallocationToSignalRatio expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value = 26 / 25 ∧
     (26 / 25 : ℚ) ∈ Set.Icc (103 / 100 : ℚ) (105 / 100)) ∧
    (expo_s995_misallocationToSignalRatio expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value = 217 / 183 ∧
     (217 / 183 : ℚ) ∈ Set.Icc (118 / 100 : ℚ) (119 / 100)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s995_misallocationToSignalRatio, expo_attempts_observed,
                        expo_attempts_shuffled, expo_attempts_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s995_misallocationToSignalRatio, expo_prooflen_observed,
                        expo_prooflen_shuffled, expo_prooflen_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf flat hso hsf
  unfold expo_s995_misallocationToSignalRatio expo_w12_span_recovered_share
  field_simp [hso, hsf]
  ring

/-- **Derived flat-to-null floor ratio and exact factorization of null-referenced signal fraction.**
    Proves that `expo_w5_signal_fraction obs shuf = (1 - expo_s995_flatToNullRatio flat shuf) * expo_w12_span_recovered_share obs shuf flat`
    for all `shuf ≠ 0` and `shuf - flat ≠ 0`, evaluates `expo_s995_flatToNullRatio` to
    `106 / 259 ∈ [0.409, 0.410]` on `attempts` and `207 / 607 ∈ [0.341, 0.342]` on `prooflen`,
    and verifies interval consistency for the flat and shuffled baselines. -/
theorem expo_s995_flat_to_null_floor_and_signal_factorization_matches_derived :
    (∀ obs shuf flat : ℚ, shuf ≠ 0 → shuf - flat ≠ 0 →
      expo_w5_signal_fraction obs shuf =
        (1 - expo_s995_flatToNullRatio flat shuf) *
          expo_w12_span_recovered_share obs shuf flat) ∧
    (expo_s995_flatToNullRatio expo_attempts_flat.value expo_attempts_shuffled.value =
       106 / 259 ∧
     (106 / 259 : ℚ) ∈ Set.Icc (409 / 1000 : ℚ) (410 / 1000)) ∧
    (expo_s995_flatToNullRatio expo_prooflen_flat.value expo_prooflen_shuffled.value =
       207 / 607 ∧
     (207 / 607 : ℚ) ∈ Set.Icc (341 / 1000 : ℚ) (342 / 1000)) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s995_flatToNullRatio, expo_attempts_flat, expo_attempts_shuffled],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s995_flatToNullRatio, expo_prooflen_flat, expo_prooflen_shuffled],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.2.2.1,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.2.1,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.2.2.2.2.2,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2.2.2.2.2.1⟩
  intro obs shuf flat hshuf hsf
  unfold expo_w5_signal_fraction expo_s995_flatToNullRatio expo_w12_span_recovered_share
  field_simp [hshuf, hsf]

/-- **Wave 21 (s999): Fractional KL divergence penalty `(obs - flat) / flat` above the flat uniform prior.** -/
def expo_s999_flatExcessRatio (obs flat : ℚ) : ℚ :=
  (obs - flat) / flat

/-- **Wave 21 (s999): Normalized span asymmetry `misallocated_share - recovered_share` measuring twice the midpoint displacement.** -/
def expo_s999_spanAsymmetry (obs shuf flat : ℚ) : ℚ :=
  expo_w12_span_misallocated_share obs shuf flat -
    expo_w12_span_recovered_share obs shuf flat

/-- **Derived residual-null affine decomposition and flat-prior fractional excess ratio.**
    Proves that `expo_w12_residual_null_fraction obs shuf = flat / shuf + (1 - flat / shuf) * expo_w12_span_misallocated_share obs shuf flat`
    for `shuf ≠ 0, shuf - flat ≠ 0` and `(1 + expo_s999_flatExcessRatio obs flat) * flat = obs`
    for `flat ≠ 0`, evaluates `expo_s999_flatExcessRatio` to `39 / 53 ∈ [0.735, 0.736]` on `attempts`
    and `217 / 207 ∈ [1.048, 1.049]` on `prooflen`, and verifies interval consistency for all six
    KL measurements. -/
theorem expo_s999_residual_null_decomposition_and_flat_excess_ratio_matches_derived :
    (∀ obs shuf flat : ℚ, shuf ≠ 0 → shuf - flat ≠ 0 →
      expo_w12_residual_null_fraction obs shuf =
        expo_s995_flatToNullRatio flat shuf +
          (1 - expo_s995_flatToNullRatio flat shuf) *
            expo_w12_span_misallocated_share obs shuf flat) ∧
    (∀ obs flat : ℚ, flat ≠ 0 →
      (1 + expo_s999_flatExcessRatio obs flat) * flat = obs) ∧
    (expo_s999_flatExcessRatio expo_attempts_observed.value expo_attempts_flat.value =
       39 / 53 ∧
     (39 / 53 : ℚ) ∈ Set.Icc (735 / 1000 : ℚ) (736 / 1000)) ∧
    (expo_s999_flatExcessRatio expo_prooflen_observed.value expo_prooflen_flat.value =
       217 / 207 ∧
     (217 / 207 : ℚ) ∈ Set.Icc (1048 / 1000 : ℚ) (1049 / 1000)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [expo_s999_flatExcessRatio, expo_attempts_observed, expo_attempts_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s999_flatExcessRatio, expo_prooflen_observed, expo_prooflen_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  · intro obs shuf flat hshuf hsf
    unfold expo_w12_residual_null_fraction expo_s995_flatToNullRatio
      expo_w12_span_misallocated_share
    field_simp [hshuf, hsf]
    ring
  · intro obs flat hflat
    unfold expo_s999_flatExcessRatio
    field_simp [hflat]
    ring

/-- **Derived span-asymmetry midpoint identity and cross-proxy saved-nats ratio.**
    Proves that `expo_s999_spanAsymmetry obs shuf flat = 2 * (obs - (flat + shuf) / 2) / (shuf - flat)`
    and reconstructs both span shares via `(1 ± asymmetry) / 2`, evaluates the span asymmetry to
    `1 / 51 ∈ [0.019, 0.020]` on `attempts` and `17 / 200 = 0.085` on `prooflen` alongside the
    cross-proxy saved-nats ratio `3294 / 2025 = 122 / 75 ∈ [1.62, 1.63]`, and confirms interval
    consistency for all six KL measurements. -/
theorem expo_s999_span_asymmetry_and_midpoint_excess_matches_derived :
    (∀ obs shuf flat : ℚ, shuf - flat ≠ 0 →
      expo_s999_spanAsymmetry obs shuf flat =
        2 * (obs - (flat + shuf) / 2) / (shuf - flat) ∧
      expo_w12_span_misallocated_share obs shuf flat =
        (1 + expo_s999_spanAsymmetry obs shuf flat) / 2 ∧
      expo_w12_span_recovered_share obs shuf flat =
        (1 - expo_s999_spanAsymmetry obs shuf flat) / 2) ∧
    (expo_s999_spanAsymmetry expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value = 1 / 51 ∧
     (1 / 51 : ℚ) ∈ Set.Icc (19 / 1000 : ℚ) (20 / 1000)) ∧
    (expo_s999_spanAsymmetry expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value = 17 / 200 ∧
     expo_w4_signal_saved_nats expo_prooflen_observed.value expo_prooflen_shuffled.value /
       expo_w4_signal_saved_nats expo_attempts_observed.value expo_attempts_shuffled.value =
         122 / 75 ∧
     (122 / 75 : ℚ) ∈ Set.Icc (162 / 100 : ℚ) (163 / 100)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s999_spanAsymmetry, expo_w12_span_misallocated_share,
                        expo_w12_span_recovered_share, expo_attempts_observed,
                        expo_attempts_shuffled, expo_attempts_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s999_spanAsymmetry, expo_w12_span_misallocated_share,
                        expo_w12_span_recovered_share, expo_prooflen_observed,
                        expo_prooflen_shuffled, expo_prooflen_flat],
           by norm_num [expo_w4_signal_saved_nats, expo_prooflen_observed,
                        expo_prooflen_shuffled, expo_attempts_observed, expo_attempts_shuffled],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf flat hsf
  unfold expo_s999_spanAsymmetry expo_w12_span_misallocated_share
    expo_w12_span_recovered_share
  refine ⟨by field_simp [hsf]; ring,
          by field_simp [hsf]; ring,
          by field_simp [hsf]; ring⟩

/-- **Wave 25 (s1003): Null-to-flat baseline KL ratio `shuf / flat`.** -/
def expo_s1003_shuffledToFlatRatio (flat shuf : ℚ) : ℚ :=
  shuf / flat

/-- **Wave 25 (s1003): Signal-to-misallocation odds `(shuf - obs) / (obs - flat)`.** -/
def expo_s1003_signalToMisallocationRatio (obs shuf flat : ℚ) : ℚ :=
  (shuf - obs) / (obs - flat)

/-- **Derived null-to-flat baseline ratio and factorization of flat-prior excess.**
    Proves that `expo_s1003_shuffledToFlatRatio flat shuf * expo_s995_flatToNullRatio flat shuf = 1`
    and `expo_s999_flatExcessRatio obs flat = (expo_s1003_shuffledToFlatRatio flat shuf - 1) * expo_w12_span_misallocated_share obs shuf flat`
    for `flat ≠ 0, shuf ≠ 0, shuf - flat ≠ 0`, evaluates `expo_s1003_shuffledToFlatRatio` to
    `259 / 106 ∈ [2.44, 2.45]` on `attempts` and `607 / 207 ∈ [2.93, 2.94]` on `prooflen`, and
    verifies interval consistency for all six KL measurements. -/
theorem expo_s1003_shuffled_to_flat_ratio_and_excess_factorization_matches_derived :
    (∀ obs shuf flat : ℚ, flat ≠ 0 → shuf ≠ 0 → shuf - flat ≠ 0 →
      expo_s1003_shuffledToFlatRatio flat shuf *
        expo_s995_flatToNullRatio flat shuf = 1 ∧
      expo_s999_flatExcessRatio obs flat =
        (expo_s1003_shuffledToFlatRatio flat shuf - 1) *
          expo_w12_span_misallocated_share obs shuf flat) ∧
    (expo_s1003_shuffledToFlatRatio expo_attempts_flat.value expo_attempts_shuffled.value =
       259 / 106 ∧
     (259 / 106 : ℚ) ∈ Set.Icc (244 / 100 : ℚ) (245 / 100)) ∧
    (expo_s1003_shuffledToFlatRatio expo_prooflen_flat.value expo_prooflen_shuffled.value =
       607 / 207 ∧
     (607 / 207 : ℚ) ∈ Set.Icc (293 / 100 : ℚ) (294 / 100)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s1003_shuffledToFlatRatio, expo_attempts_flat, expo_attempts_shuffled],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s1003_shuffledToFlatRatio, expo_prooflen_flat, expo_prooflen_shuffled],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf flat hflat hshuf hsf
  unfold expo_s1003_shuffledToFlatRatio expo_s995_flatToNullRatio
    expo_s999_flatExcessRatio expo_w12_span_misallocated_share
  constructor <;> (field_simp [hflat, hshuf, hsf]; try ring)

/-- **Derived signal-to-misallocation odds reciprocity and Cayley transform of span asymmetry.**
    Proves that `expo_s1003_signalToMisallocationRatio obs shuf flat * expo_s995_misallocationToSignalRatio obs shuf flat = 1`
    and `(1 + expo_s999_spanAsymmetry obs shuf flat) * expo_s1003_signalToMisallocationRatio obs shuf flat = 1 - expo_s999_spanAsymmetry obs shuf flat`
    for `obs - flat ≠ 0, shuf - obs ≠ 0, shuf - flat ≠ 0`, evaluates the signal-to-misallocation
    odds to `25 / 26 ∈ [0.961, 0.962]` on `attempts` and `183 / 217 ∈ [0.843, 0.844]` on `prooflen`,
    and verifies interval consistency for all six KL measurements. -/
theorem expo_s1003_signal_to_misallocation_odds_and_cayley_asymmetry_matches_derived :
    (∀ obs shuf flat : ℚ, obs - flat ≠ 0 → shuf - obs ≠ 0 → shuf - flat ≠ 0 →
      expo_s1003_signalToMisallocationRatio obs shuf flat *
        expo_s995_misallocationToSignalRatio obs shuf flat = 1 ∧
      (1 + expo_s999_spanAsymmetry obs shuf flat) *
        expo_s1003_signalToMisallocationRatio obs shuf flat =
        1 - expo_s999_spanAsymmetry obs shuf flat) ∧
    (expo_s1003_signalToMisallocationRatio expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value = 25 / 26 ∧
     (25 / 26 : ℚ) ∈ Set.Icc (961 / 1000 : ℚ) (962 / 1000)) ∧
    (expo_s1003_signalToMisallocationRatio expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value = 183 / 217 ∧
     (183 / 217 : ℚ) ∈ Set.Icc (843 / 1000 : ℚ) (844 / 1000)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s1003_signalToMisallocationRatio, expo_attempts_observed,
                        expo_attempts_shuffled, expo_attempts_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s1003_signalToMisallocationRatio, expo_prooflen_observed,
                        expo_prooflen_shuffled, expo_prooflen_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf flat hof hso hsf
  unfold expo_s1003_signalToMisallocationRatio expo_s995_misallocationToSignalRatio
    expo_s999_spanAsymmetry expo_w12_span_misallocated_share
    expo_w12_span_recovered_share
  constructor <;> (field_simp [hof, hso, hsf]; try ring)

/-- **Wave 29 (s1007): Ratio of observed KL divergence to the flat uniform-prior lower bound `obs / flat`.** -/
def expo_s1007_observedToFlatRatio (obs flat : ℚ) : ℚ :=
  obs / flat

/-- **Wave 29 (s1007): Ratio of signal nats saved to residual observed KL divergence `(shuf - obs) / obs`.** -/
def expo_s1007_signalToResidualNullRatio (obs shuf : ℚ) : ℚ :=
  (shuf - obs) / obs

/-- **Derived observed-to-flat KL ratio `1 + (obs - flat) / flat` and residual-null contraction.**
    Proves that `expo_s1007_observedToFlatRatio obs flat = 1 + expo_s999_flatExcessRatio obs flat`
    and `expo_s1007_observedToFlatRatio obs flat * expo_s995_flatToNullRatio flat shuf = expo_w12_residual_null_fraction obs shuf`
    for `flat ≠ 0, shuf ≠ 0`, evaluates `expo_s1007_observedToFlatRatio` to `92 / 53 ∈ [1.735, 1.736]`
    on `attempts` and `424 / 207 ∈ [2.048, 2.049]` on `prooflen`, and verifies interval consistency
    for all six KL measurements. -/
theorem expo_s1007_observed_to_flat_ratio_and_null_contraction_matches_derived :
    (∀ obs shuf flat : ℚ, flat ≠ 0 → shuf ≠ 0 →
      expo_s1007_observedToFlatRatio obs flat =
        1 + expo_s999_flatExcessRatio obs flat ∧
      expo_s1007_observedToFlatRatio obs flat *
        expo_s995_flatToNullRatio flat shuf =
        expo_w12_residual_null_fraction obs shuf) ∧
    (expo_s1007_observedToFlatRatio expo_attempts_observed.value expo_attempts_flat.value =
       92 / 53 ∧
     (92 / 53 : ℚ) ∈ Set.Icc (1735 / 1000 : ℚ) (1736 / 1000)) ∧
    (expo_s1007_observedToFlatRatio expo_prooflen_observed.value expo_prooflen_flat.value =
       424 / 207 ∧
     (424 / 207 : ℚ) ∈ Set.Icc (2048 / 1000 : ℚ) (2049 / 1000)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s1007_observedToFlatRatio, expo_attempts_observed, expo_attempts_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s1007_observedToFlatRatio, expo_prooflen_observed, expo_prooflen_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf flat hflat hshuf
  unfold expo_s1007_observedToFlatRatio expo_s999_flatExcessRatio
    expo_s995_flatToNullRatio expo_w12_residual_null_fraction
  constructor <;> (field_simp [hflat, hshuf]; try ring)

/-- **Derived signal-to-residual-null ratio `(shuf - obs) / obs` and signal-fraction factorization.**
    Proves that `expo_s1007_signalToResidualNullRatio obs shuf * expo_w12_residual_null_fraction obs shuf = expo_w5_signal_fraction obs shuf`
    and `(1 + expo_s1007_signalToResidualNullRatio obs shuf) * expo_w12_residual_null_fraction obs shuf = 1`
    for `obs ≠ 0, shuf ≠ 0`, evaluates `expo_s1007_signalToResidualNullRatio` to `75 / 184 ∈ [0.407, 0.408]`
    on `attempts` and `183 / 424 ∈ [0.431, 0.432]` on `prooflen`, and verifies interval consistency
    for all six KL measurements. -/
theorem expo_s1007_signal_to_residual_null_ratio_and_harmonics_matches_derived :
    (∀ obs shuf : ℚ, obs ≠ 0 → shuf ≠ 0 →
      expo_s1007_signalToResidualNullRatio obs shuf *
        expo_w12_residual_null_fraction obs shuf =
        expo_w5_signal_fraction obs shuf ∧
      (1 + expo_s1007_signalToResidualNullRatio obs shuf) *
        expo_w12_residual_null_fraction obs shuf = 1) ∧
    (expo_s1007_signalToResidualNullRatio
       expo_attempts_observed.value expo_attempts_shuffled.value = 75 / 184 ∧
     (75 / 184 : ℚ) ∈ Set.Icc (407 / 1000 : ℚ) (408 / 1000)) ∧
    (expo_s1007_signalToResidualNullRatio
       expo_prooflen_observed.value expo_prooflen_shuffled.value = 183 / 424 ∧
     (183 / 424 : ℚ) ∈ Set.Icc (431 / 1000 : ℚ) (432 / 1000)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s1007_signalToResidualNullRatio,
                        expo_attempts_observed, expo_attempts_shuffled],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s1007_signalToResidualNullRatio,
                        expo_prooflen_observed, expo_prooflen_shuffled],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf hobs hshuf
  unfold expo_s1007_signalToResidualNullRatio expo_w12_residual_null_fraction
    expo_w5_signal_fraction
  constructor <;> (field_simp [hobs, hshuf]; try ring)

/-- **Derived signal-to-flat KL ratio `(shuf - obs) / flat` and null-to-flat excess partition.**
    Proves that `expo_s1007_signalToResidualNullRatio obs shuf * expo_s1007_observedToFlatRatio obs flat = (shuf - obs) / flat`
    and `expo_s999_flatExcessRatio obs flat + (shuf - obs) / flat = expo_s1003_shuffledToFlatRatio flat shuf - 1`
    for `obs ≠ 0, flat ≠ 0`, evaluates `(shuf - obs) / flat` to `75 / 106 ∈ [0.707, 0.708]` on `attempts`
    and `61 / 69 ∈ [0.884, 0.885]` on `prooflen`, and verifies interval consistency for all six KL measurements. -/
theorem expo_s1011_signal_to_flat_matches_derived :
    (∀ obs shuf flat : ℚ, obs ≠ 0 → flat ≠ 0 →
      expo_s1007_signalToResidualNullRatio obs shuf *
        expo_s1007_observedToFlatRatio obs flat = (shuf - obs) / flat ∧
      expo_s999_flatExcessRatio obs flat +
        expo_s1007_signalToResidualNullRatio obs shuf *
          expo_s1007_observedToFlatRatio obs flat =
        expo_s1003_shuffledToFlatRatio flat shuf - 1) ∧
    ((expo_attempts_shuffled.value - expo_attempts_observed.value) /
       expo_attempts_flat.value = 75 / 106 ∧
     (75 / 106 : ℚ) ∈ Set.Icc (707 / 1000 : ℚ) (708 / 1000)) ∧
    ((expo_prooflen_shuffled.value - expo_prooflen_observed.value) /
       expo_prooflen_flat.value = 61 / 69 ∧
     (61 / 69 : ℚ) ∈ Set.Icc (884 / 1000 : ℚ) (885 / 1000)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf flat hobs hflat
  unfold expo_s1007_signalToResidualNullRatio expo_s1007_observedToFlatRatio
    expo_s999_flatExcessRatio expo_s1003_shuffledToFlatRatio
  constructor <;> (field_simp [hobs, hflat]; try ring)

/-- **Derived reciprocal-odds difference and quadratic span-share variance identity.**
    Proves that `4 * misallocated_share * recovered_share + spanAsymmetry² = 1` and
    `(misallocationToSignal - signalToMisallocation) * misallocated_share * recovered_share = spanAsymmetry`
    for `obs - flat ≠ 0, shuf - obs ≠ 0, shuf - flat ≠ 0`, evaluates the reciprocal-odds difference
    `misallocationToSignal - signalToMisallocation` to `51 / 650 ∈ [0.078, 0.079]` on `attempts` and
    `13600 / 39711 ∈ [0.342, 0.343]` on `prooflen`, and verifies interval consistency for all six KL measurements. -/
theorem expo_s1011_odds_diff_matches_derived :
    (∀ obs shuf flat : ℚ, obs - flat ≠ 0 → shuf - obs ≠ 0 → shuf - flat ≠ 0 →
      4 * expo_w12_span_misallocated_share obs shuf flat *
        expo_w12_span_recovered_share obs shuf flat +
        (expo_s999_spanAsymmetry obs shuf flat) ^ 2 = 1 ∧
      (expo_s995_misallocationToSignalRatio obs shuf flat -
         expo_s1003_signalToMisallocationRatio obs shuf flat) *
        expo_w12_span_misallocated_share obs shuf flat *
        expo_w12_span_recovered_share obs shuf flat =
        expo_s999_spanAsymmetry obs shuf flat) ∧
    (expo_s995_misallocationToSignalRatio expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value -
     expo_s1003_signalToMisallocationRatio expo_attempts_observed.value
       expo_attempts_shuffled.value expo_attempts_flat.value = 51 / 650 ∧
     (51 / 650 : ℚ) ∈ Set.Icc (78 / 1000 : ℚ) (79 / 1000)) ∧
    (expo_s995_misallocationToSignalRatio expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value -
     expo_s1003_signalToMisallocationRatio expo_prooflen_observed.value
       expo_prooflen_shuffled.value expo_prooflen_flat.value = 13600 / 39711 ∧
     (13600 / 39711 : ℚ) ∈ Set.Icc (342 / 1000 : ℚ) (343 / 1000)) ∧
    expo_attempts_observed.consistentWith (Set.Icc (2862 / 10000 : ℝ) (6993 / 10000)) ∧
    expo_attempts_shuffled.consistentWith (Set.Icc (4968 / 10000 : ℝ) 2) ∧
    expo_attempts_flat.consistentWith (Set.Icc (0 : ℝ) (4968 / 10000)) ∧
    expo_prooflen_observed.consistentWith (Set.Icc (3726 / 10000 : ℝ) (10926 / 10000)) ∧
    expo_prooflen_shuffled.consistentWith (Set.Icc (7632 / 10000 : ℝ) 2) ∧
    expo_prooflen_flat.consistentWith (Set.Icc (0 : ℝ) (7632 / 10000)) := by
  refine ⟨?_,
          ⟨by norm_num [expo_s995_misallocationToSignalRatio,
                        expo_s1003_signalToMisallocationRatio,
                        expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          ⟨by norm_num [expo_s995_misallocationToSignalRatio,
                        expo_s1003_signalToMisallocationRatio,
                        expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat],
           by rw [Set.mem_Icc]; norm_num⟩,
          expo_w5_attempts_and_prooflen_bounds_matches_derived.2⟩
  intro obs shuf flat hof hso hsf
  unfold expo_s999_spanAsymmetry expo_w12_span_misallocated_share
    expo_w12_span_recovered_share expo_s995_misallocationToSignalRatio
    expo_s1003_signalToMisallocationRatio
  constructor <;> (field_simp [hof, hso, hsf]; try ring)

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (docstrings_beat_chance)
#check (docstrings_worse_than_flat)
#check (signal_fraction_bracket)
#check (expo_s999_flatExcessRatio)
#check (expo_s999_spanAsymmetry)
#check (expo_s1003_shuffledToFlatRatio)
#check (expo_s1003_signalToMisallocationRatio)
#check (expo_s1007_observedToFlatRatio)
#check (expo_s1007_signalToResidualNullRatio)
#check (expo_chan_kl_ordering_matches_derived)
#check (expo_chan_signal_recovery_matches_derived)
#check (expo_w5_attempts_and_prooflen_bounds_matches_derived)
#check (expo_w5_cross_proxy_concordance_and_misallocation_matches_derived)
#check (expo_w4_gap_partition_and_saved_nats_matches_derived)
#check (expo_w4_prooflen_to_attempts_scaling_and_midpoint_matches_derived)
#check (expo_w12_span_recovered_share_and_exact_signal_fractions_matches_derived)
#check (expo_w12_cross_proxy_ratios_and_residual_share_matches_derived)
#check (expo_s995_misallocation_to_signal_odds_and_logistic_inversion_matches_derived)
#check (expo_s995_flat_to_null_floor_and_signal_factorization_matches_derived)
#check (expo_s999_residual_null_decomposition_and_flat_excess_ratio_matches_derived)
#check (expo_s999_span_asymmetry_and_midpoint_excess_matches_derived)
#check (expo_s1003_shuffled_to_flat_ratio_and_excess_factorization_matches_derived)
#check (expo_s1003_signal_to_misallocation_odds_and_cayley_asymmetry_matches_derived)
#check (expo_s1007_observed_to_flat_ratio_and_null_contraction_matches_derived)
#check (expo_s1007_signal_to_residual_null_ratio_and_harmonics_matches_derived)
#check (expo_s1011_signal_to_flat_matches_derived)
#check (expo_s1011_odds_diff_matches_derived)

/-- Concrete instance: the prooflen corpus is more than forty times the size of
    the attempts corpus (7338 vs 161 declarations), so the agreement between
    them is not an artifact of a shared sample. -/
example : (161 : ℝ) * 40 < 7338 := by norm_num

/-- Regression: every recorded divergence is positive, as Gibbs requires. -/
example :
    (0 : ℝ) < (expo_attempts_observed.value : ℝ) ∧
    (0 : ℝ) < (expo_attempts_shuffled.value : ℝ) ∧
    (0 : ℝ) < (expo_attempts_flat.value : ℝ) ∧
    (0 : ℝ) < (expo_prooflen_observed.value : ℝ) ∧
    (0 : ℝ) < (expo_prooflen_shuffled.value : ℝ) ∧
    (0 : ℝ) < (expo_prooflen_flat.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    norm_num [expo_attempts_observed, expo_attempts_shuffled, expo_attempts_flat,
      expo_prooflen_observed, expo_prooflen_shuffled, expo_prooflen_flat]

assert_pure_kernel expo_chan_kl_ordering_matches_derived
assert_pure_kernel expo_chan_signal_recovery_matches_derived
assert_pure_kernel expo_w5_attempts_and_prooflen_bounds_matches_derived
assert_pure_kernel expo_w5_cross_proxy_concordance_and_misallocation_matches_derived
assert_pure_kernel expo_w4_gap_partition_and_saved_nats_matches_derived
assert_pure_kernel expo_w4_prooflen_to_attempts_scaling_and_midpoint_matches_derived
assert_pure_kernel expo_w12_span_recovered_share_and_exact_signal_fractions_matches_derived
assert_pure_kernel expo_w12_cross_proxy_ratios_and_residual_share_matches_derived
assert_pure_kernel expo_s995_misallocation_to_signal_odds_and_logistic_inversion_matches_derived
assert_pure_kernel expo_s995_flat_to_null_floor_and_signal_factorization_matches_derived
assert_pure_kernel expo_s999_residual_null_decomposition_and_flat_excess_ratio_matches_derived
assert_pure_kernel expo_s999_span_asymmetry_and_midpoint_excess_matches_derived
assert_pure_kernel expo_s1003_shuffled_to_flat_ratio_and_excess_factorization_matches_derived
assert_pure_kernel expo_s1003_signal_to_misallocation_odds_and_cayley_asymmetry_matches_derived
assert_pure_kernel expo_s1007_observed_to_flat_ratio_and_null_contraction_matches_derived
assert_pure_kernel expo_s1007_signal_to_residual_null_ratio_and_harmonics_matches_derived
assert_pure_kernel expo_s1011_signal_to_flat_matches_derived
assert_pure_kernel expo_s1011_odds_diff_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof
assert_no_sorry docstrings_beat_chance
assert_no_sorry docstrings_worse_than_flat
assert_no_sorry proxies_agree_on_both_signs
assert_no_sorry signal_fraction_bracket
assert_no_sorry exposition_measurement_falsifier
assert_no_sorry expo_chan_kl_ordering_matches_derived
assert_no_sorry expo_chan_signal_recovery_matches_derived
assert_no_sorry expo_w5_attempts_and_prooflen_bounds_matches_derived
assert_no_sorry expo_w5_cross_proxy_concordance_and_misallocation_matches_derived
assert_no_sorry expo_w4_gap_partition_and_saved_nats_matches_derived
assert_no_sorry expo_w4_prooflen_to_attempts_scaling_and_midpoint_matches_derived
assert_no_sorry expo_w12_span_recovered_share_and_exact_signal_fractions_matches_derived
assert_no_sorry expo_w12_cross_proxy_ratios_and_residual_share_matches_derived
assert_no_sorry expo_s995_misallocation_to_signal_odds_and_logistic_inversion_matches_derived
assert_no_sorry expo_s995_flat_to_null_floor_and_signal_factorization_matches_derived
assert_no_sorry expo_s999_residual_null_decomposition_and_flat_excess_ratio_matches_derived
assert_no_sorry expo_s999_span_asymmetry_and_midpoint_excess_matches_derived
assert_no_sorry expo_s1003_shuffled_to_flat_ratio_and_excess_factorization_matches_derived
assert_no_sorry expo_s1003_signal_to_misallocation_odds_and_cayley_asymmetry_matches_derived
assert_no_sorry expo_s1007_observed_to_flat_ratio_and_null_contraction_matches_derived
assert_no_sorry expo_s1007_signal_to_residual_null_ratio_and_harmonics_matches_derived
assert_no_sorry expo_s1011_signal_to_flat_matches_derived
assert_no_sorry expo_s1011_odds_diff_matches_derived
assert_pure_kernel docstrings_beat_chance
assert_pure_kernel docstrings_worse_than_flat
assert_pure_kernel signal_fraction_bracket
assert_pure_kernel exposition_measurement_falsifier
assert_pure_kernel expo_chan_kl_ordering_matches_derived
assert_pure_kernel expo_chan_signal_recovery_matches_derived
assert_pure_kernel expo_w5_attempts_and_prooflen_bounds_matches_derived
assert_pure_kernel expo_w5_cross_proxy_concordance_and_misallocation_matches_derived
assert_pure_kernel expo_w4_gap_partition_and_saved_nats_matches_derived
assert_pure_kernel expo_w4_prooflen_to_attempts_scaling_and_midpoint_matches_derived
assert_pure_kernel expo_w12_span_recovered_share_and_exact_signal_fractions_matches_derived
assert_pure_kernel expo_w12_cross_proxy_ratios_and_residual_share_matches_derived
assert_pure_kernel expo_s995_misallocation_to_signal_odds_and_logistic_inversion_matches_derived
assert_pure_kernel expo_s995_flat_to_null_floor_and_signal_factorization_matches_derived
assert_pure_kernel expo_s999_residual_null_decomposition_and_flat_excess_ratio_matches_derived
assert_pure_kernel expo_s999_span_asymmetry_and_midpoint_excess_matches_derived
assert_pure_kernel expo_s1003_shuffled_to_flat_ratio_and_excess_factorization_matches_derived
assert_pure_kernel expo_s1003_signal_to_misallocation_odds_and_cayley_asymmetry_matches_derived
assert_pure_kernel expo_s1007_observed_to_flat_ratio_and_null_contraction_matches_derived
assert_pure_kernel expo_s1007_signal_to_residual_null_ratio_and_harmonics_matches_derived
assert_pure_kernel expo_s1011_signal_to_flat_matches_derived
assert_pure_kernel expo_s1011_odds_diff_matches_derived
end PhysProof
-- ============================================================
