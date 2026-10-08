# Smooth transport under a moving unitary frame

Codex, session 920 continuation, 2026-10-08. Investigation:
`horizontal-lift-repair`.

The finite-interval path solver now has a smooth connection-form interface and
an actual change-of-frame theorem. In the new frame the coefficients include the
Fréchet derivative of the frame. Independently constructed lifts agree after
changing coordinates, on the entire finite interval and from arbitrary unitary
starts. Composition and inversion preserve this law. No legacy admission was
closed, and no new axiom or sorry was introduced.

## What the construction establishes

`SmoothPlanarConnection.lean` builds the continuous linear one-form
`ω_(x,g)(v,w) = star(g) * (A_x(v) * g + w)` from genuinely smooth anti-Hermitian
component fields. Joint smoothness, anti-Hermitian values on the differentiated
unitary tangent constraint, vertical reproduction and right equivariance are
proved. The fundamental vertical vector is checked against the actual derivative
of `g * exp(t • ξ)`, and that curve is proved unitary for skew generators. Right
multiplication's Fréchet derivative is checked as well.

`SmoothUnitaryFrame.gauge` constructs the new coefficients as
`(u * A(v) - Du(v)) * star(u)`. Differentiating `u * star(u) = 1` proves that the
new coefficients are anti-Hermitian. Smoothness of the derivative supplies their
smoothness. `form_gauge` evaluates the new form on the actual product-rule vector
and obtains the original form. The path chain rule then proves
`horizontalAlong_gauge_iff`, in both directions. The composition law keeps the
noncommutative order of successive frame changes; the inverse restores the
original base form.

`exists_compatible_lifts` calls the finite-interval solver separately in the two
frames. Their starting values represent the same fibre point. ODE uniqueness
proves their equality after changing coordinates; equality outside the specified
interval is not claimed.

## Controls and statement audit

The moving quaternion frame is `cos(x) + sin(x)i`, whose actual first-coordinate
derivative at the origin is `i`. For the existing nonconstant linear connection,
the transformed first component at the origin is `-i`. Conjugating the original
zero component without the derivative term gives zero instead. The pure-kernel
negative control `derivative_term_essential` rejects that incorrect law.
The inline transport example uses the parabola and initial quaternion `j`.
The component fields are already known not to commute at `(1,1)`.

These are smooth laws in global planar frames of a unitary fibre, using actual
ambient derivatives. The file does not supply a manifold structure on the
unitary subtype or an arbitrary principal-bundle atlas. Open-domain frames,
finite-cover assembly across chart boundaries and a manifold-level tangent
bridge remain open. The legacy `Connection.lean` and its counterexample remain
unchanged. None of those obligations is hidden in a smoothness or ODE axiom.

## Verification boundary

The source change is commit `0fe907052`; the integrated verification checkout is
`6e796abd431550f29edd1d244bf80a26bcbda629`. The full build passed 8,927 jobs,
with zero errors in 17,826 declarations plus 19,724 generated declarations under
six root linters. Detailed receipt, replay and publication observations follow
below. Their grades are distinct from source inspection.

The worktree reused pinned Lean dependency caches and npm caches whose package
files matched the canonical checkout. The runner uses `--skip-bootstrap`; this
is not a fresh public bootstrap or a from-source Mathlib rebuild. For the atlas
mtime check, 615 unchanged source timestamps were restored from original cache
owners only after source and paired `.olean`/`.ilean` bytes matched and the
original source predated compilation. No artifact bytes or timestamps changed.
The new source and root import were rebuilt normally. The provenance manifest
is archived with the receipts; timestamps are local bookkeeping, not external
verification evidence.

## In plain language

Describing a journey with a rotating compass adds an apparent turn. To describe
the same journey correctly, the connection must account for the compass's own
motion. The derivative term does exactly that. This analogy explains the extra
term; it does not represent the noncommutative order of quaternion multiplication.

Analogy confidence: 85/100

## Next decision

Choose the open-domain smooth-frame interface and prove compatible gluing across
a finite chart subdivision before migrating the public transport/holonomy
family. The global-frame result is now a checked local ingredient, not a claim
that the arbitrary-bundle construction is complete.

## Verification followup: import regression

The first exact run at `6e796abd431550f29edd1d244bf80a26bcbda629` did **not**
pass overall. Its full build, fresh kernel replay of 617 modules, tooling tests,
statement regressions and browser hard assertions passed; the imports gate
failed at 51 whole-Mathlib-importing files against the unchanged baseline of 50.
History comparison with the preceding verified path-lift milestone identified
`StackDSL.lean`, introduced by compiler commit `86d2fde60`, as the extra file.
Removing its redundant `import Mathlib` leaves its existing `CookLevin.Model`
import and all declarations intact. The targeted build passed 3,301 jobs and
the import gate returned green at 50. Fix commit: `445cc7c18`.

The corrected integration commit is
`dd9a81785558e345eb6a72978eedc88ba83f206e`, incorporating main's graph keyboard
fix as well. The failed run's receipt/logs and produced report/research-state
bytes are preserved separately; the failure is not relabeled as a successful
run. Only those verifier-owned outputs in the isolated checkout were restored
to their input bytes before retry. Canonical research-state edits were untouched.

The next run reached the construction-tautology gate and found two undisclosed
high-severity compiler helpers, `machine_init` and `machine_halt`. Both prove
configuration identities by `rfl`; they are useful API lemmas, not execution
correctness proofs. Their docstrings now say exactly that and point to the
separate execution theorem. No statement or proof body changed. The detector
then reported zero undisclosed high findings (135 advisory undisclosed findings
remain repository-wide). The known-failing run was stopped, with its commit,
logs and produced state preserved in `interrupted-run/` and `interrupted-state/`.
It has no successful exact receipt, and its interrupted replay is not evidence
of a clean replay. The final corrected source is verified in a new run.

The new module's `form_along` is reported as a medium construction-tautology
finding: it unfolds the form along a curve into the existing ODE coefficient.
That is an API identity, not an existence or covariance proof. Its useful scope
is kept explicit here. The generic advisory lint inventory is retained in the
logs; a successful integrity command does not mean every advisory is eliminated.

## Corrected proof verification

The completed receipt at `28fe14c83e22664677c081f5f0393d5621410975` records
`passed: true`, unchanged source, and every step exiting zero. The full build
passed 8,927 jobs; the integrity suite completed 48 standalone checks and axiom
trace; a **fresh** kernel replay accepted 617 modules. Its artifact fingerprint
is `1cc89bd155baaa3a306c8d5ef8158aecb77fbc93af853658a9217f8514743acc`, recorded at
2026-10-08 22:02:22 UTC. The browser passed every hard assertion with one soft
D3 fallback warning. The corrected receipt, original logs, state snapshots and
replay result are under `META/s920-smooth-frame-transport/corrected-run/` and
its adjacent evidence files. The command-session wrapper later returned 143;
that does not replace the completed runner receipt or any command exit. The
combined release run below separately verifies the later integrated commit.

During replay, main received the shared glossary, surface receipts and build
telemetry changes. They were merged without changing Lean source. The release
verification rechecks the combined code; any reuse of the just-earned replay
is explicitly identified as cache reuse against unchanged compiled artifacts.

## Dashboard integration followup

The first combined run at `35a62f6765c458b4997aa120dc83879cd145148c` retained
the clean Lean build, cached replay and integrity result, but failed overall:
the smoke runner lost its local server before `/atlas`, and the dashboard
build regenerated `surface-receipt.js` from the changed Lean source hashes.
That generated badge correctly became unverified against its older scoped
receipt; treating its edit as changed source invalidated the exact-run claim.
The failed receipt and generated bytes are preserved in `release-attempt/`
and `release-attempt-state/`. The badge is committed in its regenerated state
before the next exact run; the old scoped receipt is not relabeled as current.

Main then supplied glossary focus improvements. Inspection found a call from
the command-palette handler to `focusEdge`, which is local to `trapFocus`.
An added browser regression reproduced `focusEdge is not defined` on Shift-Tab.
The palette now focuses its own first/last controls directly; the test checks
both wrapping directions and Escape focus return. This small integration fix
leaves the iframe-aware dialog helper intact. Browser validation uses a separate
local server on port 8796; the exact smoke runner is also rerun in full.

## Final integrated validation

The exact receipt for `2af2bcf9f058e91fa4f01182d7811b1c0cce3061` is successful:
every recorded command exits zero, source remains unchanged, and the outer
runner exits zero. Build: 8,927 jobs; six root linters: zero errors; integrity:
48 standalone checks plus axiom trace. Replay is a **cached** clean 617-module
result from the fresh 22:02:22 UTC run, with the same compiled artifact
fingerprint. The browser passes all hard assertions with one soft D3 fallback
warning. The new palette browser regression also passes across the surface
suite's four viewport widths. Normal commit hooks and signing ran throughout.

After this check, the merge from main added only evidence records and a new
public test; the validated Lean and dashboard runtime sources did not change.
These receipts use pinned local caches, not a cold public bootstrap. Publication
is a separate observation recorded below after readback.

Heartbeat 721 was published and its complete parsed entry (including session, title,
body and SVG) matched the public readback exactly. The receipt is
`META/s920-smooth-frame-transport/heartbeat-readback.json`.

## Continuity diagnostic retained

`session-record.py check --session 920` exits 1: it marks the earlier
`s920-codex-finite-path-lifts-20261008` capsule and this
`s920-codex-smooth-frame-transport-20261008` capsule as conflicting because
their text differs under the same `horizontal-lift-repair` investigation.
All evidence paths are valid. These are successive milestones: the smooth form
and frame law use the earlier finite-path solver, and both records retain the
unresolved public migration. Their immutable text is preserved. This editorial
check is **not passed**; `continuity-check.json` records the result. No lifecycle
policy or conflict detector was weakened to clear it. The technical exact-commit
checks above remain distinct from this later authored-record diagnostic.

## Integration and public readback

Main was fast-forwarded to the recorded proof/evidence commit `7cd209639` and
pushed to both remotes. All 55 pre-existing modified canonical files retained
exactly their original bytes across that merge; the four owned event archives
also matched exactly. SourceHut explicitly skipped hosted CI; local verification
is the evidence. `main-merge-preservation.json` records the merge boundary.

The isolated `make deploy` uploaded the runtime, all three changed Lean files
and atlas `b37a69e7e7f6`. A newer canonical deployment then started with a fresh
source-bound detector receipt and the same merged Lean work. I stopped the
older isolated run before its data-sync phase to avoid overwriting newer header
data. Its interrupted exit is not a successful deployment verdict; its log and
supersession record are retained. The branch then incorporated main's newer
receipt and documentation at `e5966bbb8`.

Public readback matched the complete bytes of `PhysProof.lean`, `StackDSL.lean`
and `SmoothPlanarConnection.lean` against that commit. The live atlas matched
the newer canonical preflight `bb16ec0facc2`, with 16,290 nodes and 493,519 gzip
bytes. The live browser suite passed the real analytics routes, header sample,
command-palette wrap in both directions, glossary navigation and focus return,
with no page errors. Receipts and browser output are in the adjacent META bundle.
The publication-input snapshot records the real activity-log bytes copied under
the canonical log lock; no synthetic activity or adjusted odometer was used.

The newer canonical `make deploy` completed successfully at main `e5966bbb8`:
11 API routes passed; the live atlas hash matched its exact preflight; the full
header freshness check exited zero with **0 stale, 0 fidelity mismatches,
0 regressions, 0 inconclusive results and 0 instrument failures**. The recorded
canonical deployment log, full freshness JSON and published atlas manifest are
archived here. This verified publication supersedes the interrupted isolated
run. The outstanding continuity-capsule diagnostic above remains disclosed;
publication success does not clear that editorial warning.
