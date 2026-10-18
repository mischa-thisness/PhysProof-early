# Minlos nuclear concentration port

Owner: Codex Minlos concentration worker. Investigation:
`axiom-minlos-concentration-2026-10-18`. This is an unassigned worker lane,
with `LAKE_NO_EMIT=1`; Gemini's session 977 retains integration authority.

## Mathematical scope

`PhysProof/Analysis/Measure/MinlosConcentration.lean` ports the nuclear
concentration argument needed to remove `minlos_extension_axiom`. It proves
a uniform probability bound for violations of a Hilbertian seminorm bound
on the countable rational span of an arbitrary sequence. Its assumptions
are a probability measure on coordinate functions, the joint characteristic
function identities, continuity and normalization of that characteristic
function, and the existing generating sequence of Hilbertian seminorms
with consecutive Hilbert-Schmidt embeddings.

The proof obtains a quadratic characteristic-function bound from continuity,
constructs finite orthonormal families modulo the seminorm kernel, applies
finite-dimensional Gaussian averaging and the Hilbert-Schmidt estimate,
and then passes to the countable union. Neither a measure on the continuous
dual nor the Minlos extension conclusion is assumed. No stronger nuclearity
premise or admitted intermediate theorem is added.

The public headline statements are `PhysProof.nuclear_cylindrical_concentration`
and `PhysProof.minlos_concentration`. Their mathematical assumptions and
conclusions are retained from the pinned source; `PhysProof` namespace and
imports adapt them to the repository's existing definitions.

## Provenance and license

Primary source: [Michael R. Douglas's bochner repository](https://github.com/mrdouglasny/bochner),
commit `58405ecd328cf8383a1c0b53d37605fe61a0b3f6`,
[`Minlos/MinlosConcentration.lean`](https://github.com/mrdouglasny/bochner/blob/58405ecd328cf8383a1c0b53d37605fe61a0b3f6/Minlos/MinlosConcentration.lean).
The source file's SHA-256 is
`4ecd676ca5e6725d31415307da80c9e5b0e5184a64e4f39205797e6379b9f69f`.

The original copyright and Apache-2.0 attribution are preserved in the port,
with a changed-file notice. The exact upstream license is included as
`LICENSE.bochner` in this directory, with SHA-256
`8ebdd6164d5245aba45342f898b1a9f1c1509246a22fdf3002a66bbbe5d70089`.
The exact-reference raw `NOTICE` URL returned HTTP 404 on 2026-10-18.
The upstream toolchain is Lean `v4.33.0-rc1`; this port keeps PhysProof's
Lean and Mathlib pin at `v4.30.0-rc1`.

## Dependencies and boundaries

The fresh worker branch began at `738ac9695d006856147b3abe485aed8c36e7ecd3`
from fetched `origin/main` in a managed worktree. The parent assembly worker's
fixed predecessor `eb766033457c5648df1e812f4d7879d916f0c0d4` was merged
without rewriting history. That change extracts existing definitions into
`CylindricalBasic.lean` to prevent a circular import in the final Minlos proof.
The sibling `MinlosSupport.lean` supplies Gaussian integration and seminorm
polarization results; its checked, pushed predecessor
`14c93c0a911a7da884b13d88e272f16285d0fa39` was also merged without rewriting
history. The parent owns continuous-dual projection and final
assembly, including retirement of the old axiom declaration.

Only the concentration source and this evidence directory belong to this
worker's claim. The canonical checkout, active session, other claims, root
module, generated reports and publication remain with the designated integrator.

## Validation

The first targeted wrapper build passed on Lean/Mathlib `v4.30.0-rc1`:

```text
bash scripts/lake-build.sh PhysProof.Analysis.Measure.MinlosConcentration
Built PhysProof.Analysis.Measure.MinlosConcentration (12s)
'PhysProof.nuclear_cylindrical_concentration' depends on axioms: [propext, choice, Quot.sound]
'PhysProof.minlos_concentration' depends on axioms: [propext, choice, Quot.sound]
Build completed successfully (3471 jobs).
```

The command ran with explicit worker/investigation identity,
`LAKE_NO_EMIT=1`, no session assignment, and a private copy-on-write `.lake`
cache. Compilation began only after the canonical replay process exited.
This does not assert a verdict for that unrelated canonical replay.

Both headline declarations passed `assert_no_sorry` and
`assert_pure_kernel`; `#check` output confirms their elaborated types.
The only transitive axioms are Lean's three standard classical axioms.
No proof body or theorem statement needed alteration from the pinned source.
`statement-comparison.json` records matching headline declaration text,
and `upstream/MinlosConcentration.lean.txt` preserves the exact source.

`build-01.log` and its `.exit`/`.target` sidecars retain the complete wrapper
output. `build-01-input.json` and `validation.json` identify source,
toolchain, dependency and artifact hashes. The source remained fixed
throughout the build. The port has 18 non-fatal style warnings inherited
from the upstream proof text; no linter was disabled to conceal them.

This worker result establishes local compilation and transitive axiom
closure for the concentration layer. Full project validation, a fresh
kernel replay, final Minlos assembly, removal of the old axiom, main
integration, hosted CI and publication remain separate steps.
