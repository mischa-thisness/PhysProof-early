# Reader-lens review (Mischa skimming) of stacks-axiommath-review-2026-11-07.md

Lens: readability, jargon, actionability, decision-menu clarity. No fact checks.

## Findings

R1 [major] Three meanings of "L"/"level" collide. §5 intro: "Levels are AUTONOMY.md levels"; §4 Axioms row: "101 declared project axioms (L2 23, L3 12, L4 65, L5 1; `.axiom-stratification.json`)"; §5 effort: "**L** > 5"; §2.4: "35 levels". §7 row "B1 Lean dependency | L | L2/L3" uses effort-L and autonomy-L2/L3 side by side; the §4 row uses axiom-stratum L2-L5 with no gloss. Also "Level 4" vs "L4" vs "Level 3" spelled both ways. Fix: write autonomy levels as "Level 1-4" everywhere, rename effort to Small/Medium/Large, and gloss axiom strata ("stratum 2: 23 ...") or drop the breakdown.

R2 [major] Decision menu omits options §5/§7 mark as Mischa's. §1/header: "Every option that touches a public count, a statement, a toolchain pin, publication or outside contact is listed for Mischa to decide (§8)." But A6 ("A citation promise is **Mischa**"), A8 ("wording that publishes claims about others' errors is **Mischa**"), A9 ("Public wording: **Mischa**") and B4 ("**Mischa**, Level 3") have no §8 item (item 7 covers only the /cite doc fix, not building /cite). Fix: add one §8 line for A6/A8/A9 (and "B4: no" can join item 8), or drop the "every option" sentence.

R3 [major] Several §8 items are not answerable yes/no/which.
 - Item 1 asks two things ("Start the identity pilot" and "Should those IDs be published as permanent?") and recommends deferring the second; state only the pilot question.
 - Item 3 bundles three ("generate", "committed (and so mirrored)", "which wording") — split, or give one default answer to approve.
 - Item 4 "Who counts as a human reviewer" is open-ended with no candidate answers; offer options (e.g. "Mischa only / Mischa + named mathematicians").
 - Item 5 contains no question at all, only a recommendation.
 - Item 6 says it is "within the s837 tooling authorization; listed here for visibility" — not a decision; move to an FYI line.
 - Item 7 "the Project instructions are yours to edit" leaves unclear what Mischa is approving (the seat fixing three docs, Mischa editing one?). Say "Approve seat fixing the three repo docs; you edit the Project instruction count."
 - Item 9 offers "Report ... or contribute" with no recommendation; and item 10 bundles two unrelated options.
 Fix: one question per item, each ending "yes/no" or "A/B".

R4 [major] Recommendation order is inconsistent between §1 and §8. §1 "Recommendation" leads with "Borrow the identity layer", then B2. §7 says B2 "**Yes, first**". §8 overall: "Do 2, 7 and 6 now ... Run the pilot in 1 next." A skimmer reading only §1 gets the wrong priority. Fix: make §1's list match §8's order (B2 + doc drift + A7 now; ID pilot next).

R5 [major] Unexplained internal shorthand throughout: "seat" (header, A4, B5), "s837 rule"/"s837 blanket authorization" (A3, A7, §8.6), "header freshness directive (s920)" (A3), "s148–153" (A5), "honest-count taxonomy" (§3, A2), "warrant", "warrant-empty", "witness_level", "inhabitation-only", "sorry-transitive", "axiom-discharged", "specified" (§4 Status row), "assert_pure_kernel"/"assert_not_vacuous" (§3, §4, A2), "Worker over KV" (§4), "blobless clone, which is about 400 blobs" (B2 risks), "ilean_commit" (§2.5), "Comparator", "Palomar", "LeanEval", "Formal Conjectures" (§2.7, B4, B6), "UNCHECKED" (B6, not defined like INFERENCE), "binomial bound ... one-sided 95%" (§1). Fix: a 10-line glossary after §1, or a parenthetical at first use; replace session numbers with the rule's content ("the rule that new public numbers need Mischa's approval").

R6 [major] "Claim", "review", "tag" and "blueprint" are each overloaded. "claim" = registry claim (header, A5), GitHub claim issue (§2.5), paper claim/claim-audit IDs (A1), Axiom's marketing claims (§3 table column "Claim"). "review" = this adversarial review, statement review, integration review, seat-review, Stacks' "self-assessed" review. "tag" = Stacks tag, `@[stacks TAG]`, `@audit false-statement` tags (A8). "blueprint" = Stacks claim blueprint (A5) and README's "blueprint refresh" (§4, §8.7), which is probably a different thing. Fix: qualify at each use ("registry claim", "statement review"), and say whether README's blueprint is related.

R7 [major] A1 proposes PhysProof IDs in exactly Stacks' tag format: "A four-character, digit and uppercase ID ... IDs follow Stacks' tag rules". A reader (or outside visitor) seeing "0F5X"-style IDs on PhysProof could mistake them for Stacks tags, which matters for the "Do not ... confuse" risk A1 already lists for `@dashboard` IDs. Fix: note the collision and propose a distinguishing prefix (e.g. "PP-xxxx"), or flag the format as a sub-decision.

R8 [major] Key findings named by tag code without saying why they matter. §1: "One tag marked formalized, 0F5X, rests only on a declaration that Axiom's own docstring says 'apply to no nonzero category'. One tag marked 'needs correction', 0780, has a Lean statement that holds trivially." A skimmer gets no plain consequence ("so the 'formalized' theorem says nothing about the interesting case"). Same in §3 ("universe-level vacuity", "`T : Type (u+1)` lets T be the class of all modules") and §8.2 ("class-binder and universe-vacuity shapes"). Fix: one plain clause each: "i.e. the theorem is true only because its hypotheses can never be met for a real example."

R9 [major] §1 frames a 0-of-9 detector result as success: "That use has already paid off: in a read-only trial, `detect-conditional-form.py` caught 0 of Axiom's 9 labelled conditional tags." Skimmed, "paid off" + "caught 0" reads as a contradiction; and B2's caveat ("a blind spot to measure, not a confirmed miscount") is missing from §1. Fix: "The trial exposed a blind spot: the detector caught none of the 9 ... (may not be a miscount; see §6.2)."

R10 [minor] Numbers given without what they imply. §2.4 "1,368,207 declaration edges and 35 levels", "Only 41.6% of citations are mirrored by a Lean edge, and 97.9% of tag-level Lean dependencies are not citations" (good/bad? why should PhysProof care — only explained later in A7); §4 "assert_pure_kernel appears on 17,374 lines in 939 files"; "Of 68,337 constants, 67,767 have only standard axioms" (say "99.2%, the other 570 are ..."); §4 Status row lists ten counts with no definitions; §9 "n = 15 plus 6" (the 6 is never named as the six 'wrong' tags). Fix: one "so what" clause per number or cut the number.

R11 [minor] Length: 45 KB for a skim. §2 (background, ~130 lines) restates evidence files; §2.4 site internals (CloudFront prefix, endpoint list, 403), §2.6 licence detail and §2.7 funding/HN reception could move to evidence with a one-line pointer. §7 table repeats §5 and §8 nearly verbatim — keep §7 and trim §5 per-option "Effort/Level/Risks" to one line, or vice versa. The header's worktree/branch/base/registry-claim metadata (lines 3-5) belongs in a footer.

R12 [minor] Effort unit undefined in time: "**S** ≤ 1 worker session, **M** 2–5 sessions". Mischa cannot convert a "worker session" into hours or budget. Fix: give an approximate wall-clock/credit equivalent.

R13 [minor] Address switches from third person to second person: §5 "'Mischa' means the option ... is his to approve" vs §8 "your approval", "Your call". Pick one (second person in §8 is fine; then §1/§5 "you").

R14 [minor] The Codex parallel review (lines 14-16) is mentioned with no action: "the two reviews are independent and can be compared." Say who compares and whether a §8 decision depends on it.

R15 [minor] §3 table's first column header "Claim" does not say whose claim (Axiom's site/README); quotes like "the whole project is formalized" (home page) are clear only for some rows. Fix: header "Axiom's claim".

R16 [minor] §8.2 recommendation says "read-only toward Axiom" while B2 risks say re-running "needs the blobless clone" — fine, but §8.2 also lists "a prototype detector" which A7-style "measure the instrument first" caution isn't repeated; minor clarity only.

## Checked and fine (reader lens)
- §1 defines "INFERENCE" before use (line 22) — checked by reading lines 18-25.
- "Status: proposal. Nothing here has been executed." appears at the top (line 9) — bottom-line status is not buried.
- Option labels A1-A10, B1-B7 are consistent between §5/§6 headings and §7 table rows — checked row by row.
- §8 items cross-reference option labels (A1, B2, A3, ...) so each decision can be traced to its section — checked items 1-10.
- StacksCore/StacksFrontier are defined at first use (§1 line 34-36) and used consistently.
- "Mischa" gating meaning is defined once (§5 intro, lines 269-271).
