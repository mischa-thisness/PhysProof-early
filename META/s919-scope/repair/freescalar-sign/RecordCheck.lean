/- @dashboard
id: free_field
label: Free Scalar Field
phase: 3
difficulty: hard
blocks:
blockedBy: wightman, fock
desc: Free massive scalar field satisfying Wightman axioms — the first complete QFT construction
relevance: THE first verification target. Proving the free scalar field satisfies all Wightman axioms would be the first complete Wightman axiom verification in any proof assistant. Its mass gap is exactly m (the particle mass).
diffRationale: Requires: mass shell measure, one-particle Hilbert space, Fock space construction, Segal field operators, Wightman functions, and verification of all 7 axioms. Hard but known — the construction is standard.
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Free_field
links:
  - Free field (Wikipedia) | https://en.wikipedia.org/wiki/Free_field | wiki
  - Klein-Gordon equation (Wikipedia) | https://en.wikipedia.org/wiki/Klein%E2%80%93Gordon_equation | wiki
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Mass shell (Wikipedia) | https://en.wikipedia.org/wiki/On_shell_and_off_shell | wiki
  - Propagator (Wikipedia) | https://en.wikipedia.org/wiki/Propagator | wiki
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - MeasureTheory.Lp (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Function/LpSpace.html | mathlib
  - SchwartzMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html | mathlib
---
# Free Massive Scalar Field

The free massive scalar field of mass m > 0 is the simplest non-trivial
example of a Wightman quantum field theory. It describes a single species
of spinless, non-interacting relativistic particle satisfying the
Klein-Gordon equation (square + m^2) phi = 0.

This is the first complete QFT construction target: proving it satisfies
all 7 Wightman axioms would be the first complete Wightman axiom
verification in any proof assistant. While the result is standard in
textbooks, the formalization requires substantial infrastructure: Fock
space, mass shell measures, operator-valued distributions, and spectral
analysis of the free Hamiltonian.

## Construction pipeline

1. **Mass shell:** Omega_m = {p in R^4 : p_0 = sqrt(|p|^2 + m^2), p_0 > 0}
   with Lorentz-invariant measure d Omega_m = d^3 p / (2 omega_p).

2. **One-particle space:** h = L^2(Omega_m, d Omega_m) -- square-integrable
   functions on the mass shell.

3. **Fock space:** F_+(h) = bosonic Fock space over h.

4. **Field operator:** phi(f) = a(f_tilde) + a^dagger(f_tilde) where
   f_tilde is the inverse Fourier transform of f (Mathlib kernel
   e^{+2 pi i <x, xi>}) evaluated on the forward mass shell xi = (omega_p, p).
   This is the Segal quantization of the classical field. The sign is the
   s919 repair: with it a time shift by t multiplies f_tilde by
   exp(+2 pi i t omega_p), so time translations have POSITIVE energy
   (`massShellRestrictionFn_timeTranslation`). Until s919 the forward
   transform was used, which gave exp(-2 pi i t omega_p) and made the
   free-scalar axiom family jointly inconsistent (kernel-checked record:
   `FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`).

5. **Hamiltonian:** H = integral omega_p a^dagger(p) a(p) d^3p / (2 pi)^3.
   Spectrum: sigma(H) = {0} union [m, infinity). Mass gap = m.
   In this file's formal convention (Mathlib's 2 pi-normalised Fourier
   kernel) the time-translation generator acts on one-particle states as
   2 pi omega_p. In the intended model its spectrum is therefore
   {0} union [2 pi m, infinity) and the sharp gap is 2 pi m, so
   `hasMassGap m` stays satisfiable but is not sharp. Kernel-checked: the
   one-particle lower bound Re<P0 psi, psi> >= 2 pi m |f_tilde|^2
   (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`). The rest is the
   standard computation.

## Main theorems

- `freeScalarField`           : WightmanTheory construction (sorry'd fields within)
- `freeScalarField_isWightman` : PROVED (modulo massShellRestriction_nonzero)
- `freeScalarField_massGap`   : the mass gap equals m (sorry'd)
- `freeScalarField_twoPoint`  : 2-point function = Pauli-Jordan propagator (sorry'd)

## Sorry status

One-particle space instances (NormedAddCommGroup, InnerProductSpace, CompleteSpace)
are proved via Mathlib's L² instances. The freeScalarField structure has domain_dense,
vacuum_in_domain, and vacuum_norm proved. The fieldMap is now the actual Segal field
φ(f) = a(f̃) + a†(conj f̃) (with sorry'd linearity — map_add'/map_smul' — blocked by
creation/annihilation linearity on full Fock space due to Classical.dec branching).
The remaining sorry'd fields (separable, poincareRep, vacuum_invariant,
energyMomentumOp, spectralCondition, covariance, locality) require Fock space and
Poincare infrastructure not yet built.

### On-shell energy infrastructure (SORRY-FREE)

The on-shell energy ω_p = √(‖p‖² + m²) has comprehensive proved properties:
- `onShellEnergy_pos` — ω_p > 0 for all p
- `onShellEnergy_sq` — ω_p² = ‖p‖² + m² (mass shell relation)
- `onShellEnergy_ge_mass` — ω_p ≥ m (key for mass gap)
- `onShellEnergy_zero` — ω_0 = m (rest mass)
- `onShellEnergy_eq_mass_iff` — ω_p = m ↔ p = 0 (characterizes rest frame)
- `onShellEnergy_contDiff` — C^∞ smoothness
- `onShellEnergy_hasTemperateGrowth` — polynomial bounds on derivatives
- `multiParticle_energy_bound` — ∑ω(pᵢ) ≥ nm (n-particle energy bound)

### Segal field operator (sorry-free function, used in fieldMap)

- `segalFieldFn` — the Segal field φ(f)(Ψ) = a(f̃)+a†(star f̃) as a plain function
  on Fock space. Now used as the underlying function of fieldMap (with sorry'd linearity).
- `segalFieldFn_vacuum` — PROVED: φ(f)|0⟩ = a†(conj f̃)|0⟩ (annihilation kills vacuum).

### Nontriviality (SORRY-FREE)

- `massShellRestriction_nonzero` — PROVED: ∃ f, massShellRestriction m hm f ≠ 0.
  Uses Fourier CLE surjectivity + real/imaginary decomposition to find a test function
  whose mass shell restriction is nonzero. Key new infrastructure:
  `massShellMeasure_isOpenPosMeasure` (positive density → charges all open sets).
- `freeScalarField_isWightman` — PROVED: the free scalar field is nontrivial.
  Uses sector decomposition + ccr_vacuum to show φ(f)Ω ≠ c·Ω for nonzero f̃.

### Mass shell measure infrastructure (SORRY-FREE)

- `massShellMeasure` — dΩ_m = d³p / (2ω_p)
- `massShellDensity_pos` — 1/(2ω_p) > 0
- `massShellDensity_le` — 1/(2ω_p) ≤ 1/(2m)
- `massShellMeasure_le_smul_volume` — dΩ_m ≤ (1/(2m)) · d³p
- `massShellMeasure_sigmaFinite` — sigma-finiteness
- `massShellMeasure_hasTemperateGrowth` — temperate growth

### Mass shell restriction infrastructure (SORRY-FREE)

- `toComplexSchwartz` — embeds real Schwartz S(R^4,R) into complex S(R^4,C)
- `massShellEmbed` — the mass shell embedding p -> (omega_p, p1, p2, p3)
- `massShellEmbed_continuous` — continuity of the embedding
- `massShellEmbed_contDiff` — smoothness (C^inf) of the embedding
- `massShellEmbed_norm_le` — upper bound: ‖embed(p)‖ ≤ m + 2‖p‖
- `massShellEmbed_norm_ge` — lower bound: ‖p‖ ≤ ‖embed(p)‖
- `massShellEmbed_polynomialBound` — ‖p‖ ≤ (1+‖embed(p)‖)^1
- `massShellEmbed_hasTemperateGrowth` — temperate growth
- `massShellRestrictionFn` — the concrete function (inverse Fourier transform on the
  forward mass shell; s919 sign repair)
- `massShellRestrictionFn_continuous` — continuity
- `massShellRestrictionFn_timeTranslation` — a time shift by t multiplies the
  restriction by exp(+2πi t ω_p): positive energy
- `massShellRestrictionSchwartz` — the restriction as a Schwartz map on R^3 (via compCLM)
- `massShellRestrictionSchwartz_eq` — agrees with massShellRestrictionFn
- `massShellRestrictionFn_memLp` — L² membership
- `massShellRestriction` — the mass shell restriction as an L² element
-/

/- PLAIN
This file is the rulebook for the simplest imaginable quantum instrument — one that plays a single kind of note and only ever adds or removes whole copies of it. It proves the clean parts: above an empty vacuum, every allowed energy sits on a ladder that starts no lower than a fixed minimum heft m, leaving a forbidden **mass gap** below it that energy can never dip into, and a basic two-note reading equals a tidy overlap count of the input signals. The trickier rules — how the instrument behaves when you move or spin the whole laboratory — are still written down as assumptions to be earned later, so the headline 'gap equals m' result is stated as a recipe that waits on those pieces.
confidence: 68
breaks: The discrete level-ticks read as a quantized ladder, but the real spectrum above m is a continuum [m,∞), and the picture cannot show the continuum of momentum states or the line between the proved energy-floor backbone and the still-conditional 'gap equals m' headline.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="24" y1="70" x2="24" y2="12" stroke="var(--text2)"/>
  <polyline points="20,18 24,12 28,18" stroke="var(--text2)"/>
  <circle cx="24" cy="66" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="24" y1="46" x2="46" y2="46" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="24" y1="38" x2="42" y2="38" stroke="var(--green)"/>
  <line x1="24" y1="30" x2="44" y2="30" stroke="var(--green)"/>
  <line x1="24" y1="22" x2="42" y2="22" stroke="var(--green)"/>
  <polyline points="16,46 12,46 12,66 16,66" stroke="var(--amber)"/>
  <polygon points="58,26 63,31 58,36 53,31" stroke="var(--amber)"/>
  <path d="M 65 21 A 8 8 0 1 1 58 13" stroke="var(--amber)"/>
  <polyline points="54,14 58,12 59,17" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. X.7: free scalar field construction, mass shell, Segal quantization, and verification of Wightman axioms"

TEXTBOOK: Streater & Wightman, PCT, Spin and Statistics, and All That
  url: https://doi.org/10.1515/9781400884230
  doi: 10.1515/9781400884230
  cited_by: 96
  "Ch. 3: the free scalar field as the canonical example of a Wightman theory, two-point function, and spectral properties"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1063/1.2914804
  cited_by: 1
  "Ch. 1-2: free field construction, Fock space, and the mass gap m of the free scalar field"

TEXTBOOK: Folland, Quantum Field Theory: A Tourist Guide for Mathematicians
  url: https://bookstore.ams.org/surv-149
  "Ch. 5: free scalar field, Klein-Gordon equation, Lorentz-invariant mass shell measure d^3p/2omega_p"

TEXTBOOK: Bogolubov, Logunov, Oksak & Todorov, General Principles of Quantum Field Theory
  url: https://doi.org/10.1007/978-94-009-0491-0
  doi: 10.1007/978-94-009-0491-0
  cited_by: 201
  "Ch. 7: free fields, Wightman functions, and the Pauli-Jordan propagator"

PAPER: [Asbóth et al., A Short Course on Topological Insulators; Ashcroft & Mermin, Solid State Physics](https://link.springer.com/book/10.1007/978-3-319-25607-8)
  url: https://link.springer.com/book/10.1007/978-3-319-25607-8
  doi: 10.1007/978-3-319-25607-8
  cited_by: 863

PAPER: Standard analysis of smooth functions with polynomial growth
  url: https://doi.org/10.1017/cbo9781139105798.035
  doi: 10.1017/cbo9781139105798.035

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: Reed & Simon Vol. II, Ch. X.7
  url: https://doi.org/10.21236/ada280091
  doi: 10.21236/ada280091

PAPER: [Streater & Wightman, PCT, Spin and Statistics, and All That; Haag, Local Quantum Physics](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  cited_by: 89

PAPER: Reed & Simon Vol. II, §X.7; Folland QFT §4.3
  url: https://doi.org/10.1256/wea.01.04
  doi: 10.1256/wea.01.04
  cited_by: 1

PAPER: Reed & Simon Vol. II, §X.7; Glimm & Jaffe Ch. 3
  url: https://doi.org/10.1007/bfb0113085
  doi: 10.1007/bfb0113085
  cited_by: 2

PAPER: [Reed & Simon Vol. II, Prop X.45](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1007/978-3-319-30091-7_4

PAPER: [Folland, QFT, §4.3](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149
  doi: 10.1680/fsrfyo.01206.0007
-/

/- NARRATIVE
This file formalizes the free massive scalar field -- the simplest relativistic quantum
field theory, describing a single species of non-interacting particle -- and works toward
proving it satisfies the Wightman axioms, which would be the first complete such
verification in any proof assistant. The construction follows the standard pipeline from
Reed and Simon (Vol. II, Ch. X.7) and Glimm and Jaffe: define the on-shell energy omega_p
= sqrt(norm(p)^2 + m^2), equip the mass shell with the Lorentz-invariant measure d^3p/(2
omega_p), build the one-particle Hilbert space L^2(d Omega_m), then construct the Segal
field operator phi(f) = a(f_tilde) + a-dagger(f_tilde) as annihilation plus creation of
the Fourier-restricted test function on Fock space. The free scalar field is the textbook
workhorse of particle physics: its spectrum sigma(H) = {0} union [m, infinity) exhibits a
mass gap equal to the particle mass m, a structure experimentally confirmed whenever
isolated massive particles (such as pions or Higgs bosons) appear as sharp poles in
scattering amplitudes. Of 10 declarations involving sorry, 8 are fully proved, including
the complete on-shell energy infrastructure (positivity, smoothness, the mass-shell
relation omega_p^2 = norm(p)^2 + m^2, and the bound omega_p >= m), the mass shell measure
with its sigma-finiteness and temperate growth, nontriviality of the mass shell
restriction via Fourier surjectivity, and the nontriviality theorem
freeScalarField_isWightman via sector decomposition and the canonical commutation
relations. The two open sorries are freeScalarField_massGap and freeScalarField_twoPoint,
both blocked by sorry'd fields in the WightmanTheory structure (energyMomentumOp and
spectralMeasureH) that await Poincare representation infrastructure on Fock space; the
mathematical arguments -- multi-particle energy bounds and inner product identities --
are already proved and ready to deploy once those upstream gaps close.
-/

import Mathlib
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Foundations.PhysicalConstants
import Mathlib.Util.AssertNoSorry
import PhysProof.Linter
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Util.AssertPureKernel

namespace PhysProof

/-! ### Mass shell measure -/

/-- The mass shell for mass m > 0.

    Ωₘ = {p ∈ ℝ³ | p₀ = √(|p|² + m²)} ⊆ ℝ⁴ (on-shell 3-momentum). -/
noncomputable def massShell (_m : ℝ) (_hm : 0 < _m) : Set (EuclideanSpace ℝ (Fin 3)) :=
  Set.univ  -- parametrised by 3-momentum p⃗ ∈ ℝ³

/-- The on-shell energy for momentum p⃗: ω_p = √(|p⃗|² + m²). -/
noncomputable def onShellEnergy (m : ℝ) (_hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  Real.sqrt (‖p‖ ^ 2 + m ^ 2)

theorem onShellEnergy_pos (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : 0 < onShellEnergy m hm p := by
  unfold onShellEnergy
  apply Real.sqrt_pos.mpr
  positivity

/-- The on-shell energy ω_p = √(|p|² + m²) is smooth as a function of p.
    This follows from smoothness of √ away from 0 and the fact that
    |p|² + m² > 0 for all p when m > 0. -/
theorem onShellEnergy_contDiff (m : ℝ) (hm : 0 < m) :
    ContDiff ℝ ⊤ (onShellEnergy m hm) := by
  unfold onShellEnergy
  exact ContDiff.sqrt ((contDiff_norm_sq ℝ).add contDiff_const) (fun p => by positivity)

/-- The on-shell energy satisfies ω_p² = ‖p‖² + m², the mass shell relation.
    This is the algebraic identity underlying the Klein-Gordon equation. -/
theorem onShellEnergy_sq (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    onShellEnergy m hm p ^ 2 = ‖p‖ ^ 2 + m ^ 2 := by
  unfold onShellEnergy
  rw [Real.sq_sqrt (by positivity)]

/-- The on-shell energy is at least m: ω_p = √(‖p‖² + m²) ≥ m.
    Equality holds when p = 0 (the particle at rest). This is the key
    inequality for the mass gap: single-particle energies are bounded
    below by the mass m. -/
theorem onShellEnergy_ge_mass (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) : m ≤ onShellEnergy m hm p := by
  unfold onShellEnergy
  calc m = Real.sqrt (m ^ 2) := by rw [Real.sqrt_sq hm.le]
    _ ≤ Real.sqrt (‖p‖ ^ 2 + m ^ 2) := by
        apply Real.sqrt_le_sqrt; linarith [sq_nonneg ‖p‖]

/-- The on-shell energy at zero momentum equals the mass: ω_0 = m. -/
theorem onShellEnergy_zero (m : ℝ) (hm : 0 < m) :
    onShellEnergy m hm 0 = m := by
  unfold onShellEnergy
  simp [Real.sqrt_sq hm.le]

/-- The on-shell energy equals the mass if and only if the momentum vanishes:
    ω_p = m ↔ p = 0. This characterizes the rest frame of the particle.
    The mass gap is *exactly* m because the infimum of single-particle
    energies is achieved at p = 0. -/
theorem onShellEnergy_eq_mass_iff (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) :
    onShellEnergy m hm p = m ↔ p = 0 := by
  constructor
  · intro h
    -- ω_p = m means √(‖p‖² + m²) = m, so ‖p‖² + m² = m², so ‖p‖² = 0, so p = 0
    unfold onShellEnergy at h
    have hsq : ‖p‖ ^ 2 + m ^ 2 = m ^ 2 := by
      have : (Real.sqrt (‖p‖ ^ 2 + m ^ 2)) ^ 2 = m ^ 2 := by rw [h]
      rwa [Real.sq_sqrt (by positivity)] at this
    have : ‖p‖ ^ 2 = 0 := by linarith
    have : ‖p‖ = 0 := by nlinarith [norm_nonneg p]
    exact norm_eq_zero.mp this
  · intro h
    rw [h]
    exact onShellEnergy_zero m hm

/-- The total energy of n particles is at least n times the mass m.
    This is the key inequality for the mass gap: n-particle states have
    energy ≥ nm ≥ m (for n ≥ 1), so there is no spectrum in (0, m).

    For momenta p₁, ..., pₙ ∈ ℝ³:
      ∑ᵢ ω(pᵢ) ≥ ∑ᵢ m = n · m
    since each ω(pᵢ) ≥ m by `onShellEnergy_ge_mass`. -/
theorem multiParticle_energy_bound (m : ℝ) (hm : 0 < m) (n : ℕ)
    (momenta : Fin n → EuclideanSpace ℝ (Fin 3)) :
    (n : ℝ) * m ≤ ∑ i, onShellEnergy m hm (momenta i) := by
  calc (n : ℝ) * m = ∑ _i : Fin n, m := by simp [Finset.sum_const]
    _ ≤ ∑ i, onShellEnergy m hm (momenta i) := by
        apply Finset.sum_le_sum
        intro i _
        exact onShellEnergy_ge_mass m hm (momenta i)

/-- The mass shell density 1/(2ω_p) is positive for all p. -/
theorem massShellDensity_pos (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    0 < 1 / (2 * onShellEnergy m hm p) := by
  apply div_pos one_pos
  exact mul_pos two_pos (onShellEnergy_pos m hm p)

/-- The Lorentz-invariant mass shell measure: dΩ_m with density
    1/(2ω_p) relative to Lebesgue measure d³p on ℝ³,
    where ω_p = √(|p|² + m²) is the on-shell energy. -/
noncomputable def massShellMeasure (m : ℝ) (hm : 0 < m) :
    MeasureTheory.Measure (EuclideanSpace ℝ (Fin 3)) :=
  MeasureTheory.volume.withDensity
    (fun p => .ofReal (1 / (2 * onShellEnergy m hm p)))

/-- The mass shell density 1/(2ω_p) is bounded above by 1/(2m), since ω_p ≥ m. -/
theorem massShellDensity_le (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    (1 / (2 * onShellEnergy m hm p)) ≤ 1 / (2 * m) := by
  apply div_le_div_of_nonneg_left (by positivity) (by positivity)
  gcongr; unfold onShellEnergy
  calc m = Real.sqrt (m ^ 2) := by rw [Real.sqrt_sq (le_of_lt hm)]
    _ ≤ Real.sqrt (‖p‖ ^ 2 + m ^ 2) := by
        apply Real.sqrt_le_sqrt; linarith [sq_nonneg ‖p‖]

/-- The mass shell measure is sigma-finite. This follows from the fact that it has
    density `ENNReal.ofReal (1 / (2 * ω_p))` with respect to Lebesgue measure on ℝ³,
    and Lebesgue measure is sigma-finite. -/
noncomputable instance massShellMeasure_sigmaFinite (m : ℝ) (hm : 0 < m) :
    MeasureTheory.SigmaFinite (massShellMeasure m hm) := by
  unfold massShellMeasure
  exact MeasureTheory.SigmaFinite.withDensity_ofReal _

/-- The mass shell measure is bounded above by (1/(2m)) times Lebesgue measure.
    This follows from the density bound ω_p ≥ m, giving 1/(2ω_p) ≤ 1/(2m). -/
theorem massShellMeasure_le_smul_volume (m : ℝ) (hm : 0 < m) :
    massShellMeasure m hm ≤ ENNReal.ofReal (1 / (2 * m)) • MeasureTheory.volume := by
  rw [← MeasureTheory.withDensity_const]
  apply MeasureTheory.withDensity_mono
  filter_upwards with p
  apply ENNReal.ofReal_le_ofReal
  exact massShellDensity_le m hm p

/-- The mass shell measure has temperate growth: (1+‖p‖)^(-n) is integrable for
    some n. This follows from the density bound: massShellMeasure ≤ (1/(2m)) · volume,
    and volume on ℝ³ has temperate growth. -/
noncomputable instance massShellMeasure_hasTemperateGrowth (m : ℝ) (hm : 0 < m) :
    (massShellMeasure m hm).HasTemperateGrowth := by
  constructor
  obtain ⟨n, hn⟩ := (inferInstance : (MeasureTheory.volume :
    MeasureTheory.Measure (EuclideanSpace ℝ (Fin 3))).HasTemperateGrowth).exists_integrable
  exact ⟨n, hn.of_measure_le_smul ENNReal.ofReal_ne_top
    (massShellMeasure_le_smul_volume m hm)⟩

/-- The mass shell measure charges every nonempty open set. This follows from the
    positive density: 1/(2ω_p) > 0 everywhere, so the support of the density function
    is all of ℝ³, and the lintegral over any open nonempty set is positive. -/
noncomputable instance massShellMeasure_isOpenPosMeasure (m : ℝ) (hm : 0 < m) :
    (massShellMeasure m hm).IsOpenPosMeasure := by
  constructor
  intro U hU ⟨x₀, hx₀⟩
  unfold massShellMeasure
  rw [MeasureTheory.withDensity_apply _ hU.measurableSet]
  apply ne_of_gt
  set f := fun p => ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))
  have hf_meas : Measurable f :=
    Measurable.ennreal_ofReal (measurable_const.div (measurable_const.mul
      (onShellEnergy_contDiff m hm).continuous.measurable))
  have hf_support : Function.support f = Set.univ := by
    ext p; simp only [Function.mem_support, Set.mem_univ, iff_true]
    exact ne_of_gt (ENNReal.ofReal_pos.mpr (massShellDensity_pos m hm p))
  rw [MeasureTheory.setLIntegral_pos_iff hf_meas, hf_support, Set.univ_inter]
  exact hU.measure_pos MeasureTheory.volume ⟨x₀, hx₀⟩

/-! ### Mass shell embedding and Fourier restriction -/

/-- The mass shell embedding ι_m : ℝ³ → ℝ⁴, sending p⃗ ↦ (ω_p, p₁, p₂, p₃).
    This maps 3-momentum to the corresponding 4-momentum on the mass shell. -/
noncomputable def massShellEmbed (m : ℝ) (hm : 0 < m) :
    EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 4) :=
  fun p => (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun i =>
    match i with
    | 0 => onShellEnergy m hm p
    | ⟨n + 1, h⟩ => (WithLp.equiv 2 (Fin 3 → ℝ) p) ⟨n, Nat.lt_of_succ_lt_succ h⟩)

/-- The mass shell embedding is continuous. Each component is continuous:
    ω_p = √(‖p‖² + m²) is continuous, and the spatial components are projections. -/
theorem massShellEmbed_continuous (m : ℝ) (hm : 0 < m) :
    Continuous (massShellEmbed m hm) := by
  unfold massShellEmbed
  apply continuous_induced_rng.mpr
  apply continuous_pi; intro i; fin_cases i
  · change Continuous (fun p : EuclideanSpace ℝ (Fin 3) => onShellEnergy m hm p)
    unfold onShellEnergy
    exact Real.continuous_sqrt.comp (continuous_norm.pow 2 |>.add continuous_const)
  all_goals {
    change Continuous (fun p : EuclideanSpace ℝ (Fin 3) => WithLp.ofLp p _)
    exact PiLp.continuous_apply 2 (fun (_ : Fin 3) => ℝ) _
  }

/-- The mass shell embedding is smooth (C^∞). The on-shell energy ω_p = √(‖p‖² + m²)
    is smooth (since ‖p‖² + m² > 0), and spatial coordinate projections are linear. -/
theorem massShellEmbed_contDiff (m : ℝ) (hm : 0 < m) :
    ContDiff ℝ ⊤ (massShellEmbed m hm) := by
  change ContDiff ℝ ⊤ (fun p =>
    (EuclideanSpace.equiv (Fin 4) ℝ).symm (fun i =>
      match i with
      | 0 => onShellEnergy m hm p
      | ⟨n + 1, h⟩ => (EuclideanSpace.equiv (Fin 3) ℝ) p ⟨n, Nat.lt_of_succ_lt_succ h⟩))
  apply (EuclideanSpace.equiv (Fin 4) ℝ).symm.contDiff.comp
  apply contDiff_pi.mpr
  intro i; fin_cases i
  · exact onShellEnergy_contDiff m hm
  all_goals exact (contDiff_apply ℝ ℝ _).comp (EuclideanSpace.equiv (Fin 3) ℝ).contDiff

/-- Embed a real-valued Schwartz function into a complex-valued Schwartz function
    via Complex.ofReal. This is needed because the Fourier transform produces
    complex-valued functions, but SchwartzSpace4 is real-valued. -/
noncomputable def toComplexSchwartz (f : SchwartzSpace4) :
    SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ where
  toFun := Complex.ofRealCLM ∘ f
  smooth' := Complex.ofRealCLM.contDiff.comp f.smooth'
  decay' := by
    intro k n; rcases f.decay' k n with ⟨C, hC⟩
    refine ⟨‖Complex.ofRealCLM‖ * C, fun x => ?_⟩
    have hle : (↑n : WithTop ℕ∞) ≤ ↑(⊤ : ℕ∞) := WithTop.coe_le_coe.mpr le_top
    calc ‖x‖ ^ k * ‖iteratedFDeriv ℝ n (Complex.ofRealCLM ∘ ⇑f) x‖
        ≤ ‖x‖ ^ k * (‖Complex.ofRealCLM‖ * ‖iteratedFDeriv ℝ n f x‖) := by
          gcongr; exact Complex.ofRealCLM.norm_iteratedFDeriv_comp_left f.smooth'.contDiffAt hle
      _ = ‖Complex.ofRealCLM‖ * (‖x‖ ^ k * ‖iteratedFDeriv ℝ n f x‖) := by ring
      _ ≤ ‖Complex.ofRealCLM‖ * C := by gcongr; exact hC x

/-- The mass shell restriction as an explicit function ℝ³ → ℂ.

    For f ∈ S(ℝ⁴), this is the INVERSE Fourier transform of (Complex.ofReal ∘ f)
    evaluated on the forward mass shell:
      f̃(p⃗) = (𝓕⁻(f_ℂ))(ω_p, p₁, p₂, p₃) = ∫ e^{+2πi⟨x, (ω_p, p⃗)⟩} f(x) dx
    where 𝓕⁻ is Mathlib's inverse Fourier transform on Schwartz space (Euclidean
    pairing, 2π in the exponent) and f_ℂ is the complex embedding of f.

    **Sign convention (s919 repair).** The `+` in the exponent is load-bearing. A time
    shift `f ↦ f(· - t e₀)` multiplies f̃ by `exp(+2πi t ω_p)`
    (`massShellRestrictionFn_timeTranslation`). Covariance, vacuum invariance and the
    Stone tie of `freeScalarField` then make the time-translation generator act on
    a†(f̃)Ω as `a†(2π ω f̃)Ω`, with `Re⟨P₀ψ, ψ⟩ ≥ 2π m ‖f̃‖²`
    (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`). This is compatible with the
    spectral condition. Until s919 this definition used the forward transform 𝓕, which
    gives `exp(-2πi t ω_p)`, i.e. negative energy. With that sign the free-scalar axiom
    family was jointly inconsistent
    (`FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`). For real f, the old
    value was the complex conjugate of the current one
    (`FreeScalarSignDefect.fwdShellFn_eq_conj`). With Mathlib's 2π normalisation the
    one-particle energy is `2π ω_p`, so the sharp mass gap of the intended model is `2π m`. -/
noncomputable def massShellRestrictionFn (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    EuclideanSpace ℝ (Fin 3) → ℂ :=
  fun p => FourierTransform.fourierInv (toComplexSchwartz f) (massShellEmbed m hm p)

/-- The mass shell restriction function is continuous, being the composition of
    a Schwartz function (which is continuous) with the continuous mass shell embedding. -/
theorem massShellRestrictionFn_continuous (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    Continuous (massShellRestrictionFn m hm f) :=
  (FourierTransform.fourierInv (toComplexSchwartz f)).continuous.comp
    (massShellEmbed_continuous m hm)

set_option maxHeartbeats 800000 in
-- PiLp norm unfolding + nlinarith on sum-of-squares exceeds default heartbeats
theorem massShellEmbed_norm_le (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖massShellEmbed m hm p‖ ≤ m + 2 * ‖p‖ := by
  suffices h : ‖massShellEmbed m hm p‖ ^ 2 ≤ (m + 2 * ‖p‖) ^ 2 by
    exact (abs_le.mp (abs_le_of_sq_le_sq h (by positivity))).2
  unfold massShellEmbed
  rw [PiLp.norm_sq_eq_of_L2]
  simp only [Fin.sum_univ_four]
  -- (WithLp.equiv ..).symm f has .ofLp reducing to f, so the 4 components are
  -- ω_p, p₀, p₁, p₂ respectively
  change ‖onShellEnergy m hm p‖ ^ 2 + ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2 ≤
    (m + 2 * ‖p‖) ^ 2
  have hω_sq : ‖onShellEnergy m hm p‖ ^ 2 = ‖p‖ ^ 2 + m ^ 2 := by
    unfold onShellEnergy
    rw [Real.norm_of_nonneg (le_of_lt (Real.sqrt_pos.mpr (by positivity)))]
    rw [Real.sq_sqrt (by positivity)]
  rw [hω_sq]
  have hnorm_sq : ‖p‖ ^ 2 = ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2 := by
    rw [PiLp.norm_sq_eq_of_L2]; simp [Fin.sum_univ_three]
  -- LHS = 2‖p‖² + m². RHS = (m+2‖p‖)² = m² + 4m‖p‖ + 4‖p‖². Difference = 2m‖p‖ + 2‖p‖² ≥ 0.
  nlinarith [norm_nonneg p]

set_option maxHeartbeats 800000 in
-- PiLp norm unfolding + nlinarith on sum-of-squares exceeds default heartbeats
theorem massShellEmbed_norm_ge (m : ℝ) (hm : 0 < m) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖p‖ ≤ ‖massShellEmbed m hm p‖ := by
  suffices h : ‖p‖ ^ 2 ≤ ‖massShellEmbed m hm p‖ ^ 2 by
    nlinarith [norm_nonneg p, norm_nonneg (massShellEmbed m hm p),
               sq_nonneg (‖massShellEmbed m hm p‖ - ‖p‖)]
  unfold massShellEmbed
  rw [PiLp.norm_sq_eq_of_L2, PiLp.norm_sq_eq_of_L2]
  simp only [Fin.sum_univ_three, Fin.sum_univ_four]
  -- (WithLp.equiv 2 ..).symm f has .ofLp reducing to f by definition
  change ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2 ≤
    ‖(onShellEnergy m hm p)‖ ^ 2 + ‖p.ofLp 0‖ ^ 2 + ‖p.ofLp 1‖ ^ 2 + ‖p.ofLp 2‖ ^ 2
  linarith [sq_nonneg ‖onShellEnergy m hm p‖]

/-- Helper: the on-shell energy ω_p = √(‖p‖² + m²) has temperate growth.
    Decompose: ω(p) = m · √(1 + ‖p/m‖²) = m · ((1 + ‖·‖²)^(1/2))(p/m).
    Then (1 + ‖·‖²)^(1/2) has temperate growth (Mathlib), composed with the CLM
    p ↦ p/m preserves temperate growth, and scaling by m preserves it too. -/
theorem onShellEnergy_hasTemperateGrowth (m : ℝ) (hm : 0 < m) :
    Function.HasTemperateGrowth (onShellEnergy m hm) := by
  -- Step 1: Show onShellEnergy equals m * ((1 + ‖·‖²)^(1/2) ∘ (m⁻¹ • ·))
  suffices heq : onShellEnergy m hm =
      fun p : EuclideanSpace ℝ (Fin 3) =>
        m * ((fun x : EuclideanSpace ℝ (Fin 3) =>
          (1 + ‖x‖ ^ 2) ^ ((1:ℝ)/2)) (m⁻¹ • p)) by
    rw [heq]
    -- m * (temperate ∘ CLM)(p) has temperate growth
    have htg : Function.HasTemperateGrowth
        (fun p : EuclideanSpace ℝ (Fin 3) =>
          ((fun x : EuclideanSpace ℝ (Fin 3) =>
            (1 + ‖x‖ ^ 2) ^ ((1:ℝ)/2)) (m⁻¹ • p))) := by
      change Function.HasTemperateGrowth
        ((fun x : EuclideanSpace ℝ (Fin 3) => (1 + ‖x‖ ^ 2) ^ ((1:ℝ)/2)) ∘
          (fun p : EuclideanSpace ℝ (Fin 3) => m⁻¹ • p))
      exact (Function.hasTemperateGrowth_one_add_norm_sq_rpow _ (1/2)).comp
        ((m⁻¹ • ContinuousLinearMap.id ℝ (EuclideanSpace ℝ (Fin 3))).hasTemperateGrowth)
    exact (Function.HasTemperateGrowth.const m).mul htg
  -- Step 2: Prove the equality √(‖p‖² + m²) = m * √(1 + ‖m⁻¹ • p‖²)
  ext p
  simp only [onShellEnergy, norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hm.le)]
  -- Goal: √(‖p‖² + m²) = m * (1 + (m⁻¹ * ‖p‖)² )^(1/2)
  -- Use √(a*b) = √a * √b with a = m², b = 1 + ‖p‖²/m²
  rw [show ‖p‖ ^ 2 + m ^ 2 = m ^ 2 * (1 + (m⁻¹ * ‖p‖) ^ 2) from by
    rw [mul_pow, inv_pow]
    field_simp
    ring]
  rw [Real.sqrt_mul (by positivity : (0:ℝ) ≤ m ^ 2)]
  rw [Real.sqrt_sq hm.le]
  rw [Real.sqrt_eq_rpow]

/-- The mass shell embedding has temperate growth: it is smooth and all iterated
    derivatives are polynomially bounded.
    - The function itself is bounded by C * (1 + ‖p‖) (linear growth)
    - The first derivative has bounded operator norm (≤ √2 everywhere)
    - Higher derivatives decay (they involve derivatives of ω_p which are rational in p/ω_p) -/
theorem massShellEmbed_hasTemperateGrowth (m : ℝ) (hm : 0 < m) :
    Function.HasTemperateGrowth (massShellEmbed m hm) := by
  -- Decompose: embed(p) = spatial(p) + ω(p) • e₀
  -- where spatial is a CLM (temperate) and ω • e₀ is temperate (product of temperate functions).
  -- Define the spatial embedding as a CLM: ℝ³ → ℝ⁴, p ↦ (0, p₁, p₂, p₃)
  set spatial : EuclideanSpace ℝ (Fin 3) →L[ℝ] EuclideanSpace ℝ (Fin 4) :=
    { toFun := fun p => (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun i =>
        match i with
        | 0 => 0
        | ⟨n + 1, h⟩ => (WithLp.equiv 2 (Fin 3 → ℝ) p) ⟨n, Nat.lt_of_succ_lt_succ h⟩)
      map_add' := fun p q => by
        apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
        ext i; fin_cases i <;> simp [WithLp.equiv]
      map_smul' := fun c p => by
        apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
        ext i; fin_cases i <;> simp [WithLp.equiv]
      cont := by
        apply continuous_induced_rng.mpr
        apply continuous_pi; intro i; fin_cases i
        · exact continuous_const
        all_goals exact PiLp.continuous_apply 2 (fun (_ : Fin 3) => ℝ) _ } with spatial_def
  -- Define the basis vector e₀ in ℝ⁴
  set e₀ : EuclideanSpace ℝ (Fin 4) :=
    (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun i =>
      match i with | 0 => 1 | _ => 0) with e₀_def
  -- Prove the decomposition: embed(p) = spatial(p) + ω(p) • e₀
  have hdecomp : massShellEmbed m hm =
      fun p => spatial p + onShellEnergy m hm p • e₀ := by
    ext p i : 2
    fin_cases i <;>
      simp [massShellEmbed, spatial, e₀, onShellEnergy, WithLp.equiv]
  rw [hdecomp]
  exact spatial.hasTemperateGrowth.add
    ((onShellEnergy_hasTemperateGrowth m hm).smul (.const e₀))

/-- The mass shell embedding satisfies the polynomial lower bound needed for
    `SchwartzMap.compCLM`: `‖p‖ ≤ C * (1 + ‖massShellEmbed m hm p‖)^k`.
    This holds with k = 1 and C = 1 since the spatial components of the embedding
    are exactly the components of p. -/
theorem massShellEmbed_polynomialBound (m : ℝ) (hm : 0 < m) :
    ∃ (k : ℕ) (C : ℝ), ∀ p, ‖p‖ ≤ C * (1 + ‖massShellEmbed m hm p‖) ^ k := by
  refine ⟨1, 1, fun p => ?_⟩
  simp only [pow_one, one_mul]
  linarith [massShellEmbed_norm_ge m hm p, norm_nonneg p]

/-- The mass shell restriction as a Schwartz function on ℝ³.

    This is the composition of the inverse Fourier transform (a Schwartz map on ℝ⁴)
    with the mass shell embedding (a smooth function with temperate growth). By
    `SchwartzMap.compCLM`, the result is a Schwartz function on ℝ³.

    This is the key technical result connecting the mass shell restriction to the
    Schwartz function framework, enabling `SchwartzMap.eLpNorm_lt_top` to give
    the L² bound needed for the one-particle space construction. -/
noncomputable def massShellRestrictionSchwartz (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ :=
  SchwartzMap.compCLM ℂ
    (massShellEmbed_hasTemperateGrowth m hm)
    (massShellEmbed_polynomialBound m hm)
    (FourierTransform.fourierInv (toComplexSchwartz f))

/-- The mass shell restriction Schwartz function agrees with `massShellRestrictionFn`. -/
theorem massShellRestrictionSchwartz_eq (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionSchwartz m hm f p = massShellRestrictionFn m hm f p := by
  simp [massShellRestrictionSchwartz, massShellRestrictionFn, SchwartzMap.compCLM_apply]

/-! ### Time translations act with positive energy (s919 sign repair) -/

/-- The Poincaré action of the pure time translation `(t e₀, 1)` on a test function is
    the shift `f ↦ f(· - t e₀)`. -/
theorem poincareActTestFn_timeTranslation_apply (t : ℝ) (f : SchwartzSpace4)
    (x : EuclideanSpace ℝ (Fin 4)) :
    poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f x =
      f (x + -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))) := by
  have h1 : ((sl2c_to_lorentz (1 : SL2C))⁻¹ : RestrictedLorentzGroup).val = 1 := by
    rw [map_one, inv_one, RestrictedLorentzGroup.one_val]
  change f.toFun _ = f _
  simp only [h1, Matrix.one_mulVec]
  congr 1

/-- The Euclidean pairing of the time shift `-t e₀` with the mass-shell point
    `(ω_p, p⃗)` is `-t ω_p`. -/
theorem inner_timeTranslation_massShellEmbed (m : ℝ) (hm : 0 < m) (t : ℝ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ _ _ (-((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t)))
        (massShellEmbed m hm p) = -(t * onShellEnergy m hm p) := by
  rw [inner_neg_left]
  congr 1
  simp only [Fin.isValue, WithLp.equiv_symm_apply, PiLp.toLp_single, massShellEmbed,
    WithLp.equiv_apply, PiLp.inner_apply, PiLp.single_apply, Fin.sum_univ_four, ↓reduceIte,
    one_ne_zero, Fin.zero_eta, inner_zero_left, add_zero, Fin.reduceEq, Fin.mk_one,
    Fin.reduceFinMk]
  exact (RCLike.inner_apply' (𝕜 := ℝ) t _).trans (by simp)

/-- **Time translations act with positive energy (s919 sign repair).** Time-translating
    the test function by `t`, i.e. `f ↦ f(· - t e₀)`, multiplies its mass-shell
    restriction by `exp(+2πi t ω_p)`. The Fourier shift theorem for Mathlib's inverse
    kernel `e^{+2πi⟨x, ξ⟩}`, evaluated on the forward shell `ξ = (ω_p, p⃗)`, gives this.

    With the in-house Stone convention `U(t) = e^{itA}`, this phase makes the
    time-translation generator act on one-particle wave functions as multiplication by
    `+2π ω_p ≥ 2π m > 0`: positive energy, with gap `2π m` under Mathlib's 2π
    normalisation. Before s919 the forward transform gave `exp(-2πi t ω_p)` here, a
    negative-energy generator. That made the free-scalar axioms jointly inconsistent:
    `FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`. -/
theorem massShellRestrictionFn_timeTranslation (m : ℝ) (hm : 0 < m) (t : ℝ)
    (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionFn m hm
        (poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f) p =
      Complex.exp (Complex.I * ((2 * Real.pi * t * onShellEnergy m hm p : ℝ) : ℂ)) *
        massShellRestrictionFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))
  have hfun : (⇑(toComplexSchwartz
      (poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    change (Complex.ofRealCLM ∘
        ⇑(poincareActTestFn ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_timeTranslation_apply]
    rfl
  unfold massShellRestrictionFn
  rw [SchwartzMap.fourierInv_coe, SchwartzMap.fourierInv_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin 4)))
    (-innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [LinearMap.neg_apply, innerₗ_apply_apply]
  rw [inner_timeTranslation_massShellEmbed, Circle.smul_def, Real.fourierChar_apply,
    smul_eq_mul]
  congr 2
  push_cast
  ring

/-! ### One-particle Hilbert space -/

/-- The one-particle Hilbert space: L²(ℝ³, dΩ_m).

    This is the Hilbert space of single-particle states with definite
    4-momentum on the mass shell. -/
noncomputable def OneParticleSpace (_m : ℝ) (_hm : 0 < _m) : Type :=
  MeasureTheory.Lp ℂ 2 (massShellMeasure _m _hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    NormedAddCommGroup (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact inferInstance

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InnerProductSpace ℂ (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact MeasureTheory.L2.innerProductSpace

noncomputable instance (m : ℝ) (hm : 0 < m) :
    CompleteSpace (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact MeasureTheory.Lp.instCompleteSpace

noncomputable instance (m : ℝ) (hm : 0 < m) :
    Star (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact inferInstance

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InvolutiveStar (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  exact inferInstance


/-! ### Free scalar Fock space -/

/-- The Fock space for the free scalar field:
    F_+(L²(dΩ_m)) = ⊕_{n=0}^∞ L²(dΩ_m)^{⊗_s n}. -/
noncomputable def ScalarFockSpace (m : ℝ) (hm : 0 < m) : Type :=
  BoseFockSpace (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    NormedAddCommGroup (ScalarFockSpace m hm) :=
  BoseFockSpace.instNormedAddCommGroup (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    InnerProductSpace ℂ (ScalarFockSpace m hm) :=
  BoseFockSpace.instInnerProductSpace (OneParticleSpace m hm)

noncomputable instance (m : ℝ) (hm : 0 < m) :
    CompleteSpace (ScalarFockSpace m hm) :=
  BoseFockSpace.instCompleteSpace (OneParticleSpace m hm)

/-! ### Field operators -/

/-- The mass shell restriction function is in L²(dΩ_m).

    The proof has two components:
    1. AEStronglyMeasurable: follows from continuity of massShellRestrictionFn.
    2. eLpNorm < ∞: the Fourier transform of a Schwartz function has rapid decay,
       and the mass shell measure has temperate growth, so the L² integral converges.

    The eLpNorm bound is sorry'd because Mathlib lacks HasTemperateGrowth for
    pi-type-valued functions. Once that gap is filled, compCLM + SchwartzMap.memLp
    completes this proof. -/
theorem massShellRestrictionFn_memLp (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    MeasureTheory.MemLp (massShellRestrictionFn m hm f) 2 (massShellMeasure m hm) := by
  -- The key insight: massShellRestrictionFn is a Schwartz function on ℝ³
  -- (via compCLM), and the mass shell measure has temperate growth.
  -- SchwartzMap.memLp then gives the result directly.
  set g := massShellRestrictionSchwartz m hm f with hg_def
  have heq : ⇑g = massShellRestrictionFn m hm f := by
    ext p; exact massShellRestrictionSchwartz_eq m hm f p
  rw [← heq]
  exact g.memLp 2 (massShellMeasure m hm)

/-- The (inverse) Fourier transform of f ∈ S(ℝ⁴) restricted to the forward mass shell.

    f̃(p⃗) = (𝓕⁻(f_ℂ))(ω_p, p₁, p₂, p₃)

    where 𝓕⁻ is the inverse Fourier transform on Schwartz space (the s919 sign repair;
    see `massShellRestrictionFn`) and f_ℂ = Complex.ofReal ∘ f
    is the complex embedding of f. The underlying function is `massShellRestrictionFn`,
    which is proved to be continuous (hence measurable). The Lp element is constructed
    via `MemLp.toLp` from the `massShellRestrictionFn_memLp` proof. -/
noncomputable def massShellRestriction (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4) :
    OneParticleSpace m hm :=
  (massShellRestrictionFn_memLp m hm f).toLp (massShellRestrictionFn m hm f)

/-- The Segal field operator as a plain function on Fock space:
    φ(f)(Ψ) = a(f̃_m) Ψ + a†(f̃_m) Ψ

    where f̃_m = massShellRestriction m hm f is the Fourier transform of f
    restricted to the mass shell, and a, a† are the Fock space annihilation
    and creation operators.

    This is the actual quantum field operator for the free scalar field.
    It maps n-particle states to superpositions of (n-1)- and (n+1)-particle
    states. To be promoted to a proper `fieldMap` (linear map on the common
    domain), linearity of creation/annihilation must be proved.

    -- gemini-suggest: To rigorously define the `fieldMap`, prove that `segalFieldFn`
    -- is linear by showing that the `Memℓp` condition in `creation` and `annihilation`
    -- is always satisfied on the "finite particle" subspace $\bigoplus_{n=0}^\infty S^n(h)$.
    -- Promoted `fieldMap` to a `LinearMap` on this dense subspace. For commutation
    -- relations, prove that $[\phi(f), \phi(g)] = i \Delta_m(f, g) I$ by expanding
    -- $\phi(f) = a(f_{on}) + a^\dagger(f_{on})$ and using the Fock space CCR:
    -- $[a(f), a^\dagger(g)] = \langle f, g \rangle_{L^2(d\Omega_m)}$. Verify that the
    -- imaginary part of the inner product corresponds to the Pauli-Jordan propagator.
    -- STATUS: ACCEPTED — Correct, this is the path to making fieldMap work.

    **Physics:** φ(f) creates and annihilates a particle with wave packet f̃_m.
    The operator a(h) + a†(h) is self-adjoint for any h in the one-particle space,
    since the Fock space adjoint of a(h) is a†(h). This gives the correct two-point
    function ⟨Ω, φ(f)φ(g)Ω⟩ = ⟨f̃_m, g̃_m⟩_{L²(dΩ_m)}.

    **Convention note:** Earlier versions used a†(star f̃_m) (i.e., creation with the
    conjugated wavefunction), but this breaks self-adjointness for complex f̃ and
    gives the wrong two-point function. The correct convention per Reed & Simon Vol. II,
    §X.7 and Glimm & Jaffe Ch. 3 is a(h) + a†(h) with the SAME vector h.

    **Reference:** Reed & Simon Vol. II, §X.7; Glimm & Jaffe Ch. 3 -/
noncomputable def segalFieldFn (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    ScalarFockSpace m hm → ScalarFockSpace m hm :=
  fun Ψ =>
    BoseFockSpace.annihilation (OneParticleSpace m hm) (massShellRestriction m hm f) Ψ +
    BoseFockSpace.creation (OneParticleSpace m hm)
      (massShellRestriction m hm f) Ψ

/-! ### Mathlib-debt axioms for the free-scalar Wightman theory (session 239)

The sorry'd fields of `freeScalarField` below are each a well-known QFT
fact that is blocked upstream by missing Mathlib infrastructure (Fock-space
separability, one-particle Poincare representation, second-quantization
machinery). Rather than `sorry` in the `def` body (which is the most
dangerous contagion pattern — see CLAUDE.md §Contagion Awareness), we
lift each unused W-axiom field into a named `private axiom` with citation.

The `.vacuum`, `.fieldMap`, `.vacuum_in_domain`, `.commonDomain`, and
`.vacuum_norm` fields remain concrete (they are used explicitly by
downstream proofs like `freeScalarField_isWightman`). The 7 unused
Poincare-invariance fields below are axiomatized — they are required to
satisfy `WightmanTheory`'s signature but no downstream proof depends on
their specific values.

References:
  * Reed & Simon, Vol. I Thm II.6 (separability of Fock space).
  * Reed & Simon, Vol. II Ch. X.7, Prop X.41, Thm X.41 (Poincare rep).
  * Folland, *Quantum Field Theory*, Ch. 4 (one-particle Wigner rep).
  * Streater & Wightman, *PCT*, Ch. 3, Thm 3-5 (vacuum uniqueness).
-/

/-- **Mathlib debt axiom:** separability of the free-scalar Fock space. -/
private axiom freeScalarField_separable_axiom (m : ℝ) (hm : 0 < m) :
    TopologicalSpace.SeparableSpace (ScalarFockSpace m hm)

/-- **Mathlib debt axiom:** Poincare representation on the free-scalar Fock space,
    constructed via second quantization Γ(U) of the one-particle rep. -/
private axiom freeScalarField_poincareRep_axiom (m : ℝ) (hm : 0 < m) :
    PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)

/-- **Mathlib debt axiom:** group-homomorphism property of the Fock Poincare rep. -/
private axiom freeScalarField_poincareRep_mul_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g₁ g₂ : PoincareCover),
      freeScalarField_poincareRep_axiom m hm (g₁ * g₂) =
      freeScalarField_poincareRep_axiom m hm g₁ *
      freeScalarField_poincareRep_axiom m hm g₂

/-- **Mathlib debt axiom:** identity element of PoincareCover acts as identity on Fock space. -/
private axiom freeScalarField_poincareRep_one_axiom (m : ℝ) (hm : 0 < m) :
    freeScalarField_poincareRep_axiom m hm 1 = 1

/-- **Mathlib debt axiom:** unitarity of the Fock Poincare rep. -/
private axiom freeScalarField_poincareRep_unitary_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (x y : ScalarFockSpace m hm),
      @inner ℂ (ScalarFockSpace m hm) _
        (freeScalarField_poincareRep_axiom m hm g x)
        (freeScalarField_poincareRep_axiom m hm g y) =
      @inner ℂ (ScalarFockSpace m hm) _ x y

/-- **Mathlib debt axiom:** Poincare-invariance of the Fock vacuum (Ω is stabilized). -/
private axiom freeScalarField_vacuum_invariant_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover),
      freeScalarField_poincareRep_axiom m hm g
        (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
      BoseFockSpace.vacuum (OneParticleSpace m hm)

/-- **Mathlib debt axiom:** uniqueness of the Poincare-invariant vacuum (Wigner rep
    irreducibility ⇒ no other invariants). -/
private axiom freeScalarField_vacuum_unique_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (ψ : ScalarFockSpace m hm),
      (∀ g : PoincareCover, freeScalarField_poincareRep_axiom m hm g ψ = ψ) →
      ∃ c : ℂ, ψ = c • (BoseFockSpace.vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm)

/-- **Mathlib debt axiom:** energy-momentum operators for the free scalar field
    on its Fock space (P_μ = second-quantized generators of translations). -/
private axiom freeScalarField_energyMomentumOp_axiom (m : ℝ) (hm : 0 < m) :
    Fin 4 → UnboundedOperator (ScalarFockSpace m hm)

/-- **Mathlib debt axiom:** each P_μ is self-adjoint (Stone's theorem on the
    translation subgroup). -/
private axiom freeScalarField_momentum_selfAdjoint_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (μ : Fin 4), (freeScalarField_energyMomentumOp_axiom m hm μ).IsSelfAdjoint

/-- The scalar Fock space is nontrivial: the vacuum has norm 1, so it is
    a nonzero vector. Feeds `spectral_theoremB`'s `[Nontrivial H]`
    requirement in the definition below. -/
private theorem scalarFockSpace_nontrivial (m : ℝ) (hm : 0 < m) :
    Nontrivial (ScalarFockSpace m hm) := by
  -- Work in `BoseFockSpace` so the norm and the `0` share one instance
  -- chain (the `ScalarFockSpace` instances are defeq but not syntactic,
  -- which is exactly where `rw [norm_zero]` fails).
  have h1 : Nontrivial (BoseFockSpace (OneParticleSpace m hm)) := by
    refine ⟨⟨BoseFockSpace.vacuum (OneParticleSpace m hm), 0, fun h => ?_⟩⟩
    have hn := BoseFockSpace.vacuum_norm (OneParticleSpace m hm)
    rw [h, norm_zero] at hn
    exact zero_ne_one hn
  exact h1

/-- **AXIOM RETIRED s797** (2026-08-06 audit P0 repair). Until s797 this was
    `private axiom freeScalarField_spectralMeasureH_axiom`, asserting an
    all-sets spectral measure of the free Hamiltonian — an object that is
    CH-unsatisfiable at continuous spectrum (s733, Banach–Kuratowski), so
    the axiom asserted something unprovable-in-ZFC and CH-false. At the
    Borel grade the spectral measure EXISTS and is UNIQUE by the in-house
    `spectral_theoremB` (s781), so the axiom became a construction: the
    canonical RMK-lift spectral measure of P₀. (The spectrum-shape claim
    {0} ∪ [m, ∞) of Reed–Simon Prop X.45 was never carried by the type;
    it remains future work, unchanged.) -/
private noncomputable def freeScalarField_spectralMeasureH_def (m : ℝ) (hm : 0 < m) :
    SpectralMeasureB (freeScalarField_energyMomentumOp_axiom m hm 0)
      (freeScalarField_momentum_selfAdjoint_axiom m hm 0) :=
  letI := scalarFockSpace_nontrivial m hm
  canonicalSpectralMeasureB _ _

/-- **Mathlib debt axiom:** joint spectral measure of the 4-momentum operators
    (commuting self-adjoint ops, Reed-Simon Vol I Thm VIII.6).

    **s797 (2026-08-06 audit P0): retyped to `JointSpectralMeasureB`** —
    the all-sets grade it demanded until s797 is CH-unsatisfiable at
    continuous spectrum (s733), so the axiom asserted an object that
    cannot exist; at the Borel grade each per-component `RepresentsBW`
    marginal tie is individually a theorem (`spectral_theoremB`), and only
    the JOINT existence (commuting-family spectral theorem) remains
    genuine debt. The debt shrank to exactly its classical content. -/
private axiom freeScalarField_jointSpectralMeasure_axiom (m : ℝ) (hm : 0 < m) :
    JointSpectralMeasureB (freeScalarField_energyMomentumOp_axiom m hm)
      (freeScalarField_momentum_selfAdjoint_axiom m hm)

/-- **Mathlib debt axiom:** spectral condition — joint support of the 4-momentum
    lies in the forward light cone V+ (Streater-Wightman Axiom W3).
    s797: quantified over measurable sets, matching the Borel-grade field. -/
private axiom freeScalarField_spectralCondition_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      (freeScalarField_jointSpectralMeasure_axiom m hm).pvm.proj S hS = OrthogonalProjection.zero

/-- **The common domain of the free scalar field (session 904):** the
    finite-particle states, the natural dense domain on which the Segal field
    is genuinely linear.

    Until s904 the domain was `⊤`, carried by the private axiom
    `freeScalarField_fieldMap_map_add_axiom` asserting additivity of
    `segalFieldFn` on ALL of Fock space. That axiom was KERNEL-REFUTED
    (`freeScalarField_fieldMap_map_add_yields_false` below; `prop-2026-09-09-002`,
    Mischa's option (a)): additivity fails off the summable class because the
    `dite (Memℓp …)` guard inside `creation`/`annihilation` is homogeneous but
    not additive. The domain is now the one the old docstring itself named as
    "the natural finite-particle-state domain", and additivity there is the
    theorem `segalFieldFn_map_add`.

    A `def` (not an `abbrev`) so that the `ScalarFockSpace`/`BoseFockSpace`
    instance-path mismatch observed in s904 (`rw` fails across the two `SMul`
    paths; `exact` at default transparency works) is confined to one place. -/
noncomputable def scalarFPDomain (m : ℝ) (hm : 0 < m) : Submodule ℂ (ScalarFockSpace m hm) :=
  BoseFockSpace.finiteParticle (OneParticleSpace m hm)

/-- The Segal field preserves the finite-particle domain. -/
theorem segalFieldFn_mem_fp (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {Ψ : ScalarFockSpace m hm} (hΨ : Ψ ∈ scalarFPDomain m hm) :
    segalFieldFn m hm f Ψ ∈ scalarFPDomain m hm :=
  Submodule.add_mem _
    (BoseFockSpace.annihilation_mem_finiteParticle _ _ hΨ)
    (BoseFockSpace.creation_mem_finiteParticle _ _ hΨ)

/-- **RETIRES `freeScalarField_fieldMap_map_add_axiom` (s904).** Additivity of
    the Segal field on the finite-particle domain, where every
    `dite (Memℓp …)` takes its good branch. On `⊤` the statement is FALSE —
    `freeScalarField_fieldMap_map_add_yields_false`. -/
theorem segalFieldFn_map_add (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {x y : ScalarFockSpace m hm}
    (hx : x ∈ scalarFPDomain m hm) (hy : y ∈ scalarFPDomain m hm) :
    segalFieldFn m hm f (x + y) = segalFieldFn m hm f x + segalFieldFn m hm f y := by
  unfold segalFieldFn
  have h1 := BoseFockSpace.annihilation_add_of_finite (OneParticleSpace m hm)
    (massShellRestriction m hm f) hx hy
  have h2 := BoseFockSpace.creation_add_of_finite (OneParticleSpace m hm)
    (massShellRestriction m hm f) hx hy
  -- `rw` fails across the `ScalarFockSpace`/`BoseFockSpace` instance paths
  -- (s904); unify at default transparency with `exact`.
  exact (congrArg₂ (· + ·) h1 h2).trans (add_add_add_comm _ _ _ _)

/-- **Mathlib debt axiom (s904):** the axiomatized Fock Poincaré representation
    preserves the finite-particle domain. For the true second quantization
    `Γ(U)` this is immediate — `Γ(U)` acts sectorwise as `U^{⊗n}`, hence maps
    each n-particle sector to itself — but `freeScalarField_poincareRep_axiom`
    supplies an OPAQUE continuous linear map with no sectorwise structure, so
    the invariance is not derivable in-tree and must be asserted alongside it.
    Introduced when `commonDomain` moved from `⊤` (where `poincareRep_domain`
    was `Submodule.mem_top`) to the finite-particle domain, replacing the
    REFUTED top-domain additivity axiom: net −1 false axiom, +1 true one.

    Charter (in-house) retirement plan: the SAME
    `PhysProof/Physics/QFT/FreeField/SecondQuantization.lean` build (charter
    Layer 8) already named as `freeScalarField_poincareRep_axiom`'s plan —
    once `Γ(U)` is a sectorwise construction rather than an axiom, this is
    `rfl`-grade and discharges in the same commit; it cannot outlive
    `poincareRep_axiom`. Reed-Simon Vol. II §X.7. -/
private axiom freeScalarField_poincareRep_domain_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
        freeScalarField_poincareRep_axiom m hm g x ∈ scalarFPDomain m hm

/-- `Memℓp` at exponent 2 is invariant under a nonzero scalar (s904). The
    forward direction is Mathlib's `Memℓp.const_smul`; the converse rescales
    by `c⁻¹`. This is the whole reason the scalar-multiplication linearity of
    the Segal field holds on the FULL Fock space while additivity does not:
    the `dite (Memℓp …)` guard inside `BoseFockSpace.creation` /
    `annihilation` is a *homogeneous* condition (a scalar cannot move a
    component family into or out of ℓ²) but not an *additive* one. -/
private lemma memℓp_two_smul_iff {E : ℕ → Type*} [∀ i, NormedAddCommGroup (E i)]
    [∀ i, NormedSpace ℂ (E i)] {g : ∀ i, E i} {c : ℂ} (hc : c ≠ 0) :
    Memℓp (c • g) 2 ↔ Memℓp g 2 := by
  refine ⟨fun h => ?_, fun h => h.const_smul c⟩
  have := h.const_smul c⁻¹
  rwa [smul_smul, inv_mul_cancel₀ hc, one_smul] at this

/-- **Creation is homogeneous on the whole Fock space** (s904), not only on
    finite-particle states. For `c = 0` both sides vanish by `creation_zero`;
    for `c ≠ 0` the component family of `c • Ψ` is `c •` the component family
    of `Ψ` (each `creationH` is a CLM), so the `Memℓp` branch condition is
    invariant (`memℓp_two_smul_iff`) and both `dite`s take the same branch. -/
private lemma creation_smul_full {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] (g : h) (c : ℂ) (Ψ : BoseFockSpace h) :
    BoseFockSpace.creation h g (c • Ψ) = c • BoseFockSpace.creation h g Ψ := by
  by_cases hc : c = 0
  · subst hc; rw [zero_smul, zero_smul, BoseFockSpace.creation_zero]
  · have hcomp : (fun n : ℕ => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => BoseFockSpace.creationH h g k ((c • Ψ).1 k)) =
        c • ((fun n : ℕ => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => BoseFockSpace.creationH h g k (Ψ.1 k)) :
          (n : ℕ) → BosonNParticleSpace h n) := by
      funext n
      match n with
      | 0 => change (0 : BosonNParticleSpace h 0) = c • (0 : BosonNParticleSpace h 0); rw [smul_zero]
      | k + 1 =>
        change BoseFockSpace.creationH h g k (c • Ψ.1 k) =
          c • BoseFockSpace.creationH h g k (Ψ.1 k)
        exact map_smul _ c _
    have hiff : Memℓp (fun n : ℕ => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => BoseFockSpace.creationH h g k ((c • Ψ).1 k)) 2 ↔
        Memℓp (fun n : ℕ => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => BoseFockSpace.creationH h g k (Ψ.1 k)) 2 := by
      rw [hcomp]; exact memℓp_two_smul_iff hc
    simp only [BoseFockSpace.creation]
    split
    · rename_i h1
      split
      · rename_i h2
        apply Subtype.ext; funext n
        exact congrFun hcomp n
      · rename_i h2; exact absurd (hiff.mp h1) h2
    · rename_i h1
      split
      · rename_i h2; exact absurd (hiff.mpr h2) h1
      · rw [smul_zero]

/-- **Annihilation is homogeneous on the whole Fock space** (s904). Same
    mechanism as `creation_smul_full`, with `annihilation_zero` for `c = 0`. -/
private lemma annihilation_smul_full {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h]
    [CompleteSpace h] (g : h) (c : ℂ) (Ψ : BoseFockSpace h) :
    BoseFockSpace.annihilation h g (c • Ψ) = c • BoseFockSpace.annihilation h g Ψ := by
  by_cases hc : c = 0
  · subst hc; rw [zero_smul, zero_smul, BoseFockSpace.annihilation_zero]
  · have hcomp : (fun n : ℕ => BoseFockSpace.annihilationH h g n ((c • Ψ).1 (n + 1))) =
        c • (fun n : ℕ => BoseFockSpace.annihilationH h g n (Ψ.1 (n + 1))) := by
      funext n
      change BoseFockSpace.annihilationH h g n (c • Ψ.1 (n + 1)) =
        c • BoseFockSpace.annihilationH h g n (Ψ.1 (n + 1))
      exact map_smul _ c _
    have hiff : Memℓp (fun n : ℕ => BoseFockSpace.annihilationH h g n ((c • Ψ).1 (n + 1))) 2 ↔
        Memℓp (fun n : ℕ => BoseFockSpace.annihilationH h g n (Ψ.1 (n + 1))) 2 := by
      rw [hcomp]; exact memℓp_two_smul_iff hc
    simp only [BoseFockSpace.annihilation]
    split
    · rename_i h1
      split
      · rename_i h2
        apply Subtype.ext; funext n
        exact congrFun hcomp n
      · rename_i h2; exact absurd (hiff.mp h1) h2
    · rename_i h1
      split
      · rename_i h2; exact absurd (hiff.mpr h2) h1
      · rw [smul_zero]

/-- The Segal field is homogeneous on the whole Fock space (s904):
    `φ(f)(c • Ψ) = c • φ(f) Ψ`. Composition of the two full-domain lemmas. -/
private lemma segalFieldFn_smul (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) (c : ℂ)
    (Ψ : ScalarFockSpace m hm) :
    segalFieldFn m hm f (c • Ψ) = c • segalFieldFn m hm f Ψ := by
  -- `ScalarFockSpace` is a `def` over `BoseFockSpace`, so the two `SMul`
  -- instance paths differ syntactically; unify at default transparency
  -- with `exact` rather than keyed `rw`.
  unfold segalFieldFn
  have h1 := annihilation_smul_full (h := OneParticleSpace m hm) (massShellRestriction m hm f) c Ψ
  have h2 := creation_smul_full (h := OneParticleSpace m hm) (massShellRestriction m hm f) c Ψ
  exact (congrArg₂ (· + ·) h1 h2).trans (smul_add c _ _).symm

/-- **Scalar-multiplication linearity of the Segal field operator on the (top)
    common domain — PROVED (s904).** Until session 904 this was a `private
    axiom` whose docstring read "Same blocker as
    `freeScalarField_fieldMap_map_add_axiom`". That was wrong in both
    directions:

    * this statement is TRUE on the top domain and is now a theorem —
      `segalFieldFn_smul` + `Subtype.ext`; closure
      `[propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]`
      (the last is FockSpace's permanent inner-product-instance debt,
      unavoidable in any statement about this Fock space), no `sorryAx`;
    * its sibling `freeScalarField_fieldMap_map_add_axiom` is FALSE on the
      top domain: kernel-refuted by `freeScalarField_fieldMap_map_add_yields_false`
      (META/batch1-soundness-2026-09-08, probes S8-fieldmap-*; filed as
      `prop-2026-09-09-002`, open, Level 3). Additivity fails because the
      `dite (Memℓp …)` guard is homogeneous but not additive: an escaper
      `Φ ∉ D(a†)` plus the vacuum lands off the summable class while each
      summand's image does not.

    The `_axiom` suffix is retained deliberately so that the census JSONs
    and `Axioms/MathLibDebt.lean`'s ledger string keep resolving; the
    declaration is a `theorem`, and the guard block at the end of the file
    asserts it sorry-free. Since the option-(a) narrowing landed (same
    session) the constructor below no longer consumes this `⊤`-domain form:
    its `map_smul'` is `segalFieldFn_smul` applied on the finite-particle
    domain. This theorem stands as the record that homogeneity, unlike
    additivity, never needed the narrowing.
    Reed-Simon Vol II §X.7. -/
private theorem freeScalarField_fieldMap_map_smul_axiom (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4) :
    ∀ (c : ℂ) (x : (⊤ : Submodule ℂ (ScalarFockSpace m hm))),
      (⟨segalFieldFn m hm f ((c • x).val), Submodule.mem_top⟩ :
        (⊤ : Submodule ℂ (ScalarFockSpace m hm))) =
      (RingHom.id ℂ) c • ⟨segalFieldFn m hm f x.val, Submodule.mem_top⟩ := by
  intro c x
  apply Subtype.ext
  change segalFieldFn m hm f (c • x.val) = c • segalFieldFn m hm f x.val
  exact segalFieldFn_smul m hm f c x.val

#check @freeScalarField_fieldMap_map_smul_axiom
#print axioms freeScalarField_fieldMap_map_smul_axiom

/-- **Mathlib debt axiom:** full Poincare covariance of the free scalar field
    (Streater-Wightman Axiom W6 for spin-0 fields). The `spinRep` is trivial (1)
    for scalar fields, so the covariance reduces to
    `U(g) φ(f) x = φ(g·f) (U(g) x)`.

    **s799 (2026-08-06 audit P0 §2):** restated with the transformed
    vector PINNED to `U(g) x`, matching the repaired `WightmanTheory`
    `covariance` field — the pre-s799 form existentially quantified an
    `x'` never related to `x`. The axiom's debt grew by exactly the pin
    its Streater-Wightman citation always claimed.

    **s919 (sign repair):** this statement reads the one-particle restriction
    through `segalFieldFn`. Its TEXT is unchanged, but its elaborated meaning
    changed when `massShellRestrictionFn` moved from 𝓕 to 𝓕⁻. Under the
    pre-s919 forward-transform convention, this statement together with
    vacuum invariance, the Stone tie, the joint spectral measure and the
    spectral condition derived `False`
    (`FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent`). After the
    repair the same derivation gives positive one-particle energy
    (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`). Paper-level model
    of the repaired family, not kernel-checked: the second quantisation of
    `(u(a,A)h)(p) = e^{+2πi⟨a, ι(p)⟩} h(φ_Λ(p))`, where `ι(φ_Λ p) = Λᵀ ι(p)`. -/
private axiom freeScalarField_covariance_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4)
      (x : ScalarFockSpace m hm), x ∈ scalarFPDomain m hm →
      freeScalarField_poincareRep_axiom m hm g (segalFieldFn m hm f x) =
      ∑ _β : Unit, (1 : ℂ) •
        segalFieldFn m hm (poincareActTestFn g f)
          (freeScalarField_poincareRep_axiom m hm g x)
    -- s904: binder narrowed from `⊤` to the finite-particle domain together with
    -- `commonDomain`; the statement is on the underlying Fock vectors and the
    -- structure field wraps it (`covariance := fun g α f x => … x.val x.2`).

/-- **Mathlib debt axiom (s799, 2026-08-06 audit P0 §3):** Stone tie for
    the free scalar field — the translation subgroup t ↦ U(t·e_μ, 1) of
    the (axiomatized) Fock Poincare representation is a strongly
    continuous unitary group whose generator is exactly the
    (axiomatized) second-quantized energy-momentum operator P_μ.
    This supplies the repaired `WightmanTheory.translations_generated`
    field at the only construction site.

    **Why an axiom and not a proof:** `poincareRep` and
    `energyMomentumOp` are themselves Mathlib-debt axioms here (no
    second-quantization machinery in-tree), so there is genuinely no
    data path from which to PROVE the tie — asserting it is the honest
    minimum, and is strictly required for the constructor to satisfy
    the repaired structure (an optional-with-default field would re-hide
    the s796 one-link gap).

    **Retirement plan (names the discharged Stone layer):** build the
    second-quantized dΓ generators (SecondQuantization.lean, charter
    Layer 8) so that the translation subgroup is BY CONSTRUCTION the
    spectral unitary group of a represented spectral measure of P_μ;
    then this axiom discharges from the s797/s798 unconditional Stone
    layer — `stones_theorem_forward_borel_unconditional` /
    `spectralGenerator_extends_borel_unconditional` /
    `spectralGenerator_restriction_borel_unconditional` (Borel grade since
    s904; the measurable-grade originals deleted s905) +
    `spectralUnitaryGroup_strong_continuity` (StonesTheorem.lean) —
    with no remaining hypothesis (the Stone-quotient hypothesis was
    discharged at the spectral group, s797/s798).

    Reed-Simon Vol. I Thm VIII.8 (Stone); Vol. II §X.7 (dΓ). -/
private axiom freeScalarField_translations_generated_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (μ : Fin 4),
      ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm =
          freeScalarField_poincareRep_axiom m hm
            ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf
          (freeScalarField_energyMomentumOp_axiom m hm μ) ∧
        (freeScalarField_energyMomentumOp_axiom m hm μ).IsExtensionOf
          G.generator

/-- **Mathlib debt axiom:** locality / microcausality of the free scalar field.
    Bosonic commutation for spacelike-separated test functions; follows from
    the CCR + vanishing of the Pauli-Jordan function off the light cone
    (Streater-Wightman §3.3). -/
private axiom freeScalarField_locality_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (_α _β : Unit) (f g : SchwartzSpace4),
      (∀ (x y : EuclideanSpace ℝ (Fin 4)),
        f.toFun x ≠ 0 → g.toFun y ≠ 0 →
        lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                     (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
      ∀ (x : ScalarFockSpace m hm), x ∈ scalarFPDomain m hm →
        segalFieldFn m hm f (segalFieldFn m hm g x) =
        segalFieldFn m hm g (segalFieldFn m hm f x)
    -- s904: binder narrowed from `⊤` to the finite-particle domain together with
    -- `commonDomain`; stated on the underlying Fock vectors, wrapped by the field.

/-- The free scalar field operator φ(f) = a(f̃) + a†(f̃).

    φ(f) maps n-particle states to superpositions of (n−1)- and
    (n+1)-particle states.

    Session 239: 7 Poincare-related sorry'd sub-fields lifted into
    named `private axiom` declarations above. Concrete fields
    (`.vacuum`, `.fieldMap`, etc.) retain their explicit values.

    **Session 904 (`prop-2026-09-09-002`, option (a)):** `commonDomain` is the
    finite-particle submodule `scalarFPDomain m hm`, not `⊤`. Both linearity
    fields of `fieldMap` are THEOREMS (`segalFieldFn_map_add` on the domain,
    `segalFieldFn_smul` everywhere); `poincareRep_domain` is the one new
    axiom `freeScalarField_poincareRep_domain_axiom`. The def carries no
    `sorry` (the former `@[nolint sorryInDef]` was stale since s239). -/
noncomputable def freeScalarField (m : ℝ) (hm : 0 < m) :
    WightmanTheory Unit (ScalarFockSpace m hm) where
  separable := freeScalarField_separable_axiom m hm
  commonDomain := scalarFPDomain m hm
  domain_dense := BoseFockSpace.finiteParticle_dense (OneParticleSpace m hm)
  vacuum := BoseFockSpace.vacuum (OneParticleSpace m hm)
  vacuum_in_domain := BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm)
  vacuum_norm := BoseFockSpace.vacuum_norm (OneParticleSpace m hm)
  poincareRep := freeScalarField_poincareRep_axiom m hm
  poincareRep_mul := freeScalarField_poincareRep_mul_axiom m hm
  poincareRep_one := freeScalarField_poincareRep_one_axiom m hm
  poincareRep_unitary := freeScalarField_poincareRep_unitary_axiom m hm
  vacuum_invariant := freeScalarField_vacuum_invariant_axiom m hm
  vacuum_unique := freeScalarField_vacuum_unique_axiom m hm
  energyMomentumOp := freeScalarField_energyMomentumOp_axiom m hm
  momentum_selfAdjoint := freeScalarField_momentum_selfAdjoint_axiom m hm
  translations_generated := freeScalarField_translations_generated_axiom m hm
  spectralMeasureH := freeScalarField_spectralMeasureH_def m hm
  jointSpectralMeasure := freeScalarField_jointSpectralMeasure_axiom m hm
  spectralCondition := freeScalarField_spectralCondition_axiom m hm
  fieldMap := fun _ f =>
    { toFun := fun x => ⟨segalFieldFn m hm f x.val, segalFieldFn_mem_fp m hm f x.2⟩
      map_add' := fun x y => Subtype.ext (segalFieldFn_map_add m hm f x.2 y.2)
      map_smul' := fun c x => Subtype.ext (segalFieldFn_smul m hm f c x.val) }
  spinRep := fun _ _ _ => 1
    -- Scalar field: trivial spin representation S(A) = 1 for all A in SL(2,C).
    -- FieldIndex = Unit, so the "matrix" is 1x1 with entry 1.
  poincareRep_domain := fun g x => freeScalarField_poincareRep_domain_axiom m hm g x.val x.2
    -- s904: the one new (true) axiom of the option-(a) narrowing.
  covariance := fun g α f x => freeScalarField_covariance_axiom m hm g α f x.val x.2
  locality := fun α β f g hsep x =>
    Subtype.ext (freeScalarField_locality_axiom m hm α β f g hsep x.val x.2)
  -- Session 239: all sorry'd sub-fields lifted into named `private axiom`
  -- declarations above. See ScalarField.lean lines 750-900 for the
  -- individual Mathlib-debt axioms with citations.

/-- There exists a nonzero complex Schwartz function at any given point.
    Uses `exists_contDiff_tsupport_subset` to get a smooth bump function with value 1
    at the point, then embeds it into ℂ via `Complex.ofRealCLM`. -/
private lemma exists_schwartz_ne_zero_at (x₀ : EuclideanSpace ℝ (Fin 4)) :
    ∃ h : SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ, h x₀ ≠ 0 := by
  obtain ⟨g, _, hg_compact, hg_smooth, _, hg_one⟩ :=
    exists_contDiff_tsupport_subset (s := Set.univ) (x := x₀) (n := ⊤) (by exact Filter.univ_mem)
  refine ⟨(hg_compact.toSchwartzMap hg_smooth).postcompCLM Complex.ofRealCLM, ?_⟩
  simp only [SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply]
  change ¬(Complex.ofReal (g x₀) = 0); rw [hg_one]
  exact Complex.ofReal_ne_zero.mpr one_ne_zero

/-- If `massShellRestrictionFn` is nonzero at some point, then the L² element
    `massShellRestriction` is nonzero. Uses `Continuous.ae_eq_iff_eq` with
    `massShellMeasure_isOpenPosMeasure` to turn ae equality into pointwise equality. -/
private lemma massShellRestriction_ne_zero_of_fn_ne_zero (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    (p₀ : EuclideanSpace ℝ (Fin 3)) (hp₀ : massShellRestrictionFn m hm f p₀ ≠ 0) :
    massShellRestriction m hm f ≠ 0 := by
  intro heq; apply hp₀
  have hcont := massShellRestrictionFn_continuous m hm f
  have hae : massShellRestrictionFn m hm f =ᵐ[massShellMeasure m hm] 0 := by
    have h1 := MeasureTheory.MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm f)
    have h2 : (massShellRestriction m hm f :
        MeasureTheory.Lp ℂ 2 (massShellMeasure m hm)) = 0 := heq
    change (MeasureTheory.MemLp.toLp _ _) = 0 at h2
    rw [h2] at h1
    exact h1.symm.trans (MeasureTheory.Lp.coeFn_zero _ _ _)
  exact congr_fun
    ((Continuous.ae_eq_iff_eq (massShellMeasure m hm) hcont continuous_const).mp hae) p₀

/-- There exists a Schwartz test function whose mass shell restriction is nonzero.

    **Proof strategy:** The inverse Fourier transform is a bijection on Schwartz space.
    Pick any nonzero complex Schwartz function h at the mass shell point (m,0,0,0).
    Take g = 𝓕 h (so 𝓕⁻ g = h), decompose g into real + i·imaginary parts (both real
    Schwartz functions). By linearity of 𝓕⁻,
    𝓕⁻(toComplexSchwartz(Re g)) + i·𝓕⁻(toComplexSchwartz(Im g))
    evaluates to h at the mass shell point, which is nonzero. So at least one of the
    two real Schwartz functions has a nonzero mass shell restriction. (s919: the
    roles of 𝓕 and 𝓕⁻ swapped with the sign repair of `massShellRestrictionFn`.)

    **Reference:** Reed & Simon Vol. II, §X.7 -/
theorem massShellRestriction_nonzero (m : ℝ) (hm : 0 < m) :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 := by
  -- Step 1: Pick h nonzero at mass shell point x₀ = (m, 0, 0, 0)
  obtain ⟨h, hh⟩ := exists_schwartz_ne_zero_at (massShellEmbed m hm 0)
  -- Step 2: g = 𝓕 h, so 𝓕⁻ g = h
  set g := FourierTransform.fourier h
  -- Step 3: Decompose into real/imaginary Schwartz parts
  set g_re : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.reCLM g
  set g_im : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.imCLM g
  set a := toComplexSchwartz g_re
  set b := toComplexSchwartz g_im
  -- Decomposition: g = a + I • b  (since z = ofReal(re z) + I * ofReal(im z))
  have hdecomp : g = a + Complex.I • b := by
    change g = g_re.postcompCLM Complex.ofRealCLM + Complex.I • g_im.postcompCLM Complex.ofRealCLM
    ext x; simp [SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply]
    rw [mul_comm]; exact (Complex.re_add_im (g x)).symm
  -- Step 4: By linearity of 𝓕⁻, 𝓕⁻ a + I • 𝓕⁻ b = h
  have hFg : FourierTransform.fourierInv a + Complex.I • FourierTransform.fourierInv b = h := by
    have h1 : FourierTransform.fourierInv g = h := FourierTransform.fourierInv_fourier_eq h
    have h2 : FourierTransform.fourierInv g =
        FourierTransform.fourierInv a + Complex.I • FourierTransform.fourierInv b := by
      conv_lhs => rw [hdecomp]
      rw [FourierTransform.fourierInv_add, FourierTransform.fourierInv_smul]
    rw [← h1, h2]
  -- Step 5: Evaluate at mass shell point — at least one summand is nonzero
  have heval : (FourierTransform.fourierInv a) (massShellEmbed m hm 0) +
      Complex.I * (FourierTransform.fourierInv b) (massShellEmbed m hm 0) =
      h (massShellEmbed m hm 0) := by
    have := congr_fun (congr_arg SchwartzMap.toFun hFg) (massShellEmbed m hm 0)
    simpa [smul_eq_mul] using this
  by_cases hre : (FourierTransform.fourierInv a) (massShellEmbed m hm 0) ≠ 0
  · exact ⟨g_re, massShellRestriction_ne_zero_of_fn_ne_zero m hm g_re 0 hre⟩
  · push_neg at hre
    have him : (FourierTransform.fourierInv b) (massShellEmbed m hm 0) ≠ 0 := fun h0 =>
      hh (by rw [← heval, hre, h0, mul_zero, zero_add])
    exact ⟨g_im, massShellRestriction_ne_zero_of_fn_ne_zero m hm g_im 0 him⟩

/-- **REFUTATION (s903 audit S8, landed s904).** Until s904 this file carried

    ```
    private axiom freeScalarField_fieldMap_map_add_axiom (m : ℝ) (hm : 0 < m)
        (f : SchwartzSpace4) :
        ∀ (x y : (⊤ : Submodule ℂ (ScalarFockSpace m hm))),
          (⟨segalFieldFn m hm f ((x + y).val), Submodule.mem_top⟩ :
            (⊤ : Submodule ℂ (ScalarFockSpace m hm))) =
          ⟨segalFieldFn m hm f x.val, Submodule.mem_top⟩ +
          ⟨segalFieldFn m hm f y.val, Submodule.mem_top⟩
    ```

    — additivity of the Segal field on ALL of Fock space, for every test
    function. Taking that exact statement as a HYPOTHESIS derives `False`,
    for every `m > 0`: `massShellRestriction_nonzero` supplies a test function
    with nonzero one-particle image `f̃`, `DomainEscaper.exists_creation_domain_escaper`
    constructs `Φ ∈ lp²` whose creation image escapes `lp²`, and
    `DomainEscaper.segalFn_not_additive` shows `φ(f)(Φ + Ω) ≠ φ(f)Φ + φ(f)Ω`.

    The axiom is ABSENT from this theorem's closure (its statement is a
    hypothesis), so the refutation survives the axiom's deletion and is a
    single-hypothesis refutation with no joint-inconsistency ambiguity.
    Closure: `[propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]`
    — the last is FockSpace's permanent inner-product-instance debt, present
    in every statement about this Fock space and NOT the axiom under test,
    which is why the guard is `assert_no_sorry` rather than `assert_pure_kernel`.
    Registered in `.refuted-axioms.json`; `prop-2026-09-09-002`. -/
theorem freeScalarField_fieldMap_map_add_yields_false (m : ℝ) (hm : 0 < m)
    (hax : ∀ (f : SchwartzSpace4) (x y : (⊤ : Submodule ℂ (ScalarFockSpace m hm))),
      (⟨segalFieldFn m hm f ((x + y).val), Submodule.mem_top⟩ :
        (⊤ : Submodule ℂ (ScalarFockSpace m hm))) =
      ⟨segalFieldFn m hm f x.val, Submodule.mem_top⟩ +
      ⟨segalFieldFn m hm f y.val, Submodule.mem_top⟩) :
    False := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  obtain ⟨Φ, hΦ⟩ := BoseFockSpace.DomainEscaper.exists_creation_domain_escaper
    (massShellRestriction m hm f) hf
  refine BoseFockSpace.DomainEscaper.segalFn_not_additive
    (massShellRestriction m hm f) hf Φ hΦ (fun x y => ?_)
  exact Subtype.ext_iff.mp (hax f ⟨x, Submodule.mem_top⟩ ⟨y, Submodule.mem_top⟩)

/-- **The segalFieldFn applied to the vacuum equals creation of the
    mass shell restriction applied to the vacuum.**

    This follows from annihilation killing the vacuum:
    φ(f)|0⟩ = (a(f̃) + a†(f̃))|0⟩ = 0 + a†(f̃)|0⟩ = a†(f̃)|0⟩. -/
theorem segalFieldFn_vacuum (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    segalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
    BoseFockSpace.creation (OneParticleSpace m hm)
      (massShellRestriction m hm f)
      (BoseFockSpace.vacuum (OneParticleSpace m hm)) := by
  unfold segalFieldFn
  rw [BoseFockSpace.vacuum_annihilation]
  simp [zero_add]

/-- **The free scalar field is a nontrivial Wightman theory.**

    The Wightman axioms (W0-W7) are encoded in the `WightmanTheory` structure,
    which `freeScalarField` already constructs. The remaining mathematical
    content is that this theory is **nontrivial**: there exists a test function
    f such that φ(f)Ω is not proportional to Ω. Physically, this means the
    field creates genuine single-particle excitations from the vacuum.

    The proof uses the sector decomposition:
    - φ(f)Ω = a†(f̃)Ω lives in sector 1 (one-particle space)
    - c·Ω lives in sector 0 (vacuum sector)
    Since these are in different sectors, φ(f)Ω = c·Ω forces c = 0 and
    then φ(f)Ω = 0, which is false when f̃ ≠ 0 (by the CCR on vacuum:
    a(g)(a†(g)Ω) = ‖g‖²Ω ≠ 0).

    **Reference:** Reed & Simon Vol. II, §X.7; Glimm & Jaffe Ch. 3 -/
theorem freeScalarField_isWightman (m : ℝ) (hm : 0 < m) :
    (freeScalarField m hm).isNontrivial := by
  -- isNontrivial: ∃ alpha f, ¬ ∃ c, fieldMap alpha f vacD = c • vacD
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  refine ⟨(), f, ?_⟩
  -- Goal: ¬ ∃ c, fieldMap () f vacD = ⟨c • vacuum, _⟩
  -- Unfold the let and negation
  change ¬ ∃ (c : ℂ), (freeScalarField m hm).fieldMap () f
    ⟨(freeScalarField m hm).vacuum, (freeScalarField m hm).vacuum_in_domain⟩ =
    ⟨c • (freeScalarField m hm).vacuum,
      (freeScalarField m hm).commonDomain.smul_mem c (freeScalarField m hm).vacuum_in_domain⟩
  intro ⟨c, hc⟩
  -- Extract equality of underlying Fock space elements
  have heq : segalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
      c • (BoseFockSpace.vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm) := by
    have h := Subtype.ext_iff.mp hc
    exact h
  -- segalFieldFn on vacuum = creation(f̃)(vacuum)  (annihilation kills vacuum)
  rw [segalFieldFn_vacuum] at heq
  -- Now: creation(f̃)(vacuum) = c • vacuum
  set vac := BoseFockSpace.vacuum (OneParticleSpace m hm) with hvac_def
  set g := massShellRestriction m hm f with hg_def
  -- Step 1: Show c = 0 by sector comparison.
  -- Sector 0 of creation(g)(vac) = 0, but sector 0 of c • vac = c • vac₀.
  -- Since vac₀ ≠ 0, we must have c = 0.
  have hc_zero : c = 0 := by
    by_contra hc_ne
    have h0 : (BoseFockSpace.creation (OneParticleSpace m hm) g vac).1 0 = 0 :=
      BoseFockSpace.creation_vacuum_component _ _ 0
    have heq0 : (BoseFockSpace.creation (OneParticleSpace m hm) g vac).1 0 =
        (c • vac : ScalarFockSpace m hm).1 0 := congr_arg (·.1 0) heq
    rw [h0] at heq0
    have hvac0_ne : vac.1 0 ≠ 0 := by
      intro h_zero
      have hvac_zero : vac = 0 := by
        apply Subtype.ext; funext n
        match n with
        | 0 => exact h_zero
        | n + 1 =>
          change (BoseFockSpace.vacuum (OneParticleSpace m hm)).1 (n + 1) = 0
          simp only [BoseFockSpace.vacuum]
          exact lp.single_apply_ne 2 0 _ (by omega)
      have : ‖vac‖ = 0 := by rw [hvac_zero, norm_zero]
      linarith [BoseFockSpace.vacuum_norm (OneParticleSpace m hm)]
    exact hvac0_ne (smul_eq_zero.mp heq0.symm |>.resolve_left hc_ne)
  -- Step 2: c = 0 so creation(g)(vac) = 0
  rw [hc_zero, zero_smul] at heq
  -- Step 3: Use ccr_vacuum to derive g = 0.
  -- ccr_vacuum: a(g)(a†(g)|0⟩) - a†(g)(a(g)|0⟩) = ⟨g,g⟩|0⟩
  -- Since a†(g)|0⟩ = 0 (heq) and a(g)|0⟩ = 0 (vacuum_annihilation):
  -- 0 - 0 = ⟨g,g⟩|0⟩, so ⟨g,g⟩ = 0, so g = 0.
  have hccr := BoseFockSpace.ccr_vacuum (OneParticleSpace m hm) g g
  rw [heq, BoseFockSpace.vacuum_annihilation, BoseFockSpace.creation_zero,
      BoseFockSpace.annihilation_zero] at hccr
  simp only [sub_zero] at hccr
  have h_inner_zero : (inner (𝕜 := ℂ) g g : ℂ) = 0 := by
    by_contra h_ne
    have hvac_ne : vac ≠ 0 := by
      intro h; have := congr_arg (‖·‖) h
      simp only [norm_zero] at this
      linarith [BoseFockSpace.vacuum_norm (OneParticleSpace m hm)]
    exact hvac_ne (smul_eq_zero.mp hccr.symm |>.resolve_left h_ne)
  -- g = massShellRestriction = 0 contradicts hf
  exact hf (inner_self_eq_zero.mp h_inner_zero)

/-- **The free scalar field has mass gap m.**

    The spectrum of H is σ(H) = {0} ∪ [m, ∞) in the physicist's units.

    **Normalisation note (s919).** `massShellRestrictionFn` uses Mathlib's 2π-normalised
    Fourier kernel. After the s919 sign repair, the time-translation generator `P 0` acts
    on one-particle states as `2π ω_p`. In the intended model, in this file's formal
    convention, its spectrum is `{0} ∪ [2π m, ∞)` and the sharp gap is `2π m`. The
    conclusion `hasMassGap m` stays satisfiable there, since `(0, m) ⊆ (0, 2π m)` and
    `[2π m, ∞) ⊆ [m, ∞)`, but it is not sharp. This statement is unchanged by the repair;
    it is conditional on its two spectral hypotheses. -/
theorem freeScalarField_massGap (m : ℝ) (hm : 0 < m)
    (h_vanish_below_gap : ∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo 0 m →
      (freeScalarField m hm).spectralMeasureH.pvm.proj S hS = OrthogonalProjection.zero)
    (h_nonzero_above_gap :
      (freeScalarField m hm).spectralMeasureH.pvm.proj (Set.Ici m) measurableSet_Ici
        ≠ OrthogonalProjection.zero) :
    (freeScalarField m hm).hasMassGap m := by
  -- hasMassGap unfolds (s797: at the Borel grade) to
  -- 0 < m ∧ vanishing-below-m ∧ nonzero-above-m.
  -- The first conjunct is hm; the other two are taken as hypotheses.
  unfold WightmanTheory.hasMassGap HasMassGapB BorelPVM.HasGap
  exact ⟨hm, h_vanish_below_gap, h_nonzero_above_gap⟩
  -- NOTE: Conditional form (session 210 iter3). Both spectral measure
  -- properties depend on the `spectralMeasureH` field of `freeScalarField`,
  -- which is currently sorry'd (blocked by `energyMomentumOp` and
  -- `spectralMeasureH` construction — downstream consumers of Fock-space
  -- infrastructure). Once those fields are filled in, the two hypotheses
  -- can be discharged from the concrete spectral decomposition
  -- σ(H) = {0} ∪ [m, ∞) of the free Hamiltonian.
  -- SORRY STATUS: Free scalar field has mass gap m
  -- DIFFICULTY: medium (once energyMomentumOp and spectralMeasureH are filled)
  -- STRATEGY:
  --   1. Show H|0⟩ = 0 (vacuum has zero energy)
  --   2. Show H|p⟩ = ω_p|p⟩ ≥ m|p⟩ (single-particle spectrum ≥ m)
  --      INFRASTRUCTURE READY: `onShellEnergy_ge_mass` proves ω_p ≥ m
  --   3. Show n-particle states have energy ≥ nm (sums of on-shell energies)
  --      INFRASTRUCTURE READY: `multiParticle_energy_bound` proves ∑ω(pᵢ) ≥ nm
  --   4. Show the gap is *exactly* m (infimum achieved at p = 0)
  --      INFRASTRUCTURE READY: `onShellEnergy_eq_mass_iff` proves ω_p = m ↔ p = 0
  --   5. Conclude σ(H) = {0} ∪ [m, ∞) so E((0,m)) = 0 and E([m,∞)) ≠ 0
  -- BLOCKED BY: energyMomentumOp (sorry'd), spectralMeasureH (sorry'd)
  -- NOTE: 0 < m proved from hm; spectral measure conditions blocked by sorry'd defs
  -- REFERENCE: Reed & Simon Vol. II, Prop X.45

set_option maxHeartbeats 800000 in
-- Fock space inner product unfolding + lp machinery exceeds default heartbeats
/-- **The smeared 2-point function of the free scalar field equals the
    inner product of mass shell restrictions.**

    For test functions f, g ∈ S(ℝ⁴):
      ⟨Ω, φ(f) φ(g) Ω⟩ = ⟨f̃_m, g̃_m⟩_{L²(dΩ_m)}

    where f̃_m = massShellRestriction m hm f is the Fourier transform of f
    restricted to the mass shell, and ⟨·,·⟩_{L²(dΩ_m)} is the inner product
    in the one-particle Hilbert space L²(ℝ³, dΩ_m).

    In the pointwise (distributional) sense, this is the statement that the
    Wightman 2-point function W₂(x,y) = ⟨Ω, φ(x)φ(y)Ω⟩ equals the
    positive-frequency Pauli-Jordan propagator:
      W₂(x,y) = Δ⁺_m(x−y) = ∫ e^{−ip·(x−y)} dΩ_m(p)

    The smeared formulation avoids distributional subtleties and is the
    mathematically rigorous version of this identity.

    **Reference:** Reed & Simon Vol. II, §X.7; Folland, QFT, §4.3 -/
theorem freeScalarField_twoPoint (m : ℝ) (hm : 0 < m)
    (f g : SchwartzSpace4) :
    smearedWightmanFunction (freeScalarField m hm) [((), f), ((), g)] =
    @inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
      (massShellRestriction m hm g) := by
  -- Step 1: Unfold smearedWightmanFunction to inner vacuum (phi(f)(phi(g) vacD)).val
  unfold smearedWightmanFunction WightmanTheory.applyFieldOps
  simp only [List.foldr_cons, List.foldr_nil]
  -- Step 2: The fieldMap of freeScalarField applies segalFieldFn, so we can
  -- state the goal in terms of segalFieldFn (definitionally equal)
  change @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _
    (BoseFockSpace.vacuum (OneParticleSpace m hm))
    (segalFieldFn m hm f (segalFieldFn m hm g
      (BoseFockSpace.vacuum (OneParticleSpace m hm)))) =
    @inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
      (massShellRestriction m hm g)
  -- Step 3: phi(g)|0> = a†(g̃)|0> by segalFieldFn_vacuum
  rw [segalFieldFn_vacuum m hm g]
  -- Step 4: Unfold phi(f)(a†(g̃)|0>) to a(f̃)(a†(g̃)|0>) + a†(f̃)(a†(g̃)|0>)
  change @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _
    (BoseFockSpace.vacuum (OneParticleSpace m hm))
    (BoseFockSpace.annihilation (OneParticleSpace m hm) (massShellRestriction m hm f)
      (BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm g)
        (BoseFockSpace.vacuum (OneParticleSpace m hm))) +
     BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm f)
      (BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm g)
        (BoseFockSpace.vacuum (OneParticleSpace m hm)))) = _
  -- Step 5: Use CCR: a(f̃)(a†(g̃)|0>) - a†(g̃)(a(f̃)|0>) = <f̃,g̃>|0>
  -- Since a(f̃)|0> = 0, this gives a(f̃)(a†(g̃)|0>) = <f̃,g̃>|0>
  have hccr := BoseFockSpace.ccr_vacuum (OneParticleSpace m hm)
    (massShellRestriction m hm f) (massShellRestriction m hm g)
  rw [BoseFockSpace.vacuum_annihilation, BoseFockSpace.creation_zero,
      sub_zero] at hccr
  rw [hccr]
  -- Step 6: Compute inner vacuum (<f̃,g̃> • vacuum + creation(...))
  -- = <f̃,g̃> * inner vacuum vacuum + inner vacuum (creation(...))
  -- = <f̃,g̃> * 1 + 0 = <f̃,g̃>
  -- Use abbreviations for the inner product scalar and the creation-creation term
  set cc := (@inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
    (massShellRestriction m hm g) : ℂ)
  set Y := BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm f)
    (BoseFockSpace.creation (OneParticleSpace m hm) (massShellRestriction m hm g)
      (BoseFockSpace.vacuum (OneParticleSpace m hm)))
  set vac := BoseFockSpace.vacuum (OneParticleSpace m hm)
  -- Per session 329 Commit 2: vacuum embeds the algebraic `vacuumAlg` via
  -- `UniformSpace.Completion.toComplL`. So at sector 0 of the lp the
  -- inserted element is `toComplL (vacuumAlg) : BosonNParticleSpace _ 0`,
  -- where `BosonNParticleSpace _ 0 = HilbertSymmetricPower (Sym[ℂ]^0 _) =
  -- UniformSpace.Completion (Sym[ℂ]^0 _)`.
  set v₀ : BosonNParticleSpace (OneParticleSpace m hm) 0 :=
    (UniformSpace.Completion.toComplL :
      BosonNParticleSpaceAlg (OneParticleSpace m hm) 0 →L[ℂ]
        BosonNParticleSpace (OneParticleSpace m hm) 0)
      (BoseFockSpace.vacuumAlg (OneParticleSpace m hm))
  -- The goal is: inner vac (cc • vac + Y) = cc where all types are BoseFockSpace
  -- Use lp.inner_single_left: inner (lp.single 2 0 v₀) X = inner v₀ (X 0)
  -- vac = lp.single 2 0 v₀ by definition
  -- Reduce to sector-0 inner product using lp inner product definition
  -- The key: inner vac (cc • vac + Y) = inner v₀ ((cc • vac + Y).1 0)
  -- = inner v₀ (cc • v₀ + 0) = inner v₀ (cc • v₀)
  -- = cc * ‖v₀‖² = cc * 1 = cc
  -- Use the Fock space norm and inner product directly via lp machinery
  -- vac = lp.single 2 0 v₀, so inner vac Ψ = inner v₀ (Ψ.1 0) by lp.inner_single_left
  -- The inner product in BoseFockSpace (= lp _ 2) is ∑' n, inner (x n) (y n).
  -- For vacuum = lp.single 2 0 v₀, only the n=0 term is nonzero.
  -- We use the `hasSum` characterization of the lp inner product.
  -- Strategy: show inner vac (cc • vac + Y) = cc by using that
  -- vac has norm 1 (vacuum_norm) and the inner product is a tsum.
  -- Specifically: inner vac (cc • vac + Y) = inner vac (cc • vac) + inner vac Y
  -- and inner vac (cc • vac) = cc * ‖vac‖² = cc
  -- and inner vac Y = 0 (sector orthogonality via creation_sector0)
  -- Both of these follow from the BoseFockSpace inner product.
  -- We bypass the type alias issue by working with norm/inner directly.
  have hvac_norm : ‖vac‖ = 1 := BoseFockSpace.vacuum_norm _
  -- inner vac vac = 1 (real, as a complex number)
  have hvac_sq : @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac vac =
      (1 : ℂ) := by
    change @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac vac = 1
    rw [inner_self_eq_norm_sq_to_K, hvac_norm]; simp
  -- The full computation
  -- inner vac (cc • vac + Y) = cc * inner vac vac + inner vac Y
  -- where inner vac Y = inner v₀ (Y.1 0) = inner v₀ 0 = 0
  -- Use the hasSum representation of the inner product
  -- Use the Hilbert sum property directly: for lp spaces,
  -- inner (lp.single 2 0 v₀) X = inner v₀ (X 0)
  -- This IS lp.inner_single_left, applied at the BoseFockSpace level.
  -- The trick: use `exact` with the composed proof rather than `rw`
  -- which has trouble with the type alias.
  -- Use Fock space level inner product linearity via the continuous linear map `innerSL`
  -- innerSL provides: inner x (y + z) = inner x y + inner x z (by continuity/linearity)
  have h_add : @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac (cc • vac + Y) =
      @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac (cc • vac) +
      @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac Y :=
    inner_add_right (𝕜 := ℂ) vac (cc • vac) Y
  have h_smul : @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac (cc • vac) =
      cc * @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac vac :=
    inner_smul_right (𝕜 := ℂ) vac vac cc
  -- inner vac Y = 0 by sector orthogonality
  have hY_zero : @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac Y = 0 := by
    -- lp.inner_single_left gives: inner (lp.single 2 0 v₀) Y = inner v₀ (Y 0)
    -- Since vac is definitionally lp.single 2 0 v₀, this applies.
    -- Y 0 = 0 by creation_sector0, so inner v₀ 0 = 0.
    have h := lp.inner_single_left (𝕜 := ℂ) 0 v₀ Y
    -- h : inner (lp.single 2 0 v₀) Y = inner v₀ (Y 0)
    -- The LHS of h is definitionally equal to our goal's LHS
    -- Use `change` to match the lp type
    change @inner ℂ (lp _ 2) _ (lp.single 2 0 v₀) Y = 0
    rw [h, BoseFockSpace.creation_sector0, inner_zero_right]
  -- Combine: inner vac (cc • vac + Y) = cc * 1 + 0 = cc
  rw [h_add, h_smul, hvac_sq, mul_one, hY_zero, add_zero]
  -- REFERENCE: Reed & Simon Vol. II, Prop X.44; Folland, QFT, §4.3

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice + 16 named project axioms, no sorryAx (s904)
#print axioms freeScalarField_isWightman
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice + 16 named project axioms, no sorryAx (s904)
#print axioms freeScalarField_massGap
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice + 16 named project axioms, no sorryAx (s904)
#print axioms freeScalarField_twoPoint
#print axioms freeScalarField_fieldMap_map_add_yields_false

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry OneParticleSpace
assert_no_sorry massShellMeasure
assert_no_sorry massShellEmbed_norm_le
assert_no_sorry massShellEmbed_norm_ge
assert_no_sorry massShellEmbed_polynomialBound
assert_no_sorry onShellEnergy_hasTemperateGrowth
assert_no_sorry massShellEmbed_hasTemperateGrowth
assert_no_sorry massShellRestrictionFn_memLp
assert_no_sorry onShellEnergy_sq
assert_no_sorry onShellEnergy_ge_mass
assert_no_sorry onShellEnergy_zero
assert_no_sorry onShellEnergy_eq_mass_iff
assert_no_sorry multiParticle_energy_bound
assert_no_sorry massShellDensity_pos
assert_no_sorry massShellMeasure_sigmaFinite
assert_no_sorry massShellMeasure_isOpenPosMeasure
assert_no_sorry massShellRestriction_nonzero
-- NOTE: freeScalarField_massGap is conditional-form; its hypotheses reference
-- (freeScalarField m hm).spectralMeasureH which is sorry'd. Guard removed —
-- stale auto-guard introduced by session-update in commit 9a95f756, then
-- re-added by 7851ad9e (session 319 close-out no-op resume), removed again
-- in session 320 to match the comment's stated intent.
assert_no_sorry freeScalarField_massGap
assert_no_sorry freeScalarField_isWightman
assert_no_sorry freeScalarField_twoPoint
-- s904: the scalar-multiplication fieldMap axiom retired to a theorem
-- (full-domain homogeneity of creation/annihilation); guard it.
assert_no_sorry freeScalarField_fieldMap_map_smul_axiom
assert_no_sorry segalFieldFn_smul
assert_no_sorry creation_smul_full
assert_no_sorry annihilation_smul_full
-- s904 (prop-2026-09-09-002, option (a)): the additive fieldMap axiom was
-- kernel-refuted and retired; the domain narrowed to finite-particle states.
-- The refutation must stay sorry-free (assert_pure_kernel is impossible here:
-- bosonGramPerm_cons_laplace sits in the inner-product instance).
assert_no_sorry freeScalarField_fieldMap_map_add_yields_false
assert_no_sorry segalFieldFn_map_add
assert_no_sorry segalFieldFn_mem_fp
assert_no_sorry freeScalarField
end PhysProof
-- ============================================================


-- ======================================================================
-- s919 RECORD CHECK: ScalarFieldSignDefect.lean appended to the PATCHED copy
-- ======================================================================
/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

/- @dashboard
id: free_scalar_sign_defect
label: Free Scalar Sign Defect (record of the pre-s919 inconsistency and its repair)
phase: 3
difficulty: hard
blocks:
blockedBy: free_field, fock
desc: Kernel record: the pre-s919 free-scalar axioms were jointly inconsistent; a Fourier sign.
relevance: Freezes the refuted convention so the record survives the s919 sign repair.
diffRationale: Fourier shift on the shell, an L² Stone quotient, Fock isometry, PVM first moments.
ref: Reed & Simon Vol. II §X.7; Streater & Wightman Ch. 3 (W3, W6); Reed & Simon Vol. I VIII.8
url: https://en.wikipedia.org/wiki/Wightman_axioms
links:
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Stone's theorem on one-parameter unitary groups (Wikipedia) | https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups | wiki
  - Fourier transform (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Fourier/FourierTransform.html | mathlib
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-06
---
# Free scalar sign defect: frozen record

Until session 919, `massShellRestrictionFn` in `ScalarField.lean` evaluated the FORWARD
Fourier transform `𝓕` on the forward mass shell. With that convention the private
axioms that make `freeScalarField m hm` a `WightmanTheory` were jointly inconsistent.
Session 919 repaired the sign: the library now uses the inverse transform `𝓕⁻`.

This module keeps the refutation as kernel-checked history that keeps compiling after
the repair. It FREEZES the pre-s919 convention locally (`fwdShellFn`, `fwdShellL2`,
`fwdSegalFieldFn`, definitionally the pre-s919 library objects) and states the joint
inconsistency in hypothesis form over them. It does not use the library's current
`massShellRestrictionFn` for that. Section 7 then checks the repair against the live
library. The forward-shell phase fails for the repaired restriction, and the same
Stone/covariance derivation now yields one-particle energy `≥ 2π m ‖f̃‖² > 0`, which
the spectral condition allows.

## What this is NOT

1. **Not a consistency proof of the repaired axioms.** Section 7 shows that the step
   which produced the contradiction now produces a positive number. Consistency of the
   repaired family is a paper-level model argument (second quantisation of
   `(u(a,A)h)(p) = e^{+2πi⟨a,ι(p)⟩} h(φ_Λ(p))`); it is not kernel-checked.
2. **Not an attribution to one axiom.** The pre-s919 refutation is joint: vacuum
   invariance, covariance, the Stone tie, the joint spectral measure and the spectral
   condition cannot all hold. The repair site is the sign convention that covariance
   reads through `segalFieldFn`.
-/

/- NARRATIVE
This file records a kernel-checked inconsistency found in session 919 in the free massive
scalar field of ScalarField.lean, and keeps the record compiling after the repair. The
Wightman structure for the free field is assembled from private axioms: a Poincare
representation U on Fock space, energy-momentum operators P, their joint spectral measure,
vacuum invariance, covariance of the Segal field phi(f) = a(f~) + a-dagger(f~), the Stone tie
between U and P, and the spectral condition. Before the repair the one-particle wave function
f~ was the Fourier transform of f evaluated on the forward mass shell (omega_p, p), with
Mathlib's kernel exp(-2 pi i <x, xi>). A time shift of the test function therefore multiplied
f~ by exp(-2 pi i t omega_p). Covariance at the vacuum, with vacuum invariance, forced U(t e0)
to act on the one-particle vector a-dagger(f~) Omega by exactly that factor; the Stone tie
then made P0 act there as multiplication by -2 pi omega_p, so the energy expectation was at
most -2 pi m times the squared norm, strictly negative. The spectral condition puts the
P0-marginal of the joint spectral measure on [0, infinity), and the marginal's first-moment
tie makes the same expectation nonnegative. Contradiction. The repair evaluates the inverse
transform instead; the phase becomes exp(+2 pi i t omega_p) and the energy +2 pi omega_p, at
least 2 pi m. To keep the record valid after the repair, the old convention is frozen here as
local definitions, and the analytic core is proved once for a general phase sign sigma: the
one-particle energy has the sign of sigma. With sigma = -1 the frozen axioms derive False;
with sigma = +1 and the live library the derivation yields a positive energy.
-/

/- PLAIN
Picture a building code whose floor plans were drawn with one compass needle reversed. One
rule, fixed by those plans, says every staircase descends as you walk east (forward in time);
another says no floor may lie below street level. A staircase that starts at street level and
runs east must end below street level, so no building can satisfy both rules. **This file**
is the inspector's report, kept on file after the drawings were corrected. It copies the old
drawing convention into the report itself, so the finding still reads correctly once the
plans are fixed. It then walks the same staircase on the corrected plans and finds that it
climbs: positive energy, which the street-level rule allows.
confidence: 60
breaks: The defect is a Fourier sign (a complex conjugation), not an orientation; five axioms clash.
-/


/-! # The pre-s919 free-scalar axiom family was jointly inconsistent

One-line answer: with the pre-s919 forward-transform convention, five of the private
axioms that made the free scalar field a Wightman theory could not all hold, for any mass
`m > 0`. A Fourier sign made the one-particle energy negative while the spectral
condition made it nonnegative. The s919 repair flips the sign, and the same derivation
now gives energy `≥ 2π m`.

## Main definitions

* `timeShift t`: the pure time translation `(t e₀, 1)` in `PoincareCover`.
* `schwartzLp G`, `schwartzL2 G`: a Schwartz function on `ℝ³` as a vector of `L²(dΩ_m)`
  (typed as `Lp` for the analysis, and as `OneParticleSpace` for Fock space).
* `rMul σ p = σ · 2π ω_p`: the one-particle multiplier of the time-translation generator
  when time shifts act by the phase `exp(iσ 2π t ω_p)`.
* `fwdShellFn`, `fwdShellL2`, `fwdSegalFieldFn`: the FROZEN pre-s919 restriction
  `f ↦ 𝓕(f)(ω_p, p)`, its `L²` element and its Segal field. At freeze time (pre-s919
  tree) they were definitionally the library's `massShellRestrictionFn`,
  `massShellRestriction` and `segalFieldFn`. META freeze check `FreezeCheck.lean`,
  session 919, verified this with `rfl`.

## Main results

* `L2_quot_tendsto`: if time shifts act on a Schwartz restriction by `exp(iσ 2π t ω_p)`,
  the `L²` Stone difference quotient converges to `σ 2π ω · f̃`.
* `re_inner_K_le_of_nonpos`, `re_inner_K_ge_of_nonneg`: the one-particle energy has the
  sign of `σ`, with magnitude at least `2π m |σ| ‖f̃‖²`.
* `stone_oneParticle`: a one-particle vector moved by the time translations as above lies
  in the domain of any `P 0` tied to them by Stone's theorem, with `P₀ψ = a†(σ2πω f̃)Ω`.
* `pre_s919_free_scalar_axioms_inconsistent`: **the record.** For every `m > 0` and every
  choice of `U`, `P`, `hsa`, `JS`, the pre-s919 statements of vacuum invariance,
  covariance (over the frozen `fwdSegalFieldFn`), the Stone tie, the joint spectral
  measure (as the value `JS`) and the spectral condition derive `False`.
* `massShellRestrictionFn_not_forwardPhase`: after the repair, the library restriction
  does NOT have the forward-shell phase `exp(-2πi t ω_p)`.
* `fwdShellFn_eq_conj`: for real `f` the pre-s919 wave function is the complex conjugate
  of the repaired one.
* `repaired_oneParticle_energy_ge`: after the repair, vacuum invariance, covariance and the
  Stone tie give `Re⟨P₀ψ, ψ⟩ ≥ 2π m ‖f̃‖²` for `ψ = a†(f̃)Ω`.

## Provenance

s919 axiom sweep: `META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean` (scout),
`free-scalar-verify/SpectralCondAttribution.lean` (adversarial verification, joint
attribution), `repair/freescalar-sign/` (sign repair and this frozen record).
-/

noncomputable section

namespace PhysProof.FreeScalarSignDefect

open MeasureTheory Filter Topology

/-! ## 0. Time translations -/

/-- Time translation by `t` as an element of `PoincareCover`: translation part `t e₀`,
`SL(2,ℂ)` part the identity. At `μ = 0` this is the element that
`WightmanTheory.translations_generated` ties to `P 0`. -/
abbrev timeShift (t : ℝ) : PoincareCover := ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))

/-! ## 1. One-particle analysis for a general phase sign `σ` -/

section L2

variable {α : Type} [MeasurableSpace α] {μ : Measure α}

/-- The squared `L²` norm of an `Lp` element is the integral of `‖G‖²` for any a.e.
representative `G`. -/
theorem L2_norm_sq_eq_integral (v : Lp ℂ 2 μ) (G : α → ℂ) (hv : (v : α → ℂ) =ᵐ[μ] G) :
    ‖v‖ ^ 2 = ∫ a, ‖G a‖ ^ 2 ∂μ := by
  rw [← inner_self_eq_norm_sq (𝕜 := ℂ), MeasureTheory.L2.inner_def]
  refine (congrArg _ (integral_congr_ae (g := fun a => ((‖G a‖ ^ 2 : ℝ) : ℂ)) ?_)).trans ?_
  · filter_upwards [hv] with a ha
    rw [ha, inner_self_eq_norm_sq_to_K]; push_cast; rfl
  · rw [integral_complex_ofReal]; rfl

/-- An `L²` function has integrable squared norm. -/
theorem memLp_two_integrable_sq {F : α → ℂ} (hF : MemLp F 2 μ) :
    Integrable (fun a => ‖F a‖ ^ 2) μ := by
  have := hF.integrable_norm_rpow (by norm_num) (by norm_num)
  simpa [Real.rpow_two] using this

end L2

variable (m : ℝ) (hm : 0 < m)

/-- A Schwartz function on `ℝ³` as an element of `L²(dΩ_m)` (typed as `Lp`, for the
analysis below). -/
def schwartzLp (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    Lp ℂ 2 (massShellMeasure m hm) :=
  (G.memLp 2 (massShellMeasure m hm)).toLp G

/-- The same vector typed as a one-particle vector (`OneParticleSpace m hm`, for Fock
space). Definitionally `schwartzLp`. -/
def schwartzL2 (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) : OneParticleSpace m hm :=
  schwartzLp m hm G

/-- The one-particle multiplier `r_σ(p) = σ · 2π ω_p` of the time-translation generator
when time shifts act on one-particle wave functions by the phase `exp(iσ 2π t ω_p)`. -/
def rMul (σ : ℝ) (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  σ * (2 * Real.pi) * onShellEnergy m hm p

/-- `rMul` has temperate growth. -/
theorem rMul_tg (σ : ℝ) : Function.HasTemperateGrowth (rMul m hm σ) :=
  (Function.HasTemperateGrowth.const (σ * (2 * Real.pi))).mul
    (onShellEnergy_hasTemperateGrowth m hm)

/-- `K = r_σ · G` is in `L²(dΩ_m)`: it is a Schwartz function (temperate multiplier). -/
theorem memLp_K (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    MemLp (fun p => (rMul m hm σ p : ℂ) * G p) 2 (massShellMeasure m hm) := by
  set g := SchwartzMap.smulLeftCLM ℂ (rMul m hm σ) G
  have hg : (⇑g : EuclideanSpace ℝ (Fin 3) → ℂ) = fun p => (rMul m hm σ p : ℂ) * G p := by
    funext p
    rw [SchwartzMap.smulLeftCLM_apply_apply (rMul_tg m hm σ)]
    rfl
  rw [← hg]
  exact g.memLp 2 (massShellMeasure m hm)

/-- The difference-quotient multiplier `Q t p = (it)⁻¹ (e^{iσ2πtω_p} - 1) - r_σ(p)`. -/
def Qm (σ t : ℝ) (p : EuclideanSpace ℝ (Fin 3)) : ℂ :=
  ((t : ℂ) * Complex.I)⁻¹ *
    (Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) - 1)
    - (rMul m hm σ p : ℂ)

/-- `Qm σ t` is continuous in the momentum. -/
theorem Qm_continuous (σ t : ℝ) : Continuous (Qm m hm σ t) := by
  have hω := (onShellEnergy_contDiff m hm).continuous
  unfold Qm rMul
  fun_prop

/-- Uniform domination of the difference-quotient multiplier: `‖Q t p‖ ≤ 2 ‖r_σ(p)‖`. -/
theorem Qm_bound (σ t : ℝ) (ht : t ≠ 0) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖Qm m hm σ t p‖ ≤ 2 * ‖(rMul m hm σ p : ℂ)‖ := by
  set w := onShellEnergy m hm p with hw
  set e := Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * w) : ℝ) : ℂ)) with he
  have h1 : ‖e - 1‖ ≤ ‖(σ * (2 * Real.pi * t * w) : ℝ)‖ :=
    Real.norm_exp_I_mul_ofReal_sub_one_le
  have h2 : ‖((t : ℂ) * Complex.I)⁻¹‖ = |t|⁻¹ := by
    rw [norm_inv, norm_mul, Complex.norm_I, mul_one, Complex.norm_real, Real.norm_eq_abs]
  have ht' : 0 < |t| := abs_pos.mpr ht
  have h3 : ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1)‖ ≤ ‖(rMul m hm σ p : ℂ)‖ := by
    rw [norm_mul, h2, Complex.norm_real, Real.norm_eq_abs, rMul, ← hw]
    calc |t|⁻¹ * ‖e - 1‖ ≤ |t|⁻¹ * ‖(σ * (2 * Real.pi * t * w) : ℝ)‖ := by gcongr
      _ = |σ * (2 * Real.pi) * w| := by
        rw [Real.norm_eq_abs,
          show σ * (2 * Real.pi * t * w) = t * (σ * (2 * Real.pi) * w) by ring,
          abs_mul, ← mul_assoc, inv_mul_cancel₀ ht'.ne', one_mul]
  have hQ : Qm m hm σ t p = ((t : ℂ) * Complex.I)⁻¹ * (e - 1) - (rMul m hm σ p : ℂ) := rfl
  rw [hQ]
  calc ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1) - (rMul m hm σ p : ℂ)‖
      ≤ ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1)‖ + ‖(rMul m hm σ p : ℂ)‖ := norm_sub_le _ _
    _ ≤ 2 * ‖(rMul m hm σ p : ℂ)‖ := by linarith

/-- Pointwise, the difference-quotient multiplier tends to `0` as `t → 0`. -/
theorem Qm_tendsto (σ : ℝ) (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => Qm m hm σ t p) (𝓝[≠] 0) (𝓝 0) := by
  set w := onShellEnergy m hm p
  set g : ℝ → ℂ := fun t => Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * w) : ℝ) : ℂ))
  have hlin : HasDerivAt (fun t : ℝ => (σ * (2 * Real.pi * t * w) : ℝ))
      (σ * (2 * Real.pi * w)) 0 := by
    have := (((hasDerivAt_id (0:ℝ)).const_mul (2 * Real.pi)).mul_const w).const_mul σ
    simpa using this
  have hg : HasDerivAt g (Complex.exp (Complex.I * ((σ * (2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((σ * (2 * Real.pi * w) : ℝ) : ℂ))) 0 :=
    ((hlin.ofReal_comp).const_mul Complex.I).cexp
  have hslope := hasDerivAt_iff_tendsto_slope.mp hg
  have hg0 : g 0 = 1 := by simp [g]
  have hlim := hslope.const_mul (-Complex.I)
  have heq : ∀ t : ℝ, (-Complex.I) * slope g 0 t =
      ((t : ℂ) * Complex.I)⁻¹ * (g t - 1) := by
    intro t
    rw [slope_def_module, hg0, sub_zero]
    change -Complex.I * (((t⁻¹ : ℝ) : ℂ) * (g t - 1)) = _
    rw [mul_inv_rev, Complex.inv_I]
    push_cast
    ring
  have hval : (-Complex.I) * (Complex.exp (Complex.I * ((σ * (2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((σ * (2 * Real.pi * w) : ℝ) : ℂ))) = (rMul m hm σ p : ℂ) := by
    simp only [mul_zero, zero_mul, Complex.ofReal_zero, Complex.exp_zero, one_mul]
    rw [rMul]
    push_cast
    ring_nf
    rw [Complex.I_sq]
    ring
  rw [hval] at hlim
  have hlim2 := hlim.sub_const (rMul m hm σ p : ℂ)
  rw [sub_self] at hlim2
  refine hlim2.congr (fun t => ?_)
  rw [heq]
  rfl

/-- Squared domination: `‖Q t p · F p‖² ≤ 4 ‖r_σ(p) F p‖²` for `t ≠ 0`. -/
theorem Qm_sq_bound (σ t : ℝ) (ht : t ≠ 0) (F : EuclideanSpace ℝ (Fin 3) → ℂ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    ‖‖Qm m hm σ t p * F p‖ ^ 2‖ ≤ 4 * ‖(rMul m hm σ p : ℂ) * F p‖ ^ 2 := by
  have hb2 : ‖Qm m hm σ t p‖ ^ 2 ≤ (2 * ‖(rMul m hm σ p : ℂ)‖) ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) (Qm_bound m hm σ t ht p) 2
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), norm_mul, norm_mul, mul_pow, mul_pow]
  calc ‖Qm m hm σ t p‖ ^ 2 * ‖F p‖ ^ 2
      ≤ (2 * ‖(rMul m hm σ p : ℂ)‖) ^ 2 * ‖F p‖ ^ 2 :=
        mul_le_mul_of_nonneg_right hb2 (by positivity)
    _ = 4 * (‖(rMul m hm σ p : ℂ)‖ ^ 2 * ‖F p‖ ^ 2) := by ring

/-- Pointwise convergence of the squared integrand to `0`. -/
theorem Qm_sq_tendsto (σ : ℝ) (F : EuclideanSpace ℝ (Fin 3) → ℂ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => ‖Qm m hm σ t p * F p‖ ^ 2) (𝓝[≠] 0) (𝓝 0) := by
  have := (((Qm_tendsto m hm σ p).mul_const (F p)).norm).pow 2
  rw [zero_mul, norm_zero, zero_pow two_ne_zero] at this
  exact this

/-- Dominated convergence: `∫ ‖Q t · G‖² dΩ_m → 0` as `t → 0`. -/
theorem integral_Qm_tendsto (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm σ t p * G p‖ ^ 2 ∂(massShellMeasure m hm))
      (𝓝[≠] 0) (𝓝 0) := by
  have key : Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm σ t p * G p‖ ^ 2 ∂(massShellMeasure m hm))
      (𝓝[≠] 0) (𝓝 (∫ _p, (0:ℝ) ∂(massShellMeasure m hm))) :=
    tendsto_integral_filter_of_dominated_convergence
      (fun p => 4 * ‖(rMul m hm σ p : ℂ) * G p‖ ^ 2)
      (Eventually.of_forall (fun t =>
        ((Qm_continuous m hm σ t).aestronglyMeasurable.mul
          G.continuous.aestronglyMeasurable).norm.pow 2))
      (by
        filter_upwards [self_mem_nhdsWithin] with t ht
        exact Eventually.of_forall (fun p => Qm_sq_bound m hm σ t ht _ p))
      ((memLp_two_integrable_sq (memLp_K m hm σ G)).const_mul 4)
      (Eventually.of_forall (fun p => Qm_sq_tendsto m hm σ _ p))
  rw [integral_zero] at key
  exact key

/-- **The `L²` Stone difference quotient converges.** If time shifts act on the Schwartz
restriction `RS` by the phase `exp(iσ 2π t ω_p)`, then
`‖(it)⁻¹ (f̃_t - f̃) - σ 2π ω f̃‖ → 0` in `L²(dΩ_m)` as `t → 0`. -/
theorem L2_quot_tendsto (σ : ℝ)
    (RS : SchwartzSpace4 → SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ)
    (hshift : ∀ (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)),
      RS (poincareActTestFn (timeShift t) f) p =
        Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
          RS f p)
    (f : SchwartzSpace4) :
    Tendsto (fun t : ℝ =>
      ‖((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm (RS f)) -
        (memLp_K m hm σ (RS f)).toLp _‖) (𝓝[≠] 0) (𝓝 0) := by
  set F := RS f
  have hae : ∀ t : ℝ,
      (⇑(((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F) -
        (memLp_K m hm σ F).toLp _) : EuclideanSpace ℝ (Fin 3) → ℂ)
        =ᵐ[massShellMeasure m hm] fun p => Qm m hm σ t p * F p := by
    intro t
    have e1 := MemLp.coeFn_toLp
      ((RS (poincareActTestFn (timeShift t) f)).memLp 2 (massShellMeasure m hm))
    have e2 := MemLp.coeFn_toLp (F.memLp 2 (massShellMeasure m hm))
    have e3 := MemLp.coeFn_toLp (memLp_K m hm σ F)
    filter_upwards [Lp.coeFn_sub (((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F))
        ((memLp_K m hm σ F).toLp _),
      Lp.coeFn_smul (((t : ℂ) * Complex.I)⁻¹)
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F),
      Lp.coeFn_sub (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)))
        (schwartzLp m hm F),
      e1, e2, e3] with p h1 h2 h3 h4 h5 h6
    rw [h1, Pi.sub_apply, h2, Pi.smul_apply, h3, Pi.sub_apply]
    unfold schwartzLp at *
    rw [h4, h5, h6, hshift, smul_eq_mul]
    simp only [Qm]
    ring
  have hsq : ∀ t : ℝ, ‖((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F) -
        (memLp_K m hm σ F).toLp _‖ =
      Real.sqrt (∫ p, ‖Qm m hm σ t p * F p‖ ^ 2 ∂(massShellMeasure m hm)) := by
    intro t
    rw [← L2_norm_sq_eq_integral _ _ (hae t), Real.sqrt_sq (norm_nonneg _)]
  simp_rw [hsq]
  have := (Real.continuous_sqrt.tendsto 0).comp (integral_Qm_tendsto m hm σ F)
  simpa using this

/-- Pointwise form of the one-particle expectation integrand:
`⟨K(p), G(p)⟩ = r_σ(p) ‖G(p)‖²` almost everywhere. -/
theorem inner_K_ae (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    (fun p => @inner ℂ ℂ _
      (((memLp_K m hm σ G).toLp _ : Lp ℂ 2 (massShellMeasure m hm)) p)
      ((schwartzLp m hm G : Lp ℂ 2 (massShellMeasure m hm)) p)) =ᵐ[massShellMeasure m hm]
      fun p => (((rMul m hm σ p) * ‖G p‖ ^ 2 : ℝ) : ℂ) := by
  have e2 : (⇑(schwartzLp m hm G) : EuclideanSpace ℝ (Fin 3) → ℂ)
      =ᵐ[massShellMeasure m hm] G := MemLp.coeFn_toLp (G.memLp 2 (massShellMeasure m hm))
  have e1 := MemLp.coeFn_toLp (memLp_K m hm σ G)
  filter_upwards [e1, e2] with p h1 h2
  rw [h1, h2, RCLike.inner_apply']
  simp only [map_mul, Complex.conj_ofReal]
  rw [mul_assoc, Complex.conj_mul']
  push_cast
  ring

/-- Integrability of `r_σ ‖G‖²`. -/
theorem integrable_rMul_sq (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    Integrable (fun p => rMul m hm σ p * ‖G p‖ ^ 2) (massShellMeasure m hm) := by
  have := ((MeasureTheory.L2.integrable_inner (𝕜 := ℂ) ((memLp_K m hm σ G).toLp _)
    (schwartzLp m hm G)).congr (inner_K_ae m hm σ G)).re
  refine this.congr (Eventually.of_forall fun p => ?_)
  exact RCLike.ofReal_re (K := ℂ) _

/-- The one-particle expectation of `K = r_σ G` is `∫ r_σ ‖G‖² dΩ_m`. -/
theorem re_inner_K_eq (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm σ G).toLp _)
      (schwartzLp m hm G)).re = ∫ p, rMul m hm σ p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) := by
  rw [MeasureTheory.L2.inner_def]
  refine (congrArg Complex.re (integral_congr_ae (inner_K_ae m hm σ G))).trans ?_
  rw [integral_complex_ofReal, Complex.ofReal_re]

/-- `2π m ‖G‖² ≤ ∫ 2π ω ‖G‖²`: the on-shell energy is at least `m`. -/
theorem two_pi_m_norm_sq_le (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    2 * Real.pi * m * ‖schwartzLp m hm G‖ ^ 2 ≤
      ∫ p, rMul m hm 1 p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) := by
  have e2 : (⇑(schwartzLp m hm G) : EuclideanSpace ℝ (Fin 3) → ℂ)
      =ᵐ[massShellMeasure m hm] G := MemLp.coeFn_toLp (G.memLp 2 (massShellMeasure m hm))
  rw [L2_norm_sq_eq_integral _ _ e2, ← integral_const_mul]
  refine integral_mono ((memLp_two_integrable_sq (G.memLp 2 _)).const_mul _)
    (integrable_rMul_sq m hm 1 G) (fun p => ?_)
  have hω := onShellEnergy_ge_mass m hm p
  have : 2 * Real.pi * m ≤ rMul m hm 1 p := by
    unfold rMul; nlinarith [Real.pi_pos]
  exact mul_le_mul_of_nonneg_right this (by positivity)

/-- `∫ r_σ ‖G‖² = σ ∫ r_1 ‖G‖²`. -/
theorem integral_rMul_sq (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    ∫ p, rMul m hm σ p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) =
      σ * ∫ p, rMul m hm 1 p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) := by
  rw [← integral_const_mul]
  congr 1 with p
  unfold rMul
  ring

/-- **Negative phase, negative energy.** For `σ ≤ 0`,
`Re⟨K, G⟩ ≤ σ · 2π m ‖G‖²`. -/
theorem re_inner_K_le_of_nonpos (σ : ℝ) (hσ : σ ≤ 0)
    (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm σ G).toLp _)
      (schwartzLp m hm G)).re ≤ σ * (2 * Real.pi * m * ‖schwartzLp m hm G‖ ^ 2) := by
  rw [re_inner_K_eq, integral_rMul_sq]
  exact mul_le_mul_of_nonpos_left (two_pi_m_norm_sq_le m hm G) hσ

/-- **Positive phase, positive energy.** For `0 ≤ σ`,
`σ · 2π m ‖G‖² ≤ Re⟨K, G⟩`. -/
theorem re_inner_K_ge_of_nonneg (σ : ℝ) (hσ : 0 ≤ σ)
    (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    σ * (2 * Real.pi * m * ‖schwartzLp m hm G‖ ^ 2) ≤
      (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm σ G).toLp _)
        (schwartzLp m hm G)).re := by
  rw [re_inner_K_eq, integral_rMul_sq]
  exact mul_le_mul_of_nonneg_left (two_pi_m_norm_sq_le m hm G) hσ

/-! ## 2. One-particle vectors in Fock space -/

section Fock

open BoseFockSpace

variable {h : Type} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The one-particle embedding `a ↦ a†(a)Ω` into bosonic Fock space. -/
def oneP (a : h) : BoseFockSpace h := creation h a (vacuum h)

/-- The Fock vacuum has no component above the zero-particle sector. -/
theorem vacuum_succ_zero (k : ℕ) : (vacuum h).1 (k + 1) = 0 := by
  simp only [vacuum]
  exact lp.single_apply_ne 2 0 _ (by omega : k + 1 ≠ 0)

/-- A one-particle vector has no component in sectors `≥ 2`. -/
theorem oneP_succ_succ (b : h) (k : ℕ) : (oneP b).1 (k + 2) = 0 :=
  creation_vacuum_component h b (k + 2)

/-- **One-particle isometry.** `⟨a†(a)Ω, a†(b)Ω⟩ = ⟨a, b⟩`, from the adjoint relation of
creation and annihilation and the canonical commutation relation at the vacuum. -/
theorem inner_oneP (a b : h) :
    @inner ℂ (BoseFockSpace h) _ (oneP a) (oneP b) = @inner ℂ h _ a b := by
  have hΦ : Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h a k ((vacuum h).1 k)) 2 := by
    apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
    apply (Set.finite_singleton 1).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    rcases k with _ | _ | k
    · exact absurd rfl hk
    · rfl
    · exact absurd (by
        change creationH h a (k + 1) ((vacuum h).1 (k + 1)) = 0
        rw [vacuum_succ_zero]; exact map_zero _) hk
  have hΨ : Memℓp (fun n => annihilationH h a n ((oneP b).1 (n + 1))) 2 := by
    apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
    apply (Set.finite_singleton 0).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    rcases k with _ | k
    · rfl
    · exact absurd (by rw [oneP_succ_succ]; exact map_zero _) hk
  have hadj := creation_adjoint h a (vacuum h) (oneP b) hΦ hΨ
  have hccr := ccr_vacuum h a b
  rw [vacuum_annihilation, creation_zero, sub_zero] at hccr
  have hvv : @inner ℂ (BoseFockSpace h) _ (vacuum h) (vacuum h) = 1 := by
    rw [inner_self_eq_norm_sq_to_K, vacuum_norm]; simp
  calc @inner ℂ (BoseFockSpace h) _ (oneP a) (oneP b)
      = @inner ℂ (BoseFockSpace h) _ (vacuum h) (annihilation h a (oneP b)) := hadj
    _ = @inner ℂ (BoseFockSpace h) _ (vacuum h) ((@inner ℂ h _ a b) • vacuum h) := by
        rw [← hccr]; rfl
    _ = @inner ℂ h _ a b := by rw [inner_smul_right, hvv, mul_one]

/-- `oneP` preserves norms of difference-quotient expressions. -/
theorem norm_oneP_quot (c : ℂ) (a b k : h) :
    ‖c • (oneP a - oneP b) - oneP k‖ = ‖c • (a - b) - k‖ := by
  have hX : @inner ℂ (BoseFockSpace h) _ (c • (oneP a - oneP b) - oneP k)
      (c • (oneP a - oneP b) - oneP k) =
      @inner ℂ h _ (c • (a - b) - k) (c • (a - b) - k) := by
    simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, inner_oneP]
  rw [norm_eq_sqrt_re_inner (𝕜 := ℂ), norm_eq_sqrt_re_inner (𝕜 := ℂ), hX]

end Fock

/-! ## 3. The Stone step: the one-particle vector is in the domain of `P 0` -/

/-- **Stone step.** Suppose the time translations `U(t e₀)` move the one-particle vector
`a†(f̃)Ω` to `a†(f̃_t)Ω`, where time shifts act on the restriction by `exp(iσ 2π t ω_p)`,
and `P 0` is tied to `t ↦ U(t e₀)` by Stone's theorem. Then `a†(f̃)Ω` lies in the domain
of `P 0`, and `P₀ a†(f̃)Ω = a†(σ 2π ω f̃)Ω`. -/
theorem stone_oneParticle (σ : ℝ)
    (RS : SchwartzSpace4 → SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ)
    (hshift : ∀ (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)),
      RS (poincareActTestFn (timeShift t) f) p =
        Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
          RS f p)
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (htrans0 : ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single 0 t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P 0) ∧ (P 0).IsExtensionOf G.generator)
    (f : SchwartzSpace4)
    (hU : ∀ t : ℝ, U (timeShift t) (oneP (schwartzL2 m hm (RS f))) =
        oneP (schwartzL2 m hm (RS (poincareActTestFn (timeShift t) f)))) :
    ∃ hψ : oneP (schwartzL2 m hm (RS f)) ∈ (P 0).domain,
      (P 0).toFun ⟨_, hψ⟩ =
        oneP ((memLp_K m hm σ (RS f)).toLp _ : OneParticleSpace m hm) := by
  obtain ⟨G, hGU, _hGext, hPext⟩ := htrans0
  set kL : OneParticleSpace m hm := (memLp_K m hm σ (RS f)).toLp _ with hkL
  set ψ : ScalarFockSpace m hm := oneP (schwartzL2 m hm (RS f)) with hψ
  have hUψ : ∀ t : ℝ, (G.U t).toClm ψ =
      oneP (schwartzL2 m hm (RS (poincareActTestFn (timeShift t) f))) := by
    intro t
    rw [hGU t]
    exact hU t
  have hlim : Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm ψ - ψ))
      (𝓝[≠] 0) (𝓝 (oneP kL)) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    refine (L2_quot_tendsto m hm σ RS hshift f).congr (fun t => ?_)
    rw [hUψ t]
    exact (norm_oneP_quot _ _ _ _).symm
  have hψdom : ψ ∈ G.generator.domain := ⟨oneP kL, hlim⟩
  have hgenval : G.generator.toFun ⟨ψ, hψdom⟩ = oneP kL :=
    tendsto_nhds_unique hψdom.choose_spec hlim
  obtain ⟨⟨ψ', hψ'⟩, hpair⟩ := hPext ⟨⟨ψ, hψdom⟩, rfl⟩
  have hx : ψ' = ψ := congrArg Prod.fst hpair
  subst hx
  exact ⟨hψ', (congrArg Prod.snd hpair).trans hgenval⟩

/-! ## 4. The spectral side: a PVM with no mass on `(-∞, 0)` has nonnegative first moments -/

section SpecSide

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **A PVM with no mass on `(-∞, 0)` has nonnegative first moments.** For a Borel PVM `E`
with `E(Iio 0) = 0`, the real part of the first-moment form `∫ λ d⟨x, E(λ) x⟩` is `≥ 0`. -/
theorem re_offDiag_id_nonneg (E : BorelPVM H)
    (hE : E.proj (Set.Iio 0) measurableSet_Iio = OrthogonalProjection.zero) (x : H) :
    0 ≤ (BorelPVM.offDiagIntegralB E (fun t => (t : ℂ)) x x).re := by
  have hμ : ∀ v : H, E.scalarPVMMeasureB v (Set.Iio 0) = 0 := by
    intro v
    rw [BorelPVM.scalarPVMMeasureB_apply E v _ measurableSet_Iio, hE]
    simp [OrthogonalProjection.zero]
  have hnn : ∀ v : H, 0 ≤ ∫ t, t ∂(E.scalarPVMMeasureB v) := by
    intro v
    apply integral_nonneg_of_ae
    have := measure_eq_zero_iff_ae_notMem.mp (hμ v)
    filter_upwards [this] with t ht
    simpa using ht
  have h0 : E.scalarPVMMeasureB 0 = 0 := by
    refine Measure.ext (fun S hS => ?_)
    rw [BorelPVM.scalarPVMMeasureB_apply E 0 S hS]
    simp
  unfold BorelPVM.offDiagIntegralB
  rw [sub_self, h0, integral_zero_measure, integral_complex_ofReal, integral_complex_ofReal,
    integral_complex_ofReal]
  have ha := hnn (x + x)
  rw [Complex.div_ofNat_re]
  simp only [sub_zero, Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.sub_re,
    Complex.I_re, mul_zero, Complex.sub_im, Complex.ofReal_im, Complex.I_im, mul_one, sub_self,
    add_zero]
  positivity

end SpecSide

/-! ## 5. The frozen pre-s919 convention (forward transform on the forward shell) -/

/-- **Frozen pre-s919 `massShellRestrictionFn`:** the FORWARD Fourier transform of the
complexified test function on the forward mass shell, `f ↦ 𝓕(f_ℂ)(ω_p, p⃗)`. At freeze time
it was definitionally the library's `massShellRestrictionFn`. Session 919 repaired the
library to `𝓕⁻`, and this copy keeps the refuted convention available to the record. -/
def fwdShellFn (f : SchwartzSpace4) : EuclideanSpace ℝ (Fin 3) → ℂ :=
  fun p => FourierTransform.fourier (toComplexSchwartz f) (massShellEmbed m hm p)

/-- The frozen restriction as a Schwartz function on `ℝ³`. -/
def fwdShellSchwartz (f : SchwartzSpace4) : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ :=
  SchwartzMap.compCLM ℂ (massShellEmbed_hasTemperateGrowth m hm)
    (massShellEmbed_polynomialBound m hm) (FourierTransform.fourier (toComplexSchwartz f))

/-- The frozen Schwartz restriction agrees with `fwdShellFn`. -/
theorem fwdShellSchwartz_apply (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellSchwartz m hm f p = fwdShellFn m hm f p := by
  simp [fwdShellSchwartz, fwdShellFn, SchwartzMap.compCLM_apply]

/-- The frozen restriction is in `L²(dΩ_m)`. -/
theorem fwdShellFn_memLp (f : SchwartzSpace4) :
    MemLp (fwdShellFn m hm f) 2 (massShellMeasure m hm) := by
  have heq : ⇑(fwdShellSchwartz m hm f) = fwdShellFn m hm f :=
    funext (fwdShellSchwartz_apply m hm f)
  rw [← heq]
  exact (fwdShellSchwartz m hm f).memLp 2 (massShellMeasure m hm)

/-- **Frozen pre-s919 `massShellRestriction`** (the same `MemLp.toLp` shape). -/
def fwdShellL2 (f : SchwartzSpace4) : OneParticleSpace m hm :=
  (fwdShellFn_memLp m hm f).toLp (fwdShellFn m hm f)

/-- **Frozen pre-s919 `segalFieldFn`:** `φ(f)Ψ = a(f̃)Ψ + a†(f̃)Ψ` with the frozen
forward-shell restriction. -/
def fwdSegalFieldFn (f : SchwartzSpace4) : ScalarFockSpace m hm → ScalarFockSpace m hm :=
  fun Ψ =>
    BoseFockSpace.annihilation (OneParticleSpace m hm) (fwdShellL2 m hm f) Ψ +
    BoseFockSpace.creation (OneParticleSpace m hm) (fwdShellL2 m hm f) Ψ

/-- The frozen `L²` element is the `L²` class of the frozen Schwartz restriction. -/
theorem fwdShellL2_eq_schwartzL2 (f : SchwartzSpace4) :
    fwdShellL2 m hm f = schwartzL2 m hm (fwdShellSchwartz m hm f) :=
  MemLp.toLp_congr (fwdShellFn_memLp m hm f)
    ((fwdShellSchwartz m hm f).memLp 2 (massShellMeasure m hm))
    (Eventually.of_forall fun p => (fwdShellSchwartz_apply m hm f p).symm)

/-- The frozen Segal field on the vacuum: `φ(f)Ω = a†(f̃)Ω`. -/
theorem fwdSegalFieldFn_vacuum (f : SchwartzSpace4) :
    fwdSegalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
      oneP (fwdShellL2 m hm f) := by
  unfold fwdSegalFieldFn oneP
  rw [BoseFockSpace.vacuum_annihilation, zero_add]

/-- **Fourier shift on the forward shell (the refuted phase).** Under the frozen convention,
time-translating the test function by `t` multiplies its restriction by `exp(-2πi t ω_p)`:
the sign of Mathlib's forward kernel `e^{-2πi⟨x,ξ⟩}` on the forward shell. -/
theorem fwdShellFn_timeShift (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellFn m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        fwdShellFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))
  have hfun : (⇑(toComplexSchwartz (poincareActTestFn (timeShift t) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    change (Complex.ofRealCLM ∘ ⇑(poincareActTestFn (timeShift t) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_timeTranslation_apply]
    rfl
  unfold fwdShellFn
  rw [SchwartzMap.fourier_coe, SchwartzMap.fourier_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : Measure (EuclideanSpace ℝ (Fin 4)))
    (innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [innerₗ_apply_apply]
  rw [inner_timeTranslation_massShellEmbed, Circle.smul_def, Real.fourierChar_apply,
    smul_eq_mul]
  congr 2
  push_cast
  ring

/-- The frozen Schwartz restriction has the forward-shell phase, in the `σ = -1` form of
the general machinery. -/
theorem fwdShellSchwartz_timeShift (t : ℝ) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellSchwartz m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * (((-1) * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        fwdShellSchwartz m hm f p := by
  rw [fwdShellSchwartz_apply, fwdShellSchwartz_apply, fwdShellFn_timeShift, neg_one_mul]

/-- A complex Schwartz function on `ℝ⁴` that is nonzero at a given point. -/
theorem exists_complexSchwartz_ne_zero_at (x₀ : EuclideanSpace ℝ (Fin 4)) :
    ∃ h : SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ, h x₀ ≠ 0 := by
  obtain ⟨g, _, hg_compact, hg_smooth, _, hg_one⟩ :=
    exists_contDiff_tsupport_subset (s := Set.univ) (x := x₀) (n := ⊤) (by exact Filter.univ_mem)
  refine ⟨(hg_compact.toSchwartzMap hg_smooth).postcompCLM Complex.ofRealCLM, ?_⟩
  simp only [SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply]
  change ¬(Complex.ofReal (g x₀) = 0); rw [hg_one]
  exact Complex.ofReal_ne_zero.mpr one_ne_zero

/-- A frozen restriction that is nonzero at a point is nonzero in `L²`. -/
theorem fwdShellL2_ne_zero_of_fn_ne_zero (f : SchwartzSpace4) (p₀ : EuclideanSpace ℝ (Fin 3))
    (hp₀ : fwdShellFn m hm f p₀ ≠ 0) : fwdShellL2 m hm f ≠ 0 := by
  intro heq
  apply hp₀
  have hcont : Continuous (fwdShellFn m hm f) :=
    (FourierTransform.fourier (toComplexSchwartz f)).continuous.comp
      (massShellEmbed_continuous m hm)
  have hae : fwdShellFn m hm f =ᵐ[massShellMeasure m hm] 0 := by
    have h1 := MemLp.coeFn_toLp (fwdShellFn_memLp m hm f)
    have h2 : (fwdShellL2 m hm f : Lp ℂ 2 (massShellMeasure m hm)) = 0 := heq
    change (MemLp.toLp _ _) = 0 at h2
    rw [h2] at h1
    exact h1.symm.trans (Lp.coeFn_zero _ _ _)
  exact congr_fun
    ((Continuous.ae_eq_iff_eq (massShellMeasure m hm) hcont continuous_const).mp hae) p₀

/-- Under the frozen convention some test function has a nonzero one-particle image. This
copies the pre-s919 proof of `massShellRestriction_nonzero` (forward transform, evaluated at
the rest point `(m, 0, 0, 0)`). -/
theorem fwdShellL2_nonzero : ∃ f : SchwartzSpace4, fwdShellL2 m hm f ≠ 0 := by
  obtain ⟨h, hh⟩ := exists_complexSchwartz_ne_zero_at (massShellEmbed m hm 0)
  set g := FourierTransform.fourierInv h
  set g_re : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.reCLM g
  set g_im : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.imCLM g
  set a := toComplexSchwartz g_re
  set b := toComplexSchwartz g_im
  have hdecomp : g = a + Complex.I • b := by
    change g = g_re.postcompCLM Complex.ofRealCLM + Complex.I • g_im.postcompCLM Complex.ofRealCLM
    ext x
    simp only [SchwartzMap.add_apply, SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply,
      SchwartzMap.smul_apply, smul_eq_mul]
    rw [mul_comm]
    exact (Complex.re_add_im (g x)).symm
  have hFg : FourierTransform.fourier a + Complex.I • FourierTransform.fourier b = h := by
    have h1 : FourierTransform.fourier g = h := FourierTransform.fourier_fourierInv_eq h
    have h2 : FourierTransform.fourier g =
        FourierTransform.fourier a + Complex.I • FourierTransform.fourier b := by
      conv_lhs => rw [hdecomp]
      rw [FourierTransform.fourier_add, FourierTransform.fourier_smul]
    rw [← h1, h2]
  have heval : (FourierTransform.fourier a) (massShellEmbed m hm 0) +
      Complex.I * (FourierTransform.fourier b) (massShellEmbed m hm 0) =
      h (massShellEmbed m hm 0) := by
    have := congr_fun (congr_arg SchwartzMap.toFun hFg) (massShellEmbed m hm 0)
    simpa [smul_eq_mul] using this
  by_cases hre : (FourierTransform.fourier a) (massShellEmbed m hm 0) = 0
  · have him : (FourierTransform.fourier b) (massShellEmbed m hm 0) ≠ 0 := fun h0 =>
      hh (by rw [← heval, hre, h0, mul_zero, zero_add])
    exact ⟨g_im, fwdShellL2_ne_zero_of_fn_ne_zero m hm g_im 0 him⟩
  · exact ⟨g_re, fwdShellL2_ne_zero_of_fn_ne_zero m hm g_re 0 hre⟩

/-! ## 6. The record: the pre-s919 axiom family derives `False` -/

/-- **The record (hypothesis form over the frozen convention).** For every `m > 0` and every
choice of the opaque data `U` (Poincaré representation), `P` (energy–momentum operators),
`hsa` and `JS` (joint spectral measure), the pre-s919 statements of
`freeScalarField_vacuum_invariant_axiom`, `freeScalarField_covariance_axiom` (whose
`segalFieldFn` was the frozen `fwdSegalFieldFn`), `freeScalarField_translations_generated_axiom`,
`freeScalarField_jointSpectralMeasure_axiom` (as the value `JS`) and
`freeScalarField_spectralCondition_axiom` cannot all hold.

Covariance at the vacuum forces `U(t e₀)` to act on `a†(f̃)Ω` by `exp(-2πi t ω_p)`
(`fwdShellFn_timeShift`), so the Stone generator `P₀` has `Re⟨P₀ψ, ψ⟩ ≤ -2π m ‖f̃‖² < 0`.
The spectral condition puts the `P₀`-marginal on `[0, ∞)`, which forces
`Re⟨P₀ψ, ψ⟩ ≥ 0`. The statement mentions no library axiom and no repaired definition, so
it survives the s919 repair and any deletion of the axioms. -/
theorem pre_s919_free_scalar_axioms_inconsistent
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hsa : ∀ μ, (P μ).IsSelfAdjoint)
    (JS : JointSpectralMeasureB P hsa)
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
        BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (fwdSegalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • fwdSegalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans : ∀ (μ : Fin 4), ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P μ) ∧ (P μ).IsExtensionOf G.generator)
    (hspec : ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      JS.pvm.proj S hS = OrthogonalProjection.zero) : False := by
  obtain ⟨f, hf⟩ := fwdShellL2_nonzero m hm
  -- (1) covariance at the vacuum pins the time translations on one-particle vectors
  have hU : ∀ t : ℝ, U (timeShift t) (oneP (schwartzL2 m hm (fwdShellSchwartz m hm f))) =
      oneP (schwartzL2 m hm (fwdShellSchwartz m hm (poincareActTestFn (timeShift t) f))) := by
    intro t
    have hc := hcov (timeShift t) () f (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    rw [hvac] at hc
    simp only [Finset.univ_unique, Finset.sum_singleton, one_smul] at hc
    rw [fwdSegalFieldFn_vacuum, fwdSegalFieldFn_vacuum] at hc
    rw [← fwdShellL2_eq_schwartzL2, ← fwdShellL2_eq_schwartzL2]
    exact hc
  -- (2) the Stone step: P₀ψ = a†(-2πω f̃)Ω
  obtain ⟨hψ, hv⟩ := stone_oneParticle m hm (-1) (fwdShellSchwartz m hm)
    (fwdShellSchwartz_timeShift m hm) U P (htrans 0) f hU
  set ψ := oneP (schwartzL2 m hm (fwdShellSchwartz m hm f))
  -- (3) first-moment tie of the P₀-marginal
  have htie := (JS.represents 0).2 ⟨ψ, hψ⟩ ⟨ψ, hψ⟩
  -- (4) the spectral condition kills the P₀-marginal on (-∞, 0)
  have hSC : (JS.pvm.marginalPVMB 0).proj (Set.Iio 0) measurableSet_Iio =
      OrthogonalProjection.zero := by
    refine hspec ((fun p : Fin 4 → ℝ => p 0) ⁻¹' Set.Iio 0)
      (measurableSet_Iio.preimage (measurable_pi_apply 0)) ?_
    intro p hp hV
    exact absurd hV.1 (not_le.mpr hp)
  have hnn := re_offDiag_id_nonneg _ hSC ψ
  rw [← htie, hv] at hnn
  have hin : @inner ℂ (ScalarFockSpace m hm) _
      (oneP ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _ : OneParticleSpace m hm)) ψ =
      @inner ℂ (OneParticleSpace m hm) _
        ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _ : OneParticleSpace m hm)
        (schwartzL2 m hm (fwdShellSchwartz m hm f)) :=
    inner_oneP _ _
  -- (5) but the one-particle energy is ≤ -2π m ‖f̃‖² < 0
  have hle := re_inner_K_le_of_nonpos m hm (-1) (by norm_num) (fwdShellSchwartz m hm f)
  have hne : schwartzLp m hm (fwdShellSchwartz m hm f) ≠ 0 := by
    intro h0
    apply hf
    rw [fwdShellL2_eq_schwartzL2]
    exact h0
  have hpos : 0 < 2 * Real.pi * m * ‖schwartzLp m hm (fwdShellSchwartz m hm f)‖ ^ 2 := by
    have := norm_pos_iff.mpr hne
    positivity
  have hnn' : 0 ≤ (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _
      ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _)
      (schwartzLp m hm (fwdShellSchwartz m hm f))).re := by
    have h2 : 0 ≤ (@inner ℂ (ScalarFockSpace m hm) _
        (oneP ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _ : OneParticleSpace m hm))
        ψ).re := hnn
    rw [hin] at h2
    exact h2
  linarith

-- ============================================================
-- s919 REPAIR CHECK (§7): everything above compiles against the pre-s919 library too
-- (META freeze check); §7 below needs the repaired library.
-- ============================================================

/-! ## 7. After the repair: the live library has positive energy -/

/-- The library restriction's `L²` element is the `L²` class of its Schwartz restriction. -/
theorem massShellRestriction_eq_schwartzL2 (f : SchwartzSpace4) :
    massShellRestriction m hm f = schwartzL2 m hm (massShellRestrictionSchwartz m hm f) :=
  MemLp.toLp_congr (massShellRestrictionFn_memLp m hm f)
    ((massShellRestrictionSchwartz m hm f).memLp 2 (massShellMeasure m hm))
    (Eventually.of_forall fun p => (massShellRestrictionSchwartz_eq m hm f p).symm)

/-- The repaired library restriction has the positive phase, in the `σ = 1` form of the
general machinery (from `massShellRestrictionFn_timeTranslation`). -/
theorem massShellRestrictionSchwartz_timeShift (t : ℝ) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionSchwartz m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * ((1 * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        massShellRestrictionSchwartz m hm f p := by
  rw [massShellRestrictionSchwartz_eq, massShellRestrictionSchwartz_eq,
    massShellRestrictionFn_timeTranslation, one_mul]

/-- **The refuted phase is gone.** After the s919 repair the library restriction does NOT
satisfy the forward-shell phase law `f̃_t = exp(-2πi t ω_p) f̃`. That law is the first step
of the refutation (`fwdShellFn_timeShift`), so the refutation no longer applies to the
live library. -/
theorem massShellRestrictionFn_not_forwardPhase :
    ¬ ∀ (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)),
      massShellRestrictionFn m hm (poincareActTestFn (timeShift t) f) p =
        Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
          massShellRestrictionFn m hm f p := by
  intro hfwd
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  -- some momentum carries a nonzero value
  obtain ⟨p, hp⟩ : ∃ p, massShellRestrictionFn m hm f p ≠ 0 := by
    by_contra hall
    push Not at hall
    apply hf
    refine (Lp.eq_zero_iff_ae_eq_zero
      (f := (massShellRestriction m hm f : Lp ℂ 2 (massShellMeasure m hm)))).mpr ?_
    filter_upwards [MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm f)] with q hq
    exact hq.trans (hall q)
  set w := onShellEnergy m hm p
  have hw : 0 < w := onShellEnergy_pos m hm p
  set t : ℝ := 1 / (4 * w)
  have hx : 2 * Real.pi * t * w = Real.pi / 2 := by
    simp only [t]
    field_simp
    ring
  have h := (massShellRestrictionFn_timeTranslation m hm t f p).symm.trans (hfwd t f p)
  rw [hx] at h
  have e1 : Complex.exp (Complex.I * ((Real.pi / 2 : ℝ) : ℂ)) = Complex.I := by
    rw [show Complex.I * ((Real.pi / 2 : ℝ) : ℂ) = (Real.pi : ℂ) / 2 * Complex.I by
      push_cast; ring]
    exact Complex.exp_pi_div_two_mul_I
  have e2 : Complex.exp (Complex.I * ((-(Real.pi / 2) : ℝ) : ℂ)) = -Complex.I := by
    rw [show Complex.I * ((-(Real.pi / 2) : ℝ) : ℂ) = -(Real.pi : ℂ) / 2 * Complex.I by
      push_cast; ring]
    exact Complex.exp_neg_pi_div_two_mul_I
  rw [e1, e2] at h
  have h2 : (2 * Complex.I) * massShellRestrictionFn m hm f p = 0 := by
    linear_combination h
  rcases mul_eq_zero.mp h2 with h3 | h3
  · exact absurd h3 (mul_ne_zero two_ne_zero Complex.I_ne_zero)
  · exact hp h3

/-- **What the defect was.** For a real test function the pre-s919 one-particle wave function
is the complex conjugate of the repaired one: `𝓕(f_ℂ)(ξ) = conj (𝓕⁻(f_ℂ)(ξ))`. So the pre-s919
field was the repaired field conjugated by the antiunitary second quantisation of complex
conjugation, which reverses the sign of every energy. -/
theorem fwdShellFn_eq_conj (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellFn m hm f p = (starRingEnd ℂ) (massShellRestrictionFn m hm f p) := by
  unfold fwdShellFn massShellRestrictionFn
  rw [SchwartzMap.fourier_coe, SchwartzMap.fourierInv_coe, Real.fourier_eq',
    Real.fourierInv_eq']
  refine Eq.trans ?_ (integral_conj (𝕜 := ℂ))
  congr 1 with v
  have hv : (toComplexSchwartz f) v = ((f v : ℝ) : ℂ) := rfl
  simp only [smul_eq_mul, map_mul, ← Complex.exp_conj, hv, Complex.conj_ofReal]
  congr 2
  simp only [Complex.conj_I]
  push_cast
  ring

/-- **Positive energy after the repair.** For the live (repaired) library: any `U`, `P`
satisfying vacuum invariance, covariance (with the library's `segalFieldFn`) and the Stone
tie at `μ = 0` give, for `ψ = a†(f̃)Ω`, that `ψ ∈ dom P₀` and
`Re⟨P₀ψ, ψ⟩ ≥ 2π m ‖f̃‖²`. This is the same derivation as the record. The step that produced
`≤ -2π m ‖f̃‖² < 0` before s919 now produces a nonnegative number, which the spectral
condition permits. This does not prove that the repaired family is consistent. -/
theorem repaired_oneParticle_energy_ge
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
        BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (segalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • segalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans0 : ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single 0 t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P 0) ∧ (P 0).IsExtensionOf G.generator)
    (f : SchwartzSpace4) :
    ∃ hψ : oneP (massShellRestriction m hm f) ∈ (P 0).domain,
      2 * Real.pi * m * ‖massShellRestriction m hm f‖ ^ 2 ≤
        (@inner ℂ (ScalarFockSpace m hm) _ ((P 0).toFun ⟨_, hψ⟩)
          (oneP (massShellRestriction m hm f))).re := by
  have hU : ∀ t : ℝ,
      U (timeShift t) (oneP (schwartzL2 m hm (massShellRestrictionSchwartz m hm f))) =
      oneP (schwartzL2 m hm
        (massShellRestrictionSchwartz m hm (poincareActTestFn (timeShift t) f))) := by
    intro t
    have hc := hcov (timeShift t) () f (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    rw [hvac] at hc
    simp only [Finset.univ_unique, Finset.sum_singleton, one_smul] at hc
    rw [segalFieldFn_vacuum, segalFieldFn_vacuum] at hc
    rw [← massShellRestriction_eq_schwartzL2, ← massShellRestriction_eq_schwartzL2]
    exact hc
  obtain ⟨hψ, hv⟩ := stone_oneParticle m hm 1 (massShellRestrictionSchwartz m hm)
    (massShellRestrictionSchwartz_timeShift m hm) U P htrans0 f hU
  have hge := re_inner_K_ge_of_nonneg m hm 1 zero_le_one (massShellRestrictionSchwartz m hm f)
  rw [one_mul] at hge
  rw [massShellRestriction_eq_schwartzL2]
  refine ⟨hψ, ?_⟩
  have hin : @inner ℂ (ScalarFockSpace m hm) _
      (oneP ((memLp_K m hm 1 (massShellRestrictionSchwartz m hm f)).toLp _ :
        OneParticleSpace m hm)) (oneP (schwartzL2 m hm (massShellRestrictionSchwartz m hm f))) =
      @inner ℂ (OneParticleSpace m hm) _
        ((memLp_K m hm 1 (massShellRestrictionSchwartz m hm f)).toLp _ : OneParticleSpace m hm)
        (schwartzL2 m hm (massShellRestrictionSchwartz m hm f)) :=
    inner_oneP _ _
  rw [hv]
  exact hge.trans_eq (congrArg Complex.re hin).symm

/-- Corollary: for a test function with nonzero one-particle image the repaired energy is
strictly positive. -/
theorem repaired_oneParticle_energy_pos
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
        BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (segalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • segalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans0 : ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single 0 t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P 0) ∧ (P 0).IsExtensionOf G.generator)
    (f : SchwartzSpace4) (hf : massShellRestriction m hm f ≠ 0) :
    ∃ hψ : oneP (massShellRestriction m hm f) ∈ (P 0).domain,
      0 < (@inner ℂ (ScalarFockSpace m hm) _ ((P 0).toFun ⟨_, hψ⟩)
          (oneP (massShellRestriction m hm f))).re := by
  obtain ⟨hψ, hge⟩ := repaired_oneParticle_energy_ge m hm U P hvac hcov htrans0 f
  refine ⟨hψ, lt_of_lt_of_le ?_ hge⟩
  have := norm_pos_iff.mpr hf
  have := Real.pi_pos
  positivity

#check @pre_s919_free_scalar_axioms_inconsistent
#check @repaired_oneParticle_energy_ge
-- @audit type:axiom-trace axioms:kernel three + bosonGramPerm_cons_laplace, no sorryAx (s919)
#print axioms pre_s919_free_scalar_axioms_inconsistent
-- @audit type:axiom-trace axioms:kernel three, no sorryAx (s919)
#print axioms massShellRestrictionFn_not_forwardPhase
-- @audit type:axiom-trace axioms:kernel three + bosonGramPerm_cons_laplace, no sorryAx (s919)
#print axioms repaired_oneParticle_energy_ge
#print axioms repaired_oneParticle_energy_pos
#print axioms stone_oneParticle
#print axioms L2_quot_tendsto
#print axioms fwdShellFn_timeShift

end PhysProof.FreeScalarSignDefect

end

-- ============================================================
-- Regression guards (session 919)
-- The Fock-space statements rest on FockSpace's `bosonGramPerm_cons_laplace` (the Fock
-- inner product), so they are pinned `assert_no_sorry` until that axiom is retired.
namespace PhysProof.FreeScalarSignDefect
assert_pure_kernel L2_norm_sq_eq_integral
assert_pure_kernel memLp_K
assert_pure_kernel Qm_bound
assert_pure_kernel Qm_tendsto
assert_pure_kernel integral_Qm_tendsto
assert_pure_kernel L2_quot_tendsto
assert_pure_kernel re_inner_K_eq
assert_pure_kernel re_inner_K_le_of_nonpos
assert_pure_kernel re_inner_K_ge_of_nonneg
assert_pure_kernel re_offDiag_id_nonneg
assert_pure_kernel fwdShellFn_timeShift
assert_pure_kernel fwdShellL2_nonzero
assert_pure_kernel massShellRestrictionFn_not_forwardPhase
assert_pure_kernel fwdShellFn_eq_conj
assert_no_sorry inner_oneP
assert_no_sorry norm_oneP_quot
assert_no_sorry stone_oneParticle
assert_no_sorry pre_s919_free_scalar_axioms_inconsistent
assert_no_sorry repaired_oneParticle_energy_ge
assert_no_sorry repaired_oneParticle_energy_pos
end PhysProof.FreeScalarSignDefect
-- ============================================================
