# Proposed successor: analytic vectors and the actual Segal closure

Proposal only; no successor claim, source write or build has been made.
Suggested leaf: PhysProof/Physics/QFT/FreeField/SegalFieldSelfAdjoint.lean.

Define segalOperator f : UnboundedOperator (BoseFockSpace h) with domain
exactly finiteParticle h and toFun exactly the existing segalField f on that
domain. Its density, linearity and symmetry come from finiteParticle_dense,
segalField_map_add, segalField_map_smul and segalField_symmetric. There is no
claim of continuity of this unbounded map on the ambient Fock space.

For every finite-particle Psi, construct an AnalyticOrbit using actual iterates
of segalField f. If Psi has cutoff N, the new cutoff theorem gives cutoff N+k
at step k. The new norm theorem gives the recurrence

    norm(Psi_(k+1)) <= 2 * norm(f) * sqrt(N+k) * norm(Psi_k).

A positive majorant with factors sqrt(N+j+1) handles N=0 and f=0 uniformly.
For example c=2*(norm(f)+1) gives

    norm(Psi_k) <= c^k * sqrt((N+k)! / N!) * norm(Psi).

After division by k!, the ratio tends to zero for every fixed positive
radius. Mathlib supplies summable_of_ratio_test_tendsto_lt_one and the usual
finite-factorial/limit APIs. Prove this summability from the explicit majorant;
do not supply an analytic-vector hypothesis. Radius one already suffices for
the first bounded leaf, although the estimate supports every radius.

Finite-particle density then proves HasDenseAnalyticVectors for the constructed
operator. Apply the existing proved theorem
UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom to obtain
IsEssSelfAdjoint. Its historical suffix does not make it a current axiom: the
NelsonRoute proof is already standard-only. Guard the entire resulting closure.

Nonvacuity controls should keep the actual nonzero vacuum excitation and the
concrete complex scalar cases from this leaf. If short, show the operator has
no global uniform bound using normalized repeated-creation vectors and
orthogonality of the distinct creation/annihilation output sectors. That is a
new quantitative control, not an assumption of self-adjointness or analyticity.

This stays within Physics/QFT importing the existing Analysis operator layer.
It needs no edits to ScalarField, HaagKastler, FockSpace or AnalyticVector, and
does not restart generic Schwartz OS work. It does not prove generic Wightman
reconstruction or Borchers's theorem. Strong commutation of closures and
exponentials for spacelike smearing must still be earned before constructing
the intended bounded local net.
