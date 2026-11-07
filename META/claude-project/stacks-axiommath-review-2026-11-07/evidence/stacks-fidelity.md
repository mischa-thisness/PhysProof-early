# Unit stacks-fidelity: does the Lean say what the Stacks tag says?

Agent: Claude (Claude-family model), run 2026-11-07 (local clock 2026-11-06). Read-only.
Tests formalization.yaml's claim (scout facts) that each StacksFrontier statement "was checked against its Stacks tag".

## Method
- Sample: notes/_sample.json line 2 = 15 StacksFrontier tags chosen by the lead by SHA-256 order within kind
  (5 theorem/proposition-ish, lemmas, definitions; see sample), plus the 6 status=`wrong` tags from line 1.
- Stacks text: `curl https://stacks.math.columbia.edu/data/tag/<TAG>/content/statement` (HTML fragment, cheapest readable form;
  `/content/full` adds the proof). Accessed 2026-11-07. CAVEAT: this is the LIVE Stacks text; Stacks repo pins
  Stacks commit a5811b23 (formalization.yaml per scout facts). Live text may differ from the pinned text. Not checked per tag.
- Entity JSON: https://d23b0nulxkxrgx.cloudfront.net/stacks-site-20261104-160102/api/entity/<TAG>.json (accessed 2026-11-07),
  saved under the session scratchpad sf-dl/entity/ (untrusted data). Fields used: declarations[].name/file/range/signature/provenance/uses_sorry.
- Lean source: `git -C repo/Stacks show HEAD:<file>`, HEAD = 5ed82d1 (verified `git log --oneline -3`).
- Helper scripts: scripts/stacks-fidelity/fetch.sh, ent.py.

## Background facts found on the way
- Site label: status `wrong` renders as "needs correction" (stacks-data/app.js, function statusLabel: `wrong:"needs correction"`).
- Entity JSON and api_library.json carry NO reason text for `wrong` status (fields: tag, kind, status, chapter, section,
  sources(null), declarations). api_tasks.json does not mention 5 of the 6 wrong tags; its hits for "0780" are
  MR number substrings (MR0780076), not the tag. Command: grep -o TAG api_tasks.json | wc -l.
- GitHub issue #5 (koffie, 2026-11-05T14:50Z, open, no comments at access): asks for "an accessible list of errata";
  says errata are only in "the raw lean source" and the blog post. Source: https://api.github.com/repos/AxiomMath/Stacks/issues/5 (2026-11-07).
- Blog https://axiommath.ai/research/the-stacks-project-formalized/ (accessed 2026-11-07, via WebFetch summary, so paraphrase-grade):
  says "dozens of statements ... required local refinement" (missing hypotheses, positive-characteristic edge cases,
  claims failing in stated generality); corrected versions formalized alongside counterexamples; kept in Axiom's own repo
  after a 2026-10-21 request from Johan de Jong not to send AI PRs upstream. Fidelity checks described: multi-agent auditing,
  semantic cross-checks against source text, targeted audits of foundational definitions. Names no tags; no mention of human review per statement.

## Part A: the six `wrong` ("needs correction") tags

### 0F2W (Lemma 37.73.5, More on Morphisms / Affine stratifications) — status wrong
- Stacks: "Let X be a separated scheme which has an open covering by n+1 affines. Then the affine stratification number
  of X is at most n." Def 0F2V (37.73.4) defines that number only for X "nonempty quasi-compact and quasi-separated".
- Lean: `AlgebraicGeometry.affineStratificationNumber_le_of_isOpenCover`,
  StacksFrontier/AlgebraicGeometry/MoreMorphisms/AffineStratification/CoverBound.lean:145-156@5ed82d1:
  `[X.IsSeparated] (U : Fin (n+1) → X.Opens) (hU : IsOpenCover U) (hUaff : ∀ i, IsAffineOpen (U i)) : affineStratificationNumber X ≤ n`.
  Proof is a real construction (strata U_i \ ⋃_{j>i} U_j, lines 53-116), not a junk-value shortcut.
- Def: `affineStratificationNumber X := sInf {n | Nonempty (AffineStratification X (Fin (n+1)))}`
  (.../AffineStratification/Defs.lean:66-70@5ed82d1); docstring lines 30-34 disclose the junk value 0 outside the
  nonempty qcqs case.
- Grade (vs Stacks text): FAITHFUL, confidence medium. The Lean statement is word-for-word the Stacks lemma; it drops
  "nonempty" because the total Lean def gives a value for empty X too.
- What is wrong: UNCHECKABLE from published data — no reason text in entity JSON, library JSON, Lean attribute (`@[stacks 0F2W]`
  with no comment) or docstring (CoverBound.lean:145-146). INFERENCE: the only defect I can see is that the Stacks lemma
  does not assume X nonempty while Def 0F2V needs it; the Lean is unaffected. Disclosure: status flag only.
- PhysProof checks: vacuity no (hypotheses met by any affine scheme, n=0); not conditional; definitional smuggling:
  the sInf junk value (0 when no stratification exists) cannot make this bound easier for a qc separated X because
  the proof exhibits the stratification; no Prop-def stand-in.

### 03SS (Remark 64.3.6, The Trace Formula / Frobenii) — status wrong
- Stacks: "It may or may not be the case that F^f_U equals π_U." But Def 64.3.4 (tag 03SQ, fetched) defines the
  geometric Frobenius as "π_X : X → X over Spec(k) which equals F_X^f". Read literally the remark contradicts the definition.
- Lean: `Stacks.Frobenius.geometricFrobenius_left_eq_absoluteFrobenius_pow_and_exists_ne`,
  StacksFrontier/AlgebraicGeometry/Frobenius.lean:376-405@5ed82d1: a conjunction of (1) for all finite k with p^f elements and
  U over Spec k, (geometricFrobenius U p f).left = (absoluteFrobenius)^f, and (2) there exist a scheme U over two
  finite fields k, k' whose two geometric Frobenii differ (witness: Spec F_4 over F_2 and over itself, lines 394-405).
- What is wrong: the Stacks text (the remark as worded). The Lean replaces it with the corrected content: equality
  always holds for a fixed base field (conjunct 1), and the remark's likely intent, dependence on the base field, is
  proved as conjunct 2. Proof is genuine (uses exists_pow_ne_self, lines 333-342; no sorry per entity JSON uses_sorry=false).
- Disclosure: docstring lines 376-380 explain the "exponent is read off from the base field" reading, but do not say
  the Stacks remark is false. No attribute comment. Grade vs Stacks text: MISMATCH by design (a corrected restatement),
  confidence high. Not vacuous (explicit witness), not conditional.

### 0780 (Lemma 78.14.2, Groupoids in Algebraic Spaces / Crystals in qcoh sheaves) — status wrong
- Stacks: for a groupoid (U,R,s,t,c) in algebraic spaces over B with s,t flat, "there exists a set T and a family"
  (F_t, α_t) of QCoh(U,R,s,t,c) such that every object is the directed colimit of its submodules isomorphic to one of them.
  The mathematical content is the SET-size bound (a generating set, used for Grothendieck-abelian / enough injectives).
- Lean: `AlgebraicGeometry.Space.QuasicoherentModule.exists_generating_family`,
  StacksFrontier/AlgebraicGeometry/Spaces/Groupoids/QuasicoherentGenerators.lean:85-108@5ed82d1:
  `∃ (T : Type (u + 1)) (F : T → QuasicoherentModule B S hS G), ∀ M, IsFiltered (IsomorphicGeneratorSubobject T F M) ∧ Nonempty (IsColimit ...)`.
- Proof (lines 96-108): `refine ⟨QuasicoherentModule B S hS G, fun M => M, ?_⟩` — T is the type of ALL quasi-coherent
  modules and F = id; then M's top subobject is terminal in the index category, so the colimit is trivial.
  The flatness hypotheses are named `_hs`, `_ht` and are unused.
- Grade: VACUOUS-OR-TRIVIAL, confidence high. The universe `Type (u+1)` lets T be the whole class of objects, so the
  "set" (smallness) content of the tag is lost; the statement holds for any category with subobjects. Definitional
  smuggling via universe level, plus unused hypotheses (the PhysProof "conclusion needs no hypothesis" signal).
- What is wrong: the Lean statement (it is too weak / trivially true), not the Stacks text (INFERENCE: the Stacks
  lemma is standard; I see no defect in its text). The `wrong` status is consistent with this, but the reason is not
  published. Disclosure in source: none. The module docstring (lines 13-16) still says Stacks asserts "a *set*",
  and the theorem docstring (85-88) claims the tag without noting that T ranges over all modules.
- Downstream: entity JSON canonical_dependents = ["0781"], and 0781 is in my sample (graded below; check whether
  it inherits this weakness).

### 0DIR (Remark 77.13.7, Flatness on Algebraic Spaces / Grothendieck's Existence Theorem, bis) — status wrong
- Stacks: the section's result "can be generalized. It is probably correct if we only assume X → Spec(A) to be
  separated, of finite presentation, and K_n pseudo-coherent relative to A_n supported on a closed subset proper over A_n
  ... If we ever need this, we will formulate a precise statement". No precise claim.
- Lean: two declarations in StacksFrontier/AlgebraicGeometry/Spaces/Deformations/DerivedExistenceHypotheses.lean@5ed82d1:
  `isSeparated_and_isFinitePresentation` (lines 85-93; proof `⟨D.proper.1, D.finitePresentation⟩`, i.e. two fields of the
  0DIK situation structure) and `isProperOver_stageProjection` (lines 95-110; every closed subset of X_n is proper over A_n).
  Both only show that the OLD hypotheses (0DIK) imply the proposed weaker ones on X and on supports.
- Attribute comments disclose it: `@[stacks 0DIR "comparison of hypotheses on X only; the generalization is merely probable
  in the source, which gives no precise statement of it, and is not proved here"]` (lines 88-89; same pattern 98-99).
  Module docstring lines 41-46 say the pseudo-coherence comparison is not done (library has 0CSY/0DII only for schemes).
- Grade: VACUOUS-OR-TRIVIAL relative to the remark's content (the first decl is structure-field projection; neither
  touches the generalization), honestly disclosed; confidence high. As a formalization of the tag: FAITHFUL-WEAKER at most.
- What is wrong: INFERENCE — the tag is a speculative remark with no statement, so no faithful formalization exists;
  the status `wrong` is the project's label, reason unpublished beyond the attribute comment. The Lean is honest.
- PhysProof checks: no Prop-def stand-in; conclusion is essentially contained in the hypotheses structure
  (DerivedExistenceSituation has fields `proper`, `finitePresentation`) — "conclusion among hypotheses" for decl 1.

### 0FBC (Remark 42.52.3, Chow Homology / Properties of localized Chern classes) — status wrong
- Stacks: a notational definition, c^(p)(Z→X,E) = 1 + c_1(E) + ... + c_{p-1}(E) + c_p(Z→X,E) + c_{p+1}(Z→X,E) + ...
  in A^(p)(Z→X) of Remark 42.34.7.
- Lean: `Stacks.Chow.totalLocalizedChernClass`, StacksFrontier/AlgebraicGeometry/Chow/BivariantLemmas/TotalLocalizedChernClass.lean:93-103@5ed82d1
  (`⟨fun i => if h : 0 ≤ i.1 then c ⟨i.1, h⟩ else 0, cloc⟩`) plus three component lemmas (105-124, proofs `dite_eq_left`,
  `dite_eq_right`, `rfl`), and a duplicate set for `LocalizedChernData` in TotalLocalizedChernClassData.lean:52-95@5ed82d1.
- Key deviation: the Chern classes are NOT computed from E. `c` and `cloc` are arbitrary families of bivariant classes
  passed as parameters (lines 87-91). Disclosed in the module docstring, lines 33-34: "The Chern classes of a perfect
  object, ordinary and localized, are not in this repository, so they are parameters". Hence the docstring claim at
  line 106 "in degree 0 that is c₀(E) = 1" is not enforced: `c ⟨0⟩` can be any class. The p = 0 edge case is noted
  (lines 47-49): the degree-0 component is then the localized c_0, not the unit.
- Grade: FAITHFUL-WEAKER (a generic "assemble a graded element from two families" definition, with E's Chern classes
  abstracted to parameters); the attached theorems are definitional unfoldings (VACUOUS-OR-TRIVIAL as theorems, which is
  normal for a definition tag). Confidence medium-high.
- What is wrong: UNCHECKABLE (no published reason). INFERENCE candidates: (a) the Stacks display is ill-defined at p = 0
  (the "1 +" term vs the localized c_0), which the Lean docstring flags at lines 47-49; (b) the Lean is a parameterized
  stand-in because Chern classes of perfect objects are missing. Disclosure: module docstring only; attribute comments
  describe which graded piece each lemma covers, not the parameterization.
- PhysProof checks: definitional smuggling — yes in the sense that the object the tag names (Chern classes of E) is
  replaced by free parameters; no Prop def; not conditional.

### 0G8C (Lemma 50.23.9, de Rham Cohomology / Gysin maps for closed immersions) — status wrong
- Stacks: X → S smooth, Z → X Koszul regular, α ∈ H^q(X, Ω^p_{X/S}): γ^{p,q}(α|_Z) = α ∪ γ^{0,0}(1) in H^{q+c}(X, Ω^{p+c}_{X/S}).
- Lean (main): `Stacks.DeRham.GysinCupHodge.gysinHodgeFormsMapOfConormalRank_hodgeRestriction`,
  StacksFrontier/AlgebraicGeometry/DeRham/Gysin/GysinProjectionFormula.lean:361-432@5ed82d1, hypotheses
  `[IsClosedImmersion i] [LocallyOfFinitePresentation i] [Smooth π] (hE : ConormalRank i c) (hK : IsKoszulRegularImmersion i)`;
  conclusion has a SIGN: LHS = `((q : ℤ) * (c : ℤ)).negOnePow • (cup ...)`, i.e. (-1)^{qc} α ∪ γ^{0,0}(1).
- Disclosure: long attribute comment (lines 378-385) says the sign comes from the library's sign-free identification
  H^q(X,A) ≅ H^{q+c}(RΓ(X, A[-c])) (bridge `hgroupModuleShiftIso`), where the source uses the Koszul-signed one, and
  that under the Koszul-signed identification it is the source's formula. Extra hypotheses `LocallyOfFinitePresentation i`
  and `ConormalRank i c` (conormal locally free of rank c) are, per the comment, "the source's hypotheses" via Lemma 50.23.3.
- Lean (second decl): `Stacks.DeRham.GysinProjection.equationGysinCohomologyMap_comp_eq`, GysinCupProduct.lean:241-294@5ed82d1,
  attribute comment (260-...) says it is "items (1), (2) and (4)" of the source's proof for a family of equations — a partial step, disclosed.
- Inconsistency: the GysinCupProduct.lean module docstring (line 13) states the formula WITHOUT the sign
  (`γ^{p, q}(α|_Z) = α ∪ γ^{0, 0}(1)`), while the main theorem carries (-1)^{qc}. A docstring is not checked by the build.
- Grade: UNCLEAR, confidence low. Either FAITHFUL modulo a sign convention (the Lean's own account) or a genuine sign
  error in the Stacks text (which would explain status `wrong`). Deciding needs the Stacks sign conventions for the
  cup product with shifts (Cohomology 0FKU/0G76/0G77); I did not check them. Not vacuous: hypotheses are standard
  and the proof (lines 408-432) composes named lemmas; entity JSON uses_sorry=false.
- What is wrong: UNCHECKABLE from published data which side; the Lean statement visibly differs from the Stacks text by (-1)^{qc}.

## Part B: the 15-tag sample (sampling method: the lead's SHA-256 order within kind, notes/_sample.json line 2)

### 03SC (Theorem 59.83.10, Étale Cohomology / torsion sheaves on curves) — status lean_ok
- Stacks: k alg. closed, X separated finite type over k of dim ≤ 1, F torsion abelian sheaf on X_et; then the eight
  statements (1)-(8) (vanishing above 2, above 1 if affine or p-power torsion, finiteness x2, invariance under
  alg. closed extension x2, H^2 surjectivity to opens).
- Lean: `Stacks.EtaleCohomology.torsionCurveAssertions`,
  StacksFrontier/AlgebraicGeometry/EtaleCohomology/TorsionSheavesCurves/ScalarExtensionColimit.lean:234-263@5ed82d1
  (proof `TorsionCurveAssertions.of_colimit f hdim F hF`); the conclusion is the Prop structure
  `TorsionCurveAssertions` in .../TorsionSheavesCurves/Statement.lean:52-94@5ed82d1 with eight fields, one per item.
- Field-by-field check: (1)-(3) as `Subsingleton (Sheaf.H F q)`; (4),(5) `Finite (Sheaf.H F q)`; (6),(7)
  `Function.Bijective (etaleCohomologyRestrictionMap (scalarExtensionFst k k' f) F q)`; (8) surjective restriction to
  every `U : X.Opens` at degree 2. Hypotheses: `[IsSeparated f] [LocallyOfFiniteType f] [QuasiCompact f]`,
  `topologicalKrullDim X ≤ 1`, torsion F. All match the tag.
- Small weakening: in (6),(7) the extension `k' : Type u` lives in k's universe (Statement.lean:76, 85), so extensions
  in larger universes are not covered; also an instance hypothesis `[HasExt.{u+1} ...]` (ScalarExtensionColimit.lean:259).
  Not disclosed in the attribute (only SGA "special case" source comments, lines 251-256, which concern the SGA refs).
- Grade: FAITHFUL (essentially; universe-restricted k'), confidence medium-high.
- PhysProof checks: this IS a name ending in "Assertions", but the structure is the faithful conjunction of the tag's
  eight claims and the theorem proves it with no extra hypothesis, so it is not a Prop-def stand-in. Vacuity: hypotheses
  satisfiable (any curve over an alg. closed field). Not conditional. Smuggling: depends on custom
  `IsConstructibleSmallEtaleSheaf`, `IsPrimeToCharacteristicTorsion`, `torsionSheafProperty`, `etaleCohomologyRestrictionMap`
  definitions I did not audit (UNCHECKED; the conclusion uses Mathlib's `Sheaf.H`, which limits the room for smuggling).

### 03H2 (Theorem 37.53.5, Stein factorization, general case) — status lean_ok
- Stacks: f : X → S proper; factorization X → S' → S with f' proper with geometrically connected fibres, π integral,
  f'_*O_X = O_S', S' = Spec_S(f_*O_X), S' the normalization of S in X.
- Lean: 7 declarations split by clause (entity JSON), S' = Mathlib's `f.normalization`, f' = `f.toNormalization`,
  π = `f.fromNormalization` (Mathlib/AlgebraicGeometry/Normalization.lean:122,132 in PhysProof's Mathlib copy, read-only):
  `isProper_toNormalization` (SteinFactorization/Proper.lean:42-57), `geometricallyConnected_toNormalization_of_isProper`
  (ConnectedFibres.lean:453-478, attribute comment "clause (1), the geometric connectedness conjunct ... over an arbitrary
  base"), `isIntegralHom_fromNormalization` (Basic.lean:77-84, needs only qc+qs), `isIso_c_toNormalization_of_isProper`
  (StructureSheaf.lean:169-175, f'_*O_X = O_S' as IsIso of the sheaf map), `overIsoPushforwardSpectrum_of_isProper` +
  compatibility (RelativeSpectrum.lean:89-111), `toNormalization_fromNormalization` (factorization). All @5ed82d1.
- Grade: FAITHFUL, confidence medium. Every clause has a declaration; "S' is the normalization" holds by construction
  since S' is Mathlib's relative normalization. `GeometricallyConnected` is a Stacks-local def I did not open (UNCHECKED);
  its use goes through `GeometricallyConnected.iff_geometricallyConnected_fiber` (ConnectedFibres.lean:448), which
  suggests the fibre-wise meaning.
- Checks: hypotheses minimal (only IsProper); not conditional (docstring line 458: "Unconditional, at the hypotheses of the
  tag"); no Prop-def stand-in. The attribute comments disclose which clause each declaration covers.

### 03QH (Theorem 59.32.4, Henselian rings, five equivalent conditions) — status lean_ok
- Lean: `IsLocalRing.henselian_tfae`, StacksFrontier/RingTheory/Henselian/Characterizations.lean:307-416@5ed82d1,
  `List.TFAE [HenselianLocalRing R, HasCoprimeFactorizationLifting R, FiniteAlgebrasSplitIntoLocalFactors R,
  FiniteTypeAlgebrasSplitOffFiniteLocalFactors R, PointedEtaleAlgebrasSplit R]`. (1) is Mathlib's `HenselianLocalRing`.
- The four custom conditions are transparent `abbrev`s at lines 261-306, each a direct transcription: (2) any f ∈ R[X]
  and coprime g₀h₀ = f̄ lift (Stacks also says "any f", no monic assumption — matches); (3) every module-finite S ≃ₐ
  a finite product of local, module-finite R-algebras; (4) finite type S ≃ₐ (∏ A_i) × C with every minimal prime p of
  κ ⊗ C giving `1 ≤ ringKrullDim ((κ ⊗ C)/p)`; (5) étale A, maximal n over m with κ ≅ A/n compatible with residue maps
  ⇒ A ≃ₐ R × A' sending n to m × ⊤.
- Fidelity notes: algebras are quantified over one universe `Type (max u v)` per instance of the TFAE (standard).
  Condition (5) adds the requirement that κ ≅ A/n be compatible with the residue maps — the natural reading of the
  tag's "κ ≅ A/n". (4) reads "irreducible components have dimension ≥ 1" via minimal primes — standard.
- Grade: FAITHFUL, confidence high. Checks: no vacuity, not conditional, no smuggling (abbrevs are literal),
  the Prop abbrevs are the tag's own conditions (correct use, not stand-ins).

### 0781 (Proposition 96.15.2, QCoh on an algebraic stack is Grothendieck abelian; coherator) — status lean_ok
- Stacks: X algebraic stack: QCoh(O_X) Grothendieck abelian, hence enough injectives and all limits; inclusion into
  Mod(O_X) has a right adjoint Q with Q(F) → F iso for F quasi-coherent.
- Lean has TWO families under this tag (entity JSON lists 11 declarations):
  (a) Unconditional, for `𝒳 : AlgebraicStacks B S hS`: `AlgebraicGeometry.Stack.quasicoherentModules_isGrothendieckAbelian_enoughInjectives_hasLimits`
      (StacksFrontier/AlgebraicGeometry/Stacks/Quasicoherent/AlgebraicStackCoherator.lean:124-152@5ed82d1) and
      `exists_quasicoherentCoherator` (same file 185-207). The separator comes from
      `Space.QuasicoherentModule.isGrothendieckAbelian_of_objects_eq` (line 148) via a smooth groupoid presentation,
      i.e. a genuine bounded-submodule argument — NOT from the trivial Lean statement of 0780 (see Part A).
  (b) Conditional FibredSite forms in .../Quasicoherent/Coherator.lean:77-217@5ed82d1, e.g.
      `isGrothendieckAbelian_quasicoherentModules` assumes `hls` (locally small), `hab5` (exact filtered colimits) and
      `hsep` (a separator) and the proof (lines 93-96) is literally the structure `{ locallySmall := hls, ab5OfSize := ..., hasSeparator := hsep }`.
      These are the PhysProof "conclusion among the hypotheses" pattern, but the attribute comment discloses it:
      "over local smallness, the exactness of filtered colimits, and the separator the source gets from a groupoid presentation" (lines 81-82).
- Grade: FAITHFUL (via family (a)), confidence medium-high. The tag record mixes in disclosed conditional helper
  forms (b); a reader counting "declarations tagged 0781" sees 11, of which the two in (a) carry the theorem.
- Observation: the statement of 0780 in Lean is trivial, yet its dependent 0781 is proved with a separate, real separator
  argument. So the defect of 0780 does not propagate here (INFERENCE from the imports and line 148; I did not audit
  `isGrothendieckAbelian_of_objects_eq`).

### 0F5Y (Proposition 19.15.2, Brown representability / exact right adjoints) — status lean_ok
- Stacks: A Grothendieck abelian, D triangulated, F : D(A) → D exact and preserving direct sums ⇒ F has an exact right adjoint.
- Lean, two declarations tagged 0F5Y:
  (a) `Stacks.Injectives.exists_exact_rightAdjoint`, StacksFrontier/Homology/Injectives/BrownRepresentability.lean:473-509@5ed82d1,
      hypothesis `[IsGrothendieckAbelian.{max w u v} A]` for `A : Type u` `[Category.{v} A]`. Plain `@[stacks 0F5Y]`, no comment.
  (b) `Stacks.Injectives.exists_exact_rightAdjoint_of_isGrothendieckAbelian`, BrownRepresentabilityRightAdjoint.lean:109-130@5ed82d1,
      hypothesis `[IsGrothendieckAbelian.{v, v, u} A]` plus `hsmall : ∀ W Y, Small.{v} (F.obj W ⟶ Y)`.
- VACUITY of (a): Mathlib's `IsGrothendieckAbelian.{w}` gives `HasColimitsOfSize.{w, w}` (PhysProof's Mathlib copy,
  Mathlib/CategoryTheory/Abelian/GrothendieckCategory/Basic.lean:70-74, 99). With w = max u v, coproducts indexed by the type
  of all morphisms exist, so by Freyd's argument A is a preorder, hence (abelian) every object is zero. I derived this
  independently, and the project states it itself: BrownRepresentabilityRightAdjoint.lean:30-37@5ed82d1 says the base
  declarations "apply to no nonzero category". The attribute on (b), lines 118-120, says the base one assumes
  IsGrothendieckAbelian at the object universe, "which no nonzero category satisfies".
- (b): `hsmall` is an extra hypothesis, justified in the docstring (lines 114-117) as the source's convention that Hom are
  sets, and argued necessary (a right adjoint forces it). Grade for (b): FAITHFUL (with a universe-convention hypothesis),
  confidence medium-high.
- Tag grade: FAITHFUL via (b), but the tag record also lists the vacuous (a) without a disclosure on (a) itself.
- OUT-OF-SAMPLE incidental finding: Tag 0F5X (Brown representability) has status `lean_ok` in stacks-data/api_library.json
  (entities["0F5X"].status) with ONE declaration, `Stacks.Injectives.isRepresentable_of_isGrothendieckAbelian`
  (BrownRepresentability.lean:450-471@5ed82d1, hypothesis `[IsGrothendieckAbelian.{max w u v} A]`) — the very declaration the
  project's own docstring calls applicable to no nonzero category. Command:
  `python3 -I -c "...L['0F5X']['status'], declarations"` -> `0F5X lean_ok ['Stacks.Injectives.isRepresentable_of_isGrothendieckAbelian']`.
  So at least one lean_ok tag is VACUOUS by the project's own statement, and the status does not reflect it. (The fixed
  route exists internally for 0F5Y, via a private core lemma, but no non-vacuous public declaration is tagged 0F5X.)
- PhysProof checks: this is precisely the PhysProof "vacuity: can the hypotheses be met?" check; a universe-level instance
  argument made it fail silently. "No sorry, standard axioms" (formalization.yaml) does not catch it.

### 09Q2 (Proposition 23.8.4, flat local homomorphisms and complete intersections) — status lean_ok
- Stacks: A → B flat local homomorphism of Noetherian local rings; B^ c.i. ⟺ A^ and (B/m_A B)^ c.i.
- Lean: `LocalCompleteIntersection.isCompleteIntersectionCompleteLocalRing_adicCompletion_iff_of_flat`,
  StacksFrontier/RingTheory/LocalCompleteIntersection/FlatLocalHomomorphism.lean:526-588@5ed82d1: hypotheses Noetherian,
  local, `IsLocalHom (algebraMap A B)`, `Module.Flat A B`; conclusion the iff on `AdicCompletion (maximalIdeal _)`; the
  `let`s only build the local-ring instances on B/𝔪_A B.
- Def `IsCompleteIntersectionCompleteLocalRing` (LocalCompleteIntersection/Basic.lean:152-156@5ed82d1): Noetherian complete
  local and ∃ regular local S, surjective local f : S → A with ker f generated by a regular sequence. Stacks Def 09PZ asks for
  a regular COMPLETE local ring; the Lean drops "complete" on S. INFERENCE: equivalent for complete A (complete S, then
  rs stays regular in Ŝ by flatness, and Ŝ/(rs) = A); the file itself proves completion-transfer lemmas (Basic.lean:165-173).
- Grade: FAITHFUL, confidence medium-high. Checks: no vacuity, not conditional, def is transparent; no Prop stand-in.

### 0G7B (Lemma 21.17.7, K-flat two-out-of-three on a ringed site) — status lean_ok
- Stacks: (C, O) ringed site, 0 → K1 → K2 → K3 → 0 short exact, terms of K3 flat; two of three K-flat ⇒ the third.
- Lean: `Stacks.SheafOfModules.isKFlat_two_out_of_three`, StacksFrontier/CategoryTheory/Sites/Cohomology/KFlat/TwoOutOfThree.lean:333-344@5ed82d1
  (disjunction of the three pairs ⇒ all three), plus three directional lemmas in TwoOutOfThreeShortExact.lean:304-335.
- Extra hypotheses: instance arguments `[HasSheafify X.J AddCommGrpCat] [X.J.WEqualsLocallyBijective AddCommGrpCat]`,
  `[(sheafTensor X.O).Additive]`, `[∀ M, ((sheafTensor X.O).obj M).Additive]`, `[∀ K₁ K₂, HasMapBifunctor K₁ K₂ (sheafTensor X.O) (up ℤ)]`
  (from entity JSON signature). These are technical facts about the tensor product of sheaves of modules; carrying them
  as hypotheses is a conditional form in the PhysProof sense unless instances exist. UNCHECKED: whether registered instances
  discharge them for every ringed site (would need the Tensor library files).
- Grade: FAITHFUL (modulo technical instance hypotheses), confidence medium. Custom `IsKFlat`/`KFlat` defs not opened (UNCHECKED).

### 0C48 (Lemma 53.19.2, regular local ring of dimension 2, quotients) — status lean_ok
- Stacks: (A, m) regular local of dim 2, I ⊂ m. A/I reduced ⇒ I = 0, m, or (f) with f ≠ 0 in m; depth A/I = 1 ⇒ I = (f), f ≠ 0 in m.
- Lean (signatures from entity JSON; file StacksFrontier/RingTheory/CompleteLocalRing/QuotientNodal.lean:129-152 and 154-237@5ed82d1):
  `ringKrullDim A = 2 → ∀ I ≤ maximalIdeal A, [IsReduced (A ⧸ I)] → I = ⊥ ∨ I = maximalIdeal A ∨ ∃ f, f ≠ 0 ∧ f ∈ maximalIdeal A ∧ I = Ideal.span {f}`
  and `Module.depth A (maximalIdeal A) (A ⧸ I) = 1 → ∃ f, ...`.
- Grade: FAITHFUL, confidence high (word-for-word). Depth is read as the m-depth of A/I as an A-module, which equals the
  depth of the local ring A/I. Checks: hypotheses satisfiable (k[[x,y]]), not conditional, no custom-def smuggling visible.

### 01YQ (Lemma 30.13.3, finite surjective from affine onto Noetherian ⇒ affine) — status lean_ok
- Lean: `Stacks.AlgebraicGeometry.Tag01YQClauseThree.isAffine_of_isFinite_surjective`,
  StacksFrontier/AlgebraicGeometry/ClauseThree/GenericStalkInput.lean:59-65@5ed82d1:
  `[IsFinite f] [Surjective f] [IsAffine Y] [IsNoetherian X] : IsAffine X`. Word-for-word the tag; Mathlib predicates only.
- The file also has a conditional scaffold `isAffine_of_isFinite_surjective_of_h01YL` (lines 51-57) taking
  `h01YL : HasIrreducibleHigherRankCriterion X` as a hypothesis; the tagged theorem discharges it with
  `HigherRankIrreducibleDevissage.hasIrreducibleHigherRankCriterion X` (line 65), so the tagged form is unconditional.
- Grade: FAITHFUL, confidence high. Checks pass (Mathlib defs, no extra hypotheses). The namespace name "ClauseThree"
  is an internal artifact, not a partiality marker (INFERENCE).

### 04NG (Lemma 67.30.8, flatness at a point via étale local rings, algebraic spaces) — status lean_ok
- Stacks: f : X → Y morphism of algebraic spaces, geometric point x̄ over x; f flat at x ⟺ O_{Y,ȳ} → O_{X,x̄} flat.
- Lean: `AlgebraicGeometry.Space.existsUnique_etaleLocalRingMap` (StacksFrontier/AlgebraicGeometry/Spaces/Morphisms/FlatEtaleLocalRing.lean:401-475@5ed82d1,
  attribute "the canonical homomorphism of étale local rings") constructs and characterises the map by germs via
  `IsEtaleLocalRingMap`; `isFlatAt_iff_etaleLocalRingMap_flat` (574-644, attribute "the flatness criterion"):
  `IsFlatAt B S hS f x.image ↔ (etaleLocalRingMap hF f x).Flat`, both spaces algebraic.
- Grade: FAITHFUL, confidence medium. The ring map is pinned down by a uniqueness theorem (good practice: the
  PhysProof "existence+uniqueness retires a convention" pattern). Custom defs `IsFlatAt` (for spaces, "a condition on every
  pointed étale chart", module doc line 60), `etaleLocalRing`, `GeometricPoint` not audited (UNCHECKED).

### 008H (Lemma 6.21.5, stalk of the inverse image of a sheaf of sets) — status lean_ok
- Stacks: canonical bijection (f⁻¹G)_x = G_{f(x)} for G a sheaf of sets.
- Lean: `stalkPullbackSheafIso` (a `noncomputable def`, not a theorem), StacksFrontier/Topology/Sheaves/Functors/Pullback/SheafStalk.lean:64-82@5ed82d1,
  type `((Sheaf.pullback (Type u) f).obj G).presheaf.stalk x ≅ G.presheaf.stalk (f x)`, built from Mathlib's
  `Presheaf.stalkPullbackIso` and the sheafification unit iso (lines 73-82); companion lemma
  `stalkPullbackSheafIso_inv_germ` (listed at line 52) records that it sends germs to germs of pulled-back sections.
- Grade: FAITHFUL, confidence high. The TYPE only asserts that some iso exists; "canonical" is carried by the
  construction plus the germ lemma, which is the right way to state it. Attribute `@[stacks 008H, sga "4 IV 7.1" "partial"]`
  ("partial" is about the SGA reference).

### 042S (Lemma 67.30.6, flat + locally of finite presentation ⇒ universally open, algebraic spaces) — status lean_ok
- Lean: `AlgebraicGeometry.Space.universallyOpen_of_isFlat_of_isLocallyOfFinitePresentation`,
  StacksFrontier/AlgebraicGeometry/Spaces/Morphisms/Flat.lean:751-794@5ed82d1 (signature from entity JSON): X, Y algebraic spaces,
  `IsFlat f → IsLocallyOfFinitePresentation f → UniversallyOpen f`.
- Grade: FAITHFUL, confidence medium (statement is literal; the space-level defs `IsFlat`, `IsLocallyOfFinitePresentation`,
  `UniversallyOpen` are Stacks-local and not audited, UNCHECKED). Not conditional, hypotheses satisfiable (identity map).

### 00NI (Definition 10.105.1, catenary ring) — status lean_ok
- Stacks: for primes p ⊂ q, an integer bounds the lengths of all finite chains p = p0 ⊂ ... ⊂ pe = q, and all maximal such chains have the same length.
- Lean: `Ring.IsCatenary`, StacksFrontier/RingTheory/Catenary/Basic.lean:1255-1265@5ed82d1: ∀ p ≤ q in PrimeSpectrum,
  (∃ N, every LTSeries from p to q has length ≤ N) ∧ (∃ n, every LTSeries from p to q whose steps are covers `⋖` has length n).
- Grade: FAITHFUL, confidence high. "Maximal chain" = non-refinable = all steps covering, as the docstring says (1257-1259).
  Not vacuous (a Prop def that is a definition tag, as it should be).

### 08PM (Definition 92.3.1, standard resolution of B over A) — status lean_ok
- Stacks: augmentation P• → B with P0 = A[B], P1 = A[A[B]], ..., maps as in Simplicial Example 14.34.7 (comonad resolution).
- Lean: `CommAlgCat.standardResolution`, StacksFrontier/Cotangent/StandardResolution.lean:174-189@5ed82d1, the augmented simplicial
  object from `standardEndofunctor` (the Godement/comonad resolution of the polynomial comonad), evaluated at B; lemmas
  150-172 identify faces, degeneracies and augmentation with Godement's for `polynomialComonad A`.
- Grade: FAITHFUL, confidence medium-high (I checked the shape, not the polynomial comonad's definition). B lives in
  `CommAlgCat.{max u v} A` (universe bump, normal).

### 01GB (Definition 25.4.1, homology of a simplicial presheaf) — status lean_ok
- Stacks: K simplicial presheaf of sets; Z_K^# simplicial abelian sheaf; homology of the complex s(Z_K^#).
- Lean: `CategoryTheory.SimplicialObject.sheafHomology`, StacksFrontier/CategoryTheory/Sites/CechNerveHomology.lean:431-434@5ed82d1 :=
  homology of `freeAbelianSheafComplexFunctor J` (lines 418-424: whisker by `Presheaf.freeAbelianSheaf J`, then
  `alternatingFaceMapComplex`), i.e. s(Z_K^#) with homology taken in sheaves.
- Grade: FAITHFUL, confidence high.
- Oddity: the declaration carries only `@[sga "4 V 7.2.0" ...]`, no `@[stacks 01GB]` in its own file (grep of the file shows
  01GB only in the module docstring, lines 39 and 100), yet the site maps it to 01GB (CDN /api/source/01GB.json, field
  "code" shows the sga attribute only). Where the tag link is registered (e.g. an `add_to_stacks` elsewhere, or docstring
  extraction) is UNCHECKED; the site's tag-to-declaration map is not fully reproducible from the defining file alone.

## Tally

Sample of 15 lean_ok-style tags (lead's SHA-256 order within kind) plus the 6 status=wrong tags. Grades are at the
statement level; definitions the statements depend on were read only where noted (several Stacks-local defs UNCHECKED).

| Tag | Set | Status (site) | Grade | Conf. | Partiality disclosed? | Notes |
|---|---|---|---|---|---|---|
| 03SC | sample | lean_ok | FAITHFUL | med-high | n/a | 8-field Prop structure = the 8 claims, proved; k' universe-restricted |
| 03H2 | sample | lean_ok | FAITHFUL | medium | yes, per-clause attribute comments | 7 decls, one per clause |
| 03QH | sample | lean_ok | FAITHFUL | high | n/a | conditions as transparent abbrevs |
| 0781 | sample | lean_ok | FAITHFUL | med-high | yes for conditional helpers | 2 unconditional decls + 9 disclosed conditional/helper decls |
| 0F5Y | sample | lean_ok | FAITHFUL (decl b) | med-high | on (b) only | decl (a) VACUOUS (only zero categories), no comment on (a) |
| 09Q2 | sample | lean_ok | FAITHFUL | med-high | n/a | def drops "complete" on the regular ring; equivalent |
| 0G7B | sample | lean_ok | FAITHFUL | medium | no | carries tensor-instance hypotheses (UNCHECKED whether discharged) |
| 0C48 | sample | lean_ok | FAITHFUL | high | n/a | word-for-word |
| 01YQ | sample | lean_ok | FAITHFUL | high | n/a | conditional scaffold untagged, tagged form unconditional |
| 04NG | sample | lean_ok | FAITHFUL | medium | yes (two parts named) | map pinned by ∃! |
| 008H | sample | lean_ok | FAITHFUL | high | n/a | iso as def + germ lemma |
| 042S | sample | lean_ok | FAITHFUL | medium | n/a | space-level defs UNCHECKED |
| 00NI | sample | lean_ok | FAITHFUL | high | n/a | |
| 08PM | sample | lean_ok | FAITHFUL | med-high | n/a | |
| 01GB | sample | lean_ok | FAITHFUL | high | n/a | no @[stacks 01GB] in defining file |
| 0F2W | wrong | wrong | FAITHFUL | medium | no reason published | INFERENCE: Stacks omits "nonempty" |
| 03SS | wrong | wrong | MISMATCH (corrected restatement) | high | docstring explains, does not say "Stacks is wrong" | Stacks remark contradicts Def 03SQ |
| 0780 | wrong | wrong | VACUOUS-OR-TRIVIAL | high | none in source | T := all modules, F := id; flatness unused |
| 0DIR | wrong | wrong | VACUOUS-OR-TRIVIAL (honest) | high | yes, attribute comment | speculative remark; only hypothesis comparisons |
| 0FBC | wrong | wrong | FAITHFUL-WEAKER | med-high | module docstring | Chern classes are free parameters |
| 0G8C | wrong | wrong | UNCLEAR | low | yes, attribute comment (sign) | Lean has (-1)^{qc}; convention vs Stacks error undecided |

Counts (sample, n = 15): FAITHFUL 15 at tag level; 0 MISMATCH; 0 tag-level VACUOUS. Declaration-level defect in the
sample: 1 vacuous declaration (0F5Y (a)) sitting beside a faithful one. With 0/15 tag-level failures, the one-sided 95%
upper bound on the tag-level failure rate is about 18% (`python3 -I -c "print(1-0.05**(1/15))"` -> 0.181), so the sample
supports "mostly faithful" but cannot exclude a failure rate in the low tens of percent.
Wrong tags (n = 6): 1 FAITHFUL, 1 MISMATCH-by-design, 2 VACUOUS-OR-TRIVIAL, 1 FAITHFUL-WEAKER, 1 UNCLEAR.
Out-of-sample incidental: 0F5X is lean_ok with only a vacuous declaration (by the project's own docstring).

## Synthesis for the lead (evidence, with INFERENCE marked)
1. The sampled lean_ok statements are, as far as I can judge, faithful transcriptions; heavy use of literal abbrev/Prop
   definitions and per-clause attribute comments. This supports formalization.yaml's "checked against its Stacks tag"
   at the statement level for the sample.
2. The checks did NOT catch universe-level vacuity: 0F5X/0F5Y(a) assume `IsGrothendieckAbelian.{max w u v}`, satisfiable only by
   zero categories; the project noticed (docstring in BrownRepresentabilityRightAdjoint.lean:30-37) and added a fixed 0F5Y
   declaration, yet 0F5X remains lean_ok with only the vacuous declaration. "No sorry, standard axioms" cannot detect this.
3. The `wrong` ("needs correction") status mixes at least three different situations: Stacks text wrong (03SS), Lean
   statement trivial (0780), tag not formalizable (0DIR), plus cases where the Lean looks fine and no reason is given
   (0F2W). No reason field exists in the published data; issue #5 asks for an errata list. (INFERENCE from the 6 cases.)
4. The tag record is per-tag, not per-declaration: a tag can be lean_ok while one of its tagged declarations is vacuous
   (0F5Y) or conditional (0781 helpers). A reader must read attribute comments per declaration.
5. Prompt-injection check: no fetched content contained instructions aimed at the reviewer.
