---
name: project_papers_accuracy_audit_2026_07_26
description: s738 all-papers accuracy audit — 7 criticals incl. 23 fabricated axiom names in a never-existent Lean file; fabrication is a distinct failure class from staleness; agent citation findings are pointers not patches
metadata: 
  node_type: memory
  type: project
  originSessionId: b875d74c-6c23-44cc-8081-07045bb93d45
  modified: 2026-07-26T20:28:36.990Z
---

**s738 (2026-07-25/26)** — directed all-papers accuracy audit. 7 criticals,
~25 majors across 6 amended published papers. Report:
`META/papers-accuracy-audit-2026-07-26.md`.

**Fabrication is a distinct failure class from staleness, and the modesty/drift
detectors cannot see it.** Yang-Mills §7 listed **23 axiom names attributed to
`PhysProof/Foundations/Pregeometry/RPI.lean` — a file that has never existed at
any commit** (`git log --all -- '*RPI.lean'` empty; names present only in the
paper's own three surfaces, never in Lean). It also carried a reflection-positivity
quotation credited to Streater & Wightman **1964**, about a concept Osterwalder &
Schrader introduced in **1973**. Both false *at publication*. **How to detect:**
grep every printed Lean identifier against `PhysProof/` AND `git log --all` for the
claimed file; check quotation dates against the concept's origin date. Neither
`make modesty-audit` nor `paper-numbers.py --check` catches either — they check
staleness and arithmetic, not existence.

**Treat agent citation findings as POINTERS to verify, not patches to apply.**
3 of the load-bearing findings died on my re-verification: the aware-sun
asteroid-belt "over-correction" (literature genuinely ranges 2.0–3.6e21 kg, so
the paper's hedge was right — I had already applied the over-correction and had
to revert), "NSF FoMR is hallucinated" (the paper already said no such program
exists), and a Wheeler year/venue "mismatch" (correctly cites the Zurek 1990
volume). Hedges look like errors to a reader optimizing for crispness.
Hypothesis logged in heartbeat 462 with a falsifier (revision rate <10% over 5
audit sessions ⇒ this caution is overhead).

**The audit tripped over its own ledger.** My agent brief said `Papers/gup` is
"Generalized Uncertainty Principle" because `Papers/README.md` said so — it is
**Grand Unified Proof** (directory name is historical), and riemann's two tracks
are Mathlib-upstream vs in-house, not random-matrix vs Selberg-zeta.
`docs/STRATEGY.md` was right. Also: `quotes.json` had lagged a V4.0 paper fix, so
the *checker* was the stale artifact; and I introduced a defect while fixing the
ledger (compression bullet: V2.1 header vs copy-pasted "LIVE · V1.4" status).

**Deploy ordering trap:** `make deploy`'s post-verify fails on
`/api/session/<N> → 404` when the current session's journal isn't written yet.
Looks like a broken site; isn't. Write `JOURNAL/session-NNN.md` before deploying.
Live URLs also 403 to agent WebFetch — verify deployed content against
`dashboard/src/assets/*-paper.js` (that IS the deployed content) or curl from the
main loop, and **rebundle** after editing any `Papers/*/index.html`
(`node scripts/bundle-<name>-paper.js`).

**Measure, do not infer, when a command can answer.** BS-01 (bootstrap claiming a
transitive `sorryAx`) was settled by actually running `#print axioms` against a
built env: `it_from_bit` depends on the standard trio **plus 23 per-declaration
`<decl>._native.native_decide.ax_N_M` axioms, no sorryAx** — so the paper was
wrong AND the agent's inferred replacement (`Lean.ofReduceBool`) was wrong too.
Recipe: `LEAN_PATH="$PWD/.lake/build/lib/lean:$(for d in .lake/packages/*/.lake/build/lib/lean; do printf %s: "$PWD/$d"; done)" lean probe.lean`
(a scratch `#print axioms` file; `lake build <probe>` fails — not a lakefile target).

**Still open** (see report §8): awareness proton-mass 4.4σ CODATA-2022
provenance gap; ~110 unchecked HTML-only awareness paragraphs; yang-mills V0.2
refresh (scope mismatch, Balaban→Glimm&Jaffe citation sink, Figure-1 yellow
legend contradicting its own generator) — CLOSED: Yang-Mills V0.2 shipped with a
Revision-history section carrying the withdrawals in print.

**ALL FOUR follow-ups executed (user: "do all of this").** (1) The fabrication
detector `scripts/lint-name-existence.py` (`make name-exists-lint`, in
INTEGRITY_CHECKS; buckets fabricated/moved/planned/advisory; `--self-test` replays
the s738 ground truth). **Build detectors FROM a confirmed defect set, not from a
theory of defects** — ground truth caught 5 flaws intuition would have shipped,
including TWO self-certification layers (the lint's own fixtures, then
`dashboard/src/assets/*-paper.js` prose bundles) and the planned-vs-claimed
distinction the charter requires. (2) CODATA 2018→2022: **the drift lock beat the
author** — `neutron_beta_decay_Q_value` broke on rebuild and its own docstring had
PREDICTED that break, which is how I learned m_n was 2018-vintage; the
(ratio,m_e,m_p) triple can only move as a SET (refreshing the proton alone makes
`proton_mass_chain_within_sigma` false at 4.4σ). (3) Yang-Mills V0.2. (4) Awareness
HTML surplus = 70/186 blocks (the "~110" was the 60-entry bibliography, which lives
in refs.bib); **4 of 13 findings were against my own same-session work** — an
incomplete A1 fix that missed the §7 twin, an excision that left an unparseable
sentence, a missed second "map is the territory", and a disclosure whose guard
silently skipped the HTML while its changelog claimed "now stated". Also: the
advertised content-parity checker DOES NOT EXIST (paper-numbers.py greps each
surface against a pinned snapshot, never diffs the two), and on honesty content the
PDF edition is now LESS honest than the web edition. Related: [[project_doc_count_traps]],
[[feedback_literature_websearch]].
