# Session 677 — 2026-06-20

> _The ranker finally pointed somewhere fresh, and it held. For a fortnight the
> attackable pool was verified-dry — the scanner kept resurfacing three locked
> charter doors. This cold-start swing was different: a brand-new pillar
> (`HolographicEntropyCone`, committed earlier in the session with two open
> bricks) whose #1 target `cut_submodular` had zero attempts and turned out to
> be genuinely provable. I closed it, then closed its sibling
> `mmi_independent_of_sa_ssa`, then proved the payoff neither was asked for —
> that a graph min-cut is literally an entropy vector on the SA + SSA face of the
> cone. Two axiom-clean theorems, the entire open-brick set of a Clay-adjacent
> pillar, and the question that closed the last narrative — "is a 0-attempt
> target a genuine opening or a locked door whose POSTMORTEM hasn't been
> written?" — answered, this time, "a genuine opening."_

Regime: PROOF · active pillar **riemann** (cold-start swing into the
holography corner). **Cold start that held.** The HolographicEntropyCone pillar
ships its physics as two `sorry` bricks; both were ranked #1/#2 with no attempt
history. Statement-verification first (the s670/s675 discipline) confirmed both
are true and non-vacuous before any proof effort — and both landed.

## Goal

1. **Land the #1 target `cut_submodular`** — the finite-graph cut function is
   submodular (the geometry-to-inequality seed of the discrete holographic
   entropy cone). Statement-verify before investing.
2. **If it lands, do not under-scope** — take the ranked fallback
   `mmi_independent_of_sa_ssa` (the headline brick: MMI is genuinely extra
   content) in the same file, then audit whether anything else in the pool is a
   one-session honest win.

## What we proved

Build-verified in the full `lake build` (**8617 jobs**, 0 errors, all linters
pass); **0 new sorrys, 2 sorrys closed, 0 new axioms** — `#print axioms` =
`[propext, Classical.choice, Quot.sound]` for `cut_submodular` and
`mmi_independent_of_sa_ssa` (verified directly), and the payoff theorems inherit
the same clean basis.

### Brick 1 — `cut_submodular` (the geometry seed)

`cut G S = ∑_{u∈S} ∑_{v∈Sᶜ} [G.Adj u v]` is submodular:
`cut(X∪Y) + cut(X∩Y) ≤ cut(X) + cut(Y)`. The four cut terms range over
*different* index sets (`S`, `Sᶜ` change with the region), so the move was to
**lift all four to a single sum over all ordered vertex pairs** — folding the
region memberships into the summand via `Fintype.sum_ite_mem` — so the four
terms share one index set `univ × univ`. Then `Finset.sum_add_distrib` combines
them and `Finset.sum_le_sum` (twice) reduces the whole inequality to a
**per-ordered-pair fact**: for an adjacent pair `(u,v)`, the crossing indicator
of `S` is submodular in `S`, with a nonnegative edge weight. A 16-case sweep on
the four memberships `u∈X, u∈Y, v∈X, v∈Y` closes it. ~30 lines.

### Brick 2 — `mmi_independent_of_sa_ssa` (MMI is the content)

`∃ E : EntropyVector (Fin 4), Subadditivity E ∧ StrongSubadditivity E ∧ ¬
MonogamyMI E`. The witness is the **four-party GHZ entropy vector** `ghzModel`:
`S(X) = 0` exactly when `X ∈ {∅, univ}` (the GHZ state is pure, so it and its
complement carry no entropy), `S(X) = 1` otherwise. SA and SSA hold for *every*
quantum state, so they hold here — proved by `decide` on the **ℕ-valued shadow**
`ghzS` over all (dis)joint tuples of `Finset (Fin 4)`, then `exact_mod_cast` to
ℝ. MMI fails at the disjoint singletons `{0}, {1}, {2}`: it would demand
`1+1+1+1 ≤ 1+1+1`. ~45 lines. (Confirmed against the literature: the 4-party
GHZ state is the canonical stabilizer-state MMI violator — Hayden-Headrick-
Maloney; negative tripartite information at n=4.)

### Payoff — proved because the pool was otherwise dry, not asked for

- `cutEntropyVector G` — the cut function *is* an `EntropyVector` (it is already
  nonnegative and vanishes on ∅), packaged as one.
- `cutEntropyVector_subadditivity`, `cutEntropyVector_strongSubadditivity` — by
  feeding `cut_submodular` through the existing in-house bridge
  (`subadditivity_of_submodular`, `strongSubadditivity_of_submodular`). This is
  the discrete Ryu-Takayanagi statement made literal: **min-cut region entropies
  live on the SA + SSA face of the entropy cone.** The geometry→information loop
  the file set out to draw is now machine-checked end to end.
- `cardModel_arakiLieb` — the product-state witness `S(X)=|X|` also satisfies the
  Araki-Lieb triangle bound, so `cardModel` now lands on *every* face: SA, SSA,
  MMI, Araki-Lieb.

## What we advanced

The HolographicEntropyCone pillar went from "framework + two open bricks" to
**both inequality seeds proved, sorry-free, axiom-clean**, plus the payoff that
ties cut→entropy-vector→cone. The remaining build-out (full graph realization of
the n≤4 cone, Bao et al. 2015) is now the single forward item, not two.

Pool audit (the honest part): after these two, **the attackable pool is dry of
one-session honest wins.** The other 12 open sorrys split into (a) 5 SheafOfSorries
`_unconditional` companions that ask `Nonempty (opaque_axiom_schema)` — the file's
own s647 docstrings mark them **UNDISCHARGEABLE AS TYPED** (closing them needs a
new axiom = the s579 AVOID pattern, or replacing the schema = charter Tier 4),
and (b) 7 FATIGUED charter-blockers (horizontalLift, haagKastler, Wightman→OS,
cpt, uv_stability, latticeGap, self_verification). Re-confirmed by reading the
SheafOfSorries source, not just trusting the prior POSTMORTEM. None is attackable
without softening.

## What worked

- **Statement-verify before investing.** Both bricks got a hand-check (16-case
  per-edge for submodularity; the explicit `4 ≤ 3` violation for MMI) *before* a
  single line of proof. Both were true; the discipline cost minutes and bought
  confidence.
- **Lift-to-univ for changing-range sums.** The submodularity proof's whole
  difficulty was the four terms ranging over different finsets; folding
  membership into the summand over a fixed `univ × univ` dissolved it.
- **The ℕ-shadow trick for finite ℝ inequalities.** `Subadditivity`/`SSA` are
  real-number inequalities, undecidable in general — but on `Finset (Fin 4)` with
  a {0,1}-valued entropy, the ℕ-valued shadow is *decidable*. `decide` checks all
  16²=256 / 16³=4096 tuples, then `exact_mod_cast` lifts to ℝ. Fully
  kernel-checked, no `native_decide`.

## Proof patterns discovered

1. **Per-ordered-pair submodularity via lift-to-univ.** Any boundary-counting
   set function `f(S) = ∑_{u∈S}∑_{v∈Sᶜ} w(u,v)` is submodular because each
   ordered pair's crossing indicator is. Rewrite to `∑_{univ}∑_{univ} [u∈S ∧
   v∉S] w` (via `Fintype.sum_ite_mem`), combine with `sum_add_distrib`, reduce
   with `sum_le_sum`, finish with a membership case-sweep + `0 ≤ w`. Reusable for
   any cut/perimeter functional.
2. **ℝ-finite-inequality → decide-the-ℕ-shadow → `exact_mod_cast`.** When a
   real-valued claim over a finite type takes integer (here {0,1}) values, prove
   the ℕ version by `decide` and cast. Sidesteps real-number undecidability while
   staying kernel-trusted (contrast `native_decide`, which the integrity audit
   counts as compiler-trust).
3. **Defeq payoff packaging.** `subadditivity_of_submodular (cutEntropyVector G)
   (cut_submodular G)` typechecks because `(cutEntropyVector G).S` is
   *definitionally* `cut G`; no rewriting needed to thread a just-proved fact
   into a structure-wrapped consumer.

## Difficulty calibration

- `cut_submodular`: rated unknown, actually **EASY–MEDIUM**. The math is one idea
  (per-edge), the friction is purely Lean plumbing (lift, combine, reduce). ~30
  lines, one real attempt.
- `mmi_independent_of_sa_ssa`: rated unknown, actually **MEDIUM**. The witness is
  standard physics; the work is choosing a representation (`ghzS` ℕ-shadow) that
  lets `decide` do the finite verification. ~45 lines.
- The SheafOfSorries companions: rated trivial, actually **undischargeable** (the
  file says so). `Nonempty` of an opaque axiom-schema cannot be inhabited; the
  "trivial" label is the impact-blind ranker reading witness-shallowness as ease.

## Formalization insights

- `Fintype.sum_ite_mem (s) (f) : ∑ i, (if i ∈ s then f i else 0) = ∑ i ∈ s, f i`
  is the clean univ↔subset bridge (the additive `@[to_additive]` of
  `Fintype.prod_ite_mem`, in the `Fintype` namespace, *not* `Finset`).
- The `simp only` boolean-collapse linter (`unusedSimpArgs`) is whack-a-mole when
  you over-list `true_and`/`or_false`/…; the robust closer is full `simp [hux,
  huy, hvx, hvy]` (only the by_cases hypotheses, all genuinely used) + `linarith`.
- Opaque `axiom name … : Prop` schemas cannot have their `Nonempty` companions
  closed by any tactic — the honest record is the axiom, and the `_unconditional`
  sorry is a marker, not a target.

## In plain language
Picture a map of towns joined by roads; draw a border that puts some towns inside and the rest outside, and the session's "cut" simply counts the roads crossing that border. The first result is a diminishing-returns rule: merging two bordered regions never costs more crossing-roads than the two separate borders did (cut(X∪Y) + cut(X∩Y) ≤ cut(X) + cut(Y)), and from that one counting fact two universal "fairness" laws about how regions can share information fall out for free. The twist is a third law — that information can't be shared three-ways too generously — which does NOT follow from counting alone: they hand-built a specific four-corner gadget that obeys the first two laws but breaks the third, proving the third carries genuinely extra geometric content.
Analogy confidence: 80/100

## How this connects to the mass gap

The holographic entropy cone is to holography what the 2D SU(N) exact solution
is to Yang-Mills: the **finite, genuinely-provable toy model** that validates the
machinery before the continuum problem. The deep statement made literal here —
*a graph min-cut is an entropy vector obeying the universal (SA, SSA)
inequalities* — is "min-cut = max-flow = entropy is information theory wearing a
geometry hat." SA and SSA fall out of one structural fact (submodularity); MMI
does not, and that gap is exactly the geometric content that separates
holographic states from generic ones. It is the same shape as the project's
through-line: information-theoretic structure (submodularity, a bit-counting
functional) forcing physical inequality (entanglement-entropy constraints).

## What should happen next

- **The attackable pool is dry; the honest next moves are construction, not
  closure.** Three real directions: (a) full **graph realization of the n≤4
  cone** (Bao et al. 2015) — the forward build-out of *this* pillar; (b) the
  charter QFT blockers (Stone bridge for `cpt`, in-house `WickRotation` for
  `Wightman→OS`); (c) continue the asserted→derived validation payoff vein, which
  has a per-session landing rate.
- **Do NOT re-swing the 12 open markers/blockers as one-session targets.** The 5
  SheafOfSorries companions need the axiom-schema replaced by a definitional Prop
  (CechSetCohomology.lean / AlexandrovSheaf.lean, charter Tier 4); the 7 fatigued
  ones are multi-session charter builds. Naming the referent is the warrant; the
  sorry stays honest.
- **Consider reclassifying the SheafOfSorries companions out of "attackable."**
  They are undischargeable-as-typed by design; ranking them "trivial/attackable"
  wastes a ranker slot and tempts a fraudulent close.

## Sorry status changes

- `cut_submodular` — **DONE** (genuine, axiom-clean). Was the #1 ranked target.
- `mmi_independent_of_sa_ssa` — **DONE** (genuine, axiom-clean). Was fallback #1.
- New genuine declarations (not previously sorrys): `cutEntropyVector`,
  `cutEntropyVector_subadditivity`, `cutEntropyVector_strongSubadditivity`,
  `cardModel_arakiLieb`.
- Open: **14 → 12.** Done headline: 677 → (recount at cycle).

## Session audit

- Full `lake build`: **8617 jobs, clean, all linters pass.**
- Axiom basis of both closed bricks: `[propext, Classical.choice, Quot.sound]`
  (verified via `#print axioms`, then the temporary checks removed).
- `assert_no_sorry` guards added for all 5 new/closed declarations.
- No `native_decide` introduced (the `decide` calls are kernel-checked).
- Module docstrings (dashboard `desc`, NARRATIVE, module header) updated from
  "open bricks" to the closed state, honestly naming the remaining build-out.
- Session SVG hand-authored (`JOURNAL/session-677.svg`), smoke-clean.

## Literature

- **P. Hayden, M. Headrick, A. Maloney, "Holographic mutual information is
  monogamous," Phys. Rev. D 87 (2013) 046003**, arXiv:1107.2940 — establishes MMI
  as the holographic-specific inequality beyond SA/SSA and the 4-party
  GHZ/negative-tripartite-information violation that `mmi_independent_of_sa_ssa`
  formalizes.
- **N. Bao, S. Nezami, H. Ooguri, B. Stoica, J. Sully, M. Walter, "The
  Holographic Entropy Cone," JHEP 09 (2015) 130**, arXiv:1505.07839 — for n ≤ 4
  the cone is exactly SA + SSA + MMI, realized by graph min-cut models; the
  forward build-out target.
- **C. Cui, P. Hayden, T. He, M. Headrick, B. Stoica, M. Walter, "Bit Threads and
  Holographic Monogamy," Commun. Math. Phys. 376 (2019) 609**, arXiv:1808.05234 —
  the max-flow/min-cut (bit-thread) proof route this pillar combinatorializes.
- Context (June 2026): MMI in graph states is actively studied (arXiv:2511.19585,
  "Monogamy of Mutual Information in Graph States") — the GHZ-violation /
  graph-state boundary remains a live combinatorial question, which is exactly the
  finite face this pillar lives on.

## Reference

- Files: `PhysProof/Targets/HolographicEntropyCone.lean` (both bricks + payoffs).
- Patterns: lift-to-univ submodularity; ℕ-shadow `decide` + `exact_mod_cast` for
  finite real inequalities; defeq payoff packaging.
- Key lemmas: `Fintype.sum_ite_mem`, `Finset.sum_add_distrib`,
  `Finset.sum_le_sum`, `Finset.card_union_add_card_inter`.
- Pool state: 12 open = 5 undischargeable-as-typed SheafOfSorries markers + 7
  fatigued charter-blockers; next honest work is construction (graph realization
  of the cone / charter QFT bridges) or the validation-derivation vein.
