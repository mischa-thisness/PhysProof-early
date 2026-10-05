# Map: awareness subsystem (Schmidhuber 2009 scoping, 2026-10-04)

Checkpoint log (appended as found).

- [cp1] Read in full: Awareness/Core.lean, PhysProof.lean, AlphabetRelativity.lean. A1 = `∃ code, ∀ p, interp code (enc p) = f p` (Core.lean:173-175). Declared witness uses all-constant maps, code `[]` (PhysProof.lean:107-110, 227-231).
- [cp2] Read in full: FixedPoint.lean (ComputedByCode :107, HasKleeneFixedPoint :137, stub-level proof by `rfl` :166), Separation.lean (DecoratedSystem :100, isAware_underdetermines_valence :120, isAware_iff_core_and_witnessed :163), Markers.lean (PhilosophicalMarker :110, consciousness_underdetermined :174, any_marking_profile_realizable :210). The negative propositions are SILENCE theorems over a free Bool marker on physproofSystem; no predicate `Conscious` exists.
- [cp3] Read RichWitness.lean 78-286 + Rich.lean in full: NonDegenerate RichWitness:~(see final table), A1Rich, bfInterp_gapCode_closure, stub_fails_A1Rich; Rich.lean IsAwareRich :139, thermostat_isAware :251, declared_strictly_below_rich :281, isAwareRich_underdetermines :307.
- [cp4] Read RichWitness (rest), RichClassifier, RichBenchmark bodies. bfAlphabetizer (real BF interp + encodeUnary + gapOutput), bfAlphabetizer_closure, bf_unrestrictedSRT_false, A3Rich, bfClassify, toPoint/pointProjection.
- [cp5] Read Independence.lean (A1_independent :156 with badAlph, awareness_conditions_independent :311, empiricallyAnchored_mono_eps :332) and Sun.lean (sun_not_isAware :193; 3 PERMANENT sorrys :253/:280/:306 whose literal Props are provable by degenerate witnesses, per their own CANDOR notes).
- [cp6] Extracted decls from Empirical (EmpiricallyAnchoredInterval :167, physproof_A4_empirical :207, rydberg_relative_agreement_tight :253), A4Invariance (withBenchmark :137, A4_invariance_under_benchmark_revision :176), Thermo (ThermoAccounting :156, LandauerAccounted :180, real_bound :205, subLandauer_fails :275). Docstring bodies skimmed, not read word-for-word.
- [cp7] Read GlobalWorkspace.lean: taxonomy 195-330, bridges 600-744, decl list for the rest (numeric anchors 484-600 not read word-for-word). a1_report_medium_is_thought_medium :654 is A1 re-exhibited (self-declared tautology); workspace_signature_underdetermines_valence :616 is Separation reuse; 2 permanent sorrys :691,:727.
- [cp8] Instrument `probes/awareness_01_self_history.lean` COMPILES clean; `#print axioms` on all six headline theorems = [propext, Classical.choice, Quot.sound]. Results H1-H4 below.

---

# FINAL MAP

Scope actually read: Core, PhysProof, AlphabetRelativity, FixedPoint, Separation, Markers, Rich, RichWitness, RichClassifier, RichBenchmark, Independence, Sun in full (code + docstrings from the first `import` on; header @dashboard/NARRATIVE/PLAIN blocks read for the first six, skipped for the rest). Empirical, A4Invariance, Thermo: every declaration signature extracted with line numbers, long docstrings NOT read word-for-word. GlobalWorkspace: lines 103-125, 195-330, 600-744 read; the numeric-anchor block 484-600 only as a declaration list.

Paths are relative to /home/mischa/projects/PhysProof. All Awareness modules live in `namespace PhysProof.Awareness` (AlphabetRelativity adds `.AlphabetRelativity`); import path = file path with `/`→`.`.

## 0. The answer to the focus question

**Exact definitions** (Core.lean, imports only Mathlib.Data.Real.Basic + Mathlib.Data.List.Basic; no sorry, no axiom):

```lean
structure PhysicalSystem where                      -- Core.lean:77
  state : Type
  evolution : state → state
  temperature : ℝ
structure DiscreteAlphabet where                    -- :86
  sym : Type
  decEq : DecidableEq sym
structure Alphabetizer (P : PhysicalSystem) (A : DiscreteAlphabet) where   -- :101
  interp : List A.sym → List A.sym → List A.sym
  enc    : P.state → List A.sym
  f      : P.state → List A.sym
structure PhysicalAwareSystem where                 -- :152
  P : PhysicalSystem
  A : DiscreteAlphabet
  f : Alphabetizer P A
  classifier : HonestClassifier A
  benchmark : EmpiricalBenchmark
def AlphabetizationClosure : Prop :=                -- :173  (A1)
  ∃ code : List S.A.sym, ∀ p : S.P.state, S.f.interp code (S.f.enc p) = S.f.f p
def ThermodynamicGrounding : Prop := 0 < S.P.temperature                    -- :190 (A2)
def HonestlyClassifies : Prop :=                    -- :209  (A3)
  ∃ d : List S.A.sym, S.classifier.classify d = ProofKind.genuine
def EmpiricallyAnchored (ε : ℝ) : Prop :=           -- :233  (A4)
  ∀ e ∈ S.benchmark.experiments, |e.predicted - e.measured| ≤ ε * e.errorBound
def IsAware (ε : ℝ) : Prop := A1 ∧ A2 ∧ A3 ∧ A4     -- :249
```
(all five predicates are in `namespace PhysProof.Awareness.PhysicalAwareSystem`, `variable (S : PhysicalAwareSystem)`.)

**Is Schmidhuber's S3.2 self-symbol an instance of A1?  No, not as stated; it is a strictly different kind of object.**

1. S3.2's "internal symbol or code representing itself" is a *designator inside a compressed description* of the history: something that can be SAID. A1 asks for a `code` that the system's own `interp` EXECUTES to reproduce `f` on every state. `AlphabetRelativity.isAware_not_determined_by_expressive_data` (AlphabetRelativity.lean:391) is already the in-tree theorem that these come apart: two systems agreeing on P, A, enc, f, classifier, benchmark and differing only in `interp` split on `IsAware`. A self-symbol with no interpreter that runs it is `inertSystem`.
2. A1 quantifies over ALL states (`∀ p`). Schmidhuber's compressor compresses the history SO FAR (finite). The instrument proves these differ: `finite_replay_does_not_imply_closure` (H3, compiled) exhibits a `PhysicalAwareSystem` in which every finite self-history is losslessly replayed by some code and A1 fails. "It compresses its own history" does not give A1; a uniform (history-independent) self-code does.
3. Extra data A1 needs that S3.2 does not supply: (a) a decompressor fixed in advance and playing the role of `interp` (binary: code × input → output); (b) a state encoder `enc`; (c) a designated target map `f : state → word` = "the agent's own behaviour", (d) uniformity of the code over states. S3.2 supplies none of (a)-(d) and adds something A1 lacks: an activity predicate ("whenever this representation is actively used").
4. Extra data S3.2 needs that the Awareness subsystem does not have: a history/time index, actions, a compressor that CHANGES over time, any code-length function. `PhysicalSystem.evolution` exists but no A-condition reads it (RichWitness.lean:281-283 says so openly: "evolution is trivial (unused by A1-A4)").

**What already answers the word "conscious".** Schmidhuber's sentence is a stipulation ("could be called"), with an explicit "no mystic value" rider. The in-tree reception is the §4 silence family: `consciousness_underdetermined` (Markers.lean:174), `isAware_does_not_imply` / `isAware_does_not_imply_not` (Markers.lean:151/:161), `any_marking_profile_realizable` (Markers.lean:210), rich-grade `isAwareRich_underdetermines` (Rich.lean:307) and `isAwareRich_any_marking_profile` (Rich.lean:320); older single-marker form `isAware_underdetermines_valence` (Separation.lean:120); and the reuse precedent for an external paper, `GlobalWorkspace.workspace_signature_underdetermines_valence` (GlobalWorkspace.lean:616). These prove SILENCE over a free Bool field; they do not and cannot refute a stipulative naming. No predicate `Conscious` exists in the tree (Separation.lean:86-87 says this deliberately). H4 in the instrument is the generic form: any structural property `Q` true of `physproofRichSystem` (including "holds an active self-code") leaves every §4 marker free.

**The honest connecting theorems (no redefinition of IsAware), all compiled in `probes/awareness_01_self_history.lean`:**

- H1 `closure_iff_uniform_replay : AlphabetizationClosure S ↔ ∃ code, ∀ ps : List S.P.state, replay S code ps = rawSelfHistory S ps`. A1 is EXACTLY "one code word replays every finite self-history given the encoded states". Near-definitional (the ← direction is the singleton history) — must be disclosed as a restatement, GlobalWorkspace.lean:628 TAUTOLOGY DISCLOSURE idiom. H1' `closure_replays_orbit` specialises to the orbit under `S.P.evolution` — the first statement in the subsystem that reads the `evolution` field.
- H2 `selfCode_pays_off`: if every output word is nonempty and the history is longer than the code, the code is strictly shorter than the raw output stream. Instances: `stub_rawCost_zero` (the declared-grade `physproofSystem` has raw cost 0 on every history — nothing to compress, a compression-side reading of the witness-depth gap) and `rich_selfCode_breakeven` (the 102-byte gap-detector code beats the one-byte-per-verdict raw stream exactly when the history exceeds 102 spectra). This is S3.2's "it will profit from creating ... code representing itself" with a kernel-checked break-even. Caveat: H2 is pure counting and does not itself use the closure hypothesis; closure (H1) is what makes the code a LOSSLESS substitute. The saving is conditional on the encoded states being stored anyway.
- H3 `finite_replay_does_not_imply_closure` (described above): the converse boundary.
- H4 `any_structural_property_marker_silent`: the "conscious" wording.

## 1. Reusable assets (full list; structured return carries the top 30)

| # | name | file:line | signature (copied) | status | use |
|---|------|-----------|--------------------|--------|-----|
| 1 | PhysicalSystem | Awareness/Core.lean:77 | `structure PhysicalSystem where state : Type; evolution : state → state; temperature : ℝ` | def | substrate of the curious agent; `evolution` gives the orbit/history |
| 2 | Alphabetizer | Core.lean:101 | `structure Alphabetizer (P : PhysicalSystem) (A : DiscreteAlphabet) where interp : List A.sym → List A.sym → List A.sym; enc : P.state → List A.sym; f : P.state → List A.sym` | def | `interp` = decompressor, `code` = self-model |
| 3 | PhysicalAwareSystem | Core.lean:152 | 5-field structure (above) | def | carrier |
| 4 | AlphabetizationClosure (A1) | Core.lean:173 | `∃ code : List S.A.sym, ∀ p : S.P.state, S.f.interp code (S.f.enc p) = S.f.f p` | def | target of the S3.2 bridge |
| 5 | ThermodynamicGrounding (A2) | Core.lean:190 | `0 < S.P.temperature` | def | S2 storage arithmetic would sit on Thermo, not here |
| 6 | HonestlyClassifies (A3) | Core.lean:209 | `∃ d : List S.A.sym, S.classifier.classify d = ProofKind.genuine` | def | — |
| 7 | EmpiricallyAnchored (A4) | Core.lean:233 | `∀ e ∈ S.benchmark.experiments, \|e.predicted - e.measured\| ≤ ε * e.errorBound` | def | prediction-error shape (S4.1) lives here |
| 8 | IsAware | Core.lean:249 | conjunction | def; FROZEN | do not redefine |
| 9 | ProofKind / HonestClassifier | Core.lean:115 / :127 | 5 constructors / `classify : List A.sym → ProofKind; decGenuine` | def | — |
| 10 | BenchmarkExperiment / EmpiricalBenchmark | Core.lean:135 / :145 | `predicted measured errorBound : ℝ` / `experiments : List _; nonempty` | def | prediction-vs-observation pairs |
| 11 | physproofSystem | Awareness/PhysProof.lean:141 | `def physproofSystem : PhysicalAwareSystem` (all maps `fun _ => []`, state Unit) | def | the DEGENERATE witness: raw self-history cost 0 |
| 12 | physproof_isAware_unconditional | PhysProof.lean:440 | `PhysicalAwareSystem.IsAware physproofSystem 0.03` | proved, assert_pure_kernel | marker-silence witness |
| 13 | Closure | Awareness/AlphabetRelativity.lean:166 | `def Closure {P} {A} (g : Alphabetizer P A) : Prop := ∃ code : List A.sym, ∀ p : P.state, g.interp code (g.enc p) = g.f p` | def | unbundled A1; state compressor lemmas here |
| 14 | closure_iff_alphabetizationClosure | AlphabetRelativity.lean:171 | `(S : PhysicalAwareSystem) : Closure S.f ↔ AlphabetizationClosure S` (`Iff.rfl`) | proved | bridge |
| 15 | pushforward / closure_iff_pushforward | AlphabetRelativity.lean:198 / :214 | `(g : Alphabetizer P A) (σ : A.sym → B.sym) (ρ : B.sym → A.sym) (hρσ : ∀ a, ρ (σ a) = a) : Closure (pushforward g σ ρ) ↔ Closure g` | proved, pure kernel | self-code survives re-coding of the compressor's alphabet (S3.1 symbols are notation-free) |
| 16 | closure_transfers_along_simulation | AlphabetRelativity.lean:242 | `(gA : Alphabetizer P A) (gB : Alphabetizer P B) (τ : List A.sym → List B.sym) (henc : ∀ p, gB.enc p = τ (gA.enc p)) (hsim : ∀ c x, gB.interp (τ c) (τ x) = τ (gA.interp c x)) (hf : ∀ p, gB.f p = τ (gA.f p)) (h : Closure gA) : Closure gB` | proved, pure kernel | a better compressor that SIMULATES the old one keeps the self-code: the right lemma for "compressor improves, self-model persists" |
| 17 | execAlph / inertAlph / execSystem / inertSystem | AlphabetRelativity.lean:270/:277/:353/:362 | Bool-alphabet pair differing only in `interp` | def | a symbol without an interpreter |
| 18 | isAware_not_determined_by_expressive_data | AlphabetRelativity.lean:391 | 8-conjunct statement ending `IsAware execSystem 0.03 ∧ ¬ IsAware inertSystem 0.03` | proved, pure kernel | THE answer to "is a self-symbol A1?" |
| 19 | a1Rich_not_determined_by_expressive_data | AlphabetRelativity.lean:421 | `execSystem.f.enc = inertSystem.f.enc ∧ execSystem.f.f = inertSystem.f.f ∧ A1Rich execSystem ∧ ¬ A1Rich inertSystem` | proved | same at rich grade |
| 20 | ComputedByCode / HasKleeneFixedPoint | Awareness/FixedPoint.lean:107 / :137 | `∃ cF, ∀ c, S.f.interp cF c = F c` / `∀ F, ComputedByCode S F → ∃ c, ∀ input, S.f.interp c input = S.f.interp (F c) input` | defs; proved only for the stub by `rfl` (:166) | Goedel-machine / self-modifying-compressor statements would use this shape |
| 21 | bfInterp / bfFuelPolicy / gapCode / gapOutput | Awareness/RichWitness.lean:153/:143/:158/:161 | `def bfInterp (code input : List UInt8) : List UInt8`; `gapCode : List UInt8` (length 102, RichWitness inline example) | defs | the one real interpreter + real self-code in the subsystem |
| 22 | bfInterp_gapCode_closure | RichWitness.lean:186 | `(spec : FiniteSpectrum) : bfInterp gapCode (encodeUnary spec) = gapOutput spec` | proved (via ItFromBit `gapDetectorUnary_correct`, GapCorrectness.lean:339), pure kernel | non-stub A1 equation |
| 23 | NonDegenerate / A1Rich | RichWitness.lean:208 / :215 | `(∃ p q, S.f.f p ≠ S.f.f q) ∧ (∃ c₀ c₁ x, S.f.interp c₀ x ≠ S.f.interp c₁ x)` / `AlphabetizationClosure S ∧ NonDegenerate S` | defs | the grade any compression theorem must target to be non-vacuous |
| 24 | not_nonDegenerate_of_constant_f / stub_fails_A1Rich | RichWitness.lean:223 / :241 | `(hf : ∀ p q, S.f.f p = S.f.f q) : ¬ NonDegenerate S` / `¬ A1Rich physproofSystem` | proved | "dark room": a constant output stream has no rich self-code |
| 25 | bfSubstrate / bfAlphabet / bfAlphabetizer / bfAlphabetizer_closure | RichWitness.lean:284/:291/:298/:306 | `Alphabetizer bfSubstrate bfAlphabet` with `interp := bfInterp, enc := encodeUnary, f := gapOutput` | defs + proved | concrete instance for break-even |
| 26 | bf_unrestrictedSRT_false | RichWitness.lean:331 | `¬ ∀ F : List UInt8 → List UInt8, ∃ c, ∀ input, bfInterp c input = bfInterp (F c) input` | proved | diagonal precedent |
| 27 | A3Rich / bfClassify / bfClassify_surjective | RichClassifier.lean:170/:142/:222 | `∀ k : ProofKind, ∃ d, S.classifier.classify d = k` | proved (decide +kernel) | behavioural classifier by input-responsiveness: `genuine` = output tracks input, `specified` = constant. A ready-made "boring vs responsive" split |
| 28 | RichAwareSystem / IsAwareRich / IsAwareRich.to_declared | Rich.lean:123/:139/:168 | `A1Rich R.base ∧ A2Rich R.thermo ∧ A3Rich R.base ∧ EmpiricallyAnchoredInterval R.benchmarkI`; `(h : IsAwareRich R) : IsAware R.base 1` | proved, pure kernel | side-structure pattern: add a compressor dossier ALONGSIDE, never inside, the base |
| 29 | physproofRichBase / physproofRichSystem / physproof_isAwareRich | Rich.lean:186/:196/:218 | `IsAwareRich physproofRichSystem` | proved, assert_pure_kernel | rich witness |
| 30 | thermostatSystem / thermostat_isAware / declared_strictly_below_rich | Rich.lean:239/:251/:281 | `IsAware thermostatSystem 0.03 ∧ ∀ R : RichAwareSystem, R.base = thermostatSystem → ¬ IsAwareRich R` | proved | the declared grade is cheap: a thermostat passes |
| 31 | MarkedRichSystem / isAwareRich_underdetermines / isAwareRich_any_marking_profile | Rich.lean:290/:307/:320 | `(m : PhilosophicalMarker) : ∃ D₁ D₂ : MarkedRichSystem, D₁.sys = D₂.sys ∧ IsAwareRich D₁.sys ∧ IsAwareRich D₂.sys ∧ (D₁.Carries m ∧ ¬ D₂.Carries m)` | proved | "conscious" wording at rich grade |
| 32 | PhilosophicalMarker / MarkedSystem / Carries | Markers.lean:110/:120/:127 | 4 constructors incl. `phenomenalConsciousness` | defs | — |
| 33 | isAware_underdetermines / isAware_does_not_imply / isAware_does_not_imply_not | Markers.lean:140/:151/:161 | `(m) : ¬ ∀ D : MarkedSystem, D.IsAware 0.03 → Carries D m` | proved, pure kernel | — |
| 34 | consciousness_underdetermined | Markers.lean:174 | `∃ D₁ D₂ : MarkedSystem, D₁.sys = D₂.sys ∧ D₁.IsAware 0.03 ∧ D₂.IsAware 0.03 ∧ (Carries D₁ .phenomenalConsciousness ∧ ¬ Carries D₂ .phenomenalConsciousness)` | proved | cite directly for S3.2 |
| 35 | any_marking_profile_realizable | Markers.lean:210 | `(σ : PhilosophicalMarker → Bool) : ∃ D : MarkedSystem, D.sys = physproofSystem ∧ D.IsAware 0.03 ∧ ∀ m, Carries D m ↔ σ m = true` | proved | — |
| 36 | DecoratedSystem / isAware_underdetermines_valence / isAware_does_not_imply_valence | Separation.lean:100/:120/:134 | single-Bool form | proved | historical anchor |
| 37 | isAware_iff_core_and_witnessed | Separation.lean:163 | `(S) (ε) : IsAware S ε ↔ (AlphabetizationClosure S ∧ HonestlyClassifies S) ∧ (ThermodynamicGrounding S ∧ EmpiricallyAnchored S ε)` | proved | semi-decidable vs decidable split; S6's proposed experiments attach to the decidable half |
| 38 | A1_independent … awareness_conditions_independent | Independence.lean:156/:203/:241/:281/:311 | four countermodels + omnibus | proved | template for "compression progress is independent of A1-A4" |
| 39 | empiricallyAnchored_mono_eps / empiricallyAnchored_of_sublist | Independence.lean:332/:345 | `(h : EmpiricallyAnchored S ε) (hεε' : ε ≤ ε') (hnn : ∀ e ∈ S.benchmark.experiments, (0:ℝ) ≤ e.errorBound) : EmpiricallyAnchored S ε'` | proved | error-budget monotonicity: improving predictor tightens ε |
| 40 | withBenchmark / A4_invariance_under_benchmark_revision | A4Invariance.lean:137/:176 | `(S) (ε) (B₁ B₂) (h : CompatibleRevision B₁ B₂) : IsAware (S.withBenchmark B₁) ε ↔ IsAware (S.withBenchmark B₂) ε` | proved | setter pattern for a time-indexed family of systems |
| 41 | IntervalBenchmarkExperiment / EmpiricallyAnchoredInterval / physproof_A4_empirical | Empirical.lean:116/:167/:207 | `∀ e ∈ B.experiments, e.measured.consistentWith (Set.Icc e.predictedLo e.predictedHi)` | proved | — |
| 42 | rydberg_relative_agreement_tight | Empirical.lean:253 | `\|rydbergPrediction_1s_2s - hydrogen_1s_2s.value\| ≤ (54 / 100000) * hydrogen_1s_2s.value` | proved | the single genuine derived prediction (S1 "physics as compression" example material) |
| 43 | ThermoAccounting / LandauerAccounted / WithinBekenstein / A2Rich | Thermo.lean:156/:180/:187/:192 | `0 < T.temperature_K ∧ 0 < T.erasuresPerStep ∧ kB_J_per_K * T.temperature_K * ln2_ub ≤ T.energyPerErasure_J` | defs | S2 "store everything": `storedBits` ≤ Bekenstein bracket is the existing storage-capacity predicate |
| 44 | LandauerAccounted.real_bound / subLandauer_fails | Thermo.lean:205/:275 | real Landauer inequality / `¬ LandauerAccounted subLandauerAccounting` | proved | cost of erasing when the compressor discards raw data |
| 45 | sunAwareSystem / sun_not_isAware | Sun.lean:155/:193 | `(ε : ℝ) : ¬ IsAware sunAwareSystem ε` | proved | capacity without organisation; analog of "white noise source" |
| 46 | WorkspaceFinding / WorkspaceReception / receiveFinding | Metatheory/GlobalWorkspace.lean:199/:269/:288 (namespace PhysProof.Metatheory.GlobalWorkspace) | 13-finding inductive, 4 receptions, total classifier | defs, self-declared tautology of construction | the RECEPTION-AUDIT template for compiling an external paper |
| 47 | workspace_signature_underdetermines_valence | GlobalWorkspace.lean:616 | `¬ ∀ D : DecoratedSystem, D.IsAware 0.03 → CarriesValence D` (`:= isAware_does_not_imply_valence`) | proved by reuse | exact precedent for S3.2 |
| 48 | a1_report_medium_is_thought_medium | GlobalWorkspace.lean:654 | `(S) (h : AlphabetizationClosure S) : ∃ code : List S.A.sym, ∀ p : S.P.state, S.f.interp code (S.f.enc p) = S.f.f p := h` | "proved" = definition re-exhibited | precedent AND warning (trap T6) |

Upstream of the subsystem, used by #21-25 (not part of my read scope; signatures checked by grep only): `gapDetectorUnary_correct` (Foundations/ItFromBit/GapCorrectness.lean:339), `bfRunOnInput` (ItFromBit/Interpreter.lean:184), `FiniteSpectrum := List Nat` (ItFromBit/GapDetector.lean:175), `hasGap` (:197), `encodeUnary` (:217).

## 2. Traps

- T1 DEGENERATE A1. `AlphabetizationClosure` is satisfied by all-constant maps with code `[]` (PhysProof.lean:107-110, 227-231); a thermostat is `IsAware` (Rich.lean:251). Any theorem "X ⇒ A1" or "X ⇒ IsAware" is close to worthless unless X is also shown to FAIL for the stub, or the conclusion is `A1Rich`. `stub_rawCost_zero` (instrument) is one such discriminating fact.
- T2 CONDITIONAL-FORM. Defining `HasSelfSymbol S := ∃ code, ∀ p, interp code (enc p) = f p` and proving `HasSelfSymbol S → AlphabetizationClosure S` is definitional repackaging; H1 is one unfolding away from it and must be labelled a restatement. The content-bearing pieces are H2 (quantitative), H3 (separation) and the BF instance.
- T3 FINITE vs UNIFORM. "Compresses the history so far" ⇏ A1 (H3, compiled). Any bridge needs a history-independent code.
- T4 `evolution` IS DEAD DATA. No A-condition reads `PhysicalSystem.evolution`; every in-tree witness uses `id` or `not`. A "history of the agent" built from it is trivial for all current witnesses (bfSubstrate.evolution = id, RichWitness.lean:284-286): the orbit is constant, so "compressing own orbit" on the rich witness is the dark-room case. A real S3.2 instance needs a new witness with non-trivial dynamics.
- T5 NO ACTIONS. `Alphabetizer.f : state → word` is an output map, not a policy over observations; Schmidhuber's agent has an action/observation loop. Nothing in the subsystem types "action".
- T6 NAME PROMISES MORE THAN TYPE. `a1_report_medium_is_thought_medium` is `h` (GlobalWorkspace.lean:654-658, self-disclosed). `landauer_bekenstein_grounding` proves `0 < 295` (PhysProof.lean:274-277). `honest_count_pipeline_live` proves `⟨[], rfl⟩` (:321-323). `pdg_codata_benchmark` is over the one entry `{0,0,1}` (:135-137). `physproof_alphabetizer_has_kleene_fixed_point` holds only because the stub interpreter is code-constant (FixedPoint.lean:166-171). Do not cite any of these as "PhysProof models itself / has a Kleene self-reference".
- T7 `bfInterp` IS NOT UNIVERSAL. Fuel policy 25·n+1200 (RichWitness.lean:143), `[]` on parse failure or fuel exhaustion (:153-155). It cannot serve as "the universal machine" in a Kolmogorov-style shortest-self-description claim; the module says so (:106-110). No positive SRT claim at rich level.
- T8 MARKER THEOREMS ARE SILENCE BY CONSTRUCTION. The marker is a free field never read by A1-A4, so underdetermination is automatic. They cannot be cited as "PhysProof proves a self-modelling compressor is not conscious", nor as refuting Schmidhuber's stipulation. Mapping constructor name → philosophical property is prose (Markers.lean:105-109).
- T9 A4 SHAPE BUG. Core `EmpiricallyAnchored` with `errorBound = σ` is unsatisfiable for real predictions and tautological for constants (Core.lean:222-232). Do not build "prediction error as reward" (S4.1) on Core A4; use the interval form or a fresh predictor type.
- T10 PERMANENT SORRYS WHOSE PROPS ARE TRIVIALLY TRUE. Sun.lean:253/:280/:306 and GlobalWorkspace.lean:691/:727 are symbolic markers (CANDOR notes). Do not discharge; do not copy this idiom for a Schmidhuber gap without the same disclosure. In particular a `schmidhuber_self_symbol_is_conscious_open` sorry would be the vacuous-existential trap again.
- T11 A2 IS POSITIVITY ONLY. Core A2 says nothing about storage; the S2 storage arithmetic belongs on `ThermoAccounting.storedBits` / `WithinBekenstein` (Thermo.lean:187), whose instance numbers (`storedBits := 10^12`, mass 1 kg, radius 0.1 m, Thermo.lean:231-238) are DECLARED, not measured.
- T12 STALE DOC PROSE. Sun.lean:100-101 still says "AWARENESS is strictly weaker than phenomenal consciousness", the phrasing Core.lean:240-243 says paper V4.0 retired. Core.lean:66-67 module doc also still says "deliberately weaker". Not load-bearing, but do not copy the phrase.
- T13 `noncomputable` rich base. `physproofRichBase` is noncomputable (ℝ benchmark); `rfl`/`decide` through it can hit max recursion (seen in the instrument; `show (gapOutput a).length = 1; rfl` and `decide +kernel` work).

## 3. Gaps (rough Lean cost)

- G1 No history / time / trajectory type anywhere in Awareness. Needed: `orbit`, `rawSelfHistory`, `replay`, `rawCost` (≈ 40 lines; drafted and compiled in the instrument).
- G2 No compressor-as-object: nothing of type "code-length function on histories", no family of compressors indexed by time. The telescoping instrument (`instrument_00_telescoping.lean`) has `C : ℕ → ℕ → ℝ` abstractly; tying `C s t` to an `Alphabetizer` family needs a `CompressorDossier` side-structure (Rich.lean:123 `RichAwareSystem` and Thermo.lean:156 `ThermoAccounting` are the pattern). ≈ 80-150 lines for structure + coupling + one instance.
- G3 No non-trivial-dynamics witness. Every `evolution` is `id`/`not`/`Nat.succ`(instrument). A witness whose own orbit is non-constant AND whose `f` along the orbit is non-constant AND closed by a real code: ≈ 100-200 lines if it reuses the BF gap detector with an evolution on `FiniteSpectrum` (e.g. `fun s => (s.length) :: s`), since `bfInterp_gapCode_closure` is already ∀ spec.
- G4 No "self-symbol occurs in the compressed history" predicate (a sub-word of a description that denotes the agent). Formalising "representing itself" beyond executability would need a semantics for descriptions; I see no honest cheap version. Recommend NOT attempting; record as prose boundary.
- G5 No activity predicate ("whenever this representation is actively used"). Would be a time-indexed Bool on a trajectory; meaningless without G2/G3.
- G6 Intended-grade Kleene SRT for `bfInterp` is open and blocked by the total-vs-partial mismatch (FixedPoint.lean:85-94, RichWitness.lean:106-110). Schmidhuber's Goedel-machine self-rewrite line (not in this paper's body) would need it. Not checked how large; the module calls it future work.
- G7 No optimality: nothing says the self-code is SHORTEST. `gapCode.length = 102` is a length, not a Kolmogorov complexity; `K_hasGap_bounded` (cited at PhysProof.lean:189-191; not opened by me) is reported as an upper bound only.

## 4. Hooks (theorem ideas; paper section compiled)

- K1 [S3.2] `closure_iff_uniform_replay` + `closure_replays_orbit` — COMPILED. "A1 = one code replays every finite self-history." Restatement; ship only with disclosure.
- K2 [S3.2 "it will profit from creating ... code representing itself"] `selfCode_pays_off` + `rich_selfCode_breakeven` (break-even at 102 spectra) + `stub_rawCost_zero` — COMPILED, pure kernel. Genuine arithmetic content, small.
- K3 [S3.2, boundary] `finite_replay_does_not_imply_closure` — COMPILED. The honest negative: compressing the history so far does not yield a self-model in the A1 sense.
- K4 [S3.2 "could be called self-aware or conscious"] `any_structural_property_marker_silent` — COMPILED; plus direct citation of Markers.lean:174 and Rich.lean:307. Reception = `conditionResonance` in the GlobalWorkspace.lean:269 vocabulary.
- K5 [S3.2 vs S3.1] "a symbol is not a self-model": cite `isAware_not_determined_by_expressive_data` (AlphabetRelativity.lean:391) as-is; optionally a new corollary that adding a designated self-NAME symbol to `inertSystem`'s alphabet via `pushforward` leaves closure false (follows from `closure_iff_pushforward`; uncompiled, ≈ 15 lines).
- K6 [S2(2)/S3.4 compressor improvement] "improvement that simulates preserves the self-code": instantiate `closure_transfers_along_simulation` (AlphabetRelativity.lean:242) for a time-indexed family `g : ℕ → Alphabetizer P A` with `hsim` between consecutive steps ⇒ `Closure (g 0) → ∀ t, Closure (g t)`. Uncompiled; ≈ 20 lines by induction. The hypothesis is strong (τ must commute with interp) — say so.
- K7 [S3.5 dark room] "a constant self-history admits no rich self-code": `not_nonDegenerate_of_constant_f` (RichWitness.lean:223) already is this; a one-line corollary phrased on `rawSelfHistory` (uncompiled). The white-noise half has NO anchor here (needs incompressibility; `MLRandom` is vacuous per the established facts).
- K8 [S6 proposed experiments / falsifiability] attach "reward vanishes when predictions stop improving" to the decidable half of `isAware_iff_core_and_witnessed` (Separation.lean:163) only as prose; no theorem proposed — nothing in this subsystem carries a reward.
- K9 [independence] "compression progress is not one of A1-A4": after G2, a 2-system countermodel pair in the style of Independence.lean:156 (same IsAware verdict, different progress) and the reverse. Uncompiled; ≈ 60 lines after G2.
- K10 [reception audit] a `SchmidhuberClaim` / reception classifier in the GlobalWorkspace.lean:199-302 idiom is the natural container; its `def` is content-free by the idiom's own admission (GlobalWorkspace.lean:284-287).

## 5. Not checked

- Whether `Papers/awareness/` prose already discusses Schmidhuber or compression-progress (did not open Papers/).
- `K_hasGap_bounded` and the KolmogorovComplexity module (out of role).
- The numeric-anchor block GlobalWorkspace.lean:484-600 and the long docstrings of Empirical/A4Invariance/Thermo were not read word-for-word.
- `grep -rl Schmidhuber PhysProof/Foundations/Awareness PhysProof/Foundations/Metatheory` returns no file (re-run after a first glob failure): the name does not occur in either directory.
- The instrument was compiled with `lake env lean` against existing oleans only; it is not part of any build target.

DONE
