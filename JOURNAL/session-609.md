# Session 609 — The mass-gap shape, on a worked operator

## Goal

Fourth iteration of the autonomous run. The bounded diagonal-operator arc
(s606 spectrum, s607 adjoint/self-adjointness, s608 point spectrum/eigenstates) is
complete; this iteration caps it on the project's central anchor — the **Yang–Mills
mass-gap shape** — by reading a spectral gap off the s606 spectrum. The s609 briefing
again ranked `haagKastler_…_unconditional` #1 (the same masked-orphan charter blocker,
4th consecutive iteration); redirected to the build-queue.

## What we advanced

A new file `PhysProof/Analysis/UnboundedOperator/DiagonalGapOnHilbertBasis.lean`
(wired into `PhysProof.lean`), four axiom-clean declarations:

1. **`isClosed_gap_set`** — `{z : ℂ | z = 0 ∨ Δ ≤ ‖z‖}` is closed: a singleton (the
   ground value) union the closed super-level set of the norm. Its complement is the
   open punctured disk `0 < ‖z‖ < Δ`.
2. **`mulLp_spectral_gap` / `diagOnBasis_spectral_gap`** — the headline: if the symbol is
   *gapped* (every entry is `0` or has norm `≥ Δ`), then every spectral value is `0` or
   has norm `≥ Δ`. The open punctured disk `0 < ‖z‖ < Δ` is spectrum-free.
3. **`diagOnBasis_spectrum_subset_gap`** — the same as a set containment:
   `σ(diagOnBasis b c) ⊆ {0} ∪ {z | Δ ≤ ‖z‖}`.

This is the coordinate-free, bounded-operator form of the Clay `{0} ∪ [Δ,∞)` mass-gap
shape that the entire s588→s608 arc has been building toward
(`numberOperatorMax_spectrum_gap`, s604, is the concrete `ℓ²(ℕ)` instance with `Δ = 1`).
`#print axioms` on all: `[propext, Classical.choice, Quot.sound]`. Full build: 8575 jobs,
all linting passed.

## What worked / what didn't

- **Pure closedness, first-try clean.** The proof is three lines: the gapped set is
  closed (`isClosed_eq continuous_id continuous_const` for the singleton,
  `isClosed_le continuous_const continuous_norm` for the norm half-space, `.union` via
  `Set.setOf_or`), the symbol range lands in it by hypothesis, and `closure_minimal`
  lifts that to the spectrum `= closure(range c)` from s606. No new estimates, no
  measure theory, no coercion fights — the cleanest iteration of the run.
- **The whole arc collapses into one read-off.** Every theorem this session is a
  corollary of `diagOnBasis_spectrum` (s606) plus a closed target set. That the
  mass-gap shape falls out so cheaply is the *point*: the hard work (computing the
  spectrum as an essential range) was done in s606; the gap is just choosing the right
  closed set to contain the range.

## Formalization insights

- **The gap is a property of the symbol, transported by the spectrum.** No
  self-adjointness is needed for the *containment* — the gap is `range c ⊆ closed set`,
  which holds for any (even complex) gapped symbol. Self-adjointness (s607) is what makes
  `0` genuinely in the spectrum and the operator a physical observable; the gap shape and
  the self-adjointness are independent facts that combine into the full mass-gap picture.
- **Scouting saved a wrong turn.** I confirmed the L²(μ) continuum operator is *not*
  Mathlib-prebuilt (only the norm-bound building blocks `nnnorm_le_mul_nnnorm_of_ae_le_mul`
  + `mem_Lp_of_nnnorm_ae_le_mul` exist) — a ~200-LOC `AEEqFun`/`essSup` build, correctly
  deferred to a fresh focused start rather than rushed here.

## Difficulty calibration

- `isClosed_gap_set` / `diagOnBasis_spectral_gap`: rated trivial, actually trivial — built
first try, zero debug cycles, the only iteration of the run with no fixes. The recon-first
habit (pinning `isClosed_le`/`isClosed_eq`/`Set.setOf_or` before writing) plus the fact that
the heavy lifting was already banked in s606 made this a clean read-off.

## Literature

- **The Yang–Mills mass-gap shape.** The Clay Millennium problem asks for a quantum
  Yang–Mills theory whose Hamiltonian has spectrum `{0} ∪ [Δ,∞)` with `Δ > 0` — a ground
  state at `0` and a gap to the rest of the spectrum. See the
  [Yang–Mills existence and mass gap](https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_existence_and_mass_gap)
  problem statement.
- **Reed & Simon, *Methods of Modern Mathematical Physics I*, VII.3** — multiplication
  operators; the spectrum is the essential range, so a gap in the symbol's range becomes
  a gap in the spectrum.

## In plain language
Picture the operator's diagonal entries as pegs pinned on a board, with a clear moat of width Δ drawn around the center: every peg sits either exactly at the center or out past the moat, never inside the ring. The full spectrum is those pegs plus every spot where pegs crowd infinitely close together (their limit points). The load-bearing everyday fact is that if you fence off the allowed zone with a solid, closed boundary and all the pegs start inside it, then any place the pegs pile up is inside it too — you cannot accumulate against a solid wall and end up on its far side. So the moat stays empty even after you fill in all the crowding spots, leaving exactly the mass-gap shape: a ground value at the center, a clear empty ring, then everything else.
Analogy confidence: 80/100

## How this connects to the mass gap

This is the most direct connection the arc has made to the project's flagship anchor.
The toy diagonal operator now exhibits the literal mass-gap *shape*: combined with s607
(real symbol ⟹ self-adjoint, real spectrum) and s608 (`0` is an eigenvalue when an entry
is `0`), a **gapped real diagonal operator is a self-adjoint observable with `0` in its
spectrum and a genuine open gap `0 < ‖z‖ < Δ` above it** — exactly the `{0} ∪ [Δ,∞)`
shape, kernel-checked, on a fully-worked operator. It is not the Yang–Mills Hamiltonian,
but it is a clean, honest instance of the spectral structure that proof must exhibit, and
the machinery (essential-range spectrum + closed gapped set) is reusable for any operator
whose spectrum is computed as a closure.

## What should happen next

- **The continuous-symbol multiplication operator** `Mφ` on `L²([a,b])` — the literal
  continuum `{0} ∪ [Δ,∞)` rather than the discrete-closure version here. This is the
  genuine next frontier; it is a fresh ~200-LOC `AEEqFun`/`MemLp`/`essSup` build (the
  operator is not Mathlib-prebuilt), best started with full focus.
- **The unbounded abstract diagonal operator** (basis-free `D_max`) — the s588→s604
  unbounded `ℓ²(ℕ)` arc lifted onto a general `HilbertBasis`, reusing s607's bounded
  adjoint and s608's eigenstate equation.

## Open questions

- The gap here is in `‖z‖` (a disk in `ℂ`); for a self-adjoint operator the spectrum is
  real, so the gap is really `(0, Δ) ⊂ ℝ`. Is it worth a real-spectrum-specialized gap
  statement (`σ ⊆ {0} ∪ {Δ ≤ z}` on `ℝ`) that mirrors `numberOperatorMax_spectrum_gap`'s
  `z.re ≥ 1` form exactly? Likely a small follow-up if the real form is wanted.

## Sorry status changes

No open sorrys closed or opened — fresh build-queue construction (charter §1). Open-sorry
count unchanged at 11; 4 sorry-free declarations added.

### Note on the briefing #1 target

`haagKastler_…_unconditional` ranked #1 for the fourth consecutive iteration. Same masked
orphan-stub charter blocker; verified and documented in s606, not re-attempted across
s606–s609. The durable fix remains a classifier change to demote orphan-stub
`honest-unconditional` targets carrying a charter-layer postmortem out of the
COLD/attackable class — flagged in all four journals.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalGapOnHilbertBasis.lean` — **new**.
  `isClosed_gap_set`, `mulLp_spectral_gap`, `diagOnBasis_spectral_gap`,
  `diagOnBasis_spectrum_subset_gap`.
- `PhysProof.lean` — import wiring.
- `JOURNAL/session-609.svg`, `JOURNAL/session-609.md`.

## Session audit

- Build: clean (full `lake build`, 8575 jobs, all PhysProof linters pass).
- Axioms: all declarations `[propext, Classical.choice, Quot.sound]`.
- Honesty: no `True`/vacuous/conditional-form softening. The gap hypothesis is genuinely
  satisfiable (e.g. `c = fun _ => Δ` for `Δ > 0`, or the number-operator symbol), and the
  conclusion is a real spectral containment, not a vacuous antecedent.
- Commit: `de9e883d1` — atomic, signed, gitleaks-clean.

## Activity log highlights

- Verified briefing #1 was the same masked blocker (4th iteration); redirected.
- Scouted the L²(μ) continuum operator: not Mathlib-prebuilt; deferred.
- Mass-gap shape `σ ⊆ {0} ∪ {Δ ≤ ‖z‖}` proved (pure closedness, first try, axiom-clean).
