import META.«s1062-wick-two-point-intended-reading».WickTwoPointIntendedReading

/-! Mutant M2 (must FAIL). The Schwartz-layer negative control pushed to the threshold mass
`M = 2πm`: "no vacuum-orthogonal `R` satisfies the Schwartz reading for
`yukawaSchwartzTwoPoint (2πm)`". This claim is FALSE: `schwartzWickReading_free` exhibits such
an `R`. Same script as the twin `M2MassAtThresholdTwin.lean` (mass `πm`); the only change is the
mass. Expected failure: `nlinarith` cannot prove the hypothesis `2πm < 2πm`. Scope: a
hypothesis sanity check; the tactic failure alone shows only that the side condition cannot be
discharged. The kernel evidence that the hypothesis `M < 2πm` is load-bearing is
`not_forall_not_schwartzWickReading_free` (main file), which refutes the negative control with
that hypothesis dropped, at `M = 2πm`, via `exists_schwartzWickReading_free`. -/

open PhysProof PhysProof.S1062WickReading PhysProof.Physics.QFT.Axioms

example (m : ℝ) (hm : 0 < m)
    (R : PhysProof.Physics.QFT.Axioms.SchwartzSpace4 → ScalarFockSpace m hm)
    (hR : ∀ f, PositiveTimeSupported f →
      inner ℂ (WightmanTie.freeWightman m hm).vacuum (R f) = 0) :
    ¬ SchwartzWickReading
        (yukawaSchwartzTwoPoint (2 * Real.pi * m) (FreeScalarSchwartzTie.yukawaMass_pos m hm))
        (WightmanTie.freeWightman m hm) R :=
  not_schwartzWickReading_yukawa_of_lt m hm (FreeScalarSchwartzTie.yukawaMass_pos m hm)
    (by nlinarith [Real.pi_gt_three]) R hR
