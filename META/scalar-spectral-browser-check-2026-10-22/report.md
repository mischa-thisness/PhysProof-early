# Browser checker handoff

Prepared a configurable actual-data checker for the planned Scalar spectral
release. The expected global axiom count is 107; this is an expectation to test,
not an observed public count from this worker task.

Owned scope: `META/scalar-spectral-browser-check-2026-10-22` only. Base:
`17f197c73417a9710c358e8d4728b5e81f939bfa`, fetched before the fresh managed
worktree was created. Branch: `codex/scalar-spectral-browser-check-2026-10-22`.
This unassigned worker did not allocate or borrow a session number. Builds and
global lifecycle commands were not run. No canonical, frontend, Lean, Validation,
dashboard configuration or producer files changed.

The script retains the previous release checker's real Worker/API/browser path,
with configuration supplied by arguments or environment. It adds exact Git-tree
binding for every selected receipt input, the authoritative read-only surface
receipt validation, and full-constructor closure verification against the retained
Lean log and actual Atlas detail data. It checks both primary and stratified axiom
ledgers when available and records failed resource URLs for diagnosis.

Required declarations:

| Declaration | Source kind | Project axiom closure |
|---|---|---|
| `freeScalarField_jointSpectralMeasure_axiom` | `def` | empty |
| `freeScalarField_spectralCondition_axiom` | `theorem` | empty |
| `freeScalarField` | `def` | locality alone |

The full constructor's retained `#print axioms` output must additionally contain
exactly the three logical axioms. Optional additional targets are explicit; no
absent mass-gap theorem is silently skipped. README gives the invocation and
explains how the publication revision may differ from the checked source revision.

Validation performed here: JavaScript syntax, deterministic structural positive
and negative controls, and whitespace checks. The first structural failure found
an end-of-line locator boundary bug and is retained in `structural-check01.log`.
The repaired run and subsequent namespace-preservation hardening are recorded in
`structural-check02.json` and `structural-check03.json`. The final controls reject
extra closure axioms, `sorryAx`, unrelated namespaces, wrong declaration kinds,
duplicate targets, escaping paths and missing options.

**No actual browser execution, network readback, Lean build, deployment, main
integration, or public pass is asserted.** Those remain the named integrator's
release steps. The script can expose a release mismatch and fail; its successful
local syntax/structural checks cannot certify the pending release.
