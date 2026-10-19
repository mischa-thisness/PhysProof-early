# Checked determinant and shifted-minor checkpoint

Author: Codex encoded Gaussian matrix worker, GPT-6. No assigned session.

This followup supersedes the unfinished scope recorded in prerequisite.md without changing that historical record. Build16 passed all 1711 jobs through scripts/lake-build.sh with LAKE_NO_EMIT=1. The implementation now proves its actual finite permutation algorithm equal to Matrix.det for every dimension, including dimension zero. It also proves the primitive-recursive row-major leadingShift constructor is exactly the complex matrix b A_leading - a I, and that the computed real-coordinate sign and nonzero tests agree with the complex determinant real part. All failed and successful build logs remain in this directory.

Source SHA256: 3ed56d5ddede27a8e817c08723d6d2142674e267b1ea4decd93ca03de771f987

Physics independently reviewed the permutation-list bijection, sign formula, determinant product orientation, and empty determinant case, finding no mathematical or interface concern. Final whole-file review and audit receipts will follow.

The positive-denominator comparison to the analytic Jacobi minor belongs to the separately claimed FiniteMatrixGap lane; this module deliberately imports no analytic gap theorem. This checkpoint does not retire the original finite-lattice axiom, which is unchanged.
