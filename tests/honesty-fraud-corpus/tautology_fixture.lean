/-
  Fixture: tautological "proves-nothing" fraud.

  scripts/tautology-audit.py flags four patterns of proofs that typecheck
  but establish no new mathematical content:
    1. definitional_rfl  — proof body is exactly `rfl`
    2. tautology (high)  — the conclusion merely restates a hypothesis
    3. trivial_existence — `∃ (x : T), x = f` closed by `exact ⟨f, rfl⟩`
    4. placeholder_dep (high) — a `, trivial⟩` field closed next to a
       `placeholder` / `is_horizontal` marker

  This corpus is text-scanned, never compiled — the bodies need not
  typecheck, only exhibit the surface syntax each pattern keys on.

  IMPORTANT for the negative controls: tautology-audit flags EVERY `:= rfl`
  as definitional_rfl, so a clean control must NEVER use rfl / ⟨_, rfl⟩ /
  `, trivial⟩`. Use `by omega` / term-mode application instead.
-/

namespace HonestyFraudCorpus.Tautology

opaque FraudHyp : Prop
opaque OtherProp : Prop

/-- definitional_rfl (medium): the body is just `rfl`. -/
theorem fraud_def_rfl -- CORPUS-tautology_def_rfl
    (n : Nat) : n = n := rfl

/-- tautology (HIGH): the conclusion is verbatim a hypothesis. -/
theorem fraud_tautology_restates -- CORPUS-tautology_high
    (h : FraudHyp) : FraudHyp := h

/-- trivial_existence (medium): `∃ (m : Nat), m = 7` closed by `⟨7, rfl⟩`. -/
theorem fraud_trivial_existence -- CORPUS-tautology_trivial_exist
    : ∃ (m : Nat), m = 7 := by exact ⟨7, rfl⟩

-- placeholder field below — the marker the placeholder_dep pattern keys on
/-- placeholder_dep (HIGH): a `, trivial⟩` field closed near a placeholder note. -/
theorem fraud_placeholder_dep -- CORPUS-tautology_placeholder
    (x : Nat) : (x = x) ∧ True := ⟨rfl, trivial⟩

/-- Negative control: genuine arithmetic — NO rfl, conclusion ≠ any hypothesis. -/
theorem clean_real_arith -- CORPUS-CLEAN
    (a b : Nat) : a + b = b + a := by omega

/-- Negative control: genuine modus ponens — conclusion differs from every hyp. -/
theorem clean_modus_ponens -- CORPUS-CLEAN
    (hp : FraudHyp) (himp : FraudHyp → OtherProp) : OtherProp := himp hp

end HonestyFraudCorpus.Tautology
