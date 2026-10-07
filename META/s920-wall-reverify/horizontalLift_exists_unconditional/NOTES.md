# s920 wall re-verify: horizontalLift_exists_unconditional (Connection.lean:1586)

Finding 0 (read, no probe yet): live statement is
  forall G P M PB (omega : ConnectionForm G P M PB) gamma p0 (hp0 : proj p0 = gamma 0),
    exists hp : HorizontalPath omega gamma, hp.lift 0 = p0.
HorizontalPath has fields lift / covers / is_horizontal only -- NO continuity field.
is_horizontal t : omega.form.apply (lift t) (pathVelocity lift t) = 0, and pathVelocity lift t =
<lift t, pathVelocity_coords lift t>, pathVelocity_coords = Classical.choose of
PathVelocityCoordsProperty P (only spec: vanishes on constant paths). Existing tree theorem
horizontality_iff_velocity_zero (BundleHorizontalLift.lean) already says is_horizontal t <->
pathVelocity_coords lift t = 0 for EVERY omega. PrincipalBundle has proj_surjective.
Prior art: BundleHorizontalLift.lean S5e proved the deleted AXIOM pair (same statements) jointly
unsatisfiable (ode_axiom_pair_unsatisfiable, hypothesis form). Plan: kernel-check the same for the
live sorry'd pair, plus an exact characterisation of this wall alone.

Finding 1 (KERNEL-CHECKED, hle_char.lean, exit 0): EXACT CHARACTERISATION.
  wall_iff_zeroReading : WallExists.{u,v,v} <-> forall (P : Type v) [TopologicalSpace P], ZeroReading P
  where ZeroReading P := forall sigma t, pathVelocity_coords sigma t = fun _ => 0, and
  zeroReading_iff_choose_eq_zero : ZeroReading P <-> (pathVelocity_coords_property P).choose = fun _ _ _ => 0.
  So the wall is TRUE iff Classical.choose returned the zero assignment on every total space.
  <- (wall_of_zeroReading) holds at ALL universes (u,v,w); -> needs M := P (identity bundle, G := PUnit).
  axioms: wall_of_zeroReading pure kernel; zeroReading_of_wall / wall_iff_zeroReading also
  LieAlgValued1FormIsSmooth.placeholder (only to build ONE ConnectionForm, canonicalConnection).
  Fidelity: WallExists / WallUnique are checked to be the live statements by `example`s that
  typecheck against horizontalLift_exists_unconditional / horizontalLift_unique (not claims).
  body_iff (pure kernel): for one bundle, the body <-> exists sigma, sigma 0 = p0 /\ covers /\
  forall t, pathVelocity_coords sigma t = 0 -- the connection plays NO role.

Finding 2 (KERNEL-CHECKED): CHOICE-DEPENDENT. Both V0 = 0 (Vzero_spec) and Vind = indicator of
  non-constancy (Vind_spec) satisfy the WHOLE spec PathVelocityCoordsProperty carries. Under V0 the
  body holds for every bundle (bodyV_zero, by a pointwise DISCONTINUOUS lift: HorizontalPath has no
  continuity field). Under Vind the body FAILS at the identity bundle on Bool with the non-constant
  path jump t = decide (t = 1) (bodyV_ind_fails), and the hypothesis proj p0 = gamma 0 is met
  (bodyV_ind_hyp, rfl) -- non-vacuous. All pure kernel.
  Even the zero reading only gives a DEGENERATE proof (no continuity, pointwise surjInv choice): not
  K&N II.3.1.

Finding 3 (KERNEL-CHECKED): JOINT REFUTATION with horizontalLift_unique.
  walls_jointly_refuted : not (WallExists.{0,0,0} /\ WallUnique.{0,0,0}). Mechanism: velocity
  depends only on the TYPE P, not the bundle; existence at the identity bundle on
  Multiplicative (ZMod 2) forces the zero reading there; uniqueness at the group-over-a-point
  bundle (probeUnitBundle) on the same P then equates the constant lift with jumpLift x, x != 1.
  axioms: propext, Classical.choice, Quot.sound, LieAlgValued1FormIsSmooth.placeholder.
  So the lead's hoped-for joint V ("indicator of not being a canonical lift") cannot exist: V cannot
  see the bundle. This is the S5e axiom-pair inconsistency, transferred to the LIVE sorry pair.
  wallUnique_of_constReading (pure kernel): uniqueness holds under the constant-only reading, so
  each wall individually has a consistent reading; only the pair is impossible.

Finding 4 (KERNEL-CHECKED, hle_pure.lean, exit 0): pure-kernel hypothesis forms.
  zeroReading_of_wall_of_form and walls_jointly_refuted_of_forms : [propext, Classical.choice,
  Quot.sound] only -- the placeholder axiom enters ONLY to inhabit ConnectionForm (forms_exist).
  library_sorry_pair_proves_False : False from wallExists_live + wallUnique_live (demonstration;
  carries sorryAx by construction). The s840 deletion turned a jointly-inconsistent AXIOM pair into a
  jointly-inconsistent SORRY pair; parallelTransport_const_loop's docstring ("no longer an
  inconsistency ... becomes a genuine theorem when charter Layer 7 closes the two sorrys") is false
  as typed: the two sorrys can never both be closed.

Finding 5 (hle_names.lean; exit 1 BY DESIGN -- the only error is the intended
  `Unknown identifier horizontalLift_exists_smooth`; grep of PhysProof/ finds the name only in the
  wall's own docstring): the wall docstring cites a smooth companion `horizontalLift_exists_smooth`
  "built beside this marker in HorizontalLiftPicard.lean" -- NO SUCH DECLARATION. The derivative-grade
  restatement that does exist: horizontalLift_deriv_existence / horizontalLift_deriv_uniqueness
  (HorizontalVelocity.lean, s799), both [propext, Classical.choice, Quot.sound] (printed in the same
  probe), abelian grade (Multiplicative E) over LocallyTrivialPrincipalBundle, continuous gamma.

VERDICT: CHOICE_DEPENDENT. Live statement <-> forall P : Type v, Classical.choose
  (pathVelocity_coords_property P) = 0 (kernel-checked, both directions). Not provable, not
  refutable in Lean (metatheoretic, UNCHECKED: a model may interpret Classical.choice as any choice
  function). Jointly REFUTED with horizontalLift_unique (kernel-checked, pure kernel given forms).
  Under the zero reading the proof is DEGENERATE (pointwise discontinuous surjInv lift) -- do not land.
  Reclassify: statement_finding / needs restatement (owner decision); referent = derivative-grade
  HorizontalLiftDerivExistenceProperty (already proved at abelian grade).
