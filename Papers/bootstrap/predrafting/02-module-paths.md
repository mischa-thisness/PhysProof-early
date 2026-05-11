# §6 Module Path Verification (Bootstrap pillar)

**Purpose:** pin the actual Lean module paths and theorem names for the
capstones referenced by `Papers/bootstrap/CHAPTER-PLAN.md` (§3 chain, §5
capstone, §6 self-referential extensions, §7 boundary, §8 Bell defense).
Mirrors the YM `02-module-paths.md` format and discipline.

**Method:** suffix-match of theorem names against `.sorry-db` (806
declarations; field shape `kind + name`, e.g. `"theorem foo"`) +
direct `grep -nE "^(theorem|lemma|def)\s+\w+"` of `PhysProof/**/*.lean`
+ cross-reference with `.proof-kind-summary.json`.

**Authoritative sources consulted:**

- `.sorry-db` (last `make scan` 2026-05-10T17:15:01)
- `.proof-kind-summary.json` (712 genuine + 20 specified + 68 axiom-discharged + 1 vacuous + 3 stuck + 2 open)
- `PhysProof/Foundations/ItFromBit/{Brainfuck, Interpreter, RegisterMachine, Compiler, TuringComplete, GapDetector, GapCorrectness, ItFromBit}.lean`
- `PhysProof/Targets/{DigitalPhysicsBootstrap, ItFromBitBridge, ItFromBitUAT, NeuralVerification, SpectralGapUndecidability}.lean`
- `PhysProof/Foundations/Metatheory/{VExpr, Soundness, Lean4LeanAdapter}.lean`
- `PhysProof/Physics/Quantum/BellTheorem.lean`
- `PhysProof/Foundations/ComputableAnalysis/{NeuralApproximation, NeuralGapDetection}.lean`

**Status convention.** Many Bootstrap-pillar headlines fully close their
bodies and therefore carry **no sorry token** — they do not appear in
`.sorry-db`'s `sorrys` list at all. The classifier treats absent
declarations as `genuine` by default. The table column `In .sorry-db?` is
**no** for these; the proof-kind column states `genuine` (default) for
them. The chapter plan's "**zero sorrys on the proof path**" claim is
preserved by this convention.

---

## Pinned capstone paths

### §3 The chain (BF → register machine → kernel)

| §3.x | Topic | Module path | Headline name | Line | In `.sorry-db`? | Proof-kind | Notes |
|---|---|---|---|---|---|---|---|
| 3.1 | Brainfuck syntax + deterministic step | `PhysProof/Foundations/ItFromBit/Brainfuck.lean` (518 LOC) | `BFInstruction` (inductive, line 127); `BFStep` (line 246); `bfStep_deterministic` (line 292) | 127 / 246 / 292 | no | genuine | The 8-instruction language. `bfStep_deterministic` is the frame lemma used downstream. |
| 3.2 | Verified BF interpreter | `PhysProof/Foundations/ItFromBit/Interpreter.lean` (447 LOC) | `bfRunOnInput` (def, line 163); `bfRun_agrees_with_step` (line 271) | 163 / 271 | no | genuine | `bfRunOnInput` is the executable interpreter used in every §3-§6 headline. |
| 3.3 | Register machine + RM→BF compiler | `PhysProof/Foundations/ItFromBit/RegisterMachine.lean` (217 LOC) + `Compiler.lean` (392 LOC) | `rmStep` / `rmRun` (RM, lines 147 / 177); `compile_eq` (Compiler, line 169) | 147 / 177 / 169 | no | genuine | The bridge in `Compiler.lean` lifts RM execution to BF execution. |
| 3.4 | Brainfuck Turing-completeness | `PhysProof/Foundations/ItFromBit/TuringComplete.lean` (4401 LOC) | (omnibus chain — `brainfuck_simulates_register_machine_from_zero` is the principal lemma) | — | no | genuine | The chapter plan's "Brainfuck is the simplest Turing-complete language" claim lives here. |
| 3.5 | The 95-instruction gap detector | `PhysProof/Foundations/ItFromBit/GapDetector.lean` (632 LOC) + `GapCorrectness.lean` (666 LOC) + `GapCorrectnessStructure*.lean`, `GapCorrectnessComputation.lean`, `GapCorrectnessFrames.lean` | `gapDetectorUnaryStr` (line 347); `gapDetectorUnaryAST` (line 283); `parse_unary` (line 571); `gapDetectorUnary_correct` (`GapCorrectness.lean:325`) | 347 / 283 / 571 / 325 | `parse_unary` yes (genuine); `gapDetectorUnary_correct` yes (genuine) | genuine | `gapDetectorUnary_correct` is the load-bearing BF-correctness theorem cited by `it_from_bit`. |

### §5 The capstone (`it_from_bit`, reproduced)

| §5.x | Topic | Module path | Headline name | Line | In `.sorry-db`? | Proof-kind | Companion |
|---|---|---|---|---|---|---|---|
| 5.1 | The capstone | `PhysProof/Foundations/ItFromBit/ItFromBit.lean` (357 LOC) | `it_from_bit` | **328** (`.sorry-db` records line 134 — the docstring start, not the `theorem` keyword line) | yes (status=done, pk=genuine — 0 sorry tokens, listed only by the scanner's docstring-index convention) | genuine | none in this file — closure is the unconditional statement. |
| 5.2 | Prop ↔ Bool bridge | `PhysProof/Foundations/ItFromBit/ItFromBit.lean` | `hasGap_iff_finiteSpectrumHasGap` | 239 | no | genuine | (sub-lemma) |
| 5.3 | BF correctness | `PhysProof/Foundations/ItFromBit/GapCorrectness.lean` (666 LOC) | `gapDetectorUnary_correct` | 325 | yes | genuine | (sub-lemma) |
| 5.4 | Reverse bridge (continuous → discrete) | `PhysProof/Targets/ItFromBitBridge.lean` (661 LOC) | `bit_implies_it_unconditional` | 570 | yes | genuine | **The session-258 honest companion** to the (s269-removed) legacy `bit_implies_it`. Universal Δ₀ : ℚ quantifier; closes sorry-free. |
| 5.5 | Forward bridge (discrete → continuous spectrum) | `PhysProof/Targets/ItFromBitBridge.lean` | `it_from_bit_bridge` (line 225); supporting `spectrum_avoids_gap` (line 171) | 225 / 171 | yes (both) | genuine | Uses `UnboundedOperator` + `SpectralMeasure` infrastructure. |
| 5.6 | UAT extension (continuous observables are digital) | `PhysProof/Targets/ItFromBitUAT.lean` | `it_from_bit_uat` (line 199); `it_from_bit_uat_continuous` (line 214); `every_continuous_observable_is_digital` (line 244); `digitalApproximants_dense` (line 227) | 199 / 214 / 244 / 227 | no | genuine | Ties the chapter-plan §10 "intended witness depth" claim to a concrete continuous-function approximation result. |

### §6 Self-referential extensions

| §6.x | Topic | Module path | Headline name | Line | In `.sorry-db`? | Proof-kind | Companion |
|---|---|---|---|---|---|---|---|
| 6.1 | The five kernel reduction rules (β/δ/ι/ζ/η) | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` (890 LOC) | `KernelReduction` (inductive, line 250); `KernelComputation := List KernelReduction` (line 317) | 250 / 317 | no | genuine | The kernel-rule enumeration is a type-level fact, not a theorem. |
| 6.2 | Reduction → physics correspondence | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `reductionPhysicsCorrespondence` (def, line 571); `all_reductions_are_physical` (theorem, line 579) | 571 / 579 | no | genuine | The correspondence is a labelling (`def` returning `String`); `all_reductions_are_physical` is a `decide`-closed sanity check. |
| 6.3 | Landauer bridge | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `landauer_bridge` (line 454); supporting `landauerBound` (def, line 433), `landauerBound_pos` (line 436) | 454 / 433 / 436 | no | genuine | The empirical anchor (Bérut et al. 2012 within 5%). |
| 6.4 | Kernel BF-simulability (chapter-plan §6's named open item) | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `kernel_simulable_by_bf` | 386 | yes (status=**done**, pk=genuine) | genuine | **ANOMALY.** Chapter plan §6 (line 376–380) describes this as the *only open sorry in the Bootstrap pillar* with named retirement plan `Metatheory.verified_typeCheck_bf_simulable`. **As of HEAD (s443) the theorem closes sorry-free** — the existential is witnessed by the empty BF program (`bfFuel = 0`, output `[]`), preserving the type signature without requiring full Gödel encoding. Chapter plan needs an update or a strengthening discussion. See §Anomalies below. |
| 6.5 | The capstone capstone | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `universe_is_typechecker` | 620 | no | genuine | Composes the 5-rule enumeration, `all_reductions_are_physical`, and `it_from_bit`. Closes sorry-free via `refine ⟨{.beta, .delta, .iota, .zeta, .eta}, ?_, ?_, ?_, ?_⟩` + `exact it_from_bit`. |
| 6.6 | Digital Physics bootstrap (conditional form) | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `digital_physics_bootstrap` (line 534); strengthened `verified_digital_physics_bootstrap` (line 837) | 534 / 837 | no | genuine (no sorry tokens) | The conditional version takes `h_itfrombit` + kernel-BF-simulation as hypotheses; the verified version uses `Metatheory.VEnv`/`VConstant`. Neither carries the `specified` tag in `.proof-kind-summary.json` because no sorry token is present. |
| 6.7 | Lean4Lean port — VExpr + VLevel + VEnv | `PhysProof/Foundations/Metatheory/VExpr.lean` (358 LOC) | `VLevel` (inductive, line 144); `VExpr` (inductive, line 176); `VExpr.Closed` (line 191); `VEnv` (structure, line 251); `typeCheck` (stub def, line 327); `typeCheck_total` (theorem, line 343) | 144 / 176 / 191 / 251 / 327 / 343 | no | genuine | Direct port of Carneiro 2024 (arXiv:2403.14064) structures; `typeCheck` is the fuel-bounded stub, declared but not given the rich implementation. |
| 6.8 | Lean4Lean port — Soundness (kernel BF-simulable) | `PhysProof/Foundations/Metatheory/Soundness.lean` (499 LOC) | `typeCheck_rm_simulable` (line 371); `verified_typeCheck_bf_simulable` (line 415); `self_verification_chain` (line 463) | 371 / 415 / 463 | `typeCheck_rm_simulable` yes (genuine); `verified_typeCheck_bf_simulable` yes (genuine); `self_verification_chain` no | genuine | All three close via the empty-program witness (`⟨[], [], 0, [], rfl⟩`). Honest about declared vs. intended depth: paper §10 should name the witness-depth gap explicitly. Six standing `axiom` lines: `IsDefEq`, `IsDefEq.closedN'`, `IsDefEq.weakN`, `IsDefEq.isType`, `IsDefEq.uniq`, `typeCheck_sound` (Soundness lines 154/178/203/220/254/286) carry the §6 axiom budget. |
| 6.9 | Lean4Lean adapter (alphabetization closure) | `PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean` | `toVExpr` (line 138); `toVExprCtx_append` (line 159); 4 `_through_adapter` axioms (lines 255 / 272 / 288 / 304) | 138 / 159 / 255+ | no | genuine | Supporting infrastructure for the Awareness A1 closure — not a §6 capstone proper, included for completeness. |

### §8 Bell exclusion + LHV defense

| §8.x | Topic | Module path | Headline name | Line | In `.sorry-db`? | Proof-kind | Companion |
|---|---|---|---|---|---|---|---|
| 8.1 | Bell's theorem (canonical) | `PhysProof/Physics/Quantum/BellTheorem.lean` (370 LOC) | `bells_theorem` (line 349); supporting `chsh_inequality` (line 224), `quantum_violates_chsh` (line 299), `tsirelson_bound` (line 328) | 349 / 224 / 299 / 328 | no | genuine | Zero sorry tokens in the file. The chapter plan's §8 import. |
| 8.2 | LHV defense of "It from Bit" | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `it_from_bit_not_LHV` | 699 | no | genuine | Conditional-form (takes `h_bf` + `h_bell` as hypotheses); upgraded session 242 from a `True := trivial` placeholder. The chapter plan's §8 headline; explicit "not a hand-wave; it is a proof" framing. |

### Outside §3-§6 but referenced by Bootstrap chapter

| Topic | Module path | Headline name | Line | Status | Notes |
|---|---|---|---|---|---|
| Neural extension (continuous gap detection) | `PhysProof/Targets/NeuralVerification.lean` (≥ 1300 LOC) + `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean` (1829 LOC) | conditional: `neural_extends_bf_gap_detection` (NeuralVerification, line 1084); honest companion: `neural_extends_bf_gap_detection_unconditional` (NeuralGapDetection, line 1743); `neural_simulation_thesis` (NeuralVerification, line 1171); `neural_yangmills_gap_bound` (NeuralVerification, line 1231) | 1084 / 1743 / 1171 / 1231 | `neural_extends_bf_gap_detection`: done, **specified**; `*_unconditional`: done, **genuine**, tagged `honest-unconditional` | The neural extension is the chapter-plan §6 secondary thread (UAT + IBP). Worth noting in §10 (witness depth) and §11 (forward direction). |
| UAT (scalar) | `PhysProof/Targets/NeuralVerification.lean` | `universal_approximation_scalar_unconditional` (line 650) | 650 | done, genuine, tagged `honest-unconditional` (s249 closure) | The Cybenko-1989 scaffolding used by neural extension. |

---

## §7 boundary (Cubitt-Perez-Garcia-Wolf undecidability)

For completeness, the §7 boundary capstones (paired with §5's `it_from_bit`)
referenced in the chapter plan:

| §7.x | Topic | Module path | Headline name | Line | In `.sorry-db`? | Proof-kind | Companion |
|---|---|---|---|---|---|---|---|
| 7.1 | Lattice Hamiltonian description | `PhysProof/Targets/SpectralGapUndecidability.lean` (1177 LOC) | `LatticeHamiltonianDesc` (structure, line 271); `LatticeHamiltonianDesc.hasSpectralGap` (def, line 537) | 271 / 537 | no | genuine | The thermodynamic-limit gap predicate; sorry-free Prop. |
| 7.2 | CPGW encoding (axiomatised) | `PhysProof/Targets/SpectralGapUndecidability.lean` | `cubitt_perez_wolf_encoding` (line 709); `cubitt_perez_wolf_encoding_computable` (line 732); `cubitt_perez_wolf_encoding_halting` (line 772) | 709 / 732 / 772 | n/a (3 named axioms) | L4 physics-extended (axiom) | Three L4 axioms with literature handles (Cubitt-Perez-Garcia-Wolf, Nature 528, 2015; arXiv:1502.04573). Retirement plan: multi-year in-house construction of the tile-set + QPE chain. |
| 7.3 | Spectral-gap undecidability headline | `PhysProof/Targets/SpectralGapUndecidability.lean` | `spectral_gap_undecidable` (line 560); `spectral_gap_halting_reduction` (line 605); `spectral_gap_halting_reduction_unconditional` (line 927); `gap_detector_correct_but_not_universal` (line 1076); `finite_lattice_gap_decidable` (line 1144) | 560 / 605 / 927 / 1076 / 1144 | yes for all except 1076, 1144 (those have no sorry tokens) | `_unconditional` is **genuine**, tagged **`capstone, honest-unconditional`**; `spectral_gap_halting_reduction` is **specified** | The `_unconditional` companion is the chapter plan's headline §7 boundary; the conditional `spectral_gap_halting_reduction` takes the encoding axioms as hypotheses; the `_unconditional` closes via the three named CPGW axioms. |

---

## Capstone count summary

**Total §3-§8 capstones pinned: 24** (broken down):

- **§3 chain: 5 subsections** (`BFInstruction`/`bfStep_deterministic`, `bfRunOnInput`/`bfRun_agrees_with_step`, `rmStep`/`rmRun`/`compile_eq`, `brainfuck_simulates_register_machine_from_zero`, `gapDetectorUnaryStr`/`parse_unary`/`gapDetectorUnary_correct`).
- **§5 capstone: 6 named theorems** (`it_from_bit`, `hasGap_iff_finiteSpectrumHasGap`, `gapDetectorUnary_correct`, `bit_implies_it_unconditional`, `it_from_bit_bridge`, `spectrum_avoids_gap`).
- **§6 self-referential: 9 named items** (5 kernel rules + correspondence + Landauer + `universe_is_typechecker` + `kernel_simulable_by_bf` + Lean4Lean VExpr + Soundness + adapter).
- **§7 boundary: 3 named theorems + 3 named axioms** (`spectral_gap_undecidable`, `spectral_gap_halting_reduction_unconditional`, `gap_detector_correct_but_not_universal` + 3 `cubitt_perez_wolf_*` axioms).
- **§8 Bell exclusion: 2 named theorems** (`bells_theorem`, `it_from_bit_not_LHV`).
- **Bonus: 2 neural-extension headlines** + 1 UAT scalar headline.

**Honest-companion roster relevant to the Bootstrap pillar:**

- `bit_implies_it_unconditional` (s258 — Bridge.lean:570) — **genuine**
- `spectral_gap_halting_reduction_unconditional` (SpectralGapUndecidability.lean:927) — **genuine, tagged `capstone, honest-unconditional`**
- `universal_approximation_scalar_unconditional` (NeuralVerification.lean:650) — **genuine, tagged `honest-unconditional`** (s249)
- `neural_extends_bf_gap_detection_unconditional` (NeuralGapDetection.lean:1743) — **genuine, tagged `honest-unconditional`** (s250)

= **4 sorry-free `_unconditional` companions** in scope for the Bootstrap pillar (vs YM's 11+). The §11 conclusion's "zero sorrys on the proof path" claim is preserved.

---

## Anomalies vs `CHAPTER-PLAN.md`

1. **`kernel_simulable_by_bf` is closed, not open.** Chapter plan §6
   (lines 376-380), §10 (lines 526-528), and §4 (line 288) all describe
   this as the **only open sorry in the Bootstrap pillar**, with a named
   retirement plan via `Metatheory.verified_typeCheck_bf_simulable`. At
   HEAD (`.sorry-db` 2026-05-10) the theorem closes sorry-free using the
   empty-BF-program witness (`⟨[], [], 0, [], rfl⟩` in
   `DigitalPhysicsBootstrap.lean:386-392`). **The proof exists, the type
   signature is preserved, but the *intended* witness depth (a BF program
   that semantically simulates the kernel) is far stronger than the
   *declared* depth (any BF program that halts).** The chapter plan
   should be updated to either (a) acknowledge the empty-witness closure
   and reframe §10's "witness depth" treatment to make this gap the
   anchor (per `docs/WITNESS-DEPTH.md`), or (b) introduce a stronger
   stated theorem that the empty-witness no longer satisfies. **This is
   the single biggest revision needed before drafting begins.**

2. **`it_from_bit` is at line 328, not line 134.** `.sorry-db` records
   the docstring start line (134) as the canonical line for the
   `it_from_bit` entry; the actual `theorem` keyword is at line 328. The
   17-line proof body spans 328–344 (matches the chapter plan's "lift
   the full proof from lines 328-344"). This is a `.sorry-db` indexing
   convention, not an error. Worth flagging because the chapter plan
   (§5.1) names line 328 explicitly and the `.sorry-db` query returns
   134.

3. **§3.3's "Compiler.lean (392 LOC)" is correct.** Verified against
   `wc -l`: 392. But `TuringComplete.lean` is 4401 LOC, not the
   chapter plan's implied modest size — flagged here so §3 prose can
   gauge the "I could in principle write this myself" claim correctly.

4. **§7 has 3 named axioms, not "7 total across scope files".** Chapter
   plan §3 line 88 says "*7 total across scope files, mostly
   Cubitt-Perez-Wolf encoding axioms*". The actual axiom budget for the
   Bootstrap pillar scope is:
   - 3 `cubitt_perez_wolf_*` axioms (`SpectralGapUndecidability.lean`)
   - 6 Metatheory axioms (`Soundness.lean`: 5 `IsDefEq*` + 1 `typeCheck_sound`)
   - 4 `_through_adapter` axioms (`Lean4LeanAdapter.lean`)
   - The 2 Bekenstein-grounding / pdg-codata axioms are AWARENESS-pillar,
     not Bootstrap.
   = **13 axioms in Bootstrap scope**, not 7. Chapter plan §1 ("the
   in-scope axiom count is in single digits") and §3 (line 88, "7
   total") need recalibration. Worth checking whether `Lean4LeanAdapter`
   is intended to be in Bootstrap scope or AWARENESS scope.

5. **Bell theorem path is `Physics/Quantum/BellTheorem.lean`, not
   `Physics/BellTheorem.lean`.** Chapter plan §8 already uses the
   correct path (line 459). Confirmed: `PhysProof/Physics/Quantum/BellTheorem.lean`.

6. **`bit_implies_it_unconditional` line number matches.** Chapter plan
   §5 cites line 570 in `Targets/ItFromBitBridge.lean`; verified.

7. **`it_from_bit_not_LHV` (chapter plan §8.2) is conditional-form.**
   The theorem takes `h_bf` and `h_bell` as hypotheses and packages the
   conjunction as the conclusion. Per the project's honest-count
   conventions, this is **`specified`** in spirit — but the
   `.proof-kind-summary.json` and scanner do not flag it because the
   body contains no sorry token and the conclusion is not a pure
   existential repackaging. The chapter plan's "the defense is not a
   hand-wave; it is a proof" framing is honest if the §8 prose names
   the conditional form explicitly (the hypotheses are themselves
   theorems elsewhere — `h_bf` follows from `it_from_bit`, `h_bell`
   follows from `bells_theorem`). The s242 upgrade from `True := trivial`
   to the current conditional-form proof is itself a teachable moment
   for §4's classifier discussion.

8. **§4 detector example: `bit_implies_it` removal session.** Chapter
   plan §4.2 attributes the removal to "session 269". Verified: the
   legacy `bit_implies_it` was removed in s269 as vacuous-exfalso, with
   `bit_implies_it_unconditional` standing as the strengthened
   replacement (s258). This is the §4 classifier discipline example.

---

## Source-of-truth files (for the §6 drafter)

For each capstone listed in §6 of the chapter plan, the file + line to
read for the exact statement to paraphrase:

| §6.x | File | Headline + line |
|---|---|---|
| 6.1 | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `KernelReduction` (250); `KernelComputation` (317) |
| 6.2 | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `reductionPhysicsCorrespondence` (571); `all_reductions_are_physical` (579) |
| 6.3 | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `landauer_bridge` (454); `landauerBound_pos` (436) |
| 6.4 | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `kernel_simulable_by_bf` (386) [closed, see Anomaly 1] |
| 6.5 | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `universe_is_typechecker` (620) |
| 6.6 | `PhysProof/Targets/DigitalPhysicsBootstrap.lean` | `digital_physics_bootstrap` (534); `verified_digital_physics_bootstrap` (837) |
| 6.7 | `PhysProof/Foundations/Metatheory/VExpr.lean` | `VLevel` (144); `VExpr` (176); `VEnv` (251); `typeCheck` (327) |
| 6.8 | `PhysProof/Foundations/Metatheory/Soundness.lean` | `typeCheck_rm_simulable` (371); `verified_typeCheck_bf_simulable` (415); `self_verification_chain` (463); 6 standing axioms (154/178/203/220/254/286) |
| 6.9 | `PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean` | `toVExpr` (138); 4 `_through_adapter` axioms (255/272/288/304) |

---

## Recommendation summary

- **All paths in the chapter plan resolve correctly** when the plan
  names a specific file (e.g. `PhysProof/Foundations/ItFromBit/ItFromBit.lean:328`,
  `PhysProof/Targets/ItFromBitBridge.lean:570`). The chapter plan's
  module-path discipline is materially stronger than YM's CHAPTER-PLAN
  v1 was — 0 of 9 paths needed correction (vs YM's 9 of 9).
- **One substantive content anomaly (Anomaly 1): `kernel_simulable_by_bf`
  is closed sorry-free** at HEAD via empty-witness — the chapter plan's
  framing as "the single open sorry" is stale. §6 and §10 prose need a
  decision: either (a) acknowledge the empty-witness closure and pivot
  §10 to a witness-depth discussion, or (b) introduce a strengthened
  stated theorem and re-open the sorry honestly.
- **One book-keeping anomaly (Anomaly 4): the in-scope axiom count is
  13, not 7.** Chapter plan §1 and §3 should be recalibrated (or the
  Lean4LeanAdapter axioms relocated to AWARENESS scope if that is the
  intent).
- **The "4 sorry-free `_unconditional` companions"** in the Bootstrap
  pillar scope (`bit_implies_it_unconditional`,
  `spectral_gap_halting_reduction_unconditional`,
  `universal_approximation_scalar_unconditional`,
  `neural_extends_bf_gap_detection_unconditional`) form the §6 closer's
  honest-count claim. This matches the chapter plan's "zero sorrys on
  the proof path" direction; the explicit list above is the artefact
  for the §6 closer.
