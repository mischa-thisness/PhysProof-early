# SO reflection factorization support

This worker builds the concrete Euclidean isometry/matrix bridge and reflection factorization needed for the SO(n) simplicity attempt. No session is assigned; no canonical lifecycle or publication was run.

The bridge checkpoint passes the wrapper target build: 8,267 jobs. All eight transitive pure-kernel assertions in the source pass. It transports orthogonal matrices to Euclidean isometries and back, preserves determinant, constructs determinant-one matrices, and proves that a nonzero-normal hyperplane reflection has determinant -1 and squares to identity. The zero-normal reflection is identity.

Builds 01 and 02 retain the failed elaboration evidence; build03 resolves them. The source imports only SpecialOrthogonalGroup and Mathlib support, avoiding a SOConnectivity import cycle. The next step is Cartan–Dieudonne factorization with nonzero normals and even length. This checkpoint retires no axiom.

The factorization checkpoint now passes build06 (8,267 jobs, 16 pure-kernel assertions). Cartan–Dieudonne factors are filtered to remove zero normals, determinant parity proves even length, and pairwise list induction proves that the explicit reflectionPair family generates all SO(n). The faithful isometryHom, determinant-one theorem, and round trip with toSpecialOrthogonal are also proved. This is genuine generation support; the SO(n) normal-subgroup argument remains separate.

The final controls pass build08 (8,267 jobs, 18 pure-kernel assertions). The nonidentity half-turn -I in dimension2 has a factorization of exactly two nonzero-normal reflections; one genuine reflection is excluded from SO(n) by its determinant. The printed axiom closure of reflection-pair generation contains only propext, Classical.choice and Quot.sound. All four scoped honesty scans have zero findings in the owned module; existing findings in unrelated base modules are preserved in the audit JSON. No normal-subgroup simplicity axiom is counted retired by these results.
