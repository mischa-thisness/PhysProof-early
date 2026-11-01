# Additive documentation clarification

The parent identified that the revised module header could be read as claiming
malformed registry handling had been fixed too. The header now explicitly limits
new shape validation to raw census carrier/module-total records. Registry and
sorry-db shapes and nonoperational census metadata, including `scanned`, are not
fully validated by this consumer. This matches the implementation and keeps the
scope bounded.

Current detector SHA-256:
`5f576d548e1c68b24f60746638da34873fff4ec46fa20abd08acc498ce64b54f`.
The previous receipt's source hash `313d95a6…` remains the exact version on which
both 50-control entrypoints ran. Only the module docstring changed afterward;
`doc-clarification-receipt.json` records equality of the complete remaining AST.
No new execution is claimed. Previous logs, README, receipt and artifact
inventory are preserved byte-for-byte as the initial validated attempt.
