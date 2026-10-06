# refute-counts-C-10 findings (adversarial refuter of counts C-10)

## F1 [REASONED] Surface claim reproduces: docs/AXIOM-LEDGER.md:103 is exactly
`| \`stones_theorem_bijection_nontrivial_axiom\` | 43 | Layer 1 |` with no retirement
annotation. `git diff --stat 4ca183f9f HEAD -- docs/AXIOM-LEDGER.md` is empty: the
landing did not touch the ledger. `git log -- docs/AXIOM-LEDGER.md` shows the last
edits were b06cf3c77 / cc8e3f2aa (s904-era), both annotating deleted axioms in place —
so the in-place-annotation convention the finding cites is real (rows at :101 and :107).

## F2 [REASONED] Second stale site the finding missed: docs/AXIOM-LEDGER.md:88 prose
"Killing–Cartan classification, Stone's theorem bijection, OS reconstruction, ..." lists
Stone among the *unwritten* mathematical debt ("Provable theorems nobody has written in
Lean yet").
