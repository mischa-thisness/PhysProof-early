# Complementary regional information for the fixed cluster ensembles

The original cluster/partner ensemble on a region A and the coherent plus/minus
ensemble on its complement have dual region criteria. This package proves that
the original pair has unequal actual reduced density matrices on A exactly
when the coherent pair has equal actual reduced density matrices on A's
complement. It also proves an operational disjunction: one of these crossed
ensembles admits an actual binary POVM extracting log 2 nats, while every
finite-outcome POVM on the other ensemble extracts zero classical label
information. Both priors are uniform on Fin 2.

For F=(1,2), G=(1,1), H=(0,1), K=(0,0), the original criterion is
F in A and G in A and (H in A or K in A). This is exactly the negation of
the coherent criterion on A's complement. The proofs use the already-earned
actual density classifications, constructed POVMs and measured-information
laws. No density equality, information conclusion or readout law is a new
hypothesis. The all-finite-outcome quantifier is internal to the operational
statement and universe polymorphic; it is not restricted to a preselected
outcome alphabet. The informative witnesses are concrete binary POVMs.

## Public declarations and controls

There are two public theorems and no new public definitions:

- `threeBoxCluster_complementary_reducedDensity`: original-pair inequality on A
  iff coherent-pair equality on the complement.
- `threeBoxCluster_complementary_information_dichotomy`: the two crossed
  operational alternatives described above, with actual informative witnesses
  and universal finite-outcome zero-information conclusions.

Four inline controls exercise original information on FGH and coherent equality
on its complement; the reverse alternative for FG and its complement; empty
and full region density endpoints; and log 2 information for both ensembles on
the same FGH region. The last control prevents interpreting the result as
same-region exclusivity. The exported operational form is a disjunction, not a
separately exported exclusive-or theorem.

These are separate preparations of two specified finite ensembles, not a
simultaneous measurement. Information is measured in nats, so log 2 is one bit.
No general uncertainty principle, accessible-information supremum, coherent
recovery, quantum error correction, Hamiltonian gap or area-law result is
asserted. Full-vector normalization and orthogonality come from the actual
predecessor constructions; local reductions may coincide.

## Ownership, base and dependencies

Owned source: `PhysProof/Targets/GridThreeBoxClusterComplementaryInformation.lean`.
The remaining owned paths are confined to
`META/codex-grid-three-box-cluster-complementary-information-2026-11-04/`.

The exact base is reviewed signed integration
`1ac41d1febefb7fef9dec39e01995bc58bbd1827`, chosen because it contains both actual
RegionInformation families and their reviewed predecessors. The only new imports
are the original and coherent RegionInformation target leaves. No Physics,
Geometry or root-import edit is needed. Canonical integration may add this leaf
to the root imports; there is no reverse dependency into Physics or Geometry.

`imports-and-reading.json` pins twelve routed manuals and twelve dependency or
toolchain files. The manuals were fully read earlier in this continuous worker
session and their current full hashes were revalidated; this is not a claim of
fresh full rereading. `protected-inputs.json` binds the unchanged original
GridAreaLaw, `.sorry-db`, root imports and toolchain/manifest to the base.
The cache receipt records a private nonsymlink reflink copy under the stopped
seed's shared build lock, a distinct sampled olean inode, and successful worker
setup. No claim token or credential is included.

The parent handles worker mailbox and registry submission. Gemini owns canonical
integration, full integration builds and publication. This worker does not edit
canonical source, catalogues or global lifecycle records.

## Exact validation and attempt boundaries

Every attempt used explicit codex/task/worker identity, an unset
`PHYSPROOF_SESSION_ID`, `LAKE_NO_EMIT=1`, and the required wrapper:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterComplementaryInformation
```

The runner snapshots source before execution and records the complete raw and
wrapper outputs, actual exit, identity, cwd and timestamps. Attempts 1 and 2
both failed with exit 1: one empty/full control could not convert the dependent
matrix type indexed by the complement of the full region into the empty-region
type. Both public theorem guards passed, but neither attempt passed the complete
package. Their exact snapshots, outputs and failed boundaries are retained.

Attempt 3 passed with exit 0. Its endpoint control uses the already-proved
coherent empty-region classification directly. Both complete public theorem
declarations, including proof bodies, remain byte-identical to attempt 1. All
four control headers are byte-identical; only the third control's proof changed.
The other three complete controls are byte-identical. The exact delta and the
statement-preservation receipt retain this distinction.

Final source SHA-256:
`a8335de931f51d50d2c8a4387607d76a7b2cd998e9c8d2338d8da71c0ee7eb02`
(148 lines).

Final raw log SHA-256:
`71def7a69c388ac7f86fedec91b3fd6df5e523ce7fbd95bd6e28539db4126c1a`
(2,369,316 bytes).

The final targeted wrapper completed 18,432 jobs; the own leaf compiled in
2.7 seconds. Both exact-name checks and pure-kernel guards passed. Both explicit
axiom reports contain only `propext`, `Classical.choice` and `Quot.sound`. Final
own warning and error counts are zero. The ordinary project budget is retained;
no heartbeat, trust or linter override, new admission, new axiom or
`native_decide` is introduced.

Complete raw, wrapper and runner logs and the exact source delta are preserved
with lossless gzip. `compression.json` records raw/stored hashes and sizes,
roundtrip equality and preserved trailing whitespace. The final target excerpt
is a reading aid; the complete raw output is authoritative. The owned-file
manifest covers the Lean source and every owned META file, excluding only
itself.

Evidence grade: author targeted incremental wrapper compilation from a private
seeded cache, plus independent complete-source and observed-author-build reviews.
This is not independent clean replay, external-kernel replay, canonical
integration, deployment or public readback. Source review, worker submission,
canonical integration and publication remain separate boundaries.

Parent, loop_review and maximal_cut each accepted the final exact source and
observed author build. Their private receipts are copied byte-exact and indexed
by `reviews.json`, with the same source and final raw-log bindings.

Signed source commit: `90b220d5deffe50f7326201eded9fdae20c2f562` (signature status `G`). Normal hooks
passed; the unstaged catalogue advisory is retained in the hook log. No
catalogue edit or hook/signing bypass was used.
