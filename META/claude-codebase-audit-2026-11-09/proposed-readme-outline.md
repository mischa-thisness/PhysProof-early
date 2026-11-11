# Proposed README outline (audit unit docs-readme, 2026-11-09, HEAD 768f3ac68)

Target about 150 lines (today 553 lines, 7,301 words). First screen: what it is, what is true today, what is open, how to check.

```
# PhysProof                    One sentence: a Lean 4 + Mathlib library on physics, computation and information.
                               One sentence: what it is not (no proof of the Clay problem; AWARENESS is not a consciousness test).
                               Link row: Source (git.sr.ht/~thisness-us/PhysProof-alpha) · Live site · Quickstart · Contributing · License.
## What is true today          AUTO-STATE table, six rows: files and lines · headline done with its split · open sorries ·
                               permanent admissions · project axioms by level · latest exact-commit receipt.
                               Then one line each: what genuine, specified, axiom-discharged and permanent mean.
## What is open                Open declarations by name with file links (new marker open-list, 8 today); the axioms that carry
                               the large claims (Yang-Mills construction, OS reconstruction, Lean4Lean metatheory); pillar
                               verdicts (new marker pillars) with SHAPED and BLOCKED defined in plain words.
## Check it yourself           Three copy-paste blocks with prerequisites and rough time: 1 minute, no build (release-audit.py) ·
                               one theorem (#print axioms on one module) · everything (verify-checkout.py, docs/REPRODUCIBILITY.md).
## Start with a question       Keep the existing table (today lines 17-24) unchanged.
## Follow the evidence         Keep the existing table and closing paragraph (today lines 28-39) unchanged.
## The three anchors           One short block each; every block ends with "Proved / Assumed / Open".
### Yang-Mills mass gap        Real signature of the target (conditional form), the axiom-backed companion by name,
                               then the lattice and spectral results that are proved outright.
### It from Bit                `it_from_bit` (pure kernel), what "finite spectrum" limits, Bell at the CHSH settings (one name).
### AWARENESS                  Keep "What this is not" and the pre-registration paragraph; state the witness grade.
## The bridge                  Keep the five question-led bullet groups (today lines 96-125) with their limits; no "proved!" tags.
## Papers                      Count (AUTO-STATE:papers) and one link to Papers/README.md. No table.
## Map of the library          Generated table, one row per top-level directory: files, lines, one-line purpose (new marker tree).
## How the project is worked   Five lines: three AI seats, one integrator; AGENTS.md, docs/COORDINATION.md, CONTRIBUTING.md, docs/QUICKSTART.md.
## How claims are kept honest  Five lines: proof kinds, detectors, receipts; docs/RIGOR-DETECTORS.md, docs/REPRODUCIBILITY.md.
## License                     CC0.
```

Moved out, not deleted: Bootstrap and Triangle sections -> docs/TRIANGLE-PATTERN.md and the bootstrap paper notes;
architecture diagram and Build order -> docs/ARCHITECTURE.md (after correcting the Lean4Lean box); Source tree -> the
generated table; Selected proven results, Feasibility tiers and all session history -> new docs/HISTORY.md and ROADMAP.md;
workflow commands -> OPERATIONS.md; the integrity check table -> docs/RIGOR-DETECTORS.md.

AUTO-STATE markers kept: lean-files, lean-loc, counts:headline, counts:open, counts:stuck, counts:total, sorrys:permanent,
sorrys:open-tokens, axioms, axioms:levels, experiments, experiments-passfail, validation-files, papers, session,
integrity-checks. New: open-list, pillars, tree. Dropped from the README only: axioms:trust-avg (a per-node average, not an
axiom average), axioms:coverage-pct, dashboard-nodes, heartbeats, briefing-sections.
