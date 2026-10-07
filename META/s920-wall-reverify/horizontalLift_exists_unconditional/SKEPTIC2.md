# SKEPTIC 2 on horizontalLift_exists_unconditional (Connection.lean:1586), s920

Task: try to refute the CHOICE_DEPENDENT verdict. Probes and outputs are in skeptic2/.

S2-0 (reading, no probe). I re-read the live statement and every structure it uses:
- HorizontalPath has three fields: lift, covers, is_horizontal. There is no continuity field.
- ConnectionForm has form, reproduces_fundamental and equivariant.
- LieAlgValued1Form has apply, linear_in_coords and smooth. The smooth field holds an opaque Prop, supplied by the placeholder axiom.
- PrincipalBundle has eight fields, the s919 division_continuous among them.
- PathVelocityCoordsProperty has exactly one clause: the velocity vanishes on constant paths. pathVelocity_coords is Classical.choose of it.

connectionForm_apply_coords and horizontality_iff_velocity_zero (BundleHorizontalLift.lean, in the tree) already establish that on this surface ω is the identity on own-based tangent vectors. I found no missed field, instance or hypothesis.

An axiom scan of every PhysProof/**/*.lean file found no axiom whose statement mentions pathVelocity, HorizontalPath, parallelTransport, holonomy, ConnectionForm or horizontalLift, apart from the opaque-smoothness placeholder and the Gribov axiom. The Gribov axiom quantifies over topologies on ConnectionForm and says nothing about the velocity. So no project axiom pins the Classical.choose witness, and the independence claim is not undercut by a library axiom. That last step is a scan, not a proof.

The in-tree § S5e docstring (uniqueness_property_refutes_zero_witness) already states "Existence entails the zero reading, so the two axioms contradict each other outright". The verdict transfers that finding from the deleted axiom pair to the live sorry pair. That matches the source.

S2-1 (RE-RUN, skeptic2/hle_char.out and skeptic2/hle_pure.out, both exit 0). I compiled verbatim copies of hle_char.lean and hle_pure.lean with probe.sh. The #print axioms output matches the original line for line:
- 9 theorems are kernel-only: [propext, Classical.choice, Quot.sound].
- zeroReading_of_wall, wall_iff_zeroReading and walls_jointly_refuted also carry LieAlgValued1FormIsSmooth.placeholder.
- zeroReading_of_wall_of_form and walls_jointly_refuted_of_forms are kernel-only.
- library_sorry_pair_proves_False carries sorryAx, as designed.

The verdict's compiled evidence reproduces.

S2-2 (KERNEL-CHECKED, skeptic2/s2_extra.lean, exit 0). Uncached axiom walk, run because of s919-lean-axiom-cache-defect.

I wrote my own transitive axiom closure in the probe. It is a worklist walk with no cache. For every constant it visits the type and the value. It also visits an inductive's constructors, a constructor's inductive, and a recursor's rules.

I ran it on all 18 claimed theorems from hle_char and hle_pure, plus horizontalLift_deriv_existence and horizontalLift_deriv_uniqueness. For every one, the uncached closure equals Lean.collectAxioms (21 of 21 agree, 0 disagree).

Controls, which must and do contain sorryAx: wallExists_live, library_sorry_pair_proves_False and horizontalLift_exists_unconditional itself. The walker also flagged sorryAx on my own lemmas during a first failed compile (s2_extra.out of the first run, since overwritten). So the instrument does detect sorry.

Result: no hidden sorryAx and no hidden project axiom. The cache defect does not undercut any claimed axiom list.

S2-3 (KERNEL-CHECKED, skeptic2/s2_extra.lean, exit 0). Choice-dependence at the live level, at every universe triple. This answers part of the verdict's "mixed universes unchecked" item.

The bundle is ulBundle : ULift.{v} Bool → ULift.{w} Bool, with structure group PUnit.{u+1}, proj := up ∘ down, and all eight PrincipalBundle fields built, division_continuous included.
- zeroReading_ulift_of_wall : WallExists.{u,v,w} → ZeroReading (ULift.{v} Bool). Axioms: [propext, Classical.choice, Quot.sound, placeholder]; the placeholder enters only through canonicalConnection.
- not_zeroReading_of_choose_eq_Vind : (pathVelocity_coords_property P).choose = Vind P → (σ non-constant) → ¬ ZeroReading P. Kernel only.
- wall_false_of_choose_eq_Vind : (pathVelocity_coords_property (ULift.{v} Bool)).choose = Vind _ → ¬ WallExists.{u,v,w}. Axioms: [propext, Classical.choice, Quot.sound, placeholder].
- Vind_is_spec_witness_ne_zero (kernel only): Vind inhabits PathVelocityCoordsProperty and Vind ≠ 0. So the hypothesis of the previous theorem names a genuine spec witness, distinct from zero.

Conclusion: at every (u,v,w), the live wall holds if choose = 0 on every P (wall_of_zeroReading) and fails if choose = Vind on ULift Bool. Both readings satisfy the whole specification. The hypothesis "choose = Vind" cannot be built inside Lean. That is the point of the finding, and its consistency is the metatheoretic claim, which stays UNCHECKED. The verdict's (u,v,v) characterisation stands. Only the exact iff at w ≠ v is still uncharacterised, and that does not change the verdict.

S2-4 (KERNEL-CHECKED name search, skeptic2/s2_extra.out). I scanned the full environment loaded by the probe (Connection, BundleHorizontalLift, HorizontalLiftGap, HorizontalLiftPicard, HorizontalVelocity, ParallelTransportAlong, plus all of Mathlib) for constants whose name contains "exists_smooth". There are 12 hits, all Mathlib (exists_smooth_tsupport_subset and so on) and none in PhysProof. A grep of the repo finds the name only in the wall's docstring, in an s670 journal plan ("Option C: a NEW theorem horizontalLift_exists_smooth") and in .auto-emit-state.json. CONFIRMED: the docstring cites a declaration that was planned in s670 and never built. The chart-local general-linear existence that does exist is exists_horizontalLift_Icc_zero_one_of_linear in HorizontalLiftPicard.lean.

S2-5 (KERNEL-CHECKED, skeptic2/s2_closure.lean, exit 0). Which declarations reach both sorry'd walls. This closes the verdict's third "unchecked" item.

I ran an uncached closure walk over every loaded PhysProof theorem and def: 541 of them, from the FiberBundle family that imports Connection. A grep shows no other module uses the two walls in code. Exactly two declarations reach both horizontalLift_exists_unconditional and horizontalLift_unique: parallelTransport_const_loop and holonomyGroup_one_mem. Six reach the existence wall only, parallelTransport among them.

So the verdict's inference that holonomyGroup_one_mem is affected is CONFIRMED. Both closures contain a pair of sorrys that cannot both be closed.

S2-6 (prose, read; supports the verdict's prose findings and adds three stale items):
- ParallelTransportAlong.lean:230 says parallelTransport_const_loop is "sorry-free and vacuous (s788): it reaches both members of the inconsistent ODE pair". This has been stale since s840: S2-5 shows its closure reaches the two sorry'd walls, so it is not sorry-free.
- holonomyGroup_one_mem's docstring (Connection.lean:1803) still says "VACUOUS AS OF SESSION 788" and names the deleted ODE axioms. The wording is stale. The substance, a closure through a jointly unsatisfiable pair, is true again, but now of the sorry pair.
- LocalTriviality.lean:34 gives the reason the wall is "unclosable as stated" as PrincipalBundle carrying no charts. The kernel-checked characterisation contradicts that reason. Under the zero reading the wall holds with no charts (wall_of_zeroReading). Under the Vind reading the body fails at the identity bundle Bool → Bool (bodyV_ind_fails) and at ULift Bool (S2-3), and both bundles are trivially chartable. Charts are irrelevant to the obstruction; the opaque velocity is the obstruction. This is an inference: I did not build a chart-carrying copy of the statement.

S2-7 (read; a qualification of the restatement sketch, not a refutation). The proposed referent is HorizontalLiftDerivExistenceProperty. Its connection data A : ι → ℝ → (E →L E) is per chart, with no compatibility between A i and A j on overlaps, and the existential lets the prover pick the chart assignment idx. So it is a statement about a family of chart-local ODEs, not about one connection. The HorizontalVelocity docstring admits this for uniqueness ("cross-subdivision uniqueness is not honestly stateable yet"). The referent is a sound, non-degenerate derivative-grade statement and is proved (kernel only, S2-2). But it is weaker than K&N II.3.1 until a gauge-compatibility law on overlaps is added. The owner should know this before re-pointing the marker.

SKEPTIC 2 VERDICT: NOT REFUTED.
- Every compiled claim reproduces.
- The uncached walk rules out the s919 axiom-cache defect.
- I found no missed field, instance, hypothesis or library axiom that changes the reading.
- I strengthened choice-dependence to every universe triple (S2-3).
- Two of the verdict's three "unchecked" items are now checked (S2-3 in part, S2-5 in full).
- The metatheoretic independence claim stays UNCHECKED, as the verdict says.

The reclassification follows from the evidence. As typed, the wall is a statement about which Classical.choose witness was picked, it is jointly unsatisfiable with horizontalLift_unique, and proof effort on it is wasted. The proposed restatement should carry the S2-7 qualification.
