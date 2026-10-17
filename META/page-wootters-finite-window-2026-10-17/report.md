# Finite-window sequential clock probabilities

Author: Codex finite clock window worker, 2026-10-17.
Task: page-wootters-finite-window-2026-10-17.
Reviewed dependency: page-wootters-two-time-2026-10-17 at
`d96a5a63cf8f2767d92df261b32d028761e827a5`.

The new theory averages the predecessor's actual sequential Born masses on
an arbitrary phase interval `[a,a+L]`. It derives the Fourier boundary terms,
raw population error `9/(32L)`, clock marginal error `1/(4L)`, and a positive
clock mass of at least `(L-1)/(4L)` when `L>1`. The normalized conditional law
then differs from the complete-period law by at most `17/(8(L-1))`. This is a
conservative bound, not an optimal constant. Positive integer complete-period
windows recover the predecessor exactly at every starting phase. All four
raw populations retain the initial selection mass one half.

The new validation bridge provides an inhabited length-32 certificate:
clock mass at least `31/128`, conditional error at most `17/248`, and exact
conditional normalization. A separate short window `[0,pi/4]` at zero delay
has both clock masses positive yet gives conditional probability
`(3*pi+8)/(4*pi+8)>3/4`. Thus positive conditioning mass alone does not justify
replacing a short window with a complete-period average. This control is not
a claim about the actual distribution of the experiment's plate settings.

## Scope and preserved limits

Uniform continuous sampling in dimensionless phase is stipulated. The source
reports random plate choices, which do not establish this particular window
law. No physical-delay calibration, experimental error bar, detector model,
cosmological mechanism or unconstrained GPPT integral cancellation is derived.
The inherited Moreva v1 Eq.11 discrepancy and all earlier empirical admissions
remain unchanged. The source audit identifies the exact primary and supplied
assumptions. Fourteen inherited source/data/root/toolchain/report files are
checked byte-for-byte against the reviewed predecessor.

## Validation and handoff

The frozen target05 check passed 8,314 jobs and all thirteen strict guards,
with zero warnings in the new files. The normal full build-full-01 passed
9,084 jobs with the repository root and both new modules explicitly named;
root lint reported zero errors. No separate preflight was requested or run.
Final source and log bindings are recorded in `validation.json`, the target/full
receipts, `independent-review.json`, and the hashed log archive. These records establish
incremental private-cache wrapper checks and strict axiom-closure checks;
they do not establish an independent clean replay, hosted CI, integration or
publication. The root module remains unchanged. The designated integrator
must preserve dependency order and perform combined landing checks.

Every compiler attempt has a create-only identity, exact source snapshots,
actual wrapper log with exit/target sidecars, and before/after source hashes.
Unsuccessful attempts remain in the archive and local raw copies. The worker
has no assigned session and uses explicit investigation identity with
`LAKE_NO_EMIT=1`; it does not write canonical journals or live stores.
