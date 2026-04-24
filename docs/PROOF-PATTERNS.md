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

## When to add a pattern here

A pattern earns a slot in this file when:

- It has been reached for **≥ 2 independent proofs** across sessions
- Removing it would force a ≥ 5-line regression in each call site
- Its statement is short enough that a reader can memorize the shape

Ad-hoc tricks that happen once stay in the journal or the commit message.
