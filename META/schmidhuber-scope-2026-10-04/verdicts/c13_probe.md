# c13 probe (selfCodeProfits_iff ladder) — checkpoint, 2026-10-04

File: probes/c13.lean ; compiler output: probes/c13.out
Compile: `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false`, exit 0, no error, no warning, no sorry, ~3 s. 3 compile iterations.

1. STATEMENT ELABORATES exactly as sketched, against unchanged Core.lean:173 `AlphabetizationClosure`, RichWitness.lean:215 `A1Rich`, :223 `not_nonDegenerate_of_constant_f`. No statement change.
2. BASE re-proved (carried from design_compiled_paper_01_awareness_bridge.lean, namespace renamed to SchmidhuberScope.C13): selfCodeProfits_iff, a1Rich_selfCodeProfits, selfCodeProfits_closure, stub_not_selfCodeProfits, thermostat_not_selfCodeProfits, rich_selfCodeProfits, hum_profits_not_rich, historywiseProfit_independent_of_closure, selfCodeProfits_historywise, selfCodeProfits_marker_silent, mutant_drop_nonsilence_false, mutant_rich_grade_false.
3. COUNTEREXAMPLE SEARCH (degenerate cases), all kernel-checked, none refutes the iff:
   - empty state type: `empty_state_closure_not_profits` — A1 holds vacuously, criterion fails; both sides of the iff false. Consistent.
   - silent system (stub, thermostat): criterion false. Consistent.
   - Nat truncation: none (costs use `+ B` and `<`).
4. PROBER FINDINGS (new theorems, pure kernel):
   - P1 `selfCodeProfits_iff_single_saving`: the "unbounded saving" clause (∀ B) is FREE — equivalent to saving on a single history. The informal "with unbounded saving" adds no strength.
   - P3 `saving_blind_to_observation`: the saving is exactly actCost − code.length; `enc` cost cancels. The criterion never reads the observation stream's size.
   - P4a `historywiseProfitNodup_independent_of_closure`: the independence result survives when histories may not repeat a state. The slate's lookup-table counter-model saves only by repeating state 0 (on distinct states 0..k-1 a k-entry table breaks even, no strict saving — argued, not kernel-checked); new counter-model `expSystem` (code of length k covers states < 2^k) repairs that.
   - P4b `hum_not_historywiseProfitNodup`: on duplicate-free histories uniform ⇒ history-wise FAILS (hum has one state). So `selfCodeProfits_historywise` and the (←) half of `selfCodeProfits_iff` both lean on REPEATING a state (List.replicate) — histories are arbitrary state lists, not orbits and not duplicate-free.
5. AXIOMS: all 16 `#print axioms` lines read [propext, Classical.choice, Quot.sound]. Nothing else.
6. NOT CHECKED: orbit-restricted histories (P.evolution); any approximate/lossy compression reading; whether a Nodup-uniform criterion has a clean characterization (conjecture, uncompiled: A1 ∧ infinitely-many-or-enough non-silent states relative to code length).

Status: proved.
DONE
