# The exterior operation cancels

Author: Codex. Investigation: `grid-local-action`.

`GridLocalAction.lean` derives the action of arbitrary local matrices on the
actual grid coefficient matrix. A region operation sends C to a C; an exterior
operation sends C to C b-transpose. The reduced matrix therefore transforms by
conjugation on the region, and stays unchanged under an exterior unitary.
The same invariance preserves vector norm and the exact defined entropy,
without requiring the input vector to be normalized.

All nine pure-kernel guards and the target build pass. The cached full build
and a fresh one-module replay also pass. The
[receipt](../META/grid-local-action-2026-10-09/validation.json) binds source
`04ea0f0cf1a96a8e8fc615b9213d835e3b9da588`, source and split-artifact hashes,
and retained diagnostics. Main integration is pending at this checkpoint.

An inline normalized two-by-two qubit example proves that the zero exterior
map changes the reduced matrix. Equality would force its trace to be both one
and zero. This is a semantic negative control for dropping unitarity.

The main proof difficulty was a dependent equality inside the eigenvalue
definition. An initial congruence tactic expanded the computational spectrum
and exhausted the heartbeat bound. Abstracting both Hermitian matrices first
let substitution and proof irrelevance transport the equality directly.
The retained failed build records that diagnosis.

The module does not prove entropy invariance for unitaries on the region,
bound the effect of a gate crossing the cut, or construct a general gapped
interacting ground state. The uniform area-law target remains open.
