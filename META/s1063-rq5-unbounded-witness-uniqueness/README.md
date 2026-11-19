# RQ-5 evidence: the forward-tube tie pins its witness with no growth bound

Session 1062 loop, wave 3, task `claude-rq5-unbounded-witness-uniqueness-2026-11-19`, Claude Code worker (Opus 5.5).
META evidence only. No in-tree statement changes, no axiom is retired or relabelled, and no public count moves.

**Decision this informs:** `s919-degenerate-restatement-queue` (open, session 919), item **RQ-5**
(`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5): restate `WightmanForwardTubeProperty` so that `F` is
tied to the theory. This package does not decide it.

**What it extends:** `META/s1062-rq5-forward-tube-tie/`. The candidate `ForwardTubeTieCandidate` and its witness
predicate `TieWitness` are a worker's proposal for RQ-5 from that package, **not Mischa's RQ-5 text**. A
`TieWitness qft α β f g F` is an `F : ℂ⁴ → ℂ` that is analytic on the tube
`cptTube = {ζ | 0 < Im ζ₀ ∧ lorentzInner (Im ζ) (Im ζ) < 0}`, continuous on `closure cptTube`, and equal at every real
point `x` to `⟨φ_α(f)Ω, U(x,1) φ_β(g)Ω⟩ − ⟨φ_α(f)Ω, Ω⟩⟨Ω, φ_β(g)Ω⟩`.

## Correction to the session 1062 README

`META/s1062-rq5-forward-tube-tie/README.md`, lines 89-92, lists as not proved:

> Uniqueness of unbounded witnesses. Classically it follows from the Schwarz reflection principle on each line.
> Mathlib has no reflection principle, and Phragmén–Lindelöf needs a growth bound. So for the zero field, the
> unbounded candidate is shown to force `F = 0` only on `ℝ⁴` (the edge), not inside the tube.

The tree already had what was needed. `FreeScalarLocalityDomainExtension.eqOn_closedFutureTube_of_real`
(`PhysProof/Physics/QFT/FreeField/FreeScalarLocalityDomainExtension.lean:272`, written in `d0b9d7d88` on 2026-10-26,
root-imported since `873f94ee9` on 2026-11-01, pure kernel) proves: two functions continuous on the closed future
tube, complex differentiable on the open one and equal at every real point are equal on the closed tube. It asks for
no bound. On each complex line `w ↦ Re z + w Im z` it glues the difference of the two functions to `0` across the real
axis (`RealCenteredBallGluing.upper_boundary_unique`, which uses the Morera-type gluing
`RealAxisGluing.analyticOnNhd_glue` in place of a reflection principle) and then applies the identity theorem.

The s1062 package missed it because that theorem is stated for `FreeScalarFutureTubeCorrelation.futureTube`
(`{z | ‖Im z⃗‖ < Im z₀}`, Euclidean spatial norm), while the candidate uses the literal tube `cptTube`. The two are the
same set (`cptTube_eq_futureTube` below). So the limitation is closed: unbounded witnesses are unique on the whole
closed tube, and every zero-field witness vanishes there. The other limitations of the s1062 README stand.

## What is proved

The file is `ForwardTubeEdgeUniqueness.lean`. Every theorem is sorry-free with closure
`[propext, Classical.choice, Quot.sound]`, checked by its `assert_pure_kernel` guards and `#print axioms`.

| Declaration | Statement |
|---|---|
| `cptTube_eq_futureTube` | `cptTube = FreeScalarFutureTubeCorrelation.futureTube`. |
| `closure_cptTube_eq` | `closure cptTube = FreeScalarFutureTubeCorrelation.closedFutureTube`. |
| `eqOn_closure_of_real_of_differentiableOn` | `F₁, F₂` complex differentiable on `cptTube`, continuous on `closure cptTube`, equal at every `realPoint x` ⟹ `EqOn F₁ F₂ (closure cptTube)`. No bound. |
| `eqOn_closure_of_real_unbounded` | The same with `AnalyticOn ℂ` on `cptTube` (the form `TieWitness` uses). No bound. |
| `eq_at_real_of_eq_off_point`, `eqOn_closure_of_real_off_point` | Agreement at every real point except one `x₀` already suffices, since continuity on the closure fills in `x₀`. |
| `TieWitness.eqOn_unbounded` | For every `WightmanTheory qft` and all `α, β, f, g`: any two `TieWitness qft α β f g` agree on `closure cptTube`. This drops both bound hypotheses of s1062's `TieWitness.eqOn_of_bounded`. |
| `zeroField_witness_zero` | Every witness for `zeroField qft` vanishes on `closure cptTube`. s1062 had this on `ℝ⁴` for all witnesses (`zeroField_witness_edge_zero`) and on the closed tube only for bounded ones. |
| `zeroField_witness_ne_s919_value` | No zero-field witness takes the s919 value `‖Ω‖² = 1` at any point of `closure cptTube`, the open tube included. |
| `free_witness_eq_correlation` | On `freeScalarField m hm`, every witness equals `correlation m hm (φ(f)Ω) (φ(g)Ω)` on `closure cptTube`. s1062 had this for bounded witnesses (`free_bounded_witness_eq_correlation`). |
| `free_witness_norm_le` | Every free-field witness satisfies `‖F z‖ ≤ ‖φ(f)Ω‖ ‖φ(g)Ω‖` on `closure cptTube`, the bound of `ForwardTubeTieBounded`, without assuming it. Free field only. |
| `freeScalarField_tie_unique` | For all `f, g` the free tie has a witness, and every witness agrees with it on `closure cptTube`. |

What this means for RQ-5: in the candidate restatement, the analytic function is fixed on the closed tube by its real
boundary values alone, bounded or not. For the zero-field theory every witness is `0` there, so the s919 constant
`‖Ω‖² = 1` is not the value of any witness at any point of the closed tube. For the free field every witness is the
free correlation.

## Controls

| Control | Kind | What it shows |
|---|---|---|
| `negative_energy_wave_unique` | proved | `exp(−i z₀)` is nonzero at every point, and every function analytic on the tube, continuous on the closure and equal to `exp(−i x₀)` at real points equals it on the closed tube. |
| `negative_energy_no_bounded_continuation` | proved negation | No function analytic on the tube and continuous and bounded on the closure has boundary values `exp(−i x₀)`: it would equal `exp(−i z₀)`, which is unbounded on the tube (s1062 `negative_energy_wave_control`). |
| `positive_energy_wave_bounded` | proved (contrast) | `exp(i z₀)` continues `exp(i x₀)` with `‖·‖ ≤ 1` on the closed tube. |
| `unbounded_uniqueness_needs_closure_continuity` | proved negation | With continuity asked only on the open tube, uniqueness is false: the constant `1` and the function that is `1` where `Im z₀ = 0` and `0` elsewhere are analytic and continuous on the tube and agree on `ℝ⁴`, but differ at `(i, 0, 0, 0)`. Uniqueness form of s1062's `tie_without_closure_degenerate`. |
| `one_point_defect_control` | proved | For `F` analytic on the tube and continuous on the closure, raising its value at one real point `x₀` by `1` keeps analyticity on the tube and agreement at every other real point, but the result is not continuous on the closed tube and not equal to `F` there. |
| `controls/MutantDropClosure.lean` | must fail | The uniqueness theorem with `ContinuousOn Fᵢ (closure cptTube)` weakened to the open tube. Proved by `refine eqOn_closure_of_real_unbounded ha₁ ha₂ ?_ ?_ hb`; exit 1 with exactly the two dropped clauses `ContinuousOn F₁ (closure cptTube)`, `ContinuousOn F₂ (closure cptTube)` unsolved. |
| `controls/MutantOnePointDefect.lean` | must fail | `bumped` is the zero function with value `1` at the real origin. The mutant claims `EqOn 0 bumped (closure cptTube)` via the uniqueness theorem. Analyticity and the boundary equation at every `x ≠ 0` are discharged; exit 1 with exactly the unsolved goals `0 = 1` (the boundary equation at `x = 0`) and `ContinuousOn bumped (closure cptTube)`. |
| `controls/MutantTwins.lean` | must pass | `twin_uniqueness_with_closure` runs the drop-closure proof with the clauses restored and closes. `mutant_one_point_goals_false` proves `bumped (realPoint 0) = 1`, `¬ ContinuousOn bumped (closure cptTube)` and `¬ EqOn 0 bumped (closure cptTube)`, so both mutants fail on false claims, not on scaffolding. |

The first run of `MutantOnePointDefect.lean` failed for the wrong reason (a `Type mismatch` between the
`Fintype.decidablePiFintype` and `Classical.decEq` instances inside `Function.update`). The recorded version pins the
instance and fails only on the two false goals.

## What is not proved

* **Existence for a general `WightmanTheory`.** `TieWitness.eqOn_unbounded` is a uniqueness statement for every theory.
  A witness is proved to exist only for the free massive scalar and the zero-field theory (s1062). The general case
  still needs the joint-calculus identity `U(x,1) = ∫ exp(i q·x) dE(q)`, which the tree lacks (s1062 README).
* **Boundedness or the spectral condition.** Uniqueness does not make a witness bounded and does not encode the sign of
  the energy (`negative_energy_*`). On the free field the bound follows (`free_witness_norm_le`) because the free
  correlation is bounded; nothing here gives it for another theory. The s1062 remark stands: if the owner wants the
  restated Prop to carry W3 content, the bounded form is the stronger candidate.
* **Scope.** Nothing here concerns `smearedWightmanFunction`, tempered distributions, n-point functions, or the
  difference-variable form of the RQ-5 text. The zero-field theory is trivial (`zeroField_not_isNontrivial`).
* **No change** to `WightmanForwardTubeProperty`, `wightman_forward_tube_analyticity_axiom` or their consumers.

## Files

* `ForwardTubeEdgeUniqueness.lean`: the results and controls above.
* `upstream/ForwardTubeTieFreeField.lean`: a byte-for-byte copy of the merged
  `META/s1062-rq5-forward-tube-tie/ForwardTubeTieFreeField.lean` (sha256
  `448468b6a68f5acea8455e53f01900990411121118d63d604a2bbe701cc879a6`, the value in the s1062 receipt). The worker
  worktree is sparse and the single-file checker can only import files inside it, so the copy is compiled with
  `--olean` and imported as `META.«s1063-rq5-unbounded-witness-uniqueness».upstream.ForwardTubeTieFreeField`. All
  definitions (`cptTube`, `TieWitness`, `zeroField`, …) are therefore the s1062 ones, in the same namespace
  `PhysProof.ForwardTubeTie`. Its module docstring still names its original location.
* `controls/`: the two must-fail mutants and the must-pass twins.

## Reproduce

```
CHECK=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh
D=META/s1063-rq5-unbounded-witness-uniqueness
sha256sum $D/upstream/ForwardTubeTieFreeField.lean          # 448468b6…cc879a6
$CHECK <worktree> $D/upstream/ForwardTubeTieFreeField.lean --olean
$CHECK <worktree> $D/ForwardTubeEdgeUniqueness.lean --olean
$CHECK <worktree> $D/controls/MutantTwins.lean              # must exit 0
$CHECK <worktree> $D/controls/MutantDropClosure.lean        # must exit 1
$CHECK <worktree> $D/controls/MutantOnePointDefect.lean     # must exit 1
```

Checked against main at `1b787c6a0`, toolchain `leanprover/lean4:v4.36.0-rc2`. This is a local single-file check;
integration is pending. No root import is proposed: the package is META, and putting it in the build would first need
the s1062 module itself in the build.
