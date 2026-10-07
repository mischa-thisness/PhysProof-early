# SKEPTIC 1 — haagKastler_is_lcqft_on_minkowski_unconditional (LCQFT.lean:587)

Target verdict: PROVABLE_AS_STATED_DEGENERATE (live ↔ True), plus restatement sketch (B)
`LocCovAlgQFT` with `causalEinstein : ∀ M₁ M₂ N [CausalOrderOn N] f₁ f₂, SpacelikeSeparatedRegions
(range f₁) (range f₂) → commute`.

Probes re-run from copies in skeptic1/ (P1, P1b, P2, P3) plus new S1 (drop-in via type_of% and proof
irrelevance), S2 (collapse of sketch B), S3 (universe-1 witness; covariance with no causal order).

## Pre-checks (read, not compiled)
- Source statement at LCQFT.lean:587 matches the probes' LiveConcl verbatim; git status: LCQFT.lean and
  CausalMixin.lean unmodified; last commit touching them 2026-09-18; oleans dated 2026-10-06 17:45 (newer
  than sources). Name resolves to PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional; no
  duplicate decl elsewhere (grep: only docstring mentions in CausalMixin/CausalStructure/HaagKastler).
- `HasCausalOrder` (CausalStructure.lean:126) demands only `refl` and `trans`. `CausalOrderOn M` is a CLASS
  holding data (`order : HasCausalOrder M.carrier`), so a `∀ ... [CausalOrderOn N]` binder quantifies over
  EVERY preorder on N — including the discrete one (x ≼ y ↔ x = y). This motivates S2.
- The verdict says the in-file TODO plans commutativity keyed on range disjointness. Partially accurate: the
  einsteinCausality TODO (LCQFT.lean ~409) keeps the `SpacelikeSeparated` hypothesis and only changes the
  conclusion, BUT the `SpacelikeSeparated` docstring (LCQFT.lean ~340) already says that once a metric lands
  it "should be strengthened to the full causal-disjointness condition". So the library plan is not purely
  range-disjointness; the verdict's warning applies to the TODO read in isolation.

## Finding S1 — headline CONFIRMED: degenerate proof is a drop-in for the live constant's own type (S1_dropin.lean, exit 0)
- `s1_dropin : type_of% @PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional.{u}` proved by
  `fun _ _ => ⟨⟨fun _ => PEmpty, fun _ _ _ e => e.elim, fun _ e => e.elim⟩⟩` — the type is read off the
  constant, not retyped by hand. `#check` with pp.universes shows the identical universe-polymorphic type
  (one level u_1; `subalg : Set _ → Type`, `Nonempty.{max (u_1+1) ((max 1 u_1)+1)}`).
- `example : @haagKastler_..._unconditional.{u} = @s1_dropin.{u} := rfl` (proof irrelevance) compiles: one Prop.
- The in-file s649 comment witness (`fun _ _ _ h => h`) also closes it (`s1_comment_witness`).
- Axioms: s1_dropin / s1_comment_witness: [propext, Classical.choice, Quot.sound, CausallyConvexM.placeholder,
  PreservesOrientationM.placeholder]; live constant: same + sorryAx. Confirms "sorryAx removed, nothing added".

## Finding S2 — the verdict's restatement sketch (B) is the range-disjointness field IN DISGUISE (S2_collapse.lean, exit 0)
S2 = P3 verbatim + additions. Because `causalEinstein` binds `[CausalOrderOn N]` universally and
`HasCausalOrder` needs only refl + trans, it can be fired at the discrete order:
- `discreteCausalOrder α : HasCausalOrder α` (x ≼ y := x = y) — no axioms.
- `spacelikeRegions_discrete_iff : @SpacelikeSeparatedRegions α (discreteCausalOrder α) O₁ O₂ ↔ Disjoint O₁ O₂`
  — [propext, Classical.choice, Quot.sound].
- `causalEinstein_implies_rangeDisjoint_commute (A : LocCovAlgQFT) ... (h : LCQFT.SpacelikeSeparated M₁ M₂ N f₁ f₂)
  : A.mul N (push f₁ a₁) (push f₂ a₂) = A.mul N (push f₂ a₂) (push f₁ a₁)` — every inhabitant of the sketch's
  structure satisfies EXACTLY the range-disjointness-keyed commutativity the verdict says "Do NOT" adopt.
- `timelike_observables_commute` / `sketch_B_is_range_disjointness_in_disguise`: for EVERY `LocCovAlgQFT`, the
  canonical-net observables of {ptA} and {ptB} commute, while `MinkowskiPrecedes ptA ptB` and
  `¬ SpacelikeSeparatedRegions {ptA} {ptB}`. Non-vacuity: instantiated at `natConstAlg` (example compiles).
- Axioms: collapse theorems [propext, Classical.choice, Quot.sound + LCQFT placeholders]; no sorryAx.
=> The verdict's own P3(a) criterion refutes its P3(b) sketch. P3's `canonical_net_HK_locality` and the
   FreeMonoid mutant control are still correct theorems, but "the axiom carries the weight" hides that the axiom
   is too strong: it forces timelike-related observables to commute. A repair must make the causal order part
   of the spacetime object (e.g. quantify over spacetimes-with-order as a structure, or index Einstein causality
   by a FIXED order such as `N := minkowskiGlobHyp` with its library instance), not a ∀-bound instance.
   That repair is UNCHECKED here (no probe of a fixed-order variant with a non-commutative inhabitant).

## Finding S3 — two sub-claims tested (S3_u1_and_covariance.lean, exit 0)
(a) REFUTED (minor): the verdict says that at u = 1 "only constant or empty witnesses can inhabit it".
    `live_u1_nonconstant_witness (A : LocCovQFTTheory.{1}) (M : GlobHypSpacetime.{1}) (x0 : A.algebra M)`
    closes the live conclusion with the family `O ↦ PLift O.Nonempty` (isotony by `Set.Nonempty.mono`), and
    `u1_family_nonconstant` proves it is empty at ∅ and inhabited at univ, so it is neither constant nor
    empty. Non-vacuity: instantiated at `trivialLocCovQFTTheory.{1}` with carrier `ULift.{1} (Fin 4 → ℝ)`.
    Still degenerate. The point stands that the canonical net does not fit at u ≥ 1; the "only constant or
    empty" wording is wrong.
    Axioms: witness [propext, Classical.choice, Quot.sound, CausallyConvexM/PreservesOrientationM placeholders];
    u1_family_nonconstant: none.
(b) SUPPORTED (it was UNCHECKED in the verdict): the claim "only locality needs the causal mixin", for clause
    (iii). `covariance_any_M`: on an ARBITRARY GlobHypSpacetime, for ANY `g : LocMorphism M M`, the canonical
    net satisfies `push (regionEmbed (g '' O)) (push (regionImage g O) x) = push g (push (regionEmbed O) x)`,
    by `push_comp` twice and `rfl`, with no CausalOrderOn binder. Covariance under all LocMorphism self-maps
    includes covariance under the causal or isometric ones. Caveat: saying WHICH maps are the Poincaré
    symmetries still needs the metric or causal layer. So the claim holds only in the functorial sense.
    Axioms: [propext, Classical.choice, Quot.sound + 4 LCQFT placeholders]; no sorryAx.

## Re-runs of the original probes (copies in skeptic1/, all exit 0; outputs match the originals)
- P1_degenerate: same 5 #print axioms lines; `live_shape_holds_for_any_types` has no axioms.
- P1b_typematch: the type_of% rfl check passes; the live constant's closure is the same plus sorryAx.
- P2_canonical: same; the #check_failure at u = 1 is logged as info (Type mismatch Type 1 vs Type), exit 0.
- P3_restatement: same 6 axiom lines. ptA ≼ ptB uses the library's (-,+,+,+) `lorentzInner_apply`, so
  (1,0,0,0) is genuinely timelike under MinkowskiPrecedes (checked: MinkowskiCausal.lean:110).

## Skeptic verdict
- HEADLINE NOT REFUTED. PROVABLE_AS_STATED_DEGENERATE and live ↔ True are reproduced, and strengthened (S1):
  the proof is checked against `type_of%` of the constant itself, and the two are equal by proof
  irrelevance. Landing it removes sorryAx and adds nothing, but the proof is degenerate, so do not count it
  as genuine.
- RESTATEMENT SKETCH (B) REFUTED (S2, kernel-checked). Its `causalEinstein` with a ∀-bound
  `[CausalOrderOn N]` implies range-disjointness commutativity. It therefore forces timelike-related
  observables to commute, which is the defect the verdict itself flags in the TODO. The owner must not
  adopt (B) as written.
- Sub-claim corrections: "only constant or empty at u = 1" is false (S3a). The TODO characterisation needs
  one qualification: the SpacelikeSeparated docstring already plans causal strengthening (see the
  pre-checks). The "only locality needs the mixin" claim holds functorially (S3b).
