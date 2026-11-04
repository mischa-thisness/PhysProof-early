# Region perturbations of grid information expressions

For one normalized global pure grid vector, change A to A' while holding B
fixed, and write D = A ∆ A' and E = D \ B. The four public exports prove:

- `abs_vonNeumannEntropy_conditional_region_sub_le`: the absolute change of `S(A ∪ B) - S(B)` is at most S(E).
- `abs_vonNeumannEntropy_conditional_region_sub_le_card`: that change is at most `card(E) * log q`.
- `abs_vonNeumannEntropy_mutual_region_sub_le`: the absolute change of `S(A) + S(B) - S(A ∪ B)` is at most `S(D) + S(E)`.
- `abs_vonNeumannEntropy_mutual_region_sub_le_card`: that change is at most `2 * card(D) * log q`.

The actual finite-set identity `(A ∪ B) ∆ (A' ∪ B) = (A ∆ A') \ B` reduces
the conditional bound to the existing proved region-distance theorem. For the
mutual-information expression, the two actual entropy differences are bounded
separately and combined by absolute-value arithmetic. Actual volume bounds,
E contained in D, and nonnegativity of log of a natural dimension give the
cardinality constants. No entropy monotonicity under removing sites is used:
that would be false. There are no marginal, entropy or desired-conclusion
premises.

All four theorems use only the same normalized vector and arbitrary finite
regions, including overlaps. They require no q-positive, product-state,
Hamiltonian or gap premise. A nonempty q=0 grid has no normalized state; the
existing volume theorem covers the entire natural-q domain. These are explicit
entropy combinations. In particular, allowing overlaps does not assert an
independent tensor-subsystem interpretation of mutual information. No new
information-function definitions or Geometry imports are introduced, and no
state-continuity, mixed-global-state, geometric-bound or area-law claim is made.

Eight inline controls use actual Bell/product states or exact region identities.
With endpoint Q={(0,1)}, changing A from empty to Q while B=Q complement attains
the mutual cardinality factor two at `2 * log 2`. Conditional changes with B
empty or Q complement give signed `+log 2` and `-log 2`, respectively, with one
changed site outside B. These are concrete qubit saturations, not a separate
all-dimension optimality theorem.

The two negative controls instead change A from empty to the full grid and fix
B=Q. Then S(D)=S(univ)=0, but both absolute changes equal log 2. They refute a
universal entropy-only `2 * S(D)` replacement for either expression when regions
overlap; the retained S(D\B) term is essential. Product states, identical regions
and regions both contained in B give zero endpoints. A final example directly
instantiates the new cardinality theorem on the normalized Bell vector.

## Ownership and dependency

Base `06d3877af4e5ca45d0f8be85640420a263afde90` is the reviewed, signed and
submitted conditional-entropy predecessor, registered as this task's logical
dependency. Fresh origin/main `8231f131f96bfd8e874edd281179fb9100dae8d8` at setup
lacked these dependencies, so this reviewed predecessor was deliberately chosen.
Only `PhysProof/Physics/Quantum/GridEntropyRegionStability.lean` and this META
directory are owned. The sole import is the conditional Physics leaf. The
bounded 80-module PhysProof/QuantumInfo dependency walk contains no Targets
module or GridIsoperimetry. Existing source and root imports are unchanged.

Twelve routed manuals were fully read earlier in this continuous session;
current hashes remain identical. `imports-and-reading.json` records verified
unchanged prior reading, not a new full reread. Nine supporting dependency hashes
were reverified. The private cache was reflinked from the stable conditional
worker under its shared build lock, with a distinct representative inode and no
.lake symlink. It is a seeded cache, not independent clean-replay evidence.

## Validation and exact attempt boundaries

All attempts used
`bash scripts/lake-build.sh PhysProof.Physics.Quantum.GridEntropyRegionStability`
in the assigned worktree with explicit Codex/task/worker identity,
`PHYSPROOF_SESSION_ID` unset and `LAKE_NO_EMIT=1`.

Attempt 1 FAILED with actual wrapper exit 1. Unicode prime U+2032 was rejected
inside bound identifiers, so the four public declarations and guards did not
elaborate. One Bell absolute-value control also failed, with unused-simp warnings.
The initial peer reviews were mathematical source reviews only; they did not
validate this syntax-failed package.

Attempt 2 PASSED with actual exit 0, all four guards and three standard-trio
reports, but four own linter warning lines at two tactic-sequencing sites.
Unicode prime was replaced with an ASCII apostrophe: this is bound-identifier
alpha-renaming, preserving mathematical signatures but changing raw header bytes.
Bell absolute-value normalization and unused control arguments were also fixed.
This attempt is retained as success with warnings, not as failure.

Attempt 3 PASSED with actual exit 0: 18,348 jobs, own leaf 3.3 seconds, four guards,
four checks, three complete axiom reports containing only `propext`,
`Classical.choice` and `Quot.sound`, and zero own diagnostics. Its sole change
from attempt 2 was equivalent sequential tactics in the conditional proof.
Public header bytes match attempt 2. All four mathematical statements and eight
control statements agree with attempt 1 modulo the explicit alpha-renaming;
`statement-preservation.json` does not claim raw initial header preservation.
No budget, recursion, linter or trust override was introduced.

Final source SHA-256:
`a166ce40f085ebc049460a53da576e02f6e84d53992a024f188295dfbb6da5de`.
Final raw-log SHA-256:
`be13776d6faf187e4c877e9a55cc5f79b077dd8cfe4629d6e67b09ecaef98c33`.
Exact snapshots, actual exit sidecars and subprocess receipts preserve all three
attempts. Lossless gzip preserves all raw bytes, including trailing whitespace:
15 lines in attempt 1 and 13 in each later attempt. Raw/stored hashes, lengths
and verified roundtrips are in `log-manifest.json`. The readable final target
excerpt supplements, rather than replaces, those complete logs.

The actual new-leaf compiler invocation uses this worker worktree. Historical
dependency replay paths and warnings remain in the evidence. Author targeted
incremental compilation plus independent source/log review is distinct from
independent clean or external-kernel replay, a full canonical build, integration
and publication.

## Review and handoff

The parent and both independent peers accepted the exact final source/log with
no actionable findings. `reviews.json` preserves their findings and evidence
grades. The parent authorized normal signed scoped commits and branch push;
the source commit is `43a957f189340ba91a1ed79c65bfac927ae237a9`, with signature
status `G`. Normal source hooks passed without bypass. The catalogue guard
warned that a fresh scan would differ and explicitly left `.sorry-db` unchanged;
no catalogue edit was made. The evidence is prepared for its normal signed commit
and authorized branch push. Fixed-tip remote verification and parent registry
submission are reported separately, not inferred from this receipt.
The parent handles worker coordination, mailbox and registry submission. The
named Gemini integrator alone owns canonical integration, lifecycle and
publication. This worker performed no mailbox, registry or global lifecycle
actions and changed no existing source or root imports.
