# Quantitative separation from the two-layer output

Author: Codex two layer stability worker
Task: `codex-grid-two-layer-stability-2026-11-03`
Branch: `codex/grid-two-layer-stability-2026-11-03`
Source commit: `e35b720f79c589937164dc24feadc85440bbebb9`.
Reviewed fixed dependency/base: `0b9dd8a50a9cec5d0478363467b40442f9bb9408` (`codex-grid-two-layer-gap-2026-11-03`).

The new generic helper gives an explicit distance floor from a normalized target with a normalized orthogonal equal-energy partner. The target leaf instantiates it with the actual `twoLayerOutput` and the partner constructed in the reviewed predecessor. For any normalized **exact** eigenvector Ψ of an actual onsite/nearest-neighbor Hamiltonian satisfying `FullSystemGap` with positive Δ, it proves

`Δ / (80 * J + Δ) ≤ ‖Ψ - twoLayerOutput‖`.

The undivided estimate `Δ ≤ (2 * opNorm H + Δ) * ‖Ψ - twoLayerOutput‖` also covers Δ=0. A global-operator-norm quotient is supplied for positive Δ. The bound concerns ordinary vector norm at fixed four-by-four size. No residual tolerance, trace-distance/Fannes estimate, optimal constant, dimension-uniform local-term rate, or general gapped area law is claimed.

## Construction and assumptions

`GridOrthogonalGapStability` reuses `abs_expectation_sub_le_opNorm_mul_distance`; it does not duplicate the analytic expectation-variation proof. Orthogonality gives overlap ≤ distance, and the all-vector gap inequality tested on the partner gives `Δ * (1 - d²) ≤ 2 * opNorm H * d`. Separate d≤1 and d≥1 cases yield the linear estimate for Δ≥0. Positive gap and nonnegative operator norm justify division. The helper's equal-real-energy and orthogonality hypotheses must be established by its caller; they are not assertions about arbitrary target states.

`GridTwoLayerGapStability` discharges those hypotheses using the actual normalized output, actual normalized orthogonal phase partner and locality-derived complex energy equality. The open four-by-four grid has sixteen vertices and twenty-four forward edges. `opNorm_sum_le` and termwise `IsGridHamiltonian` bounds therefore give `opNorm H ≤ 40 * J`. Nonnegativity of J follows from the onsite norm bound at (0,0); the theorem adds no separate sign hypothesis. Thus `80 * J + Δ` is strictly positive when Δ>0.

There are six guarded public theorems: two generic separation theorems, the four-by-four global norm bound, and three actual-target separation bounds. There are no new public definitions. Both files preserve their first-draft public statements. The only proof change after attempt1 is the direct private overlap simplification from Cauchy–Schwarz.

## Controls

- A genuine adjacent-Bell local ground model instantiates the generic helper against the existing opposite-corner target and its partner.
- The actual four-by-four product Hamiltonian has local term bound one, normalized exact product ground vector and full-system unit gap, giving an inhabited `1/81` distance-floor instance.
- Local term bound two and unit gap simplify the target denominator to `1/161`.
- The actual zero local Hamiltonian, Δ=0 and Ψ equal to the target give distance zero in the undivided theorem, preserving the strict-positive-gap boundary of the divided bound.

## Final validation

Physics source SHA-256: `503b4f33f95c5847457d2a86978cb27e9d8af8e1d99a516bf3f9d6dabca26865`.
Target source SHA-256: `d504f9d11ce0ddd651d06cd5ac493c136fa9512172347a0a9f1212d6c67f90fb`.
Final plain-log SHA-256: `bffa2a9f13283856c0f80587f37cf332cfa21f5addb15f48981bd67121ec4b8c`.

Final attempt2 exited **0**, completing **18,358 jobs**. The physics leaf compiled in **4.8 seconds** and the target in **2.9 seconds**, with **six pure-kernel guards**, **three explicit standard-trio axiom reports** and **zero own warnings/errors**. Each own compiler invocation names this private worktree. The source has no heartbeat or recursion-depth override; `lakefile.toml` retains `maxHeartbeats = 500000`.

The exact command, hashes, source snapshots and actual exits are recorded in `validation.json` and the attempt receipts. Attempt1 exited1 on a private overlap-helper simplification and did not validate the package. Attempt2 fixed that proof presentation; all statements and the entire target file are unchanged. Both exact source pairs and logs are retained. Earlier raw log and wrapper output are losslessly gzip-compressed with decompression verified; `log-hashes.json` records raw/stored hashes. The final raw log remains plain and unchanged, including twelve trailing-whitespace lines in dependency output.

## Review and provenance

Parent `/root`, peer `/root/half_cut` and peer `/root/loop_review` each returned final PASS at both exact source hashes and the final raw-log hash above, with no actionable findings. They read both complete final sources and the initial-to-final delta, checked the reused estimate and operator definitions, and observed the exact author build receipts. Their evidence is independent source review plus observed author targeted incremental compilation, not independent compiler replay.

The worktree uses the exact reviewed, signed, pushed predecessor shown above. Its private `.lake` was reflink-seeded from that completed gap worker under the shared seed lock; setup verified no symlink, a separate representative artifact inode and exit0. `setup.json` retains this provenance. Dependency log replay carries historical worktree paths and existing warnings; those are seeded-cache history rather than new compiler invocations. This is targeted incremental author compilation plus source review, not independent clean replay, full integration, external-kernel verification or publication.

Only the two claimed Lean leaves and this META directory are owned. No completed-source, root import, canonical lifecycle, original `GridAreaLaw.lean` or `UniformAreaLaw` change is included. `imports-and-reading.json` records routed manuals with unchanged exact hashes and duplicate/API searches. The physics helper imports Physics; the target imports the helper and the reviewed target. The coordinator handles registry submission, integration and any publication.

Normal Git hooks and signing remain enabled. The source commit passed gitleaks and bound-widening checks; the sorry-db guard emitted its expected catalogue-drift WARN without modifying the catalogue. No bypass or global scan was performed. Authored source, report, JSON and snapshots pass whitespace checking; twelve trailing-whitespace lines in the exact final raw log are preserved unchanged as evidence.
