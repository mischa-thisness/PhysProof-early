/- @dashboard
id: curvature
label: Curvature 2-Form
phase: 2
difficulty: medium
blocks: ym_action
blockedBy: connection
desc: Curvature F = dω + ω∧ω as a Lie-algebra-valued 2-form, Bianchi identity d_ω F = 0
relevance: The Yang-Mills field strength F_A = dA + A∧A is the curvature of the connection. The Yang-Mills action is S[A] = ∫ Tr(F∧⋆F). The Bianchi identity d_A F = 0 is one of the Yang-Mills equations (the topological one).
diffRationale: Once connections exist, curvature is a standard construction. The Bianchi identity follows from d²=0 and the Jacobi identity. Medium difficulty given connection infrastructure.
ref: Kobayashi & Nomizu, Vol. I, Ch. II
url: https://en.wikipedia.org/wiki/Curvature_form
links:
  - Wikipedia: Curvature form | https://en.wikipedia.org/wiki/Curvature_form | wikipedia
  - Wikipedia: Yang-Mills theory | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory | wikipedia
  - Wikipedia: Bianchi identity | https://en.wikipedia.org/wiki/Bianchi_identity | wikipedia
  - Wikipedia: Instanton | https://en.wikipedia.org/wiki/Instanton | wikipedia
  - nLab: Curvature | https://ncatlab.org/nlab/show/curvature | nlab
  - nLab: Bianchi identity | https://ncatlab.org/nlab/show/Bianchi+identity | nlab
  - Kobayashi & Nomizu, Foundations of Differential Geometry | https://www.wiley.com/en-us/Foundations+of+Differential+Geometry,+Volume+1-p-9780471157335 | textbook
  - Nakahara, Geometry, Topology and Physics | https://doi.org/10.1201/9781315275826 | textbook
  - Donaldson & Kronheimer, Geometry of Four-Manifolds | https://doi.org/10.1093/oso/9780198535539.001.0001 | textbook
  - Nomizu/Hano 1964: Review of Foundations of Differential Geometry (Kobayashi-Nomizu) | https://projecteuclid.org/journals/bulletin-of-the-american-mathematical-society/volume-70/issue-2/Review--Shoshichi-Kobayashi-and-Katsumi-Nomizu-Foundations-of-differential/bams/1183525933.full | paper
integrity: 73
findings: 2
contagion: 2
auditDate: 2026-03-17
---
# Curvature of a Connection

The curvature of a connection omega on a principal G-bundle is the g-valued 2-form
F = D(omega) where D is the exterior covariant derivative. In terms of local data,
F = dA + A wedge A where A = sigma*omega is the local gauge potential.

## Connection to Yang-Mills

The curvature F = dA + A wedge A IS the Yang-Mills field strength. This is the
central object of the entire theory:
- The Yang-Mills action is S[A] = (1/2) int Tr(F wedge *F)
- The Bianchi identity D_A F = 0 is the "topological" Yang-Mills equation
  (for U(1), this is the homogeneous Maxwell equation dF = 0)
- The dynamical Yang-Mills equation D_A *F = 0 comes from varying the action
  (for U(1), this is the source-free Maxwell equation d*F = 0)
- Self-dual instantons (F = *F) are absolute minima of the action in each
  topological sector, saturating the Bogomolny bound S >= 8pi^2|k|

## Main definitions

* `CurvatureForm` -- the curvature 2-form F in Omega^2(P; g)
* `LocalFieldStrength` -- the local field strength F_mu_nu = d_mu A_nu - d_nu A_mu + [A_mu, A_nu]
* `YangMillsCurvature` -- Yang-Mills curvature with its G-equivariance property
* `BianchiIdentity` -- D_A F_A = 0 (the Bianchi identity, always satisfied)
* `YangMillsEquation` -- D_A *F_A = 0 (the Yang-Mills equation, equations of motion)
* `YangMillsAction` -- the Yang-Mills action functional S[A] = int ||F||^2

## Physics background

The curvature F is the non-Abelian field strength. For G = U(1), F reduces to
the electromagnetic field strength tensor F_mu_nu = d_mu A_nu - d_nu A_mu (dF = 0, Maxwell).

For G = SU(3) (QCD), the curvature is F_mu_nu^a = d_mu A_nu^a - d_nu A_mu^a + f^{abc} A_mu^b A_nu^c
where f^{abc} are the SU(3) structure constants.

The Yang-Mills action S[A] = (1/4g^2) int F_mu_nu^a F^{mu nu,a} d^4x is the starting point
for the millennium problem.

## Placeholder-trivial theorems (machine-greppable tag)

The bundle-curvature layer uses placeholder infrastructure (zero Lie bracket,
identity Hodge star, `yangMillsActionBundle := 0`, `secondChernNumber := 0`,
`covariantExteriorDerivative ≡ 0`). Four theorems in this file therefore hold
for ANY connection and carry no Yang-Mills content yet:
`selfDual_is_yangMills`, `antiSelfDual_is_yangMills`, `yangMillsAction_nonneg`,
`yangMills_topological_bound`. Each is marked with a `PLACEHOLDER_TRIVIAL`
comment tag directly above its declaration so that honest-count tooling can
distinguish them from genuine theorems (`rg "PLACEHOLDER_TRIVIAL" PhysProof/`).
They become contentful only when the placeholder layer is replaced per
`docs/YANG-MILLS-CONSTRUCTION.md`. (Tag added in the session 646 honesty audit.)
-/

/- PLAIN
Imagine carrying a little compass around a small loop on a hilly field: if it comes back pointing somewhere new, the ground was curved there, and the amount it rotated is exactly the **curvature** this file describes — what physicists call the field strength. The intended story is that this rotation ignores purely up-and-down wiggles and transforms consistently when you switch viewpoint, and that it feeds the recipe for the field's stored energy. Honestly, though, the energy-and-twist machinery here is still a stand-in that returns zero, so the rotation it actually computes is trivial and the headline energy and instanton results are empty placeholders. **Only** the bookkeeping of how the gauge directions multiply — the su(2) and su(3) bracket tables — is genuinely worked out.
confidence: 63
breaks: The compass-loop picture is the right idea of curvature, but the file's curvature uses a zero-bracket placeholder so the rotation it computes is identically trivial; only the separate su(2) and su(3) bracket tables (the green grid) are real, non-zero content.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M6 66 Q22 56 40 63 Q56 70 74 60" stroke="var(--text2)"/>
  <ellipse cx="33" cy="46" rx="16" ry="8" stroke="var(--text2)"/>
  <polyline points="46,42 50,46 45,50" stroke="var(--text2)"/>
  <circle cx="33" cy="38" r="2.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="33" y1="38" x2="46" y2="22" stroke="var(--text2)"/>
  <polyline points="41,21 46,22 45,27" stroke="var(--text2)"/>
  <line x1="33" y1="38" x2="22" y2="22" stroke="var(--amber)" stroke-width="2"/>
  <polyline points="23,27 22,22 27,21" stroke="var(--amber)" stroke-width="2"/>
  <path d="M44 19 A 14 14 0 0 0 24 19" stroke="var(--amber)"/>
  <rect x="56" y="6" width="18" height="18" rx="2" stroke="var(--green)"/>
  <line x1="65" y1="6" x2="65" y2="24" stroke="var(--green)"/>
  <line x1="56" y1="15" x2="74" y2="15" stroke="var(--green)"/>
</svg>
-/

import Mathlib.Algebra.Lie.OfAssociative
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.LinearAlgebra.Matrix.FiniteDimensional
import Mathlib.RingTheory.SimpleRing.Principal
import Mathlib.RingTheory.TotallySplit
import PhysProof.Geometry.FiberBundle.PrincipalBundle
import PhysProof.Geometry.FiberBundle.Connection
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I (1963)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584
  "Chapter II, Section 5: Curvature form and structure equation F = dw + [w,w]. Proposition II.5.1 (curvature is horizontal), Theorem II.5.4 (Bianchi identity D_w F = 0)."

TEXTBOOK: Nakahara, Geometry, Topology and Physics (2nd ed., 2003)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826
  "Section 10.3: Local field strength F = dA + A wedge A. Section 7.9: Hodge star and the Yang-Mills action S = int Tr(F wedge *F)."

TEXTBOOK: Donaldson & Kronheimer, The Geometry of Four-Manifolds (1990)
  url: https://doi.org/10.1093/oso/9780198535539.001.0001
  doi: 10.1093/oso/9780198535539.001.0001
  cited_by: 592
  "Chapter 2: Connections and curvature. The Yang-Mills action, Bogomolny bound S >= 8pi^2|k|, and self-dual instantons as absolute minima."

PAPER: Atiyah, Hitchin & Singer 1978
  url: https://doi.org/10.1098/rspa.1978.0143
  doi: 10.1098/rspa.1978.0143
  "Self-Duality in Four-Dimensional Riemannian Geometry. Proc. R. Soc. A 362: 425-461. The decomposition of 2-forms into self-dual and anti-self-dual parts, and the topological lower bound on the Yang-Mills action."

TEXTBOOK: Milnor & Stasheff, Characteristic Classes (1974)
  url: https://doi.org/10.1515/9781400881826
  doi: 10.1515/9781400881826
  cited_by: 1131
  "The second Chern number (instanton number) and Chern-Weil theory relating curvature to topology."

PAPER: [Nakahara, Geometry, Topology and Physics; Kobayashi & Nomizu, Foundations of Differential Geometry](https://doi.org/10.1201/9781315275826)
  url: https://doi.org/10.1201/9781315275826
  doi: 10.1201/9781315275826

PAPER: [Kobayashi-Nomizu Vol. I, Proposition II.5.1](https://doi.org/10.1002/9781118165584)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: Kobayashi & Nomizu, Vol. I, Ch. II (https://doi.org/10.1002/9781118165584)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: [Kobayashi-Nomizu Vol. I, Theorem II.5.4](https://doi.org/10.1002/9781118165584)
  url: https://doi.org/10.1002/9781118165584
  doi: 10.1002/9781118165584

PAPER: Nakahara, Ch. 7.9

PAPER: Milnor & Stasheff, Characteristic Classes; Donaldson & Kronheimer, Ch. 2
  url: https://doi.org/10.1515/9781400881826
  doi: 10.1515/9781400881826
  cited_by: 1131

PAPER: [Atiyah-Hitchin-Singer 1978, or Donaldson-Kronheimer Ch. 2](https://scholar.google.com/scholar?q=Atiyah-Hitchin-Singer%201978%2C%20or%20Donaldson-Kronheimer%20Ch.%202)
  url: https://scholar.google.com/scholar?q=Atiyah-Hitchin-Singer%201978%2C%20or%20Donaldson-Kronheimer%20Ch.%202
  doi: 10.1007/978-3-642-01373-7_7
-/

/- NARRATIVE
This file formalizes the curvature of a gauge connection, the object physicists call the field strength, which is the central quantity of Yang-Mills theory and the entry point to the Clay mass-gap problem. Following Kobayashi-Nomizu's structure equation F equals dw plus the bracket of w with w, it builds the Lie-algebra-valued 2-form CurvatureForm on a principal G-bundle, proves CurvatureForm.is_horizontal and CurvatureForm.equivariant, states the Bianchi identity bianchi_identity_bundle, defines yangMillsActionBundle and IsYangMillsBundle, and derives selfDual_is_yangMills, antiSelfDual_is_yangMills, yangMillsAction_nonneg, and the Bogomolny bound yangMills_topological_bound via secondChernNumber, citing Atiyah-Hitchin-Singer 1978, Donaldson-Kronheimer, Nakahara, and Milnor-Stasheff. The physics specializes to U(1) Maxwell and SU(3) QCD. A large GaugeLieAlgebra section (sessions 453-458) supplies genuine, non-placeholder content: the structure-constant bracket bracketSC with proven bilinearity, alternation (bracketSC_self), skew-symmetry, and a generic Jacobi capstone (bracketSC_jacobi_of_satisfiesJacobi); the su(2) Levi-Civita algebra with su2_jacobi, su2Bracket_ne_zero, and Su2 as a Mathlib LieRing/LieAlgebra; the su(3) Gell-Mann table (gellMann) in a rational rescaled basis with Cartan, isospin, U/V-spin, and matrix-commutator bridge theorems; and the non-abelian fieldStrengthBracket. Formalization status: the file is sorry-free; every declaration typechecks and is guarded by assert_no_sorry. It carries exactly one local axiom, LieAlgValued2FormIsSmooth.placeholder, with its opaque smoothness Prop, pending in-house smooth-manifold infrastructure. The bundle-curvature layer still uses placeholder types (zero bracket, identity Hodge star, zero action and Chern number), so those proofs reduce to trivial identities, whereas the GaugeLieAlgebra brackets are genuinely non-zero, kernel-checked Lie algebras.
-/

namespace PhysProof

/-!
### Lie algebra-valued 2-forms
-/

instance {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    Neg (LieAlgebraOf G) :=
  ⟨fun ξ => ⟨fun i => -ξ.coords i⟩⟩

instance {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G] :
    Add (LieAlgebraOf G) :=
  ⟨fun ξ η => ⟨fun i => ξ.coords i + η.coords i⟩⟩

private theorem LieAlgebraOf.neg_add_rev
    {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (a b : LieAlgebraOf G) :
    -(a + b) = (-a) + (-b) := by
  change (⟨fun i => -(a.coords i + b.coords i)⟩
    : LieAlgebraOf G) =
    ⟨fun i => (-a.coords i) + (-b.coords i)⟩
  congr 1; funext i; ring

private theorem LieAlgebraOf.neg_neg
    {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (a : LieAlgebraOf G) :
    -(-a) = a := by
  change (⟨fun i => -(-a.coords i)⟩
    : LieAlgebraOf G) = a
  cases a; congr 1; funext i; ring

private theorem LieAlgebraOf.neg_zero_eq
    {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] :
    -(LieAlgebraOf.zero G) = LieAlgebraOf.zero G := by
  change (⟨fun i => -(0 : ℝ)⟩ : LieAlgebraOf G) =
    ⟨fun _ => 0⟩
  congr 1; funext _; ring

private theorem LieAlgebraOf.add_zero_eq
    {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (a : LieAlgebraOf G) :
    a + LieAlgebraOf.zero G = a := by
  change (⟨fun i => a.coords i + 0⟩
    : LieAlgebraOf G) = a
  cases a; congr 1; funext i; ring

private theorem LieAlgebraOf.zero_add_eq
    {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] :
    LieAlgebraOf.zero G + LieAlgebraOf.zero G =
      LieAlgebraOf.zero G := by
  change (⟨fun i => (0 : ℝ) + 0⟩
    : LieAlgebraOf G) = ⟨fun _ => 0⟩
  congr 1; funext _; ring

/-- **Axiomatic placeholder Prop** asserting smoothness of a Lie-algebra-valued
    2-form. Opaque (not defeq to `True`), so constructors cannot discharge it
    with `trivial`. The associated placeholder axiom
    `LieAlgValued2FormIsSmooth.placeholder` furnishes proofs for the current
    placeholder TangentData/LieAlgebraOf framework. When Mathlib's smooth
    manifold infrastructure (SmoothManifoldWithCorners, TangentBundle,
    ContMDiff) is wired into these types, unfold this `opaque` into
    `Smooth (fun p u v => apply p u v)` and replace the axiom with a proof.

    **Iter-20 (session 346) negative-finding audit.** Reviewed against
    the iter-19 structural-typing pattern. The pattern *does not apply*
    here: this axiom's conclusion is an opaque Prop with **no inner
    structure** (no existential, conjunction, or universal to project).
    Mirrors the negative finding for `LieAlgValued1FormIsSmooth`
    (Connection.lean) and `LieGroupRepIsSmooth` (Representations.lean):
    placeholder TangentData/LieAlgebraOf has no Mathlib smooth-manifold
    infrastructure to ride.

    Concrete Property candidates that fail the honesty test:

    * `Continuous (fun p => apply p)` — codomain has no canonical
      topology.
    * `∀ p u, apply p u ⟨p, fun _ => 0⟩ = LieAlgebraOf.zero G` —
      non-vacuous but is **antisymmetry-at-zero**, not smoothness;
      already enforced via the structure's `antisymm` field. Calling it
      `IsSmoothProperty` would be structural mislabeling.
    * `∃ (ts : TopologicalSpace _), ...` — vacuously true via the
      indiscrete topology.

    The opaque + axiom shape is therefore the **honest expression**.
    See `.planning/lie_smoothness_retirement_plan.md` for the
    multi-session retirement path (re-type TangentData / LieAlgebraOf
    via Mathlib's `TangentSpace` once a smooth atlas on P and G is
    wired in). -/
opaque LieAlgValued2FormIsSmooth
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P : Type*) [TopologicalSpace P]
    (_apply : P → TangentData P → TangentData P → LieAlgebraOf G) : Prop

/-- **Axiom** providing the placeholder proof of
    `LieAlgValued2FormIsSmooth`. Treated as Mathlib debt: replace with a
    real smoothness proof when manifold infrastructure arrives.

    **Iter-20 (session 346) audit.** Preserved as-is; the opaque +
    axiom shape is the honest minimum after the negative finding. See
    the `LieAlgValued2FormIsSmooth` opaque docstring for the rejected
    Property candidates. -/
axiom LieAlgValued2FormIsSmooth.placeholder
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P]
    (apply : P → TangentData P → TangentData P → LieAlgebraOf G) :
    LieAlgValued2FormIsSmooth G P apply

/-- A Lie-algebra-valued 2-form on P.
    This is a section of Λ²(T*P) ⊗ 𝔤.
    In local coordinates: F = (1/2) F_μν dx^μ ∧ dx^ν where F_μν ∈ 𝔤. -/
@[nolint vacuousDecl]
structure LieAlgValued2Form
    (G : Type*) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (P : Type*) [TopologicalSpace P] where
  /-- Evaluation on two tangent vectors (antisymmetric in u, v) -/
  apply : ∀ (_p : P), TangentData P → TangentData P → LieAlgebraOf G
  /-- Antisymmetry: F(p)(u, v) = -F(p)(v, u) for all p, u, v.
      This is the defining property of a 2-form. -/
  antisymm : ∀ (p : P) (u v : TangentData P),
    apply p u v = -(apply p v u)
  /-- Additivity in the first argument (at the coordinate level).
      Together with antisymmetry, this implies additivity in both
      arguments. Full bilinearity (scalar homogeneity) requires
      SMul ℝ (TangentData P), which is not yet available in the
      placeholder tangent vector framework.
      TODO: Upgrade to full ℝ-bilinearity once TangentData carries
      Module ℝ structure. -/
  bilinear_left : ∀ (p : P) (u₁ u₂ v : TangentData P),
    apply p ⟨u₁.basePoint, fun i => u₁.coords i + u₂.coords i⟩ v
    = apply p u₁ v + apply p u₂ v
  /-- Smoothness of the 2-form.
      Encoded as the opaque placeholder Prop `LieAlgValued2FormIsSmooth`.
      Proofs are furnished by the named axiom
      `LieAlgValued2FormIsSmooth.placeholder`; replaced with a real
      smoothness proof when Mathlib's manifold infrastructure is wired
      into TangentData/LieAlgebraOf. -/
  smooth : LieAlgValued2FormIsSmooth G P apply

/-- Placeholder Lie bracket on 𝔤.

    The Lie bracket [X, Y] is the fundamental operation of a Lie algebra.
    For matrix Lie algebras, [X, Y] = XY - YX (matrix commutator).
    This placeholder returns zero (consistent with the abelian/U(1) case).

    Session 453: the genuine non-abelian bracket is now available below as
    `GaugeLieAlgebra.bracketSC` (structure-constant form, with bilinearity /
    alternating / skew proven) and `GaugeLieAlgebra.su2Bracket` (the `su(2)`
    instance, with the Jacobi identity `su2_jacobi` and a proven *non-zero*
    commutator `su2Bracket_ne_zero`). Wiring the genuine bracket into
    `CurvatureForm` additionally requires the exterior-derivative `dω` term —
    see the `GaugeLieAlgebra` section's honest scope note.

    TODO: Replace this placeholder with `GaugeLieAlgebra.bracketSC` once
    `LieAlgebraOf G` is re-typed onto `Fin n → ℝ` carrying structure constants. -/
def LieAlgebraOf.bracket {G : Type*} [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (_X _Y : LieAlgebraOf G) : LieAlgebraOf G :=
  LieAlgebraOf.zero G

/-- The zero Lie-algebra-valued 2-form. -/
def LieAlgValued2Form.zero (G : Type*) [Group G] [TopologicalSpace G]
    [IsTopologicalGroup G] (P : Type*) [TopologicalSpace P] :
    LieAlgValued2Form G P :=
  { apply := fun _ _ _ => LieAlgebraOf.zero G
    antisymm := fun _ _ _ =>
      (LieAlgebraOf.neg_zero_eq).symm
    bilinear_left := fun _ _ _ _ =>
      (LieAlgebraOf.zero_add_eq).symm
    smooth := LieAlgValued2FormIsSmooth.placeholder _ }

instance {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P : Type*} [TopologicalSpace P] :
    Neg (LieAlgValued2Form G P) :=
  ⟨fun F => { apply := fun p u v => -(F.apply p u v)
              antisymm := fun p u v => by
                simp only [F.antisymm p u v]
              bilinear_left := fun p u₁ u₂ v => by
                rw [F.bilinear_left]
                exact LieAlgebraOf.neg_add_rev _ _
              smooth := LieAlgValued2FormIsSmooth.placeholder _ }⟩

/-!
### The curvature 2-form
-/

/-- The curvature (field strength) 2-form of a connection ω.

    The curvature is defined as F = Dω (exterior covariant derivative of ω),
    or equivalently by the structure equation:
      F(u, v) = dω(u, v) + [ω(u), ω(v)]  for u, v ∈ T_p P

    Only the horizontal components are nontrivial: F(u, v) depends only on
    the horizontal parts of u and v (since F vanishes if either argument is vertical).

    ## Coordinate formula (local gauge potential A = σ*ω on U ⊆ M)
      F_μν = ∂_μ A_ν - ∂_ν A_μ + [A_μ, A_ν]

    For G = U(1): [A_μ, A_ν] = 0 (abelian), so F = dA (Maxwell field strength)
    For G = SU(N): the bracket term is the non-abelian self-interaction -/
def CurvatureForm
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) : LieAlgValued2Form G P where
  apply := fun p u v =>
    -- Structure equation: F(u,v) = dω(u,v) + [ω(u), ω(v)]
    -- The dω term requires the exterior derivative on g-valued 1-forms,
    -- which in turn needs the full smooth manifold and differential forms
    -- infrastructure. We include only the bracket term [ω(u), ω(v)] here;
    -- the dω contribution is zero in the placeholder (abelian-like) setting.
    -- For G = U(1), [ω(u), ω(v)] = 0 anyway and F = dA exactly.
    -- TODO: Add dω term once exterior derivative on g-valued forms is available.
    LieAlgebraOf.bracket (ω.form.apply p u) (ω.form.apply p v)
  antisymm := fun p u v => by
    -- [ω(u), ω(v)] = -[ω(v), ω(u)] because the Lie bracket is
    -- antisymmetric. In the placeholder, bracket returns zero.
    show LieAlgebraOf.bracket _ _ = -(LieAlgebraOf.bracket _ _)
    simp only [LieAlgebraOf.bracket]
    exact LieAlgebraOf.neg_zero_eq.symm
  bilinear_left := fun p u₁ u₂ v => by
    -- In the placeholder framework, bracket always returns zero.
    show LieAlgebraOf.bracket _ _ =
      LieAlgebraOf.bracket _ _ + LieAlgebraOf.bracket _ _
    simp only [LieAlgebraOf.bracket]
    exact LieAlgebraOf.zero_add_eq.symm
  smooth := LieAlgValued2FormIsSmooth.placeholder _

/-- The curvature form is horizontal: F(u, v) = 0 if v is vertical.

    A tangent vector v is vertical if it lies in the kernel of dπ, i.e.,
    v = ξ_P(p) for some ξ ∈ 𝔤 (a fundamental vector field).

    ## Proof sketch (the FUTURE proof, not the current one)
    If v is vertical, ω(v) = ξ ∈ 𝔤 (by the reproduction axiom).
    The vertical component contributes only to the [ω, ω] term, but
    by the structure equation and reproduction axiom, these cancel.

    **Placeholder status (PLACEHOLDER_TRIVIAL).** What is actually proved
    below is weaker than the sketch, and the gap is definitional:
    `LieAlgebraOf.bracket` returns `zero`, so `CurvatureForm` is identically
    zero and the conclusion holds *by construction* for every `u`, `v` —
    the verticality hypothesis `hv` is unused. Horizontality is therefore
    not yet witnessed; it becomes contentful only when the placeholder layer
    (bracket, dω) is replaced per the YM construction charter.
    Disclosure moved from the tactic block to the docstring, audit
    2026-07-28: a reader who cites this theorem reads the statement and the
    docstring, never the proof body. -/
theorem CurvatureForm.is_horizontal
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (p : P)
    (u : TangentData P) (v : TangentData P)
    (hv : v ∈ ConnectionForm.verticalSpace (PB := PB) p) :
    (CurvatureForm PB ω).apply p u v = LieAlgebraOf.zero G := by
  -- In the placeholder framework, the curvature is defined by the structure equation:
  --   F(u, v) = [ω(u), ω(v)]   (the dω term is zero in the abelian placeholder)
  -- The Lie bracket placeholder always returns zero: bracket X Y = 0 ∈ 𝔤.
  -- Therefore F(u, v) = 0 regardless of whether v is vertical or not.
  -- In the full theory: if v is vertical then ω(v) = ξ ∈ 𝔤 (reproduction axiom),
  -- and the dω and [ω, ω] contributions cancel for vertical arguments.
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Proposition II.5.1
  simp only [CurvatureForm, LieAlgebraOf.bracket]

/-- The curvature is G-equivariant: R_g* F = Ad(g⁻¹) ∘ F.
    This is the global version of the gauge transformation law
    for the field strength.

    In the placeholder framework, the pushforward R_g* of a tangent vector v at p
    is represented as a tangent vector at g • p with the same coordinates
    (matching the convention in ConnectionForm.equivariant). -/
theorem CurvatureForm.equivariant
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) (g : G) (p : P)
    (u v : TangentData P) :
    (CurvatureForm PB ω).apply (g • p) ⟨g • p, u.coords⟩ ⟨g • p, v.coords⟩ =
      adjointAction G g⁻¹ ((CurvatureForm PB ω).apply p u v) := by
  -- In the full theory, this follows from:
  --   F(g·p)(R_g u, R_g v)
  --     = [ω(g·p)(R_g u), ω(g·p)(R_g v)]        (structure equation, abelian approx)
  --     = [Ad(g⁻¹)(ω(p)(u)), Ad(g⁻¹)(ω(p)(v))]  (equivariance of ω)
  --     = Ad(g⁻¹)([ω(p)(u), ω(p)(v)])            (Ad is a Lie algebra homomorphism)
  --     = Ad(g⁻¹)(F(p)(u,v))
  -- In the placeholder framework:
  --   LHS = bracket _ _ = zero   (bracket always returns zero)
  --   RHS = adjointAction g⁻¹ (bracket _ _) = adjointAction g⁻¹ zero = zero
  --         (adjointAction is the identity map in the placeholder)
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. II
  simp only [CurvatureForm, LieAlgebraOf.bracket, adjointAction]

/-!
### Local field strength
-/

open Classical in
/-- The local field strength tensor F_U = σ*F obtained by pulling back the curvature
    via a local section σ : U → P. At points outside U, the form is zero.

    The pushforward of tangent vectors from M to P uses the section's differential:
    for v ∈ T_x M, dσ(v) ∈ T_{σ(x)} P has the same coordinate representation. -/
noncomputable def localFieldStrength
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (U : Set M)
    (σ : PrincipalBundle.LocalSection PB U) :
    LieAlgValued2Form G M :=
  { apply := fun x u v =>
      if hx : x ∈ U then
        (CurvatureForm PB ω).apply (σ.toFun x hx)
          ⟨σ.toFun x hx, u.coords⟩
          ⟨σ.toFun x hx, v.coords⟩
      else LieAlgebraOf.zero G
    antisymm := fun x u v => by
      -- Follows from CurvatureForm.antisymm in the hx : x ∈ U case,
      -- and from 0 = -0 in the else case.
      split
      · next hx =>
        exact (CurvatureForm PB ω).antisymm (σ.toFun x hx)
          ⟨σ.toFun x hx, u.coords⟩ ⟨σ.toFun x hx, v.coords⟩
      · next hx =>
        exact (LieAlgebraOf.neg_zero_eq).symm
    bilinear_left := fun x u₁ u₂ v => by
      -- Follows from CurvatureForm.bilinear_left in the hx : x ∈ U case,
      -- and from 0 = 0 + 0 in the else case.
      split
      · next hx =>
        exact (CurvatureForm PB ω).bilinear_left (σ.toFun x hx)
          ⟨σ.toFun x hx, u₁.coords⟩ ⟨σ.toFun x hx, u₂.coords⟩
          ⟨σ.toFun x hx, v.coords⟩
      · next hx =>
        exact (LieAlgebraOf.zero_add_eq).symm
    smooth := LieAlgValued2FormIsSmooth.placeholder _ }

/-- The local field strength includes the Lie bracket of the gauge potential.
    The full structure equation F = dA + [A, A] requires the exterior derivative.
    This states the [A, A] contribution: for x in U and tangent vectors u, v,
    the field strength decomposes as an exterior derivative part plus the
    Lie bracket [A(u), A(v)] of the gauge potential. -/
theorem localFieldStrength_eq_dA_plus_AwedgeA
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (U : Set M)
    (σ : PrincipalBundle.LocalSection PB U) :
    ∃ (dA : M → TangentData M → TangentData M → LieAlgebraOf G),
      ∀ (x : M) (hx : x ∈ U) (u v : TangentData M),
        (localFieldStrength PB ω U σ).apply x u v =
          dA x u v +
          LieAlgebraOf.bracket
            ((ConnectionForm.localGaugePotential ω U σ).apply x u)
            ((ConnectionForm.localGaugePotential ω U σ).apply x v) := by
  -- In the full theory, pulling back F = dω + [ω, ω] via σ gives F_U = dA + [A, A]
  -- where A = σ*ω is the local gauge potential and dA = σ*(dω) is its exterior derivative.
  -- In the placeholder framework:
  --   - localFieldStrength.apply x u v (for x ∈ U) = bracket _ _ = zero
  --   - localGaugePotential.apply x u (for x ∈ U) = ω.form.apply (σ x) ⟨σ x, u.coords⟩
  --   - bracket (A(u)) (A(v)) = zero (bracket is the zero placeholder)
  -- So we choose dA = fun _ _ _ => LieAlgebraOf.zero G:
  --   zero = zero + zero  ✓
  -- REFERENCE: Nakahara, Geometry, Topology and Physics, Section 10.3
  refine ⟨fun _ _ _ => LieAlgebraOf.zero G, fun x hx u v => ?_⟩
  -- LHS: localFieldStrength.apply x u v (hx : x ∈ U)
  --    = (CurvatureForm PB ω).apply (σ.toFun x hx) ⟨_, u.coords⟩ ⟨_, v.coords⟩
  --    = bracket _ _ = zero
  simp only [localFieldStrength, CurvatureForm, hx, ↓reduceDIte,
             LieAlgebraOf.bracket, LieAlgebraOf.zero_add_eq]

/-!
### The Bianchi identity
-/

/-- The covariant exterior derivative D_ω α of a 𝔤-valued 2-form α.

    D_ω α is defined by projecting arguments to horizontal components before
    applying dα. In coordinates: (D_ω α)(v₁, v₂, v₃) = dα(h(v₁), h(v₂), h(v₃))
    where h is the horizontal projection determined by ω.

    Note: The output should properly be a 𝔤-valued 3-form. We use a 2-form type
    as a placeholder since the 3-form infrastructure is not yet built.

    In the current placeholder framework (abelian bracket, no exterior derivative),
    D_ω always returns the zero form. This is consistent with the Bianchi identity
    D_ω F = 0, which holds for all connections.

    TODO: Upgrade to proper 3-form type and implement using horizontal projection
    and exterior derivative once differential forms infrastructure is available. -/
def covariantExteriorDerivative
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (_ω : ConnectionForm G P M PB)
    (_α : LieAlgValued2Form G P) :
    LieAlgValued2Form G P :=
  -- Placeholder: returns zero (the Bianchi identity D_ω F = 0 is always true).
  -- Full implementation requires:
  --   1. LieAlgValued3Form type (D sends 2-forms to 3-forms)
  --   2. Exterior derivative d on g-valued forms
  --   3. Horizontal projection from the connection
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. II (https://doi.org/10.1002/9781118165584)
  LieAlgValued2Form.zero G P

/-- **The Bianchi identity**: D_ω F_ω = 0.

    The curvature 2-form is always closed with respect to the covariant derivative.

    ## Proof (the FUTURE proof, not the current one)
    D_ω F_ω = D_ω(Dω) = 0 because D_ω² = [F_ω, ·] by the structure equation,
    and D_ω F_ω = [F_ω, F_ω] = 0 by antisymmetry of the Lie bracket together with
    symmetry of the double application.

    In local coordinates: D_[μ F_νρ] = 0 (antisymmetrisation over μ,ν,ρ).
    For G = U(1): this is the homogeneous Maxwell equation dF = 0.

    **Placeholder status (PLACEHOLDER_TRIVIAL).** None of the above is what
    Lean checks. `covariantExteriorDerivative` is *defined* to return
    `LieAlgValued2Form.zero`, so this statement is `zero = zero` and closes
    definitionally — by construction, for any connection, with no structure
    equation, no bracket antisymmetry, and no Jacobi identity involved. The
    Bianchi identity is NOT yet witnessed here; it becomes contentful only
    when `covariantExteriorDerivative` is replaced per the YM construction
    charter (`docs/YANG-MILLS-CONSTRUCTION.md`).

    Disclosure moved from the tactic block to the docstring, audit
    2026-07-28. `detect-construction-tautology.py` names this declaration in
    its own module docstring as the canonical case for why proof-body
    comments do not count as disclosure: a reader who cites a theorem reads
    its statement and its docstring, and this docstring previously presented
    a complete proof of a theorem that had not been proved. -/
theorem bianchi_identity_bundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB) :
    covariantExteriorDerivative PB ω (CurvatureForm PB ω) =
      LieAlgValued2Form.zero G P := by
  -- In the placeholder framework, covariantExteriorDerivative returns zero by definition.
  -- The full proof uses: D_ω² = [F_ω, ·] by the structure equation,
  -- and D_ω F_ω = [F_ω, F_ω] = 0 by antisymmetry of the bracket + Jacobi identity.
  -- REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.5.4
  rfl

/-!
### Yang-Mills action and equations of motion
-/

-- The Yang-Mills action functional.
--
-- For a connection A on a principal G-bundle over a compact Riemannian manifold (M, g):
--   S_YM[A] = (1/2) integral_M ||F_A||^2 dvol_g
--
-- where ||F||^2 = -Tr(F /\ *F) using the Killing form on g and Hodge star on M.
--
-- Conventions:
-- We use the "mathematical" convention S = (1/2) integral ||F||^2.
-- The physics convention adds a coupling constant: S = (1/4g^2) integral Tr(F_{mu nu} F^{mu nu}).
--
-- Key properties:
-- - S_YM[A] >= 0 (non-negative)
-- - S_YM[A] = 0 iff A is flat (F = 0) -- but on many manifolds, flat implies trivial
-- - The topological lower bound: S_YM[A] >= 8 pi^2 |k| where k = c_2(P) in Z is the
--   instanton number (Chern class)

/-- Placeholder type for a Riemannian metric on M.
    A Riemannian metric assigns a positive-definite inner product to each
    tangent space. We represent it as a bilinear form on coordinate tuples. -/
def RiemannianMetricPlaceholder (_M : Type*) : Type :=
  (ℕ → ℝ) → (ℕ → ℝ) → ℝ

/-- Placeholder type for a Killing form on the Lie algebra.
    The Killing form B : 𝔤 × 𝔤 → ℝ is the trace form B(X,Y) = Tr(ad(X) ∘ ad(Y)).
    For compact simple groups, B is negative definite. -/
def KillingFormPlaceholder (_G : Type*) [Group _G]
    [TopologicalSpace _G] [IsTopologicalGroup _G] : Type :=
  (ℕ → ℝ) → (ℕ → ℝ) → ℝ

/-- Placeholder Hodge star on 𝔤-valued 2-forms.

    The full Hodge star ⋆ : Ω²(P; 𝔤) → Ω²(P; 𝔤) acts on the form indices
    using the Riemannian metric while carrying the Lie algebra index unchanged:
      (⋆F)_μν = (1/2) ε_μνρσ g^{ρα} g^{σβ} F_αβ

    In 4 dimensions, ⋆² = id on 2-forms (with Euclidean signature), so
    ⋆ has eigenvalues ±1, splitting Ω² = Ω⁺ ⊕ Ω⁻ (self-dual / anti-self-dual).

    This placeholder returns the identity (⋆ = id), which corresponds to the
    self-dual case. The full implementation requires the Riemannian metric,
    volume form, and differential forms infrastructure from HodgeStar.lean.

    TODO: Replace with genuine Hodge star using the metric once differential
    forms infrastructure is available. -/
def hodgeStarLieAlg2Form
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (_PB : PrincipalBundle G P M)
    (_g_metric : RiemannianMetricPlaceholder M) :
    LieAlgValued2Form G P → LieAlgValued2Form G P :=
  -- Placeholder: identity map (every 2-form is "self-dual")
  -- REFERENCE: Nakahara, Ch. 7.9
  id

/-- The Yang-Mills action functional S[A] = (1/2) ∫_M Tr(F_A ∧ ⋆F_A).

    The full Yang-Mills action requires:
    1. The curvature F_A of the connection
    2. The Hodge star ⋆ determined by the Riemannian metric on M
    3. The Killing form Tr on 𝔤 (negative definite for compact simple G)
    4. Integration over M with the Riemannian volume form

    Properties:
    - S_YM[A] ≥ 0 (non-negative, since -Tr is positive definite for compact G)
    - S_YM[A] = 0 iff A is flat (F_A = 0)
    - Gauge invariant: S_YM[A^g] = S_YM[A]
    - Critical points are Yang-Mills connections (D_A ⋆F_A = 0)

    This placeholder returns 0. The full implementation requires integration
    on manifolds, which depends on measure theory + differential forms.

    TODO: Implement using integration over M once measure and volume form
    infrastructure is available.
    REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2 -/
def yangMillsActionBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (_g_metric : RiemannianMetricPlaceholder M)
    (_killingForm : KillingFormPlaceholder G)
    (_ω : ConnectionForm G P M PB) : ℝ :=
  -- Placeholder: returns 0 (flat connection action value).
  -- The full definition is S = (1/2) ∫_M -Tr(F ∧ ⋆F) dvol_g ≥ 0.
  -- Returns 0 because:
  --   1. Integration on manifolds is not yet available
  --   2. The Killing form pairing is not yet implemented
  --   3. The Hodge star is a placeholder
  -- This is consistent with the flat connection case (F = 0 ⟹ S = 0).
  0

/-- The Yang-Mills equation: D_A ⋆F_A = 0.

    A connection satisfies the Yang-Mills equation if the covariant exterior
    derivative of the Hodge dual of its curvature vanishes. This is the
    Euler-Lagrange equation for the Yang-Mills action S[A] = ∫ Tr(F ∧ ⋆F). -/
def IsYangMillsBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M)
    (_killingForm : KillingFormPlaceholder G) : Prop :=
  covariantExteriorDerivative PB ω
    (hodgeStarLieAlg2Form PB g_metric (CurvatureForm PB ω)) =
    LieAlgValued2Form.zero G P

/-- A self-dual connection (instanton): ⋆F = F.

    Self-dual connections are absolute minima of the Yang-Mills action
    in each topological sector, saturating the Bogomolny bound
    S_YM ≥ 8π²|k| where k is the instanton number (second Chern class).
    In 4D Euclidean space, ⋆² = 1 on 2-forms, so ⋆ has eigenvalues ±1.
    Self-dual connections have F in the +1 eigenspace. -/
def IsSelfDualBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) : Prop :=
  hodgeStarLieAlg2Form PB g_metric (CurvatureForm PB ω) = CurvatureForm PB ω

/-- Anti-self-dual connection: ⋆F = -F.

    Anti-self-dual connections are also absolute minima of the Yang-Mills
    action (in topological sectors with negative instanton number k < 0).
    They have F in the -1 eigenspace of ⋆. -/
def IsAntiSelfDualBundle
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) : Prop :=
  hodgeStarLieAlg2Form PB g_metric (CurvatureForm PB ω) = -(CurvatureForm PB ω)

-- PLACEHOLDER_TRIVIAL: trivially true for ANY connection under the placeholder
-- framework (covariantExteriorDerivative ≡ 0); the self-duality hypothesis is
-- unused. Machine-greppable tag — see the module docstring. (session 646 audit)
/-- **Instantons are Yang-Mills connections.**

    If ⋆F = F (self-duality), then D_A ⋆F = D_A F = 0 by the Bianchi identity.
    This is the fundamental reason why instantons are important: they are
    automatic solutions of the Yang-Mills equations in each topological sector.

    **Placeholder status (PLACEHOLDER_TRIVIAL).** In the current placeholder
    framework `covariantExteriorDerivative` is identically zero, so
    `IsYangMillsBundle` holds for ANY connection and the self-duality
    hypothesis `_hsd` is unused. This is NOT yet a genuine instanton theorem;
    it becomes contentful only when the placeholder layer (bracket, Hodge
    star, covariant derivative) is replaced per the YM construction charter. -/
theorem selfDual_is_yangMills
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) (killingForm : KillingFormPlaceholder G)
    (_hsd : IsSelfDualBundle PB ω g_metric) :
    IsYangMillsBundle PB ω g_metric killingForm := by
  -- Proof sketch (valid for full implementation):
  --   1. Unfold: IsYangMillsBundle is D_A(⋆F) = 0, IsSelfDualBundle is ⋆F = F
  --   2. Rewrite ⋆F → F using self-duality
  --   3. Apply Bianchi identity: D_A F = 0
  -- In the placeholder framework, covariantExteriorDerivative always returns zero,
  -- so IsYangMillsBundle holds trivially for any connection.
  unfold IsYangMillsBundle
  exact bianchi_identity_bundle PB ω

-- PLACEHOLDER_TRIVIAL: trivially true for ANY connection under the placeholder
-- framework (covariantExteriorDerivative ≡ 0); the anti-self-duality hypothesis
-- is unused, and the body is identical to selfDual_is_yangMills. (session 646 audit)
/-- **Anti-instantons are Yang-Mills connections.**

    If ⋆F = -F (anti-self-duality), then D_A ⋆F = D_A(-F) = -D_A F = 0
    by the Bianchi identity. Anti-self-dual connections are absolute minima
    of the Yang-Mills action in topological sectors with negative instanton
    number (k < 0).

    **Placeholder status (PLACEHOLDER_TRIVIAL).** Like `selfDual_is_yangMills`
    (whose proof body this theorem shares verbatim), this holds for ANY
    connection in the placeholder framework — `_hasd` is unused. NOT yet a
    genuine anti-instanton theorem. -/
theorem antiSelfDual_is_yangMills
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) (killingForm : KillingFormPlaceholder G)
    (_hasd : IsAntiSelfDualBundle PB ω g_metric) :
    IsYangMillsBundle PB ω g_metric killingForm := by
  -- Proof sketch (valid for full implementation):
  --   1. Unfold: IsYangMillsBundle is D_A(⋆F) = 0, IsAntiSelfDualBundle is ⋆F = -F
  --   2. Rewrite ⋆F → -F using anti-self-duality
  --   3. D_A(-F) = -D_A(F) by linearity of covariant derivative
  --   4. Apply Bianchi identity: D_A F = 0, so -D_A F = -0 = 0
  -- In the placeholder framework, covariantExteriorDerivative always returns zero,
  -- so IsYangMillsBundle holds trivially for any connection.
  unfold IsYangMillsBundle
  exact bianchi_identity_bundle PB ω

-- PLACEHOLDER_TRIVIAL: yangMillsActionBundle := 0, so the conclusion is 0 ≤ 0
-- (closed by le_refl). No positivity content yet. (session 646 audit)
/-- The Yang-Mills action is non-negative: S_YM[A] >= 0.

    This follows from the fact that the integrand Tr(F /\ *F) is a sum of squares
    (when using the negative-definite Killing form, -Tr gives a positive-definite
    inner product on su(N)).

    **Placeholder status (PLACEHOLDER_TRIVIAL).** In the placeholder framework
    `yangMillsActionBundle` returns 0, so this theorem is the triviality 0 ≤ 0
    and carries no positivity content. The genuine proof requires positivity
    of the Killing form pairing on compact groups plus integration on M. -/
theorem yangMillsAction_nonneg
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (g_metric : RiemannianMetricPlaceholder M) (killingForm : KillingFormPlaceholder G)
    (ω : ConnectionForm G P M PB) :
    0 ≤ yangMillsActionBundle PB g_metric killingForm ω := by
  -- In the full theory: S = (1/2) int_M -Tr(F /\ *F) dvol >= 0 because
  -- -Tr restricted to su(N) is positive definite (compact simple G).
  -- In the placeholder framework, yangMillsActionBundle := 0, so 0 <= 0.
  -- REFERENCE: Donaldson & Kronheimer, Geometry of Four-Manifolds, Ch. 2
  unfold yangMillsActionBundle; exact le_refl 0

/-!
### Topological charge and the Bogomolny bound
-/

/-- The second Chern number (instanton number, topological charge) of a principal
    G-bundle P over a compact oriented 4-manifold M.

    The second Chern number k = c₂(P) ∈ ℤ is a topological invariant that classifies
    principal G-bundles over 4-manifolds. It is computed by the Chern-Weil formula:

      k = (1/8π²) ∫_M Tr(F ∧ F)

    Key properties:
    - k is an integer (integrality of Chern classes)
    - k is independent of the connection (topological invariant)
    - k determines the topological sector of the bundle
    - For SU(2) bundles over S⁴, k ∈ ℤ classifies all bundles (π₃(SU(2)) = ℤ)

    ## Physics context
    - k counts the instanton number of the gauge field configuration
    - The Bogomolny bound relates k to the Yang-Mills action: S ≥ 8π²|k|
    - Self-dual connections (F = ⋆F) have S = 8π²k (k > 0)
    - Anti-self-dual connections (F = -⋆F) have S = -8π²k = 8π²|k| (k < 0)
    - The BPST instanton has k = 1

    TODO: Implement using Chern-Weil theory once differential forms and integration
    on manifolds are available. The definition should satisfy:
    1. Integrality: c₂ ∈ ℤ (not just ℝ)
    2. Independence of connection: c₂(P, ω₁) = c₂(P, ω₂)
    3. Chern-Weil formula: c₂ = (1/8π²) ∫ Tr(F ∧ F)

    REFERENCE: Milnor & Stasheff, Characteristic Classes;
               Donaldson & Kronheimer, Ch. 2 -/
def secondChernNumber
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (_PB : PrincipalBundle G P M)
    (_ω : ConnectionForm G P M _PB)
    (_g_metric : RiemannianMetricPlaceholder M)
    (_killingForm : KillingFormPlaceholder G) : ℤ :=
  -- In the placeholder framework, the curvature F is identically zero:
  -- CurvatureForm is defined via [ω(u), ω(v)] and the Lie bracket placeholder
  -- always returns zero (abelian-like case), and there is no dω term.
  -- The Chern-Weil formula k = (1/8π²) ∫_M Tr(F ∧ F) with F = 0 gives k = 0.
  -- This is mathematically correct: a flat connection on a trivial bundle has c₂ = 0.
  --
  -- The full implementation (once curvature is non-trivial) should compute via
  -- the Chern-Weil formula and prove integrality using de Rham / Čech cohomology.
  -- REFERENCE: Milnor & Stasheff, Characteristic Classes; Donaldson & Kronheimer, Ch. 2
  0

-- PLACEHOLDER_TRIVIAL: secondChernNumber := 0 and yangMillsActionBundle := 0,
-- so the bound reduces to 0 ≤ 0. No Chern-Weil content yet. (session 646 audit)
/-- **The topological lower bound (Bogomolny bound):**
    S_YM[A] >= 8π²|c₂(P)|.

    The Yang-Mills action of any connection on a principal G-bundle over a compact
    oriented Riemannian 4-manifold is bounded below by the absolute value of the
    second Chern number times 8π².

    ## Proof sketch (for full implementation)
    1. Decompose F = F⁺ + F⁻ into self-dual and anti-self-dual parts (Hodge ⋆²=1 on Ω²)
    2. The YM action decomposes: ‖F‖² = ‖F⁺‖² + ‖F⁻‖² (orthogonality of Ω⁺ ⊕ Ω⁻)
    3. The topological charge is: 8π²k = ‖F⁺‖² - ‖F⁻‖² (Chern-Weil)
    4. Therefore: ‖F‖² = ‖F⁺‖² + ‖F⁻‖² ≥ |‖F⁺‖² - ‖F⁻‖²| = 8π²|k|
    5. Equality (saturation) iff F⁻ = 0 (self-dual, k > 0) or F⁺ = 0 (anti-self-dual, k < 0)

    ## Physics context
    - This is why instantons (F = ⋆F) are absolute minima in each topological sector
    - The bound is saturated by (anti-)self-dual connections
    - For SU(2) on S⁴: the BPST instanton has k=1, S = 8π²

    **Placeholder status (PLACEHOLDER_TRIVIAL).** In the placeholder framework
    `secondChernNumber := 0` and `yangMillsActionBundle := 0`, so the bound
    reduces to 0 ≤ 0 and is closed by `simp`. No Chern-Weil or Hodge
    decomposition content yet — the proof sketch above describes the future
    genuine proof, not the current one.

    REFERENCE: Atiyah-Hitchin-Singer 1978; Donaldson & Kronheimer, Ch. 2 -/
theorem yangMills_topological_bound
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
    (PB : PrincipalBundle G P M)
    (ω : ConnectionForm G P M PB)
    (g_metric : RiemannianMetricPlaceholder M) (killingForm : KillingFormPlaceholder G) :
    8 * Real.pi ^ 2 * |(secondChernNumber PB ω g_metric killingForm : ℤ)| ≤
      yangMillsActionBundle PB g_metric killingForm ω := by
  -- In the placeholder framework:
  --   secondChernNumber = 0 (flat connection on trivial bundle)
  --   yangMillsActionBundle = 0 (placeholder)
  -- So the bound reduces to 8 * π² * |0| ≤ 0, i.e. 0 ≤ 0.
  --
  -- The full proof (once infrastructure is non-placeholder) requires:
  --   1. Hodge decomposition F = F⁺ + F⁻
  --   2. ‖F‖² = ‖F⁺‖² + ‖F⁻‖² (orthogonality of Ω⁺ ⊕ Ω⁻)
  --   3. 8π²k = ‖F⁺‖² - ‖F⁻‖² (Chern-Weil)
  --   4. ‖F‖² ≥ |‖F⁺‖² - ‖F⁻‖²| = 8π²|k|
  -- REFERENCE: Atiyah-Hitchin-Singer 1978; Donaldson & Kronheimer, Ch. 2
  simp only [secondChernNumber, yangMillsActionBundle, Int.cast_zero, abs_zero, mul_zero, le_refl]

/-!
### Genuine non-abelian structure-constant Lie bracket (session 453)

The `LieAlgebraOf.bracket` above is a deliberate placeholder returning zero — honest
for the abelian/U(1) case but content-free for non-abelian gauge groups, where the
`[A, A]` self-interaction term of the field strength `F = dA + [A, A]` is precisely
what makes Yang-Mills theory non-trivial (gluon self-coupling, confinement).

This section builds the **genuine** non-abelian Lie bracket as honest, kernel-checked,
finite-dimensional mathematics. A Lie algebra of dimension `n` is presented by its
structure constants `f a b c` in a fixed basis `{e_a}`, with
`[e_b, e_c] = Σ_a f a b c • e_a`. The bracket of arbitrary elements is the bilinear
extension. We prove additivity, the alternating property `[X,X] = 0`, and skew
symmetry `[X,Y] = -[Y,X]` generically from antisymmetry of the structure constants,
then instantiate the genuine `su(2)` algebra (the weak-force gauge algebra, `≅ so(3)`)
via the Levi-Civita symbol and prove its Jacobi identity and a *non-zero* bracket
`[e₀, e₁] = e₂` — the explicit refutation of "the bracket is always zero".

**Honest scope note.** This section provides the genuine bracket. `CurvatureForm`
above still uses the placeholder zero bracket: wiring the genuine bracket into the
curvature requires *also* the exterior-derivative term `dω` — without it the
`CurvatureForm.is_horizontal` theorem genuinely fails (it currently holds only
because `F ≡ 0`). That wiring is Charter-layer work (the in-house exterior derivative
on 𝔤-valued forms). This section is the first genuine brick: the non-abelian bracket
the curvature's `[A,A]` term will eventually consume.

REFERENCE: Kobayashi & Nomizu, Vol. I, Ch. II (structure equation);
           Nakahara §10.3 (`F^a = dA^a + f^{abc} A^b ∧ A^c`).
-/

namespace GaugeLieAlgebra

variable {n : ℕ}

/-- Structure constants of an `n`-dimensional Lie algebra in a fixed basis:
    `f a b c` is the `e_a`-coefficient of `[e_b, e_c]`, so
    `[e_b, e_c] = Σ_a f a b c • e_a`. -/
abbrev StructureConstants (n : ℕ) : Type := Fin n → Fin n → Fin n → ℝ

/-- The genuine non-abelian Lie bracket determined by structure constants `f`.
    An element of the Lie algebra is a coordinate tuple `X : Fin n → ℝ`, and
      `[X, Y]^a = Σ_b Σ_c f a b c · X^b · Y^c`.
    This is the bilinear extension of `[e_b, e_c] = Σ_a f a b c • e_a`. Unlike the
    `LieAlgebraOf.bracket` placeholder, this returns genuinely non-zero values
    whenever `f` and the inputs are non-trivial (see `su2Bracket_e0_e1`). -/
def bracketSC (f : StructureConstants n) (X Y : Fin n → ℝ) : Fin n → ℝ :=
  fun a => ∑ b : Fin n, ∑ c : Fin n, f a b c * X b * Y c

/-- The structure-constant bracket is additive in its left argument. -/
theorem bracketSC_add_left (f : StructureConstants n) (X₁ X₂ Y : Fin n → ℝ) :
    bracketSC f (X₁ + X₂) Y = bracketSC f X₁ Y + bracketSC f X₂ Y := by
  funext a
  simp only [bracketSC, Pi.add_apply]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun c _ => ?_
  ring

/-- The structure-constant bracket is additive in its right argument. -/
theorem bracketSC_add_right (f : StructureConstants n) (X Y₁ Y₂ : Fin n → ℝ) :
    bracketSC f X (Y₁ + Y₂) = bracketSC f X Y₁ + bracketSC f X Y₂ := by
  funext a
  simp only [bracketSC, Pi.add_apply]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun c _ => ?_
  ring

/-- The structure-constant bracket is homogeneous in its left argument. -/
theorem bracketSC_smul_left (f : StructureConstants n) (r : ℝ) (X Y : Fin n → ℝ) :
    bracketSC f (r • X) Y = r • bracketSC f X Y := by
  funext a
  simp only [bracketSC, Pi.smul_apply, smul_eq_mul]
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun c _ => ?_
  ring

/-- The structure-constant bracket is homogeneous in its right argument. -/
theorem bracketSC_smul_right (f : StructureConstants n) (r : ℝ) (X Y : Fin n → ℝ) :
    bracketSC f X (r • Y) = r • bracketSC f X Y := by
  funext a
  simp only [bracketSC, Pi.smul_apply, smul_eq_mul]
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun c _ => ?_
  ring

/-- The structure-constant bracket negates with its left argument:
    `[-X, Y] = -[X, Y]`. The `r = -1` instance of `bracketSC_smul_left`. -/
theorem bracketSC_neg_left (f : StructureConstants n) (X Y : Fin n → ℝ) :
    bracketSC f (-X) Y = - bracketSC f X Y := by
  have h := bracketSC_smul_left f (-1) X Y
  simp only [neg_one_smul] at h
  exact h

/-- Structure constants are *bracket-antisymmetric* if swapping the two algebra
    slots negates: `f a b c = - f a c b`. This is the structure-constant form of
    the antisymmetry `[e_b, e_c] = -[e_c, e_b]` of a Lie bracket. -/
def IsAntisym (f : StructureConstants n) : Prop :=
  ∀ a b c, f a b c = - f a c b

/-- For bracket-antisymmetric structure constants the bracket is **alternating**:
    `[X, X] = 0`. One of the two defining Lie-algebra axioms. The proof is the
    genuine argument: pairing the `(b,c)` term with the `(c,b)` term, the
    antisymmetry of `f` and commutativity of the scalar product `X^b X^c` make
    each pair cancel. -/
theorem bracketSC_self (f : StructureConstants n) (hf : IsAntisym f) (X : Fin n → ℝ) :
    bracketSC f X X = 0 := by
  funext a
  simp only [bracketSC, Pi.zero_apply]
  have hcomm : (∑ b : Fin n, ∑ c : Fin n, f a b c * X b * X c)
             = ∑ b : Fin n, ∑ c : Fin n, f a c b * X c * X b := Finset.sum_comm
  have hpair : (∑ b : Fin n, ∑ c : Fin n, f a b c * X b * X c)
             + (∑ b : Fin n, ∑ c : Fin n, f a b c * X b * X c) = 0 := by
    nth_rewrite 2 [hcomm]
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_eq_zero fun b _ => ?_
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_eq_zero fun c _ => ?_
    rw [hf a c b]; ring
  linarith [hpair]

/-- For bracket-antisymmetric structure constants the bracket is **skew**:
    `[X, Y] = -[Y, X]`. Together with `bracketSC_self` this is the full
    antisymmetry of a Lie bracket. -/
theorem bracketSC_skew (f : StructureConstants n) (hf : IsAntisym f) (X Y : Fin n → ℝ) :
    bracketSC f X Y = - bracketSC f Y X := by
  funext a
  simp only [bracketSC, Pi.neg_apply]
  have hcomm : (∑ b : Fin n, ∑ c : Fin n, f a b c * Y b * X c)
             = ∑ b : Fin n, ∑ c : Fin n, f a c b * Y c * X b := Finset.sum_comm
  have hpair : (∑ b : Fin n, ∑ c : Fin n, f a b c * X b * Y c)
             + (∑ b : Fin n, ∑ c : Fin n, f a b c * Y b * X c) = 0 := by
    rw [hcomm, ← Finset.sum_add_distrib]
    refine Finset.sum_eq_zero fun b _ => ?_
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_eq_zero fun c _ => ?_
    rw [hf a c b]; ring
  linarith [hpair]

/-- Structure constants satisfy the **Jacobi condition** when, for every quadruple
    of indices, the cyclic sum of paired contractions vanishes:
    `∑ₚ (f a p k · f p i j + f a p i · f p j k + f a p j · f p k i) = 0`.
    This is exactly the structure-constant identity that forces `bracketSC f` to
    obey the Lie-algebra Jacobi identity — the cyclic double bracket
    `[[X,Y],Z] + [[Y,Z],X] + [[Z,X],Y]` collapses to `∑ᵢⱼₖ XᵢYⱼZₖ` times this sum.
    `su2_satisfiesJacobi` exhibits `su(2)`'s Levi-Civita constants as a witness. -/
def SatisfiesJacobi (f : StructureConstants n) : Prop :=
  ∀ a i j k : Fin n,
    ∑ p : Fin n, (f a p k * f p i j + f a p i * f p j k + f a p j * f p k i) = 0

/-! #### The genuine `su(2)` Lie algebra (Levi-Civita structure constants)

`su(2) ≅ so(3)` is the gauge algebra of the weak interaction. Its structure
constants are the Levi-Civita symbol `εⁱʲᵏ`, and the commutation relations
`[Tᵢ, Tⱼ] = εᵢⱼₖ Tₖ` are the genuine non-abelian content that the
`LieAlgebraOf.bracket` placeholder collapses to zero. -/

/-- The Levi-Civita symbol on `Fin 3`, written as a polynomial in the index casts:
    `ε i j k = ((j - i)(k - j)(k - i)) / 2`. Evaluated on `{0,1,2}` this is `+1` on
    cyclic permutations of `(0,1,2)`, `-1` on anticyclic ones, `0` on any repeated
    index — the genuine structure constants of `su(2)`. The polynomial presentation
    makes the antisymmetry a `ring` identity. -/
noncomputable def epsilon : StructureConstants 3 :=
  fun i j k => (((j : ℝ) - (i : ℝ)) * ((k : ℝ) - (j : ℝ)) * ((k : ℝ) - (i : ℝ))) / 2

/-- The Levi-Civita structure constants are bracket-antisymmetric. With the
    polynomial presentation this is a pure `ring` identity — no case analysis. -/
theorem epsilon_isAntisym : IsAntisym epsilon := by
  intro a b c
  simp only [epsilon]
  ring

/-- The Levi-Civita structure constants satisfy the Jacobi condition — `su(2)`'s
    `εⁱʲᵏ` is a genuine Lie-algebra structure-constant system, verified by
    exhausting all `3⁴` index quadruples over `Fin 3`. (`su2_jacobi` proves the
    bracket-level Jacobi identity directly; this is the structure-constant-level
    statement, the form a generic `bracketSC` Jacobi theorem would consume.) -/
theorem su2_satisfiesJacobi : SatisfiesJacobi epsilon := by
  intro a i j k
  fin_cases a <;> fin_cases i <;> fin_cases j <;> fin_cases k <;>
    simp only [epsilon, Fin.sum_univ_three] <;> norm_num

/-- Reindexing helper: a quadruple-nested `Finset.sum` over a common index type
    may be permuted from `(q,k,i,j)` order to `(i,j,k,q)` order. The contraction
    index `q` moves from outermost to innermost. Proved by moving `∑ q` inward
    one binder at a time (`Finset.sum_comm`), then cycling the remaining three
    (`Finset.sum_comm_cycle`). Used by `bracketSC_double_expand`. -/
private theorem sum_reindex4 {m : ℕ} (A : Fin m → Fin m → Fin m → Fin m → ℝ) :
    (∑ q, ∑ k, ∑ i, ∑ j, A q k i j) = ∑ i, ∑ j, ∑ k, ∑ q, A q k i j := by
  rw [Finset.sum_comm]
  rw [show (∑ k, ∑ q, ∑ i, ∑ j, A q k i j)
        = (∑ k, ∑ i, ∑ q, ∑ j, A q k i j) from
      Finset.sum_congr rfl fun k _ => Finset.sum_comm]
  rw [show (∑ k, ∑ i, ∑ q, ∑ j, A q k i j)
        = (∑ k, ∑ i, ∑ j, ∑ q, A q k i j) from
      Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun i _ => Finset.sum_comm]
  rw [Finset.sum_comm_cycle]
  rw [Finset.sum_comm_cycle]

/-- **Double-bracket expansion.** The `a`-component of the nested structure-constant
    bracket `[[U,V],W]` expands into a triple sum over the three element indices
    `(i,j,k)`, weighted by the monomial `Uᵢ Vⱼ Wₖ` and the contracted coefficient
    `∑ₚ f a p k · f p i j`. This is the algebraic core of the Jacobi reduction:
    each cyclic term of `[[X,Y],Z] + [[Y,Z],X] + [[Z,X],Y]` becomes such a triple
    sum, and the three coefficients combine into exactly `SatisfiesJacobi`'s sum. -/
theorem bracketSC_double_expand (f : StructureConstants n) (U V W : Fin n → ℝ)
    (a : Fin n) :
    bracketSC f (bracketSC f U V) W a
      = ∑ i : Fin n, ∑ j : Fin n, ∑ k : Fin n,
          U i * V j * W k * ∑ q : Fin n, f a q k * f q i j := by
  simp only [bracketSC, Finset.sum_mul, Finset.mul_sum]
  rw [sum_reindex4 (fun q k i j => f a q k * (f q i j * U i * V j) * W k)]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ =>
    Finset.sum_congr rfl fun k _ => Finset.sum_congr rfl fun q _ => ?_
  ring

/-- **The structure-constant Jacobi identity.** For any structure constants `f`
    satisfying the `SatisfiesJacobi` condition, the bracket `bracketSC f` obeys the
    Lie-algebra Jacobi identity `[[X,Y],Z] + [[Y,Z],X] + [[Z,X],Y] = 0`.

    This is the generic capstone of the `GaugeLieAlgebra` framework: together with
    `bracketSC_add_left`/`_right`, `bracketSC_smul_*`, `bracketSC_self`, and
    `bracketSC_skew`, it shows that *any* valid structure-constant table mints a
    Lie algebra. `su2_satisfiesJacobi` supplies one witness (`su(2)`'s Levi-Civita
    constants); `su2_jacobi` is the concrete special case `f = epsilon`.

    The proof expands each cyclic double-bracket via `bracketSC_double_expand` into a
    triple sum `∑ᵢⱼₖ XᵢYⱼZₖ · (∑ₚ f a p k · f p i j)`, cyclically reindexes the
    second and third terms (`Finset.sum_comm_cycle`) onto the common monomial
    `XᵢYⱼZₖ`, and finishes with `SatisfiesJacobi f` applied pointwise. -/
theorem bracketSC_jacobi_of_satisfiesJacobi (f : StructureConstants n)
    (hf : SatisfiesJacobi f) (X Y Z : Fin n → ℝ) :
    bracketSC f (bracketSC f X Y) Z
      + bracketSC f (bracketSC f Y Z) X
      + bracketSC f (bracketSC f Z X) Y = 0 := by
  funext a
  simp only [Pi.add_apply, Pi.zero_apply]
  rw [bracketSC_double_expand f X Y Z a, bracketSC_double_expand f Y Z X a,
      bracketSC_double_expand f Z X Y a]
  -- Reindex the Y-Z-X term cyclically onto the common monomial Xᵢ Yⱼ Zₖ.
  have hT2 : (∑ i, ∑ j, ∑ k : Fin n, Y i * Z j * X k * ∑ q, f a q k * f q i j)
      = ∑ i, ∑ j, ∑ k : Fin n, Y j * Z k * X i * ∑ q, f a q i * f q j k :=
    Finset.sum_comm_cycle
  -- Reindex the Z-X-Y term (two cyclic shifts) onto the same monomial.
  have hT3 : (∑ i, ∑ j, ∑ k : Fin n, Z i * X j * Y k * ∑ q, f a q k * f q i j)
      = ∑ i, ∑ j, ∑ k : Fin n, Z k * X i * Y j * ∑ q, f a q j * f q k i := by
    rw [Finset.sum_comm_cycle, Finset.sum_comm_cycle]
  rw [hT2, hT3]
  -- All three terms now sum the same monomial; merge into one triple sum.
  simp only [← Finset.sum_add_distrib]
  refine Finset.sum_eq_zero fun i _ => Finset.sum_eq_zero fun j _ =>
    Finset.sum_eq_zero fun k _ => ?_
  -- The three contracted coefficients are exactly `SatisfiesJacobi f` at (a,i,j,k).
  have hjac : (∑ q, f a q k * f q i j) + (∑ q, f a q i * f q j k)
            + (∑ q, f a q j * f q k i) = 0 := by
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    exact hf a i j k
  linear_combination (X i * Y j * Z k) * hjac

/-- **The Leibniz identity for `bracketSC`** — the Jacobi identity in the form
    Mathlib's `LieRing` typeclass consumes (`leibniz_lie`):
    `[X,[Y,Z]] = [[X,Y],Z] + [Y,[X,Z]]`. Derived generically from
    `bracketSC_jacobi_of_satisfiesJacobi` together with the skew-symmetry
    `bracketSC_skew` and `bracketSC_neg_left`. With the additivity lemmas and
    `bracketSC_self` it discharges every `LieRing` axiom — see `SCCarrier.lieRing`. -/
theorem bracketSC_leibniz (f : StructureConstants n) (ha : IsAntisym f)
    (hf : SatisfiesJacobi f) (X Y Z : Fin n → ℝ) :
    bracketSC f X (bracketSC f Y Z)
      = bracketSC f (bracketSC f X Y) Z + bracketSC f Y (bracketSC f X Z) := by
  have hjac := bracketSC_jacobi_of_satisfiesJacobi f hf X Y Z
  have h1 : bracketSC f X (bracketSC f Y Z)
          = - bracketSC f (bracketSC f Y Z) X :=
    bracketSC_skew f ha X (bracketSC f Y Z)
  have h2 : bracketSC f (bracketSC f Z X) Y
          = bracketSC f Y (bracketSC f X Z) := by
    rw [bracketSC_skew f ha Z X, bracketSC_neg_left,
        bracketSC_skew f ha (bracketSC f X Z) Y, neg_neg]
  rw [h1, ← h2]
  linear_combination -hjac

/-- The genuine **`su(2)` Lie bracket**: the structure-constant bracket for the
    Levi-Civita symbol. -/
noncomputable def su2Bracket (X Y : Fin 3 → ℝ) : Fin 3 → ℝ := bracketSC epsilon X Y

/-- The `su(2)` bracket is alternating: `[X, X] = 0`. -/
theorem su2Bracket_self (X : Fin 3 → ℝ) : su2Bracket X X = 0 :=
  bracketSC_self epsilon epsilon_isAntisym X

/-- The `su(2)` bracket is skew: `[X, Y] = -[Y, X]`. -/
theorem su2Bracket_skew (X Y : Fin 3 → ℝ) : su2Bracket X Y = - su2Bracket Y X :=
  bracketSC_skew epsilon epsilon_isAntisym X Y

/-- Basis vector `e i` of the `su(2)` coordinate space (`1` in slot `i`, `0` else). -/
def e (i : Fin 3) : Fin 3 → ℝ := Pi.single i 1

/-- **Non-zero bracket** `[e₀, e₁] = e₂` — the `su(2)` commutation relation
    `[T₀, T₁] = T₂`. This is the explicit refutation of the "bracket is always
    zero" placeholder. -/
theorem su2Bracket_e0_e1 : su2Bracket (e 0) (e 1) = e 2 := by
  funext a
  fin_cases a <;>
    simp [su2Bracket, bracketSC, e, epsilon, Fin.sum_univ_three, Pi.single_apply] <;>
    norm_num

/-- The `su(2)` bracket is genuinely **non-zero** — directly contradicting the
    `LieAlgebraOf.bracket` placeholder, which returns `0` for every input. -/
theorem su2Bracket_ne_zero : su2Bracket (e 0) (e 1) ≠ 0 := by
  rw [su2Bracket_e0_e1]
  intro h
  have h2 : e 2 2 = (0 : Fin 3 → ℝ) 2 := by rw [h]
  simp [e, Pi.single_apply] at h2

/-- **The Jacobi identity for `su(2)`** — the second defining Lie-algebra axiom:
    `[[X,Y],Z] + [[Y,Z],X] + [[Z,X],Y] = 0`. Proved genuinely by full expansion of
    the structure-constant bracket over `Fin 3` followed by the `ring` decision
    procedure on the resulting polynomial identity in the nine real components.
    Together with `su2Bracket_self` and `su2Bracket_skew`, this confirms
    `su2Bracket` is a genuine Lie bracket. -/
theorem su2_jacobi (X Y Z : Fin 3 → ℝ) :
    su2Bracket (su2Bracket X Y) Z
      + su2Bracket (su2Bracket Y Z) X
      + su2Bracket (su2Bracket Z X) Y = 0 := by
  funext a
  fin_cases a <;>
    simp only [su2Bracket, bracketSC, epsilon, Fin.sum_univ_three, Pi.add_apply,
               Pi.zero_apply] <;>
    norm_num <;>
    ring

/-- **The Leibniz identity for `su(2)`** — the Jacobi identity in the form
    `[X,[Y,Z]] = [[X,Y],Z] + [Y,[X,Z]]` that Mathlib's `LieRing` typeclass uses
    (`leibniz_lie`). Equivalent to `su2_jacobi` given skew-symmetry; proved
    directly here by full `Fin 3` expansion + `ring`, the same shape as
    `su2_jacobi`. -/
theorem su2_leibniz (X Y Z : Fin 3 → ℝ) :
    su2Bracket X (su2Bracket Y Z)
      = su2Bracket (su2Bracket X Y) Z + su2Bracket Y (su2Bracket X Z) := by
  funext a
  fin_cases a <;>
    simp only [su2Bracket, bracketSC, epsilon, Fin.sum_univ_three, Pi.add_apply,
               Pi.zero_apply] <;>
    norm_num <;>
    ring

/-! #### The non-abelian field-strength bracket term

For an `su(2)` gauge potential `A` — four spacetime components `A_μ`, each a
Lie-algebra element — the Yang-Mills field strength is
`F_μν = ∂_μ A_ν - ∂_ν A_μ + [A_μ, A_ν]`. The genuine bracket above supplies the
`[A_μ, A_ν]` self-interaction term — exactly the term the abelian placeholder
`CurvatureForm` erases. (The `∂` term still needs the in-house exterior derivative
on 𝔤-valued forms — Charter-layer; see the `GaugeLieAlgebra` honest scope note.) -/

/-- The Lie-bracket term `[A_μ, A_ν]` of the `su(2)` Yang-Mills field strength,
    for a gauge potential `A : Fin 4 → Fin 3 → ℝ` (four spacetime components, each
    `su(2)`-valued). This is the genuine non-abelian self-interaction term. -/
noncomputable def fieldStrengthBracket (A : Fin 4 → Fin 3 → ℝ) (μ ν : Fin 4) :
    Fin 3 → ℝ :=
  su2Bracket (A μ) (A ν)

/-- The field-strength bracket term is antisymmetric in the spacetime indices:
    `[A_μ, A_ν] = -[A_ν, A_μ]` — the genuine analogue of `F_μν = -F_νμ`. -/
theorem fieldStrengthBracket_antisymm (A : Fin 4 → Fin 3 → ℝ) (μ ν : Fin 4) :
    fieldStrengthBracket A μ ν = - fieldStrengthBracket A ν μ :=
  su2Bracket_skew (A μ) (A ν)

/-- The diagonal field-strength bracket term vanishes: `[A_μ, A_μ] = 0`. -/
theorem fieldStrengthBracket_diag (A : Fin 4 → Fin 3 → ℝ) (μ : Fin 4) :
    fieldStrengthBracket A μ μ = 0 :=
  su2Bracket_self (A μ)

/-- For a genuinely non-abelian gauge potential the field-strength bracket term is
    **non-zero** — the W-boson self-interaction that the abelian placeholder erases.
    Here `A` points along `e₀` in spacetime direction `0` and along `e₁` in
    direction `1`, giving `[A₀, A₁] = [e₀, e₁] = e₂ ≠ 0`. -/
theorem fieldStrengthBracket_ne_zero :
    fieldStrengthBracket (fun μ => if μ = 0 then e 0 else e 1) 0 1 ≠ 0 := by
  have h : fieldStrengthBracket (fun μ => if μ = 0 then e 0 else e 1) 0 1
         = su2Bracket (e 0) (e 1) := by
    simp [fieldStrengthBracket]
  rw [h]
  exact su2Bracket_ne_zero

/-! #### `su(2)` as a Mathlib `LieAlgebra` (session 454)

The theorems above prove `su2Bracket` satisfies every Lie-algebra axiom. This block
bundles them into Mathlib's `LieRing` / `LieAlgebra` typeclasses, so `su(2)` becomes
a first-class Lie algebra carrying the `⁅·,·⁆` notation and the whole Mathlib
Lie-theory API. A dedicated type synonym `Su2` is required: `Fin 3 → ℝ` already
carries the *abelian* `LieRing` (the commutator of the commutative ring ℝ, applied
pointwise), and the genuine non-abelian bracket cannot share that carrier. -/

/-- The `su(2)` Lie-algebra carrier — a type synonym for `Fin 3 → ℝ` that holds the
    genuine non-abelian bracket rather than the inherited abelian one. -/
def Su2 : Type := Fin 3 → ℝ

namespace Su2

instance : AddCommGroup Su2 := inferInstanceAs (AddCommGroup (Fin 3 → ℝ))

noncomputable instance : Module ℝ Su2 := inferInstanceAs (Module ℝ (Fin 3 → ℝ))

/-- The genuine non-abelian `su(2)` bracket, as a `Bracket` instance — this is
    `su2Bracket`, NOT the abelian commutator `Fin 3 → ℝ` would otherwise carry. -/
noncomputable instance : Bracket Su2 Su2 := ⟨su2Bracket⟩

/-- `su(2)` is a Lie ring: the genuine `su2Bracket`, with the four `LieRing`
    axioms discharged by the structure-constant theorems above
    (`bracketSC_add_left` / `_right`, `su2Bracket_self`, `su2_leibniz`). -/
noncomputable instance instLieRing : LieRing Su2 where
  add_lie := bracketSC_add_left epsilon
  lie_add := bracketSC_add_right epsilon
  lie_self := su2Bracket_self
  leibniz_lie := su2_leibniz

/-- `su(2)` is a Lie algebra over ℝ: the bracket is ℝ-bilinear, with `lie_smul`
    discharged by `bracketSC_smul_right`. -/
noncomputable instance instLieAlgebra : LieAlgebra ℝ Su2 where
  lie_smul := bracketSC_smul_right epsilon

/-- Sanity check: the `LieRing` / `LieAlgebra` instances above carry the genuine
    non-abelian `su2Bracket` — not the abelian commutator `Fin 3 → ℝ` would
    otherwise supply. (`instLieRing` and `instLieAlgebra` compiling is itself the
    proof that `su(2)` is a `LieAlgebra ℝ`.) -/
example : (Bracket.bracket : Su2 → Su2 → Su2) = su2Bracket := rfl

end Su2

/-! #### Generic Lie algebra from any structure-constant table (session 457)

`Su2` above bundles *one* structure-constant table (`epsilon`) into Mathlib's
`LieRing` / `LieAlgebra`. The generic Jacobi capstone
`bracketSC_jacobi_of_satisfiesJacobi` and the generic Leibniz identity
`bracketSC_leibniz` make the bundling itself generic: *any* bracket-antisymmetric
`f` satisfying `SatisfiesJacobi` mints a Mathlib Lie algebra. This is the payoff
the s455 journal named — the predicate `SatisfiesJacobi` is the complete
interface between a structure-constant table and a Lie algebra.

`ValidSC` bundles a table with its two proofs, so the Lie-algebra structure on
the carrier is carried by genuine `instance`s — the proofs travel inside the
bundle, leaving no free hypotheses. A dedicated carrier `ValidSC.Carrier` is
required for the same reason `Su2` is: `Fin n → ℝ` already carries the *abelian*
`LieRing`, and the genuine bracket cannot share that carrier. -/

/-- A **valid structure-constant table**: a table `f` bundled with proofs that it
    is bracket-antisymmetric and satisfies the Jacobi condition. Bundling the
    proofs lets the Lie-algebra structure on the carrier be genuine `instance`s. -/
structure ValidSC (n : ℕ) where
  /-- The structure-constant table. -/
  f : StructureConstants n
  /-- The table is bracket-antisymmetric: `f a b c = - f a c b`. -/
  antisym : IsAntisym f
  /-- The table satisfies the structure-constant Jacobi condition. -/
  jacobi : SatisfiesJacobi f

namespace ValidSC

/-- The Lie-algebra carrier of a valid structure-constant table — a type synonym
    for `Fin n → ℝ` holding the genuine non-abelian `bracketSC v.f`. -/
def Carrier {n : ℕ} (_v : ValidSC n) : Type := Fin n → ℝ

instance {n : ℕ} (v : ValidSC n) : AddCommGroup v.Carrier :=
  inferInstanceAs (AddCommGroup (Fin n → ℝ))

noncomputable instance {n : ℕ} (v : ValidSC n) : Module ℝ v.Carrier :=
  inferInstanceAs (Module ℝ (Fin n → ℝ))

/-- The bracket on `v.Carrier` is the genuine structure-constant bracket
    `bracketSC v.f`, NOT the abelian commutator `Fin n → ℝ` would otherwise carry. -/
instance {n : ℕ} (v : ValidSC n) : Bracket v.Carrier v.Carrier :=
  ⟨bracketSC v.f⟩

/-- **Any valid structure-constant table is a Lie ring.** Every `LieRing` axiom is
    discharged by a generic `bracketSC_*` lemma (`bracketSC_add_left`/`_right`,
    `bracketSC_self`, `bracketSC_leibniz`). The bundled proofs `antisym` and
    `jacobi` are exactly the structure-constant interface; this instance is the
    proof the interface is sufficient. -/
noncomputable instance instLieRing {n : ℕ} (v : ValidSC n) : LieRing v.Carrier where
  add_lie := bracketSC_add_left v.f
  lie_add := bracketSC_add_right v.f
  lie_self := bracketSC_self v.f v.antisym
  leibniz_lie := bracketSC_leibniz v.f v.antisym v.jacobi

/-- **... and a Lie algebra over ℝ.** The bracket is ℝ-bilinear (`lie_smul` via
    `bracketSC_smul_right`), completing `v.Carrier` as a Mathlib `LieAlgebra ℝ`. -/
noncomputable instance instLieAlgebra {n : ℕ} (v : ValidSC n) :
    LieAlgebra ℝ v.Carrier where
  lie_smul := bracketSC_smul_right v.f

end ValidSC

/-- `su(2)` as a valid structure-constant table: the Levi-Civita `epsilon` with
    its antisymmetry and Jacobi proofs. -/
noncomputable def su2ValidSC : ValidSC 3 :=
  ⟨epsilon, epsilon_isAntisym, su2_satisfiesJacobi⟩

/-- Sanity check: `su(2)` recovered through the generic construction. Its carrier
    is a `LieAlgebra ℝ` purely by instance resolution — the same `su(2)` as `Su2`,
    obtained from the generic `ValidSC` machine rather than hand-built instances. -/
noncomputable example : LieAlgebra ℝ su2ValidSC.Carrier := inferInstance

/-! #### The genuine `su(3)` Lie algebra — the QCD gauge algebra (session 458)

`su(3)` is the gauge algebra of the strong interaction: the eight gluons are its
generators. In the standard Gell-Mann basis its structure constants are the
totally antisymmetric `f^{abc}` with `f¹²³ = 1`, `f¹⁴⁷ = f²⁴⁶ = f²⁵⁷ = f³⁴⁵ = ½`,
`f¹⁵⁶ = f³⁶⁷ = -½`, `f⁴⁵⁸ = f⁶⁷⁸ = √3/2`.

**Rational basis.** To keep the formalised table free of irrationals — so the
Jacobi identity is decided by pure rational arithmetic — the eighth basis vector
`e₇` (the `T₈` direction, 0-indexed) is rescaled by `√3`. This is a basis change:
it leaves the Lie algebra `su(3)` *unchanged*, and clears every `√3`. In the
rescaled basis the index-7 constants are `±1/2` (where `7` is the output index,
the original `√3/2` divided by `√3`) and `±3/2` (where `7` is a bracket-slot
index, the original `√3/2` multiplied by `√3`). All other constants are
unchanged. The result is a genuine `su(3)` structure-constant table over ℚ ⊂ ℝ.

The table is built by antisymmetrising a "half table" `gm3raw` (one entry per
bracket-slot pair) via `gellMann a b c = gm3raw a b c - gm3raw a c b`, which
makes `IsAntisym gellMann` a one-line `ring` identity. Combined with
`SatisfiesJacobi`, `gellMann` instantiates the generic `ValidSC` machine — the
QCD gauge algebra as a Mathlib `LieAlgebra ℝ`. -/

/-- The upper-triangular half of the `su(3)` structure-constant table: each
    nonzero `f a b c` recorded once, at the `b < c` ordering. The full table
    `gellMann` antisymmetrises this in the bracket slots. Indices are 0-based
    (Lean index `k` ↔ physics Gell-Mann generator `k+1`); the eighth generator
    is rescaled by `√3` so every entry is rational (see the section note). -/
noncomputable def gm3raw : Fin 8 → Fin 8 → Fin 8 → ℝ := fun a b c =>
  match a with
  | 0 => if (b, c) = (1, 2) then 1 else if (b, c) = (3, 6) then 1 / 2 else
         if (b, c) = (4, 5) then -1 / 2 else 0
  | 1 => if (b, c) = (0, 2) then -1 else if (b, c) = (3, 5) then 1 / 2 else
         if (b, c) = (4, 6) then 1 / 2 else 0
  | 2 => if (b, c) = (0, 1) then 1 else if (b, c) = (3, 4) then 1 / 2 else
         if (b, c) = (5, 6) then -1 / 2 else 0
  | 3 => if (b, c) = (0, 6) then -1 / 2 else if (b, c) = (1, 5) then -1 / 2 else
         if (b, c) = (2, 4) then -1 / 2 else if (b, c) = (4, 7) then 3 / 2 else 0
  | 4 => if (b, c) = (0, 5) then 1 / 2 else if (b, c) = (1, 6) then -1 / 2 else
         if (b, c) = (2, 3) then 1 / 2 else if (b, c) = (3, 7) then -3 / 2 else 0
  | 5 => if (b, c) = (0, 4) then -1 / 2 else if (b, c) = (1, 3) then 1 / 2 else
         if (b, c) = (2, 6) then 1 / 2 else if (b, c) = (6, 7) then 3 / 2 else 0
  | 6 => if (b, c) = (0, 3) then 1 / 2 else if (b, c) = (1, 4) then 1 / 2 else
         if (b, c) = (2, 5) then -1 / 2 else if (b, c) = (5, 7) then -3 / 2 else 0
  | 7 => if (b, c) = (3, 4) then 1 / 2 else if (b, c) = (5, 6) then 1 / 2 else 0

/-- The **`su(3)` structure constants** — the Gell-Mann table in the rational
    rescaled-`e₇` basis — recovered from the half table `gm3raw` by
    antisymmetrising in the two bracket slots. -/
noncomputable def gellMann : StructureConstants 8 := fun a b c =>
  gm3raw a b c - gm3raw a c b

/-- The `su(3)` structure constants are bracket-antisymmetric. Immediate from the
    `g a b c - g a c b` antisymmetrised form — a one-line `ring` identity, no
    case analysis. -/
theorem gellMann_isAntisym : IsAntisym gellMann := by
  intro a b c
  simp only [gellMann]
  ring

/-- Basis vector `e8 i` of the `su(3)` coordinate space (`1` in slot `i`, `0`
    elsewhere). -/
def e8 (i : Fin 8) : Fin 8 → ℝ := Pi.single i 1

/-- **`su(3)` commutation relation** `[T₁, T₂] = T₃` (0-indexed `[e₀, e₁] = e₂`)
    — a concrete check that `gellMann` reproduces the Gell-Mann brackets and so
    the structure-constant table is correctly transcribed. -/
theorem gellMann_bracket_e0_e1 : bracketSC gellMann (e8 0) (e8 1) = e8 2 := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **`su(3)` commutation relation** `[T₁, T₃] = -T₂` (0-indexed
    `[e₀, e₂] = -e₁`) — exercises the negative half-table entry
    `gm3raw 1 0 2 = -1`. Pins the second generator's role as the
    output of `[T₁, T₃]`. -/
theorem gellMann_bracket_e0_e2 : bracketSC gellMann (e8 0) (e8 2) = -e8 1 := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **`su(3)` commutation relation** `[T₂, T₃] = T₁` (0-indexed
    `[e₁, e₂] = e₀`) — the cyclic partner of `[e₀, e₁] = e₂`. Together
    these two relations establish the `T₁/T₂/T₃` triple as an `su(2)`
    subalgebra of `su(3)` (the "isospin subgroup"). -/
theorem gellMann_bracket_e1_e2 : bracketSC gellMann (e8 1) (e8 2) = e8 0 := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **`su(3)` non-zero "U-spin" commutator** — the rescaled-basis form
    of `[λ₄, λ₅] = i·(λ₃ + √3 λ₈)`. With `e₇ = √3·λ₈` the rescaled basis
    clears `√3`: `[e₃, e₄] = (1/2)·e₂ + (1/2)·e₇`. Exercises three
    half-table entries (`gm3raw 2 3 4 = 1/2`, `gm3raw 7 3 4 = 1/2`) and
    verifies the U-spin / V-spin double-Cartan structure of `su(3)`. -/
theorem gellMann_bracket_e3_e4 :
    bracketSC gellMann (e8 3) (e8 4) =
      (fun a => if a = 2 then (1 / 2 : ℝ) else if a = 7 then (1 / 2 : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **V-spin partner commutator** `[T₄, √3·T₈] = -(3/2)·T₅`
    (0-indexed `[e₃, e₇] = -(3/2)·e₄`).

    The partner of `gellMann_bracket_e4_e7`. Together these two
    commutators give `ad(e₇)` on the doublet `(e₃, e₄)`:
    `[e₇, e₃] = (3/2)·e₄` and `[e₇, e₄] = -(3/2)·e₃` (by
    antisymmetry of `bracketSC`). The pair acts as a `(3/2)·J`
    rotation on the V-spin doublet, where `J` is the standard 2D
    rotation generator. This is the structural content of `T₈`
    raising/lowering V-spin states. -/
theorem gellMann_bracket_e3_e7 :
    bracketSC gellMann (e8 3) (e8 7) =
      (fun a => if a = 4 then (-(3 / 2) : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **U-spin doublet commutator (under T₈)** `[T₆, √3·T₈] = -(3/2)·T₇`
    (0-indexed `[e₅, e₇] = -(3/2)·e₆`). Together with
    `gellMann_bracket_e6_e7` this gives `ad(e₇)` on the U-spin doublet
    `(e₅, e₆)` the same `(3/2)·J` rotation structure as V-spin
    has on `(e₃, e₄)`. -/
theorem gellMann_bracket_e5_e7 :
    bracketSC gellMann (e8 5) (e8 7) =
      (fun a => if a = 6 then (-(3 / 2) : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **U-spin doublet partner under T₈** `[T₇, √3·T₈] = (3/2)·T₆`
    (0-indexed `[e₆, e₇] = (3/2)·e₅`). The partner of
    `gellMann_bracket_e5_e7`. -/
theorem gellMann_bracket_e6_e7 :
    bracketSC gellMann (e8 6) (e8 7) =
      (fun a => if a = 5 then ((3 / 2) : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **U-spin Cartan-valued commutator** — the dual to `gellMann_bracket_e3_e4`.

    `[T₆, T₇] = i·(√3·T₈ - T₃)/2` in Gell-Mann's original basis; with
    `e₇ = √3·λ₈` and `e₂ = T₃` the rescaling clears `√3`:
    `[e₅, e₆] = -(1/2)·e₂ + (1/2)·e₇`.

    This is the algebraic content of U-spin being a *conjugate* sub-`su(2)`
    of `su(3)`: V-spin's `[e₃, e₄]` and U-spin's `[e₅, e₆]` produce the
    SAME Cartan direction `(1/2)·e₇` but OPPOSITE `T₃`-eigenstate signs.
    Geometrically: the three sub-`su(2)`s of `su(3)` (isospin, V-spin,
    U-spin) sit inside the `(I₃, Y)` Cartan plane at angles differing by
    `2π/3` — the Mercedes-star arrangement that produces the three
    pairs of charged quark transitions in QCD.

    Together with the existing `gellMann_bracket_e0_e1 = e₂` (isospin)
    and `gellMann_bracket_e3_e4 = (1/2)·e₂ + (1/2)·e₇` (V-spin), this
    closes the triple of Cartan-valued brackets from the three
    off-diagonal doublets. -/
theorem gellMann_bracket_e5_e6 :
    bracketSC gellMann (e8 5) (e8 6) =
      (fun a => if a = 2 then (-(1 / 2) : ℝ) else if a = 7 then (1 / 2 : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **`su(3)` commutation relation involving the rescaled eighth generator**
    `[T₅, √3·T₈] = (3/2)·T₄` (0-indexed `[e₄, e₇] = (3/2)·e₃`).

    In Gell-Mann's original basis, `[λ₅, λ₈] = -i(√3/2) λ₄`. The PhysProof
    rescaled basis stores `√3·λ₈` as `e₇`, so multiplying through by `√3`
    gives `[λ₅, √3·λ₈] = -i·(3/2) λ₄`, i.e. `f^{587} = 3/2` in absolute
    value. Exercises `gm3raw 3 4 7 = 3/2` — the largest single half-table
    entry — and certifies that the rescaling convention is correctly
    transcribed across the V-spin / U-spin double-Cartan structure. -/
theorem gellMann_bracket_e4_e7 :
    bracketSC gellMann (e8 4) (e8 7) =
      (fun a => if a = 3 then (3 / 2 : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **`su(3)` Cartan subalgebra commutativity** — the two diagonal generators
    `T₃` and `√3·T₈` (0-indexed `e₂` and `e₇`) commute:
    `[e₂, e₇] = 0`.

    This is the defining property of the **Cartan subalgebra** of `su(3)` —
    the maximal abelian Lie subalgebra spanned by the diagonal generators.
    Physically: `T₃` is the third component of isospin, `T₈` is hypercharge
    (up to a normalisation factor); together they provide the two quantum
    numbers that label the eigenstates of any `su(3)` representation
    (e.g., the (I₃, Y) labels of the meson and baryon octets).

    The rank of `su(3)` is 2 (the dimension of its Cartan subalgebra),
    which this theorem certifies at the kernel level via
    `f^{a27} = 0` for all `a`. -/
theorem gellMann_cartan_commutes : bracketSC gellMann (e8 2) (e8 7) = 0 := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
    norm_num

/-- **`su(3)` Cartan maximality** — any element commuting with the third
    Gell-Mann generator `e₂` (the physics `T₃`) has its non-Cartan
    components vanish.

    Concretely: if `[X, e₂] = 0`, then `X 0 = X 1 = X 3 = X 4 = X 5 = X 6 = 0`,
    i.e., `X` lies in the Cartan subalgebra `span(e₂, e₇)`. Together with
    `gellMann_cartan_commutes` this certifies `span(e₂, e₇)` is a **maximal**
    abelian Lie subalgebra of `su(3)` — the rank-2 statement.

    Physically: `T₃` alone is enough to pick out the Cartan because the six
    off-diagonal generators `T₁, T₂, T₄, T₅, T₆, T₇` are eigenvectors of
    `ad(T₃)` with non-zero eigenvalues (they pair into three doublets
    `(e₀ ± i·e₁), (e₃ ± i·e₄), (e₅ ± i·e₆)` with eigenvalues `±i`). The
    rank of `su(3)` is therefore *exactly* 2 — the dimension of `span(e₂, e₇)`.

    Proof: extract the six relevant components of the commutator hypothesis
    via `congrFun h (a := j)` for `j ∈ {0, 1, 3, 4, 5, 6}`, unfold the
    bracket on each slot, and conclude by `linarith` once the scalar
    structure-constant table values resolve. -/
theorem gellMann_cartan_maximality (X : Fin 8 → ℝ)
    (h : bracketSC gellMann X (e8 2) = 0) :
    X 0 = 0 ∧ X 1 = 0 ∧ X 3 = 0 ∧ X 4 = 0 ∧ X 5 = 0 ∧ X 6 = 0 := by
  have h0 := congrFun h 0
  have h1 := congrFun h 1
  have h3 := congrFun h 3
  have h4 := congrFun h 4
  have h5 := congrFun h 5
  have h6 := congrFun h 6
  simp [bracketSC, gellMann, gm3raw, e8, Pi.single_apply]
    at h0 h1 h3 h4 h5 h6
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

/-- **`su(3)` centralizer of the second diagonal generator** — if `X`
    commutes with `e₇` (= `√3·T₈` in PhysProof's rescaled basis), then
    `X 3 = X 4 = X 5 = X 6 = 0`, i.e. `X` lies in
    `span(e₀, e₁, e₂, e₇)`.

    The asymmetric counterpart of `gellMann_cartan_maximality`. Unlike
    `e₂` — which by itself forces `X` into the full Cartan
    `span(e₂, e₇)` — `e₇` only kills the V-spin / U-spin doublet
    components (indices 3, 4, 5, 6) and leaves the isospin doublet
    `(e₀, e₁)` untouched. The reason: `ad(e₇)` has eigenvalue 0 on
    `(e₀, e₁)` (the `gm3raw` table has no `(b, 7)` or `(7, b)` entries
    with `b ∈ {0, 1}`), so the doublet sits in the kernel of `ad(e₇)`.

    Combined with `gellMann_cartan_maximality`, the **double centralizer**
    `(h₂ : [X, e₂] = 0) ∧ (h₇ : [X, e₇] = 0) → X ∈ span(e₂, e₇)` is
    the textbook-standard Cartan maximality statement; iter 14 gives
    the strictly-stronger form using only `h₂`. -/
theorem gellMann_centralizer_of_e7 (X : Fin 8 → ℝ)
    (h : bracketSC gellMann X (e8 7) = 0) :
    X 3 = 0 ∧ X 4 = 0 ∧ X 5 = 0 ∧ X 6 = 0 := by
  have h3 := congrFun h 3
  have h4 := congrFun h 4
  have h5 := congrFun h 5
  have h6 := congrFun h 6
  simp [bracketSC, gellMann, gm3raw, e8, Pi.single_apply] at h3 h4 h5 h6
  refine ⟨?_, ?_, ?_, ?_⟩ <;> linarith

/-- **Isospin subalgebra closure** — the first three Gell-Mann generators
    `e₀, e₁, e₂` (= the physics `T₁, T₂, T₃` generators) span an `su(2)`
    Lie subalgebra of `su(3)`. Concretely: for any `i, j` indexing the
    isospin generators (i.e., `i, j < 3`), the bracket `[e_i, e_j]` has
    no component on `e_a` for `a ≥ 3`.

    Together with the three explicit relations
    `gellMann_bracket_e0_e1 = e₂`, `gellMann_bracket_e1_e2 = e₀`,
    `gellMann_bracket_e0_e2 = -e₁`, this certifies the **isospin
    subgroup of QCD** — the SU(2) symmetry between up and down quarks —
    is a closed Lie subalgebra at the kernel level. -/
theorem gellMann_isospin_subalgebra_closed (i j : Fin 8)
    (hi : (i : ℕ) < 3) (hj : (j : ℕ) < 3)
    (a : Fin 8) (ha : 3 ≤ (a : ℕ)) :
    bracketSC gellMann (e8 i) (e8 j) a = 0 := by
  fin_cases i <;> simp_all (config := { decide := true }) <;>
  fin_cases j <;> simp_all (config := { decide := true }) <;>
  fin_cases a <;> simp_all (config := { decide := true }) <;>
  simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply] <;>
  norm_num

/-- **Extended isospin closure** — strengthens `gellMann_isospin_subalgebra_closed`
    from basis elements to arbitrary linear combinations. For any two elements
    `X, Y : Fin 8 → ℝ` whose non-isospin components (indices 3–7) vanish, the
    bracket `[X, Y]` also has vanishing non-isospin components.

    This is the *full* statement that `span(e₀, e₁, e₂)` is closed under
    `bracketSC gellMann` — the isospin subalgebra is a genuine Lie subalgebra
    of su(3), not just on basis vectors. Together with bracketSC bilinearity
    (`bracketSC_add_left/_right`, `bracketSC_smul_left/_right`) this gives
    the full `Submodule`-style closure that future representation-theory work
    will consume. -/
theorem gellMann_isospin_subspace_closed (X Y : Fin 8 → ℝ)
    (hX3 : X 3 = 0) (hX4 : X 4 = 0) (hX5 : X 5 = 0)
    (hX6 : X 6 = 0) (hX7 : X 7 = 0)
    (hY3 : Y 3 = 0) (hY4 : Y 4 = 0) (hY5 : Y 5 = 0)
    (hY6 : Y 6 = 0) (hY7 : Y 7 = 0)
    (a : Fin 8) (ha : 3 ≤ (a : ℕ)) :
    bracketSC gellMann X Y a = 0 := by
  fin_cases a
  all_goals first
    | (exfalso; revert ha; decide)
    | simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
            hX3, hX4, hX5, hX6, hX7, hY3, hY4, hY5, hY6, hY7]

/-- **Cartan-action preserves the off-diagonal subspace** — for ANY element
    `H` of the `su(3)` Cartan (i.e., `H` with off-diagonal coefficients
    `H 0 = H 1 = H 3 = H 4 = H 5 = H 6 = 0`) and ANY element `X : Fin 8 → ℝ`,
    the bracket `[H, X]` has vanishing Cartan components:
    `[H, X] 2 = 0` and `[H, X] 7 = 0`.

    Equivalently: `ad(H)` for `H ∈ span(e₂, e₇)` maps `su(3)` into the
    6-dimensional off-diagonal subspace `span(e₀, e₁, e₃, e₄, e₅, e₆)`.

    This is the structural dual of `gellMann_cartan_maximality`:
    - **Maximality** says the *input* X that commutes with `e₂` must be Cartan.
    - **This theorem** says the *output* of `ad(H)` for Cartan H is never Cartan.

    Together the two theorems carve `su(3)` into the direct-sum decomposition
    `h ⊕ h⊥` where `h = span(e₂, e₇)` is the Cartan and `h⊥` the off-diagonal
    6-space. The latter is the disjoint union of the three root-space doublets
    `(e₀, e₁)` (isospin), `(e₃, e₄)` (V-spin), `(e₅, e₆)` (U-spin), each
    invariant under `ad(h)` — the foundation of the root-space decomposition
    `su(3) = h ⊕ ⨁_α g_α`.

    Proof: the structure-constant table `gm3raw` has `f^{2 i j} = 0` and
    `f^{7 i j} = 0` for every off-diagonal pair `(i, j)` ∈ {0,1,3,4,5,6}² —
    a direct property of the Gell-Mann basis. `simp` with the table
    definitions and the off-diagonal hypotheses closes both components. -/
theorem gellMann_ad_cartan_preserves_offdiagonal (H X : Fin 8 → ℝ)
    (hH0 : H 0 = 0) (hH1 : H 1 = 0) (hH3 : H 3 = 0)
    (hH4 : H 4 = 0) (hH5 : H 5 = 0) (hH6 : H 6 = 0) :
    bracketSC gellMann H X 2 = 0 ∧ bracketSC gellMann H X 7 = 0 := by
  refine ⟨?_, ?_⟩
  all_goals
    simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hH0, hH1, hH3, hH4, hH5, hH6]

/-- **`ad(e₂)` on the isospin doublet `(e₀, e₁)`** — the bracket of the
    isospin Cartan element `e₂` (= `T₃`) with an arbitrary `X : Fin 8 → ℝ`
    has its `(0, 1)` components depending *only* on the corresponding `X 1`
    and `X 0` of the input — with the standard 2D rotation matrix:

    ```
    [e₂, X] 0 = -X 1     [e₂, X] 1 = X 0
    ```

    The remaining six components of `X` (Cartan `X 2, X 7` and the V-spin /
    U-spin doublet components `X 3, …, X 6`) contribute nothing to the
    isospin output. This is the **block-diagonal structure** of `ad(e₂)`
    in the doublet decomposition — the foundation for the eigenvalue
    splitting of `(e₀ ± i·e₁)` as `±i` root vectors. -/
theorem gellMann_ad_e2_isospin_rotation (X : Fin 8 → ℝ) :
    bracketSC gellMann (e8 2) X 0 = -X 1 ∧
    bracketSC gellMann (e8 2) X 1 = X 0 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]

/-- **`ad(e₂)` on the V-spin doublet `(e₃, e₄)`** — the bracket of `e₂`
    (= `T₃`) with `X` has its `(3, 4)` components depending only on the
    corresponding `X 4`, `X 3` — with a **half-rotation**:

    ```
    [e₂, X] 3 = -(1/2)·X 4     [e₂, X] 4 = (1/2)·X 3
    ```

    The half-eigenvalue `±i/2` (compared to isospin's `±i`) is the
    standard `(I₃, Y)` quantum-number assignment in the `(3, 4) = (T₄, T₅)`
    sector. The two quark transitions parametrised here are
    `u ↔ s` (in V-spin) — see the `(I₃, Y)` octet diagram. -/
theorem gellMann_ad_e2_vspin_rotation (X : Fin 8 → ℝ) :
    bracketSC gellMann (e8 2) X 3 = -(1 / 2) * X 4 ∧
    bracketSC gellMann (e8 2) X 4 = (1 / 2) * X 3 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
    ring
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]

/-- **`ad(e₂)` on the U-spin doublet `(e₅, e₆)`** — the bracket of `e₂`
    with `X` has its `(5, 6)` components with a **REVERSED-sign
    half-rotation** relative to V-spin:

    ```
    [e₂, X] 5 = (1/2)·X 6     [e₂, X] 6 = -(1/2)·X 5
    ```

    The sign flip relative to `gellMann_ad_e2_vspin_rotation` is the
    *conjugacy* of U-spin and V-spin: U-spin `T₃`-eigenvalue is `-1/2`
    on the `(e₅, e₆)` pair, mirror-image of V-spin's `+1/2` on `(e₃, e₄)`.
    Together with `gellMann_bracket_e5_e6 = -(1/2)·e₂ + (1/2)·e₇` (the
    Cartan partner) this completes the algebraic statement that U-spin
    is the "T₃-conjugate" sub-`su(2)` of `su(3)` — the `d ↔ s` partner
    of V-spin's `u ↔ s`. -/
theorem gellMann_ad_e2_uspin_rotation (X : Fin 8 → ℝ) :
    bracketSC gellMann (e8 2) X 5 = (1 / 2) * X 6 ∧
    bracketSC gellMann (e8 2) X 6 = -(1 / 2) * X 5 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
    ring

/-! #### `ad(e₇)` — the hypercharge action on the three doublets

The partner picture: `e₇` (= `√3·T₈`, hypercharge in the rescaled basis)
acts trivially on isospin `(e₀, e₁)` (both have hypercharge `0`) and as
`(3/2)`-rotations on the V-spin and U-spin doublets (both with the same
sign, because both pairs lie at the same `|Y|` value but different `I₃`).

Combined with `ad(e₂)`, the joint eigenvalue assignments are:

- isospin   `(e₀, e₁)`: `e₂ ↦ ±1`,    `e₇ ↦ 0`
- V-spin    `(e₃, e₄)`: `e₂ ↦ ±1/2`,  `e₇ ↦ ±3/2`
- U-spin    `(e₅, e₆)`: `e₂ ↦ ∓1/2`,  `e₇ ↦ ±3/2`

These six pairs `(I₃, Y)` are exactly the three pairs of opposite roots
of `su(3)` — the hexagonal weight lattice of Gell-Mann's *eightfold way*. -/

/-- **`ad(e₇)` on the isospin doublet `(e₀, e₁)` is trivial** — the
    rescaled hypercharge `e₇ = √3·T₈` commutes with both isospin
    generators (each has hypercharge `Y = 0`).

    This is the non-trivial *zero* part of the rank-2 Cartan action: the
    isospin doublet sits in the kernel of `ad(e₇)`. Combined with
    `gellMann_centralizer_of_e7` (which says only `(e₀, e₁, e₂, e₇)`
    survive `ad(e₇) = 0`), this gives the geometric statement that
    `ad(e₇)` projects `su(3)` onto the 4-dim V-spin ⊕ U-spin subspace. -/
theorem gellMann_ad_e7_isospin_trivial (X : Fin 8 → ℝ) :
    bracketSC gellMann (e8 7) X 0 = 0 ∧
    bracketSC gellMann (e8 7) X 1 = 0 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]

/-- **`ad(e₇)` on the V-spin doublet `(e₃, e₄)`** acts as the standard
    rotation generator with eigenvalue `3/2`:

    ```
    [e₇, X] 3 = -(3/2)·X 4     [e₇, X] 4 = (3/2)·X 3
    ```

    Half-integer `3/2` rather than V-spin's `1/2` under `ad(e₂)`: the
    hypercharge `Y` is normalised so that V-spin (= `u, s` quark pair)
    sits at `|Y| = 1`, while T₃ assigns `±1/2`. The `(3/2)` factor here
    incorporates the `√3` rescaling that turns `λ₈` into `e₇`. -/
theorem gellMann_ad_e7_vspin_rotation (X : Fin 8 → ℝ) :
    bracketSC gellMann (e8 7) X 3 = -(3 / 2) * X 4 ∧
    bracketSC gellMann (e8 7) X 4 = (3 / 2) * X 3 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
    try ring
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
    try ring

/-- **`ad(e₇)` on the U-spin doublet `(e₅, e₆)`** acts as the standard
    rotation generator with eigenvalue `3/2` — **same sign as V-spin**,
    unlike the conjugate sign-flip seen under `ad(e₂)`:

    ```
    [e₇, X] 5 = -(3/2)·X 6     [e₇, X] 6 = (3/2)·X 5
    ```

    The sign agreement with V-spin under `e₇` (vs the sign disagreement
    under `e₂`) is the algebraic content of U-spin and V-spin sharing
    the same hypercharge magnitude `|Y| = 1` but opposite `I₃` sign.
    Together with the matching `vspin` theorem, this captures `ad(e₇)`
    as a `(3/2)`-rotation block-diagonally split across the V/U-spin
    4-dim plane — the geometric content of `T₈` as the `U(1)_Y` generator. -/
theorem gellMann_ad_e7_uspin_rotation (X : Fin 8 → ℝ) :
    bracketSC gellMann (e8 7) X 5 = -(3 / 2) * X 6 ∧
    bracketSC gellMann (e8 7) X 6 = (3 / 2) * X 5 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
    try ring
  · simp [bracketSC, gellMann, gm3raw, e8, Fin.sum_univ_eight, Pi.single_apply]
    try ring

/-- **V-spin doublet closes back to the V-spin Cartan direction** — the
    bracket of two arbitrary elements `X, Y` of the V-spin doublet
    `span(e₃, e₄)` lies in the **V-spin Cartan direction**
    `V₃ := (1/2)·e₂ + (1/2)·e₇` (= `(T₃ + √3·T₈)/2` in physics units):

    ```
    [X, Y] = (X 3 · Y 4 - X 4 · Y 3) · V₃
    ```

    Equivalently, the bracket has only `e₂` and `e₇` components, both
    equal to the doublet-determinant `(1/2)·(X 3 · Y 4 - X 4 · Y 3)`.

    This is the **third side of the V-spin sub-`su(2)` triangle**:
    `gellMann_bracket_e3_e4 = V₃` is the basis-vector form; this is the
    *bilinear* form for arbitrary doublet elements. Together with the
    doublet closure under `ad(V₃)` (a corollary of
    `gellMann_ad_e2_vspin_rotation` + `gellMann_ad_e7_vspin_rotation`),
    this certifies that `span(e₃, e₄, V₃)` is a 3-dim sub-Lie algebra
    of `su(3)` — the V-spin SU(2) realising the `u ↔ s` quark transition.

    The mirror U-spin theorem follows by index relabelling
    `(3, 4) ↦ (5, 6)` and Cartan-coefficient `(1/2, 1/2) ↦ (-1/2, 1/2)`. -/
theorem gellMann_vspin_doublet_in_cartan (X Y : Fin 8 → ℝ)
    (hX0 : X 0 = 0) (hX1 : X 1 = 0) (hX2 : X 2 = 0)
    (hX5 : X 5 = 0) (hX6 : X 6 = 0) (hX7 : X 7 = 0)
    (hY0 : Y 0 = 0) (hY1 : Y 1 = 0) (hY2 : Y 2 = 0)
    (hY5 : Y 5 = 0) (hY6 : Y 6 = 0) (hY7 : Y 7 = 0) :
    bracketSC gellMann X Y 0 = 0 ∧
    bracketSC gellMann X Y 1 = 0 ∧
    bracketSC gellMann X Y 5 = 0 ∧
    bracketSC gellMann X Y 6 = 0 ∧
    bracketSC gellMann X Y 2 = (1 / 2) * (X 3 * Y 4 - X 4 * Y 3) ∧
    bracketSC gellMann X Y 7 = (1 / 2) * (X 3 * Y 4 - X 4 * Y 3) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX5, hX6, hX7, hY0, hY1, hY2, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX5, hX6, hX7, hY0, hY1, hY2, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX5, hX6, hX7, hY0, hY1, hY2, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX5, hX6, hX7, hY0, hY1, hY2, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX5, hX6, hX7, hY0, hY1, hY2, hY5, hY6, hY7]
    ring
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX5, hX6, hX7, hY0, hY1, hY2, hY5, hY6, hY7]
    ring

/-- **U-spin doublet closes back to the U-spin Cartan direction** — the
    mirror image of `gellMann_vspin_doublet_in_cartan`. For two arbitrary
    elements `X, Y` of the U-spin doublet `span(e₅, e₆)`, the bracket
    lies along the **U-spin Cartan direction**
    `U₃ := -(1/2)·e₂ + (1/2)·e₇` (= `(-T₃ + √3·T₈)/2` in physics units):

    ```
    [X, Y] 2 = -(1/2)·(X 5 · Y 6 - X 6 · Y 5)     -- sign-flipped on e₂
    [X, Y] 7 =  (1/2)·(X 5 · Y 6 - X 6 · Y 5)     -- same sign on e₇
    ```

    The negative `e₂` coefficient (vs V-spin's positive) encodes that
    U-spin's `T₃`-eigenvalue is opposite-signed to V-spin's. Together,
    V-spin's `V₃ = (1/2)·e₂ + (1/2)·e₇` and U-spin's
    `U₃ = -(1/2)·e₂ + (1/2)·e₇` form an orthogonal basis of the
    Cartan plane (with the isospin `T₃ = e₂` direction making the third
    leg of the "Mercedes star" at 2π/3 from both).

    The three sub-`su(2)`s of `su(3)` (isospin, V-spin, U-spin) thus
    each have a unique Cartan-direction signature, and the three
    signatures sit at 2π/3 angles in the `(T₃, Y)` Cartan plane —
    the geometric content of Gell-Mann's eightfold-way diagram. -/
theorem gellMann_uspin_doublet_in_cartan (X Y : Fin 8 → ℝ)
    (hX0 : X 0 = 0) (hX1 : X 1 = 0) (hX2 : X 2 = 0)
    (hX3 : X 3 = 0) (hX4 : X 4 = 0) (hX7 : X 7 = 0)
    (hY0 : Y 0 = 0) (hY1 : Y 1 = 0) (hY2 : Y 2 = 0)
    (hY3 : Y 3 = 0) (hY4 : Y 4 = 0) (hY7 : Y 7 = 0) :
    bracketSC gellMann X Y 0 = 0 ∧
    bracketSC gellMann X Y 1 = 0 ∧
    bracketSC gellMann X Y 3 = 0 ∧
    bracketSC gellMann X Y 4 = 0 ∧
    bracketSC gellMann X Y 2 = -(1 / 2) * (X 5 * Y 6 - X 6 * Y 5) ∧
    bracketSC gellMann X Y 7 = (1 / 2) * (X 5 * Y 6 - X 6 * Y 5) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX3, hX4, hX7, hY0, hY1, hY2, hY3, hY4, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX3, hX4, hX7, hY0, hY1, hY2, hY3, hY4, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX3, hX4, hX7, hY0, hY1, hY2, hY3, hY4, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX3, hX4, hX7, hY0, hY1, hY2, hY3, hY4, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX3, hX4, hX7, hY0, hY1, hY2, hY3, hY4, hY7]
    ring
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX0, hX1, hX2, hX3, hX4, hX7, hY0, hY1, hY2, hY3, hY4, hY7]
    ring

/-- **Isospin doublet closes back to `T₃ = e₂`** — the bracket of two
    arbitrary elements `X, Y` of the isospin doublet `span(e₀, e₁)` lies
    along the **isospin Cartan direction** `T₃ = e₂` (no `e₇` component):

    ```
    [X, Y] 2 = X 0 · Y 1 - X 1 · Y 0   -- standard SU(2) doublet det
    [X, Y] 7 = 0                       -- no hypercharge output
    ```

    The Cartan-direction signature is `T₃ = e₂` alone — at angle 0 in
    the `(T₃, Y)` Cartan plane. The bracket coefficient is the standard
    `(1)`-factor (no `(1/2)` rescaling) because isospin is normalised
    on the "unit hypotenuse" of the rank-2 lattice, while V-spin and
    U-spin are at `(1/2)` because they involve `√3 · T₈` along the
    longer axis.

    Together with `gellMann_vspin_doublet_in_cartan` (V₃ = (e₂+e₇)/2)
    and `gellMann_uspin_doublet_in_cartan` (U₃ = (-e₂+e₇)/2), the
    **complete trio** of doublet-closure theorems is now in:

    | Doublet | Bracket sits along | Coefficient                |
    |---------|--------------------|----------------------------|
    | iso     | `T₃ = e₂`          | `X 0·Y 1 - X 1·Y 0`        |
    | V-spin  | `V₃ = (e₂+e₇)/2`   | `(1/2)·(X 3·Y 4 - X 4·Y 3)`|
    | U-spin  | `U₃ = (-e₂+e₇)/2`  | `(1/2)·(X 5·Y 6 - X 6·Y 5)`|

    The three Cartan directions sit at `0°, +60°, -60°` (the 2π/3
    spacing). Each doublet sits in the kernel of the *orthogonal*
    Cartan combinations — V-spin doublet has no `T₃`-only output, etc. -/
theorem gellMann_isospin_doublet_in_cartan (X Y : Fin 8 → ℝ)
    (hX2 : X 2 = 0) (hX3 : X 3 = 0) (hX4 : X 4 = 0)
    (hX5 : X 5 = 0) (hX6 : X 6 = 0) (hX7 : X 7 = 0)
    (hY2 : Y 2 = 0) (hY3 : Y 3 = 0) (hY4 : Y 4 = 0)
    (hY5 : Y 5 = 0) (hY6 : Y 6 = 0) (hY7 : Y 7 = 0) :
    bracketSC gellMann X Y 3 = 0 ∧
    bracketSC gellMann X Y 4 = 0 ∧
    bracketSC gellMann X Y 5 = 0 ∧
    bracketSC gellMann X Y 6 = 0 ∧
    bracketSC gellMann X Y 2 = X 0 * Y 1 - X 1 * Y 0 ∧
    bracketSC gellMann X Y 7 = 0 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX2, hX3, hX4, hX5, hX6, hX7, hY2, hY3, hY4, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX2, hX3, hX4, hX5, hX6, hX7, hY2, hY3, hY4, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX2, hX3, hX4, hX5, hX6, hX7, hY2, hY3, hY4, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX2, hX3, hX4, hX5, hX6, hX7, hY2, hY3, hY4, hY5, hY6, hY7]
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX2, hX3, hX4, hX5, hX6, hX7, hY2, hY3, hY4, hY5, hY6, hY7]
    ring
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight,
          hX2, hX3, hX4, hX5, hX6, hX7, hY2, hY3, hY4, hY5, hY6, hY7]

/-! #### `V₃` and `U₃` as normalized sub-su(2) Cartan elements

V-spin's Cartan element `V₃ := (e₂ + e₇)/2 = (T₃ + √3·T₈)/2` and U-spin's
`U₃ := (-e₂ + e₇)/2 = (-T₃ + √3·T₈)/2` are constructed so that their
`ad`-action on the V-spin and U-spin doublets is a **unit SU(2) rotation**
— exactly as `ad(T₃) = ad(e₂)` is on isospin. The fractions `±1/2` in
the V/U-spin pieces (which appear in `gellMann_ad_e2_*` and `gellMann_ad_e7_*`)
add up to integers `±1` when projected on the corresponding Cartan
direction. This makes the three sub-`su(2)`s of `su(3)` *isomorphic at
the rotation-eigenvalue level* — the structural content of "V-spin and
U-spin are normalized SU(2) subgroups of SU(3)". -/

/-- **V₃ as the normalized V-spin Cartan generator** — for `V₃ := (e₂+e₇)/2`,
    the bracket `ad(V₃) X` acts on the V-spin doublet `(e₃, e₄)` as the
    standard 2D rotation generator:

    ```
    [V₃, X] 3 = -X 4     [V₃, X] 4 = X 3
    ```

    Unit eigenvalue `1` — the same normalization as `ad(T₃) = ad(e₂)` on
    isospin. This is what makes V-spin a *normalized* sub-SU(2) of SU(3):
    its Cartan generator `V₃` has the same SU(2) rotation-eigenvalue
    convention as the isospin Cartan. The `(1/2, 1/2)` weights of `V₃`
    on `(e₂, e₇)` are calibrated to absorb the `√3` rescaling that makes
    the half-eigenvalues `±1/2, ±3/2` of `ad(e₂), ad(e₇)` add up to `±1`. -/
theorem gellMann_ad_v3_vspin_normalized (X : Fin 8 → ℝ) :
    bracketSC gellMann
        (fun a => if a = 2 then (1/2 : ℝ) else if a = 7 then (1/2 : ℝ) else 0) X 3 = -X 4 ∧
    bracketSC gellMann
        (fun a => if a = 2 then (1/2 : ℝ) else if a = 7 then (1/2 : ℝ) else 0) X 4 = X 3 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight]
    ring
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight]
    ring

/-- **U₃ as the normalized U-spin Cartan generator** — mirror of V₃ with
    sign-flipped `e₂`-coefficient. For `U₃ := (-e₂+e₇)/2`:

    ```
    [U₃, X] 5 = -X 6     [U₃, X] 6 = X 5
    ```

    Same unit-eigenvalue normalization as `V₃` and `T₃ = e₂`. The negative
    `e₂` coefficient absorbs the sign-flipped half-rotation from
    `gellMann_ad_e2_uspin_rotation`, again summing to unit-rotation on
    the U-spin doublet.

    Combined with the V₃ theorem, this certifies that **all three sub-SU(2)
    Cartans of su(3) — T₃, V₃, U₃ — share a uniform rotation-eigenvalue
    convention** on their respective doublets. The three sub-`su(2)`s
    are isomorphic at the `ad`-action level; their differences lie in
    *which directions in the Cartan plane they identify* (the Mercedes-star
    2π/3 arrangement) and *which doublets they act on*. -/
theorem gellMann_ad_u3_uspin_normalized (X : Fin 8 → ℝ) :
    bracketSC gellMann
        (fun a => if a = 2 then (-(1/2) : ℝ) else if a = 7 then (1/2 : ℝ) else 0) X 5 = -X 6 ∧
    bracketSC gellMann
        (fun a => if a = 2 then (-(1/2) : ℝ) else if a = 7 then (1/2 : ℝ) else 0) X 6 = X 5 := by
  refine ⟨?_, ?_⟩
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight]
    ring
  · simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight]
    ring

/-- **Cartan basis-change identities** — the three named sub-`su(2)`
    Cartan directions `T₃ = e₂`, `V₃ = (e₂+e₇)/2`, `U₃ = (-e₂+e₇)/2`
    span only a 2-dimensional plane (the full Cartan of `su(3)`), so
    one is a linear combination of the other two:

    ```
    T₃ = V₃ - U₃          e₇ = V₃ + U₃
    ```

    Equivalently, `{V₃, U₃}` is a basis of the Cartan plane obtained
    from `{T₃, e₇}` by a 45° rotation (in the basis-coordinate sense;
    the *Killing-form* sense is different and requires the trace form).

    This is the structural content of the relation between the three
    sub-`su(2)` decompositions: V-spin and U-spin together span *exactly*
    the same Cartan plane that `{T₃, e₇}` spans. The three sub-`su(2)`
    Cartan generators are not three independent objects; they are three
    natural choices of "diagonal" for the 2-dim Cartan, each
    optimised for one of the three sub-`su(2)`s.

    These two `funext`-shaped identities are the bedrock for any
    downstream "convert between (`T₃`, `Y`) and (`V₃`, `U₃`) coordinates"
    computation — for example, when re-expressing the QCD eightfold-way
    octet weight diagram in either basis. -/
theorem gellMann_T3_eq_V3_sub_U3 :
    e8 2 = (fun a => if a = 2 then (1/2 : ℝ) else if a = 7 then (1/2 : ℝ) else 0) -
           (fun a => if a = 2 then (-(1/2) : ℝ) else if a = 7 then (1/2 : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [e8, Pi.single_apply] <;>
    ring

theorem gellMann_e7_eq_V3_add_U3 :
    e8 7 = (fun a => if a = 2 then (1/2 : ℝ) else if a = 7 then (1/2 : ℝ) else 0) +
           (fun a => if a = 2 then (-(1/2) : ℝ) else if a = 7 then (1/2 : ℝ) else 0) := by
  funext a
  fin_cases a <;>
    simp [e8, Pi.single_apply] <;>
    ring

/-- **V₃ and U₃ commute** — the two named V/U-spin Cartan generators
    commute as elements of `su(3)`:

    ```
    [V₃, U₃] = 0
    ```

    This is the extension of `gellMann_cartan_commutes` (the basis-level
    `[e₂, e₇] = 0`) to the basis-changed Cartan generators
    `V₃ = (e₂+e₇)/2`, `U₃ = (-e₂+e₇)/2`. It certifies the **full Cartan
    plane is abelian** — not just the basis vectors `{e₂, e₇}`, but any
    pair of linear combinations of them. Equivalent to bilinearity of
    `bracketSC` composed with `gellMann_cartan_commutes`, but written
    as an explicit funext theorem for direct downstream consumption. -/
theorem gellMann_v3_u3_commute :
    bracketSC gellMann
      (fun a => if a = 2 then (1/2 : ℝ) else if a = 7 then (1/2 : ℝ) else 0)
      (fun a => if a = 2 then (-(1/2) : ℝ) else if a = 7 then (1/2 : ℝ) else 0) = 0 := by
  funext a
  fin_cases a <;>
    simp [bracketSC, gellMann, gm3raw, Fin.sum_univ_eight, Pi.single_apply]

/-! ### `gellMann_satisfiesJacobi` and `su(3)` as a `LieAlgebra ℝ`

The proof of `gellMann_satisfiesJacobi` lives in the `Brick 3` section below
(after the matrix-commutator bridge), where it transfers the matrix
commutator's free Jacobi identity onto the structure constants — see
`gellMann_satisfiesJacobi` near the end of `namespace GaugeLieAlgebra`. The
`su3ValidSC` bundling and the `LieAlgebra ℝ` instance witness also live
there, alongside the matrix-route proof that feeds them. -/

/-! #### The `su(3)` matrix-commutator bridge — Gell-Mann generators as matrices

The structure-constant route above proves `gellMann_satisfiesJacobi` by
exhausting `8³ = 512` index triples per output index — eight
`maxHeartbeats 2000000` slices `jacAt0 … jacAt7`. That is honest and
kernel-checked, but it carries a real build-time cost.

This section opens the alternative. Realise the eight Gell-Mann generators as
concrete `3 × 3` complex matrices. `Matrix (Fin 3) (Fin 3) ℂ` is an associative
algebra, so Mathlib's `LieAlgebra.ofAssociativeAlgebra` instance makes it a Lie
algebra under the commutator `⁅A, B⁆ = A * B - B * A` — with the Jacobi
identity **inherited for free**, no case analysis at all. The physical `su(3)`
is the real Lie subalgebra of skew-Hermitian traceless matrices; each
`Complex.I • λₐ` lands inside it (`gellMannMatrix_I_smul_skewHermitian`).

**Rescaled basis.** As with `gellMann`, the eighth generator is `√3 · λ₈`
rather than `λ₈`. This clears the `1` over `√3` from `λ₈`'s diagonal: every
matrix entry then lies in `{0, ±1, ±2, ±i}`. It is the same basis change that
makes `gellMann` rational, and leaves the Lie algebra `su(3)` unchanged.

This is brick one of the bridge: the matrices, their Hermitian and traceless
structure, the skew-Hermitian witness, and the free Lie algebra. The bridge
theorem — `⁅gellMannMatrix a, gellMannMatrix b⁆` expanded against the
`gellMann` structure constants, transporting `gellMann_satisfiesJacobi` onto
the matrix commutator and retiring the 512-case slices — is the next brick. -/

/-- The eight **Gell-Mann matrices**: the `su(3)` generators realised as
    concrete `3 × 3` complex matrices, in the rescaled basis
    (`gellMannMatrix 7 = √3 · λ₈`, the diagonal matrix with entries `1, 1, -2`,
    so every entry lies in `{0, ±1, ±2, ±i}`). 0-indexed — `gellMannMatrix k`
    is the physics generator `λ` with subscript `k + 1`. -/
noncomputable def gellMannMatrix : Fin 8 → Matrix (Fin 3) (Fin 3) ℂ
  | 0 => !![0, 1, 0; 1, 0, 0; 0, 0, 0]
  | 1 => !![0, -Complex.I, 0; Complex.I, 0, 0; 0, 0, 0]
  | 2 => !![1, 0, 0; 0, -1, 0; 0, 0, 0]
  | 3 => !![0, 0, 1; 0, 0, 0; 1, 0, 0]
  | 4 => !![0, 0, -Complex.I; 0, 0, 0; Complex.I, 0, 0]
  | 5 => !![0, 0, 0; 0, 0, 1; 0, 1, 0]
  | 6 => !![0, 0, 0; 0, 0, -Complex.I; 0, Complex.I, 0]
  | 7 => !![1, 0, 0; 0, 1, 0; 0, 0, -2]

open Matrix in
/-- The Gell-Mann matrices are **Hermitian** (`λₐᴴ = λₐ`) — verified entrywise
    across all eight generators and all `3 × 3` positions. -/
theorem gellMannMatrix_isHermitian (a : Fin 8) :
    (gellMannMatrix a)ᴴ = gellMannMatrix a := by
  fin_cases a <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, Matrix.conjTranspose_apply])

set_option linter.unnecessarySeqFocus false in
/-- The Gell-Mann matrices are **traceless** (`tr λₐ = 0`), including the
    rescaled `gellMannMatrix 7`, the diagonal `1, 1, -2`. -/
theorem gellMannMatrix_traceless (a : Fin 8) :
    (gellMannMatrix a).trace = 0 := by
  fin_cases a <;> simp [gellMannMatrix, Matrix.trace_fin_three] <;> norm_num

open Matrix in
/-- **Each `i · λₐ` is a genuine `su(3)` element.** `su(3)` is the real Lie
    algebra of skew-Hermitian traceless `3 × 3` complex matrices; multiplying a
    Hermitian generator by `i` produces a skew-Hermitian one. With
    `gellMannMatrix_traceless` this exhibits every `Complex.I • gellMannMatrix a`
    as a point of `su(3)`. -/
theorem gellMannMatrix_I_smul_skewHermitian (a : Fin 8) :
    (Complex.I • gellMannMatrix a)ᴴ = -(Complex.I • gellMannMatrix a) := by
  fin_cases a <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, Matrix.conjTranspose_apply])

attribute [local instance] LieRing.ofAssociativeRing

/-- **The `3 × 3` complex matrices form a Lie algebra over ℝ** under the
    commutator `⁅A, B⁆ = A * B - B * A`. The Jacobi identity is inherited from
    Mathlib's `LieAlgebra.ofAssociativeAlgebra` — no `8⁴`-case exhaustion. This
    is the structural payoff of the matrix route: the genuine `su(3)` sits
    inside this as the skew-Hermitian traceless Lie subalgebra. -/
noncomputable example : LieAlgebra ℝ (Matrix (Fin 3) (Fin 3) ℂ) := inferInstance

/-- Sanity check: **`[λ₁, λ₂] = 2i λ₃`** — 0-indexed,
    `⁅gellMannMatrix 0, gellMannMatrix 1⁆ = 2i · gellMannMatrix 2`. The matrix
    commutator reproduces the first Gell-Mann bracket relation; the matrix
    analogue of `gellMann_bracket_e0_e1`. -/
theorem gellMannMatrix_bracket_0_1 :
    ⁅gellMannMatrix 0, gellMannMatrix 1⁆
      = (2 * Complex.I) • gellMannMatrix 2 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [gellMannMatrix, Ring.lie_def, Matrix.smul_apply] <;> ring

set_option linter.unnecessarySeqFocus false in
/-- Sanity check: **`[λ₄, λ₅] = i(λ₃ + √3 λ₈)`**. In the rescaled basis
    `√3 · λ₈` is `gellMannMatrix 7`, so this reads
    `⁅gellMannMatrix 3, gellMannMatrix 4⁆ = i · gellMannMatrix 2 + i · gellMannMatrix 7`
    — a bracket that exercises the rescaled eighth generator. -/
theorem gellMannMatrix_bracket_3_4 :
    ⁅gellMannMatrix 3, gellMannMatrix 4⁆
      = Complex.I • gellMannMatrix 2 + Complex.I • gellMannMatrix 7 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [gellMannMatrix, Ring.lie_def] <;> ring

/-- One per-`b` slice of the matrix-commutator bridge: for a fixed first
    generator `gellMannMatrix b`, the commutator with every `gellMannMatrix c`
    is the `gellMann`-weighted sum. The bridge is split into eight per-`b`
    slices (each an `8 × 9`-case entrywise exhaustion) rather than a single
    64-pair declaration — the monolithic proof's heartbeat cost is
    context-sensitive and rides the per-declaration budget, whereas each slice
    sits comfortably inside it. Mirrors the `jacAt0 … jacAt7` split. -/
private def gmmBracketSlice (b : Fin 8) : Prop :=
  ∀ c : Fin 8, ⁅gellMannMatrix b, gellMannMatrix c⁆
    = (2 * Complex.I) • ∑ a : Fin 8, (gellMann a b c : ℂ) • gellMannMatrix a

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice0 : gmmBracketSlice 0 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice1 : gmmBracketSlice 1 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice2 : gmmBracketSlice 2 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice3 : gmmBracketSlice 3 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice4 : gmmBracketSlice 4 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice5 : gmmBracketSlice 5 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice6 : gmmBracketSlice 6 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

set_option maxHeartbeats 3000000 in
-- A per-`b` slice is a 72-leaf entrywise case-bash; raised above the default.
private theorem gmmBracketSlice7 : gmmBracketSlice 7 := by
  intro c
  fin_cases c <;>
    (ext i j; fin_cases i <;> fin_cases j <;>
      simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
            Matrix.smul_apply, Complex.ext_iff] <;> norm_num)

/-- **The su(3) matrix-commutator bridge.** The commutator of two Gell-Mann
    matrices is exactly the structure-constant combination recorded by the
    `gellMann` table:  `⁅λ_b, λ_c⁆ = 2i · ∑ₐ (gellMann a b c) · λ_a`.  This is
    the verified identification of the project's two su(3) presentations — the
    concrete `3×3` matrix commutator built in this section, and the abstract
    structure-constant bracket `bracketSC gellMann` of the section above. The
    rescaled basis (`#7 = √3·λ₈`) is shared by both sides, so it cancels.

    Assembled from the eight per-`b` slices `gmmBracketSlice0 … gmmBracketSlice7`,
    each a `8 × 9`-case entrywise exhaustion; `Complex.I_sq` (`i² = -1`)
    discharges the `i²` that surfaces wherever the commutator pairs two
    imaginary generators, or the `2i` prefactor meets an imaginary `λ_a`.

    With this bridge plus linear independence of the eight `gellMannMatrix`,
    the next brick re-derives `gellMann_satisfiesJacobi` from the matrix
    commutator's free Jacobi identity — retiring the eight 512-case `jacAt`
    slices and their build cost. -/
theorem gellMannMatrix_bracket_eq (b c : Fin 8) :
    ⁅gellMannMatrix b, gellMannMatrix c⁆
      = (2 * Complex.I) • ∑ a : Fin 8, (gellMann a b c : ℂ) • gellMannMatrix a := by
  fin_cases b
  · exact gmmBracketSlice0 c
  · exact gmmBracketSlice1 c
  · exact gmmBracketSlice2 c
  · exact gmmBracketSlice3 c
  · exact gmmBracketSlice4 c
  · exact gmmBracketSlice5 c
  · exact gmmBracketSlice6 c
  · exact gmmBracketSlice7 c

/-- **The eight Gell-Mann matrices are ℂ-linearly independent.** They form a
    basis of the traceless `3×3` complex matrices. Proved by extracting eight
    distinguishing entries — `(0,1)`/`(1,0)` separate `λ₁, λ₂`; `(0,2)`/`(2,0)`
    separate `λ₄, λ₅`; `(1,2)`/`(2,1)` separate `λ₆, λ₇`; the diagonal
    `(0,0)`/`(1,1)` separate `λ₃` and the rescaled `√3·λ₈` — and solving the
    resulting linear system after a real/imaginary split.

    The ℂ-coefficient form (rather than ℝ) is the one the next brick needs: the
    bridge theorem `gellMannMatrix_bracket_eq` casts its structure constants to
    `ℂ`, so the Jacobi transfer expresses its coefficient vanishing as ℂ-linear
    independence of the generators. ℂ-on-ℂ scalar multiplication is plain
    multiplication (`smul_eq_mul`), which sidesteps the scoped-vs-canonical
    `SMul ℝ ℂ` instance ambiguity that an ℝ-coefficient statement would meet. -/
theorem gellMannMatrix_linearIndependent : LinearIndependent ℂ gellMannMatrix := by
  rw [Fintype.linearIndependent_iff]
  intro c hc
  rw [← Matrix.ext_iff] at hc
  have e01 := hc 0 1
  have e10 := hc 1 0
  have e02 := hc 0 2
  have e20 := hc 2 0
  have e12 := hc 1 2
  have e21 := hc 2 1
  have e00 := hc 0 0
  have e11 := hc 1 1
  simp [gellMannMatrix, Matrix.sum_apply, Matrix.smul_apply, Fin.sum_univ_eight,
        smul_eq_mul, Complex.ext_iff] at e01 e10 e02 e20 e12 e21 e00 e11
  intro a
  fin_cases a <;> (apply Complex.ext <;> simp_all <;> linarith)

/-! #### su(3) dimension = 8 — the span half (completing the independence)

`gellMannMatrix_linearIndependent` is one half of "the eight Gell-Mann matrices are a
basis of `su(3)`'s defining representation"; this block supplies the other half — that
they *span* the 8-dimensional space of trace-zero `3 × 3` complex matrices (the
complexified `su(3)` / `sl(3,ℂ)`). The headline `gellMannMatrix_span_eq_traceZero` is a
genuine derivation of the gluon count `dim su(3) = 8`, no longer the definitional
`card (Fin 8)`. -/

/-- **The Gell-Mann span has dimension exactly 8.** Eight `ℂ`-linearly independent
    matrices span an 8-dimensional subspace (`finrank_span_eq_card`). -/
theorem gellMannMatrix_span_finrank_eq_8 :
    Module.finrank ℂ (Submodule.span ℂ (Set.range gellMannMatrix)) = 8 := by
  rw [finrank_span_eq_card gellMannMatrix_linearIndependent]
  simp

/-- The Gell-Mann span lies inside the trace-zero matrices: every generator is traceless
    (`gellMannMatrix_traceless`). -/
theorem gellMannMatrix_span_le_traceZero :
    Submodule.span ℂ (Set.range gellMannMatrix) ≤
      LinearMap.ker (Matrix.traceLinearMap (Fin 3) ℂ ℂ) := by
  rw [Submodule.span_le]
  rintro _ ⟨a, rfl⟩
  simp only [SetLike.mem_coe, LinearMap.mem_ker, Matrix.traceLinearMap_apply]
  exact gellMannMatrix_traceless a

/-- **The trace-zero `3 × 3` complex matrices form an 8-dimensional space** — rank-nullity
    on the (surjective) trace functional: `dim ker = dim Matrix − dim range = 9 − 1 = 8`. -/
theorem traceZero_finrank_eq_8 :
    Module.finrank ℂ (LinearMap.ker (Matrix.traceLinearMap (Fin 3) ℂ ℂ)) = 8 := by
  have hsurj : Function.Surjective (Matrix.traceLinearMap (Fin 3) ℂ ℂ) := by
    intro c
    obtain ⟨M, hM⟩ := Matrix.trace_surjective (n := Fin 3) (R := ℂ) c
    exact ⟨M, by rw [Matrix.traceLinearMap_apply]; exact hM⟩
  have hrn := LinearMap.finrank_range_add_finrank_ker (Matrix.traceLinearMap (Fin 3) ℂ ℂ)
  have hrange : Module.finrank ℂ (LinearMap.range (Matrix.traceLinearMap (Fin 3) ℂ ℂ)) = 1 := by
    rw [LinearMap.range_eq_top.mpr hsurj, finrank_top]; simp
  have hmat : Module.finrank ℂ (Matrix (Fin 3) (Fin 3) ℂ) = 9 := by
    rw [Module.finrank_matrix]; simp
  rw [hrange, hmat] at hrn
  omega

/-- **su(3) defining representation has dimension exactly 8.** The eight Gell-Mann matrices
    span *precisely* the trace-zero `3 × 3` complex matrices (`sl(3,ℂ)`, the complexified
    `su(3)`) — an 8-dimensional space. With `gellMannMatrix_linearIndependent` this makes the
    eight generators a genuine basis: the gluon count `dim su(3) = 8` is *derived* (span ≤
    trace-zero, equal dimension 8), not the definitional `card (Fin 8)`. -/
theorem gellMannMatrix_span_eq_traceZero :
    Submodule.span ℂ (Set.range gellMannMatrix)
      = LinearMap.ker (Matrix.traceLinearMap (Fin 3) ℂ ℂ) :=
  Submodule.eq_of_le_of_finrank_eq gellMannMatrix_span_le_traceZero
    (by rw [gellMannMatrix_span_finrank_eq_8, traceZero_finrank_eq_8])

/-! #### Brick 3 — Jacobi via the matrix bridge

The matrix algebra `Matrix (Fin 3) (Fin 3) ℂ` inherits the Jacobi identity
from Mathlib's `LieAlgebra.ofAssociativeAlgebra` instance. Together with the
matrix-commutator bridge (`gellMannMatrix_bracket_eq`) and the linear
independence of the eight Gell-Mann matrices, this transfers the matrix
Jacobi onto the `gellMann` structure-constant table — proving
`SatisfiesJacobi gellMann` *structurally*, without any case-bash over `8⁴`
index quadruples (or even `8³` triples).

The transfer is a four-step composition:
* `gMM_doubleBracket` expands `⁅⁅λ_b, λ_c⁆, λ_d⁆` via the bridge applied
  twice, into `(2i)² · ∑ a (∑ p, g(apd) · g(pbc)) · λ_a`.
* `gMM_jacobi` is the matrix Jacobi identity in the `⁅⁅·,·⁆,·⁆` cyclic form,
  derived from Mathlib's `lie_jacobi` and `lie_skew`.
* `gMM_jacobi_expand` combines the three cyclic terms into a single
  `(2i)² · ∑ a (jacSumC a i j k) · λ_a = 0`.
* The capstone applies `gellMannMatrix_linearIndependent` to extract
  per-`a` coefficient vanishing, divides out `(2i)² ≠ 0`, and casts the
  resulting `ℂ` identity back to `ℝ`. -/

/-- The double-bracket of three Gell-Mann matrices, expanded via the bridge
    applied twice. Each cyclic term of the matrix Jacobi takes this form. -/
private theorem gMM_doubleBracket (b c d : Fin 8) :
    ⁅⁅gellMannMatrix b, gellMannMatrix c⁆, gellMannMatrix d⁆
    = (2 * Complex.I) ^ 2 • ∑ a : Fin 8,
        (∑ p : Fin 8, (gellMann a p d : ℂ) * (gellMann p b c : ℂ))
          • gellMannMatrix a := by
  rw [gellMannMatrix_bracket_eq b c, smul_lie, sum_lie]
  simp_rw [smul_lie, gellMannMatrix_bracket_eq]
  simp_rw [smul_comm (↑(gellMann _ b c) : ℂ) (2 * Complex.I)]
  rw [← Finset.smul_sum]
  rw [show (2 * Complex.I) ^ 2 = (2 * Complex.I) * (2 * Complex.I) by ring]
  rw [← SemigroupAction.mul_smul (2 * Complex.I) (2 * Complex.I)]
  congr 1
  simp_rw [Finset.smul_sum, smul_smul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [← Finset.sum_smul]
  congr 1
  refine Finset.sum_congr rfl fun p _ => ?_
  ring

/-- The matrix Jacobi identity at three Gell-Mann matrices in the `⁅⁅·,·⁆,·⁆`
    cyclic form. Derived from Mathlib's `lie_jacobi` (the `⁅·,⁅·,·⁆⁆` form) by
    applying `lie_skew` to each outer bracket and rebalancing with `abel`. -/
private theorem gMM_jacobi (i j k : Fin 8) :
    ⁅⁅gellMannMatrix i, gellMannMatrix j⁆, gellMannMatrix k⁆
    + ⁅⁅gellMannMatrix j, gellMannMatrix k⁆, gellMannMatrix i⁆
    + ⁅⁅gellMannMatrix k, gellMannMatrix i⁆, gellMannMatrix j⁆ = 0 := by
  have h := lie_jacobi (gellMannMatrix i) (gellMannMatrix j) (gellMannMatrix k)
  rw [show ⁅⁅gellMannMatrix i, gellMannMatrix j⁆, gellMannMatrix k⁆
        = -⁅gellMannMatrix k, ⁅gellMannMatrix i, gellMannMatrix j⁆⁆ from by
        rw [← lie_skew],
      show ⁅⁅gellMannMatrix j, gellMannMatrix k⁆, gellMannMatrix i⁆
        = -⁅gellMannMatrix i, ⁅gellMannMatrix j, gellMannMatrix k⁆⁆ from by
        rw [← lie_skew],
      show ⁅⁅gellMannMatrix k, gellMannMatrix i⁆, gellMannMatrix j⁆
        = -⁅gellMannMatrix j, ⁅gellMannMatrix k, gellMannMatrix i⁆⁆ from by
        rw [← lie_skew]]
  linear_combination (norm := abel) -h

/-- The structure-constant Jacobi sum at `(a, i, j, k)`, cast to `ℂ`. This is
    the inner coefficient that surfaces when the three cyclic double-brackets
    of the matrix Jacobi are expanded via `gMM_doubleBracket` and combined. -/
private noncomputable def jacSumC (a i j k : Fin 8) : ℂ :=
  ∑ p : Fin 8,
    ((gellMann a p k : ℂ) * (gellMann p i j : ℂ)
      + (gellMann a p i : ℂ) * (gellMann p j k : ℂ)
      + (gellMann a p j : ℂ) * (gellMann p k i : ℂ))

/-- The matrix Jacobi identity `⁅⁅·,·⁆,·⁆ + cyc = 0` rewritten via the bridge:
    the three cyclic terms combine into a single sum over `a` of `jacSumC`
    times `λ_a`, scaled by `(2i)²`. This is the form that meets linear
    independence in the capstone. -/
private theorem gMM_jacobi_expand (i j k : Fin 8) :
    (2 * Complex.I) ^ 2 • ∑ a : Fin 8, jacSumC a i j k • gellMannMatrix a = 0 := by
  have hjac := gMM_jacobi i j k
  rw [gMM_doubleBracket i j k, gMM_doubleBracket j k i, gMM_doubleBracket k i j]
    at hjac
  rw [← smul_add, ← smul_add, ← Finset.sum_add_distrib,
      ← Finset.sum_add_distrib] at hjac
  convert hjac using 2
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [← add_smul, ← add_smul]
  congr 1
  simp [jacSumC, Finset.sum_add_distrib]

/-- **The `su(3)` structure constants satisfy the Jacobi condition** — derived
    structurally from the matrix-commutator bridge rather than by exhausting
    `8⁴` index quadruples.

    The proof is a four-step composition: the matrix Jacobi (free on
    `Matrix (Fin 3) (Fin 3) ℂ`, inherited from `LieAlgebra.ofAssociativeAlgebra`)
    expands via the bridge twice (`gMM_doubleBracket × 3`, combined in
    `gMM_jacobi_expand`) into `(2i)² · ∑_a (jacSumC a i j k) · λ_a = 0`. Linear
    independence of the eight `gellMannMatrix` (`gellMannMatrix_linearIndependent`)
    extracts per-`a` coefficient vanishing; `(2i)² ≠ 0` divides out; and
    `Complex.ofReal` casts the resulting `ℂ`-identity back to `ℝ` — exactly the
    `SatisfiesJacobi gellMann` form.

    With `gellMann_isAntisym` this certifies the Gell-Mann table is a genuine
    Lie-algebra structure-constant system. The earlier eight `8³`-case slices
    (`jacAt0 … jacAt7`) are retired in favour of this structural route. -/
theorem gellMann_satisfiesJacobi : SatisfiesJacobi gellMann := by
  intro a i j k
  have hjac := gMM_jacobi_expand i j k
  rw [Finset.smul_sum] at hjac
  simp_rw [smul_smul] at hjac
  -- Apply linear independence to extract the (2i)² · jacSumC coefficient.
  have hLI := Fintype.linearIndependent_iff.mp gellMannMatrix_linearIndependent
    (fun a => (2 * Complex.I) ^ 2 * jacSumC a i j k) hjac a
  have h2I_ne : ((2 * Complex.I) ^ 2 : ℂ) ≠ 0 := by simp [Complex.ext_iff]
  have hC : jacSumC a i j k = 0 :=
    (mul_eq_zero.mp hLI).resolve_left h2I_ne
  -- Cast the ℂ-valued vanishing back to ℝ via `push_cast`.
  have hReal : ((∑ p, (gellMann a p k * gellMann p i j
                       + gellMann a p i * gellMann p j k
                       + gellMann a p j * gellMann p k i) : ℝ) : ℂ) = 0 := by
    push_cast
    simpa only [jacSumC] using hC
  exact_mod_cast hReal

/-- **`su(3)` as a valid structure-constant table** — the Gell-Mann table
    bundled with its antisymmetry and (matrix-derived) Jacobi proofs. -/
noncomputable def su3ValidSC : ValidSC 8 :=
  ⟨gellMann, gellMann_isAntisym, gellMann_satisfiesJacobi⟩

/-- **The QCD gauge algebra `su(3)` as a Mathlib `LieAlgebra ℝ`.** Obtained
    purely by instance resolution through the generic `ValidSC` machine: the
    structure-constant table, once shown antisymmetric and Jacobi-satisfying,
    mints the full Lie-algebra structure. The eight gluon generators of the
    strong interaction, as a kernel-checked Lie algebra — with the Jacobi
    identity flowing structurally from the matrix commutator rather than from
    a heartbeat-budgeted case-bash. -/
noncomputable example : LieAlgebra ℝ su3ValidSC.Carrier := inferInstance

/-! #### Generic Yang-Mills field-strength bracket term

The `[A_μ, A_ν]` self-interaction term of the Yang-Mills field strength
`F_μν = ∂_μ A_ν - ∂_ν A_μ + [A_μ, A_ν]`. The `∂` term still needs the
in-house exterior derivative on 𝔤-valued forms (charter Layer 7);
this section provides the `[A_μ, A_ν]` half for *any* `ValidSC` table —
not just su(2). With both su(2) and su(3) now packaged as `ValidSC`
witnesses (sessions 457 and 464), the same definition specialises to
both gauge algebras and is ready to plug into any constructive lattice
gauge theory build that comes through the `bracketSC` interface. -/

/-- **Generic field-strength bracket term `[A_μ, A_ν]`** for any
    `ValidSC n` table. For a gauge potential `A : Fin 4 → Fin n → ℝ`
    (four spacetime components, each a Lie-algebra element of `v.Carrier`),
    this is the non-abelian self-interaction term that the abelian
    placeholder `CurvatureForm` erases. -/
noncomputable def validSCFieldStrengthBracket {n : ℕ} (v : ValidSC n)
    (A : Fin 4 → Fin n → ℝ) (μ ν : Fin 4) : Fin n → ℝ :=
  bracketSC v.f (A μ) (A ν)

/-- The generic field-strength bracket term is **antisymmetric** in the
    spacetime indices: `[A_μ, A_ν] = -[A_ν, A_μ]` — the algebraic analogue
    of `F_μν = -F_νμ`. Follows from `bracketSC_skew` applied to the
    bundled antisymmetry proof. -/
theorem validSCFieldStrengthBracket_antisymm {n : ℕ} (v : ValidSC n)
    (A : Fin 4 → Fin n → ℝ) (μ ν : Fin 4) :
    validSCFieldStrengthBracket v A μ ν =
      - validSCFieldStrengthBracket v A ν μ :=
  bracketSC_skew v.f v.antisym (A μ) (A ν)

/-- The diagonal generic field-strength bracket term vanishes: `[A_μ, A_μ] = 0`.
    Follows from `bracketSC_self`. -/
theorem validSCFieldStrengthBracket_diag {n : ℕ} (v : ValidSC n)
    (A : Fin 4 → Fin n → ℝ) (μ : Fin 4) :
    validSCFieldStrengthBracket v A μ μ = 0 :=
  bracketSC_self v.f v.antisym (A μ)

/-- **The `su(3)` (Gell-Mann) Yang-Mills field-strength bracket term**.
    Specialises `validSCFieldStrengthBracket` to the Gell-Mann
    structure-constant table. Gives the `[A_μ, A_ν]` self-interaction
    term of QCD — the gluon self-coupling that distinguishes QCD from
    QED (where the analogous bracket vanishes). -/
noncomputable def gellMannFieldStrengthBracket
    (A : Fin 4 → Fin 8 → ℝ) (μ ν : Fin 4) : Fin 8 → ℝ :=
  validSCFieldStrengthBracket su3ValidSC A μ ν

/-- The `su(3)` field-strength bracket inherits antisymmetry. -/
theorem gellMannFieldStrengthBracket_antisymm
    (A : Fin 4 → Fin 8 → ℝ) (μ ν : Fin 4) :
    gellMannFieldStrengthBracket A μ ν =
      - gellMannFieldStrengthBracket A ν μ :=
  validSCFieldStrengthBracket_antisymm su3ValidSC A μ ν

/-- The `su(3)` field-strength bracket vanishes on the diagonal. -/
theorem gellMannFieldStrengthBracket_diag
    (A : Fin 4 → Fin 8 → ℝ) (μ : Fin 4) :
    gellMannFieldStrengthBracket A μ μ = 0 :=
  validSCFieldStrengthBracket_diag su3ValidSC A μ

/-- For a genuinely non-abelian su(3) gauge potential, the `su(3)`
    field-strength bracket term is **non-zero** — the gluon self-coupling
    that QED lacks. Here `A` points along the first Gell-Mann generator
    `e₈ 0 = λ₁` in spacetime direction 0 and along `e₈ 1 = λ₂` in
    direction 1, giving `[A₀, A₁] = [λ₁, λ₂] = λ₃ ≠ 0`
    (the first Gell-Mann commutation relation, kernel-checked via
    `gellMann_bracket_e0_e1`). -/
theorem gellMannFieldStrengthBracket_ne_zero :
    gellMannFieldStrengthBracket
      (fun μ => if μ = 0 then e8 0 else e8 1) 0 1 ≠ 0 := by
  have h : gellMannFieldStrengthBracket
            (fun μ => if μ = 0 then e8 0 else e8 1) 0 1
         = bracketSC gellMann (e8 0) (e8 1) := by
    simp [gellMannFieldStrengthBracket, validSCFieldStrengthBracket, su3ValidSC]
  rw [h, gellMann_bracket_e0_e1]
  intro hcontra
  have h2 := congrFun hcontra 2
  simp [e8] at h2

end GaugeLieAlgebra

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry CurvatureForm
assert_no_sorry IsAntiSelfDualBundle
assert_no_sorry IsSelfDualBundle
assert_no_sorry IsYangMillsBundle
assert_no_sorry RiemannianMetricPlaceholder
assert_no_sorry bianchi_identity_bundle
assert_no_sorry covariantExteriorDerivative
assert_no_sorry hodgeStarLieAlg2Form
assert_no_sorry localFieldStrength
assert_no_sorry selfDual_is_yangMills
assert_no_sorry antiSelfDual_is_yangMills
assert_no_sorry yangMillsAction_nonneg
assert_no_sorry yangMillsActionBundle
assert_no_sorry CurvatureForm.equivariant
assert_no_sorry CurvatureForm.is_horizontal
assert_no_sorry localFieldStrength_eq_dA_plus_AwedgeA
assert_no_sorry secondChernNumber
assert_no_sorry yangMills_topological_bound
end PhysProof
-- ============================================================
-- Manual guards: genuine su(2) Lie bracket (session 453)
namespace PhysProof.GaugeLieAlgebra
assert_no_sorry bracketSC_add_left
assert_no_sorry bracketSC_add_right
assert_no_sorry bracketSC_smul_left
assert_no_sorry bracketSC_self
assert_no_sorry bracketSC_skew
assert_no_sorry epsilon_isAntisym
assert_no_sorry su2Bracket_self
assert_no_sorry su2Bracket_skew
assert_no_sorry su2Bracket_e0_e1
assert_no_sorry su2Bracket_ne_zero
assert_no_sorry su2_jacobi
assert_no_sorry bracketSC_smul_right
assert_no_sorry su2_leibniz
assert_no_sorry su2_satisfiesJacobi
assert_no_sorry sum_reindex4
assert_no_sorry bracketSC_double_expand
assert_no_sorry bracketSC_jacobi_of_satisfiesJacobi
assert_no_sorry bracketSC_neg_left
assert_no_sorry bracketSC_leibniz
assert_no_sorry ValidSC.instLieRing
assert_no_sorry ValidSC.instLieAlgebra
assert_no_sorry gellMann_isAntisym
assert_no_sorry gellMann_bracket_e0_e1
assert_no_sorry gellMann_bracket_e0_e2
assert_no_sorry gellMann_bracket_e1_e2
assert_no_sorry gellMann_bracket_e3_e4
assert_no_sorry gellMann_bracket_e3_e7
assert_no_sorry gellMann_bracket_e4_e7
assert_no_sorry gellMann_bracket_e5_e7
assert_no_sorry gellMann_bracket_e6_e7
assert_no_sorry gellMann_bracket_e5_e6
assert_no_sorry gellMann_cartan_commutes
assert_no_sorry gellMann_cartan_maximality
assert_no_sorry gellMann_centralizer_of_e7
assert_no_sorry gellMann_isospin_subalgebra_closed
assert_no_sorry gellMann_isospin_subspace_closed
assert_no_sorry gellMann_ad_cartan_preserves_offdiagonal
assert_no_sorry gellMann_ad_e2_isospin_rotation
assert_no_sorry gellMann_ad_e2_vspin_rotation
assert_no_sorry gellMann_ad_e2_uspin_rotation
assert_no_sorry gellMann_ad_e7_isospin_trivial
assert_no_sorry gellMann_ad_e7_vspin_rotation
assert_no_sorry gellMann_ad_e7_uspin_rotation
assert_no_sorry gellMann_vspin_doublet_in_cartan
assert_no_sorry gellMann_uspin_doublet_in_cartan
assert_no_sorry gellMann_isospin_doublet_in_cartan
assert_no_sorry gellMann_ad_v3_vspin_normalized
assert_no_sorry gellMann_ad_u3_uspin_normalized
assert_no_sorry gellMann_T3_eq_V3_sub_U3
assert_no_sorry gellMann_e7_eq_V3_add_U3
assert_no_sorry gellMann_v3_u3_commute
assert_no_sorry gellMann_satisfiesJacobi
assert_no_sorry su3ValidSC
assert_no_sorry gellMannMatrix
assert_no_sorry gellMannMatrix_isHermitian
assert_no_sorry gellMannMatrix_traceless
assert_no_sorry gellMannMatrix_I_smul_skewHermitian
assert_no_sorry gellMannMatrix_bracket_0_1
assert_no_sorry gellMannMatrix_bracket_3_4
assert_no_sorry gellMannMatrix_bracket_eq
assert_no_sorry gellMannMatrix_linearIndependent
assert_no_sorry fieldStrengthBracket_antisymm
assert_no_sorry fieldStrengthBracket_diag
assert_no_sorry fieldStrengthBracket_ne_zero
assert_no_sorry validSCFieldStrengthBracket
assert_no_sorry validSCFieldStrengthBracket_antisymm
assert_no_sorry validSCFieldStrengthBracket_diag
assert_no_sorry gellMannFieldStrengthBracket
assert_no_sorry gellMannFieldStrengthBracket_antisymm
assert_no_sorry gellMannFieldStrengthBracket_diag
assert_no_sorry gellMannFieldStrengthBracket_ne_zero
end PhysProof.GaugeLieAlgebra
-- ============================================================
