# Site-side corrections from audit item 1a (not applied here)

The whole `dashboard/` directory is held by the submitted task
`gemini-dashboard-observatory-and-labs-2026-11-11` (head 7d8d9fe91), so this task does not
touch it. These five small changes complete item 1a. Line numbers are at `768f3ac68`; none of
these lines is changed by 7d8d9fe91 (checked with `git diff 768f3ac68 7d8d9fe91`).

| # | File and line | Now | Change to |
|---|---|---|---|
| A2 | `dashboard/src/html/client-app.js:816` | `5: "Yang-Mills existence and mass gap \\u2014 the \\u20ac1M theorem",` | `5: "The Yang-Mills target (the $1M Clay problem) \\u2014 not proved",` |
| A2 | same file, the phase strip renderer (near `:8472`, `:8592`) | a tick and "10/10 · 100%" on the Phase 5 strip | no tick on the strip title; print "10 of 10 tracked records closed" in place of the percentage |
| A9 | `dashboard/src/index.js:1251` | `var open = proofStats.total;` and the text `done + ' proofs done, ' + open + ' open'` | read `stats.open` (8 today; `total` also counts one orphaned record) and say `done + ' tracked closures, ' + open + ' open, ' + permanent + ' permanent gaps'` |
| Atlas | `dashboard/src/atlas/ui/inspect.js:474` | `Math.round(100 * pure / th)` | print 100 only when `pure === th`; otherwise floor to one decimal |
| Atlas | `dashboard/src/atlas/main.js:583` | `'Frontier — ready to be closed today'` | `'Frontier — review candidates (feasibility unchecked)'` |
| A4 | `dashboard/src/lib/bundled-data.js:121` | value 95, unit "bits", status "proved", note "PROVED IN LEAN. The BF gap detector program has ≤95 characters." | status "specified"; note "K_hasGap_bounded checks that the gap detector's outline has at most 95 top-level nodes (29). The program is 102 instructions. No Kolmogorov bound is stated." |

A2 and A9 change a tick and a number that visitors see. Mischa's 2026-11-12 instruction covers
item 1a; the dashboard owner or the integrator applies these after the dashboard branch lands,
with the usual build and smoke checks.
