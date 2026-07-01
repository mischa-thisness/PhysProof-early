# Session 629 — 2026-06-06

> **Autonomous 24h loop, iteration 16.** A clean, well-scoped capstone to the s628 operator
> construction: the unbounded `M_φ` is a genuine **extension** of the bounded multiplication
> operator. When the symbol is bounded, `M_φ` is total (`D_φ = ⊤`) and agrees on the nose with
> `mulL2`. Two axiom-clean lemmas closing the bounded↔unbounded loop. Build-queue **#1**.

**Act 1 — What happened**

## Goal

The briefing's ranked #1 (`haagKastler_is_lcqft_on_minkowski_unconditional`) is unchanged from s628
— still the confirmed charter blocker (3 do-not-re-attempt postmortems), unchanged because s628
added net-new theorems rather than closing open sorrys. So again redirect to **`make build-queue`
#1** (the unbounded-operator spectral theorem). After s628 built the operator `unbdMulOp` and proved
it symmetric, the natural next move was either the adjoint/closability (a multi-step build) or the
cheap, high-value **coherence with the bounded case**. In `cost_aware` budget, the clean coherence
lemma is the right call: it ties the new `LinearPMap` back to the established
`ContinuousMultiplicationOnL2` (whose spectrum `σ(mulL2) = essRange φ` landed s606).

## What we proved

- **`unbdMulOp_domain_eq_top_of_aebdd`** (`UnboundedMultiplicationOnL2.lean`) — when `‖φ x‖ ≤ M`
  a.e., `(unbdMulOp φ).domain = ⊤`: the maximal multiplication operator is *total* in the bounded
  case. From `unbdMulOp_domain` + `unbdMulDomain_eq_top_of_aebdd`.
- **`unbdMulOp_eq_mulL2`** — when `‖φ x‖ ≤ M` a.e., `(unbdMulOp φ) ⟨f, hf⟩ = mulL2 hφ hM hM0 f`:
  the densely-defined `LinearPMap` `M_φ` agrees with the bounded `ContinuousLinearMap` `mulL2`
  wherever both are defined. The unbounded construction is a genuine **extension** of the bounded
  one — not a parallel track.

Both axiom-clean `[propext, Classical.choice, Quot.sound]`, `assert_no_sorry`, built first try.

## What we advanced but didn't complete

The hard remaining stages of charter Layer 1 are untouched by design: the **adjoint** `M_φ*`, then
**closability** and **(essential) self-adjointness** for a real symbol, then the **spectrum**
`σ(M_φ) = essRange φ` carried over to the unbounded operator. The adjoint is the gating multi-step
build (it carries its own domain + a denseness argument) — it deserves a focused iteration, not a
tail-end reach in a `cost_aware` cycle.

## What worked / what didn't

- **Worked: the coherence proof is five lines, via `Lp.ext`.** Both `(unbdMulOp φ)⟨f,hf⟩` and
  `mulL2 … f` have a.e. representative `φ·f` (the two `coeFn` lemmas, `unbdMulOp_coeFn` from s628 and
  `mulL2_coeFn`); chaining them with `.trans … .symm` gives `⇑a =ᵐ ⇑b`, and `Lp.ext` upgrades that
  to `a = b`. No unfolding of the `whnf`-prone `toLp`/`mkContinuous` internals needed — the `coeFn`
  lemmas are the clean interface.
- **Worked: the subtype coercion is `rfl`-transparent.** `(⟨f, hf⟩ : D_φ : Lp) = f`
  definitionally, so `unbdMulOp_coeFn ⟨f,hf⟩` lands on `fun x => φ x * ⇑f x` and matches
  `mulL2_coeFn f` without a rewrite.
- **Nothing failed**: both lemmas first try. The investment was in *finding* `Lp.ext`
  (`LpSpace/Basic.lean:143`, `f =ᵐ g → f = g`) rather than re-deriving a.e.-to-equality by hand.

## Proof patterns discovered (reusable)

- **Operator-equality via `Lp.ext` + `coeFn` lemmas.** To prove two `L²`-valued operator
  expressions equal, prove each has the *same a.e. representative* (here `φ·f`) using their `coeFn`
  lemmas, chain `(coeFn₁).trans (coeFn₂).symm`, and finish with `Lp.ext`. Avoids unfolding `toLp` /
  `LinearMap.mkContinuous` internals — the coeFn API is the clean seam between bounded and unbounded.

## Difficulty calibration

- `unbdMulOp_eq_mulL2`: rated MODERATE (subtype packaging + Lp-equality plumbing), actually EASY —
  `Lp.ext` exists and the two `coeFn` lemmas line up by `rfl`-coercion; five-line term proof.
- `unbdMulOp_domain_eq_top_of_aebdd`: rated TRIVIAL, actually TRIVIAL — `rw [unbdMulOp_domain]` then
  the s621 `unbdMulDomain_eq_top_of_aebdd`.
- (target choice): rated "coherence vs adjoint" tension, actually coherence — reason: in
  `cost_aware`, a guaranteed clean lemma that closes the bounded↔unbounded loop beats opening the
  multi-step adjoint build at a cycle's tail.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), §VIII.3 — the maximal
  multiplication operator; its restriction to bounded symbols is the bounded multiplication operator,
  exactly the `unbdMulOp_eq_mulL2` content.
- *Multiplication operator* (Wikipedia) — a bounded measurable symbol gives a bounded operator, a
  special case of the densely-defined maximal operator; the extension relation formalised here.

## Formalization insights

- The `coeFn` lemma of an `Lp`-valued operator is its portable interface: equalities, bounds, and
  adjoint/symmetry identities all factor through "what is the a.e. representative?", sidestepping the
  operator's internal `toLp`/`mkContinuous`/`LinearPMap` packaging. Building the `coeFn` lemma early
  (s628) paid off immediately here.

## In plain language
Picture a graphic-equalizer amplifier with one gain knob per frequency band, where the knob for band x multiplies that band by a factor φ(x). If every knob is capped below some ceiling (a bounded symbol), the amplifier safely accepts any recording you feed it — its set of allowed inputs is everything. If some knobs can be cranked up without limit (an unbounded symbol), it only accepts recordings quiet enough in those bands not to blow out, so its set of allowed inputs shrinks to the well-behaved ones. This session proved that the powerful uncapped amplifier, on the occasions when all its knobs happen to sit below a ceiling, behaves identically to the everyday capped amplifier on every recording — confirming the big machine is a genuine extension of the small one, not a rival device sitting beside it.
Analogy confidence: 80/100

## How this connects to the mass gap

The bounded multiplication operator already has its full spectrum (`σ(mulL2) = essRange φ`, s606) —
the cleanest model of "spectrum = the values the symbol takes". This session proves the *unbounded*
operator restricts to exactly that bounded operator, so the forthcoming unbounded spectral theory
will **subsume** the bounded result rather than sit beside it. For the Yang–Mills Hamiltonian — an
unbounded self-adjoint operator whose spectral gap above 0 is the mass gap — this is the structural
guarantee that the unbounded and bounded spectral pictures are one theory.

## What should happen next

- **The adjoint `M_φ*` / closability** — the gating next charter step; give it a focused iteration
  (the adjoint carries its own domain + denseness argument).
- **Or branch for variety** (Wheeler / Awareness / Metatheory) — the `M_φ` arc now has operator +
  symmetry + bounded-case coherence, a coherent stopping shelf.

## Open questions

- Is `M_φ*` (maximal-domain adjoint) definable cleanly via Mathlib's `LinearPMap.adjoint`, and does
  it equal `M_{conj φ}` on the nose — giving self-adjointness for real `φ` directly?
- Does `unbdMulOp_eq_mulL2` extend to an `≤`/extension statement in the `LinearPMap` order
  (`mulL2`'s graph `⊆` `M_φ`'s graph), or is the everywhere-defined equality the more useful form?

## Sorry status changes

None — two net-new genuine theorems, no sorrys added or closed. Open count steady at 13.

## Session audit

- Build: green, warning-clean; both decls axiom-clean `[propext, Classical.choice, Quot.sound]`,
  `assert_no_sorry`; both first try.
- Honesty: did not swing at the (unchanged) charter-blocker briefing #1; the adjoint stage is named,
  not stubbed. Chose the clean coherence lemma over opening the multi-step adjoint, and said so.
- Budget: `cost_aware` throughout (7d at 28%); direct proof work only — no sub-agent, no workflow.
- One atomic commit (ce09cceea); the s628 work (operator + symmetry) and the s627–628 journals were
  committed + pushed to origin earlier this turn (HEAD synced).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (+2 theorems, +2 `#check`,
  +2 guards)

## Activity log highlights

`unbdMulOp_domain_eq_top_of_aebdd` + `unbdMulOp_eq_mulL2` committed (ce09cceea) — the unbounded `M_φ`
is a genuine extension of the bounded `mulL2`, closing the bounded↔unbounded coherence loop. ~5
live-feed events (strategy/code/proved/connection). Next: the adjoint / closability, or branch for
variety.
