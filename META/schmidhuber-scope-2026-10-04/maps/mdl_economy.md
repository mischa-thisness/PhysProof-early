# MAP: mdl_economy (Schmidhuber scope 2026-10-04)

Checkpoint file, appended as read. ParetoMDL.lean read in full (505 lines): zero sorry, 18 assert_pure_kernel guards (lines 468-503).

## Checkpoint 1 — Interpretability/{ParetoMDL,StarvationBound,VerificationAsymmetry}.lean read in full

- ParetoMDL: `mdl`, `mdl_strictMono`, `mdl_minimizer_pareto`, `fitDescriptionLength`, `dlReal`, `logPlus` — all pure kernel (assert_pure_kernel 486-503). NOTE `dlReal`/`fitDescriptionLength` are a CONVENTION (file line 76-77: "stated as the paper states them, not derived from a coding theorem").
- StarvationBound: `identification_lower_bound` (187), `goldilocks_window` (288), `goldilocks_width` (297), `revealedFraction` (344) + 5 theorems, `eureka_exists` (398). All pure kernel (461-477). goldilocks_window is a CAPACITY band between two fixed description lengths, NOT an inverted-U of interestingness.
- VerificationAsymmetry: `certificate_check_computable` (224), `certificate_search_uncomputable` (237), `certificate_iff_halts` (247), `export_equivalence_undecidable` (271), `FuelBoundedAgree` (303). Pure kernel (423-430). Relevant to paper S1 "no general way to find the shortest program".

## Checkpoint 2 — ProofEconomy/Goodhart.lean read in full (362 lines)

- namespace PhysProof.ProofEconomy; `variable {S : Type*}`; file does NOT set autoImplicit false (only linter.style.longLine, line 114).
- `AlignedOn` (162), `FaithfulProxy` (167), `isMaxOn_iff_of_alignedOn` (177), `no_faithful_proxy_of_no_common_optimum` (192), `common_optimum_of_faithfulProxy` (210, SELF-DECLARED conditional form), `countProxy` (219), `regimeValue` (226), `naturalRegime`/`extendedRegime` (229/232), `alignedOn_naturalRegime` (241), `goodhart_decoupling` (257), `twoGoals` (272), `goals_share_max_on_regime` (279), `goals_have_no_common_max_on_extended` (295), `tao_divergence` (316).
- assert_pure_kernel only on 4 of them (357-360): isMaxOn_iff_of_alignedOn, no_faithful_proxy_of_no_common_optimum, goodhart_decoupling, tao_divergence. Others have assert_no_sorry only.
- The decoupling witness is CONSTRUCTED (file line 66-68), an existence statement about one tent function, not a theorem about arbitrary proxies.

## Checkpoint 3 — ProofEconomy/ExpositionChannel.lean read (lines 24-431; dashboard header 1-23 not read)

- namespace PhysProof.ProofEconomy, opens PhysProof.InformationTheory; `variable {α : Type*} [Fintype α]`; imports ShannonEntropy + CrossEntropyKL.
- `readingCost d a := crossEntropy d a` (192) — a pure RENAME of crossEntropy.
- `readingCost_faithful` (196), `readingCost_ge_entropy` (200), `readingCost_eq_entropy_iff` (206), `honest_exposition_isLeast` (213), `friction_value_eq_klDiv` (227), `friction_value_pos` (232), `readingCost_flat` (244), `flattening_carries_no_signal` (260), `flattening_excess` (267), `misleading_worse_than_flat` (314), `emphasis` (325), `readingCost_emphasis` (340), `slick_exposition_unbounded` (356).
- assert_pure_kernel on only 4 (426-429): readingCost_flat, flattening_carries_no_signal, misleading_worse_than_flat, slick_exposition_unbounded.
- Units are NATS (Real.log), while ParetoMDL is BITS (Real.logb 2) and StarvationBound is ℕ bits (Nat.clog). Three unit systems in this subsystem.
- Every KL/Gibbs theorem carries a full-support hypothesis `(ha : ∀ i, 0 < a.prob i)` on the MODEL a.

## Checkpoint 4 — Pipeline.lean (lines 139-516) and LiveRoad.lean (lines 20-518) read; Clock/Modularity declarations extracted by grep only

- Pipeline: `Net` (181), `Net.capacity` (193), `Net.chain_capacity_isLeast` (267), `Net.saturation` (280), `Net.nonbottleneck_speedup_useless` (287), `Net.speedup_le_amdahl` (297), `bottleneck_migrates` (329), `backlog` (345), `backlog_eq_zero_of_le` (356), `backlog_ge_linear` (365), `backlog_unbounded` (387). assert_pure_kernel on 4 (512-515).
- LiveRoad: instantiation of Pipeline on an 11-stage `RoadStage`; no description-length content. Low reuse for this paper.
- ClockRepresentation / ModularitySignature: NOT read in full (headers and proof bodies skipped; signatures extracted). No description-length or reward content; reuse for this paper is nil apart from `circleBits`' docstring pointer.
- No file in either directory mentions "Schmidhuber" (grep -rl, 0 hits).

## Checkpoint 5 — hook probe COMPILED

`META/schmidhuber-scope-2026-10-04/probes/mdl_economy_hooks.lean` — clean exit, no error lines, `#print axioms` on all 8 named theorems = [propext, Classical.choice, Quot.sound]. Imports ParetoMDL + StarvationBound + ExpositionChannel + Goodhart (the four coexist in one file with no name clash).

---

# FINAL MAP

Scope read: ParetoMDL, StarvationBound, VerificationAsymmetry, Goodhart in full; ExpositionChannel from line 24; Pipeline from line 139; LiveRoad from line 20; ClockRepresentation and ModularitySignature signatures only (grep). Paper text itself NOT read by this agent — section numbers below follow the task brief.

All nine files: zero `sorry` tokens and zero `axiom` declarations in the code I read. "pure-kernel guarded" below means the file carries an `assert_pure_kernel` line for that name; "no-sorry guarded only" means only `assert_no_sorry`. I did not run `#print axioms` on in-tree declarations, only on the probe theorems that consume them.

Root imports: `PhysProof.lean:378-383` and again `:549-554` (Interpretability, listed twice), `:392-395` (ProofEconomy).

## 1. Assets

### A. Two-part code / description length — `PhysProof/Foundations/Interpretability/ParetoMDL.lean`
namespace `PhysProof.Interpretability`; import `PhysProof.Foundations.Interpretability.ParetoMDL`; Mathlib-only imports.

| name | line | signature (verbatim) | status | use |
|---|---|---|---|---|
| `mdl` | 180 | `def mdl (q : ℝ × ℝ) : ℝ := q.1 + q.2` | def | total code length of (model bits, residual bits); the scalar whose DROP is a discovery |
| `mdl_strictMono` | 185 | `theorem mdl_strictMono : StrictMono mdl` | pure-kernel guarded | a Pareto-dominating theory gives strictly positive compression progress (probe H1) |
| `minimalFor_mdl_minimal` | 195 | `theorem minimalFor_mdl_minimal (P : ℝ × ℝ → Prop) (x : ℝ × ℝ) (h : MinimalFor P mdl x) : Minimal P x` | pure-kernel guarded | predicate form |
| `mdl_minimizer_pareto` | 204 | `theorem mdl_minimizer_pareto (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) (h : MinimalFor (· ∈ S) mdl x) : Minimal (· ∈ S) x` | pure-kernel guarded | "most beautiful among comparable patterns = shortest description" lands on the frontier (S3.3) |
| `mdl_minimizer_exists` | 211 | `theorem mdl_minimizer_exists (s : Finset (ℝ × ℝ)) (hs : s.Nonempty) : ∃ x, MinimalFor (· ∈ s) mdl x` | pure-kernel guarded | a finite hypothesis class always has a terminal point where progress stops |
| `weighted_mdl_minimizer_pareto` | 227 | `theorem weighted_mdl_minimizer_pareto (lam : ℝ) (hl : 0 < lam) (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) (h : MinimalFor (· ∈ S) (fun q => lam * q.1 + q.2) x) : Minimal (· ∈ S) x` | pure-kernel guarded | observer-dependence: the exchange rate λ is the observer parameter (S3.8-3.10) |
| `IsScalarizationMinimizer` | 241 | `def IsScalarizationMinimizer (S : Set (ℝ × ℝ)) (x : ℝ × ℝ) : Prop := ∃ lam : ℝ, 0 < lam ∧ MinimalFor (· ∈ S) (fun q => lam * q.1 + q.2) x` | def | "beautiful for SOME observer" |
| `no_strict_dominator` | 272 | `theorem no_strict_dominator (S : Set (ℝ × ℝ)) (x y : ℝ × ℝ) (h : Minimal (· ∈ S) x) (hy : y ∈ S) : ¬ (y.1 < x.1 ∧ y.2 ≤ x.2 ∨ y.1 ≤ x.1 ∧ y.2 < x.2)` | pure-kernel guarded | unfolds minimality |
| `logPlus` | 286 | `noncomputable def logPlus (x : ℝ) : ℝ := (1 / 2) * Real.logb 2 (1 + x ^ 2)` | def | residual bit cost |
| `dlReal` | 293 | `noncomputable def dlReal (ε r : ℝ) : ℝ := logPlus (r / ε)` | def | bits for one real residual at precision ε |
| `fitDescriptionLength` | 298 | `noncomputable def fitDescriptionLength (complexity ε : ℝ) (residuals : List ℝ) : ℝ := complexity + (residuals.map (dlReal ε)).sum` | def | the concrete B(D | O, t): compressor O = (complexity, residual list) |
| `fitDescriptionLength_eq_mdl` | 304 | `theorem fitDescriptionLength_eq_mdl (complexity ε : ℝ) (residuals : List ℝ) : fitDescriptionLength complexity ε residuals = mdl (complexity, (residuals.map (dlReal ε)).sum) := rfl` | pure-kernel guarded (rfl) | bridge |
| `logPlus_monotoneOn` | 327 | `theorem logPlus_monotoneOn : MonotoneOn logPlus (Set.Ici 0)` | pure-kernel guarded | smaller residuals ⇒ fewer bits ⇒ progress |
| `inaccuracy_nonneg` | 345 | `theorem inaccuracy_nonneg (ε : ℝ) : ∀ residuals : List ℝ, 0 ≤ (residuals.map (dlReal ε)).sum` | pure-kernel guarded | progress ≤ old total when complexity ≥ 0 |
| `kineticEnergyFrontier` | 392 | `noncomputable def kineticEnergyFrontier : Finset (ℝ × ℝ) := {(0, 30), (15, 22), (27, 43 / 2), (27, 0)}` | def; PIXEL-READ numbers | in-tree Newton→Einstein example for S1 |
| `kineticEnergyFrontier_mdl_minimizer` | 398 | `theorem kineticEnergyFrontier_mdl_minimizer : MinimalFor (· ∈ kineticEnergyFrontier) mdl (27, 0)` | pure-kernel guarded | Einstein is the terminal point |

Also: `dlNat` (279), `dlInt` (282), `mdlEpsilon` (289), `logPlus_nonneg` (309), `logPlus_zero` (314), `logPlus_neg` (317), `logPlus_one` (322), `dlReal_nonneg` (337), `dlReal_neg` (340), `pareto_point_exists` (218), `scalarization_minimizer_pareto` (248), `mdl_minimizer_isScalarizationMinimizer` (254), `pareto_of_minimal` (265), `kineticEnergyFrontier_classical_pareto` (407).

### B. Counting / Goldilocks / leak curve — `PhysProof/Foundations/Interpretability/StarvationBound.lean`
namespace `PhysProof.Interpretability`; Mathlib-only imports; all 17 theorems pure-kernel guarded (461-477).

| name | line | signature (verbatim) | use |
|---|---|---|---|
| `identification_lower_bound` | 187 | `theorem identification_lower_bound {H : Type} [Fintype H] (k : ℕ) (learn : (Fin k → Bool) → H) (hs : Function.Surjective learn) : Fintype.card H ≤ 2 ^ k` | floor under ANY compressor: no learner compresses a class of N explanations below log₂ N bits of history (S1; also total-reward ceiling) |
| `identification_bits` | 196 | `theorem identification_bits {H : Type} [Fintype H] (k : ℕ) (learn : (Fin k → Bool) → H) (hs : Function.Surjective learn) : Nat.log 2 (Fintype.card H) ≤ k` | log form |
| `function_identification_bits` | 206 | `theorem function_identification_bits (n d k : ℕ) (hn : n ≠ 0) (learn : (Fin k → Bool) → (Fin d → Fin n)) (hs : Function.Surjective learn) : d * Nat.log 2 n ≤ k` | function classes |
| `tableBits` / `circleBits` | 270 / 275 | `def tableBits (n : ℕ) : ℕ := n * n * Nat.clog 2 n` / `def circleBits (n : ℕ) : ℕ := n * Nat.clog 2 n` | rote code vs regularity code |
| `goldilocks_window` | 288 | `theorem goldilocks_window (n : ℕ) (hn : 2 ≤ n) : circleBits n < tableBits n` | a discovery (table → clock) as a strict description-length drop |
| `goldilocks_width` | 297 | `theorem goldilocks_width (n : ℕ) : tableBits n = circleBits n + n * (n - 1) * Nat.clog 2 n` | the SIZE of that discovery: n(n−1)⌈log₂ n⌉ bits, exact (S3.7) |
| `revealedFraction` | 344 | `noncomputable def revealedFraction (b : ℝ) (m : ℕ) : ℝ := 1 - (1 - 1 / b) ^ m` | a ready-made learning curve; its increments are a per-sample progress signal |
| `revealedFraction_lt_one` | 357 | `theorem revealedFraction_lt_one (b : ℝ) (hb : 1 < b) (m : ℕ) : revealedFraction b m < 1` | cumulative reward bounded |
| `revealedFraction_mono` | 366 | `theorem revealedFraction_mono (b : ℝ) (hb : 1 ≤ b) : Monotone (revealedFraction b)` | progress ≥ 0 |
| `revealedFraction_tendsto_one` | 381 | `theorem revealedFraction_tendsto_one (b : ℝ) (hb : 1 < b) : Filter.Tendsto (revealedFraction b) Filter.atTop (nhds 1)` | increments → 0: "reward vanishes as predictions become perfect" (S6) |
| `eureka_exists` | 398 | `theorem eureka_exists (b : ℝ) (hb : 1 < b) (α : ℝ) (hα : α < 1) : ∃ m : ℕ, α < revealedFraction b m` | existence only |

Also: `table_identification_bits` (222), `genericRelationBits` (237) … `treeBits` (265), `goldilocks_width_sub` (304), `circleBits_le_tableBits` (311), `symmetricRelationBits_le` (317), `reflexiveRelationBits_le` (325), `totalOrderBits_le_circleBits` (331), `revealedFraction_zero` (347), `revealedFraction_one` (351).

### C. Mismatched-code cost — `PhysProof/Foundations/ProofEconomy/ExpositionChannel.lean`
namespace `PhysProof.ProofEconomy`; imports `PhysProof.Foundations.InformationTheory.{ShannonEntropy,CrossEntropyKL}`; `variable {α : Type*} [Fintype α]`.

| name | line | signature (verbatim) | status | use |
|---|---|---|---|---|
| `readingCost` | 192 | `noncomputable def readingCost (d a : FinDist α) : ℝ := crossEntropy d a` | def (rename) | expected code length of d-data under compressor a = subjective B in expectation |
| `readingCost_faithful` | 196 | `theorem readingCost_faithful (d : FinDist α) : readingCost d d = H d` | no-sorry guarded only | cost at the perfect compressor; NO full-support hypothesis |
| `readingCost_ge_entropy` | 200 | `theorem readingCost_ge_entropy (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) : H d ≤ readingCost d a` | no-sorry guarded only | no compressor beats the truth ⇒ progress has a floor |
| `readingCost_eq_entropy_iff` | 206 | `theorem readingCost_eq_entropy_iff (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) : readingCost d a = H d ↔ d = a` | no-sorry guarded only | progress exhausted IFF the model is exact |
| `friction_value_eq_klDiv` | 227 | `theorem friction_value_eq_klDiv (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) : readingCost d a - H d = klDivD d a` | no-sorry guarded only | remaining compressible regularity = KL to truth; expected progress = KL drop (probe H2) |
| `friction_value_pos` | 232 | `theorem friction_value_pos (d a : FinDist α) (ha : ∀ i, 0 < a.prob i) (hne : d ≠ a) : 0 < readingCost d a - H d` | no-sorry guarded only | something is still learnable whenever the model is wrong |
| `readingCost_flat` | 244 | `theorem readingCost_flat [Nonempty α] (d : FinDist α) : readingCost d (uniformDist α) = Real.log (Fintype.card α)` | pure-kernel guarded | the know-nothing compressor costs log n on every source |
| `flattening_carries_no_signal` | 260 | `theorem flattening_carries_no_signal [Nonempty α] (d d' : FinDist α) : readingCost d (uniformDist α) = readingCost d' (uniformDist α)` | pure-kernel guarded | attention under a flat compressor cannot discriminate sources (S3.6) |
| `flattening_excess` | 267 | `theorem flattening_excess [Nonempty α] (d : FinDist α) : readingCost d (uniformDist α) - H d = klDivD d (uniformDist α)` | no-sorry guarded only | total learnable regularity from a blank slate = log n − H(d): zero for noise, maximal for a dark room |
| `slick_exposition_unbounded` | 356 | `theorem slick_exposition_unbounded (B : ℝ) : ∃ (ε : ℝ) (h0 : 0 ≤ ε) (h1 : ε ≤ 1), 0 < ε ∧ ε < 1 ∧ B < readingCost (uniformDist (Fin 2)) (emphasis ε h0 h1)` | pure-kernel guarded | a single update can carry unbounded reward ("unusually large compression breakthrough", S3.7) — and unbounded surprise |

Also: `honest_exposition_isLeast` (213), `readingCost_flat_two` (276), `misleading_exceeds_log_two` (296), `misleading_worse_than_flat` (314), `emphasis` (325), `readingCost_emphasis` (340).

### D. Proxy vs goal — `PhysProof/Foundations/ProofEconomy/Goodhart.lean`
namespace `PhysProof.ProofEconomy`; Mathlib-only imports; `variable {S : Type*}`.

| name | line | signature (verbatim) | status | use |
|---|---|---|---|---|
| `AlignedOn` | 162 | `def AlignedOn (p v : S → ℝ) (A : Set S) : Prop := ∀ x ∈ A, ∀ y ∈ A, (p x ≤ p y ↔ v x ≤ v y)` | def | intrinsic reward p vs external value v over policies S |
| `FaithfulProxy` | 167 | `def FaithfulProxy {ι : Type*} (p : S → ℝ) (G : ι → S → ℝ) (A : Set S) : Prop := ∀ x ∈ A, IsMaxOn p A x → ∀ i, IsMaxOn (G i) A x` | def | curiosity as one scalar for several goals |
| `isMaxOn_iff_of_alignedOn` | 177 | `theorem isMaxOn_iff_of_alignedOn {p v : S → ℝ} {A : Set S} (h : AlignedOn p v A) {x : S} (hx : x ∈ A) : IsMaxOn p A x ↔ IsMaxOn v A x` | pure-kernel guarded | the exact condition under which S2.1's assumption ("a better explanation helps") is safe |
| `no_faithful_proxy_of_no_common_optimum` | 192 | `theorem no_faithful_proxy_of_no_common_optimum {ι : Type*} {G : ι → S → ℝ} {A : Set S} (hno : ¬ ∃ z ∈ A, ∀ i, IsMaxOn (G i) A z) (p : S → ℝ) (hf : FaithfulProxy p G A) : ¬ ∃ x ∈ A, IsMaxOn p A x` | pure-kernel guarded | if beauty and external reward have no common maximizer, no single intrinsic signal serves both |
| `regimeValue` | 226 | `noncomputable def regimeValue (x : ℝ) : ℝ := if x ≤ 1 then x else 2 - x` | def | tent witness |
| `alignedOn_naturalRegime` | 241 | `theorem alignedOn_naturalRegime : AlignedOn countProxy regimeValue naturalRegime` | no-sorry guarded only | aligned on the observed regime |
| `goodhart_decoupling` | 257 | `theorem goodhart_decoupling (B : ℝ) : ∃ x : ℝ, B < countProxy x ∧ regimeValue x < -B` | pure-kernel guarded | "curiosity may actually be harmful" (S2.1) — as a POSSIBILITY witness only |
| `tao_divergence` | 316 | `theorem tao_divergence : (∀ i, IsMaxOn (twoGoals i) naturalRegime 1) ∧ (∀ p : ℝ → ℝ, FaithfulProxy p twoGoals extendedRegime → ¬ ∃ x ∈ extendedRegime, IsMaxOn p extendedRegime x)` | pure-kernel guarded | template for a curiosity-specific witness |

Also: `common_optimum_of_faithfulProxy` (210, conditional form by its own docstring), `countProxy` (219), `naturalRegime` (229), `extendedRegime` (232), `regimeValue_eq_on_natural` (236), `regimeValue_of_one_lt` (246), `twoGoals` (272), `goals_share_max_on_regime` (279), `goals_have_no_common_max_on_extended` (295).

### E. Search vs check — `PhysProof/Foundations/Interpretability/VerificationAsymmetry.lean`
namespace `PhysProof.Interpretability`; imports `Mathlib.Computability.Halting`; all 8 pure-kernel guarded (423-430).

| name | line | signature (verbatim) | use |
|---|---|---|---|
| `certificate_check_computable` | 224 | `theorem certificate_check_computable : Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ => Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2)` | "computable progress measure" ingredient of S6: running a given compressor with a time bound is computable |
| `certificate_search_uncomputable` | 237 | `theorem certificate_search_uncomputable (n : ℕ) : ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom)` | adjacent to S1 "no general way to find the shortest program" — NOT that statement (see traps) |
| `certificate_iff_halts` | 247 | `theorem certificate_iff_halts (c : Nat.Partrec.Code) (n : ℕ) : (Nat.Partrec.Code.eval c n).Dom ↔ ∃ k x, x ∈ Nat.Partrec.Code.evaln k c n` | bridge |
| `export_equivalence_undecidable` | 271 | `theorem export_equivalence_undecidable (c₀ : Nat.Partrec.Code) (hne : ∃ c, Nat.Partrec.Code.eval c ≠ Nat.Partrec.Code.eval c₀) : ¬ ComputablePred (fun c : Nat.Partrec.Code => Nat.Partrec.Code.eval c = Nat.Partrec.Code.eval c₀)` | cannot decide whether a shorter program is equivalent to the old compressor |
| `FuelBoundedAgree` | 303 | `def FuelBoundedAgree (S : Finset ℕ) (k : ℕ) (c c' : Nat.Partrec.Code) : Prop := ∀ n ∈ S, Nat.Partrec.Code.evaln k c n = Nat.Partrec.Code.evaln k c' n` | decidable "same output on the stored history" — the resource-bounded compressor check |

### F. Capacity algebra — `PhysProof/Foundations/ProofEconomy/Pipeline.lean` (weak reuse)
`Net` (181), `Net.capacity` (193), `Net.saturation` (280) `theorem Net.saturation (b : Net) : ∀ a : Net, (Net.series a b).capacity ≤ b.capacity`, `backlog` (345) `noncomputable def backlog (arrival service : ℝ) : ℕ → ℝ`, `backlog_unbounded` (387) `theorem backlog_unbounded {arrival service : ℝ} (h : service < arrival) (B : ℝ) : ∃ k : ℕ, B < backlog arrival service k`. Possible reading for S2 "store everything": raw history arriving faster than the compressor digests it grows without bound. Thin; I would not build on it.

### G. No reuse: LiveRoad.lean (road instantiation), ClockRepresentation.lean, ModularitySignature.lean.

## 2. Traps

1. **`goldilocks_window` is not an inverted U.** It is `circleBits n < tableBits n`: one strict inequality between two fixed code lengths in ℕ (StarvationBound.lean:288). Nothing in the file says anything is maximal in the interior of the band. Citing it for S3.5 ("dark room and white noise both boring") would be a name promising more than the type. Its honest reuse is "a discovery of size `goldilocks_width`".
2. **Three unit systems.** ParetoMDL is bits over ℝ (`Real.logb 2`), StarvationBound is bits over ℕ (`Nat.clog`/`Nat.log`), ExpositionChannel is nats (`Real.log`). No conversion lemma exists in these files.
3. **`dlReal`, `fitDescriptionLength` are conventions.** ParetoMDL.lean:76-77: "stated as the paper states them, not derived from a coding theorem." There is no Kraft-valid code behind them; `mdl` is addition on ℝ × ℝ and accepts negative "lengths". A beauty B built on them inherits that.
4. **`dlReal ε r` with ε = 0** is `logPlus (r / 0) = logPlus 0 = 0`: every residual is free at zero precision. No positivity hypothesis on ε anywhere (lines 293, 298).
5. **`revealedFraction` has no domain guard.** At b = 0 it is `1 - 1^m = 0`; at b < 1 the base is negative. The probe's `second_sample_reward_le` compiled with NO hypothesis on b, which is the same symptom. The independence assumption is GenEFT's, not proved (StarvationBound.lean:73-74).
6. **`identification_lower_bound` needs surjectivity** of the learner onto the whole class (line 188). An agent that only ever reaches some hypotheses is not covered; and `{H : Type}` is universe-0 only.
7. **`readingCost` is `crossEntropy` renamed** (ExpositionChannel.lean:192). Any "new" theorem about it is a CrossEntropyKL theorem. Counting H2-style results as new mathematics would be definitional repackaging; they are one-line corollaries (the probe proofs are 3 lines each).
8. **Full-support hypothesis on the model** in every Gibbs/KL lemma (`ha : ∀ i, 0 < a.prob i`). A dark-room compressor that puts mass 1 on one symbol is excluded as a MODEL (fine as a SOURCE d). Whether `klDivD` with a zero-mass model is junk-valued was not checked.
9. **KL-to-truth is not Schmidhuber's S4.3 reward.** The paper's 1995 reward is KL between the learner's posterior and prior. What the in-tree lemmas give is `KL(d‖a) − KL(d‖a')`, with the unknown truth d as first argument. These differ in general; an identity relating them needs a Bayesian-update structure that is not in these files.
10. **Goodhart witnesses are constructed.** Goodhart.lean:66-68: "constructed, not discovered". `goodhart_decoupling` is about `countProxy x = x` and one tent function. It shows a proxy CAN decouple, nothing about compression progress. Instantiating it and calling it "curiosity is harmful" would be a relabelling.
11. **`common_optimum_of_faithfulProxy` is conditional form** by its own docstring (Goodhart.lean:202-209). Do not cite as content.
12. **`FaithfulProxy` is vacuous when p has no maximizer** on A — and `no_faithful_proxy_of_no_common_optimum` concludes exactly that p has none. So for divergent goals every "faithful" proxy is faithful vacuously. Sound, but a reward that is unbounded on the policy set satisfies FaithfulProxy for free.
13. **VerificationAsymmetry is halting, not Kolmogorov.** No theorem here says shortest-program length is uncomputable; S1's claim needs K-uncomputability, which this file does not contain (other subsystems not checked by me).
14. **Partial pure-kernel coverage** in ProofEconomy: Goodhart 4 of 7, ExpositionChannel 4 of 12, Pipeline 4 of 11 guarded names. The unguarded ones are not known to be impure; they are unverified by the file's own gate. The 8 probe theorems that consume `friction_value_eq_klDiv`, `readingCost_ge_entropy`, `readingCost_faithful` print pure kernel axioms, which covers those three transitively.
15. **Goodhart.lean, ExpositionChannel.lean, Pipeline.lean do not set `autoImplicit false`** in-file (only the longLine linter option). Whether the lakefile sets it globally: not checked.
16. **LiveRoad metadata is a dated snapshot** (2026-08-21). It records `stones_thm` as axiom-grade (line 249); the s913 commit title in the git log says the Stone axiom was retired. Not verified against `.sorry-db` by me. Irrelevant to the paper, but `road_remaining_count = 7` may be stale.
17. **`kineticEnergyFrontier` numbers are pixel readings** (ParetoMDL.lean:384-391). "Einstein saves 10 bits over mv²/2" is arithmetic on approximate readings, not a measurement.

## 3. Gaps

| gap | what is missing | rough Lean |
|---|---|---|
| G1 time-indexed compressor | No `Compressor`/observer type, no B(D | O, t), no I = ΔB. Everything here is static. | 60-120 lines: a structure `codeLen : ℕ → History → ℝ`, discrete derivative, the established telescoping identity as its first theorem |
| G2 inverted U proper | No theorem that interestingness is maximal strictly between "fully predictable" and "incompressible". | 40-80 lines in the leak model (general m: increment `(1/b)(1−1/b)^m` maximised at b = m+1, needs one calculus or AM-GM argument); a model-free version needs G1 |
| G3 posterior-vs-prior KL | No Bayesian update on `FinDist`, so S4.3's reward cannot be stated. | 150-250 lines (likelihood, posterior as FinDist, the identity expected-log-loss drop = mutual information); `mutualInfo_eq_klDivD_prod` in JointDistribution.lean is the likely seat, not read by me |
| G4 units | nats ↔ bits bridge between ExpositionChannel and ParetoMDL. | 10-20 lines |
| G5 Kraft-valid description lengths | `dlReal` is not a code length. A two-part code with a proved Kraft sum would make B a genuine code. | 100-200 lines if SourceCoding.lean has Kraft (not read by me) |
| G6 subadditivity (S3.11-3.13) | No statement that a joint description is shorter than the sum of the parts. | 20-40 lines over FinDist IF subadditivity of joint entropy is already in JointDistribution.lean (`mutualInfo_le_H_left` suggests so; not checked) |
| G7 curiosity-specific Goodhart witness | A policy set where compression progress and external reward are aligned on a regime and decouple off it. | 60-100 lines, copying `tao_divergence`'s shape; must be built from a progress functional, not `countProxy` |
| G8 reward-optimizer | No RL / policy / expected-future-reward object anywhere in these nine files. | out of scope for this subsystem |

## 4. Hooks (theorem ideas)

Compiled in `probes/mdl_economy_hooks.lean` (pure kernel axioms, 2026-10-04):

- **H1a `mdlProgress_pos_of_dominates`** — `(old new : ℝ × ℝ) (h : new < old) : 0 < mdlProgress old new`, with `mdlProgress old new := mdl old - mdl new`. Paper S3.7 / S1. COMPILED.
- **H1b `mdlProgress_pos_iff`** — `0 < mdlProgress old new ↔ new.1 - old.1 < old.2 - new.2`: a more complex theory is progress exactly when residual bits saved exceed complexity bits added (Newton → GR, S1). COMPILED. Trivial (linarith); its value is the statement.
- **H1c `no_progress_past_minimizer`** — `(h : MinimalFor (· ∈ S) mdl x) (y) (hy : y ∈ S) : mdlProgress x y ≤ 0`. S3.13 / S6 "reward vanishes when predictions do not improve any more", inside a fixed candidate set. COMPILED.
- **H1d** `example : mdlProgress (15, 22) (27, 0) = 10` on the pixel-read slide numbers. COMPILED. Illustration only.
- **H2a `expected_progress_eq_kl_drop`** — `readingCost d a - readingCost d a' = klDivD d a - klDivD d a'` under full support of a, a'. S3.4 eq. (1) in expectation; adjacent to S4.3 (see trap 9). COMPILED.
- **H2b `expected_progress_le_kl`** — `readingCost d a - readingCost d a' ≤ klDivD d a`. Total future reward is capped by present ignorance. COMPILED.
- **H2c `no_expected_progress_once_known`** — `(d a' : FinDist α) (ha' : ∀ i, 0 < a'.prob i) : readingCost d d - readingCost d a' ≤ 0`. S3.13 ("once a joke is known…") and BOTH ends of S3.5 at once: d may be a point mass (dark room) or uniform (noise). COMPILED. Honest reading: it says a correct model cannot improve; it does not say noise is boring to an agent whose model is still wrong.
- **H3a `revealed_increment`** — `revealedFraction b (m + 1) - revealedFraction b m = (1 / b) * (1 - 1 / b) ^ m`. S4.2 reward = improvement. COMPILED.
- **H3b `total_reward_lt_one`** — the range-n sum of increments is < 1 for b > 1. S6. COMPILED.
- **H3c `second_sample_reward_le`** — `revealedFraction b 2 - revealedFraction b 1 ≤ 1 / 4` for every real b, with the two `example`s `= 0` at b = 1 and `= 1/4` at b = 2. An inverted U in description length, in the leak model only (S3.5). COMPILED. See trap 5.
- **H4** direct instantiation of `isMaxOn_iff_of_alignedOn` with `intrinsic external : S → ℝ`. S2.1. COMPILED as an `example`; zero new content.

Uncompiled ideas:

- **H5 discovery size** — define a discovery as replacing the rote code by the regularity code and state its reward as `tableBits n - circleBits n = n * (n - 1) * Nat.clog 2 n` (already `goldilocks_width_sub`, StarvationBound.lean:304). S3.7. This is a re-reading of an existing theorem, not a new one.
- **H6 general-m Wundt curve** — for fixed m ≥ 1 the increment `(1/b)(1−1/b)^m` on b ≥ 1 is maximised at b = m + 1 and tends to 0 as b → ∞. S3.5/S3.6: the most interesting structure after m samples has description length m + 1. UNCOMPILED; I expect a weighted AM-GM proof, 30-60 lines.
- **H7 blank-slate budget** — from `flattening_excess`: total learnable regularity from the uniform compressor is `log n − H d`; zero iff d is uniform (via `readingCost_eq_entropy_iff`), maximal `log n` iff H d = 0. S3.5 as a statement about the SOURCE rather than the model. UNCOMPILED; the "iff H d = 0 ⇔ point mass" half needs a lemma I did not look for.
- **H8 observer as exchange rate** — `weighted_mdl_minimizer_pareto` read as S3.8-3.10: for two observers λ₁ ≠ λ₂ exhibit a 3-point candidate set whose minimizers differ ("no objective best art"), while both are Pareto-minimal. UNCOMPILED; norm_num on a Finset in the style of `kineticEnergyFrontier_mdl_minimizer`, ~30 lines.
- **H9 curiosity Goodhart witness** — gap G7. S2.1. UNCOMPILED.
- **H10 identification ceiling on lifetime reward** — combine the established telescoping identity with `identification_bits`: a learner that ends up distinguishing N hypotheses has consumed at least ⌊log₂ N⌋ bits. S2 storage arithmetic is the natural numeric instance. UNCOMPILED and the link between "reward" and "bits consumed" needs G1 first.

Ranking by honesty-adjusted value: H2c and H1b carry real paper sentences in one line each; H6 is the only candidate here with a non-trivial proof AND a claim the paper makes without proof; H3c/H6 must ship with trap 5 stated; H4/H5 are relabellings and should be presented as such or left out.

DONE
