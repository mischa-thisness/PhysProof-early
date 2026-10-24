# Read-only successor audit: sectors and actual free-field reflection

A bounded proposed next leaf is FockAntiunitaryCovariance.lean, importing the
current leaf and preserving all predecessor sources. No claim or edit for that
successor is made here.

The existing linear construction in FockSecondQuantization.lean, lines 129–279,
has the required sequence of actual sector arguments. They need a conjugate-
linear counterpart, not an assertion that the full unbounded fields are
continuous. The relevant Mathlib span APIs already support semilinearity:
LinearMap.eqOn_span' and LinearMap.ext_on_range accept maps with an arbitrary
scalar ring homomorphism. Completion induction and continuous equality can
therefore give extensionality for conjugate-linear maps on a completed sector.

Define the actual sector map by composing lp.singleContinuousLinearMap, the
constructed FockAntiunitary.lift, and lp.evalCLM. Prove its pureTensor action,
then use semilinear extensionality to prove lift_single and the component
formula for every Fock vector. This earns preservation of the actual finite-
particle domain; involution gives equality of the domain with its image.

CreationH and annihilationH on each fixed sector are bounded operators. Their
pure-tensor formulas, the one-particle involution, and conjugation of the
contraction coefficients establish sector intertwining. Extend those identities
on the completed sector, then assemble them with the existing DomainEscaper
creation/annihilation component formulas on finite-particle vectors. This earns

  lift H Theta (segalField f x) = segalField (Theta.toFun f) (lift H Theta x)

for x in the actual finiteParticle H. No continuity of segalField is needed.
Specializing to the constructed mass-shell conjugation and its earned
conjugate_restriction identity should give

  (massShell m hm).toFun (segalFieldFn m hm f x) =
    segalFieldFn m hm (PauliJordan.reflect f) ((massShell m hm).toFun x)

for the original real Schwartz test and actual scalarFPDomain membership. The
mass, Fourier sign, and restriction are unchanged. The construction must carry
its existing nonzero imaginary-vacuum control; a one-particle control can use
the actual nonzero compact vector already built in MassShellConjugation.

This would establish a concrete free-model reflection law. It would not prove
the arbitrary-theory CPT reconstruction axiom, whose reflection and domain
hypotheses remain insufficiently connected to the intended reconstruction.
No ScalarField ownership transfer, specification change, generic Schwartz OS
work, or root import change is proposed in the worker lane.
