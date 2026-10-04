# Reviewed progress evidence

Review anchored at source revision `f9793841f73b70ed30dc529de6ba71920225d125`.
The annotations live in `data/progress-evidence.json`; no Lean declarations were changed.

## Coverage and verification

- Seven landmarks: Stone, finite It from Bit, native Borel spectral theorem,
  rich structural AWARENESS, the Yang–Mills target, free scalar Wightman theory,
  and an intentional permanent is–ought admission.
- Five reviewed milestones: native Borel evolution without a supplied all-sets
  witness; full generator-domain characterization; a genuinely stronger
  structural witness; plaquettes extended to closed rectangular loops; and
  identification of two operator constructions to reuse proved laws.
- Five reuse candidates, to be measured only through compiler declaration-use
  edges; the annotations themselves do not assert a number of consumers.
- One open frontier item from the road registry, with its pending design
  decision preserved. A proved single-plaquette positivity theorem is not
  silently promoted to a general rectangular-loop instance.
- Five pure-kernel refutation witnesses and one separate model-limitation
  witness. The latter is not counted as a refuted axiom or failed approach.

Validation output:

```text
PASS: 28 exact compiler declaration names/lines;
9 historical revision/line references; 0 errors
```

The current references were checked against the canonical compiled `.ilean`
`decls` dictionaries (identifier positions are zero-based), after confirming
that each referenced Lean source was byte-identical between canonical checkout
and this worktree. Historical references were read from their exact Git object
and checked at the named line. All six dead-end/model-limitation witnesses are
present in compiler declarations and absent from the current complete impure
census. The project census excludes the standard kernel trio; this is not a
fresh independent environment replay.

## Session 914 comparison

Before: `261de203baf0352b53f66c94d376b93de72cc9f9`.
After: `3af4a3c40bbbaaaa79bd18064ebd139b52f82dbe`.

Both corresponding committed kernel censuses exist. Before the change, the
former `PhysProof.stones_theorem_bijection_nontrivial_axiom` and
`PhysProof.stones_theorem_unconditional` both depended on the former axiom.
Afterward the former name denotes a theorem, and both declarations have only
the kernel trust base. The historical comparison must keep the axiom-to-theorem
replacement distinct from the downstream existing-theorem promotion, and from
new helper declarations. Declared types are retained; this is not deletion
counted as a proof.

A particularly important limit: the earlier supplied-spectral-witness forward
theorem already proved mutual operator extensions. Session 914 must not be
described as the first proof beyond a core in all previous formulations.
Its advance removes the supplied witness requirement and proves the exact
domain for the native Borel construction.

## Remaining assumptions and honest limits

At review, the two Yang–Mills dependencies are
`compact_simple_classification` and
`constructive_yang_mills_existence_axiom`. The capstone is axiom-discharged,
not a Clay proof. The former is mathematical classification, despite the older
stratification heuristic calling it Physics Standard; the reviewed annotation
uses mathematical debt.

Free scalar Wightman theory retains sixteen named nonstandard mathematical
dependencies. These concern the formal model's representation, spectrum,
locality, covariance, and Fock-space construction; calling them physics
postulates would obscure the missing mathematical construction.

The is–ought admission deliberately retains `sorryAx`. Its own source says
the literal proposition admits degenerate witnesses; the sorry is a protected
symbolic marker, not a difficult unresolved formal theorem.

Source-level docs sometimes retain old compiler-trust descriptions. Current
compiler membership plus the complete kernel census governs current trust;
historical milestone sessions do not certify today's closure.

## Existing declaration-index caveat found during review

The source-scanned `.decl-index.json` loses namespaces after named sections
because `scripts/build-decl-index.py` pops the namespace stack for every
`end`. Concrete examples:

- `PhysProof.stones_theorem_unconditional` has no namespace in the index.
- `PhysProof.WilsonGibbs.haar_point_refutes_positivity` loses WilsonGibbs.
- `PhysProof.ProjectionValuedMeasure.stepApproxLimit_not_indicatorCalculus`
  loses ProjectionValuedMeasure.

Compiler `.ilean` declarations confirm the qualified names in this evidence
file. This was reported to the metrics and integration owners. The evidence
must not be renamed to match the faulty source index.

## Exclusions

The archived s906 `sturm_count_general_refuted` probe is a useful historical
record, but it is not a live root-imported declaration. It is not silently
counted as a currently rebuilt theorem. Current live bisection and impossible
minor-guard witnesses carry the initial illustration instead.

No failed attempt, axiom deletion by itself, or source comment is counted as a
kernel refutation. No new frontier gaps are invented to fill an empty list.

## Historical census pairing review

This is a retrospective review of the exact archived source/census pairs. The
original census format records generation time and the maximum source mtime,
but has no whole-source fingerprint. The fingerprints below pin the inputs
reviewed now; they do not retroactively create a cryptographic receipt for
the original census-generation process.

| Input | Before session 914 | After session 914 |
|---|---|---|
| Revision | `261de203baf0352b53f66c94d376b93de72cc9f9` | `3af4a3c40bbbaaaa79bd18064ebd139b52f82dbe` |
| Census generated UTC | `2026-10-04T00:31:45.299314+00:00` | `2026-10-04T18:45:48.783662+00:00` |
| Source inventory fingerprint | `5f0078f21601d4cbe5d4cb80a882072e579d18e150d8f322a486efaee10f99e0` | `a6ff137b802ceee0fa8b99ce540df4be4281aa037c126f9384440a0d6ad8ce0d` |
| Census fingerprint | `e562a07150e5ce201a4a755188a81605b8a63968350b663dc2263ffe68e9b7b8` | `45e5989c45f6920cc1777b13cf313eb9f4f332820e3f120019cdc1f75f3b83b1` |

The source fingerprint is SHA256 of the newline-joined, path-sorted sequence
`path + TAB + SHA256(file bytes)` over all `PhysProof/**/*.lean` and
`PhysProof.lean` in that exact Git archive. The census fingerprint is SHA256
of Python `json.dumps(census, sort_keys=True)` for the committed census.
Both archived censuses report the same 443 nonempty measured modules; their
scanned populations are 20,720 and 20,738 respectively. The two retained Stone
declaration types were reviewed unchanged, and the axiom-to-theorem kind change
is explicit rather than inferred from a disappearing name.

Supporting records read during review:

- `JOURNAL/session-913.md:192` records the full 8,760-job build, root guards,
  and its honest limits. `META/stone-uniqueness-2026-10-03/verification.json`
  additionally records exit 0 and hashes of the root and Stone sources; both
  match the before-revision Git blobs.
- `META/stone-borel-2026-10-04/VALIDATION.md:67` records the full 8,760-job
  build and independent same-signature review. Its publication receipt binds
  four Lean source hashes, all checked against the archived after-session
  source. The complete source inventory is unchanged between the proof commit
  and the later verification-record commit.

The comparison is therefore a reviewed historical pairing with pinned inputs,
not a new Lean run and not an independent kernel replay. Unreviewed future
historical pairs should remain unavailable until their pairing is established.
