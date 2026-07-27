# Session 744 — 2026-07-27 (nothing conceptual left, only arithmetic)

## Goal

Close §10.12's second named gap — the tie pairs `E(I_k)x` against `Tx`, and
`T = id(T)` for a symbol that is not compactly supported, while §10.13 wants a
`C_c` one. Then, if it went quickly, start the dyadic grid algebra.

**Outcome:** the gap is closed. `inner_specProj_T : ⟨Tx, E(S)y⟩ = ∫ idCut·1_S dμ`
for every Borel `S` — the tie's cross term at the generality the grid needs.
One commit, +50 code LOC plus a three-lemma generalization, sorry-free, axiom
closure `{propext, Classical.choice, Quot.sound}`. Full build clean: 0 errors
in 9250 declarations, 6 linters, 89 `assert_no_sorry`.

**Stage 1 now has no conceptual ingredient outstanding.** What remains is
arithmetic over `stepApprox`'s grid. The grid algebra was not started — it is
a coherent unit and the session's remaining room was better spent recording
where it stands than beginning it badly.

No supersession claimed; the `assert_uses_axiom_matching` control pair stays
withheld, as since s739. Zero sorrys closed; charter build-queue construction.

## What we proved

### §10.14 — the cut identity

- `idCut T := t ↦ t · χ(t)` as a `C_c(ℝ, ℝ)`, using the `C(ℝ,ℝ)`-smul on
  compactly supported maps.
- `idCut_cfcApply : idCut(T) = T` — **outright, not approximately**. `χ` is
  identically `1` on the spectrum, so `t·χ(t)` and `t` agree there, and
  `cfcApply_congr` says the calculus cannot distinguish them.
- `idCut_bdd : ‖idCut T t‖ ≤ specRadius T + 1`, since the cutoff is supported
  inside `ball 0 (specRadius T + 1)` and valued in `[0,1]`.
- `inner_specProj_T : ⟨Tx, E(S)y⟩ = ∫ idCut·1_S dμ_{x,y}` for every Borel `S`.

### The generalization the above forced

`idCut` is bounded by `specRadius T + 1`, not by `1`, so §10.11
(`inner_cfc_specProj_symbol`), §10.13 (`inner_cfc_specProj_borel`) and the
transport `tendsto_formIntegralOf` were all generalized from a hard-wired
bound of `1` to an arbitrary constant `C`. The three existing call sites now
pass `(C := 1)` explicitly.

## What we advanced but didn't complete

**The dyadic grid algebra**, which is now the whole of Stage 1's remainder:
expand `‖Sₙx − Tx‖²` over `stepApprox`'s `Finset.range (2*n*2^n)` indexing with
`ik = -(n:ℤ)*2^n + k`, apply `dyadic_cell_disjoint` (§10.12) and
`inner_specProj_T` termwise, collapse to `∫ (sₙ − t)² dμ_x`, and bound it by
`4⁻ⁿ‖x‖²`.

One thing about that last step became clear today and is worth recording
because it *shrinks* the remaining work: **the tail argument dissolves.** For
`n > specRadius T` the grid `[−n, n)` already contains the closed ball that
carries `μ_x`, so the uncovered part has measure zero and contributes nothing.
There is no separate `E([−n,n)) → I` limit to prove — s742's and s743's
journals both listed one, and both were wrong to.

## What worked / what didn't

- **Worked — the cutoff a third time.** `χ` was built in s738 to control the
  support of `μ_v`, reused in s740's isometry identity, again in s743's
  cutoff-harmless lemma, and now to make the identity symbol compactly
  supported. Four uses, one construction. It is the most reused object in the
  arc and none of the uses were anticipated when it was built.
- **Worked — noticing that `idCut(T) = T` is an equality, not an
  approximation.** My first instinct was to approximate the identity by `C_c`
  symbols and take a limit — a whole extra convergence argument. The calculus
  only sees the spectrum, and on the spectrum `t·χ(t)` *is* `t`. Three lines
  instead of thirty.
- **Didn't work — generalizing a hypothesis without generalizing its
  consumer.** I changed §10.11 and §10.13 from bound `1` to bound `C`, and the
  build failed inside §10.11 because `tendsto_formIntegralOf` still had `1`
  baked into its own signature. The error surfaced as a `linarith` failure in a
  bound proof, three layers from the cause. Generalize the leaf first, then the
  callers.
- **Didn't work — `positivity` on `|t| * |0| ≤ specRadius T + 1`.** It cannot
  see that the goal reduces to `0 ≤ specRadius T + 1`. `rw [hz]; simp only
  [abs_zero, mul_zero]` and then `linarith` off `specRadius_nonneg` is explicit
  and immediate.
- **Rejected — starting the grid algebra.** With ~70 minutes to the window
  refresh and the algebra being one coherent unit of index arithmetic,
  beginning it here would have meant leaving half-written `Finset.range`
  manipulations in the module. The decomposition is fully recorded; a fresh
  session starts from a plan.

## Proof patterns discovered

- **When a symbol is out of the required class, check whether the class already
  contains something *equal* to it on the spectrum — not merely close to it.**
  The functional calculus is blind outside `σ(T)`, so a cutoff turns a
  non-compactly-supported symbol into a compactly supported one with the *same
  image*. This replaces a limit argument with a congruence.
- **Generalize leaves before callers.** A hypothesis loosened in a theorem
  whose helper still carries the tight version fails inside the theorem, not at
  the helper, and the error message names neither.
- **A covering grid can absorb a tail.** The dyadic grid `[−n,n)` eventually
  contains the support of every `μ_x`, because that support is a fixed compact
  ball. Two previous journals scheduled a tail limit that does not exist. Worth
  checking, whenever a "tail" is planned, whether the object being tailed has
  compact support to begin with.

## Difficulty calibration

- `idCut` + `idCut_cfcApply`: rated medium, actually trivial — reason: budgeted
  for a `C_c`-approximation-and-limit argument; the equality on the spectrum
  made it a `cfcApply_congr` in three lines.
- `idCut_bdd`: rated trivial, actually easy — reason: the `cutoff T t = 0` case
  needed the explicit `specRadius_nonneg` rather than `positivity`, and getting
  from `t ∈ tsupport` to `|t| ≤ specRadius + 1` needed the `cutoffSpec` witness
  unpacked by hand.
- The bound generalization (§10.11 / §10.13 / `tendsto_formIntegralOf`): rated
  trivial, actually medium — reason: three files-worth of signature threading
  in one file, and the failure mode described above cost two build cycles
  before I looked at the leaf.
- `inner_specProj_T`: rated easy, actually trivial — two lines once the pieces
  exist.

**Session-level.** No pre-registered estimate for today specifically. Against
s742's 300–500 LOC for the whole tie: +50 LOC spent, and the tail turning out
not to exist means the remainder is at the low end of that band rather than the
high end.

**Pricing test (bank §6).** Stage 1 stands at **2,357 LOC** across seven
sessions (503 + 545 + 470 + 213 + 429 + 147 + 50) against (i) 1,200–1,800 /
(ii) 700–1,100 — 31 % past the (i) ceiling. Report unchanged from s742 and
s743: *neither column*, an overrun rather than a track. Stated again because
Stage 1 has still not landed and the pre-registered rule asks for actuals at
land time.

## Literature

**The functional calculus is blind outside the spectrum** — the fact
underneath `idCut_cfcApply`. Standard: for `f, g` continuous on `σ(T)` with
`f|σ(T) = g|σ(T)`, `f(T) = g(T)`, because the calculus factors through
`C(σ(T))`. Rudin, *Functional Analysis* (2nd ed., 1991, McGraw-Hill,
ISBN 0-07-054236-8), Ch. 12 — the symbolic calculus is derived there from the
Gelfand–Naimark characterisation of commutative B\*-algebras, which is exactly
why it can only see `σ(T)`
([full text](https://59clc.files.wordpress.com/2012/08/functional-analysis-_-rudin-2th.pdf));
Conway, *A Course in Functional Analysis* (2nd ed., 1990, Springer GTM 96,
[doi:10.1007/978-1-4757-4383-8](https://doi.org/10.1007/978-1-4757-4383-8)),
VIII.2; Murphy, *C\*-algebras and Operator Theory* (1990, Academic Press,
[doi:10.1016/C2009-0-22289-6](https://doi.org/10.1016/C2009-0-22289-6)), 2.1. What
formalization revealed: this is the reason the "identity is not compactly
supported" obstruction is *cosmetic* rather than real, and it is easy to miss
in the informal setting because there one simply writes `f(T)` for whatever `f`
one likes and the domain question never surfaces. In Lean the symbol's global
behaviour is part of its type, so the obstruction is visible — and so is the
fact that it can be dissolved by changing the symbol off the spectrum.

**Compact support of the spectral measure** — the reason the tail argument
dissolves. Classically `E` is supported on `σ(T)`, which is compact for bounded
`T` (Reed & Simon, *Methods of Modern Mathematical Physics I*, rev. ed. 1980,
Academic Press,
[doi:10.1016/B978-0-12-585050-6.X5001-6](https://doi.org/10.1016/B978-0-12-585050-6.X5001-6),
Thm VII.7; Rudin, *Functional Analysis*, 12.21), so any
Riemann sum over a grid covering `σ(T)` misses nothing. What formalization
revealed: our `μ_v` lives on all of `ℝ` by construction — it is a Riesz–Markov
measure of a functional on `C_c(ℝ)` — and its concentration on
`closedBall 0 (specRadius T)` is a *theorem* (s738), not a typing fact. That
theorem has now paid for itself four times: finiteness (s738), the
cutoff-harmless lemma (s743), summability of the masses (s741), and today the
absence of a tail.

**Riemann–Stieltjes reconstruction on a dyadic grid** — the shape of the
remaining work; Reed & Simon I, Thm VII.7's proof, and Rudin, *Functional
Analysis*, 12.21. Both take the grid fine enough that `|sₙ(λ) − λ| < ε` on the
spectrum and read the bound off the calculus's isometry. We do not have the
Borel calculus (see s743's journal, and the open question below), so our version
expands into three terms — but the *grid* part of the argument is identical, and
today's finding that the grid eventually covers the support is exactly the step
the textbooks perform silently by working on `σ(T)` from the start.

## Formalization insights

**1. The obstruction was in the type, and so was the escape.** "The identity is
not compactly supported" is not a mathematical difficulty — classically nobody
would even phrase it. It appears because `C_c(ℝ,ℝ)` is a type and membership in
it is a proof obligation. But the same type-level thinking supplies the fix:
change the symbol off the spectrum, where the calculus provably cannot look.
The formalization created the problem and handed over the solution in the same
breath.

**2. A support theorem keeps paying.** `diagMeasure_compl_closedBall` was proved
in s738 for one purpose (finiteness). It is now load-bearing in four separate
results across five sessions, and today it removed a step two previous journals
had scheduled. The general shape: a theorem that *localizes* an object tends to
be reused far more than a theorem that *computes* one.

**3. Generalizing a hypothesis is a graph operation, not a local edit.** The
bound `≤ 1` appeared in three theorems in a dependency chain. Changing the two
consumers first produced a failure inside a consumer that named neither the
hypothesis nor the leaf. Twenty minutes; the fix was one line at the leaf. Worth
a habit: when loosening a hypothesis, grep for the hypothesis's *shape* across
the module before editing anything.

**4. Two journals scheduled work that does not exist.** s742 and s743 both list
"the tail `E([−n,n)) → I`" as remaining. It is not remaining; it is vacuous,
because `μ_x` has compact support. I wrote it twice without checking, on the
strength of remembering that spectral-theorem proofs have a tail step. The
textbooks' tail step exists for *unbounded* operators; for bounded ones it is
absorbed by working on `σ(T)`. This is a small instance of the failure mode
s741 named — a confident forward claim, written into a durable artifact, that
nobody had reason to doubt.

## In plain language

The reassembly check needs to compare the rebuilt machine against the original,
and comparing them means pairing a sharp frequency band against the raw
frequency itself. The trouble is that "the raw frequency" is not a finite-energy
signal — it grows without bound — and the tools built so far only accept signals
that die off.

The fix is to multiply the raw frequency by a window. Ordinarily windowing is an
approximation and you pay for it with a limit argument. Here you do not, because
the machine is deaf outside a bounded range of frequencies: the window is
identically one everywhere the machine can hear, so the windowed signal and the
raw one produce *exactly* the same response. Not nearly the same. The same.

A second thing fell out. I had twice written down that a "leftover" term would
need handling — the part of the frequency axis outside the grid. There is no
such term: the machine's response lives entirely inside a bounded range, so once
the grid is wide enough it covers everything, and the outside contributes
nothing at all. I had been remembering that this kind of proof usually has a
leftover step, without checking whether this one does.

So every part is machined. What is left is putting them together: lay out the
grid, add up what each band contributes, and show the mismatch shrinks.

Analogy confidence: 88/100

Breaks down where: "deaf outside a bounded range" is the spectrum being compact,
which is a property of *bounded* operators — the unbounded case (Stage 2) really
does have a tail, so the intuition does not carry forward. And "window" suggests
a smooth taper doing something to the signal; here it does nothing at all to the
part that matters, which is the whole point.

## How this connects to the mass gap

Unchanged in structure from s742 and s743, and worth restating precisely
because the gap is narrowing: `E([0,Δ)) = 0` is a statement about the
Hamiltonian only if the projections are the Hamiltonian's own, and "its own" is
what the tie asserts. Today built the last piece needed to state the comparison
between `Sₙ` and `T` at all — `⟨Tx, E(S)y⟩` in closed form, for every Borel `S`.

The charter's Layer 1 remains the highest-leverage build-queue item; Layers
9–11 stand on it. Stage 1 closes when the grid arithmetic closes.

## What should happen next

1. **The dyadic grid algebra**, and it is now the only thing. Expand
   `‖Sₙx − Tx‖²` over `Finset.range (2*n*2^n)` with `ik = -(n:ℤ)*2^n + k`;
   apply `dyadic_cell_disjoint` for the diagonal term and `inner_specProj_T`
   for the cross term; collapse to `∫ (sₙ − t)² dμ_x`; bound by `4⁻ⁿ‖x‖²` using
   `|sₙ(t) − t| ≤ 2⁻ⁿ` on the grid and the fact that for `n > specRadius T` the
   grid covers the support. No tail step. Estimated 200–350 LOC — revised down
   from s742's 300–500 because the tail turned out vacuous.
2. **Then the `assert_uses_axiom_matching` control pair**, and only then the
   supersession claim and the Stage-1 close-out report against the bank's
   pricing test.
3. **Mischa — seven open proposals**, unchanged since s739.
   `prop-2026-07-05-002` is at its 30-day horizon; `prop-2026-07-23-002` and
   `prop-2026-07-27-001` turn on the same `represents`-field design, and the
   object that field would point at now exists.
4. **The `⇑(f * g)` coercion `@[simp]` bridge** — five sessions, five builds.

**Prediction (calibration hook):** the grid algebra lands in one session. Stated
flatly this time rather than conditionally, because unlike the last several this
is a prediction about *bookkeeping whose every ingredient is already proved* —
s741's distinction between prediction kinds says that is the reliable kind. If I
am wrong, the interesting question is whether the distinction survives.

## Open questions

- **Is avoiding the Borel functional calculus a saving or a deferral?** Carried
  from s743, and today gave a small point in favour of "saving": the identity
  symbol's non-compact support, which would have been invisible with the Borel
  calculus, cost three lines rather than a limit argument. The tally is now four
  steps cheaper, one dearer, one neutral-to-cheap.
- **Where else has a planned step turned out vacuous?** The tail was scheduled
  twice and does not exist. That was found by thinking about the grid, not by a
  check. I do not have a way to detect the class, and the honest note is that
  two journals carried it unchallenged.

## Sorry status changes

None. Open 8, done 682, ready 7, stuck 0 — unchanged since s739.

## Session audit (22 dimensions)

Full `lake build` after the commit: **0 errors in 9250 declarations** (plus
11533 auto-generated), 6 linters passing.

`#print axioms` verified on `inner_specProj_T` and `idCut_cfcApply`: both
`[propext, Classical.choice, Quot.sound]`.

89 `assert_no_sorry` certificates in the module (up from 85 at session start).

SVG smoke: `session-744.svg` and `session-744.mobile.svg` clean under
`--strict --require-twin --require-sketch`.

## Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean  +50 LOC (§10.14)
                                                                 + bound generalization
JOURNAL/session-744.svg, session-744.mobile.svg                  new
```

Commit: `95b2187b9`.

## Activity log highlights

- `strategy` — objective, holding the "wall is in the grid indexing" prediction
  loosely, since that kind has missed five times.
- `milestone` — §10.14: no conceptual ingredient outstanding, with the
  tail-dissolves finding recorded in the emission itself.
