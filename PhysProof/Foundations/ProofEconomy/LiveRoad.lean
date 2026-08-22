/- @dashboard
id: live_road
label: The Live Road (capacity algebra on our own critical path)
phase: 10
difficulty: easy
blocks:
blockedBy: proof_pipeline
witness_level: intended
domain: metamathematics
desc: The Proof Indigestion capacity algebra (Pipeline.lean), instantiated on PhysProof's OWN critical path to ym_mass_gap. scripts/graph-capacity.py (s879) computed, from the curated proof DAG, the dependency chain maximizing remaining honest-count work — 11 stages from pvm_integration to ym_mass_gap, of which 7 remain (axiom-grade, sorry-carrying, or not done). This module encodes that chain as an inductive RoadStage with data-tied stage metadata, proves the remaining-count (7 of 11, by decide), and runs the paper's theorems on the chain with SYMBOLIC capacities — min-cut (the road's throughput IS one stage's rate and is below all eleven), saturation (no upstream acceleration lifts the road above the downstream ten), non-bottleneck invariance (speeding a non-binding stage changes capacity by exactly zero), and the Amdahl ceiling.
relevance: The paper proved the algebra abstractly on Tao's slide-43 network; this is the project applying the algebra to itself — the self-referential move the AWARENESS capstone made structural. The real datum is the chain STRUCTURE and the remaining-classification, both verified against .sorry-db / .graph-capacity.json (s879); every theorem then holds for ANY rate assignment, which is exactly as much as the evidence supports.
diffRationale: Easy. All algebra is already proved in Pipeline.lean (chain_capacity_isLeast, saturation, nonbottleneck_speedup_useless, speedup_le_amdahl); the work here is the data-tied encoding, decide-proofs on the remaining classification, and rfl/instantiation glue. Zero sorrys, zero axioms.
ref: scripts/graph-capacity.py + .graph-capacity.json (s879); .sorry-db curated nodes; scripts/edge-provenance-diff.py (s879); PhysProof/Foundations/ProofEconomy/Pipeline.lean; Tao, ICM 2026 public lecture
url: https://physproof.thisness.us/proof-indigestion
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - Tao, Mathematics in the age of AI (ICM 2026 slides) | https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-21
---
# The Live Road

`Pipeline.lean` proved the capacity algebra of series-parallel proof
pipelines in the abstract, on Tao's slide-43 network with symbolic
capacities. This module points the same algebra at the project itself:
the s879 graph-capacity analysis found the dependency chain to
`ym_mass_gap` carrying the most remaining honest-count work, and this
file encodes that chain and instantiates every chain theorem of the
paper on it.

## What this is NOT (non-claims, AWARENESS-§4 style)

1. **The capacities are SYMBOLIC.** No session-rate data exists for
   these eleven stages, and fabricating rates would violate Core
   Principle 5. Every theorem here quantifies over an arbitrary
   `r : RoadStage → ℝ`. The real datum is the chain STRUCTURE and the
   remaining-classification — nothing in this file predicts a
   completion date or measures a throughput.
2. **The chain is the CURATED road, not the import DAG.** Every
   consecutive pair is a curated `blocks:`/`blockedBy:` adjacency in
   `.sorry-db` (verified 2026-08-21) — CONCEPTUAL dependency curation.
   `scripts/edge-provenance-diff.py` (s879) found 206 of 835 curated
   edges lack a module-import path; this module claims nothing about
   which Lean file imports which.
3. **The metadata is a dated snapshot.** Status / axiom-grade / sorry
   flags are literals from `.graph-capacity.json` + `.sorry-db` (s879,
   re-verified against `.sorry-db` on 2026-08-21). Re-running
   `scripts/graph-capacity.py` re-verifies; when the road changes
   (a sorry closes, an axiom is discharged), the literals here must be
   updated like any `Validation/` measurement.
4. **Applying the algebra proves nothing new about Yang-Mills.** The
   theorems are Pipeline.lean's, instantiated. The contribution is the
   data-tied encoding and the self-application, stated honestly.
-/

/- NARRATIVE
The Proof Indigestion paper compiled Tao's ICM 2026 flow-network argument into
a capacity algebra and proved its claims as theorems — for a chain with
symbolic capacities that could be anyone's pipeline. Session 879 built the
instrument that makes the self-application possible: graph-capacity.py walks
the project's curated proof DAG and extracts, among all dependency chains into
ym_mass_gap, the one maximizing REMAINING honest-count work, where remaining
means axiom-grade or sorry-carrying or not done — the honest-count rule that
refuses to call done-at-axiom-grade done. The answer is an eleven-stage chain
running from PVM integration through the spectral theorem, Stone's theorem,
operator-valued distributions, the Wightman axioms, Wick rotation,
Osterwalder-Schrader reconstruction, and the continuum and lattice limits into
the mass-gap capstone; seven of the eleven remain.

This module is the meeting of the two: the chain becomes an inductive type
with data-tied metadata, the remaining-count becomes a decide-proof, and the
chain becomes a Net — the paper's own series constructor folded over the
eleven stages, capacities symbolic. Then every chain theorem of Pipeline.lean
lands on it by instantiation: the road's throughput IS some single stage's
rate and is below all eleven (min-cut); no acceleration of the upstream —
by any agent fleet, however large — lifts the road above the capacity of the
downstream ten stages (saturation); speeding a stage that is not binding
changes the end-to-end rate by exactly zero (non-bottleneck invariance); and
the best multiplicative speedup available from replacing the first stage
alone is the downstream-to-upstream capacity ratio (Amdahl).

The honesty structure mirrors the paper's: there, every capacity was symbolic
and the measurements lived in Validation/; here, every capacity is symbolic
and the DATA is the chain itself — which edges, which stages, which of them
remain — verified against .sorry-db and re-generable by the script that
produced it. What the module refuses to do is invent stage rates: no
session-throughput measurements exist for these stages, so the theorems
quantify over all rate assignments, and that is exactly the strength the
evidence supports.
-/

/- PLAIN
A road crew that has been paving a mountain route for years finally prints an
honest map of what is left: eleven named segments to the summit, seven still
carrying scaffolding or gaps. Then the crew does something unusual — it takes
the traffic-engineering theorems it once proved about OTHER people's roads and
applies them to its own map: the route's traffic can only flow as fast as its
slowest segment (and that bottleneck is a real segment, not an average);
widening the entrance ramp cannot help if a narrow pass sits further up; and
widening any segment that is not the narrow pass changes the summit arrival
rate by exactly zero. The map never claims to know how fast any segment will
actually be built — it only proves what must hold whatever those speeds turn
out to be.
confidence: 90
breaks: the road picture suggests physical independence of segments, but these
are proof obligations whose "widths" (rates) are symbolic variables, not
measured lanes; and the map's edges are curated conceptual dependencies, not
the import-level structure of the codebase — 206 of 835 curated edges have no
import path under them.
-/

import PhysProof.Foundations.ProofEconomy.Pipeline
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.ProofEconomy.LiveRoad

The Pipeline capacity algebra, instantiated on the project's own critical
path to `ym_mass_gap` (s879 graph-capacity analysis).

## Main definitions

- `RoadStage`            : the 11 stages of the critical path, dependency order
- `RoadStage.info`       : data-tied status/axiom-grade/sorry metadata
- `RoadStage.remaining`  : the honest-count rule (axiom-grade ∨ sorry ∨ ¬done)
- `liveRoadNet r`        : the chain as a `Net`, capacities symbolic

## Main results

| Theorem | Reading |
|---|---|
| `road_remaining_count` | 7 of the 11 stages remain, by `decide` |
| `liveRoadNet_isChain`, `liveRoadNet_capacity` | a pure chain; capacity = min of the 11 rates |
| `liveRoad_bottleneck` | the throughput IS one stage's rate, and is ≤ all (min-cut) |
| `liveRoad_saturation` | no upstream acceleration lifts the road above the downstream ten |
| `liveRoad_nonbottleneck_speedup_useless` | speeding a non-binding stage changes exactly nothing |
| `liveRoad_speedup_le_amdahl` | the Amdahl ceiling on replacing the first stage alone |

## Honest scope

All capacities are symbolic (`r : RoadStage → ℝ` free everywhere). The data
content is the chain structure and the remaining-classification, both
verified against `.sorry-db` / `.graph-capacity.json` (s879). The curated
edges are conceptual adjacencies, not import facts
(`scripts/edge-provenance-diff.py`: 206 of 835 curated edges lack an import
path).
-/

namespace PhysProof.ProofEconomy

/-! ## Part I: The chain, as data

Provenance (s879, re-verified against `.sorry-db` 2026-08-21). Every
consecutive pair below is a curated `blocks:`/`blockedBy:` edge:

```
pvm_integration → pvm_bridge → spectral_thm → stones_thm → ovd →
wightman → wick_rotation → os_recon → continuum → lattice_limit →
ym_mass_gap
```

These are CONCEPTUAL adjacencies of the curated road (see
`scripts/edge-provenance-diff.py` for the story-vs-structure diff);
regenerating `scripts/graph-capacity.py` re-verifies the chain and the
classification. -/

/-- The 11 stages of the s879 critical path to `ym_mass_gap`, in dependency
order (deepest first). Constructor names are the curated node ids in
`.sorry-db`, verbatim. -/
inductive RoadStage where
  /-- PVM integration (`∫ f dP`) — done, axiom-grade (axiom_count 1). -/
  | pvm_integration
  /-- PVM ↔ spectral-measure bridge — done, clean. -/
  | pvm_bridge
  /-- The spectral theorem — done, clean. -/
  | spectral_thm
  /-- Stone's theorem — done, axiom-grade. -/
  | stones_thm
  /-- Operator-valued distributions — done, axiom-grade. -/
  | ovd
  /-- The Wightman axioms — done, clean. -/
  | wightman
  /-- Wick rotation — done, axiom-grade. -/
  | wick_rotation
  /-- Osterwalder–Schrader reconstruction — ready, 1 sorry, axiom-grade. -/
  | os_recon
  /-- The continuum limit — done, clean. -/
  | continuum
  /-- The lattice limit — ready, 1 sorry. -/
  | lattice_limit
  /-- The mass-gap capstone — done at axiom grade (axiom_count 1). -/
  | ym_mass_gap
deriving DecidableEq, Repr

/-- The curated node id of a stage, verbatim from `.sorry-db`. -/
def RoadStage.name : RoadStage → String
  | .pvm_integration => "pvm_integration"
  | .pvm_bridge => "pvm_bridge"
  | .spectral_thm => "spectral_thm"
  | .stones_thm => "stones_thm"
  | .ovd => "ovd"
  | .wightman => "wightman"
  | .wick_rotation => "wick_rotation"
  | .os_recon => "os_recon"
  | .continuum => "continuum"
  | .lattice_limit => "lattice_limit"
  | .ym_mass_gap => "ym_mass_gap"

/-- Honest-count metadata of one stage: `done` is the `.sorry-db` status,
`axiomGrade` is `axiom_count > 0`, `hasSorry` is `sorry_count > 0`. -/
structure StageMeta where
  /-- `.sorry-db` `status == done`. -/
  done : Bool
  /-- The stage's declaration rests on ≥ 1 project axiom (`axiom_count > 0`). -/
  axiomGrade : Bool
  /-- The stage carries ≥ 1 open sorry (`sorry_count > 0`). -/
  hasSorry : Bool
deriving DecidableEq, Repr

/-- The stage metadata, literal from `.graph-capacity.json` (s879) /
`.sorry-db` (re-verified 2026-08-21):

| stage | status | sorry_count | axiom_count |
|---|---|---|---|
| `pvm_integration` | done | 0 | 1 |
| `pvm_bridge` | done | 0 | 0 |
| `spectral_thm` | done | 0 | 0 |
| `stones_thm` | done | 0 | 1 |
| `ovd` | done | 0 | 1 |
| `wightman` | done | 0 | 0 |
| `wick_rotation` | done | 0 | 1 |
| `os_recon` | ready | 1 | 1 |
| `continuum` | done | 0 | 0 |
| `lattice_limit` | ready | 1 | 0 |
| `ym_mass_gap` | done | 0 | 1 |

A dated snapshot, maintained like a `Validation/` measurement: when the road
changes, these literals change with it. -/
def RoadStage.info : RoadStage → StageMeta
  | .pvm_integration => ⟨true, true, false⟩
  | .pvm_bridge => ⟨true, false, false⟩
  | .spectral_thm => ⟨true, false, false⟩
  | .stones_thm => ⟨true, true, false⟩
  | .ovd => ⟨true, true, false⟩
  | .wightman => ⟨true, false, false⟩
  | .wick_rotation => ⟨true, true, false⟩
  | .os_recon => ⟨false, true, true⟩
  | .continuum => ⟨true, false, false⟩
  | .lattice_limit => ⟨false, false, true⟩
  | .ym_mass_gap => ⟨true, true, false⟩

/-- The 11 stages in dependency order (deepest first) — the critical path as
a list. -/
def RoadStage.all : List RoadStage :=
  [.pvm_integration, .pvm_bridge, .spectral_thm, .stones_thm, .ovd, .wightman,
   .wick_rotation, .os_recon, .continuum, .lattice_limit, .ym_mass_gap]

/-! ## Part II: The honest-count classification -/

/-- **The honest-count rule.** A stage REMAINS iff it is done-at-axiom-grade,
carries an open sorry, or is not done — `graph-capacity.py`'s remaining
predicate, verbatim. Done-at-axiom-grade is not done. -/
def RoadStage.remaining (s : RoadStage) : Bool :=
  s.info.axiomGrade || s.info.hasSorry || !s.info.done

/-- The rule, literally (regression pin on the definition). -/
theorem remaining_def (s : RoadStage) :
    s.remaining = (s.info.axiomGrade || s.info.hasSorry || !s.info.done) := rfl

/-- The chain has 11 stages. -/
theorem road_length : RoadStage.all.length = 11 := by decide

/-- `RoadStage.all` enumerates every stage. -/
theorem road_all_complete (s : RoadStage) : s ∈ RoadStage.all := by
  cases s <;> decide

/-- `RoadStage.all` lists each stage once. -/
theorem road_all_nodup : RoadStage.all.Nodup := by decide

/-- **7 of the 11 stages remain** in the honest-count sense — the
`critical_path_remaining_length` of `.graph-capacity.json` (s879),
recomputed by the kernel from the stage metadata. -/
theorem road_remaining_count :
    (RoadStage.all.filter RoadStage.remaining).length = 7 := by decide

/-- The remaining stages, by name — exactly the `critical_path` list of
`.graph-capacity.json` (s879): the four clean-done stages
(`pvm_bridge`, `spectral_thm`, `wightman`, `continuum`) drop out. -/
theorem road_remaining_stages :
    RoadStage.all.filter RoadStage.remaining =
      [.pvm_integration, .stones_thm, .ovd, .wick_rotation, .os_recon,
       .lattice_limit, .ym_mass_gap] := by decide

/-! ## Part III: The chain, as a Net — the instantiation

The capacities are SYMBOLIC: `r : RoadStage → ℝ` is a free variable in every
statement below. No session-rate data exists for these stages, and inventing
rates would violate Core Principle 5; what the algebra needs is only the
chain structure, which is the verified datum. -/

/-- One stage of the live road as a capacitated `Net` stage, at symbolic
rate `r s`. -/
noncomputable def stageNet (r : RoadStage → ℝ) (s : RoadStage) : Net :=
  .stage s.name (r s)

/-- A `stageNet` runs at its symbolic rate. -/
theorem stageNet_capacity (r : RoadStage → ℝ) (s : RoadStage) :
    (stageNet r s).capacity = r s := rfl

/-- The downstream ten stages (everything after PVM integration), as a chain
— the `taoChain` idiom, `Net.series` folded over the stages in dependency
order. Factored out so `Net.saturation` and
`Net.nonbottleneck_speedup_useless` instantiate at the upstream seam. -/
noncomputable def liveRoadDownstream (r : RoadStage → ℝ) : Net :=
  .series (stageNet r .pvm_bridge)
    (.series (stageNet r .spectral_thm)
      (.series (stageNet r .stones_thm)
        (.series (stageNet r .ovd)
          (.series (stageNet r .wightman)
            (.series (stageNet r .wick_rotation)
              (.series (stageNet r .os_recon)
                (.series (stageNet r .continuum)
                  (.series (stageNet r .lattice_limit)
                    (stageNet r .ym_mass_gap)))))))))

/-- **The live road**: the s879 critical path to `ym_mass_gap` as an
11-stage series chain with symbolic capacities. -/
noncomputable def liveRoadNet (r : RoadStage → ℝ) : Net :=
  .series (stageNet r .pvm_integration) (liveRoadDownstream r)

/-- The live road is a pure chain (parallel-free), so the min-cut theorem
applies to it. -/
theorem liveRoadNet_isChain (r : RoadStage → ℝ) : (liveRoadNet r).IsChain := by
  refine ⟨trivial, trivial, trivial, trivial, trivial, trivial, trivial,
    trivial, trivial, trivial, trivial⟩

/-- The downstream ten alone form a chain as well. -/
theorem liveRoadDownstream_isChain (r : RoadStage → ℝ) :
    (liveRoadDownstream r).IsChain := by
  refine ⟨trivial, trivial, trivial, trivial, trivial, trivial, trivial,
    trivial, trivial, trivial⟩

/-- The road's stage capacities are the symbolic rates, in dependency
order. -/
theorem liveRoadNet_stageCaps (r : RoadStage → ℝ) :
    (liveRoadNet r).stageCaps = RoadStage.all.map r := rfl

/-- **The road's capacity, computed**: the minimum of the eleven stage rates
(the `taoChain_capacity` statement shape, at our own chain). -/
theorem liveRoadNet_capacity (r : RoadStage → ℝ) :
    (liveRoadNet r).capacity
      = min (r .pvm_integration) (min (r .pvm_bridge) (min (r .spectral_thm)
          (min (r .stones_thm) (min (r .ovd) (min (r .wightman)
            (min (r .wick_rotation) (min (r .os_recon) (min (r .continuum)
              (min (r .lattice_limit) (r .ym_mass_gap)))))))))) := rfl

/-- The downstream capacity, computed. -/
theorem liveRoadDownstream_capacity (r : RoadStage → ℝ) :
    (liveRoadDownstream r).capacity
      = min (r .pvm_bridge) (min (r .spectral_thm) (min (r .stones_thm)
          (min (r .ovd) (min (r .wightman) (min (r .wick_rotation)
            (min (r .os_recon) (min (r .continuum)
              (min (r .lattice_limit) (r .ym_mass_gap))))))))) := rfl

/-- **Min-cut at the live road.** The road's throughput is ≤ every stage
rate AND is itself one of them — `Net.chain_capacity_isLeast`,
instantiated on the project's own critical path. -/
theorem liveRoad_bottleneck (r : RoadStage → ℝ) :
    IsLeast {c : ℝ | c ∈ (liveRoadNet r).stageCaps} (liveRoadNet r).capacity :=
  Net.chain_capacity_isLeast (liveRoadNet_isChain r)

/-- The road runs no faster than ANY of its eleven stages. -/
theorem liveRoad_capacity_le_stage (r : RoadStage → ℝ) (s : RoadStage) :
    (liveRoadNet r).capacity ≤ r s := by
  refine Net.capacity_le_of_mem_chain (liveRoadNet_isChain r) (r s) ?_
  rw [liveRoadNet_stageCaps]
  exact List.mem_map.mpr ⟨s, road_all_complete s, rfl⟩

/-- The bottleneck is a real stage, not an average: some stage's symbolic
rate IS the road's capacity. -/
theorem liveRoad_capacity_attained (r : RoadStage → ℝ) :
    ∃ s : RoadStage, (liveRoadNet r).capacity = r s := by
  have h := Net.capacity_mem_chain (liveRoadNet_isChain r)
  rw [liveRoadNet_stageCaps] at h
  obtain ⟨s, -, hs⟩ := List.mem_map.mp h
  exact ⟨s, hs.symm⟩

/-- **Saturation at the live road.** For EVERY upstream network — the
current PVM-integration stage, an agent fleet, anything — the road's
capacity is at most the capacity of the downstream ten stages.
`Net.saturation`, instantiated at this chain. -/
theorem liveRoad_saturation (r : RoadStage → ℝ) (upstream : Net) :
    (Net.series upstream (liveRoadDownstream r)).capacity
      ≤ (liveRoadDownstream r).capacity :=
  Net.saturation (liveRoadDownstream r) upstream

/-- **Speeding a non-bottleneck stage changes nothing.** If the downstream
ten are already the binding constraint, replacing the PVM-integration stage
by ANY at-least-as-fast upstream leaves the road's capacity EXACTLY
unchanged — `Net.nonbottleneck_speedup_useless`, instantiated at this
chain. -/
theorem liveRoad_nonbottleneck_speedup_useless (r : RoadStage → ℝ) (up' : Net)
    (hb : (liveRoadDownstream r).capacity ≤ r .pvm_integration)
    (hc : r .pvm_integration ≤ up'.capacity) :
    (Net.series up' (liveRoadDownstream r)).capacity = (liveRoadNet r).capacity := by
  unfold liveRoadNet
  exact Net.nonbottleneck_speedup_useless (a := stageNet r .pvm_integration)
    (by rw [stageNet_capacity]; exact hb) (by rw [stageNet_capacity]; exact hc)

/-- **The Amdahl ceiling at the live road.** If PVM integration is currently
binding, the best multiplicative speedup obtainable by replacing it — with
anything — is `(downstream capacity) / (PVM-integration rate)`.
`Net.speedup_le_amdahl`, instantiated at this chain. -/
theorem liveRoad_speedup_le_amdahl (r : RoadStage → ℝ) (up' : Net)
    (hpos : 0 < r .pvm_integration)
    (hle : r .pvm_integration ≤ (liveRoadDownstream r).capacity) :
    (Net.series up' (liveRoadDownstream r)).capacity / (liveRoadNet r).capacity
      ≤ (liveRoadDownstream r).capacity / r .pvm_integration := by
  unfold liveRoadNet
  have h := Net.speedup_le_amdahl (a := stageNet r .pvm_integration)
    (b := liveRoadDownstream r) up'
    (by rw [stageNet_capacity]; exact hpos) (by rw [stageNet_capacity]; exact hle)
  rw [stageNet_capacity] at h
  exact h

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (road_remaining_count)
#check (liveRoad_bottleneck)
#check (liveRoad_saturation)
#check (liveRoad_speedup_le_amdahl)

/-- The honest-count rule on concrete stages: OS reconstruction remains
(ready + sorry + axiom-grade). -/
example : RoadStage.os_recon.remaining = true := by decide

/-- Wightman is clean-done: it does NOT remain. -/
example : RoadStage.wightman.remaining = false := by decide

/-- The capstone itself remains: done-at-axiom-grade is not done. -/
example : RoadStage.ym_mass_gap.remaining = true := by decide

/-- A concrete symbolic profile for the inline tests only (rates 10 and 2 are
arbitrary test numbers, not measurements): every stage at 10, except OS
reconstruction at 2. -/
noncomputable def slowOSRecon : RoadStage → ℝ
  | .os_recon => 2
  | .pvm_integration => 10
  | .pvm_bridge => 10
  | .spectral_thm => 10
  | .stones_thm => 10
  | .ovd => 10
  | .wightman => 10
  | .wick_rotation => 10
  | .continuum => 10
  | .lattice_limit => 10
  | .ym_mass_gap => 10

/-- Concrete instance: the road runs at exactly its slowest stage's rate. -/
example : (liveRoadNet slowOSRecon).capacity = 2 := by
  norm_num [liveRoadNet_capacity, slowOSRecon]

/-- Concrete instance: a thousandfold-faster upstream replacement changes
the road's end-to-end rate by nothing at all (the theorem, exercised). -/
example :
    (Net.series (.stage "agent fleet" 10000) (liveRoadDownstream slowOSRecon)).capacity
      = (liveRoadNet slowOSRecon).capacity :=
  liveRoad_nonbottleneck_speedup_useless slowOSRecon (.stage "agent fleet" 10000)
    (by norm_num [liveRoadDownstream_capacity, slowOSRecon])
    (by norm_num [slowOSRecon, Net.capacity])

/-- Concrete instance: however fast the upstream becomes, the road stays
capped at the downstream bottleneck. -/
example (upstream : Net) :
    (Net.series upstream (liveRoadDownstream slowOSRecon)).capacity ≤ 2 := by
  have h := liveRoad_saturation slowOSRecon upstream
  have hd : (liveRoadDownstream slowOSRecon).capacity = 2 := by
    norm_num [liveRoadDownstream_capacity, slowOSRecon]
  rw [hd] at h
  exact h

end PhysProof.ProofEconomy

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry ProofEconomy.road_remaining_count
assert_no_sorry ProofEconomy.road_remaining_stages
assert_no_sorry ProofEconomy.liveRoadNet_isChain
assert_no_sorry ProofEconomy.liveRoadNet_capacity
assert_no_sorry ProofEconomy.liveRoad_bottleneck
assert_no_sorry ProofEconomy.liveRoad_capacity_le_stage
assert_no_sorry ProofEconomy.liveRoad_capacity_attained
assert_no_sorry ProofEconomy.liveRoad_saturation
assert_no_sorry ProofEconomy.liveRoad_nonbottleneck_speedup_useless
assert_no_sorry ProofEconomy.liveRoad_speedup_le_amdahl
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards. Everything here rides Pipeline.lean's chain algebra
-- (itself pure-kernel-guarded) plus decide-proofs over derived DecidableEq;
-- nothing touches a project axiom.
namespace PhysProof.ProofEconomy
assert_pure_kernel road_remaining_count
assert_pure_kernel liveRoad_bottleneck
assert_pure_kernel liveRoad_saturation
assert_pure_kernel liveRoad_nonbottleneck_speedup_useless
assert_pure_kernel liveRoad_speedup_le_amdahl
end PhysProof.ProofEconomy
-- ============================================================
