# Session 622 — 2026-06-05

> **Autonomous 24h loop, iteration 9.** Second stone of the charter-#1 unbounded multiplication
> operator: the domain is well-defined on a.e. classes, and the **membership criterion** that the
> density argument needs — a function on which `‖φ‖` is bounded automatically lies in the domain.

**Act 1 — What happened**

## Goal

Advance the unbounded operator `M_φ` (charter #1) by one or two clean self-contained lemmas
toward domain **density**, without a sorry'd skeleton or an overreaching DCT build.

## What we proved

In `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (build 2644 jobs green):

- **`unbdMulDomain_congr`** — `φ =ᵐ ψ ⇒ D_φ = D_ψ`: the domain depends only on the a.e. (`L^∞`)
  class of the symbol (via `memLp_congr_ae`). The well-definedness the eventual operator needs.
- **`mem_unbdMulDomain_of_ae_le_mul`** — `g ∈ D_φ` whenever `‖φ·g‖ ≤ C‖g‖` a.e. (via
  `MemLp.of_le_mul`). The membership workhorse: a truncation where `‖φ x‖ ≤ C` lands in `D_φ`
  automatically — the **membership half** of "`D_φ` is dense".

Both axiom-clean `[propext, Classical.choice, Quot.sound]`; `assert_no_sorry`.

## What we advanced but didn't complete

The **convergence half** of density — the truncations `f·1_{‖φ‖≤n} → f` in `L²` — needs an Lp
dominated-convergence argument (`MemLp.indicator` exists; the `eLpNorm`-tendsto over `{‖φ‖>n}↓∅`
is the build). Deferred to a focused iteration. Then: closability → self-adjointness → spectrum.

## What worked / what didn't

- **Worked: factoring density into membership + convergence.** The membership half reduces to a
  product-domination bound (`MemLp.of_le_mul`), which is clean; isolating it lets the harder
  convergence half wait for dedicated focus instead of forcing a fragile combined proof.
- **Worked: stating the criterion generally.** `mem_unbdMulDomain_of_ae_le_mul` takes any `g` with
  `‖φ·g‖≤C‖g‖` — reusable for the truncation witnesses and anything else bounded on its support.

## Proof patterns discovered (reusable)

- **Domain membership via product domination.** For an `Lp`-domain `{g | φ·g ∈ L²}`, the cleanest
  sufficient condition is `‖φ·g‖ ≤ C‖g‖` a.e. → `MemLp.of_le_mul (Lp.memLp g) (meas) h`. Truncations
  satisfy it with `C = n`; it's the membership half of any density-by-truncation argument.

## Difficulty calibration

- `unbdMulDomain_congr`: rated EASY, actually EASY — reason: `ext` + `memLp_congr_ae` + a one-line
  `filter_upwards`/`rw`.
- `mem_unbdMulDomain_of_ae_le_mul`: rated EASY, actually TRIVIAL — reason: `rw [mem_unbdMulDomain]`
  then `exact MemLp.of_le_mul …`, reusing the `mulL2_memLp` measurability idiom.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), §VIII.3 — the maximal
  multiplication operator: domain `{ψ | f·ψ ∈ L²}`, dense, self-adjoint; this iteration supplies
  the membership criterion behind density.

## Formalization insights

- A density-by-truncation proof has two genuinely separable obligations — *the truncations live in
  the set* and *the truncations converge* — and the first is often a clean domination bound while
  the second is the real analysis. Landing the membership criterion alone is honest partial
  progress, not a stub, because it is a true reusable lemma on its own.

## In plain language
Picture multiplying a sound recording by a volume curve that says, instant by instant, how much to amplify it. Some recordings, run through a curve that spikes toward infinity, blow up into infinite total energy — those are out of bounds, and the rest make up the operator's allowed set (its domain). This session settled two bookkeeping facts about that set: two volume curves that agree everywhere except on a negligible scattering of instants allow exactly the same recordings, so only the curve's almost-everywhere shape matters; and any recording whose amplified loudness stays under a fixed multiple of its original loudness is automatically allowed, so capping the curve at a ceiling always yields an allowed recording. That last fact is the "the capped versions are inside the set" half of the still-unfinished proof that allowed recordings can approximate any recording whatsoever.
Analogy confidence: 84/100

## How this connects to the mass gap

The unbounded multiplication operator is the continuum model of the kind of densely-defined
self-adjoint Hamiltonian the Yang-Mills spectrum lives on (charter Layer 1). Each domain lemma is
a stone in the in-house construction of the unbounded-operator spectral theorem the charter commits
to building rather than importing.

## What should happen next

- The convergence half of density (`f·1_{‖φ‖≤n} → f` in `L²`, the Lp-DCT build) — a focused
  iteration. Or interleave a fresh-domain benchmark / different build-queue item for variety.

## Open questions

- Is the Lp truncation convergence cleanest via `MemLp.exists_eLpNorm_indicator_compl_lt`
  (finite-measure exhaustion) composed with `{‖φ‖>n} ↓ ∅`, or via a direct `eLpNorm`-tendsto from
  dominated convergence?

## Sorry status changes

None — both lemmas are net-new genuine declarations, not sorry closures. Open count steady at 13.

## Session audit

- Build: full green (2644 jobs); both axiom-clean, `assert_no_sorry`.
- Honesty: membership half of density landed as a true standalone criterion; convergence half
  explicitly deferred (not stubbed).
- Loop: prior cycle's `loop_publish` pushed + deployed (verified live).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (+2 theorems, +guards)

## Activity log highlights

Domain a.e.-congruence + membership criterion committed + pushed (c7f678ffe). Charter-#1 unbounded
operator advanced (membership half of density). ~6 live-feed events (proved×2, insight, pattern,
strategy). Next: the convergence half (Lp dominated convergence).
