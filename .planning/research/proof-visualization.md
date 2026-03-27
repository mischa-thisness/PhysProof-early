# Research: Proof Visualization and Interactive Theorem Explorers

**Domain:** Interactive proof exploration, formal proof visualization, theorem-data bridging
**Researched:** 2026-03-26
**Overall confidence:** HIGH (tools are mature, well-documented, actively maintained)
**Context:** PhysProof dashboard is a Cloudflare Worker at physproof.thisness.us; all rendering is server-side HTML generation + client-side JS. No build toolchain in the browser. KaTeX already loaded.

---

## Executive Summary

The Lean4 proof visualization ecosystem has **six** relevant tools, each solving a different slice of the problem. None of them is a drop-in solution for PhysProof's specific need (formal proofs connected to experimental data, served from a Cloudflare Worker), but together they provide a clear map of UX patterns to adopt and pitfalls to avoid.

**The key insight:** The best proof explorers (Alectryon, Verso, leanblueprint) all use the same core pattern: **pre-compute proof states at build time, serve static HTML with progressive disclosure via CSS/JS toggles.** This is perfectly compatible with the Cloudflare Worker architecture. The interactive-at-runtime tools (ProofWidgets4, lean4web, Paperproof) require a live Lean server and are unsuitable for embedding in a Worker context.

**Recommendation for PhysProof:** Build an Alectryon-inspired proof state renderer that operates on pre-computed JSON (generated during `make session` or `make end`), rendered as inline HTML within the existing Cloudflare Worker. Use the leanblueprint color-coding pattern for dependency status. Use D3.js (already proven in the existing graph view) for interactive dependency exploration. Use KaTeX (already loaded in the dashboard) for LaTeX rendering of mathematical statements. Do NOT try to embed a live Lean server or WASM runtime.

---

## Tool-by-Tool Analysis

### 1. Alectryon

**What it is:** A Python library that processes Coq and Lean 4 proof scripts, captures the prover's output at each tactic step, and generates interactive HTML where each input sentence is a button that reveals the corresponding proof state.

**How it works:**
1. Runs the proof assistant (via LeanInk for Lean 4) on the source code
2. Records goals, hypotheses, and messages at each step
3. Generates self-contained HTML with inline CSS
4. Proof states are pre-computed -- browsing is instant (no prover needed at render time)

**UX patterns (HIGH confidence -- verified via official docs and demos):**
- **Progressive disclosure:** Proof states are folded by default. Click/hover a tactic line to reveal the goal state at that point. This is the single most important UX pattern for proof visualization.
- **Side-by-side layout:** Code on the left, goals/messages on the right -- mimics the IDE experience.
- **Sentence-level granularity:** Each tactic application is independently toggleable.
- **Marker references:** `mref` and `mquote` allow prose to link directly to specific hypotheses or goals within a proof, enabling "click this word to see the relevant proof state."
- **No runtime dependency:** All proof states are baked into the HTML at build time.

**CSS/HTML structure:**
- `.alectryon-io` blocks contain interleaved input/output fragments
- `.goal-separator` divides hypotheses from conclusions
- Output toggling is pure CSS (`:checked` pseudo-class on hidden checkboxes) -- no JavaScript required for basic interactivity
- Pygments CSS classes for syntax highlighting (short-form by default)

**Cloudflare Worker compatibility:** EXCELLENT. Alectryon's output is static HTML+CSS. The build step (running Lean) happens offline. The Worker just serves the pre-generated HTML. The only question is whether to embed full Alectryon HTML or extract the JSON and re-render in the Worker's template.

**Limitations:**
- LeanInk (the Lean 4 driver) is **archived as of August 2024** and no longer maintained. The official Alectryon does not support Lean 4 directly -- you need the Kha fork.
- Sequential file analysis only -- no concurrent processing.
- Requires matching Lake configuration for multi-file analysis.
- The archived status of LeanInk means long-term Lean 4 support is uncertain.

**What to steal:**
- The progressive-disclosure-via-CSS pattern (no JS needed for basic toggle)
- The sentence-level proof state capture concept
- The pre-compute-everything-at-build-time architecture

**Sources:**
- [Alectryon GitHub](https://github.com/cpitclaudel/alectryon)
- [Alectryon SLE 2020 Talk/Demo](https://cpitclaudel.github.io/alectryon-sle2020-talk/)
- [Kha's Lean 4 Fork](https://github.com/Kha/alectryon)
- [PLV@MIT Blog Post](https://plv.csail.mit.edu/blog/alectryon.html)

---

### 2. LeanInk

**What it is:** A command-line tool that analyzes Lean 4 source code and produces annotated JSON in Alectryon's fragment format, enabling Alectryon to render Lean 4 proofs.

**How it works:**
1. Takes a `.lean` file as input
2. Runs the Lean elaborator to extract type information, proof states, and semantic tokens
3. Outputs `.lean.leanInk` JSON file in Alectryon's fragment format
4. Alectryon consumes this JSON to generate interactive HTML

**Current status: ARCHIVED (August 2024).** The repository is read-only. This is a significant limitation.

**Experimental features (never stabilized):**
- `--x-enable-semantic-token`: extracts SemanticToken types for each token
- Type info extraction for hover tooltips
- Docstring extraction

**Cloudflare Worker compatibility:** N/A -- LeanInk is a build-time tool, not a runtime component. Its output (JSON) could be consumed by the Worker.

**Limitations:**
- Archived, no longer maintained
- Never reached stable integration with mainline Alectryon
- Sequential processing only
- Requires exact toolchain match with the project

**Verdict:** LeanInk's approach (extract proof states to JSON) is the RIGHT architecture for PhysProof, but the tool itself is dead. **Build a custom equivalent** using `lake env lean --run` with a metaprogram that extracts proof states, or use Verso's approach instead.

**Sources:**
- [LeanInk GitHub](https://github.com/leanprover/LeanInk)
- [LeanInk Releases](https://github.com/leanprover/LeanInk/releases)

---

### 3. Lean4 Blueprint (leanblueprint)

**What it is:** A plasTeX plugin that converts LaTeX "blueprints" (human-readable proof outlines annotated with Lean references) into interactive HTML with auto-generated dependency graphs showing formalization progress.

**How it works:**
1. Author writes LaTeX with special macros: `\lean{declaration}`, `\leanok`, `\uses{labels}`
2. plasTeX compiles to HTML with clickable dependency graphs
3. Dependency graph is auto-generated from `\uses{}` annotations
4. Color-coding reflects formalization status
5. Clicking a node reveals: LaTeX statement, human proof, links to Lean source, API docs

**Dependency graph color-coding (HIGH confidence -- verified via Terry Tao's PFR blog post and official docs):**

| State | Color | Meaning |
|-------|-------|---------|
| Not Ready | Orange/White | Prerequisites incomplete |
| Can State | Blue | Ready to state in Lean |
| Stated | Green border | Statement formalized |
| Can Prove | Light Blue | All prerequisites formalized, ready for proof |
| Proved | Light Green | Proof complete in Lean |
| Fully Proved | Dark Green | Complete, including all transitive deps |
| Defined | Light Green | Definition complete |
| Mathlib | Dark Green | Merged upstream into Mathlib |

**UX patterns worth stealing:**
- **Color-coded progress tracking** on dependency graph nodes -- directly maps to PhysProof's existing sorry-db status system
- **Click-to-expand** revealing: mathematical statement (LaTeX), human-readable proof, Lean source link, API documentation
- **Asynchronous contribution** model -- contributors can identify what's ready to tackle without understanding the whole project
- **Dual-view** (dependency graph + detailed node view) is the same pattern PhysProof already uses

**Cloudflare Worker compatibility:** PARTIAL. The dependency graph rendering (typically using graphviz/d3) could be adapted. The LaTeX rendering uses MathJax/KaTeX. The main challenge is that leanblueprint expects a static site generation pipeline, not a Worker. But the DATA (node states, dependencies, mathematical content) could be stored in KV and rendered by the Worker.

**What to steal:**
- The 8-state color-coding system for formalization progress
- The "click node to see mathematical statement + proof outline + Lean link" interaction
- The `\uses{}` dependency annotation pattern (PhysProof already has `blocked_by` in sorry-db)
- The simultaneous PDF + HTML output concept

**Sources:**
- [leanblueprint GitHub](https://github.com/PatrickMassot/leanblueprint)
- [Terry Tao's PFR Blueprint Tour](https://terrytao.wordpress.com/2023/11/18/formalizing-the-proof-of-pfr-in-lean4-using-blueprint-a-short-tour/)
- [PFR Blueprint Site](https://teorth.github.io/pfr/)

---

### 4. ProofWidgets4

**What it is:** A Lean 4 library for creating interactive visualizations that render in the Lean infoview (the side panel in VSCode showing proof state). Built on React.

**How it works:**
1. Lean code uses JSX-like syntax to define widget components
2. Components render in the infoview alongside proof states
3. Widgets can communicate with the Lean server (metaprogramming access)
4. Includes integrations with Penrose (declarative diagramming) and Recharts (charting)

**Key components:**
- HTML/JSX display components for styled content within proofs
- Custom expression displays ("delaborating" into interactive HTML)
- Multi-stage interaction widgets (proving loops with user interactions)
- Penrose diagram generation from mathematical objects
- Recharts-based function plotting with animation

**Cloudflare Worker compatibility:** POOR. ProofWidgets4 is designed to run inside the Lean infoview with a live Lean server. The React components require the Lean server for data. There is no HTML export pathway.

**What to steal:**
- The CONCEPT of visualizing mathematical objects (e.g., rendering a spectral measure as a diagram, showing a Hilbert space decomposition visually)
- Penrose integration pattern: describe what you want to visualize declaratively, let the system lay it out
- The idea that proof steps can have custom visual representations beyond text

**Limitations:**
- Requires live Lean server
- No standalone HTML export
- React dependency
- Only works within VSCode infoview

**Verdict:** Do not try to embed ProofWidgets4 in the dashboard. Instead, steal the IDEA of mathematical object visualization and implement it with D3.js/SVG in the Worker.

**Sources:**
- [ProofWidgets4 GitHub](https://github.com/leanprover-community/ProofWidgets4)
- [Lean Widgets Documentation](https://lean-lang.org/examples/1900-1-1-widgets/)
- [Nawrocki Paper: Extensible User Interface for Lean 4](https://voidma.in/assets/papers/23nawrocki_extensible_user_interface_lean_4.pdf)

---

### 5. Verso

**What it is:** The official Lean documentation authoring tool, built on Lean libraries. Used to generate the Lean Language Reference itself. Successor to the Alectryon approach for Lean 4.

**How it works:**
1. Authors write Markdown-like documents with Lean code blocks
2. Verso type-checks all example code at build time
3. Generates rich HTML with: hovers, clickable go-to-definition links, search, rendered intermediate proof states
4. Proof state display is inspired by Alectryon but built natively in Lean

**Key differentiators from Alectryon:**
- Built in Lean itself (not Python)
- Full access to Lean's metaprogramming API for custom extensions
- Supports multiple document genres (textbook, API docs, blog, paper)
- Cross-document semantic references
- Actively maintained by the Lean FRO (this is the FUTURE of Lean documentation)

**HTML output features:**
- Inline proof states (hover to see goals at each tactic step)
- Clickable "go to definition" links
- Search functionality
- Semantic syntax highlighting (via Lean's parser, not regex)
- Cross-document references

**Cloudflare Worker compatibility:** GOOD for pre-generated content. Verso generates static HTML that could be served by a Worker. The build step requires Lean, but the output is plain HTML+CSS+JS.

**Current status:** Actively developed, used for the Lean Language Reference. API is stabilizing but still changing rapidly.

**What to steal:**
- The "all example code is type-checked" principle -- every code snippet in PhysProof's data verifier should be verified
- The hover-to-see-proof-state interaction pattern
- The cross-document semantic linking (e.g., clicking a theorem name in one page jumps to its definition)
- The search functionality

**Limitations:**
- Requires Lean as a build dependency
- Rapidly changing API
- Documentation is thin (the tool is still young)

**Sources:**
- [Verso GitHub](https://github.com/leanprover/verso)
- [Lean Language Reference (built with Verso)](https://lean-lang.org/doc/reference/latest/)

---

### 6. Paperproof

**What it is:** A VSCode extension that visualizes Lean 4 tactic proofs as Gentzen-style proof trees, where hypotheses flow down and goals flow up, meeting in the middle.

**How it works:**
1. Inspects how hypotheses and goals change throughout a proof
2. Displays history as a visual tree
3. Green nodes = hypotheses, red nodes = goals, dashed transparent nodes = tactics
4. Variable scopes shown as darkening backgrounds
5. Read the proof "toward the middle" -- hypotheses top-down, goals bottom-up

**UX patterns worth stealing:**
- **Color-coded node types** (hypothesis = green, goal = red, tactic = dashed) -- simple, instantly readable
- **Scope visualization** via background darkening -- shows where variables are in scope
- **Bidirectional reading** -- hypotheses flow down, goals flow up, meeting at the proven point
- **Hypothesis history** -- shows what hypothesis originated from what, not just the current state

**Cloudflare Worker compatibility:** POOR. Paperproof is a VSCode extension that requires a live Lean server. There is no web version or HTML export.

**What to steal:**
- The tree visualization concept for proof structure
- The color-coding scheme (green hypotheses, red goals)
- The idea of showing proof HISTORY (how did we get here?) not just current state

**Limitations:**
- VSCode extension only
- No HTML export
- No web version (though available via GitHub Codespaces)
- No standalone rendering

**Sources:**
- [Paperproof GitHub](https://github.com/Paper-Proof/paperproof)
- [Paperproof Documentation](https://paperproof.brick.do)

---

### 7. Additional Tools

#### Penrose (Mathematical Diagramming)

**What it is:** A platform from CMU that generates beautiful mathematical diagrams from plain-text notation. Three files: domain (what kinds of objects exist), substance (what objects exist), style (how to draw them).

**Web embedding:** Available as `@penrose/core` npm package (ESM). Can run in the browser via CDN (JSPM). Compiles domain+substance+style to SVG via constraint-based optimization. Experimental bundled ESM option as of v3.2.0.

**Relevance to PhysProof:** Could generate diagrams of mathematical structures (Hilbert spaces, spectral decompositions, fiber bundles) declaratively. However, the bundle is large and the optimization step is computationally intensive -- not ideal for a Worker.

**Verdict:** Interesting for offline diagram generation (during `make session`), not for runtime rendering in the Worker.

**Sources:**
- [Penrose](https://penrose.cs.cmu.edu/)
- [Vanilla JS Embedding Guide](https://penrose.cs.cmu.edu/docs/ref/vanilla-js)
- [@penrose/core npm](https://www.npmjs.com/package/@penrose/core)

#### lean4web (Lean Playground)

**What it is:** A web editor that runs Lean 4 server-side, communicating via WebSocket/LSP. Powers live.lean-lang.org.

**Architecture:** Browser (Monaco editor + React infoview) <-> WebSocket <-> Server (Lean LSP in Bubblewrap sandbox). The Lean server runs on the backend, NOT in the browser.

**Relevance:** Could theoretically be embedded for "try this proof yourself" experiences, but requires a Lean server. Way too heavy for PhysProof's needs.

**Sources:**
- [lean4web GitHub](https://github.com/leanprover-community/lean4web)
- [Lean Playground](https://live.lean-lang.org/)

#### @leanprover/infoview (npm)

**What it is:** The React app that powers Lean 4's proof state display in VSCode. Published as an npm package with two entrypoints.

**Relevance:** Could theoretically be embedded in a web page to display proof states, but requires an LSP connection to a Lean server. The RENDERING logic could be studied for how it formats proof states, but the component itself is not standalone.

**Sources:**
- [@leanprover/infoview npm](https://www.npmjs.com/package/@leanprover/infoview)
- [Infoview Source](https://github.com/leanprover/vscode-lean4/tree/master/lean4-infoview)

#### Observable Framework

**What it is:** A static site generator for data apps by Observable (the D3.js team). Combines front-end JS visualization with back-end data processing in any language.

**Relevance:** The "data loader" pattern (precompute data at build time, render interactively at view time) is exactly the architecture PhysProof should use. But Observable Framework is a separate static site generator -- its patterns should be adopted, not the tool itself.

**Sources:**
- [Observable Framework](https://observablehq.com/framework/)

#### doc-gen4

**What it is:** Lean 4's standard API documentation generator. Generates browsable HTML with search. Used for Mathlib docs.

**Relevance:** The search functionality and clickable cross-references are useful UX patterns. But doc-gen4 is for API docs, not proof exploration.

**Sources:**
- [doc-gen4 GitHub](https://github.com/leanprover/doc-gen4)

---

## Synthesis: Architecture Recommendation for PhysProof

### The Right Architecture: Build-Time Extraction + Runtime Rendering

Based on all tools surveyed, the pattern that works for a Cloudflare Worker context is:

```
BUILD TIME (make session / make end):
  1. Run Lean metaprogram to extract proof states for key theorems
  2. Generate JSON with: theorem name, statement (LaTeX), tactic steps,
     proof state at each step (hypotheses + goals), dependencies
  3. Store JSON in Cloudflare KV alongside sorry-db data

RUNTIME (Cloudflare Worker):
  4. Serve HTML with Alectryon-style progressive disclosure
  5. Render math with KaTeX (already loaded)
  6. Render dependency graph with D3.js/SVG (already working)
  7. Color-code nodes using leanblueprint's 8-state system
```

### Specific UX Components to Build

**Component 1: Proof State Explorer (steal from Alectryon)**
- Each tactic line is clickable
- Clicking reveals: goals, hypotheses, messages at that proof step
- Progressive disclosure via CSS (`:checked` pseudo-class trick)
- Pre-computed, no runtime Lean needed

**Component 2: Dependency Graph with Status (steal from leanblueprint)**
- Extend existing graph view with richer status colors
- Click a node to see: LaTeX statement, proof outline, sorry status, data connection
- 8-state color coding: not-ready, can-state, stated, can-prove, proved, fully-proved, defined, sorry

**Component 3: Proof Tree Visualization (steal from Paperproof)**
- For key theorems, show the proof structure as a tree
- Green hypothesis nodes flowing down, red goal nodes flowing up
- Render as SVG in the Worker (D3.js tree layout)

**Component 4: Data Connection Panel (novel to PhysProof)**
- For theorems with experimental connections, show:
  - The formal statement (KaTeX)
  - The experimental measurement
  - The bridge (how the formal statement relates to the measurement)
  - Confidence interval / error bars
- This is the novel part -- none of the existing tools do this

### What NOT to Do

1. **Do NOT embed a live Lean server.** Too heavy, too complex, too expensive for a Cloudflare Worker. Pre-compute everything.
2. **Do NOT try to use LeanInk.** It is archived and unmaintained. Write a custom Lean metaprogram instead.
3. **Do NOT use Recharts/React in the Worker.** The dashboard is vanilla JS. Stick with D3.js and hand-crafted SVG.
4. **Do NOT try to make proofs editable in the browser.** That requires lean4web's full server infrastructure. Read-only exploration is the right scope.

---

## Implementation Roadmap Implications

### Phase 1: Proof State Extraction (build-time tooling)
- Write a Lean metaprogram that extracts proof states for specified theorems
- Output JSON: `{ name, statement_latex, tactics: [{ code, goals, hypotheses, messages }], dependencies }`
- Integrate into `make session` or `make end` pipeline
- Store in Cloudflare KV via `push-dashboard.sh`

### Phase 2: Proof Explorer Component (Worker rendering)
- Add `/proof/:name` route to Worker
- Render Alectryon-style interactive proof view
- KaTeX for math, CSS toggles for progressive disclosure
- No new JS dependencies needed

### Phase 3: Enhanced Dependency Graph (Worker rendering)
- Extend existing graph with leanblueprint color-coding
- Add "click node to see proof outline" interaction
- Connect to proof explorer via links

### Phase 4: Data Connection Panel (novel feature)
- For each theorem with experimental data connections
- Show formal statement alongside measurement
- Render comparison visualization (D3.js charts)

### Phase Ordering Rationale
1. Phase 1 first because all other phases depend on having proof state data
2. Phase 2 before Phase 3 because the proof explorer is the core novel interaction
3. Phase 3 extends existing functionality (lower risk)
4. Phase 4 is the most novel and least well-defined (highest risk, most research needed)

---

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Alectryon UX patterns | HIGH | Well-documented, published paper, live demos |
| LeanInk status (archived) | HIGH | GitHub confirms archived Aug 2024 |
| leanblueprint patterns | HIGH | Used in PFR project, Terry Tao blog post |
| ProofWidgets4 capabilities | HIGH | Published paper, active GitHub |
| Verso as future direction | MEDIUM | Actively developed but API unstable |
| Paperproof patterns | MEDIUM | Active but VSCode-only, limited docs |
| Penrose bundle size/perf | LOW | Did not measure actual bundle, docs sparse on this |
| Custom Lean metaprogram feasibility | MEDIUM | Known to be possible (LeanInk did it), but effort unknown |

## Gaps to Address

- **Lean metaprogram for proof state extraction:** This is the critical build-time component. Need to prototype a metaprogram that extracts tactic-level proof states to JSON. Effort estimate: 2-5 days.
- **KaTeX coverage for Lean notation:** KaTeX may not render all Lean-specific notation (e.g., `sorry`, custom syntax). Need to test coverage and build fallbacks.
- **Data connection format:** No existing tool connects formal proofs to experimental data. Need to design the data schema from scratch.
- **Performance at scale:** With 500+ declarations, the proof state JSON could be large. Need to consider lazy loading / pagination strategies for KV storage.
- **Verso integration path:** As Verso matures, it may become the canonical way to generate proof documentation for Lean 4. Worth monitoring for future migration, but too unstable to depend on today.
