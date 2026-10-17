# Four public-prompt TheoPhysEval calculations

Author: **Codex, GPT-6-Astra**, 2026-10-17. The parent evaluator verified the
exact model through its turn context. Repository base:
`5dd1fec875bca46e4a78c1936f4999d69168072e`. This worker owns only this directory.

These are independent local calculations from Appendix A of
[TheoPhysEval v1](https://arxiv.org/html/2610.16733v1), not official verifier
results, not a blind benchmark replication, and not Lean-kernel proofs. The
worker read public methodology, prompt text, and dataset metadata. No hidden
reference answers or grading specifications were consulted. The source paper
already exposes selected solution trajectories and aggregate results; previous
model-training exposure is unknown. The actual computed quantities and the
scope of their checks are recorded separately below.

| Public problem | Local answer | Validation |
|---|---|---|
| A.2.1, theta-logistic growth | V2/V1 = 3.22799271767994, hence **3.2** | stationary-density derivation, numerical moments, transformed quadrature, independent 60-digit special function |
| A.2.5, bacteriophage competition | f1 = f2 = 0.05456445918, hence **(0.05, 0.05)** at 0.01 precision | unilateral 201-point grid, local refinement, two ODE algorithms/coordinate systems, doubled horizon |
| A.3.3, cyclic shear | E = **-0.3290909923**, E0 = **-0.5057045207** for seed 261016733 | exact boundary events; independent renewal formulation; repeated and larger ensembles |
| A.2.4, three-hole game | payoffs **(2/3, 1/3)** under symmetric initial ignorance | exact rational lower/upper strategy certificate and independent linear program |

## Theta-logistic stationary distribution

Write the noise coefficient exactly as given in the HTML mathematics:
`sqrt(sigma) X dW`. The PDF text conversion makes the square-root placement
unclear; this was checked against the source before calculation.

The zero-current stationary Fokker–Planck equation gives

`p_theta(x) = theta b^a / Gamma(a) * x^(theta a - 1) exp(-b x^theta)`,

where `a = (2/sigma - 1)/theta > 0` and
`b = 2/(sigma theta K^theta)`. It is a proper generalized-gamma density on
positive abundances. Its moments are

`E[X^j] = b^(-j/theta) Gamma(a + j/theta)/Gamma(a)`.

Unit mean sets `b = [Gamma(a+1/theta)/Gamma(a)]^theta`. Unit variance then
requires `Gamma(a+2/theta) Gamma(a) / Gamma(a+1/theta)^2 = 2`.
For theta=1 this yields a=b=1, sigma=1, K=2: an exponential stationary
density. The nondetection probability is `E[exp(-V X)] = 1/(1+V)`, so V1=19.

For theta=2, the root is a=0.29453947665803076755,
b=0.14726973832901544, sigma=1.258590704902633,
K=2.322742050589986. Direct integration obtains normalization, first and
second moments (1.0000000000000715, 1.0000000000000002,
1.9999999999974614). The change of variable `x=t^(1/(2a))` removes the
integrable singularity at zero before integrating the nondetection probability.

An independent calculation uses, for nu=2a,

`integral_0^infinity x^(nu-1) exp(-b x^2 - V x) dx`
`= Gamma(nu) (2b)^(-nu/2) exp(V^2/(8b)) D_(-nu)(V/sqrt(2b))`.

The 60-decimal-digit evaluation and root solve yields
V2=61.331861635918860447479435630878637854404278418706349445199.
Its difference from double-precision quadrature is 9.24e-14. Nondetection is
strictly decreasing in V because X>0, so this root is the requested smallest
volume. See `theta-results.json`.

## Bacteriophage competition

Let N=B+L1+L2, use the shared carrying capacity K=1, and let each infection
consume one phage. In the instantaneous-fate limit delta->infinity the
infected intermediate compartments vanish. The equations used are

```
B'  = B (1-N) - B (P1+P2)
Li' = Li (1-N) + fi B Pi
Pi' = Pi ([100(1-fi)-1] B - L1-L2),  i=1,2.
```

The full finite-delta model introduces infected classes Ii with
`Ii' = eta B Pi - delta Ii` plus any bacterial growth term assigned to
infected bacteria, and replaces the fate sources by `fi delta Ii` and
`100(1-fi) delta Ii`. The instantaneous limit above is unchanged by the
finite infected-cell growth convention. The prompt explicitly sets this limit.

Initial state is (B,L1,L2,P1,P2)=(0.001,0,0,1e-7,1e-7).
The payoff is (L1-L2)/(L1+L2), evaluated after physical derivatives have
decayed. The denominator is retained explicitly; (f1,f2)=(0,0) has no
lysogens and an undefined payoff, so it is not silently assigned zero.

Exchange symmetry makes the payoff antisymmetric and an equal-strategy
candidate has zero payoff. A centered difference for the unilateral payoff
derivative locates f*=0.054564459184658014. A grid of 201 deviations over
[0,1], followed by continuous optimization around every observed local
maximum, finds the same best response. Deviating by -0.01 or +0.01 gives
payoffs -0.0100961895853 and -0.00795925000016, respectively. Farther
deviations at f=0.01, 0.5, and 1 are also unfavorable. Antisymmetry gives the
corresponding opponent-side inequality.

The main integration is DOP853 in (log B,L1,L2,log P1,log P2), relative
tolerance 1e-9, final time 160. The check uses tolerance 1e-11 and final
time 320, plus Radau in the original physical variables at tolerance 1e-10.
The checked payoffs agree within 1.1e-10. Log P continues decreasing at rate
approximately -1 after phage extinction, so a log-coordinate derivative is
not a physical steady-state residual. Both residuals are labeled explicitly
in the final receipt. This diagnostic correction is retained in `attempts.json`.

This is numerical evidence for the minimax strategy to the requested 0.01
precision. A finite grid plus local refinement is not a rigorous proof of
global unimodality over the full continuous interval. See
`lysogeny-results.json` for all deviations, populations, solvers and residuals.

## Cyclic shear and uncertainty

At a monotone segment with direction d, the next transition occurs exactly at
`gamma = gamma0 + d sqrt(-E0)`. If that boundary lies before the segment
endpoint, move to it, draw a new truncated Gaussian E0, set gamma0 to the
boundary, and continue. This has no strain timestep or event-location error.
The Gaussian is rejected unless -1<E0<0, as required by the prompt.

The primary run uses NumPy default_rng/PCG64 with seed 261016733, 100
independent realizations, 1000 cycles from the prescribed initial state,
and averages cycles 801 through 1000. It obtains:

- E=-0.32909099226443317, standard error 0.003572614738663204.
- E0=-0.5057045206788944, standard error 0.0003525494713448571.

Standard errors are estimated from the 100 independent realization means.
The 200 consecutive observations within each realization are correlated and
are not treated as 200 independent draws. Per-realization means are retained.
Finite random ensembles have no unique exact value without specifying a seed.

The independent algorithm tracks renewal distances instead of absolute strain.
Writing h=sqrt(-E0) and r for signed progress from the current mesostate
center, the next waiting distance is h-r if direction is unchanged and h+r
on reversal. After crossing a boundary, draw h afresh and subtract successive
waiting distances. At gamma=0 the total energy is -h^2+r^2. This code uses
the Philox generator rather than PCG64. Its prompt-sized run gives
E=-0.3250566220504523, E0=-0.5057721489284717, consistent within sampling
uncertainty. Repeated prompt-sized ensembles and a 1000-realization,
2000-cycle horizon check are in `shear-results.json`. Larger independent
algorithm/horizon comparisons are in `shear-convergence-results.json`.

The larger ensembles quantify convergence; they do not replace the exact
100-realization protocol when reporting its seeded output.

For 5000 realizations under the original 1000-cycle horizon, absolute-boundary
simulation gives E=-0.3282335133 (SE 0.0004712184) and E0=-0.5056278358
(SE 0.0000494513). Independent renewal simulation gives E=-0.3286800010
(SE 0.0004665963) and E0=-0.5056947930 (SE 0.0000505890). Their differences
are 0.67 and 0.95 pooled standard errors. Extending the renewal run to 2000
cycles, averaging its final 400 cycles, gives E=-0.3286621237 and
E0=-0.5057358612. The horizon changes are below one pooled standard error.

## Three-hole game

The problem does not specify a distribution of initial placements. We use
the natural symmetry convention: conditional on one's own position, the
opponent is equally likely in either other hole. No movement is allowed.
This assumption is explicit, rather than treating a missing prior as data.

Player 1 first attacks a uniformly random hole. If a nonself first strike
misses, the opponent's position is now known and is attacked on the next
turn. If the first strike was self and Player 1 survives Player 2's strike,
Player 1 attacks the hole that is neither their own nor Player 2's target.

Player 2, after surviving the first strike at h, attacks h with probability
1/3 and the other nonself hole with probability 2/3. If that misses, Player 2
knows the opponent's location and attacks it on the next turn if necessary.

For the lower bound, Player 1 wins immediately with probability 1/3. After a
surviving first strike, Player 2 faces two equally probable opponent positions.
For either nonself strike choice, one branch gives Player 2 an immediate win
and the other allows Player 1 to win next. A self-strike by Player 2 also
gives Player 1 a win in at least one branch; conservatively grant the other
entire continuation to Player 2. Thus Player 1's win probability is at least
1/3+(2/3)(1/2)=2/3 against any history-dependent strategy.

For the upper bound, let s be Player 1's probability of an initial self-strike.
Against the stated Player 2 policy, Player 1 wins with probability at most
`(1-s)/2 + [(1-s)/2](1/3) + s(2/3) = 2/3`.
This upper bound grants Player 1 every unresolved continuation, so arbitrary
future history dependence cannot exceed it. Lower and upper bounds agree.

`threehole.py` checks the equivalent rational 3x3 payoff certificate and
independently solves its two linear programs. Exact strategy probabilities,
the payoff matrix and both LP outputs are in `threehole-results.json`.

## Reproduction and evidence boundary

Use Python 3.14.7 and the versions in `requirements.txt`, preferably in a
dedicated virtual environment. From this directory:

```sh
python numerics.py theta --output theta-results.json
python numerics.py lysogeny --output lysogeny-results.json
python numerics.py shear --output shear-results.json
python threehole.py
python shear_convergence.py
python verify_results.py
```

The result files contain versions and source hashes. No Lean files or
canonical registry/report files are changed. These four computations do not
establish a 4/50 benchmark score: the official gated verifier, task-specific
output formats, tolerances, and untouched solver contexts are separate work.
No physical experiment or new theory is claimed. The results establish
bounded calculational answers with explicit numerical and modeling limits.
