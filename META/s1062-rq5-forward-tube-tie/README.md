# RQ-5 evidence: a forward-tube tie checked on the free field

Session 1062, task `claude-rq5-forward-tube-tie-free-field-2026-11-16`, Claude Code worker (Opus 5.5).
META evidence only. No in-tree statement changes, no axiom is retired or relabelled, and no public count moves.

**Decision this informs:** `s919-degenerate-restatement-queue` (open, session 919), item **RQ-5**
(`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5): restate `WightmanForwardTubeProperty` so that
`F` is tied to the theory.

## The problem in one paragraph

`CPTTheorem.WightmanForwardTubeProperty qft` asks for some `F : ℂ⁴ → ℂ` that is analytic on the tube
`{ζ | 0 < Im ζ₀ ∧ lorentzInner (Im ζ) (Im ζ) < 0}` and has `F 0 = ‖Ω‖²`. Nothing in it mentions `qft`'s fields or
representation, and the origin is outside the open tube. So the constant `‖Ω‖²` proves it for every theory
(s919). That is why `wightman_forward_tube_analyticity_axiom` is kept as an axiom with a "degenerate statement"
note.

## The candidate (a worker's proposal, not the owner's RQ-5 text)

`ForwardTubeTieCandidate qft`: for every pair of field components `α, β` and Schwartz functions `f, g`, there is an
`F : ℂ⁴ → ℂ` that

1. is analytic (`AnalyticOn ℂ`, all four variables) on the same literal tube `cptTube`;
2. is continuous on `closure cptTube`;
3. at every real point `x` equals `⟨φ_α(f)Ω, U(x,1) φ_β(g)Ω⟩ − ⟨φ_α(f)Ω, Ω⟩⟨Ω, φ_β(g)Ω⟩`.

`ForwardTubeTieBounded qft` also asks for `‖F z‖ ≤ ‖φ_α(f)Ω‖ ‖φ_β(g)Ω‖` on the closed tube.

This differs from the FOLLOWUPS text of RQ-5. That text asks for distributional boundary values against `f⋆g`, equal to
`qft.smearedWightmanFunction 2 ![f, g]`, in the difference variable. The candidate here works with smeared vectors and
the representation `U(x,1)`, subtracts the vacuum term, and makes a pointwise statement. It says nothing about
tempered distributions.

## What is proved

The file is `ForwardTubeTieFreeField.lean`. Every theorem is sorry-free and has closure
`[propext, Classical.choice, Quot.sound]`, which its `assert_pure_kernel` guards check.

On the repo's free massive scalar `freeScalarField m hm`:

| Declaration | Statement |
|---|---|
| `correlation_analyticOn` | `FreeScalarFutureTubeCorrelation.correlation m hm u v` is analytic in all four variables on `cptTube`, for all vectors `u, v`. |
| `freeScalarField_tie` | `ForwardTubeTieCandidate (freeScalarField m hm)` with `F := correlation m hm (φ(f)Ω) (φ(g)Ω)`. |
| `freeScalarField_tieBounded` | The bounded variant holds. |
| `free_bounded_witness_eq_correlation` | Every bounded witness equals that correlation on the whole closed tube. |
| `free_connected_not_constant` | For some `f`, the connected function is `≠ 0` at `x = 0`, tends to `0` at spatial infinity, and is not constant. |

For every `WightmanTheory`:

| Declaration | Statement |
|---|---|
| `TieWitness.tendsto_boundary`, `.tendsto_time_approach` | Clause 3 is a true boundary value: real points are in `closure cptTube` and not in `cptTube`, and `F` tends to the connected function from inside the tube. |
| `eqOn_of_bounded`, `TieWitness.eqOn_of_bounded` | Two bounded functions that are analytic on the tube, continuous on its closure and equal on `ℝ⁴` agree on the closed tube. |

The analyticity step uses the fact that the polarized free correlation is four `ForwardConeLaplace.coneLaplace`
transforms. Each is a transform of a scalar spectral measure restricted to the massive band, so that module's
hand-built power series applies. `FreeScalarFutureTubeCorrelation` itself proves complex differentiability and
analyticity along complex lines, and says it asserts no several-variable power-series certificate.

The uniqueness step works on one complex line at a time. Each tube point `z` lies on the line `w ↦ Re z + w·Im z`.
The upper half-plane of that line lies in the tube, and its real axis lies in `ℝ⁴`. After a rotation, Mathlib's
`PhragmenLindelof.right_half_plane_of_bounded_on_real` shows that the bounded difference of the two functions vanishes
on that line.

## Controls

| Control | Kind | What it shows |
|---|---|---|
| `s919_constant_separates` | proved | On the free theory, the s919 constant proves `WightmanForwardTubeProperty`, is analytic on the tube and continuous on the closure, and is **not** a witness. Only clause 3 excludes it. |
| `free_constant_fails` | proved negation | No constant is a witness on the free theory. |
| `free_tie_witness_not_constant_on_tube` | proved negation | No witness on the free theory is constant on the open tube. |
| `tie_without_closure_degenerate` | proved | If continuity is asked only on the open tube, every theory has a witness that is `0` on the tube. The closure clause is load-bearing. |
| `zeroField_witness_edge_zero` | proved | `zeroField qft` (every field set to `0`) is a `WightmanTheory`. Every witness for it vanishes on `ℝ⁴` and tends to `0` there from inside the tube. |
| `zeroField_bounded_witness_zero` | proved | Every bounded witness for the zero field vanishes on the whole closed tube, for any bound `M`. |
| `zeroField_s919_constant_fails` | proved negation | The s919 constant is not a zero-field witness. |
| `eqOn_needs_boundary_agreement` | proved negation | Without agreement on `ℝ⁴`, uniqueness fails (the constants `0` and `1`). |
| `negative_energy_wave_control` | proved | `exp(−i z₀)` is analytic on the tube and continuous, but unbounded on the tube. The regularity clauses do not see the sign of the energy; the bound does. |
| `controls/MutantConstantWitness.lean` | must fail | Mutant 1 claims that the s919 constant is a free-theory witness: the regularity clauses close and `1 = connectedTwoPoint … x` is left unsolved. Mutant 2, the same claim on the zero field, reduces to `False`. |

## What is not proved

* **General `WightmanTheory`.** Proving the candidate for every Wightman theory needs the joint-calculus identity
  `U(x,1) = ∫ exp(i q·x) dE(q)` for the theory's joint spectral measure. `WightmanTheory` ties `E` to the generators
  only componentwise, and no such lemma exists in the tree. Classically both the candidate and its bounded variant hold
  for every Wightman theory: for each pair of vectors the spectral condition gives a finite measure carried by the cone.
  The sign convention matches: the Stone generator is `lim (U(t)x − x)/(it)`, so `U(x) = exp(i Σ x_μ P_μ)` with
  spectrum in `V̄⁺`, and that is the future tube `cptTube`.
* **Uniqueness of unbounded witnesses.** Classically it follows from the Schwarz reflection principle on each line.
  Mathlib has no reflection principle, and Phragmén–Lindelöf needs a growth bound. So for the zero field, the
  unbounded candidate is shown to force `F = 0` only on `ℝ⁴` (the edge), not inside the tube. Bounded witnesses vanish
  everywhere on the closed tube.
* **The unbounded candidate does not encode the sign of the energy** (`negative_energy_wave_control`). If the owner
  wants the restated Prop to carry W3 content, the bounded form is the better candidate.
* **Scope.** Nothing here concerns `smearedWightmanFunction`, tempered distributions, n-point functions, or the
  difference-variable form of RQ-5. The free field is one model, and the zero-field theory is trivial
  (`zeroField_not_isNontrivial`).
* **No change to `WightmanForwardTubeProperty`,** `wightman_forward_tube_analyticity_axiom` or their consumers. The
  candidate is a replacement shape, not a strengthening: its witnesses need not satisfy `F 0 = ‖Ω‖²`.

## Reproduce

```
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-rq5-forward-tube-tie/ForwardTubeTieFreeField.lean
/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh <worktree> META/s1062-rq5-forward-tube-tie/controls/MutantConstantWitness.lean   # must exit 1
```

Both files were checked against main at `d1e7780fc`, toolchain `leanprover/lean4:v4.36.0-rc2`. This was a local
single-file check; integration is pending. If the integrator wants the module in the build, a suggested path is
`PhysProof/Physics/QFT/FreeField/ForwardTubeTieFreeField.lean`, which needs a claim on that path.
