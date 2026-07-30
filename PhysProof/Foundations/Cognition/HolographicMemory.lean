/- @dashboard
id: holographic_memory
label: Holographic Declarative Memory (convolution algebra + fan law)
phase: 10
difficulty: medium
blocks: common_model_compiled, cmc_awareness_bridge
blockedBy:
witness_level: intended
domain: cognitive-architecture
desc: Holographic Declarative Memory (Kelly & Reitter, AAAI FS-17-05; Kelly, Kwok & West 2015) — the vector-symbolic replacement for ACT-R's declarative memory — built in-house. Part 1 is the circular-convolution algebra of Plate's Holographic Reduced Representations over ZMod n: commutativity, associativity, bilinearity, the delta identity, and the annihilator, all proved from the definition. Part 2 is the retrieval geometry: the weighted cue-cosine law cos = v_k / sqrt(sum v_i^2) (the paper's equation 11), its uniform specialization cos = f^(-1/2), and STRICT ANTITONICITY in the fan — so the fan effect is DERIVED from orthogonality rather than fitted. Part 3 composes the paper's own equations 8, 9 and the fan law into a closed form the paper does not state: retrieval time is exactly F(f-1), LINEAR in fan, against ACT-R's fitted cube-root law 0.233(f_p f_l)^(1/3) + 0.845 — a discriminating prediction with its idealizing hypotheses named in the statement.
relevance: HDM is the one paper in the Common Model of Cognition Bulletin whose content is already mathematics; Kelly & Reitter present it as "a level of description that bridges symbolic, quantum, and neural models of cognition", and the fan-effect geometry is stated in the paper as an assertion about orthogonal vectors with two numeric instances (cosine 0.71 at fan 2, 0.58 at fan 3) and no proof. Proving it turns an asserted regularity into a theorem, and composing it with the paper's activation and latency equations yields a testable law that distinguishes HDM from the declarative-memory model it is proposed to replace. Measurements and the numeric checks live in Validation/CognitiveArchitectureTest.lean.
diffRationale: circConv over ZMod n with comm/assoc by Equiv.subLeft and Equiv.subRight reindexing; delta identity via Finset.sum_ite_eq'; bilinearity by Finset.sum_add_distrib and Finset.mul_sum. Retrieval geometry over an abstract real inner-product space with an Orthonormal family, using Orthonormal.inner_left_fintype and Orthonormal.inner_sum; norm computed through norm_eq_sqrt_real_inner. Fan antitonicity from Real.sqrt strict monotonicity; the linear-latency corollary from Real.exp_log on a positive argument. Zero sorrys, zero axioms.
ref: Kelly & Reitter, "Holographic Declarative Memory: Using Distributional Semantics within ACT-R", AAAI Technical Report FS-17-05, 382-387 (2017); Kelly, Kwok & West, ICCM 2015, 148-153; Plate, "Holographic Reduced Representations", IEEE Trans. Neural Networks 6, 623-641 (1995); Anderson & Reder, J. Exp. Psych. General 128, 186-197 (1999)
url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2641
links:
  - Kelly & Reitter, Holographic Declarative Memory (CMCB) | https://ojs.library.carleton.ca/index.php/cmcb/article/view/2641 | paper
  - Plate, Holographic Reduced Representations (IEEE TNN 1995) | https://doi.org/10.1109/72.377968 | paper
  - Common Model of Cognition Bulletin | https://ojs.library.carleton.ca/index.php/cmcb | paper
  - Circular convolution (Wikipedia) | https://en.wikipedia.org/wiki/Circular_convolution | wiki
  - Vector symbolic architectures | https://en.wikipedia.org/wiki/Hyperdimensional_computing | wiki
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-29
-/

/- NARRATIVE
ACT-R stores declarative knowledge as chunks — lists of slot:value pairs — each
carrying a base-level activation that decays as a power function of the time since
last use. Kelly and Reitter propose replacing that store entirely. In Holographic
Declarative Memory there are no chunks. There are only vectors, one per value, and
associations between values are bound into those vectors by circular convolution.
A memory vector is, in their phrase, "the sum of all questions to which that value
is the answer."

The first third of this module builds the binding operation. Circular convolution
on n-dimensional real vectors, indexed by ZMod n so that the wraparound is the
group structure rather than an arithmetic accident, is commutative, associative,
bilinear, and has the Kronecker delta at zero as its unit. Those five facts are
what license the algebraic manipulations HDM performs on cue vectors — the nested
permutation-and-convolve constructions of the paper's equations 2 and 3 assume
them silently. Plate proved them in 1995; here they are again, in a kernel.

The second third is where the real content is. The fan effect (Anderson 1974) is
that people are slower to judge a word appearing in more study pairs. Kelly, Kwok
and West explain it geometrically: the memory vector for a word with fan f is the
sum of f cue vectors, drawn at random and therefore "orthogonal in expectation",
so it sits at equal angle to all of them, and that angle grows with f. The paper
states the resulting law — "for a fan of f and perfectly orthogonal vectors, the
cosine is f^(-1/2)" — and its weighted generalization as equation 11, and offers
two numeric instances: fan 2 gives 45 degrees and cosine 0.71, fan 3 gives 55
degrees and cosine 0.58. It offers no proof. `fan_cosine_law` and
`fan_cosine_uniform` supply one, and `fan_cosine_strictAnti` supplies what the
paper is really claiming: the cosine STRICTLY DECREASES in the fan. That is the
fan effect itself, derived from orthogonality alone. Anderson and Reder had to set
the association strengths by hand; HDM learns them; and under idealization the
effect is not learned or fitted but forced.

The final third is a consequence the paper does not draw. Kelly and Reitter give
two more equations to convert between the two memory systems: activation is the
log-odds of the squared cosine (equation 8), and retrieval time is the latency
factor times e^{-A} (equation 9). Compose those with cos = f^{-1/2} and the
exponentials cancel exactly: retrieval time equals F(f-1), LINEAR in the fan.
ACT-R's fitted law for the same task is 0.233(f_person · f_place)^{1/3} + 0.845 —
a cube root. Two models proposed as substitutes for one another therefore predict
different functional forms for the very effect used to validate both, and the
difference is not a parameter choice.

CANDOR about that last result, because it would be easy to over-read.
`hdm_retrievalTime_linear_in_fan` is a theorem about the idealization, and the
idealization is in the hypotheses where a reader can see it: perfect orthogonality
(the real model uses vectors "orthogonal in expectation" at dimension 256), equal
weighting of every cue, exact rather than partial matching (the paper's fan
simulation decomposes a probe into all its sub-questions and sums them), and no
decay — which the fan simulation indeed sets, "a latency of F = 0.63 and no
decay." Under those four conditions the law is exact. Whether the simulated model
at finite dimension with partial matching shows a linear or a cube-root profile is
an empirical question this module does not settle, and `Validation/` records the
published correlations (r = 0.91 for HDM, r = 0.95 for the fitted ACT-R law)
without adjudicating between them.

Formalization status: zero sorry proof terms, zero axiom declarations.
-/

/- PLAIN
Imagine remembering things not as filed index cards but as arrows pointing out from the centre of a ball, where "hippy is in the park" is stored by twisting two arrows together into a third. This file proves the twisting operation behaves itself — you can twist in either order, group the twists however you like, and there is a "do nothing" twist — and then proves something you can feel: if you have learned three different facts about *hippy*, the single arrow standing for *hippy* has to sit halfway between all three, so it points less directly at any one of them than if you had learned only two. Pointing less directly means taking longer to answer. That is a real laboratory finding from 1974, and here it drops out of pure geometry rather than being tuned to match. Then the file follows the paper's own two conversion formulas to the end and finds a bonus the authors did not mention: this account predicts the delay grows **in a straight line** with the number of facts, while the older model it is meant to replace predicts a cube-root curve. Same experiment, two different shapes — which is exactly the kind of disagreement that can be settled by looking.
confidence: 84
breaks: the arrows-in-a-ball picture makes "orthogonal" sound like a property you can arrange, but in the real model the vectors are random and only *nearly* perpendicular, and the clean straight-line prediction depends on assuming they are exactly perpendicular and equally weighted — assumptions the picture hides and the theorem states.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="26" cy="30" r="17" stroke="var(--text3)" stroke-dasharray="2 3"/>
  <line x1="26" y1="30" x2="26" y2="13" stroke="var(--text2)"/>
  <line x1="26" y1="30" x2="41" y2="38" stroke="var(--text2)"/>
  <line x1="26" y1="30" x2="14" y2="44" stroke="var(--text2)"/>
  <line x1="26" y1="30" x2="34" y2="19" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M26 21 A 9 9 0 0 1 33 25" stroke="var(--amber)" stroke-width="1.2"/>
  <text x="52" y="18" font-size="8" fill="var(--green)" stroke="none">f=2</text>
  <text x="52" y="30" font-size="8" fill="var(--amber)" stroke="none">f=3</text>
  <text x="49" y="44" font-size="7" fill="var(--text3)" stroke="none">cos = f</text>
  <text x="66" y="41" font-size="6" fill="var(--text3)" stroke="none">-1/2</text>
  <polyline points="10,72 24,68 38,64 52,60 66,56" stroke="var(--green)" stroke-width="2"/>
  <path d="M10 72 Q 34 60 66 54" stroke="var(--red)" stroke-dasharray="3 2"/>
  <text x="8" y="60" font-size="6" fill="var(--text3)" stroke="none">RT</text>
</svg>
-/

/- REFERENCES
PAPER: Kelly & Reitter, "Holographic Declarative Memory: Using Distributional Semantics within ACT-R", in A Standard Model of the Mind, AAAI Technical Report FS-17-05, 382-387 (2017)
  url: https://ojs.library.carleton.ca/index.php/cmcb/article/view/2641
  "The source. Equation 1 is the memory-vector update with forgetting rate alpha; equation 2 the slot-permuted convolved cue; equation 3 the nested Pbefore construction for slotless chunks; equation 4 chunk coherence as a mean of cosines; equation 5 ACT-R base-level activation B_i = ln(sum t_j^{-d}); equation 6 the TODAM forgetting update; equation 7 the noise-based decay m_t = m_{t-1} + eta*n; equation 8 the cosine-to-activation conversion A = ln(C^2/(1-C^2)); equation 9 retrieval time RT = F e^{-A_i}; equation 10 the fitted ACT-R fan law T = 0.233 (f_person f_place)^{1/3} + 0.845 with r = 0.95; equation 11 the unequal-frequency cosine. The f^{-1/2} law and the 45-degree/0.71 and 55-degree/0.58 instances are stated in the 'Interference and the Fan Effect' section, attributed to Kelly, Kwok & West (2015), without proof."

PAPER: Kelly, Kwok & West, "Holographic declarative memory and the fan effect: A test case for a new memory model for ACT-R", ICCM 2015, 148-153
  "Where the geometric account of the fan effect originates, and the source of the two numeric instances. Reported fit r = 0.91 to Anderson & Reder's data using their parameters unchanged."

PAPER: Plate, "Holographic Reduced Representations", IEEE Transactions on Neural Networks 6, 623-641 (1995)
  url: https://doi.org/10.1109/72.377968
  doi: 10.1109/72.377968
  "Circular convolution as the binding operation of a distributed representation. The algebraic facts proved in Part 1 are his; this module reproves them in a kernel rather than citing them, per the in-house construction charter."

PAPER: Anderson, "Retrieval of propositional information from long-term memory", Cognitive Psychology 6, 451-474 (1974)
  "The fan effect. The empirical regularity Part 2 derives."

PAPER: Anderson & Reder, "The fan effect: New results and new theories", J. Experimental Psychology: General 128, 186-197 (1999)
  "The fitted ACT-R law, equation 10 of Kelly & Reitter, against which the linear prediction of Part 3 is a discriminating alternative."

PAPER: Murdock, "A theory for the storage and retrieval of item and associative information", Psychological Review 89, 609-626 (1982)
  "TODAM, the holographic memory model supplying the forgetting parameter alpha of equation 6."

PAPER: Busemeyer, Pothos, Franco & Trueblood, "A quantum theoretical explanation for probability judgement errors", Psychological Review 118, 193-218 (2011)
  "Kelly & Reitter position HDM as 'a realization of the quantum probability model of human judgment within a cognitive architecture', differing in that HDM learns the similarities rather than having them set by hand. The cosine-as-root-probability reading of the fan law is the point of contact."
-/

import Mathlib.Data.ZMod.Basic
import Mathlib.Analysis.InnerProductSpace.Orthonormal
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Cognition.HolographicMemory

**Holographic Declarative Memory** (Kelly & Reitter 2017) — the vector-symbolic
replacement for ACT-R's declarative memory — built in-house.

## Part 1 — the binding operation

`circConv` is circular convolution on `ZMod n → ℝ`, Plate's binding operation.
Proved: `circConv_comm`, `circConv_assoc`, `circConv_add_right`,
`circConv_smul_right`, `circConv_delta_left`, `circConv_zero_right`.

## Part 2 — the retrieval geometry, and the fan effect as a theorem

* `fan_cosine_law` — the paper's equation 11: `cos = v k / √(∑ v i ^ 2)`.
* `fan_cosine_uniform` — its uniform case, the paper's `f ^ (-1/2)`.
* `fan_cosine_strictAnti` — **strictly** decreasing in the fan. This is the fan
  effect, derived from orthogonality rather than fitted.

## Part 3 — a prediction the paper does not draw

* `hdm_retrievalTime_linear_in_fan` — composing equations 8, 9 and the fan law,
  retrieval time is exactly `F * (f - 1)`: linear in fan, against ACT-R's fitted
  cube root. The four idealizing hypotheses are in the statement.
-/

namespace PhysProof.Cognition

open Finset

/-! ## Part 1 — circular convolution (Plate 1995)

Indexing by `ZMod n` rather than `Fin n` makes the wraparound the additive group
structure, which is what the convolution identities actually use. -/

/-- **Circular convolution.** `(f ⊛ g) i = ∑ⱼ f j · g (i − j)`, the binding
    operation of Holographic Reduced Representations (Plate 1995) and of HDM.

    In Kelly & Reitter's notation this is `∗`: their equation 2 binds a
    slot-permuted value vector to a placeholder,
    `q_{color:? shape:square} = (P_color Φ) ∗ (P_shape e_square)`. -/
noncomputable def circConv {n : ℕ} [NeZero n] (f g : ZMod n → ℝ) : ZMod n → ℝ :=
  fun i => ∑ j : ZMod n, f j * g (i - j)

@[inherit_doc] scoped infixl:70 " ⊛ " => circConv

/-- **Binding is commutative.** Reindex the sum by the involution `j ↦ i − j`.

    This is what lets HDM treat a bound pair as an unordered association, and
    why the paper needs *permutations* `P_slot` to recover slot roles: the
    convolution itself cannot distinguish which side a value came from. -/
theorem circConv_comm {n : ℕ} [NeZero n] (f g : ZMod n → ℝ) : f ⊛ g = g ⊛ f := by
  funext i
  refine Fintype.sum_equiv (Equiv.subLeft i) _ _ (fun j => ?_)
  simp only [Equiv.subLeft_apply]
  have h : i - (i - j) = j := by ring
  rw [h]; ring

/-- **Binding is associative.** Reindex the inner sum by `k ↦ k − j`. -/
theorem circConv_assoc {n : ℕ} [NeZero n] (f g h : ZMod n → ℝ) :
    (f ⊛ g) ⊛ h = f ⊛ (g ⊛ h) := by
  funext i
  simp only [circConv, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => ?_
  refine Fintype.sum_equiv (Equiv.subRight j) _ _ (fun k => ?_)
  simp only [Equiv.subRight_apply]
  have hidx : i - j - (k - j) = i - k := by ring
  rw [hidx]; ring

/-- **Binding is additive in its right argument** — so a memory vector really is
    "the sum of all questions to which the value is the answer" (Kelly &
    Reitter's equation 1). -/
theorem circConv_add_right {n : ℕ} [NeZero n] (f g h : ZMod n → ℝ) :
    f ⊛ (g + h) = f ⊛ g + f ⊛ h := by
  funext i
  simp only [circConv, Pi.add_apply, mul_add]
  exact Finset.sum_add_distrib

/-- **Binding is additive in its left argument.** -/
theorem circConv_add_left {n : ℕ} [NeZero n] (f g h : ZMod n → ℝ) :
    (f + g) ⊛ h = f ⊛ h + g ⊛ h := by
  funext i
  simp only [circConv, Pi.add_apply, add_mul]
  exact Finset.sum_add_distrib

/-- **Binding commutes with scaling** — the forgetting rate `α` of equation 1
    passes through the convolution. -/
theorem circConv_smul_right {n : ℕ} [NeZero n] (c : ℝ) (f g : ZMod n → ℝ) :
    f ⊛ (c • g) = c • (f ⊛ g) := by
  funext i
  simp only [circConv, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  ring

/-- The Kronecker delta at `a`: the one-hot vector. -/
noncomputable def kdelta {n : ℕ} [NeZero n] (a : ZMod n) : ZMod n → ℝ :=
  fun i => if i = a then 1 else 0

/-- **`kdelta 0` is the unit of binding.** Convolving with the one-hot vector at
    the origin is the identity — the algebraic reason a "do nothing" binding
    exists in a holographic representation. -/
theorem circConv_delta_left {n : ℕ} [NeZero n] (f : ZMod n → ℝ) :
    (kdelta 0) ⊛ f = f := by
  funext i
  simp only [circConv, kdelta]
  rw [Finset.sum_eq_single (0 : ZMod n)]
  · simp
  · intro b _ hb; simp [hb]
  · intro h; exact absurd (Finset.mem_univ _) h

/-- **Binding annihilates the zero vector.** -/
theorem circConv_zero_right {n : ℕ} [NeZero n] (f : ZMod n → ℝ) :
    f ⊛ (0 : ZMod n → ℝ) = 0 := by
  funext i; simp [circConv]

/-! ### Commutativity has a price: roles collapse

Arora, West, Brook & Kelly (CMCB 1(3)) encode a relation `x R y` as a triple
product of the subject, relation and object vectors, and write the binding
operation as "(non-commutative circular convolution)" — a parenthetical, with no
argument for why the qualifier is needed. It is needed, and the reason is two
lines from the identities above. -/

/-- **Plain binding conflates subject and object.** `x R y` and `y R x` receive
    the *same* encoding under the triple product, because binding is a
    commutative and associative operation and the two expressions are products of
    the same three factors.

    Arora et al.'s encoding (their equation 4) is exactly this triple product. -/
theorem circConv_conflates_roles {n : ℕ} [NeZero n] (x r y : ZMod n → ℝ) :
    (x ⊛ r) ⊛ y = (y ⊛ r) ⊛ x :=
  calc (x ⊛ r) ⊛ y = y ⊛ (x ⊛ r)   := circConv_comm _ _
    _              = (y ⊛ x) ⊛ r   := (circConv_assoc _ _ _).symm
    _              = (x ⊛ y) ⊛ r   := by rw [circConv_comm y x]
    _              = x ⊛ (y ⊛ r)   := circConv_assoc _ _ _
    _              = (y ⊛ r) ⊛ x   := circConv_comm _ _

/-- **Therefore the non-commutative twist is NECESSARY, not stylistic.** There is
    no choice of subject, relation and object vectors whatsoever for which plain
    circular convolution distinguishes `x R y` from `y R x`.

    So a role-sensitive vector-symbolic encoding must break commutativity — by
    Plate's (1995) permutation twist, or by the slot permutations `P_slot` that
    Kelly & Reitter's HDM applies before convolving (their equation 2). This
    module builds the plain operation and proves the obstruction; it does not
    construct the twist.

    Neither paper states this. It is what putting the algebra next to the
    parenthetical yields. -/
theorem circConv_no_roleSensitive_pair {n : ℕ} [NeZero n] :
    ¬ ∃ x r y : ZMod n → ℝ, (x ⊛ r) ⊛ y ≠ (y ⊛ r) ⊛ x := by
  rintro ⟨x, r, y, hne⟩
  exact hne (circConv_conflates_roles x r y)

/-! ## Part 2 — retrieval geometry and the fan effect

HDM retrieves by cosine: "the memory vector with the highest similarity to the
cue vector, or sum of cue vectors, is selected as the response. Similarity
between vectors is measured by the vector cosine."

Everything below is stated for an abstract real inner-product space with an
orthonormal family of cue vectors. The real model draws cue vectors at random
from a Gaussian with variance `1/n`, making them *orthogonal in expectation*;
`Orthonormal` is the paper's own idealization ("if we assume the vectors are
perfectly orthogonal"), and it is a hypothesis here rather than a pretence. -/

section Retrieval

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The cosine similarity HDM uses as its activation measure. -/
noncomputable def cueCosine (x y : V) : ℝ := inner ℝ x y / (‖x‖ * ‖y‖)

/-- A memory vector: a weighted sum of the cue vectors to which the value is an
    answer. Kelly & Reitter: "The memory vector for a word can be understood as
    the sum of all questions to which that word is the answer." -/
noncomputable def memoryVector {f : ℕ} (v : Fin f → ℝ) (q : Fin f → V) : V :=
  ∑ i, v i • q i

/-- The inner product of a memory vector with one of its cues recovers that
    cue's weight. -/
theorem inner_memoryVector_cue {f : ℕ} {q : Fin f → V} (hq : Orthonormal ℝ q)
    (v : Fin f → ℝ) (k : Fin f) :
    inner ℝ (memoryVector v q) (q k) = v k := by
  simpa [memoryVector] using hq.inner_left_fintype v k

/-- The squared norm of a memory vector is the sum of squared weights. -/
theorem norm_memoryVector_sq {f : ℕ} {q : Fin f → V} (hq : Orthonormal ℝ q)
    (v : Fin f → ℝ) :
    ‖memoryVector v q‖ ^ 2 = ∑ i, (v i) ^ 2 := by
  have h := hq.inner_sum v v Finset.univ
  simp only [starRingEnd_apply, star_trivial] at h
  have h2 : inner ℝ (memoryVector v q) (memoryVector v q) = ∑ i, (v i) ^ 2 := by
    simpa [memoryVector, sq] using h
  rw [← real_inner_self_eq_norm_sq]
  exact h2

/-- The norm of a memory vector. -/
theorem norm_memoryVector {f : ℕ} {q : Fin f → V} (hq : Orthonormal ℝ q)
    (v : Fin f → ℝ) :
    ‖memoryVector v q‖ = Real.sqrt (∑ i, (v i) ^ 2) := by
  rw [← norm_memoryVector_sq hq v, Real.sqrt_sq (norm_nonneg _)]

/-- **The cue-cosine law — Kelly & Reitter equation 11.**

    "for n events with frequencies v₁ to vₙ, the cosine of event i is
    `vᵢ / √(v₁² + … + vᵢ² + … + vₙ²)`."

    Proved, not asserted. The one hypothesis is the paper's own idealization
    (perfect orthogonality).

    NO POSITIVITY HYPOTHESIS IS NEEDED, which is worth a word since the first
    draft of this module carried one and the compiler reported it unused. In the
    degenerate case where every weight vanishes, Lean's total division sends both
    sides to zero and the identity holds — truly, but uninformatively, since the
    *cosine* of the zero vector is not a meaningful similarity. Readers wanting
    the non-degenerate reading should add `0 < ∑ i, (v i) ^ 2` themselves; the
    theorem does not need it and so does not claim it. -/
theorem fan_cosine_law {f : ℕ} {q : Fin f → V} (hq : Orthonormal ℝ q)
    (v : Fin f → ℝ) (k : Fin f) :
    cueCosine (memoryVector v q) (q k) = v k / Real.sqrt (∑ i, (v i) ^ 2) := by
  rw [cueCosine, inner_memoryVector_cue hq, norm_memoryVector hq, hq.1 k]
  simp

/-- **The uniform fan law — `cos = f^(-1/2)`.**

    Kelly & Reitter: "For a fan of f and perfectly orthogonal vectors, the
    cosine is `f^(-1/2)`, i.e., the square root of the probability of the item
    conditional on the cue." With all cues weighted equally the sum of squares
    is `f` and the law collapses to `1/√f`.

    No `0 < f` hypothesis: at `f = 0` the statement is vacuous, because `k : Fin 0`
    is uninhabited. -/
theorem fan_cosine_uniform {f : ℕ} {q : Fin f → V} (hq : Orthonormal ℝ q)
    (k : Fin f) :
    cueCosine (memoryVector (fun _ => (1 : ℝ)) q) (q k)
      = 1 / Real.sqrt (f : ℝ) := by
  have hsum : ∑ _i : Fin f, ((1 : ℝ)) ^ 2 = (f : ℝ) := by simp
  rw [fan_cosine_law hq _ k, hsum]

/-- **The fan effect, derived.** The cue cosine is *strictly* decreasing in the
    fan: a value associated with more cues sits at a strictly wider angle from
    each of them.

    This is the content of Anderson's 1974 finding, obtained from orthogonality
    alone. Anderson & Reder (1999) had to set association strengths by hand to
    reproduce it; here nothing is fitted. -/
theorem fan_cosine_strictAnti {f g : ℕ} (hf : 0 < f) (hfg : f < g) :
    1 / Real.sqrt (g : ℝ) < 1 / Real.sqrt (f : ℝ) := by
  have hfpos : (0 : ℝ) < (f : ℝ) := Nat.cast_pos.mpr hf
  have hlt : (f : ℝ) < (g : ℝ) := Nat.cast_lt.mpr hfg
  have hsf : 0 < Real.sqrt (f : ℝ) := Real.sqrt_pos.mpr hfpos
  have hsg : Real.sqrt (f : ℝ) < Real.sqrt (g : ℝ) :=
    Real.sqrt_lt_sqrt (le_of_lt hfpos) hlt
  exact one_div_lt_one_div_of_lt hsf hsg

end Retrieval

/-! ## Part 3 — a consequence the paper does not draw

Kelly & Reitter give two conversions so HDM and ACT-R's declarative memory can be
compared on the same axis. Composed with the fan law, the exponentials cancel and
a closed form appears. -/

/-- **Equation 8** — cosine to activation. "Accordingly, for Figure 1, we convert
    cosine C to activation A as follows: `A = ln(C² / (1 − C²))`." The log-odds of
    the squared cosine, which the paper reads as the root probability of
    relevance. -/
noncomputable def activationOfCosine (C : ℝ) : ℝ := Real.log (C ^ 2 / (1 - C ^ 2))

/-- **Equation 9** — activation to retrieval time. "Retrieval time RT is an
    exponential function of `Aᵢ`, the cosine or activation of chunk `i`:
    `RT = F e^{−Aᵢ}`", where `F` is the latency factor. -/
noncomputable def retrievalTime (F A : ℝ) : ℝ := F * Real.exp (-A)

/-- The squared uniform fan cosine is `1/f`. -/
theorem fan_cosine_sq {f : ℕ} (hf : 0 < f) :
    (1 / Real.sqrt (f : ℝ)) ^ 2 = 1 / (f : ℝ) := by
  have hfpos : (0 : ℝ) < (f : ℝ) := Nat.cast_pos.mpr hf
  rw [div_pow, one_pow, Real.sq_sqrt (le_of_lt hfpos)]

/-- **Retrieval time is exactly `F · (f − 1)` — LINEAR in the fan.**

    Composing the paper's own equations 8 and 9 with its fan law: with
    `C = f^(-1/2)` one has `C² = 1/f`, hence `C²/(1 − C²) = 1/(f − 1)`, hence
    `A = −ln(f − 1)`, hence `RT = F e^{ln(f−1)} = F(f − 1)`.

    **This is not in the paper**, and it discriminates. ACT-R's fitted law for
    the same task is `T = 0.233 (f_person · f_place)^{1/3} + 0.845` (equation 10,
    Anderson & Reder 1999), a cube root. Two models offered as substitutes for one
    another therefore predict different functional forms for the effect used to
    validate both.

    THE IDEALIZATION IS IN THE HYPOTHESES, deliberately. `1 < f` is needed for
    `f − 1 > 0` (at `f = 1` the cosine is 1, the log-odds diverge, and retrieval
    is instantaneous — the model's own degenerate case). The remaining three
    idealizations are carried by the *use* of the uniform fan cosine: perfect
    orthogonality, equal cue weights, and exact rather than partial matching. The
    paper's fan simulation additionally sets no decay, `F = 0.63`. Whether the
    finite-dimensional partially-matching simulation shows a linear profile is an
    empirical question this theorem does not answer. -/
theorem hdm_retrievalTime_linear_in_fan (F : ℝ) {f : ℕ} (hf : 1 < f) :
    retrievalTime F (activationOfCosine (1 / Real.sqrt (f : ℝ))) = F * ((f : ℝ) - 1) := by
  have hf0 : 0 < f := lt_trans Nat.zero_lt_one hf
  have hfpos : (0 : ℝ) < (f : ℝ) := Nat.cast_pos.mpr hf0
  have hfgt : (1 : ℝ) < (f : ℝ) := by exact_mod_cast hf
  have hsub : (0 : ℝ) < (f : ℝ) - 1 := by linarith
  have hne : (f : ℝ) ≠ 0 := ne_of_gt hfpos
  have hne1 : (f : ℝ) - 1 ≠ 0 := ne_of_gt hsub
  have hC : (1 / Real.sqrt (f : ℝ)) ^ 2 = 1 / (f : ℝ) := fan_cosine_sq hf0
  have hodds : (1 / Real.sqrt (f : ℝ)) ^ 2 / (1 - (1 / Real.sqrt (f : ℝ)) ^ 2)
      = ((f : ℝ) - 1)⁻¹ := by
    rw [hC]; field_simp
  rw [retrievalTime, activationOfCosine, hodds, Real.log_inv, neg_neg,
    Real.exp_log hsub]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (circConv)
#check (fan_cosine_law)
#check (hdm_retrievalTime_linear_in_fan)

/-- Regression: binding is a commutative monoid operation with `kdelta 0` as
    unit, on any nonzero dimension. -/
example (f g h : ZMod 256 → ℝ) :
    f ⊛ g = g ⊛ f ∧ (f ⊛ g) ⊛ h = f ⊛ (g ⊛ h) ∧ (kdelta 0) ⊛ f = f :=
  ⟨circConv_comm f g, circConv_assoc f g h, circConv_delta_left f⟩

/-- Regression: the fan effect at the paper's two reported instances — the
    cosine at fan 3 is strictly below the cosine at fan 2. Reported values 0.58
    and 0.71; the numeric comparison against those is in
    `Validation/CognitiveArchitectureTest.lean`. -/
example : 1 / Real.sqrt (3 : ℝ) < 1 / Real.sqrt (2 : ℝ) :=
  fan_cosine_strictAnti (by norm_num) (by norm_num)

/-- Regression: at the paper's fan-2 and fan-3 cases the linear latency law
    gives `F` and `2F`. HDM's own reported latency factor for the fan task is
    `F = 0.63`. -/
example (F : ℝ) :
    retrievalTime F (activationOfCosine (1 / Real.sqrt ((2 : ℕ) : ℝ))) = F * 1 ∧
    retrievalTime F (activationOfCosine (1 / Real.sqrt ((3 : ℕ) : ℝ))) = F * 2 := by
  refine ⟨?_, ?_⟩
  · rw [hdm_retrievalTime_linear_in_fan F (f := 2) (by norm_num)]; norm_num
  · rw [hdm_retrievalTime_linear_in_fan F (f := 3) (by norm_num)]; norm_num

end PhysProof.Cognition

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Cognition
assert_no_sorry circConv_comm
assert_no_sorry circConv_assoc
assert_no_sorry circConv_delta_left
assert_no_sorry circConv_conflates_roles
assert_no_sorry circConv_no_roleSensitive_pair
assert_pure_kernel circConv_conflates_roles
assert_pure_kernel circConv_no_roleSensitive_pair
assert_no_sorry fan_cosine_law
assert_no_sorry fan_cosine_uniform
assert_no_sorry fan_cosine_strictAnti
assert_no_sorry hdm_retrievalTime_linear_in_fan
assert_pure_kernel circConv_comm
assert_pure_kernel circConv_assoc
assert_pure_kernel fan_cosine_law
assert_pure_kernel fan_cosine_strictAnti
assert_pure_kernel hdm_retrievalTime_linear_in_fan
end PhysProof.Cognition
-- ============================================================
