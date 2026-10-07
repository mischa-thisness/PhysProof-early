# s919 prose2 — cluster DASHBOARD GLOSSARY: edit log

Scope: `dashboard/src/html/glossary.js` (source of truth, one JS template literal) and its
non-authoritative markdown companion `docs/DASHBOARD-GLOSSARY.md`.
No .lean file, paper, generated file or dot-file was edited. No build, make, commit, deploy or emit.
A dashboard source change needs `make deploy` (not `make end`) to go live.

Evidence read: META/s919-scope/landing/{fock,ssa,eigen,uat,relu}/FOLLOWUPS.md (+ uat-check,
relu-check, DIGEST.md), META/s919-scope/repair/{gauge-division,freescalar-sign,haar,
cameron-martin,margolus-levitin,berry-keating,degenerate-relabel}/FOLLOWUPS.md. Every claim
was also grep-checked against the working tree (which already carries the s919 patches):
FockSpace.lean declares no axiom (bosonGramPerm_cons_laplace :825 private theorem,
fermionDualMapExt :1830 private def, _ιMulti/_add/_smul private theorems; pure-kernel
guards :8029-8045); DensityOperator.lean :1298 `theorem strongSubadditivity_axiom`;
NeuralGapDetection.lean :468 `theorem hermitian_eigenvalues₀_continuous`;
NeuralApproximation.lean :971 and CybenkoLemma1.lean :413 are theorems, neither file declares
an axiom; RiemannHypothesis.lean :944 `axiom riemann_hypothesis_axiom : _root_.RiemannHypothesis`,
:969-970 deprecated theorem, :999 `berryKeatingConjecture_unconditional` := diagonal witness;
MathLibDebt.lean :1493 riemann_hypothesis_axiom in frontierResearchItems; [corrected after review:
the register is `def degenerateStatementItems` at PhysProof/Axioms/DegenerateStatements.lean:59,
split out of MathLibDebt.lean, which only references it at :313, :397, :1057; MathLibDebt :1526 is
an unrelated s233 docstring]; GaussianMeasure.lean :849 axiom with [SecondCountableTopology H];
PrincipalBundle.lean :299 `division_continuous`; GaugeTransformation.lean :228
`continuous_gaugeElement_inv_smul`, only axiom left :696 gribov; ScalarField.lean :513
massShellRestrictionFn uses `fourierInv`, 15 live private axioms; MathLibDebt.lean :1924
piHbarHalfJouleSeconds = 16565175375/10^10 · 10^-34.

## Edits (glossary.js line numbers are pre-edit)

### Fock cluster (fock landing; FOLLOWUPS cited :1123 only; the same claim recurred in 6 more entries)
- glossary.js:586 `#hilbert-direct-sum`: "rests on 5 in-house Mathlib-debt axioms ... per-sector
  algebraic structure is still axiom-backed" -> declares no axiom since s919; the five were proved
  (same names/statements), pinned by in-file `assert_pure_kernel`. Dropped "+ axiom matrix" from
  "verified by grep + axiom matrix" (the census JSON predates the landing; only grep was re-run).
- glossary.js:590 `#hilbert-tensor-product`: same claim, rewritten as "until session 919 ... now declares no axiom".
- glossary.js:594 `#symmetric-antisymmetric`: "rests on a handful of in-house Mathlib-debt axioms" ->
  the five were proved s919. The pointer "see Fock space for honest sorry/axiom status" now reads
  "for context" (the `#fock-space` entry carries no status line).
- glossary.js:598 `#metric-completion`: "still axiom-backed" -> dated past tense.
- glossary.js:1115 `#second-quantization`: "lifted into 5 named private axiom declarations" -> until s919; now none.
- glossary.js:1119 `#creation-annihilation-operators`: "residual gaps are carried as named private
  axioms" -> no axiom since s919; ccr/car/pauli_exclusion/creation_adjoint pinned pure kernel
  (FockSpace.lean:8042-8045).
- glossary.js:1123 `#symmetric-exterior-power`: "closed against the named fermionDualMapExt private
  axioms" -> closed against them until s919; now a private def (conjugate module + exteriorPower
  universal property) and three private theorems, pure kernel (FockSpace.lean:8033-8039).

### Cameron–Martin (cameron-martin repair; FOLLOWUPS :160 marked :634 optional)
- glossary.js:634 `#characteristic-function`: appended that the axiom is stated for
  separable H only since s919 (`[SecondCountableTopology H]`), with a link to `#gaussian-measure`.
  The rest of the sentence was left as written (not re-verified; not an s919 claim).
- glossary.js:1223 `#gaussian-measure`: "formalizes this and the Cameron-Martin theorem" now says
  "for separable H since session 919"; appended the reason (pre-s919 statement implied no
  real-valued-measurable cardinal exists, kernel-checked in hypothesis form
  `cm_statement_forbids_rvm`; ZFC does not prove that if measurable cardinals are consistent;
  separable => Radon). Source: GaussianMeasure.lean:819-841 docstring + FOLLOWUPS.

### Degenerate relabel: compact_simple_classification
- glossary.js:666 `#compact-simple-lie-group`: "since only the statement, not the full
  Killing–Cartan proof, is needed" implied the axiom states Killing–Cartan. Now: that is the
  intent, but as typed `HasDynkinType G τ` never mentions G, so the axiom is provable outright
  (s647 audit), registered s919 as a degenerate statement, kept as an axiom pending restatement
  (RQ-1); lieDim is one number for every group. Source: CompactSimple.lean:819-829 banner.

### Gauge division (gauge-division repair)
- glossary.js:678 `#principal-bundle`: added that since s919 the structure requires
  `division_continuous` (continuous translation function, Husemoller), and that the old axiom
  asserting continuity of every gauge inverse was kernel-refuted (link to `#gribov-ambiguity`).
  Source: PrincipalBundle.lean:182, :299.

### Weyl (eigen landing; FOLLOWUPS :234-238 cite :738)
- glossary.js:738 `#weyl-eigenvalue-continuity`: "carries one local Mathlib-debt axiom ... live
  only in the n ≥ 5 fallback" -> declares no axiom since s919; axiom s250-s918, now a theorem
  (same name/statement) via `WeylPerturbation.weyl`, pure kernel; the n ≥ 5 fallback
  (`spectralGapMatrix_continuous_unconditional`) is pure kernel too (eigen FOLLOWUPS closure table).

### Berry–Keating / RH (berry-keating repair; FOLLOWUPS :186 cites :742)
- glossary.js:742 `#critical-line`: "the Tier-5 Mathlib-debt berry_keating_operator_existence_axiom
  plus two placeholder axioms" -> riemann_hypothesis_axiom (Mathlib's RiemannHypothesis verbatim)
  + Montgomery + Connes placeholders (count 3 unchanged); dated history of the rename/restatement
  and the move to the frontier-research ledger. Dropped the unsourced "Tier-5".
- glossary.js:754 `#nontrivial-zero`: "the hard, still-open content lives in the Berry-Keating
  spectral bridge" -> the open content is RH itself, assumed as riemann_hypothesis_axiom; cites the
  new pure-kernel `forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis` (RiemannHypothesis.lean:864).
- glossary.js:778 `#hilbert-polya`: "the _unconditional companion is discharged only against a
  registered Mathlib-debt axiom" (false since s919) -> proved pure kernel from the diagonal
  witness; not evidence about Hilbert–Pólya or RH; RH content sits in riemann_hypothesis_axiom.
- glossary.js:1075 `#berry-keating`: "berryKeatingConjecture is an open conditional-form sorry"
  was already false (body `⟨H, hnag, hips, hcs, ⟨bk⟩⟩`, no sorry; .sorry-db: done/specified) ->
  "conditional-form theorem (... there is no sorry)". "_unconditional companion is discharged only
  against a registered Mathlib-debt axiom" -> pure kernel since s919 via the diagonal witness;
  added the dated rename/restatement (s250-s918 axiom; deprecated-theorem alias).

### Degenerate relabel: GUT inclusions
- glossary.js:866 `#spin-group-spinor`: "the file carries 6 axioms" was a pre-existing miscount
  (Spin10Model.lean has 7 since s239: :130,132,133,138,224,247 + private
  `baez_huerta_commutative_axiom` :301; HEAD shows the same 7) -> 7, naming the private one.
  Added: since s919 inclSU5_Spin10 / inclPS_Spin10 are registered degenerate statements (bare
  homs, trivial hom inhabits each; the commuting square holds for the trivial pair), kept as
  axioms pending restatement (RQ-2). Source: Spin10Model.lean:204-212, :226-235, :272-276.

### Free scalar sign repair (freescalar-sign repair)
- glossary.js:1127 `#free-field`: "rests on 16 named private axioms" was stale since s904
  (ScalarField.lean has 15 live `private axiom`s; the 16th, fieldMap_map_add, is quoted in a
  refutation docstring at :1428; freescalar FOLLOWUPS §3 "count is unchanged at 15") -> 15, with
  the s904 removal noted. Added the dated s919 story: jointly inconsistent under the forward
  transform (frozen record ScalarFieldSignDefect.lean), def now `fourierInv` (ScalarField.lean:515),
  axiom texts unchanged, refutation no longer goes through (RefutationReplay), repaired-family
  consistency is paper-level only; one-particle energy >= 2πm kernel-checked
  (`repaired_oneParticle_energy_ge`); hasMassGap m true-but-not-sharp in the intended model;
  sharp-companion question is an open owner decision. The PLAIN line 1126 ("its mass gap ... is
  just that mass m") is physics in natural units, left as is.

### Strong subadditivity (ssa landing; FOLLOWUPS :164-168 cite :1159, :1163)
- glossary.js:1159 `#density-operator`: "rests on one named bridge axiom strongSubadditivity_axiom"
  -> rested on it s204-s918; s919 proved it (same name/statement) by an orthonormal-basis transfer
  of Lean-QuantumInfo's matrix inequality; closure = three kernel axioms.
- glossary.js:1163 `#strong-subadditivity`: "follows via the principled named axiom" -> carried by
  the axiom s204-s918; s919 proof outline (tensor-product ONB matrix, `Sᵥₙ_strong_subadditivity`,
  partial-trace bridges); kernel-three closure. Source: DensityOperator.lean:1117-1118, :1262-1298.
  The `strongSubadditivity_matrix` = `qcmi_nonneg ρ` re-export claim re-checked (QuantumInfoBridge.lean:194-199).

### Margolus–Levitin constant (margolus-levitin repair)
- glossary.js:1219 `#margolus-levitin`: no false claim (the glossary never printed 1.6566); added
  one dated sentence: threshold is exactly h/4 = πℏ/2 since s919, pinned by
  `piHbarHalfJouleSeconds_eq_planck_div_four`; before, 1.6566e-34 > h/4 = 1.6565175375e-34 J·s, so
  the axiom failed at the saturating two-level case under its documented reading.

### Degenerate relabel: typeCheck_sound
- glossary.js:1494 `#lean4lean-typechecker`: added that typeCheck_sound is provable as typed (stub
  never returns .accepted), registered s919 as a degenerate statement, kept as an axiom pending a
  real fuel-bounded checker (RQ-3). Source: Soundness.lean:304-314.

### UAT + ReLU discriminatory (uat, relu landings; FOLLOWUPS cite :1514; eigen cites :1514 too)
- glossary.js:1514 `#universal-approximation`: "carries exactly one local axiom
  hermitian_eigenvalues₀_continuous ... live only in the n ≥ 5 fallback" and "NeuralApproximation.lean
  and CybenkoLemma1.lean are still in progress" -> NeuralGapDetection declares no axiom since s919;
  multivariate_continuous_to_shallow_relu_uat_axiom (Stone–Weierstrass on ridge cosines; no
  Hahn–Banach / signed Riesz / discriminatory property in the closure) and relu_discriminatory_axiom
  proved under old names/statements, pure kernel; neither file declares an axiom (grep).
  Deliberately NOT claimed: that `neural_extends_bf_gap_detection_unconditional` is pure kernel.
  Each landing measured the removal of one of its two axioms separately; the combined closure
  awaits the integrated build.
- glossary.js:1513 PLAIN of `#universal-approximation`: "heavy lifting in the supporting
  approximation files honestly still in progress" -> "since session 919 the approximation theorem
  it relies on is proved rather than assumed".

### Gribov / gauge inverse (gauge-division repair; FOLLOWUPS :189 cites :2215)
- glossary.js:2215 `#gribov-ambiguity`: "(alongside gaugeElement_inv_continuous_axiom)" as live
  debt -> gribov_no_global_gauge_axiom is now the file's only axiom (grep :696); the companion was
  kernel-refuted s919 and deleted once PrincipalBundle gained `division_continuous`; continuity of
  the inverse is the theorem `GaugeTransformation.continuous_gaugeElement_inv_smul` (:228).

### Refinements after proofreading
- glossary.js:742: "it rests on 3 real axiom declarations" made precise. The decomposition is a
  projection of `BerryKeatingOperatorExistenceProperty` (RiemannHypothesis.lean:482-487), so it
  rests unconditionally on riemann_hypothesis_axiom only. The Montgomery/Connes placeholders are
  the file's other two axioms and do not feed it.
- glossary.js:1127: the causal chain is now spelled out: covariance + vacuum invariance + generator
  tie force negative one-particle energies, which the spectral condition forbids.

### Changelog card
- glossary.js:2621-2629 (new): "Session 919 · 24 fixes" card at the top of `#changelog`, following
  the s605 "N fixes" precedent. It lists the 24 corrected entries by link, plus the two count
  corrections. Side effect: the page's `glossary-version` postMessage now reports "Session 919".
  The entry count is unchanged (no `<h3>` added; 539 before and after).

## docs/DASHBOARD-GLOSSARY.md
No edit. None of the 24 corrected entry ids exists in the markdown companion (checked by `{#id}`
grep for each). Its overlapping entries (`#mathlib-debt`, `#axiom-discharge`, `#transfer-matrix`,
`#wightman`, `#mass-gap`, `#os-reconstruction`, `#density-matrix`, `#vn-entropy`, ...) are
generic and contain no s919-falsified claim, so they stay in sync with glossary.js, whose
versions of those entries were not changed either. The file's working-tree diff (AUTO-STATE
session 918 -> 919) predates this cluster and was left as is.

## Validation (2026-10-06)
- `node -e "import('./dashboard/src/html/glossary.js').then(m=>{const h=m.GLOSSARY_HTML;console.log(h.length, h.includes('${'))})"`
  -> `1351530 true`. The `true` is NOT from these edits. The rendered string contains exactly ONE
  `${`, the deliberately escaped `\${\\sim}10^{31}$` at glossary.js:1091 (ultimate-laptop entry,
  KaTeX `${\sim}10^{31}$`). HEAD (`git show HEAD:...` imported from scratch) gives
  `1341271 true` with the identical single occurrence. That line is unchanged and outside s919
  scope, so it was not touched.
- Added lines (git diff -U0 `+` lines): 0 backticks, 0 `${`, 0 undoubled backslashes, even `$` count.
- Rendered tag balance HEAD -> WT: h3 539/539; <p> 1139->1140 (open = close); <code> 2637->2680
  (open = close); <a> 2570->2591 (open = close); <strong> 1209->1208 (open = close); <em> 415->418
  (open = close); cl-card 18->19; `$` 4430->4454 (+24, even).
- `python3 scripts/check-glossary-coverage.py --summary` -> `glossary coverage: clean`.
- `python3 scripts/check-glossary-semantic.py`: no finding involves a link this cluster added. The
  one finding on a touched target (`"spectral-bridge" -> #berry-keating`) is present at HEAD.
- Not run (forbidden here): make deploy / make glossary-* / browser render. The change goes live
  only after `make deploy`.

## Left deliberately (with reason)
- glossary.js:1091 `\${\\sim}`: pre-existing, intentional, renders correctly. It is the only
  source of the `true` in the gate above, which also fails at HEAD.
- glossary.js:766 `#riemann-zeta`: "the open mathematics sits in the Berry-Keating / Hilbert-Pólya
  spectral program around it" is conceptual and still true. The axiom facts are in :742/:754/:1075.
- glossary.js:741 / :753 / :777 / :1074 PLAIN blocks (RH cluster): still accurate. Each says the
  problem is conditional, stated rather than proved, or an honest hypothesis.
- glossary.js:1126 PLAIN `#free-field` ("mass gap ... is just that mass m"): physics in natural
  units, not a claim about the Lean normalisation (the technical paragraph :1127 carries the 2πm note).
- glossary.js:1493 PLAIN `#lean4lean-typechecker`: "soundness facts are still carried as named axioms
  pending a toolchain release" is still true. The degenerate note is in :1494. The DIGEST's separate
  finding (IsDefEq.closedN' + T-CONST derives False over unrestricted VEnv) is NOT among the
  approved s919 outcomes, so it was not added.
- glossary.js:1002 `#mandelstam-tamm` / :1087 `#quantum-speed-limit`: no s919-false claim. The ML
  FOLLOWUPS §4 doubt about the retirement-plan sketch (Cauchy-Schwarz vs cos x ≥ 1-(2/π)(x+sin x))
  is unverified, so the "50–80 line retirement" wording is left for the owner.
- glossary.js:1482 `#godel-encoding-vexpr`: "IsDefEq / typeCheck_sound axioms live elsewhere in the
  module" is still true.
- glossary.js:1787 `#mathlib-debt`, :1898 `#trust-level`, :1902 `#axiom-debt`, :1946 `#mathlib`:
  generic registry and level definitions, still true. s919 added a third register
  (`degenerateStatementItems`) and moved RH to frontierResearchItems (level 4); no glossary entry
  claimed otherwise. Adding a register entry would be new content, not a correction.
- transferMatrix_contraction_axiom (haar repair), the instT2SpaceG₂/E₈ projections, and the
  degenerate transferMatrix_spectral_square_root_exists / wightman_forward_tube_analyticity_axiom /
  OSHamiltonian_axiom / mathlib_debt_limit_* axioms: the glossary does not mention any of them
  (grep), so nothing to correct.
- Combined closure of `neural_extends_bf_gap_detection_unconditional`: not claimed pure kernel. Two
  separate landings each removed one of its two axioms; the integrated build has not measured it.
- Published papers and their dashboard bundles (owner decision, not edited): riemann,
  yang-mills (axiom-use tables: UAT, relu_discriminatory, hermitian), objectivity-geometry (SSA
  sentence; `dashboard/src/assets/objectivity-geometry-paper.js:5`), signed-riesz (`*-paper.js`),
  gup, awareness (fig5-axiom-stratification.svg).
- Generated surfaces (regenerate, do not hand-edit): Papers/modules/*.html, .papers-db,
  .sorry-db (still lists berryKeatingConjecture_unconditional as axiom_discharged), census JSONs.

---

## Review round 1 (adversarial review, 2026-10-06): fixes

Log moved from `prose2/dashboard-glossary/EDITS.md` to the expected `prose2/dashboard/EDITS.md`.
The old path is now a relative symlink to this file. The MathLibDebt :1526 citation above was
corrected in place (marked "[corrected after review ...]"). Line numbers below are post-edit.

Extra evidence read for this round: degenerate-relabel FOLLOWUPS RQ-2 (:220-240) and §6 (:325-400);
PhysProof/Axioms/DegenerateStatements.lean:59-90; Spin10Model.lean:204-322 (DEGENERATE banners on both
inclusions, s919 scope notes on the diagram, the private axiom and `baez_huerta_commutative`, whose body
is `baez_huerta_commutative_axiom`); GrandUnification.lean:383-388, :415, :433 (conjunct 1 of
`grand_unified_proof_spin10` is `baez_huerta_commutative`; its s919 scope note says trivial homs satisfy
it); GeorgiGlashow.lean:465, :488 (`inclSM_kernel_isZ6` def, `inclSM_quotient_injective` theorem);
NeuralGapDetection.lean:97 (imports NeuralApproximation, not CybenkoLemma1; CybenkoLemma1's only importer
is PhysProof.lean:502); CybenkoLemma1.lean:15 banner; relu FOLLOWUPS :129-132 ("Consumers: NONE");
uat FOLLOWUPS :147 (capstone closure contained the UAT axiom); .refuted-axioms.json (fieldMap_map_add
refuted s903, deleted s904; map_smul proved s904 in 7659e3c22; poincareRep_domain added in 63b2c9181);
ScalarField.lean (15 top-level `private axiom` lines; the 16th grep hit, :1429, is indented inside a
docstring); RiemannHypothesis.lean:305-330 (berryKeatingConjecture HONESTY NOTE, hypothesis type
inhabited by `diagonalBerryKeatingOperator`), :989-1003; `cm_statement_forbids_rvm` is declared only in
META/s919-scope/repair/cameron-martin/{CameronMartinNonseparable,PreLandingTie,PostLandingCheck}.lean
(in the library it appears only in docstrings: GaussianMeasure.lean:833, MathLibDebt.lean);
GaussianMeasure.lean:818-841 (charFun uniqueness is a separable theorem and can fail without it).

### Finding 1 (MISSED, #spin10-gut) — fixed
- glossary.js:1246 PLAIN: appended "Since session 919 the two maps into Spin(10) are also flagged as
  too weak: as typed, a map that sends everything to the identity satisfies both, so the library's
  square does not yet say that either road is a genuine embedding." The physics sentence about the two
  routes meeting in a commuting square is kept (true of the real Spin(10)).
- glossary.js:1247: `baez_huerta_commutative` now reads "its body is the private axiom named below";
  appended a dated sentence: both inclusions registered degenerate since s919 (bare homs, trivial hom
  inhabits each, no embedding asserted; square holds for the trivial pair, so as stated
  `baez_huerta_commutative` carries no embedding content); kept as axioms pending restatement with
  injectivity for SU(5) and a Z2 kernel condition for Pati-Salam; link to #spin-group-spinor.
  Not claimed: that `baez_huerta_commutative_axiom` itself is provable (it is not in the register; it
  is jointly satisfiable by the trivial pair, which is all the text says).

### Finding 2 (MISSED, #gut / md sync / #gut-embeddings) — fixed
- glossary.js:2083 and docs/DASHBOARD-GLOSSARY.md:530: "formalizes the embeddings" -> formalizes the
  Standard Model's embedding into SU(5) (GeorgiGlashow: a real construction with kernel Z6), anomaly
  cancellation, symmetry breaking, coupling unification; the SU(5) and Pati-Salam inclusions into
  Spin(10) are homomorphism axioms registered degenerate in s919, no injectivity or kernel condition,
  so no embedding into Spin(10) is asserted (js links #spin10-gut).
- glossary.js:2082 and docs/DASHBOARD-GLOSSARY.md:528 (PLAIN of #gut, same claim, not named by the
  reviewer): "PhysProof formalizes the chain SU(5)->Spin(10)" -> "states the chain ... (so far with
  maps too weak to promise a true embedding into Spin(10), a gap flagged in session 919)". The two
  files stay textually in sync (md uses single backslashes).
- glossary.js:2203 #gut-embeddings: appended "Not every assembled fact is proved: the first conjunct of
  grand_unified_proof_spin10, the Baez-Huerta commuting square, is baez_huerta_commutative, whose body
  is a private axiom in Spin10Model.lean, and since session 919 its two inclusion maps are registered
  degenerate statements, so trivial homomorphisms satisfy the conjunct and it asserts no embedding."
  Source: GrandUnification.lean:383-388 scope note and :433 body.

### Finding 3 (#universal-approximation framing) — fixed
- glossary.js:1514: split the two files. NeuralApproximation.lean's UAT axiom is "the approximation
  theorem its capstone relies on", proved s919 (Stone–Weierstrass on ridge cosines, pure kernel, no
  Hahn–Banach / signed Riesz / discriminatory property). relu_discriminatory_axiom in CybenkoLemma1.lean
  was "separately" proved (Cybenko Lemma 1 for ReLU, pure kernel); the file was planned as a
  prerequisite of the Hahn–Banach route, is not on the route used, and no Lean declaration consumes
  it. "Neither file declares an axiom now" kept. The word "supporting" is gone.

### Finding 4 (#free-field history) — fixed
- glossary.js:1127: parenthetical now reads "this entry's earlier figure of 16 predates session 904,
  which deleted the session-903-refuted freeScalarField_fieldMap_map_add_axiom, proved
  freeScalarField_fieldMap_map_smul_axiom as a theorem, and added freeScalarField_poincareRep_domain_axiom".
  No claim about which set the original 16 was.

### Finding 5 (#hilbert-polya tension) — fixed
- glossary.js:778: "where the existence of such an operator is an honest hypothesis" -> "where the
  genuine Hilbert-Pólya operator (zeros exactly the eigenvalues) is not stated". The following sentence
  (formal structure is forward-only; its existence is the pure-kernel diagonal witness) is unchanged.

### Finding 6 (#berry-keating PLAIN) — fixed
- glossary.js:1074: "is an honest open conditional, not a proof of RH" -> "is a conditional whose formal
  content is weaker than the real conjecture, which stays open; it is not a proof of RH". This retracts
  the round-0 "Left deliberately" note that called the :1074 PLAIN still accurate.

### Finding 7 (#spin-group-spinor nit) — fixed
- glossary.js:866: "pending a restatement as genuine embeddings" -> "pending a restatement that adds
  injectivity for SU(5) and, for Pati-Salam, a Z2 kernel condition (its Lean domain is the unquotiented
  SU(4)×SU(2)×SU(2), so bare injectivity would be false)". Source: RQ-2, Spin10Model.lean:226-235.

### Finding 8 (#gaussian-measure precision) — fixed
- glossary.js:1223: "(kernel-checked in hypothesis form in a session-919 META record, outside the
  library). ZFC does not prove that conclusion if measurable cardinals are consistent (Solovay 1971),
  so, if they are, the unrestricted axiom could never have been retired by a proof." Solovay 1971 is
  the citation the GaussianMeasure.lean:838 docstring gives.

### Finding 9 (#characteristic-function PLAIN) — fixed
- glossary.js:633: "this single complex-valued function pins the whole distribution down" -> "on
  finite-dimensional or separable spaces, ... (without separability that uniqueness can fail)".
  Source: GaussianMeasure.lean:821-824 ("Uniqueness of a Borel measure from its characteristic
  functional is a separable theorem ... and can fail without it").

### Finding 10 (changelog card scope) — kept, completed, flagged for the owner
- Kept: changelog cards are this file's documented convention for glossary changes
  (`check-glossary-coverage.py` tracks card staleness; s605 "7 fixes" precedent). Removing it is a
  one-block delete of the first `<article class="cl-card">` (glossary.js:2621-2629) if the owner prefers.
- glossary.js:2624: "24 fixes" -> "27 fixes" (adds #spin10-gut, #gut, #gut-embeddings from this round).
- glossary.js:2627: added #density-operator (it was edited in round 0 but missing from the card) and
  #spin10-gut, #gut, #gut-embeddings to the degenerate-statement list. The card now links 22 entries,
  and its text "five neighbouring entries" covers the other 5 Fock entries (27 in all). "Four axioms
  provable as typed" stays four (compact_simple_classification, inclSU5_Spin10, inclPS_Spin10,
  typeCheck_sound).
- DEPLOY ORDERING (owner): do not `make deploy` this glossary until the s919 Lean landings are committed
  and the integrated full build is green. Every "since session 919 ... pure kernel / now a theorem"
  claim depends on them.

### Finding 11 (gate prints true) — left; the owner decides
- The single rendered `${` is the pre-existing escaped `\${\\sim}10^{31}$` at glossary.js:1091
  (ultimate-laptop). HEAD prints `1341271 true` with the same single occurrence. `\\mathord{\\sim}`
  would render identically in KaTeX, but the line is outside s919 scope and the reviewer defers to the
  owner. The meaningful invariant was checked instead: the rendered `${` count is 1, as at HEAD, and the
  added source lines contain no `${`.

### Finding 12 (log path / citation) — fixed (see the top of this section).

### Validation after round 1 (2026-10-06)
- `node -e "import('./dashboard/src/html/glossary.js').then(m=>{const h=m.GLOSSARY_HTML;console.log(h.length, h.includes('${'))})"`
  -> `1354259 true` (true = the single pre-existing :1091 occurrence; rendered `${` count = 1, HEAD = 1).
- Rendered string: 0 backticks. Tag balance WT (HEAD): h3 542/539 (542/539, the same pre-existing
  asymmetry from the `<h3[ >]` regex); p 1140/1140; code 2687/2687; a 2598/2598; strong 1208/1208;
  em 420/420; cl-card 19; `$` count 4468 (even; HEAD 4430).
- All `git diff -U0` added lines (41): 0 backticks, 0 `${`, 0 undoubled backslashes. Every `href="#..."`
  in the added lines resolves to an `id=` in glossary.js.
- `python3 scripts/check-glossary-coverage.py --summary` -> `glossary coverage: clean`.
- `python3 scripts/check-glossary-semantic.py` on WT vs a HEAD copy: identical finding sets (115 each);
  docs/DASHBOARD-GLOSSARY.md clean.

### Superseded round-0 statements
- "docs/DASHBOARD-GLOSSARY.md: No edit" -> it now carries the #gut edits at :528 and :530.
- "Left deliberately: :1074 PLAIN still accurate" -> fixed (Finding 6).

### Still left deliberately (round 1)
- glossary.js:1091 `\${\\sim}`: see Finding 11.
- glossary.js:1246 first half ("both live inside Spin(10) and meet in one commuting square"): true of
  the real group; the library caveat is now appended in the same paragraph.
- Spin10Model.lean header blocks (:8-10, :53-55, :61-62, :77-79) and GrandUnification.lean:62
  NARRATIVE: stale per degenerate-relabel FOLLOWUPS §6, but they are .lean files (no .lean edits in
  this round; a build is running) and feed generated surfaces.
- Papers/gup (06-capstones.tex:486-491, predrafting/03-axiom-inventory.md:37-72): published paper,
  owner decision.
