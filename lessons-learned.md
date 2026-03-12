# Lessons Learned

Append generalizable insights here after each session.
Claude Code reads this at the start of every session via the session briefing.

## Lean4 / Mathlib Patterns

<!-- Example:
- Mathlib's `InnerProductSpace` on `H × H` needs explicit import of 
  `Mathlib.Analysis.InnerProductSpace.ProdL2`
- Use `show` tactic to force expected types when coercions fail
-->

## Proof Strategies That Work

<!-- Example:
- "Reduce to bounded" pattern: For unbounded operator theorems, use the bounded 
  transform to reduce to Mathlib's existing bounded operator theorems, then lift back.
- "Orthogonal complement" pattern: To show something is closed in Hilbert space, 
  express it as an orthogonal complement (always closed).
-->

## Proof Strategies That DON'T Work

<!-- Example:
- Trying to use `simp` on expressions involving `UnboundedOperator.toFun` — 
  the simplifier doesn't know how to unfold through the domain coercion.
-->

## Mathlib Gaps Discovered

<!-- Example:
- No `ContinuousLinearMap.isUnitary` — need to define our own
- Hilbert space tensor products (`Mathlib.Analysis.InnerProductSpace.Tensor`) is a stub
-->

## Physics Formalization Gotchas

<!-- Example:
- Inner product convention: Mathlib is linear in first argument, physics convention 
  is linear in second. We use Mathlib's convention in code, physics in comments.
- Every operator composition requires explicit domain management — the domain of AB 
  is NOT just the intersection of domains.
-->
