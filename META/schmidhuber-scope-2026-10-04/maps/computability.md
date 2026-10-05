# Map: subsystem "computability" (Schmidhuber 2009 scoping, 2026-10-04)

Read-only scoping pass. Checkpoint file: findings appended as found.

## CHECKPOINT 1 — which computability notion the tree uses

Two disjoint notions coexist and are NOT bridged:

1. **Mathlib `Nat.Partrec.Code` / `Computable` / `ComputablePred`** (import `Mathlib.Computability.Halting`).
   Used by: `Foundations/Interpretability/VerificationAsymmetry.lean`, `Foundations/Cognition/BisimUndecidable.lean`,
   `Foundations/Metatheory/{TegmarkIPAM,PvsNPCompiled}.lean`, `Targets/SpectralGapUndecidability.lean`,
   `Targets/SpectralGapHierarchy.lean`. All undecidability theorems in the tree live here.
2. **In-house Brainfuck / register machine** (`Foundations/ItFromBit/`): `bfRun`, `bfRunOnInput` (fuel-bounded, total,
   `Option`-valued), `RegisterMachine`, `compile`. No `Computable` instance, no `Primcodable BFInstruction`, no halting
   theorem stated for BF. Kolmogorov complexity (`kolmogorovComplexity`, `UniversalInterpreter`) is defined over a THIRD
   object: an arbitrary `ℕ → Option (List UInt8)` with no computability constraint at all.
3. `Mathlib.Computability.TuringMachine.Computable` (TM2 / `FinTM2`) is used only for `InP`/`InNP` in
   `Foundations/Complexity/PolyTime.lean`; PvsNPCompiled.lean:104 says "no bridge from TM2 to `Nat.Partrec` is built".

## CHECKPOINT 2 — the reduction compiles (kernel-checked)

`META/schmidhuber-scope-2026-10-04/probes/computability_01_last_progress.lean` — compiled clean with
`lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false`, no error lines;
`#print axioms` on all four headline theorems: `[propext, Classical.choice, Quot.sound]`.
Imports only `PhysProof.Foundations.Interpretability.VerificationAsymmetry`. ~125 lines. Statements (compiled):

```lean
def descentLen (c : Code) (t : ℕ) : ℕ := if (evaln t c 0).isSome then 0 else 1
theorem descentLen_computable : Computable₂ descentLen
theorem descentLen_antitone (c : Code) : Antitone (descentLen c)
theorem descent_iff_halts (c : Code) : (∃ t, descentLen c t = 0) ↔ (eval c 0).Dom
theorem no_computable_last_progress_bound :
    ¬ ∃ B : Code → ℕ, Computable B ∧ ∀ c t, B c ≤ t → descentLen c t = descentLen c (B c)
theorem remaining_progress_undecidable :
    ¬ ComputablePred (fun c : Code => ∃ t, descentLen c t < descentLen c 0)
def UpperSemicomputable {α : Type} [Primcodable α] (f : α → ℕ) : Prop :=
  ∃ g : α → ℕ → ℕ, Computable₂ g ∧ (∀ a, Antitone (g a)) ∧ ∀ a, ∃ T, ∀ t, T ≤ t → g a t = f a
theorem descentLim_upperSemicomputable : UpperSemicomputable descentLim
theorem descentLim_not_computable : ¬ Computable descentLim
```

Reduction route (real lemma names): `PhysProof.Interpretability.certificate_check_computable` (computability of the
family) + `Nat.Partrec.Code.evaln_mono` (antitone) + `PhysProof.Interpretability.certificate_iff_halts`
(progress-ever ↔ halts) + `ComputablePred.halting_problem 0` (= `certificate_search_uncomputable 0`) via
`ComputablePred.computable_iff`.

HONEST SCOPE of what compiled: it is the halting problem in a compression costume. `descentLen` is a ONE-BIT toy family
(code length 1 until a halting certificate is found, then 0), not Schmidhuber's adaptive compressor and not K. The theorem
says: there EXISTS a uniformly computable family of non-increasing code-length sequences with no computable bound on the
last-improvement time. It does not say this of any particular learning compressor. Per fixed `c` a bound trivially exists
(non-uniformly); the content is entirely in the uniformity over `c`.

## CHECKPOINT 3 — asset table (signatures copied from source; status = what the file itself shows)

Paths relative to `/home/mischa/projects/PhysProof/`. "guarded" = `assert_no_sorry` present in the file for that name.
I did not run `#print axioms` on in-tree declarations except transitively through my own file (which closed on the
three standard axioms, so everything it uses from VerificationAsymmetry is pure-kernel).

### A. Mathlib-computability layer (the one to build on)

| # | Name | file:line | Signature | Namespace / import | Status | Use |
|---|------|-----------|-----------|--------------------|--------|-----|
| A1 | `certificate_check_computable` | `PhysProof/Foundations/Interpretability/VerificationAsymmetry.lean:224` | `Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ => Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2)` | `PhysProof.Interpretability`; `import PhysProof.Foundations.Interpretability.VerificationAsymmetry` | guarded, no axiom in file | computability of any time-indexed "compressor at step t" built from `evaln`; used in my file |
| A2 | `certificate_search_uncomputable` | same:237 | `(n : ℕ) : ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom)` | same | guarded; body is `ComputablePred.halting_problem n` | the halting target of every reduction |
| A3 | `certificate_iff_halts` | same:247 | `(c : Nat.Partrec.Code) (n : ℕ) : (Nat.Partrec.Code.eval c n).Dom ↔ ∃ k x, x ∈ Nat.Partrec.Code.evaln k c n` | same | guarded | "progress ever happens ↔ halts"; used in my file |
| A4 | `export_equivalence_undecidable` | same:271 | `(c₀ : Nat.Partrec.Code) (hne : ∃ c, Nat.Partrec.Code.eval c ≠ Nat.Partrec.Code.eval c₀) : ¬ ComputablePred (fun c : Nat.Partrec.Code => Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀)` | same | guarded; Rice via `ComputablePred.rice₂` | "is this compressor already optimal / equal to the ideal one" is undecidable; hypothesis satisfiable (example at :403) |
| A5 | `FuelBoundedAgree` | same:303 | `def FuelBoundedAgree (S : Finset ℕ) (k : ℕ) (c c' : Nat.Partrec.Code) : Prop := ∀ n ∈ S, Nat.Partrec.Code.evaln k c n = Nat.Partrec.Code.evaln k c' n` | same | def, Decidable instance :312 | the decidable finite shadow: "observer at time t" with bounded resources (S3.8 observer-dependence) |
| A6 | `fuelBoundedAgree_of_fuel_zero` | same:328 | `(S : Finset ℕ) (c c' : Nat.Partrec.Code) : FuelBoundedAgree S 0 c c'` | same | guarded | degenerate-case control for any time-indexed statement |
| A7 | `eval_eq_of_forall_fuelBoundedAgree` | same:340 | `(c c' : Nat.Partrec.Code) (h : ∀ (S : Finset ℕ) (k : ℕ), FuelBoundedAgree S k c c') : Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c'` | same | guarded | limit-of-decidables template (same shape as limit of code lengths) |
| A8 | `verification_asymmetry` | same:355 | `Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ => Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2) ∧ ∀ n, ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom)` | same | guarded | packaged pair; restated verbatim at `Complexity/BoundedVerificationAsymmetry.lean:379` (`unbounded_verification_asymmetry`), `Metatheory/PvsNPCompiled.lean:419`, `Metatheory/TegmarkIPAM.lean:744` |
| A9 | `ADLProgram`, `Bisimilar` | `PhysProof/Foundations/Cognition/BisimUndecidable.lean:76,81` | `abbrev ADLProgram : Type := Nat.Partrec.Code`; `def Bisimilar (a b : ADLProgram) : Prop := a.eval = b.eval` | `PhysProof.Cognition`; `import PhysProof.Foundations.Cognition.BisimUndecidable` | guarded (file has no pure-kernel guard) | naming precedent for "program in a Turing-complete language" |
| A10 | `cogarch_bisim_undecidable` | same:102 | `(a₀ : ADLProgram) : ¬ComputablePred fun a : ADLProgram => Bisimilar a a₀` | same | guarded | UNCONDITIONAL Rice instance (no `hne`): stronger-to-use than A4 |
| A11 | `architectural_reduction_no_general_test` | same:136 | `(a₀ : ADLProgram) : ¬∃ f : ADLProgram → Bool, Computable f ∧ ∀ a : ADLProgram, Bisimilar a a₀ ↔ f a = true` | same | guarded | the `Bool`-classifier phrasing; template for "no computable test says the compressor is done" |
| A12 | Mathlib `Nat.Partrec.Code.evaln_mono` | `.lake/packages/mathlib/Mathlib/Computability/PartrecCode.lean:613` | `∀ {k₁ k₂ c n x}, k₁ ≤ k₂ → x ∈ evaln k₁ c n → x ∈ evaln k₂ c n` | Mathlib | — | antitone code length; used in my file |
| A13 | Mathlib `ComputablePred.halting_problem`, `halting_problem_re`, `rice`, `rice₂`, `computable_iff` | `.lake/packages/mathlib/Mathlib/Computability/Halting.lean:209,219,237,~270` | (see Mathlib) | `import Mathlib.Computability.Halting` | — | `REPred` gives lower-semicomputability of "progress happens" for free |
| A14 | `spectral_gap_undecidable` | `PhysProof/Targets/SpectralGapUndecidability.lean:588` | `(encode : Nat.Partrec.Code → LatticeHamiltonianDesc) (h_comp : Computable encode) (h_halting : ∀ (c : Nat.Partrec.Code), (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (encode c).hasSpectralGap) : ¬ ComputablePred (fun desc : LatticeHamiltonianDesc => desc.hasSpectralGap)` | `PhysProof` (not in my read list; signature only) | conditional on an encoding; the unconditional form (:995) rests on three `axiom`s (:737, :760, :840) | proof TEMPLATE for a many-one reduction through `ComputablePred.computable_iff`; do not cite as unconditional |

### B. In-house machines (ItFromBit)

| # | Name | file:line | Signature | Status | Use |
|---|------|-----------|-----------|--------|-----|
| B1 | `bfRun` | `PhysProof/Foundations/ItFromBit/Interpreter.lean:171` | `def bfRun (prog : List BFInstruction) (s : BFState) : Nat → Option BFState` (structural on fuel) | def | a concrete, kernel-executable time-bounded "decompressor" |
| B2 | `bfRunOnInput` | same:184 | `def bfRunOnInput (prog : List BFInstruction) (inp : List UInt8) (fuel : Nat) : Option (List UInt8)` | def | "program p outputs history h within t steps" = time-bounded description |
| B3 | `bfRun_agrees_with_step` | same:292 | `(prog : List BFInstruction) (s : BFState) (fuel : Nat) (finalState : BFState) (h : bfRun prog s fuel = some finalState) : ∃ n : Nat, n ≤ fuel ∧ BFMultiStep n (prog, s) ([], finalState)` | file says sorry-free | links interpreter to `BFStep` semantics |
| B4 | `bfRun_of_eq_some_of_le` | `PhysProof/Foundations/Interpretability/FuelBoundedAgreeBF.lean:354` | `{p : List BFInstruction} {s t : BFState} {k : ℕ} (h : bfRun p s k = some t) {k' : ℕ} (hk : k ≤ k') : bfRun p s k' = some t` | proved | fuel monotonicity ⇒ time-bounded BF description length is antitone in the time budget |
| B5 | `bfRunOnInput_of_eq_some_of_le` | same:361 | `{p : List BFInstruction} {inp out : List UInt8} {k : ℕ} (h : bfRunOnInput p inp k = some out) {k' : ℕ} (hk : k ≤ k') : bfRunOnInput p inp k' = some out` | proved | same, output form |
| B6 | `BFFuelBoundedAgree` | same:250 | `def BFFuelBoundedAgree (S : Finset (List UInt8)) (fuel : ℕ) (p p' : List BFInstruction) : Prop := ∀ inp ∈ S, bfRunOnInput p inp fuel = bfRunOnInput p' inp fuel` | def + Decidable :256 | decidable observer-bounded agreement on BF; kernel can `decide` it |
| B7 | `bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree` | same:593 | `(p p' : List BFInstruction) : (∀ (S : Finset (List UInt8)) (fuel : ℕ), BFFuelBoundedAgree S fuel p p') ↔ bfRunOnInput p = bfRunOnInput p'` | proved | limit statement on BF |
| B8 | `it_from_bit` | `PhysProof/Foundations/ItFromBit/ItFromBit.lean:323` | `(spec : FiniteSpectrum) (fuel : Nat) (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) : (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔ bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1]` | guarded; file comment :341-348 says closure = three standard axioms | the one concrete short program with a proved semantics: a worked "regularity = short program" example (S1) |
| B9 | `gapDetectorUnaryAST`, `gapDetectorUnaryStr`, `parse_unary` | `PhysProof/Foundations/ItFromBit/GapDetector.lean:327,391,615` | `def gapDetectorUnaryAST : List BFInstruction`; `def gapDetectorUnaryStr : String`; `theorem parse_unary : bfParse gapDetectorUnaryStr = some gapDetectorUnaryAST` | proved | the 102-character description (flat length; AST `.length` is 29 — see traps) |
| B10 | `parse_instrListToString` | `PhysProof/Foundations/ItFromBit/Brainfuck.lean:545` | `(prog : List BFInstruction) : …` (round-trip; rest not copied) | guarded | gives an injective string code for BF programs — the missing piece for a real BF description length |
| B11 | `rmStep`, `rmRun`, `RegisterMachine` | `PhysProof/Foundations/ItFromBit/RegisterMachine.lean:166,196,144` | `def rmRun (rm : RegisterMachine) (s : RMState rm.numRegisters) : Nat → Option (RMState rm.numRegisters)` | defs | second machine model |
| B12 | `brainfuck_simulates_register_machine_from_zero` | `PhysProof/Foundations/ItFromBit/TuringComplete.lean:4430` | `(rm : RegisterMachine) (fuel : Nat) (sₙ : RMState rm.numRegisters) (hrun : rmRun rm (rmInitialState rm.numRegisters) fuel = some sₙ) (hSmall : rm.instructions.length ≤ 256 := by omega) (hWfInc : …) (hHaltPC : sₙ.pc < rm.instructions.length) (hWfDec : …) (hTraceSmall : rmTraceSmall rm (rmInitialState rm.numRegisters) fuel) : ∃ (n : Nat) (bfFinal : BFState), BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal)` | file says sorry-free; file has 3 textual `native_decide` mentions (not checked whether live) | NOT a universality theorem — see traps |

### C. Kolmogorov layer (read because the task names `K_not_computable`)

| # | Name | file:line | Signature | Status | Use |
|---|------|-----------|-----------|--------|-----|
| C1 | `UniversalInterpreter` | `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:159` | `structure UniversalInterpreter where eval : ℕ → Option (List UInt8)` | def | "compressor/decoder" type; no computability, no universality |
| C2 | `kolmogorovComplexity` | same:176 | `noncomputable def kolmogorovComplexity (U : UniversalInterpreter) (x : List UInt8) : ℕ := open Classical in if h : ∃ p, U.eval p = some x then Nat.find h else 0` | def | code length under decoder U (as program INDEX) |
| C3 | `K_not_computable` | same:320 | `¬ ∃ (f : ℕ → ℕ), ∀ (U : UniversalInterpreter) (x : List UInt8), kolmogorovComplexity U x = f x.length` | guarded | NOT an uncomputability theorem — see traps |
| C4 | `CanSimulate`, `kolmogorov_simulate_le`, `invariance_theorem` | same:345,356,407 | `theorem kolmogorov_simulate_le (U V : UniversalInterpreter) (c : ℕ) (hsim : CanSimulate U V c) (x : List UInt8) (hV : ∃ p, V.eval p = some x) : kolmogorovComplexity U x ≤ kolmogorovComplexity V x + c` | guarded | "a better compressor shortens code by at most/at least c": the two-compressor comparison lemma S3.3-3.4 needs |
| C5 | `UniversalInterpreter.IsUniversal`, `K_bits`, `compressible_at_length_bounded` | `PhysProof/Foundations/Probability/MartinLofRandomness.lean:371,332,400` | `theorem compressible_at_length_bounded (U : UniversalInterpreter) (hU : U.IsUniversal) (n c : ℕ) : { w : List Bool \| w.length = n ∧ K_bits U w < c }.ncard ≤ c` | proved (per file) | counting: most strings are incompressible = "white noise is boring" (S3.5) |

### D. Finite-observation / complexity templates

| # | Name | file:line | Signature | Status | Use |
|---|------|-----------|-----------|--------|-----|
| D1 | `no_finite_observation_separates` | `PhysProof/Foundations/Cognition/SuperTuring.lean:303` | `(s : ℕ → ℝ) (N : ℕ) : ∃ t : ℕ → ℝ, Function.Periodic t (N + 1) ∧ ∀ k ≤ N, t k = s k` | guarded | impostor argument: any finite history has a perfectly regular (maximally compressible) continuation |
| D2 | `no_finite_test_certifies_aperiodicity` | same:326 | `(N : ℕ) (test : (Fin (N + 1) → ℝ) → Bool) (hsound : ∀ s : ℕ → ℝ, test (fun i => s (i : ℕ)) = true → Aperiodic s) : ∀ s : ℕ → ℝ, test (fun i => s (i : ℕ)) = false` | guarded | computability-FREE version of "no finite test certifies incompressibility" (S3.5 "apparently incompressible") |
| D3 | `agree_below_not_determine_growth` | `PhysProof/Foundations/Complexity/BoundedVerificationAsymmetry.lean:353` | `(N : ℕ) : ∃ f g : ℕ → ℕ, (∀ n ≤ N, f n = g n) ∧ (∃ p : Polynomial ℕ, ∀ n, f n ≤ p.eval n) ∧ ∀ p : Polynomial ℕ, ∃ n, p.eval n < g n` | guarded | template for "a finite learning curve does not determine whether progress will continue" (S6 proposed experiments) |
| D4 | `Polynomial.exists_lt_two_pow` | same:313 | `(p : Polynomial ℕ) (M : ℕ) : ∃ n, M < n ∧ p.eval n < 2 ^ n` | guarded | growth separation |
| D5 | `np_witness_iff_vector`, `certificate_space_card`, `decidableBoundedWitness` | same:239,225,258 | `theorem certificate_space_card (k : ℕ) : Fintype.card (List.Vector Bool k) = 2 ^ k` | guarded | bounded search over descriptions of length k is decidable: the resource-bounded compressor IS computable |
| D6 | `InP`, `InNP`, `DecisionProblem` | `PhysProof/Foundations/Complexity/PolyTime.lean:277,296,260` | `def InP (L : DecisionProblem) : Prop := Nonempty (Turing.TM2ComputableInPolyTime (fun x : List Bool => x) (fun b : Bool => [b]) L)` | guarded | only place a TIME-bounded machine exists; S2.1 "constant slowdowns" would need this, not Partrec |
| D7 | `universeOps_lloyd2002`, `brute_force_exceeds_universe` | `PhysProof/Foundations/Complexity/PhysicalSearchBudget.lean:237,279` | `def universeOps_lloyd2002 : ℚ := 10 ^ 120`; `theorem brute_force_exceeds_universe (n : ℕ) (hn : 399 ≤ n) : universeOps_lloyd2002 < 2 ^ n` | guarded | rational-arithmetic template for the S2 storage arithmetic (3e9 s, 1e10 neurons x 1e4 synapses, 6 bits/synapse, ~1e5 bit/s) |
| D8 | `ComputableReal` | `PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean:169` | `structure ComputableReal where approx : ℕ → ℚ; cauchy_rate : ∀ (m n : ℕ), \|approx m - approx n\| ≤ (1 : ℚ) / (↑(min m n) + 1)` | def | in-tree notion of "computable with a modulus"; an upper-semicomputable real is exactly a limit WITHOUT this modulus |
| D9 | `bennett_reversibility`, `ReversibleMachine` | `PhysProof/Foundations/ReversibleComputation.lean:299,260` | `∀ (f : ℕ → ℕ), ∃ (State : Type) (init final : ℕ → State) (steps : ℕ → List (State → State)), (∀ n, ∀ s ∈ steps n, Function.Bijective s) ∧ (∀ x, (steps x).foldl (fun s g => g s) (init x) = final (f x))` | guarded | S2 "store everything" = keep the history (no erasure) — but see traps; reuse the Fredkin/Toffoli lemmas only |

Not relevant to this paper (read, nothing reusable): `Foundations/Complexity/RandomSAT.lean` (random 3-SAT first moment),
`Computable/HydrogenSpectrum.lean` (rational hydrogen levels; "Computable" in the directory name means executable ℚ
arithmetic, not recursion theory), `ItFromBit/{Compiler,HardwareInTheLoop,GapCorrectness*}.lean`,
`Cognition/SuperTuring.lean` Table-1 part (:162-271).
Not read in full (too large for this pass, outlined by grep only): `ItFromBit/TuringComplete.lean` (4494 lines),
`GapCorrectness*.lean` (about 5500 lines), `GapDetector.lean` body.

## CHECKPOINT 4 — traps

T1. **`K_not_computable` proves nothing about computability** (`KolmogorovComplexity.lean:320`). The statement has no
    `Computable` in it; it refutes "K is a function of string length uniformly over ALL interpreters" with a 2-point
    toy interpreter. Own docstring :300-319 says so. A reduction "to K_not_computable" is not available. The classical
    theorem (K_U uncomputable for fixed universal U) is, per that docstring, "NOT yet formalized".
T2. **`bfInterpreter` is the constant-`none` interpreter** (`KolmogorovComplexity.lean:195-200`, "placeholder"). So
    `kolmogorovComplexity bfInterpreter x = 0` for every x. Any statement "relative to the BF interpreter" via this
    constant is degenerate. The real `bfRunOnInput` is never plugged into `UniversalInterpreter`.
T3. **`kolmogorovComplexity` returns 0 on unproducible strings** (:179-181) and measures the program INDEX `p`, not its
    bit length (docstring :166-168). Under `IsUniversal`, K_bits is injective (`MartinLofRandomness.lean:379`), so at most
    c strings of ANY length have K < c — index-scale, not log-scale; `isIncompressible` (`n ≤ K_bits + c`, :474) is then far
    weaker than the textbook notion. `IsUniversal` (:371) means only "surjective", not "simulates every machine".
T4. **`UniversalInterpreter` carries no computability hypothesis.** `eval : ℕ → Option (List UInt8)` may be any function,
    so nothing "semicomputable" can be proved about `kolmogorovComplexity U` in general.
T5. **`brainfuck_simulates_register_machine_from_zero` is not Turing completeness of BF in the Mathlib sense**
    (`TuringComplete.lean:4430`): conclusion is only "the compiled program halts" (no output correspondence in the
    conclusion), under `instructions.length ≤ 256`, registers < 256 along the trace (`hTraceSmall`). No link from
    `RegisterMachine` or `BFInstruction` to `Nat.Partrec.Code`; so NO halting-problem undecidability for `bfRun` is
    derivable today. Same file :4285 `hWfPC_unsatisfiable` records that a formerly used hypothesis held for no machine.
T6. **`bennett_reversibility` is closed by the degenerate witness** `init := f, steps := []`
    (`ReversibleComputation.lean:299-325`, own honesty note). Quantifies over all `f : ℕ → ℕ`. Do not cite as Bennett.
T7. **`spectral_gap_halting_reduction_unconditional` rests on axioms**, and the file's own docstring (:786-797) says the
    axiom `cubitt_perez_wolf_encoding_halting` (:840) asserts the mirror image of the cited theorem's direction.
T8. **Three machine models, no bridges**: `Nat.Partrec.Code` (undecidability), `FinTM2` (`InP`), BF/RM (kernel-run
    programs). `PvsNPCompiled.lean:104` states the TM2↔Partrec bridge is not built. A theorem proved on `Code` says
    nothing formal about BF programs or about polynomial time.
T9. **`mlrandom_false`** (established inline): hypothesis `MLRandom s` is unsatisfiable; `mlrandom_implies_incompressible`
    (`MartinLofRandomness.lean:587`) is therefore vacuous.
T10. **Interpreter trust**: `Interpreter.lean:340-390` documents that `native_decide` facts about `bfRun*` evaluated a
    different (4096-cell ByteArray) implementation; `bfRunOnInputImplFast_ne_bfRunOnInput` (:514). Any new BF fact must
    be kernel `decide`, never `native_decide`. `FuelBoundedAgreeBF.lean:522` records 23 native_decide axioms under the
    bitmap detector; the unary path is pure kernel.
T11. **Disguise test on my own file**: `no_computable_last_progress_bound` at its worst case IS the halting problem with
    `B` as a halting-time bound. It is honest as "there is a computable compressor family with no computable
    last-progress bound"; it would be dishonest as "Schmidhuber's curiosity reward has uncomputable horizon".
    Also `evaln t c 0 = none` for t = 0 regardless of c (Mathlib's bound guard), so `descentLen c 0 = 1` always.
T12. **`rmRun _ _ 0 = none` but `bfRun [] s 0 = some s`** (`RegisterMachine.lean:198`, `Interpreter.lean:172`): the two
    fuel conventions differ by one at the base case.

## CHECKPOINT 5 — gaps (with rough Lean cost)

G1. **`UpperSemicomputable` does not exist in the tree** (grep for semicomput/limit-comput over `PhysProof/**/*.lean`: the
    only hits are unrelated uses of `Antitone` etc.). It IS statable with Mathlib primitives — the definition in my file
    compiles (`Computable₂ g ∧ ∀ a, Antitone (g a) ∧ eventually-constant limit`). ℕ-valued version: ~10 lines.
    Real-valued (limit of non-increasing computable ℚ sequence, no modulus) version: ~40 lines, not compiled.
G2. **Real K is upper semicomputable but not computable, for a computable universal decoder.** Missing entirely.
    Needs: (a) a decoder type with a `Computable`/`Partrec` field (e.g. `U : ℕ →. ℕ` with `Nat.Partrec U`, or
    `Code`-indexed via `eval`), ~30 lines; (b) time-bounded K_t via bounded search over `evaln t`, with `Computable₂` and
    antitone proofs, ~120-200 lines (bounded `Nat.find` / `Nat.findGreatest` computability plumbing is the cost);
    (c) Berry-paradox or halting reduction for `¬ Computable K`, ~200-400 lines, needs `Nat.Partrec.Code.fixed_point₂`
    or an s-m-n argument. Estimate uncompiled; I rate (c) as the single hard item.
G3. **No bridge BF ↔ `Nat.Partrec.Code`.** Needed if the paper's compiled statements should be about the in-house machine
    ("the 102-character detector") rather than Mathlib codes. Requires `Primcodable BFInstruction` (nested inductive;
    ~100 lines), `Computable` for `bfRun` (~150 lines), and a `Code → BF` compiler correctness with OUTPUT
    correspondence (T5 says the existing theorem only gives halting, under 256-bounds): thousands of lines. Recommend NOT
    attempting; state the paper's computability theorems on `Code` and say so.
G4. **No time-indexed compressor / learner object.** Nothing in this subsystem models "compressor at step t" beyond
    `evaln t`. A `structure CompressorSchedule` (computable `len : ℕ → History → ℕ`, antitone in the first argument) is
    ~30 lines and my file's theorem then reads as "there is a schedule with no computable stabilisation bound".
G5. **No general (non-toy) version.** The natural strengthening — "for the canonical time-bounded-K schedule, no
    computable bound on last progress" — needs G2(a,b) plus a reduction: given `c`, a history whose K drops exactly when
    `c` halts. ~150 lines beyond G2(b); not compiled.
G6. **`REPred` / lower-semicomputable side unused in tree.** Mathlib has `ComputablePred.halting_problem_re`; "progress
    eventually happens is r.e. but not co-r.e." is a ~15-line corollary of my file, not compiled.
G7. **No Rice-style theorem about compressor optimality for a real compressor**; A4/A10 give it for "computes the same
    function as c₀" only.

## CHECKPOINT 6 — hooks (theorem ideas, with the paper section each would compile)

H1. (S1 "no general way to find the shortest program"; S3.6 "apparently incompressible") — LAND
    `no_computable_last_progress_bound` + `remaining_progress_undecidable` + `descentLim_upperSemicomputable` +
    `descentLim_not_computable` as written. COMPILED, pure kernel, ~125 lines, one import. Honest title: "a computable
    compressor family whose last-improvement time has no computable bound".
H2. (S6 experiment "Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any
    more?") — corollary of H1 + the established telescoping identity: for the `descentLen` family the total reward is
    `C 0 0 − C n n ∈ {0,1}` and "reward has vanished for good by time n" is not computably certifiable uniformly.
    Uncompiled; ~30 lines on top of H1 and `instrument_00_telescoping.lean`.
H3. (S3.5 "white noise is boring", finite-observer form) — transport D2: any sound finite-horizon test for "this stream
    will never yield compression progress" never fires; via `periodicExtension` every finite history extends to a
    periodic (hence eventually perfectly predictable) stream. Uncompiled; mostly restating
    `no_finite_test_certifies_aperiodicity` (`SuperTuring.lean:326`) with a compressibility reading; ~40 lines.
H4. (S3.8-3.10 "must take the subjective observer as a parameter") — observer = (finite input set S, fuel k); two
    observers `(S,k)`, `(S',k')` can disagree on whether two programs are "the same pattern": exhibit c, c' with
    `FuelBoundedAgree S k c c'` and `¬ FuelBoundedAgree S k' c c'`. The file's own examples (:387, :395) are one step
    from this. Uncompiled; ~25 lines, `decide`-free (uses `evaln` equation lemmas per docstring :308-311).
H5. (S3.13 "Once a joke is known … additional compression progress is impossible") — for an antitone ℕ-valued schedule,
    progress events are finite: `∀ c, {t | descentLen c (t+1) < descentLen c t}.Finite` and total progress ≤ initial
    length. Pure order theory on `Antitone (ℕ → ℕ)`; uncompiled; ~30 lines; needs no computability.
H6. (S2.1 "universal methods hide constant slowdowns") — `invariance_theorem` (`KolmogorovComplexity.lean:407`) and
    `kolmogorov_simulate_le` (:356) already give the additive-constant statement for description LENGTH; nothing in-tree
    gives it for TIME. Hook is a caveat, not a theorem: cite C4 for length, state time as open (needs D6-style TM2).
H7. (S2 storage arithmetic) — a `PhysicalSearchBudget`-style rational check: `3·10^9 s × 10^5 bit/s = 3·10^14 bit ≤
    (10^10 × 10^4 × 6)/2 = 3·10^14 bit` — the paper's numbers meet with EQUALITY (my arithmetic, not compiled in Lean;
    the paper says "roughly"). ~15 lines of `norm_num`; belongs to a Validation-style module.
H8. (S3.2 self-model) — out of this subsystem's proved reach: `Foundations/Awareness/FixedPoint.lean:166`
    (`physproof_alphabetizer_has_kleene_fixed_point_unconditional`) exists but its docstring (:70-105) says the route
    through `Nat.Partrec.Code.fixed_point₂` is "intended", not taken. A Kleene-recursion statement "some code's output
    contains its own index" would be a direct `fixed_point₂` application (~40 lines, uncompiled) — the honest compiled
    form of "the compressor's code for the history contains a code for itself".
H9. (S4.2 vs 4.1, error vs improvement) — on the `Code` layer: `descentLen c t = 1` for all t when c diverges (maximal
    "prediction error" forever) yet total progress is 0. A two-line corollary of `descent_iff_halts` showing the
    error-based reward (4.1) and improvement-based reward (4.2) come apart on a concrete family. Uncompiled; ~20 lines.

## Answer to the goal question

Yes — statable and provable today by reduction to an in-tree theorem, at the `Nat.Partrec.Code` layer:
`certificate_check_computable` + `certificate_iff_halts` (both `VerificationAsymmetry.lean`) + Mathlib `evaln_mono` +
`ComputablePred.halting_problem`. Compiled in `probes/computability_01_last_progress.lean`.
NOT available: a reduction to `K_not_computable` (T1), a version about the in-house BF machine (T5, G3), or a version
about true Kolmogorov complexity / Schmidhuber's actual adaptive compressor (G2, G5).

DONE
