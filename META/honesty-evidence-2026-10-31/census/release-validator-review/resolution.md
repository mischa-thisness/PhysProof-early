# Command-binding correction readback

The original P1 report is preserved unchanged. The lane C owner corrected it in
validator SHA-256 `1a2baf2059a8a23a5de5bb873b56fe037ff8e65e7ecaa5d2b264ff6da29d4c1e`
with test file SHA-256 `d9a9d3d5d1ac624272b143385ab4a5d55b1222b70cb9c3a377e0059ba5f8cfb6`.

I reran the original four synthetic mismatch controls: the control still passes
and every attack is rejected. A second bounded control preserves the actual
producer argv and changes only (1) the export filename or (2) the selected
export theorem. Both are rejected for the corresponding mismatch, while the
unchanged control passes. This avoids falsely crediting an export-path check
for a rejection actually caused by an unrelated executable-path change.

Readback of `kernel_commands_check` confirms exact schema-2 rebuild/export
sandbox argv, executable identities, module/theorem lists, package override
argument and selected.ndjson binding are checked. The generated writable-sidecar
exception is matched to the trusted source-controlled runner policy. The runner
itself is included in the local-versus-release instrument comparison.

The full-census source-correspondence wording is now explicitly unestablished,
with only selected contract cones checked separately. The earlier synthetic
Lean-identity mismatch remains rejected.

The reported P1 consistency family and scope wording issue are resolved within
this bounded review. These controls do not run a real kernel or authenticate
execution/reviewer identities; those stated provenance limits remain unchanged.
No further blocker was found in the reviewed scope.
