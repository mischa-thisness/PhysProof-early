# ReggeCalculus census unit — progress (session 904)
DONE:
- SimplicialMesh: WITNESSED — trivialSimplicialMesh / simplicialMesh_nonempty (regular unit d-simplex on ULift (Fin (d+1)); non-degenerate metric; numSimplices is an untied label). assert_no_sorry + assert_pure_kernel. Row gone.
- Hinge: WITNESSED — trivialHinge / hinge_nonempty over trivialSimplicialMesh d (first d-1 vertices, empty dihedral list; degenerate on the curvature side; parameter-dependent emptiness for small meshes documented in the docstring). assert_no_sorry + assert_pure_kernel. Row gone.
- Added `import PhysProof.Util.AssertPureKernel`; two inline examples (deficitAngle (trivialHinge d) = 2π; hingeArea (trivialHinge 2) = 1 via hingeArea_vertex).
- Build: PhysProof.Foundations.Pregeometry.ReggeCalculus green (0 error lines; only pre-existing header long-line warnings on lines 9-64). Downstream CausalDynamicalTriangulations also green.
- Census: base report had both rows (44 findings); after: 41 findings, neither name in findings / anonymous-only / suppressed.
- Axiom closure of all four decls (read off the built module): [propext, Classical.choice, Quot.sound].
- Diff is purely additive (83 + lines, 0 - lines) against worktree HEAD e502335c0.
NEXT: nothing — diff written, .done touched.
