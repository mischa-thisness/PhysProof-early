# s920 wall re-verify: haagKastler_is_lcqft_on_minkowski_unconditional

Live statement: PhysProof/Physics/QFT/Axioms/LCQFT.lean:587 (universe-polymorphic in one level u_1;
`LocCovQFT.algebra.{u_1} : LocCovQFT.{u_1} → GlobHypSpacetime.{u_1} → Type u_1`, while the statement's
`subalg` is pinned to `Type` = Type 0).

## Finding 1 — PROVABLE AS STATED, DEGENERATE; exact characterisation `↔ True` (P1_degenerate.lean, exit 0)

- `live_statement_degenerate_proof` : verbatim live type, closed by
  `⟨⟨fun _ => PEmpty, fun _ _ _ e => e.elim, fun _ e => e.elim⟩⟩`.
  `#print axioms`: [propext, Classical.choice, Quot.sound, CausallyConvexM.placeholder,
  PreservesOrientationM.placeholder] — NO sorryAx. (The two placeholders come from the TYPE
  `LocCovQFTTheory` itself — its push_id/push_comp field types mention LocMorphism.id/comp — not
  from the witness.)
- `live_iff_true` : `LiveConcl A M_Mink ↔ True` for every A, M_Mink (same closure).
- `live_shape_holds_for_any_types (C : Type*) (X : Type*)` : the conclusion's SHAPE, with the carrier
  replaced by an arbitrary type C and `A.algebra M_Mink` by an arbitrary type X, is inhabited —
  "does not depend on any axioms". So the statement carries no information about A's axioms
  (einsteinCausality, timeSlice), about M_Mink, or about Minkowski space at all.
- Non-vacuity of binders: instantiated at `trivialLocCovQFTTheory` (library) and
  `{carrier := Fin 4 → ℝ, dim := 4}`; also at a new `emptyLocCovQFTTheory` (algebra := fun _ => PEmpty —
  itself a valid LocCovQFTTheory: timeSlice is surjectivity onto an empty type).
- `live_statement_constant_witness` (u_1 = 0): a second gaming route, `subalg := fun _ => A.algebra M_Mink`,
  identity maps. So "refuse only the PEmpty witness" would not protect this statement.
- `LiveConcl` was checked `rfl`-equal to the verbatim live conclusion (probing the right Prop).

## Finding 2 — the HONEST canonical net also closes it; isotony needs no Minkowski / causal order (P2_canonical.lean, exit 0)

- `live_closed_by_canonical_net (A : LocCovQFTTheory.{0}) (M_Mink : GlobHypSpacetime.{0})`: the live
  statement closed by the functorial net `O ↦ A.algebra (regionOf M O)` (regionOf = subtype carrier,
  `push` along `Set.inclusion` / `Subtype.val`) for an ARBITRARY spacetime. So refusing the PEmpty
  witness is beside the point: the "honest" net and the empty net both inhabit the type equally,
  the type cannot tell them apart.
- `canonical_incl_refl / canonical_incl_trans / canonical_embed_incl`: isotony as LAW for that net on an
  arbitrary `GlobHypSpacetime` — no `CausalOrderOn` binder. The s799 companion's clauses (i) generalise off
  `minkowskiGlobHyp`; only clause (ii)/(locality) needs the causal mixin. (rfl-checked: on
  `minkowskiGlobHyp` these are literally `canonicalNet / canonicalIncl / canonicalEmbed`.)
- `live_closed_by_library_canonical_net`: the library's own s799 `canonicalNet` closes the live
  statement at `minkowskiGlobHyp`.
- Closure of all five: [propext, Classical.choice, Quot.sound, CausallyConvexM.placeholder,
  HasCauchySurfaceP.placeholder, IsGloballyHyperbolicP.placeholder, PreservesOrientationM.placeholder]
  — no sorryAx (the GlobHyp placeholders enter via the default fields of the region spacetimes).
- Hidden type constraint: `#check_failure` at universe 1 — `A.algebra (regionOf M O) : Type 1` does not fit
  the live `subalg : Set _ → Type`. The statement pins `subalg` to Type 0 while the library's
  `LocCovQFT.{u}` puts algebras in `Type u`; for u ≥ 1 ONLY constant/empty-style witnesses fit, never the
  canonical net. Any restatement should put subalg in the algebra's universe (or drop the Σ entirely and
  talk about the canonical net, as the s799 companion does).

## Finding 3 — restatement sketch kernel-checked in a probe-local structure (P3_restatement.lean, exit 0)

(a) Planned TODO fix is physically too strong. `LocCovQFTTheory.einsteinCausality`'s TODO says the real field
    is `push f₁ a₁ * push f₂ a₂ = push f₂ a₂ * push f₁ a₁` under the EXISTING `LCQFT.SpacelikeSeparated`
    (range disjointness). `timelike_pair_is_LCQFT_spacelike` + `timelike_pair_not_causally_spacelike` +
    `ptA_precedes_ptB`: the one-point regions {0} and {(1,0,0,0)} are range-disjoint (so that hypothesis
    fires) yet causally related (0 ≼ e₀). So the TODO-shaped field would force TIMELIKE-related observables
    to commute. That free-field-type theories break it (Pauli–Jordan commutator non-zero inside the light
    cone) is standard physics, NOT kernel-checked here.
(b) BFV-shaped fix: `LocCovAlgQFT` = LocCovQFTTheory.{0} + `mul` + `push_mul` + `causalEinstein`
    (hypothesis `PhysProof.SpacelikeSeparatedRegions (range f₁.map) (range f₂.map)` through `[CausalOrderOn N]`).
    `canonical_net_HK_locality`: causally spacelike-separated Minkowski regions have commuting embedded
    canonical-net observables — the docstring's clause (ii) at FULL grade — a 3-line corollary
    (Subtype.range_val + causalEinstein).
(c) Mutant control: `HK_locality_fails_without_axiom` — drop `causalEinstein` (`LocCovMulQFT`) and the
    conclusion is FALSE for `freeMonoidConst` (constant `FreeMonoid Bool`, identity push; satisfies every other
    field) on the genuinely separated nonempty pair {0}, {(0,1,0,0)}. So the restated theorem is not
    degenerate: the axiom is load-bearing.
(d) Non-vacuity: `natConstAlg` (constant ℕ, `+`) inhabits `LocCovAlgQFT` — degenerate inhabitant, enough for
    non-vacuity; a NON-commutative physical inhabitant (CCR/free-field functor) is UNCHECKED / not built.
- Closures: ptA_precedes_ptB, timelike_pair_not_causally_spacelike: [propext, Classical.choice, Quot.sound];
  the rest add only the four LCQFT placeholders. No sorryAx anywhere.

## Finding 4 — drop-in type match, universe-polymorphic (P1b_typematch.lean, exit 0)

- `live_degenerate_universe_poly.{u}` proves the verbatim live type at every universe u;
  `type_of% @haagKastler_is_lcqft_on_minkowski_unconditional.{u} = type_of% @live_degenerate_universe_poly.{u}`
  closes by `rfl`. Closure: [propext, Classical.choice, Quot.sound, CausallyConvexM.placeholder,
  PreservesOrientationM.placeholder]; the live constant's closure is the same plus sorryAx.
  => Landing it would remove sorryAx and add NOTHING else — but it proves a degenerate reading only.
- No Lean consumer of the wall exists (grep: only docstring mentions in CausalStructure/CausalMixin/HaagKastler).

## Verdict

PROVABLE_AS_STATED_DEGENERATE. Live statement ↔ True for every A, M_Mink (and its shape is inhabited for
arbitrary carrier/codomain types, axiom-free). Do NOT land the degenerate proof as a genuine closure.
The honest content is (i) isotony-as-law + (iii) covariance — already proved sorry-free in the s799
companion `haagKastler_is_lcqft_on_minkowski_causal` — and (ii) full HK locality, which needs a NEW
multiplicative layer. With that layer (probe-local `LocCovAlgQFT`), (ii) is a 3-line corollary;
the axiom is load-bearing (mutant control). The in-file TODO's range-disjointness-keyed commutativity
would be physically too strong (timelike pair fires it). Reclassify: statement_finding / needs restatement
(owner decision on the multiplication layer + causally-keyed Einstein causality).
