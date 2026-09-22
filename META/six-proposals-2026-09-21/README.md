# The six open proposals — researched answers (2026-09-21, post-s907)

Mischa asked for "the best, most informed, most researched solutions for the 6 open
proposals." This directory is the answer, and it is meant to be read INSTEAD of re-running
the work: twelve agents, 2.0M tokens, 770 tool calls, 0 errors. Six deep dives, each
followed by an adversarial verifier told to assume the recommendation was wrong.

Everything here is **research, not execution**. Nothing in this directory was applied,
with one exception recorded below that was a live falsehood pointing at another project.

| file | proposal | verdict | expires |
|---|---|---|---|
| `buildqueue-1.md` | `prop-2026-09-20-001` | **SOUND** (90%) | 2026-10-20 |
| `lei-package.md` | `prop-2026-08-30-001` | SOUND_WITH_CORRECTIONS (82%) | **2026-09-29** |
| `metric-mismatch.md` | `prop-2026-09-12-003` | SOUND_WITH_CORRECTIONS (81%) | 2026-10-12 |
| `benchmark-line.md` | `prop-2026-09-19-002` | SOUND_WITH_CORRECTIONS (82%) | 2026-10-19 |
| `underdetermined.md` | `prop-2026-09-01-001` | SOUND_WITH_CORRECTIONS (86%) | 2026-10-01 |
| `wilson-beta.md` | `prop-2026-08-31-001` | **REFUTED** (80%) | 2026-09-30 |

`raw-results.json` is the complete structured output, including every `measured` item with
its file:line, should any claim below need re-checking.

---

## The finding that was acted on immediately

`release-audit.py --what-blocks yang-mills` reported **four** blockers on the Clay
flagship pillar. One of them was `docs/pillar-criteria.json:125`:

    {"kind": "mathlib_pr", "name": "weighted_stepFun_L2_convergence",
     "action": "contribute upstream to Mathlib (top retirement candidate, x11 use sites)"}

That axiom is **kernel-refuted** — `False` is derivable from it (s800) — and was deleted
with its whole construction in s906. So the pillar criteria instructed every session to
contribute a false theorem to Mathlib, and claimed eleven use sites for a declaration that
does not exist.

Fixed in commit `9749b2d2c`: retired at both surfaces, kept as a dormant `retired_blocker`
record so the name cannot silently return. **Yang-Mills now reports 3 blockers, not 4.**

**Why it survived the s906 sweep, which is the part worth keeping:** session 906 deleted
the axiom, retired it in the registry, removed its `mathlibDebtItems` entry, and ran
`detect-refuted-called-debt.py` to 0 unsuppressed across 441 files. *That detector scans
`.lean` files only.* Every planning surface written in JSON or Markdown was outside its
field of view — and one of them is machine-readable and feeds the pillar audit.

---

## What is NOT gated, and should be done before any decision

Both are s837 blanket-L2. Neither touches a Lean statement, a public count, or the
honest-count taxonomy.

1. **Three live dashboard falsehoods.** `dashboard/src/html/client-app.js:8090` publishes,
   against live data:

       "5 honestly flagged (1 open lithium-7 tension + 2 planted mutants ...)"

   1 + 2 = 3, not 5. Verified at source. The CO-anharmonicity and Holometer rows are
   silently absorbed into "lithium-7 tension". Two sibling strings have the same shape (a
   story ternary at ~:2559 that captions two unrelated rows as the lithium problem, and a
   footer at ~:2574 accounting for 3 of 5). **Fix by deriving the split from
   `source_path == "PhysProof/Validation/MutationTest.lean"`** — the discriminator the tree
   already uses at `build-proof-atlas.py:1280` — rather than hardcoding counts. ~20 lines,
   one file, needs `make deploy`.

2. **Close the detector gap** that let the pillar-criteria entry survive: extend
   `detect-refuted-called-debt.py` to `docs/*.json` and the planning `.md` surfaces, and
   add upstream-PR / retirement-candidate vocabulary to its patterns. This is what stops
   the recurrence rather than fixing today's instance.

A ten-surface sweep found the other non-Lean mentions of retired axioms are legitimate
history (protocol docs citing the refutation as a teaching example; immutable heartbeats).
`docs/pillar-criteria.json` was the only live instruction.

---

## Recommended decision order — by leverage, not by age

1. **`prop-2026-09-20-001`** — highest verifier confidence, a *soundness* repair, fully
   specified with its two traps already found (a build-breaking ident pin 1,900 lines
   below the deletion block; and `detect-allsets-quantification.py`, an `INTEGRITY_CHECKS`
   member whose self-validation requires the very axiom being deleted — delete it and
   `make integrity` reports **green on a blind check**).
2. **`prop-2026-08-30-001`** — expires first, and needs only a narrow answer. See below.
3. **`prop-2026-09-12-003`** — mostly not a decision at all; only the public vitals
   re-basing (8 → 7) wants a yes.
4. **`prop-2026-09-19-002`** — after item 1 above, what remains is a wording yes/no.
5. **`prop-2026-09-01-001`** — its stated blocker is void, but the better route changes the
   ask; worth deciding after the mathematics lands.
6. **`prop-2026-08-31-001`** — the only hard one, and the only research that was REFUTED.
   Do not decide it on this round's evidence.

---

## The three findings that change what the proposals are asking

**A decision you already took.** `prop-2026-08-12-001` (approved, resolved s856):
*"DECISION TAKEN (user, 2026-08-11, **in preference to shrinking the contract**): keep the
full mandate, add a real tripwire."* A14's shrink proposal contradicts that. The live
question is not 845 KB → 486 KB; it is whether the tripwire you chose is working.

**The LEI audit's remedy committed the audit's own diagnosed error.** A14 argued from
*non-compliance* — "median 0 of 36 mandated docs read per session". That is now false: 14
of 19 recent transcripts read 40 of 40. The conclusion does not weaken, it inverts. At
audit time the contract was mandated-but-unread and cost nothing; today it is
mandated-and-read and costs **~211k tokens before the first measurement of a session**. And
the mechanism that produced that compliance counts `Read` tool calls and cannot distinguish
reading from having-read — which is the audit's own thesis, *"the instruments measured
presence, never comprehension"*, instantiated by its own remedy.

**Proposals decay into archaeology.** Four of six dissolved or changed shape on contact
with the current tree. `wilson-beta` fears breaking "every existing instance" — there are
none. `underdetermined` was filed over a regime flip the charter made harmless in s397.
`buildqueue-1` (filed by me two days earlier) had the right conclusion and the wrong
argument. The `lei-package` carries ~20 measurably stale claims. **A proposal freezes the
reasons that were true when it was filed; the tree keeps moving underneath, and three
weeks is enough.**

---

## Where the orchestrator's own interim answers were superseded

Recorded because the corrections are the useful part:

- **benchmark-line** — I proposed minting a `kind` field on the two mutant entries. Better:
  use the discriminator that already exists (`source_path`). Minting a second hand-typed
  marker is the same rot I removed from `axiom-stratification.py` in s906, one level up.
- **metric-mismatch** — I proposed `total` → `open` at six sites. It is ≥17 readers across
  ≥14 files, and the fix belongs at the **two writers**: rename `total` →
  `not_done_not_permanent` so misusers fall to their `?`/0 defaults instead of silently
  printing a plausible 8.
- **underdetermined** — I proposed adding a fifth evidence tag. The tree already routes all
  five live `statement_finding` records through `.refused-escapes.json`; the tag route is
  used by zero, and `is_refused_escape` is tested *before* the prefix gate, so it works on
  `_exists_unconditional` where a tag is provably inert.
- **wilson-beta** — I was ready to recommend option (a) on a zero-instances argument. The
  zero-instances fact holds, but the researcher's supporting refutation was narrower than
  claimed (a property of the singleton action family, not of β), and the verifier's
  option (b) — a new differently-named interface — avoids redefining a published name.
