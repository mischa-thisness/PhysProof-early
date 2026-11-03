# Entropy of one arbitrary disjoint edge layer on a basis product input

Author: Codex layer entropy worker. Investigation:
`codex-grid-layer-entropy-2026-11-03`. No session was assigned or borrowed.
The exact assigned dependency base is the reviewed, signed, submitted Bell
entropy tip `b3f89c70961a1f344d6088c83b23eded0ae24cd9`. It contains the actual
Bell executor, generic disjoint-layer ground construction and pure-region
factorization needed here. The parent claimed only the new leaf and its META
directory, then prepared a private reflink cache under the completed seed's
shared build lock, with separate inode/no symlink checks and setup-worktree.

Final source: `PhysProof/Targets/GridLayerEntropy.lean`, SHA256
`8d54c6fd94167773e53bde5b89b20ccd76bceaedd91294d17eb1ac8b6f0326f1`.

## The mathematical result

For every dimension q, one pairwise site-disjoint layer of arbitrary unitary
edge gates acting on `productGround c` has actual cut entropy at most
`log q * edgeCrossingCount`. Each selected edge occurs at most once, so the
entropy is also at most `log q * boundary`. The same executed state remains
the unique ground ray at energy zero of the earlier explicit onsite/edge
Hamiltonian, whose terms have norm at most two and whose full-system gap has
lower bound one. The old coefficient-two theorem is not edited.

The new actual output ket is the unitary column selected by the restriction
of c to the edge. Its normalization follows from the matrix unitary column
identity. The actual lifted action prepares that ket with basis spectators;
placing any selected gate first and executing the disjoint tail proves the
full output's whole-edge reduction is pure. Thus no pure-marginal or entropy
premise is introduced into the headline theorem.

The cut stays fixed during induction. The full layer has its actual pure
column output on the head edge, and the tail has its original pure basis
state there. Moving the head gate last makes the untouched remainder
reductions equal. Proved pure-region entropy decomposition then leaves at
most log q from a singleton when the edge crosses, and zero from a whole or
empty intersection. The existing edge-nodup and crossing-count identities
convert that selected-edge bound to the graph boundary.

The input is specifically an actual basis product vector. There is no claim
for an initially entangled state that merely factors across the chosen cut,
or for several layers. The explicit Hamiltonian conclusion concerns this
constructed family; it does not prove a general gapped ground-state area
law. The gap is a lower bound, not a claim of the optimal spectral gap.

## Controls and endpoints

Empty layers and an identity gate on a nonempty edge preserve the product
vector and give zero entropy. With q=1, the actual layer output has entropy
zero for every cut and every allowed layer. With q=0 and L=0 the empty input
configuration is explicitly constructed and the entropy is zero. For q=0
and L>0 there is no input configuration c, so that conditional slice is
uninhabited; it is not used as substantive positive evidence.

Two actual horizontal Bell gates on a 2-by-2 qubit grid have entropy
`2 * log 2` across a column of boundary size two, saturating the new bound.
This supplies explicit sharpness at q=2. No separate optimality theorem for
each arbitrary q is asserted. The identity and empty examples also show
that the generic bound is not asserted to be an equality for every gate.

## Validation and handoff boundaries

Every wrapper attempt retains its exact source, full log and actual exit
sidecar, bound by `attempts.json`. Full logs are losslessly compressed only
after review; original and stored hashes and byte-identical roundtrip checks
are retained. The final target excerpt stays plain. `validation.json`
records final source identity, wrapper command, toolchain, package revisions,
results and the signed source commit.

The twelve routed manuals were checked byte-identical to the manuals
already read in this continuous worker session; no new full reread is
claimed. Broad declaration/interface searches preceded authoring. Five
relevant dependency source leaves remain byte-identical to the assigned
base; see `imports-and-reading.json` and `dependency-setup.json`.

The evidence grade is an author targeted local incremental build and
independent source reviews with observation of that build. Dependency replay
logs retain historical cache paths and existing warnings/admissions. Named
transitive guards are assessed separately. There is no claim of independent
clean replay, external-kernel verification, a full integration build,
canonical integration, or publication.

Only the new leaf and claimed META were authored. No existing theorem,
dependency source, root import, canonical checkout, lifecycle, registry or
mailbox was changed by this worker. The parent owns fixed-tip verification,
submission and handoff; the integrator owns integration and release checks.

## Exact attempt history and final review

Attempts 1–3 exited 1. The actual column ket, lifted preparation, normalized
output and selected whole-edge purity were already proved and guarded, but
elaboration of the private full/tail comparison did not finish within the
normal budget. Attempt 1 also omitted the cut argument in a q=1 nonnegativity
control. Attempt 2 fixed that argument and used the direct `Pairwise.of_cons`
proof. Attempt 3 annotated anonymous EdgeLayer types and expressed the
head-to-tail action with `LocalGate.apply`, avoiding backward reconstruction
of grid indices through a continuous linear map. That resolved the header
timeout, leaving the private entropy-increment proof.

Attempt 4 temporarily set `maxHeartbeats` to **2,000,000**, scoped only to
that private increment lemma, and enabled diagnostics there. It exited 1
after a reported **75 seconds** for the leaf. The larger diagnostic run
exposed an addition lemma matching the wrong summand order: the shared
remainder belonged on the other side of the edge contribution. Definitional
matching had been expanding distinct state expressions while attempting to
align them. The complete diagnostic output and exact temporary source are
retained; this failed run is not counted as validation.

Attempt 5 used explicit binary `add_le_add` with the shared remainder and
edge contribution in the correct positions. It removed both temporary
options and passed at the normal project budget: **18,376 jobs**, leaf
**40 seconds**, all eight guards and three standard-trio reports. Two style
warnings identified one redundant tactic sequence operator. Attempt 6
removed that operator and passed again: actual exit **0**, **18,376 jobs**,
leaf **40 seconds**, **zero own diagnostics**, all eight guards and all three
standard-trio axiom reports. There is no heartbeat or diagnostic override
in the final source. All public mathematical statements and controls retain
the original content; private actions and tail proofs were expressed through
definitionally equivalent existing APIs.

The final complete log's original SHA256 is
`a10860ebadad99b825c5e4d9350b9a2d190980ed433e1b8ed6f72d733451a53b`.
The source has no added axiom or sorry. Failed elaboration produced downstream
unknown-constant or placeholder guard diagnostics in earlier attempts;
these are retained and distinguished from the final passing closure.

Final hash-bound review receipts appear in `reviews.json`. Reviewers checked
the actual column normalization, full/tail pure reductions, unchanged cut
remainder, singleton bound, list crossing count and same-output local model,
including the q=0/q=1 domain and the explicit qubit saturation control.

Signed source commit: `36fad5a50dfb8ab193a2d2752309efc5a2d4f6d7`. Normal hooks passed; signature
status is G. Complete output is retained in `source-commit.log`. The normal
catalogue-drift advisory left `.sorry-db` untouched. No hook or signing bypass
was used. The additive evidence commit will be the submitted worker tip.
