# Mathematical glossary source review

All 178 assigned entries have complete source-review receipts. The assignment was the previously pending entries in `sec-math`, `sec-phys-found` and `sec-extended` at glossary baseline `4aa3d046db74ae1f0c6d377a11b331bb6dac66e4`. The inspected project revision is `1b243a5077a9464ed7bb6b209b4407e67916832b`; Mathlib evidence is pinned separately to `0c154d67103f74be3a0f2c509f72ccbf5be9f2a7`.

The [aggregate manifest](review-manifest.json) gives exact receipt hashes, source hashes, counts and validation scope. Each `entries/<id>.json` contains the complete proposed canonical entry, inspected source locations, findings and disposition. Apply those entries by stable ID at integration. This worker has not edited the canonical glossary, Lean sources or generated assets.

Each review compares the original definition, prerequisites, surrounding prose and analogy with the actual cited declarations or primary documentation. Corrected definitions have a visible scope paragraph and a bounded intuition. The batch owner performed 139 primary reviews; the coordinator performed 17 and the physics reviewer 22. The owner inspected every delegated proposal and its source identities, with independent reads of high-risk declarations. The supplement files and individual findings preserve that attribution.

“Source reviewed” records a supported definition and supported description of its limits. It does not mean the local model necessarily implements the standard mathematical object, the theorem applies to nature, or an empirical input has independently verified provenance. This batch performed source inspection, not a new Lean build or kernel replay. In particular:

- The reflection-positivity entry states the existing OSTheory collapse separately from the standard OS axioms and the genuine standalone Hilbert-space construction.
- The cluster-expansion entry distinguishes finite activity estimates and the local self-compatibility condition from the standard hard-core Kotecký–Preiss convergence theorem.
- Causal-set entries distinguish the implemented subset-counting polynomial and nonnormalized growth interfaces from the standard Benincasa–Dowker and classical sequential-growth definitions.
- The Moreva/Page–Wootters entries correct the observer-role interpretation and retain the unresolved provenance of two encoded numerical inputs. Calibration choices in the Immirzi and Szilard models remain visibly conditional or theoretical.
- Operator entries distinguish domains, closure, self-adjointness, point spectrum, full spectrum and bounded resolvents. Nelson's legacy `_axiom` name is identified as a theorem at the inspected revision without claiming a new compiler replay.

The [source findings](source-findings.json) are a separate read-only handoff. Their 19 records include false comments, mismatched mathematical interfaces and already documented API boundaries; they are not all new defects, and none has been repaired in Lean by this batch. Each has an exact path, line, source hash, explanation and proposed disposition.

Validation checks the complete assignment, stable matching vocabulary, metadata and source hashes, then overlays all 178 proposals on the frozen 624-entry catalog and runs the glossary structural guard. It reports zero structural errors and zero source-hash mismatches. Run:

```sh
python3 META/glossary-source-verification-2026-10-11/batches/math/build_manifest.py
```

The early `batch*.py` files preserve authored work checkpoints. The committed per-entry receipts are authoritative: do not blindly replay older batch scripts over subsequent hand corrections. `progress.json` records 178 reviewed, zero remaining and zero unresolved definition reviews. Unresolved physical provenance remains in the affected definitions and is not erased by that completion count.

Branch: `codex/glossary-review-math`. Claim: `glossary-source-math-2026-10-11`. The coordination submission binds the final committed and pushed tip to this manifest. Publication and integration belong to the coordinator.
