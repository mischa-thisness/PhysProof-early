# Poincare Fourier action proof

Base: 931956883e6690fcf5f09c96f440f769d3400a30, explicitly reviewed parent release candidate containing the twelve prior retirements and current main. This support lane preserves the positive inverse-Fourier phase and Euclidean transpose frequency action; it does not edit ScalarField or assert mass-shell measure invariance. Exact owned paths are PoincareFourierAction.lean and this META directory.

Private writable .lake seeded with cp -a --reflink=auto from the completed poincare-action-law worker; scripts/setup-worktree.sh confirms isolation. No .env copied, no timestamps normalized. Builds use the required wrapper, LEAN_NUM_THREADS=2, explicit worker/investigation identity, LAKE_NO_EMIT=1, and unset session ID. Parent owns release integration/publication; peers own mass-shell invariance and second quantization.
