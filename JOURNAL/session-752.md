# Session 752 — The change of variables, and a mechanism claim retracted two hours after publishing it

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**HEAD at start:** `02d425476` · **Commits:** `59dcbd6d2` + the retraction commit
**Build:** clean (8653 jobs) · **Open sorrys:** 8, unchanged (charter build-queue work)

## Goal

The next brick after s751's junk-set hygiene: **the scalar change of
variables** — carried in every journal since s747 as item 2, right behind the
hygiene that landed yesterday.

Secondary, and unplanned: test the forward prediction s751 made about the item
*after* this one, rather than letting it ride into another journal.

## What we proved

### The change of variables is not about the bounded transform

Recon before code, and it moved the work to a different file. The
carry-forward calls this "the scalar change of variables" as though it were
specific to `B = T(I+T²)^{-1/2}`. Reading the two definitions says otherwise:

```lean
def pushforward (E : BorelPVM H) (f : ℝ → ℝ) (hf : Measurable f) : BorelPVM H where
  proj S hS := E.proj (f ⁻¹' S) (hf hS)
  …
noncomputable def scalarPVMMeasureB (E : BorelPVM H) (x : H) : Measure ℝ :=
  Measure.ofMeasurable (scalarPVMSetFnB E x) …          -- S ↦ ‖E(S)x‖²
```

A pushforward evaluates `proj` at a preimage; the scalar measure evaluates a
norm at `proj`. So the scalar measure of a pushforward is *literally* the
pushforward of the scalar measure, and Mathlib's `Measure.map_apply` supplies
the matching half:

```lean
theorem scalarPVMMeasureB_pushforward (E : BorelPVM H) (f : ℝ → ℝ)
    (hf : Measurable f) (x : H) :
    scalarPVMMeasureB (E.pushforward f hf) x
      = MeasureTheory.Measure.map f (scalarPVMMeasureB E x) := by
  refine MeasureTheory.Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasureB_apply _ x S hS, MeasureTheory.Measure.map_apply hf hS,
    scalarPVMMeasureB_apply E x (f ⁻¹' S) (hf hS)]
  rfl
```

Six lines, in `BorelPVM.lean`, general. With it:
`integral_scalarPVMMeasureB_pushforward` (`∫ g dμ^{f_*E}_x = ∫ (g∘f) dμ^E_x`,
via `MeasureTheory.integral_map`), a `Measurable`-hypothesis variant that
call sites can actually use, and mass preservation.

### `BoundedTransformLift` §4 — where yesterday's junk set pays

```lean
theorem scalarPVMMeasureB_junk_eq_zero (x : H) :
    BorelPVM.scalarPVMMeasureB
      (RMKSpectral.spectralBorelPVM (boundedTransform T hsa)) x
      {t : ℝ | 1 ≤ |t|} = 0
```

`{t : 1 ≤ |t|}` is `μ^B_x`-null **for every state** — the measure-level reading
of s751's `specProj_junk_eq_zero`. So the change of variables can be read on
the good window:

```lean
theorem integral_scalarPVMMeasureB_lift_restrict (x : H) {g : ℝ → ℝ}
    (hg : Measurable g) :
    ∫ lam, g lam ∂(… spectralBorelPVMUnbounded T hsa … x)
      = ∫ t in {t : ℝ | |t| < 1}, g (fwdBoundedTransformFun t) ∂(… B … x)
```

`|t| < 1` is exactly where `φ` is the genuine inverse squash. **Nothing
downstream depends on what Lean's total `φ` returns off that window** — which
was the whole point of proving the hygiene, and this is the first place it is
consumed rather than stated.

8 declarations across two files, sorry-free, both compiled first try.

### And a ninth: a retraction with a certificate

See below. `gramSqrt_eq_sqrt_one_sub_boundedTransform_sq` — `√S = √(I − B²)`,
the square root taken in the CFC of the **bounded** operator `B`. One `rw`
through s751's operator identity, then `rfl`.

## What we advanced but didn't complete

**The energy identity is still open**, and its named referent changed this
session — see the retraction. What is missing is (a) a monotone-convergence
passage from bounded truncations, because `diagMeasure_integral_cfc` carries
the measure-transformation law `μ_{f(B)x} = f²·μ_x` only for *continuous* `f`
against a compactly-supported test symbol, while the energy symbol
`φ(t)² = t²/(1−t²)` blows up at the window edges; and (b) `D(T) = range(gramSqrt)`
— the repository proves `gramSqrt` maps **into** `D(T)` and nothing proves onto.

**The legacy `pushforwardPVM` is still wrong, six sessions running.** Today
widened the gap again: `BorelPVM.pushforward` now carries a full scalar-measure
theory that the legacy all-sets version does not.

## What worked

- **Reading the definitions before writing the theorem, for the second session running.** It moved the brick from `BoundedTransformLift.lean` to `BorelPVM.lean`, turned it from transform-specific to general, and shrank it to six lines. The carry-forward's own phrasing would have put it in the wrong file.
- **Testing my own forward prediction instead of carrying it.** s751 ended by pricing the energy identity as needing an unbounded functional calculus. Two hours later I checked, and it was false. The check was: write the corollary, build it. That took one edit.
- **Consuming yesterday's theorem rather than restating it.** `specProj_junk_eq_zero` was a fact about projections; today it became a fact about measures and then a restriction of an integral. A hygiene lemma nobody consumes is decoration, and this one is now load-bearing in three places.
- **Both files compiling first try, and the retraction compiling first try too.** No build errors this session at all — the first zero-error iteration of the arc.
- **Naming the corrected referent concretely rather than saying "I was wrong".** A retraction that does not replace the wrong referent with a right one leaves the next session with less than it had.

## Proof patterns discovered

- **1. WHEN A CARRY-FORWARD NAMES A BRICK AFTER ITS CONSUMER, CHECK WHOSE THEOREM IT ACTUALLY IS.** "The scalar change of variables *for the lift*" is a fact about `pushforward` and `scalarPVMMeasureB`, neither of which knows what a bounded transform is. Carry-forwards are written by the session that needed the brick, so they inherit that session's *scope*, not the theorem's. Ask which definitions the statement mentions; if the special object is not among them, it belongs upstream.
- **2. A NULL SET TURNS A TOTAL FUNCTION'S DEGENERACY INTO A SET-INTEGRAL RESTRICTION.** The pattern from s751 completes here. Step 1: prove the projection vanishes on the junk set. Step 2: read that as the measure vanishing (`scalarPVMMeasureB_apply` + `simp`). Step 3: `Measure.restrict_eq_self_of_ae_mem` turns it into an integral over the good window. Three lines each, and the third is what downstream consumers actually want.
- **3. REFUTE YOUR OWN PRICING BY BUILDING THE THING YOU SAID WAS MISSING.** I claimed the repository lacked the square root of an unbounded inverse. The refutation was a two-line theorem. The general move: a claim of the form "X does not exist here" is a *compilable* claim, and compiling it is cheaper than defending it.
- **4. THE UNBOUNDED THING IN A QUOTIENT NEED NOT BE EITHER FACTOR.** `T = B(I − B²)^{-1/2}` reads as though the right factor were unbounded because `T` is. It is not: `I − B²` is bounded, its square root is bounded, and the unboundedness lives in the *composition* being defined only on a proper subspace. Worth holding as a general caution about reading operator formulas for their domains.

## Difficulty calibration

- `scalarPVMMeasureB_pushforward`: rated easy (shape-only recon said "general, belongs in BorelPVM.lean, should be short"), actually trivial — reason: `Measure.ext` reduces it to two applications of an existing `_apply` lemma with `Measure.map_apply` between them, and the last step is `rfl` because `pushforward_proj` is definitional.
- `integral_scalarPVMMeasureB_lift_restrict`: rated medium, actually easy — reason: the only real content is turning a null set into an `∀ᵐ` membership, and `Measure.restrict_eq_self_of_ae_mem` exists in Mathlib under a name I found by grepping rather than guessing.
- `scalarPVMMeasureB_junk_eq_zero`: rated easy, actually trivial — reason: `BorelPVM.scalarPVMMeasureB_apply` (BorelPVM.lean:369) reduces it to `‖0‖ * ‖0‖`, so the whole proof is one `rw` chain through `spectralBorelPVM_proj` and `specProj_junk_eq_zero` followed by `simp`.
- `gramSqrt_eq_sqrt_one_sub_boundedTransform_sq` (PVMBridge.lean, the retraction certificate): rated unknown — I had asserted the object did not exist — actually trivial, two lines, `rw` through the s751 identity then `rfl`.
- The energy identity: rated hard, actually still hard but for two different reasons than I gave — reason: I priced it as needing an unbounded functional calculus. Corrected in-session: what it needs is monotone convergence for an unbounded symbol (gap a) plus `D(T) = range(gramSqrt)` (gap b).

The session-count and shape predictions from iteration 1 both held. The
prediction that failed was the one about the *next* item, which is the third
consecutive arc session where the mathematics was priced correctly and a claim
about the tooling was not.

## Literature

- **Kaufman, R.** (1978), *Representing a closed operator as a quotient of continuous operators*, Proc. Amer. Math. Soc. The inversion `T = B(I − B²)^{-1/2}` whose reading I got wrong and corrected. The point the source makes and I missed: the map `Γ(A) = A(I − A*A)^{-1/2}` is defined on **pure contractions**, and every operator in the formula is bounded — it is the composite that is unbounded, because the range of `(I − A*A)^{1/2}` is a proper dense subspace. [Sebestyén & Stochel, *On Kaufman's theorem*, J. Math. Anal. Appl. 2013](https://www.sciencedirect.com/science/article/pii/S0022247X13009323)
- **Mathlib**, `MeasureTheory.integral_map` and `Measure.restrict_eq_self_of_ae_mem` — both used verbatim, both found by grepping the pinned tree rather than guessing the name. Zero lemma-name misses this session, breaking a five-session run.
- **Schmüdgen, K.** (2012), *Unbounded Self-adjoint Operators on Hilbert Space*, GTM 265, §5.2 — the standard statement that `D(T) = ran((I+T²)^{-1/2})`, which is gap (b) above. [doi:10.1007/978-94-007-4753-1](https://doi.org/10.1007/978-94-007-4753-1)

## Formalization insights

**1. `Measure.ext` on a pushforward is the whole proof when both sides are
defined set-wise.** Neither `Measure.ofMeasurable` nor `Measure.map` needs to
be unfolded — each has an `_apply` lemma for measurable sets, and measures
agreeing on measurable sets are equal. The temptation is to reason about the
`ofMeasurable` construction; there is no need.

**2. `AEStronglyMeasurable` side conditions belong in a second theorem, not in
the first.** `MeasureTheory.integral_map` needs the symbol to be
a.e.-strongly-measurable *against the mapped measure*, which is awkward to
supply at a call site. Stating the general form once and a
`Measurable`-hypothesis corollary immediately after costs three lines and
makes every downstream use one line.

**3. Turning a null set into `∀ᵐ` membership goes through `ae_iff` and a set
identity, not through a lemma about null sets.** `ae_iff` reduces
`∀ᵐ t ∂μ, t ∈ s` to `μ {t | ¬ t ∈ s} = 0`; the complement then has to be
rewritten into the form the null-set theorem is stated in
(`{t | ¬ |t| < 1} = {t | 1 ≤ |t|}`, by `ext; simp [not_lt]`). Worth writing
down because the shape mismatch is the same class as s751's
`‖t‖`-versus-`|t|` set-builder trap, one level up.

**4. Zero lemma-name misses this session, after five consecutive sessions with
at least one.** The difference was procedural, not lucky: I grepped the pinned
Mathlib for `restrict_eq_self` and for `integral_map` before typing either.
The standing carry-forward has recommended exactly this for five sessions; the
first session that actually did it had zero misses.

## In plain language

Yesterday's result said the broken part of the dial is never pointed at. Today
uses it.

The construction measures an unbounded quantity by first squashing it into the
range between −1 and 1, taking the reading there, then un-squashing. Today's
theorem says the un-squashing is invisible to averages: any average you want to
compute about the original quantity can be computed on the squashed picture
instead, by composing with the un-squash function first. And because yesterday
showed the two edge readings carry no weight at all, the average can be taken
strictly inside the window — where the un-squash formula is an honest formula
rather than Lean's fallback zero.

Then there is the part I got wrong. Yesterday I said the next step would need
a tool the project does not have: a square root of an unbounded quantity. It
does not. That square root is of `I − B²`, which is perfectly bounded, and the
proof that it is the object we already built is two lines. What is unbounded in
the formula is the *result of dividing*, not either thing being divided.

*Confidence: 90.* The dial metaphor is faithful about the junk set and about
why restricting the integral is legal. Where it breaks: "average" is doing the
work of "integral against a projection-valued measure's scalar part", and the
un-squash map is not a distortion of a reading but a genuine bijection on the
open window.

## How this connects to the mass gap

Every physical prediction the spectral theorem supports is an integral against
`μ_x` — the Born-rule distribution of a state. The mass gap is a statement
about where that distribution can put weight. Today's theorem is the rule that
lets those integrals be computed for an unbounded Hamiltonian, by moving them
to the bounded picture where the measure was actually constructed.

The retraction matters here too, in a smaller way. If the inversion had needed
an unbounded functional calculus, the road from here to `∫ λ² dμ_x` would have
run through a large new subsystem. It does not; it runs through a
monotone-convergence argument and one operator-range fact. That is a
materially shorter road, and I would have mis-planned the next several
sessions if I had carried the wrong pricing forward.

## Sorry status changes

None. Open 8, done 682, unchanged. Charter build-queue construction per
`docs/YANG-MILLS-CONSTRUCTION.md`; the Stage-2 arc has been sorry-neutral by
design throughout and saying so each session is more honest than letting a flat
count read as a flat session.

9 new declarations, all sorry-free, all guarded by `assert_no_sorry`.

## Session audit

- **Build:** clean, full `lake build`, 8653 jobs, all linting passed. **Zero build errors this session** — the first zero-error iteration of the arc.
- **Statement verification:** ran on the target (recon relocated it to a different file) and, unusually, ran on *my own previous session's forward claim*, which it refuted.
- **Effort protocol:** N/A — no attackable sorry touched. All six FATIGUED walls left alone per the briefing's standing instruction.
- **Retraction:** the arc's sixth wrong published mechanism claim against zero wrong theorems, and the **first caught inside the session that made it**. Certificate: `gramSqrt_eq_sqrt_one_sub_boundedTransform_sq` compiles.
- **Autonomy:** no level-3 or level-4 actions.
- **Emissions:** 6 events this iteration, all with plain-language glosses and confidence ratings.
- **Open for Mischa, unchanged from s751:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`), reported and unremediated; s750's cold-path question; `prop-2026-07-29-003` on wiring the phantom-parameter sweep.

## What should happen next

1. **The measure-transformation law for an unbounded symbol.** `diagMeasure_integral_cfc` gives `μ_{f(B)x} = f²·μ_x` for continuous `f` against a `C_c` test symbol. The energy symbol `φ(t)² = t²/(1−t²)` is unbounded on the window, so the step is a monotone-convergence passage from truncations `φ_n = min(φ, n)`. *Derived* — the bounded case is proved and the truncations are elementary. Shape-only, no LOC figure.

2. **`D(T) = range(gramSqrt)`.** The repository proves `gramSqrt_maps_to_domain` (into); the energy identity's `↔` needs onto. *Assumed* to be the harder of the two — it is Schmüdgen §5.2 and the standard proof uses that `(I+T²)` is a bijection `D(T²) → H`. Check whether `gramResolvent_maps_to_domain` plus `T_gramResolvent_eq` already give a route before building anything.

3. **Then, and only then, the energy identity** `x ∈ D(T) ↔ ∫ λ² dμ_x < ∞` and `‖Tx‖² = ∫ λ² dμ_x`. Supersession of `constructSpectralPVM_domain_scalarMeasure_axiom` is claimed at that point and not before.

4. **Grep the remaining carry-forward items for the two defects this arc found in two days.** s751: a phrase joining non-equivalent clauses with "i.e." (`pexp-751-02`). s752: an item named after its consumer rather than its subject. Both are cheap greps over the last twenty journals and both have already paid once. *Checked* — each was found by accident, which is the argument for looking on purpose.

5. **Mischa — four open items**, unchanged from s751 and all decisions rather than work.
