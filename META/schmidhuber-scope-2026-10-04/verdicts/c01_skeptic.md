# c01 skeptic checkpoint (2026-10-04)

Target: META/schmidhuber-scope-2026-10-04/probes/c01.lean (273 lines + #print axioms). Role: refute.

## 1. Recompile (reproduced by me)
- `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c01.lean` -> EXIT 0, 1.9 s wall, no `error`/`warning` lines, stdout identical to probes/c01.out.
- All ten `#print axioms` lines read `[propext, Classical.choice, Quot.sound]`. No sorryAx. grep for `sorry|native_decide|axiom ` in c01.lean: 0 hits.
- `diff c01.lean c01_control_mutant.lean`: only lines 54 and 58 differ (range b+2 -> b+1). NOTE: this is a PROOF-STEP mutant (it makes a `by simp` goal `card < card` false), not a STATEMENT mutant. It shows the pigeonhole step is used; it is not a control on the statement. Statement-level controls are in section 3 below.
- In-tree anchor confirmed: PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:320-322 `K_not_computable : ¬ ∃ f : ℕ → ℕ, ∀ U x, kolmogorovComplexity U x = f x.length` has no `Computable`; docstring :313-316 says the full theorem "is NOT yet formalized and remains an open target".

## RESUMED RUN (second skeptic, 2026-10-05)

## 2. Re-verification of predecessor leads
- Recompiled probes/c01.lean myself: clean, ~3.6 s, ten `#print axioms` lines all `[propext, Classical.choice, Quot.sound]`; grep sorry|native_decide|^axiom|admit = 0 hits.
- Recompiled predecessor file probes/c01_skeptic_01.lean (c01 body verbatim + additions): EXIT 0, all 18 added theorems standard axioms only. So these are kernel-checked, not just leads:
  - `Kc_no_code` / `computable_iff_code`: `Computable` wrapper hides nothing (equivalent to "no Code computes it").
  - `computable_finder_exists`, `const_control`: positive controls (a non-minimal finder IS computable; wrapper not degenerate).
  - `tight_drop_*`: each of the 3 hypotheses of `no_computable_unbounded_lower_bound` is needed.
  - `K_codeInterp_off_image`, `K_codeInterp_collision`: in-tree K at codeInterp is junk 0 off the unary image ([1] and [] both get 0).
  - `general_interpreter_mutant_false`: "for every in-tree UniversalInterpreter K is uncomputable" is FALSE (idInterp); the structure (KolmogorovComplexity.lean:159-162) has no universality field.
  - `K_not_computable_of_simulates`: STRONGER true statement (any interpreter computably simulating Code, any injective coding); c01 bridge is the instance s = id.
  - `no_computable_finder_within_computable_slack`, `no_computable_finder_within_additive_bits`: factor-2 finder theorem is not the strongest; any computable slack / any additive k bits holds.

## 3. New checks (probes/c01_skeptic_02.lean, compiled; only error is the deliberate `#synth`)
- `bitLen_Kc_is_min` (kernel-checked): bitLen (Kc x) is the minimum bit length over ALL programs for x, so the name "length of the shortest program" is honest. `(List.range 8).map bitLen = [0,1,1,2,2,2,2,3]` by decide: matches length-lex binary strings.
- `Kc_recovers`: eval (ofNat Code (Kc x)) 0 = some x; injectivity comes from the machine, not rigged.
- `#synth Primcodable (List UInt8)` FAILS: the in-tree K cannot even be stated as `Computable` on byte strings without a new instance; the bridge headline is a statement about ℕ → ℕ through unary `dataOf`, and is by `of_eq` literally `Kc_not_computable` (bridge theorem = thin corollary).
- Mathlib grep for Kolmogorov complexity: only probability-theory "Kolmogorov" hits; no K-uncomputability upstream (file-name grep only; not an exhaustive search).

## 4. Attacks that did not land
- Vacuity: three headline theorems have no hypotheses. Not vacuous.
- Definitional: proofs need fixed_point₂ + pigeonhole; proof-step mutant fails. Not definitional.
- Circular/conditional: none.
- Type traps: no Nat subtraction in statements; Nat.log 2 (p+1) avoids log 0; Classical only in Nat.find decidability (the function is supposed to be noncomputable).

## 5. Objections that stand (none refutes)
- O1 (fidelity, strongest): `Code` on input 0 with index-as-program is an acceptable numbering, NOT shown additively optimal. encode (Code.const n) has bit length 0,3,9,21,44,91,184,370,742 for n=0..8 (doubling), so bitLen∘Kc may differ from textbook K by far more than O(1). Whether it does is NOT CHECKED. "Kolmogorov complexity" in docstrings should read "least-index complexity for the Code numbering"; uncomputability is still true and S6 generalises it.
- O2: one concrete machine; the general in-tree statement is false (S5). Must be presented as an instance, with S6 as the general form.
- O3: bridge covers only unary strings; K is 0 elsewhere. Thin.
- O4: `bitLen_Kc_not_computable` and `Kc_not_computable` are both corollaries of `no_computable_unbounded_lower_bound`; the file proves each three times by copy-paste. Editorial.
- O5: novelty. Textbook theorem (Kolmogorov/Chaitin). Coq prior art (Forster-Kunze-Lauermann ITP 2022) UNFETCHED. Value is in-tree: KolmogorovComplexity.lean:320 `K_not_computable` has no `Computable` and docstring :313-316 calls the real theorem open.

## 6. Verdict
NOT REFUTED. sound. Grades: Kc_not_computable content; bitLen_Kc_not_computable content; kolmogorovComplexity_codeInterp_not_computable thin (of_eq corollary, unary image only); no_computable_unbounded_lower_bound content (the real theorem); finder forms content but not strongest; Kc_injective/Kc_zero/Kc_one_pos supporting.
Repair recommended at landing: headline = `K_not_computable_of_simulates` + `no_computable_finder_within_additive_bits` (both kernel-checked in c01_skeptic_01.lean), rename away from unqualified "Kolmogorov complexity" unless optimality of the Code numbering is proved.
DONE
