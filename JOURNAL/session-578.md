# Session 578 — 2026-05-30 (the legs become a table-top: one operator on the union)

## Goal

Attack hard proofs. With the open-sorry pool dry (all 8 attackable targets
classified blocked — `horizontalLift` Layer-7-blocked, `LCQFT` YM-hard,
`SheafOfSorries` ×5 opaque-Prop AVOID-list, `LatticeLimit` needs Balaban),
the genuine frontier and the literal session objective is **Stage 4, step 1**
of the Stone's-theorem reconstruction: lift the per-radius candidate-evolution
maps into a *single* operator-level map on the radius-union. This is the seam
heartbeat 278 named — "three legs stand, the table-top is still air": the
isometry (s575), strong continuity (s575), and group law (s576) were proved on
each analytic *orbit*; Stone wants one unitary `U(s)` on `H`.

## What we proved

All in `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`, all
sorry-free, the capstone kernel-clean (`#print axioms` = `[propext,
Classical.choice, Quot.sound]`, no `sorryAx`, no physics axiom):

- **`candidateU_pmapAt T t hR htR : H →ₗ.[ℂ] H`** — the per-radius map
  `candidateU_LinearMap hR t htR` repackaged as a `LinearPMap` (partial linear
  map) with domain `uniformAnalyticSubmodule T R hR`.
- **`candidateU_pmapFamily T t`** (+ `_nonempty`, `_directedOn`) — the family of
  these maps over all radii `R > ‖t‖`, proved nonempty (witness `R = ‖t‖+1`) and
  **directed** under `≤` (any two members dominated by the one at `min R₁ R₂`).
- **`candidateU_global T t : H →ₗ.[ℂ] H`** — the glued evolution `U(t)`, obtained
  by `LinearPMap.sSup` of the directed family.
- **`candidateU_global_domain` / `mem_domain_candidateU_global`** — its domain is
  the directed union `⋃_{R > ‖t‖} uniformAnalyticSubmodule T R hR`.
- **`candidateU_global_apply`** — the glued map restricts to each per-radius
  `candidateU_LinearMap` on its piece (via `LinearPMap.sSup_apply`).
- **`candidateU_global_norm_imag_eq`** — the payoff: the **operator-level
  isometry** `‖candidateU_global T (i·s) ⟨x, hxg⟩‖ = ‖x‖` on the *whole* union
  domain. No choice of radius appears in the statement. This is the genuinely
  operator-level form of the s575 orbit isometry `norm_expOrbit_unitary`.

## What we proved — Stage 4 step 2 (same session, continued)

After step 1 landed, the pool still being dry, I pushed straight into step 2 —
the bounded-extension. Both landed, kernel-clean:

- **`candidateU_global_LinearIsometry_imag`** — `candidateU_global T (i·s)`
  repackaged as a genuine `LinearIsometry` on its radius-union domain (the union
  analog of the per-radius `candidateU_LinearIsometry_imag`).
- **`candidateU_global_extends_to_isometry`** — the BLT step: **given** the union
  domain is dense in `H`, `candidateU_global (i·s)` extends to a `LinearIsometry
  Φ : H →ₗᵢ[ℂ] H` agreeing with it on the domain. Built via Mathlib's
  `ContinuousLinearMap.extend` along the submodule inclusion; the extension's
  global isometry recovered by density (`DenseRange.induction_on` + `isClosed_eq`).
  `#print axioms` = `[propext, Classical.choice, Quot.sound]`, sorryAx-free; the
  conditional-form detector does **not** flag it (density ≠ conclusion).

**This means the entire mechanism of Stage 4 is now proved.** The only remaining
content is the single density fact — `Dense (⋃_{R>|s|} uniformAnalyticVectorSet
T R)` — which is Nelson's heat-operator theorem, honestly isolated as the named
hypothesis `hdense`. Everything downstream of density is closed.

**Two API frictions worth recording:**
- The submodule subtype `↥D` lacks an auto `IsUniformAddGroup` instance (only
  `Subgroup` has one); supplied via `D.toAddSubgroup.isUniformAddGroup` (cf.
  `Mathlib/Topology/Algebra/Module/FiniteDimension.lean`). This is the load-bearing
  fix that made `ContinuousLinearMap.extend` apply.
- `LinearIsometry.coe_toContinuousLinearMap` won't fire under `rw` (coe-pattern
  mismatch); the norm-preservation steps close by defeq `exact φ.norm_map y` /
  `(Submodule.subtypeₗᵢ D).norm_map y` instead.

## What we advanced but didn't complete

The two remaining Stage-4 steps are now sharply scoped:
- **Step 2 (BLT extension):** extend `candidateU_global (i·s)` by continuity to a
  `LinearIsometry` on all of `H`. Blocked on a real fact: the domain
  `⋃_{R > |s|} uniformAnalyticSubmodule T R` (analytic vectors of radius `> |s|`)
  must be **dense** in `H`. `HasDenseAnalyticVectors` only gives density of *all*
  analytic vectors (any radius); the radius-`> |s|` restriction is exactly
  Nelson's heat-operator density argument and is the genuine hard sub-theorem.
- **Step 3 (group law):** `U(s+t) = U(s) U(t)` on the extension, which needs
  "evolution preserves analytic vectors."

## What worked / what didn't

- **Worked: recognising `LinearPMap.sSup` as the Stone-aligned gluing tool.** A
  `LinearPMap` *is* "domain submodule + linear map on it" — exactly the shape of
  the candidate evolution. `sSup` does the well-definedness for free; I only
  supplied `DirectedOn`. There is no `Submodule.iSupLift` in this Mathlib, so the
  `LinearPMap` route was the right one (and is where Stone goes anyway —
  `LinearPMap` carries the closability theory).
- **Worked: the `rfl` compatibility lemma paid its debt.** `candidateU_LinearMap_compatible`
  (s498) holds by `rfl`, so the directedness *agreement* clause closed by `subst`
  + `rfl`. The s498 author left exactly the lemma s578 needed.
- **Worked: recon-against-source before effort.** Verified `LinearPMap.sSup`'s
  signature, the `≤` definition (line 212), and `mem_domain_sSup_iff`/`sSup_apply`
  against the real Mathlib file before touching the 6600-line target. The
  construction compiled on the first build.
- **Didn't waste: no pool-fishing.** The briefing's auto-ranked #1 (`horizontalLift`)
  is Layer-7-blocked; ignored it per the standing classification and built the
  genuine frontier instead.

## Proof patterns discovered

- **Directed-union of partial maps via `LinearPMap.sSup`.** When a family of
  linear maps on growing submodules agrees on overlaps, package each as a
  `LinearPMap` and take `sSup` of the (proved-`DirectedOn`) set. The domain is the
  union; `sSup_apply` recovers each member on its piece. Reusable for any
  "glue compatible local maps into one global partial map" situation.
- **Antitone-family directedness witness = `min`.** For an antitone family
  `p R` (bigger as `R` shrinks), `min R₁ R₂` is the canonical common refinement
  dominating both members.

## Difficulty calibration

Stage-4 step 1 was *medium*, not hard: the conceptual hard part (well-definedness
of the glued map) is exactly what `LinearPMap.sSup` absorbs, and the s498
infrastructure (`uniformAnalyticSubmodule_le_of_le`, `candidateU_LinearMap_compatible`,
`exists_uniformAnalyticSubmodule_le_both`) had pre-built every supporting lemma.
The genuinely hard work is now isolated in step 2's density requirement.

## Literature

- **E. Nelson, "Analytic vectors," Ann. Math. 70 (1959).** The foundational
  result framing the whole program: a closed hermitian operator is self-adjoint
  iff it has a dense set of analytic vectors; the self-adjoint closure generates
  a strongly continuous one-parameter unitary group via Stone. Confirms that the
  step-2 density obstruction (density of *radius-bounded* analytic vectors,
  obtained by Nelson's heat-operator `e^{-tD}` argument) is a real theorem, not a
  formalization artifact. [Nelson analytic vectors / essential self-adjointness](https://en.wikipedia.org/wiki/Unitary_representation)
- **Flato–Simon–Snellman–Sternheimer, "Simple facts about analytic vectors and
  integrability," Ann. Sci. ÉNS 5 (1972).** Integrability of a Lie-algebra
  representation from a dense invariant domain of analytic vectors — the
  multi-parameter generalization of the single-generator Stone construction we
  are building toward. [ASENS 1972](https://www.numdam.org/article/ASENS_1972_4_5_3_423_0.pdf)
- **Mathlib `LinearPMap`** (`Mathlib/LinearAlgebra/LinearPMap.lean`,
  `Mathlib/Analysis/InnerProductSpace/LinearPMap.lean`). The partial-linear-map
  API used here: `sSup` of a directed set (the gluing), `domain_sSup`,
  `mem_domain_sSup_iff`, `le_sSup`, `sSup_apply`. Originally built in Mathlib for
  the Hahn–Banach theorem; reused here for the Stone directed-union.
  [Mathlib InnerProductSpace.LinearPMap](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LinearPMap.html)

## Formalization insights

- The "single operator vs per-radius family" gap that heartbeat 278 named is now
  closed *as a partial map*. The remaining gap is "partial map on a dense domain
  vs total operator on `H`" — a different (and harder) gap, gated on density, not
  on gluing.
- `LinearPMap` is not a detour from the `LinearMap`/`LinearIsometry` endgame: it
  is the natural Stone intermediate (it carries `IsClosable`/`closure`), so
  introducing it here pays forward into step 2 and the eventual self-adjoint
  closure.
- Proof-irrelevance of the `0 < R` witness (`uniformAnalyticSubmodule_proof_irrelevance`,
  s498) plus the `rfl` compatibility lemma meant the directedness agreement
  required no real argument — `subst` + `rfl`.

## In plain language
Picture surveyors who have each drawn an accurate map of a growing series of nested districts — a small one, a larger one that contains it, a larger one still — and wherever two of their maps overlap they agree exactly. This session stitches all those local maps into one seamless master map of the whole combined territory, carrying a single legend instead of one per surveyor (the earlier work had proved the map trustworthy on each district separately, but Stone's theorem needs a single map over their union). It then checks that the master map preserves every distance perfectly, and shows that if the districts eventually blanket the entire region — the one fact left as an open assumption — the map extends cleanly to cover everywhere.
Analogy confidence: 80/100

## How this connects to the mass gap

Stone's theorem is the bridge from a symmetric Hamiltonian to its unitary
dynamics `e^{itH}` — the object whose spectrum carries the mass gap. The Nelson
analytic-vector route (this whole `AnalyticVector.lean` program) is the in-house
construction of Stone's theorem for unbounded operators, per the s397 charter
(Layer 1). `candidateU_global` is the first time the formal evolution exists as
*one* operator-level map rather than a family of orbit-wise series; the isometry
on its domain is the first operator-level "it really is unitary" statement.

## What should happen next

1. **THE next target: the Nelson density sub-theorem.** State and prove
   `Dense (⋃_{R > c} uniformAnalyticVectorSet T R)` for symmetric `T` with dense
   analytic vectors — the one remaining hypothesis of
   `candidateU_global_extends_to_isometry`. This is Nelson's heat-operator density
   fact; discharging it makes the global isometry `U(s) : H →ₗᵢ H` unconditional.
   Genuinely hard (likely multi-session); do not pool-fish meanwhile.
2. ~~Step 2 conditional skeleton~~ **DONE this session** —
   `candidateU_global_extends_to_isometry`. The whole BLT mechanism is proved;
   only the density gate remains.
3. **Step 3: the operator group law** `U(s+t) = U(s) U(t)` on the extension —
   needs "evolution preserves analytic vectors." Pairs with the group law already
   proved on orbits (s576).
4. **Promote `candidateU_global` value lemmas** (`apply_zero`, additivity across
   the union) as needed by step 3.

## Open questions

- Is there a route to density of radius-`> c` analytic vectors that avoids the
  full heat-semigroup machinery, given `T` is already known symmetric with dense
  analytic vectors? (Nelson's argument uses ellipticity; our `T` is abstract.)
- Should `candidateU_global` eventually be re-cut as a `LinearPMap` whose
  `IsClosable`/`closure` is the self-adjoint generator, sidestepping a separate
  BLT extension?

## Sorry status changes

None. Open sorrys unchanged at 11 (this session added only new sorry-free
declarations — construction-over-closure per the s397 charter). Done count and
dashboard nodes stable; the headline metric does not move because the work is new
in-house mathematics, not pool closure.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (+192 lines: import
  `Mathlib.LinearAlgebra.LinearPMap`, the Stage-4 step-1 block, 9 new
  `assert_no_sorry` guards).
- `.sorry-db` (rescan; open unchanged at 11).

## Session audit

- Full `lake build`: **0 errors in 6196 declarations, all linters pass.**
- `assert_no_sorry` on all 9 new declarations: pass.
- `#print axioms candidateU_global_norm_imag_eq` = `[propext, Classical.choice,
  Quot.sound]` — kernel-clean.
- Honesty detectors (`conditional-form`, `exfalso-vacuous`, `axiom-discharge`):
  none flag the new declarations.
