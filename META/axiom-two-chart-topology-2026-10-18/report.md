# Two-chart simply connectedness support

This worker proves reusable topology for the SU(n) induction. It does not itself
retire the special-unitary axiom or claim that its matrix charts are constructed.
Only `PhysProof/Topology/TwoChartSimplyConnected.lean` and this evidence directory
are owned. The base is fetched `origin/main` at
`738ac9695d006856147b3abe485aed8c36e7ecd3`; no previous worker branches are required.

## Interface

All names are in `PhysProof.TwoChartSimplyConnected`:

- `pathConnected_prod` builds product paths from two path-connected factors.
- `simplyConnected_prod` pairs the two coordinate homotopies.
- `loops_nullhomotopic_of_mem` specializes the proved van Kampen surjectivity
  theorem to one complementary chart and kills the source fundamental group.
- `of_open_cover U V hU hV hcover hUV` proves simple connectedness of the covered
  ambient space, with typeclass assumptions that U and V are simply connected.
  `hUV : IsPathConnected (U ∩ V)` includes nonemptiness. A basepoint in either
  chart is handled explicitly, so no global distinguished-point assumption is
  needed.
- `of_homeomorph_products` transfers simple connectedness through chart
  homeomorphisms to products.
- `preimage_inter_homeomorph f hf U V e he` restricts the first chart to the
  overlap. Its explicit inverse is the inverse chart evaluated at a base point
  in U ∩ V and a fiber point.
- `of_preimage_products f hf U V hU hV hcover eU eV heU hUV` is the intended
  bundle interface. The chart types are `(f ⁻¹' U) ≃ₜ U × F` and
  `(f ⁻¹' V) ≃ₜ V × F`. The first-coordinate identity is
  `∀ x : f ⁻¹' U, ((eU x).1 : Y) = f x`. The U, V, F simple-connectedness
  instances and base-overlap path-connectedness are the remaining hypotheses.
  It does not assume simple connectedness of X or path connectedness of the
  preimage overlap; these are constructed.

## Validation and statement review

The final wrapper command is in `validation.json`; `build06.log` passed 3370 jobs.
All eight public declarations have transitive `assert_pure_kernel` guards. The
headline chart theorem and concrete chart control print only `propext`,
`Classical.choice`, and `Quot.sound`. There are no new axiom or sorry declarations
and no edits to any existing theorem statement. This is a local targeted build,
not a claim of clean kernel replay, full-repository validation, hosted CI, or
publication.

The controls exercise S³ × ℝ and two proper overlapping open rays covering ℝ.
`real_sphere_three_simplyConnected` then exercises the full chart theorem on
ℝ × S³ with those proper open rays and an explicit first-projection chart. This
instantiates the assumptions without replacing the target by a vacuous set or a
contractible fiber. The theorem uses the original ambient topology throughout.

Scoped conditional-form, axiom-discharge, unused-hypothesis and exfalso scans
covered `PhysProof/Topology` using `--root` (which does not write canonical
reports); none reports a finding in the new file. The saved JSON also includes
preexisting findings in other topology files where applicable.

Builds 01–03 are retained failures: they caught missing product path-connected
infrastructure, typeclass transparency for the fundamental-group quotient,
subtype coercion placement, and a tactic that had already closed its goal.
Builds 04–06 passed, with 05 adding the complete chart control and 06 completing
Apache attribution. Failed logs are not success evidence.

## Coordination and integration

The cache was a private COW copy using `scripts/setup-worktree.sh`; validation
records distinct worker/canonical object inodes. The worker used explicit
investigation identity, no assigned session, and `LAKE_NO_EMIT=1`. No lifecycle,
canonical report, main branch, deployment, or external-message operation was
performed. The named Gemini integrator retains integration/publication ownership.

The SU(n) assembly can import this module, instantiate the sphere caps using
`SphereCover.cap_contractible`, and apply `of_preimage_products`. Its independent
obligations remain the actual special-unitary chart homeomorphisms, continuity of
the sphere projection, first-coordinate chart identity, and the sphere-overlap
path-connectedness with the correct dimension. A combined build belongs to the
assembly/integration stage; this leaf is ready to be merged by exact submitted
SHA.
