# Session 785 — The doorway is cut, and the hinge told us how the door must travel

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean (8,669 — one new module) · **Open sorrys:** 8 · **Done:** 684 · **Permanent:** 26

## Goal

Layer-7 Stage 2: build the local-triviality layer `PrincipalBundle` never
had — dispatched with the consumer-decides rule as its *first*
instruction (write Stage 4's demands before fixing Stage 2's fields).

**Outcome:** Stage 2 complete — `LocalTriviality.lean`, +856 LOC, zero
walls, zero sorries, pure kernel, 30 guards — and the pre-write analysis
produced four decisions the obvious design would have gotten wrong, one
of which **reshapes Stage 4 before Stage 4 exists**.

## What we proved

`PhysProof/Geometry/FiberBundle/LocalTriviality.lean`:

- **`PrincipalBundle.LocalTrivialization U`** — an equivariant fibrewise
  trivialization over an open patch, in **total-function** shape
  (`toFun : P → M × G` with junk off-source), plus the `coord`/`sect`
  API, `smul_sect`, `eq_of_coord_eq`, continuity, and `restrict`.
- **`LocallyTrivialPrincipalBundle`** — the bundle extended with an
  **indexed** open cover and a trivialization per patch; and with it
  `localSection_exists` **carrying continuity** (the pre-existing
  `LocalSection` record has no continuity field, so the honest statement
  had to be spelled out rather than reused).
- **Transitions at the new grade** — `transition i j x` with
  `transition_cocycle`, `coord_eq_coord_mul_transition`,
  `continuousOn_transition`, `sect_eq_transition_smul`, and the explicit
  pin `transition_eq_transitionFunction` relating it to the repo's
  existing section-based transition.
- **`Trivialization.toLocallyTrivial`** — a global trivialization gives a
  one-patch instance (so the new structure is inhabited and generalizes).
- **`exists_subdivision_along_path`** — landed as a *theorem*, not a
  probe: it runs the whole Stage-4 subdivision against the real field
  shape and returns `t : ℕ → ℝ`, `idx : ℕ → ι`, and window containment in
  **real** coordinates (the shape Stage 1's glue consumes). Plus
  `seam_mem_overlap`: seams sit in overlaps for free, because the windows
  are closed and share endpoints.

## What we advanced but didn't complete

**Stage 3** — chart-local `[0,1]` existence by subdivision (the first
consumer of Stage 1's glue), then **Stage 4** with its plan already
corrected (below).

## What worked / what didn't

- **The consumer-decides rule, tenth application, four non-obvious
  returns.** (D1) The cover must be **indexed**: Mathlib's ready-made
  unit-interval partition engine is indexed, and its `sUnion` siblings
  return a set *member* rather than an index, which would drag a
  membership proof into every Stage-4 window. (D3) **Total functions, not
  subtype homeomorphisms**: Stage 4 composes `sect` with a path, and the
  dependent shape forces `MapsTo` surgery at every composition. (D4) The
  transition multiplies on the **right** and is the **inverse** of the
  repo's existing section-based one — pinned explicitly rather than
  silently identified. (D5) **The finding that reshapes Stage 4**: last
  shift's seam hypothesis is *not* dischargeable by restarting the lift
  in the next chart, because the two charts' connection fields differ by
  the gauge law `A_j = g⁻¹A_i g + g⁻¹dg`. Stage 4 must **transport then
  splice**, and `coord_eq_coord_mul_transition` is the transport.
- **A non-deliverable named rather than smuggled:** differentiability of
  the transition function is smooth-grade work and the module says so.
- **My own error, caught by a tell rather than by attention.** I had
  `cd`'d into the agent's worktree to check progress; the shell kept that
  directory, so my integration `cp` copied a file onto itself ("are the
  same file"), my verification build compiled the *agent's* tree, and
  `HEAD` read as a branch I never checked out. Nothing was lost — but for
  two calls I believed a file was integrated and green when the main tree
  had never seen it. Recorded as a memory: peek with `git -C`, integrate
  with absolute paths, print tree and branch first.
- **The `prop-2026-08-02-005` trap reproduced independently** (the
  pre-commit guard's standalone scan erased `proof_kind` from 33
  records); the agent declined to stage it and restored. Second
  reproduction in two sessions — the proposal stands on evidence now.

## Proof patterns discovered

- **Derive the consumer's demand, then choose the representation.** Four
  representation choices here (indexed vs set-of-sets, total vs subtype,
  transition handedness, cover primitive vs derived) were each decided by
  one sentence of downstream need. None was decidable from the structure
  in isolation.
- **Pin the relationship between a new definition and its old sibling
  rather than identifying them.** The two transitions are mutually
  inverse; a silent identification would have been a latent sign error.

## Difficulty calibration

- Stage 2: priced (ii) 250–400 LOC, actual 856 (≈2.3× over) — **proof
  bodies ~90 lines, every tactic block ≤ 12**. Third consecutive stage
  where the argument came in under the low end and the naming and prose
  set the size; here the prose *is* the D1–D7 analysis, i.e. the most
  load-bearing artifact of the shift.

## Literature

Mathlib's `exists_monotone_Icc_subset_open_cover_unitInterval`
(`Topology/UnitInterval.lean:481`) and `lebesgue_number_lemma_of_metric`
— the subdivision engines; `Bundle.Trivialization` (field layout stolen,
no inheritance). Kobayashi–Nomizu Vol. I §I.5 for the local-triviality +
transition-cocycle presentation this layer formalizes.

## Formalization insights

- **`open scoped unitInterval` reserves `σ`** (`unitInterval.symm`), so
  any binder named `σ` in such a file is a *parse* error — a repo-wide
  trap worth knowing, since `σ` is the natural name for a section.
- **The existing `LocalSection` record carries no continuity field**, so
  "local sections exist" had to be stated with `ContinuousOn` explicitly
  rather than by inhabiting the record — the honest statement is the
  longer one.

## In plain language

The doorway is cut and framed. Then the survey of the frame said
something about the hinge nobody had asked: the door cannot simply be
re-hung on the far side of the wall — it must be carried *through* the
opening and rehung with the same swing, because the two rooms hang their
doors to different conventions. That is one sentence, it changes the next
job's method entirely, and it was found by asking what the next job would
need before deciding what this one would build.

Analogy confidence: 87/100

Doorway/frame for the local-triviality layer and "different conventions
per room" for the gauge law are faithful; "carried through and rehung"
is exactly transport-then-splice. Understated: the hinge finding is a
*negative* result (a route that cannot work), which is worth as much here
as a positive one and is easier to draw than to value.

## How this connects to the mass gap

Parallel transport is the geometric half of gauge theory; this layer is
the first structure in the repository over which "solve the lift in a
chart" is a stateable sentence. The spectral half closed last night; the
two halves meet at the Yang-Mills Hamiltonian.

## What should happen next

1. **786: Stage 3** — chart-local `[0,1]` existence by subdivision past
   Mathlib's `mul_max_le` smallness, consuming Stage 1's glue and Stage
   2's `exists_subdivision_along_path`.
2. Then **Stage 4 with the corrected plan** (transport then splice).
3. **Mischa: six proposals** (lifecycle trio, spectral Stage-5 deletion,
   sorry-db integrity — now with two independent reproductions —
   annotated 30-003), the standing cluster, the Stage-3 valve, the
   keyring credential.

### Previous predictions

s784 predicted Stage 2 MEDIUM 250–400 with the equivariance field shape
as the named risk, and said "watch instead for the naming layer around
local sections" — the naming layer was indeed the size, and local
sections specifically needed the honest continuity restatement.

### Predictions for next session

- Stage 3: MEDIUM-HARD, 250–450 LOC (bank's (ii)). Key risk (named, and
  per this arc's record likely wrong): uniform Lipschitz bookkeeping
  across subintervals. Watch instead for the induction's *statement*
  shape — how the partial lift is carried from window to window.

## Open questions

- Should Stage 3's induction carry the lift as a function on
  `Set.Icc 0 (t n)` or as a total function agreeing there? (Stage 1's
  glue takes total functions with junk; consistency argues total.)

---

## Sorry status changes

None. 8 open, 684 done.

## Session audit (23 dimensions)

- **Build:** 8,669 green in the main tree after the corrected
  integration; three kernel-closure checks pure.
- **Honesty:** the transition's relationship to its sibling pinned rather
  than assumed; the non-deliverable (transition differentiability) named;
  the continuity of local sections stated rather than inherited; my own
  cwd error recorded in the journal and in memory rather than quietly
  fixed.
- **Parallelism:** sixth shift; integration by copy — *after* the
  cwd correction.
- **Emissions:** strategy + proved with PLG; heartbeat 506.

## Files modified

- `PhysProof/Geometry/FiberBundle/LocalTriviality.lean` — NEW (+856)
- `PhysProof.lean` (registration) · `PrincipalBundle.lean` (graph edge +
  strengthened bridge)
- `META/horizontallift-program-2026-08-02.md` — §5e · memory · journal + SVG

## Activity log highlights

- [09:4x] strategy **stage2**: cut the doorway, consumer-decides first
- [10:1x] proved **local_triviality**: the bundle has charts; D5 reshapes Stage 4
