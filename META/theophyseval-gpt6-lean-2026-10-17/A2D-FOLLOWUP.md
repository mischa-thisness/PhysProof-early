# A2d finite matrix saddle certificate

GPT-6-Astra added five theorems to the existing evaluation module at source
commit `229afc803f5072f52c9e5252529dab9e24865ca2`. All 38 previous theorem
statements and proof bodies are preserved. The new module has 43 named
theorems and 43 no-sorry/pure-kernel guard pairs (86 commands).

The checked model is the explicit matrix

\[
A=\begin{pmatrix}1&1/2&1\\0&1&0\\0&0&1\end{pmatrix},\qquad
p^*=(2/3,1/3,0),\quad q^*=(1/3,2/3,0).
\]

`a2dExpectedPayoff` is the double finite sum of `p i * A i j * q j`.
`a2dSimplex` requires each coordinate to be nonnegative and the total mass
to equal one. Both proposed strategies are proved to satisfy this predicate.
The universal results are:

* `a2d_maximizer_constant_payoff`: every simplex `q` gives payoff exactly
  `2/3` against `p*`.
* `a2d_minimizer_upper_bound`: every simplex `p` gives payoff at most `2/3`
  against `q*`.
* `a2d_saddle_certificate`: both concrete simplex witnesses, the exact
  saddle payoff, and both universal properties hold simultaneously.

The proof expands the actual finite matrix expectation. The row mixture
`p* A` has all three entries `2/3`; the column mixture `A q*` has entries
`(2/3,2/3,0)`. Normalization supplies the first equality, and normalization
plus nonnegativity of the third row weight supplies the second bound.
The guards reject admitted proof gaps and nonstandard axioms. The printed
saddle closure contains only `propext`, `Classical.choice` and `Quot.sound`.

This certifies only the frozen finite matrix/prior model. The interpretation
of the narrative, the prior selection, and their reduction to the matrix are
not formalized. It is local audit-assisted verification, not a fresh official
solver result. No official tests, hidden graders, solutions or task result
files were read for this work.

The targeted wrapper passed with 3,290 jobs; the full default wrapper passed
with 9,079 jobs and zero root-lint errors. The latter preserves 5,300 existing
warning diagnostics, including 59 uses-sorry warnings. Root and worker module
are checked separately because the worker does not own the root import.
The integrator must still run the combined build after adding that import.
The private incremental cache is not represented as a clean dependency build.
See `a2d-build-receipt.json` for source identity and retained log hashes.

Two unsuccessful proof iterations are retained: the third vector coordinate
needed explicit definitional reduction before arithmetic normalization. Their
guards rejected incomplete elaborations. No `sorry` was added to source.
The normal source-commit hooks passed with a catalogue-drift warning; they
did not change the integrator-owned `.sorry-db`.

New replay evidence uses `a2d-` filenames and leaves the earlier replay
receipt intact. At submission, fresh replay of the expanded module is
**deferred**, as recorded in `a2d-kernel-replay-receipt.json`. Other Lean
processes remained active throughout two five-minute readiness waits. No new
checker process started, and no checker failure is inferred. The earlier
successful replay covers its recorded 38-theorem source, not this expanded
43-theorem source. The new pre-replay inventory differs from the old inventory
only in this module's `.olean`; all inventoried imports and checker files are
unchanged. This is identity evidence, not a new replay verdict.
The same-kernel trust boundary is unchanged from
`KERNEL-REPLAY-METHOD.md`: a separate fresh replay is not an independently
implemented kernel, unsafe/partial constants are skipped, and imported axioms
remain axioms.

A metadata-only process-observation incident is retained separately in
`a2d-process-observation-incident.json`. It occurred after A2d had already
compiled successfully, did not inform this proof, and was not passed to
official solvers. No foreign prompt, script or result text is copied into
that receipt. Subsequent process checks read only identity and resource
metadata, not command arguments.
