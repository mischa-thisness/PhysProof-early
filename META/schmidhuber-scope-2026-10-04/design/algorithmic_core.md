# Design slate: lens `algorithmic_core` (Schmidhuber 2009 SICE scoping, 2026-10-04)

Role: DESIGNER. Read-only scoping pass; nothing outside META/schmidhuber-scope-2026-10-04/ is written.
Probes for this lens: META/schmidhuber-scope-2026-10-04/probes/design_algorithmic_core_*.lean
Status words used below: COMPILED (kernel-checked via `lake env lean`, axioms printed), ELABORATED (statement
typechecks, proof body is `sorry` in the probe), UNCOMPILED (never run through Lean).

## Checkpoint log (appended as findings arrive)

### F1 (COMPILED) Real uncomputability of K, bridged to the in-tree `kolmogorovComplexity`
- Probe: probes/design_algorithmic_core_01_K_uncomputable.lean (about 135 lines, compiles in under 1 s, exit 0, output saved as .out).
- `#print axioms` for `Kc_not_computable` and `kolmogorovComplexity_codeInterp_not_computable`: propext, Classical.choice, Quot.sound.
- Statements:
  - `Kc (x : ℕ) : ℕ := Nat.find (∃ e, x ∈ Nat.Partrec.Code.eval (ofNat Code e) 0)` (minimal program index, Mathlib `Code` machine on input 0)
  - `Kc_not_computable : ¬ Computable Kc`
  - `codeInterp : PhysProof.UniversalInterpreter` (Mathlib codes packaged as an in-tree interpreter; output coded by `dataOf n := List.replicate n 0`)
  - `kolmogorovComplexity_codeInterp (x : ℕ) : kolmogorovComplexity codeInterp (dataOf x) = Kc x`
  - `kolmogorovComplexity_codeInterp_not_computable : ¬ Computable (fun x : ℕ => kolmogorovComplexity codeInterp (dataOf x))`
- Route: Kleene recursion theorem `Nat.Partrec.Code.fixed_point₂` + pigeonhole (`Kc` is injective, so beyond any bound some datum
  has larger `Kc`). No bound on numeral size is needed, which is why this is ~10x shorter than the map's 300-600 line estimate
  (that estimate assumed a Berry argument through `Code.const`, whose encoding grows too fast for it).
- Mutant control: replacing `Finset.range (b + 2)` by `Finset.range (b + 1)` in the pigeonhole step makes the file fail
  (unsolved goal, sorryAx appears). So the clean exit is not vacuous.
- Honest scope: this is the textbook theorem (uncomputability of plain complexity), for the min-INDEX K of one concrete machine.
  It is a formalisation, not new mathematics. It does make in-tree `K_not_computable` (KolmogorovComplexity.lean:320, which has no
  computability notion in its type) supersedable by a statement that deserves the name.

### F2 (COMPILED) The time-bounded ideal observer: boredom is inevitable, its time is uncomputable, its permanence undecidable
- Probe: probes/design_algorithmic_core_02_boredom_time.lean (about 250 lines incl. the copied Part A; exit 0; .out saved).
- All seven printed names depend only on propext, Classical.choice, Quot.sound.
- Statements (all over `Kt t x` := least program index printing `x` within `t` steps of `evaln`, capped by the constant code):
  - `Kt_computable : Computable₂ Kt`
  - `Kt_antitone (x) : Antitone (fun t => Kt t x)`; `Kc_le_Kt`; `Kt_eventually_eq (x) : ∃ T, ∀ t, T ≤ t → Kt t x = Kc x`
  - `Kc_upperSemicomputable` (definition of UpperSemicomputable reused from the computability map's probe)
  - `interest t x := Kt t x - Kt (t+1) x`; `eventually_boring (x) : ∃ T, ∀ t, T ≤ t → interest t x = 0`
  - `total_interest (x n) : ∑ t < n, interest t x = Kt 0 x - Kt n x`
  - `no_computable_boredom_time : ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → Kt t x = Kt (B x) x`
  - `permanent_boredom_undecidable : ¬ ComputablePred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → Kt t p.2 = Kt p.1 p.2)`
  - `interest_nontrivial : ∃ n, 0 < ∑ t < n, interest t 1` (non-degeneracy: `succ` beats `comp succ zero` on the datum 1)
- This is the NON-toy version the computability map listed as a gap ("canonical time-bounded-K schedule ... not compiled").
  It is not the halting problem in costume: the reduction target is `Kc_not_computable`, and the family is the canonical
  resource-bounded K, not a one-bit descent.
- Honest scope: index units (not bits); the observer is the exhaustive-search compressor, not Schmidhuber's adaptive learner;
  the datum is a natural number printed on input 0. Standard results (upper semicomputability of K, no computable modulus);
  formalisation, not new mathematics.

### F3 (COMPILED) Bit units over the in-tree K; conservation law; procrastination theorem; curiosity budget ≤ n − K; counting
- Probe: probes/design_algorithmic_core_03_budget.lean (about 290 lines; exit 0; .out saved). All nine printed names: propext, Classical.choice, Quot.sound.
- New definitions (minimal): `bitLen p := Nat.log 2 (p + 1)`; `Klen U x := bitLen (kolmogorovComplexity U x)`;
  `CanSimulateBits U V k`; `hist x t := encodeBoolListAsBytes (seqPrefix x t)`; `TwoPartLearner` (V : ℕ → UniversalInterpreter, m : ℕ → ℕ);
  `codeLen`, `reward`, `Admissible` (lossless + rawFallback + modelCharged); `lazySchedule`.
- Bridge from in-tree: `CanSimulate.toBits : CanSimulate U V k → CanSimulateBits U V k`; `Klen_le_of_canSimulateBits`.
- Abstract accounting (C : ℕ → ℕ → ℤ):
  - `reward_add_onlineSaving_eq_hindsightGain`: Σ_t (C t (t+1) − C (t+1) (t+1)) + Σ_t ((C 0 (t+1) − C 0 t) − (C t (t+1) − C t t)) = C 0 n − C n n
  - `procrastination` / `procrastination_strict`: if learning never hurts online prediction, the schedule that defers all learning to the
    last step earns at least as much (strictly more if learning ever helped) cumulative reward.
  - `discount_reverses_procrastination`: with discount 1/4 on a 2-step history the eager learner earns more. So the theorem is about the
    UNDISCOUNTED total, and says so.
- Over in-tree interpreters:
  - `cumulative_progress_le_compressibility`: Σ_{t<n} reward ≤ n − Klen U (hist x n) + codeLen 0 0 + c for every admissible learner
  - `noise_progress_bounded`: if n ≤ Klen U (hist x n) + d then Σ ≤ codeLen 0 0 + c + d
  - `exists_incompressible (hU : U.IsUniversal) (n) : ∃ w, w.length = n ∧ n ≤ Klen U (encodeBoolListAsBytes w)` (an in-tree gap, now closed in scratch)
  - `ncard_compressible_le`: at most 2^(n−d) of the length-n histories have Klen + d < n
- Depth, said plainly: the accounting theorems are each a few lines over the telescoping identity; the K-level theorems are the identity plus
  two structural hypotheses plus `Klen_le_of_canSimulateBits`. The value is in the statements. Tightness and a non-vacuity witness for
  `Admissible` are NOT in this file (next probe).

### F4 (COMPILED) Model cost is load-bearing; tightness; mutant proved false
- Probe: probes/design_algorithmic_core_04_memorizer_tightness.lean (584 lines = the 290 lines of probe 03 copied + about 290 new; exit 0; .out saved).
  All eight printed names: propext, Classical.choice, Quot.sound.
- New bricks: `natToBits` / `bitsToNat` (explicit bijection ℕ ≃ binary strings, mutual inverses proved), `natToBits_length : (natToBits p).length = bitLen p`
  (this is what makes `bitLen` the honest "length of the p-th program"), `prefixInterp w₀`, `rawInterp`, `memoInterp x s`,
  `Klen_rawInterp (w) : Klen rawInterp (encodeBoolListAsBytes w) = w.length`, `Klen_memoInterp : Klen (memoInterp x s) (hist x (s + k)) = k`.
- Theorem pair of opposite sign (seed s2):
  - `memorizerOnePart_total (x) (n) : Σ_{t<n} reward = n`  (model not charged: one bit of "progress" per step on EVERY sequence)
  - `memorizerTwoPart_total (x) (n) : Σ_{t<n} reward = 0`  (model charged one bit per memorized bit)
  - `memorizerTwoPart_admissible (x) : Admissible rawInterp 0 x` (non-vacuity witness for the hypotheses of the budget theorem)
  - `memorizerOnePart_not_charged`: the uncharged memorizer violates `modelCharged` as soon as s > c
- Tightness (seed s1/s2 joined): `procrastinator_total : Σ_{t<n} reward = n − Klen U (hist x n)` exactly;
  `curiosity_budget_eq_compressibility`: upper bound for all learners meeting the three hypotheses (with codeLen 0 0 = 0, c = 0) AND a learner attaining it.
- Mutant control, PROVED false (not merely unprovable): `budget_fails_without_model_charge` — drop `modelCharged` and the bound is violated
  by the uncharged memorizer for every c and every sequence.
- `procrastinator_darkroom`: on any history the reference machine codes in ≤ k bits the procrastinator collects ≥ n − k.
  So "a dark room is boring" is a statement about a learner that learns on time, not about the data.
- NOT done: the second mutant (drop raw fallback: a learner that starts out WORSE than raw storage farms reward) is argued on paper only.
- NOT done: a concrete `IsUniversal` interpreter (needed only by `exists_incompressible` / `ncard_compressible_le`); see F5 if it lands.

### F5 (COMPILED) Observer relativity, joke budget, trajectory freedom, universal interpreter exists
- Probe: probes/design_algorithmic_core_05_observer_joke_self.lean (exit 0; .out saved). All eight printed names: propext, Classical.choice, Quot.sound.
- `any_finite_beauty_ranking_realizable (U) (hU : U.IsUniversal) (xs) (hnd : xs.Nodup) :
     ∃ V, V.IsUniversal ∧ CanSimulate V U xs.length ∧ ∀ i (hi : i < xs.length), kolmogorovComplexity V xs[i] = i`
- `beauty_order_not_determined_by_data`: two data, two universal observers (each simulating U at constant 2), opposite strict K-orders.
- `beauty_order_stable_beyond_sim_const`: with mutual bit-simulation constants a, b, a Klen gap > a + b for U is a strict gap for V.
- `any_codeLength_trajectory_realizable (U) (hU) (D) (ℓ : ℕ → ℕ) : ∃ V : ℕ → UniversalInterpreter, (∀ t, (V t).IsUniversal) ∧ ∀ t, kolmogorovComplexity (V t) D = ℓ t`
  (so eq. (1) has no content until the observer at t+1 is tied to the observer at t).
- `joke_budget`: #(strict-improvement steps on a fixed datum) + Klen U D ≤ m 0 + Klen (V 0) D + c, for a monotone charged learner.
- `clipped_progress_unbounded`: the positive part of progress (truncated ℕ subtraction, deliberately) sums to k over 2k steps of a
  forget/relearn oscillation. Prior art: Mittal and Gupta 2026 already note clipped progress farms forgetting/relearning.
- `exists_universal : ∃ U : UniversalInterpreter, U.IsUniversal` — the first in-tree-typed witness that `IsUniversal` is inhabited
  (non-constructive: countability of List UInt8). Removes the "hypothesis never instantiated" worry for every `hU` above.
- `selfModel_costs_constant` compiled, but it is the simulation hypothesis instantiated at the K-optimal program: CONDITIONAL in the
  project's sense. Do not ship as a theorem; superseded by F6.

### F6 (COMPILED) Unconditional post-processing bound on the real machine
- Probe: probes/design_algorithmic_core_06_selfmodel_real_machine.lean (exit 0; .out saved); propext, Classical.choice, Quot.sound.
- `Kc_computable_image_le (g : ℕ → ℕ) (hg : Computable g) : ∃ cg : Code, ∀ x, Kc (g x) ≤ 2 * (2 * Nat.pair (encode cg) (Kc x) + 1) + 4`
- Honest scope: the bound is one `Code.comp`; `Nat.pair` makes it quadratic in the index (a factor 2 in bits). That factor is a
  property of Mathlib's `encodeCode`, not of computation. The textbook additive form K(g x) ≤ K(x) + c_g needs a different
  (prefix/concatenative) numbering which the tree does not have.

### F7 (COMPILED) Late additions
- probe 01 now also proves `bitLen_Kc_not_computable : ¬ Computable (fun x => bitLen (Kc x))` (the LENGTH of the shortest program is
  uncomputable too; same recursion-theorem route, no primitive-recursive log needed). Vendored Mathlib has no Kolmogorov-complexity file
  (grep of .lake/packages/mathlib/Mathlib for "kolmogorov" returned nothing).
- probe 04: second mutant PROVED false, `budget_fails_without_rawFallback`: an honestly charged, lossless learner with empty initial code
  (the "brittle memorizer": any continuation costs j wasted bits) collects n*j bits on EVERY sequence. The reward pays for recovering
  from self-inflicted bad predictions. Also `progress_le_of_marginalBound` (general per-step slack ρ t in place of 1) and
  `ncard_curiosity_rich_le` (Admissible-quantified counting form).
- probe 07: horizon-n counting form `ncard_curiosityRich_le` plus the non-vacuity witness `curiosityRich_nonempty` (every history of
  length n ≥ 1 is curiosity-rich relative to SOME universal machine, the one that has it as a pet). The Admissible-quantified form in
  probe 04 has NO non-vacuity witness for a universal U (full `Admissible` asks raw fallback of the final decoder at all later times,
  which is not known for an abstract universal U); ship the horizon-n form.
- Final run of all seven probes: exit 0, zero `error`, zero `warning`, zero `sorry` tokens, every `#print axioms` = propext, Classical.choice, Quot.sound.
  Sizes: 01 = 198 lines, 02 = 256, 03 = 296, 04 = 687 (contains 03), 05 = 300, 06 = 88, 07 = 762 (contains 04). Unique new Lean: roughly 1400 lines (my estimate from file sizes minus copied preambles; not measured exactly).
- No tracked file was edited (git status outside META/schmidhuber-scope-2026-10-04/ unchanged from the session snapshot).
- Sibling probes exist with overlapping subject (design_adversary_02_memorizer.lean reaches the same 1-per-step / 0-per-step memorizer
  values with an independent self-contained codec; design_physics_bridge_03_fuel.lean treats saved bits as Bennett fuel). I read only their
  headers. Mine differ in being stated over the in-tree `kolmogorovComplexity` / `UniversalInterpreter`.

## The slate (10 candidates; all statements below are COMPILED unless a line says otherwise)

C1 `curiosity_budget_eq_compressibility` — S2 principle 3, S3.5 — genuine-theorem
   For a learner with honest two-part codes and raw fallback, Σ_{t<n} reward ≤ n − Klen U (hist x n) + codeLen 0 0 + c; the learner that
   stores raw until step n and then switches to U attains n − Klen U (hist x n) exactly. Two strengthening mutants proved false.
   Depth: telescoping + two structural hypotheses + `Klen_le_of_canSimulateBits`. Novelty: plausibly new packaging.
C2 `reward_add_onlineSaving_eq_hindsightGain` + `procrastination(_strict)` + `discount_reverses_procrastination` — S2 principle 4, S2.1 —
   genuine-theorem (elementary) + counter-model. Reward paid + online coding cost saved = C 0 n − C n n. Undiscounted cumulative curiosity
   reward is maximised by deferring all learning; discount 1/4 reverses it. Slow-learner corollary: not found in print per the prior-art digest.
C3 `memorizerOnePart_total` / `memorizerTwoPart_total` — S3.5, S4.2 — counter-model pair. Over real decoders and the in-tree K:
   n bits of "progress" on every sequence when the model is free, 0 when it is charged. Folklore (MDL); must not be framed as a defect of
   Schmidhuber's C_l = l(p), which charges the model.
C4 `Kc_not_computable` + `bitLen_Kc_not_computable` + `kolmogorovComplexity_codeInterp_not_computable` — S1 — genuine-theorem, textbook.
   First statement in the tree that deserves the name `K_not_computable`. Route: `Nat.Partrec.Code.fixed_point₂` + pigeonhole.
C5 `no_computable_boredom_time` + `permanent_boredom_undecidable` + `eventually_boring` + `Kc_upperSemicomputable` — S3.4, S3.6, S6 —
   genuine-theorem, textbook content in new packaging. Canonical time-bounded K, not a one-bit toy.
C6 `exists_incompressible` + `ncard_compressible_le` + `ncard_curiosityRich_le` + `curiosityRich_nonempty` — S3.5 — genuine-theorem (counting).
   White noise is boring as a statement about MOST histories; avoids MLRandom and EffectiveMLRandom entirely.
C7 `any_finite_beauty_ranking_realizable` + `any_codeLength_trajectory_realizable` + `beauty_order_stable_beyond_sim_const` — S3.3, S3.4, S3.8 —
   counter-model + one stability lemma. Folklore (the invariance constant), new packaging.
C8 `joke_budget` + `clipped_progress_unbounded` — S3.13 — genuine-theorem (thin: well-foundedness of ℕ plus the K floor) + counter-model.
   Prior art: Mittal and Gupta 2026 `cumCP_telescope` (fixed-evaluation telescoping already in Lean 4) and their remark on clipped progress.
C9 `Kc_computable_image_le` — S3.2 — genuine-theorem, textbook, non-additive (one `Code.comp`, quadratic in the index).
   The hypothesis-form version `selfModel_costs_constant` is CONDITIONAL and should not ship.
C10 bit-unit bridge: `natToBits` / `bitsToNat`, `natToBits_length`, `Klen`, `CanSimulate.toBits`, `Klen_rawInterp`, `exists_universal` —
   S2 principle 3 ("the number of saved bits") — genuine-theorem (infrastructure). Closes the in-tree gap "K is an index, not a length".

## Seeds: what happened to each
s1 kept and sharpened (C2: conservation law; "slow learner earns more" proved, with the discount caveat proved).
s2 kept (C3) and joined to s1 (C1); a SECOND load-bearing hypothesis found (raw fallback), with its own exploit.
s3 kept, labelled thin (C8). s4 replaced by a non-toy version (C4, C5). s8 kept and strengthened to arbitrary finite rankings (C7).
s9 folded into C7 (`any_codeLength_trajectory_realizable` gives every sign combination at once).
s10 not a candidate here: this lens defines reward := old − new (bits saved), i.e. B := −code length, the 2010 wording per the lit digest.
s11 NOT compiled in K form: plain-K subadditivity needs logarithmic terms (from memory, unfetched) and the tree has no prefix complexity or
    conditional K; only the "known joke" half is here (C8). Route the "whole shorter than the sum of the parts" half to the Shannon lens.
s15 kept only in the unconditional real-machine form (C9). s5, s6, s7, s12, s13, s14, s16 belong to other lenses; one link: the budget
    n − K of C1 is Bennett's fuel value of a tape in bits (Bennett 1982 as quoted in the prior-art digest).

## What must NOT be claimed from this lens
- That the budget theorem is deep. It is an accounting identity plus two hypotheses; its value is the statement, the tightness and the two refuted mutants.
- That C4/C5 are new mathematics. They are textbook; a Coq formalisation of K-uncomputability exists as far as I remember
  (Forster, Kunze, Lauermann, ITP 2022: FROM MEMORY, UNFETCHED). Whether a Lean one exists outside Mathlib was not checked.
- That "white noise is boring" holds for a given noise sequence. C6 is a counting statement about most histories; no randomness predicate is used.
- That the ideal learner (V t = U for all t) is covered by C1: raw fallback with constant exactly 1 is not known for an abstract universal U.
- That C7 says anything about human observers. It is a construction ("pet machines"), the standard objection to the invariance theorem.
- Anything additive about post-processing (K(g x) ≤ K(x) + c_g): Mathlib's code numbering gives a quadratic index bound only.

DONE
