# Post-Publication Plan

> What happens after each PhysProof paper or pillar lands on arXiv
> and on the live dashboard. This doc names the canonical
> post-publication moves, the expected feedback channels, and the
> response protocol when feedback arrives.

## TL;DR

After a paper lands:

1. **Announce** (Lean Community Zulip + Mischa's outreach list, both
   gated on `level-4 Mischa approval` per `AUTONOMY.md`).
2. **Monitor** the four feedback channels (arXiv comments, Zulip
   responses, dashboard live feed, email replies) for the first 72h.
3. **Triage** incoming feedback into three buckets: cite-worthy
   correction (block on), refinement (defer to next version),
   tangential (file as memo).
4. **Revise** if cite-worthy feedback lands: write a V(n+0.1) refresh
   with a changelog paragraph + arXiv replacement.
5. **Re-announce** the revision; close the cycle.

The whole loop is ~2 weeks per paper if feedback is light, longer
if substantive. The dashboard's `/cite/{sha}` endpoint (EW-12)
makes the pre-revision commit a citation-stable anchor independent
of arXiv version-state.

## Currently-pending publications

Established session 469; table last refreshed session 707 (2026-07-05); the
`extractable-fraction` row was added at session 902, the `p-vs-np` row at
session 904, the `learning-curve` row at session 917 and the `math-2-0` and
`materials-technology` rows on 2026-10-11, each without re-auditing the earlier
rows:

| Paper | Version | arXiv status | Last revision |
|-------|---------|--------------|----------------|
| awareness | V4.0 | not yet deposited; LIVE at /awareness | 2026-07-05 (s707 corrective+strengthening: strictness retraction, six-bucket counts erratum, ladder-first §5 citing the s706 rich-witness Lean layer, surface unification V3.2/V3.3→V4.0) |
| in-verse-elephant | V1.3 | not yet deposited; LIVE at /in-verse | 2026-07-05 (s707 consistency patch: six-bucket erratum + version-citation fix) |
| yang-mills | V1 | LIVE at /yang-mills | 2026-05-10 (s447) |
| bootstrap / gup / riemann | predraft | none | 2026-05-11 (s447) |
| chiang-reply | V1.3 | not yet deposited; LIVE at /chiang-reply | 2026-07-05 (s707 consistency patch synchronized with awareness V4.0) |
| aware-sun | V4.0 | HTML-only; LIVE at /aware-sun | 2026-07-05 (s706 corrective revision: reversibility decomposition erratum, knife-edge restatements, belt claim withdrawn) |
| quantum-cyclic-universe | V2 | HTML-only (no LaTeX source); LIVE at /cyclic-universe | 2026-06-03 (s611) |
| compression-intelligence | V1.0 | not yet deposited; LIVE at /compression-intelligence | 2026-06-08 (s614) |
| validation-as-proof | unversioned HTML methodology paper | LIVE at /validation-as-proof | 2026-06-04 (s613 figures refresh; first published 2026-05-20 — predates this doc, omitted at establishment) |
| extractable-fraction | V1.0 | HTML-only (no LaTeX source); not yet deposited; LIVE at /extractable-fraction | 2026-09-03 (s902 first publication) |
| p-vs-np | V1.0 | HTML-only (no LaTeX source); not yet deposited; LIVE at /p-vs-np | 2026-09-11 (s904 first publication) |
| learning-curve | V1.0 | HTML-only (no LaTeX source); not yet deposited; LIVE at /learning-curve | 2026-10-05 (s917 first publication) |
| math-2-0 | V1.0 | HTML-only (no LaTeX source); not yet deposited; LIVE at /math-2-0 | 2026-10-11 (first publication, after three review rounds) |
| heritable-whole | V1.0 research synthesis | not deposited; dashboard publication prepared at /heritable-whole; verify against the publication receipt | 2026-10-09 (first manuscript; conditional models and proposed experiments, no new Lean theorem) |
| compassionate-intelligence | research manuscript with separately verified Lean supplement | not deposited; LIVE at /compassionate-intelligence; exact public artifacts verified in META/compassionate-intelligence-publication | 2026-10-09 manuscript; no new experiments or proof of artificial subjective experience |
| materials-technology | interactive applications guide with Markdown edition and source claim audit | dashboard publication verified at [/materials-technology](https://physproof.thisness.us/materials-technology); receipts in [META/materials-technology-2026-10-10/publication](../META/materials-technology-2026-10-10/publication/README.md) | 2026-10-10 first publication; six existing results, conditional bounds and proposed experiments; no new Lean theorem or confirmed physical discovery |

The arXiv deposits (EW-14, EW-15) are blocked on `requires_mischa_approval=true`
per AUTONOMY.md. This plan documents what happens *after* those
deposits are authorised and land.

## The five post-publication moves

### 1. Announce

Two channels, both level-4:

**Lean Community Zulip** (`#announcements > PhysProof: <paper>`).
Template:

```
# PhysProof: <Paper Title>

We've deposited a new paper from the PhysProof project on arXiv:

> <Title>
> <arXiv URL>
>
> <2-sentence summary of what the paper claims>

The Lean anchors are at <path>; the paper compiles against PhysProof
tip-of-main (commit <sha>; citation-stable at
physproof.thisness.us/cite/<sha>).

We welcome corrections, especially on the <load-bearing-axiom-or-claim>
which we've classified as <category> per docs/EFFORT-PROTOCOL.md.
```

**Mischa's outreach list** (Curt Jaimungal for the in-verse-elephant
reply, Alexander Lerchner for the awareness paper, Ted Chiang for the
chiang-reply paper, Grant Sanderson (3Blue1Brown) for the
compression-intelligence paper, Carroll–Diachenko–Dulani for the
quantum-cyclic-universe paper, others by topic).
The outreach list is private; templates live in
`Papers/<paper>/announce-template.txt`.

### 2. Monitor (first 72 hours)

Four channels, four watchdog patterns:

| Channel | Watchdog | Cadence |
|---------|----------|---------|
| arXiv comments (HTML) | manual fetch | once daily |
| Zulip topic | Mischa watches | real-time |
| Dashboard live feed | `emit.sh feedback` from any visitor sync | continuous |
| Email replies | Mischa's inbox | manual |

The 72h window is the empirical settling time before substantive
feedback drops to noise. Beyond 72h, monitor weekly.

### 3. Triage

Each piece of feedback lands in one of three buckets:

**Cite-worthy correction.** A factual error, a misattribution, a
missed prior result, a refuted claim. Blocks further announcement
work until addressed. Open a V(n+0.1) revision branch immediately.

**Refinement.** A clarification request, a notation suggestion, a
"have you considered X" that doesn't change the paper's claims.
Defer to the next planned revision cycle. Log in
`Papers/<paper>/feedback.md`.

**Tangential.** A reader pursuing their own related agenda. File
the exchange as a memo if substantive; archive otherwise.

The triage is Mischa's call. The Claude side surfaces feedback
items as `note` events on the dashboard with a triage proposal,
which Mischa can confirm or override.

### 4. Revise

For cite-worthy corrections:

- Branch from the cited SHA (the one in the arXiv submission).
- Apply the correction. Update the paper's `\paragraph{Version X.Y --- DATE}`
  changelog with: (a) what was wrong, (b) the correction, (c) the
  attribution to the reporter (their name + reference URL).
- Re-build the PDF + HTML. Push.
- Open an arXiv "replace" with the new PDF. arXiv preserves the
  original v1 and increments to v2.
- Update the relevant tracker entry (EW-2/EW-3/etc.) to V(n+0.1)
  with `last_revised` set.

The whole revision cycle is typically 4-12 hours of work for a
single factual correction. Larger restructurings should wait for a
proper next-version revision (V2 → V2.1 → ... not V2 → V3 in
response to one correction).

### 5. Re-announce

Same channels as step 1, with a *one-paragraph* announcement noting:

- The original announcement URL/thread.
- The correction in 1-2 sentences.
- Credit to the reporter.
- The new arXiv URL and citation-stable SHA.

The re-announcement is *not* the same as the original — it is a
courtesy ping for people who saw the original and may need to
update their notes. Volume is much lower than step 1.

## Channels we will NOT use

Three channels appear in the obvious list but are deliberately
excluded:

**Twitter/X.** Mischa's choice; the audience that responds well
to PhysProof's pace (months of reasoning per move) is not
well-matched to the medium. Optional in the future if Mischa
chooses.

**Reddit (r/math, r/Lean, r/philosophy).** Same reason. Plus
moderation overhead per post.

**Press releases.** PhysProof is research, not product. No press
strategy until / unless a Clay-prize claim lands, at which point
this entire document becomes obsolete and the press strategy is
managed by Clay + Mischa's institutions of record.

## Outcomes the project tracks

For each published paper, the post-publication ledger captures:

- Citations (academic + grey literature) — Google Scholar alert.
- arXiv version count — should stay at v1 unless cite-worthy
  corrections land.
- Zulip thread depth — proxies for community engagement.
- Dashboard `/cite/{sha}` hit count — proxies for citation use.
- Substantive feedback items routed to `Papers/<paper>/feedback.md`.

Cadence: capture monthly for the first quarter, quarterly thereafter.
The ledger is `docs/PUBLICATION-LEDGER.md` (future doc; not yet
established).

## See also

- `AUTONOMY.md` — level-4 actions, Mischa-approval gating.
- `Papers/awareness/`, `Papers/in-verse-elephant/`, `Papers/chiang-reply/`,
  `Papers/quantum-cyclic-universe/`, `Papers/compression-intelligence/`,
  `Papers/validation-as-proof/` — paper sources.
- `docs/UPSTREAM-STRATEGY.md` (EW-8, s469) — how PhysProof
  publications relate to Mathlib publications (different timelines,
  different processes).
- The level-4 arXiv-deposit + announce deliverables (the former
  EW-14 … EW-18) that this plan pre-stages, deferred to Mischa approval.

---

*Document established session 469 as EW-7. Operational counterpart
to EW-14/15 (the arXiv deposits themselves, deferred to Mischa
approval). Update when the first paper lands on arXiv and the cycle
runs for real.*
