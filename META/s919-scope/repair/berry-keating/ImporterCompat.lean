/- @dashboard
id: riemann_hypothesis
label: Riemann Hypothesis (Spectral Bridge)
phase: 10
difficulty: millennium
blocks:
blockedBy: spectral_thm, stones_thm, unbounded_basic
desc: Berry-Keating spectral interpretation -- RH zeros as eigenvalues of self-adjoint operator. Only the one-directional form (zeros ⊆ eigenvalues) is stated, and a diagonal operator satisfies it outright; the file's one RH-strength axiom is Mathlib's RiemannHypothesis itself (s919).
relevance: The spectral bridge between number theory and quantum physics. If the nontrivial zeros of zeta are eigenvalues of a self-adjoint operator, then RH reduces to spectral theory -- which PhysProof uniquely formalizes for unbounded operators.
diffRationale: Millennium-level. Both RH itself and the Berry-Keating conjecture are open. But the type signature connecting spectral theory to zeta zeros is a contribution even as a sorry.
ref: Berry & Keating (1999); Connes (1999); Loeffler & Stoll (2025)
url: https://en.wikipedia.org/wiki/Hilbert%E2%80%93P%C3%B3lya_conjecture
links:
  - Hilbert-Polya conjecture (Wikipedia) | https://en.wikipedia.org/wiki/Hilbert%E2%80%93P%C3%B3lya_conjecture | wiki
  - Riemann hypothesis (Wikipedia) | https://en.wikipedia.org/wiki/Riemann_hypothesis | wiki
  - Berry & Keating, H=xp and the Riemann zeros (1999) | https://doi.org/10.1088/0951-7715/12/4/301 | paper
  - Connes, Trace formula in noncommutative geometry (1999) | https://arxiv.org/abs/math/9811068 | paper
  - Montgomery pair correlation conjecture (Wikipedia) | https://en.wikipedia.org/wiki/Montgomery%27s_pair_correlation_conjecture | wiki
  - Mathlib: Riemann zeta function | https://leanprover-community.github.io/mathlib4_docs/Mathlib/NumberTheory/LSeries/ZetaEquiv.html | mathlib
  - Loeffler & Stoll, Formalizing the Riemann zeta function (2025) | https://arxiv.org/abs/2501.04348 | paper
  - Spectral theorem (PhysProof) | https://physproof.thisness.us/ | dashboard
integrity: 100
findings: 0
contagion: 0
---
# Riemann Hypothesis: The Spectral Bridge

This file formalizes the Berry-Keating spectral interpretation of the
Riemann Hypothesis as a bridge between number theory and quantum mechanics.

## The Berry-Keating Conjecture

The nontrivial zeros of the Riemann zeta function lie on the critical
line Re(s) = 1/2. Berry and Keating (1999) proposed that these zeros
are eigenvalues of a self-adjoint operator -- a quantum Hamiltonian
whose classical limit is H = xp (position times momentum). If such
an operator exists, the Riemann Hypothesis would follow from the
spectral theorem: self-adjoint operators have REAL eigenvalues, and
the critical line becomes Re(s) = 1/2 via the substitution s = 1/2 + it.

## Connection to PhysProof

PhysProof has unique infrastructure for this connection:
- `UnboundedOperator` -- the Berry-Keating operator is necessarily unbounded
- `IsSelfAdjoint` -- self-adjointness is the key condition for real spectrum
- constructed spectral decomposition (`diagPVM` + the `DiagonalRepresents`
  bridge since s726; the legacy `spectral_theorem` was deleted s797,
  prop-2026-08-02-004)
- `pointSpectrum` -- eigenvalue characterization

## Main definitions

* `BerryKeatingOperator` -- structure capturing a self-adjoint operator
  whose point spectrum encodes the nontrivial zeta zeros
* `berryKeatingConjecture` -- the nontrivial zeros of zeta are eigenvalues
* `spectralBridge` -- conditional form: a zero that admits the critical-line
  decomposition `hrec` has Re(s) = 1/2. The operator argument is not used;
  the conclusion is arithmetic on `hrec`
* `riemann_hypothesis_axiom` -- Mathlib's `RiemannHypothesis`, assumed (s919)

## Status

No theorem in this file is `sorry`'d. The conditional-form theorems
(`berryKeatingConjecture`, `spectralBridge`, `riemannHypothesis_conditional`)
are genuine proofs from explicit hypotheses. Since s919
`berryKeatingConjecture_unconditional` is PURE KERNEL: it is the diagonal
witness `berryKeatingOperator_exists_diagonal`, and no project axiom is involved.

The file declares one RH-strength axiom, `riemann_hypothesis_axiom`, whose
statement is Mathlib's `RiemannHypothesis` verbatim. From s250 to s918 the
same assumption was stated as `berry_keating_operator_existence_axiom :
BerryKeatingOperatorExistenceProperty` ("some Hilbert space carries a
`BerryKeatingOperator`, and every nontrivial zero is `1/2 + i·Im z`"). Session
919 proved, pure kernel, that this property is equivalent to Mathlib's
`RiemannHypothesis` (`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`).
Its operator half is a theorem (the diagonal witness), and its critical-line
half never mentions the operator. So the axiom was restated as RH and renamed.
The old name survives as a deprecated theorem with the old statement, proved
from the restated axiom. This remains a Millennium Prize Problem, and nothing
in this file is progress toward it: the axiom IS the problem, assumed.

**Session 711 statement-verification catch + diagonal instantiation.**
The `BerryKeatingOperator` structure encodes only the *forward* direction
(zeros → eigenvalues); it has no converse field and no critical-line
reconstruction, so the structure is strictly weaker than Berry-Keating
1999. Session 711 makes this weakness *exhibited* rather than merely
noted: `diagonalBerryKeatingOperator` instantiates the structure on
`ℓ²(ℕ, ℂ)` via the s583-s634 diagonal spectral arc (self-adjoint
`diagOpMax` over a choice-enumeration of the zeta-zero ordinates, which
are countable since the zero set is discrete — Mathlib `ZetaZeros.lean`),
and `berryKeatingOperator_exists_diagonal` proves the bare existential
`∃ H, Nonempty (BerryKeatingOperator H)` WITHOUT any project axiom. The RH-strength
content of the pre-s919 axiom lived only in its critical-line clause
(`BerryKeatingOperatorExistenceProperty`'s reconstruction conjunct),
never in bare `BerryKeatingOperator` existence. Session 919 made that exact:
the clause alone is equivalent to Mathlib's `RiemannHypothesis`
(`forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis`).
-/

/- NARRATIVE
The Berry-Keating conjecture (1999) proposes that the nontrivial zeros of the Riemann
zeta function are eigenvalues of a self-adjoint operator -- specifically, a quantization
of the classical Hamiltonian H = xp (position times momentum on the half-line). This
conjecture, closely related to the Hilbert-Polya conjecture (1914), would reduce the
Riemann Hypothesis to a problem in spectral theory: self-adjoint operators have real
spectrum, and if the zeros of zeta are eigenvalues of such an operator, they must lie on
the critical line Re(s) = 1/2. Montgomery's pair correlation conjecture (1973) provides
statistical evidence -- the spacings between zeta zeros match those of eigenvalues of
random GUE matrices, exactly as predicted by quantum chaos for classically chaotic
Hamiltonians. Connes (1999) developed a noncommutative geometry approach connecting the
zeta zeros to an absorption spectrum on a noncommutative space. PhysProof's formalization
of unbounded self-adjoint operators lets this file state a one-directional form of the
connection: a self-adjoint UnboundedOperator whose pointSpectrum contains the ordinate of
every nontrivial zero. That form carries no number-theoretic content, because a diagonal
operator over an enumeration of the ordinates satisfies it outright (session 711). The
critical-line half must be assumed separately, and session 919 kernel-checked that the
old operator-plus-critical-line axiom was exactly Mathlib's RiemannHypothesis. This file
does not prove RH. It assumes RH under that name and records what the operator
formulation does and does not add.
-/

/- PLAIN
Imagine claiming that a mystery list of numbers is really the set of pure tones a single perfectly-tuned tuning fork would ring at — find that fork, and the numbers all fall onto one neat line automatically. This file writes down a much looser instrument (a **Berry-Keating operator**): one that only has to ring at every number on the list and may ring at extra notes too. A fork like that can be built by brute force, one prong per number, so the file builds one outright. Building it says nothing about where the numbers sit. That they all sit on the line the Riemann Hypothesis predicts (real part 1/2) is the one thing left as an openly stamped assumption, and since session 919 the stamp reads "Riemann Hypothesis" in plain words. The file proves that its older stamp, "such a fork exists and the numbers sit on the line", said exactly the same thing.
confidence: 72
breaks: Real tuning forks have physics that ties tone to shape; the formal structure ties nothing to anything (no converse, no H = xp), which is exactly why the brute-force fork works. The picture also omits the s = 1/2 + it substitution, the functional-equation step that converts "real part 1/2 for zeros in the strip" into Mathlib's form, and the GUE statistical evidence.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="56" y1="12" x2="56" y2="70" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="56" cy="20" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="56" cy="32" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="56" cy="44" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="56" cy="56" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="56" cy="66" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="15" y1="24" x2="15" y2="45" stroke="var(--amber)"/>
  <line x1="25" y1="24" x2="25" y2="45" stroke="var(--amber)"/>
  <path d="M15 45 C15 53 25 53 25 45" stroke="var(--amber)"/>
  <line x1="20" y1="51" x2="20" y2="66" stroke="var(--amber)"/>
  <path d="M31 22 Q38 33 31 44" stroke="var(--text2)"/>
  <path d="M35 18 Q46 33 35 48" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: Berry & Keating, "H = xp and the Riemann zeros", in Supersymmetry and Trace Formulae, NATO ASI B370 (1999) 355-367
  url: https://doi.org/10.1088/0951-7715/12/4/301
  doi: 10.1088/0951-7715/12/4/301
  cited_by: 400
  "The nontrivial zeros of zeta are eigenvalues of a quantization of H = xp"

PAPER: Connes, "Trace formula in noncommutative geometry and the zeros of the Riemann zeta function", Selecta Math. 5 (1999) 29-106
  url: https://arxiv.org/abs/math/9811068
  doi: 10.1007/s000290050042
  cited_by: 350
  "Noncommutative geometry approach: zeta zeros as absorption spectrum"

PAPER: Loeffler & Stoll, "Formalizing the Riemann zeta function", ITP 2025
  url: https://arxiv.org/abs/2501.04348
  arxiv: 2501.04348
  cited_by: 5
  "Formalization of Riemann zeta in Lean4/Mathlib -- analytic continuation and functional equation"

PAPER: Montgomery, "The pair correlation of zeros of the zeta function", Proc. Symp. Pure Math. 24 (1973) 181-193
  url: https://doi.org/10.1090/pspum/024/0337821
  doi: 10.1090/pspum/024/0337821
  cited_by: 600
  "Pair correlation of zeta zeros matches GUE eigenvalue statistics"
-/

import Mathlib
import PhysProof.Linter
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.DiagonalPointSpectrum
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Util.AssertPureKernel
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Util.AssertNotAxiom
import PhysProof.Util.AxiomCarriers

noncomputable section

set_option autoImplicit false

namespace PhysProof.RiemannHypothesis

open Complex MeasureTheory Set

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- ============================================================
-- NONTRIVIAL ZETA ZEROS
-- ============================================================

/-- A nontrivial zero of the Riemann zeta function.

The nontrivial zeros are the complex numbers s with 0 < Re(s) < 1
such that zeta(s) = 0. The Riemann Hypothesis asserts that all such
zeros have Re(s) = 1/2.

We represent a nontrivial zero as a complex number in the critical
strip, abstracting over the analytic definition of zeta (which is
formalized in Mathlib by Loeffler and Stoll).

**Inhabitation (s904 witness census).** Mathematically inhabited — Hardy
(1914) gives infinitely many zeros on the critical line, the first at
`≈ 1/2 + 14.134725 i` — but no term is constructible on this toolchain:
Mathlib proves closedness and discreteness of `riemannZetaZeros` and the
trivial zeros only, and a literal `⟨1/2 + 14.134725 i, …⟩` cannot close
`isZero` because no nontrivial zero has a closed form. The census row
therefore stays and means "no named producer", NOT "empty": the s904
fleet's seven compiler-run attempts over four witness shapes are recorded
in `META/census-s904/RiemannHypothesis.jsonl`. Building the witness is an
analytic-number-theory build-queue item — a port of Hardy's theorem, or a
certified numeric zero via an argument-principle bound on the completed
zeta function — thousands of LOC, not a stub. Every theorem below that
quantifies over this structure is therefore conditional on that build. -/
structure NontrivialZetaZero where
  /-- The zero in the critical strip -/
  val : ℂ
  /-- Real part is in (0, 1) -/
  re_pos : 0 < val.re
  re_lt_one : val.re < 1
  /-- This is a zero of the Riemann zeta function (Mathlib's `riemannZeta`). -/
  isZero : riemannZeta val = 0

-- ============================================================
-- BERRY-KEATING OPERATOR
-- ============================================================

/-- The Berry-Keating operator: a self-adjoint operator whose spectrum
encodes the nontrivial zeros of the Riemann zeta function.

The Berry-Keating conjecture (1999) proposes that there exists a
self-adjoint quantization of the classical Hamiltonian H = xp (position
times momentum on the positive half-line) whose eigenvalues are the
imaginary parts of the nontrivial zeta zeros. Specifically, if
zeta(1/2 + it_n) = 0, then t_n is an eigenvalue.

The key fields:
- `op` : the unbounded self-adjoint operator on Hilbert space H
- `isSelfAdjoint` : self-adjointness (ensures real spectrum)
- `spectralMeasure` : the spectral decomposition from PhysProof's spectral
  theorem — since s771 this carries its own clamp-grade `represents` tie
  (the former standalone `represents` field is retired per approved
  prop-2026-07-23-002; see the field docstring)
- `zerosAreEigenvalues` : the nontrivial zeta zeros (shifted to the real line)
  lie in the point spectrum of the operator

Physics context: The classical Hamiltonian H = xp generates dilation
on the half-line (x -> e^t x, p -> e^{-t} p). Its quantization is
formally -i(x d/dx + 1/2) on L^2(R_{>0}). The difficulty is finding
boundary conditions that make it self-adjoint AND produce the zeta zeros
as eigenvalues.

HONESTY NOTE (session 711): this structure encodes only the FORWARD
direction of Berry-Keating 1999 — zeros → eigenvalues. There is no
converse field (eigenvalues → zeros) and no naturality requirement on
`op`, so the structure is satisfiable without number-theoretic input:
see `diagonalBerryKeatingOperator` below, a diagonal operator on
`ℓ²(ℕ, ℂ)` over a choice-enumeration of the (countable) zeta-zero
ordinates. Bare existence of a `BerryKeatingOperator` therefore carries
no RH strength; the RH-strength content lives only in the critical-line
clause of `BerryKeatingOperatorExistenceProperty`, which is equivalent to
Mathlib's `RiemannHypothesis` on its own (s919,
`forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis`). -/
structure BerryKeatingOperator (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The candidate self-adjoint operator -/
  op : UnboundedOperator H
  /-- Self-adjointness: ensures real spectrum by the spectral theorem -/
  isSelfAdjoint : op.IsSelfAdjoint
  /-- The spectral measure from PhysProof's spectral theorem. Since s771
  (executing approved prop-2026-07-23-002 + prop-2026-07-27-001) this field
  CARRIES the representation tie: `SpectralMeasure` gained a clamp-grade
  `represents` field, so the separate measurable-grade `represents` field
  this structure used to declare is gone — that retarget removes both PVM
  kernel-refuted axioms (the second deleted s905; `weighted_stepFun_L2_convergence`,
  `integralBounded_indicatorBdd_tendsto_axiom`) from the witness shape's
  statement-inheritance. (The standalone measurable-grade tie
  `diagonalBKSpectralMeasure_represents` survived until s888, when the
  predicate swap prop-2026-08-12-009 deleted it: its statement carried both
  kernel-refuted PVM axioms and `diagonalBKSpectralMeasure_representsC`
  had superseded it.) -/
  spectralMeasure : SpectralMeasure op isSelfAdjoint
  /-- Nontrivial zeta zeros (shifted to real line) are eigenvalues.

  If zeta(1/2 + it) = 0 for t real, then t is an eigenvalue of the
  operator. We express this as: for every nontrivial zero s = 1/2 + it,
  the real number t = s.im lies in the point spectrum of the operator
  (viewed as a complex number with zero imaginary part). -/
  zerosAreEigenvalues : ∀ (z : NontrivialZetaZero),
    (↑z.val.im : ℂ) ∈ op.pointSpectrum

-- ============================================================
-- THE BERRY-KEATING CONJECTURE
-- ============================================================

/-- **The Berry-Keating Conjecture** (1999):
There exists a self-adjoint operator on a Hilbert space whose eigenvalues
are the imaginary parts of the nontrivial zeros of the Riemann zeta function.

The informal conjecture (Berry-Keating 1999): there exists a Hilbert space H
and a self-adjoint operator T on H such that zeta(1/2 + it) = 0 if and only
if t is an eigenvalue of T — moreover T a quantization of the classical
Hamiltonian H = xp, strengthening the Hilbert-Polya conjecture.

HONESTY NOTE (session 711 statement-verification catch): the formalized
statement below is STRICTLY WEAKER than the informal "if and only if"
above. The `BerryKeatingOperator` structure encodes only the forward
direction zeros → eigenvalues (field `zerosAreEigenvalues`); it has no
converse field (eigenvalues → zeros), no naturality condition on `op`,
and no critical-line reconstruction. Consequently the conclusion
`∃ H, Nonempty (BerryKeatingOperator H)` is unconditionally provable —
see `berryKeatingOperator_exists_diagonal` below, which witnesses it by
a diagonal operator with no number-theoretic input beyond countability
of the zeta zero set. The only RH-strength content anywhere in this
file's statements is the critical-line clause of
`BerryKeatingOperatorExistenceProperty` (its reconstruction conjunct),
which is equivalent to Mathlib's `RiemannHypothesis` (s919); it is not
carried by this theorem's statement.

NOTE: Conditional form retained for lineage. The type signature itself --
connecting PhysProof's UnboundedOperator and pointSpectrum to the
zeta zeros -- is the contribution. No other proof assistant has the unbounded
spectral infrastructure to even state this. -/
theorem berryKeatingConjecture
    /- Conditional form (session 209): axiomatize the Berry-Keating operator's
       existence as explicit hypothesis data. This is an open conjecture
       (Berry-Keating 1999; equivalent to RH if the full characterization
       holds). The hypothesis captures what would need to be proved to
       discharge the sorry. (s711/s919: the hypothesis TYPE is inhabited by
       `diagonalBerryKeatingOperator`; the open conjecture is the informal
       iff, which this type does not state.) -/
    (H : Type)
    [hnag : NormedAddCommGroup H]
    [hips : InnerProductSpace ℂ H]
    [hcs : CompleteSpace H]
    (bk : BerryKeatingOperator H) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H), Nonempty (BerryKeatingOperator H) :=
  ⟨H, hnag, hips, hcs, ⟨bk⟩⟩
  -- SORRY STATUS: conditional form — BerryKeatingOperator is a hypothesis.
  --   REFERENCE: Berry & Keating (1999).

/-! ### Structural property — Berry-Keating operator existence
(session 346 Stream D iter 15)

**Session 919: this property is the Riemann Hypothesis.** Its operator
half is a theorem (`berryKeatingOperator_exists_diagonal`) and its
critical-line half never mentions the operator, so
`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis` (below the
diagonal witness, PURE KERNEL) proves it equivalent to Mathlib's
`RiemannHypothesis`. The axiom that asserted it from s250 to s918,
`berry_keating_operator_existence_axiom`, was restated as
`riemann_hypothesis_axiom : RiemannHypothesis`. The paragraphs below are
the s346 design record. Read "the axiom" in them as that pre-s919 axiom,
and read "operator existence" as the half that turned out to be free.

The iter-15 upgrade introduces a named structural property
`BerryKeatingOperatorExistenceProperty` whose unfolding matches the
existential conclusion of the (pre-s919) axiom
`berry_keating_operator_existence_axiom`. This mirrors the iter-12
retirement-shape of `StonesBijectionNontrivialProperty` in
`Analysis/UnboundedOperator/StonesTheorem.lean`, the iter-13
retirement-shape of `BorchersWightmanHKNetProperty` in
`Physics/QFT/Axioms/HaagKastler.lean`, and the iter-14 retirement-shape
of `CubittPerezWolfEncodingProperty` in
`Targets/SpectralGapUndecidability.lean`.

**Why a named property.** Pre-iter-15, the conclusion of
`berryKeatingConjecture_unconditional` was a five-binder existential
`∃ H _ _ _, Nonempty (BerryKeatingOperator H)`, and the axiom
`berry_keating_operator_existence_axiom` was a strictly stronger
six-binder existential including a universal critical-line
reconstruction. The iter-15 upgrade names the strongest existential
as `BerryKeatingOperatorExistenceProperty`. The named property is
logically equivalent to the previous existential — but structurally
typed via the named `def`. Path β projection theorems (extract the
Hilbert space, instance slots, the Berry-Keating operator, the
critical-line reconstruction; specialise to a single zero; extract
self-adjointness; extract spectrum membership; weaken to the
`Nonempty (BerryKeatingOperator H)` form; etc.) become a stable
surface for downstream consumers. (s919: the projections are
hypothesis-form and pure kernel, so they were unaffected by the
restatement; the projections that exist are the ones listed in the
Path β section, and no type-level `HilbertSpace` projection was ever
written.)

**Why one property, not several.** Design (A) from the iter-14 prompt
applied to a single existing axiom: a single property whose conclusion
is the full six-binder existential. This matches the iter-12 Stones
treatment (single-axiom restatement). (s919: the unconditional theorem
no longer goes through the property at all; it is the diagonal witness.)

**Status of the strongest claim.** The full Berry-Keating /
Hilbert-Polya program (Berry-Keating 1999; Connes 1999) is open. It is
not what this property states: the property's operator half is far
weaker than Berry-Keating 1999 (one-directional, no naturality), and
its critical-line half is RH. -/

/-- **The Berry-Keating existence property** (session 346 Stream D iter 15,
    mirroring iter-12 / iter-13 / iter-14
    `StonesBijectionNontrivialProperty` / `BorchersWightmanHKNetProperty`
    / `CubittPerezWolfEncodingProperty`). **Equivalent to Mathlib's
    `RiemannHypothesis`** (s919,
    `berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`).

    **What it states, literally.** Some complete complex inner-product
    space `H : Type` carries a `BerryKeatingOperator` (a self-adjoint
    `UnboundedOperator` with a spectral measure, whose point spectrum
    CONTAINS the imaginary part of every nontrivial zero), AND every
    nontrivial zero `z` satisfies `z.val = 1/2 + i·z.val.im`.

    **What it does not state.** No converse (eigenvalues need not be
    zeros), no naturality (nothing ties the operator to `H = xp`), and
    no link between the two conjuncts: the critical-line clause does not
    mention the operator. The first conjunct holds outright
    (`berryKeatingOperator_exists_diagonal`, a diagonal operator over a
    choice-enumeration of the ordinates), so the property says no more
    than its second conjunct, and that conjunct is RH for zeros in the
    open critical strip, which Mathlib's zero-free region `re ≥ 1` and
    the functional equation turn into Mathlib's `RiemannHypothesis`.
    This is NOT the Berry-Keating or Hilbert-Polya conjecture. Those
    would tie the zeros to the spectrum in both directions, and from
    such an operator RH would follow; here the critical line is simply
    asserted.

    **Logical role.** The pre-s919 axiom
    `berry_keating_operator_existence_axiom` concluded this property.
    It is now the conclusion of the theorem
    `berryKeatingOperatorExistenceProperty`, proved from
    `riemann_hypothesis_axiom`, and the hypothesis of the Path β
    projections (`criticalLineDecomposition`, `nonempty_operator`, ...).

    **References.** Berry & Keating, NATO ASI B370 (1999) 355-367;
    Connes, *Selecta Math.* 5 (1999) 29-106; Hilbert-Polya program 1914. -/
def BerryKeatingOperatorExistenceProperty : Prop :=
  ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
    (_ : CompleteSpace H) (_bk : BerryKeatingOperator H),
    ∀ (z : NontrivialZetaZero),
      z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I

/-! ### Path β — sub-statements provable from any
`BerryKeatingOperatorExistenceProperty` witness

The iter-15 upgrade of `BerryKeatingOperatorExistenceProperty` enables
several pure-kernel theorems on the data extracted from the property.
Each takes a property witness `h` as a hypothesis and uses no project axiom, so
the s919 restatement of the axiom left them untouched. Since s919 the
property is provably Mathlib's `RiemannHypothesis`
(`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`), so the
critical-line projections below are consequences of RH, and the operator
inside the witness plays no part in any of them.

These mirror the iter-12 / iter-13 / iter-14 Path β blocks for the
Stone bijection, Borchers Wightman→Haag-Kastler, and Cubitt-Perez-Wolf
encoding properties: a stable property surface whose statements do not
depend on how the property is eventually obtained.

**Universe note.** The property witness contains a `Type` binder. Only
proposition-level projections are provided (`criticalLineDecomposition`,
`zero_re_eq_half`, `nonempty_operator`, ...); no type-level projection
(a `Classical.choose`d Hilbert space or instance) is defined.
-/

/-- **Path β: critical-line decomposition for every nontrivial zero.**
    Universal property of the witness — every nontrivial zero `z` of
    the Riemann zeta function admits the decomposition
    `z.val = 1/2 + i · z.val.im`. This conjunct is the property's whole
    content: the operator conjunct is a theorem
    (`berryKeatingOperator_exists_diagonal`), and this one is RH
    (`forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis`).

    Pure structural projection: every property witness produces this
    universal claim, regardless of the underlying Hilbert space and
    operator. The witness is destructured via `obtain` then the
    universal claim is returned. -/
theorem BerryKeatingOperatorExistenceProperty.criticalLineDecomposition
    (h : BerryKeatingOperatorExistenceProperty) :
    ∀ (z : NontrivialZetaZero),
      z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I := by
  obtain ⟨_, _, _, _, _, hrec⟩ := h
  exact hrec

/-- **Path β: critical-line decomposition specialised to a single zero.**
    Pure projection of `criticalLineDecomposition` to a fixed nontrivial
    zero. Useful for downstream consumers reasoning about a specific
    zero. -/
theorem BerryKeatingOperatorExistenceProperty.zero_decomposition_at
    (h : BerryKeatingOperatorExistenceProperty)
    (z : NontrivialZetaZero) :
    z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I :=
  h.criticalLineDecomposition z

/-- **Path β: every nontrivial zero has real part 1/2** (i.e., RH at the
    property level). Direct consequence of `zero_decomposition_at`:
    arithmetic on the decomposition `1/2 + i·t` gives real part 1/2. -/
theorem BerryKeatingOperatorExistenceProperty.zero_re_eq_half
    (h : BerryKeatingOperatorExistenceProperty)
    (z : NontrivialZetaZero) :
    z.val.re = 1 / 2 := by
  rw [h.zero_decomposition_at z]
  simp

/-- **Path β: every nontrivial zero has real part 1/2 (omnibus form).**
    Universal RH-statement at the property level. -/
theorem BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line
    (h : BerryKeatingOperatorExistenceProperty) :
    ∀ (z : NontrivialZetaZero), z.val.re = 1 / 2 :=
  fun z => h.zero_re_eq_half z

/-- **Path β: nonemptiness of `BerryKeatingOperator` on some Hilbert
    space.** Pure structural projection — every property witness
    exhibits at least one Hilbert space carrying a `BerryKeatingOperator`.
    The witness is destructured via `obtain` then the nonempty
    existential is repackaged. -/
theorem BerryKeatingOperatorExistenceProperty.nonempty_operator
    (h : BerryKeatingOperatorExistenceProperty) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H), Nonempty (BerryKeatingOperator H) := by
  obtain ⟨H, hnag, hips, hcs, bk, _hrec⟩ := h
  exact ⟨H, hnag, hips, hcs, ⟨bk⟩⟩

/-- **Path β: spectralBridge instantiated against any property witness.**
    Given a `BerryKeatingOperatorExistenceProperty` witness and any
    nontrivial zeta zero, the zero lies on the critical line. This
    differs from `zero_re_eq_half` only in stylistic emphasis: the
    proof factors through the `criticalLineDecomposition` projection
    in a way that aligns with the iter-1 spectralBridge proof
    architecture. No spectral fact is used: the operator in the
    witness is discarded, as in `spectralBridge`. -/
theorem BerryKeatingOperatorExistenceProperty.spectralBridge_apply
    (h : BerryKeatingOperatorExistenceProperty)
    (z : NontrivialZetaZero) :
    z.val.re = 1 / 2 := by
  have hrec : z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I :=
    h.criticalLineDecomposition z
  rw [hrec]
  simp

/-- **Path β: round-trip to the bare existential form** (full strength).
    Restatement of the property's conclusion as the bare six-binder
    existential that the pre-s346 axiom (`berry_keating_operator_existence_axiom`,
    an axiom until s919) stated directly. -/
theorem BerryKeatingOperatorExistenceProperty.toExistential
    (h : BerryKeatingOperatorExistenceProperty) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H) (_bk : BerryKeatingOperator H),
      ∀ (z : NontrivialZetaZero),
        z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I :=
  h

/-- **Path β: round-trip to the `Nonempty (BerryKeatingOperator H)`
    weakening** (matching the conclusion of the conditional-form
    `berryKeatingConjecture` and the unconditional theorem
    `berryKeatingConjecture_unconditional`). The weakening discards the
    critical-line reconstruction conjunct and wraps `bk` in `Nonempty`.

    Alias for `nonempty_operator` matching the iter-12 / iter-13 / iter-14
    `toExistential`-style naming convention. -/
theorem BerryKeatingOperatorExistenceProperty.toNonemptyExistential
    (h : BerryKeatingOperatorExistenceProperty) :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H), Nonempty (BerryKeatingOperator H) :=
  h.nonempty_operator

-- ============================================================
-- DIAGONAL INSTANTIATION (session 711): AN AXIOM-HONEST WITNESS
-- ============================================================

/-! ### The diagonal Berry-Keating witness

Session 711 statement-verification catch, made constructive. The
`BerryKeatingOperator` structure demands only the forward inclusion
`{ordinates of nontrivial zeta zeros} ⊆ σₚ(op)` for a self-adjoint `op`
with a spectral-measure representation. That inclusion is realizable by
brute force: the zeta zero set is discrete (Mathlib
`isDiscrete_riemannZetaZeros`) hence countable, so its ordinates admit an
enumeration `lam : ℕ → ℝ`, and the maximal diagonal operator
`diagOpMax lam` on `ℓ²(ℕ, ℂ)` (s596) is self-adjoint with every `lam k`
an eigenvalue. The supporting bricks live in
`Analysis/UnboundedOperator/DiagonalPointSpectrum.lean` (s711).

**What this witness is.** A proof that the *formalized statement*
`∃ H, Nonempty (BerryKeatingOperator H)` carries no RH strength and no
Berry-Keating content — it is a theorem of spectral theory plus
countability. This sharpened the honest-count picture: the pre-s919
axiom `berry_keating_operator_existence_axiom` was load-bearing only
through its critical-line reconstruction conjunct. Session 919 used this
witness to finish the argument: the conjunct alone is the whole
statement and is equivalent to RH, so the axiom was restated as
`riemann_hypothesis_axiom`, and `berryKeatingConjecture_unconditional`
is now this witness, with no project axiom.

**What this witness is not.** Not a Hilbert-Polya operator: no converse
(σₚ may exceed the ordinate set — e.g. the trivial-zero ordinate 0 is
present), no naturality (the enumeration is `Classical.choose`d, not a
quantization of `H = xp`), no critical-line information (the ordinates
are consumed as given reals; nothing forces `Re s = 1/2`).

**Axiom trail** (machine-checked by the `#print axioms` below). Since
session 726 the spectral measure is CONSTRUCTED — `diagPVM` (s717) + the
representation bridge (`DiagonalRepresents.lean`, clamp grade since s732)
— so `spectral_theorem_axiom` is GONE from this witness's closure.
`nelson_analytic_vector_ess_self_adjoint_axiom` (self-adjointness of
`diagOpMax` via the closure route) was also here until s808, when
`diagOpMax_isSelfAdjoint` was re-proved by the direct Riesz computation;
it is gone. The measurable-grade twin theorem that statement-carried the
two kernel-refuted PVM-integration axioms was deleted s888
(prop-2026-08-12-009); the clamp-grade tie below is pure kernel. NOT
the RH axiom (`riemann_hypothesis_axiom`; `berry_keating_operator_existence_axiom`
before s919), and NOT `spectral_theorem_axiom`. -/

/-- **Spectral measure for the zeta-ordinate diagonal operator** —
    CONSTRUCTED (session 726), not chosen from an axiom's existential: the
    s717 diagonal projection-valued measure `diagPVM` over the standard
    Hilbert basis of `ℓ²(ℕ, ℂ)`, at the zeta-ordinate symbol. Until s726
    this def was `Classical.choose (spectral_theorem …).exists`, riding the
    registered Mathlib-debt axiom `spectral_theorem_axiom`; the
    `DiagonalRepresents.lean` bridge (s726) makes the constructive measure
    carry the same `Represents` guarantee (measurable grade; the bridge theorem
    was deleted s888 and the predicate itself s905), so the axiom is retired from
    this witness's closure. -/
noncomputable def diagonalBKSpectralMeasure :
    SpectralMeasure UnboundedOperator.zetaDiagonalOperator
      UnboundedOperator.zetaDiagonalOperator_isSelfAdjoint :=
  -- s771: the two-field constructor — the clamp-grade tie is supplied by
  -- `diagOpMaxSpectralMeasure` (`zetaDiagonalOperator` is definitionally
  -- `diagOpMax zetaOrdinateEnum`).
  UnboundedOperator.diagOpMaxSpectralMeasure
    UnboundedOperator.zetaOrdinateEnum
    UnboundedOperator.zetaDiagonalOperator_isSelfAdjoint

-- `diagonalBKSpectralMeasure_represents` (the measurable-grade twin of the
-- theorem below, s726) was DELETED s888 under prop-2026-08-12-009: its
-- statement carried both kernel-refuted PVM axioms through
-- `SpectralMeasure.Represents` (itself deleted s905), and the clamp-grade theorem below had
-- superseded it. Its positive-control pins in
-- `PVMIntegrationAxiomAudit.lean` were retired with it.

/-- **The PURE-KERNEL Berry–Keating witness statement** (ST-A7 path-(b)
    Stage 3, s732; Nelson-free since s808): the constructed spectral
    measure `RepresentsC` the zeta-ordinate diagonal operator.

    This is the endgame theorem of the path-(b) program
    (`META/st-a7-path-b-program-2026-07-23.md`): its axiom closure is
    the KERNEL SET ONLY (`propext`, `Classical.choice`, `Quot.sound`) —
    it was kernel + `nelson_analytic_vector_ess_self_adjoint_axiom`
    until s808, and carries NEITHER kernel-refuted PVM axiom
    (`weighted_stepFun_L2_convergence`,
    `integralBounded_indicatorBdd_tendsto_axiom` — the latter deleted s905,
    road-001 step D). The measurable twin
    (deleted s888, prop-2026-08-12-009) carried both axioms *through its
    statement* (the `Represents` predicate, deleted s905, named `integralUnbounded`,
    whose definition rides them);
    `RepresentsC` names only the clamp calculus
    (`clampedIntegralUnbounded`, s731), so this theorem's closure is
    exactly what its proof uses: the constructive diagonal bridge
    (`diagPVM_representsC_diagOpMax`, axiom-free) instantiated at a
    self-adjointness witness that is itself now axiom-free
    (`diagOpMax_isSelfAdjoint_direct`, s808). Machine-checked by the
    `#print axioms` in the inline-validation block and pinned against
    both PVM axioms in `PVMIntegrationAxiomAudit.lean`.

    **The s732 "remaining measurable-statement consumer" is RETIRED**
    (s771): the `BerryKeatingOperator` structure's standalone measurable
    `represents` field is gone — Mischa approved prop-2026-07-23-002 and
    the retarget is executed by DELETION, because the `spectralMeasure`
    field's own type now carries the clamp-grade tie (prop-2026-07-27-001)
    and a parallel `RepresentsC` field would be vacuous
    (`SpectralMeasure.representsC_of_mk` discharges it for every value).
    The witness shape no longer statement-inherits either kernel-refuted
    PVM axiom. -/
theorem diagonalBKSpectralMeasure_representsC :
    diagonalBKSpectralMeasure.RepresentsC
      UnboundedOperator.zetaDiagonalOperator
      UnboundedOperator.zetaDiagonalOperator_isSelfAdjoint :=
  UnboundedOperator.diagPVM_representsC_diagOpMax
    UnboundedOperator.zetaOrdinateEnum

/-- **The diagonal Berry-Keating witness** — a `BerryKeatingOperator` on
    `ℓ²(ℕ, ℂ)` assembled from the zeta-ordinate diagonal operator.

    Field-by-field honesty:
    * `op` — `diagOpMax` over a choice-enumeration of the zeta-zero
      ordinates (countable by Mathlib's discreteness of the zero set);
    * `isSelfAdjoint` — s596 diagonal arc; PURE KERNEL since s808 (the
      Nelson Mathlib-debt axiom it used to inherit is gone, replaced by
      the direct Riesz proof `diagOpMax_isSelfAdjoint_direct`);
    * `spectralMeasure` — CONSTRUCTED since s726 (the s717 `diagPVM` + the
      `DiagonalRepresents` bridge, no `spectral_theorem_axiom`); since
      s771 it carries the clamp-grade tie INSIDE the field
      (`diagOpMaxSpectralMeasure`), and the former standalone measurable
      `represents` field is retired with its two kernel-refuted
      PVM-integration axioms (approved prop-2026-07-23-002; the standalone measurable
      theorem was itself deleted s888, prop-2026-08-12-009);
    * `zerosAreEigenvalues` — genuine: each nontrivial zero's `isZero`
      field feeds `zetaZero_im_mem_pointSpectrum`, whose eigenvector is
      the explicit basis vector at the enumeration index (standard
      axioms only).

    This instantiation is honest BECAUSE it is openly weak: it witnesses
    that the structure encodes strictly less than Berry-Keating 1999. It
    is not, and is not claimed to be, progress toward RH. -/
noncomputable def diagonalBerryKeatingOperator :
    BerryKeatingOperator UnboundedOperator.DiagH where
  op := UnboundedOperator.zetaDiagonalOperator
  isSelfAdjoint := UnboundedOperator.zetaDiagonalOperator_isSelfAdjoint
  spectralMeasure := diagonalBKSpectralMeasure
  zerosAreEigenvalues := fun z =>
    UnboundedOperator.zetaZero_im_mem_pointSpectrum z.isZero

/-- **Bare Berry-Keating-operator existence WITHOUT any project axiom**
    (session 711). The five-binder existential — the exact conclusion of
    `berryKeatingConjecture_unconditional`, which since s919 is proved by
    this theorem — proved from the diagonal witness alone.

    Significance (statement-verification, not number theory): this shows
    the conclusion of `berryKeatingConjecture_unconditional` does NOT
    capture the Berry-Keating conjecture. Axiom trail printed in the
    inline-validation block: PURE KERNEL since s808 — the two kernel-refuted
    PVM-integration axioms left with the s771 retirement of
    the standalone `represents` field, and Nelson left when
    `diagOpMax_isSelfAdjoint` was re-proved directly;
    `spectral_theorem_axiom` retired via the constructive
    `diagPVM` + `Represents` bridge, and the Berry-Keating axiom was
    absent as before. Since s919 this theorem is also the operator half of
    `berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half`. The
    remaining half, the critical-line clause, is RH, and no diagonal trick
    can supply it. -/
theorem berryKeatingOperator_exists_diagonal :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H), Nonempty (BerryKeatingOperator H) :=
  ⟨UnboundedOperator.DiagH, inferInstance, inferInstance, inferInstance,
    ⟨diagonalBerryKeatingOperator⟩⟩

-- ============================================================
-- THE PROPERTY IS THE RIEMANN HYPOTHESIS (session 919)
-- ============================================================

/-! ### `BerryKeatingOperatorExistenceProperty` is Mathlib's `RiemannHypothesis`

Session 919 statement verification. From s250 to s918 the axiom
`berry_keating_operator_existence_axiom` asserted
`BerryKeatingOperatorExistenceProperty`. The four theorems below show,
using no axiom beyond `propext`, `Classical.choice` and `Quot.sound`, that
this property is exactly Mathlib's `RiemannHypothesis`:

1. `re_pos_and_re_lt_one_of_riemannZeta_eq_zero`: a zero of `riemannZeta`
   that is not a trivial zero `-2(n+1)` lies in the open critical strip.
   Mathlib's zero-free half-plane `1 ≤ re s` gives `re s < 1`. If
   `re s ≤ 0`, the functional equation `riemannZeta_one_sub` at `1 - s`
   (which has real part at least 1) forces `cos (π(1-s)/2) = 0`, so
   `s = -2k` for an integer `k ≥ 0`. `k = 0` is ruled out by
   `riemannZeta_zero`, and `k ≥ 1` is a trivial zero.
2. `forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis`: "every
   `NontrivialZetaZero` has real part 1/2" is equivalent to Mathlib's
   `RiemannHypothesis`.
3. `berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half`: the
   property is equivalent to its critical-line half. Its operator half is
   `berryKeatingOperator_exists_diagonal`, and `z = 1/2 + i·Im z` is
   `Re z = 1/2`.
4. `berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`: 3, then 2.

So assuming the property is assuming RH, nothing more and nothing less,
and the axiom is stated below as `RiemannHypothesis`. Whether it holds is
open: a proof of it would be a proof of RH, and a refutation would be a
zero off the critical line.
-/

/-- **Zeros of `riemannZeta` other than the trivial zeros lie in the open
    critical strip** `0 < re s < 1` (s919, pure kernel).

    The hypotheses are those of Mathlib's `RiemannHypothesis` minus
    `s ≠ 1`, which is not needed: Mathlib's
    `riemannZeta_ne_zero_of_one_le_re` covers `s = 1` (junk value) too.
    Upper bound: that zero-free half-plane. Lower bound: for `re s ≤ 0`,
    `s ≠ 0` by `riemannZeta_zero`; the functional equation
    `riemannZeta_one_sub` at `t = 1 - s` (with `1 ≤ re t`, so `ζ t ≠ 0`,
    `Γ t ≠ 0`) forces `cos (π t / 2) = 0`, so `t = 2k + 1` and `s = -2k`
    with `k ≥ 1`, a trivial zero. -/
theorem re_pos_and_re_lt_one_of_riemannZeta_eq_zero (s : ℂ)
    (hz : riemannZeta s = 0) (hnt : ¬∃ n : ℕ, s = -2 * (n + 1)) :
    0 < s.re ∧ s.re < 1 := by
  refine ⟨?_, ?_⟩
  · by_contra hlt
    have hle : s.re ≤ 0 := not_lt.mp hlt
    have hs0 : s ≠ 0 := by
      rintro rfl
      rw [riemannZeta_zero] at hz
      norm_num at hz
    set t : ℂ := 1 - s with ht
    have hre : 1 ≤ t.re := by
      rw [ht, sub_re, one_re]
      linarith
    have htn : ∀ n : ℕ, t ≠ -n := by
      intro n hn
      have h := congrArg Complex.re hn
      rw [neg_re, natCast_re] at h
      have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
      linarith
    have hst : 1 - t = s := by rw [ht]; ring
    have ht1 : t ≠ 1 := by
      intro h
      apply hs0
      rw [← hst, h, sub_self]
    have hfe := riemannZeta_one_sub htn ht1
    rw [hst, hz] at hfe
    have hzt : riemannZeta t ≠ 0 := riemannZeta_ne_zero_of_one_le_re hre
    have hG : Complex.Gamma t ≠ 0 := Complex.Gamma_ne_zero htn
    have hpi : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    have hpow : (2 * (Real.pi : ℂ)) ^ (-t) ≠ 0 := by
      apply (Complex.cpow_ne_zero_iff_of_exponent_ne_zero _).mpr
      · exact mul_ne_zero two_ne_zero hpi
      · intro h
        have h2 := congrArg Complex.re (neg_eq_zero.mp h)
        rw [zero_re] at h2
        linarith
    have hcos : Complex.cos (Real.pi * t / 2) = 0 := by
      by_contra hc
      exact mul_ne_zero (mul_ne_zero (mul_ne_zero (mul_ne_zero two_ne_zero hpow) hG) hc) hzt
        hfe.symm
    obtain ⟨k, hk⟩ := Complex.cos_eq_zero_iff.mp hcos
    have htk : t = 2 * k + 1 := by
      have h2 : (Real.pi : ℂ) * t = Real.pi * (2 * k + 1) := by linear_combination 2 * hk
      exact mul_left_cancel₀ hpi h2
    have hsk : s = -2 * (k : ℂ) := by
      rw [← hst, htk]
      ring
    have hkre : s.re = -2 * (k : ℝ) := by
      rw [hsk, mul_re, intCast_re, intCast_im]
      norm_num
    have hk0 : 0 ≤ k := by
      by_contra hnonneg
      have hneg : k < 0 := not_le.mp hnonneg
      have : (k : ℝ) < 0 := by exact_mod_cast hneg
      linarith
    rcases hk0.eq_or_lt with hk00 | hkpos
    · apply hs0
      rw [hsk, ← hk00, Int.cast_zero, mul_zero]
    · apply hnt
      obtain ⟨m, hm⟩ := Int.eq_ofNat_of_zero_le hk0
      refine ⟨m - 1, ?_⟩
      have hm1 : 1 ≤ m := by omega
      rw [hsk, hm]
      push_cast [hm1]
      ring
  · by_contra hlt1
    have hge : 1 ≤ s.re := not_lt.mp hlt1
    exact riemannZeta_ne_zero_of_one_le_re hge hz

/-- **The in-file critical-line statement is Mathlib's Riemann Hypothesis**
    (s919, pure kernel): every `NontrivialZetaZero` has real part `1/2`
    iff `RiemannHypothesis`. Forward: a Mathlib nontrivial zero lies in the
    open strip (`re_pos_and_re_lt_one_of_riemannZeta_eq_zero`), so it is a
    `NontrivialZetaZero`. Backward: a `NontrivialZetaZero` has positive
    real part, so it is not a trivial zero `-2(n+1)`, and real part below 1,
    so it is not `1`. -/
theorem forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis :
    (∀ z : NontrivialZetaZero, z.val.re = 1 / 2) ↔ _root_.RiemannHypothesis := by
  constructor
  · intro h s hz hnt _
    obtain ⟨h0, hlt⟩ := re_pos_and_re_lt_one_of_riemannZeta_eq_zero s hz hnt
    exact h ⟨s, h0, hlt, hz⟩
  · intro h z
    refine h z.val z.isZero ?_ ?_
    · rintro ⟨n, hn⟩
      have hre := congrArg Complex.re hn
      have h0 := z.re_pos
      have : (0 : ℝ) ≤ n := Nat.cast_nonneg n
      rw [mul_re] at hre
      norm_num at hre
      linarith
    · intro h1
      have hlt := z.re_lt_one
      rw [h1, one_re] at hlt
      exact lt_irrefl 1 hlt

/-- **The Berry-Keating existence property is its critical-line half**
    (s919, pure kernel). The operator half is supplied outright by
    `berryKeatingOperator_exists_diagonal`, and for each zero,
    `z.val = 1/2 + i·z.val.im` is equivalent to `z.val.re = 1/2`. -/
theorem berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half :
    BerryKeatingOperatorExistenceProperty ↔
      ∀ z : NontrivialZetaZero, z.val.re = 1 / 2 := by
  constructor
  · exact BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line
  · intro hRH
    obtain ⟨H, i1, i2, i3, ⟨bk⟩⟩ := berryKeatingOperator_exists_diagonal
    refine ⟨H, i1, i2, i3, bk, fun z => ?_⟩
    apply Complex.ext <;> simp [hRH z]

/-- **`BerryKeatingOperatorExistenceProperty` is equivalent to Mathlib's
    `RiemannHypothesis`** (s919, pure kernel; the in-tree form of the s919
    scout's `bk_axiom_statement_iff_RH`).

    This is the reason the pre-s919 axiom `berry_keating_operator_existence_axiom`
    was restated as `riemann_hypothesis_axiom : RiemannHypothesis`: its
    statement was RH all along, and the Berry-Keating operator in its name
    carried no content. -/
theorem berryKeatingOperatorExistenceProperty_iff_riemannHypothesis :
    BerryKeatingOperatorExistenceProperty ↔ _root_.RiemannHypothesis :=
  berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half.trans
    forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis

/-- **The Riemann Hypothesis, assumed** (session 919 restatement of the
    session-250 axiom; Clay Millennium Prize problem, open).

    The statement is Mathlib's `RiemannHypothesis`, verbatim: every zero
    `s` of `riemannZeta` with `s` not a trivial zero `-2(n+1)` and
    `s ≠ 1` has `s.re = 1/2`. Nothing about operators, Hilbert spaces or
    spectra is asserted.

    **History.** From s250 to s918 this assumption was stated as
    `berry_keating_operator_existence_axiom : BerryKeatingOperatorExistenceProperty`
    and described as Berry-Keating / Hilbert-Polya operator existence.
    Session 919 proved, pure kernel,
    `berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`. The
    operator half of that statement is a theorem (a diagonal operator over
    an enumeration of the ordinates), and its critical-line half never
    mentions the operator. So the old axiom asserted RH and nothing else,
    and it is restated here under the name of what it asserts. The old
    name survives as a deprecated theorem with the old statement, proved
    from this axiom.

    **Status.** Neither provable nor refutable with current mathematics:
    a proof is a proof of RH, and a refutation is a zero off the line.
    Retiring it means proving RH. No operator construction alone retires
    it, because the operator half of the old statement was already free.

    **Carriers.** `berryKeatingOperatorExistenceProperty` and the
    deprecated alias `berry_keating_operator_existence_axiom`, nothing
    else in the tree at s919. `berryKeatingConjecture_unconditional` no
    longer rests on it.

    **References.** Riemann (1859); Mathlib `RiemannHypothesis`
    (`Mathlib/NumberTheory/LSeries/RiemannZeta.lean`); Bombieri, "The
    Riemann Hypothesis", Clay Mathematics Institute problem description. -/
axiom riemann_hypothesis_axiom : _root_.RiemannHypothesis

/-- **Berry-Keating existence property, from the Riemann Hypothesis**
    (session 346 Stream D iter 15; reproved s919).

    Since s919 this is `berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`
    applied to `riemann_hypothesis_axiom`. It rests on that axiom and on
    nothing else beyond the kernel three. Before s919 its body was the
    axiom `berry_keating_operator_existence_axiom` itself. The statement
    is unchanged, and downstream Path β consumers need no edit.

    The theorem asserts RH in operator dress. The operator it exhibits
    is the diagonal witness, which needs no project axiom. -/
theorem berryKeatingOperatorExistenceProperty :
    BerryKeatingOperatorExistenceProperty :=
  berryKeatingOperatorExistenceProperty_iff_riemannHypothesis.mpr riemann_hypothesis_axiom

/-- **Deprecated name** (s919) for `berryKeatingOperatorExistenceProperty`.

    From s250 to s918 this name was an AXIOM with this statement. Session
    919 proved the statement equivalent to Mathlib's `RiemannHypothesis`
    (`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`), so
    the axiom was restated as `riemann_hypothesis_axiom` and this name
    became a theorem with the same statement, kept so consumers do not
    break. It is NOT retired by proof: it rests on `riemann_hypothesis_axiom`. -/
@[deprecated berryKeatingOperatorExistenceProperty (since := "2026-10-06")]
theorem berry_keating_operator_existence_axiom :
    BerryKeatingOperatorExistenceProperty :=
  berryKeatingOperatorExistenceProperty

/-- **Bare Berry-Keating-operator existence, unconditional — PURE KERNEL
    since s919.**

    There exists a complete Hilbert space carrying a `BerryKeatingOperator`:
    a self-adjoint operator, with a spectral measure, whose point spectrum
    CONTAINS the imaginary parts of the nontrivial zeta zeros. No operator
    is supplied as input.

    **This is not the Berry-Keating conjecture** (s711 correction). The
    structure is one-directional (zeros → eigenvalues, no converse, no
    naturality), and the statement is witnessed by a diagonal operator
    over a choice-enumeration of the ordinates. Since s919 the proof is
    exactly that witness, `berryKeatingOperator_exists_diagonal`, and the
    closure is `propext`, `Classical.choice`, `Quot.sound`.

    **History.** Companion to the conditional-form `berryKeatingConjecture`
    (s247). Closed s250 against the then-axiom
    `berry_keating_operator_existence_axiom`. Restated s346 through
    `berryKeatingOperatorExistenceProperty`. Classified `axiom_discharged`
    (transitively) at s797, because the body rebuilt a weaker existential
    from the axiom by dropping the critical-line conjunct. Re-proved s919
    from the diagonal witness: the axiom (now `riemann_hypothesis_axiom`)
    is no longer in its closure. The statement is an existence claim about
    a deliberately weak structure, so this sorry-free, axiom-free proof is
    not evidence about Berry-Keating or about RH. -/
theorem berryKeatingConjecture_unconditional :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H), Nonempty (BerryKeatingOperator H) :=
  berryKeatingOperator_exists_diagonal

-- ============================================================
-- THE SPECTRAL BRIDGE (CONDITIONAL FORM)
-- ============================================================

/-- **Spectral Bridge** (conditional form): a nontrivial zero that admits the
critical-line decomposition `hrec` has real part 1/2.

**What the Lean statement carries (s919 honesty note).** The operator
argument `_bk` is unused: the conclusion follows from `hrec` alone by
arithmetic, and no spectral fact enters the proof. The informal
Hilbert-Polya argument below is the motivation, not what is checked.

The informal argument:
1. If T is self-adjoint, then sigma(T) is contained in R (spectrum_real).
2. In particular, all eigenvalues t_n are real.
3. The nontrivial zeros are s_n = 1/2 + i*t_n.
4. Since t_n is real, Re(s_n) = 1/2.
5. Therefore all nontrivial zeros lie on the critical line.

This is the core insight of the Hilbert-Polya program: reducing a
number-theoretic conjecture to a spectral-theoretic fact. PhysProof's
`spectrum_real` theorem (proved for unbounded self-adjoint operators)
provides the formal backbone.

NOTE: This theorem is PROVED (conditional form): given the explicit
critical-line reconstruction hypothesis `hrec`, the proof reads off the
real part by `rw [hrec]; simp`. It is NOT sorry'd and does not depend on
`berryKeatingConjecture`. The STRUCTURE -- self-adjointness to real spectrum
to critical line -- is the mathematical content; the missing `hrec` field on
`BerryKeatingOperator` is what keeps the *unconditional* RH open (see the
conditional-form NOTE below). -/
theorem spectralBridge (_bk : BerryKeatingOperator H) (z : NontrivialZetaZero)
    (hrec : z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I) :
    z.val.re = 1 / 2 := by
  -- Honest arithmetic: given the reconstruction hypothesis, read off the real part.
  rw [hrec]
  simp
  -- NOTE: Conditional form (session 210 iter3). Session 176 identified this
  -- as a STRUCTURAL gap: the `BerryKeatingOperator.zerosAreEigenvalues` field
  -- only exposes (z.val.im : ℂ) ∈ op.pointSpectrum, constraining the
  -- imaginary part of each zero but NOT its real part. Connecting the
  -- eigenvalue to `z.val.re = 1/2` requires the full bijection s ↔ 1/2+it,
  -- i.e. a "reconstruction" axiom on the structure. Here we lift that
  -- missing piece to an explicit hypothesis: each nontrivial zeta zero
  -- admits the critical-line decomposition `z.val = 1/2 + i z.val.im`. The
  -- proof then reduces to a single Complex.re/im calculation (via simp).
  -- Once `BerryKeatingOperator` is strengthened with a reconstruction
  -- field, `hrec` can be discharged from that field and this theorem
  -- becomes unconditional.
  -- REFERENCE: Berry & Keating (1999); Hilbert-Polya program.

/-- **Riemann Hypothesis** (conditional form):
All nontrivial zeros of the Riemann zeta function have real part 1/2,
given the per-zero critical-line decomposition `hrec`.

The operator `bk` is passed to `spectralBridge`, which does not use it:
the conclusion follows from `hrec` alone (s919 honesty note). The
conclusion is Mathlib's `RiemannHypothesis` in the in-file form
(`forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis`), and the
unconditional RH remains a Millennium Prize Problem.

NOTE: PROVED (conditional form, not sorry'd): the body is
`fun z => spectralBridge bk z (hrec z)`. This packages `spectralBridge`
into the standard RH statement form `∀ z, z.val.re = 1/2`, gated on the
per-zero reconstruction hypothesis `hrec`. The *unconditional* RH stays
open because no `BerryKeatingOperator` field supplies `hrec`. -/
theorem riemannHypothesis_conditional (bk : BerryKeatingOperator H)
    (hrec : ∀ z : NontrivialZetaZero,
      z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I) :
    ∀ (z : NontrivialZetaZero), z.val.re = 1 / 2 :=
  fun z => spectralBridge bk z (hrec z)

-- ============================================================
-- MONTGOMERY PAIR CORRELATION
-- ============================================================

/-- **Montgomery's Pair Correlation Conjecture** (1973):
The pair correlation function of the nontrivial zeros of zeta matches
the GUE (Gaussian Unitary Ensemble) pair correlation function.

If the zeros are t_1, t_2, ..., the pair correlation is:
  R_2(alpha) = 1 - (sin(pi*alpha) / (pi*alpha))^2

This is exactly the pair correlation of eigenvalues of large random
Hermitian matrices (GUE). The match provides strong numerical evidence
for the spectral interpretation of the zeros.

Physics significance: GUE statistics arise universally for quantum
systems whose classical limit is chaotic. The Hamiltonian H = xp on
the half-line IS classically chaotic (it generates hyperbolic dilation),
so the GUE connection is PREDICTED by the Berry-Keating conjecture.

Upgraded (session 244) to opaque `MontgomeryPairCorrelationHolds`. -/
opaque MontgomeryPairCorrelationHolds : Prop
axiom MontgomeryPairCorrelationHolds.placeholder : MontgomeryPairCorrelationHolds

theorem montgomeryPairCorrelation : MontgomeryPairCorrelationHolds :=
  MontgomeryPairCorrelationHolds.placeholder
  -- NOTE: Montgomery's pair correlation conjecture (1973). Proved for restricted
  -- class of test functions by Montgomery. Full conjecture is open.

-- ============================================================
-- CONNECTION TO CONNES' PROGRAM
-- ============================================================

/-- **Connes' trace formula approach** (1999):
The nontrivial zeros of zeta appear as an absorption spectrum in a
noncommutative geometric setting.

Connes constructs a noncommutative space (the adele class space)
and shows that the Riemann zeta function arises as a spectral
invariant of a natural operator on this space. The zeros appear
where the trace formula "absorbs" rather than "emits."

This connects the Berry-Keating spectral interpretation to the
deep algebraic structure of number fields via noncommutative geometry.

NOTE: Formalizing Connes' approach requires adeles, which are not
yet in Mathlib. This is a typed placeholder for future work.

Upgraded (session 244) to opaque `ConnesTraceFormulaHolds`. -/
opaque ConnesTraceFormulaHolds : Prop
axiom ConnesTraceFormulaHolds.placeholder : ConnesTraceFormulaHolds

theorem connesTraceFormula : ConnesTraceFormulaHolds :=
  ConnesTraceFormulaHolds.placeholder
  -- NOTE: Connes' approach (1999) requires adeles and noncommutative geometry.
  -- Neither is in Mathlib.
  -- REFERENCE: Connes, Selecta Math. 5 (1999) 29-106

-- ============================================================
-- INLINE VALIDATION
-- ============================================================

-- Verify the key structures are well-formed
#check @BerryKeatingOperator
#check @NontrivialZetaZero
#check @berryKeatingConjecture
#check @spectralBridge
#check @riemannHypothesis_conditional

-- Verify connection to PhysProof's spectral infrastructure
#check @UnboundedOperator
#check @UnboundedOperator.IsSelfAdjoint
#check @UnboundedOperator.pointSpectrum
#check @UnboundedOperator.spectrum
#check @SpectralMeasure
#check @SpectralMeasure.RepresentsBorel
#check @PhysProof.UnboundedOperator.spectrum_real

-- Iter-15 (session 346) structural-typing additions
#check @BerryKeatingOperatorExistenceProperty
#check @berryKeatingOperatorExistenceProperty
#check @BerryKeatingOperatorExistenceProperty.criticalLineDecomposition
#check @BerryKeatingOperatorExistenceProperty.zero_decomposition_at
#check @BerryKeatingOperatorExistenceProperty.zero_re_eq_half
#check @BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line
#check @BerryKeatingOperatorExistenceProperty.nonempty_operator
#check @BerryKeatingOperatorExistenceProperty.spectralBridge_apply
#check @BerryKeatingOperatorExistenceProperty.toExistential
#check @BerryKeatingOperatorExistenceProperty.toNonemptyExistential

-- Iter-15 path-β axiom hygiene: the projections are hypothesis-form and
-- introduce no axiom beyond the kernel set. Since s919
-- berryKeatingConjecture_unconditional is the diagonal witness, so its
-- closure is the kernel set too (pinned by `assert_pure_kernel` below).
#print axioms berryKeatingConjecture_unconditional
#print axioms BerryKeatingOperatorExistenceProperty.zero_re_eq_half
#print axioms BerryKeatingOperatorExistenceProperty.spectralBridge_apply
#print axioms BerryKeatingOperatorExistenceProperty.toNonemptyExistential

-- Session 919: the property is Mathlib's RiemannHypothesis, and the axiom is
-- stated as RH. Expected closures: the four equivalence theorems are the
-- kernel set alone; berryKeatingOperatorExistenceProperty is the kernel set
-- plus riemann_hypothesis_axiom (its only non-kernel dependency).
#check @riemann_hypothesis_axiom
#check @re_pos_and_re_lt_one_of_riemannZeta_eq_zero
#check @forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis
#check @berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half
#check @berryKeatingOperatorExistenceProperty_iff_riemannHypothesis
#print axioms berryKeatingOperatorExistenceProperty_iff_riemannHypothesis
#print axioms berryKeatingOperatorExistenceProperty

-- Session 711 diagonal-instantiation additions (the measurable twin's
-- #check retired s888 with the theorem, prop-2026-08-12-009)
#check @diagonalBKSpectralMeasure
#check @diagonalBerryKeatingOperator
#check @berryKeatingOperator_exists_diagonal
#check @diagonalBKSpectralMeasure_representsC

-- Session 732 (ST-A7 path-(b) Stage 3), UPGRADED s808: the closure is now
-- the kernel set alone. Expected axiom list of the RepresentsC witness
-- statement:
-- [propext, Classical.choice, Quot.sound]
-- — NEITHER weighted_stepFun_L2_convergence NOR
-- integralBounded_indicatorBdd_tendsto_axiom, and no longer Nelson: the
-- s732 Nelson-presence positive control in PVMIntegrationAxiomAudit.lean
-- FIRED when `diagOpMax_isSelfAdjoint` was re-proved without it, exactly as
-- its standing note said it would, and is now an inverted pin plus
-- `assert_pure_kernel`. (The measurable twin this block used to contrast
-- against — same operator, same constructed measure, two extra
-- statement-inherited axioms — was deleted s888.)
#print axioms diagonalBKSpectralMeasure_representsC

-- Session 711 axiom hygiene, tightened s726: the diagonal witness must NOT
-- depend on the RH axiom (riemann_hypothesis_axiom; before s919
-- berry_keating_operator_existence_axiom) NOR (since the s726
-- re-founding on the constructive diagPVM + Represents bridge) on
-- spectral_theorem_axiom — nor on the two kernel-refuted PVM-integration
-- axioms (statement-level dependencies of Represents itself; deleted s905
-- and s906 respectively) nor on Nelson (an axiom from s422 to s918, a theorem
-- since) — since s808 the closure is
-- the kernel set alone. This is
-- the machine-checked content of the
-- statement-verification catch: bare BerryKeatingOperator existence
-- carries no Berry-Keating debt, and now no spectral-theorem debt either.
#print axioms diagonalBerryKeatingOperator
#print axioms berryKeatingOperator_exists_diagonal

-- Session 919 purity pins. Each fails the build if the declaration ever
-- rests on any axiom beyond propext, Classical.choice and Quot.sound. The
-- first is the s919 re-proof; the next four are the equivalence chain that
-- makes the RH restatement of the axiom a theorem-backed rename, not a
-- relabelling on faith.
assert_pure_kernel berryKeatingConjecture_unconditional
assert_pure_kernel re_pos_and_re_lt_one_of_riemannZeta_eq_zero
assert_pure_kernel forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis
assert_pure_kernel berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half
assert_pure_kernel berryKeatingOperatorExistenceProperty_iff_riemannHypothesis

end PhysProof.RiemannHypothesis

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.RiemannHypothesis
-- assert_no_sorry berryKeatingConjecture  -- skip: conditional form, type sig references BerryKeatingOperator → SpectralMeasure transitively sorry-dependent (spectralPVM cluster, unaffected by compact_simple_classification axiom refactor)
-- assert_no_sorry spectralBridge  -- skip: conditional form, same spectralPVM cluster dependency
-- Session 250: _unconditional companion closed via the then-axiom
-- berry_keating_operator_existence_axiom. Session 919: re-proved from the
-- diagonal witness, pure kernel (assert_pure_kernel in the validation block).
-- No sorry in the proof body; assert_no_sorry passes.
assert_no_sorry berryKeatingConjecture_unconditional
assert_no_sorry connesTraceFormula
assert_no_sorry montgomeryPairCorrelation
-- Session 346 iter-15: structural-typing additions for Berry-Keating.
-- The witness theorem `berryKeatingOperatorExistenceProperty` is, since
-- s919, the RH axiom `riemann_hypothesis_axiom` pushed through the pure-kernel
-- equivalence with RH; all path-β projections are pure kernel computations
-- from the witness with no sorry.
assert_no_sorry berryKeatingOperatorExistenceProperty
assert_no_sorry BerryKeatingOperatorExistenceProperty.criticalLineDecomposition
assert_no_sorry BerryKeatingOperatorExistenceProperty.zero_decomposition_at
assert_no_sorry BerryKeatingOperatorExistenceProperty.zero_re_eq_half
assert_no_sorry BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line
assert_no_sorry BerryKeatingOperatorExistenceProperty.nonempty_operator
assert_no_sorry BerryKeatingOperatorExistenceProperty.spectralBridge_apply
assert_no_sorry BerryKeatingOperatorExistenceProperty.toExistential
assert_no_sorry BerryKeatingOperatorExistenceProperty.toNonemptyExistential
end PhysProof.RiemannHypothesis
-- ============================================================

-- ============================================================
-- s919 importer-compat: body of PhysProof/Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean
-- (its only Targets.RiemannHypothesis import is satisfied by the patched body above)
-- ============================================================

open PhysProof ProjectionValuedMeasure

-- The two foundations: the axiom-free convergence and the CLM it builds.
assert_pure_kernel stepApprox_convergence_continuous
assert_pure_kernel integralBoundedContinuous

-- The bridge to the abstract operator and the convergence API (s573 direct proofs).
assert_pure_kernel integralBoundedContinuous_eq_pvmIntegralOp
assert_pure_kernel integralBoundedContinuous_tendsto_stepApprox

-- The continuous-f operator *-algebra: unit, sum, composition (= product),
-- adjoint, and zero — all re-proved off the axiom-free tendsto in s573.
assert_pure_kernel integralBoundedContinuous_one
assert_pure_kernel integralBoundedContinuous_add
assert_pure_kernel integralBoundedContinuous_comp
assert_pure_kernel integralBoundedContinuous_adjoint
assert_pure_kernel integralBoundedContinuous_zero

-- (The `#print axioms integralBoundedContinuous_eq_integralBounded` sanity probe
-- that sat here was removed with its subject at s905, road-001 step C. The
-- positive controls below still show the command fires.)

-- ============================================================
-- Stage 1 of ST-A7 path-b (s729, META/st-a7-path-b-program-2026-07-23.md):
-- `spectralUnitaryOp` swapped its body from the measurable `integralBounded`
-- to the axiom-free `integralBoundedContinuous` (witness `expFun_continuous`),
-- and the five unitary-group algebra proofs were re-pointed onto the
-- continuous twins above. These pins certify that U(t)'s calculus no longer
-- rides `weighted_stepFun_L2_convergence`. The generator half of Stone's
-- theorem statement-inherited the axiom via `Represents` until s905, when the
-- `Represents`-quantified sites were deleted (road-001 step A).
assert_pure_kernel expFun_continuous
assert_pure_kernel spectralUnitaryOp
assert_pure_kernel spectralUnitaryOp_inner_preserving
assert_pure_kernel spectralUnitaryOp_surjective
assert_pure_kernel spectralUnitaryGroup
assert_pure_kernel spectralUnitaryGroup_map_add
assert_pure_kernel spectralUnitaryGroup_map_zero
-- `spectralUnitaryGroup_strong_continuity` closes axiom-free too: its proof
-- rides `integralBoundedContinuous_tendsto_stepApprox` + `tendsto_proj_Ico_to_id`
-- (both axiom-free) after the s729 re-plumbing, so it is pinned as well.
assert_pure_kernel spectralUnitaryGroup_strong_continuity

-- ============================================================
-- Stage 0 of ST-A7 path-b (META/st-a7-path-b-program-2026-07-23.md):
-- three axiom-free API lemmas on the continuous calculus — positivity of
-- the diagonal, operator-norm bound, and the windowed uniform bound (with
-- the window-localization helpers extracted from the private proof
-- `cauchySeq_stepApprox_fixed`). Prerequisites for the Stage-2 clamp
-- unbounded calculus. Each is proved off the axiom-free continuous
-- tendsto; these pins are the fail-closed certificate.
assert_pure_kernel integralBoundedContinuous_re_inner_nonneg
assert_pure_kernel norm_integralBoundedContinuous_le
assert_pure_kernel norm_integralBoundedContinuous_apply_le
assert_pure_kernel proj_apply_eq_zero_of_disjoint
assert_pure_kernel proj_dyadic_cell_window_eq_zero
assert_pure_kernel norm_stepApprox_proj_window_le
assert_pure_kernel norm_integralBoundedContinuous_proj_window_le
assert_pure_kernel norm_integralBoundedContinuous_window_clamp_le

-- ============================================================
-- Stage 2 of ST-A7 path-b (s731, META/st-a7-path-b-program-2026-07-23.md):
-- the clamp-based unbounded functional calculus (ClampedIntegral.lean) —
-- an ADDITIVE parallel to the measurable integralUnbounded chain (deleted s905), with
-- every declaration certified free of BOTH kernel-refuted PVM axioms (.refuted-axioms.json):
--
--   (1) `weighted_stepFun_L2_convergence` — pinned with the ident-resolving
--       `assert_not_axiom` (the axiom is public);
--   (2) `integralBounded_indicatorBdd_tendsto_axiom` — declared PRIVATE in
--       PVMIntegration.lean, invisible to cross-module name resolution, so
--       it is pinned with the string-matching `assert_not_axiom_matching`
--       (exact-or-private-suffix match on the fully-qualified logical name).
--       DELETED s905 (road-001 step D) once its last consumer went with the
--       `integralUnbounded` bloc, so every (2)-pin below is now vacuously green
--       BY DESIGN — deletion, not rename (the s797 `spectral_theorem_axiom`
--       precedent). No positive control for (2) can exist any more.
--
-- POSITIVE CONTROL for (1) — REMOVED s906 (road-001 U6), because its subject is
-- gone. The control sat on the measurable `integralBounded`, which carried (1)
-- through its definition; U6 deleted the axiom and the construction together, so
-- the line could no longer resolve. There is no replacement positive control for
-- (1) for the same reason there is none for (2): a control needs a live carrier,
-- and a retired axiom has none. What replaces both is an absence check one level
-- up — `assert_axiom_retired` on each of the two names in `PhysProof.lean` —
-- which fails the build if either axiom is ever re-declared, and so keeps every
-- pin below honestly vacuous rather than unwatched. The pins themselves are kept
-- as the record of what was certified clean while the axioms were live.

-- Leg 1-2: the clamp symbol, its pointwise facts, the clamped integrals.
assert_pure_kernel clampId
assert_not_axiom_matching clampId uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampId_continuous
assert_not_axiom_matching clampId_continuous uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel norm_clampId_le
assert_not_axiom_matching norm_clampId_le uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampId_bdd
assert_not_axiom_matching clampId_bdd uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel norm_clampId_le_abs
assert_not_axiom_matching norm_clampId_le_abs uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampId_of_abs_le
assert_not_axiom_matching clampId_of_abs_le uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampId_conj_mul_re_nonneg
assert_not_axiom_matching clampId_conj_mul_re_nonneg uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampId_normSq_le_conj_mul_re
assert_not_axiom_matching clampId_normSq_le_conj_mul_re uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampId_conj_mul_sub_re_nonneg
assert_not_axiom_matching clampId_conj_mul_sub_re_nonneg uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampIntegral
assert_not_axiom_matching clampIntegral uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- Leg 3: the Cauchy leg (surviving-Pythagoras inequality route).
assert_pure_kernel norm_sq_le_re_inner_clampIntegral
assert_not_axiom_matching norm_sq_le_re_inner_clampIntegral uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel norm_clampIntegral_mono
assert_not_axiom_matching norm_clampIntegral_mono uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel cauchySeq_clampIntegrals
assert_not_axiom_matching cauchySeq_clampIntegrals uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- Leg 4: the clamp domain and the replacement (window-projection) density
-- leg — the step where the measurable route pays axiom (2) and the clamp
-- route provably does not.
assert_pure_kernel clampDomain
assert_not_axiom_matching clampDomain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel proj_window_mem_clampDomain
assert_not_axiom_matching proj_window_mem_clampDomain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampDomain_dense
assert_not_axiom_matching clampDomain_dense uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- Leg 5: the unbounded operator and its public characterizations.
assert_pure_kernel clampLinearMap
assert_not_axiom_matching clampLinearMap uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampedIntegralUnbounded
assert_not_axiom_matching clampedIntegralUnbounded uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel mem_clampDomain_iff
assert_not_axiom_matching mem_clampDomain_iff uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_pure_kernel clampedIntegralUnbounded_apply_eq_of_tendsto
assert_not_axiom_matching clampedIntegralUnbounded_apply_eq_of_tendsto uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- ============================================================
-- Stage 3 of ST-A7 path-b (s732, META/st-a7-path-b-program-2026-07-23.md):
-- the Berry-Keating endgame — Nelson-only at s732, PURE KERNEL since s808
-- (see the positive-control note below). `RepresentsC` (the clamp-calculus
-- sibling of `SpectralMeasure.Represents`, deleted s905), the diagonal domain-equality /
-- value-agreement legs, the first `RepresentsC` instance, and the BK
-- witness restatement — every link dual-pinned against BOTH PVM
-- kernel-refuted axioms. The measurable `Represents` chain kept both axioms
-- BY STATEMENT (its predicate named `integralUnbounded`; deleted s905); these pins
-- certify the parallel chain never re-acquires them.

-- The clamp-deficit pointwise bound (Stage-3 division-form deficit engine).
assert_pure_kernel norm_sub_clampId_le_abs
assert_not_axiom_matching norm_sub_clampId_le_abs uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The predicate itself: statement-clean of both axioms (the design goal —
-- `Represents` could not be pinned this way, its statement carried them; deleted s905).
assert_pure_kernel SpectralMeasure.RepresentsC
assert_not_axiom_matching SpectralMeasure.RepresentsC uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The diagonal evaluation lemma (axiom-free continuous tie instance).
assert_pure_kernel UnboundedOperator.clampIntegral_diagPVM
assert_not_axiom_matching UnboundedOperator.clampIntegral_diagPVM uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The domain-equality leg: maxDomain = clampDomain on the diagonal.
assert_pure_kernel UnboundedOperator.diagOpMax_domain_eq_clampedIntegralUnbounded_domain
assert_not_axiom_matching UnboundedOperator.diagOpMax_domain_eq_clampedIntegralUnbounded_domain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The value-agreement leg: clamped integrals converge to the maximal action.
assert_pure_kernel UnboundedOperator.tendsto_clampIntegrals_diagOpMax
assert_not_axiom_matching UnboundedOperator.tendsto_clampIntegrals_diagOpMax uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The first RepresentsC instance: the constructive diagonal bridge.
assert_pure_kernel UnboundedOperator.diagPVM_representsC_diagOpMax
assert_not_axiom_matching UnboundedOperator.diagPVM_representsC_diagOpMax uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The endgame: the Berry-Keating witness statement, free of BOTH PVM axioms.
assert_not_axiom_matching RiemannHypothesis.diagonalBKSpectralMeasure_representsC uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- THE ABOVE FIRED, AS DESIGNED (s808). The line here used to be a POSITIVE
-- CONTROL asserting Nelson PRESENCE, with the standing note: "If Nelson is
-- ever retired from `diagOpMax_isSelfAdjoint`, this line fails and the endgame
-- claim upgrades to 'kernel set only' — update the docstrings when it fires."
--
-- It fired. s808 proved `diagOpMax_isSelfAdjoint` by the direct Riesz route
-- (`diagOpMax_isSelfAdjoint_direct`, DiagonalOperatorMaximal.lean): symmetry
-- plus `D(D_max*) ⊆ D(D_max)`, the latter read off one coordinate at a time
-- against the basis vectors. No analytic vectors, no essential
-- self-adjointness, no Nelson. So the Berry-Keating endgame closure is now the
-- kernel set ONLY, and the assertion is inverted to match the fact: Nelson is
-- ABSENT, and `assert_pure_kernel` states the stronger claim directly.
--
-- Keeping the inverted pin (rather than deleting the line) is the point: it
-- fails again if anything re-introduces an axiom on this chain.
--
-- s918: Nelson's theorem is now a theorem of the same name (AnalyticVector.lean,
-- section `NelsonRoute`), so no axiom matches this pattern anywhere and the pin
-- below is vacuously true. It is kept because it costs nothing and fires again
-- if an axiom under that name ever returns; `assert_axiom_retired` in
-- PhysProof.lean states the absence directly, and `assert_pure_kernel` below
-- carries the content.
assert_not_axiom_matching RiemannHypothesis.diagonalBKSpectralMeasure_representsC uses
  "PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom"
assert_pure_kernel RiemannHypothesis.diagonalBKSpectralMeasure_representsC

-- RETIRED s888: the POSITIVE CONTROL pair on the measurable twin
-- (`assert_uses_axiom_matching RiemannHypothesis.diagonalBKSpectralMeasure_represents
-- uses …` for both PVM axioms) is GONE because the twin it pinned is gone —
-- deleted with the DiagonalRepresents measurable bloc under
-- prop-2026-08-12-009 (the predicate swap). This is the pin's designed end
-- state: it existed to state, machine-checked, WHY `RepresentsC` exists;
-- with the measurable statement deleted there is nothing left to contrast
-- against, and the `assert_pure_kernel` line above carries the surviving
-- claim directly.

-- ============================================================
-- s919 proposed ROOT pins, exercised in a module copy (not part of the patch)
-- ============================================================
assert_axiom_retired "PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom"
assert_pure_kernel PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional
assert_pure_kernel PhysProof.RiemannHypothesis.berryKeatingOperatorExistenceProperty_iff_riemannHypothesis
assert_axiom_carriers_confined
  PhysProof.RiemannHypothesis.riemann_hypothesis_axiom to
  PhysProof.RiemannHypothesis.riemann_hypothesis_axiom
  PhysProof.RiemannHypothesis.berryKeatingOperatorExistenceProperty
  PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom
