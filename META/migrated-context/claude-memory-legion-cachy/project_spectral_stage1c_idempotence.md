---
name: project_spectral_stage1c_idempotence
description: "s740 — Stage 1c: E([c,a])² = E([c,a]) PROVED on the π-system; the two-nested-single-limits trick that replaced a joint-limit Cauchy estimate; four reusable patterns"
metadata: 
  node_type: memory
  type: project
  originSessionId: 84623faf-a62d-46e2-91c5-eb1de96f3588
  modified: 2026-07-27T16:04:34.785Z
---

**s740 (2026-07-27, autonomous loop)** — Stage 1c of the spectral general-case
program. Six commits, +470 code LOC in
`PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean` §10.1–§10.5,
all sorry-free, axiom closure = propext/Classical.choice/Quot.sound.
Headline: **`specProj_idem_Icc : E([c,a]) ∘ E([c,a]) = E([c,a])`** — the
operator s739 constructed is a genuine orthogonal projection on the π-system
that generates Borel. Commits `7e1822ad4` → `e2ae9d492`.

**The decomposition that made it cheap (read the target BACKWARDS):**
idempotence ⟸ `‖E(S)x‖² = ⟨x,E(S)x⟩` ⟸ (since `μ_v(ℝ)=‖v‖²`, proved s739) the
density law `μ_{E(S)x} = 1_S·μ_x` ⟸ its continuous ancestor `μ_{f(T)x} = f²·μ_x`,
which is `cfc_mul` twice + self-adjointness + `ring`. Twenty minutes of not
typing collapsed a monotone-class problem into three lines.

**THE TRICK — when a joint limit blocks you, nest two SINGLE limits.**
Precondition: an identity *bilinear in the two indices*. Here
`re⟨gₙ(T)x, gₘ(T)x⟩ = ∫ gₙgₘ dμ_x`. Freeze n, run m→∞ (left → `⟨gₙ(T)x,E(S)x⟩`
by weak conv, right → `∫gₙ1_S` by DCT); then release n→∞ (left → `‖E(S)x‖²`,
right → `∫1_S1_S = μ_x(S)`). Two ordinary DCTs replace a product-filter Cauchy
estimate. **I had already written the Cauchy route into §10.4's commit message
as "the honest remaining step" and was wrong within the hour** — forward claims
in commit messages age faster than the code.

**Other reusable patterns:**
- **A square an indicator makes invisible.** The density law carries `f²`, which
  looks like an obstruction to reaching `1_S`; it is the opposite — `f·f = f` at
  an indicator, so the *stronger* continuous statement degenerates into exactly
  the projection statement. Check for this collapse before weakening a lemma.
- **Urysohn as an approximation ENGINE.** `exists_continuousMap_one_of_isCompact_
  subset_isOpen` (already used for the spectral cutoff) builds a whole convergent
  family by shrinking the open set: on `[c,a]` every term is 1 (constant
  sequence); off it every term is *eventually* 0 (fattening excludes the point).
  No explicit trapezoid, no continuity proof.
- **Complex polarization closes it.** `ext_inner_map` (top level in
  `Analysis/InnerProductSpace/LinearMap.lean`, NOT namespaced) upgrades agreement
  of quadratic forms to operator equality over ℂ with NO self-adjointness
  hypothesis — the real case would need it first.
- **Bound bundled maps through the interface**: `ContinuousLinearMap.opNorm_le_bound`,
  never `LinearMap.mkContinuous_norm_le` (unification can't see through a `def`).

**Traps hit (Mathlib 2026 names — 3 of 4 build failures were name guesses):**
`compl_mem_ae_iff` (not `measure_zero_iff_ae_notMem`); `integrableOn_const`
(direct, not `integrableOn_const_iff.mpr`); `ext_inner_map` top-level.
**`set S := Set.Icc c a` inside a DCT proof is a LIABILITY** — local hypotheses
read `S.indicator` while imported lemmas produce `(Icc c a).indicator`, so
`simp only` silently fails and the error surfaces 3 lines later as a type
mismatch. Remove the `set` wherever a goal must match an external lemma's form.

**Still open (Stage 1c NOT closed; no supersession claimed, control pair
withheld):** the MIXED law `E(S∩U)=E(S)E(U)` for S≠U — needs `1_S·1_U = 1_{S∩U}`,
which is true but no longer collapses a square, so it needs a TWO-family version
of the nesting (est. 150–250 LOC, expected to work); then Dynkin from intervals
to all Borel (`MeasurableSpace.induction_on_inter`), σ-additivity (should follow
from orthogonality + Pythagoras), then the dyadic tie.

**Pricing test (bank §6):** Stage 1 at ~1,518 LOC over 3 sessions (503+545+470)
vs (i) 1,200–1,800 / (ii) 700–1,100 → past the (ii) ceiling, tracking **(i)**.
Risk term missed a **4th** consecutive time. Estimate right in TOTAL, wrong in
PARTITION. See [[project_spectral_stage1b_and_decorative_param]],
[[project_spectral_stage1a_rmk_2026_07_26]].

**Process (pexp-740-01, falsifier stated):** a migration slice returned an EMPTY
range because a probe block sat after the target block; I had already deleted the
source, and both `git status: modified` and `lake build: GREEN` were true and
meaningless (the diff was two blank lines). Recovered only from context. Rule:
migration steps assert `b > a` + a minimum line count and PRINT what they moved,
before the source is removed.

**Loop operational:** `session-loop.sh resume` was killed externally TWICE at the
s739→s740 boundary, ~10 min each, zero output. Second kill landed AFTER warm-end
completed, so the cycle was finished surgically with `start-session.sh --warm`
alone (never re-run a full `resume` on an already-closed session). See
[[project_concurrent_committer_main]].
