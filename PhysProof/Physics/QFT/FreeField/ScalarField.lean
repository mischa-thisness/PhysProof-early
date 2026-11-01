/- @dashboard
id: free_field
label: Free Scalar Field
phase: 3
difficulty: hard
blocks:
blockedBy: wightman, fock
desc: Free massive scalar field as a WightmanTheory construction — sorry-free, with locality taken as one named axiom (freeScalarField_locality_axiom); a full Wightman verification remains the target
relevance: THE first verification target. Proving the free scalar field satisfies all Wightman axioms would be the first complete Wightman axiom verification in any proof assistant. Physically its mass gap is the particle mass m; here hasMassGap m is proved only conditionally, from two spectral hypotheses.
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

- `freeScalarField`           : WightmanTheory construction; sorry-free, with one
                                named assumption, the private
                                `freeScalarField_locality_axiom`
- `freeScalarField_isWightman` : sorry-free; proves only `isNontrivial` (some φ(f)Ω
                                is not a multiple of Ω), using the proved
                                `massShellRestriction_nonzero`
- `freeScalarField_massGap`   : conditional form (specification, not proof):
                                `hasMassGap m`, with its two spectral conditions
                                (the spectral projections of `spectralMeasureH`
                                vanish on measurable subsets of (0, m), and the
                                projection of [m, ∞) is nonzero) taken as
                                hypotheses; sorry-free; the threshold m is not the
                                sharp one in this file's convention (item 5)
- `freeScalarField_twoPoint`  : sorry-free: smeared 2-point function ⟨Ω, φ(f)φ(g)Ω⟩
                                = inner product ⟨f̃, g̃⟩ of the mass-shell
                                restrictions (the smeared form of the
                                positive-frequency propagator)
  These three theorems are stated about `freeScalarField`, so each one's axiom closure is
  the core axioms plus `freeScalarField_locality_axiom`.

## Sorry status

One-particle space instances (NormedAddCommGroup, InnerProductSpace, CompleteSpace)
are proved via Mathlib's L² instances. The freeScalarField structure has domain_dense,
vacuum_in_domain, and vacuum_norm proved. The fieldMap is the actual Segal field
φ(f) = a(f̃) + a†(f̃); its linearity fields are theorems on the finite-particle
domain (`segalFieldFn_map_add` and `segalFieldFn_smul`; the `⊤`-domain form
`freeScalarField_fieldMap_map_smul_axiom` is also a theorem despite its historical
name), while additivity on the full Fock space is
kernel-refuted (`freeScalarField_fieldMap_map_add_yields_false`).
The `separable` field is a THEOREM (free-field separability stage 2,
claude-lp-separable-stage2-2026-10-16: `freeScalarField_separable_axiom` is a private
theorem of the same name and statement, proved from `BoseFockSpace.instSeparableSpace`
over the separable one-particle space). Energy-momentum is now constructed from
strongly continuous coordinate translations, and spatial weak mixing proves
vacuum uniqueness. The representation is now constructed by second quantization
of the actual positive-phase and Lorentz mass-shell pullback; vacuum invariance
and covariance are proved. The joint spectral measure is constructed from the
actual mass-shell model, with its forward-cone support proved. Locality remains
the single named model assumption.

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

- `segalFieldFn` — the Segal field φ(f)(Ψ) = a(f̃)Ψ + a†(f̃)Ψ (the same vector f̃ in both)
  as a plain function on Fock space. It is the underlying function of fieldMap. Additivity
  on the finite-particle domain (`segalFieldFn_map_add`) and homogeneity on all of Fock
  space (`segalFieldFn_smul`) are proved; additivity on the full Fock space is
  kernel-refuted (see Sorry status).
- `segalFieldFn_vacuum` — PROVED: φ(f)|0⟩ = a†(f̃)|0⟩ (annihilation kills vacuum).

### Nontriviality (SORRY-FREE)

- `massShellRestriction_nonzero` — PROVED: ∃ f, massShellRestriction m hm f ≠ 0.
  Uses Fourier CLE surjectivity + real/imaginary decomposition to find a test function
  whose mass shell restriction is nonzero. Key new infrastructure:
  `massShellMeasure_isOpenPosMeasure` (positive density → charges all open sets).
- `freeScalarField_isWightman` — PROVED: the free scalar field is nontrivial.
  Uses sector decomposition + ccr_vacuum to show φ(f)Ω ≠ c·Ω for nonzero f̃.
  Sorry-free; its axiom closure includes `freeScalarField_locality_axiom` through
  `freeScalarField`.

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
This file constructs a free massive scalar field on completed Fock space. The
field creates and annihilates particles, and the constructed Poincaré action
moves the field with the laboratory while preserving the vacuum and inner
products. The exact group laws, coordinate-translation generators and uniqueness
of the invariant vacuum are proved. The joint momentum measure is constructed
on the complete Fock space and its forward-cone support is proved. Locality is
the remaining model assumption. The mass-gap headline still takes two spectral
properties as hypotheses; the constructed measure proves the energy-floor bound.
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
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1016/B978-0-12-585002-5.X5001-8
  "Ch. X.7: free scalar field construction, mass shell, Segal quantization, and verification of Wightman axioms"

TEXTBOOK: Streater & Wightman, PCT, Spin and Statistics, and All That
  url: https://doi.org/10.1515/9781400884230
  doi: 10.1515/9781400884230
  cited_by: 96
  "Ch. 3: the free scalar field as the canonical example of a Wightman theory, two-point function, and spectral properties"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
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

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: Reed & Simon Vol. II, Ch. X.7
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1016/B978-0-12-585002-5.X5001-8

PAPER: [Streater & Wightman, PCT, Spin and Statistics, and All That; Haag, Local Quantum Physics](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  cited_by: 89

PAPER: Reed & Simon Vol. II, §X.7; Folland QFT §4.3
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1016/B978-0-12-585002-5.X5001-8

PAPER: Reed & Simon Vol. II, §X.7; Glimm & Jaffe Ch. 3
  url: https://doi.org/10.1007/bfb0113085
  doi: 10.1007/bfb0113085
  cited_by: 2

PAPER: [Reed & Simon Vol. II, Prop X.45](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/B978-0-12-585002-5.X5001-8

PAPER: [Folland, QFT, §4.3](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149
-/

/- NARRATIVE
This file constructs the free massive scalar field on the completed bosonic Fock
space over the positive mass shell. The one-particle energy is
sqrt(norm(p)^2 + m^2), and the Lorentz-invariant measure is d^3p/(2 omega_p).
The Segal field combines creation and annihilation with the inverse Fourier
restriction of real Schwartz test functions. Its common domain is the
finite-particle subspace. The Poincare representation, group laws, covariance,
vacuum invariance and vacuum uniqueness are proved for this actual model.

The joint momentum measure is constructed from indicator multiplication by the
total momentum on each configuration space, restriction to completed symmetric
sectors, and the full Hilbert direct sum. Its marginal spectral groups equal
the existing translations, identifying the energy-momentum generators on their
full domains. Pointwise positive mass-shell geometry proves forward-cone
support. These constructions use only Lean's standard logical axioms. Locality
remains the sole named model assumption in the complete Wightman constructor.

The Fourier convention makes the one-particle translation frequency 2 pi omega_p.
The constructed Hamiltonian marginal vanishes on (0, 2 pi m). The public
freeScalarField_massGap theorem still has two explicit spectral premises and
is a conditional reduction, not a proof of the complete spectrum or its sharp
threshold. The two-point identity is proved from the actual Fock inner product.
This module does not establish an experimental validation of the free model.
-/

import PhysProof.Physics.QFT.FreeField.ScalarJointSpectralConstruction
import Mathlib
import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Physics.QFT.FreeField.FockCyclicity
import PhysProof.Physics.QFT.FreeField.FockImplementerRigidity
import PhysProof.Physics.QFT.FreeField.FockIsometricIntertwiner
import PhysProof.Physics.QFT.FreeField.FockStrongContinuity
import PhysProof.Physics.QFT.FreeField.FockWeakMixing
import PhysProof.Physics.QFT.FreeField.FockSecondQuantization
import PhysProof.Physics.QFT.FreeField.MassShellLorentz
import PhysProof.Physics.QFT.FreeField.PoincareFourierAction
import PhysProof.Analysis.UnboundedOperator.WeightedPhaseWeakMixing
import PhysProof.Analysis.UnboundedOperator.PhaseMultiplicationOnL2
import PhysProof.Physics.QFT.FreeField.PoincareActionLaw
import PhysProof.Analysis.UnboundedOperator.CyclicCovariance
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Foundations.PhysicalConstants
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNotAxiom
import PhysProof.Linter
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Analysis.Distribution.GraphRestrictionDensity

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
  all_goals
    exact (contDiff_apply ℝ (fun _ : Fin 3 => ℝ) _).comp
      (EuclideanSpace.equiv (Fin 3) ℝ).contDiff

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

/-- Coordinate translations use the same positive inverse-Fourier phase in
    all four Minkowski coordinates. This is a pointwise analytic identity,
    independent of every free-field representation or generator assumption. -/
theorem massShellRestrictionFn_coordinateTranslation (m : ℝ) (hm : 0 < m)
    (μ : Fin 4) (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionFn m hm
        (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) p =
      Complex.exp (Complex.I * ((t * (2 * Real.pi * massShellEmbed m hm p μ) : ℝ) : ℂ)) *
        massShellRestrictionFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single μ t))
  have hfun : (⇑(toComplexSchwartz
      (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    change (Complex.ofRealCLM ∘
        ⇑(poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_translation_apply]
    congr 1
  have hinner : inner ℝ a' (massShellEmbed m hm p) =
      -(t * massShellEmbed m hm p μ) := by
    rw [show a' = -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single μ t)) from rfl,
      inner_neg_left]
    simp only [WithLp.equiv_symm_apply, PiLp.toLp_single]
    exact congrArg Neg.neg (by
      simpa only [conj_trivial] using
        EuclideanSpace.inner_single_left μ t (massShellEmbed m hm p))
  unfold massShellRestrictionFn
  rw [SchwartzMap.fourierInv_coe, SchwartzMap.fourierInv_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin 4)))
    (-innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [LinearMap.neg_apply, innerₗ_apply_apply]
  rw [hinner, Circle.smul_def, Real.fourierChar_apply, smul_eq_mul]
  congr 2
  push_cast
  ring

assert_pure_kernel massShellRestrictionFn_coordinateTranslation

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

/-- The one-particle space `L²(ℝ³, dΩ_m)` is second countable.

Chain (all Mathlib at this pin, no project axioms): `EuclideanSpace ℝ (Fin 3)`
is a proper space, hence second countable, hence its Borel σ-algebra is
countably generated (`BorelSpace.countablyGenerated`); the mass-shell measure
is σ-finite (`massShellMeasure_sigmaFinite`), so it is a separable measure
(`MeasureTheory.IsSeparable`); `ℂ` is separable; and
`MeasureTheory.Lp.SecondCountableTopology` then gives second countability of
`Lp ℂ 2 μ` for `1 ≤ 2 < ∞`. There is no global `Fact ((2 : ℝ≥0∞) ≠ ∞)`
instance at this pin, so it is supplied locally (never globally).

Free-field separability stage 1 (claude-lp-separable-2026-10-16): this is the
one-particle brick. The Fock-space brick is stage 2
(claude-lp-separable-stage2-2026-10-16), which retires
`freeScalarField_separable_axiom` further down in this file; this declaration
alone does not. -/
theorem OneParticleSpace.secondCountableTopology (m : ℝ) (hm : 0 < m) :
    SecondCountableTopology (OneParticleSpace m hm) := by
  unfold OneParticleSpace
  haveI : Fact ((2 : ENNReal) ≠ ⊤) := ⟨ENNReal.ofNat_ne_top⟩
  exact MeasureTheory.Lp.SecondCountableTopology

/-- Instance form of `OneParticleSpace.secondCountableTopology`: instance search
finds second countability of the one-particle space `L²(ℝ³, dΩ_m)` directly on
the type synonym, so a downstream file (stage 2, the Fock space over it) needs
no `unfold`. -/
noncomputable instance (m : ℝ) (hm : 0 < m) :
    SecondCountableTopology (OneParticleSpace m hm) :=
  OneParticleSpace.secondCountableTopology m hm

/-- The one-particle space `L²(ℝ³, dΩ_m)` is separable: it is second countable
(`OneParticleSpace.secondCountableTopology`), and second countable spaces are
separable. This is the "separable Hilbert space" clause of the Wightman axioms
at the one-particle level; the Fock-space level is stage 2. -/
theorem OneParticleSpace.separableSpace (m : ℝ) (hm : 0 < m) :
    TopologicalSpace.SeparableSpace (OneParticleSpace m hm) :=
  TopologicalSpace.SecondCountableTopology.to_separableSpace

/-- Instance form of `OneParticleSpace.separableSpace`: the one-particle Hilbert
space is separable by instance search. Stage 2 feeds this into
`lp.separableSpace_of_countable` (`PhysProof.Mathlib.LpSeparable`) to reach the
Fock space; the retirement itself is the stage-2 private theorem
`freeScalarField_separable_axiom` below. -/
noncomputable instance (m : ℝ) (hm : 0 < m) :
    TopologicalSpace.SeparableSpace (OneParticleSpace m hm) :=
  OneParticleSpace.separableSpace m hm

-- Controls (claude-lp-separable-2026-10-16): the instances are found by
-- resolution, and they elaborate against the SAME NormedAddCommGroup
-- topology the instances above declare (no diamond).
example (m : ℝ) (hm : 0 < m) : TopologicalSpace.SeparableSpace (OneParticleSpace m hm) :=
  inferInstance
example (m : ℝ) (hm : 0 < m) : SecondCountableTopology (OneParticleSpace m hm) :=
  inferInstance
example (m : ℝ) (hm : 0 < m) :
    @TopologicalSpace.SeparableSpace (OneParticleSpace m hm)
      (@UniformSpace.toTopologicalSpace _ (@PseudoMetricSpace.toUniformSpace _
        (@SeminormedAddCommGroup.toPseudoMetricSpace _
          (@NormedAddCommGroup.toSeminormedAddCommGroup _ inferInstance)))) :=
  inferInstance

#print axioms OneParticleSpace.secondCountableTopology
#print axioms OneParticleSpace.separableSpace
assert_no_sorry OneParticleSpace.secondCountableTopology
assert_no_sorry OneParticleSpace.separableSpace
assert_pure_kernel OneParticleSpace.secondCountableTopology
assert_pure_kernel OneParticleSpace.separableSpace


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

    In Lean both components come at once: the restriction is viewed as a Schwartz
    map on ℝ³ (`massShellRestrictionSchwartz`, identified with
    `massShellRestrictionFn` by `massShellRestrictionSchwartz_eq`), and
    `SchwartzMap.memLp` gives the result. -/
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

/-- The real frequency associated with one coordinate of the mass shell. -/
noncomputable def massShellCoordinateFrequency (m : ℝ) (hm : 0 < m) (μ : Fin 4)
    (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  2 * Real.pi * massShellEmbed m hm p μ

/-- Every mass-shell coordinate frequency is measurable; boundedness is not needed. -/
theorem massShellCoordinateFrequency_measurable (m : ℝ) (hm : 0 < m) (μ : Fin 4) :
    Measurable (massShellCoordinateFrequency m hm μ) :=
  (continuous_const.mul ((EuclideanSpace.proj μ).continuous.comp
    (massShellEmbed_continuous m hm))).measurable

/-- A spatial coordinate frequency is exactly the nonzero linear frequency
    in that Euclidean coordinate; no energy-coordinate approximation is made. -/
theorem massShellCoordinateFrequency_spatial (m : ℝ) (hm : 0 < m) (i : Fin 3) :
    massShellCoordinateFrequency m hm i.succ =
      (fun p => 2 * Real.pi * inner ℝ p (EuclideanSpace.single i 1)) := by
  funext p
  change 2 * Real.pi * p i = 2 * Real.pi * inner ℝ p (EuclideanSpace.single i 1)
  congr 1
  simpa only [one_mul, conj_trivial] using (EuclideanSpace.inner_single_right i 1 p).symm

assert_pure_kernel massShellCoordinateFrequency_spatial

/-- Exact equality in the completed L² space between an actual translated test
    restriction and the phase multiplier. This is independent of the Fock model. -/
theorem massShellRestriction_coordinateTranslation_eq_phaseL2
    (m : ℝ) (hm : 0 < m) (μ : Fin 4) (t : ℝ) (f : SchwartzSpace4) :
    (massShellRestriction m hm
      (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) :
        MeasureTheory.Lp ℂ 2 (massShellMeasure m hm)) =
      UnboundedOperator.phaseL2 (massShellCoordinateFrequency m hm μ)
        (massShellCoordinateFrequency_measurable m hm μ) t (massShellRestriction m hm f) := by
  let u : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f
  let v : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)
  change v = UnboundedOperator.phaseL2 _ _ t u
  apply UnboundedOperator.eq_phaseL2_of_ae
  filter_upwards [(massShellRestrictionFn_memLp m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)).coeFn_toLp,
    (massShellRestrictionFn_memLp m hm f).coeFn_toLp] with p htrans hf
  change v p = massShellRestrictionFn m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) p at htrans
  change u p = massShellRestrictionFn m hm f p at hf
  rw [htrans, hf]
  exact massShellRestrictionFn_coordinateTranslation m hm μ t f p

assert_pure_kernel massShellCoordinateFrequency_measurable
assert_pure_kernel massShellRestriction_coordinateTranslation_eq_phaseL2

/-- Actual test restrictions have vanishing matrix coefficients along every
    nonzero spatial coordinate translation. The weighted L² amplitude is
    genuinely integrable, so the Riemann-Lebesgue argument is nonvacuous. -/
theorem massShellRestriction_spatialTranslation_weakMixing (m : ℝ) (hm : 0 < m)
    (i : Fin 3) (f g : SchwartzSpace4) :
    Filter.Tendsto (fun t : ℝ => inner ℂ (massShellRestriction m hm f)
      (massShellRestriction m hm
        (poincareActTestFn ((Pi.single i.succ t : MinkowskiSpace), (1 : SL2C)) g)))
      Filter.atTop (nhds 0) := by
  let ρ (p : EuclideanSpace ℝ (Fin 3)) := ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))
  have hρ : Measurable ρ :=
    Measurable.ennreal_ofReal (measurable_const.div (measurable_const.mul
      (onShellEnergy_contDiff m hm).continuous.measurable))
  have hfinite : ∀ᵐ p ∂MeasureTheory.volume, ρ p < ⊤ :=
    Filter.Eventually.of_forall fun _ => ENNReal.ofReal_lt_top
  have he : EuclideanSpace.single i (1 : ℝ) ≠ 0 := by simp
  let u : MeasureTheory.Lp ℂ 2 (MeasureTheory.volume.withDensity ρ) :=
    massShellRestriction m hm f
  let v : MeasureTheory.Lp ℂ 2 (MeasureTheory.volume.withDensity ρ) :=
    massShellRestriction m hm g
  have h := UnboundedOperator.tendsto_inner_phaseL2_atTop ρ hρ hfinite
    (EuclideanSpace.single i 1) he u v
  have hphase (t : ℝ) :
      (massShellRestriction m hm
        (poincareActTestFn ((Pi.single i.succ t : MinkowskiSpace), (1 : SL2C)) g) :
          MeasureTheory.Lp ℂ 2 (massShellMeasure m hm)) =
        UnboundedOperator.phaseL2 (fun p => 2 * Real.pi *
          inner ℝ p (EuclideanSpace.single i 1)) (by fun_prop) t v := by
    have hphase := massShellRestriction_coordinateTranslation_eq_phaseL2 m hm i.succ t g
    simp only [massShellCoordinateFrequency_spatial] at hphase
    exact hphase
  change Filter.Tendsto (fun t : ℝ => inner ℂ u
    (massShellRestriction m hm
      (poincareActTestFn ((Pi.single i.succ t : MinkowskiSpace), (1 : SL2C)) g) :
        MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))) _ _
  simp_rw [hphase]
  exact h

assert_pure_kernel massShellRestriction_spatialTranslation_weakMixing
#check massShellCoordinateFrequency
#check massShellRestriction_coordinateTranslation_eq_phaseL2
#check massShellRestriction_spatialTranslation_weakMixing

/-- Coordinate translations act continuously on every actual one-particle test
    vector. The phase has modulus one even though its frequency is unbounded;
    the L² dominated-convergence argument uses the fixed test vector as bound. -/
theorem massShellRestriction_coordinateTranslation_continuous (m : ℝ) (hm : 0 < m)
    (μ : Fin 4) (f : SchwartzSpace4) :
    Continuous (fun t : ℝ => massShellRestriction m hm
      (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)) := by
  let ω (p : EuclideanSpace ℝ (Fin 3)) := 2 * Real.pi * massShellEmbed m hm p μ
  have hω : Measurable ω :=
    (continuous_const.mul ((EuclideanSpace.proj μ).continuous.comp
      (massShellEmbed_continuous m hm))).measurable
  let u : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f
  let v (t : ℝ) : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)
  change Continuous v
  apply UnboundedOperator.continuous_of_phase_relation ω hω u v
  intro t
  filter_upwards [(massShellRestrictionFn_memLp m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f)).coeFn_toLp,
    (massShellRestrictionFn_memLp m hm f).coeFn_toLp] with p htrans hf
  change v t p = massShellRestrictionFn m hm
    (poincareActTestFn ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) f) p at htrans
  change u p = massShellRestrictionFn m hm f p at hf
  rw [htrans, hf]
  exact massShellRestrictionFn_coordinateTranslation m hm μ t f p

assert_pure_kernel massShellRestriction_coordinateTranslation_continuous

/-! ### Density of real test-function mass-shell restrictions

The span is taken over ℂ: the spacetime test functions are real-valued,
while the one-particle Hilbert space is complex. Compact smooth wave packets
extend across the mass-shell graph, and Fourier inversion together with real
and imaginary parts expresses each such packet as two real-test restrictions.
No axiom of the free-field constructor enters this argument.
-/

open scoped ContDiff

/-- Separate the energy coordinate from the three spatial coordinates. -/
noncomputable def massShellCoordinates :
    EuclideanSpace ℝ (Fin 4) ≃L[ℝ] ℝ × EuclideanSpace ℝ (Fin 3) :=
  LinearEquiv.toContinuousLinearEquiv
    { toFun := fun x => (x 0, WithLp.toLp 2 (fun i : Fin 3 => x i.succ))
      invFun := fun z => WithLp.toLp 2 (Fin.cons z.1 (WithLp.ofLp z.2))
      left_inv := by
        intro x
        ext i
        refine Fin.cases ?_ (fun j => ?_) i <;> rfl
      right_inv := by intro z; rfl
      map_add' := by intros; rfl
      map_smul' := by intros; rfl }

@[simp] theorem massShellCoordinates_embed (m : ℝ) (hm : 0 < m)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellCoordinates (massShellEmbed m hm p) = (onShellEnergy m hm p, p) := by
  rfl

/-- Extend a compact smooth spatial wave packet to a Schwartz function of all
    four momentum coordinates, with exactly the prescribed mass-shell values. -/
theorem exists_schwartz_massShell_extension (m : ℝ) (hm : 0 < m)
    (g : EuclideanSpace ℝ (Fin 3) → ℂ) (hg : HasCompactSupport g)
    (hgs : ContDiff ℝ ∞ g) :
    ∃ F : SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ,
      ∀ p, F (massShellEmbed m hm p) = g p := by
  obtain ⟨F, hF⟩ := GraphRestrictionDensity.exists_schwartz_extension
    (onShellEnergy m hm) (onShellEnergy_contDiff m hm).continuous g hg hgs
  refine ⟨SchwartzMap.compCLMOfContinuousLinearEquiv ℂ massShellCoordinates F, ?_⟩
  intro p
  change F (massShellCoordinates (massShellEmbed m hm p)) = g p
  rw [massShellCoordinates_embed]
  exact hF p

/-- A compact smooth complex wave packet is the complex linear combination of
    the restrictions of two real-valued Schwartz spacetime test functions. -/
theorem exists_real_massShellRestrictionFn_decomposition (m : ℝ) (hm : 0 < m)
    (g : EuclideanSpace ℝ (Fin 3) → ℂ) (hg : HasCompactSupport g)
    (hgs : ContDiff ℝ ∞ g) :
    ∃ f₁ f₂ : SchwartzSpace4, ∀ p,
      massShellRestrictionFn m hm f₁ p + Complex.I * massShellRestrictionFn m hm f₂ p = g p := by
  obtain ⟨F, hF⟩ := exists_schwartz_massShell_extension m hm g hg hgs
  let f := FourierTransform.fourier F
  let f₁ : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.reCLM f
  let f₂ : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.imCLM f
  have hdecomp : f = toComplexSchwartz f₁ + Complex.I • toComplexSchwartz f₂ := by
    change f = f₁.postcompCLM Complex.ofRealCLM + Complex.I • f₂.postcompCLM Complex.ofRealCLM
    ext x
    simp only [SchwartzMap.add_apply, SchwartzMap.postcompCLM_apply,
      Complex.ofRealCLM_apply, SchwartzMap.smul_apply, smul_eq_mul]
    rw [mul_comm]
    exact (Complex.re_add_im (f x)).symm
  have hInv : FourierTransform.fourierInv (toComplexSchwartz f₁) +
      Complex.I • FourierTransform.fourierInv (toComplexSchwartz f₂) = F := by
    rw [← FourierTransform.fourierInv_smul, ← FourierTransform.fourierInv_add, ← hdecomp]
    exact FourierTransform.fourierInv_fourier_eq F
  refine ⟨f₁, f₂, fun p => ?_⟩
  have h := congr_fun (congr_arg SchwartzMap.toFun hInv) (massShellEmbed m hm p)
  change massShellRestrictionFn m hm f₁ p +
    Complex.I * massShellRestrictionFn m hm f₂ p = F (massShellEmbed m hm p) at h
  exact h.trans (hF p)

/-- The bounded positive mass-shell density makes every compact spatial set
    finite in mass-shell measure. -/
noncomputable instance massShellMeasure_isFiniteMeasureOnCompacts (m : ℝ) (hm : 0 < m) :
    MeasureTheory.IsFiniteMeasureOnCompacts (massShellMeasure m hm) := by
  letI := MeasureTheory.IsFiniteMeasureOnCompacts.smul
    (MeasureTheory.volume : MeasureTheory.Measure (EuclideanSpace ℝ (Fin 3)))
    (c := ENNReal.ofReal (1 / (2 * m))) ENNReal.ofReal_ne_top
  constructor
  intro K hK
  exact lt_of_le_of_lt (massShellMeasure_le_smul_volume m hm K) hK.measure_lt_top

/-- Every one-particle vector represented by a compact smooth function already
    lies in the algebraic complex span of real test-function restrictions. -/
theorem mem_span_massShellRestriction_of_compact_smooth (m : ℝ) (hm : 0 < m)
    (ψ : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))
    (g : EuclideanSpace ℝ (Fin 3) → ℂ)
    (hψ : ⇑ψ =ᵐ[massShellMeasure m hm] g)
    (hg : HasCompactSupport g) (hgs : ContDiff ℝ ∞ g) :
    ψ ∈ Submodule.span ℂ (Set.range (massShellRestriction m hm)) := by
  obtain ⟨f₁, f₂, hf⟩ := exists_real_massShellRestrictionFn_decomposition m hm g hg hgs
  let u₁ : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f₁
  let u₂ : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f₂
  have heq : ψ = massShellRestriction m hm f₁ + Complex.I • massShellRestriction m hm f₂ := by
    change ψ = u₁ + Complex.I • u₂
    apply MeasureTheory.Lp.ext
    filter_upwards [hψ, MeasureTheory.Lp.coeFn_add u₁ (Complex.I • u₂),
      MeasureTheory.Lp.coeFn_smul Complex.I u₂,
      (massShellRestrictionFn_memLp m hm f₁).coeFn_toLp,
      (massShellRestrictionFn_memLp m hm f₂).coeFn_toLp] with p hψp hadd hsmul h₁ h₂
    change u₁ p = massShellRestrictionFn m hm f₁ p at h₁
    change u₂ p = massShellRestrictionFn m hm f₂ p at h₂
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] at hadd hsmul
    calc
      ψ p = g p := hψp
      _ = massShellRestrictionFn m hm f₁ p + Complex.I *
        massShellRestrictionFn m hm f₂ p := (hf p).symm
      _ = u₁ p + Complex.I * u₂ p := by rw [h₁, h₂]
      _ = u₁ p + (Complex.I • u₂) p := by rw [hsmul]
      _ = (u₁ + Complex.I • u₂) p := hadd.symm
  rw [heq]
  let S : Submodule ℂ (OneParticleSpace m hm) :=
    Submodule.span ℂ (Set.range (massShellRestriction m hm))
  have h₁ : massShellRestriction m hm f₁ ∈ S := Submodule.subset_span ⟨f₁, rfl⟩
  have h₂ : massShellRestriction m hm f₂ ∈ S := Submodule.subset_span ⟨f₂, rfl⟩
  exact S.add_mem h₁ (S.smul_mem Complex.I h₂)

/-- The complex span of the mass-shell restrictions of real Schwartz test
    functions is dense in the actual one-particle Hilbert space. -/
theorem massShellRestriction_dense_span (m : ℝ) (hm : 0 < m) :
    (Submodule.span ℂ (Set.range (massShellRestriction m hm))).topologicalClosure = ⊤ := by
  apply Submodule.dense_iff_topologicalClosure_eq_top.mp
  have hd := MeasureTheory.Lp.dense_hasCompactSupport_contDiff
    (μ := massShellMeasure m hm) (F := ℂ) (p := 2) (by norm_num)
  apply hd.mono
  intro ψ hψ
  obtain ⟨g, hψg, hg, hgs⟩ := hψ
  exact mem_span_massShellRestriction_of_compact_smooth m hm ψ g hψg hg hgs

/-- Continuous complex-linear operators on the one-particle space are determined
    by their values on restrictions of real spacetime test functions. -/
theorem massShellRestriction_ext (m : ℝ) (hm : 0 < m)
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]
    {T S : OneParticleSpace m hm →L[ℂ] E}
    (h : ∀ f : SchwartzSpace4, T (massShellRestriction m hm f) =
      S (massShellRestriction m hm f)) : T = S := by
  apply ContinuousLinearMap.ext_on
    (Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm))
  rintro _ ⟨f, rfl⟩
  exact h f

/-- The Segal field operator as a plain function on Fock space:
    φ(f)(Ψ) = a(f̃_m) Ψ + a†(f̃_m) Ψ

    where f̃_m = massShellRestriction m hm f is the Fourier transform of f
    restricted to the mass shell, and a, a† are the Fock space annihilation
    and creation operators.

    This is the actual quantum field operator for the free scalar field.
    It maps n-particle states to superpositions of (n-1)- and (n+1)-particle
    states. It is the underlying function of `freeScalarField`'s `fieldMap` on the
    finite-particle domain (see `segalFieldFn_map_add`, `segalFieldFn_smul`).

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

Session 239 replaced incomplete structure fields by named private axioms so that
assumptions remained visible in dependency reports. Subsequent work constructed
the one-particle Hilbert space, completed Fock space, and finite-particle Segal
field. Separability is a theorem; cyclicity, bounded covariance and spatial weak
mixing proved the group laws, domain invariance and vacuum uniqueness, and
strongly continuous translations supplied the actual energy-momentum generators.

The 2026-10-22 construction now provides the representation itself by second
quantization of positive-phase multiplication and the measure-preserving
transpose Lorentz action on the positive mass shell. Its vacuum invariance and
field covariance are theorems with the original names and types. All these
constructions have only the standard kernel axioms in their closure. The joint
spectral measure and its forward-cone support are also constructed from positive
mass-shell multiplication on completed symmetric sectors and their Hilbert sum.
Locality is the sole remaining model assumption in `freeScalarField`.
References:
  * Reed & Simon, Vol. I Thm II.6 (separability of Fock space; the reference
    for the theorem `freeScalarField_separable_axiom`).
  * Reed & Simon, Vol. II Ch. X.7, Prop X.41, Thm X.41 (Poincare rep).
  * Folland, *Quantum Field Theory*, Ch. 4 (one-particle Wigner rep).
  * Streater & Wightman, *PCT*, Ch. 3, Thm 3-5 (vacuum uniqueness).
-/

/-- **Separability of the free-scalar Fock space** `Γ(L²(H_m, dΩ_m))` — a
    THEOREM since free-field separability stage 2
    (claude-lp-separable-stage2-2026-10-16; an axiom from session 239 until
    then). Proof: `BoseFockSpace.instSeparableSpace` (FockSpace.lean) over
    the stage-1 `SeparableSpace (OneParticleSpace m hm)` instance
    (claude-lp-separable-2026-10-16); reference Reed & Simon Vol. I Thm II.6.

    The name keeps its historical `_axiom` suffix so that every downstream
    reference (the `separable` field of `freeScalarField`) is unchanged; it is
    NOT an axiom. The `ScalarFockSpace` instances are the `BoseFockSpace`
    instances under anonymous names (defeq, not syntactic), so the instance is
    reached by `inferInstanceAs` on the unfolded type. -/
private theorem freeScalarField_separable_axiom (m : ℝ) (hm : 0 < m) :
    TopologicalSpace.SeparableSpace (ScalarFockSpace m hm) :=
  inferInstanceAs (TopologicalSpace.SeparableSpace (BoseFockSpace (OneParticleSpace m hm)))

-- Controls (claude-lp-separable-stage2-2026-10-16, hazard H4): the theorem
-- elaborates against the SAME topology the anonymous `NormedAddCommGroup`
-- instance on the type synonym `ScalarFockSpace` declares (explicit instance
-- path, no diamond), and it is pure kernel.
example (m : ℝ) (hm : 0 < m) :
    @TopologicalSpace.SeparableSpace (ScalarFockSpace m hm)
      (@UniformSpace.toTopologicalSpace _ (@PseudoMetricSpace.toUniformSpace _
        (@SeminormedAddCommGroup.toPseudoMetricSpace _
          (@NormedAddCommGroup.toSeminormedAddCommGroup _ inferInstance)))) :=
  freeScalarField_separable_axiom m hm
#print axioms freeScalarField_separable_axiom
assert_no_sorry freeScalarField_separable_axiom
assert_pure_kernel freeScalarField_separable_axiom

/-! ### Constructed Poincaré action on the massive one-particle space -/

/-- The independent mass-shell construction uses the same actual energy and embedding. -/
private theorem massShellEmbed_eq_independentShell (m : ℝ) (hm : 0 < m) :
    massShellEmbed m hm = MassShellLorentz.shell m := by
  funext p
  ext i
  exact Fin.cases rfl (fun _ => rfl) i

/-- Fourier duality acts by the transpose Lorentz matrix on positive-shell momentum. -/
private noncomputable def scalarPoincareShellMap (m : ℝ) (g : PoincareCover) :
    EuclideanSpace ℝ (Fin 3) → EuclideanSpace ℝ (Fin 3) :=
  MassShellLorentz.shellMap m (MassShellLorentz.transposeLorentz (sl2c_to_lorentz g.2))

private theorem scalarPoincareShellMap_measurePreserving (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) :
    MeasureTheory.MeasurePreserving (scalarPoincareShellMap m g)
      (massShellMeasure m hm) (massShellMeasure m hm) :=
  MassShellLorentz.measurePreserving_shellMap m hm
    (MassShellLorentz.transposeLorentz (sl2c_to_lorentz g.2))

private theorem massShellEmbed_scalarPoincareShellMap (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) (p : EuclideanSpace ℝ (Fin 3)) :
    massShellEmbed m hm (scalarPoincareShellMap m g p) =
      WithLp.toLp 2 ((sl2c_to_lorentz g.2).val.transpose.mulVec
        (WithLp.ofLp (massShellEmbed m hm p))) := by
  rw [massShellEmbed_eq_independentShell]
  exact MassShellLorentz.shell_shellMap m hm
    (MassShellLorentz.transposeLorentz (sl2c_to_lorentz g.2)) p

/-- The positive inverse-Fourier phase for the actual spacetime translation. -/
private noncomputable def scalarPoincareFrequency (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  2 * Real.pi * inner ℝ (WithLp.toLp 2 g.1) (massShellEmbed m hm p)

private theorem scalarPoincareFrequency_measurable (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) : Measurable (scalarPoincareFrequency m hm g) := by
  unfold scalarPoincareFrequency
  exact (continuous_const.mul (continuous_const.inner
    (massShellEmbed_continuous m hm))).measurable

/-- The actual one-particle Poincaré map: transpose-shell pullback followed by
    positive-phase multiplication. Both factors are constructed isometries. -/
private noncomputable def scalarOneParticlePoincare (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) : OneParticleSpace m hm →ₗᵢ[ℂ] OneParticleSpace m hm where
  toLinearMap :=
    (UnboundedOperator.phaseL2 (scalarPoincareFrequency m hm g)
      (scalarPoincareFrequency_measurable m hm g) 1).toLinearMap.comp
      (MeasureTheory.Lp.compMeasurePreservingₗ ℂ (scalarPoincareShellMap m g)
        (scalarPoincareShellMap_measurePreserving m hm g))
  norm_map' f := by
    change ‖UnboundedOperator.phaseL2 (scalarPoincareFrequency m hm g)
      (scalarPoincareFrequency_measurable m hm g) 1
        (MeasureTheory.Lp.compMeasurePreserving (scalarPoincareShellMap m g)
          (scalarPoincareShellMap_measurePreserving m hm g) f)‖ = ‖f‖
    rw [UnboundedOperator.phaseL2_norm]
    exact MeasureTheory.Lp.norm_compMeasurePreserving
      (f : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))
      (scalarPoincareShellMap_measurePreserving m hm g)

/-- Exact scalar restriction formula for every Poincaré transformation. The
    Fourier identity and Lorentz geometry are independent of any Fock assumption. -/
private theorem massShellRestrictionFn_poincare (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionFn m hm (poincareActTestFn g f) p =
      UnboundedOperator.phaseSymbol (scalarPoincareFrequency m hm g) 1 p *
        massShellRestrictionFn m hm f (scalarPoincareShellMap m g p) := by
  have hFourier (q : SchwartzSpace4) (z : EuclideanSpace ℝ (Fin 4)) :
      FourierTransform.fourierInv (toComplexSchwartz q) z =
        FourierTransform.fourierInv (fun x => (q x : ℂ)) z :=
    congrFun (SchwartzMap.fourierInv_coe (toComplexSchwartz q)) z
  unfold massShellRestrictionFn
  rw [hFourier, PoincareFourierAction.fourierInv_poincareActTestFn, hFourier,
    massShellEmbed_scalarPoincareShellMap]
  congr 1
  simp only [UnboundedOperator.phaseSymbol, scalarPoincareFrequency, one_mul, mul_comm]

/-- The constructed one-particle isometry acts on the actual L² restrictions of
    real test functions, including the representatives' almost-everywhere transport. -/
private theorem scalarOneParticlePoincare_restriction (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) (f : SchwartzSpace4) :
    scalarOneParticlePoincare m hm g (massShellRestriction m hm f) =
      massShellRestriction m hm (poincareActTestFn g f) := by
  let φ := scalarPoincareShellMap m g
  have hφ := scalarPoincareShellMap_measurePreserving m hm g
  let u : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f
  let v : MeasureTheory.Lp ℂ 2 (massShellMeasure m hm) :=
    massShellRestriction m hm (poincareActTestFn g f)
  change UnboundedOperator.phaseL2 (scalarPoincareFrequency m hm g)
    (scalarPoincareFrequency_measurable m hm g) 1
      (MeasureTheory.Lp.compMeasurePreserving φ hφ u) = v
  symm
  apply UnboundedOperator.eq_phaseL2_of_ae
  have hu : u =ᵐ[massShellMeasure m hm] massShellRestrictionFn m hm f :=
    (massShellRestrictionFn_memLp m hm f).coeFn_toLp
  have hv : v =ᵐ[massShellMeasure m hm]
      massShellRestrictionFn m hm (poincareActTestFn g f) :=
    (massShellRestrictionFn_memLp m hm (poincareActTestFn g f)).coeFn_toLp
  have hpull := MeasureTheory.Lp.coeFn_compMeasurePreserving u hφ
  have huφ := hφ.quasiMeasurePreserving.ae_eq_comp hu
  filter_upwards [hv, hpull, huφ] with p hvp hpp hup
  rw [hvp, hpp, hup]
  exact massShellRestrictionFn_poincare m hm g f p

assert_pure_kernel scalarPoincareShellMap_measurePreserving
assert_pure_kernel scalarOneParticlePoincare
assert_pure_kernel massShellRestrictionFn_poincare
assert_pure_kernel scalarOneParticlePoincare_restriction

/-- **Constructed datum (2026-10-22):** second quantization Γ(U) of the actual
    phase and Lorentz mass-shell pullback. The historical name/type are preserved. -/
private noncomputable def freeScalarField_poincareRep_axiom (m : ℝ) (hm : 0 < m) :
    PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) :=
  fun g => BoseFockSpace.secondQuantization (OneParticleSpace m hm)
    (scalarOneParticlePoincare m hm g)

/-- **Axiom retired (2026-10-22):** the constructed second quantization fixes Ω. -/
private theorem freeScalarField_vacuum_invariant_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover),
      freeScalarField_poincareRep_axiom m hm g
        (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
      BoseFockSpace.vacuum (OneParticleSpace m hm) := by
  intro g
  exact BoseFockSpace.secondQuantization_vacuum (OneParticleSpace m hm)
    (scalarOneParticlePoincare m hm g)

assert_pure_kernel freeScalarField_poincareRep_axiom
assert_pure_kernel freeScalarField_vacuum_invariant_axiom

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
    by_cases h2 : Memℓp (fun n : ℕ => match n with
        | 0 => (0 : BosonNParticleSpace h 0)
        | k + 1 => BoseFockSpace.creationH h g k (Ψ.1 k)) 2
    · have hleft : BoseFockSpace.creation h g (c • Ψ) = ⟨_, hiff.mpr h2⟩ :=
        dif_pos (hiff.mpr h2)
      have hright : BoseFockSpace.creation h g Ψ = ⟨_, h2⟩ := dif_pos h2
      rw [hleft, hright]
      apply Subtype.ext
      exact hcomp
    · have hleft : BoseFockSpace.creation h g (c • Ψ) = 0 := dif_neg (mt hiff.mp h2)
      have hright : BoseFockSpace.creation h g Ψ = 0 := dif_neg h2
      rw [hleft, hright, smul_zero]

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
    by_cases h2 : Memℓp
        (fun n : ℕ => BoseFockSpace.annihilationH h g n (Ψ.1 (n + 1))) 2
    · have hleft : BoseFockSpace.annihilation h g (c • Ψ) = ⟨_, hiff.mpr h2⟩ :=
        dif_pos (hiff.mpr h2)
      have hright : BoseFockSpace.annihilation h g Ψ = ⟨_, h2⟩ := dif_pos h2
      rw [hleft, hright]
      apply Subtype.ext
      exact hcomp
    · have hleft : BoseFockSpace.annihilation h g (c • Ψ) = 0 := dif_neg (mt hiff.mp h2)
      have hright : BoseFockSpace.annihilation h g Ψ = 0 := dif_neg h2
      rw [hleft, hright, smul_zero]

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
      `[propext, Classical.choice, Quot.sound]` since session 919 (until then
      it also carried FockSpace's `bosonGramPerm_cons_laplace`, which s919
      proved), no `sorryAx`;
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

/-- **Axiom retired (2026-10-22):** full Poincare covariance of the free scalar field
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
    (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`). The repaired family
    is now constructed and kernel-checked as the second quantisation of
    `(u(a,A)h)(p) = e^{+2πi⟨a, ι(p)⟩} h(φ_Λ(p))`, where `ι(φ_Λ p) = Λᵀ ι(p)`. -/
private theorem freeScalarField_covariance_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4)
      (x : ScalarFockSpace m hm), x ∈ scalarFPDomain m hm →
      freeScalarField_poincareRep_axiom m hm g (segalFieldFn m hm f x) =
      ∑ _β : Unit, (1 : ℂ) •
        segalFieldFn m hm (poincareActTestFn g f)
          (freeScalarField_poincareRep_axiom m hm g x) := by
  intro g _α f x hx
  have he := BoseFockSpace.secondQuantization_segalField (OneParticleSpace m hm)
    (scalarOneParticlePoincare m hm g) (massShellRestriction m hm f) hx
  have hh := he.trans (congrArg
    (fun z : OneParticleSpace m hm => BoseFockSpace.segalField z
      (BoseFockSpace.secondQuantization (OneParticleSpace m hm)
        (scalarOneParticlePoincare m hm g) x))
    (scalarOneParticlePoincare_restriction m hm g f))
  simp only [Fintype.sum_unique, one_smul]
  exact hh

assert_pure_kernel freeScalarField_covariance_axiom
#print axioms freeScalarField_poincareRep_axiom
#print axioms freeScalarField_vacuum_invariant_axiom
#print axioms freeScalarField_covariance_axiom
    -- s904: binder narrowed from `⊤` to the finite-particle domain together with
    -- `commonDomain`; the statement is on the underlying Fock vectors and the
    -- structure field wraps it (`covariance := fun g α f x => … x.val x.2`).

/-! ### Representation laws forced by the actual cyclic vacuum -/

/-- The abstract word API is exactly the actual Segal word on mass-shell packets. -/
private theorem scalarWord_eq_segalWord (m : ℝ) (hm : 0 < m) (fs : List SchwartzSpace4) :
    CyclicCovariance.word (segalFieldFn m hm)
      (BoseFockSpace.vacuum (OneParticleSpace m hm)) fs =
      BoseFockSpace.segalWord (OneParticleSpace m hm)
        (fs.map (massShellRestriction m hm)) := by
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    change segalFieldFn m hm f (CyclicCovariance.word (segalFieldFn m hm)
      (BoseFockSpace.vacuum (OneParticleSpace m hm)) fs) =
      segalFieldFn m hm f (BoseFockSpace.segalWord (OneParticleSpace m hm)
        (fs.map (massShellRestriction m hm)))
    rw [ih]

/-- The vacuum is cyclic for the actual free-field operators, independently of
    any assumption about the Poincaré maps. -/
theorem scalarField_vacuum_cyclic (m : ℝ) (hm : 0 < m) :
    Dense ((Submodule.span ℂ (Set.range (CyclicCovariance.word (segalFieldFn m hm)
      (BoseFockSpace.vacuum (OneParticleSpace m hm))))) : Set (ScalarFockSpace m hm)) := by
  have hd := BoseFockSpace.dense_span_range_segalWord_map (OneParticleSpace m hm)
    (massShellRestriction m hm)
    (Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm))
  have hw : (fun fs : List SchwartzSpace4 => BoseFockSpace.segalWord (OneParticleSpace m hm)
      (fs.map (massShellRestriction m hm))) = CyclicCovariance.word (segalFieldFn m hm)
      (BoseFockSpace.vacuum (OneParticleSpace m hm)) :=
    funext (fun fs => (scalarWord_eq_segalWord m hm fs).symm)
  rw [hw] at hd
  exact hd

/-- **Redundant axiom retired (2026-10-21):** bounded covariance and vacuum
    invariance for a Poincaré transformation and its inverse force an isometric
    one-particle action. The actual Fock pure-tensor contractions and their dense
    complex span then give inner-product preservation on the whole Fock space.
    This preserves the exact historical statement and uses neither the former
    unitarity axiom nor the multiplication or domain-invariance theorems. The
    formerly opaque maps, covariance and vacuum invariance are now constructed
    above, so this unchanged proof has only standard kernel axioms. -/
private theorem freeScalarField_poincareRep_unitary_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (x y : ScalarFockSpace m hm),
      @inner ℂ (ScalarFockSpace m hm) _
        (freeScalarField_poincareRep_axiom m hm g x)
        (freeScalarField_poincareRep_axiom m hm g y) =
      @inner ℂ (ScalarFockSpace m hm) _ x y := by
  intro g x y
  let R := massShellRestriction m hm
  let U := freeScalarField_poincareRep_axiom m hm
  have hR : Dense ((Submodule.span ℂ (Set.range R)) : Set (OneParticleSpace m hm)) :=
    Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm)
  have hcov (a : PoincareCover) (f : SchwartzSpace4)
      (z : BoseFockSpace (OneParticleSpace m hm))
      (hz : z ∈ BoseFockSpace.finiteParticle (OneParticleSpace m hm)) :
      U a (BoseFockSpace.segalField (R f) z) =
        BoseFockSpace.segalField (R (poincareActTestFn a f)) (U a z) := by
    have hcov := freeScalarField_covariance_axiom m hm a () f z hz
    simp only [Fintype.sum_unique, one_smul] at hcov
    exact hcov
  let T := BoseFockSpace.oneParticleIsometryOfCovariance (OneParticleSpace m hm)
    R hR (U g) (U g⁻¹) (poincareActTestFn g) (poincareActTestFn g⁻¹)
    (poincareActTestFn_inv_act g)
    (freeScalarField_vacuum_invariant_axiom m hm g)
    (freeScalarField_vacuum_invariant_axiom m hm g⁻¹) (hcov g) (hcov g⁻¹)
  have hT (f : SchwartzSpace4) : T (R f) = R (poincareActTestFn g f) :=
    BoseFockSpace.oneParticleIsometryOfCovariance_label (OneParticleSpace m hm)
      R hR (U g) (U g⁻¹) (poincareActTestFn g) (poincareActTestFn g⁻¹)
      (poincareActTestFn_inv_act g)
      (freeScalarField_vacuum_invariant_axiom m hm g)
      (freeScalarField_vacuum_invariant_axiom m hm g⁻¹) (hcov g) (hcov g⁻¹) f
  apply FockIsometricIntertwiner.inner_map_map_of_covariance (OneParticleSpace m hm)
    (Set.range R) hR T (U g) (freeScalarField_vacuum_invariant_axiom m hm g) _ x y
  rintro f ⟨q, rfl⟩ z hz
  rw [hT]
  exact hcov g q z hz

assert_no_sorry freeScalarField_poincareRep_unitary_axiom
assert_not_axiom freeScalarField_poincareRep_unitary_axiom
  uses freeScalarField_poincareRep_unitary_axiom
assert_pure_kernel freeScalarField_poincareRep_unitary_axiom
#print axioms freeScalarField_poincareRep_unitary_axiom

example (g : PoincareCover) (x y : ScalarFockSpace 1 zero_lt_one) :
    inner ℂ (freeScalarField_poincareRep_axiom 1 zero_lt_one g x)
      (freeScalarField_poincareRep_axiom 1 zero_lt_one g y) = inner ℂ x y :=
  freeScalarField_poincareRep_unitary_axiom 1 zero_lt_one g x y

/-- **Redundant axiom retired (2026-10-21):** covariance, vacuum invariance and
    the actual cyclic vacuum force the Poincaré multiplication law.
    The exact historical statement is preserved. The representation, covariance
    and vacuum invariance are now proved above; no unitarity or domain-invariance
    assumption enters this unchanged proof. -/
private theorem freeScalarField_poincareRep_mul_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g₁ g₂ : PoincareCover),
      freeScalarField_poincareRep_axiom m hm (g₁ * g₂) =
      freeScalarField_poincareRep_axiom m hm g₁ *
      freeScalarField_poincareRep_axiom m hm g₂ := by
  apply CyclicCovariance.mul_eq_of_covariance (segalFieldFn m hm)
    (BoseFockSpace.vacuum (OneParticleSpace m hm)) (scalarFPDomain m hm : Set _)
    (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    (fun f _ hx => segalFieldFn_mem_fp m hm f hx) (scalarField_vacuum_cyclic m hm)
    poincareActTestFn poincareActTestFn_mul (freeScalarField_poincareRep_axiom m hm)
    (freeScalarField_vacuum_invariant_axiom m hm)
  intro g f x hx
  simpa using freeScalarField_covariance_axiom m hm g () f x hx

/-- **Redundant axiom retired (2026-10-21):** covariance maps a finite field
    word to a word of the same length. The closure of the bounded-length span
    is exactly the completed finite-sector cutoff. Boundedness of the constructed
    representation extends this invariance to every finite-particle vector.
    Covariance and vacuum invariance are now proved above; neither multiplication
    nor domain invariance is assumed in this unchanged proof.

    This is the exact s904 domain statement, preserving the genuine
    finite-particle domain introduced there. -/
private theorem freeScalarField_poincareRep_domain_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (g : PoincareCover) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
        freeScalarField_poincareRep_axiom m hm g x ∈ scalarFPDomain m hm := by
  intro g x hx
  apply BoseFockSpace.map_mem_finiteParticle_of_indexed_word_length
    (OneParticleSpace m hm) (massShellRestriction m hm)
    (Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm))
    (freeScalarField_poincareRep_axiom m hm g) (fun ts => ?_) hx
  have hw := CyclicCovariance.map_word_reindex (segalFieldFn m hm)
    (BoseFockSpace.vacuum (OneParticleSpace m hm)) (scalarFPDomain m hm : Set _)
    (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    (fun f _ hy => segalFieldFn_mem_fp m hm f hy) (poincareActTestFn g)
    (freeScalarField_poincareRep_axiom m hm g) (freeScalarField_vacuum_invariant_axiom m hm g)
    (fun f y hy => by simpa using freeScalarField_covariance_axiom m hm g () f y hy) ts
  rw [scalarWord_eq_segalWord, scalarWord_eq_segalWord] at hw
  refine Eq.mpr (congrArg (fun z : ScalarFockSpace m hm =>
    z ∈ BoseFockSpace.segalWordSpanLE (OneParticleSpace m hm)
      (Set.range (massShellRestriction m hm)) ts.length) hw) ?_
  apply Submodule.subset_span
  refine ⟨(ts.map (poincareActTestFn g)).map (massShellRestriction m hm), ?_, by simp, rfl⟩
  intro y hy
  obtain ⟨f, _, rfl⟩ := List.mem_map.mp hy
  exact ⟨f, rfl⟩

#check @scalarField_vacuum_cyclic
assert_pure_kernel scalarField_vacuum_cyclic
assert_no_sorry freeScalarField_poincareRep_mul_axiom
assert_no_sorry freeScalarField_poincareRep_domain_axiom
assert_not_axiom freeScalarField_poincareRep_mul_axiom uses freeScalarField_poincareRep_mul_axiom
assert_not_axiom freeScalarField_poincareRep_domain_axiom
  uses freeScalarField_poincareRep_domain_axiom
-- The former model assumptions are now constructed; pin the stronger pure closure.
assert_not_axiom freeScalarField_poincareRep_mul_axiom
  uses freeScalarField_poincareRep_unitary_axiom
assert_not_axiom freeScalarField_poincareRep_domain_axiom
  uses freeScalarField_poincareRep_unitary_axiom
assert_pure_kernel freeScalarField_poincareRep_mul_axiom
assert_pure_kernel freeScalarField_poincareRep_domain_axiom

example (g₁ g₂ : PoincareCover) :
    freeScalarField_poincareRep_axiom 1 zero_lt_one (g₁ * g₂) =
      freeScalarField_poincareRep_axiom 1 zero_lt_one g₁ *
        freeScalarField_poincareRep_axiom 1 zero_lt_one g₂ :=
  freeScalarField_poincareRep_mul_axiom 1 zero_lt_one g₁ g₂

example (g : PoincareCover) (x : ScalarFockSpace 1 zero_lt_one)
    (hx : x ∈ scalarFPDomain 1 zero_lt_one) :
    freeScalarField_poincareRep_axiom 1 zero_lt_one g x ∈ scalarFPDomain 1 zero_lt_one :=
  freeScalarField_poincareRep_domain_axiom 1 zero_lt_one g x hx

#print axioms freeScalarField_poincareRep_mul_axiom
#print axioms freeScalarField_poincareRep_domain_axiom

/-- **Redundant axiom retired (2026-10-18):** the identity acts as the identity.
    Multiplicativity makes `U(1)` idempotent, while preservation of the inner
    product makes it injective. Cancelling `U(1)` gives the result.

    The representation, covariance and vacuum invariance are now constructed
    above; this unchanged identity proof therefore has pure kernel closure.
    The historical name and exact statement are preserved. -/
private theorem freeScalarField_poincareRep_one_axiom (m : ℝ) (hm : 0 < m) :
    freeScalarField_poincareRep_axiom m hm 1 = 1 := by
  have hinj : Function.Injective (freeScalarField_poincareRep_axiom m hm 1) := by
    intro x y hxy
    apply sub_eq_zero.mp
    apply (inner_self_eq_zero (𝕜 := ℂ)).mp
    have h := freeScalarField_poincareRep_unitary_axiom m hm 1 (x - y) (x - y)
    rw [map_sub, hxy, sub_self] at h
    exact h.symm.trans (inner_zero_left (𝕜 := ℂ) (0 : ScalarFockSpace m hm))
  ext x
  apply hinj
  have h := congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm => T x)
    (freeScalarField_poincareRep_mul_axiom m hm 1 1)
  simpa only [one_mul, ContinuousLinearMap.mul_apply, ContinuousLinearMap.one_apply]
    using h.symm

#check @freeScalarField_poincareRep_one_axiom
example : freeScalarField_poincareRep_axiom 1 (by norm_num) 1 = 1 :=
  freeScalarField_poincareRep_one_axiom 1 (by norm_num)

-- Multiplicativity alone is insufficient: zero is idempotent but does not
-- preserve the inner product even on the concrete Hilbert space ℂ.
example : (0 : ℂ →L[ℂ] ℂ) * 0 = 0 := by simp
example : ¬ (∀ x y : ℂ,
    inner ℂ ((0 : ℂ →L[ℂ] ℂ) x) ((0 : ℂ →L[ℂ] ℂ) y) = inner ℂ x y) := by
  intro h
  have h1 := h 1 1
  norm_num at h1
#print axioms freeScalarField_poincareRep_one_axiom
assert_no_sorry freeScalarField_poincareRep_one_axiom
assert_not_axiom freeScalarField_poincareRep_one_axiom uses freeScalarField_poincareRep_one_axiom

/-- The proved Poincaré laws turn the actual bounded map into a unitary
    operator, including surjectivity. The preimage is the action of the inverse
    transformation; no energy-momentum or translation-generator assumption enters. -/
private noncomputable def freeScalarField_poincareUnitaryOp (m : ℝ) (hm : 0 < m)
    (g : PoincareCover) : UnitaryOp (ScalarFockSpace m hm) where
  toClm := freeScalarField_poincareRep_axiom m hm g
  inner_preserving := freeScalarField_poincareRep_unitary_axiom m hm g
  surjective := by
    intro x
    refine ⟨freeScalarField_poincareRep_axiom m hm g⁻¹ x, ?_⟩
    have h := congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm => T x)
      (freeScalarField_poincareRep_mul_axiom m hm g g⁻¹)
    simpa only [mul_inv_cancel, freeScalarField_poincareRep_one_axiom,
      ContinuousLinearMap.one_apply, ContinuousLinearMap.mul_apply] using h.symm

private def scalarCoordinateTranslation (μ : Fin 4) (t : ℝ) : PoincareCover :=
  ((Pi.single μ t : MinkowskiSpace), (1 : SL2C))

private theorem scalarCoordinateTranslation_zero (μ : Fin 4) :
    scalarCoordinateTranslation μ 0 = (1 : PoincareCover) := by
  change (_, _) = ((0 : MinkowskiSpace), (1 : SL2C))
  simp

private theorem scalarCoordinateTranslation_add (μ : Fin 4) (s t : ℝ) :
    scalarCoordinateTranslation μ (s + t) =
      scalarCoordinateTranslation μ s * scalarCoordinateTranslation μ t := by
  change (⟨Pi.single μ (s + t), (1 : SL2C)⟩ : PoincareCover) =
    ⟨Pi.single μ s + lorentzAction (sl2c_to_lorentz (1 : SL2C)) (Pi.single μ t),
      (1 : SL2C) * 1⟩
  suffices h : Pi.single μ t = t • Matrix.col (1 : Matrix (Fin 4) (Fin 4) ℝ) μ by
    simpa [lorentzAction, Pi.single_add] using h
  ext i
  by_cases hi : i = μ
  · subst i
    simp [Matrix.col]
  · simp [Matrix.col, hi, Ne.symm hi]

/-- **Vacuum-uniqueness axiom retired (2026-10-21):** spatial translations
    are weakly mixing on the actual one-particle mass-shell space. Covariance
    lifts this decay to every positive-particle sector and then to completed
    Fock vectors. A vector invariant under all Poincaré transformations is
    invariant under this spatial subgroup, so it lies in the vacuum line.
    No spectral condition, joint spectral measure or translation-generator
    premise enters this proof. The exact historical statement is preserved. -/
private theorem freeScalarField_vacuum_unique_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (ψ : ScalarFockSpace m hm),
      (∀ g : PoincareCover, freeScalarField_poincareRep_axiom m hm g ψ = ψ) →
      ∃ c : ℂ, ψ = c • (BoseFockSpace.vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm) := by
  intro ψ hψ
  let R := massShellRestriction m hm
  let U := freeScalarField_poincareRep_axiom m hm
  have hR : Dense ((Submodule.span ℂ (Set.range R)) : Set (OneParticleSpace m hm)) :=
    Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm)
  have hcov (a : PoincareCover) (f : SchwartzSpace4)
      (z : BoseFockSpace (OneParticleSpace m hm))
      (hz : z ∈ BoseFockSpace.finiteParticle (OneParticleSpace m hm)) :
      U a (BoseFockSpace.segalField (R f) z) =
        BoseFockSpace.segalField (R (poincareActTestFn a f)) (U a z) := by
    have hcov := freeScalarField_covariance_axiom m hm a () f z hz
    simp only [Fintype.sum_unique, one_smul] at hcov
    exact hcov
  let T (g : PoincareCover) := BoseFockSpace.oneParticleIsometryOfCovariance
    (OneParticleSpace m hm) R hR (U g) (U g⁻¹)
    (poincareActTestFn g) (poincareActTestFn g⁻¹) (poincareActTestFn_inv_act g)
    (freeScalarField_vacuum_invariant_axiom m hm g)
    (freeScalarField_vacuum_invariant_axiom m hm g⁻¹) (hcov g) (hcov g⁻¹)
  have hT (g : PoincareCover) (f : SchwartzSpace4) : T g (R f) = R (poincareActTestFn g f) :=
    BoseFockSpace.oneParticleIsometryOfCovariance_label (OneParticleSpace m hm)
      R hR (U g) (U g⁻¹) (poincareActTestFn g) (poincareActTestFn g⁻¹)
      (poincareActTestFn_inv_act g)
      (freeScalarField_vacuum_invariant_axiom m hm g)
      (freeScalarField_vacuum_invariant_axiom m hm g⁻¹) (hcov g) (hcov g⁻¹) f
  apply FockWeakMixing.eq_smul_vacuum_of_indexed_weakMixing_covariance
    (OneParticleSpace m hm) Filter.atTop R hR
    (fun t : ℝ => T (scalarCoordinateTranslation 1 t))
    (fun t : ℝ => U (scalarCoordinateTranslation 1 t))
    (fun t => freeScalarField_vacuum_invariant_axiom m hm (scalarCoordinateTranslation 1 t))
    _ _ ψ (fun t => hψ (scalarCoordinateTranslation 1 t))
  · intro t f z hz
    rw [hT]
    exact hcov (scalarCoordinateTranslation 1 t) f z hz
  · intro f g
    have heq : (fun t : ℝ => inner ℂ (R f) (T (scalarCoordinateTranslation 1 t) (R g))) =
        (fun t : ℝ => inner ℂ (R f) (R (poincareActTestFn (scalarCoordinateTranslation 1 t) g))) :=
      funext fun t => congrArg (fun w => inner ℂ (R f) w) (hT (scalarCoordinateTranslation 1 t) g)
    rw [heq]
    exact massShellRestriction_spatialTranslation_weakMixing m hm 0 f g

assert_no_sorry freeScalarField_vacuum_unique_axiom
#check @freeScalarField_vacuum_unique_axiom
assert_not_axiom freeScalarField_vacuum_unique_axiom uses freeScalarField_vacuum_unique_axiom
#print axioms freeScalarField_vacuum_unique_axiom

example (ψ : ScalarFockSpace 1 zero_lt_one)
    (hψ : ∀ g : PoincareCover, freeScalarField_poincareRep_axiom 1 zero_lt_one g ψ = ψ) :
    ∃ c : ℂ, ψ = c • (BoseFockSpace.vacuum (OneParticleSpace 1 zero_lt_one) :
      ScalarFockSpace 1 zero_lt_one) :=
  freeScalarField_vacuum_unique_axiom 1 zero_lt_one ψ hψ

/-- The constructed representation has continuous coordinate-translation
    orbits: covariance identifies its one-particle action with the Fourier
    phase, and the dense Fock pure tensors extend continuity to every state.
    Neither the energy-momentum data nor its former Stone tie is used. -/
private theorem freeScalarField_coordinateTranslation_continuous (m : ℝ) (hm : 0 < m)
    (μ : Fin 4) (x : ScalarFockSpace m hm) :
    Continuous (fun t : ℝ => freeScalarField_poincareRep_axiom m hm
      (scalarCoordinateTranslation μ t) x) := by
  let R := massShellRestriction m hm
  let U := freeScalarField_poincareRep_axiom m hm
  have hR : Dense ((Submodule.span ℂ (Set.range R)) : Set (OneParticleSpace m hm)) :=
    Submodule.dense_iff_topologicalClosure_eq_top.mpr (massShellRestriction_dense_span m hm)
  have hcov (a : PoincareCover) (f : SchwartzSpace4)
      (z : BoseFockSpace (OneParticleSpace m hm))
      (hz : z ∈ BoseFockSpace.finiteParticle (OneParticleSpace m hm)) :
      U a (BoseFockSpace.segalField (R f) z) =
        BoseFockSpace.segalField (R (poincareActTestFn a f)) (U a z) := by
    have hcov := freeScalarField_covariance_axiom m hm a () f z hz
    simp only [Fintype.sum_unique, one_smul] at hcov
    exact hcov
  let T (g : PoincareCover) := BoseFockSpace.oneParticleIsometryOfCovariance
    (OneParticleSpace m hm) R hR (U g) (U g⁻¹)
    (poincareActTestFn g) (poincareActTestFn g⁻¹) (poincareActTestFn_inv_act g)
    (freeScalarField_vacuum_invariant_axiom m hm g)
    (freeScalarField_vacuum_invariant_axiom m hm g⁻¹) (hcov g) (hcov g⁻¹)
  have hT (g : PoincareCover) (f : SchwartzSpace4) : T g (R f) = R (poincareActTestFn g f) :=
    BoseFockSpace.oneParticleIsometryOfCovariance_label (OneParticleSpace m hm)
      R hR (U g) (U g⁻¹) (poincareActTestFn g) (poincareActTestFn g⁻¹)
      (poincareActTestFn_inv_act g)
      (freeScalarField_vacuum_invariant_axiom m hm g)
      (freeScalarField_vacuum_invariant_axiom m hm g⁻¹) (hcov g) (hcov g⁻¹) f
  apply FockStrongContinuity.continuous_orbit_of_indexed_covariance
    (OneParticleSpace m hm) R hR (fun t => T (scalarCoordinateTranslation μ t))
    (fun t => U (scalarCoordinateTranslation μ t))
    (fun t => freeScalarField_vacuum_invariant_axiom m hm (scalarCoordinateTranslation μ t))
  · intro t f z hz
    rw [hT]
    exact hcov (scalarCoordinateTranslation μ t) f z hz
  · intro f
    have heq : (fun t => T (scalarCoordinateTranslation μ t) (R f)) =
        (fun t => R (poincareActTestFn (scalarCoordinateTranslation μ t) f)) :=
      funext (fun t => hT (scalarCoordinateTranslation μ t) f)
    rw [heq]
    exact massShellRestriction_coordinateTranslation_continuous m hm μ f

/-- The coordinate translations of the actual free-field representation,
    bundled with their proved group laws and strong continuity. -/
private noncomputable def freeScalarField_translationGroup (m : ℝ) (hm : 0 < m)
    (μ : Fin 4) : StronglyContUnitaryGroup (ScalarFockSpace m hm) where
  U t := freeScalarField_poincareUnitaryOp m hm (scalarCoordinateTranslation μ t)
  map_zero := by
    apply UnitaryOp.ext'
    change freeScalarField_poincareRep_axiom m hm (scalarCoordinateTranslation μ 0) = _
    rw [scalarCoordinateTranslation_zero, freeScalarField_poincareRep_one_axiom]
    rfl
  map_add s t := by
    change freeScalarField_poincareRep_axiom m hm (scalarCoordinateTranslation μ (s + t)) = _
    rw [scalarCoordinateTranslation_add, freeScalarField_poincareRep_mul_axiom]
    rfl
  strong_continuity := freeScalarField_coordinateTranslation_continuous m hm μ

assert_no_sorry freeScalarField_coordinateTranslation_continuous
assert_no_sorry freeScalarField_translationGroup
#print axioms freeScalarField_translationGroup

assert_no_sorry freeScalarField_poincareUnitaryOp
assert_pure_kernel scalarCoordinateTranslation_zero
assert_pure_kernel scalarCoordinateTranslation_add

/-- **Data axiom retired (2026-10-21):** the energy-momentum operators
    are the actual generators of the proved coordinate-translation groups.
    The carrier and historical declaration type are unchanged. No separate
    choice of operators or graph-tie assumption is introduced. -/
private noncomputable def freeScalarField_energyMomentumOp_axiom (m : ℝ) (hm : 0 < m) :
    Fin 4 → UnboundedOperator (ScalarFockSpace m hm) :=
  fun μ => (freeScalarField_translationGroup m hm μ).generator

/-- **Stone-tie axiom retired (2026-10-21):** the actual representation's
    coordinate translations form the group constructed above. Its generator
    defines `P_μ`, so both graph inclusions hold on the full generator domain.
    Strong continuity was proved first from Fourier phases and Fock density,
    independently of either historical axiom. The exact old existential and
    both graph-inclusion conclusions are retained. -/
private theorem freeScalarField_translations_generated_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (μ : Fin 4),
      ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm =
          freeScalarField_poincareRep_axiom m hm
            ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf
          (freeScalarField_energyMomentumOp_axiom m hm μ) ∧
        (freeScalarField_energyMomentumOp_axiom m hm μ).IsExtensionOf
          G.generator := by
  intro μ
  refine ⟨freeScalarField_translationGroup m hm μ, ?_, ?_, ?_⟩
  · intro t
    rfl
  · exact Set.Subset.rfl
  · exact Set.Subset.rfl

/-- **Redundant axiom retired (2026-10-18):** each `P_μ` is self-adjoint.
    The existing Stone tie identifies its graph with the generator of a
    strongly continuous unitary group. The in-house `stones_theorem_reverse`
    proves that generator self-adjoint, including its full domain.

    The energy-momentum operators and translation-generator tie were also
    constructed in 2026-10-21 above. This original self-adjointness proof body,
    exact statement and historical name are preserved. -/
private theorem freeScalarField_momentum_selfAdjoint_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (μ : Fin 4), (freeScalarField_energyMomentumOp_axiom m hm μ).IsSelfAdjoint := by
  intro μ
  obtain ⟨G, _, hGP, hPG⟩ := freeScalarField_translations_generated_axiom m hm μ
  have hEq : freeScalarField_energyMomentumOp_axiom m hm μ = G.generator :=
    UnboundedOperator.ext (Set.Subset.antisymm hGP hPG)
  rw [hEq]
  exact stones_theorem_reverse G

#check @freeScalarField_momentum_selfAdjoint_axiom
example : (freeScalarField_energyMomentumOp_axiom 1 (by norm_num) 0).IsSelfAdjoint :=
  freeScalarField_momentum_selfAdjoint_axiom 1 (by norm_num) 0
#print axioms freeScalarField_momentum_selfAdjoint_axiom
assert_no_sorry freeScalarField_momentum_selfAdjoint_axiom
assert_not_axiom freeScalarField_momentum_selfAdjoint_axiom
  uses freeScalarField_momentum_selfAdjoint_axiom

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

/-- The newly constructed action agrees on the entire completed one-particle
space with the established positive coordinate-translation phase. -/
private theorem scalarOneParticle_coordinateTranslation_phase (m : ℝ) (hm : 0 < m)
    (μ : Fin 4) (t : ℝ) :
    (scalarOneParticlePoincare m hm (scalarCoordinateTranslation μ t)).toContinuousLinearMap =
      UnboundedOperator.phaseL2 (massShellCoordinateFrequency m hm μ)
        (massShellCoordinateFrequency_measurable m hm μ) t := by
  apply massShellRestriction_ext m hm
  intro f
  exact (scalarOneParticlePoincare_restriction m hm (scalarCoordinateTranslation μ t) f).trans
    (massShellRestriction_coordinateTranslation_eq_phaseL2 m hm μ t f)

/-- The constructed joint model uses exactly the existing Fourier frequency. -/
private theorem scalarJoint_frequency_eq (m : ℝ) (hm : 0 < m) (i : Fin 4) :
    ScalarJointSpectralConstruction.frequency m i = massShellCoordinateFrequency m hm i := by
  funext p
  refine Fin.cases ?_ (fun j => ?_) i
  · rfl
  · rfl

/-- The existing one-particle representation is the exact isometry used by the joint PVM. -/
private theorem scalarOneParticle_coordinateTranslation_isometry (m : ℝ) (hm : 0 < m)
    (i : Fin 4) (t : ℝ) :
    scalarOneParticlePoincare m hm (scalarCoordinateTranslation i t) =
      SymmetricL2Realization.phaseIsometry (MassShellLorentz.measure m)
        (ScalarJointSpectralConstruction.frequency m i)
        (ScalarJointSpectralConstruction.measurable_frequency m i) t := by
  apply LinearIsometry.ext
  intro x
  change scalarOneParticlePoincare m hm (scalarCoordinateTranslation i t) x =
    UnboundedOperator.phaseL2 (ScalarJointSpectralConstruction.frequency m i)
      (ScalarJointSpectralConstruction.measurable_frequency m i) t x
  have hphase := DFunLike.congr_fun (scalarOneParticle_coordinateTranslation_phase m hm i t) x
  simp only [← scalarJoint_frequency_eq m hm i] at hphase
  exact hphase

/-- The actual coordinate translation group is the constructed marginal spectral group. -/
private theorem freeScalarField_translationGroup_eq_spectral (m : ℝ) (hm : 0 < m)
    (i : Fin 4) :
    freeScalarField_translationGroup m hm i =
      ((ScalarJointSpectralConstruction.pvm m).marginalPVMB i).unitaryGroup := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  apply UnitaryOp.ext'
  change freeScalarField_poincareRep_axiom m hm (scalarCoordinateTranslation i t) =
    ((ScalarJointSpectralConstruction.pvm m).marginalPVMB i).expOp t
  rw [ScalarJointSpectralConstruction.expOp_eq_secondQuantization]
  unfold freeScalarField_poincareRep_axiom
  rw [scalarOneParticle_coordinateTranslation_isometry]
  rfl

/-- **Axiom retired (2026-10-22):** the actual joint Borel momentum measure.
    The construction uses positive mass-shell indicator projections, their
    restriction to completed symmetric sectors, and the full Fock direct sum.
    Its marginal spectral groups equal the existing translations, so the
    original Stone operators are represented on their entire domains. -/
private noncomputable def freeScalarField_jointSpectralMeasure_axiom (m : ℝ) (hm : 0 < m) :
    JointSpectralMeasureB (freeScalarField_energyMomentumOp_axiom m hm)
      (freeScalarField_momentum_selfAdjoint_axiom m hm) where
  pvm := ScalarJointSpectralConstruction.pvm m
  represents i := by
    apply BorelPVM.representsBW_of_eq_unbOperatorB
    change (freeScalarField_translationGroup m hm i).generator = _
    rw [freeScalarField_translationGroup_eq_spectral]
    exact BorelPVM.unitaryGroup_generator _

/-- **Axiom retired (2026-10-22):** the actual momentum PVM has forward-cone support.
    Every finite particle configuration lies in the cone. Indicator projection,
    isometric restriction, and the complete Hilbert sum preserve that support. -/
private theorem freeScalarField_spectralCondition_axiom (m : ℝ) (hm : 0 < m) :
    ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      (freeScalarField_jointSpectralMeasure_axiom m hm).pvm.proj S hS = OrthogonalProjection.zero := by
  intro S hS hcone
  exact ScalarJointSpectralConstruction.pvm_support m S hS hcone

assert_pure_kernel scalarJoint_frequency_eq
assert_pure_kernel scalarOneParticle_coordinateTranslation_isometry
assert_pure_kernel freeScalarField_translationGroup_eq_spectral
assert_pure_kernel freeScalarField_jointSpectralMeasure_axiom
assert_pure_kernel freeScalarField_spectralCondition_axiom

assert_not_axiom freeScalarField_translationGroup uses freeScalarField_energyMomentumOp_axiom
assert_not_axiom freeScalarField_translationGroup uses freeScalarField_translations_generated_axiom
assert_not_axiom freeScalarField_poincareUnitaryOp uses freeScalarField_energyMomentumOp_axiom
assert_not_axiom freeScalarField_poincareUnitaryOp uses freeScalarField_translations_generated_axiom

/-! The generator construction below now rests on the proved representation,
covariance and vacuum invariance above, and has pure kernel closure. -/
assert_no_sorry freeScalarField_energyMomentumOp_axiom
assert_no_sorry freeScalarField_translations_generated_axiom
assert_not_axiom freeScalarField_energyMomentumOp_axiom
  uses freeScalarField_energyMomentumOp_axiom
assert_not_axiom freeScalarField_energyMomentumOp_axiom
  uses freeScalarField_translations_generated_axiom
assert_not_axiom freeScalarField_translations_generated_axiom
  uses freeScalarField_energyMomentumOp_axiom
assert_not_axiom freeScalarField_translations_generated_axiom
  uses freeScalarField_translations_generated_axiom
#print axioms freeScalarField_energyMomentumOp_axiom
#print axioms freeScalarField_translations_generated_axiom

/-- The actual normalized vacuum belongs to every constructed generator domain:
    its translation orbit is constant, so its difference quotient is zero. -/
private theorem scalarVacuum_mem_energyMomentum_domain (m : ℝ) (hm : 0 < m) (μ : Fin 4) :
    BoseFockSpace.vacuum (OneParticleSpace m hm) ∈
      (freeScalarField_energyMomentumOp_axiom m hm μ).domain := by
  let Ω : ScalarFockSpace m hm := BoseFockSpace.vacuum (OneParticleSpace m hm)
  have hΩ (t : ℝ) : freeScalarField_poincareRep_axiom m hm
      (scalarCoordinateTranslation μ t) Ω = Ω :=
    freeScalarField_vacuum_invariant_axiom m hm (scalarCoordinateTranslation μ t)
  refine ⟨0, ?_⟩
  change Filter.Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ •
    (freeScalarField_poincareRep_axiom m hm (scalarCoordinateTranslation μ t)
      Ω - Ω)) _ _
  simp only [hΩ, sub_self, smul_zero]
  exact tendsto_const_nhds

/-- The constructed energy-momentum operators kill the actual nonzero vacuum. -/
private theorem scalarVacuum_energyMomentum_eq_zero (m : ℝ) (hm : 0 < m) (μ : Fin 4) :
    (freeScalarField_energyMomentumOp_axiom m hm μ).toFun
      ⟨BoseFockSpace.vacuum (OneParticleSpace m hm),
        scalarVacuum_mem_energyMomentum_domain m hm μ⟩ = 0 := by
  let Ω : ScalarFockSpace m hm := BoseFockSpace.vacuum (OneParticleSpace m hm)
  have hΩ (t : ℝ) : freeScalarField_poincareRep_axiom m hm
      (scalarCoordinateTranslation μ t) Ω = Ω :=
    freeScalarField_vacuum_invariant_axiom m hm (scalarCoordinateTranslation μ t)
  apply tendsto_nhds_unique (scalarVacuum_mem_energyMomentum_domain m hm μ).choose_spec
  change Filter.Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ •
    (freeScalarField_poincareRep_axiom m hm (scalarCoordinateTranslation μ t)
      Ω - Ω)) _ _
  simp only [hΩ, sub_self, smul_zero]
  exact tendsto_const_nhds

assert_no_sorry scalarVacuum_mem_energyMomentum_domain
assert_no_sorry scalarVacuum_energyMomentum_eq_zero

example : (freeScalarField_energyMomentumOp_axiom 1 zero_lt_one 3).IsSelfAdjoint :=
  freeScalarField_momentum_selfAdjoint_axiom 1 zero_lt_one 3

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

    Session 239 lifted the constructor's sorry'd sub-fields, locality among
    them, into named `private axiom` declarations. The only `private axiom` that remains
    in the constructor is `freeScalarField_locality_axiom` (the `locality`
    field); every other field is now constructed or proved. Concrete fields
    (`.vacuum`, `.fieldMap`, etc.) retain their explicit values.

    **Session 904 (`prop-2026-09-09-002`, option (a)):** `commonDomain` is the
    finite-particle submodule `scalarFPDomain m hm`, not `⊤`. Both linearity
    fields of `fieldMap` are THEOREMS (`segalFieldFn_map_add` on the domain,
    `segalFieldFn_smul` everywhere). The domain axiom introduced in s904 was
    retired on 2026-10-21 using actual finite-cutoff cyclicity and covariance;
    its historical name `freeScalarField_poincareRep_domain_axiom` remains. The def carries no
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
    -- Introduced as an axiom in s904; derived from covariance and vacuum invariance above.
  covariance := fun g α f x => freeScalarField_covariance_axiom m hm g α f x.val x.2
  locality := fun α β f g hsep x =>
    Subtype.ext (freeScalarField_locality_axiom m hm α β f g hsep x.val x.2)
  -- Session 239 lifted the sorry'd sub-fields into named `private axiom`
  -- declarations. Every field is now constructed or proved except locality
  -- (`freeScalarField_locality_axiom`); `map_add'` holds only after the s904
  -- narrowing of `commonDomain` (the `⊤` additivity axiom was kernel-refuted).

/-! Dependency audit after constructing the representation and its two laws.
The constructor retains the independent locality assumption. -/
assert_pure_kernel freeScalarField_poincareRep_one_axiom
assert_pure_kernel freeScalarField_poincareUnitaryOp
assert_pure_kernel freeScalarField_vacuum_unique_axiom
assert_pure_kernel freeScalarField_coordinateTranslation_continuous
assert_pure_kernel freeScalarField_translationGroup
assert_pure_kernel freeScalarField_energyMomentumOp_axiom
assert_pure_kernel freeScalarField_translations_generated_axiom
assert_pure_kernel freeScalarField_momentum_selfAdjoint_axiom
#print axioms freeScalarField
assert_uses_axiom_matching freeScalarField uses "PhysProof.freeScalarField_locality_axiom"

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
    change (FourierTransform.fourierInv a) (massShellEmbed m hm 0) +
      Complex.I • (FourierTransform.fourierInv b) (massShellEmbed m hm 0) =
      h (massShellEmbed m hm 0) at this
    simpa only [smul_eq_mul] using this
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
    Closure: `[propext, Classical.choice, Quot.sound]` since session 919. Until
    then it also carried FockSpace's `bosonGramPerm_cons_laplace` (the Fock
    inner product, not the axiom under test), and the guard was only
    `assert_no_sorry`; s919 proved that axiom, and the guard is now
    `assert_pure_kernel` as well.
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
  exact BoseFockSpace.segalField_vacuum (massShellRestriction m hm f)

/-- **The free scalar field is a nontrivial Wightman theory.**

    The Wightman axioms (W0-W7) are encoded in the `WightmanTheory` structure,
    which `freeScalarField` constructs; its `locality` field is supplied by the
    private `freeScalarField_locality_axiom`. The remaining mathematical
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

/-- **Conditional form: given its two spectral hypotheses, the free scalar field
    satisfies `hasMassGap m`.**

    Physically (physicist's units; not proved here) the spectrum of H is σ(H) = {0} ∪ [m, ∞).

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
  -- Conditional form is retained: the two spectral conclusions are hypotheses.
  -- The 2026-10-22 construction supplies the actual joint PVM and proves
  -- vanishing on (0, 2πm). A separate theorem must transport this fact to the
  -- canonical Hamiltonian measure and exhibit a nonzero positive-energy sector
  -- before removing the two premises. Neither threshold attainment nor the
  -- complete spectrum {0} ∪ [2πm, ∞) is claimed by this reduction lemma.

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
    exact BoseFockSpace.vacuum_inner_self (h := OneParticleSpace m hm)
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

/-! ### Segal field algebra, test-function linearity, and locality reduction (s978)

This section bridges `segalFieldFn m hm f` on `ScalarFockSpace m hm` with the
abstract Fock-space operator `BoseFockSpace.segalField` (`FockSpace.lean`),
proves ℝ-linearity of `toComplexSchwartz`, `massShellRestrictionFn`,
`massShellRestriction`, and `segalFieldFn` in the Schwartz test function `f`,
establishes vacuum expectation values and symmetry on `scalarFPDomain m hm`,
and proves that the operator-level locality condition (`freeScalarField_locality_axiom`)
on `scalarFPDomain m hm` is equivalent to the one-particle Pauli–Jordan vanishing
condition `Im ⟨f̃_m, g̃_m⟩_{L²(dΩ_m)} = 0` for spacelike-separated test functions.

All declarations in this section are 100% pure-kernel (`[propext, Classical.choice, Quot.sound]`,
no `sorryAx`, no project axioms). -/

section SegalFieldAlgebraAndLocality

/-- `toComplexSchwartz` maps the zero Schwartz function to zero. -/
theorem toComplexSchwartz_zero :
    toComplexSchwartz (0 : SchwartzSpace4) = 0 := by
  ext x
  change Complex.ofRealCLM ((0 : SchwartzSpace4) x) = 0
  simp

/-- `toComplexSchwartz` is additive. -/
theorem toComplexSchwartz_add (f g : SchwartzSpace4) :
    toComplexSchwartz (f + g) = toComplexSchwartz f + toComplexSchwartz g := by
  ext x
  change Complex.ofRealCLM ((f + g) x) =
    Complex.ofRealCLM (f x) + Complex.ofRealCLM (g x)
  simp

/-- `toComplexSchwartz` commutes with negation. -/
theorem toComplexSchwartz_neg (f : SchwartzSpace4) :
    toComplexSchwartz (-f) = -toComplexSchwartz f := by
  ext x
  change Complex.ofRealCLM ((-f) x) = -Complex.ofRealCLM (f x)
  simp

/-- `toComplexSchwartz` commutes with subtraction. -/
theorem toComplexSchwartz_sub (f g : SchwartzSpace4) :
    toComplexSchwartz (f - g) = toComplexSchwartz f - toComplexSchwartz g := by
  ext x
  change Complex.ofRealCLM ((f - g) x) =
    Complex.ofRealCLM (f x) - Complex.ofRealCLM (g x)
  simp

/-- `toComplexSchwartz` is ℝ-homogeneous (converting real scalar multiplication
    to `(r : ℂ) • ·`). -/
theorem toComplexSchwartz_smul (r : ℝ) (f : SchwartzSpace4) :
    toComplexSchwartz (r • f) = (r : ℂ) • toComplexSchwartz f := by
  ext x
  change Complex.ofRealCLM ((r • f) x) = (r : ℂ) * Complex.ofRealCLM (f x)
  simp

/-- The mass-shell restriction function of `0 : SchwartzSpace4` is identically zero. -/
theorem massShellRestrictionFn_zero (m : ℝ) (hm : 0 < m) :
    massShellRestrictionFn m hm (0 : SchwartzSpace4) = 0 := by
  ext p
  simp [massShellRestrictionFn, toComplexSchwartz_zero]

/-- The mass-shell restriction function is additive in the test function. -/
theorem massShellRestrictionFn_add (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestrictionFn m hm (f + g) =
      massShellRestrictionFn m hm f + massShellRestrictionFn m hm g := by
  ext p
  simp [massShellRestrictionFn, toComplexSchwartz_add, FourierTransform.fourierInv_add]

/-- The mass-shell restriction function commutes with negation of the test function. -/
theorem massShellRestrictionFn_neg (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestrictionFn m hm (-f) = -massShellRestrictionFn m hm f := by
  ext p
  have h := congr_fun (massShellRestrictionFn_add m hm f (-f)) p
  rw [add_neg_cancel, massShellRestrictionFn_zero] at h
  exact eq_neg_of_add_eq_zero_right h.symm

/-- The mass-shell restriction function commutes with subtraction of test functions. -/
theorem massShellRestrictionFn_sub (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestrictionFn m hm (f - g) =
      massShellRestrictionFn m hm f - massShellRestrictionFn m hm g := by
  rw [sub_eq_add_neg, massShellRestrictionFn_add, massShellRestrictionFn_neg, sub_eq_add_neg]

/-- The mass-shell restriction function is ℝ-homogeneous in the test function. -/
theorem massShellRestrictionFn_smul (m : ℝ) (hm : 0 < m) (r : ℝ) (f : SchwartzSpace4) :
    massShellRestrictionFn m hm (r • f) = (r : ℂ) • massShellRestrictionFn m hm f := by
  ext p
  unfold massShellRestrictionFn
  rw [toComplexSchwartz_smul, FourierTransform.fourierInv_smul]
  rfl

/-- The L² mass-shell restriction is additive in the test function. -/
theorem massShellRestriction_add (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestriction m hm (f + g) =
      massShellRestriction m hm f + massShellRestriction m hm g := by
  change (massShellRestrictionFn_memLp m hm (f + g)).toLp
      (massShellRestrictionFn m hm (f + g)) =
    ((massShellRestrictionFn_memLp m hm f).toLp (massShellRestrictionFn m hm f) +
     (massShellRestrictionFn_memLp m hm g).toLp (massShellRestrictionFn m hm g) :
      MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))
  rw [← MeasureTheory.MemLp.toLp_add]
  exact MeasureTheory.MemLp.toLp_congr _ _
    (Filter.EventuallyEq.of_eq (massShellRestrictionFn_add m hm f g))

/-- The L² mass-shell restriction of `0 : SchwartzSpace4` is the zero vector
    in `OneParticleSpace m hm`. -/
theorem massShellRestriction_zero (m : ℝ) (hm : 0 < m) :
    massShellRestriction m hm (0 : SchwartzSpace4) = 0 := by
  have h := massShellRestriction_add m hm 0 0
  rw [add_zero] at h
  exact add_left_cancel (h.symm.trans (add_zero _).symm)

/-- The L² mass-shell restriction commutes with negation of the test function. -/
theorem massShellRestriction_neg (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    massShellRestriction m hm (-f) = -massShellRestriction m hm f := by
  have h := massShellRestriction_add m hm f (-f)
  rw [add_neg_cancel, massShellRestriction_zero] at h
  exact eq_neg_of_add_eq_zero_right h.symm

/-- The L² mass-shell restriction commutes with subtraction of test functions. -/
theorem massShellRestriction_sub (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    massShellRestriction m hm (f - g) =
      massShellRestriction m hm f - massShellRestriction m hm g := by
  rw [sub_eq_add_neg, massShellRestriction_add, massShellRestriction_neg, sub_eq_add_neg]

/-- The L² mass-shell restriction is ℝ-homogeneous in the test function. -/
theorem massShellRestriction_smul (m : ℝ) (hm : 0 < m) (r : ℝ) (f : SchwartzSpace4) :
    massShellRestriction m hm (r • f) = (r : ℂ) • massShellRestriction m hm f := by
  change (massShellRestrictionFn_memLp m hm (r • f)).toLp
      (massShellRestrictionFn m hm (r • f)) =
    ((r : ℂ) • (massShellRestrictionFn_memLp m hm f).toLp (massShellRestrictionFn m hm f) :
      MeasureTheory.Lp ℂ 2 (massShellMeasure m hm))
  rw [← MeasureTheory.MemLp.toLp_const_smul]
  exact MeasureTheory.MemLp.toLp_congr _ _
    (Filter.EventuallyEq.of_eq (massShellRestrictionFn_smul m hm r f))

/-- `segalFieldFn m hm f` is definitionally
    `BoseFockSpace.segalField (massShellRestriction m hm f)`. -/
theorem segalFieldFn_eq_segalField (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    (x : ScalarFockSpace m hm) :
    segalFieldFn m hm f x =
      BoseFockSpace.segalField (massShellRestriction m hm f) x :=
  rfl

/-- The Segal field operator maps the zero Fock vector to zero. -/
theorem segalFieldFn_zero_state (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    segalFieldFn m hm f (0 : ScalarFockSpace m hm) = 0 :=
  BoseFockSpace.segalField_map_zero (massShellRestriction m hm f)

/-- The Segal field operator commutes with state negation on the finite-particle domain. -/
theorem segalFieldFn_map_neg (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    segalFieldFn m hm f (-x) = -segalFieldFn m hm f x :=
  BoseFockSpace.segalField_map_neg (massShellRestriction m hm f) hx

/-- The Segal field operator preserves state subtraction on the finite-particle domain. -/
theorem segalFieldFn_map_sub (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {x y : ScalarFockSpace m hm}
    (hx : x ∈ scalarFPDomain m hm) (hy : y ∈ scalarFPDomain m hm) :
    segalFieldFn m hm f (x - y) = segalFieldFn m hm f x - segalFieldFn m hm f y :=
  BoseFockSpace.segalField_map_sub (massShellRestriction m hm f) hx hy

/-- Smearing the Segal field with the zero test function produces the zero operator
    on Fock space. -/
theorem segalFieldFn_zero_test (m : ℝ) (hm : 0 < m) (x : ScalarFockSpace m hm) :
    segalFieldFn m hm (0 : SchwartzSpace4) x = 0 := by
  change BoseFockSpace.segalField (massShellRestriction m hm 0) x = 0
  rw [massShellRestriction_zero]
  exact BoseFockSpace.segalField_zero x

/-- On the finite-particle domain, the smeared Segal field is additive in the test function:
    `φ(f + g) Ψ = φ(f) Ψ + φ(g) Ψ`. -/
theorem segalFieldFn_add_test (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    segalFieldFn m hm (f + g) x = segalFieldFn m hm f x + segalFieldFn m hm g x := by
  change BoseFockSpace.segalField (massShellRestriction m hm (f + g)) x =
    BoseFockSpace.segalField (massShellRestriction m hm f) x +
    BoseFockSpace.segalField (massShellRestriction m hm g) x
  rw [massShellRestriction_add]
  exact BoseFockSpace.segalField_add_left
    (massShellRestriction m hm f) (massShellRestriction m hm g) hx

/-- On the finite-particle domain, the smeared Segal field commutes with negation
    of the test function: `φ(-f) Ψ = -φ(f) Ψ`. -/
theorem segalFieldFn_neg_test (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    segalFieldFn m hm (-f) x = -segalFieldFn m hm f x := by
  change BoseFockSpace.segalField (massShellRestriction m hm (-f)) x =
    -BoseFockSpace.segalField (massShellRestriction m hm f) x
  rw [massShellRestriction_neg]
  exact BoseFockSpace.segalField_neg (massShellRestriction m hm f) hx

/-- On the finite-particle domain, the smeared Segal field preserves subtraction
    of test functions: `φ(f - g) Ψ = φ(f) Ψ - φ(g) Ψ`. -/
theorem segalFieldFn_sub_test (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    segalFieldFn m hm (f - g) x = segalFieldFn m hm f x - segalFieldFn m hm g x := by
  have h1 := segalFieldFn_add_test m hm f (-g) hx
  have h2 := segalFieldFn_neg_test m hm g hx
  rw [← sub_eq_add_neg] at h1
  exact h1.trans (by rw [h2, ← sub_eq_add_neg])

/-- On the finite-particle domain, the smeared Segal field is ℝ-linear in the test function:
    `φ(r • f) Ψ = (r : ℂ) • φ(f) Ψ`. -/
theorem segalFieldFn_smul_test (m : ℝ) (hm : 0 < m) (r : ℝ) (f : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    segalFieldFn m hm (r • f) x = (r : ℂ) • segalFieldFn m hm f x := by
  change BoseFockSpace.segalField (massShellRestriction m hm (r • f)) x =
    (r : ℂ) • BoseFockSpace.segalField (massShellRestriction m hm f) x
  rw [massShellRestriction_smul]
  exact BoseFockSpace.segalField_smul_real r (massShellRestriction m hm f) hx

/-- The smeared Segal field operator is symmetric on `scalarFPDomain m hm`:
    `⟨φ(f) x, y⟩ = ⟨x, φ(f) y⟩`. -/
theorem segalFieldFn_symmetric (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4)
    {x y : ScalarFockSpace m hm}
    (hx : x ∈ scalarFPDomain m hm) (hy : y ∈ scalarFPDomain m hm) :
    @inner ℂ (ScalarFockSpace m hm) _ (segalFieldFn m hm f x) y =
      @inner ℂ (ScalarFockSpace m hm) _ x (segalFieldFn m hm f y) :=
  BoseFockSpace.segalField_symmetric (massShellRestriction m hm f) hx hy

/-- The one-point vacuum expectation value of the free scalar field vanishes:
    `⟨Ω, φ(f) Ω⟩ = 0`. -/
theorem segalFieldFn_vacuum_vev_zero (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    @inner ℂ (ScalarFockSpace m hm) _
      (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (segalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm))) = 0 :=
  BoseFockSpace.segalField_vacuum_vev_zero (massShellRestriction m hm f)

/-- The inner product of one-particle states created from the vacuum by `φ(f)` and `φ(g)`
    equals the mass-shell L² inner product `⟨f̃_m, g̃_m⟩`:
    `⟨φ(f) Ω, φ(g) Ω⟩ = ⟨f̃_m, g̃_m⟩`. -/
theorem segalFieldFn_vacuum_inner_eq (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    @inner ℂ (ScalarFockSpace m hm) _
      (segalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm)))
      (segalFieldFn m hm g (BoseFockSpace.vacuum (OneParticleSpace m hm))) =
    @inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm f) (massShellRestriction m hm g) :=
  BoseFockSpace.segalField_vacuum_inner_eq
    (massShellRestriction m hm f) (massShellRestriction m hm g)

/-- Acting with `φ(f)` on the Fock vacuum is an isometry from the mass-shell L² space:
    `‖φ(f) Ω‖ = ‖f̃_m‖`. -/
theorem segalFieldFn_vacuum_norm (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    ‖segalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm))‖ =
      ‖massShellRestriction m hm f‖ :=
  BoseFockSpace.segalField_vacuum_norm (massShellRestriction m hm f)

/-- **Canonical commutation relation for the smeared free scalar field
    on `scalarFPDomain m hm`:**
    `[φ(f), φ(g)] Ψ = (⟨f̃_m, g̃_m⟩ - ⟨g̃_m, f̃_m⟩) • Ψ`. -/
theorem segalFieldFn_commutator (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    segalFieldFn m hm f (segalFieldFn m hm g x) -
      segalFieldFn m hm g (segalFieldFn m hm f x) =
    (@inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm f) (massShellRestriction m hm g) -
      @inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm g) (massShellRestriction m hm f)) • x :=
  BoseFockSpace.segalField_commutator
    (massShellRestriction m hm f) (massShellRestriction m hm g) hx

/-- For any two vectors `u, v` in the complex one-particle Hilbert space, the antisymmetrized
    inner product `⟨u, v⟩ - ⟨v, u⟩` equals `2i · Im ⟨u, v⟩`. -/
theorem oneParticle_inner_sub_swap_eq_two_I_mul_im (m : ℝ) (hm : 0 < m)
    (u v : OneParticleSpace m hm) :
    @inner ℂ (OneParticleSpace m hm) _ u v - @inner ℂ (OneParticleSpace m hm) _ v u =
      (2 : ℂ) * Complex.I * ↑(@inner ℂ (OneParticleSpace m hm) _ u v).im := by
  have h : ∀ z : ℂ, z - starRingEnd ℂ z = (2 : ℂ) * Complex.I * ↑z.im := by
    intro z
    apply Complex.ext
    · simp [Complex.sub_re, Complex.mul_re, Complex.mul_im]
    · simp [Complex.sub_im, Complex.mul_re, Complex.mul_im]
      ring
  exact (congrArg (fun z : ℂ => @inner ℂ (OneParticleSpace m hm) _ u v - z)
    (inner_conj_symm (𝕜 := ℂ) v u).symm).trans
      (h (@inner ℂ (OneParticleSpace m hm) _ u v))

/-- Two one-particle vectors `u, v` have symmetric inner product `⟨u, v⟩ = ⟨v, u⟩`
    if and only if `Im ⟨u, v⟩ = 0`. -/
theorem oneParticle_inner_eq_swap_iff_im_eq_zero (m : ℝ) (hm : 0 < m)
    (u v : OneParticleSpace m hm) :
    @inner ℂ (OneParticleSpace m hm) _ u v = @inner ℂ (OneParticleSpace m hm) _ v u ↔
      (@inner ℂ (OneParticleSpace m hm) _ u v).im = 0 := by
  rw [← sub_eq_zero, oneParticle_inner_sub_swap_eq_two_I_mul_im]
  simp [Complex.I_ne_zero]

/-- **Pauli–Jordan form of the Segal field commutator on `scalarFPDomain m hm`:**
    `[φ(f), φ(g)] Ψ = (2i · Im ⟨f̃_m, g̃_m⟩) • Ψ`. -/
theorem segalFieldFn_commutator_eq_two_I_im_smul (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4)
    {x : ScalarFockSpace m hm} (hx : x ∈ scalarFPDomain m hm) :
    segalFieldFn m hm f (segalFieldFn m hm g x) -
      segalFieldFn m hm g (segalFieldFn m hm f x) =
    ((2 : ℂ) * Complex.I *
      ↑(@inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm f) (massShellRestriction m hm g)).im) • x := by
  rw [← oneParticle_inner_sub_swap_eq_two_I_mul_im]
  exact segalFieldFn_commutator m hm f g hx

/-- Vacuum expectation value of the commutator `[φ(f), φ(g)]`:
    `⟨Ω, [φ(f), φ(g)] Ω⟩ = 2i · Im ⟨f̃_m, g̃_m⟩`. -/
theorem segalFieldFn_commutator_vacuum_vev (m : ℝ) (hm : 0 < m) (f g : SchwartzSpace4) :
    @inner ℂ (ScalarFockSpace m hm) _
      (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (segalFieldFn m hm f
          (segalFieldFn m hm g (BoseFockSpace.vacuum (OneParticleSpace m hm))) -
        segalFieldFn m hm g
          (segalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm)))) =
    (2 : ℂ) * Complex.I *
      ↑(@inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm f) (massShellRestriction m hm g)).im := by
  set vac : BoseFockSpace (OneParticleSpace m hm) :=
    BoseFockSpace.vacuum (OneParticleSpace m hm)
  set cc : ℂ := (2 : ℂ) * Complex.I *
    ↑(@inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm f) (massShellRestriction m hm g)).im
  have hcomm : segalFieldFn m hm f (segalFieldFn m hm g vac) -
      segalFieldFn m hm g (segalFieldFn m hm f vac) = cc • vac :=
    segalFieldFn_commutator_eq_two_I_im_smul m hm f g
      (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
  rw [hcomm]
  change @inner ℂ (BoseFockSpace (OneParticleSpace m hm)) _ vac (cc • vac) = cc
  exact (inner_smul_right (𝕜 := ℂ) vac vac cc).trans
    ((congrArg (cc * ·) (BoseFockSpace.vacuum_inner_self (h := OneParticleSpace m hm))).trans
      (mul_one cc))

/-- **Necessary and sufficient condition for smeared Segal fields to commute
    on `scalarFPDomain m hm`:**
    `φ(f)` and `φ(g)` commute on all finite-particle states if and only if
    `Im ⟨f̃_m, g̃_m⟩ = 0`. -/
theorem segalFieldFn_commute_iff_im_inner_eq_zero (m : ℝ) (hm : 0 < m)
    (f g : SchwartzSpace4) :
    (∀ x ∈ scalarFPDomain m hm,
      segalFieldFn m hm f (segalFieldFn m hm g x) =
        segalFieldFn m hm g (segalFieldFn m hm f x)) ↔
    (@inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm f) (massShellRestriction m hm g)).im = 0 := by
  rw [← oneParticle_inner_eq_swap_iff_im_eq_zero]
  constructor
  · intro hcomm
    by_contra hne
    exact BoseFockSpace.segalField_noncomm_of_inner_ne
      (massShellRestriction m hm f) (massShellRestriction m hm g) hne
      (hcomm (BoseFockSpace.vacuum (OneParticleSpace m hm))
        (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm)))
  · intro heq x hx
    exact BoseFockSpace.segalField_comm_of_inner_eq
      (massShellRestriction m hm f) (massShellRestriction m hm g) heq hx

/-- **Reduction of `freeScalarField_locality_axiom` to the one-particle
    Pauli–Jordan identity:**
    the Fock-space locality statement (commutation of `segalFieldFn m hm f` and
    `segalFieldFn m hm g` on `scalarFPDomain m hm` for spacelike-separated test
    functions `f, g`) is equivalent to the vanishing of the imaginary part of the
    mass-shell inner product `Im ⟨f̃_m, g̃_m⟩_{L²(dΩ_m)} = 0` for all
    spacelike-separated `f, g`. -/
theorem freeScalarField_locality_iff_im_massShell_inner_eq_zero (m : ℝ) (hm : 0 < m) :
    (∀ (_α _β : Unit) (f g : SchwartzSpace4),
      (∀ (x y : EuclideanSpace ℝ (Fin 4)),
        f.toFun x ≠ 0 → g.toFun y ≠ 0 →
        lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                     (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
      ∀ (x : ScalarFockSpace m hm), x ∈ scalarFPDomain m hm →
        segalFieldFn m hm f (segalFieldFn m hm g x) =
        segalFieldFn m hm g (segalFieldFn m hm f x)) ↔
    (∀ (f g : SchwartzSpace4),
      (∀ (x y : EuclideanSpace ℝ (Fin 4)),
        f.toFun x ≠ 0 → g.toFun y ≠ 0 →
        lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                     (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
      (@inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm f) (massShellRestriction m hm g)).im = 0) := by
  constructor
  · intro hloc f g hsep
    exact (segalFieldFn_commute_iff_im_inner_eq_zero m hm f g).mp (hloc () () f g hsep)
  · intro him _ _ f g hsep
    exact (segalFieldFn_commute_iff_im_inner_eq_zero m hm f g).mpr (him f g hsep)

-- Inline #check and concrete m = 1 instantiations (Core Principle 6)
#check @toComplexSchwartz_zero
#check @toComplexSchwartz_add
#check @toComplexSchwartz_neg
#check @toComplexSchwartz_sub
#check @toComplexSchwartz_smul
#check @massShellRestrictionFn_zero
#check @massShellRestrictionFn_add
#check @massShellRestrictionFn_neg
#check @massShellRestrictionFn_sub
#check @massShellRestrictionFn_smul
#check @massShellRestriction_zero
#check @massShellRestriction_add
#check @massShellRestriction_neg
#check @massShellRestriction_sub
#check @massShellRestriction_smul
#check @segalFieldFn_eq_segalField
#check @segalFieldFn_zero_state
#check @segalFieldFn_map_neg
#check @segalFieldFn_map_sub
#check @segalFieldFn_zero_test
#check @segalFieldFn_add_test
#check @segalFieldFn_neg_test
#check @segalFieldFn_sub_test
#check @segalFieldFn_smul_test
#check @segalFieldFn_symmetric
#check @segalFieldFn_vacuum_vev_zero
#check @segalFieldFn_vacuum_inner_eq
#check @segalFieldFn_vacuum_norm
#check @segalFieldFn_commutator
#check @oneParticle_inner_sub_swap_eq_two_I_mul_im
#check @oneParticle_inner_eq_swap_iff_im_eq_zero
#check @segalFieldFn_commutator_eq_two_I_im_smul
#check @segalFieldFn_commutator_vacuum_vev
#check @segalFieldFn_commute_iff_im_inner_eq_zero
#check @freeScalarField_locality_iff_im_massShell_inner_eq_zero

example : massShellRestriction 1 one_pos (0 : SchwartzSpace4) = 0 :=
  massShellRestriction_zero 1 one_pos

example (x : ScalarFockSpace 1 one_pos) :
    segalFieldFn 1 one_pos (0 : SchwartzSpace4) x = 0 :=
  segalFieldFn_zero_test 1 one_pos x

example (f : SchwartzSpace4) :
    @inner ℂ (ScalarFockSpace 1 one_pos) _
      (BoseFockSpace.vacuum (OneParticleSpace 1 one_pos))
      (segalFieldFn 1 one_pos f
        (BoseFockSpace.vacuum (OneParticleSpace 1 one_pos))) = 0 :=
  segalFieldFn_vacuum_vev_zero 1 one_pos f

example (f g : SchwartzSpace4) :
    (∀ x ∈ scalarFPDomain 1 one_pos,
      segalFieldFn 1 one_pos f (segalFieldFn 1 one_pos g x) =
        segalFieldFn 1 one_pos g (segalFieldFn 1 one_pos f x)) ↔
    (@inner ℂ (OneParticleSpace 1 one_pos) _
      (massShellRestriction 1 one_pos f)
      (massShellRestriction 1 one_pos g)).im = 0 :=
  segalFieldFn_commute_iff_im_inner_eq_zero 1 one_pos f g

end SegalFieldAlgebraAndLocality

-- @audit type:axiom-trace: inspect the measured closure below. The identity and
-- self-adjointness assumptions were derived from surviving free-field assumptions
-- on 2026-10-18; this remains an axiom-backed construction with no sorryAx.
#print axioms freeScalarField_isWightman
-- @audit type:axiom-trace: inspect the measured closure below. The identity and
-- self-adjointness assumptions were derived from surviving free-field assumptions
-- on 2026-10-18; this remains an axiom-backed construction with no sorryAx.
#print axioms freeScalarField_massGap
-- @audit type:axiom-trace: inspect the measured closure below. The identity and
-- self-adjointness assumptions were derived from surviving free-field assumptions
-- on 2026-10-18; this remains an axiom-backed construction with no sorryAx.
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
-- The conditional mass-gap reduction is sorry-free. Its two explicit spectral
-- premises remain visible; this guard does not establish them.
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
-- The refutation must stay sorry-free. Until s919 assert_pure_kernel was
-- impossible here (bosonGramPerm_cons_laplace sat in the inner-product
-- instance); s919 proved that axiom, so these are now pure-kernel pins too.
assert_no_sorry freeScalarField_fieldMap_map_add_yields_false
assert_no_sorry segalFieldFn_map_add
assert_no_sorry segalFieldFn_mem_fp
assert_pure_kernel freeScalarField_fieldMap_map_smul_axiom
assert_pure_kernel segalFieldFn_smul
assert_pure_kernel creation_smul_full
assert_pure_kernel annihilation_smul_full
assert_pure_kernel freeScalarField_fieldMap_map_add_yields_false
assert_pure_kernel segalFieldFn_map_add
assert_pure_kernel segalFieldFn_mem_fp
assert_pure_kernel segalFieldFn_vacuum
-- s978: SegalFieldAlgebraAndLocality pure-kernel and sorry-free guards
assert_no_sorry toComplexSchwartz_zero
assert_no_sorry toComplexSchwartz_add
assert_no_sorry toComplexSchwartz_neg
assert_no_sorry toComplexSchwartz_sub
assert_no_sorry toComplexSchwartz_smul
assert_no_sorry massShellRestrictionFn_zero
assert_no_sorry massShellRestrictionFn_add
assert_no_sorry massShellRestrictionFn_neg
assert_no_sorry massShellRestrictionFn_sub
assert_no_sorry massShellRestrictionFn_smul
assert_no_sorry massShellRestriction_zero
assert_no_sorry massShellRestriction_add
assert_no_sorry massShellRestriction_neg
assert_no_sorry massShellRestriction_sub
assert_no_sorry massShellRestriction_smul
assert_no_sorry segalFieldFn_eq_segalField
assert_no_sorry segalFieldFn_zero_state
assert_no_sorry segalFieldFn_map_neg
assert_no_sorry segalFieldFn_map_sub
assert_no_sorry segalFieldFn_zero_test
assert_no_sorry segalFieldFn_add_test
assert_no_sorry segalFieldFn_neg_test
assert_no_sorry segalFieldFn_sub_test
assert_no_sorry segalFieldFn_smul_test
assert_no_sorry segalFieldFn_symmetric
assert_no_sorry segalFieldFn_vacuum_vev_zero
assert_no_sorry segalFieldFn_vacuum_inner_eq
assert_no_sorry segalFieldFn_vacuum_norm
assert_no_sorry segalFieldFn_commutator
assert_no_sorry oneParticle_inner_sub_swap_eq_two_I_mul_im
assert_no_sorry oneParticle_inner_eq_swap_iff_im_eq_zero
assert_no_sorry segalFieldFn_commutator_eq_two_I_im_smul
assert_no_sorry segalFieldFn_commutator_vacuum_vev
assert_no_sorry segalFieldFn_commute_iff_im_inner_eq_zero
assert_no_sorry freeScalarField_locality_iff_im_massShell_inner_eq_zero
assert_pure_kernel toComplexSchwartz_zero
assert_pure_kernel toComplexSchwartz_add
assert_pure_kernel toComplexSchwartz_neg
assert_pure_kernel toComplexSchwartz_sub
assert_pure_kernel toComplexSchwartz_smul
assert_pure_kernel massShellRestrictionFn_zero
assert_pure_kernel massShellRestrictionFn_add
assert_pure_kernel massShellRestrictionFn_neg
assert_pure_kernel massShellRestrictionFn_sub
assert_pure_kernel massShellRestrictionFn_smul
assert_pure_kernel massShellRestriction_zero
assert_pure_kernel massShellRestriction_add
assert_pure_kernel massShellRestriction_neg
assert_pure_kernel massShellRestriction_sub
assert_pure_kernel massShellRestriction_smul
assert_pure_kernel segalFieldFn_eq_segalField
assert_pure_kernel segalFieldFn_zero_state
assert_pure_kernel segalFieldFn_map_neg
assert_pure_kernel segalFieldFn_map_sub
assert_pure_kernel segalFieldFn_zero_test
assert_pure_kernel segalFieldFn_add_test
assert_pure_kernel segalFieldFn_neg_test
assert_pure_kernel segalFieldFn_sub_test
assert_pure_kernel segalFieldFn_smul_test
assert_pure_kernel segalFieldFn_symmetric
assert_pure_kernel segalFieldFn_vacuum_vev_zero
assert_pure_kernel segalFieldFn_vacuum_inner_eq
assert_pure_kernel segalFieldFn_vacuum_norm
assert_pure_kernel segalFieldFn_commutator
assert_pure_kernel oneParticle_inner_sub_swap_eq_two_I_mul_im
assert_pure_kernel oneParticle_inner_eq_swap_iff_im_eq_zero
assert_pure_kernel segalFieldFn_commutator_eq_two_I_im_smul
assert_pure_kernel segalFieldFn_commutator_vacuum_vev
assert_pure_kernel segalFieldFn_commute_iff_im_inner_eq_zero
assert_pure_kernel freeScalarField_locality_iff_im_massShell_inner_eq_zero
assert_no_sorry freeScalarField
#print axioms freeScalarField
-- These identifier-based pins fail if either retired theorem becomes an axiom again.
assert_not_axiom freeScalarField uses freeScalarField_poincareRep_one_axiom
assert_not_axiom freeScalarField uses freeScalarField_momentum_selfAdjoint_axiom
assert_not_axiom freeScalarField uses freeScalarField_poincareRep_mul_axiom
assert_not_axiom freeScalarField uses freeScalarField_poincareRep_unitary_axiom
assert_not_axiom freeScalarField uses freeScalarField_energyMomentumOp_axiom
assert_not_axiom freeScalarField uses freeScalarField_translations_generated_axiom
assert_not_axiom freeScalarField uses freeScalarField_poincareRep_domain_axiom
assert_not_axiom freeScalarField uses freeScalarField_vacuum_unique_axiom
assert_not_axiom freeScalarField uses freeScalarField_jointSpectralMeasure_axiom
assert_not_axiom freeScalarField uses freeScalarField_spectralCondition_axiom
assert_not_axiom freeScalarField_vacuum_unique_axiom
  uses freeScalarField_jointSpectralMeasure_axiom
assert_not_axiom freeScalarField_vacuum_unique_axiom
  uses freeScalarField_spectralCondition_axiom
assert_not_axiom freeScalarField_vacuum_unique_axiom
  uses freeScalarField_energyMomentumOp_axiom
assert_not_axiom freeScalarField_vacuum_unique_axiom
  uses freeScalarField_translations_generated_axiom
open scoped ContDiff

private def massShellControlBump : ContDiffBump (0 : EuclideanSpace ℝ (Fin 3)) :=
  ⟨1, 2, by norm_num, by norm_num⟩

/-- A concrete imaginary packet at mass one is reconstructed by real tests;
    its rest value is `I` and it vanishes outside the radius-two spatial ball. -/
theorem massShellRestriction_imaginary_packet_control :
    ∃ f₁ f₂ : SchwartzSpace4,
      (∀ p, massShellRestrictionFn 1 (by norm_num) f₁ p +
        Complex.I * massShellRestrictionFn 1 (by norm_num) f₂ p =
          Complex.I * (massShellControlBump p : ℂ)) ∧
      (massShellRestrictionFn 1 (by norm_num) f₁ 0 +
        Complex.I * massShellRestrictionFn 1 (by norm_num) f₂ 0 = Complex.I) ∧
      (∀ p, 2 ≤ ‖p‖ → massShellRestrictionFn 1 (by norm_num) f₁ p +
        Complex.I * massShellRestrictionFn 1 (by norm_num) f₂ p = 0) := by
  let g : EuclideanSpace ℝ (Fin 3) → ℂ := fun p =>
    Complex.I * (massShellControlBump p : ℂ)
  have hg : HasCompactSupport g := massShellControlBump.hasCompactSupport.comp_left
    (g := fun y : ℝ => Complex.I * (y : ℂ)) (by simp)
  have hgs : ContDiff ℝ ∞ g :=
    contDiff_const.mul (Complex.ofRealCLM.contDiff.comp massShellControlBump.contDiff)
  obtain ⟨f₁, f₂, hf⟩ := exists_real_massShellRestrictionFn_decomposition 1 (by norm_num) g hg hgs
  refine ⟨f₁, f₂, hf, ?_, ?_⟩
  · have hb : massShellControlBump 0 = 1 :=
      massShellControlBump.one_of_mem_closedBall (by
        simp [massShellControlBump, Metric.mem_closedBall])
    simpa [g, hb] using hf 0
  · intro p hp
    have hb : massShellControlBump p = 0 := massShellControlBump.zero_of_le_dist (by
      simpa [massShellControlBump, dist_zero_right] using hp)
    simpa [g, hb] using hf p

/-- At positive mass, agreement with the identity on every real test packet
    forces equality with the identity on the whole one-particle space. -/
example (T : OneParticleSpace 1 (by norm_num) →L[ℂ] OneParticleSpace 1 (by norm_num))
    (h : ∀ f, T (massShellRestriction 1 (by norm_num) f) =
      massShellRestriction 1 (by norm_num) f) : T = ContinuousLinearMap.id ℂ _ :=
  massShellRestriction_ext 1 (by norm_num) h

assert_pure_kernel massShellRestriction_imaginary_packet_control

#print axioms massShellRestriction_dense_span
assert_pure_kernel massShellMeasure_isFiniteMeasureOnCompacts
assert_pure_kernel mem_span_massShellRestriction_of_compact_smooth
assert_pure_kernel massShellRestriction_dense_span
assert_pure_kernel massShellRestriction_ext

#check massShellCoordinates
#check exists_schwartz_massShell_extension
#check exists_real_massShellRestrictionFn_decomposition
assert_pure_kernel massShellCoordinates_embed
assert_pure_kernel exists_schwartz_massShell_extension
assert_pure_kernel exists_real_massShellRestrictionFn_decomposition

/-- Actual massive spatial translations cannot all act identically on the
one-particle space: the coefficient of a nonzero real-test restriction decays. -/
private theorem scalarOneParticle_spatial_nonidentity (m : ℝ) (hm : 0 < m) :
    ∃ t : ℝ, scalarOneParticlePoincare m hm (scalarCoordinateTranslation 1 t) ≠
      (LinearIsometry.id : OneParticleSpace m hm →ₗᵢ[ℂ] OneParticleSpace m hm) := by
  by_contra! hall
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  have hlim := massShellRestriction_spatialTranslation_weakMixing m hm 0 f f
  have hcoeff : (fun t : ℝ => inner ℂ (massShellRestriction m hm f)
      (massShellRestriction m hm (poincareActTestFn (scalarCoordinateTranslation 1 t) f))) =
      (fun _ : ℝ => inner ℂ (massShellRestriction m hm f) (massShellRestriction m hm f)) := by
    funext t
    have he := scalarOneParticlePoincare_restriction m hm (scalarCoordinateTranslation 1 t) f
    rw [hall t] at he
    change massShellRestriction m hm f =
      massShellRestriction m hm (poincareActTestFn (scalarCoordinateTranslation 1 t) f) at he
    exact congrArg (fun z => inner ℂ (massShellRestriction m hm f) z) he.symm
  change Filter.Tendsto (fun t : ℝ => inner ℂ (massShellRestriction m hm f)
    (massShellRestriction m hm (poincareActTestFn (scalarCoordinateTranslation 1 t) f)))
    Filter.atTop (nhds 0) at hlim
  rw [hcoeff] at hlim
  have hzero : inner ℂ (massShellRestriction m hm f) (massShellRestriction m hm f) = 0 :=
    tendsto_nhds_unique tendsto_const_nhds hlim
  exact hf (inner_self_eq_zero.mp hzero)

example : ∃ t : ℝ,
    scalarOneParticlePoincare 1 zero_lt_one (scalarCoordinateTranslation 1 t) ≠
      (LinearIsometry.id : OneParticleSpace 1 zero_lt_one →ₗᵢ[ℂ]
        OneParticleSpace 1 zero_lt_one) :=
  scalarOneParticle_spatial_nonidentity 1 zero_lt_one

assert_pure_kernel scalarOneParticle_coordinateTranslation_phase
assert_pure_kernel scalarOneParticle_spatial_nonidentity
#check @scalarOneParticlePoincare_restriction
#check @scalarOneParticle_coordinateTranslation_phase
#check @scalarOneParticle_spatial_nonidentity

end PhysProof
-- ============================================================

