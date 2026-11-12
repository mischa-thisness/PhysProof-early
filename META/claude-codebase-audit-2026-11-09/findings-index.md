# All 259 findings, one line each

Audited tree: 768f3ac68. Full text, evidence and proposed fixes are in `findings.json` (field `id`).

Status: **rechecked** = I re-opened the evidence and reproduced it; **rechecked-partly** = core reproduced, part not re-derived; **agent-confirmed / agent-partly** = an independent skeptic agent's verdict; **single-source** = one auditor's report with file:line evidence, not independently re-checked. Severity runs 5 (wrong public claim, honesty problem, or broken for visitors) to 1 (cosmetic).

## lean-targets

The capstone Lean files are mostly honest in place: headers and docstrings in YangMillsMassGap, MassGapFromLattice, SpectralGapHierarchy, PregeometryTarget and HolographicEntropy say plainly which theorems return their hypotheses, rest on axioms or are vacuous, and kernel probes of about 60 headline theorems matched those disclosures. The weak points are around the source. README still shows the Yang-Mills target as a `sorry` (it is an axiom-backed pair) and lists a hypothesis-returning theorem as proved. The public "567 genuine" includes at least eight theorems their own docstrings call vacuous. The proof-chain ledger counts a definition as a proved step. Several in-file axiom records are stale. The 59 Grid files were only sampled.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-targets-01 | 5 | honesty | rechecked+agent-confirmed | README shows the Yang-Mills target as an open `sorry`; the source has no sorry and closes it through an axiom |
| lean-targets-03 | 5 | honesty | agent-partly | At least eight Targets theorems that their own docstrings call vacuous are counted in the public '567 genuine' |
| lean-targets-02 | 5 | honesty | rechecked+agent-confirmed | README lists `spectral_gap_hierarchy` as a proven result ('QCD gap = crystal band gap', 'proved!'); the theorem returns its two hypotheses |
| lean-targets-04 | 4 | honesty | agent-partly | The 'proof chain' ledger marks Non-Triviality as proved on the strength of a definition, and two key results name declarations that do not exist |
| lean-targets-06 | 3 | doc-drift | agent-confirmed | The 'Axiom audit trail' at the end of YangMillsMassGap.lean describes a file that no longer exists |
| lean-targets-05 | 3 | doc-drift | agent-confirmed | GrandUnification.lean still says the Spin(10) anomaly conjunct rests on an axiom; it was proved on 2026-10-26 |
| lean-targets-07 | 3 | doc-drift | agent-partly | README's Targets map is 63 files behind and mislabels two capstones |
| lean-targets-08 | 3 | bug | rechecked+agent-confirmed | The lattice transfer-matrix kernel still applies the coupling β twice; flagged in September, unfixed and not disclosed in the file |

## lean-qft-fields

The free scalar field is the solid part: a real Wightman theory with proved covariance, vacuum uniqueness, spectral condition, nontriviality and an unconditional mass gap; its one remaining axiom (locality) is already proved downstream and only an import-order move keeps it declared. The weak parts are older scaffolds: OSTheory (proved to be the zero theory only), LCQFT, Epstein-Glaser and 2D Yang-Mills are closed-form or tautological, admitted in source comments but still counted as 'genuine' and described optimistically in README, narratives and the charter. A September audit confirmed most of this; its fixes were not applied and no ledger tracks them. Not read line by line: CPTTheorem, Reconstruction, FockSpace, about 90 October free-field leaves.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-qft-fields-03 | 5 | honesty | agent-partly | Nine 'genuine' proofs in this area are trivial or conditional by their own source comments, and still count in the public 567 |
| lean-qft-fields-04 | 4 | feature-gap | rechecked-partly+agent-partly | The free scalar field's last axiom is already proved as a theorem; one file move makes the first axiom-free Wightman theory with a mass gap |
| lean-qft-fields-05 | 4 | doc-drift | rechecked+agent-confirmed | Public descriptions of the OS axioms still say the simplification is harmless, after the project proved it collapses every OS theory to the zero theory |
| lean-qft-fields-02 | 4 | doc-drift | rechecked+agent-partly | README roadmap says the free scalar field rests on 15 private axioms; the code has one |
| lean-qft-fields-01 | 4 | honesty | rechecked+agent-confirmed | The '2D Yang-Mills exact mass gap' is still a formula defined to be g^2 N/2 (and not the lowest SU(2) level), two months after an audit confirmed it |
| lean-qft-fields-06 | 4 | process | agent-partly | The September audit's confirmed findings for this area were never applied, and nothing records which of its 2,255 findings landed |
| lean-qft-fields-07 | 3 | doc-drift | agent-partly | LCQFT.lean's NARRATIVE block promises three recovery results that the file itself says are tautologies, while the real result sits unadvertised in a sibling file |
| lean-qft-fields-08 | 3 | feature-gap | agent-partly | Three places where a witness or a negative control would turn a definition into a tested claim |

## lean-qft-constructive

Solid: the ~60 Wilson* modules from October 2026 (constructed Wilson-Gibbs measure, strong-coupling covariance decay, reflection positivity, decimation) have real statements, negative controls and honest "does NOT prove" headers; I read statements and headers, not proof bodies. Weak: the nine older pillar files. Their defects are mostly already conceded in docstrings, but the surrounding records were never updated: six self-described vacuous or placeholder theorems still count as "genuine", two degenerate axioms wait on an expired proposal, the dashboard shows "Axiom 100%" on files that declare axioms, and the charter and README point at missing directories and trivial lemmas. Two probes compile clean.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-qft-constructive-01 | 5 | honesty | single-source | Six theorems the source itself calls vacuous or placeholder are still counted in the public "567 genuine" |
| lean-qft-constructive-03 | 4 | legibility | rechecked-partly | Dashboard shows "Axiom 100%" for Yang-Mills road nodes whose files declare project axioms |
| lean-qft-constructive-08 | 4 | doc-drift | single-source | The Yang-Mills Construction Charter sends contributors to directories that do not exist and still lists the landed lattice roads as future work |
| lean-qft-constructive-02 | 4 | process | single-source | Two axioms labelled DEGENERATE are "kept pending" a proposal that expired on 2026-09-09; a third cited proposal id does not exist |
| lean-qft-constructive-04 | 4 | doc-drift | single-source | README credits the lattice road with x*x^-1=1 lemmas and never names its real finite-volume theorems |
| lean-qft-constructive-05 | 4 | honesty | single-source | viXra "Eriksson" numbers are stated as facts about Yang-Mills in Lean docstrings, one with an identifier already found to resolve to an unrelated paper |
| lean-qft-constructive-06 | 3 | doc-drift | agent-confirmed | kpGeometricParameter: the docstring formula and the definition disagree (κ⁻¹ versus exp(-κ)) |
| lean-qft-constructive-07 | 3 | doc-drift | agent-confirmed | LatticeSites is documented as the finite lattice {0..L-1}^d but is L copies of ℤ^d |

## lean-sorries

Solid: the count is right. A comment-aware scan finds exactly 40 sorry tokens = 8 open + 32 permanent; README, CLAUDE.md, the registry and the live site agree, and all 32 admissions are bound to in-file markers in both directions. Weak: the labels around the count. None of the 8 "attackable" sorries is a proof target today (5 refused trivial closes, 2 jointly unsatisfiable, 1 proved off-tree); the internal classifier knows this, the README, CLAUDE.md and dashboard do not say it. The README's Yang-Mills code block shows a sorry that is not in the source. The riemann "blocker" is an unfiled Mathlib PR, not a sorry, and README's "all pillars SHAPED" fails its own command.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-sorries-01 | 5 | honesty | rechecked | README's flagship code block shows a `sorry` that is not in the source; the same theorem is counted inside the 650 'done' |
| lean-sorries-02 | 4 | honesty | rechecked | '8 attackable / Ready: 8 / Blocked: 0' is published, but none of the 8 open sorries can be closed by proof work today |
| lean-sorries-05 | 4 | doc-drift | single-source | The 'riemann has 1 blocker' is not a sorry: it is an unfiled Mathlib PR series, and README's 'all five pillars SHAPED' fails its own reproduce command |
| lean-sorries-03 | 4 | legibility | single-source | Dashboard 'The Work' panel lists seven do-not-close statements and a dead registry stub under 'Attackable queue', beside a header that says 1 is attackable |
| lean-sorries-04 | 3 | bug | rechecked-partly | Dashboard phase chart says 'Open work concentrates in the late phases (10–11)'; none of the 8 open sorries is there |
| lean-sorries-06 | 3 | honesty | rechecked | `horizontalLift_unique`'s docstring still says it 'has a unique solution by Picard-Lindelöf'; an in-tree theorem shows the statement as typed cannot be proved alongside existence |
| lean-sorries-07 | 3 | process | single-source | The seven held statements are re-derived about once a day: 23 new attempt-log entries in three days, all confirming nothing changed |
| lean-sorries-08 | 3 | honesty | rechecked | Every page's link preview says '650 proofs done, 9 open'; the ninth is a registry stub that logs a success, and 32 admissions are not mentioned |
| lean-sorries-09 | 3 | feature-gap | single-source | Feature gap: the registry has no field for why a sorry is held open, so no public page can say it |

## lean-physics-other

Solid: Bell/CHSH is sorry-free with only the three standard axioms; the Spin(10) anomaly result, the SM-in-SU(5) kernel computations, the electroweak mass-matrix algebra and the October quantum-information files are real mathematics, and many docstrings already disclose their limits. Weak: several headline claims say more than the statements. Classical Yang-Mills "gauge invariance" covers only the trivial adjoint action; "Jacobson derives Einstein's equations" assumes the null Einstein equation; the SSH "band gap" also holds where the gap closes; the electroweak "empirical bridge" cannot fail; two placeholder axioms now have proved counterparts. About half of the 157 files (Maxwell, Noether, Hamiltonian, HilbertSpaceQM, HarmonicOscillator, most Grid/Coulomb files) were not audited.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-physics-other-03 | 5 | honesty | rechecked | Classical Yang-Mills 'gauge invariance' is proved only for the trivial adjoint action (a central shift); the defect was found in s905 but no repair item exists |
| lean-physics-other-01 | 5 | honesty | rechecked | README says Jacobson's file "derives Einstein's equations from thermodynamics"; the Lean assumes the null-null Einstein equation and proves only a linear-algebra lemma |
| lean-physics-other-05 | 4 | honesty | single-source | The electroweak and Yukawa 'empirical bridge' theorems are round trips: couplings are defined from the measured masses, then the mass formula returns the same masses |
| lean-physics-other-04 | 4 | honesty | single-source | `ssh_has_band_gap` also holds at the critical point t1 = t2 where the physical gap closes; its `t1 ≠ t2` hypothesis only rules out the zero matrix |
| lean-physics-other-02 | 4 | honesty | single-source | Two placeholder axioms (Page-Wootters, Pati-Salam Spin isomorphism) still say the machinery is missing, but proved in-house counterparts landed in late October |
| lean-physics-other-06 | 3 | doc-drift | single-source | README's Bell section advertises the arithmetic stub `tsirelson_bound` and never mentions the real operator Tsirelson theorem or the Born-rule derivation that the library now has |
| lean-physics-other-08 | 3 | honesty | single-source | README's 'anomaly cancellation (proved!)' mixes one real theorem with bookkeeping; eight GUT numeral 'theorems' still lack the disclosure their siblings got |
| lean-physics-other-07 | 3 | doc-drift | single-source | Bekenstein file states the Landauer–Bekenstein 'two-sided constraint' with an inequality pointing the wrong way |

## lean-foundations-world

The Lean files here are mostly honest in their own docstrings: the awareness stub is priced as a theorem, placeholders are named, tautologies are disclosed, and every capstone I printed rests only on the three standard axioms. The weak spots are the public claims around them. The pre-registered PDG 2026 test came due with no outcome published. The rich awareness grade admits a two-state echo switch (kernel-checked probe). The overfitting "anchor" theorem is substitution of equals. Two Born-rule theorem names and the README's awareness, pregeometry and source-tree sections say more than the Lean proves, and a phrase the paper retracted in July still opens the README. Not read line by line: most QuantumDarwinism and Poisson/Myrheim-Meyer files.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-foundations-world-01 | 5 | honesty | rechecked | The pre-registered PDG 2026 held-out test came due and nothing was published |
| lean-foundations-world-02 | 5 | honesty | rechecked | A two-state echo switch with a made-up benchmark passes the RICH awareness grade |
| lean-foundations-world-03 | 4 | doc-drift | single-source | README's AWARENESS section describes the rich witnesses but names only the stub theorem, and never says 'stub' |
| lean-foundations-world-04 | 4 | honesty | rechecked | 'Strictly weaker than phenomenal consciousness' was retracted by the paper in July and still stands in the README's first paragraph and five other places |
| lean-foundations-world-05 | 4 | honesty | single-source | The Lean anchor for the overfitting response is 'equal benchmarks give equal answers', which is true of every predicate |
| lean-foundations-world-06 | 4 | honesty | single-source | 'Born rule from envariance' and 'quantum Darwinism implies Born rule' assume the Born rule's shape; names, README and the count still say otherwise |
| lean-foundations-world-07 | 4 | doc-drift | single-source | README's pregeometry bullets state results; the files hold opaque placeholders and a disclosed tautology |
| lean-foundations-world-08 | 3 | doc-drift | single-source | README never mentions four directories in this area (26 files, 9,687 lines) and lists a small, old subset of two more |
| lean-foundations-world-09 | 3 | feature-gap | single-source | Missing capability: nothing tracks dated public promises or notices when a cited data edition is superseded |

## lean-foundations-info

The core is solid: it_from_bit is kernel-pure, the unsound implemented_by swap on the Brainfuck interpreter is gone, P vs NP is only typed (permanent sorry), and a real Cook-Levin NP-hardness reduction is proved. The weakness is the README and a few public surfaces, which lag the Lean's own corrections: "K(hasGap) <= 95" is still published (the theorem counts 29 AST nodes; the program is 102 instructions), and "Turing completeness", "Schnorr", Solomonoff dominance and classical copyability are presented as proved when the sources say bounded, absent, definitional or vacuous. 34 compiler-trusted native_decide sites remain, five unused. Not covered: ComputableAnalysis, InformationTheory, InformationThermodynamics bodies; ProofEconomy only outlined.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-foundations-info-01 | 5 | honesty | rechecked | "K(hasGap) ≤ 95" is still published in the README, the live dashboard and the glossary; the theorem counts 29 AST nodes and the program is 102 instructions |
| lean-foundations-info-05 | 4 | honesty | single-source | README cites `information_medium_classical_copyable` as proof that classical information is copyable; its conclusion holds for every type, including the file's own quantum witness ℂ |
| lean-foundations-info-06 | 4 | honesty | single-source | README lists `solomonoff_dominance` and the Born-rule bound as proved results; the Lean docstring calls the first 'definitional repackaging' because the hypothesis structure contains the conclusion |
| lean-foundations-info-02 | 4 | doc-drift | single-source | README module map still makes five claims the Lean sources have withdrawn (Turing completeness, Schnorr, Bennett, 'not yet formalized' uncomputability) |
| lean-foundations-info-03 | 4 | doc-drift | single-source | The tree proves the NP-hardness half of Cook–Levin, but the README never mentions Complexity/ and four surfaces still say Cook–Levin is 'cited, not formalized' |
| lean-foundations-info-04 | 3 | doc-drift | single-source | Brainfuck native_decide: the unsound implemented_by swap is gone; 34 compiler-trusted sites remain, 5 of them prove theorems nothing uses, and the documents give four different counts |
| lean-foundations-info-09 | 3 | feature-gap | single-source | Missing capability: the BF-to-register-machine theorem proves only that the compiled program halts, not that it computes the same answer |
| lean-foundations-info-07 | 3 | honesty | rechecked | `typeCheck_sound` is declared as an axiom, but its statement is provable in one line today, and will silently become a real assumption when the stub checker is replaced |
| lean-foundations-info-08 | 3 | honesty | single-source | `spectral_gap_is_compressible` was repaired for being true of any Bool-valued function; the repaired statement is still true of any Bool-valued function |

## lean-analysis

The mathematical backbone is solid. Unbounded operators, adjoint, self-adjointness, spectrum, C0-semigroups and Borel spectral measures are defined the standard way, and the spectral theorem, Stone's bijection, Hille-Yosida and Lumer-Phillips are stated for genuinely unbounded operators and probe as pure kernel. The area has one documented marker axiom and no sorry. The weakness is everything around the proofs: the registry calls Hille-Yosida "vanished", README names a deleted theorem and points at legacy files, a wrong DOI is live, headers still describe deleted axioms, the gap predicate accepts the identity operator, and several confirmed findings of the 2026-09-03 audit are still open. Finding 02's final step is argued, not kernel-checked.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-analysis-01 | 4 | honesty | rechecked-partly | The registry calls the proved Hille-Yosida and Lumer-Phillips theorems "vanished", so the public done count leaves them out |
| lean-analysis-02 | 4 | honesty | single-source | The converse clustering theorem has contradictory hypotheses, yet is counted "genuine" and README advertises "gap <-> decay" |
| lean-analysis-03 | 4 | doc-drift | rechecked | README lists a theorem as proven that was deleted in session 194, and names none of the real headline theorems |
| lean-analysis-04 | 4 | bug | single-source | A live citation for Reed and Simon links to a 1984 report on fusion-reactor materials |
| lean-analysis-05 | 3 | doc-drift | single-source | README and ARCHITECTURE send readers to the legacy spectral files and omit the files where the theorems now live |
| lean-analysis-06 | 3 | honesty | single-source | The mass gap predicate is satisfied by the identity operator: it has no vacuum and no positivity clause, and its docstring calls it the Clay-target form |
| lean-analysis-07 | 3 | feature-gap | single-source | Hille-Yosida is proved and never used: there is no heat semigroup exp(-tH) to connect the spectral theorem to Euclidean time |
| lean-analysis-08 | 3 | doc-drift | single-source | Source text still describes deleted axioms and open sorries as present, and the Mathlib-debt list still counts a deleted axiom |
| lean-analysis-09 | 3 | legibility | single-source | Names that mislead: `stones_theorem` proves nothing, and three proved theorems are still called `_axiom` |
| lean-analysis-10 | 3 | honesty | single-source | `CameronMartinSpace` is the range of C, not of C^(1/2), and `courant_fischer_min_max` proves only "is an eigenvalue" |
| lean-analysis-11 | 2 | legibility | single-source | ModularTheory is 26 files and 8,251 lines that nothing outside Analysis imports, with 6 docstrings for 665 declarations |
| lean-analysis-12 | 2 | feature-gap | single-source | No single place states the backbone's headline theorems with their axiom footprint |

## lean-geometry-algebra

Solid: SU(n), SO(n), G₂ and a constructed E₈ are proved compact simple on Lean's three standard axioms (probed); the class is not trivially inhabited; new topology and plane-colouring modules are tidy; the hydrogen and Explore evals run. Weak: the generic connection, curvature and Yang-Mills-action layer is a disclosed placeholder, and the only two open sorries are jointly unprovable as typed (known, awaiting a restatement decision). The main problems are around the mathematics: 591 of 1,215 files have no dashboard node, the README's REPL file contradicts its own output, the September audit's confirmed fixes here were mostly never applied, and docs still call E₈ an axiom.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-geometry-algebra-06 | 4 | legibility | rechecked | Half the library is missing from the public module graph: 591 of 1,215 Lean files have no dashboard header, and almost all of them were added since October |
| lean-geometry-algebra-01 | 4 | doc-drift | single-source | The 'Guided physics REPL' prints 29 and 'some 4' where its own comments promise 95 and 'some 6', and its open-problems section is three months stale |
| lean-geometry-algebra-02 | 4 | process | rechecked-partly | The September audit's confirmed findings for this area were approved for integration and mostly never applied; nothing tracks which are done |
| lean-geometry-algebra-04 | 3 | doc-drift | single-source | G₂ and E₈ are now built and proved compact simple with no extra axioms, but the public node, seven module docstrings and the README still describe them as opaque, axiomatic or absent |
| lean-geometry-algebra-03 | 3 | bug | single-source | Module descriptions on the public site are cut off mid-sentence: the header parser keeps only the first line of a multi-line field |
| lean-geometry-algebra-05 | 3 | doc-drift | single-source | The 'outstanding' build-queue registry lists 43 axioms; only 17 of them still exist |
| lean-geometry-algebra-07 | 3 | honesty | rechecked | The two open horizontal-lift statements are published as 'ready' and 'attackable' although the source says they cannot both be proved as typed |
| lean-geometry-algebra-08 | 3 | feature-gap | single-source | The Yang-Mills target counts gauge fields with a number that is the same for SU(2) and E₈, while the true dimensions (248 for E₈, n²−1 for SU(n)) are now proved elsewhere and not connected |

## lean-axioms

The count is solid: a comment-stripped scan finds exactly 96 axiom declarations in 43 files, matching README and the stratification store name for name. No axiom was refuted; the 60 placeholder predicates are all opaque, and the free-field locality axiom matches the classical theorem. The weak part is what surrounds the count. README's "average trust 1.64" is not the axioms' average and its target is stated backwards elsewhere; README still says 15 free-field axioms where one remains; the OS-reconstruction axiom already follows from the free field at the scalar index; twelve axioms have no consumer; the frontier bucket holds proved theorems; the ledger and registries lag the tree.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-axioms-02 | 4 | doc-drift | single-source | 'Average trust 1.64' is printed as if it summarised the axiom levels, and ROADMAP/OPERATIONS state its target backwards |
| lean-axioms-03 | 4 | doc-drift | rechecked | README says the free scalar field rests on 15 private axioms; it now rests on one |
| lean-axioms-01 | 4 | honesty | single-source | The OS-reconstruction axiom already follows from the free scalar field at the scalar index (one axiom, locality, left), and four docstrings on it still claim a tie to its Euclidean input that the project has itself vacated |
| lean-axioms-04 | 3 | hygiene | single-source | Twelve of the 96 axioms have no consumer at all; nine are the same four Lean4Lean lemmas stated twice plus a vacuous checker axiom |
| lean-axioms-05 | 3 | honesty | single-source | The L4 'research-frontier physics' bucket (65) holds proved theorems, textbook definitions, Lean metatheory and the Riemann Hypothesis |
| lean-axioms-06 | 3 | honesty | single-source | Eight axioms assert an opaque property of every possible input; the written retirement plan ('replace the axiom with a proof') cannot work for them |
| lean-axioms-07 | 3 | doc-drift | single-source | The axiom ledger's 'highest leverage first' table still leads with an axiom that is now a theorem, and its closing arithmetic is three months old |
| lean-axioms-08 | 3 | legibility | single-source | '0.0% coverage' is a zero by construction; the plain facts behind it are more useful and currently hidden |
| lean-axioms-09 | 2 | hygiene | single-source | The debt registries are mostly history now: 26 of 43 'outstanding Mathlib debt' entries and 2 of 59 frontier entries name no live axiom |
| lean-axioms-10 | 2 | feature-gap | single-source | No tool reports axioms without consumers or registry names without axioms, though the data to do it is already generated |

## lean-hygiene

The Lean tree is mechanically clean where it matters: no orphan modules (all 1,216 reach the root file), no unsafe or implemented_by, no True placeholders in code, 96 axiom declarations matching the README, and dependencies pinned by SHA. The weak spots are around the source, not in it: 431 file headers carry hand-typed audit verdicts nobody checks; META/ tracks 2.3 GB of logs and 2,620 uncompiled Lean files; one file has grown to 22,798 lines; hosted CI has never run; README counts lag integrator merges; the toolchain is a release candidate with no tracked move to stable (4.36.0 is not out yet). Smaller items: global-namespace Bell theorem, 800M heartbeat limits, 12,600 info lines per build.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-hygiene-04 | 3 | honesty | single-source | 431 Lean files carry hand-typed audit verdicts in their header (integrity: 100, findings: 0, auditDate) that nothing checks and that override the computed values |
| lean-hygiene-02 | 3 | hygiene | rechecked | The repository tracks 2.3 GB of evidence under META/ (71% of all files), including 2,620 Lean files that the build never compiles |
| lean-hygiene-03 | 3 | performance | rechecked | One file holds 22,798 lines and 778 theorems: Targets/GridIsoperimetry.lean grew about 540 lines per commit for four weeks |
| lean-hygiene-05 | 3 | feature-gap | rechecked | Hosted CI has never run: .build.yml is installed but SourceHut rejected the job submission, so every build has been on the owner's machine |
| lean-hygiene-01 | 3 | doc-drift | rechecked | README and ROADMAP file and line counts are two days behind: 1212 files / 686,913 lines published, 1215 / 688,795 in the tree |
| lean-hygiene-06 | 2 | process | single-source | The toolchain is a release candidate (v4.36.0-rc2) with known kernel-tool bugs, and no tracked item says to move to 4.36.0 stable when it ships |
| lean-hygiene-07 | 2 | hygiene | single-source | Bell's theorem and 41 other declarations live in the global namespace, not under PhysProof |
| lean-hygiene-09 | 2 | performance | single-source | Nine proofs run with an 800,000,000 heartbeat limit (4,000 times Lean's default); 81 overrides in 22 files sit on top of a project default already raised to 500,000 |
| lean-hygiene-08 | 2 | hygiene | single-source | A clean build prints about 12,600 informational messages from #check and #print axioms lines, and the #print axioms lines assert nothing |

## lean-validation

Solid: the scaffold is honest about what a pass is (interval inside a band), the row values in the comment blocks match the Lean definitions (354 of 365 exactly, 5 rounded), registered bands match Lean, and all 604 review hashes still hold. Weak: what the public numbers suggest. "358 pass" counts hand-written flags; 141 of 365 rows are theory values, self-measurements or non-physics counts; over half the bands with a stated uncertainty are at least 10 times wider than the measurement; "365 reviewed" includes 26 template reviews, some false; rows the September audit found mis-sourced are still shown as passes; the PDG 2026 held-out test could not have failed. The 365th row is an unscored datum.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| lean-validation-01 | 5 | honesty | rechecked-partly | The validation page says all 365 rows have a reviewed bound; 26 of the 91 reviews are template text, some of it false |
| lean-validation-02 | 5 | honesty | rechecked-partly | '358 pass' counts 141 rows that are not outside physical measurements, and the README says the rows ground the work against PDG, CODATA and experiments |
| lean-validation-03 | 4 | honesty | single-source | Most passing bands could hardly fail: 131 of the 241 rows with a stated uncertainty have a band at least 10 times wider than the measurement, and one measurement gets different 'theory' bands in different files |
| lean-validation-04 | 4 | honesty | single-source | Rows the September source audit found wrong are still published as passes, and the October reviews marked them 'Bound reviewed' |
| lean-validation-05 | 4 | honesty | rechecked | The pre-registered PDG 2026 test cannot fail: the nearest window edge is 217 standard deviations away |
| lean-validation-06 | 3 | doc-drift | rechecked | 358 + 6 = 364: the 365th row has no verdict, and no public line says so |
| lean-validation-07 | 3 | legibility | single-source | About three quarters of the 2,389 'matches_derived' theorems are numbered sweeps, and many 'derived' theorems do not derive the row's band |
| lean-validation-08 | 3 | doc-drift | single-source | The public validation report names a guard script that does not exist and overstates two things the tooling does |
| lean-validation-09 | 3 | feature-gap | single-source | Missing: a per-row measure of how much a pass could have failed |

## dash-legibility-home

Solid: every one of the 19 header numbers has a careful hover text and a click-through report, the Explore menu has plain descriptions, and the phone list view is clean. Weak: the first screen never says in plain words what PhysProof is or what is proved, open and assumed. The one explanation is a welcome card that disappears for good. The graph shows a green tick and "100%" beside "THE PRIZE: Yang-Mills ... the €1M theorem" although the site's own data marks that pillar BLOCKED. Link previews say "9 open" while the page says 8. "1/8 the work" reads as one eighth done. Band headers overprint their counts, node cards use 5.5 to 8.5 px type, and "Start here" is second from the bottom of Explore.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| dash-legibility-home-01 | 5 | honesty | rechecked | The graph shows a green tick and "10/10 · 100%" beside "PHASE 5: THE PRIZE — Yang-Mills existence and mass gap — the €1M theorem" |
| dash-legibility-home-02 | 4 | bug | rechecked | Link previews say "650 proofs done, 9 open"; the page header says 8 open, and the page has no description tag and a title of "Dependency Graph" |
| dash-legibility-home-03 | 4 | legibility | single-source | The header cannot be read as proved / open / assumed: "1/8 the work" looks like "one eighth done", "159/9 rigor" looks like a fraction, and the 32 permanent admissions are not on the first screen |
| dash-legibility-home-04 | 3 | feature-gap | single-source | Nothing on the home page says what PhysProof is once the one-time welcome card is closed; proposal: a permanent plain-language summary band above the graph |
| dash-legibility-home-05 | 3 | legibility | single-source | Header inventory: 19 numbers always visible on desktop, every one explained on hover and click, about 7 matter to a newcomer and 2 or 3 are readable without hovering; "All stats" reveals nothing new |
| dash-legibility-home-06 | 3 | bug | single-source | Phase header text overlaps: the subtitle runs under the "58/58 · 100%" count on at least 3 of 12 bands at 1440 px |
| dash-legibility-home-07 | 3 | legibility | single-source | Node cards: 5.5 to 8.5 px type, a 2.5:1 contrast status label, 964 truncated strings and footer codes with no legend |
| dash-legibility-home-08 | 3 | legibility | single-source | "README — Start here" is the 17th of 18 entries in the Explore menu, and the page that lists statements, assumptions and evidence is filed under "Interactive Physics" |
| dash-legibility-home-09 | 2 | legibility | single-source | The most prominent sentence on the home page is a hedged record from session 919 (the site is at session 1060), written in internal vocabulary |
| dash-legibility-home-10 | 2 | bug | single-source | An empty rounded bar is drawn between the banner and the graph on every load |
| dash-legibility-home-11 | 2 | legibility | single-source | Masthead status strip reads "Progress latest · Recorded · Build record · s1060 · clean · Review pending"; the warning's tooltip only repeats "Review pending" |

## dash-client-code

The client code is in good mechanical shape. Every inline handler resolves to a real function, all 71 internal links return 200, fetched data is escaped or sanitised on the four flows traced, and the template-literal traps in DIRECTIVES are clean. The weak spots are reading quality and weight. Journals show raw LaTeX, and the Markdown renderer strips multiplication stars from inline Lean code. A first visit pulls 8.6 MB (shell plus boot JSON), much of it for other views. The "It from Bit" dialog has said "Verification unavailable" since 2026-10-23. Not covered: a linear read of the report views, and no browser session was run (curl, static analysis and node on the live bundle only).

| id | sev | kind | status | finding |
|---|---|---|---|---|
| dash-client-code-01 | 4 | legibility | single-source | Session journals show raw LaTeX: the journal reader never runs KaTeX |
| dash-client-code-02 | 4 | bug | single-source | The Markdown renderer eats `*` inside inline code, so Lean products in journals lose their multiplication signs |
| dash-client-code-03 | 3 | performance | single-source | Every first visit downloads 6.2 MB of JSON before the graph draws, and over half of it is for other views or for after a click |
| dash-client-code-04 | 3 | performance | single-source | Shell is 2,368,044 B: 283 KB of it is a glossary copy only Ctrl-K reads, shipped next to a second 477 KB glossary script |
| dash-client-code-05 | 3 | legibility | single-source | The header's 'It from Bit: the checked result' dialog has said 'Verification unavailable' since 2026-10-23 |

## dash-data-pipeline

The header pipeline is solid: every publish path that matters regenerates its stores and runs the s920 freshness check, whose last run was 28 rows OK. Live Lean text matched HEAD on 7 sampled files. The weak part is everything outside the header. The live README shows stale counts beside a correct roadmap. One chart labels the 32 permanent admissions as open work. Each publish rewrites about 40 tracked files and commits none, so HEAD's own stores lag the tree. The Worker carries no code revision. More than half the glossary says its review has lapsed. One script still publishes outside the funnel. No quick, any-checkout command answers "is the live site true".

| id | sev | kind | status | finding |
|---|---|---|---|---|
| dash-data-pipeline-08 | 4 | honesty | rechecked-partly | The 'Open vs done by phase' chart counts the 32 permanent admissions as open work, and its caption says open work sits in phases 10-11, where there is none |
| dash-data-pipeline-01 | 4 | honesty | single-source | The live site serves the README with three stale counts while the roadmap page, synced in the same push, shows the right ones |
| dash-data-pipeline-02 | 4 | process | single-source | Every publish rewrites about 40 tracked files and commits none of them, so HEAD's own stores describe a tree two days and 36 commits old |
| dash-data-pipeline-03 | 4 | feature-gap | single-source | Nothing records which commit's dashboard code is live, and a deploy from uncommitted source is accepted |
| dash-data-pipeline-04 | 3 | legibility | single-source | More than half of the live glossary (350 of 631 entries) is labelled 'Source review needs renewal', and nothing queues the renewals |
| dash-data-pipeline-06 | 3 | bug | single-source | Running compute-universe-metrics.py with no flag publishes to the live header, outside the one funnel the s920 rule relies on |
| dash-data-pipeline-07 | 3 | feature-gap | single-source | 'Is the live site showing the truth right now?' has a good answer for the header only, and only from the checkout that last published |
| dash-data-pipeline-05 | 3 | hygiene | single-source | The 28 paper bundlers stamp a filesystem mtime into tracked files, so a deploy from any fresh checkout rewrites all 28 with no content change |

## dash-atlas-argon

The Atlas is solid: the binary writer and reader agree, the live bin parses cleanly, the no-WebGL outline is honest and useful, and one click on a node gives its statement and axiom list. Its weak spots are small but public: four regions round up to "100% kernel-pure", the Frontier menu label says "ready to be closed today", stale deep links fail silently, and file birth sessions collapse onto 920 and 975, so the time-lapse is wrong. Argon is the weak app: growth past its 32,768-body cap now hides three continents and all 32 permanent sorries, it hangs on a spinner without WebGL2, prints raw SVG text, and never explains itself.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| dash-atlas-argon-03 | 5 | bug | rechecked | Argon no longer draws three continents: the 32,768-body cap cuts the last 3,734 declarations, including all 32 permanent sorries and the whole Awareness region |
| dash-atlas-argon-01 | 4 | honesty | rechecked | Atlas prints "100% of theorems kernel-pure" for four regions that each hold theorems which are not |
| dash-atlas-argon-08 | 4 | bug | single-source | Time-lapse and Age lens are wrong for most of the library: 756 of 1,215 files carry birth session 920 or 975, and nothing is born in the last 85 sessions |
| dash-atlas-argon-06 | 4 | honesty | rechecked | The Atlas lens menu calls the Frontier lens "ready to be closed today"; it lights the Yang-Mills continuum-limit sorry |
| dash-atlas-argon-02 | 4 | bug | single-source | A stale Atlas deep link fails silently: the 'No declaration named X' message is erased four lines after it is set |
| dash-atlas-argon-04 | 4 | bug | rechecked | Argon has no fallback: without WebGL2 the page shows a spinner and 'Initializing WebGL2 instanced multi-pass renderer…' forever |
| dash-atlas-argon-05 | 3 | bug | single-source | Argon's live feed prints raw SVG source text for every figure event |
| dash-atlas-argon-07 | 3 | bug | single-source | Atlas outline view (no WebGL2) leaves the search box, Tours and Time-lapse looking live but wired to nothing, and ignores ?focus links |
| dash-atlas-argon-09 | 3 | legibility | single-source | Argon never says what it is or how to read it: no explanation of the name, no legend on the 3D view, header pills in instrument jargon |
| dash-atlas-argon-11 | 3 | legibility | single-source | Home graph: the sentence that says half the library is not on this map is 10 px grey text and uses 'omitted' and 'eligible' without saying what they mean |
| dash-atlas-argon-14 | 3 | process | single-source | The Atlas format stops at 65,535 nodes and the only signal is a hard build failure; the atlas is at 35,893 and grew by 4,424 declarations in nine days |
| dash-atlas-argon-12 | 3 | feature-gap | single-source | Feature (Atlas): list the declarations behind a legend row, so the 8 open gaps, 32 permanent admissions and 96 axioms can be read as a list |
| dash-atlas-argon-13 | 3 | feature-gap | single-source | Feature (Argon): show a declaration's axioms by name and link it to the same declaration in the Atlas |
| dash-atlas-argon-10 | 2 | doc-drift | single-source | Argon says 'Papers (28)' and 'Search 28 papers' above a list of 29 |

## dash-worker-api

Write protection is solid: all 12 POST/DELETE routes sit behind one constant-time X-Sync-Key header check with size caps, request input is escaped in HTML, and no open redirect exists. Weak spots are error handling and payload weight. A missing 'await' means API exceptions bypass the Worker's error handler (live: Cloudflare 'error code: 1101'). Two write routes store unvalidated bodies that the SPA's critical read later parses. First load pulls a 6.2 MB state body, and every poll reads the whole event ring. A published paper links to a 404 route, link previews show '9 open' against 8, server search has no caller, and /api/analytics is the one anonymous path that writes KV.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| dash-worker-api-01 | 4 | bug | rechecked | A published paper and three Lean files link to /in-verse-elephant, which returns 404 (the live route is /in-verse) |
| dash-worker-api-02 | 4 | honesty | rechecked | Every link preview says '650 proofs done, 9 open': the Worker prints stats.total as 'open' while the project counts 8 open |
| dash-worker-api-09 | 4 | bug | rechecked-partly | The Worker's error handler never runs for /api routes: a missing 'await' turns every API exception into Cloudflare's 'error code: 1101' page |
| dash-worker-api-06 | 3 | bug | single-source | One malformed authenticated POST can take the whole dashboard down: two write routes store bodies without checking they are JSON |
| dash-worker-api-03 | 3 | feature-gap | single-source | Full-text search works on the server but no page can reach it; every deploy still rebuilds a 24+ MiB index for it |
| dash-worker-api-04 | 3 | performance | single-source | First visit downloads a 6.2 MB state body; about half of it is text a visitor only needs after a click |
| dash-worker-api-05 | 3 | performance | single-source | Every live-feed poll, even one answered 304, pulls and parses the whole 1,000-event ring; a changed poll re-sends 400 events to add one CPU sample |
| dash-worker-api-07 | 3 | security | single-source | /api/analytics lets an anonymous visitor make the Worker write to KV and call Cloudflare's API with the private token, in 540 variants |
| dash-worker-api-08 | 2 | legibility | single-source | Feed items all link to the same page, and the 'Proved Theorems' Atom feed has invalid dates and nothing newer than 2026-10-09 |

## dash-legibility-pages

Solid: /explain/spectral-gap, /results (all links resolve, source anchors match HEAD), /chsh, /darwinism, /falsifiers and /glossary say what they answer in plain words. Weak: /paper-manifests and /growth are unreadable in light theme, and /growth's data stops in August. /honest-history counts 10 decreases where the main line has 8. /validation opens on a row showing both 0 and 38 for one quantity. Four pillar papers misnumber their sections. /progress leads with 1,000 words of operator log. A 404 is bare text; trailing slashes 404. Legibility ranking, best to worst: spectral-gap, results, chsh, darwinism, falsifiers, glossary, awareness, yang-mills, honest-history, axiom-simulator, validation, sorrys, live, openai-math, progress, growth, paper-manifests.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| dash-legibility-pages-02 | 5 | bug | rechecked-partly | /paper-manifests and /growth are unreadable in light theme: white title, and on /paper-manifests every number in the table is near-invisible |
| dash-legibility-pages-01 | 5 | honesty | rechecked-partly | /honest-history reports 10 'moments of epistemic correction'; 4 are artifacts of a second seat's interleaved records, and their sizes are wrong |
| dash-legibility-pages-06 | 5 | honesty | rechecked-partly | /validation opens on a row that states two different numbers for the same quantity (0 characters and 'witness length 38'), and its footer says there is no matching build receipt while linking to one |
| dash-legibility-pages-04 | 4 | bug | rechecked | The four pillar papers (/yang-mills, /bootstrap, /gup, /riemann) number their sections wrongly: 'Part' headings silently consume numbers, so the body disagrees with the contents list and with the paper's own cross-references |
| dash-legibility-pages-05 | 4 | bug | rechecked | Dead ends: a 404 is nine bytes of plain text with no way back, every non-paper page 404s with a trailing slash, and one dead paper URL (/in-verse-elephant) is still published in four Lean reference blocks, a live paper and /api/references |
| dash-legibility-pages-03 | 4 | doc-drift | rechecked-partly | /growth says the chart runs 'from zero to today' but its data stops on 2026-08-22 and ends at 'done 677'; the header on every other page says 650 |
| dash-legibility-pages-07 | 4 | legibility | single-source | /progress answers 'What changed in the proof?' with about 1,000 words of integrator log (hashes, job counts, file sizes) before the first summary, and then labels five of its six headline tiles 'Stale evidence' without saying how old or why |
| dash-legibility-pages-09 | 3 | legibility | single-source | A visitor meets four different page frames and up to three names for the same page; from a standalone explorer there is no menu, search or list of sibling pages, only 'previous / next' in an arbitrary order |
| dash-legibility-pages-08 | 3 | bug | single-source | /sorrys: five of the seven difficulty chips can never show anything, and the lede sends readers to a 'Good-First lane' with 0 candidates |
| dash-legibility-pages-10 | 3 | legibility | single-source | /openai-math leads with an animated 'proof workshop' whose live status has read 'No sidequest checkpoint is available; worker status unknown' since the work stopped on 2026-10-08 |
| dash-legibility-pages-11 | 3 | feature-gap | single-source | Feature gap: nothing checks the links inside served pages or the reference URLs, and no test looks at the standalone explorer pages in both colour schemes |

## docs-reference-a

Twenty reference docs checked. Solid: DASHBOARD-GUIDE matches the router and the live site; every make target and almost every script the docs name exists; the disaster-recovery steps would work and SourceHut is current. Weak: ARCHITECTURE.md never states the import-layer rule the red gate enforces, hides five of 17 source directories, and publicly lists seven dead routes. LAND-CRITERIA still carries the banned wait-on-Mathlib instruction. DISASTER-RECOVERY describes a Mac seat, not the Linux machine in use. Five integrity gates are documented nowhere. Historical snapshots sit unlabelled by filename among live rules, and ROADMAP cites one as current. Seven docs were only skimmed (listed in the progress file). Verdict table: scratchpad/audit/findings/docs-reference-a.table.md.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| docs-reference-a-01 | 4 | doc-drift | single-source | The import-layer rule the integrity gate enforces is written in no document; ARCHITECTURE.md describes a different 'three layers' and omits 5 of 17 source directories |
| docs-reference-a-02 | 4 | doc-drift | single-source | ARCHITECTURE.md, served publicly at /api/doc, lists seven dashboard routes that return 404 and says there are two primary nav views (there are four) |
| docs-reference-a-03 | 3 | doc-drift | single-source | LAND-CRITERIA.md still tells agents that a 'fatigued Mathlib blocker' resolves through upstream Mathlib; EFFORT-PROTOCOL.md and DIRECTIVES say the opposite |
| docs-reference-a-04 | 3 | doc-drift | single-source | DISASTER-RECOVERY.md is written for a Mac seat; on the Linux machine that holds the main checkout its remote table and restore command do not match |
| docs-reference-a-05 | 3 | doc-drift | single-source | Five of the 49 integrity gates are named in no document (two more only in passing), and AUDIT-PROTOCOL.md's headline still says '22 dimensions' |
| docs-reference-a-06 | 3 | legibility | single-source | Five of these 20 docs are dated snapshots sitting among live protocols; ROADMAP.md points to the April one as the current axiom inventory |
| docs-reference-a-08 | 3 | feature-gap | single-source | Machine and tooling traps live in one seat's private memory (112 notes); the shared GOTCHAS.md has 25 items and none of the sampled ones |
| docs-reference-a-07 | 2 | legibility | single-source | DASHBOARD-GUIDE.md is accurate but has no entry for /results, no table of contents, and 226 lines of sections after its 'Related Documentation' footer |

## docs-contract

Solid: AGENTS.md, GEMINI.md, COORDINATION.md, SESSION-CONTINUITY.md and the mailbox guide agree with each other and are current; of about 270 referenced make targets, scripts and links only two are missing. Weak: the surfaces a newcomer meets first. The claude.ai Project instructions, CONTRIBUTING.md and QUICKSTART still teach the single-seat workflow (read everything, run make session). The Drive mirror omits AGENTS.md. DIRECTIVES.md shows finished and superseded orders as active. CLAUDE.md's snapshot is frozen or clipped. There is no one-page start card. Disclosure: one of my Bash commands broke rule 4 (the phrase inside a grep pattern); I checked the hook logic and both activity logs afterwards and no build event was emitted.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| docs-contract-01 | 4 | doc-drift | rechecked-partly | The claude.ai Project instructions still carry the pre-s920, pre-coordination contract, and a second file claims to be the canonical text for the same field |
| docs-contract-02 | 4 | doc-drift | rechecked | Both newcomer pages send a new contributor straight into the integrator-only lifecycle (make session / make end), and the guard lets it run on a fresh clone |
| docs-contract-03 | 4 | bug | rechecked | The Drive mirror that feeds the claude.ai Project omits AGENTS.md, the file CLAUDE.md calls the authoritative entry point |
| docs-contract-05 | 3 | doc-drift | single-source | DIRECTIVES.md, read in full at every session start, presents executed, superseded and 350-session-stale instructions as Active |
| docs-contract-04 | 3 | legibility | single-source | CLAUDE.md's generated snapshot: the closures list has been frozen since session 905, and Next Priority is cut to 2 of 6 items that point at labels the reader cannot see |
| docs-contract-08 | 3 | feature-gap | single-source | There is no one-page start card: a seat reads about 15,000 words before its first write and 42,000 before its first Lean edit, and a worker gets no briefing |
| docs-contract-06 | 3 | doc-drift | single-source | Core rules written for one Claude seat are still unscoped: they tell every seat to use Claude-only tools and every worker to do integrator-only things |
| docs-contract-09 | 3 | feature-gap | rechecked | The proposal queue has no 'executed' state: 83 proposals sit at 'approved' and nothing says which are done |
| docs-contract-07 | 3 | doc-drift | single-source | AUTONOMY.md's first invariant cites 'CLAUDE.md § Core Principles #5', which moved to AGENTS.md; more pointers describe a CLAUDE.md that no longer exists |
| docs-contract-12 | 3 | doc-drift | single-source | Instructions say 'take current state from the live files', but three of the seven named files are gitignored and no contract doc tells a worker where to read them |
| docs-contract-11 | 3 | doc-drift | single-source | PROTOCOLS.md says 'Currently ... 3 kernel-level dependencies on sorryAx'; the tracked store lists 50 |
| docs-contract-10 | 3 | doc-drift | rechecked | CONTRIBUTING.md's 'If you get stuck' list names two make targets that do not exist, one for a Discord the repo never mentions |

## docs-readme

Solid: all 77 repository links and all 15 dashboard links in the README work; the 'Start with a question' and 'Follow the evidence' tables and the Pillar III bullets are careful; the central It-from-Bit equivalence is stated exactly and is pure-kernel. Weak: the Yang-Mills code block is not the real theorem; 'K ≤ 95', 'all five pillars SHAPED', a theorem deleted in session 194 and a 'now verified via Lean4Lean' box are false at HEAD; the diagram, source tree and results list repeat claims the body withdrew; the workflow section names a missing make target. The page is 7,301 words, with status at word 2,875 and build steps at word 6,227. A 39-line replacement outline is supplied.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| docs-readme-01 | 5 | honesty | rechecked | README shows a Yang-Mills theorem that is not in the source: it ends in 'sorry', the real one has no sorry and returns its own hypotheses |
| docs-readme-04 | 5 | honesty | rechecked | README says 'All five pillars + L5 audit SHAPED' and quotes 'Yang-Mills · SHAPED · 0 blockers'; the command the README gives prints BLOCKED for three pillars, for L5 and for the release |
| docs-readme-02 | 5 | honesty | rechecked | README says Kolmogorov complexity of gap detection is at most 95 and cites `K_hasGap_bounded`; the source's own docstring says that reading is false (the program is 102 long, the theorem counts 29 top-level nodes) |
| docs-readme-03 | 5 | honesty | rechecked | 'Selected proven results' lists `functionalCalculus_comp`, a declaration deleted in session 194 because it was a sorry placeholder |
| docs-readme-07 | 4 | honesty | single-source | The README corrects itself in the body and then repeats the withdrawn claims in its three summary blocks (diagram, source tree, results list) |
| docs-readme-05 | 4 | honesty | rechecked | Architecture diagram says the Bootstrap is 'now verified via Lean4Lean'; the paragraph 87 lines above and the source say it is not |
| docs-readme-06 | 4 | honesty | single-source | 'PhysProof formalizes both the distinction and the proof' cites three theorem names that are one theorem: Bell/CHSH, an alias of it, and a statement that returns its own hypothesis |
| docs-readme-09 | 4 | legibility | rechecked | The front page takes 2,875 words to reach the status table and 6,227 words to reach 'git clone'; proposed outline puts 'what is true today' and 'how do I check it' on the first screen |
| docs-readme-08 | 4 | doc-drift | rechecked-partly | 'Development workflow' sends contributors to a make target and CLAUDE.md sections that do not exist, and describes a one-seat project |
| docs-readme-10 | 3 | doc-drift | single-source | 'Source tree' names 98 of 1,215 Lean files, 6 at paths that no longer exist, lists Validation twice, says '14 test files' where there are 142, and omits the AWARENESS directory |
| docs-readme-12 | 3 | doc-drift | single-source | Two 250-word paragraphs open with 'As of session 1060' and then report sessions 392-450 as the news; several of their statements are no longer true |
| docs-readme-11 | 3 | legibility | single-source | Six competing taxonomies: 'three anchors', a different 'Three Pillars', 'five pillars' (two never introduced), eight tracks, phases 0-11 and tiers 1-11 |
| docs-readme-14 | 3 | feature-gap | single-source | Feature gap: the README publishes the count '8 open' in three places and never names the eight; no AUTO-STATE marker renders the open list or the pillar verdicts |
| docs-readme-13 | 3 | feature-gap | single-source | Feature gap: nothing checks the README's theorem names and code blocks against Lean; a small tracked manifest would have caught findings 01, 03 and 06 |

## dash-numbers-truth

The generated counts are solid: the headline 650 = 567 + 21 + 62, 96 axioms by level, 40 sorry tokens (8 open + 32 permanent), 871 heartbeats and 365 benchmark rows agree across README, CLAUDE.md, the tracked stores and the live API. The weak part is hand-written text beside the markers. README still says all five pillars are SHAPED and that K(hasGap) ≤ 95 is proved; the live site and the Lean source say otherwise. "8 attackable" is really 1 of 8. Paper counts, versions and deploy status disagree. One Yang-Mills blocker is a closed ledger entry misreported as drafted. Size markers lag the tree and the project's own marker check fails at HEAD.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| dash-numbers-truth-01 | 5 | honesty | rechecked | Pillar verdicts disagree on five public surfaces; README still says all five are SHAPED and the live Yang-Mills paper prints SHAPED (0 blockers), while the header says 2/6 and the cited command returns BLOCKED |
| dash-numbers-truth-03 | 5 | honesty | rechecked | README and the live bundled dataset still say 'K(hasGap) ≤ 95, proved'; the Lean source and the dashboard's own cards say that claim is false (the program is 102 instructions; the theorem counts 29 top-level AST nodes) |
| dash-numbers-truth-02 | 4 | bug | rechecked | The one blocker that keeps the Yang-Mills pillar BLOCKED is a ledger entry marked 'closed' (proved in-house); the audit script reports it as 'drafted ... not yet filed' |
| dash-numbers-truth-04 | 4 | doc-drift | rechecked | README, ROADMAP and CLAUDE.md say '8 attackable' open sorrys; the live header says 1 of 8, because 7 of the 8 are classed as statement findings (suspected statement defects) |
| dash-numbers-truth-06 | 4 | doc-drift | single-source | Paper counts and versions disagree: README says 24 papers and a '23-paper ledger' in one sentence; the ledger has 29 rows, calls three live papers 'predraft / not yet', and the site's paper menu shows older version numbers than the papers themselves |
| dash-numbers-truth-07 | 3 | legibility | single-source | The live explanation of 'why the headline is 650 and not 822' contradicts itself (158 stale entries, then 'cutting our own headline by 172'); no public surface shows the full chain 822 → 664 → 650 |
| dash-numbers-truth-09 | 3 | doc-drift | single-source | 'Average trust 1.64' is printed with the wrong meaning and the wrong target direction: ROADMAP calls it 'below target (≥ 2.20 goal)' while the gate passes when the average is ≤ 2.20, and README sets it beside axiom levels whose own mean is 3.46 |
| dash-numbers-truth-05 | 3 | doc-drift | rechecked | README and ROADMAP size counts lag the tree (1212 files / 686,913 lines / 631 nodes versus 1215 / 688,795 / 634 live); the project's own marker check fails at HEAD with 8 stale markers |
| dash-numbers-truth-08 | 3 | doc-drift | rechecked | '365 benchmark rows (358 pass / 6 fail)' leaves one row unaccounted for: one record is unscored (pass = null), and the README never says so |
| dash-numbers-truth-10 | 3 | legibility | single-source | 'Pillar' means three, four, five or six things depending on the surface, and the README's 'Three Pillars' are not the 'three anchors' named four paragraphs earlier |
| dash-numbers-truth-11 | 3 | legibility | single-source | The live header leads with '650 → 601.9 closed (trust-weighted) 93%', a number the README, CLAUDE.md, ROADMAP and the quickstart never mention; the weights are only in a click-through modal and a script docstring |
| dash-numbers-truth-12 | 3 | doc-drift | single-source | Hand-typed counts in the live page's bundled data and help text are months stale: '176 sorrys in core modules; stepApprox architectural blocker', '17 permanent admissions', '700-plus sessions' |

## tool-tests-ci

Solid: sampled tests exercise production code, not copies; fixtures are isolated; no host paths; worktree commits cannot publish; REPRODUCIBILITY.md admits hosted CI never started. Weak: the approved clean-checkout CI has never run and no receipt is recorded for any commit; 49 of 177 test files run from nothing (35 nine days earlier), including the result-page tests; workers cannot pass the dashboard commit gate without a bypass the docs forbid; the commit-triggered autosync has been off since 2026-10-07, undocumented; no pre-submit command exists. I ran no tests, so whether make test is green at HEAD is unknown. One stray GET to builds.sr.ht broke the network rule; unused as evidence.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| tool-tests-ci-04 | 4 | feature-gap | rechecked | The approved clean-checkout CI has never run, and the tree holds no receipt for any commit, while the README tells readers to 'consult an exact-commit receipt' |
| tool-tests-ci-01 | 4 | process | rechecked | A worker worktree cannot commit dashboard changes or a merge of main without bypassing a hook the docs say not to bypass |
| tool-tests-ci-03 | 3 | process | single-source | Unwired tests grew from 35 to 49 in nine days: no make target, hook or CI step runs them, including the tests for the result pages changed on 2026-11-09 |
| tool-tests-ci-02 | 3 | process | single-source | The commit-triggered dashboard autosync (three git hooks) has been switched off by a local marker file since 2026-10-07, and no doc says it exists or that it is paused |
| tool-tests-ci-06 | 3 | bug | single-source | The pre-commit dashboard gate runs the full prebuild, so a dashboard commit regenerates tracked files in the working tree and takes far longer than a syntax gate needs |
| tool-tests-ci-05 | 3 | feature-gap | single-source | There is no fast, documented 'run this before you submit' command; CONTRIBUTING.md names three checks a worker cannot usefully run |
| tool-tests-ci-07 | 2 | hygiene | single-source | When gitleaks is not installed the pre-commit hook says 'Secrets detected!' and suggests --no-verify |

## tool-lifecycle-briefing

Solid: the close-out now refuses to run outside the main checkout on main, guards foreign staged work, fails closed on refused commits, and the continuity records are immutable and replayable. Weak: the things an agent and the owner read first. The briefing is 200 KB (docs say ~80 KB with a 10 KB top) and contradicts itself on its one target; the governance anchor line counts permanent admissions as open; the regime line has named a pillar nobody works on since May; CLAUDE.md's state block has stale and unreconciled lines. 57 pending decisions and 83 approved proposals have no inbox, answer command or executed state. Not covered: most of session-loop.sh, session_helpers.py, seats/coordination logic.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| tool-lifecycle-briefing-03 | 4 | feature-gap | rechecked-partly | 57 pending decisions have no place where the owner can see only his own and answer them; 14 name the owner and the oldest are five weeks old |
| tool-lifecycle-briefing-01 | 4 | bug | rechecked | Governance 'Anchors' line counts permanent admissions as open and misses every Yang-Mills-road sorry |
| tool-lifecycle-briefing-04 | 3 | process | single-source | The regime gate has read 'PROOF: active pillar riemann, 1 blocker' since session 394; the blocker is an unfiled Mathlib PR series the charter says not to wait on, and the approved relabel never landed |
| tool-lifecycle-briefing-02 | 3 | legibility | rechecked | The session briefing is 200,923 bytes, not the documented '~80 KB' with a 10 KB load-bearing top; four sections carry 62% of it |
| tool-lifecycle-briefing-10 | 3 | legibility | single-source | The top of the briefing gives two opposite instructions for the same target, with two different attempt counts |
| tool-lifecycle-briefing-05 | 3 | doc-drift | single-source | CLAUDE.md's always-loaded state block: closure list frozen at session 905, 'Ready: 8' against one attackable target, and two done-counts (650 and 822 minus 158 = 664) that do not reconcile |
| tool-lifecycle-briefing-06 | 3 | feature-gap | rechecked | The proposal queue cannot say whether an approved proposal was carried out, and 'expired' does not mean 'not done' |
| tool-lifecycle-briefing-07 | 3 | bug | single-source | superend-session.sh and session-loop.sh still pick 'the session journal' by newest modification time; end-session.sh was fixed, the decision record tracking it is still open |
| tool-lifecycle-briefing-09 | 2 | performance | single-source | The published session-continuity report is 3.6 MB of JSON (573 KB on the wire), served no-store and growing with every session |
| tool-lifecycle-briefing-08 | 2 | bug | single-source | The 'legacy suggestions' half of the carry-forward block is frozen on sessions 895-915 and will print the same 24 items in every briefing forever |

## tool-makefile-scripts

The tooling is better wired than its size suggests: of 361 scripts only 10 are named nowhere, no Makefile target points at a missing script, nearly every shell script runs in strict mode, secrets go to curl on stdin, and the model pins follow DIRECTIVES. The weak spots are at the edges. A Claude hook publishes false build events from text matches and mislabels their checkout. Forty test files are run by nothing. Deploys from worktrees rewrite 28 tracked paper bundles because of an mtime stamp. `make help` shows 103 of 267 targets and no doc mentions it. No test guards the Makefile's own lists. Not covered: push-dashboard, end-session and loop internals.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| tool-makefile-scripts-01 | 4 | bug | rechecked | The build hook posts a build result to the public feed whenever a command merely mentions the build phrase, and stamps it with the main checkout's commit, branch and session |
| tool-makefile-scripts-02 | 3 | process | single-source | 40 of 175 test files are run by nothing: not make test, not CI, not a hook, not the deploy script |
| tool-makefile-scripts-03 | 3 | bug | single-source | Every deploy from a worktree or fresh clone rewrites the tracked paper bundles, because their stamp is the source file's mtime and git does not keep mtimes |
| tool-makefile-scripts-04 | 3 | legibility | single-source | make help lists 103 of 267 targets, prints two stray lines above its own title, and no document tells a reader it exists |
| tool-makefile-scripts-05 | 3 | feature-gap | single-source | Missing capability: nothing checks the Makefile's own wiring (phony list, help coverage, test coverage, integrity list) |
| tool-makefile-scripts-06 | 2 | hygiene | single-source | Five simplifications that delete or merge about 4,800 lines and 50 targets with no loss |
| tool-makefile-scripts-07 | 2 | hygiene | single-source | 29 targets are outside .PHONY, 12 of them integrity gates, so a stray file with a gate's name would turn that gate into a silent pass |
| tool-makefile-scripts-08 | 2 | hygiene | single-source | make clean wipes the compiled library with no lock, no checkout guard and no confirmation, and deletes the live session briefing |
| tool-makefile-scripts-09 | 2 | hygiene | single-source | Seven tracked tools hard-code the owner's home path; four of them write into the main checkout from wherever they are run |

## docs-newcomer-path

Solid: the public SourceHut mirror is anonymously reachable at 768f3ac68, every Lake dependency is a public URL, docs/REPRODUCIBILITY.md is accurate, and the site's Yang-Mills results page states the axiom-backed status plainly. Weak: the README is the outlier. It prints a Yang-Mills `sorry` theorem that is not in the source, says all pillars are SHAPED while its own reproduce command prints BLOCKED, and its diagram says "verified via Lean4Lean". QUICKSTART and CONTRIBUTING skip the Mathlib cache step and send newcomers into the integrator-only `make session`. Nobody says what a build costs, there is no light way to check one theorem, no published receipt for the current toolchain, and no way to report an error or send a patch.

| id | sev | kind | status | finding |
|---|---|---|---|---|
| docs-newcomer-path-01 | 5 | honesty | rechecked | README shows a Yang-Mills Lean statement that is not in the source: a hypothesis-free theorem closed by `sorry` |
| docs-newcomer-path-02 | 5 | honesty | rechecked | README's 'reproduce the audit verdict' command prints BLOCKED where the README says SHAPED |
| docs-newcomer-path-03 | 4 | feature-gap | single-source | An outsider has no way to report a wrong claim, report a security problem, or send a patch |
| docs-newcomer-path-04 | 4 | doc-drift | rechecked | QUICKSTART and CONTRIBUTING tell every newcomer to run the integrator-only session lifecycle |
| docs-newcomer-path-05 | 4 | doc-drift | rechecked | The two newcomer build recipes skip the Mathlib cache step, and no document says how long or how big a first build is |
| docs-newcomer-path-06 | 4 | feature-gap | single-source | There is no documented light way to check one theorem; the two documented routes are both all-or-nothing |
| docs-newcomer-path-07 | 4 | honesty | rechecked | README's Bootstrap diagram says 'now verified via Lean4Lean' while its own prose and the Lean file say the link is open |
| docs-newcomer-path-08 | 3 | legibility | single-source | The site's plain-language Yang-Mills page is the best answer to 'what is claimed', and the README never links it (nor QUICKSTART, CONTRIBUTING or NOTICE) |
| docs-newcomer-path-09 | 3 | feature-gap | single-source | 'Consult an exact-commit receipt' points nowhere: no receipt is published for the current toolchain, and the only fresh-clone receipt in the repository failed |
| docs-newcomer-path-10 | 3 | bug | single-source | The mandatory build wrapper reports 'another build is running' and exits 75 on any machine without flock (stock macOS) |
| docs-newcomer-path-11 | 3 | doc-drift | rechecked-partly | 184 Lean files now say 'All rights reserved' or 'Apache 2.0 as described in the file LICENSE', but LICENSE is CC0; NOTICE.md still says 40 |
| docs-newcomer-path-12 | 2 | doc-drift | single-source | Six commands or pointers in the newcomer docs lead nowhere |

## docs-reference-b

Solid: the mechanism docs that the lifecycle or a freshness check touches (SESSION-PROTOCOL, REPRODUCIBILITY, WITNESS-DEPTH, VALIDATION-AS-PROOF, PROJECT-CONTEXT, statement-repairs.json) are current, and the Papers ledger matches the 29 paper directories. Weak: every plan or status document has drifted because nothing regenerates its prose. The Yang-Mills charter points at 22 paths that do not exist and under-reports three layers; ROADMAP is a five-week-old to-do list; STRATEGY's road ladder stops at M1 although M2 landed; the pillar criteria mirror, the workflow map and both paper tables lag. Two statement repairs wait on an owner review queued only as decision records. Verdict table: /tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-priceless-kalam-099f6b/aa4be01f-e8d9-459f-a017-90e96fa40d40/scratchpad/audit/findings/docs-reference-b.table.md

| id | sev | kind | status | finding |
|---|---|---|---|---|
| docs-reference-b-01 | 4 | doc-drift | single-source | The Yang-Mills charter's layer map points at files that do not exist and says 'nothing in PhysProof' for layers that have thousands of lines |
| docs-reference-b-06 | 3 | legibility | single-source | Nobody can read where the Yang-Mills road stands: the M1-M4 ladder in STRATEGY.md stops at M1, while .roads.json shows M1 landed only in part, M2 landed, and no road open for M3 or M4 |
| docs-reference-b-02 | 3 | doc-drift | single-source | ROADMAP.md's hand-written half is a session-917 to-do list: 5 of its 22 'open items' are already done, the other 17 have no resolving record since they were opened, and its 'near-term' fronts were finished in sessions 902-913 |
| docs-reference-b-03 | 3 | process | single-source | Both open statement repairs have been waiting 33 days for an owner review that is queued nowhere Mischa looks; the plan doc still lists 'next deliverables' that were delivered in October |
| docs-reference-b-04 | 3 | doc-drift | single-source | The two paper ledgers disagree with each other and with the live site: POST-PUBLICATION-PLAN omits 11 papers and gives older versions for 7, and Papers/README marks nine live papers 'Prepared' or 'not yet' |
| docs-reference-b-09 | 3 | legibility | single-source | Eight public 'N-hundred proofs done' stories stop at 800 while the header says 650 done, and nothing on the pages explains the recount; the lint also lists 25 identifiers in them that exist nowhere |
| docs-reference-b-07 | 3 | doc-drift | single-source | PILLAR-COMPLETION-CRITERIA.md calls itself the mirror of pillar-criteria.json but lists five pillars where the JSON has six, and both carry session-340 numbers (69 L5 axioms, 2 papers) as 'current' |
| docs-reference-b-05 | 3 | doc-drift | single-source | WORKFLOW-MAP.md describes a one-seat lifecycle with script sizes and line numbers from months ago; all four cited script locations now point at unrelated code and the worker path is absent |
| docs-reference-b-08 | 3 | honesty | single-source | STRATEGY.md credits the unbounded spectral theorem to a theorem name and a file that exist nowhere in the repository; six of these 26 docs carry 29 dead paths, and the project's own lint files the charter's as 'planned' |
| docs-reference-b-10 | 2 | hygiene | single-source | Per-doc verdicts for the second half of docs/ (33 rows): 17 keep, 13 update, 1 regenerate, 2 archive; the live protocols are in good shape and the plan and status documents are not |
