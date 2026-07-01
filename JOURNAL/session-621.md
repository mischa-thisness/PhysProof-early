# Session 621 — 2026-06-05

> **Autonomous 24h loop, iteration 8.** Branching off the (now-exhausted) bounded operator to
> the charter's #1 priority — *finish the unbounded-operator spectral theorem*. This iteration
> lays its first stone: the **domain** of the unbounded multiplication operator `M_φ` on `L²(μ)`
> is a subspace, and it fills the whole space exactly in the bounded case.

**Act 1 — What happened**

## Goal

Start the charter-#1 multi-session build cleanly — one self-contained foundational lemma of the
unbounded multiplication operator (no stub, no sorry), not the whole theorem.

## What we proved

New file `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (wired into
`PhysProof.lean`, build 2644 jobs green):

- **`unbdMulDomain φ`** — the domain `D_φ = {f ∈ L²(μ) | φ·f ∈ L²(μ)}` as a `ℂ`-`Submodule` of
  `L²(μ)` (zero/add/smul closed, via `memLp_congr_ae` + `MemLp.{zero,add,const_smul}`).
- **`mem_unbdMulDomain`** — membership unfolds to `MemLp (φ·f)`.
- **`unbdMulDomain_eq_top_of_aebdd`** — when `‖φ x‖ ≤ M` a.e., `D_φ = ⊤`: the unbounded picture
  recovers `ContinuousMultiplicationOnL2`'s whole-space bounded operator exactly.

All axiom-clean `[propext, Classical.choice, Quot.sound]`; `assert_no_sorry`.

## What we advanced but didn't complete

The unbounded operator itself (charter #1). Remaining multi-session steps, in order: domain
**density** (truncation `f·1_{‖φ‖≤n} → f`, needs an Lp dominated-convergence build), the operator
as a `LinearPMap` on `D_φ`, **closability**, **self-adjointness** for real `φ`, and the
**spectrum**. Deliberately one clean lemma per iteration, no stubs.

## What worked / what didn't

- **Worked: scoping a multi-session build to its first honest lemma.** The domain-as-subspace is
  self-contained, completable, and genuinely foundational — the right first stone, avoiding a
  sorry'd skeleton.
- **Worked: the recovery lemma ties the two pictures.** `unbdMulDomain_eq_top_of_aebdd` reuses
  `mulL2_memLp` from the bounded file, making the unbounded operator a strict generalization, not
  a parallel track.

## Proof patterns discovered (reusable)

- **Build an Lp domain submodule via `memLp_congr_ae`.** For a domain `{f | g(f) ∈ L²}` where `g`
  is built from `⇑f` pointwise, prove `zero/add/smul_mem'` by rewriting `g(f₁ op f₂)` to
  `g(f₁) op g(f₂)` a.e. (via `Lp.coeFn_{zero,add,smul}` + `ring`) and transporting `MemLp` across
  the a.e. equality with `(memLp_congr_ae h).mpr (MemLp.op …)`.

## Difficulty calibration

- `unbdMulDomain`: rated MEDIUM, actually EASY — reason: each of the three closure proofs is one
  `filter_upwards` + `ring` + `memLp_congr_ae`; the `MemLp` algebra lemmas existed off-the-shelf.
- `unbdMulDomain_eq_top_of_aebdd`: rated EASY, actually TRIVIAL — reason: `eq_top_iff` then
  `exact mulL2_memLp hφ hM f`.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), §VIII.3 — the maximal
  multiplication operator `D(M_f) = {ψ | f·ψ ∈ L²}` is the canonical unbounded self-adjoint
  operator; this iteration formalizes its domain.

## Formalization insights

- An unbounded operator's first formal object is not the map but its **domain** — and proving the
  domain is a subspace (before any density or closure) is the honest minimal first commitment. The
  `= ⊤` recovery lemma is what certifies the unbounded definition is consistent with the bounded one.

## In plain language
Picture a stereo whose volume dial is set differently for every pitch — some pitches barely nudged, others cranked up enormously; that location-by-location cranking is what multiplying a signal by the function phi does. If some pitch is cranked too hard the output blows past finite total energy and is no longer a usable signal, so this operator simply doesn't accept every input. This session catalogs exactly which input signals survive the cranking — stay at finite energy — and proves the catalog is self-consistent: add two survivors together or turn one down and you still have a survivor (the domain is a subspace). It also shows that if the dial is capped at some fixed maximum everywhere, every signal survives and the catalog becomes the entire collection — recovering the ordinary bounded case exactly.
Analogy confidence: 81/100

## How this connects to the mass gap

Charter Layer 1 is the unbounded-operator spectral theorem — the scaffolding the Yang-Mills
Hamiltonian needs (its spectrum, and the gap, live on an unbounded self-adjoint operator). The
bounded multiplication operator was the warm-up; `M_φ` unbounded is the realistic shape. This is
the first stone of that road, in-house per the charter.

## What should happen next

- Next unbounded-operator step: domain **density** via truncation (`f·1_{‖φ‖≤n} → f` in `L²`).
  Or interleave with a fresh-domain benchmark / different build-queue item to keep variety.

## Open questions

- Is the density proof cleanest via `MeasureTheory.MemLp.indicator` + a dominated-convergence
  lemma already in Mathlib, or does it need a small bespoke `eLpNorm`-tendsto build?

## Sorry status changes

None — all three declarations are net-new genuine (new file), not sorry closures. Open count
steady at 13.

## Session audit

- Build: full green (2644 jobs); all axiom-clean, `assert_no_sorry`.
- Honesty: a real first lemma of a multi-session build, not a sorry'd skeleton; the recovery
  lemma proves consistency with the bounded operator.
- Loop: prior cycle's `loop_publish` pushed + deployed (verified live).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (new)
- `PhysProof.lean` (+1 import)

## Activity log highlights

Unbounded-operator domain submodule committed + pushed (9c03a1b88). Charter-#1 (finish the
unbounded-operator spectral theorem) begun with its first clean stone. ~6 live-feed events
(proved×2, connection, strategy, ...). Multi-session plan: density → closability →
self-adjointness → spectrum.
