# Sharp all-cut fidelity ceiling for the ideal branching B state

Author: Codex branching-state cuts worker. Investigation `branching-state-cuts-2026-10-17`; no session assigned. This branch starts at reviewed dependency `7d8e5b6387398971c8d1aa1cb82ec6da945fcb21`, task `branching-state-fidelity-2026-10-17`, because that submission supplies the explicit six-qubit target and photon-5 Schmidt construction. It is not an unrelated fresh-main task.

The previous task proved a sharp bound at one cut. This continuation proves that the same value, `(5+sqrt(5))/8`, bounds every normalized product across every nonempty proper subset of the actual six-qubit register. It also bounds every represented finite convex mixture whose components may choose different cuts. The existing photon-5 product attains the bound, so the bound is sharp over all these cuts and finite mixtures. No decomposition of the target, cut isometry, or fidelity inequality is assumed as a premise in the B bridge.

## Construction and proof

`BranchingStateCuts` builds computational-basis amplitudes of arbitrary finite local product vectors. Finite product/sum factorization gives their inner products; local sine/cosine normalization gives unit norms. The explicit assignment split and tensor-basis representation from the reviewed GHZ cut-map module prove factorization at each actual subset. The zero-versus-rotated branch overlap is the product of the local cosines.

A cut is nonempty and proper. Whichever side contains the system qubit has zero branch overlap. A fidelity-preserving swap puts the orthogonal pair in the required position of the predecessor's explicit Schmidt theorem. The opposite side is nonempty, and a product of factors in `[0,r]` with `r<1` is at most `r`. This proves the product bound `(1+r)/2`; convex averaging proves the finite-mixture bound without requiring a common cut.

`QDBiseparableBridge` identifies the global product formula with the predecessor's exact `targetB`. Its system and three strong environment labels have half-angle pi/2; photons 5 and 6 have half-angles pi/5 and 5*pi/18. Monotonicity of cosine proves that every nonnegative local overlap is at most cos(pi/5). Its value gives the exact ceiling. The identity is proved coordinatewise, closing each impossible strong-bit branch before checking the four remaining weak-bit cases. It does not use native computation or an imported axiom for the desired result.

## Inhabited and falsifying controls

* The prior photon-5 Schmidt product is normalized and attains the common ceiling.
* A half/half ensemble assigns the first component to the photon-5 cut and the all-zero component to the system cut. Both cuts are nontrivial and distinct, both factors are normalized, and both weights are strictly positive. Its exact fidelity is `(9+sqrt(5))/16`, approximately 0.702254, inside the unchanged B interval `[0.699,0.707]`. This exhibits a valid representation with different assigned cuts. It does not claim that the ensemble has no representation at a common cut: the all-zero component is product at every cut.
* The normalized ideal target has self-fidelity one, strictly above the ceiling, and is not a product at any nontrivial cut.
* At the empty cut the same target is an actual normalized product with fidelity one. Thus dropping the nontrivial-cut domain makes the claimed ceiling false. The cut isometry still exists there; the product-overlap bound needs nonempty factors.

## Source and experimental scope

The source audit reuses the identified primary papers and provenance hashes and reopens Chen Eq. (1), section III and Fig. 2. The source supplies the ideal balanced branch model and rotation convention; the old rational measurements are unchanged. Bourennane's Schmidt-product witness and varying-cut convex mixture criterion motivate the operational interpretation. `source-audit.md` and `primary-source-hashes.json` preserve exact locators and provenance. No full copyrighted source is added to Git.

The theorem concerns represented finite ensembles of normalized pure products. It does not supply a density-matrix representation theorem, reconstruct tomography, authenticate apparatus calibration, derive uncertainty coverage, or assert that the experimental state is the constructed mixture. A scalar below the ceiling does not establish separability. The stored Monte Carlo standard-deviation interval remains a stored interval, not a new confidence certificate. The all-cut upper-bound obligation for this ideal target is now discharged; the physical calibration and reconstruction obligations remain separate.

## Verification and integration

`validation.json`, `full-build-receipt.json`, `scoped-checks.json` and `logs-manifest.json` bind the final checks to exact sources. The full wrapper command names `PhysProof` and both new modules explicitly. The archive retains every unsuccessful candidate, complete log, wrapper sidecar and source snapshot, including owner-terminated expensive iterations. The separate `--no-build` preflight, if present, is only a cache-freshness preflight and is not the final full-build receipt.

The working cache is a private writable reflink copied under the predecessor's build lock. Local cached compilation and pure-kernel axiom closure are distinct from a fresh clean-room replay, hosted CI, integration and publication. Existing warnings replayed from dependency traces remain visible in complete logs. The final new sources must have no warnings of their own. The original modules, measurement source, root imports and dependency pins remain byte-identical to the base.

Integration order is the reviewed dependency first, then this fixed submitted commit. Add the new standalone validation bridge to root imports only in the integrator's lane, then run combined checks and regenerate canonical catalogue/atlas data there. This worker does not reserve a session, run lifecycle, emit with fallback identity, modify main, regenerate canonical stores or publish.
