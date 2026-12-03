/- @dashboard
id: ope
label: Operator Product Expansion
phase: 5
difficulty: medium
blocks: ym_mass_gap
blockedBy:
desc: OPE with finite coefficients
ref: Wilson (1969)
url: https://en.wikipedia.org/wiki/Operator_product_expansion
links:
  - Jaffe & Witten 2000: Quantum Yang-Mills Theory (Clay Millennium Problem statement) | https://link.springer.com/chapter/10.1007/3-540-30434-7_6 | paper
  - Nachtergaele-Sims 2006: Lieb-Robinson Bounds and the Exponential Clustering Theorem | https://arxiv.org/abs/math-ph/0506030 | paper
  - Brandao-Horodecki 2012: Exponential Decay of Correlations Implies Area Law | https://arxiv.org/abs/1206.2947 | paper
  - Rehren 2004: QFT Lectures on AdS-CFT (Wightman framework section) | https://arxiv.org/abs/hep-th/0411086 | paper
  - Hollands & Wald 2008: Axiomatic quantum field theory in curved spacetime | https://arxiv.org/abs/0803.2003 | paper
  - Hollands-Wald 2008: The OPE for Perturbative Quantum Field Theory in Curved Spacetime | https://doi.org/10.1007/s00220-007-0230-6 | paper
  - Hollands-Kopper 2011: The operator product expansion converges in perturbative field theory | https://arxiv.org/abs/1105.3375 | paper
  - Holland-Hollands 2023: The Operator Product Expansion in Quantum Field Theory | https://arxiv.org/abs/2312.01096 | paper
  - Jaffe & Witten: Quantum Yang-Mills Theory (Clay Problem Description) | https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf | paper
  - Douglas: Report on the Status of the Yang-Mills Millennium Prize Problem | https://www.claymath.org/library/annual_report/douglas_quantum_yang_mills.pdf | paper
  - Hollands Wald 2005: Conservation of the stress tensor in perturbative interacting quantum field theory in curved spacetimes | https://arxiv.org/abs/gr-qc/0404074 | paper
  - Moretti 2003: Comments on the Stress-Energy Tensor Operator in Curved Spacetime | https://arxiv.org/abs/gr-qc/0109048 | paper
---
-/

/- PLAIN
Think of this file as the official rulebook a candidate "quantum field theory" must pass to count as mathematically legitimate: **seven boxes to tick** on one clipboard (a space of states, a unique empty-of-particles vacuum, the right symmetries, no negative energy, fields that stay neutral when far apart), written so a computer can check any proposed theory against them. The file mainly writes that **WightmanTheory** checklist itself and proves a few small bookkeeping facts on top — the green ticks — like "an empty product of fields just reads off the vacuum's size, which is 1." One earlier entry (the red cross) claimed something the rulebook does not actually guarantee, was caught with a counterexample, and was replaced by the honestly-correct version. No box is ever ticked by an actual constructed theory.
confidence: 70
breaks: The clipboard hides that ticking a box rigorously rests on deep operator-valued-distribution math (plus a hard-coded non-abelian Haar constant), and that no concrete theory is ever built to tick one.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="18" y="9" width="44" height="63" rx="3" stroke="var(--text2)" />
  <rect x="34" y="5" width="12" height="7" rx="2" stroke="var(--text2)" />
  <rect x="25" y="17" width="6" height="6" rx="1" stroke="var(--text2)" />
  <line x1="34" y1="20" x2="55" y2="20" stroke="var(--text2)" stroke-width="1.2" />
  <rect x="25" y="24.5" width="6" height="6" rx="1" stroke="var(--green)" />
  <polyline points="26,27.6 27.7,29.4 30,25.8" stroke="var(--green)" stroke-width="2" />
  <rect x="25" y="32" width="6" height="6" rx="1" stroke="var(--text2)" />
  <line x1="34" y1="35" x2="55" y2="35" stroke="var(--text2)" stroke-width="1.2" />
  <rect x="25" y="39.5" width="6" height="6" rx="1" stroke="var(--red)" />
  <line x1="26" y1="40.5" x2="30" y2="44.5" stroke="var(--red)" stroke-width="2" />
  <line x1="30" y1="40.5" x2="26" y2="44.5" stroke="var(--red)" stroke-width="2" />
  <rect x="25" y="47" width="6" height="6" rx="1" stroke="var(--text2)" />
  <line x1="34" y1="50" x2="55" y2="50" stroke="var(--text2)" stroke-width="1.2" />
  <rect x="25" y="54.5" width="6" height="6" rx="1" stroke="var(--green)" />
  <polyline points="26,57.6 27.7,59.4 30,55.8" stroke="var(--green)" stroke-width="2" />
  <rect x="25" y="62" width="6" height="6" rx="1" stroke="var(--text2)" />
</svg>
-/

/- @dashboard
id: short_distance
label: Short-Distance Agreement
phase: 5
difficulty: medium
blocks: ym_mass_gap
blockedBy:
desc: Match perturbative predictions
ref: Jaffe & Witten
url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
---
-/

/- @dashboard
id: local_op_assign
label: Local Operator Map
phase: 5
difficulty: hard
blocks: ym_mass_gap
blockedBy:
desc: Gauge-invariant polynomials to operators
ref: Jaffe & Witten
url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
---
-/

/- @dashboard
id: stress_tensor
label: Stress-Energy Tensor
phase: 5
difficulty: medium
blocks: ym_mass_gap
blockedBy:
desc: Conserved T_uv
ref: Jaffe & Witten
url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
---
-/

/- @dashboard
id: clustering
label: Clustering Property
phase: 5
difficulty: medium
blocks: ym_mass_gap
blockedBy:
desc: Correlation decay from mass gap
ref: Jaffe & Witten
url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
---
-/

/- @dashboard
id: wightman
label: Wightman Axioms
phase: 3
difficulty: very-hard
blocks: free_field, mass_gap_def, os_recon, ym_mass_gap
blockedBy: ovd, poincare
milestone: true
desc: The 7 Wightman axioms defining a rigorous quantum field theory on Minkowski spacetime
relevance: THE axioms. A solution to the Yang-Mills mass gap problem IS a Wightman theory satisfying specific properties. Every other module exists to make these axioms expressible and to construct theories satisfying them.
diffRationale: Requires: Poincaré group with unitary representations, operator-valued tempered distributions, spectral condition for energy-momentum, locality/microcausality. Each axiom requires substantial infrastructure. Very hard — no complete formalization exists in any proof assistant.
integrity: 80
findings: 2
contagion: 0
auditDate: 2026-03-18
ref: Streater & Wightman, PCT, Spin and Statistics, and All That
url: https://en.wikipedia.org/wiki/Wightman_axioms
links:
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Wightman axioms (nLab) | https://ncatlab.org/nlab/show/Wightman+axioms | wiki
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Haag, Local Quantum Physics | https://doi.org/10.1007/978-3-642-61458-3 | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Jaffe & Witten, Clay Millennium Problem | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Bogolubov et al., General Principles of QFT | https://doi.org/10.1007/978-94-009-0491-0 | paper
  - SchwartzMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Distribution/SchwartzSpace.html | mathlib
  - InnerProductSpace (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
---
# Wightman Axioms

## Research by Gemini

**What it is:** The first major attempt to put continuum QFT on a mathematically rigorous footing in Minkowski spacetime. The fields are defined strictly as **Operator-Valued Distributions** (OVDs) acting on a Hilbert space, rather than simple functions. It dictates rules like relativistic covariance, microcausality (fields commute at spacelike separations), and the spectrum condition (energy $\ge 0$).

**Role in PhysProof:** Standard physics textbooks play fast and loose with infinities. Wightman axioms are required to formalize what a Yang-Mills field *is* in Lean without causing logical contradictions.

The Wightman axioms are the rigorous mathematical foundation for relativistic
quantum field theory. Formulated by Arthur Wightman in the 1950s, they specify
exactly what it means to have a mathematically well-defined QFT on Minkowski
spacetime. The Clay Millennium Prize problem on Yang-Mills existence and mass
gap asks for a non-trivial Wightman theory with gauge group SU(3) and a
spectral gap above the vacuum.

Historically, physicists worked with perturbative expansions (Feynman diagrams)
that, while spectacularly successful for QED, lack rigorous mathematical
foundations. The Wightman axioms provide the target: any rigorous construction
of a QFT must produce a structure satisfying these axioms.

## The 7 Wightman axioms

**W0 -- Hilbert space:** There is a separable complex Hilbert space H.
**W1 -- Vacuum:** There is a unique unit vector Omega in H invariant under Poincare.
**W2 -- Poincare covariance:** Strongly-continuous unitary representation on H.
**W3 -- Spectral condition:** Energy-momentum spectrum in the forward light cone.
**W4 -- Field operators:** Operator-valued tempered distributions phi(f).
**W5 -- Regularity:** Fields defined on a common dense invariant domain D in H.
**W6 -- Covariance:** Fields transform under Poincare by spin representation.
**W7 -- Locality (microcausality):** Spacelike-separated fields commute (bosons) or anticommute (fermions).

## Main definitions

- `WightmanTheory`          : a structure packaging all 7 axioms + vacuum uniqueness
- `hasMassGap`              : the Hamiltonian has a gap Delta > 0 above the vacuum
- `isNontrivial`            : the theory is not just the Fock vacuum
- `isNonGaussian`           : the theory is not a free field (W_4^c /= 0)
- `hasClassicalLimit`       : the theory arises from a classical action (with EL operator)
- `schwingerDysonCondition` : EL operator connects quantum 2-point to classical field eqs
- `smearedWightmanFunction` : the smeared n-point function (fully defined)
- `applyFieldOps`           : iterate field operators on a domain vector
- `fourthHaarMoment_SUN`    : the constant 2, recorded as the literature value of <|tr U|^4>_Haar
  for SU(N), N >= 2 (no Haar integral is formalized)

## Sorry status

The `WightmanTheory` structure itself is sorry-free (it is a structure, not a proof).
No pointwise `wightmanFunction` is defined: the sorry'd def was removed in session 194.
The n-point function exists here only in smeared form (`smearedWightmanFunction`);
no distributional kernel W_n on S(R^{4n}) is constructed (building one from the multilinear
smeared form needs the Schwartz kernel theorem, not formalized here).
The `schwingerDysonCondition` is a genuine Prop since s799: the smeared field
equation W₂(D f, g) = -i ∫ f·g with the D-applied test function pinned pointwise
(the pre-s799 form was universally true via a junk witness — 2026-08-06 audit P0 §1).
The `hasClassicalLimit` 4th conjunct references `schwingerDysonCondition`.
The `isNonGaussian_implies_isNontrivial` statement was FALSE (counterexample: 1D Hilbert space with
scalar field) and was removed in session 193; the correct version is
`isNonGaussian_implies_field_nonzero` (proved).
The remaining constructions (`hasMassGap`, `isNontrivial`, `isNonGaussian`,
`smearedWightmanFunction`, `applyFieldOps`, `fourthHaarMoment_*`) are fully defined.
-/

/- @dashboard
id: mass_gap_def
label: Mass Gap Definition
phase: 3
difficulty: medium
blocks: ym_mass_gap
blockedBy: spectral_thm, wightman
desc: Δ > 0 such that spectrum(H) = {0} ∪ [Δ,∞) — the precise spectral condition for a mass gap
relevance: This IS the target: define what it means for a QFT to have a mass gap. The definition requires the Hamiltonian (from Wightman axioms) and the spectral theorem (to define the spectrum).
diffRationale: The definition itself is simple once the spectral theorem and Wightman axioms exist. The difficulty is in the prerequisites, not in this definition.
integrity: 100
findings: 0
contagion: 10
auditDate: 2026-03-17
ref: Jaffe & Witten, Clay Millennium Problem Statement
url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
links:
  - Mass gap (Wikipedia) | https://en.wikipedia.org/wiki/Mass_gap | wiki
  - Yang-Mills existence and mass gap (Wikipedia) | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap | wiki
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Streater & Wightman, PCT, Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Spectrum (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/NormedSpace/Spectrum.html | mathlib
  - ContinuousLinearMap (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/Basic.html | mathlib
-/

/- REFERENCES
TEXTBOOK: Streater & Wightman, PCT, Spin and Statistics, and All That
  url: https://doi.org/10.1515/9781400884230
  doi: 10.1515/9781400884230
  cited_by: 89
  "Definitive reference for axiomatic QFT and the Wightman framework"

PAPER: Wightman, Quantum Field Theory in Terms of Vacuum Expectation Values, Phys. Rev. 101 (1956)
  url: https://doi.org/10.1103/PhysRev.101.860
  doi: 10.1103/physrev.101.860
  cited_by: 378
  "Original formulation of the axiomatic approach to QFT"

TEXTBOOK: Bogolubov, Logunov, Oksak & Todorov, General Principles of Quantum Field Theory
  url: https://doi.org/10.1007/978-94-009-0491-0
  doi: 10.1007/978-94-009-0491-0
  cited_by: 201
  "Encyclopedic treatment of axiomatic QFT including Wightman reconstruction"

EXPERIMENT: Lamb & Retherford, Fine Structure of the Hydrogen Atom by a Microwave Method, Phys. Rev. 72 (1947)
  url: https://doi.org/10.1103/PhysRev.72.241
  doi: 10.1103/physrev.72.241
  cited_by: 1003
  "Lamb shift measurement confirming QED predictions -- motivating the axiomatic approach to QFT"

PAPER: Wilson (1969), "Non-Lagrangian Models of Current Algebra", Phys. Rev. 179, 1499
  url: https://doi.org/10.1103/PhysRev.179.1499
  doi: 10.1103/PhysRev.179.1499
  note: s797 scrub — enrichment had grafted a Biodiversity-Heritage-Library DOI and a Real-Johnson-Wilson-homotopy abstract onto the OPE citation

PAPER: Jaffe & Witten
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  doi: 10.1142/9789814350198_0018

PAPER: Streater & Wightman, PCT, Ch. 3
  url: https://doi.org/10.1515/9781400884230
  doi: 10.1515/9781400884230

PAPER: Streater & Wightman, PCT, Spin and Statistics, Ch. 3
  url: https://doi.org/10.1515/9781400884230
  doi: 10.1515/9781400884230

PAPER: [Streater & Wightman, PCT, Spin and Statistics, and All That; Haag, Local Quantum Physics](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  cited_by: 89

PAPER: Streater & Wightman, PCT, Ch. 3; Glimm & Jaffe Ch. 6
  url: https://doi.org/10.1515/9781400884230
  doi: 10.1515/9781400884230
-/

/- NARRATIVE
This file formalizes the Wightman axioms, the mathematical definition of what it means for a relativistic quantum field theory to be rigorous on Minkowski spacetime, whose satisfaction with a mass gap by quantum Yang-Mills theory on R^4, for every compact simple gauge group (SU(3) included), is what the Clay Millennium Prize demands. Following Streater and Wightman's "PCT, Spin and Statistics, and All That," the central structure WightmanTheory packages all seven axioms W0-W7 as fields: a separable Hilbert space, a unique Poincare-invariant normalized vacuum, a strongly continuous unitary representation of the cover PoincareCover = R^4 semidirect SL(2,C), the spectral condition placing the joint energy-momentum spectrum in forwardLightCone, field operators fieldMap α f on a dense invariant commonDomain (linear in the state, but as typed an arbitrary function of the test function f in SchwartzSpace4: additivity, temperedness and Hermiticity in f are not fields of WightmanTheory and live in TemperedWightmanEnhancement, TemperedWightman.lean), spin-representation covariance built on poincareActTestFn, and bosonic microcausality. It defines hasMassGap (delegating to HasMassGap), isNontrivial, isNonGaussian, schwingerDysonCondition, hasClassicalLimit, applyFieldOps, and smearedWightmanFunction. The empirical motivation traces to the Lamb shift (Lamb-Retherford 1947); the mass-gap target is the ~1.5 GeV lightest glueball from lattice QCD, with fourthHaarMoment_SUN recording the non-abelian C_4(N)=2 Weingarten literature value as a hard-coded constant (no Haar measure is formalized; the kurtosis theorem haarKurtosis_ne_gaussian is arithmetic over that constant). As to status: the file is entirely sorry-free and declares no axioms. The proved theorems include smearedWightmanFunction_nil, applyFieldOps_nil/cons, fourthHaarMoment_pos/ne_zero, haarKurtosis_ne_gaussian (value-level), and the corrected isNonGaussian_implies_field_nonzero, which replaced the originally false isNonGaussian_implies_isNontrivial (counterexample: scalar field on one-dimensional H). The earlier covariance default sorry and the dead wightmanFunction kernel were removed; assert_no_sorry and assert_pure_kernel guards at the end of the file lock in the result.
-/

import Mathlib.Analysis.CStarAlgebra.Module.Constructions
import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.LocallyConvex.AbsConvexOpen
import Mathlib.Tactic.Continuity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import PhysProof.Foundations.Convention
import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Physics.QFT.Axioms.PoincareGroup
import PhysProof.Analysis.Distribution.OperatorValuedDistribution
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Linter
import PhysProof.Util.AssertPureKernel
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

namespace PhysProof

/-! ### Prerequisites: Minkowski space, Poincare group -/
-- Canonical definitions of MinkowskiSpace, RestrictedLorentzGroup,
-- PoincareGroup, PoincareCover, and SL2C are in PoincareGroup.lean.
-- All have Group instances with correct semidirect product law.

/-! ### Operator-valued distributions -/

/-- The Schwartz space S(R^4) of rapidly-decreasing smooth functions.
    SchwartzMap takes (domain, codomain) both with NormedAddCommGroup + NormedSpace R. -/
abbrev SchwartzSpace4 : Type :=
  SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℝ

/-! ### Forward light cone and Poincare action on test functions -/

/-- The closed forward light cone in momentum space:
    V⁺ = {p ∈ ℝ⁴ : p₀ ≥ 0, p₀² - p₁² - p₂² - p₃² ≥ 0}.

In the (-,+,+,+) convention used in PhysProof, the Lorentzian inner
product `lorentzInner p p = -p₀² + p₁² + p₂² + p₃²` is ≤ 0 for
timelike and lightlike vectors. So the forward light cone is
{p : p₀ ≥ 0 ∧ lorentzInner p p ≤ 0}.

The Wightman axiom W3 (spectral condition) requires the joint spectrum
of the energy-momentum operators to lie in V⁺. This ensures:
- Positive energy (p₀ ≥ 0): stability of the vacuum
- Causal propagation (p² ≥ 0): no tachyons

Reference: Streater & Wightman, *PCT, Spin and Statistics, and All That*,
Ch. 3; Reed & Simon Vol. II, §X.7. -/
def forwardLightCone : Set (Fin 4 → ℝ) :=
  { p | 0 ≤ p 0 ∧ lorentzInner p p ≤ 0 }

#check forwardLightCone

/-- The Poincare group acts on Schwartz test functions by
    (g · f)(x) = f(Λ⁻¹(x - a))
where g = (a, A) ∈ PoincareCover and Λ = sl2c_to_lorentz A.

This transforms the test function by the inverse Poincare transformation,
which is the correct physical convention: smearing φ(f) against f and
then transforming the field is equivalent to smearing against the
inversely-transformed test function.

The map preserves the Schwartz class because:
1. Affine maps (x ↦ Λ⁻¹(x - a)) are smooth diffeomorphisms of ℝ⁴
2. Schwartz decay bounds transform covariantly under linear isomorphisms
3. All derivatives of f ∘ (affine map) satisfy Schwartz estimates

Reference: Streater & Wightman, *PCT*, Ch. 3 -/
noncomputable def poincareActTestFn (g : PoincareCover) (f : SchwartzSpace4) :
    SchwartzSpace4 :=
  let a : MinkowskiSpace := g.1
  let A : SL2C := g.2
  let Λ_inv : RestrictedLorentzGroup := (sl2c_to_lorentz A)⁻¹
  -- The affine map x ↦ Λ⁻¹(x - a) in ℝ⁴ coordinates
  let affineMap : (Fin 4 → ℝ) → (Fin 4 → ℝ) :=
    fun x => Λ_inv.val.mulVec (x - a)
  -- Lift to EuclideanSpace: compose with WithLp equivalences
  let eucAffine : EuclideanSpace ℝ (Fin 4) → EuclideanSpace ℝ (Fin 4) :=
    fun x => (WithLp.equiv 2 (Fin 4 → ℝ)).symm
      (affineMap ((WithLp.equiv 2 (Fin 4 → ℝ)) x))
  { toFun := f.toFun ∘ eucAffine
    smooth' := by
      -- The affine Poincaré map eucAffine = e.symm ∘ (M · (· - a)) ∘ e
      -- is smooth: it's a composition of a CLE, an affine map (linear + const), and a CLE.
      -- f.toFun is smooth (Schwartz), so the composition is smooth.
      set e := PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 4 => ℝ)
      have haff : ContDiff ℝ (⊤ : ℕ∞) affineMap :=
        (ContinuousLinearMap.contDiff (LinearMap.toContinuousLinearMap
          Λ_inv.val.mulVecLin)).comp (contDiff_id.sub contDiff_const)
      exact f.smooth'.comp (e.symm.contDiff.comp (haff.comp e.contDiff))
    decay' := by
      -- Strategy: build a SchwartzMap via Mathlib's compCLM (which handles the
      -- Schwartz decay bound internally), then extract its decay' field.
      -- compCLM needs: (1) eucAffine.HasTemperateGrowth, (2) an upper bound
      -- ‖x‖ ≤ C * (1 + ‖eucAffine x‖)^k (proved using the inverse Lorentz map).
      open Matrix in
      set e := PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 4 => ℝ)
      -- (1) HasTemperateGrowth: eucAffine = e.symm ∘ affineMap ∘ e
      -- where affineMap = mulVecLin - const, all temperate growth.
      have haff : affineMap.HasTemperateGrowth := by
        show (fun x => Λ_inv.val.mulVec (x - a)).HasTemperateGrowth
        have heq : (fun x : Fin 4 → ℝ => Λ_inv.val.mulVec (x - a)) =
                   (fun x => Λ_inv.val.mulVecLin x - Λ_inv.val.mulVec a) := by
          ext x; simp [mulVec_sub]
        rw [heq]
        exact ((LinearMap.toContinuousLinearMap Λ_inv.val.mulVecLin).hasTemperateGrowth).sub
          (Function.HasTemperateGrowth.const _)
      have htg : eucAffine.HasTemperateGrowth :=
        e.symm.hasTemperateGrowth.comp (haff.comp e.hasTemperateGrowth)
      -- (2) Upper bound: ‖x‖ ≤ C * (1 + ‖eucAffine x‖)
      -- Uses the inverse Lorentz map: (Λ_inv⁻¹).val * Λ_inv.val = 1
      -- so x can be recovered from eucAffine x via norm estimates.
      suffices hub : ∃ (k : ℕ) (C : ℝ), ∀ x, ‖x‖ ≤ C * (1 + ‖eucAffine x‖) ^ k by
        let g : SchwartzSpace4 := SchwartzMap.compCLM ℝ htg hub f
        have hg : (g : EuclideanSpace ℝ (Fin 4) → ℝ) = f.toFun ∘ eucAffine :=
          SchwartzMap.compCLM_apply ℝ htg hub f
        intro k n
        obtain ⟨C, hC⟩ := g.decay' k n
        exact ⟨C, fun x => by
          rw [show f.toFun ∘ eucAffine = (g : _) from hg.symm]; exact hC x⟩
      -- Prove: ‖x‖ ≤ C * (1 + ‖eucAffine x‖) using operator norm chain
      set Minv_clm := LinearMap.toContinuousLinearMap (Λ_inv⁻¹).val.mulVecLin
      set Ma := Λ_inv.val.mulVec a
      have hinv : ∀ v : Fin 4 → ℝ, (Λ_inv⁻¹).val.mulVec (Λ_inv.val.mulVec v) = v := by
        intro v; rw [mulVec_mulVec, RestrictedLorentzGroup.inv_val]
        rw [nonsing_inv_mul _ (by rw [Λ_inv.prop.2.1]; exact isUnit_one), one_mulVec]
      have hMz : ∀ z : Fin 4 → ℝ, Λ_inv.val *ᵥ z = affineMap z + Ma := by
        intro z; simp only [affineMap, Ma, mulVec_sub]; abel
      have heu : ∀ x, e (eucAffine x) = affineMap (e x) := fun x => e.apply_symm_apply _
      refine ⟨1, ‖e.symm.toContinuousLinearMap‖ * ‖Minv_clm‖ * ‖e.toContinuousLinearMap‖ +
                 ‖e.symm.toContinuousLinearMap‖ * ‖Minv_clm‖ * ‖Ma‖ + 1, fun x => ?_⟩
      rw [pow_one]
      calc ‖x‖
          = ‖e.symm (e x)‖ := by rw [e.symm_apply_apply]
        _ ≤ ‖e.symm.toContinuousLinearMap‖ * ‖e x‖ :=
            e.symm.toContinuousLinearMap.le_opNorm _
        _ = ‖e.symm.toContinuousLinearMap‖ *
            ‖(Λ_inv⁻¹).val.mulVec (Λ_inv.val.mulVec (e x))‖ := by rw [hinv]
        _ ≤ ‖e.symm.toContinuousLinearMap‖ *
            (‖Minv_clm‖ * ‖Λ_inv.val.mulVec (e x)‖) := by
            gcongr; exact Minv_clm.le_opNorm _
        _ = ‖e.symm.toContinuousLinearMap‖ *
            (‖Minv_clm‖ * ‖affineMap (e x) + Ma‖) := by rw [hMz]
        _ ≤ ‖e.symm.toContinuousLinearMap‖ *
            (‖Minv_clm‖ * (‖affineMap (e x)‖ + ‖Ma‖)) := by
            gcongr; exact norm_add_le _ _
        _ = ‖e.symm.toContinuousLinearMap‖ *
            (‖Minv_clm‖ * (‖e (eucAffine x)‖ + ‖Ma‖)) := by rw [heu]
        _ ≤ ‖e.symm.toContinuousLinearMap‖ *
            (‖Minv_clm‖ * (‖e.toContinuousLinearMap‖ * ‖eucAffine x‖ + ‖Ma‖)) := by
            gcongr; exact e.toContinuousLinearMap.le_opNorm _
        _ = ‖e.symm.toContinuousLinearMap‖ * ‖Minv_clm‖ * ‖e.toContinuousLinearMap‖ *
              ‖eucAffine x‖ +
            ‖e.symm.toContinuousLinearMap‖ * ‖Minv_clm‖ * ‖Ma‖ := by ring
        _ ≤ (‖e.symm.toContinuousLinearMap‖ * ‖Minv_clm‖ * ‖e.toContinuousLinearMap‖ +
             ‖e.symm.toContinuousLinearMap‖ * ‖Minv_clm‖ * ‖Ma‖ + 1) *
            (1 + ‖eucAffine x‖) := by
            nlinarith [norm_nonneg (eucAffine x),
                       mul_nonneg (mul_nonneg (norm_nonneg e.symm.toContinuousLinearMap)
                         (norm_nonneg Minv_clm)) (norm_nonneg e.toContinuousLinearMap),
                       mul_nonneg (mul_nonneg (norm_nonneg e.symm.toContinuousLinearMap)
                         (norm_nonneg Minv_clm)) (norm_nonneg Ma)]
  }

#check poincareActTestFn

/-! ### The Wightman Theory structure -/

/-- A Wightman quantum field theory with a fixed Hilbert space H.

    `FieldIndex` is the type indexing field components (e.g., `Unit` for a
    single real scalar field, `Fin n` for n-component fields, or a custom
    type encoding spin and internal indices).

    The Wightman axioms (Streater & Wightman, 1964) are the standard set of
    axioms for a relativistic quantum field theory in Minkowski spacetime.
    They specify:
    - A separable Hilbert space of states (W0)
    - A unique Poincare-invariant vacuum state (W1)
    - A strongly continuous unitary representation of the Poincare group (W2)
    - The spectral condition: energy-momentum in the forward light cone (W3)
    - Field operators φ_α(f) on the common domain (W4, weak form: see
      the `fieldMap` docstring for what is and is not asserted)
    - A common dense invariant domain for all field operators (W5)
    - Covariance of fields under Poincare transformations (W6)
    - Locality / microcausality (W7)

    **Conventions:**
    - Inner product is linear in the second argument (Mathlib convention).
    - Metric signature is (-,+,+,+) (see `Convention.lean`).
    - The Poincare group is represented via its universal cover
      PoincareCover = ℝ⁴ ⋊ SL(2,ℂ) to accommodate half-integer spin.

    **References:**
    - Streater & Wightman, *PCT, Spin and Statistics, and All That*, Ch. 3
    - Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. II
    - Haag, *Local Quantum Physics*, Ch. III -/
structure WightmanTheory (FieldIndex : Type*) [Fintype FieldIndex] [DecidableEq FieldIndex]
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- **W0 (Hilbert space):** The state space H is a separable complex
      Hilbert space. Separability ensures a countable orthonormal basis,
      which is needed for the reconstruction theorem and particle
      interpretation. -/
  separable : TopologicalSpace.SeparableSpace H
  /-- **W5 (Regularity):** The common dense invariant domain D ⊂ H.
      All field operators φ_α(f) map D into itself, so products
      φ_{α₁}(f₁) ··· φ_{αₙ}(fₙ) are well-defined on D. The vacuum
      lies in D. This is essential for defining Wightman functions. -/
  commonDomain : Submodule ℂ H
  /-- D is dense in H -- required so that matrix elements ⟨ψ, φ(f)χ⟩
      for ψ, χ ∈ D determine the field operators uniquely. -/
  domain_dense : Dense (commonDomain : Set H)
  /-- **W1 (Vacuum):** The vacuum vector Ω ∈ H, the state of "no particles."
      In the GNS construction, Ω is the cyclic vector. In the path integral
      picture, vacuum expectation values ⟨Ω, φ(f₁)···φ(fₙ)Ω⟩ encode all
      physical information of the theory. -/
  vacuum : H
  /-- The vacuum vector lies in the common domain D. -/
  vacuum_in_domain : vacuum ∈ commonDomain
  /-- The vacuum is normalized: ||Omega|| = 1. -/
  vacuum_norm : ‖vacuum‖ = 1
  /-- **W2 (Poincare covariance):** A strongly continuous unitary
      representation U : PoincareCover -> U(H) of the universal cover
      of the Poincare group on H. Uses PoincareCover = R^4 x| SL(2,C)
      to accommodate half-integer spin fields. -/
  poincareRep : PoincareCover → (H →L[ℂ] H)
  /-- **W2 (Group homomorphism):** The Poincare representation is a group
      homomorphism: U(g₁ * g₂) = U(g₁) ∘ U(g₂) for all g₁, g₂ in PoincareCover.

      This is essential for the representation to be a genuine group action.
      Combined with unitarity, it ensures U(g⁻¹) = U(g)*, so each U(g) is
      a bijection (surjective unitary). Without this property, we cannot
      construct the *-automorphism α_g(A) = U(g) A U(g)⁻¹ needed for the
      Haag-Kastler axioms, since U(g)⁻¹ = U(g⁻¹) requires multiplicativity.

      **Reference:** Streater & Wightman, PCT, Ch. 3, Axiom W2;
      Haag, Local Quantum Physics, Ch. III.2 -/
  poincareRep_mul : ∀ (g₁ g₂ : PoincareCover),
    poincareRep (g₁ * g₂) = poincareRep g₁ * poincareRep g₂
  /-- **W2 (Identity):** The identity element of PoincareCover maps to the
      identity operator: U(1) = id.

      This follows from the group homomorphism property and unitarity
      (U(1) = U(g * g⁻¹) = U(g) U(g⁻¹), and U(g) is invertible), but
      we include it explicitly for convenience and to avoid requiring
      an explicit surjectivity argument.

      **Reference:** Streater & Wightman, PCT, Ch. 3 -/
  poincareRep_one : poincareRep 1 = 1
  /-- **W2 (Unitarity):** The Poincare representation preserves inner
      products: <U(g)x, U(g)y> = <x, y> for all g and all x, y in H.
      This is the defining property of a unitary representation.

      **Reference:** Streater & Wightman, PCT, Ch. 3, Axiom W2 -/
  poincareRep_unitary : ∀ (g : PoincareCover) (x y : H),
    @inner ℂ H _ (poincareRep g x) (poincareRep g y) = @inner ℂ H _ x y
  /-- **W1 (continued):** The vacuum is Poincare-invariant:
      U(a,Lambda)Omega = Omega for all Poincare transformations (a,Lambda). -/
  vacuum_invariant : ∀ g : PoincareCover, poincareRep g vacuum = vacuum
  /-- **W1 (Uniqueness of vacuum):** The vacuum is the unique (up to phase)
      Poincare-invariant vector. That is, if U(g)psi = psi for all g, then
      psi = c*Omega for some c in C.

      This is physically essential: it means the vacuum is a pure state,
      not a mixture. Without uniqueness, the theory could decompose into
      superselection sectors with distinct vacua (which is fine for
      symmetry breaking, but the Wightman axioms describe a single sector).

      **Reference:** Streater & Wightman, Thm 3-5; Haag, Thm III.3.2 -/
  vacuum_unique : ∀ (ψ : H), (∀ g : PoincareCover, poincareRep g ψ = ψ) →
    ∃ (c : ℂ), ψ = c • vacuum
  /-- **W3 (Spectral condition):** Energy-momentum operators P_mu, the
      infinitesimal generators of the translation subgroup U(a,1) = e^{iP.a}.
      These are necessarily unbounded self-adjoint operators.

      P_0 is the Hamiltonian (energy), P_1,P_2,P_3 are the 3-momentum
      operators. The mass operator is M^2 = P_0^2 - P_1^2 - P_2^2 - P_3^2. -/
  energyMomentumOp : Fin 4 → UnboundedOperator H
  /-- All 4 energy-momentum operators P_mu are self-adjoint. This is
      physically required since they are observables (energy and momentum).
      The Hamiltonian P_0 is self-adjoint (Stone's theorem), and the
      spatial momentum operators P_1, P_2, P_3 are self-adjoint as
      generators of spatial translations.

      **Reference:** Reed & Simon Vol. II, Thm X.41 -/
  momentum_selfAdjoint : ∀ (μ : Fin 4), (energyMomentumOp μ).IsSelfAdjoint
  /-- **W2/W3 (Translations are generated by the energy-momentum
      operators — the Stone tie):** for each direction μ, the
      one-parameter translation subgroup t ↦ U(t·e_μ, 1) of the Poincare
      representation is a strongly continuous unitary group whose Stone
      generator is exactly P_μ = `energyMomentumOp μ`. This is the
      equation U(a, 1) = e^{i a·P} of Streater & Wightman Ch. 3, stated
      component-wise and convention-free (P_μ is *defined* as the
      generator of translations in direction μ, so no metric-signature
      choice enters).

      **Provenance (s799, 2026-08-06 audit P0 §3).** Until s799 this
      sentence lived ONLY in the docstring of `energyMomentumOp`
      ("the infinitesimal generators of the translation subgroup") — no
      field asserted it, so `poincareRep` and `energyMomentumOp` were
      independent data with no tie (the s796 falsifier finding: the
      one-link gap). The field also carries the strong continuity of the
      translation subgroup, which the W2 docstring claimed but no field
      stated.

      **Vocabulary / dischargeability.** Stated over
      `StronglyContUnitaryGroup` and two-sided `IsExtensionOf` — exactly
      the shape the discharged Stone layer produces
      (`stones_theorem_forward_borel_unconditional`,
      `spectralGenerator_extends_borel_unconditional` /
      `spectralGenerator_restriction_borel_unconditional`, s797/s798, Borel
      grade since s904 — the measurable-grade originals deleted s905 —
      `StonesTheorem.lean`): a construction site that realizes its
      translation subgroup as the spectral unitary group of a
      represented spectral measure of P_μ discharges this field from
      that layer with no new wall. The existential is pinned: the first
      conjunct fixes `G.U t` for every `t`, hence `G` up to proof
      irrelevance, hence `G.generator`. The tie to the SPECTRAL data of
      P₀ then composes through `spectralMeasureH.represents`
      (`RepresentsBW`, unique at the Borel grade by
      `spectralMeasureB_subsingleton`).

      **Reference:** Streater & Wightman, PCT, Ch. 3 (U(a) = e^{iaP});
      Reed & Simon Vol. I, Thm VIII.8 (Stone). -/
  translations_generated : ∀ (μ : Fin 4),
    ∃ (G : StronglyContUnitaryGroup H),
      (∀ t : ℝ, (G.U t).toClm =
        poincareRep ((Pi.single μ t : MinkowskiSpace), 1)) ∧
      G.generator.IsExtensionOf (energyMomentumOp μ) ∧
      (energyMomentumOp μ).IsExtensionOf G.generator
  /-- The spectral measure E of the Hamiltonian P_0, obtained from the
      spectral theorem for self-adjoint operators.

      Since s771 (approved prop-2026-07-27-001) this claim is ENFORCED by
      the type: the structure carries a `represents` field tying its PVM
      to `energyMomentumOp 0`, so any construction or axiom supplying this
      field asserts the tie — the s739 audit's finding that "obtained from
      the spectral theorem" was a claim the type did not make is repaired.

      **s797 (2026-08-06 audit P0): migrated from the all-sets grade to
      `SpectralMeasureB` (Borel grade).** The all-sets `SpectralMeasure`
      demanded a PVM that is CH-unsatisfiable at continuous spectrum
      (s733, Banach–Kuratowski 1929) — the field made `WightmanTheory`
      itself uninstantiable-under-CH at the physical Yang–Mills
      Hamiltonian. At this grade the demanded object provably EXISTS and
      is unique for every self-adjoint operator (`spectral_theoremB`,
      s781), and "obtained from the spectral theorem" is finally a
      sentence the type system can cash. -/
  spectralMeasureH : SpectralMeasureB (energyMomentumOp 0) (momentum_selfAdjoint 0)
  /-- The joint spectral measure of the 4-momentum operators, obtained
      from the multi-dimensional spectral theorem for commuting
      self-adjoint operators.

      Since s771 the structure carries a per-component `represents` tie
      through the marginals, so the spectral condition below genuinely
      constrains the joint spectrum of the 4-momentum, not merely a
      carried PVM.

      **s797 (2026-08-06 audit P0): migrated to `JointSpectralMeasureB`
      (Borel grade)** — same repair as `spectralMeasureH`: the all-sets
      4-component grade is CH-unsatisfiable at continuous spectrum (s733,
      Banach–Kuratowski), and the per-component tie is now `RepresentsBW`,
      the grade `spectral_theoremB` proves for single operators.

      **Reference:** Reed & Simon Vol. I, Thm VIII.6 -/
  jointSpectralMeasure : JointSpectralMeasureB energyMomentumOp momentum_selfAdjoint
  /-- **W3 (Spectral condition):** The joint spectral measure of the
      4-momentum operators vanishes outside the closed forward light cone
      V+ = {p in R^4 : p_0 >= 0, p_0^2 - |p|^2 >= 0}.

      This is the full spectral condition: the joint spectrum of
      (P_0, P_1, P_2, P_3) lies in V+. This ensures both positive
      energy (p_0 >= 0) and the absence of tachyons (p^2 >= 0).

      **s797:** quantified over MEASURABLE subsets of the cone complement
      — the only sets a Borel-grade PVM answers for, and all the classical
      axiom (loc. cit.) ever asserted.

      **Reference:** Streater & Wightman, PCT, Ch. 3, Axiom W3 -/
  spectralCondition :
    ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      jointSpectralMeasure.pvm.proj S hS = OrthogonalProjection.zero
  /-- **W4 (Field operators), weak form.** For each field component alpha and
      test function f in S(R^4), phi_alpha(f) is a linear operator on the common
      domain D.

      **What this field does NOT assert.** The type is linear in the STATE only;
      as a function of the test function f it is arbitrary. `WightmanTheory`
      has no field for additivity or real homogeneity in f, for continuity in
      the Schwartz topology (temperedness), or for Hermiticity
      ⟪phi_alpha(f) x, y⟫ = ⟪x, phi_alpha*(f) y⟫. Streater–Wightman's W4
      ("operator-valued tempered distributions") is therefore NOT encoded here,
      and any statement over a bare `WightmanTheory` (including the conclusion
      of `constructive_yang_mills_existence_axiom`) asserts the weaker
      structure. `squaredMeanFieldWightmanTheory_fieldMap_not_additive`
      (TemperedWightman.lean) is the kernel-checked witness: a
      `WightmanTheory` whose field is not additive in f.

      Those clauses live in `TemperedWightmanEnhancement qft`
      (TemperedWightman.lean): a continuous matrix-element distribution,
      Schwartz-seminorm vector bounds, an adjoint index with Hermiticity, and
      the spin-representation laws; additivity and homogeneity in f are then
      theorems (`TemperedWightmanEnhancement.fieldMap_test_add`,
      `fieldMap_test_smul`). Use `qft` together with an enhancement wherever
      the full W4 content is meant. -/
  fieldMap : FieldIndex → SchwartzSpace4 → (commonDomain →ₗ[ℂ] commonDomain)
  /-- **W6 (Spin representation):** The finite-dimensional representation
      S : SL(2,C) -> GL(FieldIndex) that specifies how field components
      transform under Lorentz transformations.

      `spinRep A alpha beta` gives the matrix coefficient S(A)_{alpha,beta}.
      For a scalar field (FieldIndex = Unit), S = 1 (trivial representation).
      For a vector field (FieldIndex = Fin 4), S is the vector representation
      of SL(2,C). For a spinor field, S is the spinor representation.

      We use plain function `SL2C -> FieldIndex -> FieldIndex -> C` rather
      than a linear map to avoid requiring module instances on FieldIndex.

      **Reference:** Streater & Wightman, PCT, Ch. 3 -/
  spinRep : SL2C → FieldIndex → FieldIndex → ℂ
  /-- **W5 (Domain invariance under the Poincare representation):** the
      common domain D is invariant under U(g) for every g in
      PoincareCover. This is part of the standard W5 regularity axiom
      (Streater & Wightman Ch. 3: D is invariant under both the fields
      AND the representation) and is what makes the conjugation form of
      W6 stateable on domain vectors.

      **Provenance (s799, 2026-08-06 audit P0 §2):** added so that the
      W6 covariance field below can PIN its transformed vector to
      U(g)x instead of an unconstrained existential. -/
  poincareRep_domain : ∀ (g : PoincareCover) (x : commonDomain),
    poincareRep g (x : H) ∈ commonDomain
  /-- **W6 (Full Poincare covariance):** For every Poincare transformation
      g = (a, A) in PoincareCover, field index alpha, test function f, and
      domain vector x:

        U(g) phi_alpha(f) x = Sum_beta S(A)_{alpha,beta} * phi_beta(g . f) (U(g) x)

      where S is the spin representation and g . f = poincareActTestFn g f
      is the Poincare-transformed test function f(Lambda^{-1}(. - a)).

      This is the full Wightman W6 axiom encoding the conjugation form
      U(g) phi(f) U(g)^{-1} = S(Lambda) phi(f_{a,Lambda}), expressed
      applied to a vector rather than as an operator equation (since the
      field operators are unbounded and the domain requires care):
      applying the operator equation to U(g)x gives exactly
      U(g) phi(f) x = S phi(g.f) U(g)x.

      **Provenance (s799, 2026-08-06 audit P0 §2).** Until s799 the
      right-hand vector was `∃ x' : commonDomain, ...` with x' never
      related to x — two audits found independently that the field then
      constrains almost nothing (any x' whatsoever witnesses it, e.g.
      one manufactured from a different state entirely). The repaired
      field pins x' = U(g)x via `poincareRep_domain`, which is the
      classical statement.

      **Reference:** Streater & Wightman, PCT, Ch. 3, Axiom W6 -/
  covariance : ∀ (g : PoincareCover) (α : FieldIndex) (f : SchwartzSpace4)
    (x : commonDomain),
      poincareRep g ((fieldMap α f x : H)) =
      ∑ β : FieldIndex, (spinRep g.2 α β) •
        (fieldMap β (poincareActTestFn g f)
          ⟨poincareRep g (x : H), poincareRep_domain g x⟩ : H)
    -- NOTE: The pre-s799 form had `∃ (x' : commonDomain), ...` with x'
    --   unpinned; see the docstring. (Historical: this field once had
    --   `:= by sorry` as a default value, removed earlier — the
    --   per-instance covariance proofs remain independent obligations,
    --   tracked in `.sorry-db` against each instance.)
    -- REFERENCE: Streater & Wightman, PCT, Spin and Statistics, Ch. 3
  /-- **W7 (Locality / microcausality):** For bosonic fields, spacelike-separated
      field operators commute: [phi_alpha(f), phi_beta(g)] = 0 when supp(f) and
      supp(g) are spacelike separated.

      Spacelike separation means (x-y)^2_Minkowski > 0 for all x in supp(f),
      y in supp(g), where (x-y)^2 = -(x_0-y_0)^2 + (x_1-y_1)^2 + (x_2-y_2)^2
      + (x_3-y_3)^2 in our (-,+,+,+) convention (positive = spacelike).

      **Note on fermions:** For fermionic fields, the axiom should require
      anticommutation: {phi_alpha(f), phi_beta(g)} = 0. The current formulation
      states commutation only (bosonic locality). To support fermions, one
      would parametrize by a Z/2-grading on FieldIndex and require
      commutation for even-even and even-odd pairs, anticommutation for
      odd-odd pairs (graded locality). See Streater & Wightman, Ch. 4.

      **TODO:** Generalize to graded locality for fermionic fields. -/
  locality : ∀ (α β : FieldIndex) (f g : SchwartzSpace4),
    (∀ (x y : EuclideanSpace ℝ (Fin 4)),
      f.toFun x ≠ 0 → g.toFun y ≠ 0 →
      lorentzInner (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y)
                   (WithLp.equiv 2 (Fin 4 → ℝ) x - WithLp.equiv 2 (Fin 4 → ℝ) y) > 0) →
    ∀ (x : commonDomain),
      fieldMap α f (fieldMap β g x) = fieldMap β g (fieldMap α f x)

-- WightmanTheory structure type-check
#check @WightmanTheory

/-! ### Mass gap -/

/-- A Wightman theory has a mass gap Δ > 0 if the spectrum of the
    Hamiltonian P₀ has the form σ(P₀) = {0} ∪ [Δ, ∞) with Δ > 0.

    This uses the spectral measure (not eigenvalue exclusion), so it correctly
    accounts for continuous spectrum. The definition delegates to `HasMassGapB`
    (`BorelSpectralMeasure.lean`), which requires:
    1. Δ > 0
    2. The spectral measure vanishes on every measurable subset of (0, Δ)
       — no states with mass in this range
    3. The spectral measure is nonzero on [Δ, ∞) — excited states exist

    **s797 (2026-08-06 audit P0):** delegation retargeted from the legacy
    all-sets `HasMassGap` to the Borel-grade `HasMassGapB`. The legacy
    grade demanded an all-sets representing PVM, which cannot exist under
    CH at continuous spectrum (s733, Banach–Kuratowski 1929) — making the
    flagship Clay predicate CH-unsatisfiable at exactly the physical
    Yang–Mills Hamiltonian. At the Borel grade the spectral measure
    provably exists and is unique (`spectral_theoremB`, s781), and the gap
    is a property of the Hamiltonian alone
    (`hasMassGapB_witness_independent`).

    **Physical meaning:** The mass gap Δ is the energy of the lightest
    particle in the theory. For QCD (SU(3) Yang-Mills), this is the mass
    of the lightest glueball, predicted to be ~1.5 GeV by lattice simulations.

    **Reference:** Jaffe & Witten, Clay Millennium Problem Statement -/
def WightmanTheory.hasMassGap {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (Delta : ℝ) : Prop :=
  HasMassGapB (qft.energyMomentumOp 0) (qft.momentum_selfAdjoint 0)
    qft.spectralMeasureH Delta

-- Mass gap definition check
#check @WightmanTheory.hasMassGap

/-! ### Nontriviality -/

/-- A Wightman theory is nontrivial if there exists a field component α
    and test function f such that φ_α(f)Ω is not proportional to Ω.

    Equivalently, the fields do not all annihilate the vacuum (up to scalar).
    Without this condition, the trivial theory (φ = 0, H = ℂ·Ω) would
    vacuously satisfy all Wightman axioms. The Clay Millennium Problem
    explicitly requires nontriviality.

    **Note:** In a free field theory with mass m > 0, the single-particle
    state φ(f)Ω for f with support in momentum space near the mass shell
    is orthogonal to Ω, so nontriviality is immediate. -/
def WightmanTheory.isNontrivial {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    Prop :=
  ∃ (alpha : FI) (f : SchwartzSpace4),
    let vacD := ⟨qft.vacuum, qft.vacuum_in_domain⟩
    ¬ ∃ (c : ℂ), qft.fieldMap alpha f vacD =
      ⟨c • qft.vacuum, qft.commonDomain.smul_mem c qft.vacuum_in_domain⟩

/-! ### Classical limit -/

/-- **`D` is the Euler-Lagrange operator of the classical action `S`**
    (session 904, `prop-2026-09-09-001` option (D)) — the variational tie
    that the Clay axiom `constructive_yang_mills_existence_axiom` takes as a
    HYPOTHESIS, so that an action with no Euler-Lagrange operator simply
    fails to trigger the axiom rather than falsifying it.

    Two clauses, both consumed by `schwingerDysonCondition`:

    1. **Variational derivative.** Along every Schwartz direction `h`, at
       every Schwartz configuration `φ`, `t ↦ S(φ + t·h)` is differentiable
       at `t = 0` with derivative `∫ (D φ)(x) · h(x) dx` — i.e. `D φ` IS
       `δS/δφ` tested against `h`. Configurations are restricted to the
       Schwartz class: the action's domain type `MinkowskiSpace → ℝ`
       admits non-measurable configurations on which Mathlib's Bochner
       integral takes junk values, and quantifying the derivative formula
       over those would make the predicate unsatisfiable for every
       action with an integral in it.
    2. **Schwartz preservation.** `D f` has a Schwartz representative for
       every test function `f`. Without this clause the pinned
       representative inside `schwingerDysonCondition` can fail to exist:
       the admissible action `S(φ) = (∫ φ)²` has `D φ = 2(∫φ)·1`, a
       nonzero constant for `∫ f ≠ 0`, which is not Schwartz — so the
       conjunct would be unsatisfiable and the axiom false again, by a
       different channel than the s903 one. Genuine differential
       operators with polynomial coefficients (Klein-Gordon, the
       Yang-Mills field equations) satisfy it.

    **Why in the hypotheses and not the conclusion.** The s903 audit's first
    recommendation (option (B)) put this tie inside the conclusion's
    `hasClassicalLimit`; its adversarial verifier refuted that pure-kernel:
    `badAction := fun φ => if φ = 0 then 0 else 1` satisfies all three
    admissibility hypotheses and has NO Euler-Lagrange operator (it is
    discontinuous along every nonzero direction at `φ = 0`), so the axiom
    would have had satisfiable hypotheses and an unsatisfiable conclusion —
    the exact defect the s856 repair was for. As a hypothesis the tie
    narrows what the axiom claims: only actions that genuinely vary to first
    order come with a quantum theory realizing their field equations.
    `not_isEulerLagrangeOpOf_zero_of_hasDerivAt_ne` below records that the
    junk operator `fun _ _ => 0` is excluded for every action with a nonzero
    first variation — the s799 "decorative existential" hole is closed at
    the hypothesis, not in the conjunct.

    **Reference:** Glimm & Jaffe, *Quantum Physics*, Ch. 6; Gelfand & Fomin,
    *Calculus of Variations*, §3 (the first variation as a linear
    functional). -/
def IsEulerLagrangeOpOf
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ) : Prop :=
  (∀ (φ h : SchwartzSpace4),
    HasDerivAt
      (fun t : ℝ => classicalAction
        (fun x : MinkowskiSpace =>
          φ ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x) + t * h ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x)))
      (∫ x : EuclideanSpace ℝ (Fin 4),
        eulerLagrangeOp (fun p => φ ((WithLp.equiv 2 (Fin 4 → ℝ)).symm p))
          (WithLp.equiv 2 (Fin 4 → ℝ) x) * h x)
      0) ∧
  (∀ f : SchwartzSpace4, ∃ Df : SchwartzSpace4,
    ∀ x : EuclideanSpace ℝ (Fin 4),
      Df x = eulerLagrangeOp (fun p => f ((WithLp.equiv 2 (Fin 4 → ℝ)).symm p))
        (WithLp.equiv 2 (Fin 4 → ℝ) x))

/-- A constant action has the zero operator as its Euler-Lagrange operator —
    the instance the grand-unification capstones feed the Clay axiom. -/
theorem isEulerLagrangeOpOf_const (c : ℝ) :
    IsEulerLagrangeOpOf (fun _ => c) (fun _ _ => 0) := by
  refine ⟨fun φ h => ?_, fun f => ⟨0, fun x => rfl⟩⟩
  simp only [zero_mul, MeasureTheory.integral_zero]
  exact hasDerivAt_const 0 c

/-- The junk operator `fun _ _ => 0` is NOT the Euler-Lagrange operator of any
    action that varies to first order along some Schwartz direction. This is
    the s799/s856 "decorative existential" hole, closed at the hypothesis:
    under `IsEulerLagrangeOpOf`, the zero operator is available only to
    actions whose first variation vanishes identically. -/
theorem not_isEulerLagrangeOpOf_zero_of_hasDerivAt_ne
    (S : (MinkowskiSpace → ℝ) → ℝ) (φ h : SchwartzSpace4) (d : ℝ) (hd : d ≠ 0)
    (hS : HasDerivAt
      (fun t : ℝ => S (fun x : MinkowskiSpace =>
        φ ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x) + t * h ((WithLp.equiv 2 (Fin 4 → ℝ)).symm x)))
      d 0) :
    ¬ IsEulerLagrangeOpOf S (fun _ _ => 0) := by
  rintro ⟨h1, -⟩
  have := h1 φ h
  simp only [zero_mul, MeasureTheory.integral_zero] at this
  exact hd (hS.unique this)

/-- The Schwinger-Dyson condition on the Wightman two-point function: the
    Euler-Lagrange operator D of the classical action annihilates W₂ in its
    first argument, D_x W₂(x,y) = 0 distributionally.

    In smeared form, for all test functions f, g in S(R⁴):
      W₂(D f, g) = ⟨Ω, φ(Df) φ(g) Ω⟩ = 0,
    with D moved onto the first test-function slot using the formal
    self-adjointness of the physical Euler-Lagrange operators (for the
    Klein-Gordon operator D = □ + m² and the linearized Yang-Mills operator,
    D† = D).

    **Why HOMOGENEOUS (s904, `prop-2026-09-09-001`).** From s799 to s904 the
    right-hand side read `-i ∫ f·g` — the contact term of the Schwinger-Dyson
    equation. That identity belongs to the TIME-ORDERED two-point function
    (the Feynman propagator, `(□+m²)Δ_F = -iδ`); the Wightman function of a
    free field satisfies the homogeneous equation, `(□+m²)_x W₂(x,y) = 0`,
    because `φ((□+m²)f) = 0` on the mass shell. The s903 audit kernel-checked
    the consequence: with the contact term present, any theory with a
    vacuum-annihilating test function of nonzero self-integral makes the
    condition false for EVERY operator D
    (`schwingerDyson_inhomogeneous_vacuum_annihilating_yields_false` below,
    hypothesis form), and the repository's own free scalar field is such a
    theory via the PROVED `freeScalarField_twoPoint`. Since the conjunct sits
    inside the Clay axiom's conclusion, whose hypotheses are satisfiable and
    discharged in-tree, the contact term made that axiom entail `False`.

    **Statement (s799 shape, s904 right-hand side).** For every field index
    `i` and test functions `f, g`, there is a Schwartz representative `Df` of
    `D f` — pinned POINTWISE to `eulerLagrangeOp` applied to `f`, so the
    existential has exactly one possible witness — such that the theory's
    actual smeared 2-point function at `(Df, g)` vanishes.

    **Where the tie to the ACTION now lives.** This condition consumes the
    theory's 2-point data and the operator `D`; the fact that `D` is the
    Euler-Lagrange operator OF THE ACTION is `IsEulerLagrangeOpOf`, a
    HYPOTHESIS of the Clay axiom (option (D)). Restating this conjunct alone
    as the homogeneous equation would have reopened the s799 hole — at
    `eulerLagrangeOp = fun _ _ => 0` the smeared argument is `0` and the
    conjunct holds for any theory with `φ(0) = 0` — and putting the tie in
    the conclusion instead was refuted (see `IsEulerLagrangeOpOf`). The
    `s799` provenance stands: before s799 the body existentially quantified
    two free complex numbers and was universally true.

    **Honest remainder.** (1) Moving `D` onto the test function encodes the
    distributional equation only for formally self-adjoint `D` — the
    physically relevant class; the general form needs the formal adjoint
    `D†`, i.e. distributional calculus on operator-valued distributions
    (not yet built). (2) The existential over `Df` means that for an
    `eulerLagrangeOp` mapping some Schwartz function OUTSIDE the Schwartz
    class no representative exists and the condition is FALSE at that `f`
    — not "vacuously true", as the s799–s903 text of this clause claimed
    (corrected s904, the inversion having been caught by the audit). Inside
    the Clay axiom this cannot arise: `IsEulerLagrangeOpOf`'s second clause
    requires `D` to preserve the Schwartz class.

    **Reference:** Glimm & Jaffe, *Quantum Physics*, Ch. 6; Streater &
    Wightman, *PCT*, §3.4 (the field equation on Wightman functions). -/
def schwingerDysonCondition {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ) :
    Prop :=
  -- The field equation on the Wightman two-point function, smeared:
  -- For each field index i and test functions f, g in S(R^4),
  --   W₂(D f, g) = 0,
  -- where W₂(h, g) = ⟨Ω, φ_i(h) φ_i(g) Ω⟩ is the theory's actual
  -- smeared 2-point function and D f is pinned pointwise to
  -- eulerLagrangeOp applied to f. (s904: the contact term `-i ∫ f·g`
  -- that stood here from s799 belongs to the time-ordered function.)
  --
  -- REFERENCE: Glimm & Jaffe, Quantum Physics, Ch. 6
  let vac : qft.commonDomain :=
    ⟨qft.vacuum, qft.vacuum_in_domain⟩
  ∀ (i : FI) (f g : SchwartzSpace4),
    ∃ (Df : SchwartzSpace4),
      -- Df IS the Euler-Lagrange operator applied to f, pointwise:
      -- the witness is pinned (SchwartzMap extensionality), so this
      -- existential cannot be discharged by a degenerate pair.
      (∀ x : EuclideanSpace ℝ (Fin 4),
        Df x = eulerLagrangeOp
          (fun p => f ((WithLp.equiv 2 (Fin 4 → ℝ)).symm p))
          (WithLp.equiv 2 (Fin 4 → ℝ) x)) ∧
      -- The smeared field equation against the theory's 2-point data:
      -- ⟨Ω, φ_i(Df) φ_i(g) Ω⟩ = 0.
      @inner ℂ H _ qft.vacuum
          (qft.fieldMap i Df (qft.fieldMap i g vac) : H) = 0

/-- **Refutation record of the s799–s904 form (s903 audit S7).** The
    hypothesis `hSD` is the PRE-s904 `schwingerDysonCondition` written out
    verbatim — with the contact term `-i ∫ f·g` on the right. If some test
    function `f` annihilates the vacuum (`φ_i(f)Ω = 0`) yet has nonvanishing
    self-integral, then NO operator `D` satisfies that condition for the
    theory. Pure kernel. The repository's free scalar field supplies such an
    `f` (any `f` with `massShellRestriction m hm f = 0` and `∫ f·f ≠ 0` — a
    real bump supported off the mass shell; its construction needs a
    Fourier-transform-of-a-conjugate lemma, ~250 LOC, not yet in-tree, so the
    specialisation to the free field is stated in the audit but not landed).
    Kept in hypothesis form so it survives the restatement it motivated. -/
theorem schwingerDyson_inhomogeneous_vacuum_annihilating_yields_false
    {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (D : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (i : FI) (f : SchwartzSpace4)
    (hann : qft.fieldMap i f ⟨qft.vacuum, qft.vacuum_in_domain⟩ = 0)
    (hnz : (∫ x : EuclideanSpace ℝ (Fin 4), f x * f x) ≠ 0)
    (hSD : ∀ (i : FI) (f g : SchwartzSpace4),
      ∃ (Df : SchwartzSpace4),
        (∀ x : EuclideanSpace ℝ (Fin 4),
          Df x = D (fun p => f ((WithLp.equiv 2 (Fin 4 → ℝ)).symm p))
            (WithLp.equiv 2 (Fin 4 → ℝ) x)) ∧
        @inner ℂ H _ qft.vacuum
            (qft.fieldMap i Df (qft.fieldMap i g ⟨qft.vacuum, qft.vacuum_in_domain⟩) : H)
          = -Complex.I * ((∫ x : EuclideanSpace ℝ (Fin 4), f x * g x : ℝ) : ℂ)) :
    False := by
  obtain ⟨Df, _hpin, heq⟩ := hSD i f f
  rw [hann, map_zero] at heq
  rw [Submodule.coe_zero, inner_zero_right] at heq
  have hI : (-Complex.I) ≠ 0 := by simp [Complex.I_ne_zero]
  have : ((∫ x : EuclideanSpace ℝ (Fin 4), f x * f x : ℝ) : ℂ) = 0 :=
    (mul_eq_zero.mp heq.symm).resolve_left hI
  exact hnz (by exact_mod_cast this)

/-- A Wightman theory has a given classical action S as its classical limit.

    The Clay Millennium Problem asks for a Wightman theory whose "classical
    limit" is the Yang-Mills Lagrangian. The precise meaning involves:

    1. **Stability:** The action is bounded below (the classical vacuum exists).
    2. **Vacuum correspondence:** The action has a minimizer.
    3. **Nondegeneracy:** The action is nontrivial.
    4. **Field equation on the Wightman function:** The Euler-Lagrange
       operator D of the action annihilates the quantum 2-point function in
       its first argument, D_x W_2(x,y) = 0 distributionally
       (`schwingerDysonCondition`; homogeneous since s904 — the contact term
       `-i δ` belongs to the time-ordered function). This is the minimal
       non-trivial content relating the quantum theory to the classical
       equations of motion.

    The `eulerLagrangeOp` parameter is the differential operator D arising from
    the action via the variational principle: D phi = 0 are the classical field
    equations (e.g., for Yang-Mills, D = d*F + [A, *F]). That it IS the
    action's operator is `IsEulerLagrangeOpOf classicalAction eulerLagrangeOp`,
    which the Clay axiom takes as a hypothesis (s904); this predicate does not
    restate it.

    **Reference:** Glimm & Jaffe, *Quantum Physics*, Ch. 6;
    Streater & Wightman, *PCT, Spin and Statistics*, Ch. 3 -/
def WightmanTheory.hasClassicalLimit {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ) : Prop :=
  -- The action is bounded below (classical stability)
  (∃ (C : ℝ), ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C) ∧
  -- The action has a minimizer (classical vacuum configuration)
  (∃ φ₀ : MinkowskiSpace → ℝ,
    ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ) ∧
  -- The action is nontrivial
  (∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) ∧
  -- Schwinger-Dyson: the EL operator D connects the quantum 2-point
  -- function to the classical field equations (per user decision FIX-08).
  -- Uses schwingerDysonCondition which references both qft and eulerLagrangeOp.
  schwingerDysonCondition qft eulerLagrangeOp

/-! ### Wightman functions (n-point functions) -/

/-- Apply a sequence of field operators φ_{αₖ}(fₖ) to a domain vector,
    iterating from right to left: φ_{α₁}(f₁) ··· φ_{αₙ}(fₙ) ψ.

    This is well-defined because the common domain is invariant under
    field operators (W5 axiom). -/
def WightmanTheory.applyFieldOps {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (ops : List (FI × SchwartzSpace4)) :
    qft.commonDomain → qft.commonDomain
  | ψ => ops.foldr (fun ⟨α, f⟩ acc => qft.fieldMap α f acc) ψ

/-- The smeared Wightman n-point function:
    W_n(α₁,f₁; ...; αₙ,fₙ) = ⟨Ω, φ_{α₁}(f₁) ··· φ_{αₙ}(fₙ) Ω⟩.

    This is the rigorous version of the Wightman function, where fields
    are smeared against test functions f₁,...,fₙ ∈ S(ℝ⁴). The result is
    the vacuum expectation value of the ordered product of smeared fields.

    For each pair of domain vectors x, y, the map
    (f₁,...,fₙ) ↦ ⟨x, φ(f₁)···φ(fₙ)y⟩ is a tempered distribution on
    S(ℝ⁴)^n (Wightman axiom, continuity). -/
noncomputable def smearedWightmanFunction {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (ops : List (FI × SchwartzSpace4)) : ℂ :=
  let vac : qft.commonDomain := ⟨qft.vacuum, qft.vacuum_in_domain⟩
  let result := qft.applyFieldOps ops vac
  @inner ℂ H _ qft.vacuum (result : H)

-- REMOVED (session 194): wightmanFunction was a dead def-level sorry.
-- The pointwise Wightman function W_n(x₁,...,xₙ) is a distribution, not a
-- function of spacetime points, so it has no pointwise values in general; no
-- distributional kernel W_n on S(R^{4n}) is constructed in this file (that would
-- need the Schwartz kernel theorem).
-- `smearedWightmanFunction` (above) is the rigorous smeared version used by
-- all downstream theorems. The removed def had no real callers — only a
-- `#check` reference, which is also removed below.

/-- The zero-point Wightman function is 1: W_0 = <Omega, Omega> = 1.

This is the normalization condition for Wightman functions. With no
field insertions, the vacuum expectation value is just the inner
product of the vacuum with itself, which equals 1 since ||Omega|| = 1. -/
theorem smearedWightmanFunction_nil {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H) :
    smearedWightmanFunction qft [] = 1 := by
  simp only [smearedWightmanFunction, WightmanTheory.applyFieldOps, List.foldr_nil]
  rw [inner_self_eq_norm_sq_to_K]
  simp [qft.vacuum_norm]

/-- Applying field operators to the empty list is the identity. -/
theorem WightmanTheory.applyFieldOps_nil {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H) (ψ : qft.commonDomain) :
    qft.applyFieldOps [] ψ = ψ := by
  simp [WightmanTheory.applyFieldOps]

/-- Applying field operators distributes over cons. -/
theorem WightmanTheory.applyFieldOps_cons {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H]
    (qft : WightmanTheory FI H) (α : FI) (f : SchwartzSpace4)
    (ops : List (FI × SchwartzSpace4)) (ψ : qft.commonDomain) :
    qft.applyFieldOps ((α, f) :: ops) ψ =
    qft.fieldMap α f (qft.applyFieldOps ops ψ) := by
  simp [WightmanTheory.applyFieldOps]

-- Wightman function definitions type-check
#check @WightmanTheory.applyFieldOps
#check @smearedWightmanFunction

/-! ### Non-Gaussianity (interaction criterion) -/

/-- A Wightman theory is non-Gaussian if its connected 4-point function
    does not vanish identically.

    For a free (Gaussian) field theory, Wick's theorem implies that all
    connected n-point functions with n >= 3 vanish. In particular, the
    connected 4-point function
      W_4^c(1,2,3,4) = W_4(1,2,3,4)
        - W_2(1,2) * W_2(3,4) - W_2(1,3) * W_2(2,4) - W_2(1,4) * W_2(2,3)
    vanishes identically for Gaussian theories. A non-Gaussian theory
    has genuine interactions: W_4^c /= 0 for some choice of test functions.

    This is STRONGER than `isNontrivial`:
    - `isNontrivial`: the theory is not the zero/trivial theory (H /= C * Omega)
    - `isNonGaussian`: the theory is not a FREE field theory (has interactions)

    The Clay Millennium Prize requires both: a nontrivial, interacting QFT
    with mass gap.

    The key group-theoretic input for Yang-Mills: C_4(N) = <|tr U|^4>_Haar
    is strictly positive for non-abelian groups (N >= 2). For SU(2),
    C_4 = 2 (exact, by Weingarten calculus). For SU(3), C_4 = 2 (exact).
    The non-vanishing of C_4(N) is a manifestation of the non-abelian
    structure of the gauge group. In Eriksson's mass-gap programme (Paper 86,
    Thm 8.7; a preprint argument) it enters the tree-level term of the
    connected 4-point function, T_tree = C_4(N)/N^4 * g_tilde^4 * Gamma; nothing
    here uses it that way.

    Reference: Glimm & Jaffe, Quantum Physics, Ch. 6;
    Eriksson, Master Map audit (Paper 86), Thm 8.7;
    Collins, Moments and cumulants of polynomial random variables
    on unitary groups (2003). -/
noncomputable def WightmanTheory.isNonGaussian {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) : Prop :=
  ∃ (α₁ α₂ α₃ α₄ : FI) (f₁ f₂ f₃ f₄ : SchwartzSpace4),
    let w4 := smearedWightmanFunction qft [(α₁,f₁), (α₂,f₂), (α₃,f₃), (α₄,f₄)]
    let w2_12 := smearedWightmanFunction qft [(α₁,f₁), (α₂,f₂)]
    let w2_34 := smearedWightmanFunction qft [(α₃,f₃), (α₄,f₄)]
    let w2_13 := smearedWightmanFunction qft [(α₁,f₁), (α₃,f₃)]
    let w2_24 := smearedWightmanFunction qft [(α₂,f₂), (α₄,f₄)]
    let w2_14 := smearedWightmanFunction qft [(α₁,f₁), (α₄,f₄)]
    let w2_23 := smearedWightmanFunction qft [(α₂,f₂), (α₃,f₃)]
    -- The connected 4-point function: W_4 minus all Wick contractions
    w4 ≠ w2_12 * w2_34 + w2_13 * w2_24 + w2_14 * w2_23

-- Type-check
#check @WightmanTheory.isNonGaussian

-- REMOVED (session 193): isNonGaussian_implies_isNontrivial was FALSE.
-- Counterexample: H = ℂ, vacuum = 1, fieldMap α f = (c α f) • id.
-- NOT isNontrivial (phi(f)|Omega> ∝ |Omega>) but isNonGaussian
-- (connected 4-pt = -2c₁c₂c₃c₄ ≠ 0). Sessions 176, 179 confirmed.
-- The correct version is isNonGaussian_implies_field_nonzero (proved below).

/-- If all fields annihilate the vacuum (phi(f)|Omega> = 0 for all alpha, f),
    then applying any sequence of field operators to the vacuum gives zero.

    This is the key lemma: since fieldMap is a linear map, phi(0) = 0.
    If the innermost application gives 0, linearity propagates the zero
    through the entire chain. -/
private theorem applyFieldOps_vacuum_zero {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (htrivial : ∀ (α : FI) (f : SchwartzSpace4),
      (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) = 0)
    (ops : List (FI × SchwartzSpace4)) (h_ne : ops ≠ []) :
    (qft.applyFieldOps ops ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) = 0 := by
  -- The foldr structure means we apply from the right: first the last op, then
  -- the second-to-last, etc. We prove by induction on the list.
  induction ops with
  | nil => exact absurd rfl h_ne
  | cons p ops ih =>
    obtain ⟨α, f⟩ := p
    -- applyFieldOps ((α,f) :: ops) vac = fieldMap α f (applyFieldOps ops vac)
    change (qft.fieldMap α f
      (List.foldr (fun x acc => qft.fieldMap x.1 x.2 acc)
        ⟨qft.vacuum, qft.vacuum_in_domain⟩ ops) : H) = 0
    by_cases hops : ops = []
    · subst hops
      simp only [List.foldr_nil]
      exact htrivial α f
    · -- ops is nonempty, so applyFieldOps ops vacD = 0 by IH
      have hprev := ih hops
      -- hprev says the inner result (as H element) is 0
      -- We need to show the subtype element is (0 : commonDomain)
      have hsub : List.foldr (fun x acc => qft.fieldMap x.1 x.2 acc)
          ⟨qft.vacuum, qft.vacuum_in_domain⟩ ops =
          (0 : qft.commonDomain) := by
        ext; exact hprev
      rw [hsub, map_zero]
      rfl

/-- If all fields annihilate the vacuum (phi(f)|Omega> = 0 for all alpha, f),
    then all smeared Wightman functions of arity >= 1 vanish.

    This is the correct version of the "trivial theory => W_n = 0" claim.
    The key is that fieldMap is linear, so if fieldMap sends vacD to 0,
    then iterated application still gives 0. -/
private theorem smearedWightman_vanishes_of_fields_annihilate {FI : Type*}
    [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (htrivial : ∀ (α : FI) (f : SchwartzSpace4),
      (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) = 0)
    (ops : List (FI × SchwartzSpace4)) (h_ne : ops ≠ []) :
    smearedWightmanFunction qft ops = 0 := by
  simp only [smearedWightmanFunction]
  have hzero := applyFieldOps_vacuum_zero qft htrivial ops h_ne
  rw [show (qft.applyFieldOps ops ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) =
    (↑(qft.applyFieldOps ops ⟨qft.vacuum, qft.vacuum_in_domain⟩) : H) from rfl]
  rw [hzero]
  exact inner_zero_right _

/-- Non-Gaussian implies fields don't all annihilate the vacuum.
    This is the CORRECT version of isNonGaussian_implies_isNontrivial.

    If every field annihilates the vacuum (phi(f)|Omega> = 0 for all alpha, f),
    then ALL Wightman functions W_n = 0 for n >= 1. In particular, W_4 = 0
    and all W_2 products = 0, so the connected 4-point function W_4^c = 0,
    contradicting non-Gaussianity.

    **Why isNontrivial is too weak:** isNontrivial requires phi(f)|Omega> to not be
    PROPORTIONAL to |Omega>, but a theory where phi(f)|Omega> = c*|Omega> with
    c ≠ 0 satisfies NOT isNontrivial while having W_4^c = -2*c1*c2*c3*c4 ≠ 0
    (hence isNonGaussian). The correct condition is that the fields don't
    annihilate the vacuum, which is strictly weaker than isNontrivial. -/
theorem WightmanTheory.isNonGaussian_implies_field_nonzero
    {FI : Type*} [Fintype FI] [DecidableEq FI]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H)
    (hng : qft.isNonGaussian) :
    ∃ (α : FI) (f : SchwartzSpace4),
      (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H) ≠ 0 := by
  -- Contrapositive: if all fields annihilate vacuum, then NOT isNonGaussian
  by_contra h
  push_neg at h
  -- h : ∀ α f, (fieldMap α f vacD : H) = 0
  -- Show isNonGaussian fails: for ALL choices of alphas and test functions,
  -- the connected 4-point function vanishes
  obtain ⟨α₁, α₂, α₃, α₄, f₁, f₂, f₃, f₄, hconn⟩ := hng
  apply hconn
  -- All W_n with n >= 1 vanish
  have hw4 : smearedWightmanFunction qft [(α₁,f₁), (α₂,f₂), (α₃,f₃), (α₄,f₄)] = 0 :=
    smearedWightman_vanishes_of_fields_annihilate qft h _ (by simp)
  have hw2_12 : smearedWightmanFunction qft [(α₁,f₁), (α₂,f₂)] = 0 :=
    smearedWightman_vanishes_of_fields_annihilate qft h _ (by simp)
  have hw2_34 : smearedWightmanFunction qft [(α₃,f₃), (α₄,f₄)] = 0 :=
    smearedWightman_vanishes_of_fields_annihilate qft h _ (by simp)
  have hw2_13 : smearedWightmanFunction qft [(α₁,f₁), (α₃,f₃)] = 0 :=
    smearedWightman_vanishes_of_fields_annihilate qft h _ (by simp)
  have hw2_24 : smearedWightmanFunction qft [(α₂,f₂), (α₄,f₄)] = 0 :=
    smearedWightman_vanishes_of_fields_annihilate qft h _ (by simp)
  have hw2_14 : smearedWightmanFunction qft [(α₁,f₁), (α₄,f₄)] = 0 :=
    smearedWightman_vanishes_of_fields_annihilate qft h _ (by simp)
  have hw2_23 : smearedWightmanFunction qft [(α₂,f₂), (α₃,f₃)] = 0 :=
    smearedWightman_vanishes_of_fields_annihilate qft h _ (by simp)
  -- Now the connected 4-point function = 0 - (0*0 + 0*0 + 0*0) = 0
  simp [hw4, hw2_12, hw2_34, hw2_13, hw2_24, hw2_14, hw2_23]

/-! #### Fourth Haar moment (group-theoretic non-Gaussianity witness) -/

/-- The fourth Haar moment constant C_4(N) for SU(N) — VALUE-LEVEL BOOKKEEPING.

    This def records the literature value of <|tr U|^4>_Haar over SU(N),
    which Weingarten calculus gives as exactly 2 for every N >= 2 (the 4th
    moment of |tr U| decomposes into permutation sums over S_2 x S_2).

    What this is NOT (audited session 647): a Haar integral. No Haar measure
    on SU(N) is formalized here; the def is the literal constant 2 and
    ignores its argument (in particular it also returns 2 for N = 0, 1,
    where the Weingarten statement does not apply). The downstream theorems
    (`fourthHaarMoment_pos`, `fourthHaarMoment_ne_zero`,
    `haarKurtosis_ne_gaussian`) are arithmetic over this recorded constant,
    not proved Haar-integral statements. Restating them against an actual
    Haar-moment integral awaits in-house SU(N) Haar integration
    (build-queue item).

    The non-vanishing of C_4 is a group-theoretic fact independent of
    the field theory. In Eriksson's mass-gap programme (Paper 86, Thm 8.7,
    cited below; a preprint argument, not established literature) it would
    enter through the tree-level term of the connected 4-point function,
    T_tree = C_4(N)/N^4 * g~^4 * Gamma; no declaration here uses it that way.

    Reference: Collins, Moments and cumulants of polynomial random variables
    on unitary groups, Internat. Math. Res. Notices 2003 (17);
    Eriksson, Paper 86, Thm 8.7. -/
def fourthHaarMoment_SUN (_N : ℕ) : ℝ := 2  -- literature value, exact for all N >= 2

/-- The fourth Haar moment C_4(N) is strictly positive for N >= 2. -/
theorem fourthHaarMoment_pos (N : ℕ) (_hN : 2 ≤ N) :
    0 < fourthHaarMoment_SUN N := by
  unfold fourthHaarMoment_SUN; positivity

/-- The fourth Haar moment C_4(N) is nonzero for N >= 2. -/
theorem fourthHaarMoment_ne_zero (N : ℕ) (_hN : 2 ≤ N) :
    fourthHaarMoment_SUN N ≠ 0 :=
  ne_of_gt (fourthHaarMoment_pos N _hN)

/-- The recorded kurtosis of |tr U| on SU(N) differs from the Gaussian
    value 3 — ARITHMETIC OVER BOOKKEEPING CONSTANTS, not a proved
    Haar-integral statement.

    For a Gaussian random variable X, kurtosis = E[X^4]/(E[X^2])^2 = 3.
    The Weingarten-calculus literature values for |tr U| on SU(N), N >= 2,
    are E[|tr U|^2] = 1 and E[|tr U|^4] = 2, giving kurtosis 2 /= 3 — the
    group-theoretic reason the gauge group forces non-Gaussian statistics
    on the field observables.

    What is proved here (audited session 647) is exactly the arithmetic
    2 / 1^2 /= 3 over hard-coded constants: `fourthHaarMoment_SUN` is the
    literal 2 (it ignores N) and the second moment appears as the literal
    (1 : ℝ)^2, not as a formalized Haar moment — no Haar measure occurs in
    the statement. The hypothesis `_hN : 2 <= N` records the regime where
    the literature values apply; it is unused, so the arithmetic also
    holds for N = 0, 1, where the physics claim is different. A genuine
    Haar-integral restatement awaits in-house SU(N) Haar integration
    (build-queue item).

    Reference: Eriksson, Paper 86, Thm 8.7 -/
theorem haarKurtosis_ne_gaussian (N : ℕ) (_hN : 2 ≤ N) :
    fourthHaarMoment_SUN N / (1 : ℝ) ^ 2 ≠ 3 := by
  simp [fourthHaarMoment_SUN]

-- Type-checks for non-Gaussianity and Haar moment API
#check fourthHaarMoment_SUN
#check @fourthHaarMoment_pos
#check @fourthHaarMoment_ne_zero
#check @haarKurtosis_ne_gaussian

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry smearedWightmanFunction_nil
assert_no_sorry WightmanTheory.applyFieldOps_nil
assert_no_sorry WightmanTheory.isNonGaussian_implies_field_nonzero
/-- **W3 constrains the Hamiltonian's own spectral measure (session 824).**

The spectral condition is stated on the JOINT 4-momentum measure; the
Hamiltonian's measure `spectralMeasureH` is a separate field. This theorem is
the tie between them, and it is the sentence the spectral-Laplace brick in
`Physics/QFT/Constructive/WickRotation.lean` has been missing: `E` vanishes
below zero, i.e. the energy spectrum really is contained in `[0,∞)`.

**Why it is provable rather than assumable.** Three facts compose. The joint
measure's `represents` field ties each component operator to the corresponding
marginal, so `jointSpectralMeasure.pvm.marginalPVMB 0` is *also* a
`SpectralMeasureB` of `energyMomentumOp 0`. At Borel grade that object is
UNIQUE (`spectralMeasureB_subsingleton`, s781/s797) — which is exactly what the
all-sets grade could not say, and is the payoff of the s797 migration. So the
Hamiltonian's measure and the 0-marginal are the same PVM. The marginal on
`Iio 0` is by definition the joint measure on `{p | p 0 < 0}`, and that slab is
disjoint from the forward light cone because membership requires `0 ≤ p 0`.
`spectralCondition` then kills it.

**What this unlocks.** `laplaceKernelC` agrees with the sharp `laplaceKernel`
exactly on `[0,∞)` (`laplaceKernelC_eq_laplaceKernel_of_nonneg`, s820).
Agreement of kernels on a set is not agreement of operators without knowing the
measure is supported there — which is what this supplies, and what the
`laplaceKernel` docstring flags as absent. -/
theorem WightmanTheory.spectralMeasureH_vanishes_below_zero
    {FieldIndex : Type*} [DecidableEq FieldIndex] [Fintype FieldIndex]
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    [Nontrivial H] (qft : WightmanTheory FieldIndex H) :
    qft.spectralMeasureH.pvm.proj (Set.Iio (0:ℝ)) measurableSet_Iio
      = OrthogonalProjection.zero := by
  have hpvm : qft.spectralMeasureH.pvm = qft.jointSpectralMeasure.pvm.marginalPVMB 0 := by
    have heq : qft.spectralMeasureH =
        (⟨qft.jointSpectralMeasure.pvm.marginalPVMB 0,
          qft.jointSpectralMeasure.represents 0⟩ :
          SpectralMeasureB (qft.energyMomentumOp 0) (qft.momentum_selfAdjoint 0)) :=
      spectralMeasureB_subsingleton _ _
    rw [heq]
  rw [hpvm]
  show qft.jointSpectralMeasure.pvm.proj ((fun p => p 0) ⁻¹' Set.Iio (0:ℝ)) _
      = OrthogonalProjection.zero
  exact qft.spectralCondition _ _ (fun p hp hcone => absurd hcone.1 (not_le.mpr hp))

#check @WightmanTheory.spectralMeasureH_vanishes_below_zero

assert_no_sorry WightmanTheory.applyFieldOps_cons
assert_no_sorry WightmanTheory.spectralMeasureH_vanishes_below_zero
-- s904 (prop-2026-09-09-001, option (D)): the variational tie and the
-- refutation record of the s799–s904 contact-term form.
assert_no_sorry isEulerLagrangeOpOf_const
assert_pure_kernel isEulerLagrangeOpOf_const
assert_no_sorry not_isEulerLagrangeOpOf_zero_of_hasDerivAt_ne
assert_no_sorry schwingerDyson_inhomogeneous_vacuum_annihilating_yields_false
assert_pure_kernel WightmanTheory.spectralMeasureH_vanishes_below_zero
end PhysProof
-- ============================================================
