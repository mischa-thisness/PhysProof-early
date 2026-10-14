# Checked quantum connections follow-up

This append-only follow-up completes the finite-model milestone wording from the earlier paper submission. It cites the checked HOM density/channel/POVM equalities (including polarization partial trace) and `unified_validation_with_quantum_protocols`, which retains the former aggregate and adds the explicit teleportation, dense-coding, HOM interference and operational measurement certificates.

The physical common-model goal, independent overlap/apparatus calibration, and certified executable predictions remain open. Recorded HOM observations remain unreviewed as derivation trails. No comparison window, observation, historical audit, laboratory interaction, earlier evidence file, or non-unification paper section changed.

## Lineage and scope

- Earlier signed paper submission: `66a5bacfc1d0d0434d62352ffa8f82c1fd018d69`.
- Accepted signed proof dependency: `d566c13bd54f04048653b586ba924ddee22563ca`.
- Signed dependency merge / parent of this follow-up: `0b06d4d6c20497fb3bc193990bf631cd1494c3a3`.
- Three source outputs: canonical paper HTML, its specialized Markdown export, and the dashboard paper bundle. Other new files are confined to this evidence directory.
- The exact submitted tip is recorded by the coordination registry and worker handoff; the receipt binds source bytes without a self-referential commit hash.

## Validation

`checks.json` records successful specialized export freshness, the existing paper regression suite, generated bundle/browser-runner syntax checks, and the scoped working diff whitespace check. `preservation.json` records byte equality outside the unification section, unchanged prior evidence, exact theorem source lines, and equality of the two proof files to the accepted dependency. `browser-check.json` and eight screenshots cover desktop 1440 and phone 390, light/dark, six connection cards, keyboard disclosures, source-link fallbacks, and no horizontal overflow/runtime errors. The completed connection card and phone ledger were also visually inspected.

Commands:

```sh
python3 scripts/export-validation-as-proof.py
python3 scripts/export-validation-as-proof.py --check
node scripts/bundle-validation-as-proof-paper.js
node tests/validation-as-proof-test.js
node --check dashboard/src/assets/validation-as-proof-paper.js
PUPPETEER_MODULE=/home/mischa/projects/PhysProof/tests/node_modules/puppeteer node META/validation-unification-paper-2026-10-13/checked-protocol-followup/browser-check.cjs
```

No Lean build, main mutation, lifecycle action, deployment, or public readback was performed by this paper worker. The source links target the accepted proof dependency; its kernel evidence belongs to that submission. The browser checks use the local standalone paper. Root must perform the combined integration gates and public verification. Normal hooks/signing remain enabled for the submission.
