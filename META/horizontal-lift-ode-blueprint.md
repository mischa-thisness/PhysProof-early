# Horizontal-lift ODE existence — build blueprint (2026-06-18, s670)

**Goal as originally framed.** Discharge the axiom `horizontalLift_ode_existence`
(`Connection.lean:1081`) and thereby close the open sorry
`horizontalLift_exists_unconditional` (`Connection.lean:1471`).

**Origin.** Never-give-up loop run (s670): the rot detector flagged this as the
most-neglected target; the first genuine attempt (a 19-tactic brute sweep) failed
as expected; Mischa chose "start building charter Layer 4." A 3-agent read-only
recon then produced the findings below.

## Finding 1 — the target as stated is NOT honestly closeable (statement bug)

This is the load-bearing result. Over an **arbitrary topological bundle**
(`[TopologicalSpace P] [TopologicalSpace M]`, `G` a topological group) the
`_unconditional` statement is *not the genuine parallel-transport theorem*:

- `ConnectionForm.form` is valued in `LieAlgebraOf G = { coords : ℕ → ℝ }`
  (`Connection.lean:136`) — **not** a Lie algebra: no bracket, no norm, no vector
  space, no scalar action.
- `TangentData P = { basePoint : P, coords : ℕ → ℝ }` (`:143`) — coordinate-only.
- `pathVelocity_coords` (`:766`) is a `Classical.choose` projection of
  `pathVelocity_coords_property` (`:631`), whose witness can be **identically
  zero** (`⟨fun _ _ _ => 0, …⟩`). Its only real constraint is that a constant
  path has zero velocity.

Consequence: the conclusion `∀ t, ω.form.apply (σ t) (pathVelocity σ t) = 0` is
**trivially satisfiable in some models and provably out of reach in others** —
there is no derivative relating `σ` to `pathVelocity`, and no `NormedSpace` to
invoke Picard-Lindelöf. Session 252 already documented it as "provably unprovable
as a theorem in-place." **Closing it without changing types would be
vacuous/dishonest** (the exact trap the honesty rules forbid).

→ The `_unconditional` sorry over the arbitrary topological bundle should remain
an honest open marker (or be re-stated with smooth hypotheses). It is NOT a
target to "close" by tactic work.

## Finding 2 — Mathlib's ODE API (what we can actually build on)

- Banach Picard-Lindelöf: `IsPicardLindelof` + `IsPicardLindelof.exists_eq_forall_mem_Icc_hasDerivWithinAt`
  (`Mathlib/Analysis/ODE/PicardLindelof.lean:742/811`). Needs
  `[NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]`.
- C¹ ⇒ Picard-Lindelöf bridge: `IsPicardLindelof.of_contDiffAt_one` (`:687`) and
  `ContDiffAt.exists_forall_mem_closedBall_exists_eq_forall_mem_Ioo_hasDerivAt` (`:830`).
- Uniqueness (Gronwall): `ODE_solution_unique_of_mem_Icc` (`Gronwall.lean:300`) —
  needs per-time Lipschitz + (manifold) `T2Space`.
- Manifold integral curves (LOCAL only): `exists_isMIntegralCurveAt_of_contMDiffAt`
  / `…_boundaryless` (`IntegralCurve/ExistUnique.lean:62/117`). Needs the full
  tower `NormedSpace E`, `ModelWithCorners I`, `ChartedSpace H M`, `IsManifold I 1 M`,
  `CompleteSpace E`, C¹ vector field as a `TangentSpace I` section, interior /
  `BoundarylessManifold`. Local→global via `exists_isMIntegralCurve_of_isMIntegralCurveOn`
  (`UniformTime.lean:162`).
- **No** Lie-group / left-invariant-field / exp-map integral-curve API exists.

## Finding 3 — blast radius is contained

`horizontalLift_ode_existence` has exactly ONE call site, `horizontalLift_exists`
(`:1446`), which underpins `parallelTransport`/`holonomy`/`holonomyGroup` — ALL
inside `Connection.lean`. The 6 importers (Curvature, GaugeTransformation,
AssociatedBundle, GaugeQuotient, 2 Algebra files) use only the static
`ConnectionForm` structure, never transport. Lattice "holonomy" in Targets/Physics
is a different (link-product) object. → A new smooth-hypothesis theorem in a new
file breaks nothing downstream.

## Finding 4 — doc fix

The `horizontalLift_exists_unconditional` docstring + `UPSTREAM-STRATEGY.md:52`
say "Layer 4 (~600 LOC)". The charter `YANG-MILLS-CONSTRUCTION.md:303` files the
three ODE axioms under **Layer 7**. Reconcile (fix the docstring to Layer 7, or
the charter — pick one; charter is authoritative).

## Architectural decision — Option C

| Option | Verdict |
|--------|---------|
| A. Add `SmoothManifoldWithCorners` to existing `ConnectionForm`/`PrincipalBundle` | **Reject** — ripples a typeclass refactor through ~900 LOC + 6 importers for zero downstream benefit (none touch transport). |
| B. Chart-level patch on existing trivializations | **Blocked** — `PrincipalBundle.Trivialization` (`PrincipalBundle.lean:274`) is a single GLOBAL homeomorphism; no local atlas to patch. Needs atlas data first. |
| **C. New theorem `horizontalLift_exists_smooth` in a new file** | **Take this.** Stated over a genuinely smooth model (G a normed/Banach Lie group; bundle locally `G × U`); proved from Mathlib's Picard-Lindelöf. Leaves the topological axiom + `_unconditional` marker untouched. Contained. |

## Brick sequence (Option C, new file `Geometry/FiberBundle/HorizontalLiftPicard.lean`)

1. **Smooth model fiber** — define/require the trivialised setting: `G` a
   `NormedAddCommGroup`/`NormedSpace ℝ`/`CompleteSpace` (or finite-dim Lie group),
   horizontal-lift field as a C¹ map. (~80 LOC)
2. **Chart-local existence** — the lift field is C¹ ⇒ `IsPicardLindelof.of_contDiffAt_one`
   ⇒ `exists_eq_forall_mem_Icc_hasDerivWithinAt` gives a local solution on a
   subinterval of `[0,1]`. (~120 LOC)
3. **[0,1] compactness extension** — cover `[0,1]` by finitely many local-existence
   intervals; glue via uniqueness (`ODE_solution_unique_of_mem_Icc`). (~150 LOC)
4. **Equivariant patching** — only if/when local trivializations are added; for the
   single-global-trivialization case this is trivial. (~100 LOC, deferred)
5. **Package** as `horizontalLift_exists_smooth` and (optionally) a bridge that
   discharges `horizontalLift_ode_existence` *under the smooth hypotheses*. (~50 LOC)

**Smallest brick that typechecks today (no axiom):** the constant-path special
case — for constant `γ`, the explicit witness (`parallelTransport_const_loop`,
`Connection.lean:1637`) closes the existence with zero axioms. Verify it is not
already redundant before shipping as `horizontalLift_exists_const_unconditional`.

## Honest status

This is genuine multi-session work. The s670 contribution: the first real attempt
(brute sweep), and this blueprint — which corrected the framing (the topological
`_unconditional` is mis-stated, not merely hard) and located the contained,
buildable Option-C path. The 11-line topological sorry stays an honest open marker;
the real theorem gets built honestly next to it.
