export const meta = {
  name: 's913-stone-verify',
  description: 'Adversarially verify the s913 Stone retirement + converse-support landing (kernel, identifications, prose sweep of every surface, counts), then refute every finding',
  phases: [
    { title: 'Lenses', detail: 'retire, support, identify, prose, counts, mutate — lock-free Lean probes' },
    { title: 'Refute', detail: 'one adversarial refuter per non-info finding' },
  ],
}

const ROOT = '/home/mischa/projects/PhysProof'
const OUT = 'META/s913-stone-verify'
const LANDING = args && args.commit ? args.commit : 'HEAD'
const BASE = args && args.base ? args.base : 'HEAD~1'

const COMMON = `
You are verifying a landing in the PhysProof Lean 4 + Mathlib repository at ${ROOT} (work ONLY from that directory; always prefix shell commands with "cd ${ROOT} &&").

WHAT LANDED (commit ${LANDING} on main; the tree before it is ${BASE}; see "git show --stat ${LANDING}" and "git diff ${BASE} ${LANDING}"):
- STONE. The axiom stones_theorem_bijection_nontrivial_axiom (PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean) was retired to a THEOREM with the same name and statement (¬ Subsingleton H → StonesBijectionNontrivialProperty H _hH). StonesTheorem.lean now imports BorelGradeUnbounded.lean. New section StonePortB: BorelPVM.stoneOpB / stoneUnitaryB / stoneGroupB (the Borel-grade group ∫ e^{itλ} dE), BorelPVM.norm_offDiagOpB_sub_unbOpB_sq, BorelPVM.generator_stoneGroupB ((stoneGroupB E).generator = unbOperatorB E idℂ), StronglyContUnitaryGroup.eq_of_generator_eq (+ toClm_apply_eq_of_generator_eq, generator_injective, hasDerivAt_orbit, phaseGroup/trivialGroup/exists_ne), stonesEquivB (A ↦ stoneGroupB of the lifted Borel PVM of A, inverse the generator), spectralUnitaryOp_eq_offDiagOpB and spectralUnitaryGroup_eq_stoneUnitaryB (the all-sets group IS the Borel group of the restriction). stones_theorem_unconditional (the full bijection) is now pure kernel. Built as probes in META/s913-stone-port/ (group, uniq, generator, bijection, skeptic).
- SUPPORT CONVERSE. BorelGradeUnbounded.lean §12: BorelPVM.scalarPVMMeasureB_offDiagOpB (μ_{T_g y} = ‖g‖²·μ_y), offDiagOpB_unbOpB / unbOpB_offDiagOpB (product rules), bandInvSym, bandInv_left_inverse / bandInv_right_inverse, mem_resolventSet_of_proj_Ioo_eq_zero (a zero band puts l in the resolvent set), mem_spectrum_unbOperatorB_idℂ_iff (σ(∫λdE) ∩ ℝ = supp E). In Targets/ItFromBitBridge.lean: spectralMeasure_supportsSpectrum and spectralMeasureB_supportsSpectrumB (the two support predicates are theorems of every structure), companions with hE_support discharged (spectrum_avoids_gap_unconditional, it_from_bit_bridge_unconditional, spectrum_avoids_gapB_unconditional, it_from_bit_bridgeB_unconditional, bit_implies_it_of_uniform_gap), the Borel-grade twin spectralMeasureB_vanishes_off_spectrum(_Ioo), and a positive instance on the number operator (numberOperatorMax_*), with a new import of DiagonalOperatorSpectrum. Built as probes in META/s913-support-converse/.
- IDENTIFICATIONS. BorelGradeUnbounded.lean §11b: BoundedTransformLift.resolvent_eq_integralBoundedB_of_representsBW(') / resolvent_eq_offDiagOpB_of_representsBW / resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded (B19), unitClip, inner_offDiagOpB_unitClip, boundedTransformClm_eq_offDiagOpB, boundedTransform_toClm_eq_offDiagOpB (B20).
- LEDGER/ROOT. PhysProof/Axioms/MathLibDebt.lean: the Stone entry removed from mathlibDebtItems (RETIRED s913 comment). PhysProof.lean: assert_axiom_retired + assert_pure_kernel on the Stone theorem and pure-kernel pins on the new headlines.
- PROSE. StonesTheorem.lean (the theorem docstring, the case-split header, the s336 postmortem, Path β paragraph, stones_theorem_unconditional docstring and guards), BorelGradeUnbounded.lean header (NARRATIVE items 11-12, Why born identified, Placement, Honest scope), ItFromBitBridge.lean (section "The support hypothesis, discharged"), docs/YANG-MILLS-CONSTRUCTION.md (Layer 1 bullets, build-queue item 1, revision log).
- Background: earlier s913 fleets: META/s913-verify/, META/s913-land-verify/ (their prose/counts findings were already acted on in commits after 07093f129).

HARD RULES
1. NEVER edit tracked files (anything outside ${OUT}/). Never commit, never push, never run "lake build", "bash scripts/lake-build.sh", "make integrity", "make end", or any deploy. You may only CREATE files under ${OUT}/<your-lens>/. Scripts that REWRITE tracked report files (e.g. scripts/axiom-stratification.py writes .axiom-stratification.json) may only be run in a way that does not overwrite tracked files (redirect/monkeypatch the output path, or copy the script's logic) — the s913 counts lens regenerated tracked files and a refuter flagged it.
2. Lean probes: write a .lean file under ${OUT}/<your-lens>/ and compile it with EXACTLY:
     cd ${ROOT} && timeout 300 lake env lean -DmaxHeartbeats=500000 ${OUT}/<your-lens>/<file>.lean
   Lock-free, reads the current oleans (a full build ran green at ${LANDING}). ONE probe at a time; no single probe over timeout 300 (split it). Import the smallest module that has what you need. NEVER name a file with "Probe" in it; use names like lensX_01_topic.lean.
3. Labels: every claim is KERNEL-CHECKED (a probe compiled rc=0, no "declaration uses 'sorry'", #print axioms quoted) or REASONED (say why). A mutant is a FALSITY CONTROL only once its mutated statement is kernel-refuted; a mutant that merely fails to elaborate is a route-sensitivity kill.
4. CHECKPOINT PROTOCOL (mandatory). FIRST ACTION: mkdir -p ${OUT}/<your-lens> and cat ${OUT}/<your-lens>/findings.md ${OUT}/<your-lens>/progress.md if they exist; continue from NEXT. Append each finding to findings.md the moment you establish it. Rewrite progress.md with DONE/NEXT after each step. Write ${OUT}/<your-lens>/.done as the very last action.
5. A reported skip beats a stall: if something cannot be checked in two attempts, record it UNCHECKABLE and move on.
6. Severity: critical (a landed statement is false, a proof is circular/vacuous, an axiom or sorry is hidden), high (a docstring or published claim is false; an unidentified live spelling; a gate that cannot fail), medium (stale or overstated prose; a missing identification; a duplicate lemma), low (wording, location, cosmetic), info (confirmation, context).
7. Honesty: report what is true, including that everything checks out. Do not invent findings.

Your final answer is the structured output: findings (id, severity, title, claim, evidence, status, location file:line, suggested_fix) and a one-paragraph summary.
`

const FINDINGS_SCHEMA = {
  type: 'object',
  properties: {
    summary: { type: 'string' },
    findings: { type: 'array', items: { type: 'object', properties: {
      id: { type: 'string' }, severity: { type: 'string', enum: ['critical', 'high', 'medium', 'low', 'info'] },
      title: { type: 'string' }, claim: { type: 'string' }, evidence: { type: 'string' },
      status: { type: 'string', enum: ['KERNEL-CHECKED', 'REASONED', 'UNCHECKABLE'] },
      location: { type: 'string' }, suggested_fix: { type: 'string' } },
      required: ['id', 'severity', 'title', 'claim', 'evidence', 'status', 'location', 'suggested_fix'] } },
  },
  required: ['summary', 'findings'],
}

const VERDICT_SCHEMA = {
  type: 'object',
  properties: {
    refuted: { type: 'boolean' },
    corrected_severity: { type: 'string', enum: ['critical', 'high', 'medium', 'low', 'info', 'none'] },
    reasoning: { type: 'string' }, evidence: { type: 'string' },
    corrected_claim: { type: 'string' }, corrected_fix: { type: 'string' },
  },
  required: ['refuted', 'corrected_severity', 'reasoning', 'evidence', 'corrected_claim', 'corrected_fix'],
}

const LENSES = [
  { key: 'retire', prompt: `
YOUR LENS: "retire" (directory ${OUT}/retire). Kernel-level verification of the Stone retirement.
R1 statement identity: the axiom text at ${BASE} vs the theorem at ${LANDING}, textually and in the kernel (prove each statement from the other; check the Pi-types are defeq after universe pinning).
R2 closure: #print axioms of stones_theorem_bijection_nontrivial_axiom, stones_theorem_unconditional, every StonesBijectionNontrivialProperty.* Path-β projection, stonesEquivB, and every declaration the census at ${BASE} (.axiom-closure-census.json via git show) listed as a carrier of the Stone axiom — all must be the kernel three.
R3 root gate: plant "axiom PhysProof.stones_theorem_bijection_nontrivial_axiom : True" in a leaf importing only PhysProof.Util.AxiomCarriers and show assert_axiom_retired fails; confirm the root imports StonesTheorem so the root gate is non-vacuous.
R4 sign convention and content: at E = BorelPVM.dirac a (on ℂ or any nontrivial H), stoneGroupB acts as multiplication by e^{ita} and its generator is a·id; stonesEquivB is not constant (two operators with different groups). Kernel-check.
R5 mutation: plant one semantic mutant in eq_of_generator_eq and one in generator_stoneGroupB (e.g. conclude generator = unbOperatorB E (fun t => -(t:ℂ))) and confirm both die; kernel-refute the mutated statements.
R6 anything else: hidden [Nontrivial H] where none is needed, the case split in stones_theorem_unconditional (still needed?), downstream consumers of stones_theorem_unconditional that now become pure kernel (grep + #print axioms).` },
  { key: 'support', prompt: `
YOUR LENS: "support" (directory ${OUT}/support). The converse support lemma and its consumers.
S1 recompile-level: #print axioms on every §12 headline, the two support theorems, the five companions, the Borel twin, the positive instance.
S2 content: the companions are exactly the originals with hE_support removed (compare #check output of each pair; the companion must not have any other hypothesis changed). bit_implies_it_of_uniform_gap is bit_implies_it_unconditional minus hE_support.
S3 non-vacuity: on numberOperatorMax, 1 ∈ σ and every band around 1 has nonzero projection; 1/2 ∉ σ and a band around 1/2 has zero projection (both halves of σ = supp E on ONE operator). Kernel-check.
S4 downstream: which theorems in the tree take SpectralMeasureSupportsSpectrum(B) as a hypothesis (grep: BandGap.lean band_gap_it_from_bit, YangMillsMassGap.lean yang_mills_it_from_bit, others)? For each, kernel-check that the hypothesis can now be discharged with the new theorem (write the discharged form as a probe); report which would benefit from a companion.
S5 CorrelationDecay.lean (~1463-1469) takes an hcalc hypothesis whose consequent the vanishing theorem now discharges from spectral emptiness: kernel-check whether the hypothesis can be weakened, and report.
S6 mutation on mem_resolventSet_of_proj_Ioo_eq_zero (move the band off l; drop 0 < ε) with kernel refutations.` },
  { key: 'identify', prompt: `
YOUR LENS: "identify" (directory ${OUT}/identify). Spellings of ∫ f dE after this landing.
I1 the new spellings: stoneOpB / stoneUnitaryB / stoneGroupB (Borel grade) vs spectralUnitaryOp / spectralUnitaryGroup (all-sets) — identified by spectralUnitaryOp_eq_offDiagOpB and spectralUnitaryGroup_eq_stoneUnitaryB; check both. Is there any other construction of e^{itA} in the tree (grep "exp", "UnitaryGroup", "timeEvolution", "spectralStronglyCont", HilleYosida, CalculusIdentification) that is not identified with stoneGroupB? Kernel-check what you can.
I2 stonesEquivB vs the conditional-form stones_theorem and stones_theorem_forward_borel(_unconditional): is the forward group of stones_theorem_forward_borel_unconditional (over a legacy SpectralMeasure) equal to stonesEquivB's group for the same operator? Kernel-check if feasible (it should follow from spectralUnitaryGroup_eq_stoneUnitaryB + spectral uniqueness).
I3 §11b B19/B20 as landed: statements and pins; resolventAtI / gramResolvent / T_comp_gramResolvent_clm (PVMBridge.lean) — can any be identified with offDiagOpB in a few lines now? Probe one.
I4 duplicates: any new lemma that duplicates an existing one (grep by statement shape: norm_offDiagOpB_sub_unbOpB_sq, expFun_norm_one, mem_unbDomainB_idℂ_iff, stoneQuotFun_measurable, symTrunc_eq_indicator_mul, proj_compl_apply_of_proj_eq_zero, mul_bound_of_le...).` },
  { key: 'prose', prompt: `
YOUR LENS: "prose" (directory ${OUT}/prose). Every surface that now misdescribes the landing.
P1 changed prose: enumerate every claim in the prose changed by ${LANDING} (git diff ${BASE} ${LANDING}) and check each against the tree (names resolve, line/section references, session numbers, counts).
P2 the tree-wide sweep: git grep -n for stones_theorem_bijection_nontrivial_axiom, "Stone.*axiom", "Mathlib-debt axiom" near Stone, SpectralMeasureSupportsSpectrum, hE_support, "support hypothesis", "vanishes_off_spectrum" across ALL non-historical surfaces: *.lean docstrings/comments, docs/*.md, README.md, ROADMAP.md, CLAUDE.md, the always-load manuals, Papers/*/index.html and their drafts/*.tex, Papers/modules/*.html AND the .papers-db records (JSON; the served copy), dashboard/src (glossary.js, assets/*-paper.js bundles), scripts/*.py registries, .claude/skills. JOURNAL/, META/, reports/, dated .file-confidence-shards and predrafting/ are historical — list but do not flag. For each live hit, classify: STALE (now false), OK, or HISTORICAL; for STALE give the exact replacement text. For published papers (Papers/*/index.html) the convention is a version bump + a Version-history entry + bracketed in-line "[V0.x annotation: ...]" at each site, never a silent rewrite; for .papers-db module pages, edit the record and the HTML twin identically. Do NOT re-assert unverified superlatives (e.g. "the first such result in any formal-methods system") — say they were not re-verified.
P3 the dashboard glossary and any count or badge that names the number of Mathlib-debt axioms or the Stone axiom.
P4 kernel-check at least the two central prose claims: "stones_theorem_unconditional is pure kernel" and "the statement is unchanged".` },
  { key: 'counts', prompt: `
YOUR LENS: "counts" (directory ${OUT}/counts). Honest-count and gate numbers. NEVER overwrite tracked files: run producers with their output redirected into ${OUT}/counts/ (copy the script and change the output path, or monkeypatch), and compare against the committed copies at ${BASE}.
C1 stratification: axioms total and by_level before/after (expected: the Stone axiom gone; nothing else moves; the ledger parse reads 54 entries); run scripts/_ledger_lists.py --self-test.
C2 census: make axiom-carriers equivalent into your dir if possible (or a Lean #print axioms sweep of the former carriers); which declarations became pure kernel.
C3 proof-kind buckets and trust-weighted headline: expected changes and their causes (a retired axiom that was a discharge target moves axiom_discharged counts; say which).
C4 release-audit --pillar yang-mills and --pillar riemann (the Stone axiom was in riemann/YM prose): blocker lists before/after, via a monkeypatched stratification path.
C5 detect-allsets-quantification.py KNOWN_LEGACY entry for the Stone axiom: annotate-in-place convention (dormant tripwire) — is the entry annotated? detect-modesty-drift.py: does it see this retirement (the name ends in _axiom and is now a theorem: retired-in-place)?` },
  { key: 'mutate', prompt: `
YOUR LENS: "mutate" (directory ${OUT}/mutate). Mutation testing of the landed headlines as they sit in the tree (copy each declaration verbatim into a probe as a _m copy importing the landed modules, then plant single semantic mutants): stones_theorem_bijection_nontrivial_axiom (conjunct changes), BorelPVM.generator_stoneGroupB (symbol changes), StronglyContUnitaryGroup.eq_of_generator_eq (hypothesis changes), BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero (band changes), spectralMeasure_supportsSpectrum, BoundedTransformLift.boundedTransformClm_eq_offDiagOpB (symbol changes), spectralUnitaryGroup_eq_stoneUnitaryB (t ↦ −t). For each: does the proof die inside its own declaration, and is the mutated statement kernel-refuted (falsity control) or true (uninformative mutant)? First run an instrument check (a planted-false control must fail).` },
]

const refutePrompt = (f, lensKey) => `
${COMMON}
YOUR ROLE: adversarial REFUTER of one finding from the "${lensKey}" lens. Directory: ${OUT}/refute-${lensKey}-${f.id}/ (use it for probes and your own findings.md/progress.md/.done, same checkpoint protocol).
Try hard to REFUTE the finding below: reproduce its evidence independently, check its cited locations, check whether its claim is overstated, mis-located, or already addressed in the tree, and check whether its SUGGESTED FIX is itself correct (a fix that cites a nonexistent declaration, overclaims, or would itself write a new false statement is a defect of the finding). Default to refuted=true only if you actually find the claim wrong; if it reproduces, say refuted=false and give the corrected severity and the corrected fix text.
FINDING:
${JSON.stringify(f, null, 2)}
Return the structured verdict.`

const results = await pipeline(
  LENSES,
  l => agent(COMMON + l.prompt, { label: `lens:${l.key}`, phase: 'Lenses', schema: FINDINGS_SCHEMA, model: 'fable', effort: 'high' }),
  (res, l) => {
    if (!res) return { lens: l.key, summary: 'LENS FAILED (no result)', findings: [] }
    const actionable = (res.findings || []).filter(f => f.severity !== 'info')
    log(`lens ${l.key}: ${res.findings.length} findings, ${actionable.length} to refute`)
    return parallel(actionable.map(f => () =>
      agent(refutePrompt(f, l.key), { label: `refute:${l.key}:${f.id}`, phase: 'Refute', schema: VERDICT_SCHEMA, model: 'fable', effort: 'xhigh' })
        .then(v => ({ ...f, verdict: v }))
    )).then(verified => ({
      lens: l.key, summary: res.summary,
      info: (res.findings || []).filter(f => f.severity === 'info'),
      verified: verified.filter(Boolean),
    }))
  },
)
return results
