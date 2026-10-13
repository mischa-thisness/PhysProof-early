# A1: actual Wilson reflection symmetry

The actual finite-torus Wilson–Gibbs measure is invariant under the geometric
site reflection at every real coupling. Normal links shift to the reflected
endpoint and invert. Connected paths retain their reflected endpoints and
ordered holonomies. This is the symmetry ingredient for A2, with no positivity
claim.

Author: Codex A1 reflection-map worker, session 954. Branch:
`codex/wilson-reflection-map`. Explicit reviewed predecessor:
`d8b023ae26d48fe131253af53dbe95d15a6f45c0` (U0 rectangle audit). The source
SHA-256 is `53ec12613f670de99f1328e39f09ff88c2f3d498955fb5f5d4f1aca042c6d482`.
The exact submitted commit is recorded by the coordination registry and handoff
message; the source hash binds this receipt without a self-referential commit.

Owned paths are `PhysProof/Physics/QFT/Constructive/WilsonTorusReflection.lean`
and `META/reflection-positivity-2026-10-13/a1`. Existing source, definitions,
theorem statements, root imports, registries, and historical records are
unchanged. All work uses a private `.lake` tree.

The module exports `reflectSite`, `back`, `reflectEdge`, `reflectConfig`, their
involutions/equivalences, `reflectOrientedEdge`, `reflectWalk`, endpoint and
holonomy transport, and `reflectPlaquette` with its involutive equivalence.
`plaqObservable_reflectConfig` proves actual trace transport;
`wilsonGibbsAction_reflectConfig` permutes the complete finite plaquette sum.
`suHaar_inv_invariant` is derived from normalized Haar uniqueness, then the
product and normalized Gibbs pushforward identities follow. Integral and
integrability transport are supplied together.

Validation: targeted wrapper build completed successfully (3378 jobs), all 48
`assert_pure_kernel` and four `assert_no_sorry` guards passed, and printed
headline axiom closures contain only `propext`, `Classical.choice`, `Quot.sound`.
Concrete controls show exact fixed planes zero/two on side four, a genuinely
moved SU(2) configuration, closed reflected rectangles, and measure invariance
at negative coupling. No `sorry`, custom axiom, or `native_decide` is added.
The first attempts and final source-bound receipts are preserved alongside
compressed full build logs. Root and independent U0 worker source reviews pass.

In plain language: the mirror reverses normal arrows and moves their stored
labels; each reflected arrangement still has exactly the original probability
weight. Analogy confidence: 94/100. The analogy describes the symmetry, not the
stronger positivity property of observables paired across the mirror.

Remaining work: the integrator adds the root import and runs the combined full
build and publication gates. A2 must still construct the actual half-torus
factorization and prove reflection positivity; A3/A4 pairing and rectangle
bounds are separate. No continuum, mass-gap, or infinite-volume interface
claim is made.
