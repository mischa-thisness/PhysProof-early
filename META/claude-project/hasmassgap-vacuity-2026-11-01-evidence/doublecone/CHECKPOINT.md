# doublecone probe checkpoint
Fri Nov  6 09:10:20 PM MST 2026

## 2026-11-04 hand analysis before any code
- Claim to test: collar determined by two tip differences Q+ = p2+ - p1-, Q- = p2- - p1+.
- r_max^2 = (X-rho)^2 - C0^2 where W=(p1+ - p1- + p2+ - p2-)/2, rho=|W|, C=centre diff, C0,X in W frame.
- Attack family: tips +-a(5,3,0,0), Le2 +- a(5,-3,0,0), L = 10a + r0. Then collar <= r0, d^2 >= r0(4a+r0). ratio -> 0.
- Lower bound claim r_max >= sqrt(rho^2+d^2) - rho.

## numerics first pass (numeric/search.out, recheck)
- validate.py: formula r_max = sqrt(ab) never beaten by brute force over u; interior sampling never beats S x S; d2 alternating vs grid agree 4e-15.
- search with cheap alternating minimiser OVERESTIMATES d (local minima) at high rapidity; recheck with robust minimiser shows no violation of r/d >= sqrt(K^2+1)-K. Must rerun with robust objective.
- unconstrained inf looks like 0; rho/d<=K min approaches f(K) from above at large theta.

## compiled milestone 1: DCCollar.lean (geometry), no sorry, std axioms
no_uniform_collar_constant, doubleCone_no_collar, unit_radius_no_collar, exists_collar, no_collar_above, collar_lower_bound,
parallel_collar, translate_subset_causalComplement_iff, translation_data_eq_hull, fam_* controls. Olean DCCollar.olean in this dir.

## compiled milestone 2: DCCollar.lean adds OpenDoubleCone no-go, mem_centred_doubleCone, collarMax_sq_eq_tips. L3_Rate.olean, L3FramesCopy.olean built here (copies; frames namespace renamed Lens3F).

## compiled milestone 3: DCFreeNet.lean (free_doubleCone_bound, free_doubleCone_prefactor, parallel_gap_iff, hullBounded_gap_iff, ratio_gap, ratio_gap_of_lt, ratio_gap_rate_cap, doubleCone_gap_rate_cap, class_rate_cap, doubleConeGap_of_hasMassGap, premise-fires checks)

## compiled milestone 4: ratio_bound_sharp, causalCompletion_doubleCone_subset, doubleCone_no_collar_fixed_axes, doubleConeGap_of_hasCausallyCompleteMassGap

## numerics final-ish: numeric/search2.out (robust), numeric/hp_check.out (60-digit decimal). No violation of f(K) bound; T5 closed form d^2 = tanh^2(theta/2)(L^2-A^2) matches to 1e-40; ratio 1 in T6 (parallel), T7 (in-plane centre difference).

## compiled milestone 5: collarMax_fam, fam_ratio, fam_not_parallel, classGap_of_collarGap. All 25+19 axiom prints standard. numeric/family_check.out independent check of Lean family.

## final state
Files: DCCollar.lean, DCFreeNet.lean (imports L3_Rate, L3FramesCopy copies). collar.out, freenet.out hold the axiom prints. numeric/: dc_core.py validate.py search.py(cheap, superseded) search2.py recheck.py de_run.py hp_check.py family_check.py hessian.py and .out files.
Answer: no universal c. r_max^2 = P - sqrt(P^2 - Q+^2 Q-^2). inf over rho <= K d is sqrt(K^2+1)-K. inf overall 0.
