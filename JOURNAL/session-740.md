# Session 740 — 2026-07-27 (the operator becomes a projection)

## Goal

Continue the spectral general-case program into **Stage 1c: multiplicativity**
`E(S ∩ U) = E(S)E(U)`. Session 739 constructed the operator `E(S)` for a
bounded self-adjoint `T` and discharged two of the four `BorelPVM` fields
(`E(∅) = 0`, `E(ℝ) = I`); the remaining two both hang on multiplicativity,
which is also what makes `specProj` land in `OrthogonalProjection` rather than
merely in the bounded operators.

The budgeted expectation, carried from s739's journal and CLAUDE.md's Next
Priority, was 400–800 LOC and 1–2 sessions, with the monotone-class step named
as the hard part.

**Outcome:** six commits, +470 code LOC, all sorry-free with axiom closure
exactly `{propext, Classical.choice, Quot.sound}`. Idempotence
`E([c,a])² = E([c,a])` is **proved** on the π-system of closed bounded
intervals — the generating π-system for Borel on ℝ. That is `proj_inter` of
the `BorelPVM` interface at `S = U`. Full build clean throughout: 0 errors in
9207 declarations, 6 linters.

Zero sorrys closed. As in s739, none of this work was sorry-shaped — it is
charter build-queue construction (new declarations on the Layer-1 road), and
the seven FATIGUED ranked walls stayed in rotation without being re-swung at.

## What we proved

### §10.1 — the three Stage-1c bricks

Reading the target backwards rather than attacking it forwards produced the
decomposition the whole session ran on:

- idempotence, for a self-adjoint operator, is `‖E(S)x‖² = ⟨x, E(S)x⟩`;
- `‖v‖² = μ_v(ℝ)` was already proved in s739 (`diagMeasure_univ`), so the real
  target is the **density law** `μ_{E(S)x} = 1_S · μ_x`;
- and that has a continuous-grade ancestor, `μ_{f(T)x} = f² · μ_x`, needing no
  monotone class at all.

| theorem | statement |
|---|---|
| `formIntegral_mul` | multiplying the test symbol on the left = moving `f(T)` onto the left state |
| `diagMeasure_integral_cfc` | the density law, tested — `∫ g dμ_{f(T)x} = ∫ f²g dμ_x` |
| `norm_cfcApply_sq_eq_integral` | **`‖f(T)x‖² = ∫ f² dμ_x`** (with the cutoff) |

### §10.2 — `E(S)` is the weak limit of the continuous calculus

`spectralForm` is a polarization of four diagonal *masses*; `formIntegral` is
the same polarization of four diagonal *integrals*. Dominated convergence on
each of the four finite measures therefore transports any uniformly-bounded
continuous approximation of `1_S` straight through:
`tendsto_diagMeasure_integral` → `tendsto_formIntegral_spectralForm` →
`tendsto_inner_cfc_specProj`, i.e. `fₙ(T) → E(S)` weakly. All three first
build.

### §10.3 — the π-system base case, unconditionally

§10.2 takes the approximating sequence as a hypothesis, and for a general
Borel `S` none exists. For a closed bounded interval Urysohn builds one — the
same lemma the file already used for the spectral cutoff. Pointwise
convergence is immediate in both directions and pleasingly asymmetric in *how*:
on the interval every term is already `1` (a constant sequence); off it every
term is *eventually* `0`, because the `1/(n+1)`-fattening eventually excludes
the point. `tendsto_inner_cfc_specProj_Icc` has no hypotheses left standing.

### §10.4 — the cutoff is harmless, and the norms converge

`integral_indicator_mul_cutoff : ∫ 1_S·χ dμ_v = μ_v(S)`, because `μ_v` vanishes
off the ball where `χ ≡ 1`. §10.1's isometry carries that cutoff for
integrability reasons the limit does not care about; this is what lets the
limit forget it. Then `tendsto_norm_cfc_sq_Icc : ‖gₙ(T)x‖² → μ_x([c,a])`.

### §10.5 — idempotence

```lean
theorem specProj_idem_Icc (c a : ℝ) :
    (specProj T (Set.Icc c a)).comp (specProj T (Set.Icc c a))
      = specProj T (Set.Icc c a)
```

The operator this file *constructs* — out of nothing but the numbers
`re⟨v, f(T)v⟩` and Riesz–Markov — is a genuine orthogonal projection at every
closed bounded interval.

## What we advanced but didn't complete

**Stage 1c is not closed, and the module says so.** Still open: the Dynkin
extension from the π-system to all Borel sets; the *mixed* law
`E(S ∩ U) = E(S)E(U)` for `S ≠ U`; σ-additivity in the strong topology; and
the dyadic tie `stepApprox → T`. No supersession of `spectralPVM_exists_axiom`
is claimed and the `assert_uses_axiom_matching` control pair remains withheld —
as it has since s739, by design.

Worth being precise about the shape of what remains. Idempotence at `S = U` is
the *easy* diagonal case, because the trick that closes it — `1_S² = 1_S` — is
unavailable when `S ≠ U`. The mixed law needs `1_S · 1_U = 1_{S∩U}`, which is
true but no longer collapses a square; it will need the product of two
*different* approximating families and therefore a genuine two-family version
of §10.5's nesting. I expect that to work and have not checked it.

## What worked / what didn't

- **Worked — reading the target backwards.** The session's whole shape came
  from asking "what does idempotence *reduce to*" rather than "how do I prove
  idempotence". Three reductions later it was `cfc_mul` twice plus `ring`, and
  the monotone class had moved from the foundation to a single named step at
  the end. This cost about twenty minutes of not typing.
- **Worked — the range-check discipline from `pexp-740-01`.** Every migration
  after the first asserted `b > a` and a minimum line count before touching the
  destination, and printed what it moved. It caught nothing, which is the
  point: the one migration that *did* silently return an empty range was the
  one before the rule existed.
- **Didn't work — `set S := Set.Icc c a` inside a DCT proof.** The abbreviation
  made the local hypotheses read `S.indicator` while the imported lemmas
  produced `(Icc c a).indicator`, so `simp only [hsq]` silently failed to fire
  and the error surfaced as a type mismatch three lines later. Removing the
  `set` fixed it outright. Local abbreviations are a liability wherever the
  goal has to match an external lemma's syntactic form.
- **Didn't work — guessing Mathlib names, again.** `measure_zero_iff_ae_notMem`
  (real name `compl_mem_ae_iff`), `integrableOn_const_iff.mpr` (the direct
  `integrableOn_const` exists), `LinearMap.ext_inner_map` (it is at top level,
  not in the namespace). Three of the session's build failures. This is the
  same failure mode as s739's, unchanged in frequency, which is itself the
  finding: the habit did not transfer across one session.
- **Rejected — the Cauchy estimate over a joint limit.** §10.4 named it as the
  honest remaining step and I wrote that into a commit message. An hour later
  it turned out to be avoidable entirely. The commit stands as written; the
  next one says why it was wrong.

## Proof patterns discovered

- **When a joint limit blocks you, look for two nested single limits.** The
  precondition is an identity *bilinear in the two indices* — here
  `re⟨gₙ(T)x, gₘ(T)x⟩ = ∫ gₙgₘ dμ_x` — so each variable can be sent to its
  limit independently. Freeze `n`, run `m`, then release `n`. Two ordinary DCT
  applications replace one product-filter argument.
- **A square that an indicator makes invisible.** §10.1's density law carries
  `f²`, which looks like an obstruction to reaching `1_S`. It is the opposite:
  at an indicator `f · f = f`, so the square is exactly what makes the
  continuous statement degenerate into the projection statement. When a
  continuous-grade lemma is *stronger* than the discrete one you want, check
  whether the excess collapses at the point of interest before weakening it.
- **Urysohn as an approximation engine, not just a cutoff.** The same
  `exists_continuousMap_one_of_isCompact_subset_isOpen` that builds a single
  spectral cutoff builds a whole convergent family, by shrinking the open set.
  No explicit trapezoid, no piecewise-linear construction, no continuity proof.
- **Prove the bound through the interface, not the construction.**
  `LinearMap.mkContinuous_norm_le` could not be applied because unification
  cannot see through a `def` to the underlying `mkContinuous`;
  `ContinuousLinearMap.opNorm_le_bound` needs no internals at all. (Carried
  from s739 and reused twice today.)

## Difficulty calibration

Per declaration, predicted against actual:

- `norm_cfcApply_sq_eq_integral`: rated medium, actually easy — reason: expected
  a `withDensity` finiteness argument; stating it against a test symbol and
  keeping the cutoff removed both the finiteness and the integrability side
  conditions, and it fell out of the density law in four lines.
- `intervalApprox_eventually_zero`: rated easy, actually medium — reason: the
  arithmetic (`1/(n+1) < d` from `N > 1/d`) is trivial on paper and took three
  attempts in Lean; my first two `hd` proofs over-engineered the case split
  through `lt_or_gt_of_ne` when `by_cases h : t < c` was the whole thing.
- `tendsto_norm_cfc_sq_Icc`: rated easy, actually medium — reason: not the
  measure theory, which was one `tendsto_integral_of_dominated_convergence`,
  but the `set`-abbreviation mismatch described above plus a three-factor
  product bound that `nlinarith` would not take without explicit `mul_nonneg`
  and `mul_le_one₀` hints.
- `specProj_idem_Icc`: rated hard, actually medium — reason: budgeted for the
  Cauchy/joint-limit argument; the nested-single-limits route made the
  mathematics routine, and the residual work was coercion bookkeeping
  (`⟨v,v⟩ : ℂ` versus `‖v‖² : ℝ`) rather than analysis.
- `re_inner_cfc_cfc`: rated trivial, actually fiddly — reason: `(f * g) t`
  versus `f t * g t` needed an explicit `cfcApply_congr` bridge in the middle
  of a rewrite chain; the mathematics is one line.

**Session-level.** Predicted 400–800 LOC over 1–2 sessions for all of Stage 1c;
actual 470 LOC in one session for the diagonal case, with the mixed law,
Dynkin, σ-additivity and the tie still outstanding. So the *estimate* was
roughly right and the *partition* was wrong: I expected the monotone class to
be most of the cost and it turned out to be all of the remainder.

**Pricing test (bank §6), running total.** Stage 1 now stands at ~1,518 LOC
across three sessions (503 + 545 + 470) against (i) 1,200–1,800 / (ii)
700–1,100 — already past the (ii) ceiling, tracking **(i)**, consistent with
s739's reading and with the bank's expectation for a mathematical-kind stage.

**Risk term.** Fourth consecutive miss. The pre-registered Stage-1 risk was the
RMK API shape; today's four build failures were three Mathlib name guesses and
one local-abbreviation mismatch. Nothing mathematical resisted.

## Literature

**Spectral theorem, projection-valued form** — Reed & Simon, *Methods of Modern
Mathematical Physics I*, Thm VII.7–VII.8; Rudin, *Functional Analysis*, Thm
12.23; Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Ch. 4–5.
The classical route to idempotence goes through the bounded Borel functional
calculus: extend `f ↦ f(T)` from `C(σ(T))` to bounded Borel functions by a
monotone-class argument, then read off `1_S(T)² = 1_S(T)` from
`1_S² = 1_S` inside the calculus. **Our proof differs in what it extends.** We
never build the Borel calculus. We extend the *pairing* `⟨x, f(T)y⟩` to
indicators by dominated convergence on four positive measures, and recover
idempotence from the resulting numerical identity plus complex polarization.
What formalization revealed: the two routes need genuinely different
infrastructure, and the one the textbooks take is the more expensive one in
Lean, because "extend a homomorphism to a larger function algebra" is a
construction with algebraic obligations while "pass to the limit in four
integrals" is four applications of a lemma Mathlib already has.

**Jordan–von Neumann polarization for complex operators** — the step
`(∀ x, ⟪Tx, x⟫ = 0) → T = 0` on a *complex* inner-product space, which needs no
self-adjointness (unlike the real case). Mathlib's `ext_inner_map`
(`Analysis/InnerProductSpace/LinearMap.lean`, top-level, not namespaced) is the
form we used. Standard reference: Halmos, *A Hilbert Space Problem Book*, Prob.
209. What formalization revealed: this is where the complex scalars earn their
keep. Over ℝ the same argument requires knowing `E² − E` is self-adjoint first;
over ℂ the quadratic form determines the operator outright, so the final step
is one lemma application instead of a symmetry argument.

**Dominated convergence** — Lebesgue (1908). Used four times today, always in
the same shape: a uniformly bounded sequence of continuous functions converging
pointwise to an indicator, integrated against a finite Borel measure. Mathlib's
`tendsto_integral_of_dominated_convergence` took the constant-1 dominator each
time. What formalization revealed: the *finiteness* of `μ_v` — proved in s738
via the spectral-ball support argument — is doing all the work here. Every one
of these four applications would fail for a σ-finite measure, and the textbook
statements do not flag it because they work on `σ(T)`, which is compact by
fiat. Our `μ_v` lives on all of ℝ and is finite for a reason we had to prove.

**Urysohn's lemma, locally compact form** — Urysohn (1925). Mathlib's
`exists_continuousMap_one_of_isCompact_subset_isOpen` gives a `[0,1]`-valued
continuous function that is `1` on a compact set and compactly supported inside
a given open superset. Used for the spectral cutoff in s738 and, today, for the
whole approximating family. What formalization revealed: shrinking the *open*
set through a sequence turns one Urysohn function into a convergent family for
free — the approximation is a corollary of the separation axiom, not a separate
construction. Textbooks write down an explicit trapezoid because it is concrete,
not because it is necessary.

**Riesz–Markov–Kakutani** — as in s739; the pinned `RealRMK.rieszMeasure` is
positive-functional-only, which continues to be a feature rather than a
limitation (see s739's journal, Formalization insight 1).

## Formalization insights

**1. The textbook's hard step and Lean's hard step were different steps.**
Every account of the spectral theorem treats the extension from continuous to
Borel functions as the technical heart. In Lean it was not: the four DCT
applications are each about eight lines. What cost real time was coercion
bookkeeping — `(f * g) t` versus `f t * g t`, `⟨v,v⟩ : ℂ` versus `‖v‖² : ℝ`,
`S.indicator` versus `(Icc c a).indicator`. The difficulty gradient of a
formalization is not the difficulty gradient of the mathematics, and estimating
one from the other is how the session budget went wrong in *partition* even
though it was right in *total*.

**2. A commit message that was wrong within the hour.** §10.4's message states
that the remaining step is a Cauchy estimate over a joint limit. §10.5 shows it
is not. I left §10.4's message standing rather than rewriting history, and said
so in §10.5's. The honest record of a search includes the turns that were
abandoned — but this is the second time in two sessions that I have written a
confident forward-looking claim into a permanent artifact and been wrong within
the day, and the pattern is worth naming: *forward claims in commit messages
age faster than the code they describe.*

**3. `Iff.rfl` yesterday, `ext_inner_map` today — the kernel keeps telling me
where the content is.** Yesterday's finding was a theorem that closed by
`Iff.rfl` because the operator was never in the statement. Today's closing move
was one lemma application because complex polarization does the work real
polarization cannot. In both cases the *length* of the final step was the
signal: a one-line close means the content moved somewhere else, and it is
worth asking where before believing the result is cheap.

**4. Local abbreviations are a liability at the boundary.** `set S := Set.Icc c
a` made the proof read better and made it fail. The failure surfaced two
tactics downstream as a type mismatch, not at the `set`. Anywhere a goal must
match an imported lemma's syntactic form, the abbreviation is working against
the matcher.

## In plain language

A quantum observable — energy, say — is described by an operator. The question
"is the energy between 3 and 5?" ought to have an answer built into that
operator: a *filter* that keeps the part of a state lying in that band and
discards the rest. The spectral theorem says those filters exist. For most of
this project's history they were simply *assumed* to exist, by an axiom.

Session 739 built them. This session proved they are genuinely filters.

The distinguishing property of a filter, as opposed to a dimmer switch, is that
using it twice does exactly what using it once does — once you have removed
everything outside the band, removing it again changes nothing. That is what
`E² = E` says, and it is now proved for every plain frequency band.

The proof never opens the operator. It only ever feeds it smooth test tones and
records one number per tone. The whole argument is about what happens when you
feed it tones that get closer and closer to a sharp on/off band — and the step
that closes it is almost embarrassingly small: an on/off switch flipped twice is
an on/off switch flipped once.

Analogy confidence: 89/100

Breaks down where: "filter" suggests something acting on a signal in time,
whereas `E(S)` acts on a state vector and the "band" is a range of possible
measurement outcomes, not of frequencies. And the filters are built only for
*measurable* bands — the "any band you like" reading is exactly the
over-quantification the Borel grade exists to repair.

## How this connects to the mass gap

The Clay statement is about the *spectrum* of the energy operator: that there
is a gap above the ground state. Spectral projections are precisely the objects
that measure spectrum — `E([0, Δ)) = 0` and `E([Δ, ∞)) ≠ 0` is what "mass gap
Δ" means. Until this session the projections on that road were carried by
`spectralPVM_exists_axiom`, an axiom the s733 recon showed is not provable in
ZFC as quantified.

The charter names Layer 1 — the unbounded-operator spectral theorem — as the
highest-leverage item in the entire build queue, because Layers 9–11 (Wightman,
Osterwalder–Schrader, OS reconstruction) all stand on it. This session moved
the bounded case from "the operator exists and is positive" to "the operator is
a projection", which is the property the whole downstream stack actually uses.

There is also the s739 finding to hold alongside it. Yesterday's triage showed
that `SpectralMeasure`'s operator parameter is decorative, so `hasMassGap` is
currently a statement about whatever PVM a `WightmanTheory` happens to carry
rather than about the energy operator's spectrum. Today's work builds the
object that a `represents` field would tie to the operator. The two threads
converge: `prop-2026-07-27-001` asks for the field, and this construction is
what would make the field satisfiable by something other than an assumption.

## What should happen next

1. **The mixed law `E(S ∩ U) = E(S)E(U)` for `S ≠ U`.** The §10.5 nesting
   should generalize: run two *different* approximating families through the
   same two-single-limits structure, using `1_S · 1_U = 1_{S∩U}` where §10.5
   used `1_S² = 1_S`. Estimate 150–250 LOC. This is the natural next brick and
   I expect it to work.
2. **Dynkin from the interval π-system to all Borel sets.** With the mixed law
   in hand on intervals, the set of `S` satisfying the density law should be a
   λ-system; `MeasurableSpace.induction_on_inter` or
   `MeasureTheory.ext_of_generate_finite` is the tool. This is where
   σ-additivity in the strong topology should also fall out, since orthogonality
   of the projections gives Pythagoras.
3. **Then, and only then, the dyadic tie** `stepApprox → T` and the
   `assert_uses_axiom_matching` control pair. Supersession of
   `spectralPVM_exists_axiom` is claimed at that point and not before.
4. **Mischa — seven open proposals.** `prop-2026-07-05-002` is at its 30-day
   horizon. `prop-2026-07-23-002` and `prop-2026-07-27-001` turn on the same
   `represents`-field design and should be decided together. `prop-2026-07-24-001`'s
   precondition was met in s739 (all-sets lint NEW = 0).
5. **Operational, and real:** the `session-loop.sh resume` background task was
   killed externally twice at s739→s740, both times around ten minutes. The
   second kill landed *after* the warm-end had fully completed, so the cycle was
   finished surgically (`start-session.sh --warm` alone). If this recurs, the
   loop may not be drivable end-to-end from a single agent session without that
   intervention.

**Prediction (calibration hook):** the mixed law lands in ≤ 1 session and the
Dynkin step in ≤ 2. Given that the risk-term prediction has now missed four
times running, the honest form is: I do not know where this will hurt, and the
last three times I named a hard step in advance it turned out to be cheap and
something unnamed turned out to be the cost.

## Open questions

- **Does the two-single-limits trick generalize past bilinearity?** It worked
  because `⟨gₙ(T)x, gₘ(T)x⟩` is an integral of `gₙ · gₘ`, separately continuous
  in each index. I do not know how much weaker that can be made before the
  freeze-one-release-the-other structure stops closing.
- **Is there a reason the textbooks build the Borel calculus first?** Our route
  avoids it and reaches idempotence. Either the calculus is needed for something
  downstream that I have not hit yet (the tie? σ-additivity?), or it is a
  historical convention. I have not established which, and the answer changes
  how much more of Layer 1 there is.

## Sorry status changes

None. Open 8, done 682, ready 7, stuck 0 — unchanged from session start and
from s739. All six commits are new declarations on the charter build-queue road,
not closures of open markers.

## Session audit (22 dimensions)

Full `lake build` after every commit; final state **0 errors in 9207
declarations** (plus 11521 auto-generated), 6 linters, all passing. Module is
root-reachable from `PhysProof.lean:132`.

`#print axioms` verified on `specProj_idem_Icc`, `norm_specProj_sq_Icc`,
`tendsto_norm_cfc_sq_Icc`, `integral_indicator_mul_cutoff`,
`tendsto_inner_cfc_specProj_Icc`, `intervalApprox_tendsto`,
`tendsto_inner_cfc_specProj`, `tendsto_formIntegral_spectralForm`,
`norm_cfcApply_sq_eq_integral`, `diagMeasure_integral_cfc`, `formIntegral_mul` —
every one `[propext, Classical.choice, Quot.sound]`.

58 `assert_no_sorry` certificates in the module (up from 42 at session start).

SVG smoke: `session-740.svg` and `session-740.mobile.svg` clean under
`--strict --require-twin --require-sketch`.

## Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean  +470 LOC  (§10.1-§10.5)
JOURNAL/session-740.svg, session-740.mobile.svg                 new
heartbeats.md                                                   heartbeat 466
.process-experiments.jsonl                                      pexp-740-01
```

Commits: `7e1822ad4` (§10.1), `01bbcfcaf` (heartbeat + pexp), `ab286d5a9`
(§10.2), `ba2932f5f` (§10.3), `e47abc0bf` (§10.4), `e2ae9d492` (§10.5).

## Activity log highlights

- `strategy` — objective: Stage 1c, with the backwards-reading decomposition
  stated before any code.
- `proved` — §10.1 bricks; the isometry identity `‖f(T)x‖² = ∫ f² dμ_x`.
- `discovery` — §10.2: `fₙ(T) → E(S)` weakly, first build, with the
  hypothesis-not-construction caveat stated.
- `proved` — §10.3: the π-system base case, unconditional.
- `insight` — the scoping call: hard half versus cheap half, taking the cheap
  one first.
- `proved` — §10.4, with the honest limit ("this does NOT yet give
  `‖E(S)x‖² = μ_x(S)`") stated in the emission itself.
- `strategy` — the route change: the double limit is avoidable.
- `milestone` — `E([c,a])² = E([c,a])`.
- `pattern` — when a joint limit blocks you, look for two nested single limits.
- `explain` / `connection` — what a spectral projection is, and why it sits on
  the Yang-Mills road.
