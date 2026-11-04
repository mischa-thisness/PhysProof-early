# One classical bit on qualifying cluster regions, zero information outside

The actual reductions of the normalized orthogonal cluster/partner vectors
form a two-label ensemble with a uniform prior. On a region containing F=(1,2),
G=(1,1), and at least one of H=(0,1) or K=(0,0), the existing constructed
binary POVM extracts exactly log 2 nats, or one classical bit. Outside that
criterion, every local POVM with any finite outcome type extracts zero label
information.

The positive result starts with the actual deterministic Born laws of the
specified region POVM. They earn weighted success one; the proved
perfect_readout_state bridge identifies its actual classical record state.
The existing cq saturation theorem and orthogonal coordinate records then
give uniform prior entropy, log 2. The negative result first obtains equality
of the actual reduced matrices from the exact region classification. Equality
of the normalized MStates makes the ensemble constant, and the existing
identical-records information theorem applies to any finite-outcome POVM.
There is no desired information equality among the hypotheses.

The existing measuredInformation_shannon theorem identifies this quantity
with Shannon mutual information of the actual Born joint law. This is
classical information about the equiprobable label. It is not a claim about
quantum entanglement entropy, a supremum defining accessible information,
coherent recovery, or quantum error correction. Qualifying regions admit an
informative POVM; they do not make every POVM informative.

## API and controls

One definition and two theorems are exported:

- threeBoxClusterRegionEnsemble: the actual two reduced density states.
- threeBoxClusterRegionReadout_information: log 2 for the specified constructed
  region POVM under the exact site criterion.
- threeBoxCluster_measuredInformation_zero_of_not_criterion: zero for every
  finite-outcome POVM when the criterion fails.

Each has an exact-name check, transitive kernel guard and explicit axiom
report. Four inline controls give log 2 on FGH, log 2 on FGK, zero for every
finite-outcome measurement on the seven-site complement of H/K (with card 7),
and zero for the one-outcome uninformative POVM on qualifying FGH. The latter
explicitly distinguishes existence of informative readout from a claim about
all measurements.

## Dependency and ownership

The exact reviewed submitted base is RegionReadout tip
10c892a632b4d40088b05410985d781e773fc5d9. The only source import is
GridThreeBoxClusterRegionReadout. Its closure already supplies all information
APIs; no generic bridge, extra import, or dependency merge was introduced.
The twelve routed manuals were revalidated against their earlier full-reading
hashes in this continuous worker session. This is not a new full-reread claim.
Twelve source/dependency/toolchain hashes are pinned in imports-and-reading.json.

Parent supplied the atomic claim and private reflink cache under the completed
seed's shared lock. Safe setup metadata and independent base/cache/inode
readback are retained. Only this target and its own META directory are owned.
Root imports, predecessors, catalogues and original area-law source remain
unchanged. This target is suitable for a root import; it must not be imported
back into its ancestors, including GridIsoperimetry. Parent handles the worker
mailbox and registry submission. Gemini owns canonical integration and
publication.

## Build and evidence

The original complete 117-line draft passed the first targeted wrapper. A
subsequent two-line header clarification received its own final targeted build:

`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterRegionInformation`

The explicit identity was codex, this investigation, worker role,
LAKE_NO_EMIT=1, with PHYSPROOF_SESSION_ID unset. The ordinary 500,000-heartbeat
budget was retained. No new axiom, admission, native_decide or budget override
was introduced.

Attempt 1 PASSED with actual exit 0: 18,410 jobs, own leaf 12 seconds, all three
checks/guards/explicit reports and all four controls. The reports contain only
propext, Classical.choice and Quot.sound. There were zero own warnings or
errors. The actual leaf invocation is in this worker's source tree;
historical dependency diagnostics and paths remain separate cache evidence.
There were no failed attempts in this task.

Attempt 2 also PASSED with actual exit 0: 18,410 jobs, own leaf 12 seconds,
all three checks/guards/complete standard-trio reports, all four controls, and
zero own warnings or errors. The only source change clarifies that the full
cluster/partner vectors are orthogonal; their local reductions need not be.
All public declarations, proof bodies and complete controls are byte-identical.
The first attempt remains successful evidence for its exact earlier source.

Source SHA-256:
`ac1fa526ba099ee60062737a8a2315f849129d70c323ebda9032d62e69b273ba`.
Raw build log SHA-256:
`9b2ec285ad8efd0039d14093e5442bc9f12ea4123a4b99770824771ba04588e3`.

Both exact source snapshots, actual exit sidecars, input/identity receipts,
raw logs and wrapper outputs are retained, together with the complete delta. Lossless gzip records original/stored
hashes and sizes, exact roundtrips and trailing whitespace. The plain target
excerpt is a reading aid, not the full log. The full artifact manifest covers
every owned source and META file except itself.

Evidence is author targeted incremental compilation with a private seeded
cache, plus independent source review and observed author build review. It is
not independent clean replay, external-kernel verification, canonical
integration or public deployment. Final reviewer bindings are recorded in
reviews.json; source and final commits are recorded separately in the handoff.

The normal signed source commit is
`633f316b3919ca44393517aa40b7f97a7a48b497` (signature G). Normal hooks
passed; the catalogue guard emitted its expected advisory for a new Lean leaf
and explicitly left the working catalogue unchanged. No bypass or catalogue
regeneration was used. The source-hook output is retained separately from
Lean diagnostics.
