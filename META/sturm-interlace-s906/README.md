# Cauchy interlacing (count form) — in-house construction, session 906

Target: retire the private axiom `countEigsBelow_eq_spectrum_count`
(`PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:591`) by
building the one piece of mathematics the tree does not have.

The s905 brick `sturm_count_of_unreducedTridiagonal` closes the Sturm count for
UNREDUCED TRIDIAGONAL matrices via the polynomial route (strict interlacing by
IVT). It cannot reach general Hermitian: its interlacing comes from the
three-term recurrence, and general Hermitian eigenvalues are only WEAKLY
interlaced and may repeat.

The missing piece, per the s905 design panel (plan 1, confidence 0.90,
`META/sturm-brick-s905/design-panel.json`): **weak Cauchy interlacing in COUNT
form**, proved directly by an inertia/dimension argument rather than from the
in-house Courant-Fischer file (whose helpers are stated for an abstract Hilbert
space and `LinearMap.IsSymmetric`, while `Matrix.IsHermitian.eigenvalues` goes
through an opaque `Fintype.equivOfCardEq` — the panel priced translation above
the direct proof).

The panel's matrix-route probes did not survive: their `probe_dir` was a tmpfs
scratchpad that no longer exists, and every matrix-route sublemma carries an
empty `probe_output`. So the "180 LOC compiled" figure was a planner estimate
with no artifact. These files are the artifact.

Probes here compile with:

    lake env lean -DmaxHeartbeats=500000 META/sturm-interlace-s906/<file>.lean

(`lake env lean`, not `lake build`: it takes no build lock, so probes run in
parallel, and it loads the whole PhysProof import in ~2s. It ignores lakefile
`leanOptions`, hence the explicit `-DmaxHeartbeats`.)

---

## Adversarial verification (s906)

A verifying agent was told to assume the build was wrong and find the defect. It
recompiled all five files itself, scanned the whole directory for `sorry` / `admit` /
`native_decide` / `decide` / `axiom` declarations (0 of each), printed the axiom closure
independently, and checked every statement trap named in its brief: no extra hypotheses,
the submatrix IS the leading principal block, both inequalities present, the two counts
over different index types, and neither `quadForm` nor `IsNegSubspace` vacuous.

**Verdict: clean bill on the mathematics.** Its decisive test now lives in the library
module as section (5c) — the `2 x 2` identity at `t = 2`, with both counts pinned to `2`
and `1` through `spectrum.one_eq`, a route that touches none of this development.

**It also found four things about the PROCESS, all correct, recorded here rather than
quietly fixed:**

1. **Two of the six negative controls fail for ELABORATION reasons, not mathematical
   ones.** `S9_negcontrol_C` dies on a `le_rfl` type mismatch and `S8_negcontrol_B` on a
   stuck typeclass instance. Those show the proof SCRIPT is load-bearing; they do not show
   the mutated STATEMENT is false. Only the four `omega` controls (`S9_mutant_plus0`,
   `S9_negcontrol_A`, `S9_negcontrol_B`, `S8_negcontrol_A`) are genuine mathematical
   negative controls. **This distinction is worth carrying forward: a mutation that fails
   to elaborate is weaker evidence than one that elaborates and then fails to prove.**

2. **`S9_negcontrol_A` and `S9_mutant_plus0` are the SAME mutation** (`+ 1` weakened to
   `+ 0`), producing byte-identical `omega` errors. The progress file presents three
   distinct S9 controls; there are two. The duplicate is mine — I wrote `S9_mutant_plus0`
   from the orchestrator seat without checking whether the building agent had already run
   that exact mutation. It was not wasted (an independent re-run is still a check) but it
   should not be counted twice.

3. **`S7_gap.lean` contributes nothing to `countLt_interlace`** — grep for its four lemmas
   inside `S9_interlace.lean` returns zero hits. Correct: it is scaffolding for the
   `< t` to `<= t` conversion in the assembly, not part of the interlacing proof. The
   library module says so explicitly in its section (6) docstring.

4. **Scope: `countLt_interlace` does NOT by itself retire
   `countEigsBelow_eq_spectrum_count`.** The axiom is over `RatHermitian n` with `t : Q`,
   counts eigenvalues `<= t`, and carries the `hminors` hypothesis; the theorem is over C,
   counts `< t`, and has no minor hypothesis. Three gaps remain — the Q/R/C transfer, the
   `<` to `<=` conversion, and the Sturm/minor-sequence side. That is exactly road
   `road-2026-09-19-001` unit I7, and no commit or journal in s906 claims otherwise.

**Maintenance note.** The probe files duplicate one another's bodies verbatim
(`S9_interlace.lean` re-pastes S3, S6 and S8), because each stage pasted its predecessor's
source. They are frozen artifacts of the construction, not a maintained library. The
maintained form is `PhysProof/Analysis/Hermitian/CauchyInterlacing.lean`, where each
declaration appears exactly once. Fix things there.
