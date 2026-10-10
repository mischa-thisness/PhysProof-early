---
id: qa-hong2016
title: "Experimental test of Landauer's principle in single-bit operations on nanomagnetic memory bits"
url: https://arxiv.org/abs/1411.6730
type: note
tags: [physics-validation-expansion]
---

The full arXiv manuscript reports an average over five trials at 300 K of 6.09±1.43 zJ, described in text as (1.45±.35) kBT. Uncertainty combines in quadrature area, thickness, magnetic calibration, magnetic moment, lithographic variation and trial variation. These are kBT units, not kBT ln2. Dividing by ln2 gives approximately 2.09±.50 Landauer units. Published-version values/analysis may differ from this manuscript; do not merge the separate room-temperature run set or a reported simulation/alternate-analysis value into the same datum. A universal upper cap of 2 Landauer units is not Landauer's law; the law constrains mean erasure work from below under its premises.

Repository bridge: `PhysProof.landauer_unit_matches_derived` in `PhysProof/Targets/DigitalPhysicsBootstrap.lean`. PhysProof.landauer_unit_matches_derived; PhysProof.landauerCeiling (A2Constraint); mapping is a candidate relation, not an audited kernel dependency claim.

Falsifier: Mean full-erasure work significantly below kBT ln2 with all law premises and reservoirs accounted for; individual trajectories or an error bar crossing the floor are not violations.

Evidence: value-verified; kind primary_measurement; uncertainty propagated_statistical_and_systematic.

Inspected primary extraction: `research/temp/quantum-primary/1411.6730.txt` (source PDF stored alongside).
