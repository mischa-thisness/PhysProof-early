# Independent review of the additional local calculations

Reviewer: **Codex / GPT-6-Astra**, a separate subagent of the local evaluation,
2026-10-17. This is an independent implementation and scientific review by
the same model family, not a different foundation model or external human
review. The original four-problem submission is preserved at
`c716317c87483a64d8ef8605bddb2383d7e3c105`; this supplement adds evidence.

The reviewed parent implementation is
`META/theophyseval-gpt6-2026-10-17/local_calculations.py`, whose initial bytes
had SHA-256 `77c9571ec635392766013d2c28012dcc6b03048a007e96e77d898a7a693b702f`.
The fresh review execution logs record the source hash they actually read.
No hidden answers, benchmark grading specifications or official verifier
outputs were read. Matrix entries and signs were visually compared with
[arXiv v1](https://arxiv.org/pdf/2610.16733v1), pages 21–23 and 46.

## Findings

The numerical Hamiltonian, Chern convention, positive gaps and numerical
near-horizon branch agree with the public prompts. Independent numerical
checks support the parent results to much better than the requested gap and
coordinate precision. There are three reporting boundaries:

1. Six middle-band double eigenvalues have an exact algebraic certificate;
   the claim that no other nodes exist remains a numerical search result.
2. A5c additionally asks whether p6 forces the nodes onto Gamma–M lines. The
   answer is **0, accidental within the ansatz**. p6 contains translations
   and rotations but no mirrors, and a generic point of a Gamma–M line has
   no line-fixing symmetry that pins a crossing there. The parent JSON
   inspected initially omitted this requested classification.
3. A11a's numeric example sets k=3 and ktilde=2 after specifying both in
   {-1,0,1}. The extension to real curvature coefficients must remain explicit.
   The original three-hole prompt also requires an explicit prior convention
   before its expected payoff is well-defined; see the final section.

## Matrix and loop audit

Every entry of the six-band matrix was checked visually, including the
oriented wraparound `h16=t_h exp(-i phi)` and `h61=t_h exp(+i phi)`.
`band_review.py` independently constructs the complete literal matrix,
rather than reusing the parent's edge-list constructor. At 100 random
(u,v,phi) probes, the two constructions differ by at most 4.01e-16.

Let

`a = acos(-144995789/709956025)/(2 pi) = 0.282734858030223`.

The six explicitly tested points are

`(0,a), (0,1-a), (a,0), (a,1-a), (1-a,0), (1-a,a)`.

At all six, the middle eigenvalues equal `19/73` to within 9e-16 in double
precision. Separate 1024-point counterclockwise loops of fractional-coordinate
radius 0.0015 give band-3 Berry phase pi modulo 2pi. The minimum gap between
band 3 and either neighboring band on these loops is at least 0.0036842493,
and the minimum modulus of adjacent eigenvector overlaps is at least
0.9999787623. Thus the loops avoid the crossing itself and have no nearly
singular numerical link.

The reciprocal basis has positive determinant, so increasing u then v agrees
with counterclockwise physical momentum orientation. Any overall Berry-phase
sign convention would leave pi modulo 2pi unchanged in this particular test.
These loop checks are numerical evidence, not a formal topological proof.

## Exact middle-band eigenvalues

The fixed-energy determinant found by the parent is useful, but a squared
zero as a function of momentum alone does not prove that two eigenvalues
coincide: one eigenvalue could have a quadratic zero. The parent separately
checked the energy derivative. The independent review strengthens this to an
entire characteristic-polynomial identity.

Let `q(z)=709956025 z^2+289991578 z+709956025`. Its roots lie on the unit
circle and obey `cos(2 pi a)=-144995789/709956025`. In the quotient by q,
the characteristic polynomial on each of the three slices
`(P,Q)=(1,z), (z,1), (z,1/z)` is exactly

```
det(e I-H) = (73e-19)^2 Q4(e) / 11822986428828125000

Q4(e) = 2218612578125000 e^4
      + 1154894218750000 e^3
      - 13779297716718750 e^2
      - 3422641054028400 e
      + 20659484615601483.
```

The exact rational Sturm root count gives two roots of Q4 below 19/73 and
two above it, and `Q4(19/73)=18865759578082533`, which is nonzero. Therefore
the double eigenvalue at 19/73 is exactly the middle-band pair, not another
pair of bands. Both unit-circle roots of q on each of the three slices give
the six points listed above. This is exact symbolic algebra executed by
SymPy; it is not a Lean-kernel certificate.

`symbolic_six_nodes.py` reproduces the quotient reduction and Sturm counts.
`symbolic_band_review.py` also checks that the characteristic polynomial and
its first energy derivative vanish at 19/73, while the second derivative
does not vanish. No statement about the absence of further crossings away
from these slices follows from these calculations.

## Chern number and gaps

The parent's forward-overlap determinant links and plaquette orientation
match the sign convention printed explicitly on page 23. Accordingly, the
reported occupied-band Chern number is **+3**. Time reversal gives -3.

As an independent method, the review differentiates the Hamiltonian phases
analytically and integrates the interband Kubo curvature for the three
occupied states, using the prompt's forward-overlap sign:

`F_uv = 2 Im sum_(n occupied,m empty)
 <n|d_u H|m><m|d_v H|n> / (epsilon_n-epsilon_m)^2`.

The midpoint-grid integrals converge as follows:

| Mesh | Chern integral |
|---|---:|
| 201 x 201 | 3.0386250563715285 |
| 401 x 401 | 3.0002378742766034 |
| 801 x 801 | 2.9999999330891156 |

The coarse-grid error is retained. Quantization in the parent's lattice-link
method alone would not show integration convergence; the distinct curvature
calculation independently resolves the same invariant.

Independent one-dimensional minimization on a symmetry line gives
`Delta_dir=0.012279019620337228` and
`Delta_ind=0.011960365443495824`. These agree with the parent's separate
full-cell differential-evolution results to about 2e-15. The conduction-band
minimum and valence-band maximum occur at distinct coordinates, so the
direct and indirect gaps are correctly distinguished. Symmetry-line
minimization corroborates the parent's found extrema; it does not by itself
certify that no lower off-line extremum exists. Positivity is supported by
the converged full-cell searches, not interval bounds.

## Near-horizon signs and flat branch

Writing x=R^2 and B=V_BH, the generalized equations consistent with the
prompt's starting equations are

```
d_i V + d_i B / R^4 = 0
V - 2 ktilde/R^2 + B/R^4 = 0
2 k/L^2 = V - B/R^4
k/L^2 = V - ktilde/R^2.
```

The last equation, kept without division by k, is valid for k=0. For k!=0,
`L^2=k/(V-ktilde/x)` is positive precisely when k and the denominator have
the same sign, with x>0 solving `V x^2-2 ktilde x+B=0`. For k=0, it instead
requires `V=ktilde/x`; L is not determined by that zero-curvature equation.
For k=-1 and ktilde=1 it reduces to `L^2=R^2/(1-R^2 V)` as required.

Under the explicitly generalized coefficients k=3, ktilde=2, V=3/4, B=1,
the positive dS-like branch has
`R^2=5.070367516975993`, `L^2=8.437601569801833`, hence
`R=2.25174765837027`, `L=2.9047549930763235`. The other positive R^2 root
gives negative L^2 and is unsuitable for this k>0 branch. For nonunit k,
ktilde these L and R are metric scale parameters with curvatures k/L^2 and
ktilde/R^2, not the conventionally unit-normalized curvature radii. The
parent calculation correctly labels itself algebraic rather than a new
Einstein-equation derivation.

## Three-hole prior clarification

Appendix A.2.4 specifies distinct occupied holes and that each player knows
only their own position. It does **not** specify a random placement process
or a common prior. The 2/3 versus 1/3 expected-payoff result in `report.md`
uses symmetric initial ignorance: conditional on one's own hole, each of
the other two holes is equally likely to contain the opponent. This is a
natural label-symmetric convention, not an explicit datum in the prompt.

In particular, the lower-bound proof uses equal posterior weights after
surviving the first strike. It is not a pointwise guarantee for every fixed
hidden placement against every possible deterministic opposing policy: a
policy that happens to target Player 1's fixed hole can violate that
pointwise bound. The exact rational certificate establishes the game value
under the stated prior. The published result should retain that qualification
and should not call it an unqualified resolution of every interpretation of
the underspecified initial conditions.

## Retained attempts and reproduction

All scientific inputs came from public prompts. Two failed symbolic-review
attempts are retained rather than erased:

- `symbolic-band-review-first-attempt.log`: an unused exploratory SymPy API
  call raised AttributeError after the determinant/derivative checks. The
  final script removes this unused call.
- `symbolic-six-nodes-first-attempt.log`: the first slice comparison returned
  false because Python division by an ordinary integer introduced a float
  into a symbolic matrix. Sympifying P and Q before construction fixes the
  arithmetic domain. The final log shows all three comparisons true.

Use a separate environment for `review-requirements.txt`. SymPy 1.14.0
requires mpmath<1.4, whereas the original numerical calculation deliberately
records mpmath1.4.1 in `requirements.txt`; both executed versions remain
documented. From this directory, after installing the review requirements:

```sh
python band_review.py --source /absolute/path/to/local_calculations.py
python symbolic_band_review.py
python symbolic_six_nodes.py
```

The scripts write their calculations to stdout. Checked run logs and the
source-bound review receipt are committed with this supplement. The original
receipt remains bound to the original submission and has not been rewritten
to retroactively incorporate this review.
