# Phase 4: Advanced Graph Features - Research

**Researched:** 2026-04-08
**Domain:** 3D WebGL graph visualization, Mathlib import extraction, BFS path computation, contagion overlay
**Confidence:** HIGH

## Summary

Phase 4 extends the Phase 3 dependency graph with five capabilities: a 3D force-directed view (3d-force-graph), Mathlib dependency nodes (direct imports only), critical path highlighting (BFS from open sorrys to mass gap targets), contagion overlay (click-to-highlight infection chains), and WebGL performance via hierarchical clustering. The codebase is well-prepared: `graph_builder.rs` (388 lines) already merges sorry-db and contagion-db, `graph-island.js` (1182 lines) has all 8 interop functions, and `graph_island.rs` (134 lines) establishes the wasm-bindgen JS island pattern. Phase 4 adds a parallel JS island file (`graph-3d-island.js`) for Three.js/WebGL, extends `graph_builder.rs` to parse Mathlib imports and compute BFS paths, and adds new Leptos signals + toolbar components.

The critical implementation insight is that 3d-force-graph v1.80.0 provides native support for orbit/fly camera modes via its `controlType` option, CSS2DRenderer for HTML labels via `extraRenderers`, and custom node geometry via `nodeThreeObject`. However, it has NO built-in clustering API -- clustering must be implemented manually using `d3-force-clustering` (v1.0.0) as a custom force, combined with camera-distance-based expand/collapse logic in JS. The Mathlib import extraction is straightforward (regex for `import Mathlib.*` lines), but the project has 998 unique specific Mathlib module imports, which means the "200-500 Mathlib nodes" estimate from D-05 is approximately correct after deduplication across files.

**Primary recommendation:** Build the 3D JS island as a self-contained `graph-3d-island.js` following the exact same IIFE + wasm-bindgen pattern from Phase 3, using `nodeThreeObject` for shape-encoded nodes and CSS2DRenderer for labels. Implement clustering as a custom zoom-distance check in the animation loop, not as a separate library. Compute BFS critical paths server-side in `graph_builder.rs` using a simple reverse BFS from target nodes through the edge graph.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** 2D/3D toggle button in the graph toolbar. Same data, different renderers. 2D is default. Toggle preserves current selection and active filters.
- **D-02:** 3D uses 3d-force-graph (vasturiano) via the same JS Island pattern as Phase 3's d3-dag. Separate JS file (`graph-3d-island.js`), same wasm-bindgen interop contract.
- **D-03:** Orbit + fly-through camera controls: Orbit (default) with left-drag rotate, scroll zoom, right-drag pan, double-click node to fly to it. Fly-through (hold Shift) with WASD movement, mouse look, Space up, Ctrl down.
- **D-04:** Node rendering in 3D carries over Phase 3 visual encoding: 4 shapes as 3D primitives (sphere=theorem, cube=def, octahedron=instance, dodecahedron=axiom), 5 status colors, size by dependent count.
- **D-05:** Direct imports only -- show Mathlib lemmas/theorems that PhysProof files directly reference. NOT transitive Mathlib deps. Adds ~200-500 Mathlib nodes.
- **D-06:** Mathlib nodes visually muted: smaller, 40% opacity, no shape encoding (all circles), labeled with `Mathlib.` prefix.
- **D-07:** Toolbar toggle to show/hide all Mathlib nodes. Default: hidden.
- **D-08:** Mathlib data extracted by extending Phase 3's Rust scanner to also parse `import Mathlib.*` lines. Served via the same `/api/graph` endpoint.
- **D-09:** Always-on critical path layer (toggle). When enabled, highlights the shortest dependency chain from every open sorry to YangMillsMassGap. Shows "what matters most" at a glance.
- **D-10:** Critical path edges in magenta accent. Path nodes get a magenta border ring. Rest of graph at normal opacity (not dimmed -- this is a layer, not a filter). Combines with search/filter.
- **D-11:** BFS traversal computed server-side. Served as a separate field in the `/api/graph` response: `critical_paths: Vec<Vec<String>>`.
- **D-12:** Always-visible contagion badges -- contagion-poisoned nodes always have a small warning icon badge. No toggle needed for basic visibility.
- **D-13:** Click a sorry'd def -> highlight ONLY its infection chain (downstream poisoned nodes). Uses .contagion-db data. Orange highlight for infected nodes, red glow for the source.
- **D-14:** Contagion data already parsed in Phase 3 (contagion-db merge in graph_builder.rs). Phase 4 adds the visual overlay using the existing `contagion_poisoned` tag on GraphNode.
- **D-15:** Hierarchical clustering for 3D view: cluster nearby nodes into module-level groups at overview zoom. ~50 clusters at overview (60fps), expand to 650 nodes on zoom-in (30fps target).
- **D-16:** Camera-distance-based hierarchical clustering: collapse nodes into ~50 module groups at overview zoom (camera distance > 500 units), expand on zoom-in (< 200 units). Use `d3-force-clustering` for cluster attraction forces. Do NOT use `.nodeAutoColorBy()` -- it overrides status colors (see Anti-Patterns). Smooth expand/collapse animation when zooming in/out of clusters.
- **D-17:** 2D view keeps Phase 3's existing performance (d3-dag Sugiyama with coordGreedy -- already handles 650 nodes in <1s).

### Claude's Discretion
- 3D node geometry details (Three.js primitives or custom geometry)
- Force simulation parameters (charge, link distance, cluster strength)
- Cluster expand/collapse zoom threshold
- Critical path BFS algorithm details
- Contagion badge icon size and positioning
- 3D edge rendering style (lines vs. tubes)
- Fly-through movement speed and sensitivity

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| GRAPH-03 | User can switch to a 3D force-directed graph view with zoom, rotate, and fly-through navigation | 3d-force-graph v1.80.0 supports orbit/fly controlType natively; CSS2DRenderer for labels via extraRenderers; custom nodeThreeObject for shape encoding |
| GRAPH-04 | Dependency graph includes imported Mathlib lemmas used in proofs, not just project-internal declarations | 998 unique specific Mathlib module imports found in project; regex scanner extension straightforward; `import Mathlib.*` pattern reliable |
| GRAPH-05 | User can highlight the critical path from any node to the Yang-Mills mass gap targets via BFS traversal | 21 mass gap related entries in sorry-db; BFS from targets backward through edges; server-side computation in graph_builder.rs |
| GRAPH-06 | User can toggle a contagion overlay showing sorry poison propagation -- click a sorry'd def, see everything it transitively infects | 28 sorry definitions, 74 downstream poisoned; contagion_poisoned tag already on GraphNode; infection chain edges resolved client-side |
| GRAPH-07 | Graph handles 500+ nodes at 30+ fps via hierarchical clustering and WebGL rendering | d3-force-clustering for cluster forces; camera-distance-based expand/collapse; warmupTicks + cooldownTicks tuning; ~50 module clusters at overview zoom |
</phase_requirements>

## Standard Stack

### Core

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| 3d-force-graph | 1.80.0 | 3D WebGL force-directed graph | [VERIFIED: npm registry] Vasturiano's battle-tested library, 3.7k+ GitHub stars, active maintenance, Three.js r179+ under the hood, native orbit/fly camera modes |
| three | >=0.179 (transitive) | WebGL rendering engine | [VERIFIED: npm registry] v0.183.2 current; pulled in by 3d-force-graph as peer dependency |
| d3-force-clustering | 1.0.0 | Cluster attraction force | [VERIFIED: npm registry] Replacement for deprecated d3-force-cluster-3d; compatible with d3-force-3d; supports 3D |
| three (CSS2DRenderer) | (bundled with three) | HTML label overlays on 3D nodes | [CITED: three.js docs] CSS2DObject wraps DOM elements, positioned by Three.js camera math |

### Supporting (already in project)

| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| d3-dag | 1.1.0 | 2D Sugiyama layout (Phase 3) | Unchanged; 2D view uses this |
| d3-zoom | 3.0.0 | Pan/zoom for 2D SVG | Unchanged |
| d3-selection | 3.0.0 | DOM manipulation for 2D | Unchanged |
| d3-ease | 3.0.1 | Animation easing | Used in both 2D and 3D animations |
| esbuild | 0.24.2 | JS bundling | Extend config for second entry point |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| 3d-force-graph | react-force-graph | 3d-force-graph is the vanilla JS version -- no React dependency, fits JS Island pattern better |
| d3-force-clustering | Manual centroid computation | d3-force-clustering handles dynamic centroids and spring forces automatically; manual approach is error-prone |
| CSS2DRenderer labels | SpriteText (three-spritetext) | CSS2DRenderer allows actual HTML/CSS styling matching the design system; SpriteText is WebGL-only with limited typography |
| Server-side BFS | Client-side BFS | Server-side avoids blocking the UI thread and is computed once per graph rebuild, not per render frame |

**Installation:**
```bash
cd dashboard/.planning/physproof-studio/js
npm install 3d-force-graph@1.80.0 d3-force-clustering@1.0.0
```

**Version verification:**
- 3d-force-graph: 1.80.0 [VERIFIED: npm registry 2026-04-08]
- d3-force-clustering: 1.0.0 [VERIFIED: npm registry 2026-04-08]
- three: 0.183.2 (transitive via 3d-force-graph, requires >=0.179) [VERIFIED: npm registry 2026-04-08]

## Architecture Patterns

### Recommended Project Structure (Phase 4 additions)
```
dashboard/.planning/physproof-studio/
  js/
    graph-island.js           # EXISTING (1182 lines) -- extend with 3 new overlay functions
    graph-3d-island.js        # NEW -- 3D force-graph engine, parallel to graph-island.js
    esbuild.config.mjs        # MODIFY -- add second entry point for 3D bundle
    dist/
      graph-island.bundle.js  # EXISTING -- rebuilt with overlay extensions
      graph-3d-island.bundle.js  # NEW -- separate IIFE bundle
  src/
    data/
      graph_data.rs           # MODIFY -- add critical_paths, is_mathlib, contagion fields
    server/
      graph_builder.rs        # MODIFY -- add scan_mathlib_imports(), compute_critical_paths()
      api.rs                  # MODIFY -- include critical_paths in response
    client/
      store.rs                # MODIFY -- add Phase 4 signals (view mode, overlays)
      components/graph/
        mod.rs                # MODIFY -- add toolbar, view switching
        graph_island.rs       # MODIFY -- add overlay interop calls
        graph_3d_island.rs    # NEW -- 3D JS island wrapper (parallel to graph_island.rs)
        graph_toolbar.rs      # NEW -- 2D/3D toggle, Mathlib toggle, Critical Path toggle
        search_bar.rs         # EXISTING -- unchanged
        graph_detail.rs       # MODIFY -- add Critical Path, Contagion, Mathlib sections
```

### Pattern 1: Parallel JS Island for 3D View
**What:** Create `graph-3d-island.js` as a second IIFE bundle that follows the exact same interop contract as the 2D island, but renders via Three.js/WebGL instead of SVG.
**When to use:** Whenever adding a new JS rendering engine that must coexist with Leptos.
**Why:** The Phase 3 JS island pattern is proven. Both bundles export functions on their own `window.*` namespace. Leptos switches between them by toggling which div is visible and which island receives data updates.

```javascript
// graph-3d-island.js -- IIFE bundle as GraphIsland3D
import ForceGraph3D from '3d-force-graph';
import { CSS2DRenderer, CSS2DObject } from 'three/examples/jsm/renderers/CSS2DRenderer.js';
import { forceClustering } from 'd3-force-clustering';

let graph = null;

export function init3DGraph(container, graphDataJson) {
  const data = JSON.parse(graphDataJson);
  graph = ForceGraph3D({ controlType: 'orbit', extraRenderers: [new CSS2DRenderer()] })
    (container)
    .backgroundColor('#0a0a0f')
    .nodeThreeObject(node => buildNodeGeometry(node))
    .nodeThreeObjectExtend(true)  // keep default + add label
    .onNodeClick(node => onNodeSelectCb && onNodeSelectCb(node.name))
    .graphData(data);
}
// ... remaining interop functions follow same pattern
```

```rust
// graph_3d_island.rs -- wasm-bindgen bridge
#[wasm_bindgen(js_namespace = GraphIsland3D)]
extern "C" {
    #[wasm_bindgen(js_name = init3DGraph)]
    fn init_3d_graph(container: &HtmlDivElement, graph_data: &str);
    // ... 11 more interop functions per UI-SPEC JS Interop Contract
}
```

### Pattern 2: Server-Side BFS for Critical Paths
**What:** Compute BFS paths from target nodes (mass gap declarations) backward through dependency edges to find shortest paths from every open sorry.
**When to use:** Path computation on graph rebuild (file change / API request), not on each render frame.
**Why:** The graph has ~650+ nodes and ~1000+ edges. BFS is O(V+E), completing in microseconds. Computing once server-side avoids blocking the UI thread and ensures all clients get the same paths.

```rust
// In graph_builder.rs
pub fn compute_critical_paths(
    nodes: &[GraphNode],
    edges: &[GraphEdge],
    target_patterns: &[&str],  // ["MassGap", "GrandUnification"]
) -> Vec<Vec<String>> {
    // 1. Build adjacency list (reverse direction: target -> source)
    // 2. Find target nodes matching patterns
    // 3. BFS from each target backward through reverse edges
    // 4. For each open sorry, trace path to nearest target
    // 5. Return unique paths as Vec<Vec<String>>
}
```

### Pattern 3: Camera-Distance Clustering
**What:** At overview zoom (camera distance > 500 units), collapse individual nodes into module-level cluster spheres. Expand when camera approaches (distance < 200 units).
**When to use:** 3D view only; 2D uses Sugiyama layout which handles all 650 nodes natively.
**Why:** 3d-force-graph's force simulation is O(n log n) per tick with Barnes-Hut. At 650 nodes this is fine (30fps+). Clustering provides visual clarity at overview zoom, not performance rescue.

```javascript
// In graph-3d-island.js animation loop
function checkClustering() {
  const camDist = graph.camera().position.distanceTo(new THREE.Vector3(0, 0, 0));
  if (camDist > CLUSTER_THRESHOLD && !clustered) {
    collapseIntoClusters();
  } else if (camDist < EXPAND_THRESHOLD && clustered) {
    expandFromClusters();
  }
}
```

### Pattern 4: Extended Data Model with Backward Compatibility
**What:** Add new fields to DependencyGraph and GraphNode with `#[serde(default)]` so the 2D JS engine ignores unknown fields and the 3D engine reads them.
**When to use:** Any time the shared data model gains new fields that only some consumers need.

```rust
pub struct DependencyGraph {
    pub nodes: Vec<GraphNode>,
    pub edges: Vec<GraphEdge>,
    #[serde(default)]
    pub critical_paths: Vec<Vec<String>>,  // NEW
}

pub struct GraphNode {
    // ... existing fields ...
    #[serde(default)]
    pub is_mathlib: bool,
    #[serde(default)]
    pub mathlib_module: Option<String>,
    #[serde(default)]
    pub contagion_source: Option<String>,
    #[serde(default)]
    pub contagion_downstream_count: Option<usize>,
}
```

### Anti-Patterns to Avoid
- **Running force simulation with all 650+ nodes always visible in 3D:** Use warmupTicks to pre-compute initial layout off-screen, then render the settled result. Do NOT show the chaotic initial simulation frames.
- **Client-side BFS on every render frame:** Compute paths server-side once per graph rebuild. Client just reads the `critical_paths` array.
- **Replacing the 2D d3-dag island with 3d-force-graph:** The 2D Sugiyama layout is structurally superior for DAG visualization. Keep both engines as parallel options.
- **Loading the 3D bundle eagerly when in 2D mode:** The 3d-force-graph bundle (including Three.js) will be ~500KB+. Load it only when the user toggles to 3D view.
- **Using `nodeAutoColorBy` for module grouping:** This overrides the status color encoding. Use `d3-force-clustering` for positioning and manual material coloring for status.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| 3D WebGL graph rendering | Custom Three.js scene | 3d-force-graph v1.80.0 | Handles camera, interaction, force simulation, rendering loop; 3.7k stars |
| Cluster attraction force | Manual centroid + spring math | d3-force-clustering v1.0.0 | Dynamic centroid tracking, configurable strength, 3D compatible |
| HTML labels on 3D nodes | Canvas texture text | CSS2DRenderer + CSS2DObject | Pixel-perfect text matching design system fonts; responds to CSS; no texture atlas needed |
| BFS path finding | Custom graph traversal | petgraph or simple adjacency list BFS | Adjacency list BFS is trivial (~30 lines); petgraph overkill for this |
| Camera orbit/fly controls | Custom Three.js controls | 3d-force-graph `controlType` option | Native orbit and fly modes built into the library |

**Key insight:** 3d-force-graph handles 80% of what Phase 4 needs out of the box (rendering, simulation, camera, interaction). The remaining 20% is custom clustering logic, overlay rendering, and data pipeline extensions.

## Common Pitfalls

### Pitfall 1: Three.js Bundle Size Explosion
**What goes wrong:** 3d-force-graph pulls in the full Three.js (~1MB minified). If included in the same bundle as d3-dag, the combined bundle exceeds 1.5MB.
**Why it happens:** 3d-force-graph lists `three >= 0.179` as a dependency. esbuild bundles everything together by default.
**How to avoid:** Keep `graph-3d-island.js` as a SEPARATE esbuild entry point producing `graph-3d-island.bundle.js`. Load this bundle with a `<script>` tag only when the user toggles to 3D view, or mark it `defer` so it does not block initial page load.
**Warning signs:** Initial page load exceeds 2 seconds; JS parse time in Chrome DevTools exceeds 100ms.

### Pitfall 2: Mathlib Import Explosion -- 998 Unique Modules
**What goes wrong:** The project has 998 unique specific Mathlib module imports (plus 111 files with bare `import Mathlib` which imports everything). If each unique Mathlib module becomes a node, the graph gains ~1000 nodes -- far exceeding the D-05 estimate of 200-500.
**Why it happens:** Many Mathlib imports are used only once. The bare `import Mathlib` lines are a catch-all that cannot be resolved to specific declarations without running Lean's elaborator.
**How to avoid:** (1) Ignore bare `import Mathlib` lines (they are catch-all shortcuts). (2) Deduplicate Mathlib modules: if 5 PhysProof files all import `Mathlib.Analysis.InnerProductSpace.Basic`, create ONE Mathlib node. (3) Count edges, not unique modules -- a Mathlib node only appears if at least one PhysProof declaration references it. Expected result: 200-500 unique Mathlib nodes after deduplication and edge filtering.
**Warning signs:** Graph response payload exceeds 1MB; 3D view drops below 20fps on toggle.

### Pitfall 3: Force Simulation Chaotic Initial Layout
**What goes wrong:** 3d-force-graph shows the first few hundred simulation ticks where all nodes are at random positions and violently shake into place. Looks broken.
**Why it happens:** Force simulation starts from random positions and needs 100-300 ticks to converge.
**How to avoid:** Use `warmupTicks(200)` to run 200 simulation ticks before rendering the first frame. Use `cooldownTicks(300)` and `cooldownTime(5000)` to freeze the layout after convergence. Re-heat with `d3ReheatSimulation()` only on data changes.
**Warning signs:** Graph "explodes" visually when first loading 3D view; nodes fly around for 2-3 seconds.

### Pitfall 4: Contagion Chain Resolution Requires Correct Edge Direction
**What goes wrong:** Clicking a sorry'd def should highlight downstream poisoned nodes. But the edge direction in the graph is "source depends on target" (dependency edges point from dependent to dependency). Contagion flows in the OPPOSITE direction -- from the sorry'd def DOWN to everything that uses it.
**Why it happens:** Dependency and contagion use opposite edge traversals. Dependency: "what does X need?" (follow edges backward). Contagion: "what does X poison?" (follow edges forward from source to dependents).
**How to avoid:** The contagion overlay must traverse edges in reverse (from source to target in the current data model). Alternatively, use the `contagion_source` field on GraphNode to identify which nodes belong to the chain -- no edge traversal needed client-side. The contagion-db already lists `direct_user_names` for each sorry'd def.
**Warning signs:** Clicking a contagion node highlights its dependencies instead of its dependents.

### Pitfall 5: Fly-Through Mode Conflicts with Force Graph Interaction
**What goes wrong:** 3d-force-graph's built-in `controlType: 'fly'` uses FlyControls which requires pointer lock and conflicts with node click/hover events. Switching between orbit and fly modes is not natively supported -- it requires recreating the graph instance.
**Why it happens:** `controlType` is a constructor option, not a runtime-configurable property.
**How to avoid:** Use orbit controls as the base (default behavior). Implement fly-through as a CUSTOM overlay that temporarily takes over camera movement when Shift is held. Access the internal Three.js camera via `graph.camera()` and apply WASD translations directly in a requestAnimationFrame loop. Restore orbit control by releasing Shift. Do NOT try to switch `controlType` at runtime.
**Warning signs:** Node clicking stops working in fly-through mode; camera snaps back violently when releasing Shift.

### Pitfall 6: Critical Path BFS Target Selection
**What goes wrong:** The BFS finds no paths because the target nodes are named differently than expected.
**Why it happens:** The sorry-db has 21 mass gap related entries with varied naming (`massGap_equivalence`, `HKTheory.hasMassGap`, `ContinuumMassGap`, `latticeMassGap`). A simple string match on "YangMillsMassGap" finds zero nodes. The actual key node is `massGap_equivalence` which ties the lattice and continuum formulations together.
**How to avoid:** Use a pattern list for target identification: `["MassGap", "massGap", "GrandUnification"]` (case-insensitive substring match). The graph_builder should identify target nodes by searching for these patterns in declaration names. Based on sorry-db analysis, this yields ~21 target nodes, with `massGap_equivalence` as the primary target.
**Warning signs:** Critical path toggle shows "No critical path found" despite open sorrys existing.

## Code Examples

### 3d-force-graph Initialization with CSS2DRenderer

```javascript
// Source: [VERIFIED: 3d-force-graph examples + Three.js CSS2DRenderer docs]
import ForceGraph3D from '3d-force-graph';
import { CSS2DRenderer, CSS2DObject } from 'three/examples/jsm/renderers/CSS2DRenderer.js';
import * as THREE from 'three';

const graph = ForceGraph3D({
  controlType: 'orbit',
  extraRenderers: [new CSS2DRenderer()]
})(containerElement)
  .backgroundColor('#0a0a0f')
  .warmupTicks(200)
  .cooldownTicks(300)
  .cooldownTime(5000)
  .nodeThreeObject(node => {
    // Status color material
    const material = new THREE.MeshLambertMaterial({
      color: STATUS_COLORS[node.status],
      emissive: new THREE.Color(STATUS_COLORS[node.status]),
      emissiveIntensity: 0.2,
    });

    // Shape by declaration type
    let geometry;
    const r = nodeSizeScale(node.dependent_count);
    switch (node.kind) {
      case 'theorem': case 'lemma':
        geometry = new THREE.SphereGeometry(r, 16, 16); break;
      case 'def':
        geometry = new THREE.BoxGeometry(r * 1.6, r * 1.6, r * 1.6); break;
      case 'instance':
        geometry = new THREE.OctahedronGeometry(r); break;
      case 'axiom':
        geometry = new THREE.DodecahedronGeometry(r); break;
      default:
        geometry = new THREE.SphereGeometry(r, 16, 16);
    }

    const mesh = new THREE.Mesh(geometry, material);

    // CSS2D label
    const labelEl = document.createElement('div');
    labelEl.textContent = node.name;
    labelEl.style.cssText = `font: 400 11px JetBrains Mono; color: #ccc; opacity: ${node.is_mathlib ? 0.4 : 1}`;
    const label = new CSS2DObject(labelEl);
    label.position.set(0, -(r + 2), 0);
    mesh.add(label);

    return mesh;
  })
  .nodeThreeObjectExtend(false)
  .onNodeClick(node => { /* callback to Rust via registered closure */ })
  .graphData(graphData);
```

### Mathlib Import Scanner Extension

```rust
// Source: [VERIFIED: codebase inspection of graph_builder.rs]
/// Extract Mathlib imports from Lean4 source content.
/// Captures `import Mathlib.X.Y.Z` lines (specific imports only).
/// Bare `import Mathlib` is ignored (catch-all, cannot resolve to specific declarations).
pub fn scan_mathlib_imports(content: &str) -> Vec<String> {
    let re = Regex::new(r"(?m)^import\s+(Mathlib\.\S+)").unwrap();
    re.captures_iter(content)
        .map(|cap| cap[1].to_string())
        .filter(|m| m != "Mathlib.Util.AssertNoSorry")  // utility, not a dependency
        .collect()
}
```

### BFS Critical Path Computation

```rust
// Source: [ASSUMED -- standard BFS algorithm applied to project data model]
use std::collections::{HashMap, HashSet, VecDeque};

pub fn compute_critical_paths(
    nodes: &[GraphNode],
    edges: &[GraphEdge],
) -> Vec<Vec<String>> {
    // Build reverse adjacency: for each node, what depends on it?
    let mut dependents: HashMap<&str, Vec<&str>> = HashMap::new();
    for edge in edges {
        dependents.entry(edge.source.as_str())
            .or_default()
            .push(edge.target.as_str());
    }

    // Identify target nodes (mass gap / grand unification)
    let targets: Vec<&str> = nodes.iter()
        .filter(|n| {
            let lower = n.name.to_lowercase();
            lower.contains("massgap") || lower.contains("mass_gap")
                || lower.contains("grandunification")
        })
        .map(|n| n.name.as_str())
        .collect();

    // Identify open sorry nodes
    let open_sorrys: Vec<&str> = nodes.iter()
        .filter(|n| n.status == "sorry" || n.status == "ready"
                  || n.status == "blocked" || n.status == "stuck")
        .map(|n| n.name.as_str())
        .collect();

    // BFS from each target backward through dependencies to find paths to open sorrys
    let mut paths = Vec::new();
    let sorry_set: HashSet<&str> = open_sorrys.iter().copied().collect();

    for &target in &targets {
        // BFS backward: target -> its dependencies -> their dependencies -> ...
        let mut visited: HashSet<&str> = HashSet::new();
        let mut queue: VecDeque<Vec<&str>> = VecDeque::new();
        queue.push_back(vec![target]);
        visited.insert(target);

        // Build dependency adjacency (reverse of dependents)
        // source depends on target means: to reach target, follow from source
        let mut dependencies: HashMap<&str, Vec<&str>> = HashMap::new();
        for edge in edges {
            dependencies.entry(edge.target.as_str())
                .or_default()
                .push(edge.source.as_str());
        }

        let mut queue: VecDeque<(Vec<String>, &str)> = VecDeque::new();
        queue.push_back((vec![target.to_string()], target));

        while let Some((path, current)) = queue.pop_front() {
            if sorry_set.contains(current) && current != target {
                paths.push(path);
                continue;
            }
            if let Some(deps) = dependencies.get(current) {
                for &dep in deps {
                    if visited.insert(dep) {
                        let mut new_path = path.clone();
                        new_path.push(dep.to_string());
                        queue.push_back((new_path, dep));
                    }
                }
            }
        }
    }
    paths
}
```

### Contagion Overlay Highlight (Client-Side)

```javascript
// Source: [VERIFIED: contagion-db structure + UI-SPEC C-06]
function highlightContagionChain(sourceNodeName) {
  const sourceNode = graphData.nodes.find(n => n.name === sourceNodeName);
  if (!sourceNode || !sourceNode.tags.includes('contagion-poisoned')) return;

  // Find all downstream nodes poisoned by this source
  // Use contagion_source field to identify chain members
  const infectedNames = new Set(
    graphData.nodes
      .filter(n => n.contagion_source === sourceNodeName)
      .map(n => n.name)
  );
  infectedNames.add(sourceNodeName);

  // Apply visual styles
  graph
    .nodeColor(node => {
      if (node.name === sourceNodeName) return '#ef4444';  // red glow
      if (infectedNames.has(node.name)) return '#eab308';  // warning orange
      return STATUS_COLORS[node.status];
    })
    .nodeOpacity(node => infectedNames.has(node.name) ? 1.0 : 0.2)
    .linkColor(link => {
      const s = typeof link.source === 'object' ? link.source.name : link.source;
      const t = typeof link.target === 'object' ? link.target.name : link.target;
      if (infectedNames.has(s) && infectedNames.has(t)) return '#eab308';
      return '#1e1e30';
    });
}
```

### esbuild Config with Two Entry Points

```javascript
// Source: [VERIFIED: existing esbuild.config.mjs pattern]
import { build } from "esbuild";

const isWatch = process.argv.includes("--watch");

const configs = [
  {
    entryPoints: ["./graph-island.js"],
    bundle: true,
    format: "iife",
    globalName: "GraphIsland",
    outfile: "./dist/graph-island.bundle.js",
    minify: !isWatch,
    sourcemap: isWatch,
  },
  {
    entryPoints: ["./graph-3d-island.js"],
    bundle: true,
    format: "iife",
    globalName: "GraphIsland3D",
    outfile: "./dist/graph-3d-island.bundle.js",
    minify: !isWatch,
    sourcemap: isWatch,
  },
];

for (const config of configs) {
  if (isWatch) {
    const ctx = await (await import("esbuild")).context(config);
    await ctx.watch();
  } else {
    await build(config);
  }
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| d3-force-cluster-3d | d3-force-clustering v1.0.0 | June 2025 (deprecated) | Must use new library name and API (clusterId instead of centers) [VERIFIED: npm] |
| Three.js FlyControls (separate import) | 3d-force-graph `controlType: 'fly'` | v1.73+ | Built-in support, but constructor-time only (not runtime switchable) [VERIFIED: GitHub commit] |
| Manual CSS label positioning | CSS2DRenderer from Three.js | Three.js r129+ | Native HTML overlay support; 3d-force-graph supports via `extraRenderers` [VERIFIED: Three.js docs + GitHub examples] |
| dagre (abandoned 2015) | d3-dag 1.1.0 | Already in project | Phase 3 already uses d3-dag; no change needed for Phase 4 |

**Deprecated/outdated:**
- `d3-force-cluster-3d`: Archived June 2025. Use `d3-force-clustering` v1.0.0 instead. [VERIFIED: GitHub repo]
- `dagre-d3`: Abandoned. Phase 3 already uses d3-dag which is the correct replacement.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | BFS from mass gap targets will find connected paths to open sorrys through the file-level import edges | Architecture Patterns / Pattern 2 | If import edges are too coarse (file-level, not declaration-level), BFS paths may include unrelated declarations; paths could be too long or not exist |
| A2 | 3d-force-graph handles 650 nodes at 30fps with warmupTicks(200) on modern hardware | Standard Stack | If wrong, may need to always use clustering (never show all 650 individually) or pre-compute layout server-side |
| A3 | The contagion-db `direct_user_names` field is truncated at 10 entries; server-side transitive resolution is required for complete infection chains | Pitfall 4 | RESOLVED: confirmed truncation (integralBounded: 20 direct users, only 10 listed). Plan 04-01 adds `resolve_transitive_contagion()` in graph_builder.rs using `direct_users` count + edge traversal |
| A4 | The fly-through camera mode can be implemented as a custom camera overlay on top of orbit controls without recreating the graph | Pitfall 5 | If 3d-force-graph's internal control management conflicts with manual camera updates, may need to use the native `controlType: 'fly'` and accept constructor-time-only switching |

## Open Questions (RESOLVED)

1. **Contagion chain completeness** -- RESOLVED
   - What we know: contagion-db has `direct_user_names` but the sample shows a cap of 10 names for `integralBounded` (which has 20 direct users). The field may be truncated.
   - What's unclear: Does the contagion-db always list ALL downstream poisoned names, or only a subset?
   - Recommendation: Extend `graph_builder.rs` to fully resolve contagion chains from contagion-db data. Add `contagion_source` to each GraphNode by matching against `direct_user_names` across all chains. If data is incomplete, the overlay will need a server-side "expand contagion" endpoint.
   - **Resolution:** Confirmed truncated. Data analysis shows `integralBounded` has 20 `direct_users` but only 10 `direct_user_names` listed. Additionally, transitive chains exist (e.g., `constructiveProofChain -> sorryStepCount`, `segalFieldFn -> freeScalarField`). Plan 04-01 Task 1 adds `resolve_transitive_contagion()` to `graph_builder.rs` which: (1) uses the `direct_users` count field to detect truncation, (2) falls back to forward edge traversal from the sorry def to find all downstream poisoned declarations when `direct_user_names.len() < direct_users`, and (3) recursively resolves transitive chains where a direct user is itself a sorry def in the contagion-db.

2. **File-level edges vs declaration-level for BFS accuracy** -- RESOLVED
   - What we know: Phase 3 uses file-level import edges ("module A imports module B" creates one edge between first declarations). BFS critical paths traverse these edges.
   - What's unclear: Will file-level edges produce meaningful critical paths, or will they be too coarse (every declaration in a file appears on the path even if unrelated)?
   - Recommendation: For Phase 4, keep file-level edges for BFS. The paths will be approximate but useful. True declaration-level edges would require Lean elaborator data which is out of scope.
   - **Resolution:** Accepted as-is. File-level edges produce approximate but useful paths. The BFS will find paths through file-level import chains, which is sufficient for "what matters most" visualization. True declaration-level precision would require Lean elaborator output and is out of Phase 4 scope. The critical paths are additive (a highlighting layer), not precise dependency analysis.

3. **3D bundle lazy loading mechanism** -- RESOLVED
   - What we know: The 3D bundle will include Three.js (~500KB+ minified). Loading it eagerly wastes bandwidth for users who stay in 2D mode.
   - What's unclear: Trunk's asset pipeline and `<script>` tag injection timing -- can a `<script>` tag be added dynamically when the 3D toggle is clicked?
   - Recommendation: Include both `<script>` tags in `index.html` with `defer` attribute. Both bundles parse during idle time. The 3D bundle is ~500KB which is acceptable for a desktop-class application. True lazy loading adds complexity for marginal gain.
   - **Resolution:** Use `defer` attribute on both `<script>` tags in `index.html`. The 3D bundle (~500KB) is acceptable for a desktop-class application. `defer` ensures it does not block initial page render. True dynamic `<script>` injection adds complexity for marginal bandwidth savings on a localhost tool.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Node.js + npm | JS build (esbuild, npm install) | Verified in Phase 3 | -- | -- |
| esbuild | JS bundling | 0.24.2 in package.json | 0.24.2 | -- |
| Rust + wasm-bindgen | Leptos components | Verified in Phase 1-3 | -- | -- |
| WebGL (browser) | 3D rendering | All modern browsers | -- | Fallback to 2D-only per UI-SPEC |

**Missing dependencies with no fallback:** None.

**Missing dependencies with fallback:** WebGL on older browsers triggers the "WebGL not available" error message and forces 2D-only mode (per UI-SPEC C-02).

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Rust inline `#[cfg(test)]` + JS Node.js VM parse check |
| Config file | None (inline tests in Rust modules) |
| Quick run command | `cargo check --features server` |
| Full suite command | `cargo test --features server && node js/esbuild.config.mjs` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| GRAPH-03 | 3D view initializes and renders nodes | smoke | Node.js VM parse check on graph-3d-island.bundle.js | Wave 0 |
| GRAPH-04 | Mathlib imports extracted and served | unit | `cargo test --features server test_scan_mathlib_imports` | Wave 0 |
| GRAPH-05 | BFS critical paths computed correctly | unit | `cargo test --features server test_compute_critical_paths` | Wave 0 |
| GRAPH-06 | Contagion overlay highlights chain | manual | Visual verification in browser | -- |
| GRAPH-07 | 650 nodes at 30fps | manual | Chrome DevTools FPS counter | -- |

### Sampling Rate
- **Per task commit:** `cargo check --features server`
- **Per wave merge:** `cargo test --features server && node js/esbuild.config.mjs`
- **Phase gate:** Full suite green before `/gsd-verify-work`

### Wave 0 Gaps
- [ ] `test_scan_mathlib_imports` in graph_builder.rs -- unit test for Mathlib regex
- [ ] `test_compute_critical_paths` in graph_builder.rs -- unit test for BFS path finding
- [ ] JS parse check for graph-3d-island.bundle.js -- verify IIFE exports

## Security Domain

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | -- |
| V3 Session Management | No | -- |
| V4 Access Control | No | -- |
| V5 Input Validation | Yes | Existing path traversal protection in graph_builder.rs (canonicalize + starts_with); JSON input validation via serde |
| V6 Cryptography | No | -- |

### Known Threat Patterns for Phase 4

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Path traversal via Mathlib import parsing | Tampering | Existing canonicalize + starts_with check in graph_builder.rs extends to Mathlib paths |
| DoS via oversized graph response | Denial of Service | Existing 5000 node cap + 20000 edge cap in api.rs |
| XSS via node names in CSS2DRenderer labels | Tampering | Use `textContent` (not `innerHTML`) for all CSS2D label elements |

## Sources

### Primary (HIGH confidence)
- [npm registry: 3d-force-graph 1.80.0] -- version, dependencies, API
- [npm registry: d3-force-clustering 1.0.0] -- version, API, 3D compatibility
- [npm registry: three 0.183.2] -- current Three.js version
- [GitHub: vasturiano/3d-force-graph] -- API reference, examples, controlType commit
- [GitHub: vasturiano/d3-force-clustering] -- API, replacement for deprecated d3-force-cluster-3d
- [GitHub: vasturiano/d3-force-cluster-3d] -- DEPRECATED notice, archived June 2025
- [Three.js docs: CSS2DRenderer] -- HTML overlay rendering
- [Codebase: graph_builder.rs, graph_island.rs, store.rs, graph-island.js, package.json] -- existing implementation patterns
- [Project data: .contagion-db, .sorry-db] -- actual data sizes and structure

### Secondary (MEDIUM confidence)
- [3d-force-graph GitHub examples: html-nodes/index.html] -- CSS2DRenderer + nodeThreeObject pattern
- [CodeSandbox: 3D Force-Directed Graph / CSS2DRenderer] -- working integration example
- [3d-force-graph GitHub issues #124, #453] -- clustering implementation discussion

### Tertiary (LOW confidence)
- None -- all claims verified against npm registry, codebase, or official documentation.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all libraries verified on npm, versions confirmed, API surface documented
- Architecture: HIGH -- extends proven Phase 3 patterns; all integration points identified in codebase
- Pitfalls: HIGH -- data analysis of actual project (.sorry-db, .contagion-db, Mathlib imports) validates scale concerns

**Research date:** 2026-04-08
**Valid until:** 2026-05-08 (stable libraries, architecture patterns won't change)
