# Integration followup to the relocation review

The first isolated checkout run at `d682bab15` failed the orphan-module gate:
`PhysProof.Computable.HydrogenDiracEnclosure` was compilable but no longer
reachable from the umbrella import. The root now explicitly imports this
published compatibility path. Its implementation remains in Validation and
no theorem signature or body changed. The failed receipt is retained separately.

The dashboard freshness pipeline also rejected a stale Omnibus artifact after
byte-identical source regeneration. Lake had reused the content-identical
artifact, while the publication guard required the compiler timestamp to follow
the source timestamp. The generator now writes `Omnibus.lean` only when its
contents change. The stale artifacts were removed and actually recompiled;
neither the timestamp check nor the architecture policy was weakened.
The unchanged-source generation check and the final build receipts are separate
records. The new local full-build receipt uses `integration/`, preserving both
earlier receipts and their logs.
