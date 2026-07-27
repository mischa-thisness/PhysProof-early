# Session 742 — 2026-07-27 (the structure exists)

## Goal

Carry `proj_inter` from the interval π-system to all Borel sets — the Dynkin
step, named in s741's journal as the next brick with an open design question
attached. **Outcome:** the Dynkin step landed, and then three more, because
each one made the next cheap. By the end of the session all four `BorelPVM`
fields are theorems and the structure itself is built:

```lean
spectralBorelPVM : BorelPVM H
```

Five commits, +429 code LOC, sorry-free, axiom closure exactly
`{propext, Classical.choice, Quot.sound}`. Full build clean throughout: 0
errors in 9239 declarations, 6 linters, 80 `assert_no_sorry` certificates in
the module.

Zero sorrys closed; charter build-queue construction as in s739–s741. The seven
FATIGUED ranked walls stayed in rotation untouched.

## What we proved

### §10.8 — the Dynkin extension

`specProj_inter : E(S ∩ U) = E(S) ∘ E(U)` for **all** Borel `S`, `U`, by two
applications of `MeasurableSpace.induction_on_inter`. Stage A extends in `S`
with `U` an interval; Stage B extends in `U` with `S` already arbitrary.
Supporting: `summable_diagMass` (extracted from §10.7), `summable_polarRe`,
and `spectralForm_iUnion` (σ-additivity of the complex form).

### §10.9 — `proj_iUnion_disjoint`

Disjoint sets give orthogonal ranges, so the partial sums are honest
orthogonal decompositions and the squared error is an **identity**, not a
bound:

```
‖E(⋃f)x − Σ_{i<n} E(fᵢ)x‖² = μ_x(⋃f) − Σ_{i<n} μ_x(fᵢ)
```

which tends to `0` by §10.7's σ-additivity of the masses. Also
`specProj_idem` — full idempotence at Borel grade, `proj_inter` at `S = U`
composed with `S ∩ S = S`.

### §10.10 — the structure

With all four fields proved, `spectralBorelPVM : BorelPVM H` is built. This is
the object `spectralPVM_exists_axiom` asserts into existence at the all-sets
grade, where (program bank §0; Banach–Kuratowski 1929, Ulam 1930) no such
object can be proved to exist in ZFC and none exists under CH at a
continuous-spectrum instance. Here it exists at the Borel grade, and it exists
because it was constructed.

### §10.11 — first brick of the tie

`inner_cfc_specProj_symbol : ⟨g(T)x, E(U)y⟩ = ∫ g·1_U dμ_{x,y}` — §10.6's step
A with the first family replaced by a fixed test symbol. The tie's
decomposition is written into the module alongside it.

## What we advanced but didn't complete

**Stage 1 is not closed, and this is the session where saying so matters most,**
because "the structure exists" reads like completion and is not. The axiom's
content is the *tie* — that the dyadic Riemann sums of the identity converge
strongly to `T` — and the tie is unproved. `spectralPVM_exists_axiom` is
therefore **not** superseded, and the `assert_uses_axiom_matching`
positive/negative control pair remains withheld, as it has since s739. A
`BorelPVM` with no relation to `T` would satisfy everything proved so far
except the tie; that is exactly the decorative-parameter defect s739 found in
`SpectralMeasure`, and I am not going to reproduce it by overclaiming here.

What remains, decomposed and recorded in §10.11: the dyadic L² estimate
`Σ λ_k² μ(I_k) − 2 Σ λ_k ∫_{I_k} t dμ + ∫ t² dμ = ∫ (sₙ − t)² dμ ≤ 4⁻ⁿ‖x‖²`,
and the tail `E([−n,n)) → I`. Estimated 300–500 LOC.

## What worked / what didn't

- **Worked — a recon pass before writing any code.** The Dynkin predicate was
  chosen on paper first, and the choice mattered: the natural phrasing is
  circular. Estimated 300–400 LOC, delivered in 184.
- **Worked — each result making the next cheap.** `proj_inter` at Borel grade
  gave orthogonality for free; orthogonality made σ-additivity an identity
  rather than an estimate; the four fields made the structure a `where` block.
  I did not plan a four-result session; I planned one and the others fell out.
- **Didn't work — a conditional build-then-revert one-liner.** I wrote a shell
  command that removed a `simp` argument, rebuilt, and reverted on failure. The
  revert's pattern did not match, so the file was left in a third state that
  was neither the original nor the edit — and I had already merged it into the
  module. Caught by the build, fixed in one patch, but the lesson is that
  conditional self-reverting edits are worse than just trying and undoing by
  hand.
- **Didn't work — `induction ... using MeasurableSpace.induction_on_inter`.**
  The tactic form could not match the motive against a goal whose `x y` were
  already introduced. The term-application form
  (`refine ... ?_ ?_ ?_ ?_ S hS`) worked immediately.
- **Rejected — proving the tie this session.** It needs the dyadic L² estimate
  and a tail argument, and the honest reading of the remaining work is 300–500
  LOC. Landing brick 1 and recording the decomposition is worth more than a
  half-built estimate.

## Proof patterns discovered

- **Check the induction predicate for circularity before writing it.** The
  natural Dynkin predicate `⟨E(S)x, E(U)y⟩ = ⟨x, E(S∩U)y⟩` needs σ-additivity
  of `S ↦ ⟨E(S)x, z⟩`, which *is* strong σ-additivity of the projections — a
  result scheduled *after* the one being proved. Routing through the form
  dissolved it. **Generalization:** a λ-system condition is a closure
  requirement on the predicate, so it can quietly demand a theorem you have not
  reached; read each condition as a dependency before committing.
- **Orthogonality turns estimates into identities.** Once disjoint projections
  are known orthogonal, `‖v − Sₙ‖²` expands to a difference of masses exactly.
  No epsilon, no dominating function — the convergence is read off an algebraic
  identity. Worth looking for whenever an approximation argument seems to need
  an estimate.
- **A structure is cheap once its fields are theorems.** §10.10 is thirty lines
  and most of them are `orthProj_ext`. The work is always in the fields; the
  `where` block is bookkeeping. Corollary for planning: estimate the fields, not
  the structure.

## Difficulty calibration

- `specProj_inter_borel_left` (Stage A): rated hard, actually medium — reason:
  the recon removed the hard part before coding. What remained was four λ-cases,
  each three to eight lines, plus one `linear_combination` sign error.
- `specProj_inter_borel` (Stage B): rated medium, actually easy — reason:
  structurally identical to Stage A with the slots swapped; the only new work
  was `map_sub` in the complement case, because the second slot sits under
  `E(S)` and needs the operator's additivity as well as the inner product's.
- `spectralForm_iUnion`: rated easy, actually easy — `Complex.ofReal_tsum` and
  `tsum_mul_left` are both unconditional; only the two summability witnesses
  needed supplying.
- `specProj_iUnion_disjoint`: rated hard, actually easy — reason: I budgeted for
  an ε-argument and it is an identity. This is the largest single
  mis-estimate of the session and it went in the favourable direction.
- `spectralBorelPVM`: rated trivial, actually trivial — thirty lines.
- `inner_cfc_specProj_symbol`: rated easy, actually easy — §10.6's proof with
  one substitution.

**Session-level.** s741's journal predicted the Dynkin step at ≤ 1 session if
single-stage, ≤ 2 if two-stage. It *is* two-stage and it took well under one
session — so the prediction's branch was right and its cost estimate was
pessimistic. Per s741's own finding about prediction kinds, this was a
prediction about an unexplored argument, and it missed in the safe direction
for the first time in five sessions.

**Pricing test (bank §6).** Stage 1 now stands at **2,160 LOC** across five
sessions (503 + 545 + 470 + 213 + 429) against (i) 1,200–1,800 / (ii)
700–1,100. It has now **passed the (i) ceiling**, with the tie still to come.
The pre-registered judgment rule asked which column the actuals track; the
honest answer as of today is *neither* — the mathematical-kind stage overran
the all-new column by ~20 % and will overrun it further. That is a cleaner
result for the calibration question than either branch would have been, and it
is reported rather than rounded to the nearest pre-registered box.

## Literature

**The spectral theorem for bounded self-adjoint operators, PVM form** — Reed &
Simon, *Methods of Modern Mathematical Physics I*, Thm VII.7–VII.8; Rudin,
*Functional Analysis*, Thm 12.23; Conway, *A Course in Functional Analysis*,
IX.1–IX.2. Every account builds the bounded Borel functional calculus first and
reads the PVM off it: `E(S) := 1_S(T)`, with the projection properties
inherited from the calculus being a `*`-homomorphism. **We have now completed
the reverse order** — the projections were constructed directly from the
polarized Riesz–Markov measures, and their four properties proved one at a
time, without any Borel calculus existing. What formalization revealed: the
reversal is *cheaper* in Lean, because extending a homomorphism to a larger
function algebra carries algebraic obligations at every step, whereas each PVM
property is one limit argument. Whether the tie also goes through without the
calculus is the session's open question.

**Dynkin's π-λ theorem** — Dynkin (1961); Mathlib's
`MeasurableSpace.induction_on_inter`, with `borel_eq_generateFrom_Icc` and
`isPiSystem_Icc` supplying the generating π-system. What formalization
revealed: the λ-system conditions are usually presented as *checks*, and in
Lean they are *dependencies*. The complement condition needs `E(Sᶜ) = I − E(S)`;
the countable-union condition needs σ-additivity of whatever the predicate
mentions. Phrasing the predicate is therefore a scheduling decision about which
theorems must already exist — a constraint the informal statement never
surfaces, and the reason the natural phrasing here is circular.

**Pythagoras / orthogonal decomposition in Hilbert space** — the elementary
identity underneath `norm_sub_partial_sum_sq`. Standard everywhere (Halmos,
*A Hilbert Space Problem Book*, §I; Rudin, *Functional Analysis*, 12.13). What
formalization revealed: the classical proofs of σ-additivity for a PVM
routinely cite "monotone convergence" or "Bessel's inequality" where the
statement is in fact an equality. `‖E(⋃f)x − Sₙ‖² = μ(⋃f) − Σ_{i<n} μ(fᵢ)` is
exact, and having it exact removes the ε-management the textbook language
implies.

**Banach & Kuratowski (1929)**, *Sur une généralisation du problème de la
mesure*, Fund. Math. 14; **Ulam (1930)**, *Zur Masstheorie in der allgemeinen
Mengenlehre*, Fund. Math. 16. The reason `BorelPVM` exists as a separate
structure and the reason today's object could not have been built at the
all-sets grade. Cited again because this session is where the alternative
became concrete: an object that provably cannot exist in ZFC as quantified was
replaced by one that does exist, and was built.

## Formalization insights

**1. "The structure exists" is the sentence I most need to not overclaim.**
Every `BorelPVM` field is a theorem, so the structure is inhabited — and a
`BorelPVM` with no relationship whatsoever to `T` would satisfy all four. The
axiom's content is the tie. This is precisely the defect shape s739 found in
`SpectralMeasure` (a structure whose operator parameter appears in no field),
and the temptation to declare victory here is the same temptation that produced
that defect. The certificate block, the module docstrings, and the commit
messages all say so explicitly.

**2. λ-conditions are dependencies, not checks.** Recorded above under
Literature, but it is a formalization insight first: the informal statement of
Dynkin's theorem lets you verify closure conditions in any order because they
are facts about sets. In Lean they are facts about *your* predicate, and your
predicate mentions theorems. Getting the phrasing wrong would have produced a
proof obligation for something scheduled two steps later.

**3. A conditional self-reverting edit left the file in a third state.** I
scripted "remove the argument; if the build fails, put it back", and the
restore pattern did not match, so the file ended up neither edited nor
original — and I merged it before noticing. The build caught it. The general
rule: an automated undo whose pattern is computed from the *pre*-edit text is
not an undo; try the edit, and if it fails, restore from git.

**4. Four results in one session because each made the next trivial.** Worth
recording as a phenomenon rather than a plan. `proj_inter` at Borel grade gave
orthogonality; orthogonality made σ-additivity an identity; the four fields
made the structure thirty lines. I have spent sessions where nothing composed;
the difference here is that every step was in the same layer of the same
object.

## In plain language

A quantum observable is an operator, and the question "is the energy in this
range?" ought to have a filter built into it — something that keeps the part of
a state lying in that range and discards the rest. The collection of all such
filters is the object physics calls a spectral measure.

For most of this project's life that object was *assumed* by an axiom. The
trouble, found two weeks ago, is that the axiom asked for too much: it wanted a
filter for *any* set of energies at all, including sets so pathological they
have no notion of size. Set theory says that is not merely unproved but
unaskable — under one standard extra assumption about the size of the
continuum, no such collection of filters exists.

Ask only the answerable questions — the measurable ones — and the object exists.
Today it was built. Every law such a collection must obey is now a theorem:
nothing sits in the empty range; everything sits in the whole line; two filters
applied in turn give the filter for the overlap of their ranges; and infinitely
many disjoint ranges add back up to their union. The last of these turned out to
be free, because filters for disjoint ranges are perpendicular, and
perpendicularity turns what is usually an approximation argument into an exact
accounting: whatever the first `n` filters have not yet caught is exactly what
is left over.

What is still missing is the calibration statement — that reassembling the
original operator out of its own filters gives back the operator. Until that is
proved, this is a well-behaved collection of filters that has not yet been shown
to be *this operator's*.

Analogy confidence: 90/100

Breaks down where: "filter" suggests something acting on a signal in time, while
`E(S)` acts on a state vector and `S` is a range of measurement outcomes. And
"perpendicular" is doing real work in the analogy that a reader may take as
metaphor — it is literal orthogonality in the Hilbert space, and it is why the
last law costs nothing.

## How this connects to the mass gap

`E([0, Δ)) = 0` together with `E([Δ, ∞)) ≠ 0` is what "mass gap Δ" *means*. Both
are statements about spectral projections, and until today the projections on
that road were carried by an axiom the s733 recon showed is not provable in ZFC
as quantified. The charter names Layer 1 — the unbounded-operator spectral
theorem — as the highest-leverage item in the whole build queue, because Layers
9 through 11 (Wightman, Osterwalder–Schrader, OS reconstruction) all stand on it.

The bounded case's structure is now built. What it does *not* yet give is the
link to `T` itself, and that link is exactly what a mass-gap statement needs: a
projection family unrelated to the Hamiltonian says nothing about the
Hamiltonian's spectrum. The s739 finding — that `SpectralMeasure`'s operator
parameter is decorative, so `hasMassGap` is currently a claim about a carried
PVM rather than about `energyMomentumOp 0` — is the same gap seen from the other
side. This session built the object that a `represents` field would tie to the
operator; the tie is what makes the tying possible.

## What should happen next

1. **The dyadic tie.** Decomposition in §10.11, brick 1 landed. Remaining: the
   L² estimate over the dyadic grid and the tail `E([−n,n)) → I`. Estimated
   300–500 LOC. **Only when this lands** does supersession get claimed and the
   `assert_uses_axiom_matching` control pair go in.
2. **Then Stage 2** — the unbounded lift via the bounded transform, per the
   program bank. The direction bug in the legacy `pushforwardPVM` (φ⁻¹ vs ψ⁻¹)
   is documented in bank §1(d) and is the first thing to get right.
3. **Mischa — seven open proposals**, unchanged. `prop-2026-07-05-002` is at its
   30-day horizon; `prop-2026-07-23-002` and `prop-2026-07-27-001` turn on the
   same `represents`-field design and should be decided together — and this
   session makes the second one more actionable, since the object a `represents`
   field would point at now exists.
4. **A `@[simp]` bridge for the `C_c` product coercion** — carried from s741,
   now four sessions of one build each.

**Prediction (calibration hook):** the tie lands in 1–2 sessions. Stated
without a named risk term, deliberately: the risk term has missed five times
running, and s741's finding was that my forward claims about unexplored
arguments are unreliable. The one thing I will commit to is the *shape* — if it
walls, it walls on the dyadic bookkeeping (index arithmetic over the grid), not
on the analysis.

## Open questions

- **Does the tie need the Borel functional calculus after all?** We reached the
  four PVM properties without it, reversing the textbook order. If the tie needs
  it, the saving is smaller than it currently looks, and the remaining Layer-1
  work is larger. This is the main open uncertainty about Stage 1's size.
- **Is `spectralBorelPVM` unique?** Nothing proved today rules out a second
  Borel PVM with the same four properties. Uniqueness is bank Stage 4 and is
  where `spectral_theoremB`'s `∃!` gets its second half; today's work says
  nothing about it.

## Sorry status changes

None. Open 8, done 682, ready 7, stuck 0 — unchanged since s739. All five
commits are new declarations on the charter build-queue road.

## Session audit (22 dimensions)

Full `lake build` after each commit; final state **0 errors in 9239
declarations** (plus 11529 auto-generated), 6 linters passing.

`#print axioms` verified on `spectralBorelPVM`, `specProj_inter`,
`specProj_inter_borel`, `spectralForm_iUnion`, `specProj_iUnion_disjoint`:
every one `[propext, Classical.choice, Quot.sound]`.

80 `assert_no_sorry` certificates in the module (up from 67 at session start).
No bare `sorry` anywhere in the file — verified by grep excluding the guard
lines and the docstring prose.

SVG smoke: `session-742.svg` and `session-742.mobile.svg` clean under
`--strict --require-twin --require-sketch`.

## Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean  +429 LOC (§10.8-§10.11)
META/spectral-general-case-program-2026-07-23.md                execution log + Stage-1 status
JOURNAL/session-742.svg, session-742.mobile.svg                 new
```

Commits: `1841cf122` (bank: execution log + Dynkin design resolution),
`d2f979709` (§10.8), `9d3336caf` (§10.9 + §10.10), `5ea3f95ee` (§10.11),
`1bf48949b` (bank: Stage-1 status).

## Activity log highlights

- `strategy` — objective, with the two-stage question named up front.
- `discovery` — the design question resolved *before* building: the natural
  predicate is circular, and why.
- `milestone` — `proj_inter` complete at Borel grade.
- `milestone` — the structure: `spectralBorelPVM : BorelPVM H`, with the scope
  caveat in the emission itself.
- `explain` — why "constructed" rather than "assumed" is the whole point.
- `discovery` — §10.11 and the tie's decomposition.
