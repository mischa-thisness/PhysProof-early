# Analysis frontier compatibility port

Author: Codex kernel verification worker, 2026-10-23.
Task and branch: `lean436-analysis-frontier-2026-10-23` and
`codex/lean436-analysis-frontier-2026-10-23`.
Reviewed predecessor: `ab94a03db66ee2fb7fb51638690cfefea3c5ee90`.
The coordinator explicitly assigned these three files as a follow-up to the
Lean 4.36 migration, and the exact paths were claimed before edits.

`DivisorProducts`, `AnalyticVector`, and `UnboundedMultiplicationSelfAdjoint`
compile under Lean 4.36.0-rc1. The final targeted wrapper build passes 7,427 jobs.
Existing imports and declaration headers, options, guards, and admission/trust
tokens are preserved. The source comparison covers 245 declaration headers;
all three files contain no sorry/admit/axiom/unsafe/partial/native_decide code
tokens before or after the change. No assertion or heartbeat limit was removed
or relaxed, and no backward compatibility option was added.

- DivisorProducts adopts `Differentiable.fun_finsetProd`, uses the direct
  continuity-of-division-by-a-constant lemma, and exposes definitional
  equalities with `convert ... <;> rfl` where the elaborator no longer unfolds
  function-valued definitions implicitly. The locally uniform convergence proof
  uses its definitionally equal existing product hypothesis directly.
- AnalyticVector adopts `Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd`.
  The generic equivalence on natural numbers still maps `⟨n, p⟩` to `↑p`, so
  the finite antidiagonal regrouping and summability arguments are unchanged.
  Function composition is normalized explicitly in the norm limit, and the
  current `Dense.mono` interface receives an explicit source/target set and its
  inclusion proof before the density proof. The orbit extension construction is
  unchanged. A separate read-only reviewer checked the equivalence's map and
  its natural-number instance against the pinned Mathlib source.
- UnboundedMultiplicationSelfAdjoint supplies the existing strong-measurability
  hypotheses to updated eLpNorm rewriting and congruence lemmas. Current Mathlib
  defines `MemLp f p μ` as `eLpNorm f p μ < ∞`; measurability is incorporated into
  eLpNorm, so the final constructor pair is replaced by the same finite-norm
  bound. Existing measurability proofs remain used in that bound. Two zero_le
  calls no longer supply an obsolete explicit argument.

Validation used a private reflink copy of the coordinator's frozen downstream
preview, including its dependency sources and caches. `preview-inputs.json`
records 906 copied project source/pin hashes before applying these three owned
source overlays. Each incoming owned source matches the exact predecessor, and
its final build copy matches the committed source hash. The tested pins are
preserved alongside the logs; canonical pin edits remain with the integrator.
No other seat's files were written, and no foreign build was interrupted.

`build01.log` records remaining elaboration diagnostics after the initial edits.
A retry (`build02`) launched from the wrong parent working directory selected
the old toolchain before Lake changed directory. That run was stopped, its
private cache was preserved outside the preview, and the preview caches were
copied afresh. It is explicitly excluded from validation. `build03.log` used
both the actual preview working directory and explicit `ELAN_TOOLCHAIN`; it
left only the Dense.mono argument-order correction. `build04.log` passes all
three targets with the corrected source. The same two-thread absolute
`scripts/lake-build.sh` wrapper was used, with `LAKE_NO_EMIT=1` and explicit
worker/investigation identity. Existing module-system and style warnings remain.

This is a targeted local compatibility build on a recorded preview. It is not
a clean rebuild of the complete dependency closure, a whole-project build,
strict multi-kernel certificate, integration, or publication. The integrator
must compose the exact worker commit with the migration pins and remaining
ports and run the final whole-project and selected certification gates.
