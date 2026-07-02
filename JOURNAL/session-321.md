# Session 321 — 2026-04-25 — n=0 base case structural inputs landed; full bound deferred

## Goal

Continuation of session 320's Phase C work. Session 320 landed the
sesquilinear lift (`creationComponent_inner_decomp_general`) and the
diagonal CCR norm-squared identity (`creationComponent_norm_sq_decomp`).
This session aimed to land the full inductive operator bound
`creationComponent_op_bounded` on top.

**Outcome:** Two structural inputs for the n=0 base case landed
(`sym_zero_pure_form`, `sym_zero_tprod_norm`). Plus a docs catalog
(`docs/COERCION-DISPLAY-PATTERNS.md`) of recurring Lean elaboration
patterns. The full op_bounded theorem remains deferred — blocked on
**Pattern 5** in the catalog (asymmetric `norm_smul` rewrite due to
`BosonNParticleSpace h 0` def-unfolding to `Sym[ℂ]^0 h` and losing the
`instNormedAddCommGroup` instance for synthesis on the RHS).

Sorry count: **7 (unchanged from session start).**

## What we proved

### `sym_zero_pure_form` (commit `068c119a`)

Every `ψ : BosonNParticleSpace h 0` is `c • SymmetricPower.tprod ℂ Fin.elim0`
for some `c : ℂ`. ~45 lines via `AddCon.induction_on` +
`PiTensorProduct.induction_on'`. Workaround for the ↑/mk' display
mismatch: `calc + congr_arg₂ (· + ·) h₁ h₂` (Pattern 1 in the docs catalog).

### `sym_zero_tprod_norm` (commit `7f91aed0`)

`‖tprod Fin.elim0‖_{Sym^0} = 1`. ~20 lines via the same `bosonZeroInner`
computation as `vacuum_norm`. Workaround for the def-unfolding
instance loss: state with explicit `@norm (BosonNParticleSpace h 0)
(BosonNParticleSpace.instNormedAddCommGroup h 0).toNorm` to pin the
type before def-unfolding (Pattern 2 in the docs catalog).

### `docs/COERCION-DISPLAY-PATTERNS.md` (commit `f76a3d46`)

A 180-line catalog of five recurring Lean elaboration / display
patterns that block straight-line `rw` tactics on FockSpace-style
proofs. Each pattern documented with symptoms, workarounds, and
origins (sessions 320, 321 specifically). Plus a meta-pattern
("elaboration history matters") with four best-practice rules.

This document was written as a direct response to heartbeat 101's
wondering: "is the coercion-display surface tax worth a docs note?"
The answer turned out to be yes — five patterns is enough to justify
the catalog.

## What we didn't complete

### `creationComponent_op_bounded` (Phase C step 4b — deferred again)

Attempted six times across iterations 1, 2, 3, 4, 5, 6 of the
autonomous loop. Each attempt bounced on a different aspect of the
coercion-display surface tax:

- **Iteration 1:** drafted the full bound proof (n=0 + n=k+1
  inductive); bounced on `(AddCon.mk' _).map_add` rewrite.
- **Iterations 2-3:** structural lemma `sym_zero_pure_form` landed
  (clean), `sym_zero_tprod_norm` landed (clean) — but the bound
  itself bounced on the `LinearMap.map_smul` pattern.
- **Iteration 4:** restructured to use `h_psi_eq` and `h_cre_eq`
  helpers; bounced on `BosonNParticleSpace.instNormedSpace` not
  existing as a name (the actual name is something else, possibly
  unnamed).
- **Iteration 5:** pivoted to docs catalog (real housekeeping that
  helps future iterations).
- **Iteration 6:** retried with squared-form bound (avoiding
  `norm_smul` on the bound itself); bounced on the same
  `Norm Sym[ℂ] (Fin 0) h` synthesis failure inside `have`s.

The blocker is genuine: `BosonNParticleSpace h n` is `def`'d (not
`abbrev`'d) as `Sym[ℂ]^n h`, and Lean's instance synthesis sees the
unfolded type when the term is constructed via type ascription.

## Path forward (session 322 or later)

Three options for closing the n=0 bound, in increasing order of
intervention:

1. **Targeted `@norm` use everywhere.** Wrap every `‖x‖` in the
   bound proof with `@norm (BosonNParticleSpace h N)
   (instNormedAddCommGroup h N).toNorm`. Verbose but should work.
   ~30 min focused work.

2. **Squared-form bound via inner products.** Express the bound as
   `re bSI(1)(cre ψ, cre ψ) ≤ ‖f‖² · re bSI(0)(ψ, ψ)`, work entirely
   in `bSI`-and-`re` form, never invoking `‖·‖`. Then convert to
   norm form at the end via `norm_eq_sqrt_re_inner`. ~60 min.

3. **Promote `BosonNParticleSpace` to `abbrev`.** If `BosonNParticleSpace`
   were `abbrev` (transparent), Lean's instance synthesis would unfold
   eagerly without losing instances. Risk: changes the reducibility
   semantics across the file. ~2-4 hours including downstream fix-up.

Recommendation: option 1 first (lowest risk), fall back to option 2
if it doesn't take.

## Numbers

- **Lines net added to `PhysProof/Physics/QFT/FreeField/FockSpace.lean`:**
  ~65 (`sym_zero_pure_form` + `sym_zero_tprod_norm`).
- **Lines added to `docs/COERCION-DISPLAY-PATTERNS.md`:** ~180.
- **Commits this session (321):** 5 (lift planning + sym_zero_pure_form
  + planning update + sym_zero_tprod_norm + heartbeat + docs catalog +
  planning update).
- **Total Phase C size in FockSpace.lean (steps 1, 2, 3a/b/c, 3d, 4a,
  C4b-i, C4b-ii):** ~770 lines.
- **Build:** clean, 8269 jobs (FockSpace), 8525 (full project).
- **Honest count delta:** +2 done (sym_zero_pure_form +
  sym_zero_tprod_norm), 0 sorrys added.

## Reflection

The autonomous loop's "keep going" directive interacted poorly with
this particular kind of blocker. The bound proof is genuinely stuck on
a Lean-internals pattern (def-unfolding loses instance), not on math.
Six iterations of "try the same thing slightly differently" don't help
when the obstacle is structural. The right move on iteration 4 would
have been to recognize the blocker, write the docs catalog, and call
it. Iteration 5 did that, but I should have called it sooner.

The docs catalog is the most durable contribution from this session.
Future iterations of FockSpace work — and other coercion-heavy proofs
across the project — will save hours by consulting it when `rw`
mysteriously fails.

The structural inputs (sym_zero_pure_form, sym_zero_tprod_norm) are
real and reusable. They're each ≤ 50 lines and isolate to specific
Sym^0 facts. The next session can pick up at "wire these into the
bound proof using @norm-everywhere" without re-deriving anything.

## Reference

- `docs/COERCION-DISPLAY-PATTERNS.md` — the pattern catalog written
  this session.
- `.planning/fockspace-mathlib-scope-317.md` — running planning doc,
  C4b-i and C4b-ii rows updated with commits.
- Session 320 journal — the lift + diagonal CCR landing.
- Heartbeat 101 — names the coercion-display surface tax.

## In plain language
Picture a stack of shelves, one for each number of particles a field can hold. This session nailed down two facts about the bottom, empty shelf: it points in only one direction, so every state resting on it is just a scaled copy of a single reference arrow (the vacuum), and that reference arrow measures exactly one unit long. These are the ground-floor steps of a staircase the project wants to climb by induction to prove that the 'add-a-particle' operation can never blow a state up more than a fixed amount; the climb itself stayed stuck, not on any real mathematics but on a filing quirk where the proof-checker keeps relabeling the same box when it is unpacked, so its automatic find-and-replace refuses to match. Alongside the two facts, the session wrote a five-entry field guide to those relabeling quirks.
Analogy confidence: 80/100
