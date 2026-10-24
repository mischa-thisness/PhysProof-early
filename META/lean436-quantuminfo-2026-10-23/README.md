# Lean 4.36 QuantumInfo dependency handoff

The dependency port is complete at signed public revision
`abd2e3686654ea4790e44209f53e0404e7414c1e` on SourceHut branch
`codex/lean436-compat`. See `final-receipt.json` for exact provenance,
source hashes, scope and validation limits.

All three registered libraries (`QuantumInfo ClassicalInfo StatMech`) pass
wrapper build60: exit0,18,252 jobs. Nine direct PhysProof consumers passed
build54; ClassicalInfo and StatMech passed build55 independently. The build60
tracked Lean sources/pins match the committed revision byte-for-byte.

This is incremental local build evidence, not a clean independent replay or
strict kernel certificate. Existing admissions and the DPI axiom are retained:
62 sorry tokens,1 axiom,0 native_decide after excluding comments/strings.
These are unchanged from the reviewed inherited4.32base. All original
mathematical statements remain; compatibility exceptions and source reviews are
listed in the final receipt. Earlier failure logs and partial receipts remain
as historical evidence.

The PhysProof coordinator must pin the final dependency and validate the parent
project. This worker did not change main, run lifecycle, or publish a dashboard.
