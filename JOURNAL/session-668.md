# Session 668 — 2026-06-18

> _A probability measure already remembers the phase — the parallelogram law
> is how you make it confess._

Regime: PROOF · autonomous · scope: resume the off-diagonal spectral-integral
staircase in `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — land
the Jordan–von Neumann *input* bricks the general-`f` sesquilinearity frontier
will consume, not the scanner's phantom #1.

## Goal

The briefing ranked `haagKastler_is_lcqft_on_minkowski_unconditional` #1 for the
~13th time; it is the `PEmpty.elim` phantom (degenerately true, no non-gameable
strengthening expressible until the Lorentzian-metric/algebra layers exist), so
per invariant #11 it is refused, not swung at. The genuine frontier — named in
every carry-forward since s662 — is the off-diagonal functional calculus
`⟨x, f(A) y⟩ = ∫ f dμ_{x,y}`. s666 finished it at the **indicator** level
(`offDiagIntegral_indicator_*`: a complete Hermitian sesquilinear form on `1_S`);
the named-but-unstarted remainder is **general-`f` sesquilinearity** via
Jordan–von Neumann / simple-function density — correctly priced as multi-session.
The honest single-session move is to land the *load-bearing inputs* that wall
consumes, each standalone-true and reusable (the s622 incremental-construction
discipline), rather than half-start the wall and bank a `sorry`.

## What we proved

Six sorry-free, axiom-clean lemmas, gated by the full project build (8611 jobs,
all linting passed):

- `scalarPVMMeasure_integrable_of_bounded` — a bounded a.e.-strongly-measurable
  `f : ℝ → ℂ` is integrable against any `scalarPVMMeasure E v` (each is a finite
  measure of total mass `‖v‖²`); one move, `(integrable_const C).mono' …`. This
  discharges the integrability side-conditions of the whole off-diagonal API.
- `scalarPVMMeasure_parallelogram_measure` — the set-level parallelogram lifted to
  the measures themselves, `μ_{x+y} + μ_{x-y} = 2 • (μ_x + μ_y)`, by `Measure.ext`
  from the existing set-level lemma (template: `scalarPVMMeasure_smul_measure`).
- `integral_scalarPVMMeasure_parallelogram` — the integral parallelogram law
  `∫f dμ_{x+y} + ∫f dμ_{x-y} = 2(∫f dμ_x + ∫f dμ_y)` for integrable `f`: the precise
  Jordan–von Neumann hypothesis the general-`f` lift will discharge against.
- `integral_scalarPVMMeasure_parallelogram_of_bounded`, `offDiagIntegral_add_of_bounded`,
  `offDiagIntegral_sub_of_bounded` — the three previous facts with their (4 and 8)
  integrability hypotheses discharged from boundedness, so the linearity is usable
  without hypothesis spam at every call site.

## What worked

- Recon-then-prove with **adversarial statement-verify before any investment**: a
  two-agent read-only workflow (worktree proof-delegation can't typecheck, per s649)
  grep-verified every Mathlib signature and stress-tested all four proposed
  statements for vacuity/circularity/falsity — verdict GO, with one fix folded in.
- The recon caught **three live renames/gotchas before a single build cycle**:
  `eventually_of_forall` is gone (use `Filter.Eventually.of_forall`), there is no
  plain `Measure.ext_iff`, and `integral_smul_measure` yields `c.toReal • ∫` (a
  *real* scalar) — exactly the seam B3 later snagged on.
- **Honouring the carry-forward kept the session honest**: "do not swing the
  phantom; land the JvN inputs, the wall is multi-session" has been stable six
  sessions, and following it produced six shippable bricks instead of one open
  skeleton (the s605 bank-the-clean-layer lesson, applied deliberately).
- **The adversary's one correctness fix mattered**: B4's measurability had to be
  measure-*free* `Measurable f` (not `AEStronglyMeasurable f μ` for one `μ`), so a
  single witness covers all four shifted diagonal measures via `.aestronglyMeasurable`.

## Proof patterns discovered

- **When an integral hands you a real-smul, reach for `Module`-keyed algebra, not
  the `Algebra`/`RCLike` coercion lemmas.** `integral_smul_measure` produces the
  `Module ℝ ℂ` (NormedSpace) real-smul; `Complex.real_smul` / `RCLike.real_smul_eq_coe_mul`
  are keyed on `Algebra.toSMul`, defeq but a different discrimination tree, so `rw`
  *and* `simp` both miss (simp marks the lemma "unused"). `two_smul (R := ℝ)` sits
  on the right instance and collapses `(2:ℝ)•Z → Z + Z`; `two_mul` does the same to
  `2 * Z`; the sides are then literally equal — zero coercion dance.
- **A defeq `change` does not switch a smul instance** — typeclass resolution
  returns the same `Module` instance you started with, so `change (2:ℝ) • _` did
  *not* unblock the `Algebra`-keyed rewrite. The instance has to be sidestepped by
  choosing a lemma keyed on it, not retyped around.
- **Measure-level lift = `Measure.ext` + the set-level fact**, every time: the
  parallelogram-measure brick is byte-for-byte the shape of `scalarPVMMeasure_smul_measure`
  (`ext S hS; simp [Measure.add_apply, Measure.smul_apply, smul_eq_mul]; exact <set-lemma>`).

## Formalization insights

- The s665 instance diamond is not a one-off: it **recurs one level up**, at the
  integral rather than the indicator. The fix idiom should be promoted from "use
  `RCLike.real_smul_eq_coe_mul`" to "match the instance the integral actually used"
  — which, for `integral_smul_measure`, is `Module ℝ ℂ`, hence `two_smul`/`add_smul`.
- The four diagonal measures `μ_{x±y}, μ_{x±iy}` are all `IsFiniteMeasure` instances
  already in the file, so boundedness ⇒ integrability is automatic and uniform —
  one lemma (`scalarPVMMeasure_integrable_of_bounded`) collapses 4- and 8-fold
  hypothesis lists to a single boundedness witness reused across measures.

## The hard part

B3 was the only brick that fought, and exactly where the adversary said it would
("the fiddly `ℝ≥0∞ → toReal → ℝ-smul → ℂ` cleanup; budget verify there"). Three
finishers failed in sequence — `rw [Complex.real_smul]`, `simp [Complex.real_smul]`,
`simp [RCLike.real_smul_eq_coe_mul]` — each missing the `Module`-keyed smul the
integral produced, before `two_smul (R := ℝ), two_mul` landed it. The mathematics
was never in doubt (recon confirmed it up front); the cost was entirely the
instance bookkeeping.

## Difficulty calibration

- `scalarPVMMeasure_integrable_of_bounded`: rated TRIVIAL, actually TRIVIAL — one application of `Integrable.mono'` against the finite-measure instance.
- `scalarPVMMeasure_parallelogram_measure`: rated EASY, actually EASY — `Measure.ext` + the set-level lemma, the `smul_measure` template.
- `integral_scalarPVMMeasure_parallelogram`: rated EASY, actually MEDIUM — the real-smul cleanup hit the s665 `Module`-vs-`Algebra` instance diamond, three failed finishers before `two_smul`.
- `offDiagIntegral_add_of_bounded`: rated TRIVIAL, actually TRIVIAL — eight uniform applications of B1, `.aestronglyMeasurable` covering all four measures.

## In plain language
Picture two quantum states as the two sides of a parallelogram, and their sum and difference as its two diagonals. There is an old geometry rule — the parallelogram law — that ties the diagonals to the sides: square the lengths of the two diagonals, add them, and you get exactly twice the sum of the squared sides. This session nailed down that length-bookkeeping rule for the measuring tools that record only magnitudes (first for the spectral measures themselves, then for their weighted running totals), because once the lengths are known to obey the rule you can later run it backwards to recover the hidden angle — the complex phase relating the two states — that magnitude-only measurements appear to throw away.
Analogy confidence: 84/100

## How this connects to the mass gap

`scalarPVMMeasure` and the off-diagonal functional calculus are charter Layer 1
(in-house spectral theory) — the spectral decomposition of the Hamiltonian that
the mass-gap statement is phrased against (`E((0,Δ)) = 0` ⟺ `μ_x((0,Δ)) = 0` for
all `x`). The diagonal calculus `⟨x, f(A) x⟩ = ∫ f dμ_x` only sees probabilities;
the full spectral theorem → Stone → Wightman reconstruction chain needs the
*off-diagonal* `⟨x, f(A) y⟩`, which is sesquilinear and complex-valued. The
parallelogram bricks landed here are the analytic inputs that let the diagonal
probability measure be polarised back into that complex amplitude — the same
Jordan–von Neumann move, operator-valued.

## What should happen next

- Do not re-swing the indicator level (done) or the phantoms (`haagKastler`
  PEmpty.elim; `horizontalLift` charter-Layer-7 FATIGUED).
- **General-`f` additivity-in-`y`**: with the integral parallelogram law (B3) and
  the quadratic homogeneity (`integral_scalarPVMMeasure_smul`) both now in hand,
  the Jordan–von Neumann argument has its two analytic inputs. The residual is the
  JvN bookkeeping (real polarisation additive from the parallelogram, then ℝ- then
  ℂ-homogeneity by a density/continuity step). Multi-session; the residual is the
  density/continuity argument, not the algebra (hb 364 free/residual filter).
- **Then Riesz-represent** `(x,y) ↦ ⟨x, f(A) y⟩` to recover bounded `f(A)`
  off-diagonal — the terminal capstone (Reed & Simon §VII).

## Sorry status changes

No open `sorry` was discharged — these are six **new** genuine theorems, not
sorry-closures (the frontier brick they feed remains honestly multi-session). Open
count stays at 23; genuine `done` rises by six. No `permanent-by-design` /
`honest-open-gap` sorry was touched. The scanner's phantom #1 was refused with a
named reason, not attempted.

## Session audit

- All always-load docs read at session start (DIRECTIVES, AUTONOMY, PROTOCOLS,
  OPERATIONS, GOTCHAS, EFFORT-PROTOCOL + the rest via the briefing contract).
- Full `lake build` clean (8611 jobs, all linting passed); six `assert_no_sorry`
  regression guards added.
- Honest-count discipline held: no `True`/vacuous/conditional-form softening, no
  axiom-discharge-against-self; all six bodies do real measure-theoretic work.
- Effort protocol: the phantom #1 and FATIGUED `horizontalLift` stayed off the
  RED ladder per the fatigued-class rule; the session worked the genuine frontier.

## Literature

- **P. Jordan & J. von Neumann, "On inner products in linear, metric spaces,"**
  *Annals of Mathematics* **36** (1935), 719–723. The theorem this session's bricks
  serve: a norm comes from an inner product **iff** the parallelogram law
  `‖x+y‖² + ‖x−y‖² = 2‖x‖² + 2‖y‖²` holds, and the polarization identity recovers
  the inner product. The off-diagonal arc is the operator-valued shadow: `μ_v =
  ‖E(·)v‖²` is the norm-squared, the parallelogram law (now at measure and integral
  level) is the JvN hypothesis, and polarisation reconstructs `⟨x, E(·) y⟩`.
- **M. Reed & B. Simon, *Methods of Modern Mathematical Physics I: Functional
  Analysis*, §VII** — the spectral theorem and the `∫ f dμ_{x,y}` functional
  calculus this arc climbs toward (the terminal Riesz-representation step).

Sources:
- [Jordan–von Neumann theorem (notes), M. Rosenzweig](https://matthewhr.wordpress.com/wp-content/uploads/2012/09/jordan-von-neumann-theorem.pdf)
- [Polarization identity — Wikipedia](https://en.wikipedia.org/wiki/Polarization_identity)
