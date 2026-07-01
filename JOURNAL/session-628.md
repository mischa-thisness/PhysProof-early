# Session 628 — 2026-06-06

> **Autonomous 24h loop, iteration 15.** The operator itself. After the s621–s627 domain
> theory (subspace → membership → dense → antitone), this session builds the **maximal
> multiplication operator `M_φ` as a densely-defined `LinearPMap`** and proves its **first
> spectral property: symmetry for a real symbol**. Two axiom-clean theorems advancing
> build-queue **#1** (charter Layer 1, the unbounded-operator spectral theorem).

**Act 1 — What happened**

## Goal

The briefing's ranked #1 (`haagKastler_is_lcqft_on_minkowski_unconditional`) is a confirmed
build-queue blocker — three prior attempts (s468/s469/s606) all conclude it needs the
Lorentzian-metric layer on `GlobHypSpacetime` + the `lcqft_to_hkTheory_recovery` bridge, and a
trivial closure (`subalg := fun _ => Empty`) is fraud per the Physical Realism Principle. The two
fallbacks are equally charter-blocked (`horizontalLift_exists_unconditional` is an explicit
Layer-4 Picard-Lindelöf build; `H0_global_sections_unconditional` is SheafOfSorries
permanent-by-design, score −5). So per protocol the iteration redirected to **`make build-queue`**,
whose **#1** is "finish the unbounded-operator spectral theorem" — the live, fruitful vein
(commits s623–s627). The s627 commit named the exact next step: *the operator as a `LinearPMap`*.

## What we proved

- **`unbdMulOp`** (`UnboundedMultiplicationOnL2.lean`) — the maximal multiplication operator
  `M_φ : L²(μ) →ₗ.[ℂ] L²(μ)`, domain `D_φ = unbdMulDomain φ`, action `f ↦ φ·f`, packaged as a
  `LinearPMap`. The `toFun` mirrors the bounded `mulL2` recipe (`MemLp.toLp_add` /
  `MemLp.toLp_const_smul` + `MemLp.toLp_congr` a.e.-congruence) but on the domain **subtype**,
  reaching the underlying `Lp` add/smul via `Submodule.coe_add` / `Submodule.coe_smul`.
- **`unbdMulOp_domain`** — `(unbdMulOp φ).domain = unbdMulDomain φ` (`rfl`, for rewriting).
- **`unbdMulOp_coeFn`** — the action a.e.: `⇑(M_φ g) =ᵐ φ·g`, via `MemLp.coeFn_toLp`. The unbounded
  analogue of `mulL2_coeFn`; recovers the pointwise meaning from the `toLp` packaging.
- **`unbdMulOp_denselyDefined`** — the headline: `M_φ` is a *densely-defined* (in general
  unbounded) operator, immediate from `unbdMulDomain_dense` (s626).
- **`unbdMulOp_symmetric`** — for `φ` real-valued a.e. (`conj φ = φ`),
  `⟪M_φ f, g⟫ = ⟪f, M_φ g⟫` on `D_φ`: the defining identity of a *symmetric* (formally
  self-adjoint) operator, and the first spectral-theoretic property of `M_φ`.

All five declarations are axiom-clean `[propext, Classical.choice, Quot.sound]`, `assert_no_sorry`.

## What we advanced but didn't complete

The remaining stages of charter Layer 1: **closability / the adjoint** `M_φ*`, then **essential
self-adjointness** for a real symbol, then the **spectrum** `σ(M_φ) = essRange φ` carried over from
the bounded case (`ContinuousMultiplicationOnL2`, s606) to the *unbounded* operator. These are
genuine multi-step builds (the adjoint needs its own domain + denseness argument), not quick lemmas
— deliberately not started this iteration. A small coherence lemma (`M_φ` agrees with `mulL2` when
`φ` is bounded, i.e. `D_φ = ⊤`) is also available and left for later.

## What worked / what didn't

- **Worked: the `LinearPMap` step did NOT need the `choose`-opaque dodge.** s627's open question
  was whether the `toFun` (a `.toLp` per application) would hit the `whnf` hazard that forced the
  `choose`/set-opaque treatment in s624/s626. Answer: **no.** The structure literal with
  `MemLp.toLp` elaborated directly; the `def` built first try. The whnf hazard is specific to
  *tactic blocks that unify against* the heavy `MemLp.indicator…toLp` term (the density proof), not
  to *carrying* a `.toLp` inside a definition.
- **Didn't (one fix): `unbdMulOp_coeFn` with a placeholder `MemLp` proof.** `MemLp.coeFn_toLp _`
  left the membership witness under-determined (`don't know how to synthesize hf`). Supplying it
  explicitly — `MemLp.coeFn_toLp (mem_unbdMulDomain.mp g.2)` — fixed it: the proof term must match
  the one the `toFun` embedded. Built second try.
- **Worked: symmetry reduced to one pointwise identity, no integrability side-goal.** `L2.inner_def`
  → `integral_congr_ae` (a.e.-equal integrands give equal integrals *without* an integrability
  hypothesis) → `RCLike.inner_apply'` + `unbdMulOp_coeFn` + `conj(φ)=φ` + `ring`. First try.
- **Worked: the operator needs no `Measurable φ`.** Membership `g ∈ D_φ` **is** the `MemLp(φ·g)`
  witness, so `g.2` supplies `toLp` directly — cleaner than the bounded `mulL2`, which needs the
  a.e. bound. Likewise the symmetry identity is purely a.e.-pointwise, hypothesis-free in `φ`.

## Proof patterns discovered (reusable)

- **A densely-defined `LinearPMap` from a `{g | s·g ∈ L²}` domain.** `toFun := fun g =>
  (mem_dom.mp g.2).toLp (s·⇑↑g)`; linearity mirrors the bounded `LinearMap.mkContinuous` recipe
  (`MemLp.toLp_add`/`toLp_const_smul` + `MemLp.toLp_congr`) with the subtype's add/smul reached via
  `Submodule.coe_add`/`coe_smul`. The coeFn lemma needs the **explicit** embedded `MemLp` proof, not
  a placeholder.
- **Symmetry of a multiplication-type operator via `integral_congr_ae`.** Unfold both `L²` inner
  products with `L2.inner_def`, reduce to a.e.-pointwise with `integral_congr_ae` (no integrability
  side-goal), then `RCLike.inner_apply'` turns `⟪z,w⟫` into `conj z · w` and the symbol-reality
  `conj φ = φ` closes it by `ring`.

## Difficulty calibration

- `unbdMulOp`: rated MODERATE (s627 flagged whnf risk), actually EASY-MODERATE — the def built
  first try; only the coeFn lemma needed the explicit-proof fix. The whnf fear was over-stated for
  the *definition* (it bites unification in tactic proofs, not term-carrying).
- `unbdMulOp_symmetric`: rated MODERATE (inner-product + integrability rabbit hole risk), actually
  EASY — `integral_congr_ae` sidesteps integrability entirely; built first try.
- `unbdMulOp_coeFn`: rated TRIVIAL (`MemLp.coeFn_toLp _`, copy of `mulL2_coeFn`), actually
  EASY-not-trivial — the `_` membership witness was under-determined on the domain subtype; needed
  the explicit `mem_unbdMulDomain.mp g.2` matching the proof the `toFun` embedded. Second try.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), §VIII.3 — the maximal
  multiplication operator `D(M_f) = {ψ | f·ψ ∈ L²}`, self-adjoint for real `f`; `unbdMulOp` is this
  operator and `unbdMulOp_symmetric` its symmetry half.
- *Multiplication operator* (Wikipedia) — "any multiplication operator is a densely defined
  self-adjoint operator"; the maximal-domain form `{F | ΘF ∈ L²}` is exactly `unbdMulDomain`.
- *Self-adjoint operator* (Wikipedia); S. Nonnenmacher, *Introduction to Spectral Theory* lecture
  notes (Paris-Saclay) — the spectral theorem holds for self-adjoint, **not** merely symmetric,
  operators; every self-adjoint operator is unitarily equivalent to a multiplication operator. This
  fixes the road ahead: symmetry (done) → self-adjointness → spectrum.

## Formalization insights

- A `whnf`-prone term is dangerous when a *tactic unifies against it*, not when a *definition
  carries it*. Defining `M_φ` (which carries a `.toLp` per application) was cheap; it was the
  *density proof* (unifying against `MemLp.indicator…toLp`) that needed the `choose` dodge.
- `integral_congr_ae` is the clean lever for operator-identity proofs on `L²`: it converts an
  operator equation into an a.e.-pointwise one with no integrability bookkeeping, because equal
  integrands give equal integrals regardless of integrability.

## In plain language
Picture a translucent filter laid over a photograph, where each spot of the filter carries its own fixed brightness factor; applying this session's operator just multiplies the photo's value at every point by the local factor sitting over it. Only photos that still have finite total "energy" after filtering are let in — a filter that spikes to enormous values somewhere would blow certain photos out of bounds, so the operator lives on that restricted (yet densely-packed) collection of admissible photos. And when the filter's factors are ordinary real numbers with no color-twist, comparing "filtered photo A against photo B" reads exactly the same as "A against filtered B" — that left-right interchangeability is the plain-language face of the operator being symmetric, which is the precondition for it later modeling a genuine physical observable with real measured values.
Analogy confidence: 80/100

## How this connects to the mass gap

The Yang–Mills Hamiltonian is an unbounded self-adjoint operator, and the **mass gap is a gap in
its spectrum above 0**. `M_φ` is the cleanest possible model of that situation: a densely-defined
operator whose spectrum is *literally the values of its symbol* (`σ(M_φ) = essRange φ`, bounded case
done s606). This session built the operator and proved it symmetric — the QM condition for a genuine
observable with real measured values. The next stages (self-adjointness, then the spectrum over the
unbounded symbol) make "spectrum = essential range" hold for the unbounded case, the in-house brick
charter Layer 1 needs before the Hamiltonian's gap can be stated as a theorem.

## What should happen next

- **The adjoint `M_φ*` / closability** is the natural next charter step, but it is a multi-step build
  (the adjoint carries its own domain + a denseness argument) — give it a focused iteration.
- **A cheap intermediate win**: the coherence lemma `M_φ = mulL2 φ` on the bounded case
  (`D_φ = ⊤`), tying the unbounded construction back to the bounded operator, via the two `coeFn`
  lemmas + `Lp` a.e.-extensionality.
- **Or branch for variety** (Wheeler / Awareness / Metatheory) if the operator vein wants a rest.

## Open questions

- Does the adjoint of `M_φ` (maximal domain) equal `M_{conj φ}` on the nose in Lean, and is the
  cleanest route through Mathlib's `LinearPMap.adjoint` or an in-house definition over `D_φ`?
- For essential self-adjointness, is the deficiency-index argument needed, or does the
  maximal-domain symmetry + a core (e.g. the bounded truncations of s626) suffice constructively?

## Sorry status changes

None — five net-new genuine declarations (1 def + 4 theorems/lemmas), no sorrys added or closed.
Open count steady at 13.

## Session audit

- Build: green, warning-clean; all 5 decls axiom-clean `[propext, Classical.choice, Quot.sound]`,
  `assert_no_sorry`. `unbdMulOp` first try; `unbdMulOp_coeFn` second try (explicit `MemLp` proof);
  symmetry first try.
- Honesty: did **not** swing at the briefing #1 (verified its do-not-re-attempt postmortems before
  acting, per the masked-orphan lesson); the remaining Layer-1 stages are named, not stubbed.
- Budget: ran in `cost_aware` (7d at 29%); did direct proof work only — no sub-agent dispatch, no
  workflow — which is the economical mode the budget guidance asks for.
- Two atomic commits (76b60f7a1, e54e071f2), one result each, matching the s623–s627 cadence.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (+1 def, +4 theorems/
  lemmas, +`open scoped InnerProductSpace`, +4 `#check`/+4 guards, header updated s621→s621,s628)

## Activity log highlights

`unbdMulOp` (the operator as a `LinearPMap`, 76b60f7a1) then `unbdMulOp_symmetric` (symmetry for a
real symbol, e54e071f2) committed + ready to push. Build-queue #1 advanced two stages: operator +
first spectral property. ~12 live-feed events (strategy/insight/discovery/attempt/code/proved +
audience explain/connection). Next: the adjoint / closability, or the bounded-case coherence lemma.
