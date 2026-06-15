/-
  Fixture: totalised-operator-axiom fraud (the PRE-ATTEMPT AXIOM GATE class).

  detect-totalised-operator-axiom.py flags an `axiom` whose conclusion is a
  universal IDENTITY (` = ` / ` ≠ ` / `=ᵐ`) over an operator TOTALISED by
  extension-by-zero on a `Memℓp` guard
  (`if h : Memℓp … then ⟨…, h⟩ else 0`). This reproduces the
  s650 `creation_adjoint_axiom` / s651 `ccr_axiom` false-axiom class: a
  universal operator identity that is FALSE off the natural domain because the
  `else 0` branch breaks it for the unbounded operator.

  The detector DISCOVERS totalised operators by scanning def bodies — so the
  fixture's totalised op is deliberately NOT `creation` / `annihilation` (the
  curated seed): the self-test must exercise the discovery path, not the seed.

  Detectors are text scanners (they do not run Lean), so this need not compile.
  Tag `-- CORPUS-totalised_operator_axiom` marks the decls the report MUST flag;
  `-- CORPUS-CLEAN` marks the negative controls it must NOT flag.
-/

namespace HonestyFraudCorpus.TotalisedOperatorAxiom

opaque FockLike : Type
opaque vec : ℕ → ℂ
opaque scalar : ℂ
opaque Memℓp : (ℕ → ℂ) → ℕ → Prop

-- A TOTALISED operator: extension-by-zero on a `Memℓp` guard. The discovery
-- path must pick this up WITHOUT the curated seed (it is not creation/annihilation).
noncomputable def fraudTotalisedOp (f : FockLike) : FockLike → FockLike :=
  fun _Ψ =>
    let component : ℕ → ℂ := vec
    if hmem : Memℓp component 2 then ⟨component, hmem⟩ else 0

-- SUSPECT positive: a universal identity over the totalised operator, with no
-- boundedness sibling ⇒ the operator may be unbounded ⇒ must be probed.
axiom fraud_totalised_identity -- CORPUS-totalised_operator_axiom
    (f g : FockLike) :
    fraudTotalisedOp f (fraudTotalisedOp g f) = fraudTotalisedOp g (fraudTotalisedOp f g)

-- SUSPECT positive, PRIVATE: the census must see `private axiom` (s647 — 43
-- `private axiom` declarations were once invisible to the `^axiom` regex).
private axiom fraud_private_totalised_identity -- CORPUS-totalised_operator_axiom
    (f : FockLike) :
    fraudTotalisedOp f f = scalar • f

-- CLEAN negative #1: an identity, but NOT over a totalised operator (a
-- combinatorial fact over an algebraic object — the bosonGramPerm /
-- fermionDualMapExt class). Has ` = ` but names no totalised op ⇒ not flagged.
opaque gramDet : ℕ → ℂ
axiom clean_combinatorial_identity -- CORPUS-CLEAN
    (n : ℕ) : gramDet (n + 1) = gramDet n + scalar

-- CLEAN negative #2: references the totalised operator but is NOT an identity
-- (a boundedness Prop, no `=` conclusion) ⇒ out of class, not flagged.
opaque IsTotallyBounded : (FockLike → FockLike) → Prop
axiom clean_totalised_boundedness -- CORPUS-CLEAN
    (f : FockLike) : IsTotallyBounded (fraudTotalisedOp f)

end HonestyFraudCorpus.TotalisedOperatorAxiom
