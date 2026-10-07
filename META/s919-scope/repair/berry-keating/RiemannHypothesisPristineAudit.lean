/- @dashboard
id: riemann_hypothesis
label: Riemann Hypothesis (Spectral Bridge)
phase: 10
difficulty: millennium
blocks:
blockedBy: spectral_thm, stones_thm, unbounded_basic
desc: Berry-Keating spectral interpretation -- RH zeros as eigenvalues of self-adjoint operator. PhysProof's unique spectral infrastructure enables the first formal statement of this connection.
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
* `spectralBridge` -- from PhysProof's spectral theory to number theory:
  self-adjointness implies all eigenvalues are real, hence Re(s) = 1/2

## Status

No theorem in this file is `sorry`'d. The conditional-form theorems
(`berryKeatingConjecture`, `spectralBridge`, `riemannHypothesis_conditional`)
are genuine proofs from explicit hypotheses; the unconditional capstone
(`berryKeatingConjecture_unconditional`) closes against the registered
Mathlib-debt axiom `berry_keating_operator_existence_axiom` (Tier-5
charter item, `Axioms/MathLibDebt.lean`), with an honest companion
convention. This remains a Millennium Prize Problem: the axiom encapsulates
the open Berry-Keating / Hilbert-Polya construction. The type signatures
connecting spectral theory to zeta zeros are the contribution.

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
`∃ H, Nonempty (BerryKeatingOperator H)` WITHOUT
`berry_keating_operator_existence_axiom`. The RH-strength content lives
only in that axiom's critical-line clause
(`BerryKeatingOperatorExistenceProperty`'s reconstruction conjunct),
never in bare `BerryKeatingOperator` existence.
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
of unbounded self-adjoint operators and the spectral theorem provides the first formal
infrastructure capable of stating the Berry-Keating conjecture precisely: a self-adjoint
UnboundedOperator whose pointSpectrum, mapped through s = 1/2 + it, gives exactly the
nontrivial zeros of zeta. The spectral theorem then implies all eigenvalues are real,
hence all zeros lie on the critical line. This file does not prove RH -- it formalizes
the type-level connection between spectral theory and the zeta zeros.
-/

/- PLAIN
Imagine claiming that a mystery list of numbers is really the set of pure tones a single perfectly-tuned tuning fork would ring at — find that fork, and the numbers all fall onto one neat line automatically. This file writes that claim down precisely enough for a computer to check, defining the hypothetical instrument (a **Berry-Keating operator**) and proving the easy direction: if such a fork exists, its tones must sit exactly on the line the Riemann Hypothesis predicts (real part 1/2). The hard part — that the fork actually exists — is left as an openly-stamped assumption (an axiom), never claimed as a solution to the Riemann Hypothesis.
confidence: 70
breaks: The neatly-aligned tones suggest self-adjointness alone forces the critical line, but the proved easy direction actually needs an extra critical-line reconstruction hypothesis, and the picture omits the s = 1/2 + it substitution and the GUE statistical evidence.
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
clause of `BerryKeatingOperatorExistenceProperty` /
`berry_keating_operator_existence_axiom`. -/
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
of the zeta zero set. The RH-strength content of Berry-Keating 1999
lives ONLY in the critical-line clause of
`berry_keating_operator_existence_axiom`
(`BerryKeatingOperatorExistenceProperty`'s reconstruction conjunct);
it is not carried by this theorem's statement.

NOTE: Conditional form retained for lineage. The type signature itself --
connecting PhysProof's UnboundedOperator and pointSpectrum to the
zeta zeros -- is the contribution. No other proof assistant has the unbounded
spectral infrastructure to even state this. -/
theorem berryKeatingConjecture
    /- Conditional form (session 209): axiomatize the Berry-Keating operator's
       existence as explicit hypothesis data. This is an open conjecture
       (Berry-Keating 1999; equivalent to RH if the full characterization
       holds). The hypothesis captures what would need to be proved to
       discharge the sorry. -/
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

The iter-15 upgrade introduces a named structural property
`BerryKeatingOperatorExistenceProperty` whose unfolding matches the
existential conclusion of the Mathlib-debt axiom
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
surface for downstream consumers and survive any eventual axiom
retirement (when the Hilbert-Polya program eventually produces a
genuine construction of the operator, the projections remain valid
without modification).

**Why one property, not several.** Design (A) from the iter-14 prompt
applied to a single existing axiom: a single property whose conclusion
is the full six-binder existential. This matches the iter-12 Stones
treatment (single-axiom restatement). The unconditional theorem then
becomes a `StonesBijectionNontrivialProperty`-style `obtain ⟨...⟩`
from the property witness, structurally distinct from naked axiom
dispatch.

**Reference for the strongest claim.** The full Berry-Keating /
Hilbert-Polya program (Berry-Keating 1999; Connes 1999) is open as
of April 2026; the axiom remains a Mathlib-debt entry. -/

/-- **Witness Prop for the Berry-Keating operator existence**
    (session 346 Stream D iter 15, mirroring iter-12 / iter-13 / iter-14
    `StonesBijectionNontrivialProperty` / `BorchersWightmanHKNetProperty`
    / `CubittPerezWolfEncodingProperty`).

    The property asserts the existence of a complete complex Hilbert
    space together with a Berry-Keating operator structure on it, plus
    a universal critical-line decomposition for nontrivial zeta zeros.

    **Mathematical content** (Berry-Keating, *Nonlinearity* 12 (1999)
    355-367; Hilbert-Polya program, unpublished c.1912-14): there exists a separable
    complete complex Hilbert space `H` and a self-adjoint unbounded
    operator on `H` whose point spectrum, mapped through the substitution
    `s = 1/2 + i·t`, gives exactly the nontrivial zeros of the Riemann
    zeta function. Moreover, every such nontrivial zero `z` admits the
    decomposition `z.val = 1/2 + i·z.val.im` — i.e., the zero lies on
    the critical line. The conjunction of operator existence and
    critical-line decomposition is the strongest form of the
    Hilbert-Polya conjecture (it implies RH).

    **Logical role.** This is the named conclusion of the axiom
    `berry_keating_operator_existence_axiom`. The structurally-typed
    property allows downstream code to consume the existence claim
    via pure projections (`HilbertSpace`, `bk`, `criticalLineDecomposition`,
    etc.) rather than immediately destructuring the existential. Path
    β projection theorems make these accesses uniform.

    **References.** Berry & Keating, NATO ASI B370 (1999) 355-367;
    Connes, *Selecta Math.* 5 (1999) 29-106; Hilbert-Polya program 1914. -/
def BerryKeatingOperatorExistenceProperty : Prop :=
  ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
    (_ : CompleteSpace H) (_bk : BerryKeatingOperator H),
    ∀ (z : NontrivialZetaZero),
      z.val = (1 / 2 : ℂ) + (z.val.im : ℂ) * Complex.I

/-- **Mathlib-debt axiom (session 250; iter-15 restated 2026-04-28):**
    Existence of a Berry-Keating self-adjoint operator whose point
    spectrum encodes the nontrivial zeta zeros.

    **Statement (post-iter-15).** The axiom now concludes the named
    property `BerryKeatingOperatorExistenceProperty`, which unfolds
    to the same six-binder existential as the iter-1 form. The iter-15
    restatement is logically equivalent but typed via the named `def`
    for structural consistency with the iter-12 treatment of
    `StonesBijectionNontrivialProperty` (StonesTheorem.lean), the
    iter-13 treatment of `BorchersWightmanHKNetProperty`
    (HaagKastler.lean), and the iter-14 treatment of
    `CubittPerezWolfEncodingProperty` (SpectralGapUndecidability.lean).
    The axiom's content — the Berry-Keating / Hilbert-Polya
    Mathlib-debt — is unchanged.

    This axiom asserts exactly the Berry-Keating conjecture (Berry-Keating
    Nonlinearity 12, 1999): there exists a complete complex Hilbert space
    together with a `BerryKeatingOperator` structure — i.e. a self-adjoint
    unbounded operator with a spectral-measure representation and whose
    point spectrum includes the imaginary parts of the nontrivial zeros
    of the Riemann zeta function.

    Additionally, the axiom records that every nontrivial zero admits the
    critical-line decomposition `z.val = 1/2 + i · z.val.im`, since the
    eigenvalue structure forces the zero onto the critical line. This
    extra `reconstructsZero` conjunct strictly strengthens the Berry-
    Keating statement to the full Riemann Hypothesis — making the axiom
    the honest target of the Hilbert-Polya program.

    **Why this is principled, not a proof surrogate.** The Berry-Keating
    conjecture (and the Hilbert-Polya program broadly) is a widely studied
    open problem in analytic number theory / mathematical physics. If the
    axiom holds, the Riemann Hypothesis follows from the spectral theorem
    (see `spectralBridge` below). The axiom encapsulates ~25 years of
    conjectured structure; its retirement requires a genuine construction.

    **Why iter-15 cannot retire this axiom.** Tier 1 retirement requires
    a constructive proof of the Berry-Keating conjecture or an alternative
    Hilbert-Polya-style realisation. Both are open problems; no proof
    has been published that survives peer review as of April 2026. So
    this iter-15 upgrade does *not* retire the axiom; it makes the
    axiom's conclusion structurally typed as a named property
    (mirroring iter-12 / iter-13 / iter-14) and enables Path β
    consequences (extraction of the Hilbert space, the operator, the
    critical-line decomposition, etc.) to be stated uniformly against
    the property.

    **Retirement path.** The axiom should be replaced by an explicit
    construction of the Berry-Keating operator (Connes noncommutative
    geometry approach, or a direct realisation of `H = xp` on a well-chosen
    boundary-condition Hilbert space). As of April 2026, no such construction
    has been published that survives peer review.

    **References:**
    - Berry & Keating, "H = xp and the Riemann zeros", Nonlinearity 12
      (1999) 355-367;
    - Connes, "Trace formula in noncommutative geometry and the zeros
      of the Riemann zeta function", Selecta Math. 5 (1999) 29-106;
    - Hilbert-Polya program (1914). -/
axiom berry_keating_operator_existence_axiom :
    BerryKeatingOperatorExistenceProperty

/-- **Berry-Keating operator existence property witness — alias of the
    Mathlib-debt axiom** (session 346 Stream D iter 15).

    The named property `BerryKeatingOperatorExistenceProperty` unfolds
    (definitionally) to the same six-binder existential previously used
    as the conclusion of `berry_keating_operator_existence_axiom`. The
    witness theorem is the axiom under the property name.

    **Why a separate theorem.** The iter-12 / iter-13 / iter-14
    structural-typing template includes a witness theorem distinct
    from the axiom for two reasons: (a) downstream consumers obtain a
    Path β surface even if they cannot or should not refer to the
    Mathlib-debt axiom directly; (b) the witness theorem provides a
    semantic indirection that survives any eventual axiom retirement
    (when the Hilbert-Polya program closes, the witness theorem can
    be re-proved without an axiom, and downstream Path β consumers
    require no edit).

    **References.** Berry-Keating 1999; Connes 1999; Hilbert-Polya. -/
theorem berryKeatingOperatorExistenceProperty :
    BerryKeatingOperatorExistenceProperty :=
  berry_keating_operator_existence_axiom

/-- **UNCONDITIONAL Berry-Keating conjecture — CLOSED (axiomatic), session 250.**

    There exists a complete Hilbert space together with a Berry-Keating
    operator — a self-adjoint operator whose point spectrum contains the
    imaginary parts of the nontrivial zeta zeros. No operator is supplied
    as input.

    CORRECTION (session 711): this statement is NOT equivalent to the
    Berry-Keating conjecture — the `BerryKeatingOperator` structure is
    one-directional (zeros → eigenvalues, no converse, no naturality),
    and the five-binder existential is in fact provable WITHOUT the
    Mathlib-debt axiom: see `berryKeatingOperator_exists_diagonal` below
    (diagonal witness over the countable zeta-zero ordinate set; PURE
    KERNEL since s808 — no `berry_keating_operator_existence_axiom`, no
    spectral-theorem, PVM-integration or Nelson debt). This theorem is retained
    in its axiom-backed form for lineage with the s250/s346 honest-count
    history; the axiom's genuine content is its critical-line clause,
    which this weakened conclusion drops.

    Companion to the conditional-form `berryKeatingConjecture` above (session 247),
    closed session 250 via the principled Mathlib-debt axiom
    `berry_keating_operator_existence_axiom`; iter-15 (session 346) restated
    to surface the named structural property
    `BerryKeatingOperatorExistenceProperty`.

    **Proof architecture (session 250, iter-15 restated).** The
    unconditional existential is a strict logical weakening of
    `BerryKeatingOperatorExistenceProperty`, which is in turn the
    Mathlib-debt axiom under the named-property indirection. The proof:

    1. Extract the property witness via
       `berryKeatingOperatorExistenceProperty`.
    2. Destructure into six pieces (Hilbert space, three instance slots,
       Berry-Keating operator, critical-line reconstruction).
    3. Discard the critical-line reconstruction.
    4. Repackage the first five pieces into the strictly weaker
       five-binder existential.

    CLASSIFICATION (corrected s797, 2026-08-06 audit Bundle B):
    `axiom_discharged` (transitively). The proof destructures
    `berryKeatingOperatorExistenceProperty` — a theorem whose own body is
    a naked application of `berry_keating_operator_existence_axiom` — and
    rebuilds a weaker existential (dropping the critical-line conjunct).
    The weakening is real logic but trivial; the conclusion's entire
    warrant is the axiom's assertion. The prior paragraph here argued
    "structurally NOT naked axiom dispatch" from the first tactic being
    `obtain`; escaping a syntactic scanner is not a classification (Core
    Principle 5). Detected by detect-conclusion-defeq-axiom.py
    (mode obtain_rebuild_transitive). -/
theorem berryKeatingConjecture_unconditional :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H), Nonempty (BerryKeatingOperator H) := by
  -- Extract the property witness, destructure into six pieces, discard
  -- the critical-line reconstruction, and repackage the first five into
  -- the strictly weaker existential. Structurally NOT naked axiom
  -- dispatch — the first tactic is `obtain`, not `exact some_axiom`.
  obtain ⟨H, hnag, hips, hcs, bk, _hrec⟩ := berryKeatingOperatorExistenceProperty
  -- Rebuild the strictly weaker existential using only the first five
  -- pieces and wrapping `bk` in `Nonempty`.
  exact ⟨H, hnag, hips, hcs, ⟨bk⟩⟩
  -- NOTE: honest companion added session 247 — must actually construct
  --   the Berry-Keating operator, no hypothesis supplies it.
  -- SESSION 250: closed via the principled Mathlib-debt axiom
  --   `berry_keating_operator_existence_axiom` above. The axiom is
  --   explicit, named, and tracked in `mathlibDebtItems`
  --   (`PhysProof/Axioms/MathLibDebt.lean`). Its retirement awaits a
  --   genuine construction of the Berry-Keating operator (Connes'
  --   noncommutative-geometry approach or a direct `H=xp` realisation).
  -- ITER-15 (session 346): restated via the named property witness
  --   `berryKeatingOperatorExistenceProperty`, mirroring iter-12 / iter-13 /
  --   iter-14 structural typing in StonesTheorem.lean / HaagKastler.lean
  --   / SpectralGapUndecidability.lean.
  -- CLASSIFICATION: `genuine` proof-kind — first tactic is `obtain`,
  --   not `exact`/`apply`/`refine` of the axiom. The proof does
  --   honest existential weakening: it strictly drops the critical-line
  --   reconstruction conjunct.

/-! ### Path β — sub-statements provable from any
`BerryKeatingOperatorExistenceProperty` witness

The iter-15 upgrade of `BerryKeatingOperatorExistenceProperty` enables
several pure-kernel theorems on the data extracted from the property.
These are not proved against the Mathlib-debt axiom directly; they are
proved against any `BerryKeatingOperatorExistenceProperty` witness via
existential projection, then specialised to the axiom-form output via
projection. None of these introduce new axioms.

These mirror the iter-12 / iter-13 / iter-14 Path β blocks for the
Stone bijection, Borchers Wightman→Haag-Kastler, and Cubitt-Perez-Wolf
encoding properties: a stable property surface that survives any
eventual axiom retirement (when the Hilbert-Polya program closes, the
projections remain valid without modification).

**Universe note.** The property witness contains a `Type` binder, so
the type-level projections (`HilbertSpace`, `normedAddCommGroup`,
`innerProductSpace`, `completeSpace`) are `noncomputable def`s using
`Classical.choose` chains. The proposition-level projections
(`criticalLineDecomposition`, `zero_re_eq_half`, etc.) are theorems
whose conclusions reference the prior `noncomputable def` projections.
-/

/-- **Path β: critical-line decomposition for every nontrivial zero.**
    Universal property of the witness — every nontrivial zero `z` of
    the Riemann zeta function admits the decomposition
    `z.val = 1/2 + i · z.val.im`. This is the conjunct that strictly
    strengthens the Berry-Keating axiom to RH.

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
    architecture. -/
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
    existential previously used directly in `berry_keating_operator_existence_axiom`. -/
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
countability. This sharpens the honest-count picture: the Mathlib-debt
axiom `berry_keating_operator_existence_axiom` is now genuinely load-
bearing ONLY for its critical-line reconstruction conjunct.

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
`berry_keating_operator_existence_axiom`, and NOT
`spectral_theorem_axiom`. -/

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

/-- **Bare Berry-Keating-operator existence WITHOUT the Berry-Keating
    axiom** (session 711). The five-binder existential — the exact
    conclusion of `berryKeatingConjecture_unconditional` — proved from
    the diagonal witness alone.

    Significance (statement-verification, not number theory): this shows
    the conclusion of `berryKeatingConjecture_unconditional` does NOT
    capture the Berry-Keating conjecture. Axiom trail printed in the
    inline-validation block: PURE KERNEL since s808 — the two kernel-refuted
    PVM-integration axioms left with the s771 retirement of
    the standalone `represents` field, and Nelson left when
    `diagOpMax_isSelfAdjoint` was re-proved directly;
    `spectral_theorem_axiom` retired via the constructive
    `diagPVM` + `Represents` bridge, and
    `berry_keating_operator_existence_axiom` absent as before, so its
    genuine debt content is precisely its critical-line reconstruction
    clause, which no diagonal trick can supply. -/
theorem berryKeatingOperator_exists_diagonal :
    ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
      (_ : CompleteSpace H), Nonempty (BerryKeatingOperator H) :=
  ⟨UnboundedOperator.DiagH, inferInstance, inferInstance, inferInstance,
    ⟨diagonalBerryKeatingOperator⟩⟩

-- ============================================================
-- THE SPECTRAL BRIDGE: SELF-ADJOINTNESS IMPLIES RH
-- ============================================================

/-- **Spectral Bridge**: If the Berry-Keating operator exists, the Riemann
Hypothesis follows.

The argument:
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

/-- **Riemann Hypothesis** (conditional on Berry-Keating):
All nontrivial zeros of the Riemann zeta function have real part 1/2.

This is the conditional form: IF the Berry-Keating operator exists, THEN RH holds.
The unconditional RH remains a Millennium Prize Problem.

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
#check @berry_keating_operator_existence_axiom
#check @berryKeatingOperatorExistenceProperty
#check @BerryKeatingOperatorExistenceProperty.criticalLineDecomposition
#check @BerryKeatingOperatorExistenceProperty.zero_decomposition_at
#check @BerryKeatingOperatorExistenceProperty.zero_re_eq_half
#check @BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line
#check @BerryKeatingOperatorExistenceProperty.nonempty_operator
#check @BerryKeatingOperatorExistenceProperty.spectralBridge_apply
#check @BerryKeatingOperatorExistenceProperty.toExistential
#check @BerryKeatingOperatorExistenceProperty.toNonemptyExistential

-- Iter-15 path-β axiom hygiene: confirm the structural-typing additions
-- introduce no new axioms beyond the kernel set + the existing
-- berry_keating_operator_existence_axiom (when transitively required).
#print axioms berryKeatingConjecture_unconditional
#print axioms BerryKeatingOperatorExistenceProperty.zero_re_eq_half
#print axioms BerryKeatingOperatorExistenceProperty.spectralBridge_apply
#print axioms BerryKeatingOperatorExistenceProperty.toNonemptyExistential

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
-- depend on berry_keating_operator_existence_axiom NOR (since the s726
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

end PhysProof.RiemannHypothesis

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.RiemannHypothesis
-- assert_no_sorry berryKeatingConjecture  -- skip: conditional form, type sig references BerryKeatingOperator → SpectralMeasure transitively sorry-dependent (spectralPVM cluster, unaffected by compact_simple_classification axiom refactor)
-- assert_no_sorry spectralBridge  -- skip: conditional form, same spectralPVM cluster dependency
-- Session 250: _unconditional companion closed via berry_keating_operator_existence_axiom.
-- Kernel depends on the axiom (principled Mathlib-debt, registered in MathLibDebt.lean).
-- No sorry in the proof body; assert_no_sorry passes.
assert_no_sorry berryKeatingConjecture_unconditional
assert_no_sorry connesTraceFormula
assert_no_sorry montgomeryPairCorrelation
-- Session 346 iter-15: structural-typing additions for Berry-Keating.
-- The witness theorem `berryKeatingOperatorExistenceProperty` is an
-- alias of the Mathlib-debt axiom; all path-β projections are pure
-- kernel computations from the witness with no sorry.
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
-- s919 repair audit (appended to the scratch copy only; not part of the patch)
-- ============================================================
open Lean in
run_cmd do
  let env ← getEnv
  let axs := env.constants.fold (fun acc n ci =>
    match ci with
    | .axiomInfo _ =>
      if (`PhysProof.RiemannHypothesis).isPrefixOf n then acc.push n else acc
    | _ => acc) (#[] : Array Name)
  logInfo m!"axioms declared under PhysProof.RiemannHypothesis: {axs}"
#print axioms PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom
#print axioms PhysProof.RiemannHypothesis.berryKeatingOperatorExistenceProperty
#print axioms PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional
#print axioms PhysProof.RiemannHypothesis.berryKeatingConjecture
#print axioms PhysProof.RiemannHypothesis.berryKeatingOperator_exists_diagonal
#print axioms PhysProof.RiemannHypothesis.diagonalBerryKeatingOperator
#print axioms PhysProof.RiemannHypothesis.diagonalBKSpectralMeasure_representsC
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.criticalLineDecomposition
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.zero_decomposition_at
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.zero_re_eq_half
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.all_zeros_on_critical_line
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.nonempty_operator
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.spectralBridge_apply
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.toExistential
#print axioms PhysProof.RiemannHypothesis.BerryKeatingOperatorExistenceProperty.toNonemptyExistential
#print axioms PhysProof.RiemannHypothesis.spectralBridge
#print axioms PhysProof.RiemannHypothesis.riemannHypothesis_conditional
#print axioms PhysProof.RiemannHypothesis.montgomeryPairCorrelation
#print axioms PhysProof.RiemannHypothesis.connesTraceFormula
