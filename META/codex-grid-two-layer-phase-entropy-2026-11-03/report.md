# An orthogonal phase partner with the same entropy everywhere

The actual four-by-four two-layer output and its normalized orthogonal phase
partner have identical von Neumann entropy for every region. Across the left
half (columns 0 and 1), both entropies are `8 * Real.log 2`. This is a concrete
control showing that infidelity one can coexist with zero entropy difference.

The new source is `PhysProof/Targets/GridTwoLayerPhaseEntropy.lean`, SHA-256
`3acf850f4bf9d51ead0b27d9335b9159c700f6f6c8e9201d300ecba587e26c9b`.

## Mechanism and exact scope

`twoLayerPhaseGate` is an actual unitary diagonal gate supported at the singleton
`{(0,0)}`. Its diagonal entries are ±1. `twoLayerPhaseGate_apply` proves its
amplitude action on every input vector. `twoLayerPhaseGate_prepares` identifies
the result on `twoLayerOutput` with the previously constructed
`twoLayerPhasePartner`, including its actual phase.

For each region, the singleton lies inside it or outside it. The existing
`LocalGate` entropy cost is therefore zero. Its genuine entropy-change bound,
using the actual output normalization, proves `twoLayerPhasePartner_entropy`.
`twoLayerPhasePartner_cut_entropy` combines that equality with the already
proved output entropy. No entropy equality is taken as a premise.

There are four public theorems and one public definition, with five matching
transitive `assert_pure_kernel` guards. Three explicit axiom reports contain
only `propext`, `Classical.choice`, and `Quot.sound`. The two private helpers
construct the diagonal sign and prove its unitarity; their dependencies are
covered transitively by the gate guard.

The inline controls instantiate both normalized orthogonal actual states with
entropy `8 * Real.log 2`, infidelity one and zero entropy difference for every
region, and the positive and negative gate actions on constant basis inputs.

Entropy equality does not assert equality of arbitrary reduced density
matrices: an inside unitary may conjugate a reduction. This is not an entropy
gap theorem, a local positive-gapped ground-state counterexample, or a general
area law. It makes no claim that continuity upper bounds turn infidelity lower
bounds into entropy differences.

## Ownership and inputs

The task, branch and evidence directory are
`codex-grid-two-layer-phase-entropy-2026-11-03` (branch prefix `codex/`).
The fresh fetched `origin/main` base is
`2f1985effb244c5ec9ae427a07fd288c6e9fda8e`, the s1047 main revision identified by
the parent. All needed predecessors were already present at that base; this
package modifies no dependency or root import.

The parent observed the seats and acquired the exact source/META claim before
work. The parent handles worker mailbox coordination and registry submission;
the named Gemini integrator owns canonical integration and publication. This
worker did not access seat mail, mutate the registry, run lifecycle or deployment
commands, or write canonical source.

`imports-and-reading.json` records the routed twelve manuals and their hashes.
They are byte-identical to manuals fully read earlier in this continuous worker
session. The current combined reread output was truncated and is not represented
as a new full reading. Existing declarations and attempt history were searched;
no existing phase-partner entropy result was found.

`cache-receipt.json` records the private cache and distinct sampled inode from
the completed fidelity cache. Setup was performed by the parent. This is a
seeded incremental environment, not a clean dependency rebuild.

## Validation and attempt boundaries

Both actual wrapper commands used:

```sh
env -u PHYSPROOF_SESSION_ID PHYSPROOF_AGENT=codex \
  PHYSPROOF_INVESTIGATION_ID=codex-grid-two-layer-phase-entropy-2026-11-03 \
  PHYSPROOF_COORDINATION_ROLE=worker LAKE_NO_EMIT=1 \
  bash scripts/lake-build.sh PhysProof.Targets.GridTwoLayerPhaseEntropy
```

The retained `run-attempt.py` executes the same command with those explicit
environment values and the session removed, captures stdout and stderr as exact
raw bytes, and writes the actual subprocess exit status. No budget, diagnostic,
trust, linter or guard override was used.

| Attempt | Actual exit | Jobs | Own leaf | Result |
| --- | --- | --- | --- | --- |
| 1 | 0 | 18,354 | 13s | All proofs and controls passed; five unused-simp warnings. |
| 2 | 0 | 18,354 | 3.0s | Final source passed with zero own warnings or errors. |

The only source changes after attempt 1 remove unused simp arguments and clarify
“left-column cut” as “left-half cut”. All public statements and controls remain
unchanged. There were no failed compiler attempts in this package.

Final raw log SHA-256:
`90a018eb0a7869e272bfd79f41e551d9d755c5797f3d1211d3ddc08b12feb664`.
The source snapshots, exit sidecars and attempt JSON files retain both boundaries.
Full logs are stored losslessly as `.log.gz`; the manifest records both the
original and stored hashes and roundtrip checks. `build-final-target.log` is a
readable target-only excerpt, not a replacement for the full raw output.
Dependency replay output contains inherited warnings and historical cache paths;
it is retained without being attributed to this leaf.

Parent and peer review receipts are in `reviews.json`. They establish independent
source review plus observation of this author's targeted build. This package
claims neither an independent clean or external kernel replay nor canonical
integration or publication. Those later stages remain separate.

## Signed source and handoff

Source commit: `91b2ea1753e8c55d93f70c8fe1143c1bfb363307` (Git signature status `G`). Normal hooks and signing
passed. The sorry-catalogue guard warned that its fresh scan would change the
unstaged catalogue; it explicitly left the working catalogue unchanged. This
worker did not regenerate canonical reports or bypass the hook. The following
evidence-only commit retains the exact reviewed source bytes.

The remaining parent action is fixed-tip verification and registry submission.
Canonical integration, any full-root validation, and publication of this new
leaf belong to the named Gemini integrator and are not established here.
