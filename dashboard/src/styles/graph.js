// Graph view specific styles (detail panel, legend, modals, tooltips)
export const GRAPH_CSS = String.raw`
/* A static graph has no CSS animation objects or active SMIL timeline.
   Opt-in motion pauses outside the viewport and while the tab is hidden. */
#graph-svg .graph-static * { animation: none !important; }
#graph-svg .graph-suspended *,
#graph-svg .graph-offscreen,
#graph-svg .graph-offscreen * { animation-play-state: paused !important; }
`;
