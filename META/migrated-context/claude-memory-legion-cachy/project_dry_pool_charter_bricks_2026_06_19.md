---
name: project_dry_pool_charter_bricks_2026_06_19
description: Dry-pool honest move (s674/s675) — prove the UNSTATED payoff of an already-proved theorem in the
metadata: 
  node_type: memory
  type: project
  originSessionId: 50449552-9ec5-45bc-ab7f-62b2af07d868
---

**2026-06-19 (autonomous loop, s674–s675)** — When the attackable sorry pool is
**verified-dry** (every open target is a gameable-existential statement-blocker or a
multi-session charter build — closing = fraud), the highest-value honest single-iteration
move is **charter construction beside the walls**: prove a genuine, axiom-clean theorem
that the #1 target's *own file* already implies but never states. This keeps the loop
producing real kernel-checked mathematics without gaming any existential. Pattern landed
twice this day:

- **s674** `coupling`… no — **s674**: the #1 was `Wightman_massGap_implies_OS_massGap`
  (gameable: `trivialOSTheory` closes `∃os, os.hasMassGap Δ` from `0<Δ`). Pivoted to the
  s673 abelian-lift vein and landed **abelian holonomy + Čech-cocycle patching** in
  `HorizontalLiftPicard.lean` (see [[project_horizontal_lift_ode_blueprint]]).
- **s675**: the #1 was `uv_stability` (gameable: chained `∃ rg_steps` closable by `g/2^k`;
  opaque Balaban package fields). Its file *already proved* `coupling_control`
  (`g_k⁻² ≥ g₀⁻² + k·b₀/2`, linear inverse-coupling growth) but never stated the limit.
  Landed **`coupling_tendsto_zero`** (`RenormalizationGroup.lean`): `Tendsto rec.g atTop (𝓝 0)`
  — the SU(N) lattice coupling flows to zero, the limiting form of asymptotic freedom.
  Axiom-clean `[propext, choice, Quot.sound]`, `assert_no_sorry`-guarded.
- **s676**: same `uv_stability` file, took the s675 carry-forward — the *rate*. From the
  same `coupling_control` linear bound, landed **`coupling_rate_explicit`**
  (`∀k≥1, g_k ≤ √(2/(b₀·k))`, explicit constant, no slack) + **`coupling_isBigO_inv_sqrt`**
  (`(fun k=>g_k) =O[atTop] (fun k=>(√k)⁻¹)`, i.e. `g_k = O(k^{-1/2})`, constant `√(2/b₀)`).
  Strictly stronger than `coupling_tendsto_zero` (comparator `(√k)⁻¹→0`). Both axiom-clean,
  `assert_no_sorry`. Three witness depths of one fact now in a row: `→0` (s675) ⊂ explicit ⊂ O-rate.

**Proof gotchas (s676).** (a) Invert `k·b₀/2 ≤ ((g_k)²)⁻¹` → `(g_k)² ≤ 2/(b₀·k)` via
`mul_le_mul_of_nonneg_left` + `mul_inv_cancel₀` + `le_div_iff₀` + `nlinarith` — robust vs
the `inv_le_inv₀`/`le_inv_comm₀` name-churn. (b) `√(2/(b₀k)) = √(2/b₀)·(√k)⁻¹`: prove the
scalar identity `2/(b₀k)=2/b₀·k⁻¹` by `simp only [div_eq_mul_inv, mul_inv, mul_assoc]`
(normalizes both sides to the same monomial — don't guess `div_mul_eq_div_div` directions),
then `Real.sqrt_mul`/`Real.sqrt_inv`. (c) **Parse rule:** a doc comment may NOT be
immediately followed by `open … in` — put `open Asymptotics in` *above* the `/-- … -/`.
(d) **Junk-value falsity:** the `1 ≤ k` guard is load-bearing — at `k=0`, `√(2/(b₀·0))=0`,
so the bound reads `g₀≤0` (FALSE), not merely vacuous. Adversarial verify-lens caught it.

**Never-give-up gate note (s676).** `make end`'s gate fails if a proof session advances
ZERO of the 12 attackable RED targets with a GENUINE attempt — and charter-bricks-beside-the-wall
do NOT count (they're new decls, not RED closures). Resolution: run a real `brute-prove.py`
sweep on the most-neglected RED target (auto-logs 19 `brute:` fails, reverts clean) + a
`decomposition:` POSTMORTEM. This is the hb-379 tension made operational: on a dry pool you
still owe one genuine (non-`verification:`) attempt per proof session. (`self_verification_chain`
is itself a degenerate-closable statement blocker — DO NOT close; in-file DO-NOT-CLOSE warning.)

**Recipe.** Read the #1 blocker's file for an already-PROVED theorem whose *physical/
mathematical payoff is unstated*; state + prove the payoff. It's genuine progress on the
blocker's road, never a close of its gameable existential (the blocker stays open with a
named referent + POSTMORTEM).

**Proof gotcha (s675).** From a divergent lower bound on `(g_k)⁻²` to `g_k → 0`:
`Filter.Tendsto.inv_tendsto_atTop` (flips `atTop → 𝓝 0`) then `Real.continuous_sqrt`
composed with the limit, closed by `Real.sqrt_sq_eq_abs` + `abs_of_nonneg`. The trap: a
function-level `Pi.inv` `(fun k => F k)⁻¹` does NOT `simp`-reduce under the binder —
use `Filter.Tendsto.congr (fun k => by simp only [Pi.inv_apply, inv_inv])` to push it in.
Pre-probe Mathlib names with a throwaway `lake env lean` `example` block (2 build cycles).

**Loop-flow note.** With the explicit-commit-mid-iteration pattern, `session-loop.sh
resume` sees a vacuous diff (work already committed) → labels it "commit failed" →
**skips the warm-start / next briefing**. So the working cycle is: do work + path-scoped
commit + push BOTH remotes, then `make loop-start` for the next iteration's fresh briefing
(NOT `resume`). See [[feedback_concurrent_committer_main]] (a per-iteration committer
sweeps the shared working tree — verify your files via `git show HEAD:<path>`).
