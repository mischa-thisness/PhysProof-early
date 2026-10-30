# Wilson reflection-positivity Lean 4.36 compatibility port

This worker owns only `PhysProof/Physics/QFT/Constructive/WilsonReflectionPositivity.lean` and this evidence directory, with a private preview under `.lake/reflection-positivity-preview`. No canonical checkout, other worker source, lifecycle records or publication state was edited.

The isolated branch began at signed `30ba6ed8f50598343a10a1b7c88a8acfd779cbee` and fast-forwarded to the prerequisite owner's signed `ad49c0e6797f827e5cde13965a2617496838b796` before source edits. The latter contains the passing WilsonTorusReflection port. The registry dependency is `lean436-torus-reflection-2026-10-23`.

The port updates a renamed continuity lemma and makes existing function/measure representations explicit inside proofs. It preserves scalar reflection positivity for every real coupling, bounded measurable closed-half observables, the actual side-four Wilson law, all mathematical signatures, computational data, guards and options. The measurable-equivalence definition changes only its proof-valued measurability fields.

`seed-receipt.json` and `closure-package-audit.json` identify the copied private caches, source prerequisite and exact dependency revisions. The 32-project-module source closure matches signed ad49 outside the owned file; all ten package checkouts match their manifest pins and have clean tracked status. The source copies are private and do not redirect writes to the prerequisite owner's caches.

`build.py buildNN` invokes the absolute owned `scripts/lake-build.sh` from the private preview with `LEAN_NUM_THREADS=2`, `LAKE_NO_EMIT=1`, and `LAKE_QUIET=1`. Each receipt records every project Lean source, three Lake configuration files and the wrapper hash before and after. Earlier failed attempts are retained as diagnostics. The final receipt identifies the passing attempt and exact source bytes.

A passing cached module build is not an independent clean build, whole-project success, multi-kernel replay, canonical integration, deployment or public readback. Those remain separate coordinator obligations. The source-preservation audit records the exact limited edits and distinguishes proof-valued definition fields from computational data.
