# Session 596 — the maximal multiplication operator, and `D̄ ⊆ D_max`

## Goal

Iteration 9. Build the explicit self-adjoint realization the full-spectrum program
points at: the **maximal multiplication operator** `D_max` with `(D_max x)ₖ = λₖ xₖ`
on the maximal domain `{x ∈ ℓ² : (λₖ xₖ) ∈ ℓ²}` — define it, prove it symmetric,
that it extends the core `diagOp`, and (the analytic meat, reusing s595) that it is
a **closed** operator. Then the immediate consequence: `D̄ ⊆ D_max`.

## What we proved

New module `DiagonalOperatorMaximal.lean` (8 declarations, sorry-free, **axiom-free**):

- **`maxDomain`** — the maximal domain as a `Submodule ℂ ℓ²`:
  `{x | Memℓp (fun k => λₖ xₖ) 2}`, closed under `+`/`•` via `Memℓp.add` /
  `Memℓp.const_smul`.
- **`finiteSupp_le_maxDomain`** — the finite-support core sits inside the maximal
  domain.
- **`maxMulToFun` / `diagOpMax`** — the linear map `x ↦ (λₖ xₖ)` and the operator
  `D_max` on `maxDomain` (dense, since it contains the dense core).
- **`diagOpMax_isSymmetric`** — `D_max` is symmetric (`λₖ` real).
- **`diagOpMax_isExtension`** — `D_max` extends the core `diagOp` (they agree on the
  finite-support core).
- **`diagOpMax_isClosed`** — `D_max` is a **closed** operator. The s595
  coordinate-convergence machinery, now computing the *whole* limit graph point: if
  `(xₙ, D_max xₙ) → (a, b)`, then at each `k`, `λₖ (xₙ)ₖ → λₖ aₖ` and `→ bₖ`, so
  `bₖ = λₖ aₖ`; hence `(λₖ aₖ) = b ∈ ℓ²`, so `a ∈ maxDomain` and `D_max a = b`.
- **`closure_diagOp_le_diagOpMax`** — **`D̄ ⊆ D_max`**: `D_max` is a closed extension
  of `diagOp`, and `D̄` is the *minimal* one (`closure_isMinimal`, s592). A one-liner
  on the s592 base.

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` throughout.

## What worked / what didn't

- **Worked:** the s595 coordinate-squeeze generalized exactly as predicted. s595
  ruled out *vertical* limit pairs (`(0, y) ⇒ y = 0`); this session ran the *same*
  argument on an arbitrary limit `(a, b)` to extract `bₖ = λₖ aₖ` at every
  coordinate — and that single relation gives both `a ∈ maxDomain` (`(λₖ aₖ) = b`
  is in `ℓ²`) and `D_max a = b`. The closedness fell out of one reused engine.
- **Worked:** `Memℓp.add` / `Memℓp.const_smul` made the `maxDomain` submodule
  routine; the operator's `map_add'`/`map_smul'` are `lp.ext` + `ring`.
- **Didn't (one fix):** `finiteSupp_le_maxDomain` had a stray `SetLike.mem_coe` —
  the submodule-`≤` goal is already a membership, not a set membership.

## Proof patterns discovered

- **Closed = "the limit graph relation holds coordinatewise."** For a diagonal /
  multiplication operator, closedness is exactly: graph limits `(a, b)` satisfy
  `bₖ = λₖ aₖ` at each `k` (coordinate convergence + the graph relation + limit
  uniqueness). That one relation simultaneously certifies `a ∈ maxDomain` (the
  product is the `ℓ²` vector `b`) and the action `D_max a = b`. The s595 vertical-pair
  argument is the special case `a = 0`.
- **Minimality turns "closed extension" into "above the closure" for free.** Once
  `D_max` is a *closed* extension of the core, `D̄ ⊆ D_max` is immediate from s592's
  minimality — no new work, the abstract closure slots under the concrete operator.

## Difficulty calibration

Predicted: substantial (~180 LOC), the closedness the risky part. Actual: matched,
and the closedness was *less* risky than feared because s595 had already built and
debugged the coordinate-convergence engine — this session reused it verbatim with
the target point generalized from `(0,y)` to `(a,b)`. One `SetLike.mem_coe` fix.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VIII.3 — the
  multiplication operator on its maximal domain `{x : ∫|f|²|x|² < ∞}` (here the
  discrete `Σ λₖ²|xₖ|²`), self-adjoint, and the unique self-adjoint extension of the
  operator on a core.

## In plain language
Picture a graphic equalizer with one slider per frequency band, where band k is permanently fixed to multiply its channel by a set gain λₖ — and those gains grow without bound as you climb the bands, so not every input signal is allowed. Feeding a signal in and reading the scaled output is the operator D_max, and its 'maximal domain' is exactly the set of inputs whose output still has finite total loudness. The session proves this equalizer is 'closed': if you feed in allowed signals whose inputs and outputs both settle toward a limit, that limiting input-output pair is itself legal — no gap at the boundary — and that the smallest such device you could build from pure test tones already fits inside it.
Analogy confidence: 82/100

## How this connects to the bigger picture

This builds the concrete operator the whole s588→s596 arc has pointed at. `D̄` (the
abstract closure, s591) is now known to sit inside a *fully explicit* closed operator
`D_max` whose domain and action are written down. The full spectrum needs `D̄ = D_max`
(so that `D̄`'s resolvent is the explicit `diag(1/(λₖ − z))`); this session is the
`⊆` half, free from minimality. The remaining `D_max ⊆ D̄` is the truncation estimate
(`Σ λₖ²|xₖ|² < ∞ ⇒` the truncations of `x` converge to `(x, D_max x)` in graph norm)
— the one genuinely new summability content left before the resolvent.

## What should happen next

- **`D_max ⊆ D̄`** via truncation convergence: for `x ∈ maxDomain`, the finite
  truncations `xₙ` satisfy `(xₙ, D_max xₙ) → (x, D_max x)` in `ℓ² × ℓ²` (both
  coordinates converge by dominated convergence on `Σ|xₖ|²` and `Σ λₖ²|xₖ|²`), so the
  graph point is a limit of core points, i.e. in `Γ(D̄)`. With this session's `⊆`,
  that gives `D̄ = D_max`.
- Then **`D_max` self-adjoint** (`= D̄`, and `D̄` self-adjoint by s593) and the
  **bounded resolvent** → `σ(D̄) = closure{λₖ}`.

## Open questions

- The truncation estimate needs `Σ_{k>n} λₖ²|xₖ|² → 0` (tail of a convergent series)
  to control `‖D_max xₙ − D_max x‖`. Is that cleanest via `Memℓp`'s underlying
  `Summable` (tendsto of partial sums) or via `lp.hasSum_single`-style truncation
  (as the s584 density argument used)? Likely the latter mirrors s584 closely.

## Sorry status changes

None. 8 new sorry-free declarations; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean` (new)
- `PhysProof.lean` (aggregator import)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on all 8 declarations.
- `#print axioms`: clean (standard three).

## Activity log highlights

maxDomain submodule (Memℓp algebra) → diagOpMax + symmetric + extends → closed
(s595 coordinate squeeze, generalized to (a,b)) → D̄ ⊆ D_max by minimality → green.
