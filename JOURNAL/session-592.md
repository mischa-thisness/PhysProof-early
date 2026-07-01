# Session 592 — the closure becomes the minimal closed extension (and an essential-self-adjointness bridge)

## Goal

Iteration 5. With `closure T` constructed in s591 (the operator `T̄`), complete it
into a *usable API*: prove it is the **minimal** closed extension, that it is
idempotent, and — the payoff — connect the concrete `closure T` to the project's
abstract `IsEssSelfAdjoint` predicate. The pool stays dry; this is charter
infrastructure consolidation directly downstream of s591.

`IsEssSelfAdjoint T` (Adjoint.lean) is defined as
`∃ T_bar, T_bar.IsClosed ∧ T_bar.IsExtensionOf T ∧ (T_bar minimal among closed
extensions) ∧ T_bar.IsSelfAdjoint`. s591 already gave the first two clauses for
`closure T`; this session supplies the third and wires up the existential.

## What we proved

Extended `Closure.lean` with 5 sorry-free, axiom-clean declarations:

- **`graph_zero_snd`** — a graph has no nonzero vertical pair over the origin:
  `(0, y) ∈ S.graph → y = 0` (graphs are single-valued + linear; `S 0 = 0`).
- **`isClosable_of_closed_extension`** — *a closed extension certifies
  closability*: if a closed `S` extends `T`, then `T.IsClosable` (its closed
  graph sits inside the single-valued `S.graph`). Via Mathlib `closure_minimal`.
- **`closure_isMinimal`** — **`T̄` is the smallest closed extension**: any closed
  `S` extending `T` also extends `T̄`. The 3rd `IsEssSelfAdjoint` clause, proved by
  `closure_minimal : s ⊆ t → IsClosed t → closure s ⊆ t` on the graphs.
- **`closure_idempotent_graph`** — `Γ(closure (closure T)) = Γ(closure T)`: a
  closed operator is its own closure (`IsClosed.closure_eq`).
- **`isEssSelfAdjoint_of_closure_isSelfAdjoint`** — **if `T̄` is self-adjoint, `T`
  is essentially self-adjoint.** The concrete `closure T` is the witness `T_bar`,
  supplying all four `IsEssSelfAdjoint` clauses (`closure_isClosed`,
  `closure_isExtension`, `closure_isMinimal`, and the hypothesis).

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` throughout.

## What worked / what didn't

- **Worked:** Mathlib's `closure_minimal` is *the* lever for both
  `isClosable_of_closed_extension` and `closure_isMinimal` — the same one-line
  topological fact (smallest closed superset) does double duty. The whole
  minimality story is ~25 lines.
- **Worked:** the `IsEssSelfAdjoint` definition in `Adjoint.lean` was written
  (early in the project) in *exactly* the shape — closed + extension + minimal +
  self-adjoint — that my s591 closure theorems slot into as an anonymous
  constructor. No restating needed; `⟨closure T, …⟩` typechecks directly.
- **Clean throughout:** no build errors this iteration — the s591 groundwork
  (`closure_graph`, `closure_isClosed`, `closure_isExtension`) made the API
  completion a matter of composition.

## Proof patterns discovered

- **A predicate defined as "∃ minimal witness" wants a concrete constructor.** The
  project's `IsEssSelfAdjoint` was an existential over an abstract `T_bar`;
  building the *concrete* `closure T` and proving the four clauses converts the
  existential into a constructor application — turning "there exists a closure" into
  "here is the closure." This is the same asserted→checked move as the rest of the
  session's work, one level up: abstract existence → explicit witness.
- **One topological lemma, two operator facts.** `closure_minimal` gives both
  "closable" (the closed graph is single-valued) and "minimal" (the closure sits
  under every closed extension) — graph-level topology carrying operator-level
  structure.

## Difficulty calibration

Rated easy-to-moderate composition on the s591 base, actually easy-to-moderate (matched) — clean,
no errors, ~30 LOC. The `IsEssSelfAdjoint` shape-match was a pleasant confirmation
that the early-project definition was well-chosen.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VIII.2 —
  essential self-adjointness as "the closure is self-adjoint"; the closure as the
  unique minimal closed (self-adjoint) extension. This session formalizes the
  "closure self-adjoint ⇒ essentially self-adjoint" direction with a concrete
  witness.

## In plain language
Picture the operator as a partly-drawn dot-to-dot sketch: a scatter of input-output points on paper. Taking its "closure" means inking in exactly the missing points that the existing dots are creeping toward, producing the tightest fully-joined outline that still runs through every original dot. This session proves that outline is the smallest one possible (any other complete outline drawn through the same dots must also contain it), that re-inking an already-complete outline adds nothing, and — the payoff — where the project had previously only promised "somewhere there exists a smallest complete, well-balanced version of this operator," it now hands over that exact object: here it is, it is the filled-in outline.
Analogy confidence: 74/100

## How this connects to the bigger picture

This closes a loop opened in s585. There, the Nelson analytic-vector *axiom* gave
`diagOp.IsEssSelfAdjoint` abstractly — an existential `∃ T_bar, …`. This session
makes that existential *constructive* from the other side: whenever one can show
the concrete `closure T` is self-adjoint, essential self-adjointness follows with
`closure T` as the explicit `T_bar`. The two meet at the self-adjointness of `T̄`,
which is the genuine analytic content (deficiency indices / Nelson). The
scaffolding around it — closed, extension, minimal — is now all concrete theorems,
not existential hand-waving. For the spectral pipeline this matters: the spectral
theorem and Stone's theorem run on the *self-adjoint closure*, and that operator is
now a constructible `UnboundedOperator` with a proved minimal-closed-extension
characterization.

## What should happen next

- **The self-adjointness of `D̄`** (`closure D` for the diagonal operator):
  combine `diagOp_isEssSelfAdjoint` (s585) with a uniqueness argument to identify
  the abstract `T_bar` of s585 with the concrete `closure D`, yielding
  `(closure D).IsSelfAdjoint`. Then the full spectrum `σ(D̄) = closure{λₖ}` via the
  bounded resolvent is the headline result this whole arc has been building toward.
- **`closure` minimality at the operator level** (not just graphs): upgrade
  `closure_idempotent_graph` to `closure (closure T) = closure T` via
  `UnboundedOperator.ext`.
- **`IsCore`**: `T.domain` is a core for `T̄` — `closure_isExtension` is half;
  the closure-of-the-restriction-equals-the-graph is the other.

## Open questions

- The forward direction (`T.IsEssSelfAdjoint → (closure T).IsSelfAdjoint`) needs
  identifying the abstract `T_bar` with `closure T` via mutual minimality
  (`T_bar` minimal and `closure T` minimal ⇒ equal graphs ⇒ equal operators). Is
  the `UnboundedOperator.ext` (graph-equality ⇒ operator-equality) enough, or does
  the self-adjointness transport require more than graph equality? (Self-adjoint
  is a domain+adjoint condition; graph equality should suffice since the adjoint
  is graph-determined.)

## Sorry status changes

None. 5 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/Closure.lean` (+5 declarations, +Adjoint
  import for the `IsEssSelfAdjoint`/`IsSelfAdjoint` link; now 13 declarations)

## Session audit

- Full build: green (8568 jobs).
- `assert_no_sorry` guards on all 13 Closure.lean declarations.
- `#print axioms`: clean (standard three).

## Activity log highlights

recon IsEssSelfAdjoint shape → 5 composition theorems on the s591 base →
minimal-closed-extension + ess-self-adjoint bridge → green + axiom-clean, no errors.
