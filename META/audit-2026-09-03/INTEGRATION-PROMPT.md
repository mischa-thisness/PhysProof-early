# Next-session prompt — integrate every audit finding into papers, dashboard and Lean

> Paste the block below as the session's opening instruction. Everything it
> refers to is in the repository; nothing depends on the audit session's
> context surviving.

---

## THE TASK

The 2026-09-01 → 09-08 papers+source audit is complete and fully verified.
**Integrate its findings into the project**: correct the Lean source, revise
and re-version the papers, update the dashboard and the always-loaded docs,
and land the four axiom retirements. Mischa authorised full integration on
2026-09-08 ("I want all findings fully integrated into the project"), which is
the approval AUTONOMY.md requires for the Level-3 items listed below —
including content changes to `Papers/awareness/` and
`Papers/in-verse-elephant/`, Lean statement changes, and the public-count
changes they cause.

Read first, in this order:

1. `META/audit-papers-source-2026-09-05.md` — the report. §1 is the headline
   set, §3 per paper, §4 per source unit, §5 the ranked recommendation list.
2. `META/audit-2026-09-03/DIGEST-critical-major.md` — all 657 critical and
   major findings, each with location, evidence, proposed fix, and the
   **verifier's verdict triple** (reproduce / already-handled / fix-quality).
3. `META/audit-2026-09-03/raw/findings/*.jsonl` and `raw/verdicts/*.jsonl` —
   every finding of every severity, one JSON object per line, keyed by unit.
   `raw/aggregate.py` regenerates `raw/aggregate.md` (all severities, rendered).
4. `AUTONOMY.md`, `PROTOCOLS.md`, `DIRECTIVES.md`, `CLAUDE.md` Core Principles.

**Scale.** 2,365 findings, of which **2,255 are actionable** (confirmed or
partially confirmed, not already-handled): 49 critical, 566 major, 1,049 minor,
492 enhancement, 99 informational. By autonomy: ~1,074 L1, ~566 L2, ~359 L3,
~256 unlabelled (judge each). By group: 1,281 source, 718 papers, 256 research
developments (these are *citations to add*, not defects). This is many
sessions of work. Work in the batch order below; land each batch as its own
commit; never batch a Lean statement change together with prose.

## THE FOUR GUARDRAILS — read before touching anything

1. **Do not integrate the 22 refuted findings.** They are marked
   `"reproduce": "refuted"` in `raw/verdicts/`. Report §1.3a explains the seven
   paper ones. Two of them would have *introduced* errors: the common-model
   Landauer theorem is correct as written (the trailing `10^9` is the headroom
   factor being proved, not a stray factor), and the Table 1/Table 2 assumption
   count would have put a wrong number on eleven surfaces.
2. **Where the verifier said `fix_needs_change` or `fix_wrong`, use the
   verifier's `corrected_finding`, not the finder's `proposed_fix`.** Roughly a
   third of fixes carry a correction. Several finder fixes were over-corrections
   of the s738 class.
3. **Core Principle 5 is absolute.** Every statement fix must *strengthen or
   restate*, never weaken a conclusion to make it close. Where the honest form
   does not close, leave `sorry` with a `-- NOTE:`. Never close a
   `permanent-by-design` or `honest-open-gap` sorry; the 87 already-handled
   findings include several that only look like defects because a permanent
   sorry is doing its job.
4. **Do not deploy the dashboard blind.** The live site is published from a
   tree that is *not* in this repo or on origin, the divergence is two-way, and
   it serves 8 modules we do not have (preserved at
   `META/orphaned-dashboard-tree-2026-09-07/`). Check
   `/api/atlas/manifest` `sources.gitHead` before any publish, and read
   `memory/project_dashboard_published_from_absent_clone.md`. Dashboard *source*
   edits are fine; `push-dashboard.sh` and `make deploy` are not, until that is
   resolved.

## BATCH ORDER

Each batch: verify the finding against the current tree (it may have been fixed
since), apply the corrected fix, build if Lean changed, write the erratum, commit
with the finding ids in the message.

**Batch 1 — soundness (L3, do first; four axioms are known false).**
- `prop-2026-09-04-001`: `adjointFieldMap_exists_axiom`
  (`Analysis/Distribution/OperatorValuedDistribution.lean:259`) is FALSE.
  Reproducer `META/audit-2026-09-03/ovd-refute.lean.txt` (4 s). Fix as the
  docstring itself names: add the `adjoint_vector_exists` field to
  `OperatorValuedDistribution`, delete the axiom, supply the field at every
  constructor. 5 carriers, all in-module.
- `prop-2026-09-08-001`: `bisectLimit_is_eigenvalue_axiom` and
  `bisectNth_converges_to_ith_axiom` (`FiniteDimSpectral.lean:804`, `:841`) are
  each FALSE on their own. Reproducer `bisect-axioms-refute.lean.txt`.
  Land both refutations in hypothesis form + `assert_pure_kernel`, register in
  `.refuted-axioms.json`, restate the two public wrappers as open sorrys, and
  correct the two `MathLibDebt.lean` entries that still call them ordinary debt.
- `prop-2026-09-05-001`: delete the private
  `constructSpectralPVM_domain_scalarMeasure_axiom` and its wrapper. **Cite
  `domain_secondMoment_characterisation_yields_false` (SpectralTheorem.lean:1047,
  pure kernel, universally quantified in the PVM) as the warrant** — my probe
  alone shows only that the pair is jointly inconsistent.
- S4: `@[implemented_by]` on `bfRun`/`bfRunOnInput`
  (`ItFromBit/Interpreter.lean:459`) is not spec-equal, so `native_decide` on
  any `bfRun*` goal is unsound. Either make the fast interpreter spec-equal
  (signed tape) or drop the attribute, then re-audit every `native_decide` in
  the bitmap chain.
- S5–S8: `hWfPC` unsatisfiable (`TuringComplete.lean:4284`);
  `FiniteVolumeSchwingerFamily` empty (`ThermodynamicLimit.lean:139`);
  `schwingerDysonCondition` unsatisfiable and consumed by the Clay capstone
  (`WightmanAxioms.lean:847`, `YangMillsMassGap.lean:454`);
  `freeScalarField_fieldMap_map_add_axiom` (`ScalarField.lean:898`, 9 carriers).

**Batch 2 — the rest of the Lean statement work (L3).** Report §1.3 and §4:
`CameronMartinSpace` is `Range C`, not `Range C^{1/2}`; `HasMassGap` has no
vacuum conjunct; `OSTheory.hasMassGap` is satisfiable only at `S₂ ≡ 0`;
`chromatic_number_of_plane_ge_four` does not state χ(ℝ²) ≥ 4; `lieDim` is
`rfl`-equal across all compact simple groups; the cyclic capstone's fourth
conjunct is a closed numeral; `typeCheck_sound` is an axiom that is a theorem;
`IsDefEq.closedN'` is stronger than the Lean4Lean theorem it cites.

**Batch 3 — honest-count taxonomy (L3, moves public numbers).** Seven
done+genuine declarations carry `sorryAx` (`holonomy`, `holonomyGroup`,
`holonomyGroup_one_mem`, `parallelTransport`, `parallelTransport_const_loop`,
`wick_rotation_wightman_to_schwinger`, `massGap_equivalence`) — correcting this
moves genuine 557 → 550. Also: `integralBounded_indicatorBdd_tendsto` counted
axiom-discharged rather than warrant-empty; SO(3) and Hille–Yosida theorems
excluded as `stale`; `killingForm_negative_definite` mislabelled;
`ProofKind` has five constructors against the framework's six buckets. Re-run
the classifier and refresh every AUTO-STATE surface in one commit.

**Batch 4 — Validation measurements (L3, empirical).** ~16 mis-sourced or
mis-encoded records: Giustina/Shalm CHSH values that neither paper reports, the
Aspect DOI, `alpha_s_1tev` symmetrisation, Higgs "combined" citing an
ATLAS-only paper, muon g−2 on the superseded WP20 prediction, Lamb shift, m_b
outside its own interval per PDG 2026, `bcs_gap_ratio` citing a polynomial-zeros
paper, the Holevo DOI that does not exist, Toyabe's efficiency read as a work
ratio, Koski numbers absent from the paper, the Jun 2014 unit conversion, and
the Myrheim–Meyer closed form that is wrong by factors of 4.8 to 11.7. Each
needs the source re-fetched before the value is changed.

**Batch 5 — yang-mills V0.3 (L2, the largest single paper).** 70 findings.
A cited theorem that never existed (`wilsonAction_continuous`); three reference
DOIs resolving to unrelated papers; four stale "remains open" for a theorem
closed in s450; Figure 1 described as an import DAG when it is a `blockedBy`
DAG, with node counts that have moved 109 → 128; "nine sorry-free companions"
where the census puts seven impure; a CI claim with no CI; Glimm–Jaffe cited
for the SSH model and for "mass gap ⇒ confinement"; the Eriksson record and its
author's complete-solution assertion; and the OSforGFF/lgt engagement (§2).

**Batch 6 — awareness V4.2 and in-verse V1.5 (L3, gated papers).** Report §3.
Two fabricated DOIs; `K_hasGap_bounded` bounds 29 AST nodes, not the
102-character program; the Bekenstein formula carries `k_B` in the bits form;
one of four closures is conditional-form; the `native_decide` disclosure is
stale since s787; Figure 4 and Figure 7 predate their own corrections. For
in-verse: the Appendix C quotation attributed to a heartbeat that never
contained it (add it to `quotes.json` either way); `is_implies_ought_gap`
polarity; the Pati-Salam exhibit that does not exist; and "the Ĥ¹ computation
remains unattempted", which s879 performed — its abelian shadow *fired*.

**Batch 7 — the other nine published papers (L2).** Per-paper erratum lists in
report §3: chiang-reply, compression-intelligence, proof-indigestion,
language-of-thought, common-model, aware-sun, objectivity-geometry,
einselection (whose collective-computation benchmark encodes the right numbers
for the wrong quantity — a Measurement change, so L3), quantum-cyclic-universe,
validation-as-proof, signed-riesz.

**Batch 8 — predrafts (L2, unpublished, cheap).** bootstrap, gup, riemann:
~60 stale `File.lean:NNN` citations each, the `spectral_theorem_axiom`
narration of a declaration deleted in s797, gup's Spin(10) representation-theory
error and ill-defined SU(5) embedding, riemann's two bad DOIs and its
N(10¹³) off by a factor 2.2.

**Batch 9 — docs, ledgers, dashboard source (L1/L2).** 26 narrations of the
deleted `spectral_theorem_axiom`; README's "Six papers" against fourteen live;
"eleven" vs "twelve" companion papers in CLAUDE.md; the retired "strictly
weaker" phrasing; einselection missing from the `Papers/README.md` ledger; the
version cells in `site-registry.js` and the dropdown that print V4.0/V1.3
against V4.1/V1.4; the `MathLibDebt.lean` registry sweep; `.papers-db` three
months stale (regenerate, and guard the two pages that regress).

**Batch 10 — tooling (L2, s837 blanket).** A DOI-resolution lint over
`refs.bib` and the Lean REFERENCES blocks would have caught eleven of this
audit's findings by itself. Also: extend `verify-paper-quotes.py` to every
`<cite>` in the served HTML, not just manifest entries; allowlist withdrawal
notices in `lint-name-existence.py`; repair `barePropField`, which has been
unable to fire since s253; label the 19 of 47 integrity targets that cannot
fail.

**Batch 11 — new citations (enhancement).** The 256 verified research
developments in `raw/findings/{mathlib-lean,constructive-qft-yang-mills,…}.jsonl`,
each with a fetched URL and a named target file. Highest value: OSforGFF/lgt
engagement in the YM paper and the charter; Zhu et al. (not "Touil et al.") in
both quantum-Darwinism papers; Tao's written ICM version; the Palomar registry;
GWTC-5.0, DESI DR2, EHT 2017–2021, PDG 2026.

## PER-BATCH PROTOCOL

1. **Re-verify before editing.** The tree moved during and after the audit
   (s902 deletions, the 2026-09-07 count corrections). Confirm the defect is
   still present; if it is gone, record that instead of editing.
2. **Lean changes**: build through `bash scripts/lake-build.sh`, never raw
   `lake build`. A statement change is not done until the build is green.
   Long builds must be detached.
3. **Paper changes**: bump the version, write the erratum entry in the paper's
   own changelog (that is the project's honest mechanism for a published
   correction), update `Papers/README.md`'s ledger row, the papers-index skill
   entry, and `CLAUDE.md` if it names the version — then regenerate the bundle
   with the paper's `scripts/bundle-*.js`.
4. **Public counts**: after any Lean change, re-run the classifier and refresh
   the AUTO-STATE markers in the same commit. Check `git diff --cached` before
   committing — the index has held blobs older than HEAD before.
5. **Commit per batch**, listing finding ids, and push. Emit live-feed events
   and write the journal as the session protocol requires.

## OPERATIONAL NOTES

- Fable 5.1 credits are exhausted; the session model is Opus 5. Subagents
  inherit it — omit the `model` parameter.
- The account's usage window yields roughly 25 agent-tasks per five hours. If
  you fan out, use the checkpoint protocol in
  `memory/feedback_agent_dispatch_incremental_writes.md`: a findings file per
  unit, appended per item, waves of three, verifiers reading files. Fleets
  without it lose everything at the window boundary.
- A sibling session (`physproof-bd`) may be working in the same tree. Check
  `ListAgents` and coordinate before regenerating shared state
  (`.sorry-db`, `.proof-kind-summary.json`, `.module-import-graph.json`).
- Lean probes: scratch file outside the repo, then
  `cd <repo> && flock -w 900 <lock> timeout 600 lake env lean <file>`.

## DEFINITION OF DONE

Every actionable finding is either applied, or recorded in the report with a
one-line reason for not applying it (already fixed, superseded, or a judgment
call against it). The build is green. The four false axioms are gone or
registered. Every paper that changed carries a version bump and an erratum
entry. Every published count reconciles with the classifier. No
`permanent-by-design` sorry has been closed. The report's §5 recommendation
list is annotated with what landed and where.
