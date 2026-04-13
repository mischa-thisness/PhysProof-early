// graph-island.js -- force-directed graph rendering engine for PhysProof Studio
// Uses d3-force for layout (handles cycles, large graphs, clusters).
// Progressive disclosure, minimap, tooltips, selection, keyboard nav.
// Exports 8 interop functions for wasm-bindgen bridge from Leptos.

import { graphStratify, sugiyama, coordGreedy, decrossTwoLayer, layeringSimplex } from "d3-dag";
import { forceSimulation, forceLink, forceManyBody, forceCenter, forceCollide, forceX, forceY } from "d3-force";
import { zoom, zoomIdentity } from "d3-zoom";
import { select } from "d3-selection";
import { scaleLinear } from "d3-scale";
import { easeCubicInOut as easeInOut, easeCubicOut as easeOut } from "d3-ease";
import "d3-transition"; // Activate .transition() on d3 selections

// ===// Status colors — blueprint palette
const STATUS_COLORS = {
  proved: "#5b9bd5",   // calm blueprint blue
  ready: "#e8e8e8",    // bright white (ready to prove)
  blocked: "#d46a6a",  // muted red
  stuck: "#d4a94a",    // muted amber
  sorry: "#4a6a8a",    // steel blue-grey
};

// ===// Blueprint surface and accent colors
const ACCENT_CYAN = "#7ec8e3";
const EDGE_COLOR = "#2a4a6a";
const SURFACE_VOID = "#0d1b2a";
const SURFACE_DARK = "#0f1f33";
const SURFACE_MID = "#132840";
const BORDER_DIM = "#1b3a5c";
const BORDER_BRIGHT = "#2a5580";
const TEXT_PRIMARY = "#8ab4d6";
const TEXT_BRIGHT = "#c0ddf0";
const TEXT_DIM = "#2a4a6a";
const TEXT_MUTED = "#5889aa";

// ===// Blueprint grid constants
const GRID_COLOR = "#162d4a";
const GRID_SIZE = 50;
const GRID_MINOR_COLOR = "#11243d";

// ===// Node size scale: dependent_count -> diameter (D-17, UI-SPEC)
const nodeSizeScale = scaleLinear()
  .domain([0, 1, 5, 15, 50])
  .range([16, 20, 20, 28, 40])
  .clamp(true);

// ===// Zoom thresholds for progressive disclosure (D-13, UI-SPEC C-05)
// Thresholds are fractions of ZOOM_SCALE_EXTENT[1] (maxZoom).
// Overview (< 0.2): dots only, no labels or edges.
// Summary (0.2 - 0.4): edges fade in, labels for high-degree nodes only (>= 5 deps).
// Mid-zoom (0.4 - 0.65): truncated labels for all nodes.
// Detail (>= 0.65): full labels and pattern fills.
const ZOOM_OVERVIEW_MAX = 0.2;
const ZOOM_SUMMARY_MAX = 0.4;
const ZOOM_MID_MAX = 0.65;
const ZOOM_SCALE_EXTENT = [0.05, 5];

// Minimum dependent_count to show label at summary zoom level
const SUMMARY_LABEL_MIN_DEPS = 5;

// ===// Phase 4 accent colors
const ACCENT_MAGENTA = "#ff00d4";
const WARNING_COLOR = "#eab308";

// ===// Phase 8: Kolmogorov density overlay color scale
var densityColorScale = scaleLinear()
  .domain([0.3, 0.8, 1.5, 3.0])
  .range(["#22c55e", "#3b82f6", "#eab308", "#ef4444"])
  .clamp(true);

// ===// Global graph state
let state = {
  svg: null,
  container: null,
  graphGroup: null,
  dag: null,
  zoomBehavior: null,
  layoutWidth: 0,
  layoutHeight: 0,
  nodesData: [],
  edgesData: [],
  graphData: null,
  selectedNode: null,
  currentTransform: zoomIdentity,
  tooltipTimer: null,
  lastTooltipNode: null,
  lastTooltipTime: 0,
  minimapSvg: null,
  minimapViewport: null,
  minimapScale: 1,
  minimapOffsetX: 0,
  minimapOffsetY: 0,
  keyboardHintTimer: null,
  criticalPathActive: false,
  criticalPathNodes: new Set(),
  criticalPathEdges: new Set(),
  contagionSource: null,
  contagionInfected: new Set(),
  mathlibVisible: false,
  densityOverlayActive: false,
  densityBadgesVisible: false,
};

// ===// Callbacks registered by Rust via wasm-bindgen
let callbacks = {
  onNodeSelect: null,
  onDeselect: null,
  onNodeDoubleClick: null,
};

// ===// Register callbacks from Rust
export function registerCallbacks(onSelect, onDeselect, onDoubleClick) {
  callbacks.onNodeSelect = onSelect;
  callbacks.onDeselect = onDeselect;
  callbacks.onNodeDoubleClick = onDoubleClick;
}

// ===// Build SVG pattern definitions for dual encoding (D-20)
function createPatternDefs(defs) {
  // proved: solid fill -- no pattern needed, uses fill color directly

  // ready: dashed border pattern
  var readyPat = defs.append("pattern")
    .attr("id", "pattern-ready")
    .attr("width", 10).attr("height", 10)
    .attr("patternUnits", "userSpaceOnUse");
  readyPat.append("rect")
    .attr("width", 10).attr("height", 10)
    .attr("fill", STATUS_COLORS.ready);
  readyPat.append("line")
    .attr("x1", 0).attr("y1", 5).attr("x2", 10).attr("y2", 5)
    .attr("stroke", STATUS_COLORS.ready).attr("stroke-width", 1.5)
    .attr("stroke-opacity", 0.3).attr("stroke-dasharray", "3,2");

  // blocked: crosshatch pattern (45deg lines, 3px spacing)
  var blockedPat = defs.append("pattern")
    .attr("id", "pattern-blocked")
    .attr("width", 6).attr("height", 6)
    .attr("patternUnits", "userSpaceOnUse")
    .attr("patternTransform", "rotate(45)");
  blockedPat.append("rect")
    .attr("width", 6).attr("height", 6)
    .attr("fill", STATUS_COLORS.blocked);
  blockedPat.append("line")
    .attr("x1", 0).attr("y1", 0).attr("x2", 0).attr("y2", 6)
    .attr("stroke", STATUS_COLORS.blocked).attr("stroke-width", 1)
    .attr("stroke-opacity", 0.3);

  // stuck: diagonal stripes (45deg, 4px spacing)
  var stuckPat = defs.append("pattern")
    .attr("id", "pattern-stuck")
    .attr("width", 8).attr("height", 8)
    .attr("patternUnits", "userSpaceOnUse")
    .attr("patternTransform", "rotate(45)");
  stuckPat.append("rect")
    .attr("width", 8).attr("height", 8)
    .attr("fill", STATUS_COLORS.stuck);
  stuckPat.append("line")
    .attr("x1", 0).attr("y1", 0).attr("x2", 0).attr("y2", 8)
    .attr("stroke", STATUS_COLORS.stuck).attr("stroke-width", 2)
    .attr("stroke-opacity", 0.3);

  // sorry: dotted border pattern
  var sorryPat = defs.append("pattern")
    .attr("id", "pattern-sorry")
    .attr("width", 8).attr("height", 8)
    .attr("patternUnits", "userSpaceOnUse");
  sorryPat.append("rect")
    .attr("width", 8).attr("height", 8)
    .attr("fill", STATUS_COLORS.sorry);
  sorryPat.append("circle")
    .attr("cx", 4).attr("cy", 4).attr("r", 1)
    .attr("fill", STATUS_COLORS.sorry).attr("fill-opacity", 0.3);
}

// ===// Compute node size from dependent count
function getNodeSize(dependentCount) {
  return nodeSizeScale(dependentCount || 0);
}

// ===// Get shape type for a declaration kind
function getShapeType(kind) {
  if (kind === "theorem" || kind === "lemma") return "circle";
  if (kind === "def") return "rect";
  if (kind === "instance") return "diamond";
  if (kind === "axiom") return "hexagon";
  return "circle";
}

// ===// Build hexagon points string for a given size
function hexagonPoints(size) {
  var r = size / 2;
  var pts = [];
  for (var i = 0; i < 6; i++) {
    var angle = (Math.PI / 3) * i - Math.PI / 2;
    pts.push((r * Math.cos(angle)).toFixed(2) + "," + (r * Math.sin(angle)).toFixed(2));
  }
  return pts.join(" ");
}

// ===// Get fill for a node based on status and zoom level
function getNodeFill(status, zoomScale) {
  if (zoomScale > ZOOM_MID_MAX && status !== "proved") {
    return "url(#pattern-" + status + ")";
  }
  return STATUS_COLORS[status] || STATUS_COLORS.sorry;
}

// ===// Get border style for a node based on status
function getNodeStroke(status) {
  if (status === "ready") return { stroke: STATUS_COLORS.ready, dasharray: "3,2", width: 1.5 };
  if (status === "sorry") return { stroke: STATUS_COLORS.sorry, dasharray: "2,3", width: 1.5 };
  return { stroke: "none", dasharray: "none", width: 0 };
}

// ===// Build a bezier path from d3-dag link control points
function linkPath(points) {
  if (!points || points.length < 2) return "";
  var d = "M" + points[0][0].toFixed(2) + "," + points[0][1].toFixed(2);
  if (points.length === 2) {
    d += "L" + points[1][0].toFixed(2) + "," + points[1][1].toFixed(2);
  } else {
    // Use cubic bezier through control points
    for (var i = 1; i < points.length - 1; i++) {
      var cp = points[i];
      var next = points[i + 1];
      if (i === points.length - 2) {
        d += "Q" + cp[0].toFixed(2) + "," + cp[1].toFixed(2) +
             " " + next[0].toFixed(2) + "," + next[1].toFixed(2);
      } else {
        var midX = (cp[0] + points[i + 1][0]) / 2;
        var midY = (cp[1] + points[i + 1][1]) / 2;
        d += "Q" + cp[0].toFixed(2) + "," + cp[1].toFixed(2) +
             " " + midX.toFixed(2) + "," + midY.toFixed(2);
      }
    }
  }
  return d;
}

// ===// Tooltip management
function showTooltip(nodeData, event) {
  hideTooltip();
  var tooltip = select(state.container).select(".graph-tooltip");
  if (tooltip.empty()) {
    tooltip = select(state.container).append("div")
      .attr("class", "graph-tooltip")
      .style("position", "absolute")
      .style("pointer-events", "none")
      .style("background", SURFACE_MID)
      .style("border", "1px solid " + BORDER_BRIGHT)
      .style("border-radius", "2px")
      .style("padding", "8px")
      .style("box-shadow", "0 2px 8px rgba(0, 0, 0, 0.4)")
      .style("max-width", "280px")
      .style("z-index", "100")
      .style("font-family", "JetBrains Mono, monospace")
      .style("opacity", "0")
      .style("transition", "opacity 300ms linear");
  }

  var depCount = nodeData.dependencies ? nodeData.dependencies.length : 0;
  var deptCount = nodeData.dependent_count || 0;

  tooltip.html(
    "<div style=\"font-size:13px;font-weight:600;color:" + TEXT_BRIGHT + ";margin-bottom:4px;\">" +
      escapeText(nodeData.name) +
    "</div>" +
    "<div style=\"font-size:11px;margin-bottom:4px;\">" +
      "<span style=\"color:" + (STATUS_COLORS[nodeData.status] || TEXT_MUTED) + ";\">" +
        escapeText(nodeData.kind) + "</span>" +
      " <span style=\"display:inline-block;width:8px;height:8px;border-radius:50%;background:" +
        (STATUS_COLORS[nodeData.status] || STATUS_COLORS.sorry) + ";vertical-align:middle;\"></span>" +
      " <span style=\"color:" + TEXT_MUTED + ";\">" + escapeText(nodeData.status) + "</span>" +
    "</div>" +
    "<div style=\"font-size:11px;color:" + TEXT_DIM + ";margin-bottom:4px;\">" +
      escapeText(nodeData.file || "") +
    "</div>" +
    "<div style=\"font-size:11px;color:" + TEXT_MUTED + ";\">" +
      depCount + " dependencies, " + deptCount + " dependents" +
    "</div>"
  );

  // Position: 8px right and 8px above cursor, relative to container
  var rect = state.container.getBoundingClientRect();
  var x = event.clientX - rect.left + 8;
  var y = event.clientY - rect.top - 8;

  // Keep tooltip on screen
  var tooltipNode = tooltip.node();
  tooltip.style("left", x + "px").style("top", y + "px").style("opacity", "1");

  // Adjust if overflows right or top (WR-05: add vertical clamp)
  setTimeout(function() {
    if (tooltipNode) {
      var tw = tooltipNode.offsetWidth;
      var th = tooltipNode.offsetHeight;
      if (x + tw > rect.width) {
        tooltip.style("left", (x - tw - 16) + "px");
      }
      if (y - th < 0) {
        // Flip below cursor instead of above
        tooltip.style("top", (event.clientY - rect.top + 8) + "px");
      }
    }
  }, 0);
}

function hideTooltip() {
  if (state.tooltipTimer) {
    clearTimeout(state.tooltipTimer);
    state.tooltipTimer = null;
  }
  var tooltip = select(state.container).select(".graph-tooltip");
  if (!tooltip.empty()) {
    tooltip.style("opacity", "0");
  }
}

// ===// Escape text content (T-03-04: never use .html() for node names)
function escapeText(str) {
  if (!str) return "";
  return str.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

// ===// Initialize the graph container, SVG, zoom, keyboard, and defs
export function initGraph(containerEl) {
  state.container = containerEl;
  containerEl.style.position = "relative";
  containerEl.style.overflow = "hidden";

  // Clear any prior content
  select(containerEl).selectAll("*").remove();

  // Create SVG filling the container
  state.svg = select(containerEl)
    .append("svg")
    .attr("width", "100%")
    .attr("height", "100%")
    .style("background", SURFACE_VOID)
    .style("cursor", "grab");

  // Defs block for patterns
  var defs = state.svg.append("defs");
  createPatternDefs(defs);

  // Blueprint grid pattern (minor + major lines)
  var minorGrid = defs.append("pattern")
    .attr("id", "bp-grid-minor")
    .attr("width", GRID_SIZE)
    .attr("height", GRID_SIZE)
    .attr("patternUnits", "userSpaceOnUse");
  minorGrid.append("path")
    .attr("d", "M " + GRID_SIZE + " 0 L 0 0 0 " + GRID_SIZE)
    .attr("fill", "none")
    .attr("stroke", GRID_MINOR_COLOR)
    .attr("stroke-width", 0.5);

  var majorGrid = defs.append("pattern")
    .attr("id", "bp-grid-major")
    .attr("width", GRID_SIZE * 5)
    .attr("height", GRID_SIZE * 5)
    .attr("patternUnits", "userSpaceOnUse");
  majorGrid.append("rect")
    .attr("width", GRID_SIZE * 5)
    .attr("height", GRID_SIZE * 5)
    .attr("fill", "url(#bp-grid-minor)");
  majorGrid.append("path")
    .attr("d", "M " + (GRID_SIZE * 5) + " 0 L 0 0 0 " + (GRID_SIZE * 5))
    .attr("fill", "none")
    .attr("stroke", GRID_COLOR)
    .attr("stroke-width", 1);

  // Full-viewport grid background rect (behind everything)
  state.svg.insert("rect", ":first-child")
    .attr("width", "100%")
    .attr("height", "100%")
    .attr("fill", SURFACE_VOID);
  state.svg.insert("rect", "g")
    .attr("class", "bp-grid-bg")
    .attr("width", "200%")
    .attr("height", "200%")
    .attr("x", "-50%")
    .attr("y", "-50%")
    .attr("fill", "url(#bp-grid-major)");

  // Main graph group that will be transformed by zoom
  state.graphGroup = state.svg.append("g").attr("class", "graph-content");

  // Edge group (render below nodes)
  state.graphGroup.append("g").attr("class", "edges-group");
  // Node group
  state.graphGroup.append("g").attr("class", "nodes-group");
  // Label group (render above nodes)
  state.graphGroup.append("g").attr("class", "labels-group");

  // Set up d3-zoom
  state.zoomBehavior = zoom()
    .scaleExtent(ZOOM_SCALE_EXTENT)
    .on("zoom", function(event) {
      state.currentTransform = event.transform;
      state.graphGroup.attr("transform", event.transform);
      applyProgressiveDisclosure(event.transform.k);
      updateMinimap();
    });

  state.svg.call(state.zoomBehavior);

  // Click on empty SVG background: deselect (D-07)
  state.svg.on("click", function(event) {
    if (event.target === state.svg.node()) {
      clearSelection();
      if (callbacks.onDeselect) callbacks.onDeselect();
    }
  });

  // Cursor during pan
  state.svg.on("mousedown", function() {
    state.svg.style("cursor", "grabbing");
  });
  state.svg.on("mouseup", function() {
    state.svg.style("cursor", "grab");
  });

  // Set up keyboard listeners (D-09, UI-SPEC I-01)
  containerEl.setAttribute("tabindex", "0");
  containerEl.addEventListener("keydown", function(event) {
    var key = event.key;
    if (key === "+" || key === "=") {
      event.preventDefault();
      zoomBy(1.1);
    } else if (key === "-") {
      event.preventDefault();
      zoomBy(0.9);
    } else if (key === "Home") {
      event.preventDefault();
      fitToView();
    } else if (key === "f" || key === "F") {
      event.preventDefault();
      if (state.selectedNode) focusNode(state.selectedNode);
    } else if (key === "ArrowUp") {
      event.preventDefault();
      panBy(0, 50);
    } else if (key === "ArrowDown") {
      event.preventDefault();
      panBy(0, -50);
    } else if (key === "ArrowLeft") {
      event.preventDefault();
      panBy(50, 0);
    } else if (key === "ArrowRight") {
      event.preventDefault();
      panBy(-50, 0);
    } else if (key === "?") {
      showKeyboardHint();
    }
  });

  // Create minimap container (D-08, UI-SPEC C-04)
  createMinimap(containerEl);

  // Show keyboard hint on first load
  showKeyboardHint();
}

// ===// Zoom by a factor centered on viewport
function zoomBy(factor) {
  if (!state.svg || !state.zoomBehavior) return;
  state.svg.transition().duration(200)
    .call(state.zoomBehavior.scaleBy, factor);
}

// ===// Pan by pixel offset
function panBy(dx, dy) {
  if (!state.svg || !state.zoomBehavior) return;
  state.svg.transition().duration(100)
    .call(state.zoomBehavior.translateBy, dx, dy);
}

// ===// Apply progressive disclosure based on current zoom scale (D-13)
function applyProgressiveDisclosure(k) {
  var maxScale = ZOOM_SCALE_EXTENT[1];
  var normalizedScale = k / maxScale;

  var labelsGroup = state.graphGroup.select(".labels-group");
  var edgesGroup = state.graphGroup.select(".edges-group");
  var nodesGroup = state.graphGroup.select(".nodes-group");

  if (normalizedScale < ZOOM_OVERVIEW_MAX) {
    // Overview: dots only, no labels, no edges
    labelsGroup.selectAll("text")
      .style("opacity", "0")
      .style("pointer-events", "none");
    edgesGroup.selectAll("path")
      .style("opacity", "0");
    nodesGroup.selectAll(".node-shape")
      .each(function() {
        var el = select(this);
        el.attr("data-overview", "true");
      });
    renderOverviewDots(nodesGroup, true);
  } else if (normalizedScale < ZOOM_SUMMARY_MAX) {
    // Summary: edges fade in, labels only for high-degree nodes
    var edgeOpacity = 0.3 + 0.3 * ((normalizedScale - ZOOM_OVERVIEW_MAX) / (ZOOM_SUMMARY_MAX - ZOOM_OVERVIEW_MAX));
    labelsGroup.selectAll("text")
      .each(function() {
        var el = select(this);
        var name = el.attr("data-name") || "";
        var deps = parseInt(el.attr("data-deps") || "0", 10);
        if (deps >= SUMMARY_LABEL_MIN_DEPS) {
          el.style("opacity", "0.8")
            .style("pointer-events", "auto")
            .style("font-size", "10px");
          el.text(name.length > 18 ? name.substring(0, 18) + "..." : name);
        } else {
          el.style("opacity", "0")
            .style("pointer-events", "none");
        }
      });
    edgesGroup.selectAll("path")
      .style("opacity", String(edgeOpacity));
    renderOverviewDots(nodesGroup, false);
  } else if (normalizedScale < ZOOM_MID_MAX) {
    // Mid-zoom: shapes + sizes, truncated labels for all nodes, edges visible
    labelsGroup.selectAll("text")
      .style("opacity", "1")
      .style("pointer-events", "auto")
      .style("font-size", "11px")
      .each(function() {
        var el = select(this);
        var name = el.attr("data-name") || "";
        el.text(name.length > 24 ? name.substring(0, 24) + "..." : name);
      });
    edgesGroup.selectAll("path")
      .style("opacity", "0.6");
    renderOverviewDots(nodesGroup, false);
  } else {
    // Detail: full labels, full edges, pattern encoding visible
    labelsGroup.selectAll("text")
      .style("opacity", "1")
      .style("pointer-events", "auto")
      .style("font-size", "13px")
      .each(function() {
        var el = select(this);
        el.text(el.attr("data-name") || "");
      });
    edgesGroup.selectAll("path")
      .style("opacity", "1");
    renderOverviewDots(nodesGroup, false);

    // Update fill to use patterns at detail zoom
    nodesGroup.selectAll(".node-shape").each(function() {
      var el = select(this);
      var status = el.attr("data-status");
      if (status && status !== "proved") {
        el.style("fill", "url(#pattern-" + status + ")");
      }
    });
  }
}

// ===// Switch between overview dots and proper shapes
function renderOverviewDots(nodesGroup, isOverview) {
  nodesGroup.selectAll(".node-shape").each(function() {
    var el = select(this);
    var tagName = this.tagName.toLowerCase();
    if (isOverview) {
      // In overview mode, visually reduce all nodes to small dots
      el.style("display", "none");
    } else {
      el.style("display", null);
    }
  });

  nodesGroup.selectAll(".node-dot").each(function() {
    var el = select(this);
    if (isOverview) {
      el.style("display", null);
    } else {
      el.style("display", "none");
    }
  });
}

// ===// Create minimap (D-08, UI-SPEC C-04)
function createMinimap(containerEl) {
  var mmContainer = document.createElement("div");
  mmContainer.style.cssText =
    "position:absolute;bottom:16px;right:16px;width:160px;height:120px;" +
    "background:rgba(13,13,20,0.9);border:1px solid " + BORDER_DIM + ";" +
    "border-radius:2px;box-shadow:0 2px 8px rgba(0,0,0,0.4);" +
    "cursor:crosshair;z-index:50;overflow:hidden;";
  mmContainer.className = "graph-minimap";
  containerEl.appendChild(mmContainer);

  state.minimapSvg = select(mmContainer)
    .append("svg")
    .attr("width", 160)
    .attr("height", 120);

  // Viewport indicator rect
  state.minimapViewport = state.minimapSvg.append("rect")
    .attr("class", "minimap-viewport")
    .attr("fill", "none")
    .attr("stroke", ACCENT_CYAN)
    .attr("stroke-width", 1)
    .attr("rx", 1);

  // Click on minimap to navigate
  mmContainer.addEventListener("click", function(event) {
    if (!state.dag || !state.svg) return;
    var rect = mmContainer.getBoundingClientRect();
    var mx = event.clientX - rect.left;
    var my = event.clientY - rect.top;

    // Convert minimap coords to graph coords
    var graphX = (mx - state.minimapOffsetX) / state.minimapScale;
    var graphY = (my - state.minimapOffsetY) / state.minimapScale;

    // Pan main canvas to center on this point
    var containerRect = state.container.getBoundingClientRect();
    var cw = containerRect.width;
    var ch = containerRect.height;
    var k = state.currentTransform.k;

    var newTransform = zoomIdentity
      .translate(cw / 2 - graphX * k, ch / 2 - graphY * k)
      .scale(k);

    state.svg.transition().duration(200)
      .call(state.zoomBehavior.transform, newTransform);
  });
}

// ===// Update minimap to reflect current state
function updateMinimap() {
  if (!state.minimapSvg || !state.dag) return;

  var mmWidth = 160;
  var mmHeight = 120;
  var padding = 4;

  // Scale the full graph to fit minimap
  var gw = state.layoutWidth || 1;
  var gh = state.layoutHeight || 1;
  var scaleX = (mmWidth - padding * 2) / gw;
  var scaleY = (mmHeight - padding * 2) / gh;
  state.minimapScale = Math.min(scaleX, scaleY);
  state.minimapOffsetX = padding + ((mmWidth - padding * 2) - gw * state.minimapScale) / 2;
  state.minimapOffsetY = padding + ((mmHeight - padding * 2) - gh * state.minimapScale) / 2;

  // Render nodes as 2px colored dots
  var dots = state.minimapSvg.selectAll(".mm-dot")
    .data(state.nodesData, function(d) { return d.name; });

  dots.enter()
    .append("circle")
    .attr("class", "mm-dot")
    .attr("r", 2)
    .merge(dots)
    .attr("cx", function(d) { return state.minimapOffsetX + d.x * state.minimapScale; })
    .attr("cy", function(d) { return state.minimapOffsetY + d.y * state.minimapScale; })
    .attr("fill", function(d) { return STATUS_COLORS[d.status] || STATUS_COLORS.sorry; });

  dots.exit().remove();

  // Update viewport indicator
  if (state.currentTransform && state.container) {
    var containerRect = state.container.getBoundingClientRect();
    var cw = containerRect.width;
    var ch = containerRect.height;
    var t = state.currentTransform;

    // Visible area in graph coordinates
    var vx = -t.x / t.k;
    var vy = -t.y / t.k;
    var vw = cw / t.k;
    var vh = ch / t.k;

    state.minimapViewport
      .attr("x", state.minimapOffsetX + vx * state.minimapScale)
      .attr("y", state.minimapOffsetY + vy * state.minimapScale)
      .attr("width", vw * state.minimapScale)
      .attr("height", vh * state.minimapScale);
  }
}

// ===// Keyboard hint overlay
function showKeyboardHint() {
  if (!state.container) return;
  var existing = state.container.querySelector(".keyboard-hint");
  if (existing) existing.remove();

  var hint = document.createElement("div");
  hint.className = "keyboard-hint";
  hint.style.cssText =
    "position:absolute;bottom:16px;left:16px;font-family:JetBrains Mono,monospace;" +
    "font-size:11px;color:" + TEXT_DIM + ";opacity:0.6;z-index:50;" +
    "pointer-events:none;transition:opacity 5000ms ease-out;";
  hint.textContent = "Home: fit all  F: focus selected  +/-: zoom  Arrows: pan";
  state.container.appendChild(hint);

  // Fade out after 5 seconds
  if (state.keyboardHintTimer) clearTimeout(state.keyboardHintTimer);
  state.keyboardHintTimer = setTimeout(function() {
    hint.style.opacity = "0";
  }, 100);
}

// ===// Parse graph JSON, detect update type, and render with appropriate animation
export function updateGraphData(jsonStr) {
  if (!state.svg || !state.graphGroup) return;

  var data;
  try {
    data = JSON.parse(jsonStr);
  } catch (e) {
    return;
  }

  if (!data.nodes || data.nodes.length === 0) return;

  // Store raw graph data for overlay functions (Phase 4)
  state.graphData = data;

  // Detect update type: status-only vs structural vs initial (D-18, D-19)
  var oldNames = new Set(state.nodesData.map(function(n) { return n.name; }));
  var newNames = new Set(data.nodes.map(function(n) { return n.name; }));
  var isInitial = state.dag === null || oldNames.size === 0;
  var isStructuralChange = !isInitial && (
    oldNames.size !== newNames.size ||
    Array.from(newNames).some(function(n) { return !oldNames.has(n); }) ||
    Array.from(oldNames).some(function(n) { return !newNames.has(n); })
  );

  // If not initial and not structural, check for status-only changes (D-18)
  if (!isInitial && !isStructuralChange) {
    var statusChanges = detectStatusChanges(data.nodes);
    if (statusChanges.length > 0) {
      applyStatusUpdate(data, statusChanges);
      return;
    }
    // No changes at all -- skip
    return;
  }

  // Full layout: initial render or structural change
  applyFullLayout(data, !isInitial);
}

// ===// Detect which nodes changed status (D-18)
function detectStatusChanges(newNodes) {
  var oldByName = {};
  for (var i = 0; i < state.nodesData.length; i++) {
    oldByName[state.nodesData[i].name] = state.nodesData[i];
  }

  var changes = [];
  for (var j = 0; j < newNodes.length; j++) {
    var nn = newNodes[j];
    var old = oldByName[nn.name];
    if (old && old.status !== nn.status) {
      changes.push({ name: nn.name, oldStatus: old.status, newStatus: nn.status });
    }
  }
  return changes;
}

// ===// Apply status-only update with color transition and pulse (D-18, C-10)
// No re-layout. Positions and edges unchanged.
function applyStatusUpdate(data, statusChanges) {
  // Update the internal nodesData status values
  var statusMap = {};
  for (var i = 0; i < data.nodes.length; i++) {
    statusMap[data.nodes[i].name] = data.nodes[i].status;
  }
  for (var j = 0; j < state.nodesData.length; j++) {
    if (statusMap[state.nodesData[j].name]) {
      state.nodesData[j].status = statusMap[state.nodesData[j].name];
    }
  }

  var nodesGroup = state.graphGroup.select(".nodes-group");
  var changeSet = new Set(statusChanges.map(function(c) { return c.name; }));

  // Animate changed nodes: color transition (500ms ease) + pulse (scale 1->1.3->1, 500ms)
  nodesGroup.selectAll(".node-group")
    .filter(function(d) { return changeSet.has(d.name); })
    .each(function(d) {
      var g = select(this);
      var newColor = STATUS_COLORS[statusMap[d.name]] || STATUS_COLORS.sorry;

      // Update dot color
      g.select(".node-dot")
        .transition().duration(500).ease(easeInOut)
        .attr("fill", newColor);

      // Animate shape: color transition over 500ms
      g.select(".node-shape")
        .transition().duration(500).ease(easeInOut)
        .style("fill", newColor)
        .attr("data-status", statusMap[d.name]);

      // Pulse animation: scale 1.0 -> 1.3 -> 1.0 over 500ms (D-18, C-10)
      // Two-phase transition chained with .on("end", ...)
      var shape = g.select(".node-shape");
      var isRotated = d.kind === "instance"; // diamonds have rotate(45)
      var baseTransform = isRotated ? "rotate(45) scale(1)" : "scale(1)";
      var pulseTransform = isRotated ? "rotate(45) scale(1.3)" : "scale(1.3)";

      shape
        .transition().duration(250).ease(easeInOut)
        .attr("transform", pulseTransform)
        .transition().duration(250).ease(easeInOut)
        .attr("transform", baseTransform);

      // Update border style for new status
      var borderStyle = getNodeStroke(statusMap[d.name]);
      if (borderStyle.stroke !== "none") {
        shape.style("stroke", borderStyle.stroke)
          .style("stroke-dasharray", borderStyle.dasharray)
          .style("stroke-width", borderStyle.width + "px");
      } else {
        shape.style("stroke", null)
          .style("stroke-dasharray", null)
          .style("stroke-width", null);
      }

      // Update the bound data
      d.status = statusMap[d.name];
    });

  updateMinimap();
}

// ===// Full layout using d3-force (handles cycles, large graphs, clusters)
function applyFullLayout(data, isUpdate) {
  // Build node index
  var nodeMap = {};
  var simNodes = [];
  for (var j = 0; j < data.nodes.length; j++) {
    var n = data.nodes[j];
    // Extract module cluster from file path for grouping
    var parts = (n.file || "").split("/");
    var cluster = parts.length > 2 ? parts.slice(0, 3).join("/") : parts[0] || "root";
    var simNode = {
      id: n.name,
      name: n.name,
      file: n.file,
      kind: n.kind,
      status: n.status,
      dependent_count: n.dependent_count || 0,
      dependencies: [],
      type_signature: n.type_signature,
      difficulty: n.difficulty,
      tags: n.tags || [],
      density_bpl: n.density_bpl || null,
      cluster: cluster,
    };
    simNodes.push(simNode);
    nodeMap[n.name] = simNode;
  }

  // Build edge list (only edges where both endpoints exist)
  var simLinks = [];
  if (data.edges) {
    for (var i = 0; i < data.edges.length; i++) {
      var e = data.edges[i];
      if (nodeMap[e.source] && nodeMap[e.target]) {
        simLinks.push({ source: e.source, target: e.target });
        if (nodeMap[e.target]) {
          nodeMap[e.target].dependencies = nodeMap[e.target].dependencies || [];
          nodeMap[e.target].dependencies.push(e.source);
        }
      }
    }
  }

  // Assign cluster centers for grouped layout
  var clusters = {};
  for (var ci = 0; ci < simNodes.length; ci++) {
    if (!clusters[simNodes[ci].cluster]) clusters[simNodes[ci].cluster] = [];
    clusters[simNodes[ci].cluster].push(simNodes[ci]);
  }
  var clusterKeys = Object.keys(clusters).sort();
  var clusterCenters = {};
  var ringRadius = Math.max(800, clusterKeys.length * 100);
  for (var ki = 0; ki < clusterKeys.length; ki++) {
    var angle = (2 * Math.PI * ki) / clusterKeys.length - Math.PI / 2;
    clusterCenters[clusterKeys[ki]] = {
      x: ringRadius * Math.cos(angle),
      y: ringRadius * Math.sin(angle),
    };
  }

  // Pre-compute collision radii (avoid per-tick function calls)
  var collideRadii = new Float64Array(simNodes.length);
  for (var ri = 0; ri < simNodes.length; ri++) {
    collideRadii[ri] = getNodeSize(simNodes[ri].dependent_count) / 2 + 35;
    simNodes[ri]._collideR = collideRadii[ri];
  }

  // Force simulation: distanceMax caps the O(n^2) charge to nearby nodes only.
  // alphaDecay 0.03 converges in ~100 ticks. Single collision iteration.
  var sim = forceSimulation(simNodes)
    .force("link", forceLink(simLinks).id(function(d) { return d.id; }).distance(120).strength(0.1))
    .force("charge", forceManyBody().strength(-400).distanceMax(400))
    .force("center", forceCenter(0, 0))
    .force("collide", forceCollide(function(d) { return d._collideR || 25; }))
    .force("clusterX", forceX(function(d) { return clusterCenters[d.cluster] ? clusterCenters[d.cluster].x : 0; }).strength(0.04))
    .force("clusterY", forceY(function(d) { return clusterCenters[d.cluster] ? clusterCenters[d.cluster].y : 0; }).strength(0.04))
    .alphaDecay(0.03)
    .stop();

  for (var t = 0; t < 120; t++) sim.tick();

  // Compute bounds
  var minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
  for (var bi = 0; bi < simNodes.length; bi++) {
    if (simNodes[bi].x < minX) minX = simNodes[bi].x;
    if (simNodes[bi].y < minY) minY = simNodes[bi].y;
    if (simNodes[bi].x > maxX) maxX = simNodes[bi].x;
    if (simNodes[bi].y > maxY) maxY = simNodes[bi].y;
  }
  var padX = -minX + 50;
  var padY = -minY + 50;

  state.nodesData = simNodes.map(function(sn) {
    return {
      name: sn.name,
      file: sn.file,
      kind: sn.kind,
      status: sn.status,
      dependent_count: sn.dependent_count,
      dependencies: sn.dependencies,
      type_signature: sn.type_signature,
      difficulty: sn.difficulty,
      tags: sn.tags,
      density_bpl: sn.density_bpl,
      x: sn.x + padX,
      y: sn.y + padY,
    };
  });

  // Build edge data with straight-line points
  var finalNodeMap = {};
  for (var fi = 0; fi < state.nodesData.length; fi++) {
    finalNodeMap[state.nodesData[fi].name] = state.nodesData[fi];
  }
  state.edgesData = [];
  for (var ei = 0; ei < simLinks.length; ei++) {
    var srcId = typeof simLinks[ei].source === "object" ? simLinks[ei].source.id : simLinks[ei].source;
    var tgtId = typeof simLinks[ei].target === "object" ? simLinks[ei].target.id : simLinks[ei].target;
    var src = finalNodeMap[srcId];
    var tgt = finalNodeMap[tgtId];
    if (src && tgt) {
      state.edgesData.push({
        source: srcId,
        target: tgtId,
        points: [[src.x, src.y], [tgt.x, tgt.y]],
      });
    }
  }

  state.layoutWidth = (maxX - minX) + 100;
  state.layoutHeight = (maxY - minY) + 100;

  renderGraph();
  fitToView();
  updateMinimap();
}

// ===// Render graph with animation for structural changes (D-19, C-10)
// Existing nodes animate to new positions over 400ms ease-out.
// New nodes fade in (opacity 0->1) over 300ms.
// New edges fade in over 300ms after nodes settle.
function renderGraphAnimated(oldPositions) {
  var edgesGroup = state.graphGroup.select(".edges-group");
  var nodesGroup = state.graphGroup.select(".nodes-group");
  var labelsGroup = state.graphGroup.select(".labels-group");

  // ===// Edges: update paths, new edges fade in
  var edgePaths = edgesGroup.selectAll("path")
    .data(state.edgesData, function(d) { return d.source + "->" + d.target; });

  edgePaths.enter()
    .append("path")
    .attr("fill", "none")
    .attr("stroke", EDGE_COLOR)
    .attr("stroke-width", 1)
    .attr("stroke-linecap", "round")
    .style("transition", "opacity 200ms ease, stroke 200ms ease, stroke-width 200ms ease")
    .attr("d", function(d) { return linkPath(d.points); })
    .attr("data-source", function(d) { return d.source; })
    .attr("data-target", function(d) { return d.target; })
    .style("opacity", 0)
    .transition().duration(300).delay(400)
    .style("opacity", null);

  edgePaths
    .transition().duration(400).ease(easeOut)
    .attr("d", function(d) { return linkPath(d.points); });

  edgePaths.exit()
    .transition().duration(300)
    .style("opacity", 0)
    .remove();

  // ===// Nodes: existing animate position, new ones fade in
  var nodeGroups = nodesGroup.selectAll(".node-group")
    .data(state.nodesData, function(d) { return d.name; });

  var nodeEnter = nodeGroups.enter()
    .append("g")
    .attr("class", "node-group")
    .style("cursor", "pointer")
    .style("transition", "opacity 200ms ease")
    .style("opacity", 0)
    .attr("transform", function(d) {
      return "translate(" + d.x.toFixed(2) + "," + d.y.toFixed(2) + ")";
    });

  // Add shapes to new nodes (same as renderGraph)
  nodeEnter.append("circle")
    .attr("class", "node-dot")
    .attr("r", 3)
    .style("display", "none");

  nodeEnter.each(function(d) {
    var g = select(this);
    var size = getNodeSize(d.dependent_count);
    var shape = getShapeType(d.kind);

    if (shape === "circle") {
      g.append("circle")
        .attr("class", "node-shape")
        .attr("r", size / 2);
    } else if (shape === "rect") {
      g.append("rect")
        .attr("class", "node-shape")
        .attr("x", -size / 2)
        .attr("y", -size / 2)
        .attr("width", size)
        .attr("height", size)
        .attr("rx", 2);
    } else if (shape === "diamond") {
      var diamondSize = size * 0.7;
      g.append("rect")
        .attr("class", "node-shape")
        .attr("x", -diamondSize / 2)
        .attr("y", -diamondSize / 2)
        .attr("width", diamondSize)
        .attr("height", diamondSize)
        .attr("transform", "rotate(45)")
        .attr("rx", 1);
    } else if (shape === "hexagon") {
      g.append("polygon")
        .attr("class", "node-shape")
        .attr("points", hexagonPoints(size));
    }
  });

  // Fade new nodes in over 300ms (D-19, C-10)
  nodeEnter
    .transition().duration(300)
    .style("opacity", 1);

  // Existing nodes: animate to new position over 400ms ease-out
  nodeGroups
    .transition().duration(400).ease(easeOut)
    .attr("transform", function(d) {
      return "translate(" + d.x.toFixed(2) + "," + d.y.toFixed(2) + ")";
    });

  // Merge and update fills/strokes
  var allNodes = nodeEnter.merge(nodeGroups);

  allNodes.select(".node-dot")
    .attr("fill", function(d) { return STATUS_COLORS[d.status] || STATUS_COLORS.sorry; });

  allNodes.select(".node-shape")
    .style("fill", function(d) { return STATUS_COLORS[d.status] || STATUS_COLORS.sorry; })
    .attr("data-status", function(d) { return d.status; })
    .attr("data-name", function(d) { return d.name; })
    .each(function(d) {
      var el = select(this);
      var borderStyle = getNodeStroke(d.status);
      if (borderStyle.stroke !== "none") {
        el.style("stroke", borderStyle.stroke)
          .style("stroke-dasharray", borderStyle.dasharray)
          .style("stroke-width", borderStyle.width + "px");
      } else {
        el.style("stroke", null)
          .style("stroke-dasharray", null)
          .style("stroke-width", null);
      }
    });

  // Re-bind event handlers
  allNodes
    .on("mouseenter", function(event, d) {
      var now = Date.now();
      var delay = (state.lastTooltipNode && (now - state.lastTooltipTime) < 100) ? 0 : 300;
      state.tooltipTimer = setTimeout(function() {
        showTooltip(d, event);
        state.lastTooltipNode = d.name;
        state.lastTooltipTime = Date.now();
      }, delay);

      select(this).select(".node-shape")
        .transition().duration(150)
        .attr("transform", function() {
          var existing = select(this).attr("transform") || "";
          if (existing.indexOf("rotate") >= 0) return existing;
          return "scale(1.05)";
        });
    })
    .on("mouseleave", function() {
      hideTooltip();
      select(this).select(".node-shape")
        .transition().duration(150)
        .attr("transform", function() {
          if (select(this.parentNode).datum().kind === "diamond") return "rotate(45)";
          return "";
        });
    })
    .on("click", function(event, d) {
      event.stopPropagation();
      selectNode(d.name);
      if (callbacks.onNodeSelect) callbacks.onNodeSelect(d.name);
    })
    .on("dblclick", function(event, d) {
      event.stopPropagation();
      focusNode(d.name);
      if (callbacks.onNodeDoubleClick) callbacks.onNodeDoubleClick(d.name);
    });

  nodeGroups.exit()
    .transition().duration(300)
    .style("opacity", 0)
    .remove();

  // ===// Labels: animate to new positions
  var labels = labelsGroup.selectAll("text")
    .data(state.nodesData, function(d) { return d.name; });

  labels.enter()
    .append("text")
    .attr("text-anchor", "middle")
    .attr("font-family", "JetBrains Mono, monospace")
    .attr("fill", TEXT_PRIMARY)
    .attr("font-size", "13px")
    .style("pointer-events", "none")
    .style("transition", "opacity 200ms ease")
    .style("opacity", 0)
    .attr("x", function(d) { return d.x; })
    .attr("y", function(d) {
      var size = getNodeSize(d.dependent_count);
      return d.y + size / 2 + 14;
    })
    .attr("data-name", function(d) { return d.name; })
    .attr("data-deps", function(d) { return String(d.dependent_count || 0); })
    .text(function(d) { return d.name; })
    .transition().duration(300)
    .style("opacity", null);

  labels
    .transition().duration(400).ease(easeOut)
    .attr("x", function(d) { return d.x; })
    .attr("y", function(d) {
      var size = getNodeSize(d.dependent_count);
      return d.y + size / 2 + 14;
    })
    .attr("data-deps", function(d) { return String(d.dependent_count || 0); })
    .text(function(d) { return d.name; });

  labels.exit()
    .transition().duration(300)
    .style("opacity", 0)
    .remove();
}

// ===// Fallback rendering when d3-dag layout fails (e.g., cycles in data)
function renderFallback(data) {
  // Cluster layout: group nodes by module (file directory), arrange in concentric rings
  var modules = {};
  for (var i = 0; i < data.nodes.length; i++) {
    var n = data.nodes[i];
    // Extract module from file path (e.g., "PhysProof/Physics/QFT" from "PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean")
    var parts = (n.file || "unknown").split("/");
    var mod = parts.length > 2 ? parts.slice(0, 3).join("/") : parts.slice(0, 2).join("/") || "root";
    if (!modules[mod]) modules[mod] = [];
    modules[mod].push(n);
  }

  var moduleKeys = Object.keys(modules).sort();
  var nodeIndex = {};
  var centerX = 800;
  var centerY = 600;
  var moduleRadius = 200;

  state.nodesData = [];
  for (var mi = 0; mi < moduleKeys.length; mi++) {
    var modNodes = modules[moduleKeys[mi]];
    // Place module center in a ring
    var modAngle = (2 * Math.PI * mi) / moduleKeys.length - Math.PI / 2;
    var modCx = centerX + moduleRadius * Math.cos(modAngle) * (1 + moduleKeys.length / 10);
    var modCy = centerY + moduleRadius * Math.sin(modAngle) * (1 + moduleKeys.length / 10);

    for (var ni = 0; ni < modNodes.length; ni++) {
      var nd = modNodes[ni];
      // Spread nodes within module cluster
      var nodeAngle = (2 * Math.PI * ni) / modNodes.length;
      var nodeRadius = 20 + modNodes.length * 3;
      var x = modCx + nodeRadius * Math.cos(nodeAngle);
      var y = modCy + nodeRadius * Math.sin(nodeAngle);

      var entry = {
        name: nd.name,
        file: nd.file,
        kind: nd.kind,
        status: nd.status,
        dependent_count: nd.dependent_count || 0,
        dependencies: nd.dependencies || [],
        type_signature: nd.type_signature,
        difficulty: nd.difficulty,
        tags: nd.tags || [],
        density_bpl: nd.density_bpl || null,
        x: x,
        y: y,
      };
      state.nodesData.push(entry);
      nodeIndex[nd.name] = entry;
    }
  }

  // Preserve edges with computed point arrays
  state.edgesData = [];
  if (data.edges) {
    for (var ei = 0; ei < data.edges.length; ei++) {
      var edge = data.edges[ei];
      var src = nodeIndex[edge.source];
      var tgt = nodeIndex[edge.target];
      if (src && tgt) {
        state.edgesData.push({
          source: edge.source,
          target: edge.target,
          points: [[src.x, src.y], [tgt.x, tgt.y]],
        });
      }
    }
  }

  var maxX = 0, maxY = 0;
  for (var si = 0; si < state.nodesData.length; si++) {
    if (state.nodesData[si].x > maxX) maxX = state.nodesData[si].x;
    if (state.nodesData[si].y > maxY) maxY = state.nodesData[si].y;
  }
  state.layoutWidth = maxX + 100;
  state.layoutHeight = maxY + 100;
  renderGraph();
  fitToView();
  updateMinimap();
}

// ===// Render all graph elements into the SVG
function renderGraph() {
  var edgesGroup = state.graphGroup.select(".edges-group");
  var nodesGroup = state.graphGroup.select(".nodes-group");
  var labelsGroup = state.graphGroup.select(".labels-group");

  // ===// Render edges (D-14)
  var edgePaths = edgesGroup.selectAll("path")
    .data(state.edgesData, function(d) { return d.source + "->" + d.target; });

  edgePaths.enter()
    .append("path")
    .attr("fill", "none")
    .attr("stroke", EDGE_COLOR)
    .attr("stroke-width", 1)
    .attr("stroke-linecap", "round")
    .style("transition", "opacity 200ms ease, stroke 200ms ease, stroke-width 200ms ease")
    .merge(edgePaths)
    .attr("d", function(d) { return linkPath(d.points); })
    .attr("data-source", function(d) { return d.source; })
    .attr("data-target", function(d) { return d.target; });

  edgePaths.exit().remove();

  // ===// Render node groups
  var nodeGroups = nodesGroup.selectAll(".node-group")
    .data(state.nodesData, function(d) { return d.name; });

  var nodeEnter = nodeGroups.enter()
    .append("g")
    .attr("class", "node-group")
    .style("cursor", "pointer")
    .style("transition", "opacity 200ms ease");

  // Overview dot (always present, shown/hidden by progressive disclosure)
  nodeEnter.append("circle")
    .attr("class", "node-dot")
    .attr("r", 3)
    .style("display", "none");

  // Actual shape node
  nodeEnter.each(function(d) {
    var g = select(this);
    var size = getNodeSize(d.dependent_count);
    var shape = getShapeType(d.kind);
    var borderStyle = getNodeStroke(d.status);

    if (shape === "circle") {
      g.append("circle")
        .attr("class", "node-shape")
        .attr("r", size / 2);
    } else if (shape === "rect") {
      g.append("rect")
        .attr("class", "node-shape")
        .attr("x", -size / 2)
        .attr("y", -size / 2)
        .attr("width", size)
        .attr("height", size)
        .attr("rx", 2);
    } else if (shape === "diamond") {
      var diamondSize = size * 0.7; // slightly smaller to fit rotated
      g.append("rect")
        .attr("class", "node-shape")
        .attr("x", -diamondSize / 2)
        .attr("y", -diamondSize / 2)
        .attr("width", diamondSize)
        .attr("height", diamondSize)
        .attr("transform", "rotate(45)")
        .attr("rx", 1);
    } else if (shape === "hexagon") {
      g.append("polygon")
        .attr("class", "node-shape")
        .attr("points", hexagonPoints(size));
    }

    // Contagion badge (D-12): warning icon on poisoned nodes
    if (d.tags && d.tags.indexOf("contagion-poisoned") !== -1) {
      var badgeG = g.append("g")
        .attr("class", "contagion-badge")
        .attr("transform", "translate(" + (size / 2 - 4) + "," + (-size / 2 - 4) + ")");
      badgeG.append("circle")
        .attr("r", 6)
        .attr("fill", WARNING_COLOR);
      badgeG.append("text")
        .attr("text-anchor", "middle")
        .attr("dominant-baseline", "central")
        .attr("font-size", "8px")
        .attr("fill", SURFACE_VOID)
        .text("\u26A0");
    }

    // Phase 8: density overlay on initial render (if already active)
    if (state.densityOverlayActive && d.density_bpl != null) {
      g.select(".node-shape")
        .style("stroke", densityColorScale(d.density_bpl))
        .style("stroke-width", "2px")
        .style("stroke-dasharray", "none");

      if (state.densityBadgesVisible) {
        var dbG = g.append("g")
          .attr("class", "density-badge")
          .attr("transform", "translate(" + (size / 2 + 2) + "," + (-size / 2 - 2) + ")");
        dbG.append("rect")
          .attr("x", -12).attr("y", -6)
          .attr("width", 24).attr("height", 12)
          .attr("rx", 2)
          .attr("fill", SURFACE_MID)
          .attr("stroke", densityColorScale(d.density_bpl))
          .attr("stroke-width", 1);
        dbG.append("text")
          .attr("text-anchor", "middle")
          .attr("dominant-baseline", "central")
          .attr("font-size", "7px")
          .attr("font-family", "JetBrains Mono, monospace")
          .attr("fill", TEXT_PRIMARY)
          .text(d.density_bpl.toFixed(1));
      }
    }
  });

  // Merge (enter + update)
  var nodeGroupsMerged = nodeEnter.merge(nodeGroups);

  nodeGroupsMerged
    .attr("transform", function(d) {
      return "translate(" + d.x.toFixed(2) + "," + d.y.toFixed(2) + ")";
    });

  // Update dot fills
  nodeGroupsMerged.select(".node-dot")
    .attr("fill", function(d) { return STATUS_COLORS[d.status] || STATUS_COLORS.sorry; });

  // Update shape fills and attributes
  nodeGroupsMerged.select(".node-shape")
    .style("fill", function(d) { return STATUS_COLORS[d.status] || STATUS_COLORS.sorry; })
    .attr("data-status", function(d) { return d.status; })
    .attr("data-name", function(d) { return d.name; })
    .each(function(d) {
      var el = select(this);
      var borderStyle = getNodeStroke(d.status);
      if (borderStyle.stroke !== "none") {
        el.style("stroke", borderStyle.stroke)
          .style("stroke-dasharray", borderStyle.dasharray)
          .style("stroke-width", borderStyle.width + "px");
      } else {
        el.style("stroke", null)
          .style("stroke-dasharray", null)
          .style("stroke-width", null);
      }
    });

  // Node interaction: hover for tooltip, click for selection
  nodeGroupsMerged
    .on("mouseenter", function(event, d) {
      var now = Date.now();
      var delay = (state.lastTooltipNode && (now - state.lastTooltipTime) < 100) ? 0 : 300;
      state.tooltipTimer = setTimeout(function() {
        showTooltip(d, event);
        state.lastTooltipNode = d.name;
        state.lastTooltipTime = Date.now();
      }, delay);

      // Hover scale effect
      select(this).select(".node-shape")
        .transition().duration(150)
        .attr("transform", function() {
          var existing = select(this).attr("transform") || "";
          // Preserve existing rotation for diamonds
          if (existing.indexOf("rotate") >= 0) return existing;
          return "scale(1.05)";
        });
    })
    .on("mouseleave", function() {
      hideTooltip();
      select(this).select(".node-shape")
        .transition().duration(150)
        .attr("transform", function() {
          var existing = select(this).attr("data-base-transform") || "";
          if (select(this.parentNode).datum().kind === "diamond") return "rotate(45)";
          return "";
        });
    })
    .on("click", function(event, d) {
      event.stopPropagation();
      selectNode(d.name);
      if (callbacks.onNodeSelect) callbacks.onNodeSelect(d.name);
    })
    .on("dblclick", function(event, d) {
      event.stopPropagation();
      focusNode(d.name);
      if (callbacks.onNodeDoubleClick) callbacks.onNodeDoubleClick(d.name);
    });

  nodeGroups.exit().remove();

  // ===// Render labels (positioned below node center)
  var labels = labelsGroup.selectAll("text")
    .data(state.nodesData, function(d) { return d.name; });

  labels.enter()
    .append("text")
    .attr("text-anchor", "middle")
    .attr("font-family", "JetBrains Mono, monospace")
    .attr("fill", TEXT_PRIMARY)
    .attr("font-size", "13px")
    .style("pointer-events", "none")
    .style("transition", "opacity 200ms ease")
    .merge(labels)
    .attr("x", function(d) { return d.x; })
    .attr("y", function(d) {
      var size = getNodeSize(d.dependent_count);
      return d.y + size / 2 + 14;
    })
    .attr("data-name", function(d) { return d.name; })
    .attr("data-deps", function(d) { return String(d.dependent_count || 0); })
    .text(function(d) { return d.name; });

  labels.exit().remove();
}

// ===// Set highlighted nodes from search/filter (D-06)
export function setHighlightedNodes(namesJson) {
  var names;
  try {
    names = new Set(JSON.parse(namesJson));
  } catch (e) {
    return;
  }

  if (!state.graphGroup) return;

  var highlightAll = names.size === 0;
  var nodesGroup = state.graphGroup.select(".nodes-group");
  var edgesGroup = state.graphGroup.select(".edges-group");
  var labelsGroup = state.graphGroup.select(".labels-group");

  nodesGroup.selectAll(".node-group")
    .style("opacity", function(d) {
      return highlightAll || names.has(d.name) ? "1" : "0.2";
    });

  labelsGroup.selectAll("text")
    .style("opacity", function() {
      var name = select(this).attr("data-name");
      return highlightAll || names.has(name) ? "1" : "0.2";
    });

  edgesGroup.selectAll("path")
    .style("opacity", function() {
      var source = select(this).attr("data-source");
      var target = select(this).attr("data-target");
      return highlightAll || (names.has(source) && names.has(target)) ? null : "0.2";
    });
}

// ===// Select a node and highlight its neighborhood (D-07)
export function selectNode(nodeName) {
  if (!state.graphGroup) return;

  state.selectedNode = nodeName;

  // Find the node data
  var nodeData = null;
  for (var i = 0; i < state.nodesData.length; i++) {
    if (state.nodesData[i].name === nodeName) {
      nodeData = state.nodesData[i];
      break;
    }
  }
  if (!nodeData) return;

  // Build neighborhood set: selected + direct dependencies + direct dependents
  var neighborhood = new Set();
  neighborhood.add(nodeName);

  // Direct dependencies (parents -- this node depends on them)
  if (nodeData.dependencies) {
    for (var j = 0; j < nodeData.dependencies.length; j++) {
      neighborhood.add(nodeData.dependencies[j]);
    }
  }

  // Direct dependents (children -- nodes that depend on this one)
  for (var k = 0; k < state.edgesData.length; k++) {
    var edge = state.edgesData[k];
    if (edge.source === nodeName) {
      neighborhood.add(edge.target);
    }
  }

  var nodesGroup = state.graphGroup.select(".nodes-group");
  var edgesGroup = state.graphGroup.select(".edges-group");
  var labelsGroup = state.graphGroup.select(".labels-group");

  // Dim non-neighborhood nodes to 0.2 opacity
  nodesGroup.selectAll(".node-group")
    .style("opacity", function(d) {
      return neighborhood.has(d.name) ? "1" : "0.2";
    });

  labelsGroup.selectAll("text")
    .style("opacity", function() {
      var name = select(this).attr("data-name");
      return neighborhood.has(name) ? "1" : "0.2";
    });

  // Highlight selected node with cyan ring
  nodesGroup.selectAll(".node-group").select(".node-shape")
    .style("stroke", function(d) {
      if (d.name === nodeName) return ACCENT_CYAN;
      var borderStyle = getNodeStroke(d.status);
      return borderStyle.stroke !== "none" ? borderStyle.stroke : null;
    })
    .style("stroke-width", function(d) {
      if (d.name === nodeName) return "2px";
      var borderStyle = getNodeStroke(d.status);
      return borderStyle.width > 0 ? borderStyle.width + "px" : null;
    })
    .style("stroke-dasharray", function(d) {
      if (d.name === nodeName) return null;
      var borderStyle = getNodeStroke(d.status);
      return borderStyle.dasharray !== "none" ? borderStyle.dasharray : null;
    });

  // Highlight connected edges in cyan (D-07, D-14)
  edgesGroup.selectAll("path")
    .attr("stroke", function() {
      var source = select(this).attr("data-source");
      var target = select(this).attr("data-target");
      if (source === nodeName || target === nodeName) return ACCENT_CYAN;
      return EDGE_COLOR;
    })
    .attr("stroke-width", function() {
      var source = select(this).attr("data-source");
      var target = select(this).attr("data-target");
      if (source === nodeName || target === nodeName) return 2;
      return 1;
    })
    .style("opacity", function() {
      var source = select(this).attr("data-source");
      var target = select(this).attr("data-target");
      if (source === nodeName || target === nodeName) return "1";
      if (neighborhood.has(source) && neighborhood.has(target)) return null;
      return "0.2";
    });
}

// ===// Clear all selection highlighting (D-07)
export function clearSelection() {
  if (!state.graphGroup) return;

  state.selectedNode = null;

  var nodesGroup = state.graphGroup.select(".nodes-group");
  var edgesGroup = state.graphGroup.select(".edges-group");
  var labelsGroup = state.graphGroup.select(".labels-group");

  // Restore full opacity
  nodesGroup.selectAll(".node-group").style("opacity", "1");
  labelsGroup.selectAll("text").style("opacity", "1");

  // Remove cyan ring, restore original strokes
  nodesGroup.selectAll(".node-group").select(".node-shape")
    .each(function(d) {
      var el = select(this);
      var borderStyle = getNodeStroke(d.status);
      if (borderStyle.stroke !== "none") {
        el.style("stroke", borderStyle.stroke)
          .style("stroke-width", borderStyle.width + "px")
          .style("stroke-dasharray", borderStyle.dasharray);
      } else {
        el.style("stroke", null)
          .style("stroke-width", null)
          .style("stroke-dasharray", null);
      }
    });

  // Restore edge colors
  edgesGroup.selectAll("path")
    .attr("stroke", EDGE_COLOR)
    .attr("stroke-width", 1)
    .style("opacity", null);
}

// ===// Fit view to show entire graph (D-09 Home key, D-12 initial view)
export function fitToView() {
  if (!state.svg || !state.zoomBehavior || !state.container) return;

  var containerRect = state.container.getBoundingClientRect();
  var cw = containerRect.width;
  var ch = containerRect.height;
  var gw = state.layoutWidth || 1;
  var gh = state.layoutHeight || 1;

  var padding = 40;
  var scaleX = (cw - padding * 2) / gw;
  var scaleY = (ch - padding * 2) / gh;
  var k = Math.min(scaleX, scaleY, ZOOM_SCALE_EXTENT[1]);
  k = Math.max(k, ZOOM_SCALE_EXTENT[0]);

  var tx = (cw - gw * k) / 2;
  var ty = (ch - gh * k) / 2;

  var transform = zoomIdentity.translate(tx, ty).scale(k);

  state.svg.transition().duration(200)
    .call(state.zoomBehavior.transform, transform);
}

// ===// Focus view on a specific node and its 1-hop neighbors (D-09 F key)
export function focusNode(nodeName) {
  if (!state.svg || !state.zoomBehavior || !state.container) return;

  // Find the target node
  var targetNode = null;
  for (var i = 0; i < state.nodesData.length; i++) {
    if (state.nodesData[i].name === nodeName) {
      targetNode = state.nodesData[i];
      break;
    }
  }
  if (!targetNode) return;

  // Collect 1-hop neighborhood nodes
  var neighborNodes = [targetNode];
  var neighborNames = new Set();
  neighborNames.add(nodeName);

  // Dependencies
  if (targetNode.dependencies) {
    for (var j = 0; j < targetNode.dependencies.length; j++) {
      neighborNames.add(targetNode.dependencies[j]);
    }
  }

  // Dependents
  for (var k = 0; k < state.edgesData.length; k++) {
    if (state.edgesData[k].source === nodeName) {
      neighborNames.add(state.edgesData[k].target);
    }
  }

  // Get bounding box of neighborhood
  var minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity;
  for (var m = 0; m < state.nodesData.length; m++) {
    if (neighborNames.has(state.nodesData[m].name)) {
      var n = state.nodesData[m];
      var size = getNodeSize(n.dependent_count);
      minX = Math.min(minX, n.x - size);
      maxX = Math.max(maxX, n.x + size);
      minY = Math.min(minY, n.y - size);
      maxY = Math.max(maxY, n.y + size + 20); // extra for label
    }
  }

  if (minX === Infinity) return;

  var containerRect = state.container.getBoundingClientRect();
  var cw = containerRect.width;
  var ch = containerRect.height;
  var bboxW = maxX - minX;
  var bboxH = maxY - minY;
  var padding = 80;

  var scaleX = (cw - padding * 2) / bboxW;
  var scaleY = (ch - padding * 2) / bboxH;
  var scale = Math.min(scaleX, scaleY, ZOOM_SCALE_EXTENT[1]);
  scale = Math.max(scale, ZOOM_SCALE_EXTENT[0]);

  var centerX = (minX + maxX) / 2;
  var centerY = (minY + maxY) / 2;

  var transform = zoomIdentity
    .translate(cw / 2 - centerX * scale, ch / 2 - centerY * scale)
    .scale(scale);

  state.svg.transition().duration(300)
    .call(state.zoomBehavior.transform, transform);
}

// ===// Toggle critical path overlay (D-09, D-10)
export function setCriticalPath(visible) {
  if (!state.graphGroup) return;

  state.criticalPathActive = visible;
  state.criticalPathNodes.clear();
  state.criticalPathEdges.clear();

  var edgesGroup = state.graphGroup.select(".edges-group");
  var nodesGroup = state.graphGroup.select(".nodes-group");

  if (visible && state.graphData && state.graphData.critical_paths) {
    // Build critical path node and edge sets
    var paths = state.graphData.critical_paths;
    var ymTargets = new Set();
    for (var i = 0; i < paths.length; i++) {
      var path = paths[i];
      for (var j = 0; j < path.length; j++) {
        state.criticalPathNodes.add(path[j]);
        if (j + 1 < path.length) {
          state.criticalPathEdges.add(path[j] + "->" + path[j + 1]);
        }
      }
      if (path.length > 0) {
        ymTargets.add(path[0]);
      }
    }

    // Highlight critical path edges in magenta
    edgesGroup.selectAll("path")
      .transition().duration(300)
      .attr("stroke", function() {
        var source = select(this).attr("data-source");
        var target = select(this).attr("data-target");
        var ek = source + "->" + target;
        var rk = target + "->" + source;
        if (state.criticalPathEdges.has(ek) || state.criticalPathEdges.has(rk)) {
          return ACCENT_MAGENTA;
        }
        return EDGE_COLOR;
      })
      .attr("stroke-width", function() {
        var source = select(this).attr("data-source");
        var target = select(this).attr("data-target");
        var ek = source + "->" + target;
        var rk = target + "->" + source;
        if (state.criticalPathEdges.has(ek) || state.criticalPathEdges.has(rk)) {
          return 2.5;
        }
        return 1;
      });

    // Add magenta outer ring on path nodes, persistent glow on YM targets
    nodesGroup.selectAll(".node-group").each(function(d) {
      var g = select(this);
      // Remove any existing critical path ring
      g.select(".critical-path-ring").remove();

      if (state.criticalPathNodes.has(d.name)) {
        var size = getNodeSize(d.dependent_count);
        var ringRadius = size / 2 + 3;
        var ring = g.insert("circle", ":first-child")
          .attr("class", "critical-path-ring")
          .attr("r", ringRadius)
          .attr("fill", "none")
          .attr("stroke", ACCENT_MAGENTA)
          .attr("stroke-width", 3)
          .attr("opacity", 0);

        ring.transition().duration(300)
          .attr("opacity", ymTargets.has(d.name) ? 0.8 : 0.6);
      }
    });
  } else {
    // Remove critical path overlay
    edgesGroup.selectAll("path")
      .transition().duration(200)
      .attr("stroke", function() {
        // Restore based on selection state if active
        if (state.selectedNode) {
          var source = select(this).attr("data-source");
          var target = select(this).attr("data-target");
          if (source === state.selectedNode || target === state.selectedNode) return ACCENT_CYAN;
        }
        return EDGE_COLOR;
      })
      .attr("stroke-width", function() {
        if (state.selectedNode) {
          var source = select(this).attr("data-source");
          var target = select(this).attr("data-target");
          if (source === state.selectedNode || target === state.selectedNode) return 2;
        }
        return 1;
      });

    nodesGroup.selectAll(".critical-path-ring")
      .transition().duration(200)
      .attr("opacity", 0)
      .remove();
  }
}

// ===// Highlight contagion infection chain (D-13)
export function highlightContagion(sourceNodeName) {
  if (!state.graphGroup) return;

  var nodesGroup = state.graphGroup.select(".nodes-group");
  var edgesGroup = state.graphGroup.select(".edges-group");
  var labelsGroup = state.graphGroup.select(".labels-group");

  state.contagionSource = sourceNodeName;
  state.contagionInfected.clear();

  if (!sourceNodeName) {
    // Clear contagion overlay -- restore normal opacity
    nodesGroup.selectAll(".node-group")
      .transition().duration(200)
      .style("opacity", "1");

    nodesGroup.selectAll(".contagion-highlight-ring").remove();

    labelsGroup.selectAll("text")
      .transition().duration(200)
      .style("opacity", "1");

    edgesGroup.selectAll("path")
      .transition().duration(200)
      .attr("stroke", EDGE_COLOR)
      .attr("stroke-width", 1)
      .style("opacity", null);
    return;
  }

  // Find all infected nodes
  for (var i = 0; i < state.nodesData.length; i++) {
    var node = state.nodesData[i];
    if (node.contagion_source === sourceNodeName) {
      state.contagionInfected.add(node.name);
    }
  }

  // Dim non-infected nodes, highlight source and infected
  nodesGroup.selectAll(".node-group").each(function(d) {
    var g = select(this);
    g.select(".contagion-highlight-ring").remove();

    if (d.name === sourceNodeName) {
      g.transition().duration(200).style("opacity", "1");
      var size = getNodeSize(d.dependent_count);
      g.insert("circle", ":first-child")
        .attr("class", "contagion-highlight-ring")
        .attr("r", size / 2 + 3)
        .attr("fill", "none")
        .attr("stroke", STATUS_COLORS.blocked)
        .attr("stroke-width", 3)
        .attr("opacity", 0.6);
    } else if (state.contagionInfected.has(d.name)) {
      g.transition().duration(200).style("opacity", "1");
      var sizeI = getNodeSize(d.dependent_count);
      g.insert("circle", ":first-child")
        .attr("class", "contagion-highlight-ring")
        .attr("r", sizeI / 2 + 2)
        .attr("fill", "none")
        .attr("stroke", WARNING_COLOR)
        .attr("stroke-width", 2)
        .attr("opacity", 0.7);
    } else {
      g.transition().duration(200).style("opacity", "0.2");
    }
  });

  labelsGroup.selectAll("text")
    .transition().duration(200)
    .style("opacity", function() {
      var name = select(this).attr("data-name");
      return (name === sourceNodeName || state.contagionInfected.has(name)) ? "1" : "0.2";
    });

  // Highlight infection chain edges
  edgesGroup.selectAll("path")
    .transition().duration(200)
    .attr("stroke", function() {
      var src = select(this).attr("data-source");
      var tgt = select(this).attr("data-target");
      if ((src === sourceNodeName || state.contagionInfected.has(src)) &&
          state.contagionInfected.has(tgt)) {
        return WARNING_COLOR;
      }
      return EDGE_COLOR;
    })
    .attr("stroke-width", function() {
      var src = select(this).attr("data-source");
      var tgt = select(this).attr("data-target");
      if ((src === sourceNodeName || state.contagionInfected.has(src)) &&
          state.contagionInfected.has(tgt)) {
        return 2;
      }
      return 1;
    })
    .style("opacity", function() {
      var src = select(this).attr("data-source");
      var tgt = select(this).attr("data-target");
      if (src === sourceNodeName || state.contagionInfected.has(src) ||
          tgt === sourceNodeName || state.contagionInfected.has(tgt)) {
        return "0.8";
      }
      return "0.1";
    });
}

// ===// Toggle Mathlib node visibility (D-06, D-07)
export function setMathlib(visible) {
  if (!state.graphGroup) return;

  state.mathlibVisible = visible;

  var nodesGroup = state.graphGroup.select(".nodes-group");
  var edgesGroup = state.graphGroup.select(".edges-group");
  var labelsGroup = state.graphGroup.select(".labels-group");

  if (visible) {
    // Show Mathlib nodes with muted style
    nodesGroup.selectAll(".node-group")
      .filter(function(d) { return d.is_mathlib; })
      .transition().duration(200)
      .style("opacity", "0.4")
      .style("display", null);

    nodesGroup.selectAll(".node-group")
      .filter(function(d) { return d.is_mathlib; })
      .select(".node-shape")
      .style("fill", "#666666");

    labelsGroup.selectAll("text")
      .filter(function() {
        var name = select(this).attr("data-name");
        return state.nodesData.some(function(n) { return n.name === name && n.is_mathlib; });
      })
      .transition().duration(200)
      .style("opacity", "0.4")
      .attr("fill", TEXT_DIM);

    // Show Mathlib edges at 20% opacity
    edgesGroup.selectAll("path")
      .filter(function() {
        var src = select(this).attr("data-source");
        var tgt = select(this).attr("data-target");
        return state.nodesData.some(function(n) {
          return (n.name === src || n.name === tgt) && n.is_mathlib;
        });
      })
      .transition().duration(200)
      .style("opacity", "0.2")
      .style("display", null);
  } else {
    // Hide Mathlib nodes and edges
    nodesGroup.selectAll(".node-group")
      .filter(function(d) { return d.is_mathlib; })
      .transition().duration(200)
      .style("opacity", "0")
      .on("end", function() { select(this).style("display", "none"); });

    labelsGroup.selectAll("text")
      .filter(function() {
        var name = select(this).attr("data-name");
        return state.nodesData.some(function(n) { return n.name === name && n.is_mathlib; });
      })
      .transition().duration(200)
      .style("opacity", "0")
      .on("end", function() { select(this).style("display", "none"); });

    edgesGroup.selectAll("path")
      .filter(function() {
        var src = select(this).attr("data-source");
        var tgt = select(this).attr("data-target");
        return state.nodesData.some(function(n) {
          return (n.name === src || n.name === tgt) && n.is_mathlib;
        });
      })
      .transition().duration(200)
      .style("opacity", "0")
      .on("end", function() { select(this).style("display", "none"); });
  }
}

// ===// Phase 8: Toggle Kolmogorov density color overlay on node borders (D-07)
export function setDensityOverlay(active) {
  if (!state.graphGroup) return;
  state.densityOverlayActive = active;
  updateDensityRendering();
}

// ===// Phase 8: Toggle numeric density badges on graph nodes (D-07)
export function setDensityBadges(visible) {
  if (!state.graphGroup) return;
  state.densityBadgesVisible = visible;
  updateDensityRendering();
}

// ===// Phase 8: Apply density overlay rendering (color gradient + optional badges + legend)
function updateDensityRendering() {
  if (!state.graphGroup) return;

  var nodesGroup = state.graphGroup.select(".nodes-group");

  if (state.densityOverlayActive) {
    // Apply density color to node borders with 300ms transition
    nodesGroup.selectAll(".node-group").each(function(d) {
      var g = select(this);
      var shape = g.select(".node-shape");

      if (d.density_bpl != null) {
        shape.transition().duration(300).ease(easeOut)
          .style("stroke", densityColorScale(d.density_bpl))
          .style("stroke-width", "2px")
          .style("stroke-dasharray", "none");
      }

      // Handle density badges
      g.select(".density-badge").remove();
      if (state.densityBadgesVisible && d.density_bpl != null) {
        var size = getNodeSize(d.dependent_count);
        var badgeG = g.append("g")
          .attr("class", "density-badge")
          .attr("transform", "translate(" + (size / 2 + 2) + "," + (-size / 2 - 2) + ")");
        badgeG.append("rect")
          .attr("x", -12).attr("y", -6)
          .attr("width", 24).attr("height", 12)
          .attr("rx", 2)
          .attr("fill", SURFACE_MID)
          .attr("stroke", densityColorScale(d.density_bpl))
          .attr("stroke-width", 1);
        badgeG.append("text")
          .attr("text-anchor", "middle")
          .attr("dominant-baseline", "central")
          .attr("font-size", "7px")
          .attr("font-family", "JetBrains Mono, monospace")
          .attr("fill", TEXT_PRIMARY)
          .text(d.density_bpl.toFixed(1));
      }
    });

    // Show density legend
    showDensityLegend();
  } else {
    // Revert stroke to default status-based color with 300ms transition
    nodesGroup.selectAll(".node-group").each(function(d) {
      var g = select(this);
      var shape = g.select(".node-shape");
      var borderStyle = getNodeStroke(d.status);

      if (borderStyle.stroke !== "none") {
        shape.transition().duration(300).ease(easeOut)
          .style("stroke", borderStyle.stroke)
          .style("stroke-dasharray", borderStyle.dasharray)
          .style("stroke-width", borderStyle.width + "px");
      } else {
        shape.transition().duration(300).ease(easeOut)
          .style("stroke", null)
          .style("stroke-dasharray", null)
          .style("stroke-width", null);
      }

      // Remove density badges
      g.select(".density-badge").remove();
    });

    // Remove density legend
    hideDensityLegend();
  }
}

// ===// Phase 8: Show density gradient legend in toolbar area
function showDensityLegend() {
  if (!state.container) return;
  // Remove existing legend if any
  var existing = state.container.querySelector(".density-legend");
  if (existing) existing.remove();

  var legend = document.createElement("div");
  legend.className = "density-legend";
  legend.style.cssText =
    "position:absolute;top:8px;right:16px;display:flex;align-items:center;gap:8px;" +
    "font-family:JetBrains Mono,monospace;z-index:50;pointer-events:none;";
  legend.setAttribute("aria-label", "Kolmogorov density scale from 0.3 (elegant) to 3.0 (verbose) bits per line");

  var labelLeft = document.createElement("span");
  labelLeft.style.cssText = "font-size:11px;font-weight:600;color:" + TEXT_DIM + ";";
  labelLeft.textContent = "0.3";

  var bar = document.createElement("div");
  bar.style.cssText =
    "width:80px;height:8px;border-radius:2px;" +
    "background:linear-gradient(to right, #22c55e, #3b82f6, #eab308, #ef4444);";

  var labelRight = document.createElement("span");
  labelRight.style.cssText = "font-size:11px;font-weight:600;color:" + TEXT_DIM + ";";
  labelRight.textContent = "3.0";

  var unit = document.createElement("span");
  unit.style.cssText = "font-size:11px;font-weight:600;color:" + TEXT_MUTED + ";";
  unit.textContent = "bits/line";

  legend.appendChild(labelLeft);
  legend.appendChild(bar);
  legend.appendChild(labelRight);
  legend.appendChild(unit);
  state.container.appendChild(legend);
}

// ===// Phase 8: Remove density legend
function hideDensityLegend() {
  if (!state.container) return;
  var existing = state.container.querySelector(".density-legend");
  if (existing) existing.remove();
}
