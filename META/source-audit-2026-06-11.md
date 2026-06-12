# PhysProof Full Source-Code Audit — 2026-06-11

**Method.** Two-stage adversarial multi-agent audit (sessions of 2026-06-09 → 06-11).
18 read-only finder agents, each scoped to one surface: 9 Lean subtrees
(292 files / ~182k LOC), 3 Python-script thirds (~170 files / 60k LOC),
shell scripts (53 files / 13.5k LOC), 3 dashboard slices (the 19.2k-line
`shell.js` split in two + worker/API/lib/tests), build system, and a
dedicated security pass. Every critical/high finding was then re-read in
situ by an independent adversarial verifier instructed to refute it
(including hand-constructing Lean witness terms for vacuity/falsity
claims). ~70 agents, ~8.1M subagent tokens. No file was modified; no
builds were run; findings were cross-checked against the project's own
scanners (`.audit-db`, `.conditional-form-report.json`,
`.axiom-discharge-report.json`, `.sorry-db`) so this report contains
what the scanners *miss*, not what they already track.

**Headline numbers.**

| | |
|---|---|
| Total findings | **228** across 18 surfaces |
| Adversarially verified (critical/high) | 46 → **45 confirmed**, 1 killed, 7 severity-revised |
| Confirmed CRITICAL | **1** (logically inconsistent axiom) |
| Confirmed HIGH after revision | **37** |
| Medium/low (unverified, spot-precision ~98% based on the verified sample) | 182 |

**Disposition note.** This is a findings report — nothing has been fixed.
Each finding carries a concrete proposed solution. The one killed finding
and all verifier notes are preserved below for transparency.

---

## Executive summary — eight themes

### 1. One logically inconsistent axiom (the only CRITICAL)

`spectralPVM_exists_axiom` (`PhysProof/Analysis/SpectralTheory/PVMBridge.lean:374`)
asserts, for **every** bounded self-adjoint `T`, an identity that reduces to
`T = E(ℝ) = I` — i.e. every bounded self-adjoint operator equals the
identity. Instantiated at any two distinct self-adjoint operators this
yields `False`: the axiom is not merely vacuous or weak, it is
*inconsistent*, and `bounded_spectral_theorem` (line 405) repackages the
false identity with a docstring claiming the spectral integral. Anything
in the import cone inherits an inconsistent axiom environment — under
`#print axioms` such theorems look "axiom-clean modulo PVMBridge" while
actually being provable-from-False. Verified at high confidence.
**Fix first.** The s635–s645 in-house unbounded-spectrum chapter is the
natural replacement route: restate as `∃ E : PVM, T = ∫ λ dE(λ)` with an
honest opaque-Prop/axiom or sorry, and rebuild the dependents.

### 2. The "permanent admission" sorrys are vacuous or false (capstone honesty)

The project's signature move — pinning a paper's admitted gap to a typed
permanent `sorry` — fails at the statement level in all three capstone
modules:

- `ChiangTest.lean` — both `first_person_voice_tension` and
  `structural_weightiness_gap` have conclusions provable outright with
  degenerate witnesses (`sincere := fun _ => True`; `weighty := (·.P.temperature = S.P.temperature)`).
- `HonestGaps.lean` — `vagueness_ontological_gap` closes by `⟨e.measured, rfl⟩`;
  `is_implies_ought_gap` closes with a degenerate `moral_output`; and
  `predicate_extension_gap` is *provable in the direction that refutes the
  documented Williamson reading* (the crisp biconditional pins the model,
  so extensions are unique — the statement says the opposite of the gap).
- `CompressionIntelligence.lean` — two of three permanent sorrys are
  **false** (counterexample `α := Fin 1`, where `FinDist` is a
  subsingleton), the third trivially provable.

Net: 8 "machine-visible admissions" whose machine content is empty,
inverted, or refutable. This is exactly the s573 vacuous-existential-sorry
trap, invisible to the syntactic detectors. Any loop agent that
"discharges" one of these would falsely close a published admission.
**Fix:** restate each so degenerate witnesses are excluded (per-finding
proposals below), or move the admission to prose and banner the Lean
statement "literal Prop is provable/false — DO NOT prove"; amend the two
papers' Lean-anchor claims accordingly.

### 3. Gaming witnesses and dead hypotheses on the Yang-Mills road

The flagship pillar carries several sorry-free theorems whose proofs do
not engage their physics:

- `uv_stability` (Balaban's theorem!) closed by a gaming witness;
  `BalabanStructuralPackage` fields are trivially-true Props
  (`RenormalizationGroup.lean:305,349`).
- `Wightman_massGap_implies_OS_massGap` concludes independently of its
  hypothesis via `trivialOSTheory` (`Reconstruction.lean:1883`).
- `massGap_implies_clustering_implies_recovery` is definitional
  reflexivity (`HaagKastler.lean:1194`).
- `hasMassGap_implies_vacuumExcitation_impossible` never uses the mass
  gap; `mass_gap_as_impossible_task` has uninstantiable hypotheses
  (`MassGapAsImpossibility.lean:364,180`).
- `logSobolev_implies_spectral_gap` repackages `DirichletFormLink`, which
  IS the conclusion (`CorrelationDecay.lean:1362`).
- `digital_physics_bootstrap` is a P→Q→Q identity
  (`DigitalPhysicsBootstrap.lean:534`); `yang_mills_lattice_mass_gap`
  proves a pure-arithmetic existential (`YangMillsMassGap.lean:466`).

These inflate the honest count exactly where the project's credibility
is staked. Each needs either a real proof, an honest `sorry`, or a
renamed/re-documented statement (proposals per finding).

### 4. Physics statement bugs (wrong formulas, wrong constants)

- `isMaxwellSolution` omits the Minkowski metric — the "Maxwell
  equations" are the Euclidean analogue (`Maxwell.lean:285`).
- `HasDynkinType` root-count formula computes `2·dim` (contradicting its
  own comment table) and never mentions the group `G`
  (`CompactSimple.lean:639,648`).
- `character_orthogonality` takes dimension-inequality where
  representation-inequivalence is required (`Representations.lean:1318`).
- GUT: `weinbergAngle_running` encodes a non-formula for sin²θ_W;
  `anomaly_adjoint` hardcodes `A(adj)=2N` (correct value: 0)
  (`CouplingUnification.lean:255`, `AnomalyCancellation.lean:178`).
- Validation constants: Planck length 10× too large (`DigitalTest.lean:114`);
  magic-state threshold formula evaluates to −0.56 vs claimed 0.8585
  (`QuantumAlgorithmBenchmarksTest.lean:271`); Z-mass drift across files;
  a 90 % CL upper limit encoded as a zero-uncertainty point measurement
  (`GravitonDispersionTest.lean:171`).
- `redundancy_scales_linearly` quantifier-order bug: `C` chosen after `N`,
  so it proves only redundancy ≥ 1 (`Redundancy.lean:318`).
- `silicon_has_band_gap` proves a generic 2-site chain gap — no silicon
  content (`BandGap.lean:899`).

### 5. The honesty pipeline itself has aligned false-negative holes

The four detectors share a declaration-regex blind spot — and it is the
*same* blind spot the Lean findings hide in:

- `detect-conditional-form.py:108` skips all `lemma` and `private theorem`
  declarations (722+ invisible).
- `detect-vacuous.py:91` — same DECL_RE class (private/protected,
  inline attributes).
- `axiom-dependency-matrix.py:215` — `^axiom` misses all 43
  `private axiom` declarations.
- `tautology-audit.py:61` — ~840 declarations invisible.
- `register-axiom-discharged.py:213` recomputes `.sorry-db` stats with
  wrong semantics — corrupts the honest-count headline itself.
- Gates that fail open: `narrative-audit.py --gate` exits 0 when
  `.sorry-db` is missing; `regime-detect.py --loop-gate` can never fail;
  `budget-guard.py --check-pause` fail-open with no limits data.

**Fix:** centralize one battle-tested Lean declaration regex (the
`_heartbeat_re.py` precedent) into e.g. `scripts/_lean_decl_re.py`,
import it from all four detectors + the census scripts; make every
`--gate`/`--strict` path fail *closed*; re-run the full scanner suite
afterwards — expect the honest counts to move.

### 6. Lifecycle and deploy gates that cannot fail

- `end-session.sh:1300` fabricates `BUILD_STATUS=clean` without running
  or verifying a build; `:153` defeats Phase A failure tracking with
  `|| true`; `:476` "halt on CRITICAL regressions" never halts.
- `tests/dashboard-smoke.js:214` — 8/10 assertions incl. all structural
  checks are hardcoded `pass:true`; a blank dashboard deploys (verifier:
  "confirmed and slightly understated").
- `deploy-dashboard.sh:491` — under `set -e` the Layer-2/3 tolerance
  logic is dead code; one transient curl failure aborts mid-KV-sync.
- `.claude/settings.json:14` — briefing-ingestion enforcement hook wired
  to SessionStart, so its Agent-blocking gate never fires;
  `.claude/hooks/auto-emit-build.sh:22` reads `.tool_result` instead of
  `.tool_response` and has never emitted.
- `Makefile:367` `make lint` masks Lean linter compile failures
  (`| tail -3`); `Makefile:268` `make quick` blind-stages repo-wide
  (re-creates the s575 concurrent-committer hazard); `lake-build.sh:61`
  flock timeout falls through and builds *without* the lock.

### 7. Dashboard correctness (one render-killer + a recurring regex class)

- `shell.js:17993` — one transient fetch failure permanently replaces the
  dashboard with an error card (no retry path). HIGH.
- A five-instance **cooked-template-literal regex class**: `\d`/`\s`/`\b`
  written un-doubled inside the HTML template literal arrive in the
  browser as `d`/`s`/backspace — killing `renderErrorBars`
  (`:16441`), the subgraph→GitHub click-through (`:16323`), reference
  dedup (`:10321`), cross-references (`:17426`), and gauge ids (`:12748`).
  Same root cause, one sweep fixes all; add a lint to
  `check-dashboard-build.sh` for `\\[dswb]` patterns inside `HTML_BODY`.
- Worker API: non-atomic KV read-modify-write on the events ring buffer;
  stale ETag on `/api/state`; unvalidated numeric query params → 500s.

### 8. Stale honesty metadata and corrupted references

A broad class of "the code got better, the prose didn't": NARRATIVE
blocks and dashboard metadata claiming open sorrys on files that now
have zero (CorrelationDecay, YangMillsMassGap, SOConnectivity,
GaugeTransformation, Noether, Explore.lean…), pre-s340 "axiom-discharged"
language on the now-genuine AWARENESS capstone (incl. `shell.js:1399`),
disabled `assert_no_sorry` guards justified by stale "still contains
sorry" comments (HilleYosida, GapCorrectness), and **corrupted REFERENCES
enrichment** — wrong DOIs/abstracts attached to key citations (a
lithium-ion-battery DOI on Hall's Lie-groups text, `YangMills2D.lean:96`,
`VExpr.lean:96`). These directly feed the public dashboard. Worth one
dedicated cleanup session driven by `make narrative-audit` plus a new
references-integrity check.

---

## Recommended fix order

1. **`spectralPVM_exists_axiom`** — inconsistent axiom (theme 1). One file, highest stakes.
2. **Detector regex holes + `register-axiom-discharged.py`** (theme 5) — fix the measuring instruments *before* the measured code, then re-scan.
3. **The 8 vacuous/false permanent-admission statements** (theme 2) — restate or banner; sync papers.
4. **Lifecycle gates** (theme 6): `end-session.sh` ×3, `dashboard-smoke.js`, `deploy-dashboard.sh`, the two `.claude` hooks, `make lint`/`quick`, `lake-build.sh` lock fall-through.
5. **Yang-Mills gaming witnesses** (theme 3) — re-open as honest sorrys or rename; this changes the honest count, which is the point.
6. **Physics statement bugs** (theme 4) — mechanical fixes, high embarrassment-value per line.
7. **Dashboard render-killer + cooked-regex sweep** (theme 7).
8. **Stale-metadata cleanup session** (theme 8).

---

## Surface summary

| Surface | Findings | crit | high | med | low | verified |
|---|---|---|---|---|---|---|
| Lean — Awareness & Metatheory capstones | 13 | 0 | 5 | 7 | 1 | 6 |
| Lean — Analysis (M–Z: spectral theory, functional integral) | 8 | 1 | 1 | 5 | 1 | 3 |
| Lean — Analysis (A–L) | 10 | 0 | 1 | 4 | 5 | 1 |
| Lean — Physics (M–Z: QFT axioms, constructive QFT) | 13 | 0 | 5 | 6 | 2 | 5 |
| Lean — Physics (A–L: classical, cosmology, GUT, condensed matter) | 12 | 0 | 3 | 6 | 3 | 3 |
| Lean — Foundations (non-capstone) | 13 | 0 | 5 | 6 | 2 | 6 |
| Lean — Validation | 11 | 0 | 2 | 5 | 4 | 2 |
| Lean — Targets, Axioms & misc | 16 | 0 | 2 | 8 | 6 | 2 |
| Lean — Algebra, Geometry & Wheeler | 13 | 0 | 3 | 5 | 5 | 3 |
| Python scripts (a–d: incl. the four honesty detectors) | 15 | 0 | 3 | 8 | 4 | 3 |
| Python scripts (e–o) | 17 | 0 | 0 | 8 | 9 | 1 |
| Python scripts (p–z) | 13 | 0 | 1 | 8 | 4 | 2 |
| Shell scripts | 16 | 0 | 3 | 9 | 4 | 4 |
| Build system (Makefile, hooks, deploy wiring) | 15 | 0 | 2 | 9 | 4 | 2 |
| Dashboard — Worker API, libs & tests | 15 | 0 | 1 | 4 | 10 | 1 |
| Dashboard — shell.js (lines 1–9600) | 7 | 0 | 0 | 2 | 5 | 0 |
| Dashboard — shell.js (lines 9600–end) | 12 | 0 | 1 | 8 | 3 | 2 |
| Security pass | 9 | 0 | 0 | 3 | 6 | 0 |

---

## Detailed findings

Status legend: **✓ confirmed** (adversarial verifier re-read the code and the finding survived), **✗ killed** (refuted — listed in Appendix A), **○ unverified** (medium/low; not individually re-verified).


### Lean — Awareness & Metatheory capstones

#### 1. [HIGH] `PhysProof/Foundations/Metatheory/ChiangTest.lean:389` — Both 'permanent honest-gap' sorrys have trivially provable conclusions, so the admissions are semantically vacuous

*✓ confirmed (high)* · category: honesty

The module claims these two sorrys are 'the ONLY non-tautological content' and that their statements are non-vacuous. But both conclusions are provable outright, without using the hypotheses. first_person_voice_tension: take sincere := fun _ => True (the LEM disjunct '∀ d, sincere d ∨ ¬ sincere d' is then Or.inl trivial) and voice_benchmark := ⟨⟨0,0,1⟩ :: S.benchmark.experiments, cons_ne_nil ..⟩, which differs from S.benchmark by list length. structural_weightiness_gap: take weighty := fun X => X.P.temperature = S.P.temperature and T := S with temperature bumped by 1. So the 'admission that the shape does not close' is false — the shape closes trivially; the sorry encodes no gap, and any loop agent that discharges it would falsely 'close' Chiang's C4/C2. This is exactly the s573 vacuous-existential-sorry trap (memory: project_vacuous_existential_sorry_trap) that the syntactic detect-vacuous scanner cannot see.

```
∃ (sincere : List S.A.sym → Prop) (voice_benchmark : EmpiricalBenchmark), (∀ d : List S.A.sym, sincere d ∨ ¬ sincere d) ∧ voice_benchmark ≠ S.benchmark := by sorry  …  ∃ (weighty : PhysicalAwareSystem → Prop), weighty S ∧ ∃ T : PhysicalAwareSystem, ¬ weighty T := by sorry
```

**Proposed solution:** Restate so degenerate witnesses are excluded (e.g. as a provable underdetermination/non-derivability statement in the Separation.lean style, or a negative meta-claim), or keep the gap prose-only; at minimum correct the NARRATIVE/docstring claims that the statements are non-vacuous, noting the literal Prop is provable and the sorry is symbolic.

**Verifier note:** Verified by constructing the witnesses from Core.lean: sincere := fun _ => True gives the LEM disjunct by Or.inl trivial, a benchmark with one prepended ⟨0,0,1⟩ experiment differs by list length (EmpiricalBenchmark has no other constraints), and weighty := experiments-length-equality with a length-perturbed T proves structural_weightiness_gap (PhysicalAwareSystem has no Prop invariants) — so both 'the shape does not close' admissions are provable theorems; the permanent-by-design idiom covers the sorrys' existence, not statement vacuity, and unlike CompressionIntelligence's CANDID NOTE, ChiangTest carries no weak-shadow disclaimer, making this exactly the project's own s573 vacuous-existential trap.

#### 2. [HIGH] `PhysProof/Foundations/Metatheory/HonestGaps.lean:154` — is_implies_ought_gap and vagueness_ontological_gap are trivially provable; vagueness closes by ⟨e.measured, rfl⟩

*✓ confirmed (high)* · category: honesty

vagueness_ontological_gap's conclusion is '∀ e ∈ bench.experiments, ∃ r : ℝ, e.measured = r' — but BenchmarkExperiment.measured : ℝ (Core.lean:115-116), so 'fun _ e _ => ⟨e.measured, rfl⟩' proves it. The formalization cannot express ontological vagueness because the type already assumes a crisp ℝ. is_implies_ought_gap has the same shape as the ChiangTest sorrys: moral_output := fun _ => True plus a longer-experiments benchmark proves the conclusion without the EmpiricallyAnchored hypothesis. Both 'permanent admissions' therefore pin sorrys to propositions that are theorems, so the machine-checkable admission content is empty — only the prose carries the gap, contrary to the module's framing that the typed statement makes the gap 'machine-visible'.

```
∀ e ∈ bench.experiments, ∃ r : ℝ, e.measured = r := by sorry
```

**Proposed solution:** Per the module's own escape-hatch policy, add a documented note that the literal statements are provable trivialities (the gap lives in the un-formalizability), or restate: e.g. vagueness as 'no FinDist/ℝ-valued refinement of a fuzzy-measured benchmark exists' over a type that actually permits non-crisp measurement.

**Verifier note:** Confirmed: BenchmarkExperiment.measured : ℝ (Core.lean:116) so fun _ e _ => ⟨e.measured, rfl⟩ closes vagueness_ontological_gap outright, and is_implies_ought_gap closes via moral_output := fun _ => True plus a length-extended benchmark without touching the EmpiricallyAnchored hypothesis — both 'permanent admissions' pin sorrys to provable propositions, so the machine-checkable admission content is empty, contrary to the module's 'machine-visible' framing.

#### 3. [HIGH] `PhysProof/Foundations/Metatheory/HonestGaps.lean:123` — predicate_extension_gap is a TRUE, easily provable statement — its provability refutes the documented 'Williamson says NO' reading

*✓ confirmed (high)* · category: correctness

The statement says: any two Boolean models with (∀ x, model x = true ↔ pred x) are equal. This is provable constructively (funext + Bool case analysis: the iffs pin every model x). The docstring claims 'Williamson (1994) argues NO: two distinct classical models can realize the same intension' and the sorry 'is the admission that PhysProof does not prove extensions unique' — but extensions ARE unique under this hypothesis, because the crisp biconditional fully determines the model. The formalization states the opposite of the intended gap: it is a triviality of Bool extensionality, not an open uniqueness question, so a future session could 'close' the §8 admission with a 5-line proof, falsifying the paper's framework on the project's own terms.

```
∀ (model1 model2 : List A.sym → Bool), (∀ x, model1 x = true ↔ pred x) → (∀ x, model2 x = true ↔ pred x) → model1 = model2 := by sorry
```

**Proposed solution:** Restate so the intension genuinely underdetermines the extension — e.g. models constrained only on a decidable fragment of pred (borderline cases unconstrained), where two distinct models provably exist; or invert the statement to assert existence of two distinct realizers and prove it, recording Williamson's point as a theorem instead of a mis-typed sorry.

**Verifier note:** I verified the proof myself: funext x, then Bool case analysis — model1 x = true forces pred x via h1 hence model2 x = true via h2, and model1 x = false forces model2 x = false (model2 x = true would give pred x hence model1 x = true, contradiction) — so the statement is a constructive triviality of Bool extensionality whose provability is the OPPOSITE of the documented Williamson reading ('two distinct classical models can realize the same intension'); a 5-line discharge would falsify the §8 admission on the project's own terms.

#### 4. [HIGH] `PhysProof/Foundations/Metatheory/CompressionIntelligence.lean:335` — Two of the three permanent sorrys are FALSE statements (counterexample α := Fin 1); the third is trivially provable

*✓ confirmed (high)* · category: correctness

FinDist (Fin 1) is a subsingleton (sum_one forces prob ≡ 1; remaining fields are Props), so for α := Fin 1 the conclusion 'understands p ∧ ∃ r, ¬ understands r' is unsatisfiable (the only r is p), while the hypotheses are satisfiable (q = p has prob 1 > 0). Hence compression_is_not_understanding and loss_minimization_is_not_agency, which universally quantify over {α : Type} [Fintype α], are refutable — false statements held under permanent sorry, violating the Statement Verification Protocol (counterexample search). optimal_compressor_unrealizable is conversely trivially provable (FinDist α forces α nonempty, so const-0/const-1 length functions differ; attainsOptimum := (· = const 0)). The NARRATIVE's 'CANDID NOTE' admits the statements are 'weak shadows' but asserts they are 'non-vacuous' — two are false and one is a triviality, which is a different and worse defect than weakness.

```
∀ {α : Type} [Fintype α] (p q : FinDist α), (∀ i, 0 < q.prob i) → ∃ understands : FinDist α → Prop, understands p ∧ ∃ r : FinDist α, ¬ understands r := by sorry
```

**Proposed solution:** Add a cardinality side-condition (e.g. requiring two distinct distributions) only if a non-degenerate restatement is found; otherwise restate the gaps as provable underdetermination results or retract the typed forms to prose, and fix the NARRATIVE's non-vacuity claim. Do not leave refutable ∀-statements as permanent sorrys.

**Verifier note:** Confirmed: FinDist (ShannonEntropy.lean:90) is prob/nonneg/sum_one, so FinDist (Fin 1) is a subsingleton (the Fin-1 sum pins prob ≡ 1; other fields are Props), making 'understands p ∧ ∃ r, ¬ understands r' unsatisfiable while the hypotheses hold — compression_is_not_understanding and loss_minimization_is_not_agency are FALSE statements under sorry (sorryAx-backed refutable props, violating the Statement Verification Protocol and the header's 'non-contradictory' claim) — while optimal_compressor_unrealizable quantifies over α → ℕ where const-0 vs const-1 on the FinDist-forced-nonempty α proves it trivially; the CANDID NOTE concedes weakness but not falsity, which is a strictly worse defect.

#### 5. [HIGH] `PhysProof/Foundations/Metatheory/Soundness.lean:463` — self_verification_chain: conclusion provable by the empty BF program, two of three 'chain links' unused, docstring claims a sorry that does not exist

*✓ confirmed (high)* · category: honesty

The flagship 'self-verification chain' theorem concludes only '∃ prog inp bfFuel output, bfRunOnInput prog inp bfFuel = some output' — already proven outright three declarations earlier by ⟨[], [], 0, [], rfl⟩ (verified_typeCheck_bf_simulable). The hypotheses h_sound and h_itfrombit are never used; h_bf is applied at one arbitrary instance. The docstring claims 'If any link were wrong, the loop would fail' and 'The `sorry` here is the conjunction of all the sorry'd links in the chain' — but the body has no sorry, and the conclusion is insensitive to every link, so the theorem verifies nothing about the chain. This is the conditional-form pattern (hypothesis h_bf literally contains the conclusion) on a marquee self-reference claim, and it is not in .conditional-form-report.json.

```
-- The `sorry` here is the conjunction of all the sorry'd links in the chain. … ∃ (prog : List BFInstruction) (inp : List UInt8) (bfFuel : Nat) (output : List UInt8), bfRunOnInput prog inp bfFuel = some output := by
```

**Proposed solution:** Either strengthen the conclusion to the real composite claim (BF output decodes to the typeCheck verdict on the It-from-Bit declarations, using all three hypotheses) with an honest sorry, or demote this to a documented `example`/remove it; fix the stale 'The sorry here…' docstring either way.

**Verifier note:** All four sub-claims verified at Soundness.lean:441-489: the body is obtain/exact with NO sorry despite the docstring's 'The sorry here is the conjunction of all the sorry'd links', h_sound and h_itfrombit are never used, the conclusion is exactly verified_typeCheck_bf_simulable's trivially-witnessed claim (⟨[], [], 0, [], rfl⟩, line 433), and self_verification_chain is absent from .conditional-form-report.json; the conditional-form shape was previously noted in .file-confidence-shards/B.md:125-128 but the actively false docstring and the detector miss remain unaddressed, so this is not 'already handled'.

#### 6. [MEDIUM] `PhysProof/Foundations/Awareness/FixedPoint.lean:80` — HasKleeneFixedPoint quantifies over ALL operators F (not computable ones) — false for any non-degenerate interpreter, so the documented intended-level retirement path is mathematically impossible

*✓ confirmed (high)* · category: correctness *(severity revised high→medium by verifier)*

Kleene's SRT holds only for computable operators on codes. The def quantifies over arbitrary F : List sym → List sym. Classically, for any interpreter with two extensionally distinct code behaviours B(c₀) ≠ B(c₁), the (non-computable) operator F c := if B(c) = B(c₀) then c₁ else c₀ has no fixed point, so HasKleeneFixedPoint S forces the interpreter to be behaviourally constant in its code argument. The current proofs are honest only because the stub interp is constant []. But the docstrings promise an INTENDED witness level via 'Mathlib's Nat.Partrec.Code.fixed_point₂ via the ItFromBit compiler bridge' — that theorem requires computability of F and cannot prove this statement for a real universal interpreter; the carry-forward work item is unprovable as typed.

```
def HasKleeneFixedPoint (S : PhysicalAwareSystem) : Prop :=
  ∀ F : List S.A.sym → List S.A.sym,
    ∃ c : List S.A.sym, ∀ input : List S.A.sym,
      S.f.interp c input = S.f.interp (F c) input
```

**Proposed solution:** Restrict the quantifier to a computability-bounded class (e.g. F factoring through a Nat.Partrec.Code embedding of the alphabetizer, or an explicit 'Computable' side structure), so the predicate matches SRT and the fixed_point₂ retirement path becomes possible; update both theorems' witness-depth notes.

**Verifier note:** Math verified: with classical decidability the operator F c := if B(c)=B(c₀) then c₁ else c₀ has no fixed point whenever two codes differ behaviorally, so HasKleeneFixedPoint S is equivalent to 'the interpreter is behaviorally code-constant' — false for any real universal interpreter — and the dashboard header (line 9) plus docstrings (lines 59-64, 97-104) do promise an intended-level retirement via Nat.Partrec.Code.fixed_point₂ that requires computable F and is impossible as typed; downgraded one level because the current stub-level proofs are honest and explicitly flagged (witness-depth notes), so the damage today is a misformalized SRT predicate and an unprovable carry-forward item, not a false or dishonest theorem.

#### 7. [MEDIUM] `PhysProof/Foundations/Metatheory/Soundness.lean:371` — typeCheck_rm_simulable / verified_typeCheck_bf_simulable: names claim simulation of typeCheck; types prove only that something halts, independent of every binder

*○ unverified* · category: honesty

Both theorem statements never mention typeCheck: typeCheck_rm_simulable proves '∃ rm, ∀ env decl fuel, ∃ states, rmRun rm … = some finalState' (witnessed by a one-instruction halt machine) and verified_typeCheck_bf_simulable proves the empty-program version; the (env, decl, fuel) binders are unused and the conclusions are constants in them. The docstrings DO disclose the weakness ('This is a WEAK statement'), but the names — which are what flow into the dashboard, the recently-proven lists, and the kernel_simulable_by_bf narrative — assert a simulability relation between typeCheck and RM/BF that the types do not state at any strength.

```
theorem verified_typeCheck_bf_simulable :
    ∀ (env : VEnv) (decl : VConstant) (fuel : Nat),
    ∃ (prog : List BFInstruction) … bfRunOnInput prog inp bfFuel = some output … exact ⟨[], [], 0, [], rfl⟩
```

**Proposed solution:** Rename to something honest (e.g. rm_halting_exists / bf_halting_exists) and add *_unconditional companions stating the genuine simulation-correctness claims (decodeResult finalState = typeCheck env decl fuel) as documented sorrys, per the project's own witness-depth convention.

#### 8. [MEDIUM] `PhysProof/Foundations/Metatheory/Soundness.lean:254` — IsDefEq.uniq axiom asserts type uniqueness at a knowingly wrong universe (sort (.param 0)) — documented discharge path cannot ever validate it

*○ unverified* · category: correctness

The axiom concludes 'IsDefEq env n ctx α β (VExpr.sort (.param 0))' and its own comment admits 'the universe level in the conclusion is a placeholder. The actual statement says α ≡ β at their common sort'. An axiom with a statement known not to match the upstream theorem can never be discharged by the named adapter route (Lean4Lean's IsDefEq.uniq proves a different proposition), and meanwhile downstream code may use the artificially-specific 'sort (.param 0)' form to derive conclusions the real metatheory does not license (e.g. in environments with zero universe parameters, where param 0 is out of scope).

```
IsDefEq env n ctx α β (VExpr.sort (.param 0))
    -- Note: the universe level in the conclusion is a placeholder.
```

**Proposed solution:** Restate the axiom with the existentially quantified common sort ('∃ u, HasType env n ctx α (.sort u) ∧ HasType … β (.sort u) ∧ IsDefEq … α β (.sort u)') matching the upstream statement, so the discharge path is actually executable.

#### 9. [MEDIUM] `PhysProof/Foundations/Metatheory/SheafOfSorries.lean:169` — Five s468 _unconditional companions assert Nonempty of OPAQUE axiom-Props for all inputs — undischargeable in principle, despite docstrings promising concrete LOC build targets

*○ unverified* · category: honesty

H0/H1/H2_…_unconditional and the two falsifier companions each state 'Nonempty (Hk_…_axiom G classify)' universally over all DAGs and classifiers, where the Hk axioms are opaque Prop-valued constants with no definition. No amount of building AlexandrovSheaf.lean (~800 LOC) or CechSetCohomology.lean (~1200 LOC) can inhabit an uninterpreted constant — discharge would require new axioms, so the promised retirement paths are fake intent (exactly the s579 'AVOID' companion pattern in META/hardening-dossier-s579.md). Worse, the falsifier companions assert the falsifier propositions hold in EVERY instance, while the original axioms' docstrings say they are 'deliberately NOT proved' because the correspondence is supposed to be able to fail — the companion semantics contradict the falsifier semantics.

```
theorem H0_global_sections_unconditional (G : ModuleDAG) (classify : ClassifierRestriction) : Nonempty (H0_global_sections_axiom G classify) := by sorry
```

**Proposed solution:** Delete the five companions (the axioms alone are the honest 'stated, not attempted' idiom per the module's design), or replace the opaque axiom-schemas with definitional Props that a future cohomology build could actually inhabit; record the change in .sorry-db.

#### 10. [MEDIUM] `PhysProof/Foundations/Awareness/PhysProof.lean:382` — Stale pre-s340 'axiom-discharged / sorry-bodied' claims persist in dashboard metadata and docstrings across four Awareness files

*○ unverified* · category: consistency

Multiple dashboard-facing texts still describe the retired axiom architecture: PhysProof.lean's physproof_isAware_unconditional docstring says the artefact 'still discharges the conditional capstone physproof_isAware via the four instance-specific axioms above' (no axioms remain in the file since s340) and its @dashboard desc says 'discharged against four named axioms … _unconditional companion whose body is sorry' (sorry-free since s258); Core.lean's module docstring (lines 38-41) says the companion is 'axiom-discharged against four named side-axioms … with a `sorry` body'; FixedPoint.lean's @dashboard desc/diffRationale still list 'one instance-specific axiom + one conditional theorem (axiom-discharged)'; A4Invariance.lean's @dashboard diffRationale says 'one sorry-bodied invariance theorem' and its relevance says 'The sorry is tagged pre-registered-test-set' though the theorem is closed. These blocks feed the live dashboard nodes, so the published description of the project's flagship capstone misstates its honest-count status in both directions.

```
"still discharges the conditional capstone `physproof_isAware` via the four instance-specific axioms above" (PhysProof.lean 384-386); "plus an honest `*_unconditional` companion with a `sorry` body" (Core.lean 40-41); "a `sorry`-bodied invariance theorem" (A4Invariance.lean @dashboard diffRationale)
```

**Proposed solution:** Sweep the four files' @dashboard blocks and docstrings to the post-s340 reality (genuine stub-level theorems, no instance axioms, sorry-free companions); the narrative-audit drift checker should be extended to cover @dashboard desc fields, not only NARRATIVE blocks.

#### 11. [MEDIUM] `PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean:183` — Diagonalisation exhibit's load-bearing citation points at honest_count_pipeline_live_axiom, which was retired in s340 and no longer exists

*○ unverified* · category: consistency

The module's own reading guide says the load-bearing content is the exhibit citations, not the rfl bijection. Yet the .vacuous bucket's canonical exhibit (diagonalisation_exhibit, plus the header table at line 44, the 'What this module does NOT do' section at line 69, and the NARRATIVE) cites 'the Searle-boundary axiom honest_count_pipeline_live_axiom in Foundations/Awareness/PhysProof.lean, which cannot be retired' — but that axiom WAS retired to the theorem honest_count_pipeline_live in session 340 (PhysProof.lean line 250 documents the retirement). The declared canonical witness of the Diagonalisation phenomenon is a dangling reference, and the 'cannot be retired / PERMANENT by design' claim is factually contradicted elsewhere in the same library.

```
"is the Searle-boundary axiom `honest_count_pipeline_live_axiom` in `Foundations/Awareness/PhysProof.lean`, which cannot be retired" — vs PhysProof.lean:250 "**What was retired.** The previous `honest_count_pipeline_live_axiom`"
```

**Proposed solution:** Update the exhibit docstring, header table, and NARRATIVE to cite the surviving artefact (the documented permanent extra-Lean engineering boundary in honest_count_pipeline_live's docstring), or pick a new canonical .vacuous exhibit; reconcile the 'permanent axiom' framing with the s340 retirement.

#### 12. [MEDIUM] `PhysProof/Foundations/Metatheory/VExpr.lean:96` — REFERENCES blocks carry corrupted enrichment: wrong abstracts, DOIs, and arXiv IDs attached to the project's key metatheory citations

*○ unverified* · category: correctness

The auto-enriched REFERENCES block attaches the abstract of an unrelated LiDAR semantic-segmentation paper (arXiv 2407.07171) and DOI 10.29327/5416256 to 'Carneiro 2024, Lean4Lean (arXiv:2403.14064)'; 'Carneiro 2019' (the Lean type-theory thesis) gets an atmospheric-chemistry DOI (10.5194/acp-2019-578-rc1) and a Hasofer-Lind reliability-index abstract; Coquand & Abel 2020 gets a 1992 Cambridge book-chapter DOI. Soundness.lean (lines 71-85) repeats the LiDAR mismatch and attributes a 2012 finite-tape-Turing arXiv abstract and a Brill DOI to Church 1936. These blocks feed the dashboard's public reference display (enrich-references.py pipeline), so the project's foundational citations render with someone else's metadata.

```
PAPER: Carneiro 2024 … arxiv: 2407.07171v3  abstract: The costly and time-consuming annotation process to produce large training sets for modelling semantic LiDAR segmentation methods…
```

**Proposed solution:** Strip the bogus doi/arxiv/abstract/open_access fields from the REFERENCES blocks in VExpr.lean and Soundness.lean (keep the correct urls), and add a sanity check to enrich-references.py that rejects Crossref/S2 matches whose titles do not fuzzy-match the citation line.

#### 13. [LOW] `PhysProof/Foundations/Awareness/Empirical.lean:158` — rydberg_relative_agreement docstring and dashboard desc assert 5.4e-4 agreement; the Lean theorem proves only the 3% bound

*○ unverified* · category: honesty

The headline empirical claim is stated in the docstring and @dashboard desc as 'agree to a relative 5.4e-4' / 'tracks the Parthey 2011 measurement to 5.4e-4', but the theorem's type proves only |pred − meas| ≤ (3/100)·value. The 5.4e-4 figure is prose-only and not machine-checked, in a module whose whole point is moving A4 from vacuous to kernel-checked empirical content. Mild name/docstring-vs-type drift, flagged because this is the designated 'genuine empirical core' of the AWARENESS capstone.

```
"agree to a relative `5.4e-4`, comfortably inside the paper's 3% budget" — vs the type: |rydbergPrediction_1s_2s - hydrogen_1s_2s.value| ≤ (3 / 100) * hydrogen_1s_2s.value
```

**Proposed solution:** Tighten the proved bound to the actual relative deviation (e.g. ≤ (6/10000)·value, provable by the same norm_num route) or add a second theorem proving the 5.4e-4-level bound, so the advertised number is kernel-checked.


### Lean — Analysis (M–Z: spectral theory, functional integral)

#### 14. [CRITICAL] `PhysProof/Analysis/SpectralTheory/PVMBridge.lean:374` — spectralPVM_exists_axiom is logically inconsistent (asserts T = I for every bounded self-adjoint T)

*✓ confirmed (high)* · category: correctness

The axiom states ∃ E, ∀ x y, ⟨x, Ty⟩ = E.scalarMeasure x y Set.univ. But scalarMeasure x y S := ⟨x, (E.proj S).toClm y⟩ (SpectralMeasure.lean:188) and EVERY ProjectionValuedMeasure satisfies proj_univ : proj univ = OrthogonalProjection.id (SpectralMeasure.lean:176), whose toClm is ContinuousLinearMap.id (SpectralMeasure.lean:134-137). So regardless of which E the existential picks, the RHS is ⟨x, y⟩, and the axiom asserts ⟨x, Ty⟩ = ⟨x, y⟩ — i.e. T = I — for EVERY bounded self-adjoint T. Instantiating H := ℂ and T := ⟨0, by simp⟩ (the zero operator is BoundedSelfAdjoint, which is just a CLM + self_adjoint field, PVMBridge.lean:190-195) yields ∀ x y : ℂ, 0 = ⟨x, y⟩; at x = y = 1 this gives 0 = 1, so False is derivable. Every module importing PVMBridge (SpectralTheorem.lean via spectralPVM at line 268, StonesTheorem, Targets/RiemannHypothesis.lean) has an inconsistent axiom environment. The intended statement was the spectral integral ⟨x,Ty⟩ = ∫ λ d⟨x,E(λ)y⟩ (the docstring even writes 'T = ∫ λ dE(λ)'), not the measure of univ. Not tracked: zero hits in .audit-db and docs/ for spectralPVM_exists_axiom; the file header claims integrity: 100, findings: 0.

```
private axiom spectralPVM_exists_axiom (T : BoundedSelfAdjoint H) :
    ∃ (E : ProjectionValuedMeasure H),
      ∀ (x y : H), @inner ℂ H _ x (T.toClm y) =
        E.scalarMeasure x y (Set.univ)
```

**Proposed solution:** Restate the axiom as the genuine spectral representation, e.g. a Represents-style predicate (⟨x,Ty⟩ = ⟨x, (∫λ dE)y⟩ via integralBounded/integralUnbounded idℂ, as SpectralTheorem.lean:194 already does correctly) or moment identities over intervals — never scalarMeasure of univ. Then re-verify every downstream consumer of spectralPVM/bounded_spectral_theorem.

**Verifier note:** Verified from source: scalarMeasure (SpectralMeasure.lean:188) + mandatory proj_univ field (line 176) + OrthogonalProjection.id.toClm = CLM.id (lines 134-137) force the RHS to ⟨x,y⟩ for ANY E, so the axiom asserts T = I for every BoundedSelfAdjoint T; instantiating H := ℂ, T := ⟨0, by simp⟩ yields 0 = ⟨1,1⟩ = 1, so False is derivable — genuinely inconsistent, exploitable downstream via the public bounded_spectral_theorem despite the axiom being private, untracked in .axiom-stratification.json/.sorry-db/docs (file-confidence audit even rated it 'principled'), and not the Mathlib-debt idiom since that idiom requires a true statement.

#### 15. [HIGH] `PhysProof/Analysis/SpectralTheory/PVMBridge.lean:405` — bounded_spectral_theorem states a false identity (T = E(ℝ) = I) and its docstring claims the spectral integral

*✓ confirmed (high)* · category: honesty

The public theorem named 'bounded_spectral_theorem' concludes ∀ x y, ⟨x,Ty⟩ = (spectralPVM T).scalarMeasure x y Set.univ, which by proj_univ unfolds to ⟨x,Ty⟩ = ⟨x,y⟩ — mathematically false for any T ≠ I, and only 'provable' because the upstream axiom is inconsistent. The docstring claims '⟨x, Ty⟩ = ∫ λ d⟨x, E(λ)y⟩', which is NOT what the type says (no λ-weighting; the measure of all of ℝ is the identity). Anything citing this theorem as 'the bounded spectral theorem' inherits a false statement under an honest-sounding name.

```
theorem bounded_spectral_theorem (T : BoundedSelfAdjoint H) :
    ∀ (x y : H), @inner ℂ H _ x (T.toClm y) =
      (spectralPVM T).scalarMeasure x y (Set.univ) :=
  (spectralPVM_exists T).choose_spec
```

**Proposed solution:** Restate alongside the fixed axiom (finding 1) as a weighted spectral-integral identity; until then, rename/flag the current statement so it cannot be cited as the spectral theorem.

**Verifier note:** Confirmed at PVMBridge.lean:401-408: the public theorem's type asserts ⟨x,Ty⟩ = scalarMeasure x y univ, which unfolds (via proj_univ) to ⟨x,y⟩ — false for any T ≠ I and 'proved' only by choose_spec on the inconsistent axiom — while the docstring claims the λ-weighted spectral integral ∫ λ d⟨x,E(λ)y⟩ that the type does not state; a false public statement under the honest name 'bounded_spectral_theorem'.

#### 16. [MEDIUM] `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:434` — OSHamiltonian_axiom has a trivially inhabitable type — the axiom carries zero mathematical content

*✓ confirmed (medium)* · category: honesty *(severity revised high→medium by verifier)*

The axiom's type is a bare function OSHilbertSpace rp → OSHilbertSpace rp, which is inhabited by `id` — no axiom is needed at all. The docstring claims it provides 'a Hamiltonian operator ... H ≥ 0 ... generator of Euclidean time translations', but the type carries no linearity, no self-adjointness, no positivity, no semigroup/generator property. Downstream, OSHamiltonian (line 437) reads as if the OS Hamiltonian exists while being indistinguishable from the identity function, and the axiom needlessly appears in #print axioms of every consumer. This is the bare-Prop vacuity gap (tracked in project memory as project_vacuous_axioms) in function-type form, which the barePropField linter does not catch.

```
axiom OSHamiltonian_axiom (rp : ReflectionPositive) :
    OSHilbertSpace rp → OSHilbertSpace rp
```

**Proposed solution:** Replace with the project's opaque-Prop idiom: define a structure/Prop bundling the contraction-semigroup generator properties (linear, self-adjoint, H ≥ 0, U(t) = e^{-tH}) and axiomatize THAT, or discharge the function with `id` and add a named property axiom — making the actual debt visible.

**Verifier note:** Technically accurate — the type OSHilbertSpace rp → OSHilbertSpace rp is inhabited by fun x => x, carries no linearity/positivity/generator property (downstream OS_Hamiltonian in Reconstruction.lean:1463 is equally property-free), and the function-type vacuity escapes the barePropField linter — but it is an intentional, documented session-197 sorry-to-axiom promotion tracked in .axiom-stratification.json (level 3) whose #print-axioms visibility is the deliberate design, with zero soundness impact (inhabited-type axioms are conservative); the residual real defect is the content-free marker being mislabeled as Hille-Yosida content, which is a medium honesty/accounting issue, not high.

#### 17. [MEDIUM] `PhysProof/Analysis/PerronFrobenius.lean:115` — transferKernel_positivityImproving: name/docstring claim positivity-improving operator; type only proves 0 < exp(x), trivially

*○ unverified* · category: honesty

The docstring (line 106) says 'The transfer matrix kernel exp(-β S(U,V)) defines a positivity-improving operator', but the conclusion is only ∀ U V, 0 < Real.exp (-β * S U V) — true for ANY β and S by Real.exp_pos, with both hypotheses (_hβ : 0 < β, _hS_cont) and the Group/CompactSpace instances unused. The IsPositivityImproving predicate defined 18 lines above (line 97) is never connected to any operator anywhere in the repo (only doc mentions). None of the four scanners flag this: the statement is not True, not conditional-form, not an axiom discharge — it is a trivially-true inequality wearing an operator-theoretic name.

```
theorem transferKernel_positivityImproving
    ...
    (β : ℝ) (_hβ : 0 < β)
    (S : G → G → ℝ) (_hS_cont : Continuous (fun p : G × G => S p.1 p.2)) :
    ∀ (U V : G), (0 : ℝ) < Real.exp (-β * S U V) := by
  intro U V
  exact Real.exp_pos _
```

**Proposed solution:** Either prove the real claim — IsPositivityImproving of the integral operator with kernel exp(-βS) (the integral-operator construction plus a positivity argument) — or rename to transferKernel_pos and rewrite the docstring to say only that the kernel is pointwise positive.

#### 18. [MEDIUM] `PhysProof/Analysis/PerronFrobenius.lean:45` — Module docs list perronFrobenius_positiveEigenvector, which does not exist anywhere in the repo

*○ unverified* · category: consistency

The 'Main definitions' block advertises `perronFrobenius_positiveEigenvector` — eigenvector for λ₀ is strictly positive — but rg over all of PhysProof/ finds no such declaration; the only hits are this doc line. Similarly, the dashboard desc (line 8) promises 'unique ground state and spectral gap', while perronFrobenius_gap (line 462) takes simplicity (hsimple) as a hypothesis rather than deriving it from positivity-improvement. The module documentation claims strictly more than the file delivers.

```
* `perronFrobenius_positiveEigenvector` — eigenvector for λ₀ is strictly positive
```

**Proposed solution:** Delete the nonexistent entry from the docs (or implement the theorem), and qualify the dashboard desc to say simplicity/strict positivity of the eigenvector are assumed, not proved.

#### 19. [MEDIUM] `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:130` — Stale sorry-claims across dashboard headers/NARRATIVEs: six in-scope files report 'open sorrys' that were converted to axioms

*○ unverified* · category: consistency

All 20 in-scope files are sorry-token-free, yet the dashboard-feeding metadata still reports open sorrys: OperatorValuedDistribution.lean:130 NARRATIVE ('one sorry remains at adjointFieldMap_exists' — promoted to axiom in s197, line 239); Spectrum.lean:10 diffRationale ('1 sorry remains' — file is fully proved with assert_no_sorry guards); PVMBridge.lean:11 ('3 sorrys'); StonesTheorem.lean:11 ('3 sorry tokens remain'); SpectralTheorem.lean:11 ('1 open sorry remains (spectral_theorem)' — now axiom-discharged); ReflectionPositivity.lean:10 ('1 sorry (OSHamiltonian)' — now an axiom). The sorry-vs-axiom distinction is load-bearing in the honest-count framework; these surfaces understate axiom debt and overstate open sorrys in the opposite directions.

```
one sorry remains at adjointFieldMap_exists, which requires showing that the
functional x maps to the inner product of phi(f)x with y extends from the dense domain
```

**Proposed solution:** Sweep the @dashboard diffRationale and /- NARRATIVE -/ blocks of these six files, replacing stale sorry-claims with the current axiom-backed status; consider extending narrative-audit.py to also lint in-file dashboard headers, not just .narratives-db.

#### 20. [MEDIUM] `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2862` — Axiom-discharge scanner blind spot: private wrapper theorems verbatim-restating their axioms are absent from .axiom-discharge-report.json

*○ unverified* · category: honesty

tendsto_product_tfc (SpectralTheorem.lean:2862, body = tendsto_product_tfc_axiom applied to its own arguments) and spectralPVM_exists (PVMBridge.lean:387, body = spectralPVM_exists_axiom T) are theorems whose statements are character-identical to their axioms and whose bodies are the bare axiom application — the exact circular-discharge pattern CLAUDE.md core principle 5 names. Neither appears in .axiom-discharge-report.json (grep returns 0 matches among 66 findings; only the public 'spectral_theorem' is tracked). Both are honestly docstringed, but the mechanical honest-count pipeline undercounts axiom-discharged declarations, apparently because the scanner skips `private theorem`.

```
private theorem tendsto_product_tfc (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ) ... :=
  tendsto_product_tfc_axiom (hf_meas := hf_meas) (hg_meas := hg_meas) E f g x hx
```

**Proposed solution:** Extend the axiom-discharge detector to include private declarations (they still appear in #print axioms of public consumers), or document the exclusion in docs/AUDIT-PROTOCOL.md.

#### 21. [LOW] `PhysProof/Analysis/UnboundedOperator/Spectrum.lean:306` — Stale in-proof comment 'We leave this narrow case as sorry' inside a completed proof

*○ unverified* · category: consistency

Inside spectrum_eq_union the comment block says 'For closed operators, the closed graph theorem fills this gap. We leave this narrow case as sorry.' — but the very next lines close the case via closed_bijective_boundedInverse, and the file's assert_no_sorry guards confirm zero sorrys. Same class of stale comment at PVMBridge.lean:1866 ('-- assert_no_sorry bounded_spectral_theorem -- skip: transitive sorry via spectralPVM_exists'), where the dependency is now an axiom, not a sorry — assert_no_sorry would in fact pass there, so the guard is being skipped for an outdated reason.

```
-- bounded inverse. For closed operators, the closed graph theorem
-- fills this gap. We leave this narrow case as sorry.
intro hsurj
exact hz_not_res ⟨⟨hinj, hsurj⟩,
  closed_bijective_boundedInverse T z hclosed hinj hsurj⟩
```

**Proposed solution:** Delete the stale sentence in Spectrum.lean; in PVMBridge.lean re-enable assert_no_sorry bounded_spectral_theorem (it passes — the dependency is an axiom, not sorryAx) and update the comment to name the axiom dependency instead.


### Lean — Analysis (A–L)

#### 22. [HIGH] `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:1362` — logSobolev_implies_spectral_gap is pure hypothesis repackaging — DirichletFormLink IS the conclusion

*✓ confirmed (high)* · category: honesty

HasMassGap (PVMIntegration.lean:4203) is defined as `0 < Δ ∧ (∀ S ⊆ Ioo 0 Δ, proj S = 0) ∧ proj (Ici Δ) ≠ 0`. DirichletFormLink (line 1316-1326) is defined as exactly the last two conjuncts at Δ = α/2, and its `_hLSI` binder is unused. So the theorem body just reassembles the hypothesis plus positivity from `hLSI.constant_pos`; the actual Stroock-Zegarlinski content (LSI ⇒ gap) is never proved — the LSI's `lsi_bound` field is never used. This is precisely the conditional-form pattern CLAUDE.md rule 5 bans, but `.conditional-form-report.json` does not list it (the conclusion is not an existential, so the scanner misses it). The docstring partially discloses ("encodes the conclusion of this chain as a predicate") yet still titles it "Stroock-Zegarlinski: log-Sobolev inequality implies spectral gap", and the file NARRATIVE bills it as "an alternative route to spectral gaps".

```
theorem logSobolev_implies_spectral_gap ... (hlink : DirichletFormLink Ham hsa E hLSI) : HasMassGap Ham hsa E (α / 2) := ⟨by linarith [hLSI.constant_pos], hlink.1, hlink.2⟩
```

**Proposed solution:** Rename to reflect the real content (e.g. hasMassGap_of_dirichletFormLink), add a sorry'd `*_unconditional` companion for the genuine LSI→gap claim per the session-247 convention, and extend the conditional-form scanner to flag bodies that project hypothesis components into a non-existential conclusion.

**Verifier note:** Verified end-to-end: DirichletFormLink (CorrelationDecay.lean:1316-1326) is definitionally the last two HasMassGap conjuncts at Δ=α/2 with an unused _hLSI binder, the theorem body (line 1369) is pure reassembly using only constant_pos (lsi_bound never used; LogSobInequality α is trivially inhabitable with zero functionals, so the LSI adds nothing beyond 0<α), the conditional-form scanner indeed misses it, no _unconditional companion exists, and the title/NARRATIVE still bill it as the Stroock-Zegarlinski theorem — the session-153 docstring disclosure is real but partial, exactly as the finder stated, and does not change that this is the banned hypothesis-repackaging shape rather than the legitimate linking-hypothesis idiom (contrast ExcitedDecayBound, where genuine work sits on the hypothesis).

#### 23. [MEDIUM] `PhysProof/Analysis/HilbertSchmidt.lean:134` — IsHilbertSchmidt predicate is vacuous: equivalent to finite-dimensionality of H, carries no information about T

*○ unverified* · category: honesty

The definition existentially quantifies a Fintype ONB and a bound C over a FINITE sum, so the bound `∑ n, ‖T (b n)‖² ≤ C` is satisfied by C := the sum itself: every operator on a finite-dimensional H is IsHilbertSchmidt, and no operator on an infinite-dimensional H is (no Fintype ONB exists), including genuine HS operators. The predicate therefore discriminates nothing about T — `hilbertSchmidt_isCompact` (line 206) visibly exploits this by discarding the bound and proving compactness from finite-dimensionality alone. IsTraceClass (line 159) inherits the same vacuity. The file's docstrings present these as operator-theoretic facts ("Every Hilbert-Schmidt operator is a compact operator"); the gemini-suggest note (line 129) flags the Fintype restriction but not the vacuity of the ∃C bound. Mitigating: no file outside HilbertSchmidt.lean uses either predicate (dead code).

```
def IsHilbertSchmidt (T : H →L[ℂ] H) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (b : OrthonormalBasis ι ℂ H) (C : ℝ),
    ∑ n, ‖T (b n)‖ ^ 2 ≤ C
```

**Proposed solution:** Either restate over a general index type with `Summable (fun n => ‖T (b n)‖ ^ 2)` (the deferred gemini suggestion), or drop the vacuous `∃ C, … ≤ C` clause and document that the predicate currently just encodes finite-dimensionality; update the two theorem docstrings accordingly.

#### 24. [MEDIUM] `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:145` — NARRATIVE block falsely claims an open sorry on exponential_decay_implies_spectral_gap

*○ unverified* · category: consistency

The dashboard-facing NARRATIVE says "leaving one open sorry on exponential_decay_implies_spectral_gap, the substantially harder converse direction ... infrastructure not yet available in the library", but the theorem (line 947) is fully proved with no sorry token anywhere in the file and is guarded by `assert_no_sorry exponential_decay_implies_spectral_gap` (line 1400). The "Of nine declarations ... four are fully proved" count is equally stale. This narrative feeds the public node graph, so the project's published proof-status for this node is wrong (underclaim/stale per the narrative-audit taxonomy, but still a false public statement about a flagship clustering theorem).

```
one open sorry on exponential_decay_implies_spectral_gap, the substantially harder
converse direction requiring construction of correlation-detecting observables
```

**Proposed solution:** Rewrite the NARRATIVE status sentence to reflect the actual state (both directions proved; converse exploits the trivial SpatialSeparation abstraction as its own docstring honestly says); check why `make narrative-audit` did not flag the drift.

#### 25. [MEDIUM] `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:886` — spectral_gap_implies_exponential_decay never uses its mass-gap hypothesis; conclusion is the ExcitedDecayBound hypothesis modulo Cauchy-Schwarz

*○ unverified* · category: honesty

The proof is hΩnorm + Cauchy-Schwarz + `hdecay`; `_hgap : HasMassGap Ham hsa E Δ` is dead weight (underscore-prefixed, never used), and ExcitedDecayBound (line 673) is `‖B(AΩ − ⟨Ω,AΩ⟩Ω)‖ ≤ ‖A‖‖B‖ exp(−Δd)` — the conclusion up to one inner-product estimate. The docstrings disclose the hypothesis structure extensively (including a counterexample), but the theorem NAME asserts the causal claim "spectral gap implies exponential decay" that the type does not deliver, and the NARRATIVE calls it "fully proved". The conditional-form scanner misses it because the hypothesis is not syntactically the conclusion.

```
(_hgap : HasMassGap Ham hsa E Δ)
    (Omega : H) (hOmega : Ham.IsGroundState Omega)
    ... (hdecay : ExcitedDecayBound A B Omega Δ d)
```

**Proposed solution:** Either drop the unused _hgap binder and rename to exponential_decay_of_excitedDecayBound (keeping the current name as a documented alias), or keep the name and add a sorry'd companion in which ExcitedDecayBound is derived from HasMassGap + a genuine Lieb-Robinson hypothesis.

#### 26. [MEDIUM] `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:1283` — lsi_implies_poincare is ≤-transitivity over a trivially-instantiable LogSobInequality structure

*○ unverified* · category: honesty

LogSobInequality (line 1257) bundles two arbitrary unconstrained functionals `entropy, dirichlet : (ℝ → ℝ) → ℝ` with no link to any measure; the instance entropy := 0, dirichlet := 0 satisfies it for any α > 0, so the structure carries essentially no content beyond 0 < α. lsi_implies_poincare then assumes `hvar : ∀ f, variance f ≤ entropy f` — which in real analysis is the nontrivial step of the LSI→Poincaré chain — and proves the conclusion by a two-line calc transitivity. The name and docstring ("The log-Sobolev inequality implies a Poincare inequality", citing Gross and Ledoux) claim the classical theorem, which is not what the type proves.

```
calc variance f
      ≤ hLSI.entropy f := hvar f
    _ ≤ 2 / α * hLSI.dirichlet f := hLSI.lsi_bound f
```

**Proposed solution:** Tie LogSobInequality to a probability measure (entropy/dirichlet as concrete integral functionals) so hvar becomes provable rather than assumed, or rename to poincare_of_variance_le_entropy and soften the docstring's theorem attribution.

#### 27. [LOW] `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean:78` — Stale 'Current status' header claims base case and inductive step are open sorrys — file is fully proved

*○ unverified* · category: consistency

The module docstring section "Current status (session 476, ST-A8 scaffolding)" states "Base-case proof and the inductive step are open `sorry`s with named referents" and lists both as "open". In fact both are closed, guarded by assert_no_sorry (lines 1513-1514), the composed courant_fischer_min_max (line 1496) is proved, and the axiom it targets was retired in s476 (FiniteDimSpectral.lean:811). The NARRATIVE block in the same file correctly says "fully proved, zero sorrys", so the file contradicts itself about its own status. The lines 86-90 retirement TODO is also already executed.

```
The file is the scaffold for the charter Layer 1 retirement. Base-case
proof and the inductive step are open `sorry`s with named referents.
```

**Proposed solution:** Replace the "Current status" section with a closed-status note (proved s476, axiom retired) and delete the already-executed retirement instructions at lines 86-90.

#### 28. [LOW] `PhysProof/Analysis/UnboundedOperator/HilleYosida.lean:2839` — Two assert_no_sorry regression guards disabled by stale 'still contains sorry' comments — protection missing on proved theorems

*○ unverified* · category: robustness

Lines 2839-2840 comment out the guards for yosida_exp_cauchy and yosida_exp_diff_bound_on_domain with rationales dated session 107/109 ("still contains sorry"), but the file contains zero sorry tokens today and its own header (line 10) says "All proved sorry-free". The mid-proof narration at lines 428-432 ("Let's go with (b): a TARGETED sorry for the approximate identity") and line 470 ("the sorry") is likewise stale — the step is closed via S.approx_ident_in_generator_domain (line 479). Net effect: two proved theorems lack sorry-regression protection, and the comments misdescribe proof status.

```
-- assert_no_sorry yosida_exp_cauchy  -- skip: still contains sorry (session 107)
-- assert_no_sorry yosida_exp_diff_bound_on_domain  -- skip: depends on exp_diff_bound_of_contraction_commute (session 109)
```

**Proposed solution:** Re-enable both assert_no_sorry guards (they should now pass) and rewrite the stale lines 428-432/470 narration to describe the closed proof via approx_ident_in_generator_domain.

#### 29. [LOW] `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:817` — cameron_martin trailing comment misclassifies the axiom dependency as a 'remaining sorry'

*○ unverified* · category: consistency

The trailing comment in cameron_martin says "SORRY STATUS: Proved modulo cameron_martin_withDensity. The remaining sorry (cameron_martin_withDensity) is the core density identity". cameron_martin_withDensity is not a sorry: it is an axiom-discharged theorem (body = cameron_martin_withDensity_axiom, line 784, tracked in .axiom-discharge-report.json). In a project whose honest-count framework distinguishes sorry-open from axiom-discharged buckets, the comment puts the dependency in the wrong bucket.

```
-- SORRY STATUS: Proved modulo cameron_martin_withDensity
  -- The remaining sorry (cameron_martin_withDensity) is the core density
```

**Proposed solution:** Update the comment to say the dependency is the named Mathlib-debt axiom cameron_martin_withDensity_axiom (axiom-discharged bucket), matching the s239 docstring above it.

#### 30. [LOW] `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:521` — GaussianMeasure docstring asserts a trace-class requirement the structure does not state

*○ unverified* · category: correctness

The structure docstring says "The covariance C must be a positive trace-class operator", but the fields only require positivity and symmetry (lines 536-541); no trace-class condition exists in the type. In infinite dimensions trace-class is the mathematically necessary condition for the measure to exist, and it is only implicitly enforced through the charFunction/measure witness fields. A reader of the type signature alone could construct reasoning assuming a constraint that is not there.

```
The covariance C must be a positive trace-class operator. In finite
    dimensions, this reduces to the multivariate normal distribution.
```

**Proposed solution:** Reword to "positive self-adjoint; trace-class in infinite dimensions is enforced implicitly by the existence of the measure/charFun witness, not by a field", or add an explicit trace-class field when the trace infrastructure lands.

#### 31. [LOW] `PhysProof/Analysis/HilbertSchmidt.lean:170` — Unused hypotheses: hsum in hilbertSchmidtNormSq_basis_independent and hcompact in positiveSelfAdjoint_sqrtExists

*○ unverified* · category: dead-code

hilbertSchmidtNormSq_basis_independent takes `(hsum : ∃ C : ℝ, ∑ n, ‖T (b₁ n)‖ ^ 2 ≤ C)` but the proof (lines 179-194, trace argument) never uses it — and the hypothesis is also trivially satisfiable for a finite sum, so it adds nothing. positiveSelfAdjoint_sqrtExists (line 288) takes `(hcompact : IsCompactOperator T)` which its CFC.sqrt proof never uses, without the explicit "included for downstream compatibility" disclosure that compactSelfAdjoint_spectralDecomp carries. Unused hypotheses weaken the stated generality of otherwise-genuine theorems.

```
(hsum : ∃ C : ℝ, ∑ n, ‖T (b₁ n)‖ ^ 2 ≤ C) :
    hilbertSchmidtNormSq T b₁ = hilbertSchmidtNormSq T b₂
```

**Proposed solution:** Drop hsum entirely (it is both unused and vacuous for finite sums); either drop hcompact from positiveSelfAdjoint_sqrtExists or add the same downstream-compatibility disclosure note used at line 251.


### Lean — Physics (M–Z: QFT axioms, constructive QFT)

#### 32. [HIGH] `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:1194` — massGap_implies_clustering_implies_recovery is definitional reflexivity dressed as a physics implication chain

*✓ confirmed (high)* · category: honesty

The docstring claims this theorem 'chains the three implications' mass gap -> exponential clustering -> split property -> Petz recovery. But all three substantive hypotheses are unused (underscored: _hk : HKTheory, _hclust : ExponentialClustering m η, _hC : 0 < C), and the conclusion petzRecoveryBound m C r ≤ C * Real.exp (-2*m*r) is definitionally x ≤ x because petzRecoveryBound m C r is literally defined as C * Real.exp (-2*m*r) (line 1119-1120). The proof exposes this via `change` then closes with le_refl. The theorem is sorry-free, guarded by assert_no_sorry (line 1313), and counted as a genuine done proof, yet carries zero content. None of the four scanners flag it (verified absent from .conditional-form-report.json / .triage-report.json).

```
change C * Real.exp (-2 * m * r) ≤ C * Real.exp (-2 * m * r)
  exact le_refl _
```

**Proposed solution:** Either restate so the recovery bound is derived from the clustering hypothesis (e.g. conclude petzRecoveryBound Δ C r ≤ C * (η r)^2-style bound via clustering_squared_bound, actually consuming _hclust), or rename/demote to a definitional unfolding lemma (petzRecoveryBound_def) and strip the implication-chain docstring.

**Verifier note:** Verified: petzRecoveryBound m C r is literally defined as C*exp(-2mr) (lines 1119-1120) so the conclusion is x ≤ x closed by change+le_refl with all three hypotheses underscored/unused, while the docstring sells a three-step physics implication chain; sorry-free, assert_no_sorry'd (line 1313), and absent from both scanner reports — a vacuous close oversold by its docstring, exactly what the project's principle 5 forbids.

#### 33. [HIGH] `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean:349` — uv_stability (Balaban's theorem) is closed sorry-free by a gaming witness — the exact 'forbidden vacuous close' LatticeLimit.lean refuses

*✓ confirmed (high)* · category: honesty

The theorem named uv_stability ('Balaban's theorem') ignores its _bsp : BalabanStructuralPackage hypothesis entirely and discharges the existential by hand-building a fake coupling-halving BlockSpinTransformation (effectiveCoupling := fun h => h / 2) and a constant step sequence. The conclusion (∃ g₀ > 0, ∀ g < g₀, ∃ rg_steps with coupling_out < coupling_in) is gameable by arbitrary prover-chosen steps, and the proof games it. The sibling file LatticeLimit.lean (lines 184-194) explicitly rules: 'any existential over the gap-defining data is gameable... an honest proof of the gameable form would be the forbidden vacuous close' and preserves a sorry for the analogous statement. uv_stability does the forbidden close and is counted as a done proof. The long docstring discloses the missing chaining but still presents the close as 'the minimal non-vacuous content'.

```
-- Pick g₀ = 1 as a trivial threshold
  refine ⟨1, one_pos, fun g hg_pos _hg_lt => ?_⟩
  ...
      effectiveCoupling := fun h => h / 2
```

**Proposed solution:** Apply the LatticeLimit.lean s573 ruling consistently: revert uv_stability to a documented sorry (or restate so rg_steps is a defined construction from the Wilson action / bsp data, with coupling chaining (rg_steps (k+1)).coupling_in = (rg_steps k).coupling_out in the type), rather than keeping a sorry-free vacuous close of a Millennium-adjacent named theorem.

**Verifier note:** Verified: _bsp is never used, RGStep/BlockSpinTransformation impose only positivity + flow=rfl so the hand-built halving witness and constant sequence trivially game the existential, and LatticeLimit.lean:184-194 verbatim forbids exactly this close ('an honest proof of the gameable form would be the forbidden vacuous close'); .sorry-db records uv_stability as done/genuine — the docstring's disclosure of the missing chaining mitigates but does not kill the finding since the named 'Balaban's theorem' is counted as a genuine proof while violating the project's own s573 standard.

#### 34. [HIGH] `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean:305` — BalabanStructuralPackage fields are trivially-true Props — the 'conditional but honest' framing is vacuous

*✓ confirmed (high)* · category: honesty

The structure docstring (lines 291-294) claims 'the theorem says IF these three Balaban ingredients hold, THEN UV stability follows. Each hypothesis represents ~100-150 pages of Balaban's analysis.' But the three fields are typed polymer_convergence : ∃ a₀ : ℝ, 0 < a₀; oscillation_bound : ∃ C c, 0 < C ∧ 0 < c; large_field_suppression : ∃ c', 0 < c' — each is a trivially-true statement ('there exists a positive real') inhabitable by ⟨1, one_pos⟩, carrying none of the polymer/Cauchy-estimate/suppression content described in the field docstrings. The package is therefore trivially constructible and conditions nothing. This evades the barePropField linter (fields aren't literally True) and the closed-vacuity detectors (the structure is hypothesis-side).

```
polymer_convergence : ∃ (a₀ : ℝ), 0 < a₀
```

**Proposed solution:** Use the project's established idiom: replace each field with an opaque Prop + named Mathlib-debt axiom (per feedback_true_placeholder_fix_pattern), or type the actual bounds (e.g. the polymer activity decay inequality referencing real lattice data), so 'conditional on the package' is a genuine condition.

**Verifier note:** Verified: all three fields (lines 305/310/315) are bare positive-real existentials inhabitable by ⟨1, one_pos⟩, so the entire package is constructible as ⟨⟨1,one_pos⟩,⟨1,1,one_pos,one_pos⟩,⟨1,one_pos⟩⟩ and conditions nothing, contradicting the docstring's '~100-150 pages of Balaban's analysis each' / 'conditional but honest' framing; this is not the project's documented opaque-Prop+named-axiom debt idiom and evades barePropField and the conclusion-side vacuity detectors as claimed.

#### 35. [HIGH] `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1883` — Wightman_massGap_implies_OS_massGap: hypothesis-independent conclusion via trivialOSTheory, docstring claims it 'establishes the equivalence' of the two mass-gap concepts

*✓ confirmed (high)* · category: honesty

The conclusion ∃ os : OSTheory, os.hasMassGap Δ is witnessed by trivialOSTheory, which satisfies hasMassGap Δ for EVERY Δ > 0 with kernel K = 0 (the zero two-point function decays trivially). The Wightman theory _qft and its mass-gap hypothesis _hqft are unused, so the named implication has no content — the conclusion is a theorem of Δ > 0 alone. The body NOTE is honest about the stub, but the public docstring still claims 'Together with OS_massGap_implies_Wightman_massGap, this establishes the equivalence of the Euclidean and Minkowski mass gap concepts', and the trailing NOTE is stale ('Wightman_to_OS (also in this file, currently sorry'd)' — Wightman_to_OS is no longer sorry'd; it is the same trivialOSTheory stub at line 1951 and passes assert_no_sorry at line 1977). Downstream, WickRotation.lean consumes this as if it performed Wick rotation.

```
⟨trivialOSTheory, trivialOSTheory_hasMassGap hΔ⟩
```

**Proposed solution:** Rewrite the docstring to state the existential is closed by a _qft-independent trivial witness and does NOT establish any equivalence; or restate the theorem to demand the OS theory be derived from _qft (the Wightman_to_OS bridge) and restore an honest sorry. Update the stale 'currently sorry'd' NOTE.

**Verifier note:** Verified: the body is ⟨trivialOSTheory, trivialOSTheory_hasMassGap hΔ⟩ where trivialOSTheory_hasMassGap (OsterwalderSchrader.lean:780) holds for every Δ>0 with kernel K=0, _qft/_hqft are unused so the conclusion follows from Δ>0 alone, the public docstring still claims it 'establishes the equivalence', the trailing NOTE is stale (Wightman_to_OS at line 1951 is the same trivialOSTheory stub, assert_no_sorry at 1977), and WickRotation.lean:227 consumes it downstream — the honest in-body NOTE mitigates but the public overclaim and done/genuine count make the finding stand.

#### 36. [HIGH] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:215` — wick_rotation_wightman_to_schwinger / massGap_equivalence: in-proof comments falsely state a Wick rotation is constructed; actual witness is the trivial empty-vacuum OS theory

*✓ confirmed (high)* · category: honesty

The proof comment of wick_rotation_wightman_to_schwinger (lines 223-226) affirmatively asserts: 'This constructs an OS theory via Wick rotation (t → -iτ) and transfers the spectral gap'. In fact the call Wightman_massGap_implies_OS_massGap returns trivialOSTheory — the zero-Schwinger-function theory unrelated to the input wightman; no rotation or transfer occurs and the conclusion is hypothesis-independent. massGap_equivalence (line 326) compounds this: its docstring sells 'mass gap equivalence between Wightman and OS formulations', but the forward half is the same trivial witness and the reverse half repackages the hypothesis tuple (qft', hgap'). Unlike Reconstruction.lean, this file contains no disclaimer — the comments misdescribe what the proof does, which is precisely the kind of overclaim the honest-count framework exists to prevent.

```
-- Apply the Wightman → OS mass gap transfer theorem from Reconstruction.lean.
  -- This constructs an OS theory via Wick rotation (t → -iτ) and transfers
  -- the spectral gap
```

**Proposed solution:** Correct the in-proof comments and both docstrings to disclose the trivialOSTheory witness and the conditional-form reverse direction; or restate both theorems to require the produced OS theory be tied to the input Wightman theory (blocked on the genuine Wightman_to_OS construction, in which case an honest sorry is the right body).

**Verifier note:** Verified: WickRotation.lean:223-226 affirmatively states 'This constructs an OS theory via Wick rotation (t → -iτ) and transfers the spectral gap' while the call returns the input-independent trivialOSTheory, the file carries no disclaimer (its own guard comments at lines 360-367 are stale, still claiming the dependency is sorry'd when it is closed and assert_no_sorry'd in Reconstruction.lean), and massGap_equivalence's docstring sells the equivalence with the same trivial forward witness plus a hypothesis-tuple reverse half — the misdescription is real, though the root cause is shared with finding 3.

#### 37. [MEDIUM] `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1789` — cpt_preserves_mass_gap never uses the mass gap: unused Δ/_hgap/_hΘ_vacuum/_hΘ_intertwines, conclusion is hypothesis-application plus an existing lemma

*○ unverified* · category: honesty

The theorem is named cpt_preserves_mass_gap and its docstring claims 'Θ maps the one-particle space to itself' for vectors 'in the spectral subspace [Δ, Δ+ε]'. The type proves only Θ.toFun v ∈ qft.commonDomain ∧ ‖Θ.toFun v‖ = ‖v‖, where the first conjunct is the hypothesis hΘ_domain applied to (v, hv) and the second is the pre-existing structure lemma CPTOperator.preserves_norm. The mass gap Δ, _hgap, the vacuum-fixing hypothesis, and the intertwining hypothesis are all unused; nothing about spectral subspaces or the gap appears in the conclusion. The name and docstring overclaim relative to the type (checklist: name/docstring overclaim + unused load-bearing hypotheses).

```
(Δ : ℝ) (_hgap : qft.hasMassGap Δ)
    ...
    ⟨hΘ_domain v hv, Θ.preserves_norm v⟩
```

**Proposed solution:** Rename to something honest (e.g. cptOperator_preserves_domain_and_norm) and drop the unused binders, or strengthen the conclusion to actually state spectral-subspace preservation (requires the spectral measure of P₀) and leave a documented sorry.

#### 38. [MEDIUM] `PhysProof/Physics/Quantum/BekensteinBound.lean:249` — bekenstein_constrains_spectrum is P -> P (proof: exact hn) with a 'cannot be physically realized' docstring

*○ unverified* · category: honesty

The hypothesis hn : (n : ℝ) > bekensteinMaxStates R E and the conclusion (n : ℝ) > Real.exp (2 * Real.pi * R * E) are definitionally identical (bekensteinMaxStates R E := Real.exp (bekensteinBound R E) and bekensteinBound R E := 2 * Real.pi * R * E), so the proof is `exact hn`; hR and hE are unused. The bolded docstring claims a theorem ('A spectrum with n levels CANNOT be physically realized in the region') that the type does not state — there is no notion of realizability anywhere. The sibling bekenstein_bounds_finiteSpectrum (line 295) is the same identity-proof pattern but at least carries an in-type comment admitting 'This is a tautology by assumption'; this one carries no such admission. Neither appears in .conditional-form-report.json.

```
(n : ℝ) > Real.exp (2 * Real.pi * R * E) := by
  exact hn
```

**Proposed solution:** Add the same explicit 'tautology by definitional unfolding — the TYPE SIGNATURE is the point' disclaimer used at line 300-301, demote both to @[simp]/unfolding lemmas, or introduce a real PhysicallyRealizable predicate so the statement has content.

#### 39. [MEDIUM] `PhysProof/Physics/Quantum/BekensteinBound.lean:134` — NARRATIVE block overclaims landauer_bekenstein_dual as 'establishing a two-sided constraint'; theorem proves only two positivity facts

*○ unverified* · category: honesty

The dashboard-feeding NARRATIVE block says landauer_bekenstein_dual 'formally connects Landauer's erasure bound ... with the Bekenstein bound (bits permitted per region), establishing a two-sided constraint on Wheeler's It from Bit conversion rate'. The actual theorem (lines 314-324) concludes only 0 < E_landauer ∧ 0 < bekensteinBound R E_landauer — two positivity facts; no inequality of the form n ≤ 2πRE is proved anywhere in the file (landauerBekensteinConsistent at line 281 is defined but never instantiated or used). Per the project's own narrative-audit policy, narrative overclaim is honesty-critical drift; this is the same overclaim class as the s589 landauer_bridge dashboard finding, surviving here in Lean source.

```
landauer_bekenstein_dual, which formally connects Landauer's erasure bound (energy
required per bit, from DigitalPhysicsBootstrap.lean) with the Bekenstein bound (bits
permitted per region), establishing a two-sided constraint
```

**Proposed solution:** Soften the NARRATIVE and the theorem docstring to 'both bounds are simultaneously positive/well-defined at the Landauer energy', or strengthen the theorem to prove an actual instance of landauerBekensteinConsistent under stated hypotheses.

#### 40. [MEDIUM] `PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean:96` — REFERENCES blocks carry fabricated/mismatched citation metadata (lithium-ion battery DOI for Hall's Lie groups book; econometrics abstract for Casini 2008)

*○ unverified* · category: correctness

The machine-readable REFERENCES block attaches wildly wrong enrichment metadata: 'PAPER: Hall, Prop. 6.26' carries doi 10.4050/jahs.11.2.11 with an abstract about 'Electrolyte additives ... for improved and next-generation lithium-ion cells'; 'Witten (1991), Section 2' carries bioRxiv doi 10.1101/692681 plus an unrelated Vafa-Witten arXiv abstract; 'Douglas & Kazakov (1993)' carries an Oxford Dictionary of National Biography DOI (10.1093/odnb/...). Same pattern in BekensteinBound.lean lines 93-99 ('Casini 2008' carries doi 10.37186/swrks/2.1/7, arxiv 1805.03807, and an econometrics structural-change abstract). These blocks feed the dashboard reference panels, so wrong scholarly attributions are published — a citation-integrity defect in a project whose brand is auditability. The top-of-file 'Eriksson ... arXiv:2602.0117v2' also has a malformed post-2015 arXiv id (4-digit suffix).

```
PAPER: Hall, Prop. 6.26
  url: https://doi.org/10.4050/jahs.11.2.11
  doi: 10.4050/jahs.11.2.11
  abstract: Electrolyte additives are a promising route to stable solution chemistries...
```

**Proposed solution:** Add a sanity pass to the reference-enrichment pipeline (title/abstract similarity check against the PAPER: key before accepting a DOI match), strip the obviously-wrong url/doi/abstract/cited_by fields from these blocks, and re-run the enrichment with verification.

#### 41. [MEDIUM] `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1870` — OS_massGap_implies_Wightman_massGap_unconditional self-certifies as 'genuine' while noting it is structured to avoid the axiom-discharge detector

*○ unverified* · category: honesty

The proof's entire content is one application of os_reconstruction_with_mass_gap_and_nontriviality_axiom followed by dropping a conjunct — a trivial weakening of the axiom's conclusion. The in-code comment then claims 'CLASSIFICATION: genuine proof-kind — first tactic is obtain, not exact/apply/refine of the axiom, so not flagged by detect-axiom-discharge.py'. Classifying an axiom-projection as 'genuine' because the syntactic detector doesn't fire inverts the scanner's purpose (CLAUDE.md: 'the sorry scanner counts tokens; you carry the honesty discipline beyond what scanners detect'). The theorem header also says 'UNCONDITIONAL ... closed session 250' and the docstring opens 'If an OS Euclidean theory has a mass gap... then the reconstructed Wightman theory has...' — the reader must reach the axiom-footprint sentence to learn the whole content is an undischarged Mathlib-debt axiom.

```
-- CLASSIFICATION: `genuine` proof-kind — first tactic is `obtain`,
  --   not `exact`/`apply`/`refine` of the axiom, so not flagged by
  --   `detect-axiom-discharge.py`.
```

**Proposed solution:** Reclassify the comment to 'axiom-backed existential weakening' (not 'genuine'), and consider extending detect-axiom-discharge.py to flag obtain-then-rebuild bodies whose only non-kernel dependency is a single axiom whose conclusion subsumes the theorem's.

#### 42. [MEDIUM] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:360` — Stale sorry-accounting: guard comments and NARRATIVE claim Reconstruction lemmas are 'sorry'd' though both are now sorry-free with active guards

*○ unverified* · category: consistency

The commented-out regression guards state wick_rotation_wightman_to_schwinger and massGap_equivalence 'depend transitively on Wightman_massGap_implies_OS_massGap (sorry'd in Reconstruction.lean)' and 'OS_massGap_implies_Wightman_massGap ... (both sorry'd in Reconstruction.lean)'. Both Reconstruction theorems are sorry-free today and carry their own active assert_no_sorry guards (Reconstruction.lean lines 1976, 1978). The NARRATIVE block (lines 118-122) repeats the stale claim, so narrative-audit drift will misreport this node's status. The staleness also obscures the real story: the upstream dependency was closed via the trivialOSTheory stub, not via genuine reconstruction — so the guards here could be enabled, which would silently bless the hollow chain.

```
-- Wightman_massGap_implies_OS_massGap (sorry'd in Reconstruction.lean), so
-- assert_no_sorry would fail. Guard can be added once Reconstruction is complete.
```

**Proposed solution:** Update the NARRATIVE and the guard comments to reflect the current state (upstream sorry-free via trivial-witness stub; cite the stub explicitly), then decide deliberately whether enabling assert_no_sorry on these two theorems is appropriate given the hollow upstream.

#### 43. [LOW] `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:1045` — haarKurtosis_ne_gaussian is hard-coded numerology (2/1 ≠ 3) presented as a Haar-measure kurtosis theorem

*○ unverified* · category: honesty

The docstring claims 'The kurtosis of |tr U| under Haar measure on SU(N) is NOT 3 ... This group-theoretic fact is the ultimate reason Yang-Mills theory cannot be Gaussian.' But fourthHaarMoment_SUN is defined as the literal constant 2 ignoring N (def fourthHaarMoment_SUN (_N : ℕ) : ℝ := 2), the second moment is the hard-coded literal (1:ℝ)^2 rather than any formalized Haar moment, and _hN : 2 ≤ N is unused, so the statement also 'holds' for N = 0, 1 where the physics claim is different. The theorem content is 2/1 ≠ 3, closed by simp. No Haar measure appears anywhere in the statement.

```
theorem haarKurtosis_ne_gaussian (N : ℕ) (_hN : 2 ≤ N) :
    fourthHaarMoment_SUN N / (1 : ℝ) ^ 2 ≠ 3 := by
  simp [fourthHaarMoment_SUN]
```

**Proposed solution:** Mark the def and theorem docstrings as value-level bookkeeping of a known Weingarten-calculus constant (not a proved Haar-integral statement), or restate against an actual Haar-moment integral once SU(N) Haar integration lands in-house.

#### 44. [LOW] `PhysProof/Physics/Quantum/HarmonicOscillator.lean:2425` — Stale 'Axiomatized' comments and misleading _axiom suffix on a theorem discharged in session 253

*○ unverified* · category: consistency

hermiteFunction_integral_g'_lower_bound_axiom is a fully-proved theorem since session 253 (its own docstring says 'Previously an axiom; now proved directly', line 2062), yet (a) it retains the _axiom suffix, and (b) the consumer hermiteFunction_agmon_squared still says 'Step 5-7: triangle bound + L² Cauchy-Schwarz + substitute. Axiomatized.' (line 2425) and a comment near line 3005 still describes it as what was 'left as' an axiom. Greps for axiom debt and human readers of agmon_squared will conclude the Agmon bound rests on an axiom when it does not — an underclaim that distorts the axiom-accounting picture in the opposite-of-usual direction.

```
-- Step 5-7: triangle bound + L² Cauchy-Schwarz + substitute. Axiomatized.
  -- See `hermiteFunction_integral_g'_lower_bound_axiom` for the statement
```

**Proposed solution:** Rename the theorem to drop the _axiom suffix (or add a deprecated alias) and update the two stale 'Axiomatized'/'leaving ... as' comments to record the s253 discharge.


### Lean — Physics (A–L: classical, cosmology, GUT, condensed matter)

#### 45. [HIGH] `PhysProof/Physics/Classical/Maxwell.lean:285` — isMaxwellSolution omits the Minkowski metric — formalized field equation is the Euclidean analogue, not Maxwell

*✓ confirmed (high)* · category: correctness

The defining Prop of the Maxwell module sums plain lower-index derivatives, with no metric contraction, while its docstring claims 'The sum over mu raises the first index using the Minkowski metric.' Raising flips the time term relative to the space terms, so with the file's own conventions (E_i = F_{i0} at line 359, B1 = F_{23} at lines 368-371) the spatial component of the defined equation expands to -dE/dt - curl(B) = J, whereas Ampere-Maxwell is curl(B) - dE/dt = J — the relative sign between the displacement current and the curl is wrong under any global convention. ampereLaw's docstring (line 387-388: 'the spatial sum gives (∇×B)_k') is also sign-wrong against its own definitions, and maxwell_3plus1 (line 410) then proves a 3+1 split of this non-Maxwell equation while claiming it is 'the standard 3+1 split'.

```
def isMaxwellSolution (A : ElectromagneticPotential) (J : FourCurrent) : Prop := ∀ x : Fin 4 → ℝ, ∀ ν : Fin 4, ∑ μ : Fin 4, fderiv ℝ (fun y => electromagneticTensor A y μ ν) x (Pi.single μ 1) = J x ν  -- docstring: "The sum over mu raises the first index using the Minkowski metric."
```

**Proposed solution:** Insert the metric: ∑ μ α, minkowskiMetric μ α * ∂_α F_{μν} = J_ν (the file already defines/uses minkowskiMetric in maxwellAction), or equivalently negate the μ=0 term; then re-derive gaussLaw/ampereLaw and fix the ampereLaw docstring sign.

**Verifier note:** Verified by direct expansion: isMaxwellSolution sums plain lower-index derivatives with no minkowskiMetric factor despite its docstring (and module header line 41) claiming metric raising; with the file's own E/B conventions the spatial component is -dE/dt - curl(B) = J (same-sign, convention-invariantly non-Maxwell, elliptic not hyperbolic), ampereLaw's '(∇×B)_k' docstring is sign-wrong against its own B definition, and the file's own maxwellAction uses the metric correctly, confirming the omission is a bug not a convention.

#### 46. [HIGH] `PhysProof/Physics/Cosmology/CyclicUniverse/FineTuning.lean:76` — past_hypothesis_is_entropy_minimum: 'minimum is achieved' only via a degenerate coarse-graining where entropy is identically zero; unused hpa binder; dashboard desc claims unproved UNIQUEness

*✓ confirmed (high)* · category: honesty

The hypothesis hdim : ∀ a, C.dim a = 1 forces EVERY macrostate to be one-dimensional, which makes S_QB identically zero for every state α and every time t (all log d_a = 0). So the 'Past Hypothesis is achieved at the global minimum' conjunct is witnessed only by a coarse-graining in which all states are at the minimum and the entropy carries no dynamics — not by a special low-entropy state, as the narrative ('vanishes exactly for a state concentrated in a one-dimensional macrostate') and the dashboard desc ('S_QB=0 is the UNIQUE global entropy minimum') claim. Uniqueness is proved nowhere. The binder hpa : ∀ a, 0 ≤ pa C α E a t is never used in the proof, confirming the state α plays no role.

```
theorem past_hypothesis_is_entropy_minimum (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ) (hpa : ∀ a, 0 ≤ pa C α E a t) (hdim : ∀ a, C.dim a = 1) : SQB C α E t = 0 ∧ ...
```

**Proposed solution:** Restate the achievability conjunct with a non-degenerate witness: a coarse-graining with at least one macrostate of dim > 1 plus a state concentration hypothesis (pa = 0 outside a dim-1 macrostate), or drop the 'achieved/UNIQUE minimum' language from docstring, narrative, and dashboard desc; remove or use hpa.

**Verifier note:** Verified: SQB = ∑ pa·log(dim a), so hdim (∀ a, dim a = 1) makes SQB identically zero for every state and time (the proof of SQB_zero_of_minimal never uses α), hpa is genuinely unused in the proof term, and the dashboard desc's 'UNIQUE global entropy minimum' plus the narrative's 'vanishes exactly for a state concentrated in a one-dimensional macrostate' are proved nowhere — the formal type is honest but the headline/metadata overclaim is real and the achieved-minimum conjunct is degenerate.

#### 47. [HIGH] `PhysProof/Physics/CondensedMatter/BandGap.lean:899` — silicon_has_band_gap proves a generic 2-site chain has a gap — zero silicon content despite name, docstring, and project narrative

*✓ confirmed (high)* · category: honesty

The docstring claims 'With standard sp3 parameters, the tight-binding model for silicon's diamond lattice produces a band gap of approximately 1.1 eV.' The statement is a bare existential (∃ N, ∃ H_si, ... HasBandGap) with no silicon-specific content, and the witness is sshModel 1 params.hopping 0 — a 2-site chain whose gap equals the hopping parameter, with t2 = 0; SiliconParams.orbitalSplitting is never used (instantiated only as 0 in Targets/SpectralGapHierarchy.lean:315). Milestone docs lean on this theorem by name ('The crystal lattice has a spectral gap (proved in session 62: silicon_has_band_gap)', docs/milestones/HONEST-500-DONE.md:161), so the overclaim propagates into the project's public narrative.

```
refine ⟨2 * 1, hfact, sshModel 1 params.hopping 0, ?_⟩  -- under docstring: "the tight-binding model for silicon's diamond lattice produces a band gap of approximately 1.1 eV"
```

**Proposed solution:** Rename to something honest (e.g. two_site_chain_has_band_gap) and keep a silicon-named target as a typed sorry for a genuine sp3 diamond-lattice Hamiltonian, or rewrite the docstring to state explicitly that the witness is a generic 2-site model and the silicon framing is motivation only.

**Verifier note:** Verified: the witness is sshModel 1 params.hopping 0 (2-site chain, t2=0, gap=hopping), the statement is a bare existential with zero silicon-specific content, orbitalSplitting appears only as the field definition and a 0-instantiation in SpectralGapHierarchy.lean:315, the docstring claims 'diamond lattice ~1.1 eV', and HONEST-500-DONE.md:161 leans on the theorem name for the crystal-lattice gap claim — a genuine witness-depth overclaim propagated into the public narrative, mitigated only by honest in-proof comments.

#### 48. [MEDIUM] `PhysProof/Physics/GUT/CouplingUnification.lean:255` — weinbergAngle_running encodes a wrong formula: (3/8)·(α2_inv/α1_inv) is not sin²θ_W and contradicts the docstring's own M_Z value

*○ unverified* · category: correctness

sin²θ_W = g'²/(g²+g'²) with GUT normalization α1 = (5/3)α' gives sin²θ_W = 3α1/(5α2+3α1), which at the file's own measured values (α1_inv=59.0, α2_inv=29.6) yields 0.231 as the docstring claims. The defined formula (3/8)·(α1/α2) instead yields 0.188 at M_Z. The two agree only at the unification point α1=α2, which is exactly where the sole theorem about it (weinbergAngle_at_GUT, line 259) evaluates — and there the 3/8 result is baked into the prefactor rather than derived. The docstring also contains leftover draft text ('= (1/α₂(μ)) / (1/α₁(μ) + 1/α₂(μ))... actually').

```
def weinbergAngle_running (α1_inv α2_inv : ℝ) : ℝ := (3 / 8) * (α2_inv / α1_inv)  -- docstring: "At M_Z: sin²θ_W ≈ 0.231 (measured)."
```

**Proposed solution:** Redefine as 3*α2_inv / (5*α1_inv + 3*α2_inv) (equivalently 3α1/(5α2+3α1) in inverse-coupling variables), re-prove weinbergAngle_at_GUT (still 3/8 at α1=α2, now derived), and clean the draft text from the docstring.

#### 49. [MEDIUM] `PhysProof/Physics/GUT/AnomalyCancellation.lean:178` — anomaly_adjoint hardcodes A(adjoint)=2N — the correct anomaly coefficient is 0 (adjoint is a real representation)

*○ unverified* · category: correctness

The cubic anomaly coefficient of any self-conjugate (real) representation vanishes: A(R̄) = -A(R) and adjoint ≅ adjoint-bar force A(adj) = 0. The value 2N is the (normalization-dependent) Dynkin index of the adjoint, not the anomaly coefficient; the citation 'Reference: Bilal, Table 1' is misattributed. The docstring even argues 'The adjoint is real for SU(N)' — the premise that implies 0 — then asserts 2N, with visible self-doubt ('Actually, A(adjoint) = 2N for SU(N), N ≥ 3'). The def is currently unused, so no theorem is yet wrong, but it is a landmine for any future adjoint-fermion anomaly computation.

```
def anomaly_adjoint (N : ℕ) : AnomalyCoefficient := ⟨2 * (N : ℤ)⟩  -- docstring: "The adjoint is real for SU(N), so A(adj) = 2N"
```

**Proposed solution:** Change to ⟨0⟩ with a docstring explaining real/self-conjugate reps have vanishing cubic anomaly; if the Dynkin index is wanted, add a separately named dynkinIndex_adjoint def.

#### 50. [MEDIUM] `PhysProof/Physics/GUT/AnomalyCancellation.lean:205` — Physics-named tautology theorems: anomaly_cancels_su5' is (-1)+1=0 and anomaly_cancels_spin10_spinor restates its own definition; the latter pads a capstone conjunction

*○ unverified* · category: honesty

anomaly_cancels_su5' literally proves (-1 : ℤ) + 1 = 0; all anomaly content lives in the comment. anomaly_spin10_spinor16 is defined as ⟨0⟩ (line 274) and anomaly_cancels_spin10_spinor (line 282) then 'proves' value = 0 — the deep group-theoretic fact A(16)=0 for Spin(10) is asserted by construction, never derived. This by-construction-true equation is then included as a conjunct in the capstone statements at Targets/GrandUnification.lean:391 and :613, where it adds zero kernel content while reading as a verified anomaly-cancellation claim. three_gen_fermion_count (line 290) is 3*16=48.

```
theorem anomaly_cancels_su5' : (-1 : ℤ) + 1 = 0 := by norm_num  ...  def anomaly_spin10_spinor16 : AnomalyCoefficient := ⟨0⟩
```

**Proposed solution:** Demote pure-numeral restatements to example (the session-242 precedent for band_gap_it_from_bit), or replace anomaly_spin10_spinor16's hardcoded 0 with an opaque Prop + named Mathlib-debt axiom so the unproved group theory is visible in #print axioms instead of silently true.

#### 51. [MEDIUM] `PhysProof/Physics/GUT/SymmetryBreaking.lean:710` — Numerology theorem family across GUT files, including verbatim duplicate theorems counted twice

*○ unverified* · category: honesty

A family of physics-named theorems whose statements are pure numeral arithmetic: hierarchy_ratio ((16:ℕ)-2=14, 'the hierarchy problem'), massive_boson_count and goldstone_count (lines 623/632 — the IDENTICAL statement (5^2-1)-(3^2-1+(2^2-1)+1)=12 under two names), GeorgiGlashow.lean su5_dim and su5_adjointDim (lines 148/559 — identical (5:ℕ)^2-1=24 twice), PatiSalam.lean patiSalam_new_bosons (21-12=9, line 654), Spin10Model.lean spinor_su5_decomposition (10+5+1=16, line 180), StandardModelGroup.lean weinbergAngle_GUT_value (rfl on a literal, line 475). None reference a formal definition (group, representation, or Lagrangian); each inflates the genuine-proof count and the duplicates double-count. The four detectors miss these because the statements are true and non-True-typed.

```
theorem hierarchy_ratio : (16 : ℕ) - 2 = 14 := by norm_num  /  theorem goldstone_count : (5 ^ 2 - 1) - (3 ^ 2 - 1 + (2 ^ 2 - 1) + 1) = 12 := by norm_num
```

**Proposed solution:** Convert pure-numeral statements to example blocks (preserving the pedagogy without 'done' inflation), delete one of each verbatim duplicate pair, and where possible restate against real defs (e.g. Fintype.card of a generator type) so the arithmetic checks an actual formal object.

#### 52. [MEDIUM] `PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean:210` — SQB_zero_of_minimal docstring describes a state-concentration hypothesis that the type does not contain

*○ unverified* · category: honesty

Docstring: 'A state that lives entirely in a one-dimensional macrostate has zero quantum Boltzmann entropy... Stated for the clean case where the chosen macrostate has dimension 1 (so log d = 0) and carries all the probability.' The actual hypothesis is hdim : ∀ a, C.dim a = 1 — ALL macrostates are one-dimensional and there is no 'carries all the probability' condition (α and t are arbitrary and unused beyond appearing in the conclusion). What is proved is that a fully fine-grained coarse-graining has identically zero entropy, a different and physically weaker statement than the advertised Quantum-Past-Hypothesis bounce condition. This is the root cause of the FineTuning-level overclaim.

```
theorem SQB_zero_of_minimal (C : Coarsegraining D m) (α : Fin D → ℂ) (E : Fin D → ℝ) (t : ℝ) (hdim : ∀ a, C.dim a = 1) : SQB C α E t = 0
```

**Proposed solution:** Either strengthen the statement to match the docstring (∃ a₀ with C.dim a₀ = 1, pa vanishing for a ≠ a₀, concluding SQB = 0 — this needs only ∀a≠a₀, pa=0 plus dim a₀=1) or rewrite the docstring to say 'every macrostate is one-dimensional, so the entropy functional is identically zero'.

#### 53. [MEDIUM] `PhysProof/Physics/CondensedMatter/CrystalLattice.lean:197` — reciprocalBasis never proven to satisfy its defining duality b_i·a_j = 2πδ_ij; matrix inverse used without an invertibility bridge from linearIndependent

*○ unverified* · category: robustness

The docstring asserts 'Construct the reciprocal basis satisfying b_i · a_j = 2π δ_{ij}' but no theorem in this file (or anywhere in the repo — reciprocalBasis has zero external references) verifies the relation. The construction uses Mathlib's total-function A⁻¹, which silently returns junk for non-invertible matrices, and the link from the structure's linearIndependent field to invertibility of basisMatrix is never established. ReciprocalLattice (line 183) is a constraint-free type alias (any d-tuple of vectors) despite its docstring's orthogonality claims, so BrillouinZone and BlochTheory consume an unverified construction. The file also has zero inline #check/example despite the project convention.

```
noncomputable def BravaisLattice.reciprocalBasis ... := let A := _L.basisMatrix; let B := (2 * Real.pi) • A⁻¹ᵀ; fun i => ...
```

**Proposed solution:** Add the spec theorem reciprocalBasis_dual : ⟪L.reciprocalBasis i, L.basis j⟫ = 2π * if i = j then 1 else 0, proving basisMatrix invertibility from linearIndependent first; if not yet provable, state it as a typed sorry so the gap is tracked.

#### 54. [LOW] `PhysProof/Physics/GUT/CouplingUnification.lean:208` — runningCouplingInverse docstring states the RG ODE with the wrong sign relative to its own definition and the file's β-sign convention

*○ unverified* · category: consistency

The def implements 1/α(μ) = 1/α(μ₀) + b/(2π)·ln(μ/μ₀), whose derivative in ln μ is +b/(2π), and with b₃ = 7 this correctly makes SU(3) asymptotically free. But the docstring directly beneath claims 'This is the exact solution of d(1/α)/d(ln μ) = -b/(2π)', and the module header (line 26) states the same minus-sign ODE — under which b₃ = 7 > 0 would mean SU(3) is NOT asymptotically free, contradicting the header's own convention note '(Sign convention: bᵢ > 0 means asymptotic freedom.)'. The code is right; the documentation of the defining equation is wrong in two places.

```
def runningCouplingInverse (α_inv_0 : ℝ) (b : ℝ) (μ μ₀ : ℝ) : ℝ := α_inv_0 + b / (2 * Real.pi) * Real.log (μ / μ₀)  -- docstring: "the exact solution of d(1/α)/d(ln μ) = -b/(2π)"
```

**Proposed solution:** Change both ODE statements to d(1/α)/d(ln μ) = +b/(2π) (or equivalently dα/dlnμ = -(b/2π)α²) to match the definition and the asymptotic-freedom convention.

#### 55. [LOW] `PhysProof/Physics/GUT/AnomalyCancellation.lean:60` — Module header contains abandoned draft reasoning with an incorrect gravitational-anomaly condition

*○ unverified* · category: consistency

The published module docstring includes stream-of-consciousness draft text: 'T(10) · dim(10) = 3/2 · 10 = 15/2... wait, let's be more careful. Actually, the gravitational anomaly condition is just Σᵢ dim(Rᵢ) = 0 (mod something)'. Besides the unprofessional 'wait/actually/(mod something)' fragments, the stated condition is wrong — the mixed gravitational-U(1) anomaly condition is Tr(Y) = 0 (which the file's own theorems at lines 235/246 correctly implement), not a dimension sum mod anything.

```
- T(10) · dim(10) = 3/2 · 10 = 15/2... wait, let's be more careful.\nActually, the gravitational anomaly condition is just\n    Σᵢ dim(Rᵢ) = 0 (mod something)
```

**Proposed solution:** Replace the draft paragraph with the correct statement: the mixed gravitational-gauge anomaly for U(1) factors requires the sum of hypercharges (weighted by multiplicity) to vanish, Tr(Y) = 0, as proved in gravitational_anomaly_cancels'.

#### 56. [LOW] `PhysProof/Physics/Classical/Noether.lean:51` — Stale honesty metadata: header says 'All proofs are sorry-filled stubs' and a proof comment claims 'three sorry'd hypotheses' in a fully proved, guard-protected file

*○ unverified* · category: consistency

The module header's '## Sorry status' section (line 49-51) states 'All proofs are `sorry`-filled stubs', while the NARRATIVE block (line 118-120) and five assert_no_sorry guards (lines 763-767) correctly record the file as fully proved. Inside time_translation_implies_energy_conservation, the comment at line 700 says 'The three sorry'd hypotheses are regularity:' immediately above three fully written proofs. These are underclaims rather than overclaims, but stale sorry-status prose in module headers feeds documentation/dashboard pipelines and erodes trust in the honest-count surfaces.

```
## Sorry status\n\nAll proofs are `sorry`-filled stubs.
```

**Proposed solution:** Delete or update the '## Sorry status' header section to 'fully proved, guarded by assert_no_sorry' and rewrite the line-700 comment to 'The three regularity hypotheses are discharged below:'.


### Lean — Foundations (non-capstone)

#### 57. [HIGH] `PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean:364` — Bridge theorem hasMassGap_implies_vacuumExcitation_impossible never uses the mass-gap hypothesis — conclusion is a tautology of spectralEnergies' definition

*✓ confirmed (high)* · category: honesty

`_hgap : HasMassGap T hsa E Δ` is underscore-unused, and the conclusion `(physicalVacuumExcitationTask Δ (spectralEnergies Δ)).IsImpossible` holds for EVERY Δ and every operator because `spectralEnergies Δ := {e | ¬(0 < e ∧ e < Δ)}` excludes the gap by definition. The advertised bridge from the spectral-measure HasMassGap to constructor theory is decorative: neither T, hsa, E, nor the gap property appears in the proof (`physicalExcitation_impossible Δ (spectralEnergies Δ) ...`). The name and the 'Bridge Theorem' docstring claim an implication whose antecedent does no work.

```
(E : SpectralMeasure T hsa) (Δ : ℝ) (_hgap : HasMassGap T hsa E Δ) :
    (physicalVacuumExcitationTask Δ (spectralEnergies Δ)).IsImpossible
```

**Proposed solution:** Define the allowed-energy set FROM the spectral measure (e.g. the support of E) and use `hgap` to prove that set excludes (0, Δ); or rename/re-document the theorem as a definitional restatement and add an honest `_unconditional`-style sorry for the real bridge.

**Verifier note:** Confirmed tautology: spectralEnergies Δ := {e | ¬(0<e ∧ e<Δ)} is defined independently of T/hsa/E, and the proof body uses only zero_mem_spectralEnergies + spectralEnergies_no_gap, so the conclusion holds for every Δ with no operator and no gap; the unused _hgap is pure decoration, and the file's NARRATIVE block misdescribes the proof as deriving the exclusion from the spectral measure — the advertised spectral-to-constructor bridge does not exist in the type.

#### 58. [HIGH] `PhysProof/Foundations/Probability/BornRuleFromBits.lean:266` — born_rule_from_algorithmic_probability ('Theorem 12') contains no algorithmic-probability content — repackages its own hypothesis

*✓ confirmed (high)* · category: honesty

The docstring claims consistency 'p(x) ≤ C · M(x)' between the Born rule and the Solomonoff prior, but the type mentions no interpreter, no Solomonoff prior, and no constant: from hypothesis `∑ normSq = 1` it concludes `(∀ i, 0 ≤ normSq) ∧ (∑ normSq = 1)` — the second conjunct is the hypothesis verbatim and the first is `Complex.normSq_nonneg`. The binder `hn : 0 < n` is also unused. It is guarded by `assert_no_sorry` and counted as done, but the name 'Born rule FROM algorithmic probability' claims strictly more than the type proves.

```
(∑ i, Complex.normSq (amplitudes i) = 1) →
    (∀ i, 0 ≤ Complex.normSq (amplitudes i)) ∧
    (∑ i, Complex.normSq (amplitudes i) = 1) := by
```

**Proposed solution:** State the actual consistency claim (∃ C > 0, ∀ i, normSq (amplitudes i) ≤ C * solomonoffPrior U (encode i)) under a dominance hypothesis, leaving a documented sorry if unproved; or rename to born_probabilities_well_defined and strip the overclaiming docstring.

**Verifier note:** Confirmed conditional-form repackaging: the conclusion is (normSq_nonneg ∧ hypothesis-verbatim), hn is unused, and no interpreter/Solomonoff prior/constant C appears anywhere in the type despite the docstring's p(x) ≤ C·M(x) claim — the Caveats section admits 'consistency, not derivation' but the type is not even a consistency statement, just well-definedness of Born probabilities, counted done under assert_no_sorry.

#### 59. [HIGH] `PhysProof/Foundations/QuantumDarwinism/Redundancy.lean:318` — redundancy_scales_linearly has a quantifier-order bug: C is chosen after N, so the proof picks C = N and establishes only redundancy ≥ 1

*✓ confirmed (high)* · category: correctness

The Blume-Kohout–Zurek claim in the docstring is R_δ ≥ N / C(δ, d, η) with C independent of N — i.e. linear scaling. In the Lean statement `∃ (C : ℝ), 0 < C ∧ redundancy setup δ ≥ N / C`, C is existentially quantified after N and setup, so the statement is equivalent to mere positivity of redundancy; the proof indeed instantiates `refine ⟨(N : ℝ), hN_pos, ?_⟩` and shows `redundancy setup δ ≥ 1`. The name 'scales_linearly' and the η-hypotheses suggest scaling content the type does not carry (η is used only to certify Finset.univ meets the threshold).

```
∃ (C : ℝ), 0 < C ∧ redundancy setup δ ≥ N / C := by
  ...
  refine ⟨(N : ℝ), hN_pos, ?_⟩
```

**Proposed solution:** Quantify C before N (state for all N a single C(δ, η, S) works) or state the concrete bound redundancy ≥ N·η/((1-δ)·S+η)-style inequality derivable from the hη linear-growth hypothesis; otherwise rename to redundancy_pos/redundancy_ge_one.

**Verifier note:** Quantifier-order bug confirmed: ∃ C after N makes the statement equivalent to 0 < redundancy (take C = N/r), the proof instantiates C := N and proves only redundancy ≥ 1 (lines 376-378), while the docstring claims Blume-Kohout–Zurek's R_δ ≥ N/C(δ,d,η) with N-independent C — the proof does honest work for redundancy ≥ 1 but the type carries no scaling content, and unlike the adjacent theorem this one is not labeled '(conditional form)'.

#### 60. [HIGH] `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:446` — strong_qd_implies_approx_sbs concludes only '∃ C, 0 < C ∧ C ≤ √ε + √δ' — a statement about real numbers with no reference to the quantum state

*✓ confirmed (high)* · category: honesty

The conclusion never mentions setup, the state, SBS, or trace distance: it asserts the existence of a positive real ≤ √ε + √δ, which is trivially true for any ε, δ > 0 (the proof takes C = √ε + √δ with le_refl). The QD hypothesis `h_qd` is never used. The NOTE admits simplification but describes the statement as 'existence of the O(√ε+√δ) bound', which still overstates it — there is no bound on anything. Per core principle 5 this weakened conclusion forfeits the proof's content and should have been a typed sorry.

```
∃ (C : ℝ), 0 < C ∧ C ≤ Real.sqrt ε + Real.sqrt δ := by
  exact ⟨Real.sqrt ε + Real.sqrt δ, ..., le_refl _⟩
```

**Proposed solution:** Restate with the trace-distance-to-SBS conclusion (as a documented sorry or behind a named hypothesis/axiom per project idiom), or delete: the current theorem records nothing about quantum Darwinism.

**Verifier note:** Confirmed: the conclusion ∃ C, 0 < C ∧ C ≤ √ε+√δ is a pure real-number triviality closed with le_refl, h_qd is never used, and no state/trace-distance/SBS appears in the type; the in-code NOTE admits the simplification but a weakened-to-trivial conclusion is exactly what core principle 5 forbids (typed sorry is the project idiom, not conclusion-softening), so the NOTE does not protect it.

#### 61. [HIGH] `PhysProof/Foundations/Pregeometry/CausalSet.lean:303` — bekenstein_constrains_causet_size proves only 0 < exp(2πRE) — exponential positivity under a Bekenstein-bound name

*✓ confirmed (high)* · category: honesty

The docstring claims 'the number of causal set elements n satisfies n ≤ exp(2πRE)', but the type contains no causal set, no cardinality, and no inequality between them — just positivity of the exponential, closed by `Real.exp_pos`. Both hypotheses `0 < R` and `0 < E` are unused (`intro R E _hR _hE`). This is exactly the 'vacuous conclusion under physics-meaningful name' shape the project's detectors miss (the conclusion is not literally True, so detect-vacuous won't fire).

```
0 < Real.exp (2 * Real.pi * R * E) := by
  intro R E _hR _hE
  exact Real.exp_pos _
```

**Proposed solution:** State the actual bound, e.g. for `[Fintype C]` with a faithful embedding into the (R,E) region: `(Fintype.card C : ℝ) ≤ Real.exp (2 * π * R * E)` (as a documented sorry or opaque-Prop + named axiom per project idiom), or delete the theorem.

**Verifier note:** Confirmed: the type is bare positivity of exp(2πRE) proved by Real.exp_pos with both hypotheses unused, no causal set or cardinality n anywhere despite the docstring's n ≤ exp(2πRE) claim — and the same file uses the honest opaque-Prop+axiom idiom for order_plus_number_eq_geometry immediately above, so the honest pattern was available and not applied; matches the project's own documented vacuous-conclusion statement-bug class that detect-vacuous misses.

#### 62. [MEDIUM] `PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean:180` — Flagship 'Theorem 9' mass_gap_as_impossible_task has uninstantiable (contradictory) hypotheses — vacuously true

*✓ confirmed (high)* · category: honesty *(severity revised high→medium by verifier)*

The theorem requires both `_hΔ : 0 < Δ` and `lowEnergyAttribute Δ = ∅`. But `lowEnergyAttribute Δ = {s | 0 < s.energy ∧ s.energy < Δ}` over the unconstrained `EnergyState` (any real energy) is nonempty for every Δ > 0 (witness ⟨Δ/2⟩), so the hypothesis pair can never be instantiated and the theorem is vacuously true. The file's own later docstring (line 342: 'lowEnergyAttribute Δ is always nonempty for Δ > 0') proves the vacuity, yet the module docstring counts this among 'All five theorems in the file... fully proved'. The docstring also claims 'if and only if' while the type is one implication.

```
theorem mass_gap_as_impossible_task (Δ : ℝ) (_hΔ : 0 < Δ) :
    (lowEnergyAttribute Δ = ∅) →
    (vacuumExcitationTask Δ).IsImpossible
```

**Proposed solution:** Either drop `_hΔ` (so the Δ ≤ 0 instantiations exist) and rename/re-document honestly, or restate over `PhysicalEnergyState` where the emptiness hypothesis is satisfiable for Δ > 0; update the module docstring to stop counting it as a contentful proof.

**Verifier note:** Vacuity confirmed: witness ⟨Δ/2⟩ makes lowEnergyAttribute Δ nonempty for every Δ>0, so the hypothesis pair (0<Δ, lowEnergyAttribute Δ=∅) is uninstantiable, and the docstring's 'if and only if' overclaims the one-directional type; however the file explicitly documents this exact vacuity (bridge docstring, lines 340-347) and ships the non-vacuous PhysicalEnergyState bridge as the intended content, so the residual defect is the stale flagship docstring and the gratuitous unused _hΔ rather than hidden vacuity — severity revised down one level.

#### 63. [MEDIUM] `PhysProof/Foundations/Probability/BornRuleFromBits.lean:305` — solomonoff_bounds_born_probability ('Bridge 9') proves no bound between the two quantities in its name

*○ unverified* · category: honesty

The conclusion is a three-way conjunction of (a) normSq nonnegativity, (b) solomonoffPrior nonnegativity, and (c) the normalization hypothesis `hnorm` repackaged. No inequality relating Born probability to the Solomonoff prior is stated, despite the name 'bounds' and the docstring sentence 'the Solomonoff prior provides a universal upper bound on any computable probability assignment — including the Born rule'. The third conjunct's comment '(enabling comparison)' restates only the Born side. The docstring does admit the full theorem 'requires the Solomonoff dominance theorem', but the name and lead claim remain stronger than the type.

```
(∀ i, 0 ≤ Complex.normSq (amplitudes i)) ∧
    (∀ i, 0 ≤ solomonoffPrior U (encode i)) ∧
    (∑ i, Complex.normSq (amplitudes i) = 1) := by
```

**Proposed solution:** Rename (e.g. born_and_solomonoff_nonneg) or strengthen the conclusion to an actual comparison via solomonoff_dominance applied to an encoding-induced ComputableMeasure.

#### 64. [MEDIUM] `PhysProof/Foundations/Probability/MartinLofRandomness.lean:728` — spectral_gap_is_compressible is vacuous: '∃ answer, hasGap spec = answer ∧ (answer = true ∨ answer = false)' holds for any Bool function

*○ unverified* · category: honesty

The 'Bridge 10' docstring claims the gap question is 'the COMPRESSIBLE part of the spectrum' connecting Martin-Löf randomness to the BF gap detector, but the type asserts only that `hasGap spec` is a Bool equal to itself and is true-or-false — provable for any function into Bool with `⟨hasGap spec, rfl, by cases ...⟩`. No K_bits, no compression, no randomness notion appears. Unlike the file's other documented vacuities (mlrandom_implies_incompressible), this one is not flagged as vacuous anywhere.

```
∃ (answer : Bool), hasGap spec = answer ∧
    (answer = true ∨ answer = false) := by
  exact ⟨hasGap spec, rfl, by cases hasGap spec <;> simp⟩
```

**Proposed solution:** State a real compressibility claim, e.g. K_bits U [gap-bit encoding] ≤ c for a constant independent of spec (the 1-bit output bound), or mark the theorem as a documentation tautology and remove the 'theorem' framing from the bridge docstring.

#### 65. [MEDIUM] `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:414` — sbs_characterization is a structure-field projection presented as the Horodecki–Korbicz–Horodecki characterization theorem

*○ unverified* · category: honesty

The docstring states the HKH 2015 iff (SBS ↔ full mutual information ∧ zero discord), but the type concludes exactly `sbs.orthogonal_supports` — a field of the hypothesis structure — and the proof is the one-line projection. The trailing NOTE admits 'SIMPLIFIED', and `_hd`/`_hN` are unused, but the theorem name still carries the characterization claim and contributes a 'done' count for content that is a hypothesis restatement (the same shape the conditional-form scanner flags elsewhere but missed here because it is a field projection, not an anonymous constructor of binders).

```
(sbs : SpectrumBroadcastStructure d N H_S H_E) :
    ∀ k : Fin N, ∀ i j : Fin d, i ≠ j → ... = 0 := by
  exact sbs.orthogonal_supports
```

**Proposed solution:** Rename to SpectrumBroadcastStructure.orthogonal_supports' (an accessor lemma) and keep the HKH iff as a separately-stated documented sorry; extend the conditional-form scanner to catch single-field-projection bodies.

#### 66. [MEDIUM] `PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean:115` — wheeler_bit_not_hidden_variable: both QuantumBitSource binders are dead — the theorem is bells_theorem restated

*○ unverified* · category: honesty

The binders `qbs₁ qbs₂ : QuantumBitSource` appear in neither the hypothesis `h` nor the conclusion `False`; the proof body is `bells_theorem h`. The name and docstring claim a result about measurement-produced bits ('A QuantumBitSource ... cannot in general be simulated by any LocalHiddenVariableModel'), but the type makes no connection between QuantumBitSource and the LHV model — the bit-source framing is purely decorative, so the theorem adds nothing over bells_theorem while presenting itself as a new Wheeler-specific result guarded by assert_no_sorry.

```
theorem wheeler_bit_not_hidden_variable
    (qbs₁ qbs₂ : QuantumBitSource)
    (h : ∃ (model : LocalHiddenVariableModel), ...) :
    False :=
  bells_theorem h
```

**Proposed solution:** Either connect the bit sources to the model (e.g. hypothesis that the model's correlations reproduce the qbs born_rule statistics) or drop the unused binders and rename the theorem as a corollary alias of bells_theorem.

#### 67. [MEDIUM] `PhysProof/Foundations/ItFromBit/GapCorrectness.lean:632` — Stale disabled assert_no_sorry guards and contradictory sorry-status claims on the it_from_bit capstone chain

*○ unverified* · category: consistency

The tail block disables six regression guards with '-- NOTE: Many guards temporarily disabled — bitmap native_decide proofs sorry'd ... Restore when toolchain is updated', including `gapDetectorUnary_correct` — the load-bearing dependency of the it_from_bit capstone. But no live `sorry` token exists anywhere under Foundations/ItFromBit/ today, so the guards' justification is stale and the capstone chain runs without sorry-regression protection. Meanwhile the same file's header (line 66) still says gapDetectorUnary_correct is '(sorry'd)' and ItFromBit.lean line 11 says 'it_from_bit meta-theorem has 1 open sorry', directly contradicting ItFromBit.lean's narrative (line 118) that 'its entire dependency chain ... is likewise sorry-free'. One of these surfaces is wrong; honesty-accounting readers cannot tell which.

```
-- NOTE: Many guards temporarily disabled — bitmap native_decide proofs sorry'd
-- assert_no_sorry gapDetectorUnary_correct  -- skip: transitive sorry
```

**Proposed solution:** Re-enable the six assert_no_sorry guards (a build will confirm whether the transitive sorry is truly gone) and reconcile the three contradictory status comments (GapCorrectness.lean:66, ItFromBit.lean:11/52 vs ItFromBit.lean:118).

#### 68. [LOW] `PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean:174` — quantum_classical_without_LHV is a two-field projection of its hypothesis structure

*○ unverified* · category: honesty

The conclusion is exactly `⟨chain.has_decoherence, chain.no_hidden_variables⟩` — both conjuncts are fields of the `QuantumToClassicalChain` hypothesis. The docstring frames it as 'the formal statement that Wheeler was right and Zuse/Wolfram/Fredkin were wrong', but the theorem only unpacks what an instance of the structure must already prove. Mitigating: the no_hidden_variables field is genuinely provable (bells_theorem), so the structure is instantiable; still, the theorem itself carries no content beyond projection and evades the conditional-form scanner (field projections, not binder repackaging).

```
chain.decoherence_model.HasDecoherence ∧
    ¬ ∃ (model : LocalHiddenVariableModel), ... :=
  ⟨chain.has_decoherence, chain.no_hidden_variables⟩
```

**Proposed solution:** Provide a concrete instance of QuantumToClassicalChain (making the projection meaningful as an existence result), or downgrade the docstring to describe an accessor.

#### 69. [LOW] `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:268` — K_not_computable name overclaims: the statement is 'K is not a function of string length uniformly in U', not non-computability

*○ unverified* · category: honesty

The theorem refutes `∃ f : ℕ → ℕ, ∀ U x, K_U(x) = f x.length` using a purpose-built interpreter where K([0])=1 and K([1])=0. No computability notion appears; f is an arbitrary function and the quantification over all interpreters (including non-universal auxInterp) does the work. The comment block above (lines 230–233) honestly explains the true non-computability needs a halting/Berry argument and calls this 'the weaker but still important fact', but the declaration itself has no docstring and the exported name says non-computability.

```
theorem K_not_computable :
    ¬ ∃ (f : ℕ → ℕ), ∀ (U : UniversalInterpreter) (x : List UInt8),
      kolmogorovComplexity U x = f x.length := by
```

**Proposed solution:** Rename to K_not_function_of_length (or similar) and attach the existing honest explanation as the declaration's docstring; keep K_not_computable as a documented open target if the real theorem is intended.


### Lean — Validation

#### 70. [HIGH] `PhysProof/Validation/LandauerTest.lean:135` — Landauer flagship test: bound named 'Landauer principle' cannot test the principle, and the Berut value as encoded violates it

*✓ confirmed (high)* · category: correctness

The encoded Berut 2012 value is 0.71 +/- 0.05 'in units of kT ln 2'. In those units Landauer's principle requires Q >= 1, so the encoded measurement sits ~5 sigma BELOW the bound the file exists to validate (Berut's paper reports heat approaching kT ln 2 from above, in kT units, so this is most likely a kT vs kT-ln-2 unit error). The docstring rationalizes it with inverted physics ('below the Landauer limit due to quasi-static protocol' — quasi-static erasure approaches the bound from above; it cannot undershoot it for complete erasure), and the long-chain theorem (line 233) kernel-certifies 'Berut undersaturates' (0.76 < 1) as if it were expected behavior. Meanwhile the @experiment YAML (lines 31-32) declares theory_bound "[0, 2]" with theory_bound_name "Landauer principle" and pass: true — a bound that includes the forbidden region [0,1), so the consistency theorem can never falsify the principle. Side errors in the same file: REFERENCES cites 'Jun, Gavrilov & Bhatt' (actual third author: Bechhoefer) and YAML says lab 'Maryland' (Bechhoefer's lab is at Simon Fraser); the dimensionless ratio carries dimension := Dimension.energy.

```
value := 71 / 100 -- 0.71 (in units of kT ln 2)  ...  (below the Landauer limit due to quasi-static protocol)  ...  theory_bound: "[0, 2]" / theory_bound_name: "Landauer principle"
```

**Proposed solution:** Re-derive the Berut number from the paper (likely ~0.71 kT = ~1.02 kT ln 2, or add the incomplete-erasure caveat), change the theoretical bound to [1, 2] (or [1-sigma_allowance, 2]) so it actually encodes Q >= kT ln 2, and fix the docstring narrative, author name, lab, and dimension field.

**Verifier note:** All evidence verified in-file: 0.71 'in units of kT ln 2' (line 135) sits 1-sigma band [0.66,0.76] below the Landauer bound of 1, the long-chain theorem (line 233) kernel-certifies 0.76 < 1 as expected behavior, and theory_bound [0,2] / Set.Icc 0 2 includes the forbidden region [0,1) so the consistency proof can never test the named principle; web search confirms Berut's quasi-static heat saturates the bound FROM ABOVE (docstring physics inverted), the Jun 2014 third author is Bechhoefer not 'Bhatt', and the lab is Simon Fraser not 'Maryland'. Only the dimension:=Dimension.energy side-claim is weak (energy-in-natural-units is a defensible idiom), but it is peripheral.

#### 71. [HIGH] `PhysProof/Validation/ParticlePhysics/GUTTest.lean:152` — GUTTest: @experiment YAML declares two passing tests with zero consistency proofs in the file; Lean bound is self-referential and contradicts the YAML bound

*✓ confirmed (high)* · category: honesty

The @experiment block marks both proton_lifetime_limit (theory_bound "[1e34, inf)", line 24, pass: true line 26) and weak_mixing_angle_pdg (theory_bound "[0.22, 0.24]", pass: true line 39) as passing, but the file contains no consistentWith/isConsistent theorem at all (grep confirms zero occurrences) — the dashboard renders kernel-checked passes that do not exist. Worse, the only TestablePrediction instance defines the theoretical bound AS the measurement's own value (Set.Ici (proton_lifetime_limit.value)), so even if a consistency theorem were added it would be true by construction and disagrees with the YAML's [1e34, inf). The lifetime also carries dimension := Dimension.dimensionless despite being in years.

```
theoreticalBound := Set.Ici (proton_lifetime_limit.value : ℝ)   -- vs YAML line 24: theory_bound: "[1e34, inf)" ... pass: true
```

**Proposed solution:** Change theoreticalBound to the YAML's independent bound Set.Ici (10^34 : ℝ), add the two missing consistency theorems (or set pass: false / remove the YAML rows), and use Dimension.time_ for the lifetime.

**Verifier note:** Verified: zero isConsistent/consistentWith occurrences in GUTTest.lean while 62/85 Validation files have them (the project norm), yet both YAML entries declare pass:true which flows ungated into the published experiment-benchmark.json pass counts; line 152 confirms theoreticalBound := Set.Ici (proton_lifetime_limit.value) which with uncertainty=0 makes any future consistency theorem true by le_refl and contradicts the YAML [1e34,inf); line 121 confirms dimension:=Dimension.dimensionless for a lifetime in years though Dimension.time_ exists. Minor caveat: 'dashboard renders kernel-checked passes' is a slight rhetorical stretch (pass is a YAML field; exact dashboard wording unverified) and the physics values themselves are correct, so HIGH is the top of the defensible range, not inflated >=2 levels.

#### 72. [MEDIUM] `PhysProof/Validation/DigitalTest.lean:114` — Planck length encoded a factor of 10 too large for the stated unit (10^-40 m instead of 10^-41 m)

*○ unverified* · category: correctness

l_P = 1.616255e-35 m. In units of 10^-40 m that is 161625.5, but the file stores 1616255 with the comment 'in units of 10^-40 m' — i.e. 1.616255e-34 m, ten times the CODATA value (the docstring at line 107-108 states both the correct SI value and the wrong unit). The uncertainty (18) has the same 10x error, and the @experiment YAML (unit: "1e-40 m", theory_bound "[1600000, 1700000]") propagates the wrong unit to the dashboard. The YAML also marks planck_length_codata pass: true though no consistency theorem against [1600000, 1700000] exists in the Lean file. No proof breaks (the digits are internally consistent), but the database-of-record number does not equal the physical quantity in the declared unit.

```
value := 1616255 -- in units of 10⁻⁴⁰ m   (docstring: "Value: 1.616255 × 10⁻³⁵ m. We store this in units of 10⁻⁴⁰ m")
```

**Proposed solution:** Change the unit annotations (Lean comments, docstring, and @experiment YAML) to 10^-41 m, or rescale value/uncertainty to 161625.5/1.8 — and add the missing Lean consistency theorem or drop pass: true.

#### 73. [MEDIUM] `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean:396` — gw150914_long_chain_mass_energy_conservation_1sigma: name claims mass-energy conservation but the inequality omits the radiated energy

*○ unverified* · category: honesty

The theorem name and docstring claim a 'mass-energy conservation 1-sigma-consistent' check tying four measurements together, but the mass-balance conjunct proved is only M1_lo + M2_lo <= M_f_hi (31+25 <= 65.9), which never mentions E_rad; the radiated energy appears only as a separate positivity conjunct. Conservation (M1+M2 = M_f + E) at interval level needs both corner inequalities including E (e.g. M_f_lo + E_lo <= M1_hi + M2_hi is never proved), and the physically interesting direction — final mass strictly below initial total (the mass deficit) — is absent. As stated, the 'conservation' theorem would also be satisfied by data where the final hole was HEAVIER than the inspiral pair.

```
theorem gw150914_long_chain_mass_energy_conservation_1sigma : ((gw150914_primary_initial_mass.value : ℝ) - ...) + ((gw150914_secondary_initial_mass.value : ℝ) - ...) ≤ ((gw150914_final_mass.value : ℝ) + (gw150914_final_mass.uncertainty : ℝ)) ∧ ...
```

**Proposed solution:** Add the second corner inequality including E_rad (M_f_lo + E_lo <= M1_hi + M2_hi) and the deficit direction (M_f_hi + something vs initial), or rename/re-docstring the theorem to what it proves (a one-sided 1-sigma compatibility corner).

#### 74. [MEDIUM] `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean:171` — 90% CL upper limit encoded as point measurement {1.3} with zero uncertainty — interval semantics inverted

*○ unverified* · category: honesty

Measurement.interval is documented as 'the range of values consistent with the measurement', but graviton_mass_upper_limit stores the LIGO-Virgo upper limit m_g <~ 1.3e-23 eV as value := 1.3, uncertainty := 0, producing the singleton interval {1.3} — which excludes m_g = 0, the GR value the experiment is fully consistent with, and asserts the graviton mass IS 1.3e-23 eV. The downstream gravitonMassTest_consistent (1.3 in [0,2]) is then physically content-free. The sibling LIV file carries an explicit in-docstring disclaimer for the same encoding (LorentzViolationGRBTest.lean lines 251-252: 'the physical statement is E_QG >= this'); this file does not.

```
value := 13 / 10 -- 1.3 × 10^-23 eV/c²\n  uncertainty := 0
```

**Proposed solution:** Encode one-sided limits honestly: value := 0.65, uncertainty := 0.65 (interval [0, 1.3]), or add the LIV-style disclaimer plus a theorem stating the actual claim (any m_g in [0, 1.3] is allowed; GR's 0 is included).

#### 75. [MEDIUM] `PhysProof/Validation/LandauerTest.lean:170` — landauer_bound_nontrivial: docstring states Q >= kT ln 2, type proves only 0 < 0.99

*○ unverified* · category: honesty

The docstring reads 'The Landauer limit is a lower bound: Q >= kT ln 2 for fast erasure. Both measurements show Q > 0 (the bound is non-trivial)' — but the type proves only that the Jun central value is positive (0 < 0.99 by simp), a literal-constant positivity fact. The name 'landauer_bound_nontrivial' and the first docstring sentence claim the actual Landauer inequality, which is nowhere stated in the file. This is exactly the name/docstring-overclaim pattern the four scanners miss.

```
/-- The Landauer limit is a lower bound: Q ≥ kT ln 2 for fast erasure. ... -/\ntheorem landauer_bound_nontrivial :\n    (0 : ℝ) < (landauer_erasure_jun.value : ℝ) := by
```

**Proposed solution:** Rename to jun_value_positive (or similar) and trim the docstring to what is proved, or state and prove the real inequality 1 <= value + uncertainty (Jun reaches the limit within 1 sigma — already proved in the long-chain theorem).

#### 76. [MEDIUM] `PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean:299` — Tautological TestablePrediction instances: theoretical constants re-packaged as 'measurements' tested against themselves (8+ occurrences)

*○ unverified* · category: honesty

Multiple files encode a theory value as a Measurement with uncertainty 0 and then 'test' it against a singleton bound equal to the same value: HBTCoherenceTest (Icc 2 2 and Icc 1 1, lines 299/304), QuantumAlgorithmBenchmarksTest (Icc 2 2, line 323), SuperDenseCodingTest (Icc 2 2, line 286), PageWoottersTimeEmergenceTest (Icc 1 1, line 303), BoussoBoundTest (Icc 1 1, line 377), LoopQuantumCosmologyBounceTest (Icc 1 1, line 242), SpinNetworkTest (Icc 1 1, line 268); DigitalTest's holometer bound [-1,1] likewise equals the measurement's own normalized interval (line 144). Each consistency theorem is true by construction and could not fail for any input, yet each row appears in the @experiment YAML as pass: true alongside genuine experimental rows, inflating the dashboard's count of theory-vs-experiment validations. Individual docstrings do say 'exact definitional value', but nothing in the pipeline distinguishes these from real tests.

```
noncomputable instance : TestablePrediction HBTThermalTest where\n  theoreticalBound := Set.Icc 2 2\n  measurement := hbt_thermal_g2_zero   -- (value := 2, uncertainty := 0)
```

**Proposed solution:** Add a witness_level / identity flag to these @experiment rows (per the project's existing witness-depth convention) so the dashboard separates definitional identities from empirical validations, or replace the definitional 'measurement' with the actual experimental value (e.g. a real measured g2(0) for thermal light).

#### 77. [LOW] `PhysProof/Validation/QuantumGravity/GravEntanglementTest.lean:335` — 'Cross-reference' theorems are literal-constant positivity facts (0 < bekensteinHawkingEntropy 1) unrelated to their subject

*○ unverified* · category: honesty

bmv_finite_entropy_cross_reference (here) and analog_hawking_cross_reference_real_bh_entropy (GravitonDispersionTest.lean line 286) both prove exactly 0 < bekensteinHawkingEntropy 1 — positivity of 4*pi*1^2, a literal-constant inequality. The docstrings claim they tie 'the BMV entangling phase' / 'the analog Hawking temperature' to the Bekenstein-Hawking structure, but the statements mention neither the phase nor the temperature; the same trivial fact is duplicated in two files under two physics narratives. This is the '0 < c for literal c' vacuity pattern dressed as cross-module content.

```
theorem bmv_finite_entropy_cross_reference :\n    0 < bekensteinHawkingEntropy 1 :=\n  bekensteinHawkingEntropy_pos 1 (by norm_num)
```

**Proposed solution:** Either state a real connection (e.g. bound the BMV phase by a function of the masses' Bekenstein entropy) or demote these to #check-style references in the docstring instead of named theorems.

#### 78. [LOW] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:271` — Magic-state distillation threshold formula '1 - 2 cos(3π/14)' evaluates to -0.56, not the claimed 0.8585

*○ unverified* · category: correctness

The Bravyi-Kitaev 15-to-1 threshold is quoted four times (lines 10, 56, 161, 204 and the docstring at 271) as F_thr = 1 - 2 cos(3π/14) ≈ 0.8585, but cos(3π/14) ≈ 0.7818, so the written expression equals ≈ -0.5637. The numeric value 0.8585 used in the Lean bound (Set.Icc (8585/10000) 1) is plausible (input error rate threshold ~0.141), so the proofs are about the right number, but the algebraic formula propagated through the YAML, relevance text, REFERENCES, and docstring is mathematically wrong.

```
`F_thr = 1 - 2 cos(3π/14) ≈ 0.8585`; above threshold the output
```

**Proposed solution:** Replace the formula with the correct closed form from Bravyi-Kitaev PRA 71, 022316 (2005) (or just cite the numeric threshold 0.8585 without a formula) in all four locations.

#### 79. [LOW] `PhysProof/Validation/ParticlePhysics/WBosonTest.lean:131` — Z boson mass drift: 91.1876 labeled 'PDG 2024' here vs 91.1880 'PDG 2024' in ParticleZooTest (and MutationTest's canonical)

*○ unverified* · category: consistency

WBosonTest stores z_boson_mass_pdg = 91.1876 ± 0.0021 under experimentName 'Z boson mass (PDG 2024)' while citing 'Workman et al. (PTEP 2022, 083C01)' — the PDG 2022 edition and its value. ParticleZooTest.lean line 283 stores 91.1880 ± 0.0020 as 'Z boson mass (PDG 2024)', and MutationTest.lean line 137 asserts the correct value 'should be 91.1880'. Two different numbers carry the same 'PDG 2024' label in the repo whose motto is 'the Lean file IS the database'; the WBosonTest label/year is stale relative to its own citation.

```
value := 911876 / 10000 -- 91.1876 GeV   (vs ParticleZooTest.lean:283  value := 911880 / 10000 -- 91.1880 GeV)
```

**Proposed solution:** Update WBosonTest's z_boson_mass_pdg to 91.1880 ± 0.0020 with the PDG 2024 (Navas et al.) citation, or relabel it 'PDG 2022' to match the Workman citation; re-run the dependent norm_num proofs (w_lighter_than_z, ratio, disjointness all survive).

#### 80. [LOW] `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean:290` — GW250114 horizon-area uncertainties are invented ('illustrative') rather than taken from the cited paper

*○ unverified* · category: honesty

Both GW250114 area Measurements carry uncertainties annotated '± 5% (illustrative; LVK paper reports < 10% credible interval)' — i.e. the sigma stored in the database-of-record is a made-up round number, not the published credible interval, in a framework whose core claim is 'every number is traceable to a published paper'. These measurements feed the area-theorem witness in Foundations/Holography/AreaTheoremGW250114.lean, so any 1-sigma-corner theorem built on them inherits the invented precision.

```
uncertainty := 12000 -- ± 5% (illustrative; LVK paper reports < 10% credible interval)
```

**Proposed solution:** Replace with the published credible-interval half-widths from arXiv:2509.08054 (or widen to the conservative 10% the paper actually reports) and re-check the downstream area-theorem margins.


### Lean — Targets, Axioms & misc

#### 81. [HIGH] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:534` — digital_physics_bootstrap is a P→Q→Q identity whose conclusion repackages its own hypothesis (conditional-form, missed by scanner)

*✓ confirmed (high)* · category: honesty

The theorem billed as 'the central result' and documented as a four-way equivalence (a)↔(b)↔(c)↔(d) actually proves: (it-from-bit statement) → (∃ prog inp fuel, bfRunOnInput prog inp fuel = some [1]) → (∃ detector encoding fuel, bfRunOnInput detector encoding fuel = some [1]). The first hypothesis is bound as `_h_itfrombit` and never used; the conclusion is the second hypothesis with binders renamed. The conclusion is also independently trivially satisfiable (any BF program printing 1). The inline comment claims 'The detector outputs [1] iff the verification process has a gap' but no gap appears in the statement. This theorem is absent from .conditional-form-report.json (the scanner only catches pure anonymous-constructor bodies, and this body is `intro ... exact`).

```
intro _h_itfrombit ⟨prog, inp, fuel, hrun⟩
  exact ⟨prog, inp, fuel, hrun⟩
```

**Proposed solution:** Either restate the conclusion so it genuinely ties the detector to a gap property of the verification process (and mark the open part with a typed sorry), or add an explicit ⚠ VACUITY/conditional-form flag in the docstring and extend the conditional-form scanner to catch intro/exact repackaging.

**Verifier note:** Verified: conclusion is hypothesis 2 with binders renamed (proof is intro/exact re-packaging), hypothesis 1 is underscore-bound and unused, docstring overclaims a four-way equivalence absent from the type, no _unconditional companion exists (unlike it_from_bit_not_LHV in the same file), and .conditional-form-report.json has zero entries for DigitalPhysicsBootstrap.lean so it counts as done — textbook conditional-form per CLAUDE.md principle 5, missed by the anonymous-constructor-only scanner.

#### 82. [HIGH] `PhysProof/Targets/NeuralVerification.lean:866` — ibp_affine_relu_sound is vacuous: the 'computed interval' upper bound is the output value itself; both bound hypotheses unused

*✓ confirmed (high)* · category: honesty

The theorem named 'IBP Soundness for a single-layer affine map + ReLU' concludes only `∃ L U, L ≤ U ∧ L ≤ relu(...) ∧ relu(...) ≤ U`, which is trivially satisfiable for any real value by taking U to be the value itself — exactly what the proof does (L = 0, U = relu(output)). The hypotheses `hbounds` and `hx` (the input intervals that IBP is supposed to propagate) are never used. The statement carries zero interval-bound-propagation content while the name and docstring claim soundness of the TorchLean IBP transfer rule. Not flagged by any detector (the trivial-witness existential hides inside a conjunction).

```
exact ⟨0, relu (∑ i, w i * x i + b), relu_nonneg _,
    relu_nonneg _, le_refl _⟩
```

**Proposed solution:** Restate with computable bounds depending on lo/hi (e.g. L = relu(∑ min(wᵢlᵢ, wᵢuᵢ) + b), U = relu(∑ max(wᵢlᵢ, wᵢuᵢ) + b)) and prove or typed-sorry it; at minimum add a ⚠ VACUITY flag mirroring the s579 HolographicEntropy convention.

**Verifier note:** Verified: witness is ⟨0, relu(output), ..., le_refl⟩ so U is the output value itself, the conclusion ∃L U, L≤U ∧ L≤v ∧ v≤U holds for any real v via ⟨v,v,le_refl,le_refl,le_refl⟩, hbounds/hx are unused, and the file's own narrative lists ibp_affine_relu_sound among results 'all proved outright' while honestly flagging other conditional-form theorems — a vacuous-conclusion-on-le_refl statement bug the project's own standards class as high-value, undetected by any scanner.

#### 83. [MEDIUM] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:666` — Axiom-trace comment omits Lean.ofReduceBool: native_decide silently widens the trust base beyond the documented axiom set

*○ unverified* · category: honesty

kernel_simulable_by_bf (lines 399/405) and all_reductions_are_physical (line 581, used by universe_is_typechecker at line 639) are closed with `native_decide`, which makes them depend on the compiler-trusting axiom `Lean.ofReduceBool`. The file's audit-trail comment above `#print axioms universe_is_typechecker` claims the only dependencies are sorryAx plus Lean's three standard axioms. For a project whose assert_pure_kernel explicitly allows only propext/Classical.choice/Quot.sound, this is a documented-trust-base inaccuracy that the honesty framework would otherwise surface.

```
-- The axiom trace reveals exactly what we depend on:
-- sorryAx (from it_from_bit → gapDetectorUnary_correct) +
-- propext, Quot.sound, Classical.choice (standard Lean axioms)
```

**Proposed solution:** Replace native_decide with decide/simp where feasible (the goals are tiny: string length > 0, list output equality), or update the comment to disclose Lean.ofReduceBool and add it to the audit expectations.

#### 84. [MEDIUM] `PhysProof/Targets/YangMillsMassGap.lean:466` — yang_mills_lattice_mass_gap proves a pure-arithmetic existential mentioning no lattice or operator; docstring calls it 'non-vacuous'

*○ unverified* · category: honesty

The conclusion `∃ Δ, 0 < Δ ∧ Δ ≤ 1/(L+1) ∧ ∀ β > 0, ∃ gap, gap ≥ Δ ∧ gap = β + Δ` references no Hamiltonian, transfer matrix, or spectrum — it is provable for any L by elementary arithmetic (witness Δ = 1/(L+1), gap = β + Δ), which the proof does. The docstring honestly calls it a 'structural stub' but also claims the session-208 version is a 'non-vacuous, L-and-β-binding witness', which overstates: binding witnesses to parameters does not give the statement physical content, and the theorem name claims the Yang-Mills lattice mass gap. None of the vacuity detectors flag it (the conjunction shape is outside their classes).

```
∃ Δ : ℝ, 0 < Δ ∧ Δ ≤ 1 / ((L : ℝ) + 1) ∧
      ∀ (β : ℝ) (_ : 0 < β),
        ∃ (gap : ℝ), gap ≥ Δ ∧ gap = β + Δ := by
```

**Proposed solution:** Restate against the genuine object (e.g. conclude `0 < latticeMassGap …` with explicit spectral hypotheses, delegating to lattice_massGap_pos), or rename to *_interface_stub and delete the 'non-vacuous' wording.

#### 85. [MEDIUM] `PhysProof/Targets/YangMillsMassGap.lean:625` — yang_mills_it_from_bit: the WightmanTheory binder is unused and nothing connects Ham to the Yang-Mills theory

*○ unverified* · category: honesty

The theorem's docstring says 'If the Yang-Mills mass gap exists (the main theorem above), then … the BF gap detector outputs 1', but the binders `qft : WightmanTheory (yangMillsFieldContent G) H_space` (and hence G and its instances) are never used in the proof; there is no hypothesis that Ham is the Hamiltonian of qft. The proved statement is the generic it_from_bit_bridge for an arbitrary self-adjoint operator, decorated with a decorative Yang-Mills binder. Checklist: unused hypothesis + name overclaim.

```
exact it_from_bit_bridge Ham hsa E spec hembed Δ hgap h0 hexcited hΔ_large hE_support
```

**Proposed solution:** Either remove the qft/G binders (and rename to reflect the generic statement) or add a hypothesis linking Ham to qft (e.g. Ham = qft.hamiltonian) so the name is earned.

#### 86. [MEDIUM] `PhysProof/Targets/GrandUnification.lean:516` — grand_unified_bootstrap carries two vacuous conjuncts: ∃ n, n = 95 and ∃ Δ_qcd, 0 < Δ_qcd

*○ unverified* · category: honesty

Conjunct 3, commented 'BF can detect the gap (It from Bit)', is formally `∃ (n : ℕ), n = 95` — trivially true and saying nothing about any BF program (it is the s581 trivial-witness ∃ x, x = c class, hidden inside a conjunction so assert_not_vacuous misses it). Conjunct 1 `∃ Δ_qcd : ℝ, 0 < Δ_qcd` is likewise trivially satisfiable independent of the mass-gap hypothesis. The docstring calls this 'The deepest theorem of PhysProof'. The same `⟨95, rfl⟩` conjunct recurs in grand_unified_bootstrap_unconditional (line 704). Session 610 fixed a vacuous anomaly conjunct in the Spin(10) theorems but these conjuncts remain.

```
/- 3. BF can detect the gap (It from Bit) -/
    (∃ (n : ℕ), n = 95) ∧
```

**Proposed solution:** Replace conjunct 3 with a real claim about the detector (e.g. gapDetectorUnaryAST.length = 95 ∧ the it_from_bit correctness statement) and conjunct 1 with the extracted gap property tied to the hypothesis, or flag both conjuncts as decorative.

#### 87. [MEDIUM] `PhysProof/Axioms/MathLibDebt.lean:158` — Three self-described 'Mathlib-debt axioms' are missing from the mathlibDebtItems/frontierResearchItems ledger

*○ unverified* · category: consistency

The registry is presented as the project's 'honest ledger' and comprehensively lists placeholder and debt axioms (including BoussoBoundHolds.placeholder, BekensteinVerificationBoundHolds.placeholder, etc.), but three axioms whose own docstrings declare them Mathlib debt are absent: transferMatrix_contraction_axiom (MassGapFromLattice.lean:1046, 'Mathlib debt axiom (session 239)'), finite_lattice_gap_decidable_axiom (SpectralGapUndecidability.lean:1140, 'Mathlib debt axiom (session 239)'), and mathlib_debt_spectralMeasure_vanishes_off_spectrum (ItFromBitBridge.lean:359, the name itself says mathlib_debt). Additionally the axiom-discharge baseline report lists finite_lattice_gap_decidable but misses the identically-shaped transferMatrix_contraction discharge, suggesting the scanner also has a blind spot there.

```
private axiom transferMatrix_contraction_axiom {G : Type*} (MassGapFromLattice.lean:1046) — no matching string in mathlibDebtItems
```

**Proposed solution:** Add the three axiom names (with file/LOC/charter-layer annotations) to mathlibDebtItems, and check why the axiom-discharge scanner skipped transferMatrix_contraction (possibly the private modifier in that specific file).

#### 88. [MEDIUM] `PhysProof/Targets/SpectralGapUndecidability.lean:537` — hasSpectralGap docstring says 'for all sufficiently large L' but the definition quantifies over ALL L ≥ 1

*○ unverified* · category: correctness

The docstring (lines 528-531) describes the thermodynamic-limit gap as 'there exists Delta > 0 such that for all sufficiently large L, the finite-volume gap is at least Delta: liminf_{L→∞} gap(H_L) ≥ Delta', citing CPW Def. 1 — an asymptotic condition. The formal definition instead requires the bound at every L ≥ 1, a strictly stronger predicate (a Hamiltonian gapped in the limit but with one small finite-size gap at small L is classified gapless). Since the axiom cubitt_perez_wolf_encoding_halting (line 772) is stated against this exact predicate, the mismatch silently changes what the 146-page CPW paper is being claimed to deliver.

```
def LatticeHamiltonianDesc.hasSpectralGap (desc : LatticeHamiltonianDesc) : Prop :=
  ∃ (Δ : ℝ), 0 < Δ ∧ ∀ (L : ℕ), 1 ≤ L → desc.finiteVolumeGap L ≥ Δ
```

**Proposed solution:** Change the definition to an eventually-quantified form (∃ Δ > 0, ∃ L₀, ∀ L ≥ L₀, gap ≥ Δ) to match CPW Def. 1, or correct the docstring and the axiom's docstring to state the all-L convention explicitly as a deliberate strengthening.

#### 89. [MEDIUM] `PhysProof/Targets/PregeometryTarget.lean:433` — pregeometry_thesis_unconditional docstring claims 'all four bridges' but the statement contains only two conjuncts

*○ unverified* · category: honesty

The docstring says the theorem provides 'witnessing data for each of the four bridges (causal set + Lorentzian target + Jacobson data + Landauer floor) such that all four substantive existentials are simultaneously satisfied'. The actual type is a two-conjunct conjunction (gravity_to_matter + the_bootstrap floor witnesses); the bits_to_geometry and geometry_to_gravity existentials are not included. Docstring claims strictly more than the type proves (checklist item 6) on an honesty-companion theorem.

```
theorem pregeometry_thesis_unconditional :
    (∃ (M : PhysProof.Pregeometry.LorentzianManifold), 0 < M.dim) ∧
    (∃ (kT_ln2 : ℝ), 0 < kT_ln2) :=
```

**Proposed solution:** Either conjoin all four bridge companions (bits_to_geometry_unconditional and geometry_to_gravity_unconditional already exist in the file) or fix the docstring to say two.

#### 90. [MEDIUM] `PhysProof/Targets/ConstructiveProofChain.lean:276` — Chain step 2 'Cluster Expansion' marked .proved, but its keyResult is a trivial pointwise bound, not convergence

*○ unverified* · category: honesty

The DAG entry claims status := .proved with output 'Convergent polymer expansion, exponential decay with rate m > 0' and keyResult cluster_expansion_convergence. The actual theorem (ClusterExpansion.lean:309) proves only `pressure model polymers ≤ ∑ p ∈ polymers, |activity p| * exp(size p)` over a Finset, by the one-line observation exp(a) ≥ 1 — no infinite cluster sums, no KP convergence, no decay rate m. The .proved status flows into three_steps_proved/provedStepCount and the dashboard's 10-step proof-chain display, overstating what is established on the Yang-Mills critical path.

```
{ name := "Cluster Expansion" … status := .proved … output := "Convergent polymer expansion, " ++ "exponential decay with rate m > 0"
```

**Proposed solution:** Downgrade step 2 to .partiallyDone (matching Transfer Matrix and RG) or change the output/keyResult text to describe the actually-proved finite pressure bound; update three_steps_proved accordingly.

#### 91. [LOW] `PhysProof/Targets/GrandUnification.lean:555` — Closed _unconditional companions still headlined '— OPEN.' across GrandUnification and PregeometryTarget

*○ unverified* · category: consistency

grand_unified_proof_su5_unconditional, grand_unified_proof_spin10_unconditional, mass_gap_universality_unconditional, grand_unified_bootstrap_unconditional (GrandUnification.lean:555/600/638/690) and all six PregeometryTarget companions (lines 262/309/346/380/400/423) carry docstring headers '**UNCONDITIONAL … — OPEN.**' while every one has a completed proof (closed s440 per their own NOTEs, several via floor witnesses). Compare YangMillsMassGap.lean:370 which correctly says 'CLOSED (axiomatic)'. The contradictory headline misleads doc scrapers and readers about which capstones remain open. The PregeometryTarget floor-witness companions also lack the ⚠ VACUITY header convention that s579 applied to the analogous HolographicEntropy companions.

```
/-- **UNCONDITIONAL grand_unified_proof_su5 — OPEN.** … -/ (proof body closes via yang_mills_existence_and_mass_gap_unconditional)
```

**Proposed solution:** Sweep all _unconditional docstrings to replace '— OPEN.' with the accurate closure status ('CLOSED (axiomatic)' / 'CLOSED (floor witness)') and add ⚠ VACUITY flags to the floor-witness companions per the s579 convention.

#### 92. [LOW] `PhysProof/Targets/YangMillsMassGap.lean:169` — Stale NARRATIVE and dashboard metadata claim 'three open sorrys' in a file that now has zero

*○ unverified* · category: consistency

The NARRATIVE block says 'Of four declarations in the file, one is fully proved … The three open sorrys — the main 4D theorem, the finite-lattice gap, and the 3D gap — represent genuinely unsolved or un-formalized mathematics', and the @dashboard diffRationale (line 27) says '3 open sorrys (main theorem, lattice mass gap, 3D mass gap)'. The file now contains zero sorrys (six assert_no_sorry guards pass; everything is conditional-form or axiom-discharged), and there are eight-plus declarations. The drift conceals that closure happened via the constructive_yang_mills_existence_axiom rather than remaining as typed sorrys — exactly the claim-vs-actual drift the s611 narrative-audit hunts.

```
The three open sorrys -- the main 4D theorem, the finite-lattice gap, and the 3D gap -- represent genuinely unsolved or un-formalized mathematics
```

**Proposed solution:** Regenerate the NARRATIVE and diffRationale to describe the current axiom-discharged/conditional-form status (0 sorrys, 1 file axiom), and confirm narrative-audit.py covers diffRationale fields.

#### 93. [LOW] `PhysProof/Interactive/Explore.lean:291` — Entry-point explorer ships stale sorry-frontier claims (34 sorries, 'Mathlib-blocked' Fock space) under an integrity:100 header

*○ unverified* · category: consistency

Part 4 states 'The sorry frontier — 34 open sorries as of session 214' and lists 'Fock space instances (6 sorries) — Mathlib-blocked (no InnerProductSpace on SymmetricPower)'. The project count is now 13 open sorrys; the FockSpace blocker was closed in-house in s328-329; and the 'Mathlib-blocked' framing contradicts the s397 charter ('there are no Mathlib blockers on the YM road'). This file is documented as 'The primary entry point for anyone wanting to interact with PhysProof', so the stale frontier misinforms exactly the audience the file targets.

```
The sorry frontier -- 34 open sorries as of session 214.
```

**Proposed solution:** Rewrite Part 4 against the live .sorry-db numbers (or make it generation-time templated), and replace the Mathlib-blocked framing with the in-house build-queue framing.

#### 94. [LOW] `PhysProof/Targets/MassGapFromLattice.lean:999` — transferMatrix_bounded concludes only ∃ C, 0 < C ∧ C ≤ 1 with all binders unused

*○ unverified* · category: honesty

The theorem named for transfer-matrix boundedness has a conclusion that never mentions the transfer matrix: `∃ (C : ℝ), 0 < C ∧ C ≤ 1`, trivially witnessed by 1; the binders _N, _β, _hβ are unused. An in-proof TODO honestly admits the signature should be ‖T‖ ≤ C, but the theorem remains a named, undetected vacuity (the conjunction shape escapes assert_not_vacuous and detect-vacuous classes). Note the genuine content now exists nearby as transferMatrix_contraction (line 1057), making this stub redundant.

```
(_N : ℕ) (_β : ℝ) (_hβ : 0 < _β) :
    ∃ (C : ℝ), 0 < C ∧ C ≤ 1 := by
```

**Proposed solution:** Delete the stub (transferMatrix_contraction supersedes it) or restate as ‖transferMatrix β trace n htrace ψ‖ ≤ C ∧ C ≤ 1 delegating to the contraction theorem.

#### 95. [LOW] `PhysProof/Targets/MassGapFromOS.lean:10` — Dashboard diffRationale claims 'ym_exponential_decay' is a remaining sorry, but it is proved (trivial-vacuum witness)

*○ unverified* · category: consistency

The @dashboard block says '2 sorrys remain (ym_exponential_decay, os_reconstruction_with_mass_gap — both millennium-adjacent)'. ym_exponential_decay (line 400) is now fully proved for the trivial vacuum (S₂ ≡ 0, witnesses Δ = C = 1), and os_reconstruction_with_mass_gap is conditional-form per the project's own report — neither is an open sorry. Stale metadata in the honesty-relevant direction: it advertises open work that was actually closed via a vacuous-for-the-trivial-vacuum route disclosed only deeper in the file.

```
diffRationale: Hard. 2 sorrys remain (ym_exponential_decay, os_reconstruction_with_mass_gap — both millennium-adjacent).
```

**Proposed solution:** Update diffRationale to reflect 0 open sorrys, naming the trivial-vacuum caveat for ym_exponential_decay and the conditional-form status of os_reconstruction_with_mass_gap.

#### 96. [LOW] `PhysProof/Bridge/QuantumInfoBridge.lean:118` — The 'cross-project bridge' to Lean-QuantumInfo imports and references nothing from QuantumInfo

*○ unverified* · category: honesty

The module header and NARRATIVE present the file as the interoperability surface with the Lean-QuantumInfo library ('provides interoperability between PhysProof's physics formalization and the Lean-QuantumInfo library', 'one of the few 0-sorry cross-project bridges'), and a comment asserts 'QuantumInfo imports are available through lakefile dependency' — but the file imports only PhysProof.Analysis.UnboundedOperator.SpectralMeasure and defines its own PVMFiniteOutcome/InformationMassGap structures with no reference to any QuantumInfo type (no POVM, MState, or CPTP map from that library appears). The bridge is aspirational; the docstrings claim an interop that does not exist in code.

```
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
-- Note: QuantumInfo imports are available through lakefile dependency
```

**Proposed solution:** Either actually import QuantumInfo and state at least one theorem relating PVMFiniteOutcome to QuantumInfo's POVM type, or soften the docstrings to 'interface scaffold (no QuantumInfo terms referenced yet)'.


### Lean — Algebra, Geometry & Wheeler

#### 97. [HIGH] `PhysProof/Algebra/LieGroup/CompactSimple.lean:648` — HasDynkinType root-count formula computes 2·dim, contradicting its own comment table and making the 'disambiguation' claim false

*✓ confirmed (high)* · category: correctness

The root-count condition in HasDynkinType is `2 * τ.rank * (τ.dim / τ.rank - 1) + 2 * τ.rank`. Since rank divides dim for every DynkinType (A_n: dim/rank = n+2, etc.), this simplifies to 2·dim, which is the wrong root count for every type: A₂ gets 16 but the A₂ root system has 6 roots (the in-file comment at lines 650-651 itself says |Φ(A_n)| = n(n+1), i.e. 6 for A₂; the correct encoding is dim − rank = rank·(dim/rank − 1), without the extra factor 2 and the +2·rank term). The docstring (lines 632-635) claims the count 'prevents vacuous instantiation' and 'disambiguates within a given rank', and is additionally self-contradictory: it lists A₂ as '12 roots' and G₂ as '12 roots' in the same sentence while claiming the count disambiguates them. No rank-2 irreducible root system has 16 roots, so HasDynkinType G (.A 2 _) is unsatisfiable while e.g. HasDynkinType G (.A 4 _) (demanding 48 roots at rank 4) is witnessed by the F₄ root system — the wrong type.

```
Φ.roots.card = 2 * τ.rank * (τ.dim / τ.rank - 1) + 2 * τ.rank
    -- NOTE: The formula above encodes |Φ| for each type.
    -- For A_n: |Φ| = n(n+1), dim = n(n+2), rank = n
```

**Proposed solution:** Replace the formula with `Φ.roots.card = τ.dim - τ.rank` (total roots = dim − rank, which matches the comment table for all nine types), and fix the docstring's root counts (A₂: 6, B₂: 8, G₂: 12).

**Verifier note:** Verified arithmetically: rank divides dim for all nine DynkinTypes, so the line-648 formula collapses to 2*dim (A2 demands 16 roots vs the correct dim-rank=6, contradicting the in-file comment |Phi(A_n)|=n(n+1)), and the docstring at lines 633-635 self-contradictorily lists both A2 and G2 as '12 roots' while claiming disambiguation; one sub-detail is off in the finder's favor — RootSystem.IsIrreducible (line 552) lacks a nonemptiness condition on the parts (Phi1=empty always witnesses a decomposition), so HasDynkinType is actually unsatisfiable for ALL tau, making the axiomatized classification assert an unsatisfiable Prop.

#### 98. [HIGH] `PhysProof/Algebra/LieGroup/CompactSimple.lean:639` — HasDynkinType never mentions G — the classification axiom and lieDim carry no information about the group

*✓ confirmed (high)* · category: honesty

The binder `G` appears only in HasDynkinType's typeclass arguments; the Prop body quantifies solely over abstract root systems of rank τ.rank, so `HasDynkinType G τ` is the same proposition for every group G. Consequently the axiom `compact_simple_classification (G ...) : ∃ τ, HasDynkinType G τ` asserts nothing about G, and `lieDim G := (Classical.choose (compact_simple_classification G)).dim` (lines 704-706) is a single arbitrary Dynkin dimension identical for SU(2), SU(3) and E₈ alike. lieDim is consumed downstream as the Yang-Mills field index `Fin 4 × Fin (lieDim G)` (Targets/YangMillsMassGap.lean:203), so the gauge-field content type is decoupled from the actual gauge group. The docstring discloses 'weaker than full classification' but affirmatively claims the condition is a G-specific necessary condition that 'prevents vacuous instantiation' — it is not.

```
def HasDynkinType (G : Type*) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] (τ : DynkinType) : Prop :=
  ∃ (Φ : RootSystem (EuclideanSpace ℝ (Fin τ.rank))),
```

**Proposed solution:** Tie the predicate to G (e.g. require the root-system dimension/count to match an invariant computed from G, or at minimum `τ.dim = <some G-derived quantity>`), or rename/re-document it as a G-independent consistency condition and state plainly that lieDim is currently group-independent; flag the gap in the Mathlib-debt registry.

**Verifier note:** Verified: G appears nowhere in the Prop body (lines 643-648), so HasDynkinType G tau is the same proposition for every G, the axiom compact_simple_classification carries no information about G, and lieDim G (line 706, Classical.choose) is one arbitrary value identical for SU(2)/SU(3)/E8, consumed as the YM field index at Targets/YangMillsMassGap.lean:203; the 'weaker than full classification' disclosure does not cover G-independence, and the lieDim docstring's claim of per-group computable values (SU(2)=3, E8=248) is affirmatively false.

#### 99. [HIGH] `PhysProof/Algebra/LieGroup/Representations.lean:1318` — character_orthogonality's 'inequivalence' hypothesis is dimension-inequality, not representation-inequivalence

*✓ confirmed (high)* · category: honesty

The hypothesis is `hineq : ¬ Nonempty (V ≃ₗ[ℂ] W)` — non-existence of ANY linear equivalence, with no G-equivariance. For finite-dimensional ℂ-spaces this is equivalent to finrank V ≠ finrank W (the file itself uses FiniteDimensional.nonempty_linearEquiv_of_finrank_eq at line 1245). So the theorem establishes character orthogonality only for irreps of different dimensions; the standard and physically relevant case of same-dimension inequivalent irreps (e.g. the 3 and 3̄ of SU(3)) is excluded because the hypothesis is unsatisfiable there. The docstring (lines 1304-1305) falsely describes the hypothesis as 'the non-existence of a G-equivariant linear isomorphism', and the module NARRATIVE (lines 115-118) claims the file 'culminates in a proof of character orthogonality for compact groups'. Same hypothesis shape on intertwiner_eq_zero_of_inequiv (line 1271). Not detected by the conditional-form/vacuity scanners.

```
(hineq : ¬ Nonempty (V ≃ₗ[ℂ] W))  ...docstring: The "inequivalence" hypothesis is encoded as the non-existence of a
G-equivariant linear isomorphism between V and W.
```

**Proposed solution:** Strengthen the hypothesis to non-existence of a G-equivariant equivalence, e.g. `¬ ∃ e : V ≃ₗ[ℂ] W, ∀ g v, e (ρ.ρ g v) = σ.ρ g (e v)` (the Schur step at line 1280 then needs the equivariant witness, which LinearEquiv.ofBijective + hf_equiv provides); at minimum correct the docstring and NARRATIVE to say the result currently covers only dim V ≠ dim W.

**Verifier note:** Verified: hineq at line 1318 (and line 1271) is plain non-existence of ANY linear equivalence, which for finite-dimensional complex spaces is exactly finrank inequality (the file itself uses nonempty_linearEquiv_of_finrank_eq at line 1245, and lines 1210-1239 acknowledge this very weakness for highest_weight_classification), so same-dimension inequivalent irreps like 3 vs 3-bar are excluded while the docstring (lines 1304-1305) falsely describes the hypothesis as G-equivariant and the NARRATIVE (lines 115-118) claims a culminating proof of character orthogonality for compact groups; the theorem is honestly proved for its stated hypotheses and has no downstream consumers, but the doc/narrative overclaim is real and honesty-critical by the project's own standards.

#### 100. [MEDIUM] `PhysProof/Algebra/LieGroup/CompactSimple.lean:297` — killingForm_negative_definite proved by an if-then-else indicator — the existential conclusion is trivially satisfiable on any pointed type

*○ unverified* · category: honesty

The conclusion `∃ B, (∀ X, B X X ≤ 0) ∧ (∀ X ≠ 0, B X X < 0)` requires no bilinearity, no symmetry, and no relation to the Killing form, and is witnessed by `fun X _Y => if X = z then 0 else -1` — a proof that works for any type with decidable equality and a distinguished point. The `CompactSimpleLieGroup` instance is unused (binder `_hG`). The docstring discloses the placeholder, but the theorem name claims a deep classification fact, it is counted as a done/genuine proof and was guard-locked in s575, and the contrast with the genuine `killingForm_negative_definite` in MatrixLieGroup.lean (line 1312, real 2n·Re Tr(XY) form) shows what the statement should look like. This is the 'weakened conclusion forfeits the proof's content' pattern the four scanners miss.

```
refine ⟨fun X _Y => if X = z then 0 else -1, ?_, ?_⟩
```

**Proposed solution:** Replace with the project's documented idiom: an opaque Prop + named Mathlib-debt axiom (making the gap visible in #print axioms), or strengthen the existential to require a bilinear form tied to ad/Tr; alternatively delete in favor of the genuine MatrixLieGroup.killingForm_negative_definite.

#### 101. [MEDIUM] `PhysProof/Algebra/LieGroup/Representations.lean:1199` — highest_weight_classification: docstring claims G-action compatibility the type does not state; NARRATIVE and disabled guard still call it sorry'd though it is fully proved

*○ unverified* · category: consistency

Three mutually contradictory surfaces: (1) the public docstring says the conclusion is 'V ≃ W as ℂ-modules (compatible with the G-action)' — but the type is bare `Nonempty (V ≃ₗ[ℂ] W)`, derivable from `hchar 1` alone (both irreducibility hypotheses are unused underscores), and the inline proof comment candidly admits no G-equivariance is delivered; (2) the module NARRATIVE (lines 121-125) says 'the single remaining sorry is highest_weight_classification ... 400-600 lines'; (3) the guard at line 1598 is disabled with the comment 'still sorry'd (very hard, 400-600 lines)'. The theorem body (lines 1240-1245) contains no sorry and .sorry-db records status done / proof_kind genuine. The disabled guard means a future regression on this declaration would go undetected, and the dashboard narrative misstates the file's open work.

```
ℂ-modules (compatible with the G-action).  ...  -- assert_no_sorry highest_weight_classification  -- still sorry'd (very hard, 400-600 lines)
```

**Proposed solution:** Delete '(compatible with the G-action)' from the docstring (or upgrade the conclusion to the equivariant ∃ e, ∀ g v, e (ρ.ρ g v) = σ.ρ g (e v) form), enable the assert_no_sorry guard, and update the NARRATIVE to describe the proved-but-dimension-only status.

#### 102. [MEDIUM] `PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean:2190` — logSobolevConstant_eq_curvature is a definitional rfl presented as the Bakry-Émery theorem

*○ unverified* · category: honesty

`logSobolevConstant_SUN N` is defined (line 2187) as `bakryEmeryCurvature_SUN N`, so the theorem 'The log-Sobolev constant equals the curvature constant (Bakry-Émery)' is `rfl` on a definition — the actual Bakry-Émery criterion (Ricci lower bound ⇒ log-Sobolev inequality for Haar measure) is a deep analytic theorem that appears nowhere: no measure, no Dirichlet form, no inequality is formalized. The defs' docstrings assert 'By the Bakry-Émery criterion, ρ_LSI(Haar) = Ric_min = N/4' as established fact. Unlike the project's other placeholder layers, no opaque Prop + named axiom marks this debt, so #print axioms shows nothing and the honest-count treats the section as fully proved content.

```
theorem logSobolevConstant_eq_curvature (N : ℕ) :
    logSobolevConstant_SUN N = bakryEmeryCurvature_SUN N := rfl
```

**Proposed solution:** Either delete the rfl theorem and re-document logSobolevConstant_SUN as a named constant whose LSI property is unformalized, or apply the project idiom: an opaque `SatisfiesLogSobolev` Prop + named Mathlib-debt axiom so the Bakry-Émery dependence is visible in #print axioms.

#### 103. [MEDIUM] `PhysProof/Algebra/LieGroup/SOConnectivity.lean:3314` — Stale disabled-guard comments claim psu_simple/son_simple/sun_center_finite are sorry'd; the file contains zero sorrys

*○ unverified* · category: consistency

Four assert_no_sorry guards (SU2_is_compact_simple, SU3_is_compact_simple, sun_simple, sun_center_finite) are commented out with justifications like 'transitive sorry via sun_simple / su2_simple chain (psu_simple, son_simple sorry'd)' and 'sun_center_finite ... still sorry'd (van Dantzig topology argument)'. The file has no sorry token at all: psu_simple and son_simple are axiom-discharged (psu_simple_axiom line 2763, son_simple_axiom line 3151) and are themselves asserted no-sorry two lines below (3318-3319), proving the stated reason false. The flagship SU(2)/SU(3) compact-simplicity theorems thus carry no regression guard, and the recorded reason mislabels axiom-discharged status as open-sorry status — exactly the distinction the honest-count framework exists to track.

```
-- assert_no_sorry SU2_is_compact_simple  -- skip: transitive sorry via sun_simple / su2_simple chain (psu_simple, son_simple sorry'd)
```

**Proposed solution:** Enable the four guards (assert_no_sorry passes for named-axiom dependencies, as psu_simple/son_simple demonstrate) and rewrite the comments to name the actual axiom dependencies (psu_simple_axiom, son_simple_axiom).

#### 104. [MEDIUM] `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:112` — NARRATIVE claims 'two open sorrys' in a file that has none — both were converted to Mathlib-debt axioms

*○ unverified* · category: consistency

The dashboard NARRATIVE block says 'Of six declarations involving sorry, four are fully proved; the two open sorrys are continuity of the inverse gauge transformation ... and Singer's theorem itself'. The file contains zero sorry tokens: inverse continuity was discharged via gaugeElement_inv_continuous_axiom in session 239 (line 196, noted at lines 207-210: 'The def body no longer contains a sorry token'), and Singer's theorem rests on a session-239 Mathlib-debt axiom (line 605) with gribov_no_global_gauge guard-asserted no-sorry (line 674). The narrative — the public dashboard surface — mislabels axiom-discharged work as open sorrys, the same axiom-vs-sorry category error the honest-count framework is built to prevent; the s611 narrative-audit tooling evidently misses prose sorry-claims.

```
Of six declarations involving sorry, four are fully proved; the two
open sorrys are continuity of the inverse gauge transformation
```

**Proposed solution:** Rewrite the NARRATIVE sentence to: zero open sorrys; two Mathlib-debt axioms (gaugeElement_inv_continuous_axiom, the Singer/Gribov axiom) carry the remaining analytic gaps. Consider teaching narrative-audit.py to flag 'open sorry' claims in narratives for files whose actual sorry count is 0.

#### 105. [LOW] `PhysProof/Algebra/LieGroup/CompactSimple.lean:191` — NARRATIVE and lieDim comments still describe compact_simple_classification as a sorry/sorryAx; it has been an axiom since session 210

*○ unverified* · category: consistency

The NARRATIVE says 'the single remaining sorry is compact_simple_classification itself', and the lieDim body comments (lines 707, 711) say 'Extract the Dynkin type via Classical.choose from the sorry'd compact_simple_classification' and 'This depends on sorryAx via compact_simple_classification'. The declaration is `axiom compact_simple_classification` (line 685) whose own docstring documents the session-210 promotion from sorry to named axiom precisely so the trace shows the axiom 'rather than sorryAx'. Three in-file surfaces now contradict the declaration they describe, misclassifying the file's honest-count bucket (axiom-discharged, not open-sorry).

```
Of the 25 declarations involving sorry, 24 are now fully proved; the single remaining
sorry is compact_simple_classification itself
```

**Proposed solution:** Update the NARRATIVE and the two lieDim comments to say the classification is a named Mathlib-debt axiom (zero open sorrys in the file).

#### 106. [LOW] `PhysProof/Geometry/FiberBundle/Curvature.lean:754` — Placeholder-trivial Yang-Mills theorems (selfDual/antiSelfDual/nonneg/Bogomolny) hold for any connection; the distinction lives only in comments

*○ unverified* · category: honesty

Because yangMillsActionBundle := 0, secondChernNumber := 0 and covariantExteriorDerivative ≡ 0 in the placeholder framework, yangMillsAction_nonneg closes with `le_refl 0`, yangMills_topological_bound reduces to 0 ≤ 0 via simp, and selfDual_is_yangMills / antiSelfDual_is_yangMills have byte-identical bodies (`exact bianchi_identity_bundle PB ω`) with their self-duality hypotheses unused (`_hsd`/`_hasd`) — they are the same trivial theorem twice under physics-meaningful names. The module docstring and per-theorem comments disclose this honestly, but nothing machine-readable (tag, opaque Prop, axiom) distinguishes these from genuine theorems, so honest-count surfaces and assert guards present them as four proved Yang-Mills results.

```
unfold yangMillsActionBundle; exact le_refl 0
```

**Proposed solution:** Add a machine-readable marker (e.g. a `placeholder-trivial` tag in .sorry-db / a dedicated linter ignore-list) or restate the four theorems over a non-placeholder hypothesis bundle so their truth genuinely uses self-duality, positivity and Chern-Weil inputs.

#### 107. [LOW] `PhysProof/Geometry/Riemannian/HodgeStar.lean:384` — codifferential omits the grade-dependent sign its docstring leads with; adjointness claims fail for the operator as defined

*○ unverified* · category: correctness

The docstring opens with 'The codifferential d = (-1)^{nk+n+1} * d *, the formal adjoint of the exterior derivative' and lists δ² = 0 and L²-adjointness as key properties, but the definition is the unsigned composition `(hodgeStar ...).comp (d.comp (hodgeStar ...))`. The body comment admits it is 'correct up to a grade-dependent sign that would require projection onto each graded component'. A downstream consumer trusting the docstring formula gets a sign error on odd-degree forms (and the stated properties do not hold for the defined operator). The disclosure exists but is buried below an affirmatively wrong leading claim.

```
(hodgeStar n V hdim vol).comp (d.comp (hodgeStar n V hdim vol))
```

**Proposed solution:** Lead the docstring with 'codifferential up to grade-dependent sign: this def is ⋆∘d∘⋆' and move the (-1)^{nk+n+1} formula to a TODO; or implement the sign via projection onto graded components.

#### 108. [LOW] `PhysProof/Algebra/LieGroup/Representations.lean:1571` — gluonRep_dim is a pure DynkinType arithmetic rfl; gluonRep does not occur in the statement

*○ unverified* · category: honesty

The theorem named gluonRep_dim with docstring 'The gluon representation is 8-dimensional' states `DynkinType.dim (.A 2 (by omega)) = 8 := rfl` — an arithmetic identity 2*(2+2)=8 about the classification table, mentioning neither gluonRep nor LieAlgebraOf (SpecialUnitaryGroup 3). The docstring does disclose that a finrank-based statement 'should replace this', but the name/statement gap is exactly the rfl-on-physics-name pattern, it is guard-locked (assert_no_sorry gluonRep_dim) and was 'locked' in s575 as an SU(N)-reps result.

```
theorem gluonRep_dim :
    DynkinType.dim (.A 2 (by omega)) = 8 := by
  rfl
```

**Proposed solution:** Rename to dynkinType_A2_dim (keeping a cross-reference comment from gluonRep), or strengthen to `Module.finrank ℝ (LieAlgebraOf (SpecialUnitaryGroup 3)) = 8` once LieAlgebraOf carries a module structure.

#### 109. [LOW] `PhysProof/Wheeler/Catalogue.lean:125` — reuseCited bucket cites defs (parallelRun) though FormalStatus.reuseCited is documented as citing existing theorems

*○ unverified* · category: consistency

FormalStatus.reuseCited is defined (Basic.lean lines 66-68) as 'an existing sorry-free PhysProof theorem already captures the kernel'. But metaphor 3 (index 2) and metaphor 22 (index 21) are classified reuseCited with anchors '→ parallelRun' and '→ parallelRun (synchronous)' — parallelRun is a def in Architecture.lean, not a theorem. Under the file's own bucket semantics these should be structuralOnly (definition with no attached claim) or should cite the theorem parallelRun_iterate instead. Since the 17/9/11/11 tally is kernel-checked (count_* theorems), the misclassification is locked in by `decide` and silently certified.

```
| 2  => .reuseCited      -- 3  completely parallel        → parallelRun
```

**Proposed solution:** Point the metaphor 3/22 anchors at the theorem parallelRun_iterate (keeping reuseCited), or reclassify them structuralOnly and update the count_* theorems accordingly.


### Python scripts (a–d: incl. the four honesty detectors)

#### 110. [HIGH] `scripts/detect-conditional-form.py:108` — Conditional-form detector skips all `lemma` and `private theorem` declarations (722+ lemmas invisible)

*✓ confirmed (high)* · category: honesty

The theorem-extraction regex only matches `theorem` or `protected theorem`. The repo contains 722 `lemma` declarations and 868 private/protected declarations, none of which are ever scanned. A conditional-form `lemma foo (hgap : G) : ∃ x, G := ⟨x, hgap⟩` passes the detector silently, its report entry never reaches .conditional-form-report.json, and classify-proof-kind.py then counts it as 'genuine' — directly inflating the honest count. Verified by regex test: `lemma cond_form (hgap : G) : ∃ x, G := ...` and `private theorem x (h:P) : ∃ y, P := ...` both fail to match.

```
m = re.match(r'^\s*(theorem|protected\s+theorem)\s+([\w.]+)', line)
```

**Proposed solution:** Change the pattern to r'^\s*(?:private\s+|protected\s+)?(?:theorem|lemma)\s+([\w.]+)' (mirroring detect-witness-depth.py's DECL_RE, which already handles all modifiers), and update extract_hypothesis_names' companion regex at line 242 to match.

**Verifier note:** Regex at line 108 is exactly as quoted and only matches theorem/protected-theorem; repo has 722 lemmas + 376 private theorems (0 protected theorems) all invisible, sibling detectors do scan lemma (proving drift not policy), and classify-proof-kind.py defaults unflagged decls to 'genuine' — though no live conditional-form lemma was demonstrated, so it is a blind spot rather than a proven active miscount.

#### 111. [HIGH] `scripts/detect-vacuous.py:91` — Vacuity scanner's DECL_RE misses private/protected and inline-attribute declarations

*✓ confirmed (high)* · category: honesty

DECL_RE only allows an optional `noncomputable` before the keyword, so `private theorem`, `protected theorem`, and `@[simp] theorem ...` on one line are never scanned for vacuous conclusions. Verified: the in-tree line `private theorem _anv_vacuous_true (n : Nat) : True := trivial` (PhysProof/Util/AssertNotVacuous.lean:163, an intentional fixture) does not match DECL_RE — demonstrating that a real fraudulent `private theorem ... : True := trivial` anywhere in the 868 private/protected declarations would pass the vacuity census undetected. detect-axiom-discharge.py:119 and detect-exfalso-vacuous.py:79 share a weaker variant of the same gap (`(?:protected\s+)?` only — private missed), while detect-witness-depth.py:126 has the correct pattern: four drifted copies of the same regex.

```
DECL_RE = re.compile(
    r"^(\s*)(noncomputable\s+)?"
    r"(theorem|lemma|def|abbrev|instance|structure|class)\s+"
```

**Proposed solution:** Adopt detect-witness-depth.py's modifier prefix r"^\s*(?:protected\s+|noncomputable\s+|private\s+)*" in all four detectors, ideally centralizing the declaration-header regex in one shared module (the _heartbeat_re.py precedent).

**Verifier note:** DECL_RE verified verbatim (only optional noncomputable allowed), the cited fixture private theorem _anv_vacuous_true exists at AssertNotVacuous.lean:163 and fails the regex, 376 private theorems + 136 inline-attribute decls escape the census, and the four-copy drift claim checks out exactly (axiom-discharge/exfalso miss private; witness-depth:126 has the full pattern); the Lean assert_not_vacuous command is opt-in per declaration and does not cover the gap.

#### 112. [HIGH] `scripts/axiom-dependency-matrix.py:215` — Axiom census regex `^axiom` misses all 43 `private axiom` declarations

*✓ confirmed (high)* · category: honesty

find_axiom_declarations (line 215) and the usage-region scanner (line 605) match only `^axiom\s+`, and axiom-stratification.py:153 repeats the same regex. The repo contains 43 `private axiom` declarations across 13 files (e.g. psu_simple_axiom, spectralPVM_exists_axiom, gribov_no_global_gauge_axiom) — all invisible to the axiom dependency matrix and stratification levels that feed the dashboard/briefing axiom-debt accounting. The comment above the regex even claims 'possibly with attributes before', which the regex does not support. The s611 narrative-audit memory note flags 'private axiom' as a known counter gotcha, but it was only fixed in narrative-audit.py and detect-axiom-discharge.py (line 98 has the correct `(?:private\s+)?axiom`).

```
axiom_re = re.compile(r'^axiom\s+(\S+)', re.MULTILINE)
```

**Proposed solution:** Change all three occurrences (axiom-dependency-matrix.py:215, :605; axiom-stratification.py:153) to r'^(?:private\s+)?axiom\s+(\S+)' and re-generate the matrix/stratification to surface the ~43 currently uncounted axioms.

**Verifier note:** ^axiom regex confirmed at matrix lines 215 and ~605 and stratification line 153, the line-214 comment promises attribute support the regex lacks, all 43 private axioms across 13 files verified including the three cited names (gribov_no_global_gauge_axiom, spectralPVM_exists_axiom, psu_simple_axiom), and detect-axiom-discharge.py:98 has the correct (?:private\s+)?axiom pattern showing the fix was only partially propagated.

#### 113. [MEDIUM] `scripts/classify-proof-kind.py:74` — ensure_fresh_reports silently ignores detector crashes, classifying against stale or missing reports

*○ unverified* · category: robustness

The headline honest-count classifier refreshes the three detector reports via subprocess.run with capture_output=True but no check=True and no returncode inspection; stderr is discarded. If a detector script crashes (syntax error, exception), the refresh fails silently and classification proceeds against the stale report — or, when the report file is absent, load_json's empty default makes every done theorem classify as 'genuine'. A broken detector therefore silently inflates the honest count instead of failing loud.

```
subprocess.run(
                ["python3", f"scripts/{script}", "--summary"],
                cwd=PROJECT_DIR, capture_output=True,
            )
```

**Proposed solution:** Inspect r.returncode; on failure print the detector's stderr and either abort with nonzero exit or stamp the summary JSON with a 'detector_failed' flag so the briefing surfaces it.

#### 114. [MEDIUM] `scripts/auto-emit-thinking.py:431` — Dedup key uses salted Python hash(), so counterexample events re-emit on every run

*○ unverified* · category: correctness

The dedup key for counterexample feed events embeds `hash(snippet)`, but str hashing is randomized per process (PYTHONHASHSEED salting since Python 3.3). The key differs on every invocation, so the persisted 'emitted' state never matches and the same `@audit false-statement` marker re-emits a duplicate live-feed event on each run while it stays inside the 4-hour git-log window — defeating the .auto-emit-state.json dedup mechanism for this event class and adding noise the s614 emission overhaul tried to remove.

```
key = f"counterexample:{target}:{hash(snippet) & 0xffff}"
```

**Proposed solution:** Use a stable digest: hashlib.sha1(snippet.encode()).hexdigest()[:8] (hashlib is already the project pattern, see axle.py _cache_path).

#### 115. [MEDIUM] `scripts/_cognitive_silence.py:104` — Silence calculation aliases at 24h — nudge hooks under-report silence in >24h sessions

*○ unverified* · category: correctness

Timestamps are parsed as HH:MM:SS only (_to_min, lines 50-51) and the wrap correction `if silence < 0: silence += 24*60` only handles a single midnight crossing. In sessions longer than 24h — the current session is ~36h, and 24h budget-paced loops are the documented operating mode — a 25h cognitive silence reads as 1h, so the cognitive-nudge hooks this helper exists to drive never fire. The exact failure mode the script was built to fix (feed dark for 15.9h while the machine works) reappears for long sessions.

```
silence = last_ts - last_cog_ts
    if silence < 0:          # crossed midnight
        silence += 24 * 60
```

**Proposed solution:** Use the date-aware `ts:EPOCH` field that emit.sh appends to log lines (the budget-guard.py precedent, _TS_EPOCH_RE), falling back to tracking day-rollover cumulatively while scanning the session's lines in order (each backward jump in HH:MM:SS adds 24h).

#### 116. [MEDIUM] `scripts/axiom-contagion.py:352` — Non-atomic writes of .contagion-db / .priority-ranking.json / .contagion-heatmap.json

*○ unverified* · category: robustness

axiom-contagion.py writes .contagion-db with a plain open(path,'w') + json.dump, and contagion-priority.py does the same for .priority-ranking.json (line 246) and .contagion-heatmap.json (line 251). These state files are consumed by the briefing composer and the autonomous loop's target ranking while live daemons run concurrently; an interrupt mid-write leaves truncated JSON. Sibling scripts (attempt-log.py:30-33, calibrate-difficulty.py, detect-vacuous.py save_sorry_db) already use the NamedTemporaryFile + os.replace atomic pattern — these three writers drifted from the convention.

```
with open(CONTAGION_DB, 'w') as f:
        json.dump(result, f, indent=2)
```

**Proposed solution:** Switch all three writes to the existing temp-file + os.replace pattern used by save_sorry_db in detect-vacuous.py.

#### 117. [MEDIUM] `scripts/briefing-self-audit.py:102` — Ad-hoc heartbeat header regex bypasses the canonical _heartbeat_re.py

*○ unverified* · category: consistency

The heartbeat staleness watchdog parses headers with its own `### Heartbeat (\d+)` regex (lines 102 and 114) instead of importing scripts/_heartbeat_re.py, the module created in s611 specifically so the five drifted copies 'cannot drift again'. The ad-hoc regex misses the documented sub-agent form `### Heartbeat (sub-agent foo) 19` and the double-space tolerance that HB_HEADER_RE explicitly supports ('every entry MUST count'), so if the newest entry is sub-agent-namespaced the watchdog silently evaluates an older entry's session reference. Currently latent (no sub-agent headers in Claude.Nature.md today) but it is exactly the straggler class the centralization was meant to eliminate.

```
m = re.search(r"### Heartbeat (\d+).*?(?=### Heartbeat |\Z)", text, flags=re.DOTALL)
```

**Proposed solution:** Import HB_HEADER_RE from scripts/_heartbeat_re.py (sys.path.insert of the scripts dir, as other consumers do) and derive both the latest-entry match and the title-line fallback from it.

#### 118. [MEDIUM] `scripts/audit-scripts.py:78` — grep failure/timeout silently classifies live scripts as ORPHAN removal candidates

*○ unverified* · category: robustness

grep_repo wraps the full-repo grep in `except Exception: return []`. classify() runs one (sometimes two) full-repo greps per script with a 60s timeout, ~170+ times per run; a single TimeoutExpired or grep failure returns zero hits and the script under test is then classified ORPHAN — which render_markdown explicitly labels 'removal candidate'. A transient slowdown can thus mark live, wired scripts for deletion with no error surfaced anywhere.

```
    except Exception:
        return []
```

**Proposed solution:** Catch the failure explicitly and return a sentinel (e.g. None) that classify() maps to an 'UNKNOWN — grep failed' category, or let the exception propagate so the inventory run fails loud.

#### 119. [MEDIUM] `scripts/budget-guard.py:250` — --check-pause is silently fail-open when no limits data exists (documented warning never emitted)

*○ unverified* · category: robustness

classify_state for missing limits returns state 'unknown' with recommendation 'treat as ok but emit warning', but the --check-pause branch only prints a WARN when data is stale (age known and > 600s); when no limits line exists at all (daemon never started, fresh log, or unreadable log via the broad `except Exception: return None` in find_latest_limits) it exits 0 with no output. The gate that paces 24h budget loops therefore silently allows full-speed work exactly when it is blind, and the docstring's promised warning is unimplemented on the gating code path.

```
if "--check-pause" in argv:
        # exit 0 if work allowed; 1 if pause needed. Staleness is a warning,
        # not a pause trigger (stale ≠ exhausted) — surface it on stderr.
        if stale:
```

**Proposed solution:** In the --check-pause branch, also print a stderr WARN when report['state'] == 'unknown' (limits is None), so the loop log records that the gate is running blind; optionally make repeated unknowns escalate.

#### 120. [MEDIUM] `scripts/attempt-log.py:24` — attempt-log uses cwd-relative .sorry-db paths and unlocked read-modify-write

*○ unverified* · category: robustness

load_db/save_db open '.sorry-db' relative to the current working directory, unlike sibling tooling that resolves PROJECT_DIR from __file__ — invoked from any other directory the script crashes, or worse, save_db writes a stray .sorry-db into an unrelated directory after a tmp file is created in '.'. Additionally the read-modify-write has no flock while .sorry-db is concurrently written by scanners/daemons and parallel sessions (the project documents concurrent-committer races, and daemon-supervisor.py demonstrates the in-repo flock pattern); a concurrent writer's update between load_db and os.replace is silently lost.

```
def load_db():
    with open('.sorry-db') as f:
        return json.load(f)
```

**Proposed solution:** Resolve paths via PROJECT_DIR = Path(__file__).resolve().parents[1], and wrap the load→mutate→replace in an flock on a .sorry-db.lock file (reuse daemon-supervisor.py's locked_registry_update shape).

#### 121. [LOW] `scripts/compose-briefing.py:53` — PROJECT_DIR falls back to os.getcwd() instead of script-relative path

*○ unverified* · category: robustness

The composer derives PROJECT_DIR from the PROJECT_DIR env var with a cwd fallback, while nearly every other script in the repo uses Path(__file__).resolve().parents[1]. Run from any directory other than the repo root without the env var, every source-of-truth read (.sorry-db, .session-number, scripts/ helpers) silently misses and the briefing renders sentinel fallbacks — the exact env-trust class the s576 self-sufficiency directive ('never trust env … for correctness') was written against; the documented `env -i` litmus only passes because it is run from the repo root.

```
PROJECT_DIR = Path(os.environ.get("PROJECT_DIR", os.getcwd()))
```

**Proposed solution:** Default to Path(__file__).resolve().parents[1] instead of os.getcwd() (keep the env override for worktree use).

#### 122. [LOW] `scripts/detect-conditional-form.py:580` — --summary flag is parsed but never used; `make honesty` relies on accidental output layout

*○ unverified* · category: dead-code

argparse defines --summary but main() never reads args.summary, so the full report (and the production report-file write) runs regardless. The Makefile's honesty target pipes `--summary 2>&1 | tail -4`, which only yields the summary because the SUMMARY block happens to be the last 4 stderr lines — any added trailing output silently breaks the honesty rollup.

```
parser.add_argument("--summary", action="store_true",
                        help="Summary counts only")
```

**Proposed solution:** Implement the flag (print only the SUMMARY block and skip the per-finding listing), matching the --summary behavior of detect-axiom-discharge.py and detect-exfalso-vacuous.py.

#### 123. [LOW] `scripts/detect-axiom-discharge.py:276` — Honesty detectors always exit 0 even when findings include done-counted theorems

*○ unverified* · category: robustness

detect-axiom-discharge.py and detect-exfalso-vacuous.py end with a bare `main()` that returns None, and detect-conditional-form.py likewise never sets a nonzero exit — even when it prints 'WARNING: N theorems counted as done are conditional-form'. None of the three can ever act as a CI/gate signal, unlike detect-vacuous.py which returns 1 on serious findings. If these are reporters by design that is defensible, but the conditional-form done-count warning is precisely the fraud signal a gate should be able to consume.

```
if __name__ == "__main__":
    main()
```

**Proposed solution:** Return a nonzero exit code (behind a --gate flag if backward compatibility matters) when done-counted findings exist, and wrap entrypoints in sys.exit(main()).

#### 124. [LOW] `scripts/briefing-self-audit.py:165` — Self-audit checks disable themselves silently via except-Exception-pass

*○ unverified* · category: robustness

Six of the plausibility checks (effort policy-violation, LLM-narrative degradation, priority-ranking emptiness, section drift, etc.) are wrapped in `except Exception: pass`. A malformed .effort-summary.json or a crash inside a check silently removes that blind-spot probe from the output, so the briefing reports fewer concerns exactly when an upstream file is broken — the blind-spot detector acquires silent blind spots of its own.

```
        except Exception:
            pass
```

**Proposed solution:** In each handler, append a concern line such as '- **CHECK ERRORED:** <name> — <exc>' instead of passing, so a broken probe is itself surfaced as a blind spot.


### Python scripts (e–o)

#### 125. [MEDIUM] `scripts/generate-guards.py:31` — Advertised 'HARD ERROR if .contagion-db is older than .sorry-db' only runs in --audit mode; default insert, --prune and --check proceed on stale data

*○ unverified* · category: honesty

The module docstring promises a hard error on contagion staleness ('run make contagion first'), but the only staleness check lives inside audit() (lines 960-969). The default guard-insertion mode, --prune, and --check all call load_contagion_skip_set(), which only warns when the file is missing/unreadable — never when stale. With a stale .contagion-db, decls that became poisoned since the last contagion run get guards inserted (build failure, the exact guard-ripple the script exists to prevent), and decls that became clean stay skipped, silently leaving done theorems unguarded against sorry regression.

```
HARD ERROR if .contagion-db is older than .sorry-db — run `make contagion` first.  ... (staleness comparison appears only in audit(): `if contagion_time and sorry_time and contagion_time < sorry_time: ... sys.exit(1)`)
```

**Proposed solution:** Hoist the contagion-vs-sorry-db 'generated' timestamp comparison out of audit() into load_contagion_skip_set() (or main() before mode dispatch) and sys.exit(1) on staleness in all modes, matching the docstring.

#### 126. [MEDIUM] `scripts/generate-guards.py:721` — --prune deletes any assert_no_sorry guard whose decl is not a status:done sorry-db entry, including hand-written guards and renamed entries

*○ unverified* · category: correctness

prune_guards removes a guard entirely whenever the guarded name is absent from sorry-db's done set. A guard added by hand for a theorem that was proved directly (never tracked as a sorry), or a guard whose sorry-db entry was renamed/refiled by a rescan, is silently classified as 'reverted' and stripped — removing regression protection from a genuine proof. audit() treats the same situation as only a WARNING ('Guard for unknown decl'), so the two modes disagree on whether the guard is legitimate.

```
if last_comp not in done_names and guard_name not in done_names:
    # Declaration reverted — remove the guard entirely
    removed_in_file.append(guard_name)
```

**Proposed solution:** Only remove guards whose decl appears in sorry-db with a non-done status (a true revert); leave unknown-decl guards in place and report them as warnings, mirroring audit()'s classification.

#### 127. [MEDIUM] `scripts/meta-orchestrator.py:986` — Hardcoded 'Open sorrys: 35' printed in every assignment plan

*○ unverified* · category: honesty

print_plan emits a constant '35' as the open-sorry count in the META-ORCHESTRATOR plan header regardless of the actual database state (currently 13 open per CLAUDE.md). In a project whose core discipline is honest counts, the orchestrator's own dispatch report states a false count to the human and to any agent reading the plan output. The real values (len(targetable), len(skipped)) are computed and available right there.

```
print(f"  Open sorrys:        35")
```

**Proposed solution:** Pass the open-sorry count (len of open_sorrys computed in filter_targetable, or len(targetable)+len(skipped)) into print_plan and print that instead of the literal 35.

#### 128. [MEDIUM] `scripts/narrative-audit.py:267` — Deploy gate fails open: missing .sorry-db returns exit 0 even under --gate/--strict

*○ unverified* · category: robustness

main() returns 0 when .sorry-db is absent, before the --gate/--strict branches run. The narrative OVERCLAIM check is wired as a pre-deploy gate (commit 7bb100138 'block deploy on a narrative OVERCLAIM'); if the data source is missing (fresh clone, wiped state, wrong cwd), the gate prints a one-line stderr note and passes, letting a deploy proceed with zero narrative verification. A gate that exits 0 when it cannot run is not a gate.

```
if not SORRY_DB.exists():
    print("narrative-audit: .sorry-db not found", file=sys.stderr)
    return 0
```

**Proposed solution:** Return a non-zero exit (e.g. 2) when SORRY_DB is missing and args.gate or args.strict is set; keep exit 0 only for the advisory report modes.

#### 129. [MEDIUM] `scripts/narrative-audit.py:80` — strip_comments mishandles nested Lean block comments and strings containing '/-', skewing the actual sorry/axiom counts the OVERCLAIM gate compares against

*○ unverified* · category: correctness

Lean block comments nest, but re.sub(r"/-.*?-/") strips only to the first '-/', so the tail of an outer comment containing an inner '/- ... -/' is counted as code — any 'sorry'/'axiom' word there inflates actual_counts and can spuriously trip the deploy gate as a false OVERCLAIM. In the other direction, because the block-comment strip runs BEFORE the string-literal strip, a string literal containing '/-' opens a phantom comment that deletes real code up to the next '-/', undercounting real sorrys/axioms and letting a genuinely overclaiming narrative pass the gate. The module docstring explicitly claims comment-stripping correctness as a baked-in lesson.

```
txt = re.sub(r"/-.*?-/", "\n", txt, flags=re.DOTALL)
    txt = re.sub(r"--[^\n]*", "", txt)
    txt = re.sub(r'"[^"\n]*"', "", txt)
```

**Proposed solution:** Replace the regexes with a small single-pass scanner that tracks block-comment nesting depth and in-string state (the project already strips comments+strings correctly elsewhere per memory project_narrative_audit; share that implementation).

#### 130. [MEDIUM] `scripts/journal-quality.py:189` — Strategy-depth dimension double-counts bullets under 'Proof patterns discovered' (matched by two overlapping section names)

*○ unverified* · category: correctness

strategy_sections contains both 'Proof patterns discovered' and 'Proof patterns'; the matcher uses substring containment over headers, so a single '## Proof patterns discovered' section matches both entries and every qualifying bullet in it is counted twice. With the max at 5 bullets, 3 bullets in that one section already max the 15-point dimension. This inflates the score the project uses as its honest >=95 journal floor (s610 standard), making the floor pass on journals that genuinely fall short.

```
strategy_sections = ['What worked', 'Proof patterns discovered',
                         'Proof patterns', 'What we proved']
    ...
    for sec_name in strategy_sections:
        for name, text in sections.items():
            if any(s.lower() in name.lower() for s in [sec_name]):
```

**Proposed solution:** Iterate sections once and count each section toward at most one strategy bucket (e.g. match each header against the list and break, or drop the redundant 'Proof patterns discovered' entry since 'Proof patterns' already matches it).

#### 131. [MEDIUM] `scripts/meta-orchestrator.py:971` — '.proof-claims.json lock file' has no locking and non-atomic writes; concurrent per-agent updates lose results

*○ unverified* · category: robustness

The docstring calls .proof-claims.json a 'lock file', but write_claims and update_claims_agent do a plain load -> mutate -> open('w') -> json.dump with no flock and no temp+rename. update_claims_agent is invoked once per agent as agents complete; if two `update` invocations interleave (the parallel-agent architecture makes this routine), one agent's results, branch, and completed_at are silently overwritten. A crash mid-dump also leaves the claims file truncated, breaking the subsequent integrate/journal phases.

```
with open('.proof-claims.json', 'w') as f:
        json.dump(claims, f, indent=2)
```

**Proposed solution:** Write via NamedTemporaryFile + os.replace (the project's own save_db pattern in extract-session-errors.py), and take an fcntl.flock around the read-modify-write in update_claims_agent.

#### 132. [MEDIUM] `scripts/extract-session-errors.py:369` — --apply does an unlocked read-modify-write of .sorry-db while daemons/sessions write it concurrently

*○ unverified* · category: robustness

The script loads .sorry-db at startup, mutates entries in memory, and saves the whole DB at the end (save_db is atomic via os.replace, which is good). But there is no lock around the read-modify-write window: attempt-log.py, make scan, and the live loop all write .sorry-db concurrently (its constant churn is visible in git status). Any update written between load_db() and save_db() — e.g. an attempt-history entry the effort gate depends on — is silently clobbered by the stale in-memory copy.

```
db = load_db()

    build_errors = parse_build_errors(args.build_log)
    journal_blockers = mine_journals_for_blockers() if args.from_journals else {}

    changes = apply_updates(db, build_errors, journal_blockers, dry_run=not args.apply)
```

**Proposed solution:** Take an fcntl.flock on a .sorry-db.lock for the whole load-modify-save span (or re-load immediately before save and merge only the specific metadata keys this script owns).

#### 133. [LOW] `scripts/freshness-watchdog.py:238` — Activity-log archival can permanently lose data: same-day .bak overwrite and read-truncate race with live appenders

*✓ confirmed (high)* · category: robustness *(severity revised high→low by verifier)*

The 'archive' repair reads activity.log, writes the older lines to activity-YYYYMMDD.log.bak via write_text (which OVERWRITES any existing same-day archive), then rewrites the live log with only the last 2000 lines. If the repair fires twice in one day (plausible during a heavy 24h loop where the log regrows past the 10k/15k thresholds), the second run's write_text destroys the first archive's lines forever — they were already removed from the live log. Additionally, daemons (emit.sh --stats limits line every ~60s) append to activity.log concurrently; any line appended between read_text() and write_text() is silently dropped. activity.log is documented as the single source of truth for budget-guard pacing.

```
archive_path = PROJECT_ROOT / 'JOURNAL' / f'activity-{datetime.now().strftime("%Y%m%d")}.log.bak' ... archive_path.write_text('\n'.join(archive_lines) + '\n'); log_path.write_text('\n'.join(keep_lines) + '\n')
```

**Proposed solution:** Open the .bak in append mode (or add an HHMMSS component to the archive filename), and rewrite the live log atomically: write keep_lines to a temp file, re-read and append any lines added since the initial read (or take an flock on the log), then os.replace.

**Verifier note:** Code defects are real (date-only .bak name overwritten via write_text, no .activity-log.lock unlike the project's own rotate-activity-log.sh which flocks against exactly this race), but severity is inflated: start-session.sh runs rotate-activity-log.sh (line 154) BEFORE the watchdog --repair (line 176), capping the log at the watchdog's own 10k trigger threshold, so the archive path is nearly dead (one .bak ever, 2026-05-04); twice-in-one-day firing requires two manual `make freshness REPAIR=1` runs each after >8k regrowth with step-0 rotation skipped; activity.log is git-tracked/frequently committed so 'permanently lost forever' is overstated; and budget-guard pacing reads the newest limits line, which the keep-last-2000 truncation preserves.

#### 134. [LOW] `scripts/governance-state.py:73` — _live_budget claims 'never reports a stale reset countdown' but has no staleness check; a dead daemon's hours-old limits line is labeled 'live-activity-log'

*○ unverified* · category: correctness

The docstring asserts the live read guarantees freshness, and build_state tags the result source 'live-activity-log'. But the function simply takes the most recent `limits` line in activity.log with no age check — memory notes the daemons die between sessions, and budget-guard.py was explicitly hardened with a >600s staleness check in s614 while this consumer was not. The briefing composer then receives a stale countdown presented as live telemetry.

```
Returns the FRESH 5h window so
    governance never reports a stale reset countdown.
    """ ... return {"used_pct": pct, "secs_remaining": secs}
```

**Proposed solution:** Mirror budget-guard's staleness rule: compare the limits line's [HH:MM:SS] stamp (or activity.log mtime) to now, and when older than ~600s either fall back to the temporal cache or set source='stale-activity-log' so consumers can tell.

#### 135. [LOW] `scripts/meta-orchestrator.py:1045` — Journal generator counts counterexample landings as 'skipped'

*○ unverified* · category: honesty

generate_journal computes skipped = n_targets - proved, so a target whose result_status is 'counterexample' is reported in the journal table and totals as skipped. The agent prompt explicitly teaches that counterexamples are 'a proof of progress, not a failure' and the integration prompt merges them as real landings; the journal then misreports them, understating session output in the permanent record.

```
proved = sum(1 for t in info['targets']
                     if t.get('result_status') == 'proved')
        skipped = n_targets - proved
```

**Proposed solution:** Count result_status == 'counterexample' separately, add a column/total for it, and compute skipped as n_targets - proved - counterexamples.

#### 136. [LOW] `scripts/emission-compliance.py:385` — Corrupt compliance DB is silently reset (history wiped on next save) and saved non-atomically

*○ unverified* · category: robustness

load_compliance_db swallows any parse error and returns an empty {'sessions': []}; the very next record_session call then write_text's the empty structure over .emission-compliance.json, permanently discarding up to 50 sessions of compliance history without any warning. The save itself is also a direct write_text (no temp+rename), so an interrupt mid-write is one way the file gets corrupted in the first place.

```
try:
            return json.loads(COMPLIANCE_DB.read_text())
        except Exception:
            pass
    return {'sessions': [], 'updated': None}
```

**Proposed solution:** On parse failure, print a loud warning and back the corrupt file up (e.g. rename to .emission-compliance.json.corrupt) before reinitializing; write via temp file + os.replace.

#### 137. [LOW] `scripts/freshness-watchdog.py:202` — run_repair reports success without checking the repair subprocess's exit code

*○ unverified* · category: robustness

Every repair branch runs the fixer with capture_output=True and returns True unconditionally unless an exception (timeout/missing binary) is raised. A repair script that runs and fails (non-zero returncode, error on stderr) is reported as a completed repair; the operator only learns otherwise from the re-check output, and the failure detail is discarded.

```
subprocess.run(
                ['python3', 'scripts/strategy-index.py', '--rebuild'],
                capture_output=True, timeout=60, cwd=str(PROJECT_ROOT)
            )
            return True
```

**Proposed solution:** Capture the CompletedProcess, return result.returncode == 0, and print the tail of stderr on failure in each repair branch.

#### 138. [LOW] `scripts/heartbeat-lint.py:220` — Module docstring declares BODYLESS a content-advisory ('a meter, never a gate') but --strict fails on it

*○ unverified* · category: consistency

The header docstring groups BODYLESS GUARD under 'Content (advisory — a meter, never a gate)' and reserves --strict failures for the Structure checks. structural_problem(), however, returns True on any bodyless recent entry, so --strict exits 1 on a content condition the documentation promises will never gate. Whichever behavior is intended, the contract and the code disagree, and a caller wiring --strict into a pipeline based on the docstring gets unexpected failures.

```
return bool(new_dupes
                or a["canonical_count"] != a["bash_count"]
                or a["bodyless"])
```

**Proposed solution:** Either drop a['bodyless'] from structural_problem or update the module docstring to move BODYLESS into the strict-gated set; pick one contract.

#### 139. [LOW] `scripts/emission-compliance.py:173` — parse_session_events docstring contradicts behavior: session_idx=None returns ALL sessions, not the last one

*○ unverified* · category: consistency

The docstring says 'If session_idx is None, return only the last (current) session', but the code's first branch returns the full session list for both None and -1. main() compensates by indexing sessions[-1], so current behavior works, but any future caller following the documented contract (e.g. computing compliance over what it believes is one session) would silently aggregate the entire activity.log history into one report.

```
If session_idx is None, return only the last (current) session.
    ...
    if session_idx is None or session_idx == -1:
        return sessions
```

**Proposed solution:** Make the code match the docstring (None -> [sessions[-1]]) and have main() pass -1 explicitly when it wants all, or fix the docstring to say None returns all sessions.

#### 140. [LOW] `scripts/effort-session-audit.py:97` — Session-boundary fallback 'last 1000 events' can mis-scope the make-end effort gate across sessions

*○ unverified* · category: robustness

When no session_start/pipeline_step event matches the session number (emit format drift, archived log, restarted loop), the audit silently falls back to the last 1000 events. With telemetry flooding at ~60s cadence, 1000 events can span far more or far less than the actual session, so the gate can flag targets touched in a PREVIOUS session as unlogged this session (false gate failure at make end) or miss touches from a long session (false pass). The fallback is silent — the report does not say the boundary was guessed.

```
# Fallback: last ~1000 events (roughly one session's worth of emissions)
    return max(0, len(events) - 1000)
```

**Proposed solution:** Record and report whether the boundary was found or guessed (add a 'boundary': 'matched'|'fallback' field to the result and a warning line in print_report), and prefer scoping by the last session_start event of any session number rather than a fixed count.

#### 141. [LOW] `scripts/journal-quality.py:412` — Lexicographic sort of session-*.md breaks 'latest journal' selection at session 1000

*○ unverified* · category: dead-code

sorted(journal_dir.glob('session-*.md')) sorts filenames as strings; current journals are 3-digit padded (session-613.md), so 'session-1000.md' will sort BEFORE 'session-613.md'. --summary, --diagnose, and effort-session-audit.py's current_session_num (same pattern) will then pick the wrong 'latest' journal / session number. At ~645 sessions and rising, this is a foreseeable cliff rather than a hypothetical.

```
journals = sorted(journal_dir.glob('session-*.md'))
        ...
        for j in reversed(journals):
```

**Proposed solution:** Sort with a numeric key: sorted(glob, key=lambda p: int(re.search(r'session-(\d+)', p.name).group(1))), and apply the same fix in effort-session-audit.py current_session_num.


### Python scripts (p–z)

#### 142. [HIGH] `scripts/register-axiom-discharged.py:213` — Recomputes .sorry-db stats with wrong semantics, corrupting the honest-count headline

*✓ confirmed (high)* · category: honesty

The canonical stats semantics (sorry-scan.sh:631-633 and update-sorry.py recount_stats) are stats.total = number of OPEN entries (currently 16) and stats.done = GENUINE done excluding vacuous (currently 814). When register-axiom-discharged.py registers >=1 entry it overwrites stats.total with len(sorrys) (ALL 831+ entries, open+done) and stats.done with a count that includes vacuous-flagged entries. The briefing composer reads .sorry-db['stats'] directly as source of truth (memory: project_briefing_self_sufficiency), so any briefing or dashboard sync composed between this script and the next full rescan reports ~831 'open' instead of ~16 and a done count inflated by the vacuous entries — exactly the headline numbers the honesty framework exists to keep accurate.

```
stats = db.setdefault("stats", {})
    stats["total"] = len(sorrys)
    stats["done"] = sum(1 for s in sorrys if s.get("status") == "done")
```

**Proposed solution:** Replicate update-sorry.py's recount_stats() semantics (total = entries with status not in ('done','vacuous'); done = status=='done' and not entry.get('vacuous'); also vacuous/ready/blocked/stuck/in_progress), or import/share a single recount helper so the two writers cannot drift.

**Verifier note:** Confirmed: canonical semantics in sorry-scan.sh:670-679 and update-sorry.py recount_stats are total=open(16)/done=genuine-excl-vacuous(814), while register-axiom-discharged.py:212-214 writes total=len(all sorrys)=831 and done=all-done-incl-vacuous=815; the script runs automatically inside classify-proof-kind's ensure_fresh_reports (every `make honest`/`proof-kind`) with no follow-up recount, classify-proof-kind preserves the corrupt stats block on re-save, the only guard is a non-fixing stderr warning on stats.done (none on stats.total), and the briefing composer reads stats directly — the only softening is that corruption fires only when >=1 new silent finding registers (early return at line 200), which keeps it at high rather than critical.

#### 143. [MEDIUM] `scripts/tautology-audit.py:61` — DECL_RE misses private/protected and same-line-attributed theorems — ~840 declarations invisible to the tautology audit

*✓ confirmed (high)* · category: correctness *(severity revised high→medium by verifier)*

DECL_RE only matches an optional 'noncomputable' before theorem/lemma. The repo has 706 lines matching '^\s*(private|protected)\s+(theorem|lemma)' and 134 '@[...] theorem/lemma' same-line declarations; none are scanned. Verified synthetically: 'private theorem hidden_taut (h : P) : P := by exact h' and '@[simp] theorem attr_taut (h : P) : P' are NOT flagged while the identical unmodified theorem is. This is a silent false-negative class in a build-gated honesty detector (the 16th integrity dimension) — a tautological proof can hide behind a 'private' modifier. The same regex also gates extract_proof_body's stop condition, so proof bodies can bleed across skipped declarations.

```
DECL_RE = re.compile(
    r"^\s*(noncomputable\s+)?(theorem|lemma)\s+(\S+)"
)
```

**Proposed solution:** Extend to r"^\s*(?:@\[[^\]]*\]\s*)*(?:private\s+|protected\s+)?(?:noncomputable\s+)?(theorem|lemma)\s+(\S+)" (the pattern signature-registry.py:100 already uses), and add private/attributed fixtures to tests/honesty-fraud-corpus so test-honesty-detectors.py catches the regression class.

**Verifier note:** Confirmed by direct regex test (private/protected/@[...]-prefixed theorems all fail DECL_RE while plain and noncomputable match) and by count (706 private/protected + 136 same-line-attributed declarations in PhysProof/), and the extract_proof_body bleed via the same regex at line 95 is real — but severity is overstated one level: the audit is advisory, not build-gating (`make tautologies` runs with `|| true`, session scripts swallow failures), the missed class is dominated by private helper lemmas unlikely to be headline done entries, and the load-bearing detect-conditional-form.py:108 already covers `protected theorem`.

#### 144. [MEDIUM] `scripts/signature-registry.py:147` — Signature registry keyed by bare declaration name — namespace collisions silently clobber tracking

*○ unverified* · category: correctness

extract_signatures stores sigs[name] keyed by the unqualified name only. The codebase has real cross-file duplicates (canonicalTetrahedron_toTriangle x3 across the three Triangle-family files, instNormedAddCommGroup x3, instGroup x2, etc.). Later files overwrite earlier entries, so (a) weakening drift in a shadowed declaration is invisible, (b) comparing old file-A's 'foo' against new file-B's 'foo' produces phantom drift or masks genuine weakening, and (c) declaration_removed reports are unreliable. This is the script the project describes as guarding 'the #1 integrity risk'.

```
sigs[name] = {
                'file': rel,
                'line': line_num,
```

**Proposed solution:** Key the registry by (file, name) — e.g. f"{rel}::{name}" — and match on that compound key in detect_drift; treat a same-name entry moving files as rename, not drift.

#### 145. [MEDIUM] `scripts/signature-registry.py:300` — Drift report overwrites its own baseline on every run and never exits nonzero — critical drift surfaces once, then self-erases

*○ unverified* · category: honesty

After computing findings, main() unconditionally rewrites REGISTRY_FILE with the current snapshot, so a second invocation (e.g. make integrity run twice in one session) compares current-vs-current and reports clean. Combined with main() never returning a nonzero exit code (a 'critical' true_injection finding prints 'ALERT' but exits 0), a signature weakening is visible exactly once in terminal scrollback, destroys its own evidence, and never fails any gate. Contrast structure-field-audit.py/tautology-audit.py which return 1 on high severity.

```
# Save current snapshot for next session
    with open(REGISTRY_FILE, 'w') as f:
```

**Proposed solution:** Only refresh the snapshot via an explicit --snapshot (called once at session end), or persist findings to a .signature-drift.json before overwriting; and return exit 1 when critical/high findings exist (the Makefile sig-drift target has no '|| true', so the gate would become real).

#### 146. [MEDIUM] `scripts/regime-detect.py:211` — Regime gate fails open: corrupt or missing .sorry-db silently classifies PROOF and --loop-gate can never exit 1

*○ unverified* · category: robustness

_load_sorry_db swallows JSONDecodeError (lines 127-130 'except Exception: return None') and detect() maps None to regime PROOF with exit 0. The module docstring promises 'regime_error (fail-closed)' as a loop stop, but detect() can only ever return PROOF/HOUSEKEEPING/LAND, so the --loop-gate branch 'return 0 if data["regime"] in (...) else 1' is unreachable as a failure path. A truncated .sorry-db (e.g. partial write by a concurrent daemon) silently flips the autonomous loop's regime classification to a confident-looking PROOF verdict instead of stopping the loop.

```
return {
            "regime": "PROOF",
            "confidence": "low",
            "reason": ".sorry-db unavailable — defaulting to PROOF",
```

**Proposed solution:** Distinguish 'db missing' from 'db unparseable': on JSONDecodeError return a regime value of 'regime_error' (or raise), so --loop-gate genuinely exits 1 and the documented fail-closed stop exists.

#### 147. [MEDIUM] `scripts/validate-statements.py:176` — Duplicate-statement check is dead code: it keys on goal_state, which is empty in all 831 .sorry-db entries

*○ unverified* · category: dead-code

check_duplicate_statements only indexes entries with a non-empty 'goal_state' field. Verified against the live DB: 0 of 831 entries have a non-empty goal_state, so the check silently always reports '0 duplicate sets' — a schema drift turned the advertised feature into a no-op with no warning. Additionally, if goal_state ever returns, line 183 'names = [e['decl_name'] ...]' would KeyError on the 1 entry that lacks decl_name (the rest of the file defensively uses .get('decl_name', .get('name'))).

```
gs = s.get('goal_state', '')
        if gs:
            # Normalize: strip whitespace, newlines
```

**Proposed solution:** Fall back to the extracted source signature (extract_statement output, which the other checks already use) as the dedup key when goal_state is empty, and use s.get('decl_name', s.get('name','')) at line 183; or delete the feature and the '--duplicates' claims from the docstring.

#### 148. [MEDIUM] `scripts/vacuous-axiom-audit.py:84` — END_STRUCT_RE regex bug: 'def ' and 'open ' alternatives require a double space, so the field scan runs past top-level defs

*○ unverified* · category: correctness

The alternation items 'def ' and 'open ' already include a trailing space, and the group is followed by another \s — so 'def foo' and 'open Foo' do NOT match (verified: re.match returns None for 'def foo : Nat := 3' and 'open Foo'; 'abbrev' is missing entirely). The per-structure field scan therefore continues past following top-level defs/abbrevs/opens until the next theorem/structure line, and any indented 'name : Type' lines in that span (e.g. def 'where' helper clauses) are counted as fields of the earlier structure. Inflated total_fields deflates the 'ALL fields bare -> critical' classification (line 188 requires bare_props >= total_fields), i.e. a severity false negative in the 18th integrity dimension.

```
END_STRUCT_RE = re.compile(
    r"^(?:section|namespace|end|theorem|lemma|def |noncomputable|instance|structure|class|variable|open )\s"
)
```

**Proposed solution:** Use word-boundary alternatives without embedded spaces, e.g. r"^(?:section|namespace|end|theorem|lemma|def|abbrev|noncomputable|instance|structure|class|variable|open)\b", and add a regression case to the audit's self-tests.

#### 149. [MEDIUM] `scripts/worktree-pool.py:58` — Worktree-pool claim/release is a lockless read-modify-write with a non-atomic save — duplicate claims under its own intended concurrency

*○ unverified* · category: robustness

The pool exists so parallel agent dispatchers can claim worktrees, but cmd_claim does load_pool() -> mutate -> save_pool() with no file lock; two concurrent claims read the same state and both receive hot-1, recreating the session-187 'two agents in one worktree' build-stampede class the project explicitly memorialized. save_pool also uses Path.write_text (truncate-then-write), so a crash mid-write leaves a corrupt registry which load_pool then silently resets to all-free defaults (line 53-54 'except Exception: return DEFAULT_POOL.copy()'), erasing live claims. DEFAULT_POOL.copy() is also a shallow copy whose slot dicts are mutated in place.

```
def save_pool(pool: list) -> None:
    POOL_FILE.write_text(json.dumps({"pool": pool, "updated_at": int(time.time())}, indent=2))
```

**Proposed solution:** Wrap claim/release in an fcntl.flock on a sidecar lockfile (the project already uses flock in lake-build.sh), write via tmp+os.replace, use copy.deepcopy for DEFAULT_POOL, and fail loud (exit nonzero) instead of resetting to defaults when the registry is unparseable.

#### 150. [MEDIUM] `scripts/proposal-queue.py:54` — Governance proposal queue (and three other tracked state files) written non-atomically, violating the project's own tmp+os.replace convention

*○ unverified* · category: robustness

_save truncates and rewrites .proposals.json in place; the docstring calls the queue 'append-only for audit', yet a crash or concurrent reader mid-write loses the entire governance audit history. The same non-atomic pattern writes other live, git-tracked state files in scope: triage-statements.py:304 (.triage-report.json), retrospective.py:59 (.retrospective.json), strategy-index.py:447 (.strategy-index.json), signature-registry.py:300 (.signature-registry) — all read by briefing/dashboard tooling while daemons run. The project's canonical writers (sorry-scan.sh, update-sorry.py, scan-references.py, register-axiom-discharged.py, rotate-crash-log.py) all use tmp+os.replace.

```
def _save(data: dict[str, Any]) -> None:
    with QUEUE_PATH.open("w") as f:
        json.dump(data, f, indent=2, sort_keys=False)
```

**Proposed solution:** Adopt the existing convention in all five writers: dump to a NamedTemporaryFile in the same directory, then os.replace onto the target. A shared scripts/_atomic_json.py helper would prevent future drift.

#### 151. [LOW] `scripts/vacuous-axiom-audit.py:277` — --json mode always exits 0 even with critical findings, unlike --summary and the full report

*○ unverified* · category: consistency

The --summary branch (line 286-287) and full-report branch (line 316-317) sys.exit(1) when critical/high findings exist, but the --json branch prints and returns, so the process exits 0. Any harness consuming the machine-readable mode and trusting the exit code (the natural pattern for CI/gates) silently passes on critical vacuous-axiomatization findings.

```
print(json.dumps(output, indent=2))
        return
```

**Proposed solution:** After printing JSON, apply the same severity gate: sys.exit(1) if by_severity.get('critical',0) or by_severity.get('high',0) else return.

#### 152. [LOW] `scripts/tautology-audit.py:203` — Detectors silently drop unreadable files from the fraud scan (no warning, no count)

*○ unverified* · category: robustness

scan_file catches OSError/UnicodeDecodeError and returns an empty result list with no stderr message and no skipped-file counter; structure-field-audit.py:82-84 and vacuous-axiom-audit.py:103-104 do the same. A file the scanner cannot read (permission error, encoding issue on a non-UTF8-coerced Python) is indistinguishable from a clean file, so the audit reports green over unscanned territory. Contrast scan-references.py:152-153, which at least prints a WARNING per skipped file.

```
except (OSError, UnicodeDecodeError):
        return results
```

**Proposed solution:** Print a WARNING to stderr and increment a 'files_skipped' stat surfaced in the summary/JSON output (and pass encoding='utf-8', errors='replace' to open so decode errors cannot drop whole files).

#### 153. [LOW] `scripts/plausible-plays.py:48` — Heartbeat-header regex straggler bypasses the canonical scripts/_heartbeat_re.py

*○ unverified* · category: consistency

latest_heartbeat_directive hand-rolls r"### Heartbeat \d+..." instead of importing HB_HEADER_RE from _heartbeat_re.py — the module created in s611 precisely to end the multiple-copy drift hazard. The local copy misses the tolerated header forms the canonical regex documents (sub-agent form '### Heartbeat (sub-agent foo) 19', double-space '###  Heartbeat'), so when the newest heartbeat uses one of those forms the function silently returns the directive of an OLDER heartbeat as 'the most recent'.

```
r"### Heartbeat \d+.*?- \*\*(?:What I want to say to the next me|What I want the next me to know)[:.]\*\*\s*(.*?)(?=\n- \*\*|\n---|\n### )",
```

**Proposed solution:** Locate the latest heartbeat block via _heartbeat_re.HB_HEADER_RE (first match under the prepend convention), then search for the directive label within that block only.

#### 154. [LOW] `scripts/sorry-doc-audit.py:112` — Sorry line-number mapping picks the first textually-identical line, so duplicate bare 'sorry' lines all report the first occurrence's location

*○ unverified* · category: correctness

After stripping block comments (which changes line counts), the audit recovers original line numbers by scanning for the first original line whose rstrip equals the clean line and contains 'sorry'. Bare '  sorry' lines are common and identical, so every duplicate maps to the FIRST one — undocumented-sorry findings then cite the wrong file location. The comment strip on line 85 (r'/-.*?-/' non-greedy, not nested-aware) also mishandles Lean's nested block comments, leaving the tail of a nested comment as live code where a prose 'sorry' would be miscounted.

```
if re.search(r'\bsorry\b', orig_code) and orig_line.rstrip() == stripped_sorry_line:
                    line_num = orig_idx + 1
                    break
```

**Proposed solution:** Reuse tautology-audit.py's _strip_block_comments (nested-aware, same-shape whitespace preserving line numbers) so clean-line index i+1 IS the original line number and the fragile re-matching loop can be deleted.


### Shell scripts

#### 155. [HIGH] `scripts/end-session.sh:1300` — make end fabricates BUILD_STATUS=clean for the dashboard and CLAUDE.md without running or verifying any build

*✓ confirmed (high)* · category: honesty

end-session.sh never invokes lake-build.sh or inspects .last-build-output/.build-clean-stamp, yet it hardcodes BUILD_STATUS=clean both for update-claude-context.sh (line 643, which writes 'Build completed successfully' into CLAUDE.md's Current Project State) and for push-dashboard.sh (line 1300, which publishes build_status:'clean' to the live dashboard via the /api/sync payload, push-dashboard.sh line 794). A session that ends with a broken build still publishes a clean build banner to both honesty-critical surfaces. superend has a real build gate; the far-more-frequently-used `make end` asserts the status unconditionally.

```
SKIP_BUILD=1 SKIP_BRIDGE=1 BUILD_STATUS=clean bash scripts/push-dashboard.sh 2>&1  # SKIP_BRIDGE: already bridged in Phase A
```

**Proposed solution:** Derive the status instead of asserting it: check `check_lean_changes .build-clean-stamp` (already in _session-lib.sh) and pass BUILD_STATUS=clean only when the stamp is fresh relative to all .lean files; otherwise pass unknown/stale and let the dashboard show that honestly.

**Verifier note:** Confirmed — end-session.sh:644 hardcodes BUILD_STATUS=clean for update-claude-context.sh (writes 'Build completed successfully.' into CLAUDE.md per its lines 23-28) and :1355 hardcodes it for push-dashboard.sh with SKIP_BUILD=1 (disabling that script's own build detection at lines 49-55; published verbatim at line 794); end-session.sh contains zero lake-build/stamp checks, the pre-commit hook doesn't build, and update-claude-context.sh's own comment admits generate-guards.py 'may have inserted broken guards' — so make end can itself break the build and still publish clean to both honesty-critical surfaces.

#### 156. [HIGH] `scripts/end-session.sh:153` — Core Phase A failure tracking is defeated by `|| true` inside the parallel subshells

*✓ confirmed (high)* · category: correctness

The header (lines 38-39) promises 'Core integrity steps (1-5) track failures via PHASE_FAILURES ... script exits 1'. But the sorry-scan subshell swallows the scanner's failure with `|| true`; the subshell's exit status then comes from the follow-up python that reads the OLD .sorry-db, which succeeds. So `wait $PID_SORRY` (line 292) returns 0, the 'WARN: sorry scan failed' branch and the PHASE_FAILURES increment can essentially never fire for an actual scan failure, and a stale sorry database is silently committed, pushed, and synced to the dashboard with exit 0. The vacuous-check subshell (lines 182-186) has the same structure.

```
    bash scripts/sorry-scan.sh 2>"$TMPDIR_END/sorry-scan-errors" || true
```

**Proposed solution:** Propagate the scanner's status out of the subshell: write a sentinel (e.g. `bash scripts/sorry-scan.sh 2>... || echo FAILED > "$TMPDIR_END/sorry-scan-failed"`) and have the wait block count PHASE_FAILURES when the sentinel exists, or drop `|| true` and let the subshell exit non-zero.

**Verifier note:** Confirmed — the `|| true` at line 154 plus the always-succeeding fallback python/echo make the five core waits (lines 293-297) effectively dead code ($TMPDIR_END/sorry-scan-errors is never read, and a failed scan leaves the subshell exiting 0 from stale-.sorry-db stats), the same `|| echo` pattern kills the refs/vacuous/sig-drift/contagion waits, downstream greps treat fallback strings as clean ('Signatures: stable'), defeating the header's lines 38-40 exit-1 promise for steps 1-5 and the loop's new fail-closed guard that depends on that exit code.

#### 157. [MEDIUM] `scripts/superend-session.sh:189` — superend-session.sh exits 0 even when the Phase 0 build gate fails

*✓ confirmed (high)* · category: robustness *(severity revised high→medium by verifier)*

Phase 0 is documented as a hard gate ('lake build MUST pass before anything else'). On failure it sets SKIP_REMAINING=true, prints 'BUILD FAILED — aborting superend', skips all phases, prints the checklist — and then the script simply ends; the only `exit 1` in the file is the branch check at line 76. The process exit status is that of the final `echo` (0), so `make superend`, the loop, or any automation sees success while nothing was committed, pushed, or deployed. Same for any FAIL_COUNT > 0 in the checklist.

```
echo "  !! BUILD FAILED after $((MAX_RETRIES+1)) attempts — aborting superend"
```

**Proposed solution:** After printing the Phase I checklist, end with `if [ "$SKIP_REMAINING" = true ] || [ "$FAIL_COUNT" -gt 0 ]; then exit 1; fi` (mirroring end-session.sh's PHASE_FAILURES exit at its line 1447).

**Verifier note:** Confirmed — on build failure SKIP_REMAINING=true falls through to the Phase I checklist and the script ends at the final echo with exit 0 (only exit 1 is the branch check at line 76; the EXIT trap preserves status, FAIL_COUNT never propagates); severity reduced because the failure is loudly bannered, no phases run so nothing broken is committed/pushed/deployed, and the autonomous loop uses end-session.sh, leaving only manual `make superend` exit-code consumers exposed.

#### 158. [MEDIUM] `scripts/lake-build.sh:61` — flock wait timeout (600s) falls through to building WITHOUT the lock — reintroduces the stampede for long builds

*○ unverified* · category: robustness

When the lock is contended, the waiter gives up after 600s and 'proceeds anyway', running a second concurrent lake build with no lock held. Full project builds are documented to take 30min-2h (project_gap_correctness_build memory), so any second session arriving during a full build will reliably hit the 10-minute timeout and start a duplicate build — exactly the intra-worktree stampede this wrapper was created to prevent (sessions 187/251/253).

```
if ! flock -w 600 9 2>/dev/null; then
            echo "lake-build.sh: timed out waiting for lock after 600s. Proceeding anyway." >&2
```

**Proposed solution:** Keep waiting with periodic status messages (loop on `flock -w 60 9` with a heartbeat echo), or make the timeout fail closed (exit non-zero with a clear message) instead of running unlocked; 600s-then-unlocked is the worst of both.

#### 159. [MEDIUM] `scripts/deploy-dashboard.sh:418` — set -e aborts deploy mid-verification: $? captures after command substitutions are dead code

*○ unverified* · category: correctness

The script runs under `set -euo pipefail`, but the post-deploy layers capture failures via `$?` after plain command substitutions: line 418-419 `PUPPETEER_OUTPUT=$(node "$SMOKE_TEST" ...)` / `PUPPETEER_EXIT=$?` and lines 384-386 (the JS-extract python followed by `if [ $? -ne 0 ]`). If the smoke test or extractor exits non-zero, set -e kills the whole script at the assignment, so the LAYER2/LAYER3 failure-handling branches, the 'POST-DEPLOY ISSUES / rollback' advice, and the final data sync (push-dashboard.sh, line 455) never run — the worker is already deployed but the run dies with an unexplained non-zero exit. Same class: a single transient kv_put_file curl failure inside the Lean-file/paper sync loops (lines 292-296, 313-315) aborts the deploy.

```
PUPPETEER_OUTPUT=$(node "$SMOKE_TEST" --url "https://${DOMAIN}" --skip-server 2>&1)
    PUPPETEER_EXIT=$?
```

**Proposed solution:** Use the `VAR=$(cmd) || rc=$?` / `if ! VAR=$(cmd); then` pattern for every capture the script intends to inspect, and append `|| true` (or collect a failure count) on kv_put_file calls so one transient PUT cannot abort the deploy.

#### 160. [MEDIUM] `scripts/watch-build.sh:157` — watch-build.sh invokes `lake build` directly, bypassing the mandatory flock wrapper

*○ unverified* · category: consistency

Project discipline (feedback_lake_build_wrapper memory, parallel-prove.sh line 286) routes every build through scripts/lake-build.sh so the .lake-build.lock serializes concurrent compilations. watch-build.sh is a long-running watcher that rebuilds on every file save with a raw `lake build`, so it can stampede against a session's or agent's locked build at any moment — the exact failure mode the wrapper exists to prevent.

```
output=$(lake build "$FULL_MODULE" 2>&1) || true
```

**Proposed solution:** Replace with `output=$(LAKE_NO_EMIT=1 bash scripts/lake-build.sh "$FULL_MODULE" 2>&1) || true` (the wrapper already handles logging and lock waiting).

#### 161. [MEDIUM] `scripts/end-session.sh:476` — 'Integrity gate: halt on CRITICAL regressions' never halts — regressions are committed and pushed with exit 0

*○ unverified* · category: honesty

The section comment promises a halt, but INTEGRITY_WARNINGS (vacuous regression, signature drift/true_injection, new contagion chains, FALSE-DONE tautologies, new @[nolint] suppressions) only produces a 'review before next session' banner (lines 544-548). It is never folded into PHASE_FAILURES, never blocks Phase D, and does not affect the exit code, so a session that introduced a vacuous proof or a false-done entry still commits, pushes to origin, and syncs the dashboard as a success. Combined with the loop ignoring exit codes, these regressions can ride through many autonomous iterations unnoticed.

```
# ── Integrity gate: halt on CRITICAL regressions ──
INTEGRITY_WARNINGS=0
```

**Proposed solution:** Either make the gate real for the truth-critical subset (FALSE_DONE_COUNT > 0 or true_injection drift → skip commit+push like the phantom guard, with an ALLOW_ override), or rewrite the comment and the box banner to say 'warn-only' so the code stops claiming an enforcement it does not perform.

#### 162. [MEDIUM] `scripts/rotate-activity-log.sh:102` — Non-atomic log rotation drops events appended between the tail snapshot and the mv

*○ unverified* · category: robustness

Rotation snapshots the tail (`tail -n +$CUT_LINE "$LOG" > "$TMP"`, line 67), then optionally runs an awk pass over the whole archive file, then replaces the live log with `mv "$TMP" "$LOG"`. Daemons (emit-sysmetrics 30s, inverter/limits 60s) and emit.sh hooks append to JOURNAL/activity.log continuously; anything appended during that window is silently discarded by the mv. The TMP also lives in /tmp (mktemp default), so the mv can be a cross-filesystem copy+unlink, widening the window. activity.log is the source for emission-compliance scoring, journal autogen, and the budget 'limits' line, so dropped lines skew honesty/telemetry accounting.

```
mv "$TMP" "$LOG"
```

**Proposed solution:** Create TMP next to the log (mktemp "$LOG.XXXXXX") and, immediately before mv, append any lines past the snapshot point (`tail -n +$((LINES+1)) "$LOG" >> "$TMP"`), or take a brief flock on the log shared with emit.sh while swapping.

#### 163. [MEDIUM] `scripts/emit-heartbeat.sh:186` — awk -v block= mangles backslash sequences in heartbeat bodies (silent content corruption)

*○ unverified* · category: correctness

awk processes escape sequences in `-v` assignment values: a heartbeat body containing `\n`, `\t`, `\\`, or LaTeX/regex fragments like `\(`, `\d` is rewritten (literal `\n` becomes a newline; unknown escapes lose the backslash or warn, behavior varies by awk). Heartbeats are reflective prose that routinely quotes Lean/regex/LaTeX, and heartbeats.md is the published single source of truth for the dashboard (/api/heartbeats), so the corruption propagates silently into the public record.

```
awk -v at="$INSERT_AT" -v block="$NEW_BLOCK" '
```

**Proposed solution:** Pass the block via the environment (`BLOCK="$NEW_BLOCK" awk -v at=... '... print ENVIRON["BLOCK"] ...'`), which performs no escape processing, or insert with head/printf/tail concatenation instead of awk.

#### 164. [MEDIUM] `scripts/end-session.sh:436` — Fixed /tmp filenames shared by all sessions — concurrent runs clobber each other's gate inputs

*○ unverified* · category: robustness

Phase A/closing checks write to fixed paths (/tmp/validate-statements-end.log, /tmp/mathlib-gaps-end.log, /tmp/glossary-semantic-end.log, /tmp/doc-freshness-end.log, /tmp/governance-state-close.log, /tmp/directive-audit-close.log, /tmp/meta-review-close.log) and then grep counts (GS_FAIL, DF_STALE, DIR_VIOL) out of them to decide whether to emit stuck/violation events. The project explicitly runs concurrent loops/sessions (project_concurrent_committer_main memory), so two simultaneous close-outs read each other's half-written logs; analytics-audit.sh has the same pattern with /tmp/triage.log and /tmp/pk.log. Counts derived from another session's file mis-attribute violations or mask them.

```
python3 scripts/validate-statements.py > /tmp/validate-statements-end.log 2>&1 || true
```

**Proposed solution:** Write these into the already-existing per-run "$TMPDIR_END" (mktemp -d) instead of fixed /tmp names; keep a stable copy under .state/ if next-session inspection is wanted.

#### 165. [MEDIUM] `scripts/lake-build.sh:83` — Cached-build exit code inferred from grep 'error:' on the log — gating callers can receive a wrong verdict

*○ unverified* · category: correctness

When a waiter reuses the just-finished build's output, BUILD_EXIT is inferred from `grep -q "error:"` on the log rather than the real exit status. A build that failed without printing an 'error:' token (OOM kill, interrupted lake, toolchain failure) is reported as PASS to the caller; conversely a passing log that merely contains the string 'error:' (e.g. quoted in a warning or trace message) is reported as FAIL. superend-session.sh's Phase 0 hard gate consumes this exit code (its line 172), so a false PASS can let a broken tree through the strictest build gate in the project.

```
if grep -q "error:" "$LOG_FILE" 2>/dev/null; then
                        BUILD_EXIT=1
                    else
                        BUILD_EXIT=0
                    fi
```

**Proposed solution:** Have the lock-holder write its real exit code next to the log (e.g. `echo $BUILD_EXIT > "$LOG_FILE.exit"` before releasing fd 9) and have the cache-reuse path read that file, falling back to a rebuild when it is absent.

#### 166. [LOW] `scripts/push-dashboard.sh:845` — X-Sync-Key passed on the curl command line (ps-visible), against the project's own pattern

*○ unverified* · category: security

push-dashboard.sh sends the sync secret as a literal -H argument (also lines 1085 and 1094), making it readable in /proc/*/cmdline for the duration of every sync. The sibling scripts treat this as a real exposure: emit.sh pipes the header via stdin (`-H @-`, its line 87-89) and deploy-dashboard.sh uses a 0600 header file explicitly 'to avoid exposing API key in ps aux' (its lines 226-230). Single-user machine mitigates, but the inconsistency means the project's most frequently-run network script is the one that leaks.

```
-H "X-Sync-Key: ${SYNC_KEY}" \
```

**Proposed solution:** Adopt the emit.sh pattern: `printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl ... -H @-` (or a umask-077 mktemp header file as in deploy-dashboard.sh) for all three curl calls.

#### 167. [LOW] `scripts/lake-build.sh:56` — Dead OTHER_PID probe misuses flock CLI — locks/creates a file literally named '9'

*○ unverified* · category: dead-code

`flock -n 9 echo "free"` is the file-plus-command form of flock(1): '9' is treated as a FILE path (created in the current directory if absent), not file descriptor 9, and the lock tested is on that junk file — so the expression evaluates to 'free' regardless of the real lock state. OTHER_PID is then never referenced anywhere in the script. Side effect: a stray file named '9' can appear in whatever directory the caller ran from whenever lock contention occurs.

```
OTHER_PID=$(flock -n 9 echo "free" 2>/dev/null || lsof -t "$LOCK_FILE" 2>/dev/null | head -1 || echo "?")
```

**Proposed solution:** Delete the line (the message on line 57 doesn't use it), or if the holder PID is genuinely wanted, use `lsof -t "$LOCK_FILE"` alone.

#### 168. [LOW] `scripts/watch-build.sh:34` — --heartbeat-warn parsing broken (shift inside for-loop) and grep -c '|| echo 0' two-line bug

*○ unverified* · category: correctness

The flag loop does `shift` inside `for arg in "$@"` and reads `${2:-}`, which only works when --heartbeat-warn happens to be $2; with `Module --once --heartbeat-warn 500`, HEARTBEAT_WARN becomes the literal string '--heartbeat-warn' and the later integer comparison `[ "$hb" -gt "$HEARTBEAT_WARN" ]` (line 109) throws an integer-expression error. Separately, line 170 `sorry_count=$(grep -c '\bsorry\b' "$FILE_PATH" 2>/dev/null || echo 0)` reproduces the exact two-line "0\n0" bug that lake-build.sh lines 130-133 document fixing (grep -c prints 0 AND exits 1), corrupting the emitted build message.

```
--heartbeat-warn)
            shift
            HEARTBEAT_WARN="${2:-400000}"
            ;;
```

**Proposed solution:** Parse flags with a while/case/shift loop over the positional parameters (as prune-stale-worktrees.sh does), and change line 170 to `|| true` with a `${sorry_count:-0}` default.

#### 169. [LOW] `scripts/end-session.sh:456` — Hardcoded absolute /home/mischa path for the statement-validation JSON

*○ unverified* · category: consistency

The truth-audit reads VS_JSON from a hardcoded absolute path while every other path in the script is relative to the repo root resolved at line 46. Run from a clone, another user, or a worktree, the gate would read the main checkout's stale .statement-validation.json (or none), silently zeroing VS_SUSPICIOUS/VS_LIKELY_BUG and suppressing the false_statement_detected emission.

```
VS_JSON=/home/mischa/projects/PhysProof/.statement-validation.json
```

**Proposed solution:** Use the relative path: `VS_JSON=.statement-validation.json` (the script already cd's to the toplevel at line 46).


### Build system (Makefile, hooks, deploy wiring)

#### 170. [HIGH] `.claude/settings.json:14` — Briefing-ingestion enforcement hook is wired to SessionStart, so its Agent-blocking gate never fires

*✓ confirmed (high)* · category: correctness

enforce-briefing-ingestion.js is written as a PreToolUse gate (its header says 'PreToolUse hook: blocks Agent tool calls until .briefing-ingested exists' and it inspects data.tool_name at line 28, blocking only when toolName === 'Agent'). But settings.json registers it under SessionStart, where the input JSON has no tool_name, so toolName is '' and the script immediately prints {"decision":"approve"} and exits. The documented enforcement (memory: feedback_full_briefing_ingestion) is therefore a silent no-op — agents can be launched without ingesting the briefing. Additionally, its block message tells the user to 'Run: ./scripts/emit-stats.sh' (line 57), a script that no longer exists (the flag is now created by scripts/emit.sh --stats, line 371).

```
settings.json: "SessionStart": [... "command": "node .claude/hooks/enforce-briefing-ingestion.js" ...]; enforce-briefing-ingestion.js:28: if (toolName !== 'Agent') { console.log(JSON.stringify({ decision: "approve" }));
```

**Proposed solution:** Move the hook to a PreToolUse entry with a matcher for the subagent tool (verify the current tool name — 'Task' in recent Claude Code — and update the toolName check accordingly), and fix the remediation message to reference './scripts/emit.sh --stats'.

**Verifier note:** Confirmed: settings.json wires enforce-briefing-ingestion.js only under SessionStart (line 14, no PreToolUse registration anywhere incl. settings.local.json and user-global settings), and the script approves unless data.tool_name === 'Agent' (lines 25-32) — SessionStart input has no tool_name, so the Agent gate and both flag checks are unreachable dead code; also verified scripts/emit-stats.sh does not exist while emit.sh:371 creates .emit-stats-done, so the block message is stale on top of unreachable. Only caveat: it is a silently-dead process gate, not a correctness/security bug, so HIGH is arguably one level hot — but not inflated by two.

#### 171. [HIGH] `scripts/deploy-dashboard.sh:491` — set -e aborts deploy verification on any Puppeteer smoke failure: Layer-3 tolerance logic is dead code, KV data sync and Layer-4 probes are skipped, and the exit code violates the documented contract

*✓ confirmed (high)* · category: robustness

The script runs under `set -euo pipefail` (line 17). tests/dashboard-smoke.js sets exitCode=1 on ANY failed assertion (line 428: `if (!r.pass) exitCode = 1;`, line 462: `process.exit(exitCode)`). So the command substitution `PUPPETEER_OUTPUT=$(node "$SMOKE_TEST" ...)` at line 491 aborts the whole script the moment one non-core smoke check fails — before the carefully built core-vs-non-core logic at lines 494-513 (which exists precisely to tolerate non-core failures) can run. PUPPETEER_EXIT=$? at line 492 is dead. Consequences: the push-dashboard.sh data sync (line 522) and Layer-4 API probes never run, and the script exits 1 — documented at lines 10-12 as 'pre-deploy gate / deploy failure' — even though the worker was already deployed (should be exit 2, 'deployed but verification failed'), so callers like retry_cmd misclassify the failure.

```
PUPPETEER_OUTPUT=$(node "$SMOKE_TEST" --url "https://${DOMAIN}" --skip-server 2>&1)
    PUPPETEER_EXIT=$?  (under `set -euo pipefail`, while dashboard-smoke.js does `process.exit(exitCode)` with exitCode=1 on any failed check)
```

**Proposed solution:** Capture the exit status without triggering errexit: `PUPPETEER_EXIT=0; PUPPETEER_OUTPUT=$(node "$SMOKE_TEST" --url ... --skip-server 2>&1) || PUPPETEER_EXIT=$?`, then let the existing CORE_PASS logic decide PROD_OK.

**Verifier note:** Confirmed: set -euo pipefail (line 17) is never relaxed; dashboard-smoke.js exits 1 on ANY failed assertion (lines 428/462); the bare assignment at line 491 therefore aborts the script on any non-core smoke failure, after the worker was already deployed at line 300 — making PUPPETEER_EXIT (492) and the core-vs-non-core tolerance block (499-513) dead, skipping push-dashboard data sync (522) and Layer-4 probes (524-571), and exiting 1 instead of the documented 2, exactly the retry_cmd/loop_publish misclassification the script's own 2026-06-10 audit comment (lines 406-409) warns about. The only EXIT traps just rm temp files and don't mask the status.

#### 172. [MEDIUM] `scripts/deploy-dashboard.sh:459` — Layer-2 JS extraction: the `if [ $? -ne 0 ]` fallback is unreachable under set -e; an empty production response kills the script with the wrong exit code

*○ unverified* · category: robustness

The Layer-2 python extraction (lines 446-457) calls sys.exit(1) when no substantial inline script is found — which happens whenever PROD_HTML is empty (the curl at line 414 falls back to "" on transient edge failure). Under `set -euo pipefail` that non-zero exit terminates the whole script at line 457, so the graceful degradation branch `if [ $? -ne 0 ] ...` at line 459 ('Could not extract client JS', LAYER2_OK=false, continue) is dead code. The script dies with exit 1 (documented as pre-deploy failure) after a successful deploy, skipping Layers 3-4 and the KV data sync.

```
" <<< "$PROD_HTML" > "$JS_TMP" 2>/dev/null

if [ $? -ne 0 ] || [ ! -s "$JS_TMP" ]; then
    echo "  ⚠ Layer 2 (JS syntax): Could not extract client JS"
```

**Proposed solution:** Guard the extraction: append `|| true` to the python command (or use `if ! python3 ... ; then`), so the intended LAYER2_OK=false path actually executes.

#### 173. [MEDIUM] `scripts/deploy-dashboard.sh:360` — KV data sync: one transient curl failure aborts the entire script silently mid-sync under set -e

*○ unverified* · category: robustness

kv_put_file (lines 334-342) runs `curl -sf ... >/dev/null 2>&1` and its return status propagates. Every call site (line 347 claude-md, the docs loop at 350-354, and the ~1500-file Lean loop at 360-364) invokes it as a bare statement under `set -euo pipefail`, so a single transient Cloudflare 5xx/timeout kills the deploy script with exit 1, with all diagnostics discarded (curl output is redirected to /dev/null), partway through the KV sync — after the worker deploy already succeeded. The remaining files, paper sync, and all post-deploy verification are skipped.

```
kv_put_file() { ... curl -sf -X PUT ... --data-binary "@${file}" >/dev/null 2>&1
}
...
find "$PROJECT_DIR/PhysProof" -name "*.lean" -type f | while read -r f; do ... kv_put_file "$key" "$f"
done
```

**Proposed solution:** Make per-file puts non-fatal and counted: `kv_put_file "$key" "$f" || { echo "  ⚠ KV put failed: $key"; KV_FAIL=$((KV_FAIL+1)); }`, and report the failure count at the end (optionally gating PROD_OK if it is large). Consider the bulk-write KV API to replace 1500 sequential PUTs.

#### 174. [MEDIUM] `scripts/deploy-dashboard.sh:431` — Post-deploy Layer 1 and Layer 3 use the exact pipefail+grep -q pattern the script's own comment documents as broken

*○ unverified* · category: consistency

Lines 137-142 document why `echo | grep -q` is unsafe under pipefail on a ~1.3 MB body (grep -q closes stdin on match, echo gets SIGPIPE, pipefail flips the result) and fix the PRE-deploy smoke to use bash glob matching. But the POST-deploy Layer 1 at lines 430-435 still does `if ! echo "$PROD_HTML" | grep -q "$marker"` on the same-size production HTML — producing spurious 'edge may still be propagating' warnings on a successful match. Worse, line 501 (`if echo "$PUPPETEER_OUTPUT" | grep "$core_check" | grep -q "FAIL"`) has the inverted failure mode: a SIGPIPE on the middle grep makes the pipeline non-zero, the if-condition false, and a GENUINE core-check FAIL is silently treated as a pass — weakening the deploy gate.

```
for marker in "app-shell" "id=\"header\"" "id=\"content\""; do
    if ! echo "$PROD_HTML" | grep -q "$marker"; then  ...and line 501: if echo "$PUPPETEER_OUTPUT" | grep "$core_check" | grep -q "FAIL"; then
```

**Proposed solution:** Apply the same fix the script already uses pre-deploy: bash substring/glob matching (`[[ "$PROD_HTML" == *"$marker"* ]]`, and for Layer 3 `[[ "$PUPPETEER_OUTPUT" == *"FAIL"*"$core_check"* ]]` or grep into a variable first).

#### 175. [MEDIUM] `.claude/hooks/auto-emit-build.sh:22` — Auto-emit build hook reads .tool_result instead of .tool_response — the hook never emits anything

*○ unverified* · category: dead-code

Claude Code's PostToolUse hook input carries the tool output under `tool_response`, not `tool_result`. Lines 22-23 read `.tool_result.stdout` / `.tool_result.stderr`, which always resolve to empty, so `combined` is empty and the script exits at line 27 ('Skip if no meaningful output') on every invocation. The hook's whole purpose — emitting build clean/broken events to the dashboard 'without Claude needing to remember' — is silently dead, which matches the s614 emission audit's complaint of a silent feed. (The newer cognitive-nudge.sh uses the correct hookSpecificOutput schema, showing the rest of the hook stack is on the current protocol.)

```
output=$(echo "$input" | jq -r '.tool_result.stdout // empty' 2>/dev/null)
stderr=$(echo "$input" | jq -r '.tool_result.stderr // empty' 2>/dev/null)
```

**Proposed solution:** Change the jq paths to `.tool_response.stdout` / `.tool_response.stderr` (and verify the actual Bash tool_response field names on the current Claude Code version with a one-off logging hook).

#### 176. [MEDIUM] `Makefile:367` — `make lint` masks Lean linter compile failures via `| tail -3`, so the integrity suite cannot fail on them; it also bypasses the lake-build.sh lock

*○ unverified* · category: correctness

The first recipe line of `lint` pipes `lake env lean PhysProof/Linter.lean` into `tail -3`. Make runs recipes with /bin/sh (no pipefail), so the line's exit status is tail's (always 0) — a Linter.lean compile error prints 3 lines and scrolls past without failing the target. `lint` is a member of INTEGRITY_CHECKS (line 325), so `make integrity` (run with -j8) reports 'Full integrity suite complete' even when the custom linter is broken. Unlike the explicitly advisory checks, lint has no `|| true`, indicating it was meant to gate. The recipe also invokes lake directly instead of going through the scripts/lake-build.sh flock wrapper that all builds are supposed to route through.

```
lint:
	@lake env lean PhysProof/Linter.lean 2>&1 | tail -3
	@bash scripts/run-lint.sh
```

**Proposed solution:** Either set `SHELL := /bin/bash` + `.SHELLFLAGS := -o pipefail -c` for the Makefile, or rewrite the line as `@bash -o pipefail -c 'lake env lean PhysProof/Linter.lean 2>&1 | tail -3'` so the lean exit code propagates.

#### 177. [MEDIUM] `Makefile:800` — `make research` is a silent no-op: a `research/` directory exists at repo root and the target is not declared .PHONY

*○ unverified* · category: correctness

The backward-compat alias `research:` has no prerequisites, and a directory named `research` exists at the repository root (created by the hyperresearch tooling). GNU make therefore considers the target up to date and never runs `enrich-references.py` — `make research` prints "make: 'research' is up to date." and does nothing. None of the .PHONY lists (lines 5-19, 421, 594, 651, 756-786) include `research`. The same omission applies to ~17 other recipe-bearing targets (daemons-*, briefing-doctor, crash-log-rotate, sync-nature, stratification, research-stats, orphans, doc-state, doc-stale, push, heartbeat, archive, register-axiom-discharge, witness-depth, trust-weighted), which are latent versions of the same bug should a matching file ever appear.

```
research: ; @echo "Enriching references from scholarly APIs..." && python3 scripts/enrich-references.py   (and `ls` shows a root `research/` directory; no .PHONY entry for `research`)
```

**Proposed solution:** Add `research` (and the other recipe-only targets listed) to a .PHONY declaration; alternatively adopt a single `.PHONY:` block that every new target must join.

#### 178. [MEDIUM] `.claude/hooks/sorry-db-guard.sh:15` — Sorry-done guard keys on root PhysProof.olean mtime: single-module and up-to-date builds never refresh it (false blocks), while any recent full build approves marking ANY sorry done (false allows)

*○ unverified* · category: honesty

The guard blocks `update-sorry --status done` unless `.lake/build/lib/lean/PhysProof.olean` was modified within 600s. That artifact is only rewritten when the root aggregator module itself rebuilds: (a) the documented fast-iteration path `lake build PhysProof.Some.Module` never touches it, and a full build whose targets are all up to date ('targets are up to date') doesn't update its mtime either — so genuinely verified proofs get spuriously blocked; (b) conversely, after any successful full build, the guard approves marking ANY sorry done for 10 minutes, including ones whose module was never rebuilt or whose proof never compiled. As an honesty gate it is both noisier and weaker than its message ('Run lake build first to verify the proof compiles') implies.

```
BUILD_LOG=".lake/build/lib/lean/PhysProof.olean"
... build_age=$(( $(date +%s) - $(stat -c%Y "$BUILD_LOG" ...) ))
if [ "$build_age" -gt 600 ]; then echo "{\"decision\": \"block\", ...
```

**Proposed solution:** Key the check on the lake-build.sh sidecars instead: require `.last-build-output.exit` to be 0 and recent, and (ideally) that `.last-build-output.target` covers the module containing the sorry being closed.

#### 179. [MEDIUM] `Makefile:268` — `make quick` blind-stages every modified file repo-wide, re-creating the documented concurrent-committer sweep hazard

*○ unverified* · category: robustness

The quick target runs `git add PhysProof/ .sorry-db JOURNAL/` followed by `git diff --name-only | xargs -r git add`, which stages ALL tracked files with unstaged modifications anywhere in the repo, then commits. Project memory (project_concurrent_committer_main, s575) records that the git index is shared with concurrent loops/sessions and that exactly this pattern once swept a 17-file deletion into an unrelated commit; the standing directive is to inspect `git diff --cached` before committing. This recipe automates the unsafe sweep with no inspection step. It also breaks on filenames containing spaces (unquoted xargs) and pushes only to origin while the project convention is origin + sourcehut.

```
@git add PhysProof/ .sorry-db JOURNAL/ 2>/dev/null || true
	@git diff --name-only | xargs -r git add 2>/dev/null || true
	@git commit -m "$(or $(MSG),quick session update)"
```

**Proposed solution:** Drop the `git diff --name-only | xargs git add` sweep (stage only the named paths), or at minimum print `git diff --cached --stat` and the staged file list before committing; use `git diff --name-only -z | xargs -0 -r git add` if the sweep must stay.

#### 180. [MEDIUM] `lakefile.toml:21` — quantumInfo is an unpinned path dependency outside the repository — builds are irreproducible and fresh clones cannot build

*○ unverified* · category: robustness

The lakefile requires quantumInfo via `path = "../Lean-QuantumInfo"`, and lake-manifest.json records it as `"type": "path"` with no revision. Every other dependency is pinned to an exact git rev. The build therefore depends on whatever uncommitted state the sibling working tree happens to be in: a fresh clone (or CI, or the AXLE custom-env path the project is planning, which needs repo_url/revision) fails or silently builds against a different library version. For a project whose core claim is 'every line typechecks', the typecheck is only reproducible on this one machine.

```
[[require]]
name = "quantumInfo"
path = "../Lean-QuantumInfo"   (manifest: {"type": "path", "dir": "../Lean-QuantumInfo", ...} — no rev)
```

**Proposed solution:** Pin quantumInfo as a git dependency on a pushed revision (keeping a local lake override or LAKE_PKG_URL_MAP for day-to-day development against the sibling checkout), or vendor the needed modules in-house per the construction charter.

#### 181. [LOW] `Makefile:230` — supersession/regenerate phases pipe every step through sed/tail, masking failures, then print an unconditional success banner

*○ unverified* · category: robustness

Most supersession recipe lines have the form `python3 scripts/X.py 2>&1 | tail -N | sed 's/^/  /'` with no pipefail, so the line's exit status is sed's (0) and a crashed generator cannot fail the target — yet only SOME lines carry an explicit `|| true` (232-234, 243), implying the others (220, 230, 236, 238, 240, 244) were intended to be fatal. The closing banner 'SUPER SESSION READY ... Ran: build, scan, ... papers, universe metrics, diagrams, dashboard sync' prints regardless, asserting work completed that may have failed. `regenerate` (lines 569-583) has the same shape.

```
@python3 scripts/scan-references.py 2>&1 | tail -1 | sed 's/^/  /'
...
@python3 scripts/generate-narratives.py 2>&1 | tail -3 | sed 's/^/  /'
```

**Proposed solution:** Add `SHELL := /bin/bash` and `.SHELLFLAGS := -o pipefail -c` at the top of the Makefile so intended-fatal piped steps actually fail, keeping `|| true` only on the deliberately advisory lines.

#### 182. [LOW] `.claude/settings.json:38` — The 'Validating HTML...' PostToolUse hook performs no validation — it only checks the file is readable and then prints 'HTML valid'

*○ unverified* · category: honesty

The hook's command for *.html files is `node -e "require('fs').readFileSync(process.argv[1],'utf8')" "$f" && echo 'HTML valid'` — readFileSync verifies only existence/readability/UTF-8 decodability, not HTML syntax. The statusMessage 'Validating HTML...' and the 'HTML valid' output claim a check that never happens. Given the project rule 'Before marking any task complete, show validation output (... syntax validation for HTML/JS)' and the dashboard's history of blank-page syntax incidents, a validator that always passes is a small honesty bug in the tooling itself.

```
"command": "jq -r '.tool_input.file_path' | { read -r f; case \"$f\" in *.html) node -e \"require('fs').readFileSync(process.argv[1],'utf8')\" \"$f\" && echo 'HTML valid' ;; esac; } 2>/dev/null || true"
```

**Proposed solution:** Either run a real parser (e.g. `npx htmlhint` or a small node script using parse5) and report findings, or rename the output to what it actually checks ('file readable').

#### 183. [LOW] `scripts/lake-build.sh:39` — Log/sidecar paths and the .env check are cwd-relative while the lock is absolute — invoking from a non-root cwd breaks cache reuse and silently skips emission

*○ unverified* · category: robustness

The script computes PROJECT_ROOT and uses it for LOCK_FILE, but LOG_FILE defaults to the relative `.last-build-output` (plus `.target`/`.exit` sidecars) and the emission gate checks `[ ! -f .env ]` relative to the caller's cwd. Two invocations from different directories share the same flock but read/write different log files, so the lock-waiter cache-reuse path (lines 87-118) reads a stale or missing log/exit sidecar, and any invocation from outside the repo root drops its log in the wrong directory and silently skips dashboard emission.

```
LOG_FILE="${LAKE_BUILD_LOG:-.last-build-output}"
LOCK_FILE="$PROJECT_ROOT/.lake-build.lock"  ... if [ ! -f "$EMIT" ] || [ ! -f .env ]; then
```

**Proposed solution:** Default LOG_FILE to "$PROJECT_ROOT/.last-build-output" and test "$PROJECT_ROOT/.env" (or `cd "$PROJECT_ROOT"` once after resolving paths).

#### 184. [LOW] `scripts/deploy-dashboard.sh:38` — Stale count in deploy comment: '13 build-time paper/essay assets' — there are now 14 bundlers and 15 asset imports

*○ unverified* · category: consistency

The bundle-regeneration loop is glob-based (`scripts/bundle-*.js`), so wiring is correct and self-extending — the previously documented 'bundle not auto-wired into make deploy' gotcha is fixed. But the comment pins the count at 13 while scripts/ now contains 14 bundlers (bundle-cardreader-essay.js was added) and dashboard/src/index.js imports 15 assets (13 bundled papers/essays + cardreader-essay.js + the static mascot.js). The hardcoded count will keep drifting and could mislead a future audit into thinking a bundler is missing or extra.

```
# dashboard/src/index.js imports 13 build-time paper/essay assets that only
# scripts/bundle-*.js regenerate;
```

**Proposed solution:** Drop the hardcoded number from the comment ('imports the build-time paper/essay assets...'); the loop already prints the live BUNDLE_COUNT.


### Dashboard — Worker API, libs & tests

#### 185. [HIGH] `tests/dashboard-smoke.js:214` — Deploy-gating smoke test hardcodes pass:true on all structural assertions — blank dashboard cannot fail the gate

*✓ confirmed (high)* · category: correctness

8 of the 10 smoke-test assertions are hardcoded `pass: true` ('Soft'), including the three structural checks (#app-shell, #header, #content exists+visible). scripts/deploy-dashboard.sh Layer 3 (~line 426) greps the smoke output for FAIL on exactly 'app-shell', '#header', '#content' as 'Core checks that MUST pass' — but those assertions can never emit FAIL, so CORE_PASS is always true. A deployment that renders no app shell at all (blank live dashboard) passes post-deploy verification; the only hard checks left are body.innerText > 100 chars and a near-vacuous d3-error check.

```
pass: true, // Soft: local wrangler may serve papers index instead of SPA  (same pattern at lines 227, 241; deploy-dashboard.sh: `for core_check in "app-shell" "#header" "#content"; do ... grep -q "FAIL"`)
```

**Proposed solution:** Make the three structural assertions real (pass: bAppShell.exists && bAppShell.visible), keeping a --soft flag for the local-wrangler papers-index case, or have deploy-dashboard.sh key its core checks off assertions that can actually fail.

**Verifier note:** Confirmed and slightly understated: 8/10 assertions including all three structural checks are hardcoded pass:true (smoke.js lines 214/227/240), the deploy script's core_check grep (deploy-dashboard.sh L427-431) can therefore never see FAIL, and additionally PUPPETEER_EXIT (L419) is captured but never used while Layer 1 is non-blocking by design (s394) and Layer 2's extraction-failure path doesn't set PROD_OK=false — so a runtime-crashed blank shell prints 'Dashboard verified and live'; the only caveat is that post-deploy verification is advisory (warn-only, no rollback), keeping this at most one severity level high, not two.

#### 186. [MEDIUM] `tests/dashboard-smoke.js:279` — pageerror listener registered after navigation + 5s render wait — the only console-error assertion misses all load-time errors

*○ unverified* · category: correctness

The `pageerror` collector is attached in section 7b, after page.goto (line 174) and the 5-second render sleep (line 180). Any JS exception thrown during initial SPA render — the exact failure class that produces a blank dashboard — is never captured, so assertion VIZ-D3-03 ('no d3-related console errors', one of only two hard assertions) is effectively vacuous: it can only see errors raised in the ~1s window after section 7b starts.

```
const pageErrors = [];
    page.on('pageerror', err => pageErrors.push(err.message));  // section 7b, after goto+5s wait
```

**Proposed solution:** Move `page.on('pageerror', ...)` to immediately after `browser.newPage()` (before setRequestInterception/goto), and consider asserting on ALL page errors, not only d3-related ones.

#### 187. [MEDIUM] `dashboard/src/api/routes.js:249` — Non-atomic KV read-modify-write on the 'events' ring buffer loses events under concurrent emits

*○ unverified* · category: robustness

POST /api/event does get('events') → push → put('events'). Workers KV has no transactions and last-write-wins; two concurrent emits read the same ring and one overwrites the other's event. Concurrency is an explicit use case here — the rate limit was raised to 120/min specifically for '6 agents * sysmetrics + manual emits' (comment at line 57) — so cognitive-feed events are silently dropped under exactly the parallel-session load the endpoint was tuned for. The same lost-update class affects the 'sysmetrics' ring (lines 218–221) and the /api/sync 'history' append (lines 442–450).

```
const events = await env.PHYSPROOF.get("events", "json") || [];
...
if (!recentKeys.has(dedupKey)) events.push(event);
await env.PHYSPROOF.put("events", JSON.stringify(events.slice(-1000)));
```

**Proposed solution:** Move the event ring to a Durable Object (or queue events under per-event keys with a list-based reader) so appends are serialized; at minimum document the loss window and batch client-side emits.

#### 188. [MEDIUM] `dashboard/src/api/routes.js:104` — /api/state ETag ignores universe-metrics and session updates — conditional requests can 304 on stale data

*○ unverified* · category: correctness

The /api/state ETag is derived only from last-sync + last-activity. But POST /api/universe-metrics (lines 135–142) writes the 'universe-metrics' key without touching 'last-activity', and POST /api/session (line 454ff) rewrites the 'sessions' blob without touching either key — yet both universeMetrics and sessions are served by /api/state. A client sending If-None-Match keeps receiving 304 with stale data until some unrelated event bumps last-activity. Currently masked in practice because syncs/events usually arrive together, but the cache key does not cover the data it guards.

```
const etagBase = String(lastSync || '') + '|' + String(lastActivity || '') + '|' + include;  // while /api/universe-metrics POST does only: await env.PHYSPROOF.put("universe-metrics", body);
```

**Proposed solution:** Bump 'last-activity' (or a dedicated 'state-version' counter) in every POST handler that writes a key served by /api/state (universe-metrics, session POST/DELETE, heartbeats if ever included).

#### 189. [MEDIUM] `dashboard/src/api/routes.js:756` — Unvalidated numeric query params: /api/analytics?days=abc throws to a 500; /api/events?limit=abc bypasses the limit

*○ unverified* · category: robustness

parseInt of attacker-controlled query strings is never NaN-checked. /api/analytics?days=abc yields days=NaN → `new Date(now.getTime() - NaN)` → Invalid Date → `from.toISOString()` throws RangeError → 500 'Internal server error' on every such request (also poisons cacheKey 'analytics-cache-NaNd'). /api/events?limit=abc yields slice(NaN) → slice(0) → returns the ENTIRE 1000-event ring instead of the default 50, defeating the limit. /api/search limit=abc returns Math.min(NaN,50)=NaN → slice(0,NaN) → always-empty results.

```
const days = Math.min(parseInt(url.searchParams.get("days") || "7"), 90);
...
const from = new Date(now.getTime() - days * 86400000);
```

**Proposed solution:** Clamp every parsed query number with a helper: `const n = parseInt(v, 10); return Number.isFinite(n) ? Math.min(Math.max(n, min), max) : fallback;` and apply to days/limit in /api/analytics, /api/events, /api/search.

#### 190. [LOW] `dashboard/src/api/routes.js:817` — /api/analytics never checks cfResp.ok — upstream Cloudflare GraphQL outage is misreported as client 400 'Invalid JSON'

*○ unverified* · category: robustness

The fetch to api.cloudflare.com goes straight to `await cfResp.json()` with no res.ok check and no local try/catch. If CF returns an HTML 5xx error page, .json() throws SyntaxError, which index.js's global catch (line 447) maps to status 400 / 'Invalid JSON' — labeling an upstream server outage as a malformed client request, which makes the failure hard to diagnose from the dashboard side.

```
const cfData = await cfResp.json();  // no cfResp.ok check; index.js: const status = err instanceof SyntaxError ? 400 : 500;
```

**Proposed solution:** Check `if (!cfResp.ok) return Response.json({ error: 'CF analytics upstream ' + cfResp.status }, { status: 502, ... })` and wrap .json() in a local try returning 502.

#### 191. [LOW] `dashboard/src/api/routes.js:163` — Off-by-one in '[hypothesis]' prefix stripping eats the first message character when no space follows the tag

*○ unverified* · category: correctness

'[hypothesis]' is 12 characters, but the promotion code slices at 13. It works only because emitters happen to put a space after the tag; an emit of '[hypothesis]text' is stored as 'ext' — silent corruption of the first character of the hypothesis message in the live feed.

```
event.message = event.message.slice(13).trimStart();
```

**Proposed solution:** Use `event.message.slice('[hypothesis]'.length).trimStart()` (i.e. slice(12)); the existing trimStart already handles the optional space.

#### 192. [LOW] `tests/dashboard-mobile-audit.js:63` — Mobile-audit DEFAULT_ROUTES still includes retired routes (/paradigm, /learn, /text) that the Worker now 404s

*○ unverified* · category: dead-code

The SPA_ROUTES allowlist in dashboard/src/index.js (lines 420–425) no longer contains /paradigm, /learn, or /text (retired in s579), so the Worker returns a plain 'Not found' for them. The mobile audit still drives all three at 4 widths each, producing 12 guaranteed BLANK results per run — noise that wastes ~1–2 minutes and trains readers to ignore BLANK flags, which is exactly the flag that should signal a real regression.

```
'/paradigm',         // Trust pyramid / validation / coverage
  '/learn',            // Diagrams + educational content
... '/text',             // Plain-text mode
```

**Proposed solution:** Remove the three retired routes from DEFAULT_ROUTES (or derive the list from index.js SPA_ROUTES so the two cannot drift again).

#### 193. [LOW] `dashboard/src/api/routes.js:539` — /api/sessions KV list has no cursor pagination — silently truncates at 1000 sessions

*○ unverified* · category: robustness

env.PHYSPROOF.list({prefix:'session:'}) returns at most 1000 keys and the code never checks list_complete or follows the cursor. The inline comment says '~500 sessions, so a single page suffices for now', but the project is at 613+ sessions and growing by several per day under the autonomous loop; when the count crosses 1000 the journal index will silently drop entries with no error.

```
const listed = await env.PHYSPROOF.list({ prefix: "session:" });  // comment: "the project has ~500 sessions, so a single page suffices for now"
```

**Proposed solution:** Loop on `listed.cursor` until `list_complete` is true, concatenating keys; it is a 3-line while loop and removes the time bomb.

#### 194. [LOW] `dashboard/src/api/cors.js:16` — SYNC_KEY auth uses non-constant-time string comparison

*○ unverified* · category: security

checkAuth compares the X-Sync-Key header to the secret with `!==`, a short-circuit comparison whose timing leaks prefix-match length. All write endpoints (sync, event, session, reports, heartbeats) gate on this. Practical exploitability over Cloudflare's edge jitter is low, but the fix is one line and this is the project's only write credential.

```
if (key !== env.SYNC_KEY) {
    return Response.json({ error: "unauthorized" }, { status: 401, headers: corsHeaders });
```

**Proposed solution:** Compare fixed-length digests instead: hash both values (e.g. SHA-256 via crypto.subtle) and compare the digests, or use a constant-time byte comparison.

#### 195. [LOW] `dashboard/src/index.js:95` — /og-image.png serves SVG content — major social crawlers do not render SVG og:images

*○ unverified* · category: correctness

The route is named .png and is presumably referenced from og:image/twitter:image meta tags, but the response body is SVG with Content-Type image/svg+xml. Twitter/X, Facebook, and most link-preview crawlers reject SVG images, so social previews silently show no image — the dynamic done/open stats the route was built to display never reach the audience it targets.

```
return new Response(ogSvg, {
          headers: withSecurityHeaders({
            "Content-Type": "image/svg+xml; charset=utf-8",
```

**Proposed solution:** Render a real PNG (e.g. via workers-og / resvg-wasm) or pre-generate a static PNG at deploy time and serve that, keeping the SVG route for in-app use.

#### 196. [LOW] `dashboard/src/api/routes.js:114` — Hardcoded dead field totalSessionProven: 0 in /api/state

*○ unverified* · category: dead-code

/api/state always returns totalSessionProven: 0; no file under dashboard/src references the field (grep over the tree, including shell.js, returns only this definition). It is either dead weight or, worse, a trap for a future consumer that would display a perpetually-zero 'proven' total on a project whose headline metric is 812 done.

```
totalSessionProven: 0,
```

**Proposed solution:** Delete the field, or compute it from the sessions blob (sum of sorrys_proved) if it is meant to be real.

#### 197. [LOW] `dashboard/src/api/routes.js:59` — In-memory rate limiter is per-isolate — the 120/min cap is not actually enforced globally

*○ unverified* · category: robustness

_rateBuckets is a module-level Map in a Cloudflare Worker. Each isolate (per PoP, and multiple per PoP under load) gets its own Map, so the documented 120 req/min/endpoint cap multiplies by isolate count and resets on eviction. Anyone with the sync key (or an attacker hammering unauth'd endpoints to provoke 429s) is bounded far more loosely than the comment claims; KV write quotas are the real backstop.

```
// Simple in-memory rate limiter: 120 requests per minute per endpoint.
var _rateBuckets = new Map();
```

**Proposed solution:** Either accept and document the per-isolate semantics in the comment, or move limiting to a Durable Object / KV timestamp like api/data.js does for refresh.

#### 198. [LOW] `dashboard/src/api/data.js:84` — Unauthenticated /api/data/:dataset/refresh rate limit is TOCTOU-racy — recordRefresh runs after a multi-second fetch

*○ unverified* · category: robustness

The refresh endpoint requires no auth, and its 1-per-minute KV rate limit checks the timestamp before resolveData() but only records it after the upstream fetch completes — fetchPDG alone takes 3+ seconds (6 serialized requests with 600ms delays). Concurrent unauthenticated POSTs within that window all pass checkRateLimit and each fires a full upstream fetch burst at pdgapi.lbl.gov / NIST, defeating the rate-limit-protection design note D-09.

```
var rateCheck = await checkRateLimit(env, dataset);
... var result = await resolveData(env, dataset, true);
      await recordRefresh(env, dataset);
```

**Proposed solution:** Record the refresh timestamp immediately after the rate check passes (before resolveData), and optionally clear it on failure; or auth-gate the refresh route.

#### 199. [LOW] `dashboard/src/api/routes.js:597` — DELETE /api/session/:id returns 404 even when it just deleted the per-key entry

*○ unverified* · category: correctness

When the session id is absent from the legacy blob but exists as a per-key 'session:<id>' entry, the handler deletes that entry and then returns 404 'Session not found'. A cleanup script checking the status code will conclude the delete failed (and possibly retry or alert) when it actually succeeded.

```
if (filtered.length === before) {
          // Not in the blob, but it may still exist as a per-key entry — delete
          await env.PHYSPROOF.delete("session:" + sid);
          return new Response(JSON.stringify({ ok: false, error: "Session not found" }), { status: 404, ...
```

**Proposed solution:** Read the per-key entry first; if it existed, delete it and return ok:true with removed:1; return 404 only when neither store contained the id.


### Dashboard — shell.js (lines 1–9600)

#### 200. [MEDIUM] `dashboard/src/html/shell.js:5035` — inlineMd() linkifies arbitrary URL schemes (javascript:) where renderInline() does not

*○ unverified* · category: security

renderMd's inline link parser builds an anchor from any markdown link URL with no scheme allow-list: `<a href="' + url + '"...>`. The sibling helper renderInline() (line 2086) explicitly guards `if (url.indexOf('http') !== 0)` and refuses to linkify non-http URLs, but inlineMd has no such guard. renderMd is fed journal markdown, heartbeat body_md, README, CLAUDE.md and docs (all rendered via innerHTML). A `[x](javascript:...)` link therefore becomes a clickable javascript: anchor. Content is project-authored so exploitability is low, but the inconsistency is a latent XSS surface and contradicts the guard the project already applies one screen away.

```
out += '<a href="' + url + '" style="color:var(--amber);text-decoration:underline" target="_blank" rel="noopener noreferrer">' + text + '</a>';
```

**Proposed solution:** Mirror renderInline's guard in inlineMd: before emitting the anchor, require url to start with 'http', '/', '#' or 'mailto:' and otherwise render the raw text (or strip the link). Centralize the scheme check so both parsers share it.

#### 201. [MEDIUM] `dashboard/src/html/shell.js:1399` — Pillar awareness narrative calls physproof_isAware an 'axiom-discharged capstone' — contradicts CLAUDE.md (genuine since s340)

*○ unverified* · category: honesty

The pillar-narrative string for the bootstrap/awareness pillar describes physproof_isAware as a 'four-condition predicate, axiom-discharged capstone'. Per CLAUDE.md's AWARENESS Capstone section, physproof_isAware has been GENUINE since session 340 — the four instance-specific axioms were retired to theorems and its body is the conjunction of four A1–A4 theorems with no axiom dependency. Labeling it 'axiom-discharged' in the live dashboard understates the project's own honest-count result and is exactly the kind of stale honesty-accounting claim the project treats as a defect. (A related Phase-9 narrative at line 1242 correctly frames the capstone, making the line-1399 wording an outlier.)

```
axiom-discharged capstone, honest \`_unconditional\` companion
```

**Proposed solution:** Update the line-1399 narrative to match CLAUDE.md: e.g. 'genuine four-condition capstone (the four A1–A4 axioms retired to theorems in s314/s340), with an honest _unconditional companion'. Cross-check against the s340 capstone status before any future edit.

#### 202. [LOW] `dashboard/src/html/shell.js:5033` — loadDoc onclick interpolates unescaped docName into a single-quoted inline handler

*○ unverified* · category: robustness

For markdown links pointing at docs/*.md, inlineMd emits an inline handler `onclick="loadDoc(&apos;DOCNAME&apos;,this);..."` where DOCNAME is the link URL substring after esc(). esc() escapes quotes/angle brackets but NOT a literal apostrophe-as-text vs the &apos; entity boundary, and does not escape backslashes; a doc path containing an apostrophe or unusual character would break the &apos;-delimited argument and the surrounding double-quoted attribute, producing a non-functional or malformed handler. Project docs have safe names today so this is latent, but it is the exact apostrophe-in-inline-handler trap the codebase documents elsewhere.

```
out += '<a href="#" onclick="loadDoc(&apos;' + docName + '&apos;,this);return false" ...>' + text + '</a>';
```

**Proposed solution:** Route doc links through the existing event-delegation path (a data-attribute + initLinkDelegation handler) instead of an inline onclick, or hard-restrict docName to [A-Za-z0-9_-] before interpolation.

#### 203. [LOW] `dashboard/src/html/shell.js:2154` — Journal lazy-load catch handler leaves data-lazy set, causing repeated refetch on every expand

*○ unverified* · category: performance

In renderLazyJournalContent, the network-error catch branch writes a 'Failed to load journal.' message but does NOT call contentEl.removeAttribute('data-lazy') (the success and not-found branches both do). Because toggleJournal re-invokes renderLazyJournalContent whenever the entry is opened and the function early-returns unless data-lazy is set, a journal whose fetch failed will re-fire a /api/session/:id request every single time the user collapses and re-expands it. Minor wasted requests, not a correctness bug, but an unbounded-on-interaction refetch the other two branches avoid.

```
.catch(function() {
      contentEl.innerHTML = '<div ...>Failed to load journal.</div>';
    });
```

**Proposed solution:** Add contentEl.removeAttribute('data-lazy') inside the .catch (matching the not-found branch), or keep it set deliberately but gate refetch with a per-key failure flag so a failed entry retries at most once.

#### 204. [LOW] `dashboard/src/html/shell.js:3558` — Kolmogorov drilldown injects module names into HTML without esc()

*○ unverified* · category: consistency

The kolmogorov stat modal builds drilldown rows with `primary: '<code>' + (m.name||'?').split('.').slice(-1)[0] + '</code>'` and `secondary: m.density + ' B/decl ...'` using raw concatenation, no esc(). Nearly every other row-builder in this file (e.g. spectral hubs, validation rows, the work queue) passes data through esc(). m.name comes from compute-universe-metrics.py (Lean module paths, currently safe characters), so this is not currently exploitable, but it is an unescaped innerHTML sink fed from a JSON data file and breaks the file's own escaping convention. The same pattern recurs in the spectral/entropy hub phrases (e.g. line 3168 `'<code>' + h0.id + '</code>'`).

```
primary: '<code>' + (m.name || '?').split('.').slice(-1)[0] + '</code>', secondary: m.density + ' B/decl &middot; ' + (m.declarations || '?') + ' decls'
```

**Proposed solution:** Wrap m.name (and the spectral hub ids h0.id/h1.id at lines 3168/3185/3208) in esc() before concatenation, consistent with the rest of the file.

#### 205. [LOW] `dashboard/src/html/shell.js:1846` — _computeGraphDerivedScalars sets trust_max via an acknowledged placeholder that miscolors the Trust lens

*○ unverified* · category: correctness

The graph 'Trust' color lens reads node.trust_max (0=pristine,1=mathlib-debt,2=physics-axiom,3=open-sorry). _computeGraphDerivedScalars assigns trust_max with an in-code 'placeholder' that only checks axiom_count>0 (→2) or sorry>0 (→3) else 0, with a comment admitting 'A full implementation would walk axiom-stratification.json's transitive closure.' Until /api/intelligence arrives and _mergeIntelTrustIntoNodes overwrites it, every clean-but-mathlib-debt node is painted as pristine (bucket 0) and nothing ever lands in bucket 1 from this path, so the Trust lens shows a coarser, optimistic picture on cold load. Self-acknowledged tech debt, but it produces a visibly wrong color mode before intel data loads.

```
// Trust max: placeholder — set to 1 for nodes with axioms, 0 otherwise.
  // A full implementation would walk axiom-stratification.json's transitive closure.
```

**Proposed solution:** Either defer the Trust lens until intelData is present (gray nodes when trust_level is unknown) or seed trust_max from a shipped stratification summary so the cold-load coloring is not systematically optimistic.

#### 206. [LOW] `dashboard/src/html/shell.js:3908` — Trust-weighted glance mutates intelData via assignment-in-expression side effect

*○ unverified* · category: dead-code

In the proof-kind modal, `var twRatio = twData.trust_weighted_ratio = twData.trust_ratio || 0;` writes a new field back onto the live intelData.trust_weighted object as a side effect of computing a local. The assignment target trust_weighted_ratio is never read anywhere else (the code consistently uses trust_ratio), so the mutation is dead but it silently rewrites cached API data, which is surprising and can confuse anything that later re-reads twData expecting the server shape. Harmless today but a latent foot-gun.

```
var twRatio = twData.trust_weighted_ratio = twData.trust_ratio || 0;
```

**Proposed solution:** Make it a plain local: `var twRatio = twData.trust_ratio || 0;` and drop the write-back to twData.


### Dashboard — shell.js (lines 9600–end)

#### 207. [HIGH] `dashboard/src/html/shell.js:17993` — Transient fetch failure permanently replaces the whole dashboard with an error card (no recovery on next successful poll)

*✓ confirmed (high)* · category: robustness

fetchData() is the 5s/30s poll loop. Its catch block (after 2 retries ~1s apart) overwrites #content with an error panel even when appData exists and a view is already rendered. On the NEXT successful poll, the early-return guard at line 17831 ('Skip full re-render if only sysmetrics/gauges changed') returns without calling renderCurrentView() whenever lastSync/events/sessions are unchanged, so the error card stays on screen indefinitely on an idle server. A single network blip (laptop sleep/wake, mobile handoff, deploy 500s) blanks the live dashboard until server-side data happens to change.

```
console.error('fetchData error:', err);
    document.getElementById('content').innerHTML =
      '<div class="state-error" ...'  // and at 17831: if (appData && !syncChanged && !eventsChanged && !sessionsChanged) { ... return; }
```

**Proposed solution:** Only replace #content with the error panel when !appData (first load). For poll-time failures, show a non-destructive stale-data indicator. Additionally, track that the content was replaced by an error and force renderCurrentView() on the next successful fetch instead of taking the early-return path.

**Verifier note:** Verified: the catch at 17993 unconditionally replaces #content (no !appData guard, appData not cleared), and the next successful poll early-returns at 17831 without renderCurrentView() when lastSync/events/sessions are unchanged, so the error card persists on an idle server; widget in-place patches can't reattach (anchors destroyed) and the visibilitychange handler at 18790 fires fetchData immediately on tab wake — exactly when the network is often still down — making the trigger common. Recovery exists only via server data change, view switch, or the manual Retry button.

#### 208. [MEDIUM] `dashboard/src/html/shell.js:16441` — Cooked template-literal regex kills renderErrorBars: '\\d'/'\\s' become 'd'/'s', so the measurement parser never matches and the error-bar chart is permanently dead

*✓ confirmed (high)* · category: correctness *(severity revised high→medium by verifier)*

This code lives inside the HTML_BODY template literal (lines 44-19125), where single-backslash sequences are cooked at template evaluation. The built artifact dist/index.js literally contains 'valueRe = /^([d.]+)s*[\xB1\xB1+-/]+s*([d.]+)/'. '[d.]+' cannot match '1.710', so numericData is always empty, renderErrorBars returns at line 16456, and the experiment-stage error-bar visualization never renders (updateNarrativeGraphic at 16954 silently falls back to a bare 'evidence items' count card). The project knows this trap class — comments at 12424 and 12634 document it — but this instance regressed.

```
var valueRe = /^([\d.]+)\s*[±\xb1\+\-\/]+\s*([\d.]+)/;  // dist/index.js: valueRe = /^([d.]+)s*[\xB1\xB1+-/]+s*([d.]+)/
```

**Proposed solution:** Double-escape the classes so they survive cooking: /^([\\d.]+)\\s*[\\u00b1+\\-\\/]+\\s*([\\d.]+)/, or follow the project's own literal-char-class idiom (e.g. [0-9.] and ' *') as done at line 12639.

**Verifier note:** Verified: line 16441 is inside the HTML_BODY template literal (backticks at lines 44/19126), and dist/index.js literally contains the cooked regex /^([d.]+)s*[\xB1\xB1+-/]+s*([d.]+)/ which cannot match any NARRATIVE_CLAIMS evidence value ('1.710 ± 0.050 GeV' etc.), so renderErrorBars always bails at 16456 and the caller at 16954 falls back to the count card; project comments at 12425/12635 confirm this is a regression of a known trap class. Downgraded one level because the designed non-numeric fallback renders a coherent 'N evidence items' card — one visualization is dead but nothing is broken-looking and there is no data/honesty impact.

#### 209. [MEDIUM] `dashboard/src/html/shell.js:16323` — Cooked regex makes the subgraph click-to-GitHub handler dead for essentially all Lean files

*○ unverified* · category: correctness

Inside the HTML_BODY template literal, /^[\\w\\/.\\-]+\\.lean$/ cooks to /^[w/.-]+.lean$/ (confirmed verbatim in dist/index.js). A real file like 'Foundations/Awareness/Core.lean' contains letters outside [w/.-], so the test fails and window.open never fires. The 'Click to open source on GitHub' feature on narrative subgraph nodes is silently dead.

```
if (/^[\w\/.\-]+\.lean$/.test(d.file)) window.open('https://github.com/mischa-robots/PhysProof/blob/main/PhysProof/' + d.file, ...)  // dist: ^[w/.-]+.lean$
```

**Proposed solution:** Use double backslashes (/^[\\w\\/.\\-]+\\.lean$/) like the correct idiom at line 17691, or a literal class such as /^[A-Za-z0-9_/.-]+[.]lean$/ which needs no escapes.

#### 210. [MEDIUM] `dashboard/src/html/shell.js:10321` — Reference dedup normalizer _refKey is broken by cooked escapes: \\b becomes a literal backspace char, \\d becomes 'd', \\s becomes 's'

*○ unverified* · category: correctness

In _refKey, the split on author-prefix delimiters cooks to /[,;]|\bvol\b|...|\b(?:19|20)d{2}\b/ where \\b is a real backspace escape that survives into the served regex as a literal U+0008 — 'vol'/'thm'/year alternatives can never match. The follow-up line cooks to .replace(/[^a-zs&]/g,'') (strips spaces, confirmed in dist as 'a-zs&]/g') and .replace(/s+/g,' ') (replaces runs of the letter 's' with spaces). Dedup keys are garbled ('thomson scattering' -> 'thom on cattering'), so the documented fuzzy dedup ('Reed & Simon Vol I' vs 'Reed & Simon, Methods...') fails and node detail panels can list duplicate references / fail to merge REFERENCES-block enrichment.

```
k = k.split(/[,;]|\bvol\b|\bch\.|\bthm\b|\btheorem\b|\bprop\b|\b(?:19|20)\d{2}\b/)[0];
    k = k.replace(/[^a-z\s&]/g, '').replace(/\s+/g, ' ').trim();
```

**Proposed solution:** Double-escape all classes (\\\\b, \\\\d, \\\\s) or rewrite with literal character classes and indexOf-based splitting (the file already prefers 'no regex' parsing in _renderRefLink directly below).

#### 211. [MEDIUM] `dashboard/src/html/shell.js:17426` — buildCrossReferences strips the letter 's' instead of whitespace, so direct physproofRef matches fail for any module name containing 's'

*○ unverified* · category: correctness

var sourceKey = ev.source.replace(/\\s/g, '') cooks to replace(/s/g,'') (confirmed in dist/index.js). All 's' characters are removed from the evidence source while whitespace is kept, so sourceKey.indexOf(ref) can never succeed when the physproofRef (e.g. anything under 'Foundations.' or 'Physics.') contains an 's'. The Cross-References panel silently degrades to the generic domain-map fallback instead of the intended direct evidence-to-module links.

```
var sourceKey = ev.source.replace(/\s/g, '');  // dist: replace(/s/g, '')
```

**Proposed solution:** Use replace(/\\\\s/g, '') (double-escaped) or the survivable literal form .split(' ').join('') to remove whitespace.

#### 212. [MEDIUM] `dashboard/src/html/shell.js:13609` — renderBurndownModal / renderCalibrationModal / renderStrategyModal are dead code with no callers, and two contain data-schema bugs that would crash or render garbage if wired up

*○ unverified* · category: dead-code

grep across all of dashboard/src finds zero call sites for these three functions, while their modal shells (#burndown-modal, #calibration-modal, #strategy-modal at lines 216-236) exist and would show 'Loading...' forever if opened. Latent bugs inside: (a) renderCalibrationModal line 13618 does (s.attempts || []).length but .sorry-db stores attempts as an int for all 831 sorrys (verified), so actual difficulty is always 1; (b) its DIFF_MAP keys are uppercase ('TRIVIAL') while db difficulties are lowercase ('trivial'), so predicted is always the fallback 3 — every point collapses to (3,1) and the 'calibration accuracy' metric is meaningless; (c) renderStrategyModal line 13677 does (s.attempts || []).forEach which throws TypeError on the first sorry with attempts>0 since ints have no forEach.

```
var attempts = (s.attempts || []).length || 1;  // s.attempts is an int in .sorry-db
  var DIFF_MAP = { TRIVIAL: 1, EASY: 2, ... }  // db has 'trivial', 'easy'
  (s.attempts || []).forEach(function(a) {
```

**Proposed solution:** Either delete the three functions plus their modal shells, or wire them to a trigger and fix the schema bugs: use (s.attempt_history || []) for per-attempt records and DIFF_MAP[(s.difficulty||'').toUpperCase()].

#### 213. [MEDIUM] `dashboard/src/html/shell.js:15582` — Live-validation rows inject unescaped symbol/value/unit from external API data into innerHTML

*○ unverified* · category: security

renderLiveValidationResults builds valueStr from m.symbol, m.value and m.unit and concatenates it into the innerHTML string without esc(), unlike the adjacent m.name and m.details which are escaped. These measurement entries come from live /api/data responses (resp.data.entries at 15493), which proxy and KV-cache third-party upstreams (PDG/CODATA/HEPdata). A malicious or compromised upstream payload with HTML in symbol/unit would execute in every viewer's browser when they click 'Fetch Latest'.

```
valueStr = m.symbol + ' = ' + m.value; ... if (m.unit) valueStr += ' ' + m.unit;
  html += '<div class="live-validation-measurement">' + (valueStr || esc(m.name)) + '</div>'
```

**Proposed solution:** Wrap the interpolation: '<div class="live-validation-measurement">' + (valueStr ? esc(valueStr) : esc(m.name)) + '</div>'.

#### 214. [MEDIUM] `dashboard/src/html/shell.js:13232` — ppSanitizeSvg fallback when DOMPurify is unavailable only neuters on*= attributes; <script>, javascript: hrefs and foreignObject pass through to innerHTML

*○ unverified* · category: security

DOMPurify is loaded with defer from a third-party CDN (line 36). If the CDN is blocked/fails, or feed/heartbeat data renders before the deferred script executes, ppSanitizeSvg falls back to a regex that only rewrites inline event-handler attributes. SVG strings arriving from /api/heartbeats, journal entries, and live-feed event messages (formatEventMessage line 12651 routes raw '<svg' message content through this function) would then be injected with <script> elements, javascript: xlink:hrefs, or <foreignObject> HTML intact.

```
return (typeof DOMPurify !== 'undefined')
    ? DOMPurify.sanitize(svg, { USE_PROFILES: { svg: true, svgFilters: true }, ADD_ATTR: ['style'] })
    : svg.replace(/on[a-z]+ *=/gi, 'data-blocked=');
```

**Proposed solution:** Make the fallback fail closed: when DOMPurify is absent, also strip <script|foreignObject|iframe> blocks and href/xlink:href values not matching ^(#|https?:), or render the SVG as escaped text with a 'sanitizer unavailable' note and re-render once DOMPurify loads.

#### 215. [MEDIUM] `dashboard/src/html/shell.js:17701` — #node: permalink handler assigns selectedNode the id string instead of the node object, breaking the inspect panel it is meant to open

*○ unverified* · category: correctness

Every other assignment in the file stores the node object (e.g. focusNode line 11134: selectedNode = target; NODE_MAP[nodeId] at 6662/8741), and renderDetail() dereferences n.status/n.file/n.label directly (lines 9063-9067) with no string normalization. _tryOpenNodeFromHash sets selectedNode = found.id (a string), so opening a #node:DECL_NAME permalink renders a detail panel with undefined label/status/file and renderGraph gets selectedNode.id === undefined (no highlight). The session-253 permalink feature is broken end to end on desktop (only the mobile drawer at 6729 normalizes both shapes).

```
if (found) {
      selectedNode = found.id;
      ... renderDetail();
      renderGraph();
```

**Proposed solution:** Assign the object: selectedNode = found; (matching focusNode), and call syncAPP() afterwards for consistency.

#### 216. [LOW] `dashboard/src/html/shell.js:12692` — Hypothesis-event comment trim regex cooked: leading ' — ' separator is never stripped from feed comments

*○ unverified* · category: correctness

In formatEventMessage's hypothesis branch, .replace(/^\\s*\\u2014\\s*/, '') cooks to /^s*\\u2014s*/ (dist/index.js shows exactly 'replace(/^s*\\u2014s*/,...)'). Because the input after the closing quote starts with a space (' — comment'), the anchored regex never matches, so every hypothesis card displays a stray '— ' prefix; worse, a comment that did start with the em-dash followed by 's...' would have those letters eaten. Ironically the in-function comment at line 12634 documents this exact stripping trap.

```
comment = rest.substring(end + 1).replace(/^\s*—\s*/, '');  // dist: replace(/^s*—s*/, '')
```

**Proposed solution:** Use /^ *\\u2014 */ (literal-space class, per the in-file convention at 12639) or double-escape \\\\s.

#### 217. [LOW] `dashboard/src/html/shell.js:13310` — fetchHeartbeats error path strands the panel on 'Loading heartbeats...' and never surfaces failure

*○ unverified* · category: robustness

On fetch/JSON failure the catch only resets heartbeatsLoading and never invokes cb, so hydrateHeartbeatsPanel is never called and the skeleton's 'Loading heartbeats...' placeholder persists until some later render happens to retry. There is also no r.ok check, so a 500 with an HTML body falls into the same silent path. Same pattern affects loadHeartbeatsIntoNature.

```
.catch(function(){ heartbeatsLoading = false; });
```

**Proposed solution:** In the catch, invoke cb with the stale cache if present, else render an inline 'failed to load — retrying' state in #hb-scroll; add an r.ok check before r.json().

#### 218. [LOW] `dashboard/src/html/shell.js:12748` — Gauge bar element id built with cooked /s/g — removes letter 's' and keeps whitespace; works today only because the single label '5-hour' contains neither

*○ unverified* · category: robustness

renderInlineLimit builds id="bar-..." via esc(label).replace(/\\s/g,'').toLowerCase(), which cooks to replace(/s/g,'') in the served JS (confirmed in dist). updateGaugeAgeLabels hard-codes the lookup '#bar-5-hour' (line 12874/12876), which currently matches only because '5-hour' has no spaces or 's'. Any future label containing whitespace or 's' (e.g. '5h session') silently produces a mismatched/space-containing id and the in-place gauge patching stops finding the bar.

```
id="bar-' + esc(label).replace(/\s/g,'').toLowerCase() + '"
```

**Proposed solution:** Use the survivable form .split(' ').join('') (or double-escape \\\\s), and derive the updateGaugeAgeLabels selector from the same helper instead of a hard-coded string.


### Security pass

#### 219. [MEDIUM] `scripts/deploy-dashboard.sh:352` — Deploy-time doc sync writes to dead KV keys (doc:NAME) that the worker never reads (doc-name)

*○ unverified* · category: correctness

deploy-dashboard.sh syncs reference docs to KV under keys like 'doc:ARCHITECTURE', but the worker's /api/doc handler reads 'doc-' + name.toLowerCase() (routes.js:704), which is only ever written by the /api/sync handler (routes.js:449) fed by push-dashboard.sh. The deploy-time sync is therefore a complete no-op for the live site while printing 'Reference docs synced', and it accumulates orphaned doc: keys in KV. The deploy list also omits BRIEFING-SYSTEM and FRONTIER-RESEARCH which /api/doc allowlists, confirming this block is stale legacy code.

```
kv_put_file "doc:${doc}" "$PROJECT_DIR/docs/${doc}.md"   (vs routes.js:704: const doc = await env.PHYSPROOF.get("doc-" + name.toLowerCase());)
```

**Proposed solution:** Change the key to match the worker's read path: kv_put_file "doc-$(echo "$doc" | tr 'A-Z' 'a-z')" ... and align the doc list with the /api/doc allowlist — or delete the block entirely since push-dashboard.sh already syncs docs via /api/sync.

#### 220. [MEDIUM] `scripts/push-dashboard.sh:250` — Invalid grep regex makes the dashboard's weak_axioms honesty stat permanently zero

*○ unverified* · category: honesty

The pattern '@[nolint.*barePropField' contains an unmatched '[' — GNU grep exits 2 with 'Unmatched [, [^, [:, [., or [=' and empty stdout (verified), so weak_axiom_count is silently computed as 0 on every push. The audit_db['auto_checks']['weak_axioms'] figure shipped to the public dashboard can therefore never report a nonzero count, no matter how many @[nolint barePropField] suppressions accumulate in the Lean sources. Current real count is ~0, so today's display happens to be right, but the detector is structurally broken — exactly the silent-failure class the project's honesty discipline targets.

```
['grep', '-rc', '@[nolint.*barePropField', 'PhysProof/', '--include=*.lean'],
```

**Proposed solution:** Escape the bracket: '@\[nolint.*barePropField' (or use a fixed string '-F' on 'nolint' plus a second filter), and have the except/empty-stdout path log a warning instead of defaulting to 0 so a failing detector is visible.

#### 221. [MEDIUM] `dashboard/src/api/data.js:93` — Unauthenticated POST /api/data/:dataset/refresh rate limit has a TOCTOU window — concurrent requests bypass the 1/min cap and amplify to upstream APIs

*○ unverified* · category: security

The refresh endpoint requires no auth (by design, it backs the public Refresh button) and relies on a KV timestamp for its 1-per-minute limit. checkRateLimit reads the timestamp BEFORE the upstream fetch, but recordRefresh writes it only AFTER resolveData completes — for the PDG path that is ~4-13 s of serialized upstream fetches (6 requests with 600 ms delays). Any number of concurrent unauthenticated POSTs issued inside that window all pass the check, each triggering its own upstream fetch storm against pdgapi.lbl.gov / physics.nist.gov / hepdata.net plus KV writes. Abuse risks getting the Worker rate-limited or banned by those scientific APIs, breaking the live-data feature.

```
var result = await resolveData(env, dataset, true);
      await recordRefresh(env, dataset);
```

**Proposed solution:** Record the refresh timestamp BEFORE starting the upstream fetch (write-then-fetch), e.g. call recordRefresh immediately after checkRateLimit passes; optionally roll it back on failure or just accept a 1-minute lockout on failed refreshes.

#### 222. [LOW] `dashboard/src/api/routes.js:1000` — /api/reports, /api/diagrams and /api/annotations POSTs have no request-size cap, unlike every other write route

*○ unverified* · category: robustness

The hardening pass gave /api/sync (8 MB), /api/session (2 MB), /api/heartbeats (4 MiB), /api/event (100 KB), /api/universe-metrics (512 KB) and /api/search-index (10 MB) explicit 413 checks, but /api/reports, /api/diagrams and /api/annotations buffer request.text()/request.json() with no length check. An (authenticated) oversized push loads the whole body into Worker memory and then fails deep in the KV put (25 MB value limit) as a generic 500 instead of a clear 413, and a single report.markdown larger than 25 MB poisons the loop that writes per-report keys.

```
var reportsRawBody;
        try { reportsRawBody = await request.text(); } catch (e) {
```

**Proposed solution:** Add the same pattern used by the sibling routes: if (rawBody.length > N) return 413, with N sized to each payload (e.g. 8 MB for reports, 4 MB for diagrams, 2 MB for annotations).

#### 223. [LOW] `dashboard/src/api/routes.js:794` — Unauthenticated /api/analytics?days=<non-numeric> throws RangeError (NaN date) and returns 500

*○ unverified* · category: robustness

days is computed as Math.min(parseInt(param), 90); a non-numeric value yields NaN, which survives the Math.min and produces from = new Date(NaN). Execution reaches from.toISOString() in the GraphQL filter (line 845), which throws RangeError: Invalid time value — caught by the index.js top-level handler as a generic 500. Negative values (?days=-5) similarly produce a from-date in the future and a nonsensical query. The endpoint is unauthenticated, so any visitor can trigger the 500 path.

```
const days = Math.min(parseInt(url.searchParams.get("days") || "7"), 90);
```

**Proposed solution:** Clamp and validate: const n = parseInt(...); const days = Number.isFinite(n) ? Math.min(Math.max(n, 1), 90) : 7;

#### 224. [LOW] `scripts/emit.sh:72` — Unanchored grep when loading .env can produce a multi-line/wrong DASH_URL and silently kill all emissions

*○ unverified* · category: robustness

emit.sh loads credentials with grep PHYSPROOF_DASH_URL .env (no ^ anchor, no = suffix), so a commented-out line (# PHYSPROOF_DASH_URL=old) or any other line mentioning the name matches too; multiple matches yield a newline-joined value that fails the https:// case guard or breaks the curl URL, after which every event is silently queued forever (exit 0). The sibling scripts sync-nature.sh and sync-heartbeats.sh already use the anchored form grep -E '^PHYSPROOF_(DASH_URL|SYNC_KEY)=' — the two loaders have drifted.

```
PHYSPROOF_DASH_URL="${PHYSPROOF_DASH_URL:-$(grep PHYSPROOF_DASH_URL "$PROJECT_DIR/.env" 2>/dev/null | cut -d= -f2-)}"
```

**Proposed solution:** Anchor both lookups as in sync-nature.sh: grep -E '^PHYSPROOF_DASH_URL=' ... | head -1 | cut -d= -f2- (same for SYNC_KEY).

#### 225. [LOW] `scripts/deploy-dashboard.sh:378` — Paper paths from .papers-db are interpolated into python3 -c source — same injection class the 2026-06-10 audit fixed in push-inverter.sh

*○ unverified* · category: security

$paper_path (a key read from .papers-db) is spliced directly into Python source inside double quotes: .get('$paper_path',{}). A path containing a single quote breaks the script, and a crafted key would execute arbitrary Python during deploy. The data source is repo-local (generated by the papers exporter), so exploitation requires repo write access, but this is precisely the pattern the project's own prior audit remediated in push-inverter.sh ('Never interpolate them into Python source'), and it remains here in the deploy path.

```
html = db.get('files',{}).get('$paper_path',{}).get('paper','')
```

**Proposed solution:** Pass the path as an argument or environment variable: python3 -c "import json,sys; ...get(sys.argv[2],...)" "$PAPERS_DB" "$paper_path", keeping the -c source static.

#### 226. [LOW] `SECURITY-AUDIT.md:166` — SECURITY-AUDIT.md publishes the literal CF_ACCOUNT_TAG/CF_SITE_TAG values it elsewhere mandates be Worker secrets

*○ unverified* · category: consistency

The audit doc records (line 69, 132) that hardcoded fallback defaults for CF_ACCOUNT_TAG and CF_SITE_TAG were removed from routes.js and that the values must now live as Worker secrets — then section D1 pastes both actual values into the committed, public document as copy-paste commands. Either the values are public-safe (account tag equals the wrangler.toml account_id the same doc calls 'not a secret') and the secret-handling is theater, or they are sensitive and the doc leaks them. The stated security posture and the document contradict each other.

```
echo "0e9177e2217d7e43ef702b28ef906314" | npx wrangler secret put CF_ACCOUNT_TAG
echo "d57e276361b840ab9bb2ad1c453dc732" | npx wrangler secret put CF_SITE_TAG
```

**Proposed solution:** Replace the literal values with placeholders (<ACCOUNT_TAG from dash>, <SITE_TAG from Web Analytics>) — or explicitly document both values as non-secret and stop treating them as Worker secrets, so the doc and the posture agree.

#### 227. [LOW] `dashboard/src/api/cors.js:16` — SYNC_KEY checked with non-constant-time string comparison

*○ unverified* · category: security

checkAuth compares the attacker-supplied X-Sync-Key header to env.SYNC_KEY with plain !==, which short-circuits on the first differing character. This is the single auth gate for every write endpoint (/api/sync, /api/event, /api/heartbeats, /api/session DELETE, etc.). Network jitter across Cloudflare's edge makes practical timing extraction very hard, but a constant-time comparison is a one-line fix for the project's only credential check.

```
if (key !== env.SYNC_KEY) {
```

**Proposed solution:** Compare digests instead of raw strings, e.g. hash both values with crypto.subtle.digest (or use crypto.subtle.timingSafeEqual on equal-length encoded buffers) before comparing.


---

## Appendix A — killed findings (false positives)

- `scripts/session-loop.sh:498` — Autonomous loop ignores end-session.sh exit code — effort-audit and integrity gates silently bypassed
  - **Refutation (high):** Refuted by current code: both invocations are fail-closed — session-loop.sh:522 (`if ! bash scripts/end-session.sh --warm "$MSG"; then ... exit 1`) and :665 (final end, same guard), each with log_stop_reason and a loud banner, so loop_publish/next-session never run on a non-zero end; the quoted bare invocation matches a pre-2026-06-10-audit version that no longer exists.


## Appendix B — coverage notes per surface

What each finder fully read vs grep-swept vs skipped (honesty about audit depth):


**Lean — Awareness & Metatheory capstones**

> Fully read all 16 in-scope .lean files (5007 lines total): Awareness/{Core, PhysProof, Empirical, Independence, Separation, A4Invariance, FixedPoint} and Metatheory/{ChiangTest, RevElephantTaxonomy, AwarenessRevElephantBridge, HonestGaps, SheafOfSorries, CompressionIntelligence, VExpr, Soundness, Lean4LeanAdapter}. Cross-checked supporting definitions outside scope via grep (FinDist in InformationTheory/ShannonEntropy.lean; BenchmarkExperiment/EmpiricalBenchmark in Awareness/Core.lean) and verified none of the reported statement-level defects are tracked in .conditional-form-report.json, .audit-db, or .sorry-db (the five permanent sorrys are tracked there only as sorrys, not as vacuous/false statements). Provability/falsity claims were verified by hand-constructing elementary witness terms, not by running Lean (read-only audit, no lake build). Items deliberately NOT reported per project context: the intentional SheafOfSorries axioms themselves, documented permanent sorrys as such (only their statement vacuity/falsity is reported), opaque-Prop+named-axiom idiom in Lean4LeanAdapter, and the honestly-documented typeCheck stub. Minor overflow items left out under the cap: typeCheck_total is contentless (true of any Lean function) but self-documented; ModuleDAG.acyclic bans only self-loops (documented); Lean4Lean toolchain-version notes are stale (v4.29/v4.30-rc1 vs current 4.30); AwarenessRevElephantBridge NARRATIVE says '176-experiment benchmark' vs 184 elsewhere; ChiangTest evidentialLadder_corresponds_witnessDepth is decorative but self-flagged as a documentation-level analogy.


**Lean — Analysis (M–Z: spectral theory, functional integral)**

> Scope = 20 files (basenames M–Z) in PhysProof/Analysis/, ~20.3k lines. FULLY READ: UnboundedMultiplicationOnL2/SelfAdjoint/Spectrum (the recent s621–s644 spectral chapter — found clean and notably honest), Spectrum.lean, MassGapToyModel.lean, PositionOperatorSpectrum.lean, PerronFrobenius.lean, SchwartzSpace.lean, PVMMeasureIntegration.lean, PVMIntegrationAxiomAudit.lean. TARGETED-READ (axiom sites, main theorem statements, headers/guards): PVMBridge.lean (190–420, 1809–1866), SpectralTheorem.lean (170–240, 730–760, 1620–1690, 2595–2620, 2840–2940), StonesTheorem.lean (1300–1360, 2020–2280, decl list), ReflectionPositivity.lean (350–451), OperatorValuedDistribution.lean (100–310), SignedRiesz.lean (1125–1234 + decl list), Semigroup.lean (182–300 + decl list), TemperedDistribution.lean (360–400 + decl list), SpectralMeasure.lean (125–230, 820–860). GREP-SWEPT all 20 for sorry/axiom/True/trivial/exfalso/le_refl/rfl smells and checked findings against the baseline reports (.audit-db, .axiom-discharge-report.json — the critical PVMBridge axiom has zero hits there). SKIPPED deep proof bodies of: PVMIntegration.lean (4276 lines; axiom sites and comments only), most of SpectralTheorem/StonesTheorem/PVMBridge proof bulk, SignedRiesz 1–1100, Semigroup 300–1107, SpectralMeasure 230–820. Minor items deliberately not filed: unused-but-underscored hypotheses (essRange_gapSymbol _hΔ, perronFrobenius_gap _hcompact), growthBound's sInf-of-possibly-empty-set junk value, Spectrum.lean continuousSpectrum trichotomy being closure-dependent (documented via the hclosed hypothesis on spectrum_eq_union).


**Lean — Analysis (A–L)**

> Scope = 19 of 42 PhysProof/Analysis files (basenames A-L). Fully read: Basic.lean, Closure.lean, BoundedMultiplication.lean, DiagonalGapOnHilbertBasis.lean, HilbertSchmidt.lean (all content lines). Deep-read large sections: CorrelationDecay.lean (~70%: defs, both clustering theorems, converse proof, LSI section, guards), CourantFischerMinMax.lean (header, base case, le_top/step/composed theorems, guards), GaussianMeasure.lean (lines 380-840: placeholder_unconditional, structure, Cameron-Martin axiom/theorems, guards), Adjoint.lean (160-360: adjointDomain/adjoint/IsSelfAdjoint core), DiagonalOperatorSpectrum.lean (100-240), ContinuousMultiplicationOnL2.lean (140-240 + full declaration sweep), HilleYosida.lean (96-165, 415-490, 1500-1580, 2680-2845), AnalyticVector.lean (150-310 Nelson axiom + orbit defs, 6740-6870 Stone endgame capstones). Grep-swept only (sorry/axiom/vacuity/exfalso/rfl/unused-binder patterns, all clean): DiagonalOnHilbertBasis, DiagonalAdjointOnHilbertBasis, DiagonalEigenstatesOnHilbertBasis, DiagonalOperator.lean, DiagonalOperatorMaximal.lean, DiagonalSpectrumOnHilbertBasis.lean, plus the unread proof bodies of AnalyticVector (~6000 lines), HilleYosida (~2000 lines), CourantFischer (~800 lines). Cross-checked .conditional-form-report.json and .axiom-discharge-report.json to avoid re-reporting tracked patterns (cameron_martin_withDensity, diagOp_isEssSelfAdjoint/Nelson are already tracked; the logSobolev finding is NOT in the conditional-form report). The recent s588-s644 diagonal/multiplication spectral chapter is high quality — explicit HONESTY NOTEs, accurate scoping, no findings beyond what is reported. No genuine sorry tokens exist anywhere in scope.


**Lean — Physics (M–Z: QFT axioms, constructive QFT)**

> Scope = PhysProof/Physics/{QFT,Quantum} (29 files, ~22k LOC; the M-Z rule excludes Classical/CondensedMatter/Cosmology/GUT). FULLY READ: YangMills2D, LatticeLimit, BekensteinBound, plus the load-bearing tails/regions of Reconstruction (1830-1995), HaagKastler (1140-1333), CPTTheorem (1750-1860), WickRotation (100-369), LCQFT (340-450), RenormalizationGroup (270-420), ContinuumLimit (220-317), OsterwalderSchrader (640-811), SchrodingerEquation (230-455), ThermodynamicLimit (1260-1359), TransferMatrix (470-599), LatticeGaugeTheory (660-741), ClusterExpansion (700-785), WightmanAxioms (990-1064), BellTheorem (280-370), HarmonicOscillator (2020-2110, 2360-2440), ScalarField (225-270), FockSpace (1150-1210). GREP-SWEPT all 29 files for: trivial/True/exfalso/le_refl/rfl bodies, underscored-unused hypotheses, bare sorry terms, axiom declarations, trivially-satisfiable conclusions; cross-checked every candidate against .conditional-form-report.json (all absent = net-new). SKIPPED deep-read: FockSpace bulk (6664 lines), HarmonicOscillator bulk, PoincareGroup, HaagKastler 1-1100, CPTTheorem 1-1700, Reconstruction 1-1800, EpsteinGlaser, SymmetryRecovery, HilbertSpaceQM detail, FockSpaceContinuityHarness, TransferMatrixKernelAudit, JacobsonDerivation/WheelerDeWitt (skimmed declarations only; both look recently-audited and careful). NOT reported (project already knows / documented): hydrogen_hamiltonian_selfadjoint vacuous signature (s197 @audit tag), LatticeLimit gameable existential (exemplary s573/s579 self-flag), ContinuumLimit/LCQFT _unconditional companions (honest disclaimers), TransferMatrix Path-β axiom pair (disclosed), trivialOSTheory itself (intentional witness — the issue is only its undisclosed consumption, reported). Overflow beyond 14 findings: stale FockSpace docstring at 1180 describing a since-closed sorry; Reconstruction.lean:1981-1985 guard comment contradicting the active assert on the next line; massShell := Set.univ (judged defensible since parametrised by 3-momentum).


**Lean — Physics (A–L: classical, cosmology, GUT, condensed matter)**

> Scope: PhysProof/Physics/ paths starting A–L = Classical/ (5 files), CondensedMatter/ (4), Cosmology/CyclicUniverse/ (8), GUT/ (7); QFT/ and Quantum/ excluded (start with Q). Fully read: all 8 CyclicUniverse files, GUT/AnomalyCancellation, GUT/CouplingUnification, CondensedMatter/BlochTheory, CondensedMatter/CrystalLattice. Deep-read targeted sections: BandGap (outline + lines 736-984 incl. both capstone theorems), TightBinding (lines 1-300), Maxwell (lines 130-455: tensor, action, field-equation defs, 3+1 theorem), Hamiltonian (lines 396-535, 800-932), Noether (lines 30-160, 600-769), SymmetryBreaking (lines 600-730), Spin10Model (lines 220-304), StandardModelGroup (lines 370-492), GeorgiGlashow (lines 140-160, 550-580 + guard tail). Grep-swept only (not deep-read): Lagrangian, YangMillsClassical, PatiSalam, GeorgiGlashow embedding proofs (heavily session-audited per git history), remainder of BandGap (lines 1-735) and Hamiltonian/Maxwell middles. Checked baseline reports: baez_huerta_commutative and elitzur/fms circular-discharge patterns are already tracked in .axiom-discharge-report.json (not re-reported); the placeholder-axiom idiom (Elitzur/FMS/PatiSalamSpin, Spin10 axioms) respected as project convention. Overflow not reported (kept under cap): minor prose nits (BlochTheory 'ordered means bands do not cross', commensurable_imp_rational_ratios 'populated' docstring word with no such hypothesis, BB-capstone's constant 4th conjunct — documented in-file), and the BravaisLattice.position underscore-named used parameters style oddity.


**Lean — Foundations (non-capstone)**

> Scope: 66 .lean files under PhysProof/Foundations/ excluding Awareness/ and Metatheory/ (~39k LOC). FULLY READ (targeted sections after grep triage): MassGapAsImpossibility.lean (whole second half), MartinLofRandomness.lean (Parts III–IV), BornRuleFromBits.lean (tail half), Redundancy.lean (lines 280–510), SpectrumBroadcast.lean (370–480), NonlocalRealism.lean (95–222), CellularAutomata.lean (180–281), CausalSet.lean (tail), Task.lean (220–296), ImpossibilityTriangle.lean (240–338), FiniteDimSpectral.lean (axiom + Courant-Fischer sections 500–894), NeuralApproximation.lean (UAT sections 5560–5910), SourceCoding.lean (head, 1–145), KolmogorovComplexity.lean (230–300), GapCorrectness.lean (head, proof of gapDetectorUnary_correct, tail guards), ItFromBit.lean (header + declarations), Envariance.lean (640–740, 900–935), AlgorithmicProbability.lean (380–467), GapCorrectnessComputation.lean (1100–1180). GREP-SWEPT (all in-scope files): ': True', '∃ _, True', trivial, exfalso/absurd, '^axiom', real sorry tokens (zero live ones in scope), ':= rfl', le_refl, positivity/exp_pos conclusions, underscore-prefixed hypotheses, '0 <' literal conclusions. Cross-checked all candidates against the project's own .axiom-discharge-report.json (31 in-scope discharges already tracked — not re-reported) and .conditional-form-report.json (only universal_approximation_certified tracked in scope). SKIPPED deep interiors: TuringComplete.lean (4404 ln), NeuralGapDetection.lean, GapCorrectnessStructure/Native/ScanChecks/Frames interiors, Brainfuck/Compiler/Interpreter proof bodies, DensityOperator/Einselection proofs (spot-checked), Pregeometry placeholder modules (all baseline-tracked), Units/PhysicalConstants/Convention (skimmed; natural-units trivia not reported), Holography numeric modules (arithmetic spot-verified: 62.2² > 36²+29² correct), InformationThermodynamics (assert-guarded, axiom-discharge tracked), ConstructorTheory/InformationMedium, ComputableAnalysis ComputableReal/CertifiedApproximation/CybenkoLemma1/PredictionEquivalence, Probability infrastructure above line 450, QuantumInfoBridge. Overflow not hit: 13 findings ≤ cap; minor non-reported observations include stale 'Mathlib-debt axiom' comment calling multivariate_UAT_relu_mlp_certified an axiom (NeuralApproximation.lean:5806-5808, retired to theorem s345) and trivial positivity theorems on natural-unit constants (PhysicalConstants.lean:119 etc.), both judged below reporting threshold.


**Lean — Validation**

> Scope: all 67 .lean files under PhysProof/Validation/. Fully read (~22 files): Measurement, TestablePrediction, Consistency, Falsifiability, CrossValidation, MutationTest, DigitalTest, LandauerTest, GUTTest, BekensteinTest, GravitonDispersionTest, LorentzViolationGRBTest, GravEntanglementTest, CyclicUniverseTest, GravitationalWaveTest (tail), HBTCoherenceTest, HiggsTest, AwarenessTest, QuantumAlgorithmBenchmarksTest, UltimateLaptopTest, QuantumSpeedLimitTest, ClassicalAndPTATest, WBosonTest. Grep-swept all 67 for: trivial/rfl/le_refl/exfalso/sorry bodies, ': True'/'∃ _' vacuity, every theoreticalBound (all 110+ instances reviewed for direction/width/self-reference), every experimentName/value/uncertainty triple (~120 measurements sanity-checked against PDG/CODATA/published values from memory — Z/W/Higgs/tau/pion/kaon masses, alpha, Rydberg, G, CMB, H0, EHT, Immirzi, LQC, Lloyd, Egan-Lineweaver, NANOGrav, Cassini, Hulse-Taylor all check out), and pass:true YAML rows vs in-file consistency proofs. Checked baseline reports (.triage/.conditional-form/.axiom-discharge/.audit-db) — none carry these findings. Skipped deep reads (~30 formulaic files that swept clean): most ParticlePhysics (BellTest, CHSH, Neutrino, TopQuark, ElectronG-2, MuonG-2, LambShift, Glueball, QCD, CPViolation, AsymptoticFreedom, QuarkMass, ConstructiveQFT, SpectralTest), CondensedMatter (Josephson, Superconductor, CasimirQHE, Graphene, FQHE, Classics, Benchmarks), QuantumInfo (Teleportation, HOMDip, AharonovBohm, SuperDenseCoding body), QuantumGravity (MyrheimMeyer x2, BenincasaDowker, ImmirziBarbero, SpinNetwork, BoussoBound body), HeisenbergMetrology, QuantumCloning, InformationEngine, InformationTheoryBenchmarks, PageWootters, ParticleZoo, FundamentalConstants, NeutronInterferometry, BlackHole(Shadow), CMB, PrecisionGR. Minor overflow not reported (below cut): AwarenessTest A2 docstring says '(0,500] open below' but bound is Icc 1 500; GUTTest/DigitalTest dimension-field drift (folded into findings 2-3); speed_of_gravity uncertainty := 0 (disclosed in-line); Giustina 2015 Eberhard-vs-CHSH encoding simplification.


**Lean — Targets, Axioms & misc**

> FULLY READ: PhysProof.lean (root, incl. import-graph reachability check — computed full BFS from root over all 600+ modules: zero orphans, the 8 previously-orphaned modules are wired); Targets/HolographicEntropy.lean; Targets/YangMillsMassGap.lean; Targets/ItFromBitUAT.lean; Targets/CapstoneVacuityAudit.lean; Interactive/Explore.lean; Bridge/QuantumInfoBridge.lean; Computable/HydrogenSpectrum.lean; Util/AssertNotAxiom.lean; Util/AssertPureKernel.lean. READ IN LARGE PART (key theorem/axiom sections): Targets/RiemannHypothesis.lean (130-772), Targets/SpectralGapUndecidability.lean (460-1178), Targets/GrandUnification.lean (280-740), Targets/DigitalPhysicsBootstrap.lean (380-700), Targets/NeuralVerification.lean (820-1070), Targets/MassGapFromOS.lean (180-420), Targets/MassGapFromLattice.lean (990-1480), Targets/ItFromBitBridge.lean (150-420), Targets/PregeometryTarget.lean (100-463), Targets/ConstructiveProofChain.lean (240-470), Axioms/MathLibDebt.lean (registry sections 110-420 + grep of all 88 registry strings). GREP-SWEPT ONLY: Mathlib/SchurHadamard, PermanentPosSemidef, IteratedTensor, HilbertTensorProduct, SymMapDescent, ULiftInnerProduct (sorry/axiom/trivial/rfl sweeps clean — they are documented backports; deep proof verification skipped); Util/AssertNotVacuous (structure + test cases); Targets/SpectralGapHierarchy (read 140-379, no new findings — well self-flagged). SKIPPED: full proof bodies of MassGapFromLattice 1-990 and 1480-1680, NeuralVerification 1-820, IteratedTensor internals, RiemannHypothesis 1-130. Baseline reports (.conditional-form-report.json, .axiom-discharge-report.json) were diffed against my candidates — all reported findings are absent from those baselines or extend them. No overflow beyond the 17 findings; items flagged in-file with ⚠ VACUITY (HolographicEntropy companions) or already in baseline reports were deliberately NOT re-reported per instructions.


**Lean — Algebra, Geometry & Wheeler**

> Scope: 24 Lean files (~18.7k LOC) in PhysProof/Algebra, PhysProof/Geometry, PhysProof/Wheeler. FULLY READ: all 8 Wheeler files; GaugeQuotient, KillingForm, ExteriorDerivative (entire); HodgeStar main proofs (128-410); SU2Irreps main content (130-403); PrincipalBundle 260-499; AssociatedBundle 180-380; GaugeTransformation 100-280 + guards; Connection 1380-1510; Curvature 560-890 (placeholder YM layer); CompactSimple 185-310, 500-800, 1125; Representations 100-230, 280-440, 1150-1600; MatrixLieGroup 433-525, 1190-1370; SpecialOrthogonalGroup 2080-2229; SOConnectivity 3150-3320. GREP-SWEPT (whole scope): sorry, axiom, True/trivial, exfalso, rfl/le_refl bodies, Nonempty placeholders, conditional-form shapes; checked .sorry-db / .conditional-form / .axiom-discharge baselines to avoid re-reporting tracked items. SKIPPED/LIGHT: computational proof bodies in SOConnectivity ~100-3100 (Givens rotations), Curvature 890-2600 (su(3) Gell-Mann table, heavily session-verified), SpecialOrthogonalGroup 1-2080 (double-cover proofs), MatrixLieGroup 525-1190 (expMap surjectivity), Representations 440-1150, Connection 1-1380 — statements spot-checked, proof internals not line-audited. Overflow not reported (kept under cap): IsIrreducible's V ≠ PUnit nontriviality guard admits non-PUnit zero modules as 'irreducible' (no observed bad consequence); hodgeStar's unused _vol parameter (disclosed); KillingForm.lean being orphaned from PhysProof.lean (already tracked in META orphaned-modules audit).


**Python scripts (a–d: incl. the four honesty detectors)**

> Scope: 58 scripts/*.py with basename a-d or leading underscore (~20.2k LOC). FULLY READ: detect-vacuous.py, detect-conditional-form.py, detect-axiom-discharge.py, detect-exfalso-vacuous.py, classify-proof-kind.py, _sorry_classify.py, _heartbeat_re.py, _cognitive_silence.py, attempt-log.py, budget-guard.py, briefing-self-audit.py, audit-scripts.py, check-orphans.py, daemon-supervisor.py, activity_log.py, annotate-corrupt-stubs.py, banner-empty-cycle-stubs.py. PARTIALLY READ (key regions + targeted greps): detect-witness-depth.py (first 200 lines + DECL_RE), compose-briefing.py (env/helper layer ~lines 1-220 + sweeps), auto-emit-thinking.py (state + counterexample/struggle detectors), backfill-sorry-from-journals.py (parse + merge logic), axiom-dependency-matrix.py and axiom-stratification.py (axiom-regex regions), axiom-contagion.py and contagion-priority.py (write paths), axle.py (request/emit layer), bridge-journals.py (first 60 lines). GREP-SWEPT ONLY (swallowed exceptions, shell=True, mutable defaults, write-atomicity, encoding, exit codes): analyze-annotations.py, apply-paper-links.py, assign-targets.py, axiom-debt.py, axiom-impact.py, axiom-target-deps.py, axle-audit.py, backfill-compliance.py, budget-capsule.py, build-queue.py, build-search-index.py, calibrate-difficulty.py, calibration-delta.py, check-bound-widening.py, check-doc-freshness.py, check-doc-staleness.py, check-glossary-semantic.py, compile-report.py, compose-briefing-doctor.py, compute-trust-weighted.py, compute-universe-metrics.py, context-probe.py, cross-session-digest.py, directive-audit.py, docs-excerpts.py, domain-histogram.py, active-hypothesis.py, _nature_meta.py, _session_active.py. Cross-checked Lean source counts (722 lemmas, 868 private/protected decls, 43 private axioms) and verified the failing regexes by inline python tests; confirmed no current null attempt_history entries (dropped a latent backfill crash finding) and no current sub-agent heartbeat headers (finding 8 marked latent). Overflow not reported (kept under cap): open()-without-encoding + silent skip of undecodable files across detectors (detect-vacuous.py:242-245 pattern, low practical risk on UTF-8 systems), detect-vacuous 30-line signature cap, cwd-relative paths in one-shot banner scripts, daemon-supervisor exit 0 for unknown daemon names.


**Python scripts (e–o)**

> Scope: 45 Python files in scripts/ with basenames e-o (~19k LOC total). FULLY READ (line-by-line): generate-guards.py, meta-orchestrator.py, effort-check.py, effort-session-audit.py, emission-compliance.py, narrative-audit.py, journal-quality.py, governance-state.py, freshness-watchdog.py, extract-session-errors.py, heartbeat-lint.py, graph-audit.py, emit-sysmetrics.py, next-target.py, extract-heartbeats.py — chosen as the honesty-pipeline gates, largest, and most recently changed. PARTIALLY READ: llm-narrative-synthesis.py (header + digest assembly, ~350 of 780 lines; its many swallowed exceptions are documented fail-soft design with a STALE banner, so not reported), generate-auto-journal.py (write path + dead-ends block), emission-analytics.py (load/sanity helpers). GREP-SWEPT ONLY (exception swallowing, shell=True, os.system, atomic-write patterns, heartbeat-regex stragglers, exit-code discipline): emission-schema.py, emission-analytics.py remainder, enrich-references.py, export-module-import-graph.py, export-papers-html.py, extract-carryforward.py, extract-experiment-benchmark.py, extract-heartbeat-digest.py, extract-heartbeat-signals.py, extract-literature.py, extract-paradigm-data.py (1266 LOC), extract-sketches.py, fetch-hypothesis-docs.py, generate-briefing-svg.py, generate-celebration-svg.py, generate-narratives.py, generate-papers.py, generate-research-report.py (866 LOC), instance-sorry-audit.py, integrity-summary.py, journal_utils.py, knowledge-query.py, mathlib-blocker-inventory.py, mathlib-contribution-tracker.py, mathlib-gaps.py, meta-review.py (645 LOC), noncomputable-audit.py. Sweeps confirmed: no shell=True/os.system anywhere in scope; heartbeat-regex centralization (s611) holds — all four heartbeat consumers import _heartbeat_re; generate-papers/generate-narratives/extract-session-errors use atomic os.replace. Findings dropped for the 20-cap or as below-threshold: next-target.py partial-cache results never persisted when an existing cache lacked a key; meta-orchestrator update_claims_agent defaults build_ok=True when the agent omits it; extract-heartbeats 'latest'=entries[0] trusts the prepend convention rather than max(n); emit-sysmetrics RAPL wrap constant assumes 2^32 µJ; many open() calls without encoding= (pervasive, low impact on this Linux/UTF-8 host).


**Python scripts (p–z)**

> Scope: 51 files, ~18k LOC (scripts/[p-z]*.py). FULLY READ (line-by-line): tautology-audit, vacuous-axiom-audit, structure-field-audit, validate-statements, triage-statements, proof-chain-lint, test-honesty-detectors, sorry-doc-audit, signature-registry, update-sorry, session_helpers, register-axiom-discharged, reclassify-unblocked, regime-detect, scan-references, suggest-honest-companion, worktree-pool, update-doc-state, rotate-crash-log; plus targeted sections of retrospective, strategy-index, proposal-queue, plausible-plays, smoke-session-svg, sync-annotations. Claims verified empirically (read-only): END_STRUCT_RE double-space bug and tautology DECL_RE blind spot reproduced with synthetic Lean fixtures in /tmp; .sorry-db stats semantics cross-checked against sorry-scan.sh:631-633 and the live DB (goal_state empty in 831/831 entries; 706 private/protected theorem lines; real cross-file name duplicates for signature-registry). GREP-SWEPT only (broad except/, shell=True, writes, datetimes, mutable defaults, heartbeat-regex stragglers, archive imports — nothing live imports scripts/archive): query-history, synthesize-history, session-vitals, signal-health, release-audit, scope-creep-detect, papers-coverage-audit, papers-index, parallel-outcomes, pillar-progress, proof-obligations, play-retro-rank, research-target, scholarly-search, strategy-card, sync-briefing-doc, target-knowledge, validate-deps. SKIPPED (visualization/simulation, low honesty-risk): render-figure1-*.py, render-paper.py, sim-*.py, svg_physics_common.py, smoke-session-svg internals beyond the gate header. Overflow not reported (judged minor): RFL_PROOF_RE dead constant in tautology-audit; unused DECL_RE in structure-field-audit; reclassify-unblocked --summary computes-but-never-saves resolutions; single-bare-Prop-field structures can never reach 'critical' in vacuous-axiom-audit; update-doc-state.py:188 relative_to crash on out-of-tree targets; check_sorry_db_status stale function-attribute state. Note: Makefile wraps several detectors in '|| true' (lines 442-460), so even correct nonzero exits are currently swallowed at the make-integrity level — Makefile itself is outside my scope but relevant context for the exit-code findings.


**Shell scripts**

> Scope: 53 scripts/*.sh (~13.5k LOC) + 5 .claude/hooks/*.sh. Fully read: lake-build.sh, watch-build.sh, session-loop.sh, deploy-dashboard.sh, rotate-activity-log.sh, prune-stale-worktrees.sh, emit-heartbeat.sh, mark-briefing-ingested.sh, start-daemons.sh, _session-lib.sh, sorry-db-guard.sh (scripts + hook), check-dashboard-build.sh, axle-smoke.sh, push.sh, sync-sourcehut.sh, and all 5 hooks. Targeted deep-reads (key sections): end-session.sh (~700/1449 lines: header, Phase A/B gates, phantom/vacuous/SVG guards, Phase D/E, summary/exit), superend-session.sh (header, Phase 0 build gate, Phase I checklist + exit behavior), start-session.sh (header through build/scan steps + bg-job survey), push-dashboard.sh (env/secret handling, sync POST, journal-push scaffold), emit.sh (env load, push_event, queue), sorry-scan.sh (head + DB-write/validation tail), parallel-prove.sh (first 120 lines). Grep-swept ALL in-scope files for: set -e/-u/pipefail headers, direct `lake build` invocations (flock bypass), rm -rf on variables, `until [ -f ]` polling loops (none found — the known footgun appears fixed), fixed /tmp paths vs mktemp, heredocs, BUILD_STATUS plumbing, exit-0-after-failure gates. Lightly swept or skipped (read only via greps): usage-stats.sh, push-inverter.sh, audit-scan.sh, emit.sh subcommand bodies, analytics-audit.sh, citation-lint.sh, csimp-scan.sh, status.sh, envcheck.sh, lean-oracle.sh, proof-metrics.sh, temporal-check.sh, test-bound-widening.sh, generate-journal-stub.sh, start-parallel-session.sh, archive-stale.sh, nolint-audit.sh, check-imports/orphans, dashboard-yaml-lint.sh, sync-nature.sh, sync-heartbeats.sh, push-annotations/diagrams/reports, run-lint.sh, setup-worktree.sh, backfill-session-svgs.sh, update-claude-context.sh, emit-honesty-events.sh, sorry-scan-incremental.sh, sorry-scan.sh middle (parser internals). Overflow (found but cut for the cap, all low): git_add_tracked stages via `git diff --name-only | xargs -r git add` (breaks on filenames with spaces, _session-lib.sh:53); push-dashboard.sh prints '❌ Sync failed' but continues/exits 0 (caller greps output, partially mitigated); mark-briefing-ingested.sh --verify HH:MM:SS comparison breaks across midnight (self-documented); emit.sh /tmp offline-warn marker litters one file per process; session-loop.sh regime_error 'fail-closed' stop exits 0 (inconsistent with the SVG gate's exit 1); hooks/sorry-db-guard.sh uses root PhysProof.olean mtime as build-success proxy, which neither tracks single-module builds (the recommended workflow) nor the current edit state.


**Build system (Makefile, hooks, deploy wiring)**

> Fully read: Makefile (all 856 lines), scripts/lake-build.sh, scripts/deploy-dashboard.sh (all 582 lines), all 6 .claude/hooks/* scripts, .claude/settings.json + settings.local.json, .githooks/pre-commit + post-commit, lakefile.toml, lean-toolchain, lake-manifest.json, dashboard/wrangler.toml, tests/package.json, .hyperresearch/hook.js. Grep-swept: every scripts/- and tests/- path referenced by the Makefile for existence+executability (all exist except the doc-example scripts/foo.py in a comment); .PHONY membership vs root-directory name collisions; tool_response/tool_result usage across hooks; dashboard/src/index.js asset imports vs scripts/bundle-*.js inventory (wiring is glob-based in deploy-dashboard.sh, so all bundlers ARE invoked by make deploy — the known gotcha is fixed there, though standalone paper publishing flows outside make deploy were not traced). Spot-checked: scripts/lean-oracle.sh (correctly routes through lake-build.sh flock wrapper), scripts/emit.sh --stats path, tests/dashboard-smoke.js exit-code behavior (lines 428/462). Skipped: internals of the 14 bundle-*.js scripts, push-dashboard.sh, session lifecycle scripts (start/end/loop), tests/*.js bodies beyond exit paths, .claude/agents|commands|skills. Notable verifications that produced NO finding: toolchain v4.30.0-rc1 matches mathlib inputRev v4.30.0-rc1 (no mismatch); INTEGRITY_CHECKS really contains 26 items as claimed; core.hooksPath is configured to .githooks on this clone; gitleaks pre-commit gate fails closed. Overflow not reported (lower value): `make clean` runs `lake clean` without the build lock; missing .PHONY on ~17 more targets (folded into the `research` finding); hyperresearch PreToolUse hook fires a research nudge on every Grep/Glob; duplicated account/KV ids between wrangler.toml and deploy-dashboard.sh defaults; `monitor` declared .PHONY twice.


**Dashboard — Worker API, libs & tests**

> Fully read: dashboard/src/index.js, api/routes.js (all 1135 lines), api/data.js, api/cors.js, html/chsh.js, lib/state|helpers|markdown|analytics|search|graph-layout|constants|svg-assets.js, views/graph|live|learn.js, tests/dashboard-smoke.js, tests/dashboard-mobile-audit.js, tests/svg-level-toggle-fixture.js, plus scripts/deploy-dashboard.sh smoke-gating section as corroboration. Partially read: html/glossary.js (lines 1-398 + 600-761, ~75%, including the full inline script), lib/bundled-data.js (lines 1-310 + key/export grep — curated data, no logic). Grep-swept: styles/*.js (media-query breakpoints, ${ interpolation, backtick traps — found only the intentional \\${\\sim} escape in glossary), assets/*.js (7-line paper stubs + mascot/claim-icons spot-checked), tests/papers-render-audit.js and horizon-smoke.js headers. Skipped: tests/paper-render-test.js, beacon/font/flipbook small verifiers, fonts/*.woff2. Verified route-allowlist symmetry (index.js line 65 vs routes.js handlers — no mismatch), confirmed /api/report GET sanitizer is compatible with actual 8-char-hex report ids, and confirmed BUNDLED_DATA has no codata key (the codata→pdg fallback is deliberate). Overflow findings not reported (kept under cap): off-system CSS breakpoints 600/720/760 in styles/base.js+paper.js; glossary postMessage listener without origin check (filter-only, no sink); process-group kill with detached:false in both puppeteer harnesses (orphaned workerd risk); CSP script-src 'unsafe-inline' (inherent to the inline-SPA architecture).


**Dashboard — shell.js (lines 1–9600)**

> Scope: dashboard/src/html/shell.js lines 1-9600 only (file is ~19,154 lines; sibling agent covers the rest). FULLY READ: HTML_HEAD/HTML_BODY shell + modal markup (1-475), focus-trap/modal/glossary plumbing (476-633), renderMetricReport + pk* helpers (635-1130), PHASE/LENS narrative tables incl. backtick-bearing strings inside the template literal (1132-1450), graph URL-state + derived-scalar helpers (1773-1855), relTime/esc/renderInline + journal lazy-load (2043-2164), The Work modal + Empirical Validation modal (2166-2740), buildItFromBitContent (2783-2890), showStatTip metric modals incl. entropy/spectral/kolmogorov/honesty/effort/emission-analytics (2892-4429), loadIntelData + merge helpers (4474-4552), renderMd/inlineMd markdown pipeline (4877-5079), header/nav/tabbar/more-menu/welcome-card (5240-5483), link delegation + mobile menu + tooltip/video popups (5484-6110), renderStats tail + mergeApiData + getNodeStyle (6380-6626), renderDetail node-inspector first ~550 lines (9053-9400). GREP-SWEPT across the whole 1-9600 range: innerHTML/insertAdjacentHTML/document.write sinks (all 60+ enumerated), fetch/res.ok/JSON.parse/catch (all 5 fetch sites checked — all guard r.ok and .catch), localStorage (all try/catch-wrapped), backticks and ${} interpolation inside the template literal, data-id event-delegation. SKIPPED/SHALLOW: the large stonesRockSVG decorative-art string (line 4460-4462, art only), deep interior of _renderGraphInner layout math (7000-8650, sampled not line-read), setupHoverMinicard/initMascotInteractions animation loops (read but no findings). XSS posture: renderMd applies esc() before markdown parsing so raw-HTML injection is blocked; DOMPurify is used for the only external-SVG sink (mascot). No route-handler/allowlist findings because api/routes.js + index.js are out of this scope. Findings concentrate on escaping-convention inconsistencies, one stale honesty-label (line 1399), and minor robustness/perf gaps; no blank-screen or active-injection criticals found in this half.


**Dashboard — shell.js (lines 9600–end)**

> Scope: dashboard/src/html/shell.js lines 9600-19154 (file is 19154 lines; lines 44-19125 are one HTML_BODY template literal, which drives the escape-cooking finding family). Fully read (~3,800 lines): 9600-10050 (node detail sections), 10300-10380 (_refKey/_renderRefLink), 10604-10810 (search + command palette), 11161-11360 (annotateLeanHtml, sorry tooltip), 12121-12760 (proof timeline, showInGraph, feed lens/threading, formatEventMessage, gauges), 12764-13070 (journal header limits, updateGaugeAgeLabels, sysmetrics head), 13227-13460 (SVG sanitize, heartbeats, project art), 13502-13800 (burndown/calibration/strategy modals, generateNarrative), 13877-14420 (renderLiveView, _surfaceShell, renderSorrysView), 14579-14900 (honest-history, lighthouse, navigateTo, dataset injection), 15390-15630 (checkBound, fetchAndValidate, live validation render), 16290-16520 + 16798-16972 (subgraph click, pipeline, error bars, contradiction overlay), 17408-18130 (cross-refs, refreshFromAPI, renderCurrentView, fetchData, doc loaders), 18290-18470 (claude-nature meta/badge, analytics fetch), 18696-19155 (bootstrap/polling/touch pan-zoom, hypothesis widget, buildSpaHtml). Grep-swept the whole scope for: single-backslash regex classes, '\\n' string traps, ${} interpolations, innerHTML/insertAdjacentHTML sinks, fetch/JSON.parse/localStorage patterns, selectedNode assignments, modal callers. Cross-verified the cooked-regex findings against the built dist/index.js bundle and the attempts-field schema against .sorry-db (all 831 entries: int). Skimmed only: 11445-12120 (lean file modal chrome, graph controls/lens UI), 13070-13227 (sysmetrics rows), 14420-14580 (awareness-live/falsifiers/lessons views), 15032-15390 (claim cards), 15788-16290 (static timeline data, scrollama), 16520-16798 (cascade graph), 17100-17408 (mass-gap pipeline, explorer), 18470-18696 (analytics canvas drawing), CSS blocks. Not in scope (left to siblings): lines 1-9600 incl. esc()/renderMd definitions, api/routes.js + index.js allowlist, cors.js. Minor overflow items not filed (cap discipline): /\\.lean$/ single-backslash at 9808 cooks to /.lean$/ (harmless in practice); ten copy-pasted loadXxx fetchers lacking r.ok; fetchAndValidate has no .catch so an exception leaves the button disabled; hydrateHeartbeatsPanel double-escapes via esc()+textContent; fetchData has no in-flight guard so 5s polls can overlap during retry chains.


**Security pass**

> Fully read: dashboard/src/index.js, dashboard/src/api/{routes.js,cors.js,data.js}, scripts/{emit.sh,deploy-dashboard.sh,push-dashboard.sh,push-inverter.sh,sync-nature.sh}, .githooks/{pre-commit,post-commit}, .claude/settings.json + hooks/auto-emit-build.sh, dashboard/wrangler.toml, wrangler.papers.jsonc, tests+dashboard package.json, .env.example, sync-annotations.py (fetch/filter half), usage-stats.sh (credential-handling sections), _session-lib.sh eval block, targeted shell.js reads (annotation rendering ~19000-19120, escaping helpers). Grep-swept the whole tree (excl. .git/.lake/.venv/node_modules/.work) for: secrets/API-key/token/private-key patterns, sk-ant session keys, shell=True/os.system, eval/exec/new Function/child_process, X-Sync-Key argv exposure, personal email. Verified .env is untracked, 0600, never committed; gitleaks pre-commit gate present; no committed credentials found (CF account_id/KV id and the CF beacon token are public-by-design). Deduplicated against META/comprehensive-audit-2026-06-10-findings.json — already-tracked findings deliberately NOT re-reported: SYNC_KEY/HA-token in curl argv (push-dashboard.sh:845/1029, build-search-index.py:233, push-reports.sh, push-diagrams.sh, push-annotations.sh, sync-annotations.py, compute-universe-metrics.py), per-isolate in-memory rate limiter and unauthenticated expensive GETs (/api/search, /api/state), CSP unsafe-inline, KaTeX/MathJax SRI, HA_URL plaintext HTTP, KV read-modify-write races on events/sessions keys, daemon/PID races. Confirmed two prior-audit fixes landed (push-inverter env-passing; deploy exit-code gating + bundle regeneration). Skipped: shell.js bulk (~19k lines) beyond targeted reads, the other ~210 scripts (pattern-swept only), all Lean sources, Papers/ content, JOURNAL/ and heartbeats content, tests/*.js internals beyond child_process usage check.
