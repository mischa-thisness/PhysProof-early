/- @dashboard
id: born_rule_from_bits
label: Born Rule from Bits
phase: 9
difficulty: very-hard
blocks: digital_physics
blockedBy: algorithmic_probability, martin_lof_randomness, hilbert_qm
desc: Deriving the Born rule (p = |ψ|²) from algorithmic probability — the deepest form of "It from Bit" where probability itself emerges from computation
relevance: This is the crown jewel of the "It from Bit" module. If the Born rule can be DERIVED rather than POSTULATED, then probability itself is "from bit" — the conversion rate between quantum amplitudes and measurement outcomes is determined by algorithmic probability.
diffRationale: Very hard. Multiple approaches exist (Zurek envariance, Deutsch-Wallace, algorithmic). Each requires substantial quantum mechanics formalization. The type signatures are the main contribution; proofs will be sorry'd.
ref: Zurek (2005), Deutsch (1999), Solomonoff (1964)
url: https://en.wikipedia.org/wiki/Born_rule
links:
  - Born rule (Wikipedia) | https://en.wikipedia.org/wiki/Born_rule | wiki
  - Zurek, Envariance (2005) | https://arxiv.org/abs/quant-ph/0405161 | paper
  - Deutsch, Quantum Decision Theory (1999) | https://doi.org/10.1098/rspa.1999.0443 | paper
  - Carroll & Sebens, Self-Locating Uncertainty (2014) | https://arxiv.org/abs/1405.7907 | paper
  - Wallace, The Emergent Multiverse (2012) | https://doi.org/10.1093/acprof:oso/9780199546961.001.0001 | paper
  - Gleason's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Gleason%27s_theorem | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Born Rule from Bits

> "The Born rule is not a separate postulate — it is a consequence
>  of the structure of quantum mechanics and the nature of probability."
> — Wojciech Zurek (2005)

## The Problem

The Born rule states: the probability of measuring outcome |φ⟩ when
the system is in state |ψ⟩ is p = |⟨φ|ψ⟩|². This is usually taken
as a POSTULATE of quantum mechanics.

But in the "It from Bit" framework, we want to DERIVE everything from
computation. If probability is postulated, it's not "from bit."

## Three Approaches

1. **Zurek's envariance** (2005): Environment-assisted invariance of
   entangled states implies the Born rule through a symmetry argument.
   The most constructive approach.

2. **Deutsch-Wallace decision theory** (1999/2012): In many-worlds,
   a rational agent must weight branches by |amplitude|² to make
   optimal decisions. Controversial (accused of circularity).

3. **Algorithmic probability** (Solomonoff 1964 + this file): The
   probability of measurement outcome x is proportional to the number
   of short programs producing x. The Born rule MUST be consistent
   with this algorithmic weighting (by Solomonoff dominance).

## Main definitions

* `bornProbability` — p = |⟨φ|ψ⟩|² (the standard Born rule)
* `born_rule_from_algorithmic_probability` — under a computability
  hypothesis on the Born distribution, |αᵢ|² ≤ C · M(encode i) for some
  C > 0 (via Solomonoff dominance); consistency, not derivation
* `solomonoff_bounds_born_probability` — corollary: positive Born
  probability forces positive Solomonoff prior

## Connection to "It from Bit"

This is the DEEPEST level of "It from Bit":
- Layer 1: Physics → Computation (BF gap detector)
- Layer 2: Thermodynamics → Information (Landauer, Bekenstein)
- Layer 3: PROBABILITY → Computation (Born rule from bits)

If the Born rule is derived from algorithmic probability, then
ALL of quantum mechanics — not just observables, but their
PROBABILITIES — emerges from computation.

## References

- Zurek, W.H. (2005). "Probabilities from Entanglement, Born's Rule
  from Envariance." Phys. Rev. A 71: 052105.
- Deutsch, D. (1999). "Quantum Theory of Probability and Decisions."
  Proc. R. Soc. A 455: 3129-3137.
- Wallace, D. (2012). The Emergent Multiverse. OUP.
- Carroll, S. & Sebens, C. (2014). "Many Worlds, the Born Rule, and
  Self-Locating Uncertainty." arXiv:1405.7907.
- Gleason, A. (1957). "Measures on the Closed Subspaces of a Hilbert
  Space." Journal of Mathematics and Mechanics 6(6): 885-893.
-/

/- NARRATIVE
This file formalizes three approaches to deriving the Born rule p = |<phi|psi>|^2 from
computational and information-theoretic principles rather than postulating it. Zurek's
envariance argument (2005) shows that environment-assisted invariance of entangled states
forces the Born rule as the unique consistent probability assignment. The Deutsch-Wallace
decision-theoretic approach (1999/2012) derives it from rational agent behavior in a
many-worlds setting. The algorithmic probability approach connects Born probabilities to
the Solomonoff prior: the probability of a measurement outcome x is proportional to the
number of short programs producing x, and the Born rule must be consistent with this
algorithmic weighting by Solomonoff dominance. Since the s646 audit the consistency claim
is carried by the type, not just the prose: born_rule_from_algorithmic_probability proves
|alpha_i|^2 <= C * M(encode i) for a positive constant C, under the hypothesis that the
Born distribution is computable (a ComputableMeasure agreeing with it on the encoding),
with the constant supplied by the Solomonoff dominance theorem; the corollary
solomonoff_bounds_born_probability shows positive Born probability forces positive
algorithmic probability. This is consistency, not derivation -- a full derivation requires
envariance or decision theory. It is still the deepest layer of "It from Bit": if
probability itself is constrained by computation, then ALL of quantum mechanics, not just
observables but their probabilities, is "from bit." The file depends on HilbertSpaceQM.lean
for the quantum mechanics infrastructure and AlgorithmicProbability.lean for the Solomonoff
prior, and blocks the digital_physics capstone theorem.
-/

/- PLAIN
The **Born rule** is the rule that turns a quantum wave into the odds of each thing you might see when you look at it. This file proves a leash on those odds: the chance the rule assigns to any outcome can never be more than a fixed multiple of how likely a very short computer program is to print that outcome -- so simple-to-describe results set a ceiling the quantum odds cannot climb past. It is like proving a casino's payouts can never exceed a budget fixed by how compressible each result is, rather than re-deriving the whole payout table from scratch. The dashed route -- actually deriving the odds from the bits -- is named but not yet walked.
confidence: 72
breaks: The ceiling only binds IF the quantum odds are already assumed computable, and 'short program' compresses the Solomonoff prior's weighted sum over ALL programs; the drawing shows the proven bound, not the still-open derivation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <polyline points="9,62 13,55 17,62 21,55 25,62" stroke="var(--text2)"/>
  <rect x="31" y="44" width="11" height="22" stroke="var(--green)"/>
  <line x1="27" y1="37" x2="46" y2="37" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="51" y1="30" x2="51" y2="42" stroke="var(--text2)"/>
  <line x1="54" y1="32" x2="63" y2="32" stroke="var(--text2)"/>
  <line x1="54" y1="36" x2="60" y2="36" stroke="var(--text2)"/>
  <line x1="54" y1="40" x2="64" y2="40" stroke="var(--text2)"/>
  <line x1="51" y1="36" x2="46" y2="37" stroke="var(--text2)"/>
  <path d="M 56 44 Q 50 60 41 63" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <polyline points="37,60 41,63 44,59" stroke="var(--amber)"/>
</svg>
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Topology.Algebra.InfiniteSum.Basic
import PhysProof.Physics.Quantum.HilbertSpaceQM
import Mathlib.Util.AssertNoSorry
import PhysProof.Foundations.AlgorithmicInfo.AlgorithmicProbability

/- REFERENCES
PAPER: Born 1926
  url: https://doi.org/10.1007/BF01397477
  "Zur Quantenmechanik der Stossvorgaenge. Z. Phys. 37: 863-867. Original statement of the Born rule: p = |<phi|psi>|^2."

PAPER: Zurek 2005
  url: https://doi.org/10.1103/PhysRevA.71.052105
  doi: 10.1103/physics.2.54
  arxiv: quant-ph/0312058v3
  abstract: Recently, W. H. Zurek presented a novel derivation of the Born rule based on a mechanism termed environment-assisted invariance, or "envariance" [W. H. Zurek, Phys. Rev. Lett. 90(2), 120404 (2003)]. We review this approach and identify fundamental...
  open_access: https://doi.org/10.1007/s10701-004-1941-6
  "Probabilities from Entanglement, Born's Rule from Envariance. Phys. Rev. A 71: 052105. Derives Born rule from environment-assisted invariance (envariance) of entangled states."

PAPER: Deutsch 1999
  url: https://doi.org/10.1098/rspa.1999.0443
  "Quantum Theory of Probability and Decisions. Proc. R. Soc. A 455: 3129-3137. Decision-theoretic derivation of Born rule in many-worlds."

TEXTBOOK: Wallace, The Emergent Multiverse (2012)
  url: https://doi.org/10.1093/acprof:oso/9780199546961.001.0001
  doi: 10.1093/acprof:oso/9780199546961.001.0001
  cited_by: 430
  "Chapter 5: Probability in the Everett interpretation. Extends Deutsch's argument to full decision-theoretic framework."

PAPER: Gleason 1957
  url: https://doi.org/10.1512/iumj.1957.6.56050
  doi: 10.2307/211607
  arxiv: 2205.00493v1
  abstract: Gleason's theorem [A. Gleason, J. Math. Mech., \textbf{6}, 885 (1957)] is an important result in the foundations of quantum mechanics, where it justifies the Born rule as a mathematical consequence of the quantum formalism. Formally, it presents a...
  open_access: https://arxiv.org/pdf/2205.00493v1
  "Measures on the Closed Subspaces of a Hilbert Space. J. Math. Mech. 6(6): 885-893. Proves the Born rule is the UNIQUE probability measure consistent with the Hilbert space structure (dim >= 3)."

PAPER: Solomonoff 1964
  url: https://doi.org/10.1016/S0019-9958(64)90223-2
  doi: 10.1016/S0019-9958(64)90223-2
  "A Formal Theory of Inductive Inference. Solomonoff dominance (from AlgorithmicProbability.lean) provides the consistency constraint between Born probabilities and algorithmic probability. Part I is the doi above; Part II is doi 10.1016/S0019-9958(64)90131-7. (Record repaired 2026-10-05: the previous doi was an obituary of Ray Solomonoff in Algorithms 3(3).)"
-/

set_option autoImplicit false

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## Part I: The Born Rule (Standard Statement)

Before deriving the Born rule, we state it precisely. -/

/-- The Born probability: the probability of measuring outcome
corresponding to state `φ` when the system is in state `ψ`.

p = |⟨φ|ψ⟩|² = ‖⟨φ, ψ⟩_ℂ‖²

Note: Mathlib's inner product is linear in the FIRST argument
(mathematician's convention). Physics uses linear in the second.
We follow Mathlib's convention in the code.

Reference: Born, M. (1926). "Zur Quantenmechanik der Stoßvorgänge."
Zeitschrift für Physik 37: 863-867. -/
noncomputable def bornProbability (φ ψ : H) : ℝ :=
  ‖@inner ℂ _ _ φ ψ‖ ^ 2

/-- Born probability is non-negative. -/
theorem bornProbability_nonneg (φ ψ : H) : 0 ≤ bornProbability φ ψ := by
  unfold bornProbability
  positivity

/-- Born probability of measuring ψ in its own state is ‖ψ‖⁴.
For a unit vector, this is 1 (certainty). -/
theorem bornProbability_self (ψ : H) :
    bornProbability ψ ψ = ‖@inner ℂ _ _ ψ ψ‖ ^ 2 := by
  rfl

/-- For orthogonal states, Born probability is 0. -/
theorem bornProbability_orthogonal (φ ψ : H) (horth : @inner ℂ _ _ φ ψ = 0) :
    bornProbability φ ψ = 0 := by
  unfold bornProbability
  simp [horth]

/-- The Born probability of the zero state is zero.

    In a three-slit experiment this is the ideal all-slits-blocked
    background term `P₀`, which enters the experimental Sorkin
    numerator with a minus sign (Sinha et al. 2010, Eqs. 4-6). The
    ideal theory value is exactly `0`; a real detector's `P₀` is the
    dark-count background it must subtract. -/
theorem bornProbability_zero_right (φ : H) : bornProbability φ 0 = 0 := by
  unfold bornProbability
  simp

/-- **The ℂ-level third-order cancellation.**

    For any three complex amplitudes the alternating sum of squared
    moduli over the non-empty subsets of `{x, y, z}` vanishes:
    every real cross-term `2 Re(x conj y)` appears once in the triple
    term and once among the pairs, so all six cancel exactly. -/
lemma sq_norm_add_add_third_order (x y z : ℂ) :
    ‖x + y + z‖ ^ 2 - ‖x + y‖ ^ 2 - ‖x + z‖ ^ 2 - ‖y + z‖ ^ 2
      + ‖x‖ ^ 2 + ‖y‖ ^ 2 + ‖z‖ ^ 2 = 0 := by
  simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im]
  ring

/-- **Sorkin third-order interference vanishes** (Sorkin 1994).

    For three amplitude contributions `ψA, ψB, ψC` (the three open-slit
    states) and an outcome state `φ`, the Sorkin third-order term

      I_ABC := P(A∪B∪C) − P(A∪B) − P(A∪C) − P(B∪C) + P(A) + P(B) + P(C)

    of the Born probability is identically zero, with no normalization
    or unit-vector hypothesis. The reason is structural rather than
    numerical: the Born rule is a *quadratic* form in the amplitude, so
    pairwise interference already exhausts all interference and there is
    no genuinely three-way term left to measure.

    This is the theoretical side of the Sorkin three-slit experiments;
    the measured normalized parameter κ is bounded near zero in
    `Validation/QuantumInfo/SorkinThreeSlitTest.lean`. The experimental
    numerator additionally subtracts the all-blocked background `P₀`
    (`bornProbability_zero_right`, ideally zero).

    Reference: Sorkin, R. D. (1994). "Quantum mechanics as quantum
    measure theory." Mod. Phys. Lett. A 9: 3119-3127. -/
theorem sorkin_third_order_vanishes (φ ψA ψB ψC : H) :
    bornProbability φ (ψA + ψB + ψC)
      - bornProbability φ (ψA + ψB)
      - bornProbability φ (ψA + ψC)
      - bornProbability φ (ψB + ψC)
      + bornProbability φ ψA + bornProbability φ ψB + bornProbability φ ψC = 0 := by
  unfold bornProbability
  simp only [inner_add_right]
  exact sq_norm_add_add_third_order _ _ _

/-! ## Part II: Zurek's Envariance Approach

Envariance (environment-assisted invariance) derives the Born rule
from two premises:
1. Quantum states are vectors in Hilbert space (W0)
2. Unitary evolution preserves inner products

The key idea: if a system S is entangled with an environment E in
state |Ψ⟩ = Σ αᵢ|sᵢ⟩|eᵢ⟩, then certain unitary operations on E
leave the state of S invariant (envariance). The unique probability
assignment consistent with envariance is |αᵢ|². -/

/-- **Envariance principle (simplified).**

If a bipartite state |Ψ⟩ = Σ αᵢ|sᵢ⟩|eᵢ⟩ satisfies:
  for every unitary U_E on the environment that permutes {|eᵢ⟩},
  the reduced state of S is unchanged,

then the unique probability assignment to outcomes {sᵢ} consistent
with this invariance is p(sᵢ) = |αᵢ|².

This is Zurek's derivation of the Born rule, stripped to its logical
essence. The full proof requires:
1. Schmidt decomposition of bipartite states
2. Partial trace / reduced density matrix
3. Uniqueness argument via symmetry

Reference: Zurek (2005), Theorem 1. -/
def EnvariancePrinciple (n : ℕ) (amplitudes : Fin n → ℂ) : Prop :=
  -- The unique probability assignment consistent with envariance:
  -- p(i) = |α_i|² / Σ |α_j|²
  ∀ (prob : Fin n → ℝ),
    (∀ i, 0 ≤ prob i) →
    (∑ i, prob i = 1) →
    -- If prob is consistent with envariance symmetries...
    -- (simplified: prob must be invariant under permutations that preserve |α|²)
    (∀ σ : Equiv.Perm (Fin n),
      (∀ i, Complex.normSq (amplitudes i) = Complex.normSq (amplitudes (σ i))) →
      (∀ i, prob i = prob (σ i))) →
    -- ...then prob must be the Born rule
    ∀ i, prob i = Complex.normSq (amplitudes i) / ∑ j, Complex.normSq (amplitudes j)

/-! ## Part III: Born Rule from Algorithmic Probability -/

/-- **Theorem 12: Born rule is consistent with algorithmic probability.**

If the Born probabilities of a measurement are computable — witnessed by a
`ComputableMeasure` `μ` (relative to a prefix-free interpreter `U`) that
agrees with them on an encoding of the outcomes — then there is a constant
`C > 0` with

  |αᵢ|² ≤ C · M(encode i)   for every outcome i,

where `M` is the Solomonoff prior. The constant comes from Solomonoff
dominance (`solomonoff_dominance`, Theorem 11): `C = 1 / c_μ`, where
`c_μ = 2^{-|p_μ|}` is the dominance constant of `μ`. In other words, the
Born rule cannot systematically exceed algorithmic probability.

**Why this matters for "It from Bit":**
This theorem says PROBABILITY is bounded by computation. The Born rule |ψ|²
cannot out-weigh the universal prior on any computably-encoded outcome —
the "bit" (computational complexity) constrains the "it" (physical
probability).

**Caveats:**
- This is a CONSISTENCY result, not a derivation. Full derivation
  requires either Zurek's envariance or Deutsch-Wallace decision theory.
- The computability of the Born distribution is a HYPOTHESIS (`μ`,
  `h_born`), not a conclusion: encoding quantum outcomes as finite strings
  and exhibiting the computable measure is non-trivial and depends on the
  encoding scheme. The constant C depends on the description length of μ.
- **Honesty note (audit s646):** a previous version of this theorem
  concluded only non-negativity plus its own normalization hypothesis
  restated — no interpreter, prior, or constant appeared in the type. The
  type now carries the docstring's actual claim p(x) ≤ C · M(x).

Reference: Synthesis of Zurek (2005) and Solomonoff (1964);
Li & Vitányi (2019), Theorem 4.3.3. -/
theorem born_rule_from_algorithmic_probability
    (U : PrefixFreeInterpreter) (n : ℕ) (amplitudes : Fin n → ℂ)
    (encode : Fin n → List UInt8) (μ : ComputableMeasure U)
    (h_born : ∀ i, μ.prob (encode i) = Complex.normSq (amplitudes i)) :
    ∃ C : ℝ, 0 < C ∧
      ∀ i, Complex.normSq (amplitudes i) ≤ C * solomonoffPrior U (encode i) := by
  obtain ⟨c, hc, hdom⟩ := solomonoff_dominance U μ
  refine ⟨1 / c, by positivity, fun i => ?_⟩
  have h1 := hdom (encode i)
  rw [ge_iff_le] at h1
  calc Complex.normSq (amplitudes i)
      = μ.prob (encode i) := (h_born i).symm
    _ = (1 / c) * (c * μ.prob (encode i)) := by
        rw [one_div, inv_mul_cancel_left₀ (ne_of_gt hc)]
    _ ≤ (1 / c) * solomonoffPrior U (encode i) :=
        mul_le_mul_of_nonneg_left h1 (by positivity)

/-! ## Part IV: Bridges to Earlier Phases -/

/-- **Bridge 2: Born probability matches HilbertSpaceQM's expectation value.**

The `bornProbability` defined here (raw inner product squared) is
consistent with the `expectationValue` from HilbertSpaceQM.lean.
For a projection operator P onto the state φ, the expectation value
⟨ψ, Pψ⟩ equals |⟨φ, ψ⟩|² when φ is a unit vector.

This bridges the information-theoretic Born rule (this file) to the
quantum mechanical Born rule (HilbertSpaceQM.lean).

**Honesty note (unused-hypothesis audit, session 749).** Read the paragraph
above as motivation, not as a description of what is proved below. The
statement is `bornProbability φ ψ = ‖⟪φ, ψ⟫‖ ^ 2`, and `bornProbability` is
*defined* as exactly that, so the proof is `rfl` and the equation holds for
every `φ` — unit vector or not. `hφ : ‖φ‖ = 1` is **not consumed**: it records
the regime in which the equation carries the physical reading, and nothing more.
The projection-operator statement in the motivation — that `⟪ψ, Pψ⟫ = |⟪φ, ψ⟫|²`
for `P` the projection onto `φ` — is a genuine theorem, and it is *not* this
one; it is not proved in this file. -/
theorem born_probability_consistent_with_QM
    (φ ψ : H) (hφ : ‖φ‖ = 1) :
    bornProbability φ ψ = ‖@inner ℂ _ _ φ ψ‖ ^ 2 := by
  rfl

/-- **Bridge 9: positive Born probability forces positive Solomonoff prior.**

Under the same computability hypothesis as
`born_rule_from_algorithmic_probability`, an outcome with POSITIVE Born
probability must have POSITIVE algorithmic probability: the Born rule
cannot assign probability mass to outcomes the Solomonoff prior gives
measure zero. This is the "never assigns positive probability to outcomes
of zero algorithmic probability" half of the consistency claim, derived
from the quantitative bound of Theorem 12.

**Honesty note (audit s646):** a previous version of this theorem concluded
only a conjunction of two non-negativity facts and its own normalization
hypothesis restated — no comparison between the two quantities in its name
appeared in the type. The type now carries an actual bound. -/
theorem solomonoff_bounds_born_probability
    (U : PrefixFreeInterpreter)
    (n : ℕ) (amplitudes : Fin n → ℂ)
    (encode : Fin n → List UInt8) (μ : ComputableMeasure U)
    (h_born : ∀ i, μ.prob (encode i) = Complex.normSq (amplitudes i)) :
    ∀ i, 0 < Complex.normSq (amplitudes i) →
      0 < solomonoffPrior U (encode i) := by
  intro i hpos
  obtain ⟨C, hC, hbound⟩ :=
    born_rule_from_algorithmic_probability U n amplitudes encode μ h_born
  by_contra hM
  push_neg at hM
  have hCM : C * solomonoffPrior U (encode i) ≤ 0 :=
    mul_nonpos_of_nonneg_of_nonpos (le_of_lt hC) hM
  linarith [hbound i]

-- Type-check verification
#check @bornProbability
#check @bornProbability_nonneg
#check @bornProbability_orthogonal
#check @bornProbability_zero_right
#check @sq_norm_add_add_third_order
#check @sorkin_third_order_vanishes
#check @EnvariancePrinciple
#check @born_rule_from_algorithmic_probability
#check @born_probability_consistent_with_QM
#check @solomonoff_bounds_born_probability

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry born_rule_from_algorithmic_probability
assert_no_sorry bornProbability_nonneg
assert_no_sorry bornProbability_self
assert_no_sorry bornProbability_orthogonal
assert_no_sorry born_probability_consistent_with_QM
assert_no_sorry solomonoff_bounds_born_probability
end PhysProof
-- ============================================================
