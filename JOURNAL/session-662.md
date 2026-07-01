# Session 662 — 2026-06-16

> _The off-diagonal opens: four real probabilities make one complex amplitude._

Regime: PROOF · active pillar: riemann · autonomous loop iteration.

## Goal

Take the dedicated multi-step arc that s660–s661 had been pointing at: the
**off-diagonal sesquilinear spectral form `⟨x, E(S) y⟩`**. The s660–s661 work
built the *diagonal* scalar spectral measure `μ_x(S) = ‖E(S)x‖² = Re⟨x,E(S)x⟩`
and proved its sesquilinearity inputs (`_smul` multiplicative half,
`_parallelogram` additive half). The natural next layer — named verbatim in
s661's "What should happen next" — is to lift that diagonal to the full complex
off-diagonal form and bind it back to the diagonal measures by **polarisation**,
the step the spectral-theorem reconstruction `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` stands on.

The #1 ranked target `haagKastler_is_lcqft_on_minkowski_unconditional` was
**declined again** (now ≈10 refusals): it is the degenerate `PEmpty.elim` phantom,
DO-NOT-CLOSE fenced, and the scanner structurally cannot see vacuity on an open
sorry. Naming the refusal here so the next "land" can't be innocent.

## What we proved

Five genuine, axiom-clean (`propext / Classical.choice / Quot.sound` only),
sorry-free theorems, each standing alone, in
`PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`, all with
`assert_no_sorry` regression guards:

1. **`inner_proj_collapse`** — `⟨x, E(S) y⟩ = ⟨E(S)x, E(S)y⟩`. The off-diagonal
   generalisation of the self-adjoint+idempotent collapse already used on the
   diagonal in `scalarPVMMeasure_eq_re_inner`; one line (`self_adjoint` then
   `apply_apply`). This is what licenses applying polarisation to the *projected*
   pair.
2. **`inner_proj_eq_polarization`** (capstone) — the off-diagonal expectation as
   the complex polarisation of squared norms:
   `⟨x,E(S)y⟩ = (‖E(S)(x+y)‖² − ‖E(S)(x−y)‖² + (‖E(S)(x−iy)‖² − ‖E(S)(x+iy)‖²)·i)/4`.
   Mathlib's `inner_eq_sum_norm_sq_div_four` applied to `(E(S)x, E(S)y)`, with the
   four arguments refolded by `map_add/map_sub/map_smul` into `E(S)(x±y)`,
   `E(S)(x±iy)`.
3. **`scalarPVMMeasure_polarization`** (headline) — the same identity written in
   the *diagonal scalar measures*:
   `⟨x,E(S)y⟩ = (μ_{x+y}(S) − μ_{x−y}(S) + (μ_{x−iy}(S) − μ_{x+iy}(S))·i)/4`,
   reading `μ_v(S) = (scalarPVMMeasure E v S).toReal = ‖E(S)v‖²`. This says the full
   complex sesquilinear form is determined by the Born-rule probability content
   alone.
4. **`inner_proj_conj_symm`** — Hermitian symmetry `⟨y,E(S)x⟩ = conj⟨x,E(S)y⟩`,
   making `S ↦ ⟨x,E(S)y⟩` a *Hermitian* form (`inner_conj_symm` + `self_adjoint`).
5. **`inner_proj_pair_add`** — finite additivity in the band:
   `⟨x,E(S∪T)y⟩ = ⟨x,E(S)y⟩ + ⟨x,E(T)y⟩` on disjoint `S,T` (`proj_pair_add` +
   `inner_add_right`).

Lemmas 4+5 together establish that `S ↦ ⟨x,E(S)y⟩` is a **Hermitian complex
measure** `μ_{x,y}` — the off-diagonal counterpart of the real diagonal `μ_x`.

## What we advanced but didn't complete

The arc's terminal capstone — **Riesz-representing the sesquilinear form
`(x,y) ↦ ⟨x, f(A) y⟩` to recover the bounded operator `f(A)` off-diagonal** —
remains open by design (multi-session). Today landed the polarisation *input* and
the complex-measure structure it produces; the Riesz step and the bounded
functional calculus `⟨x,f(A)y⟩ = ∫ f dμ_{x,y}` are the next layer. No `∫ f dμ_{x,y}`
integral object exists yet; building `μ_{x,y}` as a literal `ComplexMeasure`/signed
measure (rather than the per-set identity proved today) is the obvious next brick.

## What worked / what didn't

- **Worked:** matching Mathlib's exact polarisation form (`inner_eq_sum_norm_sq_div_four`)
  and letting `simp only [map_add, map_sub, map_smul]` drive both sides to the same
  unfolded normal form. The single residual was `RCLike.I` vs `Complex.I` — defeq via
  the `RCLike ℂ` instance (`I := Complex.I`) — closed by a bare `rfl`.
- **Didn't (first try):** `inner_proj_conj_symm` — I mis-oriented `inner_conj_symm`
  (its actual form is `⟪y,x⟫† = ⟪x,y⟫`, conj on the *left*) and supplied the wrong
  args, producing a double-conj residual `a = conj(conj a)`. Fixed by the forward
  `inner_conj_symm ((E.proj S).toClm y) x` then `self_adjoint y x`. The build's
  unsolved-goal print named the exact double-conj, a 1-cycle fix.
- **Recon→adversarial-verify front-end paid off again.** A 3-agent read-only
  workflow vetted the statement design *before* proof effort and returned
  **design-sound** on convention/signs/collapse, while flagging the three
  cast/defeq nuisances (RCLike.I, `^2`-vs-`*`, `toReal_ofReal` side-goal) I then hit
  exactly. It also surfaced the downstream consumer (below). This is the s660
  pattern: independent verification catches before the kernel does.

## Proof patterns discovered

- **Lift diagonal → off-diagonal by polarisation.** A real quadratic `‖E(S)·‖²`
  (the diagonal measure `μ_x`) *determines* the full complex sesquilinear form
  `⟨x,E(S)y⟩` via the four-point combination on `x±y, x±iy`. Generic recipe whenever
  a real positive quadratic is the diagonal of a sesquilinear form.
- **The s661 free/residual filter, applied one layer up.** Sesquilinearity of
  `⟨x,E(S)y⟩` in `(x,y)` is **free** (inner-product bilinearity + `E(S)` linearity).
  The genuine residual content is the identity *binding* the off-diagonal form to
  the diagonal `μ` (polarisation) and the *measure* structure in `S` (Hermitian
  symmetry + band-additivity). Naming the free part is the discipline; the residual
  is the lemma.
- **`RCLike.I` vs `Complex.I` after a Mathlib polarisation transcription closes by
  `rfl`.** When the only post-`simp` residual is the imaginary unit, the `RCLike ℂ`
  instance makes them defeq; a bare `rfl` discharges it without a bridging lemma.

## Difficulty calibration

- `inner_proj_collapse`: rated EASY, actually TRIVIAL — reason: one `rw` chain
  (`self_adjoint` then `apply_apply`); the diagonal precedent already existed.
- `inner_proj_eq_polarization`: rated MEDIUM, actually EASY — reason: Mathlib's
  `inner_eq_sum_norm_sq_div_four` + `simp [map_*]` did it; only residual was the
  anticipated `RCLike.I`/`Complex.I` defeq, closed by `rfl`.
- `scalarPVMMeasure_polarization`: rated MEDIUM, actually EASY — reason: a local
  `hμ` (`toReal_ofReal` + `ring`) then `rw` + `push_cast; ring`; the `^2`-vs-`*` and
  cast plumbing the verifier flagged was mechanical.
- `inner_proj_conj_symm`: rated TRIVIAL, actually EASY — reason: under-priced; the
  `inner_conj_symm` orientation (`⟪y,x⟫† = ⟪x,y⟫`, conj on the left) cost one cycle
  via a double-conj residual.
- `inner_proj_pair_add`: rated TRIVIAL, actually TRIVIAL — reason: `proj_pair_add` +
  `inner_add_right`, one `rw`.

Net: over-estimation streak on this inner-product surface continues — the ambient
API does the work once the right Mathlib lemma is named. The one under-estimate
(`conj_symm`) was a lemma-orientation slip, not genuine difficulty.

## Literature

- **Reed & Simon**, *Methods of Modern Mathematical Physics I*, §VII: the spectral
  theorem via spectral measures + functional calculus. `⟨ψ,f(A)ψ⟩ = ∫ f dμ_ψ`
  (diagonal), the **polarisation identity recovers `⟨ψ,f(A)φ⟩`**, then the **Riesz
  lemma on the sesquilinear form** reconstructs the bounded `f(A)`. Today is the
  polarisation step of exactly this chain.
- **The Functional Calculus Approach to the Spectral Theorem** (arXiv:2003.06130):
  treats the functional calculus as primary and notes the inner product depends
  *sesquilinearly* on the spectral measure, with the off-diagonal recovered from the
  diagonal by polarisation — the abstract statement our five lemmas instantiate
  in-house. ([arXiv:2003.06130](https://arxiv.org/abs/2003.06130))
- **Spectral decomposition of field operators and causal measurement in QFT**
  (arXiv:2409.08748): the off-diagonal spectral form `⟨x, E(S) y⟩` is the object a
  QFT measurement scheme integrates against; situates the Hermitian complex measure
  `μ_{x,y}` on the Wightman/AQFT road. ([arXiv:2409.08748](https://arxiv.org/pdf/2409.08748))
- **Jordan & von Neumann (1935)**, *On inner products in linear, metric spaces*
  (Ann. of Math. 36): the parallelogram law characterises inner-product spaces — the
  `_parallelogram` half (s661) that, with `_smul`, is the sesquilinearity polarisation
  consumes today. ([Berkeley SpecThm notes](https://math.berkeley.edu/~ltomczak/notes/SpecThm.pdf))

## Formalization insights

- **An off-diagonal "form" lemma splits cleanly into a free part and a residual.**
  For `⟨x, E(S) y⟩`: the `(x,y)`-sesquilinearity is free; the residual genuine
  content lives in (a) the polarisation binding to the diagonal `μ` and (b) the
  `S`-measure structure (Hermitian symmetry, band-additivity). A reusable filter:
  before pricing an off-diagonal brick, separate the bilinear-from-the-ambient-API
  part from the part that touches the specific object.
- **Transcribing a Mathlib polarisation identity to literal `Complex.I` is safe.**
  The `IK = RCLike.I` in `inner_eq_sum_norm_sq_div_four` is defeq to `Complex.I` for
  `𝕜 = ℂ`; state the lemma in the readable `Complex.I` and close the residual with
  `rfl`. No need to expose `RCLike.I` in the user-facing statement.

## In plain language
Imagine a scale that can only weigh single objects, giving one plain non-negative number and never a relationship between two things. To learn how two ingredients pair up — a quantity that also carries a direction, like a clock hand pointing at some angle — you weigh four mixtures: the two added together, one subtracted from the other, and two more after giving one ingredient a quarter-turn; a fixed recipe then folds those four plain weights into the full directional cross-relationship. This session showed that the system's directly-readable spectral weights (squared lengths of states projected onto an energy band) already pin down the richer complex pairing between any two distinct states, and that this pairing flips to its mirror image when you swap the two states and adds up cleanly across non-overlapping energy bands.
Analogy confidence: 84/100

## How this connects to the mass gap

The functional calculus `f(A) = ∫ f dE` is built *diagonally*
(`⟨x, f(A)x⟩ = ∫ f dμ_x`), and the mass-gap statement is a diagonal condition
`μ_x((0,Δ)) = 0` for all `x`. But turning the diagonal calculus into the *operator*
`f(A)` — the form needed to compose `f(A)`s, to state `[H, ·]` commutation, and to
run the Berry–Keating/Riemann spectral correspondence — requires the **full**
`⟨x, f(A) y⟩`. Today supplies the polarisation that produces it from the diagonal,
plus the Hermitian-complex-measure structure of `S ↦ ⟨x,E(S)y⟩` that the spectral
integral `∫ f dμ_{x,y}` integrates against. It is the off-diagonal half of the
spectral-theorem reconstruction on both the Yang–Mills and the Riemann pillars.

## What should happen next

- **Build `μ_{x,y}` as a literal complex/signed measure** (not just the per-set
  identity), so the spectral integral `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` has an object to
  integrate. Hermitian symmetry + band-additivity (today) are the measure axioms;
  the remaining work is countable additivity in `S` (the off-diagonal analogue of
  `scalarPVMSetFn_iUnion`), likely via the complex polarisation of the four diagonal
  measures' `iUnion` property.
- **Then Riesz-represent** `(x,y) ↦ ⟨x, f(A) y⟩` to recover bounded `f(A)`
  off-diagonal — the terminal capstone of this arc (Reed & Simon §VII; multi-session).
- **`scalarPVMMeasure_smul` for real scalars / a `_zero` convenience** (s661 carry
  #11) if a downstream consumer wants them — both one-liners.
- `prop-2026-06-15-002` (Gap-1 structural choice) still gates the Stone bridge;
  `prop-2026-06-15-001` (axiom-gate live wiring) still awaits a decision — both
  owner calls, unchanged.

### Previous predictions

s661 predicted this exact arc ("define the sesquilinear form, prove its
sesquilinearity from `_smul` + `_parallelogram`, then Riesz-represent"). **Partially
hit:** the polarisation/sesquilinearity input and the complex-measure structure
landed; the Riesz capstone is correctly still ahead (s661 flagged it as multi-step).
The "prove sesquilinearity from `_smul`+`_parallelogram`" phrasing was sharpened in
practice — the `(x,y)`-sesquilinearity turned out *free*; `_smul`+`_parallelogram`
are the inputs to the polarisation *identity*, not to a separately-proved
sesquilinearity. The s661 free/residual filter caught this.

### Predictions for next session

The `μ_{x,y}` complex-measure construction (countable additivity via polarised
`iUnion`) is EASY–MEDIUM and single-session; the Riesz step is HARD/multi-session.
Expect the next iteration to land the measure object, not the operator recovery.

## Open questions

- Is countable additivity of `S ↦ ⟨x,E(S)y⟩` cleanest via the complex polarisation
  of the four diagonal `μ`'s `iUnion` (reusing `scalarPVMSetFn_iUnion` four times), or
  directly from `proj` countable additivity in the strong operator topology? The
  former reuses today's polarisation; the latter is more fundamental but needs SOT
  convergence of `E(⋃S_i)`.
- Can the Riesz step run with only the *continuous* symbols the mass-gap road needs,
  avoiding the Lebesgue-differentiation axiom (the s660/s661 resolvent-first question,
  still open)?

## Sorry status changes

- Open sorrys: **20 → 20 (unchanged)** — by design. No tracked sorry was closed;
  this session added five new genuine theorems beside the wall (charter-layer
  construction), per the s660–s661 method. Done count rises by 5 (715 → 720 genuine).
- The flat open-count is construction, not stall: the headline number the dashboard
  foregrounds does not move when the work is building the next layer rather than
  discharging a tracked sorry. Stated plainly here so a casual reader sees the
  genuine progress.

## Session audit

- Build: **clean** (full `lake build`, 8606 jobs, all linting passed).
- New decls: 5, all `assert_no_sorry`-guarded, all axiom-clean
  (`propext / Classical.choice / Quot.sound`).
- Adversarial statement-verification (3-agent read-only workflow): design-sound.
- SVG: `JOURNAL/session-662.svg` hand-authored (polarisation signal-flow; well-formed).
- Phantom #1 `haagKastler_…_unconditional` declined (≈10th refusal), named per
  invariant #11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — +5 theorems
  (`inner_proj_collapse`, `inner_proj_eq_polarization`, `scalarPVMMeasure_polarization`,
  `inner_proj_conj_symm`, `inner_proj_pair_add`) + 5 `assert_no_sorry` guards.
- `JOURNAL/session-662.svg` — new session art.

## Activity log highlights

- Declined ranked-#1 phantom; selected the off-diagonal arc (carry-forward #10).
- Pinned `OrthogonalProjection` API + Mathlib `inner_eq_sum_norm_sq_div_four`.
- Background 3-agent adversarial verify → design-sound + 3 flagged nuisances.
- Landed 3-lemma core (collapse / polarisation / measure form), then 2 measure
  bricks (Hermitian symmetry / band-additivity).
- Verified axiom-cleanliness via `#print axioms`; full build clean; journal + SVG.
