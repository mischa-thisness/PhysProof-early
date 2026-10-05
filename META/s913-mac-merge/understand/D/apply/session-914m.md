> **Provenance (merged s913, 2026-10-04).** This is the *Mac seat* line's session 914 (ChatGPT Atlas / Codex on a MacBook, 2026-10-04), which pushed only to sourcehut. In the merged history the Mac line's sessions carry an `m` suffix (this file was `JOURNAL/session-914.md` on sourcehut/main at 3af4a3c40..bcf4c0c76); the Linux line has not yet numbered a session 914. The text below is unaltered. Read it with three dated corrections, none of which the author could have known (neither seat could see the other's commits): (1) **Parallel work, not priority.** `stones_theorem_bijection_nontrivial_axiom` was retired to a pure-kernel theorem at the same type on the Linux line five days earlier (b17079352, 2026-09-29, via `BorelPVM.stoneGroupB` / `generator_stoneGroupB` / `stonesEquivB`). This session re-proved it independently by a different construction (`BorelPVM.expOp`, `BorelPVM.unitaryGroup`, `unitaryGroup_generator`, `IsSelfAdjoint.eq_of_symmetric_extension`, `stones_theorem_forward_nativeBorel`). In the merged tree the theorem of that name carries the Linux line's proof; this session's construction is kept beside it under its own names (see the merge commit). "One mathematical axiom is replaced by a theorem" is therefore true of the Mac tree and is the SAME axiom the Linux line retired: the merged tree counts one retirement, not two. (2) **Counts** (8760 jobs, 449 modules, nine root guards, 7 open / 32 permanent) are the Mac tree's at 3af4a3c40. (3) **Heartbeats** "676" and "677" below are this line's labels; in the merged `heartbeats.md` they are 678 and 679. The release-gate and backup changes described here (`deploy-dashboard.sh`, `backup-offsite.sh`, `docs/DISASTER-RECOVERY.md`) were written and verified on macOS only; their Linux behaviour was not exercised by this session.

# Session 914 — 2026-10-04 (the spectral clock acquires its whole domain)

## Goal

Finish the Stone correspondence using the Borel spectral calculus: construct
the unitary evolution of an arbitrary self-adjoint operator, identify its
full generator, and combine session 913's uniqueness proof into the bijection.
The user also approved the two release defects discovered during that session:
a deployment browser gate that accepted zero executed tests and a backup
script tied to the old Linux checkout. The mathematical target retains its
original type; no all-sets spectral measure, new axiom, or weakened domain is
permitted to replace the missing proof.

**Outcome:** the Stone correspondence is proved and integrated. The full
repository build passed 8760 jobs with exit code 0, including nine new root
pure-kernel guards and two retirement/dependency guards. The original
bijection statement is preserved, with its axiom replaced by a theorem.
Independent source review found no mathematical defect. The regression
umbrella passes with installed Chrome. A private light-backup snapshot was
uploaded to Drive and downloaded with an identical SHA256. Publication is
checked separately against the final commit; its receipt belongs in the
session's validation directory.

## What we proved

`BorelPVM.norm_offDiagOpB_sub_unbOpB_sq` identifies the squared distance
between a bounded spectral integral and an unbounded one with the integral
of their squared symbol difference. Bounded truncations approach the
unbounded operator on its full square-integrability domain; dominated
convergence passes the exact bounded identity to that limit.
`offDiagOpB_tendsto_unbOpB_of_L2` takes square roots to turn scalar L2
convergence into strong convergence of the corresponding vectors. These
two reusable results occupy 67 added lines in `BorelGradeUnbounded.lean`.

`BorelPVM.expOp` integrates `exp(itλ)` with the bounded Borel calculus.
The multiplicative and adjoint laws prove the group and unitary laws;
the bound `|exp(itλ) - exp(isλ)|² ≤ 4` gives strong continuity against
each vector's finite scalar spectral measure. `BorelPVM.unitaryGroup`
packages these results without extending the measure to arbitrary sets.

`stoneQuotFun_L2` uses the integrable majorant `4λ²` for the difference
quotient. Its integrability is exactly the domain condition, not an
extra regularity premise. `unitaryGroup_quotient_tendsto` transfers this
scalar limit to vectors, giving one graph inclusion for the generator.
`UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension` supplies the
other: symmetry of the larger operator puts each of its vectors in the
smaller operator's adjoint domain, and self-adjointness identifies that
domain with the original domain. Density identifies the values too.

`BorelPVM.unitaryGroup_generator` therefore proves equality of complete
unbounded operators. `mem_unitaryGroup_generator_domain` states the finite
second-moment characterization explicitly. The Dirac mass at 1 produces
the identity generator; the Dirac masses at 1 and -1 give different groups.
These controls check nonzero content and the spectral sign. They are
finite-dimensional examples; the general theorem carries the unbounded
domain claim.

`stones_theorem_forward_nativeBorel` uses the existing Borel spectral
theorem to construct a group with generator exactly the given self-adjoint
operator. Generator injectivity from session 913 and the proved reverse
Stone theorem make the generator map bijective. Inverting that equivalence
proves `stones_theorem_bijection_nontrivial_axiom`, retaining its historical
name and exact declared type while changing its declaration from axiom to
theorem. The target build reports `stones_theorem_unconditional` with only
`propext`, `Classical.choice`, and `Quot.sound` in its axiom closure.

## What we advanced but didn't complete

The ordinary rclone client receives Google's shared-client quota error before
transfer. Portable source discovery and local transfer behavior are repaired;
that external client failure remains. A connector fallback saved a private
ZIP containing 9 project memory files, 3 selected plans, 48 project documents,
and a provenance manifest. A fresh download matched all 480,974 bytes by
SHA256. This verifies one light snapshot, not a daily schedule or an all-refs
Git bundle.

One selected plan disappeared from its source directory during the session.
Its last recorded contents were recovered separately from a transcript Write
and four edits. The reconstructed length matches the previously observed
25,066 bytes; no original hash had been captured. The original path remains
untouched while the user decides whether to restore it. This recovery is
explicitly identified in the private archive manifest.

## What worked / what didn't

The proof reused the existing bounded Borel laws and unbounded spectral
theorem, avoiding the legacy all-sets representation. The exact L2 distance
identity made the strong-limit bridge short enough to reuse for both
continuity and generator identification. Early repairs concerned expression
normalization and an inequality's orientation, not the statement.

The deployment gate's baseline failed 14 of 15 new cases. Its repaired
version requires the core shell, header, and content assertions, a complete
summary, and no fatal or hard failures. A missing cached default Chrome can
use installed stable Chrome; explicit browser choices remain authoritative.
The real production run passed 16 assertions with one intentional soft D3
warning. The wider test umbrella initially failed in a different browser
test, then passed with the installed Chrome path provided explicitly.

Backup tests use real Git and rclone against isolated local destinations.
Independent review found that a selected plan beneath a symlinked directory
could be silently skipped by rclone. The script now checks every selected
path component before transfer. Fourteen regressions cover that case,
trailing slashes, managed worktrees, missing inputs, scoped plan selection,
source preservation, and remote-only files.

## Proof patterns discovered

- Exact distance before convergence: turn a spectral integral's isometry
  into a vector-distance identity, then use scalar dominated convergence
  and continuity of square root to obtain the strong limit.
- Maximal self-adjointness: after constructing one full graph inclusion,
  use symmetry to enter the smaller operator's adjoint domain. This avoids
  confusing agreement on a dense core with equality of unbounded operators.
- Invert the generator map: prove injectivity independently, construct every
  self-adjoint generator by the Borel calculus, then use `Equiv.ofBijective`
  rather than postulating an inverse correspondence.
- Gate positive evidence: a successful release requires completed named
  assertions. Absence of a failure line is insufficient when no test ran.
- Verify the stored copy: upload metadata establishes placement and size,
  while downloading and hashing the archive checks its actual contents.
  A manifest preserves the distinction between original and recovered files.

## Difficulty calibration

- `BorelPVM.unitaryGroup_generator`: rated HARD, actually MEDIUM — the
  existing scalar bounds and spectral theorem carry
  the main analysis; the new work connects them at the genuine Borel grade.
- `stones_theorem_bijection_nontrivial_axiom`: rated MEDIUM after generator
  equality, actually EASY — the prior independent uniqueness result makes
  the final equivalence a short injectivity/surjectivity construction.

## Literature

M. H. Stone, *On One-Parameter Unitary Groups in Hilbert Space*, Annals of
Mathematics 33(3), 643–648 (1932),
[DOI: 10.2307/1968538](https://www.jstor.org/stable/1968538), is the original
correspondence. The freshly read
[IMPA spectral-theory notes, Theorem 1.1](https://w3.impa.br/~linares/teoria-espectral-2020/notes-2020/stone%20theorem.pdf)
give the spectral exponential, the dominated-convergence bounds, and the
maximal-self-adjointness argument used here. Our formalization follows
that classical proof. It makes the finite scalar measure, measurable
symbol, second-moment domain, and both graph inclusions explicit; it does
not claim a new mathematical Stone theorem.

## Formalization insights

Bounded evolution and an unbounded generator live at different domain grades.
Every vector can evolve continuously even when its derivative at zero does
not exist. The finite second moment identifies exactly the vectors for which
that derivative exists. Using an arbitrary dense subset would miss this
distinction and could conceal a proper extension.

The representation choice matters independently of the textbook notation.
Writing an integral against a spectral measure does not authorize values on
non-Borel sets. The new construction stays inside `BorelPVM` from exponential
to generator; it does not repair or assume the legacy all-sets calculus.

## In plain language

Think of a state as a mixture of clock hands turning at different speeds.
The spectral measure separates those components, and each component rotates
without losing length. The proof reconstructs the entire motion from that
recipe. For a mixture with sufficiently controlled high-speed components,
the instantaneous motion is defined; the finite second-moment condition
says exactly which mixtures qualify. The earlier uniqueness theorem then
rules out a second motion with the same complete rule.

Analogy confidence: 87/100

Breaks down where: the components form a projection-valued measure on a
possibly continuous spectrum, not necessarily a discrete collection of hands.

## How this connects to the mass gap

The Stone correspondence connects a self-adjoint Hamiltonian to reversible,
strongly continuous time evolution. Retiring its assumption strengthens this
part of the analysis foundation used by quantum-field constructions. It
neither constructs the four-dimensional Yang–Mills Hamiltonian nor proves
its mass gap. Real-time unitary evolution preserves norms; a positive gap
controls decay for the appropriate imaginary-time evolution on excited
states. Those are different statements.

## What should happen next

Inspect downstream axiom closures to distinguish assumptions removed
by this retirement from unrelated outstanding analytic or physics premises.
Any further proof target should be chosen from fresh source evidence.

### Previous predictions

- Session 913 proposed a general Borel spectral exponential and exact
  generator equality as the next construction. That route now compiles in
  the isolated target and reaches the same-signature bijection theorem.
- The previous release's browser and backup defects were reproducible.
  Their local fixes pass; real cloud verification required a separate Drive
  connector after rclone's quota failure.

### Predictions for next session

- Downstream Stone closure audit: MEDIUM, likely an inspection and metadata
  task rather than new mathematics. The risk is counting every historical
  consumer as newly pure when it carries independent assumptions.

## Open questions

Why did the selected plan disappear while the session was active? The recovery
establishes a saved version, not the cause of deletion. Will Google's shared
rclone client quota permit the routine backup path later? Neither the local
tests nor the connector snapshot answers that.

## Session audit

The fresh source audit covers all 449 modules, finds every one reachable from
the root, and reports zero critical, high, medium, weak, or low findings.
Its 36 unsevered axiom-trace records are informational. The baseline session
audit reported no hard integrity failure, with disclosed
warnings including axiom-trace timeouts, native-decision sites elsewhere in
the library, import hygiene, and replay status. No full environment replay
verdict is claimed here. The source review checked the preserved Stone type,
both graph inclusions, sign convention, independent uniqueness dependency,
nontrivial controls, and absence of new proof admissions or unsafe mechanisms.

Root read all four operating manuals, all 37 top-level documentation files,
and the full main briefing, repairing truncated outputs. The required ordering
was missed: initial dispatch and startup preceded completion of those reads.
The Claude-specific transcript verifier does not recognize these Codex reads;
no synthetic compliance evidence was created. The unrelated dirty s912 plan
and unmerged preservation ref remain outside this session's scope.

## Sorry status changes

No tracked open `sorry` was closed and no permanent admission was altered.
One mathematical axiom is replaced by a theorem at the same type. The fresh
source scan retains 7 live open and 32 permanent admissions, plus one orphaned
database record with no live declaration. The Stone dashboard node now has
zero source axioms. The full build confirms the complete correspondence's
pure-kernel closure; source-token and historical database counts are separate.

## Files modified

Proof: `BorelGradeUnbounded.lean`, `StonesTheorem.lean`, root integration
guards, and the mathematical-debt registry. Release reliability: deployment
gate, browser runner, backup script, three regression files, Makefile wiring,
and focused operational documentation. Session records: this journal,
heartbeats 676 and 677, artwork, and the validation record under
`META/stone-borel-2026-10-04/`. Lifecycle reports are regenerated separately.

## What was strange or interesting

The same distinction appeared in three places. An operator's values on a
subset are weaker than its complete graph; an empty browser report is weaker
than executed assertions; a configured backup destination is weaker than a
download whose bytes match. Each useful result needed evidence at the level
of the claim being made.
