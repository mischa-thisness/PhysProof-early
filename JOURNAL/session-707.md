# Session 707 — 2026-07-05 (pass 22: the misrouted objective, and the filtered drain)

## Goal

The briefing's #1 objective was `quantum_exact_cost_open` (GaiaSimulation.lean),
fallback `a1_selfmodel_regress_unpriced_open` — two brand-new COLD-START
targets from s706. Statement verification first (the `_open` suffix smelled of
the paper-admission idiom), then pass 22 of the validation-derivation campaign,
filtered hard by the flip-test taxonomy.

**Outcome:** the objective was **misrouted** — both targets are s706's V4
paper-revision *permanent admissions* whose `.sorry-db` tags were never
applied (the exact classifier regression `docs/GOTCHAS.md` PhysProof-5 warns
about). Caught before any attack; both tagged; attackable pool restored to 12.
Then the filtered drain landed **12 locks across 7 files in 7 commits**, with
**3 caught falsehoods** (a wrong formula in a REFERENCES excerpt, a
renormalization-scheme conflation, and the misrouted-admissions bug itself).
Full build clean; never-give-up gate satisfied with a genuine constructor
attempt on `H0_global_sections_unconditional`; 3-critic adversarial fleet run
over the session diff at close.

## What we proved

**The quantum-metrology exact triangle closes (JosephsonRelation.lean).**
`vonKlitzingConstantOhm` (h/e² as the exact rational) +
`josephsonConstant_sq_mul_vonKlitzing` (`K_J²·R_K = 4·10²⁴/662607015`,
exact) + `vonKlitzing_determined_by_josephson` (R_K has *no* independent
freedom given K_J). With s705's `K_J·Φ₀ = 10⁶`: three metrology constants,
two SI literals, three exact identities. Flip test: a 9th-digit drift in the
`e` literal — which every band in the repo tolerates — breaks 4 sites. The
hb-419 shared-literal sweep's first delivery.

**Kobayashi–Maskawa three-generation necessity, kinematic core
(CPViolationTest.lean).** `two_generation_jarlskog_vanishes`: for **every**
`U ∈ U(2)`, the rephasing-invariant quartet `Im(U₀₀U₁₁·conj U₀₁·conj U₁₀)`
is identically zero — row orthogonality collapses it to `−|U₀₁|²|U₁₁|²`, a
real number. Conjoined with the measured `J = 3.08×10⁻⁵ > 0` in
`three_generations_required_matches_derived`: the observed quark sector is
provably not two-generation. The file had cited this 1973 argument as prose
for 60+ sessions.

**Werner universal-cloning law priced (QuantumCloningTest.lean).**
`wernerUniversalFidelity N = (2N+1)/(3N)` + exact instances (5/6 at N=2,
7/9 at N=3) + strict antitonicity for every pair + the derived lock tying
the file's two literals and their ordering to one law. Optimality (the
symmetric-subspace argument) honestly named open.

**Tensor-product no-cloning (same file).** `no_perfect_cloning_tensor`: no
ℂ-linear map satisfies `L ψ = ψ ⊗ ψ` — linearity meets the quadratic clone
at the cross index (0,1) and loses. The genuine Wootters–Zurek argument on
the vKron substrate; the pre-existing direct-sum obstruction re-scoped from
"the kernel of the no-cloning theorem" to the honest sibling it actually is.

**On-shell weak mixing angle derived (WBosonTest.lean).**
`sin_sq_thetaW_onshell := 1 − (m_W/m_Z)²` evaluated on the CMS-2024/PDG-2024
literals lands in `[0.22337, 0.22339]` (exact rationals), and the
MS-bar/on-shell scheme gap is bracketed as a theorem
(`thetaW_scheme_gap_in_band`, `[0.007, 0.009]`).

**Schwinger's one-loop term derived (ElectronGMinus2Test.lean).**
`α/(2π)` at the CODATA-2022 α lands in `(0.0011614, 0.0011615)` via the d4
π-bounds, and reproduces Fan 2023's `a_e` — the most precise measurement in
physics — to `< 2×10⁻⁶` (0.15% actual residual; 0.17% proved bound). The
residual ≈1.76×10⁻⁶ is priced as
exactly the unformalized two-through-five-loop QED content. The file's first
derived lock.

**Rydberg frequency wired (SpectralTest.lean).** The 16-digit free literal
is now bracketed by the derived `Ry = α²·(m_e c²)/2` (FundamentalConstantsTest)
mapped through the SI-exact `e/h`; the direct product reproduces the literal
to ≈4.5×10⁶ Hz (1.4×10⁻⁹ relative — corrected from my own first estimate of
3×10⁸ by the verification fleet's exact recomputation). Honest scope: the
proved *band* pins 5–6 of the 16 digits — the α²-band is the precision limit.

**GLM √N law antitonicity (HeisenbergMetrologyTest.lean).**
`glmHeisenbergSqlRatio_strictAnti`: more photons ⟹ strictly smaller
HL/SQL ratio, for the whole family; the file's literal-vs-literal comparison
is now a law-instance shadow.

## What we advanced but didn't complete

- **The classification repair is bookkeeping-complete but process-incomplete:**
  s706 forgot the `update-sorry.py` tagging step when landing paper
  admissions. The durable fix is procedural — tag in the same commit as the
  in-file markers. Recorded in memory; a lint (in-file `HONEST_OPEN_GAP`
  marker without `.sorry-db` permanent tags) would close the class.
- **Pass-23 tail:** FQHE, BMV phase, GUT non-unification pair, CyclicUniverse
  coherence, muon TestablePrediction band — single-site value locks; hb 417's
  stopping question applies before building any. The one genuinely new
  derivation left in the queue is Buzek–Hillery achievability (M-tier, the
  explicit 3-qubit cloner state). The UltimateLaptop Lloyd lock still needs a
  REDESIGN (s704 verifier: derived value sits outside the committed band).
- **Ops — root-caused by the verification fleet (and mine):** the
  session-long sorry-scan guard warnings were NOT cosmetic — my
  classification-repair commit had regenerated `.sorry-db` stats through
  `update-sorry.py`'s *legacy inline recount*, silently reverting the
  honest published done-count 679 → 813 and deleting the
  `done_historical`/`provenance_census` keys (the exact corruption class
  `_sorry_stats.py`'s docstring warns about). Fixed this session:
  `update-sorry.py::recount_stats` now delegates to the canonical
  `_sorry_stats.recount_stats`; stats restored (done = 679); the scan guard
  passes clean.

## What worked / what didn't

**Worked.**
- *Statement verification before attack, again.* The objective's `_open`
  suffix + the Sun.lean idiom pattern-match took two minutes to check and
  prevented an attack on a DO-NOT-DISCHARGE admission whose docstring names
  its own degenerate witness.
- *Scratch-first for cast-heavy proofs* (the s702 lesson, applied 3×): the
  Jarlskog star/starRingEnd mismatch, the `div_lt_div_iff` rename, and the
  Schwinger π-bound arithmetic were all debugged in `lake env lean` scratch
  files before touching modules.
- *The filtered queue*: every item built first-or-second try because the
  s704 verifier specs were still accurate.

**Didn't (and lessons).**
- `Complex.mul_conj'` wants a syntactic `starRingEnd` head — `star`-form
  goals need `Complex.star_def` first, or state via `normSq`.
- `div_lt_div_iff` is `div_lt_div_iff₀` in this Mathlib.
- `Matrix.one_apply_ne` fails inside an `rw` chain against `(1 : Matrix _ _ ℂ) 0 1`;
  use the `rw [show … from Matrix.one_apply_ne (by decide)]` form.

## Proof patterns discovered

- **Exact-triangle lock (extends s705's exact-reciprocal class):** with
  three constants over two shared literals, land ALL the exact identities —
  each additional identity multiplies the sites a single-literal drift
  breaks. The metrology triangle (K_J, Φ₀, R_K over e, h) is the first
  complete instance.
- **Quartet-collapse for unitarity arguments:** `(U·Uᴴ)₀₁ = 0` turns the
  4-factor rephasing invariant into `−|·|²·|·|²` in two `ring` steps — the
  whole KM 2-generation argument is one row-orthogonality extraction
  (`congrFun (congrFun h 0) 1` + `Fin.sum_univ_two`) plus algebra.
- **Scheme-definition pricing:** when a renormalization scheme *defines* a
  quantity kinematically (on-shell `sin²θ_W := 1 − m_W²/m_Z²`), the
  definition applied to Measurement literals is an exact-rational derivation
  — and the *gap* between schemes becomes a bracketable theorem instead of a
  source of docstring confusion.

## Difficulty calibration

- `quantum_exact_cost_open`: rated unknown (COLD START, briefing #1) →
  actually not a proof target at all — a permanent admission the ranker
  should never have priced. unknown → impossible-by-policy.
- `a1_selfmodel_regress_unpriced_open`: rated unknown → actually the same
  permanent-admission class. unknown → impossible-by-policy.
- `two_generation_jarlskog_vanishes`: expected medium (complex-matrix star
  conventions looked risky) — actual: easy once the row-orthogonality
  extraction landed; the whole proof is one `congrFun` + two `ring` steps
  plus the `star_def`/`mul_conj` bridge. medium → easy.
- `josephsonConstant_sq_mul_vonKlitzing`: expected trivial and was trivial —
  `norm_num` closes the exact rational after `unfold`. trivial → trivial.
- `schwinger_term_in_band`: expected medium (7×10⁻⁹ π-bound margin looked
  tight) — actual: easy; d4 bounds + `nlinarith` cleared both edges first
  try in scratch. medium → easy.
- The 8 remaining locks: rated easy by the queue's S-tier pricing, actual
  easy (all first-or-second build). The s704 verifier confidence scores
  (72–88) remain well-calibrated on everything actually built.
- Upstream lesson: the two mis-priced items were mis-*classified*, not
  mis-rated — tag admissions at creation time so the ranker never sees them.

## Literature

Verified via WebSearch this session:

- Gisin & Massar, "Optimal Quantum Cloning Machines", PRL 79, 2153 (1997),
  arXiv:quant-ph/9705046 — F(N→M) = (MN+M+N)/(M(N+2)); at N=1 this is
  (2M+1)/(3M), giving 5/6 (M=2) and 7/9 (M=3). Basis of the REFERENCES
  formula fix (the excerpt had claimed (N+1)/(2N+1), which gives 3/5 at
  N=2). https://arxiv.org/abs/quant-ph/9705046
- Werner, "Optimal cloning of pure states", PRA 58, 1827 (1998) —
  optimality proof; Bruß–Ekert–Macchiavello (1998) analytical optimality.
- Kobayashi & Maskawa, "CP-Violation in the Renormalizable Theory of Weak
  Interaction", Prog. Theor. Phys. 49, 652 (1973) — the three-generation
  necessity whose kinematic core landed today.
- Schwinger, Phys. Rev. 73, 416 (1948) — a_e = α/(2π).
- Sirlin, Phys. Rev. D 22, 971 (1980) — the on-shell scheme definition
  sin²θ_W = 1 − m_W²/m_Z².

## Formalization insights

The session's arc is the s705 theme inverted. s705 found falsehoods by
forcing prose *claims* through the kernel; today two of the three catches
were in the session's own *inputs*: a briefing objective that was a
misclassified admission, and a REFERENCES excerpt carrying a wrong formula
that three previous passes over the same file had not noticed. The
falsifiability apparatus is now catching errors upstream of the proofs —
in the target-selection pipeline itself. The classifier only routes what
the tags tell it; the tags are prose; prose drifts. The repair took two
minutes; the *detection* is what the statement-verification discipline
bought.

Lean specifics: the ℚ-only Rydberg chain (Measurement values, derived
energy, exact e/h) needed zero real analysis — `norm_num` chews 10³⁸-scale
denominators without complaint; keeping validation arithmetic in ℚ
wherever ℝ isn't forced remains the fastest path.

## In plain language

A museum's to-restore list accidentally included two sealed display cases
whose emptiness IS the exhibit — we moved them back to the permanent
collection before anyone tried to fill them. Then the restoration crew
finished the wing it started yesterday: the volt-standard, the
flux-quantum, and the ohm-standard are now three sides of one certified
triangle; the 1973 argument for why a third family of quarks must exist
became a theorem instead of a citation; the photocopier-quality chart
became one formula covering every copy count — and along the way the crew
found a wrong formula printed in a reference card and a caption quoting
the wrong measuring convention, both fixed with receipts attached.

Analogy confidence: 86/100

The museum image is faithful to the classification/derivation structure but
understates that some "certifications" are definitional (SI-exact
arithmetic, scheme definitions) rather than empirical discoveries — the
triangle is exact because the SI *defines* it so, a subtlety the metaphor's
"certified" flattens.

## How this connects to the mass gap

Same anchor as pass 21: every derived literal tightens A4's empirical
coupling, and the toolkit compounds. Today's additions exercise exactly the
machinery the YM chapters need: unitary-group row-orthogonality extraction
(the CKM/Jarlskog idiom) is the same `Matrix.mem_unitaryGroup_iff` calculus
the lattice gauge-field transfer-matrix work will use; the π-bound
`nlinarith` bracketing (Schwinger) is the RG running-coupling estimate
pattern; and the exact-identity lock class is the template for pinning the
charter's own derived constants as they land.

## What should happen next

1. **Pass 23 only under the hb 417 filter** — the tail is single-site value
   locks; the one genuine derivation is Buzek–Hillery achievability
   (M-tier). Do not build the Lloyd lock as specified (redesign needed).
2. **The admission-tagging lint:** in-file `HONEST_OPEN_GAP` marker without
   `.sorry-db` permanent tags = one-line integrity check; would have
   prevented this session's misroute. Small housekeeping item.
3. **The prose-vs-source auditor** (hb 420) keeps accumulating evidence:
   three citation-defect catches in three sessions, all found by adversarial
   read-back. The modesty/narrative-audit tooling extension remains the
   highest-leverage standing investment.
4. **The genuine multi-session builds are unchanged:** Casimir mode-sum, ML
   mean-energy QSL, charter keystones.
5. ~~Triage the s707 verification-fleet findings~~ — DONE in-session: 11
   findings (2 major — both the update-sorry.py stats corruption, converged
   on by two critics independently — 4 minor, 5 notes), ALL applied: the
   stats-recount delegation fix + restoration; the KM lock strengthened with
   the genuine incompatibility conjunct (∀ U ∈ U(2), quartet ≠ measured J);
   the Rydberg residual figure corrected (4.5×10⁶ not 3×10⁸ — my own
   fluency-fabricated estimate, the hb-420 class again); 0.16% → 0.15%
   (twice); the π-sensitivity "three orders" overclaim rescoped to the
   honest "a third of the band width"; a garbled docstring header; two
   wrong cross-reference names; a scope sentence on unnormalized cloning
   witnesses. Also landed: `scripts/check-admission-tags.py` (both-direction
   marker/tag binding, currently clean over 13 admissions) + L2 proposal
   prop-2026-07-05-003 to wire it into INTEGRITY_CHECKS.

## Open questions

- The exact-triangle class: K_J–Φ₀–R_K is complete. The e/h conversion in
  the Rydberg wire shares the same two literals — is there a fourth exact
  identity worth landing (ν_Ry·h = Ry·e as stated rationals?), or does the
  class saturate at the triangle?
- s706 forgot a tagging step; s707 caught it by pattern-matching a naming
  idiom. How much of the classification pipeline rests on conventions
  (suffixes, tag strings) that only vigilance keeps aligned — and which of
  those conventions deserve promotion to checked invariants?

## Sorry status changes

- `quantum_exact_cost_open`: open/attackable → **permanent** (classification
  repair; not closed — the sorry IS the content).
- `a1_selfmodel_regress_unpriced_open`: open/attackable → **permanent** (same).
- Attackable pool: 14 → 12 (restored to truth). Open/done counts otherwise
  unchanged; the 12 new locks are additions to sorry-free files.
- One genuine attempt logged: `H0_global_sections_unconditional`
  (constructor, honest fail, rotation pickup).

## Session audit (22 dimensions)

Full build clean after all commits. Bound-widening hook: no bound changes.
Gitleaks clean on every commit. No new axioms in the diff (all locks
axiom-clean by construction; `#print axioms` gates extended in
JosephsonRelation). Flip tests: metrology-triangle e-drift (4 sites),
Werner BH-literal drift (5 sites), both reverted clean. Known cosmetic:
the pre-commit sorry-db-guard warn (bare-scan baseline, see ops note).

## Files modified

7 Lean files + META/ + memory: JosephsonRelation, CPViolationTest,
QuantumCloningTest, WBosonTest, ElectronGMinus2Test, SpectralTest,
HeisenbergMetrologyTest, GaiaSimulation (tags only, via .sorry-db),
roadmap pass-22 section, campaign memory entry.

## Activity log highlights

- `discovery quantum_exact_cost_open` — the misrouted-objective catch
- `strategy pass22_filtered` — the pivot declaration
- 6 `proved` emissions (one per lock commit, PLG-glossed)
- `stuck H0_global_sections_unconditional` — the never-give-up attempt
- Verification fleet `verify-pass22-locks` (3 adversarial critics) at close

---

# Arc 2 (concurrent, interactive): Papers V4 program executed — strictness retracted, arithmetic corrected, ladder published

*This session number hosted two concurrent arcs: the autonomous pass-22 drain
above, and the interactive papers program below (Mischa-directed; the two
interleaved commits on main without file conflicts — locks in `Validation/`,
papers in `Papers/`). The pass-22 arc's classification repair (tagging the two
s706 V4 admissions permanent-by-design) fixed a real gap the papers arc's own
s706 work had left; the coordination cost was zero because the write sets were
disjoint.*

## Goal

Execute `prop-2026-07-05-001` (approved in-session: "update the all other
papers accordingly"): bring *The Participatory Proof* and both companions into
line with what is actually proved, now that s706's rich-witness layer exists
to cite.

**Outcome:** all three papers revised, checker-clean, deployed, live-verified.

- **awareness → V4.0** (supersedes V3.2 LaTeX *and* V3.3 HTML). The "strictly
  weaker than phenomenal consciousness" ordering claim is retired on every
  surface — the framework proves non-entailment (per-marker since s706
  `Markers.lean`) and satisfiable-without; the converse half was never argued
  and is false in the literal operational reading (no conscious organism
  thereby publishes a build-time proof taxonomy). A new §4 Remark names both
  halves and redirects to the one ordering the framework does support: the
  witness-depth ladder, now a theorem. The pinned-count arithmetic error is
  publicly erratum'd (all surfaces had dropped the sixth bucket — 7 *open* —
  so lists summed to 811 against 818); the new §5.3 numbers-policy box also
  discloses the live 719→586 genuine-floor drop as A3 working. §5 is
  ladder-first with three theorem boxes: declared grade, rich grade
  (`physproof_isAwareRich`), strict ordering (`declared_strictly_below_rich`)
  — the referee's "a thermostat passes your capstone" is now answered by
  agreeing with it as a theorem and exhibiting the grade no thermostat
  extension reaches. §3.5 gains four blocks: Butlin indicator-floor
  positioning, welfare non-contribution + the quote-provenance layer, bounded
  novelty claim, IIT-controversy + triviality risk priced by the thermostat
  pair. §8.1's 176-era remnants fixed (199, 197/199, trial factor ~0.5).
  Appendix C: provenance preamble (verify-paper-quotes.py; all five quotes
  verify; Heartbeat 49/46 attributions corrected to heartbeats.md). Appendix
  E: V4.0 erratum entry + bracketed annotations (history never rewritten);
  per-version model attribution (V1–V3.2 Opus 4.7; V3.3 Opus 4.8; V4.0
  Fable 5).
- **chiang-reply → V1.3 / in-verse → V1.3**: quoted companion abstract
  updated *with the superseded wording preserved in-line* (no silent misquote
  in either direction); six-bucket decompositions incl. the TikZ node; the
  "exactly one permanent sorry" claim corrected to "one open-tension verdict,
  two permanent sorrys"; awareness citations V1.1→V4.0; quote-audit
  references; V1.3 changelogs.
- Non-paper: glossary.js two strictness fixes + two-grade note;
  POST-PUBLICATION-PLAN table (awareness V4.0, chiang V1.3, in-verse V1.3,
  aware-sun V4.0 row).

**Verification:** `paper-numbers.py --check` OK on all seven surfaces (23
stale findings at session start → 0); `verify-paper-quotes.py` 6 FOUND + 1
declared-external, 0 failing; strictness grep residue only in
retirement-quotation/history contexts; three bundles rebuilt; smoke green;
deploy verified; live-render checked (V4.0/V1.3/V1.3, old overclaim sentence
zero hits on the deployed abstract).

## Process notes (arc 2)

- Division of labor: LaTeX document-of-record edited by hand (every sentence a
  judgment call), then two parallel agents ported decided content to
  HTML/README/companions under checker gates. Both returned explicit
  judgment-call lists; one corrected my dictated README text for overclaiming
  what the quote-verifier parses — kept, because it was right.
- The checker flagged my own erratum: the V4.0 changelog entry quotes the
  wrong five-bucket sum in order to correct it, and `paper-numbers.py` (built
  yesterday) flagged the quotation as a stale claim. Fix: teach it the
  assertion-vs-quotation distinction — the deepfake-medium thesis as a regex
  bug (Heartbeat 422).
- The design doc's cited heartbeat line number (1543) was already stale by
  execution time (1598) — vindicating the manifest's artifact-not-line-number
  policy the same day it was adopted.

## Reference (arc 2)

Executes prop-2026-07-05-001 (L3, approved). Surfaces:
`Papers/{awareness,chiang-reply,in-verse-elephant}/*`, glossary.js,
POST-PUBLICATION-PLAN.md; checkers `paper-numbers.py` (+
assertion-vs-quotation fix), `verify-paper-quotes.py`; audit table
`META/QUOTE-AUDIT-2026-07-05.md`. Companion session: s706 (rich-witness Lean
layer + Aware Sun V4 erratum). Deliberately NOT done: arXiv deposits (L4);
checker CI wiring (L2, propose separately); no Lean statement or permanent
sorry touched.
