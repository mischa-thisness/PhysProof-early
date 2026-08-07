# Ten-vacuity verification fleet — full verdicts (s797, Bundle B3)

> 10 read-only agents re-verified the 2026-08-06 audit's undisclosed-vacuity
> claims at source (the audit's full reports were lost to tmpfs). Verdicts:
> 9 confirmed, 1 partially confirmed. Drafted disclosures below were applied
> in s797; this file is the durable evidence record.


## wilsonAction_continuum_limit — confirmed

**Evidence:** All three audit sub-claims verified against the live tree at PhysProof/Targets/MassGapFromLattice.lean:

(1) Conclusion never mentions the Wilson action — statement at 283-287: "theorem wilsonAction_continuum_limit {G : Type*} [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] (_g : ℝ) (_hg : 0 < _g) : ∀ (a : ℝ) (_ha : 0 < a), ∃ (correction : ℝ), |correction| ≤ a ^ 2". `wilsonAction` (def at line 266) does not appear; no gauge field U is even a parameter; `G` and `_g` are unused (underscore-prefixed) binders. The proposition is about bare reals only.

(2) Witness is 0 — line 300-301: "intro a ha / exact ⟨0, by simp [abs_of_nonneg, sq_nonneg]⟩".

(3) Docstring claims a decomposition — lines 280-282: "This theorem asserts that for each lattice spacing a > 0, the Wilson action can be decomposed as a continuum contribution plus a lattice artifact correction that vanishes as a -> 0 (bounded by a^2)." The theorem asserts no such decomposition.

Mitigating fact the audit summary did not mention: an in-body honesty disclosure ALREADY exists at lines 288-299 ("The current type signature only asks for the existence of a correction bounded by a² … The witness correction = 0 satisfies |0| ≤ a² … TODO: Strengthen type signature to relate correction to wilsonAction - ∫ Tr(F²) once the continuum YM action is formalized."). It is proof-body comments only — invisible to hover/doc-gen, and contradicted by the docstring directly above it.

Guard at line 1642 (`assert_no_sorry wilsonAction_continuum_limit`) confirms it is counted as a closed, sorry-free result; .sorry-db lists blocks: ["digital_physics", "ym_mass_gap"], so this vacuous closure sits on the YM mass-gap chain.

**Classification note:** .sorry-db: status "done", proof_kind "genuine" — despite the DB's own attempt history recording strategy "vacuous sig" / last_attempt_notes "[session 80] [success] vacuous sig" (calibration_source "auto-calibrate (de-escalation)"). Likely one of the "~12 undisclosed vacuities in genuine:591" from the 2026-08-06 full audit. In-source: a substantive vacuity disclosure exists in the proof body (lines 288-299) but NOT in the docstring, which still claims the decomposition; the project's established idiom for this situation is a bold "**⚠ VACUOUS …**" warning inside the docstring (cf. holonomyGroup_one_mem, Connection.lean:1796). Project proof_kind taxonomy already has a "vacuous" bucket (3 entries).

**Action:** retag-vacuous — flip .sorry-db proof_kind from "genuine" to "vacuous" (the DB's own attempt history already says "vacuous sig", and three precedent entries use this tag), AND lift the existing body disclosure into the docstring so the visible surface stops overclaiming. Replace the docstring's final sentence (lines 280-282) with:

    **⚠ VACUOUS AS STATED — the conclusion does not mention the Wilson action.**
    What is proved is only `∀ a > 0, ∃ correction, |correction| ≤ a²`, witnessed by
    `correction = 0`; `wilsonAction`, the gauge field, and the coupling never appear
    in the conclusion. The decomposition sketched above is the INTENDED statement,
    not the proved one — see the TODO in the proof body for the strengthened form.
    Tracked as proof_kind:vacuous in .sorry-db (closed s80 as "vacuous sig").

Why: the body comment is already honest, so demote-to-example is unnecessary; but a "genuine" tag on a contentless closure that `blocks` ym_mass_gap inflates the honest count exactly where it matters most, and the docstring is the surface readers actually see.

## spectral_gap_dichotomy — confirmed

**Evidence:** Live declaration at /home/mischa/projects/PhysProof/PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:1252 (audit cited line 1466 — the file has shifted, content identical). Docstring, lines 1245-1251: "/-- **Spectral gap dichotomy for lattice systems.** A lattice Hamiltonian either: 1. Has a spectral gap (-> exponential correlation decay, \"gapped phase\") 2. Is gapless (-> at least power-law correlation decay, \"critical\" or \"gapless phase\") There is no middle ground. This is a phase classification theorem. -/". Body, lines 1256-1260: "(∃ (Δ : ℝ), HasMassGap Ham hsa E Δ) ∨ (∀ (Δ : ℝ), 0 < Δ → ¬ HasMassGap Ham hsa E Δ) := by by_cases h : ∃ Δ : ℝ, HasMassGap Ham hsa E Δ · exact Or.inl h · exact Or.inr (fun Δ _ hgap => h ⟨Δ, hgap⟩)". This is precisely P ∨ ¬P with ¬∃ unfolded to ∀¬ (an intuitionistically valid rewrite) and further WEAKENED by the discarded `0 < Δ` binder (the underscore in `fun Δ _ hgap`). No property of HasMassGap (ClampedIntegral.lean:788-792 — three-conjunct predicate over E.pvm.proj) is consumed; the proof would typecheck verbatim for any predicate ℝ → Prop. The correlation-decay physics named in the docstring lives in the genuinely substantive neighbors `spectral_gap_implies_exponential_decay` (line 920) and `exponential_decay_implies_spectral_gap` (line 985), not in this statement. No detector report flags it: grep of .exfalso-vacuous-report.json, .construction-tautology-report.json, .conditional-form-report.json, .degenerate-witness-report.json, .triage-report.json finds no hit.

**Classification note:** .sorry-db entry: status "done", proof_kind "genuine", difficulty "easy", sorry_count 0, blocks ["digital_physics","lattice_gap"], and a candid strategy field — "Classical logic: either exists or not" — so the DB privately admits the mechanism while the headline classification counts it among the 591 genuine. NO in-source disclosure exists: the docstring sells "phase classification theorem / no middle ground" with zero caveat, while four sibling declarations in the same file (lines 891, 1328, 1352, 1379) carry the established "**Honesty note (2026-06-11 audit).**" idiom. Likely one of the "~12 undisclosed vacuities in genuine:591" from the 2026-08-06 full audit.

**Action:** disclose — append inside the docstring before the closing -/, matching the file's sibling idiom:

**Honesty note (2026-08-07 audit).** The proof is a single `by_cases` on
`∃ Δ, HasMassGap …` — classical excluded middle with the negation pushed
through the quantifier (the `0 < Δ` hypothesis is discarded unused). It
holds verbatim for ANY predicate in place of `HasMassGap`; no spectral
structure is consumed. The decay physics advertised above lives in
`spectral_gap_implies_exponential_decay` / `exponential_decay_implies_spectral_gap`, not here: this statement records only that the two phases are formally exhaustive.

Why disclose rather than retag-vacuous: the proof is honest and the statement is a real (if informationless) theorem, matching the RevElephantTaxonomy "tautology of construction, flagged in-module" precedent; the vacuous bucket is reserved for trivial/True bodies. The dishonesty is in the undisclosed prose, so the fix is the disclosure — though the classifier owner may additionally want the DB strategy field's admission surfaced in proof_kind accounting.

## bennett_reversibility — confirmed

**Evidence:** PhysProof/Foundations/ReversibleComputation.lean:290-299 (statement): "theorem bennett_reversibility : ∀ (f : ℕ → ℕ), ∃ (State : Type) (init final : ℕ → State) (steps : ℕ → List (State → State)), (∀ n, ∀ s ∈ steps n, Function.Bijective s) ∧ (∀ x, (steps x).foldl (fun s g => g s) (init x) = final (f x))" — quantifies over ALL f, not computable f. Line 309 (proof): "exact ⟨ℕ, f, id, fun _ => [], fun _ => List.forall_mem_nil _, fun _ => rfl⟩" — State := ℕ, init := f, final := id, steps := [] : the fold over the empty list returns init x = f x, i.e. the machine is initialized already containing the answer; the bijectivity conjunct is vacuous over []. Stale metadata: line 10 (@dashboard diffRationale): "Bennett's theorem statement is a sorry with correct type." Line 39 (module docstring): "`bennett_reversibility` — any computable function can be computed reversibly (sorry'd)". Both false: line 345 has "assert_no_sorry bennett_reversibility" and .sorry-db records success at session 102 (2026-03-25). Docstring misstatement: line 266 says "For any computable function `f : ℕ → ℕ`" while the statement binds all f. Existing disclosures: lines 300-307 (proof comment): "the existential is too weak — it doesn't capture the computational content"; lines 128-132 (NARRATIVE): "admitting a trivial witness; a stronger version would use Mathlib's Turing machine infrastructure"; line 65 (PLAIN breaks): "closed in the file with a trivial placeholder".

**Classification note:** .sorry-db entry "theorem bennett_reversibility": status "done", proof_kind "genuine", sorry_count 0; attempt history is candid ("Statement quantifies over all f : ℕ → ℕ (not just computable), so empty steps witness the existential"). In-source disclosure already exists in the proof-body comment (lines 300-307), the NARRATIVE block (128-132), and the PLAIN breaks field (65) — but NOT in the theorem's own docstring (264-289), which misstates the quantifier and titles it "Bennett's Reversibility Theorem"; the @dashboard diffRationale (line 10) and module-header line 39 still claim it is a sorry. The .degenerate-witness-report.json does not flag it (detector blind spot), so "genuine" in the honest count is carried solely by prose the doc surfaces never show.

**Action:** disclose — add an honesty note to the theorem docstring (the only surface a hover/doc reader sees), and correct the two stale "sorry" prose sites (line 10 diffRationale, line 39 header) to say "closed with a degenerate witness" instead. Drafted docstring insertion, matching the gluonRep_dim / LanguageOfThought idiom:

**Honesty note (2026-08-06 audit) — what the literal statement proves.** The
existential quantifies over ALL `f : ℕ → ℕ`, so it is closed by the degenerate
witness `init := f`, `steps := []` — the machine starts already holding `f x`
and takes no steps; nothing of Bennett's forward-copy-reverse construction is
formalized. The genuine target restricts `f` to computable functions with steps
from a Turing-machine simulation (`Mathlib.Computability.TuringMachine`).

Secondary (flag to parent, not blocking): proof_kind "genuine" overstates this closure — a retag toward the vacuous/degenerate-witness bucket is defensible and matches the 2026-08-06 full-audit theme of undisclosed vacuities inside genuine:591, though here the vacuity IS disclosed in proof comments, just not on the doc-visible surface.

## SplitProperty — confirmed

**Evidence:** PhysProof/Physics/QFT/Axioms/HaagKastler.lean:1113-1126 — "structure SplitProperty (hk : HKTheory) where / split : ∀ (O₁ O₂ : Set MinkowskiSpace) (h : O₁ ⊆ O₂), ∃ (C : ℝ), 0 < C ∧ ∀ (a : hk.net.algebra O₁), ‖hk.net.embed O₂ (hk.net.inclusion O₁ O₂ h a)‖ ≤ C * ‖hk.net.embed O₁ a‖". HaagKastler.lean:270-271 (field of LocalAlgebraNet, so it holds for EVERY theory) — "embed_compatible : ∀ (O₁ O₂ : Set MinkowskiSpace) (h : O₁ ⊆ O₂) (a : algebra O₁), embed O₂ (inclusion O₁ O₂ h a) = embed O₁ a". Substituting, the split bound becomes ‖embed O₁ a‖ ≤ C * ‖embed O₁ a‖, satisfied identically by C = 1: every HKTheory inhabits SplitProperty via ⟨fun O₁ O₂ h => ⟨1, one_pos, fun a => by rw [hk.net.embed_compatible O₁ O₂ h a, one_mul]⟩⟩. Zero Buchholz-Wichmann content confirmed: the field uses mere ⊆ (not compact containment O₁ ⊂⊂ O₂), has no intermediate type I factor, and no nuclearity — the "nuclear map ... finite trace norm" text at 1120-1123 is a comment, not formalized. The "activated by the mass gap" claim is at line 1093: "This is the algebraic manifestation of phase space localization and is activated by the mass gap via exponential clustering." The trailing comment at 1127-1131 ("SORRY STATUS: The split property structure -- DIFFICULTY: Hard — the type I factor intermediate is difficult to express...") misleads: the statement as formalized is provable in two lines for every theory, gapless ones included. Mitigating: grep shows SplitProperty is consumed by no theorem — only its definition, #check (line 1304), and prose mentions (1065, 1235, 174) in this one file.

**Classification note:** .sorry-db has ZERO entries matching "SplitProperty" (grep -c = 0) — the declaration is untracked, so contrary to the audit synthesis's placement it does not literally sit inside genuine:591 (structures are trackable: "structure HKTheory" in the same file is tracked proof_kind:genuine). A partial in-source disclosure exists — the s647 formalization-status note (lines 1062-1069, echoed at 172-175 and 1229-1235) says "SplitProperty as a structure (stated, not derived from clustering)" and "the Buchholz-Wichmann derivation ... NOT constructed" — but it discloses only the missing derivation, not the strictly stronger defect that the statement itself is trivially inhabited by every HKTheory with C = 1. That vacuity is undisclosed, and the "DIFFICULTY: Hard" comment actively suggests the opposite.

**Action:** disclose — append to the SplitProperty docstring (before "Reference:", matching the file's **Honesty note** idiom) and delete or correct the misleading 1127-1131 "DIFFICULTY: Hard" comment:

**Honesty note (audit 2026-08-06).** As formalized, this structure is
inhabited by EVERY `HKTheory`: `embed_compatible` gives
`embed O₂ (inclusion O₁ O₂ h a) = embed O₁ a`, so the bound holds with
`C = 1` identically — for gapless theories too. The field carries none of
the Buchholz-Wichmann content (no compact containment `O₁ ⊂⊂ O₂`, no
intermediate type I factor, no nuclearity); a faithful statement is a
build-queue item.

Why disclose rather than demote: the declaration is unconsumed and untracked in .sorry-db, so no reclassification is needed there; the harm is the in-source prose ("activated by the mass gap", "DIFFICULTY: Hard") selling a contentless placeholder as a hard-to-prove physical property, which the drafted note corrects at the point of reading.

## quantumDiscord — confirmed

**Evidence:** All quotes from PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean unless noted. (1) Degenerate sSup set, lines 322-330: "sSup { r : ℝ | ∃ (b : OrthonormalBasis (Fin n_F) ℂ H_F), ... r ≤ vonNeumannEntropy ρ ∧ 0 ≤ r ∧ ... (∀ k : Fin n_F, 0 ≤ measOutcomeProb ρ (b k)) }". The only basis-dependent conjunct is the third, and it is the theorem proved at lines 268-276: "theorem measOutcomeProb_nonneg ... : 0 ≤ measOutcomeProb ρ eₖ" — always true. The ∃ b is always satisfiable (stdOrthonormalBasis, used at line 393 in the nonneg proof itself). So the set = [0, S(ρ)], sSup = S(ρ), J = S(ρ) for every state. (2) Identically-zero discord, line 362: "vonNeumannEntropy ρ - classicalCorrelation ρ" = S(ρ_SF) - S(ρ_SF) = 0; quantumDiscord_nonneg (lines 378-398) therefore proves 0 ≤ 0 in value. (3) DPI narrative with no DPI proof: lines 241-242 "For non-negativity: the data processing inequality (measurement cannot increase mutual information) gives J ≤ I, hence δ ≥ 0"; line 361 "Discord is non-negative by the data processing inequality"; lines 367-369 "This follows from the data processing inequality..." — but the actual proof (383-398) is "apply csSup_le ... intro r ⟨_, hr_bound, _, _⟩; exact hr_bound", i.e. it reads back the r ≤ S(ρ) bound baked into the set definition; grep finds no DPI formalization in the file. (4) "I" is joint entropy: ρ : DensityOperator (H_S ⊗[ℂ] H_F) and DensityOperator.lean lines 270-276 defines vonNeumannEntropy as -Σ λᵢ ln λᵢ of the given operator — applied to the JOINT state with no partial trace, this is S(ρ_SF), while docstrings at lines 227 and 340 define "I(S:F) = S(ρ_S) + S(ρ_F) - S(ρ_SF)". Git: file untouched since commit df4022966 (s648) except a PLG/SVG comment backfill; audit line numbers (~302-398) match the live tree exactly.

**Classification note:** .sorry-db lists both "def quantumDiscord" and "theorem quantumDiscord_nonneg" as status: done, proof_kind: genuine, with no tags and no note; assert_no_sorry gates at lines 554-555 count both clean. No in-source honesty disclosure of the degeneracy exists: lines 297-299 admit only "we define the set ... abstractly" and mis-state the bound as "0 ≤ J ≤ I" (it is joint entropy, and J is pinned to exactly S(ρ)); the PLAIN block (lines 71-73) advertises "a proof that this number can never dip below zero" — confidence 72 with a breaks-note that does not mention the degeneracy.

**Action:** disclose — the file's own honest idiom (cf. the strong_qd_implies_approx_sbs opaque-Prop note at lines 495-503 and the "-- SORRY STATUS:" inline notes at 460-464) is to keep the debt visible in-source; pair the comment with retagging quantumDiscord_nonneg genuine→vacuous in .sorry-db, since 0 ≤ 0 is the value proved. Drafted comment, to insert immediately after line 398 (end of quantumDiscord_nonneg), matching the sibling "-- SORRY STATUS:" idiom:
  -- SORRY STATUS: DEGENERATE (audit 2026-08-06) — the sSup set's only
  -- basis-dependent conjunct (∀ k, 0 ≤ measOutcomeProb ρ (b k)) is the theorem
  -- measOutcomeProb_nonneg, so the set is exactly [0, S(ρ_SF)] and
  -- classicalCorrelation ρ = S(ρ_SF) for EVERY state: quantumDiscord ρ ≡ 0 and
  -- this theorem proves 0 ≤ 0. The data-processing-inequality narrative above is
  -- NOT formalized; honest repair needs conditional states + measured conditional entropy.
A matching one-line correction belongs in the classicalCorrelation docstring (replace the "key mathematical content is captured by the bounds 0 ≤ J ≤ I" sentence, and rename "I" to joint entropy S(ρ_SF) at lines 337-341/357-361), plus a PLAIN-block breaks-note update — but the six-line SORRY STATUS above is the load-bearing disclosure.

## proton_decay_dimension6_operator — partially_confirmed

**Evidence:** CORE CLAIM CONFIRMED — PhysProof/Physics/GUT/GeorgiGlashow.lean:632-634: "theorem proton_decay_dimension6_operator :\n    ∃ (d : ℕ), d = 6 ∧ d > 4 := by\n  exact ⟨6, rfl, by norm_num⟩". The type references no formal definition (no OperatorDimension, no Lagrangian structure); the statement is logically equivalent to 6 > 4, and the witness is pinned by the conjunct d = 6, so the existential adds nothing. All physics lives in the name and the docstring (lines 621-631: "L_eff ∼ (g²/M_X²) · (qqql) ... This is a dimension-6 operator suppressed by M_X² ∼ M_GUT². Reference: Georgi & Glashow (1974); Nath & Perez, Phys. Rep. 441 (2007)"), which carries NO honesty disclosure. The s647 idiom exists in the SAME file — line 588-591: "NOTE (s647 audit): demoted from a named theorem (`su5_adjointDim`) to an `example` — it was a verbatim duplicate of `su5_dim` ... double-counting the same numeral arithmetic" — and the exact precedent for this defect class is PatiSalam.lean:676-677: "NOTE (s647 audit): demoted from a named theorem (`patiSalam_new_bosons`) to an `example` — the statement is the bare numeral identity 21 - 12 = 9". Unchanged since the audit (git revision as of 2026-08-06 has the identical theorem at line 632). SIBLING CLAUSE REFUTED — "every sibling bookkeeping theorem in GUT/ carries an s647-style disclosure" is false: GeorgiGlashow.lean:598 "theorem adjoint_decomposition_dim : 8 + 3 + 1 + 3 * 2 + 3 * 2 = 24 := by norm_num" and line 605 "theorem num_leptoquark_bosons : 3 * 2 + 3 * 2 = 12 := by norm_num" are bare numeral identities that remain NAMED theorems with no disclosure in the live tree.

**Classification note:** Not in .sorry-db at all — raw-text search for "proton_decay" and "dimension6" over the DB returns nothing (853 tracked sorrys, 5 GeorgiGlashow entries, all inclSM/fiveBarRep-family, all proof_kind:genuine). The declaration was born-proved and never entered the sorry pipeline, so it has no proof_kind and is not part of the genuine:591 done bucket. No in-source honesty disclosure exists near the declaration, and the live detector reports (.degenerate-witness-report.json, .name-claim-report.json, .construction-tautology-report.json) do not flag it — it sits in every classifier's blind spot.

**Action:** demote-to-example — the file's own s647 precedent (su5_adjointDim here; patiSalam_new_bosons, goldstone_count, hierarchy_ratio elsewhere in GUT/) demotes exactly this class: a numeral fact wearing a physics-claim name. Demotion removes the misleading name (which is where all the physics lives) while keeping the arithmetic and the reference. Drafted replacement, matching the sibling idiom:

/-- Proton decay in SU(5) proceeds via dimension-6 operators: L_eff ∼ (g²/M_X²)·(qqql),
    suppressed by M_X² ∼ M_GUT². Reference: Georgi & Glashow (1974); Nath & Perez,
    Phys. Rep. 441 (2007).

    NOTE (s798, 2026-08-06 audit): demoted from a named theorem
    (`proton_decay_dimension6_operator`) to an `example` — the statement was
    `∃ d, d = 6 ∧ d > 4`, a pinned-witness numeral tautology equivalent to `6 > 4`;
    no formal operator-dimension structure exists for it to reference. The physics
    lived entirely in the name. Formalizing "dimension of an effective operator"
    is an open build-queue item. -/
example : ∃ (d : ℕ), d = 6 ∧ d > 4 := ⟨6, rfl, by norm_num⟩

If the name must be preserved (it appears only in META audit docs, no source or dashboard references — grep confirms), the minimal alternative is disclosure-in-place: append the NOTE paragraph above to the existing docstring, keeping the theorem. Either way, the two undisclosed named numeral siblings at lines 598 and 605 deserve the same treatment in the same pass.

## verified_digital_physics_bootstrap — confirmed

**Evidence:** PhysProof/Targets/DigitalPhysicsBootstrap.lean:1017-1022 — the full proof body: "constructor / · obtain ⟨prog, inp, bfFuel, output, hrun⟩ := h_tc_bf { constants := fun _ => none, defeqs := fun _ => False } default 0 / exact ⟨prog, inp, bfFuel, output, hrun⟩ / · exact h_itfrombit" — h_sound never appears; the second conjunct is h_itfrombit passed through verbatim.

Lines 1002-1007 (h_sound, the ONLY hypothesis touching the verified typechecker): "(h_sound : ∀ (env : Metatheory.VEnv) (decl : Metatheory.VConstant) (fuel : Nat), Metatheory.typeCheck env decl fuel = .accepted → ∃ u : Metatheory.VLevel, Metatheory.HasType env decl.uvars [] decl.type (Metatheory.VExpr.sort u))" — unused.

Lines 991-995 (h_tc_bf): "(h_tc_bf : ∀ (env : Metatheory.VEnv) (decl : Metatheory.VConstant) (fuel : Nat), ∃ (prog : List BFInstruction) (inp : List UInt8) (bfFuel : Nat) (output : List UInt8), bfRunOnInput prog inp bfFuel = some output)" — the bound env/decl/fuel are unused in the body, which never mentions Metatheory.typeCheck; it asserts only that SOME BF program on SOME input with SOME fuel halts with SOME output.

Foundations/ItFromBit/Interpreter.lean:170-171: "def bfRun (prog : List BFInstruction) (s : BFState) : Nat → Option BFState / | 0 => if prog.isEmpty then some s else none" and 183-185: "def bfRunOnInput ... := (bfRun prog (BFState.initial inp) fuel).map BFState.outputBuf" — hence bfRunOnInput [] [] 0 = some [], so ⟨[], [], 0, [], rfl⟩ discharges h_tc_bf uniformly: trivially satisfiable.

Lines 985-986 (docstring overclaim, no disclosure): "The self-referential loop now has machine-checked trust at every link except the sorry'd compilation steps (RM encoding, BF compilation)."

Contrast lines 580-589 (sibling's s648 disclosure idiom): "**s648 honesty restatement.** The pre-s648 statement was a `P → Q → Q` identity: ... the It-from-Bit hypothesis was bound as `_h_itfrombit` and never used, and the conclusion was independently satisfiable by any BF program that prints 1 ..." — verified_digital_physics_bootstrap retains exactly this defect family: its conclusion's first conjunct (lines 1009-1011) is independently satisfiable by ⟨[], [], 0, []⟩ with no hypothesis, and its second conjunct is its own h_itfrombit hypothesis with nothing changed.

**Classification note:** Not in .sorry-db at all (raw-text search finds zero occurrences — sorry-free theorems that never carried a sorry are untracked, so it has no proof_kind and silently sits inside the genuine bucket of the file). Not flagged in .conditional-form-report.json. No in-source disclosure exists for THIS theorem: the s648 honesty pass (module header lines 233-244) restated the sibling digital_physics_bootstrap and disclosed its old P→Q→Q defect, but verified_digital_physics_bootstrap was left untouched with the same defect family, and its docstring (lines 985-986) affirmatively overclaims: "The self-referential loop now has machine-checked trust at every link except the sorry'd compilation steps."

**Action:** disclose — the s648 pass restated the sibling but skipped this theorem; the minimum honest fix is a docstring disclosure in the file's own s648 idiom (a full restatement tying the detector to typeCheck's verdict would be the s648-grade repair, but disclosure is the immediate non-destructive step). Draft comment to append to the docstring before line 988's closing "-/":

**Honesty note (audit 2026-08-06).** Of the three hypotheses only `h_itfrombit`
is load-bearing: the conclusion's second conjunct is that hypothesis verbatim,
and its first conjunct is independently satisfiable (`bfRunOnInput [] [] 0 =
some []`). `h_sound` — the Lean4Lean soundness statement, the only link that
mentions the VERIFIED typechecker — is never used in the proof, and `h_tc_bf`
is trivially satisfiable by the empty program and nowhere mentions
`Metatheory.typeCheck`. The "verified" strengthening over
`digital_physics_bootstrap` is therefore prose, not type; an s648-style
restatement that ties the detector's output to `typeCheck`'s verdict remains open.

## solomonoff_dominance — confirmed

**Evidence:** 1) ZERO COMPUTABILITY CONTENT — PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:388-409: `structure ComputableMeasure (U : PrefixFreeInterpreter) where` has exactly four fields: `prob : List UInt8 → ℝ`, `nonneg : ∀ x, 0 ≤ prob x`, `descriptionLength : ℕ`, and `dominated_by_prior : ∀ x, prob x ≤ (2 : ℝ) ^ (descriptionLength : ℤ) * solomonoffPrior U x` (lines 408-409). Nothing ties `prob` to `U.eval` or any program; `descriptionLength` is a bare ℕ any value of which is admissible. "Computable" is nominal.

2) FIELD IS THE CONCLUSION / 2^k — line 442-445: `theorem solomonoff_dominance : ∀ (U ...) (μ : ComputableMeasure U), ∃ (c : ℝ) (_ : 0 < c), ∀ (x ...), solomonoffPrior U x ≥ c * μ.prob x`. Proof body lines 446-462 sets `c = 2^(-k)`, takes `have hdom := μ.dominated_by_prior x` (line 454), then closes by `zpow_neg`/`div_le_iff₀`/`linarith` — pure algebraic rearrangement. The NARRATIVE block admits this verbatim at lines 143-144: "The proof proceeds by algebraic rearrangement of the dominated_by_prior axiom, dividing through by 2^k to isolate the bound."

3) PARTIAL DISCLOSURE EXISTS — structure docstring lines 380-385: "The HARD part — proving that any lower semicomputable μ satisfies this — is computability theory that lives outside our formalization"; PLAIN breaks line 78: "the dominance guarantee ... is assumed via a structural field rather than depicted as proven"; CompressionIntelligence.lean:344-348 witness-depth note: "the dominance bound is the defining computability field dominated_by_prior ... the lower-semicomputability hard part is unformalized". BUT the theorem's own docstring (lines 411-441) is billed "**Theorem 11: Solomonoff dominance — the universal prior dominates all computable measures**" with "It is the BEST possible predictor" and a Physics-significance section, and carries NO honesty-note of the sibling idiom.

4) CASCADE — BornRuleFromBits.lean:293-299: `born_rule_from_algorithmic_probability` ("Theorem 12", line 259) takes `μ : ComputableMeasure U` and calls `obtain ⟨c, hc, hdom⟩ := solomonoff_dominance U μ`; line 269 cites "(solomonoff_dominance, Theorem 11)"; `solomonoff_bounds_born_probability` (line 350-364) derives from Theorem 12. That file discloses computability-as-HYPOTHESIS (lines 282-285) but not that the hypothesis field IS the dominance bound itself.

5) DETECTOR EVASION — .conditional-form-report.json contains no mention of solomonoff or ComputableMeasure (grep + json scan both negative): the structure-field indirection evades `make conditional-form`, which the project's Core Principle 5 names as exactly this pattern ("takes the conclusion as a hypothesis and repackages it ... specification, not proof").

Refinement against the audit: "definitionally circular" is imprecise — no axiom is discharged against itself; the correct project term is conditional-form (specification) routed through a structure field. Every other clause of the audit claim is true of the live tree.

**Classification note:** .sorry-db has `theorem solomonoff_dominance` (AlgorithmicProbability.lean) status=done, proof_kind=genuine, no tags, no note; `theorem born_rule_from_algorithmic_probability` (BornRuleFromBits.lean) also done/genuine. In-source disclosure exists but is displaced: the ComputableMeasure structure docstring (lines 380-385), the field docstring (calling itself "the right axiom", 397-407), the NARRATIVE block (143-144), the PLAIN breaks line (78), and CompressionIntelligence.lean:344-348 all disclose the mechanism — but the theorem's own docstring (411-441, the surface that bills it "Theorem 11") carries no honesty note, and no detector report flags either declaration.

**Action:** disclose (with drafted comment text below); additionally the .sorry-db proof_kind for solomonoff_dominance warrants review for genuine→specified (conditional-form) since the field indirection is exactly the Core-Principle-5 pattern the conditional-form bucket exists for — a proof-kind decision belongs to the honest-count reclassification pass, not this read-only verification. Why: the mathematics is a one-step algebraic unpacking of an assumed field, the existing disclosures are real but sit everywhere EXCEPT the "Theorem 11" docstring readers actually see, and the sibling files already have the exact idiom (BornRuleFromBits.lean:286-289, 322-330). Drafted comment, to insert into the solomonoff_dominance docstring immediately before the "Reference:" line (matching the s646/s749 honesty-note idiom):

**Honesty note (audit 2026-08-06):** read "Proof" above literally — this theorem is
definitional repackaging, not the Li–Vitányi Thm 4.3.3 content. `ComputableMeasure`
carries no computability: `descriptionLength` is a bare ℕ tied to no program, and
`dominated_by_prior` IS this conclusion multiplied through by `2^k`, so the body below
is algebra (divide by `2^k`). The hard direction — lower semicomputability ⇒ dominance —
is unformalized (see the structure docstring). Theorem 12 in BornRuleFromBits inherits this status.

## happy_ryu_takayanagi — confirmed

**Evidence:** Definition (PhysProof/Foundations/Pregeometry/TensorNetwork.lean:219-221): "noncomputable def HaPPYCode.holographicEntropy (code : HaPPYCode) (_minimalCutSize : ℕ) : ℝ := _minimalCutSize * Real.log code.bondDim". Theorem (TensorNetwork.lean:253-259): "theorem happy_ryu_takayanagi (code : HaPPYCode) (minCut : ℕ) : code.holographicEntropy minCut = minCut * Real.log code.bondDim := by unfold HaPPYCode.holographicEntropy; ring" — the conclusion is the definition with the parameter renamed; after unfold the goal is syntactically reflexive. The proof never uses code.isPerfect, yet the in-statement comment (lines 254-256) claims "S(A) = minCut × log(χ) (follows from perfect tensor property, `code.isPerfect` is already in the structure by the `IsPerfectHaPPY` placeholder; no extra hypothesis needed)" — a false stated reason: the equality holds for any HaPPYCode regardless of perfection. No entanglement entropy of a boundary state is defined anywhere in the file, so the genuine RT content (entropy = min cut) is not stated, only the formula's self-identity. Declaration docstring (246-252) frames it as "**Discrete Ryu-Takayanagi**... This is proven (not sorry'd) in the original paper for perfect tensors" with no tautology flag. Partial mitigations found: file-header PLAIN gloss (line 34) says "The one fully-proved statement is just that the formula equals its own definition"; .file-confidence-shards/B.json justification says "happy_ryu_takayanagi is the one cleanly proved theorem (definitional unfold + ring)". The .construction-tautology-report.json (2026-08-06) lists it in neither undisclosed (61) nor disclosed (145) — a detector blind spot, plausibly because its closer is unfold+ring rather than rfl/decide.

**Classification note:** .sorry-db has NO entry for happy_ryu_takayanagi (grep count 0) — it never entered the sorry pipeline, carries no proof_kind, and is not part of the done:684 honest count; the file's tracked entries are TensorNetwork.totalBondDim (genuine) and mera_entanglement_area_law / bond_dimension_is_bekenstein (both axiom_discharged). In-source disclosure exists only at FILE level (the PLAIN gloss at line 34 plainly admits the formula equals its own definition); at the DECLARATION there is no disclosure, and the inline comment actively misattributes the proof to the perfect-tensor property.

**Action:** disclose — add the project's declaration-level tautology flag AND correct the false inline attribution (per the s787 stated-reasons-are-the-target memory). Draft, appended to the docstring at lines 246-252 and replacing the misleading comment at 254-256: "TAUTOLOGY OF CONSTRUCTION: `holographicEntropy` is DEFINED as minCut × log(χ), so this theorem restates that definition (`unfold` + `ring`); `code.isPerfect` is never used and the equality holds for imperfect codes too. The genuine Ryu-Takayanagi content — that this formula equals the entanglement entropy of the boundary state — is proved for perfect tensors in Pastawski et al. (2015) and enters this file only as the `IsPerfectHaPPY.placeholder` axiom." Why: the mathematics is a definitional identity whose declaration-level prose currently points the reader away from that fact; per the detector's own recommendation idiom, disclose in place — do not delete the theorem and do not weaken it to sorry.

## neural_simulation_thesis — confirmed

**Evidence:** PhysProof/Targets/NeuralVerification.lean:1174-1193 (live tree, matches audit location). Hypothesis 2, comment-labeled "The UAT: neural networks can approximate any continuous function" (line 1181), is formally: "(∀ (f : ℝ → ℝ) (hf : Continuous f) (ε : ℝ) (hε : 0 < ε), ∃ (m : ℕ), m > 0)" (lines 1182-1183) — all four binders unused, trivially satisfied by m := 1, asserts nothing about approximation. Hypothesis 3 (lines 1186-1187): "(∃ (prog : List BFInstruction) (inp : List UInt8) (fuel : ℕ), bfRunOnInput prog inp fuel = some [1])". Conclusion (lines 1190-1191): "∃ (detector : List BFInstruction) (encoding : List UInt8) (fuel : ℕ), bfRunOnInput detector encoding fuel = some [1]" — hypothesis 3 with binders renamed. Proof (lines 1192-1193): "intro _h_itfrombit _h_uat ⟨prog, inp, fuel, hrun⟩ / exact ⟨prog, inp, fuel, hrun⟩" — hypotheses 1 and 2 discarded, hypothesis 3 repackaged. Supporting rot: the axiom-trace comment (lines 1262-1266) claims the theorem "depends on: it_from_bit ... sorryAx (from gapDetectorUnary_correct)" — false of the proof term, which uses neither. Both siblings carry disclosures this decl lacks: line 1110 "-- SORRY STATUS: conditional form" on neural_extends_bf_gap_detection; lines 1235-1240 "**Honesty note (unused-hypothesis audit, session 749)**" on neural_yangmills_gap_bound.

**Classification note:** .sorry-db has NO entry for neural_simulation_thesis (grep count 0; only neural_certified_gap_detection, neural_extends_bf_gap_detection(_unconditional), neural_extends_bf_gap_detector exist) — it never carried a sorry, so it sits entirely outside the 684-done/591-genuine census and has no proof_kind. No detector flags it: .conditional-form-report.json flags sibling neural_extends_bf_gap_detection:1087 but misses this decl (arrow-form hypotheses, so the anonymous-constructor-from-named-binders pattern doesn't fire); .unused-hypothesis-report.json covers the file but skips it (underscore-prefixed intro names). Partial module-level disclosure exists: the NARRATIVE block (line 162) says neural_simulation_thesis "repackage[s] supplied witnesses or premises" — but no source comment anywhere discloses that the "UAT" hypothesis is trivially true, and the inline label (1181) plus docstring item 2 (line 1166) actively misdescribe it as the real UAT.

**Action:** disclose — add a local honesty note between the docstring and the theorem (after line 1173), matching the sibling idiom at lines 1235-1240, and fix the false inline label. Drafted comment text:

**Honesty note (recovered-audit verification, 2026-08-07).** This theorem is
conditional-form scaffolding, not a proof of the thesis. Hypothesis 2, labeled
"UAT," is `∀ f hf ε hε, ∃ m : ℕ, m > 0` — trivially true (`m = 1`, all binders
unused) and silent about approximation; the genuine UAT is
`universal_approximation_scalar_unconditional` (line ~676). The conclusion is
hypothesis 3 with binders renamed, and the proof discards hypotheses 1-2, so
the axiom-trace comment below (it_from_bit / sorryAx) describes the *intended*
dependence, not the proof term. The content of this declaration is its docstring's
loop diagram; the theorem itself certifies nothing.

Why disclose rather than demote: the decl is already outside the honest-count census (no .sorry-db entry), so there is nothing to retag; and deleting it would lose the Part VI narrative anchor — the project's established remedy for exactly this pattern (see neural_yangmills_gap_bound s749) is an in-source honesty note. Secondary edits the note motivates: reword the line-1181 comment ("The UAT: ..." → "A placeholder standing where the UAT belongs (see honesty note)") and correct the stale axiom-trace comment at 1262-1266.
