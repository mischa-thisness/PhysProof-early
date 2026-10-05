# c13 FIDELITY / DUPLICATION / NOVELTY checkpoint (2026-10-04)

## 1. Fidelity: ADJACENT
Paper S3.2 (sicejl_48_21.txt lines 150-158, left column), verbatim:
"There is one thing that is involved in all actions and sensory inputs of the agent, namely, the agent itself.
To efficiently encode the entire data history, it will profit from creating some sort of internal 'symbol' or
code (e.g., a neural activity pattern) representing itself. Whenever this representation is actively used, say,
by activating the corresponding neurons through new incoming sensory inputs or otherwise, the agent could be
called 'self-aware' or 'conscious.'" Continuation (lines 159-160 + next page lines 113-116): "In the rest of
this paper we will not have to attach any particular mystic value to the notion of consciousness—in our view,
it is just a natural by-product of the agent's ongoing process of problem solving and world modeling through
data compression, and will not play a prominent role in the remainder of this paper."
- Paper claim: a heuristic, directional, efficiency claim (a compressor of the history WILL PROFIT from a self-symbol).
  No definition, no theorem, no iff.
- Formal statement: an iff between an in-house predicate (exact lossless replay of f via interp, uniform code,
  strict Nat saving) and in-house A1 + non-silence. The paper asserts neither direction of this iff; A1 is not in the paper.
- Gaps between sentence and statement: (a) "efficiently" -> exact replay, no approximate/lossy/learned code;
  (b) "entire data history" (actions AND sensory inputs) -> saving reads only f; obsCost cancels
  (prober's saving_blind_to_observation), so the "involved in all sensory inputs" half is not modelled;
  (c) the "symbol" in the paper is a sub-code inside a world-compressor; here the code IS the whole alphabetizer;
  (d) histories are arbitrary state lists, not trajectories; all profit is from repeated states (prober P4b);
  (e) second sentence ("actively used ... could be called conscious") is not compiled at all: there is no
  "active use" predicate; selfCodeProfits_marker_silent is a free-Bool exhibit, not a compile of that sentence.
- No fault in the paper is claimed by c13, so nothing to test charitably. Marker silence AGREES with the paper's own
  "no particular mystic value" disclaimer; it corrects nothing.
- Verdict: adjacent for selfCodeProfits_iff and the ladder; historywiseProfit_independent_of_closure and the
  A1/A1Rich ladder are about-the-project-not-in-the-paper (they locate an in-house predicate on an in-house ladder).

## 2. Duplicate in tree
Searches (git grep -i over PhysProof/): finite_replay_does_not_imply_closure | self.?symbol | selfCode | rawSelfHistory |
self-history | selfModel | replay ; executab|expressib in Foundations/Awareness ; Schmidhuber|compression progress.
- selfCodeProfits_iff, HistorywiseProfit, rawSelfHistory/replay/cost defs: NONE found in PhysProof/ (names occur only
  under META/schmidhuber-scope-2026-10-04/).
- selfCodeProfits_marker_silent: NEAR-DUPLICATE of PhysProof/Foundations/Awareness/Rich.lean:307
  isAwareRich_underdetermines. Same witnesses (physproofRichSystem with const true/false), same proof term, plus one
  extra conjunct rich_selfCodeProfits. (Core-grade sibling: Markers.lean:140 isAware_underdetermines.) Adds no content
  beyond rich_selfCodeProfits itself.
- Ladder strictness stub side: Rich.lean:281 declared_strictly_below_rich, RichWitness.lean stub_not_nonDegenerate
  / stub_fails_A1Rich already separate A1 from A1Rich; c13 inserts a middle rung, not a duplicate.
- Neighbours, not duplicates: AlphabetRelativity.lean:329 closure_not_determined_by_expressibility and :391
  isAware_not_determined_by_expressive_data (interpreter decides A1); FixedPoint.lean:107 ComputedByCode, :137
  HasKleeneFixedPoint (self-code via Kleene SRT; docstring explicitly distinguishes it from A1);
  Sun.lean:246-259 (CANDOR: closure Prop closes with selfCode := [] degenerate witness -- the same "A1 is cheap when
  silent" phenomenon that c13's non-silence conjunct names); Wheeler/Simulation.lean:152 SelfModel (structural carrier);
  GaiaSimulation.lean:263 selfModelCompression := 1 with permanent sorry a1_selfmodel_regress_unpriced_open (:820) --
  topical neighbour (cost of self-model), different statement; NOT checked whether c13 bears on that sorry (it should
  not be advertised as doing so).
- finite_replay_does_not_imply_closure exists only in the scope probes (probes/awareness_01_self_history.lean:148),
  not in tree; it overlaps the (HistorywiseProfit ∧ ¬closure) half of c13's independence theorem (same tableSystem).

## 3. Mathlib overlap
None for the statement (all predicates in-house). Proof uses List.map_congr_left, List.replicate, omega; nothing in
Mathlib states or trivialises the iff. Not searched exhaustively beyond the lemma names used by the probe.

## 4. Prior art
- The iff itself: elementary unfolding + counting; no literature item in lit/prior_art.md or lit/formal_framework.md
  addresses S3.2 (grep for self-model/conscious/self-symbol in lit/*.md: no S3.2 hits). formal_framework.md records that
  the long version (arXiv:0812.4360) proves no theorem at all.
- Conceptual neighbours, UNFETCHED, cited from memory only: Conant & Ashby 1970 "Every good regulator of a system must
  be a model of that system"; Kleene's second recursion theorem / quines (self-code; already in FixedPoint.lean).
  Not web-searched in this pass.
- Grade: NEW-PACKAGING (in-house definitions, elementary argument). Not plausibly-new mathematics: prober's
  selfCodeProfits_iff_single_saving shows "unbounded saving" == one saving, and the closure half is one unfolding.

## 5. Honest-count bucket / register
- selfCodeProfits_iff, a1Rich_selfCodeProfits, hum_profits_not_rich, stub_not_selfCodeProfits,
  historywiseProfit_independent_of_closure (+ prober additions): GENUINE (pure kernel axioms, hypotheses inhabited and
  refuted, no conditional form). Content is thin (near-definitional (→)); register: "characterization of an in-house
  compile; the criterion is cheap (the hum passes)".
- selfCodeProfits_marker_silent: genuine by scanner, but TAUTOLOGY OF CONSTRUCTION and a near-duplicate of
  Rich.lean:307. Recommend NOT landing it as a separate theorem; cite isAwareRich_underdetermines + rich_selfCodeProfits.
  Register verdict: definitionalReading / exhibit only.
- Not vacuous, not warrant-empty, not inhabitation-only, not axiom-discharged.

## 6. Numbers
The statement contains no empirical number. tableSystem/expSystem use `temperature := 295` (c13.lean:151, :290) as an
arbitrary positive filler in counter-models: not a Measurement, must not be presented as one. Nothing to verify.

## 7. Suggested verdict
KEEP as a side-structure file with retitle: "one compile of S3.2 (uniform, exact-replay) equals A1 + non-silence";
do NOT call it "the formalisation of S3.2" nor "a new proof from the paper" -- it is a new in-house packaging that the
paper's sentence motivates. DROP selfCodeProfits_marker_silent as a named theorem (duplicate of Rich.lean:307).
Headline should be the negative findings: criterion is cheap (hum), blind to observations, profit only from repeats.
DONE
