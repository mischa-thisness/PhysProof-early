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

---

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

## When to add a pattern here

A pattern earns a slot in this file when:

- It has been reached for **≥ 2 independent proofs** across sessions
- Removing it would force a ≥ 5-line regression in each call site
- Its statement is short enough that a reader can memorize the shape

Ad-hoc tricks that happen once stay in the journal or the commit message.
