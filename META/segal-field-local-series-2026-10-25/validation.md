# Local series for the actual Segal Stone orbit

Author: Codex GPT-6 proof worker `/root/triage_physics`. Assigned session **1015**. Task `segal-field-local-series-2026-10-25`, dependent on `segal-field-unitary-group-2026-10-25` at exact reviewed base **ef4300ea184f8764cfcb8a184375e21b57d600fb**.

Only the new `PhysProof/Physics/QFT/FreeField/SegalFieldLocalSeries.lean` leaf and this META directory are claimed and changed. The source has **203 lines**, SHA256 **838a77319914800458918bb2388ffcedb6ee0fe66aa55ca0f08181ee71e2902f**. The fresh app-managed worktree is `/home/mischa/.codex/worktrees/segal-field-local-series/PhysProof`, branch `codex/segal-field-local-series-2026-10-25`. App operation `e634779a-4a3f-4d53-9b96-0bf5a6670b74` completed at revision 76; the base and atomic exact-path claim were verified before source writes. No fallback was needed.

## Earned endpoint

For every original finite-particle vector `Ψ` and every `t` satisfying `|t| < segalAnalyticRadius f / 2`, `segalUnitaryGroup_hasSum` proves

```lean
HasSum (fun n : ℕ =>
  ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
    iteratedSegalField f Ψ n)
  (((segalUnitaryGroup f).U t).toClm Ψ)
```

This identifies the series with the actual Borel/Stone group constructed in the predecessor. Neither existence of a matching group nor its equality with the series is assumed.

`segalClosureAnalyticOrbit` transports the actual previously constructed analytic orbit to the canonical closure, preserving its sequence and explicit positive radius. The proved closed-graph and analytic-series APIs place the local exponential series in that closure's domain and give its real-time equation with the positive `I` factor. The actual Stone orbit stays in the same generator domain and solves the same equation. Their difference therefore lies in that domain. Symmetry makes the derivative of its squared norm zero on the **open half-radius interval**. The interval mean-value theorem and their common initial value give equality there, and the earned convergence theorem supplies the displayed `HasSum`.

The proof uses membership of the limiting series in the **closure domain**, without claiming membership in the original finite-particle core. It retains the actual Fourier/Stone sign and never assumes finite-particle preservation by exponentials.

## Nonvacuity and edge controls

Zero smearing has a series summing to the original vector throughout the explicit interval; the inline vacuum control specializes its bound to `|t| < 1/8`. The generic construction includes zero initial vectors and zero-cutoff data through the predecessor's actual analytic orbit, without an additional nonzero hypothesis.

For every nonzero smearing vector, the nonzero actual vacuum derivative forces some **nonzero** time inside the half-radius interval to move the vacuum. `segalUnitaryGroup_vacuum_series_control` combines that fact with the earned `HasSum` and proves the actual summed series differs from the vacuum. Explicit complex-space controls instantiate `f = 1` and `f = I`, each with `|t| < 1/16`. These controls exclude both a globally zero series and a constant-vacuum series.

## Validation and attempts

```sh
env PHYSPROOF_AGENT='Codex GPT-6 proof worker' \
  PHYSPROOF_INVESTIGATION_ID=segal-field-local-series-2026-10-25 \
  PHYSPROOF_SESSION_ID=1015 PHYSPROOF_COORDINATION_ROLE=worker \
  LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.SegalFieldLocalSeries
```

Final attempt 3 exited **0**, **8,311 jobs**, leaf **6.0 s**, wrapper **8.927 s**. All **nine standard-only guards** passed. The four printed dependency closures (actual local ODE, main `HasSum`, zero-smearing convergence and nonzero vacuum-series control) contain exactly `propext`, `Classical.choice`, and `Quot.sound`. The final leaf has no warnings, admissions, added axioms or elaboration-option changes. Four honesty detectors report zero owned findings; unrelated low-confidence unused-hypothesis findings elsewhere are retained in the raw results.

`validation.json`, SHA256 **8c0032c761cfd7eec1597575266c4988d988ead1a539035d3fa99c3d94078344**, binds the exact source, imported inputs, successful output artifact and raw log. `attempts.json` retains all three source-bound attempts. Attempt 1 failed on chain-rule inference, an inner-product scalar annotation, a neighborhood rewrite and numeric controls. Attempt 2 isolated the remaining chain-rule inference issue and had two style warnings. Explicitly naming the vector function and derivative value fixed that inference; attempt 3 passed the full source without warnings. Failed diagnostics remain tracked; raw logs/source snapshots remain under `/home/mischa/.codex/segal-field-local-series-attempts/` with hashes recorded here.

The private writable `.lake` is a reflink of the fixed validated unitary-group predecessor cache. Existing dependencies replayed; only this leaf compiled. This is a targeted incremental wrapper check, not full-project integration, independent kernel replay or publication. Normal submission and integration remain separate.

## Limits and reflection

No existing axiom is retired. All predecessor sources, protected ScalarField and HaagKastler, canonical reports and root imports remain unchanged. The theorem is local in the stated time interval. Strong commutation, Weyl relations, a local net and generic reconstruction remain unproved by this leaf; the paused generic Schwartz OS specifications remain untouched.

The earlier audit suggested using the analytic orbit only to certify essential self-adjointness. The present result gives that same earned orbit a second role: it identifies the bounded Stone evolution locally. The proof needed a domain comparison and a local uniqueness argument, rather than any global continuity assumption on the unbounded field. In plain language, both evolutions follow the same rule from the same starting point, and the squared distance between them cannot change. Fidelity confidence: 95/100; this explanation suppresses the essential domain and local-convergence restrictions, which the formal statements retain.
