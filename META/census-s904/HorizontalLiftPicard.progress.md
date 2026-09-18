# HorizontalLiftPicard census unit — progress (s904)

DONE:
- AbelianTrivConnectionData: WITNESSED. Inserted after `end AbelianTrivConnectionData` (line 365):
  * `trivialAbelianTrivConnectionData (B E) [...] : AbelianTrivConnectionData B E` — zero witness at every parameter (degenerate, says so).
  * `abelianTrivConnectionData_nonempty (B E) [...] : Nonempty (AbelianTrivConnectionData B E)` + assert_no_sorry + assert_pure_kernel.
  * `linearDriftAbelianTrivConnectionData : AbelianTrivConnectionData ℝ ℝ` — LIFTED from the anonymous literal at inline tests (lines ~1536/1594); non-degenerate.
  * `linearDrift_drift : ….drift = fun t => t := rfl` + assert_no_sorry + assert_pure_kernel.
- Build: `bash scripts/lake-build.sh PhysProof.Geometry.FiberBundle.HorizontalLiftPicard` → "Build completed successfully (2668 jobs)", no error lines.
- Census re-run: AbelianTrivConnectionData row GONE.
- Axioms of witnesses (probe via lake env lean): [propext, Classical.choice, Quot.sound] for all four decls.
- Diff written: META/census-s904/HorizontalLiftPicard.diff (vs base 3daefe2c5, uncommitted).

NEXT: nothing — unit complete. (Out-of-scope observation: sibling `TrivConnectionData` line 164 is in the
census's "anonymous-witness-only" list, 6 sites; not touched.)
