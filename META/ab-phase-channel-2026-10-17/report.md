# Finite random-phase channels and accessible records

The owned proof lane extends reviewed dependency
`c53b41d9e0a0df767486af8e42fd31fe3a31be07` without changing any earlier source.
The theory constructs finite Kraus operators
`K_k = sqrt(p_k) diag(1, exp(i delta_k))`, proves their completeness, and
packages the resulting map as an actual CPTP channel. A coherent isometry stores
the branch index; tracing out this record gives the same channel for every input
density. A second, explicitly classically flagged extension gives that same
reduced channel. Consequently every finite POVM on the path has exactly the same
outcome distribution in the two extensions.

This is a finite, lossless model with a specified state-independent phase law.
It does not determine a unique physical environment from a reduced channel.
Joint discrimination assumes access to the specified record basis and compares
the two concrete extensions defined here.

The populated example has weights 16/25 and 9/25 at phases zero and pi, giving
coherence 7/25. Both path and record marginal density matrices coincide. The
joint path-Z/record-X POVM is positive and complete; all outcomes are retained.
The proved exact outcome laws are:

| Outcome | Coherent extension | Classically flagged extension |
| --- | ---: | ---: |
| (0,0) | 49/100 | 1/4 |
| (0,1) | 1/100 | 1/4 |
| (1,0) | 1/100 | 1/4 |
| (1,1) | 49/100 | 1/4 |

An explicit path recombiner POVM gives probabilities 16/25 and 9/25. Its
origin-setting probability is identified with the predecessor's norm-derived
port amplitude. The separate amplitude theorem gives the full phase fringe
through the actual normalized channel record vectors and their overlap; this
is not a claim that the density/POVM identification has been formalized at
every phase setting. The fixed-setting contrast is 7/25; those settings are
extremal because the overlap is real and nonnegative.

Primary provenance and the scope of its interpretation are in `source-audit.md`.
Schwindt, Kwiat and Englert's optical record analysis supports the ideal
path-record interpretation, not the chosen rational law or electron apparatus
calibration. The old AB action/flux assumption remains explicit, and the stored
1 +/- 0.03 ratio and unresolved uncertainty provenance are preserved byte for
byte. No continuum dynamics, Stokes theorem, density reconstruction, detector
loss, experimental confidence calculation, or new empirical certification is
claimed.

Targeted build-08 passed 8,322 jobs with all 40 strict axiom guards. A separate
no-build preflight-09 passed, followed by the normal explicit root-plus-both-modules
build-full-10: exit 0, 9,085 jobs, unchanged source hashes and root lint passed.
This used the private incremental cache, not a clean kernel replay. Three
non-material style warnings remain: two flexible-simp warnings in the coordinate
identity and one unnecessary sequence-focus warning in a scalar control proof.
Independent exact-hash read-only review passed; see `independent-review.json`.

The scoped header check passed 2/2 with zero warnings; the honesty scans found
no conditional/tautological claims, axiom-discharge findings or vacuous exfalso
findings. Ten original source/root/pin files remain byte-identical to the base.
All seven failed attempts, successful target, distinct preflight and final full
attempt have original sources/logs/receipts retained in `logs.tar.gz`, with every
member and the archive hash bound in `logs-manifest.json`. Unpacked local copies
are ignored solely to avoid duplicating the committed archive; extracting it
into this META directory restores the input to the evidence packaging helper. Downloaded copyrighted
full text remains private; only URLs, locators and hashes are committed.

The source/evidence commit is `6117bbfe6275468a1c4d69207dee68990eb53392`, with a verified good signature and normal hooks passed. The catalogue guard reported non-blocking drift and left its working copy unchanged; regeneration stays with the integrator. A metadata receipt commit and registry submission complete the worker handoff. Integration, clean
replay, hosted CI, deployment and public readback remain separate and pending.
