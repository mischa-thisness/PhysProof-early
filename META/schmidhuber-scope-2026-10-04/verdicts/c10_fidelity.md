# c10 fidelity / duplication / novelty verdict (skeptic)

## Fidelity: ADJACENT (stability half: about-the-paper-not-in-it)
Paper sentences (sicejl_48_21.txt):
- S3.3, txt lines ~119-125: "we may identify the time-dependent, subjective beauty B(D | O, t) of a new observation D ... as being proportional to the number of bits required to encode D, given the observer's limited previous knowledge, embodied by the current state of its adaptive compressor."
- S3.8-3.10, txt lines 212-221: "But different subjective observers with different sensory apparati and compressor improvement algorithms will prefer different input sequences. Hence any objective theory of what is good art must take the subjective observer as a parameter".
- S3.3, txt lines 139-140: "[sub]jectively most beautiful is the one with the simplest (shortest) description, given the observer's current par[ticular method...]" -- VERIFIED present (split across column lines; tail of the sentence not re-read).
Reading: the paper's observer is a resource-limited ADAPTIVE compressor (e.g. a neural net); its reason for observer-dependence is different sensory apparatus and different improvement algorithms. c10 models an observer as a reference machine (in-tree UniversalInterpreter) and beauty as plain K on it. The paper never invokes the invariance theorem for beauty, and never asserts any band outside which the order is observer-free. So:
 - realizability theorems (ranking, not_determined, reversal witness): a neighbour that SUPPORTS the S3.8 sentence in a different formal model; not the paper's claim and not a correction of it.
 - stability lemmas (outside-band): a fact about the framework the paper never states.
 - No fault in the paper is established. The "eq. (1) has no content until observer(t+1) is tied to observer(t)" remark does not survive a charitable read as a fault: the paper ties them explicitly (one compressor being improved by a learning algorithm, S2 principle 2-3). It is a remark on the unconstrained formal model only.
 - Sign: paper literally says B "proportional to the number of bits"; candidate reads fewer bits = more beautiful, consistent with the paper's examples. Fine.

## Duplicate in tree: no duplicate statement; stability half is a 2-line corollary of in-tree lemmas
- PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:345 CanSimulate, :356 kolmogorov_simulate_le, :407 invariance_theorem (|K_U1 - K_U2| <= max c on co-producible x). order_observer_free_outside_band = kolmogorov_simulate_le twice + omega. Same mathematical content as :407, rephrased as an order statement.
- Same file :271-296 private auxInterp with K[0]=1, K[1]=0 (used for K_not_computable :313): the SAME toy trick as obsB (machine-chosen K values on [0],[1]). Not a reversal pair, but the technique is already in tree.
- K_eq_of_least: no in-tree equivalent found (grep Nat.find_eq_iff in PhysProof/: 0 hits); in-tree proofs at :275-289 do it by hand.
- No in-tree petInterp / arbitrary-ranking / trajectory construction found.
- Prose already in tree: PhysProof/Wheeler/InformationReduction.lean:78-81 (K well defined up to additive constant, cites invariance_theorem); MartinLofRandomness.lean:470.
Searches run (git grep -i over PhysProof/): invariance, CanSimulate, kolmogorov_simulate_le, pet machine, petInterp, not_determined, observer-depend, machine-depend, K_eq_of_least, Nat.find_eq_iff, "up to an additive", "choice of universal/machine", "reference machine", machine-relative, observer-relative.

## Mathlib overlap
No Kolmogorov complexity in Mathlib (grep -il kolmogorov over Mathlib/: only probability/topology "Kolmogorov" files). Nat.find_eq_iff makes K_eq_of_least a one-liner (as the probe does); Nat.log_mono_right (Mathlib/Data/Nat/Log.lean:256) carries bitLen_mono. Nothing gives the pet-machine or band theorems.

## Prior art: FOLKLORE (stability = TEXTBOOK); new packaging at most
- Stability beyond a+b: immediate corollary of the invariance theorem, Li & Vitanyi Thm 2.1.1 (cited in tree :109; book unfetched).
- Arbitrary finite ranking via a machine with hard-wired short programs: the standard "pet machine / K is only defined up to the machine" objection, folklore in AIT (discussed e.g. around Hutter's "natural universal Turing machine" problem and Mueller's "Stationary algorithmic probability"; both UNFETCHED, cited from memory, do not print without fetching). lit/*.md do not cover it (grep invarian|pet|machine in lit/prior_art.md, formal_framework.md: no relevant hit).
- Exact reverse constant canSimulate_petInterp_iff and the banded trajectory: small in-house lemmas, not found elsewhere, not checked against literature; too small to call plausibly-new.

## Honest-count bucket: GENUINE (with naming caveats)
- 18 #print axioms lines in probes/c10.out all [propext, Classical.choice, Quot.sound]; 0 sorry; no conclusion-as-hypothesis; hU inhabited (exists_universal); non-vacuity witnesses at index and bit level.
- Caveats that are honesty issues at landing, not bucket changes:
  1. "universal" = in-tree IsUniversal = surjective eval (MartinLofRandomness.lean:371), not Turing-universal. Informal "universal observer" overstates.
  2. any_codeLength_trajectory_realizable (unbanded) is near-trivial: one machine per t, no relation between V t and V (t+1). Land only the _banded form + trajectory_bounded_of_uniform_sim.
  3. Names "beauty_*" assert an interpretation nothing in the statements checks (plain K on a reference machine, not the paper's adaptive compressor). Docstring must say so.
  4. Ranking is in index units; bit-unit strict ranking does not follow (prober), so "shortest description in bits" ranking is NOT what is proved.
  5. Drop hx/hy (redundant per prober); headline the _strong forms.
- Register verdict: partialAnalogy for the S3.8 row (observer-as-parameter shown in a neighbouring model), NOT provenInHouse-of-the-paper's-claim, and not a correction.

## Numbers
No empirical number in the statement. Constants (sim const 1, K values 0/1/5/62, bitLen 62 = 5, CanSimulate ... 2 = list length) are internal exact counts, kernel-checked in c10.lean (bitLen 62 = Nat.log 2 63 = 5 re-derived by hand: 32 <= 63 < 64). Measurement discipline: not applicable.

## Bottom line
Worth landing as a small genuine counter-model section (about 250-570 LOC) supporting c02/c04/c05/c11, but it is NOT "a new proof compiled from the paper": it is the invariance theorem's constant made explicit (textbook/folklore), new packaging, adjacent fidelity. Do not headline it.
DONE
