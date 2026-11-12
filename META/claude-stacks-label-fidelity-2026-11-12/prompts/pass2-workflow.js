export const meta = {
  name: 'stacks-label-fidelity-pass2',
  description: 'Second, independent, blind review of 32 sampled Stacks tag labels against the pinned Stacks Project text',
  phases: [{ title: 'Review', detail: '4 reviewers x 8 items, blind to the first pass' }],
}
const A = args
const SCHEMA = {
  type: 'object',
  properties: {
    items: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          tag: { type: 'string' },
          attribute_text: { type: 'string', description: 'the exact @[stacks ...] attribute as written, including its comment string or noting that there is none' },
          coverage: { type: 'string', enum: ['WHOLE', 'PART', 'SPECIAL-CASE', 'MORE-GENERAL', 'DIFFERENT', 'UNDETERMINED'], description: 'what the Lean declaration proves relative to the pinned tag statement' },
          label: { type: 'string', enum: ['LABEL-EXACT', 'LABEL-OVERSTATES', 'UNDETERMINED'] },
          content: { type: 'string', enum: ['SUBSTANTIVE', 'NEAR-CIRCULAR-OR-BOOKKEEPING', 'VACUOUS', 'FALSE-OR-MISMATCH', 'UNDETERMINED'] },
          undisclosed: { type: 'string', description: 'restrictions or extra hypotheses relative to the tag that the ATTRIBUTE STRING does not state (say where else, if anywhere, they are disclosed); "none" if none' },
          reasons: { type: 'string' },
          evidence_lines: { type: 'string', description: 'Lean file:line references and the pinned .tex file:line range you relied on' },
          confidence: { type: 'string', enum: ['high', 'medium', 'low'] },
        },
        required: ['tag', 'attribute_text', 'coverage', 'label', 'content', 'undisclosed', 'reasons', 'evidence_lines', 'confidence'],
      },
    },
    notes: { type: 'string' },
  },
  required: ['items', 'notes'],
}
const prompt = (items) => `You are an independent reviewer of tag labels in Axiom Math's "Stacks" Lean library (a Lean 4 formalization of the Stacks Project). This is a blind second review: other reviewers have looked at these items before, and you must not see or look for their verdicts.

Paths (all read-only):
- R = ${A.R}  : clone of AxiomMath/Stacks at commit 5ed82d14634e8d9576bb844c7bd4e3da66d450e7.
- M = ${A.M}  : Mathlib sources, for looking up Mathlib definitions. Do NOT run git inside M.
- T = ${A.T}  : JSON keyed by tag with the Stacks Project's own text at its pinned commit a5811b23 (fields: file, env, line_begin, line_end, statement, context_before, context_after). The full pinned LaTeX is in ${A.SP}/<file> if you need more context.

Hard rules:
1. Text reading only (cat, sed, grep, python3 -I one-liners). NEVER run lean, lake, elan or any script from R. Do not write any file. No web access is needed; use T for the source text.
2. Do NOT open anything under /home/mischa/projects/PhysProof except M, and nothing under any META directory, any other scratch directory, the seat mailbox, or /home/mischa/.codex. Do not search for earlier reviews of these tags.
3. Judge each item on its own evidence. When you cannot decide, answer UNDETERMINED; never guess. Every verdict must cite Lean file:line and the pinned .tex file:lines.

For each item (tier, tag, declaration, file, line of its @[stacks ...] attribute):
a. Read the attribute exactly as written (it may be multi-line and may include a comment string after the tag), the declaration's docstring, and the full Lean statement. Trace each non-Mathlib constant in the statement to its definition in R far enough to know it is the notion the source means and is not degenerate; say which you did not trace.
b. Read the pinned tag text in T (use context_before/after: an equation or remark tag gets its meaning from the surrounding lemma).
c. COVERAGE: relative to the pinned tag statement, the declaration proves the WHOLE tag; a PART (some clauses, one direction, one of several claims); a SPECIAL-CASE (extra restrictions or hypotheses the source does not have); something MORE-GENERAL; or something DIFFERENT.
d. LABEL, by one rule taken from the library's own CONTRIBUTING.md ("If it covers only part of the tag, say which part in the attribute's comment"): the label is the attribute and its comment string ONLY, not the docstring or module notes. It is LABEL-EXACT when (i) the attribute has no comment and the declaration proves the whole tag or something more general, or (ii) the comment accurately delimits what is proved (the right clauses, or the restriction/special case named). It is LABEL-OVERSTATES when the attribute, read alone, claims more than the declaration proves: a bare tag on a part or special case; a comment naming more clauses than this declaration proves; a comment in the source's general wording on a restricted statement; or a comment that omits a real restriction (for example a narrower domain, an extra hypothesis the source does not need). Hypotheses that the source assumes implicitly, or that are harmless typeclass or universe plumbing, do not count as restrictions.
e. CONTENT, independent of the label: SUBSTANTIVE; NEAR-CIRCULAR-OR-BOOKKEEPING (a hypothesis is equivalent to or stronger than the conclusion, or the statement is true by rfl/by construction with almost no mathematics); VACUOUS (hypotheses unsatisfiable or conclusion trivial); FALSE-OR-MISMATCH.

Return one record per item, in the order given. Items: ${JSON.stringify(items)}`
phase('Review')
const res = await parallel(A.batches.map((b, k) => () => agent(prompt(b), { label: `pass2:${k}`, phase: 'Review', schema: SCHEMA }).then(r => ({ batch: k, tags: b.map(x => x.tag), result: r }))))
const got = res.filter(x => x && x.result)
log(`batches returned: ${got.length} of ${A.batches.length}`)
return { got, missing: A.batches.map((b, k) => k).filter(k => !got.some(g => g.batch === k)) }
