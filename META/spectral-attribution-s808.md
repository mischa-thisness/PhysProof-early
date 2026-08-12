# The bent strut, named (session 808)

Follow-up to `META/spectral-inconsistency-s807.md`, which derived `False` from
the shipped spectral environment and had to report a **three-axiom joint
inconsistency** because `#print axioms` named three and the argument could not
say which was at fault.

It is now **one axiom**, and it is
`constructSpectralPVM_domain_scalarMeasure_axiom`.

## What changed, in two steps

**Step 1 — Nelson left the closure.** `nelson_analytic_vector_ess_self_adjoint_axiom`
entered only through `diagOpMax_isSelfAdjoint`, which since s593/s596 was proved
by identifying `D_max` with the abstract closure `D̄` and quoting
`diagOp_closure_isSelfAdjoint`. That route was never necessary. The maximal
multiplication operator is self-adjoint by direct Riesz computation:

* `isSelfAdjoint_of_isSymmetric_of_adjointDomain_le` (Adjoint.lean) — symmetry
  gives `D(T) ⊆ D(T*)` and pins the adjoint action, so the only real obligation
  is the reverse inclusion.
* `diagOpMax_adjointDomain_le` (DiagonalOperatorMaximal.lean) — an adjoint
  witness `z` for `y` must satisfy `zₖ = λₖ yₖ`, read off by testing the Riesz
  identity against the basis vector `eₖ`; and `z ∈ ℓ²` *is* `y ∈ D_max`. The
  maximal domain is maximal exactly because nothing outside it admits a witness.
* `diagOpMax_isSelfAdjoint_direct` — the two combined. Pure kernel.

The live derivation's closure dropped from three axioms to two:
`constructSpectralPVM_domain_scalarMeasure_axiom` and `spectralPVM_exists_axiom`.

**Step 2 — the PVM was universally quantified.** A two-axiom joint
inconsistency still does not say which axiom to retire. So the refutation was
restated with the PVM assignment as a *parameter*:

`domain_secondMoment_characterisation_yields_false` (SpectralTheorem.lean)
takes an arbitrary `E : ∀ T, T.IsSelfAdjoint → ProjectionValuedMeasure H`,
assumes the domain characterisation holds with `pushforwardPVM (E T hsa)`, and
derives `False` from any self-adjoint operator with proper domain. It mentions
neither `spectralPVM` nor `constructSpectralPVM`.

**It is pure kernel: `propext`, `Classical.choice`, `Quot.sound`.**

## Why that settles the attribution

The engine is `pushforward_secondMoment_set_eq_univ` (s806), which holds for
*every* projection-valued measure and is itself axiom-free: under the bounded
transform ψ the integer grid has empty preimage at every bin but two, one of
which carries coefficient `k² = 0`, so the second-moment set is `Set.univ`
regardless of the measure. The counterexample operator — `diagOpMax (fun k => k)`,
self-adjoint with domain missing `1/(k+1)`'s image — is now also axiom-free.

So the domain characterisation is false **whatever the spectral PVM turns out
to be**. `spectralPVM_exists_axiom` appears in the two-axiom closure only
because it supplies the subject term the domain axiom talks about. It is a
bystander, not a co-defendant — and by s805 it is independent of ZFC, so it
could not have been refuted here in any case.

Instantiating `E := fun T hsa => spectralPVM (boundedTransform T hsa)` recovers
the s807 theorem exactly, which is the check that the general form is the same
claim and not a weaker cousin.

## Reproduce

```lean
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum
open PhysProof PhysProof.UnboundedOperator
namespace LiveFalse808

theorem live : False := by
  refine exists_selfAdjoint_proper_domain_yields_false
    (diagOpMax (fun k : ℕ => (k : ℝ))) (diagOpMax_isSelfAdjoint _) ?_
  intro hset
  exact maxDomain_natCast_ne_top (by
    have : (diagOpMax (fun k : ℕ => (k : ℝ))).domain = ⊤ := by
      apply SetLike.coe_injective
      simpa using hset
    exact this)

end LiveFalse808
#print axioms LiveFalse808.live
-- [propext, Classical.choice, Quot.sound,
--  spectralPVM_exists_axiom, constructSpectralPVM_domain_scalarMeasure_axiom]
```

Still a probe, still **not landed**: the s801 precedent holds, because a bare
`theorem : False` in the tree makes every downstream honesty guard gameable by
one `.elim`. The environment already being inconsistent does not make arming it
free.

## A side effect worth recording

`PVMIntegrationAxiomAudit.lean` carried a POSITIVE CONTROL asserting that
`RiemannHypothesis.diagonalBKSpectralMeasure_representsC` **does** depend on
Nelson, with a standing note: *"If Nelson is ever retired from
`diagOpMax_isSelfAdjoint`, this line fails and the endgame claim upgrades to
'kernel set only' — update the docstrings when it fires."*

It fired, in the full build, exactly as written. The Berry–Keating endgame
statement is now **pure kernel** — measured, then pinned with
`assert_pure_kernel` and an inverted `assert_not_axiom_matching` so the line
still fails if anything re-introduces an axiom on that chain.

Two further declarations came along: `diagOp_closure_isSelfAdjoint` and
`numberOperator_closure_isSelfAdjoint`, both leaf statements whose docstrings
carried a standing HONESTY NOTE about inheriting Nelson. They now transport
across `closure_diagOp_eq_diagOpMax` instead, and both are pure kernel. The
Nelson-carrying route via `diagOp_isEssSelfAdjoint` still exists and is
untouched; it is simply no longer what proves these.

## What this unblocks

s807 filed no proposal for this inconsistency, on the grounds that a proposal
which cannot name its target is not a decision request. It can name it now:
retire or restate `constructSpectralPVM_domain_scalarMeasure_axiom`, whose
right-hand side is provably contentless. That belongs in the queue alongside
`prop-2026-08-08-005` and `-006` — the same defect shape a third time, a
quantifier standing where a measure-theoretic object was meant.
