# Session 039 — 2026-03-16

## Goal
Prove the two remaining regularity sorry's in `time_translation_implies_energy_conservation` (Noether.lean), making energy conservation fully formal for autonomous Lagrangians.

## What we proved

### `time_translation_implies_energy_conservation` (Noether.lean) — SORRY-FREE THEOREM
**For an autonomous C² Lagrangian L(q, q̇) and a C² trajectory q(t) satisfying the Euler-Lagrange equations, the energy E = p·q̇ − L is conserved: dE/dt = 0.**

The algebraic core (Euler-Lagrange cancellation) was already proven in session ~30. This session proved the two remaining regularity assumptions:

**Sorry 1 — Momentum differentiability**: `HasDerivAt p dp t` where `p(s) = ∂L/∂q̇(q(s), q̇(s))`.

Strategy: Express `p(s) = fderiv ℝ Φ (q(s), v(s)) (0,1)` where `Φ = uncurry L.toFun`, then use `contDiff_succ_iff_fderiv_apply` (from `ContDiff.FiniteDimension`) to extract differentiability of the directional derivative map from C² smoothness, and compose with the differentiable curve `(q, v)`.

**Sorry 2 — Chain rule for L along trajectory**: `HasDerivAt (fun s => L(q(s), v(s))) (∂L/∂q · v(t) + p(t) · a) t`.

Strategy: Apply `hasDerivAt_pair_comp` (new helper) which decomposes the total derivative of a two-variable function along a curve into partial derivatives times component velocities.

### New infrastructure (reusable helpers)
- **`fderiv_pair_apply`** (~20 lines): Partial derivative decomposition `fderiv F (x,y) (h,k) = ∂₁F·h + ∂₂F·k` via `inl`/`inr` injection maps and the chain rule.
- **`hasDerivAt_pair_comp`** (~10 lines): Chain rule for `d/dt F(f(t), g(t))` = `∂₁F·f'(t) + ∂₂F·g'(t)`.

Both helpers are general-purpose and reusable for any two-variable chain rule argument in the project.

Added `hL : ContDiff ℝ 2 (Function.uncurry L.toFun)` as a new hypothesis to the theorem.

## What we advanced but didn't complete
Nothing — both sorry targets were fully resolved.

## Formalization insights
Lean4's higher-order unification cannot decompose `Prod.mk (f t) (g t)` back into `(fun s => (f s, g s)) t`. When `HasFDerivAt.comp_hasDerivAt` needs the point in `hl` to match `f x` from `hf`, it fails because `(f t, g t)` beta-reduces and Lean can't reverse-engineer the original lambda. The fix: named implicit arguments `(f := fg) (x := t)` that explicitly tell Lean the decomposition. This is a general gotcha for any chain rule argument involving product types in Lean4/Mathlib.

Also: `ContDiff.differentiable` now takes `(hn : n ≠ 0)` where `n : WithTop ℕ∞` (not `ℕ∞`), reflecting Mathlib's recent analyticity refactor. Use `NeZero.ne 2` instead of `le_rfl` or `by norm_num`.

## In plain language
Imagine a wind-up toy whose gears are built exactly the same at every instant — its rulebook never once mentions what time it is. This session proves that whenever the rulebook is that time-blind, a particular running tally (the energy, bookkept as momentum-times-speed minus the rulebook's own value) holds perfectly steady as the toy runs, its rate of change pinned to exactly zero. The finicky part finished here was confirming that the tally's moving parts vary smoothly enough for 'rate of change' to even be defined — like checking a bank balance never leaps between transactions, so you can honestly certify the ledger stays flat.
Analogy confidence: 80/100

## How this connects to the mass gap
Noether's theorem is the bridge between symmetry and physics. Energy conservation — the specific instance we proved — comes from time-translation invariance of the Lagrangian. In Yang-Mills theory, gauge invariance (a much richer symmetry) produces conserved color charges via the same mechanism. The quantum version (Ward identities) constrains the structure of the quantum theory. A formally verified Noether theorem for classical mechanics is the foundation: if we can prove symmetry → conservation in the classical limit, we have the template for the quantum version that constrains the mass gap.

## It from Bit
Energy conservation is the universe's most fundamental bookkeeping rule: the total never changes, it just moves between accounts. The "bit" is the derivative dE/dt — a single number that must be exactly zero. The "it" is the entire Lagrangian dynamics. Today we proved that one bit of information (dE/dt = 0) is a necessary consequence of one structural property (L has no explicit time dependence). Wheeler would say: the symmetry IS the bit, and the conservation law IS the it.

## Files modified
- `PhysProof/Physics/Classical/Noether.lean` — proved `time_translation_implies_energy_conservation` (sorry-free), added `fderiv_pair_apply` and `hasDerivAt_pair_comp` helpers, added `hL : ContDiff ℝ 2` hypothesis.

## Sorry status changes
- `theorem time_translation_implies_energy_conservation` → done (was open, 2 sorry tokens). Noether.lean now has 1 sorry remaining (`noether_conservation` — the general theorem).

## What worked / what didn't
- **Worked**: `HasFDerivAt.comp x hFd (hasFDerivAt_prodMk_left (𝕜 := ℝ) x y)` — explicit `𝕜 := ℝ` annotation needed for `hasFDerivAt_prodMk_left` to resolve the field parameter
- **Worked**: Named implicit args `(f := fg) (x := t)` to force correct higher-order unification in `comp_hasDerivAt`
- **Worked**: `contDiff_succ_iff_fderiv_apply` to extract directional derivative differentiability from C² — much cleaner than manually decomposing via `fderiv` chain rules
- **Worked**: `NeZero.ne 2` for the `(2 : WithTop ℕ∞) ≠ 0` proof
- **Didn't work**: `let fg := ...` to prevent beta-reduction — Lean 4 unfolds `let` bindings during definitional equality
- **Didn't work**: `HasFDerivAt.comp_hasDerivAt_of_eq ... rfl` — same unification issue
- **Didn't work**: `ContDiff.differentiable le_rfl` or `(by norm_num : (2 : ℕ∞) ≠ 0)` — Mathlib now uses `WithTop ℕ∞` not `ℕ∞`

## What should happen next
1. **noether_conservation** (medium): The general Noether theorem — chain rule + integration by parts using E-L
2. **hodgeStar** (hard): Define the Hodge star operator concretely — this would unblock `hodgeStar_hodgeStar` and `hodgeStar_squared_2forms_4d`
3. **TightBinding.isSelfAdjoint**: Connect UnboundedOperator.IsSelfAdjoint to matrix Hermiticity
4. **GapDetector.lean parse_bitmap**: Still blocked by `gapDetectorBitmapAST` sorry — consider writing the actual BF program
