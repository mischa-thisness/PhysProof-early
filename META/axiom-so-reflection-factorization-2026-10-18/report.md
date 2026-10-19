# SO reflection factorization support

This worker builds the concrete Euclidean isometry/matrix bridge and reflection factorization needed for the SO(n) simplicity attempt. No session is assigned; no canonical lifecycle or publication was run.

The bridge checkpoint passes the wrapper target build: 8,267 jobs. All eight transitive pure-kernel assertions in the source pass. It transports orthogonal matrices to Euclidean isometries and back, preserves determinant, constructs determinant-one matrices, and proves that a nonzero-normal hyperplane reflection has determinant -1 and squares to identity. The zero-normal reflection is identity.

Builds 01 and 02 retain the failed elaboration evidence; build03 resolves them. The source imports only SpecialOrthogonalGroup and Mathlib support, avoiding a SOConnectivity import cycle. The next step is Cartan–Dieudonne factorization with nonzero normals and even length. This checkpoint retires no axiom.
