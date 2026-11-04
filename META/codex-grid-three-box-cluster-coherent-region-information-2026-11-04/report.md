# Coherent cluster pair: exact region information dichotomy

This package defines the actual local ensemble obtained by reducing the fixed
normalized orthogonal coherent plus/minus cluster vectors to a region A. The
classical label has the uniform prior on Fin 2. It proves that the already
constructed binary region POVM extracts log 2 nats, or one bit, exactly on the
eligible regions: A contains F=(1,2), G=(1,1), or both H=(0,1) and K=(0,0).
Outside that criterion, every finite-outcome local POVM has zero classical label
information. Existence of a binary POVM with information log 2 has exactly the
same criterion.

The positive theorem starts from the actual four Born laws. They give weighted
success one, then the genuine deterministic classical readout state. The proved
coordinate-record entropy identity yields the uniform label entropy log 2.
The zero theorem first derives equality of the actual reduced density matrices
from the coherent region classification and converts that equality into equality
of normalized MStates. The local ensemble is then constant, so every finite
measurement gives zero label information. The existence iff uses these earned
results and positivity of log 2, without a new matrix or entropy assumption.

## Public declarations and controls

One definition and three theorems are exported:

- `threeBoxClusterCoherentRegionEnsemble`: the actual two-label local ensemble.
- `threeBoxClusterCoherentRegionReadout_information`: the specified constructed
  POVM gives log 2 under the exact region criterion.
- `threeBoxClusterCoherent_measuredInformation_zero_of_not_criterion`: every
  finite-outcome POVM gives zero outside that criterion.
- `threeBoxClusterCoherent_full_information_iff`: some binary POVM gives log 2
  iff the region satisfies the criterion.

Five inline controls instantiate positive information on singleton F,
singleton G and the pair HK; all-finite-measurement zero information on the
six-site complement of F,G,H; and zero information for the one-outcome
uninformative POVM even on eligible singleton F. Eligibility licenses an
informative measurement, not positivity for every measurement or every fixed
outcome type. The normalization and orthogonality refer to the full coherent
vectors; local reductions may coincide.

Information uses natural logarithms: log 2 nats equals one bit. No accessible-
information supremum machinery, coherent-span recovery, quantum error
correction, arbitrary-state theorem, region-count theorem, Hamiltonian gap, or
general area-law result is asserted.

## Scope, dependency and reading receipts

Owned source: `PhysProof/Targets/GridThreeBoxClusterCoherentRegionInformation.lean`.
All other owned files are under
`META/codex-grid-three-box-cluster-coherent-region-information-2026-11-04/`.

The exact base is reviewed signed submitted CoherentRegionReadout tip
`c42b09692f13e79bb4c7e6795ae35e4d1e9b3afd`, with an explicit registered dependency.
The sole import is that readout leaf. No dependency merge or new generic bridge
is needed. The reviewed original-pair RegionInformation leaf at tip
`0580c1d94925f4f599a0cc5f804708e40fe7d6f6` provides the attributed proof template;
its exact source hash/path are retained in `template-attribution.json`. That
leaf is not an imported logical dependency.

`imports-and-reading.json` pins twelve routed manuals and eleven dependency or
toolchain inputs. The manuals were fully read earlier in this continuous worker
session; this task revalidated their unchanged full hashes and reran routing.
This is revalidation, not a fresh full-reread claim. The safe setup receipt and
independent preflight show a private nonsymlink reflink cache with a distinct
sampled predecessor olean inode. No credentials or claim tokens are included.
The original GridAreaLaw, `.sorry-db` and all pinned dependencies stay unchanged.

The parent handles worker mailbox and registry submission. Gemini owns canonical
integration, full integration builds and publication. This worker does not edit
root imports, catalogues, canonical source, or global lifecycle files. The
integrator may add this target to the root imports; no reverse Physics or
Geometry import is introduced.

## Exact validation boundary

The only build attempt ran the wrapper with explicit codex/task/worker identity,
`PHYSPROOF_SESSION_ID` unset and `LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterCoherentRegionInformation
```

The runner snapshots the source before execution and records the exact command,
identity, cwd, source hash, complete raw/wrapper output, timing and actual exit.
Attempt 1 passed with exit 0 on the unchanged first attempted source. There are
no failed attempts and no initial-to-final source delta. All four complete
public declarations, including proof bodies, and all five complete control
blocks remain byte-identical. Source snapshots and preservation hashes are
retained. No delta artifact is needed because the source never changed.

Final source SHA-256:
`9eb2235de476a32a2ba35942836227b2a10da966dcc5963172ffdac56991ec46`
(149 lines).

Final raw log SHA-256:
`b005689f1f22349573b6c786a756ea65620d100e811b6fae152d5858c7d162ec`
(2,313,344 bytes).

The targeted wrapper passed 18,420 jobs; the actual own leaf compiled in
21 seconds. Four exact-name checks and pure-kernel guards were accepted, and
all four explicit axiom reports list only `propext`, `Classical.choice` and
`Quot.sound`. Own warning/error counts are zero. The ordinary project budget
was retained, with no heartbeat/trust/linter override, new admission, new
axiom, or `native_decide`.

Complete raw/wrapper/runner logs are stored with
lossless gzip. `compression.json` records original and stored hashes, sizes,
exact roundtrips and trailing-whitespace preservation. The target excerpt is a
reading aid; the complete raw output is authoritative. The owned-file manifest
covers the source and every owned META file, excluding only itself.

Evidence grade: author targeted incremental compilation from a private seeded
cache, plus independent complete-source and observed-author-build reviews.
This is not independent clean replay, external-kernel replay, canonical
integration, deployment or public readback. Worker submission, canonical
integration and publication remain separate boundaries.

Parent, loop_review and maximal_cut each accepted the unchanged source and
observed author build. Their exact private receipts are copied without changes
and indexed by `reviews.json`, all bound to the same source and raw log.

Signed source commit: `3a57a644e8e3f09d5d792b78f4d63e514b2e1cc1` (signature status `G`). Normal
hooks passed; the catalogue advisory is preserved in the hook log. No catalogue
edit or signing/hook bypass was used.
