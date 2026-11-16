import «META».«s1062-degenerate-witness-reverify».verbatim.«qft-axioms».ThermoLimitCollapse

set_option autoImplicit false

/-! MUTANT (must fail). The term-level exact-type check of `ExactTypeBothWays.lean` with
the witnesses of the two thermodynamic-limit axioms swapped: the temperedness witness
offered for the cluster-decomposition axiom. The two axioms share their hypotheses and
differ in their conclusions, so a check that cannot reject this pair would not be
checking exact types. -/

example : type_of% @PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition :=
  @S919QFT.temperedness_provable
