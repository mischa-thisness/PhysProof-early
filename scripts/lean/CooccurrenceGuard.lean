import PhysProof.Util.AxiomCooccurrence
import PhysProof.Geometry.FiberBundle.Connection

/-!
# Standalone axiom-cooccurrence integrity check (s797, Bundle C)

Re-executes the ODE-pair confinement guard outside a full root build, so
`make integrity` exercises it directly (the 2026-08-06 audit synthesis:
"wire the s788 AxiomCooccurrence sweep into make integrity"). The
build-time twin lives in `PhysProof.lean`; the two MUST list the same
carriers. The guard is two-sided: a NEW carrier of both inconsistent ODE
axioms fails, and a listed carrier that stops carrying both also fails —
so the list can never rot into a suppression list (s788 rule).

Invoked by `make cooccurrence-guard` via `lake env lean` (~11 s from warm
.oleans). When the ODE pair is repaired (prop-2026-08-04-007 option 2),
both this file and PhysProof.lean fail loudly and the carrier lists shrink
together — that failure is the designed signal, not a bug.
-/

assert_axiom_cooccurrence_confined
  PhysProof.horizontalLift_ode_existence PhysProof.horizontalLift_ode_uniqueness to
  PhysProof.holonomyGroup_one_mem PhysProof.parallelTransport_const_loop
