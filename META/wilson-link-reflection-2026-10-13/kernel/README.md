# Positive exponential integral kernel

This additive module proves positivity of the double integral of a bounded real observable against an exponential finite-feature kernel for nonnegative coupling. The measure is an arbitrary finite positive measure; both the observable and every feature are bounded and measurable. A separate theorem proves genuine integrability for every real coupling.

The tensor expansion sums over every ordered feature tuple. Each integrated coefficient is a finite sum of squares. A summable exponential bound then justifies passage to the full series. No finite Gram-matrix premise or reflection-positivity premise is assumed.

The SU(N) specializations use the exact real matrix-entry identity from reviewed Stage A. They cover both one normalized-trace feature and a finite family of crossing features. The product convention is `X × X` with measure `μ.prod μ`; later boundary parameters can be held fixed.

The concrete nonconstant two-point control has integral `2 * (exp t - exp (-t))`: positive for positive coupling, exactly zero at zero, and negative for negative coupling. It certifies that the sign condition has mathematical content.

`validation.json` records the frozen source fingerprint and targeted build. `review.json` records the independent mathematical source review. `final-build.log` is the new-module output; the gzip file preserves the complete output including inherited dependency warnings. All 22 named definitions and theorems have strict pure-kernel guards. Printed main closures contain only `propext`, `Classical.choice`, and `Quot.sound`.

The exact reviewed base is `210389f1f0bc0172fd1fda71b7f40d2ab404e0ad`. This worker does not claim the link-reflection measure decomposition, actual-law reflection positivity, rectangle bounds, main integration, or publication. Those require the coordinator's later assembly and validation.
