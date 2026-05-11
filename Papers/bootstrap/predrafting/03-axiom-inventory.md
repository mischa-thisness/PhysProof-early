# §7 / §10 Axiom Inventory (Bootstrap pillar)

**Pre-drafting task #3 for the Bootstrap (It from Bit) pillar paper.**
Generated session 445, HEAD.

## Methodology

1. Source-of-truth definition of "Bootstrap-pillar scope":
   `docs/pillar-criteria.json` → `pillars["bootstrap"]["scope_paths"]`.
   Canonical scope:
   * `PhysProof/Foundations/ItFromBit/`
   * `PhysProof/Targets/DigitalPhysicsBootstrap.lean`
   * `PhysProof/Targets/ItFromBitBridge.lean`
   * `PhysProof/Targets/ItFromBitUAT.lean`
   * `PhysProof/Targets/NeuralVerification.lean`
2. **Extended scope (per `CHAPTER-PLAN.md` §7):**
   `PhysProof/Targets/SpectralGapUndecidability.lean`. This file is NOT in the
   canonical `bootstrap.scope_paths` (the pillar-criteria treats CPGW
   undecidability as out-of-scope: *"the boundary; not in PhysProof scope to
   prove"*) but the Chapter Plan treats §7 (CPGW boundary) as part of the
   Bootstrap pillar paper. Both populations enumerated below; the headline
   count uses the extended population the paper will need to cite.
3. Enumerated all `axiom <name>` declarations (and `private axiom`) in those
   six file paths with `grep -rnE "^(private |noncomputable |)axiom "`.
4. For each axiom, ran word-bounded grep `grep -rwn '<name>' PhysProof/ --include='*.lean'`
   and split hits into TOTAL (any file), BOOTSTRAP-USE (any scope or extended
   scope file), and CALL-SITE (non-decl, non-docstring, non-comment).
5. Cross-referenced with `PhysProof.Axioms.mathlibDebtItems` registry in
   `PhysProof/Axioms/MathLibDebt.lean` for retirement plans and stratification.

## Headline count vs Chapter Plan estimate

| Population | Count |
|------------|-------|
| Canonical Bootstrap scope_paths (the 5 paths from pillar-criteria) | **1** |
| Extended scope (canonical + `SpectralGapUndecidability.lean`) | **5** |
| Chapter Plan §7 estimate ("7 total: 3 CPGW + 2 in DigitalPhysicsBootstrap + 2 in ItFromBitBridge") | 7 (stale) |

**The "7 total" estimate is stale by 2 axioms.** Both retired before HEAD:

* **DigitalPhysicsBootstrap.lean (estimated 2 → actual 0).** The historical
  axioms `physics_is_computable` and `computation_is_physical` were **removed**
  (see `DigitalPhysicsBootstrap.lean:459-484` *"Part IV: The Digital Physics
  Claims (formerly axioms)"*) and converted to theorems — `physics_is_computable`
  derives from `gap_correctness_corollary` / `gapDetectorUnary_correct` directly,
  with no axiom dispatch. The file declares zero axioms at HEAD.
* **ItFromBitBridge.lean (estimated 2 → actual 1).** The plan likely counted
  `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` as a sibling axiom of
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum`, but the former is a
  **theorem** (proved session 339, ItFromBitBridge.lean:400), not an axiom. Only
  one axiom is declared in the file at HEAD.

The honest figure §7 / §10 should cite is **5 axioms in the Bootstrap-pillar
extended scope**, of which **3 are CPGW** (the named §7 boundary axioms),
**1 is the bit→it bridge** (the only canonical-scope axiom), and
**1 is the private finite-lattice decidability auxiliary**.

## All Bootstrap-pillar axioms at HEAD (ordered by use-count)

| Rank | Axiom | Use-count | Call-sites | File:line | Layer | Bibliographic ref | Retirement plan |
|------|-------|-----------|------------|-----------|-------|-------------------|-----------------|
| 1 | `cubitt_perez_wolf_encoding` | 12 (11 in scope) | 2 (`spectral_gap_halting_reduction` at line 886; `spectral_gap_halting_reduction_unconditional` at line 877) | `SpectralGapUndecidability.lean:709` | 12 + 8-bridge | Cubitt-Perez-Garcia-Wolf 2015 (arXiv:1502.04573, Nature 528, 146 pp.) | `PhysProof/Foundations/ItFromBit/CubittPerezWolf.lean` NEW, ~3,000-5,000 LOC, charter Layer 12. Realistic horizon: 6-12 months. (Registered in `mathlibDebtItems`.) |
| 2 | `cubitt_perez_wolf_encoding_computable` | 5 (4 in scope) | 2 (lines 857, 887) | `SpectralGapUndecidability.lean:732` | 12 + 8-bridge | Cubitt et al. 2015, App. A | Co-retires with #1 in the same target file. (Registered in `mathlibDebtItems`.) |
| 3 | `cubitt_perez_wolf_encoding_halting` | 5 (4 in scope) | 2 (lines 858, 888) | `SpectralGapUndecidability.lean:772` | 12 + 8-bridge | Cubitt et al. 2015, Thm 1 (main reduction) | Co-retires with #1 + #2. (Registered in `mathlibDebtItems`.) |
| 4 | `mathlib_debt_spectralMeasure_vanishes_off_spectrum` | 3 (3 in scope) | 1 (`mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` proof at line 637) | `ItFromBitBridge.lean:359` | 1 (spectral theorem infra) | Reed-Simon Vol. I, Thm VII.2 (σ(T) = supp(E), ⊆ direction) | Becomes a theorem when Mathlib gains the full spectral theorem for unbounded self-adjoint operators (work in progress in `Mathlib.Analysis.InnerProductSpace.Spectrum`). N/A — not yet registered in `mathlibDebtItems`; should be added. |
| 5 | `finite_lattice_gap_decidable_axiom` | 2 (2 in scope) | 1 (`finite_lattice_gap_decidable` theorem body at line 1147) | `SpectralGapUndecidability.lean:1140` (`private`) | 1 (computable algebra) | Yap, *Fundamental Problems of Algorithmic Algebra* Ch. 6 (Sturm sequences); Cubitt et al. 2015 §2 (finite-size decidability as counterpoint to undecidability) | Becomes a theorem when Mathlib gains: `Primcodable`/`Computable` instances for `Polynomial ℚ`, computable `Matrix` ops, computable `Matrix.charpoly`, Sturm-sequence formalization, computable ℚ-polynomial GCD. N/A — not registered in `mathlibDebtItems`; locally `private` to keep the boundary tight. |

## Per-axiom layer + retirement detail

### 1. `cubitt_perez_wolf_encoding` (Layer 12 + 8-bridge)

**Statement.** `Nat.Partrec.Code → LatticeHamiltonianDesc`. The data side of the
Cubitt-Perez-Garcia-Wolf 2015 construction: a function from partial-recursive
codes to translation-invariant 2-D lattice Hamiltonian descriptions.

**Charter layer.** Layer 12 (specialized computability / undecidability
infrastructure), with a Layer 8 bridge to the Cubitt-Perez-Wolf physical
encoding (aperiodic tilings + quantum phase estimation).

**Retirement plan (from `mathlibDebtItems`).** Build
`PhysProof/Foundations/ItFromBit/CubittPerezWolf.lean` (~3,000-5,000 LOC).
The Cubitt-Perez-Garcia-Wolf paper is 146 pages of intricate constructions:
aperiodic tilings (Robinson 1971), quantum Turing machines, weighted-tilings
encoding, padding tricks to embed QTM execution into a translation-invariant
Hamiltonian's ground-state structure. **Highest-cost axiom in the L2 list
and the deepest single piece of the undecidability-of-spectral-gap result.**
Realistic horizon: 6-12 months of dedicated work.

### 2. `cubitt_perez_wolf_encoding_computable` (Layer 12 + 8-bridge)

**Statement.** `Computable cubitt_perez_wolf_encoding`.

**Why split from #1.** Data + properties separation lets the headline theorem
`spectral_gap_halting_reduction_unconditional` compose the encoding, its
computability, and the halting correspondence via anonymous-constructor pairing
into a named structural property (`CubittPerezWolfEncodingProperty`, line ~810)
— avoiding naked axiom dispatch. This iter-14 pattern (session 346 Stream D)
mirrors the iter-11/12/13 retirement-shape used in the YM pillar
(OSReconstructionWithMassGapProperty, StonesBijectionNontrivialProperty,
BorchersWightmanHKNetProperty).

**Retirement plan.** Co-retires with #1 in the same target file. Requires
Mathlib `Primcodable` instance for the lattice-Hamiltonian description record
+ computable tile-set generation + computable QPE-circuit builder + computable
matrix assembly. None currently in Mathlib.

### 3. `cubitt_perez_wolf_encoding_halting` (Layer 12 + 8-bridge)

**Statement.** `∀ c, (Nat.Partrec.Code.eval c 0).Dom ↔ ¬ (cubitt_perez_wolf_encoding c).hasSpectralGap`.

**Why this is the heart.** The biconditional IS the content of the 146-page
paper. Halting ⇒ QPE detects this and shifts ground-state energy, closing the
gap in the thermodynamic limit. Non-halting ⇒ ground-state energy at 0 but the
first excited state separated by uniform gap Δ > 0 under thermodynamic limit.

**Retirement plan.** Same target file as #1 and #2. Three constructive pieces:
QPE-induced gap-closing direction, frustration-free gap stability under
thermodynamic limit, and the gap-uniform-in-L bound for the non-halting branch.

### 4. `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (Layer 1)

**Statement.** For self-adjoint `T` with spectral measure `E`, if no real in
`(a, b)` lies in `σ(T)`, then `E.pvm.proj S = 0` for every `S ⊆ (a, b)`.

**Why principled.** This is the ⊆-direction of `supp(E) = σ(T)` (Reed-Simon
Vol. I, Thm VII.2). The reverse direction (`SpectralMeasureSupportsSpectrum`,
the `r ∈ σ(T) → E nonzero near r` half) is already proved in PhysProof and used
as the hypothesis `hE_support` to `it_from_bit_bridge`. Encapsulating this
single direction as a principled axiom avoids parameterising every consumer.

**Retirement plan.** Becomes a theorem when Mathlib's
`Mathlib.Analysis.InnerProductSpace.Spectrum` gains the full spectral theorem
for unbounded self-adjoint operators. **Currently NOT registered in
`mathlibDebtItems`** — recommendation: add an entry mirroring the YM Layer-1
spectral-theorem-infrastructure pattern, ~50-200 LOC retirement plan against
the Mathlib spectral theorem.

### 5. `finite_lattice_gap_decidable_axiom` (Layer 1; `private`)

**Statement.** For any finite lattice size `L > 0`,
`ComputablePred (fun desc => desc.finiteVolumeHasGap L)`.

**Why principled.** The finite-volume Hamiltonian `H_L` is a `d^(L²) × d^(L²)`
Hermitian matrix with ℚ[i] entries; its spectral gap is positive iff the
characteristic polynomial has a distinguished simple minimal root, decidable
over ℚ by Sturm-sequence sign-change counting (Yap 2000 Ch. 6).

**Physical importance.** The contrast with `spectral_gap_undecidable`
(thermodynamic limit) is essential: every real material has finitely many atoms,
and finite-size gaps are computable. This axiom names that contrast formally.

**Why `private`.** It is used only inside `SpectralGapUndecidability.lean` by
`finite_lattice_gap_decidable` (line 1144). The `private` qualifier keeps the
boundary tight; it is intentionally not part of the registry.

**Retirement plan.** Blocked by five upstream Mathlib gaps (Polynomial ℚ
`Primcodable`/`Computable`, Matrix ops `Computable`, `Matrix.charpoly`
currently noncomputable, no Sturm-sequence formalization, no `Computable`
ℚ-polynomial GCD). Mathlib v4.30 status. N/A in `mathlibDebtItems` — recommend
keeping `private` until Mathlib infrastructure exists.

## Anomalies

1. **Chapter Plan §7 estimate is stale by 2 axioms (7 → 5).** The
   `DigitalPhysicsBootstrap.lean` axioms `physics_is_computable` and
   `computation_is_physical` were retired pre-HEAD (file's own §"Part IV"
   commentary at lines 459-484 documents this). The "ItFromBitBridge.lean has
   2 axioms" estimate appears to have miscounted: the second name
   (`mathlib_debt_spectralMeasure_Ici_nonzero_of_excited`) is a theorem at
   line 400, not an axiom.
2. **Pillar-criteria.json excludes the file the Chapter Plan §7 leans on.**
   `SpectralGapUndecidability.lean` is NOT in `bootstrap.scope_paths` and is
   listed under `out_of_scope` as *"Cubitt-Perez-Garcia-Wolf undecidability
   (the boundary; not in PhysProof scope to prove)"*. The Chapter Plan §7
   nonetheless treats it as part of the pillar paper. **Recommendation:** §7
   should explicitly state "extended scope" up front; either (a) expand
   `bootstrap.scope_paths` to include `SpectralGapUndecidability.lean`, or
   (b) keep the pillar-criteria as-is and have §7 open by naming the
   extended-scope choice. Option (b) is honest to the framing
   (*"On the OTHER side of the boundary"*); option (a) is honest to the
   honest-count tooling.
3. **One canonical-scope axiom is unregistered.**
   `mathlib_debt_spectralMeasure_vanishes_off_spectrum` is the **only** axiom
   in the canonical `bootstrap.scope_paths` (1 of 5), and it is not in
   `mathlibDebtItems`. Per the charter, this is a Layer-1 spectral-theorem
   infrastructure axiom and belongs in the registry. Adding the entry is a
   ~10-LOC tooling fix; the retirement plan is well-defined (Mathlib's
   unbounded spectral theorem).
4. **The private auxiliary is invisible to most tooling.**
   `finite_lattice_gap_decidable_axiom` is `private`, so `#print axioms`
   from outside the module sees `finite_lattice_gap_decidable` (the theorem)
   and reports it as axiom-discharged against the private axiom name only via
   `collectAxioms`. This is the §4 classifier-discipline reading working as
   intended (the axiom is named, scoped, and documented), but it means the
   `axiom-discharge` detector at the project root will surface the theorem
   path, not the axiom directly. §4 of the paper should note this.
5. **The three CPGW axioms co-retire as a single Layer-12 build piece.**
   Mirrors the YM pillar's "three axioms, one Layer 11 build" pattern
   (OS reconstruction + Wightman reconstruction + Borchers construction).
   `CubittPerezWolf.lean` (NEW) is the Bootstrap-pillar analogue: a single
   file, three retirements, ~3,000-5,000 LOC aggregate, 6-12 month horizon.
6. **No `frontier-research` items in Bootstrap scope.** Unlike the YM pillar
   (where 35 of 50 in-scope axioms are `*Holds.placeholder` Pregeometry
   entries), the Bootstrap pillar's axiom set is entirely retirement-plan-named.
   None of the 5 axioms above is in `frontierResearchItems`. The pillar is
   structurally lighter than YM exactly because it lacks this surface.

## Summary stats for §7 / §10

* **Total Bootstrap-pillar axioms (extended scope): 5.**
* **Canonical-scope axioms: 1** (just `mathlib_debt_spectralMeasure_vanishes_off_spectrum`).
* **CPGW boundary axioms: 3** (all in `SpectralGapUndecidability.lean`, registered in `mathlibDebtItems`).
* **Charter layers represented:** Layer 1 (×2: spectral-theorem infra + Sturm
  decidability) and Layer 12 + 8-bridge (×3: CPGW).
* **None of the 5 are `frontier-research`-tagged.** All have named retirement
  plans, three of them registered.

The paper §7 spotlight should lead with **`cubitt_perez_wolf_encoding` (×12
total uses, the headline boundary axiom)** as the §7 figure-of-merit, with the
co-retiring trio (#1 + #2 + #3) named explicitly as the single Layer-12 build
piece. §10 (Limitations) should add #4 and #5 as the two **non-boundary**
axioms — both Layer-1 spectral / decidability infrastructure with clean
retirement paths.

The single canonical-scope axiom (#4) plus the canonical-scope sorry
`kernel_simulable_by_bf` are the **two** things the canonical Bootstrap pillar
fully owns. The CPGW trio + the private auxiliary are *extended-scope
infrastructure* surrounding the boundary that the Chapter Plan §7 takes as the
paper's right-hand frame.
