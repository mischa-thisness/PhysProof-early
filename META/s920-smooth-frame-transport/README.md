# Smooth connection forms and unitary frame transport

Authored by Codex, assigned session 920, continuation 2026-10-08.
See `JOURNAL/session-920-smooth-frame-transport.md` for the mathematical result,
controls, limitations and the integration/publication timeline.

The `first-run/` archive records the failed exact-checkout run at
`6e796abd431550f29edd1d244bf80a26bcbda629`. Build, fresh replay and browser hard
assertions passed. The imports gate failed at 51 against 50. The redundant
`StackDSL.lean` whole-Mathlib import was removed in `445cc7c18`; the baseline
was not changed. `first-run-state/` preserves every verifier-changed tracked
file, including research-state bytes, before the isolated checkout was restored
for the corrected run. Canonical research state was not restored or replaced.

All `.gz` files are gzip-compressed original bytes; use `gzip -dc` to inspect.
Receipts hash their inputs and logs. Receipt JSON identifies its exact source,
dependency versions, runtime controls and each command's exit status. Cached
pinned dependencies and matching npm packages were reused (`--skip-bootstrap`);
these are not cold public-clone/bootstrap receipts.

`cache-provenance.json.gz` records the byte-matched source/artifact checks used
to recover the original mtimes of 615 unchanged sources for atlas preflight.
Compiled artifact bytes and timestamps were untouched. The new module, root
import and corrected StackDSL dependency chain were built normally. This is
local cache bookkeeping, not external verification evidence.

`frame-change.svg` illustrates the derived inhomogeneous derivative term.
It does not claim construction of an arbitrary bundle atlas.


`interrupted-run/` is the second run at `dd9a81785558e345eb6a72978eedc88ba83f206e`.
Its full build passed, but the next gate found missing definitional-identity
disclosures on `machine_init` and `machine_halt`. Verification was interrupted
for that correction; no successful receipt or replay is claimed for this run.
`interrupted-state/` preserves all its changed tracked outputs.
`compiler-disclosures.json.gz` records zero undisclosed high findings after
adding accurate helper docstrings, without changing statements or proof bodies.


`corrected-run/` is a complete successful run at `28fe14c83e22664677c081f5f0393d5621410975`,
including fresh replay. `release-attempt/` then records an unsuccessful combined
run: the local browser server disappeared and a stale source-bound badge was
regenerated during checks. `final-run/` is the successful exact run at
`2af2bcf9f058e91fa4f01182d7811b1c0cce3061`, after updating the generated badge
and fixing command-palette focus wrapping. Its replay is explicitly cached from
22:02:22 UTC against unchanged artifact bytes. Each `*-state/` preserves all
changed tracked outputs from that run, including research-state bytes.
`palette-before.log` and `palette-after.log` are the two-sided browser regression.
