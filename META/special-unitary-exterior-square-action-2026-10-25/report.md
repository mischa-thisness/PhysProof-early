# Native SU(4) exterior-square vector action

This leaf constructs the actual six-dimensional special orthogonal action of native SU(4) on its real exterior-square space. The mixed coordinates are the wedges 03, 13 and 23, so the corrected color/lepton block diag(αh, α⁻³) acts as α⁻²h on the three complex coordinates. The coordinate convention is proved for every native SU(3) element, every unit phase and every vector.

## Ownership and source boundary

The sole writing checkout is the managed worktree `/home/mischa/.codex/worktrees/special-unitary-exterior-square/PhysProof`, branch `codex/special-unitary-exterior-square-action-2026-10-25`. Its exact reviewed predecessor is `8e74b6a39d5a72d1a91c7cdb5f2c9a8c7f26b2df`, used under the coordinator's explicit dependency authorization. The worker remains assigned session 1015. One managed creation request completed before the exact atomic claim and source writes; there was no fallback or duplicate checkout.

The claim covers only `PhysProof/Algebra/LieGroup/SpecialUnitaryExteriorSquareAction.lean` and this META directory. All 2,290 preexisting tracked Lean sources are byte-identical when compared to a pre-edit SHA-256 baseline. No predecessor, original axiom, physics map, root import or foreign-owned source is edited.

## Construction

`compound` is the actual matrix of second minors in the lexicographic wedge basis 01,02,03,12,13,23. The leaf proves its action on alternating two-vectors, identity, multiplication and compatibility with conjugate transpose. An explicit complementary-wedge matrix K satisfies C(A)ᵀ K C(A) = det(A) K for every complex four-by-four matrix A. The finite coordinate identities are proved with ordinary kernel-checked polynomial tactics, with bounded per-declaration heartbeat budgets.

For native SU(4), the compound is unitary and preserves the complementary pairing. These two equations imply commutation with the conjugate-linear real structure w ↦ K conjugate(w). The real-linear embedding of three complex mixed coordinates is

`z ↦ (conj(z₂), −conj(z₁), z₀, conj(z₀), z₁, z₂)`.

Its image is exactly the fixed space, as witnessed by fixedness, an explicit extracting inverse and reconstruction of every fixed vector. Its squared norm is exactly twice the mixed-coordinate squared norm. Thus the unitary compound induces an actual real-linear isometry of the three-complex-dimensional coordinate space. The existing interleaved real coordinate isometry identifies that space with real Euclidean six-space.

The matrix of this real isometry is multiplicative and orthogonal. Joint continuity follows from the actual polynomial second-minor formula and the fixed real-linear coordinate maps. Native SU(4) connectedness, obtained from the reviewed simple-connectivity theorem, makes the continuous orthogonal determinant constant; its value at identity is one. `exteriorSquareAction` therefore bundles the earned continuous homomorphism SU(4) → SO(6), in the existing native matrix and Euclidean topologies.

## Controls and conventions

The nonidentity scalar −I₄ acts as I₆. The scalar iI₄ acts as −I₆. These are computed from the minors, without claiming a full kernel classification.

The continuous balanced circle diag(exp(it), exp(it), exp(−it), exp(−it)) starts at identity and reaches −I₄ at t = π. In the mixed coordinates it fixes the first two complex coordinates and multiplies the third by exp(−2it). The real-coordinate theorem explicitly proves the last-plane rotation through angle −2t. At t = π/2, the actual nonzero vector (0,0,1) is sent to (0,0,−1), proving that the SO(6) action is nontrivial.

The separately defined color matrix diag(αh, α⁻³) is proved to belong to native SU(4). Its mixed action and its actual real six-vector action both equal α⁻²h. This is a compatibility theorem for the separately proposed corrected hypercharge convention; it does not alter either original Pati–Salam or Georgi–Glashow map, and it does not claim the full Spin commuting diagram.

## Validation and attempt record

The final targeted wrapper passed 8,277 jobs with 27 strict guards and six complete axiom reports, all restricted to `propext`, `Classical.choice` and `Quot.sound`. Eight scoped honesty scans report zero findings. There are 37 leaf warnings for unused simp arguments/tactics, long lines and repeated flexible-tactic notices; no checks are disabled. The receipt separately counts 184 inherited warnings. The scoped scanners lack the global degenerate-witness registry, and the orphan-premise scanner excludes 31 data-alias and 22 external-head premise occurrences. The conclusion-to-axiom scanner sees no local axioms; full proof closure is checked by the strict guards. Source-bound diagnostics and scanner results are recorded in the accompanying receipt. Seven attempted sources and complete wrapper logs are retained at a hashed private path. The worker uses a private writable reflink cache, `LAKE_NO_EMIT=1` and two Lean threads. This is targeted incremental validation; independent replay, the combined full build, canonical integration and publication remain separate integrator responsibilities.

## Remaining mathematics and reflection

This result earns the actual vector representation and its decisive coordinate/sign conventions. It does not prove the full SO(6) kernel, an SU(4) Spin(6) lift, surjectivity, a Spin(6) equivalence, the full Pati–Salam Spin(10) map, or an original-axiom retirement. The later lift must compute the Clifford endpoint of the balanced circle to establish its central sign; the vector kernel alone cannot determine that sign. The already proved Spin(4) identification and orthogonal block inclusion remain preserved dependencies for that later assembly.

The main proof effort was earning the real fixed space directly from minors, pairing and Hermitian norm. This avoids assuming the exceptional SU(4)/Spin(6) identification that the construction is meant to support. Most iteration after the algebra concerned Lean's finite vector reductions and scalar/continuity elaboration. Failed proofs remain visible in the attempt record; none was replaced by a weaker theorem or unchecked tactic.
