# Session 398 — 2026-05-04

## Goal

User typed `make loop-start`. Briefing reported regime=LAND (no
attackable sorrys remaining; 3 paper-§8 permanent admissions only),
which under the s397 charter is informational rather than terminal —
the iteration redirects to `make build-queue` and works in-house on
the Yang-Mills construction stack. Goal of the iteration: pick a
Layer item from charter §3 priority order and retire something
honestly.

## What we proved

### `pathVelocity_coords_property` axiom → theorem (s398, charter Layer 7)

`PhysProof/Geometry/FiberBundle/Connection.lean:629`. Replaced the
session-346 iter-18 axiom with an inline proof
`⟨fun _ _ _ => 0, fun _ _ => rfl⟩` and removed the corresponding entry
from `mathlibDebtItems` in `PhysProof/Axioms/MathLibDebt.lean`.

The s346 docstring at line 615-620 already noted explicitly that
"the trivial assignment `V := fun _ _ _ => 0` is a valid witness."
The file even carries the proof as a separate theorem
`PathVelocityCoordsProperty.zero_witness` at line 743-748 with body
`⟨fun _ _ _ => 0, fun _ _ => rfl⟩`. The architectural-retirement
docstring framed eventual discharge around the `MFDeriv` upgrade
that would replace `pathVelocity_coords` with a proper
`mfderivWithin`, and that framing carried the axiom forward — but it
*conflated two questions*: (a) is the existential `PathVelocityCoordsProperty P`
provable today? and (b) will `pathVelocity_coords` eventually get a
better witness? The answer to (a) is yes, immediately. The answer to
(b) is yes, eventually, when smooth-manifold infrastructure is wired
in, *but that is a def-replacement, not an axiom discharge*.

The `Classical.choose`-extracted witness via the new theorem may be
the zero assignment or any other witness the kernel selects;
downstream code in this file uses only the constant-path-vanishing
property, which holds for either. No semantic regression.

L2 axiom count 32 → 31. Build clean across 8532 jobs. Honesty
detectors all pass. No new axioms.

## What we advanced but didn't complete

Surveyed the rest of the L2 axiom list for similar Stage-0
discharable patterns and found none with the same pattern:

- `LieAlgValued1FormIsSmooth.placeholder`, `LieAlgValued2FormIsSmooth.placeholder`,
  `LieGroupRepIsSmooth.placeholder` — all opaque-Prop axioms (no body),
  cannot be discharged without giving the opaque a concrete shape.
  Real architectural blockers (charter Layer 6/7 build).
- `clebschGordan_equivariant_iso_inhabited_axiom` — `Nonempty (opaque T)`,
  same shape. SU(2)-rep infrastructure blocker (~500-1000 LOC).
- `compact_simple_classification` — Killing-Cartan (300 pages of root
  system theory), genuine in-house Layer 6 work.
- `courant_fischer_intermediate_k_axiom`, `hermitian_eigenvalues₀_continuous`
  — real spectral-theory content; Mathlib has the smallest-eigenvalue
  case but not the intermediate-k or matrix-continuity specializations.
- `stones_theorem_bijection_nontrivial_axiom` — needs unbounded
  Borel functional calculus from upstream Mathlib.
- Layer 12 `transferMatrix_eigenvalue_*` — already theorems
  (axiom-discharged via `transferMatrix_contraction_axiom`); no
  immediate Stage-0 discharge available.

So `pathVelocity_coords_property` was a one-off: a Prop-form
existential whose witness was already exhibited in the same file but
preserved as an axiom under a (different) architectural-upgrade
framing. Worth the iteration; the rest of the queue is real
construction work.

## What worked / what didn't

**Worked:** Stage 0 statement verification caught the discrepancy.
The axiom's stated content (a Prop existential) was different from
the architectural concern (eventual MFDeriv replacement of the
witness extraction). Reading the docstring at line 615-620 with
fresh eyes — "the trivial assignment is a valid witness" — was
the unlock. The `zero_witness` theorem at line 743-748 was sitting
right there in the file already.

**Didn't work, and that's fine:** No other axiom in the L2 list had
the same shape. The hunt was bounded — about 5-10 minutes of
grepping through `axiom` declarations looking for `∃` / `Nonempty`
patterns with definable witnesses in the same file. The pattern
this iteration retired was a *finding*, not a recurring class.

## Proof patterns

**"Trivial existential preserved under a different concern."** The
axiom was preserved because the file's author was thinking about the
eventual MFDeriv-based `pathVelocity_coords` rewrite, which is a
real (different) architectural upgrade. The Prop-existential form
of the axiom was a side effect of consolidating two earlier value/
constraint axioms (s346 iter-18, "Net axiom delta: -2 +1 = -1").
Under the consolidation, the existential became trivially provable
— but the framing carried the axiom along. The pattern to look for:
a `Prop`-form axiom with a `_witness` / `_zero_witness` / `nonempty`
companion theorem in the same file.

## Difficulty calibration

Rated TRIVIAL going in (closed-form witness, single-line proof), actually TRIVIAL coming out. ~30k tokens spent, build-queue inspection plus
file reading dominated the cost. Real proof attempt was Stage 0
(verification) → Stage 2 (direct attempt with `⟨fun _ _ _ => 0, fun _ _ => rfl⟩`).
No pivot needed.

## Literature

- Kobayashi & Nomizu, *Foundations of Differential Geometry, Vol. I*,
  Chapter I §1-3 (tangent vectors of curves; the framework that
  eventually replaces this iteration's placeholder). The axiom's
  retirement does not depend on this reference; it is invoked in
  the docstring as the retirement target for the eventual
  `pathVelocity_coords` def-replacement.
- The Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`,
  s397) §4 honesty rules: "no axiom whose statement is provable."
  This iteration is the first concrete application of that rule
  beyond the charter's authoring session.

## In plain language
Think of a workshop's "still-owed" ledger, where each line is a part the shop is trusting will turn up rather than one it can point to on the bench. This session found a line that only demanded that *some* spacer fit a slot — and a perfectly valid spacer (a plain zero-thickness shim) was already sitting labeled in the same drawer. Slotting it in settled the requirement outright, so the line was struck from the ledger of outstanding trusts (32 owed parts down to 31). The reason it had lingered was a note about a fancier machined replacement planned for later, which this particular line never actually needed.
Analogy confidence: 84/100

## Open questions

1. **Are there other "consolidation-bystander" axioms in PhysProof?**
   The pattern that surfaced here — a Prop existential preserved
   under a different (architectural-upgrade) concern — is potentially
   a class. A grep for `axiom .* : ∃` / `axiom .* : Nonempty` paired
   with a `_witness` / `nonempty` companion in the same file would
   find them. The s398 sweep covered the L2 list (the registered
   Mathlib-debt set); a wider sweep across `PhysProof/` axioms not
   in `mathlibDebtItems` is open work.
2. **Should `PathVelocityCoordsProperty.zero_witness` be marked
   private now?** It is now redundant (the new theorem inlines the
   same proof). Public preservation costs nothing; removing it would
   require re-checking that no downstream caller uses the named
   theorem. Out of scope for this iteration.

## Session audit

- `make build-queue ARGS=--axioms`: 32 → 31 L2 items.
- `make honesty`: all 5 detectors pass; honesty self-test green.
- `make stratification`: regenerated `.axiom-stratification.json`.
- Build: 8532 jobs, 0 errors, all linters pass.
- Stop-reason: iteration completed substantively; loop continues.

## Reference

- **Commit**: `91b11ba6` — `retire pathVelocity_coords_property axiom (s398, charter Layer 7)`.
- **Files touched**: `PhysProof/Geometry/FiberBundle/Connection.lean`,
  `PhysProof/Axioms/MathLibDebt.lean`.
- **Charter layer**: 7 (Differential geometry / principal bundles).
- **Charter §3 priority**: #5 (Layer 7 ODE axioms — Picard-Lindelöf
  retirements). This was an adjacent axiom in the same file as the
  named `horizontalLift_ode_*` axioms; the ODE axioms themselves
  remain (real Picard-Lindelöf-on-bundle content).
