# PhysProof audit and proposals, 2026-11-09

Claude Code worker, thread "Audit codebase and propose improvements". Audited tree: `768f3ac68`,
which was origin/main and the deployed site on 2026-11-09 and still is on 2026-11-11. Nothing
in the repository or on the site was changed. This file and its evidence folder
`META/claude-codebase-audit-2026-11-09/` are the only additions, on branch
`claude/priceless-kalam-099f6b`.

## The short answer

The Lean library is in better shape than its own front door says. The four headline totals
match the source: 96 axioms, 40 sorry tokens (8 open and 32 permanent), 650 headline closures,
365 benchmark rows. The mathematical backbone is stated the standard way and rests on Lean's
three axioms: unbounded operators, the spectral theorem, Stone, Hille-Yosida, Bell and the
It-from-Bit equivalence. The free scalar field is a real Wightman theory with one project
axiom left.

Twelve public statements do not match the source today. Six claim more than the Lean proves.
Six are out of date or understate your progress. Most sit in the README's summary blocks and
on the home page. In most cases the project already says the correct thing in the Lean file or
in the README body, and a summary line was not updated when the source was corrected.

Two findings go deeper than wording. The awareness paper's held-out test came due and no result
was published. And a trivial two-state system passes the "rich" awareness grade.

One pattern explains most of this. The project finds problems faster than it closes them. A
September audit with 2,255 actionable findings was approved for integration. Journals 903 to
905 record its first batch landing, and after that nothing says which findings were applied.
The proposal file has no "done" state, so 83 proposals read "approved" whether or not they
were carried out. One of them, approved in August, would correct the theorem behind a README
claim that is still wrong. The most valuable features are therefore the ones that close loops.

### Words used here

- **Auditor**: one of 27 agents that each read one area and reported findings with file and line.
- **Skeptic**: a second agent that tried to refute a finding.
- **One auditor**: reported with exact evidence, not re-checked by anyone else.
- **Lean-checked**: Lean's proof checker accepted it against the compiled library.
- **Lean's three axioms**: the standard ones every Mathlib proof uses.
- **Project axiom**: a statement PhysProof assumes without proof. There are 96.
- **Permanent gap**: one of the 32 unproved statements the project has declared it will not close.
- **Front door**: the README, the home page and the link preview.

## What I am asking you to decide

Answer by number, for example "1a y, 1b n, 2a y". Level says how much of your say the contract
asks for. Level 1 can simply be done. Level 2 normally goes through a proposal; your yes here
is that approval. Level 3 always needs your yes, because it changes a Lean statement, a public
count or a paper. Level 4 only you can do: outside contact, money, licence.

An agent would do the work on a worker branch, and the integrator would merge and deploy. A
star marks rows that overlap a Gemini branch already waiting for integration.

| # | Proposal | Size | Level |
|---|---|---|---|
| 1a | **Correct the twelve statements where they stand.** README wording, the link preview, the Phase 5 strip and two Atlas labels, using the replacement wording in section A. No Lean changes. A2 and A9 change a tick and a number the public sees. A3 also touches one line of the Yang-Mills paper, which waits for your word on the stale blocker. | half a session, one deploy | 1 for README words, 2 for the site |
| 1b | **Rebuild the README on the supplied outline.** 553 lines become about 150. The Bootstrap and Triangle sections, the diagram, the results list and the session history move to other documents. | 1 session | 2 |
| 2a | **Publish the PDG 2026 result the paper promised.** One row per affected record: old value, new value, pass or fail. As promised, the test passes, and the note says its windows were too wide to fail. | 1 session | 3 (paper) |
| 2b | **Add a sharper check, marked as written after the fact.** Does the 2026 value fall inside the old one-sigma range? Your September audit says two records fall outside. | small | 3 (paper) |
| 2c | **A tracked list of dated public promises**, each with its trigger and status. PDG 2026 is the first row. | half a session | 2 |
| 3 | **The claims check.** A tracked list ties each public claim to a Lean name and a status, and a check runs on every publish. The first list is hand work. | 1 to 2 sessions | 2 |
| 4a | **Three fixed sentences above the graph** saying what PhysProof is, what is proved and what is not. Draft in section C. | half a session, one deploy | 2 |
| 4b | **One status vocabulary for the header numbers**, so "1/8 the work" stops reading as one eighth done. | 1 session | 3 (how the count is shown) |
| 5a | **Reclassify theorems that their own docstrings call empty.** Twelve clear cases: "genuine" goes from 567 to 555 and the headline from 650 to 639. Six more are reported by one auditor. | 1 session | 3 (count) |
| 5b | **Restore proved theorems the registry marks "vanished"**, starting with eleven Hille-Yosida records. | small | 3 (count) |
| 5c | **Say "8 open: 1 attackable, 7 held for statement review"** where README and CLAUDE.md say "8 attackable" and "Ready: 8". | small | 3 (count) |
| 6a | **Add the echo-switch theorem** beside `thermostat_isAware`. Additive; no existing declaration changes. | small | 1, but it touches the AWARENESS anchor, so I ask |
| 6b | **Reword one paper sentence and one Lean note** about the rich grade. You write or approve the wording. | small | 3 (paper) |
| 7 | **Retire the free field's last project axiom.** A proof of the assumed statement already exists in a later file. The work is a refactor on a written plan that has not been compiled end to end. Axioms go from 96 to 95. | 1 to 2 sessions | 3 (axiom count) |
| 8a | **Label each validation row** as lab measurement, theory value, self-measurement or control, and show how far the accepted window is from the measurement. | 1 session | 2 |
| 8b | **Stop counting copied review text as a review.** The page's "365 reviewed" would drop by the 63 rows that 26 identical reviews cover. | small | 3 (count) |
| 9a | **One page of only the decisions that wait on you**, oldest first, answerable by number. | 1 session | 2 |
| 9b | **A "done" state for proposals**, and a first pass over the 83 approved ones. | half a session | 2, and 3 for one line in AUTONOMY.md |
| 9c | **A ledger for the September audit**: applied or still present, per finding. Building it is one session. Filling it for all 2,255 is more. | 1 session to start | 2 |
| 10 | **A way for outsiders to check and to answer back.** A command that builds and checks one theorem, and one published clean-build record. Choice A is yours: the contact channel and whether you accept outside patches. Choice B is yours: where an independent build runs (paid SourceHut builds, a free runner, or none, stated in the README). | 1 session | 2, and 4 for the two choices |
| 11* | **Housekeeping.** Delete the hook that can post false build events. Give worker worktrees the dashboard dependencies. Add `AGENTS.md` to the Drive list. Fix the two newcomer pages. Refresh the Project instructions text, which you paste. | half a session | 1 and 2 |
| 12* | **Dashboard bug bundle.** Argon's object limit, the missing `await`, a real 404 page with redirects, the phase chart. Reported by one auditor and included: raw LaTeX in journals, lost `*` in inline code. | 1 session, one deploy | 2 |
| 13 | **Page legibility bundle.** `/progress` summary first, `/validation` first row, `/paper-manifests` and `/growth` in the light theme, the `/growth` date, section numbers in the four pillar papers. | 1 session, one deploy | 1 to 3 (paper styles and review data need your yes) |
| 14 | **Lean repairs, docstrings first.** Warn in the two classical Yang-Mills docstrings and in `horizontalLift_unique`; fix the Osterwalder-Schrader narrative; carry out the August-approved change to `K_hasGap_bounded`. Then file restatements for the classical Yang-Mills definition and the doubled coupling. | 1 session | 1 for docstrings, 3 for restatements |
| 15 | **Two decisions only you can take.** Licence headers: 183 Lean files carry a header that does not match the CC0 `LICENSE`. Repository weight: `META/` is 2.4 GB. | yours | 4 |

**My recommendation: yes to 1a, 2a, 9a, 9b and 12 now. Then 3 and 4a.** Item 1a is cheap and
fixes what the world sees first. Item 2a has an outside clock, since the promise is overdue.
Items 9a and 9b are the loop-closers; without them this audit joins the September one. Item 12
repairs what is broken for visitors. Item 3 then keeps 1a fixed, and 4a gives every visit a
true first sentence. Items 5, 6b, 7 and 8b are yours to weigh, because they move a public
number or a paper. Everything together is about 15 to 20 sessions. The first group is about 4.

## A. Public statements that do not match the source

Eleven rows were re-opened and reproduced by me on 2026-11-11 and row A7 by a skeptic and by
me. In most rows the project already says the correct thing in the Lean file or the README
body. What is wrong is a summary line that was not updated.

| # | Kind | What the public sees | What the source says | Where |
|---|---|---|---|---|
| A1 | out of date | README shows `theorem yang_mills_existence_and_mass_gap ... := by sorry -- Millennium Prize Problem` | A theorem of that name exists, in a different form and with no `sorry`. It assumes non-triviality, the gap and the classical limit, and hands them back. Its companion without those assumptions rests on two project axioms: `constructive_yang_mills_existence_axiom`, which assumes the result, and `compact_simple_classification`. The file's own header explains this. | `README.md:51-59`; `Targets/YangMillsMassGap.lean:283`, `:552` |
| A2 | overclaim | Home page strip: "✓ PHASE 5: THE PRIZE, Yang-Mills existence and mass gap, the €1M theorem, 10/10 · 100%" | The tick counts ten tracked records as closed. It says nothing about the mass gap, which is not proved. The only caveats are a hover text on the count and a small grey line far above the strip. The prize is in dollars. | `dashboard/src/html/client-app.js:809`, `:816` |
| A3 | overclaim | README: "All five pillars + L5 audit SHAPED". The live Yang-Mills paper: "Verdict: SHAPED (0 blocker(s))" | The command the README gives prints BLOCKED for Yang-Mills, GUP, Riemann and the release, and SHAPED for Bootstrap and AWARENESS. All three blockers are unfiled Mathlib pull-request records. The Yang-Mills one was closed in another ledger in October, so the script is stale too. | `README.md:502`, `:531`; `scripts/release-audit.py --pillar yang-mills`; `.mathlib-contributions.json`; `docs/pillar-criteria.json:131-134` |
| A4 | overclaim | README, five times: "K(hasGap) ≤ 95", twice with "proved". One row of the dashboard's bundled data says "PROVED IN LEAN ... ≤95 characters". | The theorem only says the program's outline has at most 95 top-level parts. It has 29. The program is 102 instructions long, so it cannot show a bound of 95. The dashboard's own Phase 0 card states this correctly. | `README.md:102`, `:209`, `:277`, `:286`, `:422`; `KolmogorovComplexity.lean:243`; `dashboard/src/lib/bundled-data.js:121` |
| A5 | out of date | README lists `functionalCalculus_comp` under "Selected proven results" | That name was deleted in session 194. The fact itself, f(T)g(T) = (fg)(T), is proved under another name, `offDiagOpB_mul`, for bounded measurable functions. | `README.md:412`; `SpectralTheorem.lean:57`; `BorelGradeCalculus.lean:1768` |
| A6 | overclaim | README diagram: the Bootstrap is "now verified via Lean4Lean" | The README's own text 87 lines earlier says the Lean4Lean reference does not prove it. `self_verification_chain` is an open `sorry`. | `README.md:223` against `README.md:136` |
| A7 | overclaim | README: "QCD gap → crystal band gap (proved!)" and, under proven results, `spectral_gap_hierarchy` | The theorem takes both gaps as assumptions and returns them. | `README.md:399`, `:416`; `Targets/SpectralGapHierarchy.lean:261-273` |
| A8 | overclaim | README: Jacobson's file "derives Einstein's equations from thermodynamics" | The assumption is already Einstein's equation on null vectors. From there the file proves the last algebraic step, which is real work. No temperature, entropy or horizon is defined, and the file's own note says the thermodynamic chain is assumed. | `README.md:88`; `JacobsonDerivation.lean:586-588` |
| A9 | out of date | Shared links to the home page and twelve other app pages: "650 proofs done, 9 open" | The header says 8 open. The ninth is a leftover registry record with no declaration. The 32 permanent gaps are not mentioned. | `dashboard/src/index.js:1251`; live `og:description` |
| A10 | out of date | README, first paragraph: AWARENESS is "strictly weaker than phenomenal consciousness" | The paper retired that phrase in July (version 4.0). The Lean file says so. | `README.md:5`, `:152`; `Awareness/Core.lean:8`, `:241` |
| A11 | understates | README: the free scalar field rests on "15 private axioms" | It rests on one. | `README.md:539`; `ScalarField.lean:2316` |
| A12 | out of date | README and CLAUDE.md: "8 attackable" open sorries, "Ready: 8, Blocked: 0" | Your own classifier says 1 is attackable and 7 are statement findings, held until the statement is reviewed. | `README.md:192`; `.effort-summary.json` |

Two more on the site, same kind:

- The Atlas prints "100% of theorems kernel-pure" for some regions where one or two theorems
  use more than Lean's three axioms. It rounds a share such as 1,701 of 1,703 up to 100
  (`dashboard/src/atlas/ui/inspect.js:474`; the counts are one auditor's).
- The Atlas lens menu calls the frontier "ready to be closed today". Its own legend says
  feasibility is unchecked (`dashboard/src/atlas/main.js:583`).

**Proposed replacement wording** (item 1a):

| # | Replacement |
|---|---|
| A1 | Show the two real signatures in short form. Under them: "The first theorem assumes what the Clay problem asks for and hands it back. The second has no such assumption and rests on two project axioms, one of which assumes the result. Neither proves the mass gap." |
| A2 | "Phase 5: the Yang-Mills target (the $1M Clay problem). Not proved. 10 of 10 tracked records closed." No tick on the strip title. |
| A3 | First decide the stale blocker row (retire it, or keep it). Then generate the README sentence from the command, for example "2 of 5 pillars SHAPED; 3 BLOCKED on unfiled Mathlib records", and make the paper print what the command prints. |
| A4 | "The gap detector is a 102-instruction Brainfuck program. `K_hasGap_bounded` checks that its outline has at most 95 top-level parts (it has 29). No Kolmogorov-complexity bound is stated." |
| A5 | Replace the name with `offDiagOpB_mul` and say "for bounded measurable functions". |
| A6 | "THE BOOTSTRAP (research programme): finite-spectrum gap detection is BF-computable (proved). Linking Lean's checker to that computation is open (`self_verification_chain`)." |
| A7 | "States the QCD gap and the band gap as two cases of one definition (conditional form). The physical link is not derived." Move it out of "proven results". |
| A8 | "Proves the closing algebraic step of Jacobson's argument: if R(k,k) = 8πG·T(k,k) on every null vector, Einstein's equation holds up to a cosmological term. The thermodynamic chain is assumed." |
| A9 | "A Lean 4 library on physics, computation and information. 650 tracked closures, 8 open, 32 permanent gaps." |
| A10 | The paper's own version 4.0 wording, already at `Core.lean:8`: "entails no phenomenal property and claims no rank on a consciousness scale". |
| A11 | "The `freeScalarField` instance has one project axiom left, locality, which is itself proved in a later file." |
| A12 | "8 open: 1 attackable, 7 held for statement review." This moves with item 5c. |

## B. Two findings that are more than wording

**B1. The pre-registered PDG 2026 test came due and no result was published.** `README.md:166`
and the awareness paper promise that when the next PDG edition appears, PhysProof will publish
the change and a pass or fail for every affected record. The 2026 edition is out. Your own
September audit recorded that (`META/audit-papers-source-2026-09-05.md:202`), and I confirmed
it on PDG's site. No pass or fail is published anywhere in the tree. The only trace of the 2026
edition is one refreshed value, the Fermi constant in `HiggsTest.lean`.

There is a second problem. On the nine-entry A4 benchmark the test could not have failed. The
tightest of the nine windows is the weak mixing angle's: [0.22, 0.24] against 0.23129 ± 0.00004,
about 218 standard deviations from the nearest edge
(`Foundations/Awareness/Empirical.lean:182-191`). The other eight are wider still. The promise
also covers every revised Validation file; I did not check those tolerances. The September
audit says the 2026 values moved outside the tree's one-sigma record for two quantities. I
have not re-fetched those values. That would be an honest and interesting result, and it is
items 2a and 2b.

**B2. A two-state switch passes the rich awareness grade.** The paper says satisfaction is
cheap at the declared grade, where a thermostat passes, and not at the rich grade, and that
the name "awareness" is defended only there (`Papers/awareness/main.tex:216`). I Lean-checked
a counterexample. Its state is one bit. Its "alphabetizer" echoes that bit. Its "interpreter"
joins two lists. It copies your thermodynamic numbers, with stored bits set to 1, and uses a
made-up benchmark of 0 ± 0 inside [-1, 1]. It satisfies `IsAwareRich` on Lean's three axioms.
The probe is `echo-switch-rich-grade.lean.txt` in the evidence folder, and two of the three
critics re-ran it.

The Lean file and the paper already concede the general point. `RichWitness.lean:205` says
the rich grade excludes only the canonical constant models. The paper lists the adversarial
re-modelling gap and sham benchmarks as open. What is new is a concrete example that needs no
cleverness, and it sits badly with that one sentence. The existing theorem
`thermostat_not_isAwareRich` is true, but it only rules out a thermostat whose outputs never
change. The definition checks that a system has the right kinds of parts. It does not check
that the program and the measurements inside them are real. That is the only difference
between PhysProof and the switch, and the definition cannot see it. I am not proposing any
change to `IsAware` or to the paper's four conditions.

## C. The features I would build

In the order of the recommendation. Re-checked by me unless a line ends with "(one auditor)".

1. **An owner inbox (items 9a and 9b).** The hand-over folder `JOURNAL/continuity` holds 467
   records. Dozens are decisions still pending, mixed with questions only agents can answer.
   One page listing only what waits on you, answerable by number, makes the menu you already
   use permanent. A "done" state for proposals belongs with it.
2. **A list of dated public promises (item 2c).** Nothing today notices when a promise comes
   due. The PDG test is the first row.
3. **The claims check (item 3).** A tracked file lists each public claim with the Lean name it
   stands on and one of five statuses: proved on Lean's three axioms, proved assuming named
   project axioms, stated only, open, or permanent gap. A check runs on every publish. By
   itself it would have caught A5, a name that does not exist. It catches A1, A3, A4, A6, A7
   and A11 once each claim is entered with what the Lean really states. That first list is
   hand work and is the main cost. Your honesty rule already binds the Lean. This binds the
   prose.
4. **A status band above the graph (item 4a).** Today the only plain explanation is a welcome
   card that closes for good (one auditor). Draft text: "PhysProof is a Lean 4 library on
   physics, computation and information. 650 tracked results are closed in Lean: 567 counted
   as proved outright, 83 conditional or resting on project axioms. 96 statements are assumed
   as axioms. 8 proofs are open and 32 gaps are declared permanent. The Yang-Mills mass gap is
   not proved."
5. **"Could this test have failed?" on the validation page (item 8).** 358 of 365 rows pass.
   Fifty-seven rows name PhysProof itself as the laboratory and 22 name theory. Twenty-six of
   the 91 written reviews share one identical sentence and cover 63 rows.
6. **Two checked examples for every headline definition.** Keep one example that meets the
   definition and one that fails it, and have the build check both. A definition that only a
   trivial thing can meet would then show up at once. This would have caught B2. The classical
   Yang-Mills finding in section D shows the other half: your witness census caught it in
   session 905, and nothing made the headline docstrings follow.
7. **Verify one theorem (item 10).** `make verify-one T=bells_theorem` would fetch the Mathlib
   cache, build one module and print the axioms. Today the documented routes are the full
   build or the full sandbox (one auditor).
8. **A generated module map.** 591 of 1,215 Lean files have no dashboard header, so about half
   the files are missing from the graph. Nearly all were added since October. A minimal
   generated node per file, and a generated README table per directory, would end two
   hand-kept lists.

## D. Lean source

These parts are solid, according to the auditors. There are no unused modules and no unsafe
shortcuts left in the Brainfuck interpreter proofs. The count of 96 axioms is exact. The
spectral theorem and Stone's theorem are stated for unbounded operators, as they should be.
A fact-checker re-ran six backbone theorems and each used only Lean's three axioms.

What needs attention. Re-checked by me unless a line ends with "(one auditor)".

- **Classical Yang-Mills gauge invariance is true only in an empty case.** The definition
  `AdjointRep` asks for more than any real example can give, so the only thing that meets it
  is the action that does nothing (`YangMillsClassical.lean:329`). The file itself proves this
  (`AdjointRep.eq_trivial`, `:373`) and says so in a note from session 905. The two headline
  theorems (`:426`, `:535`) do not yet carry that warning, and no repair is queued. Item 14.
- **The free scalar field's last project axiom is already proved.**
  `freeScalarField_locality_constructed` (`FreeScalarLocality.lean:21`) proves what
  `freeScalarField_locality_axiom` assumes, and a skeptic confirmed it on Lean's three axioms.
  The axiom stays declared because the proof sits in a later file. Retiring it means moving one
  layer of `ScalarField.lean` into its own file. The plan is in
  `META/free-scalar-locality-2026-10-23/`. Its line numbers are a month old, so re-measure
  first. This does not settle your pending decision on `hasMassGap`. Item 7.
- **The registry mislabels proved work.** The Hille-Yosida record points at `Semigroup.lean`
  line 3665 in a file of 1,160 lines. The theorem is at `HilleYosida.lean:2739`. A fact-checker
  counted eleven such records marked "vanished". Item 5b.
- **Theorems counted "genuine" that their own docstrings call empty.** Two skeptics confirmed
  the pattern and trimmed the lists: 12 of the 17 named theorems in `Targets/` and the QFT
  field files fit the registry's own definition. Six more in a third area are one auditor's.
  The pattern was recorded in September and nothing moved. Item 5a.
- **Stale notes inside Lean files.** The docstring of `horizontalLift_unique` still says
  "unique solution by Picard-Lindelöf" (`Connection.lean:1617`). The comment under its own
  proof already says the pair cannot both be proved as written. The Osterwalder-Schrader
  narrative still says its shortcut "does not affect the logical content"
  (`OsterwalderSchrader.lean:156`), after `OSTheory_eq_trivial` proved it collapses every
  theory to the trivial one. Item 14.
- **Two known defects still open.** The lattice transfer kernel applies the coupling β twice
  (`MassGapFromLattice.lean:538`, `:614`). The "exact 2D mass gap" is a formula defined to be
  g²N/2 (`YangMills2D.lean:321`). Both were confirmed in September.
- **One file has 22,798 lines** (`Targets/GridIsoperimetry.lean`).
- **An axiom you chose to keep.** `typeCheck_sound` is provable today, because the checker it
  speaks about is a stub. The tree already records this as one of nine degenerate statements
  you decided in session 919 to keep as labelled axioms. I re-ran the witness. I am not
  proposing a change.
- One auditor, not re-run: the Osterwalder-Schrader reconstruction axiom, at the scalar index,
  follows from the free field; twelve axioms are used by nothing; `ssh_has_band_gap` also
  holds at the point where the physical gap closes.

## E. Dashboard

These parts are solid, according to the auditors (not re-checked). Every header number has a
hover text and a click-through. Write routes need a key. Fetched text is escaped. The pages
`/explain/spectral-gap` and `/results` are models of plain speech. Two findings from one
auditor qualify the second point: two write routes store bodies without validating them, and
the public analytics route has no rate limit.

Legibility, most important first. Re-checked by me unless marked.

1. The first screen never says what PhysProof is or what is proved (one auditor; item 4a).
2. The Phase 5 strip (A2) and the link preview (A9).
3. `/progress` answers "What changed in the proof?" with about a thousand words of commit
   hashes and job counts before any summary. I saw the wall of text; the word count is one
   auditor's.
4. `/validation` opens on a row that shows 0 characters and "witness length 38" for the same
   quantity. The 38 is in the review text for `AwarenessTest.lean` in
   `data/validation-trails.json`.
5. `/paper-manifests` is unreadable in the light theme: white title, near-invisible numbers.
   See `paper-manifests-light.png`; `dashboard/src/lib/site-registry.js:79` has no dark-only
   flag. One auditor reports the same for `/growth` (`:75`).
6. `/growth` says "from zero to today". Its file was last committed on 2026-08-21.
7. The four pillar papers number their sections wrongly, because "Part" headings use up
   numbers (`Papers/yang-mills/index.html:48-52`).

Bugs:

- **Argon, the 3-D view, leaves out the end of the library.** It can draw at most 32,768
  objects (`dashboard/src/argon/wasm-kernel.js:5`). The library has 35,676 declarations. Only
  a small "31,942 of 35,676 drawn" label says so. One auditor reports the cut removes the
  whole Awareness region and all 32 permanent gaps.
- **One missing keyword in the site's server code** (`dashboard/src/index.js:311`) means that
  when a data request fails, the site's own error message is skipped. One auditor saw
  Cloudflare's raw error page as a result.
- **Dead ends.** A 404 is nine bytes of plain text. Paper pages accept a trailing slash, but
  `/validation/`, `/results/`, `/progress/` and the other non-paper pages return that 404.
  `/in-verse-elephant`, cited in a published paper, returns 404. The route is `/in-verse`.
- **A chart caption says open work concentrates in phases 10 and 11** (`client-app.js:2949`).
  None of the eight open sorries is there. One auditor traced it to the 32 permanent gaps
  being counted as open.
- One auditor, not re-run: journals show raw LaTeX; the Markdown renderer drops `*` inside
  inline code. Partly re-checked: node cards can show "Axiom 100%" for files that declare
  axioms, because that bar measures something else (`scripts/push-dashboard.sh:589-591`).

## F. Documentation

- **README.** 7,301 words. The status table starts after 2,875 words, and the first
  `git clone` is at line 505, about 6,165 words in. The body was carefully corrected, but its
  three summary blocks (diagram, source tree, results list) repeat the withdrawn claims. The
  auditor's outline is `proposed-readme-outline.md`. It cuts the README to about 150 lines,
  keeps 16 of the generated-number markers, adds three and drops five from the README only.
  It puts "what is true today" and "check it yourself" on the first screen. Item 1b.
- **Newcomer pages.** `CONTRIBUTING.md:29` and `docs/QUICKSTART.md` send a newcomer into
  `make session`, which only the integrator may run. Neither mentions `lake exe cache get`,
  so a first build compiles Mathlib from source. `CONTRIBUTING.md:143` points to a Discord and
  a make target that do not exist. One auditor found no document that says how to report an
  error or send a patch.
- **Project instructions.** `META/claude-project/PROJECT-INSTRUCTIONS.md`, the text pasted
  into the claude.ai Project, still says to read every `docs/*.md` (`:13`), lists
  `make session` and `make end` as entry points, and says 47 checks (`:28`; there are 49).
  The Drive list that feeds the Project omits `AGENTS.md` (`scripts/backup-offsite.sh:64`).
- **CLAUDE.md's generated block** warns that its closure list can omit newer work, and it
  does: the twelve entries are from sessions 905, 904, 649, 450, 396 and 394. "Next Priority"
  is cut after two items.
- One auditor, not re-run: the Yang-Mills charter points at ten directories that do not exist;
  `DIRECTIVES.md` shows finished orders as active; `docs/ARCHITECTURE.md` lists seven routes
  that return 404.

## G. Tooling and process

- **A hook can post false build events to the public feed.**
  `.claude/hooks/auto-emit-build.sh:18-21` triggers on any shell command whose text contains
  the build phrase, even a search. If that command's output happens to contain a success
  sentence or a Lean error line, it posts a "clean" or "N errors" build event. One auditor
  reports the event is stamped with the main checkout's commit and session. The build wrapper
  already emits for real builds, so the hook can be deleted.
- **Hosted CI has never run.** `docs/REPRODUCIBILITY.md:191-197` says so honestly. The README
  still tells readers to "consult an exact-commit receipt". One auditor found none published
  for the current toolchain.
- **Workers can commit dashboard changes only by bypassing the gate.** The pre-commit gate
  runs the full dashboard build (`scripts/check-dashboard-build.sh:46`). A worker worktree
  has no `node_modules`, and the setup script does not provide them. The only way through is
  `SKIP_DASHBOARD_CHECK=1`, which the script calls not recommended.
- **The session briefing is 200,923 bytes**, about 50,000 tokens at every session start. Its
  guide gives a typical size of about 80 KB (`docs/BRIEFING-SYSTEM.md:539`).
- **Governance's anchor line miscounts.** It counts every record that is not "done", so it
  reports six open AWARENESS sorries that are all permanent gaps
  (`scripts/governance-state.py:205-210`).
- **Repository weight.** `META/` is 2.4 GB and 71% of all tracked files, including 2,620 Lean
  files the build never compiles.
- **Licence headers.** 183 Lean files say "All rights reserved", and 155 of those also cite an
  Apache licence "in the file LICENSE". `LICENSE` is CC0. `NOTICE.md:63` already lists this as
  your open decision, with a count of 40.
- One auditor, not re-run: 40 to 49 of about 176 test files are run by nothing (two auditors,
  two counts); each publish rewrites about 40 tracked files and commits none.

## How this was checked, and what was not

Twenty-seven auditors each read one area and returned 259 findings with file and line. A
twenty-eighth, for repository size, branches and registry health, never ran.

A skeptic was meant to re-check every finding. **The weekly usage limit stopped that pass
after 18 findings, all in three of the 27 areas.** It confirmed 9 as written and corrected a
detail in the other 9. In each of those the main point held.

When the limit reset I re-opened 81 findings myself, 7 of them among those 18. I reproduced 64
in full and 17 in part, with direct commands and two Lean probes. That leaves 92 findings with
a second look and 167 with none.

Then three more agents tried to break this report. Two fact-checkers re-opened 182 statements
and one read it as you would. They found 81 problems in the draft. Among them: a second axiom
I had left out of A1, a "finding" that was your own recorded decision (`typeCheck_sound`),
and sums that did not add up. All are fixed here.

What rests on what:

- Sections A and B are re-checked.
- Menu items 1, 2, 3, 6, 11 and 14 rest on re-checked findings.
- Items 5, 7, 8, 9, 12 and 13 rest partly on findings I reproduced only in part, or on one
  auditor. The notes in `findings.json` say which part.
- Items 4 and 10 rest on one auditor's report. Confirm them before work starts.

Limits you should know:

- I did not build. Lean checks ran against the main checkout's compiled library, read-only.
- About half of `Physics/` outside QFT, most of `QuantumDarwinism/` and the 96 `Grid*` files
  were sampled or not read.
- One finding I could not reproduce exactly. The page `/honest-history` counts the moments
  when the honest count went down. An auditor says four of them come from records of the
  second machine mixed into the series. Those four records are there. My count of decreases
  (12 with them, 10 without) differs from the auditor's (10 and 8). Redo the count before
  changing that page.
- Three Gemini branches submitted on 2026-11-11 are waiting for integration. They already
  touch page weight, an Argon fallback without WebGL, the Mathlib-debt registry and a lighter
  worktree setup. I did not review them.

## Questions you may have

- **Did the PDG test pass or fail?** As promised, on the nine-entry benchmark, it passes. It
  could not have failed. The sharper after-the-fact check fails for two records by your
  September audit's numbers, which I have not re-fetched.
- **What do 567 and 650 become under item 5?** 555 and 639 for the twelve clear cases. Six
  more reported cases would lower them further. Item 5b would raise the done count again.
- **Who does each item, and does it need a deploy?** An agent on a worker branch. Items 1a,
  4, 8, 12 and 13 change the site and need the integrator's deploy.
- **What overlaps decisions already waiting on you?** Item 7 is separate from the open
  `hasMassGap` proposal (prop-2026-11-07-001). The one attackable open sorry is the uniform
  area law, whose landing you are already weighing. Items 11 and 12 overlap the Gemini
  branches.
- **How far should I trust the 167 unchecked findings?** As leads. Half of the skeptic's
  sample needed a detail corrected while the main point held. Expect the same share here.
  Re-open the cited line before acting on one.
- **What will be done without waiting for me?** Nothing. This thread was asked for proposals.
- **What does everything cost?** About 15 to 20 sessions. The recommended first group is
  about 4.

## Where everything is

- Evidence: `META/claude-codebase-audit-2026-11-09/`
  - `findings-index.md`: all 259 findings, one line each, with status.
  - `findings.json`: full text, evidence, proposed fix, skeptic verdicts and my re-check notes.
  - `critic-issues.json`: the 81 problems the three critics found in the draft of this report.
  - `proposed-readme-outline.md`, `proposed-verify-it-yourself-page.md`.
  - `echo-switch-rich-grade.lean.txt`, `typecheck-sound.lean.txt`: the two Lean probes.
  - `paper-manifests-light.png`.
- Registry task: `claude-codebase-audit-2026-11-09`.
- Held by other seats on 2026-11-11 and not touched: the honesty thread's guard files, older
  Codex claims, and the Spin(10) restatement awaiting your "D2 yes".
