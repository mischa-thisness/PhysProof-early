/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: renormalization_group_statement_audit
label: uv_stability gaming witness — executed
phase: 4
difficulty: medium
blocks:
blockedBy: renormalization_group
desc: Executes the two stated-but-unexecuted reasons in RenormalizationGroup.lean's uv_stability NOTE. (1) The conclusion of uv_stability is EXHIBITED as a term with no Balaban input at all -- the halving flow g/2^k satisfies all three conjuncts, so "the chained existential is gameable" stops being a docstring claim and becomes a kernel-checked theorem. (2) The separation is proved: no CouplingRecursion has that halving sequence as its coupling flow, because the recursion forces a remainder r_k = 3*4^k/g^2 - b0 while remainder_bound caps |r_k| by a constant. The two together convert the uv_stability sorry from a self-authored bail reason into a corroborated statement finding, which is what the Effort Protocol requires before a target may leave the attackable pool.
relevance: uv_stability was the longest-frozen attackable target in the tree (56 sessions since a real attempt, 22 real attempts). Every one of those attempts was spent on a statement whose own file already suspected it was under-specified -- and the suspicion had never been executed. This module executes it. The finding is not "the theorem is hard" but "the theorem as written is TRUE and says nothing", which is a different verdict with a different remedy: restate, do not re-attack. uv_stability itself is deliberately NOT closed by this file.
diffRationale: Medium. The gaming witness is a short construction; the separation needs the recursion algebra plus one Archimedean step (pow_unbounded_of_one_lt) to defeat the constant remainder bound.
ref: Balaban, Commun. Math. Phys. 109 (1987) Prop 4.1; RenormalizationGroup.lean sessions 795 and 852
url: https://link.springer.com/article/10.1007/BF01206955
links:
  - Balaban 1987 | https://doi.org/10.1007/BF01206955 | paper
  - Effort Protocol (bail must be earned) | https://physproof.thisness.us/ | docs
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-18
---
# The `uv_stability` gaming witness, executed

`RenormalizationGroup.lean` carries two claims about `uv_stability` in prose:

1. "even the chained existential is gameable (e.g. by the halving sequence
   `g / 2^k`)" — the reason the `sorry` is preserved;
2. "The gaming witness `g / 2^k` has `g_k⁻² = 4^k / g²` — exponential
   growth, wildly faster than any `CouplingRecursion` permits" — the reason
   the defect is one missing clause rather than an unfixable existential.

Both are true. Neither had been run. This module runs them.

## What is proved here

* `uv_stability_conclusion_is_gameable` — the exact conclusion of
  `uv_stability`, with **no** `BalabanStructuralPackage`, no `N`, no
  hypothesis at all beyond the halving construction. The conclusion of
  `uv_stability` is a closed statement: `N`, `_hN` and `_bsp` appear
  nowhere in it, which is why the underscore-prefixed binders are honest
  and also why the theorem certifies nothing about Balaban's programme.
* `no_couplingRecursion_of_halving` — the separation. No
  `CouplingRecursion` has `fun k => g / 2^k` as its coupling sequence: the
  recursion `g_{k+1}⁻² = g_k⁻² + b₀ + r_k` forces
  `r_k = 3·4^k/g² − b₀`, which is unbounded, while `remainder_bound`
  together with `g_k ≤ g` and `exp(−p₀) ≤ 1` caps `|r_k|` by the constant
  `C_sf·g² + C_lf`.

## What is NOT done, deliberately

**`uv_stability` is not closed.** It stays a `sorry`. Closing it with
`uv_stability_conclusion_is_gameable` would be the forbidden vacuous close
its own NOTE refuses and the s573 `LatticeLimit` ruling forbids — the
Physical Realism Principle in `CLAUDE.md` is explicit that a definition or
proof which typechecks but does not match the physics is worse than a
`sorry` with the right type. A one-line close is *available*; taking it
would be fraud, and the point of this module is to make that availability
visible rather than to use it.

**The statement is not repaired.** Changing a Lean statement is gated
(`AUTONOMY.md` level 3; the s837 blanket level-2 infrastructure
authorisation explicitly excludes statement changes). The repair is filed
as a proposal. What the repair needs is stated below, since the audit is
worth more than the diagnosis alone.

## What a non-gameable restatement demands

The missing clause is a **rate bound**, and `RenormalizationGroup.lean`
already knows how to state it. `couplingRecursion_invSq_growth_linear`
(s795) proves `g_k⁻² ≤ g_0⁻² + k·M` for a uniform increment bound `M`, and
`coupling_control` supplies the matching lower envelope
`g_k⁻² ≥ g_0⁻² + k·b₀/2`. Any honest `uv_stability` must demand its
`rg_steps` lie between those two linear envelopes — equivalently, must
demand the flow BE a `CouplingRecursion` rather than merely decrease. The
separation theorem here is what makes that demand bite: it proves the
halving witness is excluded by exactly that clause and by nothing weaker.
-/

/- NARRATIVE
For fifty-six sessions the theorem `uv_stability` sat at the head of the
never-give-up queue as the tree's most neglected attackable target, and every
attempt on it was an attempt to prove something hard. This module checks a
different hypothesis, one the file itself had raised twice in prose and never
tested: that the statement is not hard at all, but empty.

It is empty. The conclusion of `uv_stability` mentions neither the number of
colours nor the Balaban structural package that the theorem takes as input —
it asks only for some sequence of renormalisation-group steps that chain
together and decrease. The sequence that halves the coupling at every step
does exactly that, and this module exhibits it as a term. So the statement is
true, and its truth costs nothing, and no session spent attacking it could
ever have failed for a mathematical reason.

The second half of the module explains why that is a repairable defect rather
than a hopeless one. A real renormalisation-group flow obeys a recursion with
a bounded remainder, which caps how fast the inverse squared coupling can
grow. The halving flow's inverse squared coupling grows like 4^k, so the
remainder it would require is unbounded, and no CouplingRecursion can have it.
The defect is therefore one missing clause — a rate bound — and the file
already contains both envelopes that clause would use.

Nothing here closes uv_stability. A one-line close is now visibly available
and taking it would be fraud; making the availability visible is the whole
contribution.
-/

/- PLAIN
Someone set an exam question: "show that there exists a way to cool this
furnace down, one step at a time, each step cooler than the last." It reads
like a hard question about furnaces. But the question never mentions the
furnace — so you can answer it by writing "halve the temperature each step,"
which is a real answer to what was literally asked and tells you nothing
whatever about furnaces. That is what this file demonstrates, in the form the
grader cannot argue with: it writes out the halving answer and hands it in.

Then it shows why the question is fixable rather than worthless. A real
furnace cools at a limited rate — physics caps how much heat can leave per
step. Halving blows straight through that cap, faster and faster forever. So
the question is one clause short: add "and at a rate a real furnace could
manage" and the cheap answer is excluded, while every genuine one survives.

The original question is left standing, unanswered and marked unanswered. It
could now be answered in one line, and that is exactly why the file says so
out loud instead of doing it.
confidence: 88
breaks: a furnace cooling is a one-dimensional quantity with an obvious
direction, while the coupling flow is constrained from BOTH sides (two linear
envelopes, not one cap), so "a rate a real furnace could manage" understates
the two-sidedness; and the exam-question image suggests someone was careless,
when the statement was written this way deliberately, as a conditional
reduction, and only later drifted from what it was meant to condition on.
-/

import PhysProof.Physics.QFT.Constructive.RenormalizationGroup
import Mathlib.Algebra.Order.Archimedean.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof.Constructive

namespace RenormalizationGroupStatementAudit

/-! ## The gaming witness

`uv_stability` asks for a sequence of `RGStep 4`s that chains and strictly
decreases. Halving does that. -/

/-- The coupling-halving block-spin transformation. Nothing about it is
renormalisation-group physics: `effectiveCoupling := (· / 2)` is chosen to
make the `uv_stability` conclusion true, which is the point. -/
noncomputable def halvingBlockSpin : BlockSpinTransformation 4 where
  blockFactor := 2
  blockFactor_pos := by norm_num
  effectiveCoupling := fun x => x / 2
  effectiveCoupling_pos := fun _ hx => by positivity

/-- The halving RG-step sequence starting from coupling `g`: step `k` runs
`g / 2^k ↦ g / 2^(k+1)`. -/
noncomputable def halvingSteps (g : ℝ) : ℕ → RGStep 4 := fun k =>
  { blocking := halvingBlockSpin
    coupling_in := g / 2 ^ k
    coupling_out := g / 2 ^ (k + 1)
    flow := by
      show g / 2 ^ (k + 1) = (g / 2 ^ k) / 2
      rw [pow_succ]
      ring }

@[simp] theorem halvingSteps_coupling_in (g : ℝ) (k : ℕ) :
    (halvingSteps g k).coupling_in = g / 2 ^ k := rfl

@[simp] theorem halvingSteps_coupling_out (g : ℝ) (k : ℕ) :
    (halvingSteps g k).coupling_out = g / 2 ^ (k + 1) := rfl

/-- **The `uv_stability` conclusion, proved with no Balaban input.**

This is verbatim the conclusion of `PhysProof.Constructive.uv_stability`
(`RenormalizationGroup.lean`): that conclusion mentions neither `N` nor the
`BalabanStructuralPackage`, so it is a closed statement, and the halving
flow discharges it.

**DO NOT use this to close `uv_stability`.** That is the forbidden vacuous
close its own in-file NOTE refuses (and the s573 `LatticeLimit` ruling
before it): the theorem's intent is that the flow derived from the Wilson
action stays perturbatively controlled, and a hand-chosen halving sequence
certifies nothing about that. This theorem exists to make the gap between
the written statement and the intended one machine-checked rather than
asserted in a docstring. -/
theorem uv_stability_conclusion_is_gameable :
    ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          ∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in := by
  refine ⟨1, one_pos, fun g hg _ => ⟨halvingSteps g, ?_, fun k => rfl, fun k => ?_⟩⟩
  · simp
  · have hpos : 0 < g / 2 ^ k := by positivity
    calc g / 2 ^ (k + 1) = (g / 2 ^ k) / 2 := by rw [pow_succ]; ring
      _ < g / 2 ^ k := half_lt_self hpos

/-! ## The separation

The halving flow is excluded by the rate bound, and by nothing weaker. -/

/-- `(2^k)² = 4^k` over `ℝ` — the arithmetic step both separation proofs need. -/
theorem two_pow_sq (k : ℕ) : ((2 : ℝ) ^ k) ^ 2 = 4 ^ k := by
  rw [← pow_mul, pow_mul']
  norm_num

/-- The inverse squared coupling of the halving flow is `4^k / g²`. -/
theorem halvingSteps_invSq (g : ℝ) (hg : 0 < g) (k : ℕ) :
    ((halvingSteps g k).coupling_in)⁻¹ ^ 2 = 4 ^ k / g ^ 2 := by
  simp only [halvingSteps_coupling_in]
  rw [inv_div, div_pow, two_pow_sq]

/-- **The separation.** No `CouplingRecursion` has the halving sequence as
its coupling flow.

The recursion `g_{k+1}⁻² = g_k⁻² + b₀ + r_k` forces
`r_k = 4^{k+1}/g² − 4^k/g² − b₀ = 3·4^k/g² − b₀`, which is unbounded in `k`.
But `remainder_bound` gives `|r_k| ≤ C_sf·g_k² + C_lf·exp(−p₀(g_k))`, and on
the halving flow `g_k ≤ g` while `exp(−p₀(g_k)) ≤ 1`, so `|r_k|` is bounded
by the constant `C_sf·g² + C_lf`. One Archimedean step closes it.

This is the theorem that makes "add a rate bound" a real repair rather than
a hopeful one: it shows the clause `RenormalizationGroup.lean` already knows
how to state is exactly what excludes the witness above. -/
theorem no_couplingRecursion_of_halving (g : ℝ) (hg : 0 < g) :
    ¬ ∃ rec : CouplingRecursion, rec.g = fun k => g / 2 ^ k := by
  rintro ⟨rec, hrec⟩
  have hg2 : (0 : ℝ) < g ^ 2 := by positivity
  -- the coupling values along the halving flow
  have hval : ∀ k : ℕ, rec.g k = g / 2 ^ k := fun k => by rw [hrec]
  have hinv : ∀ k : ℕ, (rec.g k)⁻¹ ^ 2 = 4 ^ k / g ^ 2 := by
    intro k
    rw [hval k, inv_div, div_pow, two_pow_sq]
  -- the recursion pins the remainder
  have hr : ∀ k : ℕ, rec.r k = 3 * (4 ^ k / g ^ 2) - rec.b₀ := by
    intro k
    have hstep := rec.recursion k
    rw [hinv (k + 1), hinv k] at hstep
    have hfour : (4 : ℝ) ^ (k + 1) / g ^ 2 = 4 * (4 ^ k / g ^ 2) := by
      rw [pow_succ]; ring
    rw [hfour] at hstep
    linarith
  -- but `remainder_bound` caps it by a constant
  have hcap : ∀ k : ℕ, rec.r k ≤ rec.C_sf * g ^ 2 + rec.C_lf := by
    intro k
    have hrem := rec.remainder_bound k
    have hle : rec.r k ≤ rec.C_sf * (rec.g k) ^ 2 + rec.C_lf * Real.exp (-rec.p₀ (rec.g k)) :=
      (abs_le.mp hrem).2
    have hgk : 0 < rec.g k := rec.hg_pos k
    have hgk_le : rec.g k ≤ g := by
      rw [hval k]
      exact div_le_self hg.le (one_le_pow₀ (by norm_num))
    have hsq : (rec.g k) ^ 2 ≤ g ^ 2 := by nlinarith [hgk.le]
    have hexp : Real.exp (-rec.p₀ (rec.g k)) ≤ 1 :=
      Real.exp_le_one_iff.mpr (by linarith [rec.hp₀_pos _ hgk])
    nlinarith [hle, hsq, hexp, rec.hC_sf.le, rec.hC_lf.le]
  -- 4^k is unbounded, so the two cannot both hold
  obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt
    ((rec.C_sf * g ^ 2 + rec.C_lf + rec.b₀) * g ^ 2 / 3) (by norm_num : (1 : ℝ) < 4)
  have hbound := hcap k
  rw [hr k] at hbound
  have h1 : 3 * ((4 : ℝ) ^ k / g ^ 2) ≤ rec.C_sf * g ^ 2 + rec.C_lf + rec.b₀ := by linarith
  have h1' : 3 * (4 : ℝ) ^ k / g ^ 2 ≤ rec.C_sf * g ^ 2 + rec.C_lf + rec.b₀ := by
    rw [mul_div_assoc]; exact h1
  have h2 : 3 * (4 : ℝ) ^ k ≤ (rec.C_sf * g ^ 2 + rec.C_lf + rec.b₀) * g ^ 2 :=
    (div_le_iff₀ hg2).mp h1'
  linarith

/-! ## What this settles

`uv_stability` is not an unproved hard theorem. It is a TRUE statement whose
truth is free, sitting under a `sorry` that marks a *different*, unstated
theorem. The Effort Protocol's rule 7 says a `STATEMENT`-blocked bail is
earned only with corroborating evidence rather than a self-authored reason
string; `uv_stability_conclusion_is_gameable` is that evidence, and
`no_couplingRecursion_of_halving` is the accompanying repair specification.

The remaining work is a statement change, which is gated. -/


/-! ## The proposed repair, executed against itself (session 856)

`prop-2026-08-19-003` proposes repairing `uv_stability` by adding a rate-bound
clause — the flow's inverse squared coupling must lie between the two linear
envelopes this file already proves (`coupling_control` below,
`couplingRecursion_invSq_growth_linear` above) — "equivalently, demands the
flow BE a `CouplingRecursion` rather than merely decrease", with
`no_couplingRecursion_of_halving` cited as the proof that the clause bites.

The clause does bite — on the halving witness. This section asks the question
the proposal did not: does anything ELSE walk through? It does, and it is the
most obvious thing possible: **the one-loop flow itself, written down by
hand.** `g_k := (g⁻² + k·b₀)^{-1/2}` is exactly what Balaban's theorem
predicts the Wilson-action flow looks like — and precisely because the
prediction is explicit, an adversary can exhibit it with zero Balaban
content, the same way `halvingSteps` exhibited bare decrease.

`oneLoopSteps` below satisfies, simultaneously:

* strict decrease (the original conclusion),
* the LOWER envelope with slope `b₀/2` (the `coupling_control` shape),
* the UPPER envelope with slope `M = b₀`
  (the `couplingRecursion_invSq_growth_linear` shape), and
* membership in `CouplingRecursion` — with remainder identically `0`
  (`oneLoop_flow_admits_couplingRecursion`).

So BOTH proposed forms of the clause are discharged by a hand-written
sequence. The defect was never the missing rate bound alone: it is that the
flow is **existentially quantified** at all. Any purely numeric condition on
an ∃-quantified flow is satisfied by writing down the number the true theorem
predicts — the exact rung-2 phenomenon `LatticeLimitStatementAudit.lean`
(s855) measured for the lattice gap, arriving here one session later. Rung 3
— a falsifiable statement — needs the flow PINNED to a defined block-spin map
of the Wilson action, and `BlockSpinTransformation.effectiveCoupling` is a
free function field, so no such defined map exists in the tree today.

Consequence recorded in the proposal queue: `prop-2026-08-19-003` is resolved
REJECTED — not because the statement should stay as written (it is a verified
statement bug and keeps the tag), but because the proposed clause does not
reach rung 3, and a restatement that still cannot be false is not worth a
statement change. The named remedy is the defined RG map, which is charter
work, not a clause. -/

section RateBoundGaming

open Real

/-- The cooked block-spin transformation realising the one-loop flow: its
`effectiveCoupling` is *defined* to be one one-loop step. As with
`halvingBlockSpin`, the fields are chosen to make a conclusion true — that is
the point being demonstrated, not a lapse. -/
noncomputable def oneLoopBlockSpin (b : ℝ) (hb : 0 < b) : BlockSpinTransformation 4 where
  blockFactor := 2
  blockFactor_pos := by norm_num
  effectiveCoupling := fun x => (Real.sqrt (x⁻¹ ^ 2 + b))⁻¹
  effectiveCoupling_pos := fun x hx => by
    have h : 0 < x⁻¹ ^ 2 + b := by positivity
    exact inv_pos.mpr (Real.sqrt_pos.mpr h)

/-- The hand-written one-loop flow: `coupling_in k = (g⁻² + k·b)^{-1/2}`.
This is the sequence Balaban's theorem PREDICTS for the Wilson action; here
it is simply asserted, which any adversary can do. -/
noncomputable def oneLoopSteps (b g : ℝ) (hb : 0 < b) (hg : 0 < g) : ℕ → RGStep 4 :=
  fun k =>
  { blocking := oneLoopBlockSpin b hb
    coupling_in := (Real.sqrt (g⁻¹ ^ 2 + k * b))⁻¹
    coupling_out := (Real.sqrt (g⁻¹ ^ 2 + (k + 1) * b))⁻¹
    flow := by
      show (Real.sqrt (g⁻¹ ^ 2 + (k + 1) * b))⁻¹
          = (Real.sqrt (((Real.sqrt (g⁻¹ ^ 2 + k * b))⁻¹)⁻¹ ^ 2 + b))⁻¹
      have hpos : (0 : ℝ) ≤ g⁻¹ ^ 2 + k * b := by positivity
      rw [inv_inv, Real.sq_sqrt hpos]
      ring_nf }

@[simp] theorem oneLoopSteps_coupling_in (b g : ℝ) (hb : 0 < b) (hg : 0 < g) (k : ℕ) :
    (oneLoopSteps b g hb hg k).coupling_in = (Real.sqrt (g⁻¹ ^ 2 + k * b))⁻¹ := rfl

@[simp] theorem oneLoopSteps_coupling_out (b g : ℝ) (hb : 0 < b) (hg : 0 < g) (k : ℕ) :
    (oneLoopSteps b g hb hg k).coupling_out = (Real.sqrt (g⁻¹ ^ 2 + (k + 1) * b))⁻¹ := rfl

/-- The one-loop flow's inverse squared coupling is EXACTLY the linear
ramp `g⁻² + k·b` — so it sits inside any envelope pair with slopes
`≤ b` below and `≥ b` above. -/
theorem oneLoopSteps_invSq (b g : ℝ) (hb : 0 < b) (hg : 0 < g) (k : ℕ) :
    ((oneLoopSteps b g hb hg k).coupling_in)⁻¹ ^ 2 = g⁻¹ ^ 2 + k * b := by
  have hpos : (0 : ℝ) ≤ g⁻¹ ^ 2 + k * b := by positivity
  simp only [oneLoopSteps_coupling_in, inv_inv]
  exact Real.sq_sqrt hpos

/-- **The rate-bounded restatement is still gameable.** The exact conclusion
`prop-2026-08-19-003` proposes — the original three conjuncts PLUS the lower
envelope at slope `b₀/2` PLUS a linear upper envelope — proved with no
`BalabanStructuralPackage`, no hypothesis at all beyond `2 ≤ N`, by the
hand-written one-loop flow. -/
theorem rate_bounded_conclusion_still_gameable (N : ℕ) (hN : 2 ≤ N) :
    ∃ (g₀ : ℝ), 0 < g₀ ∧
      ∀ (g : ℝ), 0 < g → g < g₀ →
        ∃ (rg_steps : ℕ → RGStep 4),
          (rg_steps 0).coupling_in = g ∧
          (∀ k, (rg_steps (k + 1)).coupling_in = (rg_steps k).coupling_out) ∧
          (∀ k, (rg_steps k).coupling_out < (rg_steps k).coupling_in) ∧
          (∀ k : ℕ, ((rg_steps 0).coupling_in)⁻¹ ^ 2
              + k * (betaCoefficient_SUN N / 2)
              ≤ ((rg_steps k).coupling_in)⁻¹ ^ 2) ∧
          (∃ M : ℝ, ∀ k : ℕ, ((rg_steps k).coupling_in)⁻¹ ^ 2
              ≤ ((rg_steps 0).coupling_in)⁻¹ ^ 2 + k * M) := by
  set b := betaCoefficient_SUN N with hbdef
  have hb : 0 < b := betaCoefficient_SUN_pos N (by omega)
  refine ⟨1, one_pos, fun g hg _ => ?_⟩
  have hstart : (oneLoopSteps b g hb hg 0).coupling_in = g := by
    simp only [oneLoopSteps_coupling_in, Nat.cast_zero, zero_mul, add_zero]
    rw [Real.sqrt_sq_eq_abs, abs_of_pos (inv_pos.mpr hg), inv_inv]
  refine ⟨oneLoopSteps b g hb hg, hstart, fun k => ?_, fun k => ?_, fun k => ?_, ⟨b, fun k => ?_⟩⟩
  · -- chaining: a cast-congruence, ↑(k+1) = ↑k + 1 inside the radicand
    simp only [oneLoopSteps_coupling_in, oneLoopSteps_coupling_out]
    push_cast
    ring_nf
  · -- strict decrease: the radicand strictly grows, sqrt is strictly mono,
    -- inverse is strictly anti-mono on positives
    have h1 : (0 : ℝ) < g⁻¹ ^ 2 + k * b := by positivity
    have h2 : g⁻¹ ^ 2 + (k : ℝ) * b < g⁻¹ ^ 2 + ((k : ℝ) + 1) * b := by nlinarith
    have hs : Real.sqrt (g⁻¹ ^ 2 + k * b) < Real.sqrt (g⁻¹ ^ 2 + ((k : ℝ) + 1) * b) :=
      Real.sqrt_lt_sqrt h1.le h2
    have hsp : 0 < Real.sqrt (g⁻¹ ^ 2 + k * b) := Real.sqrt_pos.mpr h1
    have hlt := one_div_lt_one_div_of_lt hsp hs
    rw [one_div, one_div] at hlt
    simpa only [oneLoopSteps_coupling_in, oneLoopSteps_coupling_out] using hlt
  · -- lower envelope at slope b/2
    rw [oneLoopSteps_invSq, oneLoopSteps_invSq]
    push_cast
    have : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    nlinarith
  · -- upper envelope with M = b, met with equality
    rw [oneLoopSteps_invSq, oneLoopSteps_invSq]
    push_cast
    linarith

/-- **The `CouplingRecursion` form of the clause is also satisfied** — the
one-loop flow IS a `CouplingRecursion`, with remainder identically zero. So
demanding "the flow be a `CouplingRecursion`" (the proposal's equivalent
phrasing) excludes the halving witness and admits this one. -/
theorem oneLoop_flow_admits_couplingRecursion (N : ℕ) (hN : 2 ≤ N)
    (g : ℝ) (hg : 0 < g) :
    ∃ rec : CouplingRecursion,
      rec.N = N ∧
      rec.g = fun k => (oneLoopSteps (betaCoefficient_SUN N) g
        (betaCoefficient_SUN_pos N (by omega)) hg k).coupling_in := by
  set b := betaCoefficient_SUN N with hbdef
  have hb : 0 < b := betaCoefficient_SUN_pos N (by omega)
  refine ⟨{ N := N, hN := hN
            b₀ := b, hb₀ := hbdef
            C_sf := 1, hC_sf := one_pos
            C_lf := 1, hC_lf := one_pos
            p₀ := fun _ => 1, hp₀_pos := fun _ _ => one_pos
            g := fun k => (oneLoopSteps b g hb hg k).coupling_in
            hg_pos := fun k => ?_
            r := fun _ => 0
            recursion := fun k => ?_
            remainder_bound := fun k => ?_ }, rfl, rfl⟩
  · -- positivity of the flow
    have h1 : (0 : ℝ) < g⁻¹ ^ 2 + k * b := by positivity
    exact inv_pos.mpr (Real.sqrt_pos.mpr h1)
  · -- the recursion with r ≡ 0
    rw [oneLoopSteps_invSq, oneLoopSteps_invSq]
    push_cast; ring
  · -- |0| ≤ C_sf·g_k² + C_lf·exp(−1)
    have h1 : (0 : ℝ) < g⁻¹ ^ 2 + k * b := by positivity
    have hgk : 0 < (oneLoopSteps b g hb hg k).coupling_in :=
      inv_pos.mpr (Real.sqrt_pos.mpr h1)
    have hexp : 0 < Real.exp (-1 : ℝ) := Real.exp_pos _
    simp only [abs_zero]
    nlinarith [sq_nonneg ((oneLoopSteps b g hb hg k).coupling_in)]

-- Type-check verification (Core Principle 6)
#check @rate_bounded_conclusion_still_gameable
#check @oneLoop_flow_admits_couplingRecursion
#check @oneLoopSteps_invSq

-- Inline probe (Core Principle 6): the one-loop exhibit genuinely moves —
-- it is not the constant flow — so the gaming class it represents is
-- nondegenerate.
example : (oneLoopSteps 1 1 one_pos one_pos 1).coupling_in
    < (oneLoopSteps 1 1 one_pos one_pos 0).coupling_in := by
  have h1 : (0 : ℝ) < (1 : ℝ)⁻¹ ^ 2 + (0 : ℕ) * 1 := by norm_num
  have h2 : ((1 : ℝ)⁻¹ ^ 2 + (0 : ℕ) * 1 : ℝ) < (1 : ℝ)⁻¹ ^ 2 + (1 : ℕ) * 1 := by norm_num
  have hs := Real.sqrt_lt_sqrt h1.le h2
  have hsp : 0 < Real.sqrt ((1 : ℝ)⁻¹ ^ 2 + (0 : ℕ) * 1) := Real.sqrt_pos.mpr h1
  have hlt := one_div_lt_one_div_of_lt hsp hs
  rw [one_div, one_div] at hlt
  simpa only [oneLoopSteps_coupling_in] using hlt

end RateBoundGaming

-- Type-check verification (Core Principle 6)
#check @uv_stability_conclusion_is_gameable
#check @no_couplingRecursion_of_halving
#check @halvingSteps_invSq
#check @two_pow_sq

-- Inline probe (Core Principle 6): the gaming witness is a *nondegenerate*
-- decreasing chain — it really does strictly decrease, at every step, and
-- really does start where asked.
example : (halvingSteps (1 / 3 : ℝ) 0).coupling_in = 1 / 3 := by simp

example : (halvingSteps (1 / 3 : ℝ) 2).coupling_out < (halvingSteps (1 / 3 : ℝ) 2).coupling_in := by
  simp only [halvingSteps_coupling_in, halvingSteps_coupling_out]
  norm_num

end RenormalizationGroupStatementAudit

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guards
namespace PhysProof.Constructive
assert_no_sorry RenormalizationGroupStatementAudit.uv_stability_conclusion_is_gameable
assert_no_sorry RenormalizationGroupStatementAudit.no_couplingRecursion_of_halving
assert_no_sorry RenormalizationGroupStatementAudit.halvingSteps_invSq
assert_no_sorry RenormalizationGroupStatementAudit.rate_bounded_conclusion_still_gameable
assert_no_sorry RenormalizationGroupStatementAudit.oneLoop_flow_admits_couplingRecursion
assert_no_sorry RenormalizationGroupStatementAudit.oneLoopSteps_invSq
end PhysProof.Constructive
-- ============================================================

-- ============================================================
-- Pure-kernel guards. A statement-bug certificate is worth nothing if it
-- itself rests on an axiom: both findings must be checkable from the kernel
-- alone, or they are just another docstring.
namespace PhysProof.Constructive.RenormalizationGroupStatementAudit
assert_pure_kernel uv_stability_conclusion_is_gameable
assert_pure_kernel no_couplingRecursion_of_halving
assert_pure_kernel halvingSteps_invSq
assert_pure_kernel rate_bounded_conclusion_still_gameable
assert_pure_kernel oneLoop_flow_admits_couplingRecursion
assert_pure_kernel oneLoopSteps_invSq
end PhysProof.Constructive.RenormalizationGroupStatementAudit
-- ============================================================
