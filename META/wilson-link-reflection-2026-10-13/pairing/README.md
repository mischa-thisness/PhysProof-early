# Matrix pairing for weighted product kernels

This module proves generic matrix self-positivity and Cauchy–Schwarz for a finite measure `μ` and a bounded measurable symmetric real kernel `K : X × X → ℝ`. The scalar and matrix pairings use the full product measure `μ.prod μ`. Every integral used in bilinearity is genuinely integrable.

The matrix reductions have an explicit `ScalarPositive μ K` premise. This is the statement that every bounded measurable real observable has nonnegative self-pairing; it is not taken as a proved property of the lattice law. The theorem `scalarPositive_exp_sum_normalizedTrace` discharges this premise for a finite family of SU(N) crossing features at nonnegative coupling, using the independently reviewed positive-kernel module.

The proof expands the normalized trace into all real and imaginary matrix-entry pairings. Bounded measurable linear combinations support the scalar quadratic identity, and the quadratic discriminant gives the finite-coordinate Cauchy–Schwarz inequality. No strict positivity or nonzero norm premise is needed.

A nonconstant SU(2) two-point observable takes values `1` and `diag(i,-i)`. Its self-pairing under the unit kernel and counting measure is exactly 2. The generic matrix positivity and Cauchy–Schwarz theorems are instantiated on this example, and the scalar unit-kernel premise is proved from zero-coupling exponential positivity.

The module has 21 named declarations and 21 strict pure-kernel guards. Five principal printed closures contain only `propext`, `Classical.choice`, and `Quot.sound`. The local target build passes 3381 jobs without new-module warnings. The full compressed log retains inherited dependency warnings.

The reviewed base is `210389f1f0bc0172fd1fda71b7f40d2ab404e0ad`, followed by positive-kernel dependency `0dab537e08a0e2fcd84a4908591d9d3c69bef11b`. This worker does not claim the lattice reflection measure construction, final rectangle bounds, main integration, or publication.
