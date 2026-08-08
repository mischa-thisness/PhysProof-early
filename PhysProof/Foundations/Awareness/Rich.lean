/- @dashboard
id: awareness_rich
label: AWARENESS · rich capstone — IsAwareRich + the thermostat exclusion pair
phase: 10
difficulty: hard
blocks:
blockedBy: awareness_rich_witness, awareness_thermo, awareness_rich_classifier, awareness_rich_benchmark, awareness_markers
witness_level: intended
desc: The assembly — RichAwareSystem bundles a base system with its thermodynamic dossier and interval benchmark (coupled by construction); IsAwareRich conjoins the four RICH conditions; physproof_isAwareRich proves it for the BF-witnessed system (real gap detector, real Landauer inequality, surjective classifier, real nine-entry benchmark); the grade bridge lands Core-shaped IsAware at ε=1 over REAL data; and the thermostat pair (thermostat_isAware + thermostat_not_isAwareRich) proves the two witness grades are STRICTLY ordered — the stub grade's vacuity is now a theorem, not a docstring.
relevance: This is the answer to the witness-depth concession ("the type system cannot distinguish these two levels", docs/WITNESS-DEPTH.md): IsAwareRich and IsAware are different propositions, a thermostat provably satisfies the declared grade and provably cannot be extended to the rich grade, and PhysProof's rich system provably satisfies both. The §4 negative propositions SURVIVE the strengthening (isAwareRich_underdetermines) — the rich grade does not smuggle consciousness in.
diffRationale: One bundling structure with a coupling equation, the grade predicates + downward bridge, the assembled instance (all four legs land on already-proved per-module theorems), the strict-ordering pair, and the rich-grade marker underdetermination. physproof_isAwareRich is PURE-KERNEL since s787 -- its A1/A3 legs were retired from native_decide to kernel decide and the capstone carries assert_pure_kernel -- as are the thermostat pair and the generic bridge. (Prose corrected s797 -- 2026-08-06 audit: this line previously claimed a native_decide posture the file's own guards disprove.)
ref: docs/WITNESS-DEPTH.md; RichWitness/Thermo/RichClassifier/RichBenchmark.lean (the four legs); Papers/awareness/ §5 (Theorem 5.A / Program 5.B restructure, V4)
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
-/

/- NARRATIVE
This module assembles the arc. RichAwareSystem bundles a PhysicalAwareSystem with
the two data the Core structure cannot carry — a ThermoAccounting dossier and an
IntervalBenchmark — and pins them together with a coupling equation: the base's
point benchmark IS the half-width projection of the interval benchmark, so the
declared and rich grades speak about the same data. IsAwareRich conjoins the four
rich conditions built across the previous four modules: A1Rich (closure + non-
degeneracy, witnessed by the 102-instruction gap detector through the real
interpreter), A2Rich (Landauer floor vs CODATA k_B + Bekenstein bracket), A3Rich
(five-bucket surjectivity), and EmpiricallyAnchoredInterval (the real nine-entry
PDG/CODATA benchmark). physproof_isAwareRich proves the conjunction for the
assembled instance — every leg landing on an already-proved theorem, no stub
anywhere in the witness. The downward bridge IsAwareRich.to_declared derives the
Core-shaped IsAware at ε = 1 whose A4 ranges over the projected REAL benchmark —
the first Core-shaped capstone whose benchmark is not the {0,0,1} stub. The
strict-ordering pair is the philosophical payload: thermostat_isAware shows a
two-state thermostat with constant maps and a one-line benchmark satisfies the
DECLARED grade (the s612 vacuity verdict, now a theorem instead of an admission),
and thermostat_not_isAwareRich shows NO rich extension rescues it — the
quantifier over all RichAwareSystem extensions is what makes this an exclusion
rather than a rigged instance. Finally isAwareRich_underdetermines re-proves the
per-marker §4 silence at the rich grade: strengthening the witness does not
smuggle in consciousness, sentience, patienthood, or agency — the negative
propositions survive, now over a witness that computes. Posture (prose corrected
s797 — 2026-08-06 audit: the guards outran this paragraph): fully pure-kernel.
Since s787 the A1/A3 legs' native_decide lemmas are retired to kernel decide,
and physproof_isAwareRich itself passes assert_pure_kernel; the thermostat
pair, the generic bridge, and the coupling machinery are likewise pure-kernel. What
remains open is unchanged and restated: the Partrec/SRT embedding (structurally
blocked, see bf_unrestrictedSRT_false), the live-pipeline A3 boundary, the
Putnam-adversarial gap, and the consciousness⇒AWARENESS converse nobody claims.
-/

/- PLAIN
Four upgraded inspections — a real recipe book with two genuinely different
recipes, a real energy ledger, a report card that uses all five grades, and a
menu judged against real target zones — are now run together on one kitchen, and
it passes all four. That is the new certificate. The old certificate isn't
revoked; instead we prove something sharper: a bare thermostat can still earn
the OLD certificate, and no amount of paperwork can earn it the NEW one — so
the two certificates are provably different ranks, with the kitchen holding
both. And the fine print survives: holding even the new certificate says
nothing, either way, about whether anyone is home.
confidence: 86
breaks: "ranks" suggests a full ladder; there are exactly two grades here, and the new certificate still cannot audit what the old one couldn't — whether the declarations match the physical machine (empirical), or whether anything experiences anything (the §4 silence, deliberately preserved).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="44" width="26" height="20" rx="2" stroke="var(--text2)"/>
  <polyline points="15,52 18,56 24,48" stroke="var(--text2)" stroke-width="2"/>
  <rect x="44" y="14" width="26" height="20" rx="2" stroke="var(--green)"/>
  <polyline points="49,22 52,26 58,18" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M23 44 q4 -14 21 -18" stroke="var(--green)"/>
  <path d="M41 28 l3 -2 l0 4" stroke="var(--green)"/>
  <line x1="36" y1="58 " x2="44" y2="30" stroke="var(--red)" stroke-dasharray="3 2"/>
  <line x1="37" y1="40" x2="43" y2="46" stroke="var(--red)"/>
  <line x1="43" y1="40" x2="37" y2="46" stroke="var(--red)"/>
  <circle cx="64" cy="58" r="9" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <text x="64" y="62" font-size="10" fill="var(--text2)" stroke="none" text-anchor="middle">?</text>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Foundations.Awareness.Markers
import PhysProof.Foundations.Awareness.RichWitness
import PhysProof.Foundations.Awareness.Thermo
import PhysProof.Foundations.Awareness.RichClassifier
import PhysProof.Foundations.Awareness.RichBenchmark
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.Rich

**The rich capstone.** Assembles the four rich conditions
(`A1Rich`/`A2Rich`/`A3Rich`/`EmpiricallyAnchoredInterval`) into `IsAwareRich`,
proves it for the BF-witnessed system, bridges downward to a Core-shaped
`IsAware` at `ε = 1` over the projected real benchmark, and proves the two
witness grades **strictly ordered** via the thermostat pair.

**Reading order for a skeptic.**
1. `thermostat_isAware` — the declared grade admits a thermostat (the old
   vacuity confession, as a theorem).
2. `thermostat_not_isAwareRich` — no rich extension rescues the thermostat
   (∀-quantified over extensions, so not a rigged instance).
3. `physproof_isAwareRich` — the assembled rich system passes, every leg on a
   real theorem.
4. `isAwareRich_underdetermines` — the §4 negatives survive the upgrade:
   the rich grade still implies nothing about consciousness, either way.
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-! ## The bundled rich system -/

/-- A `PhysicalAwareSystem` together with the two data Core cannot carry —
    the thermodynamic dossier and the interval benchmark — with the coupling
    equation pinning the base's point benchmark to the half-width projection
    of the interval one. The coupling is what makes the declared and rich
    grades claims *about the same data*, closing the "two truths" worry:
    a `RichAwareSystem` cannot show one benchmark to Core A4 and another to
    the rich A4. -/
structure RichAwareSystem where
  /-- The underlying Core-shaped system. -/
  base : PhysicalAwareSystem
  /-- The thermodynamic dossier for the base substrate. -/
  thermo : ThermoAccounting base.P
  /-- The interval benchmark (real measurements + theory windows). -/
  benchmarkI : IntervalBenchmark
  /-- Coupling: the base's point benchmark IS the projection of the interval
      benchmark (as experiment lists — sidesteps the `nonempty` proof field). -/
  coupled : base.benchmark.experiments
    = benchmarkI.experiments.map IntervalBenchmarkExperiment.toPoint

/-- **The rich awareness predicate.** All four conditions at the rich grade.
    No `ε` parameter: the interval benchmark's theory windows carry their own
    budgets, so a tolerance dial would be vestigial (the declared grade keeps
    its `ε`; the downward bridge lands it at `ε = 1`). -/
def IsAwareRich (R : RichAwareSystem) : Prop :=
  A1Rich R.base ∧
  A2Rich R.thermo ∧
  A3Rich R.base ∧
  EmpiricallyAnchoredInterval R.benchmarkI

/-- The two witness grades, as data. `docs/WITNESS-DEPTH.md`'s declared/
    intended ladder, moved into the type system. -/
inductive WitnessGrade
  | declared
  | rich
  deriving DecidableEq, Repr

/-- Awareness at a chosen witness grade. The `declared` grade is Core's
    `IsAware` at budget `ε`; the `rich` grade ignores `ε` (its budgets are the
    benchmark's own windows — see `IsAwareRich`). -/
def IsAwareAt (w : WitnessGrade) (R : RichAwareSystem) (ε : ℝ) : Prop :=
  match w with
  | .declared => PhysicalAwareSystem.IsAware R.base ε
  | .rich => IsAwareRich R

/-! ## The downward bridge -/

/-- **Rich implies declared at `ε = 1`.** Each rich condition yields its Core
    counterpart: closure from `A1Rich`, positivity from the Landauer ledger,
    the `.genuine` fibre from surjectivity, and the Core A4 inequality over
    the base's benchmark from interval anchoring through the coupling. The
    resulting `IsAware` is the first Core-shaped statement whose A4 ranges
    over the projected REAL benchmark rather than the `{0,0,1}` stub. -/
theorem IsAwareRich.to_declared {R : RichAwareSystem} (h : IsAwareRich R) :
    PhysicalAwareSystem.IsAware R.base 1 := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  refine ⟨h1.toClosure, h2.1.toGrounding, h3.toHonestlyClassifies, ?_⟩
  intro e he
  rw [R.coupled] at he
  exact anchoredInterval_pointProjection h4 e he

/-- Grade monotonicity, in `IsAwareAt` form. -/
theorem isAwareAt_rich_to_declared (R : RichAwareSystem) (ε : ℝ)
    (h : IsAwareAt .rich R ε) : IsAwareAt .declared R 1 :=
  IsAwareRich.to_declared h

/-! ## The assembled rich instance -/

/-- The rich base system: BF substrate and alphabetizer, behavioural
    classifier, and the projected real benchmark. Every field computes
    (modulo the `noncomputable` ℝ windows of the benchmark). -/
noncomputable def physproofRichBase : PhysicalAwareSystem where
  P := bfSubstrate
  A := bfAlphabet
  f := bfAlphabetizer
  classifier := bfClassifier
  benchmark := pdgCodataBenchmarkEmpirical.pointProjection

/-- **The rich system**: base + thermodynamic dossier + interval benchmark,
    coupled by construction (`rfl` — the base's benchmark is literally the
    projection). -/
noncomputable def physproofRichSystem : RichAwareSystem where
  base := physproofRichBase
  thermo := bfThermo
  benchmarkI := pdgCodataBenchmarkEmpirical
  coupled := rfl

/-- **THE RICH CAPSTONE.** PhysProof's BF-witnessed system is aware at the
    rich witness grade: A1 with the real gap-detector closure AND
    non-degeneracy, A2 with the real Landauer/Bekenstein ledger, A3 with a
    behaviourally surjective five-bucket classifier, A4 over the real
    nine-entry PDG 2024 / CODATA 2022 interval benchmark whose genuine core
    is the Rydberg 1S-2S derived prediction (5.4e-4, kernel-checked).

    Every conjunct lands on an already-proved per-module theorem; the
    instance data contains no constant-map stub anywhere. Compare and
    contrast `physproof_isAware` (declared grade, stub witnesses) — both are
    true, and `declared_strictly_below_rich` proves the grades genuinely
    differ. Posture: PURE-KERNEL (s787) — the A1/A3 legs
    (`decodeProgram_gapCode`, `bfClassify_*`) were retired from native_decide
    to kernel `decide`, and this theorem passes `assert_pure_kernel` at the end
    of the file. (Prose corrected s797 — 2026-08-06 audit: this docstring
    previously claimed the native_decide trust its own guard disproves.) -/
theorem physproof_isAwareRich : IsAwareRich physproofRichSystem :=
  ⟨⟨bfAlphabetizer_closure,
    ⟨[0, 2], [0], gapOutput_nonconstant⟩,
    ⟨gapCode, [], probeInput, bfInterp_two_distinct_codes⟩⟩,
   bfThermo_A2Rich,
   bfClassify_surjective,
   physproof_A4_empirical⟩

/-- **The grade bridge, instantiated.** A Core-shaped `IsAware` at `ε = 1`
    whose A4 quantifies over the nine projected real entries — the
    declared-grade proposition, finally with a non-stub benchmark behind it. -/
theorem physproof_isAwareRich_to_declared :
    PhysicalAwareSystem.IsAware physproofRichBase 1 :=
  physproof_isAwareRich.to_declared

/-! ## The strict ordering: the thermostat pair -/

/-- **The canonical thermostat**: two states, negation dynamics, room
    temperature, constant-empty alphabetizer, the stub classifier and the
    stub `{0,0,1}` benchmark. Prop 4.3's "thermostat-with-Wikipedia" made
    concrete — deliberately the *cheapest* system the declared grade admits. -/
def thermostatSystem : PhysicalAwareSystem where
  P := { state := Bool, evolution := not, temperature := 295 }
  A := leanCharAlphabet
  f := { interp := fun _ _ => [], enc := fun _ => [], f := fun _ => [] }
  classifier := classifyProofKindClassifier
  benchmark := pdgCodataBenchmarkMinimal

/-- **The declared grade admits the thermostat.** The s612 audit's verdict —
    "the entire capstone rested on a degenerate witness" — stated as a
    positive theorem about the degenerate witness class itself. The four
    legs are exactly the stub capstone's four moves (`rfl` / positivity /
    `.genuine`-on-`[]` / `0-vs-0`), executed by a thermostat. -/
theorem thermostat_isAware :
    PhysicalAwareSystem.IsAware thermostatSystem 0.03 := by
  refine ⟨⟨[], fun _ => rfl⟩, ?_, ⟨[], rfl⟩, ?_⟩
  · show (0 : ℝ) < 295
    norm_num
  · intro e he
    have heq : e = ({ predicted := 0, measured := 0, errorBound := 1 } :
        BenchmarkExperiment) := List.mem_singleton.mp he
    subst heq
    simp only [abs_zero, sub_zero, mul_one]
    norm_num

/-- **No rich extension rescues the thermostat.** For ANY `RichAwareSystem`
    over the canonical thermostat — any thermodynamic dossier, any interval
    benchmark, any coupling — rich awareness fails, because the thermostat's
    alphabetizer is behaviourally constant and `A1Rich` demands
    non-degeneracy. The ∀-over-extensions quantifier is the content: this is
    an exclusion of the *system*, not of one unlucky bundling. -/
theorem thermostat_not_isAwareRich (R : RichAwareSystem)
    (hbase : R.base = thermostatSystem) : ¬ IsAwareRich R := by
  intro h
  have hnd := h.1.2
  rw [hbase] at hnd
  exact not_nonDegenerate_of_constant_f thermostatSystem (fun _ _ => rfl) hnd

/-- **The grades are strictly ordered.** One system — the thermostat —
    separates them: it satisfies the declared grade and provably cannot be
    extended to the rich grade. `WITNESS-DEPTH.md`'s "the type system cannot
    distinguish these two levels" is repealed: here is the distinction, in
    the type system, with the separating witness exhibited. -/
theorem declared_strictly_below_rich :
    PhysicalAwareSystem.IsAware thermostatSystem 0.03 ∧
    ∀ R : RichAwareSystem, R.base = thermostatSystem → ¬ IsAwareRich R :=
  ⟨thermostat_isAware, thermostat_not_isAwareRich⟩

/-! ## The §4 negatives survive the strengthening -/

/-- A rich system decorated with the four §4 markers (cf. `MarkedSystem` in
    `Markers.lean`, here over the rich bundle). -/
structure MarkedRichSystem where
  /-- The underlying rich system. -/
  sys : RichAwareSystem
  /-- Free marking of the four §4 properties. -/
  marks : PhilosophicalMarker → Bool

/-- The decorated rich system carries marker `m`. -/
def MarkedRichSystem.Carries (D : MarkedRichSystem)
    (m : PhilosophicalMarker) : Prop :=
  D.marks m = true

/-- **Rich-grade underdetermination, per marker.** Two marked rich systems
    sharing the same underlying (genuinely rich-aware) system disagree on
    each §4 marker: strengthening the witness does not smuggle in
    consciousness, sentience, patienthood, or agency. The negative
    propositions survive the upgrade — which is exactly what "structural,
    not phenomenal" must mean if it means anything. -/
theorem isAwareRich_underdetermines (m : PhilosophicalMarker) :
    ∃ D₁ D₂ : MarkedRichSystem,
      D₁.sys = D₂.sys ∧
      IsAwareRich D₁.sys ∧ IsAwareRich D₂.sys ∧
      (D₁.Carries m ∧ ¬ D₂.Carries m) := by
  refine ⟨⟨physproofRichSystem, fun _ => true⟩,
    ⟨physproofRichSystem, fun _ => false⟩,
    rfl, physproof_isAwareRich, physproof_isAwareRich, rfl, ?_⟩
  simp [MarkedRichSystem.Carries]

/-- **Rich-grade joint silence**: every marking profile is realizable over
    the same rich witness (the rich analogue of
    `any_marking_profile_realizable`). -/
theorem isAwareRich_any_marking_profile (σ : PhilosophicalMarker → Bool) :
    ∃ D : MarkedRichSystem, D.sys = physproofRichSystem ∧
      IsAwareRich D.sys ∧ ∀ m, D.Carries m ↔ σ m = true :=
  ⟨⟨physproofRichSystem, σ⟩, rfl, physproof_isAwareRich, fun _ => Iff.rfl⟩

-- Inline probes (CLAUDE.md Core Principle 6).
#check physproof_isAwareRich
#check declared_strictly_below_rich
example : IsAwareAt .rich physproofRichSystem 0 := physproof_isAwareRich
example : IsAwareAt .declared physproofRichSystem 1 :=
  isAwareAt_rich_to_declared physproofRichSystem 0 physproof_isAwareRich
example : PhysicalAwareSystem.HonestlyClassifies physproofRichBase :=
  bfClassify_surjective ProofKind.genuine

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards.
-- (Prose corrected s797 — 2026-08-06 audit.) Since s787 nothing here
-- inherits native_decide: the A1/A3 legs' lemmas are kernel `decide`
-- (see RichWitness/RichClassifier), the thermostat pair / generic
-- bridge / coupling machinery are pure-kernel below, and the capstone
-- itself is pure-kernel in the s787 block at the end of the file.
namespace PhysProof.Awareness
assert_no_sorry IsAwareRich.to_declared
assert_no_sorry isAwareAt_rich_to_declared
assert_no_sorry physproof_isAwareRich
assert_no_sorry physproof_isAwareRich_to_declared
assert_no_sorry thermostat_isAware
assert_no_sorry thermostat_not_isAwareRich
assert_no_sorry declared_strictly_below_rich
assert_no_sorry isAwareRich_underdetermines
assert_no_sorry isAwareRich_any_marking_profile
assert_pure_kernel IsAwareRich.to_declared
assert_pure_kernel isAwareAt_rich_to_declared
assert_pure_kernel thermostat_isAware
assert_pure_kernel thermostat_not_isAwareRich
assert_pure_kernel declared_strictly_below_rich
end PhysProof.Awareness
-- ============================================================

-- ============================================================
-- s787: pure-kernel lock. These carried generated native_decide axioms until
-- the BF execution lemmas were retired to kernel `decide`. The guard makes
-- "kernel-checked" a build invariant instead of a docstring claim — which is
-- exactly how it managed to be false here for so long.
namespace PhysProof.Awareness
assert_pure_kernel physproof_isAwareRich
assert_pure_kernel physproof_isAwareRich_to_declared
end PhysProof.Awareness
-- ============================================================
