# refute-prose-PROSE-14 — checkpoint log (all REASONED; no Lean probe needed for a quotation check)

F1 CONFIRMED: grep disguise StonesTheorem.lean @HEAD -> :2909 `the s336 postmortem's "uniqueness is Stone's theorem in disguise" was wrong.` (blame b17079352) and :3776 `is essentially Stone's theorem in disguise:`. Quoted string absent from :3776. Evidence reproduces.
F2 CONFIRMED (strengthens): repo-wide grep for the exact quoted phrase hits ONLY :2909, its 3 tracked staging copies (META/s913-integrate/{assemble_stones.py:66,StonesTheorem.stage1.lean:2899,StonesTheorem.new.lean:2909}) and the prose lens's findings.md. No verbatim source exists.
F3 CONFIRMED: every genuine s336 source says "Stone's theorem ITSELF in disguise": 0af596655:StonesTheorem.lean:2151-2152 and JOURNAL/session-336.md:86-87. The :3776 text is a s913 restatement (already at 4ca183f9f) that drops "itself".
F4 info: heartbeats.md:90 (fa82c1040) quotes "essentially Stone's theorem in disguise" — the header at :2909 is the only place inventing words inside quotation marks.
F5 FIX HALF-RIGHT: option A (drop quotes) correct. Option B ('essentially Stone's theorem in disguise') is verbatim vs :3776 but NOT vs the s336 postmortem the sentence attributes it to (both s336 sources have "itself").
F6 severity low stands: substance ("the s336 verdict was wrong") is true; only the quotation marks misrepresent a paraphrase as a citation.
F7 scope: only StonesTheorem.lean:2909 is live prose; the META/s913-integrate copies are tracked landing evidence, leave untouched.
VERDICT: refuted=false; severity low; fix = drop the quotation marks, or quote s336 verbatim "essentially Stone's theorem itself in disguise" (0af596655; JOURNAL/session-336.md:86-87).
