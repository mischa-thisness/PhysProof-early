# Feature Landscape: Interactive Paradigm Page

**Domain:** Interactive scientific methodology explanation with live codebase data
**Researched:** 2026-04-03
**Mode:** Ecosystem research across Distill.pub, Observable, explorable explanations (Nicky Case, Bret Victor), data journalism (NYT, Guardian, The Pudding), scientific dashboards, and open science platforms

## Table Stakes

Features the audience expects from a data-driven research methodology page. Missing any of these and the page feels broken, incomplete, or dishonest.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **Live data, not static claims** | The page's thesis is "the code IS the evidence" -- static screenshots or hardcoded numbers immediately undermine the message. Every number should trace to the actual codebase | Med | Pull from KV store (sorry-db stats, validation results, contagion counts). Already have the push-dashboard pipeline |
| **Progressive disclosure / details-on-demand** | Distill.pub's top pattern for managing complexity (Hohman et al. 2020). Our World in Data does this for every chart. The Pudding never front-loads. A page explaining trust hierarchies and axiom chains MUST let readers choose their depth | Med | Expand/collapse sections, click-to-drill nodes, tooltip hover states. CSS transitions + minimal JS |
| **Clear visual hierarchy of trust levels** | The trust hierarchy (L0-L5) is the page's conceptual backbone. If the reader cannot immediately see the levels and their relationships, the paradigm explanation fails | Med | Vertical stack or layered diagram with declaration counts, color-coded by the existing theme palette (green for proved, amber for open, etc.) |
| **Source attribution on every data point** | Our World in Data's credibility rests entirely on showing where every number comes from. Open science platforms (OSF) treat source traceability as non-negotiable. If we show "504 proved theorems" the reader must be able to verify that | Low | Link counts to sorry-db, link validation results to the actual .lean files (GitHub URLs or in-page expansion) |
| **Responsive layout** | NYT, Guardian, Distill -- all mobile-first. 60%+ of casual visitors will be on phones. The Pudding explicitly designs mobile-first | Med | CSS Grid/Flexbox with breakpoints. Match existing dashboard responsive patterns |
| **Dark/light theme matching** | The dashboard already has a full dual-theme system with `light-dark()`. A paradigm page that breaks theme continuity signals "afterthought" | Low | Reuse existing `--bg`, `--text`, `--green`, `--amber` CSS custom properties from theme.js |
| **Scroll-driven narrative flow** | NYT Snow Fall (2012) established scrollytelling as the default for data-rich explanation pages. The Guardian's Firestorm, The Pudding's essays, and Distill articles all use scroll as the primary navigation mechanism. Readers expect to scroll through a story, not click through tabs | Med | Narrative text interleaved with data sections. Scroll position drives which section is active. NOT full scrollytelling with sticky graphics (see Differentiators) |
| **Accessible text-first content** | Distill.pub explicitly flagged accessibility as an open challenge for interactive articles. The page must be readable with JS disabled, screen readers must navigate the structure, color alone must not carry meaning | Med | Semantic HTML (sections, headings, ARIA labels), text labels on all visual elements, adequate contrast ratios (WCAG AA), `prefers-reduced-motion` checks |
| **Navigation integration** | The page lives at `/paradigm` within an existing multi-view dashboard. It must be reachable from main nav and maintain consistent header/footer | Low | Add route to Worker fetch handler, add nav link in shell.js |
| **Validation results table** | 20+ experiment-vs-theory comparisons exist in `Validation/*.lean`. Showing pass/fail with values, uncertainties, and references is the empirical coverage proof -- the page's strongest evidence | Med | Structured table or card grid with status indicators. Data extracted from validation files via pipeline |
| **Loading skeleton** | KV fetch takes 50-200ms. Blank page during load is unacceptable -- established by existing dashboard patterns (graph view, data view) | Low | Show structure with placeholder bars, swap in data. Same pattern already used in other views |

## Differentiators

Features that transform the page from "project status page" into something memorable -- the kind of thing people share and revisit. These are what make the paradigm explanation compelling rather than merely informative.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| **Scrollytelling trust hierarchy** | Sticky graphic showing the trust pyramid that transforms as the reader scrolls through each level's explanation. The graphic builds up layer by layer (L0: kernel, L1: Mathlib, ... L5: validation). This is The Pudding's signature technique and Distill's "making systems playful" pattern. It turns a static taxonomy into an experience | High | Sticky `position: sticky` container with scroll-triggered state changes via IntersectionObserver. Each trust level gets its own narrative section. The pyramid fills in as you scroll. Needs careful mobile adaptation -- degrades to static on small screens |
| **Contagion chain explorer** | Click a sorry'd definition and watch the "poison" spread through a mini dependency graph. This is Bret Victor's reactive document idea -- disclose the model, let the reader explore it. No existing formal verification project exposes axiom contagion visually | High | Interactive mini-graph (subset of main dependency graph). Animated traversal showing how one sorry propagates. Uses existing `.contagion-db` data. Novel -- nothing like this exists in the proof assistant world |
| **"Place your bets" prediction widget** | Before showing the actual empirical validation results, ask the reader: "How many of our 23 predictions do you think pass?" (Nicky Case's Pattern #2, NYT "You Draw It"). Creates cognitive investment -- the reveal is more impactful when you committed to a guess. Converts passive reading into active engagement | Med | Simple slider or number input, stores guess in sessionStorage, reveals actual results with delta. Light JS, no backend needed |
| **Traditions comparison table** | The six research traditions (Popper, van Fraassen, Wightman, de Bruijn, blinded analysis, bootstrap) presented as a structured comparison showing what each contributes and how PhysProof synthesizes them. Each row links to the live data proving PhysProof implements that tradition. This is the narrative backbone -- it positions the work within intellectual history | Low | Styled table with hover-to-expand cells. Each tradition gets an icon or color. The "synthesis" column shows how PhysProof combines them. Pure HTML/CSS, progressive enhancement with JS hover |
| **Empirical coverage map** | Visual showing which physics nodes connect to TestablePrediction instances and which are UNGROUNDED. Click a connected node to trace the path from axiom to experiment. Click an ungrounded node to see what would be needed. This is the "show your work" principle taken to its logical extreme | High | Uses sorry-db graph data filtered to show only empirical connections. SVG rendering. Clickable nodes with path highlighting. The most technically ambitious differentiator |
| **Axiom health dashboard with live counts** | As-of-last-session sorry count, contagion chain count, sorry'd instance count, True placeholder count. NOT just numbers -- each count expands to show the actual declarations. Transforms the integrity system from internal tooling to public accountability | Med | Card grid with counts + expand-to-list. Data from sorry-db, contagion-db, integrity check outputs. Pipeline extraction needed |
| **Inline code snippets from actual Lean files** | When explaining "what does a formally verified physics theorem look like?" -- show the actual Lean code, not a paraphrase. Bret Victor's principle: the model behind the argument must be disclosed. Syntax-highlighted, with annotations pointing out key parts | Med | Pre-rendered syntax highlighting (no heavy library needed). Show 3-5 representative examples: a proved theorem, a sorry'd theorem with documentation, a validation file |
| **Animated sorry-count sparkline** | Show the trajectory: sorrys eliminated over time (from session journals). This tells the story of progress in a way a single number cannot. Our World in Data's signature move -- time series that tell stories | Med | SVG sparkline built from session journal data (sorry counts per session). Hover shows session details. Small footprint, high narrative impact |
| **Confidence gradient** | Instead of binary "proved/not proved," show the spectrum: kernel-verified (green), Mathlib-backed (blue-green), sorry'd with strategy (amber), sorry'd with no strategy (red), contagion-poisoned (dark red). This IS the paradigm -- trust is a spectrum, not a binary | Low | Color mapping already exists in theme.js. Apply to trust hierarchy, validation results, and axiom health. Consistent visual language across all sections |

## Anti-Features

Features to explicitly NOT build. Each of these is a known trap from the interactive article space.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| **Tutorial mode / guided walkthrough** | The page explains a paradigm, not teaches Lean. Tutorials require maintained exercises, versioned examples, and ongoing support. Distill.pub noted that interactive articles take 100+ hours to author -- tutorial content multiplies this by 10x. The audience is researchers and curious outsiders, not students | Write for comprehension, not instruction. Use the traditions table and narrative to explain "what" and "why," not "how to do it yourself" |
| **Gamification (badges, points, progress bars)** | Gamification research shows it "can't make something successful if it's subpar to begin with" and risks "manipulating users rather than motivating them." A methodology explanation that awards points for reading sections signals lack of confidence in the content itself | Let the content be intrinsically compelling. The "place your bets" widget is the ONE gameful element -- it serves comprehension (prediction/reveal), not engagement metrics |
| **Full sandbox simulation** | Nicky Case's Pattern #4 (Sandbox Mode) works for systems where the reader can meaningfully explore parameter space. Lean proofs are not that -- you cannot meaningfully "play with" a proof without understanding dependent type theory. A fake sandbox that simplifies away the real system is worse than no sandbox | Show real code, real data, real proofs. The contagion chain explorer IS the closest to a sandbox -- it lets you explore a real data structure, not a simplified model |
| **Real-time / WebSocket live updates** | The data updates once per session close (`make end`). Building real-time infrastructure for data that changes every 4-8 hours is over-engineering. WebSocket connections to a Cloudflare Worker add complexity for zero user benefit | Data freshness timestamp ("Last updated: Session 141, 2026-04-03"). Readers see the data is current without expecting live updates |
| **Social sharing / commenting** | Scientific methodology pages are not social media. Comments require moderation. Share buttons add visual noise. The Hypothesis annotation layer already exists for the team's internal discussion | Link to the GitHub repo for discussion. The page URL is shareable by default |
| **Onboarding wizard / "start here" flow** | The page should be immediately comprehensible from any scroll position. Wizards gate content behind clicks and assume a single reading path. Distill.pub and The Pudding never use wizards -- they trust the reader to scroll | Each section should be self-contained enough to make sense if you land in the middle. The narrative provides context, but no section requires reading the previous one |
| **3D visualizations or WebGL** | 3D adds load time, breaks mobile, excludes screen readers, and rarely improves comprehension for non-spatial data. Trust hierarchies and dependency graphs are fundamentally 2D | SVG for all visualizations. 2D layouts with clear visual hierarchy. The graph view already uses 2D force-directed layout effectively |
| **Per-user personalization** | Distill's "Personalizing Reading" pattern works when readers have different contexts (location, demographics). Our readers don't -- they all need the same explanation of the same methodology. Personalization adds complexity for no comprehension benefit | The ONE personalization is the "place your bets" widget, which is session-local (sessionStorage). No accounts, no tracking, no cookies |
| **Animated page transitions** | Smooth route transitions between views add 200-400ms per navigation, break browser back/forward, and introduce JS complexity for cosmetic benefit. The existing dashboard uses instant route swaps | Keep instant route switching. Add CSS `scroll-behavior: smooth` for in-page navigation only |
| **Auto-playing animations** | Distill.pub found that "only a fraction of readers interact" -- and auto-playing animations penalize the majority who just want to read. Animations that run without user initiation are distracting and increase CPU usage on mobile | All animations should be scroll-triggered or click-triggered. The sparkline is static until hovered. The trust pyramid builds only as you scroll past it |
| **Editable data** | The page shows computed truth from the codebase. Editing breaks the "page IS evidence" principle | Read-only. Data changes by running the pipeline |
| **PDF export** | The page is interactive; a PDF loses the drill-down | Link to the codebase (GitHub) for archival purposes |
| **Observable Plot / heavy chart libraries** | Adds large dependency for chart types the page does not need. See STACK.md | SVG + D3 for bespoke visualizations. Plain HTML for tabular data |

## Feature Dependencies

```
Navigation integration ---------> All features (must exist first)
Dark/light theme matching ------> All visual features
Live data pipeline -------------> Validation results table
                                -> Axiom health dashboard
                                -> Sorry-count sparkline
                                -> Empirical coverage map
                                -> Trust hierarchy (live counts)

Progressive disclosure ---------> Scrollytelling trust hierarchy (builds on expand/collapse)
Trust hierarchy visualization --> Scrollytelling trust hierarchy (static version first)
Trust hierarchy visualization --> Confidence gradient (color system)

Source attribution -------------> Validation results table (links to sources)
Source attribution -------------> Axiom health dashboard (links to declarations)

Contagion chain explorer -------> Axiom health dashboard (shares data pipeline)
Empirical coverage map ---------> Validation results table (shares data pipeline)

"Place your bets" widget -------> Validation results table (reveal uses same data)

Narrative thread ---------------> Traditions comparison table (embedded in narrative)
Scrollama integration ----------> Scrollytelling trust hierarchy (drives transitions)
```

## MVP Recommendation

**Phase 1: The story that proves itself** (table stakes + 2 high-impact differentiators)

Prioritize:
1. **Navigation + theme matching + loading skeleton** -- get the page existing and consistent (Low)
2. **Scroll-driven narrative with traditions table** -- the "what is this?" explanation (Low-Med)
3. **Trust hierarchy visualization (static)** -- L0-L5 with live declaration counts (Med)
4. **Validation results table** -- the empirical evidence, the page's strongest section (Med)
5. **Source attribution** -- every number links to its source (Low)
6. **Progressive disclosure** -- expand/collapse on all data sections (Med)
7. **Confidence gradient** -- consistent color language across all sections (Low)

**Phase 2: The memorable interactions** (differentiators that build on Phase 1 data)

8. **Axiom health dashboard** -- contagion counts, sorry status, True placeholders (Med)
9. **"Place your bets" prediction widget** -- before validation results reveal (Med)
10. **Animated sorry-count sparkline** -- progress over time (Med)
11. **Inline Lean code snippets** -- real code, annotated (Med)

**Phase 3: The flagship experiences** (high complexity, high impact)

12. **Scrollytelling trust hierarchy** -- sticky pyramid that builds as you scroll (High)
13. **Contagion chain explorer** -- interactive axiom poison visualization (High)
14. **Empirical coverage map** -- clickable axiom-to-experiment paths (High)

**Defer indefinitely:** Tutorial mode, gamification, 3D, real-time updates, personalization, sandbox simulation, PDF export.

### Phase ordering rationale

- Phase 1 establishes the page as a credible, data-backed explanation. It is the page that can ship and be useful on its own.
- Phase 2 adds engagement and depth. Axiom health uses existing contagion-db. The prediction widget uses the same validation data from Phase 1. Code snippets are a data problem, not a rendering problem.
- Phase 3 requires the most JS complexity. The scrollytelling trust hierarchy upgrades the static version from Phase 1. The contagion explorer depends on Phase 2 establishing the visual language for sorry/contagion status. The coverage map depends on both the validation data pipeline and the graph rendering patterns.
- The "place your bets" widget in Phase 2 depends on the validation table from Phase 1 being solid enough to serve as the "reveal."

## Sources

- [Communicating with Interactive Articles](https://distill.pub/2020/communicating-with-interactive-articles/) -- Hohman, Conlen, Heer, Chau (Distill 2020). Taxonomy of 5 interactive affordances: connecting people and data, making systems playful, prompting self-reflection, personalizing reading, reducing cognitive load.
- [Explorable Explanations: 4 More Design Patterns](https://blog.ncase.me/explorable-explanations-4-more-design-patterns/) -- Nicky Case. Puzzle It Out, Place Your Bets, Role Play, Sandbox Mode patterns.
- [Explorable Explanations](https://worrydream.com/ExplorableExplanations/) -- Bret Victor. Reactive documents, disclosing models, active reading.
- [Ten Brighter Ideas](https://worrydream.com/TenBrighterIdeas/) -- Bret Victor. Prototype reactive document with Tangle.js.
- [The Pudding process guides](https://pudding.cool/process/how-to-make-dope-shit-part-2/) -- Visual essay design: data-first, chart-over-text, mobile-first.
- [How to implement scrollytelling](https://pudding.cool/process/how-to-implement-scrollytelling/) -- Technical comparison of 6 scrollytelling libraries (Scrollama.js recommended).
- [Observable Notebooks](https://observablehq.com/documentation/notebooks/) -- Reactive cells, dependency graphs, interactive inputs.
- [Our World in Data](https://ourworldindata.org/) -- Gold standard for source attribution and methodology transparency.
- [Progressive Disclosure](https://www.nngroup.com/articles/progressive-disclosure/) -- Nielsen Norman Group. Foundational UX pattern for managing complexity.
- [EU Scrollytelling Guide](https://data.europa.eu/apps/data-visualisation-guide/scrollytelling-introduction) -- Sticky graphics, waypoints, best practices.
- [Complete Scrollytelling Guide 2025](https://ui-deploy.com/blog/complete-scrollytelling-guide-how-to-create-interactive-web-narratives-2025) -- 400% higher engagement than static content.
- [LeanDepViz](https://github.com/cameronfreer/LeanDepViz) -- Lean dependency visualization with sorry/axiom metadata.
- [Research Transparency Index](https://www.sciencedirect.com/science/article/pii/S1048984324000389) -- Academic framework for research transparency stages.
- [Interactive Dashboards for Evidence Syntheses](https://pmc.ncbi.nlm.nih.gov/articles/PMC12224945/) -- Perdue 2025, Cochrane.
