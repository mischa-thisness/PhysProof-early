# Schmidhuber 2009, compression progress: scoping and landing evidence

Session 917 (Linux seat), 2026-10-04 to 2026-10-05. Question from the owner:
"how would you incorporate this paper into our project? what new proofs?",
then "automate, don't ask for permission".

Paper: J. Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty,
Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music,
Jokes", Journal of the Society of Instrument and Control Engineers (計測と制御)
48(1):21-32, 2009, doi:10.11499/sicejl.48.21 (record fetched from J-STAGE, see
`lit/citation_hygiene.md`).

## Outcome in one paragraph

Sixteen candidate theorems were stated against the tree, kernel-checked, and
attacked by a mathematical skeptic and a fidelity/novelty skeptic each, then read
by a completeness critic. No statement was found false, but most headline readings
did not survive: 3 sound, 5 sound-but-trivial, 8 mixed. The one family with real
content is uncomputability of least-index Kolmogorov complexity for Mathlib's
`Nat.Partrec.Code` numbering (textbook; new to this tree, not new to Lean). The
Bayesian layer is textbook (Lindley 1956; Bellemare et al. 2016) and serves as
infrastructure. Exactly one correction of the paper survives: the 2009 wording
makes beauty proportional to the bit count, which the author's 2010 version
repairs to "the negative number of bits". The paper's third thesis (curiosity as
a reinforcement learner maximising expected future progress) is formalised by no
candidate.

## Layout

| path | what |
|---|---|
| `design/merged.md` | the 16 merged candidates, claim register (40 rows, pre-correction), layout, gaps |
| `maps/` | ten subsystem maps of the tree read against the paper |
| `lit/*.md` | literature: formal framework of the longer versions, empirical tests since 2009, prior art, citation hygiene (each item marked FETCHED or UNFETCHED) |
| `probes/` | every kernel-checked scratch file (prober `cNN.lean`, skeptic `cNN_skeptic_*`, critic `critic_0N_*`), with `.out` compiler output |
| `verdicts/` | per-candidate probe, skeptic and fidelity reports; `critic.md` is the best single read; `main_recompile/`, `merged_recompile/` are the main session's own sweeps (before and after the s913 Mac merge) |
| `staging/` | the house-format modules as implemented, the first and second adversarial reviews, their diffs, and `gates/` (dry run of every static integrity gate on the merged tree) |
| `workflow_result_*.json` | raw structured returns of the orchestration runs |

Not committed: `lit/src_*.txt`, plain-text copies of third-party papers made
for reading (arXiv:0812.4360v2, the 2010 IEEE TAMD author preprint, the 1991
FKI report OCR, Storck et al. 1995). They are reproducible from the URLs in
`lit/formal_framework.md`.

## What landed (layer 1)

- `PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean`
- `PhysProof/Foundations/InformationTheory/BayesMixture.lean`
- `PhysProof/Foundations/InformationTheory/CompressionProgress.lean`
- `PhysProof/Foundations/ItFromBit/ShortGapDetector.lean`

## What landed (layer 2)

- `PhysProof/Foundations/InformationTheory/CuriosityRewards.lean`
- `PhysProof/Foundations/InformationTheory/PrequentialProgress.lean`
- `PhysProof/Foundations/InformationTheory/BayesLearnerProgress.lean`

All seven modules are sorry-free, pure-kernel (guarded per declaration), with 0
build warnings. None of their declarations was ever a `sorry`, so no `.sorry-db`
record and no public count changes. Each was implemented from the verified
probes and adversarially reviewed (layer 1 twice); `staging/` holds the
as-implemented copies, review logs and diffs. `staging/overlay_m6/` (a symlink
mirror of the build used to compile one staged module against another) and
`staging/PhysProof/` (copies identical to the landed files) are not committed.

Separately, commit 59f70646a repaired grafted citation records in four older
modules' REFERENCES blocks (AlgorithmicProbability, KolmogorovComplexity,
MartinLofRandomness, BornRuleFromBits), each identifier checked against Crossref.

## Not done

- The paper's third thesis, curiosity as a reinforcement learner maximising
  expected future compression progress, is formalised nowhere.
- No claim register (Metatheory/SchmidhuberCompiled.lean), no Validation module
  and no companion paper: `design/merged.md` section 3 holds a draft register and
  `verdicts/critic.md` its corrected verdicts.
- Candidates c02/c10 (curiosity budget, observer relativity), c13 (S3.2
  self-symbol vs A1), c14 (Mercury bits), c16 (self-measurement) were verified
  but not landed: graded sound-but-trivial, mixed or refuted as stated.

## Found on the way, not acted on (owner's call)

- `.references-db` record "Schmidhuber 2000" splices Juergen Schmidhuber's
  arXiv:quant-ph/0011122 with two Nuclear Physics B papers by Christof
  Schmidhuber; sibling records (Solomonoff 1964, Li-Vitanyi, Levin 1974,
  "Theorem 4.3.3") are grafted too, one reaching a published Papers/modules page.
  Already reported in the 2026-09 audit (U21__audit-007). Details:
  `lit/citation_hygiene.md`.
- The in-tree `mercury_perihelion_residual` Measurement may be a PPN-fitted
  relativistic term rather than a model-independent anomaly (Park et al. 2017
  primary unfetched). See `verdicts/c14_fidelity.md` and `verdicts/critic.md`.
- `K_not_computable` (KolmogorovComplexity.lean) still calls the
  `Computable`-typed statement "an open target"; it now exists in
  `KolmogorovUncomputable.lean` for one concrete numbering.
