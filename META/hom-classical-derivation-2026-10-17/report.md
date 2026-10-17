# Derived classical HOM comparison and validation bridges

The classical comparison used by the HOM validation records now has a proved
model-class bound. Finite mixtures of nonnegative pulse energies obey visibility
between zero and one half under explicit conditional effective-phase moments.
The proof derives the reference, output normalization and coincidence expression;
it does not take the visibility ceiling as a premise. Three new theorems connect
that model to the existing numerical validation intervals.

This is a conditional physical-model derivation. It does not authenticate the
recorded experiments or establish that their apparatus satisfies the premises.

## Ownership and reproducibility

- Investigation: `hom-classical-derivation-2026-10-17`.
- Agent: Codex classical HOM derivation worker; session unassigned.
- Base: fetched `origin/main`, `5dd1fec875bca46e4a78c1936f4999d69168072e`.
- Branch: `codex/hom-classical-derivation`.
- Owned paths: `PhysProof/Physics/Quantum/ClassicalHOM.lean`,
  `PhysProof/Validation/QuantumInfo/HOMDipTest.lean`, and this evidence directory.
- Gemini retains canonical lifecycle, integration, generated stores and publication.
  Claude claims remain respected. This worker did not start or close a session.
- Builds use the repository wrapper, a private writable dependency cache,
  `LAKE_NO_EMIT=1`, explicit investigation identity, and no borrowed session ID.

The final registry submission pins the signed worker commit. `validation.json`
binds the commands, results and dependency receipt to SHA-256 hashes of both
changed Lean files. The before/after hashes establish that source did not change
during the final build. This is local compilation evidence, not hosted CI or a
fresh whole-environment kernel replay.

## Derivation and controls

For each pulse class, X and Y are nonnegative integrated energies, q is squared
mode overlap in [0,1], and phi includes the complex overlap's argument. The
specified balanced field response is

    I_plus/minus = (X+Y)/2 +/- sqrt(X Y q) cos(phi).

Output energies are proved nonnegative and their sum equals X+Y. Their product
is derived by multiplication. The finite conditional phase law has first cosine
moment zero and squared-cosine moment one half. These are assumptions about each
pulse class; neither marginal randomization alone nor first-order incoherence
alone is substituted for them.

For the outer pulse mixture define

    D = E[((X+Y)/2)^2],  B = E[X Y q],  C = E[I_plus I_minus].

The key identity

    4 (((X+Y)/2)^2 - X Y q) = (X-Y)^2 + 4 X Y (1-q)

gives 0 <= B <= D. Conditional phase averaging gives C = D-B/2, so for D>0,

    V = (D-C)/D = B/(2D),  0 <= V <= 1/2.

The same ensemble with q=0 is the reference. Its coincidence is proved equal to
D. Both settings' actual mean-output products equal E[(X+Y)/2]^2 under the first
conditional moment. That denominator is proved positive from D>0. Consequently
visibility computed from each setting's actual normalized correlation equals V;
the reference correlation is not silently assumed to equal one.

| Checked control | Result | What it checks |
| --- | --- | --- |
| Equal energies, unit overlap, four cardinal phases | V=1/2 | The bound is attained by an inhabited model. |
| Equal energies, opposite phases 0 and pi | First moment zero, V=1 | First-order incoherence alone cannot establish the ceiling. |
| Energy correlated with two phase classes | Marginal moments zero and one half, V=4/5 | Marginal phase randomization does not replace conditional moments. |
| Dark ensemble | D=0 | The physical visibility theorem excludes zero reference. |

The response law and product-energy coincidence rule are model inputs. Maxwell
dynamics, continuous mode functions, actual photodetection, finite gate effects,
detector calibration and source identification are not derived here. No input
energy independence is assumed.

## Validation bridge and preserved records

The new theorems in `HOMDipTest.lean` are:

- `hom_randomized_classical_visibility_band`: the model visibility belongs to the
  band ending at the stored theoretical ceiling.
- `hom_1987_excludes_randomized_classical_model`: no model satisfying the stated
  premises has visibility in the stored [0.78,0.88] interval.
- `hom_modern_excludes_randomized_classical_model`: the analogous exclusion for
  the stored [0.98,1.00] interval.

The exact source extraction for 0.83 +/- 0.05 remains unresolved. The modern
0.99 +/- 0.01 record retains its citation defect. These are interval statements
about encoded records, not authentication of either measurement or statistical
confidence coverage. The classical ceiling record is a theoretical reference
despite its legacy `Measurement` representation.

All pre-existing Lean declarations, values, signatures, proof bodies and string
contents are unchanged. `check-preservation.py` removes only the named additions
and compares the remaining program against the pinned base, ignoring comments
and code whitespace while preserving strings. `preservation.json` records the
matching canonical-code hashes. The three experiment blocks retain all numerical
values, uncertainties, bands and source fields. One display label now says
"Classical field HOM visibility ceiling (conditional phase model)" rather than
equating the classical field ceiling with distinguishable quantum photons.
Surrounding explanatory prose now states the proved scope and provenance limits.

## Literature evidence

[Sadana et al., PRA 100, 013839 (2019)](https://doi.org/10.1103/PhysRevA.100.013839)
and its [full-text arXiv version](https://arxiv.org/html/1810.01297), inspected
2026-10-17, supply the equal-energy phase controls. Equations 1-3 define visibility
and normalized integrated-energy correlation and show its phase dependence;
Appendix A gives the field calculation. The opposite-phase classical example
explains why the ceiling needs restricted phase assumptions. The unequal-energy
finite-mixture extension and its marginal-randomization control are our algebraic
derivations, not experimental findings attributed to that paper. No paper datum
was inserted into a validation record.

The scholarly lookup receipt agrees across Crossref and OpenAlex. Semantic
Scholar returned HTTP 429, retained in the stderr receipt. The helper crashes
under system Python 3.14 before parsing due to an unescaped percent in argparse
help; the installed Python 3.13 runtime completed the lookup and self-tests.
No shared tool was modified. `scholarly-search.py --self-test` passed all six
suites, `enrich-references --self-test` passed 20/20, and the untitled-citation
audit completed. Its generated output was retained here and restored out of the
unclaimed checkout path.

## Review and validation

Independent source review checked the phase assumptions, non-vacuity, algebra,
actual singles normalization and interval bridges. It found no remaining
mathematical defect. Its requests to identify effective phase, use actual means,
and qualify older universal-classical prose are included. Review also supplied
the reproducible preservation check; it did not run the build.

- Final targeted wrapper build: PASS, 8,273 jobs (`build-06.log`).
- Final full wrapper build after prose corrections: PASS, 9,080 jobs
  (`build-final-full.log`); all six project linters passed, zero errors across
  21,918 declarations plus 22,322 automatically generated declarations.
- Twelve new pure-kernel guards in ClassicalHOM and three new validation guards
  passed. No new sorry, custom axiom or native-decision shortcut was introduced.
- Source preservation: PASS; final source hashes are identical before and after
  the full build. All private package revisions match the pinned manifest.
- Source and authored-evidence whitespace checks: PASS. The all-file check flags
  whitespace inherited in raw build transcripts; `diff-check-raw.log` preserves
  those diagnostics and the transcripts remain byte-for-byte evidence.
- Earlier failed attempts remain in their raw logs: incorrect Mathlib import
  names, an automation gap for positivity, and a rational-to-real coercion in the
  validation bridge. These were repaired without changing the intended claims.

Inherited dependency warnings and existing project admissions remain visible in
the full logs. Guarded new theorems are separate from the project's overall
admission status. Build job counts describe Lake's task graph, including cached
and replayed work; they are not counts of newly proved declarations.

## Integration handoff

This lane has no dependency on the separately submitted detector lane, whose
fixed commit is `d075c609caed9c35f2803760126de53a5b92d5f0` on
`codex/hom-detector-response`. Both share the base above and touch disjoint source
paths. The detector evidence explains stable-response cancellation, common-rate
background suppression and an actual-state changing-response counterexample.

The classical module is already reachable through the existing root import of
HOMDipTest. The integrator must add the detector module to its chosen root
aggregation after reviewing that submission. Merge fixed SHAs through the
registry, run the full integration build and required smoke checks, then
regenerate canonical dashboard, atlas and experimental-validation outputs.
Publication and live readback remain the integrator's responsibility. These
worker receipts do not claim integration, deployment, public freshness or
empirical calibration.

The most useful scientific continuation is source-backed extraction of the
recorded visibility and uncertainty, followed by independent calibration of
phase moments, source overlap, reference protocol and detector response for a
named apparatus. Replacing or fitting recorded numbers is not part of this work.
