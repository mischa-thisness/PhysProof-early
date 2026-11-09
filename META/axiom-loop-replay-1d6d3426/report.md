# Source-bound replay of integrated snapshot 1d6d3426

The unchanged full-build wrapper passes, then a forced isolated lean4checker replay reports CLEAN with all1059 PhysProof modules accepted:1058 source leaves and the root. The exact source commit is1d6d342646a9b8c829c40eb39190b1b4d040ea76. Its root transitive project import closure, tracked project source inventory and compiled project module inventory agree exactly. All2660 prior Lean/config/wrapper files match current bytes and exact commit blobs. All ten package revisions remain clean and pinned.

The replay ran2746.745 seconds with two workers on CPUs14–15 and a3600-second timeout. Project compiled-artifact content and dependency-artifact metadata fingerprint f86358986af2e2f51a7b39a25cb89fca61cfc9fc6145749c94ba0aaed73a2821 matches before and after. The private cache is a distinct-inode reflink of the exact integrated-source build; the preceding full wrapper took7.014 seconds. This is fresh execution of the external checker over an incremental full build, not an independent clean-cache bootstrap.

The pinned checker uses its default replayFromImports mode: each project module is checked against imported dependencies. This is not --fresh replay of the entire transitive dependency environment, a second independent kernel implementation, or an axiom-free certificate. Declared project axioms remain declared assumptions. The unchanged envcheck wrapper retains its verdict, not the complete per-module checker stdout. The full wrapper output, verdict output, fingerprints, checker source/binary identity and execution receipts are retained.

The first setup selected nonexistent CPUs24–25 on this0–23 host; taskset failed before entering the wrapper. That failed log/receipt and original setup remain verbatim alongside the corrected second attempt. No Lean source, wrapper, checker, guard or package was changed. This unassigned investigation used LAKE_NO_EMIT=1 and did not run canonical lifecycle.

The newer worker branches after this integrated snapshot are outside this replay. Integration, named-export assumption checks, public deployment and public readback remain separate.
