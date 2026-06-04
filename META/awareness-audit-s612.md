# AWARENESS subsystem — full audit + strengthening (session 612)

**Scope.** Structure, proof, and paper (*The Participatory Proof*) of the
AWARENESS subsystem. Commissioned as "audit the entire structure / proof /
narrative; what would you improve; are there additional components?" The user
approved the maximal scope: write this audit, build four new Lean components,
reshape A4 to carry real empirical content, flag witness-depth on the dashboard,
and revise the paper.

**One-line verdict.** The subsystem was already honest and well-documented, but
the entire capstone rested on a *degenerate witness* and three claims of the paper
had no Lean backing. This session adds genuine, axiom-free content closing those
gaps and corrects one real defect in the paper's A4 definition.

---

## 1. What AWARENESS is (as found)

`PhysProof/Foundations/Awareness/Core.lean` defines a 5-tuple
`PhysicalAwareSystem = (P, A, f, classifier, benchmark)` and four predicates:

| | Condition | Lean meaning (`Core.lean`) |
|---|---|---|
| A1 | Alphabetization closure | `∃ code, ∀ p, f.interp code (f.enc p) = f.f p` |
| A2 | Thermodynamic grounding | `0 < P.temperature` |
| A3 | Honest self-accounting | `∃ d, classifier.classify d = .genuine` |
| A4 | Empirical coupling | `∀ e ∈ benchmark.experiments, |e.predicted − e.measured| ≤ ε·e.errorBound` |

`IsAware ε := A1 ∧ A2 ∧ A3 ∧ A4`. Zero sorrys, zero axioms on the definitional
layer. The capstones `physproof_isAware` and `physproof_isAware_unconditional`
(`PhysProof.lean`) are genuine and axiom-free; the four formerly instance-specific
axioms were retired to theorems in sessions 314 + 340.

---

## 2. The central finding: every condition is proved at a *stub* witness

`physproofSystem` is degenerate:

- `P.state = Unit`, `evolution = id`, `temperature = 295`
- alphabetizer `interp/enc/f` all `fun _ => []`
- classifier returns `.genuine` on `[]`, `.unclassified` otherwise
- benchmark = `[{ predicted := 0, measured := 0, errorBound := 1 }]`

So each condition holds only at this **stub level**, and the rich intended content
lives in docstrings + `Validation/`, not in the Lean term:

| | Stub witness (what Lean proves) | Intended witness (docstring only) |
|---|---|---|
| A1 | empty code `[]`, all maps `[]` | 102-char Brainfuck `gapDetector` (`K_hasGap_bounded`) |
| A2 | `0 < 295` | full Landauer (`kT ln2`) + Bekenstein bounds |
| A3 | `[] ↦ .genuine` | live `classify-proof-kind.py` pipeline (permanent extra-Lean) |
| A4 | `\|0−0\| ≤ 0.03·1` | 184-experiment PDG/CODATA `Validation/` benchmark |

This is honest (governed by `docs/WITNESS-DEPTH.md`) but **invisible to a reader who
trusts the theorem name**. It is the project's "fifth honest-count dimension":
detector-clean and genuine, yet shallow.

**Action taken:** a `witness_level: stub|intended` flag on the AWARENESS dashboard
nodes (see §6); A1/A3/A4 intended content partly realized in Lean (see §4–§5).

---

## 3. The A4 shape defect (a bug in the *paper*, not just the code)

A4 is `|predicted − measured| ≤ ε·errorBound`. Reading `errorBound` as the
experimental σ (as the paper's "agree within error budget" implies), the predicate
is **unsatisfiable for any real point prediction**:

- The *only* genuinely Lean-derived prediction in all of `Validation/` is the
  Rydberg 1S-2S frequency, `rydbergPrediction_1s_2s = R·c·3/4 = 2 467 381 470 188 100`
  Hz (`ParticlePhysics/SpectralTest.lean`).
- The Parthey 2011 measurement is `2 466 061 413 187 018 ± 11` Hz.
- `|pred − meas| ≈ 1.32×10¹²` Hz; against σ = 11 Hz that is **~1.2×10¹¹ σ**. No
  theory matches a 16-significant-figure metrology number to 3 % of one σ.
- Every other `Validation/` entry is a recorded constant checked against a *wide*
  sanity window, so mapping it to `(predicted, measured)` forces
  `predicted = measured` — a tautology forbidden by the honesty culture.

So the σ-budget shape is the bug: it is either impossible or tautological. The
honest fixes, both realized this session:

1. **Interval-membership** (`measured ∈ [lo, hi]`) — the shape the `Validation`
   scaffold actually uses (`Measurement.consistentWith (Set.Icc lo hi)`).
2. **Relative budget** (`|pred − meas| ≤ ε·|measured|`) — which the Rydberg
   prediction genuinely satisfies at a relative **5.4×10⁻⁴**.

---

## 4. Two claims the paper made with no Lean backing

- **"Why exactly four?"** The four conditions are constructed post-hoc to answer
  Lerchner's five objections. The paper never argues they are jointly minimal /
  individually necessary / mutually independent.
- **The four negative propositions** (§4: AWARENESS ⇏ consciousness / sentience /
  moral patienthood / agency) are prose only.

Both now have honest Lean anchors (§5).

---

## 5. What landed this session (new Lean, all axiom-free, `assert_pure_kernel`-guarded)

### `Foundations/Awareness/Independence.lean`
Four countermodels (each flips exactly one field of a uniformly-good base) prove
each Aᵢ has a system satisfying the other three and failing it. Omnibus
`awareness_conditions_independent`. This is the Lean backing for "why four, none
redundant" — **irredundancy, explicitly not completeness**. Plus two A4 robustness
lemmas: `empiricallyAnchored_mono_eps` (with the load-bearing `0 ≤ errorBound`
side-condition) and `empiricallyAnchored_of_sublist`.

### `Foundations/Awareness/Separation.lean`
`isAware_underdetermines_valence`: two decorated systems sharing the same
genuinely-IsAware base disagree on a free `valence` marker, so IsAware determines
neither it nor its negation. Plus the two non-implications. This is the **honest**
formalization of the §4 negatives — *silence/underdetermination*, not a fake "proof
of no consciousness." Also `isAware_iff_core_and_witnessed` (the falsifiability
decomposition backing Prop 5.5: decidable A2∧A4 core vs semi-decidable A1∧A3 core)
and two classical `Decidable` defs with explicit "noncomputable/classical over ℝ"
honesty notes (no blanket `Decidable (IsAware)` — A1/A3 are existentials over the
infinite word type).

### `Foundations/Awareness/Empirical.lean`
A4 at the intended witness level. `EmpiricallyAnchoredInterval` over a real
nine-entry PDG 2024 / CODATA 2022 benchmark (Rydberg 1S-2S, Z mass, α⁻¹,
proton/electron mass ratio, weak mixing angle, Rydberg constant, electron/proton/
muon mass), discharged by reusing the existing `*_consistent` theorems. The
non-vacuous core is `rydberg_relative_agreement` — the Lean-derived prediction
tracks the measurement to a relative 5.4×10⁻⁴, inside the 3 % budget. Capstone
`physproof_isAware_empirical` conjoins the stub A1/A2/A3 with this real A4.
**Honest scope:** exactly one of nine entries is a genuine derived point
prediction; the other eight are consistency checks against wide windows. The stub
capstone and its axiom-free guards are untouched (zero cascade).

All three modules are wired into root `PhysProof.lean`; full `lake build` is green
and the project's own linters pass.

---

## 6. Dashboard / metadata

- `witness_level: stub` added to `awareness_capstone` (`PhysProof.lean`) and
  `awareness_test` (`AwarenessTest.lean`); `witness_level: intended` on the three
  new nodes.
- `scripts/extract-experiment-benchmark.py` now carries `witness_level` into the
  experiment JSON (default `stub` when absent) — verified flowing to the four
  AWARENESS self-measurements.
- A4 captions corrected in `AwarenessTest.lean` (markdown + docstring) and the Core
  A4 `def` docstring (the shape-caveat note).
- **Follow-up (not done):** surfacing `witness_level` in the dashboard *frontend*
  (a stub/intended pill) is a small UI change left for a later pass; the field is
  now first-class in the source of truth and the extracted JSON.

---

## 7. Paper overclaim flags (for the §-revisions)

Surfaced by the narrative pass; addressed in the paper revision (separate sign-off):

1. **A4 shape** (§4 Def 4.1 A4, §5/§6, §9) — present A4 as interval-membership +
   relative budget; the σ-budget reading is impossible/tautological (§3 above).
2. **§9 Melody-Paradox "singleton"** — the paper claims A4 collapses admissible
   readings "to a singleton"; only *rules out incompatible readings* is proved
   (two Hamiltonians could agree within ε). Soften.
3. **§11 "the Lean kernel is … AWARE"** and **§7 "dissolves into the structure"** —
   keep the qualifier but reduce mis-read surface.
4. **A2 "Landauer lemma"** — the paper implies a Landauer-cost lemma is in Lean; it
   is not (A2 is positivity only). State plainly.
5. Add the **Independence** result and the **underdetermination** anchor; reference
   `isAware_iff_core_and_witnessed` for Prop 5.5.

---

## 8. What remains genuinely open (by design)

- A1, A2, A3 intended witnesses (Brainfuck-routed alphabetizer; full
  Landauer/Bekenstein; the live pipeline is *permanent* extra-Lean per §2).
- `HonestGaps.lean`'s three permanent sorrys (is→ought, predicate→extension,
  vagueness-ontological) — preserve, do not discharge.
- A precise Melody-Paradox uniqueness theorem (currently softened, not proved).

These are honest open gaps, not debt to hide.
