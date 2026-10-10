# A bounded finite-mass extension of the hydrogen certificate

Author: Codex research agent; session 936; researched 2026-10-10. This is a
research and theorem-design record. No Lean source, generated data, lifecycle
state or publication was changed by this investigation.

The displayed finite-mass terms of CODATA 2022 Eq. (30), applied consistently
to both transitions, lower the calibrated 2S–6P prediction by approximately
**5,145,091.0614 Hz**. They increase the additional correction required by the
observations to approximately **1,067,169,087.2557 Hz**. A cancellation-stable
identity and the repository's existing binding-energy enclosures give the safe
integer bound **−5,145,092 ≤ shift ≤ −5,145,090 Hz** throughout the stated input
boxes. The rational arithmetic check below passed; these new bounds are
**proposed Lean conclusions**, not yet Lean-verified in this research record.

The physical scope is a specified truncation of a finite-mass energy model.
The one-body radial equations do not derive this two-body correction. Its
derivation from a Breit/QED Hamiltonian, and a deterministic bound for all
omitted physical terms, remain separate obligations.

## Sources and conventions

1. [Mohr et al., CODATA 2022, Secs. III.1.1–III.1.3,
   Eqs. (28)–(36)](https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1).
   The inspected formula uses total mass `M = me + mp`, reduced mass
   `mr = me*mp/M`, principal quantum number `n`, and
   `κ = −1, +1, −2` for S₁/₂, P₁/₂, P₃/₂. Its hydrogen expression is

   ```text
   EM = M c² + (f−1) mr c² − (f−1)² mr² c²/(2M)
        + (1−δl0) x² mr³ c²/[2 κ(2l+1)n³ mp²] + …,
   f = [1 + x/(n−|κ|+sqrt(κ²−x))²]^(−1/2),  x = α².
   ```

   The ellipsis matters. Eqs. (32) and (34) additionally describe relativistic
   recoil, with Bethe logarithms and numerical remainder functions. Tables 5–7
   omit the required 6P entries. Tabulated errors are theoretical uncertainties,
   not a proved uniform remainder inequality.

2. [Yerokhin and Shabaev, 2016, Eqs. (1)–(4), (9)–(19)](https://arxiv.org/pdf/1607.00143).
   This original calculation separates Breit recoil from further QED recoil.
   In its notation `M` is the **nuclear mass**, unlike CODATA's total `M`.
   The point-nucleus Breit expectation has the analytic form
   `ΔEL = (me² − εa²)/(2mp)` in units `c = ħ = 1`, at first order in `me/mp`.
   Higher-order numerical calculations cover nS through n=5 and 2P, not 6P.
   “All orders in Zα” therefore neither means all orders in the mass ratio nor
   supplies every state needed here.

3. [Barker and Glover, Phys. Rev. 99, 317 (1955)](https://journals.aps.org/pr/abstract/10.1103/PhysRev.99.317).
   The original abstract describes reduction of a two-fermion Breit-type
   equation and perturbative fine/hyperfine corrections. Only the abstract
   was inspected; this record does not claim a line-by-line audit of that
   derivation. A later original calculation explicitly reproduces the S-state
   order-α⁴ result in [Adkins et al., PRL 130, 023004, Eq. (1)](https://link.aps.org/doi/10.1103/PhysRevLett.130.023004).

4. [NIST, proton–electron mass ratio, CODATA 2022](https://physics.nist.gov/cgi-bin/cuu/Value?mpsme%7Csearch_for=mass+of+proton).
   The recommended value is `1836.152673426`, with standard uncertainty
   `0.000000032`, matching the existing `proton_electron_mass_ratio` input.
   Treating its one-standard-uncertainty endpoints as a deterministic
   conditional box adds no confidence claim or independence assumption.

5. [Maisenbacher et al., 2026, Table 1, Methods and Extended Data Table 1](https://arxiv.org/html/2602.14980v1).
   The recorded optical centroid has already had photon recoil and hyperfine
   corrections applied. The apparatus recoil subtraction of 1,176.03 kHz
   must not be applied again as an internal energy-level recoil correction.
   The paper explicitly describes part of the QED uncertainty as estimated
   from uncalculated terms. Its theoretical 2S–6P recoil and self-energy
   table entries are uncalibrated transition contributions; they cannot be
   inserted directly into the present calibrated residual.

## Algebra in the existing variables

Everything in this section is an algebraic consequence of the displayed model,
with the actual one-body energy `f` supplied by the existing radial derivation.
Define

```text
r = mp/me > 0,       μ = mr/me = r/(1+r),
η = mr/M = r/(1+r)², q = η x/2,
b(N,k) = scaledBinding x N k,       f = 1 − x b,
A(n,l,κ) = (1−δl0)/[κ(2l+1)n³].
```

After subtracting the constant rest energy and dividing by `mr c²`, the
retained model's signed level energy is

```text
ε = −x b − η x² b²/2 + x² A/[2(1+r)²]
  = −x [b + q b² − x A/(2(1+r)²)].
```

Thus the corrected positive scaled binding is
`B = b + q b² − x A/[2(1+r)²]`. The minus sign on the quadratic signed
energy term is essential. The factor is `η=mr/M`, not `me/mp`, when retaining
the CODATA expression without a new mass-ratio expansion.

For the four actual states use

```text
b1 = b(0,1), b2 = b(1,1), p1 = b(5,1), p3 = b(4,2),
p̄ = (p1 + 2p3)/3,
t12 = b1 − b2,              t26 = b2 − p̄,
u12 = b1² − b2²,           u26 = b2² − (p1²+2p3²)/3.
```

The S angular terms vanish. For 6P, the two `A` values are `1/648` and
`−1/1296`, so `(A1+2A3)/3=0` exactly. This cancellation uses the physical
1:2 centroid and signed κ; replacing κ by its absolute value here is wrong.
The angular term therefore contributes to neither transition in this specific
comparison, even though it is not zero in each individual P state.

The retained finite-mass transition ratio is

```text
ρ  = t26/t12,
ρR = (t26 + q u26)/(t12 + q u12).
```

Calibration means using the same common scale for both lines and fixing it
from the corrected first transition. Equivalently, if `S = mr c²/h`, the two
model frequencies are `S x (t12+q u12)` and `S x (t26+q u26)`.
Consequently the second-line change after calibration is `(ρR−ρ)ν12`.
Adding only the raw second-line level correction would omit the calibration
change and give the wrong answer.

A useful exact identity avoids subtracting two nearly equal enclosed ratios:

```text
v = (p1²+2p3²)/3 − p̄² = 2(p1−p3)²/9,
u12 = t12 (b1+b2),
u26 = t26 (b2+p̄) − v,
ρR−ρ = −q [ρ(b1−p̄) + v/t12] / [1+q(b1+b2)].
```

The existing binding bounds give `t12>0`, `ρ>0`, `b1>p̄`, `q>0` and `v≥0`.
Thus `ρR<ρ` follows before any numerical comparison. The `v` term must be
retained: squaring the centroid is not the centroid of the squared energies.

As a cross-check on the physical convention, expansion of the retained signed
energy to first order in `z=me/mp` gives

```text
me [(f−1) − z(f−1) − z(f−1)²/2]
  = me [(f−1) + z(1−f²)/2].
```

This matches the Breit low-energy scalar expression above. It is an algebraic
consistency check, not a formal derivation of its operator expectation value.

## Input boxes, safe bounds and reproducible calculation

Use the existing authored box `x∈[0.0000532513540,0.0000532513549]` and
the explicit mass-ratio box `r∈[1836.152673394,1836.152673458]`.
The first-line box is `ν12∈[2466061413187007,2466061413187029] Hz`.
No second-line frequency is used to set the recoil formula, its coefficient,
or these boxes. The mass ratio is an adjusted reference input, not an
additional independent apparatus measurement newly validated here.

At `α=0.0072973525643`, `r=1836.152673426`, and the first-line central value,
60-digit Decimal evaluation gives these illustrative central values:

| Quantity | Value |
|---|---:|
| η | 0.000544024290349769561525… |
| q | 0.0000000144850151567858724058… |
| ρ | 0.296298049464423754421… |
| ρR | 0.296298047378064090422… |
| Calibrated recoil change | −5,145,091.061418526 Hz |
| Dirac-plus-retained-mass correction relative to 8/27 | 4,318,275,178.892402190 Hz |
| Remaining observed budget | 1,067,169,087.255745959 Hz |

Those decimal evaluations are not certificates. The following separate check
uses exact Python fractions and the already proved uniform bounds from
`HydrogenDiracEnclosure.lean`; no sampling or floating-point root evaluation
enters its final assertion. Decimal rendering of its rational output gives
`[-5145091.105401, -5145091.017881] Hz` when rounded outwards.

```python
from fractions import Fraction as F

class I:
    def __init__(self, a, b=None):
        self.a, self.b = F(a), F(a if b is None else b)
    def __add__(self, o):
        if not isinstance(o, I): o = I(o)
        return I(self.a + o.a, self.b + o.b)
    __radd__ = __add__
    def __neg__(self): return I(-self.b, -self.a)
    def __sub__(self, o): return self + -o
    def __mul__(self, o):
        if not isinstance(o, I): o = I(o)
        v = [s*t for s in [self.a, self.b] for t in [o.a, o.b]]
        return I(min(v), max(v))
    __rmul__ = __mul__
    def __truediv__(self, o):
        if not isinstance(o, I): o = I(o)
        assert o.a > 0 or o.b < 0
        return self * I(1/o.b, 1/o.a)

b1 = I(F(250003328298075030898737, 500000000000000000000000),
       F(500006656596937579770467, 10**24))
b2 = I(F(390631500591095778133, 3125000000000000000000),
       F(25000416037845599205783, 200000000000000000000000))
p1 = I(F(2777799349948197209049, 200000000000000000000000),
       F(13888996749743329877813, 10**24))
p3 = I(F(13888935114314810489069, 10**24),
       F(13888935114316112585629, 10**24))
r = I('1836.152673394', '1836.152673458')
x = I('0.0000532513540', '0.0000532513549')
nu = I(2466061413187007, 2466061413187029)
eta = r / ((r+1)*(r+1))
q = eta*x/2
p = (p1+2*p3)/3
t12 = b1-b2
rho = I(F(29629804946397, 10**14), F(29629804946488, 10**14))
dp = p1-p3
assert dp.a > 0
v = 2*dp*dp/9
factor = (rho*(b1-p)+v/t12)/(1+q*(b1+b2))
shift = -q*factor*nu
assert F(-5145092) <= shift.a and shift.b <= F(-5145090)
print('PASS: -5145092 <= calibrated recoil change <= -5145090 Hz')
```

Combining this with the previous proved additional-budget interval
`[1062022000,1062026000] Hz` yields
`[1067167090,1067171092] Hz` for the remaining correction. A convenient
outward-rounded target is **[1067167000,1067172000] Hz**. This is a
deterministic conditional box, not a new confidence interval.

## Concrete Lean milestone and acceptance conditions

Implement a named **retained finite-mass model**, with its level formula
visible in the type or definition. Do not describe that formula as a theorem
of the existing one-body radial system. Reuse `.energy_eq` and the four actual
polynomial witnesses to obtain `f`, then prove the following new mathematics:

1. Rewrite the retained level model into `scaledBinding` form, using positive
   masses and exact reduced/total-mass definitions. Prove the angular centroid
   cancellation and the variance identity.
2. Derive the transition ratio and the stable difference identity, including
   positivity of the corrected denominator. Derive the negative sign.
3. Prove the safe integer shift bound throughout both parameter boxes and the
   recorded first-line box. A rational interval proposer is acceptable only
   with Lean checking every inequality.
4. Prove the remaining observed budget, then exclusion of this specified
   model fitting both recorded lines with any common positive scale. Preserve
   non-vacuity by constructing a positive scale fitting the first line.
5. Include the new numerical conclusions explicitly in the stronger
   experimental certificate, with the retained-model premise exposed.

The theorem can honestly be unconditional about the **defined mathematical
model**. The claim that actual hydrogen energies equal that truncated model
is a separate physical assertion and is contradicted by these observations.
Neither deriving the new comparison algebra nor citing Eq. (30) discharges
the project's axioms or constructs the Breit/QED operator.

Useful falsifiers and regression checks are concrete: reversing the quadratic
term's sign reverses the predicted shift; using absolute κ destroys angular
cancellation; squaring the centroid drops a positive variance term; leaving
the first-line scale unchanged fails the calibration identity. A new first-line
or mass-ratio input outside its recorded box requires a new enclosure. A model
claim that the omitted calibrated combination has magnitude below 1 GHz is
incompatible with the required budget under the same assumptions.

## Radiative remainder: what can be stated now

No source inspected here provides a mathematically certified, uniform bound
on **all** omitted radiative, recoil and nuclear effects over these input boxes
for all four levels. This is a search finding, not a claim that such a bound
cannot be developed.

[Yerokhin, Pachucki and Patkóš, 2019, Secs. II and IV](https://arxiv.org/pdf/1809.00462)
explain that the allocation between recoil and Lamb shift depends on convention.
Their `M` is nuclear mass. Their numerical uncertainty discussion does not
prove interval bounds, and their focal states are 1S, 2S and 2P₁/₂. It is not
a substitute for a 6P remainder certificate.

[Yerokhin, Harman and Keitel, 2024](https://arxiv.org/pdf/2411.12459)
compute two-loop self-energy nonperturbatively in Zα and extrapolate to
hydrogen; the result changes the earlier accepted value by 2.8 standard
deviations. This is a useful stress test of any proposal to convert a
truncation estimate mechanically into a hard mathematical bound.

The 2026 spectroscopy paper's Extended Data Table 1 assigns the 2S–6P
two-photon contribution `−91497.4 Hz` with QED-only uncertainty `126.4 Hz`,
and radiative recoil `1540.2 Hz` with uncertainty `102.2 Hz`. These are theory
inputs with conventions and estimated uncertainty, not fresh measurements or
formal remainder inequalities. The paper reports strong QED correlation
between the two transitions. Independently adding their published uncertainty
figures would lose that structure.

A useful rigorous bridge can nevertheless expose the missing physics without
fitting it. If omitted transition contributions are `δ12` and `δ26` in Hz,
derive the exact identity

```text
ν12 = S x T12 + δ12,    ν26 = S x T26 + δ26
    ⇒ ν26 − ρR ν12 = δ26 − ρR δ12.
```

For signed omitted level shifts `L1,L2,Lp1,Lp3`, the combination is
`ρR L1 − (1+ρR)L2 + (Lp1+2Lp3)/3`. A shared S-state term `C/n³`
therefore contributes `C(7ρR−1)/8`, retaining its correlation exactly.
Prove the interval propagation theorem from **explicit** supplied bounds on
these quantities, but label it conditional until those bounds come from an
independent analytic or validated numerical calculation. Setting a free `C`
equal to the observed budget supplies a fit and adds no prediction.

## Local provenance

Source inspection occurred at worktree HEAD
`de68c254334d3e39a489594b8641e6aa89f30a95`, with the following file hashes:

| File | SHA-256 |
|---|---|
| `PhysProof/Computable/HydrogenDiracEnclosure.lean` | `2010dd4c195bd984bd67ea1211872c82109120fe910f966671badb40b21f61c4` |
| `PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean` | `04d1b3cc32ff8c52fb4689447184715403ea35355afb254b667986dfb31264d7` |
| `PhysProof/Validation/FundamentalConstantsTest.lean` | `ee33a548d0c77f2467bb885878f9028ad88641c165910135960b2eeecf63ffbc` |

The exact-fraction calculation was executed successfully on 2026-10-10.
Its embedded rerun is independent of Lean's trusted kernel and is a design
check only. No complete source bodies were stored. This extension reuses
existing observations and constants; it should add model comparisons and
derivation depth without increasing the experiment-row count.
