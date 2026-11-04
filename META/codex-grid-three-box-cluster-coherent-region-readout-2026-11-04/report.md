# Coherent cluster pair: perfect readout on every distinguishing region

This worker constructs an actual binary POVM for the fixed normalized coherent
plus/minus cluster vectors and proves that perfect binary discrimination exists
exactly when the measured region contains F=(1,2), G=(1,1), or both H=(0,1) and
K=(0,0). Spectator sites may be included arbitrarily; their state remains the
fixed zero state in the accepted vectors.

The measurement first uses a diagonal bit phase at F, then G if F is absent.
When both F and G are absent, the criterion supplies H and K. The actual
restrictions of branches 0/2 and 1/3 then coincide, while those two local patterns
are distinct. A sparse exchange of these two patterns has expectation +1 on the
coherent plus vector and -1 on the coherent minus vector. Gram matrices and a
nonnegative diagonal remainder prove positivity of both I+Q and I-Q on the
entire local configuration space. The effects (I+Q)/2 and (I-Q)/2 therefore form
a normalized POVM. Genuine trace pairing with the normalized reductions earns
all four deterministic Born laws and equal-prior success one.

Necessity uses the proved region classification: outside its criterion the
actual reduced states are equal, and every binary POVM has equal-prior success
one half. This does not infer perfect discrimination merely from unequal
reduced states. The constructive direction supplies and validates the POVM.

## Public API and concrete controls

The leaf exports one definition and two theorems:

- `threeBoxClusterCoherentRegionReadout`: the actual binary POVM under the
  concrete region criterion.
- `threeBoxClusterCoherentRegionReadout_perfect`: the four actual Born laws
  (1,0) and (0,1), together with equal-prior success 1.
- `threeBoxClusterCoherent_perfect_region_readout_iff`: existence of a binary
  POVM with both correct-label probabilities 1 iff the exact criterion holds.

Five inline controls instantiate F alone, G alone, and HK alone; prove every
binary strategy has success 1/2 on the six-site complement of F,G,H; and compute
both half-probabilities on an unused HK basis pattern. The latter probabilities
alone would not prove nonprojectivity: projectors can also produce half-outcomes.
Here the explicitly defined sparse Q annihilates the unused local basis pattern,
so the construction acts there by one half of the identity. No assertion that
the whole family is projective is made.

This is classical discrimination of this fixed pair. It makes no claim that
every measurement is informative, of recovery of a coherent span, quantum error
correction, an accessible-information optimum, all finite-outcome information,
a count of regions, a Hamiltonian gap, or a general area law.

## Ownership, base and dependencies

Owned source: `PhysProof/Targets/GridThreeBoxClusterCoherentRegionReadout.lean`.
All other owned files are under
`META/codex-grid-three-box-cluster-coherent-region-readout-2026-11-04/`.

The branch starts at reviewed signed submitted dependency
`7e199727ee8ad16c161acf02207d8aea3f112fd8`, because the coherent classification
was needed and the observed fresh origin `5e0ee4a` did not contain it. The sole
import is the classification leaf. There is no dependency merge and no import
of the separate singleton CoherentReadout package. The original-pair
RegionReadout leaf at reviewed tip `10c892a632b4d40088b05410985d781e773fc5d9`
provided a read-only private Gram/remainder and trace proof pattern; its exact
source hash and path are in `template-attribution.json`. It is not an imported
logical dependency. Private coherent energy helpers are copied from the imported
classification proof.

`imports-and-reading.json` pins twelve manuals and twelve source/toolchain
inputs. The manuals were fully read earlier in this continuous worker session;
this task revalidated their unchanged complete hashes and reran task routing.
This is revalidation, not a claim of a fresh full reread. The parent's safe
setup receipt and independent preflight record show a private nonsymlink
reflink cache with a distinct sampled classification olean inode. No credentials
or claim tokens are included. The original GridAreaLaw and `.sorry-db` bytes
remain unchanged.

The parent handles worker mailbox and registry submission. Gemini alone owns
canonical integration, full integration builds and publication. This worker did
not edit root imports, catalogues, canonical source, or global lifecycle files.
The integrator may add the new target to the root import list; this package adds
no reverse import to Physics or Geometry.

## Validation and preserved attempts

Each attempt ran the targeted wrapper with explicit codex/task/worker identity,
`PHYSPROOF_SESSION_ID` unset and `LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterCoherentRegionReadout
```

The runner snapshots the exact source first and retains complete wrapper/raw
output, actual exits, identity, command, cwd and timings. The ordinary project
budget was used, without a heartbeat, trust or linter override.

| Attempt | Result | Exact source SHA-256 | Own diagnostics |
| --- | --- | --- | --- |
| 1 | FAILED, exit 1 | `7e867c1bc0d3e331a1399371913f4e7629298dc3180f4b6b3a08f2f3f7a0602f` | One helper type mismatch, two propagated `sorryAx` guard errors, ten deprecated-alias warnings |
| 2 | PASS, exit 0 | `ea5bb291654c6e2cfa6a51c59a799287d6e2f31c4a77a2f838a443a96f20c17a` | Zero own warnings or errors |

Attempt 1 is not acceptance of the two theorem exports. Its private helper had
simplified a lifted sum on only one side; the final explicit `liftLocal_add`
simplification fixes that exact mismatch. Current `dite` aliases replace the
deprecated aliases. All three complete public declarations, including their
bodies, and all five complete control blocks are byte-identical between the
initial and final snapshots; `statement-preservation.json` records independent
block hashes and comparisons. The complete delta is retained losslessly.

Final source is 419 lines. Attempt 2 passed 18,418 jobs, with the actual own leaf
compiled in 3.1 seconds. All three exact-name `#check` commands and pure-kernel
guards were accepted; all three explicit axiom reports list only `propext`,
`Classical.choice` and `Quot.sound`. There are no new admissions or axioms and no
`native_decide`. Final raw SHA-256:
`0c585a500c3e43791a6f39a290a89ae22a5f65f8103844c001bbfa2bdad7490a`
(2,309,071 bytes).

Raw/wrapper/runner outputs and the source delta are preserved losslessly with
gzip. `compression.json` records raw and stored hashes, byte sizes, exact
roundtrips and preserved trailing-whitespace line counts. The readable target
excerpt is only a convenience; the full compressed raw output is authoritative.
The full artifact manifest covers the owned Lean source and every owned META
file, excluding only the manifest itself.

Evidence grade: author targeted incremental compilation from a private seeded
cache, together with independent complete-source/delta and observed-author-build
reviews. This is not an independent clean replay, external-kernel replay,
canonical integration, deployment or public readback. Submission and subsequent
integration/publication remain distinct boundaries.

Parent, loop_review and maximal_cut each accepted the frozen final source and
observed author build. Their exact private receipts are copied without changes
and indexed by `reviews.json`; all three bind the same final source and raw log.

Signed source commit: `3faa6fe07c266aaf6017164a1158623504671955` (signature status `G`). Normal
hooks passed. The hook catalogue advisory is retained in its exact log; no
catalogue edits or hook/signing bypass were used.
