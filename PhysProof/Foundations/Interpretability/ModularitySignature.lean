/- @dashboard
id: modularity_signature
label: Modularity Signature (the smoking gun is a chain rule)
phase: 10
difficulty: easy
blocks:
blockedBy:
witness_level: intended
domain: information_theory
desc: The gradient tests AI Feynman 2.0 uses to detect graph modularity in a fitted function, proved as real calculus. Additive symmetry f(x,y) = F(x+y) is characterized exactly for differentiable f on ℝ² — the directional derivative along (1,−1) vanishes everywhere IF AND ONLY IF f factors through x+y with a differentiable F (`separable_iff`; the two directions are `separable_necessary` and `separable_sufficient`, the witness being F(s) = f(s,0)). Difference symmetry f = F(x−y) gives the mirror test along (1,1). Compositionality f = g(h(x)) gives Eq. (1) of the paper, ∇f = g′(h)·∇h, as an identity of Fréchet derivatives on any real normed space (`compositional_gradient_parallel`, `compositional_fderiv_eq_smul`), and the generalized-symmetry test ∇_{x′} f ∥ ∇h is its corollary. Multiplicative symmetry f = F(xy) gives x·∂₁f = y·∂₂f, with the converse on the open positive quadrant by integrating along the product-preserving curve (x·eᵗ, y·e⁻ᵗ).
relevance: Tegmark's IPAM 2026 lecture (29:07–36:32) presents graph modularity as the mechanism that lets AI Feynman turn a neural-network fit into a formula — the fit is probed for gradient signatures, and each signature licenses a decomposition that shrinks the search. This module proves the signatures are sound (a decomposition forces its signature) and, for the additive and multiplicative cases, complete (the signature forces the decomposition). The smoking gun is nothing more exotic than the chain rule plus the mean-value theorem, which is exactly why the tests can be trusted and exactly what any claim of extracted structure rests on.
diffRationale: Fréchet-derivative bookkeeping on ℝ × ℝ (fst/snd composition, comp_hasDerivAt_of_eq for the integration curve, is_const_of_deriv_eq_zero for the integration step); the multiplicative converse needs exp derivatives and exp_log on the positive quadrant. Zero sorrys, zero axioms.
ref: Udrescu, Tan, Feng, Neto, Wu & Tegmark, "AI Feynman 2.0: Pareto-optimal symbolic regression exploiting graph modularity", NeurIPS 2020, arXiv:2006.10782, Table 1 and Eqs. (1)–(2); Udrescu & Tegmark, "AI Feynman", Science Advances 6, eaay2631 (2020), arXiv:1905.11481; Tegmark, IPAM lecture 2026-09-01 (YouTube nRrt7AczYV4), 29:07–36:32
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Udrescu et al., AI Feynman 2.0 (NeurIPS 2020, arXiv:2006.10782) | https://arxiv.org/abs/2006.10782 | paper
  - Udrescu & Tegmark, AI Feynman (Science Advances 2020) | https://doi.org/10.1126/sciadv.aay2631 | paper
  - Tegmark, Neural network interpretability (IPAM 2026 lecture) | https://www.youtube.com/watch?v=nRrt7AczYV4 | paper
-/

/- NARRATIVE
Tegmark's IPAM lecture (29:07–36:32) presents AI Feynman as the existence proof
that the structure a neural network has absorbed can be *extracted* rather than
merely admired: fit a network to the data, then interrogate the fit for
modularity — does the function depend on two inputs only through their sum?
only through their product? only through some inner function h? — and every yes
shrinks the search for a formula. The interrogation is done with gradients.
This module proves that the gradient signatures in Table 1 of AI Feynman 2.0 are
what the paper says they are.

SOUNDNESS. If f(x,y) = F(x+y) with F differentiable, the derivative of f along
(1,−1) vanishes identically (`separable_necessary`); if f = F(x−y), the
derivative along (1,1) vanishes (`difference_symmetry_necessary`); if f = F(xy),
then x·∂₁f = y·∂₂f (`multiplicative_separable_necessary`). Each is one
application of the chain rule to the composite of F with a linear or bilinear
map of ℝ².

COMPLETENESS. The converse is the content. If f is differentiable on ℝ² and its
(1,−1)-derivative vanishes everywhere, then f(x,y) = f(x+y, 0) for all x, y
(`separable_slice`), so f factors through the sum with the explicit
differentiable witness F(s) = f(s,0) (`separable_sufficient`, `separable_iff`).
The proof integrates along the line t ↦ (x+y−t, t) from t = 0 to t = y: the
composite has zero derivative, so it is constant (`is_const_of_deriv_eq_zero`,
Mathlib's mean-value-theorem corollary). The multiplicative converse holds on the
open positive quadrant by the same integration along the product-preserving
curve t ↦ (x·eᵗ, y·e⁻ᵗ), from t = 0 to t = log y
(`multiplicative_separable_sufficient`).

COMPOSITIONALITY. Eq. (1) of the paper, ∇f = g′(h)·∇h, is
`compositional_gradient_parallel` — stated for h on an arbitrary real normed
space, so it covers every input dimension at once — and its packaged form
`compositional_fderiv_eq_smul` says the Fréchet derivative of g∘h IS a scalar
multiple of that of h: the gradients are parallel, which is what AI Feynman's
normalized-gradient test looks for. Generalized symmetry, f = g(h(x′), x″), is
the corollary with the block x″ frozen (`generalized_symmetry_gradient_parallel`).

Honest scope. These are theorems about differentiable functions, not about
neural networks or symbolic-regression runs. They say the *tests* are
trustworthy: a decomposition forces its signature, and — exactly in the additive
case, on the positive quadrant in the multiplicative case — a signature forces
its decomposition. They do not say that a fitted network is differentiable in
the relevant sense, that finite-sample gradient estimates are exact, or that any
particular AI Feynman run recovered the right formula. The lecture's claim that
a network's structure was extracted rests on runs; what this module establishes
is that the extraction step's mathematics is the chain rule and the mean-value
theorem, no more and no less — which is why it can be trusted, and also why it
can only see modularity of these specific shapes.
-/

/- PLAIN
Think of a landscape whose height depends on two map coordinates. If the height
really depends only on east-plus-north — a ridge running diagonally across the
map — then any step that trades one unit of east for one unit of north leaves
you at exactly the same height. That flatness along the diagonal is the smoking
gun. This file proves the gun smokes exactly when the ridge is there: flat along
every such diagonal step **if and only if** the height is a function of
east-plus-north alone, and the same for products on the positive quarter of the
map. It also proves the general version: if the height is any function of some
hidden quantity h, then the steepest-ascent arrow of the height always points
along the steepest-ascent arrow of h — the two arrows are parallel — which is
how AI Feynman reads a hidden quantity off a trained network without being told
what it is.
confidence: 88
breaks: the landscape makes "flat along the diagonal" sound like something you check at one spot; the completeness direction needs it at every point of the plane, and the product version needs the open positive quadrant (the curves along which xy is constant are hyperbolas, and the theorem does not cross the axes). A trained network is also only approximately a smooth landscape, and nothing here is about the approximation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="42" x2="42" y2="8" stroke="var(--text3)"/>
  <line x1="8" y1="58" x2="58" y2="8" stroke="var(--text3)"/>
  <line x1="22" y1="72" x2="72" y2="22" stroke="var(--text3)"/>
  <line x1="28" y1="28" x2="46" y2="46" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M46 46 l-7 -2 M46 46 l-2 -7" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="22" x2="66" y2="48" stroke="var(--amber)" stroke-width="2.2"/>
  <path d="M66 48 l-8 -2.5 M66 48 l-2.5 -8" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="28" cy="28" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <circle cx="40" cy="22" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <text x="10" y="76" font-size="7" fill="var(--text3)" stroke="none">∇f ∥ ∇h</text>
</svg>
-/

/- REFERENCES
PAPER: Udrescu, Tan, Feng, Neto, Wu & Tegmark, "AI Feynman 2.0: Pareto-optimal symbolic regression exploiting graph modularity", NeurIPS 2020
  url: https://arxiv.org/abs/2006.10782
  doi: 10.48550/arXiv.2006.10782
  "Table 1 lists the graph-modularity signatures: compositionality f = g(h(x)) with ∇f ∥ ∇h; generalized symmetry f = g(h(x′), x″) with ∇_{x′} f ∥ ∇h; simple symmetry f = g(x₁ ⊙ x₂, …) for ⊙ ∈ {+, −, ×, /}. Eq. (1) is the chain-rule identity ∇f = g′(h)∇h behind the normalized-gradient test; Eq. (2) is its generalized-symmetry form. This module proves the signatures as theorems and, for + and ×, their converses."

PAPER: Udrescu & Tegmark, "AI Feynman: A physics-inspired method for symbolic regression", Science Advances 6, eaay2631 (2020)
  url: https://arxiv.org/abs/1905.11481
  doi: 10.1126/sciadv.aay2631
  "The first AI Feynman: a neural network is fit to the data and then probed for symmetry and separability — additive and multiplicative — by numerically testing the corresponding gradient identities on the fit. The additive test is ∂₁f = ∂₂f; the multiplicative test is x∂₁f = y∂₂f."

PAPER: Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture, recorded 2026-09-01
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "AI Feynman 2.0 is presented at 29:07–36:32 as the extraction step: the network's structure is read off through modularity tests on its gradients. The convex-corner reading of the Pareto frontier at 35:00 is the subject of the sibling module `ParetoMDL`."
-/

import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Prod
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.FDeriv.Prod
import Mathlib.Analysis.Calculus.FDeriv.Mul
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Interpretability.ModularitySignature

The gradient signatures of graph modularity — AI Feynman 2.0, Table 1 — as
theorems of real calculus. Companion paper: *The Extractable Fraction, Compiled*
(`Papers/extractable-fraction/`), reading Tegmark's IPAM 2026 lecture.

## Main results

| Theorem | Reading |
|---|---|
| `separable_necessary` | f = F(x+y) ⇒ the derivative along (1,−1) vanishes, i.e. ∂₁f = ∂₂f |
| `separable_slice` | ∂₁f = ∂₂f everywhere ⇒ f(x,y) = f(x+y, 0) |
| `separable_sufficient` | …so f = F(x+y) with F(s) = f(s,0) |
| `separable_iff` | the additive test is sound AND complete for differentiable f on ℝ² |
| `difference_symmetry_necessary` | f = F(x−y) ⇒ the derivative along (1,1) vanishes |
| `compositional_gradient_parallel` | f = g∘h ⇒ Df(p)v = g′(h p)·Dh(p)v — Eq. (1) |
| `compositional_fderiv_eq_smul` | …so Df(p) = g′(h p) • Dh(p): the gradients are parallel |
| `generalized_symmetry_gradient_parallel` | f = g(h(x′), x″) ⇒ ∇_{x′} f ∥ ∇h — Eq. (2) |
| `multiplicative_separable_necessary` | f = F(xy) ⇒ x·∂₁f = y·∂₂f |
| `multiplicative_separable_sufficient` | x·∂₁f = y·∂₂f everywhere ⇒ f = F(xy) on the open positive quadrant |

## What is and is not claimed

Everything below is a statement about differentiable functions. Nothing below is
a statement about a neural network, a finite sample, a numerical gradient, or the
correctness of any symbolic-regression run. The module proves that the *tests*
AI Feynman applies are mathematically sound, and that two of them are complete;
whether a given run applied them to a function that satisfies the hypotheses is a
question the lecture answers empirically and this module leaves alone.
-/

namespace PhysProof.Interpretability

/-! ## Additive symmetry: f(x, y) = F(x + y) -/

/-- **Additive symmetry is necessary for the (1,−1) test.** If `f(x, y) = F(x + y)`
    with `F` differentiable, the directional derivative of `f` along `(1, −1)`
    vanishes at every point — equivalently `∂₁f = ∂₂f`, the "simple symmetry"
    test for `⊙ = +` in Table 1 of AI Feynman 2.0 (arXiv:2006.10782) and the
    additive-symmetry test of the original AI Feynman (Sci. Adv. 2020, §"Symmetry").
    One chain rule: `D(F ∘ (x+y)) = F′(x+y) · (fst + snd)`, and `(fst + snd)(1, −1) = 0`. -/
theorem separable_necessary (F : ℝ → ℝ) (hF : Differentiable ℝ F) (p : ℝ × ℝ) :
    fderiv ℝ (fun q : ℝ × ℝ => F (q.1 + q.2)) p (1, -1) = 0 := by
  have hsum : HasFDerivAt (fun q : ℝ × ℝ => q.1 + q.2)
      (ContinuousLinearMap.fst ℝ ℝ ℝ + ContinuousLinearMap.snd ℝ ℝ ℝ) p :=
    hasFDerivAt_fst.add hasFDerivAt_snd
  have hcomp : HasFDerivAt (fun q : ℝ × ℝ => F (q.1 + q.2))
      ((fderiv ℝ F (p.1 + p.2)).comp
        (ContinuousLinearMap.fst ℝ ℝ ℝ + ContinuousLinearMap.snd ℝ ℝ ℝ)) p :=
    (hF (p.1 + p.2)).hasFDerivAt.comp p hsum
  rw [hcomp.fderiv]
  simp

/-- **The integration step behind sufficiency.** If the `(1, −1)`-directional
    derivative of a differentiable `f : ℝ × ℝ → ℝ` vanishes everywhere, then `f` is
    constant along every line of constant `x + y`: `f(x, y) = f(x + y, 0)`.
    Proof: the curve `t ↦ (x + y − t, t)` has velocity `(−1, 1)`, so `f` composed
    with it has derivative `Df · (−1, 1) = −Df · (1, −1) = 0` and is constant by
    `is_const_of_deriv_eq_zero` (the mean-value theorem); evaluate at `t = y` and
    `t = 0`. -/
theorem separable_slice (f : ℝ × ℝ → ℝ) (hf : Differentiable ℝ f)
    (h : ∀ p, fderiv ℝ f p (1, -1) = 0) (x y : ℝ) : f (x, y) = f (x + y, 0) := by
  have hg : ∀ t : ℝ, HasDerivAt (fun t : ℝ => f (x + y - t, t)) 0 t := by
    intro t
    have h1 : HasDerivAt (fun t : ℝ => (x + y - t, t)) ((-1 : ℝ), (1 : ℝ)) t :=
      ((hasDerivAt_id' (x := t)).const_sub (x + y)).prodMk (hasDerivAt_id' (x := t))
    -- `comp_hasDerivAt` would unify the curve as `Prod.mk (x + y - t)`; the `_of_eq` form
    -- takes the curve from `h1` and discharges the point equation by `rfl`.
    have h2 := (hf (x + y - t, t)).hasFDerivAt.comp_hasDerivAt_of_eq t h1 rfl
    have h3 : fderiv ℝ f (x + y - t, t) ((-1 : ℝ), (1 : ℝ)) = 0 := by
      have hneg : ((-1 : ℝ), (1 : ℝ)) = -((1 : ℝ), (-1 : ℝ)) := by simp
      rw [hneg, map_neg, h, neg_zero]
    exact h2.congr_deriv h3
  have hconst := is_const_of_deriv_eq_zero (fun t => (hg t).differentiableAt)
    (fun t => (hg t).deriv) y 0
  simpa using hconst

/-- **Additive symmetry is sufficient: the (1,−1) test is complete.** If the
    `(1, −1)`-directional derivative of a differentiable `f : ℝ × ℝ → ℝ` vanishes
    everywhere, then `f` factors through the sum: `f(x, y) = F(x + y)` with the
    explicit witness `F(s) = f(s, 0)`. This is the converse AI Feynman relies on
    when it replaces a two-variable fit by a one-variable one after the test
    passes (arXiv:1905.11481, §"Symmetry"; arXiv:2006.10782, Table 1). -/
theorem separable_sufficient (f : ℝ × ℝ → ℝ) (hf : Differentiable ℝ f)
    (h : ∀ p, fderiv ℝ f p (1, -1) = 0) :
    ∃ F : ℝ → ℝ, ∀ x y, f (x, y) = F (x + y) :=
  ⟨fun s => f (s, 0), fun x y => separable_slice f hf h x y⟩

/-- **The additive test is sound and complete.** For differentiable `f` on `ℝ²`, the
    `(1, −1)`-directional derivative vanishes everywhere if and only if `f` is a
    differentiable function of `x + y`. The witness in the forward direction is
    `F(s) = f(s, 0)`, differentiable as the composite of `f` with `s ↦ (s, 0)`; the
    backward direction is `separable_necessary` after rewriting `f` as the composite. -/
theorem separable_iff (f : ℝ × ℝ → ℝ) (hf : Differentiable ℝ f) :
    (∀ p, fderiv ℝ f p (1, -1) = 0) ↔
      ∃ F : ℝ → ℝ, Differentiable ℝ F ∧ ∀ x y, f (x, y) = F (x + y) := by
  constructor
  · intro h
    exact ⟨fun s => f (s, 0), hf.comp (differentiable_id.prodMk (differentiable_const 0)),
      fun x y => separable_slice f hf h x y⟩
  · rintro ⟨F, hF, hfF⟩ p
    have hfun : f = fun q : ℝ × ℝ => F (q.1 + q.2) := funext fun q => hfF q.1 q.2
    rw [hfun]
    exact separable_necessary F hF p

/-! ## Difference symmetry: f(x, y) = F(x − y) -/

/-- **Difference symmetry is necessary for the (1,1) test.** If `f(x, y) = F(x − y)`
    with `F` differentiable, the directional derivative of `f` along `(1, 1)`
    vanishes everywhere — equivalently `∂₁f = −∂₂f`, the `⊙ = −` row of Table 1
    (arXiv:2006.10782). Mirror of `separable_necessary` with `fst − snd`. -/
theorem difference_symmetry_necessary (F : ℝ → ℝ) (hF : Differentiable ℝ F) (p : ℝ × ℝ) :
    fderiv ℝ (fun q : ℝ × ℝ => F (q.1 - q.2)) p (1, 1) = 0 := by
  have hsub : HasFDerivAt (fun q : ℝ × ℝ => q.1 - q.2)
      (ContinuousLinearMap.fst ℝ ℝ ℝ - ContinuousLinearMap.snd ℝ ℝ ℝ) p :=
    hasFDerivAt_fst.sub hasFDerivAt_snd
  have hcomp : HasFDerivAt (fun q : ℝ × ℝ => F (q.1 - q.2))
      ((fderiv ℝ F (p.1 - p.2)).comp
        (ContinuousLinearMap.fst ℝ ℝ ℝ - ContinuousLinearMap.snd ℝ ℝ ℝ)) p :=
    (hF (p.1 - p.2)).hasFDerivAt.comp p hsub
  rw [hcomp.fderiv]
  simp

/-! ## Compositionality: f = g ∘ h, Eq. (1) -/

/-- **Eq. (1) of AI Feynman 2.0: ∇f = g′(h)·∇h.** If `f = g ∘ h` with `g : ℝ → ℝ`
    and `h` a differentiable function on any real normed space `E`, then the
    directional derivative of `f` at `p` along `v` is `g′(h p)` times that of `h`.
    This is the identity behind the compositionality test in Table 1
    (arXiv:2006.10782): the normalized gradients of `f` and `h` agree up to sign
    wherever `g′(h p) ≠ 0`. Stated for arbitrary `E` so it covers every input
    dimension at once. Proof: the chain rule with `Dg = smulRight 1 (deriv g)`. -/
theorem compositional_gradient_parallel {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (g : ℝ → ℝ) (h : E → ℝ) (hg : Differentiable ℝ g) (hh : Differentiable ℝ h) (p v : E) :
    fderiv ℝ (fun x => g (h x)) p v = deriv g (h p) * fderiv ℝ h p v := by
  have hcomp : HasFDerivAt (fun x => g (h x))
      ((ContinuousLinearMap.smulRight (1 : ℝ →L[ℝ] ℝ) (deriv g (h p))).comp (fderiv ℝ h p)) p :=
    (hg (h p)).hasDerivAt.hasFDerivAt.comp p (hh p).hasFDerivAt
  rw [hcomp.fderiv]
  simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.smulRight_apply,
    ContinuousLinearMap.one_apply, smul_eq_mul]
  ring

/-- **The gradients are parallel, as linear maps.** The packaged form of Eq. (1):
    the Fréchet derivative of `g ∘ h` at `p` IS the scalar `g′(h p)` times the
    Fréchet derivative of `h` at `p`. This is what "∇f ∥ ∇h" in Table 1 of
    arXiv:2006.10782 means, with the proportionality constant made explicit. -/
theorem compositional_fderiv_eq_smul {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (g : ℝ → ℝ) (h : E → ℝ) (hg : Differentiable ℝ g) (hh : Differentiable ℝ h) (p : E) :
    fderiv ℝ (fun x => g (h x)) p = deriv g (h p) • fderiv ℝ h p :=
  ContinuousLinearMap.ext fun v => by
    rw [ContinuousLinearMap.smul_apply, smul_eq_mul]
    exact compositional_gradient_parallel g h hg hh p v

/-- **Eq. (2): generalized symmetry.** If `f(x′, x″) = g(h(x′), x″)` — the block
    `x″` enters only alongside the inner function `h` of the block `x′` — then for
    each frozen `x″ = z` the gradient of `f` with respect to `x′` is parallel to
    `∇h`: `D_{x′} f (p) v = ∂₁g(h p, z) · Dh(p) v`. This is the "generalized
    symmetry" row of Table 1 (arXiv:2006.10782), and it is the compositionality
    identity applied to the slice `s ↦ g(s, z)`. -/
theorem generalized_symmetry_gradient_parallel {E : Type*} [NormedAddCommGroup E]
    [NormedSpace ℝ E] (g : ℝ × ℝ → ℝ) (h : E → ℝ) (hg : Differentiable ℝ g)
    (hh : Differentiable ℝ h) (z : ℝ) (p v : E) :
    fderiv ℝ (fun x => g (h x, z)) p v = deriv (fun s => g (s, z)) (h p) * fderiv ℝ h p v :=
  compositional_gradient_parallel (fun s => g (s, z)) h
    (hg.comp (differentiable_id.prodMk (differentiable_const z))) hh p v

/-! ## Multiplicative symmetry: f(x, y) = F(x · y) -/

/-- **Multiplicative symmetry is necessary for the (x, −y) test.** If
    `f(x, y) = F(x·y)` with `F` differentiable, the directional derivative of `f`
    at `p` along `(p₁, −p₂)` vanishes — equivalently `x·∂₁f = y·∂₂f`, the `⊙ = ×`
    row of Table 1 (arXiv:2006.10782) and the multiplicative-symmetry test of
    arXiv:1905.11481. Chain rule with the product's derivative
    `p₁ • snd + p₂ • fst`, which sends `(p₁, −p₂)` to `p₁(−p₂) + p₂p₁ = 0`. -/
theorem multiplicative_separable_necessary (F : ℝ → ℝ) (hF : Differentiable ℝ F) (p : ℝ × ℝ) :
    fderiv ℝ (fun q : ℝ × ℝ => F (q.1 * q.2)) p (p.1, -p.2) = 0 := by
  have hmul : HasFDerivAt (fun q : ℝ × ℝ => q.1 * q.2)
      (p.1 • ContinuousLinearMap.snd ℝ ℝ ℝ + p.2 • ContinuousLinearMap.fst ℝ ℝ ℝ) p :=
    hasFDerivAt_fst.mul hasFDerivAt_snd
  have hcomp : HasFDerivAt (fun q : ℝ × ℝ => F (q.1 * q.2))
      ((fderiv ℝ F (p.1 * p.2)).comp
        (p.1 • ContinuousLinearMap.snd ℝ ℝ ℝ + p.2 • ContinuousLinearMap.fst ℝ ℝ ℝ)) p :=
    (hF (p.1 * p.2)).hasFDerivAt.comp p hmul
  rw [hcomp.fderiv, ContinuousLinearMap.comp_apply]
  have hv : (p.1 • ContinuousLinearMap.snd ℝ ℝ ℝ + p.2 • ContinuousLinearMap.fst ℝ ℝ ℝ)
      (p.1, -p.2) = 0 := by
    simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply,
      ContinuousLinearMap.coe_snd', ContinuousLinearMap.coe_fst', smul_eq_mul]
    ring
  rw [hv, map_zero]

/-- **Multiplicative symmetry is sufficient on the open positive quadrant.** If
    the directional derivative of a differentiable `f : ℝ × ℝ → ℝ` at every `p`
    along `(p₁, −p₂)` vanishes, then for `x, y > 0`, `f(x, y) = F(x·y)` with the
    explicit witness `F(s) = f(s, 1)`. Proof: the curve `t ↦ (x·eᵗ, y·e⁻ᵗ)` keeps
    the product fixed and has velocity `(γ₁, −γ₂)`, so `f ∘ γ` has derivative zero
    and is constant; evaluate at `t = log y` (where `γ = (xy, 1)`) and `t = 0`.
    The restriction to the positive quadrant is real: the level sets of `xy` are
    hyperbolas, and the theorem does not connect points across the axes. -/
theorem multiplicative_separable_sufficient (f : ℝ × ℝ → ℝ) (hf : Differentiable ℝ f)
    (h : ∀ p : ℝ × ℝ, fderiv ℝ f p (p.1, -p.2) = 0) :
    ∃ F : ℝ → ℝ, ∀ x y : ℝ, 0 < x → 0 < y → f (x, y) = F (x * y) := by
  refine ⟨fun s => f (s, 1), fun x y hx hy => ?_⟩
  have hg : ∀ t : ℝ, HasDerivAt (fun t : ℝ => f (x * Real.exp t, y * Real.exp (-t))) 0 t := by
    intro t
    have h1 : HasDerivAt (fun t : ℝ => (x * Real.exp t, y * Real.exp (-t)))
        (x * Real.exp t, y * (Real.exp (-t) * -1)) t :=
      ((Real.hasDerivAt_exp t).const_mul x).prodMk ((hasDerivAt_neg' (x := t)).exp.const_mul y)
    have h2 := (hf (x * Real.exp t, y * Real.exp (-t))).hasFDerivAt.comp_hasDerivAt_of_eq t h1 rfl
    have h3 : fderiv ℝ f (x * Real.exp t, y * Real.exp (-t))
        (x * Real.exp t, y * (Real.exp (-t) * -1)) = 0 := by
      have hv : (x * Real.exp t, y * (Real.exp (-t) * -1)) =
          (x * Real.exp t, -(y * Real.exp (-t))) := Prod.ext rfl (by ring)
      rw [hv]
      exact h (x * Real.exp t, y * Real.exp (-t))
    exact h2.congr_deriv h3
  have hconst := is_const_of_deriv_eq_zero (fun t => (hg t).differentiableAt)
    (fun t => (hg t).deriv) (Real.log y) 0
  simp only [Real.exp_log hy, Real.exp_neg, Real.exp_zero, neg_zero, mul_one,
    mul_inv_cancel₀ hy.ne'] at hconst
  exact hconst.symm

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (separable_necessary)
#check (separable_slice)
#check (separable_sufficient)
#check (separable_iff)
#check (difference_symmetry_necessary)
#check (compositional_gradient_parallel)
#check (compositional_fderiv_eq_smul)
#check (generalized_symmetry_gradient_parallel)
#check (multiplicative_separable_necessary)
#check (multiplicative_separable_sufficient)

/-- Concrete instance: `exp(x + y)` passes the additive test at the origin. -/
example : fderiv ℝ (fun q : ℝ × ℝ => Real.exp (q.1 + q.2)) (0, 0) (1, -1) = 0 :=
  separable_necessary Real.exp Real.differentiable_exp _

/-- Concrete instance: `exp(x − y)` passes the difference test everywhere. -/
example (p : ℝ × ℝ) : fderiv ℝ (fun q : ℝ × ℝ => Real.exp (q.1 - q.2)) p (1, 1) = 0 :=
  difference_symmetry_necessary Real.exp Real.differentiable_exp p

/-- Concrete instance: `exp(x·y)` passes the multiplicative test at `(2, 3)` along `(2, −3)`. -/
example : fderiv ℝ (fun q : ℝ × ℝ => Real.exp (q.1 * q.2)) (2, 3) (2, -3) = 0 :=
  multiplicative_separable_necessary Real.exp Real.differentiable_exp (2, 3)

/-- Completeness on the identity: the sum itself passes the test everywhere, and so
    factors through the sum (with `F(s) = s + 0` as the constructed witness). -/
example : ∃ F : ℝ → ℝ, ∀ x y : ℝ, (fun q : ℝ × ℝ => q.1 + q.2) (x, y) = F (x + y) :=
  separable_sufficient (fun q : ℝ × ℝ => q.1 + q.2) (by fun_prop)
    (fun p => separable_necessary (fun s => s) differentiable_id p)

/-- Discrimination: the product FAILS the additive test — at `(1, 0)` the
    `(1, −1)`-derivative of `x·y` is `−1`, not `0`. The test is not vacuous. -/
example : fderiv ℝ (fun q : ℝ × ℝ => q.1 * q.2) (1, 0) (1, -1) = -1 := by
  have hmul : HasFDerivAt (fun q : ℝ × ℝ => q.1 * q.2)
      (((1 : ℝ), (0 : ℝ)).1 • ContinuousLinearMap.snd ℝ ℝ ℝ +
        ((1 : ℝ), (0 : ℝ)).2 • ContinuousLinearMap.fst ℝ ℝ ℝ) (1, 0) :=
    hasFDerivAt_fst.mul hasFDerivAt_snd
  rw [hmul.fderiv]
  simp

/-- Eq. (1) on a two-input example: `exp(x + y)` is `exp ∘ (x + y)`, so its
    gradient is `exp(x + y)` times the gradient of the sum. -/
example (p v : ℝ × ℝ) :
    fderiv ℝ (fun q : ℝ × ℝ => Real.exp (q.1 + q.2)) p v =
      deriv Real.exp (p.1 + p.2) * fderiv ℝ (fun q : ℝ × ℝ => q.1 + q.2) p v :=
  compositional_gradient_parallel Real.exp (fun q : ℝ × ℝ => q.1 + q.2) Real.differentiable_exp
    (by fun_prop) p v

end PhysProof.Interpretability

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Interpretability
assert_no_sorry separable_necessary
assert_no_sorry separable_slice
assert_no_sorry separable_sufficient
assert_no_sorry separable_iff
assert_no_sorry difference_symmetry_necessary
assert_no_sorry compositional_gradient_parallel
assert_no_sorry compositional_fderiv_eq_smul
assert_no_sorry generalized_symmetry_gradient_parallel
assert_no_sorry multiplicative_separable_necessary
assert_no_sorry multiplicative_separable_sufficient
assert_pure_kernel separable_necessary
assert_pure_kernel separable_slice
assert_pure_kernel separable_sufficient
assert_pure_kernel separable_iff
assert_pure_kernel difference_symmetry_necessary
assert_pure_kernel compositional_gradient_parallel
assert_pure_kernel compositional_fderiv_eq_smul
assert_pure_kernel generalized_symmetry_gradient_parallel
assert_pure_kernel multiplicative_separable_necessary
assert_pure_kernel multiplicative_separable_sufficient
end PhysProof.Interpretability
-- ============================================================
