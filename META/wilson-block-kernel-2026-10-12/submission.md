# Actual reversible Wilson block Markov kernel

Task: `wilson-block-kernel-2026-10-12`.
Owner: Codex block-kernel proof worker.
Branch: `codex/wilson-block-kernel`.

The actual block heat bath is now a bundled Mathlib Markov kernel, for arbitrary
finite action families and blocks, and every real beta. The construction first
uses an explicit jointly measurable normalized ENNReal density over fresh Haar
configurations. The resulting auxiliary kernel is proved equal, at each input,
to the existing Gibbs fiber law. Its normalization is also exposed as a lower
integral equal to one.

The output kernel is obtained by mapping the identity-input/auxiliary product
kernel through actual block replacement. Its exact application formula is

```lean
blockKernel P B β U = (fiberLaw P B β U).map (replaceBlock B U)
```

Explicit measurability proofs rule out both Kernel.withDensity and Kernel.map
zero-on-nonmeasurable fallbacks. Genuine IsMarkovKernel instances follow from
the already normalized fiber law. The auxiliary law on fresh configurations
is not confused with the output law after replacement.

The output law fixes all outside information: its pushforward through
outsideProjection is exactly the Dirac measure at the retained input outside.
This is not a claim about positive Haar mass of a configuration singleton.
Output integrals agree with the existing heatBath operator, and a separate
bounded-observable theorem proves genuine output integrability.

Detailed balance against real event indicators transports to actual event-flow
lower integrals. The proof first establishes bounded-product integrability and
nonnegativity, so it cannot rely on the totalized integral default. This proves
Kernel.IsReversible under wilsonGibbs; Mathlib then gives Kernel.Invariant.
The stationary input/output pair law is also proved symmetric under Prod.swap.
No nonnegative-beta or small-coupling hypothesis is needed.

The endpoint kernels are exact: the empty block is Kernel.id, the full block
is the constant actual Wilson kernel, and beta zero is Haar replacement on the
chosen block. The full kernel has a genuine open-path observable with mean zero
and positive Wilson sample variance. A proper full-action displaced block
retains the origin observable and its positive variance at every real beta.
A separately scoped two-dimensional singleton-action proper block has positive
weighted plaquette mean at positive beta while plain Haar replacement gives
zero. That sparse test has all action dependence inside its four-link block.

This is a finite-volume random-update kernel result. Averaged observables and
randomly updated configurations remain distinct: the invariant kernel retains
the equilibrium sample law. No convergence, mixing rate, spectral gap, uniform
strict factor, arbitrary-block commutation, continuum or infinite-volume result
is asserted. Existing interfaces and the M1 statement are unchanged.

The explicitly approved reviewed predecessor is
`3b692583f5031afddb58f8d38848854418bca9b9`, supplying the actual block, conditional
and L2 results. The registry records dependency `wilson-block-l2-2026-10-12`.
Only WilsonBlockKernel.lean and this META folder were authored. Existing
signatures, root imports, road records and canonical lifecycle files were
preserved. The integrator should add:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonBlockKernel
```

Signed source commit: `c358f2dd780d48fde9ad86d62276a0d376ea594e`.
Source SHA256:
`e28d36a56d6258fec8a3730e94832c04430b85ebbbb1e549f5272acf9f22dfb9`.
The final source is byte-identical to its compilation snapshot and signed
source blob. Normal hooks and signing passed; the catalogue hook warned without
modifying .sorry-db. Canonical regeneration remains integrator-owned.

Claim creation, source preparation, source-only review, private stable L2 cache
copy, both build attempts and source commit were explicitly assigned session
946. Each build records `PHYSPROOF_SESSION_ID=946`, `SESSION_ID` unset and
`LAKE_NO_EMIT=1`. As directed by the integrator, actual canonical session 946
was checked immediately before each pass; it was a scheduler observation,
not the source of authorization. Compilation began only after source review
PASS and explicit parent clearance. Cache provenance records exact matching
toolchain, Lake manifest/config and wrapper, with a private reflink copy.

Validation command:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonBlockKernel
```

The two attempts exited 1 and 0. The first found two elaboration-only rewrite
mismatches between explicit lambdas and composition/function-multiplication
notation. Giving the slice-density measurability and indicator-product
integrability facts explicit lambda types resolved them. Before the first
attempt, the reviewer-identified unused finite-type assumption was omitted
from the pure fixed-replacement measurability helper. Main definitions,
prerequisites and conclusions were preserved.

Final build: 3386 jobs, actual new module 1.8 seconds, no own warnings or errors.
Eight no-sorry and twenty-one pure-kernel guards pass. Five printed closures
use only propext, Classical.choice and Quot.sound. Both complete logs, console
outputs, source snapshots, command environments, targets and exits are retained
and hash-bound in validation.json.

Final raw log SHA256:
`07f20caecf173a496afc947cf450a46eca7f0e42bdaf2ba0b6f9dc00058be500`.
Final gzip log SHA256:
`2b2a017c16353d894a1ae4402cb035f23704cada6a2133eb0475494e13b0fc4d`.
Compiler/cache slot was released after the final pass. Worker validation,
signed branch push, registry submission, combined integration and publication
are separate stages; the integrator owns the latter two.

Reflection: the new content is the jointly measurable family of actual output
probabilities, not just a family of separately normalized measures. Exact
application and outside pushforward formulas make this distinction testable.
Indicator detailed balance then connects the prior observable-level identity
to reversible event flow and an invariant equilibrium probability law.

Independent final review by Codex /root/startup_review: PASS for the full
mathematics, preserved statements, good expected source signature and all 40
metadata cross-checks. Source blob/parent, build inputs, both commands, explicit
environments/session observations, snapshots/exits/targets, complete raw/gzip/
console hashes and exact lossless decompression were verified. Submission
scope and chronology match the source. Redundant raw logs are retained in
private Git worktree administration; complete logs and console outputs remain
in committed lossless gzip. No reviewer writes, compiler or cache action
occurred.

Session followup: after source commit c358f2dd and evidence commit eb69f4a88,
the integrator explicitly assigned newly reserved session 947 for this
chronology followup, branch push and registry submission. Both builds and
their independent review remain session 946. No compiler or cache operation
was performed after that assignment.
