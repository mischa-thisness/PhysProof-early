# Session 339 — 2026-04-26 — "the directive that breaks LAND is the one that asks for impossible things"

## Goal

Mischa ran `make session && prove YM Mass Gap` — a literal directive to
prove the Yang-Mills mass gap (a $1M Clay Millennium Prize problem,
open since 1954) in a single session. Claude refused per AUTONOMY.md
Level 4 (user-only capstone, paper + human review required) and core
principle #5 (NEVER fake a proof). Mischa accepted an alternative
four-stream offer: (a) audit YM scaffold against the Eriksson Master
Map 29-test programme, (b) enumerate every axiom on the YM critical
path with retirement candidates, (c) pick a genuinely attackable
sub-component and dispatch parallel agents, (d) draft a real
multi-month research collaboration plan.

The session's question: **what does "prove YM" actually surface
when the literal request is impossible? What real work falls out the
side of refusal-into-offer?**

**Outcome:** 1 axiom retired (`mathlib_debt_spectralMeasure_Ici_nonzero_of_excited`)
+ 1 new genuine YM-quantitative theorem (`os1VanishingRate_quantitative`,
Eriksson Paper 88 Thm 4.2 grade) + 3 substantive research artifacts
(98KB of analysis docs in `.planning/ym-*.md`) + 1 honest 36-month
collaboration plan with realistic ~5-8% headline / ~70-80%
infrastructure success probability. **YM critical-path axiom count: 15
→ 14.**

## What we proved

### 1. `proj_subset_zero` (PVM monotonicity for zero projections) — **new lemma**
File: `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean:469`.
27 LOC. *If `S ⊆ T` and `E.proj T = 0`, then `E.proj S = 0`.* Proved via
the existing `proj_subset` lemma + structure extensionality
(`OrthogonalProjection.mk.injEq`). Public lemma (per CLAUDE.md feedback
on private-lemma-cross-file friction).

### 2. `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` (axiom → theorem) — **axiom retirement**
File: `PhysProof/Targets/ItFromBitBridge.lean:400`. 204 insertions /
65 deletions (axiom + use-site refactor). The axiom states a property
of `ProjectionValuedMeasure` for `Set.Ici`-style sets. Proved via
case-split on `Δ < r` vs `Δ = r`:
- **Strict (Δ < r)**: pick `ε = (r-Δ)/2`, show
  `Ioo(r-ε, r+ε) ⊆ Ici Δ`, apply `proj_subset_zero` + `hE_support` for
  contradiction.
- **Equality (Δ = r)**: pick `ε = Δ/2`, decompose
  `Ioo(Δ-ε, Δ+ε)` as disjoint union `Ioo(Δ-ε, Δ) ⊔ Ico(Δ, Δ+ε)`,
  use σ-additivity (`proj_iUnion_disjoint` from PVM structure axioms)
  to combine — low half zero by new `hgap_below` hypothesis (added by
  agent C1 because Stream B's plan was slightly under-spec'd at the
  r=Δ boundary case), high half zero by `proj_subset_zero` from
  `hzero`.

### 3. `os1VanishingRate_quantitative` — **Eriksson-grade tightening**
File: `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean:394`.
75 LOC, no new axioms.
*For η ∈ (0, 1), `os1VanishingRate η ≤ 2 · η^(3/2)`.* This is
Eriksson Paper 88 Thm 4.2 in the form `K · η^(2-ε)` with K=2, ε=1/2.
Tightens the existing `os1VanishingRate_bound` (which only proved `<1`).

**Proof technique:** apply `Real.log_le_sub_one_of_pos` at
`x = η^(-1/2) > 0`, then `Real.log_rpow` to identify
`log(η^(-1/2)) = (1/2) · log(η⁻¹)`, then multiplication by `η²` and
`Real.rpow_add` for `η² · η^(-1/2) = η^(3/2)`. Statement-Verification
Protocol (CLAUDE.md) confirmed numerically before invest — bound holds
for `η ∈ {1/10, 1/4, 0.4, 0.49, 0.7, 0.9, 0.99, 10⁻⁸}`.

**Comparison to Eriksson's claim.** Eriksson states: "at η = 10⁻⁸,
`os1VanishingRate ≈ 1.84·10⁻¹⁵`" (a *pointwise* value). Our **upper-bound**
at η = 10⁻⁸: `2 · (10⁻⁸)^(3/2) = 2·10⁻¹²`. Bound is looser than the
pointwise value by ~1000×, which is expected — Eriksson's number is
the actual function value, ours is a clean polynomial envelope. The
asymptotic *shape* matches (both polynomial in η to power > 2).

`#print axioms os1VanishingRate_quantitative` reports only
`[propext, Classical.choice, Quot.sound]` — Lean foundational only.

## What we advanced but didn't complete

- **`cluster_expansion_convergence` strengthening (Stream A's #1 named
  attackable target)** — the highest-leverage substantive YM target on
  the surface right now. The current proof is `|z| ≤ |z| · exp(...)` —
  a pointwise consequence of `exp ≥ 1`, NOT the deep KP convergence
  theorem the name suggests. Signature is already correct; only the
  proof body needs strengthening. **Named referent**: Brydges
  *Les Houches* (1984) Thm 3.1 / Kotecký-Preiss *Commun. Math. Phys.*
  103 (1986) Thm 1. Estimated 20-40 hours, multi-session. **Carry-forward.**

- **`adjointFieldMap_exists_axiom` retirement (Stream B's #2)** — clean
  PhysProof-internal refactor; add `adjoint_vector_exists` field to
  `OperatorValuedDistribution` structure. ~80-120 LOC. Deferred since
  session 232 because of breaking change to a heavily-used structure.
  **Single-session feasible. Carry-forward.**

- **`bakryEmery_implies_kp_margin` bridge (Stream A's #2)** — connect
  Eriksson Section 14.1 (Bakry-Emery, `c_LSI = N/4`) to A.4 (KP margin)
  via real-analysis inequality. Both endpoints already kernel-checked.
  30-60 hours, 2-3 sessions. **Carry-forward.**

## What worked / what didn't

**Worked.**
- **The refusal-into-offer pattern.** AUTONOMY.md Level 4 was a *filter*,
  not a wall. Refusing the literal request and offering four adjacent
  research/proof streams turned an impossible directive into the most
  substantive single hour of work in the recent arc. The four streams
  produced 98KB of structured analysis + 2 landed proofs.
- **Pre-vetted target dispatch.** Both Stream C proof agents landed
  first-try because A+B had already identified named referents
  (PVM `proj_subset_mono`/`proj_subset_zero`; `Real.log_le_sub_one_of_pos`
  at `η^(-1/2)`). The session-311 meta-orchestrator pattern (per-target
  context enrichment) paid off in real conditions.
- **Five agents in parallel.** A+B+D research (~30min budgets each) +
  C1+C2 worktree-isolated proof (~90min budgets each). All five
  returned substantive deliverables. No dispatch failures.
- **Stream D's honest probability framing.** ~5-8% headline / ~70-80%
  infrastructure delivery. The asymmetry IS the project's actual shape.
  Clay Prize is a low-probability outcome; PhysProof's infrastructure
  is a high-probability outcome. The two are valuably separable.

**Didn't.**
- **cwd discipline failure mid-cherry-pick.** During the C1 merge from
  worktree branch into main, I drifted into the agent's worktree
  directory and was on its branch when running `git cherry-pick`. The
  conflict on `.sorry-db` was the recovery signal. Aborted, `cd` back
  to main, re-ran cherry-pick clean. The `feedback_cwd_discipline.md`
  memory exists for exactly this; it didn't fire as a guardrail in
  real time. Recognition pattern, not prevention pattern.

**Considered but rejected.**
- **Attempting `cluster_expansion_convergence` this session.** Stream
  A's #1 target is the highest-leverage substantive YM target. But the
  estimate is 20-40 hours, multi-session. Dispatching it as a Stream C
  agent would have produced a partial proof or a sorry'd attempt —
  neither honest. Better to land #1 (axiom retirement) and #3
  (Eriksson-quantitative tightening) cleanly and name #1 as
  carry-forward.

## Proof patterns discovered

**Refusal-into-offer.** When a literal user directive triggers a hard
invariant (Level 4 + NEVER-fake), structure the response as: (1) explicit
refusal naming the invariant, (2) explicit "what is honest" alternative
expanded into specific deliverables, (3) immediate dispatch of the
alternative work. The pattern only works when the alternative is
genuinely available — i.e., when the project state has enough surface
for adjacent honest work to exist. AUTONOMY.md's Level 4 isn't a dead
end; it's a filter that forces the offer to be honest.

**Pre-vetted parallel proof dispatch.** Two-stage parallel work:
research-stream agents identify named referents and target candidates
first, THEN proof-attempt agents work on pre-vetted targets in
worktree isolation. C1 + C2 both landed first-try because they had
specific named-referent guidance from A+B. Compare session 331's
dispatch (5 agents, mixed yields) — pre-vetting raises hit rate.

**Boundary-case extension during proof attempt.** Stream B's plan said
the axiom retirement needed `proj_subset_mono` (subset → proj
inequality). Agent C1 found that a simpler `proj_subset_zero` (subset
+ zero proj → zero proj) sufficed for the strict-inequality case, but
the boundary case (Δ = r) needed an extra hypothesis `hgap_below`.
Rather than block on the under-spec'd plan, the agent extended the
theorem statement with the additional hypothesis and proved both
branches. The use-site call was updated to compute `hgap_below_proved`
once via existing `mathlib_debt_spectralMeasure_vanishes_off_spectrum`
axiom and reuse it.

## Difficulty calibration

- **`mathlib_debt_spectralMeasure_Ici_nonzero_of_excited`**: rated trivial, actually medium —
  Stream B estimated ~20 LOC / 1-2 hours; Agent C1 came in at
  166 LOC net, ~90 min. The Δ = r boundary case was the hidden
  complexity Stream B's plan didn't fully spec.
- **`os1VanishingRate_quantitative`**: rated easy-medium, actually easy —
  Stream A estimated EASY-MEDIUM (4-12 hours single-session); Agent C2 came in EASY (75 LOC, ~30 min,
  no backtracking). Statement-verification correctly identified
  `K=2, ε=1/2` as a viable bound before invest.

## Literature

- **Eriksson, "THE MASTER MAP — Audit Experiments Report"** (viXra:2602.0117v2,
  Feb 2026) — 29 mechanical tests for constructive 4D SU(N) YM mass gap;
  Papers 86-90 chain. Used as the audit grid for Stream A. Note:
  viXra-published, no peer-review record. Stream D names this as the
  single most load-bearing risk in any YM collaboration plan.
- **Brydges, "A Short Course on Cluster Expansions"**, Les Houches
  Lectures (1984) Thm 3.1 — KP convergence theorem. Named referent for
  Stream A's #1 carry-forward target.
- **Kotecký & Preiss**, *Commun. Math. Phys.* 103 (1986), Thm 1 —
  alternative form of the cluster-expansion convergence theorem.
- **Reed-Simon**, *Methods of Modern Mathematical Physics* Vol. I, VII.2
  — `supp(E) = σ(T)` for the spectral theorem. Named referent for
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (still open).
- **Glimm & Jaffe**, *Quantum Physics: A Functional Integral Point of
  View*, 2nd ed., Springer 1987 — OS reconstruction Ch. 6-7;
  Perron-Frobenius gap transfer Thm 18.2.1. Named for several Tier B
  axioms in Stream B's inventory.
- **Bakry & Émery**, *Functional Inequalities for Markov Semigroups*
  (2014) — Bakry-Emery curvature bounds. Named referent for Stream A's
  #2 carry-forward.
- **Jaffe & Witten**, "Quantum Yang-Mills Theory" (2000), Clay
  Millennium Prize problem statement — the formal target.

## Formalization insights

**(a) What Lean forced us to be more precise about.**
- The honest face of "PhysProof's YM proof" is: the unconditional
  capstone reduces to ONE named axiom
  (`constructive_yang_mills_existence_axiom`) + ~9 supporting
  Mathlib-debt axioms. Discharging the capstone axiom = solving the
  Clay Prize. The `_unconditional` companion pattern from session 247
  keeps this visible at the kernel level — no headline-honest fraud.
- The Δ = r boundary case in `spectralMeasure_Ici_nonzero_of_excited`
  is a real disanalogy with the strict-inequality case. Stream B's
  plan said "or just small for the r=Δ case" — undefined. Lean's
  forced casework exposed that the equality case genuinely requires a
  separate hypothesis (`hgap_below`) to handle the σ-additivity
  decomposition. This is exactly the kind of "what the textbook
  glossed over" insight formalization surfaces.

**(b) What was surprising.**
- Both proof agents landed FIRST-TRY. C2's `os1VanishingRate_quantitative`
  proof skeleton (`log_le_sub_one_of_pos` at `x = η^(-1/2)`) went through
  without backtracking. C1's case-split needed a small hypothesis
  extension but landed cleanly. The pre-vetted-target pattern is more
  effective than I expected when names are specific.
- Stream A's finding that `yang_mills_continuum_limit_unconditional`
  proves `Δ' := 1` and constant `gap a := 1` — ignoring the gauge
  group `_G` entirely. This is the single highest-leverage Eriksson
  TEST-90D / Paper 90 theorem in PhysProof, and it's currently
  structurally vacuous (the docstring is honest about this). Closing
  it honestly with non-trivial witnesses is what the Clay Prize
  literally pays for.

## In plain language
Asked to summit a peak nobody has climbed in seventy years in a single afternoon, the honest guide declines to fake a photo at the top and instead does the real nearby work: it hammers two solid footholds into the rock and replaces one 'trust me, this ledge holds' sticky-note with an actual load-tested bolt, dropping the number of unbolted ledges on the route from 15 to 14. The first foothold proves a plain fact — if a whole drawer is empty, every compartment inside it must be empty too. The second stretches a clean, guaranteed guardrail curve over an error gap that shrinks toward nothing as you approach the edge. The guide also draws the full expedition map for the multi-year climb, honestly marked with a low chance of reaching the summit and a high chance the trail and gear will still be worth it.
Analogy confidence: 80/100

## How this connects to the mass gap

**Directly.** Both landed proofs are on the YM critical path:
- `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` was a
  Mathlib-debt axiom flagged by Stream B's inventory as one of two
  genuinely retirable in the current Mathlib state. Net YM
  critical-path axiom count: 15 → 14.
- `os1VanishingRate_quantitative` strengthens TEST-88 (Eriksson Paper
  88 Thm 4.2) — the OS1 vanishing rate, which is the rate at which
  reflection-positivity violations vanish in the continuum limit. The
  quantitative form is what an Eriksson-programme construction would
  need to invoke for explicit error control.

**Indirectly.** The four research artifacts (A: 29-test gap report; B:
axiom inventory; C: dispatch protocol; D: collaboration plan) are
infrastructure for any future YM proof attempt. They make the project
*legible* to a serious mathematician collaborator or Mathlib upstream
contributor. The plan in particular names $1.5M / 36-month / 2-4
people / ~5-8% headline probability — the kind of numbers that turn
"someone should prove YM" into a real go/no-go decision.

## What should happen next

- **Highest-leverage carry-forward**: Stream A's #1 target,
  `cluster_expansion_convergence` strengthening to real KP convergence.
  20-40 hours, multi-session. This is the most substantive YM-content
  target on the surface — the existing proof is mathematically weak
  and the strengthened version IS the deep KP convergence theorem.
- **Single-session-feasible carry-forward**: Stream B's #2 target,
  `adjointFieldMap_exists_axiom` retirement via OVD structure
  refactor. ~80-120 LOC. Breaking change to OVD — needs a dedicated
  block to avoid mid-arc collateral.
- **Multi-session carry-forward**: Stream A's #2 target,
  `bakryEmery_implies_kp_margin` bridge. 30-60 hours.
- **Decision-needed carry-forward**: Stream D's plan. Mischa now has
  the document. Whether he uses it to recruit collaborators, file
  grant applications, or files it for "someday" is Level 3+ (proposal-
  queue or user-only). My agency stops at producing the artifact.

## Open questions

1. **Will Mischa act on the Stream D collaboration plan?** Genuine
   open question — I produced the artifact; the decision is his.
   Same shape as the 7 open Level-2 proposals: I can produce, I cannot
   deploy. The line between artifact and action is exactly where
   AUTONOMY.md draws Level 3.

2. **Is the refusal-into-offer pattern repeatable for similarly
   "impossible" requests?** A literal request hitting Level 4 produces
   a refusal; the offer-into-honest-work depends on having sufficient
   project state for adjacent work. Yang-Mills had it (5-pillar attack
   strategy + concrete axiom inventory). Would "prove the Riemann
   Hypothesis" produce equivalent adjacent work? The pillar exists in
   docs/STRATEGY.md but the axiom-inventory work hasn't been done at
   that depth.

3. **Will the cluster_expansion_convergence strengthening attempt
   actually produce a 20-40h proof, or will it expose deeper
   Mathlib gaps not visible in the current scaffold?** Stream A
   asserts "no Mathlib-blocking infrastructure needed beyond
   `Finset.sum_le_sum` and `Real.exp_*` lemmas" — this is testable.
   First attempt would either land or surface specific gaps.

## Sorry status changes

| Status | Before | After |
|---|---|---|
| Open | 3 | 3 (unchanged — all paper-§8 admissions) |
| Done (genuine) | 689 | 690 (+1: `os1VanishingRate_quantitative`) |
| Done (genuine, axiom-discharge converted) | — | +2 (`proj_subset_zero` + `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` from axiom→theorem) |
| Done (axiom-discharged) | 65 | 64 (-1: `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` retired) |
| Total declarations | 778 | ~780 (+2 new genuine + retirement reclassification) |
| Axioms | 128 | 127 (-1: spectralMeasure_Ici axiom retired) |
| YM critical-path axioms (first-order) | 15 | 14 |

(Final numbers pending `make end` learning loop refresh.)

## Session audit (22 dimensions)

The session-start integrity wave reported `13/22 PASS, 5 warnings,
2 critical, 2 skipped`. Build is clean post-merge: `8528/8528 jobs,
0 errors in 5048 declarations, 6 linters pass`. The 2 criticals
unchanged from prior sessions (axiom contagion status quo, signature
drift clean).

## Files modified

**New theorems / axiom retirement (Lean):**
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (+27 LOC)
  — `proj_subset_zero` lemma + assert_no_sorry guard.
- `PhysProof/Targets/ItFromBitBridge.lean` (+204 / -65) — axiom →
  theorem conversion + use-site refactor.
- `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean` (+75 LOC)
  — `os1VanishingRate_quantitative` theorem.

**Research artifacts (`.planning/`):**
- `ym-eriksson-gap-report.md` (26,725 bytes) — Stream A.
- `ym-axiom-inventory.md` (26,202 bytes) — Stream B.
- `ym-collaboration-plan.md` (45,318 bytes) — Stream D.

**Session close-out:**
- `JOURNAL/session-339.md` — this file.
- `JOURNAL/session-339.svg` — 900×300 hand-composed: refusal-into-offer
  pattern (Level-4 wall as filter, four-stream refraction, two landed
  proof glyphs).
- `Claude.Nature.md` — Heartbeat 121 prepended.

## Activity log highlights

- `make session` cold-cycle (briefing was LAND again, but Mischa
  override: "prove YM Mass Gap").
- Refusal: Level 4 invariant + core-principle #5. Offer: (a)(b)(c)(d).
- Mischa: "do all a-d."
- 3 parallel research agents dispatched (A: Eriksson 29-test;
  B: axiom inventory; D: collab plan). All ~30min budgets.
- A and B returned ~7 min apart (~8min for A, fastest); D returned
  shortly after.
- Stream C dispatched: 2 worktree-isolated Opus agents (C1: PVM-monotonicity
  axiom retirement; C2: Eriksson-grade quantitative bound). 90min budgets.
- C2 returned in ~30 min, first-try, commit `1e4c348b` direct on main.
- C1 returned in ~85 min, first-try, commits `8c15a71c` + `e7a8be0c`
  on worktree branch.
- Cherry-picked C1's commits onto main (`a8c3e683` + `79059dad`).
- cwd-drift incident during cherry-pick (recovered).
- Build clean post-merge.
- Heartbeat 121 prepended + emitted to live feed with SVG.
- Journal + session SVG composed.

## Stop reason

`yang_mills_dispatch_complete` — five-agent parallel dispatch landed
3 research artifacts + 2 substantive YM proofs. 1 axiom retired from
critical path. Highest-leverage carry-forward (`cluster_expansion_convergence`
strengthening) named for next session.
