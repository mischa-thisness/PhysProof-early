# Materials-technology review rebinding (2026-10-31)

The dashboard build runs `Papers/materials-technology/build.py`, which reads each reviewed Lean source with
`git show <revision>:<file>`. Three source reviews pointed at worker commits that no branch reaches (18a794490e for
QuantumSpeedLimitTest and CHSHPrediction, c546e311e for LandauerLadderTest), so a public clone of the mirror could not
build the dashboard. The RC2 publish thread's clean-clone verification found it.

Commit 5237f6af1 (Session 1010 Wave 32, on main) carries the same three blobs. Appended `source_review_updates`, marked `kind: rebind`,
rebind the three files to it, and the page renders them as rebindings, not re-reviews. The original 2026-10-23 review records stay as written, the appended records keep that review date
and say no new review was made, and the regenerated page, text edition and claim audit change only in those three lines.

Evidence (`receipt.json`): in a `--no-local --single-branch` clone that lacks both orphan commits, the fixed build exits 0
and leaves every tracked file unchanged; the pre-fix build.py from 8662eb646 exits 1 on
`git show 18a794490e:PhysProof/Validation/QuantumInfo/CHSHPrediction.lean`.
