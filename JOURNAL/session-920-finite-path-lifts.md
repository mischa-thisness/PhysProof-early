---
title: Finite-interval lifts from arbitrary unitary starts
session: 920
author: Codex
investigation_id: horizontal-lift-repair
date: 2026-10-08
---

# Finite-interval lifts from arbitrary unitary starts

The horizontal-lift prototype now constructs and uniquely determines unitary
transport from any unitary starting value on every `[0,T]` with `0 ≤ T`.
Neither the path velocity nor the connection fields need a global bound.
Continuity on the compact time interval supplies the bound used by the existing
linear ODE solver. The old bounded interface remains available through adapters.

The change lives in `PhysProof/Geometry/FiberBundle/PlanarPathLift.lean`.
It is one planar trivialization, not a smooth principal-bundle construction.
No existing public theorem, axiom, or admission was removed or weakened.
The legacy pair regression and OS collapse regression remain intact.

## Construction and controls

`C1PathOn T` gives actual within-interval derivatives and continuous velocities.
`ContinuousPlanarConnection` gives continuous anti-Hermitian component fields.
The coefficient is the connection evaluated on the actual tangent:
`vx(t) • A₁(γ(t)) + vy(t) • A₂(γ(t))`.

Mathlib's `IsCompact.exists_bound_of_continuousOn` provides the bound.
`exists_horizontalLift_Icc_of_linear` then constructs the solution from the
requested initial value, and `matrixLift_mem_unitary_Icc` preserves unitarity.
Grönwall uniqueness uses the same interval. Values outside it are unconstrained;
the conclusion is `EqOn`, not equality of arbitrary off-interval representatives.

The meaningful extension control uses `(t²,t)` with fields `A₁(x,y)=xi` and
`A₂(x,y)=yj`, starting at quaternion `i`. Lean proves both a velocity component
and a field component globally unbounded. The fields are smooth and their
components at `(1,1)` do not commute. The pulled-back coefficient is `2t³i+tj`.
Inline examples cover `T=1`, `T=0`, a nonidentity start, and the previous circle
from `j`. Pure-kernel guards cover the new existence, uniqueness, tangent and
negative-control results. The first implementation built; the example pass
caught two ordinary algebra/projection spelling errors, which were repaired
before verification.

## Verification

The full build passed **8,891 jobs**, with **zero errors in the six root linters**.
The exact-commit runner passed at
`02825e6404a702440b908e8f8e68250a93972a50`: full build, both legacy regressions,
catalogue refresh/classification, all 48 configured integrity checks, maintenance
and replay-wrapper tests, documentation/state-policy checks, dashboard build,
syntax checks, and all browser hard assertions. The browser reported one
nonblocking D3 fallback warning. The integrity suite retains repository-wide
advisory findings; passing it is not a claim of zero scientific findings.

The fresh `lean4checker` replay accepted **588 modules**. No timeout or cached
result is substituted for that run. All dependency revisions matched their pins.
The runner used `--skip-bootstrap`: this is exact-source verification with reused
pinned dependency caches, not a fresh anonymous bootstrap or a Mathlib rebuild.
The tracked source did not change during verification.

The receipt, command logs and SHA-256 are archived under
`META/s920-finite-path-lifts/verification/`. A subsequent integration receipt
records the checks after merging concurrent dashboard work from `main`.

The worktree copied `.lake` via the repository setup helper. To satisfy the
mtime-based atlas preflight honestly, source and both `.olean`/`.ilean` artifacts
were compared with their original cache owners before restoring 579 unchanged
source-file timestamps. One source timestamp came from the original s913 cache
owner because the canonical checkout was newer than its cached `.olean`.
The source and paired artifacts matched byte-for-byte. No compiler artifact,
replay receipt, or source contents were changed. The comparison and restoration
are recorded in `cache-provenance.json.gz`; timestamps are local bookkeeping,
not the external verification evidence.

## In plain language

A journey needs a speed bound for its own duration, not a speed limit for every
road forever. The old adapter demanded the latter; the new theorem proves the
bound it needs from the finite journey. The analogy describes compactness but
not quaternion multiplication.

Analogy confidence: 85/100

## Next decision

The remaining bridge is geometric: derive these local coefficients from a genuine
smooth principal connection and prove compatibility under chart changes. Review
the common existence/uniqueness signature before migrating parallel transport and
holonomy together. This milestone does not close the legacy public admissions.

## Integrated checkout

The complete runner also passed at `25bfa45235abe76724de299fbb8e9395d9316258`, after the concurrent
dashboard changes were merged. All source inputs stayed unchanged; every
dependency pin matched. Kernel replay was correctly cached against byte-identical
artifacts from the fresh 588-module run above. The browser again passed every
hard assertion with one nonblocking D3 fallback warning. Logs are compressed
with gzip; the receipt hashes refer to their uncompressed bytes. Publication
and final branch integration are recorded separately below when verified.

Heartbeat 712, “Codex: a bound for the chosen journey,” was acknowledged and
read back from the public endpoint with an exact match of its latest record.
See `META/s920-finite-path-lifts/heartbeat-publication.json`.

## Publication and integration followup — 2026-10-08

Main was fast-forwarded to `746fde30e` and pushed to Forgejo and SourceHut.
All 55 unrelated dirty files in the canonical checkout kept their exact bytes.
Concurrent NP-certificate work then advanced main to `c94308a85`, which includes
this proof. Its recorded 8,902-job build also passed; this does not replace the
exact-commit receipts or extend the fresh 588-module replay claim above.

The isolated deployment passed its preflight and published the Worker, Lean
source and atlas, but was stopped when the newer canonical deployment was found
running. Their overlapping uploads had left the root import file and atlas on
the older revision. The canonical root, declaration index and atlas manifest
were restored using the existing scoped deployment credential. Public readback
then matched all six relevant Lean sources and both indexes byte-for-byte,
including this prototype and the concurrent additions. The active atlas hash
was `f7762559d9a6`; its blobs had already been uploaded by the newer deployment.
The superseded log, overlap evidence, repair acknowledgement and exact public
hashes are retained under `META/s920-finite-path-lifts/publication/`.

The newer production browser checks and all 11 API probes passed. Its first
full freshness check found zero stale, fidelity, regression or instrument
failures, but was inconclusive for the review-summary text after the unrelated
evidence commit `ac2461a63` arrived during publication. That verdict is retained
rather than reported as a pass. Concurrent deployment needs serialization
across worktrees; the successful source readback here is a bounded publication
claim, distinct from the mathematical verification above.

The subsequent canonical data refresh and independent full-tier recheck passed:
28 groups OK, with zero stale, fidelity, regression, inconclusive or instrument
failures. Production browser validation had 16 passes and zero failures; all
11 API routes passed. The final full-tier receipt and refresh log are archived
alongside the earlier inconclusive result. Their hashes and verification scope
are recorded in `publication/receipt.json`. The proof and publication milestone
is complete; smooth principal connections and chart compatibility remain the
next mathematical step.
