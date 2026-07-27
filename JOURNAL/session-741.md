# Session 741 — 2026-07-27 (two filters compose into one)

## Goal

Take my own s740 prediction as the session target: the **mixed law**
`E(S ∩ U) = E(S)E(U)` for `S ≠ U`, predicted at "≤ 1 session, 150–250 LOC,
expected to work". Session 740 closed only the diagonal case `S = U`, where the
trick was `1_S² = 1_S`; for distinct sets that collapse is unavailable.

**Outcome:** the mixed law is **proved** — `specProj_inter_Icc`, `proj_inter`
of the `BorelPVM` interface in full, on the π-system of closed bounded
intervals that generates Borel. Three commits, +213 code LOC, sorry-free, axiom
closure exactly `{propext, Classical.choice, Quot.sound}`. Full build clean: 0
errors in 9218 declarations, 6 linters. The prediction landed: 166 LOC for the
law itself, well under a session, no wall — the first forward prediction to come
in cleanly in several sessions.

Also landed the two λ-system ingredients (§10.7) the Dynkin extension will
consume, and corrected a wrong diagnosis I had written into a permanent log.

Zero sorrys closed; as in s739 and s740, the work is charter build-queue
construction, not sorry-shaped. The seven FATIGUED ranked walls stayed in
rotation untouched.

## What we proved

### §10.6 — the mixed law

The enabling refactor came first. §10.2's transport hard-wired its limit to an
indicator, and the two-family argument feeds it products of a *test symbol* with
an *indicator* — neither continuous nor an indicator. `formIntegralOf` states
the polarization for an arbitrary measurable symbol, making both steps instances
of one lemma. A small honesty dividend: the boundedness and measurability
hypotheses I first put on the *limit* turned out unnecessary, since dominated
convergence needs them only on the sequence.

Then the s740 nesting runs unchanged with `h` in place of the second `g`:

| step | statement |
|---|---|
| 1 | `⟨gₙ(T)x, hₘ(T)y⟩ = ∫ gₙ·hₘ dμ_{x,y}` — `inner_cfc_mul_split` + the §10 bridge |
| 2 | fix `n`, `m → ∞`: `⟨gₙ(T)x, E(U)y⟩ = ∫ gₙ·1_U dμ_{x,y}` |
| 3 | release `n`: `⟨E(S)x, E(U)y⟩ = ∫ 1_S·1_U = ∫ 1_{S∩U} = ⟨x, E(S∩U)y⟩` |

Self-adjointness turns that into the operator identity
`specProj_inter_Icc : E(S ∩ U) = E(S) ∘ E(U)`. `specProj_idem_Icc` (s740) is now
its special case at `S = U`; kept, because its proof is the shorter one and it
is what motivated this one.

### §10.7 — the two λ-system ingredients

- `specProj_compl : E(Sᶜ) = I − E(S)` — nearly free from s739's finite
  additivity on `S ⊔ Sᶜ = ℝ` plus `E(ℝ) = I`.
- `diagMass_iUnion` and `polarRe_iUnion` — σ-additivity of the masses and of the
  polarization kernel on a disjoint measurable family.

### The correction

I had written into `.session-loop-stops.log` that `session-loop.sh resume` was
"killed externally, twice". That was wrong. The s740→s741 cycle ran the same
script end-to-end. The variable was the launch method: harness-*tracked*
background tasks are reaped near the ten-minute mark; a plain shell `&`
detached process is not tracked and survives. All three "kills" were of the
tracking wrapper, and at s740 the resume itself kept running and finished
*while I was reporting it stopped*. Appended as a correction rather than edited
over the original.

## What we advanced but didn't complete

**Stage 1c is still not closed**, and the module says so. Remaining: the Dynkin
extension from the interval π-system to all Borel sets; σ-additivity of the
*projections* in the strong topology (as opposed to the masses, now in hand);
and the dyadic tie `stepApprox → T`. No supersession of
`spectralPVM_exists_axiom` is claimed and the `assert_uses_axiom_matching`
control pair remains withheld, as it has since s739.

The Dynkin step is now genuinely the next thing rather than a distant one: the
π-system case is proved, the λ-system is closed under complement and countable
disjoint union, and `MeasurableSpace.induction_on_inter` is the tool. What I have
not checked is whether the good-set collection needs `U` fixed measurable
throughout (I believe it does, giving a two-stage induction) — that is the
first thing to establish next session, not a detail.

## What worked / what didn't

- **Worked — taking my own prediction as the target.** s740's journal named this
  brick, its size, and its method. Starting from that rather than re-deriving
  the plan cost nothing and made the session a calibration measurement as well
  as a build.
- **Worked — generalizing the limit target before attempting the proof.** The
  first thing I wrote was `formIntegralOf`, not the mixed law. Recognizing that
  §10.2's indicator-shaped limit was the actual obstruction — rather than
  discovering it three failed proofs later — is the whole reason this took one
  pass.
- **Didn't work — `rw` through a `calc` step involving `⇑(f * g)` versus
  `fun t => f t * g t`.** `inner_cfc_mul_split` produces the lambda form and
  `formIntegral_eq_inner` consumes the coerced form; a single `rw` chain could
  not bridge them. A `calc` with an explicit `congrArg (fun φ => …) hmul` step
  did. Third session running that the `C_c` coercion has cost a build.
- **Didn't work — `Pairwise (Disjoint on f)` without `open Function`.** The
  `BorelPVM` module writes it that way and I copied the surface syntax without
  the surrounding opens. One-line fix, but a reminder that copied notation
  carries invisible context.
- **Rejected — proving summability from a general Mathlib criterion.** The
  masses are summable for a reason specific to this construction: every finite
  partial sum is the mass of a sub-union, hence bounded by `μ_v(ℝ) = ‖v‖²`. The
  s739 total-mass lemma, proved to establish *finiteness*, turned out to be the
  summability bound. Reaching for a general criterion would have missed that the
  answer was already in the file.

## Proof patterns discovered

- **Generalize the limit target before generalizing the argument.** The
  two-family version of a one-family limit argument usually fails not because
  the argument breaks but because the *limit object* was stated too narrowly.
  §10.2's transport was correct and unusable; `formIntegralOf` made it reusable
  without touching a line of the proof.
- **Hypotheses on the limit are usually the sequence's.** My first
  `tendsto_formIntegralOf` carried boundedness and measurability of `φ`. Neither
  was used: dominated convergence constrains the *sequence*, and the limit
  inherits what it needs. Worth checking on every DCT-shaped lemma.
- **A finiteness lemma is often a summability lemma.** `μ_v(ℝ) = ‖v‖²` was
  proved in s739 to make `diagMeasure` a finite measure. It is also exactly the
  uniform bound on partial sums that makes the masses summable. When a
  nonnegative family needs summability, look for an existing total-mass bound
  before reaching for a criterion.

## Difficulty calibration

- `formIntegralOf` + `tendsto_formIntegralOf`: rated medium, actually easy —
  reason: expected to re-derive §10.2's four-measure argument; it transplanted
  verbatim, and the only change was replacing `C_c` continuity with a
  measurability hypothesis.
- `inner_cfc_specProj_mixed` (step A): rated easy, actually medium — reason: the
  mathematics is one nesting, but the `⇑(f * g)` versus `fun t => f t * g t`
  mismatch forced a four-step `calc` with an explicit `congrArg` where I had
  written a two-line `rw`.
- `inner_specProj_mixed` (step B) and `specProj_inter_Icc`: rated medium,
  actually easy — reason: with step A in hand and `tendsto_inner_cfc_specProj_left`
  already proved in s740, both were direct; the operator statement is three
  rewrites.
- `polarRe_iUnion`: rated easy, actually medium — reason: I budgeted for
  σ-additivity and the cost was summability. The partial-sum bound needed
  `measure_biUnion_finset` and an `ENNReal.toReal_sum` round trip that was not
  in the plan.
- `specProj_compl`: rated trivial, actually trivial — two lines.

**Session-level.** Predicted (in s740's journal) ≤ 1 session and 150–250 LOC for
the mixed law. Actual 166 LOC, well under a session. **Prediction hit.** This is
the first forward-looking claim to land cleanly after four consecutive
risk-term misses, and I want to record *why* it differed: it was a prediction
about a brick whose method I had already executed once, not about where an
unexplored argument would hurt. Predictions of the first kind have been
reliable; predictions of the second kind have not.

**Pricing test (bank §6).** Stage 1 now stands at ~1,731 LOC across four
sessions (503 + 545 + 470 + 213) against (i) 1,200–1,800 / (ii) 700–1,100. Still
inside the (i) band, well past (ii), consistent with every prior reading.

## Literature

**Multiplicativity of spectral projections** — Reed & Simon,
*Methods of Modern Mathematical Physics I*, Thm VII.8 (the PVM properties);
Rudin, *Functional Analysis*, Thm 12.17–12.23; Conway,
*A Course in Functional Analysis*, IX.1–IX.2. The standard derivation obtains
`E(S)E(U) = E(S ∩ U)` as a corollary of the Borel functional calculus being a
`*`-homomorphism: once `f ↦ f(T)` is multiplicative on bounded Borel functions,
`1_S · 1_U = 1_{S∩U}` gives the result immediately. **Our route reverses the
dependency.** We never build the Borel calculus; we prove multiplicativity of
the *projections* directly by a two-family limit, and the calculus-level
statement would be a corollary rather than a premise. What formalization
revealed: the textbook order is the more expensive one in Lean, because
"multiplicative homomorphism on a function algebra" carries algebraic
obligations at every extension step, whereas "two nested applications of
dominated convergence" carries none.

**Dynkin's π-λ theorem** — Dynkin (1961); Mathlib's
`MeasurableSpace.induction_on_inter`. The π-system of closed bounded intervals
generates the Borel σ-algebra on `ℝ`, which is why §10.3's base case is the
right base case. What formalization revealed (prospectively, since the step is
not yet taken): the λ-system conditions are stated on *sets*, but what we
actually have are identities about *operators indexed by* sets, so the good-set
collection has to be phrased as a predicate on `S` with `U`, `x`, `y` fixed —
and that fixing is a modelling decision the informal statement never has to
make.

**Summability from uniformly bounded partial sums** — the elementary fact that
a nonnegative sequence with partial sums bounded above is summable
(`summable_of_sum_le`). Standard in any measure-theory text as a step inside
countable additivity, rarely named. What formalization revealed: it is the place
where s739's total-mass lemma `μ_v(ℝ) = ‖v‖²` earns a second keep. That lemma
was proved to establish `IsFiniteMeasure`; it turns out to be the uniform bound.
A result proved for a typeclass instance became the analytic content of a
different theorem two sessions later.

**Jordan–von Neumann / `ext_inner_left`** — as in s740; the complex-scalar
polarization that turns an identity of pairings into an identity of operators
without a self-adjointness hypothesis.

## Formalization insights

**1. The obstruction was in a type, not in an argument.** The mixed law "should"
have been the s740 argument with `h` for the second `g`. It was — but only after
`formIntegralOf` existed, because the old transport could only *land* on an
indicator and the intermediate object is a product of a test symbol with an
indicator. The mathematics never changed. What changed was how narrowly the
previous session had typed its own conclusion. There is a general lesson about
writing lemmas whose conclusions are as general as their proofs.

**2. Unused hypotheses are a signal, not noise.** `tendsto_formIntegralOf` was
first stated with `‖φ t‖ ≤ 1` and `Measurable φ`. Lean's unused-variable
warnings flagged both. Rather than deleting them silently I checked *why* they
were unused, and the answer — DCT constrains the sequence, not the limit — is a
fact worth carrying. This is the second session running where a linter warning
about an unused binder pointed at real structure (s740's
`diagMeasure_integral_congr_ball` had two unused `Integrable` arguments for the
same kind of reason).

**3. I published a wrong diagnosis and had to correct it in public.** The
loop-kill entry in `.session-loop-stops.log` blamed the resume script. It was
the harness's task tracker reaping my monitoring wrapper. I appended a
correction rather than editing the original, because the log is the project's
record of what it believed at the time. But the honest reading is that I
reported a mechanism I had not isolated: I observed three failures, found a
shared surface feature, and wrote it down as a cause. The distinguishing
experiment — same script, different launch method — was cheap and I did not run
it before writing.

**4. Three sessions, three coercion costs, same coercion.** `⇑(f * g)` versus
`fun t => f t * g t` has now cost a build in s739, s740 and s741. Each time the
fix was local and each time I did not generalize it. The right move is a
`@[simp]` bridging lemma in the module; noting it here so the fourth occurrence
is the one that gets fixed rather than worked around.

## In plain language

Yesterday we showed that a band filter used twice does what it does once — that
is what makes it a filter rather than a dimmer.

Today: two *different* band filters, applied one after the other, do exactly
what the single filter for the *overlap* of their two bands does. That is what
makes a collection of filters an instrument rather than a drawer of unrelated
parts. Ask "is the energy in band A?" and then "is it in band B?", and you have
asked "is it in both?" — and the machine agrees.

The proof is yesterday's trick run with two different approximating families
instead of one used twice. Yesterday leaned on a fact about a single switch:
flipping it twice is flipping it once. Today leans on the fact about two
switches: doing both is the switch for the overlap. The first fact removes a
square from an equation; the second does not, which is exactly why the argument
had to be rebuilt rather than reused.

Analogy confidence: 88/100

Breaks down where: "one after the other" suggests order matters, and part of
what is being proved is that it does not — `E(S)E(U)` and `E(U)E(S)` are both
`E(S ∩ U)`, so the filters commute. And as always, the bands are ranges of
possible measurement outcomes, not frequencies, and only *measurable* bands have
filters.

## How this connects to the mass gap

`E([0, Δ)) = 0` and `E([Δ, ∞)) ≠ 0` is what "mass gap Δ" says. Those are
statements about a family of projections, and a family of projections is only
usable if it multiplies correctly — otherwise "the spectrum avoids `(0, Δ)`"
does not compose with "the spectrum meets `[Δ, ∞)`" into a statement about one
operator. `proj_inter` is the `BorelPVM` field that makes the family coherent,
and it is now proved on the generating π-system.

The charter's Layer 1 is the highest-leverage item in the build queue because
Layers 9–11 stand on it. Four sessions ago the bounded spectral projections on
this road were carried by an axiom that the s733 recon showed is not provable in
ZFC as quantified. They are now constructed, self-adjoint, positive, idempotent,
and multiplicative — on intervals. What remains between here and the Layer-1
statement is the Dynkin extension, strong σ-additivity, and the tie.

## What should happen next

1. **The Dynkin extension.** `MeasurableSpace.induction_on_inter` over the
   interval π-system, with the good-set predicate phrased for fixed measurable
   `U` and fixed `x, y`. §10.7 supplies both λ-system closure properties. First
   thing to settle: whether this needs a two-stage induction (extend in `S` with
   `U` an interval, then extend in `U`). Estimate 150–300 LOC.
2. **σ-additivity of the projections in the strong topology.** Distinct from
   §10.7's σ-additivity of the *masses*. With multiplicativity in hand the
   projections onto disjoint sets have orthogonal ranges, so Pythagoras should
   give strong convergence of the partial sums from the mass-level convergence
   already proved.
3. **Then the dyadic tie** `stepApprox → T`, and only then the
   `assert_uses_axiom_matching` control pair and the supersession claim.
4. **Mischa — seven open proposals**, unchanged from s739/s740.
   `prop-2026-07-05-002` is at its 30-day horizon; `prop-2026-07-23-002` and
   `prop-2026-07-27-001` turn on the same `represents`-field design and should
   be decided together.
5. **A `@[simp]` bridge for the `C_c` product coercion**, per Formalization
   insight 4. Cheap, and it has now cost three sessions a build each.

**Prediction (calibration hook):** the Dynkin step lands in ≤ 1 session *if* the
single-stage induction works, and ≤ 2 if it needs the two-stage form. Stated in
that conditional shape deliberately — s740's journal observed that my
predictions about already-executed methods hold and my predictions about
unexplored arguments do not, and this is the second kind.

## Open questions

- **Does the good-set collection need `U` fixed measurable, or can both
  arguments be extended simultaneously?** The informal statement never has to
  choose. The Lean statement does, and the choice determines whether §10.7's
  ingredients suffice.
- **Will the Borel calculus be needed after all?** We have reached
  multiplicativity without it, which is the opposite of the textbook order. If
  the dyadic tie turns out to need it, the saving is smaller than it currently
  looks. I do not yet know, and it is the main uncertainty about how much of
  Layer 1 remains.

## Sorry status changes

None. Open 8, done 682, ready 7, stuck 0 — unchanged from session start and
from s739/s740. All three commits are new declarations on the charter
build-queue road.

## Session audit (22 dimensions)

Full `lake build` after each commit; final state **0 errors in 9218
declarations** (plus 11523 auto-generated), 6 linters, all passing.

`#print axioms` verified on `specProj_inter_Icc` and `inner_specProj_mixed`:
both `[propext, Classical.choice, Quot.sound]`.

67 `assert_no_sorry` certificates in the module (up from 58 at session start).

SVG smoke: `session-741.svg` and `session-741.mobile.svg` clean under
`--strict --require-twin --require-sketch`.

## Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean  +213 LOC (§10.6, §10.7)
.session-loop-stops.log                                          correction appended
JOURNAL/session-741.svg, session-741.mobile.svg                  new
```

Commits: `f9f30f048` (loop-diagnosis correction), `f72538843` (§10.6 mixed law),
`fc6d6729d` (§10.7 λ-system ingredients).

## Activity log highlights

- `calibration` — the correction: it was the monitor, not the resume.
- `strategy` — objective, with the two-family plan and the enabling refactor
  named before any code.
- `milestone` — `E(S ∩ U) = E(S) ∘ E(U)`, with the calibration hit recorded.
- `discovery` — §10.7, and the summability surprise: a finiteness lemma from
  s739 turned out to be the uniform bound.
