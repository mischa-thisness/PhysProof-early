# Session 576 — 2026-05-30

## Goal

Land the briefing's #1 target `horizontalLift_exists_unconditional`, or —
if it is genuinely blocked — follow the project's real proof momentum.
Regime PROOF, ultracode (xhigh + workflow orchestration). The session
resolved into two distinct pieces of honest work: a rigorous *blocked*
verdict on the #1 target, and the landing of the **one-parameter group
law** — the third and final Stone-theorem hypothesis for the analytic
orbit — built in-house, sorry-free.

## What we proved

This session added **6 new sorry-free declarations** to
`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (Charter
Layer 1, Nelson Step 5, build-queue priority #1). These are *new in-house
construction*, not closures of pre-existing open sorrys — the open-sorry
pool is unchanged at 11. Every one is `#print axioms`-clean
(`{propext, Classical.choice, Quot.sound}` only — no `sorryAx`, no
project axioms).

**Batch A — the Cauchy-product kernels (commit `6281ee512`):**
- `expCoeff_add_antidiagonal` — the scalar exponential Cauchy-product
  identity `(s+t)ⁿ/n! = ∑_{(k,m)∈antidiag n} (sᵏ/k!)(tᵐ/m!)` over ℂ, via
  `Commute.add_pow'` + `Nat.choose_mul_factorial_mul_factorial`.
- `tsum_tsum_eq_tsum_sum_antidiagonal_vec` — the `H`-valued analogue of
  the existing ℂ-valued anti-diagonal regrouping of a summable double
  series.

**Batch B — the group law (commit `427e451e7`):**
- `expCoeff_add_antidiagonal_real` — the ℝ analogue of the scalar
  Cauchy product (used for the norm-series collapse).
- `AnalyticOrbit.summable_norm_pair_orbit` — **the analytic core**: the
  `ℕ×ℕ`-indexed binomial double series of orbit-term norms is summable
  for `‖s‖+‖t‖ < radius`. Via `Finset.sigmaAntidiagonalEquivProd` +
  `summable_sigma_of_nonneg`, the anti-diagonal fiber sum collapses to
  `‖seq n‖·(‖s‖+‖t‖)ⁿ/n!`, summable by `summable_at_smaller_radius`.
- `AnalyticOrbit.expOrbit_add_param_pair` — the Cauchy-product (pair)
  form `expOrbit o (s+t) = ∑' (k,m), (sᵏ/k!·tᵐ/m!)•seq(k+m)`, via
  `Summable.tsum_prod` + the H-valued regrouping + the scalar identity.
- `AnalyticOrbit.expOrbit_add_param` — **the recognizable group law**
  `expOrbit o (s+t) = ∑' k, (sᵏ/k!)•o.kthExpOrbit k t = U(s)·(U(t)x)`,
  via `exists_kth_shift_strong` identifying the inner `m`-sum as
  `Tᵏ(U(t)x)`.

Six matching `assert_no_sorry` regression guards were added. Full project
build clean: **8557 jobs, 0 errors in 6184 declarations, all 6 linters
pass.**

## What we advanced but didn't complete

- **`horizontalLift_exists_unconditional`** (#1 target) — effort pass
  complete, verdict **genuinely-blocked** (NOT vacuous, NOT
  provable-as-stated). No witness is exhibitable for arbitrary `γ`:
  `is_horizontal` demands `ω.form.apply (lift t) (pathVelocity lift t)=0`
  for all `t`, but `pathVelocity_coords` is `Classical.choose`-opaque
  (pinned to `0` only for *constant* paths), and the sole vanishing lever
  `connectionForm_apply_zero` fires only on zero-coord velocity; `covers`
  forces a non-constant lift for non-constant `γ`. Named referent:
  **charter Layer 7 manifold-valued Picard-Lindelöf** + flow extension
  over `[0,1]` + equivariant patching. Mathlib offers
  `exists_isMIntegralCurveAt_of_contMDiffAt` but it needs a `C¹` vector
  field on `SmoothManifoldWithCorners P`, which `P` (only
  `TopologicalSpace`/`MulAction`) does not carry. POSTMORTEM logged;
  the honest `_unconditional` companion is preserved as written. Do not
  re-attempt until Layer 7 lands.

## What worked / what didn't

- **Worked:** the binomial / exponential-Cauchy-product route to the
  group law, exactly as the file's `kthExpOrbit` + `exists_kth_shift_strong`
  design anticipated. The same anti-diagonal machinery the s575 isometry
  chain used for the `(1−1)ᵏ` collapse, now run in the *non-conjugated*
  direction.
- **Worked:** statement-first verification of the #1 target *before*
  spending proof effort — the recon correctly classified it blocked,
  saving a doomed attempt ladder and producing a named-referent
  post-mortem instead.
- **Didn't apply:** the ODE-uniqueness route to the group law (feed
  `hasDerivAt_expOrbit_eq_T` into `ODE_solution_unique_of_eventually`).
  Viable, but the unbounded generator is Lipschitz only on the core, so
  it needs the local `_of_eventually` form + extension — strictly more
  delicate than the self-contained binomial route. Recorded as the
  alternative.

## Proof patterns discovered

- **Exponential Cauchy product for an unbounded-operator orbit.** Mathlib's
  `NormedSpace.exp_add` is unusable here (it adds two *algebra* elements
  in a Banach algebra; our orbit is `H`-valued, `T` unbounded). The route
  is to hand-roll the addition formula on the time parameter: binomial-
  expand `(s+t)ⁿ`, establish 2-D absolute convergence, Fubini, and
  recognize the inner sum via the iterated-shift orbit.
- **2-D summability via `sigmaAntidiagonalEquivProd` + `summable_sigma_of_nonneg`.**
  For a coupled family `f(k,m)` (here coupled through `seq(k+m)`), the
  pure-product Cauchy lemmas (`summable_mul_of_summable_norm`) don't
  apply; transport to the sigma type over anti-diagonals and reduce the
  outer summand to the binomial-collapsed 1-D series.
- **True radius vs recorded radius.** `(o.shift).radius = o.radius/2` is a
  conservative *certified-summable lower bound*, not the true radius of
  convergence (shifting a power series doesn't shrink it). The group law's
  clean hypothesis `‖s‖+‖t‖ < radius` works precisely because the
  pair-form sidesteps the per-`k` `radius/2ᵏ` bookkeeping.

## Difficulty calibration

- `horizontalLift_exists_unconditional`: rated unknown, actually **HARD / multi-session-blocked** (charter Layer 7). The target
  docstring's "Layer 4, ~600 LOC" estimate is stale — charter §7 owns it
  and the in-house principal-bundle/connection layer is materially larger.
- The group-law arc: the scalar/regrouping kernels (Batch A) were EASY
  ("cannot fail to close" — confirmed). The 2-D summability lemma was the
  genuine HARD piece (sigma transport + `change`/`univ`-defeq friction);
  the pair-form and `kthExpOrbit` assembly were MEDIUM.

## Literature

- **Nelson, E. (1959). "Analytic Vectors." *Annals of Mathematics* 70(3),
  572–615.** The criterion this whole `AnalyticVector` module is building
  toward: a symmetric operator with a dense set of analytic vectors is
  essentially self-adjoint. ([IAS retrospective](https://www.ias.edu/ideas/2016/nelson-vectors))
- **Stone, M. H. (1932). "On one-parameter unitary groups in Hilbert
  space." *Annals of Mathematics* 33(3), 643–648.** The SNAG / Stone
  theorem: strongly-continuous one-parameter unitary groups ↔ self-adjoint
  generators. The group law landed this session is the third of Stone's
  three hypotheses on `U(s)` (identity, isometry, strong continuity, and
  the group law `U(s+t)=U(s)U(t)`).
- **Reed, M. & Simon, B. *Methods of Modern Mathematical Physics* Vol. I
  (VIII.7–8, Stone's theorem) and Vol. II (X.39, Nelson's analytic-vector
  theorem).** The standard references the module's axiom docstring cites.
- Self-adjointness ⇔ unique norm-preserving global-in-time evolution: the
  operational content of why this matters for QFT. ([related survey](https://link.springer.com/article/10.1007/BF01839612))

## Formalization insights

- The recon-then-build pattern under ultracode paid off twice: a worktree
  recon agent classified the #1 target (saving wasted effort), and a
  worktree proof-builder ground out the HARD 2-D summability lemma against
  its own isolated build while the main session prepared close-out. The
  builder's verified file was applied by *diffing the worktree against
  main* (a clean single-hunk insertion) rather than hand-transcription —
  no merge, no code-loss risk.
- Mathlib gap confirmed for the orbit group law: there is no packaged
  `expOrbit(t+s)=expOrbit(t)∘expOrbit(s)` for an unbounded generator; the
  closest, `NormedSpace.exp_add_of_commute_of_mem_ball`, is a Banach-
  algebra statement whose *proof body* is the template we re-derived.

## In plain language
This session proved the "clock-adding" law for a quantum system's time evolution: running the system for a stretch of time s and then a further stretch t lands it in exactly the same state as running it once for the combined time s+t — the operator version of the everyday fact that e^s times e^t equals e^(s+t). Because the usual textbook proof of that identity doesn't cover the unruly (unbounded) operator here, they rebuilt it by hand — expand each power of (s+t) the way you expand a binomial, lay all the resulting terms out on an endless two-dimensional grid, show the whole grid still adds up to a finite total, then re-add the terms along the diagonals to recognize it as the two separate time-runs multiplied together. It's like confirming that a multiplication table gives the same grand total whether you add it up row by row or diagonal by diagonal — but only after checking the entries shrink fast enough that the order of adding can't change the answer.
Analogy confidence: 86/100

## How this connects to the mass gap

Stone's theorem is the bridge from a symmetric Hamiltonian on a dense
analytic-vector core to genuine unitary time evolution `e^{itH}`, which
the spectral theorem then turns into the spectral-gap (mass-gap)
definition. The Nelson axiom retirement plan (file header) is a five-step
arc: power-series convergence → `e^{itT}` curve → closability → **Stone
reconstruction** → finite-dim test. The three Stone hypotheses on the
orbit family — isometry (s575), strong continuity (s575), and now the
**group law (s576)** — are the structural content Stone reconstruction
consumes. With all three in hand sorry-free, the remaining work toward
discharging `nelson_analytic_vector_ess_self_adjoint_axiom` is the
assembly of the self-adjoint generator from these pieces.

## What should happen next

1. **Assemble the strongly-continuous one-parameter unitary group object**
   from the three landed hypotheses (identity + isometry + strong
   continuity + group law) — the direct input to Stone reconstruction
   (Nelson Step 5 → Step 4 closure).
2. **Promote `closedOp_mem_graph_of_seq_tendsto`** to
   `UnboundedOperator/Basic.lean` (its docstring TODO — general, not
   orbit-specific).
3. **Charter Layer 7** remains the honest path for
   `horizontalLift_exists_unconditional`: re-type the bundle's tangent
   data over a smooth atlas and apply `exists_isMIntegralCurveAt_of_contMDiffAt`.
   A multi-session build; do not pool-fish the companion meanwhile.
4. The open-sorry pool is otherwise dry of tractable targets
   (SheafOfSorries ×5 opaque-Prop on the AVOID list; LCQFT YM-hard;
   LatticeLimit needs Balaban). Default to `make build-queue` charter
   construction, as this session did.

## Sorry status changes

- Open sorrys: **11 → 11** (unchanged — no open sorry was closed this
  session; the #1 target was classified blocked, sorry preserved).
- Done (genuine sorry-free declarations): **+6** new in-house lemmas
  (the group-law arc). Headline `done` increments via the proof-kind
  classifier at session boundary.
- `horizontalLift_exists_unconditional`: attempt #2 logged (POSTMORTEM,
  genuinely-blocked, named Layer-7 referent).

## Session audit

- New sorry-free declarations: 6 (group law: 2 Batch A + 4 Batch B).
- Open sorrys: 11 (unchanged); Stuck: 3 (permanent admissions, preserved).
- Commits: `6281ee512` (Batch A), `427e451e7` (Batch B / group law).
- Files modified: 1 (`AnalyticVector.lean`); +307 lines.
- Full build: 8557 jobs, 0 errors, 6 linters pass.
- Sub-agents: 1 recon workflow (3 agents), 1 worktree proof-builder
  (group law) — all Opus, worktree-isolated.
- #1 target verdict: genuinely-blocked (charter Layer 7), companion preserved.
