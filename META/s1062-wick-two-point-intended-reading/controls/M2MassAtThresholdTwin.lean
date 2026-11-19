import META.«s1062-wick-two-point-intended-reading».WickTwoPointIntendedReading

/-! Twin of mutant M2 (must PASS): identical script at mass `πm < 2πm`. -/

open PhysProof PhysProof.S1062WickReading PhysProof.Physics.QFT.Axioms

example (m : ℝ) (hm : 0 < m)
    (R : PhysProof.Physics.QFT.Axioms.SchwartzSpace4 → ScalarFockSpace m hm)
    (hR : ∀ f, PositiveTimeSupported f →
      inner ℂ (WightmanTie.freeWightman m hm).vacuum (R f) = 0) :
    ¬ SchwartzWickReading
        (yukawaSchwartzTwoPoint (Real.pi * m) (by positivity))
        (WightmanTie.freeWightman m hm) R :=
  not_schwartzWickReading_yukawa_of_lt m hm (by positivity)
    (by nlinarith [Real.pi_gt_three]) R hR
