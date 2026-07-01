# Session 606 — The spectrum read off the diagonal, and its survival under a change of basis

## Goal

Continue the spectral arc the s588→s605 sequence opened. The briefing ranked
`haagKastler_is_lcqft_on_minkowski_unconditional` as the #1 attackable target
(COLD START, 0 attempts); the standing carry-forward instead pointed at the
**σ-transport** s605 deliberately deferred — `σ(diagOnBasis b c) = closure(Set.range c)`,
the spectrum of the abstract bounded diagonal operator on a Hilbert basis. The
session's job: verify the #1 pointer honestly, then land the genuine build-queue
continuation.

## What we advanced

Two axiom-clean theorems, both new, in a new file
`PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean`
(wired into `PhysProof.lean`):

1. **`mulLp_spectrum`** — `σ(mulLp c) = closure (Set.range c)` for the bounded
   sector-scaling operator on `ℓ²(ι, ℂ)`. This is the *essential range* of the
   symbol; under counting measure (discrete `ι`) the essential range collapses to
   the topological closure of the actual range, because every index carries
   positive mass. The **bounded** analogue of s604's `diagOpMax_spectrum` (which
   computed the *unbounded* `D_max` spectrum as a `LinearPMap`).
   - `⊇`: each `c i` is an eigenvalue (eigenvector `lp.single 2 i 1`); a unit
     `ContinuousLinearMap` is injective, so `algebraMap (c i) − mulLp c` killing a
     nonzero vector is not a unit; `spectrum.isClosed` lifts `range c ⊆ σ` to
     `closure (range c) ⊆ σ`.
   - `⊆`: for `z ∉ closure (range c)`, the gap `z − c i` is bounded below by
     `infDist z (range c) > 0`, so `mulLp (fun i => (z − c i)⁻¹)` (bounded by
     `1/infDist`) two-sided-inverts `z·1 − mulLp c` — the s602 resolvent argument
     recast for the `ContinuousLinearMap` Banach algebra, via
     `spectrum.mem_resolventSet_of_left_right_inverse`.

2. **`diagOnBasis_spectrum`** — `σ(diagOnBasis b c M hM) = closure (Set.range c)`,
   closing the s605 deferral. The coordinate-free statement: *any* bounded operator
   diagonal w.r.t. an orthonormal basis of any Hilbert space has spectrum equal to
   the closure of its diagonal entries.

3. **`spectrum_conjL`** (reusable lever) — `σ(e.symm ∘ A ∘ e) = σ(A)` for any
   `ContinuousLinearEquiv e`. The transport's engine.

`#print axioms` on all three: `[propext, Classical.choice, Quot.sound]` only — no
Nelson axiom, no PhysProof physics axiom, no sorry. Full project build: 8572 jobs,
all linting passed.

## What worked / what didn't

- **The s602 machinery transferred verbatim.** `infDist_pos_iff_notMem_closure`,
  `infDist_le_dist_of_mem`, `one_div_le_one_div_of_le`, the coordinatewise
  `field_simp`-closes-the-resolvent pattern — all lifted straight from the
  unbounded `diagResolvent` proof. The only genuinely new estimate-free step was
  recognizing that the bounded-operator spectrum lives in the algebra
  `H →L[ℂ] H` and uses `spectrum.mem_iff` / `mem_resolventSet_of_left_right_inverse`
  rather than the `LinearPMap.resolventSet` API.
- **The transport's "risk" (flagged by s605 + the narrative) dissolved into a
  clean hand-rolled lemma.** Mathlib carries `LinearEquiv.conj` / `conjRingEquiv`
  only for bare `Module.End` (plain linear endomorphisms), not continuous ones.
  Rather than fight to build an `AlgEquiv (ℓ² →L ℓ²) (H →L H)`, I proved
  `isUnit_conjL` directly: the conjugate of an inverse is the inverse of the
  conjugate. ~40 lines, fully elementary, no uncertain API.
- **Coercion friction, as ever.** `mulLp_apply` is stated with the `(· : ∀ i, E i)`
  Pi-coercion while `lp.single_apply_ne` is FunLike (`⇑`); they don't connect under
  `simp only`, so `mulLp_single`'s eigen-equation needed `lp.coeFn_single` +
  `Pi.single_apply` + `split_ifs` instead. And the symm-coe in the transport wanted
  `coe_symm_toContinuousLinearEquiv` (`⇑e.toCLE.symm = e.symm`), not the reversed
  `toContinuousLinearEquiv_symm` I first reached for.
- **`field_simp` over-closed.** It discharged the resolvent identities completely,
  leaving a "no goals" error on the trailing `ring` — removed.

## Formalization insights

- **`DecidableEq` belongs in the type only where the statement names `lp.single`.**
  The eigen lemmas mention `lp.single` (which needs `DecidableEq ι`), so they carry
  `open scoped Classical in`; the spectrum theorems never write `lp.single` in their
  type, so they stay `DecidableEq`-free and the `unusedDecidableInType` linter is
  satisfied. The class-membership boundary is exactly the statement, not the proof.
- **`open scoped Classical in` precedes the docstring, not the `lemma`.** Placed
  between docstring and `lemma`, it parses as "unexpected token open".
- **Transport-by-isometry now has a named, reusable engine.** s605 introduced the
  *method* (push the estimate across `b.repr`); this session gives it a lemma
  (`spectrum_conjL`) that any future basis-transport can call, rather than
  re-deriving the conjugation each time.

## Difficulty calibration

s605 rated the σ-transport HARD ("the riskier piece — algebra-iso conjugation"), actually MEDIUM. The recon (deciding algebra-iso vs
resolvent-preimage fork *before* writing) paid off exactly as it has every time
this arc — the fork was a false dilemma; a direct `IsUnit`-conjugation lemma
sidesteps both. The `mulLp_spectrum` core was EASY-MEDIUM (s602 machinery reuse).
Total: ~5 build cycles, all fixes mechanical (coercion forms, lemma-name swaps,
`field_simp` over-closing), zero mathematical walls.

## Literature

- **Multiplication-operator spectrum = essential range of the symbol** is the
  classical result here. For `Mφ` on `L²(K, μ)`, `σ(Mφ) = ess-range(φ)`; the
  diagonal operator on `ℓ²` is the counting-measure case, where the essential range
  is the topological closure of `range(φ)` since every point has positive mass.
  See the [Multiplication operator (Wikipedia)](https://en.wikipedia.org/wiki/Multiplication_operator)
  summary and [Multiplication Operators on Hilbert Spaces (arXiv:2403.12992)](https://arxiv.org/pdf/2403.12992).
- **Reed & Simon, *Methods of Modern Mathematical Physics I*, VII.3** — multiplication
  operators, `‖Mφ‖ = ‖φ‖_∞`, and the spectral theorem's multiplication-operator form
  (every self-adjoint operator is unitarily equivalent to a multiplication operator).
- **Conway, *A Course in Functional Analysis*, IX.2** — diagonalisable operators.
- The abstract-multiplication-operator essential spectrum line of work
  ([arXiv:2204.03805](https://arxiv.org/pdf/2204.03805)) confirms the framing
  generalizes well beyond the discrete case — the natural next target.

## In plain language
Picture a mixing board where each slider independently stretches or shrinks its own channel by a fixed factor. This session proved that the machine's full menu of stretch factors — its spectrum — is exactly the set of numbers printed on the sliders, together with any value the sliders crowd up toward but never quite reach. It then showed that if you rebuild the very same machine on a rotated set of channels, reading the slider settings off the rebuilt board gives the identical menu: the collection of gains is a property of the machine itself, not of how you happened to label its axes.
Analogy confidence: 84/100

## How this connects to the mass gap

The diagonal/number operator is the toy model for the Yang–Mills spectral picture:
a self-adjoint operator with `0` in its spectrum and a clean gap above it. The
s588→s604 arc reached the mass-gap *shape* on the **discrete** spectrum
(`{0} ∪ {gap}`). This session completes the **bounded multiplication operator's
essential-range spectrum**, the structural step that the genuine YM continuum half
(`{0} ∪ [Δ, ∞)`) will need — that case is a multiplication operator with a
*continuous* symbol on `L²`, whose essential range is an interval rather than a
discrete set. `mulLp_spectrum` and `spectrum_conjL` are exactly the bounded-operator,
basis-transport tools that continuum step reuses; only the symbol's measure space
changes (counting → Lebesgue).

## What should happen next

- **The continuous-symbol multiplication operator** `Mφ` on `L²([a,b])` with `φ`
  continuous: `σ(Mφ) = φ([a,b])`, an interval — the first operator in this arc whose
  spectrum is a *continuum*, not a discrete set. This is the genuine `{0} ∪ [Δ,∞)`
  half the discrete diagonal operator structurally cannot reach.
- **Self-adjointness of `diagOnBasis`** when `c` is real-valued — transports from
  `mulLp`'s adjoint by the same conjugation, now that `spectrum_conjL` exists.
- **Fock transport** (`BoseFockSpace` number operator) once the `Sym[ℂ]^n` sector
  norms land — `mulLp` already abstracts over the family `E`, so the sector-scaling
  operator is in hand the moment the sector norms exist.

## Open questions

- **Discrete witness vs. the mass-gap continuum** (carried from the s606 narrative).
  Every operator this arc has built has a discrete (or discrete-closure) spectrum;
  the YM shape needs a continuum above the gap. `mulLp_spectrum` is the
  counting-measure case of a theorem that holds for any measure — does the
  Lebesgue-measure case (continuous symbol) transfer as cleanly, or does the
  essential-range/closure gap (which collapses under counting measure) reopen?
- Is `spectrum_conjL` worth promoting to a more general home (e.g. a `Util` or
  `Operator/Basic` module) given it is measure-/basis-agnostic? Left local for now;
  promote when a second caller appears (level-2 refactor, propose first).

## Sorry status changes

No open sorrys closed or opened. The two landed theorems are fresh declarations,
not previously-sorried targets — they are build-queue construction per the s397
charter, the correct work when the ranked attackable pool is a charter-layer
blocker (see the note below). Open-sorry count unchanged at 11; ~10 sorry-free
theorems/lemmas added.

### Note on the briefing #1 target

`haagKastler_is_lcqft_on_minkowski_unconditional` was ranked #1, "COLD START,
0 attempts." `attempt-log.py --show` reveals **2 prior attempts** (s468 companion-add,
s469 physical-realism-blocked POSTMORTEM); the sorry-db entry is an orphan stub
(`file=""`, `line=0`), which is exactly why the triage mislabeled it cold. This is
the third recurrence of the `project_briefing_fatigued_as_attackable` pattern
(s605: horizontalLift; s606: haagKastler). The s469 verdict stands and is correct:
the `Nonempty (Σ subalg : Set → Type, isotony × embed)` type admits a trivial
closure `subalg := fun _ => Empty` (isotony/embedding via `Empty.elim`) that
typechecks, evades all four honest-count detectors, but is physically meaningless
(the empty subalgebra). Honest closure requires an `lcqft_to_hkTheory_recovery`
bridge in `HaagKastler.lean` + a Lorentzian-metric layer on `GlobHypSpacetime`
(both currently opaque/axiom) — a multi-session charter build. **Did not close it.**
Logged a verification attempt (#3) and redirected to the build queue.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalSpectrumOnHilbertBasis.lean` — **new**.
  `notIsUnit_of_apply_eq_zero`, `mulLp_single`, `single_one_ne_zero'`,
  `mulLp_symbol_mem_spectrum`, `mulLp_closure_range_subset_spectrum`,
  `mulLp_spectrum_subset`, `mulLp_spectrum`; `isUnit_conj_of`, `comp_conj_comp_symm`,
  `isUnit_conjL`, `algebraMap_sub_conj`, `spectrum_conjL`, `diagOnBasis_spectrum`.
- `PhysProof.lean` — import wiring.
- `JOURNAL/session-606.svg`, `JOURNAL/session-606.md` — session artifacts.

## Session audit

- Build: clean (full `lake build`, 8572 jobs, all PhysProof linters pass).
- Axioms: `mulLp_spectrum`, `diagOnBasis_spectrum`, `spectrum_conjL` all
  `[propext, Classical.choice, Quot.sound]`.
- Honesty: no `True`/vacuous/conditional-form softening; both theorems state the
  genuine essential-range conclusion. The eigenvalue direction uses a *real*
  nonzero eigenvector (`single i 1`), not a vacuous witness. The transport is a
  genuine spectrum equality, not a restatement.
- Commits: `e9f7716e4` (core), `cb027d002` (transport) — atomic, signed,
  gitleaks-clean.

## Activity log highlights

- Verified the briefing #1 was a masked fatigued/build-queue item; did not swing.
- `mulLp_spectrum` proved (eigenvalue ⊇ + resolvent ⊆), axiom-clean.
- Scouted the transport fork; decided hand-rolled `IsUnit`-conjugation over
  uncertain Mathlib `AlgEquiv`-on-continuous-endomorphisms.
- `diagOnBasis_spectrum` proved via `spectrum_conjL` + `mulLp_spectrum`.
