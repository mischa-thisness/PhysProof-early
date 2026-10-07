# s920 wall re-verification — verdicts

Seven open, non-permanent sorrys (every target the s920 plan marked FATIGUED), each re-verified by one agent with
kernel-checked probes (compiled with `probe.sh`, `lake env lean` on the s920 build) and attacked by two independent
skeptics who re-ran the probes and wrote their own. Every verdict below survived both skeptics. Author of this summary:
Claude Opus 5.5 (orchestrator), session 920, 2026-10-06. Workers ran on the session model (Fable credits were exhausted).

| Wall | Verdict | Skeptics |
|---|---|---|
| `horizontalLift_unique` | CHOICE_DEPENDENT | not refuted, not refuted |
| `horizontalLift_exists_unconditional` | CHOICE_DEPENDENT | not refuted, not refuted |
| `Wightman_massGap_implies_OS_massGap` | PROVABLE_AS_STATED_DEGENERATE | not refuted, not refuted |
| `haagKastler_is_lcqft_on_minkowski_unconditional` | PROVABLE_AS_STATED_DEGENERATE | not refuted, not refuted |
| `self_verification_chain` | PROVABLE_AS_STATED_DEGENERATE | not refuted, not refuted |
| `latticeGapSurvivesContinuumLimit_unconditional` | PROVABLE_AS_STATED_DEGENERATE | not refuted, not refuted |
| `uv_stability` | PROVABLE_AS_STATED_DEGENERATE | not refuted, not refuted |

## horizontalLift_unique (PhysProof/Geometry/FiberBundle/Connection.lean:1608)

**Verdict:** CHOICE_DEPENDENT

**Summary.** Everything below compiles in META/s920-wall-reverify/horizontalLift_unique/HLUChoice.lean and HLUPair.lean. Both exit 0 and neither closure contains sorryAx. Every closure is the kernel three, plus LieAlgValued1FormIsSmooth.placeholder wherever a concrete ConnectionForm has to be built. That axiom is consistent (s919 gave the model True) and cannot be avoided, because the predicate is opaque.

(1) The live statement is the schema at the chosen velocity. live_iff_schema proves (type_of% @horizontalLift_unique.{u,v,w}) ↔ UniqSchema liveV. Here UniqSchema V is the same statement with the velocity coordinates replaced by an arbitrary family V. liveV P is pathVelocity_coords, which is rfl-equal to Classical.choose (pathVelocity_coords_property P).

(2) Horizontality is just vanishing velocity. horizontal_iff shows that for every connection form, ω.form.apply q ⟨q,c⟩ = 0 ↔ c = 0; the proof uses reproduces_fundamental. So a path is horizontal exactly when V vanishes on it at every t.

(3) The schema is false at V0, the all-zero assignment. V0 is literally the term pathVelocity_coords_property is proved by (V0_mem_property). The concrete counterexample is schema_false_at_zero:
- G = P = Multiplicative (ZMod 2), M = Unit, bundle probeUnitBundle, connection canonicalConnection.
- The base path is constant. One lift is the constant 1; the other is jumpLift x2, which is 1 at t=0 and x2 afterwards.
- zero_counterexample_data instantiates every hypothesis, so the refutation is not vacuous.
- schema_false_at_zero_of is a pure-kernel version that works for any ω.

(4) The schema is true at Vstar, which is 0 on constant paths and 1 on all others. Vstar also satisfies PathVelocityCoordsProperty (schema_true_at_Vstar, Vstar_mem_property, all universes, kernel three). Vstar_hyps_inhabited checks the hypotheses there are satisfiable. live_choice_dependent bundles (1)–(4) together.

(5) Bounds on the live statement:
- Sufficient (live_of_kernel_const): if pathVelocity_coords vanishes identically only on constant paths, the live statement holds.
- Necessary (live_forces_nonzero_velocity): the live statement forces pathVelocity_coords to be nonzero somewhere on every non-constant path of every topological group.

(6) Side finding: this wall and its sibling cannot both be true. The sibling horizontalLift_exists_unconditional depends on the choice the opposite way: it is true at V0 (exists_true_at_zero) and false at Vstar (exists_false_at_Vstar, on idBundle Z2, a PUnit-bundle Z2 → Z2 that the probe builds). pair_unsat shows the two schemas are jointly unsatisfiable for every V that vanishes on constant paths. live_pair_unsat specialises this to the two live sorry statements at universes 0, taking them as hypotheses so no False enters the environment. So proving this wall as typed would refute its sibling (live_unique_refutes_exists). This is the s787/s788 argument against the deleted axiom pair (BundleHorizontalLift §S5e), and it still applies to the sorry pair that replaced them in s840.

**Exact characterisation.** horizontalLift_unique.{u,v,w} ↔ ZUniq pathVelocity_coords (live_iff_zuniq), where ZUniq V := ∀ G P M (PB : PrincipalBundle G P M) (l₁ l₂ : Icc 0 1 → P), (∀ t, PB.proj (l₁ t) = PB.proj (l₂ t)) → (∀ t, V P l₁ t = fun _ => 0) → (∀ t, V P l₂ t = fun _ => 0) → l₁ 0 = l₂ 0 → l₁ = l₂. The connection form and the base path drop out. In words: over every principal bundle, two fibrewise-parallel paths that start at the same point and on which Classical.choose's velocity vanishes identically are equal. Choice-dependence form (live_choice_dependent): live ↔ UniqSchema(Classical.choose …); this is false at V0 and true at Vstar, and both satisfy the only constraint on the choice.

**Reclassification.** This should move out of genuine_open to statement_finding (choice-dependent), and the restatement needs an owner decision. The NOTE that "the STATEMENT is true classical mathematics (K&N I Prop II.3.2)" is false as typed. The statement's truth is the identity of a Classical.choose witness, in the same way s919 found transferMatrix_contraction_axiom ↔ Measure.haar univ = 1. It is also jointly unsatisfiable with horizontalLift_exists_unconditional, which means that whichever choice Lean's Classical.choose makes, at most one of the two can ever be closed as typed.

Consequences:
- The parallelTransport_const_loop docstring (Connection.lean ~1755) says the result "becomes a genuine theorem when charter Layer 7 closes the two sorrys". That is false. parallelTransport_const_loop and holonomyGroup_one_mem consume both sorrys, so they rest on a jointly unsatisfiable pair, just as they did before s840.
- The real referent stays charter Layer 7: horizontality defined by an actual derivative. Its in-tree genuine grades are HorizontalLiftPicard.horizontalLift_Icc_unique_of_linear (s850), UnitaryBundleLift.solOdeUnitary_unique_on_window (s851), and the s797 derivative-based HorizontalVelocity interface.
- Recommendation: no further proof effort on this marker. Re-type the sibling wall together with this one.
- This probe is not a landable proof of the wall, and none should be landed. schema_true_at_Vstar proves only a degenerate reading, at a hand-picked velocity.

**Restatement sketch.** Option A (honest interim, cheap): make the velocity an explicit parameter. Define HorizontalPathV (V) ω γ, with is_horizontal stated as ω.form.apply (l t) ⟨l t, V P l t⟩ = 0, and state uniqueness under a hypothesis that V is a genuine derivative. For example: V P σ t is the chart-coordinate derivative of a C¹ σ under a LocallyTrivialPrincipalBundle chart; or, minimally, the hypothesis that V vanishes identically only on constant paths along each fibre direction. Then retire both pathVelocity_coords sorry walls together.

Option B (charter Layer 7): replace pathVelocity_coords with mfderivWithin under the smooth-manifold structure on P, or use the s797 HorizontalVelocity chart-local derivative interface, over a normed or matrix structure group. Restate both walls over that, and add a continuity/C¹ field to HorizontalPath.lift. The uniqueness half then follows from horizontalLift_Icc_unique_of_linear (Gronwall), patched chart by chart.

Either way, existence and uniqueness have to be restated together. As typed they are jointly unsatisfiable (live_pair_unsat), and under Option A with a vanishes-only-on-constants V the existence statement becomes false (exists_false_at_Vstar).

**Unchecked.** 1. UNCHECKED (metatheory): the claim that Lean can neither prove nor refute the live statement. The standard argument: Classical.choice is uninterpreted, so in set-theoretic models the global choice function can be chosen to pick V0 or Vstar on the subtypes {V // vanishes on constants}. Inside Lean, the kernel-checked content is that both candidates satisfy the only constraint on the choice, with opposite truth values.
2. The exact characterisation ZUniq still quantifies over principal bundles. It is not reduced to a bundle-free property of pathVelocity_coords. The two bounds are kernel-checked: "vanishes only on constants, on every space" implies the live statement, and the live statement implies "vanishes only on constants, on every topological group". The gap between them (spaces that are not topological groups but carry non-trivial bundles) is not closed.
3. The refutation, the pair result and the necessary bound are checked at universes 0 (or u = v); the iffs and the Vstar truth hold at all universes.
4. Nothing was written to tracked files; the docstring and NOTE corrections are left to the orchestrator.
5. Existence's choice-dependence (side finding) was checked here only as context. Its own wall record, if any, should cite HLUPair.lean.

**Probes:** `META/s920-wall-reverify/horizontalLift_unique/HLUChoice.lean` (exit 0); `META/s920-wall-reverify/horizontalLift_unique/HLUPair.lean` (exit 0)

**Skeptic 1** (refuted=False): The CHOICE_DEPENDENT verdict holds up. Every claim that carries weight was reproduced by compiled probes.

**Statement and definitions re-read**
- The universe order of horizontalLift_unique is G, P, M, which matches the schemas.
- HorizontalPath.is_horizontal uses pathVelocity_coords, which is Classical.choose of PathVelocityCoordsProperty. That property only constrains constant paths and ignores the topology instance.
- reproduces_fundamental gives `ω.form.apply q ⟨q,c⟩ = ⟨c⟩` for every ω, so horizontality just means the velocity coordinates vanish.
- No axiom in the import closure constrains the choice. The only one is the opaque-Prop placeholder LieAlgValued1FormIsSmooth.placeholder.
- The oleans are newer than their sources and Connection.lean is clean in git, so the probes ran against the live statement.

**Original probes re-run**
- Byte-identical copies of HLUChoice.lean and HLUPair.lean in skeptic1/ both exit 0 with no sorryAx.
- Their output matches the original .out files exactly, apart from the path prefix.

**Independent re-derivation (skeptic1/SkepticHLU.lean, exit 0)**
This probe reuses none of the original constructions (V0, Vstar, jumpLift, canonicalConnection, unitBundle, idBundle).
- `#print axioms horizontalLift_unique` shows sorryAx, so the wall is still open.
- liveStmt_eq: a hand transcription of the source statement is rfl-equal to `type_of% @horizontalLift_unique.{u,v,w}`.
- live_iff_atV and horiz_iff match the original's live_iff_schema and horizontal_iff.
- atV_zero_false refutes the schema at zero velocity with **continuous** lifts (ramp t = ofAdd t versus the constant 1 in Multiplicative ℝ). So the original refutation does not depend on its discontinuous jump lift, and adding a continuity field alone would not fix the statement.
- atV_Wpos_true proves the schema at a second nonzero witness, Wpos s t = if s t = s 0 then 0 else 1, at all universes, with a non-vacuity witness and a control.
- clause_does_not_prove and clause_does_not_refute: the constant-path clause entails neither the schema nor its negation.
- exV_false_of_nullConst: existence fails for every velocity whose null paths are constant. This generalises exists_false_at_Vstar.
- pair_false and live_pair_false re-derive the joint unsatisfiability of the two walls at universe 0.
- A fail_if_success check confirms pathVelocity_coords does not reduce to the zero term by rfl.

**Remaining caveats (none overturns the verdict)**
- Independence at the metatheory level is still UNCHECKED, as the verdict itself says. The standard model argument works because Vstar and Wpos have choice-free meanings and the property ignores the topology.
- "V0 is literally the proof term" comes from reading the source, not from a probe. It carries no weight anyway: proof irrelevance means Classical.choose cannot see the proof term.
- "Just as before s840" overstates the parallel. Before s840 the environment itself was inconsistent; now it is consistent, but the two sorrys cannot both be closed as typed.

**Skeptic 2** (refuted=False): The CHOICE_DEPENDENT verdict holds. I re-ran both of the agent's probes and they still compile, and my independent probes agree with every load-bearing claim.

1. Re-runs. I copied HLUChoice.lean and HLUPair.lean to skeptic2/ and compiled them with probe.sh. Both exit 0. The #print axioms output is byte-identical to the agent's .out files apart from the path, and has 0 sorryAx. The oleans for Connection, HorizontalLiftGap and PrincipalBundle are newer than every source mtime, and the FiberBundle tree is clean in git. The probe bundles fill the s919 division_continuous field. So the probes test the current statement.

2. Re-read of the definitions.
- HorizontalPath has exactly three fields (lift, covers, is_horizontal) and no continuity field.
- pathVelocity_coords is Classical.choose of PathVelocityCoordsProperty P. The body of that property never uses the topology.
- Every ConnectionForm is the identity on coordinates at its own base point. This was already in-tree as connectionForm_apply_coords and horizontality_iff_velocity_zero.

3. Independent re-derivation (skeptic2/S2Indep.lean, exit 0, 0 sorryAx). It does not reuse the agent's UniqSchema or horizontal_iff. It works from the live HorizontalPath structure and the in-tree lemmas.
- C1, controls. rfl, funext+rfl, unfold+simp and decide all fail to show pathVelocity_coords (P:=Z2) equals the zero map, while positive controls in the same wrapper succeed. My first draft of this control was inert; the positive control caught that before I made any claim.
- C2. If the choice is identically zero on Z2, the live wall is false (live_false_of_choice_zero). The two lifts are built over probeUnitBundle.
- C3. If the choice vanishes identically only on constant paths, the live wall is true (live_of_choice_separates, kernel three).
- C4. A second legitimate witness, Vsharp σ t = (if σ t = σ 0 then 0 else 1), is different from the agent's Vstar and also makes the wall true (Vsharp_legit, Vsharp_separates, live_of_choice_eq_Vsharp). So the truth reading does not depend on one hand-picked witness.
- C5. live_exists_forces_zero together with C2 gives live_pair_unsat'. This re-derives the agent's pair-unsatisfiability by a different route.

4. Whole-library scan (skeptic2/S2EnvScan.lean, under `import PhysProof`, exit 0). I walked all 182 axioms, following statement constants and definition values transitively. No axiom reaches pathVelocity_coords, PathVelocityCoordsProperty, pathVelocity or HorizontalPath. The only theorems with a direct sorryAx whose statement reaches the choice are horizontalLift_exists_unconditional and horizontalLift_unique. Positive and negative controls behave as expected. This rules out the main way a missed hypothesis could have flipped the verdict.

5. The reclassification follows: genuine_open → statement_finding (choice-dependent). The NOTE "the STATEMENT is true classical mathematics" is false as typed. So is the parallelTransport_const_loop sentence "becomes a genuine theorem when charter Layer 7 closes the two sorrys".

Refinement, not a refutation (S2-5). exists_schema_iff_zero shows that, for every velocity family V, the existence statement holds iff V ≡ 0. The agent's Option A (an explicit derivative-like V) therefore repairs uniqueness only. Existence stays false for every nonzero V, because the placeholder LieAlgebraOf ℕ→ℝ together with reproduces_fundamental forces ω = id on the identity bundle. Only a fibre-coordinate restatement fixes both halves: Option B, or the s797 HorizontalVelocity interface.

Still UNCHECKED, as the agent also says: the metatheoretic claim that Lean can neither prove nor refute the statement.

All notes are in META/s920-wall-reverify/horizontalLift_unique/SKEPTIC2.md.

## horizontalLift_exists_unconditional (PhysProof/Geometry/FiberBundle/Connection.lean:1586)

**Verdict:** CHOICE_DEPENDENT

**Summary.** Everything below compiled with exit 0, and no theorem I claim has sorryAx in its #print axioms. Notes are in /home/mischa/projects/PhysProof/META/s920-wall-reverify/horizontalLift_exists_unconditional/NOTES.md.

(1) The connection plays no role (theorem body_iff, pure kernel). For any bundle, connection ω, path γ and start p₀, the wall's body holds iff there is a path σ with σ 0 = p₀, proj ∘ σ = γ, and pathVelocity_coords σ t = 0 for every t. The reason is that reproduces_fundamental fixes ω completely at tangent vectors based at their own point (the existing theorem horizontality_iff_velocity_zero).

(2) Exact characterisation (theorem wall_iff_zeroReading). The live statement, at universes (u,v,v), is equivalent to: for every total space P : Type v, the velocity assignment picked by Classical.choose is identically zero. A second theorem, zeroReading_iff_choose_eq_zero, rewrites that as (pathVelocity_coords_property P).choose = fun _ _ _ => 0.
- The backward direction (wall_of_zeroReading) is pure kernel and holds at every universe. Its proof is a pointwise, discontinuous lift (Function.surjInv of proj_surjective), which works because HorizontalPath has no continuity field.
- The forward direction instantiates the wall at the identity bundle P → P with structure group PUnit. Its hypothesis-form version, zeroReading_of_wall_of_form, is pure kernel. The placeholder axiom LieAlgValued1FormIsSmooth.placeholder enters only to build one ConnectionForm.
- The velocity also ignores the topology on P (pathVelocity_coords_topology_free, proved by rfl).

(3) Which way it goes depends on choice. Two assignments both satisfy the entire specification that PathVelocityCoordsProperty carries: zero (Vzero_spec) and the indicator of a non-constant path (Vind_spec).
- Under zero, the body holds for every bundle (bodyV_zero).
- Under the indicator, the body fails at the identity bundle on Bool with the path jump t = decide (t = 1) (bodyV_ind_fails). The hypothesis proj p₀ = γ 0 is met by rfl (bodyV_ind_hyp), so the failure is not vacuous.

(4) Joint refutation with horizontalLift_unique (theorem walls_jointly_refuted, plus its pure-kernel form walls_jointly_refuted_of_forms): the two statements cannot both hold at universes {0,0,0}. The velocity depends only on the type P, not on the bundle. Existence at the identity bundle on Multiplicative (ZMod 2) forces the zero assignment on that type. Uniqueness at the group-over-a-point bundle on the same type then equates the constant lift at 1 with the jumping lift to some x ≠ 1.
- So the lead's hoped-for single V that makes both true (for example "indicator of not being a canonical lift") cannot exist, because V cannot see the bundle.
- library_sorry_pair_proves_False derives False from the two live sorry'd theorems. It is a demonstration, not a claim, and carries sorryAx by construction.
- Each wall on its own does have a consistent reading: wallUnique_of_constReading (pure kernel) shows uniqueness holds whenever only constant paths have zero velocity.

(5) Two prose defects. The wall's docstring cites a smooth companion `horizontalLift_exists_smooth` in HorizontalLiftPicard.lean, and no such declaration exists: Lean reports an unknown identifier, and grep finds the name only in that docstring. Separately, the docstring of parallelTransport_const_loop says the s840 change left "visible debt, no longer an inconsistency" that "becomes a genuine theorem when charter Layer 7 closes the two sorrys". As typed, the two sorrys can never both be closed. The s840 deletion turned the jointly inconsistent axiom pair from BundleHorizontalLift.lean § S5e into a jointly inconsistent sorry pair.

**Exact characterisation.** WallExists.{u,v,v} ↔ ∀ (P : Type v) [TopologicalSpace P], ∀ σ t, pathVelocity_coords σ t = fun _ => 0. This is equivalent to (pathVelocity_coords_property P).choose = fun _ _ _ => 0 on every P : Type v. The ← direction holds at all universes (u,v,w). Also kernel-checked: ¬(WallExists.{0,0,0} ∧ WallUnique.{0,0,0}).

**Reclassification.** Move to statement_finding / needs restatement (owner decision); this is not a genuine open wall. As typed, the statement is not about ODEs or Kobayashi–Nomizu II.3.1. It is equivalent to "Classical.choose returned the zero velocity assignment on every type", which Lean can neither prove nor refute. It is also jointly refuted with horizontalLift_unique, so the charter Layer 7 plan of closing both sorrys is impossible as stated, and further proof effort on this marker is wasted. Do NOT land wall_of_zeroReading as a proof: it needs the undecidable zero reading, and even under that reading the lift is a degenerate pointwise, discontinuous choice. The named restatement referent already exists and is proved at abelian grade: HorizontalLiftDerivExistenceProperty / horizontalLift_deriv_existence (HorizontalVelocity.lean, s799), with its uniqueness partner horizontalLift_deriv_uniqueness. Both are pure kernel and mutually consistent. Two prose fixes are owed: the wall docstring's phantom citation `horizontalLift_exists_smooth`, and parallelTransport_const_loop's "no longer an inconsistency" claim (holonomyGroup_one_mem is affected as well).

**Restatement sketch.** Replace the Classical.choose velocity with a real derivative, and give the lift continuity through local triviality. Concretely, re-point the marker (and parallelTransport / holonomy) to: ∀ (LTB : LocallyTrivialPrincipalBundle G P M ι) (connection data A in the charts, with bounds and continuity) (γ : ℝ → M) (hγ : Continuous γ) (p₀) (hp₀ : LTB.proj p₀ = γ 0), HorizontalLiftDerivExistenceProperty LTB A γ p₀. This is already proved for G = Multiplicative E (horizontalLift_deriv_existence). The genuinely open part is the non-abelian / general-linear bundle grade. The chart-local general-linear existence is exists_horizontalLift_Icc_zero_one_of_linear in HorizontalLiftPicard.lean; it still needs patching across charts. Pair it with HorizontalLiftDerivUniquenessProperty, which is not refuted by a single-point base, rather than with horizontalLift_unique. A cheaper alternative: keep the topological type but add a continuity field to HorizontalPath and define horizontality through a bundle-dependent derivative. Pinning pathVelocity_coords to zero is not a fix, because it makes horizontalLift_unique false.

**Unchecked.** Three things are unchecked.
- The metatheoretic independence claim: that neither "∀ P, choose = 0" nor its negation is provable in Lean. It rests on the standard fact that a set-theoretic model may interpret Classical.choice as any choice function; this was not kernel-checked.
- The forward direction of the characterisation (wall ⇒ zero reading) was checked only at M in P's universe (WallExists.{u,v,v}). Mixed universes w ≠ v were not characterised; there only the backward direction is proved.
- I did not re-scan the whole environment for declarations whose closure contains both sorrys. Only parallelTransport_const_loop was read directly; holonomyGroup_one_mem is inferred from its own docstring.

**Probes:** `META/s920-wall-reverify/horizontalLift_exists_unconditional/hle_char.lean` (exit 0); `META/s920-wall-reverify/horizontalLift_exists_unconditional/hle_pure.lean` (exit 0); `META/s920-wall-reverify/horizontalLift_exists_unconditional/hle_names.lean` (exit 1)

**Skeptic 1** (refuted=False): The CHOICE_DEPENDENT verdict survives every attempt to refute it.

1. **Re-runs.** I copied all three probes to skeptic1/ and re-ran them with probe.sh. The outputs are identical to the originals.
   - hle_char: exit 0, all 12 axiom lines match.
   - hle_pure: exit 0.
   - hle_names: exit 1, and the only error is the intended unknown identifier `horizontalLift_exists_smooth`.

2. **The one defect found is cosmetic.** The verdict's WallExists/WallUnique are hand transcriptions, and they are not definitionally the live types.
   - The live constants bind `{P} {M} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]`, because the source declares `{P M : Type*}` together. The transcription puts `{M}` after P's instances.
   - So `Iff.rfl` fails (sk_indep.out.run1). sk_univ shows the universe order (G, P, M) = (u_1, u_2, u_3) is as the verdict assumed.
   - The two statements are logically equivalent: the binders are independent and only reordered. fidelity_exists and fidelity_unique prove this both ways, pure kernel. The verdict's `example`s certify live ⇒ transcription, which is the direction its refutations need.

3. **Independent re-proof on the live types (sk_indep.lean, exit 0, no sorryAx).** All statements use `type_of%` of the live constants, so no transcription is involved.
   - The horizontality ⇔ zero-velocity step is re-derived inline from reproduces_fundamental.
   - The connection, the trivial-group bundle (any continuous bijection as projection), the Classical.choose lift and the jump lift are all my own.
   - body_iff and horizontality_iff_velocity_zero are not used, and HorizontalLiftGap is not imported.
   - Results:
     - live_iff_zero: the verdict's exact characterisation at (u,v,v). Its ← direction, live_of_zero, is pure kernel at every universe.
     - live_pair_refuted: ¬(LiveExists.{0,0,0} ∧ LiveUnique.{0,0,0}), with every instance built explicitly, so it is non-vacuous.
     - live_forces_zero_toAdd: the forcing also works with projection `toAdd` rather than `id`, so it is not an identity-bundle artefact.
     - zero_pin_breaks_unique: fixing the velocity at zero makes uniqueness false.
     - two_witnesses: zero and Vind both satisfy the specification, and they differ.
     - Vind_zero_const: under Vind, a zero-velocity path is constant, so the "consistent reading for uniqueness alone" claim holds at the witness level.
   - The placeholder axiom enters only through the ConnectionForm's default `smooth` field. LieAlgValued1FormIsSmooth is an opaque Prop, so the axiom is consistent.

4. **Source checks.**
   - No axiom anywhere in PhysProof/ mentions pathVelocity, HorizontalPath or parallelTransport. This includes axioms whose statements span several lines. So nothing in the axiom base pins the Classical.choose witness.
   - `horizontalLift_exists_smooth` appears only in the wall's docstring (Connection.lean:1575). The phantom citation is confirmed.
   - holonomyGroup_one_mem calls parallelTransport_const_loop at Connection.lean:1834. The part the verdict left "inferred" is now confirmed by reading the source.
   - Extra stale prose not in the verdict: ParallelTransportAlong.lean:230 still says parallelTransport_const_loop is "sorry-free and vacuous". It has carried sorryAx since s840.

5. **Observation.** The forcing instance has to be a trivial-group bundle: an injective projection forces G to be trivial. The argument then relies on LieAlgebraOf PUnit still carrying ℕ→ℝ coordinates. That is a defect of the placeholder framework. It does not weaken the verdict, because the live statement as typed quantifies over every G, PUnit included. It reinforces the verdict's point that the statement is not about K&N II.3.1.

Still unchecked, as the verdict itself says: whether "choose = 0" is independent of Lean (a metatheoretic question), and the forward direction at mixed universes w ≠ v.

Notes are in /home/mischa/projects/PhysProof/META/s920-wall-reverify/horizontalLift_exists_unconditional/SKEPTIC1.md and the probes are in skeptic1/.

**Skeptic 2** (refuted=False): I could not refute the CHOICE_DEPENDENT verdict. Every probe it cites reproduces, and my own probes strengthen it.

**What I re-read:** the live statement and every structure it uses (HorizontalPath, ConnectionForm, LieAlgValued1Form, PrincipalBundle with the s919 division_continuous field, PathVelocityCoordsProperty). No field, instance or hypothesis is missing.
- HorizontalPath has no continuity field.
- The velocity spec has one clause: it vanishes on constant paths.
- The in-tree theorems connectionForm_apply_coords and horizontality_iff_velocity_zero already make ω the identity on tangent vectors based at their own point.
- I scanned every axiom in PhysProof/**/*.lean. None pins the Classical.choose witness. The only matches are the opaque-smoothness placeholder and the Gribov axiom, which quantifies over topologies on ConnectionForm.
- The in-tree § S5e docstring already says "Existence entails the zero reading, so the two axioms contradict each other outright". The verdict transfers that from the deleted axiom pair to the live sorry pair.

**Re-runs:** verbatim copies of hle_char.lean and hle_pure.lean in skeptic2/ compile with exit 0, and their #print axioms output matches the originals line for line.

**s2_extra.lean (exit 0):**
- **Cache-defect check.** Because of the s919 Lean axiom-cache defect, I wrote an uncached worklist walk over each constant's type, value, constructors and recursor rules. On all 18 claimed theorems, plus horizontalLift_deriv_existence and horizontalLift_deriv_uniqueness, it agrees exactly with collectAxioms. Its controls (wallExists_live, library_sorry_pair_proves_False and the wall itself) do show sorryAx, so it detects sorry. Nothing is hidden.
- **Every universe triple.** I added the bundle ULift.{v} Bool → ULift.{w} Bool with structure group PUnit.{u+1}.
  - zeroReading_ulift_of_wall: WallExists.{u,v,w} implies the zero reading on ULift Bool.
  - wall_false_of_choose_eq_Vind: if choose returns Vind (the indicator of a non-constant path) on ULift Bool, then ¬WallExists.{u,v,w}.
  - Vind_is_spec_witness_ne_zero: Vind satisfies the whole spec and is not zero.
  - So at every (u,v,w) the wall's truth value is fixed by which witness choose returns. Previously this was shown only at (u,v,v).
- **Name search.** Across the whole loaded environment, the only names containing "exists_smooth" are 12 Mathlib constants. `horizontalLift_exists_smooth` was planned in s670 and never declared, so the docstring's citation is phantom.

**s2_closure.lean (exit 0):** I walked all 541 loaded PhysProof theorems and defs. Exactly two reach both sorry'd walls: parallelTransport_const_loop and holonomyGroup_one_mem. This confirms the verdict's inference about holonomyGroup_one_mem.

**Extra stale prose I found:**
- ParallelTransportAlong.lean:230 calls parallelTransport_const_loop "sorry-free and vacuous (s788)"; it now reaches both sorrys, so it is not sorry-free.
- holonomyGroup_one_mem's docstring still says "VACUOUS AS OF SESSION 788" and names the deleted axioms.
- LocalTriviality.lean:34 says the wall is unclosable because PrincipalBundle has no charts. The probes show charts are irrelevant: the wall fails under Vind on trivially chartable identity bundles and holds chart-free under the zero reading. I did not build a chart-carrying copy of the statement, so this last point is an inference.

**Qualification, not a refutation:** the proposed restatement, HorizontalLiftDerivExistenceProperty, uses connection data A per chart with no compatibility on overlaps, and lets the prover choose which chart to use on each window. It is a sound, proved derivative-grade statement, but weaker than Kobayashi–Nomizu II.3.1 until an overlap compatibility law is added.

**Still unchecked:** the metatheoretic claim that Lean can neither prove nor refute "choose = 0". The reclassification (statement finding, needs restatement, do not land wall_of_zeroReading) follows from the compiled evidence.

Notes are in META/s920-wall-reverify/horizontalLift_exists_unconditional/SKEPTIC2.md; probes and outputs are in skeptic2/.

## Wightman_massGap_implies_OS_massGap (PhysProof/Physics/QFT/Axioms/Reconstruction.lean:2062)

**Verdict:** PROVABLE_AS_STATED_DEGENERATE

**Summary.** Everything below is kernel-checked in two probes. Both exit 0, and #print axioms gives only [propext, Classical.choice, Quot.sound], with no sorry and no project axiom. The source files are clean in git and their oleans are newer than the sources.

(1) The live statement is provable exactly as written. `S920Wall.wall_provable : type_of% @PhysProof.Wightman_massGap_implies_OS_massGap.{u,v}` is closed by `fun _qft _Δ hΔ _ => ⟨trivialOSTheory, trivialOSTheory_hasMassGap hΔ⟩`. Neither `_qft` nor `_hqft` is used. This is the same vacuous close the 2026-06-11 audit reverted, so it is degenerate and must not be landed as a genuine proof.

(2) New result, stronger than the s919 lemma: every OSTheory has schwingerFn n ≡ 0 for all n ≥ 1, with no mass-gap hypothesis and no integral involved (`OSTheory_schwinger_eq_zero`). The proof uses only two fields. `schwinger_linear` gives linearity over every function ℝ^{4n} → ℝ. `euclidean_covariance` at R = 1, with a = the unit time vector, gives invariance under one fixed translation τ. Every g can then be written as F − F∘τ: take the discrete antiderivative along ⌊x₀⌋ from a base point that τ leaves fixed (`linear_invariant_zero`, `antiDeriv_step`). Hence S(g) = S(F) − S(F∘τ) = 0. The s919 `os_hasMassGap_schwinger_two_eq_zero` follows as a special case without its gap hypothesis (`s919_lemma_recovered`).

(3) OSTheory has exactly one inhabitant. S₀ is linear on functions on the one-point space ℝ^{4·0}, so S₀ f = f 0 · S₀ 1 = f 0. Therefore os.schwingerFn = trivialSchwingerFunction (`OSTheory_schwingerFn_eq`), and proof irrelevance then gives `OSTheory_eq_trivial : ∀ os, os = trivialOSTheory`, plus a `Subsingleton OSTheory` instance.

(4) Exact characterisations:
- `OSTheory_hasMassGap_iff`: os.hasMassGap Δ ↔ 0 < Δ, for every os.
- `OSTheory_hasMassGapWithConstant_iff`: os.hasMassGapWithConstant Δ C ↔ 0 < Δ ∧ 0 < C.
- `wall_conclusion_iff`: (∃ os, os.hasMassGap Δ) ↔ 0 < Δ.
- `wall_conclusion_iff_trivial`: the same conclusion ↔ trivialOSTheory.hasMassGap Δ.

(5) The intended mathematics cannot even be stated on this type:
- `any_wick_map_is_gapped`: any map WightmanTheory FI H → OSTheory sends every theory to one that is gapped at every Δ > 0. Restating the wall as (osFromWightman qft).hasMassGap Δ would therefore be degenerate too.
- `no_OSTheory_carries_nonzero_two_point` (non-vacuity shown by `nonzero_two_point_exists`): no OSTheory has a nonzero S₂. So a faithful Wick rotation of any theory whose two-point function is nonzero is not an OSTheory at all.

The answer to the lead question: the s919 result does more than make the conclusion trivially satisfiable. The whole OS side of this bridge reduces to a single object.

**Exact characterisation.** ∀ os : OSTheory, os = trivialOSTheory (OSTheory_eq_trivial). Hence for every os and Δ: os.hasMassGap Δ ↔ 0 < Δ (OSTheory_hasMassGap_iff), and the wall's conclusion (∃ os : OSTheory, os.hasMassGap Δ) ↔ 0 < Δ ↔ trivialOSTheory.hasMassGap Δ (wall_conclusion_iff, wall_conclusion_iff_trivial). The full statement is a theorem, checked verbatim via type_of% (wall_provable), and its WightmanTheory hypotheses play no part.

**Reclassification.** Move this wall out of 'genuine open' and into statement_finding / needs restatement, which is an owner decision. It is not hard open mathematics: the target as typed is a theorem of 0 < Δ alone, and the intended reading (a Wick rotation from qft whose decay rate equals the spectral gap) cannot be expressed. The defect is in the type, not in hasMassGap. The named referent is `OSTheory` (OsterwalderSchrader.lean:400) together with `SchwingerFunction n := (ℝ^{4n} → ℝ) → ℝ` (line 227). `schwinger_linear` and `euclidean_covariance` quantify over every function rather than over test functions, and that collapses every OSTheory to trivialOSTheory.

Three knock-on corrections to the record:
(a) The s790 tripwire `OS_massGap_existential_is_hypothesis_free` points the wrong way. Its docstring says that strengthening hasMassGap so the zero kernel no longer counts makes the wall honestly attackable. In fact, because every OSTheory has S₂ ≡ 0, any such strengthening of hasMassGap alone would make the predicate unsatisfiable and the wall false (assuming its hypotheses are satisfiable).
(b) The s803 note (OsterwalderSchrader.lean ~836-870) is superseded twice over: S₂ ≡ 0 holds for every OSTheory, not only for gapped ones.
(c) Every theorem or axiom that quantifies over OSTheory now speaks about one object. That includes os_reconstruction_with_mass_gap_and_nontriviality_axiom, OS_massGap_implies_Wightman_massGap(_unconditional), massGap_equivalence, ymOSTheory in MassGapFromOS, the thermodynamic-limit families, MassGapFromLattice and ReflectionPositivity. None of these was re-audited here, and they should be queued as siblings.

Do NOT land wall_provable as a genuine close. It proves only the degenerate reading, and landing it would inflate the honest count.

**Restatement sketch.** Fix OSTheory first, then hasMassGap, then the wall.

(1) Define SchwingerFunction n := SchwartzMap (EuclideanSpace ℝ (Fin (4n))) ℝ →L[ℝ] ℝ, i.e. tempered distributions using Mathlib's SchwartzMap. Restate linearity, covariance, reflection positivity, symmetry, clustering and temperedness on Schwartz test functions only. Translation-invariant tempered distributions exist (for example f ↦ ∫ f), so the coboundary collapse goes away. Before building on the new type, re-run this probe's argument as a regression check: it must fail.

(2) Restate hasMassGap on the CONNECTED two-point function S₂ᶜ = S₂ − S₁⊗S₁. This is the s826 finding: the vacuum component does not decay. The representing kernel K should be required to represent S₂ᶜ only on Schwartz f, perhaps only away from coincident points. Require K locally integrable with polynomial growth, so that ∫K·f is never a junk value, and require |K(x,y)| ≤ C·e^{−Δ|x⁰−y⁰|}.

(3) Tie the conclusion to qft so that the existential is not gameable. Either build `osFromWightman qft : OSTheory` and state `(osFromWightman qft).hasMassGap Δ`, or state `∃ os, os.hasMassGap Δ ∧ WickTie os qft`, where WickTie says that S₂(θf ⊗ g) equals ⟨φ(f)Ω, e^{−τP₀} φ(g)Ω⟩ for time-positive f and g. The latter is the polarized form of WickRotation.lean's schwingerTwoPointB. The existing pieces (brick 1 decay, polarization via offDiagComplexMeasureB) then become the honest road.

Until (1) lands, the honest status is a labelled degenerate statement with a pointer to the OSTheory defect, not an open sorry.

**Unchecked.** - Whether the hypothesis `qft.hasMassGap Δ` is satisfiable. HasGap needs proj(Ici Δ) ≠ 0, so it needs a gapped WightmanTheory of dimension at least 2, and grep found no sorry-free one in the tree. This is not load-bearing: the conclusion holds without any hypothesis, so the verdict is degenerate-provable whatever the answer.
- The effect of `OSTheory_eq_trivial` on each sibling consumer (os_reconstruction axiom, massGap_equivalence, ymOSTheory, the ThermodynamicLimit and MassGapFromLattice chains, ReflectionPositivity, YangMillsMassGap). I only listed which files mention OSTheory; none of them was re-audited.
- That the Schwartz-domain restatement actually removes the collapse. I argued it from the existence of f ↦ ∫ f, but did not compile it.
- That no mutation control was run against the probes. They are positive proofs, checked by #print axioms only.

**Probes:** `META/s920-wall-reverify/Wightman_massGap_implies_OS_massGap/WallProbe.lean` (exit 0); `META/s920-wall-reverify/Wightman_massGap_implies_OS_massGap/SingletonProbe.lean` (exit 0)

**Skeptic 1** (refuted=False): I could not refute the verdict; the compiled evidence backs every claim in it.

1. **Same probes, same result.** I copied WallProbe.lean and SingletonProbe.lean to skeptic1/ (sha256 matches the originals) and re-ran both. Both exit 0. Every #print axioms line is [propext, Classical.choice, Quot.sound], with no sorryAx and no project axiom.

2. **Right statement.** In my own probe (skeptic1/SkepticProbe.lean, exit 0):
   - #print axioms on the live PhysProof.Wightman_massGap_implies_OS_massGap shows sorryAx, so the probes target the real sorry'd constant.
   - A hand-written copy of the statement with explicit universes is rfl-equal to `type_of% @...Wightman_massGap_implies_OS_massGap.{u,v}`, and the reverted trivialOSTheory witness proves it. This confirms wall_provable without relying on type_of%.

3. **Same definitions.**
   - Only one `structure OSTheory` exists in the tree.
   - The Reconstruction, OsterwalderSchrader and WightmanAxioms sources are clean against HEAD, and their oleans are newer than the sources.
   - BorelGradeCalculus.lean is newer than its olean and is in the probe's import closure. A probe showed the loaded olean already contains `offDiagOpB_tendsto_strong`, the declaration that merge commit 998a1ea5b added. So the newer timestamp comes from a git checkout, not from changed content.

4. **The math is sound, checked a second way.** `schwinger_linear` covers every function and `euclidean_covariance` gives invariance under one translation, so every g can be written as F − F∘τ. I re-derived S_n ≡ 0 for n ≥ 1 using a spatial translation (floor of x₁) instead of the time translation the original probes used. From that I re-proved `OSTheory_eq_trivial'` and the exact form (∃ os, os.hasMassGap Δ) ↔ 0 < Δ.

5. **Controls.**
   - `S0_not_collapsed`: the n = 0 Schwinger function is not forced to zero, so the argument does not prove False.
   - Two mutants on ℝ with σ x = x − 1, where the height, base and reconstruction hypotheses all hold:
     - evaluation at 0 is linear but not invariant;
     - the indicator of f ≠ 0 is invariant but not linear.
     
     Each is nonzero, so both OSTheory fields the argument uses are load-bearing.

6. **Knock-on claims.**
   - Claim (a), the tripwire direction: `tripwire_direction` and `strengthened_gap_unsat` (non-vacuity examples included) confirm that strengthening hasMassGap alone makes the wall's conclusion unsatisfiable.
   - A sibling check beyond the verdict (SiblingTieProbe.lean, exit 0): the s799 OSReconstructionTwoPointTie holds for every os and every qft with R := 0. So the s799 strengthening of `os_reconstruction_with_mass_gap_and_nontriviality_axiom` is vacated: the property is equivalent to ∃ nontrivial gapped qft. This is the "stronger claim" the s803 note called unestablished, now kernel-checked, which backs (b) and (c).

The verdict's UNCHECKED list is accurate; I left the same items unchecked. Its classification stands: provable as stated only in the degenerate reading, and wall_provable must not be landed as a genuine proof.

Notes are in META/s920-wall-reverify/Wightman_massGap_implies_OS_massGap/SKEPTIC1.md.

**Skeptic 2** (refuted=False): The verdict PROVABLE_AS_STATED_DEGENERATE holds up against compiled evidence.

(1) I re-ran both of the agent's probes from skeptic2/. WallProbe and SingletonProbe each exit 0, and every #print axioms gives [propext, Classical.choice, Quot.sound], with no sorryAx.

(2) The oleans are current. The source files are clean in git, the oleans are newer than the sources, and `#print axioms PhysProof.Wightman_massGap_implies_OS_massGap` still shows sorryAx. So the probes elaborate against the live sorry'd wall, not a stale close.

(3) Statement identity. `wall_type_is_source_reading` is closed by rfl: `type_of% @Wightman_massGap_implies_OS_massGap.{u,v}` is definitionally the source statement, and its OSTheory is PhysProof.OSTheory. No missed binder, instance or hypothesis affects the conclusion. The conclusion `∃ os : OSTheory, os.hasMassGap Δ` does not depend on FI, H or qft at all.

(4) I re-read the definitions myself. SchwingerFunction n is `(ℝ^{4n} → ℝ) → ℝ`, and schwinger_linear and euclidean_covariance quantify over all functions. OSTheory has 8 fields: schwingerFn plus 7 Props. So OSTheory_eq_trivial follows from proof irrelevance. hasMassGap carries no 0 < C condition and no integrability condition, so K = 0 works once S₂ = 0.

(5) Independent route. Skeptic2Probe.lean exits 0 with only the three standard axioms. `OSTheory_schwinger_one_eq_zero : ∀ os n, 0 < n → S_n(1) = 0` is proved through a different explicit coboundary, 1 = F − F∘T with F = ⌊x₀⌋. It uses only schwinger_linear and euclidean_covariance at R = 1, a = e₀. This reproduces the collapse mechanism (for g = 1) without any of WallProbe's lemmas. It also shows that S₀(1) ≠ 0 and that OSTheory is nonempty, so the universal statements are not vacuous.

(6) Mutant control. Dropping the 0 < n side condition (claiming S₀(1) = 0) fails to compile with EXIT=1. The runner therefore reports failures, and the side condition is load-bearing.

The reclassification follows: this is a statement finding at the OSTheory level and an owner decision, not genuine open mathematics. wall_provable proves only the degenerate reading and must not be landed.

There are minor refinements, none of which reverse the verdict:
(a) The in-tree tripwire docstring speaks of strengthening "either" OSTheory or hasMassGap, not hasMassGap alone. By OSTheory_eq_trivial, any strengthening of either one that excludes trivialOSTheory, while linearity and covariance still range over all functions, makes the wall false or makes OSTheory empty. Only a change of test-function domain makes the wall attackable. This is one logical step from the compiled theorem and was not compiled separately.
(b) The s803 prose in OsterwalderSchrader.lean still calls S₂ ≡ 0 "not established". That is now contradicted, so it is a prose-repair item.

The agent's own UNCHECKED items remain unchecked by me as well: whether qft.hasMassGap is satisfiable (not load-bearing), whether the Schwartz-domain restatement removes the collapse, and the sibling consumers.

Findings are in /home/mischa/projects/PhysProof/META/s920-wall-reverify/Wightman_massGap_implies_OS_massGap/SKEPTIC2.md. The probes and their outputs are in .../skeptic2/: WallProbe, SingletonProbe, Skeptic2Probe and MutantControl, each a .lean file with a matching .out.

## haagKastler_is_lcqft_on_minkowski_unconditional (PhysProof/Physics/QFT/Axioms/LCQFT.lean:587)

**Verdict:** PROVABLE_AS_STATED_DEGENERATE

**Summary.** Kernel-checked: the live statement, Nonempty (Σ subalg : Set M_Mink.carrier → Type, (isotony maps) × (embedding maps into A.algebra M_Mink)), is provable at every universe for every A and M_Mink. The empty witness ⟨⟨fun _ => PEmpty, fun _ _ _ e => e.elim, fun _ e => e.elim⟩⟩ proves it. A `type_of%` rfl check shows the proof's type is definitionally the wall's type, so it would drop straight in. Its axiom closure is the wall's closure with sorryAx removed and nothing added: [propext, Classical.choice, Quot.sound, CausallyConvexM.placeholder, PreservesOrientationM.placeholder]. The two placeholders come from the type LocCovQFTTheory itself, not from the witness. This proves only a degenerate reading, so it should not be landed. The shape, with an arbitrary carrier type C and an arbitrary codomain type X, is inhabited and uses no axioms. So the statement says nothing about A's axioms (einsteinCausality, timeSlice), about M_Mink, or about Minkowski space. Refusing only the PEmpty witness would not protect it. Two other witnesses also close it (universe 0): the constant net (subalg := fun _ => A.algebra M_Mink, identity maps) and the honest canonical net O ↦ A.algebra (regionOf M O) for an ARBITRARY GlobHypSpacetime. The library's own s799 canonicalNet closes it at minkowskiGlobHyp. On that arbitrary-M canonical net, the isotony laws (refl, trans, embedding compatibility) are proved with no CausalOrderOn binder, so of the three promised clauses only locality needs the causal mixin. Hidden type constraint: the statement pins subalg to Type 0, but LocCovQFT.{u}.algebra lives in Type u. At u = 1 the canonical net does not fit (#check_failure recorded), so there only constant or empty witnesses can inhabit it. Binders are not vacuous: they are instantiated at trivialLocCovQFTTheory and at a new emptyLocCovQFTTheory (algebra := PEmpty, which is a valid theory). Restatement probe (P3): with a probe-local LocCovAlgQFT, which is LocCovQFTTheory.{0} plus mul, push_mul, and a causally keyed Einstein causality (PhysProof.SpacelikeSeparatedRegions of the ranges, through [CausalOrderOn N]), full Haag-Kastler locality of the canonical net (commuting embedded observables for causally spacelike regions) is a 3-line corollary. As a mutant control, dropping the causal axiom makes the conclusion FALSE for a constant FreeMonoid Bool functor that satisfies every other field. So the restated theorem is not degenerate and the axiom carries the weight. The in-file TODO's planned field (commutativity keyed on the EXISTING LCQFT.SpacelikeSeparated, which is range disjointness) is physically too strong: the regions {0} and {(1,0,0,0)} are range-disjoint, which fires that hypothesis, yet 0 causally precedes (1,0,0,0). That field would force timelike-related observables to commute.

**Exact characterisation.** For all A : LocCovQFTTheory.{u} and M_Mink : GlobHypSpacetime.{u}: live conclusion ↔ True (live_iff_true, P1). Stronger, with no axioms at all: for all types C and X, Nonempty (Σ subalg : Set C → Type, ((O₁ O₂ : Set C) → O₁ ⊆ O₂ → subalg O₁ → subalg O₂) × ((O : Set C) → subalg O → X)) holds (live_shape_holds_for_any_types, 'does not depend on any axioms'). The statement depends on A only through the codomain type A.algebra M_Mink, and on M_Mink only through its carrier.

**Reclassification.** Move off the proof-effort ladder to statement_finding / needs restatement (owner decision). Landing the degenerate proof would turn sorryAx off and add nothing else, so it would inflate the honest count; do not count it as genuine. The named referent changes. It is no longer "lcqft_to_hkTheory_recovery + Lorentzian-metric layer": the causal layer exists since s799 and LorentzianGlobHypSpacetime since s905, so the in-file NOTE "(currently both opaque/axiom)" is stale. The new referent is a multiplicative-algebra layer on LocCovQFT (mul/Monoid or *-algebra per spacetime, with push multiplicative) PLUS an Einstein-causality field keyed on CAUSAL disjointness through CausalOrderOn, not on range disjointness as the current TODO plans. Clauses (i) isotony-as-law and (iii) covariance are already proved sorry-free in haagKastler_is_lcqft_on_minkowski_causal (CausalMixin.lean). Probe P2 shows clause (i) generalises to any GlobHypSpacetime. Once the layer exists, clause (ii) is a short corollary (P3), so this is a design gap, not a hard theorem. A full restatement against HKTheory (CStarAlgebra local algebras, *-homs, PoincareCover action) is a larger build.

**Restatement sketch.** Owner chooses one of two options.
(A) Retire the Σ statement as degenerate, and re-point the record at the s799 companion plus a new full-grade locality theorem.
(B) Replace it with the honest version.

New structure, as in P3:
structure LocCovAlgQFT extends LocCovQFTTheory where
  mul : ∀ M, algebra M → algebra M → algebra M   (or [∀ M, Monoid/Ring/StarRing (algebra M)])
  push_mul : ∀ f a b, push f (mul _ a b) = mul _ (push f a) (push f b)
  causalEinstein : ∀ M₁ M₂ N [CausalOrderOn N] f₁ f₂, PhysProof.SpacelikeSeparatedRegions (Set.range f₁.map) (Set.range f₂.map) → ∀ a₁ a₂, mul N (push f₁ a₁) (push f₂ a₂) = mul N (push f₂ a₂) (push f₁ a₁)
Do NOT key it on LCQFT.SpacelikeSeparated (range disjointness): that version is fired by timelike pairs.

Restated wall, over minkowskiGlobHyp and the canonical net: (s799 clauses i + iii) ∧ ∀ O₁ O₂, SpacelikeSeparatedRegions O₁ O₂ → ∀ x₁ x₂, mul _ (canonicalEmbed A O₁ x₁) (canonicalEmbed A O₂ x₂) = mul _ (canonicalEmbed A O₂ x₂) (canonicalEmbed A O₁ x₁). The proof is Subtype.range_val plus causalEinstein (P3 canonical_net_HK_locality).

If the Σ form is kept anyway, put subalg in the algebra's universe (Type u, not Type) so the canonical net fits at every u, and add the law fields. The stronger target is a bridge LocCovAlgQFT(C*-version) → HKTheory (LocalAlgebraNet with CStarAlgebra, *-hom inclusions, Commute-locality over causalComplement, PoincareCover action), which needs the C*-structure on push and the PoincareCover → causal-symmetry LocMorphism lift.

**Unchecked.** The physics claim that range-disjointness-keyed commutativity excludes physical theories (free scalar field: the Pauli-Jordan commutator is non-zero inside the light cone) is standard but NOT kernel-checked. Not built, so no physically non-degenerate inhabitant of the probe-local LocCovAlgQFT is checked: no non-commutative CCR/free-field functor; the only inhabitant checked is the degenerate commutative natConstAlg. Also unchecked: whether the probe-local structure is the right library design (Monoid vs *-algebra vs C*-algebra; how timeSlice interacts with mul); the HKTheory bridge; Poincaré-group (PoincareCover) covariance as opposed to the causal-symmetry covariance of s799. The probes ran on oleans dated Oct 6 17:45 (after the last LCQFT/CausalMixin commit), via lake env lean, not lake build.

**Probes:** `META/s920-wall-reverify/haagKastler_is_lcqft_on_minkowski_unconditional/P1_degenerate.lean` (exit 0); `META/s920-wall-reverify/haagKastler_is_lcqft_on_minkowski_unconditional/P1b_typematch.lean` (exit 0); `META/s920-wall-reverify/haagKastler_is_lcqft_on_minkowski_unconditional/P2_canonical.lean` (exit 0); `META/s920-wall-reverify/haagKastler_is_lcqft_on_minkowski_unconditional/P3_restatement.lean` (exit 0)

**Skeptic 1** (refuted=False): The headline verdict holds up and I made it stronger. Not refuted: PROVABLE_AS_STATED_DEGENERATE, live ↔ True. Part of the verdict is wrong, though: its restatement sketch (B) is refuted by a compiled probe, and one minor claim is false.

**What I checked before compiling.**
- The source at LCQFT.lean:587 matches the probes' LiveConcl word for word.
- LCQFT.lean and CausalMixin.lean are unmodified. Their oleans (2026-10-06 17:45) are newer than the sources (last commit 2026-09-18).
- The name resolves uniquely, and no Lean code uses the wall.

**The headline (S1_dropin.lean, exit 0).** I proved the PEmpty witness against `type_of% @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional.{u}`. That reads the type off the constant itself rather than retyping it by hand. With universes shown, the type matches exactly (one universe level). `example : @wall.{u} = @s1_dropin.{u} := rfl` also compiles, so by proof irrelevance the two are proofs of the same proposition. The witness from the in-file s649 comment closes it too. The axioms are the wall's closure minus sorryAx, with nothing added. All four original probes, re-run from copies, exit 0 with matching output.

**Refutation of sketch (B) (S2_collapse.lean, exit 0).** S2 is P3 verbatim plus additions.
- The sketch's `causalEinstein` takes `[CausalOrderOn N]` as a universally quantified instance argument. `HasCausalOrder` only requires reflexivity and transitivity. So the field can be fired at the discrete order, where x ≼ y means x = y.
- `spacelikeRegions_discrete_iff`: under that order, spacelike separation of regions is exactly disjointness.
- `causalEinstein_implies_rangeDisjoint_commute`: every `LocCovAlgQFT` therefore satisfies commutativity keyed on range disjointness (`LCQFT.SpacelikeSeparated`). That is the version the verdict says "Do NOT" adopt.
- `sketch_B_is_range_disjointness_in_disguise`: in every `LocCovAlgQFT`, the canonical-net observables of {ptA} and {ptB} commute, even though ptA ≼ ptB and the pair is not spacelike separated.
- I checked the binders are satisfiable by instantiating at natConstAlg. No sorryAx.
- So the verdict's own P3(a) criterion rules out its P3(b) sketch. "The axiom carries the weight" is true, but the axiom is too strong. A fix needs the causal order fixed as part of the spacetime object. I have not checked any such fix.

**Minor corrections (S3_u1_and_covariance.lean, exit 0).**
- (a) The claim "at u = 1 only constant or empty witnesses fit" is false. The family `O ↦ PLift O.Nonempty` closes the live statement at universe 1 (instantiated at trivialLocCovQFTTheory.{1}), and it is neither constant nor empty. It is still degenerate.
- (b) The verdict left "only locality needs the causal mixin" unchecked. It holds in a functorial sense: `covariance_any_M` proves covariance of the canonical net on an arbitrary GlobHypSpacetime under any LocMorphism self-map, with no causal order. Picking out which maps are the Poincaré symmetries would still need the metric or causal layer.
- (c) The verdict reads the TODO as planning range-disjointness keying. That needs a qualification: the `SpacelikeSeparated` docstring already plans to strengthen it to causal disjointness.

**Not checked by anyone:** a fixed-order variant of the sketch with a non-commutative physical inhabitant, and the HKTheory bridge.

Notes are in /home/mischa/projects/PhysProof/META/s920-wall-reverify/haagKastler_is_lcqft_on_minkowski_unconditional/SKEPTIC1.md, and the probes are in the skeptic1/ folder next to it.

**Skeptic 2** (refuted=False): I could not refute the core verdict, PROVABLE_AS_STATED_DEGENERATE. I re-ran all four original probes (P1, P1b, P2, P3) in skeptic2/ and each exited 0 with output byte-identical to the originals. The only sorryAx is in the live wall's own #print axioms. Reading the definitions myself (GlobHypSpacetime, LocMorphism, LocCovQFT, LocCovQFTTheory, CausalMixin), I found no field, instance or binder that could make the live Σ-statement false. It mentions A only through the codomain type, so it is equivalent to True and the empty witness drops straight in. The reclassification direction also follows: take it off the proof ladder, mark it as needing restatement, and do not land the proof.

The verdict's supporting claims are wrong in three places, all compiled:

(1) The verdict says the restatement in P3 "is not degenerate". That is refuted. A known audit finding, U46__audit-009, which the verdict does not cite, shows that under the current skeleton IsCauchyMorphism reduces to "the image is nonempty". So timeSlice makes every nonempty-region embedding surjective. Combined with P3's causally keyed causalEinstein, applied to the spacelike points {0} and {(0,1,0,0)}, this gives LocCovAlgQFT_minkowski_commutative: every inhabitant of P3's LocCovAlgQFT has a commutative Minkowski algebra. The exact characterisation is HKLoc_iff_GlobComm: over P3's LocCovMulQFT, the restated wall is equivalent to the global algebra being commutative. Both sides are informative: it holds for the constant ℕ theory and fails for the constant FreeMonoid Bool theory. So P3's mutant control shows only that the restated wall rules out non-commutative algebras. It is not Haag–Kastler locality.

(2) The range-keyed variant planned in the in-file TODO is worse than the verdict says. range_keyed_forces_commutative shows it forces A(N) to be fully commutative on every spacetime with at least two points, not just "timelike-related observables commute".

(3) The sentence about universe 1 is wrong. The verdict's own constant witness also fails there (recorded with #check_failure). A non-constant, non-empty witness, subalg O := PLift O.Nonempty, does close the statement at u = 1; it is instantiated on a concrete theory and spacetime and shown to be empty at ∅ and inhabited at univ.

Consequence: the new referent the verdict names (a multiplication layer plus causally keyed Einstein causality) is incomplete. It also needs U46-009's repair of IsCauchyMorphism and timeSlice. Without it, landing restatement option (B) would create a new degenerate companion that holds only for classical theories. Whether the repaired structure has a non-commutative inhabitant is UNCHECKED.

Minor points: lcqft_to_hkTheory_recovery does not exist anywhere, and the s799 docstring already names the multiplication blocker. The s799 companion haagKastler_is_lcqft_on_minkowski_causal is sorry-free (S3). Per U46-009, though, it is proved over a structure whose models cannot be genuine local nets.

Every new probe exited 0 with no sorryAx. Their axiom closures are the four LCQFT placeholders plus the kernel axioms (propext, Classical.choice, Quot.sound), and sep_pts uses the kernel axioms alone. Notes are in /home/mischa/projects/PhysProof/META/s920-wall-reverify/haagKastler_is_lcqft_on_minkowski_unconditional/SKEPTIC2.md.

## self_verification_chain (PhysProof/Foundations/Metatheory/Soundness.lean:574)

**Verdict:** PROVABLE_AS_STATED_DEGENERATE

**Summary.** The live statement can be proved exactly as typed, by two independent closures checked by the kernel. Neither uses any of its three link hypotheses, and both prove only a degenerate reading. (1) Echo route: `svc_as_stated_echo : type_of% @self_verification_chain := fun _ _ _ => self_verification_chain_conclusion_degenerate`. This uses the in-tree s803 certificate (`,.` echo program, where `∃ inp` hands the program its answer). Axioms: [propext, IsDefEq]. IsDefEq is the opaque Prop constant that appears only in the type of the h_sound binder; the live sorry'd theorem has the same closure plus sorryAx. (2) Stub route: `svc_as_stated_stub` uses the constant program `++.` with inp := []. It works only because typeCheck is the constant `.outOfFuel` stub, whose verdict byte is always 2. Exact characterisation, with zero axioms: `conclusionFor_iff_true` shows the conclusion shape holds for every function f : VEnv → VConstant → Nat → UInt8. So the conclusion is independent of typeCheck (`conclusion_any_checker`: it holds for any checker, real or stub). The defect that carries the weight is the echo slack, and it survives de-stubbing typeCheck. Non-vacuity: the three link hypotheses can all hold at once (`links_jointly_satisfiable`; no sorry). Link 1 holds degenerately through the stub, Link 2 is the in-tree empty-program `verified_typeCheck_bf_simulable`, and Link 3 is the genuine in-tree `gapDetectorUnary_correct`. So the statement is true because its conclusion costs nothing, not because its premises are false. The docstring's planned fix, pinning inp to an encoding, is checked too. It stays degenerate under the stub: `pinned_input_still_degenerate` / `pinned_stub` (zero axioms) close it with `++.` for every encoder. Off the stub it is a real constraint. `pinned_factors` shows a pinned BF simulation forces the verdict byte to factor through the encoder, since BF output does not depend on fuel (`bfRunOnInput_det`). `pinned_refutable_every_encoder` then shows that for every encoder some checker cannot be pinned-simulated, because s803 shows no injective VEnv encoder exists. So a meaningful restatement must change the environment type and use a real (non-constant) checker. Pinning inp alone is not enough. Probes: META/s920-wall-reverify/self_verification_chain/SVCStatement.lean and SVCPinned.lean (both exit 0; outputs in the .out files beside them). Notes: META/s920-wall-reverify/self_verification_chain/NOTES.md (F1–F6).

**Exact characterisation.** type_of% @self_verification_chain ↔ True (svc_iff_true). Sharper, with zero axioms: for every f : VEnv → VConstant → Nat → UInt8, (∃ prog, ∀ env decl fuel, ∃ inp bfFuel, bfRunOnInput prog inp bfFuel = some [f env decl fuel]) ↔ True (conclusionFor_iff_true). The conclusion is therefore independent of typeCheck and of all three link binders.

**Reclassification.** Move from open wall to statement finding needing a restatement (owner decision). The sorry should not be attacked again: the 25 recorded attempts, 19 of them s676 brute sweeps, were made against a statement that is provable as typed. The proof must NOT be landed as a closure, since it is the degenerate reading and would inflate the honest count. It is already in-tree as `self_verification_chain_conclusion_degenerate` (tagged degenerate-by-design, and listed as a refused escape in .degenerate-witness-report.json). Missing pieces a genuine restatement would need: (a) a countable environment type with an injective byte encoder. This is forced by s803's no_injective_venv_byte_encoder plus s920's pinned_refutable_every_encoder. (b) A real, non-constant fuel-bounded checker in place of the typeCheck stub at VExpr.lean:351. (c) BF Turing-completeness with input and output: an input prelude plus output epilogue over brainfuck_simulates_register_machine_from_zero, which today is halting-only, starts from BFState.initial [] and produces no output. No BFComputable notion exists in PhysProof/. (d) A strong typeCheck_rm_simulable (decodeResult finalState = typeCheck …). Prose finding: Papers/modules/PhysProof_Foundations_Metatheory_Soundness.html:216 still describes the pre-s647 conclusion ("a BF program that halts with output — the chain is jointly inhabited").

**Restatement sketch.** Option A, concrete chain. Define `structure FinVEnv where constants : List (Lean.Name × Option VConstant); defeqs : List VDefEq`, an injective `encodeInput : FinVEnv → VConstant → Nat → List UInt8`, and a real `typeCheckFin`. Then state `∃ prog, ∀ env decl fuel, ∃ bfFuel, bfRunOnInput prog (encodeInput env decl fuel) bfFuel = some [verdictByte (typeCheckFin env decl fuel)]`. Remove the `∃ inp`, and drop the three decorative link binders or make them premises the proof actually uses. Add a non-degeneracy companion: typeCheckFin must give at least two distinct verdicts, for example .accepted on one well-typed decl and .rejected on one ill-typed decl. Without it, the F4 constant-program closure comes back. Option B, independent of the stub (provable in-house now): a checker-generic theorem `∀ tc, RMComputesVia encodeInput tc → Pinned tc encodeInput` (BF simulates register machines with I/O). The chain then becomes this theorem plus a strong typeCheck_rm_simulable, and the second piece stays degenerate until the checker is de-stubbed. pinned_factors and pinned_refutable_every_encoder show that Option B's computability/factoring premise is needed and carries content.

**Unchecked.** The converse of pinned_factors is unchecked: that factoring through the encoder plus RM/Partrec computability implies Pinned (BF universality with I/O). Nothing in-tree states it. Also unchecked: whether Lean4Lean's real checker, transported to any countable environment type, can be written as a register machine within the 256-instruction / rmTraceSmall side conditions of brainfuck_simulates_register_machine_from_zero. Where propext enters the type of self_verification_chain was not investigated. It is part of the live theorem's own closure and appears to be harmless.

**Probes:** `META/s920-wall-reverify/self_verification_chain/SVCStatement.lean` (exit 0); `META/s920-wall-reverify/self_verification_chain/SVCPinned.lean` (exit 0)

**Skeptic 1** (refuted=False): Compiled evidence supports the verdict PROVABLE_AS_STATED_DEGENERATE.

I re-read the statement at HEAD (Soundness.lean:574-597). Soundness.olean (17:40) is newer than the source (17:33), and the file is clean in git, so the probes check the live statement.

1. Both original probes, re-run from copies in skeptic1/, exit 0. Their #print axioms output matches the originals line for line, with no sorryAx on any claimed theorem.

2. My independent probe skeptic1/SkepticSVC.lean also exits 0:
   - `svc_verbatim` retypes the statement by hand from the source, keeping all three named binders, and closes it with an inline `,.` echo program and `rfl`. It uses neither `type_of%` nor the in-tree s803 lemma. Axioms: [propext, IsDefEq].
   - `svc_typeof : type_of% @self_verification_chain := @svc_verbatim` shows the retyped text and the olean constant agree. `#check` shows no universe parameters.
   - `echo_any_checker` has zero axioms, so the echo route holds for any checker.

3. Mutation control:
   - `fixed_input_fails_nonconstant` [propext, Quot.sound]: for a checker that is not constant, no program with a fixed input emits the verdict byte.
   - `fixed_input_holds_stub` (zero axioms): with the live stub, such a program exists.
   - So the stub route really depends on the constant stub, while the echo route does not. This matches the verdict's claim that the echo slack is the defect that carries the weight.

4. Where the axioms come from: `def SVCType : Prop := type_of% @self_verification_chain` already depends on [propext, IsDefEq]. Both enter through the statement's type, not through any proof. This settles the verdict's unchecked propext item: it is harmless.

5. Bookkeeping claims check out:
   - .sorry-db has 25 attempts, 19 of them s676 brute sweeps.
   - .degenerate-witness-report lists the wall as a refused escape (exists-input-echo).
   - The paper HTML prose is still the stale pre-s647 version.
   - The RM-to-BF theorem only proves halting, from an empty input, with no output.
   - Nothing named BFComputable exists in PhysProof/.

Small overstatements that do not change the verdict:
- IsDefEq is declared as an `axiom … : Prop`, not as `opaque`.
- "A restatement must change the environment type" is not checked by the kernel. `pinned_refutable_every_encoder` only shows that no pinned simulation works for every checker at once, for any encoder. It does not show that every real checker fails.

Findings are appended to META/s920-wall-reverify/self_verification_chain/SKEPTIC1.md.

**Skeptic 2** (refuted=False): The headline verdict PROVABLE_AS_STATED_DEGENERATE holds. I checked it independently with kernel-checked probes, all exit 0.

1. **The statement is what the source says.** `svc_type_is_verbatim` proves `type_of% @self_verification_chain` equals the verbatim source type by `rfl`. `#check` shows no hidden section variables, no universe parameters and no binders beyond h_sound, h_bf and h_itfrombit. Soundness.olean is newer than the unmodified source. `#print` confirms typeCheck is `fun _ _ _ => .outOfFuel`.

2. **It closes from scratch.** `skeptic_svc` uses my own `,.` echo program and my own `rfl` lemma, not the scout's declarations and not the in-tree s803 certificate. Axioms: [propext, IsDefEq], no sorryAx, and no link binder is used.

3. **The slack is wider than the scout stated.** `one_program_every_function` (zero axioms) puts the program before the function: one program works for every byte function g at once. It is also `↔ True` with zero axioms. So the conclusion does not depend on the stub or on typeCheck at all.

4. **The premises can hold.** I re-derived the three links independently and fed them in (`skeptic_svc_instantiated`, no sorryAx). Link 1 holds only because the stub never returns `.accepted`.

5. **Axiom reporting is trustworthy here.** s919 found that `#print axioms` can under-report. My own walk, which bypasses that cache, matches `#print axioms` on every theorem checked, with no hidden project axiom or sorryAx. A walk over the type alone settles the scout's open propext question: propext comes in through definitions named in the statement's type, which is harmless.

6. **The scout's probes reproduce exactly.** Both re-ran unchanged with exit 0.

7. **The bookkeeping is right.** The sorry-db shows 25 attempts, 19 of them s676 brute sweeps. The statement has not changed since the s648 commit, so those sweeps ran against today's statement. The paper HTML at line 216 is stale, and so is its proof paragraph. The degenerate-witness report already lists the theorem as a refused escape.

The reclassification follows: this is a statement defect for the owner to restate, not a wall to attack, and the degenerate proof must not be landed.

Two refinements to the scout's restatement guidance; neither changes the verdict:
- **(a) Changing the environment type is not shown to be forced.** The checker behind `pinned_refutable_every_encoder` is a classical indicator, `if e = e₁ then .accepted else .outOfFuel`, not a real checker. That theorem only shows that pinning is not checker-generic. Nothing shows a real checker fails at the current VEnv type, so the claimed necessity is unchecked.
- **(b) Option A as sketched still has the echo loophole.** An injective encoder plus a two-verdict condition is not enough. `injective_encoder_loophole` (zero axioms) builds the encoder `g a :: ι a`, which is injective, and `,.` still computes g from it. `loophole_instantiated` confirms this at a countable type with a two-verdict g. The encoder must be a fixed definition chosen independently of the checker, or the theorem needs a decoder or computability premise as in Option B.

Minor: IsDefEq is an `axiom` declaration, not an "opaque" constant.

Write-up: /home/mischa/projects/PhysProof/META/s920-wall-reverify/self_verification_chain/SKEPTIC2.md (K0–K7). Probes and outputs: /home/mischa/projects/PhysProof/META/s920-wall-reverify/self_verification_chain/skeptic2/ (SVCSkeptic2.lean/.out, SVCStatement.lean/.out, SVCPinned.lean/.out).

## latticeGapSurvivesContinuumLimit_unconditional (PhysProof/Physics/QFT/Constructive/LatticeLimit.lean:198)

**Verdict:** PROVABLE_AS_STATED_DEGENERATE

**Summary.** Kernel-checked (P1). The live statement can be proved as typed with the refused constant witness ⟨1, one_pos, fun _ => 1, …⟩. The type is taken from the live declaration with `type_of%`, so the check is on the real statement. The proof is degenerate: it says nothing about lattice gauge theory. The whole live Prop, group binder included, is equivalent to `∃ x : ℝ, 0 < x`, and so to `True`. The s855 audit's `TargetConclusion` is equal to the live conclusion by `rfl`, so its iff is about the live statement and has not drifted. A meta scan lists every constant in the live type: Group, TopologicalSpace, CompactSpace, Exists, Real, And, LT.lt, LE.le, OfNat.ofNat, Zero.toOfNat0, Real.instLT, Real.instLE, Real.instZero. There is no OSTheory, Schwinger, transfer or Wilson constant, and nothing in Lean uses the theorem.

The s919 S₂ ≡ 0 finding therefore changes nothing for the statement as written. I recompiled the s919 probe OSInputDecorative.lean at today's HEAD: exit 0, kernel trio only. What it does mean is that a restatement routed through `OSTheory.hasMassGap` (the docstring's "the limiting Wightman theory has a mass gap") would be degenerate, because the continuum two-point function would be forced to zero.

On the lead (P2, P3, P4, all exit 0, all kernel trio). The M1 measure `wilsonGibbs P β` takes N, E, P and β but no lattice spacing. The rate M3 would add is in lattice units, so it is a function m(β) of the coupling only. Checked for any such m:
(B) With the coupling fixed, the all-spacings form `∃ c>0, ∀ a>0, c ≤ C/a` is false for every C. This extends s904's probe 6 to any spacing-free rate.
(B') With the coupling fixed and a in (0,a₀], the form is equivalent to 0 < C: positivity of one lattice number. Over the existing axiom-free 4-D Targets pair it is exactly `0 < -log(λ₁/λ₀)` at that one β (`targets_near_continuum_iff`).
(C) With the coupling existential, the form is equivalent to `¬BddAbove (range m)`. It is gamed by the strong-coupling shape m = -log, which drives β toward strong coupling, the opposite of asymptotic freedom. Both outcomes are exhibited.
(D) Only when both the rate m and the coupling map β(a) are defined does the shape separate inputs: one defined pair satisfies it, another fails it. In that form it is exactly the asymptotic-scaling claim m(β(a)) ≥ c·a.
P4 adds a trap: if β(a) is defined by setting the lattice gap at β(a) equal to M·a, the statement holds by construction.

Also new (P2 A). The 2-D "defined pair" that the s855 ladder uses as its positive rung-3 example is a closed-form exp written as a def, not the spectrum of any operator. `transferEv1` unfolds to exp(-(g²)·N·a/2) by rfl, and `massGap_2D_SUN` is defined as g²N/2. At (g,N) = (1,2), the instance `statement_ladder_summary` uses, its ratio ev₁/ev₀ equals the s573 gaming witness exp(-2a)/exp(-a) at every a, so `LatticeMassGap` is the same at every a. A scan of the environment found no declaration linking these closed forms to any operator.

**Exact characterisation.** (type_of% @PhysProof.latticeGapSurvivesContinuumLimit_unconditional.{u}) ↔ ∃ x : ℝ, 0 < x   [S920LGSCL.live_iff_exists_pos; hence ↔ True, S920LGSCL.live_iff_true; per group: TargetConclusion (rfl = live conclusion) ↔ ∃ x : ℝ, 0 < x]

**Reclassification.** Move this out of the open FATIGUED proof walls and into statement_finding. There is no proof to find: the only proof is the refused degenerate one. Landing `live_provable` would add a degenerate proof to the count. If the owner wants consistency with the rung-1 twin `yang_mills_continuum_limit_unconditional` (closed with the constant witness and counted `inhabitation_only`), landing it is acceptable only in that bucket; otherwise keep the sorry and keep the refused-escape entry. That is an owner decision.

Is the current registration accurate?
- ACCURATE: the `statement-bug` tag, the .refused-escapes.json entry (line 225, reverified s904), and STRATEGY's "kernel-registered statement bug".
- STALE: the source NOTE (s856) "rung 3 requires a DEFINED 4-D eigenvalue pair and none exists". s904 corrected only .sorry-db and .refused-escapes.json, not the source.
- WRONG: the docstring "the weakest honest form" (the statement is equivalent to True).
- WRONG: the docstring and TransferMatrix.lean say 4-D "needs transferMatrix_spectral_square_root_exists". The defined Targets pair is axiom-free; what is missing is a β(a) map, the spectral identification and infinite volume.
- OVERCLAIM: STRATEGY.md:57-61, road-003's `consumer` field, WilsonGibbsMeasure.lean:14 and PlaquetteExpectation.lean:14 say M1–M3 "supply exactly the defined objects". M1–M3 give only the lattice-units rate m(β). Without a defined, gap-independent β(a), every restatement is false, degenerate or gameable (P2 B/B'/C, P3, P4).
- DEGENERATE: the s855 audit's positive rung-3 example (`definedPair_can_hold`, `statement_ladder_summary`) and the 2-D export docstring's "s573 gaming unavailable". At (1,2) the 2-D pair is the s573 witness ratio.

Named referent for the remaining open mathematics:
- a defined coupling-vs-spacing map β(a), set by a prescription that does not use the gap (charter Layer 14, Balaban RG / asymptotic scaling);
- the M3 infinite-volume decay rate (thermodynamic limit);
- then the asymptotic-scaling bound itself, which is the genuinely open part.

Side finding: `lattice_massGap_uniform` is registered done/genuine, but its hypothesis can never be satisfied (in-tree `lattice_massGap_uniform_hbound_unsatisfiable`, kernel trio), so it belongs in the vacuous/specified bucket.

**Restatement sketch.** theorem latticeGapSurvivesContinuumLimit_restated (N : ℕ) (hN : 2 ≤ N) : ∃ c > 0, ∃ a₀ > 0, ∀ a, 0 < a → a < a₀ → c ≤ infVolDecayRate N (βRG N a) / a. Here infVolDecayRate N β is the M3 lattice-units decay rate of plaquette correlations under the M1 `wilsonGibbs` measure, taken in the thermodynamic limit L → ∞ (not at fixed L, where finite-size effects could satisfy the bound; this point is unchecked). βRG N a is a DEFINED coupling-vs-spacing map fixed without using the gap, for example two-loop asymptotic scaling from `oneLoopRGFlow`/`RGFlow`, or a string-tension renormalisation condition. P4 shows that defining it from the gap makes the statement true by construction. Requirements: use a ∈ (0, a₀), not ∀ a > 0; do not route through `OSTheory.hasMassGap` (s919 S₂ ≡ 0); before landing, show both outcomes on the restated form (the `HonestShape` pattern from P2 D). Do not restate over `transferEv0`/`transferEv1` (a closed form) or over the Targets pair with a fixed β (all spacings: false; near-continuum: one-number positivity, P3).

**Unchecked.** 1) The finite-volume concern (at fixed L the box L·a → 0, so the bound might hold through finite-size effects) is argued, not kernel-checked. 2) That the M2/M3 rate, once built, will be unbounded at strong coupling, so P2(C)'s gaming applies to it concretely, is standard physics and not checked. 3) The claim that a restatement through `OSTheory.hasMassGap` would be degenerate rests on the s919 lemma (recompiled here) applied by argument; no such restatement was built. 4) Whether the Targets sSup eigenvalues are junk (an empty or unbounded set gives 0), which decides whether the P3 condition `0 < -log(λ₁/λ₀)` holds, is not checked. 5) That no operator-spectrum theorem links transferEigenvalue2D to an operator rests on a meta scan of declaration types in the probe's import closure (P2), not of the whole library. No tracked file was edited. All probes and NOTES.md are in /home/mischa/projects/PhysProof/META/s920-wall-reverify/latticeGapSurvivesContinuumLimit_unconditional/.

**Probes:** `META/s920-wall-reverify/latticeGapSurvivesContinuumLimit_unconditional/P1_live_statement.lean` (exit 0); `META/s919-scope/axiom-sweep/qft-axioms/OSInputDecorative.lean (s919 file, recompiled at HEAD; output in META/s920-wall-reverify/latticeGapSurvivesContinuumLimit_unconditional/P0_s919_OSInputDecorative_recompile.out)` (exit 0); `META/s920-wall-reverify/latticeGapSurvivesContinuumLimit_unconditional/P2_restatement_ladder.lean` (exit 0); `META/s920-wall-reverify/latticeGapSurvivesContinuumLimit_unconditional/P3_targets_pair_near_continuum.lean` (exit 0); `META/s920-wall-reverify/latticeGapSurvivesContinuumLimit_unconditional/P4_gap_fixed_coupling_trap.lean` (exit 0)

**Skeptic 1** (refuted=False): I could not refute the core verdict. The probes compile and support it, both re-run and independently checked.

**Recompiles.** I copied P0 (the s919 file OSInputDecorative.lean), P1, P2, P3 and P4 into skeptic1/ and compiled each with probe.sh at HEAD. All exit 0, and every claimed theorem depends only on propext, Classical.choice and Quot.sound. The live declaration additionally has sorryAx, as expected. The meta constant list and the referent axiom lines match the verdict exactly. The oleans were newer than their sources for every module these probes import; the only stale file in the tree, BorelGradeCalculus.lean, is not among them.

**Independent probe S1** (does not rely on `type_of%` alone):
- `Hand` is the live statement written out by hand, proved with a non-constant gap function `1 + a^2`.
- It is tied to the live constant in three ways:
  - the kernel accepts the hand proof as a term of `type_of% @live.{u}` (defeq);
  - the meta check gives live levelParams [u_1], and after renaming u_1 to u the two `Expr`s are alpha-equivalent (`==` is true);
  - `Meta.isDefEq` is true.

  `Expr.equal` is false, but the probe printed it without isolating the reason; my reading is that it compares binder names, which differ (`inst`). So there is no universe or instance mismatch.
- `Hand ↔ ∃ x : ℝ, 0 < x`, with the forward direction instantiated at ULift (Multiplicative (ZMod 2)) with the discrete topology. This is a non-trivial group (non-triviality example compiled), not only PUnit.
- A consumer scan over the probe's import closure is empty. Library grep finds only docstrings and comments.

**Probe S2.** At every (g, N), not only (1, 2), the 2-D pair is (1, exp(-(g²N/2)·a)), a member of the s573 exponential family. PinnedGap holds for any positive-rate member of that family, and a rate-0 control fails. `definedPair_can_hold` re-derives from this family lemma alone. This supports, and generalises, the verdict's DEGENERATE label for the s855 positive rung-3 arm.

**Registration side claims, confirmed by reading:**
- `lattice_massGap_uniform` is registered done/genuine, yet its own docstring says conditional-form and its premise is unsatisfiable.
- The twin `yang_mills_continuum_limit_unconditional` is in `inhabitation_only`.
- The s856 source NOTE is stale.
- The STRATEGY.md, WilsonGibbsMeasure.lean:14 and PlaquetteExpectation.lean:14 wording is as quoted.

**Overreaches to soften (none touch the core verdict):**
1. The "WRONG" label on "4-D needs transferMatrix_spectral_square_root_exists" should be "imprecise". P1 shows only that the Targets pair is defined axiom-free. Whether its sSup values are the true eigenvalues, rather than the junk value 0, is unchecked (the verdict's own item 4), and that identification is plausibly what the axiom or Mercer is needed for.
2. "line 225" is the entry's source_comment_line, not its position in the JSON file.
3. P1's `live_conclusion_iff` docstring claims it is checked against the live type, but it is only a re-export of the audit iff; `live_iff_exists_pos` carries the tie.

Notes are appended to SKEPTIC1.md. No tracked file was edited.

**Skeptic 2** (refuted=False): Not refuted. The compiled evidence supports the core verdict (PROVABLE_AS_STATED_DEGENERATE) and its exact characterisation, live ↔ ∃ x : ℝ, 0 < x ↔ True. I re-ran P1–P4 and the s919 OSInputDecorative probe in skeptic2/. All exit 0 and every claimed theorem uses only [propext, Classical.choice, Quot.sound]. The meta scan of the live type again gives the same 13 constants, with no OSTheory, transfer, Wilson or Schwinger constant.

My own probe S1_skeptic_checks.lean (exit 0, all kernel trio) adds five checks:
(a) the live type read from the olean via type_of% is rfl-equal to a hand transcription of the source text, so the olean has not drifted from the source;
(b) the live statement is closed by an existing in-tree theorem, LatticeLimitStatementAudit.targetConclusion_holds (s855), so the degenerate proof is already in the tree;
(c) the group binder is satisfiable at a nontrivial compact group, Circle = U(1) (∃ z ≠ 1, via Circle.exp π), so the iff is not an artefact of instantiating at PUnit;
(d) an environment scan over the probe's import closure finds no declaration that uses the theorem, and a library grep finds only comments and docstrings;
(e) at (g,N) = (1,2) the 2-D pair is not pointwise the s573 pair (ev₀ = 1 ≠ exp(-1)); only the ratio and the gap coincide, which is what skeptic-1 actually claimed.

Registry checks agree with the verdict:
- The wall is open in .sorry-db and tagged statement-bug.
- The twin yang_mills_continuum_limit_unconditional is done and counted inhabitation_only.
- The side finding holds: lattice_massGap_uniform is done/genuine both at HEAD and in the working tree, and has no entry in .conditional-form-report.json, although its premise is refuted in-tree and its own docstring calls it conditional-form.
- The overclaim in STRATEGY.md:57-61, WilsonGibbsMeasure:14, PlaquetteExpectation:14 and the road-003 consumer field reads as quoted.
- The stale s856 source NOTE is still in the source.

The reclassification follows: this is a statement finding, not a FATIGUED wall, and if the proof is landed the only consistent bucket is inhabitation_only.

Three sub-claims are imprecise, and none changes the verdict:
(1) The "WRONG: 4-D needs transferMatrix_spectral_square_root_exists" label is right, but for stronger reasons than the one given. s919 showed that axiom is itself degenerate; I recompiled TransferSqrtProvable (exit 0, kernel trio). The axiom is also stated over Constructive.transferMatrix, not over the Targets operator. The docstring's requirement for the spectral theorem / Mercer is real: the Targets pair's positivity and ordering theorems take hspec/hgap hypotheses, and this is the "spectral identification" skeptic-1 itself lists as missing.
(2) "line 225" is the entry's source_comment_line field, not a line of the 44-line JSON file.
(3) "DEGENERATE" for the s855 positive rung-3 arm fits the s919 sense that the objects are stubs (closed-form defs). The audit's own claim that rung 3 separates inputs is still true.

## uv_stability (PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean:403, sorry at :411)

**Verdict:** PROVABLE_AS_STATED_DEGENERATE

**Summary.** The statement has not changed since the s852 and s856 verdicts. The last commits to touch RenormalizationGroup.lean, RenormalizationGroupStatementAudit.lean and .refused-escapes.json are from s904 and s905, s919 touched neither file, and nothing under Constructive/ differs from HEAD in the working tree. The s852 record still holds, and one probe now checks it more sharply.

What the probe checks in the kernel (META/s920-wall-reverify/uv_stability/uv_wall_check.lean, exit 0; every claimed theorem uses only [propext, Classical.choice, Quot.sound], with no sorryAx):
(1) `live_type_transcribed`: the live type is exactly `∀ N, 2 ≤ N → BalabanStructuralPackage 4 N → UVConcl`. This is checked by `rfl` against `type_of% @uv_stability`. UVConcl is a closed Prop that mentions neither N nor the package.
(2) `uv_live_iff_true`: the full live statement is equivalent to True. `uv_stability_provable_as_stated : type_of% @uv_stability` is a self-contained proof that never uses its three binders. `uv_stability_provable_via_audit` gives the same proof through the registered s852 term `uv_stability_conclusion_is_gameable`, which still builds pure-kernel.
(3) The statement is stronger than "gameable by g/2^k". `inner_iff_seqForm` shows the RGStep-chain existential is equivalent to "some strictly decreasing real sequence starts at g and keeps positive values positive". The RGStep/BlockSpinTransformation layer adds nothing beyond that positivity condition, because each step carries its own free `effectiveCoupling` and `blockFactor` is never read. `inner_all` shows the existential holds for every real g, so g₀, 0<g and g<g₀ are all slack as well, not just the hypotheses.
(4) The three package fields are `opaque ℕ → ℕ → Prop`. A `fail_if_success` block shows trivial, rfl, decide, simp and ⟨⟩ cannot inhabit them. They are unused, so whether they can be inhabited does not affect the verdict. The statement contains no Classical.choose, so it is not a choice-dependent wall.
(5) Pinning the flow makes the statement falsifiable. If the flow is the iterate of one fixed map (`Pinned B`), the claim is false for the identity map (`pinned_id_false`) and true for halving (`pinned_halving_true`). But `∃ B, Pinned B` is trivial again (`exists_pinned`), so the map has to be a defined object.

The proof in (2) proves only the degenerate reading. It certifies nothing about Balaban UV stability, and landing it would be the refused escape already registered in .refused-escapes.json.

**Exact characterisation.** uv_stability's live type ↔ True (`S920UV.uv_live_iff_true`, kernel-checked). It is proved without using N, _hN or _bsp. More finely, for every real g: (∃ rg_steps : ℕ → RGStep 4, (rg_steps 0).coupling_in = g ∧ chain ∧ strict decrease) ↔ (∃ s : ℕ → ℝ, s 0 = g ∧ (∀ k, s (k+1) < s k) ∧ (∀ k, 0 < s k → 0 < s (k+1))). That right-hand side holds for every real g (`inner_iff_seqForm`, `inner_all`).

**Reclassification.** Move it from the genuine-open pool to the statement-finding bucket. It is already tagged statement-bug, but .sorry-db still has status open / proof_kind open and counts it among the 7 open sorrys. The kernel shows it is not open mathematics: the statement is equivalent to True. Keep the sorry and DO NOT CLOSE, as the s852 registration says. Whether it leaves the "open" count, or a restatement replaces it, is an owner decision.

How accurate the registration is: the .refused-escapes.json entry is accurate and current. It cites line 412 (the live DO NOT CLOSE line) and the s856 rejection, and the stale prose found at s904 has since been fixed. The in-file s852/s856 NOTEs are accurate.

Stale prose found, not edited:
(a) The BalabanStructuralPackage docstring says "IF these three Balaban ingredients hold, THEN UV stability follows". The ingredients are unused and cannot reach the conclusion.
(b) The uv_stability DIFFICULTY note says "Hard (~200 lines) once the bsp ingredients carry real content". Giving the package content changes nothing, because the conclusion is equivalent to True either way and the fields are indexed only by (d, N), not by any flow.
(c) The .sorry-db `strategy` field is a truncated fragment, and `blocked_by` [cluster_expansion, thermo_limit] names the road rather than the real blocker.
(d) The memory note project_uv_stability_statement_bug still lists the rate-clause repair (prop-2026-08-19-003) as awaiting Mischa, although s856 rejected it.

What would make the wall genuine again: a defined Wilson-action block-spin RG map (charter Layers 11–14, which would sit on the WilsonGibbsMeasure M1 object). No such map exists in the tree; grep finds only prose.

**Restatement sketch.** The repair is to pin the flow, not to add numeric clauses; s856 already showed that any numeric clause on a flow chosen by ∃ is gamed by the hand-written one-loop flow. Shape:
(1) define `wilsonBlockSpin N L : BlockSpinTransformation 4` from the Wilson–Gibbs measure, with effectiveCoupling defined from the effective action and not left as a free field;
(2) re-index the package so its fields are predicates about that map, e.g. `BalabanStructuralPackage (wilsonBlockSpin N L)`, not about (d, N) alone;
(3) conclude with no ∃ over the flow: `∃ g₀ > 0, ∀ g ∈ (0, g₀), let s k := (wilsonBlockSpin N L).effectiveCoupling^[k] g; StrictAnti s ∧ ∃ rec : CouplingRecursion, rec.N = N ∧ rec.g = s` (optionally adding the two linear envelopes).

The probe shows this pinned shape can be false (`pinned_id_false`), whereas `∃ B, Pinned B` stays trivial. So the map must be a definition, not something quantified. Nothing like this can be written today, because no RG map is defined in the tree.

**Unchecked.** The rung-3 restatement itself is not probed, since its objects do not exist. I did not check whether the opaque package fields can be inhabited; that is undetermined in the kernel and does not matter for the verdict. The search for an RG map was a grep, not a full environment scan. I did not edit the stale prose in (a)–(d) or the memory note; per the hard rules those are left to the orchestrator and the owner.

**Probes:** `META/s920-wall-reverify/uv_stability/uv_wall_check.lean` (exit 0)

**Skeptic 1** (refuted=False): The verdict PROVABLE_AS_STATED_DEGENERATE is supported by compiled evidence.

1. I re-ran the original probe as an identical copy (skeptic1/uv_wall_check_rerun.lean, exit 0). All 12 claimed theorems use only [propext, Classical.choice, Quot.sound], with no sorryAx. The control uv_stability still carries sorryAx.

2. I wrote a second probe that does not depend on the first (skeptic1/sk_independent.lean, exit 0). It imports only RenormalizationGroup.
   - It copies the signature verbatim from source lines 403-410 and proves it with a different witness (x/3), leaving N, _hN and _bsp unused.
   - A MetaM check shows the elaborated type is Expr.equal (and Expr.eqv) to the live constant's type, and neither has universe parameters. The match is syntactic, so the transcription is exact and does not depend on how type_of% elaborates.
   - The bare conclusion is proved with no binders (sk_concl). So the result does not depend on whether the opaque package can be inhabited, and the hypotheses do not make it vacuous.
   - The inner existential holds for g <= 0 with yet another witness (sk_inner_nonpos), so the window 0 < g < g0 is slack.
   - getUsedConstants on the live type shows no Classical.choose and no BlockSpinTransformation field. The wall is not choice-dependent, and blockFactor is never read.
   - The .olean files (10-06 17:40) are newer than the sources, and the working tree has no diff under Constructive/.

3. The bookkeeping claims check out by reading:
   - git: the last commits touching these files are from s904 and s905, and s919 touches none of them.
   - .refused-escapes.json: line 412 and the s856 rejection are recorded accurately.
   - .sorry-db: status open, proof_kind open, tag statement-bug, 27 attempts, a truncated strategy fragment and road-style blocked_by.
   - The memory note project_uv_stability_statement_bug is stale and still lists the rejected rate-clause repair.
   - The grep finds no Wilson-action RG map; the only BlockSpinTransformation instances are the audit's test maps.

Minor caveats, neither a refutation:
- "live <-> True" just restates provability. The informative characterisation is inner_iff_seqForm together with inner_all.
- The rung-3 restatement is unchecked, as the verdict itself admits. A future Wilson map must not define effectiveCoupling through a choose or opaque witness, or it would bring back choice-dependence.

Findings are in /home/mischa/projects/PhysProof/META/s920-wall-reverify/uv_stability/SKEPTIC1.md.

**Skeptic 2** (refuted=False): The verdict holds, and compiled evidence supports it. I re-ran the original probe from a byte-for-byte copy (exit 0). Its output matched line for line: 12 theorems on [propext, Classical.choice, Quot.sound] with no sorryAx, and the control uv_stability carries sorryAx.

I also wrote an independent probe, META/s920-wall-reverify/uv_stability/skeptic2/uv_skeptic2_independent.lean (exit 0). It differs from the original in three ways:
- the statement is extracted mechanically with sed from source lines 403-410, with only the name changed;
- it does not import the s852 audit module;
- it uses a different witness, one fixed map `B x := if 0 < x then x/(1+x) else x - 1` iterated.

In that probe:
- `inner_every` holds for every real g;
- `uv_copy` proves the extracted statement without using its binders;
- `copy_type_eq` shows by rfl that it has exactly the type of @uv_stability;
- `live_iff_true` gives the live type ↔ True.
All of these are pure-kernel. This is sharper than the verdict: per-step freedom is not even needed, because a single map works.

I found nothing missed. The #print output for RGStep, BlockSpinTransformation and BalabanStructuralPackage shows no hidden fields, instances or Classical.choose. The package has 3 opaque fields indexed only by (d, N). The oleans (2026-10-06) are newer than the source (s905, 2026-09-18), and the working tree under Constructive/ is clean. The registration and the stale-prose items (a)-(d) check out against the file, .sorry-db, .refused-escapes.json (line 412) and the memory note.

One correction to the reclassification part, which does not change the verdict. The project's own classifier (scripts/_sorry_classify.py:classify) already returns `statement_finding` for uv_stability, because it is in the refused-escape registry (D2, s888). So "move it from the genuine-open pool to the statement-finding bucket" misdescribes the current state. What still holds is that .sorry-db status and proof_kind are open, the headline Open: 7 counts it, and .priority-ranking.json still scores it 40 FATIGUED. The verdict correctly defers how to resolve that to the owner.

A minor precision point: "grep finds only prose" for an RG map is slightly loose. Two hand-written gaming-witness `BlockSpinTransformation 4` defs exist in the audit module (halvingBlockSpin, oneLoopBlockSpin), but there is no Wilson-action map.

Findings are in META/s920-wall-reverify/uv_stability/SKEPTIC2.md.
