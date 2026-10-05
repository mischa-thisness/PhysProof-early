# Landing mutation controls

After building `BorelGradeUnbounded`, run from the repository root:

```sh
python3 META/s912-unbounded-scope/landing-controls/run.py
```

The runner extracts four current theorem bodies into fresh declaration names,
then generates one positive and one deliberately false statement for each unit.
Only the stated conclusion changes; the original proof body stays intact.

| Unit | Extracted proof | Planted mutation |
| --- | --- | --- |
| 0 | Polarisation bridge | Swap the two scalar-integral state slots |
| 1 | Unbounded diagonal integral | Negate the expected integral |
| 2 | Unbounded isometry | Negate the squared-norm integral |
| 3 | Clamp/truncation difference bound | Halve the bound |

Success requires all four originals to compile and all four mutants to fail
with proof failures, not missing imports or unknown names. The runner writes
each compiler log and a JSON summary to a temporary directory (or the supplied
`--output-dir`). `--generate-only` refreshes fixtures without invoking Lean.
These checks test sensitivity of the copied proofs to wrong conclusions;
they do not replace the library build or kernel-dependency guards.
