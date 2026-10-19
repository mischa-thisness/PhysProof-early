# SU(n) simple-connectivity axiom retirement

The exact session-236 declaration `su_n_simply_connected_axiom` is now a theorem. Its n >= 2 binder and the original custom matrix subtype are preserved. The public `SpecialUnitaryGroup.simply_connected` has the original signature and now closes with only `propext`, `Classical.choice`, and `Quot.sound`.

The construction proves native SU(n+1) simply connected by induction from singleton SU(1). Both explicit sphere sections give product charts with SU(n+1) fibers; the algebraic quotient criterion identifies the entire stabilizer. Punctured sphere caps are contractible, and their overlap is path connected in real dimension 2(n+2). The two-chart van Kampen theorem proves the induction. An identity homeomorphism transfers the result to the original subtype without changing its topology or weakening its predicate.

## Validation

The final targeted wrapper build passed 8272 jobs. Recursive pure-kernel guards cover the original declaration, public wrapper, native induction, both full matrix charts, first-coordinate compatibility and generic section chart. Inline SU(2), SU(3), and nontrivial SU(2)-block chart controls instantiate the results. The three dependency components carry additional quarter-turn, nonidentity block, and real-times-S3 controls. Failed attempts are preserved alongside the final log. Exact source and log hashes and original/replacement signatures are in the JSON receipts. Four heuristic audits have no new unresolved finding; the textual unused-hypothesis flag for `hn` misses its use by `omega` in the zero-rank case.

A combined full build with latest Gemini session 977, Minlos, and ScalarField is being performed in the separate cohort validation worktree. This targeted receipt is not independent kernel replay, hosted CI, integration, or publication.

## Integration

Base: 738ac9695d006856147b3abe485aed8c36e7ecd3. Imported exact reviewed support commits: block 400d5a8cb739b2ef696a087d08844a438d89a9e1, topology 8c42c448d5ad9071f6b24c99ace6af5dae4115e3, sphere sections 40046b96981b06a6c9dc6546985121297889140f. Only the three listed parent Lean files and this META directory are authored by this task; dependency commits retain their owners and provenance. No Gemini-owned module was edited.

The integrator should refresh the historical SU(n) simple-connectivity debt annotation and canonical census/reports. New modules are imported through MatrixLieGroup, so the existing root import reaches all proof components. With the Minlos and two ScalarField retirements, and no additional declaration changes, current main's 131 actual axioms become 127. Public metrics, Atlas and source viewer must all be refreshed through full deployment and verified against the same landed revision. This worker has not published or taken the integrator role.
