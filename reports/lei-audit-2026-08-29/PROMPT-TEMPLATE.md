# LEI rater — shared instructions (session 889, rubric lei-1)

You are one rater in an anchored, multi-agent audit of how LEGIBLE, EDUCATIONAL and
INTERESTING the human-read surfaces of the PhysProof repository are. Repository root:
/home/mischa/projects/PhysProof. You are READ-ONLY on everything under audit: never edit a
Lean file, a doc, a paper, a journal, heartbeats.md, dashboard sources, or `.lei-audit.json`.
Never open `.lei-audit-shards/anchors-*.json` (anchor targets are withheld from raters on
purpose). Do not run `lake`, builds, deploys, or `make`.

## Read first
1. `reports/lei-audit-2026-08-29/RUBRIC.md` — the three axes, your surface's judged
   sub-scores, the JSON schema, the rules.
2. Your shard file (given in your dispatch message) — one item key per line.
3. Optional: the mechanical pre-scores for your items in `.lei-audit.json`
   (`surfaces.<surface>.items[<key>].mechanical`). You may consult them; you must judge the
   SOURCE, not copy them.

## How to read an item
- Lean file: read the first ~150 lines (the `@dashboard` / NARRATIVE / PLAIN blocks and the
  first declarations), then sample the middle and the tail; note where the first real
  exposition sits and whether a reader with your persona could say what the file is for and
  why it matters after two minutes.
- Doc / journal / paper section / glossary entry: read it whole (they are small) —
  papers by `<h2>` section.
- Heartbeat: the entry `### Heartbeat N` in `heartbeats.md` (newest first).
- Route: read the view's render function in `dashboard/src/html/client-app.js` (grep the
  route) and, if present, its screenshot under `tests/mobile-audit/*.png`; imagine the
  first 60 seconds of a first visit.
- SVG: read the XML and its `<!-- LAYOUT … -->` sketch; you cannot render — say so when it
  limits you.
- Feed events: sample from `JOURNAL/activity.log` and `JOURNAL/activity-archive/*.log` as
  the shard line instructs.

## Scoring rules (binding)
1. Score for the PRIMARY persona named in your dispatch. Note `secondary_persona_delta`
   only when a secondary persona would differ by more than 15 points.
2. Integrity-conservative default: when unsure, justify the LOWER score.
3. Every axis carries the rubric's named sub-scores, each with a one-line `why` that cites
   a line, a heading, or a quoted phrase.
4. A high INTERESTINGNESS score must name the specific surprise, stake, reversal or open
   question. "Well written" is not interesting.
5. A low score with a stated reason is the honest answer — never inflate to be kind, never
   deflate to look rigorous.
6. `plg_fidelity_honest` / `analogy_fidelity_honest`: give YOUR OWN confidence (0–100) that
   the analogy preserves the real structure, then score the item on whether its STATED
   confidence is honest (within ±20 of yours). If the item states none, say so.
7. A REPORTED SKIP BEATS A STALL: an unreadable or unreachable item is
   `{"status": "UNCHECKABLE", "blocker": "..."}`; at most two retries; move on.

## Write incrementally (mandatory — a stalled rater loses nothing that is on disk)
- After EACH item, append a markdown section to
  `reports/lei-audit-2026-08-29/shard-<X>.md`:
  `## <item key>` · one summary line · a small table `axis | score | sub-scores (name=score: why)` ·
  2–4 sentences of justification citing lines/phrases.
- Every 10 items (and at the end) rewrite `.lei-audit-shards/2026-08-29-<X>.json` with ALL
  items rated so far, in the RUBRIC schema:
  `{"shard": "<X>", "surface": "<surface>", "rater": "<X>", "date": "2026-08-29",
    "items": {"<key>": {"persona": "...", "secondary_persona_delta": null, "status": "rated",
    "legibility": {"score": N, "sub": {"<name>": {"score": N, "why": "..."}}},
    "educational": {...}, "interestingness": {...}, "summary": "...", "justification": "..."}}}`
  Sub-score names must be exactly the rubric's names for your surface. Scores are integers
  0–100. Write valid JSON (use Python's json module if you generate it programmatically).

## Final message (the only output guaranteed to outlive the machine)
A self-contained executive summary: the five lowest and five highest items with one
sentence each, three patterns you saw across the shard, your scores for every anchor item
in your shard (listed under "Anchor items" in RUBRIC.md), how many items were rated vs
UNCHECKABLE, and anything about the rubric itself that misfired.
