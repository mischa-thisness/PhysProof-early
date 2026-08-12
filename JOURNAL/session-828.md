# Session 828 — 2026-08-12 (the chain was two chains: seven rotten declarations bolted to eight clean ones)

## Goal

Execute the refuted-axiom retirement road. Mischa granted standing authorization in s826
covering four previously-blocked proposals as one programme — `prop-2026-08-12-013` (delete
the s711 all-sets spectral-Laplace chain), `-007` (two zero-consumer carriers), `-009` (the
predicate swap that reaches the bulk), `prop-2026-08-08-005` (the 54-carrier migration) — with
the ordering *cheapest and fully measured first*, and the instruction to measure each carrier
set member-level before touching it. The axiom in question,
`ProjectionValuedMeasure.weighted_stepFun_L2_convergence`, is not unproved but **refuted**:
sessions 800/801 derive `False` from it. Every declaration resting on it is warrant-empty
rather than merely open, which makes this a soundness repair, not debt servicing.

The strategy going in was the one the s826 narrative kept recommending and the one this
project keeps being right about: read the mechanism before pricing the work, and measure the
carrier set rather than inheriting its description.

**Outcome:** 2 proposals executed and landed (013, 007), 1 statement finding against an
already-approved proposal, 2 new theorems proved pure-kernel as the foot of the third
proposal's migration, 1 overdue process metric measured and IMPROVED. Carrier set 84 → 75.
Full build clean throughout.

## What we proved

- **`clampedIntegralUnbounded_eq_of_representsC`** (`ClampedIntegral.lean`) — two PVMs that
  represent the same self-adjoint operator through the *clamp-grade* tie send each domain
  element to the same vector. This is the foot of `prop-2026-08-12-009`'s migrated uniqueness
  chain: the axiom-free twin of `SpectralTheorem.integralUnbounded_idℂ_eq_of_represents`,
  which states the same fact over `integralUnbounded` and therefore carries both refuted
  axioms *in its type*. Proof: both sides equal `T x` in weak form by the respective
  hypotheses, then `ext_inner_right`. **4 lines.** Pure kernel, pinned by `assert_pure_kernel`.

  The reason it is four lines is the session's sharpest measurement and is recorded under
  *Proof patterns* below: the measurable original's proof uses no property of
  `integralUnbounded` whatsoever.

- **`clampedIntegralUnbounded_domain_eq_of_representsC`** (`ClampedIntegral.lean`) — the
  domain companion: both clamped-integral domains equal `T`'s domain by the first component
  of each hypothesis, so they equal each other. **2 lines**, `rw [← hE₁.1, ← hE₂.1]`. Pure
  kernel. Together the pair says the two clamped integrals are the *same unbounded operator*,
  which is the uniqueness statement a migrated chain needs.

## What we advanced but didn't complete

- **`prop-2026-08-12-009` (the predicate swap) — foot landed, chain scoped, wall located.**
  Six further theorems in `SpectralTheorem.lean` quantify over `PVMRepresents`. Exactly one
  of the seven migrated free. The next one up, `bounded_integrals_agree_of_represents`, does
  **not**: it routes through `scalarMeasure_agree_Ico_of_represents`,
  `MeasureTheory.Measure.ext_of_Ico_finite`, and the whole Stieltjes/resolvent apparatus,
  which is real mathematical content that has to be restated at clamp grade rather than
  retyped. That is a genuine multi-session build and is exactly why `prop-009` is level 3 and
  the bulk sits in `prop-2026-08-08-005`. Naming where the retype stops is the deliverable
  here; half-landing the chain would have been worse than landing its foot.

- **`prop-2026-08-08-005` (the 54-carrier migration) — untouched by design.** It is the bulk
  and it is gated on the mechanism above. The carrier gate now stands at 75 names.

## What worked / what didn't

**Worked: measuring the proposal's own list before executing it.** `prop-2026-08-12-013`
named fifteen declarations as "the s711 all-sets spectral-Laplace chain". A `#print axioms`
scratch file over all fifteen — about ninety seconds of work — reported **seven** carrying the
refuted axiom (`spectralLaplace`, `spectralLaplace_of_neg`, `spectralLaplace_zero_vector`,
`norm_spectralLaplace_le_of_gapped`, `schwingerTwoPoint`, `schwingerTwoPoint_decay`,
`exists_gapped_vector_schwingerTwoPoint_decay`) and **eight** pure kernel (`laplaceKernel`,
`laplaceKernel_of_nonneg`, `laplaceKernel_of_neg`, `laplaceKernel_bdd`,
`laplaceKernel_measurable`, `norm_inner_stepApprox_laplaceKernel_le`, plus the private
`laplaceKernel_le_on_gapCell` and `gapCell` helpers it consumes). Worse, one of the pure eight
is `laplaceKernel` itself, over which the s826 headline
`tendsto_stepApprox_laplaceKernel_schwingerTwoPointB` is *stated* (line 1806). Executing the
proposal as written would have broken the build and deleted warranted, proved content. The
proposal was not careless; it was assembled from the prose that described the arc, and the
prose describes one thing.

**Worked: the two-sided carrier gate catching the bookkeeping.** `assert_axiom_carriers_confined`
fails on a **STALE acknowledgement** as well as on a new carrier, so a deletion that forgets to
update the pin is a build failure rather than a silent drift. Both landings exercised it. This
is the design property that made the deletions safe to do quickly.

**Worked: converting a "mirror X's proof" docstring into the argument itself.** In `prop-007`
the only thing holding `integralBounded_comp_continuous` and
`integralBounded_adjoint_continuous` in the tree was four prose lines in
`integralBoundedContinuous_comp` and `integralBoundedContinuous_adjoint` saying to mirror them.
Inlining the actual arguments — the `stepApprox_comp` diagonal-limit for composition, the
pass-to-the-limit of `inner_stepApprox_adjoint` via
`integralBoundedContinuous_tendsto_stepApprox` for the adjoint — removed the last reason to
keep them and left `make name-exists-lint` nothing to dangle on.

**Didn't work, and shouldn't have been tried: nothing.** No proof attempt failed this session,
because no proof was attempted blind. Every edit followed a measurement.

**Considered and rejected: deleting the pure orphan.** After the seven carriers went,
`norm_inner_stepApprox_laplaceKernel_le` lost its only consumer. Deleting it was tempting —
the project keeps finding orphan debt — and it is wrong here. It is pure kernel and it is
proved mathematics about the sharp kernel; the standing authorization is to retire
**carriers**, and a pure orphan is not one. It stays, and now carries an `assert_pure_kernel`
guard saying so.

**Considered and rejected: adding a compatibility equality between old and new chains.**
s826 already proved and then deleted exactly that. An equality inherited from a refutation
licenses nothing, since the same premise yields its negation. The warrant for the replacement
is its own purity, not any relation to what it replaces.

## Proof patterns discovered

- **A chain named by narrative is not a contamination unit.** The s711 spectral-Laplace block
  reads as one arc in every docstring, proposal and journal that describes it, and its axiom
  closure splits cleanly in the middle. The kernel-function layer (`laplaceKernel` + four
  lemmas + the per-level stepApprox estimate) is pure; contamination begins at exactly the
  first declaration that integrates via `integralBounded` on a *measurable* integrand. When
  retiring a "chain", `#print axioms` every member — the split may be inside it.

- **A template you have finished copying is not a dependency.** s573 built axiom-free
  successors by mirroring two axiom-carrying originals and correctly kept the originals as the
  template. The second step was never taken: once the successors landed and nothing consumed
  the originals, they were dead weight resting on a premise later refuted. The tell is a
  docstring reading "mirror X's proof" — a citation to a template, which reads to every later
  grep exactly like a dependency. When a successor lands, inline the argument and delete the
  template.

- **When the contaminated object is a definition used as a hypothesis, no proof repair reaches
  it.** `PVMRepresents` names `integralUnbounded` in its body, so every theorem quantifying
  over it carries both refuted axioms through its **type**, independent of how its proof is
  written. s815 planned to re-route those proofs and measured that it would have moved
  nothing. The repair is to change what the theorem *asks for*, not how it argues.

- **Probe the foundational step before pricing a migration: the statement may name what the
  argument never touches.** `integralUnbounded_idℂ_eq_of_represents` mentions
  `integralUnbounded` five times in its signature and zero times in its proof — the proof uses
  only the predicate's weak-form component, twice, then `ext_inner_right`. Wherever that holds,
  a grade migration is a retype. Test it by reading the proof body for any lemma *about* the
  named object; if there is none, the swap is free.

## Difficulty calibration

- `clampedIntegralUnbounded_eq_of_representsC`: rated MEDIUM, actually TRIVIAL — expected a
  grade migration of a uniqueness step to need the `clampedIntegralUnbounded` API; the proof
  is `ext_inner_right` plus two rewrites of the hypothesis, 4 lines, first try.
- `clampedIntegralUnbounded_domain_eq_of_representsC`: rated TRIVIAL, actually TRIVIAL — one
  `rw [← hE₁.1, ← hE₂.1]` off the first component of each `PVMRepresentsC`.
- `bounded_integrals_agree_of_represents`: rated EASY (assumed the whole chain retyped like its
  foot), actually HARD — routes through `scalarMeasure_agree_Ico_of_represents` and
  `MeasureTheory.Measure.ext_of_Ico_finite`, which is real Stieltjes content, not a retype.
- `norm_spectralLaplace_le_of_gapped`: rated "delete with the chain", actually **delete** —
  correct, it is a genuine carrier; but its input `norm_inner_stepApprox_laplaceKernel_le` was
  rated the same and is actually pure kernel, so the estimate stays.
- `laplaceKernel`: rated "delete with the chain", actually KEEP — pure kernel and load-bearing
  for `tendsto_stepApprox_laplaceKernel_schwingerTwoPointB`, which is stated over it.
- `integralBounded_comp_continuous`: rated "zero consumers, delete", actually exactly that —
  the s812 measurement held on re-measurement, 83 lines out.
- `integralBounded_adjoint_continuous`: rated "zero consumers, delete", actually exactly that —
  54 lines out; only the four `mirror this one's proof` prose lines had to be rewritten.

## Literature

**Osterwalder–Schrader reconstruction** — Osterwalder & Schrader, *Commun. Math. Phys.* 31
(1973) 83–112 and 42 (1975) 281–305. The deleted `schwingerTwoPoint_decay` and its surviving
replacement `schwingerTwoPointB_decay` both formalize the two-point fragment of the
Euclidean→Minkowski transfer: a spectral gap becomes an exponential decay rate of the Schwinger
function. The standard treatment states the mass gap as a strictly positive infimum in the
support of the Källén–Lehmann spectral measure for the two-point function; our Lean statement
instead fixes a vector by the above-gap spectral projection and bounds the Laplace transform,
which is the same content in the form the in-house bounded functional calculus can carry. Worth
recording that OS reconstruction itself does *not* require a mass gap — the gap is what our
statement additionally assumes, not what the reconstruction needs
([Wolfram MathWorld, Osterwalder–Schrader axioms](https://mathworld.wolfram.com/Osterwalder-SchraderAxioms.html);
[Hamiltonian Renormalisation I, arXiv:1711.05685](https://arxiv.org/pdf/1711.05685)).

**Uniqueness of the spectral measure** — Reed & Simon, *Methods of Modern Mathematical
Physics* Vol. I, Thm VIII.6; Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
Thm 5.8. Both prove that an unbounded self-adjoint operator has a *unique* projection-valued
measure, and both route through either von Neumann's Cayley transform or a Stieltjes-transform
argument on the resolvent. Our chain does the latter, which is why
`bounded_integrals_agree_of_represents` cannot be retyped the way its foot could: the resolvent
apparatus is where the mathematics actually lives. The bounded-transform route we use for the
clamp grade has its own literature — Woronowicz's bounded transform, developed as an
alternative to the Cayley transform for functional calculus and affiliated von Neumann algebras
([arXiv:1508.06772](https://arxiv.org/pdf/1508.06772)) — and it is precisely the route that
avoids the measurable-integrand step approximation the refuted axiom was hired to justify
([Nagoya lecture notes, Ch. 4, spectral theory for self-adjoint operators](https://www.math.nagoya-u.ac.jp/~richard/teaching/s2019/Chap_4.pdf)).

**What formalization revealed here that the textbooks hide.** Reed & Simon and Schmüdgen both
state uniqueness as a single theorem. In Lean it is seven, and they do not all have the same
character: one is a pure consequence of what "represents" means, and six depend on the analytic
machinery. Prose can carry a proof whose first step is free and whose second step is a hundred
pages; a formalization has to say which is which, and it turns out the free step is the one
everybody quotes.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **A hypothesis is a carrier.** The single most consequential thing this session's tooling
  says that no textbook can is: *the axioms a theorem depends on are determined partly by its
  hypotheses' definitions, not only by its proof.* `PVMRepresents` is a `Prop`-valued `def`
  whose body names `integralUnbounded`; quantifying over it injects that closure into the
  theorem's type. There is no prose analogue — on paper, assuming "E represents T" costs
  nothing.
- **"The chain" is not a type-level notion.** The docstrings, the proposal, the audit notes and
  three journals all treat the s711 block as one object. Lean has no such object; it has
  fifteen declarations with fifteen closures. The narrative unit and the soundness unit
  coincided nowhere.
- **`assert_pure_kernel` on a survivor is a different claim from `assert_no_sorry`.** The four
  new guards on the sharp-kernel layer say something the deletion alone could not: not merely
  that the rot was removed, but that what remains was never rotten. A comment saying so goes
  stale; a guard fails the build.

**(b) What was surprising.**

The refuted axiom entered this file through **one seam**, and the seam is a *regularity class*,
not a module boundary: `integralBounded` on a **measurable** integrand versus a **continuous**
one. Everything above the seam — the kernel, its bound, its measurability, the per-level
Bessel estimate — is clean. Everything below it inherited `False`. The physics-facing reason is
almost comic in hindsight: the kernel routed through the measurable calculus only because an
indicator cutoff at zero made it discontinuous, and the cutoff exists to make `e^{-τλ}` bounded
*below the spectrum, where the spectral condition says there is no weight anyway*. s820
dissolved the whole problem by clamping instead of cutting. A soundness defect that has stood
since s711 traces to a formalization convenience at a point where the physics is empty.

And the s797 note that declared the Borel port blocked named its own blocker — "the Laplace
kernel's indicator cutoff is discontinuous" — which is true of the *sharp* kernel and
irrelevant once you clamp. A stated reason nobody had executed, again.

## In plain language

Imagine a long shelf of recipes that everyone in the kitchen refers to as "the sauce chapter",
and one day you discover the oven-temperature table it depends on is wrong — not merely
unverified, but demonstrably wrong, the kind of wrong from which you could "prove" anything.
The obvious move is to bin the whole chapter. What we did first was check every recipe against
the table, and it turned out only seven of the fifteen actually used it. The other eight — the
ingredient list, the measurements, the technique notes — never touched the oven at all, and
three newer recipes elsewhere in the book already cite them. Binning the chapter wholesale
would have destroyed working recipes and left three others pointing at nothing.

So: seven pages out, eight pages kept, and a note stuck to the kept pages saying "these were
checked, they don't use the bad table" — a note that is stapled to the book's index rather
than written in pencil, so if anyone ever changes them, the whole book refuses to close.

Analogy confidence: 82/100

Breaks down where: a recipe that "uses" a wrong table just tastes bad, whereas a theorem
resting on a refuted axiom is worse than bad — it establishes *nothing at all*, because the
same premise proves its own negation. The cooking metaphor has no equivalent of a claim that is
simultaneously derivable and worthless.

## How this connects to the mass gap

Directly, and by removing something rather than adding it. The deleted chain **was** the named
referent road for `Wightman_massGap_implies_OS_massGap` — the sixth-ranked target, 25 logged
attempts, and one of the two strategies formalized for the Clay problem. Since s820 the project
has known that road was resting on a refutation: the estimate "a spectral gap Δ forces the
Euclidean two-point function to decay like `e^{-Δτ}`" was derivable, and derivable from an
inconsistent premise, which is to say it was worth nothing.

As of today the Wightman→Euclidean two-point fragment is warranted end to end and the road
carries the refuted axiom nowhere. `schwingerTwoPointB_decay` proves the same decay estimate
with a strictly *smaller* hypothesis set — the all-sets extension `Eall` and its `hres` tie are
gone from the statement, not merely disclosed in it, so the Banach–Kuratowski/CH vacuity s797
surfaced is gone with them — and its closure is exactly `[propext, Classical.choice,
Quot.sound]`. The remaining distance to the target is what it always was and is now honestly
the *only* thing remaining: the forward-tube analytic continuation.

The It-from-Bit angle is in the shape of the repair rather than its content. What made the
seven deletable was not a better argument about physics but a **measurement of a computation** —
`collectAxioms` over 774,660 declarations, a fact about which programs the kernel had to run to
accept each theorem. The question "is this proof worth anything?" reduced to a finite,
mechanical query over the proof terms. Wheeler's bit, doing bookkeeping on the it.

## What should happen next

1. **`bounded_integrals_agree_of_represents` at the clamp grade**
   (`Analysis/UnboundedOperator/SpectralTheorem.lean:2013` → new clamp-grade home). WHY: it is
   the next link of `prop-2026-08-12-009` and the one that gates the other five — the
   projection-agreement step everything downstream reduces to. STRATEGY: the hard dependency is
   `scalarMeasure_agree_Ico_of_represents`, which derives Ico-agreement of the scalar measures
   from the resolvent identity; restate *that* over `PVMRepresentsC` first, since
   `resolventFun` is continuous and therefore already lives on the axiom-free
   `integralBoundedContinuous` route (`resolventFun_continuous` is the lever s727 named). If
   the resolvent step transfers, `Measure.ext_of_Ico_finite` and everything above it should
   follow mechanically. DIFFICULTY: medium-hard, ~150–250 lines. RISK: the domain equality in
   `PVMRepresentsC` is stated over `clampedIntegralUnbounded`, whose domain characterization
   may not have the lemma the Ico argument needs.

2. **Then the remaining four** (`ib_resolvent_left_inverse`, `resolvent_integralBounded_agree`,
   `scalarMeasure_diag_eq_of_represents`, `proj_eq_of_represents`,
   `norm_tfc_idℂ_eq_of_represents`). WHY: with the resolvent step migrated these are
   downstream. DIFFICULTY: easy-to-medium each once (1) lands; do not start them before it.

3. **`prop-2026-08-08-005`** — the 54-carrier bulk. Gated on 1–2. Do not open early.

4. **The refuted-axiom detector** (`prop-2026-08-12-012`, carried since s822). s826's scoping
   correction still stands and is still unactioned: the load-bearing half is a registry of
   known-refuted axioms plus a closure check flagging **Lean declarations**, with the prose
   sweep second. Note the dependency honestly — this session shrank the prose surface by
   editing nine lines, so the prose half is smaller than s822 measured.

### Previous predictions

- s826 predicted "the deletion is one iteration once approved" — **held**, and it was one
  iteration for both 013 and 007.
- s826 predicted the deletion set was the fifteen declarations it listed — **missed**, by
  eight. See *What worked*.
- s824's `prop-009` note predicted the uniqueness half was "already built, by accident" —
  **partially held**: what was built (`SpectralGeneralCaseAudit.lean` §14–§14d) serves the
  atomic-instance statements, not the resolvent chain the migration actually needs.

### Predictions for next session

- `scalarMeasure_agree_Ico_of_represents` at clamp grade (`SpectralTheorem.lean`): MEDIUM —
  restate over `PVMRepresentsC`, lean on `resolventFun_continuous` to stay on
  `integralBoundedContinuous`; ~120 lines; key risk is the clamped domain characterization.
- `bounded_integrals_agree_of_represents` at clamp grade: MEDIUM-HARD — mechanical once the
  above lands, ~100 lines.

## Open questions

- **Are there other "chains" whose narrative unit hides a clean/contaminated split?** This
  session's finding was that a block described as one arc across four documents was two arcs
  with a sharp seam. The seam here was a *regularity class* (measurable vs continuous
  integrand). Regularity classes are exactly the kind of boundary prose elides. A closure-diff
  sweep — group declarations by file, sort by axiom closure, and flag any file whose members
  split — would answer it mechanically, and would be a natural companion to the refuted-axiom
  detector of `prop-2026-08-12-012`.

- **What is the right bucket for a pure orphan?** `norm_inner_stepApprox_laplaceKernel_le` is
  proved, pure-kernel, and now consumed by nothing. It is not debt, it is not fraud, and it is
  not live. The honest-count framework has five buckets and none of them is "correct but
  unreachable". This is a third sighting of the same absence — s826 filed
  `refuted_axiom_has_no_bucket` and `anonymous_example_is_a_wall` for the same reason.

---

## Sorry status changes

No sorry status changes. This session's work was deletion of warrant-empty declarations, two
new pure-kernel theorems, and bookkeeping on the carrier gate — none of it touched the open
sorry pool.

Scanner: 7 open, 684 done (+0 this session)

Carrier count on the refuted axiom (the number this session actually moved):
**84 → 75** declarations, measured by `#axiom_carriers` over 774,660 declarations.

## Session audit (22 dimensions)

```
**16/22 PASS** | 6 warnings | 0 critical | 0 skipped
PASS: Audit scan, Vacuous declarations, Axiom contagion, Dependency graph,
Signature drift, Full axiom audit, Environment replay (cached), Proof metrics,
Noncomputable audit, Structure fields, Tautology audit, Instance sorrys,
Citation lint, Dashboard YAML, Proof chain, @[nolint] audit

### WARNING: Axiom traces
- all five milestone theorems: no sorryAx | CLEAN

### WARNING: Sorry docs
Docs: 26/32 sorrys documented (81%), 6 missing | Noncomputable: clean

### WARNING: @[csimp] scan
5 compiler-trust declarations (1 @[csimp], 4 @[implemented_by]); native_decide uses: 206

### WARNING: #lint
363 informational findings in 10430 declarations with 19 linters

### WARNING: Import hygiene
369 files, 1593 imports. Nuclear ('import Mathlib'): 46. Heavy (>8): 1. Dupes: 0.

### WARNING: Vacuous axioms
1 structure with 3 bare Prop fields (SheafOfSorriesAgenda, by design)
```

Manual observations. The two-sided `assert_axiom_carriers_confined` gate was exercised twice
this session and behaved exactly as designed both times — it is the reason two deletions could
be done confidently and quickly. Worth noting against the project's recurring finding that
guards measure proxies: this one measures the thing itself (`collectAxioms` closure), which is
why it does not drift. One new import was added (`PhysProof.Util.AssertPureKernel` into
`ClampedIntegral.lean`); the module imports only Lean core, so no cycle risk.

## Files modified

```
 PhysProof.lean                                          |  9 ---
 PhysProof/Physics/QFT/Constructive/WickRotation.lean    | ~200 +/-
 PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean| ~160 +/-
 PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean| 78 ++
```

## Activity log highlights

- `counterexample prop-2026-08-12-013` — statement finding against an approved proposal,
  before executing it: only 7 of its 15 named declarations carry the refuted axiom.
- `discovery refuted_axiom_chain_is_not_uniform` — the contamination seam is a regularity
  class, not a module boundary.
- `milestone prop-2026-08-12-013` — carrier set 84 → 77, OS road clean.
- `pattern template_is_not_a_dependency` — a docstring saying "mirror X's proof" reads to
  every grep exactly like a dependency.
- `milestone prop-2026-08-12-007` — carrier gate 77 → 75.
- `proved clampedIntegralUnbounded_eq_of_representsC` — 4 lines, pure kernel.
- `discovery prop-2026-08-12-009` — the foundational uniqueness step's proof uses no property
  of the integral it names.
- `calibration pexp-824-01` — overdue process metric measured 1.0 → 3.0, IMPROVED.
