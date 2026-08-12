# Session 820 — 2026-08-12

## Goal

The briefing opened with every ranked target a FATIGUED charter wall and named
the primary objective as "advance the highest-leverage charter brick", with the
#1 wall's named referent given explicitly: *the in-house `WickRotation` module
(distributional analytic continuation + tube theorem)*. Its LLM narrative closed
on a sharper question than any target list:

> When an arc's every remaining move is waiting on someone else's decision, is
> continuing to *measure* fidelity to the work — or is it the most sophisticated
> available form of not proving anything?

Nine sessions had closed with zero proofs. The goal was therefore deliberately
two-part: clear the cheap un-gated measurement the narrative itself named, then
put Lean on the referent road rather than measuring it again.

**Outcome: 11 new declarations, all pure-kernel, on the #1 target's named
referent road — and the reason they were needed is that the fragment already
there rested on a refuted axiom.** Plus one count defect measured to its members
and filed, one report defect fixed, and 93 orphaned lines of s819 rescued.
Full build clean, 8680 jobs, all linters passing.

## What we proved

**`norm_spectralLaplaceC_le_of_gapped`** and its supporting chain — the
axiom-free twin of the Wightman→Euclidean decay estimate, in
`PhysProof/Physics/QFT/Constructive/WickRotation.lean`:

| Declaration | Content |
|---|---|
| `laplaceKernelC` | `λ ↦ exp(−τ·max(λ,0))` — the clamped Euclidean heat kernel |
| `laplaceKernelC_of_nonneg` | equals `e^{−τλ}` on the physical spectrum |
| `laplaceKernelC_of_neg` | equals `1` below it (the one real difference, pinned) |
| `laplaceKernelC_eq_laplaceKernel_of_nonneg` | **the two kernels agree on all of `[0,∞)`** — the statement that this changes no physics |
| `laplaceKernelC_continuous` | continuity |
| `laplaceKernelC_bdd` | bounded by `1` for `τ ≥ 0`, with no case split |
| `exp_neg_lipschitz_on_nonneg` | `exp(−·)` is 1-Lipschitz on `[0,∞)` |
| `laplaceKernelC_uniformContinuous` | τ-Lipschitz, hence uniformly continuous |
| `spectralLaplaceC` | the transform via **`integralBoundedContinuous`** |
| `spectralLaplaceC_of_neg` | junk-value convention, matching the original |
| `laplaceKernelC_le_on_gapCell` | per-cell bound (the mathematical content) |
| `norm_inner_stepApprox_laplaceKernelC_le` | per-level gap estimate |
| `norm_spectralLaplaceC_le_of_gapped` | **`‖⟨v, e^{−τP₀}v⟩‖ ≤ e^{−Δτ}‖v‖²`** |

Every one returns `[propext, Classical.choice, Quot.sound]` from `#print axioms`.
Eight `assert_pure_kernel` guards pin that, and the guards were **positive-controlled**:
pointing the same guard at the *old* theorem fails the build with
`depends on non-standard axiom(s) [weighted_stepFun_L2_convergence]`.

### Why this was needed, which is the actual finding

Before writing any Lean I measured what was already on the referent road.
`#print axioms` on the s711 spectral-Laplace brick returns
`weighted_stepFun_L2_convergence` for **every** one of `spectralLaplace`,
`norm_spectralLaplace_le_of_gapped`, `schwingerTwoPoint`,
`schwingerTwoPoint_decay` and `exists_gapped_vector_schwingerTwoPoint_decay`.

Sessions 800–801 **refuted** that axiom —
`weighted_stepFun_L2_convergence_general_yields_false` derives `False` from it.
So the piece of the Clay road that existed was not merely unproved; it was
warrant-empty. Anything follows from a contradiction, so the estimate was
formally valid and carried no information.

Two places in the file called that dependency *"the documented Mathlib-debt
axiom"* — the `spectralLaplace` docstring and the guard-block comment. Both were
true when written and went false underneath them in s800. Nothing in the build
checks a docstring. Both are corrected, and — per the standing lesson that
correcting prose with prose reproduces the defect — the correction is now carried
by `assert_pure_kernel`, which fails the build if it stops being true.

### The mathematics, in one paragraph

The docstring that named the defect also specified its repair: the kernel routes
through the expensive measurable calculus *only because the indicator cutoff
makes it discontinuous at 0*. That cutoff is not physics — it exists to bound
`e^{−τλ}` below the spectrum, where the spectral condition (W3) says there is no
weight. Clamping instead of cutting achieves boundedness **continuously**, and a
continuous symbol routes through `integralBoundedContinuous`, axiom-free since
s573.

The kernels differ only below `0`, where the clamp returns `1` and the cutoff
returned `0`, so the per-level gap estimate had to be re-proved rather than
copied. It survives, and the reason is the nicest thing in the session: a dyadic
cell whose left endpoint is negative can only meet `[Δ,∞)` when `Δ` is itself
below the cell width `2⁻ⁿ` — and in exactly that regime the grid-resolution slack
`τ/2ⁿ` already dominates `Δτ`, so `1 ≤ exp(−Δτ + τ/2ⁿ)` holds outright.
**The clamp is free precisely where it differs from the cutoff.**

### Second landing: the stated Borel blocker is gone

Four hundred lines below, the s797 audit note says the port of this brick off
the all-sets PVM is blocked because *"the Laplace kernel's indicator cutoff is
discontinuous"*. That port is not cosmetic: the all-sets grade is what forces
the explicit `Eall` hypothesis on `schwingerTwoPoint_decay`, whose cost is a real
set-theoretic vacuity — under CH at continuous spectrum no such extension need
exist (s733, Banach–Kuratowski).

`BoundedBorelIntegration.integralBoundedB` requires `UniformContinuous f`, and is
axiom-free at that grade. `laplaceKernel` can never satisfy it. `laplaceKernelC`
does, and `laplaceKernelC_uniformContinuous` proves it. Two audits two sessions
apart wrote the same three words — *"the cutoff is discontinuous"* — as the
reason for two different walls, and neither noticed it was one wall.

## What we advanced but didn't complete

- **The Borel-grade port itself.** The certificate is landed; the port is not.
  What remains is genuine work, not a retype: `BorelPVM.proj` carries a
  `MeasurableSet` argument, so `gapCell` needs restating with measurability
  obligations (`Ico` and `Ici` are both measurable, so they are dischargeable),
  `sum_norm_sq_proj_disjoint_le` needs its Borel twin, and the Borel `stepApprox`
  is a different function with its own dyadic bookkeeping. **No size estimate
  offered on purpose** — see *Open questions*.
- **`Wightman_massGap_implies_OS_massGap` is untouched and stays open.** This is
  the two-point Laplace fragment of the transfer, not the forward-tube analytic
  continuation the target needs. Stated in-module so the landing cannot be
  misread as progress on the wall itself.
- **The published done count.** Measured to its members, filed as
  `prop-2026-08-12-011`, not changed — choosing between the two censuses is a
  change to what "done" *means* (`AUTONOMY.md` level 2).

## What worked / what didn't

- **WORKED — measuring the road before building on it.** The whole session turns on one `#print axioms` run over `spectralLaplace` and `norm_spectralLaplace_le_of_gapped`, costing about ninety seconds. Had I opened by writing the forward-tube machinery the briefing gestures at, every line would have sat on top of `weighted_stepFun_L2_convergence`, i.e. on a refutation.
- **WORKED — reading a stated reason as a specification rather than an excuse.** The `spectralLaplace` docstring's clause "the indicator cutoff makes the kernel discontinuous at `0`" is simultaneously the diagnosis and the recipe; acting on it produced `laplaceKernelC` in twenty minutes. Full statement in *Proof patterns discovered*.
- **WORKED — probes before the arc, seven of them.** Four `example`s against the real imports before touching the module, all passing first try, including the load-bearing negative-cell branch I had priced as most likely to fail; three more during the `laplaceKernelC_uniformContinuous` fix caught two Mathlib name misses (`le_of_not_le` → `le_of_not_ge`, `Complex.abs_ofReal` → `Complex.norm_real`) and one instance failure (`mul_lt_mul_left` wants `MulRightStrictMono`; `mul_lt_mul_of_pos_left` works) before any of them could cost a rebuild.
- **WORKED — the positive control on the new guards.** A guard that cannot fail is decoration, so I pointed `assert_pure_kernel` at the OLD `norm_spectralLaplace_le_of_gapped`: the build failed with `depends on non-standard axiom(s) [weighted_stepFun_L2_convergence]`, which makes all eight new guards known load-bearing instead of assumed so.
- **WORKED — copying the kernel-agnostic scaffolding verbatim.** `norm_inner_stepApprox_laplaceKernelC_le` reuses `hIA` (projection multiplicativity), `hdisj` (cell disjointness via `ico_dyadic_disjoint`) and `sum_norm_sq_proj_disjoint_le` unchanged; only `laplaceKernelC_le_on_gapCell` differs, which is exactly the one place the two kernels differ.
- **DIDN'T WORK — my first instinct on the negative branch.** I assumed the clamp would break the per-level bound and that I would have to restrict to `Δ ≥ 0` or carry an extra hypothesis, both of which weaken the statement relative to the original; the truth needed no hypothesis at all and I only found it by computing the constraint that a nonempty `gapCell` puts on `Δ`.
- **DIDN'T WORK — trusting `vacuous_undisclosed` as a members list.** It named four entries and two of them were mislabelled, because `vacuous_detail` never read the `contradictory_axioms` arm of the very split computed three lines above it; a field that names members is only as good as the branch that fills it.

## Proof patterns discovered

**When a docstring explains why a proof had to take the expensive route, that
sentence is a specification of the repair.**

The `spectralLaplace` docstring says the kernel routes through the measurable
calculus *"because the indicator cutoff makes the kernel discontinuous at 0"*.
Read as an excuse, that is a dead end. Read as a specification, it says: *produce
a bounded continuous function agreeing with `e^{−τλ}` on `[0,∞)` and the expensive
route becomes unnecessary.* Same sentence; the second reading took twenty minutes
and removed a refuted axiom from the Clay road.

This is the complement of s787's finding that four stated reasons were all false
on execution. Here the stated reason was **true** — and still the map to its own
removal. Both halves say the same thing: an in-file justification is a claim with
content, and content can be acted on.

*Falsifier, stated so this does not become folklore:* sweep in-file
`because <X>` justifications attached to axiom-carrying declarations and count
how many name a removable `X`. If the rate is near zero, this was one lucky
sentence rather than a class. Logged as a process experiment.

## Difficulty calibration

- `laplaceKernelC_le_on_gapCell`: rated hard (the risk of the whole arc — I expected the clamp's below-zero value of `1` to break the bound and to need either `Δ ≥ 0` or a fresh hypothesis), actually easy — the nonempty-`gapCell` condition already forces `Δ < 2⁻ⁿ`, so `1 ≤ exp(-Δτ + τ/2ⁿ)` falls out with no hypothesis at all. Mispriced in the good direction, and the reason is that I priced the *branch* rather than computing what the branch's own precondition implies.
- `laplaceKernelC_uniformContinuous`: rated trivial ("surely a Mathlib one-liner"), actually medium, ~35 LOC — Mathlib supplies `abs_max_sub_max_le_abs` for the outer half but has **no** Lipschitz-`exp`-on-a-halfline lemma, so `exp_neg_lipschitz_on_nonneg` had to be written from `Real.add_one_le_exp`. This is where the session's actual LOC went.
- `norm_spectralLaplaceC_le_of_gapped`: rated medium (limit plumbing through `integralBoundedContinuous_tendsto_stepApprox`), actually easy — the `Filter.Tendsto` argument is entirely kernel-agnostic and transferred verbatim from the original, one identifier changed.
- Whole arc: rated medium at 1–2 sessions, actually easy at one sitting.

The systematic error is one this project keeps recording from the other direction:
I priced the *structural* risk (does the estimate survive the kernel swap?)
correctly as the interesting question, and mispriced the *library* risk (is the
elementary inequality already upstream?) — and the library risk is where the time
went. Both mispricings were resolved by a probe rather than by an attempt.

## Literature

- **Osterwalder & Schrader**, *Axioms for Euclidean Green's functions*,
  Commun. Math. Phys. **31** (1973) 83 and **42** (1975) 281. The reconstruction
  theorem this brick sits inside: reflection positivity plus symmetry and
  regularity on the Schwinger functions yields a Hilbert space, a unique vacuum,
  and **a self-adjoint Hamiltonian with non-negative spectrum**. The non-negativity
  is precisely what makes the indicator cutoff physically invisible and therefore
  replaceable — the clamp only ever differs where OS reconstruction guarantees no
  weight. See the overview at
  [Osterwalder–Schrader axioms (MathWorld)](https://mathworld.wolfram.com/Osterwalder-SchraderAxioms.html)
  and the reflection-positivity treatment in
  [Schwinger functions and reflection positivity (Verch)](https://ivv5hpp.uni-muenster.de/u/raimar/talks/2013/goettingen13-raimar-4.pdf).
- **Exponential clustering ⇔ mass gap.** In free scalar theories the two-point
  Schwinger function decays exponentially as `|x−y| → ∞`, satisfying the cluster
  property and implying a spectral gap — the classical statement whose operator
  form is exactly `norm_spectralLaplaceC_le_of_gapped`. Summarised in
  [Schwinger function overview](https://www.sciencedirect.com/topics/mathematics/schwinger-function).
- **Euclidean reconstruction beyond tempered distributions** —
  [arXiv:math-ph/9811002](https://arxiv.org/pdf/math-ph/9811002). Relevant to the
  scope caveat: the fragment landed here is the two-point Laplace transform, not
  the analytic continuation into the forward tube that the full target needs.
- **Constructive SU(3) mass-gap claims** —
  [arXiv:2506.00284](https://arxiv.org/pdf/2506.00284). Cited as context for the
  road, not as a result this session leans on; PhysProof's charter position is
  that the mathematics is built in-house regardless of the state of such claims.
- **Functional calculus via PVMs.** The step-function route used throughout this
  module — `f = Σ αⱼ 𝟙_{Aⱼ} ⇒ Φ(f) = Σ αⱼ E(Aⱼ)`, extended by uniform
  approximation — is the standard construction; see
  [The functional calculus approach to the spectral theorem, arXiv:2003.06130](https://arxiv.org/pdf/2003.06130)
  and [Haase, *Lectures on Functional Calculus*](https://www.mathematik.tu-darmstadt.de/media/analysis/lehrmaterial_anapde/hallerd/ISem21complete.pdf).
  The distinction this session turns on is exactly the one that literature makes
  cheaply and Lean makes expensive: **uniform approximation is free for continuous
  symbols and hard for merely measurable ones.** PhysProof's axiom-free
  `integralBoundedContinuous` covers the first class; `weighted_stepFun_L2_convergence`
  was the (now refuted) assertion for the second.
- **Projection-valued measures**, background:
  [PVM (Wikipedia)](https://en.wikipedia.org/wiki/Projection-valued_measure),
  [A general theory of operator-valued measures, arXiv:2410.19306](https://arxiv.org/html/2410.19306v1).

## Formalization insights

**What Lean forced precision on.** In the textbook the cutoff and the clamp are
the same object — "the heat kernel, extended by whatever below the spectrum,
where it does not matter." Lean will not let *does not matter* stay implicit.
The two are different functions with different regularity, they build different
operators through different convergence theorems, and one of those theorems is a
refuted axiom while the other is proved. The phrase that carries no content on
paper is the entire content in the formalization.

**What was surprising.** The `vacuous` bucket in `classify-proof-kind.py` computes
a clean three-way split — `exfalso` / `tagged` / `contradictory_axioms` — and then,
three lines later, `vacuous_detail` read only the `exfalso` arm and collapsed the
other two into `"tagged"`. So a carrier of a jointly-inconsistent axiom pair was
reported with the same source label as `gluonRep_dim`, a disclosed definitional
`rfl`; and carrying no tag, it then failed the disclosure test and was reported
as **undisclosed** — when it is disclosed by name, in the two-sided guard the
classifier reads it from. The right data was computed and thrown away one
statement before use. Fixed; `vacuous_undisclosed` drops 4 → 2 with **no count
moving** (genuine 580, headline 682, silent 0/0/0 identical before and after).

**The done-count contradiction, resolved to its members.** Every briefing prints
`WARNING: .sorry-db stats.done (684) != classified headline_done (682)`. The gap
is exactly two declarations: `holonomyGroup_one_mem` and
`parallelTransport_const_loop`. `sorry-scan.sh:764` computes `vacuous` from a
**legacy boolean field**, written only by `detect-vacuous.py --update-db` for
True-conclusion signatures; the classifier knows three sources and the scanner has
never known about the third. Those two declarations are the carriers of the
jointly-inconsistent `horizontalLift_ode_*` pair — warrant-empty under the
project's own approved ruling — and they sit **inside** the headline "proved"
number that CLAUDE.md, README, the dashboard pill and `docs/PITCHES.md` publish.
**682 is honest; 684 is not.** The briefing's own narrative asserted "I believe
684"; that read is wrong, and its stated mechanism (a pre-recount historical
total) was the wrong mechanism entirely.

It also self-heals: when `prop-2026-08-08-003` lands and the inconsistent ODE
pair retires, the two-sided guard empties by construction, those two stop being
vacuous, and the counts converge at 684 *legitimately*. What does not self-heal
is the blind spot — after that, the scanner still cannot see the next
contradictory-axiom carrier. Filed as `prop-2026-08-12-011` with three costed
options and a recommendation.

## In plain language

A quantum theory has a **mass gap** if the cheapest possible excitation costs a
definite minimum energy — nothing exists between the vacuum and the first real
particle. The standard way to check this is to rotate the problem into imaginary
time, where quantum mechanics' wild oscillations become gentle decaying curves,
and then measure how fast the curve dies away. Fast decay means a big gap.

The library already had a proof that a gap forces decay at exactly that rate. The
trouble was the ruler. That proof leaned on an assumption two earlier sessions had
shown to be self-contradictory — and from a contradiction anything follows, so the
proof was formally valid and told you nothing. Worse, the file described the
assumption as merely *unpaid debt*, which was true when written and had quietly
stopped being true.

Today's work rebuilt the same estimate on assumption-free footing by changing one
detail nobody thought was load-bearing: how the formula behaves in a region of
energy where no particle can ever be found. The old formula fell off a cliff to
zero there; the new one flattens onto a plateau. Everywhere a particle can
actually be, they are the same function — so the physics is untouched — but the
plateau has no cliff, no cliff means no discontinuity, and the honest measuring
instrument only works on things without discontinuities.

The one place they genuinely differ turned out to be free, for a reason worth
seeing: to reach up past the gap from below the cliff, a measuring interval has
to be wider than the gap itself — and an interval that wide already carries more
slack than the bound needs.

Analogy confidence: 82/100
Breaks down where: "region where no particle can ever be found" is the spectral
condition W3 placing the energy-momentum spectrum in the forward light cone, a
structural axiom about the theory rather than an observation; and the plateau/cliff
picture is about a *symbol* fed to a functional calculus, not about a measurable
quantity — nothing physical is ever evaluated below zero, which is exactly why the
substitution is legitimate and also why the picture slightly overstates the drama.

## How this connects to the mass gap

Directly, and by the shortest route in the file. `hasMassGap Δ` says the spectral
projection `E([Δ,∞))` is nontrivial. `norm_spectralLaplaceC_le_of_gapped` says
that a state fixed by that projection has its Euclidean two-point function
decaying at least as fast as `e^{−Δτ}`. That implication — **spectral condition
becomes Euclidean decay rate** — is the two-point-level content of the
Wightman→OS transfer, and it is the fragment of
`Wightman_massGap_implies_OS_massGap` that can be stated without any distributional
analytic continuation.

Until today, the only proof of it in this repository rested on a refuted axiom.
The Clay road is not shorter tonight, but the part of it that exists now bears
weight.

## What should happen next

1. **The Borel-grade port**, and it is now the highest-value item in this file:
   restate `gapCell` / the per-level estimate / the Bessel bound over `BorelPVM`
   and rebuild `spectralLaplaceB` on `integralBoundedB`. Landing it retires the
   explicit `Eall` all-sets hypothesis and with it the CH-vacuity hazard s797 made
   visible. **Start by reading `BoundedBorelIntegration`'s `stepApprox` and asking
   whether the `gapCell` argument transfers or needs restating** — that is the
   question the size of the job turns on.
2. **Sweep the axiom-carrying declarations for other stale "Mathlib-debt" prose.**
   This file had two such sentences and both had gone false in s800. Any
   declaration whose closure contains `weighted_stepFun_L2_convergence` and whose
   docstring calls it "debt" is the same defect. That is a grep plus a closure
   check, and the result should be a guard rather than a correction.
3. **Run the pattern's falsifier** (in-file `because <X>` justifications on
   axiom-carrying declarations; what fraction name a removable `X`?).
4. **`pexp-813-01` is still unrecorded** — the ledger has flagged it OVERDUE for
   several sessions and s814 gave it a clean first test. This session ran the
   enumerate-the-members discipline twice more (the done-count members, the
   `vacuous_detail` members) and it paid both times.
5. **For Mischa, unchanged and ahead of everything else:** `prop-2026-08-08-006`
   (the Clay axiom's quantification) and `prop-2026-08-08-005`, then `-003` —
   which now has a second reason to land: it is what makes the published done
   count honest without any code change. Then `-001`, `-002`, and the new
   `prop-2026-08-12-011`. The queue is 17.

## Open questions

- **Why was no size estimate given for the Borel port?** Because this session's
  own evidence says the estimate is the easy half and the mechanism is where the
  surprise lives — four instances now (s810 priced a dedup step that was no step;
  s815 priced a four-helper repair that dissolved into a predicate swap; s816
  called 14 names unmeasurable and s817 found them measurable and clean; and today
  I priced the negative-cell branch as the risk and it was the gift). Pricing it
  before reading the Borel `stepApprox` would be the fifth instance.
- **Does `laplaceKernelC` make the *original* `spectralLaplace` retirable, or only
  supersedable?** They agree on `[0,∞)`, but agreement of *kernels on a set* is
  not yet agreement of *operators*: that needs `E` supported in `[0,∞)`, which the
  `WightmanTheory` structure does not currently tie down (the `spectralMeasureH` /
  `jointSpectralMeasure` link the docstring already flags as absent). So the old
  chain cannot simply be deleted — and that missing tie is itself a named, small,
  un-attempted target.
- **How many other bricks in the tree are warrant-empty rather than unproved?**
  `weighted_stepFun_L2_convergence` had 84 carriers at the s811 count. Today's
  finding is that at least one of them was on the Clay road and described as debt.
  The census exists; what does not exist is a report that separates *carries a
  refuted axiom* from *carries an open one*, which are entirely different
  epistemic states currently rendered the same colour.

## Sorry status changes

- Open: 6 → 6 (no sorry was closed; none was targeted — every ranked target is a
  FATIGUED wall, and this session worked the referent road instead)
- Permanent: 26 → 26
- Done: the headline is unchanged at the scanner's 684 / the classifier's 682;
  **the honest figure is 682** and the two-count divergence is now explained to
  its members rather than printed as an unresolved warning.

## Session audit

- Build: **clean, 8680 jobs, all linting checks passed**
- New declarations: 13 (11 public + 1 private helper + 1 private lemma)
- Axiom closure of every new declaration: `[propext, Classical.choice, Quot.sound]`
- Guards added: 2 × `assert_no_sorry`, 8 × `assert_pure_kernel`
- Positive control: run and fired (guard fails on the old theorem, naming the
  refuted axiom)
- Probes written before Lean: 7 (4 for the arc, 3 for the uniform-continuity fix)
- Proposals filed: 1 (`prop-2026-08-12-011`)
- Commits: 6

## Files modified

- `PhysProof/Physics/QFT/Constructive/WickRotation.lean` — the arc (+~290 lines)
- `scripts/classify-proof-kind.py` — three-way vacuous source, no count change
- `scripts/deploy-dashboard.sh`, `docs/DASHBOARD-GUIDE.md` — s819 rescue
- `JOURNAL/session-820.svg`, `JOURNAL/session-820.mobile.svg`
- `.proposals.json`, `.proof-kind-summary.json`

## Activity log highlights

- `counterexample done_count_reconciliation` — the published count is 2 too high,
  members named
- `discovery refuted_axiom_on_the_clay_road` — the referent road measured
- `proved norm_spectralLaplaceC_le_of_gapped` — the axiom-free twin
- `discovery laplaceKernelC_uniformContinuous` — the s797 blocker removed
- `pattern docstring_named_its_own_repair` — with its falsifier
- `calibration laplaceKernelC_le_on_gapCell` — the branch I mispriced
- `surprise vacuous_by_source` — right data computed, thrown away one line early
- `connection clamp_unblocks_two_layers` — one lock, two files
- `stuck borel_grade_port` — named, not bailed
