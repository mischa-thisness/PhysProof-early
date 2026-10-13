# Explicit core-only scope follow-up

Independent review of signed, pushed predecessor
`4f300f1ca25ea6810ae023a95c4fdd64dbdd41f2` found that an empty,
whitespace-only or comma-only `Selected topics:` row was normalized by the
shared manifest to the four core documents. A complete synthetic core transcript
could therefore print CONTRACT MET even though the briefing did not supply a
valid scope. This supersedes the predecessor's validation result for malformed
topic rows; the original six evidence files are preserved unchanged.

The marker now accepts the exact generated core-only declaration as the sole
empty topic selection. Every other declaration must contain nonempty comma
components, which are then validated against the shared manifest as before.
Malformed declarations remain UNDETERMINED / UNVERIFIED, while timestamp and
event behavior remain unchanged. No verifier, dispatch, documentation, actual
session record or glossary content changes in this follow-up.

`topic-scope-negative-control.json` and `.log` run the new regression against
the predecessor's marker in disposable synthetic fixtures: all seven malformed
rows fail the expected unverified assertion, with no test errors. Empty and
comma-only cases reproduce the false 4/4 confirmation. This is failure evidence,
not actual reading coverage or a live session receipt.

`topic-scope-validation.json` binds the repaired source/test hashes to
`topic-scope-validation.log`: 43 pipeline tests, 15 dispatch tests, 8 transcript
classification methods and 20 verifier self-test controls pass. Shell syntax
and whitespace checks pass. The existing valid core-only and full routed
positive controls continue to pass. No actual marker or lifecycle command ran.

The branch preserves the pushed predecessor and adds a normal signed follow-up
commit; the registry submission must refer to its replacement tip before
integration. The parent was notified to hold the predecessor while this repair
was reviewed. The original report's integration and reading-evidence limits
continue to apply.
