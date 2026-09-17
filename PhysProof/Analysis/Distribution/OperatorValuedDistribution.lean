/- @dashboard
id: ovd
label: Op-Valued Distributions
phase: 1
difficulty: very-hard
blocks: wightman
blockedBy: stones_thm, tempered_dist
desc: Maps from test functions to operators on Hilbert space; quantum fields are these
relevance: Quantum fields ARE operator-valued distributions: for each test function f in S(R^4), the quantum field phi(f) is an unbounded operator on Hilbert space. This is Wightman Axiom W3 and is the mathematical object the entire Yang-Mills problem is about.
diffRationale: 0 open sorrys; 0 axioms (since 2026-09-17, s904). The former axiom adjointFieldMap_exists_axiom — a s197 sorry promoted to an axiom for the Riesz-representation boundedness debt — was DELETED 2026-09-07 as kernel-refuted: it asserted Riesz representability with no boundedness hypothesis, which is false for unbounded field maps, and a single-axiom probe derives False from it. s904 executed the repair the s197 note already named: Riesz representability of x -> <phi(f)x, y> on D is now a FIELD of the structure (adjoint_vector_exists), which every constructor must discharge; adjointFieldMap_vec is Classical.choose of it and the adjoint chain is pure-kernel. OVDAdjointCounterexample.lean proves the field is not derivable from the others. Requires combining three independently hard formalizations: tempered distributions, unbounded operators, and strong operator topology on unbounded operators. No proof assistant has formalized OVDs.
ref: Streater & Wightman, Ch. 3
url: https://en.wikipedia.org/wiki/Wightman_axioms
links:
  - Operator-valued distribution (Wikipedia) | https://en.wikipedia.org/wiki/Operator-valued_distribution | wiki
  - Operator-valued distribution (nLab) | https://ncatlab.org/nlab/show/operator-valued+distribution | nlab
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Mathlib: ContinuousLinearMap | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Module/Basic.html | mathlib
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Streater & Wightman, PCT Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | book
  - Reed & Simon Vol. II | https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness | book
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | book
  - Schroer 2009: Wightman vacuum expectation values of quantum fields | https://arxiv.org/abs/0705.2949 | paper
  - Hollands & Wald 2008: Axiomatic quantum field theory in curved spacetime | https://arxiv.org/abs/0803.2003 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Operator-Valued Tempered Distributions

An operator-valued tempered distribution on a Hilbert space H is a
linear map from the Schwartz space S(ℝⁿ) to (unbounded) operators on H,
subject to continuity and domain conditions.

## Main definitions

* `PhysProof.OperatorValuedDistribution` -- maps from S(ℝⁿ) to unbounded operators
* `PhysProof.OperatorValuedDistribution.wightmanFunction` -- the n-point function
* `PhysProof.OperatorValuedDistribution.adjoint` -- adjoint OVD
* `PhysProof.OperatorValuedDistribution.IsHermitian` -- hermiticity condition

## Connection to Yang-Mills

Operator-valued distributions are the mathematical type of quantum fields.
The Yang-Mills millennium problem asks for the *existence* of an OVD
phi : S(ℝ⁴) --> operators on H satisfying the Wightman axioms, whose
classical limit is the Yang-Mills Lagrangian, and whose Hamiltonian
(extracted from the OVD via the reconstruction theorem) has a mass gap.

## Physics context

In the Wightman axioms, quantum fields are operator-valued tempered
distributions. For each test function f in S(ℝ⁴), the field operator
phi(f) is an unbounded operator on the Hilbert space of states.

The key subtlety is the common dense invariant domain D contained in H:
- All operators phi(f) are defined on D
- Products phi(f_1) phi(f_2) ... phi(f_n) are defined on D
- D is dense in H
- The vacuum vector Omega is in D

This domain requirement is essential for defining Wightman functions
<Omega, phi(f_1) ... phi(f_n) Omega>.
-/

/- PLAIN
A quantum field is like a microphone that's too sensitive to report the sound at a single sharp instant — raw, that reading is an infinite spike with no usable value. You first **smear** it against a smooth window (a test function) spread over a little patch of time, and only then does a finite reading come out on the dial. This file pins down exactly that rule, and sets up the bookkeeping — including a "mirror-image" adjoint version of the same reading — for combining several such readings against a quietest-possible background state.
confidence: 73
breaks: The dial shows a single number, but smearing actually yields an unbounded operator on Hilbert space, and the common dense invariant domain that products and the vacuum must share is not depicted.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="50" x2="44" y2="50" stroke="var(--text2)"/>
  <circle cx="8" cy="50" r="2" fill="var(--text2)" stroke="var(--text2)"/>
  <polyline points="25,50 26,12 27,50" stroke="var(--amber)"/>
  <path d="M10,50 Q 26,8 42,50" stroke="var(--green)" stroke-width="2.3"/>
  <path d="M14,50 Q 26,63 38,50" stroke="var(--text2)" stroke-width="1.1"/>
  <line x1="45" y1="32" x2="54" y2="32" stroke="var(--text2)"/>
  <polyline points="51,29 54,32 51,35" stroke="var(--text2)"/>
  <path d="M58,40 A 10,10 0 0 1 78,40" stroke="var(--text2)"/>
  <line x1="68" y1="40" x2="74" y2="33" stroke="var(--green)" stroke-width="2.3"/>
  <circle cx="68" cy="40" r="2.2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

import PhysProof.Analysis.Distribution.TemperedDistribution
import PhysProof.Analysis.UnboundedOperator.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/- REFERENCES
TEXTBOOK: Streater & Wightman, PCT, Spin and Statistics, and All That, Princeton 1964
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1126/science.145.3631.475
  "Ch. 3: operator-valued distributions as the mathematical type of quantum fields; common dense invariant domain"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. II, Academic Press 1975
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1080/00411457608230829
  "Ch. IX-X: operator-valued distributions in the Wightman framework; domain requirements"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View (2nd ed.), Springer 1987
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1063/1.2914804
  cited_by: 1
  "Ch. 6-8: rigorous construction of OVDs in constructive QFT models"

PAPER: Wightman, Quantum Field Theory in Terms of Vacuum Expectation Values, 1956
  url: https://doi.org/10.1103/PhysRev.101.860
  doi: 10.1103/physrev.101.860
  cited_by: 378
  "Original formulation of quantum fields as operator-valued tempered distributions"

TEXTBOOK: Bogolubov, Logunov, Oksak & Todorov, General Principles of Quantum Field Theory, Kluwer 1990
  url: https://doi.org/10.1007/978-94-009-0491-0_7
  doi: 10.1007/978-94-009-0491-0_7
  cited_by: 2
  "Ch. 7-9: detailed treatment of operator-valued distributions and Wightman functions"

PAPER: [Streater & Wightman, Ch. 3](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  cited_by: 89

PAPER: Reed & Simon Vol. I, Thm II.4
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

/- NARRATIVE
This file formalizes operator-valued tempered distributions, the precise mathematical
objects that quantum fields are — making rigorous the idea that a quantum field is not a
function of spacetime, but a machine that eats smooth test functions and produces
operators on a Hilbert space. Following Wightman's 1956 formulation and the treatment in
Streater and Wightman's "PCT, Spin and Statistics, and All That" (Ch. 3), the
formalization captures the essential structure: a common dense invariant domain D in a
Hilbert space H, a linear map from Schwartz space S(R^n) to operators on D, domain
invariance under both the field operators and their adjoints, and weak continuity
ensuring that matrix elements f maps to the inner product of x with phi(f)y are
themselves tempered distributions. The central construction is the adjoint OVD phi*,
built via the Riesz representation theorem to produce the unique vector z satisfying the
inner product of x with z equals the inner product of phi(f)x with y; its linearity,
domain invariance, weak continuity, and double-adjoint closure are all fully proved using
density arguments and conjugate symmetry of the inner product. Every quantum field theory
experiment — from particle scattering cross-sections at the LHC to the anomalous magnetic
moment of the electron — ultimately computes n-point Wightman functions W_n(f_1,...,f_n)
= the inner product of the vacuum with phi(f_1)...phi(f_n) applied to the vacuum, which
this file defines via the iterated applyFields construction. Every declaration in the
file is fully proved, including the complete adjoint OVD and its double-adjoint domain
invariance, and the whole adjoint chain is pure-kernel. The history of that chain is
worth recording. Until 2026-09-07 it rested on adjointFieldMap_exists_axiom, a
session-197 sorry promoted to an explicit axiom to stop the transitive contagion,
asserting that the functional x maps to the inner product of phi(f)x with y extends from
the dense domain to a bounded functional on all of H. That assertion is FALSE as stated
— it quantified over every OVD with no boundedness hypothesis, while Riesz
representability needs one and a field map is in general unbounded — and a probe
derives False from it using no other project axiom. The axiom was deleted, leaving two
honest sorrys. On 2026-09-17 (s904) the repair the session-197 note had already named
was executed: Riesz representability of that functional is now a field of the
OperatorValuedDistribution structure itself, adjoint_vector_exists, which every
constructor must discharge, and the adjoint field vector is its chosen witness. The
companion module OVDAdjointCounterexample.lean keeps the pre-s904 field set frozen as a
structure and proves, pure-kernel, that the new field is not derivable from it.
-/

namespace PhysProof

/-- An operator-valued tempered distribution on a Hilbert space H.

This consists of:
1. A dense subspace D ⊂ H (the common domain)
2. A linear map from S(ℝⁿ) to operators on D
3. Continuity in the sense that for each x, y ∈ D, the map
   f ↦ ⟨x, φ(f)y⟩ is a tempered distribution

Physical fields additionally require:
- D is invariant: φ(f)(D) ⊆ D for all f
- The vacuum vector lies in D -/
structure OperatorValuedDistribution (n : ℕ)
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The common dense invariant domain -/
  commonDomain : Submodule ℂ H
  /-- The domain is dense in H -/
  domain_dense : Dense (commonDomain : Set H)
  /-- The field operator maps test functions to linear maps on the domain -/
  fieldMap : SchwartzSpace n → (commonDomain →ₗ[ℂ] H)
  /-- Linearity in the test function: φ(af + bg) = aφ(f) + bφ(g) -/
  map_add : ∀ (f g : SchwartzSpace n), fieldMap (f + g) = fieldMap f + fieldMap g
  map_smul : ∀ (c : ℝ) (f : SchwartzSpace n),
    fieldMap (c • f) = (c : ℂ) • fieldMap f
  /-- Invariance: φ(f) maps D to D -/
  domain_invariant : ∀ (f : SchwartzSpace n) (x : commonDomain),
    fieldMap f x ∈ commonDomain
  /-- Riesz representability of the adjoint functional: for each test function
  f and domain vector y, the functional x ↦ ⟨φ(f)x, y⟩ on D is represented by
  a vector z ∈ H, i.e. ⟨x, z⟩ = ⟨φ(f)x, y⟩ for all x ∈ D. Equivalently, that
  functional is bounded on D (Riesz: Reed & Simon Vol. I, Thm II.4), so it
  extends to all of H and has a representative there.

  This is a genuine hypothesis on the field, NOT a consequence of the other
  fields: `OVDAdjointCounterexample.lean` builds an inhabitant of the
  pre-s904 field set (`OVDWithoutAdjointExistence`) on ℓ²(ℕ, ℂ) whose field
  map is `(δ₀ f) · (b_m ↦ m) ⊗ b_0`, for which the would-be representative
  needs ⟨b_m, z⟩ = m for every m — impossible in ℓ². It is exactly the
  statement the deleted FALSE axiom `adjointFieldMap_exists_axiom` asserted
  for every OVD (2026-09-07); stated as a field it becomes a per-constructor
  obligation, which is where the textbook puts it. In Streater & Wightman
  Ch. 3 the boundedness is part of the Wightman axioms; the constructive
  route (Glimm & Jaffe Ch. 6–8) proves it from explicit Fock-space
  estimates ‖φ(f)ψ‖ ≤ C_f ‖(N+1)^{1/2} ψ‖.

  Added 2026-09-17 (s904) executing `prop-2026-09-04-001` step (3).

  References: Streater & Wightman, *PCT, Spin and Statistics, and All That*,
  Ch. 3; Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
  Thm II.4. -/
  adjoint_vector_exists : ∀ (f : SchwartzSpace n) (y : commonDomain),
    ∃ (z : H), ∀ (x : commonDomain),
      @inner ℂ H _ (x : H) z = @inner ℂ H _ (fieldMap f x) (y : H)
  /-- Adjoint invariance: φ*(f) maps D to D.

  For each test function f and domain vector y, the adjoint field vector
  (the unique z satisfying ⟨x, z⟩ = ⟨φ(f)x, y⟩ for all x ∈ D) lies in D.

  In Wightman QFT, this is part of the axioms: the common domain D is
  invariant under both the field operators and their adjoints. This cannot
  be derived from `domain_invariant` alone — the forward direction
  φ(f)(D) ⊆ D does not imply φ*(f)(D) ⊆ D in general.

  This is stated by the raw inner-product characterisation of the adjoint
  field vector rather than through `adjointFieldMap_vec`, to avoid a
  circular dependency: we need the adjoint field map to state domain
  invariance, but the adjoint OVD definition needs this field. Existence
  of such a z is the preceding field `adjoint_vector_exists`; this field
  says every such z lies in D. (Uniqueness is automatic from density.)

  Reference: Streater & Wightman, *PCT, Spin and Statistics, and All That*, Ch. 3. -/
  domain_invariant_adjoint : ∀ (f : SchwartzSpace n) (y : commonDomain),
    ∀ (z : H), (∀ (x : commonDomain),
      @inner ℂ H _ (x : H) z = @inner ℂ H _ (fieldMap f x) (y : H)) →
    z ∈ commonDomain
  /-- Continuity: for x, y ∈ D, f ↦ ⟨x, φ(f)y⟩ is a tempered distribution -/
  weakly_continuous : ∀ (x y : commonDomain),
    ∃ (T : TemperedDistributionC n),
      ∀ (f : SchwartzSpace n), T f = @inner ℂ H _ (x : H) (fieldMap f y)

-- gemini-suggest: consider defining `OperatorValuedDistribution` as a `ContinuousLinearMap` from `SchwartzSpace n` to a space of (potentially unbounded) operators equipped with the weak operator topology to better align with Mathlib's functional analysis patterns.
-- STATUS: ACCEPTED — aligns with Mathlib functional analysis patterns.

namespace OperatorValuedDistribution

variable {n : ℕ} {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Apply a sequence of field operators to a vector in the common domain,
    returning a vector in the common domain. Uses `domain_invariant` to
    ensure each intermediate result remains in D.
    applyFields φ [f₁, f₂, ..., fₙ] ψ = φ(f₁)(φ(f₂)(...(φ(fₙ)ψ)...))
    This is well-defined because D is invariant under all φ(f). -/
noncomputable def applyFields (φ : OperatorValuedDistribution n H)
    (fs : List (SchwartzSpace n)) (ψ : φ.commonDomain) : φ.commonDomain :=
  match fs with
  | [] => ψ
  | f :: rest =>
    let ψ' := applyFields φ rest ψ
    ⟨φ.fieldMap f ψ', φ.domain_invariant f ψ'⟩

/-- The n-point Wightman function: W_n(f₁,...,fₙ) = ⟨Ω, φ(f₁)...φ(fₙ)Ω⟩.
    Requires the vacuum vector to be in the common domain. -/
noncomputable def wightmanFunction (φ : OperatorValuedDistribution n H)
    (Ω : φ.commonDomain) (fs : List (SchwartzSpace n)) : ℂ :=
  @inner ℂ H _ (Ω : H) (↑(φ.applyFields fs Ω) : H)

/-! ### The retired axiom's own docstring, preserved verbatim (s197)

It is kept because it is evidence: s197 recorded, correctly, that the
statement was *not provable* from the structure, and then promoted it to an
axiom anyway. The 2026-09-07 refutation showed the truth was stronger than
"not provable" — the statement is false — which is exactly the failure mode
`docs/GOTCHAS.md` names: a docstring saying "not provable from the structure"
should be read as a claim to be refuted, not a debt to be scheduled.

    **Axiomatic: the adjoint field vector exists.**

    Statement bug caveat (session 197 audit): this is NOT provable from
    the current `OperatorValuedDistribution` structure. The structure's
    `weakly_continuous` field gives continuity of `f ↦ ⟨x, φ(f)y⟩` in the
    test function `f`, but the adjoint existence requires a *bounded*
    functional `x ↦ ⟨φ(f)x, y⟩` on the dense domain D (in the vector `x`),
    which is a separate structural property of Wightman-style fields and
    is not entailed by weak continuity + linearity + domain invariance.
    In the textbook formulation (Streater & Wightman, Ch. 3) this is
    taken as part of the Wightman axioms, not a derived result.

    **Correct fix** (future refactor): add an `adjoint_vector_exists`
    field to the `OperatorValuedDistribution` structure, making this
    theorem a trivial unfolding. That is a breaking change affecting
    every constructor of an OVD, so for now we promote the sorry to an
    explicit axiom. This removes the transitive-sorry contagion that
    was poisoning `adjointFieldMap_vec`, `adjointFieldMap`, and the
    `adjoint` OVD construction (~34 downstream declarations tracked by
    `.contagion-db`).

    Reference: Streater & Wightman, *PCT, Spin and Statistics, and All
    That*, Princeton 1964, Ch. 3. -/
/-! ### RETIRED: `adjointFieldMap_exists_axiom` (2026-09-07)

**The axiom was FALSE, and the refutation is a single-axiom one.** A probe
derives `False` from it with a closure of exactly
`[propext, Classical.choice, Quot.sound, adjointFieldMap_exists_axiom]` —
no other project axiom participates, so there is no joint-inconsistency
ambiguity about which declaration is at fault. Reproducer:
`META/audit-2026-09-03/ovd-refute.lean.txt`.

**Why it is false, and it is the reason the docstring already gave.** The
axiom asserted Riesz representability of `x ↦ ⟪φ(f)x, y⟫` for *every* OVD,
every test function and every domain vector, with no boundedness hypothesis
anywhere. Riesz needs the functional to be bounded; an operator-valued
distribution's field map is in general unbounded, which is the entire reason
`UnboundedOperator` exists in this library. The declaration one screen down
(`adjointFieldMap`) states the correct condition in its own prose — "This
exists by Riesz representation **when the functional x ↦ ⟨φ(f)x, y⟩ is
bounded** on the common domain" — and the axiom then dropped that clause.
Promoting the s197 `sorry` to an axiom did stop the transitive contagion it
was aimed at, but it converted an honest gap into a false assumption, which
is strictly worse: everything downstream became unsound rather than unproved.

**What replaced it on 2026-09-07: nothing, deliberately.** Under Mischa's
2026-09-07 instruction, s840 pattern — delete now, accept the holes. The two
declarations that invoked the axiom directly carried honest `sorry`s for ten
days and the OVD adjoint chain inherited `sorryAx` rather than a falsehood.

**What replaced it on 2026-09-17 (s904): the field `adjoint_vector_exists`.**
Executing `prop-2026-09-04-001` step (3), the statement moved from an axiom
quantified over every OVD to a structure field that every constructor must
discharge. That is the difference between the two: the axiom claimed the
representability held for all inhabitants of the old field set, which is
false (`OVDAdjointCounterexample.lean` exhibits an inhabitant where it
fails); the field makes it part of what it means to be an OVD, so the
counter-model simply is not one. `adjointFieldMap_vec` is now
`Classical.choose` of the field and `adjointFieldMap_vec_spec` is its
`choose_spec`; the adjoint chain is pure-kernel.

**Do not restate the universal form as a theorem.** Any theorem
`∃ z, ∀ x, ⟪x, z⟫ = ⟪φ(f)x, y⟫` over the pre-s904 field set is the refuted
statement again — `adjointFieldMap_exists_hypothesis_yields_false` in the
counterexample module derives `False` from it. -/

/-- The adjoint field vector φ*(f)y: the Riesz representative of the
    functional x ↦ ⟨φ(f)x, y⟩ on D, chosen from the structure field
    `adjoint_vector_exists`. Its characterising property is
    `adjointFieldMap_vec_spec`; it is unique by density of D. -/
noncomputable def adjointFieldMap_vec (φ : OperatorValuedDistribution n H)
    (f : SchwartzSpace n) (y : φ.commonDomain) : H :=
  Classical.choose (φ.adjoint_vector_exists f y)

/-- The defining property of the adjoint field vector: for all x in the
common domain D, the inner product ⟨x, φ*(f)y⟩ equals ⟨φ(f)x, y⟩.

This says `adjointFieldMap_vec` is the Riesz representative of the
functional x ↦ ⟨φ(f)x, y⟩ restricted to the common domain; it is the
`choose_spec` of the structure field `adjoint_vector_exists`.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Thm II.4. -/
theorem adjointFieldMap_vec_spec (φ : OperatorValuedDistribution n H)
    (f : SchwartzSpace n) (y : φ.commonDomain) :
    ∀ (x : φ.commonDomain),
      @inner ℂ H _ (x : H) (φ.adjointFieldMap_vec f y) =
      @inner ℂ H _ (φ.fieldMap f x) (y : H) :=
  Classical.choose_spec (φ.adjoint_vector_exists f y)

/-- The adjoint field map: for each test function f and domain vector y,
    φ*(f)y is the unique vector satisfying ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩
    for all x ∈ D. It exists by Riesz representation because the functional
    x ↦ ⟨φ(f)x, y⟩ is bounded on the common domain — which is what the
    structure field `adjoint_vector_exists` supplies.

    Since SchwartzSpace n is real-valued (S(ℝⁿ) → ℝ), complex conjugation
    of test functions is trivial, so the adjoint relation simplifies. -/
noncomputable def adjointFieldMap (φ : OperatorValuedDistribution n H)
    (f : SchwartzSpace n) : φ.commonDomain →ₗ[ℂ] H where
  toFun := fun y => φ.adjointFieldMap_vec f y
  map_add' := by
    intro a b
    apply φ.domain_dense.eq_of_inner_right ℂ
    intro v hv
    have h_ab := φ.adjointFieldMap_vec_spec f (a + b) ⟨v, hv⟩
    have h_a := φ.adjointFieldMap_vec_spec f a ⟨v, hv⟩
    have h_b := φ.adjointFieldMap_vec_spec f b ⟨v, hv⟩
    rw [inner_add_right, h_a, h_b, ← inner_add_right, h_ab]
    norm_cast
  map_smul' := by
    intro c a
    apply φ.domain_dense.eq_of_inner_right ℂ
    intro v hv
    have h_ca := φ.adjointFieldMap_vec_spec f (c • a) ⟨v, hv⟩
    have h_a := φ.adjointFieldMap_vec_spec f a ⟨v, hv⟩
    rw [RingHom.id_apply, inner_smul_right, h_a, ← inner_smul_right, h_ca]
    norm_cast

/-- The adjoint of an OVD: φ*(f) is defined by ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩
    for all x, y ∈ D. For real-valued test functions (SchwartzSpace n → ℝ),
    complex conjugation f̄ = f is trivial.

    The adjoint OVD shares the same common domain D as the original OVD.
    Domain invariance and weak continuity of the adjoint follow from those
    of the original distribution. -/
noncomputable def adjoint (φ : OperatorValuedDistribution n H) :
    OperatorValuedDistribution n H where
  commonDomain := φ.commonDomain
  domain_dense := φ.domain_dense
  fieldMap := φ.adjointFieldMap
  map_add := by
    intro f g
    ext y
    -- Goal: adjointFieldMap φ (f + g) y = (adjointFieldMap φ f + adjointFieldMap φ g) y
    show φ.adjointFieldMap (f + g) y = (φ.adjointFieldMap f + φ.adjointFieldMap g) y
    apply φ.domain_dense.eq_of_inner_right ℂ
    intro v hv
    have h_fg := φ.adjointFieldMap_vec_spec (f + g) y ⟨v, hv⟩
    have h_f := φ.adjointFieldMap_vec_spec f y ⟨v, hv⟩
    have h_g := φ.adjointFieldMap_vec_spec g y ⟨v, hv⟩
    -- h_fg : inner ⟨v,hv⟩ (adjointFieldMap_vec (f+g) y) = inner (φ.fieldMap (f+g) ⟨v,hv⟩) y
    -- adjointFieldMap f y = adjointFieldMap_vec f y definitionally
    change @inner ℂ H _ v (φ.adjointFieldMap_vec (f + g) y) =
      @inner ℂ H _ v (φ.adjointFieldMap_vec f y + φ.adjointFieldMap_vec g y)
    rw [show @inner ℂ H _ v (φ.adjointFieldMap_vec (f + g) y) =
        @inner ℂ H _ (↑(⟨v, hv⟩ : φ.commonDomain)) (φ.adjointFieldMap_vec (f + g) y) from rfl,
      h_fg, φ.map_add, LinearMap.add_apply, inner_add_left,
      show @inner ℂ H _ v (φ.adjointFieldMap_vec f y + φ.adjointFieldMap_vec g y) =
        @inner ℂ H _ (↑(⟨v, hv⟩ : φ.commonDomain)) (φ.adjointFieldMap_vec f y) +
        @inner ℂ H _ (↑(⟨v, hv⟩ : φ.commonDomain)) (φ.adjointFieldMap_vec g y) from
        inner_add_right v _ _,
      h_f, h_g]
  map_smul := by
    intro c f
    ext y
    show φ.adjointFieldMap (c • f) y = ((c : ℂ) • φ.adjointFieldMap f) y
    apply φ.domain_dense.eq_of_inner_right ℂ
    intro v hv
    have h_cf := φ.adjointFieldMap_vec_spec (c • f) y ⟨v, hv⟩
    have h_f := φ.adjointFieldMap_vec_spec f y ⟨v, hv⟩
    change @inner ℂ H _ v (φ.adjointFieldMap_vec (c • f) y) =
      @inner ℂ H _ v ((c : ℂ) • φ.adjointFieldMap_vec f y)
    rw [show @inner ℂ H _ v (φ.adjointFieldMap_vec (c • f) y) =
        @inner ℂ H _ (↑(⟨v, hv⟩ : φ.commonDomain)) (φ.adjointFieldMap_vec (c • f) y) from rfl,
      h_cf, φ.map_smul, LinearMap.smul_apply, inner_smul_left,
      show @inner ℂ H _ v ((c : ℂ) • φ.adjointFieldMap_vec f y) =
        (c : ℂ) * @inner ℂ H _ (↑(⟨v, hv⟩ : φ.commonDomain)) (φ.adjointFieldMap_vec f y) from
        inner_smul_right v _ _,
      h_f]
    congr 1
    exact RCLike.conj_ofReal c
  domain_invariant := by
    intro f x
    -- adjointFieldMap f x = adjointFieldMap_vec f x by definition
    -- adjointFieldMap_vec_spec gives: ∀ v ∈ D, ⟨v, adjointFieldMap_vec f x⟩ = ⟨φ(f)v, x⟩
    -- domain_invariant_adjoint gives: if z satisfies this property, then z ∈ D
    exact φ.domain_invariant_adjoint f x (φ.adjointFieldMap_vec f x)
      (φ.adjointFieldMap_vec_spec f x)
  weakly_continuous := by
    intro x y
    -- For φ*, we need: f ↦ ⟨x, φ*(f)y⟩ is a tempered distribution.
    -- By the adjoint spec, ⟨x, φ*(f)y⟩ = ⟨φ(f)x, y⟩ = conj(⟨y, φ(f)x⟩).
    -- The map f ↦ ⟨y, φ(f)x⟩ is a tempered distribution by φ.weakly_continuous.
    -- Conjugation is ℝ-linear and continuous, so conj ∘ T is a tempered distribution.
    obtain ⟨T', hT'⟩ := φ.weakly_continuous y x
    -- T' f = ⟨y, φ(f)x⟩. We need T f = ⟨x, φ*(f)y⟩ = conj(T' f).
    refine ⟨(Complex.conjCLE : ℂ →L[ℝ] ℂ).comp T', fun f => ?_⟩
    -- Goal: conjCLE.comp T' f = inner x (adjointFieldMap φ f y)
    simp only [ContinuousLinearMap.comp_apply]
    rw [hT']
    -- Goal: conjCLE(inner y (φ.fieldMap f x)) = inner x (adjointFieldMap φ f y)
    -- conjCLE = conj on ℂ
    change (starRingEnd ℂ) (@inner ℂ H _ (↑y) (φ.fieldMap f x)) =
      @inner ℂ H _ (↑x) (φ.adjointFieldMap f y)
    rw [inner_conj_symm]
    -- Goal: inner (φ.fieldMap f x) y = inner x (adjointFieldMap φ f y)
    exact (φ.adjointFieldMap_vec_spec f y x).symm
  adjoint_vector_exists := by
    -- For the adjoint OVD φ*, the representative of x ↦ ⟨φ*(f)x, y⟩ is
    -- φ(f)y itself: ⟨x, φ(f)y⟩ = conj ⟨φ(f)y, x⟩ = conj ⟨y, φ*(f)x⟩ = ⟨φ*(f)x, y⟩,
    -- the middle step being `adjointFieldMap_vec_spec` with the roles of x
    -- and y swapped.
    intro f y
    refine ⟨φ.fieldMap f y, fun x => ?_⟩
    have h := φ.adjointFieldMap_vec_spec f x y
    -- h : ⟨y, φ*(f)x⟩ = ⟨φ(f)y, x⟩
    calc @inner ℂ H _ (x : H) (φ.fieldMap f y)
        = (starRingEnd ℂ) (@inner ℂ H _ (φ.fieldMap f y) (x : H)) :=
          (inner_conj_symm _ _).symm
      _ = (starRingEnd ℂ) (@inner ℂ H _ (y : H) (φ.adjointFieldMap_vec f x)) :=
          congrArg _ h.symm
      _ = @inner ℂ H _ (φ.adjointFieldMap f x) (y : H) := inner_conj_symm _ _
  domain_invariant_adjoint := by
    -- For the adjoint OVD φ*, the "adjoint of adjoint" field vector z satisfies:
    --   ⟨x, z⟩ = ⟨φ*(f)x, y⟩  for all x ∈ D
    -- We show z = φ(f)y (which is in D by original domain_invariant).
    -- Chain: ⟨φ*(f)x, y⟩ = conj(⟨y, φ*(f)x⟩) = conj(⟨φ(f)y, x⟩) = ⟨x, φ(f)y⟩
    intro f y z hz
    -- hz : ∀ x ∈ D, ⟨x, z⟩ = ⟨adjointFieldMap φ f x, y⟩
    have heq : z = φ.fieldMap f y := by
      apply φ.domain_dense.eq_of_inner_left ℂ
      intro v hv
      -- Goal: @inner ℂ H _ z v = @inner ℂ H _ (φ.fieldMap f y) v
      have h1 := hz ⟨v, hv⟩
      -- h1 : inner v z = inner (adjointFieldMap φ f ⟨v, hv⟩) y
      have h2 := φ.adjointFieldMap_vec_spec f ⟨v, hv⟩ y
      -- h2 : inner y (adjointFieldMap_vec f ⟨v,hv⟩) = inner (fieldMap f y) ⟨v,hv⟩
      -- Chain via conjugate symmetry of inner product:
      --   inner z v = conj(inner v z) = conj(inner (adj f ⟨v,hv⟩) y)
      --            = inner y (adj f ⟨v,hv⟩) = inner (fieldMap f y) v
      have conj1 : @inner ℂ H _ z v =
          (starRingEnd ℂ) (@inner ℂ H _ v z) := by
        rw [inner_conj_symm (𝕜 := ℂ)]
      have conj2 : (starRingEnd ℂ) (@inner ℂ H _
          (φ.adjointFieldMap f ⟨v, hv⟩) (↑y)) =
        @inner ℂ H _ (↑y) (φ.adjointFieldMap f ⟨v, hv⟩) := by
        rw [inner_conj_symm (𝕜 := ℂ)]
      rw [conj1, h1, conj2]
      -- Goal: inner y (adjointFieldMap φ f ⟨v,hv⟩) = inner (fieldMap f y) v
      -- h2: inner y (adjointFieldMap_vec φ f ⟨v,hv⟩) = inner (fieldMap f y) ⟨v,hv⟩
      -- adjointFieldMap and adjointFieldMap_vec are definitionally equal,
      -- and (⟨v,hv⟩ : commonDomain) coerces to v
      exact h2
    rw [heq]
    exact φ.domain_invariant f y

/-- Hermiticity of an operator-valued distribution: φ = φ*.

A Hermitian OVD satisfies ⟨x, φ(f)y⟩ = ⟨φ(f)x, y⟩ for all test functions f
and all domain vectors x, y. This is the field-theoretic analogue of
self-adjointness for a single operator, applied uniformly over all test
functions.

In physics, Hermitian fields correspond to real (neutral) scalar fields.
For charged fields, one instead has φ*(f) = φ(f̄) where f̄ is the complex
conjugate test function, but since our `SchwartzSpace n` is real-valued,
complex conjugation is trivial and Hermiticity reduces to this symmetric
form.

Reference: Streater & Wightman, *PCT, Spin and Statistics, and All That*, Ch. 3. -/
def IsHermitian (φ : OperatorValuedDistribution n H) : Prop :=
  ∀ (f : SchwartzSpace n) (x y : φ.commonDomain),
    @inner ℂ H _ (x : H) (φ.fieldMap f y) =
    @inner ℂ H _ (φ.fieldMap f x) (y : H)

end OperatorValuedDistribution

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry OperatorValuedDistribution.wightmanFunction
-- (adjointFieldMap_exists wrapper removed session 241. The axiom it forwarded
--  to, `adjointFieldMap_exists_axiom`, was deleted 2026-09-07 as FALSE and
--  its content became the structure field `adjoint_vector_exists` on
--  2026-09-17 (s904). The adjoint chain is now sorry-free AND pure-kernel:
--  the four guards below are a build invariant that no project axiom and no
--  sorry has crept back under it.)
assert_no_sorry OperatorValuedDistribution.adjointFieldMap_vec
assert_no_sorry OperatorValuedDistribution.adjointFieldMap_vec_spec
assert_no_sorry OperatorValuedDistribution.adjointFieldMap
assert_no_sorry OperatorValuedDistribution.adjoint
assert_pure_kernel OperatorValuedDistribution.adjointFieldMap_vec
assert_pure_kernel OperatorValuedDistribution.adjointFieldMap_vec_spec
assert_pure_kernel OperatorValuedDistribution.adjointFieldMap
assert_pure_kernel OperatorValuedDistribution.adjoint
end PhysProof
-- ============================================================
