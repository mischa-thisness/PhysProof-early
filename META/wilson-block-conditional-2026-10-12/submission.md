# Actual Wilson block conditioning

Task: `wilson-block-conditional-2026-10-12`.
Owner: Codex block-conditional-expectation proof worker.
Branch: `codex/wilson-block-conditional`.

The existing normalized block heat bath is now identified almost everywhere
with Mathlib conditional expectation under the actual Wilson probability.
For every real beta and bounded measurable real observable F, the theorem
`heatBath_ae_eq_condExp` proves

```lean
heatBath P B β F =ᵐ[wilsonGibbs P β]
  (wilsonGibbs P β)[F | outsideSigma B]
```

The sigma algebra is explicitly the ambient comap of the projection that sets
links inside B to identity and retains the outside links. The actual heat bath
factors through this projection, establishing measurability for the outside
sigma algebra. Detailed balance against outside-event indicators gives the
same set integral as F on every outside-measurable event. Both functions are
genuinely integrable before applying conditional-expectation uniqueness;
probability gives the finite trimmed measure needed by Mathlib. There is no
small-coupling or nonnegative-beta restriction, and no pointwise equality with
Mathlib's selected conditional-expectation representative is asserted.

The empty block retains the complete ambient sigma algebra; the whole block
leaves the trivial sigma algebra. A nonempty proper displaced plaquette block
on the actual four-dimensional side-four torus retains the full origin
plaquette observable pointwise. It therefore retains that observable's
strictly positive variance for every real beta, with zero and negative beta
instantiations. This excludes an interpretation as whole-space averaging.
A separate two-dimensional side-four singleton-action control has positive
weighted conditional mean at positive beta while plain Haar replacement gives
zero. The sparse-action scope of that latter control is preserved.

This is a finite-volume conditional-expectation result. No bundled Markov
kernel, convergence of repeated resampling, infinite-volume or continuum
result, M1 interface change, or additional L2 projection theorem is claimed.
The optional L2 bridge was not needed for this unit's acceptance.

The reviewed predecessor is `64b9fedea2aba858cc81dab240f74ca7b2b5aa2b`, explicitly
approved for the actual block operator, detailed balance and existing controls.
The registry records dependency `wilson-block-resampling-2026-10-12`.
Only the new module and this META folder were authored. Existing signatures,
root imports, road records and canonical lifecycle files were preserved.
The integrator should add:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonBlockConditionalExpectation
```

The signed source commit is `d307e3ed4836b3ba976e57a4fb1748fec5886a65`.
Source SHA256:
`5b5fcdbdf65f9ef5ac1918ed95278ed8c3f23582d214e273d6afbae5b7b7ff6e`.
The source bytes equal the final compilation snapshot and signed source blob.
Normal hooks and signing passed; the catalogue freshness hook warned without
changing .sorry-db. Canonical catalogue regeneration remains integrator-owned.

Claim creation, source preparation, private cache copy, all four build attempts
and the source commit were explicitly assigned session 945. Every command
receipt retains `PHYSPROOF_SESSION_ID=945`, `SESSION_ID` unset and
`LAKE_NO_EMIT=1`. Cache provenance records a private reflink copy from the stable
submitted block-resampling tree, with exact toolchain, manifest, Lake config
and wrapper equality. No shared writable cache or canonical writes were used.

Validation command:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonBlockConditionalExpectation
```

The four attempts exited 1, 1, 1, 0. The first required an explicit identity
configuration codomain in the projection measurability proof. It also exposed
unnecessary enumeration while elaborating a concrete universal finite set.
The next two attempts retained failed local recursion-option repairs. The
final proof uses the generic `Finset.eq_univ_iff_forall` API instead, with no
raised recursion setting. The measurable-space definition now has the usual
implicit-reducibility marker, pure projection helpers omit unused finite-type
instances, and one long statement was wrapped. No main statement was weakened.

Final build: 3382 jobs, actual new module 1.6 seconds, no own warnings/errors.
Five no-sorry and sixteen pure-kernel guards pass. Three printed axiom closures
contain only `propext`, `Classical.choice`, and `Quot.sound`. Complete logs also
retain existing dependency output and every failed diagnostic. Exact source
snapshots, command environments, exit sidecars, complete lossless compressed
logs and console outputs are bound by validation.json.

Final raw log SHA256:
`ee978ad6451c9de18d3a328e166061dc1ef868f160829d8cdc1179474d092727`.
Final gzip log SHA256:
`7b8d9a089e298fb468b85a50ba32120748fa4e5e7f2a17397446817820aaf999`.
The compiler/cache slot was released after the final pass. Target validation,
worker branch push, registry submission, full integration and publication
remain separate stages; the integrator owns the latter two.

Reflection: identifying the smaller sigma algebra is the substantive new
obligation beyond stationarity and idempotence. Ambient measurability alone
would not suffice. The explicit factorization and every outside-event moment
supply the actual characterization, while the retained nonconstant observable
and weighted sparse-action control rule out trivial or unweighted substitutes.

Independent final review by Codex /root/startup_review: PASS for the full
mathematics, preserved statement strength, signed source identity, all 51
source/command/environment/target/exit/input/raw/gzip/console checks and final
submission prose. Redundant raw logs were removed from the tracked evidence
folder only after exact gzip decompression equality was verified. Complete
logs and console outputs remain in committed lossless gzip files, with raw
copies also preserved in the private worktree Git administration directory.
No reviewer edits, compiler or cache action occurred.
