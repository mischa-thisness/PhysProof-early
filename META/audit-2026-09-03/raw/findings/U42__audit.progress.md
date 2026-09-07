# U42 audit progress — COMPLETE

DONE (all five files read in full, sed ranges, no sampling):
- PhysProof/Physics/Classical/YangMillsClassical.lean (792)
- PhysProof/Physics/Classical/Maxwell.lean (601)
- PhysProof/Physics/Classical/Lagrangian.lean (915)
- PhysProof/Physics/Classical/Noether.lean (794)
- PhysProof/Physics/Classical/Hamiltonian.lean (949)

Probes run (all under agents/U42/, all elaborated):
- probe2.lean : YMGaugeGroup => (abelian or centre = bot)  [finding 001]
- probe1.lean : ymgi_no_hAdDeriv — yangMillsAction_gauge_invariant minus hAdDeriv, same proof [finding 002]
- probe3.lean : YM integrand sign indefinite, magnetic +1 / electric -1 [finding 004]

19 findings appended to U42__audit.jsonl.

OPEN QUESTIONS (not resolved, flagged for a follow-up unit):
- MassGapFromOS.lean:187 yangMillsEuclideanAction sign comment looks wrong for negative-definite
  kappa (out of unit; folded into finding 012 as evidence).
- Whether the docstring claim that ymLieAlgebra "matches the representation in LieAlgebraOf G
  from Connection.lean" holds — Connection.lean not audited here.
