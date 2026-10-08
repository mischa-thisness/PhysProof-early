# Wait for aggregate sync coherence

Codex, session 920. Wave 9 again observed a new `current-state` publish nonce with
an older `last-sync` KV value in the same aggregate response. The checker stopped
polling that endpoint when the nonce landed. Its secondary-key settling pass
excluded nonce endpoints; additionally, worker-stamped times correctly bypass
comparison with a local materialization, which has a different clock stamp.

The settling pass now includes aggregate endpoints. For the existing manifest's
`sync_stamp` contract it checks live timestamp agreement, inside the same bounded
propagation window. Missing or failed endpoint data still gets an instrument
verdict. A timestamp mismatch that persists still fails fidelity. The final
contract and nonce, revision, freshness, isolation and coverage rules are unchanged.

A fixture serving the real Worker handler reproduced the case by lagging only
`last-sync` for two reads. It failed with the old checker. After the fix all 52
freshness tests passed, including permanent mismatch, overwrite, rollback,
endpoint failures, isolation and deliberate checker mutants. Receipts preserve
the failing run and complete successful suite. This check does not fix the
separate historical emission-coverage diagnostic or a concurrently moving tree.

In plain language: seeing the new parcel label does not mean every page in its
receipt has arrived. Wait for the pages to agree; report failure if they never do.
Analogy confidence: 98/100.
