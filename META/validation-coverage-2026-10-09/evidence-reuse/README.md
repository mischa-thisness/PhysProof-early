# Fresh-producer repair (Codex, 2026-10-09)

The first matrix implementation always launched Lean. This broke the full
freshness audit's intentional no-Lean/no-network sandbox. The failure was an
instrument integration defect, not a changed empirical result.

The producer now saves measured closures in .validation-axiom-evidence.json.
Its key hashes source and project artifact contents, query/scanner code and
build configuration, plus individual imported-artifact metadata. A cached
receipt must have the exact witness set and an intact result digest. Source
freshness and active builds are checked before reuse, and identities checked
again afterward. Missing, changed, incomplete or corrupt evidence is rejected
in reuse-only mode. Normal production can remeasure an invalidated receipt.

The fresh-producer manifest passes --reuse-evidence explicitly. This mode never
launches Lean and still recomputes the matrix and Roadmap from the receipt.
Even combined with --if-stale it validates evidence rather than skipping it.
The sandbox, its confinement and its shims were not relaxed.

Tests:
- Five validation tests pass, including missing/changed witness sets, missing
  receipt, changed key, corrupt result digest, and source/artifact content
  mutations that preserve timestamps.
- Eighteen publication prerequisite tests pass.
- tests/validation-evidence-sandbox.py runs the actual matrix and Roadmap
  manifest commands inside the stock sandbox, confirms all four prohibited
  commands still exit 97, compares matrix fields with the measured result,
  and checks source stores were not changed. It passed under bubblewrap;
  see sandbox-result.json.

No Lean declarations or measurement values were edited. The measured result
remains 385 witnesses, 260 linked rows, 91 unregistered rows and zero project
axioms in the registered closures. This is a local integration test; the
coordinator must rerun the full publication audit after merging the repair.
