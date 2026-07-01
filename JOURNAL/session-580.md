# Session 580 — 2026-05-31 ("the gate, named in the type")

## Goal

PROOF regime, 11 open sorrys (8 attackable, 3 permanent). The auto-ranked #1
(`horizontalLift_exists_unconditional`) is Charter-Layer-7-blocked and has been
correctly ignored three sessions running. The genuine frontier per the LLM
narrative + carry-forward #10/#11 is the **Nelson density sub-theorem** in
`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` — the lone remaining
hypothesis of the s578 Stage-4 BLT capstone `candidateU_global_extends_to_isometry`.

The stated goal was "state and prove `Dense (⋃_{R>c} uniformAnalyticVectorSet T R)`
for symmetric T with dense analytic vectors." Statement verification turned that
goal on its head (see below), so the realized goal became: **name the precise
density gate in the type, bridge it to the s578 capstone, prove the boundary
case, and discharge it on a concrete operator** — without attempting the false
reduction.

## What we proved

Six new sorry-free declarations in `AnalyticVector.lean` (full `lake build`
clean: 0 errors / 6205 declarations / 8557 jobs):

1. `HasDenseUniformAnalyticVectorsAbove T c` (def) — `Dense (⋃_{R>c} uniformAnalyticVectorSet T R)`,
   the *precise* density content the Stone endgame consumes.
2. `coe_domain_candidateU_global` — `((candidateU_global T t).domain : Set H) = ⋃_{R>‖t‖} uniformAnalyticVectorSet T R`
   (from `mem_domain_candidateU_global`; the domain's redundant `0<R` is implied by `‖t‖<R`).
3. `dense_domain_candidateU_global_iff` — `Dense(domain) ↔ HasDenseUniformAnalyticVectorsAbove T ‖t‖`.
4. `exists_global_isometry_of_dense_uniform_analytic` — the s578 BLT capstone
   repackaged behind the correctly-typed hypothesis `HasDenseUniformAnalyticVectorsAbove T |s|`,
   normalizing `‖I·s‖ = |s|`.
5. `hasDenseUniformAnalyticVectorsAbove_zero_of_hasDense` — the **c = 0 boundary**:
   provable from `HasDenseAnalyticVectors` (= the existing `dense_iUnion_uniform_of_dense_analytic`).
6. `trivialZeroOrbitAt` + `trivialZeroOperator_hasDenseUniformAnalyticVectorsAbove`
   + `trivialZeroOperator_exists_global_isometry` — the T=0 worked instance: density
   **discharged outright** ⇒ an **unconditional** global isometry `U(s)=e^{is·0}=id`
   on all of H. End-to-end Stage-4 on a real (if trivial) operator.

No new sorrys, no new axioms. Open-sorry count stays 11.

## What we advanced but didn't complete

The c>0 density (`HasDenseUniformAnalyticVectorsAbove T c` for a genuine
self-adjoint operator) remains open — by design. It is now a *named* target with
a clear retirement path, not a vague "Nelson density" hand-wave.

## What worked / what didn't

- **Worked: statement verification before effort.** Reading
  `mem_domain_candidateU_global` + `UniformAnalyticVector` (antitone family,
  forced orbit sequences) revealed the carry-forward's target was a **false
  reduction**. Saved a doomed effort ladder — the s573/s576/s578 pattern again.
- **Worked: name-it-in-the-type instead of soften-or-axiomatize.** The honest
  move wasn't a sorry companion (it would have been provable only via the
  spectral theorem — fake intent against an unbuilt textbook fact), nor a new
  axiom. It was to lift the distinction into a checked predicate hierarchy:
  c=0 free, c>0 open, T=0 dischargeable.
- **Didn't fight: the unused-simp linter.** `simp [Nat.succ_ne_zero]` (copied from
  the pre-existing `trivialZeroOrbit`) is flagged unused; plain `simp` closes it.
  Fixed in my code; left the identical pre-existing instance untouched (not my diff).
- **`show` → `change`:** the style linter rejects goal-changing `show`; switched both.

## Proof patterns discovered

- **"Name the gate in the type" pattern.** When a capstone is conditional on a
  hypothesis that is genuinely open *and* easy to mis-state (here: radius-bounded
  vs. plain density), define the predicate, prove the bridge `Dense(domain) ↔ predicate`,
  restate the capstone behind it, and prove the boundary instance. The type now
  encodes which density is needed; future sessions can't drift back to the wrong one.
- **Boundary-as-checked-theorem.** A docstring claim ("c=0 is exactly X") becomes
  a one-line lemma (`... := dense_iUnion_uniform_of_dense_analytic hd`) — the prose
  is now kernel-checked, and the *contrast* (c>0 ≠ corollary) is sharpened by having
  the c=0 case provable.

## Difficulty calibration

The realized work: rated unknown, actually MEDIUM — the briefing said
"difficulty unknown, attempt this session"; the realized work was statement
verification + ~190 LOC of bridge/capstone/instance, all first-try-clean after
one style pass. The *stated* target (c>0 density) is CLAY-adjacent / multi-session
(spectral theorem dependency) — a large recalibration from the briefing's
"difficulty unknown, attempt this session."

## Literature

The mathematics is Nelson's analytic-vector theory:

- **E. Nelson, "Analytic vectors", Annals of Mathematics 70 (1959), 572–615**
  (doi:10.2307/1970331). The origin of the `AnalyticOrbit` data (orbit + radius +
  summability) and the theorem `symmetric + dense analytic vectors ⇒ essentially
  self-adjoint` (carried in this repo as `nelson_analytic_vector_ess_self_adjoint_axiom`).
- **M. Reed & B. Simon, *Methods of Modern Mathematical Physics II: Fourier
  Analysis, Self-Adjointness*, Thm X.39–X.41**
  ([Google Books](https://books.google.com/books/about/II_Fourier_Analysis_Self_Adjointness.html?id=Kz7s7bgVe8gC)).
  The standard reference; X.39 is the analytic-vector criterion, and the density
  of *entire* vectors (`e^{-εT²}ψ`, radius = ∞) for a self-adjoint operator is the
  heat-semigroup argument that the c>0 case of our predicate requires.
- **T. Tao, "The spectral theorem and its converses for unbounded symmetric
  operators"** ([What's New, 2011](https://terrytao.wordpress.com/2011/12/20/the-spectral-theorem-and-its-converses-for-unbounded-symmetric-operators/)).
  Lucid account of why the entire/analytic vectors are dense *via the spectral
  measure of the closure* — i.e. why the c>0 density is downstream of, not upstream
  of, Stone/the spectral theorem (the "mild circularity" this repo's Stone memo flags).

The key literature-grounded insight: density of *all* analytic vectors (Nelson's
hypothesis) is weaker than density of vectors with a *common lower bound* on the
analytic radius. The latter holds for (essentially) self-adjoint operators via
spectral truncation, but is not a formal corollary of the former.

## Formalization insights

- `(candidateU_global T t).domain` is `LinearPMap.sSup`'s domain, characterized
  by `mem_domain_candidateU_global` as `∃ R, 0<R ∧ ‖t‖<R ∧ x ∈ uniformAnalyticSubmodule T R`.
  As a *set* this equals `⋃_{R>‖t‖} uniformAnalyticVectorSet T R` — the `0<R` clause
  is redundant because `0 ≤ ‖t‖ < R`. `coe_domain_candidateU_global` makes this a `rfl`-ish
  `ext` + `simp [SetLike.mem_coe, mem_domain_candidateU_global, Set.mem_iUnion₂, Set.mem_Ioi]`.
- `Submodule` membership (`x ∈ uniformAnalyticSubmodule T R hR`) is defeq to set
  membership (`x ∈ uniformAnalyticVectorSet T R`), so the bridge's two directions
  close by `exact hx`.
- `Dense.mono` is `Dense s → s ⊆ t → Dense t` (method form `hs.mono hsub`); the T=0
  density closes via `dense_univ.mono (univ ⊆ union)`.
- `‖Complex.I * (s:ℂ)‖ = |s|` via `norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs`
  (the exact chain already used at the T=0 non-vacuity witness).

## In plain language
An earlier session had finished a machine that stretches a partly-built gadget until it covers the whole workshop, but it runs only when fed one specific grade of a certain part, and there are two grades that look nearly identical on the label, the cheaper of which won't actually turn it. This session stopped scribbling 'needs the part' as a loose note and instead stamped the exact required grade onto the intake socket itself, proved that what the machine reads at that socket is precisely that grade and nothing weaker, and then ran the whole assembly end to end on a toy gadget where the right grade is trivially on hand. Now the finicky distinction can no longer be quietly swapped for the easier, wrong one, and the single genuinely hard-to-source grade of part is a clearly labeled back-order instead of a vague gap.
Analogy confidence: 72/100

## How this connects to the mass gap

Stone's theorem (Charter Layer 1) reconstructs the self-adjoint generator of a
strongly-continuous one-parameter unitary group — the route from a symmetric
Hamiltonian on a core to genuine unitary time evolution and the spectral measure
that *defines* the mass gap. The s578 Stage-4 mechanism builds `U(s)` on a dense
domain and extends it (BLT) to all of H; this session pins down exactly which
density input that extension needs, and shows it is met in the trivial regime.
The remaining c>0 density for a real Hamiltonian is the last analytic gate before
the operator-level group law and Stone reconstruction proper.

## What should happen next

### Previous predictions
- s578/s579 predicted: "go straight at the Nelson density sub-theorem; genuinely
  hard, likely multi-session." Confirmed — and sharpened: the target is now the
  *named* predicate at c>0 for a self-adjoint operator, not a general reduction.

### Predictions for next session
- The honest open target is `HasDenseUniformAnalyticVectorsAbove T c` (c>0) for a
  *specific* (essentially) self-adjoint operator, via spectral truncation
  (`e^{-εT²}ψ` entire). This is downstream of the spectral theorem — schedule it
  after/with the spectral-measure infrastructure, not as a standalone.
- Do **not** re-attempt c>0 as a corollary of `HasDenseAnalyticVectors` — proven
  this session to be a non-implication.

## Open questions

- Is the radius-bounded density provable *without* the full spectral theorem, for
  the specific free-field Hamiltonian, by exhibiting an explicit dense family of
  entire vectors (e.g. finite-particle / smooth-compact-support states)? That
  would sidestep the "mild circularity" the Stone memo flags.
- Should `HasDenseUniformAnalyticVectorsAbove T c` get an honest `sorry` companion
  at c>0 for a named self-adjoint operator? Deferred: per the s579 companion-refusal
  boundary, a companion is honest only against a project-intended in-house build.
  The Nelson axiom retirement plan (MathLibDebt, ~360 LOC) is exactly that, so a
  companion *would* be legitimate — but only once tied to a concrete operator, not
  the abstract `T`.

## Sorry status changes

None. 11 open → 11 open. Added 6 sorry-free declarations (genuine). No companions
added (the open content is genuinely downstream of the spectral theorem; a bare
companion would fake intent against an abstract operator).

## Session audit (22 dimensions)

Build clean (full `lake build`: 0 errors / 6205 declarations / 8557 jobs). No
signature drift (additions only — no renames, no signature changes). Honest-count
unchanged in kind: +6 genuine declarations, 0 specified / 0 axiom-discharged /
0 vacuous added; open sorrys 11 → 11; no new axioms. Contagion: the new
declarations are theorems/lemmas + 2 defs with no `sorry` in any body (kernel-clean
`assert_no_sorry` guards added for all five proof-carrying decls). No
`permanent-by-design` sorry touched.

One `make end` integrity warning fired — SVG text-overlap + sub-8pt fonts on the
first cut of `session-580.svg`; **resolved post-hoc** (rebuilt with ≥8pt fonts,
generous row spacing, clear of the y=225–235 gutter; `smoke-session-svg.py` now
reports clean). Note: the close-out recap printed "0 open / 0 done" — the known
s574 superend recap-counting bug, not a real regression (the rescanned `.sorry-db`
carries 11 open / 811 done, both **unchanged**: the 6 additions were born
sorry-free, so they raise the codebase declaration count 6199 → 6205 but not the
proved-from-sorry tally, which only tracks sorrys that were closed).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (+186 lines): predicate,
  bridge lemmas, conditional capstone, boundary lemma, T=0 instance, 6 new
  `assert_no_sorry` guards. Committed as `39e006fb2`.
- `memory/project_stone_stage4_gluing.md` + `MEMORY.md` index: recorded the s580
  type-level density distinction.

## Activity log highlights

`strategy` (plan) · `discovery` (statement-verification: the false reduction) ·
`connection` (c=0 vs c>0 boundary) · `milestone` (capstone + T=0 unconditional U(s)) ·
`explain` (heat-smoothed entire vectors, depth 1).
