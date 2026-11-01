# Haag–Kastler specification correction: source review

Codex reviewed exact final source `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`
against original source `4f5c5ada31397ffb2759011d7d7f790deed67be8` and mathematical
correction `a7b6eda4ee82568936877b68f6275f2bf624a10e`. This review finds no source-level
blocker to a separately recorded acceptance run. It approves no unrun compiled
artifact, build, kernel replay, final review attestation, or release.

## Resolved findings and exact scope

**P1 — preserve the original statement.** The complete `HKTheory.hasMassGap`
definition and the statement/proof of
`FreeScalarUniformCovarianceTransfer.hasMassGap_of_bounded_estimate` are unchanged
from the original source. The extraction hashes and retained texts in
[source-evidence.json](source-evidence.json) establish this after removing only
trailing ASCII whitespace at extraction boundaries; preceding docstrings are not
part of that comparison. Both full final files match the correction commit.

The new `HKTheory.hasCausallyCompleteMassGap` is separately named. Requiring a
distance bound over larger causal completions is a stronger premise and therefore
a weaker clustering property. The one-way bridge from the old predicate is correct.
`causalCompletion_separation_iff_of_causallyComplete` identifies the separation
premises on causally complete regions; the application theorem recovers the same
bound there. Neither theorem asserts global equivalence of the two predicates.

**P2 — qualify the mathematical interpretation.** The source now distinguishes the
timelike envelope from the double causal complement and explicitly retains the
unproved fixed-norm `TubeVacuumApproximation` premise. The Fredenhagen paragraph
states spectral containment and the forward clustering result, with the unique
vacuum and time-commutation qualifications, rather than claiming a spectral converse
or equality. `HKTheory.spectralCondition` remains the documented time-invariance
placeholder; this correction does not supply Hamiltonian/PVM infrastructure.

The exact open/closed Rindler-complement identities and completion fixed points are
coherent. Shifted nonempty opposite wedges give a Lorentz separation lower bound
`(2*a)^2`. For `a > 0`, the concrete double cones at spatial centers
`+(a+4)` and `-(a+4)`, with time vertices at `-1` and `1`, are nonempty and have
separated completions by monotonicity and their containing wedges. They are bounded
from these concrete defining inequalities, although the control theorem does not
itself return a `Bornology.IsBounded` field. This is a geometric nonvacuity control,
not an actual nonzero covariance witness or an unconditional mass-gap theorem.

The new conditional bounded-to-arbitrary-region transfer uses completion
monotonicity in the correct direction. Its two factor-four approximation bounds
yield factor sixteen, preserving the rate and distance. Both the original
`BoundedCovarianceEstimate` and the new
`CausallyCompleteBoundedCovarianceEstimate` remain unproved hypotheses. No claim
that the original finite-tube obstacle has been solved follows from this transfer.

The diff adds 33 `assert_no_sorry` and four `assert_pure_kernel` guards, and no
literal added `sorry`, custom `axiom`, `unsafe`, or `native_decide` lines. These are
source observations: successful guard execution and exact reachable axiom sets
require separately bound compiled evidence.

## Two nonblocking prose annotations

1. `HaagKastler.lean:283` mis-titles arXiv:2303.16380. The correct title is
   [The Timelike Tube Theorem in Curved Spacetime](https://arxiv.org/abs/2303.16380).
   Its introduction states the timelike-envelope result, which supports the revised
   distinction rather than arbitrary equality with double causal complements.
2. `HaagKastler.lean:838–840` says the completed predicate “avoids” the finite-tube
   separation growth. The two cited finite-tube modules retain the endpoint-diamond
   and conditional covariance results, but no actual tube-completion containment or
   separation theorem. Qualify this as motivation until that bridge is retained.
   The parent has been asked to relay this qualification through the seat mailbox;
   this subagent has not sent seat mail or changed source. The sentence does not
   invalidate the new conditional theorem.

For the spectral statement, the [author-retained Fredenhagen paper](https://www.researchgate.net/publication/38329633_A_remark_on_the_cluster_theorem)
assumes a gapped self-adjoint Hamiltonian and derives clustering. It is not evidence
for the unsupported reverse equivalence that the correction now omits.

## Selected-certification boundary

The 18-root manifest and contracts are unchanged from the original commit. A
leading-import-line traversal identifies 179 project modules and excludes both
changed HK modules. This is a lexical inventory, not a compiled definition-cone
proof. In particular, selected `InformationMassGap.ofGap_correlationBound` belongs
to `QuantumInfoBridge` and states an independent constructed-envelope identity;
it is not this HK predicate. Passing the 18-root portfolio cannot endorse the new
HK definition or transfer. A full declaration comparison or separately reviewed
HK export scope must expose the changes.

The existing `META/honesty-evidence-2026-10-31/contract-scope-review.json` and its
Poisson, E8, and Wilson reviews can inform final review of their recorded selected
statements. They do not replace final source/type/definition-cone binding or
execution review. Historical receipt bytes remain unchanged.

## Reproduction and evidence grade

Run from `/home/mischa/.codex/worktrees/release-final-acceptance-2026-11-01/PhysProof`:

```sh
python3 META/release-final-acceptance-2026-11-01/semantic-review/capture-source-evidence.py
```

The capture script refuses to overwrite evidence. To repeat it, use a separate
authorized attempt directory with the same source script and report. It runs only
the exact read-only Git commands retained in `source-evidence.json`, hashes the
original/final Git blobs and extracted declaration texts, saves the exact source
diff, checks the selected import inventory, and writes `receipt.json`. No Lean,
Lake, build wrapper, kernel checker, mailbox, registry mutation, commit, or
publication command is invoked.

This receipt records consistency of fixed source objects and a bounded semantic
review. Hashes do not authenticate execution provenance. Future compiled evidence
and final admission remain separate gates.
