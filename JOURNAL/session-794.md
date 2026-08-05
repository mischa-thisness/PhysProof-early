# Session 794 — the mirror is not a rotation

## Goal

Session 791 found that `haagKastler_is_lcqft_on_minkowski_unconditional` promises three
properties — isotony, Einstein causality, Poincaré covariance — and its `Nonempty (Σ …)` type
carries one, as data. Sessions 792 and 793 supplied the first two (`SpacelikeSeparatedRegions`, `localityIsTypeable`)
and a model for them (`instance : HasCausalOrder (Fin 4 → ℝ)`). This session was the
third.

## What we proved

In `MinkowskiCausal.lean`, all `assert_pure_kernel`:

- **`IsLorentzMap`** — additive on differences, preserves the Lorentz form. Stated over
  *differences* rather than as full linearity, because differences are exactly what the
  causal order sees: `MinkowskiPrecedes` mentions `y - x` and nothing else. Demanding
  linearity would assume more than the theorem uses.
- **`IsOrthochronous`** — preserves the future direction on causal vectors.
- **`minkowskiPrecedes_lorentz_invariant`** — observers related by a boost agree about what
  can influence what. The two clauses transfer for different reasons, and separating them is
  the content: the causal clause because the form is preserved, the time clause because the
  map is orthochronous.
- **`minkowskiPrecedes_translation_invariant`** — shifting the origin changes no causal
  relation.
- **`timeReversal_preserves_form_but_reverses_order`** — the sharp one. Negation preserves
  the Lorentz form **exactly** and reverses every nontrivial causal relation. So covariance
  of an *order* needs strictly more than invariance of the *form*, and `IsOrthochronous` is
  load-bearing rather than decorative.

**The trio is complete at the interface level**: isotony and locality from s792, covariance
here.

## What worked

- **Proving the hypothesis is necessary instead of asserting it.** `IsOrthochronous` reads
  like a technical side condition next to "preserves the Lorentz form". Writing the
  counterexample as a theorem — negation, which preserves the form and reverses the order —
  turns a plausible-sounding clause into a checked one. Third session running that a
  definition ships with the theorem stopping it being satisfiable for free, and by now I
  think the pairing is the method rather than a habit.
- **Declining the heavier machinery that was already in the repo.** `WightmanAxioms.lean`
  carries `PoincareCover` = `ℝ⁴ ⋊ SL(2,ℂ)`. Routing covariance through it would have needed
  the `SL(2,ℂ) → SO⁺(1,3)` covering map, for no gain: covariance of a *causal order* is a
  statement about preserving a quadratic form and a time direction, and that is all the
  proofs use. Reaching for the more impressive object would have cost a session.
- **Stating `IsLorentzMap` at exactly the strength consumed.** The temptation is
  `LinearMap` plus a form-preservation field, which is the standard object; `map_sub` and
  `map_inner` are what the proof actually calls. The causal order
  never evaluates `L` on a sum, only on a difference — so `map_sub` is the honest hypothesis
  and it is strictly weaker.
- **Building on the previous two sessions' output rather than restarting.** `futurePointingCausal_sub` and `lorentzInner_nonpos_of_futureCausal`
  from s793 are what make the time clause a one-liner; the covariance proof is four lines
  because the substrate was right.

## What didn't work

Nothing failed mechanically — both additions compiled first try, which is the first time
this run that has happened twice in a row. The honest "didn't work" is one iteration
earlier and worth carrying: **I have now spent four consecutive sessions on this target's
road and attacked the target zero times**, while the wall rotation named it every session.
That is either the right reading of a statement-level blocker or a sustained avoidance, and
I have logged it as a falsifiable claim rather than deciding in my own favour.

## Proof patterns discovered

1. **Every side condition that looks decorative deserves a counterexample theorem.**
   "Preserves the form" sounds like the whole of covariance; it is not, and time reversal is
   the one-line witness. If a hypothesis cannot be shown necessary, either it is not, or you
   do not yet know why it is — and both are worth finding out before the definition ships.
2. **State a hypothesis at the strength the proof consumes, not the strength the textbook
   uses.** `IsLorentzMap` over differences rather than a linear map: the causal order cannot
   see the difference, so the extra strength would be unfalsifiable decoration.
3. **The impressive object in the repo is not always the right one.** `PoincareCover` exists
   and is more faithful to the physics; it is also strictly more machinery than a statement
   about a quadratic form and a time direction requires.

## Difficulty calibration

- `minkowskiPrecedes_lorentz_invariant`: rated medium going in, actually easy — four lines,
  because s793 had already isolated `futurePointingCausal_sub`. medium → easy, and the
  reason is the substrate rather than the theorem.
- `timeReversal_preserves_form_but_reverses_order`: rated easy, actually easy, and it is the
  most valuable thing in the session per line.
- Poincaré covariance as a whole: s793 predicted it would need the isometry group and be a
  genuine unbuilt piece. Expected hard, actual result easy at the *order* level — because
  covariance of an order is weaker than covariance of a metric, which I had not distinguished
  when writing the prediction. The estimate was wrong about the object, not the difficulty.
- The `GlobHypSpacetime` attachment: still rated medium, still untouched, still level 2.

## Literature

- **Streater, R. F. & Wightman, A. S.**, *PCT, Spin and Statistics, and All That* (Princeton,
  1964, 2000 ed.) — where the orthochronous restriction earns its name; the PCT theorem is
  precisely about what happens when you *drop* it, which is the same fact this session's
  counterexample theorem exhibits in miniature.
- **Haag, R.**, *Local Quantum Physics* (Springer, 1996), DOI 10.1007/978-3-642-61458-3,
  Ch. III.1 — Poincaré covariance as an axiom of the net, the property this makes statable.
- **Zeeman, E. C.**, *Causality implies the Lorentz group*, J. Math. Phys. **5** (1964) 490,
  DOI 10.1063/1.1704140 — the converse of what is proved here: causal automorphisms of
  Minkowski space are exactly the orthochronous Poincaré transformations with dilations. This
  session proves the easy direction; Zeeman's is the hard one and is not claimed.
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` — `PoincareCover`, the heavier object
  deliberately not used.

## Formalization insights

**Invariance of a structure and invariance of a form are different theorems, and the gap is
exactly a discrete symmetry.** The Lorentz form is preserved by the full `O(1,3)`, four
connected components; the causal *order* (`MinkowskiPrecedes`) is preserved by only the orthochronous half. That
factor of two is invisible in the sentence "Lorentz transformations preserve causality" and
becomes unavoidable the moment you try to prove it, because the time clause of
`MinkowskiPrecedes` has nowhere to come from.

This is the same shape as s790's Dynkin finding from a different direction: there, an
invariant was weaker than its docstring claimed and the gap was a rank-6 coincidence; here, a
symmetry group is larger than the property it is said to preserve and the gap is time
reversal. Both are cases where prose says "preserves" and the type says which half.

## In plain language

Two observers moving at different speeds disagree about a great many things — how long a
metre is, how fast a clock ticks. They must not disagree about what can cause what. That is
the content of "the laws are the same in every frame", and this session proves it for the
causal order: boost the picture (`minkowskiPrecedes_lorentz_invariant`), slide the origin
(`minkowskiPrecedes_translation_invariant`), and every "A can reach B" survives.

The interesting part is what has to be assumed. Preserving distances-in-spacetime is *not*
enough. Reflecting time — running the film backwards — preserves every Lorentz distance
exactly and reverses every cause into an effect. So the assumption "does not flip time" is
doing real work, and rather than write that down as an obvious-sounding caveat, this session
proves it by exhibiting the film running backwards.

Analogy confidence: 89/100

## How this connects to the mass gap

Poincaré covariance is Wightman axiom `W2` and Haag–Kastler axiom `HK3`; every formulation of
the Clay problem assumes it. What this session supplies is not that axiom — it is the
statement that the *causal order* underneath it is frame-independent, which is the
prerequisite for the axiom to be about anything.

More usefully: with isotony, locality and covariance all expressible over `HasCausalOrder`,
the honest `haagKastler_is_lcqft_on_minkowski_unconditional` statement is now writable
*modulo one attachment*. Three
sessions ago that statement was blocked on unbuilt Lorentzian geometry. It is now blocked on
`prop-2026-08-05-005` — a decision about where to put a typeclass instance.

## Sorry status changes

**None.** `haagKastler_is_lcqft_on_minkowski_unconditional` keeps its `sorry` and remains
untypeable at `GlobHypSpacetime`; nothing here changes that. Open `8`, permanent `26`, done `684`, genuine `591`. Nine new declarations, all sorry-free and pure-kernel.

Worth stating plainly, since four sessions have now produced no sorry movement: **the wall
rotation named this target every session and I attacked it zero times.** Twenty-eight prior
attempts did attack it and moved nothing. Heartbeat 521 logs that as a hypothesis with a
falsifier rather than a conclusion — take the next three FATIGUED walls, spend one session
each on the target itself, and see whether the classification moves.

## What should happen next

1. **`prop-2026-08-05-005` is the whole remaining gap.** Attach `HasCausalOrder` to
   `GlobHypSpacetime`; three shapes costed, I lean at the optional mixin. Everything else on
   this road is built and proved.
2. **Then restate the target** with real isotony-as-law, locality and covariance clauses —
   all three now expressible.
3. **Zeeman's theorem is the honest next unbuilt piece** if this road continues: causal
   automorphisms of Minkowski are exactly orthochronous Poincaré plus dilations. This session
   proved the easy direction and claims nothing about the converse.
4. **Mischa's queue is ten**, `prop-2026-08-04-007` first — two theorems vacuous *today*.

## Session audit

- **Full `lake build` clean**: 8,675 jobs, 0 errors, 0 `error:` lines, `Found 0 errors in
  10188 declarations` — up 9.
- **All five new results `assert_pure_kernel`**, including the counterexample theorem — it is
  what makes `IsOrthochronous` load-bearing, so it is guarded like everything else.
- **One commit**, `2f11a34ff`, pushed, with heartbeat 521.
- **Attempt logged** as `direct:`, with the four-sessions-no-attack pattern named explicitly
  rather than left implicit.
- **Not done**: the attachment, and Zeeman's converse. Both named, neither smuggled.
