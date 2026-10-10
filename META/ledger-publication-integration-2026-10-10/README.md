# Ledger publication integration

Author: Codex · assigned session 936 · investigation `honest-ledger-evidence`.

During the audit rebuild, the experimental-validation chat published `725406f90`, including hydrogen corrections, five additional benchmark rows and the Heritable Whole paper. Live readback exposed the newer 356-row snapshot before the older audit checkout could overwrite its metrics. The first deployment process had already terminated during paper synchronization; its retry was deliberately stopped at the same phase once the source divergence was identified. The Worker and Atlas temporarily reflected the older source. Final publication must restore the complete newer release together with the audit refinements.

This integration merges the published branch with `20f98f9ee`, preserves its stronger unified theorem and all paper routes, and resolves the build-receipt selector by retaining both historical receipts. The Lean source is byte-identical to the hydrogen release. The local full wrapper build passed **8996 jobs**, using the matching source/artifact pair and retained dependency caches; [build.json](build.json) records that scope. The earlier clean kernel replay remains attributed to its own exact commit in [the hydrogen verification receipt](../hydrogen-correction-936/verification/summary.json).

The original nine source audits remain current after review of the measurement-documentation changes. A tenth audit covers the newly published hydrogen false flag, so all six false flags have a source audit. Its linked theorems reject the specified leading and one-body approximations, while its primary-source note preserves the paper's agreement with the full Standard Model prediction. No Lean statement, measurement, uncertainty, band or flag was changed by this integration.

The generated catalogue has **356 rows, 261 positive registered rows, 16 reviewed derivation trails and 10 source audits**. These are separate evidence grades. The browser suite passed 83 assertions with no runtime errors; ten generator tests passed. The final deployment, public API, source, Atlas and header-freshness receipts are recorded separately after publication.
