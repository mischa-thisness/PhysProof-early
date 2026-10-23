# Measurable-map PVM on L²

This submission constructs actual real and four-component Borel PVMs on L² of an arbitrary measure. Projections multiply by indicators of measurable preimages. Strong countable additivity is proved by L² dominated convergence and finite disjoint sums. There is no finite-measure, sigma-finite, or nontriviality assumption.

The scalar spectral measure is the pushforward of the vector squared-norm density. Its integral transport and complex polarization identify the bounded Borel calculus with pointwise multiplication. In particular, `expOp_eq_phaseL2` identifies the actual spectral exponential with the positive phase multiplier. The construction assumes no generator tie, joint spectral measure, spectral condition, or free-field model axiom.

## Exact ownership and validation

Only the new `PhysProof/Analysis/UnboundedOperator/MeasurableMapPVMOnL2.lean` and this META directory are owned. Base: `17f197c73417a9710c358e8d4728b5e81f939bfa`. Branch: `codex/measurable-map-pvm-2026-10-22`. The fixed signed commit is supplied by the registry submission and handoff; `validation.json` binds the exact source, inputs, artifacts and receipts.

`bash scripts/lake-build.sh PhysProof.Analysis.UnboundedOperator.MeasurableMapPVMOnL2` passed build11 with 2,985 jobs, 17 strict pure-kernel guards, 893 unchanged inputs and no owned warnings. The printed exponential identity closure is exactly `propext`, `Classical.choice`, and `Quot.sound`. Four scoped scans reported zero findings across 27 detected theorem declarations. No axiom declarations or sorry/admit tokens were added.

Controls use an actual normalized interval packet in L² of infinite Lebesgue measure, a nonzero interval projection, a nonempty singleton with zero projection, and a nonzero two-frequency state moved by the spectral exponential. The real/four-component marginal equality is exact.

## Development and evidence limits

Failed builds are retained. Builds04,05,06 were interrupted only after verifying the compiler belonged to this worker; interruption capsules record that fact. The slow bundled-record elaboration was resolved by explicit measurable-preimage witnesses and a typed transport lemma. Temporary profiling was removed. The unsuccessful read-only debugger attachment is preserved; no permissions or host settings were changed. Final build11 is a fresh successful wrapper run of the complete frozen source.

No existing theorem or axiom signature was edited. This is mathematical support, not a newly counted retirement. Restricting the ambient PVM to realized Fock sectors, assembling the direct sum, tying it to the existing translation generators and adopting it in ScalarField are separate owned integration steps. No lifecycle, canonical report, publication or dashboard writes were performed.
