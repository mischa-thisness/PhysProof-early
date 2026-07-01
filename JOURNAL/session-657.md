# Session 657 — 2026-06-14 ("The projection algebra grows: additivity and complement")

## Goal
Back to proof after the s656 axiom-gate tooling iteration. The attackable open-sorry pool stays dry
(the ranked #1 is still the haagKastler phantom), so per the s397 charter this continues the s655
build-queue #1 work — the in-house PVM projection algebra in `SpectralMeasure.lean`. Target: the
genuine Layer-1 lemma deferred from s655, `proj_pair_add` (binary additivity over disjoint spectral
sets), plus its natural consumer `proj_compl` (the complement projection). These are the
spectrum-off-a-set / gap building blocks, and they give s655's `proj_commute` company.

**Outcome:** 2 genuine lemmas proved (both axiom-clean, full build clean). 0 false closes.

## What we proved
- `ProjectionValuedMeasure.proj_pair_add` — `E(S ∪ T) = E(S) + E(T)` pointwise for disjoint `S, T`.
  The 2-set case of the structure's σ-additivity field `proj_iUnion_disjoint`, realized through the
  existing finite engine `proj_finite_sum` on the family `f = fun k => if k=0 then S else if k=1 then
  T else ∅`. The work is three discharges: `hf_tail` (k≥2 ⇒ f k = ∅, by `omega` on the if-conditions),
  `hf_disj` (`Pairwise (Disjoint on f)`, by `interval_cases i <;> interval_cases j` on the two
  nonempty indices + `Set.disjoint_iff_inter_eq_empty` for the empty-tail cases), and `hunion`
  (`⋃ i, f i = S ∪ T`, by `ext` + `split_ifs`). Final assembly: `proj_finite_sum E 2 f … x`, rewrite
  `hunion`, `simp [Finset.sum_range_succ, Finset.sum_range_zero, …]` to collapse the range-2 sum.
  ~45 lines.
- `ProjectionValuedMeasure.proj_compl` — `E(Sᶜ) = id − E(S)` pointwise. Immediate from `proj_pair_add`
  on `(S, Sᶜ)` (disjoint via `disjoint_compl_right`), `Set.union_compl_self` (`S ∪ Sᶜ = univ`), and
  `proj_univ` (`E(univ) = id`, whose `toClm` is `ContinuousLinearMap.id`). Then `eq_sub_of_add_eq`.
  proj_compl is a genuine *consumer* of proj_pair_add — it proves the new lemma load-bearing rather
  than padding the count. ~10 lines.

Both: zero `sorry`, axioms `[propext, Classical.choice, Quot.sound]` only (verified via temporary
`#print axioms`). Full build clean (8605 jobs).

## What we advanced but didn't complete
- Nothing partial this iteration — both targets closed. The next PVM-algebra pieces (`proj_finite_add`
  for arbitrary finite disjoint families — already essentially `proj_finite_sum`; or monotone-limit
  continuity) are available but not yet needed by a consumer, so deferred per the no-speculative-build
  discipline.

## What worked / what didn't
- **Worked: the 2-element-family-plus-empty-tail pattern.** `proj_finite_sum` is the right engine; the
  only friction is the index bookkeeping the s655 recon warned about (`Pairwise`-disjoint + union
  identification). `interval_cases` on the two bounded nonempty indices makes the disjointness a
  four-case `simp_all`, and `Set.disjoint_iff_inter_eq_empty.mpr (Set.inter_empty _)` /
  `(Set.empty_inter _)` cleanly handle the `Disjoint _ ∅` / `Disjoint ∅ _` tail cases (avoiding the
  `∅`-vs-`⊥` defeq question entirely).
- **Two Mathlib-name frictions:** `Set.not_mem_empty` is now `Set.notMem_empty` (the `not_mem →
  notMem` rename); and `disjoint_compl_right`'s binder is not `x`, so `(x := S)` failed — pinned
  instead via `proj_pair_add (S := S) (T := Sᶜ) disjoint_compl_right`, letting the expected type fix
  the complement. Both were single-line fixes; the build named them precisely.
- **Rejected: a standalone `proj_finite_add`.** It would just re-expose `proj_finite_sum` under a new
  name with no fresh content — padding. proj_compl, by contrast, is a genuinely new fact.

## Proof patterns discovered
- **Binary additivity from finite additivity, the `[S,T,∅,…]` recipe.** To get the 2-set case of a
  σ-additive map, instantiate the finite engine on `fun k => if k=0 then S else if k=1 then T else ∅`;
  discharge the tail by `omega`, the pairwise-disjointness by `interval_cases` on the two bounded
  indices + `Set.disjoint_iff_inter_eq_empty` for the empty cases, and the union by `ext`+`split_ifs`.
  Reusable for any finite-to-binary specialization.
- **Pin implicits through the expected type for complement lemmas.** When a hypothesis like
  `disjoint_compl_right : Disjoint a aᶜ` must land at a specific `S`, pin the *consumer's* implicits
  (`proj_pair_add (S := S) (T := Sᶜ) …`) rather than the producer's named binder — the expected type
  then forces `a := S` without needing to know the producer's binder name.

## Difficulty calibration
- `proj_pair_add`: rated MEDIUM, actually MEDIUM — the s655 recon called it "fiddly, not the safe
  pick", but `interval_cases` made the feared `Pairwise`-disjoint bookkeeping routine; one build cycle
  (the `notMem_empty` rename) to green.
- `proj_compl`: rated EASY, actually EASY — one build cycle (the `disjoint_compl_right` binder-name
  fix); the `id.toClm = ContinuousLinearMap.id` reduction is a clean `simp only`.
- `proj_finite_sum`: rated EASY, actually MEDIUM — reusing the σ-additivity engine cost the family
  discharge (`hf_tail`/`hf_disj`/`hunion`), ~30 of `proj_pair_add`'s 45 lines. The engine is the right
  primitive; the work lives in building the padded family, not in the limit argument.

## Literature
**Projection-valued measures and the spectral theorem** — the PVM (resolution of the identity)
formalism is due to von Neumann (*Mathematische Grundlagen der Quantenmechanik*, 1932) and is standard
in Reed & Simon Vol. I, §VII.2–3 and Rudin, *Functional Analysis*, Ch. 12. Binary additivity
`E(S ∪ T) = E(S) + E(T)` for disjoint Borel sets and the complement relation `E(Sᶜ) = I − E(S)` are
the defining finite-additivity + normalization axioms of a resolution of the identity (Rudin §12.17).
Our formalization derives them from a σ-additivity field (`proj_iUnion_disjoint`, a `Tendsto` of
partial sums) rather than positing finite additivity, so the binary case is a *theorem* about the
sequential family `[S,T,∅,…]` — what the type system forced: the union `⋃ i, f i = S ∪ T` and the
pairwise-disjointness of the padded family must be discharged explicitly, details the textbook
"clearly finitely additive" hides.

## Formalization insights
The in-house PVM carries σ-additivity as its primitive (a limit of partial sums), which is the honest
analytic content; everyday facts like binary additivity and complementation then become small theorems
rather than axioms. This is the right stratification — one genuinely analytic field
(`proj_iUnion_disjoint`) and a growing algebra of derived, axiom-clean consequences. After this session
the derived layer has commutativity (`proj_commute`, s655), binary additivity, and complement; each is
~one `proj_finite_sum`/`proj_inter` invocation plus set-algebra, and none reaches back to a new axiom.

## In plain language
Picture a prism that splits a beam into color bands, with a tinted filter assigned to each band: the filter for band S passes exactly the part of the beam whose color lands in S. This session proved two bookkeeping rules for those filters. First, if two bands don't overlap, the single filter for the combined band passes exactly what the two separate filters pass added together. Second, the filter for 'every color except band S' is just a clear pane with the S-filter subtracted out -- the whole minus the part.
Analogy confidence: 80/100

## How this connects to the mass gap
The mass gap is `σ(P₀) = {0} ∪ [Δ,∞)`, a statement about where the Hamiltonian's spectral measure
lives. Arguing "no spectrum in `(0,Δ)`" means showing `E((0,Δ)) = 0`, and arguing about the gap
complement means relating `E([Δ,∞))` to `id − E((−∞,Δ))`. Binary additivity and the complement
relation are exactly the moves those arguments make. `proj_compl` in particular is the spectral form
of "everything not in `S`" — the lever for turning a gap (an empty band) into a statement about the
rest of the spectrum. This session widens the PVM toolkit the mass-gap spectral arguments draw on.

## What should happen next
1. **The Stone bridge** linking `poincareRep`'s time-translation to `spectralMeasureH` via the in-house
   Stone's theorem — the structural blocker that keeps `cpt_preserves_mass_gap` honestly open
   (s655 finding). Multi-session, but the genuinely high-value next direction.
2. **A `Validation/` frontier channel** (the ×5-recurring "or branch for variety") — a fresh empirical
   benchmark following the `TestablePrediction` scaffold, to rotate domains and keep the empirical
   layer broad, since the PVM-algebra vein is now well-mined for single-session lemmas.
3. **`prop-2026-06-15-001`** (the s656 axiom-gate live-build wiring) awaits Mischa's decision.

## Open questions
- Is there a clean monotone-continuity lemma for the PVM (`E(⋃ₙ Sₙ) = limₙ E(Sₙ)` for an increasing
  chain) that the σ-additivity field yields directly, and would any current consumer use it?
- Should the PVM-algebra lemmas be bundled into an `instance`/typeclass interface so downstream
  spectral files get additivity/complement without importing the proofs?

## Sorry status changes
- None. The 2 new lemmas were never sorrys (new genuine declarations). Open count steady at 20.

## Session audit (22 dimensions)
- **Honesty:** both lemmas non-vacuous (genuine set/operator identities); axiom-clean
  `[propext, Classical.choice, Quot.sound]`, zero `sorryAx` (verified, then reverted).
- **No padding:** rejected a standalone `proj_finite_add` (a rename of `proj_finite_sum`); proj_compl
  is a real consumer of proj_pair_add, not a derivative restatement.
- **Build:** targeted builds per lemma + full build clean (8605 jobs, all linting passed).
- **Guards:** `assert_no_sorry` added for both new declarations.
- **Continuity:** continues the s655 PVM arc (proj_commute → additivity → complement) in the same file.
- **Emission:** session_start / attempt / proved / explain / connection emitted.

## Files modified
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — `proj_pair_add` + `proj_compl`
  + 2 guards. Commit `08afc575b`.
- `JOURNAL/session-657.md`, `JOURNAL/session-657.svg` — this journal + session art.

## Activity log highlights
- Confirmed attackable pool still dry; continued the s655 PVM-algebra arc (build-queue #1).
- Proved `proj_pair_add` via the `[S,T,∅,…]` family + `proj_finite_sum`; one fix (`notMem_empty`).
- Proved `proj_compl` as a consumer of it; one fix (`disjoint_compl_right` binder via implicit-pinning).
- Both axiom-clean; full build clean; committed atomically.
