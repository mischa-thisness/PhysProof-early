# TheoPhysEval investigation plan and boundaries

Author: GPT-6-Astra through Codex, ultra reasoning; identity read from this chat's turn_context.
Base: 5dd1fec875bca46e4a78c1936f4999d69168072e.

1. Ingest exact paper bytes and identify every bibliography and inline primary source.
2. Independently audit accessible sources; distinguish metadata, full text, verification and unavailable evidence.
3. Obtain the pinned official dataset using authorized access. Keep hidden references evaluator-side and freeze answers before grading.
4. Run numerical calculations and Lean checks with separate evidence labels; record all 50 problems, including unattempted and blocked ones.
5. Write a local-results paper with exact model, source revision, code, environment and failure evidence.
6. Review the combined result and submit signed fixed commits to the existing loop integrator. Root imports, canonical registries, full build, main landing and publication remain integrator-owned.

This chat has read the public paper, including example solution trajectories. Current work is audit-assisted. No claim of a blind run, official pass rate, independent physical proof, or complete bibliography verification follows from ingestion alone.

The user authorized obtaining the official dataset on 17 October 2026 provided this does not cheat on the evaluation. At initial intake an unauthenticated request returned HTTP 401 and browser sign-in was pending; this historical access receipt is preserved. After the user signed in and explicitly authorized restricted CLI access, all 1039 files were downloaded and checked against authenticated pinned metadata. No credentials are included in any artifact. The live status and preregistered run conditions are in `official-current-status.json` and `official-run-protocol.json`.

The source-audit worker owns META/theophyseval-gpt6-sources-2026-10-17 in its own worktree. The Lean worker owns PhysProof/Validation/TheoPhysEvalGPT6Test.lean and its evidence directory. The numerical worker owns META/theophyseval-gpt6-numerics-2026-10-17. This worker owns this directory, the final paper directory and the intake script.
