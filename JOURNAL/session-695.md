# Session 695 — 2026-06-23 (the constant-in-band sweep)

> Five validation node-bounds moved from *asserted literal* to *derived* —
> each one the same shape: a hand-typed band shown to **provably contain the
> governing mathematical constant** (π, √27, ln 2, 1/√N, and the BD action 6).
> The physics stays cited; the *number* becomes a theorem. A 7-bucket
> fail-closed recon found exactly these and rejected the rest as open/XL.

## Goal

The directive was "derive experimental validation proofs" — continue the
validation-derivation program (passes 1–11, `META/derive-all-validation-physics-roadmap-2026-06-18.md`).
The F2 operator-ceiling vein (Tsirelson, Mermin, superdense) was harvested to
the ceiling level over sessions 686–694, so the question was whether *any*
single-session node wins remained, or whether the pool was genuinely dry and the
honest road was the multi-session builds (Ehrenfest, Casimir mode-sum).

## What we proved (5 landings, all axiom-clean, full build 8620 jobs)

1. **`bd_2d_chain_action_matches_derived`** (BenincasaDowkerTest) — the BD 2-chain
   causal-set action benchmark `6` is now wired to the kernel computation
   `bdAction_2d_chain_example` (`∃ C, benincasaDowkerAction C 2 2 = value`). It had
   only `bd_2d_chain_action_value : (6 : ℝ) = 6`, a vacuous self-restatement; the
   coefficient nodes were genuinely wired but the *action value* was not.
2. **`graphene_berry_phase_matches_derived`** (GrapheneQHETest) — `π ∈ [3.14, 3.145]`
   via `Real.pi_gt_d2` / `Real.pi_lt_d4`.
3. **`kerr_shadow_coefficient_matches_derived`** (BlackHoleShadowTest) —
   `√27 ∈ [5.18, 5.21]` via `Real.le_sqrt_of_sq_le` + `Real.sqrt_lt'`
   (`5.18² = 26.8324 ≤ 27 ≤ 27.1441 = 5.21²`).
4. **`szilard_ceiling_matches_derived`** (InformationEngineTest) —
   `ln 2 ∈ [0.692, 0.694]` via `Real.log_two_gt_d9` / `_lt_d9`. First theorem to
   wire the literal to `Real.log 2` (the prior `szilard_ceiling_in_kt_ln2_units`
   was only `0.693/0.693 = 1`).
5. **`heisenberg_to_sql_ratio_n{4,3}_matches_derived`** (HeisenbergMetrologyTest) —
   introduced the named GLM law `glmHeisenbergSqlRatio N := 1/√N`; N=4 proves
   `1/√4 = 1/2` exactly, N=3 brackets `1/√3 ∈ [0.5773, 0.5775]` (hand-rolled √3
   bounds). The √N law is now a Lean object, not a docstring.

## What worked / what didn't

- **Worked: research-parallel, build-serial.** A 7-bucket read-only Workflow
  (survey all 70 `Validation/*.lean` files → adversarial per-candidate verify,
  fail-closed) surfaced 5 candidates and rejected 1. I built each serially in
  `main` with `bash scripts/lake-build.sh` gating — worktree proof-delegation
  stays dead (no oleans). 12 agents, ~1.3M tokens, ~5 min wall-clock.
- **Worked: the verify phase reads live tree state.** It rejected a sixth
  candidate (a proposed BD wiring) *because it detected the live
  `bd_2d_chain_action_matches_derived` edit I had landed mid-run*. That is the
  fail-closed discipline behaving exactly as designed — it refuted its own
  sibling's stale premise by grepping, not by trusting the proposal.
- **Caught a stale roadmap value before propagating it.** Pass 9 recorded
  `ζ(-3) = -1/120`; the standard value and `riemannZeta_neg_nat_eq_bernoulli`
  both give `(-1)³·bernoulli(4)/4 = -(-1/30)/4 = +1/120`. The Casimir ζ-seed was
  *not* built this session: alone it backs no node (the Casimir node validates a
  force *ratio* ~1.0), so it is a substrate brick, not a node win — deferred to
  the mode-sum build.
- **Didn't over-reach.** The recon found only 5 single-session wins because the
  rest are genuinely F16 (SM free parameters) or XL (GW radiation, QED loops,
  Lorentzian geometry). Stopping at 5 is the honest scope, not under-scoping.

## Proof patterns

- **Constant-in-band idiom (the unifying shape).** Four of the five are the same
  witness-depth upgrade as `bcs_gap_ratio_matches_derived` and the Mandelstam–Tamm
  constant: the asserted theoretical interval is upgraded from a free literal to a
  theorem stating it *provably contains the governing constant*, via Mathlib's
  `pi`/`sqrt`/`log` bounds + `linarith`/`norm_num`. The physics (Berry holonomy,
  geodesics, the Szilard inequality) stays the cited premise.
- **√27 band without a geodesic layer.** `Real.le_sqrt_of_sq_le (h : x² ≤ y) : x ≤ √y`
  for the lower edge (no `0 ≤ x` side goal) and `(Real.sqrt_lt' (hy : 0 < y)).mpr`
  + `le_of_lt` for the upper edge — bracket an irrational closed form by `norm_num`
  on the squared rationals.
- **Reciprocal-of-√N band.** For `1/√3 ∈ [lo, hi]`: get tight √3 bounds
  (`le_sqrt_of_sq_le` / `sqrt_lt'`), clear the division with `le_div_iff₀` /
  `div_le_iff₀ (hs : 0 < √3)`, then `linarith` *scales the bound by the positive
  constant* — no `nlinarith` needed.
- **Law-as-object beats the thin equality.** Rather than the bare `1/√4 = 1/2`
  (which the verifier flagged "barely above triviality"), I introduced
  `glmHeisenbergSqlRatio N := 1/√N` so the literal is the **law evaluated**, and
  wired *two* photon numbers against it.

## Difficulty calibration

- `graphene_berry_phase_matches_derived`: rated S (trivial π-band), actually S — reason:
  `Set.mem_Icc` + `⟨by linarith [Real.pi_gt_d2], by linarith [Real.pi_lt_d4]⟩`, a faithful
  one-liner exactly as the `bcs_gap_ratio` precedent predicted.
- `kerr_shadow_coefficient_matches_derived`: rated S, actually S-but-fiddlier — reason:
  the math is trivial but picking the right Mathlib lemma cost the time: `Real.le_sqrt`
  carries a `0 ≤ x` side goal, while `Real.le_sqrt_of_sq_le` does not, and the upper edge
  wanted `Real.sqrt_lt'` (strict `<`) wrapped in `le_of_lt`, not `sqrt_le_left`.
- `heisenberg_to_sql_ratio_n3_matches_derived`: rated S, actually M-ish — reason: the
  verifier had deferred it as M-tier ("needs hand-rolled √3 bounds"); the reciprocal band
  `1/√3 ∈ [lo,hi]` needed `le_div_iff₀` / `div_le_iff₀` plus tight `√3` bounds. Once the
  division was cleared, `linarith` closed it (it scales the bound by the positive
  constant) — so the "M" was real but smaller than the verifier feared.

## Formalization insights

- **`linarith` scales a hypothesis by a positive rational constant.** After
  `rw [le_div_iff₀ hs]`, the goal `(5773/10000)·√3 ≤ 1` closes from `√3 ≤ 17321/10000`
  via `linarith [h_hi]` alone — no `nlinarith`, no manual multiplication. This is the
  clean way to turn a reciprocal-bound goal into a linear one.
- **`Real.le_sqrt_of_sq_le (h : x² ≤ y) : x ≤ √y` is the side-goal-free lower-bound lemma.**
  Prefer it over `Real.le_sqrt (hx) (hy)` when bracketing an irrational; the upper edge is
  `le_of_lt ((Real.sqrt_lt' (hy : 0 < y)).mpr (h : x < y²))`.
- **`Real.sqrt ↑(n : ℕ)` normalizes with `Nat.cast_ofNat`.** `simp only [glmHeisenbergSqlRatio,
  Nat.cast_ofNat]` turns `1 / Real.sqrt ↑4` into `1 / Real.sqrt 4`, after which
  `show (4:ℝ) = 2^2 by norm_num` + `Real.sqrt_sq` gives `√4 = 2`.
- **`*_matches_derived` as a `⟨_, _⟩` term.** When both the band-membership lemma and the
  existing `*_consistent` are already theorems, the wiring is a pure anonymous constructor
  (no tactic block) — mirrors the pass-7 `asymptotic_freedom_matches_derived` shape.

## Verification (this session)

- Full `lake build`: **8620 jobs, 0 errors, all 6 linters pass.**
- `#print axioms` on all 5 new `*_matches_derived` theorems:
  `[propext, Classical.choice, Quot.sound]` — axiom-clean.
- **Falsifiability (load-bearing check):** a scratch file asserting four
  deliberately-tightened false bounds (π ≥ 3.142; √27 ≤ 5.19; ln 2 ≥ 0.694;
  `1/√4 = 0.6`) produced **4 errors** — every bound is tight, not decorative.

## In plain language

We had a row of physics benchmarks where the "theory prediction" was just a number
someone typed by hand into an interval — like writing "the answer is about 3.14" in
the margin. This session, for five of them, we proved the interval really does
contain the *exact* constant the theory names: π for the graphene Berry phase, √27
for the black-hole shadow, ln 2 for Maxwell's-demon work, 1/√N for quantum
metrology, and the literal 6 for a tiny causal-set's action (now stamped with the
receipt of the actual counting computation). We did **not** prove the deeper physics
(why the Berry phase *is* π, why the shadow *is* √27) — those need geometry layers we
haven't built. The honest gain is narrow and exact: the band is now a theorem about a
number, with the physics still cited above it.

Analogy confidence: 84/100 — the metaphor "certifying the dartboard ring encloses the
bullseye, not that your throw lands there for the right reason" captures the honest scope,
but it understates that bracketing an irrational (√27, ln 2) by squared rationals is genuine
arithmetic, and overstates the BD case, which carries a real counting computation, not a band.

## How this connects to the larger project

The validation layer is the empirical-anchoring surface (`docs/VALIDATION-AS-PROOF.md`):
benchmarks are theorems, not tests, and a derived bound is a stronger theorem than an
asserted one. Each of these five tightens the witness depth of one node without
touching the open core — the SM free parameters and the mass gap stay honest typed
sorrys, as they must.

## What should happen next

- **The single-session validation pool is now harvested across two veins** — F2
  operator-ceilings (passes 5–11) and the constant-in-band idiom (this pass). The
  remaining named targets are genuine multi-session **builds**: the general
  bounded-operator **Ehrenfest** brick (toward MT-from-Robertson) and the **Casimir
  mode-sum** (the ζ-seed `ζ(-3) = +1/120` is a 1-session brick; the force coefficient
  is not). Do not one-shot either.
- **Optional, lower priority:** the Heisenberg N=3 wiring used a band; a future pass
  could add the GLM law at other photon numbers, but the marginal value is low.

## Sorry status changes

None — no open sorry was a registered node; this pass is witness-depth upgrades of
already-`genuine` validation theorems (the recurring "done-count measures debt repaid,
not value created" tension, hb 391–392). Open count stays 12.

## Session audit

- Mandatory docs: read at session start (briefing MANDATORY-DOCS directive).
- Build: clean (8620 jobs). Axioms: clean. Falsifiability: confirmed (4/4).
- Recon: 7-bucket fail-closed Workflow (12 agents, ~1.3M tokens); 1 candidate
  correctly rejected as already-wired (live-state detection).

## Literature / reference

- **Synge, J.L.** "The escape of photons from gravitationally intense stars."
  *MNRAS* **131**, 463 (1966) — the escape-cone / critical impact parameter
  `b_crit = √27·m` for Schwarzschild. https://academic.oup.com/mnras/article/131/3/463/2603317
- **Bardeen, J.M.** "Timelike and null geodesics in the Kerr metric." *Les Houches*
  (1973) — the photon-ring shadow coefficient, near-spin-independent for Kerr.
- **Zhang, Y. et al.** "Experimental observation of the quantum Hall effect and
  Berry's phase in graphene." *Nature* **438**, 201 (2005); **Novoselov, K.S. et al.**
  *Nature* **438**, 197 (2005) — the Dirac-point Berry phase π.
- **Szilard, L.** "Über die Entropieverminderung in einem thermodynamischen System
  bei Eingriffen intelligenter Wesen." *Z. Phys.* **53**, 840 (1929); **Sagawa, T. &
  Ueda, M.** *PRL* **104**, 090602 (2010) — the `W_ext ≤ kT ln 2` per-bit ceiling.
- **Giovannetti, V., Lloyd, S. & Maccone, L.** "Quantum-enhanced measurements:
  beating the standard quantum limit." *Science* **306**, 1330 (2004) — the √N
  Heisenberg-limit enhancement / `Δφ ∝ 1/N`.
- **Benincasa, D.M.T. & Dowker, F.** "The scalar curvature of a causal set."
  *PRL* **104**, 181301 (2010) — the 2D BD action coefficients (Table I).
