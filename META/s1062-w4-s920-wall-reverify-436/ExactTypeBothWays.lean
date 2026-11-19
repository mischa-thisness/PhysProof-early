import «META».«s1062-w4-s920-wall-reverify-436».verbatim.Wightman_massGap_implies_OS_massGap.WallRun
import «META».«s1062-w4-s920-wall-reverify-436».verbatim.haagKastler_is_lcqft_on_minkowski_unconditional.P1b_typematch
import «META».«s1062-w4-s920-wall-reverify-436».verbatim.self_verification_chain.SVCStatement
import «META».«s1062-w4-s920-wall-reverify-436».verbatim.latticeGapSurvivesContinuumLimit_unconditional.P1_live_statement
import «META».«s1062-w4-s920-wall-reverify-436».verbatim.uv_stability.uv_wall_check

/-!
# s1062: the five degenerate s920 walls, exact live types, both ways, on Lean 4.36

META evidence for the open decision `s920-statement-finding-walls-open-count`
(`JOURNAL/continuity/d2671882-b852-493a-9557-9cd1deafe4d0.json`). s920 (Lean `v4.30.0-rc1`)
classified five open sorrys as PROVABLE_AS_STATED_DEGENERATE. This file re-checks that verdict
on `v4.36.0-rc2`, against main's build, using the s920 witness constants themselves: it imports
the byte-identical copies under `verbatim/` (sha256 equal to `META/s920-wall-reverify/`), so
nothing here is a restatement.

Pairs (wall `W`, s920 witness `D`):

| wall `W` (open sorry) | s920 witness `D` | `D`'s type in s920 |
|---|---|---|
| `Wightman_massGap_implies_OS_massGap` | `S920Wall.wall_provable` | `type_of% @W` |
| `haagKastler_is_lcqft_on_minkowski_unconditional` | `live_degenerate_universe_poly` | by hand |
| `self_verification_chain` | `S920.SVC.svc_as_stated_echo` | `type_of% @W` |
| `latticeGapSurvivesContinuumLimit_unconditional` | `S920LGSCL.live_provable` | `type_of% @W` |
| `uv_stability` | `S920UV.uv_stability_provable_as_stated` | `type_of% @W` |

The HK wall lives in `PhysProof.LCQFT`, `self_verification_chain` in `PhysProof.Metatheory`,
`uv_stability` in `PhysProof.Constructive`, the other two in `PhysProof`.

## What is checked (no new declaration: every item is a `run_cmd`, an `example` or a print)

1. Meta level, per pair. `W` is still a `theorem` whose axiom closure contains `sorryAx` (the
   wall is still open); `D`'s closure has no `sorryAx`; `D`'s closure is contained in `W`'s
   closure minus `sorryAx` (so landing `D` would remove `sorryAx` and add nothing, which is
   why landing it would move the open count without adding mathematics); same number of
   universe parameters; after renaming `D`'s universe parameters to `W`'s, the stored types
   are alpha-equivalent (`Expr ==`) and definitionally equal (`Meta.isDefEq`). The build
   fails if any of these fails.
2. A checker self-test: a deliberately mismatched pair (the uv witness against the lattice
   wall) must be reported different at both levels.
3. Term level, direction 1: `example : type_of% @W := @D` (the degenerate witness proves the
   exact live type). Direction 2: `example : type_of% @D := @W` (the live wall inhabits the
   witness's type, so neither is a strict weakening of the other).
4. `#print axioms` for each wall and each witness (outputs recorded in `receipt.json`).

## What this does not show

* For four witnesses `D`'s type was written as `type_of% @W`, so check 1's type equality holds
  by construction once `D` elaborates. What carries the weight there is that the s920 proof
  term still elaborates, on the current toolchain, against the current `W`. The HK witness's
  type was transcribed by hand in s920, so for that pair check 1 is an independent fidelity
  check.
* Nothing here says the walls are false, or that a non-degenerate restatement exists or is
  provable. The two choice-dependent walls (the horizontal-lift pair) and the area-law target
  are not in this file (see `Successors.lean` and `AreaLawControls.lean`).
* Nothing is landed, restated, retired or relabelled. Every `D` proves only a degenerate
  reading and must not replace a `sorry`.
-/

open Lean Meta Elab Command in
run_cmd do
  let pairs : List (Name × Name) := [
    (``PhysProof.Wightman_massGap_implies_OS_massGap, ``S920Wall.wall_provable),
    (``PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional,
      ``live_degenerate_universe_poly),
    (``PhysProof.Metatheory.self_verification_chain, ``S920.SVC.svc_as_stated_echo),
    (``PhysProof.latticeGapSurvivesContinuumLimit_unconditional, ``S920LGSCL.live_provable),
    (``PhysProof.Constructive.uv_stability, ``S920UV.uv_stability_provable_as_stated)]
  for (w, d) in pairs do
    let cw ← getConstInfo w
    let cd ← getConstInfo d
    unless cw matches .thmInfo _ do
      throwError "{w} is no longer a theorem"
    unless cd matches .thmInfo _ do
      throwError "{d} is not a theorem"
    let axW ← collectAxioms w
    let axD ← collectAxioms d
    unless axW.contains ``sorryAx do
      throwError "{w} no longer depends on sorryAx: the wall is closed or restated"
    if axD.contains ``sorryAx then
      throwError "{d} depends on sorryAx"
    let extra := axD.filter (fun a => !axW.contains a)
    unless extra.isEmpty do
      throwError "{d} uses axioms outside the wall's closure: {extra}"
    let sameClosure := (axW.filter (· != ``sorryAx)).all axD.contains
    unless cw.levelParams.length == cd.levelParams.length do
      throwError "{w} / {d}: universe parameter counts differ"
    let td := cd.type.instantiateLevelParams cd.levelParams (cw.levelParams.map Level.param)
    let alpha := cw.type == td
    let defeq ← liftTermElabM <| Meta.isDefEq cw.type td
    unless alpha && defeq do
      throwError "{w} / {d}: types differ (alpha-equivalent: {alpha}, defeq: {defeq})"
    logInfo m!"OK {w} [theorem, sorryAx in closure, universes {cw.levelParams}] vs {d}: \
      alpha-equivalent, defeq; witness closure {axD.qsort Name.lt}; \
      equals wall closure minus sorryAx: {sameClosure}"

-- Checker self-test (negative control): a mismatched pair must be reported different.
open Lean Meta Elab Command in
run_cmd do
  let cw ← getConstInfo ``PhysProof.latticeGapSurvivesContinuumLimit_unconditional
  let cd ← getConstInfo ``S920UV.uv_stability_provable_as_stated
  let alpha := cw.type == cd.type
  let defeq ← liftTermElabM <| Meta.isDefEq cw.type cd.type
  if alpha || defeq then
    throwError "checker self-test FAILED: mismatched pair reported equal"
  logInfo m!"self-test OK: mismatched pair reported different \
    (alpha-equivalent: {alpha}, defeq: {defeq})"

/-! ## Term level, direction 1: the s920 witness proves the exact live type -/

universe u v

example : type_of% @PhysProof.Wightman_massGap_implies_OS_massGap.{u, v} :=
  @S920Wall.wall_provable.{u, v}
example : type_of% @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional.{u} :=
  @live_degenerate_universe_poly.{u}
example : type_of% @PhysProof.Metatheory.self_verification_chain :=
  @S920.SVC.svc_as_stated_echo
example : type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u} :=
  @S920LGSCL.live_provable.{u}
example : type_of% @PhysProof.Constructive.uv_stability :=
  @S920UV.uv_stability_provable_as_stated

/-! ## Term level, direction 2: the live wall inhabits the witness's type -/

example : type_of% @S920Wall.wall_provable.{u, v} :=
  @PhysProof.Wightman_massGap_implies_OS_massGap.{u, v}
example : type_of% @live_degenerate_universe_poly.{u} :=
  @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional.{u}
example : type_of% @S920.SVC.svc_as_stated_echo :=
  @PhysProof.Metatheory.self_verification_chain
example : type_of% @S920LGSCL.live_provable.{u} :=
  @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u}
example : type_of% @S920UV.uv_stability_provable_as_stated :=
  @PhysProof.Constructive.uv_stability

/-! ## The s920 exact characterisations, re-checked on this toolchain -/

#check @S920Wall.wall_conclusion_iff
#check @S920LGSCL.live_iff_exists_pos
#check @S920UV.uv_live_iff_true
#check @S920.SVC.svc_iff_true

/-! ## Closures on v4.36.0-rc2 -/

#print axioms PhysProof.Wightman_massGap_implies_OS_massGap
#print axioms S920Wall.wall_provable
#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional
#print axioms live_degenerate_universe_poly
#print axioms PhysProof.Metatheory.self_verification_chain
#print axioms S920.SVC.svc_as_stated_echo
#print axioms PhysProof.latticeGapSurvivesContinuumLimit_unconditional
#print axioms S920LGSCL.live_provable
#print axioms PhysProof.Constructive.uv_stability
#print axioms S920UV.uv_stability_provable_as_stated
