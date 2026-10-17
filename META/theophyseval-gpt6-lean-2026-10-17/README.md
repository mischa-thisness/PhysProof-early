# TheoPhysEval Lean verification by GPT-6-Astra

GPT-6-Astra, running through Codex, proved the public A3a thermostat answer
from the finite-particle B1 differential equations and the two initial scalar
data. The result is `alpha(2) = 7/19`, with an exact rational decimal bracket.
The module also records A11a's curvature-domain inconsistency and checks its
numerical branch under an explicitly broader real-coefficient interpretation.

The code is `PhysProof/Validation/TheoPhysEvalGPT6Test.lean`, namespace
`PhysProof.TheoPhysEvalGPT6`. It adds 30 theorems, each guarded by both
`assert_no_sorry` and `assert_pure_kernel`. The wrapper build succeeds with
3290 dependency jobs. The principal printed axiom closures contain only
`propext`, `Classical.choice`, and `Quot.sound`.

## Reproduction and ownership

- Base: `5dd1fec875bca46e4a78c1936f4999d69168072e` from fetched `origin/main`.
- Worker branch: `codex/theophyseval-gpt6-lean-2026-10-17`.
- Source commit: `364407774e2064677abe243ed54a2f669faf33ff`.
- Worktree: `/home/mischa/.codex/worktrees/theophyseval-gpt6-lean/PhysProof`.
- Claim: `theophyseval-gpt6-lean-2026-10-17`, covering this receipt directory
  and the single Lean source file.
- No session was assigned. All builds used `LAKE_NO_EMIT=1`, with no global
  lifecycle, canonical registry regeneration, main update, or publication.
- The `.lake` directory is a private copy-on-write copy, not a shared writable
  symlink. Normal Git hooks and signing remained enabled; the source commit's
  signature verifies. The pre-commit catalogue warning was retained: canonical
  `.sorry-db` reconciliation belongs to integration.

Run from that worktree, using the repository-pinned toolchain:

```sh
PHYSPROOF_AGENT='Codex GPT-6-Astra Lean worker' \
PHYSPROOF_INVESTIGATION_ID=theophyseval-gpt6-lean-2026-10-17 \
PHYSPROOF_COORDINATION_ROLE=worker LAKE_NO_EMIT=1 LAKE_QUIET=1 \
bash scripts/lake-build.sh PhysProof.Validation.TheoPhysEvalGPT6Test
```

`build-receipt.json` records the source commit, source SHA-256 and Git blob,
public PDF hash, toolchain, command, results and limits. `guard-build.log`
contains the actual guarded elaboration. `committed-source-build.log` is the
subsequent Lake source-graph/cache check at the signed source commit. Lake's
word “Replayed” in that log means replayed cached diagnostics. It is not a
fresh `lean4checker` kernel replay. No independent kernel replay was run here.

## What A3a proves

For fixed inverse masses `w`, a finite set of particles and three momentum
components, define `Q = sum w (x²+y²+z²)`, `S = sum w x y`, `Y = sum w y²`,
`alpha = -gamma S/Q`, and `beta = gamma²Y/Q`.

`particle_thermostat_reduction` differentiates the finite sums under the
component B1 equations. It proves `Q' = 0`, `alpha' = beta - 2 alpha²`, and
`beta' = -2 alpha beta`. These are derived consequences of the component
equations; none is an assumed conclusion. Nonzero `Q` is an explicit premise.

With `b = C1 + 2 C0²` and `D = 1 + 2 C0 t + b t²`, the rational functions
`alpha = (C0+b t)/D` and `beta = b/D` satisfy both scalar equations and the
initial data. Completing the square proves `D > 0` for every real time when
`C1+C0² > 0`, including the supplied values. The denominator is also proved to
be the initial-norm-normalized squared norm of the unnormalized shear path.

`thermostat_solution_unique` uses Mathlib's Grönwall theorem. The polynomial
vector field is smooth and locally Lipschitz. The two continuous trajectory
images on a compact interval lie in one compact ball, where one Lipschitz
constant applies. Thus equal initial data force equal trajectories, without
an unjustified global Lipschitz assumption on a quadratic vector field.

`a3a_particle_answer` composes that uniqueness result with the finite-particle
reduction. Its premises are exactly a finite three-dimensional B1 flow with
nonzero norm throughout `[0,2]`, `alpha(0)=3/4`, and `alpha'(0)=1/4`; its
conclusion is `alpha(2)=7/19`. Endpoints use ordinary `HasDerivAt` derivatives.
The formal statement does not prove existence of a physical flow.

The concrete initial state with unit mass, momentum `(-3,1,sqrt 12)` and
`gamma=11/2` gives `Q=22`, `alpha=3/4`, and the derived initial rate `1/4`.
This checks that the initial moment requirements are physically nondegenerate.
It does not supply a whole-flow existence theorem.

Two negative controls are proved: a frozen thermostat equal to `3/4` cannot
have the given initial derivative, and its constant value is not the time-two
answer. They reject a tempting frozen-alpha splitting shortcut.

## What A11a proves

Appendix A.11.a declares `k,ktilde` in `{-1,0,1}` but then supplies `k=3` and
`ktilde=2`. `a11a_domain_mismatch` proves that both values violate the stated
domain. The mismatch remains explicit; it is not repaired by silently changing
the prompt's geometry convention.

For arbitrary real curvature coefficients, define the scalar equations

```text
V - 2 ktilde/R² + VBH/(R²)² = 0
2 k/L² = V - VBH/(R²)²
```

with both squared radii nonzero. For the supplied values,
`R²=(8+2 sqrt 13)/3` and `L²=3 R²/((3/4)R²-2)` are positive and satisfy those
equations. The other quadratic root has positive `R²` but negative `L²`, so
it fails the requested positivity condition. This is a conditional algebraic
certificate. The module does not derive the equations from an Einstein–matter
action, compute scalar-potential derivatives, or claim the original discrete
domain admits the supplied numerical coefficients.

## Iteration and evidence limits

Early compilation failures were ordinary proof API failures and were repaired:

1. The first build exposed function-addition simplification and `convert`
   branches that had already closed definitionally. The numerator derivative
   was changed to `HasDerivAt.const_add`, and redundant branches were removed.
2. The next build exposed an unreduced `id t` in a polynomial identity. An
   explicit `simp only [id_eq]` closed that definitional mismatch.
3. The first curvature certificate call omitted explicit scalar arguments.
   Those arguments were supplied. The initial scalar-equation predicate was
   also strengthened to require nonzero squared radii, preventing Lean's
   totalized division from admitting zero-radius algebraic artifacts.

Successful builds then checked the final finite-particle implication,
uniqueness theorem, curvature domain and positivity claims, and all 60
transitive guards. No statement was weakened to obtain a passing build.

This is a tool-assisted, public-problem local verification. No official
answer key or grader was read by this worker. It is not a blinded benchmark
score, a full TheoPhysEval run, an empirical measurement, or an independent
verification of the benchmark's reported aggregate model scores.

For integration, add `import PhysProof.Validation.TheoPhysEvalGPT6Test` to
the root import file, reconcile canonical generated reports, and run the
combined full wrapper build and the integration owner's required checks.
The worker makes no main-integration or publication claim.

In plain language, this proof is a checked chain from the thermostat's motion
rules to its future setting. It also checks that two candidate geometric sizes
obey the stated scalar formulas while keeping a defect in the input convention
visible. Analogy confidence: 90/100; the chain analogy omits the precise
differentiability, domain, and existence distinctions described above.

## Follow-up: explicit global flow, 2026-10-17

The original report above records source commit `364407774e2064677abe243ed54a2f669faf33ff`.
The subsequent [flow follow-up](FLOW-FOLLOWUP.md) supplies a concrete global
one-particle trajectory satisfying every dynamic premise simultaneously.
It resolves the whole-flow witness limitation for that specific trajectory,
preserves every original theorem statement, and raises the module inventory to
38 theorems with 76 guards. The original receipt is preserved; the newer
source is bound by `flow-build-receipt.json`.
