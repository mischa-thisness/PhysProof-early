# Plain-Language Protocol — the Plain-Language Gloss (PLG)

**Status:** always-load (session contract). Added the session that wired the
plain-language layer across journals, heartbeats, emissions, and node-inspect.

## Why

Every generated PhysProof artifact — session journals, live-feed proof
emissions, heartbeats, and node-inspect details / proof narratives — is correct
but, to a lay reader, opaque. The intuition that makes a theorem *land* lives in
Claude's head, not in the artifact. This protocol makes that intuition a
**required, first-class, auditable** part of every generated surface: an
analogical "in plain language" explanation, **as concise or as verbose as each
item needs**.

## The unit: a Plain-Language Gloss (PLG)

```
text         the everyday-objects analogy / metaphor (length flexible)
confidence   int 0..100 — how faithfully the metaphor preserves the real
             math/physics. NOT the proof's confidence; the analogy's.
breaks       where the analogy leaks; REQUIRED iff confidence < 60
svg          optional inline metaphor SVG (node-inspect cards only)
```

The single source of truth for the scale and the validation rule is
`scripts/plg_lib.py` (`validate_plg`, `parse_*`, `CONFIDENCE_BANDS`,
`band_for`, `confidence_badge_html`). Every gate imports it — the rule is never
duplicated. The dashboard (`shell.js`) mirrors only the tiny badge renderer in
JS; its band thresholds track `CONFIDENCE_BANDS`.

## The confidence scale (the honesty valve)

| Band | Range | Meaning |
|------|-------|---------|
| structurally faithful | 90–100 | only cosmetic simplification; the metaphor's moving parts map onto the real ones |
| good intuition | 60–89 | minor leak; trustworthy first picture, caveat optional |
| evocative but lossy | 30–59 | captures the flavour, drops real structure — **must** say where it breaks |
| loose mnemonic | 0–29 | a hook to remember it by, not a faithful model — **must** say where it breaks |

**This is what makes a hard gate honest.** The gate requires *an analogy + a
rating* — never a *high* rating. The strength of the analogy is not graded; only
the honesty of its disclosure. The right response to "I have no faithful
metaphor here" is a low score plus a stated break-down — **not** an invented
good metaphor. A low score is visible and aggregated; fabricated filler is not.
This keeps a 100%-coverage hard gate fully consistent with CLAUDE.md Core
Principle 5 ("never fabricate to clear a floor").

Confidence is the *analogy's* fidelity, orthogonal to the proof's honesty
(`.sorry-db` proof_kind). A genuinely-proved theorem can have a weak analogy
(low confidence); an open `sorry` can have a faithful one (high confidence).

## Per-surface format

- **Journals** — an Act-2 section `## In plain language` (after
  `## Formalization insights`, before `## How this connects to the mass gap`):
  the analogy paragraph(s) then a trailer line `Analogy confidence: N/100`
  (and `Breaks down where: …` when N < 60). Parsed by
  `plg_lib.parse_journal_plg`.
- **Heartbeats** — one plain-language analogy **inside the prose body** (it
  counts toward the 25-word floor), closed by a machine marker
  `<!-- plg: conf=N breaks="…" -->` (or an inline `(analogy confidence N/100)`).
  Parsed by `plg_lib.heartbeat_plg`; the marker is stripped before the word
  count so it can't game the floor.
- **Emissions** — cognitive/result events (`proved, milestone, discovery,
  insight, connection, counterexample`) carry an `analogy` + `analogy_conf`
  (+ optional `analogy_breaks`) on the event. Reuse the existing `||`
  progressive-explain render. Telemetry/lifecycle events are exempt. Emit never
  blocks mid-run; coverage is enforced once at session close.
- **Node-inspect / narratives** — a `.plain` card under the node title.
  Source of truth is a hand-authored Lean `/- PLAIN … confidence: N … <svg/> -/`
  block (parsed by `plg_lib.parse_lean_plg`, extracted by `scan-references.py`);
  an LLM draft (`generate-narratives.py` → `.narratives-db` fields
  `plain` / `plain_confidence` / `plain_breaks`) is the fallback. The metaphor
  **SVG comes only from the hand-authored block** — it cannot be honestly
  auto-generated.

## Authoring guidance

- Anchor the metaphor to what the artifact *actually* formalizes — reuse the
  curated analogy bank in `scripts/svg_physics_common.py` (`principle_for`,
  `PRINCIPLE`) for the domain's "why".
- Length is free: one faithful sentence beats a forced paragraph. A weak
  metaphor with an honest low score and a named break-down is **better** than a
  padded one rated high.
- Never invent physics the artifact doesn't contain to make a metaphor work —
  lower the confidence instead.

## Gates (one shared validator, `plg_lib.validate_plg`)

Text + confidence are **hard** for new artifacts at: journal validators
(`journal-quality.py`, `session_helpers.py`), `heartbeat-lint.py --strict`, the
emission close-out check (`emission-compliance.py`), and `narrative-audit.py
--gate`. The per-node **SVG** coverage gate runs **advisory-ramp** (reports
`covered/total`, feeds `regime-detect.py`) and flips to hard once backfill SVG
coverage reaches 100% — so deploys aren't blocked before the SVGs exist. Mean
and distribution of analogy confidence are surfaced as a dashboard header stat.
See `docs/AUDIT-PROTOCOL.md`.
