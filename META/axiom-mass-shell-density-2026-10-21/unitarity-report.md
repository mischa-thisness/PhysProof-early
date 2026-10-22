# Third Scalar continuation: unitarity from reversible covariance

The exact private declaration `freeScalarField_poincareRep_unitary_axiom` is now a theorem: every opaque Poincaré map preserves the complex inner product on the actual completed scalar Fock space. Its type, including all quantifiers, is unchanged. This removes one further independent assumption; it does not construct the remaining opaque representation or prove the entire free-field model from the kernel alone.

## Mathematical content

For a fixed transformation and its inverse, existing covariance and vacuum invariance transport actual Segal words. The new independently reviewed Fock rigidity dependency constructs the bounded one-particle map as J† U J. Its mixed top-sector identity extends by complex multilinearity from real-test labels with dense complex span; factorial growth in repeated sectors forces contraction in every complex direction. Reversed labels provide a left inverse and hence a one-particle linear isometry. The second helper uses creation/annihilation contractions to identify the full pure-tensor action and extends inner-product preservation through the dense completed Fock span. No multiplication, identity, or implementer domain-invariance theorem is used in the unitarity proof.

The Scalar adapter instantiates this with the genuine inverse Poincaré test action. The proved unitarity declaration appears after covariance and before multiplication/domain/identity. Its transitive axiom closure is exactly `propext`, `Classical.choice`, `Quot.sound`, opaque Poincaré map data, covariance and vacuum invariance. The earlier identity proof remains unchanged and now inherits the same reduced closure.

## Source and dependency preservation

The prior two-retirement checkpoint `0c1e536b706ef7466442c56d4cb2d2b69e3ae0d9`, all earlier receipts and reports remain in history and unchanged. This continuation uses the same renewed owner and exact scopes, and normal signed merges of fixed dependencies:

- Fock rigidity final submission `c772b8d75580d7b93690b6ed0ed65d884ae1a44c`.
- Fock isometric intertwiner source `914b5b02845fc935550c9c3890519ed78521b24d`, followed by its metadata-only final submission `93e2ea0a2b73d85174f12f3d8038e297c269c3f0`.

`verify-unitarity-preservation.py` reverses only the added imports, theorem relocation/proof/controls, and two explicit historical documentation updates, recovering the original Scalar file byte for byte. Original identity, multiplication, domain and constructor code is preserved. The inline historical domain-axiom comment now says it has been derived; the earlier identity commentary no longer lists unitarity as a surviving axiom.

## Validation

Targeted command: `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.ScalarField`, through the existing source-bound runner with explicit worker identity, no session, private writable cache, `LAKE_NO_EMIT=1`, and four Lean threads.

- Build12: first implementation passed 8,320 jobs. Its full receipt/log is retained.
- Build13: final documentation correction passed 8,320 jobs, exit 0, all 881 nested Lean/configuration input hashes unchanged. This is local targeted validation, not a clean independent replay or full downstream integration build.
- Final Scalar SHA256: `b1c99046a34e542ab7c85f1795b55e1a3daccdb110bdeab7636c3c817bec04a1`.
- Final log SHA256: `55a3ce3d75250561cd89708ce0a5331e71e30c372d996eb5f77ad0bfb99068f2`.
- Strict no-sorry and axiom-dependency guards cover the original unitarity name and the constructor; a mass-one arbitrary-transformation/arbitrary-vectors example instantiates the exact inner-product statement.
- Four scoped scanners returned zero findings. Their scope is the new theorem and controls, with exact source copy retained; existing file-wide debt is not relabeled clean by these scans.
- Direct source census: Scalar private axioms 10 → 9, exactly unitarity removed, zero additions. The whole constructor retains nine model axioms plus the standard three; exact printed closures are in `unitarity-axiom-closures.json`.
- Independent analysis review checks mathematical noncircularity, exact statement and source preservation, receipt/log hashes and residual dependencies. The review record is separate.

The remaining nine model axioms are opaque Poincaré data, covariance, vacuum invariance, vacuum uniqueness, energy-momentum data, the joint spectral measure, the spectral condition, the translation Stone tie, and locality. Existing inherited warnings remain; no new theorem warnings appeared. Canonical reports, lifecycle, dashboard publication and main integration remain the designated integrator's responsibility. Parent will perform the combined full build.

## Outcome and next boundary

This earns the third independent Scalar assumption retirement in this continued worker task, after multiplication and domain invariance. All three preserve their original statements and the actual Fock construction. The campaign's broader source census and publication status are reported separately by the coordinator. Nothing here certifies a public deployment or removes the remaining physical construction assumptions.
