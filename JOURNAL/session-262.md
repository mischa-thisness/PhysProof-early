# Session 262 — 2026-04-22

## Goal

Session 261 ended with three explicit items for a future run:

1. Close the quantum-gravity benchmark gap (only 2 experiments; lowest of
   all domains). Named candidate: turn session 254's
   `bdAction_2d_chain_example` into a TestablePrediction entry.
2. Add `Dimension.temperature` and `Dimension.frequency` to
   `PhysProof/Foundations/Units.lean`. 20-line PR; removes the
   "dimensionless" caveat on `AwarenessTest.lean`'s 295 K temperature
   measurement.
3. Back-populate `.axiom-dependency-matrix.json` to cover the four
   instance-specific AWARENESS axioms (A1 alphabetization-closure,
   Landauer-Bekenstein grounding, honest-count pipeline, PDG-CODATA
   benchmark). Expected outcome: each should show the four A1–A4 witness
   self-measurements from session 261.

Session 262's job was all three items. Proof-pool stays untouched: the
only two open sorrys (`BosonNParticleSpace.instCompleteSpace` and
`FermionNParticleSpace.instCompleteSpace`) are both FATIGUED Mathlib
gaps requiring the `UniformSpace.Completion` architectural refactor
session 259 post-mortemed. Touching them without that refactor would be
theater.

## Outcome

Three wins, one of them free:

1. **Units additions** (`PhysProof/Foundations/Units.lean`): two new
   `Dimension` abbreviations with full simp-lemma coverage and a
   composition identity.
   - `Dimension.temperature_` ≡ `⟨0,0,0,0,1,0,0⟩` (Θ¹, kelvin). Trailing
     underscore avoids collision with the `temperature` field projection
     on the `Dimension` struct — matching the existing convention for
     `length_`, `mass_`, `time_`.
   - `Dimension.frequency` ≡ `⟨0,0,-1,0,0,0,0⟩` (T⁻¹, hertz). No field
     collision, so no underscore suffix needed.
   - 14 simp lemmas for component access (7 per abbreviation).
   - One composition theorem: `Dimension.frequency_add_time :
     frequency + time_ = 0` — certifies that frequency is the
     reciprocal of time in the additive-group encoding.
2. **AwarenessTest A2 dimension tag**
   (`PhysProof/Validation/AwarenessTest.lean:182`): replaced
   `dimension := Dimension.dimensionless` + the "K not in Dimension.*
   table; tracked in docstring" caveat with
   `dimension := Dimension.temperature_`. Two-line diff; caveat comment
   removed.
3. **New validation file**
   (`PhysProof/Validation/BenincasaDowkerTest.lean`, 312 lines,
   sorry-free): four new benchmark experiments exposing the numeric
   content of session 254's `bdAction_2d_chain_example` theorem.
   - `bd_2d_coeff_c0` — Benincasa-Dowker 2D coefficient C₀ = 2
     (Benincasa & Dowker 2010 Table I), bound [1, 3].
   - `bd_2d_coeff_c1` — C₁ = -8, bound [-10, -6].
   - `bd_2d_coeff_c2` — C₂ = 8, bound [6, 10].
   - `bd_2d_chain_action` — S_BD(Fin 2, d=2, maxK=2) = 6, bound [0, 20].
   - Three kernel-level agreement theorems
     (`bd_2d_coeff_ci_matches : ((bdCoefficient2d i : ℤ) : ℚ) = bd_2d_coeff_ci.value`)
     link each Measurement to the formal definition.
   - Four `TestablePrediction` instances and four consistency proofs.
   - Domain classifier extended: `BenincasaDowker` prefix → `quantum_gravity`.
4. **Axiom-experiment matrix item was already resolved.** After
   regenerating `.axiom-dependency-matrix.json` (triggered as a side
   effect of `extract-experiment-benchmark.py`), each of the four
   AWARENESS axioms now shows four experiments (A1/A2/A3/A4 witness
   self-measurements). The matrix generator already had the correct
   logic; the sorry-db graph (`awareness_test blockedBy
   awareness_capstone`) was already correct; only the benchmark regen
   was needed, and session 261's own journal infrastructure triggered
   it.

Counter bumps:

- Benchmark experiments: 104 → 108 (+4 new BD entries).
- Sorry-free validation files: 29 → 30.
- Pass/fail: 102 pass / 2 fail → 106 pass / 2 fail.
- Domain distribution: `quantum_gravity` 2 → 6 (tripled); every other
  domain unchanged.
- Axiom coverage: 71.1% unchanged in percentage terms, but the 4
  AWARENESS axioms moved from "covered in principle but no experiments
  listed" to "each carries 4 experiments" (91 covered of 128 total).

Sorry-db unchanged: 2 open, 713 done, 681 genuine, 19 specified,
12 axiom-discharged, 1 vacuous. Build clean. No new axioms introduced.

## What we proved

Strictly speaking this session proved *no open sorrys*. The proof pool
is FATIGUED. What it did was add 18 new theorems/definitions, all of
which are kernel-verified and live in the `done` count:

**Units.lean** (Foundations):
- `Dimension.temperature_` — def (value `⟨0,0,0,0,1,0,0⟩`)
- `Dimension.frequency` — def (value `⟨0,0,-1,0,0,0,0⟩`)
- 14 simp lemmas: `Dimension.temperature_length`, `...mass`, `...time`,
  `...current`, `...temperature`, `...amount`, `...luminosity` (7 for
  temperature_) and same 7 for frequency
- `Dimension.frequency_add_time : frequency + time_ = 0` — by
  `ext <;> simp [Dimension.frequency, Dimension.time_]`

**BenincasaDowkerTest.lean** (new Validation file):
- 4 `Measurement` defs (`bd_2d_coeff_c0` through `bd_2d_chain_action`)
- 3 matching theorems (`bd_2d_coeff_ci_matches`) linking Measurement
  value to `bdCoefficient2d` via `((_ : ℤ) : ℚ) = _.value` simp
- 4 value theorems (`bd_2d_coeff_ci_value`, `bd_2d_chain_action_value`)
  exposing the ℝ-coerced central value
- 4 `TestablePrediction` typeclass instances
- 4 consistency theorems (`bd2DCoeffCiTest_consistent`,
  `bd2DChainActionTest_consistent`) — same template as `AwarenessTest`:
  `rw [consistentWith_Icc_iff] ; refine ⟨?_, ?_⟩ <;> simp [...] <;> norm_num`
- 1 cross-reference (`bd_chain_example_value_matches_measurement`)

None of these is new mathematics. They are *numeric exposure* of content
already in the formal definitions and session 254's proof term. The
value is downstream:

1. **Quantum-gravity domain is no longer under-represented.** 2 → 6
   experiments closes the gap flagged in session 260's briefing.
2. **Dashboard tracking.** Every coefficient and the chain-action value
   now appears in `data/experiment-benchmark.json` with a DOI and a
   passing consistency bound. A future edit that changes the
   `bdCoefficient2d` definition away from `(2, -8, 8, 0, ...)` breaks
   one of the matching theorems at build time, surfacing the drift.
3. **Cross-validation.** The `bd_2d_coeff_ci_matches` theorems certify
   that the dashboard's benchmark numbers aren't separately-typed from
   the formal definition — each measurement is pinned to the kernel
   value.

## What worked

- **Pattern re-use from AwarenessTest.** The template
  `rw [consistentWith_Icc_iff] ; refine ⟨?_, ?_⟩ <;> simp [...] <;> norm_num`
  ported cleanly to BenincasaDowkerTest. All 4 consistency proofs were
  one-liners on the first try. Session 261 earned this template; session
  262 amortised it.
- **Trailing-underscore convention for field-colliding dimensions.**
  `Dimension.length_`, `Dimension.mass_`, `Dimension.time_` already use
  this convention; `temperature_` slotted in naturally. The
  `frequency` abbreviation didn't need the suffix (no struct field
  named `frequency`). Matches the existing style and the reader-visible
  signal that `temperature_` is an abbreviation, not the field.
- **Benchmark classifier's prefix-based rules stayed simple.** Adding
  `BenincasaDowker` to the `quantum_gravity` tuple was a one-line
  change in `scripts/extract-experiment-benchmark.py`. Same pattern as
  session 261's `Awareness → information_theory` addition.
- **Axiom-experiment matrix auto-resolved session 261 item 3.** No
  code change needed. The matrix generator already traces through the
  sorry-db `blockedBy` graph; `awareness_test` already carried
  `blockedBy: [awareness_capstone, testable_prediction]`; the
  `awareness_capstone` node already contained the four AWARENESS
  axioms (via file-path match against
  `PhysProof/Foundations/Awareness/PhysProof.lean`). All that was
  missing was regeneration, which happens automatically on the next
  benchmark extraction.

## What didn't

- **Block-comment nesting cost one build round.** My first draft of
  `BenincasaDowkerTest.lean` had `/- @dashboard ... ---\n/- @experiment`
  open two levels of nesting, then only closed one of them before the
  markdown docstring. Net: one unterminated comment in the file trailer.
  The error surfaced as "unterminated comment at line 329" in a file of
  303 lines — the comment was swallowing everything past the last
  `@experiment` close. BekensteinTest's layout (single outer `/-
  @dashboard ... -/` containing a nested `/- @experiment ... -/` plus
  plain-text markdown between the inner close and the outer close) was
  the reference. Fix: made the markdown plain-text inside the outer
  dashboard comment rather than opening a separate `/-` / `/-!` block.
  Counted the `/-` / `-/` events with a small Python script to pinpoint
  the imbalance before re-building. ~15 minutes including the
  diagnostics.
- **`Measurement.value` is ℚ, `bdCoefficient2d` returns ℤ.** First
  draft had `bdCoefficient2d 0 = (bd_2d_coeff_c0.value : ℤ)` which
  doesn't typecheck because ℚ → ℤ isn't a coercion. Rewrote as
  `((bdCoefficient2d 0 : ℤ) : ℚ) = bd_2d_coeff_c0.value`. Universal
  direction for this pattern: coerce the integer up to rational, not
  the rational down to integer. ~3 minutes.
- **Did not touch the FockSpace sorrys.** Both remain FATIGUED. The
  session-259 post-mortem stands: only the `UniformSpace.Completion`
  refactor (500 lines, 2-4 session estimate) would close them, and
  that change is architectural rather than local.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **Type of `Measurement.value`.** The existing `Measurement` structure
  types `value : ℚ` because "all instruments have finite precision." For
  a reflexive self-diagnostic like the BD coefficients — which are
  *integers* in the paper and in the formal definition — this forces
  the cross-check theorems into ℚ via `((bdCoefficient2d i : ℤ) : ℚ)
  = bd_2d_coeff_ci.value`. The integer-valued truth is the kernel
  fact; the ℚ-valued measurement is a lossy re-expression that
  happens to agree. Worth recording: the `Measurement` type is not
  polymorphic in its value type, so exposing integer-valued proved
  constants as "measurements" costs one coercion step.
- **Dimension field collision with abbreviation.** The `Dimension`
  struct uses lowercase field names (`length`, `mass`, `time`, `current`,
  `temperature`, `amount`, `luminosity`). Defining
  `def Dimension.temperature : Dimension := ...` clashes with the
  auto-generated `Dimension.temperature : Dimension → ℤ` projection.
  Lean would accept the definition (different arity — one has no
  args, the other one), but the shadowing produces confusing error
  messages at call sites. Trailing underscore (`temperature_`) is the
  in-project idiom. Reader cost: the abbreviation name is uglier, but
  the ambiguity is eliminated.

**(b) What was surprising this session.**

- **Free resolution of item 3.** I had expected to extend the
  axiom-matrix generator with a filename-heuristic cross-reference
  (`AwarenessTest.lean` ↔ `Foundations/Awareness/PhysProof.lean`).
  Session 261's journal recommended this. Running the matrix
  regeneration first turned out to already produce the desired
  coverage, because the sorry-db graph already contained the right
  edges. The "small extension" was unnecessary. General lesson:
  regenerate dependent artefacts before writing new code to extend
  them.
- **The 2-element chain action literally reduces to counting pairs.**
  In 2D with `maxK = 2`, every open causal interval on a 2-element
  chain is empty, so every `orderIntervalCount x y k` equals `[k = 0]`.
  The action reduces to `#{(x, y) : x ≤ y in Fin 2} · C₀ · 1`. There
  are 3 such pairs ((0,0), (0,1), (1,1)), `C₀ = 2`, so the answer is
  3 · 2 = 6. Session 254's 100-line proof is essentially a `fin_cases
  <;> decide` on this arithmetic. The paper is doing nontrivial work
  in the general case; the 2-chain case is a sanity check.

## Sorry status changes

No changes. `.sorry-db` unchanged: 2 open (both FATIGUED FockSpace
`instCompleteSpace` instances), 713 done, 681 genuine. Build clean.

Scanner: 2 open (unchanged), 713 done (unchanged). Sorry tokens: 2
(unchanged).

## Benchmark changes

Experiment count: 104 → 108 (+4)
Domain `quantum_gravity`: 2 → 6 (+4)
Domain `information_theory`: 8 (unchanged)
Sorry-free files: 29 → 30

## Files touched

- **Modified.**
  - `PhysProof/Foundations/Units.lean` (+42 lines, 2 new defs, 14 simp
    lemmas, 1 composition theorem).
  - `PhysProof/Validation/AwarenessTest.lean` (-2 lines / +1 line: A2
    dimension tag + caveat removal).
  - `PhysProof.lean` (+1 import line for BenincasaDowkerTest).
  - `scripts/extract-experiment-benchmark.py` (+1 prefix for
    `BenincasaDowker → quantum_gravity`).
- **Created.**
  - `PhysProof/Validation/BenincasaDowkerTest.lean` (312 lines,
    sorry-free, zero axiom dependencies beyond the kernel).
- **Regenerated.**
  - `data/experiment-benchmark.json` (+4 entries).
  - `.axiom-dependency-matrix.json` (4 AWARENESS axioms now show 4
    experiments each; coverage unchanged at 71.1% because the axioms
    were already counted as covered in principle).

## Literature

- Benincasa, D.M.T. & Dowker, F. (2010). "The Scalar Curvature of a
  Causal Set." *Phys. Rev. Lett.* **104**, 181301.
  [arXiv:1001.2725](https://arxiv.org/abs/1001.2725). The paper whose
  2D coefficients (C₀ = 2, C₁ = -8, C₂ = 8) my Table-I-derived
  measurements cite. Open causal interval counts and the combinatorial
  action sum come from §2 of this paper; Table I carries the numeric
  values this session exposes.
- Surya, S. (2019). "The causal set approach to quantum gravity."
  *Living Rev. Relativ.* **22**, 5. [DOI:
  10.1007/s41114-019-0023-1](https://doi.org/10.1007/s41114-019-0023-1).
  Comprehensive review of causal set theory; the BD action section
  covers the continuum-limit argument that session 254's theorem
  doesn't touch (we proved only the discrete case on a 2-chain).
- Landauer, R. (1961). "Irreversibility and heat generation in the
  computing process." *IBM J. Res. Dev.* **5**, 183. Cited via the A2
  temperature measurement, still relevant because the
  `Dimension.temperature_` addition removes the "dimensionless"
  caveat from that line of AwarenessTest.
- Buckingham, E. (1914). "On Physically Similar Systems." *Phys. Rev.*
  **4**, 345. The Π theorem that motivates the entire `Dimension`
  type. This session adds two more base-dimension abbreviations (Θ,
  T⁻¹) to the eight already present.

## In plain language
This session did two tidying chores in the project's measurement cabinet, not new proof work. First it added two missing labels to the drawer of physical units, a 'kelvin' tag for temperature and a 'hertz' tag for frequency, along with the bookkeeping rule that 'cycles per second' is just the flip of 'seconds' so the two cancel. Second, it copied four numbers that had already been proven correct in a locked recipe elsewhere (the causal-set counting constants 2, -8, 8 and their running total 6) onto a lab checklist stamped with acceptable ranges, then stapled each checklist entry back to the original proof, so that if anyone ever edits those numbers the staple tears and the mismatch trips an alarm the next time the whole thing is rebuilt.
Analogy confidence: 85/100

## What should happen next

1. **Session 261 recommended a 20-line PR; this session did 18 lines
   of Units additions + 4 lines in AwarenessTest + 312 lines in
   BenincasaDowkerTest.** The core directive is complete; the
   quantum-gravity benchmark domain is no longer the smallest (now at
   6, behind `quantum_info` at 7 and everything else at 8+). If the
   next session wants to keep closing domain gaps, `quantum_info` (7)
   and `information_theory` (8) are the next-smallest.
2. **The `UniformSpace.Completion` refactor is still unstarted.** Both
   open sorrys remain FATIGUED. Session 262 did not advance this; the
   session's value is in validation breadth, not in proof depth.
   Starting this refactor would be the honest "last remaining proof
   work" directive if the project wants to push open-sorry count to
   0.
3. **`Dimension.frequency_add_time` is an isolated identity.** Session
   262 proved `frequency + time_ = 0`. Several other pairs have the
   same structure: `energy + time_ = action`, `force + velocity =
   power`, `charge + time_⁻¹ = current_`. These could be added as
   *physically meaningful* simp lemmas so the type-checker catches
   formula mistakes (e.g. claiming `power = force · velocity` in SI
   units). 4-6 lines each, totally mechanical.
4. **`bdAction_singleton` does not carry interesting numeric
   content.** The theorem says: for *empty* causal sets (not
   singletons — the docstring is misleading; see session 165's
   counterexample), the action is 0. This is not benchmark-worthy.
   Listed here as a negative result so a future session doesn't
   attempt it.
5. **The `areaSpectrum_discrete` theorem (session 254) carries the
   Loop Quantum Gravity area gap formula.** A fifth quantum-gravity
   benchmark would expose `area_gap γ·ℓ_P² = 8π · γ · ℓ_P² · √(3/4)`
   with γ = Barbero-Immirzi parameter fixed at the black-hole-entropy
   value (0.2375). This involves `Real.sqrt`, so the benchmark would
   need to use rational approximations. Worth doing if the autonomous
   loop gets back here.
