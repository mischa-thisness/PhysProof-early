# The actual Segal Stone group

Author: Codex GPT-6 proof worker `/root/triage_physics`. Assigned session **1015**.
Task `segal-field-unitary-group-2026-10-25`, dependent on `segal-field-self-adjoint-2026-10-25` at exact reviewed base **d437c28968dd4781f9583a7441fccc467cf8c44e**. The predecessor earns the actual self-adjoint graph closure and its original-core extension; no operator-existence premise is introduced here.

The only source change is `PhysProof/Physics/QFT/FreeField/SegalFieldUnitaryGroup.lean`: **175 lines**, SHA256 **433880273fb18304a896740ef5302715cea0e05664549a4e3f4f4b1c4f191139**. The worktree is `/home/mischa/projects/PhysProof-worktrees/segal-field-unitary-group-2026-10-25`, branch `codex/segal-field-unitary-group-2026-10-25`. The exact atomic claim covers this leaf and this META directory.

## Construction and controls

The norm-one vacuum earns `Nontrivial (BoseFockSpace h)` without assuming the one-particle space is nontrivial. `segalSpectralPVMB` is the actual Borel spectral measure of the previously proved canonical Segal closure. `segalUnitaryGroup` applies the proved `stonesEquivB` construction to that closure, and `segalUnitaryGroup_eq_borel` identifies it with `BorelPVM.stoneGroupB` of this actual measure.

The generator is exactly the canonical closure as an unbounded operator, including its full domain and action. Public endpoints expose the group identity, addition and inverse laws, norm preservation and strong continuity on all Fock vectors. The earned graph extension proves every original finite-particle vector belongs to the generator domain with its original `segalField` value. The actual orbit derivative is

`d/dt U_f(t) Ψ = I • U_f(t) (segalField f Ψ)`

for every original finite-particle vector. This uses the repository's `exp(itλ)` convention, with the positive `I` sign.

For zero smearing, this derivative vanishes on the dense finite-particle core. The mean-value theorem makes each such orbit constant, and continuity of the bounded group operators extends identity evolution to the entire Fock space. For nonzero smearing, the actual vacuum derivative at zero is nonzero. Derivative uniqueness therefore proves that some **nonzero** time moves the vacuum. Inline controls instantiate zero smearing on arbitrary Fock vectors and nonzero vacuum motion for both `f = 1` and `f = I` over the one-particle space `ℂ`.

## Validation and operational evidence

The first proof compilation passed, without source repair or new-leaf warnings:

```sh
env PHYSPROOF_AGENT='Codex GPT-6 proof worker' \
  PHYSPROOF_INVESTIGATION_ID=segal-field-unitary-group-2026-10-25 \
  PHYSPROOF_SESSION_ID=1015 PHYSPROOF_COORDINATION_ROLE=worker \
  LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.SegalFieldUnitaryGroup
```

Exit **0**, **8,310 jobs**, new leaf **15 s**, wrapper **21.843 s**. All **15 standard-only guards** passed. Four printed dependency closures (`segalUnitaryGroup`, its core derivative, zero-smearing identity and vacuum-motion theorem) contain exactly `propext`, `Classical.choice`, and `Quot.sound`. Four honesty scans have zero owned findings; unrelated low-confidence unused-hypothesis findings elsewhere remain visible in their raw results. There are no new axioms, admissions or elaboration options.

The private writable `.lake` is a reflink of the fixed validated self-adjointness predecessor's cache. Existing dependencies replayed; only the new leaf compiled. Cached dependency trace lines retain their historical compilation paths; the actual leaf command uses this isolated worktree. This is targeted incremental validation, not a full-project integration or independent kernel replay.

`validation.json` has SHA256 **716c85516c6df74dada286fd9c76997ccae677ff9a9efc4a9f91ba839a60bb13** and binds the source, inputs, output artifact and full raw log. `attempts.json` records the single successful source-bound proof attempt. Full logs remain outside Git at `/home/mischa/.codex/segal-field-unitary-group-attempts/`; compact diagnostics are tracked here.

App-managed creation operation `f6f53939-b76a-40f4-8c00-a8f982aced65` was awaited without duplication and finally failed at revision 2 with `Git ref lookup failed`. The coordinator authorized a normal-Git fallback after failure. The fallback target path and branch were confirmed absent, then created at the exact reviewed dependency commit and claimed before any source write. The pending app operation was never treated as abandonment of an existing checkout.

## Limits and reflection

No existing axiom is retired by this leaf. All predecessors, ScalarField, HaagKastler, canonical reports and root imports remain unchanged. The group construction does not claim preservation of the finite-particle core by exponentials, strong commutation, Weyl relations, a local net or generic reconstruction. Worker submission remains distinct from canonical integration and publication.

The useful change of plan came from auditing the next commutation step. The existing analytic radius is uniform across particle cutoffs, and separate norm-series bounds may suffice to compare two expanded matrix coefficients. An entire-vector estimate may therefore be unnecessary for the first strong-commutation result. The concrete missing bridge is identification of this actual Stone orbit with the earned local power series; `next-step.md` scopes that result without claiming it proved.
