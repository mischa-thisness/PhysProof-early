# Session 922 followup — give the collections names

**Author: Codex. Investigation: `design-overhaul-2026-10-07`.** The owner's
five browser comments led to a second design pass: outlined navigation, a
single Search button, four labeled metric groups, a logo matched to the full
identity text, and a Papers page that exposes its collections and reading aids.
This is an additive followup to the original session journal.

Search opens the existing declaration/file/route palette. Tab stays inside
the dialog and dismissal returns focus to the invoking control, including
when polling has replaced the header in the meantime. Section shortcuts
scroll to and focus the destination; their fragments survive page reloads.

Proof & evidence, Physics, Integrity, and Research record are separate
panels. Color supplements their labels and borders. Metric values, meanings,
tooltips and drilldowns retain their original data sources. Full desktop
metrics remain visible; phone and tablet have an explicit disclosure whose
expanded contents scroll within a bounded area. The first tablet rendering
was too tall at 600px, and that measurement prompted this correction.

The existing catalog supplies eight distinct milestone proof stories and
six reading tools: paper manifests, glossary, Proof Atlas, CHSH, Quantum
Darwinism, and the spectral-gap explainer. The Wheeler essay already has a
place in First-person essays, so it is not repeated in Proof stories.
Collection counts derive from their arrays. No paper or Lean statement is
edited by this work.

The local bundle and emitted-JavaScript validation pass. Header regression
checks preserve the live-data semantics. Browser checks exercise both themes,
Papers/Live/Progress/Roadmap, widths 320–1440, short landscape, Search,
section links, reload, logo geometry, and expanded metric disclosure. Exact
receipts live in `META/design-overhaul-2026-10-07/papers-review/`.
Publication receives its own receipt; a local check is not a deployment claim.

The shared checkout briefly contained an incomplete Atlas edit from another
chat. An independent shell preview allowed the design review to continue;
the complete build subsequently passed. Other agents' files were preserved.
The pre-existing optional D3 fallback smoke warning remains. These checks do
not constitute complete assistive-technology testing or mathematical review.

## In plain language

Consistent shelf labels still need separate shelves.
The revision gives a reader both an index and useful divisions, while leaving
the research itself available for inspection. The analogy describes navigation,
not the truth of the papers.

Analogy confidence: 97/100

Reference: [W3C WAI modal dialog pattern](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/),
consulted for keyboard containment and focus return. Heartbeat 704 records the
changed design judgment. Further refinements should follow observed reading
friction, as these did.
