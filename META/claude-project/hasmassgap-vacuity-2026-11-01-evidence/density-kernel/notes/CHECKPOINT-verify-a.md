# Skeptic verify-a, 2026-11-04. Work in verify-a/ only; sources copied, nothing edited.
- Fresh compile into verify-a/build (new dir, old build/ off LEAN_PATH): 12/12 exit 0, 12/12 oleans byte-identical to build/.
- #print axioms and own closure walk on free_scalar_not_hasMassGap: propext, Classical.choice, Quot.sound. Walk control reports sorryAx on a planted decl.
- Repo-only pin (no Density module in scope) equals the compiled type as an Expr. Density modules add 11 defs, 77 theorems, no instance, axiom, opaque or unsafe.
- 12 mutants + chain sorry control: logs/mutants.out, logs/mut12.out. All broke at the expected module; the sorried leaf shows sorryAx at the end-to-end theorem.
- leanchecker: 12 density + 153 imports exit 0.
- L=0.7 numeric rows settled at 90 digits with the same draws (logs/hp_rows.out): relerr <= 1.4e-62; the double-precision miss was round-off.
- Chain also compiles under the lakefile options (logs/lakeopts.out), lints only.
- Provenance: all 153 closure modules recompiled from main's HEAD sources against main's oleans (logs/rebuild-all.out): 153/153 same declaration names, types, values and imports as main's oleans (tools/CompareOlean.lean; control flags a sorried leaf as DIFFERENT). Bytes differ by a constant 48 in size, cause not traced.
