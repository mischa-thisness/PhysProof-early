# PhysProof observatory design

The interface should make a large research record easy to inspect, read, and
question. Its visual identity combines warm paper, deep green ink, restrained
teal interaction, and an editorial reading hierarchy.

## Shared sources

- src/styles/theme.js: colors, semantic evidence states, type scale, radii,
  control sizes, shadows, and motion.
- src/styles/typography.js: self-hosted font declarations and the common
  preload. Source Sans 3 is licensed in LICENSES/SourceSans3-OFL.txt.
- src/styles/design-system.js: shared foundations and the app, Atlas, and
  satellite presentation contracts.
- src/styles/responsive.js: the phone/tablet/desktop tiers and scroll
  containers. The design-system sheet also sets rules at these breakpoints
  and, loading later, wins ties.
- src/html/shell.js: assembles the SPA stylesheets in cascade order, so a later
  sheet wins at equal specificity: theme, base, animations, graph, components,
  paper, Lean refs; then responsive; then the session-continuity,
  surface-refresh, physics-metrics and analytics sheets; then the
  #pp-design-system contract (foundation, app design).
  Progress and Roadmap insert their CSS at run time just before that contract.
  Two styles come later still: the annotation panel's style in the page body
  and the glossary popup's style, installed at run time.
- src/lib/satellite-chrome.js: applies the same fonts, palette, masthead,
  controls, and reading profile to registered standalone pages.

Keep authored diagrams, equations, syntax tokens, chart geometry, and
scientific color encodings local to their renderer. Interface consistency
must not change what an illustration or evidence status means.

## Typography

| Role | Family | Application |
|---|---|---|
| Interface | Source Sans 3 | Navigation, labels, controls, working prose, metadata |
| Editorial | Crimson Pro | Identity, page titles, paper titles, long-form readers |
| Technical | JetBrains Mono | Lean source, theorem identifiers, numeric evidence |

Use the --font-ui, --font-reading, and --font-mono variables. Do not add
another font CDN or a near-duplicate local font name. The variable sans and
serif faces cover their declared weight ranges; monospace has 400/600/700.

Body UI text starts at 15px. Reading prose is 19px with generous leading.
Dense metadata uses 12–13px; short uppercase labels can use 11px. Text inside
an authored SVG follows its coordinate system rather than a global font-size
override. KaTeX keeps its own mathematical faces.

## Color and surfaces

Both themes use the same hierarchy: page ground, quiet surface, inset
surface, and raised surface. Teal means interaction or selection. Green,
amber, red, blue, and purple retain their evidence meanings and accompany
words or marks; they are not interchangeable decorative accents.

Text needs 4.5:1 contrast in both themes, the 11px feed event labels and
the footer included. Where an evidence hue is too light as text in one theme,
the label takes a darker (light theme) or lighter (dark theme) value of the
same hue, set on .event-type in src/styles/design-system.js; icons and row
borders keep the theme.js value.

Use borders and spacing before shadows. Controls use the small radius,
cards the medium radius, dialogs the large radius. Pills are for statuses,
not every piece of navigation. The graph retains categorical phase hues
while its large backgrounds and proven nodes stay quiet. Persistent glow
is limited to selected or active nodes.

The Atlas canvas retains its dark galaxy and blueprint stages. Those
data-visualization palettes have their own contrast and semantic constraints.
Its navigation and inspector use the shared interface system.

Atlas opens as a map with a region index, a descriptive title, search, and
visible zoom/fit controls. **Explore** browses regions and guided journeys;
**Read** opens the companion chapters; **View** contains layout, palette,
identifiers, the colour key, history, and the optional technical drawing.
The selected region, file, or statement supplies the map and browser titles.
Region counts come from the loaded atlas. The drafting frame, revisions,
callouts, and full legend remain available in Technical drawing.

Camera framing reserves the visible explorer and inspector, including the
phone's bottom sheet. Region browsing closes the explorer on compact screens.
Search has keyboard options and an explicit empty state; Tab follows native
controls, while comma/period cycle labelled statements on the map.

The map rests when still. Ambient animation is opt-in and reduced motion is
respected. Picking is invalidated by geometry changes, independently of colour
and hover. Label candidates use world-space buckets at each fixed layout and
a full scan during the layout morph. Text metrics are cached and refreshed
after fonts load. Keep those invalidation rules explicit when adding effects.

## Layout and interactions

The masthead places Progress latest between the brand/alffa mark and primary
navigation. It combines the latest recorded Pulse and session outcome, with a
recorded timestamp and visible evidence warnings; its accessible name retains
the full account, snapshot time and proof-review status. A recent event does not
renew an older review. Phone keeps five navigation destinations: Graph, Activity, Journal, Papers and More.

The full-width evidence strip occupies at most two metric lines when collapsed.
Lower-priority metrics hide as space narrows; short landscape uses one line.
**All stats** opens a bounded, scrolling popover without growing the header. The
complete set remains available in four labelled groups: Proof & evidence,
Structure & resources, Integrity, and Research record.

At 599px and below, bottom navigation and a single-column reading layout
apply. At 600–1023px, tablet navigation and the Live segmented control apply.
At 1024px and above, inspectors and the Live research columns can share the
screen. Short landscape viewports retain the compact header rules.

#content is the one scrolling container on phone and tablet. Desktop panels
retain min-height: 0 so scrollable content can shrink inside the workspace.
Dialogs and drawers contain their own scrolling.

Live starts with full-width telemetry above two frames: Research journal and
Recorded activity. The journal has about 60% of desktop width and contains
session stories, their reflections and a collapsed Current context & open
questions disclosure. Activity keeps its own filtering and scroll. At compact
widths, Journal and Activity are two subviews, with Journal shown by default.
Legacy Heartbeats links open the reflection within Journal. Four instruments show observed Lean builds, CPU,
available RAM and drive I/O, with time-scaled history and a details disclosure.
The retained history is the latest 60 observations: show the actual window and
missing-data gaps, never a fabricated fixed duration. Stale observations remain
historical, and compiler activity does not establish a completed build. Drive
capacity describes the project's filesystem and appears only when an adopted
collector supplies it; host-wide I/O does not imply capacity. Responsive layouts
compress secondary notes and charts to keep the research frames usable.

The standalone Pulse banner, default session/investigation toolbar, reader-focus
button, journal focus buttons and Live Art Gallery buttons are removed. Existing
session/investigation/reader links retain their context and a **Show all
activity** reset. Inline authored artwork and RSS remain available; the Graph
gallery remains a separate entry point. Sources and full journal retains every
original account, its author, evidence, artwork and dated follow-ups. Editorial
explanations carry their own authorship, timestamp, scope and limitations; they
do not replace original records or count as verification receipts. Conflicts
and missing evidence stay explicit. Session and investigation selection also
scopes the explanations; reflections without an investigation are labelled as
session context. Unassigned reflections remain separately accessible in the
unfiltered journal.

Expanding context stays within the journal scroller, leaving both desktop
frames at full height. Stable session IDs and disclosure keys preserve open
sources, scroll position and focus when polls or lazy journal requests finish.
Heartbeat-only sessions join the inventory after the feed loads. Cold failures
show a retry; stale cached reflections stay readable with a failed-refresh
notice. A late response must never restore an earlier selection.

The primary navigation has outlined controls. Search is one button opening the
shared declaration/file/route palette, with trapped keyboard focus and return
to its trigger on dismissal. The palette input is the combobox and names the
selected result as its aria-activedescendant. Explore and the phone More sheet
are disclosures, not menus: each section is a group named by its label. The
logo scales with the full identity text block.

One Escape closes one layer, the one opened last (the palette included),
whatever the DOM order. Focus returns to the trigger, or into the dialog left
open when the trigger lies outside it. Rebuilding the header, the evidence
strip or the footer (data refreshes, back/forward navigation, tier changes)
keeps keyboard focus where it was, and the All stats disclosure stays open.
The evidence strip is a labelled group, not a live region, so refreshes are not
announced. The alffa mark, the Strachey “···” and the footer
Wheeler quote are keyboard buttons with aria-expanded; Escape closes the
Strachey quote. The artwork gallery is a modal dialog: focus moves in, Tab
wraps inside it, and Escape returns focus to the control that opened it.

Papers has collection shortcuts, companion and pillar papers, first-person
essays, milestone proof stories, and reading tools. Counts and descriptions
derive from the shared navigation catalogs; a story already in the essay
collection is not repeated. Section anchors survive reload and receive focus.

Graph and compact List share labelled Group/Color selects, search and a count
from the same lens inventory and matching predicates. Options discloses
secondary filters and overlays; its button exposes aria-expanded, and toggles
expose aria-pressed. Search and all active filters combine: unmatched SVG cards
fade and unmatched List rows are omitted. Reset filters preserves grouping and
overlays; filter/search state survives shared URLs. Graph-only options hide in
compact List mode. The empty inspector keeps Surprise Me and curated paths in
a vertical layout without the fox/hedgehog graphic or decorative Stickbug button.

Route links expose aria-current where appropriate. Keyboard focus uses a
visible teal outline.
Reduced-motion preferences shorten transitions and stop decorative animation.
Touch controls use the existing 44px tier rules. Disabled, missing, stale,
failed, and unknown evidence remain separate states. The document dialogs
(CLAUDE.md, README, Claude.Nature) say when a load failed and retry when
reopened.

Paper readers use the shared screen typography and colors while keeping
their print rules. Light-authored figures remain on light plates in dark
reading mode. Pages with dedicated narrative navigation retain it while
adopting the common tokens and font assets.

## Verification

Run `node scripts/validate-dashboard-js.js` (the source gate; no build
needed), build, then run the existing smoke, header-metric, Progress, Roadmap,
and Live continuity checks. Inspect actual screenshots; a successful build
does not establish a usable layout.

`node tests/graph-controls-audit.mjs --integrated` checks shared filter/search
semantics and control wiring; `node tests/graph-permalink.mjs` checks navigation
and permalink behavior. Keep both SVG and compact List in responsive reviews.

    node tests/design-system-browser.mjs --url URL --all

This checks every registered route in both themes at phone and desktop
widths, plus narrow, tablet, and landscape shell cases. It checks font loading,
body typography, overflow, header/content budget, semantic text contrast,
page errors, palette keyboard operation, graph selection state, phone
navigation, and reduced motion. It saves a JSON report and screenshots under
/tmp/physproof-design-audit.

That test deliberately blocks optional third-party CDN resources so the
self-hosted interface remains testable without them. It does not certify
KaTeX, D3, WebGL rendering, all assistive technologies, or mathematical
correctness. The separate smoke and Atlas suites retain those narrower
integration checks. Use tests/dashboard-mobile-audit.js for detailed
touch-target, content-vitality, scrolling, and short-viewport diagnostics.

`node tests/spa-a11y-browser.mjs` checks the contrast rule in both themes and
the Escape, focus, Tab-order and role rules above.
`node tests/spa-header-browser.mjs` checks that header re-renders bind no extra
listeners and that the artwork gallery works from the keyboard. Both build the
SPA from source and serve it by request interception, so they need no build,
Worker or port. The contrast check reads the default Cognition lens; under the
All lens base.js still dims the figure label and raw build rows with opacity,
below 4.5:1.

For Atlas, run `node tests/atlas-render.mjs --require-gl` against the current
generated atlas. `--workspace-only` checks navigation, responsiveness, idle
rendering, picking reuse, camera reload, and fallback without the longer book
and evidence exercises. `tests/atlas-spatial.mjs` compares candidate buckets
against a brute-force oracle; `tests/atlas-camera.mjs` checks drag displacement
and inertia. Headless SwiftShader timings are diagnostic, not hardware FPS.
`tests/atlas-state.mjs` checks immediate camera saving and silent history restore.

For the dashboard node graph, run `node tests/node-graph-performance.cjs`.
It uses the actual SPA with local data and exercises selection, filters,
keyboard navigation, scrolling, all layout lenses, reduced motion, route
cleanup, and phone pinch gestures. `--state FILE --intel FILE` pins the input
snapshot; `--html FILE --measure-only` measures an older saved shell against
that same input. Timings include layout under 4× CPU throttling and are local
diagnostics, not a device FPS promise.

The graph keeps its SVG and touch viewport when selection, filters, or motion
change. A disposable index binds the current cards and edges; only changed
attributes are written. Distant card groups are omitted from layout/painting
with one viewport of overscan, while the explicit viewBox retains scroll
extent. All nodes remain indexed for search and arrow navigation; keyboard
targets are revealed before focus scrolls to them. Accessible position and
set-size attributes describe the complete node list. Scroll and touch work
are coalesced per animation frame. Rebuilds and route changes dispose the
index, observers, scroll listeners, and spinner timers.

Motion off stops both CSS animation and the SMIL timeline. Reduced motion
and hidden tabs take precedence over the saved motion preference. With motion
enabled, offscreen card and edge CSS animation pauses until visible again.

Deferred card styling (session 924 continuation): filter opacity, pointer
behavior, and selection opacity are stored on each card record. Culled cards
receive no visual style writes until they are shown. Both scroll culling and
keyboard reveal flush the latest state before clearing `display:none`.
`aria-selected` stays current independently of rendering. The browser regression
suite checks zero hidden filter writes, filter state on keyboard reveal, and
cleared filters on cards revealed by scrolling. Hiding SVG cards alone is not
sufficient: changing their styles can still invalidate the parent's layout.
