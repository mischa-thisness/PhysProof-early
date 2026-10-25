# Path connectedness of actual Euclidean Spin groups

`spin_joined_one` proves that every element of the existing `Spin n` is joined to one whenever `2 ≤ n`. `spin_pathConnected_of_two_le` and `spin_connected_of_two_le` prove path connectedness and connectedness of that actual carrier with its existing subtype topology. The leaf installs the earned path-connected instance for actual Spin(10). It also proves the separate singleton Spin(0) case and the negative theorem that the two distinct signs in Spin(1) cannot be joined by a path. No predecessor source or statement changes, and no original axiom declaration is retired by this leaf.

The final 173-line source passed the targeted wrapper build: 8,282 jobs, new leaf 10 seconds, fourteen standard-only guards. Three actual axiom prints—for general path connectedness, the Spin(1) negative control and the Spin(10) instance—contain exactly `propext`, `Classical.choice` and `Quot.sound`. There are no leaf warnings or compiler panics; 184 inherited dependency warnings are recorded separately. Source SHA-256: `d64f9eb4af5325cc25846bc8c3fd46bcdb22eff3130fb1b434289e1ebb7c2957`. This establishes local targeted validation with private reused dependency artifacts, not an independent clean kernel replay, integration or publication.

## Actual path construction

The sphere parameter space is the predecessor's genuine Euclidean `UnitVector n`. Its path connectedness follows from Mathlib's sphere theorem after proving that its ambient real module rank exceeds one: finite-dimensional rank equals the actual Euclidean dimension n, and `2 ≤ n` supplies the bound. No desired Spin connectedness is used in this step.

`unitVectorPair u v` is the actual Clifford pair already known to belong to Spin. With u fixed, it is a continuous function of v in the existing topology. Continuity uses the Euclidean-to-coordinate map, the continuous linear Clifford embedding and existing continuous multiplication. Its value at v=u is one because the embedded unit vector squares to one.

For prescribed quadratic-unit vectors v and w, the proof places them on the Euclidean sphere, chooses a path from v to w from the proved sphere result, and maps that path through the actual pair construction. The initial point is one, and the final point is the specified pair. Thus `joined_one_pair` constructs path existence with the required endpoints inside the actual Spin subtype.

`joined_one_even_unit_word` uses pair induction on the actual list. The empty word has the constant identity path. In the two-vector step, the exact Clifford word equals the actual pair times the remaining even word; `Joined.mul` multiplies their paths using the already continuous Spin multiplication. The earned unit-word factorization then supplies a path to every actual Spin element. Reversal and concatenation give paths between arbitrary elements. The finite bound used for compactness is not needed for this path argument; every earned finite even word is sufficient.

## Dimensional and nontrivial controls

Spin(0) is separately path connected because its existing algebraic theorem says every element is one. The proof does not pretend that the zero-dimensional unit sphere is inhabited.

`spin_one_not_joined_signs` proves that one and the actual distinct `minusOne 0` cannot be joined inside Spin(1). A purported path has a preconnected image containing both endpoints. In a T1 space, a nontrivial preconnected subset is infinite. The actual two-element classification bounds this same image by a finite pair, yielding a contradiction. This uses the existing Hausdorff topology and does not install a different discrete topology. It also proves that Spin(1) is not path connected, preventing an incorrect uniform positive-dimensional theorem.

In Spin(2), the distinct minus-one element is joined to one. A second control reaches the actual half-turn whose SO image is nonidentity and reverses a coordinate axis. Thus the path result is checked both on the invisible sign and on an ordinary nonidentity rotation. Inline examples synthesize path connectedness for Spin(0) and Spin(10), and connectedness and compactness for actual Spin(10).

These results do not prove a covering theorem or simplicity. In particular, path connectedness of Spin does not make its two-element vector-action kernel path connected. The protected original SOConnectivity and Spin10Model files remain unchanged.

## Ownership and validation evidence

Task `euclidean-spin-connected-2026-10-25` remains explicitly assigned session 1015. It depends on `euclidean-spin-compact-2026-10-25`, exact reviewed base `4a7cf5abd772f33a176cf01cb98ab974903394b1`, as authorized by the coordinator. The managed worktree is `/home/mischa/.codex/worktrees/euclidean-spin-connected/PhysProof`, branch `codex/euclidean-spin-connected-2026-10-25`. Fresh seat and registry inspection preceded the successful atomic claim of only this new source leaf and its META directory. All predecessor worktrees are preserved. This new leaf stays outside the coordinator's separately running 957-module integration build until its fixed submission is reviewed.

Every compile used `bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.EuclideanSpinConnected`, two Lean threads, explicit worker attribution and `LAKE_NO_EMIT=1`. Its writable `.lake` is a private reflink of the fixed compactness worktree; resolved paths and distinct inode checks are in the receipt. Eleven original/protected sources were checked byte-for-byte against the exact dependency base. The nineteen-module PhysProof closure contains no explicit axiom declarations and excludes SOConnectivity and Spin10Model.

Build 01 already validated the general sphere/pair/word construction and the Spin(10) instance with standard-only dependencies. The complete target failed on a redundant tactic in the Spin(0) proof and a nonexistent finite-pair lemma in the Spin(1) negative control; it is recorded as failed. Build 02 removed the redundant tactic and built the finite pair by inserting into a singleton. All fourteen guards passed, with one line-length warning. Build 03 wrapped that line and passed the exact final source with no leaf warnings. No compiler/kernel limits or linter suppressions were changed. Both prior source snapshots and all full logs remain private with source-bound hashes; compact relevant diagnostics are committed here.

Eight scoped honesty scanners reported zero findings on an exact-source private copy. Their one-file scope excludes imported binder definitions and the repository witness registry; the orphan-premise scanner explicitly reports excluded external heads. These scope limits are retained in `validation.json`. The pure guards separately inspect actual theorem dependency closures. Integration, combined full validation and publication remain the named integrator's responsibility.

Authored reflection: the two signs are disconnected inside Spin(1), yet become connected through genuine additional directions in Spin(2). In plain language, an extra unit direction lets a pair rotate continuously from doing nothing to its prescribed Clifford motion. Multiplying these paths reaches the entire group. The dimension restriction is mathematical content rather than an elaboration convenience. Confidence in that explanation: 98/100. Covering behavior and Spin(10) simplicity remain open construction work.
