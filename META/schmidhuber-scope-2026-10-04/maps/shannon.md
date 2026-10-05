# Map: subsystem "shannon" (in-house finite Shannon layer)

Scoping pass 2026-10-04 for Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, ..." (J. SICE 48(1), 2009).
Read-only. All paths relative to `/home/mischa/projects/PhysProof/`.

Files read in full: `PhysProof/Foundations/InformationTheory/{ShannonEntropy (297 lines), CrossEntropyKL (553), SourceCoding (476; lines 1-59 are dashboard header/SVG, skimmed), LossUniqueness (372; header lines 1-39 skimmed), JointDistribution (427)}.lean`.
`SparseSubframe.lean` (587): declaration outline + module docstring + guards read, proofs NOT read (it is cone geometry, unrelated to FinDist; see section 5).

Status vocabulary: "guarded" = the file itself carries `assert_no_sorry` and/or `assert_pure_kernel` on that name (so the already-green build checked it). "file shows no sorry" = grep of the six files for `sorry` / `^axiom` / `native_decide` found only prose and `assert_no_sorry` lines; no `sorry` token, no `axiom` declaration, no `native_decide` in any of the six.

## 0. One-paragraph answer to the focus questions

- **Namespace** `PhysProof.InformationTheory`; everything is over `variable {α : Type*} [Fintype α]`. `FinDist α` is a bare structure (`prob : α → ℝ`, `nonneg`, `sum_one`), not Mathlib's `PMF`, not a measure.
- **Log base: nats.** `H`, `infoContent`, `crossEntropy`, `klDivD`, `mutualInfo` all use `Real.log`. Bits companions exist only for entropy (`Hb = H / log 2`, ShannonEntropy:158) and cross-entropy (`crossEntropyB`, SourceCoding:264), plus `klDivD_div_log_two` (SourceCoding:341). No bits form of `mutualInfo`. The paper counts bits, so a development either works in nats and divides once, or adds a 3-line `mutualInfoB`.
- **Constructors available:** `uniformDist` (needs `[Nonempty α]`), `dirac` (needs `[DecidableEq α]`), `FinDist.prod`, marginals `FinDist.fst` / `FinDist.snd`, concrete `fairCoin`, `skewCoin`, `robotNew`, `robotOld`, `uniformPair`. Anything else is a raw structure literal.
- **Conditionals / posteriors: ABSENT in-tree.** No conditional distribution, no conditional entropy, no Bayes update, no pushforward/`map`, no channel/kernel, no n-fold product. (grep of `PhysProof/` for `FinDist.(map|bind|cond|pi)` and `condEntropy|condDist`: no hits. "conditioning reduces entropy" appears only as a docstring gloss on `mutualInfo_le_H_left`, JointDistribution:302-303.)
- **Chain rule: ABSENT.** `mutualInfo` is DEFINED as `H d.fst + H d.snd - H d` (JointDistribution:215); there is no `H(X,Y) = H(X) + H(Y|X)` because there is no `H(Y|X)`.
- **"Expected KL(posterior ‖ prior) = mutual information": one step away, and I took the step.** `META/schmidhuber-scope-2026-10-04/probes/shannon_01_bayes_surprise.lean` (about 90 lines, imports only `JointDistribution`) COMPILES (about 1.4 s, no error lines) and `#print axioms` reports `[propext, Classical.choice, Quot.sound]` for all three printed theorems. It defines `FinDist.condSnd` and `bayesSurprise` and proves `expected_bayesSurprise_eq_mutualInfo` with NO support hypothesis. See section 6.

## 1. Asset table (reusable declarations)

Import path = file path with `/`→`.` minus `.lean`, e.g. `import PhysProof.Foundations.InformationTheory.JointDistribution` (which transitively imports ShannonEntropy and CrossEntropyKL). SourceCoding and LossUniqueness are separate leaves and must be imported separately.

### 1a. ShannonEntropy.lean

| Name | Line | Signature (copied) | Status | Use |
|---|---|---|---|---|
| `FinDist` | 108 | `structure FinDist (α : Type*) [Fintype α] where prob : α → ℝ; nonneg : ∀ i, 0 ≤ prob i; sum_one : ∑ i, prob i = 1` | structure | the predictor / belief state type |
| `FinDist.prob_le_one` | 116 | `lemma prob_le_one (d : FinDist α) (i : α) : d.prob i ≤ 1` | no sorry | surprisal ≥ 0 |
| `FinDist.card_pos` | 121 | `lemma card_pos (d : FinDist α) : 0 < Fintype.card α` | no sorry | nonemptiness for free |
| `FinDist.ext` | 132 | `@[ext] protected lemma ext {d₁ d₂ : FinDist α} (h : ∀ i, d₁.prob i = d₂.prob i) : d₁ = d₂` | guarded (no_sorry) | "posterior = prior" as an equation |
| `FinDist.exists_pos` | 142 | `lemma exists_pos (d : FinDist α) : ∃ i, 0 < d.prob i` | guarded (no_sorry) | strictness arguments |
| `infoContent` | 152 | `noncomputable def infoContent (d : FinDist α) (i : α) : ℝ := - Real.log (d.prob i)` | def | per-observation code length under the current predictor (nats) |
| `H` | 155 | `noncomputable def H (d : FinDist α) : ℝ := ∑ i, Real.negMulLog (d.prob i)` | def | expected code length floor |
| `Hb` | 158 | `noncomputable def Hb (d : FinDist α) : ℝ := H d / Real.log 2` | def | bits |
| `H_eq_expected_surprisal` | 163 | `theorem H_eq_expected_surprisal (d : FinDist α) : H d = ∑ i, d.prob i * infoContent d i` | guarded (pure kernel) | prequential cost of a matched predictor |
| `H_nonneg` | 170 | `theorem H_nonneg (d : FinDist α) : 0 ≤ H d` | guarded (pure kernel) | |
| `uniformDist` | 175 | `noncomputable def uniformDist (α : Type*) [Fintype α] [Nonempty α] : FinDist α` | def | white-noise source |
| `H_uniform_eq_log_card` | 184 | `theorem H_uniform_eq_log_card (α : Type*) [Fintype α] [Nonempty α] : H (uniformDist α) = Real.log (Fintype.card α)` | guarded (no_sorry) | noise costs log n per symbol |
| `H_le_log_card` | 199 | `theorem H_le_log_card (d : FinDist α) : H d ≤ Real.log (Fintype.card α)` | guarded (pure kernel) | |
| `uniform_maximizes_entropy` | 226 | `theorem uniform_maximizes_entropy (α : Type*) [Fintype α] [Nonempty α] (d : FinDist α) : H d ≤ H (uniformDist α)` | guarded (pure kernel) | noise = incompressible extreme |
| `dirac` | 234 | `noncomputable def dirac [DecidableEq α] (a : α) : FinDist α` | def | dark-room source; also "the observed symbol" |
| `dirac_prob` | 239 | `@[simp] lemma dirac_prob [DecidableEq α] (a i : α) : (dirac a).prob i = if i = a then 1 else 0` | rfl | |
| `H_dirac` | 244 | `theorem H_dirac [DecidableEq α] (a : α) : H (dirac a) = 0` | guarded (no_sorry) | dark room: zero bits |
| `Hb_nonneg`, `Hb_le_logb_card` | 250, 255 | `theorem Hb_le_logb_card (d : FinDist α) : Hb d ≤ Real.logb 2 (Fintype.card α)` | no sorry | bits bounds |
| `fairCoin` | 264 | `noncomputable def fairCoin : FinDist Bool` | def | test fixture |

### 1b. CrossEntropyKL.lean

| Name | Line | Signature (copied) | Status | Use |
|---|---|---|---|---|
| `crossEntropy` | 120 | `noncomputable def crossEntropy (p q : FinDist α) : ℝ := - ∑ i, p.prob i * Real.log (q.prob i)` | def | expected code length of source `p` under compressor `q` — the paper's "bits required to encode D given O's current compressor" in expectation |
| `klDivD` | 125 | `noncomputable def klDivD (p q : FinDist α) : ℝ := ∑ i, p.prob i * Real.log (p.prob i / q.prob i)` | def | S4.3 reward (posterior vs prior); also wasted bits |
| `sub_le_mul_log_div` | 132 | `lemma sub_le_mul_log_div {pi qi : ℝ} (hpi : 0 ≤ pi) (hqi : 0 < qi) : pi - qi ≤ pi * Real.log (pi / qi)` | no sorry | per-symbol engine |
| `sub_lt_mul_log_div` | 153 | `lemma sub_lt_mul_log_div {pi qi : ℝ} (hpi : 0 < pi) (hqi : 0 < qi) (hne : pi ≠ qi) : pi - qi < pi * Real.log (pi / qi)` | no sorry | strict engine |
| `klDivD_nonneg` | 174 | `theorem klDivD_nonneg (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : 0 ≤ klDivD p q` | guarded (pure kernel) | reward ≥ 0 (full-support form) |
| `crossEntropy_eq_H_add_kl` | 186 | `theorem crossEntropy_eq_H_add_kl (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : crossEntropy p q = H p + klDivD p q` | guarded (pure kernel) | THE compression-progress identity: code length = irreducible floor + reducible waste |
| `gibbs_inequality` | 204 | `theorem gibbs_inequality (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : H p ≤ crossEntropy p q` | guarded (pure kernel) | no compressor beats the floor |
| `crossEntropy_self` | 210 | `theorem crossEntropy_self (p : FinDist α) (hp : ∀ i, 0 < p.prob i) : crossEntropy p p = H p` | guarded (no_sorry) | superseded by `crossEntropy_self'` |
| `klDivD_self` | 242 | `theorem klDivD_self (p : FinDist α) : klDivD p p = 0` | no sorry, no hypothesis | no update ⇒ zero KL reward |
| `klDivD_eq_zero_iff` | 258 | `theorem klDivD_eq_zero_iff (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : klDivD p q = 0 ↔ p = q` | guarded (pure kernel) | S6 "reward vanishes iff predictions stop improving" |
| `klDivD_pos` | 289 | `theorem klDivD_pos (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) (hne : p ≠ q) : 0 < klDivD p q` | guarded (no_sorry) | any genuine update is rewarded |
| `klDivD_eq_crossEntropy_sub_H` | 297 | `theorem klDivD_eq_crossEntropy_sub_H (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : klDivD p q = crossEntropy p q - H p` | no sorry | remaining compressible slack |
| `crossEntropy_self'` | 303 | `theorem crossEntropy_self' (p : FinDist α) : crossEntropy p p = H p` | no sorry, no hypothesis | perfect compressor's cost |
| `crossEntropy_eq_H_iff` | 309 | `theorem crossEntropy_eq_H_iff (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : crossEntropy p q = H p ↔ p = q` | guarded (no_sorry) | "additional compression progress is impossible" iff model = source (S3.13) |
| `gibbs_strict` | 319 | `theorem gibbs_strict (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) (hne : p ≠ q) : H p < crossEntropy p q` | guarded (pure kernel) | room for progress exists iff mismatch |
| `crossEntropy_isLeast` | 329 | `theorem crossEntropy_isLeast (p : FinDist α) (hp : ∀ i, 0 < p.prob i) : IsLeast ((crossEntropy p) '' {q : FinDist α \| ∀ i, 0 < q.prob i}) (H p)` | guarded (pure kernel) | total-progress budget is bounded below |
| `crossEntropy_dirac` | 343 | `theorem crossEntropy_dirac [DecidableEq α] (a : α) (q : FinDist α) : crossEntropy (dirac a) q = - Real.log (q.prob a)` | guarded (pure kernel), NO support hypothesis | bridge from expectation to the single observed symbol: `crossEntropy (dirac a) q = infoContent q a` |
| `klDivD_dirac` | 353 | `theorem klDivD_dirac [DecidableEq α] (a : α) (q : FinDist α) (hq : ∀ i, 0 < q.prob i) : klDivD (dirac a) q = - Real.log (q.prob a)` | guarded (no_sorry) | |
| `crossEntropy_isMinOn_iff_klDivD` | 366 | `theorem crossEntropy_isMinOn_iff_klDivD (t : FinDist α) {S : Set (FinDist α)} (hS : ∀ s ∈ S, ∀ i, 0 < s.prob i) {s₀ : FinDist α} (hs₀ : s₀ ∈ S) : IsMinOn (fun s => crossEntropy t s) S s₀ ↔ IsMinOn (fun s => klDivD t s) S s₀` | guarded (no_sorry) | best compressor in a restricted model class |
| `skewCoin` | 391 | `noncomputable def skewCoin : FinDist (Fin 2)` (masses 1/4, 3/4) | def | exact-arithmetic fixture |
| `crossEntropy_skew_flat` / `crossEntropy_flat_skew` | 399 / 412 | `crossEntropy skewCoin (uniformDist (Fin 2)) = Real.log 2` ; `crossEntropy (uniformDist (Fin 2)) skewCoin = 2 * Real.log 2 - Real.log 3 / 2` | no sorry | worked two-step learning example |
| `klDivD_skew_flat` / `klDivD_flat_skew` | 451 / 469 | `klDivD skewCoin (uniformDist (Fin 2)) = (3 / 4) * Real.log 3 - Real.log 2` ; `klDivD (uniformDist (Fin 2)) skewCoin = Real.log 2 - Real.log 3 / 2` | no sorry | a concrete, exactly computed "compression progress" number |
| `crossEntropy_asymm_witness`, `klDivD_asymm_witness`, `*_not_symmetric` | 433, 486, 445, 501 | strict inequalities between the two orders | guarded (pure kernel) | KL(post‖prior) ≠ KL(prior‖post): S4.3 direction matters |

### 1c. JointDistribution.lean

| Name | Line | Signature (copied) | Status | Use |
|---|---|---|---|---|
| `FinDist.fst` | 109 | `noncomputable def fst (d : FinDist (α × β)) : FinDist α` (prob `fun a => ∑ b, d.prob (a, b)`) | def | evidence / observation marginal |
| `FinDist.snd` | 116 | `noncomputable def snd (d : FinDist (α × β)) : FinDist β` | def | prior over hypotheses |
| `fst_prob`, `snd_prob` | 121, 124 | `@[simp] lemma fst_prob (d : FinDist (α × β)) (a : α) : d.fst.prob a = ∑ b, d.prob (a, b)` | rfl | |
| `FinDist.prob_le_fst` | 128 | `lemma prob_le_fst (d : FinDist (α × β)) (a : α) (b : β) : d.prob (a, b) ≤ d.fst.prob a` | no sorry | zero evidence ⇒ zero joint cell (used in the probe) |
| `FinDist.prob_le_snd` | 134 | `lemma prob_le_snd (d : FinDist (α × β)) (a : α) (b : β) : d.prob (a, b) ≤ d.snd.prob b` | no sorry | posterior ≪ prior automatically |
| `FinDist.prod` | 141 | `noncomputable def prod (p : FinDist α) (q : FinDist β) : FinDist (α × β)` | def | independent world (noise) |
| `prod_prob` | 149 | `@[simp] lemma prod_prob (p : FinDist α) (q : FinDist β) (x : α × β) : (p.prod q).prob x = p.prob x.1 * q.prob x.2` | rfl | |
| `FinDist.fst_prod`, `FinDist.snd_prod` | 153, 159 | `@[simp] theorem fst_prod (p : FinDist α) (q : FinDist β) : (p.prod q).fst = p` | guarded (no_sorry) | |
| `sum_prob_mul_fst` / `sum_prob_mul_snd` | 172 / 180 | `lemma sum_prob_mul_fst (d : FinDist (α × β)) (g : α → ℝ) : ∑ x : α × β, d.prob x * g x.1 = ∑ a, d.fst.prob a * g a` | no sorry | the bookkeeping lemma every conditional-expectation proof needs |
| `H_fst_eq_neg_sum`, `H_snd_eq_neg_sum`, `H_eq_neg_sum` | 188, 196, 204 | `lemma H_eq_neg_sum {γ : Type*} [Fintype γ] (d : FinDist γ) : H d = -∑ i, d.prob i * Real.log (d.prob i)` | no sorry | unfold `negMulLog` |
| `mutualInfo` | 215 | `noncomputable def mutualInfo (d : FinDist (α × β)) : ℝ := H d.fst + H d.snd - H d` | def | expected information gain |
| `klDivD_nonneg_of_absolutelyContinuous` | 224 | `theorem klDivD_nonneg_of_absolutelyContinuous (p q : FinDist α) (hac : ∀ i, q.prob i = 0 → p.prob i = 0) : 0 ≤ klDivD p q` | guarded (pure kernel) | THE Gibbs form for posterior-vs-prior (posteriors routinely have zeros) |
| `mutualInfo_eq_klDivD_prod` | 244 | `theorem mutualInfo_eq_klDivD_prod (d : FinDist (α × β)) : mutualInfo d = klDivD d (d.fst.prod d.snd)` | guarded (pure kernel), no hypothesis | start of expected-KL proof |
| `mutualInfo_nonneg` | 270 | `theorem mutualInfo_nonneg (d : FinDist (α × β)) : 0 ≤ mutualInfo d` | guarded (pure kernel), no hypothesis | expected curiosity reward ≥ 0 |
| `H_fst_le_H`, `H_snd_le_H` | 285, 294 | `theorem H_fst_le_H (d : FinDist (α × β)) : H d.fst ≤ H d` | guarded (pure kernel) | H(X\|Y) ≥ 0 in disguise |
| `mutualInfo_le_H_left` / `_right` | 304 / 311 | `theorem mutualInfo_le_H_left (d : FinDist (α × β)) : mutualInfo d ≤ H d.fst` ; `... ≤ H d.snd` | guarded (pure kernel) | reward ≤ prior uncertainty; reward ≤ observation entropy |
| `crossEntropy_prod_marginals` | 323 | `theorem crossEntropy_prod_marginals (d : FinDist (α × β)) : crossEntropy d (d.fst.prod d.snd) = H d.fst + H d.snd` | guarded (pure kernel), no hypothesis | S3.11-3.13 "sum of the lengths of the descriptions of the parts" |
| `H_prod` | 341 | `theorem H_prod (p : FinDist α) (q : FinDist β) : H (p.prod q) = H p + H q` | guarded (pure kernel) | unrelated parts: no saving |
| `mutualInfo_prod` | 360 | `theorem mutualInfo_prod (p : FinDist α) (q : FinDist β) : mutualInfo (p.prod q) = 0` | guarded (pure kernel) | noise: zero expected reward |

### 1d. SourceCoding.lean (bits; the bridge from "probabilities" to "code lengths in bits")

| Name | Line | Signature (copied) | Status | Use |
|---|---|---|---|---|
| `L` | 114 | `noncomputable def L (d : FinDist α) (ℓ : α → ℕ) : ℝ := ∑ i, d.prob i * (ℓ i : ℝ)` | def | expected length of an actual integer-length code |
| `kraftAdmissible` | 119 | `def kraftAdmissible (ℓ : α → ℕ) : Prop := (∑ i, (1 / 2 : ℝ) ^ (ℓ i)) ≤ 1` | def | "is a real compressor" predicate (lengths only) |
| `shannonCode` | 122 | `noncomputable def shannonCode (d : FinDist α) (i : α) : ℕ := ⌈- Real.logb 2 (d.prob i)⌉₊` | def | predictor ⇒ compressor |
| `Hb_eq_sum` | 125 | `theorem Hb_eq_sum (d : FinDist α) : Hb d = ∑ i, d.prob i * (- Real.logb 2 (d.prob i))` | no sorry | |
| `shannonCode_kraft_admissible` | 135 | `theorem shannonCode_kraft_admissible (p : FinDist α) (hp : ∀ i, 0 < p.prob i) : kraftAdmissible (shannonCode p)` | guarded (pure kernel) | |
| `shannon_length_ge` / `shannon_length_lt` | 156 / 166 | `Hb p ≤ L p (shannonCode p)` ; `(hp : ∀ i, 0 < p.prob i) : L p (shannonCode p) < Hb p + 1` | guarded (no_sorry) | |
| `source_coding_theorem` | 194 | `theorem source_coding_theorem (p : FinDist α) (hp : ∀ i, 0 < p.prob i) : ∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧ Hb p ≤ L p ℓ ∧ L p ℓ < Hb p + 1` | guarded (pure kernel) | |
| `entropy_le_expected_length` | 206 | `theorem entropy_le_expected_length (p : FinDist α) (ℓ : α → ℕ) (hadm : kraftAdmissible ℓ) : Hb p ≤ L p ℓ` | guarded (pure kernel), no support hypothesis | hard floor on ANY compressor ⇒ total progress is finite |
| `crossEntropyB` | 264 | `noncomputable def crossEntropyB (p q : FinDist α) : ℝ := crossEntropy p q / Real.log 2` | def | bits |
| `crossEntropyB_eq_sum` | 270 | `theorem crossEntropyB_eq_sum (p q : FinDist α) : crossEntropyB p q = ∑ i, p.prob i * (- Real.logb 2 (q.prob i))` | guarded (no_sorry) | |
| `mismatched_length_ge` / `_lt` | 281 / 294 | `crossEntropyB p q ≤ L p (shannonCode q)` ; `(hq : ∀ i, 0 < q.prob i) : L p (shannonCode q) < crossEntropyB p q + 1` | guarded (no_sorry) | |
| `crossEntropy_coding_theorem` | 331 | `theorem crossEntropy_coding_theorem (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : ∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧ crossEntropyB p q ≤ L p ℓ ∧ L p ℓ < crossEntropyB p q + 1` | guarded (pure kernel) | makes "B(D\|O,t) = bits under O's current compressor" a real code, within 1 bit |
| `klDivD_div_log_two` | 341 | `theorem klDivD_div_log_two (p q : FinDist α) (hq : ∀ i, 0 < q.prob i) : klDivD p q / Real.log 2 = crossEntropyB p q - Hb p` | guarded (no_sorry) | "number of bits saved" still on the table |
| `robotNew`, `robotOld`, `robot_crossEntropyB`, `robot_Hb`, `robot_wasted_bits` | 356, 367, 399, 414, 423 | `crossEntropyB robotNew robotOld = 21 / 8` ; `Hb robotNew = 7 / 4` ; `klDivD robotNew robotOld / Real.log 2 = 7 / 8` | guarded | ready-made exact worked example: a compressor update old→new saves exactly 7/8 bit per symbol |

### 1e. LossUniqueness.lean (tangential)

| Name | Line | Signature (copied) | Status | Use |
|---|---|---|---|---|
| `ChordMinAtTruth` | 132 | `def ChordMinAtTruth (F : ℝ → ℝ) : Prop := ∀ x y : ℝ, x ∈ Ioo (0:ℝ) 1 → y ∈ Ioo (0:ℝ) 1 → x + y < 1 → IsLocalMin (fun ε : ℝ => x * F (x + ε) + y * F (y - ε)) 0` | def | properness of a scoring rule |
| `loss_forced_to_neg_log` | 235 | `theorem loss_forced_to_neg_log (F F' : ℝ → ℝ) (hF : ∀ x ∈ Ioo (0:ℝ) 1, HasDerivAt F (F' x) x) (hmin : ChordMinAtTruth F) (hanti : StrictAntiOn F (Ioo (0:ℝ) 1)) : ∃ a d : ℝ, 0 < a ∧ ∀ x ∈ Ioo (0:ℝ) 1, F x = -a * Real.log x + d` | guarded (pure kernel) | justifies measuring the paper's "prediction error" (S4.1) in log-loss/bits rather than an arbitrary error |
| `negLog_chordMinAtTruth` | 268 | `theorem negLog_chordMinAtTruth (a d : ℝ) (ha : 0 ≤ a) (F : ℝ → ℝ) (hFeq : ∀ x ∈ Ioo (0:ℝ) 1, F x = -a * Real.log x + d) : ChordMinAtTruth F` | guarded (pure kernel) | converse |
| `expected_loss_eq_crossEntropy` | 327 | `theorem expected_loss_eq_crossEntropy {α : Type*} [Fintype α] (a d : ℝ) (p q : FinDist α) : ∑ i, p.prob i * (-a * Real.log (q.prob i) + d) = a * crossEntropy p q + d` | guarded (pure kernel) | expected log-loss is cross-entropy |

## 2. Lemma call-list for a Bayesian-surprise (S4.3) development

In the order a proof would call them (all in `PhysProof.InformationTheory`):

1. `FinDist.fst`, `FinDist.snd`, `fst_prob`, `snd_prob` — evidence and prior.
2. `FinDist.prob_le_fst` — zero-evidence rows are identically zero (lets the statement drop all support hypotheses).
3. `FinDist.prob_le_snd` — posterior ≪ prior, which is the `hac` of
4. `klDivD_nonneg_of_absolutelyContinuous` — per-observation surprise ≥ 0. (Do NOT use `klDivD_nonneg`: a prior with a zero would break its `hq`.)
5. `mutualInfo_eq_klDivD_prod` + `Fintype.sum_prod_type` + `div_div` + `field_simp` — expected surprise = `mutualInfo`.
6. `mutualInfo_nonneg`, `mutualInfo_le_H_left`, `mutualInfo_le_H_right`, `mutualInfo_prod` — corollaries (≥ 0; ≤ observation entropy; ≤ prior entropy; = 0 for an independent/noise world).
7. `klDivD_eq_zero_iff` / `klDivD_pos` / `klDivD_self` — "reward vanishes iff the update is trivial" (needs full-support prior for the iff; `klDivD_self` is unconditional).
8. `crossEntropy_eq_H_add_kl`, `klDivD_eq_crossEntropy_sub_H`, `crossEntropy_dirac` — to connect KL reward to code-length saving.
9. `klDivD_div_log_two`, `crossEntropyB`, `Hb` — convert to bits at the end.

## 3. Traps

T1. **`klDivD` is junk-valued off absolute continuity, and the junk has the WRONG SIGN.** Lean's `x / 0 = 0` and `Real.log 0 = 0`. Hand evaluation (uncompiled, but two-term arithmetic): `p = (1/2,1/2)`, `q = (0,1)` gives `klDivD p q = 0 + (1/2)·log(1/2) < 0`; `p = dirac 0`, `q = dirac 1` gives `klDivD p q = 0` with `p ≠ q` (true value is +∞). So `klDivD_nonneg` and `klDivD_eq_zero_iff` are FALSE without their hypotheses, not merely unproved. Any Schmidhuber theorem with a KL reward must carry `hq` (full support) or `hac` — and a posterior after a decisive observation typically has zeros, so KL(prior ‖ posterior) (the reverse direction) is generally junk. The paper's S4.3 direction, KL(posterior ‖ prior), is the safe one; state it that way.

T2. **`crossEntropy p q` understates when `q` has a zero where `p` does not** (`log 0 = 0` contributes cost 0 where the true cost is infinite). `crossEntropy_dirac` (CrossEntropyKL:343) has no support hypothesis and so "proves" that a symbol the model called impossible costs `-log 0 = 0` nats. A "surprise = code length" statement about an observed symbol needs `0 < q.prob a` as an explicit hypothesis to mean anything.

T3. **`shannonCode` at a zero-mass symbol has length `⌈-logb 2 0⌉₊ = 0`**; Kraft admissibility then can fail, which is why `shannonCode_kraft_admissible` needs `hp`. `shannon_length_ge` and `mismatched_length_ge` carry no support hypothesis and stay true only because zero-mass terms are weighted by `p i = 0` in the first and because of the T2 understatement in the second.

T4. **`kraftAdmissible` is a predicate on LENGTHS, not on codes.** No codeword, no prefix-freeness, no decoder exists in this subtree (SourceCoding:116-119 calls it "the `Fintype` specialization of `KraftInequalityHolds`"). "A compressor" here is a length function. Do not write "we construct a compressor"; write "a Kraft-admissible length assignment". The Kraft converse (admissible lengths ⇒ a prefix code exists) is not in these six files; whether it exists elsewhere in the tree was not checked.

T5. **Single-symbol only.** There is no sequence, no i.i.d. block, no process, no time index anywhere in the subtree. SourceCoding:259-261 says so itself: "The video's stronger sequence-level construction, arithmetic coding over whole messages, is Part 3 material — an in-house build-queue target, not claimed here." The paper is entirely about a growing history `h(≤t)`; this subsystem can only speak about one draw at a time, or a finite product built by hand with `FinDist.prod`.

T6. **`mutualInfo` is a definition, not a derived quantity.** Its "chain-rule" reading is a docstring ("Equivalent to `H_snd_le_H` (conditioning reduces entropy)", JointDistribution:302-303); no conditional entropy exists. A statement named `..._conditioning_reduces_entropy` built on it would promise more than the type says unless `condEntropy` is actually defined and tied to `mutualInfo`.

T7. **Mixed units.** `H`, `klDivD`, `mutualInfo` are nats; `Hb`, `crossEntropyB`, `L`, `shannonCode` are bits. `infoContent` is nats and there is no `infoContentB`. The paper's reward is "number of bits saved"; a theorem equating a nat-valued KL to a bit-valued code-length difference without `/ Real.log 2` would be off by the factor `log 2`.

T8. **Naming collisions for a new module.** `L` (SourceCoding:114) and `H` (ShannonEntropy:155) are top-level in `PhysProof.InformationTheory`; a Schmidhuber module opened in that namespace cannot reuse `L`/`H`/`I`-style single-letter names for beauty/interestingness, and `B`/`I` for "beauty"/"interestingness" would sit next to `H`/`L` and read as information-theoretic quantities.

T9. **Subjective vs objective.** Every theorem here that mentions a source `p` treats `p` as the TRUE distribution. The paper insists compressibility is observer-relative and never posits a true distribution of the history. Reading `crossEntropy p q` as "subjective beauty" silently imports an objective `p`. The honest reading: `q` is the observer, `p` is a modelling assumption about the environment, and the theorem is conditional on that assumption.

T10. **`AppraisalSurprisal.lean` already "re-clothes" this API** (`PhysProof/Foundations/Cognition/AppraisalSurprisal.lean:82-95`: `expected_appraisal_eq_entropy`, `appraisal_zero_at_certainty`, `appraisal_antitone`; its own dashboard `diffRationale` line 15 says "The Shannon clause is a re-clothing of proved theorems"). A Schmidhuber module that restates `H_dirac` as "dark rooms are boring" is the same move; it must be labelled as a restatement, and the new content has to be elsewhere (the derivative/progress structure, which this subsystem does not have). Likewise `ProofEconomy/ExpositionChannel.lean:192` `readingCost d a := crossEntropy d a` is a pure alias layer.

T11. **Not in this subsystem's files but adjacent:** the paper's "rejects Boltzmann/Shannon surprise" (S3.5). The Shannon surprisal `infoContent` IS the S4.1 reward (prediction error) that the paper says is inadequate. So the in-tree surprisal theorems formalize the thing the paper argues AGAINST; the paper's own quantity is a difference of two such terms (before/after a compressor update), for which nothing in-tree exists.

## 4. Gaps (and rough Lean cost)

G1. **Conditional distribution / posterior.** `FinDist.condSnd` (and symmetric `condFst`). Written in the probe: 8 lines. Bayes' rule `condSnd` of a joint built from prior × likelihood: not written; estimate 30-50 lines once a likelihood/kernel type exists.

G2. **Markov kernel / channel `α → FinDist β` and the joint it induces from a prior** (`FinDist.bindJoint p K : FinDist (α × β)` with prob `p a * (K a).prob b`). Not present. Estimate 30-40 lines incl. `fst`/`snd` simp lemmas. Needed to phrase "predictor" as conditional on the past.

G3. **Conditional entropy and the chain rule** `H d = H d.fst + condEntropy d`, hence `mutualInfo d = H d.snd - condEntropy d`. Not present. Estimate 50-80 lines (same `Fintype.sum_prod_type` bookkeeping as the probe; the zero-row case split is the only care point).

G4. **Expected KL(posterior ‖ prior) = mutual information.** Was absent; now exists as a compiled scoping file (section 6), about 25 lines of proof. Would need to be moved into a tracked module by a real session.

G5. **Sequences / prequential code length.** No `FinDist (Fin n → α)`, no product over time, no per-step predictor family, so the instrument_00 telescoping identity cannot yet be instantiated with `C s t` = an actual cross-entropy or cumulative log-loss. The minimal instantiation that needs NO new distribution theory: fix a finite data string `x : Fin n → α` and a predictor sequence `q : ℕ → FinDist α` (or `q s t : FinDist α`), define `C s t := ∑ i < t, infoContent (q s) (x i)` (static-model-at-step-s code of the first t symbols). Estimate 40-80 lines to define and feed to the telescoping identity; nonnegativity of individual rewards does NOT follow (a real update can lengthen the code of old data) and must not be claimed.

G6. **Data-processing inequality, convexity of KL, Pinsker, log-sum inequality, KL chain rule.** None present in the six files (not checked elsewhere in the tree). Log-sum is about 40 lines from `sub_le_mul_log_div`; DPI for a deterministic map needs `FinDist.map` (G7) plus log-sum, about 80-120 lines. Only needed if the paper's S3.14 "unsupervised learning as special case" or a "coarse-graining cannot create interestingness" statement is attempted.

G7. **Pushforward `FinDist.map (f : α → β)`.** Not present (needs `DecidableEq β` or fiber sums). About 25 lines.

G8. **Bits version of `mutualInfo` and of `infoContent`.** 3-6 lines each.

G9. **Kolmogorov side is a different subsystem.** Nothing in these six files touches `K`, programs, or computability. The paper's primary definitions are algorithmic (length of the compressed history under a computable compressor); the Shannon layer formalizes only the probabilistic-predictor special case (S4.1-4.3), not S1-S3 as stated.

## 5. SparseSubframe.lean

Namespace `PhysProof.InformationTheory.SparseSubframe`, over a real inner-product space `E`; defs `sparseCone` (150), `JSpace` (158), `jDist` (278), `distProfile` (346), `workspaceDelta` (352), `containmentDefect` (410); theorems on cone monotonicity, a pseudometric between workspaces, and a rank-one readout (`readout_blind_to_residual` 462, `small_component_carries_full_report` 490, `readout_blindspot` 531). Eight names carry both `assert_no_sorry` and `assert_pure_kernel` (lines 570-585). It formalizes the J-space appendix of a 2026 interpretability paper (module docstring lines 91-131). It does not use `FinDist` and has no probabilistic content. **No reuse identified for the Schmidhuber paper.** The only conceivable touchpoint is S3.1-3.2 ("symbols / self-model arise as compressor by-products") via "verbalizable workspace", and that would be an analogy, not a theorem; I do not recommend it.

## 6. Compiled scoping file (new, untracked)

`META/schmidhuber-scope-2026-10-04/probes/shannon_01_bayes_surprise.lean` — compiled with the prescribed `lake env lean` command, about 1.4 s wall, no `error` lines, `#print axioms` = `[propext, Classical.choice, Quot.sound]` for the three names printed (`expected_bayesSurprise_eq_mutualInfo`, `bayesSurprise_nonneg`, `expected_bayesSurprise_le_prior_entropy`). `expected_bayesSurprise_prod` compiled but its axioms were not printed (it is a two-rewrite corollary of pure-kernel lemmas).

```lean
noncomputable def FinDist.condSnd (d : FinDist (α × β)) (a : α)
    (h : 0 < d.fst.prob a) : FinDist β          -- prob b = d.prob (a, b) / d.fst.prob a

noncomputable def bayesSurprise (d : FinDist (α × β)) (a : α) : ℝ :=
  if h : 0 < d.fst.prob a then klDivD (d.condSnd a h) d.snd else 0

theorem expected_bayesSurprise_eq_mutualInfo (d : FinDist (α × β)) :
    ∑ a, d.fst.prob a * bayesSurprise d a = mutualInfo d

theorem bayesSurprise_nonneg (d : FinDist (α × β)) (a : α) : 0 ≤ bayesSurprise d a

theorem expected_bayesSurprise_prod (p : FinDist α) (q : FinDist β) :
    ∑ a, (p.prod q).fst.prob a * bayesSurprise (p.prod q) a = 0

theorem expected_bayesSurprise_le_prior_entropy (d : FinDist (α × β)) :
    ∑ a, d.fst.prob a * bayesSurprise d a ≤ H d.snd
```

Convention: `α` = observation, `β` = hypothesis; prior = `d.snd`; posterior = `condSnd`. No support hypothesis anywhere.

Honest reading of what this is: the standard identity "expected information gain = mutual information" (textbook; Lindley 1956 is the usual attribution — unfetched, from memory). It is NOT in Schmidhuber's paper as a displayed equation; the paper (S4.3) only says the reward is the KL divergence between the predictor's posterior and prior. The theorem compiles the S4.3 reward's expectation, under the modelling assumption that observations are actually drawn from the agent's own joint `d` (the Bayesian-coherent case). If the environment's true law differs from `d.fst`, the identity is about the agent's subjective expectation only (trap T9).

Degenerate-model check (per the project's "check the degenerate model" discipline): the `else 0` branch is not what makes the theorem true — on zero-evidence rows the right-hand side's terms vanish independently (`prob_le_fst`), and `expected_bayesSurprise_prod` plus `mutualInfo_nonneg` show the quantity is not identically zero in general only if some joint has `mutualInfo > 0`; no in-tree theorem exhibits a joint with strictly positive `mutualInfo` (the only worked value is `mutualInfo uniformPair = 0`, JointDistribution:373). A non-degeneracy witness (e.g. the perfectly correlated pair on `Fin 2 × Fin 2` with `mutualInfo = log 2`) is NOT written and should accompany any landing; estimate 20-30 lines.

## 7. Hooks (theorem ideas this subsystem enables; all "uncompiled" unless marked)

H1. **[COMPILED, section 6] S4.3 — expected Bayesian-surprise reward is mutual information; it is nonnegative per observation, zero for an observation-independent (noise) world, and capped by the prior entropy.** The cap `≤ H d.snd` is the single-step form of "the intrinsic reward vanishes as predictions become perfect": a learner with nothing left to learn (`H d.snd = 0`) has zero expected reward.

H2. **S3.5 two boring extremes, Bayesian-surprise form.** (a) Noise: `expected_bayesSurprise_prod` (compiled). (b) Dark room: if the observation marginal is a point mass then `mutualInfo d ≤ H d.fst = H (dirac a) = 0` via `mutualInfo_le_H_left` + `H_dirac`, so expected reward is 0. One `rw`+`linarith` once `d.fst = dirac a` is a hypothesis; estimate 10 lines. Together: expected KL reward is squeezed by `min (H d.fst) (H d.snd)` — it needs BOTH something unpredictable to observe AND something left to learn. That squeeze is a clean, non-vacuous formal content for "neither the dark room nor white noise is interesting", and both bounds are already pure-kernel theorems.
   Caveat to state with it: for noise, the per-symbol SHANNON surprise `H (uniformDist α) = log n` is maximal (`H_uniform_eq_log_card`) while the KL reward is 0. Exhibiting both numbers on the same joint is the formal version of the paper's S4.1-vs-S4.3 contrast and of "we reject the traditional notion of surprise". Estimate 30 lines for the paired witness.

H3. **S3.3-3.4 / S6 — one-step compression progress equals a KL difference.** For source `p` and compressor states `q₀, q₁` with full support: `crossEntropy p q₀ - crossEntropy p q₁ = klDivD p q₀ - klDivD p q₁` (two applications of `crossEntropy_eq_H_add_kl`; `H p` cancels). Corollaries: progress ≤ `klDivD p q₀` (remaining slack, by `klDivD_nonneg`); progress from `q₀` to the truth is exactly `klDivD p q₀`; once `q₀ = p` every further "update" has progress ≤ 0 (`gibbs_inequality`) — the S3.13 "once a joke is known ... additional compression progress is impossible" in expectation. Estimate 30-40 lines. Bits form via `klDivD_div_log_two`. Honest label: this is a three-line consequence of an existing identity; its value is as the definitional anchor (`compressionProgress p q₀ q₁`) that the telescoping instrument then sums.

H4. **S6 experiment "does reward vanish as predictions become perfect": finite total budget.** For any sequence of full-support compressor states `q 0, …, q n`, the telescoped total expected progress `∑ t<n (crossEntropy p (q t) - crossEntropy p (q (t+1))) = crossEntropy p (q 0) - crossEntropy p (q n) ≤ klDivD p (q 0)`. So lifetime expected curiosity reward on a stationary source is bounded by the initial divergence — the agent MUST eventually get bored of a fixed source. `Finset.sum_range_sub'` + H3; estimate 20 lines. This is the stationary-source specialization of instrument_00 (with `C s t` independent of `t`); it does not need G5.

H5. **S3.11-3.13 subadditivity ("description of the whole shorter than the sum of the descriptions of the parts") — the saving is exactly mutual information.** `crossEntropy_prod_marginals` says coding the pair with the parts-separately code costs `H d.fst + H d.snd`; the joint code costs `H d`; the saving is `mutualInfo d ≥ 0` (definitional unfold + `mutualInfo_nonneg`), and it is `0` iff ... the iff direction needs `klDivD_eq_zero_iff`, which requires full support of `d.fst.prod d.snd`; under that hypothesis: saving = 0 ↔ `d = d.fst.prod d.snd` (independent parts — "no joke"). Estimate 25 lines. This one is close to a restatement of `mutualInfo_eq_klDivD_prod`; label it a reading, not a new theorem, unless the iff is included.

H6. **S3.3 "beauty is bits under the observer's current compressor" as a real code.** `crossEntropy_coding_theorem` already gives: for observer `q`, a Kraft-admissible length assignment whose expected length on `p`-data is within 1 bit of `crossEntropyB p q`. A two-observer corollary — same data `p`, observers `q₁ ≠ q₂`, different expected lengths — is the S3.8-3.10 "observer as parameter" point; `robotNew`/`robotOld` give an exact witness (21/8 vs 7/4 bits) with no new arithmetic. Estimate 15 lines.

H7. **S4.2 vs S4.1 — improvement, not error.** Needs G5 (data string + predictor sequence). With it: on a string where the predictor does not change (`q (t+1) = q t`), every compression-progress reward is 0 by `sub_self`, regardless of how large the prediction error `infoContent (q t) (x t)` is. That is a definitional consequence — true, non-vacuous, but shallow; it should be stated with an explicit witness where error is maximal (uniform predictor) and progress is zero. Estimate 40-60 lines including G5 definitions.

H8. **S4.1 — why log-loss.** `loss_forced_to_neg_log` + `expected_loss_eq_crossEntropy`: among differentiable, strictly decreasing per-symbol losses that are minimized at the truth, only `-a log + d` qualifies, and its expectation is cross-entropy. This licenses identifying the paper's unspecified "prediction error" with code length. Citation-only hook; zero new Lean.

Not enabled by this subsystem (say so in the proposal): eq. (1) `I = dB/dt` as a derivative (no time, no continuity — the discrete difference in H3/H4 is the honest analogue); anything about `K`, shortest programs, or the non-computability remark in S1; the storage arithmetic of S2 (that is `norm_num` on reals/naturals, independent of FinDist); the RL optimality claims of S2/S2.1; S3.2 self-model/consciousness.

DONE
