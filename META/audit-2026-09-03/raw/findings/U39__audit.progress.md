# U39 — PhysProof/Interactive (1 file, 378 lines)

## DONE
- PhysProof/Interactive/Explore.lean — read in full (lines 1-378), all 10 lens items applied.
  - Probes run (3): p1 (evals + #check of every exhibited decl + #print axioms of all 8 theorem exhibits),
    p2 (gapDetectorUnaryStr length/content, xorRule truth table + two kernel `example`s),
    p3 (pp.numericTypes signatures of the Noether/ConstructorTheory/YM exhibits).
  - Machine state checked: .sorry-db (0 records for this file; project totals),
    .proof-kind-summary.json, .axiom-closure-census.json (0 mentions — file declares no theorems),
    .measurement-hygiene-report.json (both templates correctly excluded as toy_records — NO finding),
    .empirical-slack-report.json (myExperiment claim parsed, contained, no finding),
    .dimensional-consistency / .degenerate-witness / .name-claim / .unused-hypothesis /
    .construction-tautology reports (0 mentions each),
    .file-confidence-shards/H.json (stale — finding 012).
  - Baseline lead "1 uncited in PhysProof/Interactive/Explore.lean" resolved: FALSE POSITIVE,
    root cause in scripts/citation-lint.sh (finding 011).
  - 4 REFERENCES DOIs verified against Crossref: 3 correct, 1 wrong (finding 015).

## FINDINGS: 15 written to U39__audit.jsonl
major: 001 (95-instruction / K<=95 false, actual 29 nodes / 102 chars),
       003 (xorRule is not XOR nor Rule 90 — kernel-refuted),
       005 (Part 4 sorry census stale in every figure),
       006 (2 permanent-by-design sorrys listed as "attackable"; 3 proved ones listed as open),
       007 (Clay #check glossed as the unconditional claim; honest companion not exhibited)
minor: 002, 004, 008, 009, 010, 011, 012, 015
enhancement: 013, 014

## NEXT
- none; unit complete.

## OPEN QUESTIONS
- Finding 003: is the current body intentional (a centre-gated OR used as a "simple rule") or a
  transcription slip from Rule 90? Fix direction (rename vs. re-body) is an author call.
- Findings 011/012 touch files outside the unit (scripts/citation-lint.sh, .file-confidence-shards/H.json);
  reported because they are the instruments that rated THIS file and both failed on it.
