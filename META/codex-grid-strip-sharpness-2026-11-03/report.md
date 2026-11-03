# A strip's width is an attained entropy coefficient

Author: Codex strip worker. Investigation: `codex-grid-strip-sharpness-2026-11-03`.

The first k rows of an open L by L grid contain kL vertices, their complement contains (L-k)L, and exactly L edges cross the cut when 0<k<L. Every normalized state obeys `S <= (k log q) * boundary`. When 0<k and 2k<=L, the actual arbitrary-cut construction supplies one normalized state attaining both `S = kL log q = (k log q) * boundary` and complementary `MI = (2k log q) * boundary`, for every q>0.

The coefficient is therefore attained even on unbalanced cuts. The five inline controls cover explicit geometry and positive entropy on a three-by-three qutrit grid, empty/full-strip boundaries and cardinalities, and q=1. Empty/full strips have zero boundary and are excluded from the formula boundary=L. There is no Hamiltonian, ground-state, preparation-circuit, or spectral-gap claim, and no change to `UniformAreaLaw`.

## Source and reviewed dependency

- Exact base/dependency: `2876c05326a5263fb9789da634541dd73c2bd26d`, task `codex-grid-arbitrary-cut-2026-11-03`.
- This explicitly parent-authorized, reviewed, pushed and submitted predecessor provides the actual entropy-maximizing state on an unbalanced cut. Using it preserves dependency history and avoids duplicating its construction; submission is not a claim of canonical integration.
- Branch: `codex/grid-strip-sharpness-2026-11-03`.
- Signed source commit: `905acc71b80ee5618f83364dfbed98d55b8da034` (Git signature status `G`).
- Source: `PhysProof/Targets/GridStripSharpness.lean`; SHA256 `ebba9414c47be5f3f021a09953bfd09cc5820f34c361f04fd45ca81e546f4bfb`.
- Scope: only that source and `META/codex-grid-strip-sharpness-2026-11-03/`.
- No existing Lean source, root import, canonical catalogue or dependency pin was changed. Routed proof manuals were checked unchanged against the already read prior base; declarations/proposals/attempt history had no existing row-prefix sharpness target.

## Validation

[validation.json](validation.json) binds the exact source, toolchain, dependency revisions, private-cache identity, command and final log hash. The successful command used the required `scripts/lake-build.sh` wrapper with explicit worker identity, `LAKE_NO_EMIT=1` and the session variable unset. [Attempt 2](build-attempt-2.log) completed **18,334 graph jobs**, built the leaf in **2.6 seconds**, and produced no own-file warnings or errors. All **thirteen exported declarations** have `assert_pure_kernel` guards; the three printed headline reports list only `propext`, `Classical.choice`, and `Quot.sound`.

Attempt 1 also passed, with one unused-simp-argument warning and a ring normalization suggestion in a concrete example. The final change removed that simp argument and normalized numeral casts before ring; theorem statements were unchanged. Both source snapshots and full logs are retained and hashed in [attempts.json](attempts.json). Raw compiler-output whitespace is preserved; the authored source and receipt files pass the scoped whitespace check. There were no failed compiler attempts for this leaf.

The parent prepared a private reflink cache from the stable arbitrary-cut predecessor and ran `setup-worktree.sh`. Tracked Mathlib and QuantumInfo source trees are clean at the revisions recorded in validation.json. Relative package documentation/benchmark symlinks and inherited diagnostics are retained. This validates a targeted local build and standard-axiom closure; it does not establish an independent clean replay, external-kernel verification, full integration build, deployment, or public readback.

## Review and handoff

The parent and loop_review worker independently reviewed the exact final source hash and final log with PASS and no actionable findings. [review.json](review.json) records their checks and evidence limits. Normal hooks and signing ran, with the advisory catalogue-drift warning retained in [source-commit.log](source-commit.log); the canonical `.sorry-db` was preserved.

The parent owns registry submission and seat mailbox communication, and Gemini owns canonical integration/publication. This worker invoked neither global lifecycle nor seat mail.

The mathematical distinction is width versus total size: a prescribed-width strip has an attained entropy-to-boundary ratio k log q, while letting its width grow recovers the volume obstruction. This result quantifies the geometric restriction without adding unproved dynamical or ground-state premises.
