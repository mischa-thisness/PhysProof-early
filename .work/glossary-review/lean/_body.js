
function chunk(a, n) { const o = []; for (let i = 0; i < a.length; i += n) o.push(a.slice(i, i + n)); return o }
const batches = chunk(TERMS, 6)
log(`Lean glossary: ${TERMS.length} terms in ${batches.length} batches of <=6`)

const GEN_SCHEMA = {
  type: 'object',
  properties: {
    entries: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          slug: { type: 'string' },
          svg: { type: 'string' },
          plain: { type: 'string' },
          technical: { type: 'string' },
        },
        required: ['slug', 'svg', 'plain', 'technical'],
      },
    },
  },
  required: ['entries'],
}

const VER_SCHEMA = {
  type: 'object',
  properties: {
    complete: { type: 'boolean' },
    entries: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          slug: { type: 'string' },
          verdict: { type: 'string' },
          issues: { type: 'array', items: { type: 'string' } },
          svg: { type: 'string' },
          plain: { type: 'string' },
          technical: { type: 'string' },
        },
        required: ['slug', 'verdict', 'svg', 'plain', 'technical'],
      },
    },
  },
  required: ['complete', 'entries'],
}

const RULES = [
  'HOUSE TEMPLATE — each entry has exactly three string fields:',
  '1) svg: a complete <svg> metaphor icon. It MUST open with EXACTLY: <svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"> and have NO width or height attribute anywhere.',
  '   Colours ONLY from these theme tokens, NEVER a hardcoded hex / rgb / named colour: currentColor (the accent), var(--accent2), var(--ok), var(--warn), var(--bad), var(--fg-dim), var(--rule), var(--heading).',
  '   Convention: fill="currentColor" stroke="none" for a solid dot; stroke="var(--ok)" for a genuine / true / correct element; stroke="var(--bad)" (often with stroke-dasharray) for a false / forbidden / open element; var(--fg-dim) or var(--rule) for scaffolding / axes; var(--heading) for the focal object. Use 6-14 elements composed inside x,y in [8,72], visually balanced. It MUST be a genuine visual metaphor for THIS specific term, not generic decoration.',
  '2) plain: the analogy, as the inner HTML of a <p>. EXACTLY 3 to 5 sentences. Open with a concrete everyday analogy, THEN say what the term actually is and why it matters in PhysProof. Use <strong>...</strong> for the term name and key phrases, <code>...</code> for Lean syntax. Math in $...$ with NORMAL single-backslash LaTeX (e.g. $\\ell^2$, $A \\to B$) — do NOT double backslashes. No first person.',
  '3) technical: the precise definition, as the inner HTML of a <p>. 1-3 sentences, accurate, NO overclaiming. Cross-link related terms as <a href="#slug">text</a> using ONLY slugs in ALLOWED; honour the cross-links named in the term hint.',
  'HARD RULES (violations are rejected): NO backtick and NO ${ anywhere; every $ matched (even count) within plain and within technical; every href="#x" has x in ALLOWED; plain is 3-5 sentences; the svg opener is exact with no width/height. Be HONEST about what each construct does (e.g. sorry is the kernel escape hatch recorded as the sorryAx axiom; a tactic proves only what it proves; an axiom is asserted, not proved).',
].join('\n')

function termLines(batch) {
  return batch.map(t => `- slug: ${t.slug}\n  title: ${t.title}\n  hint: ${t.cover}`).join('\n')
}

function genPrompt(batch) {
  return [
    'You are a science illustrator and Lean 4 / Mathlib expert writing entries for the PhysProof dashboard glossary, read by a physics or CS sophomore who may not know Lean.',
    RULES,
    '',
    'ALLOWED slugs (cross-link targets — use only these):',
    ALLOWED,
    '',
    `Produce one entry object per term below (${batch.length} total), echoing each slug exactly, in the same order:`,
    termLines(batch),
    '',
    'Return {entries:[{slug,svg,plain,technical}, ...]}.',
  ].join('\n')
}

function verPrompt(genEntries, batch) {
  const ctx = batch.map(t => ({ slug: t.slug, title: t.title, hint: t.cover }))
  return [
    'You are an adversarial reviewer and Lean 4 / Mathlib expert. Verify these draft glossary entries before they ship, and FIX any that fall short. For EACH entry check:',
    '- technical: Lean / Mathlib semantics correct and NOT overclaimed; if wrong, rewrite it.',
    '- plain: a genuine, apt analogy in 3-5 sentences (not vague filler); fix if weak; keep the <strong>/<code>/$...$ conventions and single-backslash LaTeX.',
    '- svg: obeys the palette (ONLY the listed theme tokens, NO hardcoded colours; the exact <svg viewBox="0 0 80 80" ...> opener; no width/height) AND is a real visual metaphor for the term; if it violates, rewrite the svg.',
    '- no backtick and no ${ ; balanced $ ; every href="#slug" is in ALLOWED.',
    'Return the FINAL (corrected) svg/plain/technical for EVERY entry, with verdict "ok" (unchanged) or "fixed" plus a short issues list. Set complete=true ONLY if you reviewed all entries and dropped none.',
    '',
    'ALLOWED slugs:',
    ALLOWED,
    '',
    `Term context (slug / title / hint): ${JSON.stringify(ctx)}`,
    '',
    `DRAFT ENTRIES (${genEntries.length}): ${JSON.stringify(genEntries)}`,
  ].join('\n')
}

const results = await pipeline(
  batches,
  (batch, _o, i) => agent(genPrompt(batch), { label: `gen:b${i + 1}`, phase: 'Generate', schema: GEN_SCHEMA }),
  (gen, batch, i) => {
    if (!gen || !Array.isArray(gen.entries) || gen.entries.length === 0) {
      log(`batch ${i + 1}: generate FAILED (null/empty)`)
      return { batch: i + 1, entries: [], verified: false }
    }
    const genEntries = gen.entries
    return agent(verPrompt(genEntries, batch), { label: `verify:b${i + 1}`, phase: 'Verify', schema: VER_SCHEMA }).then(v => {
      const ok = v && v.complete === true && Array.isArray(v.entries) && v.entries.length === genEntries.length
      if (!ok) {
        log(`batch ${i + 1}: verify INCOMPLETE — keeping ${genEntries.length} generated (flagged unverified)`)
        return { batch: i + 1, entries: genEntries.map(e => ({ slug: e.slug, svg: e.svg, plain: e.plain, technical: e.technical, verdict: 'unverified', issues: [] })), verified: false }
      }
      const genBySlug = {}
      for (const e of genEntries) genBySlug[e.slug] = e
      const merged = v.entries.map(ve => {
        const g = genBySlug[ve.slug] || {}
        return {
          slug: ve.slug,
          svg: ve.svg || g.svg,
          plain: ve.plain || g.plain,
          technical: ve.technical || g.technical,
          verdict: ve.verdict || 'ok',
          issues: ve.issues || [],
        }
      })
      const fixed = merged.filter(e => e.verdict === 'fixed').length
      log(`batch ${i + 1}: verified ${merged.length} (${fixed} fixed)`)
      return { batch: i + 1, entries: merged, verified: true }
    })
  }
)

const all = []
let verifiedBatches = 0, unverifiedBatches = 0
for (const r of results) {
  if (!r) { unverifiedBatches++; continue }
  if (r.verified) verifiedBatches++; else unverifiedBatches++
  for (const e of (r.entries || [])) all.push(e)
}
log(`DONE: ${all.length}/${TERMS.length} entries; batches verified=${verifiedBatches} unverified=${unverifiedBatches}`)
return {
  count: all.length,
  expected: TERMS.length,
  batchesVerified: verifiedBatches,
  batchesUnverified: unverifiedBatches,
  entries: all,
}
