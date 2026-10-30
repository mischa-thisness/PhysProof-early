# Preserve historical artifacts while rebuilding from source

The coordinator's full-repository preflight found eight tracked `.olean` or
`.ilean` evidence files under historical `META` directories. Rejecting any
snapshot containing a tracked compiled file unnecessarily blocked verification
of the present source tree. These historical records must remain intact.

The private-copy step now omits compiled Lean/object/library files and records
each original path and hash in `omitted_compiled_inputs`, grouped by root or
dependency source directory. Post-copy validation skips precisely those omitted
private paths. The original complete source snapshot, including these historical
files, must still be unchanged at the end of verification. No existing artifact
is deleted or used as a compiled input. A build that actually requires an
omitted precompiled dependency fails instead of receiving a cache fallback.

The policy does not omit arbitrary trace/hash files: tracked JavaScript and
`widget/js/lake.trace` in the pinned ProofWidgets package remain source inputs.
Unit controls verify both historical artifact exclusion and preservation of
these non-Lean inputs. A real clean fixture with tracked historical compiled
files and widget inputs passes all six checkers after a fresh rebuild; its
receipt records the exclusions and preserves the original source hashes.

`--threads` now accepts an explicit positive integer, defaults to 2 and passes
that count through the sanitized build/export environment. The receipt records
the requested value. The real fixture uses 6; CI can retain the conservative
default. No wall-time or cache policy changes accompany the thread option.

Validation: 28 wrapper controls pass, including positive and zero-thread cases,
with the real fixture/export/logs retained in `historical-artifact-evidence.tar.gz`.
This is runner and small-fixture evidence; the coordinator owns the pending
full project source-rebuild certification.
