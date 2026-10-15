# Spectral correlations after zero-energy subtraction

- Task: `spectral-correlation-decay-2026-10-15`
- Worker: Codex spectral correlation proof worker
- Branch: `codex/spectral-correlation-decay`
- Base: `e62df7eaaffd816b297dc585eecbc47f0194dd07`

No session number was assigned. Builds used `LAKE_NO_EMIT=1`.

The new module is
`PhysProof/Physics/QFT/Constructive/SpectralCorrelationDecay.lean`.
Its final source SHA-256 is
`d4709ef0c9ad5e74e769b1f2a4aad3278bf9d50602635366c9fb9902296862ff`.
No existing Lean source or statement changed.

## Mathematical result

For a Borel projection-valued measure `E`, let `T(τ)` be its bounded spectral
Laplace operator with symbol `exp (-τ * max λ 0)`, for `τ ≥ 0`. Define
`C(u,v,τ) = ⟪u,T(τ)v⟫`. Mathlib's complex inner product is linear in the right
argument. The module proves:

- If `E([Δ,∞))v = v`, then
  `‖T(τ)v‖ ≤ exp(-Δτ)‖v‖` and
  `‖C(u,v,τ)‖ ≤ exp(-Δτ)‖u‖‖v‖`.
  This is derived from the restricted symbol's bound and the sharp Borel
  operator estimate. No decay conclusion appears in its hypotheses.
- The diagonal equals the existing `BorelPVM.spectralLaplaceB`, and the named
  `correlation_diag_eq_schwingerTwoPointB` identifies it with
  `schwingerTwoPointB qft v τ` on `qft.spectralMeasureH.pvm` itself.
- Write `P₀ = E({0})` and `vᶜ = v - P₀v`. Without any support or gap premise,
  `C(u,v,τ) - ⟪u,P₀v⟫ = C(uᶜ,vᶜ,τ)`.
- If `Δ > 0`, `E((-∞,0)) = 0`, and `E((0,Δ)) = 0`, then
  `E([Δ,∞))v = vᶜ`, so the connected form has the sharp bound
  `exp(-Δτ)‖uᶜ‖‖vᶜ‖`.
- The vacuum-specific corollary separately assumes `‖Ω‖ = 1` and
  `P₀v = ⟪Ω,v⟫ • Ω` for every `v`. Its subtraction is
  `⟪u,Ω⟫⟪Ω,v⟫`. Normalization is semantically needed for the vacuum-line
  interpretation; the estimate's algebra uses the projection identification.

The `TwoLevel` model constructs the PVM on `EuclideanSpace ℂ (Fin 2)` with
energies zero and one. It proves nonnegative support, the entire `HasGap 1`
predicate including its nonzero positive-energy band, and the normalized
vacuum-projection identity. Its excited connected correlation is nonzero at
every finite nonnegative time. For the distinct states `Ω + e₁` and `Ω + 2e₁`,
the subtracted contribution is exactly `1` and the connected correlation is
exactly `2 exp(-τ)`. The same model's unsubtracted vacuum correlation is `1`
and violates the proposed exponential-decay inequality for every `τ > 0`.

## Evidence and review

`build-receipt.json` binds the successful worker build, source hash, commands,
toolchain, raw-log hashes, and six printed axiom closures. All six closures
contain exactly `propext`, `Classical.choice`, and `Quot.sound`; all 20 embedded
`assert_pure_kernel` guards pass. The final module has no warnings. Imported
modules replay existing warnings and their own axiom diagnostics in the raw log.

`targeted-build.log.gz` is a lossless copy of the complete final worker build
log, with deterministic gzip metadata. `targeted-build-excerpt.txt` retains
the new module's checked signatures, axiom outputs, and success line.
`attempts.json` preserves the earlier failed local elaboration observations
and hashes/locations of their full private logs. Earlier iteration sources were
not snapshotted, so those attempts are not source-bound validation receipts.

The parent/root reviewer read the entire final source and requested two
improvements: an explicit normalized-vacuum premise with a model witness, and
a named equality to the existing Schwinger API. Both are present. Its final
wrapper recheck passed at the source hash above; `review-receipt.json` records
this separately. An engineering-agent semantic read examined the core and
examples before the small Schwinger alias addition and found no actionable
issue. These are local source review and targeted incremental compilation,
not a clean independent replay of every imported kernel proof.

## Scope and integration

This closes the two-vector spectral-estimate and zero-energy-subtraction
pieces of the existing road. It does not build a physical vacuum or mass gap,
identify arbitrary zero-energy space with an invariant vacuum without a
premise, construct an OS theory, or identify a pointwise Schwinger kernel.
The original `Wightman_massGap_implies_OS_massGap` target remains unchanged.
The general zero-energy estimate does not require a nonzero excited band;
the concrete `HasGap 1` witness demonstrates a nontrivial instance.

The designated integrator must add
`import PhysProof.Physics.QFT.Constructive.SpectralCorrelationDecay` to
`PhysProof.lean`, run the combined full build and required integration checks,
then record the exact landing using the coordination registry. Root import,
canonical reports, main, publication, and global lifecycle are outside this
worker's claim. Submission, integration, and publication remain distinct.

## In plain language

Imagine a signal with a steady background and channels that fade. A known
minimum fading rate bounds the overlap of any two signals after the steady
part is removed. The concrete example keeps a background of exactly one while
the remaining signal fades exponentially, showing why subtraction matters.
Analogy confidence: 85/100. This describes Euclidean-time spectral matrix
elements; it does not construct a physical theory or pointwise field data.
