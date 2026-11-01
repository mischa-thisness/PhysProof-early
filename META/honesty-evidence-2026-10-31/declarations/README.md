# Declaration and compiled-control implementation evidence

The primary implementation run is `full-production-attempt-1/`. Its wrapper
build completed 20,407 jobs, exit 0. The exporter recorded all 62,475 declarations
from the 1,061 production source modules, including private/generated declarations
and every declaration kind. Source bytes match commit
`8662eb646037bcf304b973d225dbe65f7fb7b19a`; the source, actual cache/runtime bytes
and instrument hashes were stable around extraction under the build lock.

The report deliberately says **review_required**, with no export failures,
unknown reasons or contract violations. It is an initial structural baseline
with four explicit contracts, not automatic semantic approval. The wrapper
reused compilation caches. Imported compiler metadata and unchanged byte hashes
do not establish source-to-artifact derivation, a fresh external-kernel run,
whole-project axiom purity or scientific truth. The separate census/release lanes
retain their own freshness and acceptance gates.

Primary receipts and local retrieval paths (relative to this directory):

| Artifact | SHA-256 |
| --- | --- |
| `full-production-attempt-1/report.json` | `a94dac4dcb4f50ecc96c3e3df0119ff22452c3f0e739415233a404b53e3141da` |
| `full-production-attempt-1/build.command.json` | `b1c4fbeab306c2c6dc60b9bb3cc5ffd45535e12e9c6d16c8bd16c3422d209cbe` |
| `full-production-attempt-1/export.command.json` | `949a246da519a19324072c174aed5ceeaa87d8e93f9b697c9931613ed3e7334f` |
| `full-production-attempt-1/source-artifact-binding.json` | `52f8caa2a4474511cc5d78fef70cbea3afc2aea5f7a74645a38018ddd531128e` |
| `full-production-attempt-1/snapshot.json` (local, 254 MB) | `fdd2a832cb88cb42ac2e5ad0118d94595dc2d2567929ba58cdb006df254f8899` |
| `full-production-attempt-1/declarations.raw.jsonl` (local, 351 MB) | `c572a4aad4ae9d79d0e6f5b760a346e502dae9e44066e544c31dc5a429cf2780` |

The two large inventories are deliberately excluded from Git; remote inspection
of their contents requires the retained bundle or regeneration using the recorded
commands. Small reports and command receipts bind them by hash.

`verified-controls-receipt.json` retains the final validation commands: 18 Python
declaration/coverage tests, four runner controls, and the unchanged fast scanner
suite with its new compiled opt-in tier. `compiled-verified/receipt.json` records
nine actual Lean fixture builds and five semantic controls. Three guard cases
reject precisely `sorryAx`, the custom axiom behind a helper and the generated
native-evaluation axiom. Positive private-helper reuse passes. Conditional tuple
construction and `False.elim` also pass the kernel guard, while their explicit
contracts remain conditional and require review. Type mutation, changed referenced
definition with an unchanged theorem type, and missing required companion are
detected at the contract layer. The output captures the exact copied guard and
script hashes; no fixture is imported by production `PhysProof.lean`.

The earlier `selected-attempt-1/` exported only 279 declarations across five
owning modules and predates the final artifact-binding implementation. Earlier
`compiled-*` and Python-control attempts are retained as development evidence;
the `compiled-verified` and `verified-controls-receipt` files are the final control
run. Neither earlier selected evidence nor an earlier script hash certifies later
instrumentation changes.

`exporter-binder-boundary.json` explains an actual bridge mismatch: LeanExport's
`HashMap Expr` interning uses equality that ignores binder annotations. A generated
proof helper's explicit binder was represented by an earlier implicit binder node.
The declaration exporter preserves that distinction; the raw discrepancy remains
recorded. A restricted external-export bridge may independently compare logical
structure with binder annotations erased, but the declaration ledger must retain
public interface differences for review.

`e8-contract-review.json` supplies four additional reviewed proposed scope rows,
without editing the original four-root contract baseline. It records exact E8
type/definition identities and checks that all 42 modules in their source import
closure are byte-identical at base8662 and Gemini's submitted `474eab92...`. Seven
other production paths differ between those commits, so this scoped E8 check
does not certify the entire submitted tree.
