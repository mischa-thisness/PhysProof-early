# Construct the actual translation generators

This continuation retires exactly two further private axioms from `ScalarField.lean`: `freeScalarField_energyMomentumOp_axiom` is now a noncomputable definition, and `freeScalarField_translations_generated_axiom` is a theorem with the exact original type. The prior completed three-retirement submission `9277b0469ea9a41d85763866dcb2c2bee79958c0` remains intact in history.

## Construction and scope

The inverse Fourier transform gives the exact positive phase `exp(I * t * (2π * shellCoordinate))` for every coordinate translation of each real Schwartz test. Norm-one phase multiplication is continuous on the actual mass-shell L² space by dominated convergence, without a bounded-frequency premise. Reversible bounded covariance determines an isometric one-particle action on the complex span of real-test restrictions; the proved density and Fock pure-tensor continuity extend this to every Fock vector.

The actual opaque Poincaré maps then form a `StronglyContUnitaryGroup` for each coordinate, with surjectivity witnessed by the inverse Poincaré action. Only after proving and checking that group do we define `P_μ` as its full difference-quotient generator. The old existential tie, equality to the actual representation on every real time, and both full graph inclusions are preserved exactly. This constructs the operator data and earns the graph identity; it does not replace these obligations by a new assumption.

The self-adjointness proof body and all other P-dependent declarations are unchanged. Their block moved after covariance, the derived representation laws and the new group. The complete constructor, identity/unitarity/multiplicativity/domain proofs and mass-shell density code are byte-preserved. The preservation script reverses only the documented imports, new blocks, original-axiom replacements, block relocation, two regression guards and two explanatory comments; it recovers every byte of the prior source.

## Exact prerequisites

Normal signed local merges import fixed reviewed dependencies:

- `c89168a632911e08070069631e71ebd00031a5a4`: PhaseMultiplicationOnL2; source checkpoint `82af25df9599a42ffab3483ce46178792d44cca3`.
- `0812dd708c389a6b8f809bacdb54f3d99308cda8`: FockStrongContinuity; source checkpoint `a58200f49005723b6816725e6edea53b8bff7cd5`.

Their source hashes and independent reviews are retained in the merged own-lane META records. No dependency source was edited. Same renewed Scalar ownership claim; explicit worker identity, no session assignment, private writable cache, `LAKE_NO_EMIT=1`. No canonical checkout, lifecycle, report publication, registry catalogue or dashboard writes.

## Validation

- `python3 META/axiom-mass-shell-density-2026-10-21/build.py 25 PhysProof.Physics.QFT.FreeField.ScalarField` runs the required `bash scripts/lake-build.sh` wrapper.
- Final build PASS: **8323 jobs**, exit 0, all **883** nested Lean/config input hashes unchanged. This is the standalone worker target closure, not a combined full integration or independent clean-kernel replay.
- Frozen Scalar SHA256: `8be65e59f900352951ec9d579a15cc8cd364a9a874eb1c921a9289771ca2c5fc`.
- Final log SHA256: `493981bcb859fca101f4af1feaa687fef002780bf36913a13e4288b71927581c`.
- Build22 separately checked the actual group while the old P/tie axioms were still declared, and negative dependency guards excluded both. Its receipt and checkpoint fingerprint are preserved.
- Pure-kernel guards cover the coordinate phase, one-particle continuity and coordinate zero/addition laws. Model-bearing group/operator/tie declarations have no-sorry and negative-dependency guards. The final whole-constructor guards exclude both retired axioms.
- Concrete controls prove every constructed generator contains and annihilates the actual normalized nonzero vacuum, and instantiate self-adjointness at mass1/spatial coordinate3. The underlying helper modules additionally check nonconstant phase/Fock curves and failure when required continuity assumptions are absent.
- Comment-aware source census: **9→7**, exactly the two named removals, zero additions.
- Four scoped honesty scans (vacuity, conditional form, direct axiom discharge, vacuous ex-falso) report zero findings. The retained scan source includes all seven surviving axiom signatures; `--root` avoids global report generation.
- Independent read-only review by the analysis agent passes and rechecks source/log hashes, exact old/new signatures, full reversal audit, census and dependency closure.
- No warnings in the newly added source; pre-existing long-line, flexible-simp and deprecated-push_neg warnings remain unchanged.

Failed attempts14 and16–21,23–24 remain as full source-bound logs/receipts. They record coordinate typeclass inference, L² alias coercions and final control elaboration repairs. They are not successful evidence. Build15 checked the all-coordinate Fourier identity; build22 checked the actual group; build25 checks the final retirements and controls.

## Residual assumptions and limits

The new group, P data, tie and original self-adjointness theorem depend on exactly the standard three logical axioms plus `freeScalarField_poincareRep_axiom`, `freeScalarField_covariance_axiom`, and `freeScalarField_vacuum_invariant_axiom`. They are not pure-kernel constructions of the opaque representation itself.

The complete `freeScalarField` constructor retains exactly seven model axioms: representation data, covariance, vacuum invariance, vacuum uniqueness, locality, joint spectral measure and spectral condition. No new claim about the sharp mass gap, all-sets PVMs, Lorentz measure construction, main integration or public deployment is made. The named integrator owns catalogue refresh and integration/publication.
