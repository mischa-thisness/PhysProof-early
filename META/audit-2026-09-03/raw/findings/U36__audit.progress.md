# U36 — PhysProof/Geometry/FiberBundle (part 1) — COMPLETE

## DONE (all 11 files read in full)
ConnectionKernelAudit(71) GaugeQuotient(139) BracketExtraction(235) ExteriorDerivative(239)
DerivativeExtraction(282) CubicRateRefuted(487) AssociatedBundle(505) BundleHorizontalLift(782)
CrossChartLift(823) Connection(1889) Curvature(2838) = 8290 lines

## FINDINGS: 22 (001..022) — 6 major, 13 minor, 3 enhancement
Headline chain (all kernel-probe confirmed, pure kernel):
  001 ConnectionForm is a Subsingleton (half known via connectionForm_apply_coords s787)
  004 horizontalLift returns 0 for every input; horizontalSpace = {coords = 0}
  003 IsFlat is UNSATISFIABLE over any nonempty base (inverted vs its own docstring)
  002 GaugeQuotientSpace ("the physical configuration space A/G") is a one-point type
  014 IsYangMillsBundle / IsSelfDualBundle / IsAntiSelfDualBundle all hold universally
Stale-narration pair: 006 (holonomyGroup_one_mem's 114-session-stale VACUOUS warning),
  013 (BundleHorizontalLift § S5e claims a deleted build guard is live)
Enhancements: 016 (pinned Mathlib already ships VectorBundle.CovariantDerivative, unreferenced),
  017 (bridge Gell-Mann span to LieAlgebra.SpecialLinear.sl), 018 (best single new theorem)

## PROBES (all reproducible)
scratchpad/agents/U36/probe{1,2,3,4,5,6}.lean

## OPEN QUESTIONS
- Whether the TangentData vertical/horizontal split (001's repair) interacts with the
  s799 HorizontalVelocity.lean derivative interface — that file is in unit 37, not audited here.
