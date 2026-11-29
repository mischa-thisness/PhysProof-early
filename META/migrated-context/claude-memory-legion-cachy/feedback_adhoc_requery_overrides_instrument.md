---
name: adhoc_requery_overrides_instrument
description: "s903/2026-09-07 — my ad-hoc recount disagreed with the finder's number and I published mine without asking why; the ad-hoc one was wrong (substring match on qualified names attributes an _unconditional companion's closure to its base theorem)"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: acb3d66c-5778-40c3-8a24-b89d8a33e7d2
  modified: 2026-09-19T16:14:07.514Z
---

**When a quick re-query disagrees with an instrument that already ran, the
re-query is the suspect.** The disagreement is itself the finding: chase it
before either number leaves the session.

**s903.** A finder unit reported *seven* done+genuine declarations whose kernel
closure carries `sorryAx`. Writing the report I re-derived the number in one
line of python and got *ten*. I did not ask why we differed — I wrote ten into
the report, into a commit message, and into a message to a peer session. The
peer re-ran it and got seven. My query was

```python
if r['name'].split()[-1] in census_key:   # substring test
```

so `horizontalLift` matched `horizontalLift_exists_unconditional`, `ext`
matched a dozen keys, and `haagKastler_is_lcqft_on_minkowski` matched its own
`_unconditional` companion. Exact last-segment matching reproduces the
finder's seven.

**The specific trap, worth remembering on its own:** in this tree an
`_unconditional` companion very often carries the `sorryAx` its base theorem
does not — that is the whole point of the companion convention. So a substring
match over qualified names does not merely blur; it systematically attributes
the honest open sorry to the theorem the convention exists to keep clean, and
it inflates in the alarming direction. Always split on `.` and compare the last
segment exactly, or match the full name.

**Same trap on session numbers (s905).** `effort-session-audit.py` matched
`"905" in target`, so the merged Mac line's `session 905m` start (a day
earlier) scoped s905's window back into s904 and flagged s904's proofs as
unlogged s905 work. Fixed with a whole-token regex. Since the s905 merge, `Nm`
session keys exist, and any reader doing a substring or startswith match on a
session number is suspect.

**Why this is not [[print_json_keys_first]]:** there the ad-hoc grep guessed a
key and found nothing. Here it found *more*, which reads as thoroughness. An
ad-hoc query that over-reports looks like the careful one — the same shape as
[[feedback_output_scan_fails_open]] one level up: the failure mode is
congratulatory, so nothing in the result invites doubt.

**Companion lesson from the same exchange (the peer's, recorded because it is
the mirror of mine):** they priced an isolating argument as *missing* after
reading the probe, its axiom closure and the axiom's statement — every artifact
on the axis they were already on — without grepping twenty lines further down
the same file, where the file's own docstring made the argument in full. A true
general fact ("a joint inconsistency does not name its culprit") stood in for a
search not run. Same shape as [[sibling_module_before_pricing]], applied to an
argument rather than a construction.

**s905 variant — no requery at all, just a carried tally.** Four numbers I
wrote into public records were running tallies I never measured:
- batch 4's commit title said "ten, 16 → 6"; the truth was 11 and 16 → 5;
- a status message said "37 in 36"; the truth was 40 in 34;
- a waiter was armed on 36 modules when 34 exist, so it never fired;
- a journal draft said the merge added "0 sorrys"; it added 3 permanent ones.

Every figure in a commit title, journal or peer message gets one command that
prints it, run just before writing (census `--summary`, `git show --stat`,
`ls | wc -l`, a grep for sorry tokens). A commit title is immutable, so measure
before `git commit`, not after.

**How to apply.** (1) Never publish a recount that disagrees with an
instrument's output until the disagreement is explained. (2) Exact-match
qualified names; treat substring matching over a namespace as a bug by default.
(3) Before pricing an argument as missing, grep the file it would live in —
including below the declaration you just read.
