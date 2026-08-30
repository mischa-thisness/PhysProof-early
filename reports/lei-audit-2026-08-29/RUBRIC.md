# LEI rubric lei-1 — rater instructions (2026-08-29)

Three axes, 0–100 each, JUDGED by you for the surface's PRIMARY persona. Every axis carries
named sub-scores; every sub-score carries a one-line `why`. Rules:

1. Integrity-conservative default: when unsure, justify the LOWER score.
2. A high interestingness score must name the specific surprise, stake, or reversal.
3. A low score with a stated reason is the honest answer — never inflate to be kind.
4. You may consult the mechanical pre-scores in `.lei-audit.json`; you must judge the SOURCE.
5. Never edit any file under audit. Never edit `.lei-audit.json`.
6. WRITE INCREMENTALLY: append each item's section to `reports/lei-audit-2026-08-29/shard-<X>.md` as you
   finish it, and rewrite `.lei-audit-shards/2026-08-29-<X>.json` every 10 items.
7. A REPORTED SKIP BEATS A STALL: an unreadable or unreachable item is `status: UNCHECKABLE` with a
   `blocker`; at most two retries; move on.
8. Final message: a self-contained executive summary — five lowest, five highest, three patterns,
   and your scores for every anchor item in your shard.

## Personas

- lean → peer (physicist / Lean developer)
- docs → the project's own agent reader
- web → curious visitor (a bright physics/CS sophomore who has not read CLAUDE.md)
- papers → peer (physicist / mathematician)
- prose → Mischa (learning through the project)
- svg → curious visitor

## Judged sub-scores per surface

- lean: legibility {statement_readability, orientation} · educational {plg_fidelity_honest (your own confidence for the PLAIN analogy vs the stated one; flag |Δ|>20), why_present} · interestingness {stakes, surprise}
- docs: legibility {orientation_first, navigability} · educational {teaches_transferable_rule, example_present} · interestingness {stakes, would_reread}
- web routes: legibility {orientation_text, first_60s_comprehension} · educational {teaches_one_idea, progressive_depth} · interestingness {curiosity_hook, would_click_next}
- glossary entries: legibility {plain_reads_alone} · educational {analogy_fidelity_honest (assign rater_confidence 0–100), technical_para_correct_enough} · interestingness {curiosity_hook}
- papers (by section): legibility {section_orientation} · educational {nonspecialist_takeaway, plain_box_honest} · interestingness {stakes, surprise, tension_resolved}
- journals/heartbeats: legibility {narrative_thread} · educational {plg_fidelity_honest, lesson_transferable} · interestingness {surprise, stakes}
- feed events: legibility {reads_alone} · educational {teaches_one_idea} · interestingness {surprise}
- svg: legibility {readable_without_journal} · educational {teaches_why} · interestingness {visual_surprise} (you read the XML and the LAYOUT sketch; you cannot render — say so when it matters)

## JSON schema for `.lei-audit-shards/<date>-<X>.json`

```json
{
 "shard": "L1",
 "surface": "lean",
 "rater": "L1",
 "date": "2026-08-29",
 "items": {
  "<item key>": {
   "persona": "<primary persona>",
   "secondary_persona_delta": null,
   "status": "rated",
   "legibility": {
    "score": 0,
    "sub": {
     "<name>": {
      "score": 0,
      "why": "..."
     }
    }
   },
   "educational": {
    "score": 0,
    "sub": {}
   },
   "interestingness": {
    "score": 0,
    "sub": {}
   },
   "summary": "one line",
   "justification": "2\u20134 sentences citing lines"
  }
 }
}
```

An `UNCHECKABLE` item: `{"status": "UNCHECKABLE", "blocker": "..."}`.

## Anchor items (targets withheld)

- lean: `PhysProof/Foundations/Awareness/Core.lean`
- lean: `PhysProof/Foundations/Metatheory/HonestGaps.lean`
- lean: `PhysProof/Foundations/ItFromBit/ItFromBit.lean`
- lean: `PhysProof/Physics/QFT/Constructive/WilsonGibbsMeasure.lean`
- lean: `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`
- docs: `docs/QUANTUM-GRAVITY-ROADMAP.md`
- docs: `docs/PILLAR-COMPLETION-CRITERIA.md`
- web: `/glossary`
- web: `/falsifiers`
- web: `/`
- web: `/live`
- web: `/lessons`
- prose: `JOURNAL/session-860.md`
- prose: `JOURNAL/session-819.md`
- prose: `heartbeat:621`
- svg: `JOURNAL/session-294.svg`

## Shards

- L1 (lean, 21 items): `reports/lei-audit-2026-08-29/shards/L1.txt`
- L2 (lean, 21 items): `reports/lei-audit-2026-08-29/shards/L2.txt`
- L3 (lean, 22 items): `reports/lei-audit-2026-08-29/shards/L3.txt`
- L4 (lean, 22 items): `reports/lei-audit-2026-08-29/shards/L4.txt`
- D1 (docs, 13 items): `reports/lei-audit-2026-08-29/shards/D1.txt`
- D2 (docs, 13 items): `reports/lei-audit-2026-08-29/shards/D2.txt`
- D3 (docs, 12 items): `reports/lei-audit-2026-08-29/shards/D3.txt`
- D4 (docs, 12 items): `reports/lei-audit-2026-08-29/shards/D4.txt`
- W1 (web, 31 items): `reports/lei-audit-2026-08-29/shards/W1.txt`
- W2 (web, 60 items): `reports/lei-audit-2026-08-29/shards/W2.txt`
- P1 (papers, 4 items): `reports/lei-audit-2026-08-29/shards/P1.txt`
- P2 (papers, 4 items): `reports/lei-audit-2026-08-29/shards/P2.txt`
- P3 (papers, 4 items): `reports/lei-audit-2026-08-29/shards/P3.txt`
- J1 (prose, 27 items): `reports/lei-audit-2026-08-29/shards/J1.txt`
- J2 (prose, 27 items): `reports/lei-audit-2026-08-29/shards/J2.txt`
- H1 (prose, 52 items): `reports/lei-audit-2026-08-29/shards/H1.txt`
- H2 (prose, 3 items): `reports/lei-audit-2026-08-29/shards/H2.txt`
- S1 (svg, 41 items): `reports/lei-audit-2026-08-29/shards/S1.txt`
