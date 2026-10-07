# s920 wall re-verify: horizontalLift_unique (Connection.lean:1608)

## Finding 0 (reading, not yet kernel-checked)
- Statement: for all G P M PB, omega : ConnectionForm, gamma, hp1 hp2 : HorizontalPath omega gamma,
  hp1.lift 0 = hp2.lift 0 -> forall t, hp1.lift t = hp2.lift t.
- HorizontalPath fields: lift (no continuity field), covers (proj o lift = gamma),
  is_horizontal t : omega.form.apply (lift t) (pathVelocity lift t) = LieAlgebraOf.zero G.
- pathVelocity sigma t := <sigma t, pathVelocity_coords sigma t> (def, Connection.lean:804).
- pathVelocity_coords sigma t := (pathVelocity_coords_property P).assignment sigma t
  = Classical.choose (pathVelocity_coords_property P) sigma t (Connection.lean:786, :672).
- PathVelocityCoordsProperty P := exists V, forall p t, V (fun _ => p) t = fun _ => 0 (:620).
  Its proof term is the zero assignment, but Classical.choose does not reduce to it.
- reproduces_fundamental: form.apply p <p, xi.coords> = xi, so at the base point of the
  velocity vector omega.form.apply (l t) <l t, c> = <c> for EVERY omega. Hence
  is_horizontal t <-> pathVelocity_coords l t = 0. (s919 connectionForm_subsingleton agrees.)
- s896 HorizontalLiftGap.lift_uniqueness_underdetermined already exhibits the zero-assignment
  countermodel as raw data (not as a schema over V). This probe makes the full
  choice-dependence kernel-checked: schema over V, live = schema at the chosen V, schema false
  at V=0, schema true at V*, and an exact characterisation.

## Finding 1 (kernel-checked, HLUChoice.lean, exit 0, no sorryAx; see HLUChoice.out)
- live_iff_schema: (type_of% @horizontalLift_unique.{u,v,w}) <-> UniqSchema liveV, where
  liveV P = pathVelocity_coords = Classical.choose (pathVelocity_coords_property P) (rfl example).
  Axioms: kernel three.
- horizontal_iff: for EVERY omega, omega.form.apply q <q, c> = 0 <-> c = 0 (reproduces_fundamental).
- live_iff_zuniq (EXACT): live <-> ZUniq liveV :=
    forall G P M (PB : PrincipalBundle G P M) (l1 l2 : Icc -> P),
      (forall t, proj (l1 t) = proj (l2 t)) -> (forall t, pathVelocity_coords l1 t = 0) ->
      (forall t, pathVelocity_coords l2 t = 0) -> l1 0 = l2 0 -> l1 = l2.
  omega and gamma drop out. Axioms: kernel three + LieAlgValued1FormIsSmooth.placeholder
  (needed only to inhabit ConnectionForm in the -> direction; consistent, model True).
- schema_false_at_zero: not UniqSchema.{0,0,0} V0 (V0 = zero assignment = the term the
  property is proved by). Concrete: G = P = Multiplicative (ZMod 2), M = Unit, probeUnitBundle,
  omega0 = canonicalConnection, gamma = const (), lifts const 1 and jumpLift x2 (1 at 0, x2 after).
  Pure-kernel form schema_false_at_zero_of (any omega). Non-vacuity: zero_counterexample_data
  instantiates every hypothesis (covers, horizontal under V0, start agreement) and the
  disagreement at t = 1; omega0 inhabits ConnectionForm (placeholder axiom).
- schema_true_at_Vstar: UniqSchema.{u,v,w} Vstar, Vstar sigma = 0 if sigma constant else 1.
  Vstar_mem_property: Vstar P inhabits PathVelocityCoordsProperty P. Kernel three.
- live_choice_dependent: live <-> Schema(liveV), and liveV, V0, Vstar all satisfy the only
  clause the choice is constrained by, with Schema false at V0 and true at Vstar.
- Bounds: live_of_kernel_const (pathVelocity_coords vanishing identically only on constant
  paths, all P => live; kernel three); live_forces_nonzero_velocity (live => on every
  topological group, every non-constant path has some t with pathVelocity_coords sigma t /= 0).

## Finding 2 (kernel-checked, HLUPair.lean = HLUChoice.lean + sections 8-9, exit 0, no sorryAx; HLUPair.out)
The sibling wall horizontalLift_exists_unconditional is choice-dependent in the OPPOSITE direction,
and the two live sorry'd walls are JOINTLY UNSATISFIABLE for every witness-valid V, the live
Classical.choose included.
- live_exists_iff_schema: live existence <-> ExistsSchema liveV (kernel three).
- exists_true_at_zero: ExistsSchema.{u,v,w} V0 (no continuity on lifts: pointwise fibre choice).
- exists_false_at_Vstar: not ExistsSchema.{0,0,0} Vstar (identity bundle idBundle Z2 : PUnit-bundle
  Z2 -> Z2, built; base path lB non-constant, its only lift is lB itself, Vstar lB /= 0).
- pair_unsat: forall V, IsVelWitness V -> ExistsSchema V -> UniqSchema V -> False.
- live_pair_unsat: (type_of% horizontalLift_exists_unconditional.{0,0,0}) ->
  (type_of% horizontalLift_unique.{0,0,0}) -> False. Hypothesis form: the environment gains no False.
  live_unique_refutes_exists: proving this wall as typed REFUTES its sibling.
  Axioms: kernel three + LieAlgValued1FormIsSmooth.placeholder (consistent, model True).
- This is the s787/s788 argument (BundleHorizontalLift S5e, ode_axiom_pair_unsatisfiable) applied to
  the POST-s840 sorry statements, which are the same propositions. The in-tree docstring of
  parallelTransport_const_loop (Connection.lean ~1755: "no longer an inconsistency ... becomes a genuine
  theorem when charter Layer 7 closes the two sorrys") is false as typed: the two sorrys cannot both
  be closed. parallelTransport_const_loop and holonomyGroup_one_mem consume BOTH.
- Controls: Vstar_hyps_inhabited (schema hypotheses at Vstar satisfiable), lB_not_horizontal_at_Vstar.

## Verdict: CHOICE_DEPENDENT
- live <-> UniqSchema(Classical.choose ...); false at V0 (the property's own proof term), true at Vstar;
  both satisfy the only constraint on the choice. Exact: live <-> ZUniq(pathVelocity_coords).
- UNCHECKED (metatheory): that Lean can neither prove nor refute the live statement (standard: a
  global choice function may be picked to select V0 or Vstar on these subtypes).
- The NOTE "The STATEMENT is true classical mathematics" is false as typed: it is choice-dependent,
  and jointly unsatisfiable with its sibling.
