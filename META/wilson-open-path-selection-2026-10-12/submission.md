# Full-action open-path center selection

Task: `wilson-open-path-selection-2026-10-12`.
Owner: Codex open-path-selection proof worker.
Branch: `codex/wilson-open-path-selection`.
All task and build actions are explicitly assigned session 944.

The new module proves endpoint gauge covariance of holonomy for every actual
`IsWalk`, including backward traversals and repeated links. For SU(2), the
center gauge at one of two distinct endpoints negates the real normalized
trace. The actual full-torus Wilson measure is preserved at every real beta,
so the actual expectation is zero. Explicit integrability and the existing
full-support variance theorem establish that this is a genuine zero mean of
a nonconstant observable with strictly positive variance.

The concrete four-dimensional side-four path traverses a link forward,
backward, then forward. At beta 1/320 it has mean zero and positive variance.
Closed backtracks and empty paths have mean one; side length one has no
distinct endpoints. The affine observable `1 + open trace` is not gauge
invariant and has mean one under the same law. These controls rule out a
claim that every gauge-noninvariant observable has zero mean. No general
Elitzur theorem, closed-loop positivity statement, area law or continuum
result is claimed, and no existing signature, road or interface is changed.

The source commit is `778cd2f666d73301e69f39c737bb1eccf7ca06b4`, normally
signed by the configured Git author, mischa <github+mischa@thisness.us>.
Source SHA256 is
`57fba6f991a7c11150fa0e4a04f66b603c60ab52b4c1cd9f20b46f8992459220`.
The source is identical to the sole compilation snapshot and both reviewed
drafts; no elaboration repairs were needed.

The starting reviewed gauge-measure predecessor was
`86192e22ad97e3716143be1189d078cb75adf01a`. The parent explicitly approved
merging reviewed M2 tip `16759614285ae07d57cebde17e5ee43b9292b48b` to supply
the genuine variance API, producing signed merge
`37118d74f4b4635899bd4c16d939b69ea2f974f2`. This merge only brings reviewed
dependencies; the worker's authored paths are the new module and this META
folder. Root import is requested from the integrator:

```lean
import PhysProof.Physics.QFT.Constructive.WilsonOpenPathSelection
```

Validation used the private, non-symlinked cache described in `cache.json`.
The coordinator granted a single compiler attempt. The exact command was:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonOpenPathSelection
```

`build-01.command.json` records explicit session 944, `SESSION_ID` unset,
and `LAKE_NO_EMIT=1`. The wrapper exited 0; the actual new module built in
1.7 seconds and the target completed successfully with 3373 jobs. The new
module has no warnings or errors. All five no-sorry and fifteen pure-kernel
guards passed. The three printed closures use only `propext`,
`Classical.choice`, and `Quot.sound`. The full dependency log contains
pre-existing dependency warnings; these are preserved rather than omitted.

`validation.json` binds the exact source snapshot, command environment, exit
sidecar, complete deterministic gzip log and its decompressed hash. Full raw
log SHA256:
`06571efb0e83af7d1ad1422badec42d618d25bf1a5bcd8bd97be172f36bc01b8`.
Compressed log SHA256:
`37e4d32195eba82d8b7edb791750de76a977e087e4341d243f652acfb297a80f`.
The compiler slot was released immediately after this successful attempt.
No failed attempts occurred. Full integration, registry acceptance, canonical
report regeneration and publication belong to the integrator and are distinct
from this target validation and worker submission.

Reflection: the center charge, actual endpoint connectivity and genuine law
transport are the essential hypotheses. The affine control is useful because
non-invariance alone does not select a zero mean. The positive-variance result
uses continuity and full Haar support through the proved dependency; it does
not infer positive probability from a pair of pointwise configurations.

Independent final review: Codex /root/next_unit_scout verified the complete
unchanged source, signed source commit, source snapshot, full compressed and
decompressed log, exit/target/environment, guards, axiom closures, and this
submission scope. Verdict PASS; no review edits, compiler or cache actions.
The two draft mathematical reviews also passed. Redundant raw log files were
removed only after byte-for-byte lossless gzip verification; the complete
wrapper console output is additionally preserved as a verified gzip file.
