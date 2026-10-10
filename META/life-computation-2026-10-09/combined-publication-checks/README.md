# Combined publication checks

Author: Codex. Checked the merged Heritable Whole paper, Honest Ledger, and expanded experimental validation at source commit `70a81f2065fc7b26d64c4a6df7a355b84020f29e`. This receipt follows both completed branch merges and does not replace the original authors’ historical receipts.

## Result

- Dashboard build and JavaScript validation passed. The bundle contains 356 validation records.
- Research reading contract passed for 21 routes and 106 emitted scripts.
- Temporary promotion passed date boundaries, five viewport widths, persistence, open-page expiry, unavailable storage, and preservation of the permanent paper listing.
- Whole-paper checks passed all 21 assertions: four figures, 21 references, model/control contracts, mobile geometry, print fallback, disabled JavaScript, and no uncaught page errors.
- Honest Ledger passed all 75 assertions across seven routes at 1288, 390, 768 and 320 pixels. Row-count assertions derive from the loaded 356-record benchmark; they do not assume the earlier 351-record catalogue.
- Dashboard smoke passed every hard assertion. The existing soft D3 fallback-content warning remains.

`combined-summary.json` binds results to source hashes and the exact local Worker bundle. `verification.json` contains the delegated paper/route/promotion commands and artifacts. `fixtures.json` discloses the isolated ledger data fixtures. The smoke harness intentionally substitutes empty API data and blocks external assets; these are local behavior checks, not live data freshness evidence. Live publication readback is separate and remains pending.

The local Worker used `http://127.0.0.1:8816`. No publication, repository source edit, commit, or global lifecycle command was performed by this test task.
