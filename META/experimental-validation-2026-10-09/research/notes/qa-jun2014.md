---
id: qa-jun2014
title: "High-precision test of Landauer's principle in a feedback trap"
url: https://arxiv.org/abs/1408.5089
type: note
tags: [physics-validation-expansion]
---

Primary full paper Table I reports asymptotic full-erasure work .71±.03 kT from a finite-cycle-time fit; no-erasure work is .05±.03 kT. Dividing the full-erasure result by ln2 gives 1.02431348±.04328085 Landauer units. The table is a fitted extrapolation, not a single raw trajectory or direct measured value 0.99. Main text describes standard errors of mean work; individual trajectories can lie below the Landauer limit or even have negative work. Such trajectories do not falsify the mean-work law. A symmetric experimental interval straddling the floor is compatible with the statistical result and should not be forced inside a hard allowed interval.

Repository bridge: `PhysProof.landauer_unit_matches_derived` in `PhysProof/Targets/DigitalPhysicsBootstrap.lean`. PhysProof.landauer_unit_matches_derived; mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: Mean full-erasure work significantly below kBT ln2 with all law premises and reservoirs accounted for; individual trajectories or an error bar crossing the floor are not violations.

Evidence: value-verified; kind fit; uncertainty fit_parameter_uncertainty.

Inspected primary extraction: `research/temp/quantum-primary/1408.5089.txt` (source PDF stored alongside).
