# The Axiom Ledger

> What it would take for PhysProof to have zero axioms, and what it would take
> for its theorems to be anchored to experiment. Established session 787
> (2026-08-03). Every number here was measured, not estimated; the method is
> given so each can be re-run.
>
> Companion documents: `docs/YANG-MILLS-CONSTRUCTION.md` (the in-house build
> charter), `docs/AXIOM-DISCHARGE-PROTOCOL.md` (how to retire an axiom
> honestly), `docs/WITNESS-DEPTH.md` (the fifth honest-count dimension),
> `docs/VALIDATION-AS-PROOF.md` (why benchmarks are theorems).

## 0. The headline

**"Zero axioms" is four different questions, and PhysProof was only ever
counting one of them.**

| Trust layer | Size | Retirable? |
|---|---|---|
| Project `axiom` declarations | **163** (L2 66 · L3 28 · L4 68 · L5 1) | Partly — §2 |
| Generated `native_decide` axioms | **0 in every headline anchor** (was 30 max) | **Done s787** — §3 |
| Kernel axioms `propext`, `Classical.choice`, `Quot.sound` | **3** | **No** — floor, not debt |
| Declared gaps (`sorry`) | 7 open + 26 permanent-by-design | 7 yes; 26 never, by design |

The second row is the one nobody was counting. `.axiom-stratification.json`
counts source-level `axiom` declarations. `scripts/detect-kernel-trust-extension.py`
counts *escape sites*. Neither reports what `#print axioms` actually returns —
and on this toolchain `native_decide` mints a **named per-use axiom**
(`Foo._native.native_decide.ax_1_3`), not the single `Lean.ofReduceBool` the
detector's methodology was written against. Generated axioms therefore fell
between the two nets and appeared in no ledger at all.

> **2026-11-09 note (Mischa's ruling 5y in the Stacks review thread).** The table
> at the top of this section is the s787 measurement and is kept as written, like the
> paragraph above. For current values, read the live stores. The session lifecycle
> scripts and make targets regenerate them (`make stratification`, `make axiom-carriers`);
> a `scripts/lake-build.sh` build alone does not.
>
> - **Project `axiom` declarations:** **96** at `2111aff66` — L2 23 · L3 7 · L4 65 ·
>   L5 1 (`.axiom-stratification.json` `stats`, generated 2026-11-07T07:06Z). A
>   comment- and string-stripped scan of `PhysProof/**/*.lean` finds the same 96, in 43
>   files. That scan is a one-off check made for this note, not a committed tool. The
>   count was 101 before the 2026-11-07 integration retired the five G₂/E₈ axioms
>   (`META/claude-integration-2026-11-07/`).
> - **Per-constant axiom closure:** of 69,216 project constants scanned, 68,571 rest
>   only on the kernel three and 645 do not (`.axiom-closure-census.json`, generated
>   2026-11-07T07:08Z).
> - **Declared gaps:** 8 open and 32 permanent-by-design sorrys (`.sorry-db` `stats`,
>   generated 2026-11-07T07:06Z; the file stores it as local time, 00:06, without a zone).
>
> These figures are dated. Re-measure before quoting them, since every landing can move
> them. The "163" in §2's heading and text below is the same s787 count.

## 1. What is actually true today

Measured with a `Lean.collectAxioms` metaprogram over every theorem in the 19
headline anchors named by `.kernel-trust-report.json`:

```
363 theorems      341 pure (93.9%)      0 compiler-trusted      22 impure
```

The 22 break down cleanly and none of them is a surprise:

- **16 permanent-by-design sorrys** — `HonestGaps` 3, `CompressionIntelligence` 3,
  `TaoICM` 3, `Awareness/Sun` 3, `ChiangTest` 2, `SheafOfSorries` 2. These are
  the project's documented admissions. They are *supposed* to be there; closing
  one without a paper revision would falsify the framework.
- **6 Yang-Mills theorems**, and here is the leverage: **every one of them is
  gated by `compact_simple_classification`** (Killing–Cartan). `free_scalar_has_mass_gap`
  additionally carries 17 `freeScalarField_*` axioms;
  `*_unconditional` variants add `constructive_yang_mills_existence_axiom` and
  `os_reconstruction_*`.

> **s919 note (2026-10-06).** Two corrections to this s787 snapshot. Its text
> above is kept as written.
>
> - *Not Killing–Cartan, and not every theorem.* `compact_simple_classification`
>   does gate the `G`-indexed Yang-Mills theorems, through `lieDim` (s919 closure
>   table, `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`). It does not gate
>   `free_scalar_has_mass_gap`: that statement has no `G` binder, and its s919
>   closure (`META/s919-scope/landing/freescalar-refute/ConsumerPrintAxioms.out`) is
>   the kernel three, `bosonGramPerm_cons_laplace` and the 15 `freeScalarField_*`
>   axioms, with no `compact_simple_classification`. s919 also registered the axiom in
>   `degenerateStatementItems` (`PhysProof/Axioms/DegenerateStatements.lean`) as a
>   DEGENERATE statement. As typed it is provable, because `HasDynkinType G τ` never
>   mentions `G`, so it carries no Killing–Cartan content. It stays an axiom, with no
>   count change. Build item RQ-1 (same FOLLOWUPS, §5) restates it with `G`-dependent
>   content; after that restatement it is still an axiom, but no longer a degenerate one.
> - *Free-scalar count and consistency.* The 17 above was the measured count at the
>   time: `PhysProof/Util/AxiomCooccurrence.lean` records 17 declared axioms on this
>   cluster at s789. It became 16 in s904, when
>   `freeScalarField_fieldMap_map_smul_axiom` was retired to a theorem and the refuted
>   `..._map_add_axiom` was replaced by `..._poincareRep_domain_axiom`. The s919
>   measurement of `free_scalar_has_mass_gap`, taken before the s919 FockSpace landing,
>   is that 16: 15 `freeScalarField_*` axioms plus `bosonGramPerm_cons_laplace`, which
>   is not a `freeScalarField_*` axiom. After the landing it is 15. That figure is derived
>   (the 16 minus the retired `bosonGramPerm_cons_laplace`), not compiled, and is to be
>   re-measured after the landing build. Five of the fifteen were jointly inconsistent, because
>   `def massShellRestrictionFn` applied the forward Fourier
>   transform on the forward mass shell. s919 changed the def to the inverse transform
>   and left the axiom texts unchanged. The refutation is frozen in
>   `Physics/QFT/FreeField/ScalarFieldSignDefect.lean`. `bosonGramPerm_cons_laplace`
>   has been a theorem since s919. Under Mathlib's 2π Fourier normalisation the
>   one-particle energy is at least 2πm. That bound is kernel-checked
>   (`FreeScalarSignDefect.repaired_oneParticle_energy_ge`). In the intended model,
>   which is argued on paper and not built in Lean, `hasMassGap m` therefore holds
>   but is not sharp. Whether to change that is an open owner decision.

Reproduce with a scratch file and `lake env lean` (no rebuild needed when the
oleans are current):

```lean
import PhysProof.Foundations.ItFromBit.ItFromBit
#print axioms PhysProof.it_from_bit
```

### The tool that settles any purity question

`assert_pure_kernel` (`PhysProof/Util/AssertPureKernel.lean`) fails the **build**
unless a declaration's transitive axiom closure is exactly the standard three.
It existed with 265 uses and had never been pointed at the AWARENESS capstone,
any Triangle family, or the Yang-Mills continuum limit. Session 787 added **50** guards across twelve headline modules
(bringing the repo total to 273). Sessions 841–842 added **11** more across
the objectivity-bound arc (`ObjectivityBound` ×5, `CausalRecords` ×3,
`EmergenceChain` ×3 — the QD↔Bekenstein chain deliberately routes around the
axiom-discharged `strongSubadditivity`, and the guards pin that design
decision), total 284. Session 845 added **7** on the sharp-constant module
(`ObjectivitySharpness` — the classical-regime bound, its geometric forms, the
GHZ classical instance, and the Bell-pair saturation/sharpness/divide
theorems, same routing discipline), total 291.

*s919 note (2026-10-06):* `strongSubadditivity_axiom` (`DensityOperator.lean`)
has been a theorem since s919, with the same name and statement, and both it and
`strongSubadditivity` are pure kernel. So `strongSubadditivity` is no longer
axiom-discharged. The guards above still pin the chain's routing, but the reason
given for that routing (avoiding an axiom) no longer holds.

**Prefer a guard over a sentence.** Nothing in the build checks a docstring —
which is exactly how `ItFromBit.lean` came to advertise "a complete,
kernel-checked theorem" while `it_from_bit` carried 23 generated axioms.

## 2. The 163 project axioms, split four ways

Only two of these four classes are *work*.

### 2a. Mathematical debt — retire by construction (the large majority)

Provable theorems nobody has written in Lean yet. Data cannot help; only proof
can. Killing–Cartan classification, OS reconstruction,
the five `IsDefEq` Lean4Lean ports, E₈/G₂/Spin10 existence, the unbounded
spectral theorem.

**Highest leverage first.** From `.axiom-stratification.json`'s `trust_scores`,
the number of the 399 graph nodes each axiom sits above (re-measured
2026-08-26, s887 — the s787 table had gone stale: `spectral_theorem_axiom`
was **retired at s726** and no longer exists in the tree; its position is
inherited by the two remaining `SpectralTheorem.lean` axioms):

| Axiom | Nodes | Charter layer |
|---|---|---|
| `su_n_simply_connected_axiom` | 49 | Layer 6 |
| `constructSpectralPVM_domain_scalarMeasure_axiom` — **deleted 2026-09-07 (s902) as kernel-refuted (s807: `domain_secondMoment_characterisation_yields_false` derives `False` from it for every PVM assignment); registry `.refuted-axioms.json` `retired[]`. Not a build target** | 46 (at s887) | Layer 1 |
| `tendsto_product_tfc_axiom` (retired s905; historical row) | Historical: 46 | Layer 1; no longer a declared axiom |
| `stones_theorem_bijection_nontrivial_axiom` — **retired 2026-09-29 by the Linux seat (b17079352, recorded as s917) with a pure-kernel theorem at the same type (`stonesEquivB`); proved independently in the Mac seat's sessions 913–914 (2026-10-03/04, 68b72f3cb and 3af4a3c40) by native Borel spectral evolution and full generator-domain equality** | 43 (at s887; historical) | Layer 1 |
| `KillingFormNegativeDefinite.placeholder` — **the tree's only L5** | 40 | Layer 6 |
| `compact_simple_classification` — **registered DEGENERATE in s919 (`degenerateStatementItems`). As typed it is provable, because `HasDynkinType G τ` never mentions `G`, so it carries no Killing–Cartan content. It stays an axiom. RQ-1 restates it with `G`-dependent content, and after that it is still an axiom, but no longer degenerate** | 40 | Layer 6 |
| `adjointFieldMap_exists_axiom` — **deleted 2026-09-07 as kernel-refuted (prop-2026-09-04-001); repaired s904 as the structure field `adjoint_vector_exists`, so the 30 nodes now rest on a per-constructor obligation, not an axiom** | 30 (at s887) | Layer 2 |
| `transferMatrix_spectral_square_root_exists` — **registered DEGENERATE in s919. As typed it is provable: it asks only for a bare-function square root of a ℂ-homogeneous map. The intended content, a linear, positive, self-adjoint square root on L², is restatement item RQ-4** | 23 | Layer 12 |

**Charter Layer 1 (spectral) + Layer 6 (Killing–Cartan) is the entire
high-leverage core.** Six axioms gate 40–49 nodes apiece, and
Killing–Cartan alone gates every Yang-Mills headline result. Everything else is
a long tail. Note that the single L5 placeholder in the tree
(`KillingFormNegativeDefinite.placeholder`, created s648 by *removing* a fake
proof) is tied for fifth-highest leverage — §2's "check the ledgers before
reading L5 as a regression" note undersold it.

*s919 note (2026-10-06):* in the tree today, the Layer-6 half of this paragraph is
weaker than it reads. `compact_simple_classification` gates the `G`-indexed
Yang-Mills headlines through `lieDim`. It is not in the s919 closure of
`free_scalar_has_mass_gap`, which has no `G` binder (see the §1 note). As stated,
the axiom is provable and has no Killing–Cartan content (see the row annotation
above). So "Killing–Cartan gates every headline" describes the statement RQ-1 would
install, and only for the `G`-indexed headlines. It does not describe the axiom the
tree has now.

Encouraging context: **251 of 399 nodes (62%) already have an empty axiom
closure.** The axiom-free majority exists; what remains is concentrated.

### 2b. Quantitative physics — retire by empirical discharge

A subset of the level-4 axioms assert *bounds, constants, or inequalities*.
Those can be discharged against cited data rather than proved from more
primitive mathematics. This is the least-explored class; §4 gives the mechanism
and the honesty criterion.

### 2c. Frontier conjecture — retires only when the physics settles

58 axioms are listed in `frontierResearchItems`: spinfoam continuum limit,
dimensional emergence, CDT. **No amount of formalization retires these.** They
belong in the same category as the 26 permanent sorrys — declared open
questions, not debt — and reporting them alongside build-queue items makes the
headline "163 axioms" read worse than the situation warrants.

*s919 note (2026-10-06):* the list is not only physics. It already held two
RH-programme placeholders (`ConnesTraceFormulaHolds.placeholder`,
`MontgomeryPairCorrelationHolds.placeholder`). Since s919 it also holds RH itself:
`riemann_hypothesis_axiom : RiemannHypothesis`. That axiom replaced the Mathlib-debt
axiom `berry_keating_operator_existence_axiom`, after s919 proved that axiom's
statement equivalent to RH in pure kernel. Only a proof of RH retires it. The "58"
above is the s787 count; read the live list in `MathLibDebt.lean`.

### 2d. The kernel three — a floor

Anything touching `ℝ` carries `propext`, `Classical.choice`, `Quot.sound`.
Reaching literal zero means abandoning Mathlib's reals for a constructive
development: a rewrite of essentially everything, in exchange for a number.
**Don't.** Report the three; do not chase them.

### The classifier misreports, mechanically

`scripts/axiom-stratification.py` assigns level 2 **only** by membership in
`mathlibDebtItems` (`PhysProof/Axioms/MathLibDebt.lean`) and defaults everything
else to level 4, "Physics Extended."

18 axioms were sitting in that default. A source triage of all 18 (s787) found:

- **Zero are frontier conjectures.** Every one is buildable.
- 14 are level-2 in-house build items, 3 are level-3 established literature, and
  **1 is not an axiom at all** — `contagion.` is a stratification parser artifact
  that matches a continuation line of a diagnostic string literal in `Linter.lean`.
- **13 of the 18 open their docstring with the literal words "Mathlib debt axiom
  (session 23…)"** and yet appear nowhere in `mathlibDebtItems`.

So the default bucket was asserting "the physics is unsettled" about items whose
only obstacle is unwritten Lean — including `spectral_theorem_axiom` and
`su_n_simply_connected_axiom`, two of the most load-bearing axioms in the repo.
The fix is a registry correction, not a script change.

**Applied s787.** Thirteen were added to `mathlibDebtItems` with named in-house
targets and LOC estimates. The stratification moved **L2 53 → 66, L4 81 → 68**;
the headline 163 is unchanged, but it now separates buildable debt from declared-
open physics. Five remain unclassified *deliberately*: `contagion.` (not an
axiom), `correspondence_falsifier_specified_to_H1` (a paper-§6 falsifier CLAUDE.md
preserves by design — the correspondence must be able to fail), and the three
level-3 literature items (`su_n_simply_connected_axiom`, `strong_qd_implies_approx_sbs`,
`gribov_no_global_gauge_axiom`), which want a level-3 route the classifier reaches
only by docstring reference-keyword heuristics.

### A false axiom, found and repaired

The same triage surfaced something worse than an unproved axiom.
`gribov_no_global_gauge_axiom` (session 239) quantified over an **arbitrary**
topology τ on the connection space and concluded no continuous gauge slice
exists. Instantiate at the discrete topology: continuity is free, and the
set-theoretic slice that `IsContinuousGaugeSlice`'s own docstring notes always
exists by choice becomes a continuous one. `False` was derivable.

The physical content lived entirely in a parenthetical — "a topology τ
(*representing the Sobolev W^{k,p} topology*)". The type carried none of it.

Repaired s787 with an opaque `GribovAdmissibleTopology` hypothesis, and the
necessity of that hypothesis is now the **theorem**
`gribov_hypothesis_is_necessary`, which exhibits the offending continuous slice.
Contamination was zero (the consumer had no call sites), but it was live for 548
sessions. **A false axiom is strictly worse than an open one:** everything
downstream is unsound rather than merely unproved.

## 3. What it cost to get compiler trust off the headline results

Recorded because the *reasoning* was the expensive part, not the work.

Session 787 retired 16 `native_decide` sites to kernel `decide` in the headline
closure — enough to take every one of the 19 anchors to zero compiler trust — and
then swept the remaining 88 sites in the wider ItFromBit subtree, of which 46
converted. Every one of the first 16 had an in-file sentence explaining why it
could not be done:

| Claim, as written in the source | Verdict |
|---|---|
| "`bfParse` is well-founded-recursive, so the kernel cannot reduce it" | Half true. It blocks the *elaborator's* `whnf`, so plain `decide` fails — but `decide +kernel` closes all seven sites in ~1s. |
| BF runs at 1200–1250 fuel are "well past" kernel reach | False. **Fuel is an upper bound, not a step count.** The program halts long before exhausting it. Plain `decide`, ~1s, zero axioms. |
| Gribov holds "for any topology τ (representing Sobolev)" | False, and the axiom was inconsistent. |
| `tenRep_dim : Nat.choose 5 2 = 10` needed `native_decide` | False. `decide` and `rfl` both work. (`norm_num` does **not** — no `Nat.choose` extension.) |

Results: `it_from_bit` 26 axioms → 3. `physproof_isAwareRich` 33 → 3.
`tenRep_dim`, `triangleAdmissible_singlet`, `K_hasGap_bounded` → **no axioms at
all**, not even the kernel three. `GapCorrectnessComputation.lean` now builds in
**7 seconds**; its own header still warns of "25 min native_decide rebuilds."

The enabling option is `set_option maxRecDepth` — **trust-free**, unlike
`native_decide` it adds no axiom.

### Where the kernel actually stops (measured, s787)

The old prose said "the kernel cannot run a Brainfuck interpreter." That is false
at the scales this repository actually uses, but it is not false at *every* scale,
and the boundary turns out to be sharp and cheap to state:

| Goal shape | Kernel `decide` |
|---|---|
| Single BF run to ~1250 fuel | ~1 s, zero axioms |
| 16-way case split at 60 fuel each | ~1 s |
| Parse of the 102-instruction program (`bfParse`, WF-recursive) | needs `decide +kernel`, then ~1 s |
| `Nat.choose`, `UInt8` arithmetic sweeps | instant |
| **256 runs × 22000 fuel** ≈ 5.6 M steps (`bitmap_correct_{zero,nonzero}_tail`) | **~20 min, then dies at `whnf`** (500000 heartbeats) |
| **15 872 runs × 600 fuel** ≈ 9.5 M steps (`scanIterFrameCheck`, ×5 theorems) | **~33 min, then dies at `whnf`** |
| `GapCorrectnessStructureNative` (×12) — its own comments record **2,023,680 cases / ~90 min** | **>34 min, no completion** |
| `GapCorrectnessStructureScanChecks` (×23) — its own comments record a **~16 min** `native_decide` pass | **>37 min, no completion** |

So of the 88 remaining sites, **46 convert** and **42 do not**, and the split is
almost perfectly aligned with a decision made eight hundred sessions ago. This
subtree was sharded by compile cost in session 157, after a monolithic file hit
Lean's compiled-code size limit and crashed with exit code 134. The three files
that sharding isolated as "the slow half" — `GapCorrectnessStructureScanChecks`
(23), `GapCorrectnessStructureNative` (12), `GapCorrectnessFrames` (5) — are
exactly the three that stay compiler-trusted. The five it left as ordinary all
converted. **The s157 sharding was already a measurement of this threshold**;
nobody had framed it as one.

The exception is the informative case. `GapCorrectnessComputation.lean` was also
shelved as "heavy", yet 18 of its 20 sites convert in about a second each and
only two do not — and those two carried the *entire* twenty-minute build. So the
file-level sharding was correct about which files were expensive and wrong about
why: it attributed to twenty sites a cost that belonged to two. That is the same
error as the blanket justification, one level up. Cost, like trust, does not
distribute evenly just because the container is uniform.

Every one of the 42 keeps `native_decide` with the measurement recorded rather
than a guess, and every file carries a banner stating its own converted/retained
split, so no single sentence covers sites of different cost again. Nothing headline depends on any of them: they serve the *bitmap*
detector, while `it_from_bit` runs on the *unary* one and its closure is the
standard three.

The threshold sits between roughly **10³ and 10⁶ total interpreter steps**. Both
sides of it were previously covered by one sentence.

**Update, 2026-11-09.** Ten more of the 42 have since moved to the kernel. Session
904 converted eight, four each in `GapCorrectnessStructureNative` and
`GapCorrectnessStructureScanChecks`. On 2026-11-09, `phase6_output_verified` and
`phase6_on_scanResult_verified` moved to `decide +kernel`. They take about 40 ms and
15 ms (measured 2026-10-31), and before the change their own docstrings called
the compiled run kernel-checked. 32 sites remain: 2 in `GapCorrectnessComputation`,
5 in `GapCorrectnessFrames`, 7 in `GapCorrectnessStructureNative` and 18 in
`GapCorrectnessStructureScanChecks`. The environment holds the same 32 generated
axioms. `gapDetectorBitmap_correct` rests on 17 of them (2 / 1 / 14 by module, 23
at session 905), and `assert_native_axiom_count` in `FuelBoundedAgreeBF.lean` pins
that number, so the build fails if it drifts.

The practical lesson is that the cost was never "the kernel is slow at BF." Two
sites carried the entire 20-minute build; with them reverted the same module
compiles in **7 seconds**. A blanket justification covering all 24 sites in that
file hid a spread of more than three orders of magnitude between the cheapest
thing it excused and the dearest. That is the characteristic damage a slogan
does — not only asserting something false, but making a spread invisible by
covering it evenly.

> **The pattern worth carrying forward.** All four claims were *stated reasons*
> that had never been executed. A justification written once at the moment of
> difficulty hardens into a fact that every later reader inherits instead of
> tests — including its own author an hour later. Logged as process experiment
> `pexp-787-01` with a falsifier; see heartbeat 513.

## 4. The empirical half: what "derived from experimental validation" can mean

### The literal reading is a category error, and the repo already proves it

`Measurement.falsifies` is `mt hTheory hViolation : ¬T`. **Every arrow in the
validation scaffold runs experiment → refutation, never experiment → theorem.**
`HonestGaps.is_implies_ought_gap` and the deliberately *partial*
`formula_to_is_closure_via_A4` are the same fact from two other directions.

The naive positive version is axiom-**increasing**: postulating "the measured
value is X" *adds* an axiom. It is also exactly the `conditional-form` pattern
`make conditional-form` flags as specification-not-proof.

### The sound version turns on ℚ

`Measurement.value` and `.uncertainty` are **rational**. Interval containment of
a rational literal interval inside a concrete theoretical bound is a *decidable
arithmetic fact* — `norm_num` or `decide` closes it. The resulting theorem is
unconditional, hypothesis-free, and axiom-free: **the citation carries the
empirical warrant, the kernel carries the inference.**

The repo already does this, twice, unnamed and ungeneralized:
`Foundations/Awareness/Empirical.lean:161` (`physproof_A4_empirical`, nine
PDG/CODATA measurements) and `Foundations/Holography/AreaTheorem.lean:177`
(`gw150914_final_area_exceeds_initial_sum`, `M_f² > M₁² + M₂²` by `norm_num` on
three cited literals).

**The missing layer:** `Measurement.interval : Set ℝ` and
`consistentWith : Set ℝ → Prop`. There is no ℚ-level band predicate anywhere, so
there is currently no Prop in the scaffold that `decide` can close. That is what
`PhysProof/Validation/EmpiricalDischarge.lean` supplies.

### The honesty criterion

A genuine empirical discharge is separated from conditional-form smuggling by:
**the empirical premise must be `decide`/`norm_num`-closable from rational
literals, not an assumed opaque `Prop`.** Necessary but not sufficient — the
certificate must additionally rule out four degeneracies:

- `claim` indexed by the **measured rational value** (`ℚ → Prop`), not a bare
  `Prop`. This is load-bearing: with a bare `Prop`, the derivation field is
  provably equivalent to the claim itself and the certificate is decoration.
- `refutable` — some `q` falsifies the claim (excludes `claim = True`).
- `notTheWindow` — some `q` outside `[lo,hi]` satisfies it (excludes
  `claim = the window`).
- `strict` + `discriminating` — the datum sits strictly inside, and the window
  is not arbitrarily wide relative to the error bar.

### When an empirical discharge actually carries content (s787)

The four fields above rule out fraud. They do not by themselves make a
certificate *interesting* — a claim can pass all of them and still be
`lo ≤ q` wearing a physics name, in which case `derivation` is `fun _ h _ => h`
and the theory side contributed nothing.

A survey of all 276 `Measurement` defs found that `derivation` escapes that
degeneracy in **exactly two situations**, and it is worth stating them as a
selection rule:

1. **Irrational theory edge.** The claim names a real constant the rational
   window must be *proved* to enclose — `2√2` (Tsirelson), `1/√2` (standard
   quantum limit), `ln 2` (Szilard), `log₂ 3` (superdense-coding no-go), `π`
   (Dirac Berry phase). The enclosure is real mathematics that the datum cannot
   supply, and `consistentWith_of_withinBandQ_enclosure` exists precisely to
   carry it. Several of these enclosure lemmas are *already proved* in the
   relevant `Validation/` files, so certifying them types existing content
   rather than inventing it.

2. **Discrete spectrum.** The claim quantifies over a discrete set that the
   window then pins to a single element — "exactly three neutrino generations"
   (LEP `N_ν = 2.9840 ± 0.0082` excluding every other natural number),
   "a Laughlin charge `e/m` for odd `m`" (FQHE `0.33 ± 0.02` and `0.25 ± 0.02`),
   "excludes Brans–Dicke for every `ω ≤ 400`" (PPN `γ`). Here the derivation is
   a genuine ∀-statement over a set the measurement never mentions.

Outside those two shapes, an honest certificate is usually possible but usually
decorative, and the honest thing is to say so in its `honesty_self_audit` rather
than ship it. The existing `junLandauerDischarge` is borderline by this rule and
its docstring admits it.

### The coverage number nobody had measured

Denominator = the physics-contentful stratum (Validation + Physics + Foundations
+ ComputableAnalysis) = **3498** theorems.

| Measure | Count | Share |
|---|---|---|
| Touch a cited `Measurement` in their statement | 711 | 20.3% |
| …outside `Validation/` | 41 / 2407 | **1.7%** |
| Carry a falsifier chain (generous tier-1 ∪ tier-2) | 112 | **3.2%** |
| **Actually take the modus-tollens step** | **19** | **0.54%** |
| Already unconditional rational-arithmetic over cited data | 208 | 5.9% |

276 `Measurement` defs across 74 files; 245 carry a non-empty DOI; 21 are named
in no theorem at all. **283 positive consistency assertions vs 19 completed
refutations — the scaffold is ~15× more often used to say "agrees" than to
refute anything.** `TestablePrediction.falsify` has **zero call sites**: dead API.

Caveats, stated because the numbers are unflattering and should not be
over-trusted either way: "consumes a measurement" is name-occurrence in the
statement, so it counts drift-locks and metadata theorems and is inflated
substantially; tier-2 falsifiers match any negation including in binders, so 112
is generous and **19 is the number to defend**; the 3498 denominator includes
pure infrastructure no measurement could bear on.

**The 208 is the opportunity.** Those theorems are *already* unconditional,
hypothesis-free, axiom-free arithmetic over cited rational literals. They are the
positive direction, already practised, never named. Giving them a type and a
criterion is the whole of the near-term work.

## 5. What it would actually take

**Zero project axioms.** ~81 mathematical (L2+L3) retire by construction. At the
project's measured throughput — 106,788 code LOC over 787 sessions = **136
code-LOC/session** lifetime, ~210 since s397 — the charter's ~100k LOC lands
somewhere in **200–500 sessions**, depending on whether the charter's estimate
counts raw or code lines. That is a floor, not a forecast: the historical rate is
dominated by easier material than Balaban RG (25k LOC alone). The 58 frontier
conjectures do not retire at any LOC cost.

**Zero compiler trust.** Done for the headline set (s787). ~90 `native_decide`
sites remain in the wider BF subtree; the s787 evidence says most are likely
kernel-reducible for the price of `maxRecDepth`.

**Zero kernel axioms.** Not a goal. Report the three.

**Empirical anchoring.** The reachable target is not "all theorems derived from
experiment" — that is unachievable and the repo proves why. It is: *every
physics-contentful theorem is connected to at least one cited `Measurement` by a
falsifier chain, and every quantitative bound is discharged by decidable rational
arithmetic over published literals rather than asserted.* Today that is 3.2% by a
generous count and 0.54% strictly.

### The end state, concretely

- `#print axioms` on every headline returns exactly `[propext, Classical.choice, Quot.sound]` ✅ **achieved s787**
- every such claim is `assert_pure_kernel`-guarded, so it cannot silently stop being true ✅ **50 guards, s787**
- the axiom census separates build-queue debt from declared-open physics ⏳
- every physics-contentful theorem has a falsifier chain to a cited datum ⏳ 3.2%
- remaining open physics lives as *declared* conjectures, never as axioms sitting silently in proof closures ⏳

### The guard that stays

From `docs/AXIOM-DISCHARGE-PROTOCOL.md`, and it is the right instinct:

> **If a session ends with "all axioms discharged": roll back.** That outcome
> implies hidden weakening rather than legitimate progress.

Session 787 is a case in point in both directions. Sixteen axioms genuinely went
away, and the same afternoon a *false* one was found that had been quietly
sitting in the build for 548 sessions. Counting axioms down is not the same as
being right, and the ledger is only worth as much as the honesty of the counting.
