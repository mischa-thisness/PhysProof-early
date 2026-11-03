# Exact cut entropy of actual disjoint Bell layers

Author: Codex Bell entropy worker. Investigation:
`codex-grid-bell-entropy-2026-11-03`. No session was assigned or borrowed.

The owned source is `PhysProof/Targets/GridBellLayerEntropy.lean`, SHA256
`baee209444b2cc711a4a9a0686ba005fbbdd229860b1aeabcc1ba55488a8bdec`.
The exact claim base is GridPureRegion
`b023d99305897d3657ee05b6c8c672339c08ba10`. The parent performed a signed,
normal-hook dependency merge of BellLayer
`a8f4ad2edbf04ff4305bfba23756c037ab81ec99`, giving source baseline
`41b5a9b00d2437cd3f2992a59c6be22066224fbf`. The owned-source diff is assessed
from this merge, not from the pre-merge claim base. Both dependency task IDs
are registered. All five relevant dependency leaves remain byte-identical
to their reviewed predecessors; see `imports-and-reading.json` and
`dependency-setup.json`.

## Results and proof route

For every finite grid, pairwise site-disjoint list of actual edges, and cut,
the actual executed qubit Bell-layer vector has entropy exactly `log 2` times
the number of selected edges crossing that cut. Each of the four public
exports has a transitive pure-kernel guard:

- `bellLayerState_entropy_cons` gives the exact fixed-cut increment when one
  disjoint Bell gate is added.
- `bellLayerState_entropy_eq_crossingCount` proves the full crossing formula.
- `bellLayerState_entropy_le_boundary` bounds the result by `log 2 * boundary`.
- `bellLayerState_local_ground_exact_entropy` combines both entropy results
  with the explicit local-term bound two, unique ground energy zero and
  full-system gap lower bound one for the same executed state and previously
  constructed Hamiltonian.

The induction keeps the cut fixed. The head edge has a pure Bell marginal
in the full state and a pure zero marginal in the tail state. Moving its
actual gate to the end of the disjoint layer proves that the two states have
the same reduction on the cut with the head edge removed. The proved
pure-region factorization theorem then splits both actual cut entropies.
The four endpoint-membership cases contribute `log 2` precisely when the
edge crosses the cut. Pairwise support disjointness gives a nodup edge list,
so each selected crossing is counted at most once in the actual boundary.

The concrete 2-by-2 control executes two nontrivial horizontal Bell gates.
Its left column has boundary two and entropy `2 * log 2`, saturating this
class's `log 2 * boundary` bound. The same vector is explicitly shown to
have the local bound-two, unique-ground/gap-one model. Taking a whole Bell
pair, the empty cut, or the full cut has zero entropy. An empty-layer control
also gives zero entropy on every cut, including empty grids.

The assertions concern this particular Bell-layer class. They do not prove
an area law for arbitrary gapped ground states or for arbitrary circuits.
The model's gap is a proved lower bound of one, not an optimal-gap claim.
No entropy premise, factorization assumption or replacement output vector
is introduced in the headline exact-count theorem.

## Validation and attempt boundaries

Every attempt has its exact source snapshot, full wrapper log and actual
exit-code sidecar. `attempts.json` binds these bytes. Full logs are retained
losslessly in gzip format, with original and stored SHA256 values and
roundtrip checks; the final owned-target excerpt remains plain.

Attempt 1 exited 1. Statement-level `if Crosses` expressions needed a
local decidability instance; the head-to-tail permutation needed explicit
singleton instantiation; an empty-membership lemma name was wrong; and
Lean's implicit-transparency check rejected a tail proof in an entropy
rewrite. These were elaboration failures. The downstream generated
`sorryAx` guard diagnostics were consequences of those failures, not a
validated package or a source admission.

Attempt 2 exited 1. The genuine fixed-cut entropy-increment theorem passed
its transitive guard, but the local-instance command used the wrong syntax,
and the no-crossing case of the list-count simplification remained open.
It was a failed whole-leaf attempt. The final attempt corrected the scoped
instance syntax, used the four explicit endpoint cases for the count, and
wrapped long lines. The original theorem content was preserved; the tail
proof was replaced by the equivalent pairwise-cons projection.

Attempt 3 exited **0**: **18,374 jobs**, own leaf **3.0 seconds**, **zero own
warnings/errors**. All four guards passed. The three explicit axiom reports
contain only `propext`, `Classical.choice`, and `Quot.sound`. The complete
final log's original SHA256 is
`72e4deaf51ab4b87b2f80d8b210d232d91be1b68e9c1dd951f81e46ebfa21964`.
The exact wrapper command, toolchain and package identities are in
`validation.json`. Builds used explicit worker identity,
`PHYSPROOF_COORDINATION_ROLE=worker`, `LAKE_NO_EMIT=1`, and an unset session.

The private cache was copied by the parent from the completed GridPureRegion
worktree under its shared build lock, with separate inodes and no symlink;
setup-worktree passed. Replayed dependency diagnostics retain historical
paths and existing warnings/admissions, separately from the named export
closures. The twelve routed manuals were verified byte-identical to the
manuals already read in this continuous worker session. This is not a claim
of an independent clean dependency rebuild.

## Review and handoff

Final source-bound independent reviews are recorded in `reviews.json`.
The evidence grade is an author targeted local incremental build plus
independent source review and observation of the author log. There is no
claim of independent clean replay, external-kernel verification, canonical
integration, full umbrella build, or publication.

Only this leaf and its claimed META directory were authored. No root import,
dependency source, canonical checkout, lifecycle state, mailbox or registry
was changed by this worker. The parent owns fixed-tip verification,
submission and Gemini handoff; the integrator owns root imports, integration
builds, registry disposition and release checks.

Signed source commit: `756bce08c6034e116fbaf5362c1507e697481778`. Normal hooks passed and the signature
verifies as G. Complete hook output is retained in `source-commit.log`. The
new module caused the normal advisory catalogue-drift warning; the catalogue
was not edited. No hook or signing bypass was used. The additive evidence
commit will be the submitted worker tip.
