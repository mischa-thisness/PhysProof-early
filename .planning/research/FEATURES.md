# Feature Landscape

**Domain:** Interactive theorem proving observatory / formal proof management tool
**Researched:** 2026-04-07
**Overall confidence:** HIGH (anchored by direct analysis of LeanBlueprint, Lean Copilot, LeanDojo, Isabelle/PIDE, lean4monaco, and PhysProof's existing dashboard)

## Table Stakes

Features users expect from a proof management/observatory tool. Missing any of these = product feels incomplete for the target audience (physics researchers doing formal proofs in Lean4).

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| **Live Lean4 editor with LSP** | lean4web/lean4monaco already exist; VS Code extension is the daily tool. Researchers won't switch to a tool that can't edit proofs. | High | lean4monaco provides the Monaco+LSP glue. Architecture: server-side Lean process, WebSocket to browser. Proven pattern from lean4web (HHU Dusseldorf). |
| **Syntax highlighting + error squiggles** | Every IDE has them. LSP provides diagnostics natively. | Medium | Monaco handles rendering; LSP provides data. Bundle lean4monaco. |
| **Proof goal state display (Infoview)** | The Lean4 InfoView is THE interaction paradigm. Researchers navigate by goal state, not by code. Without it the editor is useless. | High | lean4-infoview is a React component. Needs JS interop from Leptos. Wojciech Nawrocki's extensible widget system (ITP 2023) is the reference architecture. |
| **Go-to-definition / hover / autocomplete** | LSP standard features. Every Monaco editor supports these via the language server. Users will rage-quit without them. | Medium | Comes free with LSP integration via lean4monaco. |
| **Dependency graph with status coloring** | LeanBlueprint's killer feature. Every Lean formalization project uses colored dependency graphs (green=proved, blue=ready, red=blocked). Tao's PFR project proved this is essential for coordination. | Medium | LeanBlueprint uses 5 colors. PhysProof's existing dashboard already has this for ~150 nodes. Scale to 500+ requires WebGL (see Architecture notes). |
| **Sorry tracking / progress dashboard** | PhysProof's existing .sorry-db is the gold standard, but sorry tracking is expected in any proof management tool. LeanBlueprint has \leanok tags; doc-gen4 shows declaration status. | Medium | Already have: .sorry-db, .audit-db, .contagion-db, .proof-metrics-db. Studio wraps these in interactive UI. |
| **Build status / error reporting** | `lake build` status is essential. Researchers need to know: does the project compile? What broke? | Low | Run `lake build` server-side, stream output. Show per-file status. |
| **Search across definitions and theorems** | Mathlib has 120K+ theorems. Finding the right one is 50% of the job. `exact?`, `apply?`, `rw?` are essential. | Medium | LSP provides basic search. `exact?` and friends need the Lean process running. Surface in UI as a search panel. |
| **Documentation rendering (docstrings)** | doc-gen4 generates browsable docs. Researchers expect rendered docstrings with LaTeX math, hyperlinks to definitions. | Medium | Parse docstrings from Lean source. Render LaTeX via KaTeX. Link to Mathlib docs. |
| **Dark theme / data-rich layout** | Every developer tool is dark-themed. Researchers work late. "Observatory aesthetic" is literally in the requirements. | Low | CSS concern. Leptos supports CSS-in-Rust or standard stylesheets. |

## Differentiators

Features that set PhysProof Studio apart from LeanBlueprint, VS Code, and other tools. Not expected, but valued. These are the reasons to use Studio instead of VS Code + LeanBlueprint.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| **3D force-directed dependency graph** | LeanBlueprint only has 2D static SVG. No existing tool offers 3D interactive graph exploration for proofs. At 500+ nodes, 3D navigation with fly-through is genuinely useful for discovering clusters and hidden dependencies. | High | vasturiano/3d-force-graph (Three.js/WebGL) handles ~4K nodes. PhysProof has ~150 targets + potential expansion to individual sorry-level granularity (~650 nodes). Well within range. |
| **Dual graph views (3D force + 2D DAG)** | 3D for exploration/discovery (serendipity), 2D layered DAG for structured analysis (planning). Serves different cognitive modes. No existing tool offers both. | High | 3D: 3d-force-graph. 2D: dagre/ELK layout via Cytoscape.js or d3-dag. Switching between views on same data. |
| **Per-sorry attempt history with strategy log** | No existing tool tracks proof attempts. LeanBlueprint only knows proved/not-proved. Studio shows EVERY attempt: which session, which strategy, why it failed, difficulty recalibrations. This is a research journal for proofs. | Medium | PhysProof's .sorry-db already has this data. UI is the new part: timeline view per sorry, strategy tagging, dead-end warnings. |
| **AI agent integration (Claude) with structured feedback loop** | Lean Copilot does tactic suggestion. LeanDojo does batch proof search. Neither provides a conversational agent embedded in an observatory that can see attempt history, blocker classifications, and dependency context. The agent knows what was already tried and WHY it failed. | Very High | MA-LoT (multi-agent) and COPRA (feedback loop) are the reference architectures. Key: agent gets .sorry-db context (attempt history, failed strategies, dependency chain) as structured input, not just the goal state. |
| **Blocker classification system** | No existing tool classifies WHY a sorry exists (architectural/circular/false/mathlib-blocked). This is PhysProof's innovation. Studio surfaces it as a first-class filter and triage UI. | Medium | Data already in .sorry-db. UI: filter by blocker type, show blocked-by chains, highlight circular dependencies. |
| **Contagion tracking and visualization** | No existing tool tracks transitive sorry poisoning. A sorry in a `def` silently poisons all downstream declarations. Studio shows the poison graph — click a sorry'd def, see everything it infects. | Medium | .contagion-db already has the data. Visualize as a sub-graph overlay on the dependency graph. Color edges by poison depth. |
| **Experimental data verification panel** | UNIQUE to physics formalization. Link theorems to PDG/CODATA/LHC measurements. Show PASS/FAIL against real experimental data. No other proof tool does this because no other proof project needs it. | High | PhysProof already has 20+ Validation/ files with Measurement structures. Studio renders measurement tables with uncertainty bars, citation links, PASS/FAIL badges. |
| **Proof metrics and burndown charts** | No existing tool shows sorry burndown over time, proofs-per-session, difficulty calibration accuracy, or proof entropy. This is project management for proofs. | Medium | .proof-metrics-db has session-over-session data. Render as time-series charts. D3 or a lightweight charting library (uPlot for performance). |
| **Critical path highlighting** | Show the longest dependency chain from any node to the millennium prize targets. No existing tool computes or displays critical path analysis for proof dependencies. | Medium | BFS/DFS on the dependency DAG. Highlight edges. Already partially implemented in existing dashboard ("Critical path" section in node inspect). |
| **Literate proof documents (physics narrative)** | Alectryon-style interleaving of prose and proof, but physics-native: equations, diagrams, experimental context. PhysProof already has /- NARRATIVE -/ blocks and AI-generated papers. Studio renders these as browsable documents alongside the graph. | High | Parse NARRATIVE blocks from Lean source. Render as HTML with LaTeX math (KaTeX), citation links, embedded goal states. Different from Alectryon: physics-specific, AI-generated, integrated with observatory. |
| **Statement verification protocol UI** | Guided workflow: vacuity check, circularity check, type constraint check, counterexample search. Before attempting a sorry, verify the STATEMENT is correct. PhysProof found a 12% false/circular rate. No other tool has this. | Medium | Structured checklist UI. Integrate with `decide`, `norm_num`, `#check` invocations via LSP. Flag results in .sorry-db. |
| **Kolmogorov density / information-theoretic metrics** | Unique to PhysProof: measure proof complexity as bits-per-declaration after gzip compression. Surface as a metric on each node. No other tool measures this. | Low | Already computed. Display as a badge/tooltip on graph nodes. |
| **Health grading (A-F) with contagion trace** | Composite health score combining sorry count, contagion depth, audit findings, experimental validation. No other tool provides a letter-grade health assessment for proof modules. | Medium | Algorithm already exists in dashboard. Port to Studio with interactive drill-down. |
| **RSS/Atom feed of proof activity** | Already exists in PhysProof dashboard. Enables external tooling to subscribe to proof progress. | Low | Trivial to implement. Already done. |

## Anti-Features

Features to explicitly NOT build. These are tempting but wrong for the project.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| **Multi-user real-time collaboration (Google Docs-style)** | Massive complexity (CRDTs, conflict resolution, presence). Single-user is in the requirements. Physics proof research is deep individual work, not pair programming. Real-time sync adds latency to the editor that researchers won't tolerate. | Git-based sharing. Export snapshots. Session journals for async communication. Studio is single-user per instance. |
| **Running Lean4 in the browser (WASM compilation)** | Lean4 is a ~1GB toolchain. WASM compilation is theoretically possible but impractical: huge download, slow startup, limited memory. lean4web tried server-side Lean for good reason. | Server-side Lean process inside Agent OS kernel. WebSocket to browser. Proven architecture from lean4web. |
| **Replacing VS Code** | VS Code has 10+ years of polish, thousands of extensions, and is deeply embedded in researchers' workflows. Trying to replace it is hubris. | Complement VS Code. Studio is for observatory/navigation/AI-agent work. Researchers edit in VS Code AND explore in Studio. Deep-link between them (open file in VS Code from Studio). |
| **General-purpose project management (Kanban, sprints)** | Proof management is fundamentally different from software project management. Sorry burndown is NOT a sprint burndown. Don't cargo-cult agile tools. | Proof-native project management: sorry tracking, dependency-driven priority, blocker classification, contagion analysis. These are the right abstractions for formal proofs. |
| **Automated proof generation without human review** | DeepSeek-Prover-V2 can auto-prove 88.9% of MiniF2F, but PhysProof's CLAUDE.md is emphatic: "NEVER fake a proof." Auto-generated proofs that humans don't understand are worse than sorrys. | AI suggests, human verifies. Agent proposes tactics; Studio shows them with goal state diffs. Human approves or rejects. All attempts logged. |
| **Mobile-native app** | Physics proof work requires a large screen, keyboard, and focused attention. Mobile is for checking status, not editing proofs. | Responsive web design that degrades gracefully on mobile for read-only status checking. No mobile-specific features. |
| **SaaS / multi-tenant hosting** | Security (exposing a Lean4 process), billing complexity, performance isolation. Single-user self-hosted is the right model for a research tool. | Docker single-command setup. `docker run physproof-studio`. Zero configuration. |
| **Plugin/extension system** | Premature abstraction. Build the right features first. Extension systems add API stability burden before the API is known. | Monolithic first. If patterns emerge for extensibility (e.g., custom metrics, custom visualizations), factor them out in v2. |
| **Theorem prover kernel reimplementation** | Lean4's kernel is trusted, verified by Lean4Lean. Reimplementing it introduces bugs. | Use Lean4's kernel via LSP. Trust the official toolchain. |
| **Full Mathlib browser** | Mathlib has 120K+ declarations. Building a full browser is a separate project (doc-gen4 exists). | Link to doc-gen4 / Mathlib docs. Show only the Mathlib declarations that the current project imports, with hover docs. |

## Feature Dependencies

```
Live Lean4 Editor (LSP)
  +-- Proof Goal State (Infoview)
  |     +-- Statement Verification Protocol UI
  |     +-- AI Agent integration (needs goal state for context)
  +-- Search (exact?/apply?/rw?)
  +-- Go-to-definition / hover / autocomplete

Dependency Graph (2D DAG)
  +-- Status coloring (needs sorry-db data)
  +-- Critical path highlighting
  +-- Contagion overlay
  +-- 3D force-directed view (same data, different renderer)

Sorry Tracking Dashboard
  +-- Attempt history timeline
  +-- Blocker classification UI
  +-- Burndown charts (needs historical data)
  +-- Health grading (composite of sorry + contagion + audit)

AI Agent Integration
  +-- Attempt history context (needs sorry-db)
  +-- Dependency context (needs graph data)
  +-- Feedback loop (needs LSP for tactic execution)
  +-- Strategy library (needs attempt history for "don't try this again")

Experimental Data Panel
  +-- Measurement rendering (standalone)
  +-- PASS/FAIL verification (needs theorem connection)
  +-- Citation links (needs reference enrichment)

Literate Proof Documents
  +-- NARRATIVE block parsing (standalone)
  +-- KaTeX rendering (standalone)
  +-- Goal state embedding (needs LSP)
```

## MVP Recommendation

Prioritize in this order for a first usable release:

1. **Dependency graph with status coloring** (2D DAG) -- This is the #1 reason to use Studio over VS Code. Visual navigation of proof landscape with live status. Already have the data; need the interactive UI.

2. **Sorry tracking dashboard** with attempt history, blocker classification, and burndown charts -- The "mission control" view. Researchers open Studio to answer: "What should I work on next?" The existing PhysProof dashboard proves this is the most-used feature.

3. **Live Lean4 editor with Infoview** -- Table stakes but HIGH complexity. Defer to phase 2 if needed. lean4monaco provides the core; integration with Agent OS WASM kernel is the hard part.

4. **Contagion tracking visualization** -- Unique, high-value, moderate complexity. No other tool has this. Researchers discover "oh, THAT sorry is why 34 things downstream are broken."

5. **AI agent integration** -- The marquee differentiator but VERY HIGH complexity. Build the feedback loop architecture (agent sees attempt history + dependency context + goal state) but start with a simple chat interface. Sophisticated multi-agent orchestration comes later.

**Defer to later phases:**
- 3D force-directed graph: Cool but not essential. 2D DAG is more useful for planning.
- Literate proof documents: High value but high complexity. Parse NARRATIVE blocks first, full Alectryon-style later.
- Statement verification protocol UI: Medium value. Researchers can do this manually for now.
- Experimental data panel: Unique but niche. Only matters once the main workflow is solid.

## Ecosystem Comparison Matrix

| Capability | LeanBlueprint | VS Code + lean4 | Lean Copilot | LeanDojo | Isabelle/PIDE | PhysProof Studio (planned) |
|------------|---------------|------------------|--------------|----------|---------------|---------------------------|
| Dependency graph | Static SVG, 5 colors | None | None | None | None | Interactive 2D+3D, live status |
| Proof editing | None | Full LSP | Full LSP | None (batch) | Full PIDE | Full LSP (Monaco) |
| Goal state display | None | InfoView | InfoView | None | Continuous | InfoView (embedded) |
| AI tactic suggestion | None | None | suggest_tactics, search_proof | Batch proof search | Sledgehammer (ATP) | Claude agent + history context |
| Sorry tracking | \leanok tags (binary) | None | None | None | None | Per-sorry metadata, attempts, strategies |
| Attempt history | None | None | None | None | None | Full timeline with dead-end warnings |
| Blocker classification | None | None | None | None | None | 4-type classification + triage UI |
| Contagion tracking | None | None | None | None | None | Full poison graph visualization |
| Experimental data | None | None | None | None | None | PDG/CODATA/LHC with PASS/FAIL |
| Burndown metrics | None | None | None | None | None | Sorry burndown, proofs/session, entropy |
| Async proof checking | Build-time | Continuous | Continuous | Batch | Continuous (PIDE) | Continuous (via LSP) |
| Physics-specific | None | None | None | None | None | Units, constants, measurements, narratives |
| Literate documents | LaTeX blueprints | None | None | None | Document-oriented | NARRATIVE blocks + AI papers |
| Critical path | None | None | None | None | None | BFS to millennium targets |
| Health grading | None | None | None | None | None | A-F composite score |
| Git integration | GitHub Pages deploy | Built-in (VS Code) | None | Git clone + trace | None | Git-native, session journals |
| Self-hosted | Static site | Desktop app | Extension | Python server | Desktop app | Docker single-command |

## Key Insights from Research

### LeanBlueprint's Success and Gaps

LeanBlueprint (Patrick Massot) is the de facto standard for Lean4 formalization project management. Tao's PFR project proved its value. Its strengths: dependency graph with status coloring, LaTeX-to-HTML pipeline, GitHub Pages deployment. Its critical gaps that Studio addresses:

1. **No interactivity** -- Static HTML. Can't click a node and see its proof state, attempt history, or dependencies in detail.
2. **No AI** -- No tactic suggestion, no proof search, no agent.
3. **No attempt tracking** -- Binary proved/not-proved. No history of what was tried and failed.
4. **Manual synchronization** -- Tao noted "manually update the blueprint" when proofs complete. Half-hour rebuild times.
5. **No experimental data** -- Pure math tool. No physics measurements.
6. **GitHub-only** -- Assumes GitHub hosting and GitHub Pages. Not self-hosted.

### Isabelle/PIDE's Architectural Innovation

Isabelle/PIDE's asynchronous document model (Wenzel 2012-2025) is the most sophisticated proof IDE architecture. Key lesson: the editor and prover are connected asynchronously without locking. The prover checks the formal text in parallel on multiple cores and provides feedback via markup. This is the right model for Studio's LSP integration -- never block the editor waiting for the prover.

### AI Agent Design Lessons

From MA-LoT, COPRA, Lean Copilot, and DeepSeek-Prover-V2:

1. **Feedback loop is essential**: Agent proposes tactic -> execute in Lean -> feed error back to agent -> agent refines. COPRA showed this outperforms single-shot generation.
2. **Subgoal decomposition works**: DeepSeek-Prover-V2's cold-start procedure decomposes complex problems into subgoals. Studio should support this workflow.
3. **Attempt history prevents loops**: The #1 waste in AI proving is re-trying strategies that already failed. Studio's .sorry-db attempt history is a competitive advantage for the agent.
4. **Human-in-the-loop > fully automatic**: Lean Copilot's 2.08 manual steps (vs 3.86 for aesop) shows that AI assistance reduces human work but doesn't eliminate it. Studio should optimize for human+AI collaboration, not full automation.

### Physics-Specific Features: Uncharted Territory

No existing formal proof tool addresses physics-specific needs:

1. **Dimensional analysis** -- PhysLib (leanprover-community) defines SI units and dimensional casting in Lean4. Studio could validate dimensional consistency visually.
2. **Experimental data linking** -- PhysProof's Validation/ directory with 20+ files linking theorems to PDG/CODATA/LHC data is unique in the entire formalization ecosystem.
3. **Physical realism checking** -- Does the formalization match the physics? This is a human judgment that Studio surfaces via audit findings, but no tool automates it.

### Graph Visualization at Scale

Performance benchmarks from research:

| Technology | Max nodes at 30+ FPS | Best for |
|------------|---------------------|----------|
| SVG (D3) | ~2K | Small graphs, rich interactivity |
| Canvas (D3) | ~5K | Medium graphs, event handling |
| WebGL (D3/Three.js) | ~7K+ | Large graphs, 3D |
| Cytoscape.js (Canvas) | ~1K | Bio-network layouts |
| 3d-force-graph (WebGL) | ~4K demonstrated | 3D exploration |

For PhysProof's ~650 nodes (150 targets + 500 individual sorrys), Canvas is sufficient for 2D DAG and WebGL (3d-force-graph) for 3D. No need for exotic optimization. dagre or ELK for 2D layered layout; d3-force-3d for 3D force-directed.

## Sources

### LeanBlueprint
- [GitHub: PatrickMassot/leanblueprint](https://github.com/PatrickMassot/leanblueprint)
- [Tao: Formalizing PFR using Blueprint](https://terrytao.wordpress.com/2023/11/18/formalizing-the-proof-of-pfr-in-lean4-using-blueprint-a-short-tour/) -- HIGH confidence
- [Zulip: Blueprint dependency graph discussion](https://leanprover-community.github.io/archive/stream/113488-general/topic/lean.20blueprint.20dependency.20graph.html)

### Lean Copilot / LeanDojo
- [Lean Copilot paper (NeuS 2025)](https://arxiv.org/abs/2404.12534) -- HIGH confidence
- [LeanDojo-v2 (OpenReview)](https://openreview.net/forum?id=tnx1VvrcAn) -- HIGH confidence
- [LeanDojo homepage](https://leandojo.org/) -- HIGH confidence

### AI Theorem Proving
- [DeepSeek-Prover-V2](https://github.com/deepseek-ai/DeepSeek-Prover-V2) -- HIGH confidence
- [MA-LoT multi-agent framework](https://arxiv.org/html/2503.03205v2) -- MEDIUM confidence
- [COPRA agent](https://openreview.net/forum?id=V7HRrxXUhN) -- MEDIUM confidence
- [lean4-skills agent workflow](https://github.com/cameronfreer/lean4-skills) -- MEDIUM confidence

### Lean4 IDE / Editor
- [lean4monaco (npm)](https://www.npmjs.com/package/lean4monaco) -- HIGH confidence
- [lean4web (GitHub)](https://github.com/leanprover-community/lean4web) -- HIGH confidence
- [Nawrocki: Extensible User Interface for Lean 4 (ITP 2023)](https://drops.dagstuhl.de/storage/00lipics/lipics-vol268-itp2023/LIPIcs.ITP.2023.24/LIPIcs.ITP.2023.24.pdf) -- HIGH confidence
- [ProofWidgets4](https://github.com/EdAyers/ProofWidgets4) -- HIGH confidence

### Other Proof Assistants
- [Isabelle/PIDE architecture](https://link.springer.com/chapter/10.1007/978-3-319-08970-6_33) -- HIGH confidence
- [Alectryon literate tool](https://github.com/cpitclaudel/alectryon) -- HIGH confidence
- [Agda emacs-mode](https://agda.readthedocs.io/en/latest/tools/emacs-mode.html) -- HIGH confidence
- [Coq LSP (successor to SerAPI)](https://github.com/rocq-archive/coq-serapi) -- MEDIUM confidence

### Physics Formalization
- [PhysLib (leanprover-community)](https://github.com/leanprover-community/physlib) -- HIGH confidence
- [Lean4Physics framework](https://arxiv.org/abs/2510.26094) -- MEDIUM confidence
- [PhysLean homepage](https://physlean.com/) -- HIGH confidence

### Graph Visualization
- [vasturiano/3d-force-graph](https://github.com/vasturiano/3d-force-graph) -- HIGH confidence
- [dagre-d3](https://github.com/dagrejs/dagre-d3) -- HIGH confidence
- [d3-dag](https://github.com/erikbrinkman/d3-dag) -- HIGH confidence
- [Graph visualization performance comparison (PMC)](https://pmc.ncbi.nlm.nih.gov/articles/PMC12061801/) -- HIGH confidence
- [WebGL optimization strategies](https://medium.com/@dhiashakiry/60-to-1500-fps-optimising-a-webgl-visualisation-d79705b33af4) -- MEDIUM confidence

### LLM Agent Workflows
- [Addy Osmani: LLM coding workflow 2026](https://addyosmani.com/blog/ai-coding-workflow/) -- MEDIUM confidence
- [Complete Guide to Agentic Coding 2026](https://www.teamday.ai/blog/complete-guide-agentic-coding-2026) -- LOW confidence
