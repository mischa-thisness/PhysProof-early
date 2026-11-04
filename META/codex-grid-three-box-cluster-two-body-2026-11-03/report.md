# Arbitrary finite two-body parents are excluded for the actual cluster vector

The new target extends the accepted nearest-neighbor obstruction to every finite
sum of operators supported on at most two sites. The sites may be nonadjacent,
and supports may overlap or repeat. The exact cluster vector and its actual
normalized orthogonal partner have equal complex expectation for the sum. An
exact cluster eigenvector together with FullSystemGap forces the gap parameter
to be nonpositive. If the total sum is Hermitian, the cluster vector cannot be
its unique ground ray, even without a gap premise. Individual terms need not be
Hermitian, norm-bounded, positive or mutually commuting.

The accepted three-site parent has this same cluster vector as its unique ground
ray, with a gap lower bound of one. Consequently that particular parent admits
no finite decomposition into terms each supported on at most two sites. This is
a finite exact support obstruction. It does not assert reduced-density equality,
minimal support for every displayed term, an approximate-state exclusion, an
asymptotic bound or a general area law.

The Physics leaf exposes two genuine generic variational facts. A vector attaining
a global Hermitian Rayleigh lower bound is an eigenvector, without needing its
normalization. A normalized orthogonal equal-real-energy partner rules out a
unique ground ray; the assumed UniqueGround predicate itself supplies the reference
vector's normalization, eigen equation and global lower bound. The first proof
extracts the previously validated private shifted-positive-semidefinite argument
from GridThreeBoxClusterGapObstruction, with attribution and no target import.

The six public theorem names, under PhysProof, are:

- GridQuantumState.minimizing_vector_eigen
- GridQuantumState.not_uniqueGround_of_orthogonal_equal_energy
- GridAreaLaw.threeBoxCluster_twoBody_energy_eq
- GridAreaLaw.threeBoxCluster_twoBody_gap_nonpos
- GridAreaLaw.threeBoxCluster_twoBody_not_uniqueGround
- GridAreaLaw.threeBoxClusterGround_no_twoBody_decomposition

There are no new public definitions. All six theorems have checks, transitive
pure-kernel guards and explicit axiom reports. Every report lists only propext,
Classical.choice and Quot.sound. No admission, trust setting or budget override
was introduced.

Six inline controls exercise the claims. The generic leaf applies minimization
to an arbitrary vector under the zero operator, and excludes a unique ground
ray using two actual distinct one-qubit basis vectors. The target instantiates
the zero-energy/zero-gap empty sum, and constructs the local diagonal AND projector
on separated sites (0,0) and (0,2). Its certified support has cardinality two,
both adjacency directions are false, and its actual diagonal values on the
all-zero and all-one configurations are respectively zero and one. Thus this
is a nonconstant operator, and its singleton finite family instantiates the
complex energy theorem. The other controls exhibit the accepted three-site
unique-ground/gap-lower-bound model and instantiate its no-decomposition result
on a concrete Fin 9 family. No minimal-support claim is made for the control.

The Physics source imports GridState, Mathlib.LinearAlgebra.Matrix.PosDef and
AssertPureKernel. Its project import closure has three modules and no Targets
or Geometry dependency. The target's project closure has 59 modules and already
reaches GridIsoperimetry through the reviewed cluster/GHZ/Bell chain. Integration
must therefore add the target at the root, not import it back into GridIsoperimetry.
The bounded source traversal found no project import cycle. No prior source,
root import, catalogue or original GridAreaLaw target was edited.

The exact base is a9970749a25249fbaf92407f886d098ea8580664, the reviewed submitted
cluster gap-obstruction predecessor. This is an explicit logical dependency:
it supplies the actual normalized orthogonal partner and arbitrary complex
at-most-two-site energy identity. Fresh origin/main was observed by the parent,
but lacked that predecessor when this task was claimed. The twelve routed
manuals were reverified against prior full-reading hashes, with no claim of a
new full reread. Eleven prerequisite files, including the unchanged original
GridAreaLaw source, are hashed in imports-and-reading.json.

The final combined wrapper is:

```text
bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridVariational PhysProof.Targets.GridThreeBoxClusterTwoBody
```

Attempt 4 has actual exit 0 and completed 18,402 jobs. Both exact final leaves
actually compiled in this private worktree: Physics in 1.9 seconds and the target
in 2.8 seconds. There were zero own-file tactic/linter warnings or errors. One
distinct module-format warning remains: the legacy-style Physics leaf explicitly
imports Mathlib's module-style PosDef. The warning occurs twice, once for the
compiler and once for irArts. It is retained and disclosed, not suppressed.
Dependency replay diagnostics and historical seed paths are separate.

Final source SHA-256 values are:

- Physics: cf6d1193f30992a4e9f63049867d931585443206ca230014e355020921770908
- Target: 6178b964fcf3b5cac2076b93b167658fc95ab07c447475836e9d10357186dcdc
- Complete raw final log: 14df6c057e44d7f4bdd32edf7bdb0994ccc46ec726dd943b1b702ad38754659f

All four attempt boundaries are preserved, with actual exits [1, 1, 0, 0].
Attempt 1 failed a generic basis-control type inference; the target did not
compile. Attempt 2 compiled the generic leaf but failed the target's unresolved
grid dimension in its nonadjacency control. Attempt 3 passed the whole package
with unused-simp warnings. Attempt 4 removes those arguments and passes with
only the disclosed import-format warning. Guards succeeding during a failed
attempt do not validate that whole attempt. Exact two-source snapshots, actual
exit sidecars and receipt JSON remain for every attempt. Each complete raw log
is stored as lossless deterministic gzip with raw/stored hashes and a verified
roundtrip, preserving all 17 trailing-whitespace lines per log.

All six public theorem headers and proof bodies are byte-identical from the
initial complete draft. Generic control headers are unchanged; their proofs
gain explicit State 1 2 annotations. Target control headers are not byte-identical:
unused sum binders are alpha-renamed i to _i, and ForwardAdjacent receives the
explicit intended L := 3. These fix elaboration without weakening the controls.
Other changes remove unused simplification arguments and add the missing gap
axiom print. The exact deltas and statement-preservation receipt are retained.

Validation used explicit codex identity, the assigned investigation and worker
role, LAKE_NO_EMIT=1 and an unset PHYSPROOF_SESSION_ID. The cache is a private
nonsymlink reflink of the completed predecessor, copied under its shared build
lock with a distinct sampled olean inode. This is author targeted incremental
validation plus independent source review and observed author build logs. It is
not independent clean replay, external-kernel acceptance, a canonical full build,
integration or publication.

The parent handles worker mailbox and registry submission. The named Gemini
integrator alone owns canonical integration, full integration validation and
publication. The worker hands off a fixed signed branch tip and scoped evidence.

The source commit is 460412b5c950dd4c3e9e62cd9558820e796747c5, with signature status G.
Normal hooks passed. The catalogue guard reported expected scan drift and
explicitly left .sorry-db unchanged; no bypass was used. The full artifact
manifest covers both source files and every owned evidence file, excluding
only the manifest itself.
