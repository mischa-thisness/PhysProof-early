# Session 231 — 2026-04-17 (the universe barrier reveals itself)

## Goal

Close `bosonSym_re_inner_nonneg` at `FockSpace.lean:1097` by wiring in the
completed `IteratedTensor.lean` bridge built across sessions 221-230. The
autonomous-loop arc had concluded with "~150 lines of bounded engineering work
remaining" to close this sorry and its fermion mirror, using `symMap` lifts of
`(⨂[ℂ] (Fin n), h)` into a Hilbert space where inner-self positivity is
immediate.

**Outcome:** 0/2 targets proved. 1 genuine discovery: the bridge as designed
is blocked by a universe mismatch. The IteratedTensor infrastructure is
mathematically sound but not universe-polymorphic enough to be called from
FockSpace. Sorry count unchanged at 29 open / 658 done. Build clean.

## What we proved

Nothing new. The sorry count is unchanged.

## What we advanced but didn't complete

Drafted (and reverted) the bridge theorem
`conjGramOnPiTensor_left_symMap_bridge`:

```
(Fintype.card (Equiv.Perm (Fin n)) : ℂ) * conjGramOnPiTensor_left h ((mk').b) a
  = inner ℂ (symMap ℂ h n a) (symMap ℂ h n b)
```

The proof structure (double `PiTensorProduct.induction_on'`, base case via
`bosonGramSym_right_of_tprod_mk_smul_tprod` + `inner_symTensor_symTensor`,
inductive extension via `map_add` on both sides) is correct. The statement does
not typecheck because `symMap ℂ h n` cannot be applied when `ℂ : Type 0` and
`h : Type u_FockSpace` disagree on the universe.

The closure of `bosonSym_re_inner_nonneg` via
`AddCon.induction_on x → bridge → inner_self_nonneg → mul_nonneg_iff_of_pos_left`
is also drafted and is straightforward once the bridge typechecks.

## What worked / what didn't

- **Didn't work: assumption the bridge compiles as-is.** Sessions 221-230 built
`PhysProof/Mathlib/IteratedTensor.lean` with 27 declarations (0 sorrys) at
`universe u`, with both `𝕜 : Type u` and `h : Type u` at the same universe.
Inside that file, `iteratedTensor_examples` proved end-to-end examples with
concrete h at the same u. This demonstrated the pipeline works — but only at
matched universes.

The critical step the autonomous loop didn't actually try: **calling `symMap ℂ h n`
from a downstream file where `h` is universe-polymorphic independently of `ℂ`.**
That call forces Lean to unify `symMap`'s `u` with `0` (via `ℂ : Type 0`) AND
with `u_FockSpace` (via `h : Type u_FockSpace`). These cannot coexist, so
elaboration fails with `Application type mismatch: h : Type u is expected to
have type Type`.

- **Didn't work: avoid the universe issue by inlining.** Considered (a) adding an
`InnerProductSpace ℂ (ULift.{u} ℂ)` instance plus refactoring `TensorWithIPS` and
`iterTensorBundle` to use two universes, or (b) cloning the infrastructure inline
in FockSpace with `h` at the recursion base (so `HTensor h n = n+1 fold tensor
of h`, no ℂ at base — then `TensorProduct` naturally lives at universe u). Both
are 200-400 line changes; neither fits safely in a single session.

- **Worked: Mathlib search found the groundwork.** `ULift.module`, `ULift.module'`,
`ULift.normedSpace`, `ULift.seminormedAddCommGroup` all exist. An
`InnerProductSpace ℂ (ULift.{u} ℂ)` instance does not — that's the missing piece
for option (a).

## Proof patterns discovered

- **Pattern — same-universe traps in recursive Hilbert constructions.** When a
recursive type starts at `𝕜` (the base case) and tensors with `h` at each step,
the entire recursion is stuck at one universe. If you want to apply the
construction where `h` is at a larger universe than `𝕜`, you must either ULift
`𝕜` at the base (requiring ULift to have all the algebra instances you need) or
restructure the recursion to start at `h` (avoiding `𝕜` at the base entirely).
The recursion at `h` is actually more natural for physics: it never produces a
scalar Hilbert space, which you didn't want anyway.

- **Pattern — the autonomous-loop blind spot.** 10 sessions of building
infrastructure without a single cross-file application test. The in-file examples
in `iteratedTensor_examples` only exercised matched universes because that was
the file's own variable binding. Lesson: when building a bridge, attempt to
CALL the bridge from the consumer early, even with a stub sorry on the other
side, to surface type-level incompatibilities before 900 lines of proof.

## Difficulty calibration

- `bosonSym_re_inner_nonneg`: rated hard (infrastructure-blocked in past sessions), actual mathlib-blocker / universe-infrastructure-blocker —
  the symMap bridge approach requires upstream universe work that wasn't
  anticipated in the 221-230 arc. Recalibrate to "hard + universe-refactor
  prerequisite".
- `fermionSectorCore.re_inner_nonneg`: same universe barrier via `antiMap`.
  Rated hard, actual same universe-refactor prerequisite.

## Literature

No new citations this session. The underlying mathematical fact
("meta-Gram permanent matrix is PSD") is Reed & Simon Vol. II (1975), Ch. X.7;
the proof via symmetrization into iterated tensor powers is classical.

## Formalization insights

**(a) What Lean forced us to notice:**
Lean's universe algebra is strict: `Type 0` and `Type u` are DIFFERENT types,
not cumulative. Mathlib's `InnerProductSpace (𝕜 : Type*) (E : Type*)` is
universe-polymorphic in `𝕜` and `E` INDEPENDENTLY — so consumers of inner
products can mix universes freely. But any *specific Hilbert-space construction*
that uses recursion (like our `IterTensor 𝕜 h n`) must carefully pick universes
at the recursion base, and if the base case has `carrier = 𝕜`, the entire
construction is welded to `𝕜`'s universe.

This is invisible when you only test at matched universes (as the 221-230
examples did). It only surfaces at the first cross-file call where `𝕜` and `h`
come from independently universe-polymorphic declarations.

**(b) What's surprising:**
The 870 lines of infrastructure added during the autonomous arc are entirely
**correct** — they just live in a universe silo. The meta-Gram positivity proof
in `IterTensor ℂ h n` at matched universes is a genuine theorem. It just
doesn't lift automatically to FockSpace's polymorphic `h : Type u`. This is a
type-theoretic analog of building a beautiful bridge across a river, but the
bridge deck is at a different elevation than either bank. The bridge is sound;
the ramps are missing.

## In plain language
Picture a crew that spent ten workdays prefabricating a footbridge in the shop — every plank sound, every joint tight, and it passes every test as long as the two banks are set at the same height on the workbench. This session tried to install that span across the real river and found the deck sits at a different elevation than the banks it must join: the two ends are keyed to incompatible level-tiers (Lean's type universes), so it can't be bolted in even though nothing about the bridge is actually wrong. The result isn't a new theorem but a diagnosis — the remaining job is re-leveling the ramps (a roughly 300-line universe refactor), not re-engineering the span.
Analogy confidence: 85/100

## How this connects to the mass gap

`bosonSym_re_inner_nonneg` is one of the 6 critical-path sorrys in
`FockSpace.lean`. Its closure is a necessary step toward sorry-freeing
`bosonSectorCore`, which unblocks `BosonNParticleSpace.instInnerProductSpace`,
which unblocks `BoseFockSpace.instInnerProductSpace`, which unblocks the free
scalar field construction on Fock space, which is the initial-condition space
for the lattice → continuum Yang-Mills construction.

Today's non-result still sharpens the attack: we now know the remaining work
for FockSpace positivity isn't "prove a hard theorem" but "fix a universe
infrastructure gap" (~200-400 lines of mechanical refactor). That's a much
better-understood category of work.

## What should happen next

Two viable strategies, ranked by robustness:

### Strategy A — Refactor IteratedTensor to two universes

1. Add minimal `InnerProductSpace ℂ (ULift.{u} ℂ)` instance to IteratedTensor
   preamble (~15-25 lines, using `InnerProductSpace.Core` or direct structure
   with Mathlib's ULift.Module/NormedSpace groundwork).
2. Change `IteratedTensor.lean` from `universe u` to `universe u_𝕜 u_h`, with
   `𝕜 : Type u_𝕜`, `h : Type u_h`, `TensorWithIPS.carrier : Type (max u_𝕜 u_h)`.
3. At `iterTensorBundle` n=0 base case: use `ULift.{u_h} 𝕜` instead of `𝕜`.
4. All downstream declarations inherit the two-universe signature; mechanical
   change, ~50-100 line touches across the file.
5. Apply bridge from FockSpace as drafted. ~30 lines.

Predicted difficulty: MEDIUM, predicted lines: 300-400.

### Strategy B — Inline parallel `HTensor` construction in FockSpace

1. Inline a separate `HTensor h n := (n+1)-fold right-associated tensor of h`
   in FockSpace (or a new `PhysProof/Mathlib/IteratedTensorFromH.lean`). At
   universe u_h throughout; no `ℂ` at the base.
2. Reprove `elemTensor`, `symTensor`, `inner_symTensor_symTensor`,
   `bosonGramPerm_quadForm_re_nonneg` at this parallel construction.
3. Apply bridge from FockSpace. ~30 lines.

Predicted difficulty: MEDIUM-HARD, predicted lines: 500-600 (duplicates most
of `IteratedTensor.lean`).

**Recommendation: Strategy A.** The ULift work is a genuine upstream-Mathlib
contribution candidate (InnerProductSpace on ULift is a standard gap). After
Strategy A, IteratedTensor becomes universally usable — fermion case closes
with the same bridge pattern using `antiMap`.

### Previous predictions

Session 230 predicted "bridge ~150 lines of bounded engineering work for next
session." Actual: the bridge itself IS ~150 lines and correctly drafted, but is
blocked behind a ~300-line prerequisite (universe refactor) that wasn't in the
prediction. Miss: prior sessions never tested the cross-file elaboration.

### Predictions for next session

- Strategy A (ULift + universe refactor): predicted MEDIUM, ~300-400 lines,
  key risk = ULift.InnerProductSpace instance diamond with existing
  `ULift.seminormedAddCommGroup`.
- `bosonSym_re_inner_nonneg` after Strategy A: predicted EASY, ~30 lines
  (the closure draft from today).
- `fermionSectorCore.re_inner_nonneg` after Strategy A: predicted EASY, ~30 lines
  (mirror of boson via `antiMap`).

## Open questions

- Is `InnerProductSpace ℂ (ULift ℂ)` already an open Mathlib PR? A quick
  upstream search could save the work. If not, the instance (plus a helper
  `InnerProductSpace.equiv` for general transport via linear isomorphisms)
  would be a genuinely reusable Mathlib contribution.
- Could `PiTensorProduct` be given an `InnerProductSpace` instance directly in
  Mathlib, bypassing the need for `IterTensor` entirely? That's a much larger
  project but would close multiple PhysProof sorrys in one stroke and remove
  the universe concern altogether.

---

## Sorry status changes

No changes. 29 open, 658 done. Scanner: 29 open, 658 done (+0 this session).

## Session audit (22 dimensions)

**10/22 PASS** | 5 warnings | 4 critical | 3 skipped
PASS: Audit scan, Vacuous declarations, Dependency graph, #lint, Full axiom
audit, Environment replay, Proof metrics, Noncomputable audit, Citation lint,
@[nolint] audit
SKIP: Instance sorrys, Dashboard YAML, Proof chain

### CRITICAL: Axiom contagion
Contagion: 11 sorry'd defs, 31 downstream poisoned, 139 kernel-poisoned,
1 critical, 1 high | 1/8 milestones affected. Unchanged from session start.

### CRITICAL: Structure fields
Structure fields: 5 True placeholders (3 critical, 1 high, 1 medium), 47 tainted
done. Unchanged from session start.

### CRITICAL: Tautology audit
Tautologies: 12 (12 medium), 1 false-done. Unchanged from session start.

### CRITICAL: Signature drift
No signature drift.

### WARNING summaries (unchanged from briefing)
- Axiom traces: 5/5 critical-path theorems CLEAN.
- Sorry docs: 38/52 documented (73%).
- @[csimp] scan: 3 compiler-trust declarations.
- Import hygiene: 180 files, 770 imports.
- Vacuous axioms: 4 structures with 6 bare Prop fields.

## Files modified

`PhysProof/Physics/QFT/FreeField/FockSpace.lean`: added then reverted the bridge
theorem attempt. Net change: one comment added to `bosonSym_re_inner_nonneg`
documenting the universe blocker. No proof changes.

## Activity log highlights

- `[xx:xx]` **discovery**: universe mismatch blocker found in IteratedTensor
  bridge attempt (depth 2)
- `[xx:xx]` **pivot**: reverted bridge, keep IteratedTensor unused but
  available for future session (depth 2)
- `[xx:xx]` **build**: clean build after revert, 8265 jobs
