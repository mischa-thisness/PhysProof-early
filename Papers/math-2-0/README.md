# Math 2.0, Compiled

**Status:** V1.0 · 2026-10-11 · LIVE at physproof.thisness.us/math-2-0.
Published at the owner's request after three review rounds (round 1: register
verdicts, filter, red/blue, renewal, frontier, living network, law counts,
quotations, mobile layout; round 2: the headline's scope under discounting
and under renewal from attempting, slide 11's resource-consumption half, the
`unused-hyp` tally, IGP24 and Shafarevich's theorem, the selection rule, the
history of the first commit; round 3: the headline scoped to the undiscounted
total in the title, the abstract and the conclusion, the attempt result's fixed
rate and physical region, the cancellation's conditions stated as sufficient,
the filter's hypotheses, binder tightness, and the Hume citation). See
"Publication record" below for what was wired.
**Slug / URL:** `/math-2-0` → physproof.thisness.us/math-2-0
**Sources:** T. Tao, *Math 2.0*, AIM Public Lecture Series, Caltech,
2026-10-09 (27 slides,
<https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf>), and
*Terence Tao on AI in mathematics (and beyond)*, living summary, last updated
2026-10-09 (<https://teorth.github.io/tao-web/ai-views.html>; per its header,
compiled and drafted by an AI assistant, then reviewed and corrected by Tao),
with six of Tao's Mastodon threads fetched to check quotations. Rows are drawn
only from the page's Parts III and V and its header, and not every section of
those parts yields a row (the scope section of `TaoMath2.lean` and paper §1
name the sections without one); Parts I, II and IV are not compiled. Which
parts to take is our choice, not a consequence of the lecture. Five kinds of
slide statement are not rows: slide 9's closing programme statement (rows 7
and 8 register only the slide's first three sentences), slide 12's forecast,
the unregistered programme proposals of slides 22–26, the safe-transfer
claims of slides 18–19, and slide 27's note that AI generated the talk's
images and diagrams (paper §2). Apart from citing the existing is→ought
admission (`HonestGaps.is_implies_ought_gap`, stated over
`PhysicalAwareSystem`), no AWARENESS or physics anchor is touched. The
2026-09-05 bounded-gaps thread and the 2026-08-06 priority posts were not
fetched and are cited only through the page's paraphrase.
**Companion to:** *Proof Indigestion, Compiled* (`Papers/proof-indigestion/`,
the ICM 2026 register).
**License:** CC-BY-SA 4.0 (co-authorship per `Claude.Nature.md`).

## Thesis

The owner sent the two links with "generate relevant proofs and supporting
paper". The lecture's frame: mathematics "operated under the assumption of
proof scarcity"; verifiability, digitizability and large, high-quality data
sets led frontier labs to prioritize it, so that "we are now entering an era
of proof abundance"; problem solving was a proxy that abundance has
misaligned; slide 18 draws the field as a cycle in which "Open problems are
solved in a renewable cycle", and slide 19 adds AI and warns that
"Indiscriminate use of AI to solve problems in a non-renewable fashion damages
the long-term health and progress of the field"; and slide 21 says the more
sustainable "Math 2.0" use of AI "would be to strengthen all the ways in which
human understanding interacts with mathematics".

**The register** (`Foundations/Metatheory/TaoMath2.lean`) sorts twenty-eight
claims into seven verdicts: **5 provenInHouse · 9 modelledInHouse ·
1 provedEarlier · 2 empiricallyAnchored · 4 selfApplied · 4 permanentGap ·
3 outOfScope** (`math2_claims_audit`, by `decide`). Fourteen rows rest on
theorems in this tree: five under a stated reading, nine only for a model
whose decisive parameter is an empirical premise. One more rests on an
earlier theorem under a stated reading (row 3, read as *checking a
step-bounded certificate is computable*), and two rest on recorded data
(rows 10 and 24). The classifier is a tautology of construction, disclosed
in-module and in §2. `modelledInHouse` is new to this register: a theorem
about a model, or a modelling choice, that Tao does not state, so the
claim's force rests on an empirical premise the row names. Rows 2, 7, 16 and
24 were reclassified in round 1 (2, 7, 16 to `modelledInHouse`; 24 to
`empiricallyAnchored`). In round 2, row 9 became "reporting bias; report
negatives and resources" and row 12 gained the two scope theorems below.

**Two findings.**

1. **For the undiscounted total, where renewal comes from decides the sign
   of speed's effect** (`Renewal.lean`). In the smallest model of the
   renewable cycle on slide 18 — harvest a fraction `s` of the pool of
   promising problems per step, `r` follow-ups per solved problem, nothing else entering — with renewal
   credited per solution and an undiscounted infinite-horizon total, speed
   cancels: the lifetime yield is `P₀/(1−r)` whenever `0 < s(1−r) < 2`, and
   the harvest speed (the quantity we take AI capability to raise) does not
   appear (`lifetime_yield_eq`, `lifetime_yield_independent_of_speed`;
   register: `capability_drops_out`). The cancellation is conservation, not a
   property of the geometric series: `(1−r)·Σ_{t<n} h t = P 0 − P n` for any
   harvest sequence (`conservation`), so for `r ≠ 1` any schedule that drains
   the pool, at any speed, has cumulative harvest tending to `P₀/(1−r)`
   (`lifetime_yield_of_drain`); with a non-negative harvest it is an
   unconditional sum (`lifetime_yield_of_drain_hasSum`), and without a sign
   condition it need not be (`drain_without_hasSum`). The result is proved
   under four assumptions, which suffice but are not shown to be necessary:
   the pool drains (every problem eventually leaves it, solved or, for
   `r < 0`, spoiled; capability as speed, not reach), no inflow besides the
   follow-ups of solved problems (fixed `P₀`, no renewal from attempts), an
   infinite undiscounted horizon, and `r` independent of speed. Spoiling at
   `r < 0` does not break the cancellation, and an inflow fixed in advance
   only adds its total to the stock (`conservation_with_inflow`; the limit
   `(P₀ + total inflow)/(1−r)` at every speed was checked only in a scratch
   probe). Two of the assumptions are varied by theorem, and the sign
   changes. **Discount the total and speed helps:** for `0 < δ < 1`, a
   positive stock and admissible speeds `s < s'`, the faster harvester's
   discounted total `s·P₀/(1 − δ(1 − s(1−r)))` is strictly larger
   (`discounted_hasSum`, `discounted_yield_strictMono_speed`; the gap after
   cross-multiplying is `P₀(s'−s)(1−δ)`, `discounted_closed_strictMono_speed`).
   **Credit renewal to attempting and, undiscounted, speed hurts:** reading
   slide 16's "The lessons learned while attempting to solve these problems"
   and the 2026-09-07 post's "the process of solving the problem itself" as
   `a > 0` follow-up problems per open problem per step (our reading;
   `poolA_succ`), the harvests sum to `s·P₀/(s(1−r) − a)` for
   `0 < s(1−r) − a < 2` (`harvestA_hasSum`), the per-solution formula at the
   effective renewal factor `r + a/s` (`attempt_effective_renewal`), and with
   the same `r` and the same attempt rate `a` at both speeds, for a positive
   stock, the sum is strictly lower at the higher speed
   (`attempt_lifetime_yield_strictAnti_speed`, `attempt_renewal_speed_hurts`).
   The fixed `a` carries this result as the fixed `r` carries the
   cancellation: the closed forms depend on speed and attempt rate only
   through `a/s` (`attempt_closed_lt_iff`), so an attempt rate rising in
   proportion to speed would cancel speed again. The inequality holds on the
   whole band, but the sums count problems only where `0 ≤ s ≤ 1` and
   `s(1−r) − a ≤ 1` (`physicalA_iff`; at `s = 3/2`, `r = 0`, `a = 1/10`,
   inside the band, the first harvest exceeds the pool). The attempt pool
   never shrinks iff `s(1−r) ≤ a` (`attempt_renewable_iff`). Under a discount
   the attempt reading's sign is no longer fixed: at `P₀ = 1`, `r = 0`,
   `a = 1/4`, `δ = 1/2`, speed 1 has the larger discounted total (8/7 against
   4/5 at speed 1/2), though undiscounted the smaller (4/3 against 2); that
   example was checked only in a scratch probe. Within the per-solution
   model, and for a fixed stock,
   renewal decides how many; for `r < 1`, where the pool stays non-negative,
   the faster harvester is never behind (`faster_ahead_at_every_step`; strictly ahead
   from step 1 for a positive stock and `s < s'`, `faster_strictly_ahead`),
   while in the alternating band it can be
   (`faster_behind_in_alternating_band`). A lower-renewal harvester
   eventually trails forever, with no speed ordering needed
   (`fast_harvester_eventually_trails`). The stock channel (slide 12's
   expanding frontier, which Tao expects from imaginative AI use; the
   2026-09-08 thread names the mechanism for new tools in general and notes
   for the current AI era "the absence of any definitive such boundaries") is
   held fixed by the headline; in the model's terms it acts through `P₀`
   (`lifetime_yield_strictMono_stock`, for `r < 1`) or an inflow term
   (`conservation_with_inflow`). Reading Tao's 2026-10-06 report of fewer
   follow-on activities as a lower `r` is our modelling step. `r < 0` (a
   solution spoiling other problems) is our extrapolation from slide 16 and
   the 2026-09-08 thread (`contamination_lifetime_yield_lt_stock`, for
   `P₀ > 0` and an admissible speed); Tao's own "contaminated" (2026-09-02)
   and "contaminates" (2026-10-06) name same-problem effects, which lower `r`
   toward 0 (or the value of each solved problem), not below it.
2. **One filter, two questions** (`FilterPrecision.lean`). Filter precision
   `p·c / (p·c + (1−p)·ε)`, read as verification and as reporting, close to
   definitional: a sound filter's output is all good for every nonzero base
   rate (`precision_sound`, for `p > 0` and `c > 0`), so its PRECISION
   carries no information about the base rate
   (`sound_filter_erases_base_rate`); the base rate survives in the
   acceptance rate per attempt (`sound_acceptRate_injective`), read against
   the attempt count. Success-only reporting reads one for every nonzero true
   rate; for a true rate strictly between 0 and 1 the observed rate is the
   true rate iff failures are reported in full (`reportedRate_eq_iff_full`),
   and any known nonzero reporting rate still recovers it
   (`reportedRate_injOn`). That is the negative-results half of slide 11's
   call. Its resource-consumption half, read as the number of independent
   attempts against a sound verifier: a success rate reported without its
   attempt budget does not rank two generators (`more_compute_beats_better`),
   and with the budget known it determines the per-attempt rate `p·c`
   (`searchSuccess_injOn`); dollars per problem are not attempts (First
   Proof's 8 to 951 USD spread, `firstProof_cost_spread_two_orders`). For
   `0 < p < 1`, a filter helps iff it discriminates (`base_lt_precision_iff`)
   and, if it accepts anything (`c + ε > 0`), hurts iff it anti-discriminates
   (`precision_lt_base_iff`, Tao's "can amplify" under one reading). With `ε > 0` precision collapses as successes become rare: one
   non-adversarial ingredient of slide 20's question, under our premise that
   wide search makes genuine cures rare; the slide's adversarial worry is not
   captured. `jagged_capability` does not explain jaggedness within
   mathematics: every proof-finding task sits on the verifier side of its
   contrast, and it holds the base rate and the completeness fixed.

**Smaller results.** Tao's Simpson's-paradox toy numbers (2026-08-27, "These
numbers were artificial and exaggerated") invert the SNR exactly, 9 → 1/9, so
in a per-item filter model with no capacity term a curator's admissible
false-pass rate must shrink exactly 81-fold (`tao_toy_curation_81`), a
necessary condition that does not address the overload Tao names; a share
falls iff the total grows by a larger factor than the count (`share_lt_iff`).
Red team / blue team (`RedBlueTeam.lean`): Tao says mathematicians would
call the teams 'dual'; one formal reading is order reversal (`red_blue_dual`,
from monotonicity alone, `dual_of_monotone`), another De Morgan
(`blue_strength_eq_biInter`); a new builder is harmless iff the red team
catches every flaw it adds (`blue_insert_residual_eq_iff'`), and Tao's rule
(post 3/3, exact form) is the sufficient half (`blue_insert_safe_of_covered`;
necessary only for fresh flaws, `coverage_not_necessary`); his "almost all"
(post 1/3), "correct" and triability conditions are not modelled; augmenting
never hurts only in the cost-free model; dilution iff the report total
exceeds triage capacity, under the reading of "low-quality" as false reports;
on a severity reading the two can disagree (`triageYield_mono_true`,
`trivial_reports_two_readings`). Slide 8's unbounded difficulty as a
pigeonhole for shortest-proof length (`Frontier.lean`), and under that
reading equivalent to infinitely many provable statements
(`difficulty_unbounded_iff_infinite`), an antecedent that says only that the
system has infinitely many distinct outputs
(`provable_infinite_iff_range_infinite`) and that every proof system of
interest meets; difficulty can be mere statement size
(`echo_provableWithin_iff`); read in time, given the antecedent, a budget
schedule reaches every provable statement exactly when its budget is
unbounded (`schedule_reaches_all_iff_unbounded`), and a bounded one leaves
infinitely many provable statements unreached at every time
(`bounded_schedule_misses_infinitely_many`); that budgets grow without bound
is a premise not derived, so row 6's verdict covers the timeless reading. A model of slide 24's living network
(`LivingNetwork.lean`): monotone under adding (by construction: no negative
information), removal unsupports exactly the dependents (`retraction_iff`),
no circular support, and with one premise set per result cycle membership is
fatal even over grounded premises. Slide 25's neighbourhood exploration
performed on the headline: the summability region is sharp and is not nested
with the non-negative-pool region (`harvest_summable_iff`,
`summable_and_nonneg_iff`, `formula_outlives_physics`,
`nonneg_pool_without_summability`); the physical region also needs
`0 ≤ s ≤ 1` (`physical_iff`); and varying two assumptions found the
headline's scope (discounting, renewal from attempting).

**Data** (`Validation/Math2Test.lean`): ETP 22,028,942 = 4694 × 4693
(arXiv:2512.07087 abstract); IGP24's 25,000 = transitive groups of degree 24
up to conjugacy, the candidate Galois groups of an irreducible degree-24
polynomial over ℚ (count read from OEIS A002106; Hulpke 2005 cited, record
checked, paper not read; `igp24_count_matches_slide` is a transcription check
only). For the solvable candidates, occurrence over ℚ is a theorem, though not
a constructive one: Shafarevich's theorem (1954; a gap at the prime 2
repaired in 1989; complete proofs in Neukirch–Schmidt–Wingberg, *Cohomology of
Number Fields*, ch. IX, and Schmidt–Wingberg, arXiv:math/9809211; cited as
background, neither text read), plus the standard fact that a transitive group
of degree 24 occurs exactly when the abstract group occurs (fixed field of a
core-free point stabiliser). The proof produces no polynomial; IGP24's
objective was explicit polynomials; the cited sources do not settle the
non-solvable candidates; how many of the 25,000 are solvable was not checked;
neither occurrence nor polynomials are claimed. Tao's 2026-09-07 estimates
checked as arithmetic on an exact Python enumeration (`etp-law-count.py`, not
kernel-checked; output 2, 5, 39, 364, 4284, 57882 laws of orders 0–5,
reproducing the ETP's 4694): order exactly five gives 57,882 × 57,881 ≈
3.35 × 10⁹ ("3 billion"), and pairs of order-four laws against an order-four
conclusion give C(4284, 2) × 4284 ≈ 3.93 × 10¹⁰ ("about 40 billion"); the
order-at-most readings give ≈ 3.92 × 10⁹ (closer to 4 billion) and ≈ 5.17 ×
10¹⁰, which fit less well.

**Admissions.** Four rows (13, 15, 26, 27) are value judgements and point at
the existing `HonestGaps.is_implies_ought_gap`. That declaration is the
library's marker for the is→ought admission, not a formal statement of these
judgements: it is typed over a `PhysicalAwareSystem`'s empirical anchoring,
its `sorry` is a permanent symbolic marker, and, as its own CANDOR note
records, its literal type is provable with degenerate witnesses. No new
permanent `sorry`.

## Lean anchors

| Module | Lines | Theorems | Status |
|---|---|---|---|
| `PhysProof/Foundations/ProofEconomy/FilterPrecision.lean` | 906 | 28 | sorry-free, pure kernel; every theorem guarded |
| `PhysProof/Foundations/ProofEconomy/RedBlueTeam.lean` | 683 | 24 | sorry-free, pure kernel; every theorem guarded |
| `PhysProof/Foundations/ProofEconomy/Renewal.lean` | 1,346 | 48 | sorry-free, pure kernel; every theorem guarded |
| `PhysProof/Foundations/ProofEconomy/Frontier.lean` | 750 | 28 | sorry-free, pure kernel; every theorem guarded |
| `PhysProof/Foundations/ProofEconomy/LivingNetwork.lean` | 368 | 9 | sorry-free, pure kernel; every theorem guarded |
| `PhysProof/Foundations/Metatheory/TaoMath2.lean` | 1,671 | 31 | register; tautology of construction; 27 bridge examples |
| `PhysProof/Validation/Math2Test.lean` | 461 | 7 | three exact-count Measurements, one list of script output, arithmetic theorems; every theorem guarded |
| `Papers/math-2-0/etp-law-count.py` | — | — | exact Python enumeration; not kernel-checked; cited by `Math2Test.lean` |

Seven modules, 6,185 lines,
175 theorem declarations
(137 in the five mathematical
modules). No `sorry`, no `axiom`, no `native_decide`. Every theorem in the
five mathematical modules and in `Math2Test.lean` carries `assert_no_sorry`
and `assert_pure_kernel`; in the register, `classifyMath2Claim`,
`math2_claims_audit`, `capability_drops_out` and `one_filter_two_questions`
do. The full build of these sources: 9,010 jobs,
0 errors. No exact-commit receipt is recorded.

Detector counts: `make conditional-form` 24 (0 new), `make axiom-discharge` 62
(0 new), `make exfalso` 1 (0 new); `make unused-hyp`
11 findings in the seven
modules (16 binders), all
low-confidence. `make unused-hyp` is a static, text-level scan for binders a
proof never names: it removes nothing and re-proves nothing, so its flags are
candidates for ablation, not an ablation. At the first draft the
conditional-form / axiom-discharge / exfalso counts were 24 / 62 / 1 before
and after, and `unused-hyp` reported six low-confidence findings covering
nine binders, each binder consumed by `linarith`, `nlinarith`, `omega` or
`field_simp` and necessary for its statement. Each of the flagged binders
is consumed by a tactic and each is necessary: dropping any one of them,
keeping the others, makes its statement false (one-point counter-models,
kernel-checked in scratch probes outside the repository). Necessity is all
the probes establish. Tightness, whether a strictly weaker hypothesis would
also do, was not checked systematically, and several binders are necessary
but not tight; for example: `searchSuccess_incomplete_tendsto_one` keeps `p ≤ 1` and
`c ≤ 1`; neither can be dropped alone (`p = 3, c = 1` and `p = 1, c = 3`
fail), but the limit holds whenever `0 < p·c < 2` (standard, not proved in
the repository). `faster_ahead_at_every_step` keeps `r < 1` and has no lower
bound on `s`, so `r < 1` cannot be dropped (`P₀ = 1, s = −3, s' = 0, r = 2,
n = 2`: 3 against 0); it could be traded for the slower pool also staying
non-negative, `s(1−r) ≤ 1` (checked only in a scratch probe; the case `r ≥ 1`
is not proved in the repository). Three more conclusions hold again on a
region outside the model's meaning: `renewal_beats_speed`'s
`P₀/(1−r') < P₀/(1−r)` also holds when `1 < r' < r` and when `r < 1 < r'`
(so neither `r' < r` nor `r < 1` is tight); `contamination_yield_lt_stock`'s
`P₀/(1−r) < P₀` holds for every `r > 1` as well as `r < 0`; and
`triageYield_ample` needs only `t + f ≠ 0`, not `0 < t + f`. These weakenings,
too, were checked only in scratch probes.

## Publication record (2026-10-11)

- Checks carried from the review rounds: the full build of these sources and
  the `make unused-hyp` recount (counts above; no exact-commit receipt), and
  the three figure LAYOUT sketches rewritten in the one-row-per-text-run
  grammar of `docs/SVG-PROTOCOL.md` (`check_layout_sketch` from
  `scripts/smoke-session-svg.py` reports no missing row). The three figures
  were re-rendered at desktop width in round 1; their drawing is unchanged
  since.
- History: the two unpushed draft commits (8eeb26164, 0a9c86a10) were folded
  into one Lean commit and one paper commit before anything was pushed, so
  `Validation/Math2Test.lean` first enters history with its @experiment rows
  already in the forms below, and `Papers/math-2-0/etp-law-count.py`, which
  its desc, docstrings and REFERENCES cite, is committed in the same commit.
  The rows are additions, so `scripts/check-bound-widening.py` has no
  unparseable base endpoint to compare and needs no bypass. The scored rows
  are in interval form (`etp_implication_edges` `[22028942, 22028942]`,
  `igp24_transitive_groups_degree24` `[25000, 25000]`);
  `etp_equational_laws` is a datum with a prose no-bound string and no `pass`
  field; `igp24_transitive_groups_degree24` is
  `witness_level: definitional`. Both commits were rebased onto main as it
  stood at publication (after the HydrogenForm closure and the lifecycle
  root-module commits); the only Lean file both sides touch is
  `PhysProof.lean` (separate import lines; the rebase was clean and the full
  build passed).
- Status: the masthead, the dateline and the seven modules' docstrings went
  from "draft" to V1.0, and each module's `@dashboard` links now start with
  the companion paper (`TaoMath2.lean`'s `url` points at it, as
  `SchmidhuberCompiled.lean`'s does for its paper).
- Route: `/math-2-0` in `dashboard/src/index.js`, serving
  `dashboard/src/assets/math-2-0-paper.js`, which
  `scripts/bundle-math-2-0-paper.js` generates (the learning-curve bundler with
  the source directory and export name changed; the Google Fonts links are
  stripped, the MathJax CDN script is kept).
- Registries: `dashboard/src/lib/site-registry.js` (gallery card, chrome,
  prev/next), `dashboard/src/lib/reading-guide.js` (topics, contribution,
  limit), `dashboard/src/html/client-app.js` (`PP_PAPERS`), `scripts/lei-audit.py`
  (paper and route frames), `tests/dashboard-mobile-audit.js` (chrome and fold
  selectors).
- Glossary: three entries, `filter-precision`, `renewable-cycle` and
  `red-team-blue-team`, editorially screened on 2026-10-11 and not yet
  source-verified; a changelog card; and the coverage map
  (`dashboard/src/data/glossary-coverage.json`) for `Papers/math-2-0` and the
  bundled asset, which the glossary gate required (the paper directory alone
  made `scripts/check-glossary-coverage.py --gate` report one hard finding).
- Manifests: `scripts/paper-manifests.py` gains a `math-2-0` entry with exact
  modules, and two prefix entries were narrowed to exact modules so that they
  stop sweeping in later work: `proof-indigestion` (the `ProofEconomy.` prefix
  would have taken the five new modules; it keeps its four, LiveRoad included)
  and `p-vs-np` (the `Complexity.` prefix had grown to 72 anchors with the
  later CookLevin and QMA modules; it is back to its six).
- Index: `Papers/README.md`, both papers-index skills, `docs/PROJECT-CONTEXT.md`,
  `docs/ARCHITECTURE.md`, `docs/POST-PUBLICATION-PLAN.md`.
- Not committed here: `.sorry-db`, `.module-import-graph.json` and the detector
  reports, which the deploy regenerates from the tree and the session
  lifecycle commits.

## Known doc drift found on the way

- `https://physproof.thisness.us/in-verse-elephant` returns **404** (checked
  2026-10-11); the live route is `/in-verse` (`dashboard/src/index.js`, no
  alias). Outside this README, the dead URL occurs 29 times, on 25 lines, in
  20 tracked files (`git grep -o` / `-n` / `-l` at cd03de8b0, 2026-10-11),
  including the dashboard blocks of `TaoICM.lean`, `TegmarkIPAM.lean`,
  `PvsNPCompiled.lean` and `CommonModelCompiled.lean` and the published
  *Extractable Fraction* page and its bundled asset; 9 of the 20 files are
  archival copies under `META/`. Not fixed here: it touches published papers.
  This paper and `TaoMath2.lean` use `/in-verse`.
- `AGENTS.md` line 83 says "sessions 148-153 found a 12% false/circular
  statement rate". The review of this paper reports that the primary journals
  attribute the 12% to the session-147 statement audit (categories false,
  imprecise, encoding, blocker, suspicious; no circular category), and the
  circularity example (`cpt_implies_equal_masses`) to session 151; the same
  wording is reported in `docs/EFFORT-PROTOCOL.md` and
  `docs/MATHLIB-BLOCKERS-REPORT.md` (not checked here). This paper no longer
  ties the 12% to circularity; it cites only `AGENTS.md`'s session-151
  example. Not fixed here: `AGENTS.md` is outside this paper.
- The AI-views page dates the IGP24 / non-renewable-resource thread
  2026-09-02; its posts carry 2026-09-03 UTC timestamps. The paper and the
  modules follow the page's dating and disclose the timestamps once.
