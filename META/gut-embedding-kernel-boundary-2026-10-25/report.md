# A concrete obstruction to the current GUT commuting square

The two existing Standard Model maps have incompatible kernels. The new
`GUTEmbeddingKernelBoundary.lean` proves this with a named element of the actual
product group, then proves that **no injective SU(5) homomorphism into any group**
can complete the current square with any Pati–Salam homomorphism. The actual
Clifford Spin(10) carrier is an explicit specialization. This is a proved boundary
on the proposed strengthening, not a retirement or a refutation of the retained
bare-hom axioms.

Let `ω = exp(2πi/3)` and `x = (ω I₃, I₂, ω)`. Mathlib's primitive-root theorem
provides `ω³ = 1`, unit norm and `ω ≠ 1`. The unchanged source definitions give

| Map | Evaluation on `x` |
|---|---|
| `inclSM_PS` | `(diag(ω⁻¹ω I₃, ω³), I₂, diag(ω³, ω⁻³)) = 1` |
| `inclSM` | `diag(ω⁻²ω I₃, ω³ I₂) = diag(ω⁻¹ I₃, I₂) ≠ 1` |

If `f.comp inclSM = g.comp inclSM_PS`, evaluation at `x` gives
`f (inclSM x) = f 1`. Injectivity of `f` contradicts the second row. The proof
does not use the retained commuting-square axiom, either inclusion axiom, or
their consequences. `Spin10Model` is absent from the 34-module PhysProof import
closure. Other imported modules contain unrelated assumptions; every named
result here is separately certified with standard-only guards.

The source also proves `x ≠ 1`, failed kernel containment, a concrete identity-leg
negative control, and a trivial-leg positive control. The latter matters: both
constant homomorphisms do complete the bare square. The present result does not
claim that the current bare-hom axioms alone are inconsistent.

## Why the intended retirement must wait for compatibility repair

The independently submitted faithful lift is fixed at
`95b55fbb8d5efc62c81a9f35ec93e05341f1917e`. It supplies the intended native
SU(5) → actual Spin(10) embedding, with continuity and the realification
projection. It is not an imported dependency of this boundary proof.

At this task's canonical base, `SU5` is the native matrix group
(`GeorgiGlashow.lean:160`) and `Spin10` is definitionally `EuclideanSpin.Spin 10`
(`Spin10Model.lean:151`). The original `inclSU5_Spin10 : SU5 →* Spin10`
therefore has the right carriers. However, installing an injective value while
retaining the exact current commuting-square axiom would make the environment
inconsistent by the new theorem.

RQ-2 in `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md:220` asks for
the bundled subtype `{f : SU5 →* Spin10 // Function.Injective f}`, with the old
hom name as its first projection. It also explicitly requires a joint-model probe
with the Pati–Salam diagonal-sign kernel and commuting square before landing.
This proof finds a concrete failure of that gate. A separate unused injectivity
lemma would not satisfy the stated bundling requirement.

No existing sign convention, public type, registry, axiom, root import or foreign
file was changed. The PS convention and commuting-square specification need
review together before any strengthening is installed. A corrected kernel
condition by itself would still not prove the full square.

## Reproduction and validation

Task `gut-embedding-kernel-boundary-2026-10-25`, worker session **1015**. The
managed worktree is `/home/mischa/.codex/worktrees/gut-embedding-kernel-boundary/PhysProof`,
branch `codex/gut-embedding-kernel-boundary-2026-10-25`, based on freshly fetched
`origin/main` at `f236ed9893e58eed326d2c2f0e7febf7f5b37034`. The only claimed
paths are the new leaf and this META directory. Managed creation completed and
registered after a delay; no fallback or duplicate checkout was created.

The final 165-line source has SHA-256
`602bfe8c2504abfdfa32bc6564dab7e0d795b805d22c4368e6807369f7c3ebc3`.
All **2,279** pre-existing tracked Lean files, including **966** under
`PhysProof/`, retain their baseline hashes. The foreign-owned GUT predecessors
were read from this fixed checkout and preserved.

With explicit worker identity, `PHYSPROOF_SESSION_ID=1015`, `LAKE_NO_EMIT=1`,
`LEAN_NUM_THREADS=2` and a private writable reflink cache:

```text
bash scripts/lake-build.sh PhysProof.Physics.GUT.GUTEmbeddingKernelBoundary
Built PhysProof.Physics.GUT.GUTEmbeddingKernelBoundary (16s)
Build completed successfully (8297 jobs).
```

All **10** strict guards passed. Four complete axiom prints contain only
`propext`, `Classical.choice` and `Quot.sound`. There are zero warnings in the
new leaf; the cached dependencies replayed 589 inherited warnings. Eight bounded
source scanners returned zero findings. Their one-file corpus and registry /
external-symbol limitations are recorded in `validation.json` and `scans.json`.

Attempt 1 proved the phase, PS evaluation and exact SU5 matrix but needed explicit
beta reduction before rewriting a projection. Attempt 2 needed an explicit
`Fin 2` summand for entry extraction. Attempt 3 passed the final unchanged source.
Every attempted source and complete build log is retained privately with hashes
in `validation.json`; compact actual diagnostics and complete axiom outputs are
tracked here. No checks were skipped or bypassed. This is a targeted local build,
not a full integration build, independent kernel replay or publication receipt.

In plain language: two routes on a map disagree about which starting points are
the same place. A faithful final leg cannot erase that disagreement. Confidence
95/100: the analogy captures the kernel obstruction, but the mathematical objects
are homomorphisms and equality classes rather than geographical routes.
