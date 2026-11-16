import PhysProof.Analysis.FunctionalIntegral.ReflectionPositivity
set_option autoImplicit false

/-!
# s919 axiom sweep (qft-axioms): `OSHamiltonian_axiom` is inhabited by `id`

The axiom's type is the bare function type `OSHilbertSpace rp → OSHilbertSpace rp`
(ReflectionPositivity.lean:548). It states no linearity, positivity, self-adjointness
or generator property, so `fun _ => id` inhabits it. The axiom docstring already says
this ("inhabited by `id`", "dependency MARKER"); this file records the kernel check.
-/

open PhysProof PhysProof.ReflPos

namespace S919QFTVerify

noncomputable def osHamiltonian_model : type_of% @PhysProof.ReflPos.OSHamiltonian_axiom :=
  fun _ => id

example : type_of% @PhysProof.ReflPos.OSHamiltonian_axiom := fun _ => id

#print axioms osHamiltonian_model

end S919QFTVerify
