# SKEPTIC 1 on verdict CHOICE_DEPENDENT for horizontalLift_unique (Connection.lean:1608)

## S1-0 Re-read (no probe)
- Live statement re-read at Connection.lean:1599-1609. Universe order: G u_1, P u_2, M u_3, so
  `type_of% @horizontalLift_unique.{u,v,w}` puts G:u, P:v, M:w, the same order UniqSchema uses.
- HorizontalPath.is_horizontal (Connection.lean:967): omega.form.apply (lift t) (pathVelocity lift t) = 0;
  pathVelocity l t = <l t, pathVelocity_coords l t> (:804); pathVelocity_coords = (pathVelocity_coords_property P).assignment
  = Classical.choose (:786, :672). PathVelocityCoordsProperty (:620) only constrains constant paths and does not
  use the TopologicalSpace instance.
- reproduces_fundamental (:261) with fundamentalVectorField PB xi p = {basePoint := p, coords := xi.coords} gives
  omega.form.apply q <q, c> = <c> for every omega. So horizontality is coords = 0, as claimed.
- No axiom in PhysProof/ mentions pathVelocity_coords, HorizontalPath or horizontalLift (grep: the only axiom in
  Connection.lean is LieAlgValued1FormIsSmooth.placeholder, an opaque-Prop placeholder). Nothing in the environment
  constrains the choice beyond choose_spec.
- Olean freshness: Connection/HorizontalLiftGap/PrincipalBundle/LocalTriviality oleans (2026-10-06 17:40) are newer
  than their sources, and Connection.lean is clean in git. The probes therefore typecheck against the live statement.

## S1-1 Re-run of the verdict's probes (skeptic1/HLUPair.lean, byte-identical copy, sha256 0ed45dca...)
- Ran through probe.sh: exit=0, no sorryAx. Output is identical to the original HLUPair.out apart from the path
  prefix (diff verified). The closures match the verdict's lists exactly.
- skeptic1/HLUChoice.lean (byte-identical copy) re-run: exit=0. Its output is identical to HLUChoice.out apart from
  the path prefix.

## S1-2 Independent re-derivation (skeptic1/SkepticHLU.lean, exit=0, output SkepticHLU.out)
This probe is written from scratch. It reuses none of the original's V0, Vstar, jumpLift, canonicalConnection,
unitBundle or idBundle. It builds its own bundle (ptBundle: Multiplicative R -> Unit), its own identity bundle
(idB: Unit-group, Rm -> Rm) and its own connection (myConn).
- `#print axioms PhysProof.horizontalLift_unique` = [propext, sorryAx, Classical.choice, Quot.sound], so the wall is live.
- liveStmt_eq: `type_of% @horizontalLift_unique.{u,v,w} = LiveStmt` is `rfl`, where LiveStmt is my hand transcription
  of Connection.lean:1599-1609 at all universes. type_of% is not hiding a different statement. Kernel three.
- live_iff_atV: live <-> AtV Wlive. AtV W uses a HorizontalPath variant (HorizV) whose velocity is an explicit W,
  and Wlive = pathVelocity_coords. Kernel three. This agrees with live_iff_schema.
- horiz_iff (any omega): omega.form.apply q <q,c> = 0 <-> c = 0. Kernel three. Agrees with horizontal_iff.
- atV_zero_false: not AtV.{0,0,0} Wzero, refuted with CONTINUOUS lifts (ramp t = ofAdd t and the constant 1 in
  Multiplicative R over Unit; ramp_continuous, ramp_one_ne). The original counterexample used a discontinuous jump
  in discrete Z2. This version shows the zero-velocity refutation does NOT depend on lifts being allowed to be
  discontinuous. Adding a continuity field alone (part of Option B) would not repair the statement; the velocity
  must be a real derivative. Kernel three + placeholder (for myConn).
- atV_Wpos_true: AtV.{u,v,w} Wpos at all universes, with a DIFFERENT nonzero witness:
  Wpos s t = if s t = s 0 then 0 else 1 (Wpos_isW: it satisfies PathVelocityCoordsProperty's clause). Kernel three.
  Non-vacuity: hFlatPos gives a horizontal lift at Wpos. Control: ramp_not_horiz_Wpos.
- clause_does_not_prove / clause_does_not_refute: the constant-path clause neither entails AtV nor its negation.
- Pair: live_exists_iff (live existence <-> ExV Wlive, kernel three); exV_zero_true (all universes);
  exV_false_of_nullConst: for EVERY W whose null paths on Rm are constant, existence fails at universes 0. This
  generalises exists_false_at_Vstar and backs the restatement-sketch remark about Option A. pair_false and
  live_pair_false are an independent re-derivation of pair_unsat / live_pair_unsat (hypothesis form).
- Non-reduction check: `fail_if_success (have : pathVelocity_coords (P := Rm) ramp = fun _ _ => 0 := rfl)` succeeds,
  so the chosen witness does not reduce definitionally to the zero term.
- Every declaration's closure is the kernel three, or the kernel three + LieAlgValued1FormIsSmooth.placeholder. No
  sorryAx appears outside the live wall itself.

## S1-3 Attack attempts that failed
- Wrong statement or universe: refuted by liveStmt_eq (rfl at u,v,w) and by both type_of% iffs compiling.
- Stale olean: oleans are newer than the sources, and Connection.lean is clean.
- A hidden axiom constraining the choice: none exists in the import closure. Connection, PrincipalBundle, Linter,
  LocalTriviality and HorizontalLiftGap declare only LieAlgValued1FormIsSmooth.placeholder.
- Vacuity of the refutation: hypotheses are instantiated in both probes (zero_counterexample_data; hRamp/hFlat).
- Vacuity of the truth side: Vstar_hyps_inhabited and hFlatPos.
- The refutation resting on discontinuity: it does not (ramp).

## S1-4 Nits (none overturns the verdict)
- "V0 is literally the term pathVelocity_coords_property is proved by" comes from reading the source
  (Connection.lean:651-653). V0_mem_property does not check it. It is not load-bearing either: by proof
  irrelevance, Classical.choose cannot see the proof term.
- "rest on a jointly unsatisfiable pair, just as they did before s840": before s840 the ENVIRONMENT was inconsistent
  (two axioms). Now it is not; the two sorrys simply cannot both be closed as typed. The docstring's "no longer an
  inconsistency" is correct about the environment. Its "becomes a genuine theorem when Layer 7 closes the two
  sorrys" is false as typed.
- The metatheoretic independence remains UNCHECKED, as the verdict says. The standard model argument goes through:
  PathVelocityCoordsProperty does not use the topology, and Vstar and Wpos have choice-free denotations.

## S1 verdict: NOT REFUTED. The CHOICE_DEPENDENT verdict is supported by compiled evidence.
