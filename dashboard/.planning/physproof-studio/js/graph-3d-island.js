// graph-3d-island.js -- 3D force-directed graph rendering engine for PhysProof Studio
// Implements 3d-force-graph with shape-encoded nodes, orbit/fly-through camera,
// Mathlib/critical-path/contagion overlays, and hierarchical clustering.
// Exports 12 interop functions for wasm-bindgen bridge from Leptos.

import ForceGraph3D from "3d-force-graph";
import { CSS2DRenderer, CSS2DObject } from "three/examples/jsm/renderers/CSS2DRenderer.js";
import * as THREE from "three";

// ===// Status colors (matching 2D engine exactly)
const STATUS_COLORS = {
  proved: "#22c55e",
  ready: "#3b82f6",
  blocked: "#ef4444",
  stuck: "#eab308",
  sorry: "#6b7280",
};

// ===// Accent and surface colors
const ACCENT_CYAN = "#00d4ff";
const ACCENT_MAGENTA = "#ff00d4";
const WARNING = "#eab308";
const SURFACE_VOID = "#0a0a0f";
const SURFACE_DARK = "#0d0d14";
const SURFACE_MID = "#141420";
const SURFACE_LIGHT = "#1a1a2e";
const BORDER_DIM = "#1e1e30";
const TEXT_PRIMARY = "#cccccc";
const TEXT_BRIGHT = "#eeeeee";
const TEXT_DIM = "#444444";
const TEXT_MUTED = "#888888";

// ===// Clustering thresholds (camera distance)
const CLUSTER_THRESHOLD = 500;
const EXPAND_THRESHOLD = 200;

// ===// Node size scale: dependent_count -> radius (UI-SPEC C-02)
function nodeSizeScale(dependentCount) {
  if (dependentCount === 0) return 2.0;
  if (dependentCount <= 5) return 2.5;
  if (dependentCount <= 15) return 3.5;
  if (dependentCount <= 50) return 4.5;
  return 5.0;
}

// ===// Global graph state
let state = {
  graph: null,
  container: null,
  graphData: null,
  selectedNode: null,
  highlightedNodes: new Set(),
  criticalPathNodes: new Set(),
  criticalPathEdges: new Set(),
  criticalPathLights: [],
  contagionSource: null,
  contagionInfected: new Set(),
  mathlibVisible: false,
  criticalPathVisible: false,
  flyThroughActive: false,
  flySpeed: 2.0,
  flySpeedMultiplier: 1.0,
  keysDown: new Set(),
  clustered: false,
  clusterMap: new Map(),
  clusterCenters: new Map(),
  clusterSpheres: [],
  animFrameId: null,
  hudElement: null,
  callbacks: { onSelect: null, onDeselect: null, onDoubleClick: null },
};

// ===// Disposed geometry/material tracking for memory management (T-04-07)
let disposables = [];

function trackDisposable(obj) {
  disposables.push(obj);
}

function disposeTracked() {
  for (var i = 0; i < disposables.length; i++) {
    if (disposables[i] && typeof disposables[i].dispose === "function") {
      disposables[i].dispose();
    }
  }
  disposables = [];
}

// ===// Build 3D node geometry per D-04 and UI-SPEC C-02
function buildNodeGeometry(node) {
  var radius = nodeSizeScale(node.dependent_count || 0);
  var statusColor = STATUS_COLORS[node.status] || STATUS_COLORS.sorry;
  var isSelected = state.selectedNode === node.name;
  var isMathlib = node.is_mathlib;

  // Mathlib nodes: uniform small spheres at 40% opacity (D-06)
  if (isMathlib) {
    var mathlibGeo = new THREE.SphereGeometry(1.5, 12, 12);
    var mathlibMat = new THREE.MeshLambertMaterial({
      color: "#666666",
      transparent: true,
      opacity: 0.4,
      emissive: "#666666",
      emissiveIntensity: 0.1,
    });
    trackDisposable(mathlibGeo);
    trackDisposable(mathlibMat);
    return new THREE.Mesh(mathlibGeo, mathlibMat);
  }

  // PhysProof nodes: shape encodes declaration type
  var geometry;
  var kind = node.kind || "theorem";

  if (kind === "theorem" || kind === "lemma") {
    geometry = new THREE.SphereGeometry(radius, 16, 16);
  } else if (kind === "def") {
    var side = radius * 1.6;
    geometry = new THREE.BoxGeometry(side, side, side);
  } else if (kind === "instance") {
    geometry = new THREE.OctahedronGeometry(radius);
  } else if (kind === "axiom") {
    geometry = new THREE.DodecahedronGeometry(radius);
  } else {
    geometry = new THREE.SphereGeometry(radius, 16, 16);
  }

  trackDisposable(geometry);

  var emissiveColor = isSelected ? ACCENT_CYAN : statusColor;
  var emissiveIntensity = isSelected ? 0.6 : 0.2;

  // Highlight state adjustments
  if (state.highlightedNodes.size > 0 && !state.highlightedNodes.has(node.name)) {
    emissiveIntensity = 0.05;
  }

  var material = new THREE.MeshLambertMaterial({
    color: statusColor,
    emissive: emissiveColor,
    emissiveIntensity: emissiveIntensity,
    transparent: true,
    opacity: getNodeOpacity(node),
  });
  trackDisposable(material);

  var mesh = new THREE.Mesh(geometry, material);

  // Contagion badge (D-12) — only for selected node (avoid DOM bloat)
  if (isSelected && node.tags && node.tags.indexOf("contagion-poisoned") !== -1) {
    var badge = createContagionBadge();
    badge.position.set(radius * 0.8, radius * 0.8, 0);
    mesh.add(badge);
  }

  return mesh;
}

// ===// Compute node opacity based on overlay states
function getNodeOpacity(node) {
  // Contagion highlighting dims non-infected nodes
  if (state.contagionSource !== null) {
    if (node.name === state.contagionSource) return 1.0;
    if (state.contagionInfected.has(node.name)) return 1.0;
    return 0.2;
  }
  // Highlight set dims non-highlighted
  if (state.highlightedNodes.size > 0) {
    return state.highlightedNodes.has(node.name) ? 1.0 : 0.3;
  }
  return 1.0;
}

// ===// Create CSS2D label for a node
function createNodeLabel(name, isMathlib) {
  var labelDiv = document.createElement("div");
  labelDiv.textContent = name;
  labelDiv.style.fontFamily = "JetBrains Mono, monospace";
  labelDiv.style.fontSize = "11px";
  labelDiv.style.color = isMathlib ? TEXT_DIM : TEXT_PRIMARY;
  labelDiv.style.opacity = isMathlib ? "0.4" : "0.8";
  labelDiv.style.pointerEvents = "none";
  labelDiv.style.whiteSpace = "nowrap";
  labelDiv.style.textShadow = "0 0 3px " + SURFACE_VOID;
  var label = new CSS2DObject(labelDiv);
  label.position.set(0, -3, 0);
  return label;
}

// ===// Create contagion warning badge (D-12)
function createContagionBadge() {
  var badgeDiv = document.createElement("div");
  badgeDiv.style.width = "12px";
  badgeDiv.style.height = "12px";
  badgeDiv.style.borderRadius = "50%";
  badgeDiv.style.backgroundColor = WARNING;
  badgeDiv.style.display = "flex";
  badgeDiv.style.alignItems = "center";
  badgeDiv.style.justifyContent = "center";
  badgeDiv.style.fontSize = "8px";
  badgeDiv.style.color = SURFACE_VOID;
  badgeDiv.style.pointerEvents = "none";
  badgeDiv.textContent = "\u26A0";
  var badge = new CSS2DObject(badgeDiv);
  return badge;
}

// ===// Escape HTML for safe tooltip rendering
function escapeHtml(str) {
  return String(str).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

// ===// Link color function based on overlay states
function linkColorFn(link) {
  var edgeKey = link.source.name + "->" + link.target.name;
  var reverseKey = link.target.name + "->" + link.source.name;

  // Critical path overlay
  if (state.criticalPathVisible) {
    if (state.criticalPathEdges.has(edgeKey) || state.criticalPathEdges.has(reverseKey)) {
      return ACCENT_MAGENTA;
    }
  }

  // Contagion overlay
  if (state.contagionSource !== null) {
    var srcName = typeof link.source === "object" ? link.source.name : link.source;
    var tgtName = typeof link.target === "object" ? link.target.name : link.target;
    if ((srcName === state.contagionSource || state.contagionInfected.has(srcName)) &&
        state.contagionInfected.has(tgtName)) {
      return WARNING;
    }
  }

  // Mathlib edges dimmed
  var srcNode = typeof link.source === "object" ? link.source : null;
  var tgtNode = typeof link.target === "object" ? link.target : null;
  if (srcNode && tgtNode && (srcNode.is_mathlib || tgtNode.is_mathlib)) {
    return BORDER_DIM;
  }

  return BORDER_DIM;
}

// ===// Link width function
function linkWidthFn(link) {
  var edgeKey = link.source.name + "->" + link.target.name;
  var reverseKey = link.target.name + "->" + link.source.name;

  if (state.criticalPathVisible &&
      (state.criticalPathEdges.has(edgeKey) || state.criticalPathEdges.has(reverseKey))) {
    return 2.5;
  }

  if (state.contagionSource !== null) {
    var srcName = typeof link.source === "object" ? link.source.name : link.source;
    var tgtName = typeof link.target === "object" ? link.target.name : link.target;
    if ((srcName === state.contagionSource || state.contagionInfected.has(srcName)) &&
        state.contagionInfected.has(tgtName)) {
      return 2.0;
    }
  }

  return 0.5;
}

// ===// Link opacity function
function linkOpacityFn(link) {
  var srcNode = typeof link.source === "object" ? link.source : null;
  var tgtNode = typeof link.target === "object" ? link.target : null;

  if (srcNode && tgtNode && (srcNode.is_mathlib || tgtNode.is_mathlib)) {
    return 0.2;
  }

  if (state.contagionSource !== null) {
    var srcName = typeof link.source === "object" ? link.source.name : link.source;
    var tgtName = typeof link.target === "object" ? link.target.name : link.target;
    if (srcName === state.contagionSource || state.contagionInfected.has(srcName) ||
        state.contagionInfected.has(tgtName)) {
      return 0.8;
    }
    return 0.1;
  }

  return 0.5;
}

// ===// Handle node click
function handleNodeClick(node, event) {
  if (!node) {
    // Clicked background -- deselect
    if (state.selectedNode) {
      state.selectedNode = null;
      refreshNodeMaterials();
      if (state.callbacks.onDeselect) {
        state.callbacks.onDeselect();
      }
    }
    return;
  }

  // If node is contagion-poisoned and has a contagion_source, highlight the chain
  if (node.tags && node.tags.indexOf("contagion-poisoned") !== -1 && node.contagion_source) {
    highlight3DContagion(node.contagion_source);
  }

  var prevSelected = state.selectedNode;
  state.selectedNode = node.name;
  refreshNodeMaterials();

  if (state.callbacks.onSelect) {
    state.callbacks.onSelect(node.name);
  }
}

// ===// Handle node hover
function handleNodeHover(node) {
  if (!state.container) return;
  state.container.style.cursor = node
    ? (state.flyThroughActive ? "crosshair" : "pointer")
    : (state.flyThroughActive ? "crosshair" : "grab");
}

// ===// Handle node double-click: fly camera to node
function handleNodeDoubleClick(node) {
  if (!node || !state.graph) return;

  state.graph.cameraPosition(
    { x: node.x, y: node.y, z: (node.z || 0) + 80 },
    node,
    500
  );

  if (state.callbacks.onDoubleClick) {
    state.callbacks.onDoubleClick(node.name);
  }
}

// ===// Refresh all node materials (selection, highlight, contagion states)
function refreshNodeMaterials() {
  if (!state.graph) return;
  state.graph.nodeThreeObject(buildNodeGeometry);
  state.graph.refresh();
}

// ===// Build cluster map from node file paths
function buildClusterMap(nodes) {
  state.clusterMap.clear();
  for (var i = 0; i < nodes.length; i++) {
    var node = nodes[i];
    var module;
    if (node.is_mathlib && node.mathlib_module) {
      // Mathlib: top-level module (e.g., "Mathlib.Analysis")
      var parts = node.mathlib_module.split(".");
      module = parts.length >= 2 ? parts[0] + "." + parts[1] : node.mathlib_module;
    } else if (node.file) {
      // PhysProof: extract module from file path
      var fileParts = node.file.split("/");
      var leanIdx = -1;
      for (var j = 0; j < fileParts.length; j++) {
        if (fileParts[j] === "PhysProof") { leanIdx = j; break; }
      }
      if (leanIdx >= 0 && leanIdx + 1 < fileParts.length) {
        module = fileParts[leanIdx + 1];
      } else {
        module = fileParts[fileParts.length - 2] || "Unknown";
      }
    } else {
      module = "Unknown";
    }
    state.clusterMap.set(node.name, module);
  }
}

// ===// Compute critical path sets from graph data
function buildCriticalPathSets() {
  state.criticalPathNodes.clear();
  state.criticalPathEdges.clear();

  if (!state.graphData || !state.graphData.critical_paths) return;

  var paths = state.graphData.critical_paths;
  for (var i = 0; i < paths.length; i++) {
    var path = paths[i];
    for (var j = 0; j < path.length; j++) {
      state.criticalPathNodes.add(path[j]);
      if (j + 1 < path.length) {
        state.criticalPathEdges.add(path[j] + "->" + path[j + 1]);
      }
    }
  }
}

// ===// Filter graph data based on current visibility state
function getFilteredData() {
  if (!state.graphData) return { nodes: [], links: [] };

  var nodes = [];
  var nodeNames = new Set();
  for (var i = 0; i < state.graphData.nodes.length; i++) {
    var node = state.graphData.nodes[i];
    if (node.is_mathlib && !state.mathlibVisible) continue;
    nodes.push(Object.assign({}, node));
    nodeNames.add(node.name);
  }

  var links = [];
  if (state.graphData.edges) {
    for (var j = 0; j < state.graphData.edges.length; j++) {
      var edge = state.graphData.edges[j];
      var src = edge.source || edge.from;
      var tgt = edge.target || edge.to;
      if (nodeNames.has(src) && nodeNames.has(tgt)) {
        links.push({ source: src, target: tgt });
      }
    }
  }

  return { nodes: nodes, links: links };
}

// ===// Set up lighting per UI-SPEC C-02
function setupLighting(scene) {
  var ambient = new THREE.AmbientLight(SURFACE_LIGHT, 0.3);
  scene.add(ambient);

  var directional = new THREE.DirectionalLight("#cccccc", 0.6);
  directional.position.set(100, 200, 100);
  scene.add(directional);
}

// ===// Create fly-through HUD element
function createFlyHUD() {
  if (state.hudElement) return;

  var hud = document.createElement("div");
  hud.id = "fly-hud";
  hud.style.position = "absolute";
  hud.style.bottom = "12px";
  hud.style.left = "12px";
  hud.style.fontFamily = "JetBrains Mono, monospace";
  hud.style.fontSize = "11px";
  hud.style.fontWeight = "600";
  hud.style.color = TEXT_MUTED;
  hud.style.padding = "4px 8px";
  hud.style.background = "rgba(10, 10, 15, 0.7)";
  hud.style.borderRadius = "4px";
  hud.style.pointerEvents = "none";
  hud.style.display = "none";
  hud.textContent = "FLY [1.0x]";
  state.container.appendChild(hud);
  state.hudElement = hud;
}

// ===// Update fly HUD display
function updateFlyHUD() {
  if (state.hudElement) {
    if (state.flyThroughActive) {
      state.hudElement.style.display = "block";
      state.hudElement.textContent = "FLY [" + state.flySpeedMultiplier.toFixed(1) + "x]";
    } else {
      state.hudElement.style.display = "none";
    }
  }
}

// ===// Fly-through movement in animation loop
function processFlyMovement() {
  if (!state.flyThroughActive || !state.graph) return;

  var camera = state.graph.camera();
  var speed = state.flySpeed * state.flySpeedMultiplier;

  if (state.keysDown.has("KeyW") || state.keysDown.has("w")) {
    camera.translateZ(-speed);
  }
  if (state.keysDown.has("KeyS") || state.keysDown.has("s")) {
    camera.translateZ(speed);
  }
  if (state.keysDown.has("KeyA") || state.keysDown.has("a")) {
    camera.translateX(-speed);
  }
  if (state.keysDown.has("KeyD") || state.keysDown.has("d")) {
    camera.translateX(speed);
  }
  if (state.keysDown.has("Space") || state.keysDown.has(" ")) {
    camera.translateY(speed);
  }
  if (state.keysDown.has("ControlLeft") || state.keysDown.has("Control")) {
    camera.translateY(-speed);
  }
}

// ===// Keyboard event setup
function setupKeyboardControls() {
  if (!state.container) return;

  // Make container focusable
  state.container.tabIndex = 0;
  state.container.style.outline = "none";

  state.container.addEventListener("keydown", function(e) {
    state.keysDown.add(e.code);
    state.keysDown.add(e.key);

    // Fly-through toggle via Shift
    if (e.key === "Shift" && !state.flyThroughActive) {
      set3DFlyThrough(true);
      e.preventDefault();
      return;
    }

    // Fly-through movement keys (prevent default only when active)
    if (state.flyThroughActive) {
      if (["KeyW", "KeyA", "KeyS", "KeyD", "Space", "ControlLeft"].indexOf(e.code) !== -1) {
        e.preventDefault();
        return;
      }
    }

    // Camera controls (orbit mode)
    if (!state.flyThroughActive && state.graph) {
      if (e.key === "Home") {
        fit3DToView();
        e.preventDefault();
      } else if (e.key === "f" || e.key === "F") {
        if (state.selectedNode) focus3DNode(state.selectedNode);
        e.preventDefault();
      } else if (e.key === "+" || e.key === "=") {
        var cam = state.graph.camera();
        var pos = cam.position.clone();
        pos.multiplyScalar(0.9);
        state.graph.cameraPosition(pos, null, 200);
        e.preventDefault();
      } else if (e.key === "-" || e.key === "_") {
        var cam2 = state.graph.camera();
        var pos2 = cam2.position.clone();
        pos2.multiplyScalar(1.1);
        state.graph.cameraPosition(pos2, null, 200);
        e.preventDefault();
      } else if (e.key === "ArrowUp") {
        var cam3 = state.graph.camera();
        var pos3 = cam3.position.clone();
        pos3.y += 50;
        state.graph.cameraPosition(pos3, null, 200);
        e.preventDefault();
      } else if (e.key === "ArrowDown") {
        var cam4 = state.graph.camera();
        var pos4 = cam4.position.clone();
        pos4.y -= 50;
        state.graph.cameraPosition(pos4, null, 200);
        e.preventDefault();
      } else if (e.key === "ArrowLeft") {
        var cam5 = state.graph.camera();
        var pos5 = cam5.position.clone();
        pos5.x -= 50;
        state.graph.cameraPosition(pos5, null, 200);
        e.preventDefault();
      } else if (e.key === "ArrowRight") {
        var cam6 = state.graph.camera();
        var pos6 = cam6.position.clone();
        pos6.x += 50;
        state.graph.cameraPosition(pos6, null, 200);
        e.preventDefault();
      }
    }
  });

  state.container.addEventListener("keyup", function(e) {
    state.keysDown.delete(e.code);
    state.keysDown.delete(e.key);

    // Shift release exits fly-through
    if (e.key === "Shift" && state.flyThroughActive) {
      set3DFlyThrough(false);
      e.preventDefault();
    }
  });

  // Scroll adjusts fly speed multiplier when in fly mode
  state.container.addEventListener("wheel", function(e) {
    if (state.flyThroughActive) {
      e.preventDefault();
      if (e.deltaY < 0) {
        state.flySpeedMultiplier = Math.min(3.0, state.flySpeedMultiplier + 0.25);
      } else {
        state.flySpeedMultiplier = Math.max(0.5, state.flySpeedMultiplier - 0.25);
      }
      updateFlyHUD();
    }
  }, { passive: false });
}

// ===// Animation loop for clustering check and fly movement
function animationLoop() {
  processFlyMovement();
  checkClustering();
  state.animFrameId = requestAnimationFrame(animationLoop);
}

// ===// Camera-distance clustering check (Pattern 3)
function checkClustering() {
  if (!state.graph) return;

  var cam = state.graph.camera();
  var camDist = cam.position.length();

  // Auto-clustering disabled: with 2000+ nodes the cluster spheres
  // overlap and produce an illegible view. Individual nodes with
  // hover labels are more useful.
}

// ===// Collapse nodes into module-level cluster spheres (UI-SPEC C-03)
function collapseIntoClusters() {
  if (state.clustered || !state.graphData) return;
  state.clustered = true;

  // Group nodes by cluster module
  var clusters = new Map();
  var currentNodes = state.graphData.nodes;
  for (var i = 0; i < currentNodes.length; i++) {
    var node = currentNodes[i];
    if (node.is_mathlib && !state.mathlibVisible) continue;
    var mod = state.clusterMap.get(node.name) || "Unknown";
    if (!clusters.has(mod)) {
      clusters.set(mod, { nodes: [], statuses: {}, sumX: 0, sumY: 0, sumZ: 0 });
    }
    var cluster = clusters.get(mod);
    cluster.nodes.push(node);
    cluster.statuses[node.status] = (cluster.statuses[node.status] || 0) + 1;
    cluster.sumX += (node.x || 0);
    cluster.sumY += (node.y || 0);
    cluster.sumZ += (node.z || 0);
  }

  // Build cluster nodes and store centers
  var clusterNodes = [];
  var clusterIdx = 0;
  state.clusterCenters.clear();

  clusters.forEach(function(cluster, modName) {
    var count = cluster.nodes.length;
    var cx = cluster.sumX / count;
    var cy = cluster.sumY / count;
    var cz = cluster.sumZ / count;
    state.clusterCenters.set(modName, { x: cx, y: cy, z: cz });

    // Dominant status for cluster color
    var dominantStatus = "sorry";
    var maxCount = 0;
    for (var status in cluster.statuses) {
      if (cluster.statuses[status] > maxCount) {
        maxCount = cluster.statuses[status];
        dominantStatus = status;
      }
    }

    clusterNodes.push({
      name: "__cluster__" + modName,
      _isCluster: true,
      _clusterModule: modName,
      _clusterCount: count,
      _dominantStatus: dominantStatus,
      kind: "cluster",
      status: dominantStatus,
      dependent_count: count,
      tags: [],
      x: cx, y: cy, z: cz,
      fx: cx, fy: cy, fz: cz,
    });
    clusterIdx++;
  });

  // Build inter-cluster edges
  var clusterEdgeSet = new Set();
  var clusterLinks = [];
  if (state.graphData.edges) {
    for (var j = 0; j < state.graphData.edges.length; j++) {
      var edge = state.graphData.edges[j];
      var srcMod = state.clusterMap.get(edge.source || edge.from);
      var tgtMod = state.clusterMap.get(edge.target || edge.to);
      if (srcMod && tgtMod && srcMod !== tgtMod) {
        var ek = srcMod + "->" + tgtMod;
        if (!clusterEdgeSet.has(ek)) {
          clusterEdgeSet.add(ek);
          clusterLinks.push({
            source: "__cluster__" + srcMod,
            target: "__cluster__" + tgtMod,
          });
        }
      }
    }
  }

  // Override nodeThreeObject for cluster mode
  state.graph
    .nodeThreeObject(function(node) {
      if (node._isCluster) return buildClusterSphere(node);
      return buildNodeGeometry(node);
    })
    .graphData({ nodes: clusterNodes, links: clusterLinks });
}

// ===// Build cluster sphere geometry (UI-SPEC C-03)
function buildClusterSphere(node) {
  var count = node._clusterCount || 1;
  var clusterRadius = Math.max(8, Math.min(20, 8 + count * 0.15));
  var statusColor = STATUS_COLORS[node._dominantStatus] || STATUS_COLORS.sorry;

  var geo = new THREE.SphereGeometry(clusterRadius, 24, 24);
  var mat = new THREE.MeshLambertMaterial({
    color: statusColor,
    transparent: true,
    opacity: 0.15,
    wireframe: true,
    emissive: statusColor,
    emissiveIntensity: 0.1,
  });
  trackDisposable(geo);
  trackDisposable(mat);

  var mesh = new THREE.Mesh(geo, mat);

  // Cluster label
  var labelDiv = document.createElement("div");
  labelDiv.style.textAlign = "center";
  labelDiv.style.pointerEvents = "none";

  var nameSpan = document.createElement("div");
  nameSpan.textContent = node._clusterModule;
  nameSpan.style.fontFamily = "JetBrains Mono, monospace";
  nameSpan.style.fontSize = "13px";
  nameSpan.style.fontWeight = "600";
  nameSpan.style.color = TEXT_BRIGHT;
  labelDiv.appendChild(nameSpan);

  var countSpan = document.createElement("div");
  countSpan.textContent = "(" + count + " nodes)";
  countSpan.style.fontFamily = "JetBrains Mono, monospace";
  countSpan.style.fontSize = "11px";
  countSpan.style.color = TEXT_MUTED;
  labelDiv.appendChild(countSpan);

  var label = new CSS2DObject(labelDiv);
  label.position.set(0, -clusterRadius - 3, 0);
  mesh.add(label);

  return mesh;
}

// ===// Expand clusters back to individual nodes (UI-SPEC C-03)
function expandFromClusters() {
  if (!state.clustered || !state.graphData) return;
  state.clustered = false;

  // Restore individual nodes and original nodeThreeObject
  state.graph
    .nodeThreeObject(buildNodeGeometry)
    .graphData(getFilteredData());

  // Reheat simulation
  if (state.graph.d3ReheatSimulation) {
    state.graph.d3ReheatSimulation();
  }
}

// ===// Remove critical path lights from scene
function removeCriticalPathLights() {
  var scene = state.graph ? state.graph.scene() : null;
  if (!scene) return;

  for (var i = 0; i < state.criticalPathLights.length; i++) {
    scene.remove(state.criticalPathLights[i]);
  }
  state.criticalPathLights = [];
}

// ===// Add critical path point lights at node positions
function addCriticalPathLights() {
  if (!state.graph) return;
  var scene = state.graph.scene();
  if (!scene) return;

  var data = state.graph.graphData();
  if (!data || !data.nodes) return;

  // Determine Yang-Mills target nodes
  var ymTargets = new Set();
  if (state.graphData && state.graphData.critical_paths) {
    for (var i = 0; i < state.graphData.critical_paths.length; i++) {
      var path = state.graphData.critical_paths[i];
      if (path.length > 0) {
        ymTargets.add(path[0]);
      }
    }
  }

  for (var j = 0; j < data.nodes.length; j++) {
    var node = data.nodes[j];
    if (!state.criticalPathNodes.has(node.name)) continue;

    var isTarget = ymTargets.has(node.name);
    var intensity = isTarget ? 1.0 : 0.5;
    var distance = isTarget ? 25 : 15;

    var light = new THREE.PointLight(ACCENT_MAGENTA, intensity, distance);
    light.position.set(node.x || 0, node.y || 0, node.z || 0);
    scene.add(light);
    state.criticalPathLights.push(light);
  }
}

// ===// Initialize 3D graph (main entry point)
export function init3DGraph(container, graphDataJson) {
  console.log("[3D] init3DGraph called, container:", container.clientWidth + "x" + container.clientHeight);
  state.container = container;
  state.graphData = JSON.parse(graphDataJson);
  console.log("[3D] parsed", state.graphData.nodes.length, "nodes,", (state.graphData.edges || []).length, "edges");

  // Build cluster map
  buildClusterMap(state.graphData.nodes);

  // Build critical path data
  buildCriticalPathSets();

  // If container has dimensions, create immediately. Otherwise defer via
  // ResizeObserver until the container becomes visible (display:none -> block).
  if (container.clientWidth > 0 && container.clientHeight > 0) {
    createGraph();
  } else {
    console.log("[3D] container hidden, deferring via ResizeObserver");
    var observer = new ResizeObserver(function(entries) {
      for (var i = 0; i < entries.length; i++) {
        var cr = entries[i].contentRect;
        if (cr.width > 0 && cr.height > 0) {
          console.log("[3D] container visible:", cr.width + "x" + cr.height);
          observer.disconnect();
          createGraph();
          break;
        }
      }
    });
    observer.observe(container);
  }
}

// ===// Actually create the ForceGraph3D (called when container has real dimensions)
function createGraph() {
  if (state.graph) return; // already created

  var container = state.container;
  var filteredData = getFilteredData();

  // Set ARIA attributes (T-04-06 accessibility)
  container.setAttribute("role", "img");
  container.setAttribute("aria-label", "3D dependency graph of project declarations");

  // Create ForceGraph3D (per RESEARCH Pattern 1)
  state.graph = ForceGraph3D({ controlType: "orbit" })
    (container)
    .backgroundColor(SURFACE_VOID)
    .warmupTicks(50)
    .cooldownTicks(200)
    .cooldownTime(8000)
    .nodeThreeObject(buildNodeGeometry)
    .nodeThreeObjectExtend(false)
    .nodeId("name")
    .nodeLabel(function(node) {
      var status = node.status || "unknown";
      var kind = node.kind || "unknown";
      var deps = node.dependent_count || 0;
      return "<div style=\"font-family:JetBrains Mono,monospace;font-size:12px;background:rgba(10,10,15,0.9);color:#eee;padding:6px 10px;border-radius:4px;border:1px solid #2a2a44;max-width:400px;\">"
        + "<b>" + escapeHtml(node.name) + "</b><br>"
        + "<span style=\"color:#888;\">" + kind + " | " + status + " | " + deps + " deps</span>"
        + "</div>";
    })
    .nodeVisibility(function(node) {
      return !node.is_mathlib || state.mathlibVisible;
    })
    .linkColor(linkColorFn)
    .linkWidth(linkWidthFn)
    .linkOpacity(linkOpacityFn)
    .linkSource("source")
    .linkTarget("target")
    .onNodeClick(handleNodeClick)
    .onNodeHover(handleNodeHover)
    .onNodeRightClick(handleNodeDoubleClick)
    .graphData(filteredData);

  console.log("[3D] ForceGraph3D created, nodes:", filteredData.nodes.length, "links:", filteredData.links.length);

  // Set up scene lighting
  var scene = state.graph.scene();
  if (scene) {
    setupLighting(scene);
  }

  // Create fly-through HUD
  createFlyHUD();

  // Set up keyboard controls
  setupKeyboardControls();

  // Start animation loop
  state.animFrameId = requestAnimationFrame(animationLoop);
}

// ===// Update graph data with new JSON
export function update3DGraphData(graphDataJson) {
  if (!state.graph) return;

  var newData;
  try {
    newData = JSON.parse(graphDataJson);
  } catch (e) {
    return;
  }
  var oldData = state.graphData;
  state.graphData = newData;

  // Rebuild cluster map and critical paths
  buildClusterMap(newData.nodes);
  buildCriticalPathSets();

  // Detect structural vs status-only change
  var isStructural = false;
  if (!oldData || oldData.nodes.length !== newData.nodes.length) {
    isStructural = true;
  } else {
    var oldNames = new Set();
    for (var i = 0; i < oldData.nodes.length; i++) {
      oldNames.add(oldData.nodes[i].name);
    }
    for (var j = 0; j < newData.nodes.length; j++) {
      if (!oldNames.has(newData.nodes[j].name)) {
        isStructural = true;
        break;
      }
    }
  }

  // Dispose old geometries/materials
  disposeTracked();

  // Update critical path lights
  if (state.criticalPathVisible) {
    removeCriticalPathLights();
    addCriticalPathLights();
  }

  if (state.clustered) {
    // Re-collapse with new data
    state.clustered = false;
    collapseIntoClusters();
  } else {
    var filteredData = getFilteredData();
    state.graph.graphData(filteredData);
    if (isStructural && state.graph.d3ReheatSimulation) {
      state.graph.d3ReheatSimulation();
    }
  }
}

// ===// Set highlighted node names from JSON array
export function set3DHighlightedNodes(namesJson) {
  var names;
  try {
    names = JSON.parse(namesJson);
  } catch (e) {
    return;
  }
  state.highlightedNodes.clear();
  for (var i = 0; i < names.length; i++) {
    state.highlightedNodes.add(names[i]);
  }
  refreshNodeMaterials();
}

// ===// Select a node by name
export function select3DNode(nodeName) {
  state.selectedNode = nodeName;
  refreshNodeMaterials();

  // Fly camera to the selected node neighborhood
  if (state.graph) {
    var data = state.graph.graphData();
    if (data && data.nodes) {
      for (var i = 0; i < data.nodes.length; i++) {
        if (data.nodes[i].name === nodeName) {
          var node = data.nodes[i];
          state.graph.cameraPosition(
            { x: node.x, y: node.y, z: (node.z || 0) + 80 },
            node,
            500
          );
          break;
        }
      }
    }
  }

  if (state.callbacks.onSelect) {
    state.callbacks.onSelect(nodeName);
  }
}

// ===// Clear current selection
export function clear3DSelection() {
  state.selectedNode = null;
  state.highlightedNodes.clear();
  refreshNodeMaterials();
}

// ===// Fit all visible nodes into view
export function fit3DToView() {
  if (state.graph) {
    state.graph.zoomToFit(400);
  }
}

// ===// Resize 3D graph to match container dimensions (called on view mode switch)
export function resize3DGraph() {
  if (!state.graph || !state.container) return;
  var w = state.container.clientWidth;
  var h = state.container.clientHeight;
  if (w > 0 && h > 0) {
    state.graph.width(w).height(h);
    // Re-fit after resize so the graph is visible
    setTimeout(function() {
      state.graph.zoomToFit(300);
    }, 100);
  }
}

// ===// Focus camera on a specific node and its 1-hop neighborhood
export function focus3DNode(nodeName) {
  if (!state.graph) return;

  var data = state.graph.graphData();
  if (!data || !data.nodes) return;

  var targetNode = null;
  for (var i = 0; i < data.nodes.length; i++) {
    if (data.nodes[i].name === nodeName) {
      targetNode = data.nodes[i];
      break;
    }
  }

  if (targetNode) {
    state.graph.cameraPosition(
      { x: targetNode.x, y: targetNode.y, z: (targetNode.z || 0) + 60 },
      targetNode,
      500
    );
  }
}

// ===// Toggle Mathlib node visibility (D-07)
export function set3DMathlib(visible) {
  state.mathlibVisible = visible;

  if (state.graph) {
    state.graph.nodeVisibility(function(node) {
      return !node.is_mathlib || state.mathlibVisible;
    });

    // Update graph data to include/exclude Mathlib edges
    if (!state.clustered) {
      state.graph.graphData(getFilteredData());
    }
  }
}

// ===// Toggle critical path overlay (D-09, D-10)
export function set3DCriticalPath(visible) {
  state.criticalPathVisible = visible;

  if (state.graph) {
    if (visible) {
      addCriticalPathLights();
    } else {
      removeCriticalPathLights();
    }

    // Refresh link styling
    state.graph.linkColor(linkColorFn);
    state.graph.linkWidth(linkWidthFn);
  }
}

// ===// Highlight contagion infection chain (D-13)
export function highlight3DContagion(sourceNodeName) {
  if (!sourceNodeName) {
    // Clear contagion overlay
    state.contagionSource = null;
    state.contagionInfected.clear();
    refreshNodeMaterials();
    if (state.graph) {
      state.graph.linkColor(linkColorFn);
      state.graph.linkWidth(linkWidthFn);
      state.graph.linkOpacity(linkOpacityFn);
    }
    return;
  }

  state.contagionSource = sourceNodeName;
  state.contagionInfected.clear();

  // Find all nodes infected by this source
  if (state.graphData && state.graphData.nodes) {
    for (var i = 0; i < state.graphData.nodes.length; i++) {
      var node = state.graphData.nodes[i];
      if (node.contagion_source === sourceNodeName) {
        state.contagionInfected.add(node.name);
      }
    }
  }

  refreshNodeMaterials();
  if (state.graph) {
    state.graph.linkColor(linkColorFn);
    state.graph.linkWidth(linkWidthFn);
    state.graph.linkOpacity(linkOpacityFn);
  }
}

// ===// Toggle fly-through mode (I-06)
export function set3DFlyThrough(active) {
  state.flyThroughActive = active;

  if (state.graph) {
    var controls = state.graph.controls();
    if (controls) {
      controls.enabled = !active;
    }
  }

  if (state.container) {
    state.container.style.cursor = active ? "crosshair" : "grab";
  }

  if (!active) {
    state.keysDown.clear();
    state.flySpeedMultiplier = 1.0;
  }

  updateFlyHUD();
}

// ===// Register callbacks from Rust/Leptos
export function register3DCallbacks(onSelect, onDeselect, onDoubleClick) {
  state.callbacks.onSelect = onSelect;
  state.callbacks.onDeselect = onDeselect;
  state.callbacks.onDoubleClick = onDoubleClick;
}
