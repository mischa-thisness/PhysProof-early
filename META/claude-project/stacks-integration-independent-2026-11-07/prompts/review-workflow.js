export const meta = {
  name: 'stacks-plan-adversarial-review',
  description: 'Four-lens adversarial review of the independent Stacks integration plan draft',
  phases: [{ title: 'Review', detail: 'facts, PhysProof rules, strategy skeptic, Lean/Lake technical' }],
}
const A = args
const FIND = {
  type: 'object',
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          severity: { type: 'string', enum: ['critical', 'major', 'minor'] },
          section: { type: 'string' },
          claim: { type: 'string', description: 'the exact sentence or number in the draft that is at issue (short quote)' },
          problem: { type: 'string' },
          evidence: { type: 'string', description: 'file:line, URL+short quote, or command+output that shows the problem' },
          fix: { type: 'string' },
        },
        required: ['severity', 'section', 'claim', 'problem', 'evidence', 'fix'],
      },
    },
    overall: { type: 'string' },
  },
  required: ['findings', 'overall'],
}
const CTX = `You are an adversarial reviewer. The document under review is ${A.DOC} (an independent plan for how PhysProof, a Lean 4 physics library, should integrate Axiom Math's Stacks, a Lean formalization of the Stacks Project). Its evidence files are in ${A.E}/ (read them). PhysProof worktree: ${A.W} (HEAD 83c00cfab; read PhysProof files only here). Stacks clone (read-only, text only): ${A.R} at 5ed82d14. PhysProof's Mathlib checkout (read-only): ${A.M}. Lean toolchain sources: ${A.TC}.

Rules: Read-only. Do not edit any file. Never run lean, lake or any code from the Stacks clone; text reading and python3 -I scripts of your own in ${A.SCRATCH}/<your-label>/ are fine. Do not run git commands inside ${A.M} (it is a treeless partial clone; git log there fetches objects). Do not open META/claude-project/stacks-axiommath-review-2026-11-07*, META/codex-stacks-review-2026-11-07, META/gemini-stacks-modeling-2026-11-07, /home/mischa/.codex, ~/projects/PhysProof-scratch/claude-stacks-review-2026-11-07, other git branches, or the seat mailbox. Every finding needs concrete evidence. Try hard to REFUTE claims in the draft; do not report style nits. Report only findings you would defend. If a section survives your attack, say so in 'overall'.`
const LENSES = [
  { k: 'facts', p: `Lens: FACT CHECK. Verify every number and factual claim in sections 0-3 and 7 of the draft against the evidence files AND, for at least 12 of them chosen across sections, against primary sources (the clone, the PhysProof tree, the web pages the evidence cites). Recompute the Wilson 95% intervals in section 3 (3 of 24; 0 of 8). Check that each evidence-file citation actually says what the draft attributes to it. Flag any claim stronger than its evidence, any number that differs, and any place the draft states an unverified thing as verified.` },
  { k: 'rules', p: `Lens: PHYSPROOF RULES. Check sections 2.2, 4, 5, 6 and 9 against PhysProof's governing documents in the worktree: AGENTS.md, DIRECTIVES.md, AUTONOMY.md, docs/COORDINATION.md, docs/UPSTREAM-STRATEGY.md, docs/RIGOR-DETECTORS.md, docs/DASHBOARD-GUIDE.md, docs/REPRODUCIBILITY.md, NOTICE.md, and the scripts the draft names. Find: wrong autonomy levels, steps a worker is not allowed to do, misread precedents (quantumInfo fork, openai/math port), dashboard steps that would break listed rules, detector claims that misdescribe the scripts in W/scripts, anything that would violate the honesty rules (counts, permanent sorrys), and missing gates.` },
  { k: 'skeptic', p: `Lens: STRATEGY SKEPTIC. Argue against the draft's main conclusions. Is "no dependency now" wrong or too timid? What concrete value of Stacks for PhysProof did the draft miss (look for real hooks in the PhysProof tree: cohomology, characteristic classes, Lie theory, representation theory, category-theoretic QFT, the Math 2.0 or other companion papers under W/Papers, the dashboard atlas)? Is Layer B (detector regression set) overrated or mis-designed? Are the effort estimates plausible given what the evidence shows? Is the faithfulness sample method sound (sampling frame, what "theorem/lemma rows" excludes, reviewer bias)? Is any recommended item actually unnecessary or harmful? Give your strongest counter-arguments with evidence, and say which draft conclusions survive.` },
  { k: 'lean', p: `Lens: LEAN AND LAKE TECHNICAL. Verify the draft's technical claims against the Lean toolchain sources (${A.TC}: Lake under src/lean/lake or lib, the module system, CLI) and Mathlib sources: (1) what Lake does when a dependency pins a different mathlib rev than the root manifest (which rev wins, warnings, whether Stacks would be compiled against PhysProof's Mathlib); (2) whether Lake builds only the imported closure of a dependency; (3) whether a non-module file can import module files, and what public/private/@[expose] means for such an importer; (4) whether Mathlib.Tactic.CrossRefAttribute (in ${A.M}) supports @[wikidata]/@[dlmf] etc. as the draft says, how tagExt is read, and whether the attributes can be put on a declaration in a non-module PhysProof file; (5) that a dashboard producer could read tagExt from the built environment; (6) the claim that the census binding would hash ~1 GB of dependency source (read W/scripts/_honesty_binding.py); (7) any other Lean/Lake statement in the draft. Cite source lines.` },
]
phase('Review')
const res = await parallel(LENSES.map(l => () => agent(`${CTX}\n\n${l.p}`, { label: `review:${l.k}`, phase: 'Review', schema: FIND }).then(r => ({ lens: l.k, ...r }))))
return res.filter(Boolean)
