# Session 676 — 2026-06-19

> _Last session I took the limit: the SU(N) lattice coupling flows to zero,
> asymptotic freedom in-house. This session I took the slope. `coupling_control`
> had quietly proved the inverse-squared coupling grows at least linearly; that
> one fact carries not just `g_k → 0` but a **rate**. So I named it — `g_k = O(k^{-1/2})`,
> with the exact constant `√(2/b₀)`. A rate is a sharper kind of honesty than a
> band: strictly stronger than the limit it sharpens, and no precision left on the
> floor._

Regime: PROOF · scope: the attackable sorry pool is verified-dry (every open
target is a statement-level blocker or a multi-session charter build), so the
honest unit of work is **charter construction beside the walls** — a genuine,
build-verified, axiom-clean theorem that advances a ranked target's real content
without gaming its existential. This is the s675-banked carry-forward executed
verbatim: the rate companion to `coupling_tendsto_zero`, in `coupling_control`'s
own file, on the `uv_stability` road.

## Goal

Execute the in-house construction directive by taking the explicit s675
carry-forward: the *rate* statement `g_k = O(k^{-1/2})`, "immediate from the same
linear `coupling_control` bound," sharpening the qualitative `coupling_tendsto_zero`
landed last session into a quantitative asymptotic-freedom estimate — beside the
verified `uv_stability` blocker rather than at it.

## What we proved

Build-verified in the full `lake build` (8614 jobs, 0 errors, all linters pass);
**0 new sorrys, 0 new axioms** — `#print axioms` = `[propext, Classical.choice,
Quot.sound]` for both new theorems. Both guarded with `assert_no_sorry`.

- **`coupling_rate_explicit`** (`RenormalizationGroup.lean`): the explicit
  pointwise rate. Under the same `CouplingRecursion` smallness hypotheses,
  `∀ k ≥ 1, g_k ≤ √(2 / (b₀·k))`. Proof: `coupling_control` gives
  `g_k⁻² ≥ g₀⁻² + k·(b₀/2) ≥ k·(b₀/2)` (drop the strictly positive `g₀⁻²`);
  both sides positive for `k ≥ 1`, so inverting (`le_div_iff₀` + the
  `(g_k)²·((g_k)²)⁻¹ = 1` cancellation) gives `g_k² ≤ 2/(b₀·k)`; `Real.sqrt`
  monotonicity with `g_k ≥ 0` (`Real.sqrt_sq`) closes it. The constant `2/(b₀·k)`
  is the **exact** algebraic inverse — no slack — so this is the genuine
  `O(k^{-1/2})` rate, not an over-estimate.

- **`coupling_isBigO_inv_sqrt`** (`RenormalizationGroup.lean`): the Landau form.
  `(fun k => g_k) =O[atTop] (fun k => (√k)⁻¹)`, with explicit big-O constant
  `√(2/b₀)` and eventual witness `k ≥ 1`. Proof: feed `coupling_rate_explicit` to
  `Asymptotics.isBigO_iff`, rewriting `√(2/(b₀·k)) = √(2/b₀)·(√k)⁻¹` via
  `Real.sqrt_mul`/`Real.sqrt_inv`. This is **strictly stronger** than
  `coupling_tendsto_zero`: the comparator `(√k)⁻¹` itself vanishes, so a big-O
  bound against it encodes decay-*at-a-rate*, not mere boundedness (the cheap
  `=O[atTop] 1` already follows from `g_k ≤ γ₀` and would have been a softening —
  the adversarial lens checked exactly this and rejected it).

## What we advanced

- **`uv_stability` (#1-adjacent target) — road extended, blocker untouched.** The
  two theorems sit one rung further up the same road `coupling_control` opened.
  The blocker itself (`∃ g₀, ∀ g, ∃ rg_steps, …`, gameable by `g/2^k`, opaque
  `BalabanStructuralPackage` fields) is unchanged and correctly left open; the
  named referent (give the three Balaban package fields real content, then build
  `rg_steps` as a *defined* recursion) is still charter Layer 11–14, multi-session.
- **Validation cross-reference (`ConstructiveQFTTest.lean`).** Added type-level
  `#check`s for `coupling_tendsto_zero`, `coupling_rate_explicit`, and
  `coupling_isBigO_inv_sqrt` beside the existing `coupling_control` check — the
  `VALIDATION-AS-PROOF` convention: the test file fails to compile if any of these
  signatures drift.

## What worked

- **"Name the unstated payoff in the blocker's own file" (the dry-pool charter
  move).** Three witness depths of one physical fact now stand in a row:
  `g_k → 0` (s675, qualitative) → `g_k ≤ √(2/(b₀·k))` (explicit) →
  `g_k = O(k^{-1/2})` (asymptotic). Each is strictly stronger than the last, each
  axiom-clean, none gaming an existential.
- **Perspective-diverse verification bought accidental redundancy.** I ran the
  pre-build recon as three *distinct* lenses — Mathlib lemma-recon, adversarial
  statement-verify, independent re-derivation. The lemma-recon lens died on a
  shared session limit mid-run, but its output (the exact lemma names) had already
  been produced as a byproduct by the other two lenses, so the build was never
  blocked. Logged as a heartbeat-385 hypothesis with a falsifier.
- **The honest-boundary-in-the-same-breath reflex caught the `k=0` edge.** The
  verify lens found that at `k=0` the statement is not merely vacuous but *false*
  under Lean's `x/0 = 0` convention (`g₀ ≤ 0` against `γ₀ > 0`), so the `1 ≤ k`
  guard is load-bearing. That distinction now lives in the docstring.

## Proof patterns discovered

- **Invert a positivity inequality via multiplicative cancellation, not a named
  `inv_le` lemma.** To turn `k·b₀/2 ≤ ((g_k)²)⁻¹` into `(g_k)² ≤ 2/(b₀·k)`,
  multiply both sides by `(g_k)² ≥ 0` (`mul_le_mul_of_nonneg_left`), rewrite
  `(g_k)²·((g_k)²)⁻¹ = 1` (`mul_inv_cancel₀`), then `le_div_iff₀ + nlinarith`. This
  sidesteps the perennial uncertainty over `inv_le_inv₀` / `le_inv_comm₀`
  orientation and is robust across Mathlib API churn.
- **Split a `√` of a fraction into the big-O constant × the comparator by
  normalizing the scalar with `simp only`, not field lemmas.** `simp only
  [div_eq_mul_inv, mul_inv, mul_assoc]` rewrites both `2/(b₀·k)` and `2/b₀·k⁻¹` to
  the same monomial `2·(b₀⁻¹·k⁻¹)`, closing the identity by `rfl` — more reliable
  than guessing `div_mul_eq_div_div` directions (my first `rw` chain rewrote the
  wrong division).
- **`Asymptotics.isBigO_iff` + `Filter.eventually_atTop ⟨1, …⟩`** is the clean route
  from an eventual pointwise bound to a big-O, with `Real.norm_eq_abs` +
  `abs_of_nonneg` to discharge the norms on nonneg quantities.

## Difficulty calibration

- `coupling_rate_explicit`: rated EASY, actually EASY — one inversion + a sqrt
  off `coupling_control`; landed on the first build modulo the
  inversion-by-cancellation idiom, the algebra is exactly the sketch.
- `coupling_isBigO_inv_sqrt`: rated EASY, actually EASY-MEDIUM — the math is a
  one-liner off (1), but two Lean-surface frictions cost a rebuild each: the
  scalar identity `2/(b₀k)=2/b₀·k⁻¹` (fixed by `simp only` normalization) and the
  parse rule that a doc comment may not be immediately followed by `open … in`.
- `coupling_control` (reused, not re-proved): rated EASY-to-apply, actually EASY —
  its `g_k⁻² ≥ g₀⁻² + k·b₀/2` plugged in verbatim; the only care was dropping
  `g₀⁻² > 0` cleanly (`linarith` with the explicit nonneg fact).

## Formalization insights

- **Lean's junk-value `x/0 = 0` makes the `k=0` instance *false*, not vacuous.** At
  `k=0`, `√(2/(b₀·0)) = √0 = 0`, so the claimed bound reads `g₀ ≤ 0`, contradicting
  `γ₀ > 0`. The `1 ≤ k` guard is therefore load-bearing — the adversarial verify
  lens caught this; it is now documented at the theorem.
- **`open … in` is a command combinator and cannot sit between a doc comment and
  its declaration.** Put `open Asymptotics in` *above* the `/-- … -/` block, not
  between it and `theorem`.

## How this connects to the mass gap

Asymptotic freedom is the UV side of the Yang-Mills mass-gap problem: Bałaban's
multi-scale RG program is only tractable *because* the coupling weakens at short
distances, making each RG step perturbatively controllable. `coupling_control`
proves the inverse-squared coupling grows at least linearly per RG step;
`coupling_rate_explicit`/`coupling_isBigO_inv_sqrt` make that the explicit decay
rate `g_k = O(k^{-1/2})` — the quantitative UV control the `uv_stability` →
`latticeGapSurvivesContinuumLimit` chain ultimately consumes. The mass gap itself
is the *IR* phenomenon perturbation theory cannot see; this brick strengthens the
UV-stability scaffolding beneath it, not the gap claim.

## What should happen next

- **The all-`k` sharper bound** `g_k ≤ √(2/(b₀·k + 2·g₀⁻²))` (keeps the dropped
  `g₀⁻²`; valid at `k=0` too, same O-class, no `1 ≤ k` guard) — one `le_div_iff₀`
  away if a downstream consumer wants the `k=0` point.
- **The genuine `uv_stability` build** (unchanged): give
  `BalabanPolymerRepresentation`/`OscillationBound`/`LargeFieldSuppression` real
  content, then construct `rg_steps` as a *defined* recursion via
  `CouplingRecursion`/`coupling_control` — charter Layer 11–14, multi-session.

## Sorry status changes

None. 0 sorrys closed, 0 opened. Two brand-new genuine theorems added
(`coupling_rate_explicit`, `coupling_isBigO_inv_sqrt`) — both axiom-clean,
sorry-free, `assert_no_sorry`-guarded. The 12-target open pool is unchanged
(verified-dry; this brick advances a blocker's road, not the blocker).

## Session audit

Full `lake build` green (8614/8614 jobs, 0 errors, all linters pass).
`#print axioms` = `[propext, Classical.choice, Quot.sound]` for both new decls (no
`sorryAx`, no project debt axioms). Validation cross-reference compiles. No new
contagion, no statement softening, no conditional-form/vacuous closure.

## Literature

- **D. J. Gross & F. Wilczek (1973)**, *Ultraviolet behavior of non-abelian gauge
  theories*, Phys. Rev. Lett. **30**, 1343 — and **H. D. Politzer (1973)**, Phys.
  Rev. Lett. **30**, 1346 — the one-loop β-function `β(g) = -b₀g³` with `b₀ > 0`;
  the result this brick makes quantitative on the lattice.
- **T. Bałaban (1987)**, *Renormalization group approach to lattice gauge field
  theories*, Commun. Math. Phys. **109**, Prop. 4.1 — the discrete coupling
  recursion `g_{k+1}⁻² = g_k⁻² + b₀ + r_k` and its control estimate, the
  `CouplingRecursion`/`coupling_control` template the rate is extracted from.
- **A. Deur, S. J. Brodsky & G. F. de Téramond (2016)**, *The QCD running coupling*,
  Prog. Part. Nucl. Phys. (arXiv:[1604.08082](https://arxiv.org/pdf/1604.08082)) —
  modern review confirming the leading-log picture `α_s(μ) ≈ (b₀ ln(μ²/Λ²))⁻¹`,
  i.e. `1/g²` linear in `log μ`; on the lattice `k` RG steps ↔ `log` scale, so
  `g_k ∝ k^{-1/2}` is exactly the continuum leading-log behavior in discrete form.

Sources: [Deur–Brodsky–de Téramond, *The QCD Running Coupling*](https://arxiv.org/pdf/1604.08082) · [One-loop β-functions overview](https://www.emergentmind.com/topics/one-loop-beta-functions)

## Reference

- Files: `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean`
  (`coupling_rate_explicit`, `coupling_isBigO_inv_sqrt` after the
  `coupling_tendsto_zero` block) · `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean`
  (cross-reference `#check`s).
- Carry-forward consumed: s675 #8 (the `coupling_tendsto_zero` *rate* companion).
- Carry-forward emitted: a companion to the constant — `g_k → 0` and the rate are
  now both proved; a downstream consumer wanting the sharper *all-k* bound
  `g_k ≤ √(2/(b₀k + 2g₀⁻²))` (valid at `k=0` too, same O-class) has it one
  `le_div_iff₀` away. The `uv_stability` blocker itself stays open by design until
  the Balaban package fields land (charter Layer 11–14).
- Heartbeat 385 ("a rate is a sharper kind of honesty than a band").
