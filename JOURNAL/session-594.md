# Session 594 — the point spectrum survives to the self-adjoint closure (and closure idempotence)

## Goal

Iteration 7 (user: "keep looping"). Consolidate the s591–593 closure arc with
clean, completable wins, and take the first concrete step of the full-spectrum
program: **transport the core point spectrum (s588) onto the genuine self-adjoint
`D̄` (s593)** — show every `λₖ` is *still* an eigenvalue of the closure. (The full
`σ(D̄) = closure{λₖ}` needs the bounded resolvent + `D̄`'s maximal-domain
characterization, a multi-iteration analytic build; uniqueness of the self-adjoint
extension needs adjoint-antitone infrastructure the project lacks — both deferred.)

## What we proved

`Closure.lean` (+2, **axiom-free**):
- **`closure_closure_eq`** — operator-level idempotence: `closure (closure T) =
  closure T` (via `ext` on `closure_idempotent_graph`).
- **`closure_eq_self`** — a *closed* operator is its own closure: `closure T = T`.

`DiagonalOperatorSpectrum.lean` (+2):
- **`diagOp_closure_lam_mem_pointSpectrum`** — `λₖ ∈ σₚ(D̄)`: the eigen-graph-point
  `(eₖ, λₖ eₖ)` of `D` lies in `D̄`'s graph (because `D̄` *extends* `D`,
  `closure_isExtension`), so `eₖ` is a nonzero eigenvector of `D̄` with eigenvalue
  `λₖ`. The spectrum lives on the closure and still contains every `λₖ`.
- **`numberOperator_closure_n_mem_pointSpectrum`** — `n ∈ σₚ(N̄)` for every `n ∈ ℕ`:
  the occupation spectrum survives to the self-adjoint `N̄`.

## Honest footprint

`closure_closure_eq` / `closure_eq_self`: `[propext, Classical.choice, Quot.sound]`
— axiom-free. The transport theorems inherit `nelson_analytic_vector_ess_self_adjoint_axiom`
— but *only* through one link: closability of `diagOp` is obtained here from
`diagOp_isEssSelfAdjoint` (s585). The point-spectrum transport itself uses nothing
but the extension `D̄ ⊇ D`; an axiom-free closability of `diagOp` (a coordinate-
convergence argument on the diagonal graph) would make the whole transport clean.
Flagged for a future iteration.

## What worked / what didn't

- **Worked:** the transport is pure graph-chasing. `(eₖ, λₖ eₖ)` is in `D`'s graph
  by the s588 eigenvalue equation; `closure_isExtension` (a Set inclusion) carries
  it into `D̄`'s graph; destructuring the graph membership yields the eigenvector
  `x` with `↑x = eₖ` and `D̄ x = λₖ eₖ`, so `(D̄ − λₖ) x = 0`. No analysis needed —
  the extension does all the work.
- **Worked:** idempotence and "closed ⇒ own closure" fall straight out of `ext` +
  the s592 graph lemmas. One line each.
- **Didn't (lint):** one `show` that changed the goal → `change` (the recurring nit).

## Proof patterns discovered

- **Eigenvectors ride the extension for free.** An eigen-pair `(x, λx)` of an
  operator `T` is a single point of `Γ(T)`; any extension `S ⊇ T` inherits it
  (`Γ(T) ⊆ Γ(S)`), so `λ ∈ σₚ(T) ⇒ λ ∈ σₚ(S)`. Point spectrum only *grows* under
  extension — graph-chasing, no re-derivation. (The hard direction, that the
  closure adds *no new* eigenvalues, is the resolvent story.)

## Difficulty calibration

Predicted: clean consolidation. Actual: matched — idempotence trivial; the transport
was ~25 lines of graph-membership bookkeeping with the only subtlety being the
subtype/coercion handling on the extracted eigenvector.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VIII.1–2 —
  the closure as the minimal closed extension (idempotent on closed operators); the
  point spectrum and its behaviour under extension.

## In plain language
Picture the operator as a lookup table pairing each input vector with its output. The "core" operator D is a short table filled in only for simple, finite entries; its self-adjoint closure D̄ is the completed table that adds many more rows. This session shows that every row already in the short table is copied verbatim into the completed one — including each special "resonant" row where the output is just the input scaled by a number λ (an eigenvalue) — so none of those λ values can be lost when you finish filling the table in. A companion fact: once a table is already complete, running the completion step again adds nothing, the way re-sealing an already-sealed envelope leaves it exactly as it was.
Analogy confidence: 82/100

## How this connects to the bigger picture

This is the first concrete spectral fact about the *actual* self-adjoint operator
`D̄`, as opposed to its core `D`: the s588 point spectrum, proved on the
finite-support core, is now known to persist on the self-adjoint closure. The full
spectrum theorem `σ(D̄) = closure{λₖ}` has two halves — "`{λₖ} ⊆ σₚ(D̄)`" (this
session) and "nothing else" (the resolvent, still to build). Half the headline is
now a theorem.

## What should happen next

- **Axiom-free closability of `diagOp`** (coordinate-convergence on the diagonal
  graph) — would lift the Nelson dependency off the point-spectrum transport.
- **`D̄`'s maximal domain** `{x : Σλₖ²|xₖ|² < ∞}` and **the bounded resolvent**
  `(D̄ − z)⁻¹` for `z ∉ closure{λₖ}` — the remaining half of the full spectrum.
- **Uniqueness of the self-adjoint extension** — once adjoint-antitone
  (`A ⊆ B ⇒ B* ⊆ A*`) is built, `IsEssSelfAdjoint ⇒ unique self-adjoint extension`
  follows from s592/s593's minimality.

## Open questions

- Is the axiom-free closability of `diagOp` worth its ~50 LOC now, or better folded
  into the maximal-domain build (which proves the graph closure explicitly and so
  gives closability as a byproduct)? Likely the latter — do them together.

## Sorry status changes

None. 4 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/Closure.lean` (+2: idempotence,
  closed-is-own-closure)
- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+2:
  point-spectrum transport to `D̄` / `N̄`)

## Session audit

- Full build: green (8568 jobs).
- `assert_no_sorry` guards on all new declarations.
- `#print axioms`: idempotence axiom-free; transport honestly Nelson-dependent
  (single link, documented).

## Activity log highlights

idempotence + closed-is-own-closure (axiom-free) → point-spectrum transport via
graph extension → λₖ ∈ σₚ(D̄) → footprint split verified → full build green.
