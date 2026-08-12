# s807 — a three-axiom inconsistency on the spectral road, kernel-checked

> **SUPERSEDED IN PART (s808) — see `META/spectral-attribution-s808.md`.**
> The closure recorded below is three axioms. It is now **two**: Nelson left
> when `diagOpMax_isSelfAdjoint` was re-proved by direct Riesz computation
> instead of through the closure route. And the open question this note ends
> on — *which* axiom is at fault — is **answered**: the domain characterisation
> is refuted for every choice of spectral PVM by
> `domain_secondMoment_characterisation_yields_false`, which is pure kernel, so
> `spectralPVM_exists_axiom` is a bystander and the fault is
> `constructSpectralPVM_domain_scalarMeasure_axiom`.
>
> Everything below is left as written, including the three-axiom closure and
> the "which strut is bent is not settled" framing. It was accurate when
> measured, and the record of what a two-step narrowing looked like is worth
> more than a silently-corrected file.

Derived 2026-08-11. Kept in META/ rather than landed, following the s801
precedent: refutations ship in hypothesis form, and the live instantiation is
demonstrated in a probe so the tree never carries a bare `theorem : False`.

## The closure — this is the precise claim

```
'LiveFalse807.live' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.spectralPVM_exists_axiom,
 PhysProof.constructSpectralPVM_domain_scalarMeasure_axiom,
 nelson_analytic_vector_ess_self_adjoint_axiom]
```

No `sorryAx`. So what is established is that **these three axioms are jointly
inconsistent**, not that any one of them is false. That distinction is the
whole of the honesty here:

* `constructSpectralPVM_domain_scalarMeasure_axiom` is the one the argument
  implicates — `pushforward_secondMoment_set_eq_univ` (s806) shows its
  right-hand side is `Set.univ` for *every* PVM, so it asserts that every
  self-adjoint operator acts on all of the space, which `maxDomain_natCast_ne_top`
  (s807) refutes at `diagOpMax (fun k => k)`.
* `spectralPVM_exists_axiom` enters unavoidably, because `constructSpectralPVM`
  is *defined* as a pushforward of `spectralPVM`. Same contamination shape as
  `integralBounded` in s803/s804 — and note this axiom is separately graded as
  independent of ZFC (s805, `diagMass_tendsto_of_disjoint` + Ulam).
* `nelson_analytic_vector_ess_self_adjoint_axiom` enters through
  `diagOpMax_isSelfAdjoint`. It is a Layer-1 charter debt axiom, not suspected.
  A self-adjointness proof avoiding Nelson would narrow the closure to two.

## Reproduce

```lean
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum
open PhysProof PhysProof.UnboundedOperator
namespace LiveFalse807

/-- The live instantiation: `diagOpMax (fun k => k)` is self-adjoint with a
    proper domain, so the spectral axiom set is inconsistent in the shipped
    environment. Kept in a probe, NOT landed, per the s801 precedent. -/
theorem live : False := by
  refine exists_selfAdjoint_proper_domain_yields_false
    (diagOpMax (fun k : ℕ => (k : ℝ))) (diagOpMax_isSelfAdjoint _) ?_
  intro hset
  exact maxDomain_natCast_ne_top (by
    have : (diagOpMax (fun k : ℕ => (k : ℝ))).domain = ⊤ := by
      apply SetLike.coe_injective
      simpa using hset
    exact this)

end LiveFalse807
#print axioms LiveFalse807.live
```

## What is landed in-tree instead

* `SpectralTheorem.lean` § `SecondMomentCollapse` — the collapse (s806) plus
  `constructSpectralPVM_domain_scalarMeasure_axiom_yields_false` (hypothesis
  form) and `exists_selfAdjoint_proper_domain_yields_false` (public, discharges
  the axiom internally so downstream callers need not name it).
* `DiagonalOperatorMaximal.lean` — `domWitness`, `domWitness_memℓp`,
  `natMul_domWitness_not_memℓp`, `maxDomain_natCast_ne_top`,
  `diagOpMax_natCast_domain_ne_top`.

All axiom-free except where noted, all `assert_no_sorry` guarded.
