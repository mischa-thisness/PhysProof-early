# Session 746 — The dyadic tie: spectral Stage 1 closes

**Date:** 2026-07-27
**Regime:** PROOF · active pillar `riemann`
**Auto-generated:** no

---

## 1. Goal

Lay the dyadic grid algebra — the single named brick between session 745 and
the close of Stage 1 of the spectral general-case program
(`META/spectral-general-case-program-2026-07-23.md`). The briefing's ranked
target pool was seven FATIGUED charter walls, all kept off the RED ladder by
AUTONOMY invariant #11; the honest primary was charter-brick construction,
and the carry-forward had named this brick in five consecutive journals.

Session 744 had made the prediction unusually sharp and unusually flat: *one
session, 200–350 LOC*, on the explicit grounds that every ingredient was
already proved. That made the brick a calibration experiment as much as a
build, and the journal treats it as both.

**Outcome:** the tie is **proved**. `boundedBorelPVM_tie` — for every bounded
self-adjoint `T` there is a `BorelPVM` whose dyadic Riemann sums of the
identity converge strongly to `T` — is sorry-free with axiom closure exactly
`{propext, Classical.choice, Quot.sound}`. Stage 1 closes. The
`assert_uses_axiom_matching` control pair, withheld across seven sessions,
went in the same session. Two secondary items landed: the five-session
`C_c` coercion carry-forward (it was `rfl`), and a defect in the process-
experiment ledger that had already published one false verdict.

---

## 2. What we proved

### §10.15 — `boundedBorelPVM_tie` (440 code LOC + 40 certificates)

```lean
theorem boundedBorelPVM_tie :
    ∃ E : BorelPVM H, ∀ x : H, Filter.Tendsto
      (fun n : ℕ => (BorelPVM.stepApprox E (fun t : ℝ => (t : ℂ)) n) x)
      Filter.atTop (nhds (T.toClm x))
```

**Key insight — the identity is exact, not an estimate.** Every previous
plan for this brick described it as "the dyadic L² estimate". It is not an
estimate at the point where the work happens; it is an equality:

```
‖Sₙx − Tx‖² = ∫ (sₙ(t) − t·χ(t))² dμ_x        (norm_stepApprox_sub_sq)
```

The estimate enters only afterwards, as a pointwise a.e. bound on the
integrand. Separating the two is what made the proof short: the exact
identity is pure bookkeeping over already-proved facts, and the inequality is
three lines.

Each of `norm_sub_sq`'s three terms becomes an integral against the *same*
measure `μ_x`:

| term | becomes | via |
|---|---|---|
| `‖Sₙx‖²` | `∫ sₙ² dμ_x` | Pythagoras on orthogonal cells (§10.8 `proj_inter`) |
| `re⟨Sₙx, Tx⟩` | `∫ sₙ·idCut dμ_x` | §10.14 `inner_specProj_T` termwise, read on the diagonal |
| `‖Tx‖²` | `∫ idCut² dμ_x` | §10.12's isometry identity, cut |

Supporting layer, in dependency order:

- **Grid** (~110 LOC): `gridPt`, `gridCell`, the normal form `λ_k = k·2⁻ⁿ − n`,
  disjointness (from s743's `dyadic_cell_disjoint`), the sample bound
  `|λ_k| ≤ n`, the cover of `(−n, n)` by `Nat.floor`, and `|λ_k − t| ≤ 2⁻ⁿ`
  inside a cell.
- **Symbol** (~70 LOC): `gridSymbol n = Σ_k λ_k·1_{I_k}`, its cellwise square
  (this is where disjointness is consumed), its distribution over a factor,
  its bound, its measurability, and `|sₙ(t) − t| ≤ 2⁻ⁿ` on the grid.
- **Operator** (~260 LOC): `formIntegralOf_diag` (the generalized polarization
  on the diagonal is the plain integral), `stepApprox_apply` (the unfolding),
  `norm_weighted_specProj_sq` (§10.9's `norm_partial_sum_sq` with real
  weights), `inner_stepApprox_T`, `norm_T_sq_idCut`, the two integral bridges,
  then the identity, the estimate, and the limit.

**No tail argument, and for a sharper reason than "the grid covers".** Both
s743 and s744 scheduled a tail step `E([−n,n)) → I`; s744 then checked and
deleted it. The reason it does not exist is worth stating precisely: the
estimate is taken **a.e. against `μ_x`**, and `μ_x` is carried by
`closedBall 0 (specRadius T)` (§2's `diagMeasure_compl_closedBall`). For
`n > specRadius T` the grid covers the *support of the measure*, `idCut(t) = t`
there, and the bound holds on a set of full measure. There is nothing outside
to control, so there is nothing to take a limit of.

### The withheld certificate, released

`SpectralGeneralCaseAudit.lean` Group 3. Withheld since s739 on a stated
condition — "the tie, not the structure". s742 built `spectralBorelPVM` and
the certificate *stayed* withheld, which is exactly the case the discipline
exists for: a `BorelPVM` bearing no relation to `T` satisfies all four PVM
laws, so the structure alone superseded nothing. The tie landed; the pair
went in.

- Positive control: `bounded_spectral_theorem` **uses**
  `spectralPVM_exists_axiom`.
- Negative controls: `boundedBorelPVM_tie`, `stepApprox_tendsto`,
  `norm_stepApprox_sub_sq`, `spectralBorelPVM` use **none** of the four
  axioms.

### `coe_ccMul` — the five-session carry-forward, in one line

```lean
theorem coe_ccMul (f g : C_c(ℝ, ℝ)) : (⇑(f * g) : ℝ → ℝ) = fun t => f t * g t := rfl
```

Carried since s741 and re-listed by s742, s743, s744, s745, each reporting a
lost build. Two things the carried entries had wrong, and both are why it
survived five sessions:

- Mathlib **does** have `CompactlySupportedContinuousMap.coe_mul` — but its
  right-hand side is the `Pi` product `⇑f * ⇑g`, not the applied form the
  calculus takes as its symbol argument. Five sessions searched for a lemma
  that exists in a shape that does not help.
- Every entry asked for a `@[simp]` bridge. That is the **wrong attribute**:
  Mathlib's `coe_mul` already fires on `⇑(f * g)`, so a competing simp lemma
  would rarely match and would only make the normal form ambiguous. A named
  rewrite is correct, and the docstring now says why.

### The process ledger was inverting verdicts

Found by finally *reading* the six overdue manual metrics rather than adding
a seventh. `process-experiment.py log` silently defaults `direction` to
"lower is better" for any metric with no built-in reader, and never consults
the metric's name. Three of 26 experiments were logged with inverted
polarity:

- `pexp-742-01 withheld_certificates_that_held` — **already fired a false
  verdict**. The seven-session withholding discipline worked exactly as
  designed, and the ledger recorded `0.0 → 1.0` as *regressed*.
- `pexp-705-01`, `pexp-707-01` (`proved_count`) — latent; each would have
  read a rise in proved count as a regression at measure time.

Data corrected for all three. The silent default is kept (changing it would
break the established log-without-direction habit) but now prints a warning
naming its own assumption. Logged as `pexp-746-01`.

---

## 3. What we advanced but didn't complete

- **Stage 2 (the unbounded lift) is untouched.** It is next. The first thing
  to get right is the direction bug in the legacy `pushforwardPVM` (`φ⁻¹` vs
  `ψ⁻¹`, bank §1(d)) — the documented root of the s095/s148 "mass
  concentrates in (−1,1)" false-statement history.
- **Two of the six overdue process metrics were deliberately NOT recorded.**
  `pexp-739-01` (`rigid_phantom_param_sites`) needs a structure sweep this
  session did not run. `pexp-743-01` (`strengthening_detours`) had no
  two-convergence match arise; a `0` would falsely read as "the change
  worked". Recording either would have been fabrication to clear a ledger.
- **The seven open proposals remain open.** They are Mischa's decision, not
  mine. One correction to the briefing narrative, though: it stated
  `prop-2026-07-05-002` is "past its 30-day auto-expiry horizon". It is
  **22 days old** — not expired. The narrative's own supporting claim was
  wrong.

---

## 4. What worked / what didn't

**Worked.**

1. **Recon before code, again.** ~20 minutes designing the decomposition on
   paper before opening an editor. The three-term expansion, the choice to
   route everything through `idCut` rather than the bare identity, and the
   decision to collapse into a *single global integral* rather than a sum of
   set-integrals were all settled before the first line. That last choice
   removed an entire dependency: no `integral_finset_biUnion`, no null-set
   surgery, no `Measure.restrict` reasoning.
2. **Define in the raw shape, prove the normal form as a lemma.** `gridPt`
   is defined in `stepApprox`'s exact cast shape (`((2^n : ℕ) : ℝ)`, not
   `(2:ℝ)^n`), so `stepApprox_apply` is almost `rfl`; `gridPt_eq` then gives
   the readable form for every downstream argument. Defining it cleanly and
   fighting the coercion at the unfolding step is the same work in the harder
   order.
3. **Scratch file.** `Scratch746.lean` rebuilt in ~1.3 s against ~40 s for the
   module. Six build attempts, of which **five compiled first try** — the
   grid layer, the symbol layer, the operator layer, the cross-term/bridge
   layer, and the certificates. Only one error in the whole session.

**Didn't work / cost something.**

4. The one error: `integral_add` would not unify because Lean inferred the
   summand functions from the integrability hypotheses rather than the goal.
   Fixed by supplying `(f := …) (g := …)` explicitly. Thirty seconds, and the
   only failed build of the session.
5. Two small first-pass slips in the grid layer (a `field_simp` that needed a
   trailing `ring`, and `dyadic_cell_disjoint` invoked with a named argument
   it does not take) — both caught in the same build.

**Rejected alternatives.**

- *Per-cell set integrals.* The natural reading of the plan
  (`Σ_k ∫_{I_k} (λ_k − t)² dμ`) requires the finite-disjoint-union additivity
  of set integrals plus a null-complement argument. Rejected in favour of one
  global integral of `(sₙ − idCut)²`; the disjointness is then consumed once,
  pointwise, in `gridSymbol_mul_self`.
- *Bounding `‖Sₙx − Tx‖` directly.* Would need the operator norm of a
  weighted projection sum. The squared form is where Pythagoras lives.

---

## 5. Proof patterns discovered

**PATTERN — Separate the exact identity from the estimate.** When a plan says
"the L² estimate", check whether an exact equality is available one step
earlier. Here `‖Sₙx − Tx‖² = ∫ (sₙ − idCut)² dμ_x` holds for *every* `n`,
with no hypothesis on `n` at all; the spectral-radius hypothesis enters only
in the pointwise bound on the integrand. Proving the identity unconditionally
and the bound separately is shorter than proving a conditional estimate,
and it leaves a stronger lemma behind (`norm_stepApprox_sub_sq` is now a
reusable exact formula for the approximation error).

**PATTERN — Define in the consumer's raw shape; prove the normal form.**
When a definition must match an existing term structurally (here
`stepApprox`'s dyadic indexing), write it in that structure verbatim and
export a normal-form lemma. The unfolding becomes `rfl`-adjacent and every
later argument reads the clean form. Applies to any port that has to align
with a pre-existing `def`.

**PATTERN — A finite measure carried by a compact set deletes tail
arguments.** If the estimate is a.e. against a measure with known compact
support, "the grid eventually covers" is a statement about the *support*, not
about `ℝ`. Two sessions scheduled a tail step that a support fact makes
vacuous. When a plan contains a tail limit, ask first which measure the
estimate is against.

---

## 6. Difficulty calibration

| Target | Predicted (s744) | Actual | Verdict |
|---|---|---|---|
| dyadic tie — sessions | 1 session, flatly | 1 session | **HIT** |
| dyadic tie — LOC | 200–350 | 480 (440 code + 40 certs) | **MISS, +37% over ceiling** |
| Stage 1 aggregate — LOC | 1,200–1,800 (i) / 700–1,100 (ii) | ≈2,837 | **MISS, ~1.6× the (i) ceiling** |
| Stage 1 aggregate — sessions | 1.5–2.5 | 8 working sessions | **MISS, 3–5×** |

Per-declaration, in the calibration format:

- `boundedBorelPVM_tie`: rated medium at 200–350 LOC over 1 session, actually 480 LOC over 1 session — reason: the session estimate was right because every ingredient was already proved (`inner_specProj_T`, `dyadic_cell_disjoint`, `specProj_inter`, `norm_T_sq_eq_integral`); the LOC estimate priced only the three-term algebra and not the ~180-line grid/symbol vocabulary (`gridPt`, `gridCell`, `gridSymbol`, `exists_mem_gridCell`) that had to exist before the algebra could be written.
- `norm_stepApprox_sub_sq`: rated hard as "the dyadic L² estimate", actually easy as an unconditional exact identity — reason: the spectral-radius hypothesis belongs to the pointwise bound on the integrand, not to the expansion, so splitting them left the harder-sounding half hypothesis-free.
- `coe_ccMul`: rated trivial as one `@[simp]` lemma across five sessions, actually `rfl` AND the wrong attribute — reason: Mathlib's `coe_mul` already owns the `⇑(f * g)` head symbol, so the carried instruction was itself mis-specified rather than merely unexecuted.
- `formIntegralOf_diag`: rated medium as bookkeeping over four measures, actually trivial at 15 lines — reason: `diagMeasure_smul` gives `μ_{2x} = 4μ_x` and makes both imaginary-leg measures equal, so the polarization's imaginary part vanishes identically.

The session-count hit is the meaningful one, and it confirms s741's
prediction-kind distinction: *already-executed methods hold, unexplored
arguments do not*. Every ingredient was proved, and the session behaved
accordingly — five of six builds clean.

**The LOC miss has a diagnosis worth more than the number.** The estimate
priced *the argument* (expand the square, three terms, collapse) and not *the
vocabulary the argument needs*. `stepApprox`'s dyadic indexing had never been
given a named API, so ~180 lines of grid and symbol layer had to exist before
the three-term algebra could be written at all. Generalizing: **estimates
that price the argument systematically under-price the naming.** That is a
new failure mode for this bank's forecasts, distinct from the previously
recorded ones.

**The Stage-1 aggregate blew through both columns of the bank's own
pre-registered pricing test.** The §6 judgment rule offered three verdicts
(≈(i), ≈(ii), between); the actual outcome is a fourth it did not anticipate:
*substantially past (i)*. Recorded as such in the bank rather than rounded
into "tracks (i)".

**The risk-term-selection error streak reached its full length.** The
pre-registered Stage-1 risk term was the RMK API shape (C_c vs C(compact)
plumbing). It never fired — not once across eight sessions. Every session
that walled, walled somewhere else. For this bank, the named risk term has
now failed to predict a single actual obstruction.

---

## 7. Literature

The construction this session completes is the classical Riesz–Markov route
to the spectral theorem in projection-valued-measure form. The statement
being proved — for bounded self-adjoint `T` there is a unique resolution of
the identity with `T = ∫ t dE(t)`, approached through Riemann sums of the
identity symbol — is Reed & Simon Vol. I, Thm VII.7–VII.8, and appears in the
standard lecture treatments:

- E. Kowalski, *Spectral theory in Hilbert spaces* (ETH Zürich FS09) —
  [people.math.ethz.ch/~kowalski/spectral-theory.pdf](https://people.math.ethz.ch/~kowalski/spectral-theory.pdf)
- M. Taylor, *The Spectral Theorem for Self-Adjoint and Unitary Operators* —
  [mtaylor.web.unc.edu/.../specthm.pdf](https://mtaylor.web.unc.edu/wp-content/uploads/sites/16915/2018/04/specthm.pdf)
- D. P. Williams, *Lecture notes on the spectral theorem* —
  [math.dartmouth.edu/~dana/bookspapers/ln-spec-thm.pdf](https://math.dartmouth.edu/~dana/bookspapers/ln-spec-thm.pdf)
- S. Raskin, *Spectral Measures and the Spectral Theorem* (UChicago VIGRE) —
  [math.uchicago.edu/~may/VIGRE/VIGRE2006/PAPERS/RaskinSam.pdf](https://www.math.uchicago.edu/~may/VIGRE/VIGRE2006/PAPERS/RaskinSam.pdf)
- [*Projection-valued measure*](https://en.wikipedia.org/wiki/Projection-valued_measure) — pointer to the primary sources.

In-file citations, unchanged: Reed & Simon Vol. I Thm VII.7–VII.8
([doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6));
Rudin, *Real and Complex Analysis* Ch. 2, Riesz representation
([doi:10.1007/978-1-4612-0715-3](https://doi.org/10.1007/978-1-4612-0715-3));
Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* Ch. 4–5
([doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)).

**What the textbooks do not say, and this session's claim depends on.** Every
source above states the theorem over the **Borel** σ-algebra. The axiom this
work supersedes, `spectralPVM_exists_axiom`, quantifies `proj` over **all**
subsets of ℝ. That is not the textbook statement, and it is not provable in
ZFC: a total σ-additive singleton-vanishing extension of Lebesgue measure
cannot exist under CH (Banach & Kuratowski, *Sur une généralisation du
problème de la mesure*, Fund. Math. 14 (1929)) and has real-valued-measurable-
cardinal strength in ZFC (Ulam, *Zur Masstheorie in der allgemeinen
Mengenlehre*, Fund. Math. 16 (1930)). This is why the session's result is
**supersession, not discharge** — the axiom is not a harder version of what
was proved; it is a different and unprovable statement.

---

## 8. Formalization insights

1. **Lean forced the exact/estimate split into the open.** On paper one
   writes "≈" and moves on. In Lean the identity and the bound are different
   theorems with different hypotheses — `norm_stepApprox_sub_sq` needs no
   condition on `n`, `norm_stepApprox_sub_sq_le` needs `specRadius T < n`.
   Being made to state them separately is what revealed that the first is
   unconditional, which is the stronger lemma and the shorter proof.

2. **Surprising: the diagonal of the polarization is free.** `formIntegralOf`
   is a four-measure combination designed for the off-diagonal case. On
   `x = y` it collapses to the plain integral, because `μ_{2x} = 4μ_x`,
   `μ_0 = 0`, and the two imaginary-leg measures `μ_{(1±i)x}` are *equal*
   (both `2μ_x`) so the imaginary part is identically zero. Fifteen lines.
   The off-diagonal machinery costs nothing to use on the diagonal.

3. **Where the disjointness is actually consumed.** Not in the operator
   algebra, as the plan implied, but pointwise in `gridSymbol_mul_self`:
   `(Σ λ_k 1_{I_k})² = Σ λ_k² 1_{I_k}`. The operator-side orthogonality
   (`norm_weighted_specProj_sq`) and the symbol-side square are the *same*
   fact read on two sides, and both are needed because the identity matches
   them term by term.

4. **The `@[simp]`-attribute question is a real design question, not a
   formality.** Five journals asked for a `@[simp]` bridge for `⇑(f*g)`. The
   correct answer is a named rewrite, because Mathlib's own simp lemma
   already claims that head symbol. Carrying "add `@[simp]` X" as a
   to-do for five sessions without once checking whether `@[simp]` is the
   right attribute is its own small lesson about carry-forward items:
   **a carried item can be carried in the wrong form.**

---

## 9. How this connects to the mass gap

The Yang-Mills road needs a spectral theorem for unbounded self-adjoint
operators: the Hamiltonian's spectral projections are what "there is a gap
above the vacuum" is a statement *about*. The project's route to that runs
bounded-first — construct the PVM for a bounded self-adjoint operator, then
lift through the bounded transform `B = T(I+T²)^{-1/2}` (Stage 2).

Until today the bounded half was **assumed**: `spectralPVM_exists_axiom`,
private, in `PVMBridge.lean`, feeding `bounded_spectral_theorem` and through
it the unbounded chain. The s733 recon then found the axiom is not merely
unproved but *unprovable as quantified*. That is a worse situation than an
open sorry, because a chain resting on it cannot be repaired by proving the
axiom.

The tie replaces the load-bearing content of that axiom with a theorem at the
grade where it is true. Concretely, for the mass gap: `HasMassGap` is a
statement about `E.pvm`, and as of today there is a **constructed** `E` for
every bounded self-adjoint operator, with the tie that makes it *the* spectral
measure of that operator rather than an arbitrary PVM. Stage 2 lifts it to
the unbounded case; Stage 4 supplies uniqueness. Only then does the Wightman
`spectralMeasureH` field have a canonical object underneath it — and the s739
finding that `SpectralMeasure`'s operator parameter is *decorative*
(`prop-2026-07-27-001`) is exactly the gap that a proved tie makes
closeable.

Distance from the Clay statement is unchanged and large. What changed is that
one link on the road is now a theorem instead of an unprovable assumption.

---

## 10. What should happen next

1. **Stage 2 — the unbounded lift** (bank §4). Correct-direction pushforward
   `pushforwardBorelPVM := S ↦ E_B(φ⁻¹S)`; junk-point hygiene
   `E_B({t : 1 ≤ |t|}) = 0`; the energy identity `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞`.
   Priced (i) 900–1,400 / (ii) 450–800, 1–2 sessions. **Given this stage's
   3–5× session overrun, treat those figures as a floor, not a forecast**,
   and expect the same under-pricing of vocabulary: the pushforward will need
   a named measurable-embedding API that does not yet exist. *Derived* from
   the bank; the LOC figure is *assumed*.
2. **Get the `pushforwardPVM` direction right first.** `φ⁻¹` not `ψ⁻¹`. This
   is the documented root of the s095/s148 false-statement history and it is
   a five-minute check before any code.
3. **Mischa — the seven open proposals.** Two are now materially more
   decidable than when they were filed: `prop-2026-07-23-002` and
   `prop-2026-07-27-001` both turn on the `represents` design, and as of this
   session there is both a canonical object for such a field to point at
   (`spectralBorelPVM`) **and** a proved tie to state it against. Correction
   to the last briefing narrative: `prop-2026-07-05-002` is 22 days old, not
   past its 30-day horizon.
4. **`pexp-739-01` — run the structure sweep.** It is the one overdue metric
   that is cheap and was left unmeasured. A sweep for structure parameters
   occurring in no field type would also re-check the s739 `SpectralMeasure`
   finding against the current tree.

**Prediction for next session, stated so it can be scored.** Stage 2's first
brick (the corrected pushforward + junk-point hygiene) lands in one session.
I am *not* attaching a LOC figure this time: the last five attempts to name
one missed, and this session showed the miss is structural (arguments get
priced, vocabulary does not). Shape-only commitment, deliberately.

---

## 11. Open questions

- **Does the tie's exact identity generalize off the identity symbol?**
  `norm_stepApprox_sub_sq` is stated for `f = id`. The same three-term
  argument should give `‖stepApprox f n x − f(T)x‖² = ∫ (sₙ^f − f·χ)² dμ_x`
  for any bounded continuous `f`, which would be the measurable functional
  calculus at Borel grade for free. Unattempted; plausibly cheap.
- **The briefing narrative asserted a false fact about proposal expiry.** It
  is the second time in three sessions that a *generated* summary has been
  wrong about a fact the repo holds precisely. What would a check for
  "generated narrative contradicts a machine-readable field" cost?

---

## 12. Sorry status changes

Unchanged: **8 open · 682 done**. This session closed no sorrys — it built
~480 sorry-free lines of new construction. That is now the normal shape of
this arc: s738–s746 closed zero sorrys and produced ~2,837 lines. Proof
output and sorry count have been decoupled for nine sessions.

New declarations: 28 theorems/defs in `RMKSpectralConstruction.lean` (§10.15
plus `coe_ccMul`), 13 certificate lines in `SpectralGeneralCaseAudit.lean`.

## 13. Session audit

- `lake build` (full): **clean**, 8652 jobs, all linting checks passed.
- `#print axioms boundedBorelPVM_tie` → `[propext, Classical.choice, Quot.sound]`.
- `assert_no_sorry`: 28 new guards, all passing.
- Control pair: positive (`bounded_spectral_theorem` uses the axiom) and
  negative (the four replacement declarations use none of the four axioms)
  both green.
- Process ledger: 4 of 6 overdue metrics recorded, 2 deliberately left
  unmeasured, 3 inverted directions corrected, 1 new experiment logged.

## 14. Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean  | +598
PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean | +57
META/spectral-general-case-program-2026-07-23.md                | +62
scripts/process-experiment.py                                    | +15
.process-experiments.jsonl                                       |  +1 / 3 corrected
```

Commits: `daf59659c` (the tie), `ed33650b4` (the coercion bridge),
`4ad6a330b` (the ledger fix).

## 15. Activity log highlights

- `session_start` — strategy: charter-brick construction, all ranked sorrys
  FATIGUED.
- `insight` — the grid layer built first try; the raw-cast-shape design
  choice named.
- `proved` — `boundedBorelPVM_tie`, method and line count.
- `discovery` — the calibration split (session count right, LOC wrong) and
  its diagnosis.
- `discovery` — the process-ledger direction inversion, found by using the
  instrument.

---

## In plain language

*In plain terms.* A quantum observable is an operator; the questions you can
ask it are "is the value in this range?", and the answers are projections.
The spectral theorem says those projections exist and that averaging the
value against them reconstructs the operator. For years this project **took
that on faith** for the bounded case — and then discovered the version it had
written down was not merely unproved but impossible, because it demanded an
answer for *every* set of numbers, including sets so pathological that no
consistent notion of size exists for them.

Today's work builds the honest version: ask only about *measurable* ranges,
and everything goes through. The final step was the one that ties the
reconstruction to the original operator. You approximate the operator by a
staircase — chop the number line into steps of width `2⁻ⁿ`, and on each step
use the projection for that step times the step's height. The proof shows the
error is *exactly* the average squared distance between the staircase and the
true value, measured against the operator's own distribution of values. Since
the staircase is never more than one step away, the error is at most one step
squared, and steps shrink.

The reason no "far away" correction is needed is the pretty part: the
operator's distribution of values lives entirely inside a bounded region, so
once the staircase is wider than that region, there is nowhere left for the
error to hide.

Analogy confidence: 84/100

The staircase-and-average picture is faithful to the
actual mathematics: the identity really is exact, and the error really is an
L² distance against `μ_x`. Where it breaks: "distribution of values" suggests
a probability distribution over outcomes, but `μ_x` is a quadratic form
reading — it depends on the state `x` and is only a probability measure after
normalising `‖x‖ = 1`; the gloss elides that. And "chop the number line"
undersells the difficulty of the sets involved — the whole point of the
session's framing is that *which* sets you are allowed to chop into is the
mathematical content, and the metaphor makes chopping sound unproblematic.
