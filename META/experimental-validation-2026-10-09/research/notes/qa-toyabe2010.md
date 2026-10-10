---
id: qa-toyabe2010
title: "Information heat engine: converting information to energy by feedback control"
url: https://arxiv.org/abs/1009.5287
type: note
tags: [physics-validation-expansion]
---

Primary full paper at the shortest feedback delay 1.1 ms reports event probability p=.059, information I=.22 nats and mean ΔF−W=.062 kBT. Their ratio .062/.22 gives 28 percent conversion efficiency. Thus .28 is not extracted work in kBT units. The printed .062 has no numeric uncertainty in the inspected main text; graphical uncertainty must be digitized with provenance before a symmetric error is supplied. The operative prediction is ΔF−W≤kBT I with apparatus/feedback assumptions. The repo numerical ln2 enclosure alone does not derive that generalized inequality.

Repository bridge: `PhysProof.szilard_ceiling_matches_derived` in `PhysProof/Validation/InformationEngineTest.lean`. Real.log two-bounds only (ln 2 enclosure); the inequality is a premise; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: ⟨ΔF − W⟩ > kT·I

Evidence: value-verified; kind fit; uncertainty not_reported.

Inspected primary extraction: `research/temp/quantum-primary/1009.5287.txt` (source PDF stored alongside).
