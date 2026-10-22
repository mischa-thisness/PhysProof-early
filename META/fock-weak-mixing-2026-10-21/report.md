# Fock weak mixing and the vacuum line

The new generic theorem proves that a common invariant vector is a vacuum
multiple when bounded Segal-covariance implementers have weakly mixing
one-particle coefficients on a complex-total label set. It is a proved support
result for the original Scalar vacuum-uniqueness statement; this worker has
not edited or retired that private axiom. The actual spatial-phase adapter
remains the Scalar owner's work after the separate eleven-retirement checkpoint.

Source checkpoint: `a12a86417fa4c8e0662d9b06837ee024cbdf7554` (signed and pushed).
Source SHA256: `b4ea0da0153e39179ac90e7164c5617c96208e76f2a8ffeffa5feeac6e4fe522`.
Branch: `codex/fock-weak-mixing-2026-10-21`.
Owner: Codex Fock weak mixing worker; no session assigned.
Exact dependency: reviewed FockIsometricIntertwiner final
`93e2ea0a2b73d85174f12f3d8038e297c269c3f0`.
Owned paths are `PhysProof/Physics/QFT/FreeField/FockWeakMixing.lean` and this
META directory. No existing Lean definitions or axiom signatures changed.

## Mathematics and interface

The public namespace is `PhysProof.FockWeakMixing`.

- `tendsto_inner_of_dense_bounded`: a uniformly norm-bounded family has
  vanishing coefficients against every vector if it does against a dense set.
  The proof is an explicit approximation estimate and works for an arbitrary filter.
- `tendsto_inner_pureFock`: creation-adjointness and the exact annihilation
  contraction formula turn one-particle coefficient decay into decay against
  positive-degree pure tensors. The testing tensor may have any degree.
- `tendsto_inner_orbit_pureFock`: the already proved pure-tensor covariance and
  implementer isometry extend the conclusion to testing by completed Fock vectors.
- `eq_smul_vacuum_of_weakMixing_covariance`: common invariance makes each
  positive-sector coefficient constant; a nontrivial filter forces that constant
  to be zero. Orthogonality to all positive tensors leaves precisely the vacuum line.
- `eq_smul_vacuum_of_indexed_weakMixing_covariance`: the consumer-friendly version
  uses labels `R : ι → h` with dense complex span. Its mixing premise tests only
  pairs of labels; the label set itself need not be dense or complex-linear.

The last theorem takes a filter `l` with `[l.NeBot]`, one-particle isometries
`T : α → h →ₗᵢ[ℂ] h`, bounded maps `U : α → Fock h →L[ℂ] Fock h`, vacuum
preservation and finite-particle Segal covariance at each parameter. Its remaining
analytic premise is
`∀ f g, Tendsto (fun a => inner ℂ (R f) (T a (R g))) l (𝓝 0)`.
It concludes `∃ c : ℂ, ψ = c • vacuum h` for any `ψ` fixed by all `U a`.
It does not assume uniqueness, a spectral condition, a generator, a full Fock
representation construction, or preservation of an unbounded domain by `U`.
The projection coefficient `star (inner ℂ ψ Ω)` respects Lean's conjugate-first
inner-product convention.

The read-only frontier assessment found a shorter actual analytic route than
positive-energy Cesàro averages: choose the first spatial coordinate translation.
Its coefficient is an ordinary Fourier transform of
`(2ω(p))⁻¹ * conj(f(p)) * g(p)`. Existing Mathlib Riemann–Lebesgue and weighted
Bochner-integral transport apply, with integrability supplied by the L² pairing.
That separate peer proof avoids constructing an n-fold tensor measure or invoking
the Scalar spectral-condition axiom. This observation is a plan for the consumer,
not a claim that the original axiom was already retired here.

## Controls and verification

The actual one-mode Fock vacuum has norm one; its constant coefficient cannot
tend to zero along a nontrivial filter. The actual one-particle vector with label
one also has norm one and is outside the vacuum line. Identity dynamics fixes
that vector and fails the one-particle mixing premise. These controls expose
both the positive-degree restriction and the necessary decay assumption.

Final targeted command:

```sh
LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FockWeakMixing
```

The recorded runner also supplies the explicit worker/investigation identity
and removes `PHYSPROOF_SESSION_ID` from the build environment. Build04 passed
**8276 jobs**, exit 0, with **878 unchanged Lean/config input hashes**, no owned
warnings, and **11 strict pure-kernel guards**. The printed main theorem closure
contains only `propext`, `Classical.choice`, and `Quot.sound`.
Uncompressed final wrapper-log SHA256:
`bf8ab354445d28d738d44a10bf5fca0e15785b448e20451da49926928bf0a45a`.
See `build04.json`, `build04-inputs.json`, and `build04.log.gz`.

All four attempts and their logs are preserved. Build01 checked the coefficient
and completion lemmas but exposed two final rewrite problems. Build02 checked the
main theorem but exposed a filter-inference issue in a negative control. Build03
passed with one style warning; build04 removed that warning. No build used new
axioms, admissions, or a weakened conclusion.

The independent physics reviewer read the whole frozen source and rehashed the
source/log, confirming the final receipt and all substantive arguments without
editing or duplicating the build. See `independent-review.json`.

Scoped scanners used an exact owned-source copy and `--root`, leaving canonical
reports untouched. Conditional-form, axiom-discharge, exfalso/vacuity, and
witness-degeneracy scans found no owned issues. The unused-hypothesis scanner
reported two low-confidence textual findings: `hC`, used by `positivity` and
`nlinarith`, and `hm`, used by `omega` to exclude degree zero. The source and
controls establish their mathematical use; both findings and dispositions are
preserved in `scans.json`. The degenerate scanner ran in corpus mode without the
global registry; its missing-registry flag is retained, not presented as a global
registry audit. `git diff --check` passed.

This is a source-bound local wrapper check using a private COW cache plus strict
Lean axiom guards and independent source review. It is not an independent clean
kernel replay, a full integration build, canonical landing, or publication.
Normal Git hooks and signing ran. The source commit hook reported ordinary
catalogue drift; this worker did not regenerate or stage the integrator-owned
`.sorry-db`. Gemini/Claude scopes and the existing Scalar claim remain preserved.

## Reflection and handoff

The useful change in approach was to use spatial coefficient decay instead of
building positivity or spectral support on every particle sector. Contraction
recursion already exposes the exact finite products needed, so the existing
Fock algebra and dense-span result suffice. The boundary remains explicit:
weak mixing is an analytic hypothesis in this reusable theorem and must be
proved for the actual spatial phase before the Scalar axiom can be retired.

The consumer can merge the fixed source checkpoint, retain the exact indexed
API, instantiate `l = atTop` on real spatial translations, and discharge mixing
with the separate weighted phase result. The eleven-retirement source checkpoint
is independent and must remain separately reviewable. Submission is not landing.
