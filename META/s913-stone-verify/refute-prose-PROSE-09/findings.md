# PROSE-09 refuter findings

## F1 (KERNEL-CHECKED) — the finding's core reproduces
- `PhysProof/Targets/ItFromBitBridge.lean:96` reads verbatim: "...the reverse (fine-ruler) direction still takes the forward support fact (...) as a hypothesis; only its converse, that spectrum-free bands carry no mass, is proved here (an axiom until s913)."
- `git diff 4ca183f9f b17079352 -- PhysProof/Targets/ItFromBitBridge.lean`: first hunk is `@@ -133,6 +133,7 @@`; the PLAIN block (l.93-118) was NOT touched. Reproduces "header block not in the commit diff".
- `git log -S'still takes the forward support fact'` → only 460a785f1 (earlier s913 commit that retired vanishes_off_spectrum). The gloss was true when written and went stale at b17079352.
- Probe lensR09_01_support_facts.lean: rc=0, 0 x "declaration uses 'sorry'".
  `spectralMeasure_supportsSpectrum` : ∀ E, SpectralMeasureSupportsSpectrum E — axioms [propext, Classical.choice, Quot.sound]
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum` — axioms [propext, Classical.choice, Quot.sound]
  So BOTH support facts are theorems; "only its converse ... is proved here" is false since b17079352.

## F2 (KERNEL-CHECKED) — the literal phrase "still takes ... as a hypothesis" is true of ONE spelling
- `#check @bit_implies_it_unconditional` shows the binder `SpectralMeasureSupportsSpectrum E →` (l.750). The gloss sentence is literally true of that signature; what is false is the contrast clause "only its converse is proved".
- `#check @bit_implies_it_of_uniform_gap` (l.888) has NO such binder; body = `bit_implies_it_unconditional ... (spectralMeasure_supportsSpectrum E) ...`, axioms = the standard three.
- Severity stays medium (stale/overstated prose), not high: no false published theorem claim, the gloss is a PLAIN analogy field.

## F3 (KERNEL-CHECKED) — the finding's SUGGESTED FIX is itself wrong on the reverse direction
- Fix text: "the originals keep the hE_support binder for their callers, the _unconditional companions drop it."
- Reverse direction: the ORIGINAL is already named `bit_implies_it_unconditional` (s258) and it KEEPS hE_support; the companion that drops it is `bit_implies_it_of_uniform_gap`. So "the _unconditional companions drop it" would write a new false sentence into the very gloss the finding is repairing (a reader looking for the reverse companion would land on the theorem that still binds hE_support).
- Forward direction: fix text is correct (`it_from_bit_bridge` keeps, `it_from_bit_bridge_unconditional` drops).

## F4 (KERNEL-CHECKED) — the gloss was already narrower than the code when written
- `git show 460a785f1:PhysProof/Targets/ItFromBitBridge.lean | grep -n 'hE_support : SpectralMeasureSupportsSpectrum'` → l.262 (`it_from_bit_bridge`, FORWARD) and l.718 (`bit_implies_it_unconditional`, REVERSE) both bound it. Probe `#check @it_from_bit_bridge` confirms `SpectralMeasureSupportsSpectrum E →` is still in the forward original today. "the reverse (fine-ruler) direction still takes ..." singled out one of two directions; a corrected line should say "both bridge directions".

## F5 (REASONED) — format constraints on the corrected fix, and location completeness
- `scripts/plg_lib.py:87` `_LEAN_BREAKS_RE = (?im)^\s*breaks\s*:\s*(.+?)\s*$` (no DOTALL): the field is ONE line; a wrapped replacement would silently truncate. `confidence_badge_html` escapes the title with `_html.escape(..., quote=True)`, so quotes are safe; house style: 412 `breaks:` lines in PhysProof/, 4 with backticks, so plain identifiers.
- confidence is 70 ≥ BREAKS_FLOOR 60 (plg_lib.py:50), so the field is optional, not gate-bearing: no gate can fail on the stale text → severity stays medium, not high.
- `grep -rl 'still takes the forward support fact'` / `'Rulers omit the projection-valued'` over the tree (excl. node_modules/.lake/META): only the .lean file. No generated copy to fix; location line 96 is complete. Consumers that read PLAIN blocks: scripts/generate-narratives.py, narrative-audit.py, build-proof-atlas.py, emission-compliance.py (so the finding's "feeds node-inspect/live-feed" reach claim is plausible; not verified end-to-end — REASONED).

## VERDICT
- refuted = false. The claim reproduces (F1). Severity medium is correct (F2, F5).
- The finding's SUGGESTED FIX is defective on the reverse direction (F3): "the _unconditional companions drop it" is false for the reverse bridge, whose binder-free spelling is `bit_implies_it_of_uniform_gap` and whose ORIGINAL is the theorem named `bit_implies_it_unconditional`. Corrected fix supplied in the structured output (one line, both directions, both companions named).
