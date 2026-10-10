# Constructed radial polynomial states

Session 936, investigation `hydrogen-correction-bridge`; author: Codex research/proof subagent.

`PhysProof/Physics/Quantum/CoulombDiracPolynomialWitness.lean` constructs all four
`RegularPolynomialLevel` objects required by the hydrogen comparison. The only
physical parameter premises of the four specialized constructors are `0 < a < 1`.
Neither measured transition frequency enters the construction.

| Constructor | State | Radial degree N | Kappa |
|---|---|---:|---:|
| `hydrogen1SLevel` | 1S_1/2 | 0 | -1 |
| `hydrogen2SLevel` | 2S_1/2 | 1 | -1 |
| `hydrogen6PHalfLevel` | 6P_1/2 | 5 | 1 |
| `hydrogen6PThreeHalvesLevel` | 6P_3/2 | 4 | -2 |

The construction uses explicit Laguerre polynomials in `2 lambda X`, verifies
their differential equation by polynomial identities, and transfers that
equation to both coupled radial equations. It proves both degree bounds, a
nonzero upper-polynomial constant coefficient, and a nonzero upper-polynomial
leading coefficient. `finitePolynomialLevel_degree` proves that the upper
degree is exactly N. These are actual solution certificates, not assumptions
that a desired energy has a solution.

The reusable constructor `finitePolynomialLevel` works for N in {0,1,4,5},
positive coupling with `a^2 < kappa^2`, and either N > 0 or kappa < 0. The
zero-degree branch condition is needed; allowing positive kappa at N = 0
would produce a vanishing upper polynomial. Unsupported degrees return zero
from the auxiliary `finiteLaguerre` definition and receive no existence claim.

`hydrogen_four_levels_exist` is the combined non-vacuity theorem. Its inputs
do not include the radial equations or energy formula as hypotheses. Every
constructed object can also use the existing `.energy_eq` theorem, which
derives its energy from its radial equations and coefficient certificates.

## Physical convention and limitations

The radial convention is G = r^gamma exp(-lambda r) p(r),
F = r^gamma exp(-lambda r) q(r), in rest-energy units with the point Coulomb
potential -a/r. The signs and finite-polynomial transformation agree with
[Ciftci, Hall and Saad, Phys. Rev. A 72, 022101 (2005), equations 2.4–2.10 and section 4](https://arxiv.org/pdf/math-ph/0505069).

The Lean result concerns the explicit polynomial radial model. It does not
establish angular separation of the full spinor equation, self-adjoint operator
domains, radial function normalization, or completeness of the spectrum. It
does not derive recoil, radiative, finite-size, hyperfine, or apparatus
corrections. No project physics axiom is discharged by this finite construction.

## Matveev 2013 centroid check

The stored 1S–2S frequency, 2,466,061,413,187,018(11) Hz, is the hyperfine
centroid. Immediately after equation (1), the published paper describes it as
“for the hyperfine centroid computed with the same hyperfine constants as in
the previous measurement”. Figure 3 distinguishes that centroid from the
measured F = 1 to F = 1 hyperfine component.

Primary provenance: [Matveev et al., Phys. Rev. Lett. 110, 230801 (2013)](https://doi.org/10.1103/PhysRevLett.110.230801).
The full text was inspected through the
[published-paper copy uploaded by coauthor Janis Alnis](https://www.researchgate.net/publication/258085880_Precision_Measurement_of_the_Hydrogen_1S-2S_Frequency_via_a_920-km_Fiber_Link).
The APS PDF endpoint was unavailable to the web tool during this check. No
uncertainty model or hyperfine correction was independently re-estimated here.

## Validation

The targeted wrapper build passed with 1,576 jobs. The new module emitted no
warnings. Inline guards accepted `hydrogen_four_levels_exist`,
`finitePolynomialLevel`, and `finitePolynomialLevel_degree` with only standard
Lean axioms allowed; the combined existence theorem also passed the no-sorry
guard. An inline example constructs the positive-kappa degree-five state at
a = 3/5, away from the physical small-coupling input.

The build log and hash receipt are `polynomial-witness-build.log` and
`polynomial-witness-receipt.json`. This is a targeted local build, not the
coordinator's full integration build or independent exact-commit replay.
