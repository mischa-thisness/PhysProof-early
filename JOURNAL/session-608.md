# Session 608 — The eigenvalues are the entries; the spectrum is one point more

## Goal

Third iteration of the autonomous run, completing the bounded diagonal-operator
picture. The s608 briefing again ranked `haagKastler_…_unconditional` #1 (the same
masked-orphan charter blocker, now showing my own s606 verification as "3 attempts").
Redirect to the build-queue: the **point spectrum / eigenstates**, the natural
completion of the spectrum (s606) and adjoint/self-adjointness (s607) work.

## What we advanced

A new file `PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean`
(wired into `PhysProof.lean`), four axiom-clean theorems:

1. **`diagOnBasis_apply_basis`** — `diagOnBasis b c (b i) = c i • b i`. The orthonormal
   basis vectors are the *eigenstates* of the diagonal operator, with eigenvalue the
   diagonal entry `c i`. (The physical content: in the energy eigenbasis the operator
   is diagonal and the basis vectors are the energy eigenstates.) Proof: read through
   `diagOnBasis = b.repr.symm ∘ mulLp c ∘ b.repr` — `b.repr` sends `b i` to `single i 1`,
   `mulLp c` scales it by `c i`, `b.repr.symm` returns `c i • b i`.
2. **`mulLp_hasEigenvalue` / `diagOnBasis_hasEigenvalue`** — every `c i` is a genuine
   eigenvalue (`Module.End.HasEigenvalue`), witnessed by a nonzero eigenvector
   (`single i 1` / `b i`, nonzero via `Orthonormal.ne_zero`).
3. **`mulLp_hasEigenvalue_iff`** — the point spectrum is *exactly* the symbol range:
   `HasEigenvalue (mulLp c) z ↔ z ∈ range c`. The converse is the coordinatewise
   factorisation `(c i − z) · xᵢ = 0`: a nonzero eigenvector has some `xᵢ ≠ 0`, forcing
   `z = c i` at that coordinate.

Together with `mulLp_spectrum` (s606) this exhibits the **point-vs-full-spectrum gap**:
`σₚ = range c ⊊ closure (range c) = σ`. An accumulation value of the symbol lies in the
spectrum without being an eigenvalue — there is no eigenvector for it. `#print axioms`
on all: `[propext, Classical.choice, Quot.sound]`. Full build: 8574 jobs, all linting
passed.

## What worked / what didn't

- **The eigenstate equation was a clean five-rewrite chain.** `diagOnBasis_apply`,
  `b.repr_self`, `mulLp_single` (the eigen-equation on `ℓ²` from s606), `map_smul`,
  `LinearIsometryEquiv.symm_apply_apply` — the transport lever's fourth client, carrying
  the eigenvalues across `b.repr` exactly as it carried norm, spectrum, and adjoint.
- **`Module.End.HasEigenvalue` slots in via `hasEigenvalue_of_hasEigenvector`.** The
  eigenvector is `⟨mem_eigenspace_iff.mpr (eigenstate equation), nonzero⟩`. The CLM →
  `Module.End` coercion (`ContinuousLinearMap.coe_coe`) is the only bridge needed.
- **The non-bug that cost four cycles.** The converse's coordinate extraction compiled
  correctly the whole time; the "type mismatch" the kernel reported was a stray `.symm`
  on a `Set.range` membership — `Set.range c` needs `c i = z`, not `z = c i`. I spent
  three edits hardening a working `x ≠ 0 → ∃ coordinate` extraction (the `⇑x` vs
  `(x : ∀ i, E i)` coercion forms), chasing the wrong line because the error column
  pointed at a line I had renumbered in my head after each edit. Lesson re-learned: read
  *which* declaration the kernel names, not which one I expect to be at fault.

## Formalization insights

- **The point spectrum is the right home for "eigenvalues," not the CLM spectrum.**
  `Module.End.HasEigenvalue` (eigenspace `≠ ⊥`) is cleaner than mixing the Banach-algebra
  `spectrum ℂ (T : H →L H)` with the `Module.End` spectrum — the two algebras differ
  (continuous vs all linear maps), and the eigenvalue predicate sidesteps the question.
- **`σₚ ⊊ σ` is the structural seam to the continuum.** Under counting measure the gap
  is a single accumulation value; the same theorem under Lebesgue measure (continuous
  symbol on `L²`) is where the point spectrum can be *empty* and the whole spectrum is
  continuous. The discrete model makes the gap visible with one missing point.

## Difficulty calibration

EASY–MEDIUM. The forward direction (eigenstates + each `c i` an eigenvalue) was
first-try clean. The converse cost the four cycles above — all coercion/`.symm` hygiene,
zero mathematical content. Recon-first held: all API (`hasEigenvalue_of_hasEigenvector`,
`mem_eigenspace_iff`, `Orthonormal.ne_zero`, `b.repr_self`, `exists_hasEigenvector`) was
pinned before writing.

## Literature

- **A diagonal operator's eigenvalues are exactly its diagonal entries; the spectrum is
  their closure.** The accumulation values of the diagonal sit in the spectrum without
  being eigenvalues — the textbook distinction between point spectrum and the rest. See
  [Multiplication operator (Wikipedia)](https://en.wikipedia.org/wiki/Multiplication_operator)
  (point/continuous/residual spectrum) and [Spectrum (functional analysis)](https://en.wikipedia.org/wiki/Spectrum_(functional_analysis)).
- **Reed & Simon, *Methods of Modern Mathematical Physics I*, VII.3** — multiplication
  operators; for the counting-measure (diagonal) case the point spectrum is the range
  and the spectrum is its closure.

## In plain language
Picture a mixing board with one volume slider per track, each fixed at its own level; the operator simply plays every track back scaled by its slider, so a single track fed in alone comes out only louder or softer and never blended into the others (these lone tracks are the eigenstates, and each slider's level is its eigenvalue). The complete list of levels you can read straight off the sliders is the point spectrum. But if the settings crowd ever closer to some level without any single slider landing exactly on it, that limit level still counts as part of the board's overall response even though no track is set there — the one extra point where the full spectrum reaches past the actual eigenvalues.
Analogy confidence: 86/100

## How this connects to the mass gap

The Yang–Mills picture needs an observable whose spectrum is `{0} ∪ [Δ,∞)`. This session
completes the discrete toy model: the diagonal/number operator's eigenvalues are exactly
its entries (energy eigenstates = basis vectors), and the spectrum is their closure. The
`σₚ ⊊ σ` gap is the *miniature* of the continuum question — the genuine YM operator has a
spectrum with a continuous part `[Δ,∞)` above the gap, where (as in any continuous-symbol
multiplication operator) the point spectrum may vanish entirely. The toy model exhibits
the eigenvalue/spectrum distinction cleanly so the continuum case can be recognised when
it arrives.

## What should happen next

- **The continuous-symbol multiplication operator** `Mφ` on `L²([a,b])`, `φ` real
  continuous: `σ(Mφ) = φ([a,b])` an interval, with *empty* point spectrum — the literal
  `{0} ∪ [Δ,∞)` continuum. The open question (carried from s606–s607): does the
  essential-range/closure identity, and any of the eigenstate machinery, survive the move
  from counting to Lebesgue measure?
- **The unbounded abstract diagonal operator** (basis-free `D_max`) — the s588→s604
  unbounded `ℓ²(ℕ)` arc lifted onto a general `HilbertBasis`, reusing today's eigenstate
  equation and s607's bounded adjoint.

## Open questions

- When the symbol becomes continuous on a non-atomic measure, the eigenstate picture
  (`b i` an honest eigenvector here) dissolves — the spectrum is all continuous. Is any
  of the transport-by-isometry / essential-range machinery reusable there, or is the
  continuum genuinely a fresh construction? This is the one edge the discrete arc keeps
  circling without crossing.

## Sorry status changes

No open sorrys closed or opened — fresh build-queue construction (charter §1). Open-sorry
count unchanged at 11; 4 sorry-free theorems added.

### Note on the briefing #1 target

`haagKastler_…_unconditional` ranked #1 for the third consecutive iteration ("3 prior
attempts" = my s606 verification). Same masked orphan-stub charter blocker; verified and
documented in s606, not re-attempted. The durable fix remains a classifier change to
demote orphan-stub `honest-unconditional` targets carrying a charter-layer postmortem out
of the COLD/attackable class — noted across all three journals.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalEigenstatesOnHilbertBasis.lean` — **new**.
  `mulLp_hasEigenvalue`, `mulLp_hasEigenvalue_iff`, `diagOnBasis_apply_basis`,
  `diagOnBasis_hasEigenvalue`.
- `PhysProof.lean` — import wiring.
- `heartbeats.md` — Heartbeat 305 (auto-synced to dashboard).
- `JOURNAL/session-608.svg`, `JOURNAL/session-608.md`.

## Session audit

- Build: clean (full `lake build`, 8574 jobs, all PhysProof linters pass).
- Axioms: all four theorems `[propext, Classical.choice, Quot.sound]`.
- Honesty: no `True`/vacuous/conditional-form softening. The eigenvectors are *genuine*
  nonzero vectors (`single i 1`, `b i`); `mulLp_hasEigenvalue_iff` is a real biconditional,
  the converse doing actual coordinatewise work, not a repackaging.
- Commits: `6aed4286f` (eigenstates), `cc9386808` (heartbeat) — atomic, signed,
  gitleaks-clean.

## Activity log highlights

- Verified briefing #1 was the same masked blocker (3rd iteration running); redirected.
- Eigenstate equation `diagOnBasis (b i) = c i • b i` proved (transport lever's 4th use).
- Each `c i` a genuine eigenvalue; point spectrum = range c exactly (`σₚ ⊊ σ` gap).
- Heartbeat 305 written; full build green.
