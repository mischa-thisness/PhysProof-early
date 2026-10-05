# c07 skeptic (resumed run, 2026-10-05)

Note: no predecessor notes existed at this path when this run started (file absent); nothing to re-verify.

## Recompile
- probes/c07.lean recompiled with the prescribed command: exit 0, ~3.4 s, no error/warning lines.
  grep for sorry / native_decide / axiom / admit in the file: none. All 18 `#print axioms` lines show
  exactly [propext, Classical.choice, Quot.sound].

## Not refuted. Findings
1. Vacuity: hypotheses satisfiable. `exists_evidence_pos` (c07.lean:100) gives a positive-evidence x for every
   mixture; `reward_ladder_strict_witness` (c07.lean:527) is a concrete instance with all three rungs strict.
   FinDist over an empty type is impossible (sum_one), so no empty-Fintype trap.
2. log 0 / KL convention: `klDivD` (CrossEntropyKL.lean:125) is the raw sum with Real.log(p/0)=0, so it
   under-reports a truly infinite KL. Checked not to bite here: posterior << prior and posterior <<
   twice-updated posterior both hold and are what the proof uses (c07.lean:129-131, 195-203).
3. Rungs are unequal in content. Kernel-checked in probes/c07_skeptic_local.lean (exit 0, standard axioms):
   - `sk_top_gap`: surprisal - predictionGain = -log xi'(x) by `unfold; ring`. The top rung is
     "log of a probability <= 0", one line from the definitions. DEFINITIONAL.
   - bottom rung 0 <= infoGain is Gibbs under absolute continuity (in-tree JointDistribution.lean:224). THIN.
   - middle rung + exact gap identity is the only real content (algebra over supports, zero cases handled).
4. `noise_separation` has an unnecessarily strong hypothesis (likelihood a constant distribution in theta).
   Kernel-checked strengthening `sk_noise_separation_local`: it suffices that (K theta).prob x = c for all
   theta in supp w, at this one x. Kernel-checked witness `sk_dependent_likelihood_zero_gain`: K 0 = (1/2,1/2,0),
   K 1 = (1/2,0,1/2), prior (1/2,1/2), x = 0: K depends on the hypothesis, yet infoGain = predictionGain = 0.
   So the informal "if the likelihood does not depend on the hypothesis" is sufficient, not the right condition;
   the true converse (infoGain = 0 iff K theta x constant on supp w) is UNCOMPILED (needs KL = 0 iff under
   absolute continuity; in-tree klDivD_eq_zero_iff at CrossEntropyKL.lean:258 demands full support of q).
5. Degenerate model: one hypothesis (Theta = Unit) gives 0 <= 0 <= 0 <= surprisal (`sk_one_hypothesis`,
   kernel-checked). Not thin overall because the strict witness shows the ladder separates elsewhere.
6. `expected_surprisal_eq_infoGain_add_noise` (c07.lean:310) is H(X) = I(X;Theta) + H(X|Theta): `mutualInfo`
   is DEFINED as H fst + H snd - H joint (JointDistribution.lean:215), so the theorem is the chain rule
   `H_mixJoint` plus `ring`. Textbook. Its NAME ("expected surprisal", "infoGain") is only earned by the two
   bridges (c07.lean:318, 388) and the literal form `expected_surprisal_eq_expected_infoGain_add_noise`
   (c07.lean:400); the headline to cite should be the literal form, not the entropy form.
7. Name traps: `infoGain_eq_surprisal_iff` (c07.lean:411) is about EXPECTED quantities (mutualInfo vs H), not the
   pointwise `infoGain`/`surprisal` defined in the file; "deterministic" appears only as H (K theta) = 0, and
   no lemma "H = 0 iff point mass" is used or cited (not checked whether one exists in-tree beyond H_dirac,
   ShannonEntropy.lean:244). Pointwise analogue exists one direction only (`ladder_collapses_of_deterministic`).
8. Hidden modelling hypothesis (not a Lean defect): every expectation is under the agent's OWN mixture
   (weights `evidence w K x`). No true environment appears; under a misspecified environment the
   decomposition as stated says nothing. `predictionGain` is the single-datum re-scoring of the SAME x,
   not the paper's whole-history compression progress (prober already flags this).
9. Circular / conditional form: none found; no structure fields carry conclusions; the proof argument h is
   a Prop so the dependence of infoGain on h is proof-irrelevant.
10. Novelty: by the design note (merged.md:415-417, unfetched by me) the middle rung and gap are Bellemare et
    al. 2016 and the rest textbook; value is the kernel-checked finite statement, not new mathematics.

## Verdict
sound; refuted = false. Mixed grades: one genuine identity (gap), a ladder whose outer rungs are trivial,
a textbook chain rule, a noise-separation lemma with a stronger-than-needed hypothesis (repair kernel-checked).
Unchecked: the iff converse of noise separation; equality characterisation of the middle rung; literature claims.
DONE
