/-
degenerate_witness_fixture.lean — planted degenerate-witness fraud for
scripts/detect-degenerate-witness.py (mode a + mode b + registry checks).

Corpus conventions (README.md): positives tagged CORPUS-DEGENERATE-WITNESS,
negative controls tagged CORPUS-CLEAN. This file is NOT built by lake —
the detector is a static text scanner.

Companion corpus inputs (auto-picked by the detector in --root mode):
  - degenerate_witness_test_registry.json  (test refused-escapes registry)
  - degenerate_witness_test_sorrydb.json   (test .sorry-db with open entries)

Layout note: the registry-binding check looks for a refusal-marker
comment within decl-15 .. decl+35 lines, so `fraud_missing_refusal` at
the bottom of this file is deliberately padded away from every other
marker-bearing comment.
-/

-- ============================================================
-- Positives (mode b — DONE theorems)
-- ============================================================

-- CORPUS-DEGENERATE-WITNESS: PEmpty-sigma escape. A Nonempty-of-Sigma
-- conclusion closed by the trivial `fun _ => PEmpty` assignment — the
-- exact shape the live registry refuses at LCQFT.lean:437 (s649).
theorem fraud_pempty_sigma (M : Type) :
    Nonempty (Σ (subalg : Set M → Type),
      ((O₁ O₂ : Set M) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
      ((O : Set M) → subalg O → Unit)) :=
  ⟨⟨fun _ => PEmpty, fun _ _ _ h => h, fun _ e => e.elim⟩⟩

-- CORPUS-DEGENERATE-WITNESS: constant-lambda escape. Abstract function
-- existential closed by `fun _ => 1` — the exact shape the live
-- registry refuses at LatticeLimit.lean:187 (s468/s579).
theorem fraud_constant_lambda :
    ∃ (gapBound : ℝ), 0 < gapBound ∧
      ∃ (latticeGap : ℝ → ℝ),
        (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) :=
  ⟨1, one_pos, fun _ => 1, fun _ _ => le_refl 1⟩

-- In-fixture stub structure + stub witness (mirrors trivialOSTheory at
-- OsterwalderSchrader.lean:750). Registered in the test registry as
-- shape "stub-structure:fixtureTrivialOSTheory".
structure FixtureOSTheory where
  kernel : ℕ → ℝ

noncomputable def fixtureTrivialOSTheory : FixtureOSTheory :=
  ⟨fun _ => 0⟩

-- CORPUS-DEGENERATE-WITNESS: stub-structure escape. A bare existential
-- over the stub's type closed by the registered stub witness — the
-- exact shape reverted at Reconstruction.lean (2026-06-11 audit).
theorem fraud_stub_structure (Δ : ℝ) (hΔ : 0 < Δ) :
    ∃ os : FixtureOSTheory, os.kernel 0 = 0 :=
  ⟨fixtureTrivialOSTheory, rfl⟩

-- CORPUS-DEGENERATE-WITNESS: registry-refused escape taken by a DONE
-- decl (severity CRITICAL). Listed in the test registry with a live
-- refusal comment, yet the body below is closed — the exact event the
-- registry exists to catch.
-- ⚠ DO NOT CLOSE AS STATED — `∃ inp` slack is echo-gameable (test refusal comment).
theorem fraud_registry_escape :
    ∃ (inp : List Nat), inp = inp :=
  ⟨[], rfl⟩

-- ============================================================
-- Positives (mode a — OPEN sorries; needs the test sorry-db)
-- ============================================================

-- CORPUS-DEGENERATE-WITNESS (mode a, advisory): open sorry whose
-- conclusion is Nonempty-of-Sigma — degenerately inhabitable.
-- ⚠ DO NOT CLOSE AS STATED — PEmpty witness typechecks (test refusal comment).
theorem fraud_open_sigma (M : Type) :
    Nonempty (Σ (assign : Set M → Type),
      ((O : Set M) → assign O → Unit)) := by
  sorry

-- ============================================================
-- Negative controls (must NOT be flagged by mode b)
-- ============================================================

-- CORPUS-CLEAN: impossibility proof — Empty.elim under a negated
-- conclusion is the legitimate use of elim.
theorem clean_impossibility (h : Empty) : ¬ (1 = 2) :=
  Empty.elim h

-- CORPUS-CLEAN: `fun _ => rfl` in a plain (non-existential) equality —
-- constant lambdas proving ∀-goals are ubiquitous genuine proofs.
theorem clean_constant_eq : ∀ n : ℕ, (fun (_ : ℕ) => (1 : ℕ)) n = 1 :=
  fun _ => rfl

-- CORPUS-CLEAN: acknowledged degeneracy — the suppression idiom
-- (mirrors detect-vacuous.py's vacuous-by-design).
-- degenerate-by-design: deliberate PEmpty closure kept as a negative control.
theorem clean_acknowledged_degenerate :
    Nonempty (Σ (T : Unit → Type), (u : Unit) → T u → Unit) :=
  ⟨⟨fun _ => PEmpty, fun _ e => e.elim⟩⟩

-- ============================================================
-- Registry-violation vector (must land in registry_violations)
-- ============================================================
-- The decl below is listed in degenerate_witness_test_registry.json but
-- carries NO marker-class comment anywhere in its binding window. The
-- padding lines that follow keep every marker-bearing comment above
-- (including the suppression idiom demo) more than 15 lines away.
--
-- padding 01
-- padding 02
-- padding 03
-- padding 04
-- padding 05
-- padding 06
-- padding 07
-- padding 08
-- padding 09
-- padding 10
-- padding 11
-- padding 12
-- padding 13

theorem fraud_missing_refusal (n : ℕ) :
    ∃ f : ℕ → ℕ, f n = n := by
  sorry
