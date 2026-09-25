# Proof Patterns (Reusable)

Patterns that have appeared across multiple sessions. Use them before
reinventing — each one replaced a longer ad-hoc argument with something
short and composable.

This doc is the extracted home for the patterns originally inlined in
CLAUDE.md. CLAUDE.md now keeps a one-line summary and a link here.

---

## 1. Monotone bounded → Cauchy

If `aₙ` is monotone+bounded in ℝ, then `aₙ → L` by `tendsto_atTop_ciSup`,
so `‖Tₘ x − Tₙ x‖ < ε`. Used for PVM integral convergence.

## 2. Sorry proof-irrelevance

`integralBounded E f h₁ = integralBounded E f h₂ by rfl` — Lean 4's
`sorry` is canonical, so two `sorry`-containing proof terms of the same
proposition produce definitionally equal values. Enables compositional
reasoning that treats `sorry`'d sub-proofs as placeholders without
obstructing downstream `rfl`.

## 3. Structure extensionality via `mk.injEq`

For nested structures (e.g. `SpectralMeasure` wrapping PVM),
`funext + mk.injEq` lifts pointwise equality through all layers. Proved
`spectralMeasure_unique` in 12 lines.

## 4. Indicator truncation for dense domains

To show `D` is dense, construct `xₙ = E({|f| ≤ N}) x ∈ D`, show
`xₙ → x`. Domain membership follows from a uniform bound on the
truncated integrals.

## 5. BF determinism for frame conditions

Augment the main theorem's return type with a companion property.
The companion then follows from `bfMultiStep_terminal_eq` (terminal
states are unique). 6 lines instead of re-deriving the trace.

## 6. Triangle structural-witness template (session 272→469)

When three existing `Validation/` Measurements (or three concrete
witnesses of any kind) witness the same physical principle from
distinct angles, lift them to type-level via a `Triangle` structure
with three named-side fields plus a `canonicalTriangle : Triangle`
instance, three accessor `rfl` lemmas, and a structural-unity
theorem that names the shared role.

Worked instances:

- `PhysProof/Foundations/InformationThermodynamics/Triangle.lean`
  (session 272) — `kT ln 2` fixed point across energy/work/time.
- `PhysProof/Foundations/Holography/BekensteinBousso.lean`
  (session 276) — geometric constant `1/4` across the three holographic
  bounds.
- `PhysProof/Foundations/Pregeometry/Triangle.lean` (session 280) —
  minimum discrete quantum ≥ 1 across causal-set / spin-network / LQC.
- `PhysProof/Foundations/ConstructorTheory/ImpossibilityTriangle.lean`
  (session 469) — the first *negative* through-line: `Task.IsImpossible`
  shared across no-cloning / no-signaling / mass-gap. Use this as the
  template for future no-go-theorem families (Bell's theorem, spectral-gap
  undecidability).

Each Triangle that survives ≥ 2 sessions has been promoted to a
`Tetrahedron` by adding a structurally-distinct *operational* fourth
vertex (Moreva 2014 visibility / GW150914 dynamic formation /
Barbero-Immirzi calibration). The pattern is now a stable template; CLAUDE.md
documents the criteria for adding a fifth family.

## 7. Honest `_unconditional` companion convention (session 247→469)

When a capstone theorem is conditional-form (takes its conclusion as
input and projects via tuple) OR axiom-discharged (body invokes an
axiom whose statement IS the conclusion), keep the original as a
valid reduction lemma AND add an honest `*_unconditional` companion
with the same conclusion *without* the smuggled hypothesis (or axiom)
and `sorry` as the body. The companion is tagged `honest-unconditional`
in `.sorry-db` and links back to the conditional variant via docstring.

Worked instances (all use the same docstring template):

- `yang_mills_existence_and_mass_gap_unconditional` (the canonical
  example; conditional-form companion at `Targets/MassGapFromLattice.lean`).
- `physproof_isAware_unconditional` (s258, axiom-discharged companion).
- `lattice_to_wightman_unconditional_strong` (s439, strengthened companion).
- `horizontalLift_exists_unconditional` (s469, EW-5's session — added
  for the ODE-axiom-discharged `horizontalLift_exists`).

Template (copy verbatim, adapt names):

```lean
/-- **UNCONDITIONAL <Name> — OPEN.**

    <Honest statement without smuggled hypothesis or axiom.>

    **What would close this companion.** <Named referent — e.g.
    Picard-Lindelof for the horizontal-lift ODE, charter Layer N>.

    Companion to the conditional-form / axiom-discharged
    `<original_name>` above (session N). -/
theorem <name>_unconditional <inputs> : <conclusion> := by
  sorry
  -- NOTE: honest companion added session N.
```

This pattern is the project's primary defence against "headline done
count" inflation. Run `make conditional-form` and `make axiom-discharge`
to find capstones missing companions.

### The blind spot: a warrant-empty hypothesis TYPE (measured s901)

The convention removes a smuggled hypothesis **value** (the conclusion taken
as input) or a smuggled axiom in the proof **body**. It says nothing about a
hypothesis whose *type* carries a refuted axiom in its closure — and a
`Prop`-valued definition used as a binder injects its own closure into every
theorem quantifying over it, so **no proof-level repair can remove it**
(the s815–s817 hypothesis-type finding, `docs/AUDIT-PROTOCOL.md` § Manual
audit dimensions).

Measured instance (s901; historical since both axioms were deleted, in s905
and s906, and `make warrant-empty` now reads 0). `SpectralMeasure.Represents`
and `PVMRepresents` were predicates whose own `#print axioms` listed *both*
kernel-refuted PVM axioms
(`weighted_stepFun_L2_convergence`, `integralBounded_indicatorBdd_tendsto_axiom`).
Three `_unconditional` companions quantify over them:

- `stones_theorem_forward_unconditional`
- `spectralGenerator_extends_unconditional`
- `spectralGenerator_restriction_unconditional`

All three are honest **by this convention's own criterion** — s797 removed the
conditional hypothesis each was written to discharge — and all three are
warrant-empty regardless, because the binder is. `make warrant-empty` sees
them; `make conditional-form` and `make axiom-discharge` cannot, because
nothing about their *form* is wrong.

**How to apply.** When adding a companion, run `collectAxioms` on the
*hypothesis types*, not only on the theorem. A companion over a contaminated
predicate is not an honest companion; it is the same claim with the
contamination moved from the body to the binder, where the form-detectors do
not look. The repair is a predicate migration (road-001 U4), never a
re-proof.

---

## 8. Unsign the identity before integrating it (session 902)

**Symptom.** A linear-algebra identity you need has minus signs in it, and the
step you want to take through it — `Measure.ext`, `integral_add_measure`,
anything measure-theoretic — only accepts **positive** measures. `∫ f dμ − ∫ f dν`
is not an integral against anything, and Mathlib will not pretend otherwise.

**Pattern.** Move every term to the side where it appears with a `+`. The signed
statement `A − B = C − D` is unusable; the unsigned `A + D = C + B` is
`Measure.ext` followed by `integral_add_measure`. Recover the signed form
afterwards, in a ring where subtraction is free.

Worked example (`SpectralMeasure.lean`, `scalarPVMMeasure_hexagon`): additivity
of the polarised off-diagonal integral was described in-file as "the genuinely
hard analytic step", to be reached by Jordan–von Neumann or by simple-function
density. It is neither. The whole content is

    μ_{a+b+c} + μ_{a−c} + μ_{b−c} = μ_{a+b−c} + μ_{a+c} + μ_{b+c}

— six terms, all positive, both sides sums of measures — whose set-level content
is just "`Re ⟪p,q⟫` is additive in `p`". Four lines.

**When to reach for it.** Any time a polarisation, a parallelogram law, or an
inclusion–exclusion has to pass through positive-measure machinery.

**Corollary worth knowing.** Mathlib's positivity requirement reads as a
limitation and is really a design hint: it forces you to find the unsigned form
of your identity, which in this case was shorter, more symmetric, and served both
slots of the sesquilinear form at once (via the evenness `μ_{−v} = μ_v`).

## 9. The same vector in both slots (session 902)

**Symptom.** You want an operator identity `A = B` and the natural proof needs
information about `⟪x, A y⟫` for *independent* `x, y` — which means fighting the
full sesquilinear form.

**Pattern.** Over `ℂ`, a **diagonal** identity is already an operator identity:
`inner_map_self_eq_zero` gives `(∀ x, ⟪D x, x⟫ = 0) ↔ D = 0`, with **no symmetry
hypothesis**. So the problem is never "how do I prove this" but "**can I write
this statement with the same vector in both slots?**"

Worked examples, all in `SpectralMeasure.lean`, all downstream of one lemma
(`offDiagIntegral_self`, which makes the diagonal an honest integral against
`μ_x`):

- self-adjointness for real symbols;
- positivity for nonnegative ones (`integral_nonneg`, and nothing more);
- `E(S) T E(S) = ∫ (1_S g) dE` — note `E(S) T` does **not** have the right shape
  and `E(S) T E(S)` does, which is the whole reason to sandwich;
- the sharp norm constant, via the numerical radius.

**The move when the shape is wrong.** If the statement will not sit on the
diagonal, look for a *conjugated* form of it that will, prove that, and then peel
the extra factor off algebraically. Peeling worked here because the sandwiches
carry their projections on the outside, so `E(S)·(E(S) T E(S)) = E(S) T E(S)` by
idempotence and `E(S)·(E(Sᶜ) T E(Sᶜ)) = 0` on contact — no orthogonal-complement
argument needed.

**The blind spot.** It does not reach products of two *different* operators:
`⟪x, T_f T_g x⟫` has different vectors in the two slots and no sandwich rescues
it. That is exactly where session 902's reconstruction had to fall back on an
approximation argument, and the only place it did.

## 10. Bound-witness independence unblocks symbol induction (session 902)

**Symptom.** An operator is defined as `Op f (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)`.
Any induction *over the symbol* — split `f` into two pieces, approximate it,
rewrite it — must produce matching measurability and bound witnesses for every
piece, and the natural bound on a product or sum is never the `C` the caller
supplied. `rw` cannot help: the witness *types* mention the symbol.

**Pattern.** Prove once that the operator depends on neither witness:

    theorem Op_congr' (h : f₁ = f₂) (m₁ b₁ m₂ b₂) : Op f₁ m₁ b₁ = Op f₂ m₂ b₂ := by
      subst h; rfl

`rfl` closes it because the witnesses are `Prop`s and Lean's proof irrelevance is
definitional — **including when the two bound constants differ**, which is the
half that actually matters. Reach for this immediately in any such induction;
without it essentially every rewrite in the argument needs a bespoke transport.

**Measured cost.** In `pvmBorelOp_mul` (session 902) the mathematics was about
four lines per case and essentially all the remaining length was witness
plumbing.

## Encoding hazards — ℂ and Matrix arithmetic

This subsection is *not* about proof strategies; it is about Lean encoding
pitfalls where the mathematics is trivial but the literal Lean term is
treacherous. Each item lists the symptom, the wrong reflex, and the working
fix. The sessions cited each lost real time to the hazard before finding
the fix; recording them here is heartbeat 199's directive.

### H1. `Complex.ext_iff` to close `i²`-heavy leaves

**Symptom.** A concrete `ℂ`-equality involves `i² = -1` (most commonly via
`Complex.I * Complex.I`, or a `(2·I)²` prefactor surviving a `pow`/`sq`
unfold).  `ring` does nothing useful because it treats `Complex.I` as a
free indeterminate; `norm_num` does not know `I² = -1` either; even with
`Complex.I_sq` in the simp set, `simp` may never produce a bare `I^2`
shape for the rewrite to fire.

**Wrong reflex.** Stack `simp [Complex.I_sq]; ring_nf; ring` and hope one
combination clicks. They will not — `Complex.I_sq` is reported "unused"
because the cycle never produces `I^2`.

**Working pattern.** Decompose to real and imaginary parts via
`Complex.ext_iff`. Lift each side's `.re` and `.im` separately; the `re`
and `im` fields of `Complex.I` are `0` and `1`, so the `i²` collapses to
arithmetic on ℝ and the leaf closes by `norm_num` / `ring`:

```lean
-- inside an entrywise case-bash where i² appears
simp [gellMannMatrix, gellMann, gm3raw, Ring.lie_def, Fin.sum_univ_eight,
      Matrix.smul_apply, Complex.ext_iff] <;> norm_num
```

Encountered: session 462 (`gellMannMatrix_bracket_eq` brick 2, leaf
closure for the `b=1` slice). Confirmed across all eight per-`b`
`gmmBracketSlice` lemmas.

### H2. The two `SMul ℝ ℂ` instances (scoped vs canonical)

**Symptom.** A goal contains `(r : ℝ) • (z : ℂ)` (typically inside a re/im
expansion). Lemmas with the morally correct name — `Complex.smul_re`,
`Complex.real_smul` — *do not fire*. They are in scope, they typecheck,
they reduce to the right thing on paper, and `simp` refuses to apply
them.

**Wrong reflex.** Cycle through lemma names (`Complex.smul_re` →
`Complex.real_smul` → `Algebra.smul_def` → custom `rsmul` helper),
rebuilding each time at ~200 s per attempt.

**Root cause.** `Complex` carries *two* `SMul ℝ ℂ` instances:
`scoped instance instSMulRealComplex` (used internally to bootstrap the
module structure) and the canonical one from `Module ℝ ℂ`. The lemmas
about the scoped instance are silently mismatched against the canonical
smul that surfaces in matrix-of-complex arithmetic. The two instances
are definitionally equal but syntactically distinct — `simp`'s
discrimination tree sees different terms.

**Working pattern.** Reformulate the statement so the smul lives on
`ℂ → ℂ`, where it is plain multiplication (`smul_eq_mul`, no
ambiguity). The brick 3a proof became 30 LOC over ℂ after weeks of
friction on the ℝ-version. When the consumer is downstream
ℂ-coefficient work (the matrix-commutator bridge casts to ℂ anyway),
the ℂ-version is also the *correct* downstream form.

Encountered: session 463 (`gellMannMatrix_linearIndependent`,
reformulated from ℝ-linear to ℂ-linear independence).

### H3. `linear_combination` on a non-`CommRing`

**Symptom.** `linear_combination` fails with `failed to synthesize
CommSemiring (Matrix (Fin 3) (Fin 3) ℂ)`. The goal is a purely additive
identity (no multiplication needed); `linear_combination` defaults to
`ring` as the normalizer, and `ring` requires `CommSemiring`.

**Wrong reflex.** Replace `linear_combination` with chained `rw [neg_add,
mul_comm, ...]` rituals; or attempt `linarith` (also requires a linear
ordered field).

**Working pattern.** Use `linear_combination (norm := abel)`. The `abel`
normalizer works in any additive commutative group — exactly what
matrix addition is. The hypothesis still combines the same way; only
the closer changes.

```lean
-- matrix Jacobi: -A + -B + -C = 0 from lie_jacobi : A + B + C = 0
linear_combination (norm := abel) -h
```

Encountered: session 464 (`gMM_jacobi`, converting Mathlib's
`lie_jacobi` from `⁅·,⁅·,·⁆⁆` to `⁅⁅·,·⁆,·⁆` cyclic form).

### H4. `mul_smul` is ambiguous; name the instance

**Symptom.** `rw [mul_smul]` (or `rw [← mul_smul]`) fails with `Ambiguous
term: Matrix.mul_smul vs SemigroupAction.mul_smul`. Both interpretations
typecheck against the same goal; the elaborator cannot decide.

**Wrong reflex.** Try `simp only [mul_smul]` (still ambiguous in some
contexts); or write a sledgehammer `simp` set hoping the right rewrite
fires.

**Working pattern.** Disambiguate by full name. For the scalar action
`(a * b) • c = a • b • c`, name it explicitly:

```lean
rw [← SemigroupAction.mul_smul (2 * Complex.I) (2 * Complex.I)]
```

`Matrix.mul_smul` is about matrix multiplication interacting with a
scalar action and rarely applies in the situations where you reach for
`SemigroupAction.mul_smul`. When in doubt, name it.

Encountered: session 464 (`gMM_doubleBracket`, factoring `(2i)² = (2i) *
(2i)` and pushing the `(2i)` outside the outer smul).

---

## Tooling hazards — bash + esbuild traps the linter doesn't catch

These are not Lean hazards; they bite when editing the build harness
(`scripts/end-session.sh`, `scripts/compose-briefing.py`,
`dashboard/src/html/shell.js`). Each one will fail *silently or
misleadingly* — the wrong error message, no error at all, or a
green build followed by a broken runtime.

### H5. `grep` exit-1 under `set -euo pipefail`

**Symptom:** an end-session.sh / start-session.sh edit adds a new
`grep` pipeline; the script *appears* to exit cleanly but the
expected output line never prints. No error message.

**Wrong reflex:** add `echo ENTERING HERE` debug lines and watch
them disappear one by one.

**Root cause:** `grep` returns exit code 1 when it finds no
matches. Under `set -euo pipefail`, the pipeline's failure
propagates to the enclosing assignment and `set -e` exits the
script *before* the next line runs. No traceback, no error, just
silent termination.

**Fix:** wrap the grep in a `|| true` guard, or use the
brace-group form so the `|| true` attaches correctly inside the
pipeline:

```bash
SUBSTANTIVE=$(printf "%s\n" "$FILTERED" \
    | { grep -E '...' || true; } \
    | head -1)
```

Encountered: session 469 (vacuous-cycle guard in
`scripts/end-session.sh` — three deploys of the regex needed
because the first two silently exited at the assignment line
without printing the box message; only checking commit-shipped
versus expected behaviour caught it).

### H6. Backticks in template literals — esbuild + Workers double trap

**Symptom:** `dashboard/src/html/shell.js` or
`dashboard/src/styles/animations.js` edit lands; `node esbuild.config.mjs`
either fails with a parse error OR succeeds, and then `wrangler dev`
crashes at Worker startup with `ReferenceError: ... is not defined`.

**Wrong reflex:** trust the build output. esbuild's pass DOES catch
backticks in JS comments inside the template literal (because the
backtick closes the outer `HTML_BODY = \`...\`` template). But esbuild
DOES NOT catch backticks inside CSS comments embedded in the same
template literal — the early-closed template just renders the
following lines as bare JS identifiers, which are syntactically
legal. The breakage only surfaces when the Worker tries to start.

**Fix:** never use literal backticks inside `HTML_BODY` /
`HTML_HEAD` template strings — not in JS comments, not in CSS
comments, not in `el.title` strings. Substitute with
` | ` separators in prose, or escape as `\``.

**Verification:** after any edit touching template-literal
content, run `node esbuild.config.mjs && (cd dashboard && wrangler dev --port 0)`
and watch for ReferenceError in the Worker startup output.

Encountered: session 468 (twice in 30 minutes — once each in
`shell.js` and `animations.js`). Documented in heartbeat 212 and
in `memory/feedback_dashboard.md`.

---

## When to add a pattern here

A pattern earns a slot in this file when:

- It has been reached for **≥ 2 independent proofs** across sessions
- Removing it would force a ≥ 5-line regression in each call site
- Its statement is short enough that a reader can memorize the shape

Ad-hoc tricks that happen once stay in the journal or the commit message.
