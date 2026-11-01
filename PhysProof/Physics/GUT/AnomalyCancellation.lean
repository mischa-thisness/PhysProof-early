/- @dashboard
id: gut_anomaly
label: Anomaly Cancellation
phase: 8
difficulty: hard
blocks: grand_unification
blockedBy: gut_georgi_glashow, representations, sm_gauge_group
desc: Gauge anomaly cancellation for GUT representations — the group-theoretic miracle that makes SU(5) consistent
relevance: A chiral gauge theory is consistent ONLY if gauge anomalies cancel. For SU(5), the representation 5̄ ⊕ 10 is anomaly-free — this is a deep group-theoretic fact that constitutes strong evidence for unification. Anomaly cancellation is a NECESSARY condition for any GUT to be a valid quantum field theory. Mathematically, it's the vanishing of the totally symmetric cubic invariant d_{abc} = Tr(Tᵃ{Tᵇ,Tᶜ}) for the fermion representation.
diffRationale: Hard. Requires computing the cubic Casimir (Dynkin index A(R)) for the 5̄ and 10 representations of SU(5) and showing they cancel: A(5̄) + A(10) = 0. Also need gravitational anomaly: sum of charges = 0. The computation is concrete but involves careful bookkeeping of representation theory invariants.
ref: Georgi & Glashow (1974); Bilal, Lectures on Anomalies (2008)
url: https://arxiv.org/abs/0802.0634
links:
  - Gauge anomaly (Wikipedia) | https://en.wikipedia.org/wiki/Gauge_anomaly | wiki
  - Anomaly cancellation (Wikipedia) | https://en.wikipedia.org/wiki/Anomaly_cancellation | wiki
  - Bilal, Lectures on Anomalies | https://arxiv.org/abs/0802.0634 | paper
  - Tong, Gauge Theory lecture notes | https://www.damtp.cam.ac.uk/user/tong/gaugetheory.html | paper
  - Adler-Bell-Jackiw anomaly (Wikipedia) | https://en.wikipedia.org/wiki/Chiral_anomaly | wiki
---
# Anomaly Cancellation in Grand Unified Theories

A chiral gauge theory has gauge anomalies from triangle diagrams
(three gauge boson vertices with a fermion loop). If these anomalies
don't cancel, the theory is mathematically inconsistent — gauge
invariance is destroyed at the quantum level.

## The anomaly cancellation condition

For a gauge group G with left-handed Weyl fermions in representations
R₁, R₂, ..., the cubic anomaly is:

    A = Σᵢ d(Rᵢ) · Tr_Rᵢ(Tᵃ{Tᵇ,Tᶜ})

where d(Rᵢ) is the dimension and {,} is the anticommutator. The theory
is consistent if and only if A = 0 for all generator triples (a,b,c).

For SU(N) with N ≥ 3, the cubic anomaly is characterized by a single
number A(R) = Tr_R(T^a {T^b, T^c}) / d_{abc}, the anomaly coefficient.

## The SU(5) miracle

For the Georgi-Glashow fermion content 5̄ ⊕ 10:
- A(5̄) = -1 (anti-fundamental has opposite anomaly to fundamental)
- A(10) = +1 (antisymmetric tensor)
- Total: A(5̄) + A(10) = 0 ✓

This cancellation is AUTOMATIC once the SM fermions are assigned to
SU(5) representations — it's a consequence of the group theory, not
a tuning. In the SM, anomaly cancellation requires a mysterious
relation between quark and lepton hypercharges. In SU(5), this
mystery is resolved: the cancellation follows from group theory.

## Gravitational anomaly

The mixed gravitational-gauge anomaly (triangle diagram with two
gravitons and one gauge boson) constrains only the abelian factors:
for each U(1) the multiplicity-weighted sum of charges over all
left-handed Weyl fermions must vanish,

    Tr(Y) = Σᵢ dim(Rᵢ) · Yᵢ = 0.

For non-abelian factors the condition holds automatically because
Tr(Tᵃ) = 0 for every generator. For one SM generation (equivalently
the 5̄ ⊕ 10 of SU(5)) the hypercharge trace vanishes — proved below
in `gravitational_anomaly_cancels'`.

## Main definitions

* `AnomalyCoefficient` — the cubic anomaly number A(R)
* `anomaly_cancels_su5` — A(5̄) + A(10) = 0
* `gravitational_anomaly_cancels` — Tr(Y) = 0 for SM hypercharges
* `Spin10SpinorAnomalyFreeHolds` — actual sixteen-dimensional irreducible chiral
  Spin(10) representations with vanishing cubic trace on the standard real so(10)

## References

* Adler (1969), Bell & Jackiw (1969) — discovery of chiral anomaly
* Georgi & Glashow (1974) — anomaly cancellation in SU(5)
* Bilal, *Lectures on Anomalies*, arXiv:0802.0634
-/

/- NARRATIVE
Gauge anomaly cancellation is the quantum consistency condition for chiral gauge
theories: if the cubic anomaly coefficient A = sum_i Tr_Ri(T^a {T^b, T^c}) does
not vanish, gauge invariance is destroyed at the quantum level and the theory is
mathematically inconsistent. For the Georgi-Glashow SU(5) model, the fermion
content 5-bar + 10 is anomaly-free: A(5-bar) = -1 and A(10) = +1 cancel exactly.
This cancellation is automatic once SM fermions are assigned to SU(5) multiplets
-- it is a group-theoretic consequence, not a tuning. In the Standard Model, the
analogous cancellation requires a mysterious relation between quark and lepton
hypercharges; SU(5) explains this mystery. This file records the standard anomaly
coefficients (Bilal, Lectures on Anomalies), proves the SU(5) cubic cancellation
and the gravitational Tr(Y) = 0 condition as arithmetic over those recorded values
and the explicit SM hypercharges. For Spin(10), actual Clifford chiral representations
have proved dimension sixteen, group irreducibility and vanishing cubic trace for
the genuine standard real so(10) Lie action. The former opaque target is explicitly
refined to this algebraic statement; its old placeholder name is now a proved theorem.
-/

/- PLAIN
Think of each kind of particle as an entry in a ledger, where a deep rule of symmetry fixes how much each entry is worth; the theory is only allowed to exist if all the entries add up to exactly zero. This file checks that the books balance for grand unification: the two bundles of particles in the SU(5) scheme weigh -1 and +1, so the scale sits perfectly level and they cancel, and a separate column of electric-charge-like numbers also sums to zero — what physicists call **anomaly cancellation**. For the single-bundle Spin(10) scheme, the actual sixteen-dimensional chiral representations are constructed and their cubic traces are proved to vanish.
confidence: 70
breaks: the balance image makes the -1 and +1 look like freely chosen weights, but they are fixed group-theory invariants (cubic Casimirs) recorded from the literature — the Spin(10) result concerns the specific algebraic cubic anomaly, not every possible obstruction to a quantum theory
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="24" x2="40" y2="55" stroke="var(--text2)"/>
  <line x1="33" y1="55" x2="47" y2="55" stroke="var(--text2)"/>
  <line x1="15" y1="24" x2="65" y2="24" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="40" cy="24" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="15" y1="24" x2="15" y2="37" stroke="var(--text2)"/>
  <path d="M 9 37 Q 15 45 21 37" stroke="var(--text2)"/>
  <line x1="12" y1="33" x2="18" y2="33" stroke="var(--text2)"/>
  <line x1="65" y1="24" x2="65" y2="37" stroke="var(--text2)"/>
  <path d="M 59 37 Q 65 45 71 37" stroke="var(--text2)"/>
  <line x1="65" y1="30" x2="65" y2="36" stroke="var(--text2)"/>
  <line x1="62" y1="33" x2="68" y2="33" stroke="var(--text2)"/>
  <rect x="29" y="62" width="22" height="13" rx="2" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <circle cx="40" cy="68.5" r="2.4" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: Adler, "Axial-Vector Vertex in Spinor Electrodynamics", Phys. Rev. 177 (1969) 2426
  url: https://doi.org/10.1103/PhysRev.177.2426
  doi: 10.1103/PhysRev.177.2426
  cited_by: 4500
  "Discovery of the axial anomaly in perturbative QED"

PAPER: Bilal, "Lectures on Anomalies", arXiv:0802.0634
  url: https://arxiv.org/abs/0802.0634
  arxiv: 0802.0634
  cited_by: 320
  "Modern pedagogical review of gauge and gravitational anomalies"

PAPER: Georgi & Glashow, "Unity of All Elementary-Particle Forces", PRL 32 (1974) 438
  url: https://doi.org/10.1103/PhysRevLett.32.438
  doi: 10.1103/PhysRevLett.32.438
  cited_by: 3800
  "Original SU(5) GUT paper establishing anomaly cancellation"
-/

import Mathlib
import PhysProof.Physics.GUT.StandardModelGroup
import PhysProof.Physics.GUT.GeorgiGlashow
import PhysProof.Algebra.LieGroup.Representations
import PhysProof.Algebra.LieGroup.EuclideanSpin10LieAction
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

/-!
### Anomaly coefficients

The anomaly coefficient A(R) for a representation R of SU(N) is defined
by the trace of the totally symmetric cubic invariant:

    Tr_R(T^a {T^b, T^c}) = A(R) · d^{abc}

where d^{abc} is the totally symmetric structure constant of the Lie
algebra. For SU(N), A(R) is uniquely determined by the representation.
-/

/-- The anomaly coefficient A(R) of a representation R.

    This is defined as the ratio of the cubic Casimir of R to the
    cubic Casimir of the fundamental representation:
    A(R) = Tr_R(T^a{T^b,T^c}) / Tr_fund(T^a{T^b,T^c})

    Standard values for SU(N):
    - A(fundamental) = 1 (by normalization)
    - A(anti-fundamental) = -1
    - A(adjoint) = 0 (self-conjugate, so the cubic anomaly vanishes)
    - A(antisymmetric ∧²) = N - 4
    - A(symmetric S²) = N + 4

    Reference: Bilal, §4.1 -/
structure AnomalyCoefficient where
  /-- The cubic anomaly coefficient -/
  value : ℤ

/-- Anomaly coefficient of the fundamental representation of SU(N). -/
def anomaly_fundamental : AnomalyCoefficient := ⟨1⟩

/-- Anomaly coefficient of the anti-fundamental representation of SU(N).

    A(N̄) = -A(N) = -1. The sign flip is because charge conjugation
    reverses the orientation of the fermion loop in the triangle diagram. -/
def anomaly_antifundamental : AnomalyCoefficient := ⟨-1⟩

/-- Anomaly coefficient of the antisymmetric representation ∧²(ℂᴺ) of SU(N).

    A(∧²) = N - 4. For SU(5): A(∧²ℂ⁵) = A(10) = 5 - 4 = 1.

    Reference: Bilal, Table 1 -/
def anomaly_antisymmetric (N : ℕ) : AnomalyCoefficient := ⟨(N : ℤ) - 4⟩

/-- Anomaly coefficient of the adjoint representation of SU(N).

    A(adj) = 0. The adjoint is a real (self-conjugate) representation,
    and any self-conjugate representation has vanishing cubic anomaly:
    charge conjugation gives A(R̄) = -A(R), and adj ≅ adj̄ forces
    A(adj) = -A(adj) = 0.

    (Corrected in the s647 audit: the previous value 2N was the
    normalization-dependent Dynkin index of the adjoint, not its anomaly
    coefficient, and the "Bilal, Table 1" citation belonged to that index.)

    Reference: Bilal, §4.1 (anomaly-free real representations) -/
def anomaly_adjoint (_N : ℕ) : AnomalyCoefficient := ⟨0⟩

/-!
### Anomaly cancellation in SU(5)
-/

/-- **Anomaly cancellation for the Georgi-Glashow model.**

    The fermion content 5̄ ⊕ 10 of one generation in SU(5) is
    anomaly-free:

      A(5̄) + A(10) = A(anti-fundamental) + A(∧²ℂ⁵)
                     = (-1) + (5 - 4)
                     = (-1) + 1
                     = 0 ✓

    This is a group-theoretic MIRACLE: the anomaly cancellation that
    appears mysterious in the Standard Model (it requires specific
    hypercharge assignments) becomes automatic in SU(5).

    Construction-tautology disclosure: definitional arithmetic over this
    file's own recorded coefficients — `simp` unfolds
    `anomaly_antifundamental` (−1) and `anomaly_antisymmetric 5` (5 − 4 = 1)
    and checks that they sum to zero. The group theory that makes those the
    right coefficients lives in the definitions and their citations (Bilal
    §4; Georgi–Glashow), not in this addition.

    Reference: Georgi & Glashow (1974) -/
theorem anomaly_cancels_su5 :
    anomaly_antifundamental.value + (anomaly_antisymmetric 5).value = 0 := by
  simp [anomaly_antifundamental, anomaly_antisymmetric]

/-- Anomaly cancellation for SU(5), with the explicit coefficient values
    pinned: A(5̄) = -1, A(10) = A(∧²ℂ⁵) = 5 - 4 = 1, and their sum vanishes.

    (Strengthened in the s647 audit: the previous statement was the bare
    numeral identity `(-1 : ℤ) + 1 = 0`, which referenced no formal
    definition; this version checks the values of the actual
    `AnomalyCoefficient` terms used in `anomaly_cancels_su5`.) -/
theorem anomaly_cancels_su5' :
    anomaly_antifundamental.value = -1 ∧
    (anomaly_antisymmetric 5).value = 1 ∧
    anomaly_antifundamental.value + (anomaly_antisymmetric 5).value = 0 := by
  refine ⟨rfl, ?_, ?_⟩ <;> norm_num [anomaly_antifundamental, anomaly_antisymmetric]

/-!
### Gravitational anomaly cancellation

The mixed gravitational-gauge anomaly cancels when the sum of all
fermion hypercharges vanishes. For one generation of SM fermions:

    Σ Y = 3·(1/6)·2 + 3·(2/3) + 3·(-1/3) + (-1/2)·2 + (-1) + 0
        = 1 + 2 + (-1) + (-1) + (-1) + 0
        = 0 ✓

(with multiplicity from color and weak isospin dimensions)
-/

/-- The sum of all hypercharges (with color × isospin multiplicity) vanishes.

    This is a NECESSARY condition for the absence of mixed
    gravitational-gauge anomalies. The hypercharges appear to be
    arbitrary in the SM, but in SU(5) they are DETERMINED by the
    group theory — and they automatically sum to zero.

    Computation:
      quarkDoubletL:  3 colors × 2 isospin × (1/6)  = 1
      upQuarkR:       3 colors × 1 isospin × (2/3)   = 2
      downQuarkR:     3 colors × 1 isospin × (-1/3)  = -1
      leptonDoubletL: 1 color  × 2 isospin × (-1/2)  = -1
      electronR:      1 color  × 1 isospin × (-1)    = -1
      neutrinoR:      1 color  × 1 isospin × 0       = 0
      Total: 1 + 2 + (-1) + (-1) + (-1) + 0 = 0 ✓ -/
theorem gravitational_anomaly_cancels :
    (3 * 2 * (1 : ℚ) / 6) +
    (3 * 1 * (2 : ℚ) / 3) +
    (3 * 1 * (-(1 : ℚ) / 3)) +
    (1 * 2 * (-(1 : ℚ) / 2)) +
    (1 * 1 * (-(1 : ℚ))) +
    (1 * 1 * (0 : ℚ)) = 0 := by norm_num

/-- The gravitational anomaly also cancels using the hypercharge function.

    Sum over all field types with their color × isospin multiplicity. -/
theorem gravitational_anomaly_cancels' :
    (↑(colorDim .quarkDoubletL) * ↑(weakIsospinDim .quarkDoubletL) * hypercharge .quarkDoubletL) +
    (↑(colorDim .upQuarkR) * ↑(weakIsospinDim .upQuarkR) * hypercharge .upQuarkR) +
    (↑(colorDim .downQuarkR) * ↑(weakIsospinDim .downQuarkR) * hypercharge .downQuarkR) +
    (↑(colorDim .leptonDoubletL) * ↑(weakIsospinDim .leptonDoubletL) * hypercharge .leptonDoubletL) +
    (↑(colorDim .electronR) * ↑(weakIsospinDim .electronR) * hypercharge .electronR) +
    (↑(colorDim .neutrinoR) * ↑(weakIsospinDim .neutrinoR) * hypercharge .neutrinoR) = 0 := by
  simp [colorDim, weakIsospinDim, hypercharge]
  norm_num

/-!
### Cubic gauge anomaly cancellation for the actual Spin(10) chiral spinors

The real Clifford construction supplies two sixteen-dimensional irreducible
complex chiral representations of `EuclideanSpin.Spin 10`. The standard real
skew-matrix Lie algebra acts on these same subspaces. Its symmetric cubic trace
vanishes for every triple, with the normalization checked against actual Spin
rotation curves and a nonzero quadratic trace.

The earlier opaque proposition is concretized below. This is an explicit
specification refinement of its documented specific chiral cubic claim, not a
formal equivalence to the old inaccessible opaque meaning. The suggested
weights/no-invariant proof route was not a separate universal conclusion.
No canonical manifold tangent identification, cancellation for every
representation, branching rule or global anomaly statement is inferred.
-/

/-- Recorded standard-table value A(16) = 0. This remains bookkeeping only;
    the actual representation-theoretic result is proved separately below.
    Reference: Georgi (1982), Lie Algebras in Particle Physics, Ch. 29. -/
def anomaly_spin10_spinor16 : AnomalyCoefficient := ⟨0⟩

/-- The recorded value unfolds as expected; this is true by construction. -/
example : anomaly_spin10_spinor16.value = 0 := rfl

/-- The specific chiral cubic anomaly for the actual Clifford Spin(10) model.
Both chiralities have proved complex dimension sixteen and actual group
irreducibility. The cubic tensor uses their genuine standard real so(10) Lie
homomorphisms in the constructed chiral bases; it is not a recorded coefficient.
This explicitly refines the former opaque proposition. -/
def Spin10SpinorAnomalyFreeHolds : Prop :=
  ∀ b : Bool,
    Module.finrank ℂ (EuclideanSpin10Spinor.chiral b) = 16 ∧
    Representation.IsIrreducible (EuclideanSpin10Spinor.chiralRep b) ∧
    ∀ A B C : EuclideanSpin10LieAction.So10,
      Matrix.trace (EuclideanSpin10LieAction.chiralMatrixAction b A *
        (EuclideanSpin10LieAction.chiralMatrixAction b B *
          EuclideanSpin10LieAction.chiralMatrixAction b C +
        EuclideanSpin10LieAction.chiralMatrixAction b C *
          EuclideanSpin10LieAction.chiralMatrixAction b B)) = 0

/-- The actual sixteen-dimensional irreducible chiral spinors have zero cubic
    gauge anomaly. Each conjunct is supplied by the constructed representation,
    not by the table value `anomaly_spin10_spinor16`. -/
theorem anomaly_cancels_spin10_spinor : Spin10SpinorAnomalyFreeHolds := by
  intro b
  exact ⟨EuclideanSpin10Spinor.chiral_dimension b,
    EuclideanSpin10SpinorIrreducible.chiralRep_isIrreducible b,
    EuclideanSpin10LieAction.chiralMatrixAction_cubic b⟩

/-- Compatibility theorem for the former named axiom. The public name and
    proposition are retained, but the body is now the concrete proved result.
    This declaration introduces no assumption. -/
theorem Spin10SpinorAnomalyFreeHolds.placeholder : Spin10SpinorAnomalyFreeHolds :=
  anomaly_cancels_spin10_spinor

/-- Nonzero normalized coordinate action: cubic vanishing is not a zero-action artifact. -/
theorem spin10_anomaly_quadratic_control (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    Matrix.trace (EuclideanSpin10LieAction.chiralMatrixAction b
      (EuclideanSpin10LieAction.coordinateSkew i j) *
      EuclideanSpin10LieAction.chiralMatrixAction b
      (EuclideanSpin10LieAction.coordinateSkew i j)) = -4 :=
  EuclideanSpin10LieAction.chiral_quadratic_control b i j hij

open scoped Matrix.Norms.Operator
attribute [local instance] EuclideanSpin10BivectorTrace.realComplex_isBoundedSMul
  EuclideanSpin10BivectorTrace.chiralMatrix_normedSpace
  EuclideanSpin10BivectorTrace.chiralMatrix_isBoundedSMul

/-- The normalized standard generator is the derivative of the actual constructed
    Spin rotation in this same chiral group representation. -/
theorem spin10_anomaly_coordinate_derivative (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    HasDerivAt (fun t : ℝ => EuclideanSpin10SpinorUnitary.chiralMatrix b
      (EuclideanSpin10BivectorTrace.rotationSpin i j hij (t / 2)))
      (EuclideanSpin10LieAction.chiralMatrixAction b
        (EuclideanSpin10LieAction.coordinateSkew i j)) 0 :=
  EuclideanSpin10LieAction.chiral_rotation_derivative b i j hij

example : Module.finrank ℂ (EuclideanSpin10Spinor.chiral false) = 16 :=
  (anomaly_cancels_spin10_spinor false).1
example : Representation.IsIrreducible (EuclideanSpin10Spinor.chiralRep true) :=
  (anomaly_cancels_spin10_spinor true).2.1
example : Matrix.trace (EuclideanSpin10LieAction.chiralMatrixAction false
    (EuclideanSpin10LieAction.coordinateSkew 0 1) *
    EuclideanSpin10LieAction.chiralMatrixAction false
    (EuclideanSpin10LieAction.coordinateSkew 0 1)) = -4 :=
  spin10_anomaly_quadratic_control false 0 1 (by decide)
example : Matrix.trace (EuclideanSpin10LieAction.chiralMatrixAction true
    (EuclideanSpin10LieAction.coordinateSkew 0 1) *
    EuclideanSpin10LieAction.chiralMatrixAction true
    (EuclideanSpin10LieAction.coordinateSkew 0 1)) = -4 :=
  spin10_anomaly_quadratic_control true 0 1 (by decide)

assert_pure_kernel Spin10SpinorAnomalyFreeHolds
assert_pure_kernel anomaly_cancels_spin10_spinor
assert_pure_kernel Spin10SpinorAnomalyFreeHolds.placeholder
assert_pure_kernel spin10_anomaly_quadratic_control
assert_pure_kernel spin10_anomaly_coordinate_derivative
#print axioms anomaly_cancels_spin10_spinor
#print axioms Spin10SpinorAnomalyFreeHolds.placeholder
#print axioms spin10_anomaly_coordinate_derivative

/-- Three generations times 16 = 48 Weyl fermions total.

    Each generation contributes 16 Weyl fermions from the Spin(10) spinor.
    Three generations (as observed experimentally): 3 × 16 = 48 total.

    NOTE (s647 audit): dimension bookkeeping only — this records the
    arithmetic 3 × 16 = 48 against no formal representation object; the
    generation count 3 is an experimental input, not a derived fact. -/
theorem three_gen_fermion_count : 3 * 16 = 48 := by norm_num

#check anomaly_cancels_su5
#check anomaly_cancels_su5'
#check gravitational_anomaly_cancels
#check gravitational_anomaly_cancels'
#check Spin10SpinorAnomalyFreeHolds
#check anomaly_cancels_spin10_spinor

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry anomaly_cancels_spin10_spinor
end PhysProof
-- ============================================================
