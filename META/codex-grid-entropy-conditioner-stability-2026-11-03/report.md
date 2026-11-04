# A changed conditioner costs two singleton entropies

The new Physics leaf proves that changing the conditioner from C to C' in the
actual four-entropy conditional-mutual-information expression costs at most
`2 * sum_{x in C symmetricDifference C'} S({x})`, and consequently at most
`2 * card(C symmetricDifference C') * log q`. The state is one fixed normalized
pure grid vector. A, B, C and C' may overlap arbitrarily; there is no positive-q,
product-state, circuit, Hamiltonian or gap premise.

The mathematical hinge is a single-site insertion. In the case outside both
unconditioned regions, conditional-entropy monotonicity puts two contributions
on opposite sides of zero. Their sum stays within the same two-singleton
interval instead of paying four independent absolute values. The other three
membership cases cover arbitrary overlaps. An induction on disjoint finite
additions, followed by comparison through C intersection C', proves the weighted
sum. The actual singleton volume bound gives the cardinality corollary.

The two public theorems are
`GridQuantumState.abs_vonNeumannEntropy_cmi_conditioner_sub_le_sum_singleton`
and `GridQuantumState.abs_vonNeumannEntropy_cmi_conditioner_sub_le_card`, under
namespace `PhysProof`. There are no new public definitions. Both exports have
inline checks, transitive pure-kernel guards and explicit axiom reports. The
only reported axioms are propext, Classical.choice and Quot.sound.

Five actual controls delimit the result. A Bell endpoint added to its
conditioner attains both bounds at 2 log 2, so the universal coefficient two
cannot be reduced. Changing the Bell conditioner from empty to the full grid
also changes the expression by 2 log 2 even though the entropy of the entire
changed region is zero; replacing the singleton sum by S(C symmetricDifference
C') is therefore false. Taking both unconditioned regions to be the full grid
gives the negative expression -log 2 at an endpoint conditioner, so the proof
does not assert arbitrary-overlap CMI positivity. Identical conditioners and
actual product vectors give zero changes. These are region perturbations of a
fixed state, not state-continuity, a general area law, or a local-parent claim.

The sole direct import is Physics/Quantum/GridEntropyConditional.lean. The
bounded source import audit found 32 project modules in the closure, no cycles,
no Targets modules and no GridIsoperimetry import. No previous source file,
root import, theorem signature, original AreaLaw target or catalogue was edited.
The new file is based on freshly fetched origin/main
45ce18eebe46d6836b478ab3f62d9269bee6d2cb, which already contains all required
conditional, region-distance and submodularity dependencies. The twelve routed
manuals and nine prerequisite source hashes were reverified against the prior
full-reading receipt; this is hash revalidation, not a claim of a new full reread.

The complete package passed the ordinary targeted wrapper on attempt 2:
`bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridEntropyConditionerStability`.
The wrapper completed 18,348 jobs; the new leaf compiled in 3.6 seconds, with
zero own-file warnings or errors, two guards and two complete standard-trio
axiom reports. No budget, trust or admission override was introduced. The exact
source is b711f51dc1951bf60a96701b595111ecf5b5388d48cf751b48012d2c1a14ac01;
the full raw final log hashes to
0e098919b657c2decb8e24b9450b8304cd2304870775d4e8ec87121726eb9f13.

Attempt 1 remains FAILED, exit 1: both public theorem guards passed, but the
Bell sharpness control left one absolute-value normalization goal, with two
unused-simp warnings. Attempt 2 has actual exit 0. The complete initial-to-final
delta only clarifies explanatory prose and fixes that control's simplification;
both public headers and proof bodies, and all five example headers, are
byte-identical. Exact snapshots, receipt JSON and actual exit sidecars are
retained for both attempts. Full raw logs are preserved losslessly as gzip,
with raw/stored hashes, byte counts and verified roundtrips, including all 13
trailing-whitespace lines in each raw log. The readable target excerpt is an
additional convenience, not a substitute for the full log.

The author used explicit codex identity, this investigation ID, worker role,
LAKE_NO_EMIT=1, and an unset PHYSPROOF_SESSION_ID. The cache is a private,
non-symlink reflink seed from the completed region-stability worker, prepared
under the seed build lock with a separately sampled olean inode. Dependency
replay messages can retain historical predecessor paths. The final new leaf
actually compiled in this worktree. This is targeted incremental validation,
not independent clean replay, external-kernel acceptance, a canonical full
build, integration or publication.

Source-bound independent review details are in reviews.json. The parent handles
worker mailbox and registry submission. The named Gemini integrator alone owns
canonical integration, full integration validation and publication. The worker
hands off its fixed signed branch tip and exact scoped evidence; it makes no
claim that this package is already integrated or published.

The source commit is 6493b75d4e76b16086cae9e0d25033fe927a2e46 (valid G signature).
Normal hooks passed. The catalogue guard issued its expected scan-drift warning
and explicitly left .sorry-db unchanged; no bypass or catalogue edit was used.
The full artifact manifest covers the source and every owned evidence file,
excluding only the manifest itself.
