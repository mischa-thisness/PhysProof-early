# Session 849 — 2026-08-16 (the last matrix brick, and a Grok review priced against the tree)

## Goal

Mischa pasted an external review (Grok) of the whole repository — six areas,
from "finish `matrixLift_chained_exists`" to "create `Analysis/Measure/Cylindrical.lean`"
to "harden the honesty tooling" — and asked for review, consideration, and a
plan. The session ran in two halves: (1) verify every Grok claim against the
live tree before believing it (three read-only audit agents, all 40 mandated
docs read first, one plan file, one artifact Mischa opened in the browser),
then (2) execute the approved scope — Phase 0 (the interval-chaining brick,
CLAUDE.md Next Priority #1) and Phase 1 (five tooling gaps the audit confirmed).
**Outcome:** the review was strategically right and about half factually
stale; Phase 0 landed kernel-pure in three build iterations; all five Phase 1
items landed; Phase 2 (charter Layers 3/4) is filed as `prop-2026-08-17-001`.
Four commits, one dead dashboard panel brought back to life, one new
kernel-truth instrument with a real first-run finding.

## What we proved

- **`matrixLift_chained_exists`** (`MatrixHorizontalLift.lean`) — full-interval
  existence for the matrix-grade lift ODE `g' = -A(t)·g` on ALL of `[0, T]`,
  arbitrary `T ≥ 0`, from `ContinuousOn A (Icc 0 T)` + `‖A t‖₊ ≤ C` alone. The
  `a`, `L`, `hstep` (step-bound) premises of `matrixLift_exists` are gone.
  Kernel-pure (`propext`, `Classical.choice`, `Quot.sound`). ~130 proof LOC.
- **`matrixLift_exists_short`** — one Picard-Lindelöf instance covers any
  interval with `C·(s₁−s₀) ≤ 1/2`, from any initial value: ball radius
  `‖g₀‖+1`, field bound `C(2‖g₀‖+1)`, so `L·h ≤ a` is automatic. This is the
  lemma that retires the step-bound premises.
- **`hasDerivWithinAt_glueAt`** — generic: two solutions of `g' = v t (g t)` on
  `[a,b]` and `[b,c]` agreeing at `b` glue (`glueAt b g₁ g₂`) to a solution on
  `[a,c]`. Mechanism: at `t` strictly on one side the far interval is not in the
  closure, so `HasFDerivWithinAt.of_notMem_closure` makes that one-sided
  derivative vacuous; only at the junction do both carry content and
  `HasDerivWithinAt.union` joins them. Reusable for any time-dependent field.
- **`latticeMassGap_transferEv_eq_massGap_2D_SUN`** (`TransferMatrix.lean`) —
  the transfer-matrix 2-D export equals `massGap_2D_SUN` of `YangMills2D.lean`
  across a real import edge (rfl + one rewrite). Pins a docstring claim as a
  theorem.

Both named matrix-grade bricks (unitary-stay s848, chaining s849) are now
landed. The module was also NOT imported from `PhysProof.lean` root until this
session — its eight `assert_pure_kernel` guards had never run in a full build.
Imports narrowed (nuclear `import Mathlib` → 10 targeted), root-wired, full
build 8687 clean.

## What we advanced but didn't complete

- **Grok's review, claim by claim** — the plan file
  (`~/.claude/plans/grok-gave-us-some-giggly-boot.md`, artifact published)
  carries the verdict table. Correct and genuinely absent: `Cylindrical.lean`
  (Minlos) and `HilbertGaussian.lean` (charter L3/L4 entry points, still
  unwritten). Half-right: L4 should EXTEND `FunctionalIntegral/GaussianMeasure.lean`
  (863 L, 0 sorry, `GaussianMeasure` + Cameron–Martin already there), not
  duplicate it; "finish tempered distributions" is only true for the BHW /
  edge-of-the-wedge tier. Wrong as stated (stale headers): `MassGapFromLattice.lean`
  has 0 sorry tokens and the Haar→L² instance exists at :399; `HasMassGapB` is
  already representation-independent; the 2-D regression lock and the DAG
  status linter already exist. Filed Phase 2 as `prop-2026-08-17-001` (L2, new
  directories).
- **Phase 3 items untouched by design**: `spectralPVM_exists_axiom` migration
  (~500–800 LOC), `transferMatrix_contraction_axiom` (~150 LOC in-house Schur
  test), Nelson steps 3–5.

## What worked / what didn't

- **Grep before build.** The s848 open question ("does Mathlib have an
  `Icc`-concatenation combinator?") was answered in one grep: no — only
  `Geometry/Manifold/IntegralCurve/UniformTime.lean`'s `piecewise` for
  autonomous manifold curves on `Ioo`. Logged as the first attempt; the bespoke
  route was then a decision, not a guess.
- **The junction risk did not materialise.** s848 predicted "junction
  within-set bookkeeping" as the key risk. It was two `by_cases` and one
  `.union`. What cost the three build iterations was elaboration plumbing: a
  `where`-binder whose type stayed a metavariable (fixed by `refine ⟨…⟩`), a
  `Set * ℝ` parse (`Icc 0 (x+1) * h`), and a `Subtype.val` coercion under `max`
  (fixed by `dsimp only`).
- **Verify the reviewer against the code, not the prose.** Grok had read
  `diffRationale:`/NARRATIVE headers dated 2026-03 that the files themselves flag
  as stale at :1656–1683. Every "open sorry" it named in `MassGapFromLattice`
  was `done` in `.sorry-db`. The audit agents caught this in minutes; acting on
  the review as written would have re-proved a Haar→L² instance that exists.
- **What didn't:** the emit PLG flag placement. Three, then two more, cognitive
  events landed with `SCHEMA_WARN` because `--plg-conf N` sat inside the message
  quotes — after a memory note about exactly this. The fix that finally held is
  a *form* change (message in a shell variable, flags after), not a reminder.

## Proof patterns discovered

- **Vacuous far side.** For `HasDerivWithinAt f f' s x` with `x ∉ closure s`,
  `HasFDerivWithinAt.of_notMem_closure` closes it for any `f'`. Gluing two
  `Icc` solutions therefore needs real content only AT the seam:
  `(left).union (right)` with `Icc_union_Icc_eq_Icc`. Use whenever solutions on
  adjacent closed intervals must be joined.
- **Ball radius from the initial value.** `IsPicardLindelof` with
  `a := ‖g₀‖₊ + 1`, `L := C·(2‖g₀‖₊ + 1)`, `r := 0` turns the step arithmetic
  `L·h ≤ a` into `C·h ≤ 1/2`, uniform in `g₀` — the parameter that made a
  single instance "local" is chosen away, and chaining is then a plain
  induction with `N = ⌈2CT⌉₊ + 1`.
- **`refine ⟨…⟩` over `where` for Prop-structures with dependent binders**
  when a later field's binder type must be known before a `have` inside it.

## Difficulty calibration

- `matrixLift_chained_exists`: predicted MEDIUM ~120 LOC (s848). Actual
  MEDIUM, ~130 proof LOC, 3 build iterations. Cost was in the wrong place
  (elaboration, not junctions) — accurate size, misattributed risk.
- Phase 1 tooling: predicted "cheap"; actual ~5 commits' worth including two
  detector calibration fixes (private-name scan, two-component axiom names).
  Cheap in Lean terms, not in verification terms.

## Literature

- **Global Picard–Lindelöf for globally Lipschitz fields on Banach spaces** —
  the textbook statement our theorem instantiates at the Banach-algebra grade:
  a field Lipschitz in the state variable (uniformly on the time interval) has
  a solution on the WHOLE interval, in any Banach space
  ([Wikibooks, *The Picard–Lindelöf theorem*](https://en.wikibooks.org/wiki/Ordinary_Differential_Equations/The_Picard%E2%80%93Lindel%C3%B6f_theorem);
  [Wikipedia](https://en.wikipedia.org/wiki/Picard%E2%80%93Lindel%C3%B6f_theorem)).
  Mathlib formalizes only the LOCAL ball form
  ([`Mathlib.Analysis.ODE.PicardLindelof`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/PicardLindelof.html));
  this session's `matrixLift_chained_exists` is the global-for-linear corollary,
  proved by chaining rather than by re-running the contraction in a weighted
  norm.
- **Sharpness of the step bound** — [arXiv:2110.00999, *Optimal version of the
  Picard–Lindelöf theorem*](https://arxiv.org/pdf/2110.00999) shows how far the
  local existence time can be pushed; our route sidesteps optimality entirely
  by choosing the ball radius from the initial value.
- **Linear systems** — Hartman, *Ordinary Differential Equations*, Ch. IV
  (module ref); Reed–Simon II §X.12 for the propagator viewpoint (s848 entry
  stands).

## Formalization insights

- **`Name.getRoot` lies about private names.** A mangled private constant is
  `_private.<Module>.0.PhysProof.foo`; `getRoot` is `_private`, so a
  project-scope filter on it silently drops every private declaration. The
  census's first run showed this as 64 "unresolved" sorry-db names. `generate-guards.py`'s
  kernel-sorry query has the same blind spot (harmless there — guards name
  public decls — but worth knowing).
- **A file not reachable from the root import is a guard that cannot fire.**
  `lakefile.toml` has no globs; `lake build` reaches only root-transitive
  modules. Eight `assert_pure_kernel` guards sat armed and unwired for two
  sessions while "8686 clean" was reported. A detector for "PhysProof/**/*.lean
  not transitively imported from `PhysProof.lean`" is the natural follow-up.
- **The dashboard read a key nothing sent.** `/axiom-simulator` consumed
  `a.dependents || a.unblocks || a.affects`; `push-dashboard.sh` shipped
  stratification entries with none of those. Every axiom rendered "No tracked
  dependents" since the panel shipped. Two-thirds of Grok's "axiom impact
  report" existed; the missing third was one wire and one 3-second census.

## In plain language

Someone from outside walked through the workshop and left a list of what
looked unfinished. Some of it was right — two rooms the blueprint names are
still empty. Some of it was reading old signs on doors that had been
repainted long ago. So the day was: check every item against the actual room,
keep what survives, and do the first thing on the list — the last piece of a
staircase, joined from short precut flights, where the feared hard part (are
the landings flush?) turned out to be trivial because on either side of a
landing there is simply no other flight to be flush with. Then five small
repairs to the inspection tools: a monitor that had never been plugged in now
shows readings; a new instrument counts how many "made from scratch" labels
have an ingredient the kitchen openly lists as unsourced (seven).

Analogy confidence: 76/100
Breaks down where: "landings flush" hides that the seam is a statement about
one-sided derivatives (vacuous on the far side, not bolted); the "unsourced
ingredient" image makes `sorryAx` sound like a supply problem when it is a
declared, honest gap the kitchen chose to keep visible.

## How this connects to the mass gap

The matrix-grade horizontal lift is now complete on any interval — existence
(chained), uniqueness (Gronwall), unitary-stay — for `G = U(n)` inside its
ambient Banach algebra, riding Mathlib's ODE API with ~200 LOC of in-house
seam work. That is the parallel-transport primitive charter Layer 7 needs for
holonomy and Wilson loops in the matrix representation, priced at two orders
of magnitude below the ~900-LOC manifold quote. The bundle-grade twins
(`horizontalLift_exists`/`_unique`, honest open since s840) are still the
gap; the matrix probe is what makes the SU(N) route to them look like a type
bridge rather than a Picard–Lindelöf build. On the tooling side, the
genuine-closure census makes visible that the headline `genuine` count is a
proof-FORM verdict — 7 of 577 genuine-done declarations are sorry-poisoned
through those very same open twins — which is exactly the honesty the Clay
road needs to keep pricing itself correctly.

## What should happen next

1. **`prop-2026-08-17-001` (Phase 2)** — `Analysis/Measure/Cylindrical.lean`
   first (types + Kolmogorov extension + Minlos as charter-cited axiom), reading
   OSforGFF's nuclear-space route before designing types; then extend
   `GaussianMeasure.lean` toward the free scalar field on `𝒮′(ℝ⁴)`. Multi-session.
2. **Un-imported-module detector** (cheap, L2 blanket): flag any
   `PhysProof/**/*.lean` not reachable from `PhysProof.lean`. The s847–848
   guards were the second sighting of this class after the s840 `assert_*`
   audit; a detector ends it.
3. **The 7 sorry-poisoned `genuine` declarations** — decide with
   `prop-2026-08-05-002` (taxonomy) whether `.kernel-sorry-db` poisoning should
   demote `proof_kind`, or stay a separate reported axis. Report exists; no
   count changed.
4. **Phase 3 when the road allows**: `spectralPVM_exists_axiom` consumer
   migration; in-house Schur test for `transferMatrix_contraction_axiom`.

### Previous predictions

- s848: chaining MEDIUM ~120 LOC, key risk junction gluing — **size HELD,
  risk MISATTRIBUTED** (gluing trivial; elaboration cost the iterations).
- s848 open question "does Mathlib have the gluing lemma?" — **NO** (grepped;
  only manifold-grade autonomous `piecewise`).

### Predictions for next session

- Cylindrical.lean scaffold (types + one honest axiom + `assert_no_sorry` on
  the definitional layer): EASY–MEDIUM, ~150 LOC, one session; the risk is
  type design (nuclear/conuclear vs plain separable Banach), not proofs.
- Un-imported-module detector: TRIVIAL, ~60 LOC Python, one hour, first run
  will find at least the files this session found by accident.

## Open questions

- Should `.kernel-sorry-db` poisoning feed `proof_kind`? Today `genuine` means
  "proof body does real work and trips no form detector"; a sorry three
  lemmas down leaves that intact. The census now sizes the gap (7/577); the
  answer belongs to the taxonomy proposal, but the report should surface it in
  the briefing meanwhile.
- The five anonymous-instance sorry-db names (`inst_X_L216`) cannot be joined
  to kernel constants by name. Should the sorry scanner record the elaborated
  instance name so kernel-side joins are total?

## Sorry status changes

- No `.sorry-db` sorry status changed (all four landed theorems were never
  sorrys — new declarations). Open 7 → 7; done count unchanged pending scan.

## Session audit (22 dimensions)

Full build clean twice (8686 → 8687 with the newly wired module). New gate
`conditional-form-gate` in `INTEGRITY_CHECKS` (43 → 44), green (21 done-counted
= 20 self-annotated + 1 allowlisted + 0 undisclosed; positive control fires).
`make honesty-self-test` PASS. `axiom-closure-census --self-test` PASS
(kernel-sorry-db ⊆ sorryAx carriers 43=43; `it_from_bit` pure;
`yang_mills_existence_and_mass_gap` carries `compact_simple_classification`).
Dashboard data pushed and verified live (`/axiom-simulator` dependents 157/157).

## Files modified

- `PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean` (+~260: chaining
  section, guards, prose, narrowed imports)
- `PhysProof.lean` (+1 import)
- `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean` (+import edge, +1
  theorem, +1 guard)
- `scripts/detect-conditional-form.py`, `.conditional-form-allowlist.json`
  (new), `Makefile`, `docs/AUDIT-PROTOCOL.md`, `PROTOCOLS.md`
- `scripts/next-target.py`, `scripts/build-queue.py`, `scripts/plausible-plays.py`
- `scripts/axiom-closure-census.py` (new), `scripts/genuine-closure-check.py`
  (new), `scripts/push-dashboard.sh`, `.gitignore`, `docs/RIGOR-DETECTORS.md`

## Activity log highlights

- `strategy` — plan approved; Mathlib grep result; three-piece design.
- `discovery` — the seam costs nothing analytic (far side vacuous).
- `proved` — `matrixLift_chained_exists`, kernel-pure.
- `insight` — the module was never root-imported (guards never ran).
- `discovery` — `/axiom-simulator` dead wire; genuine-closure first run (7 sorryAx).
- `calibration` — junction risk misattributed; elaboration was the cost.

## Addendum — written at close-out (2026-08-17, from the s850 seat)

The s849 `make end` never ran on 2026-08-16; this close-out was executed the
next day, with `.session-number` restored to 849 so the lifecycle record
matches the work. Two things surfaced during it:

1. **`matrixLift_chained_exists` is a corollary of an in-house theorem that
   already existed.** `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean:1231`
   has carried `exists_horizontalLift_Icc_of_linear` since s786–787: general
   linear field `A : ℝ → E →L[ℝ] E` on any Banach `E`, any `[a,b]`, the
   identical `N = ⌈2M(b−a)⌉₊ + 1` window induction. The matrix theorem is
   the special case `E = 𝔸`, `A t ↦ ContinuousLinearMap.mul ℝ 𝔸 (A t)`. Session
   849 grepped **Mathlib** for the concatenation combinator (correctly: none)
   but never grepped **PhysProof** — the read-before-write discipline has an
   in-house half, and it was skipped. The ~130-LOC re-derivation is not
   wrong, but it is duplication; the honest follow-up is to prove the
   corollary in Lean (~20 LOC) so the relationship is a theorem, not a
   docstring, and to route the general-linear *uniqueness* brick that
   `HorizontalLiftPicard.lean` names as genuinely missing. Filed for s850+.
   (Surfaced by the concurrent s850 conversation's first `strategy` emit,
   which had read the file that s849 had not; s850 is executing the
   corollary + uniqueness follow-ups.)
2. **A mis-attributed peer emit, not a pipeline self-trip.** Because
   `.session-number` had been restored to 849 for this close-out, the
   *other* s850 conversation's `strategy` emit at 16:26:53 (naming
   `horizontalLift_unique`, a RED sorry-db target) landed under session 849,
   and the effort audit then failed the never-give-up gate: "touched proof
   work, zero genuine RED attempts". No s849 work touched that target; the
   touch was a concurrent session's genuine emit under a borrowed number.
   Closed with `EFFORT_AUDIT_SKIP=1` and this note rather than a fabricated
   attempt log; `.session-number` set back to 850 immediately after the
   commit. Lesson for the s804 two-drivers hazard: a restored session number
   is shared state — every peer emit inherits it. (First draft of this item
   blamed the close-out pipeline's own auto-emit step; the peer session
   corrected the record before commit.)
3. **The close-out commit `d043652c3` carries s850 Lean work.** Its diff
   includes the concurrent s850 session's `HorizontalLiftPicard.lean`
   (+138: general-linear Gronwall uniqueness), `MatrixHorizontalLift.lean`
   (−316/+…: `matrixLift_chained_exists` re-proved as a corollary, s849 seam
   lemmas retired), `Connection.lean` (note), and the untracked
   `scripts/detect-unimported-modules.py` — despite the three `.lean` hashes
   sitting in `.session-lean-snapshot`. Cause, read from
   `scripts/_session-lib.sh:git_add_tracked`: step 1 correctly skips foreign
   `.lean` files, then step 3 runs `git add PhysProof/` and sweeps them anyway
   — the prop-2026-08-05-003 guard is dead code in effect (third live
   instance of the s787/s788 hazard). Provenance and credit for that Lean
   work: the s850 journal. History stays as pushed (AUTONOMY L4); the s850
   session owns the lifecycle-script fix.
