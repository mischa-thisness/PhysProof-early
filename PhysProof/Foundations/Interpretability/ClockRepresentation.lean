/- @dashboard
id: clock_representation
label: Clock Representation (the clock is an additive character)
phase: 10
difficulty: easy
blocks:
blockedBy: holographic_memory
witness_level: intended
domain: information_theory
desc: The "clock" algorithm that grokked modular-addition networks converge on (Liu et al. 2022; Nanda et al. 2023; Zhong et al. 2023; Tegmark, IPAM 2026 lecture at 2:32–4:37 and 10:49), stated as mathematics and kernel-checked. The embedding a ↦ exp(2πi a/n) is Mathlib's additive character ZMod.toCircle, so (i) clock_hom — addition mod n IS angle addition, and associativity and commutativity come for free from the circle group; (ii) clock_faithful — distinct residues get distinct angles; (iii) clock_readout_identity — the logit cos(w(a+b−c)) expands into exactly the products of embedded sines and cosines that the network's layers were found to compute, and clock_readout_le_one — the readout is at most 1 and equals 1 at the correct answer c = a + b. Then the helix (Kantamneni & Tegmark 2025; Engels et al. 2025; lecture 9:18) — circles_forget_magnitude_general shows every finite torus of clocks with periods T₁…Tₘ has the common kernel ∏Tⱼ, torus_not_injective that the torus map ℕ → ∏ ZMod Tᵢ therefore cannot be injective, and helix_injective that one added linear coordinate restores faithfulness while helix_circle_periodic keeps each circle coordinate computing k mod Tᵢ — this is WHY a language model representing integers uses a helix, not a torus. Finally parallelogram_iff, Liu et al.'s lemma — for a linear embedding a + k·b with b ≠ 0 the parallelogram relation E(i)+E(j) = E(m)+E(n) holds iff i+j = m+n (their RQI = 1 for linear representations).
relevance: Tegmark's lecture argues that networks trained on a symmetric task rediscover the symmetry's own representation theory — the Fourier characters of ℤ/n — and that this is what makes them interpretable. This module proves the representation-theoretic content that argument rests on — the clock is a homomorphism into the circle group, it is injective, its readout is the cosine of a phase difference maximised at the right answer, and a magnitude coordinate is forced the moment one wants to represent unbounded integers faithfully. It proves nothing about which representation a network finds; it fixes what the found representation IS once it is found. The same characters diagonalise the circular convolution of holographic_memory, which is why that node is upstream.
diffRationale: Easy by design — every statement is a direct corollary of Mathlib's AddChar / ZMod.toCircle / CharP infrastructure, the trigonometric addition formulas, or a two-line cancellation in a real vector space. The value is in stating the interpretability claims precisely enough to be kernel-checked, not in proof difficulty. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Liu, Kitouni, Nolte, Michaud, Tegmark, Williams, "Towards Understanding Grokking", NeurIPS 2022 (arXiv:2205.10343); Nanda, Chan, Lieberum, Smith, Steinhardt, "Progress measures for grokking via mechanistic interpretability", ICLR 2023 (arXiv:2301.05217); Zhong, Liu, Tegmark, Andreas, "The Clock and the Pizza", NeurIPS 2023 (arXiv:2306.17844); Kantamneni & Tegmark, "Language Models Use Trigonometry to Do Addition" (arXiv:2502.00873); Engels, Michaud, Liao, Gurnee, Tegmark, "Not All Language Model Features Are One-Dimensionally Linear", ICLR 2025 (arXiv:2405.14860); Tegmark, IPAM 2026 lecture (YouTube nRrt7AczYV4, recorded 2026-09-01) at 2:32–4:37, 9:18, 10:49
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Tegmark, Neural network interpretability — symmetry, geometry and formal verification (IPAM 2026 lecture) | https://www.youtube.com/watch?v=nRrt7AczYV4 | video
  - Liu et al. 2022, Towards Understanding Grokking — An Effective Theory of Representation Learning | https://arxiv.org/abs/2205.10343 | paper
  - Nanda et al. 2023, Progress measures for grokking via mechanistic interpretability | https://arxiv.org/abs/2301.05217 | paper
  - Zhong et al. 2023, The Clock and the Pizza | https://arxiv.org/abs/2306.17844 | paper
  - Kantamneni & Tegmark 2025, Language Models Use Trigonometry to Do Addition | https://arxiv.org/abs/2502.00873 | paper
  - Engels et al. 2025, Not All Language Model Features Are One-Dimensionally Linear | https://arxiv.org/abs/2405.14860 | paper
-/

/- NARRATIVE
Tegmark's IPAM lecture opens with the result his group and Nanda's found
independently in 2022–23: a small network trained to add modulo n, once it
"groks", represents each number a as a point on a circle at angle 2πa/n, adds
by rotating, and reads the answer c off the logit cos(w(a+b−c)) (2:32–4:37).
At 10:49 he draws the moral — the representation the network found is the
group's own, the Fourier characters of ℤ/n, so associativity and commutativity
are not learned facts but structural ones. This module proves the mathematics
that reading rests on. It does not prove that any network finds it.

THE CLOCK IS AN ADDITIVE CHARACTER (`clock_hom`, `clock_zero`, `clock_faithful`).
Mathlib's `ZMod.toCircle : AddChar (ZMod n) Circle` is the map a ↦ exp(2πi a/n).
`clock_hom` is the statement that it converts addition into multiplication of
unit complex numbers, i.e. rotation, so the associativity and commutativity of
addition mod n are inherited from the circle group rather than memorised;
`clock_faithful` says it is injective, so the clock face has n distinct hours;
`clock_zero` that zero sits at angle zero. Nothing here is trained: this is the
representation theory of the cyclic group, and it is the same structure that
diagonalises the circular convolution of `holographic_memory`.

THE READOUT (`clock_readout_identity`, `clock_readout_le_one`). Nanda et al.
and Zhong et al. (their Eq. (1), the "Clock" algorithm) read the logit for a
candidate answer c as cos(w(a+b−c)). The identity expands this into the four
products cos·cos·cos, sin·sin·cos, cos·sin·sin and sin·cos·sin of the embedded
angles — exactly the terms the attention and MLP layers were found to compute —
and `clock_readout_le_one` says the readout never exceeds 1 and equals 1 at
c = a + b. (For w = 2πk/n with gcd(k, n) = 1 that maximum is attained only at
c ≡ a + b mod n; uniqueness is not part of the theorem as stated.)

WHY A HELIX (`circles_forget_magnitude_general`, `circles_forget_magnitude`,
`torus_not_injective`, `helix_injective`, `helix_circle_periodic`). Kantamneni
and Tegmark found that language models represent integers on a helix with
periods T = 2, 5, 10, 100 plus a linear coordinate (lecture 9:18); Engels et al.
found circular features for days of the week and months of the year. Why not
circles alone? Because every finite family of clocks forgets magnitude: the
product ∏Tⱼ is zero on every clock (`circles_forget_magnitude_general`, a
characteristic-p fact that needs no `NeZero`), so the torus map
ℕ → ∏ ZMod Tᵢ identifies 0 with ∏Tⱼ and is not injective (`torus_not_injective`).
Adding the linear coordinate makes the map injective (`helix_injective`) while
each circle coordinate still computes k mod Tᵢ (`helix_circle_periodic`). A
helix is the least structure with both properties.

THE PARALLELOGRAM (`parallelogram_iff`). Liu et al. (arXiv:2205.10343 §3)
define their representation-quality index from the parallelogram relation
E(i)+E(j) = E(m)+E(n) ⟺ i+j = m+n; a linear embedding k ↦ a + k·b with b ≠ 0
satisfies it exactly, which is what "RQI = 1 for linear representations"
means. The proof is a cancellation in a real vector space plus the injectivity
of ℕ → ℝ.

WHAT IS NOT CLAIMED. Nothing here says a network will find the clock, that the
helix is unique, or anything about training dynamics; those are the lecture's
empirical claims, and the description-length argument for why they should hold
is the subject of the companion module `StarvationBound`. This module fixes
what the found representation is, precisely enough that the kernel checks it.
-/

/- PLAIN
Think of adding hours on a wall clock: nine o'clock plus five hours is two
o'clock. You do not need a table of all 144 pairs — you turn the hand nine
steps, then five more, and read where it stopped. Turning is the same whichever
order you do it in, so the clock "knows" that 9 + 5 = 5 + 9 without ever being
told. This file proves the wall clock really is such a machine: each hour is a
distinct position, turning-then-turning equals turning by the sum, and the
score for a proposed answer is highest exactly when the hand lands on the right
hour. It also proves what a clock forgets — it cannot tell two o'clock from
fourteen hours or twenty-six. Any shelf of clocks with different dial sizes
eventually wraps all the way round together, so to count without losing track
you need a rising line beside the dials: a coil spring, where the height says
how far you have counted and the turn says the remainder. Finally, if you lay
the numbers along a straight line at equal spacing, then "i + j = m + n" is
exactly the statement that the four points form a parallelogram.
confidence: 88
breaks: the wall-clock picture suggests a network adopts rotation because it is natural; the theorems say only that rotation computes modular addition and that a shelf of dials cannot count — nothing here shows a trained network will discover either, and the readout theorem does not say the right hour is the ONLY one scoring highest.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="28" stroke="var(--text2)"/>
  <line x1="40" y1="12" x2="40" y2="17" stroke="var(--text3)"/>
  <line x1="68" y1="40" x2="63" y2="40" stroke="var(--text3)"/>
  <line x1="40" y1="68" x2="40" y2="63" stroke="var(--text3)"/>
  <line x1="12" y1="40" x2="17" y2="40" stroke="var(--text3)"/>
  <line x1="40" y1="40" x2="40" y2="18" stroke="var(--text3)" stroke-dasharray="2 2"/>
  <line x1="40" y1="40" x2="58" y2="26" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="40" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <path d="M40 22 A18 18 0 0 1 54.2 29" stroke="var(--amber)" stroke-width="1.8"/>
  <path d="M53.7 24.3 L54.2 29 L49.8 27.4" stroke="var(--amber)" stroke-width="1.8"/>
  <circle cx="58" cy="26" r="2.4" stroke="var(--red)"/>
  <text x="36" y="77" font-size="7" fill="var(--text3)" stroke="none">+b</text>
</svg>
-/

/- REFERENCES
PAPER: Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture, YouTube nRrt7AczYV4 (2026)
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "Recorded 2026-09-01. The clock at 2:32–4:37 and the 'for free' moral at 10:49; the helix at 9:18."

PAPER: Liu, Kitouni, Nolte, Michaud, Tegmark, Williams, "Towards Understanding Grokking: An Effective Theory of Representation Learning", NeurIPS 2022 (2022)
  url: https://arxiv.org/abs/2205.10343
  doi: 10.48550/arXiv.2205.10343
  "§3: the parallelogram relation and the representation quality index; linear representations have RQI = 1 — `parallelogram_iff`."

PAPER: Nanda, Chan, Lieberum, Smith, Steinhardt, "Progress measures for grokking via mechanistic interpretability", ICLR 2023 (2023)
  url: https://arxiv.org/abs/2301.05217
  doi: 10.48550/arXiv.2301.05217
  "The reverse-engineered modular-addition algorithm: Fourier embedding, trigonometric identities in the MLP, logit cos(w(a+b−c)) — `clock_readout_identity`."

PAPER: Zhong, Liu, Tegmark, Andreas, "The Clock and the Pizza: Two Stories in Mechanistic Explanation of Neural Networks", NeurIPS 2023 (2023)
  url: https://arxiv.org/abs/2306.17844
  doi: 10.48550/arXiv.2306.17844
  "Names the Clock algorithm (Eq. (1)) and exhibits an alternative, the Pizza, for the same task; this module formalizes the Clock only."

PAPER: Kantamneni, Tegmark, "Language Models Use Trigonometry to Do Addition", arXiv:2502.00873 (2025)
  url: https://arxiv.org/abs/2502.00873
  doi: 10.48550/arXiv.2502.00873
  "Integers are represented on a helix with periods T = 2, 5, 10, 100 plus a linear coordinate — `helix`, `helix_injective`, `circles_forget_magnitude_general`."

PAPER: Engels, Michaud, Liao, Gurnee, Tegmark, "Not All Language Model Features Are One-Dimensionally Linear", ICLR 2025 (2025)
  url: https://arxiv.org/abs/2405.14860
  doi: 10.48550/arXiv.2405.14860
  "Circular, genuinely multi-dimensional features for days of the week and months of the year — the clock outside the toy task."
-/

import Mathlib.Analysis.SpecialFunctions.Complex.CircleAddChar
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.Interpretability.ClockRepresentation
One-line answer: the "clock" that grokked modular-addition networks converge on
is Mathlib's additive character `ZMod.toCircle`, its readout is a cosine of a
phase difference maximised at the right answer, a finite torus of clocks
cannot represent magnitude but a helix can, and Liu et al.'s parallelogram
relation holds exactly for linear embeddings.
## Main definitions  `helix`, `linearEmbedding`
## Main results      `clock_hom` — addition mod n is rotation;
`clock_faithful` — distinct residues, distinct angles;
`clock_readout_identity`, `clock_readout_le_one` — the logit cos(w(a+b−c)) and its maximum;
`circles_forget_magnitude_general`, `torus_not_injective` — every finite torus of clocks has a common kernel;
`helix_injective`, `helix_circle_periodic` — one linear coordinate restores faithfulness;
`parallelogram_iff` — E(i)+E(j) = E(m)+E(n) ⟺ i+j = m+n for a linear embedding.
## Why this matters  Tegmark's IPAM 2026 lecture (2:32–4:37, 9:18, 10:49) reads
these as the reason grokked networks are interpretable: they rediscover the
representation theory of the task's symmetry group. The theorems fix what that
representation is; the companion `StarvationBound` counts why it is found.
## Where it breaks   Nothing about training dynamics or which representation a
network selects is claimed; the readout maximum is shown attained at c = a + b,
not uniquely; the helix is shown injective, not minimal in any metric sense.
Provenance: s902, directed paper track "The Extractable Fraction, Compiled". -/

namespace PhysProof.Interpretability

/-! ## The clock: `ZMod.toCircle` as the learned representation -/

/-- **The clock is an additive character.** Mathlib's `ZMod.toCircle` sends a
    residue `a : ZMod n` to the unit complex number `exp(2πi a/n)`; this theorem
    says addition of residues becomes multiplication of unit complex numbers,
    i.e. composition of rotations. This is the algebraic content of the "clock"
    algorithm of Nanda et al. (arXiv:2301.05217) and Zhong et al.
    (arXiv:2306.17844), and of Tegmark's remark at 10:49 of the IPAM 2026 lecture
    that once the representation is the group's own, associativity and
    commutativity of the learned operation come "for free" — they are
    properties of the circle group, not facts to be memorised. -/
theorem clock_hom (n : ℕ) [NeZero n] (a b : ZMod n) :
    ZMod.toCircle (a + b) = ZMod.toCircle a * ZMod.toCircle b :=
  AddChar.map_add_eq_mul _ a b

/-- **Distinct residues, distinct angles.** The clock face has `n` distinct
    hours: the character `a ↦ exp(2πi a/n)` is injective, so nothing is lost
    by representing residues as angles (Nanda et al. 2023, the Fourier
    embedding; lecture 2:32–4:37). -/
theorem clock_faithful (n : ℕ) [NeZero n] :
    Function.Injective (ZMod.toCircle : ZMod n → Circle) :=
  ZMod.injective_toCircle

/-- **Zero sits at angle zero.** The identity residue is represented by the
    identity rotation — the normalisation every additive character satisfies. -/
theorem clock_zero (n : ℕ) [NeZero n] : ZMod.toCircle (0 : ZMod n) = 1 :=
  AddChar.map_zero_eq_one _

/-! ## The readout: the logit is a cosine of a phase difference -/

/-- **The clock readout identity** (Nanda et al. 2023; Zhong et al. 2023,
    Eq. (1)). The network's logit for candidate answer `c` on input `(a, b)` at
    frequency `w` is `cos(w(a + b − c))`, and this identity expands it into the
    four products of the embedded sines and cosines — `cos·cos·cos`,
    `sin·sin·cos`, `cos·sin·sin`, `sin·cos·sin` — that the attention and MLP
    layers were found to compute. Proved from `Real.cos_sub`, `Real.cos_add`,
    `Real.sin_add` and `ring`. -/
theorem clock_readout_identity (w a b c : ℝ) :
    Real.cos (w * (a + b - c)) =
      (Real.cos (w * a) * Real.cos (w * b) - Real.sin (w * a) * Real.sin (w * b)) * Real.cos (w * c)
      + (Real.cos (w * a) * Real.sin (w * b) + Real.sin (w * a) * Real.cos (w * b)) * Real.sin (w * c) := by
  have h : w * (a + b - c) = (w * a + w * b) - w * c := by ring
  rw [h, Real.cos_sub, Real.cos_add, Real.sin_add]
  ring

/-- **The readout is maximised at the correct answer.** For every candidate `c`
    the logit `cos(w(a + b − c))` is at most `1`, and at `c = a + b` it equals
    `1`. This is why the clock's argmax is the sum (Nanda et al. 2023, Zhong et
    al. 2023). The theorem shows the maximum is *attained* at the right answer;
    it does not claim uniqueness — for `w = 2πk/n` with `gcd(k, n) = 1` the
    maximum is attained exactly at `c ≡ a + b (mod n)`, which is not proved
    here. -/
theorem clock_readout_le_one (w a b : ℝ) :
    (∀ c : ℝ, Real.cos (w * (a + b - c)) ≤ 1) ∧ Real.cos (w * (a + b - (a + b))) = 1 :=
  ⟨fun _ => Real.cos_le_one _, by simp⟩

/-! ## Why a helix: a finite torus of clocks forgets magnitude -/

/-- **Every finite torus of clocks has a common kernel.** For any family of
    periods `T : Fin m → ℕ`, the product `∏ⱼ Tⱼ` is zero on every clock
    `ZMod (T i)`. No `NeZero` hypothesis is needed: `ZMod (T i)` has
    characteristic `T i` even when `T i = 0`. This is the obstruction behind
    the helix of Kantamneni & Tegmark (arXiv:2502.00873, periods
    `T = 2, 5, 10, 100`; lecture 9:18) — circles alone, however many, cannot
    carry the magnitude of an unbounded integer. -/
theorem circles_forget_magnitude_general {m : ℕ} (T : Fin m → ℕ) (i : Fin m) :
    ((∏ j, T j : ℕ) : ZMod (T i)) = 0 :=
  (CharP.cast_eq_zero_iff (ZMod (T i)) (T i) _).mpr
    (Finset.dvd_prod_of_mem T (Finset.mem_univ i))

/-- **Two-period corollary.** Two clocks with periods `a` and `b` both read
    zero at `a·b`: the pair `(k mod a, k mod b)` repeats with period dividing
    `a·b`, so two circles cannot count past their common multiple. -/
theorem circles_forget_magnitude (a b : ℕ) :
    ((a * b : ℕ) : ZMod a) = 0 ∧ ((a * b : ℕ) : ZMod b) = 0 :=
  ⟨(ZMod.natCast_eq_zero_iff _ _).mpr (dvd_mul_right a b),
   (ZMod.natCast_eq_zero_iff _ _).mpr (dvd_mul_left b a)⟩

/-- **The torus map is not injective.** Sending `k : ℕ` to its residues
    `(k mod Tᵢ)ᵢ` on a finite torus of clocks with positive periods identifies
    `0` with `∏ⱼ Tⱼ`, so no finite family of circles represents the integers
    faithfully. This is the sharp form of "circles forget magnitude". -/
theorem torus_not_injective {m : ℕ} (T : Fin m → ℕ) (hT : ∀ i, 0 < T i) :
    ¬ Function.Injective (fun k : ℕ => fun i : Fin m => ((k : ℕ) : ZMod (T i))) := by
  intro h
  have h0 := @h (∏ j, T j) 0 (by
    funext i
    simp [circles_forget_magnitude_general T i])
  exact (Finset.prod_pos (fun i _ => hT i)).ne' h0

/-- **The helix.** The representation of Kantamneni & Tegmark
    (arXiv:2502.00873): an integer `k` is sent to its magnitude `(k : ℝ)`
    together with one point on the unit circle per period `T i`, at angle
    `2πk / T i`. With `T = ![2, 5, 10, 100]` this is the helix the lecture
    shows at 9:18. -/
noncomputable def helix {m : ℕ} (T : Fin m → ℕ) (k : ℕ) : ℝ × (Fin m → ℝ × ℝ) :=
  ((k : ℝ), fun i => (Real.cos (2 * Real.pi * k / T i), Real.sin (2 * Real.pi * k / T i)))

/-- **The helix is faithful.** Unlike the torus (`torus_not_injective`), the
    helix is injective, for any periods whatsoever — the linear coordinate
    alone separates distinct integers, via the injectivity of `ℕ → ℝ`. This is
    why a magnitude coordinate is forced once integers must be represented
    without collision. -/
theorem helix_injective {m : ℕ} (T : Fin m → ℕ) : Function.Injective (helix T) := by
  intro k₁ k₂ h
  have h1 : ((k₁ : ℕ) : ℝ) = (k₂ : ℕ) := congrArg Prod.fst h
  exact Nat.cast_injective h1

/-- **Each circle coordinate of the helix is a clock.** Advancing `k` by the
    period `T i` returns the `i`-th circle coordinate to the same point, so that
    coordinate computes `k mod T i` — the helix keeps every clock's arithmetic
    while the linear coordinate keeps the magnitude. -/
theorem helix_circle_periodic {m : ℕ} (T : Fin m → ℕ) (i : Fin m) (hT : T i ≠ 0) (k : ℕ) :
    (helix T (k + T i)).2 i = (helix T k).2 i := by
  have hT' : (T i : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr hT
  have key : 2 * Real.pi * ((k + T i : ℕ) : ℝ) / T i = 2 * Real.pi * k / T i + 2 * Real.pi := by
    push_cast
    field_simp
  simp only [helix, key, Real.cos_add_two_pi, Real.sin_add_two_pi]

/-! ## Liu et al.'s parallelogram lemma: RQI = 1 for linear representations -/

/-- **A linear embedding** of the integers into a real vector space:
    `k ↦ a + k • b`, the "linear representation" of Liu et al.
    (arXiv:2205.10343 §3), with `a` the offset and `b` the step. -/
def linearEmbedding {E : Type*} [AddCommGroup E] [Module ℝ E] (a b : E) (k : ℕ) : E :=
  a + (k : ℝ) • b

/-- **The parallelogram lemma** (Liu et al. 2022, §3). For a linear embedding
    with nonzero step, the parallelogram relation `E(i) + E(j) = E(m) + E(n)`
    holds if and only if `i + j = m + n`. Liu et al.'s representation-quality
    index counts the fraction of parallelograms a learned embedding satisfies;
    this theorem is the statement that a linear representation scores exactly
    `RQI = 1` — every arithmetic parallelogram, and only those. Proved by
    cancelling `a + a`, using `smul_left_injective` for `b ≠ 0`, and the
    injectivity of `ℕ → ℝ`. -/
theorem parallelogram_iff {E : Type*} [AddCommGroup E] [Module ℝ E] (a b : E) (hb : b ≠ 0)
    (i j m n : ℕ) :
    linearEmbedding a b i + linearEmbedding a b j = linearEmbedding a b m + linearEmbedding a b n
      ↔ i + j = m + n := by
  constructor
  · intro h
    simp only [linearEmbedding] at h
    have h2 : (a + a) + ((i : ℝ) • b + (j : ℝ) • b) = (a + a) + ((m : ℝ) • b + (n : ℝ) • b) := by
      calc (a + a) + ((i : ℝ) • b + (j : ℝ) • b) = a + (i : ℝ) • b + (a + (j : ℝ) • b) := by abel
        _ = a + (m : ℝ) • b + (a + (n : ℝ) • b) := h
        _ = (a + a) + ((m : ℝ) • b + (n : ℝ) • b) := by abel
    have h3 := add_left_cancel h2
    rw [← add_smul, ← add_smul] at h3
    have h4 : ((i + j : ℕ) : ℝ) • b = ((m + n : ℕ) : ℝ) • b := by push_cast; exact h3
    exact Nat.cast_injective (smul_left_injective ℝ hb h4)
  · intro h
    simp only [linearEmbedding]
    have h1 : ((i : ℝ) + j) • b = ((m : ℝ) + n) • b := by
      rw [← Nat.cast_add, ← Nat.cast_add, h]
    rw [add_smul, add_smul] at h1
    calc a + (i : ℝ) • b + (a + (j : ℝ) • b) = (a + a) + ((i : ℝ) • b + (j : ℝ) • b) := by abel
      _ = (a + a) + ((m : ℝ) • b + (n : ℝ) • b) := by rw [h1]
      _ = a + (m : ℝ) • b + (a + (n : ℝ) • b) := by abel

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (clock_hom)
#check (clock_faithful)
#check (clock_readout_identity)
#check (circles_forget_magnitude_general)
#check (helix_injective)
#check (parallelogram_iff)

/-- Concrete instance: on the 5-hour clock, `2 + 3` is the rotation by `2`
    followed by the rotation by `3`. -/
example : ZMod.toCircle ((2 : ZMod 5) + 3) = ZMod.toCircle (2 : ZMod 5) * ZMod.toCircle (3 : ZMod 5) :=
  clock_hom 5 2 3

/-- Concrete instance: the 5-hour clock reads `0` at `10`; the two-clock torus
    `(mod 2, mod 5)` reads `(0, 0)` at `10 = 2 · 5`. -/
example : ((10 : ℕ) : ZMod 5) = 0 := by decide
example : ((10 : ℕ) : ZMod 2) = 0 := by decide
example : ((2 * 5 : ℕ) : ZMod 2) = 0 ∧ ((2 * 5 : ℕ) : ZMod 5) = 0 := circles_forget_magnitude 2 5

/-- Concrete instance: Kantamneni & Tegmark's periods `2, 5, 10, 100` — the
    torus of those four clocks cannot separate `0` from `10000`, but the helix
    over the same periods is injective. -/
example : ¬ Function.Injective
    (fun k : ℕ => fun i : Fin 4 => ((k : ℕ) : ZMod (![2, 5, 10, 100] i))) :=
  torus_not_injective ![2, 5, 10, 100] (by decide)
example : Function.Injective (helix ![2, 5, 10, 100]) := helix_injective _

/-- Concrete instance: the readout at the correct answer is `1`. -/
example : Real.cos (1 * (2 + 3 - (2 + 3))) = 1 := (clock_readout_le_one 1 2 3).2

/-- Concrete instance of the parallelogram lemma on the real line with unit
    step: `2 + 3 = 1 + 4` gives a parallelogram, `2 + 3 = 1 + 5` does not. -/
example : linearEmbedding (0 : ℝ) 1 2 + linearEmbedding (0 : ℝ) 1 3
    = linearEmbedding (0 : ℝ) 1 1 + linearEmbedding (0 : ℝ) 1 4 :=
  (parallelogram_iff (0 : ℝ) 1 one_ne_zero 2 3 1 4).mpr rfl
example : ¬ (linearEmbedding (0 : ℝ) 1 2 + linearEmbedding (0 : ℝ) 1 3
    = linearEmbedding (0 : ℝ) 1 1 + linearEmbedding (0 : ℝ) 1 5) := fun h => by
  have := (parallelogram_iff (0 : ℝ) 1 one_ne_zero 2 3 1 5).mp h
  omega

end PhysProof.Interpretability

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Interpretability
assert_no_sorry clock_hom
assert_no_sorry clock_faithful
assert_no_sorry clock_zero
assert_no_sorry clock_readout_identity
assert_no_sorry clock_readout_le_one
assert_no_sorry circles_forget_magnitude_general
assert_no_sorry circles_forget_magnitude
assert_no_sorry torus_not_injective
assert_no_sorry helix_injective
assert_no_sorry helix_circle_periodic
assert_no_sorry parallelogram_iff
assert_pure_kernel clock_hom
assert_pure_kernel clock_faithful
assert_pure_kernel clock_zero
assert_pure_kernel clock_readout_identity
assert_pure_kernel clock_readout_le_one
assert_pure_kernel circles_forget_magnitude_general
assert_pure_kernel circles_forget_magnitude
assert_pure_kernel torus_not_injective
assert_pure_kernel helix_injective
assert_pure_kernel helix_circle_periodic
assert_pure_kernel parallelogram_iff
end PhysProof.Interpretability
-- ============================================================
