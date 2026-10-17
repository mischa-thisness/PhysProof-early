# Finite thermal transport derivation

Author: Codex thermal partition noise worker, 2026-10-17. No assigned session.
Worktree: /home/mischa/.codex/worktrees/thermal-partition-noise/PhysProof.
Branch: codex/thermal-partition-noise.
Reviewed dependency: 75afc2f4b4f125f24a91e1e3decd0d0d66684e9d, submitted
FQHE finite partition-noise derivation. It supplies PartitionNoise.Ensemble;
its claimed sources and old validation data remain unchanged.

Construct independent Bernoulli left occupation, right occupation and transmission
bits. Signed transfer is transmission times the occupation difference, left-to-right
positive. Derive three outcome probabilities, mean and central variance. Construct
a finite independent product of channels with distinct parameters, then charge
mean and variance from this probability law, not assumed moments.

Controls: equilibrium half-filling has zero mean and positive noise; full transmission
retains thermal noise; full/empty reservoirs recover directed partition statistics;
correlated occupations invalidate the independent prediction. Charge stays an input.

Primary source: Levitov, Lee and Lesovik (1996), DOI 10.1063/1.531672,
arXiv:cond-mat/9607137, section VI Eq. (49). Its counting factors motivate this
finite model. The paper neglects switching effects for that discrete product.
We do not derive quantum scattering, temporal independence, Fermi occupations,
the energy-mode density, continuum/coth limit, or stationary noise spectrum.
De Picciotto (1997) is context, not an unrestricted interacting-FQHE theorem.

Checks: new-module and full-root wrapper builds, LAKE_NO_EMIT=1, frozen hashes,
strict kernel guards, independent review, old source preservation, normal Git
hooks/signing, push and registry submit. Failed logs retained. Private .lake
reflink copied from stable dependency tree under its build lock.
