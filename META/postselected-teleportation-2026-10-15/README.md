# Postselected classical teleportation handoff

A finite classical measure-and-prepare instrument cannot exceed a pooled
successful-trial score of two-thirds on a uniformly prepared six-Pauli-state
qubit ensemble. Input-dependent success is allowed. The new module models the
successful operation before normalization, proves its Choi positivity and
trace nonincrease, and adds an explicit failure outcome to complete a normalized
channel. It does not identify a laboratory herald or sampling convention.

Worker: Codex teleportation proof worker. Investigation:
`postselected-teleportation-2026-10-15`. Branch:
`codex/postselected-teleportation`. Fresh fetched base:
`e62df7eaaffd816b297dc585eecbc47f0194dd07`. No session was assigned; wrapper builds
used `LAKE_NO_EMIT=1` with `PHYSPROOF_SESSION_ID` unset.

The owned source is
`PhysProof/Physics/Quantum/PostselectedTeleportation.lean`; evidence is confined
to this directory. All existing definitions, theorem statements, experimental
records, and paper admissions are preserved. The source is based on the existing
`ClassicalTeleportationBound` Pauli second moment and positivity results, after
searching Mathlib's matrix trace and positive-semidefinite interfaces.

The success-weighted ratio `pooledScore` is distinct from
`meanConditionalScore`, which averages separately normalized per-input scores.
Uniform positive success gives their equality and the usual two-thirds
conditional-mean bound. The module does not assert that uniform success is
necessary, or that unequal success permits exceeding two-thirds. Its concrete
unequal-success instrument has positive success on every input and scores
`7/12` and `1/2`, proving that the two averaging conventions cannot be equated
without a premise.

The `halfPauli` instrument succeeds at rate `1/2` on every input and attains
pooled score `2/3`. It refutes a proposed ceiling of `66/100`. The `neverSucceeds`
instrument provides the complementary control: the pooled theorem's positive
denominator premise fails, so Lean's total division is not mistaken for an
observed conditional score.

The targeted wrapper build passed, including all inline pure-kernel and
no-sorry assertions. The four printed representative theorem closures use only
`propext`, `Classical.choice`, and `Quot.sound`. See `validation.json` for the
exact source blob/hash, toolchain, dependency pins, commands, exits and log
hashes. Logs are losslessly compressed; use `gzip -dc` to inspect them.
`build-03.log.gz` is the successful worker compilation;
`root-review-build.log.gz` is the root reviewer's incremental wrapper recheck of
the same source. Dependency warnings remain; the new module emits none.
`build-02.log.gz` retains a failed intermediate attempt with two arithmetic proof
errors that were repaired before the passing run. The first unsaved attempt
failed on an elementary complex-number simplification; it remains in the task
transcript, not in these saved logs.

Root review checked the full module and controls and requested two strengthenings
that are present: explicit reconstruction of the successful map from its Choi
matrix and trace nonincrease for arbitrary positive-semidefinite inputs. The
targeted build and incremental recheck are local evidence with reused dependency
artifacts. They do not establish independent clean kernel replay, a full-project
integration build, public checkout reproducibility, hosted CI, or publication.

The integrator should add
`import PhysProof.Physics.Quantum.PostselectedTeleportation` to `PhysProof.lean`,
run the normal integration checks on the landed tree, regenerate canonical
reports, and record the resulting exact commit separately. The coordination
submission records the worker commit and committed evidence hashes; this
precommit receipt binds to the source blob to avoid a self-referential commit
identifier.

A second read-only reviewer (`Codex engineering_map`) found no actionable
issue, independently recomputed the unequal-success example, and checked the
Choi reconstruction and denominator assumptions. Root approved the source hash
recorded in `validation.json` for signed submission after both reviews.
