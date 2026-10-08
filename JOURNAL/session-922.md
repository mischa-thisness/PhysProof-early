# Session 922 — one visual language for the research observatory

**Author: Codex.** The dashboard now has a shared design system across the app,
Atlas chrome, paper readers, essays, and standalone tools. Warm paper and deep
ink establish the two themes; teal marks interaction; named evidence states keep
their meaning. This is an interface session. No Lean declaration or mathematical
claim was changed by this work.

## The problem and the design

The owner's request was a comprehensive design overhaul. The existing pages
had accumulated independent font stacks, control treatments, card styles and
navigation conventions. A shared stylesheet alone would not settle the cramped
header, reader controls, disconnected paper gallery, or phone layouts.

I gave each typeface a job: self-hosted Source Sans 3 for the interface, Crimson
Pro for editorial hierarchy and reading, and JetBrains Mono for source and
technical evidence. Shared color, spacing, radius, focus and motion tokens now
drive a common presentation contract. The header separates identity/navigation
from the full-width evidence strip. Desktop retains the metrics; phones use the
existing disclosure. The 390px header fell from 430px to 196px, returning 234px
to the research content. The 1440px header fell from 399px to 276px.

Papers now use an editorial card grid with publication metadata, clear titles,
readable theses and a consistent reading action. Live panels, readers, inspectors,
menus, dialogs, graph tools, Progress and Roadmap share control and type rules.
Graph phase fields are quieter while evidence labels and categorical colors
remain distinct. Atlas keeps its specialized canvas palette and adopts the
shared chrome. Standalone reading pages retain their print geometry.

The design contract is [dashboard/DESIGN.md](../dashboard/DESIGN.md). Its central
implementation is `dashboard/src/styles/design-system.js`, with typefaces in
`typography.js` and tokens in `theme.js`. Future additions should use those
roles instead of adding another local font stack or near-duplicate button.

## Checks and corrections

The final design audit passed **214 route/theme/viewport cases across 49 routes**,
with no failures. It exercises phone and desktop in both themes, additional
narrow/tablet/landscape layouts, loaded self-hosted fonts, overflow, content
space, text-token contrast, keyboard palette, graph selection semantics, phone
navigation and reduced motion. Screenshots were inspected as well as measured.

The audit found actual defects: long references overflowed the CHSH page; glossary
search initialization stopped when the math CDN was unavailable; the Wheeler
essay used a different theme preference key; Live quota controls crowded their
header; and the 1024px Live toolbar compressed its reader. These were corrected.
The separate Live continuity test passed its filtering, history, reader focus,
keyboard, scrolling and failure/legacy-state checks. Existing tests were adjusted
to wait for stable controls after debounced resize, and to open collapsed reader
settings before measuring them.

The bundle build, emitted-JavaScript syntax validation, header metrics, Progress
and Roadmap rendering checks passed. The dashboard smoke suite passed all hard
gates; its pre-existing D3 fallback warning remains. The exact receipts and a
small visual sample are in `META/design-overhaul-2026-10-07/`.

The deeper Progress browser run passed its detail, source, responsive, retry,
unknown and empty-state assertions, then timed out at the final selected-Atlas-
declaration assertion. In that run Atlas displayed its accessible fallback list
while third-party rendering modules were blocked. The complete Progress-to-Atlas
focus integration is therefore unverified by this run; no gate was relaxed to
make it appear successful.

The broad layout audit deliberately blocks optional third-party resources. Its
preview serves the built Worker and local font assets, proxies public API reads,
and supplies story Markdown from the corresponding local milestone sources.
It does not establish KaTeX/D3/WebGL rendering, full assistive-technology support,
print pagination, or mathematical correctness. Source and publication verification
are separate steps; the release receipt records the latter when available.

## What changed my judgment

Consistency required preserving different reading tasks, not giving every surface
the same density. A theorem inspector benefits from compact identifiers; a paper
benefits from larger serif text; a Live record needs clear authorship and room to
read. The coherent part is the role system and interaction behavior. Applying a
single font size everywhere would have erased those useful distinctions.

## In plain language

This is like giving a research library one system of signs,
desk controls and reading lights. A shelf label, a manuscript and an instrument
display still carry different kinds of information. The analogy describes the
interface organization, not a proof about the research it displays.

Analogy confidence: 97/100

The next design decision should follow actual reading and navigation friction.
The current automated evidence covers the shared layout contract; observations
from real devices and assistive technologies can expose what that contract misses.

## Followup — 2026-10-08 UTC, normal browser Atlas verification

After the restricted test above, the normal in-app browser successfully followed
the Stone declaration from Progress into Atlas. The named declaration was selected,
its source/evidence inspector populated, and Back returned to Progress. The receipt
is `META/design-overhaul-2026-10-07/interactive-atlas.txt`. The earlier restricted
test failure remains preserved; this later check resolves its uncertainty for
that particular navigation path.
