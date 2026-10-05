# c13 SKEPTIC checkpoint (2026-10-04)

Target: /home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/probes/c13.lean (389 lines read in full).

## 1. Recompile (reproduced)
- `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c13.lean`: exit 0, 2.5 s wall, no error, no warning, no `sorry`.
- All 16 `#print axioms` lines read `[propext, Classical.choice, Quot.sound]`; byte-identical to the prober's `probes/c13.out` (diff shows only my timing line). Saved: `probes/c13_skeptic_recompile.out`.
- Prober claim "proved, pure kernel axioms" REPRODUCED.


# Second skeptic (2026-10-05), continuing

## 1'. Recompile re-verified
- probes/c13.lean: exit 0, 2.4 s, no error/warning; grep finds no `sorry`, `native_decide`, `axiom`. All 16 `#print axioms` = [propext, Classical.choice, Quot.sound]. Predecessor's section 1 CONFIRMED.
- Definitions checked against tree: `AlphabetizationClosure` Core.lean:173 = `∃ code, ∀ p, S.f.interp code (S.f.enc p) = S.f.f p`; `A1Rich` RichWitness.lean:215 = closure ∧ NonDegenerate (:208); `thermostatSystem` Rich.lean:239 (all-silent).

## 2. Vacuity
- Not vacuous. Both sides of `selfCodeProfits_iff` inhabited (humSystem, physproofRichSystem.base) and refuted (physproofSystem, thermostatSystem, empty state type) in the probe itself; all kernel-checked.

## 3. Definitional / thin analysis of `selfCodeProfits_iff` (no defect in truth; defect in content)
- Closure conjunct: `∀ ps, replay code ps = rawSelfHistory ps` is `List.map`-pointwise of the A1 body; (→) is `hrep [p]`, (←) is `List.map_congr_left`. This half IS A1 restated over lists. DEFINITIONAL.
- Saving conjunct: obsCost cancels on both sides (probe's own P3), so "saving" = `code.length + B < actCost ps`; histories are ARBITRARY state lists, so `List.replicate n p` at one non-silent state gives any B. Probe's own P1 proves `∀ B` is equivalent to one strict saving. So the saving clause is exactly "some state is non-silent" and nothing else. THIN.
- Net: the iff is "A1 ∧ ∃ p, f p ≠ []" re-spelt through a cost ledger that cannot fail once those two hold. The design note already says "A1 in costume plus one emitted symbol"; I confirm that is the whole content.

## 4. New kernel-checked findings (probes/c13_skeptic_checks.lean, exit 0, output probes/c13_skeptic_checks.out, all 5 prints pure kernel axioms)
- K1 `historywiseProfit_iff_pointwise`: `HistorywiseProfit S ↔ ∃ p code, S.f.interp code (S.f.enc p) = S.f.f p ∧ S.f.f p ≠ []`. The "history-wise" criterion collapses to a ONE-STATE fact; the `∀ N` and the cost ledger carry nothing. Consequently `historywiseProfit_independent_of_closure` is: (half 1) a SILENT system has A1 and no profit - the only way to have A1 without HP is silence or no states, since A1 ∧ non-silent ⇒ HP (probe's `selfCodeProfits_historywise`); (half 2) a decoder that hits one emission at one state need not hit all states with one code. True, but the word "independent" oversells: A1 ∧ non-silence ⇒ HP, so the two are comparable on every non-silent system. THIN.
- K2 `absorb_empty_code_profits`: for any S with a closing code and one non-silent state, the system with the same P, A, enc, f and decoder `fun _ x => S.f.interp code x` profits with the EMPTY word as self-symbol. The interpreter is uncosted, so `code.length` measures nothing; "profit" is not a compression statement. The hum (`humSystem`, code = []) is an instance of this, not an oddity. This is the main modelling defect: the paper's "efficiently encode the entire data history" (S3.2, paper text lines 152-154) is about total description length; here the model (interp) is free.
- K3 `blip_not_orbitProfits`, `blip_no_saving_on_orbit`, `blip_closure_nonsilent`: restrict histories to actual trajectories `orbit p n = [p, ev p, ev² p, ...]` (prober listed this as NOT CHECKED). `blipSystem` (state ℕ, evolution succ, emits [true] at 0, silent after; closing codes have length exactly 2) satisfies A1 ∧ non-silence, yet no closing code saves anything on any trajectory, and no code has unbounded saving. So the (←) half of `selfCodeProfits_iff` is FALSE under the trajectory reading of "self-history", and there P1 ("unbounded is free") also fails. The headline iff is true only because a "history" may revisit one state arbitrarily often regardless of `P.evolution` (which the probe never reads).

## 5. Other checks
- Nat subtraction: none (`+ B <`). Empty state type: handled by probe P2. One-point type: hum. Classical.choice enters only via `by_contra`/simp; no computability claim is made (nor is one justified: `interp` is an arbitrary function, "code" is not a program for any machine).
- Names: `selfCodeProfits_iff` accurate. `hum_profits_not_rich`, `stub_not_selfCodeProfits`, `a1Rich_selfCodeProfits`: accurate, one-liners after the iff. `historywiseProfit_independent_of_closure`: literally true as two existentials; "independent" misleading per K1. `selfCodeProfits_marker_silent`: tautology of construction (the marker is a free Bool field; already labelled so in merged.md:625).
- Strictness "A1Rich ⇒ criterion ⇒ A1, both strict": true; upper strictness via hum (constant output), lower strictness ONLY via silence/empty state.
- Strongest form: the probe's P1 already removes the unnecessary `∀ B`. K1 is the missing exact characterization of HP.
- Novelty: not checked beyond the above (not my role). Fidelity to S3.2: a fixed total-replay code with free decoder is one reading; paper gives no formal statement (text lines 149-158).

## 6. Verdict
- NOT refuted as mathematics: every statement in c13.lean is true as stated and kernel-checked.
- REFUTED as "genuine-theorem" content: headline iff is a definitional restatement of A1 plus a thin non-silence clause; cost ledger is inert (K2), HP is a pointwise fact (K1), and the iff's (←) fails for trajectory histories (K3).
- Repair options (K1, K3 kernel-checked; (c) uncompiled): (a) ship as a labelled bridge lemma "S3.2 uniform reading = A1 + non-silence", with K1/K2/K3 as the findings (the criterion is cheap, decoder uncosted, depends on revisiting states); (b) state HP via K1; (c) for real content, charge the decoder (two-part code against a fixed universal machine) and use trajectory histories - uncompiled, and no universal machine exists on `Alphabetizer`.

DONE
