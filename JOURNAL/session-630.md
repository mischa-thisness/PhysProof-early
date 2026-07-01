# Session 630 — 2026-06-06

> **Autonomous 24h loop, iteration 17.** The first genuine step toward self-adjointness:
> `unbdMulOp_symmetric` (s628) is repackaged into Mathlib's `LinearPMap.IsFormalAdjoint`
> predicate, and `M_φ ≤ M_φ†` — the operator is *symmetric* in the operator-theoretic sense
> (contained in its Hilbert-space adjoint). Two axiom-clean theorems wiring the `M_φ` arc into
> Mathlib's unbounded-operator spectral API. Build-queue **#1**.

**Act 1 — What happened**

## Goal

Briefing #1 unchanged (the haagKastler charter-blocker, skipped — verified do-not-re-attempt). Redirect
to **`make build-queue` #1** (unbounded-operator spectral theorem). After s628 (operator + pointwise
symmetry) and s629 (bounded-case coherence), the next step toward the spectrum is **self-adjointness**.
Self-adjointness factors as two inclusions: `M_φ ≤ M_φ†` (symmetric, the easy half) and `M_φ† ≤ M_φ`
(the hard half). This session lands the symmetric half by connecting `unbdMulOp_symmetric` to Mathlib's
`LinearPMap` adjoint machinery — the API that carries essential-self-adjointness and the spectral theorem.

## What we proved

- **`unbdMulOp_isFormalAdjoint_self`** (`UnboundedMultiplicationOnL2.lean`) — for `φ` real-valued
  a.e., `(unbdMulOp φ).IsFormalAdjoint (unbdMulOp φ)`. This is `unbdMulOp_symmetric` repackaged into
  Mathlib's `LinearPMap.IsFormalAdjoint` predicate (`∀ x y, ⟪T x, y⟫ = ⟪x, S y⟫`) — a one-line
  `fun f g => unbdMulOp_symmetric hreal f g`, because the predicate *is* exactly the symmetry
  statement. The type-level form of formal self-adjointness.
- **`unbdMulOp_le_adjoint`** — for `φ` real-valued a.e., `unbdMulOp φ ≤ (unbdMulOp φ).adjoint`: `M_φ`
  is contained in its Hilbert-space adjoint `M_φ†` (`LinearPMap.adjoint`). From
  `unbdMulOp_isFormalAdjoint_self` + `IsFormalAdjoint.le_adjoint`, which consumes the dense-domain
  proof `unbdMulOp_denselyDefined` (s628) and the completeness of `L²(μ)`. Since the adjoint is
  *maximal* among formal adjoints, this graph inclusion is precisely the operator-theoretic statement
  that `M_φ` is **symmetric**.

Both axiom-clean `[propext, Classical.choice, Quot.sound]`, `assert_no_sorry`. (One import added:
`Mathlib.Analysis.InnerProductSpace.LinearPMap`.)

## What we advanced but didn't complete

**Self-adjointness** — the reverse inclusion `M_φ† ≤ M_φ` (equivalently `D(M_φ†) ⊆ D_φ`) — is the
hard, gating step and is untouched. It requires characterising the adjoint's domain: showing every
`g` for which `f ↦ ⟪g, φ·f⟫` is bounded on `D_φ` already satisfies `φ·g ∈ L²`. That is a genuine
real-analysis argument (a multi-session build), not a one-liner off the existing API. With it,
`M_φ` (real `φ`) becomes self-adjoint — the hypothesis of the spectral theorem — and the unbounded
`σ(M_φ) = essRange φ` follows.

## What worked / what didn't

- **Worked: the symmetry result was already in Mathlib's shape.** `LinearPMap.IsFormalAdjoint T S`
  unfolds to `∀ x y, ⟪T x, y⟫ = ⟪x, S y⟫` — character-for-character the conclusion of
  `unbdMulOp_symmetric`. So `unbdMulOp_isFormalAdjoint_self` is a definitional repackage, and the
  s628 investment in stating symmetry with the right binder shape paid off directly.
- **Worked: `IsFormalAdjoint.le_adjoint` consumes exactly what s628 produced.** Its hypotheses are a
  formal-adjoint pair (`unbdMulOp_isFormalAdjoint_self`) and a dense domain
  (`unbdMulOp_denselyDefined`) — both already in hand. The `M_φ ≤ M_φ†` conclusion is two API calls.
- **Didn't (one fix): under-determined `μ` in the formal-adjoint statement.** `IsFormalAdjoint T S`
  parses `T` and `S` independently, so the bare second `unbdMulOp φ` had a free metavariable `μ`
  (errors on `α/E/F/μ`). Pinning `(μ := μ)` on every `unbdMulOp` occurrence in both statements fixed
  it. Built second try.

## Proof patterns discovered (reusable)

- **Repackage a hand-proved operator identity into the matching Mathlib `Prop` to unlock its API.**
  A pointwise symmetry proof (`⟪M_φ f, g⟫ = ⟪f, M_φ g⟫`) becomes a one-line
  `LinearPMap.IsFormalAdjoint`, which then feeds `IsFormalAdjoint.le_adjoint`, `adjoint`, and the
  essential-self-adjointness lemmas for free. Worth checking the exact binder shape of the target
  predicate when *stating* the hand lemma (s628), so the repackage is `rfl`-level later.
- **Pin all implicit measure/space arguments in a multi-operator statement.** When a predicate takes
  two operator arguments (`IsFormalAdjoint T S`), each is elaborated independently — pin `(μ := μ)`
  on every occurrence or the second one's measure is a free metavariable.

## Difficulty calibration

- `unbdMulOp_isFormalAdjoint_self`: rated TRIVIAL, actually TRIVIAL — the predicate equals the
  symmetry conclusion; `fun f g => unbdMulOp_symmetric hreal f g`.
- `unbdMulOp_le_adjoint`: rated EASY (two API calls), actually EASY — `IsFormalAdjoint.le_adjoint`
  with the dense-domain proof; the only friction was pinning `μ`.
- (target choice): rated "symmetric-half vs attempt-self-adjointness" tension, actually
  symmetric-half — reason: the reverse inclusion is a genuine real-analysis build; in `cost_aware`,
  banking the clean symmetric half + the API connection beats opening a multi-session domain argument.

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), §VIII.3 — the maximal
  multiplication operator is self-adjoint for real `φ`; symmetry (`M_φ ⊆ M_φ*`) is the easy half,
  proved here; self-adjointness (`M_φ* ⊆ M_φ`) is the substance still open.
- *Self-adjoint operator* (Wikipedia); S. Nonnenmacher, *Introduction to Spectral Theory* — the
  spectral theorem requires self-adjointness, strictly stronger than the symmetry established here;
  every self-adjoint operator is unitarily equivalent to a multiplication operator (so `M_φ` is the
  universal model once self-adjointness lands).

## Formalization insights

- Stating a hand lemma in the *exact binder shape* of the library predicate you'll eventually want
  (here: symmetry as `∀ (x y : domain), ⟪T x, ↑y⟫ = ⟪↑x, S y⟫`) turns the later API hook-up into a
  definitional one-liner. The cost is zero at proof time and the payoff is immediate reuse.

## In plain language
An inner product is like a fair handshake that scores how much two signals overlap, and the operator M_φ here simply rescales a signal point-by-point by a fixed real dial. This session showed the dial can slide from one hand of the handshake to the other without changing the score — the operator is “symmetric” — which means M_φ fits neatly inside its mirror-twin adjoint M_φ†. But that is only one of the two matching conditions for full self-adjointness: confirming the twin is exactly the same size, and not secretly defined on more signals, is the harder half left for a later session.
Analogy confidence: 80/100

## How this connects to the mass gap

Self-adjointness is the gate to everything spectral: the Yang–Mills Hamiltonian must be self-adjoint
for its spectrum (and the mass gap above 0) to even be defined. `M_φ` is the textbook model of an
unbounded self-adjoint operator, and this session locks in its symmetric half within Mathlib's
spectral framework — so the eventual `σ(M_φ) = essRange φ` (unbounded) will be a theorem about a
*bona fide* self-adjoint operator, not a formal manipulation.

## What should happen next

- **The reverse inclusion `M_φ† ≤ M_φ` (self-adjointness)** — characterise `D(M_φ†) = D_φ`. The
  gating multi-session build; deserves a focused start with the adjoint-domain analysis.
- **Or branch for variety** — the `M_φ` arc now spans domain → operator → symmetry → coherence →
  `M_φ ≤ M_φ†`, a coherent shelf.

## Open questions

- Is `D(M_φ†) ⊆ D_φ` provable via the bounded-truncation core (s626) as an operator core, or does it
  need the full adjoint-domain duality argument?
- Does Mathlib's `LinearPMap.IsSelfAdjoint` / essential-self-adjointness API (deficiency indices)
  apply once `M_φ ≤ M_φ†` and density are in hand, or is a direct `M_φ† = M_φ` cleaner here?

## Sorry status changes

None — two net-new genuine theorems, no sorrys added or closed. Open count steady at 13.

## Session audit

- Build: green, warning-clean; both decls axiom-clean `[propext, Classical.choice, Quot.sound]`,
  `assert_no_sorry`. `isFormalAdjoint_self` first try; `le_adjoint` second try (pin `μ`).
- Honesty: did not swing at the charter-blocker briefing #1; the hard reverse inclusion
  (self-adjointness) is named as the open step, not stubbed or overclaimed — `M_φ ≤ M_φ†` is
  symmetry, NOT self-adjointness, and the journal/docstrings say so.
- Budget: `cost_aware` throughout (7d at 27%); direct proof work only — no sub-agent, no workflow.
- One atomic commit (9d9925e4a).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationOnL2.lean` (+2 theorems, +1 import,
  +2 `#check`, +2 guards)

## Activity log highlights

`unbdMulOp_isFormalAdjoint_self` + `unbdMulOp_le_adjoint` committed (9d9925e4a) — `M_φ ≤ M_φ†` for a
real symbol, connecting the s628 pointwise symmetry to Mathlib's `LinearPMap` adjoint/spectral API.
~5 live-feed events (strategy/attempt/proved/connection). Next: the reverse inclusion (self-
adjointness), or branch for variety.
