export const meta = {
  name: 'journal-sweep',
  description: 'STRICT honest reformat of below-floor RICH journals (reformat existing content only, never create)',
  phases: [{ title: 'Reformat' }],
}

// args = { sessions: number[], batchSize?: number }
log('ARGS typeof=' + (typeof args) + ' value=' + JSON.stringify(args))
let parsedArgs = args
if (typeof args === 'string') { try { parsedArgs = JSON.parse(args) } catch (e) { parsedArgs = {} } }
const sessions = (parsedArgs && parsedArgs.sessions) || []
const batchSize = (parsedArgs && parsedArgs.batchSize) || 10
if (!sessions.length) { log('no sessions passed'); return [] }

const batches = []
for (let i = 0; i < sessions.length; i += batchSize) batches.push(sessions.slice(i, i + batchSize))
log(`journal-sweep: ${sessions.length} sessions in ${batches.length} batches of ~${batchSize}`)

const SCHEMA = {
  type: 'object',
  additionalProperties: false,
  properties: {
    results: {
      type: 'array',
      items: {
        type: 'object',
        additionalProperties: false,
        properties: {
          session: { type: 'integer' },
          before: { type: 'integer' },
          after: { type: 'integer' },
          actions: { type: 'array', items: { type: 'string' } },
          still_below_95: { type: 'boolean' },
          reason: { type: 'string' },
        },
        required: ['session', 'before', 'after', 'actions', 'still_below_95', 'reason'],
      },
    },
  },
  required: ['results'],
}

const RULES = (batch) => [
  'You are doing a STRICT, HONEST journal-quality REFORMAT pass on the PhysProof repo',
  '(cwd /home/mischa/projects/PhysProof). Your batch of session journals: ' + batch.join(', ') + '.',
  'Files: JOURNAL/session-NNN.md, zero-padded to 3 digits (session 50 = JOURNAL/session-050.md).',
  '',
  "PhysProof's entire thesis is honesty. You are editing committed historical records that will be",
  'pushed to a PUBLIC research repo. The ONLY acceptable edits REFORMAT text that ALREADY EXISTS in',
  'the file. You may NOT create content. A below-floor HONEST journal is INFINITELY better than an',
  'above-floor journal with one invented fact. When unsure whether an edit is "reformat" or "create",',
  'treat it as CREATE and do NOT do it; report the journal as honestly below floor.',
  '',
  '================ THE SIX ALLOWED EDITS (exhaustive — anything else is forbidden) ================',
  '',
  "(A) RENAME a synonym '## ' header to a canonical name, ONLY IF the section's existing content already",
  '    belongs under that name. Canonical name <- synonyms:',
  '      "## What we advanced"        <- "## What was done" / "## What I proved" / "## Progress log" / "## What I did"',
  '      "## Session audit"           <- "## Build status" / "## Audit"',
  '      "## Literature"              <- "## References" / "## Citations" / "## Bibliography"',
  '      "## What should happen next" <- "## Next steps" / "## Next session" / "## Next session should"',
  '      "## Formalization insights"  <- "## What I learned" / "## The strange thing..." (ONLY if content is genuinely a',
  '                                       formalization / Lean / Mathlib lesson, not a different topic)',
  '      "## Sorry status changes"    <- "## Final state" (ONLY if content is genuine open/done/stuck deltas)',
  '    NEVER rename a header whose content does not match (an "API outages" section is NOT "What worked").',
  '',
  '(B) Fix the VERB/FORMAT of an EXISTING calibration line so the scorer recognizes it. The line must',
  '    ALREADY state BOTH a prediction AND an outcome; you only fix wording:',
  '      "rated easy, was EASY"       -> "rated easy, actually EASY"   (was/turned out/ended up -> actually)',
  '      "labeled X, actual Y"        -> "rated X, actually Y"         (labeled/labelled -> rated)',
  '      \'rated "phrase", actually Y\' -> \'rated <DIFFWORD>, actually Y\' (de-quote; DIFFWORD = the word the phrase MEANS)',
  '      "Predicted: rated EASY ... <newline> Actual: ..." -> ONE line: "rated EASY, actually <X> - ..."',
  '    DIFF words the scorer knows: trivial, easy, medium, hard, very-hard, stuck, false, placeholder, impossible, unknown.',
  '    Each fixed line must read "rated <word>, actually <word>" (or "predicted <word> ... actually <word>") ON ONE LINE.',
  '',
  '(C) Add a publication YEAR (or DOI/arXiv/URL) to a citation ALREADY NAMED in the Literature section,',
  '    when you are CONFIDENT of the year. Known years: Reed-Simon MMMP Vol I 1972 / II 1975 / III 1979 / IV 1978;',
  '    Bratteli-Robinson Vol 1 1987 / Vol 2 1981; Li & Vitanyi 3rd ed 2008; Broecker-tom Dieck 1985;',
  '    Haag LQP 2nd ed 1996; Nielsen-Chuang 2000; Cybenko 1989; Hornik 1991. If you do NOT know the year, do not guess.',
  '    NEVER add a citation the section does not already name.',
  '',
  '(D) Wrap a REAL identifier (lemma/def/tactic/file/theorem name) ALREADY present in the prose in backticks.',
  '    Only genuine code identifiers; never ordinary words.',
  '',
  "(E) Convert an EXISTING numbered ('1.') or prose list of worked/failed approaches that is ALREADY under a",
  "    'What worked' / 'Proof patterns' / 'What we proved' header into '- ' dash bullets, ONE bullet per item",
  '    that already exists. You may NOT add a new item, and you may NOT move an item in from another section.',
  '',
  '(F) Replace a template PLACEHOLDER line (e.g. "(Edit with...", "(Citations for each...", "no calibration data")',
  '    with real content ONLY if that exact content already appears elsewhere in the SAME file; otherwise DELETE',
  '    the placeholder line. Never replace a placeholder with anything you authored.',
  '',
  '================ ABSOLUTELY FORBIDDEN ================',
  "  - Creating a NEW '## ' section that did not exist (even by \"consolidating\" facts from elsewhere).",
  '  - Adding a NEW calibration entry, proof-pattern bullet, citation, or "what worked" bullet.',
  '  - DUPLICATING a sentence from one section into another to hit a bullet/entry count.',
  '  - INFERRING a difficulty rating the file did not record (if it never said "rated hard", you may NOT write it).',
  '  - Any number, build-job count, date, citation, identifier, or claim NOT literally already in the file.',
  '  - Rewriting prose for flourish. You reformat; you do not author.',
  '',
  '================ PROCEDURE per session ================',
  '  a. python3 scripts/journal-quality.py --diagnose JOURNAL/session-NNN.md   (note before-score + gaps)',
  '  b. Read the file. Apply ONLY edits (A)-(F) for the short dimensions, ONLY where existing content supports it.',
  '  c. Re-run journal-quality.py for the real after-score.',
  '  d. Record each action precisely (which edit type; what existing text it reformatted).',
  '',
  'HARD CONSTRAINTS:',
  '  - Edit ONLY your batch files (' + batch.join(', ') + '). Touch nothing else. No git add/commit/push.',
  '  - Many journals will stay below 95 — that is the CORRECT, honest outcome for sessions that genuinely lack',
  '    calibration/literature/strategy content. Report still_below_95=true with a one-line reason naming which',
  '    dimensions had no existing content to reformat.',
  '',
  'Return the structured result for every session in your batch (before, after, actions, still_below_95, reason).',
].join('\n')

const all = await parallel(batches.map((batch) => () =>
  agent(RULES(batch), {
    label: `sweep:${batch[0]}-${batch[batch.length - 1]}`,
    phase: 'Reformat',
    model: 'opus',
    schema: SCHEMA,
  }).then(r => (r && r.results) ? r.results : [])
))

const flat = all.filter(Boolean).flat()
const fixed = flat.filter(r => !r.still_below_95).length
const improved = flat.filter(r => r.after > r.before).length
log(`journal-sweep done: ${flat.length} processed, ${improved} improved, ${fixed} now >=95`)
return flat
