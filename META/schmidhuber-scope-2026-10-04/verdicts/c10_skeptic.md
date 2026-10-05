# c10 skeptic checkpoint (2026-10-04)

Role: mathematical skeptic, candidate c10. Target file: META/schmidhuber-scope-2026-10-04/probes/c10.lean (570 lines).

## 1. Recompile (reproduced)
- Command: `timeout 300 lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c10.lean` -> exit 0, 2.3 s wall.
- Output saved: probes/c10_skeptic_recompile.out. All 18 `#print axioms` lines read [propext, Classical.choice, Quot.sound]. `grep -c sorry c10.lean` = 0.
- Prober status "proved" + axioms claim: REPRODUCED.
- In-tree defs read: UniversalInterpreter is a bare `eval : Nat -> Option (List UInt8)` (KolmogorovComplexity.lean:159-162), no computability field; kolmogorovComplexity = Nat.find or else 0 (:176-181); CanSimulate is index-additive (:345-347); IsUniversal is surjectivity of eval (MartinLofRandomness.lean:371-372).

# Second skeptic run (2026-10-05) — resumes the notes above

## 1'. Recompile (re-verified)
- probes/c10.lean: exit 0, 1.8 s; output probes/c10_skeptic_recompile2.out; 18 `#print axioms` lines, all [propext, Classical.choice, Quot.sound]; grep sorry / ^axiom / native_decide in c10.lean = 0 hits.
- In-tree paths (predecessor's path was wrong): PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:159-162 (UniversalInterpreter = bare eval), :176-181 (K = Nat.find, else 0), :345-347 (CanSimulate, index-additive), :356 (kolmogorov_simulate_le), :407 (invariance_theorem); PhysProof/Foundations/Probability/MartinLofRandomness.lean:371-372 (IsUniversal = surjectivity of eval).
- My file: probes/c10_skeptic_attacks.lean (c10.lean lines 1-550 copied + section S); exit 0, output probes/c10_skeptic_attacks.out; 7 new `#print axioms`, all within [propext, Classical.choice, Quot.sound]; no sorry.

## 2. No statement refuted. Every theorem in c10.lean is true as stated and non-vacuous (hU inhabited: exists_universal c10.lean:305; band witnesses :298, :546).

## 3. Defects found (all kernel-checked in c10_skeptic_attacks.lean)
F1 (unit / name). `any_finite_beauty_ranking_realizable` is in INDEX units. In the paper's unit (bits) its conclusion is NOT a strict ranking: `index_ranking_ties_in_bits` — ANY V with K_V xs[i] = i on a list of length >= 3 has Klen V xs[1] = Klen V xs[2] (bitLen 1 = bitLen 2 = 1). The name "beauty ranking" + headline bit-level stability lemma mix units.
   REPAIR (proved): `any_finite_bit_ranking_realizable`: xs.Nodup -> exists V, V.IsUniversal /\ CanSimulateBits V U xs.length /\ forall i, Klen V xs[i] = i. Witness powPet (pet i at index 2^i - 1, U shifted by 2^n - 1). This is the statement the name promises; overhead n BITS.
F2 (trajectory is Skolemisation). `trajectory_iff_pointwise`: the trajectory theorem is equivalent (by choice, D fixed) to "for every k there is a surjective V with K_V D = k". Time index, "family", "trajectory" add nothing. Grade thin. Only the prober's `_banded` + `trajectory_bounded_of_uniform_sim` carry a statement about time.
F3 (index-level band hypothesis is not the invariance-theorem hypothesis). `index_band_hypothesis_fails_for_prefix_pair`: there are surjective U, V with CanSimulateBits V U 1 (V reads one prefix bit, then runs U) and NOT CanSimulate V U c for every c. So `order_observer_free_outside_band` (and in-tree CanSimulate/invariance_theorem) covers only machines differing by an additive INDEX shift = o(1) bits; the standard c-bit-prefix simulation is excluded. "Band set by the simulation constants" is honest only for the bit-level lemma. The index-level lemma should be demoted to a supporting lemma, not carry the "outside band" name.
F4 (not the strongest, index level). `order_observer_free_at_band_edge`: with x, y producible in U1 and x != y, the NON-strict gap K1 x + c12 + c21 <= K1 y already gives K2 x < K2 y (K is injective on producible strings in index units). So the index band is closed-edge. Here hx, hy ARE load-bearing (x unproducible, y at index 0, c = 0 breaks it — by hand, not compiled). Bit level: strict gap is needed already at a = b = 0, U = V (ties in bitLen); sharpness of a + b for a, b > 0 not checked.
F5 (`_strong` forms cover junk). Dropping hx is true, but the only new instances are x unproducible, where K = 0 by the else-branch: `strong_form_junk_instance` proves Klen bitB [9] < Klen bitB [2] with [9] producible by neither machine (`bitB_nine_not_producible`). An unproducible string is ranked "most beautiful". Dropping hy is harmless (gap forces y producible). Recommendation: drop hy, KEEP hx (or state with Option / WithTop code length).
F6 ("universal"). IsUniversal = surjective eval; no computability anywhere (UniversalInterpreter is a bare function). The informal "universal observer" overstates; say "surjective interpreter". The constructions are finite patches of U, so they would preserve Turing-universality if the tree could express it — not expressible, not checked.
F7 (degenerate cases). xs = []: V = petInterp U [] = U extensionally, statement empty. xs = [x]: K_V x = 0. Ranking theorem without hU still gives a (non-surjective) V; hU is used only for V.IsUniversal. The reverse simulation constant is absent from the headline (prober's `_banded` has it): unbanded, the theorem does not say V is "close" to U.

## 4. Grades: see structured output. Circular / conditional form: none found. Definitional: ranking and trajectory witnesses are machines built to have the stated K (rigged-by-construction is the point of a counter-model; content is surjectivity + simulation constant, both small).

## 5. Not checked
- sharpness of a + b in the bit-level lemma for a, b > 0; necessity counter-models for F4's hx/hy (hand argument only);
- literature for the pet-machine objection (fidelity report marks its citations unfetched);
- whether c02's bitLen/Klen agree with this file's.

## 6. Verdict
Not refuted; sound but mostly thin folklore. Land (if at all) as: bit-level ranking (S3 repair) + bit-level stability with hx kept + reversal witness + banded trajectory; rename "universal" to "surjective"; do not headline.
DONE
