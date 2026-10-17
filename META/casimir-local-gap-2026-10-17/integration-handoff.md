# Integration handoff

Task: casimir-local-gap-2026-10-17. Dependency task:
casimir-potential-error-2026-10-17 at
02e452de949a9f699c33cef178cdc9be141f1f5b.

The final signed submission SHA is recorded by the shared coordination registry;
this file avoids a self-referential commit identifier. The branch is
codex/casimir-local-gap. Review and integrate the fixed submitted SHA in dependency
order. All 771 inherited Lean source files and 16 specifically tracked source,
data, root and toolchain/report files are unchanged.

New modules, left explicit rather than editing the predecessor's root imports:

- PhysProof.Physics.CondensedMatter.TorsionalLocalPotential
- PhysProof.Validation.CondensedMatter.CasimirLocalGapBridge

At integration, route these into the canonical import graph if that is the
integrator's chosen landing policy, and validate the combined checkout. The final
worker full command explicitly targeted PhysProof plus both new modules and
passed 9085 jobs. All 15 strict guards pass. Source and raw-log hashes, archived
failures, scholarly provenance and independent reviews are in this directory.

The new chain derives the Taylor/potential bound from C² on positive gaps and a
full-segment curvature budget. It supplies a local moving inverse-cube solution,
a center-curvature falsifier and contact exclusion. It preserves the old global
C² statements and all measurement records. Local existence/confinement does not
establish global lifetime, periodicity, fitted resonance, materials response,
pressure/sign conversion or empirical uncertainty calibration. Worker submission
is not integration, deployment, hosted CI or public readback.

The parent is ending this autonomous batch safely and coordinating integration
and publication; this worker starts no further derivation or lifecycle.
