# Exact region distinction for the coherent cluster combinations

For the actual normalized coherent plus/minus vectors, reduced density
matrices differ on a region A exactly when A contains F=(1,2), G=(1,1), or
both H=(0,1) and K=(0,0). The inclusion-minimal distinguishing regions are
precisely the singleton F, singleton G, and the pair HK. Spectator sites may
be included arbitrarily; their state amplitudes remain the fixed zero values
of these concrete vectors.

The actual vector definitions first yield the two-branch expansions
sqrt(1/2)(b0+b1) and sqrt(1/2)(b2-b3). Their complex expectation formulas are
proved without any operator Hermiticity premise. A singleton diagonal
indicator has expectations one/zero at F or G. A sparse exchange on HK has
expectations plus/minus one. These actual supported observables distinguish
the corresponding reduced matrices through the proved local trace identity.
The sparse HK witness is not claimed to be a unitary on unused configurations.

For the opposite direction, the two six-site complements of F,G,H and F,G,K
have equal reduced matrices. Omission of H or K kills each within-state cross
term, while omission of F and G makes the two diagonal restrictions agree.
Actual support extension and trace duality transport reduced-matrix equality
to smaller regions. Together these arguments establish both directions of
the criterion. Minimality quantifies over every strict subset; it is not just
a list of small witnesses.

This is an exact fixed-pair density-matrix classification. No entropy
monotonicity, assumed marginal equality, measurement conclusion, approximate
state, recovery-map, or general quantum error-correction premise is used.
There is no theorem counting regions and no all-region POVM construction in
this leaf. Planning arithmetic checks are not represented as Lean evidence.

## API and actual controls

Two public theorems, with no new public definitions, are exported:

- threeBoxClusterCoherent_reducedDensity_ne_iff.
- threeBoxClusterCoherent_minimal_distinguishing_iff.

Both have exact-name checks, pure-kernel guards and explicit axiom reports.
Four inline control bundles give: F/G singleton distinction together with
H/K singleton equality; genuine size-two HK minimality; equality on both
six-site regions including all spectators; and full-grid distinction versus
empty-region equality. The actual normalized vectors come from the reviewed
CoherentPair leaf; there are no state hypotheses that could make these
controls vacuous.

## Dependencies and ownership

The base is fresh fetched origin/main
008fad11872b7399cf7f4014f07007232fdf9666. The only imports are CoherentPair,
GridLocalExpectations and GridLocalSupport, all already present at that base.
There is no dependency on the unlanded CoherentReadout or on the original-pair
RegionClassification theorem. The small private support/trace restriction
proof follows the reviewed original-pair template; its exact external source
hash and read-only origin are recorded in template-attribution.json.

The twelve routed manuals were revalidated against hashes from full readings
earlier in this continuous worker session. This is not a fresh full-reread
claim. Nine source/dependency/toolchain pins are retained. Parent supplied the
exact path claim and private nonsymlink reflink cache under the completed
seed's shared lock. The safe setup receipt and an independent distinct-inode
readback are retained. No credentials were copied into evidence.

Only this new target and its META directory are owned. Root imports,
predecessors, original area-law source and catalogues remain unchanged. Parent
handles worker mailbox and registry submission; Gemini owns canonical
integration and publication. The target must not be imported back into its
ancestors, including GridIsoperimetry.

## Attempt boundaries and validation

Every attempt ran the targeted wrapper:

`bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterCoherentRegionClassification`

Identity was codex, this exact investigation, worker role, LAKE_NO_EMIT=1,
with PHYSPROOF_SESSION_ID unset. The ordinary 500,000-heartbeat budget was
retained. No new axiom, source admission, native_decide or budget override
was introduced.

Attempt 1 FAILED (exit 1). The private witness simplifier expanded exterior
quantifiers before using their finite equivalences, and a private diagonal
identity attempted an unsupported reverse definition simplification. These
errors propagated to both public kernel guards. Six own warning lines,
including five long-line reports, are retained. Attempt 2 FAILED (exit 1):
direct rewriting of exterior predicates met dependent Decidable motives,
and the private diagonal identity still needed explicit restricted
coordinates. Its one unused-simp warning is retained. Neither failed source
is validated by the later success.

Attempt 3 PASSED (exit 0): 18,416 jobs, actual own leaf compilation 4.3 seconds,
two checks/guards/complete explicit standard-trio reports, all four controls,
and zero own warnings or errors. The axiom reports contain only propext,
Classical.choice and Quot.sound. Historical dependency diagnostics remain
separate in the full raw log.

Final source SHA-256:
44587d831729e8a377310305bb7e5b2fe1763f4fb3cca440ea22fa9ca7c66a9e.
Final raw log SHA-256:
7b5d8909249e53ad6eb3f156c375feb347a07326d3f54e7bb13e869c4b11bedc.

Both complete public declarations, including proof bodies, and all four
complete controls are unchanged after whitespace normalization. The main iff
declaration is byte-identical; the minimality declaration and two controls
have line wraps. The private helper changes resolve elaboration of the same
finite witnesses and diagonal identities. The public docstring now specifies
arbitrary inclusion of spectator sites. No statement was weakened.

Every exact attempt snapshot, complete raw log, wrapper stream, actual exit
sidecar and source/identity receipt is retained, including failures. Lossless
gzip metadata records raw/stored hashes, sizes, exact roundtrips and preserved
trailing whitespace. The plain final-target excerpt is only a reading aid.
The full owned-file manifest excludes only itself and includes the signed
source commit receipt once created.

The evidence grade is author targeted incremental compilation from a private
seeded cache, plus independent source/delta and observed-author-build reviews.
It is not independent clean replay, external-kernel verification, canonical
integration or publication.

The normal signed source commit is `8972e9f11c88c0f254651be960fa70b68deba84a` (signature G). Normal hooks
passed. The catalogue guard emitted its standard new-leaf advisory and did
not regenerate or change the working catalogue. Hook output is retained
separately from Lean diagnostics; no bypass was used.
