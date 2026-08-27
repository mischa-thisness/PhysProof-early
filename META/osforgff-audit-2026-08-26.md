# OSforGFF / ecosystem audit + the M1 Haar feasibility check (road-003 U1, s888)

> The D5 input the consolidated package named (`prop-2026-08-26-001`, D5:
> audit-then-port, approved by Mischa s888) and the M1 feasibility check the
> road-003 unit demanded. Everything below distinguishes what was VERIFIED
> from what was READ — per the house verify-elsewhere discipline, a repo's
> own claims read from the repo's own files are evidence of mechanism, not
> reproduction.

## Part 1 — OSforGFF (Douglas et al.)

**Repo:** `github.com/mrdouglasny/OSforGFF` · **version 3.2 (August 2026)**
— note: the reform package cited v2.0 (March 2026); the project has moved
two minor versions since, and v3.2 covers **generic dimension d ≥ 2** with
concrete instances at d = 2, 3, 4, 5.

### Claims, and how far each was verified

| Claim | Source | Verification level |
|---|---|---|
| All five OS axioms (OS0–OS4) proved for the Gaussian Free Field, d ≥ 2 generic | README + master theorem `gaussianFreeField_satisfies_all_OS_axioms_generic` | READ (statement quoted; not rebuilt) |
| "0 sorries, 0 axioms, ~31,500 lines across 54 files" | README | READ |
| Axiom footprint mechanically frozen | `OSforGFF/Guardrails.lean`: `#guard_msgs in #print axioms` on all six headline theorems, each pinned to exactly `[propext, Classical.choice, Quot.sound]`, plus `#check` statement-type pins | MECHANISM VERIFIED (file read; this is the same discipline as our `assert_pure_kernel`, enforced at build time) |
| External deps (`bochner`, `gaussian-field`) "themselves axiom-free" | README | READ ONLY — **not** verified; the guardrails pin the headline closures, which WOULD catch a dep axiom transitively, so this claim rides the previous row |
| License Apache-2.0 | LICENSE | READ (compatible with PhysProof's Apache-2.0; port-with-attribution is clean) |

**What was NOT done:** no clone, no local rebuild. Reproducing the
guardrails build is the first act of any port (step 0 below), not of this
audit.

### The pin, and the friction it implies

- OSforGFF: **Lean v4.33.0-rc1**, Mathlib pinned `v4.33.0-rc1`.
- PhysProof: **v4.30.0-rc1**.
- D6(i) (approved, sequenced after the pilot) bumps PhysProof to **4.32.2**
  — still one minor version BELOW OSforGFF's pin.

**Flag for Mischa (a data point, not a decision):** if the port is wanted
soon after the D6 bump, 4.33.0-rc1 may be the better bump target than
4.32.2; the s787 fork measurement (62 real breaks, 4.31 a strict subset)
was taken against 4.32.2 and would need a delta-check against 4.33. The
approved D6 stands as written until Mischa says otherwise.

### Reproducibility defect in their dependency graph

`lakefile.lean` requires `bochner` and `gaussian-field` at **`rev "main"`**
— unpinned moving branches (the same bus-factor/reproducibility defect
class as our LAN-only quantumInfo remote, D6(ii)). For a port this is
irrelevant (we take code in at a fixed commit, attributed); for a
*dependency* posture it would be disqualifying today.

### Verdict on the D5 posture

**Audit supports PORT (with attribution), not DEPEND.** Grounds:
1. Claims are mechanically pinned at the source (guardrails), scope overlap
   with charter Layers 3/4/10 is real and large (nuclear spaces, Minlos,
   Gaussian measures on 𝒮′, OS0–OS4 for the free field — the exit from our
   trivial-vacuum OS road).
2. DEPEND is blocked twice over: their toolchain is ahead of ours (and of
   D6's target), and their own deps are unpinned.
3. Port sequencing: **after the D6 toolchain bump**, as its own road units.
   Port step 0 = clone + rebuild + re-run guardrails locally (turning every
   READ row above into VERIFIED); step 1 = vendor the needed slices at
   fixed commits with attribution headers.
4. M1 does NOT wait on any of this — see Part 2.

## Part 2 — the M1 Haar-API feasibility check (at OUR pin, executed)

Probes run with `lake env lean` against the live environment
(scratch files, not committed — probe discipline). Results:

| Ingredient | Status at our pin | Route |
|---|---|---|
| Haar measure on a compact group | ✅ EXISTS | `MeasureTheory.Measure.haarMeasure` |
| Whole compact group as the normalizing compact | ✅ EXISTS | `(⊤ : PositiveCompacts G)` (instance for `[CompactSpace G] [Nonempty G]`, `Topology/Sets/Compacts.lean:583`) |
| Normalization `μ(univ) = 1` | ✅ **KERNEL-CHECKED in the probe** | `Measure.haarMeasure_self` at `K₀ := ⊤`; `IsProbabilityMeasure` follows in 3 lines (not a ready instance — construct it) |
| Finite product of probability measures | ✅ EXISTS | `Measure.pi` + `MeasureTheory.Measure.pi.instIsProbabilityMeasure` (`Constructions/Pi.lean:313`) |
| Implementation note | — | wrap the normalized Haar as an `abbrev` (or unfold before TC search): a `def` hides `Measure.pi` from the probability-instance search — measured in the probe |
| Compactness of `Matrix.unitaryGroup n ℂ` | ❌ **ABSENT** | no `CompactSpace`/`isCompact` lemma for `unitaryGroup`/`specialUnitaryGroup` anywhere in Mathlib at our pin (grep, multiple spellings) |
| Topological group structure on `unitaryGroup` | ✅ EXISTS | instance found by the probe |

**Feasibility verdict: CONFIRMED, with one named in-house brick.** The M1
configuration space `∏_{e ∈ E} SU(N)` with its product Haar probability
measure is assemblable from Mathlib at our pin ONCE the compactness of the
(special) unitary group is proved in-house — closed (continuous preimage
conditions `star U * U = 1`, `det U = 1`) + bounded (orthonormal columns
bound the entries) + finite-dimensional Heine–Borel, est. ~40–80 LOC. That
brick is the first item of road-003 U2 and is now priced by measurement
rather than assumption. The s887 retrieval probe's `Measure.haar` hit was
real but under-specific: the load-bearing route is `haarMeasure ⊤` (the
normalized form), not the `haar` abbreviation (whose probability instance
does not synthesize directly).

## Road bookkeeping

- road-003 U1 verify artifact: this file. Decision recorded: port, with
  attribution, sequenced after the D6 bump; M1 proceeds independently now.
- Discovered pricing for U2: + the `unitaryGroup` compactness brick
  (in-house, ~40–80 LOC) before the product-Haar assembly.
