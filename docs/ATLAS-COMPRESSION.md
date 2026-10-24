# Optional Atlas compression tool

The complete Proof Atlas must fit the existing 768 KiB gzip transport budget.
The builder first tries its existing zlib and 7-Zip candidates. If those exceed
the budget, an optional isolated Zopfli installation can try a more expensive
lossless encoding. No graph nodes, edges, or metadata are removed.

Install it explicitly from the repository root:

```sh
python3 -m venv .venv/atlas-compression
.venv/atlas-compression/bin/python -m pip install -r scripts/requirements-atlas-compression.txt
```

The `.venv/` directory is already ignored. Any supported Python interpreter
can create this environment. The builder discovers its `bin/python` without
changing the interpreter used by the rest of the pipeline. To use an existing
isolated installation elsewhere, set `PHYSPROOF_ATLAS_ZOPFLI_PYTHON` to the
absolute path of its Python executable.

Builds never install packages. The optional subprocess has a 120-second timeout
and uses 50 optimization iterations with unrestricted block splitting. Its
output is accepted only if a single complete gzip member decodes to every
original byte and is smaller than the existing best candidate. Missing tools,
timeouts, failures, corruption, and trailing or concatenated streams retain
the existing candidate. The final size gate still fails if no candidate fits.
Gzip timestamps and the OS marker are normalized; output is deterministic for
fixed input and the same installed compressor versions.

Run `python3 scripts/tests/test_atlas_compression.py` for transport regressions.
Set `PHYSPROOF_ATLAS_COMPRESSION_BLOB` to a complete release binary to include
the full-payload roundtrip, repeatability, and unchanged-budget check. Such a
test establishes encoding fidelity; source freshness and live publication
remain separate gates.
