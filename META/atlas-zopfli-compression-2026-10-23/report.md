# Lossless optional Atlas compression

The complete current Atlas was 792,140 gzip bytes, exceeding the unchanged 786,432-byte transport gate. The optional isolated Zopfli fallback produces 786,090 bytes from exactly the same 3,383,276 raw bytes. It preserves all 27,425 nodes, graph edges, and metadata. The raw and compressed hashes and source fingerprints are recorded in validation.json.

The builder tries the existing compressors first and invokes the explicitly installed optional tool only on a valid PATL graph that still exceeds the budget. The subprocess has a 120-second timeout. It accepts only a complete single gzip member that decodes to every original byte and improves the current result; the hard final size gate remains unchanged. Builds never install packages. The installation is pinned and documented.

Fourteen transport regressions passed, including exact real-payload roundtrip and repeatability. After increasing only the timeout from 60 to120 seconds, the scoped suite passed and the complete current builder passed in112 seconds. The JavaScript consumer decoded the full candidate and passed all structural invariants plus both fixtures. Malformed, truncated, corrupt, trailing, concatenated, wrong-payload and failed subprocess outputs are rejected. Absence and timeout retain the prior candidate. Full logs and a source-bound receipt are included.

An independent worker reviewed the implementation before the optimization-iteration and timeout tuning and reported no blocker. The integrator reviewed the final diff and actual consumer readback. Earlier 15-iteration output was786,602 bytes and failed the gate; a60-second full-build attempt fell back to792,140 bytes. Neither failed run is represented as a pass. Lexical and block-local string-table reorder experiments worsened existing compression and were not adopted.

This proves local encoding fidelity and current size compliance, not canonical deployment. Only342 bytes of headroom remain, so a later graph may still fail the unchanged gate. Source freshness, canonical integration, live Atlas publication, and independent Lean replay are separate evidence stages.
