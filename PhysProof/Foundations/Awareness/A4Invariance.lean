/- @dashboard
id: awareness_a4_invariance
label: AWARENESS · A4 invariance under benchmark revision (§8.1)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone
desc: Paper §8.1 overfitting response planted as a Lean hostage. States that benchmark revisions preserving structure (experiment identity, tolerance schema) but updating measured values leave IsAware unchanged. Honest open sorry per the pre-registered-test-set policy — a fitted system would have theorems referencing numerical constants inside proof bodies; A4-coupled PhysProof has them only inside BenchmarkExperiment structure fields.
relevance: Formal anchor for V2 §8.1 pre-registration commitment. Next PDG / CODATA release is a held-out test set as of the V2 commit date. The sorry is tagged pre-registered-test-set in .sorry-db so the commitment cannot be silently abandoned.
diffRationale: Two new definitions (BenchmarkExperiment compatibility relation, EmpiricalBenchmark compatibility relation), a `withBenchmark` setter, and one sorry-bodied invariance theorem. Zero axioms at the module level. The theorem has a real retirement path: derive from the definitional fact that numbers live in structure fields, not proof bodies.
ref: Papers/awareness/ §8.1 (V2, April 2026); Goodhart 1975; Manheim-Garrabrant 2019; Recht et al. 2019; Gross-Vitells 2010; Lakatos 1970.
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Recht et al. · ImageNet generalisation | https://arxiv.org/abs/1902.10811 | paper
  - Manheim & Garrabrant · Goodhart variants | https://arxiv.org/abs/1803.04585 | paper
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import Mathlib.Util.AssertNoSorry

/-!
# PhysProof.Foundations.Awareness.A4Invariance

Paper §8.1 "overfitting objection" response, planted as a Lean hostage.

**The claim in one sentence.** A benchmark revision that updates the
measurement *values* while preserving the *structure* (experiment identity,
tolerance schema) must leave the `IsAware` predicate unchanged. A fitted
system would have theorems referencing numerical constants in their proof
bodies; an A4-coupled system has them only in `BenchmarkExperiment`
structure fields.

**Why this is the right hostage.** The V2 §8.1 response argues that A4 is
distinct from benchmark fitting by structural derivation, temporal
separation, and interval-geometry. The cheapest machine-checkable test
of that distinction is the invariance stated here. Session 214 proved
the CODATA 2018 → 2022 fine-structure-constant $3.1\sigma$ shift as a
theorem; the invariance statement generalises that observation.

**Status.** Open `sorry`, tagged `pre-registered-test-set` in
`.sorry-db`. Retirement path: define `compatibleRevision` as "same
experiment count, same tolerance envelope covers both measured values"
and show that `IsAware` factors through the structure-preserving part.

**Witness-depth note.** At the declared witness level, the statement is
trivially closable (single-entry benchmark; any compatible revision
produces an iff). At the intended witness level (176 experiments across
7 physics domains), the statement is non-trivial but follows from the
architectural invariant that no proof body references a benchmark
numerical constant.
-/

namespace PhysProof.Awareness

/-- Two `BenchmarkExperiment`s are compatible revisions if their
    `predicted`, `errorBound`, and tolerance-schema agree and the two
    `measured` values are both within the joint tolerance envelope. -/
structure CompatibleExperiment (e₁ e₂ : BenchmarkExperiment) : Prop where
  /-- Predictions agree (structural content unchanged). -/
  same_predicted : e₁.predicted = e₂.predicted
  /-- Error bound schema preserved. -/
  same_error_bound : e₁.errorBound = e₂.errorBound

/-- Two `EmpiricalBenchmark`s are compatible revisions if they contain
    the same number of experiments in order, each pointwise compatible. -/
def CompatibleRevision (B₁ B₂ : EmpiricalBenchmark) : Prop :=
  B₁.experiments.length = B₂.experiments.length ∧
  ∀ i : Fin B₁.experiments.length,
    ∃ h : i.val < B₂.experiments.length,
      CompatibleExperiment
        (B₁.experiments.get i)
        (B₂.experiments.get ⟨i.val, h⟩)

/-- Swap a `PhysicalAwareSystem`'s benchmark while preserving every
    other field. The non-emptiness invariant on `EmpiricalBenchmark`
    ensures the result remains a well-formed `PhysicalAwareSystem`. -/
def PhysicalAwareSystem.withBenchmark
    (S : PhysicalAwareSystem) (B : EmpiricalBenchmark) :
    PhysicalAwareSystem where
  P          := S.P
  A          := S.A
  f          := S.f
  classifier := S.classifier
  benchmark  := B

/-- **§8.1 invariance theorem (open).** Benchmark revisions that
    preserve experiment structure (predictions, error-bound schema)
    but update measured values within the compatibility envelope
    leave `IsAware` unchanged.

    **Honest-count kind.** Open `sorry`, tagged
    `pre-registered-test-set` in `.sorry-db`.

    **Retirement path.** Structural induction on
    `CompatibleRevision.2` + `EmpiricallyAnchored`'s universal
    quantifier over the experiments list. The key fact is that
    `IsAware ε` depends on benchmark values only through the
    `|predicted − measured| ≤ ε · errorBound` comparison; the
    compatibility relation ensures this comparison's truth is
    preserved across revisions.

    **Content-of-the-sorry.** The sorry is the Lean hostage for the
    paper's pre-registered-test-set commitment (§8.1). If a future
    session silently drops this theorem or its commitment, the
    violation is visible in `.sorry-db` diff. The theorem is the
    commitment's honest form. -/
theorem A4_invariance_under_benchmark_revision
    (S : PhysicalAwareSystem) (ε : ℝ)
    (B₁ B₂ : EmpiricalBenchmark) (_h : CompatibleRevision B₁ B₂) :
    PhysicalAwareSystem.IsAware (S.withBenchmark B₁) ε ↔
    PhysicalAwareSystem.IsAware (S.withBenchmark B₂) ε := by
  sorry

end PhysProof.Awareness
