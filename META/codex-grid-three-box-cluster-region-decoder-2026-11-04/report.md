# Fixed cluster code: exact region recovery

Codex authored one target leaf on explicitly reviewed decoder predecessor `bbee0b057fc0bbc5f0deca21356676758751678b`. The existing FGH decoder is reused unchanged. This package depends on that submitted predecessor, and does not depend on the concurrent mixed/reference recovery extension.

The constructed CPTP channel recovers every normalized pure logical ket exactly when the retained region contains F=(1,2), G=(1,1), and H=(0,1) or K=(0,0). A single channel is chosen per eligible region before the logical input. The existence theorem has `∃ D, ∀ ψ` quantifier order.

A real partial trace restricts the actual region marginal to a contained triple. H/K swapping preserves all four computational branches and therefore arbitrary complex encoded superpositions. Actual local/exterior configuration bijections transport the coefficient matrix, and its Gram earns the FGK-to-FGH reduced-state identity. The channel then reuses the reviewed FGH decoder. Necessity applies the original pair's exact marginal classification to encoded logical plus/minus; the same input density cannot yield their distinct output matrices.

The four inline controls cover both minimal triples with a nonreal phase input, a proper four-site superset including a spectator, singleton F's perfect classical coherent-label readout despite impossible universal quantum recovery, and empty/full endpoint regions. The code makes no mixed/reference-input, generic-code, implementation-depth or area-law assertion. Finite branch/coordinate checks avoid global 512-configuration enumeration.

Final source: `10b3b72510af4eecc464580a64ed57635b89f7f0f52ec01c820ebbb693c80843`, 279 lines, one definition and two theorems. Each named export has an exact full-line check, transitive kernel guard and explicit standard-trio axiom report.

Attempt 1 failed as a whole and remains preserved. The three private helper errors were corrected without changing public headers or any control block; public recovery proof changes only replace deprecated conditional simp aliases. Attempt 2 passed with actual exit 0: 18,426 jobs, own leaf 2.9 seconds, all three guards/checks/axiom reports and all four controls, no own warnings or errors. Dependency header warnings remain in the full raw log. Final raw log SHA256: `f5edea4a3315de729dc45f049bcd1236a0c545cc0026dc1813981dcaf8c67543`.

Validation command was `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterRegionDecoder` in this worker directory, with explicit Codex task/worker identity, `LAKE_NO_EMIT=1`, and no session assignment. Actual invocation fields are retained in each receipt. Default budgets were used throughout. The private non-symlink reflink cache was copied under the stopped predecessor cache's shared lock; representative olean inodes differ. All twelve previously fully read routed manuals and twenty-five dependency/tool pins were revalidated. Transcript-level independent reading verification is unavailable; hash revalidation is not presented as a fresh full reread.

This is author targeted local incremental compilation plus independent source/evidence review, not an independent clean replay or external-kernel certificate. Parent owns submission; Gemini owns canonical integration and publication. Existing root imports, source dependencies, target statements and structured history are unchanged.

The reviewed source was committed normally with signing as `58cc81cbf24fd8160e21f657bcb9baf166413bea`. Parent and half_cut final reviews are retained in `review-parent-final.json` and `review-half-final.json`. Normal source hooks passed; the catalogue guard warned about the new leaf without altering `.sorry-db`. Canonical catalogue updates belong to the integrator.
