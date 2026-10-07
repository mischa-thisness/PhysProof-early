# SKEPTIC 2 — horizontalLift_unique (Connection.lean:1608), verdict under test: CHOICE_DEPENDENT

## S2-1 Re-read of the live definitions (reading)
- HorizontalPath (Connection.lean:949) has exactly three fields: lift, covers, is_horizontal. No continuity
  or smoothness field. The probe's live_iff_schema could not have compiled with a missed field.
- pathVelocity σ t := ⟨σ t, pathVelocity_coords σ t⟩ (:804); pathVelocity_coords := (pathVelocity_coords_property P).assignment
  = Classical.choose (:786, :672). PathVelocityCoordsProperty P (:620) does not use the TopologicalSpace instance in its
  body, so the choice depends only on the type P.
- ConnectionForm.reproduces_fundamental + fundamentalVectorField = ⟨p, ξ.coords⟩ make every ω the identity on coordinates
  at its own base point; this was already in-tree as BundleHorizontalLift.connectionForm_apply_coords /
  horizontality_iff_velocity_zero (s787/s788). So "horizontal ⇔ velocity coords vanish" is not new and is correct.
- PrincipalBundle (PrincipalBundle.lean:265) gained division_continuous in s919; both probes' bundles (unitBundle,
  idBundle) and the in-tree probeUnitBundle fill it, so the counterexample bundles are well-formed for the CURRENT type.
- Oleans for Connection / HorizontalLiftGap / PrincipalBundle are 17:40 today, newer than every source mtime; the
  FiberBundle tree is clean in git. The probes test the live statement, not a stale one.

## S2-2 Re-run of the agent's probes (kernel-checked)
- Copied to skeptic2/HLUChoice.lean and skeptic2/HLUPair.lean, compiled with probe.sh: both exit 0.
- Output is byte-identical to the agent's .out files modulo the path (diff clean). 0 occurrences of sorryAx.
- Closures: kernel three, plus LieAlgValued1FormIsSmooth.placeholder exactly where a ConnectionForm is built.

## S2-3 Independent re-derivation on the LIVE definitions (skeptic2/S2Indep.lean, exit 0, 0 sorryAx; S2Indep.out)
Written without the first agent's UniqSchema/horizontal_iff; the horizontality bridge is the in-tree s787 lemma
horizontality_iff_velocity_zero or connectionForm_apply_zero.
- C1 controls: `have : @pathVelocity_coords Z2 _ = fun _ _ _ => 0 := rfl` FAILS, and so do funext+rfl, unfold+simp
  (with `done`) and decide. Positive controls in the same wrapper succeed: a closable rfl, and rfl between the
  property's proof term and the zero-witness anonymous constructor. So no definitional route reaches the zero witness;
  the failure comes from Classical.choose, not from how the equation is shaped.
  (Self-correction: my first draft wrapped `exact (rfl : X)` against goal True. That control was INERT, because it
  fails on the True mismatch whatever X is. The positive control caught it before any claim was made.)
- C2 live_false_of_choice_zero: (∀ σ t, pathVelocity_coords (P:=Z2) σ t = 0) → ¬ horizontalLift_unique.{0,0,0}.
  Two HorizontalPaths over probeUnitBundle (Z2 → Unit) are built from the live structure, const 1 and jumpLift x2.
  Axioms: kernel three + placeholder (from canonicalConnection). zero_is_legit: the zero map inhabits the property
  (kernel three).
- C3 live_of_choice_separates: (∀ P σ, (∀ t, pathVelocity_coords σ t = 0) → σ constant) → horizontalLift_unique.{0,0,0}.
  Kernel three. This matches the agent's live_of_kernel_const.
- C4: Vsharp σ t := (if σ t = σ 0 then 0 else 1) is a SECOND legitimate witness, distinct from the agent's Vstar
  because it varies in t (Vsharp_legit). It separates (Vsharp_separates, Vsharp_nonzero_on_jump), and
  live_of_choice_eq_Vsharp says that if the choice is Vsharp, the live wall holds. All kernel three. So truth does not
  depend on one hand-picked Vstar: any witness that is nonzero somewhere on every non-constant path makes the wall true.
- C5 live_exists_forces_zero: horizontalLift_exists_unconditional.{0,0,0} → ∀ σ t on Z2, pathVelocity_coords σ t = 0,
  through an identity bundle PUnit-bundle Z2 → Z2 built for the CURRENT PrincipalBundle, including division_continuous.
  live_pair_unsat': (live existence) → (live uniqueness) → False, kernel three + placeholder. This is an independent
  re-derivation of the agent's live_pair_unsat by a different route: the existence side pins the choice to zero on Z2,
  and C2 refutes uniqueness there.
- Correction to my own C1 note: positive control 2 (rfl between two proofs of PathVelocityCoordsProperty Z2) only
  shows the wrapper is live. It holds by proof irrelevance, which is exactly why the choice cannot see the zero witness.
  The fact that the proof term IS the zero witness is read off the source (Connection.lean), not off that control.
  The probe docstring was corrected and the file recompiled.

## S2-4 Whole-environment scan: no legitimate axiom constrains the choice (skeptic2/S2EnvScan.lean, exit 0; S2EnvScan.out)
- Ran under `import PhysProof` (the full library). Every axiom in the environment was walked (182 in all, Lean core
  included). The walk follows each statement's constants and definition VALUES transitively, looking for
  pathVelocity_coords / PathVelocityCoordsProperty(.assignment) / pathVelocity / HorizontalPath.
- Result: NO axiom reaches the velocity choice. Exactly two PhysProof theorems have a direct sorryAx and a statement
  that reaches it: horizontalLift_exists_unconditional and horizontalLift_unique (the pair itself).
- Controls: horizontalLift_unique reaches (true, as expected); LieAlgValued1FormIsSmooth.placeholder does not (false, as
  expected); parallelTransport_const_loop reaches through the parallelTransport def (true, as expected).
- So "constant-path vanishing is the only constraint on the choice" holds for the whole built library, not only for
  the probe's import cone. The only things that pin the choice are the two sorrys, which pin it in OPPOSITE directions
  (C5 / pair_unsat). This was the main "missed hypothesis" route that could have flipped the verdict, and it is closed.
  A grep-level scan of the axiom statements in source agreed: only LieAlgValued1FormIsSmooth.placeholder and
  gribov_no_global_gauge_axiom mention the fibre-bundle names, and neither mentions the velocity.

## S2-5 Restatement check: Option A cannot repair EXISTENCE (S2Indep.lean §C6, exit 0, 0 sorryAx)
- exists_schema_iff_zero: for EVERY velocity family V (universe 0), the existence statement with velocity V holds iff
  V ≡ 0 on every topological space. Axioms: kernel three + placeholder.
  - (→) exists_schema_forces_zero: over the identity bundle PUnit-bundle P → P, built generically as idBundleOn P, the
    only lift of σ is σ itself, and connectionForm_apply_coords makes every ω the identity on coordinates.
  - (←) exists_schema_true_at_zero: kernel three.
  - Sharpness: exists_schema_false_at_Vsharp.
  - live_exists_iff connects this to the live sibling.
- Consequence for the first agent's restatement sketch: Option A (make V an explicit derivative) repairs UNIQUENESS
  only. With ANY V that is nonzero somewhere, a genuine derivative included, existence as typed stays false. The
  second defect on the existence side is the placeholder coupling: LieAlgebraOf G := ℕ → ℝ even for G = PUnit, and
  fundamentalVectorField = identity on coordinates, so reproduces_fundamental forces ω = id. Only a restatement where
  horizontality is read in the FIBRE coordinate fixes both halves at once. That is Option B / the s797
  HorizontalVelocity interface, where for G = PUnit the fibre coordinate is constant. The first agent's sketch says
  this in part ("existence becomes false under Option A with a vanishes-only-on-constants V"). The correct, stronger
  statement is "false under Option A for every V ≢ 0".

## SKEPTIC 2 verdict: NOT REFUTED
- Both of the agent's probes recompile in skeptic2/ with exit 0 and byte-identical #print axioms output, with no
  sorryAx. They test the current statement: the oleans are fresh and every bundle carries the s919
  division_continuous field.
- The independent re-derivation agrees on every load-bearing claim. It does not reuse the agent's schema, and it uses
  a different second witness (Vsharp, not Vstar).
  - Choice zero on Z2 ⇒ wall false.
  - Choice separating ⇒ wall true.
  - Both readings are legitimate witnesses, and nothing definitional reaches the zero witness.
  - The live sorry pair is jointly unsatisfiable, re-derived by a different route.
- No legitimate axiom in the full library constrains the choice (S2-4). The alternative explanations I tested do not
  change the verdict: a missed field (HorizontalPath has 3 fields, none of them continuity), a missed instance (the
  choice ignores topology), a stale olean (no), the new PrincipalBundle field (filled), and an axiom that pins the
  choice (none).
- The reclassification follows: genuine_open → statement_finding (choice-dependent). No honest proof or refutation of
  the typed statement can exist without first fixing the choice. The NOTE "the STATEMENT is true classical mathematics"
  is false as typed. The parallelTransport_const_loop sentence "becomes a genuine theorem when charter Layer 7 closes
  the two sorrys" is false as typed, because the two sorrys cannot both be closed.
- Refinement, not refutation: see S2-5. Option A of the restatement sketch is insufficient for existence for every V,
  not just for vanishes-only-on-constants V.
- Still UNCHECKED, as the agent said: the metatheoretic independence claim, i.e. that Lean proves neither the
  statement nor its negation. The kernel evidence is the two-witness split plus the axiom scan. Whether there are
  set-theoretic models that pick either witness is argued, not checked.
