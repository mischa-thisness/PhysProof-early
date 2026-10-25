# Proposed bounded concrete CPT witness leaf (not implemented)

The completed strong-continuity leaf leaves a short concrete packaging step,
separate from the generic Wightman reconstruction axiom. A proposed
FreeScalarCPTWitness.lean would import FockPoincareStrongContinuity and
PhysProof.Physics.QFT.Axioms.CPTTheorem, using only CPTOperator's data structure.
That structure has exactly the four fields already earned by
FockAntiunitary.massShell m hm : AntiunitaryInvolution (ScalarFockSpace m hm):

* toFun : H -> H;
* antilinear : Theta(alpha*x + beta*y) = conjugate(alpha)*Theta x + conjugate(beta)*Theta y;
* antiunitary : inner(Theta x, Theta y) = inner(y,x);
* involution : Theta(Theta x) = x.

Define the concrete CPTOperator by these actual fields. Then prove its
operational properties by the already checked public theorems, with no extra
premise: vacuum fixed; membership in the original scalarFPDomain preserved in
both directions; Theta(U(a,A)x)=U(-a,A)(Theta x) for every completed Fock vector;
and Theta(segalFieldFn f x)=segalFieldFn(reflect f)(Theta x) for arbitrary real
Schwartz f and x in the original domain. Expose the all-Fock strong continuity
theorem for the same explicit U. Include the existing imaginary-vacuum
nonidentity and moved-boost controls. This should remain a small witness and
consequence leaf, with standard-only guards on the actual constructed witness.
It must not merely take such a witness as a hypothesis and repackage it.

This does not prove WightmanReconstructionAntiunitaryProperty for an arbitrary
WightmanTheory. That definition additionally carries JostPointReflectionProperty
and speaks about the theory's own representation projection. Neither the generic
Jost/reconstruction step nor formal equality with ScalarField's private
historical representation is supplied by this construction. The owner-controlled
public representation bridge and acyclic locality retirement assembly remain
separate. Importing CPTOperator's structure is not evidence of using or retiring
wightman_reconstruction_antiunitary_axiom; the constructed witness must be
guarded to exclude that axiom from its dependency closure.

No successor path is claimed or edited in this submission. Review the exact
extra import and witness scope before allocating its fresh dependent worktree.
