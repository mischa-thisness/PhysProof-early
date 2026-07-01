# Session 426 — 2026-05-07

## Goal

Iter-5 of the autonomous loop. Briefing again reported regime LAND
(unchanged from iters 2–4). Per s397 charter, redirect to charter
build queue. With the three vector-subspace closure properties of
the analytic vectors landed in iters 2–4 (zero, smul, add), the
natural continuation is the `Submodule ℂ H` lift — packing the
three closures into a single Mathlib-facing type. Pure proof work,
no new axioms, ~30 LOC.

## What we landed

One file extended (~30 new LOC), no new axioms, three new sorry-free
declarations.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `analyticSubmodule` (def, ~10 LOC): the `Submodule ℂ H` whose
  carrier is `analyticVectorSet T`. Fields: `carrier := analyticVectorSet T`,
  `zero_mem' := zero_mem_analyticVectorSet T`,
  `add_mem' := analyticVectorSet_add_mem`,
  `smul_mem' c _ hx := analyticVectorSet_smul_mem c hx`. The
  one-line eta-expansion on `smul_mem'` is needed because Lean
  can't unify the implicit `T` of `analyticVectorSet_smul_mem`
  with the specific `T` of the Submodule field signature without
  the explicit pattern.
- `analyticSubmodule_coe` (`@[simp]` lemma, 2 LOC): the underlying
  `Set H` of `analyticSubmodule T` is definitionally
  `analyticVectorSet T`. Bridge identity by `rfl`.
- `mem_analyticSubmodule_iff` (lemma, 2 LOC): membership in
  `analyticSubmodule T` is iff the vector is an `AnalyticVector`.
  Iff via `Iff.rfl`.

**The four-iteration arc on AnalyticVector.lean is now operationally
complete.** From scaffold (iter-2) to closure properties
(iters 3-4) to Submodule lift (iter-5):

| Layer | Iter | Decl | Net |
|-------|------|------|-----|
| structure + axiom | 2 | `AnalyticOrbit`, `AnalyticVector`, `nelson_…axiom` | +1 axiom |
| zero | 2 | `zero_isAnalyticVector` | +1 lemma |
| smul | 3 | `AnalyticOrbit.smul`, `AnalyticVector.smul` | +1 def, +2 lemmas |
| add | 4 | `AnalyticOrbit.add`, helper, `AnalyticVector.add` | +1 def, +1 helper, +2 lemmas |
| Submodule lift | 5 | `analyticSubmodule`, `_coe`, `_iff` | +1 def, +2 lemmas |

Total file: 1 axiom + 1 structure + 5 defs + 1 helper + 9 lemmas,
~445 LOC. No sorrys, no transitive sorrys, build clean.

## What we did NOT prove

- **Discharge of `nelson_analytic_vector_ess_self_adjoint_axiom`**.
  Still a principled named axiom with the iter-2 retirement plan.
  All four closure / lift iterations are *upstream* of the axiom
  — they make the analytic vector set algebraically tractable, but
  Nelson's theorem itself remains a stated result.
- **Density-related lemmas** (e.g. `analyticSubmodule_dense_iff`).
  With the Submodule lift in hand, downstream callers can use
  `Submodule.IsDense` / `Submodule.span_dense` etc. directly. A
  thin lemma showing `(analyticSubmodule T).IsDense ↔
  HasDenseAnalyticVectors T` would make the bridge explicit. ~10 LOC,
  deferred.
- **One-parameter unitary group infrastructure** (the next named
  Layer 1 charter target). Separate ~250 LOC scaffold file.

## Difficulty calibration

`analyticSubmodule`: rated trivial, actually trivial — ~10-15 minutes
predicted for the Submodule pack given the three closure lemmas are in
hand; actual ~15 minutes
including one Lean elaborator friction — Lean couldn't unify the
implicit `T` of `analyticVectorSet_smul_mem` with the `Submodule`
field signature; needed eta-expansion `smul_mem' c _ hx :=
analyticVectorSet_smul_mem c hx` instead of direct field
assignment. Fixed in 60 seconds once the error message
(`?m.34`/`?m.35` metavariables for `T` and `x`) named the issue.

The `add_mem' := analyticVectorSet_add_mem` direct assignment
worked first try because the Submodule's `add_mem'` signature has
both `{a b}` implicit, matching my lemma's `{x y}` implicit. The
`smul_mem'` mismatch was specifically the implicit `{x}` after
explicit `c` — Lean's elaborator handled it differently.

## What worked

- **The three-iteration setup paid out.** Iter-2 axiom + iter-3
  smul + iter-4 add gave me three exact-shape lemmas matching
  Submodule's three closure-mem fields. Iter-5 was a 30-LOC
  pack-and-bridge that wouldn't have been tractable without the
  prior iterations.
- **`@[simp]` on `analyticSubmodule_coe`.** Marking the
  carrier-equals-analyticVectorSet identity as a simp lemma
  surfaces it for any `simp`-driven proof that lands at the
  Submodule's coercion. Cheap; high-value.
- **Eta-expansion fix for `smul_mem'`.** When Lean's structure
  field assignment fails on implicit-arg unification, expand the
  field as a lambda explicitly binding the explicit args
  (`c _ hx := ...`). Reusable trick for any
  `Submodule`/`Subgroup`/etc lift.

## Proof patterns

- **Submodule lift via three closures.** With
  `zero_mem_S : 0 ∈ S`, `add_mem_S : a ∈ S → b ∈ S → a+b ∈ S`,
  `smul_mem_S : ∀ c, x ∈ S → c•x ∈ S`, the `Submodule R M` is
  one anonymous-constructor away. Field signatures may need
  eta-expansion when implicit-arg unification fails.
- **`Iff.rfl` bridge for definitional membership equivalence.**
  When a Submodule's carrier is definitionally a predicate-set,
  `mem_S_iff_P : x ∈ S ↔ P x` proves by `Iff.rfl`. Cheap.

## Sorry status changes

None. Open count unchanged at 3 (paper-§8 permanent admissions).
Axiom count unchanged at 123 (no new axioms this iteration).
+3 sorry-free declarations.

## What we proved

Three sorry-free declarations:

- `analyticSubmodule` — the `Submodule ℂ H` lift
- `analyticSubmodule_coe` — carrier identity (simp)
- `mem_analyticSubmodule_iff` — membership equivalence

## What we advanced

- Charter Layer 1: AnalyticVector.lean now exposes both the raw
  predicate API (`analyticVectorSet`) and the Mathlib-facing
  Submodule API (`analyticSubmodule`). Downstream callers can
  pick the form that suits their proofs.
- Subspace structure: 3/3 closures + Submodule lift complete. The
  four-iteration arc on AnalyticVector.lean is operationally done.
- No new axioms, no new sorrys.

## Formalization insights

The Submodule's `smul_mem'` field signature
`∀ (c : R) {x : M}, x ∈ carrier → c • x ∈ carrier` doesn't unify
directly with my lemma's signature `(c : ℂ) (hx : x ∈ ...) : c • x ∈ ...`
under implicit `{T} {x}` binders, despite the explicit-arg order
matching. The fix is eta-expansion. This is a small but real
elaborator-friction cost when porting a custom predicate to a
Mathlib structure type — worth knowing as a recurring pattern.

The carrier identity by `rfl` (`analyticSubmodule_coe`) is the
cleanest bridge. Subsequent simp invocations that hit
`(analyticSubmodule T : Set H)` will rewrite to
`analyticVectorSet T` automatically. This is the Submodule
equivalent of `Subtype.coe_mk` for the carrier.

## Literature

No new citations. Internal references:
- `docs/YANG-MILLS-CONSTRUCTION.md` §1 Layer 1.
- AnalyticVector.lean iters 2-4 (predecessor work).
- Mathlib's `Submodule`, `AddSubmonoid`, `SubMulAction` structures
  (the field signatures we matched).

## In plain language
Earlier sessions had verified three rules about a special collection of vectors: that the zero vector belongs, that adding two members yields another member, and that rescaling a member yields a member. This session staples those three inspection slips into a single official "this is a subspace" certificate, so downstream proofs can hand the whole collection around as one certified unit instead of re-checking each rule every time they use it. The one fiddly moment was getting the rescaling slip to fit the certificate's standard form, which needed a small rewording of how the rule was stated.
Analogy confidence: 80/100

## Open questions

- **Is `(analyticSubmodule T).IsDense ↔ HasDenseAnalyticVectors T`
  worth proving as a one-line lemma?** Yes, probably. It's the
  smoothest bridge from the Submodule API to Nelson's hypothesis.
  ~5 LOC. Deferred to a future iteration only because adding it
  this iteration would feel like padding past a clean stopping
  point.
- **What's the next Layer 1 priority after AnalyticVector?**
  The charter §1 has named: (a) one-parameter unitary group
  infrastructure; (b) `weighted_stepFun_L2_convergence` retirement
  (Mathlib-debt); (c) iterDomain/iterApply machinery if a future
  call site needs explicit `T^n x`. Of these, (a) is the most
  scaffold-pattern-friendly (similar shape to AnalyticVector.lean)
  and would be ~25-minute iteration scope.
- **Should iter-6 be a different Layer entirely?** Five
  iterations on Layer 1 in one autonomous-loop session is
  substantial. Variety might be worth pursuing — Layer 7 ODE
  axioms (Picard-Lindelöf retirements, Mathlib has the result so
  it's a wrapper) could be a clean reset. Or Layer 6 Killing-Cartan
  factor. Either would have a different shape from the
  scaffold-then-closure rhythm.

## Audience

What this iteration built: the analytic vectors of an unbounded
operator now form a complex linear subspace of the Hilbert space,
exposed as a `Submodule ℂ H`. The mathematical content of the
last four iterations: starting from a textbook predicate ("vectors
that the Hamiltonian acts on infinitely many times with a bounded
power-series rate"), constructed a structure carrying the orbit
data, proved the predicate is closed under the three vector-space
operations, and packaged the result so downstream callers can
treat it as a subspace rather than a raw predicate.

The four iterations averaged ~25 minutes each, which is the
sweet spot for autonomous-loop iterations: long enough to do
substantive work, short enough to commit atomically and let the
next iteration start fresh. The arc shape (scaffold → closure-1
→ closure-2 → closure-3 → lift) is deliberately layered:
each iteration produces something the next one consumes.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- File now: 1 axiom + 1 structure + 5 defs + 1 helper + 9 lemmas,
  ~445 LOC, sorry-free.
- Build: `lake build` clean (1 minor elaborator fix on smul_mem'
  field signature, 60 seconds).
