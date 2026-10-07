# SKEPTIC 1 -- horizontalLift_exists_unconditional (Connection.lean:1586), verdict CHOICE_DEPENDENT

## S1-0 (read, no probe): definitions re-read from source
- Live statement (Connection.lean:1586-1594): forall G P M PB (omega) (gamma : Icc -> M) p0 (hp0 : proj p0 = gamma 0),
  exists hp : HorizontalPath omega gamma, hp.lift 0 = p0.
- HorizontalPath (Connection.lean:949-968): fields lift / covers / is_horizontal ONLY. No continuity field. Confirmed.
- pathVelocity_coords (Connection.lean:786) = (pathVelocity_coords_property P).assignment sigma t; the property
  (l.620) is `exists V, forall p t, V (const p) t = 0`; its proof (l.651) is the zero witness. Confirmed.
- horizontality_iff_velocity_zero (BundleHorizontalLift.lean:384) goes through connectionForm_apply_coords
  (reproduces_fundamental + placeholder fundamentalVectorField). Confirmed the omega-freeness mechanism.
- LieAlgValued1FormIsSmooth is `opaque ... : Prop` (Connection.lean:175) and the placeholder axiom (l.183) only
  inhabits it -- consistent (interpret as True), so its use in forms_exist does not trivialise non-vacuity.
- No live `axiom` in PhysProof/ mentions pathVelocity / HorizontalPath (only Connection.lean.bak, not built), so no
  live axiom pins the Classical.choose witness; the choice-dependence reading is not overturned by the axiom base.
- Prose claims checked by grep/read: `horizontalLift_exists_smooth` occurs ONLY in the wall docstring
  (Connection.lean:1575) across PhysProof/, docs/, Papers/, top-level *.md -- phantom citation CONFIRMED.
  parallelTransport_const_loop (l.1771) uses BOTH horizontalLift_exists_unconditional and horizontalLift_unique in
  its body; holonomyGroup_one_mem (l.1818) calls parallelTransport_const_loop at l.1834 -- the verdict's "inferred"
  claim about holonomyGroup_one_mem is now CONFIRMED by source reading. Extra (not in verdict):
  ParallelTransportAlong.lean:230 still says parallelTransport_const_loop is "sorry-free and **vacuous**" -- stale
  too (it now carries sorryAx through the jointly-refuted pair).

## S1-1 (KERNEL-CHECKED, re-run): the verdict's three probes reproduce exactly
Copied to skeptic1/ and compiled with probe.sh. Outputs identical to the originals:
- skeptic1/hle_char.out exit 0: all 12 #print axioms lines match the verdict (placeholder only in
  zeroReading_of_wall, wall_iff_zeroReading, walls_jointly_refuted).
- skeptic1/hle_pure.out exit 0: zeroReading_of_wall_of_form, walls_jointly_refuted_of_forms pure kernel;
  forms_exist + placeholder; library_sorry_pair_proves_False + sorryAx (demonstration, as stated).
- skeptic1/hle_names.out exit 1, sole error `Unknown identifier horizontalLift_exists_smooth`; deriv
  existence/uniqueness pure kernel.
Remaining doubt to test: the verdict's WallExists/WallUnique are hand transcriptions certified only in ONE direction
(live -> transcription, via `example`). Next probe states everything against `type_of%` of the live constants.

## S1-2 (KERNEL-CHECKED, skeptic1/sk_univ.out exit 0): the verdict's transcription is NOT definitionally the live type
pp.universes #check of the live constants: universe order is (G, P, M) = (u_1, u_2, u_3) as the verdict assumed,
BUT the binder order is `{P} {M} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]` (source `{P M : Type*}`),
while the verdict's WallExists/WallUnique bind `{P} [..P..] {M} [..M..]`. So `Iff.rfl` between them FAILS
(skeptic1/sk_indep.out.run1, "Type mismatch Iff.rfl"). Severity: COSMETIC. The two are logically equivalent by
reordering independent binders (proved both ways in S1-3, fidelity_exists / fidelity_unique, pure kernel), and the
verdict's own `example`s certify live -> transcription, which is the direction its refutations need. Not a refutation.

## S1-3 (KERNEL-CHECKED, skeptic1/sk_indep.lean, exit 0): independent re-proof ON THE LIVE TYPE
All statements use `LiveExists := type_of% @horizontalLift_exists_unconditional.{u,v,w}` and
`LiveUnique := type_of% @horizontalLift_unique.{u,v,w}` (no transcription). Horizontality <-> zero velocity is
re-derived inline from reproduces_fundamental (horiz_iff). The connection (myConn), the trivial-group bundle (bijBundle,
any continuous bijection as projection), the lift (Classical.choose, not surjInv) and the jump lift are all written
here from scratch. Neither body_iff nor horizontality_iff_velocity_zero is used, and HorizontalLiftGap is not imported.
#print axioms:
- fidelity_exists, fidelity_unique, horiz_iff, myLift_covers, live_of_zero, two_witnesses, Vind_zero_const:
  [propext, Classical.choice, Quot.sound]
- live_forces_zero, live_iff_zero, live_pair_refuted, live_forces_zero_toAdd, zero_pin_breaks_unique:
  [propext, Classical.choice, Quot.sound, LieAlgValued1FormIsSmooth.placeholder]. The placeholder enters only via
  myConn's default `smooth` field. It is an opaque Prop, so it is consistent.
- No sorryAx anywhere. So type_of% did not drag in the sorry'd constants.
Confirmed claims:
- live_iff_zero : LiveExists.{u,v,v} <-> forall (P : Type v) [TopologicalSpace P] sigma t,
  pathVelocity_coords sigma t = 0. This is the verdict's exact characterisation, now on the live type.
  The <- direction (live_of_zero) is pure kernel at all universes (u,v,w).
- live_pair_refuted : not (LiveExists.{0,0,0} /\ LiveUnique.{0,0,0}). This is the joint refutation on the live
  types with independent witnesses. Non-vacuous: every instance is built explicitly (ptBundle, myConn, the two
  lifts), and g1_ne_one is proved.
- live_forces_zero_toAdd: the forcing also works with projection Multiplicative.toAdd : G2 -> ZMod 2 (not id).
  The mechanism is "injective projection", not an identity-bundle artefact.
- zero_pin_breaks_unique: the zero reading on Type 0 implies not LiveUnique.{0,0,0}. This confirms the verdict's
  "pinning pathVelocity_coords to zero is not a fix".
- two_witnesses: zero and Vind both satisfy the body of PathVelocityCoordsProperty Bool, and Vind Bool != 0.
  The spec does not determine the chosen witness.
- Vind_zero_const: under Vind, a path with zero velocity everywhere is constant. That is the hypothesis of the
  verdict's wallUnique_of_constReading, so the "uniqueness alone has a consistent reading" claim is grounded at the
  witness level (consistency of the choice interpretation itself remains metatheoretic).

## S1-4 (observation, no probe): why the forward direction works, and whether that weakens the verdict
Any bundle with injective projection forces the structure group to be trivial: freeness plus fibre preservation give
g . p = p for every g. So the forcing instance is necessarily a trivial-group bundle. In real mathematics a PUnit-bundle
has Lie algebra 0, so every path is horizontal. In this framework LieAlgebraOf PUnit still carries coords : N -> R, and
reproduces_fundamental forces omega to be the identity on coordinates, so "horizontal" collapses to "zero chosen
velocity". This is a defect of the placeholder FRAMEWORK, not of the verdict: the live statement as typed quantifies
over every G, PUnit included, so instantiating it there is legitimate. It strengthens the verdict's "not about ODEs or
K&N II.3.1" point.

## S1-5 (read): additional stale prose (not in the verdict)
ParallelTransportAlong.lean:230 says parallelTransport_const_loop is "sorry-free and **vacuous** (s788)". It has not
been sorry-free since s840: it carries sorryAx. It still reaches an inconsistent pair, but that pair is now the live
sorry pair, not the ODE axioms. Likely intended referents of the phantom `horizontalLift_exists_smooth`:
horizontalLift_chartLocal_of_picardLindelof (l.241), exists_horizontalLift_Icc_zero_one_of_linear (l.1293),
horizontalLift_Icc_existsUnique_of_linear (l.1514), all in HorizontalLiftPicard.lean.

## SKEPTIC 1 VERDICT: NOT REFUTED
Every kernel claim reproduces (S1-1). The exact characterisation and the joint refutation hold on the LIVE types with
independent witnesses (S1-3). Non-vacuity is checked. Both prose defects are confirmed (S1-0), and the
holonomyGroup_one_mem inference is now confirmed by source reading. The only defect in the verdict's evidence is the
binder-order mismatch of its transcription (S1-2), which is cosmetic. Still UNCHECKED, as the verdict itself says: the
metatheoretic independence of "choose = 0", and the forward direction at mixed universes w != v.
